# What annual grant totals miss
# Exploratory check for the R25 coauthors, 17 December 2026
#
# Save this file next to NIH_R25_Dhekra.zip, or in the extracted folder
# containing data/nih_education.csv. In RStudio, open this file and click
# Source. You can also run Rscript NIH_R25_Timing_Check.R in a terminal.
# In an interactive session you can select the ZIP or CSV when prompted.
# No downloads, installed add-ons or edits to the original analysis are needed.
#
# Tables appear in the console. The named list R25_timing_check keeps the
# estimates, paired comparisons and underlying application IDs for inspection.
# The original manuscript uses 426 matched awards for the FY2024-25 comparison.
# Here a stricter cohort requires a Type 5 award in each of FY2024, 2025 and
# 2026, always in the same budget start month. This is a descriptive check
# among repeat recipients. It excludes missing and discontinued projects.
# Late dollars are full nominal award values for records issued over 30 days
# after budget start. They measure neither delayed payments nor financial loss.

R25_timing_check <- local({
  check <- function() {
    started <- proc.time()[["elapsed"]]
    argv <- commandArgs()
    files <- c(rev(unlist(lapply(sys.frames(),function(x) x$ofile))),
               sub("^--file=", "", grep("^--file=", argv, value=TRUE)))
    roots <- unique(c(dirname(files), getwd()))
    choices <- unlist(lapply(roots, function(x)
      file.path(x,c("data/nih_education.csv","NIH_R25_Dhekra/data/nih_education.csv",
                    "nih_education.csv","NIH_R25_Dhekra.zip","NIH_R25_Supplement.zip"))))
    found <- choices[file.exists(choices)]
    if (length(found)) path <- found[1L] else if (interactive()) {
      message("Select the coauthor ZIP, the supplement ZIP or nih_education.csv")
      path <- file.choose()
    } else stop("Place the R file beside NIH_R25_Dhekra.zip or in the extracted folder.")
    if (grepl("[.]zip$",path,ignore.case=TRUE)) {
      entries <- utils::unzip(path,list=TRUE)$Name
      matchfile <- intersect(entries,c("NIH_R25_Dhekra/data/nih_education.csv",
                                        "NIH_R25_Supplement/data/nih_education.csv"))
      if (length(matchfile)!=1L) stop("This is not the expected R25 archive.")
      scratch <- tempfile("r25_check_")
      if (!dir.create(scratch)) stop("Could not create a temporary folder.")
      on.exit(unlink(scratch,recursive=TRUE))
      utils::unzip(path, files=matchfile, exdir=scratch)
      path <- file.path(scratch,matchfile)
    }
    if (unname(tools::md5sum(path))!="4d80bde3a4e9bc5c3f011a68661ec376")
      stop("Use the unmodified 16 December 2026 extract for this reproducibility check.")
    x <- read.csv(path,colClasses="character",fileEncoding="UTF-8",na.strings="")
    d <- x[x$activity=="R25" & x$type=="5" & is.na(x$sub_id),
           c("core","appl_id","fy","start","notice","usd","url")]
    d$fy <- as.integer(d$fy)
    d$usd <- as.numeric(d$usd)
    d$month <- as.integer(substr(d$start,6,7))
    d$days <- as.integer(as.Date(d$notice)-as.Date(d$start))
    d$late <- d$days>30
    stopifnot(nrow(d)==7340L, !anyNA(d[c("fy","core","month","days","usd")]),
              !anyDuplicated(d[c("core","fy")]))
    message("Verified input and Type 5 records. Elapsed seconds: ",
            round(proc.time()[["elapsed"]]-started,2))

    # Independent two-year cohorts. Each row can have different projects.
    # Type 4N is excluded throughout. Coding in 2016 limits comparisons.
    pair <- function(y, fixed) {
      left <- d[d$fy==y-1, c("core","month","late")]
      right <- d[d$fy==y, c("core","month","late")]
      m <- merge(left,right,by="core")
      if (fixed) m <- m[m$month.x==m$month.y,]
      data.frame(from=y-1,to=y,n=nrow(m),late_before=sum(m$late.x),
                 late_after=sum(m$late.y),became_late=sum(!m$late.x & m$late.y),
                 became_timely=sum(m$late.x & !m$late.y),
                 change_pp=round(mean(m$late.y-m$late.x)*100,2))
    }
    original <- pair(2025,FALSE)
    annual_pairs <- do.call(rbind,lapply(2015:2026,pair,fixed=TRUE))
    stopifnot(original$n==426,original$became_late==130,original$became_timely==28)

    # Fixed three-year cohort. Partition by budget start, never by notice date.
    recent <- d[d$fy %in% 2024:2026,]
    stable <- names(which(vapply(split(recent$month,recent$core),function(m)
                    length(m)==3L && length(unique(m))==1L,logical(1))))
    z <- recent[recent$core %in% stable,]
    z <- z[order(z$core,z$fy),]
    stopifnot(length(stable)==290L, nrow(z)==870L)
    windows <- list(Annual=1:12,Oct_Dec=10:12,January=1,Feb_Jun=2:6,Jul_Sep=7:9)
    summarize <- function(y,w,cutoff) {
      s <- z[z$fy==y & z$month %in% windows[[w]],]
      late <- s$days>cutoff
      data.frame(fy=y,window=w,threshold_days=cutoff,n=nrow(s),late=sum(late),
                 late_pct=round(100*mean(late),2),nominal_USD=sum(s$usd),
                 nominal_USD_on_late_notices=sum(s$usd[late]),
                 pct_USD_on_late_notices=round(100*sum(s$usd[late])/sum(s$usd),2))
    }
    grid <- expand.grid(y=2024:2026,w=names(windows),cutoff=c(30,14,60,90),
                        stringsAsFactors=FALSE)
    estimates <- do.call(rbind,Map(summarize,grid$y,grid$w,grid$cutoff))
    rownames(estimates) <- NULL
    primary <- subset(estimates,threshold_days==30)
    year <- subset(primary,window=="Annual")
    stopifnot(all(year$late==c(38,108,75)))
    for (y in 2024:2026) {
      s <- subset(primary,fy==y)
      for (nm in c("n","late","nominal_USD","nominal_USD_on_late_notices"))
        stopifnot(s[[nm]][1]==sum(s[[nm]][-1]))
    }
    cat("\nManuscript Figure 3, matched projects in two years\n")
    print(original,row.names=FALSE)
    cat("\nMatched projects with stable budget month, separate pairs of years\n")
    print(annual_pairs,row.names=FALSE)
    cat("\nSame 290 projects over three years, by budget start month\n")
    print(primary[,setdiff(names(primary),"threshold_days")],row.names=FALSE)
    cat("\nFY2024 to FY2025 change in nominal USD for the 290 projects (%): ",
        round(100*(year$nominal_USD[2]/year$nominal_USD[1]-1),3),"\n",sep="")
    cat("October to December falls in the previous calendar year. Small groups are exploratory.\n")
    cat("No causal inference about policy, staff cuts, course delivery or payments.\n")
    elapsed <- proc.time()[["elapsed"]]-started
    message("Total seconds: ",round(elapsed,2))
    list(original_pair=original,same_month_pairs=annual_pairs,three_year_summary=primary,
         all_thresholds=estimates,matched_records=z,elapsed_seconds=elapsed)
  }
  check()
})
