import 'package:cyclescope/analysis/domain/statistics.dart';
import 'package:cyclescope/core/time_format.dart';
import 'package:cyclescope/export/domain/export_data.dart';
import 'package:cyclescope/export/domain/group_report.dart';
import 'package:cyclescope/export/domain/group_xlsx_export.dart';
import 'package:cyclescope/group/domain/special_cycle.dart';
import 'package:cyclescope/group/domain/study_group.dart';
import 'package:cyclescope/recording/domain/measurement.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'group_report_full_test.dart' show formulaOf, lineLabels;
import 'group_report_special_test.dart' show labels;
import 'group_report_test.dart' show fullLabels, groupLabels;
import 'group_report_waiting_test.dart' show stationRows;

const s = 1000000;

Measurement _time(int id, int? stepId, int seconds) => Measurement(
  id: id * 100 + (stepId ?? 0),
  studyId: id,
  cycle: 1,
  stepId: stepId,
  kind: MeasurementKind.normal,
  startMicros: 0,
  endMicros: seconds * s,
  durationMicros: seconds * s,
);

Study _study(
  int id,
  String name, {
  bool parallel = false,
  bool coupled = false,
  int count = 1,
}) => Study(
  id: id,
  name: name,
  description: '',
  mode: StudyMode.timeStudy,
  createdAt: DateTime(2026),
  lastActiveAt: DateTime(2026),
  parallel: parallel,
  coupled: coupled,
  count: count,
);

ExportInput _input(Study study, List<StepDefinition> steps, List<int> times) =>
    ExportInput(
      study: study,
      steps: steps,
      measurements: [
        for (var i = 0; i < steps.length; i++)
          _time(study.id, steps[i].id, times[i]),
      ],
      unit: TimeUnit.seconds,
      method: CycleTimeMethod.median,
      locale: 'en',
      exportedAt: DateTime(2026, 3, 20),
      labels: fullLabels,
    );

/// A machine with one work step of [seconds].
ExportInput machine(
  int id,
  String name,
  int seconds, {
  bool parallel = false,
  bool coupled = false,
  int count = 1,
}) => _input(
  _study(id, name, parallel: parallel, coupled: coupled, count: count),
  [StepDefinition(id: id * 10, studyId: id, position: 0, name: 'Work')],
  [seconds],
);

GroupReportInput report(
  List<ExportInput> entries, {
  Map<int, List<SpecialCycle>> specialCycles = const {},
}) => GroupReportInput(
  group: StudyGroup(
    id: 1,
    name: 'Line',
    description: '',
    createdAt: DateTime(2026),
  ),
  entries: entries,
  unit: TimeUnit.seconds,
  locale: 'en',
  exportedAt: DateTime(2026, 3, 20),
  labels: groupLabels,
  exportLabels: fullLabels,
  specialCycles: specialCycles,
);

const _rule = SpecialCycle(
  id: 1,
  studyId: 1,
  name: 'Measure',
  kind: SpecialCycleKind.parts,
  interval: 10,
  durationMicros: 30 * s,
);

List<List<Data?>> rows(GroupReportInput input) =>
    stationRows(Excel.decodeBytes(buildGroupReportXlsx(input, lineLabels)));

void main() {
  test('a member counted ×3 divides its sheet time by 3', () {
    final input = report([
      machine(1, 'Saw', 12),
      machine(2, 'Mill', 60, count: 3),
    ]);
    expect(input.line.stations[1].cycleTime, closeTo(20 * s, 1));
    final mill = rows(input)[1];
    expect(formulaOf(mill[2]), matches(RegExp(r"^\('2 Mill'!B\d+\)/3$")));
  });

  test('a counted member next to another one adds 1/(t/n)', () {
    final input = report([
      machine(1, 'A', 60, count: 2),
      machine(2, 'B', 60, parallel: true),
    ]);
    // Three machines of 60 s: 20 s.
    expect(input.line.stations.single.cycleTime, closeTo(20 * s, 1));
    final formula = formulaOf(rows(input).single[2])!;
    expect(formula, startsWith('1/('));
    expect(formula, contains(')/2'));
    expect(rows(input).single[1]!.value.toString(), 'A / B (×3)');
  });

  test('a station with waiting steps carries its time as a value', () {
    final input = report([
      _input(
        _study(1, 'Lathe'),
        [
          const StepDefinition(id: 10, studyId: 1, position: 0, name: 'Work'),
          const StepDefinition(
            id: 11,
            studyId: 1,
            position: 1,
            name: 'Wait',
            waiting: true,
          ),
        ],
        [40, 15],
      ),
    ]);
    // The sheet shows 55 s with waiting, the line leaves the waiting out.
    expect(input.line.stations.single.cycleTime, closeTo(40 * s, 1));
    final lathe = rows(input).single;
    expect(formulaOf(lathe[2]), isNull);
    expect(lathe[2]!.value.toString(), '40');
  });

  test('a member handling 2 parts per cycle meets its rules per part', () {
    final input = report(
      [
        machine(1, 'Gantry', 60, coupled: true, count: 2),
        machine(2, 'Other', 10, parallel: true, coupled: true),
      ],
      specialCycles: const {
        1: [_rule],
      },
    );
    // 30 s per part plus 30 s every 10 parts.
    expect(input.line.stations.single.cycleTime, closeTo(33 * s, 1));
    final formula = formulaOf(rows(input).single[2])!;
    expect(
      formula,
      matches(RegExp(r"^MAX\(\('1 Gantry'!B\d+/2\+3\),'2 Other'!B\d+\)$")),
    );
  });

  test('the rules of a member counted ×3 are listed once', () {
    final input = report(
      [machine(1, 'Mill', 60, count: 3)],
      specialCycles: const {
        1: [_rule],
      },
    );
    final sheet = Excel.decodeBytes(buildGroupReportXlsx(input, labels))
        .tables['Line analysis']!;
    final ruleRows = [
      for (final row in sheet.rows)
        if (row.length > 1 && row[1]?.value.toString() == 'Measure') row,
    ];
    expect(ruleRows, hasLength(1));
  });
}
