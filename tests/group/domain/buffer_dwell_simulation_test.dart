import 'package:cyclescope/analysis/domain/analysis.dart';
import 'package:cyclescope/analysis/domain/statistics.dart';
import 'package:cyclescope/group/domain/line_analysis.dart';
import 'package:cyclescope/group/domain/line_simulation.dart';
import 'package:cyclescope/recording/domain/measurement.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:flutter_test/flutter_test.dart';

const s = 1000000;

SimStation station(
  String name,
  List<int> seconds, {
  SimBuffer? buffer,
  SimConveyor? conveyor,
}) => SimStation(
  name: name,
  machines: [
    for (var i = 0; i < seconds.length; i++)
      SimMachine(name: '$name ${i + 1}', cycleMicros: seconds[i] * s),
  ],
  bufferBefore: buffer,
  conveyorBefore: conveyor,
);

SimResult run(List<SimStation> line, int horizonSeconds) =>
    LineSimulation(line).run(horizonMicros: horizonSeconds * s);

void main() {
  group('buffer with a minimum dwell time (e.g. an oven)', () {
    test('without a dwell time the buffer stays a bypass', () {
      const buffer = SimBuffer(
        capacity: 5,
        storeMicros: 1 * s,
        retrieveMicros: 1 * s,
      );
      expect(buffer.hasMinDwell, isFalse);
      final r = run([
        station('A', [10]),
        station('B', [10], buffer: buffer),
      ], 100);
      // No jam: no part is stored.
      expect(r.buffers[1]!.stores, 0);
    });

    test('every part is stored and stays at least the dwell time', () {
      // A finishes parts at 10, 20, 30 …; each part is stored (1 s),
      // stays 30 s, is retrieved (1 s) and then worked on by B (10 s).
      // First part: stored 10–11, ready 41, retrieved 41–42, B 42–52.
      final line = [
        station('A', [10]),
        station(
          'B',
          [10],
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 30 * s,
          ),
        ),
      ];
      expect(run(line, 51).output, 0);
      expect(run(line, 52).output, 1);
      final r = run(line, 100);
      // Parts done at 52, 62, 72, 82, 92.
      expect(r.output, 5);
      expect(r.buffers[1]!.stores, r.buffers[1]!.retrieves + 4);
    });

    test('the places of the buffer limit the output', () {
      // Two places, 60 s dwell: at most 2 parts per 62 s
      // (store 1 s + dwell 60 s + retrieve 1 s), although A and B could
      // make a part every 10 s.
      final line = [
        station('A', [10]),
        station(
          'B',
          [10],
          buffer: const SimBuffer(
            capacity: 2,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 60 * s,
          ),
        ),
      ];
      final r = run(line, 3600);
      expect(r.output, lessThanOrEqualTo(2 * 3600 ~/ 61 + 1));
      expect(r.output, greaterThan(3600 ~/ 62));
      expect(r.buffers[1]!.maxLevel, 2);
    });

    test('a buffer with a dwell time stays when buffers are removed', () {
      final line = LineSimulation([
        station('A', [10]),
        station(
          'B',
          [10],
          buffer: const SimBuffer(
            capacity: 2,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 60 * s,
          ),
        ),
        station(
          'C',
          [10],
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
          ),
        ),
      ]);
      final plain = line.withoutBuffers();
      expect(plain.stations[1].bufferBefore?.minDwellMicros, 60 * s);
      expect(plain.stations[2].bufferBefore, isNull);
      expect(plain.hasBuffers, isFalse);
    });

    test('at a conveyor every part travels it and then goes through the '
        'buffer', () {
      // Part 1: A 0–10, conveyor 10–15, stored 15–16, ready 36,
      // retrieved 36–37, B 37–47.
      final line = [
        station('A', [10]),
        station(
          'B',
          [10],
          conveyor: const SimConveyor(capacity: 3, transportMicros: 5 * s),
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 20 * s,
          ),
        ),
      ];
      expect(run(line, 46).output, 0);
      expect(run(line, 47).output, 1);
    });
  });

  group('line analysis', () {
    var id = 0;
    StudyAnalysis lap(int seconds) => StudyAnalysis.compute(
      measurements: [
        Measurement(
          id: ++id,
          studyId: 1,
          cycle: 1,
          stepId: null,
          kind: MeasurementKind.normal,
          startMicros: 0,
          endMicros: seconds * s,
          durationMicros: seconds * s,
        ),
      ],
      steps: const [],
      mode: StudyMode.simple,
      method: CycleTimeMethod.median,
    );

    test('store, dwell and retrieve time add to the lead time and go to '
        'the simulation', () {
      final line = LineAnalysis.of([
        LineStationInput(name: 'A', mode: StudyMode.simple, current: lap(10)),
        LineStationInput(
          name: 'B',
          mode: StudyMode.simple,
          current: lap(20),
          buffer: const LineBuffer(
            capacity: 8,
            storeMicros: 2 * s,
            retrieveMicros: 3 * s,
            minDwellMicros: 40 * s,
          ),
        ),
      ]);
      expect(line.leadTime, closeTo(75 * s, 1));
      final sim = LineSimulation.fromLine(line);
      expect(sim.stations[1].bufferBefore!.minDwellMicros, 40 * s);
    });

    test('a buffer without a dwell time does not add to the lead time', () {
      final line = LineAnalysis.of([
        LineStationInput(name: 'A', mode: StudyMode.simple, current: lap(10)),
        LineStationInput(
          name: 'B',
          mode: StudyMode.simple,
          current: lap(20),
          buffer: const LineBuffer(
            capacity: 8,
            storeMicros: 2 * s,
            retrieveMicros: 3 * s,
          ),
        ),
      ]);
      expect(line.leadTime, closeTo(30 * s, 1));
    });
  });
}
