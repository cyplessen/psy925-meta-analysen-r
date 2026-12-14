# 02_effect_sizes.R -----------------------------------------------------------
#
# Purpose: Computes Hedges' g for every row and combines several effect sizes
#          from the same study into one.
# Input:   data/clean/extraction_checked.csv
# Output:  data/clean/effect_sizes.csv        (one row per effect size)
#          data/clean/effect_sizes_study.csv  (one row per study)
# Order:   Step 2 of 3 (see run_all.R)
# -----------------------------------------------------------------------------

library(metafor)

extraction <- read.csv("data/clean/extraction_checked.csv")

# Hedges' g --------------------------------------------------------------------
# escalc() computes g (yi) and its variance (vi) from means, SDs and n.
# Recent versions of metafor warn when |g| > 2. That is a plausibility check:
# look at such rows in the full text (was an SE copied instead of an SD?).
effect_sizes <- escalc(
  measure = "SMD",
  m1i = mean_arm1, sd1i = sd_arm1, n1i = n_arm1,
  m2i = mean_arm2, sd2i = sd_arm2, n2i = n_arm2,
  data = extraction
)

# Sign: in the example data low scores are good (depression).
# We flip the sign so that a positive g means "advantage for the
# intervention".
# ADAPT: If high scores are good for your outcome, delete this line.
# With mixed instruments you need a column that gives the direction.
effect_sizes$yi <- -effect_sizes$yi

# One effect per study ---------------------------------------------------------
# Fork: several effect sizes from the same study are not independent.
# We combine them and assume a correlation of 0.6 for this.
# Alternatives: rho = 0.5 or 0.8 (sensitivity analysis), a fixed selection
# rule (one instrument per study) or a three-level model with all effects
# (course book, block 5).
assumed_correlation <- 0.6
effect_sizes_study <- aggregate(effect_sizes, cluster = study, rho = assumed_correlation)

write.csv(as.data.frame(effect_sizes), "data/clean/effect_sizes.csv", row.names = FALSE)
write.csv(as.data.frame(effect_sizes_study), "data/clean/effect_sizes_study.csv", row.names = FALSE)

message(
  "02_effect_sizes: computed ", nrow(effect_sizes), " effect sizes, ",
  nrow(effect_sizes_study), " studies after combining."
)
