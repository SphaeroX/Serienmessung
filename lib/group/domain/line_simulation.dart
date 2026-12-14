import 'line_analysis.dart';
import 'special_cycle.dart';

/// A machine of a simulated station with its (deterministic) cycle time.
class SimMachine {
  const SimMachine({
    required this.name,
    required this.cycleMicros,
    this.specialCycles = const [],
  });

  final String name;

  /// Measured cycle time without special cycles.
  final int cycleMicros;

  /// Every N-th part takes extra time; planned stops come first after half
  /// their interval, then every interval.
  final List<SpecialCycle> specialCycles;
}

/// A buffer before a station: a machine of its own that stores parts only
/// when the station is busy and retrieves them again when it is free.
///
/// With a minimum dwell time ([minDwellMicros] > 0, e.g. an oven that
/// heats the parts) every part goes through the buffer and stays there at
/// least that long before it can be retrieved.
class SimBuffer {
  const SimBuffer({
    required this.capacity,
    required this.storeMicros,
    required this.retrieveMicros,
    this.minDwellMicros = 0,
  });

  final int capacity;
  final int storeMicros;
  final int retrieveMicros;

  /// Time a part stays in the buffer at least, from the end of storing to
  /// the start of retrieving (0 = none: the buffer is a bypass).
  final int minDwellMicros;

  bool get hasMinDwell => minDwellMicros > 0;
}

/// A station: one or more machines working in parallel.
class SimStation {
  const SimStation({
    required this.name,
    required this.machines,
    this.waitForSlowest = false,
    this.bufferBefore,
    this.conveyorBefore,
  });

  final String name;
  final List<SimMachine> machines;

  /// The machines each make a part of one unit instead of sharing the
  /// work: the station takes one part, all machines start together, and
  /// the part moves on when the slowest machine is done. While one of them
  /// is stopped the station takes no new part.
  final bool waitForSlowest;
  final SimBuffer? bufferBefore;

  /// Conveyor from the station before; a buffer at the same place stores
  /// only when the conveyor is full.
  final SimConveyor? conveyorBefore;
}

/// A conveyor between two stations: [capacity] parts can be on it (moving
/// or jammed at its end), a part needs [transportMicros] to its end.
class SimConveyor {
  const SimConveyor({required this.capacity, required this.transportMicros});

  final int capacity;
  final int transportMicros;
}

/// Figures of a conveyor over the simulated time.
class SimConveyorStats {
  const SimConveyorStats({required this.capacity, required this.maxLevel});

  final int capacity;

  /// Most parts on the conveyor at the same time.
  final int maxLevel;
}

/// Machine [machine] of station [station] stops at [startMicros] for
/// [durationMicros]; a part in work is finished after the repair.
class SimFailure {
  const SimFailure({
    required this.station,
    required this.machine,
    required this.startMicros,
    required this.durationMicros,
  });

  final int station;
  final int machine;
  final int startMicros;
  final int durationMicros;
}

/// Figures of a station over the simulated time (all machines together).
class SimStationStats {
  const SimStationStats({
    required this.machines,
    required this.horizonMicros,
    required this.busyMicros,
    required this.blockedMicros,
    required this.downMicros,
  });

  final int machines;
  final int horizonMicros;

  /// Time spent working on parts.
  final int busyMicros;

  /// Time a finished part could not move on (jam).
  final int blockedMicros;
  final int downMicros;

  /// Share of the available machine time spent working (0..1).
  double get utilization =>
      horizonMicros == 0 ? 0 : busyMicros / (machines * horizonMicros);

  /// Time without a part to work on.
  int get starvedMicros =>
      machines * horizonMicros - busyMicros - blockedMicros - downMicros;
}

/// Figures of a buffer over the simulated time.
class SimBufferStats {
  const SimBufferStats({
    required this.capacity,
    required this.maxLevel,
    required this.endLevel,
    required this.stores,
    required this.retrieves,
    required this.handlingMicros,
  });

