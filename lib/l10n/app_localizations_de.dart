// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'CycleScope';

  @override
  String get createStudy => 'Studie erstellen';

  @override
  String get newStudyTitle => 'Neue Studie';

  @override
  String get nameLabel => 'Name';

  @override
  String get descriptionLabel => 'Beschreibung (optional)';

  @override
  String get modeSection => 'Studienmodus';

  @override
  String get modeSimple => 'Einfach';

  @override
  String get modeSimpleDesc => 'Standard-Stoppuhr mit Runden';

  @override
  String get modeSimpleInfo =>
      'Eine klassische Stoppuhr. Jeder Rundendruck schließt die aktuelle Runde ab und startet die nächste. Keine Schritte nötig.';

  @override
  String get modeTimeStudy => 'Zeitstudie';

  @override
  String get modeTimeStudyDesc => 'Feste Abfolge definierter Schritte';

  @override
  String get modeTimeStudyInfo =>
      'Du definierst eine feste Abfolge von Schritten. Schritt 1 ist sofort beim Start aktiv. Jeder Druck springt zum nächsten Schritt; nach dem letzten Schritt beginnt ein neuer Zyklus mit Schritt 1. Ideal für sich wiederholende, geordnete Abläufe.';

  @override
  String get modeStepTimer => 'Schritt-Timer';

  @override
  String get modeStepTimerDesc =>
      'Schritte in beliebiger Reihenfolge antippen, Zeit pro Schritt';

  @override
  String get modeStepTimerInfo =>
      'Tippe einen beliebigen Schritt an, um seine Zeit zu messen. Die Zeit läuft immer für den zuletzt angetippten Schritt. Praktisch, wenn die Reihenfolge variiert.';

  @override
  String get modeVideo => 'Video-Studie';

  @override
  String get modeVideoDesc =>
      'Video importieren und die Schritte beim Markieren festlegen';

  @override
  String get modeVideoInfo =>
      'Importiere ein aufgenommenes Video und spiele es ab. Schritte musst du vorher nicht anlegen: Im ersten Zyklus beginnt jeder Marker einen neuen Schritt. Am Ende des Zyklus „Zyklus fertig“ tippen und die Schritte benennen. Weitere Marker folgen dann Zyklus für Zyklus diesen Schritten. Anschließend kannst du die Schritte für eine Live-Zeitstudie übernehmen.';

  @override
  String get modeBadgeSimple => 'EINFACH';

  @override
  String get modeBadgeTimeStudy => 'ZEITSTUDIE';

  @override
  String get modeBadgeStepTimer => 'SCHRITT-TIMER';

  @override
  String get modeBadgeVideo => 'VIDEO';

  @override
  String get howItWorks => 'So funktioniert es';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get stepsLabel => 'Schritte (einer pro Zeile)';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String get nameRequired => 'Bitte einen Namen eingeben';

  @override
  String get stepsRequired => 'Bitte mindestens einen Schritt eingeben';

  @override
  String defaultStudyName(String number) {
    return 'Zeitstudie #$number';
  }

  @override
  String get emptyStudies =>
      'Noch keine Studien. Erstelle deine erste Zeitstudie.';

  @override
  String get createdLabel => 'Erstellt';

  @override
  String get activeLabel => 'Aktiv';

  @override
  String get cyclesLabel => 'ZYKLEN';

  @override
  String get lapsLabel => 'RUNDEN';

  @override
  String get measurementsLabel => 'ZEITEN';

  @override
  String get create => 'Erstellen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteStudy => 'Studie löschen';

  @override
  String deleteStudyConfirm(String name) {
    return '„$name“ inklusive aller Messungen löschen?';
  }

  @override
  String get totalLabel => 'GESAMT';

  @override
  String get stepLabel => 'SCHRITT';

  @override
  String get lapLabel => 'RUNDE';

  @override
  String lapNumber(int number) {
    return 'Runde $number';
  }

  @override
  String cycleNumber(int number) {
    return 'Zyklus $number';
  }

  @override
  String stepOf(int index, int count) {
    return 'Schritt $index von $count';
  }

  @override
  String nextStep(String name) {
    return 'Nächster: $name';
  }

  @override
  String get ready => 'Bereit';

  @override
  String get paused => 'PAUSIERT';

  @override
  String get recording => 'AUFNAHME';

  @override
  String get specialTimeRunning => 'SONDERZEIT';

  @override
  String get specialTime => 'Sonderzeit';

  @override
  String get noTimesYet =>
      'Noch keine Zeiten. Start drücken – Schritt 1 beginnt sofort.';

  @override
  String get start => 'START';

  @override
  String get stop => 'STOPP';

  @override
  String get resume => 'WEITER';

  @override
  String get next => 'NÄCHSTER';

  @override
  String get lap => 'RUNDE';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get resetConfirm =>
      'Aufnahme beenden und den unvollendeten Schritt verwerfen?';

  @override
  String get specialShort => 'HALTEN\nSONDERZEIT';

  @override
  String get specialTimeNote => 'Notiz zur Sonderzeit';

  @override
  String get specialTimeNoteHint => 'Was ist passiert? (optional)';

  @override
  String get save => 'Speichern';

  @override
  String get rebootInterrupted =>
      'Das Gerät wurde während der Aufnahme neu gestartet. Abgeschlossene Zeiten bleiben erhalten, der unvollendete Schritt wurde verworfen.';

  @override
  String get recordingInProgress => 'Aufnahme läuft';

  @override
  String recordingInProgressText(String name) {
    return '„$name“ wird noch aufgenommen. Fortsetzen?';
  }

  @override
  String get open => 'Öffnen';

  @override
  String get discard => 'Verwerfen';

  @override
  String get recBadge => 'REC';

  @override
  String get tabLive => 'Live';

  @override
  String get replaceVideoTitle => 'Video ersetzen?';

  @override
  String get replaceVideoBody =>
      'Die erfassten Zyklen gehören zum bisherigen Video. Löschen oder behalten?';

  @override
  String get keepCycles => 'Behalten';

  @override
  String get deleteCycles => 'Zyklen löschen';

  @override
  String get tabMark => 'Markieren';

  @override
  String get tabCycles => 'Zyklen';

  @override
  String get tabLaps => 'Runden';

  @override
  String get incomplete => 'unvollständig';

  @override
  String get deleteCycle => 'Zyklus löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String deletedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeiten gelöscht',
      one: '1 Zeit gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get editStudy => 'Studie bearbeiten';

  @override
  String get renameStep => 'Schritt umbenennen';

  @override
  String get deleteStep => 'Schritt löschen';

  @override
  String deleteStepConfirm(String name) {
    return 'Schritt „$name“ löschen?';
  }

  @override
  String deleteStepWithTimes(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfasster Zeiten',
      one: '1 erfasster Zeit',
    );
    return 'Schritt „$name“ inklusive $_temp0 löschen?';
  }

  @override
  String get stepsSection => 'Schritte';

  @override
  String get stepsEditHint =>
      'Tippen zum Umbenennen, ziehen zum Umsortieren. Erfasste Zeiten bleiben beim Schritt.';

  @override
  String get stepsEditList => 'Liste';

  @override
  String get stepsEditText => 'Text';

  @override
  String get stepsTextHint =>
      'Eine Zeile pro Schritt. Geänderte Zeilen behalten ihre erfassten Zeiten; entfernte Zeilen löschen ihren Schritt.';

  @override
  String get deleteSteps => 'Schritte löschen';

  @override
  String deleteStepsWithTimes(String steps, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfasster Zeiten',
      one: '1 erfasster Zeit',
    );
    return 'Entfernte Schritte ($steps) inklusive $_temp0 löschen?';
  }

  @override
  String get newStepHint => 'Neuer Schritt';

  @override
  String get addStep => 'Schritt hinzufügen';

  @override
  String get tabAnalysis => 'Auswertung';

  @override
  String get realCycleTime => 'Reale Taktzeit';

  @override
  String get realLapTime => 'Reale Rundenzeit';

  @override
  String get methodMean => 'Mittelwert';

  @override
  String get methodMedian => 'Median';

  @override
  String get methodIqr => 'IQR';

  @override
  String get methodHint =>
      'Mittelwert: alle Zyklen · Median: robust · IQR: Mittelwert ohne Ausreißer (1,5 × IQR)';

  @override
  String completeCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vollständige Zyklen',
      one: '1 vollständiger Zyklus',
    );
    return '$_temp0';
  }

  @override
  String incompleteCycles(int count) {
    return '$count unvollständig';
  }

  @override
  String outliersRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausreißer entfernt',
      one: '1 Ausreißer entfernt',
    );
    return '$_temp0';
  }

  @override
  String get mean => 'Mittelwert';

  @override
  String get median => 'Median';

  @override
  String get minimum => 'Min';

  @override
  String get maximum => 'Max';

  @override
  String get stdDev => 'Std.-abw.';

  @override
  String get cv => 'VarK';

  @override
  String get meanShort => 'Ø';

  @override
  String get medianShort => 'Md';

  @override
  String get specialTimesTotal => 'Sonderzeiten';

  @override
  String get specialTimesExcluded =>
      'Nicht in Schritt- oder Taktzeiten enthalten';

  @override
  String get noTimesShort => 'Keine Zeiten';

  @override
  String get settings => 'Einstellungen';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get design => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get followSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get general => 'Allgemein';

  @override
  String get defaultUnit => 'Standard-Zeiteinheit';

  @override
  String get unitHm => 'HM (Hundertstelminute)';

  @override
  String get unitSeconds => 'Sekunden';

  @override
  String get unitStopwatch => 'mm:ss.SSS';

  @override
  String get unitTmu => 'TMU (MTM)';

  @override
  String get defaultMethod => 'Methode reale Taktzeit';

  @override
  String get vibration => 'Vibration';

  @override
  String get hardwareKeys => 'Hardware-Tasten';

  @override
  String get hardwareKeysHint =>
      'Lautstärke hoch: nächster Schritt (halten: Sonderzeit) · Lautstärke runter: Start/Stopp';

  @override
  String get holdThreshold => 'Haltedauer für Sonderzeit';

  @override
  String get keepScreenOn => 'Bildschirm aktiv halten';

  @override
  String get keepScreenOnHint =>
      'Bildschirmsperre während der Aufnahme verhindern';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationsHint =>
      'Laufenden Schritt anzeigen, wenn die App im Hintergrund ist';

  @override
  String get about => 'Über';

  @override
  String get version => 'Version';

  @override
  String get holdToDictate => 'Zum Diktieren halten';

  @override
  String get listening => 'Höre zu…';

  @override
  String get dictationUnavailable =>
      'Spracherkennung ist nicht verfügbar oder der Mikrofonzugriff wurde verweigert.';

  @override
  String get chooseVideo => 'Video auswählen';

  @override
  String get noVideoYet =>
      'Wähle ein aufgenommenes Video, um die Schritte bei der Wiedergabe zu markieren.';

  @override
  String get videoMissing =>
      'Das Video dieser Studie wurde nicht gefunden. Bitte erneut auswählen.';

  @override
  String get frameBack => 'Vorheriges Bild';

  @override
  String get frameForward => 'Nächstes Bild';

  @override
  String get playbackSpeed => 'Wiedergabetempo';

  @override
  String get undoMarker => 'Letzten Marker entfernen';

  @override
  String get markStart => 'START';

  @override
  String get mark => 'SCHRITT';

  @override
  String get markerBeforeLast =>
      'Diese Position liegt vor dem letzten Marker. Video erst weiter vorspulen.';

  @override
  String get markerAtLast =>
      'Hier liegt schon ein Marker. Video erst weiter vorspulen.';

  @override
  String get videoNotPlayable =>
      'Dieses Video ließ sich nicht öffnen. Es wurde nichts geändert.';

  @override
  String get markerCannotMove =>
      'Ein Marker kann nicht über seine Nachbarn hinaus verschoben werden.';

  @override
  String get tabTimes => 'Zeiten';

  @override
  String get export => 'Exportieren';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportCsvHint => 'Alle Zeiten als Tabelle, öffnet in Excel';

  @override
  String get exportXlsx => 'Excel (.xlsx)';

  @override
  String get exportXlsxHint => 'Zeiten, Zyklen-Matrix und Auswertung';

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get exportStudy => 'Studie';

  @override
  String get exportDescription => 'Beschreibung';

  @override
  String get studyNotes => 'Notizen';

  @override
  String get studyNotesHint => 'z. B. Arbeitsplatz, Schicht, Besonderheiten';

  @override
  String get exportDate => 'Exportiert';

  @override
  String get exportUnit => 'Einheit';

  @override
  String get exportCycle => 'Zyklus';

  @override
  String get exportLap => 'Runde';

  @override
  String get exportStepNo => 'Schritt-Nr.';

  @override
  String get exportStep => 'Schritt';

  @override
  String get exportStart => 'Beginn';

  @override
  String get exportEnd => 'Ende';

  @override
  String get exportDuration => 'Dauer';

  @override
  String get exportType => 'Typ';

  @override
  String get exportNote => 'Notiz';

  @override
  String get exportStepTime => 'Schrittzeit';

  @override
  String get exportSheetTimes => 'Zeiten';

  @override
  String get exportTotal => 'Summe';

  @override
  String get exportComplete => 'Vollständig';

  @override
  String get exportYes => 'ja';

  @override
  String get exportNo => 'nein';

  @override
  String get exportRealTime => 'Reale Zeit';

  @override
  String get exportShare => 'Anteil';

  @override
  String get exportOutliers => 'Entfernte Ausreißer';

  @override
  String get exportPdf => 'PDF-Bericht';

  @override
  String get exportPdfHint =>
      'Druckfertige Auswertung mit Kennzahlen und Zyklen';

  @override
  String get reportTitle => 'Zeitstudien-Bericht';

  @override
  String get reportKeyFigures => 'Kennzahlen';

  @override
  String reportPageOf(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String get reportNoData => 'Keine Zeiten erfasst.';

  @override
  String get data => 'Daten';

  @override
  String get createBackup => 'Backup erstellen';

  @override
  String get createBackupHint =>
      'Alle Studien in eine Datei sichern (ohne Videos)';

  @override
  String get restoreBackup => 'Backup wiederherstellen';

  @override
  String get restoreBackupHint => 'Studien aus einer Backup-Datei importieren';

  @override
  String get restoreChoice =>
      'Studien aus der Datei zu den vorhandenen hinzufügen oder alles ersetzen?';

  @override
  String get restoreMerge => 'Hinzufügen';

  @override
  String get restoreReplace => 'Alles ersetzen';

  @override
  String get restoreReplaceWarning =>
      'Alle Studien auf diesem Gerät werden gelöscht und durch das Backup ersetzt. Das kann nicht rückgängig gemacht werden.';

  @override
  String restoreResult(int imported, int skipped) {
    return '$imported importiert, $skipped bereits vorhanden.';
  }

  @override
  String get restoreVideoHint =>
      'Video-Studien: Video auf diesem Gerät erneut auswählen.';

  @override
  String get restoreInvalid =>
      'Das ist keine gültige Backup-Datei. Es wurde nichts geändert.';

  @override
  String get restoreTooNew =>
      'Dieses Backup stammt aus einer neueren App-Version. Bitte die App aktualisieren.';

  @override
  String newStepName(int number) {
    return 'Schritt $number';
  }

  @override
  String get resetZoom => 'Ganzes Bild zeigen';

  @override
  String get cycleMark => 'ZYKLUS';

  @override
  String get closeCycle => 'Zyklus fertig';

  @override
  String get definingSteps =>
      'Jeder SCHRITT-Marker legt einen Schritt an. Am Ende des Zyklus auf ZYKLUS tippen.';

  @override
  String get firstMarkerHint =>
      'Ersten Marker dort setzen, wo der erste Schritt beginnt';

  @override
  String get nameStepsTitle => 'Schritte benennen';

  @override
  String get useAsTimeStudy => 'Schritte als Live-Zeitstudie übernehmen';

  @override
  String liveStudyName(String name) {
    return '$name (live)';
  }

  @override
  String get closeCycleRejected =>
      'Der Zyklus kann nur nach dem letzten Marker im letzten Schritt abgeschlossen werden.';

  @override
  String get groups => 'Gruppen';

  @override
  String get emptyGroups => 'Noch keine Gruppen';

  @override
  String get emptyGroupsHint =>
      'Gruppen fassen Studien zusammen, zum Beispiel die Maschinen einer Fertigungslinie, in fester Reihenfolge.';

  @override
  String get newGroup => 'Neue Gruppe';

  @override
  String get editGroup => 'Gruppe bearbeiten';

  @override
  String get deleteGroup => 'Gruppe löschen';

  @override
  String deleteGroupConfirm(String name) {
    return 'Gruppe \"$name\" löschen? Ihre Studien bleiben ohne Gruppe erhalten.';
  }

  @override
  String groupStudyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Studien',
      one: '1 Studie',
    );
    return '$_temp0';
  }

  @override
  String get emptyGroupStudies => 'Noch keine Studien in dieser Gruppe';

  @override
  String get addStudies => 'Studien hinzufügen';

  @override
  String get addNewStudy => 'Neue Studie anlegen';

  @override
  String get addExistingStudies => 'Vorhandene Studien hinzufügen';

  @override
  String get addExistingHint =>
      'Studien aus anderen Gruppen werden hierher verschoben.';

  @override
  String get noStudiesToAdd => 'Alle Studien sind bereits in dieser Gruppe.';

  @override
  String get add => 'Hinzufügen';

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get moveToGroup => 'In Gruppe verschieben …';

  @override
  String get copyToGroup => 'In Gruppe kopieren …';

  @override
  String get removeFromGroup => 'Aus Gruppe entfernen';

  @override
  String get addExistingGroup => 'Vorhandene Gruppe hinzufügen';

  @override
  String get addExistingGroupHint =>
      'Sie wird ein Bereich dieser Gruppe, z. B. ein Abschnitt einer Anlage.';

  @override
  String get addNewArea => 'Neuer Bereich';

  @override
  String get addNewAreaHint => 'Eine neue Gruppe innerhalb dieser Gruppe.';

  @override
  String get noGroupsToAdd => 'Hier lässt sich keine Gruppe hinzufügen.';

  @override
  String get areaLabel => 'Bereich';

  @override
  String areaCycleTime(String time) {
    return 'Taktzeit $time';
  }

  @override
  String groupAreaCount(int areas, int studies) {
    String _temp0 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: '$areas Bereiche',
      one: '1 Bereich',
    );
    String _temp1 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: '$studies Studien',
      one: '1 Studie',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get detachFromParent => 'Aus Obergruppe lösen';

  @override
  String deleteGroupStudiesAndAreasOption(int studies, int areas) {
    String _temp0 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: 'die $studies Studien und ',
      one: 'die Studie und ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: 'die $areas Bereiche',
      one: 'den Bereich',
    );
    return 'Auch $_temp0$_temp1 dieser Gruppe löschen';
  }

  @override
  String deleteGroupWithAreasConfirm(String name, int areas, int studies) {
    String _temp0 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: 'ihren $areas Bereichen',
      one: 'ihrem Bereich',
    );
    String _temp1 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: '$studies Studien',
      one: 'einer Studie',
      zero: 'ohne Studien',
    );
    return 'Gruppe \"$name\" mit $_temp0 und $_temp1 inklusive aller Messungen löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String deleteGroupKeepAreasConfirm(String name) {
    return 'Gruppe \"$name\" löschen? Ihre Studien bleiben ohne Gruppe erhalten, ihre Bereiche werden eigenständige Gruppen.';
  }

  @override
  String get groupIntoArea => 'Als Bereich zusammenfassen';

  @override
  String get selectionGapHint =>
      'Nur zusammenhängende Mitglieder lassen sich zu einem Bereich zusammenfassen. Stationen werden immer ganz ausgewählt.';

  @override
  String get dissolveArea => 'Bereich auflösen';

  @override
  String dissolveAreaConfirm(String name) {
    return 'Bereich \"$name\" auflösen? Seine Studien und Bereiche rücken an seine Stelle in diese Gruppe; die Linie bleibt gleich.';
  }

  @override
  String get chooseGroup => 'Gruppe wählen';

  @override
  String get noGroup => 'Keine Gruppe';

  @override
  String copyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String studyCopied(String name) {
    return 'Kopie angelegt: $name';
  }

  @override
  String get reorderHint => 'Am Griff ziehen, um die Reihenfolge zu ändern.';

  @override
  String get revisions => 'Revisionen';

  @override
  String revisionCurrent(int number) {
    return 'Revision $number (aktuell)';
  }

  @override
  String revisionTitle(int number) {
    return 'Revision $number';
  }

  @override
  String lastMeasured(String date) {
    return 'Letzte Messung: $date';
  }

  @override
  String measuredRange(String from, String to) {
    return 'Gemessen $from – $to';
  }

  @override
  String get newRevision => 'Neue Messung beginnen';

  @override
  String get newRevisionHint =>
      'Die Studie erneut messen (z. B. ein Jahr später). Die aktuellen Zeiten werden als Revision archiviert und bleiben zum Vergleich erhalten.';

  @override
  String newRevisionConfirm(int number) {
    return 'Die aktuellen Zeiten bleiben als Revision $number zum Vergleich erhalten. Die Studie beginnt danach leer mit denselben Schritten.';
  }

  @override
  String newRevisionStarted(int number) {
    return 'Revision $number begonnen';
  }

  @override
  String get stopRecordingFirst => 'Zuerst die Aufnahme beenden.';

  @override
  String get noRevisions => 'Noch keine früheren Revisionen.';

  @override
  String get revisionThen => 'Damals';

  @override
  String get revisionNow => 'Jetzt';

  @override
  String get revisionDelta => 'Δ';

  @override
  String get deleteRevision => 'Revision löschen';

  @override
  String deleteRevisionConfirm(int number) {
    return 'Revision $number mit allen Zeiten löschen?';
  }

  @override
  String removedStep(String name) {
    return '$name (entfernt)';
  }

  @override
  String get revisionNoTimes => 'Noch keine Zeiten erfasst.';

  @override
  String staleTitle(int days) {
    return 'Messung ist $days Tage alt';
  }

  @override
  String staleText(String name, String date, int number) {
    return 'Die letzte Zeit von \"$name\" wurde am $date erfasst. Neue Messung beginnen? Die bisherigen Zeiten bleiben als Revision $number zum Vergleich erhalten.';
  }

  @override
  String get staleNewRevision => 'Neue Messung';

  @override
  String get staleContinue => 'Fortsetzen';

  @override
  String get staleDaysSetting => 'Neue Messung vorschlagen';

  @override
  String staleDaysValue(int days) {
    return 'Nach $days Tagen';
  }

  @override
  String get never => 'Nie';

  @override
  String get groupReportTitle => 'Gruppen-Report';

  @override
  String get reportOverview => 'Übersicht';

  @override
  String get exportGroup => 'Gruppe';

  @override
  String get exportPosition => 'Pos.';

  @override
  String get exportCycles => 'Zyklen';

  @override
  String get exportPreviousRevision => 'Vorherige Revision';

  @override
  String get exportRevision => 'Revision';

  @override
  String get exportLastMeasured => 'Letzte Messung';

  @override
  String deviationFrom(int number) {
    return 'Abweichung zu Revision $number';
  }

  @override
  String get exportGroupReport => 'Gruppen-Report exportieren';

  @override
  String get groupPdfHint => 'Übersicht und jede Studie auf eigenen Seiten';

  @override
  String get groupXlsxHint => 'Übersichtsblatt und ein Blatt je Studie';

  @override
  String get lineAnalysis => 'Linienbetrachtung';

  @override
  String get lineTotalLabel => 'Summe der Taktzeiten';

  @override
  String get lineCycleLabel => 'Linientakt (Engpass)';

  @override
  String get lineBottleneckLabel => 'Engpass';

  @override
  String get lineBalanceLabel => 'Austaktungsgrad';

  @override
  String get lineOutputLabel => 'Ausbringung pro Stunde';

  @override
  String get lineStations => 'Stationen';

  @override
  String get lineAreas => 'Bereiche';

  @override
  String get lineAreasHint =>
      'Jeder Bereich für sich und in der Anlage. Antippen öffnet die Linienanalyse des Bereichs.';

  @override
  String lineAreaStations(String from, String to) {
    return 'Stationen $from–$to';
  }

  @override
  String lineAreaStation(String number) {
    return 'Station $number';
  }

  @override
  String get lineAreaEmpty => 'Keine Stationen';

  @override
  String lineAreaOutput(String output) {
    return 'Allein: $output Teile/h';
  }

  @override
  String get lineAreaBottleneck => 'Engpass-Bereich';

  @override
  String get simCalculating => 'Simulation wird berechnet …';

  @override
  String get simFailed => 'Die Simulation konnte nicht berechnet werden.';

  @override
  String simHorizonTooLong(int hours) {
    return 'Höchstens $hours Stunden lassen sich simulieren.';
  }

  @override
  String beforeArea(String name) {
    return 'vor Bereich $name';
  }

  @override
  String areaMachine(String area, String machine) {
    return '$area · $machine';
  }

  @override
  String get lineChartHint =>
      'Stationen in Gruppenreihenfolge, gestapelt nach Schritten. Die gestrichelte Linie markiert den Engpass, der den Takt der Linie bestimmt.';

  @override
  String lineWaiting(String time) {
    return 'Wartezeit: $time';
  }

  @override
  String lineShare(String share) {
    return '$share der Linie';
  }

  @override
  String get lineNotMeasured => 'Keine vollständigen Zyklen';

  @override
  String lineVsPrevious(String delta) {
    return 'ggü. Vorrevision: $delta';
  }

  @override
  String get reportContents => 'Inhalt';

  @override
  String get reportStation => 'Station';

  @override
  String get reportWaiting => 'Wartezeit';

  @override
  String get reportSheet => 'Blatt';

  @override
  String get reportBackToContents => 'Zurück zum Inhalt';

  @override
  String get reportStudies => 'Studien';

  @override
  String get groupFullPdf => 'PDF-Report (vollständig)';

  @override
  String get groupFullPdfHint =>
      'Deckblatt mit Inhaltsverzeichnis, Linienbetrachtung, Übersicht und alle Studien';

  @override
  String get groupFullXlsx => 'Excel (verknüpft)';

  @override
  String get groupFullXlsxHint =>
      'Inhalt mit Links, Linienbetrachtung mit Formeln, Übersicht, ein Blatt je Studie';

  @override
  String get groupCompactPdf => 'PDF (kompakt)';

  @override
  String get groupCompactXlsx => 'Excel (kompakt)';

  @override
  String get addMachine => 'Maschine mit fester Taktzeit';

  @override
  String get addMachineHint =>
      'Durchschnittliche Taktzeit eintragen statt messen';

  @override
  String get averageCycleTime => 'Durchschnittliche Taktzeit';

  @override
  String get invalidTime => 'Eine Zeit größer als 0 eingeben';

  @override
  String get parallelToPrevious => 'Parallel zur vorherigen';

  @override
  String get setCycleTime => 'Taktzeit eintragen …';

  @override
  String get setCycleTimeHint =>
      'Ersetzt die Zeiten dieser Studie. Die bisherigen Zeiten bleiben als Revision erhalten.';

  @override
  String get changeMode => 'Studientyp ändern';

  @override
  String get changeModeHint =>
      'Die Studie behält ihren Namen und ihren Platz in der Gruppe.';

  @override
  String get changeModeTimesWarning =>
      'Alle Zeiten und archivierten Revisionen dieser Studie werden gelöscht.';

  @override
  String get changeModeConfirm => 'Typ ändern';

  @override
  String get lineLeadLabel => 'Durchlaufzeit eines Teils';

  @override
  String lineParallelMachines(int count) {
    return '$count Maschinen parallel';
  }

  @override
  String get failureRisk => 'Ausfallrisiko';

  @override
  String get failureRiskHint =>
      'Ausbringung der Linie, während eine Maschine ausfällt. Parallele Maschinen übernehmen einen Teil der Arbeit; eine Station mit nur einer Maschine legt die ganze Linie still, ebenso jede Maschine einer Station, die auf ihre langsamste Maschine wartet.';

  @override
  String singlePointsOfFailure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Stationen ohne Ersatzmaschine: jeder Ausfall legt die Linie still',
      one: '1 Station ohne Ersatzmaschine: ihr Ausfall legt die Linie still',
    );
    return '$_temp0';
  }

  @override
  String outputDuringFailure(String output) {
    return 'Ausbringung während des Ausfalls: $output / h';
  }

  @override
  String get standstill => 'Stillstand';

  @override
  String get noLoss => 'Kein Verlust';

  @override
  String get reportMachine => 'Maschine';

  @override
  String get reportOutputDuring => 'Ausbringung bei Ausfall';

  @override
  String get reportLoss => 'Verlust';

  @override
  String get addBuffer => 'Puffer davor einfügen';

  @override
  String get editBuffer => 'Puffer';

  @override
  String get removeBuffer => 'Entfernen';

  @override
  String get bufferHint =>
      'Lagert Teile nur ein, wenn die nächste Station belegt ist; sonst laufen sie auf dem Band weiter. Ein- und Auslagern kosten die Zeit des Puffers.';

  @override
  String get bufferCapacity => 'Plätze';

  @override
  String get bufferStoreTime => 'Einlagerzeit je Teil';

  @override
  String get bufferRetrieveTime => 'Auslagerzeit je Teil';

  @override
  String get invalidCount => 'Eine ganze Zahl größer als 0 eingeben';

  @override
  String bufferPlaces(int count) {
    return 'Puffer · $count Plätze';
  }

  @override
  String bufferTimes(String store, String retrieve) {
    return 'Ein $store · aus $retrieve';
  }

  @override
  String get bufferMinDwellTime => 'Mindestverweilzeit je Teil (optional)';

  @override
  String get bufferMinDwellHint =>
      'Mit Mindestverweilzeit läuft jedes Teil durch den Puffer und bleibt mindestens so lange darin, z. B. in einem Ofen. Leer lassen für einen Puffer, der nur bei Stau einlagert.';

  @override
  String bufferMinDwell(String time) {
    return 'Mind. $time Verweilzeit';
  }

  @override
  String get shiftLength => 'Schichtlänge';

  @override
  String get failureDuration => 'Angenommene Störungsdauer';

  @override
  String get simulation => 'Simulation';

  @override
  String get simulationHint =>
      'Spielt die Linie mit den realen Taktzeiten durch: parallele Maschinen teilen sich die Arbeit oder warten auf die langsamste, ein Teil wartet, wenn die nächste Station belegt ist, Puffer lagern bei Stau ein und leeren sich wieder.';

  @override
  String get simulationPeriod => 'Zeitraum';

  @override
  String get shift => 'Schicht';

  @override
  String get custom => 'Frei';

  @override
  String get hoursLabel => 'Stunden';

  @override
  String get simulationFailure => 'Störungen';

  @override
  String get noFailure => 'Keine Störung';

  @override
  String get addFailure => 'Störung hinzufügen';

  @override
  String get removeFailure => 'Störung entfernen';

  @override
  String get failureStart => 'Beginn nach [h]';

  @override
  String get failureStartHint => 'Standard: nach einem Viertel';

  @override
  String get failureDurationMinutes => 'Dauer [min]';

  @override
  String get runSimulation => 'Simulieren';

  @override
  String get simPartsNormal => 'Teile ohne Störung';

  @override
  String get simPartsFailure => 'Teile mit Störungen';

  @override
  String get simLost => 'Verlorene Teile';

  @override
  String get simLostWithoutBuffers => 'Verloren ohne Puffer';

  @override
  String buffersSave(int count) {
    return 'Die Puffer retten $count Teile.';
  }

  @override
  String bufferMaxLevel(int max, int end) {
    return 'Max. Füllstand $max, am Ende $end';
  }

  @override
  String bufferMoves(int stores, int retrieves) {
    return '$stores × eingelagert, $retrieves × ausgelagert';
  }

  @override
  String bufferHandling(String time) {
    return 'Handlingzeit $time';
  }

  @override
  String simUtilization(String value) {
    return 'Auslastung $value';
  }

  @override
  String simBlocked(String time) {
    return 'blockiert $time';
  }

  @override
  String simDown(String time) {
    return 'Ausfall $time';
  }

  @override
  String get reportBuffers => 'Verbindungen';

  @override
  String get reportBufferBefore => 'Vor Station';

  @override
  String get simLostWithBuffers => 'Verloren mit Puffer';

  @override
  String simulationNote(int minutes, String period) {
    return 'Simuliert: $minutes min Ausfall in $period';
  }

  @override
  String get addConveyor => 'Transportband davor einfügen';

  @override
  String get conveyorTitle => 'Transportband';

  @override
  String get conveyorHint =>
      'Messen, wie lange ein Teil von der vorigen Station bis hierher braucht, und zählen, wie viele Teile sich auf dem Band stauen können. Ein Puffer an dieser Stelle lagert erst ein, wenn das Band voll ist.';

  @override
  String get conveyorTime => 'Transportzeit';

  @override
  String get conveyorPlaces => 'Teile, die sich stauen können';

  @override
  String conveyorCard(int count) {
    return 'Transportband · $count Plätze';
  }

  @override
  String conveyorTransport(String time) {
    return 'Transportzeit $time';
  }

  @override
  String conveyorMaxLevel(int count) {
    return 'Höchstens $count Teile darauf';
  }

  @override
  String get reportConveyorPlaces => 'Band-Plätze';

  @override
  String get specialCycles => 'Sonderzyklen';

  @override
  String get specialCyclesMenu => 'Sonderzyklen & Stillstände …';

  @override
  String get specialCyclesHint =>
      'Wiederkehrende Zusatzarbeit und geplante Stillstände dieser Maschine, z. B. alle 50 Teile ein Messteil entnehmen oder alle 24 Stunden ein Werkzeugwechsel. Linienbetrachtung, Simulation und Reports berücksichtigen sie.';

  @override
  String get noSpecialCycles => 'Noch keine Sonderzyklen';

  @override
  String get addSpecialCycle => 'Sonderzyklus hinzufügen';

  @override
  String get specialCycleName => 'Name (optional)';

  @override
  String get specialCycleNameHint => 'z. B. Messteil, Werkzeugwechsel';

  @override
  String get everyParts => 'Alle N Teile';

  @override
  String get everyHours => 'Alle X Stunden';

  @override
  String get intervalParts => 'Alle wie viele Teile';

  @override
  String get intervalHours => 'Alle wie viele Stunden';

  @override
  String get extraTime => 'Zusatzzeit';

  @override
  String get stopDuration => 'Stillstandsdauer';

  @override
  String get stopTooLong => 'Der Stillstand muss kürzer als das Intervall sein';

  @override
  String specialEveryParts(int count, String time) {
    return 'Alle $count Teile · +$time';
  }

  @override
  String specialEveryHours(String hours, String time) {
    return 'Alle $hours h · Stillstand $time';
  }

  @override
  String specialCycleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sonderzyklen',
      one: '1 Sonderzyklus',
    );
    return '$_temp0';
  }

  @override
  String lineSpecialIncluded(String name, String time) {
    return '$name: inkl. Sonderzyklen (gemessen $time)';
  }

  @override
  String get specialCycleColumn => 'Sonderzyklus';

  @override
  String get specialRuleColumn => 'Regel';

  @override
  String get specialTimeColumn => 'Zeit';

  @override
  String get specialMeasuredColumn => 'Gemessene Taktzeit';

  @override
  String get specialEffectiveColumn => 'Wirksame Taktzeit';

  @override
  String specialEveryPartsRule(int count) {
    return 'alle $count Teile';
  }

  @override
  String specialEveryHoursRule(String hours) {
    return 'alle $hours h';
  }

  @override
  String get loadDemoData => 'Demo-Daten laden';

  @override
  String get loadDemoDataHint =>
      'Eine Beispiel-Produktionslinie zum Ausprobieren aller Funktionen';

  @override
  String get loadDemoDataConfirm =>
      'Legt eine Beispiel-Produktionslinie als Gruppe an – mit parallelen Maschinen, Puffern, Transportbändern, Sonderzyklen, Revisionen und Sonderzeiten – und dazu eine Rüst-Studie. Deine eigenen Daten bleiben unverändert.';

  @override
  String get load => 'Laden';

  @override
  String demoDataLoaded(String name) {
    return 'Demo-Daten geladen: siehe Gruppe „$name“.';
  }

  @override
  String get demoGroupName => 'Demo: Gehäuselinie';

  @override
  String get demoGroupDescription =>
      'Beispieldaten – vom Rohteil bis zum verpackten Gehäuse';

  @override
  String get demoPlantName => 'Demo: Werk';

  @override
  String get demoPlantDescription =>
      'Beispielanlage – Gehäuselinie und Versand als zwei Bereiche';

  @override
  String get demoShippingName => 'Demo: Versand';

  @override
  String get demoLabeler => 'Etikettierer';

  @override
  String get demoPalletizer => 'Palettierer';

  @override
  String get demoSaw => 'Säge';

  @override
  String get demoBladeChange => 'Sägeblattwechsel';

  @override
  String demoMillingCentre(int n) {
    return 'Bearbeitungszentrum $n';
  }

  @override
  String get demoStepLoadPart => 'Teil einlegen';

  @override
  String get demoStepMill => 'Kontur fräsen';

  @override
  String get demoStepDrill => 'Bohrungen bohren';

  @override
  String get demoStepUnload => 'Entnehmen und entgraten';

  @override
  String get demoChipJam => 'Spänestau beseitigt';

  @override
  String get demoMeasurePart => 'Messteil prüfen';

  @override
  String get demoToolChange => 'Werkzeugwechsel';

  @override
  String get demoWasher => 'Waschanlage';

  @override
  String get demoAssembly => 'Montage';

  @override
  String get demoStepPickHousing => 'Gehäuse greifen';

  @override
  String get demoStepInsertSeal => 'Dichtung einlegen';

  @override
  String get demoStepScrewCover => 'Deckel verschrauben';

  @override
  String get demoStepVisualCheck => 'Sichtprüfung';

  @override
  String get demoMaterialMissing => 'Material fehlt';

  @override
  String demoTestBench(int n) {
    return 'Prüfstand $n';
  }

  @override
  String get demoCalibration => 'Kalibrierung';

  @override
  String get demoPacking => 'Verpacken';

  @override
  String get demoChangeover => 'Demo: Rüsten Bearbeitungszentrum';

  @override
  String get demoStepRemoveFixture => 'Vorrichtung abbauen';

  @override
  String get demoStepCleanTable => 'Tisch reinigen';

  @override
  String get demoStepMountFixture => 'Vorrichtung aufbauen';

  @override
  String get demoStepFirstPart => 'Erstteilprüfung';

  @override
  String get sourceCodeOnGitHub => 'Quellcode auf GitHub';

  @override
  String get linkOpenFailed => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get stationResources => 'Mitglieder der Station';

  @override
  String get coupledToggle => 'Bearbeitet jedes Teil';

  @override
  String get countMenu => 'Anzahl ×n …';

  @override
  String get countMachinesTitle => 'Gleiche Maschinen';

  @override
  String get countMachinesHint =>
      'Für wie viele gleiche Maschinen diese Studie steht. Sie teilen sich die Teile; die Zeiten dieser Studie gelten für jede von ihnen.';

  @override
  String get countPartsTitle => 'Teile pro Zyklus';

  @override
  String get countPartsHint =>
      'Wie viele Teile dieses Mitglied in einem gemessenen Zyklus bewegt.';

  @override
  String get countLabel => 'Anzahl';

  @override
  String get countInvalid => 'Ganze Zahl von 1 bis 99 eingeben';

  @override
  String memberEveryPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bearbeitet jedes Teil · $count Teile pro Zyklus',
      one: 'Bearbeitet jedes Teil',
    );
    return '$_temp0';
  }

  @override
  String memberMachines(int count) {
    return '×$count Maschinen';
  }

  @override
  String get stationResourcesHint =>
      'Ein Teil der Mitglieder dieser Station teilt sich die Teile, die anderen bearbeiten jedes Teil (z. B. Lader, die die Maschinen bedienen). Jedes Mitglied über den ganzen Zyklus messen, Warten als eigene Schritte, und das Warten auf eine Maschine oder auf Material als Wartezeit markieren; Warten, das zum Ablauf gehört (z. B. auf einen anderen Lader auf der Schiene), bleibt unmarkiert.';

  @override
  String get stationResourcesNotMeasured =>
      'Die Station braucht Zeiten für ein Mitglied, das sich die Teile teilt, und für mindestens eins, das jedes Teil bearbeitet.';

  @override
  String get resourceColumn => 'Mitglied';

  @override
  String get perPartColumn => 'Pro Teil';

  @override
  String get utilizationColumn => 'Auslastung';

  @override
  String get waitingPerCycleColumn => 'Warten pro Zyklus';

  @override
  String memberMachineCount(String name, int count) {
    return '$name ×$count';
  }

  @override
  String memberPartsPerCycle(String name, int count) {
    return '$name ($count Teile pro Zyklus)';
  }

  @override
  String get machineOptionsTitle => 'Taktzeit nach Anzahl Maschinen';

  @override
  String get machinesColumn => 'Maschinen';

  @override
  String get stationCycleTime => 'Taktzeit der Station';

  @override
  String machinesBest(int count, String member) {
    return 'Ab $count Maschinen bringt eine weitere nichts mehr: $member bestimmt den Takt.';
  }

  @override
  String get stepWaiting => 'Wartezeit';

  @override
  String get stepWaitingTooltip =>
      'Warten auf eine Maschine oder auf Material: zählt in der Linie nicht zur Stationszeit';

  @override
  String get demoCellMachine => 'Drehmaschine';

  @override
  String demoCellLoader(int n) {
    return 'Lader $n';
  }

  @override
  String get demoCellMagazineLoader => 'Lader 3 (Magazin)';

  @override
  String get demoCellStepChangeByLoader => 'Teilewechsel (Lader 1)';

  @override
  String get demoCellStepEquipByLoader => 'Bestücken (Lader 2)';

  @override
  String get demoCellStepMachining => 'Bearbeitung';

  @override
  String get demoCellStepWaitLoader => 'Warten auf Lader';

  @override
  String get demoCellStepPickBlank => 'Rohteil vom Band nehmen';

  @override
  String get demoCellStepDriveToMachine => 'Fahrt zur Maschine';

  @override
  String get demoCellStepWaitMachine => 'Warten auf Maschine';

  @override
  String get demoCellStepChange => 'Teilewechsel (Doppelgreifer)';

  @override
  String get demoCellStepDriveToBelt => 'Fahrt zum Ausgangsband';

  @override
  String get demoCellStepPutDown => 'Fertigteil ablegen';

  @override
  String get demoCellStepWaitLoader2 => 'Warten auf Lader 2';

  @override
  String get demoCellStepTakeFromMagazine => 'Teile aus dem Magazin nehmen';

  @override
  String get demoCellStepEquip => 'Maschine bestücken';

  @override
  String get demoCellStepDriveBack => 'Fahrt zurück zum Magazin';

  @override
  String get demoCellStepWaitMagazine => 'Warten auf Magazin';

  @override
  String deleteGroupStudiesOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'die $count Studien',
      one: 'die Studie',
    );
    return 'Auch $_temp0 dieser Gruppe löschen';
  }

  @override
  String deleteGroupWithStudiesConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ihre $count Studien',
      one: 'ihre Studie',
    );
    return 'Gruppe \"$name\" und $_temp0 inklusive aller Messungen löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String lineWaitingMachines(int count) {
    return '$count Maschinen parallel, warten auf die langsamste';
  }

  @override
  String get reportWaitsForSlowest => 'wartet auf die langsamste';

  @override
  String get demoCoverPress => 'Deckelpresse';

  @override
  String get demoSealCutter => 'Dichtungsstanze';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get share => 'Teilen';

  @override
  String get importShared => 'Studien oder Gruppen importieren';

  @override
  String importResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Studien importiert.',
      one: '1 Studie importiert.',
      zero: 'Nichts Neues importiert.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waren bereits vorhanden.',
      one: '1 war bereits vorhanden.',
    );
    return '$_temp0';
  }

  @override
  String get importInvalid =>
      'Diese Datei lässt sich nicht importieren. Es wurde nichts geändert.';

  @override
  String get importTooNew =>
      'Diese Datei stammt aus einer neueren App-Version. Bitte aktualisiere die App.';

  @override
  String deleteStudiesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Studien inklusive aller Messungen löschen?',
      one: '1 Studie inklusive aller Messungen löschen?',
    );
    return '$_temp0';
  }

  @override
  String get deleteGroups => 'Gruppen löschen';

  @override
  String deleteGroupsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Gruppen löschen. Ihre Studien ohne Gruppe behalten oder mitlöschen?',
      one: '1 Gruppe löschen. Ihre Studien ohne Gruppe behalten oder mitlöschen?',
    );
    return '$_temp0';
  }

  @override
  String get deleteGroupsKeepStudies => 'Studien behalten';

  @override
  String get deleteGroupsWithStudies => 'Studien mitlöschen';

  @override
  String get shareGroup => 'Gruppe teilen';

  @override
  String get mcpSection => 'KI-Zugriff (MCP)';

  @override
  String get mcpSwitch => 'Lokaler MCP-Server';

  @override
  String get mcpSwitchHint =>
      'Ein KI-Agent wie Claude auf einem Computer im selben Netzwerk kann Studien und Gruppen anlegen und ändern. Läuft, solange die App offen ist; der Bildschirm bleibt an.';

  @override
  String get mcpStarting => 'Startet…';

  @override
  String get mcpAddress => 'Adresse';

  @override
  String get mcpCopyCommand => 'Claude-Code-Befehl kopieren';

  @override
  String get mcpCopyCommandHint => 'Im Terminal auf dem Computer ausführen';

  @override
  String get mcpShare => 'Verbindung teilen';

  @override
  String get mcpShareHint =>
      'Adresse, Token und Befehl an den Computer schicken';

  @override
  String mcpShareText(String url, String token, String command) {
    return 'CycleScope-MCP-Server\n\nAdresse: $url\nToken: $token\n\nClaude Code:\n$command\n\nAndere MCP-Clients: HTTP-Transport, Header \"Authorization: Bearer <Token>\". Handy und Computer müssen im selben Netzwerk sein und die App muss offen bleiben.';
  }

  @override
  String get mcpCopyToken => 'Zugriffstoken kopieren';

  @override
  String get mcpCopyTokenHint => 'Für andere MCP-Clients (Bearer-Token)';

  @override
  String get mcpNewToken => 'Neuen Zugriffstoken erzeugen';

  @override
  String get mcpNewTokenHint =>
      'Verbundene Computer müssen neu eingerichtet werden';

  @override
  String get mcpNewTokenConfirmTitle => 'Neuen Zugriffstoken erzeugen?';

  @override
  String get mcpNewTokenConfirmBody =>
      'Der alte Token funktioniert dann nicht mehr. Jeder Computer, der ihn nutzt, muss neu eingerichtet werden.';

  @override
  String get mcpNewTokenConfirmAction => 'Neuer Token';

  @override
  String get mcpErrorNoNetwork =>
      'Kein Netzwerk gefunden. Verbinde das Handy mit dem WLAN.';

  @override
  String mcpErrorStart(String details) {
    return 'Der Server konnte nicht starten: $details';
  }

  @override
  String get mcpCopied => 'Kopiert';
}
