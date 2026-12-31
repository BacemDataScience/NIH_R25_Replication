# NIH R25 replication, using the authors' original frozen inputs and R scripts.
# R >= 4.5.0 recommended. Base R only. No network, credentials or downloads.
# Open this file in RStudio and click Source, or: Rscript Run_All.R
# The analysis is performed in a new directory. Archived inputs and figures
# are never overwritten. All conclusions can be checked in the generated CSVs.

R25_reproduction <- local({
  main <- function() {
    started <- proc.time()[["elapsed"]]
    args <- commandArgs()
    ofiles <- unlist(lapply(sys.frames(),function(x) x$ofile),use.names=FALSE)
    candidates <- unique(c(dirname(as.character(rev(ofiles))),
        dirname(sub("^--file=","",grep("^--file=",args,value=TRUE))), getwd()))
    candidates <- candidates[file.exists(file.path(candidates,"data","nih_education.csv")) &
        file.exists(file.path(candidates,"Make_NIH_R25_Figures.R"))]
    if (!length(candidates)) stop("Extract the complete repository before sourcing Run_All.R.")
    root <- normalizePath(candidates[1],winslash="/",mustWork=TRUE)
    output_parent <- getOption("nih.r25.reproduction_dir",file.path(root,"reproduction"))
    dir.create(output_parent,recursive=TRUE,showWarnings=FALSE)
    output_parent <- normalizePath(output_parent,winslash="/",mustWork=TRUE)
    work <- tempfile("run_",tmpdir=output_parent)
    stopifnot(dir.create(work))
    original <- file.path(root,"Make_NIH_R25_Figures.R")
    stopifnot(file.copy(original,work))
    message("Running original standalone script ...")
    source(file.path(work,basename(original)),local=new.env(parent=globalenv()),encoding="UTF-8")
    output <- list.dirs(work,full.names=TRUE,recursive=FALSE)
    output <- output[file.exists(file.path(output,"RUN_COMPLETE.txt"))]
    stopifnot(length(output)==1)
    output <- normalizePath(output,winslash="/",mustWork=TRUE)

    # Verify the restored input bytes against the archived CSVs.
    inputs <- list.files(file.path(root,"data"),pattern="[.]csv$",full.names=FALSE)
    stopifnot(length(inputs)==6,identical(
        unname(tools::md5sum(file.path(root,"data",inputs))),
        unname(tools::md5sum(file.path(output,"data",inputs)))))
    message("Running original fixed-month timing-check script ...")
    timing <- new.env(parent=globalenv())
    source(file.path(root,"NIH_R25_Timing_Check.R"),local=timing,encoding="UTF-8")
    t <- timing$R25_timing_check
    save <- function(x,n) write.csv(x,file.path(output,"results",n),row.names=FALSE,na="",fileEncoding="UTF-8")
    save(t$three_year_summary,"33_fixed_cohort_30day.csv")
    save(t$same_month_pairs,"34_same_month_pairs.csv")
    save(t$all_thresholds,"35_fixed_cohort_thresholds.csv")
    save(t$matched_records,"36_fixed_cohort_records.csv")
    save(t$original_pair,"37_original_pair_check.csv")
    a <- subset(t$three_year_summary,window=="Annual")
    stopifnot(identical(as.integer(a$n),rep(290L,3)),
       identical(as.integer(a$late),c(38L,108L,75L)),
       all(a$nominal_USD==c(66879477,66788323,64413528)),
       all(a$nominal_USD_on_late_notices==c(8580343,24687299,14157636)))

    # Verify comparable numerical content. PDF metadata and graphics fonts can
    # differ across systems. Runtime/session metadata must also differ.
    ref <- list.files(file.path(root,"results"),pattern="^[0-9][0-9]_.*[.]csv$")
    ref <- setdiff(ref,"23_timing.csv")
    comparable <- c(file.path("results",ref),"tables/Table_1.csv","tables/Table_2.csv")
    read <- function(p) read.csv(p,check.names=FALSE,stringsAsFactors=FALSE,
                                  fileEncoding="UTF-8",na.strings="")
    compare <- function(f) {
      r <- file.path(root,f); g <- file.path(output,f)
      pass <- file.exists(g) && isTRUE(all.equal(read(r),read(g),tolerance=1e-9,
                                                 check.attributes=FALSE))
      data.frame(file=f,match=pass)
    }
    verification <- do.call(rbind,lapply(comparable,compare))
    write.csv(verification,file.path(output,"numerical_verification.csv"),row.names=FALSE)
    if (!all(verification$match)) stop("Numerical differences: ",
                                       paste(verification$file[!verification$match],collapse=", "))
    expected <- c(file.path("figures","manuscript",paste0("Figure_",1:7,".png")),
                 file.path("figures","manuscript",paste0("Figure_",1:7,".pdf")),
                 "NIH_R25_All_Figures.pdf")
    stopifnot(all(file.exists(file.path(output,expected))))
    pics <- data.frame(file=expected,exists=TRUE,
       byte_match=unname(tools::md5sum(file.path(output,expected)))==
                  unname(tools::md5sum(file.path(root,expected))))
    write.csv(pics,file.path(output,"figure_verification.csv"),row.names=FALSE)
    seconds <- unname(proc.time()[["elapsed"]]-started)
    writeLines(c("SUCCESS",paste("Numerical tables matched:",nrow(verification)),
       "Six frozen input files verified. Seven figures rendered.",
       "Graphics byte matching is informative only; fonts and PDF metadata vary.",
       paste("All fixed cohort checks passed. Total seconds:",round(seconds,3))),
       file.path(output,"REPLICATION_COMPLETE.txt"))
    message("SUCCESS: ",nrow(verification)," numerical tables matched. Output: ",output)
    list(output_dir=output,numerical_checks=verification,figure_checks=pics,seconds=seconds)
  }
  main()
})
