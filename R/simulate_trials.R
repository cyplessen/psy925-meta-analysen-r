# simulate_trials.R -----------------------------------------------------------
#
# Simuliert eine Sammlung randomisierter Studien mit bekannter Wahrheit.
#
# Warum simulieren? Bevor wir echte Daten analysieren, prüfen wir, ob unsere
# Analyse eine Wahrheit wiederfindet, die wir selbst festgelegt haben. Wenn
# das nicht klappt, liegt der Fehler im Code und nicht in den Daten.
# -----------------------------------------------------------------------------

#' Randomisierte Studien mit bekanntem wahren Effekt simulieren
#'
#' Jede Studie bekommt einen eigenen wahren Effekt, gezogen aus einer
#' Normalverteilung mit Mittelwert `true_effect` und Standardabweichung `tau`
#' (das Random-Effects-Modell). Dann werden für jede Studie Patient:innen in
#' zwei Gruppen simuliert und Mittelwerte und SDs berichtet, wie in einem
#' Artikel.
#'
#' @param n_studies Anzahl der Studien.
#' @param true_effect Mittlerer wahrer Effekt (standardisiert, positiv =
#'   Vorteil für die Intervention).
#' @param tau Standardabweichung der wahren Effekte zwischen Studien.
#'   `tau = 0` entspricht dem Fixed-Effect-Modell.
#' @param n_min,n_max Kleinste und größte Gruppengröße.
#' @param seed Startwert für den Zufallsgenerator, damit alle dasselbe sehen.
#'
#' @return Ein data.frame mit einer Zeile pro Studie: `study`, `true_g`,
#'   und Mittelwert, SD und n für beide Gruppen. Niedrige Werte sind gut,
#'   wie bei einem Depressionsfragebogen.
#'
#' @examples
#' simulate_trials(n_studies = 5, true_effect = 0.5, tau = 0.2)
simulate_trials <- function(n_studies,
                            true_effect,
                            tau,
                            n_min = 20,
                            n_max = 150,
                            seed = 2027) {
  set.seed(seed)

  study_effects <- rnorm(n_studies, mean = true_effect, sd = tau)
  group_sizes <- sample(n_min:n_max, size = n_studies, replace = TRUE)

  # Depressionswerte auf einer Skala mit SD 10 rund um 20 Punkte. Die
  # Interventionsgruppe liegt um (wahrer Effekt × 10) Punkte niedriger.
  simulate_one_study <- function(effect, n) {
    control_scores <- rnorm(n, mean = 20, sd = 10)
    treated_scores <- rnorm(n, mean = 20 - effect * 10, sd = 10)
    data.frame(
      mean_arm1 = mean(treated_scores), sd_arm1 = sd(treated_scores), n_arm1 = n,
      mean_arm2 = mean(control_scores), sd_arm2 = sd(control_scores), n_arm2 = n
    )
  }

  study_rows <- Map(simulate_one_study, study_effects, group_sizes)
  trials <- do.call(rbind, study_rows)

  data.frame(
    study = paste("Studie", seq_len(n_studies)),
    true_g = study_effects,
    trials
  )
}
