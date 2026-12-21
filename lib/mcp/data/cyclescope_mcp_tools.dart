import 'dart:convert';

import '../../group/data/group_repository.dart';
import '../../group/domain/group_member.dart';
import '../../group/domain/stations.dart';
import '../../group/domain/study_group.dart';
import '../../recording/data/run_state_repository.dart';
import '../../study/data/study_repository.dart';
import '../../study/domain/step_text_sync.dart';
import '../../study/domain/study.dart';
import '../domain/mcp_batch.dart';
import '../domain/mcp_guides.dart';
import '../domain/mcp_server_core.dart';
import 'cyclescope_guides.dart';

/// What the server tells a client in `initialize`: the order of work and
/// the ground rules. The domain knowledge (modes, steps, stations, buffers)
/// is in the guides `guide_read` serves, written for this app version.
const String cycleScopeMcpInstructions = '''
These tools drive CycleScope, a time and motion study app (REFA/MTM) on the user's phone: they set up studies, their work steps and production lines. Every change shows in the app at once. Times are only measured in the app, live or from a video; these tools never record or edit times.

Before a task's first step, read its guide with guide_read: how to set up a study (studies) or model a line (lines), written for this app version. guide_read with no topic lists the guides and their sections. Sections kept for later name the moment to read them; read them then.

Read session_state before acting and after: it counts the studies and lines, names the studies recording right now (leave those alone) and says which guides you have read. Ids come from list_studies, list_groups and get_group. Durations are seconds in every argument and answer.

A refused call answers {"error": {"code", "message"}}; the message says what to correct. invalid_input: fix the arguments and call again. not_found: read the lists again. invalid_state: the call does not fit the data as it stands. needs_confirmation: it would delete recorded times; ask the user and only then call again with the confirming argument. unavailable: only the app can do it (video studies). internal: a fault of the app; do not retry in a loop.

cyclescope_batch runs several tools in one call, in order (creating every machine of a line, say), and stops at the first refused call unless continueOnError is true.''';

/// The tools of the CycleScope MCP server. [onDataChanged] runs after
/// every successful change so the app reloads its lists. [guides] are the
/// guides `guide_read` serves and the record of what was read (the app's
/// own, from its assets, by default); the tools named in
/// [cycleScopeGuideGates] remind of their guide section while it is unread.
List<McpTool> buildCycleScopeMcpTools({
  required StudyRepository studies,
  required GroupRepository groups,
  required RunStateRepository runStates,
  required DateTime Function() now,
  required Future<void> Function() onDataChanged,
  McpGuideLibrary? guides,
}) {
  final library = guides ?? cycleScopeGuideLibrary();
  final t = _Tools(studies, groups, runStates, now, onDataChanged, library);
  final tools = [
    McpTool(
      name: 'session_state',
      description:
          'What the app holds now: the number of studies by mode, the '
          'studies in no group, the studies recording right now (leave '
          'those alone), the lines (top-level groups) with their study and '
          'area counts, and which guides there are and which you have read. '
          'Read it before acting and after. Changes nothing.',
      inputSchema: _schema({}),
      run: t.sessionState,
    ),
    buildGuideReadTool(library),
    for (final tool in _dataTools(t))
      switch (cycleScopeGuideGates[tool.name]) {
        (final topic, final section) => withGuideGate(
          tool,
          library,
          topic: topic,
          section: section,
        ),
        null => tool,
      },
  ];
  return [...tools, buildBatchTool('cyclescope_batch', tools)];
}

