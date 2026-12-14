# 02_build_template_zip.R -----------------------------------------------------
#
# Zweck:   Baut die Projektvorlage für Studierende als ZIP-Datei.
# Input:   vorlagen/meta-analyse-vorlage/ und vorlagen/meta-analysis-template/
#          (Skripte, Protokoll, Bericht, Daten; deutsch und englisch)
#          R/ und tests/ (Funktionen und Tests des Kursbuchs)
# Output:  vorlagen/meta-analyse-vorlage.zip, vorlagen/meta-analysis-template.zip
# Ablauf:  Nach jeder Änderung an der Vorlage oder an R/ neu ausführen.
#
# Warum kopieren statt doppelt pflegen? Die Funktionen in R/ sollen in
# Kursbuch und Vorlage identisch sein. Sie liegen deshalb nur einmal im
# Repository und werden erst beim Bauen in die Vorlage kopiert.
# -----------------------------------------------------------------------------

#' Eine Vorlage als ZIP-Datei bauen
#'
#' @param template_name Name des Vorlagenordners in `vorlagen/`; die ZIP-Datei
#'   bekommt denselben Namen.
#'
#' @return Unsichtbar der Pfad der ZIP-Datei.
build_template_zip <- function(template_name) {
  template_source <- file.path("vorlagen", template_name)
  zip_path <- file.path("vorlagen", paste0(template_name, ".zip"))

  # In einem temporären Ordner zusammenstellen, damit im Repository keine
  # Kopien von R/ und tests/ liegen bleiben.
  build_root <- file.path(tempdir(), "template_build")
  unlink(build_root, recursive = TRUE)
  dir.create(build_root)
  invisible(file.copy(template_source, build_root, recursive = TRUE))
  build_directory <- file.path(build_root, template_name)

  # Erzeugte Dateien gehören nicht in die Vorlage.
  unlink(file.path(build_directory, "output"), recursive = TRUE)
  unlink(file.path(build_directory, "data", "clean"), recursive = TRUE)
  unlink(list.files(build_directory, pattern = "\\.html$", full.names = TRUE))

  invisible(file.copy("R", build_directory, recursive = TRUE))
  invisible(file.copy("tests", build_directory, recursive = TRUE))

  unlink(zip_path)
  previous_directory <- setwd(build_root)
  utils::zip(zipfile = file.path(previous_directory, zip_path), files = template_name, flags = "-rq")
  setwd(previous_directory)

  message("Vorlage gebaut: ", zip_path)
  invisible(zip_path)
}

# Die deutsche und die englische Vorlage; R/ und tests/ sind in beiden gleich.
build_template_zip("meta-analyse-vorlage")
build_template_zip("meta-analysis-template")
