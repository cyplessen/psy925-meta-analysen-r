# 01_import.R -----------------------------------------------------------------
#
# Purpose: Reads in the extraction table and checks it for typical errors.
# Input:   data/raw/extraction.csv
# Output:  data/clean/extraction_checked.csv
# Order:   Step 1 of 3 (see run_all.R)
# -----------------------------------------------------------------------------

extraction <- read.csv("data/raw/extraction.csv")

# Checks -----------------------------------------------------------------------
# Why here and not later? Typing errors during extraction (a missing comma,
# swapped columns) often go unnoticed in the results. Here the script stops
# immediately with a clear message.

required_columns <- c(
  "study", "condition_arm1", "condition_arm2", "instrument",
  "mean_arm1", "sd_arm1", "n_arm1", "mean_arm2", "sd_arm2", "n_arm2", "rob"
)
missing_columns <- setdiff(required_columns, names(extraction))
if (length(missing_columns) > 0) {
  stop("Columns missing in extraction.csv: ", paste(missing_columns, collapse = ", "))
}

has_negative_sd <- any(extraction$sd_arm1 <= 0 | extraction$sd_arm2 <= 0, na.rm = TRUE)
if (has_negative_sd) {
  stop("At least one standard deviation is zero or negative.")
}

has_tiny_group <- any(extraction$n_arm1 < 2 | extraction$n_arm2 < 2, na.rm = TRUE)
if (has_tiny_group) {
  stop("At least one group has fewer than 2 people.")
}

number_columns <- c("mean_arm1", "sd_arm1", "n_arm1", "mean_arm2", "sd_arm2", "n_arm2")
rows_with_missing_numbers <- which(!complete.cases(extraction[, number_columns]))
if (length(rows_with_missing_numbers) > 0) {
  stop(
    "Missing values in rows: ",
    paste(rows_with_missing_numbers, collapse = ", "),
    ". Studies without means need their own calculation (course book, block 3)."
  )
}

# A unique number per effect size, for three-level models.
extraction$es_id <- seq_len(nrow(extraction))

dir.create("data/clean", showWarnings = FALSE, recursive = TRUE)
write.csv(extraction, "data/clean/extraction_checked.csv", row.names = FALSE)

message(
  "01_import: read and checked ", nrow(extraction), " effect sizes from ",
  length(unique(extraction$study)), " studies."
)