List<McpTool> _dataTools(_Tools t) {
  return [
    McpTool(
      name: 'list_studies',
      description:
          'Lists studies (id, name, mode, group, number of cycles). '
          'With groupId only the studies directly in that group, in line '
          'order.',
      inputSchema: _schema({'groupId': _int('Only studies of this group.')}),
      run: t.listStudies,
    ),
    McpTool(
      name: 'get_study',
      description:
          'One study with its steps (id, name, waiting), notes, group and '
          'station fields.',
      inputSchema: _schema({'id': _int('Study id.')}, required: ['id']),
      run: t.getStudy,
    ),
    McpTool(
      name: 'create_study',
      description:
          'Creates a study. mode: simple (no steps), timeStudy or stepTimer '
          '(both need steps). With groupId it is appended to the end of that '
          'group. Returns its id.',
      inputSchema: _schema(
        {
          'name': _string('Name, e.g. the machine.'),
          'description': _string('Optional description.'),
          'mode': {
            'type': 'string',
            'enum': ['simple', 'timeStudy', 'stepTimer'],
          },
          'steps': _strings('Work steps in order (timeStudy, stepTimer).'),
          'notes': _string('Optional notes.'),
          'groupId': _int('Optional group to append the study to.'),
        },
        required: ['name', 'mode'],
      ),
      run: t.createStudy,
    ),
    McpTool(
      name: 'update_study',
      description:
          'Changes name, description and/or notes of a study. Fields left '
          'out stay.',
      inputSchema: _schema(
        {
          'id': _int('Study id.'),
          'name': _string('New name.'),
          'description': _string('New description.'),
          'notes': _string('New notes.'),
        },
        required: ['id'],
      ),
      run: t.updateStudy,
    ),
    McpTool(
      name: 'set_steps',
      description:
          'Replaces the step list of a study with steps (in order). A step '
          'with the name of an existing step keeps it and its recorded times; '
          'a similar name renames a step; steps left over are deleted WITH '
          'their times. waiting lists step names that wait for supply (left '
          'out of the station time in the line).',
      inputSchema: _schema(
        {
          'studyId': _int('Study id.'),
          'steps': _strings('All steps in their new order.'),
          'waiting': _strings('Names of steps that are waiting steps.'),
        },
        required: ['studyId', 'steps'],
      ),
      run: t.setSteps,
    ),
    McpTool(
      name: 'change_study_mode',
      description:
          'Turns a study into another mode in place (keeps name, notes and '
          'its place in the line). This DELETES all its times and '
          'revisions; if it has times, deleteTimes must be true. timeStudy '
          'and stepTimer need steps.',
      inputSchema: _schema(
        {
          'id': _int('Study id.'),
          'mode': {
            'type': 'string',
            'enum': ['simple', 'timeStudy', 'stepTimer'],
          },
          'steps': _strings('Steps for the new mode.'),
          'deleteTimes': {
            'type': 'boolean',
            'description': 'Confirms that the recorded times are deleted.',
          },
        },
        required: ['id', 'mode'],
      ),
      run: t.changeMode,
    ),
    McpTool(
      name: 'copy_study',
      description:
          'Copies a study with its steps and times under a new name, '
          'optionally into a group (appended at the end). Returns the id.',
      inputSchema: _schema(
        {
          'id': _int('Study to copy.'),
          'name': _string('Name of the copy.'),
          'groupId': _int('Optional group for the copy.'),
        },
        required: ['id', 'name'],
      ),
      run: t.copyStudy,
    ),
    McpTool(
      name: 'delete_study',
      description:
          'Deletes a study with all its steps and times. Refused for a '
          'study that is recording and for video studies (delete those in '
          'the app).',
      inputSchema: _schema({'id': _int('Study id.')}, required: ['id']),
      run: t.deleteStudy,
    ),
    McpTool(
      name: 'list_groups',
      description:
          'Lists all groups (lines and areas) with id, name, parentId (set '
          'for an area) and study counts.',
      inputSchema: _schema({}),
      run: t.listGroups,
    ),
    McpTool(
      name: 'get_group',
      description:
          'One group with its members in line order: studies (station '
          'number, parallel, coupled, count, buffer, conveyor) and areas '
          '(with the buffer/conveyor before them).',
      inputSchema: _schema({'id': _int('Group id.')}, required: ['id']),
      run: t.getGroup,
    ),
    McpTool(
      name: 'create_group',
      description:
          'Creates a group (a line). With parentId it becomes an area at '
          'the end of that group. Returns its id.',
      inputSchema: _schema(
        {
          'name': _string('Name.'),
          'description': _string('Optional description.'),
          'parentId': _int('Optional parent group.'),
        },
        required: ['name'],
      ),
      run: t.createGroup,
    ),
    McpTool(
      name: 'update_group',
      description: 'Changes name and/or description of a group.',
      inputSchema: _schema(
        {
          'id': _int('Group id.'),
          'name': _string('New name.'),
          'description': _string('New description.'),
        },
        required: ['id'],
      ),
      run: t.updateGroup,
    ),
    McpTool(
      name: 'delete_group',
      description:
          'Deletes a group. Its studies stay without a group and its areas '
          'become top-level groups, unless withStudies is true: then all '
          'areas below and all their studies are deleted too (refused if '
          'one of them is recording or a video study).',
      inputSchema: _schema(
        {
          'id': _int('Group id.'),
          'withStudies': {'type': 'boolean'},
        },
        required: ['id'],
      ),
      run: t.deleteGroup,
    ),
    McpTool(
      name: 'move_study',
      description:
          'Puts a study at the end of a group, or takes it out of its '
          'group with groupId null. It loses its station fields.',
      inputSchema: _schema(
        {
          'studyId': _int('Study id.'),
          'groupId': {
            'type': ['integer', 'null'],
          },
        },
        required: ['studyId', 'groupId'],
      ),
      run: t.moveStudy,
    ),
    McpTool(
      name: 'move_group',
      description:
          'Makes a group an area at the end of parentId, or a top-level '
          'group with parentId null.',
      inputSchema: _schema(
        {
          'groupId': _int('Group id.'),
          'parentId': {
            'type': ['integer', 'null'],
          },
        },
        required: ['groupId', 'parentId'],
      ),
      run: t.moveGroup,
    ),
    McpTool(
      name: 'reorder_group',
      description:
          'Sets the order of all members of a group. members must list '
          'every member exactly once as {kind: "study"|"area", id}.',
      inputSchema: _schema(
        {
          'groupId': _int('Group id.'),
          'members': {
            'type': 'array',
            'items': {
              'type': 'object',
              'properties': {
                'kind': {
                  'type': 'string',
                  'enum': ['study', 'area'],
                },
                'id': {'type': 'integer'},
              },
              'required': ['kind', 'id'],
            },
          },
        },
        required: ['groupId', 'members'],
      ),
      run: t.reorderGroup,
    ),
    McpTool(
      name: 'set_station',
      description:
          'Sets how a group member stands in its station: parallel (works '
          'next to the member before it, same station), coupled (handles '
          'every part of a station with several members, e.g. a loader), '
          'count (1-99 equal machines, or parts per cycle when coupled). '
          'Fields left out stay.',
      inputSchema: _schema(
        {
          'studyId': _int('Study id.'),
          'parallel': {'type': 'boolean'},
          'coupled': {'type': 'boolean'},
          'count': {'type': 'integer', 'minimum': 1, 'maximum': 99},
        },
        required: ['studyId'],
      ),
      run: t.setStation,
    ),
    McpTool(
      name: 'set_buffer',
      description:
          'Puts a buffer before the station of studyId (its first member) '
          'or before the area areaId. capacity 0 removes it. With '
          'minDwellSeconds > 0 every part goes through the buffer and stays '
          'at least that long (e.g. an oven); without, it only stores parts '
          'on a jam.',
      inputSchema: _schema(
        {
          'studyId': _int('First member of the station.'),
          'areaId': _int('Area instead of a station.'),
          'capacity': {'type': 'integer', 'minimum': 0},
          'storeSeconds': {'type': 'number', 'minimum': 0},
          'retrieveSeconds': {'type': 'number', 'minimum': 0},
          'minDwellSeconds': {'type': 'number', 'minimum': 0},
        },
        required: ['capacity'],
      ),
      run: t.setBuffer,
    ),
    McpTool(
      name: 'set_conveyor',
      description:
          'Puts a conveyor before the station of studyId (its first member) '
          'or before the area areaId: capacity = parts that fit on it, '
          'transportSeconds = time a part needs. capacity 0 removes it.',
      inputSchema: _schema(
        {
          'studyId': _int('First member of the station.'),
          'areaId': _int('Area instead of a station.'),
          'capacity': {'type': 'integer', 'minimum': 0},
          'transportSeconds': {'type': 'number', 'minimum': 0},
        },
        required: ['capacity'],
      ),
      run: t.setConveyor,
    ),
  ];
}

