import 'dart:convert';

import 'mcp_server_core.dart';

/// The most calls one batch runs.
const int maxBatchCalls = 50;

/// A tool [name] that runs several of [tools] in one call, in order. Each
/// result is `{tool, ok: true, result}` or `{tool, ok: false, error: {code,
/// message}}`; the batch stops at the first refused call unless
/// `continueOnError` is true, and counts the calls it did not run in
/// `skipped`.
McpTool buildBatchTool(String name, List<McpTool> tools) {
  final byName = {for (final t in tools) t.name: t};

  McpToolException invalid(String message) =>
      McpToolException(message, code: McpErrorCode.invalidInput);

  Map<String, dynamic> refused(String tool, McpErrorCode code, String text) => {
    'tool': tool,
    'ok': false,
    'error': {'code': code.wire, 'message': text},
  };

  Future<String> run(Map<String, dynamic> a) async {
    final raw = a['calls'];
    if (raw is! List) {
      throw invalid('calls must be a list of {tool, arguments}');
    }
    if (raw.length > maxBatchCalls) {
      throw invalid('A batch runs at most $maxBatchCalls calls.');
    }
    final calls = <(String, Map<String, dynamic>)>[];
    for (final c in raw) {
      if (c is! Map || c['tool'] is! String) {
        throw invalid('Each call needs tool, the name of a tool.');
      }
      final args = c['arguments'] ?? <String, dynamic>{};
      if (args is! Map<String, dynamic>) {
        throw invalid('arguments of ${c['tool']} must be an object.');
      }
      calls.add((c['tool'] as String, args));
    }
    final goOn = a['continueOnError'] == true;

    final results = <Map<String, dynamic>>[];
    for (final (toolName, args) in calls) {
      Map<String, dynamic> result;
      final tool = byName[toolName];
      if (toolName == name) {
        result = refused(
          toolName,
          McpErrorCode.invalidInput,
          'A batch cannot run a batch.',
        );
      } else if (tool == null) {
        result = refused(
          toolName,
          McpErrorCode.invalidInput,
          'There is no tool "$toolName"; the tools are '
          '${byName.keys.join(', ')}.',
        );
      } else {
        try {
          final text = await tool.run(args);
          Object? value;
          try {
            value = json.decode(text);
          } on FormatException {
            value = text;
          }
          result = {'tool': toolName, 'ok': true, 'result': value};
        } on McpToolException catch (e) {
          result = refused(
            toolName,
            e.code ?? McpErrorCode.invalidInput,
            e.message,
          );
        } catch (e) {
          result = refused(
            toolName,
            McpErrorCode.internal,
            'Unexpected error: $e',
          );
        }
      }
      results.add(result);
      if (result['ok'] == false && !goOn) break;
    }
    final skipped = calls.length - results.length;
    return const JsonEncoder.withIndent(' ')
        .convert({'results': results, if (skipped > 0) 'skipped': skipped});
  }

  return McpTool(
    name: name,
    description:
        'Runs several tools in one call, in order: calls is a list of '
        '{tool, arguments}. Each result is {tool, ok: true, result} or '
        '{tool, ok: false, error: {code, message}}. Stops at the first '
        'refused call (skipped counts the calls not run) unless '
        'continueOnError is true. At most $maxBatchCalls calls; a batch '
        'cannot run a batch. Use it for many similar steps, such as '
        'creating every machine of a line.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'calls': {
          'type': 'array',
          'maxItems': maxBatchCalls,
          'items': {
            'type': 'object',
            'properties': {
              'tool': {'type': 'string'},
              'arguments': {'type': 'object'},
            },
            'required': ['tool'],
          },
        },
        'continueOnError': {
          'type': 'boolean',
          'description': 'Run the remaining calls after a refused one.',
        },
      },
      'required': ['calls'],
    },
    run: run,
  );
}
