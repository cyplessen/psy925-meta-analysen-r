# _common.R -------------------------------------------------------------------
#
# Gemeinsame Vorbereitung für alle Foliensätze: Daten laden und ein
# einheitliches, ruhiges Aussehen der Abbildungen festlegen.
# Wird in jedem Foliensatz im ersten Code-Block mit source() geladen.
# -----------------------------------------------------------------------------

library(metafor)

depression <- read.csv("../data/depression_psyctr.csv")
source("../R/effect_sizes.R")
source("../R/multiverse.R")

# Das durchgehende Beispiel: Problemlösetherapie, ein Effekt pro Studie.
pst <- subset(depression, condition_arm1 == "pst")
pst_es <- escalc(yi = g, sei = g_se, data = pst)
pst_study <- aggregate(pst_es, cluster = study, rho = 0.6)
random_model <- rma(yi, vi, data = pst_study, method = "REML", test = "knha", slab = study)

accent_colour <- "#1a7f6e"
muted_colour <- "grey60"

#' Einheitliche Grafikeinstellungen setzen
#'
#' Helle waagrechte Hilfslinien, keine Rahmen, große Schrift für den Beamer.
set_slide_par <- function() {
  par(
    mar = c(4.5, 4.5, 1, 1), cex = 1.3, las = 1, bty = "n",
    col.axis = "grey30", col.lab = "grey20", family = "sans"
  )
}

#' Waagrechte Hilfslinien einzeichnen
add_horizontal_grid <- function() {
  grid(nx = NA, ny = NULL, col = "grey88", lty = 1)
}
