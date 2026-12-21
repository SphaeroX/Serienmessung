import 'dart:convert';

import 'package:cyclescope/mcp/domain/mcp_batch.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> ran;
  late McpTool batch;

  McpTool tool(
    String name,
    Future<String> Function(Map<String, dynamic>) run,
  ) => McpTool(
    name: name,
    description: name,
    inputSchema: const {'type': 'object'},
    run: (args) {
      ran.add(name);
      return run(args);
    },
  );

  setUp(() {
    ran = [];
    batch = buildBatchTool('cyclescope_batch', [
      tool('add', (a) async => json.encode({'sum': a['x'] + a['y']})),
      tool('text', (_) async => 'plain words'),
      tool(
        'missing',
        (_) async => throw const McpToolException(
          'No study with id 9',
          code: McpErrorCode.notFound,
        ),
      ),
      tool('bare', (_) async => throw const McpToolException('no code')),
      tool('crash', (_) async => throw StateError('boom')),
    ]);
  });

  Future<Map<String, dynamic>> run(
    List<Map<String, dynamic>> calls, {
    bool? continueOnError,
  }) => batch
      .run({'calls': calls, 'continueOnError': ?continueOnError})
      .then((t) => json.decode(t) as Map<String, dynamic>);

  Future<McpToolException> refusal(Map<String, dynamic> args) async {
    try {
      await batch.run(args);
    } on McpToolException catch (e) {
      return e;
    }
    fail('batch did not refuse $args');
  }

  test('has a name, a description and an object schema', () {
    expect(batch.name, 'cyclescope_batch');
    expect(batch.description, isNotEmpty);
    expect(batch.inputSchema['type'], 'object');
    expect(batch.inputSchema['required'], ['calls']);
  });

  test('runs the calls in order and gives each result', () async {
    final answer = await run([
      {
        'tool': 'add',
        'arguments': {'x': 1, 'y': 2},
      },
      {'tool': 'text'},
    ]);
    expect(ran, ['add', 'text']);
    expect(answer['results'], [
      {
        'tool': 'add',
        'ok': true,
        'result': {'sum': 3},
      },
      {'tool': 'text', 'ok': true, 'result': 'plain words'},
    ]);
    expect(answer.containsKey('skipped'), isFalse);
  });

  test(
    'stops at the first refused call and counts the calls skipped',
    () async {
      final answer = await run([
        {'tool': 'missing'},
        {'tool': 'text'},
        {'tool': 'text'},
      ]);
      expect(ran, ['missing']);
      expect(answer['results'], [
        {
          'tool': 'missing',
          'ok': false,
          'error': {'code': 'not_found', 'message': 'No study with id 9'},
        },
      ]);
      expect(answer['skipped'], 2);
    },
  );

  test('goes on after a refusal with continueOnError', () async {
    final answer = await run([
      {'tool': 'missing'},
      {'tool': 'text'},
    ], continueOnError: true);
    expect(ran, ['missing', 'text']);
    expect([for (final r in answer['results'] as List) r['ok']], [false, true]);
  });

  test('a refusal without a code is invalid_input, a crash internal', () async {
    final answer = await run([
      {'tool': 'bare'},
      {'tool': 'crash'},
    ], continueOnError: true);
    final errors = [
      for (final r in answer['results'] as List) (r as Map)['error'] as Map,
    ];
    expect(errors[0], {'code': 'invalid_input', 'message': 'no code'});
    expect(errors[1]['code'], 'internal');
    expect(errors[1]['message'], contains('boom'));
  });

  test('an unknown tool is a refused call that names the tools', () async {
    final answer = await run([
      {'tool': 'nope'},
    ]);
    final error = ((answer['results'] as List).single as Map)['error'] as Map;
    expect(error['code'], 'invalid_input');
    expect(error['message'], contains('add'));
  });

  test('a batch inside a batch is a refused call', () async {
    final answer = await run([
      {
        'tool': 'cyclescope_batch',
        'arguments': {'calls': <Object>[]},
      },
    ]);
    expect(
      (((answer['results'] as List).single as Map)['error'] as Map)['code'],
      'invalid_input',
    );
  });

  test('refuses calls that are not a list of {tool, arguments}', () async {
    expect((await refusal({'calls': 3})).code, McpErrorCode.invalidInput);
    expect(
      (await refusal({
        'calls': [
          {'arguments': {}},
        ],
      })).code,
      McpErrorCode.invalidInput,
    );
    expect(
      (await refusal({
        'calls': [
          {'tool': 'add', 'arguments': 3},
        ],
      })).code,
      McpErrorCode.invalidInput,
    );
    expect(
      (await refusal({
        'calls': [
          for (var i = 0; i <= maxBatchCalls; i++) {'tool': 'text'},
        ],
      })).code,
      McpErrorCode.invalidInput,
    );
    expect(ran, isEmpty);
  });
}