  final int capacity;
  final int maxLevel;
  final int endLevel;
  final int stores;
  final int retrieves;

  /// Time the buffer machine spent storing and retrieving.
  final int handlingMicros;
}

class SimResult {
  const SimResult({
    required this.output,
    required this.horizonMicros,
    required this.stations,
    required this.buffers,
    this.conveyors = const [],
  });

  /// Per station: statistics of the conveyor before it (null without one).
  final List<SimConveyorStats?> conveyors;

  /// Parts finished by the last station within the horizon.
  final int output;
  final int horizonMicros;
  final List<SimStationStats> stations;

  /// Per station: statistics of the buffer before it (null without one).
  final List<SimBufferStats?> buffers;
}

/// Result of one failure scenario: parts lost compared with the same line
/// without the failure, with the buffers and with all buffers removed.
class FailureScenario {
  const FailureScenario({
    required this.station,
    required this.machine,
    required this.lostWithBuffers,
    required this.lostWithoutBuffers,
  });

  final int station;
  final String machine;
  final int lostWithBuffers;
  final int lostWithoutBuffers;

  /// Parts the buffers save in this scenario.
  int get savedByBuffers => lostWithoutBuffers - lostWithBuffers;
}

enum _Phase { idle, busy, holding }

class _Machine {
  _Machine(this.cycle, this.specialCycles);

  final int cycle;
  final List<SpecialCycle> specialCycles;

  /// Parts started so far (for the every-N-parts rules).
  int parts = 0;

  /// Stops (failures and planned stops) as [start, end], merged where they
  /// overlap, in order. Stopped time is neither busy nor blocked time.
  final stops = <List<int>>[];
  _Phase phase = _Phase.idle;
  int workFrom = 0;
  int busyUntil = 0;
  int holdSince = 0;
  int downFrom = -1;
  int downUntil = -1;
  int busy = 0;
  int blocked = 0;

  bool isDown(int t) => t >= downFrom && t < downUntil;

  /// End of the stop that keeps the machine from taking work.
  int get stoppedUntil => downUntil;

  /// The machines that do the work: the machine itself.
  late final List<_Machine> workers = [this];

  /// Stops the machine at [t] for [duration] and returns the stopped time
  /// it adds: a stop during another one counts only where it lasts longer.
  int stop(int t, int duration) {
    final end = t + duration;
    if (isDown(t)) {
      if (end <= downUntil) return 0;
      final extra = end - downUntil;
      downUntil = end;
      stops.last[1] = downUntil;
      return extra;
    }
    downFrom = t;
    downUntil = end;
    stops.add([downFrom, downUntil]);
    return duration;
  }

  /// Time stopped between [from] and [to].
  int stoppedIn(int from, int to) {
    var sum = 0;
    for (final s in stops) {
      final a = s[0] > from ? s[0] : from;
      final b = s[1] < to ? s[1] : to;
      if (b > a) sum += b - a;
    }
    return sum;
  }

  /// Time between [from] and [to] the machine was not stopped.
  int runningIn(int from, int to) =>
      to > from ? to - from - stoppedIn(from, to) : 0;
}

/// The machines of a station that waits for its slowest machine, handled
/// as one machine: it takes a part when all of them are free and running,
/// and is done when the last of them is done. Work, blocked and stopped
/// time are still counted per machine.
class _Joint extends _Machine {
  _Joint(this.members)
    : super(
        members.map((m) => m.cycle).reduce((a, b) => a > b ? a : b),
        const [],
      );

  final List<_Machine> members;

  @override
  bool isDown(int t) => members.any((m) => m.isDown(t));

  @override
  int get stoppedUntil =>
      members.map((m) => m.downUntil).reduce((a, b) => a > b ? a : b);

  @override
  List<_Machine> get workers => members;

  /// When the last machine is done with the part in work.
  int get doneAt =>
      members.map((m) => m.busyUntil).reduce((a, b) => a > b ? a : b);
}

class _Conveyor {
  _Conveyor(this.spec);

  final SimConveyor spec;

