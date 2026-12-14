#!/usr/bin/env bash
# Baut die ganze Kurs-Website nach _book/:
#   1. das deutsche Kursbuch (Quarto-Buch im Hauptordner)        -> _book/
#   2. die deutschen Folien (eigenes Quarto-Projekt in slides/)  -> _book/slides/
#   3. das englische Kursbuch (Quarto-Buch in en/)               -> _book/en/
#   4. die englischen Folien (Quarto-Projekt in slides-en/)      -> _book/en/slides/
#
# Die englische Ausgabe nutzt dieselben Daten, Funktionen, Stile und
# interaktiven Abbildungen wie die deutsche. Damit sie nur einmal im
# Repository liegen, werden sie vor dem Rendern nach en/ kopiert
# (diese Kopien stehen in .gitignore und werden nie von Hand bearbeitet).
set -euo pipefail

shared_folders="data R styles _widgets _extensions"

# 1. Deutsches Buch
quarto render

# 2. Deutsche Folien
quarto render slides
mkdir -p _book/slides
cp -r slides/_slides/. _book/slides/

# 3. Englisches Buch
for folder in $shared_folders; do
  rm -rf "en/$folder"
  cp -r "$folder" "en/$folder"
done
mkdir -p en/vorlagen
if [ -f vorlagen/meta-analysis-template.zip ]; then
  cp vorlagen/meta-analysis-template.zip en/vorlagen/
fi
quarto render en
mkdir -p _book/en
cp -r en/_book/. _book/en/

# 4. Englische Folien (sobald vorhanden)
if [ -f slides-en/_quarto.yml ]; then
  quarto render slides-en
  mkdir -p _book/en/slides
  cp -r slides-en/_slides/. _book/en/slides/
fi

echo "Fertig: _book/index.html (Deutsch), _book/en/index.html (English)"
