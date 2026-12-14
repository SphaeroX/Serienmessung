import '../../analysis/domain/analysis.dart';
import '../../study/domain/study.dart';
import 'special_cycle.dart';
import 'station_resources.dart';
import 'stations.dart';

/// One study of a group (a machine of the line).
class LineStationInput {
  const LineStationInput({
    required this.name,
    required this.mode,
    required this.current,
    this.previous,
    this.parallel = false,
    this.coupled = false,
    this.count = 1,
    this.buffer,
    this.conveyor,
    this.specialCycles = const [],
  });

  /// Special cycles and planned stops of this machine.
  final List<SpecialCycle> specialCycles;

  /// Handles every part of its station instead of sharing the parts with
  /// the station's other members (ignored in a station of one member).
  /// A station of such members only waits for its slowest one; a station
  /// with both kinds is evaluated by [StationResources].
  final bool coupled;

  /// Equal machines this input stands for, or parts it handles per own
  /// cycle when it is [coupled].
  final int count;

  /// Conveyor before this member's station (first member only).
  final LineConveyor? conveyor;

  final String name;
  final StudyMode mode;
  final StudyAnalysis current;

  /// Buffer before this member's station (only used on a station's first
  /// member).
  final LineBuffer? buffer;

  /// Analysis of the most recently archived revision (optional).
  final StudyAnalysis? previous;

  /// Works in parallel with the input before it (same station).
  final bool parallel;
}

/// A buffer (intermediate storage) before a station.
///
/// With a minimum dwell time ([minDwellMicros] > 0, e.g. an oven) every
/// part goes through the buffer and stays there at least that long;
/// otherwise the buffer only stores parts on a jam.
class LineBuffer {
  const LineBuffer({
    required this.capacity,
    required this.storeMicros,
    required this.retrieveMicros,
    this.minDwellMicros = 0,
  });

  final int capacity;
  final int storeMicros;
  final int retrieveMicros;
  final int minDwellMicros;

  bool get hasMinDwell => minDwellMicros > 0;

  /// Time every part spends in the buffer (0 without a dwell time).
  int get passMicros =>
      hasMinDwell ? storeMicros + minDwellMicros + retrieveMicros : 0;
}

/// A conveyor before a station: parts that can jam on it and the time a
/// part needs from the station before.
class LineConveyor {
  const LineConveyor({required this.capacity, required this.transportMicros});

  final int capacity;
  final int transportMicros;
}

/// Part of a station bar: one step (or the whole cycle without steps).
class LineSegment {
  const LineSegment(this.name, this.micros);

  final String name;
  final double micros;
}

/// A machine of a station.
class LineMachine {
  const LineMachine({
    required this.name,
    required this.mode,
    required this.cycleTime,
    required this.previousCycleTime,
    this.baseCycleTime,
    this.specialCycles = const [],
    this.copy = 1,
  });

  final String name;
  final StudyMode mode;

  /// Which of the equal machines of a member counted ×n this is (1-based;
  /// 1 for every other machine).
  final int copy;

  /// Effective cycle time (µs) including the [specialCycles]; null without
  /// complete cycles (or step timer).
  final double? cycleTime;
  final double? previousCycleTime;

  /// Measured real cycle time without special cycles.
  final double? baseCycleTime;
  final List<SpecialCycle> specialCycles;

  bool get measured => cycleTime != null;
}

/// A station of the line: one machine, several machines working in
/// parallel, or a mixed station ([resources]). The capacities of parallel
/// machines add up (each machine makes whole parts), unless the station
/// [waitsForSlowest].
class LineStation {
  const LineStation({
    required this.name,
    required this.position,
    required this.mode,
    required this.machines,
    required this.cycleTime,
    required this.leadTime,
    required this.previousCycleTime,
    required this.share,
    required this.idle,
    required this.segments,
    required this.isBottleneck,
    this.waitsForSlowest = false,
    this.bufferBefore,
    this.conveyorBefore,
    this.resources,
  });

  /// The members of a mixed station: some share the parts, some handle
  /// every part (e.g. machines served by loaders). The station then counts
  /// as one machine ([machines] has one entry with its cycle time), so
  /// failure risk, simulation and reports treat it as one.
  final StationResources? resources;

  bool get isMixed => resources != null;

