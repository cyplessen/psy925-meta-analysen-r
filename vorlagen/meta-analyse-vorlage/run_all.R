# run_all.R -------------------------------------------------------------------
#
# Zweck:   Führt die gesamte Analyse in der richtigen Reihenfolge aus.
# Input:   data/raw/extraktion.csv
# Output:  data/clean/, output/, bericht.html, output/session_info.txt
#
# Warum ein eigenes Skript? Damit die ganze Analyse mit einem Befehl neu
# gerechnet werden kann: source("run_all.R"). Wenn das in einer frischen
# R-Sitzung ohne Fehler durchläuft, ist die Analyse reproduzierbar.
# -----------------------------------------------------------------------------

source("01_import.R")
source("02_effect_sizes.R")
source("03_analysis.R")

# Der Bericht liest die gespeicherten Ergebnisse ein und stellt sie dar.
# Wer Quarto nicht installiert hat, bekommt hier eine Meldung statt eines
# Abbruchs; die Ergebnisse in output/ sind dann trotzdem vollständig.
quarto_is_available <- nzchar(Sys.which("quarto"))
if (quarto_is_available) {
  system2("quarto", c("render", "bericht.qmd"))
} else {
  message("Quarto wurde nicht gefunden: bericht.qmd bitte in RStudio mit 'Render' erzeugen.")
}

# Paketversionen festhalten, damit die Analyse auch später nachvollziehbar ist.
writeLines(capture.output(sessionInfo()), "output/session_info.txt")
