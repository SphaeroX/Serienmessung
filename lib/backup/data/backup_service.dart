import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/database.dart';
import '../../study/data/study_repository.dart';
import '../../study/domain/study.dart';

/// Identifies backup files of this app.
const backupFormat = 'cyclescope-backup';

/// Current backup format version. Files with a higher version are rejected.
///
/// v2 adds groups (`groups`, `groupRef`, `groupPosition`), the revision
/// number, `recordedAt` per time and the archived `revisions`. v1 files are
/// still imported (those fields are optional). Later optional fields keep
/// the version: `parallel`, buffer and conveyor fields, `specialCycles`,
/// the station role `coupled` and `count` per study and `waiting` per
/// step, and for nested groups `parentRef` (only
/// when the parent group is in the file too) and `parentPosition` per
/// group. An older app reads such a file with all groups side by side.
const backupVersion = 2;

/// Why a backup could not be restored.
enum BackupError { invalid, tooNew }

class BackupException implements Exception {
  const BackupException(this.error, [this.detail = '']);

  final BackupError error;
  final String detail;

  @override
  String toString() =>
      'BackupException($error${detail.isEmpty ? '' : ': $detail'})';
}

/// Result of a restore.
class ImportResult {
  const ImportResult({
    required this.imported,
    required this.skipped,
    required this.videoStudies,
  });

  final int imported;

  /// Studies already present (same name, mode and creation time).
  final int skipped;

  /// Imported video studies; their video files are not part of the backup.
  final int videoStudies;
}

/// Part of the data to export instead of everything: the studies
/// [studyIds] and the groups [groupIds] with all their studies and all
/// areas below them (with their studies).
///
/// A selected study whose group is not selected leaves without its group;
/// a selected area whose parent is not selected leaves without its parent.
class ExportSelection {
  const ExportSelection({this.studyIds = const {}, this.groupIds = const {}});

  final Set<int> studyIds;
  final Set<int> groupIds;

  bool get isEmpty => studyIds.isEmpty && groupIds.isEmpty;
}

