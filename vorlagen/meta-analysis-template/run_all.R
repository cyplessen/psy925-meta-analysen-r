# run_all.R -------------------------------------------------------------------
#
# Purpose: Runs the whole analysis in the right order.
# Input:   data/raw/extraction.csv
# Output:  data/clean/, output/, report.html, output/session_info.txt
#
# Why a script of its own? So that the whole analysis can be recomputed with
# one command: source("run_all.R"). If this runs without errors in a fresh
# R session, the analysis is reproducible.
# -----------------------------------------------------------------------------

source("01_import.R")
source("02_effect_sizes.R")
source("03_analysis.R")

# The report reads in the saved results and presents them.
# If Quarto is not installed you get a message here instead of an error;
# the results in output/ are complete either way.
quarto_is_available <- nzchar(Sys.which("quarto"))
if (quarto_is_available) {
  system2("quarto", c("render", "report.qmd"))
} else {
  message("Quarto was not found: please create report.qmd with 'Render' in RStudio.")
}

# Record package versions so the analysis can still be traced later.
writeLines(capture.output(sessionInfo()), "output/session_info.txt")