  /// Times at which the parts on the conveyor reach its end, ascending.
  final parts = <int>[];

  int maxLevel = 0;

  bool get hasRoom => parts.length < spec.capacity;

  /// A part is at the end of the conveyor at [t].
  bool waiting(int t) => parts.isNotEmpty && parts.first <= t;

  void add(int readyAt) {
    var i = parts.length;
    while (i > 0 && parts[i - 1] > readyAt) {
      i--;
    }
    parts.insert(i, readyAt);
    if (parts.length > maxLevel) maxLevel = parts.length;
  }
}

class _Buffer {
  _Buffer(this.spec);

  final SimBuffer spec;
  int level = 0;
  int maxLevel = 0;
  bool storing = false;
  bool retrieving = false;
  int busyUntil = 0;

  /// Retrieved part waiting in front of the station (0 or 1).
  int infeed = 0;

  /// With a minimum dwell time: when each stored part may be retrieved,
  /// oldest first.
  final List<int> readyAt = [];

  /// A stored part may be retrieved at [t].
  bool ready(int t) =>
      !spec.hasMinDwell || (readyAt.isNotEmpty && readyAt.first <= t);
  int stores = 0;
  int retrieves = 0;

  bool get idle => !storing && !retrieving;
}

/// Deterministic, event-driven simulation of a line: stations in order,
/// unlimited raw parts before the first station, no space between stations
/// without a buffer (a finished part blocks its machine until the next
/// station takes it), the line starts empty. Of several free machines of a
/// station the fastest takes the next part.
///
/// A station that waits for its slowest machine ([SimStation.waitForSlowest])
/// works like one machine: it takes one part, and the part moves on when
/// all of its machines are done.
///
/// A buffer before a station is a machine of its own with one place in
/// front of the station. It stores a waiting part only on a real jam – when
/// the station cannot take the part before the buffer could have stored and
/// retrieved it; a part that can move on sooner passes on the conveyor.
/// Otherwise it brings a stored part to the place in front of the station
/// (also while the station works), which the station takes before parts on
/// the conveyor. The buffer handles one part at a time, so it empties
/// itself whenever the station has spare time.
///
/// A buffer at a conveyor stands at the station: on such a jam it takes the
/// part at the end of the full conveyor, which makes room for the next
/// part, and brings it back in front of the station once no part waits at
/// the end of the conveyor. Every part travels the conveyor.
class LineSimulation {
  const LineSimulation(this.stations);

  /// The measured stations of [line] with their buffers.
  factory LineSimulation.fromLine(LineAnalysis line) => LineSimulation([
    for (final st in line.stations)
      if (st.measured)
        SimStation(
          name: st.name,
          waitForSlowest: st.waitsForSlowest,
          machines: [
            for (final m in st.measuredMachines)
              SimMachine(
                name: m.name,
                cycleMicros: (m.baseCycleTime ?? m.cycleTime!).round(),
                specialCycles: m.specialCycles,
              ),
          ],
          bufferBefore: st.bufferBefore == null
              ? null
              : SimBuffer(
                  capacity: st.bufferBefore!.capacity,
                  storeMicros: st.bufferBefore!.storeMicros,
                  retrieveMicros: st.bufferBefore!.retrieveMicros,
                  minDwellMicros: st.bufferBefore!.minDwellMicros,
                ),
          conveyorBefore: st.conveyorBefore == null
              ? null
              : SimConveyor(
                  capacity: st.conveyorBefore!.capacity,
                  transportMicros: st.conveyorBefore!.transportMicros,
                ),
        ),
  ]);

  final List<SimStation> stations;

  /// Whether the line has a buffer that only stores on a jam. A buffer
  /// with a minimum dwell time is part of the process (every part goes
  /// through it), so it does not count.
  bool get hasBuffers => stations
      .skip(1)
      .any((s) => s.bufferBefore != null && !s.bufferBefore!.hasMinDwell);

