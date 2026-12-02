/// A member of a station as its resources see it: [count] equal machines
/// (or, for a member that handles every part, parts per own cycle), each
/// occupied [workMicros] per own cycle with waiting steps left out. Null =
/// not measured.
class ResourceInput {
  const ResourceInput({
    required this.name,
    required this.workMicros,
    this.count = 1,
  });

  final String name;
  final double? workMicros;
  final int count;
}

/// A member of the evaluated station.
class StationResource {
  const StationResource({
    required this.name,
    required this.coupled,
    required this.factor,
    required this.workMicros,
    required this.perPart,
    required this.utilization,
    required this.idlePerCycle,
    required this.isBottleneck,
  });

  final String name;

  /// Handles every part of the station (otherwise it shares the parts with
  /// the other sharing members).
  final bool coupled;

  /// Number of machines, or parts per own cycle of a coupled member.
  final int factor;

  /// Time of one own cycle without waiting (µs); null = not measured.
  final double? workMicros;

  /// Time per part (µs): [workMicros] / [factor].
  final double? perPart;

  /// Share of the station cycle time the member works (0..1); the sharing
  /// members share one value.
  final double? utilization;

  /// Waiting time per own cycle at the pace of the station (µs).
  final double? idlePerCycle;
  final bool isBottleneck;

  bool get measured => workMicros != null;
}

/// Cycle time of a station with a given number of sharing machines.
class StationOption {
  const StationOption({
    required this.machines,
    required this.cycleTime,
    required this.sharedAreBottleneck,
  });

  final int machines;
  final double cycleTime;
  final bool sharedAreBottleneck;
}

/// A station whose members partly share the parts and partly handle every
/// part, e.g. machines served by loaders on a shared rail.
///
/// Every coupled member touches every part, the sharing members share the
/// parts. So the station is as fast as its slowest coupled member or as its
/// sharing members together:
/// cycle time = max(coupled times per part, 1 / Σ(count / shared time)).
class StationResources {
  const StationResources._({
    required this.resources,
    required this.cycleTime,
    required this.coupledPace,
    required this.sharedPace,
    required this.sharedTime,
    required this.singleSharedTime,
  });

  factory StationResources.of({
    required List<ResourceInput> shared,
    required List<ResourceInput> coupled,
  }) {
    double? perPart(double? work, int factor) =>
        work == null || work <= 0 || factor < 1 ? null : work / factor;
    final sharedTimes = [
      for (final m in shared) perPart(m.workMicros, m.count),
    ];
    final coupledTimes = [
      for (final c in coupled) perPart(c.workMicros, c.count),
    ];
    final rate = sharedTimes.fold<double>(
      0,
      (a, t) => t == null ? a : a + 1 / t,
    );
    final measuredCoupled = [for (final t in coupledTimes) ?t];
    final sharedPace = rate == 0 ? null : 1 / rate;
    final coupledPace = measuredCoupled.isEmpty
        ? null
        : measuredCoupled.reduce((a, b) => a > b ? a : b);
    final cycle = sharedPace == null || coupledPace == null
        ? null
        : (sharedPace > coupledPace ? sharedPace : coupledPace);
    final sharedPaces = cycle != null && sharedPace! > coupledPace!;
    final slowest = coupledPace == null
        ? -1
        : coupledTimes.indexOf(coupledPace);

    final measuredShared = [
      for (var i = 0; i < shared.length; i++)
        if (sharedTimes[i] != null) shared[i],
    ];
    final machineCount = measuredShared.fold<int>(0, (a, m) => a + m.count);
    return StationResources._(
      resources: [
        for (var i = 0; i < shared.length; i++)
          _resource(
            name: shared[i].name,
            coupled: false,
            factor: shared[i].count,
            work: sharedTimes[i] == null ? null : shared[i].workMicros,
            perPart: sharedTimes[i],
            // The sharing members share the parts, so they share the
            // utilization.
            utilization: cycle == null ? null : sharedPace! / cycle,
            isBottleneck: sharedPaces,
          ),
        for (var i = 0; i < coupled.length; i++)
          _resource(
            name: coupled[i].name,
            coupled: true,
            factor: coupled[i].count,
            work: coupledTimes[i] == null ? null : coupled[i].workMicros,
            perPart: coupledTimes[i],
            utilization: cycle == null || coupledTimes[i] == null
                ? null
                : coupledTimes[i]! / cycle,
            isBottleneck: cycle != null && !sharedPaces && i == slowest,
          ),
      ],
      cycleTime: cycle,
      coupledPace: coupledPace,
      sharedPace: sharedPace,
      sharedTime: machineCount == 0
          ? null
          : measuredShared.fold<double>(
                  0,
                  (a, m) => a + m.workMicros! * m.count,
                ) /
                machineCount,
      singleSharedTime: measuredShared.length == 1 && shared.length == 1
          ? measuredShared.single.workMicros
          : null,
    );
  }

  static StationResource _resource({
    required String name,
    required bool coupled,
    required int factor,
    required double? work,
    required double? perPart,
    required double? utilization,
    required bool isBottleneck,
  }) {
    final known = work != null && utilization != null && utilization > 0;
    return StationResource(
      name: name,
      coupled: coupled,
      factor: factor,
      workMicros: work,
      perPart: perPart,
      utilization: known ? utilization : null,
      idlePerCycle: known ? work / utilization - work : null,
      isBottleneck: isBottleneck && work != null,
    );
  }

  /// Sharing members first, then the coupled ones, each in the given order.
  final List<StationResource> resources;

  /// Time per part of the station (µs); null unless at least one sharing
  /// and one coupled member are measured.
  final double? cycleTime;

  /// Time per part of the slowest coupled member (µs).
  final double? coupledPace;

  /// Time per part of all sharing members together (µs).
  final double? sharedPace;

  /// Time one part occupies its sharing machine (µs; mean over the
  /// machines).
  final double? sharedTime;

  /// Time one part occupies a machine when the station has one sharing
  /// member (µs); null for unequal machines. Basis of [options].
  final double? singleSharedTime;

  bool get measured => cycleTime != null;

  /// The sharing members pace the station (otherwise the slowest coupled
  /// member does).
  bool get sharedAreBottleneck =>
      measured && resources.any((r) => !r.coupled && r.isBottleneck);

  /// The coupled member with the longest time per part; it paces the
  /// station once there are enough machines. Null without a measured one.
  StationResource? get slowestCoupled {
    StationResource? slowest;
    for (final r in resources) {
      if (!r.coupled || r.perPart == null) continue;
      if (slowest == null || r.perPart! > slowest.perPart!) slowest = r;
    }
    return slowest;
  }

  /// The members that pace the station.
  List<StationResource> get bottleneck => [
    for (final r in resources)
      if (r.isBottleneck) r,
  ];

  /// Smallest number of sharing machines from which the slowest coupled
  /// member paces the station – another machine brings nothing. Null for
  /// unequal machines.
  int? get bestSharedCount {
    final machine = singleSharedTime;
    if (!measured || machine == null) return null;
    return (machine / coupledPace!).ceil();
  }

  /// Cycle time of the station with 1 to [maxMachines] sharing machines;
  /// empty for unequal machines or a station that is not measured.
  List<StationOption> options({int maxMachines = 6}) {
    final machine = singleSharedTime;
    if (!measured || machine == null) return const [];
    return [
      for (var n = 1; n <= maxMachines; n++)
        StationOption(
          machines: n,
          cycleTime: machine / n > coupledPace! ? machine / n : coupledPace!,
          sharedAreBottleneck: machine / n > coupledPace!,
        ),
    ];
  }
}
