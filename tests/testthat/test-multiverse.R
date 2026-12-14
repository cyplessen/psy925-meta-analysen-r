# Tests für die Multiverse-Funktionen.

source(file.path("..", "..", "R", "multiverse.R"))

make_test_data <- function() {
  set.seed(42)
  k <- 30
  vi <- runif(k, 0.01, 0.1)
  data.frame(
    yi = rnorm(k, mean = 0.5, sd = sqrt(vi + 0.04)),
    vi = vi,
    rob = rep(c(1, 2, 3, 4, 4), length.out = k)
  )
}

test_that("das Raster hat das Produkt der Stufen als Zeilenzahl", {
  grid <- build_specification_grid()
  expect_equal(nrow(grid), 3 * 2 * 3 * 2)
  expect_equal(grid$spec_id, seq_len(nrow(grid)))
  small_grid <- build_specification_grid(tau_estimator = "REML", outliers = "behalten")
  expect_equal(nrow(small_grid), 3 * 2)
})

test_that("jede Spezifikation ist eindeutig ihren Stufen zuzuordnen", {
  grid <- build_specification_grid()
  factor_columns <- grid[, setdiff(names(grid), "spec_id")]
  expect_equal(nrow(unique(factor_columns)), nrow(grid))
})

test_that("eine Spezifikation stimmt mit einer von Hand gerechneten überein", {
  skip_if_not_installed("metafor")
  test_data <- make_test_data()
  ours <- fit_specification(test_data, "rob_4", "behalten", "DL", "keine")
  by_hand <- metafor::rma(yi, vi, data = test_data[test_data$rob == 4, ],
                          method = "DL", test = "knha")
  expect_equal(ours$g, as.numeric(by_hand$b))
  expect_equal(ours$ci_lower, by_hand$ci.lb)
  expect_equal(ours$k, by_hand$k)
})

test_that("zu wenige Studien geben NA statt eines Fehlers", {
  test_data <- make_test_data()[1:2, ]
  result <- fit_specification(test_data, "alle", "entfernen", "REML", "pet_peese")
  expect_true(is.na(result$g))
  expect_equal(result$k, 2)
})

test_that("eine leere Teilmenge gibt NA", {
  test_data <- make_test_data()
  test_data$rob <- 1
  result <- fit_specification(test_data, "rob_4", "behalten", "REML", "keine")
  expect_true(is.na(result$g))
  expect_equal(result$k, 0)
})

test_that("run_multiverse gibt eine Zeile pro Spezifikation zurück", {
  skip_if_not_installed("metafor")
  grid <- build_specification_grid()
  results <- run_multiverse(make_test_data(), grid)
  expect_equal(nrow(results), nrow(grid))
  expect_true(all(c("g", "ci_lower", "ci_upper", "k") %in% names(results)))
})
