// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CycleScope';

  @override
  String get createStudy => 'Create study';

  @override
  String get newStudyTitle => 'New study';

  @override
  String get nameLabel => 'Name';

  @override
  String get descriptionLabel => 'Description (optional)';

  @override
  String get modeSection => 'Study mode';

  @override
  String get modeSimple => 'Simple';

  @override
  String get modeSimpleDesc => 'Standard stopwatch with laps';

  @override
  String get modeSimpleInfo =>
      'A classic stopwatch. Every lap press closes the current lap and starts the next one. No steps needed.';

  @override
  String get modeTimeStudy => 'Time study';

  @override
  String get modeTimeStudyDesc => 'Fixed sequence of defined steps';

  @override
  String get modeTimeStudyInfo =>
      'You define a fixed sequence of steps. Step 1 is active as soon as you start. Each press moves to the next step; after the last step a new cycle begins with step 1. Ideal for repetitive, ordered work.';

  @override
  String get modeStepTimer => 'Step timer';

  @override
  String get modeStepTimerDesc => 'Tap steps in any order, time per step';

  @override
  String get modeStepTimerInfo =>
      'Tap any step to start timing it. The time always runs for the step you tapped last. Useful when the order of work varies.';

  @override
  String get modeVideo => 'Video study';

  @override
  String get modeVideoDesc =>
      'Import a video and define the steps while marking it';

  @override
  String get modeVideoInfo =>
      'Import a recorded video and play it back. No steps are needed beforehand: in the first cycle every marker starts a new step. Tap “Cycle complete” at the end of the cycle and name the steps. Further markers then follow these steps cycle by cycle. Afterwards you can use the steps for a live time study.';

  @override
  String get modeBadgeSimple => 'SIMPLE';

  @override
  String get modeBadgeTimeStudy => 'TIME STUDY';

  @override
  String get modeBadgeStepTimer => 'STEP TIMER';

  @override
  String get modeBadgeVideo => 'VIDEO';

  @override
  String get howItWorks => 'How it works';

  @override
  String get gotIt => 'Got it';

  @override
  String get stepsLabel => 'Steps (one per line)';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get nameRequired => 'Please enter a name';

  @override
  String get stepsRequired => 'Please enter at least one step';

  @override
  String defaultStudyName(String number) {
    return 'Time study #$number';
  }

  @override
  String get emptyStudies => 'No studies yet. Create your first time study.';

  @override
  String get createdLabel => 'Created';

  @override
  String get activeLabel => 'Active';

  @override
  String get cyclesLabel => 'CYCLES';

  @override
  String get lapsLabel => 'LAPS';

  @override
  String get measurementsLabel => 'TIMES';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteStudy => 'Delete study';

  @override
  String deleteStudyConfirm(String name) {
    return 'Delete \"$name\" including all measurements?';
  }

  @override
  String get totalLabel => 'TOTAL';

  @override
  String get stepLabel => 'STEP';

  @override
  String get lapLabel => 'LAP';

  @override
  String lapNumber(int number) {
    return 'Lap $number';
  }

  @override
  String cycleNumber(int number) {
    return 'Cycle $number';
  }

  @override
  String stepOf(int index, int count) {
    return 'Step $index of $count';
  }

  @override
  String nextStep(String name) {
    return 'Next: $name';
  }

  @override
  String get ready => 'Ready';

  @override
  String get paused => 'PAUSED';

  @override
  String get recording => 'RECORDING';

  @override
  String get specialTimeRunning => 'SPECIAL TIME';

  @override
  String get specialTime => 'Special time';

  @override
  String get noTimesYet =>
      'No times yet. Press start – step 1 begins immediately.';

  @override
  String get start => 'START';

  @override
  String get stop => 'STOP';

  @override
  String get resume => 'CONTINUE';

  @override
  String get next => 'NEXT';

  @override
  String get lap => 'LAP';

  @override
  String get reset => 'Reset';

  @override
  String get resetConfirm => 'Stop recording and discard the unfinished step?';

  @override
  String get specialShort => 'HOLD\nSPECIAL';

  @override
  String get specialTimeNote => 'Special time note';

  @override
  String get specialTimeNoteHint => 'What happened? (optional)';

  @override
  String get save => 'Save';

  @override
  String get rebootInterrupted =>
      'The device was restarted during the recording. Completed times are kept; the unfinished step was discarded.';

  @override
  String get recordingInProgress => 'Recording in progress';

  @override
  String recordingInProgressText(String name) {
    return '\"$name\" is still being recorded. Continue?';
  }

  @override
  String get open => 'Open';

  @override
  String get discard => 'Discard';

  @override
  String get recBadge => 'REC';

  @override
  String get tabLive => 'Live';

  @override
  String get replaceVideoTitle => 'Replace video?';

  @override
  String get replaceVideoBody =>
      'The recorded cycles belong to the current video. Delete them or keep them?';

  @override
  String get keepCycles => 'Keep';

  @override
  String get deleteCycles => 'Delete cycles';

  @override
  String get tabMark => 'Mark';

  @override
  String get tabCycles => 'Cycles';

  @override
  String get tabLaps => 'Laps';

  @override
  String get incomplete => 'incomplete';

  @override
  String get deleteCycle => 'Delete cycle';

  @override
  String get undo => 'Undo';

  @override
  String deletedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times deleted',
      one: '1 time deleted',
    );
    return '$_temp0';
  }

  @override
  String get editStudy => 'Edit study';

  @override
  String get renameStep => 'Rename step';

  @override
  String get deleteStep => 'Delete step';

  @override
  String deleteStepConfirm(String name) {
    return 'Delete step \"$name\"?';
  }

  @override
  String deleteStepWithTimes(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded times',
      one: '1 recorded time',
    );
    return 'Delete step \"$name\" including $_temp0?';
  }

  @override
  String get stepsSection => 'Steps';

  @override
  String get stepsEditHint =>
      'Tap to rename, drag to reorder. Recorded times stay with their step.';

  @override
  String get stepsEditList => 'List';

  @override
  String get stepsEditText => 'Text';

  @override
  String get stepsTextHint =>
      'One line per step. Edited lines keep their recorded times; removed lines delete their step.';

  @override
  String get deleteSteps => 'Delete steps';

  @override
  String deleteStepsWithTimes(String steps, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded times',
      one: '1 recorded time',
    );
    return 'Delete removed steps ($steps) including $_temp0?';
  }

  @override
  String get newStepHint => 'New step';

  @override
  String get addStep => 'Add step';

  @override
  String get tabAnalysis => 'Analysis';

  @override
  String get realCycleTime => 'Real cycle time';

  @override
  String get realLapTime => 'Real lap time';

  @override
  String get methodMean => 'Mean';

  @override
  String get methodMedian => 'Median';

  @override
  String get methodIqr => 'IQR';

  @override
  String get methodHint =>
      'Mean: all cycles · Median: robust · IQR: mean without outliers (1.5 × IQR)';

  @override
  String completeCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count complete cycles',
      one: '1 complete cycle',
    );
    return '$_temp0';
  }

  @override
  String incompleteCycles(int count) {
    return '$count incomplete';
  }

  @override
  String outliersRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outliers removed',
      one: '1 outlier removed',
    );
    return '$_temp0';
  }

  @override
  String get mean => 'Mean';

  @override
  String get median => 'Median';

  @override
  String get minimum => 'Min';

  @override
  String get maximum => 'Max';

  @override
  String get stdDev => 'Std. dev.';

  @override
  String get cv => 'CV';

  @override
  String get meanShort => 'Ø';

  @override
  String get medianShort => 'Md';

  @override
  String get specialTimesTotal => 'Special times';

  @override
  String get specialTimesExcluded => 'Not included in step or cycle times';

  @override
  String get noTimesShort => 'No times';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get design => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get followSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get general => 'General';

  @override
  String get defaultUnit => 'Default time unit';

  @override
  String get unitHm => 'HM (1/100 minute)';

  @override
  String get unitSeconds => 'Seconds';

  @override
  String get unitStopwatch => 'mm:ss.SSS';

  @override
  String get unitTmu => 'TMU (MTM)';

  @override
  String get defaultMethod => 'Real cycle time method';

  @override
  String get vibration => 'Vibration';

  @override
  String get hardwareKeys => 'Hardware keys';

  @override
  String get hardwareKeysHint =>
      'Volume up: next step (hold: special time) · Volume down: start/stop';

  @override
  String get holdThreshold => 'Hold time for special time';

  @override
  String get keepScreenOn => 'Keep screen on';

  @override
  String get keepScreenOnHint => 'Prevent screen lock while recording';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsHint =>
      'Show the running step while the app is in the background';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get holdToDictate => 'Hold to dictate';

  @override
  String get listening => 'Listening…';

  @override
  String get dictationUnavailable =>
      'Speech recognition is not available or microphone access was denied.';

  @override
  String get chooseVideo => 'Choose video';

  @override
  String get noVideoYet =>
      'Choose a recorded video to mark the steps during playback.';

  @override
  String get videoMissing =>
      'The video of this study can no longer be found. Please choose it again.';

  @override
  String get frameBack => 'Previous frame';

  @override
  String get frameForward => 'Next frame';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get undoMarker => 'Undo last marker';

  @override
  String get markStart => 'START';

  @override
  String get mark => 'STEP';

  @override
  String get markerBeforeLast =>
      'This position is before the last marker. Move the video forward first.';

  @override
  String get markerAtLast =>
      'There is already a marker here. Move the video forward first.';

  @override
  String get videoNotPlayable =>
      'This video could not be opened. Nothing was changed.';

  @override
  String get markerCannotMove =>
      'A marker cannot be moved past its neighbours.';

  @override
  String get tabTimes => 'Times';

  @override
  String get export => 'Export';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportCsvHint => 'All times as a table, opens in Excel';

  @override
  String get exportXlsx => 'Excel (.xlsx)';

  @override
  String get exportXlsxHint => 'Times, cycle matrix and analysis';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportStudy => 'Study';

  @override
  String get exportDescription => 'Description';

  @override
  String get studyNotes => 'Notes';

  @override
  String get studyNotesHint => 'e.g. workplace, shift, special conditions';

  @override
  String get exportDate => 'Exported';

  @override
  String get exportUnit => 'Unit';

  @override
  String get exportCycle => 'Cycle';

  @override
  String get exportLap => 'Lap';

  @override
  String get exportStepNo => 'Step no.';

  @override
  String get exportStep => 'Step';

  @override
  String get exportStart => 'Start';

  @override
  String get exportEnd => 'End';

  @override
  String get exportDuration => 'Duration';

  @override
  String get exportType => 'Type';

  @override
  String get exportNote => 'Note';

  @override
  String get exportStepTime => 'Step time';

  @override
  String get exportSheetTimes => 'Times';

  @override
  String get exportTotal => 'Total';

  @override
  String get exportComplete => 'Complete';

  @override
  String get exportYes => 'yes';

  @override
  String get exportNo => 'no';

  @override
  String get exportRealTime => 'Real time';

  @override
  String get exportShare => 'Share';

  @override
  String get exportOutliers => 'Outliers removed';

  @override
  String get exportPdf => 'PDF report';

  @override
  String get exportPdfHint => 'Printable analysis with key figures and cycles';

  @override
  String get reportTitle => 'Time study report';

  @override
  String get reportKeyFigures => 'Key figures';

  @override
  String reportPageOf(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get reportNoData => 'No times recorded.';

  @override
  String get data => 'Data';

  @override
  String get createBackup => 'Create backup';

  @override
  String get createBackupHint =>
      'Save all studies to a file (videos are not included)';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get restoreBackupHint => 'Import studies from a backup file';

  @override
  String get restoreChoice =>
      'Add the studies from the file to your existing studies, or replace everything?';

  @override
  String get restoreMerge => 'Add';

  @override
  String get restoreReplace => 'Replace all';

  @override
  String get restoreReplaceWarning =>
      'All studies on this device will be deleted and replaced by the backup. This cannot be undone.';

  @override
  String restoreResult(int imported, int skipped) {
    return '$imported imported, $skipped already present.';
  }

  @override
  String get restoreVideoHint =>
      'Video studies: choose the video again on this device.';

  @override
  String get restoreInvalid =>
      'This is not a valid backup file. Nothing was changed.';

  @override
  String get restoreTooNew =>
      'This backup was created by a newer app version. Please update the app.';

  @override
  String newStepName(int number) {
    return 'Step $number';
  }

  @override
  String get resetZoom => 'Show the whole picture';

  @override
  String get cycleMark => 'CYCLE';

  @override
  String get closeCycle => 'Cycle complete';

  @override
  String get definingSteps =>
      'Every STEP marker adds a step. Tap CYCLE at the end of the cycle.';

  @override
  String get firstMarkerHint =>
      'Set the first marker where the first step begins';

  @override
  String get nameStepsTitle => 'Name the steps';

  @override
  String get useAsTimeStudy => 'Use steps for a live time study';

  @override
  String liveStudyName(String name) {
    return '$name (live)';
  }

  @override
  String get closeCycleRejected =>
      'The cycle can only be completed after the last marker, on the last step.';

  @override
  String get groups => 'Groups';

  @override
  String get emptyGroups => 'No groups yet';

  @override
  String get emptyGroupsHint =>
      'Groups collect studies, for example the machines of a production line, in a fixed order.';

  @override
  String get newGroup => 'New group';

  @override
  String get editGroup => 'Edit group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String deleteGroupConfirm(String name) {
    return 'Delete the group \"$name\"? Its studies are kept without a group.';
  }

  @override
  String groupStudyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count studies',
      one: '1 study',
    );
    return '$_temp0';
  }

  @override
  String get emptyGroupStudies => 'No studies in this group yet';

  @override
  String get addStudies => 'Add studies';

  @override
  String get addNewStudy => 'Create a new study';

  @override
  String get addExistingStudies => 'Add existing studies';

  @override
  String get addExistingHint => 'Studies from other groups are moved here.';

  @override
  String get noStudiesToAdd => 'All studies are already in this group.';

  @override
  String get add => 'Add';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get moveToGroup => 'Move to group…';

  @override
  String get copyToGroup => 'Copy to group…';

  @override
  String get removeFromGroup => 'Remove from group';

  @override
  String get addExistingGroup => 'Add existing group';

  @override
  String get addExistingGroupHint =>
      'It becomes an area of this group, e.g. one section of a plant.';

  @override
  String get addNewArea => 'New area';

  @override
  String get addNewAreaHint => 'A new group inside this group.';

  @override
  String get noGroupsToAdd => 'No group can be added here.';

  @override
  String get areaLabel => 'Area';

  @override
  String areaCycleTime(String time) {
    return 'Cycle time $time';
  }

  @override
  String groupAreaCount(int areas, int studies) {
    String _temp0 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: '$areas areas',
      one: '1 area',
    );
    String _temp1 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: '$studies studies',
      one: '1 study',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get detachFromParent => 'Take out of the parent group';

  @override
  String deleteGroupStudiesAndAreasOption(int studies, int areas) {
    String _temp0 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: '$studies studies and ',
      one: '1 study and ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: '$areas areas',
      one: '1 area',
    );
    return 'Also delete the $_temp0$_temp1 of this group';
  }

  @override
  String deleteGroupWithAreasConfirm(String name, int areas, int studies) {
    String _temp0 = intl.Intl.pluralLogic(
      areas,
      locale: localeName,
      other: 'its $areas areas',
      one: 'its area',
    );
    String _temp1 = intl.Intl.pluralLogic(
      studies,
      locale: localeName,
      other: '$studies studies',
      one: '1 study',
      zero: 'no studies',
    );
    return 'Delete the group \"$name\" with $_temp0 and $_temp1 including all measurements? This cannot be undone.';
  }

  @override
  String deleteGroupKeepAreasConfirm(String name) {
    return 'Delete the group \"$name\"? Its studies are kept without a group, its areas become groups of their own.';
  }

  @override
  String get groupIntoArea => 'Make an area';

  @override
  String get selectionGapHint =>
      'Only members in a row can become an area. Whole stations are selected together.';

  @override
  String get dissolveArea => 'Dissolve area';

  @override
  String dissolveAreaConfirm(String name) {
    return 'Dissolve the area \"$name\"? Its studies and areas take its place in this group; the line stays the same.';
  }

  @override
  String get chooseGroup => 'Choose group';

  @override
  String get noGroup => 'No group';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String studyCopied(String name) {
    return 'Copy created: $name';
  }

  @override
  String get reorderHint => 'Drag the handle to change the order.';

  @override
  String get revisions => 'Revisions';

  @override
  String revisionCurrent(int number) {
    return 'Revision $number (current)';
  }

  @override
  String revisionTitle(int number) {
    return 'Revision $number';
  }

  @override
  String lastMeasured(String date) {
    return 'Last measurement: $date';
  }

  @override
  String measuredRange(String from, String to) {
    return 'Measured $from – $to';
  }

  @override
  String get newRevision => 'Start new measurement';

  @override
  String get newRevisionHint =>
      'Measure the study again (e.g. a year later). The current times are archived as a revision and stay available for comparison.';

  @override
  String newRevisionConfirm(int number) {
    return 'The current times are kept as revision $number for comparison. The study then starts empty with the same steps.';
  }

  @override
  String newRevisionStarted(int number) {
    return 'Revision $number started';
  }

  @override
  String get stopRecordingFirst => 'Stop the recording first.';

  @override
  String get noRevisions => 'No earlier revisions yet.';

  @override
  String get revisionThen => 'Then';

  @override
  String get revisionNow => 'Now';

  @override
  String get revisionDelta => 'Δ';

  @override
  String get deleteRevision => 'Delete revision';

  @override
  String deleteRevisionConfirm(int number) {
    return 'Delete revision $number with all its times?';
  }

  @override
  String removedStep(String name) {
    return '$name (removed)';
  }

  @override
  String get revisionNoTimes => 'No times recorded yet.';

  @override
  String staleTitle(int days) {
    return 'Measurement is $days days old';
  }

  @override
  String staleText(String name, String date, int number) {
    return 'The last time of \"$name\" was recorded on $date. Start a new measurement? The previous times are kept as revision $number for comparison.';
  }

  @override
  String get staleNewRevision => 'New measurement';

  @override
  String get staleContinue => 'Continue';

  @override
  String get staleDaysSetting => 'Suggest a new measurement';

  @override
  String staleDaysValue(int days) {
    return 'After $days days';
  }

  @override
  String get never => 'Never';

  @override
  String get groupReportTitle => 'Group report';

  @override
  String get reportOverview => 'Overview';

  @override
  String get exportGroup => 'Group';

  @override
  String get exportPosition => 'Pos.';

  @override
  String get exportCycles => 'Cycles';

  @override
  String get exportPreviousRevision => 'Previous revision';

  @override
  String get exportRevision => 'Revision';

  @override
  String get exportLastMeasured => 'Last measurement';

  @override
  String deviationFrom(int number) {
    return 'Deviation from revision $number';
  }

  @override
  String get exportGroupReport => 'Export group report';

  @override
  String get groupPdfHint => 'Overview and every study on its own pages';

  @override
  String get groupXlsxHint => 'Overview sheet and one sheet per study';

  @override
  String get lineAnalysis => 'Line analysis';

  @override
  String get lineTotalLabel => 'Sum of cycle times';

  @override
  String get lineCycleLabel => 'Line cycle time (bottleneck)';

  @override
  String get lineBottleneckLabel => 'Bottleneck';

  @override
  String get lineBalanceLabel => 'Line balance';

  @override
  String get lineOutputLabel => 'Output per hour';

  @override
  String get lineStations => 'Stations';

  @override
  String get lineAreas => 'Areas';

  @override
  String get lineAreasHint =>
      'Each area on its own and within the plant. Tap an area to open its own line analysis.';

  @override
  String lineAreaStations(String from, String to) {
    return 'Stations $from–$to';
  }

  @override
  String lineAreaStation(String number) {
    return 'Station $number';
  }

  @override
  String get lineAreaEmpty => 'No stations';

  @override
  String lineAreaOutput(String output) {
    return 'Alone: $output parts/h';
  }

  @override
  String get lineAreaBottleneck => 'Bottleneck area';

  @override
  String get simCalculating => 'Calculating the simulation…';

  @override
  String get simFailed => 'The simulation could not be calculated.';

  @override
  String simHorizonTooLong(int hours) {
    return 'At most $hours hours can be simulated.';
  }

  @override
  String beforeArea(String name) {
    return 'before area $name';
  }

  @override
  String areaMachine(String area, String machine) {
    return '$area · $machine';
  }

  @override
  String get lineChartHint =>
      'Stations in group order, stacked by step. The dashed line marks the bottleneck that paces the line.';

  @override
  String lineWaiting(String time) {
    return 'Waiting: $time';
  }

  @override
  String lineShare(String share) {
    return '$share of the line';
  }

  @override
  String get lineNotMeasured => 'No complete cycles';

  @override
  String lineVsPrevious(String delta) {
    return 'vs. previous revision: $delta';
  }

  @override
  String get reportContents => 'Contents';

  @override
  String get reportStation => 'Station';

  @override
  String get reportWaiting => 'Waiting';

  @override
  String get reportSheet => 'Sheet';

  @override
  String get reportBackToContents => 'Back to contents';

  @override
  String get reportStudies => 'Studies';

  @override
  String get groupFullPdf => 'PDF report (complete)';

  @override
  String get groupFullPdfHint =>
      'Cover with contents, line analysis, overview and all studies';

  @override
  String get groupFullXlsx => 'Excel (linked)';

  @override
  String get groupFullXlsxHint =>
      'Contents with links, line analysis with formulas, overview, one sheet per study';

  @override
  String get groupCompactPdf => 'PDF (compact)';

  @override
  String get groupCompactXlsx => 'Excel (compact)';

  @override
  String get addMachine => 'Machine with fixed cycle time';

  @override
  String get addMachineHint =>
      'Enter the average cycle time instead of measuring it';

  @override
  String get averageCycleTime => 'Average cycle time';

  @override
  String get invalidTime => 'Enter a time greater than 0';

  @override
  String get parallelToPrevious => 'Parallel to the one above';

  @override
  String get setCycleTime => 'Enter cycle time…';

  @override
  String get setCycleTimeHint =>
      'Replaces the times of this study. The previous times are kept as a revision.';

  @override
  String get changeMode => 'Change study type';

  @override
  String get changeModeHint =>
      'The study keeps its name and its place in the group.';

  @override
  String get changeModeTimesWarning =>
      'All times and archived revisions of this study will be deleted.';

  @override
  String get changeModeConfirm => 'Change type';

  @override
  String get lineLeadLabel => 'Lead time of one part';

  @override
  String lineParallelMachines(int count) {
    return '$count machines in parallel';
  }

  @override
  String get failureRisk => 'Failure risk';

  @override
  String get failureRiskHint =>
      'Output of the line while one machine is down. Parallel machines take over part of the work; a station with a single machine stops the whole line, and so does every machine of a station that waits for its slowest machine.';

  @override
  String singlePointsOfFailure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count stations without a spare machine: each failure stops the line',
      one: '1 station without a spare machine: its failure stops the line',
    );
    return '$_temp0';
  }

  @override
  String outputDuringFailure(String output) {
    return 'Output during the failure: $output / h';
  }

  @override
  String get standstill => 'Standstill';

  @override
  String get noLoss => 'No loss';

  @override
  String get reportMachine => 'Machine';

  @override
  String get reportOutputDuring => 'Output during failure';

  @override
  String get reportLoss => 'Loss';

  @override
  String get addBuffer => 'Insert buffer before';

  @override
  String get editBuffer => 'Buffer';

  @override
  String get removeBuffer => 'Remove';

  @override
  String get bufferHint =>
      'Stores parts only when the next station is busy; otherwise they pass on the conveyor. Storing and retrieving take the buffer\'s own time.';

  @override
  String get bufferCapacity => 'Places';

  @override
  String get bufferStoreTime => 'Store time per part';

  @override
  String get bufferRetrieveTime => 'Retrieve time per part';

  @override
  String get invalidCount => 'Enter a whole number greater than 0';

  @override
  String bufferPlaces(int count) {
    return 'Buffer · $count places';
  }

  @override
  String bufferTimes(String store, String retrieve) {
    return 'In $store · out $retrieve';
  }

  @override
  String get bufferMinDwellTime => 'Min. dwell time per part (optional)';

  @override
  String get bufferMinDwellHint =>
      'With a minimum dwell time every part goes through the buffer and stays at least that long, e.g. in an oven. Leave empty for a buffer that only stores on a jam.';

  @override
  String bufferMinDwell(String time) {
    return 'Min. dwell $time';
  }

  @override
  String get shiftLength => 'Shift length';

  @override
  String get failureDuration => 'Assumed failure duration';

  @override
  String get simulation => 'Simulation';

  @override
  String get simulationHint =>
      'Plays the line through with the real cycle times: parallel machines share the work or wait for the slowest one, a part waits when the next station is busy, buffers store parts on a jam and empty themselves again.';

  @override
  String get simulationPeriod => 'Period';

  @override
  String get shift => 'Shift';

  @override
  String get custom => 'Custom';

  @override
  String get hoursLabel => 'Hours';

  @override
  String get simulationFailure => 'Failures';

  @override
  String get noFailure => 'No failure';

  @override
  String get addFailure => 'Add failure';

  @override
  String get removeFailure => 'Remove failure';

  @override
  String get failureStart => 'Start after [h]';

  @override
  String get failureStartHint => 'default: after a quarter';

  @override
  String get failureDurationMinutes => 'Duration [min]';

  @override
  String get runSimulation => 'Simulate';

  @override
  String get simPartsNormal => 'Parts without failure';

  @override
  String get simPartsFailure => 'Parts with failures';

  @override
  String get simLost => 'Lost parts';

  @override
  String get simLostWithoutBuffers => 'Lost without buffers';

  @override
  String buffersSave(int count) {
    return 'The buffers save $count parts.';
  }

  @override
  String bufferMaxLevel(int max, int end) {
    return 'Max. fill $max, at the end $end';
  }

  @override
  String bufferMoves(int stores, int retrieves) {
    return 'Stored $stores ×, retrieved $retrieves ×';
  }

  @override
  String bufferHandling(String time) {
    return 'Handling time $time';
  }

  @override
  String simUtilization(String value) {
    return 'Utilization $value';
  }

  @override
  String simBlocked(String time) {
    return 'blocked $time';
  }

  @override
  String simDown(String time) {
    return 'down $time';
  }

  @override
  String get reportBuffers => 'Connections';

  @override
  String get reportBufferBefore => 'Before station';

  @override
  String get simLostWithBuffers => 'Lost with buffers';

  @override
  String simulationNote(int minutes, String period) {
    return 'Simulated: $minutes min failure in $period';
  }

  @override
  String get addConveyor => 'Insert conveyor before';

  @override
  String get conveyorTitle => 'Conveyor';

  @override
  String get conveyorHint =>
      'Measure how long a part needs from the station before to this one and count how many parts can jam on the conveyor. A buffer at this place only stores when the conveyor is full.';

  @override
  String get conveyorTime => 'Transport time';

  @override
  String get conveyorPlaces => 'Parts that can jam on it';

  @override
  String conveyorCard(int count) {
    return 'Conveyor · $count places';
  }

  @override
  String conveyorTransport(String time) {
    return 'Transport time $time';
  }

  @override
  String conveyorMaxLevel(int count) {
    return 'At most $count parts on it';
  }

  @override
  String get reportConveyorPlaces => 'Conveyor places';

  @override
  String get specialCycles => 'Special cycles';

  @override
  String get specialCyclesMenu => 'Special cycles & stops…';

  @override
  String get specialCyclesHint =>
      'Recurring extra work and planned stops of this machine, e.g. taking a part to the measuring place every 50 parts or a tool change every 24 hours. Line analysis, simulation and reports include them.';

  @override
  String get noSpecialCycles => 'No special cycles yet';

  @override
  String get addSpecialCycle => 'Add special cycle';

  @override
  String get specialCycleName => 'Name (optional)';

  @override
  String get specialCycleNameHint => 'e.g. measuring part, tool change';

  @override
  String get everyParts => 'Every N parts';

  @override
  String get everyHours => 'Every X hours';

  @override
  String get intervalParts => 'Every how many parts';

  @override
  String get intervalHours => 'Every how many hours';

  @override
  String get extraTime => 'Extra time';

  @override
  String get stopDuration => 'Stop duration';

  @override
  String get stopTooLong => 'The stop must be shorter than the interval';

  @override
  String specialEveryParts(int count, String time) {
    return 'Every $count parts · +$time';
  }

  @override
  String specialEveryHours(String hours, String time) {
    return 'Every $hours h · stop $time';
  }

  @override
  String specialCycleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count special cycles',
      one: '1 special cycle',
    );
    return '$_temp0';
  }

  @override
  String lineSpecialIncluded(String name, String time) {
    return '$name: incl. special cycles (measured $time)';
  }

  @override
  String get specialCycleColumn => 'Special cycle';

  @override
  String get specialRuleColumn => 'Rule';

  @override
  String get specialTimeColumn => 'Time';

  @override
  String get specialMeasuredColumn => 'Measured cycle time';

  @override
  String get specialEffectiveColumn => 'Effective cycle time';

  @override
  String specialEveryPartsRule(int count) {
    return 'every $count parts';
  }

  @override
  String specialEveryHoursRule(String hours) {
    return 'every $hours h';
  }

  @override
  String get loadDemoData => 'Load demo data';

  @override
  String get loadDemoDataHint =>
      'A sample production line to try out all features';

  @override
  String get loadDemoDataConfirm =>
      'Adds a sample production line as a group – parallel machines, buffers, conveyors, special cycles, revisions and special times – plus a changeover study. Your own data stays untouched.';

  @override
  String get load => 'Load';

  @override
  String demoDataLoaded(String name) {
    return 'Demo data loaded: see the group “$name”.';
  }

  @override
  String get demoGroupName => 'Demo: housing line';

  @override
  String get demoGroupDescription =>
      'Sample data – from the raw part to the packed housing';

  @override
  String get demoPlantName => 'Demo: plant';

  @override
  String get demoPlantDescription =>
      'Sample plant – the housing line and shipping as two areas';

  @override
  String get demoShippingName => 'Demo: shipping';

  @override
  String get demoLabeler => 'Labeler';

  @override
  String get demoPalletizer => 'Palletizer';

  @override
  String get demoSaw => 'Saw';

  @override
  String get demoBladeChange => 'Blade change';

  @override
  String demoMillingCentre(int n) {
    return 'Milling centre $n';
  }

  @override
  String get demoStepLoadPart => 'Load part';

  @override
  String get demoStepMill => 'Mill contour';

  @override
  String get demoStepDrill => 'Drill holes';

  @override
  String get demoStepUnload => 'Unload and deburr';

  @override
  String get demoChipJam => 'Chip jam cleared';

  @override
  String get demoMeasurePart => 'Measure part';

  @override
  String get demoToolChange => 'Tool change';

  @override
  String get demoWasher => 'Washer';

  @override
  String get demoAssembly => 'Assembly';

  @override
  String get demoStepPickHousing => 'Pick housing';

  @override
  String get demoStepInsertSeal => 'Insert seal';

  @override
  String get demoStepScrewCover => 'Screw cover';

  @override
  String get demoStepVisualCheck => 'Visual check';

  @override
  String get demoMaterialMissing => 'Material missing';

  @override
  String demoTestBench(int n) {
    return 'Test bench $n';
  }

  @override
  String get demoCalibration => 'Calibration';

  @override
  String get demoPacking => 'Packing';

  @override
  String get demoChangeover => 'Demo: changeover milling centre';

  @override
  String get demoStepRemoveFixture => 'Remove fixture';

  @override
  String get demoStepCleanTable => 'Clean table';

  @override
  String get demoStepMountFixture => 'Mount fixture';

  @override
  String get demoStepFirstPart => 'First-part check';

  @override
  String get sourceCodeOnGitHub => 'Source code on GitHub';

  @override
  String get linkOpenFailed => 'Could not open the link.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get stationResources => 'Station members';

  @override
  String get coupledToggle => 'Handles every part';

  @override
  String get countMenu => 'Count ×n…';

  @override
  String get countMachinesTitle => 'Equal machines';

  @override
  String get countMachinesHint =>
      'How many equal machines this study stands for. They share the parts; the times of this study count for each of them.';

  @override
  String get countPartsTitle => 'Parts per cycle';

  @override
  String get countPartsHint =>
      'How many parts this member handles in one measured cycle.';

  @override
  String get countLabel => 'Number';

  @override
  String get countInvalid => 'Enter a whole number from 1 to 99';

  @override
  String memberEveryPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Handles every part · $count parts per cycle',
      one: 'Handles every part',
    );
    return '$_temp0';
  }

  @override
  String memberMachines(int count) {
    return '×$count machines';
  }

  @override
  String get stationResourcesHint =>
      'Some members of this station share the parts, others handle every part (e.g. loaders serving the machines). Measure every member over its whole cycle, with waiting as steps of their own, and mark waiting for a machine or for material as waiting time; waiting that belongs to the sequence (e.g. for another loader on the rail) stays unmarked.';

  @override
  String get stationResourcesNotMeasured =>
      'The station needs times for a member sharing the parts and for at least one member handling every part.';

  @override
  String get resourceColumn => 'Member';

  @override
  String get perPartColumn => 'Per part';

  @override
  String get utilizationColumn => 'Utilization';

  @override
  String get waitingPerCycleColumn => 'Waiting per cycle';

  @override
  String memberMachineCount(String name, int count) {
    return '$name ×$count';
  }

  @override
  String memberPartsPerCycle(String name, int count) {
    return '$name ($count parts per cycle)';
  }

  @override
  String get machineOptionsTitle => 'Cycle time by number of machines';

  @override
  String get machinesColumn => 'Machines';

  @override
  String get stationCycleTime => 'Station cycle time';

  @override
  String machinesBest(int count, String member) {
    return 'From $count machines on, another machine brings nothing: $member sets the pace.';
  }

  @override
  String get stepWaiting => 'Waiting time';

  @override
  String get stepWaitingTooltip =>
      'Waiting for a machine or for material: left out of the station time in the line';

  @override
  String get demoCellMachine => 'Lathe';

  @override
  String demoCellLoader(int n) {
    return 'Loader $n';
  }

  @override
  String get demoCellMagazineLoader => 'Loader 3 (magazine)';

  @override
  String get demoCellStepChangeByLoader => 'Part change (loader 1)';

  @override
  String get demoCellStepEquipByLoader => 'Equipping (loader 2)';

  @override
  String get demoCellStepMachining => 'Machining';

  @override
  String get demoCellStepWaitLoader => 'Wait for the loader';

  @override
  String get demoCellStepPickBlank => 'Pick blank from the belt';

  @override
  String get demoCellStepDriveToMachine => 'Drive to the machine';

  @override
  String get demoCellStepWaitMachine => 'Wait for the machine';

  @override
  String get demoCellStepChange => 'Change part (double gripper)';

  @override
  String get demoCellStepDriveToBelt => 'Drive to the exit belt';

  @override
  String get demoCellStepPutDown => 'Put down the finished part';

  @override
  String get demoCellStepWaitLoader2 => 'Wait for loader 2';

  @override
  String get demoCellStepTakeFromMagazine => 'Take parts from the magazine';

  @override
  String get demoCellStepEquip => 'Equip the machine';

  @override
  String get demoCellStepDriveBack => 'Drive back to the magazine';

  @override
  String get demoCellStepWaitMagazine => 'Wait for the magazine';

  @override
  String deleteGroupStudiesOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count studies',
      one: '1 study',
    );
    return 'Also delete the $_temp0 of this group';
  }

  @override
  String deleteGroupWithStudiesConfirm(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count studies',
      one: 'study',
    );
    return 'Delete the group \"$name\" and its $_temp0 including all measurements? This cannot be undone.';
  }

  @override
  String lineWaitingMachines(int count) {
    return '$count machines in parallel, waiting for the slowest';
  }

  @override
  String get reportWaitsForSlowest => 'waits for the slowest';

  @override
  String get demoCoverPress => 'Cover press';

  @override
  String get demoSealCutter => 'Seal cutter';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get share => 'Share';

  @override
  String get importShared => 'Import studies or groups';

  @override
  String importResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count studies imported.',
      one: '1 study imported.',
      zero: 'Nothing new imported.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count were already present.',
      one: '1 was already present.',
    );
    return '$_temp0';
  }

  @override
  String get importInvalid =>
      'This file cannot be imported. Nothing was changed.';

  @override
  String get importTooNew =>
      'This file was created by a newer app version. Please update the app.';

  @override
  String deleteStudiesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count studies including all measurements?',
      one: 'Delete 1 study including all measurements?',
    );
    return '$_temp0';
  }

  @override
  String get deleteGroups => 'Delete groups';

  @override
  String deleteGroupsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Delete $count groups. Keep their studies without a group, or delete them too?',
      one: 'Delete 1 group. Keep its studies without a group, or delete them too?',
    );
    return '$_temp0';
  }

  @override
  String get deleteGroupsKeepStudies => 'Keep studies';

  @override
  String get deleteGroupsWithStudies => 'Delete studies too';

  @override
  String get shareGroup => 'Share group';

  @override
  String get mcpSection => 'AI access (MCP)';

  @override
  String get mcpSwitch => 'Local MCP server';

  @override
  String get mcpSwitchHint =>
      'Lets an AI agent such as Claude on a computer in the same network create and change studies and groups. Runs while the app is open; the screen stays on.';

  @override
  String get mcpStarting => 'Starting…';

  @override
  String get mcpAddress => 'Address';

  @override
  String get mcpCopyCommand => 'Copy Claude Code command';

  @override
  String get mcpCopyCommandHint => 'Run it in a terminal on your computer';

  @override
  String get mcpShare => 'Share connection';

  @override
  String get mcpShareHint => 'Send address, token and command to your computer';

  @override
  String mcpShareText(String url, String token, String command) {
    return 'CycleScope MCP server\n\nAddress: $url\nToken: $token\n\nClaude Code:\n$command\n\nOther MCP clients: HTTP transport, header \"Authorization: Bearer <token>\". Phone and computer must be in the same network and the app must stay open.';
  }

  @override
  String get mcpCopyToken => 'Copy access token';

  @override
  String get mcpCopyTokenHint => 'For other MCP clients (Bearer token)';

  @override
  String get mcpNewToken => 'New access token';

  @override
  String get mcpNewTokenHint => 'Connected computers must be set up again';

  @override
  String get mcpNewTokenConfirmTitle => 'Create a new access token?';

  @override
  String get mcpNewTokenConfirmBody =>
      'The old token stops working. Every computer that uses it must be set up again.';

  @override
  String get mcpNewTokenConfirmAction => 'New token';

  @override
  String get mcpErrorNoNetwork =>
      'No network found. Connect the phone to Wi-Fi.';

  @override
  String mcpErrorStart(String details) {
    return 'The server could not start: $details';
  }

  @override
  String get mcpCopied => 'Copied';
}
