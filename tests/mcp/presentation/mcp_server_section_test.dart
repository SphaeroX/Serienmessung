import 'package:cyclescope/core/database.dart';
import 'package:cyclescope/core/providers.dart';
import 'package:cyclescope/mcp/data/mcp_http_server.dart';
import 'package:cyclescope/mcp/data/mcp_token_store.dart';
import 'package:cyclescope/mcp/platform/screen_awake.dart';
import 'package:cyclescope/mcp/presentation/mcp_server_controller.dart';
import 'package:cyclescope/mcp/presentation/mcp_server_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

class _Tokens implements McpTokenStore {
  String token = 'tok-1';

  @override
  Future<String> load() async => token;

  @override
  Future<String> regenerate() async => token = 'tok-2';
}

class _Screen implements ScreenAwake {
  @override
  Future<void> set(bool on) async {}
}

class _Server implements McpRunningServer {
  @override
  int get port => McpServerController.defaultPort;

  @override
  Future<void> close() async {}
}

void main() {
  late AppDatabase db;
  late List<String> shared;
  late String? clipboard;

  setUp(() async {
    db = await openTestDatabase();
    shared = [];
    clipboard = null;
  });

  tearDown(() => db.db.close());

  Future<void> pump(WidgetTester tester, {String? address = '10.0.0.7'}) async {
    usePhoneSize(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          mcpTokenStoreProvider.overrideWithValue(_Tokens()),
          screenAwakeProvider.overrideWithValue(_Screen()),
          lanAddressFinderProvider.overrideWithValue(() async => address),
          mcpServerStarterProvider.overrideWithValue(
            ({required core, required token, required port}) async => _Server(),
          ),
          mcpTextSharerProvider.overrideWithValue(
            (text) async => shared.add(text),
          ),
        ],
        child: localizedApp(
          const Scaffold(
            body: SingleChildScrollView(child: McpServerSection()),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  const url = 'http://10.0.0.7:8765/mcp';

  testWidgets('off: only the switch with its hint', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('mcp_server_switch')), findsOneWidget);
    expect(find.text('Local MCP server'), findsOneWidget);
    expect(find.byKey(const Key('mcp_copy_command_tile')), findsNothing);
  });

  testWidgets('on: shows the address, copies and shares the command and '
      'the token', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mcp_server_switch')));
    await settle(tester);
    expect(find.text(url), findsOneWidget);

    const command =
        'claude mcp add --transport http cyclescope $url '
        '--header "Authorization: Bearer tok-1"';
    await tester.tap(find.byKey(const Key('mcp_copy_command_tile')));
    await settle(tester);
    expect(clipboard, command);

    await tester.tap(find.byKey(const Key('mcp_share_tile')));
    await settle(tester);
    expect(shared.single, contains(command));
    expect(shared.single, contains(url));
    expect(shared.single, contains('tok-1'));

    await tester.tap(find.byKey(const Key('mcp_copy_token_tile')));
    await settle(tester);
    expect(clipboard, 'tok-1');
  });

  testWidgets('a new token after confirmation', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mcp_server_switch')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('mcp_new_token_tile')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('mcp_new_token_confirm_btn')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('mcp_copy_token_tile')));
    await settle(tester);
    expect(clipboard, 'tok-2');
  });

  testWidgets('without a network the error is shown', (tester) async {
    await pump(tester, address: null);
    await tester.tap(find.byKey(const Key('mcp_server_switch')));
    await settle(tester);
    expect(find.byKey(const Key('mcp_error_text')), findsOneWidget);
  });
}