  /// All members handle every part (e.g. each makes a part of one unit
  /// that is joined afterwards): the station is done when its slowest
  /// machine is done, and it stops when one of them stops. Never set for a
  /// station with one machine.
  final bool waitsForSlowest;

  /// Conveyor between the previous station and this one.
  final LineConveyor? conveyorBefore;

  /// Buffer between the previous station and this one.
  final LineBuffer? bufferBefore;

  /// Machine name, or the names of the parallel machines.
  final String name;

  /// 0-based place of the station in the line.
  final int position;

  /// Mode of the first machine.
  final StudyMode mode;
  final List<LineMachine> machines;

  /// Effective cycle time (µs): 1 / Σ(1 / machine cycle time) over the
  /// measured machines, or the slowest of them if the station
  /// [waitsForSlowest]; null if none is measured.
  final double? cycleTime;

  /// Time one part spends in the station (µs): the mean machine cycle time,
  /// or the slowest machine if the station [waitsForSlowest].
  final double? leadTime;

  /// Effective cycle time of the previous revisions; null unless every
  /// measured machine has one.
  final double? previousCycleTime;

  /// Share of the sum of all station cycle times (0..1).
  final double share;

  /// Waiting time per cycle compared with the bottleneck (µs).
  final double? idle;

  /// Step times scaled so that they add up to [cycleTime] (parallel
  /// stations: one segment).
  final List<LineSegment> segments;
  final bool isBottleneck;

  bool get measured => cycleTime != null;

  bool get isParallel => machines.length > 1;

  List<LineMachine> get measuredMachines => [
    for (final m in machines)
      if (m.measured) m,
  ];
}

/// Effective cycle time of machines working in parallel (µs).
double? parallelCycleTime(Iterable<double> times) {
  final rate = times.fold<double>(0, (a, t) => a + 1 / t);
  return rate == 0 ? null : 1 / rate;
}

/// Cycle time of a station that waits for its slowest machine (µs).
double? slowestCycleTime(Iterable<double> times) =>
    times.isEmpty ? null : times.reduce((a, b) => a > b ? a : b);

/// The studies of a group looked at as one line (stations in group order).
///
/// - [totalTime]: sum of the (effective) station cycle times.
/// - [leadTime]: time one part needs through the line (one machine per
///   station, no buffers or transport).
/// - [lineCycleTime]: the slowest station (bottleneck) paces the line.
/// - [balance]: total / (stations × bottleneck), 1 = perfectly balanced.
/// - [outputPerHour]: parts per hour at the bottleneck pace.
class LineAnalysis {
  const LineAnalysis({
    required this.stations,
    required this.totalTime,
    required this.leadTime,
    required this.lineCycleTime,
    required this.previousTotalTime,
    required this.previousLineCycleTime,
  });

