import 'dart:io';

import 'package:cyclescope/backup/data/backup_service.dart';
import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/group/data/group_repository.dart';
import 'package:cyclescope/group/domain/group_tree.dart';
import 'package:cyclescope/study/data/study_repository.dart';
import 'package:cyclescope/study/domain/study.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers.dart';

const s = 1000000;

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

  Future<int> study(String name, {int? group}) async {
    final id = await studies.createStudy(
      name: name,
      mode: StudyMode.timeStudy,
      steps: ['A'],
      now: DateTime(2026),
    );
    await groups.moveToGroup(id, group ?? groupId);
    return id;
  }

  test('the minimum dwell time of a buffer is optional', () async {
    await study('Saw');
    final press = await study('Press');
    await groups.setBuffer(
      press,
      capacity: 5,
      storeMicros: 2 * s,
      retrieveMicros: 3 * s,
    );
    final s0 = (await studies.getStudy(press))!;
    expect(s0.bufferMinDwellMicros, 0);
    expect(s0.hasBufferMinDwell, isFalse);
  });

  test(
    'the minimum dwell time is stored and removed with the buffer',
    () async {
      await study('Saw');
      final oven = await study('Oven');
      await groups.setBuffer(
        oven,
        capacity: 20,
        storeMicros: 2 * s,
        retrieveMicros: 3 * s,
        minDwellMicros: 600 * s,
      );
      final stored = (await studies.getStudy(oven))!;
      expect(stored.bufferMinDwellMicros, 600 * s);
      expect(stored.hasBufferMinDwell, isTrue);

      await groups.removeBuffer(oven);
      final removed = (await studies.getStudy(oven))!;
      expect(removed.hasBuffer, isFalse);
      expect(removed.bufferMinDwellMicros, 0);
    },
  );

  test('moving a station to another group drops the dwell time', () async {
    await study('Saw');
    final oven = await study('Oven');
    await groups.setBuffer(
      oven,
      capacity: 20,
      storeMicros: 2 * s,
      retrieveMicros: 3 * s,
      minDwellMicros: 600 * s,
    );
    final other = await groups.createGroup(name: 'B', now: DateTime(2026));
    await groups.moveToGroup(oven, other);
    expect((await studies.getStudy(oven))!.bufferMinDwellMicros, 0);
  });

  test('the dwell time survives a backup round trip', () async {
    await study('Saw');
    final oven = await study('Oven');
    await groups.setBuffer(
      oven,
      capacity: 20,
      storeMicros: 2 * s,
      retrieveMicros: 3 * s,
      minDwellMicros: 600 * s,
    );
    final plant = await groups.createGroup(name: 'Plant', now: DateTime(2026));
    final area = await groups.createGroup(name: 'Paint', now: DateTime(2026));
    await groups.setParent(groupId, plant);
    await groups.setParent(area, plant);
    await groups.setAreaBuffer(
      area,
      capacity: 4,
      storeMicros: 1 * s,
      retrieveMicros: 1 * s,
      minDwellMicros: 90 * s,
    );

    final json = await BackupService(db).exportJson(now: DateTime(2026));
    final target = await openTestDatabase();
    addTearDown(target.close);
    await BackupService(target).importJson(json, replace: false);
    final restored = await GroupRepository(target).listGroups();
    final line = restored.firstWhere((g) => g.group.name == 'Line').group;
    final paint = restored.firstWhere((g) => g.group.name == 'Paint').group;
    final s1 = (await StudyRepository(target).listStudies(groupId: line.id))
        .last
        .study;
    expect(s1.bufferMinDwellMicros, 600 * s);
    expect(paint.bufferMinDwellMicros, 90 * s);
  });

  test('the dwell time before an area goes to its first station', () async {
    final plant = await groups.createGroup(name: 'Plant', now: DateTime(2026));
    final area = await groups.createGroup(name: 'Paint', now: DateTime(2026));
    await groups.setParent(groupId, plant);
    await groups.setParent(area, plant);
    await study('Saw');
    await study('Spray', group: area);
    await groups.setAreaBuffer(
      area,
      capacity: 4,
      storeMicros: 1 * s,
      retrieveMicros: 1 * s,
      minDwellMicros: 90 * s,
    );
    final stored = (await groups.listGroups())
        .firstWhere((g) => g.group.id == area)
        .group;
    expect(stored.bufferMinDwellMicros, 90 * s);

    final members = await groups.loadTree(plant);
    final flat = flattenGroup(plant, members);
    expect(flat.entries.last.study.bufferMinDwellMicros, 90 * s);

    await groups.removeAreaBuffer(area);
    final removed = (await groups.listGroups())
        .firstWhere((g) => g.group.id == area)
        .group;
    expect(removed.bufferMinDwellMicros, 0);
  });

  test('migration gives old buffers no dwell time', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('cyclescope_mig20');
    final file = path.join(dir.path, 'm.db');
    final v19 = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: file,
      version: 19,
    );
    await v19.db.insert('study', {
      'name': 'Old',
      'description': '',
      'mode': 'timeStudy',
      'created_at': 0,
      'last_active_at': 0,
      'buffer_capacity': 3,
    });
    await v19.close();
    final latest = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: file,
    );
    final old = (await StudyRepository(latest).listStudies()).single.study;
    expect(old.hasBuffer, isTrue);
    expect(old.bufferMinDwellMicros, 0);
    await latest.close();
    await dir.delete(recursive: true);
  });
}
