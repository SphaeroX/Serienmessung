import 'dart:convert';
import 'dart:io';

import 'package:cyclescope/backup/data/backup_service.dart';
import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/group/data/group_repository.dart';
import 'package:cyclescope/study/data/study_repository.dart';
import 'package:cyclescope/study/domain/step_text_sync.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late GroupRepository groups;
  late StudyRepository studies;
  late int groupId;

  setUp(() async {
    db = await openTestDatabase();
    groups = GroupRepository(db);
    studies = StudyRepository(db);
    groupId = await groups.createGroup(name: 'Line', now: DateTime(2026));
  });

  tearDown(() => db.close());

  Future<int> member(
    String name, {
    bool parallel = false,
    bool coupled = false,
  }) async {
    final id = await studies.createStudy(
      name: name,
      mode: StudyMode.timeStudy,
      steps: ['Work', 'Wait'],
      now: DateTime(2026),
    );
    await groups.moveToGroup(id, groupId);
    if (parallel) await groups.setParallel(id, true);
    if (coupled) await groups.setCoupled(id, true);
    return id;
  }

  /// "Saw Machine[x3] |*L1[x2] |*L2": "|" = parallel to the member before,
  /// "*" = handles every part.
  Future<String> line([int? group]) async {
    final m = await studies.listStudies(groupId: group ?? groupId);
    return [
      for (final x in m)
        '${x.study.parallel ? '|' : ''}'
            '${x.study.coupled ? '*' : ''}'
            '${x.study.name}'
            '${x.study.count == 1 ? '' : '[x${x.study.count}]'}',
    ].join(' ');
  }

  group('waiting steps', () {
    test('a step is no waiting step until it is marked', () async {
      final id = await member('Loader');
      var steps = await studies.getSteps(id);
      expect(steps.map((x) => x.waiting), [false, false]);
      await studies.setStepWaiting(steps[1].id, true);
      steps = await studies.getSteps(id);
      expect(steps.map((x) => x.waiting), [false, true]);
      await studies.setStepWaiting(steps[1].id, false);
      expect((await studies.getSteps(id)).map((x) => x.waiting), [
        false,
        false,
      ]);
    });

    test('renaming, reordering and editing as text keep the mark', () async {
      final id = await member('Loader');
      final steps = await studies.getSteps(id);
      await studies.setStepWaiting(steps[1].id, true);
      await studies.renameStep(steps[1].id, 'Wait for machine');
      await studies.reorderSteps(id, [steps[1].id, steps[0].id]);
      await studies.applyStepPlan(
        id,
        planStepText(
          await studies.getSteps(id),
          'Wait for the machine\nWork\nNew',
        ),
      );
      final after = await studies.getSteps(id);
      expect(after.map((x) => (x.name, x.waiting)), [
        ('Wait for the machine', true),
        ('Work', false),
        ('New', false),
      ]);
    });

    test('a copy keeps the marks', () async {
      final id = await member('Loader');
      await studies.setStepWaiting((await studies.getSteps(id))[1].id, true);
      final copy = await studies.copyStudy(
        id,
        name: 'Copy',
        now: DateTime(2026),
      );
      expect((await studies.getSteps(copy)).map((x) => x.waiting), [
        false,
        true,
      ]);
    });
  });

  group('station members', () {
    test('every part and the count are stored per member', () async {
      await member('Saw');
      final machine = await member('Machine');
      final l1 = await member('L1', parallel: true, coupled: true);
      await member('L2', parallel: true, coupled: true);
      await groups.setCount(machine, 3);
      await groups.setCount(l1, 2);
      expect(await line(), 'Saw Machine[x3] |*L1[x2] |*L2');
    });

    test('the first member of a station can handle every part', () async {
      final a = await member('A');
      await member('B', parallel: true, coupled: true);
      await groups.setCoupled(a, true);
      expect(await line(), '*A |*B');
      await groups.setCoupled(a, false);
      expect(await line(), 'A |*B');
    });

    test('a single machine has a count but never handles every part', () async {
      final a = await member('A');
      await groups.setCoupled(a, true);
      await groups.setCount(a, 2);
      expect(await line(), 'A[x2]');
    });

    test(
      'a member that leaves its station stops handling every part',
      () async {
        final a = await member('A', coupled: true);
        final b = await member('B', parallel: true, coupled: true);
        await groups.setParallel(b, false);
        expect(await line(), 'A B');
        await groups.setParallel(b, true);
        await groups.setCoupled(a, true);
        await groups.setCoupled(b, true);
        await groups.moveToGroup(b, null);
        expect(await line(), 'A');
      },
    );

    test('when the first member leaves, the next one heads the station '
        'and keeps its role', () async {
      await member('Saw');
      final machine = await member('Machine');
      await member('L1', parallel: true, coupled: true);
      await member('L2', parallel: true, coupled: true);
      await groups.moveToGroup(machine, null);
      expect(await line(), 'Saw *L1 |*L2');
    });

    test(
      'moving to another group and copying reset the station role',
      () async {
        final machine = await member('Machine');
        final l1 = await member('L1', parallel: true, coupled: true);
        await groups.setCount(machine, 4);
        await groups.setCount(l1, 2);
        final copy = await studies.copyStudy(
          l1,
          name: 'L1 copy',
          groupId: groupId,
          now: DateTime(2026),
        );
        final copied = (await studies.getStudy(copy))!;
        expect(
          (copied.coupled, copied.parallel, copied.count),
          (false, false, 1),
        );
        final other = await groups.createGroup(name: 'B', now: DateTime(2026));
        await groups.moveToGroup(l1, other);
        await groups.moveToGroup(machine, other);
        expect(await line(other), 'L1 Machine');
      },
    );

    test(
      'a member dragged out of its station stops handling every part',
      () async {
        final saw = await member('Saw');
        final machine = await member('Machine');
        final l1 = await member('L1', parallel: true, coupled: true);
        final l2 = await member('L2', parallel: true, coupled: true);
        await groups.reorder(groupId, [l2, saw, machine, l1], moved: l2);
        expect(await line(), 'L2 Saw Machine |*L1');
      },
    );

    test('a member dragged into a station shares its parts', () async {
      final saw = await member('Saw');
      final machine = await member('Machine');
      final l1 = await member('L1', parallel: true, coupled: true);
      await groups.reorder(groupId, [machine, saw, l1], moved: saw);
      expect(await line(), 'Machine |Saw |*L1');
    });

    test('counts outside 1 to 99 are not stored', () async {
      final machine = await member('Machine');
      expect(() => groups.setCount(machine, 0), throwsArgumentError);
      expect(() => groups.setCount(machine, 100), throwsArgumentError);
      await groups.setCount(machine, 99);
      expect((await studies.getStudy(machine))!.count, 99);
    });
  });

  group('backup', () {
    test('station roles and waiting marks survive a round trip', () async {
      await member('Saw');
      final machine = await member('Machine');
      final l1 = await member('L1', parallel: true, coupled: true);
      await groups.setCount(machine, 3);
      await groups.setCount(l1, 2);
      await studies.setStepWaiting((await studies.getSteps(l1))[1].id, true);
      final json = await BackupService(db).exportJson(now: DateTime(2026));
      final target = await openTestDatabase();
      addTearDown(target.close);
      await BackupService(target).importJson(json, replace: false);
      final g = (await GroupRepository(target).listGroups()).single.group;
      final repo = StudyRepository(target);
      final m = await repo.listStudies(groupId: g.id);
      expect(m.map((x) => x.study.coupled), [false, false, true]);
      expect(m.map((x) => x.study.count), [1, 3, 2]);
      expect((await repo.getSteps(m[2].study.id)).map((x) => x.waiting), [
        false,
        true,
      ]);
    });

    test('a backup without the fields loads plain members', () async {
      await member('Machine');
      final l1 = await member('L1', parallel: true, coupled: true);
      await studies.setStepWaiting((await studies.getSteps(l1))[1].id, true);
      final data = jsonDecode(
        await BackupService(db).exportJson(now: DateTime(2026)),
      ) as Map<String, Object?>;
      for (final s in data['studies'] as List) {
        (s as Map)
          ..remove('coupled')
          ..remove('count');
        for (final st in s['steps'] as List) {
          (st as Map).remove('waiting');
        }
      }
      final target = await openTestDatabase();
      addTearDown(target.close);
      await BackupService(target).importJson(jsonEncode(data), replace: true);
      final repo = StudyRepository(target);
      final m = await repo.listStudies();
      expect(m, hasLength(2));
      for (final x in m) {
        expect((x.study.coupled, x.study.count), (false, 1));
        expect(
          (await repo.getSteps(x.study.id)).any((st) => st.waiting),
          isFalse,
        );
      }
    });

    test('a malformed count is rejected', () async {
      await member('Machine');
      final data = jsonDecode(
        await BackupService(db).exportJson(now: DateTime(2026)),
      ) as Map<String, Object?>;
      for (final bad in [0, 100]) {
        ((data['studies'] as List).single as Map)['count'] = bad;
        expect(
          () => BackupService(db).importJson(jsonEncode(data), replace: false),
          throwsA(isA<BackupException>()),
        );
      }
    });
  });

  test('migration to schema 19 keeps loaders and their factors', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('cyclescope_mig19');
    final file = path.join(dir.path, 'm.db');
    final v18 = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: file,
      version: 18,
    );
    Future<int> insert(String name, Map<String, Object?> extra) =>
        v18.db.insert('study', {
          'name': name,
          'description': '',
          'mode': 'timeStudy',
          'created_at': 0,
          'last_active_at': 0,
          ...extra,
        });
    final machine = await insert('Machine', {'cell_machines': 3});
    final loader = await insert('Loader', {
      'parallel': 1,
      'cell_loader': 1,
      'cell_parts': 2,
    });
    await v18.close();
    final latest = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: file,
    );
    final repo = StudyRepository(latest);
    final m = (await repo.getStudy(machine))!;
    final l = (await repo.getStudy(loader))!;
    expect((m.coupled, m.count), (false, 3));
    expect((l.coupled, l.count), (true, 2));
    await latest.close();
    await dir.delete(recursive: true);
  });
}
