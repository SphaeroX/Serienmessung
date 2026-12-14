/// The four recording modes of a study.
enum StudyMode {
  simple,
  timeStudy,
  stepTimer,
  video;

  /// Whether the mode needs step definitions.
  bool get usesSteps => this != StudyMode.simple;

  /// Whether steps are entered when the study is created. Video studies
  /// define their steps while marking the video instead.
  bool get definesStepsUpfront =>
      this == StudyMode.timeStudy || this == StudyMode.stepTimer;

  static StudyMode parse(String value) =>
      StudyMode.values.firstWhere((m) => m.name == value);
}

/// A time study.
class Study {
  const Study({
    required this.id,
    required this.name,
    required this.description,
    required this.mode,
    required this.createdAt,
    required this.lastActiveAt,
    this.cycleTimeMethod,
    this.videoPath,
    this.stepsOpen = false,
    this.notes = '',
    this.groupId,
    this.groupPosition = 0,
    this.revision = 1,
    this.parallel = false,
    this.coupled = false,
    this.count = 1,
    this.bufferCapacity = 0,
    this.bufferStoreMicros = 0,
    this.bufferRetrieveMicros = 0,
    this.bufferMinDwellMicros = 0,
    this.conveyorCapacity = 0,
    this.conveyorTransportMicros = 0,
  });

  final int id;
  final String name;
  final String description;
  final StudyMode mode;
  final DateTime createdAt;
  final DateTime lastActiveAt;

  /// Name of the selected cycle time method (see analysis), null = default.
  final String? cycleTimeMethod;

  /// Local path of the imported video (video studies only).
  final String? videoPath;

  /// Video study still defining its steps: every marker of the first cycle
  /// creates a new step until the cycle is closed.
  final bool stepsOpen;

  /// Free notes on the study (analysis tab), printed in the reports.
  final String notes;

  /// Group the study belongs to (optional, at most one).
  final int? groupId;

  /// 0-based place of the study within its group.
  final int groupPosition;

  /// Number of the current revision (measurement round); earlier rounds are
  /// archived as revisions.
  final int revision;

  /// Works in parallel with the group member before it (same station of
  /// the line, e.g. one of several identical machines).
  final bool parallel;

  /// Handles every part of its station instead of sharing the parts with
  /// the other members (a loader, a handling robot, or a machine making one
  /// part of a unit that is joined afterwards). Only kept for a member of a
  /// station with several members.
  final bool coupled;

  /// Equal machines this member stands for, or – for a [coupled] member –
  /// parts it handles per own cycle (at least 1). Either way its time per
  /// part is its cycle time divided by [count]. At most [maxCount].
  final int count;

  /// Largest [count]: every counted machine becomes a machine of the line,
  /// so a typo must not make thousands of them.
  static const maxCount = 99;

  /// Places of the buffer before this station of the group (0 = none). The
  /// buffer stores parts only when this station is busy (jam), its own time
  /// per part is [bufferStoreMicros] / [bufferRetrieveMicros].
  final int bufferCapacity;
  final int bufferStoreMicros;
  final int bufferRetrieveMicros;

  /// Optional minimum time a part stays in the buffer (0 = none). With one,
  /// every part goes through the buffer (e.g. an oven), not only on a jam.
  final int bufferMinDwellMicros;

  bool get hasBuffer => bufferCapacity > 0;

  bool get hasBufferMinDwell => hasBuffer && bufferMinDwellMicros > 0;

  /// Conveyor before this station of the group: parts that can jam on it
  /// (0 = none) and the time a part needs from the station before.
  final int conveyorCapacity;
  final int conveyorTransportMicros;

  bool get hasConveyor => conveyorCapacity > 0;

  /// This study with other line fields (how it stands in its group's
  /// line), e.g. the effective values of a flattened plant.
  Study copyWith({
    bool? parallel,
    bool? coupled,
    int? count,
    int? bufferCapacity,
    int? bufferStoreMicros,
    int? bufferRetrieveMicros,
    int? bufferMinDwellMicros,
    int? conveyorCapacity,
    int? conveyorTransportMicros,
  }) => Study(
    id: id,
    name: name,
    description: description,
    mode: mode,
    createdAt: createdAt,
    lastActiveAt: lastActiveAt,
    cycleTimeMethod: cycleTimeMethod,
    videoPath: videoPath,
    stepsOpen: stepsOpen,
    notes: notes,
    groupId: groupId,
    groupPosition: groupPosition,
    revision: revision,
    parallel: parallel ?? this.parallel,
    coupled: coupled ?? this.coupled,
    count: count ?? this.count,
    bufferCapacity: bufferCapacity ?? this.bufferCapacity,
    bufferStoreMicros: bufferStoreMicros ?? this.bufferStoreMicros,
    bufferRetrieveMicros: bufferRetrieveMicros ?? this.bufferRetrieveMicros,
    bufferMinDwellMicros: bufferMinDwellMicros ?? this.bufferMinDwellMicros,
    conveyorCapacity: conveyorCapacity ?? this.conveyorCapacity,
    conveyorTransportMicros:
        conveyorTransportMicros ?? this.conveyorTransportMicros,
  );
}

/// One defined work step of a study.
class StepDefinition {
  const StepDefinition({
    required this.id,
    required this.studyId,
    required this.position,
    required this.name,
    this.waiting = false,
  });

  final int id;
  final int studyId;
  final int position;
  final String name;

  /// Waiting for supply (a machine, material): the step counts for the
  /// study itself, but is left out of the time its station uses in the
  /// line.
  final bool waiting;
}

/// Study plus figures shown on the study list card.
class StudySummary {
  const StudySummary({
    required this.study,
    required this.cycleCount,
    this.isRecording = false,
    this.groupName,
  });

  final Study study;

  /// Name of the study's group, null if it has none. For an area the path
  /// from the top level ("Plant › Press").
  final String? groupName;

  /// Number of cycles (laps / measurements for modes without cycles).
  final int cycleCount;

  /// A recording of this study is in progress (saved run state).
  final bool isRecording;
}
