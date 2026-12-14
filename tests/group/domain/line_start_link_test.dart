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
  int seconds, {
  SimBuffer? buffer,
  SimConveyor? conveyor,
}) => SimStation(
  name: name,
  machines: [SimMachine(name: name, cycleMicros: seconds * s)],
  bufferBefore: buffer,
  conveyorBefore: conveyor,
);

SimResult run(List<SimStation> line, int seconds) =>
    LineSimulation(line).run(horizonMicros: seconds * s);

/// A buffer or conveyor before the first station: the parts come from a
/// supply that always has one ready.
void main() {
  group('simulation', () {
    test('a conveyor before the first station delays the first part', () {
      final line = [
        station(
          'A',
          10,
          conveyor: const SimConveyor(capacity: 4, transportMicros: 30 * s),
        ),
        station('B', 10),
      ];
      // First part at A after 30 s, done at A 40, at B 50, then every 10 s.
      expect(run(line, 49).output, 0);
      expect(run(line, 50).output, 1);
      final r = run(line, 100);
      expect(r.output, 6);
      expect(r.conveyors[0]!.capacity, 4);
      expect(r.conveyors[0]!.maxLevel, 4);
    });

    test('a buffer with a dwell time before the first station: every part '
        'goes through it', () {
      // Stored 0–1, ready 31, retrieved 31–32, A 32–42.
      final line = [
        station(
          'A',
          10,
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 30 * s,
          ),
        ),
      ];
      expect(run(line, 41).output, 0);
      expect(run(line, 42).output, 1);
      final r = run(line, 200);
      expect(r.buffers[0]!.stores, greaterThan(0));
      // At the end one retrieved part may be at A and one wait before it.
      expect(r.buffers[0]!.retrieves, inInclusiveRange(r.output, r.output + 2));
    });

    test('the places of a buffer with a dwell time at the start limit the '
        'output', () {
      // Two places, 60 s dwell: at most 2 parts per 62 s, although A could
      // make a part every 10 s.
      final r = run([
        station(
          'A',
          10,
          buffer: const SimBuffer(
            capacity: 2,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 60 * s,
          ),
        ),
      ], 620);
      expect(r.output, lessThanOrEqualTo(20));
      expect(r.output, greaterThan(10));
    });

    test('a buffer without a dwell time before the first station never '
        'stores: the supply does not jam', () {
      final r = run([
        station(
          'A',
          10,
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
          ),
        ),
        station('B', 20),
      ], 1000);
      expect(r.buffers[0]!.stores, 0);
      expect(r.buffers[0]!.capacity, 5);
      expect(r.output, run([station('A', 10), station('B', 20)], 1000).output);
    });

    test('a jam buffer with a conveyor at the start never stores', () {
      final r = run([
        station(
          'A',
          10,
          conveyor: const SimConveyor(capacity: 3, transportMicros: 5 * s),
          buffer: const SimBuffer(
            capacity: 5,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
          ),
        ),
      ], 100);
      expect(r.buffers[0]!.stores, 0);
      // First part at A after 5 s, then every 10 s: done at 15, 25 … 95.
      expect(r.output, 9);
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

    test('a conveyor and a buffer before the first station count for the '
        'lead time and go to the simulation', () {
      final line = LineAnalysis.of([
        LineStationInput(
          name: 'A',
          mode: StudyMode.simple,
          current: lap(10),
          conveyor: const LineConveyor(capacity: 8, transportMicros: 30 * s),
          buffer: const LineBuffer(
            capacity: 4,
            storeMicros: 1 * s,
            retrieveMicros: 1 * s,
            minDwellMicros: 60 * s,
          ),
        ),
        LineStationInput(name: 'B', mode: StudyMode.simple, current: lap(20)),
      ]);
      expect(line.stations[0].conveyorBefore!.capacity, 8);
      expect(line.stations[0].bufferBefore!.capacity, 4);
      // 10 + 20 work, 30 transport, 1 + 60 + 1 in the buffer.
      expect(line.leadTime, closeTo(122 * s, 1));
      final sim = LineSimulation.fromLine(line);
      expect(sim.stations[0].conveyorBefore!.transportMicros, 30 * s);
      expect(sim.stations[0].bufferBefore!.minDwellMicros, 60 * s);
    });
  });
}
