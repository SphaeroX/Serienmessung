import 'dart:convert';

import 'package:cyclescope/analysis/domain/statistics.dart';
import 'package:cyclescope/core/time_format.dart';
import 'package:cyclescope/export/domain/export_data.dart';
import 'package:cyclescope/export/domain/group_report.dart';
import 'package:cyclescope/export/domain/group_xlsx_export.dart';
import 'package:cyclescope/export/domain/pdf_report.dart';
import 'package:cyclescope/group/domain/study_group.dart';
import 'package:cyclescope/recording/domain/measurement.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'group_report_full_test.dart' show lineLabels;
import 'group_report_test.dart' show fullLabels, groupLabels;
import 'pdf_report_test.dart' show pdfLabels;

const s = 1000000;

final labels = lineLabels.withBuffers(
  const BufferReportLabels(
    title: 'Buffers',
    before: 'Before station',
    places: 'Places',
    store: 'Store time',
    retrieve: 'Retrieve time',
    minDwell: 'Min. dwell time',
  ),
);

ExportInput machine(int id, String name, int seconds, {int dwell = 0}) =>
    ExportInput(
      study: Study(
        id: id,
        name: name,
        description: '',
        mode: StudyMode.simple,
        createdAt: DateTime(2026),
        lastActiveAt: DateTime(2026),
        bufferCapacity: dwell > 0 ? 10 : 0,
        bufferStoreMicros: dwell > 0 ? 2 * s : 0,
        bufferRetrieveMicros: dwell > 0 ? 3 * s : 0,
        bufferMinDwellMicros: dwell,
      ),
      steps: const [],
      measurements: [
        Measurement(
          id: id,
          studyId: id,
          cycle: 1,
          stepId: null,
          kind: MeasurementKind.normal,
          startMicros: 0,
          endMicros: seconds * s,
          durationMicros: seconds * s,
        ),
      ],
      unit: TimeUnit.seconds,
      method: CycleTimeMethod.median,
      locale: 'en',
      exportedAt: DateTime(2026, 3, 20),
      labels: fullLabels,
    );

GroupReportInput report() => GroupReportInput(
  group: StudyGroup(
    id: 1,
    name: 'Oven line',
    description: '',
    createdAt: DateTime(2026),
  ),
  entries: [
    machine(1, 'A', 10),
    machine(2, 'B', 5, dwell: 120 * s),
  ],
  unit: TimeUnit.seconds,
  locale: 'en',
  exportedAt: DateTime(2026, 3, 20),
  labels: groupLabels,
  exportLabels: fullLabels,
);

void main() {
  test('the dwell time goes into the line analysis', () {
    expect(report().line.stations[1].bufferBefore!.minDwellMicros, 120 * s);
    // 10 s + 5 s at the machines plus 2 + 120 + 3 s in the buffer.
    expect(report().line.leadTime, closeTo(140 * s, 1));
  });

  test('Excel: the buffer table has a dwell time column', () {
    final book = Excel.decodeBytes(buildGroupReportXlsx(report(), labels));
    final line = [
      for (final r in book.tables['Line analysis']!.rows)
        [for (final c in r) c?.value.toString()],
    ];
    final header = line.indexWhere((r) => r.contains('Places'));
    final col = line[header].indexOf('Min. dwell time [s]');
    expect(col, greaterThan(0));
    expect(double.parse(line[header + 1][col]!), 120);
  });

  test('PDF: the buffer table has a dwell time column', () async {
    final bytes = await buildGroupReportPdf(
      report(),
      pdfLabels,
      labels,
      compress: false,
    );
    final text = latin1.decode(bytes);
    bool has(String words) =>
        words.split(' ').every((w) => text.contains('[($w)]TJ'));
    expect(has('Min. dwell time'), isTrue);
  });
}
