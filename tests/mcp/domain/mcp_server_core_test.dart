import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';

void main() {
  late List<Map<String, dynamic>> calls;
  late McpServerCore core;

  setUp(() {
    calls = [];
    core = McpServerCore(
      serverName: 'sensor-widgets',
      serverVersion: '1.2.0',
      instructions: 'Manage widgets.',
      tools: [
        McpTool(
          name: 'echo',
          description: 'Echoes the text.',
          inputSchema: const {
            'type': 'object',
            'properties': {
              'text': {'type': 'string'},
            },
            'required': ['text'],
          },
          run: (args) async {
            calls.add(args);
            return 'echo: ${args['text']}';
          },
        ),
        McpTool(
          name: 'fails',
          description: 'Always fails.',
          inputSchema: const {'type': 'object'},
          run: (_) async => throw const McpToolException('nope'),
        ),
        McpTool(
          name: 'crashes',
          description: 'Throws an unexpected error.',
          inputSchema: const {'type': 'object'},
          run: (_) async => throw StateError('boom'),
        ),
      ],
    );
  });

  Map<String, dynamic> request(String method, [Map<String, dynamic>? params]) =>
      {'jsonrpc': '2.0', 'id': 7, 'method': method, 'params': ?params};

  test('initialize answers with server info, tools capability and the '
      'protocol version the client asked for when it is supported', () async {
    final response = await core.handle(
      request('initialize', {
        'protocolVersion': '2025-03-26',
        'capabilities': <String, dynamic>{},
        'clientInfo': {'name': 'claude-code', 'version': '2'},
      }),
    );

    expect(response!['jsonrpc'], '2.0');
    expect(response['id'], 7);
    final result = response['result'] as Map<String, dynamic>;
    expect(result['protocolVersion'], '2025-03-26');
    expect(result['serverInfo'], {
      'name': 'sensor-widgets',
      'version': '1.2.0',
    });
    expect(result['capabilities'], {'tools': <String, dynamic>{}});
    expect(result['instructions'], 'Manage widgets.');
  });

  test('initialize falls back to the newest supported protocol version '
      'for an unknown one', () async {
    final response = await core.handle(
      request('initialize', {'protocolVersion': '1999-01-01'}),
    );
    final result = response!['result'] as Map<String, dynamic>;
    expect(result['protocolVersion'], McpServerCore.supportedVersions.first);
  });

  test('notifications get no response', () async {
    final response = await core.handle({
      'jsonrpc': '2.0',
      'method': 'notifications/initialized',
    });
    expect(response, isNull);
  });

  test('ping answers with an empty result', () async {
    final response = await core.handle(request('ping'));
    expect(response!['result'], <String, dynamic>{});
  });

  test('tools/list lists name, description and input schema', () async {
    final response = await core.handle(request('tools/list'));
    final tools =
        (response!['result'] as Map<String, dynamic>)['tools'] as List<dynamic>;
    expect(tools, hasLength(3));
    expect(tools.first, {
      'name': 'echo',
      'description': 'Echoes the text.',
      'inputSchema': {
        'type': 'object',
        'properties': {
          'text': {'type': 'string'},
        },
        'required': ['text'],
      },
    });
  });

  test('tools/call runs the tool and returns its text', () async {
    final response = await core.handle(
      request('tools/call', {
        'name': 'echo',
        'arguments': {'text': 'hi'},
      }),
    );
    expect(calls, [
      {'text': 'hi'},
    ]);
    expect(response!['result'], {
      'content': [
        {'type': 'text', 'text': 'echo: hi'},
      ],
      'isError': false,
    });
  });

  test('tools/call without arguments passes an empty map', () async {
    await core.handle(request('tools/call', {'name': 'echo'}));
    expect(calls, [<String, dynamic>{}]);
  });

  test(
    'a tool error is a tool result with isError, not a protocol error',
    () async {
      final response = await core.handle(
        request('tools/call', {'name': 'fails'}),
      );
      expect(response!['result'], {
        'content': [
          {'type': 'text', 'text': 'nope'},
        ],
        'isError': true,
      });
    },
  );

  test('an unexpected exception also becomes a tool error', () async {
    final response = await core.handle(
      request('tools/call', {'name': 'crashes'}),
    );
    final result = response!['result'] as Map<String, dynamic>;
    expect(result['isError'], isTrue);
    expect(
      ((result['content'] as List).single as Map)['text'],
      contains('boom'),
    );
  });

  test('an unknown tool is an invalid params error', () async {
    final response = await core.handle(
      request('tools/call', {'name': 'missing'}),
    );
    expect((response!['error'] as Map)['code'], -32602);
  });

  test('an unknown method is a method not found error', () async {
    final response = await core.handle(request('resources/list'));
    expect(response!['id'], 7);
    expect((response['error'] as Map)['code'], -32601);
  });

  test(
    'a message that is not a JSON-RPC request is an invalid request',
    () async {
      final response = await core.handle(<String, dynamic>{'hello': 1});
      expect(response!['id'], isNull);
      expect((response['error'] as Map)['code'], -32600);

      final notAMap = await core.handle([1, 2]);
      expect((notAMap!['error'] as Map)['code'], -32600);
    },
  );
  group('error codes', () {
    Future<Map<String, dynamic>> errorOf(McpTool tool) async {
      final coded = McpServerCore(
        serverName: 'x',
        serverVersion: '1',
        tools: [tool],
      );
      final response = await coded.handle(
        request('tools/call', {'name': tool.name}),
      );
      final result = response!['result'] as Map<String, dynamic>;
      expect(result['isError'], isTrue);
      final text = ((result['content'] as List).single as Map)['text'];
      return json.decode(text as String) as Map<String, dynamic>;
    }

    test('a tool error with a code answers {error: {code, message}}', () async {
      final error = await errorOf(
        McpTool(
          name: 'missing_widget',
          description: 'Fails with a code.',
          inputSchema: const {'type': 'object'},
          run: (_) async => throw const McpToolException(
            'No widget with id 3',
            code: McpErrorCode.notFound,
          ),
        ),
      );
      expect(error, {
        'error': {'code': 'not_found', 'message': 'No widget with id 3'},
      });
    });

    test('an unexpected exception answers the code internal', () async {
      final error = await errorOf(
        McpTool(
          name: 'crashes',
          description: 'Throws.',
          inputSchema: const {'type': 'object'},
          run: (_) async => throw StateError('boom'),
        ),
      );
      expect((error['error'] as Map)['code'], 'internal');
      expect((error['error'] as Map)['message'], contains('boom'));
    });

    test('every code has its snake_case wire name', () {
      expect(
        {for (final c in McpErrorCode.values) c.wire},
        {
          'invalid_input',
          'not_found',
          'invalid_state',
          'needs_confirmation',
          'unavailable',
          'internal',
        },
      );
    });
  });
}
