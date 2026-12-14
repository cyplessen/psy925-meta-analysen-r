# Meta-Analysen in R · Meta-Analysis in R (PSY.925)

[![Kursbuch veröffentlichen](https://github.com/cyplessen/psy925-meta-analysen-r/actions/workflows/publish.yml/badge.svg)](https://github.com/cyplessen/psy925-meta-analysen-r/actions/workflows/publish.yml)

**[Kursbuch (Deutsch)](https://cyplessen.github.io/psy925-meta-analysen-r/)** ·
**[Course book (English)](https://cyplessen.github.io/psy925-meta-analysen-r/en/)**

Kursbuch, Folien und Projektvorlage zum Kurs **"Meta-Analysen in R für die
eigene Master- oder Doktorarbeit: Grundlagen und fortgeschrittene Methoden"**,
Universität Graz, Sommersemester 2027. Leitung: Constantin Yves Plessen.

> **Entwurf / Draft.** Der Kurs ist in Arbeit; Inhalte und Termine können sich
> noch ändern. The course is work in progress; contents and dates may change.

*English summary: course book, slides and a project template for a seven-block
seminar on meta-analysis in R, from the research question to network and
multiverse meta-analysis. Every R example runs in the browser. All materials
are available in German and English. This README is in German; the English
course book explains everything students need.*

## Was Sie hier finden

- **Sieben Kapitel, eines pro Block:** von der Forschungsfrage über Suche,
  Extraktion, Pooling und Publikationsbias bis zur Netzwerk- und
  Multiverse-Meta-Analyse.
- **R direkt im Browser:** Alle Beispiele laufen ohne Installation (webR über
  die Quarto-Erweiterung [quarto-live](https://r-wasm.github.io/quarto-live/)).
- **Interaktive Abbildungen** mit Reglern zu Effektstärke, Heterogenität und
  Publikationsbias.
- **Folien** zu jedem Block und eine **Projektvorlage**, die sofort durchläuft.
- **Zwei Sprachen:** Auf jeder Seite wechselt der Umschalter
  "Deutsch | English" zur selben Seite in der anderen Sprache.
- **Ein durchgehendes Beispiel:** Problemlösetherapie bei Depression, 32 Studien
  aus der Metapsy-Datenbank.

## Aufbau

| Ordner / Datei | Inhalt |
|:--|:--|
| `index.qmd`, `01-…qmd` bis `07-…qmd` | Kursbuch: ein Kapitel pro Block |
| `a1-…qmd`, `a2-…qmd` | Anhang: R lokal installieren, Projektvorlage |
| `slides/` | Folien pro Block (revealjs), eigenes Quarto-Projekt |
| `en/` | Englische Ausgabe des Kursbuchs, dieselben Dateinamen |
| `slides-en/` | Englische Folien, dieselben Dateinamen |
| `_widgets/` | Interaktive Abbildungen mit Reglern (Observable JS), für beide Sprachen |
| `styles/` | Aussehen des Buchs und der Sprachumschalter |
| `R/` | Funktionen, die Kursbuch, Folien und Vorlage gemeinsam nutzen |
| `tests/` | Tests für die Funktionen in `R/` |
| `data/` | Kursdatensatz (Auszug aus Metapsy) |
| `data-raw/` | Skripte, die Datensatz und Vorlagen-ZIP erzeugen |
| `vorlagen/` | Projektvorlage für Studierende, deutsch und englisch, mit ZIP |
| `_extensions/` | quarto-live (unverändert übernommen) |

## Lokal bauen

Voraussetzungen: [Quarto](https://quarto.org) ab 1.4, R mit den Paketen
`knitr`, `rmarkdown`, `metafor`.

```bash
./build.sh          # baut Kursbuch und Folien in beiden Sprachen nach _book/
```

Die englische Ausgabe nutzt dieselben Daten, Funktionen und Abbildungen wie
die deutsche. `build.sh` kopiert sie vor dem Rendern nach `en/`; diese Kopien
stehen in `.gitignore`. Einzelne englische Kapitel lassen sich deshalb erst
rendern, nachdem `build.sh` einmal gelaufen ist.

## Zwei Sprachen pflegen

Jede Seite gibt es zweimal mit demselben Dateinamen: `04-pooling.qmd` und
`en/04-pooling.qmd`, `slides/04-pooling.qmd` und `slides-en/04-pooling.qmd`.
Wer einen Text ändert, ändert ihn in beiden Dateien. Der R-Code in `R/` und
die Beschriftungen der interaktiven Abbildungen in `_widgets/` liegen nur
einmal vor.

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
(`.github/workflows/publish.yml`). In den Einstellungen des Repositorys muss
unter *Settings → Pages → Source* **GitHub Actions** gewählt sein.

## Entwurf

Solange der Kurs nicht fertig ist, steht auf jeder Seite und Folie ein
Entwurfs-Hinweis, und die Seiten bitten Suchmaschinen, sie nicht aufzunehmen
(`noindex`). Beides kommt aus `styles/draft-banner.html` und den vier
`_quarto.yml`-Dateien; die Datei beschreibt, wie man es für Version 1.0
entfernt.

## Daten

`data/depression_psyctr.csv` ist ein Auszug aus der Metapsy-Datenbank
"Psychotherapy vs. control for adult depression"
(<https://github.com/metapsy-project/data-depression-psyctr>,
<https://doi.org/10.5281/zenodo.7254845>). Stand des Downloads:
`data-raw/depression_psyctr_download_info.txt`. Bitte bei Verwendung die
Quelle zitieren.

## Zitieren

Wenn Sie die Materialien verwenden, zitieren Sie bitte dieses Repository. Die
Angaben stehen in `CITATION.cff`; GitHub zeigt dafür rechts oben den Knopf
"Cite this repository".

## Fremde Bestandteile

- `_extensions/r-wasm/live/` ist die Quarto-Erweiterung
  [quarto-live](https://github.com/r-wasm/quarto-live) (MIT-Lizenz, unverändert).
- Die Daten stammen aus dem [Metapsy-Projekt](https://www.metapsy.org) und
  bleiben unter dessen Bedingungen.
- Die interaktive Abbildung zu Cohens d ist angelehnt an die Darstellung von
  Kristoffer Magnusson (<https://rpsychologist.com/cohend/>), aber neu
  geschrieben.

## Fehler melden

Fehler und Vorschläge bitte als
[Issue](https://github.com/cyplessen/psy925-meta-analysen-r/issues).
