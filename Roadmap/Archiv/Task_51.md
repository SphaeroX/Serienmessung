# Task_51: Laderzelle durch allgemeine Stationsmitglieder ersetzen

## Ziel

Die Laderzelle als eigener Typ entfällt. Was sie konnte, entsteht aus zwei allgemeinen Eigenschaften jedes Gruppenmitglieds:

- **„Jedes Teil“** (`coupled`): Das Mitglied bearbeitet jedes Teil der Station, statt sich die Teile mit den anderen zu teilen (Lader, Handhabung, Teile einer Einheit).
- **„×n“** (`count`): Das Mitglied steht für n gleiche Maschinen; bei „Jedes Teil“ sind es n Teile pro eigenem Zyklus. Beides teilt die Zeit pro Teil durch n.

Taktzeit einer Station = max(1 ÷ Σ(n ÷ t) der teilenden Mitglieder, max(t ÷ n) der Mitglieder mit „Jedes Teil“).

- Nur teilende Mitglieder: Parallelstation wie bisher (×n zählt als n Maschinen).
- Nur „Jedes Teil“: bisherige Station „wartet auf die langsamste Maschine“ (die Stationsoption entfällt).
- Gemischt: bisherige Laderzelle, auch mit ungleichen Maschinen; Ressourcenkarte mit Auslastung, Wartezeit, Engpass und bei einer Maschinenart der Tabelle 1–6 Maschinen mit n*.

Der Schrittmerker „Wartezeit, zählt nicht“ gilt in der Linienanalyse für jede Station (vorher nur in Laderzellen).

## Entscheidungen

- Keine Rückwärtskompatibilität alter Datenbanken und Backups nötig (App noch kaum genutzt, Nutzerentscheidung). Migration v19 fügt `coupled` und `member_count` hinzu und übernimmt nur Lader und Faktoren; alte Spalten bleiben ungenutzt.
- Ungleiche Maschinen in einer gemischten Station bleiben möglich (Nutzer hat solche Zellen).
- Der Begriff „Laderzelle“ verschwindet aus Oberfläche, README und Website.

## Erkenntnisse für Folge-Agenten

- Rechenkern `lib/group/domain/station_resources.dart` (vorher `loader_cell.dart`), Karte `station_resources_card.dart`, Report-Texte `MixedStationLabels` (`LineReportLabels.mixed`). Tests: `tests/group/domain/station_resources_test.dart`, `mixed_station_line_test.dart`, `tests/group/data/station_member_data_test.dart`, `tests/group/presentation/mixed_station_screen_test.dart`, `tests/export/group_report_mixed_test.dart`, `group_mixed_export_test.dart`, `group_report_count_test.dart`.
- Entfernt bzw. umgeschrieben (Nutzerentscheidung „Laderzelle raus“): `waiting_station_data_test.dart` (Stationsoption gibt es nicht mehr; Übergabe der Option beim Verlassen der Station entfällt), Rollenwechsel-Tests der Laderzelle, „Option nur am ersten Mitglied“ (jetzt: gemischte Station). Die Rechenbeispiele aus Task_37 (88/44/32/32 s, n* = 3) und ungleiche Maschinen sind weiter abgedeckt.
- `QueryResultSet` aus sqflite ist schreibgeschützt: wer Zeilen in einer Schleife ändert, kopiert erst mit `List.of`.
- `lib/l10n` trägt unter Windows das Ordnerattribut „schreibgeschützt“; `flutter gen-l10n` bricht dann ab. Vorher `attrib -R lib\l10n`, danach wieder `+R`.
- Bekannter, schon vorher vorhandener Wackeltest: `change_mode_screen_test.dart` „a machine becomes a time study in its place“ (Datenbank wird geschlossen, während der Gruppen-Screen noch lädt); scheitert auch auf dem Stand vor Task_51.
- Review (Fable 5.2) nach der Umsetzung, behoben: Sonderzyklen eines Mitglieds mit „jedes Teil“ und ×n wirken pro Teil (`effective(Zeit / n, Regeln)`, wie die Simulation; Excel `('Blatt'!B8/n+extra)/Verfügbarkeit`), Durchlaufzeit der wartenden Station = längster eigener Zyklus, Obergrenze `Study.maxCount` = 99 (Dialog, `setCount`, Backup, Clamp in `LineAnalysis`), Migration v19 übernimmt nur den passenden Faktor, veraltete Doku/Kommentare/Testnamen, toter Key `toggleCellLoader` im Bereichs-Test. Offen gelassen (Kleinigkeiten): Sonderzyklen eines ×n-Mitglieds heißen in Listen „Name (1)“; die Excel-Stationszeile eines einzelnen ×n-Mitglieds zeigt kein „(×n)“.
