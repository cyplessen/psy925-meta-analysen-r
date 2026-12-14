# effect_sizes.R --------------------------------------------------------------
#
# Funktionen, um Hedges g und seinen Standardfehler aus Mittelwerten,
# Standardabweichungen und Stichprobengrößen zu berechnen.
#
# Warum selbst schreiben, wenn metafor::escalc() das kann? Damit man im Kurs
# jede Zeile der Formel nachvollziehen kann. Im eigenen Projekt nutzen Sie
# danach escalc(); die Tests zeigen, dass beide dasselbe Ergebnis liefern.
# -----------------------------------------------------------------------------

#' Hedges g aus Mittelwerten und Standardabweichungen berechnen
#'
#' Berechnet die standardisierte Mittelwertsdifferenz zweier Gruppen mit
#' Kleinstichproben-Korrektur (Hedges g) und ihren Standardfehler.
#'
#' @param mean_1,sd_1,n_1 Mittelwert, SD und n der Interventionsgruppe.
#' @param mean_2,sd_2,n_2 Mittelwert, SD und n der Kontrollgruppe.
#' @param lower_is_better `TRUE`, wenn niedrige Werte gut sind (z. B. ein
#'   Depressionsfragebogen). Dann wird das Vorzeichen umgedreht, sodass ein
#'   positives g immer "Vorteil für die Intervention" bedeutet. So ist es
#'   auch in der Metapsy-Datenbank.
#'
#' @return Ein data.frame mit den Spalten `g` und `g_se`.
#'
#' @examples
#' compute_hedges_g(
#'   mean_1 = 12, sd_1 = 6, n_1 = 50,
#'   mean_2 = 15, sd_2 = 6, n_2 = 50,
#'   lower_is_better = TRUE
#' )
compute_hedges_g <- function(mean_1, sd_1, n_1,
                             mean_2, sd_2, n_2,
                             lower_is_better = TRUE) {
  # Gepoolte SD: beide Gruppen tragen nach ihrer Größe bei.
  sd_pooled <- sqrt(
    ((n_1 - 1) * sd_1^2 + (n_2 - 1) * sd_2^2) / (n_1 + n_2 - 2)
  )

  cohens_d <- (mean_1 - mean_2) / sd_pooled

  # Cohens d überschätzt den Effekt in kleinen Stichproben leicht.
  # Der Faktor J korrigiert das (Hedges & Olkin, 1985).
  correction_j <- 1 - 3 / (4 * (n_1 + n_2) - 9)
  hedges_g <- correction_j * cohens_d

  # Varianz von g: Gabelung! Es gibt mehrere gebräuchliche Näherungen.
  # Wir nehmen die von metafor::escalc() (vtype = "LS"), damit die Werte
  # mit dem Paket übereinstimmen.
  variance_g <- 1 / n_1 + 1 / n_2 + hedges_g^2 / (2 * (n_1 + n_2))

  if (lower_is_better) {
    hedges_g <- -hedges_g
  }

  data.frame(g = hedges_g, g_se = sqrt(variance_g))
}
