# Meta-Analysen in R (PSY.925)

Kursbuch und Folien zum Kurs **"Meta-Analysen in R für die eigene Master- oder
Doktorarbeit: Grundlagen und fortgeschrittene Methoden"**, Universität Graz,
Sommersemester 2027. Leitung: Constantin Yves Plessen.

Website: <https://cyplessen.github.io/psy925-meta-analysen-r/>

Alle R-Beispiele im Kursbuch laufen direkt im Browser (webR über die
Quarto-Erweiterung [quarto-live](https://r-wasm.github.io/quarto-live/)).

## Aufbau

| Ordner / Datei | Inhalt |
|:--|:--|
| `index.qmd`, `01-…qmd` bis `07-…qmd` | Kursbuch: ein Kapitel pro Block |
| `a1-…qmd`, `a2-…qmd` | Anhang: R lokal installieren, Projektvorlage |
| `slides/` | Folien pro Block (revealjs), eigenes Quarto-Projekt |
| `R/` | Funktionen, die Kursbuch, Folien und Vorlage gemeinsam nutzen |
| `tests/` | Tests für die Funktionen in `R/` |
| `data/` | Kursdatensatz (Auszug aus Metapsy) |
| `data-raw/` | Skripte, die Datensatz und Vorlagen-ZIP erzeugen |
| `vorlagen/` | Projektvorlage für Studierende und ihr ZIP |
| `_extensions/` | quarto-live (unverändert übernommen) |

## Lokal bauen

Voraussetzungen: [Quarto](https://quarto.org) ab 1.4, R mit den Paketen
`knitr`, `rmarkdown`, `metafor`.

```bash
./build.sh          # baut Kursbuch und Folien nach _book/
```

Die interaktiven Zellen funktionieren nur über einen Webserver, nicht beim
Öffnen der HTML-Datei per Doppelklick: `quarto preview` verwenden.

Tests:

```r
testthat::test_dir("tests/testthat")
```

Nach Änderungen an `R/` oder an der Vorlage das ZIP neu bauen:

```r
source("data-raw/02_build_template_zip.R")
```

## Veröffentlichen

Jeder Push auf `main` baut die Seite und veröffentlicht sie über GitHub Pages
(`.github/workflows/publish.yml`). Einmalig muss in den Einstellungen des
Repositorys unter *Settings → Pages → Source* **GitHub Actions** gewählt sein.

## Daten

`data/depression_psyctr.csv` ist ein Auszug aus der Metapsy-Datenbank
"Psychotherapy vs. control for adult depression"
(<https://github.com/metapsy-project/data-depression-psyctr>,
<https://doi.org/10.5281/zenodo.7254845>). Stand des Downloads:
`data-raw/depression_psyctr_download_info.txt`. Bitte bei Verwendung die
Quelle zitieren.
