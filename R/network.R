# network.R -------------------------------------------------------------------
#
# Hilfsfunktionen für eine einfache Netzwerk-Meta-Analyse mit metafor.
#
# Warum selbst bauen, wenn es netmeta gibt? Damit man sieht, was eine
# Netzwerk-Meta-Analyse im Kern ist: eine Meta-Regression, in der jede
# Behandlung eine eigene Spalte bekommt. Im eigenen Projekt nutzen Sie
# netmeta; die Funktionen hier dienen dem Verständnis.
#
# Einschränkung: Die Funktionen gelten nur für Studien mit zwei Armen.
# Mehrarmige Studien brauchen eine Kovarianz zwischen ihren Vergleichen;
# das übernimmt netmeta automatisch.
# -----------------------------------------------------------------------------

#' Kontrastmatrix für eine Netzwerk-Meta-Analyse bauen
#'
#' Jede Zeile ist ein Vergleich "Behandlung 1 gegen Behandlung 2". Die Matrix
#' hat eine Spalte pro Behandlung (außer der Referenz): +1 für Behandlung 1,
#' -1 für Behandlung 2, sonst 0. Die Regressionsgewichte sind dann die
#' Effekte jeder Behandlung gegenüber der Referenz.
#'
#' @param treatment_1,treatment_2 Vektoren mit den Namen der beiden
#'   Behandlungen jedes Vergleichs.
#' @param reference Name der Referenzbehandlung (z. B. `"wl"`).
#'
#' @return Eine Matrix mit einer Zeile pro Vergleich und einer benannten
#'   Spalte pro Behandlung außer der Referenz.
#'
#' @examples
#' build_contrast_matrix(
#'   treatment_1 = c("cbt", "pst", "cbt"),
#'   treatment_2 = c("wl", "wl", "cau"),
#'   reference = "wl"
#' )
build_contrast_matrix <- function(treatment_1, treatment_2, reference) {
  all_treatments <- sort(unique(c(treatment_1, treatment_2)))
  if (!reference %in% all_treatments) {
    stop("Die Referenz '", reference, "' kommt in den Daten nicht vor.")
  }
  other_treatments <- setdiff(all_treatments, reference)

  contrast_matrix <- matrix(
    0,
    nrow = length(treatment_1),
    ncol = length(other_treatments),
    dimnames = list(NULL, other_treatments)
  )
  for (treatment in other_treatments) {
    contrast_matrix[treatment_1 == treatment, treatment] <- 1
    contrast_matrix[treatment_2 == treatment, treatment] <- -1
  }
  contrast_matrix
}

#' Den Effekt zwischen zwei Behandlungen aus dem Netzwerkmodell ablesen
#'
#' @param network_model Ein mit `metafor::rma()` und der Kontrastmatrix aus
#'   `build_contrast_matrix()` geschätztes Modell (ohne Achsenabschnitt).
#' @param treatment,comparator Namen der beiden Behandlungen. Das Ergebnis
#'   ist der Effekt von `treatment` gegenüber `comparator`.
#' @param reference Die Referenz, mit der das Modell gebaut wurde.
#'
#' @return Ein data.frame mit Schätzung und 95%-Konfidenzintervall.
#'
#' @examples
#' # compare_treatments(network_model, "cbt", "pst", reference = "wl")
compare_treatments <- function(network_model, treatment, comparator, reference) {
  # Spaltennamen des Modells ohne ein eventuelles Präfix der Matrix
  treatment_names <- colnames(network_model$X)

  # Der Vergleich ist eine Linearkombination der Koeffizienten:
  # +1 für treatment, -1 für comparator. Die Referenz hat keinen eigenen
  # Koeffizienten (ihr Effekt gegen sich selbst ist 0).
  combination <- rep(0, length(treatment_names))
  names(combination) <- treatment_names
  if (treatment != reference) combination[treatment] <- 1
  if (comparator != reference) combination[comparator] <- -1

  # Das Netzwerk-Modell hat keinen Achsenabschnitt, newmods deckt also alle
  # Koeffizienten ab.
  prediction <- predict(network_model, newmods = unname(combination))
  data.frame(
    comparison = paste(treatment, "vs.", comparator),
    estimate = prediction$pred,
    ci_lower = prediction$ci.lb,
    ci_upper = prediction$ci.ub
  )
}
