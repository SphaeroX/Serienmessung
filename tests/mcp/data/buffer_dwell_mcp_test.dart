import 'dart:convert';

import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/group/data/group_repository.dart';
import 'package:cyclescope/mcp/data/cyclescope_mcp_tools.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';
import 'package:cyclescope/recording/data/run_state_repository.dart';
import 'package:cyclescope/study/data/study_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late StudyRepository studies;
  late GroupRepository groups;
  late Map<String, McpTool> tools;
  late int changes;

  setUp(() async {
    db = await openTestDatabase();
    studies = StudyRepository(db);
    groups = GroupRepository(db);
    changes = 0;
    tools = {
      for (final t in buildCycleScopeMcpTools(
        studies: studies,
        groups: groups,
        runStates: RunStateRepository(db),
        now: () => DateTime(2026, 12, 10, 8),
        onDataChanged: () async => changes++,
      ))
        t.name: t,
    };
  });

  tearDown(() => db.db.close());

  Future<dynamic> call(String name, [Map<String, dynamic> args = const {}]) =>
      tools[name]!.run(args).then(json.decode);

  test('set_buffer takes an optional minimum dwell time', () async {
    final groupId = (await call('create_group', {'name': 'Line'}))['id'];
    final ids = <int>[];
    for (final name in ['Paint', 'Oven']) {
      final s = await call('create_study', {
        'name': name,
        'mode': 'simple',
        'groupId': groupId,
      });
      ids.add(s['id'] as int);
    }
    await call('set_buffer', {
      'studyId': ids[1],
      'capacity': 30,
      'storeSeconds': 2,
      'retrieveSeconds': 3,
      'minDwellSeconds': 600,
    });
    expect((await studies.getStudy(ids[1]))!.bufferMinDwellMicros, 600000000);
    final members = (await call('get_group', {'id': groupId}))['members'];
    expect(members[1]['buffer'], {
      'capacity': 30,
      'storeSeconds': 2.0,
      'retrieveSeconds': 3.0,
      'minDwellSeconds': 600.0,
    });
    final schema = tools['set_buffer']!.inputSchema['properties'] as Map;
    expect(schema.containsKey('minDwellSeconds'), isTrue);
  });
}