Map<String, dynamic> _schema(
  Map<String, dynamic> properties, {
  List<String> required = const [],
}) => {
  'type': 'object',
  'properties': properties,
  if (required.isNotEmpty) 'required': required,
};

Map<String, dynamic> _int(String description) => {
  'type': 'integer',
  'description': description,
};

Map<String, dynamic> _string(String description) => {
  'type': 'string',
  'description': description,
};

Map<String, dynamic> _strings(String description) => {
  'type': 'array',
  'items': {'type': 'string'},
  'description': description,
};

class _Tools {
  _Tools(
    this.studies,
    this.groups,
    this.runStates,
    this.now,
    this.changed,
    this.guides,
  );

  final StudyRepository studies;
  final GroupRepository groups;
  final RunStateRepository runStates;
  final DateTime Function() now;
  final Future<void> Function() changed;
  final McpGuideLibrary guides;

  static const _creatable = {
    'simple': StudyMode.simple,
    'timeStudy': StudyMode.timeStudy,
    'stepTimer': StudyMode.stepTimer,
  };

  // ---- reading ----

  Future<String> sessionState(Map<String, dynamic> a) async {
    final all = await studies.listStudies();
    final byMode = <String, int>{};
    for (final s in all) {
      byMode.update(s.study.mode.name, (n) => n + 1, ifAbsent: () => 1);
    }
    final lines = [
      for (final g in await groups.listGroups())
        if (g.group.parentId == null) g,
    ];
    return _json({
      'studies': {
        'count': all.length,
        'byMode': byMode,
        'ungrouped': all.where((s) => s.study.groupId == null).length,
        'recording': [
          for (final s in all)
            if (s.isRecording) {'id': s.study.id, 'name': s.study.name},
        ],
      },
      'lines': [
        for (final g in lines)
          {
            'id': g.group.id,
            'name': g.group.name,
            'studyCount': g.studyCount,
            'areaCount': g.areaCount,
            'totalStudyCount': g.totalStudyCount,
          },
      ],
      'guides': {
        'available': [for (final g in guides.guides) g.id],
        'read': guides.readTopics.toList()..sort(),
      },
      // Until a guide was read: an agent that skipped the instructions
      // learns of the guides from its first readout.
      if (!guides.anyRead && guides.guides.isNotEmpty)
        'guide':
            'Before a task\'s first step, read its guide: guide_read with no '
            'topic lists them, with how to go about each task in this app.',
      'units': 'Durations are seconds in every argument and answer.',
    });
  }

