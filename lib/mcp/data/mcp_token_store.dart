import 'dart:convert';
import 'dart:math';

import '../../core/database.dart';

/// The secret clients send as `Authorization: Bearer <token>` to the local
/// MCP server. Created once and kept in the app's private database (table
/// `settings`, key [key]; settings are not part of backups), so a client set
/// up once keeps working after the app restarts.
class McpTokenStore {
  McpTokenStore(this._db, {Random? random})
    : _random = random ?? Random.secure();

  static const String key = 'mcpToken';

  final AppDatabase _db;
  final Random _random;

  Future<String> load() async {
    final rows = await _db.db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
    );
    final stored = rows.isEmpty ? null : rows.first['value'] as String?;
    if (stored != null && stored.isNotEmpty) return stored;
    return regenerate();
  }

  /// Replaces the token; clients set up with the old one stop working.
  Future<String> regenerate() async {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = base64Url.encode(bytes).replaceAll('=', '');
    await _db.db.rawInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      [key, token],
    );
    return token;
  }
}