/// Exports all studies with steps, measurements, groups and archived
/// revisions to JSON and restores them.
///
/// Not included: running recordings (`run_state`), settings and video files
/// (only their path is kept).
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  /// Exports everything, or only [selection] (for sharing studies and
  /// groups with others; the file is imported like a backup).
  Future<String> exportJson({
    required DateTime now,
    ExportSelection? selection,
  }) async {
    if (selection != null && selection.isEmpty) {
      throw ArgumentError.value(selection, 'selection', 'is empty');
    }
    final db = _db.db;
    var groups = await db.query('study_group', orderBy: 'id');
    var studies = await db.query('study', orderBy: 'id');
    if (selection != null) {
      final groupIds = {...selection.groupIds};
      // A selected group takes its whole subtree along.
      for (var grown = true; grown;) {
        grown = false;
        for (final g in groups) {
          if (groupIds.contains(g['parent_id']) &&
              groupIds.add(g['id'] as int)) {
            grown = true;
          }
        }
      }
      groups = [
        for (final g in groups)
          if (groupIds.contains(g['id'])) g,
      ];
      studies = [
        for (final s in studies)
          if (selection.studyIds.contains(s['id']) ||
              groupIds.contains(s['group_id']))
            s,
      ];
    }
    final exportedGroups = {for (final g in groups) g['id']};
    final out = <Map<String, Object?>>[];
    for (final s in studies) {
      final id = s['id'] as int;
      final steps = await db.query(
        'step_definition',
        where: 'study_id = ?',
        whereArgs: [id],
        orderBy: 'position',
      );
      final measurements = await db.query(
        'measurement',
        where: 'study_id = ?',
        whereArgs: [id],
        orderBy: 'id',
      );
      out.add({
        'name': s['name'],
        'description': s['description'],
        'mode': s['mode'],
        'createdAt': s['created_at'],
        'lastActiveAt': s['last_active_at'],
        'cycleTimeMethod': s['cycle_time_method'],
        'videoPath': s['video_path'],
        'stepsOpen': s['steps_open'] == 1,
        'notes': s['notes'],
        'groupRef': exportedGroups.contains(s['group_id'])
            ? s['group_id']
            : null,
        'groupPosition': s['group_position'],
        'parallel': s['parallel'] == 1,
        'coupled': s['coupled'] == 1,
        'count': s['member_count'],
        'bufferCapacity': s['buffer_capacity'],
        'bufferStore': s['buffer_store_us'],
        'bufferRetrieve': s['buffer_retrieve_us'],
        'bufferMinDwell': s['buffer_min_dwell_us'],
        'conveyorCapacity': s['conveyor_capacity'],
        'conveyorTransport': s['conveyor_transport_us'],
        'revision': s['revision'],
        'steps': [
          for (final st in steps)
            {
              'ref': st['id'],
              'position': st['position'],
              'name': st['name'],
              'waiting': st['waiting'] == 1,
            },
        ],
        'measurements': [
          for (final m in measurements)
            {
              'cycle': m['cycle'],
              'stepRef': m['step_id'],
              'kind': m['kind'],
              'start': m['start_us'],
              'end': m['end_us'],
              'duration': m['duration_us'],
              'note': m['note'],
              'recordedAt': m['recorded_at'],
            },
        ],
        'revisions': await _exportRevisions(db, id),
        'specialCycles': [
          for (final c in await db.query(
            'special_cycle',
            where: 'study_id = ?',
            whereArgs: [id],
            orderBy: 'id',
          ))
            {
              'name': c['name'],
              'kind': c['kind'],
              'interval': c['interval'],
              'duration': c['duration_us'],
            },
        ],
      });
    }
    return const JsonEncoder.withIndent(' ').convert({
      'format': backupFormat,
      'version': backupVersion,
      'exportedAt': now.toIso8601String(),
      'groups': [
        for (final g in groups)
          {
            'ref': g['id'],
            'name': g['name'],
            'description': g['description'],
            'createdAt': g['created_at'],
            if (exportedGroups.contains(g['parent_id'])) ...{
              'parentRef': g['parent_id'],
              'parentPosition': g['parent_position'],
              // What stands before the area in its parent.
              if (g['buffer_capacity'] != 0) ...{
                'bufferCapacity': g['buffer_capacity'],
                'bufferStore': g['buffer_store_us'],
                'bufferRetrieve': g['buffer_retrieve_us'],
                'bufferMinDwell': g['buffer_min_dwell_us'],
              },
              if (g['conveyor_capacity'] != 0) ...{
                'conveyorCapacity': g['conveyor_capacity'],
                'conveyorTransport': g['conveyor_transport_us'],
              },
            },
          },
      ],
      'studies': out,
    });
  }

  static Future<List<Map<String, Object?>>> _exportRevisions(
    DatabaseExecutor db,
    int studyId,
  ) async {
    final out = <Map<String, Object?>>[];
    for (final r in await db.query(
      'revision',
      where: 'study_id = ?',
      whereArgs: [studyId],
      orderBy: 'number',
    )) {
      final id = r['id'];
      final steps = await db.query(
        'revision_step',
        where: 'revision_id = ?',
        whereArgs: [id],
        orderBy: 'position',
      );
      final times = await db.query(
        'revision_measurement',
        where: 'revision_id = ?',
        whereArgs: [id],
        orderBy: 'id',
      );
      out.add({
        'number': r['number'],
        'closedAt': r['closed_at'],
        'firstRecordedAt': r['first_recorded_at'],
        'lastRecordedAt': r['last_recorded_at'],
        'cycleTimeMethod': r['cycle_time_method'],
        'notes': r['notes'],
        // stepRef values refer to the study's step refs (or to deleted
        // steps, which only the revision knows).
        'steps': [
          for (final st in steps)
            {
              'stepRef': st['step_id'],
              'position': st['position'],
              'name': st['name'],
            },
        ],
        'measurements': [
          for (final m in times)
            {
              'cycle': m['cycle'],
              'stepRef': m['step_id'],
              'kind': m['kind'],
              'start': m['start_us'],
              'end': m['end_us'],
              'duration': m['duration_us'],
              'note': m['note'],
              'recordedAt': m['recorded_at'],
            },
        ],
      });
    }
    return out;
  }

  /// Restores [json]. With [replace] all existing studies are deleted first;
  /// otherwise studies already present are skipped. Nothing is changed if
  /// the file is invalid.
  Future<ImportResult> importJson(String json, {required bool replace}) async {
    final (groups, studies) = _parse(json);
    return _db.db.transaction((txn) async {
      if (replace) {
        await txn.delete('run_state');
        await txn.delete('special_cycle');
        await txn.delete('revision_measurement');
        await txn.delete('revision_step');
        await txn.delete('revision');
        await txn.delete('measurement');
        await txn.delete('step_definition');
        await txn.delete('study');
        await txn.delete('study_group');
      }
      // Imported studies and areas keep their order behind the group's
      // existing members (one shared offset per group, taken before the
      // first import into it).
      final groupOffsets = <int, int>{};
      Future<int> position(int groupId, Object? backupPosition) async {
        final offset = groupOffsets[groupId] ??=
            await StudyRepository.nextGroupPosition(txn, groupId);
        return offset + ((backupPosition as int?) ?? 0);
      }

      // Groups are reused by name when merging (an area by name under its
      // parent); parents come first, see [_parse].
      final groupIds = <Object?, int>{};
      for (final g in groups) {
        final parent = g['parentRef'] == null
            ? null
            : groupIds[g['parentRef']]!;
        final existing = await _matchingGroup(txn, g['name'] as String, parent);
        groupIds[g['ref']] =
            existing ??
            await txn.insert('study_group', {
              'name': g['name'],
              'description': g['description'] ?? '',
              'created_at': g['createdAt'],
              if (parent != null) ...{
                'parent_id': parent,
                'parent_position': await position(parent, g['parentPosition']),
                'buffer_capacity': g['bufferCapacity'] as int? ?? 0,
                'buffer_store_us': g['bufferStore'] as int? ?? 0,
                'buffer_retrieve_us': g['bufferRetrieve'] as int? ?? 0,
                'buffer_min_dwell_us': g['bufferMinDwell'] as int? ?? 0,
                'conveyor_capacity': g['conveyorCapacity'] as int? ?? 0,
                'conveyor_transport_us': g['conveyorTransport'] as int? ?? 0,
              },
            });
      }

      var imported = 0;
      var skipped = 0;
      var videos = 0;
      for (final s in studies) {
        if (!replace && await _exists(txn, s)) {
          skipped++;
          continue;
        }
        final groupId = groupIds[s['groupRef']];
        final studyId = await txn.insert('study', {
          'name': s['name'],
          'description': s['description'] ?? '',
          'mode': s['mode'],
          'created_at': s['createdAt'],
          'last_active_at': s['lastActiveAt'] ?? s['createdAt'],
          'cycle_time_method': s['cycleTimeMethod'],
          'video_path': s['videoPath'],
          'steps_open': s['stepsOpen'] == true ? 1 : 0,
          'notes': s['notes'] as String? ?? '',
          'group_id': groupId,
          'group_position': groupId == null
              ? 0
              : await position(groupId, s['groupPosition']),
          'revision': s['revision'] as int? ?? 1,
          'parallel': groupId != null && s['parallel'] == true ? 1 : 0,
          if (groupId != null) ...{
            'coupled': s['coupled'] == true ? 1 : 0,
            'member_count': s['count'] as int? ?? 1,
            'buffer_capacity': s['bufferCapacity'] as int? ?? 0,
            'buffer_store_us': s['bufferStore'] as int? ?? 0,
            'buffer_retrieve_us': s['bufferRetrieve'] as int? ?? 0,
            'buffer_min_dwell_us': s['bufferMinDwell'] as int? ?? 0,
            'conveyor_capacity': s['conveyorCapacity'] as int? ?? 0,
            'conveyor_transport_us': s['conveyorTransport'] as int? ?? 0,
          },
        });
        final stepIds = <Object?, int>{};
        for (final st in s['steps'] as List) {
          final m = st as Map;
          stepIds[m['ref']] = await txn.insert('step_definition', {
            'study_id': studyId,
            'position': m['position'],
            'name': m['name'],
            'waiting': m['waiting'] == true ? 1 : 0,
          });
        }
        for (final x in s['measurements'] as List) {
          final m = x as Map;
          await txn.insert('measurement', {
            'study_id': studyId,
            'cycle': m['cycle'],
            'step_id': m['stepRef'] == null ? null : stepIds[m['stepRef']],
            'kind': m['kind'],
            'start_us': m['start'],
            'end_us': m['end'],
            'duration_us': m['duration'],
            'note': m['note'] ?? '',
            'recorded_at': m['recordedAt'],
          });
        }
        await _importRevisions(
          txn,
          studyId,
          s['revisions'] as List? ?? const [],
          stepIds,
        );
        for (final x in s['specialCycles'] as List? ?? const []) {
          final c = x as Map;
          await txn.insert('special_cycle', {
            'study_id': studyId,
            'name': c['name'] ?? '',
            'kind': c['kind'],
            'interval': c['interval'],
            'duration_us': c['duration'],
          });
        }
        imported++;
        if (s['mode'] == 'video') videos++;
      }
      // A study right behind an area is never parallel, a study alone in
      // its station handles no part on its own.
      for (final id in {...groupIds.values}) {
        await StudyRepository.tidyStations(txn, id);
      }
      return ImportResult(
        imported: imported,
        skipped: skipped,
        videoStudies: videos,
      );
    });
  }

  /// Revision steps that still exist in the study point to the new step
  /// ids; refs of deleted steps get fresh negative ids.
  static Future<void> _importRevisions(
    Transaction txn,
    int studyId,
    List revisions,
    Map<Object?, int> stepIds,
  ) async {
    final mapped = <Object?, int>{...stepIds};
    int? map(Object? ref) => ref == null
        ? null
        : mapped.putIfAbsent(ref, () => -(mapped.length + 1));
    for (final x in revisions) {
      final r = x as Map;
      final id = await txn.insert('revision', {
        'study_id': studyId,
        'number': r['number'],
        'closed_at': r['closedAt'],
        'first_recorded_at': r['firstRecordedAt'],
        'last_recorded_at': r['lastRecordedAt'],
        'cycle_time_method': r['cycleTimeMethod'],
        'notes': r['notes'] ?? '',
      });
      for (final st in r['steps'] as List) {
        final m = st as Map;
        await txn.insert('revision_step', {
          'revision_id': id,
          'step_id': map(m['stepRef']),
          'position': m['position'],
          'name': m['name'],
        });
      }
      for (final t in r['measurements'] as List) {
        final m = t as Map;
        await txn.insert('revision_measurement', {
          'revision_id': id,
          'cycle': m['cycle'],
          'step_id': map(m['stepRef']),
          'kind': m['kind'],
          'start_us': m['start'],
          'end_us': m['end'],
          'duration_us': m['duration'],
          'note': m['note'] ?? '',
          'recorded_at': m['recordedAt'],
        });
      }
    }
  }

  /// The local group an imported group [name] merges into: with [parent]
  /// the area of that name under it; without, the top-level group of that
  /// name, else the only group of that name anywhere (an area a colleague
  /// sends back that already lies in a plant here). Null: a new group.
  static Future<int?> _matchingGroup(
    Transaction txn,
    String name,
    int? parent,
  ) async {
    final rows = await txn.query(
      'study_group',
      columns: ['id', 'parent_id'],
      where: parent == null ? 'name = ?' : 'name = ? AND parent_id = ?',
      whereArgs: [name, ?parent],
      orderBy: 'id',
    );
    if (parent != null) return rows.isEmpty ? null : rows.first['id'] as int;
    final top = rows.where((r) => r['parent_id'] == null);
    if (top.isNotEmpty) return top.first['id'] as int;
    return rows.length == 1 ? rows.single['id'] as int : null;
  }

  Future<bool> _exists(Transaction txn, Map s) async {
    final rows = await txn.query(
      'study',
      columns: ['id'],
      where: 'name = ? AND mode = ? AND created_at = ?',
      whereArgs: [s['name'], s['mode'], s['createdAt']],
    );
    return rows.isNotEmpty;
  }

  /// Validates the structure before anything is written; returns the groups
  /// (empty for v1) and the studies.
  (List<Map>, List<Map>) _parse(String json) {
    final Object? root;
    try {
      root = jsonDecode(json);
    } on FormatException catch (e) {
      throw BackupException(BackupError.invalid, e.message);
    }
    if (root is! Map || root['format'] != backupFormat) {
      throw const BackupException(BackupError.invalid, 'not a backup file');
    }
    final version = root['version'];
    if (version is! int) {
      throw const BackupException(BackupError.invalid, 'missing version');
    }
    if (version > backupVersion) {
      throw BackupException(BackupError.tooNew, 'version $version');
    }
    final studies = root['studies'];
    if (studies is! List) {
      throw const BackupException(BackupError.invalid, 'missing studies');
    }
    // Every value the import reads is checked for its type here, so a
    // broken file can neither stop the import half-way nor store a value
    // that makes the study list unreadable later. Optional fields may be
    // missing (v1 and early v2 files).
    bool optInt(Object? v) => v == null || v is int;
    bool optText(Object? v) => v == null || v is String;
    bool optAmount(Object? v) => v == null || (v is int && v >= 0);
    const lineFields = [
      'bufferCapacity',
      'bufferStore',
      'bufferRetrieve',
      'bufferMinDwell',
      'conveyorCapacity',
      'conveyorTransport',
    ];
    final groups = root['groups'] ?? const [];
    if (groups is! List ||
        !groups.every(
          (g) =>
              g is Map &&
              g['name'] is String &&
              g['createdAt'] is int &&
              optText(g['description']),
        )) {
      throw const BackupException(BackupError.invalid, 'malformed group');
    }
    final orderedGroups = _parentsFirst(groups.cast<Map>());
    const modes = {'simple', 'timeStudy', 'stepTimer', 'video'};
    const kinds = {'normal', 'special'};
    bool time(Object? m) =>
        m is Map &&
        m['cycle'] is int &&
        kinds.contains(m['kind']) &&
        m['start'] is int &&
        m['end'] is int &&
        m['duration'] is int &&
        optInt(m['recordedAt']) &&
        optInt(m['stepRef']) &&
        optText(m['note']);
    bool revision(Object? r) =>
        r is Map &&
        r['number'] is int &&
        r['closedAt'] is int &&
        optInt(r['firstRecordedAt']) &&
        optInt(r['lastRecordedAt']) &&
        optText(r['cycleTimeMethod']) &&
        optText(r['notes']) &&
        r['steps'] is List &&
        r['measurements'] is List &&
        (r['steps'] as List).every(
          (st) =>
              st is Map &&
              st['name'] is String &&
              st['position'] is int &&
              st['stepRef'] is int,
        ) &&
        (r['measurements'] as List).every(time);
    bool count(Object? n) =>
        n == null || (n is int && n >= 1 && n <= Study.maxCount);
    for (final s in studies) {
      final ok =
          s is Map &&
          count(s['count']) &&
          s['name'] is String &&
          modes.contains(s['mode']) &&
          s['createdAt'] is int &&
          optInt(s['lastActiveAt']) &&
          optInt(s['groupPosition']) &&
          (s['revision'] == null ||
              (s['revision'] is int && (s['revision'] as int) >= 1)) &&
          optText(s['description']) &&
          optText(s['notes']) &&
          optText(s['cycleTimeMethod']) &&
          optText(s['videoPath']) &&
          lineFields.every((k) => optAmount(s[k])) &&
          s['steps'] is List &&
          s['measurements'] is List &&
          (s['steps'] as List).every(
            (st) => st is Map && st['name'] is String && st['position'] is int,
          ) &&
          (s['measurements'] as List).every(time) &&
          (s['revisions'] == null ||
              (s['revisions'] is List &&
                  (s['revisions'] as List).every(revision))) &&
          (s['specialCycles'] == null ||
              (s['specialCycles'] is List &&
                  (s['specialCycles'] as List).every(
                    (c) =>
                        c is Map &&
                        optText(c['name']) &&
                        const {'parts', 'time'}.contains(c['kind']) &&
                        c['interval'] is int &&
                        c['duration'] is int,
                  )));
      if (!ok) {
        throw const BackupException(BackupError.invalid, 'malformed study');
      }
    }
    return (orderedGroups, studies.cast<Map>());
  }

  /// [groups] with every parent before its areas. Throws
  /// [BackupError.invalid] for a `parentRef` that names no group of the
  /// file, a cycle or a `parentPosition` that is no number.
  static List<Map> _parentsFirst(List<Map> groups) {
    const invalid = BackupException(BackupError.invalid, 'malformed group');
    final byRef = {for (final g in groups) g['ref']: g};
    for (final g in groups) {
      final position = g['parentPosition'];
      if (position != null && position is! int) throw invalid;
      for (final key in const [
        'bufferCapacity',
        'bufferStore',
        'bufferRetrieve',
        'bufferMinDwell',
        'conveyorCapacity',
        'conveyorTransport',
      ]) {
        final v = g[key];
        if (v != null && (v is! int || v < 0)) throw invalid;
      }
      final parent = g['parentRef'];
      if (parent != null && !byRef.containsKey(parent)) throw invalid;
    }
    final ordered = <Map>[];
    final done = <Object?>{};
    void visit(Map g, Set<Object?> path) {
      if (done.contains(g['ref'])) return;
      if (!path.add(g['ref'])) throw invalid;
      final parent = g['parentRef'];
      if (parent != null) visit(byRef[parent]!, path);
      done.add(g['ref']);
      ordered.add(g);
    }

    for (final g in groups) {
      visit(g, {});
    }
    return ordered;
  }
}
