# 01_prepare_metapsy_data.R ---------------------------------------------------
#
# Zweck:   Lädt den Metapsy-Datensatz "Psychotherapie vs. Kontrolle bei
#          Depression" und speichert eine schlanke, gut lesbare Kopie für den
#          Kurs.
# Input:   https://github.com/metapsy-project/data-depression-psyctr (data.csv)
# Output:  data/depression_psyctr.csv
# Ablauf:  Wird einmal vor dem Semester ausgeführt, nicht von den Studierenden.
#
# Warum eine Kopie statt direkt aus dem Netz laden? Im Browser (webR) ist eine
# Datei im selben Repository am zuverlässigsten, und alle arbeiten mit genau
# demselben Stand der Daten, auch wenn Metapsy die Datenbank aktualisiert.
#
# Quelle: Metapsy-Projekt, https://doi.org/10.5281/zenodo.7254845
# -----------------------------------------------------------------------------

source_url <- paste0(
  "https://raw.githubusercontent.com/metapsy-project/",
  "data-depression-psyctr/master/data.csv"
)

# Die Originaldatei ist ein europäisches CSV: Semikolon als Trenner,
# Komma als Dezimalzeichen. Deshalb read.csv2().
raw_data <- read.csv2(source_url, na.strings = c("NA", ""))

# Nur die Spalten, die im Kurs vorkommen. Die Namen folgen dem
# Metapsy-Datenstandard (https://docs.metapsy.org/data-preparation/format/),
# damit Studierende diesen Standard gleich kennenlernen.
columns_to_keep <- c(
  "study", "year", "country",
  "condition_arm1", "condition_arm2", "multi_arm1", "multi_arm2",
  "outcome_type", "instrument", "rating",
  "mean_arm1", "sd_arm1", "n_arm1",
  "mean_arm2", "sd_arm2", "n_arm2",
  ".g", ".g_se",
  "format", "target_group", "diagnosis", "recruitment",
  "percent_women", "mean_age", "n_sessions_arm1",
  "sg", "ac", "ba", "itt", "rob"
)
course_data <- raw_data[, columns_to_keep]

# Spalten mit Punkt am Anfang sind in R umständlich zu tippen.
# Wir benennen sie um und sagen im Kurs, woher sie kommen.
names(course_data)[names(course_data) == ".g"] <- "g"
names(course_data)[names(course_data) == ".g_se"] <- "g_se"

# Eine eindeutige ID pro Zeile (= pro Effektstärke). Wir brauchen sie später
# für Drei-Ebenen-Modelle, in denen mehrere Effekte pro Studie vorkommen.
course_data$es_id <- seq_len(nrow(course_data))
course_data <- course_data[, c("es_id", setdiff(names(course_data), "es_id"))]

dir.create("data", showWarnings = FALSE)
write.csv(course_data, "data/depression_psyctr.csv", row.names = FALSE)

writeLines(
  c(
    paste("Heruntergeladen am:", Sys.Date()),
    paste("Zeilen:", nrow(course_data)),
    paste("Studien:", length(unique(course_data$study)))
  ),
  "data-raw/depression_psyctr_download_info.txt"
)
