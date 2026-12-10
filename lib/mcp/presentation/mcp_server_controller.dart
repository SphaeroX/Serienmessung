import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../data/cyclescope_mcp_tools.dart';
import '../data/lan_address.dart';
import '../data/mcp_http_server.dart';
import '../data/mcp_token_store.dart';
import '../domain/mcp_server_core.dart';
import '../platform/screen_awake.dart';

typedef McpServerStarter = Future<McpRunningServer> Function({
  required McpServerCore core,
  required String token,
  required int port,
});

final mcpTokenStoreProvider = Provider<McpTokenStore>(
  (ref) => McpTokenStore(ref.watch(databaseProvider)),
);

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => WakelockScreenAwake(),
);

final lanAddressFinderProvider = Provider<Future<String?> Function()>(
  (ref) => findLanAddress,
);

final mcpServerStarterProvider = Provider<McpServerStarter>(
  (ref) =>
      ({required core, required token, required port}) =>
          McpHttpServer.start(core: core, token: token, port: port),
);

final mcpServerControllerProvider =
    NotifierProvider<McpServerController, McpServerState>(
      McpServerController.new,
    );

enum McpServerStatus { off, starting, running, failed }

enum McpServerError { noNetwork, startFailed }

class McpServerState {
  const McpServerState._(
    this.status, {
    this.url,
    this.token,
    this.error,
    this.errorDetails,
  });

  const McpServerState.off() : this._(McpServerStatus.off);

  const McpServerState.starting() : this._(McpServerStatus.starting);

  const McpServerState.running({required String url, required String token})
    : this._(McpServerStatus.running, url: url, token: token);

  const McpServerState.failed(McpServerError error, [String? details])
    : this._(McpServerStatus.failed, error: error, errorDetails: details);

  final McpServerStatus status;
  final String? url;
  final String? token;
  final McpServerError? error;
  final String? errorDetails;

  /// Command that registers the server in Claude Code on a computer.
  String? get claudeCommand => url == null || token == null
      ? null
      : 'claude mcp add --transport http ${McpServerController.serverName} '
            '$url --header "Authorization: Bearer $token"';
}

/// Runs the local MCP server while the user wants it and the app is in the
/// foreground. Leaving the app (or locking the screen) stops it; while it
/// runs the screen is kept on so that does not happen by accident.
class McpServerController extends Notifier<McpServerState> {
  static const int defaultPort = 8765;
  static const String serverName = 'cyclescope';
  static const String _serverVersion = '1';

  McpRunningServer? _server;

  /// Increases with every start and stop, so a start that finishes after a
  /// stop closes its server again.
  int _generation = 0;

  @override
  McpServerState build() {
    final screen = ref.read(screenAwakeProvider);
    final lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        if (s == AppLifecycleState.paused || s == AppLifecycleState.detached) {
          stop();
        }
      },
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _generation++;
      final server = _server;
      _server = null;
      if (server != null) {
        server.close();
        screen.set(false);
      }
    });
    return const McpServerState.off();
  }

  Future<void> start() async {
    if (state.status == McpServerStatus.running ||
        state.status == McpServerStatus.starting) {
      return;
    }
    final generation = ++_generation;
    state = const McpServerState.starting();

    final address = await ref.read(lanAddressFinderProvider)();
    if (generation != _generation) return;
    if (address == null) {
      state = const McpServerState.failed(McpServerError.noNetwork);
      return;
    }
    final token = await ref.read(mcpTokenStoreProvider).load();
    if (generation != _generation) return;

    final McpRunningServer server;
    try {
      server = await ref.read(mcpServerStarterProvider)(
        core: _buildCore(),
        token: token,
        port: defaultPort,
      );
    } catch (e) {
      if (generation == _generation) {
        state = McpServerState.failed(McpServerError.startFailed, '$e');
      }
      return;
    }
    if (generation != _generation) {
      await server.close();
      return;
    }
    _server = server;
    await ref.read(screenAwakeProvider).set(true);
    state = McpServerState.running(
      url: 'http://$address:${server.port}/mcp',
      token: token,
    );
  }

  Future<void> stop() async {
    _generation++;
    final server = _server;
    _server = null;
    state = const McpServerState.off();
    if (server != null) {
      await server.close();
      await ref.read(screenAwakeProvider).set(false);
    }
  }

  /// Replaces the access token; clients must be set up again.
  Future<void> regenerateToken() async {
    final wasRunning = state.status == McpServerStatus.running;
    if (wasRunning) await stop();
    await ref.read(mcpTokenStoreProvider).regenerate();
    if (wasRunning) await start();
  }

  McpServerCore _buildCore() => McpServerCore(
    serverName: serverName,
    serverVersion: _serverVersion,
    instructions: cycleScopeMcpInstructions,
    tools: buildCycleScopeMcpTools(
      studies: ref.read(studyRepositoryProvider),
      groups: ref.read(groupRepositoryProvider),
      runStates: ref.read(runStateRepositoryProvider),
      now: ref.read(wallClockProvider),
      onDataChanged: () async => ref
        ..invalidate(studyListProvider)
        ..invalidate(groupListProvider),
    ),
  );
}
