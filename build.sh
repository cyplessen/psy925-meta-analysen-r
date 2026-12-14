#!/usr/bin/env bash
# Baut die ganze Kurs-Website nach _book/:
#   1. das Kursbuch (Quarto-Buch im Hauptordner)
#   2. die Folien (eigenes Quarto-Projekt in slides/)
# Die Folien werden danach nach _book/slides/ kopiert, damit die Links
# "Folien" in den Kapiteln funktionieren.
set -euo pipefail

quarto render
quarto render slides
mkdir -p _book/slides
cp -r slides/_slides/. _book/slides/
echo "Fertig: _book/index.html"
