import 'dart:convert';

import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/group/data/group_repository.dart';
import 'package:cyclescope/mcp/data/cyclescope_mcp_tools.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';
import 'package:cyclescope/recording/data/run_state_repository.dart';
import 'package:cyclescope/study/data/study_repository.dart';
import 'package:cyclescope/study/domain/study.dart';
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

  Future<String> failure(String name, Map<String, dynamic> args) async {
    try {
      await tools[name]!.run(args);
    } on McpToolException catch (e) {
      return e.message;
    }
    fail('$name did not fail');
  }

  test('every tool has a description and an object schema', () {
    for (final t in tools.values) {
      expect(t.description, isNotEmpty, reason: t.name);
      expect(t.inputSchema['type'], 'object', reason: t.name);
    }
    expect(
      tools.keys,
      containsAll([
        'list_studies',
        'get_study',
        'create_study',
        'update_study',
        'set_steps',
        'change_study_mode',
        'copy_study',
        'delete_study',
        'list_groups',
        'get_group',
        'create_group',
        'update_group',
        'delete_group',
        'move_study',
        'move_group',
        'reorder_group',
        'set_station',
        'set_buffer',
        'set_conveyor',
      ]),
    );
  });

  group('studies', () {
    test('create_study makes a time study with steps', () async {
      final r = await call('create_study', {
        'name': 'Press',
        'description': 'Line 1',
        'mode': 'timeStudy',
        'steps': ['Insert', 'Press', 'Remove'],
      });
      final study = await studies.getStudy(r['id'] as int);
      expect(study!.name, 'Press');
      expect(study.description, 'Line 1');
      expect(study.mode, StudyMode.timeStudy);
      final steps = await studies.getSteps(study.id);
      expect(steps.map((s) => s.name), ['Insert', 'Press', 'Remove']);
      expect(changes, 1);
    });

    test('create_study makes a simple study without steps', () async {
      final r = await call('create_study', {'name': 'Laps', 'mode': 'simple'});
      final study = await studies.getStudy(r['id'] as int);
      expect(study!.mode, StudyMode.simple);
      expect(await studies.getSteps(study.id), isEmpty);
    });

    test('create_study puts the study into a group', () async {
      final g = await call('create_group', {'name': 'Line'});
      final r = await call('create_study', {
        'name': 'Saw',
        'mode': 'simple',
        'groupId': g['id'],
      });
      final study = await studies.getStudy(r['id'] as int);
      expect(study!.groupId, g['id']);
    });

    test('create_study refuses video, missing steps and bad modes', () async {
      expect(
        await failure('create_study', {'name': 'V', 'mode': 'video'}),
        contains('video'),
      );
      expect(
        await failure('create_study', {'name': 'T', 'mode': 'timeStudy'}),
        contains('steps'),
      );
      expect(
        await failure('create_study', {'name': 'X', 'mode': 'fast'}),
        contains('mode'),
      );
      expect(
        await failure('create_study', {'name': ' ', 'mode': 'simple'}),
        contains('name'),
      );
      expect(changes, 0);
    });

    test('get_study and list_studies describe the study', () async {
      final r = await call('create_study', {
        'name': 'Press',
        'mode': 'stepTimer',
        'steps': ['A', 'B'],
      });
      final id = r['id'] as int;
      final got = await call('get_study', {'id': id});
      expect(got['name'], 'Press');
      expect(got['mode'], 'stepTimer');
      expect((got['steps'] as List).map((s) => s['name']), ['A', 'B']);
      expect(got['cycleCount'], 0);

      final list = await call('list_studies') as List;
      expect(list.single['id'], id);
      expect(list.single['name'], 'Press');
      expect(
        await failure('get_study', {'id': 999}),
        contains('No study with id 999'),
      );
    });

    test('update_study changes name, description and notes', () async {
      final r = await call('create_study', {'name': 'A', 'mode': 'simple'});
      await call('update_study', {
        'id': r['id'],
        'name': 'B',
        'description': 'D',
        'notes': 'N',
      });
      final study = await studies.getStudy(r['id'] as int);
      expect(study!.name, 'B');
      expect(study.description, 'D');
      expect(study.notes, 'N');
    });

    test('set_steps keeps matching steps and marks waiting ones', () async {
      final r = await call('create_study', {
        'name': 'A',
        'mode': 'timeStudy',
        'steps': ['Insert', 'Press'],
      });
      final id = r['id'] as int;
      final before = await studies.getSteps(id);
      await call('set_steps', {
        'studyId': id,
        'steps': ['Press', 'Wait for crane', 'Insert'],
        'waiting': ['Wait for crane'],
      });
      final after = await studies.getSteps(id);
      expect(after.map((s) => s.name), ['Press', 'Wait for crane', 'Insert']);
      expect(after[0].id, before[1].id);
      expect(after[2].id, before[0].id);
      expect(after.map((s) => s.waiting), [false, true, false]);
      expect(
        await failure('set_steps', {
          'studyId': id,
          'steps': ['A'],
          'waiting': ['B'],
        }),
        contains('B'),
      );
    });

    test('set_steps refuses a simple study', () async {
      final r = await call('create_study', {'name': 'A', 'mode': 'simple'});
      expect(
        await failure('set_steps', {
          'studyId': r['id'],
          'steps': ['X'],
        }),
        contains('simple'),
      );
    });

    test('change_study_mode needs confirmation when times exist', () async {
      final r = await call('create_study', {'name': 'A', 'mode': 'simple'});
      final id = r['id'] as int;
      await db.db.insert('measurement', {
        'study_id': id,
        'cycle': 1,
        'kind': 'normal',
        'start_us': 0,
        'end_us': 1000000,
        'duration_us': 1000000,
      });
      expect(
        await failure('change_study_mode', {
          'id': id,
          'mode': 'timeStudy',
          'steps': ['X'],
        }),
        contains('deleteTimes'),
      );
      await call('change_study_mode', {
        'id': id,
        'mode': 'timeStudy',
        'steps': ['X'],
        'deleteTimes': true,
      });
      final study = await studies.getStudy(id);
      expect(study!.mode, StudyMode.timeStudy);
      expect((await studies.getSteps(id)).single.name, 'X');
    });

    test('copy_study and delete_study', () async {
      final r = await call('create_study', {
        'name': 'A',
        'mode': 'timeStudy',
        'steps': ['X'],
      });
      final copy = await call('copy_study', {'id': r['id'], 'name': 'A2'});
      expect((await studies.getStudy(copy['id'] as int))!.name, 'A2');
      await call('delete_study', {'id': r['id']});
      expect(await studies.getStudy(r['id'] as int), isNull);
    });

    test('delete_study refuses a study that is recording', () async {
      final r = await call('create_study', {'name': 'A', 'mode': 'simple'});
      final id = r['id'] as int;
      await db.db.insert('run_state', {
        'study_id': id,
        'snapshot': '{}',
        'saved_clock_us': 0,
        'saved_at': 0,
      });
      expect(await failure('delete_study', {'id': id}), contains('recording'));
      expect(await studies.getStudy(id), isNotNull);
    });
  });

  group('groups', () {
    test('build a line with stations, buffer and conveyor', () async {
      final g = await call('create_group', {
        'name': 'Line 1',
        'description': 'Bodies',
      });
      final groupId = g['id'] as int;
      final ids = <int>[];
      for (final name in ['Saw', 'Mill A', 'Mill B', 'Robot', 'Pack']) {
        final s = await call('create_study', {
          'name': name,
          'mode': 'simple',
          'groupId': groupId,
        });
        ids.add(s['id'] as int);
      }
      // Mill B works next to Mill A, the robot loads both mills.
      await call('set_station', {'studyId': ids[2], 'parallel': true});
      await call('set_station', {'studyId': ids[3], 'parallel': true});
      await call('set_station', {
        'studyId': ids[3],
        'coupled': true,
        'count': 2,
      });
      await call('set_buffer', {
        'studyId': ids[4],
        'capacity': 20,
        'storeSeconds': 2.5,
        'retrieveSeconds': 3,
      });
      await call('set_conveyor', {
        'studyId': ids[1],
        'capacity': 5,
        'transportSeconds': 12,
      });

      final robot = (await studies.getStudy(ids[3]))!;
      expect(robot.parallel, isTrue);
      expect(robot.coupled, isTrue);
      expect(robot.count, 2);
      final pack = (await studies.getStudy(ids[4]))!;
      expect(pack.bufferCapacity, 20);
      expect(pack.bufferStoreMicros, 2500000);
      expect(pack.bufferRetrieveMicros, 3000000);
      final mill = (await studies.getStudy(ids[1]))!;
      expect(mill.conveyorCapacity, 5);
      expect(mill.conveyorTransportMicros, 12000000);

      final got = await call('get_group', {'id': groupId});
      expect(got['name'], 'Line 1');
      final members = got['members'] as List;
      expect(members.map((m) => m['name']), [
        'Saw',
        'Mill A',
        'Mill B',
        'Robot',
        'Pack',
      ]);
      expect(members.map((m) => m['station']), [1, 2, 2, 2, 3]);
      expect(members[4]['buffer'], {
        'capacity': 20,
        'storeSeconds': 2.5,
        'retrieveSeconds': 3.0,
      });
      expect(members[1]['conveyor'], {'capacity': 5, 'transportSeconds': 12.0});

      await call('set_buffer', {'studyId': ids[4], 'capacity': 0});
      expect((await studies.getStudy(ids[4]))!.hasBuffer, isFalse);
    });

    test('areas: nest, link and reorder', () async {
      final plant = (await call('create_group', {'name': 'Plant'}))['id'];
      final area = (await call('create_group', {
        'name': 'Press shop',
        'parentId': plant,
      }))['id'];
      final s = (await call('create_study', {
        'name': 'Welding',
        'mode': 'simple',
        'groupId': plant,
      }))['id'];
      await call('reorder_group', {
        'groupId': plant,
        'members': [
          {'kind': 'study', 'id': s},
          {'kind': 'area', 'id': area},
        ],
      });
      await call('set_conveyor', {
        'areaId': area,
        'capacity': 3,
        'transportSeconds': 30,
      });
      final got = await call('get_group', {'id': plant});
      final members = got['members'] as List;
      expect(members.map((m) => m['kind']), ['study', 'area']);
      expect(members[1]['conveyor']['capacity'], 3);

      expect(
        await failure('move_group', {'groupId': plant, 'parentId': area}),
        contains('inside itself'),
      );
      await call('move_group', {'groupId': area, 'parentId': null});
      expect((await groups.getGroup(area as int))!.parentId, isNull);

      final list = await call('list_groups') as List;
      expect(list.map((g) => g['name']), containsAll(['Plant', 'Press shop']));
    });

    test('reorder_group needs every member exactly once', () async {
      final g = (await call('create_group', {'name': 'L'}))['id'];
      final a = (await call('create_study', {
        'name': 'A',
        'mode': 'simple',
        'groupId': g,
      }))['id'];
      await call('create_study', {'name': 'B', 'mode': 'simple', 'groupId': g});
      expect(
        await failure('reorder_group', {
          'groupId': g,
          'members': [
            {'kind': 'study', 'id': a},
          ],
        }),
        contains('every member'),
      );
    });

    test('move_study, update_group and delete_group', () async {
      final g = (await call('create_group', {'name': 'L'}))['id'] as int;
      final s =
          (await call('create_study', {'name': 'A', 'mode': 'simple'}))['id']
              as int;
      await call('move_study', {'studyId': s, 'groupId': g});
      expect((await studies.getStudy(s))!.groupId, g);
      await call('update_group', {'id': g, 'name': 'L2'});
      expect((await groups.getGroup(g))!.name, 'L2');
      await call('move_study', {'studyId': s, 'groupId': null});
      expect((await studies.getStudy(s))!.groupId, isNull);

      await call('move_study', {'studyId': s, 'groupId': g});
      await call('delete_group', {'id': g, 'withStudies': true});
      expect(await groups.getGroup(g), isNull);
      expect(await studies.getStudy(s), isNull);
    });

    test('set_station refuses counts out of range', () async {
      final s = (await call('create_study', {
        'name': 'A',
        'mode': 'simple',
      }))['id'];
      expect(
        await failure('set_station', {'studyId': s, 'count': 100}),
        contains('count'),
      );
    });
  });
}
