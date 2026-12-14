# Meta-Analyse: Projektvorlage (PSY.925)

Diese Vorlage läuft sofort durch, mit Beispieldaten zur Problemlösetherapie bei
Depression (Auszug aus der Metapsy-Datenbank). Ersetzen Sie Schritt für Schritt
die Beispieldaten und Texte durch Ihre eigenen.

## Start

1. `meta-analyse-vorlage.Rproj` in RStudio öffnen (oder den Ordner in Positron).
2. Einmalig: `install.packages(c("metafor", "testthat", "knitr", "rmarkdown"))`
3. In der Konsole: `source("run_all.R")`

Danach liegen die bereinigten Daten in `data/clean/`, die Ergebnisse in
`output/` und der Bericht als `bericht.html` im Projektordner.

## Aufbau

| Datei | Zweck |
|:--|:--|
| `protokoll.qmd` | Protokoll nach PRISMA-P (Arbeitspaket 1) |
| `data/raw/extraktion.csv` | Extraktionstabelle (Arbeitspaket 2) |
| `data/raw/codebuch.md` | Beschreibung jeder Spalte |
| `01_import.R` | Daten einlesen und prüfen |
| `02_effect_sizes.R` | Effektstärken berechnen, pro Studie zusammenfassen |
| `03_analysis.R` | Modelle rechnen, Ergebnisse speichern |
| `bericht.qmd` | Bericht (Arbeitspaket 3) |
| `run_all.R` | führt alles in Reihenfolge aus |
| `R/` | Funktionen, eine Datei pro Thema |
| `tests/` | Tests: `testthat::test_dir("tests/testthat")` |

## Regeln

- Dateien in `data/raw/` werden nie von Hand oder per Skript verändert.
- Jede Entscheidung, die auch anders hätte ausfallen können, steht als
  "Gabelung" im Kommentar, mit der Alternative.
