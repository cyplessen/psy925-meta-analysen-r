# 01_import.R -----------------------------------------------------------------
#
# Zweck:   Liest die Extraktionstabelle ein und prüft sie auf typische Fehler.
# Input:   data/raw/extraktion.csv
# Output:  data/clean/extraktion_geprueft.csv
# Ablauf:  Schritt 1 von 3 (siehe run_all.R)
# -----------------------------------------------------------------------------

extraction <- read.csv("data/raw/extraktion.csv")

# Prüfungen ------------------------------------------------------------------
# Warum hier und nicht später? Tippfehler bei der Extraktion (ein fehlendes
# Komma, vertauschte Spalten) fallen in den Ergebnissen oft nicht auf. Hier
# bricht das Skript sofort mit einer klaren Meldung ab.

required_columns <- c(
  "study", "condition_arm1", "condition_arm2", "instrument",
  "mean_arm1", "sd_arm1", "n_arm1", "mean_arm2", "sd_arm2", "n_arm2", "rob"
)
missing_columns <- setdiff(required_columns, names(extraction))
if (length(missing_columns) > 0) {
  stop("In extraktion.csv fehlen Spalten: ", paste(missing_columns, collapse = ", "))
}

has_negative_sd <- any(extraction$sd_arm1 <= 0 | extraction$sd_arm2 <= 0, na.rm = TRUE)
if (has_negative_sd) {
  stop("Mindestens eine Standardabweichung ist null oder negativ.")
}

has_tiny_group <- any(extraction$n_arm1 < 2 | extraction$n_arm2 < 2, na.rm = TRUE)
if (has_tiny_group) {
  stop("Mindestens eine Gruppe hat weniger als 2 Personen.")
}

number_columns <- c("mean_arm1", "sd_arm1", "n_arm1", "mean_arm2", "sd_arm2", "n_arm2")
rows_with_missing_numbers <- which(!complete.cases(extraction[, number_columns]))
if (length(rows_with_missing_numbers) > 0) {
  stop(
    "Fehlende Werte in den Zeilen: ",
    paste(rows_with_missing_numbers, collapse = ", "),
    ". Studien ohne Mittelwerte brauchen einen eigenen Rechenweg (Kursbuch, Block 3)."
  )
}

# Eine eindeutige Nummer pro Effektstärke, für Drei-Ebenen-Modelle.
extraction$es_id <- seq_len(nrow(extraction))

dir.create("data/clean", showWarnings = FALSE, recursive = TRUE)
write.csv(extraction, "data/clean/extraktion_geprueft.csv", row.names = FALSE)

message(
  "01_import: ", nrow(extraction), " Effektstärken aus ",
  length(unique(extraction$study)), " Studien eingelesen und geprüft."
)
