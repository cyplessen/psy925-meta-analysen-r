# Meta-analysis: project template (PSY.925)

This template runs straight away, with example data on problem-solving therapy
for depression (an extract from the Metapsy database). Step by step, replace
the example data and texts with your own.

## Getting started

1. Open `meta-analysis-template.Rproj` in RStudio (or the folder in Positron).
2. Once: `install.packages(c("metafor", "testthat", "knitr", "rmarkdown"))`
3. In the console: `source("run_all.R")`

Afterwards the cleaned data are in `data/clean/`, the results in `output/` and
the report as `report.html` in the project folder.

## Structure

| File | Purpose |
|:--|:--|
| `protocol.qmd` | Protocol following PRISMA-P (work package 1) |
| `data/raw/extraction.csv` | Extraction table (work package 2) |
| `data/raw/codebook.md` | Description of every column |
| `01_import.R` | Read in and check the data |
| `02_effect_sizes.R` | Compute effect sizes, combine them per study |
| `03_analysis.R` | Fit the models, save the results |
| `report.qmd` | Report (work package 3) |
| `run_all.R` | runs everything in order |
| `R/` | Functions, one file per topic |
| `tests/` | Tests: `testthat::test_dir("tests/testthat")` |

The functions in `R/` are shared with the German edition of the course book;
their comments are in German.

## Rules

- Files in `data/raw/` are never changed by hand or by a script.
- Every decision that could have gone another way is marked as a "fork" in a
  comment, with the alternative.