  /// The same line without any buffer that only stores on a jam (conveyors
  /// and buffers with a minimum dwell time stay).
  LineSimulation withoutBuffers() => LineSimulation([
    for (final s in stations)
      SimStation(
        name: s.name,
        machines: s.machines,
        waitForSlowest: s.waitForSlowest,
        bufferBefore: s.bufferBefore != null && s.bufferBefore!.hasMinDwell
            ? s.bufferBefore
            : null,
        conveyorBefore: s.conveyorBefore,
      ),
  ]);

  /// For every machine: parts lost when it stops at [startMicros] for
  /// [durationMicros], with the buffers and without them.
  List<FailureScenario> failureScenarios({
    required int horizonMicros,
    required int durationMicros,
    required int startMicros,
  }) {
    final plain = withoutBuffers();
    final base = run(horizonMicros: horizonMicros).output;
    final plainBase = plain.run(horizonMicros: horizonMicros).output;
    return [
      for (var si = 0; si < stations.length; si++)
        for (var mi = 0; mi < stations[si].machines.length; mi++)
          () {
            final failure = SimFailure(
              station: si,
              machine: mi,
              startMicros: startMicros,
              durationMicros: durationMicros,
            );
            return FailureScenario(
              station: si,
              machine: stations[si].machines[mi].name,
              lostWithBuffers:
                  base -
                  run(horizonMicros: horizonMicros, failure: failure).output,
              lostWithoutBuffers:
                  plainBase -
                  plain
                      .run(horizonMicros: horizonMicros, failure: failure)
                      .output,
            );
          }(),
    ];
  }

