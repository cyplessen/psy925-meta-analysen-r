# multiverse.R ----------------------------------------------------------------
#
# Funktionen für eine kleine Multiverse-Meta-Analyse.
#
# Idee: Statt eine Analyse zu rechnen und zu hoffen, dass die eigenen
# Entscheidungen nicht ausschlaggebend waren, rechnen wir alle vertretbaren
# Kombinationen von Entscheidungen und sehen uns die Verteilung der
# Ergebnisse an (Voracek et al., 2019; Plessen et al., 2023).
#
# Aufbau in zwei Schritten:
#   1. build_specification_grid(): Tabelle aller Kombinationen ("Welche
#      Analysen gibt es?")
#   2. fit_specification(): rechnet genau eine Zeile dieser Tabelle
# So lässt sich jede einzelne Spezifikation von Hand nachprüfen.
# -----------------------------------------------------------------------------

#' Tabelle aller Analyse-Spezifikationen bauen
#'
#' @param risk_of_bias Welche Studien nach Risk of Bias eingeschlossen
#'   werden: `"alle"`, `"rob_mind_3"` (mindestens 3 von 4 Kriterien erfüllt),
#'   `"rob_4"` (alle 4 erfüllt).
#' @param outliers Umgang mit Ausreißern: `"behalten"` oder `"entfernen"`.
#' @param tau_estimator Schätzer für tau² (Namen wie in `metafor::rma()`).
#' @param bias_correction `"keine"` oder `"pet_peese"`.
#'
#' @return Ein data.frame mit einer Zeile pro Spezifikation und einer
#'   laufenden Nummer `spec_id`.
#'
#' @examples
#' grid <- build_specification_grid()
#' nrow(grid)
build_specification_grid <- function(
    risk_of_bias = c("alle", "rob_mind_3", "rob_4"),
    outliers = c("behalten", "entfernen"),
    tau_estimator = c("REML", "DL", "PM"),
    bias_correction = c("keine", "pet_peese")) {
  grid <- expand.grid(
    risk_of_bias = risk_of_bias,
    outliers = outliers,
    tau_estimator = tau_estimator,
    bias_correction = bias_correction,
    stringsAsFactors = FALSE
  )
  grid$spec_id <- seq_len(nrow(grid))
  grid[, c("spec_id", setdiff(names(grid), "spec_id"))]
}

#' Eine einzelne Spezifikation rechnen
#'
#' @param study_data Daten mit einer Zeile pro Studie und den Spalten `yi`
#'   (Effektstärke), `vi` (Varianz) und `rob` (0 bis 4).
#' @param risk_of_bias,outliers,tau_estimator,bias_correction Die Stufen
#'   dieser Spezifikation, wie in `build_specification_grid()`.
#'
#' @return Ein data.frame mit einer Zeile: Anzahl Studien `k`, Schätzung `g`
#'   und 95%-Konfidenzintervall. Bleiben weniger als 3 Studien übrig, sind
#'   die Schätzwerte `NA`.
#'
#' @examples
#' # fit_specification(pst_study, "alle", "behalten", "REML", "keine")
fit_specification <- function(study_data,
                              risk_of_bias,
                              outliers,
                              tau_estimator,
                              bias_correction) {
  # Schritt 1: Welche Studien? ------------------------------------------------
  if (risk_of_bias == "rob_mind_3") {
    study_data <- study_data[study_data$rob >= 3, ]
  }
  if (risk_of_bias == "rob_4") {
    study_data <- study_data[study_data$rob == 4, ]
  }

  # Schritt 2: Ausreißer -----------------------------------------------------
  # Ausreißer sind Studien, deren 95%-KI das KI des gepoolten Effekts nicht
  # berührt. Sie werden innerhalb der gewählten Teilmenge bestimmt, weil ein
  # Ausreißer immer relativ zu den übrigen Studien definiert ist.
  if (outliers == "entfernen" && nrow(study_data) >= 3) {
    pooled <- metafor::rma(yi, vi, data = study_data, method = tau_estimator, test = "knha")
    study_lower <- study_data$yi - 1.96 * sqrt(study_data$vi)
    study_upper <- study_data$yi + 1.96 * sqrt(study_data$vi)
    is_outlier <- study_lower > pooled$ci.ub | study_upper < pooled$ci.lb
    study_data <- study_data[!is_outlier, ]
  }

  # Zu wenige Studien: keine Schätzung, aber die Zeile bleibt erhalten,
  # damit man sieht, dass diese Spezifikation nicht rechenbar war.
  if (nrow(study_data) < 3) {
    return(data.frame(k = nrow(study_data), g = NA, ci_lower = NA, ci_upper = NA))
  }

  # Schritt 3: Modell ---------------------------------------------------------
  if (bias_correction == "keine") {
    model <- metafor::rma(yi, vi, data = study_data, method = tau_estimator, test = "knha")
  }
  if (bias_correction == "pet_peese") {
    pet <- metafor::rma(yi, vi, mods = ~ sqrt(vi), data = study_data,
                        method = tau_estimator, test = "knha")
    peese <- metafor::rma(yi, vi, mods = ~ vi, data = study_data,
                          method = tau_estimator, test = "knha")
    # Übliche Regel: Ist der PET-Achsenabschnitt signifikant von null
    # verschieden, gilt PEESE als die bessere Schätzung, sonst PET.
    pet_is_significant <- pet$pval[1] < 0.05
    model <- if (pet_is_significant) peese else pet
  }

  # Bei PET-PEESE ist der Achsenabschnitt (erste Zeile) die Schätzung.
  data.frame(
    k = nrow(study_data),
    g = as.numeric(model$b[1]),
    ci_lower = model$ci.lb[1],
    ci_upper = model$ci.ub[1]
  )
}

#' Alle Spezifikationen einer Tabelle rechnen
#'
#' @param study_data Daten wie in `fit_specification()`.
#' @param specification_grid Tabelle aus `build_specification_grid()`.
#'
#' @return Die Tabelle, ergänzt um `k`, `g`, `ci_lower`, `ci_upper`.
#'
#' @examples
#' # results <- run_multiverse(pst_study, build_specification_grid())
run_multiverse <- function(study_data, specification_grid) {
  fit_row <- function(row_number) {
    spec <- specification_grid[row_number, ]
    fit_specification(
      study_data = study_data,
      risk_of_bias = spec$risk_of_bias,
      outliers = spec$outliers,
      tau_estimator = spec$tau_estimator,
      bias_correction = spec$bias_correction
    )
  }
  estimates <- do.call(rbind, lapply(seq_len(nrow(specification_grid)), fit_row))
  cbind(specification_grid, estimates)
}