  factory LineAnalysis.of(List<LineStationInput> inputs) {
    // Time per own cycle with waiting steps left out. A cycle time below
    // one microsecond is no measurement (the line would have no pace and
    // the simulation could never finish a part).
    double? cycle(StudyAnalysis? a, StudyMode mode) =>
        a == null ||
            mode == StudyMode.stepTimer ||
            a.cycleStats.n == 0 ||
            a.workCycleTime < 1
        ? null
        : a.workCycleTime;
    double? effective(double? base, List<SpecialCycle> cycles) =>
        base == null || cycles.isEmpty
        ? base
        : effectiveCycleTime(base, cycles);
    // Time per own cycle, special cycles included.
    double? work(StudyAnalysis? a, LineStationInput i) =>
        effective(cycle(a, i.mode), i.specialCycles);
    int count(int k) => inputs[k].count.clamp(1, Study.maxCount);
    // Time per part of a member handling [count] parts per own cycle: the
    // rules count parts, so they act on the time per part.
    double? perPart(StudyAnalysis? a, int k) => effective(
      _per(cycle(a, inputs[k].mode), count(k)),
      inputs[k].specialCycles,
    );
    final groups = stationGroups([for (final i in inputs) i.parallel]);
    // Only a member of a station with several members handles every part.
    bool coupled(List<int> group, int k) =>
        group.length > 1 && inputs[k].coupled;
    StationResources resourcesOf(
      List<int> group,
      StudyAnalysis? Function(LineStationInput) pick,
    ) {
      ResourceInput input(int k) => ResourceInput(
        name: inputs[k].name,
        // Equal machines each have their own rules; a member handling
        // several parts per cycle meets its rules per part.
        workMicros: coupled(group, k)
            ? _times(perPart(pick(inputs[k]), k), count(k))
            : work(pick(inputs[k]), inputs[k]),
        count: count(k),
      );
      return StationResources.of(
        shared: [
          for (final k in group)
            if (!coupled(group, k)) input(k),
        ],
        coupled: [
          for (final k in group)
            if (coupled(group, k)) input(k),
        ],
      );
    }

    // A station whose members partly share the parts and partly handle
    // every part; it counts as one machine.
    final resources = [
      for (final group in groups)
        group.any((k) => coupled(group, k)) &&
                !group.every((k) => coupled(group, k))
            ? resourcesOf(group, (i) => i.current)
            : null,
    ];
    // Time of the previous revisions; only when every member measured now
    // has one.
    double? previousMixed(List<int> group) =>
        group.any(
          (k) =>
              work(inputs[k].current, inputs[k]) != null &&
              work(inputs[k].previous, inputs[k]) == null,
        )
        ? null
        : resourcesOf(group, (i) => i.previous).cycleTime;
    // All members handle every part: the station waits for its slowest.
    final waits = [
      for (final group in groups)
        group.length > 1 && group.every((k) => coupled(group, k)),
    ];
    final machines = [
      for (var g = 0; g < groups.length; g++)
        if (resources[g] != null)
          [
            LineMachine(
              name: [
                for (final k in groups[g])
                  if (!coupled(groups[g], k)) inputs[k].name,
              ].join(' / '),
              mode: inputs[groups[g].first].mode,
              cycleTime: resources[g]!.cycleTime,
              previousCycleTime: previousMixed(groups[g]),
              baseCycleTime: resources[g]!.cycleTime,
            ),
          ]
        else if (waits[g])
          // Time per part: a member handling n parts per own cycle.
          [
            for (final k in groups[g])
              LineMachine(
                name: inputs[k].name,
                mode: inputs[k].mode,
                cycleTime: perPart(inputs[k].current, k),
                previousCycleTime: perPart(inputs[k].previous, k),
                baseCycleTime: _per(
                  cycle(inputs[k].current, inputs[k].mode),
                  count(k),
                ),
                specialCycles: inputs[k].specialCycles,
              ),
          ]
        else
          // A member counted ×n stands for n equal machines.
          [
            for (final k in groups[g])
              for (var c = 1; c <= count(k); c++)
                LineMachine(
                  name: count(k) == 1
                      ? inputs[k].name
                      : '${inputs[k].name} ($c)',
                  mode: inputs[k].mode,
                  cycleTime: work(inputs[k].current, inputs[k]),
                  previousCycleTime: work(inputs[k].previous, inputs[k]),
                  baseCycleTime: cycle(inputs[k].current, inputs[k].mode),
                  specialCycles: inputs[k].specialCycles,
                  copy: c,
                ),
          ],
    ];
    double? stationTime(int k, Iterable<double> times) =>
        waits[k] ? slowestCycleTime(times) : parallelCycleTime(times);
    final times = [
      for (var k = 0; k < groups.length; k++)
        stationTime(k, [for (final m in machines[k]) ?m.cycleTime]),
    ];
    final previous = [
      for (var k = 0; k < groups.length; k++)
        machines[k].any((m) => m.measured && m.previousCycleTime == null)
            ? null
            : stationTime(k, [
                for (final m in machines[k])
                  if (m.measured) m.previousCycleTime!,
              ]),
    ];
    final measured = [for (final t in times) ?t];
    final total = measured.fold<double>(0, (a, b) => a + b);
    final max = measured.isEmpty
        ? null
        : measured.reduce((a, b) => a > b ? a : b);
    final bottleneck = max == null ? -1 : times.indexOf(max);
    final comparable =
        measured.isNotEmpty &&
        [
          for (var k = 0; k < groups.length; k++)
            if (times[k] != null) previous[k],
        ].every((p) => p != null);
    final prevTimes = [
      for (var k = 0; k < groups.length; k++)
        if (times[k] != null && previous[k] != null) previous[k]!,
    ];
    double? lead(List<LineMachine> ms) {
      final t = [for (final m in ms) ?m.cycleTime];
      return t.isEmpty ? null : t.reduce((a, b) => a + b) / t.length;
    }

    final stations = [
      for (var k = 0; k < groups.length; k++)
        LineStation(
          name: resources[k] != null
              ? machines[k].single.name
              : [for (final i in groups[k]) inputs[i].name].join(' / '),
          position: k,
          mode: machines[k].first.mode,
          machines: machines[k],
          cycleTime: times[k],
          leadTime: resources[k] != null
              ? (times[k] == null ? null : resources[k]!.sharedTime)
              : waits[k]
              ? _slowestCycle(machines[k], [
                  for (final i in groups[k]) count(i),
                ])
              : lead(machines[k]),
          resources: resources[k],
          previousCycleTime: previous[k],
          share: times[k] == null || total == 0 ? 0 : times[k]! / total,
          idle: times[k] == null ? null : max! - times[k]!,
          segments: resources[k] != null
              ? [
                  if (times[k] != null)
                    LineSegment(machines[k].single.name, times[k]!),
                ]
              : machines[k].length == 1
              ? _segments(inputs[groups[k].single], times[k])
              : times[k] == null
              ? const []
              : [LineSegment(machines[k].first.name, times[k]!)],
          isBottleneck: k == bottleneck,
          waitsForSlowest: waits[k],
          bufferBefore: k == 0 ? null : inputs[groups[k].first].buffer,
          conveyorBefore: k == 0 ? null : inputs[groups[k].first].conveyor,
        ),
    ];
    return LineAnalysis(
      stations: stations,
      totalTime: total,
      // One part: its machine in every station plus the transport times
      // and the time in buffers every part goes through.
      leadTime: [
        for (final s in stations) ...[
          ?s.leadTime,
          if (s.conveyorBefore != null) s.conveyorBefore!.transportMicros,
          if (s.bufferBefore != null && s.bufferBefore!.hasMinDwell)
            s.bufferBefore!.passMicros,
        ],
      ].fold<double>(0, (a, b) => a + b),
      lineCycleTime: max,
      previousTotalTime: comparable
          ? prevTimes.fold<double>(0, (a, b) => a + b)
          : null,
      previousLineCycleTime: comparable
          ? prevTimes.reduce((a, b) => a > b ? a : b)
          : null,
    );
  }