  /// Runs the line over [horizonMicros] with [failure] and all [failures]
  /// (stops of the same machine that overlap count only once).
  SimResult run({
    required int horizonMicros,
    SimFailure? failure,
    List<SimFailure> failures = const [],
  }) {
    for (final s in stations) {
      for (final m in s.machines) {
        if (m.cycleMicros <= 0) {
          // Such a machine would finish parts without time passing.
          throw ArgumentError.value(
            m.cycleMicros,
            'cycleMicros',
            'machine "${m.name}" needs a cycle time greater than 0',
          );
        }
      }
    }
    final h = horizonMicros;
    final machines = [
      for (final s in stations)
        [for (final m in s.machines) _Machine(m.cycleMicros, m.specialCycles)],
    ];
    // What takes and passes on parts: the machines, or all machines of a
    // station that waits for its slowest machine as one.
    final joints = [
      for (var si = 0; si < stations.length; si++)
        stations[si].waitForSlowest && machines[si].length > 1
            ? _Joint(machines[si])
            : null,
    ];
    final units = [
      for (var si = 0; si < stations.length; si++)
        joints[si] == null ? machines[si] : <_Machine>[joints[si]!],
    ];
    // Stops of all machines (planned stops and failures), by start time:
    // (start, duration, station, machine).
    final stops = <(int, int, int, int)>[
      for (var si = 0; si < stations.length; si++)
        for (var mi = 0; mi < stations[si].machines.length; mi++)
          for (final c in stations[si].machines[mi].specialCycles)
            if (c.kind == SpecialCycleKind.time &&
                c.interval > 0 &&
                c.durationMicros > 0)
              for (
                var at = c.interval ~/ 2;
                at <= horizonMicros;
                at += c.interval
              )
                (at, c.durationMicros, si, mi),
      for (final f in [?failure, ...failures])
        (f.startMicros, f.durationMicros, f.station, f.machine),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    var nextStop = 0;
    final buffers = [
      for (var i = 0; i < stations.length; i++)
        stations[i].bufferBefore != null
            ? _Buffer(stations[i].bufferBefore!)
            : null,
    ];
    final conveyors = [
      for (var i = 0; i < stations.length; i++)
        stations[i].conveyorBefore != null
            ? _Conveyor(stations[i].conveyorBefore!)
            : null,
    ];
    var output = 0;
    final last = stations.length - 1;

    void start(_Machine u, int t) {
      for (final m in u.workers) {
        final from = m.isDown(t) ? m.downUntil : t;
        m.parts += 1;
        var time = m.cycle;
        for (final c in m.specialCycles) {
          if (c.kind == SpecialCycleKind.parts &&
              c.interval > 0 &&
              m.parts % c.interval == 0) {
            time += c.durationMicros;
          }
        }
        m.phase = _Phase.busy;
        m.workFrom = from;
        m.busyUntil = from + time;
      }
      if (u is _Joint) {
        u
          ..phase = _Phase.busy
          ..workFrom = t
          ..busyUntil = u.doneAt;
      }
    }

    // Counts the work on the current part up to [until]; a machine of a
    // waiting station that is done earlier only waits from then on.
    void worked(_Machine u, int until) {
      for (final m in u.workers) {
        m.busy += m.runningIn(
          m.workFrom,
          m.busyUntil < until ? m.busyUntil : until,
        );
        if (!identical(m, u)) m.phase = _Phase.idle;
      }
    }

    // Counts the time the finished part has waited up to [until].
    void held(_Machine u, int until) {
      for (final m in u.workers) {
        m.blocked += m.runningIn(u.holdSince, until);
      }
    }

    void release(_Machine u, int t) {
      held(u, t);
      u.phase = _Phase.idle;
    }

    bool available(_Machine m, int t) => m.phase == _Phase.idle && !m.isDown(t);

    // Machines waiting with a finished part, the oldest part first; of
    // parts finished at the same time the fastest machine's.
    List<_Machine> waiting(List<_Machine> row) =>
        [
          for (final m in row)
            if (m.phase == _Phase.holding) m,
        ]..sort((a, b) {
          final c = a.holdSince.compareTo(b.holdSince);
          return c != 0 ? c : a.cycle.compareTo(b.cycle);
        });

    // Times from [t] until station [si] can take its next [count] parts:
    // its machines in the order they become free, each again one cycle
    // later. A machine waiting with a finished part is free when the
    // station behind it takes that part.
    List<int> takeTimes(int si, int count, int t) {
      final own = units[si];
      final holders = waiting(own);
      var leave = const <int>[];
      if (holders.isNotEmpty) {
        final c = conveyors[si + 1];
        // Parts the next station takes first.
        final ahead = buffers[si + 1]?.infeed ?? 0;
        final next = takeTimes(si + 1, ahead + holders.length, t);
        leave = [
          for (var k = 0; k < holders.length; k++)
            // A place on a full conveyor: when its part is taken.
            c != null && k < c.parts.length && c.parts[k] - t > next[ahead + k]
                ? c.parts[k] - t
                : next[ahead + k],
        ];
      }
      final free = [
        for (final m in own)
          switch (m.phase) {
            _Phase.idle => m.isDown(t) ? m.stoppedUntil - t : 0,
            _Phase.busy => m.busyUntil - t,
            _Phase.holding => leave[holders.indexOf(m)],
          },
      ];
      final times = <int>[];
      while (times.length < count) {
        var first = 0;
        for (var k = 1; k < free.length; k++) {
          if (free[k] < free[first]) first = k;
        }
        times.add(free[first]);
        free[first] += own[first].cycle;
      }
      return times;
    }

    // A real jam: the station takes its ([queued] + 1)-th part later than
    // the buffer [b] needs to store a part and bring it back.
    bool jam(int si, _Buffer b, int queued, int t) =>
        takeTimes(si, queued + 1, t).last >
        b.spec.storeMicros + b.spec.retrieveMicros;

    void dispatch(int t) {
      var changed = true;
      while (changed) {
        changed = false;
        for (var si = last; si >= 0; si--) {
          final own = units[si];
          // Before the first station a supply always has a part ready.
          final supply = si == 0;
          if (supply && buffers[0] == null && conveyors[0] == null) {
            for (final m in own) {
              if (available(m, t)) {
                start(m, t);
                changed = true;
              }
            }
            continue;
          }
          // A part goes to the fastest free machine.
          final free = [
            for (final m in own)
              if (available(m, t)) m,
          ]..sort((a, b) => a.cycle.compareTo(b.cycle));
          final holders = supply ? <_Machine>[] : waiting(units[si - 1]);
          // A finished part (or one of the supply) waits to move on.
          bool hasPart() => supply || holders.isNotEmpty;
          // Takes the oldest waiting part.
          void pass() {
            if (!supply) release(holders.removeAt(0), t);
          }

          final b = buffers[si];
          final c = conveyors[si];
          // A retrieved part waiting in front of the station is older than
          // anything on the conveyor: it goes first.
          while (b != null && b.infeed > 0 && free.isNotEmpty) {
            b.infeed -= 1;
            start(free.removeAt(0), t);
            changed = true;
          }
          if (b != null && b.spec.hasMinDwell) {
            // Every part goes through the buffer: the station takes parts
            // only from it (above), and parts that left the station before
            // (at the end of the conveyor, if any) go into it.
            if (c != null) {
              while (hasPart() && c.hasRoom) {
                pass();
                c.add(t + c.spec.transportMicros);
                changed = true;
              }
            }
            if (!b.idle) continue;
            if (b.level > 0 && b.infeed == 0 && b.ready(t)) {
              // Bring the part that has stayed long enough in front of the
              // station.
              b
                ..level -= 1
                ..readyAt.removeAt(0)
                ..retrieving = true
                ..busyUntil = t + b.spec.retrieveMicros
                ..retrieves += 1;
              changed = true;
            } else if (b.level < b.spec.capacity &&
                (c != null ? c.waiting(t) : hasPart())) {
              if (c != null) {
                c.parts.removeAt(0);
              } else {
                pass();
              }
              b
                ..storing = true
                ..busyUntil = t + b.spec.storeMicros
                ..stores += 1;
              changed = true;
            }
            continue;
          }
          if (c != null) {
            // Parts at the end of the conveyor go to free machines.
            while (free.isNotEmpty && c.waiting(t)) {
              c.parts.removeAt(0);
              start(free.removeAt(0), t);
              changed = true;
            }
            // Finished parts leave on the conveyor while it has room.
            while (hasPart() && c.hasRoom) {
              pass();
              c.add(t + c.spec.transportMicros);
              changed = true;
            }
            if (b == null || !b.idle) continue;
            // The supply never jams: a buffer there never stores.
            if (!supply &&
                holders.isNotEmpty &&
                b.level < b.spec.capacity &&
                c.waiting(t) &&
                jam(si, b, b.infeed, t)) {
              // The conveyor is full and jammed: store the part at its end,
              // the oldest waiting part takes the free place.
              c.parts.removeAt(0);
              release(holders.removeAt(0), t);
              c.add(t + c.spec.transportMicros);
              b
                ..storing = true
                ..busyUntil = t + b.spec.storeMicros
                ..stores += 1;
              changed = true;
            } else if (b.level > 0 && b.infeed == 0 && !c.waiting(t)) {
              // No part waits at the end of the conveyor: bring a stored
              // part in front of the station.
              b
                ..level -= 1
                ..retrieving = true
                ..busyUntil = t + b.spec.retrieveMicros
                ..retrieves += 1;
              changed = true;
            }
            continue;
          }
          // Direct pass on the conveyor.
          while (free.isNotEmpty && hasPart()) {
            pass();
            start(free.removeAt(0), t);
            changed = true;
          }
          if (b == null || !b.idle) continue;
          if (!supply &&
              holders.isNotEmpty &&
              b.level < b.spec.capacity &&
              jam(si, b, b.infeed, t)) {
            // Real jam: store the oldest waiting part, its machine is free
            // again.
            release(holders.removeAt(0), t);
            b
              ..storing = true
              ..busyUntil = t + b.spec.storeMicros
              ..stores += 1;
            changed = true;
          } else if (b.level > 0 && b.infeed == 0) {
            // Bring a stored part in front of the station while it works.
            b
              ..level -= 1
              ..retrieving = true
              ..busyUntil = t + b.spec.retrieveMicros
              ..retrieves += 1;
            changed = true;
          }
        }
      }
    }

    dispatch(0);
    var now = 0;
    while (true) {
      int? next;
      void consider(int v) {
        if (next == null || v < next!) next = v;
      }

      for (final row in units) {
        for (final m in row) {
          if (m.phase == _Phase.busy) consider(m.busyUntil);
          // An idle machine may take work again after its repair.
          if (m.phase == _Phase.idle && m.stoppedUntil > now) {
            consider(m.stoppedUntil);
          }
        }
      }
      for (final b in buffers) {
        if (b == null) continue;
        if (!b.idle) consider(b.busyUntil);
        // A part in a buffer with a dwell time becomes ready.
        if (b.readyAt.isNotEmpty && b.readyAt.first > now) {
          consider(b.readyAt.first);
        }
      }
      for (final c in conveyors) {
        if (c == null) continue;
        for (final ready in c.parts) {
          if (ready > now) {
            consider(ready);
            break;
          }
        }
      }
      if (nextStop < stops.length) consider(stops[nextStop].$1);
      if (next == null || next! > h) break;
      final t = next!;
      now = t;

      while (nextStop < stops.length && stops[nextStop].$1 == t) {
        final (_, duration, si, mi) = stops[nextStop++];
        final m = machines[si][mi];
        final extra = m.stop(t, duration);
        if (m.phase == _Phase.busy && m.busyUntil > t) {
          m.busyUntil += extra;
        }
        // A waiting station is done when its last machine is done.
        final joint = joints[si];
        if (joint != null && joint.phase == _Phase.busy) {
          joint.busyUntil = joint.doneAt;
        }
      }
      for (var si = 0; si <= last; si++) {
        for (final m in units[si]) {
          if (m.phase == _Phase.busy && m.busyUntil == t) {
            worked(m, t);
            if (si == last) {
              output++;
              m.phase = _Phase.idle;
            } else {
              m
                ..phase = _Phase.holding
                ..holdSince = t;
            }
          }
        }
      }
      for (var i = 0; i <= last; i++) {
        final b = buffers[i];
        if (b == null || b.idle || b.busyUntil != t) continue;
        if (b.storing) {
          b
            ..storing = false
            ..level += 1;
          if (b.spec.hasMinDwell) b.readyAt.add(t + b.spec.minDwellMicros);
          if (b.level > b.maxLevel) b.maxLevel = b.level;
        } else {
          b
            ..retrieving = false
            ..infeed += 1;
        }
      }
      dispatch(t);
    }

    // Close the open intervals at the horizon.
    for (final row in units) {
      for (final m in row) {
        if (m.phase == _Phase.holding) {
          held(m, h);
        } else if (m.phase == _Phase.busy) {
          worked(m, h);
        }
      }
    }
    int down(_Machine m) => m.stoppedIn(0, h);

    return SimResult(
      output: output,
      horizonMicros: h,
      stations: [
        for (var si = 0; si <= last; si++)
          SimStationStats(
            machines: machines[si].length,
            horizonMicros: h,
            busyMicros: machines[si].fold(0, (a, m) => a + m.busy),
            blockedMicros: machines[si].fold(0, (a, m) => a + m.blocked),
            downMicros: machines[si].fold(0, (a, m) => a + down(m)),
          ),
      ],
      conveyors: [
        for (final c in conveyors)
          c == null
              ? null
              : SimConveyorStats(
                  capacity: c.spec.capacity,
                  maxLevel: c.maxLevel,
                ),
      ],
      buffers: [
        for (final b in buffers)
          b == null
              ? null
              : SimBufferStats(
                  capacity: b.spec.capacity,
                  maxLevel: b.maxLevel,
                  endLevel: b.level + (b.storing || b.retrieving ? 1 : 0),
                  stores: b.stores,
                  retrieves: b.retrieves,
                  handlingMicros:
                      b.stores * b.spec.storeMicros +
                      b.retrieves * b.spec.retrieveMicros,
                ),
      ],
    );
  }
}
