# Run with Rscript run_all.R [fig1 EDfig6 ...] or source("run_all.R").
local({
  script <- if (sys.nframe() > 0L && !is.null(sys.frame(1)$ofile)) {
    sys.frame(1)$ofile
  } else {
    sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])
  }
  root <- if (is.na(script)) getwd() else dirname(normalizePath(script, mustWork = TRUE))
  input <- file.path(root, "source data")
  out <- file.path(root, "figure")
  if (!dir.exists(out)) dir.create(out)
  if (!dir.exists(input)) stop("Place the workbooks in 'source data' beside run_all.R.")
  if (!all(capabilities(c("cairo", "tiff")))) stop("R needs Cairo and TIFF support.")
  suppressPackageStartupMessages({
    library(ggplot2)
    library(gridExtra)
    library(grid)
    library(scales)
    library(readxl)
  })
  source(file.path(root, "R", "common.R"), local = TRUE, encoding = "UTF-8")
  # Rows per workbook in the submitted release, in a, b, ... order.
  rows <- list(fig1 = c(110,24,15,22), fig2 = rep(10,3),
               fig3 = rep(c(21,21,2),2), fig4 = c(11,11,2),
               EDfig1 = c(55,4,12,8,4), EDfig2 = rep(c(24,22), each = 4),
               EDfig3 = c(10,2091,2091,10,2,2), EDfig4 = rep(8,4),
               EDfig5 = rep(2,6), EDfig6 = rep(2,8))
  selected <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
  if (!length(selected)) selected <- names(rows)
  if (!all(selected %in% names(rows))) stop("Choose from ", paste(names(rows), collapse = ", "))
  message("Reading workbooks from 'source data'.")
  for (id in unique(selected)) {
    message("Drawing ", id)
    keys <- letters[seq_along(rows[[id]])]
    data <- setNames(lapply(seq_along(keys), function(i) {
      read_panel(file.path(input, paste0(id, keys[i], ".xlsx")), rows[[id]][i])
    }), keys)
    module <- new.env(parent = environment())
    source(file.path(root, "R", paste0(id, ".R")), local = module, encoding = "UTF-8")
    # Start the device before laying out text to use the correct font metrics.
    for (format in c("pdf", "tiff")) {
      render(module, data, file.path(out, paste0(id, ".", format)), format)
    }
  }
  message("Saved PDF and TIFF files in 'figure'.")
})
