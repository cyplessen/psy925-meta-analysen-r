# Tests für compute_hedges_g(). Ausführen mit: testthat::test_dir("tests/testthat")

source(file.path("..", "..", "R", "effect_sizes.R"))

test_that("gleiche Mittelwerte ergeben g = 0", {
  result <- compute_hedges_g(10, 5, 30, 10, 5, 30)
  expect_equal(result$g, 0)
})

test_that("Vorzeichen: niedrigere Werte in der Intervention ergeben positives g", {
  result <- compute_hedges_g(8, 5, 30, 10, 5, 30, lower_is_better = TRUE)
  expect_gt(result$g, 0)
  result_flipped <- compute_hedges_g(8, 5, 30, 10, 5, 30, lower_is_better = FALSE)
  expect_equal(result_flipped$g, -result$g)
})

test_that("Ergebnis stimmt mit metafor::escalc() überein", {
  skip_if_not_installed("metafor")
  ours <- compute_hedges_g(12, 6, 40, 15, 7, 35, lower_is_better = FALSE)
  theirs <- metafor::escalc(
    measure = "SMD",
    m1i = 12, sd1i = 6, n1i = 40,
    m2i = 15, sd2i = 7, n2i = 35
  )
  # metafor nutzt die exakte Korrektur J, wir die übliche Näherung:
  # Unterschiede erst in der vierten Nachkommastelle.
  expect_equal(ours$g, as.numeric(theirs$yi), tolerance = 1e-3)
  expect_equal(ours$g_se, sqrt(as.numeric(theirs$vi)), tolerance = 1e-3)
})

test_that("Ergebnis stimmt mit den Metapsy-Werten überein", {
  data_path <- file.path("..", "..", "data", "depression_psyctr.csv")
  skip_if_not(file.exists(data_path))
  metapsy <- read.csv(data_path)
  msd_rows <- metapsy[metapsy$outcome_type == "msd", ][1:20, ]
  ours <- compute_hedges_g(
    msd_rows$mean_arm1, msd_rows$sd_arm1, msd_rows$n_arm1,
    msd_rows$mean_arm2, msd_rows$sd_arm2, msd_rows$n_arm2
  )
  expect_equal(ours$g, msd_rows$g, tolerance = 1e-2)
})

test_that("SE wird mit größerer Stichprobe kleiner", {
  small <- compute_hedges_g(8, 5, 20, 10, 5, 20)
  large <- compute_hedges_g(8, 5, 200, 10, 5, 200)
  expect_lt(large$g_se, small$g_se)
})
