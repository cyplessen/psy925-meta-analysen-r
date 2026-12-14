# Tests für die Netzwerk-Hilfsfunktionen.

source(file.path("..", "..", "R", "network.R"))

test_that("Kontrastmatrix hat +1, -1 und keine Spalte für die Referenz", {
  x <- build_contrast_matrix(c("cbt", "pst", "cbt"), c("wl", "wl", "cau"), reference = "wl")
  expect_equal(colnames(x), c("cau", "cbt", "pst"))
  expect_equal(unname(x[1, ]), c(0, 1, 0))
  expect_equal(unname(x[3, ]), c(-1, 1, 0))
})

test_that("unbekannte Referenz gibt einen Fehler", {
  expect_error(build_contrast_matrix("a", "b", reference = "z"))
})

test_that("das Netzwerkmodell findet simulierte Effekte wieder", {
  skip_if_not_installed("metafor")
  set.seed(1)
  # Wahrheit: A = 0.6 und B = 0.2 gegenüber der Referenz C, also A - B = 0.4.
  # A und B wurden nie direkt verglichen.
  n_per_comparison <- 200
  treatment_1 <- rep(c("A", "B"), each = n_per_comparison)
  treatment_2 <- rep("C", 2 * n_per_comparison)
  true_effect <- rep(c(0.6, 0.2), each = n_per_comparison)
  vi <- rep(0.02, 2 * n_per_comparison)
  yi <- rnorm(2 * n_per_comparison, mean = true_effect, sd = sqrt(vi))

  x <- build_contrast_matrix(treatment_1, treatment_2, reference = "C")
  model <- metafor::rma(yi, vi, mods = x, intercept = FALSE)
  indirect <- compare_treatments(model, "A", "B", reference = "C")
  expect_equal(indirect$estimate, 0.4, tolerance = 0.05)
  direct_a <- compare_treatments(model, "A", "C", reference = "C")
  expect_equal(direct_a$estimate, 0.6, tolerance = 0.05)
})
