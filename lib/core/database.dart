import 'package:sqflite/sqflite.dart';

/// A single schema migration from version `n - 1` to `n`.
typedef Migration = Future<void> Function(DatabaseExecutor db);

/// Ordered list of migrations. Index 0 creates schema version 1.
///
/// Never edit an existing migration – append a new one instead.
final List<Migration> migrations = [
  // v1: studies and step definitions.
  (db) async {
    await db.execute('''
      CREATE TABLE study (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        mode TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        last_active_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE step_definition (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        study_id INTEGER NOT NULL REFERENCES study(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        name TEXT NOT NULL
      )''');
    await db.execute(
      'CREATE INDEX idx_step_study ON step_definition(study_id, position)',
    );
  },
  // v2: measurements.
  (db) async {
    await db.execute('''
      CREATE TABLE measurement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        study_id INTEGER NOT NULL REFERENCES study(id) ON DELETE CASCADE,
        cycle INTEGER NOT NULL,
        step_id INTEGER,
        kind TEXT NOT NULL,
        start_us INTEGER NOT NULL,
        end_us INTEGER NOT NULL,
        duration_us INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )''');
    await db.execute(
      'CREATE INDEX idx_measurement_study ON measurement(study_id, cycle)',
    );
  },
  // v3: crash-safe engine state of running recordings.
  (db) async {
    await db.execute('''
      CREATE TABLE run_state (
        study_id INTEGER PRIMARY KEY REFERENCES study(id) ON DELETE CASCADE,
        snapshot TEXT NOT NULL,
        saved_clock_us INTEGER NOT NULL,
        saved_at INTEGER NOT NULL
      )''');
  },
  // v4: cycle time method per study.
  (db) async {
    await db.execute('ALTER TABLE study ADD COLUMN cycle_time_method TEXT');
  },
  // v5: key/value settings.
  (db) async {
    await db.execute(
      'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
  },
  // v6: imported video of a video study.
  (db) async {
    await db.execute('ALTER TABLE study ADD COLUMN video_path TEXT');
  },
  // v7: video studies define their steps while marking the first cycle.
  (db) async {
    await db.execute(
      'ALTER TABLE study ADD COLUMN steps_open INTEGER NOT NULL DEFAULT 0',
    );
  },
  // v8: free notes per study (analysis tab, reports).
  (db) async {
    await db.execute(
      "ALTER TABLE study ADD COLUMN notes TEXT NOT NULL DEFAULT ''",
    );
  },
  // v9: optional groups of studies (e.g. a production line) in a set order.
  (db) async {
    await db.execute('''
      CREATE TABLE study_group (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )''');
    await db.execute(
      'ALTER TABLE study ADD COLUMN group_id INTEGER '
      'REFERENCES study_group(id) ON DELETE SET NULL',
    );
    await db.execute(
      'ALTER TABLE study ADD COLUMN group_position INTEGER NOT NULL DEFAULT 0',
    );
  },
  // v10: wall-clock time of each measurement and archived revisions.
  (db) async {
    await db.execute('ALTER TABLE measurement ADD COLUMN recorded_at INTEGER');
    await db.execute(
      'ALTER TABLE study ADD COLUMN revision INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute('''
      CREATE TABLE revision (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        study_id INTEGER NOT NULL REFERENCES study(id) ON DELETE CASCADE,
        number INTEGER NOT NULL,
        closed_at INTEGER NOT NULL,
        first_recorded_at INTEGER,
        last_recorded_at INTEGER,
        cycle_time_method TEXT,
        notes TEXT NOT NULL DEFAULT ''
      )''');
    // step_id is the id the step had in the study (no foreign key: the step
    // may be deleted later); it links times to steps and revisions to the
    // current steps.
    await db.execute('''
      CREATE TABLE revision_step (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        revision_id INTEGER NOT NULL REFERENCES revision(id) ON DELETE CASCADE,
        step_id INTEGER NOT NULL,
        position INTEGER NOT NULL,
        name TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE revision_measurement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        revision_id INTEGER NOT NULL REFERENCES revision(id) ON DELETE CASCADE,
        cycle INTEGER NOT NULL,
        step_id INTEGER,
        kind TEXT NOT NULL,
        start_us INTEGER NOT NULL,
        end_us INTEGER NOT NULL,
        duration_us INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        recorded_at INTEGER
      )''');
    await db.execute(
      'CREATE INDEX idx_revision_study ON revision(study_id, number)',
    );
  },
  // v11: group members working in parallel with the member before them.
  (db) async {
    await db.execute(
      'ALTER TABLE study ADD COLUMN parallel INTEGER NOT NULL DEFAULT 0',
    );
  },
  // v12: buffer (intermediate storage) before a station of a group.
  (db) async {
    for (final column in [
      'buffer_capacity',
      'buffer_store_us',
      'buffer_retrieve_us',
    ]) {
      await db.execute(
        'ALTER TABLE study ADD COLUMN $column INTEGER NOT NULL DEFAULT 0',
      );
    }
  },
  // v13: conveyor before a station of a group.
  (db) async {
    for (final column in ['conveyor_capacity', 'conveyor_transport_us']) {
      await db.execute(
        'ALTER TABLE study ADD COLUMN $column INTEGER NOT NULL DEFAULT 0',
      );
    }
  },
  // v14: special cycles and planned stops of a machine.
  (db) async {
    await db.execute('''
      CREATE TABLE special_cycle (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        study_id INTEGER NOT NULL REFERENCES study(id) ON DELETE CASCADE,
        name TEXT NOT NULL DEFAULT '',
        kind TEXT NOT NULL,
        interval INTEGER NOT NULL,
        duration_us INTEGER NOT NULL
      )''');
  },
  // v15: loader cells – waiting steps, loaders of a station's machine,
  // parts per loader cycle and number of equal machines.
  (db) async {
    await db.execute(
      'ALTER TABLE step_definition ADD COLUMN waiting INTEGER NOT NULL '
      'DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE study ADD COLUMN cell_loader INTEGER NOT NULL DEFAULT 0',
    );
    for (final column in ['cell_parts', 'cell_machines']) {
      await db.execute(
        'ALTER TABLE study ADD COLUMN $column INTEGER NOT NULL DEFAULT 1',
      );
    }
  },
  // v16: a station of parallel machines can wait for its slowest machine
  // (stored on the station's first member).
  (db) async {
    await db.execute(
      'ALTER TABLE study ADD COLUMN wait_for_slowest INTEGER NOT NULL '
      'DEFAULT 0',
    );
  },
  // v17: nested groups – a group can be an area of a parent group. Studies
  // and areas share one position space in their group.
  (db) async {
    await db.execute(
      'ALTER TABLE study_group ADD COLUMN parent_id INTEGER '
      'REFERENCES study_group(id) ON DELETE SET NULL',
    );
    await db.execute(
      'ALTER TABLE study_group ADD COLUMN parent_position INTEGER NOT NULL '
      'DEFAULT 0',
    );
  },
  // v18: buffer and conveyor before an area in its parent group.
  (db) async {
    for (final column in [
      'buffer_capacity',
      'buffer_store_us',
      'buffer_retrieve_us',
      'conveyor_capacity',
      'conveyor_transport_us',
    ]) {
      await db.execute(
        'ALTER TABLE study_group ADD COLUMN $column INTEGER NOT NULL '
        'DEFAULT 0',
      );
    }
  },
  // v19: station members – a member handles every part of its station
  // (`coupled`) and stands for `member_count` machines or parts per cycle.
  // Replaces the loader cell columns and the station option
  // wait_for_slowest, which stay unused (no back conversion).
  (db) async {
    await db.execute(
      'ALTER TABLE study ADD COLUMN coupled INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE study ADD COLUMN member_count INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      'UPDATE study SET coupled = parallel * cell_loader, '
      'member_count = CASE WHEN parallel * cell_loader = 1 '
      'THEN cell_parts ELSE cell_machines END',
    );
  },
  // v20: optional minimum dwell time of a buffer before a station or an
  // area (0 = none); with one, every part goes through the buffer.
  (db) async {
    for (final table in ['study', 'study_group']) {
      await db.execute(
        'ALTER TABLE $table ADD COLUMN buffer_min_dwell_us INTEGER NOT NULL '
        'DEFAULT 0',
      );
    }
  },
];

/// Thin wrapper around the sqflite [Database] that owns schema migrations.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static int get latestVersion => migrations.length;

  /// Opens (and migrates) the database at [path].
  ///
  /// [version] can be lowered in tests to create an older schema.
  static Future<AppDatabase> open({
    required DatabaseFactory factory,
    required String path,
    int? version,
    bool singleInstance = true,
  }) async {
    final target = version ?? latestVersion;
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: target,
        // Tests open several independent in-memory databases.
        singleInstance: singleInstance,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, v) => _migrate(db, 0, v),
        onUpgrade: (db, from, to) => _migrate(db, from, to),
      ),
    );
    return AppDatabase._(db);
  }

  /// Upgrades an already opened database to the latest schema (tests only).
  static Future<AppDatabase> reopen(
    AppDatabase old, {
    required DatabaseFactory factory,
    required String path,
  }) async {
    await old.close();
    return open(factory: factory, path: path);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var v = from; v < to; v++) {
      await migrations[v](db);
    }
  }

  Future<void> close() => db.close();
}