  Future<String> listStudies(Map<String, dynamic> a) async {
    final list = await studies.listStudies(groupId: _optInt(a, 'groupId'));
    return _json([
      for (final s in list)
        {
          'id': s.study.id,
          'name': s.study.name,
          'mode': s.study.mode.name,
          'description': s.study.description,
          'groupId': s.study.groupId,
          'groupName': s.groupName,
          'cycleCount': s.cycleCount,
          'recording': s.isRecording,
        },
    ]);
  }

  Future<String> getStudy(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'id'));
    final steps = await studies.getSteps(study.id);
    return _json({
      'id': study.id,
      'name': study.name,
      'description': study.description,
      'mode': study.mode.name,
      'notes': study.notes,
      'createdAt': study.createdAt.toIso8601String(),
      'lastActiveAt': study.lastActiveAt.toIso8601String(),
      'revision': study.revision,
      'cycleCount': await studies.countCycles(study),
      'recording': await runStates.hasRun(study.id),
      'steps': [
        for (final s in steps)
          {'id': s.id, 'name': s.name, 'waiting': s.waiting},
      ],
      'groupId': study.groupId,
      if (study.groupId != null) ..._stationFields(study),
    });
  }

  Future<String> listGroups(Map<String, dynamic> a) async {
    final list = await groups.listGroups();
    return _json([
      for (final g in list)
        {
          'id': g.group.id,
          'name': g.group.name,
          'description': g.group.description,
          'parentId': g.group.parentId,
          'studyCount': g.studyCount,
          'areaCount': g.areaCount,
          'totalStudyCount': g.totalStudyCount,
        },
    ]);
  }

  Future<String> getGroup(Map<String, dynamic> a) async {
    final group = await _group(_reqInt(a, 'id'));
    final members = await groups.listMembers(group.id);
    final flags = stationFlags(
      [for (final m in members) m is StudyMember && m.study.parallel],
      [for (final m in members) m is AreaMember],
    );
    var station = 0;
    final out = <Map<String, dynamic>>[];
    for (var i = 0; i < members.length; i++) {
      switch (members[i]) {
        case StudyMember(:final study):
          if (!flags[i]) station++;
          out.add({
            'kind': 'study',
            'id': study.id,
            'name': study.name,
            'mode': study.mode.name,
            'station': station,
            ..._stationFields(study),
          });
        case AreaMember(group: final area):
          out.add({
            'kind': 'area',
            'id': area.id,
            'name': area.name,
            if (area.hasBuffer)
              'buffer': _buffer(
                area.bufferCapacity,
                area.bufferStoreMicros,
                area.bufferRetrieveMicros,
                area.bufferMinDwellMicros,
              ),
            if (area.hasConveyor)
              'conveyor': _conveyor(
                area.conveyorCapacity,
                area.conveyorTransportMicros,
              ),
          });
      }
    }
    return _json({
      'id': group.id,
      'name': group.name,
      'description': group.description,
      'parentId': group.parentId,
      'members': out,
    });
  }

  // ---- studies ----

  Future<String> createStudy(Map<String, dynamic> a) async {
    final name = _name(a);
    final mode = _mode(a);
    final steps = _steps(a, mode);
    final groupId = _optInt(a, 'groupId');
    if (groupId != null) await _group(groupId);
    final id = await studies.createStudy(
      name: name,
      description: _optString(a, 'description') ?? '',
      mode: mode,
      steps: steps,
      now: now(),
    );
    final notes = _optString(a, 'notes');
    if (notes != null) await studies.setNotes(id, notes);
    if (groupId != null) await groups.moveToGroup(id, groupId);
    await changed();
    return _json({'id': id});
  }

  Future<String> updateStudy(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'id'));
    final name = a.containsKey('name') ? _name(a) : study.name;
    await studies.updateStudy(
      study.id,
      name: name,
      description: _optString(a, 'description') ?? study.description,
    );
    final notes = _optString(a, 'notes');
    if (notes != null) await studies.setNotes(study.id, notes);
    await changed();
    return _json({'ok': true});
  }

  Future<String> setSteps(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'studyId'));
    if (!study.mode.usesSteps) {
      throw const McpToolException(
        'A simple study has no steps; change its mode first.',
        code: McpErrorCode.invalidState,
      );
    }
    final steps = _stringList(a, 'steps');
    if (steps.isEmpty) {
      throw const McpToolException(
        'steps must not be empty',
        code: McpErrorCode.invalidInput,
      );
    }
    if (steps.toSet().length != steps.length) {
      throw const McpToolException(
        'Step names must be unique.',
        code: McpErrorCode.invalidInput,
      );
    }
    final waiting = _stringList(a, 'waiting').toSet();
    final unknown = waiting.difference(steps.toSet());
    if (unknown.isNotEmpty) {
      throw McpToolException(
        'waiting names steps that are not in steps: ${unknown.join(', ')}',
        code: McpErrorCode.invalidInput,
      );
    }
    final existing = await studies.getSteps(study.id);
    await studies.applyStepPlan(
      study.id,
      planStepText(existing, steps.join('\n')),
    );
    for (final s in await studies.getSteps(study.id)) {
      await studies.setStepWaiting(s.id, waiting.contains(s.name));
    }
    await changed();
    return _json({'ok': true});
  }

  Future<String> changeMode(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'id'));
    if (study.mode == StudyMode.video) {
      throw const McpToolException(
        'Video studies can only be changed in the app.',
        code: McpErrorCode.unavailable,
      );
    }
    final mode = _mode(a);
    final steps = _steps(a, mode);
    if (await runStates.hasRun(study.id)) {
      throw const McpToolException(
        'The study is recording right now.',
        code: McpErrorCode.invalidState,
      );
    }
    final times = await studies.countCycles(study);
    if (times > 0 && a['deleteTimes'] != true) {
      throw McpToolException(
        'The study has $times recorded cycles that would be deleted. '
        'Ask the user, then call again with deleteTimes: true.',
        code: McpErrorCode.needsConfirmation,
      );
    }
    await studies.changeMode(study.id, mode, steps: steps);
    await changed();
    return _json({'ok': true});
  }

  Future<String> copyStudy(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'id'));
    final groupId = _optInt(a, 'groupId');
    if (groupId != null) await _group(groupId);
    final id = await studies.copyStudy(
      study.id,
      name: _name(a),
      groupId: groupId,
      now: now(),
    );
    await changed();
    return _json({'id': id});
  }

  Future<String> deleteStudy(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'id'));
    await _checkDeletable([study]);
    await studies.deleteStudy(study.id);
    await changed();
    return _json({'ok': true});
  }

  // ---- groups ----

  Future<String> createGroup(Map<String, dynamic> a) async {
    final name = _name(a);
    final parentId = _optInt(a, 'parentId');
    if (parentId != null) await _group(parentId);
    final id = await groups.createGroup(
      name: name,
      description: _optString(a, 'description') ?? '',
      now: now(),
    );
    if (parentId != null) await groups.setParent(id, parentId);
    await changed();
    return _json({'id': id});
  }

  Future<String> updateGroup(Map<String, dynamic> a) async {
    final group = await _group(_reqInt(a, 'id'));
    await groups.updateGroup(
      group.id,
      name: a.containsKey('name') ? _name(a) : group.name,
      description: _optString(a, 'description') ?? group.description,
    );
    await changed();
    return _json({'ok': true});
  }

  Future<String> deleteGroup(Map<String, dynamic> a) async {
    final group = await _group(_reqInt(a, 'id'));
    final withStudies = a['withStudies'] == true;
    if (withStudies) {
      await _checkDeletable(await groups.subtreeStudies(group.id));
    }
    await groups.deleteGroup(group.id, withStudies: withStudies);
    await changed();
    return _json({'ok': true});
  }

  Future<String> moveStudy(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'studyId'));
    if (!a.containsKey('groupId')) {
      throw const McpToolException(
        'groupId is required (null = no group)',
        code: McpErrorCode.invalidInput,
      );
    }
    final groupId = _optInt(a, 'groupId');
    if (groupId != null) await _group(groupId);
    await groups.moveToGroup(study.id, groupId);
    await changed();
    return _json({'ok': true});
  }

  Future<String> moveGroup(Map<String, dynamic> a) async {
    final group = await _group(_reqInt(a, 'groupId'));
    if (!a.containsKey('parentId')) {
      throw const McpToolException(
        'parentId is required (null = top level)',
        code: McpErrorCode.invalidInput,
      );
    }
    final parentId = _optInt(a, 'parentId');
    if (parentId != null) await _group(parentId);
    try {
      await groups.setParent(group.id, parentId);
    } on GroupCycleException {
      throw const McpToolException(
        'A group cannot go inside itself or one of its areas.',
        code: McpErrorCode.invalidInput,
      );
    }
    await changed();
    return _json({'ok': true});
  }

  Future<String> reorderGroup(Map<String, dynamic> a) async {
    final group = await _group(_reqInt(a, 'groupId'));
    final raw = a['members'];
    if (raw is! List) {
      throw const McpToolException(
        'members must be a list',
        code: McpErrorCode.invalidInput,
      );
    }
    final order = <MemberKey>[];
    for (final m in raw) {
      if (m is! Map || m['id'] is! int) {
        throw const McpToolException(
          'Each member needs kind and id.',
          code: McpErrorCode.invalidInput,
        );
      }
      order.add(switch (m['kind']) {
        'study' => MemberKey.study(m['id'] as int),
        'area' => MemberKey.area(m['id'] as int),
        _ => throw const McpToolException(
          'kind must be "study" or "area"',
          code: McpErrorCode.invalidInput,
        ),
      });
    }
    final current = {for (final m in await groups.listMembers(group.id)) m.key};
    if (order.length != current.length || !current.containsAll(order)) {
      throw McpToolException(
        'members must list every member of the group exactly once: '
        '${current.join(', ')}',
        code: McpErrorCode.invalidInput,
      );
    }
    await groups.reorderMembers(group.id, order);
    await changed();
    return _json({'ok': true});
  }

  Future<String> setStation(Map<String, dynamic> a) async {
    final study = await _study(_reqInt(a, 'studyId'));
    final count = _optInt(a, 'count');
    if (count != null && (count < 1 || count > Study.maxCount)) {
      throw McpToolException(
        'count must be 1..${Study.maxCount}',
        code: McpErrorCode.invalidInput,
      );
    }
    if (study.groupId == null &&
        (a['parallel'] != null || a['coupled'] != null)) {
      throw const McpToolException(
        'The study is in no group.',
        code: McpErrorCode.invalidState,
      );
    }
    if (a['parallel'] is bool) {
      await groups.setParallel(study.id, a['parallel'] as bool);
    }
    if (a['coupled'] is bool) {
      await groups.setCoupled(study.id, a['coupled'] as bool);
    }
    if (count != null) await groups.setCount(study.id, count);
    await changed();
    final after = await _study(study.id);
    return _json(_stationFields(after));
  }

  Future<String> setBuffer(Map<String, dynamic> a) async {
    final capacity = _capacity(a);
    final store = _micros(a, 'storeSeconds');
    final retrieve = _micros(a, 'retrieveSeconds');
    final minDwell = _micros(a, 'minDwellSeconds');
    final target = await _linkTarget(a);
    if (target.isArea) {
      capacity == 0
          ? await groups.removeAreaBuffer(target.id)
          : await groups.setAreaBuffer(
              target.id,
              capacity: capacity,
              storeMicros: store,
              retrieveMicros: retrieve,
              minDwellMicros: minDwell,
            );
    } else {
      capacity == 0
          ? await groups.removeBuffer(target.id)
          : await groups.setBuffer(
              target.id,
              capacity: capacity,
              storeMicros: store,
              retrieveMicros: retrieve,
              minDwellMicros: minDwell,
            );
    }
    await changed();
    return _json({'ok': true});
  }

  Future<String> setConveyor(Map<String, dynamic> a) async {
    final capacity = _capacity(a);
    final transport = _micros(a, 'transportSeconds');
    final target = await _linkTarget(a);
    if (target.isArea) {
      capacity == 0
          ? await groups.removeAreaConveyor(target.id)
          : await groups.setAreaConveyor(
              target.id,
              capacity: capacity,
              transportMicros: transport,
            );
    } else {
      capacity == 0
          ? await groups.removeConveyor(target.id)
          : await groups.setConveyor(
              target.id,
              capacity: capacity,
              transportMicros: transport,
            );
    }
    await changed();
    return _json({'ok': true});
  }

  // ---- helpers ----

  /// The station a buffer or conveyor goes before: the first member of a
  /// study's station, or an area inside a group.
  Future<MemberKey> _linkTarget(Map<String, dynamic> a) async {
    final studyId = _optInt(a, 'studyId');
    final areaId = _optInt(a, 'areaId');
    if ((studyId == null) == (areaId == null)) {
      throw const McpToolException(
        'Give either studyId or areaId.',
        code: McpErrorCode.invalidInput,
      );
    }
    if (areaId != null) {
      final area = await _group(areaId);
      if (area.parentId == null) {
        throw const McpToolException(
          'The group is no area of another group.',
          code: McpErrorCode.invalidInput,
        );
      }
      return MemberKey.area(area.id);
    }
    final study = await _study(studyId!);
    final groupId = study.groupId;
    if (groupId == null) {
      throw const McpToolException(
        'The study is in no group.',
        code: McpErrorCode.invalidState,
      );
    }
    final members = await groups.listMembers(groupId);
    final flags = stationFlags(
      [for (final m in members) m is StudyMember && m.study.parallel],
      [for (final m in members) m is AreaMember],
    );
    final i = members.indexWhere((m) => m.key == MemberKey.study(study.id));
    if (flags[i]) {
      throw const McpToolException(
        'The study works in parallel with the member before it; use the '
        'first member of its station.',
        code: McpErrorCode.invalidInput,
      );
    }
    return MemberKey.study(study.id);
  }

  Future<void> _checkDeletable(List<Study> list) async {
    for (final s in list) {
      if (s.mode == StudyMode.video) {
        throw McpToolException(
          '"${s.name}" is a video study; delete it in the app.',
          code: McpErrorCode.unavailable,
        );
      }
      if (await runStates.hasRun(s.id)) {
        throw McpToolException(
          '"${s.name}" is recording right now.',
          code: McpErrorCode.invalidState,
        );
      }
    }
  }

  Future<Study> _study(int id) async {
    final s = await studies.getStudy(id);
    if (s == null) {
      throw McpToolException(
        'No study with id $id',
        code: McpErrorCode.notFound,
      );
    }
    return s;
  }

  Future<StudyGroup> _group(int id) async {
    final g = await groups.getGroup(id);
    if (g == null) {
      throw McpToolException(
        'No group with id $id',
        code: McpErrorCode.notFound,
      );
    }
    return g;
  }

  static StudyMode _mode(Map<String, dynamic> a) {
    final value = a['mode'];
    if (value == 'video') {
      throw const McpToolException(
        'Video studies need a video file; create them in the app.',
        code: McpErrorCode.unavailable,
      );
    }
    final mode = _creatable[value];
    if (mode == null) {
      throw const McpToolException(
        'mode must be one of simple, timeStudy, stepTimer',
        code: McpErrorCode.invalidInput,
      );
    }
    return mode;
  }

  static List<String> _steps(Map<String, dynamic> a, StudyMode mode) {
    final steps = _stringList(a, 'steps');
    if (mode.usesSteps && steps.isEmpty) {
      throw McpToolException(
        'A ${mode.name} study needs steps.',
        code: McpErrorCode.invalidInput,
      );
    }
    if (steps.toSet().length != steps.length) {
      throw const McpToolException(
        'Step names must be unique.',
        code: McpErrorCode.invalidInput,
      );
    }
    return mode.usesSteps ? steps : const [];
  }

  static String _name(Map<String, dynamic> a) {
    final name = a['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const McpToolException(
        'name must be a non-empty text',
        code: McpErrorCode.invalidInput,
      );
    }
    return name.trim();
  }

  static int _capacity(Map<String, dynamic> a) {
    final c = a['capacity'];
    if (c is! int || c < 0) {
      throw const McpToolException(
        'capacity must be an integer >= 0',
        code: McpErrorCode.invalidInput,
      );
    }
    return c;
  }

  static int _micros(Map<String, dynamic> a, String key) {
    final v = a[key] ?? 0;
    if (v is! num || v < 0) {
      throw McpToolException(
        '$key must be a number >= 0',
        code: McpErrorCode.invalidInput,
      );
    }
    return (v * 1000000).round();
  }

  static int _reqInt(Map<String, dynamic> a, String key) {
    final v = a[key];
    if (v is! int) {
      throw McpToolException(
        '$key must be an integer',
        code: McpErrorCode.invalidInput,
      );
    }
    return v;
  }

  static int? _optInt(Map<String, dynamic> a, String key) {
    final v = a[key];
    if (v == null) return null;
    if (v is! int) {
      throw McpToolException(
        '$key must be an integer',
        code: McpErrorCode.invalidInput,
      );
    }
    return v;
  }

  static String? _optString(Map<String, dynamic> a, String key) {
    final v = a[key];
    if (v == null) return null;
    if (v is! String) {
      throw McpToolException(
        '$key must be a text',
        code: McpErrorCode.invalidInput,
      );
    }
    return v;
  }

  static List<String> _stringList(Map<String, dynamic> a, String key) {
    final v = a[key];
    if (v == null) return const [];
    if (v is! List || v.any((e) => e is! String)) {
      throw McpToolException(
        '$key must be a list of texts',
        code: McpErrorCode.invalidInput,
      );
    }
    return [
      for (final e in v.cast<String>())
        if (e.trim().isNotEmpty) e.trim(),
    ];
  }

  static Map<String, dynamic> _stationFields(Study s) => {
    'parallel': s.parallel,
    'coupled': s.coupled,
    'count': s.count,
    if (s.hasBuffer)
      'buffer': _buffer(
        s.bufferCapacity,
        s.bufferStoreMicros,
        s.bufferRetrieveMicros,
        s.bufferMinDwellMicros,
      ),
    if (s.hasConveyor)
      'conveyor': _conveyor(s.conveyorCapacity, s.conveyorTransportMicros),
  };

  static Map<String, dynamic> _buffer(
    int capacity,
    int store,
    int retrieve,
    int minDwell,
  ) => {
    'capacity': capacity,
    'storeSeconds': store / 1000000,
    'retrieveSeconds': retrieve / 1000000,
    if (minDwell > 0) 'minDwellSeconds': minDwell / 1000000,
  };

  static Map<String, dynamic> _conveyor(int capacity, int transport) => {
    'capacity': capacity,
    'transportSeconds': transport / 1000000,
  };

  static String _json(Object value) =>
      const JsonEncoder.withIndent(' ').convert(value);
}
