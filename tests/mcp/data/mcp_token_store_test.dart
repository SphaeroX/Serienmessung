import 'dart:math';

import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/mcp/data/mcp_token_store.dart';
import 'package:cyclescope/settings/data/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() async => db = await openTestDatabase());
  tearDown(() => db.db.close());

  test('creates a random token once and keeps it', () async {
    final first = await McpTokenStore(db, random: Random(1)).load();
    expect(first, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    // A new store (app restart) reads the same token.
    expect(await McpTokenStore(db, random: Random(2)).load(), first);
  });

  test('regenerate replaces the stored token', () async {
    final store = McpTokenStore(db, random: Random(1));
    final first = await store.load();
    final second = await store.regenerate();
    expect(second, isNot(first));
    expect(await McpTokenStore(db).load(), second);
  });

  test('the token does not disturb the app settings', () async {
    await McpTokenStore(db).load();
    final settings = await SettingsRepository(db).load();
    expect(settings.staleDays, 10);
  });
}
