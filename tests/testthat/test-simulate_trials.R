# Tests für simulate_trials().

source(file.path("..", "..", "R", "simulate_trials.R"))
source(file.path("..", "..", "R", "effect_sizes.R"))

test_that("eine Zeile pro Studie", {
  trials <- simulate_trials(n_studies = 12, true_effect = 0.5, tau = 0.2)
  expect_equal(nrow(trials), 12)
})

test_that("eine einzelne Studie funktioniert", {
  trials <- simulate_trials(n_studies = 1, true_effect = 0.5, tau = 0.2)
  expect_equal(nrow(trials), 1)
})

test_that("tau = 0 ergibt identische wahre Effekte", {
  trials <- simulate_trials(n_studies = 10, true_effect = 0.4, tau = 0)
  expect_true(all(trials$true_g == 0.4))
})

test_that("gleicher seed, gleiche Daten", {
  expect_identical(
    simulate_trials(5, 0.5, 0.2, seed = 1),
    simulate_trials(5, 0.5, 0.2, seed = 1)
  )
})

test_that("das Random-Effects-Modell findet die Wahrheit wieder", {
  skip_if_not_installed("metafor")
  trials <- simulate_trials(
    n_studies = 300, true_effect = 0.5, tau = 0.2, n_min = 100, n_max = 200
  )
  effects <- compute_hedges_g(
    trials$mean_arm1, trials$sd_arm1, trials$n_arm1,
    trials$mean_arm2, trials$sd_arm2, trials$n_arm2
  )
  model <- metafor::rma(yi = effects$g, sei = effects$g_se, method = "REML")
  expect_equal(as.numeric(model$b), 0.5, tolerance = 0.05)
  expect_equal(sqrt(model$tau2), 0.2, tolerance = 0.05)
})
