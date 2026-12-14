# 02_effect_sizes.R -----------------------------------------------------------
#
# Zweck:   Berechnet Hedges g für jede Zeile und fasst mehrere Effektstärken
#          derselben Studie zu einer zusammen.
# Input:   data/clean/extraktion_geprueft.csv
# Output:  data/clean/effect_sizes.csv        (eine Zeile pro Effektstärke)
#          data/clean/effect_sizes_study.csv  (eine Zeile pro Studie)
# Ablauf:  Schritt 2 von 3 (siehe run_all.R)
# -----------------------------------------------------------------------------

library(metafor)

extraction <- read.csv("data/clean/extraktion_geprueft.csv")

# Hedges g ------------------------------------------------------------------
# escalc() berechnet g (yi) und seine Varianz (vi) aus Mittelwerten, SDs und n.
effect_sizes <- escalc(
  measure = "SMD",
  m1i = mean_arm1, sd1i = sd_arm1, n1i = n_arm1,
  m2i = mean_arm2, sd2i = sd_arm2, n2i = n_arm2,
  data = extraction
)

# Vorzeichen: In den Beispieldaten sind niedrige Werte gut (Depression).
# Wir drehen das Vorzeichen um, damit ein positives g "Vorteil für die
# Intervention" bedeutet.
# ANPASSEN: Wenn bei Ihrem Outcome hohe Werte gut sind, diese Zeile löschen.
# Bei gemischten Instrumenten brauchen Sie eine Spalte, die die Richtung angibt.
effect_sizes$yi <- -effect_sizes$yi

# Ein Effekt pro Studie ---------------------------------------------------------
# Gabelung: Mehrere Effektstärken derselben Studie sind nicht unabhängig.
# Wir fassen sie zusammen und nehmen dafür eine Korrelation von 0.6 an.
# Alternativen: rho = 0.5 oder 0.8 (Sensitivitätsanalyse), eine feste
# Auswahlregel (ein Instrument pro Studie) oder ein Drei-Ebenen-Modell
# mit allen Effekten (Kursbuch, Block 5).
assumed_correlation <- 0.6
effect_sizes_study <- aggregate(effect_sizes, cluster = study, rho = assumed_correlation)

write.csv(as.data.frame(effect_sizes), "data/clean/effect_sizes.csv", row.names = FALSE)
write.csv(as.data.frame(effect_sizes_study), "data/clean/effect_sizes_study.csv", row.names = FALSE)

message(
  "02_effect_sizes: ", nrow(effect_sizes), " Effektstärken berechnet, ",
  nrow(effect_sizes_study), " Studien nach dem Zusammenfassen."
)
