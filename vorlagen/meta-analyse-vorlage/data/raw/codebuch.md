# Codebuch zu extraktion.csv

Eine Zeile pro Vergleich und Outcome (z. B. eine Studie mit zwei Fragebögen hat
zwei Zeilen). Die Spaltennamen folgen dem Metapsy-Datenstandard:
<https://docs.metapsy.org/data-preparation/format/>

Die Beispieldaten sind ein Auszug aus der Metapsy-Datenbank "Psychotherapie vs.
Kontrolle bei Depression" (<https://doi.org/10.5281/zenodo.7254845>): alle
Vergleiche mit Problemlösetherapie, für die Mittelwerte und SDs vorliegen.
Die vollständige Liste der Codes steht in der Metapsy-Dokumentation.

ANPASSEN: Ersetzen Sie die Beispieldaten durch Ihre eigenen und beschreiben Sie
hier jede Spalte so genau, dass eine zweite Person gleich kodieren würde.

| Spalte | Bedeutung | Werte |
|:--|:--|:--|
| study | Erstautor:in und Jahr | Text, z. B. "Arean, 1993" |
| year | Publikationsjahr | Zahl |
| country | Region der Studie | Kürzel laut Metapsy, z. B. us, uk, eu |
| condition_arm1 | Intervention | hier immer pst (Problemlösetherapie) |
| condition_arm2 | Kontrollbedingung | wl = Warteliste, cau = Care as usual, other ctr = andere Kontrolle |
| instrument | Messinstrument des Outcomes | z. B. bdi-1, phq-9, hdrs-17 |
| rating | Wer hat gemessen? | self-report, clinician |
| mean_arm1, sd_arm1, n_arm1 | Mittelwert, SD, n der Intervention nach Behandlungsende | Zahlen |
| mean_arm2, sd_arm2, n_arm2 | Mittelwert, SD, n der Kontrolle nach Behandlungsende | Zahlen |
| format | Format der Behandlung | z. B. ind = einzeln, grp = Gruppe, gsh = angeleitete Selbsthilfe, tel = Telefon |
| target_group | Zielgruppe | Kürzel laut Metapsy, z. B. adul = Erwachsene, old = ältere Erwachsene |
| n_sessions_arm1 | Anzahl Sitzungen der Intervention | Zahl |
| sg | Angemessene Sequenzgenerierung | 1 = ja, 0 = nein oder unklar |
| ac | Verdeckte Zuteilung | 1 = ja, 0 = nein oder unklar |
| ba | Verblindete Outcome-Erhebung | 1 = ja, 0 = nein oder unklar, sr = Selbstbericht |
| itt | Intention-to-treat-Analyse | 1 = ja, 0 = nein oder unklar |
| rob | Anzahl erfüllter Kriterien | 0 bis 4, höher = geringeres Verzerrungsrisiko |

Hinweis zur Richtung: Bei allen Instrumenten in den Beispieldaten bedeuten
niedrige Werte weniger Depression.