  static double? _per(double? time, int count) =>
      time == null ? null : time / count;

  static double? _times(double? time, int count) =>
      time == null ? null : time * count;

  /// Longest own cycle of the [machines] of a waiting station (one per
  /// member, [counts] parts per cycle): each part stays in its member for
  /// the whole cycle.
  static double? _slowestCycle(List<LineMachine> machines, List<int> counts) {
    double? slowest;
    for (var i = 0; i < machines.length; i++) {
      final t = machines[i].cycleTime;
      if (t == null) continue;
      final own = t * counts[i];
      if (slowest == null || own > slowest) slowest = own;
    }
    return slowest;
  }

  static List<LineSegment> _segments(LineStationInput i, double? cycle) {
    if (cycle == null) return const [];
    final steps = [
      for (final st in i.current.steps)
        if (st.stats.n > 0 && st.realTime > 0 && !st.step.waiting) st,
    ];
    final sum = steps.fold<double>(0, (a, st) => a + st.realTime);
    if (steps.isEmpty || sum == 0) return [LineSegment(i.name, cycle)];
    return [
      for (final st in steps)
        LineSegment(st.step.name, st.realTime * cycle / sum),
    ];
  }

  final List<LineStation> stations;
  final double totalTime;
  final double leadTime;
  final double? lineCycleTime;
  final double? previousTotalTime;
  final double? previousLineCycleTime;

  int get measuredCount => stations.where((s) => s.measured).length;

  LineStation? get bottleneck {
    for (final s in stations) {
      if (s.isBottleneck) return s;
    }
    return null;
  }

  double? get balance => lineCycleTime == null || lineCycleTime == 0
      ? null
      : totalTime / (measuredCount * lineCycleTime!);

  double? get outputPerHour => lineCycleTime == null || lineCycleTime == 0
      ? null
      : 3600 * 1000000 / lineCycleTime!;

  double? get totalDelta =>
      previousTotalTime == null ? null : totalTime - previousTotalTime!;

  double? get totalDeltaRatio => totalDelta == null || previousTotalTime == 0
      ? null
      : totalDelta! / previousTotalTime!;

  double? get lineCycleDelta =>
      previousLineCycleTime == null || lineCycleTime == null
      ? null
      : lineCycleTime! - previousLineCycleTime!;
}
