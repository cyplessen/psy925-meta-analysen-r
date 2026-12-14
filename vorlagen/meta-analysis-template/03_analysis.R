# 03_analysis.R ---------------------------------------------------------------
#
# Purpose: Fits the main analysis and the sensitivity analyses and saves the
#          models for the report.
# Input:   data/clean/effect_sizes_study.csv, data/clean/effect_sizes.csv
# Output:  output/models.rds, output/results_overview.csv,
#          output/multiverse_results.csv
# Order:   Step 3 of 3 (see run_all.R)
# -----------------------------------------------------------------------------

library(metafor)
source("R/multiverse.R")

effect_sizes_study <- read.csv("data/clean/effect_sizes_study.csv")
effect_sizes <- read.csv("data/clean/effect_sizes.csv")

# Main analysis ----------------------------------------------------------------
# Forks:
# - Random-effects instead of fixed-effect, because the studies differ in
#   population, format and control condition.
# - REML as the tau² estimator (alternatives: "DL", "PM").
# - Hartung-Knapp adjustment (test = "knha"), because with few studies it
#   gives more honest confidence intervals than the z test.
main_model <- rma(
  yi, vi,
  data = effect_sizes_study,
  method = "REML", test = "knha",
  slab = study
)

# Small-study effects ----------------------------------------------------------
# Several methods, because each makes different assumptions (course book, block 5).
egger_test <- regtest(main_model)
pet_model <- rma(yi, vi, mods = ~ sqrt(vi), data = effect_sizes_study,
                 method = "REML", test = "knha")
peese_model <- rma(yi, vi, mods = ~ vi, data = effect_sizes_study,
                   method = "REML", test = "knha")

# Sensitivity analyses ---------------------------------------------------------
# 1. Only studies at low risk of bias (all 4 criteria met).
# ADAPT: With RoB 2 use e.g. subset = rob2_overall == "low" instead.
low_risk_model <- rma(yi, vi, data = effect_sizes_study, subset = rob == 4,
                      method = "REML", test = "knha")

# 2. All effect sizes in a three-level model instead of combined.
three_level_model <- rma.mv(
  yi, vi,
  random = ~ 1 | study / es_id,
  data = effect_sizes,
  test = "t"
)

# Overview for the report ------------------------------------------------------
summarise_model <- function(label, model) {
  data.frame(
    analysis = label,
    k = model$k,
    g = round(as.numeric(model$b[1]), 2),
    ci_lower = round(model$ci.lb[1], 2),
    ci_upper = round(model$ci.ub[1], 2)
  )
}
results_overview <- rbind(
  summarise_model("Main analysis (random-effects)", main_model),
  summarise_model("PET (intercept)", pet_model),
  summarise_model("PEESE (intercept)", peese_model),
  summarise_model("Low risk of bias only", low_risk_model),
  summarise_model("Three-level model (all effects)", three_level_model)
)

# Multiverse -------------------------------------------------------------------
# ADAPT: Change the factors in R/multiverse.R to the forks of your own
# project. The tests in tests/ then check whether the grid is right.
multiverse_results <- run_multiverse(effect_sizes_study, build_specification_grid())

# Save -------------------------------------------------------------------------
dir.create("output", showWarnings = FALSE)
saveRDS(
  list(
    main_model = main_model,
    egger_test = egger_test,
    low_risk_model = low_risk_model,
    three_level_model = three_level_model
  ),
  "output/models.rds"
)
write.csv(results_overview, "output/results_overview.csv", row.names = FALSE)
write.csv(multiverse_results, "output/multiverse_results.csv", row.names = FALSE)

message("03_analysis: models fitted and saved in output/.")
print(results_overview)
