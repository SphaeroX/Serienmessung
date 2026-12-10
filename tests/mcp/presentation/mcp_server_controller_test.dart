import 'dart:convert';
import 'dart:io';

import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/core/providers.dart';
import 'package:cyclescope/mcp/data/mcp_http_server.dart';
import 'package:cyclescope/mcp/data/mcp_token_store.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';
import 'package:cyclescope/mcp/platform/screen_awake.dart';
import 'package:cyclescope/mcp/presentation/mcp_server_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

class FakeTokenStore implements McpTokenStore {
  String token = 'tok-1';
  int regenerated = 0;

  @override
  Future<String> load() async => token;

  @override
  Future<String> regenerate() async {
    regenerated++;
    return token = 'tok-${regenerated + 1}';
  }
}

class FakeScreenAwake implements ScreenAwake {
  final calls = <bool>[];

  @override
  Future<void> set(bool on) async => calls.add(on);
}

class FakeServer implements McpRunningServer {
  FakeServer(this.port);

  @override
  final int port;
  bool closed = false;

  @override
  Future<void> close() async => closed = true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeTokenStore tokens;
  late FakeScreenAwake screen;
  late List<({McpServerCore core, String token, int port})> starts;
  late List<FakeServer> servers;
  late Object? startError;
  late String? lanAddress;
  late ProviderContainer container;

  setUp(() async {
    db = await openTestDatabase();
    tokens = FakeTokenStore();
    screen = FakeScreenAwake();
    starts = [];
    servers = [];
    startError = null;
    lanAddress = '192.168.178.23';
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        mcpTokenStoreProvider.overrideWithValue(tokens),
        screenAwakeProvider.overrideWithValue(screen),
        lanAddressFinderProvider.overrideWithValue(() async => lanAddress),
        mcpServerStarterProvider.overrideWithValue(({
          required core,
          required token,
          required port,
        }) async {
          if (startError != null) throw startError!;
          starts.add((core: core, token: token, port: port));
          final server = FakeServer(port);
          servers.add(server);
          return server;
        }),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.db.close();
  });

  McpServerController controller() =>
      container.read(mcpServerControllerProvider.notifier);
  McpServerState state() => container.read(mcpServerControllerProvider);

  test('is off at first', () {
    expect(state().status, McpServerStatus.off);
  });

  test('start runs the server with the stored token, shows URL and '
      'command and keeps the screen on', () async {
    await controller().start();
    expect(starts.single.token, 'tok-1');
    expect(starts.single.port, McpServerController.defaultPort);
    final s = state();
    expect(s.status, McpServerStatus.running);
    expect(
      s.url,
      'http://192.168.178.23:${McpServerController.defaultPort}/mcp',
    );
    expect(s.token, 'tok-1');
    expect(
      s.claudeCommand,
      'claude mcp add --transport http cyclescope '
      'http://192.168.178.23:${McpServerController.defaultPort}/mcp '
      '--header "Authorization: Bearer tok-1"',
    );
    expect(screen.calls, [true]);
  });

  test('the started server creates studies and refreshes the lists', () async {
    await controller().start();
    // Load the list once so an invalidation shows.
    expect(await container.read(studyListProvider.future), isEmpty);
    final answer = await starts.single.core.handle({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'tools/call',
      'params': {
        'name': 'create_study',
        'arguments': {'name': 'Saw', 'mode': 'simple'},
      },
    });
    final result = answer!['result'] as Map<String, dynamic>;
    expect(result['isError'], isFalse, reason: json.encode(result));
    final list = await container.read(studyListProvider.future);
    expect(list.single.study.name, 'Saw');
  });

  test('a second start while running does nothing', () async {
    await controller().start();
    await controller().start();
    expect(starts, hasLength(1));
  });

  test('stop closes the server and lets the screen turn off', () async {
    await controller().start();
    await controller().stop();
    expect(servers.single.closed, isTrue);
    expect(state().status, McpServerStatus.off);
    expect(screen.calls, [true, false]);
  });

  test('without a network address the server does not start', () async {
    lanAddress = null;
    await controller().start();
    expect(starts, isEmpty);
    expect(state().error, McpServerError.noNetwork);
    expect(screen.calls, isEmpty);
  });

  test('a failing bind (port in use) is reported', () async {
    startError = const SocketException('Address already in use');
    await controller().start();
    expect(state().status, McpServerStatus.failed);
    expect(state().error, McpServerError.startFailed);
    expect(state().errorDetails, contains('Address already in use'));
  });

  test('leaving the app stops the server', () async {
    await controller().start();
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await pumpEventQueue();
    expect(servers.single.closed, isTrue);
    expect(state().status, McpServerStatus.off);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  test('a new token restarts a running server with it', () async {
    await controller().start();
    await controller().regenerateToken();
    expect(servers.first.closed, isTrue);
    expect(starts.map((s) => s.token), ['tok-1', 'tok-2']);
    expect(state().token, 'tok-2');
  });

  test('a new token while off only replaces the token', () async {
    await controller().regenerateToken();
    expect(starts, isEmpty);
    expect(tokens.regenerated, 1);
  });
}
