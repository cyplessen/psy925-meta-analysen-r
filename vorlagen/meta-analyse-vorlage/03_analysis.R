# 03_analysis.R ---------------------------------------------------------------
#
# Zweck:   Rechnet die Hauptanalyse und die Sensitivitätsanalysen und
#          speichert die Modelle für den Bericht.
# Input:   data/clean/effect_sizes_study.csv, data/clean/effect_sizes.csv
# Output:  output/models.rds, output/results_overview.csv,
#          output/multiverse_results.csv
# Ablauf:  Schritt 3 von 3 (siehe run_all.R)
# -----------------------------------------------------------------------------

library(metafor)
source("R/multiverse.R")

effect_sizes_study <- read.csv("data/clean/effect_sizes_study.csv")
effect_sizes <- read.csv("data/clean/effect_sizes.csv")

# Hauptanalyse ---------------------------------------------------------------
# Gabelungen:
# - Random-Effects statt Fixed-Effect, weil sich die Studien in Population,
#   Format und Kontrollbedingung unterscheiden.
# - REML als tau²-Schätzer (Alternativen: "DL", "PM").
# - Hartung-Knapp-Korrektur (test = "knha"), weil sie bei wenigen Studien
#   ehrlichere Konfidenzintervalle gibt als der z-Test.
main_model <- rma(
  yi, vi,
  data = effect_sizes_study,
  method = "REML", test = "knha",
  slab = study
)

# Small-Study-Effekte --------------------------------------------------------
# Mehrere Verfahren, weil jedes andere Annahmen macht (Kursbuch, Block 5).
egger_test <- regtest(main_model)
pet_model <- rma(yi, vi, mods = ~ sqrt(vi), data = effect_sizes_study,
                 method = "REML", test = "knha")
peese_model <- rma(yi, vi, mods = ~ vi, data = effect_sizes_study,
                   method = "REML", test = "knha")

# Sensitivitätsanalysen -----------------------------------------------------
# 1. Nur Studien mit geringem Verzerrungsrisiko (alle 4 Kriterien erfüllt).
# ANPASSEN: Mit RoB 2 stattdessen z. B. subset = rob2_overall == "low".
low_risk_model <- rma(yi, vi, data = effect_sizes_study, subset = rob == 4,
                      method = "REML", test = "knha")

# 2. Alle Effektstärken im Drei-Ebenen-Modell statt zusammengefasst.
three_level_model <- rma.mv(
  yi, vi,
  random = ~ 1 | study / es_id,
  data = effect_sizes,
  test = "t"
)

# Übersicht für den Bericht --------------------------------------------------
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
  summarise_model("Hauptanalyse (Random-Effects)", main_model),
  summarise_model("PET (Achsenabschnitt)", pet_model),
  summarise_model("PEESE (Achsenabschnitt)", peese_model),
  summarise_model("Nur geringes Verzerrungsrisiko", low_risk_model),
  summarise_model("Drei-Ebenen-Modell (alle Effekte)", three_level_model)
)

# Multiverse -----------------------------------------------------------------
# ANPASSEN: Die Faktoren in R/multiverse.R an die Gabelungen Ihres eigenen
# Projekts anpassen. Die Tests in tests/ prüfen danach, ob das Raster stimmt.
multiverse_results <- run_multiverse(effect_sizes_study, build_specification_grid())

# Speichern ------------------------------------------------------------------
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

message("03_analysis: Modelle gerechnet und in output/ gespeichert.")
print(results_overview)
