import 'dart:convert';

/// Why a tool did not do what it was asked: the code an agent branches on.
/// The codes are part of the contract the server instructions name:
///
/// - `invalid_input`: the arguments do not fit, or name something that
///   cannot be used where it is named
/// - `not_found`: a study, group or guide named does not exist
/// - `invalid_state`: the call does not apply to the data as it stands
///   (a study that is recording, a study in no group)
/// - `needs_confirmation`: the call would destroy data; ask the user, then
///   call again with the confirming argument
/// - `unavailable`: only the app itself can do it (video studies)
/// - `internal`: a fault of the app's own
enum McpErrorCode {
  invalidInput('invalid_input'),
  notFound('not_found'),
  invalidState('invalid_state'),
  needsConfirmation('needs_confirmation'),
  unavailable('unavailable'),
  internal('internal');

  const McpErrorCode(this.wire);

  /// The name on the wire.
  final String wire;
}

/// A tool failure the model should read: becomes a tool result with
/// `isError: true`. With a [code] its text is
/// `{"error": {"code": ..., "message": ...}}`, without one the bare
/// [message].
class McpToolException implements Exception {
  final String message;
  final McpErrorCode? code;

  const McpToolException(this.message, {this.code});

  /// The text the model reads.
  String get text => code == null
      ? message
      : json.encode({
          'error': {'code': code!.wire, 'message': message},
        });

  @override
  String toString() => message;
}

/// One tool the MCP server offers.
class McpTool {
  final String name;
  final String description;

  /// JSON Schema of the arguments.
  final Map<String, dynamic> inputSchema;

  /// Runs the tool and returns the text for the model.
  final Future<String> Function(Map<String, dynamic> arguments) run;

  const McpTool({
    required this.name,
    required this.description,
    required this.inputSchema,
    required this.run,
  });
}

/// The transport-independent part of a Model Context Protocol server: answers
/// decoded JSON-RPC messages. Supports `initialize`, `ping`, `tools/list` and
/// `tools/call`; notifications are accepted and get no answer.
class McpServerCore {
  /// Newest first.
  static const List<String> supportedVersions = [
    '2025-06-18',
    '2025-03-26',
    '2024-11-05',
  ];

  static const int _invalidRequest = -32600;
  static const int _methodNotFound = -32601;
  static const int _invalidParams = -32602;

  final String serverName;
  final String serverVersion;
  final String? instructions;
  final Map<String, McpTool> _tools;

  McpServerCore({
    required this.serverName,
    required this.serverVersion,
    required List<McpTool> tools,
    this.instructions,
  }) : _tools = {for (final t in tools) t.name: t};

  /// Answers one message. Returns null for notifications.
  Future<Map<String, dynamic>?> handle(Object? message) async {
    if (message is! Map<String, dynamic> ||
        message['jsonrpc'] != '2.0' ||
        message['method'] is! String) {
      final id = message is Map<String, dynamic> ? message['id'] : null;
      return _error(id, _invalidRequest, 'Invalid request');
    }
    final method = message['method'] as String;
    if (!message.containsKey('id')) return null;
    final id = message['id'];
    final params = message['params'] is Map<String, dynamic>
        ? message['params'] as Map<String, dynamic>
        : const <String, dynamic>{};

    switch (method) {
      case 'initialize':
        final asked = params['protocolVersion'];
        return _result(id, {
          'protocolVersion': supportedVersions.contains(asked)
              ? asked
              : supportedVersions.first,
          'capabilities': {'tools': <String, dynamic>{}},
          'serverInfo': {'name': serverName, 'version': serverVersion},
          'instructions': ?instructions,
        });
      case 'ping':
        return _result(id, <String, dynamic>{});
      case 'tools/list':
        return _result(id, {
          'tools': [
            for (final t in _tools.values)
              {
                'name': t.name,
                'description': t.description,
                'inputSchema': t.inputSchema,
              },
          ],
        });
      case 'tools/call':
        final tool = _tools[params['name']];
        if (tool == null) {
          return _error(id, _invalidParams, 'Unknown tool: ${params['name']}');
        }
        final args = params['arguments'] is Map<String, dynamic>
            ? params['arguments'] as Map<String, dynamic>
            : <String, dynamic>{};
        try {
          return _result(id, _toolResult(await tool.run(args), false));
        } on McpToolException catch (e) {
          return _result(id, _toolResult(e.text, true));
        } catch (e) {
          final error = McpToolException(
            'Unexpected error: $e',
            code: McpErrorCode.internal,
          );
          return _result(id, _toolResult(error.text, true));
        }
      default:
        return _error(id, _methodNotFound, 'Method not found: $method');
    }
  }

  static Map<String, dynamic> _toolResult(String text, bool isError) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': isError,
  };

  static Map<String, dynamic> _result(Object? id, Object result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  static Map<String, dynamic> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };
}
