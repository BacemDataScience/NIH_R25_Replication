# Create a GitHub-ready repository folder and Zenodo candidate ZIP in R.
# Place this script beside NIH_R25_Replication_v1.0.0.zip and click Source.
# It also works inside the already-extracted repository. No live data retrieval.
# The original ZIP and R scripts are retained. No GitHub or Zenodo upload occurs.

VERIFY_ANALYSIS <- TRUE  # Recommended: rerun the complete R analysis.
INSTALL_ZIP_IF_NEEDED <- TRUE # Windows only if no ZIP tool/package is available.

R25_release <- local({
  main <- function() {
    begin <- proc.time()[["elapsed"]]
    args <- commandArgs()
    ofiles <- as.character(unlist(lapply(sys.frames(),function(f) f$ofile),use.names=FALSE))
    dirs <- unique(c(dirname(rev(ofiles)),
        dirname(sub("^--file=","",grep("^--file=",args,value=TRUE))),getwd()))
    dirs <- dirs[dir.exists(dirs)]
    roots <- dirs[file.exists(file.path(dirs,"MANIFEST.csv")) &
                  file.exists(file.path(dirs,"Run_All.R"))]
    SOURCE_ZIP <- "NIH_R25_Replication_v1.0.0.zip"
    ZIP_NAME <- "NIH_R25_ZENODO_v1.0.0.zip"
    zip_candidates <- file.path(dirs,SOURCE_ZIP)
    choices <- zip_candidates[file.exists(zip_candidates)]
    if (length(roots)) {
      source_root <- normalizePath(roots[1],winslash="/",mustWork=TRUE)
      parent <- dirname(source_root)
      archive <- NULL
    } else {
      if (!length(choices)) {
        if (!interactive()) stop("Place the candidate ZIP beside this R script.")
        message("Choose NIH_R25_Replication_v1.0.0.zip")
        choices <- file.choose()
      }
      archive <- normalizePath(choices[1],winslash="/",mustWork=TRUE)
      parent <- dirname(archive)
      source_root <- NULL
    }
    out <- file.path(parent,paste0("NIH_R25_Release_",format(Sys.time(),"%Y%m%d_%H%M%S")))
    if (file.exists(out)) out <- tempfile("NIH_R25_Release_",tmpdir=parent)
    if (!dir.create(out)) stop("Choose a writable folder.")
    github <- file.path(out,"GitHub")
    stopifnot(dir.create(github))
    repo <- file.path(github,"NIH_R25_Replication")

    # Only distribute manifest-listed files; exclude private notes, local runs,
    # manuscript drafts, credentials, and any .git history.
    safe_paths <- function(x) {
      all(nzchar(x) & !grepl("(^/|^[A-Za-z]:|(^|/)[.][.](/|$)|\\\\)",x))
    }
    verify_manifest <- function(root) {
      m <- read.csv(file.path(root,"MANIFEST.csv"),stringsAsFactors=FALSE,
                    colClasses=c("character","numeric","character"))
      stopifnot(identical(names(m),c("file","bytes","md5")),
          !anyDuplicated(m$file),safe_paths(m$file),
          all(!grepl("(^|/)([.]git|reproduction|[.]Rhistory|[.]Renviron)(/|$)",m$file)),
          all(file.exists(file.path(root,m$file))),
          all(file.info(file.path(root,m$file))$size==m$bytes),
          identical(unname(tools::md5sum(file.path(root,m$file))),m$md5))
      m
    }
    if (!is.null(archive)) {
      entries <- utils::unzip(archive,list=TRUE)$Name
      entries <- entries[!endsWith(entries,"/")]
      if (!safe_paths(entries) || anyDuplicated(entries) ||
            !all(startsWith(entries,"NIH_R25_Replication/")))
        stop("Unexpected archive structure. Use the supplied release candidate.")
      utils::unzip(archive,files=entries,exdir=github)
      m <- verify_manifest(repo)
      stopifnot(setequal(entries,paste0("NIH_R25_Replication/",c(m$file,"MANIFEST.csv"))))
    } else {
      m <- verify_manifest(source_root)
      stopifnot(dir.create(repo))
      for (f in c(m$file,"MANIFEST.csv")) {
        target <- file.path(repo,f)
        dir.create(dirname(target),recursive=TRUE,showWarnings=FALSE)
        stopifnot(file.copy(file.path(source_root,f),target))
      }
      m <- verify_manifest(repo)
    }

    if (isTRUE(VERIFY_ANALYSIS)) {
      opts <- options(nih.r25.reproduction_dir=file.path(out,"Verification"))
      on.exit(options(opts),add=TRUE)
      e <- new.env(parent=globalenv())
      source(file.path(repo,"Run_All.R"),local=e,encoding="UTF-8")
      stopifnot(file.exists(file.path(e$R25_reproduction$output_dir,"REPLICATION_COMPLETE.txt")))
      checks <- e$R25_reproduction$numerical_checks
      stopifnot(nrow(checks)>=37L,all(checks$match))
      check_message <- paste(nrow(checks),"numerical tables reproduced.")
    } else check_message <- "Analysis rerun was explicitly disabled. Manifest checks only."

    # Explicit file list keeps archives portable and excludes unrelated files.
    # Prefer the installed zip package on Windows. On Linux/macOS use the
    # native ZIP utility through base R if present. Install only if needed.
    target <- file.path(out,ZIP_NAME)
    rel <- paste0("NIH_R25_Replication/",c(m$file,"MANIFEST.csv"))
    native <- Sys.which("zip")
    if (!requireNamespace("zip",quietly=TRUE) && !nzchar(native) && INSTALL_ZIP_IF_NEEDED) {
      message("Installing the single optional ZIP packaging dependency from CRAN ...")
      install.packages("zip",repos="https://cloud.r-project.org")
    }
    if (requireNamespace("zip",quietly=TRUE)) {
      zip::zipr(zipfile=target,files=rel,root=github,include_directories=FALSE,mode="mirror")
    } else if (nzchar(native)) {
      before <- getwd()
      on.exit(setwd(before),add=TRUE)
      setwd(github)
      status <- utils::zip(zipfile=target,files=rel,flags="-q -9",zip=native)
      setwd(before)
      if (!is.null(status) && is.numeric(status) && status!=0) stop("ZIP tool failed.")
    } else {
      stop("Install the R package 'zip' and rerun. The GitHub folder is already ready.")
    }
    # Confirm every distributed byte is recoverable.
    entries <- utils::unzip(target,list=TRUE)$Name
    entries <- entries[!endsWith(entries,"/")]
    stopifnot(setequal(entries,rel),!anyDuplicated(entries))
    scratch <- tempfile("zip_verify_")
    dir.create(scratch)
    on.exit(unlink(scratch,recursive=TRUE),add=TRUE)
    utils::unzip(target,files=entries,exdir=scratch)
    stopifnot(identical(unname(tools::md5sum(file.path(scratch,rel))),
                         unname(tools::md5sum(file.path(github,rel)))))
    elapsed <- round(unname(proc.time()[["elapsed"]]-begin),2)
    writeLines(c("RELEASE CANDIDATE CHECKED",
        check_message,paste("Distributed files:",length(rel)),
        paste("Elapsed seconds:",elapsed),
        "No online upload or DOI reservation was performed.",
        "Review author metadata, licensing and journal anonymity before publishing.",
        paste("GitHub repository:",repo),paste("Zenodo ZIP:",target)),
        file.path(out,"RELEASE_CHECK.txt"))
    cat("\nDONE\nGitHub folder: ",repo,"\nZenodo ZIP: ",target,
        "\n",check_message," Total ",elapsed," seconds.\n",sep="")
    invisible(list(repository=repo,zenodo_zip=target,output=out,elapsed_seconds=elapsed))
  }
  main()
})
