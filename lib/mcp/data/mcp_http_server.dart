import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/mcp_server_core.dart';

/// A started server, as far as its owner needs it.
abstract interface class McpRunningServer {
  int get port;
  Future<void> close();
}

/// Streamable HTTP transport for [McpServerCore], reduced to what a local
/// client needs: every JSON-RPC message is one POST to `/mcp` and gets one
/// `application/json` answer. There is no server-sent event stream and no
/// session.
///
/// Every request must carry `Authorization: Bearer <token>`. Requests with an
/// `Origin` header come from a web page and are refused, so a site open in a
/// browser on the same network cannot reach the server.
class McpHttpServer implements McpRunningServer {
  static const String path = '/mcp';
  static const int _maxBodyBytes = 1024 * 1024;

  final HttpServer _server;
  final McpServerCore _core;
  final List<int> _token;
  bool _closed = false;

  McpHttpServer._(this._server, this._core, String token)
    : _token = utf8.encode(token);

  /// Listens on [address] (all IPv4 interfaces by default) and [port]
  /// (0 picks a free one).
  static Future<McpHttpServer> start({
    required McpServerCore core,
    required String token,
    InternetAddress? address,
    int port = 0,
  }) async {
    final http = await HttpServer.bind(
      address ?? InternetAddress.anyIPv4,
      port,
    );
    final server = McpHttpServer._(http, core, token);
    http.listen(server._serve);
    return server;
  }

  @override
  int get port => _server.port;

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _server.close(force: true);
  }

  Future<void> _serve(HttpRequest request) async {
    final response = request.response;
    try {
      if (request.uri.path != path) {
        return await _plain(response, HttpStatus.notFound);
      }
      if (request.headers.value('origin') != null) {
        return await _plain(response, HttpStatus.forbidden);
      }
      if (!_authorized(
        request.headers.value(HttpHeaders.authorizationHeader),
      )) {
        response.headers.set(HttpHeaders.wwwAuthenticateHeader, 'Bearer');
        return await _plain(response, HttpStatus.unauthorized);
      }
      if (request.method != 'POST') {
        response.headers.set(HttpHeaders.allowHeader, 'POST');
        return await _plain(response, HttpStatus.methodNotAllowed);
      }

      final bytes = <int>[];
      await for (final chunk in request) {
        bytes.addAll(chunk);
        if (bytes.length > _maxBodyBytes) {
          return await _plain(response, HttpStatus.requestEntityTooLarge);
        }
      }

      final Object? message;
      try {
        message = json.decode(utf8.decode(bytes));
      } on FormatException {
        return await _json(response, HttpStatus.badRequest, {
          'jsonrpc': '2.0',
          'id': null,
          'error': {'code': -32700, 'message': 'Parse error'},
        });
      }

      final answer = await _core.handle(message);
      if (answer == null) {
        return await _plain(response, HttpStatus.accepted);
      }
      return await _json(response, HttpStatus.ok, answer);
    } catch (_) {
      try {
        await _plain(response, HttpStatus.internalServerError);
      } catch (_) {}
    }
  }

  bool _authorized(String? header) {
    const prefix = 'Bearer ';
    if (header == null || !header.startsWith(prefix)) return false;
    final given = utf8.encode(header.substring(prefix.length).trim());
    // Compare in constant time so the token cannot be guessed byte by byte.
    var diff = given.length ^ _token.length;
    for (var i = 0; i < _token.length; i++) {
      diff |= _token[i] ^ (i < given.length ? given[i] : 0);
    }
    return diff == 0;
  }

  static Future<void> _plain(HttpResponse response, int status) async {
    response.statusCode = status;
    await response.close();
  }

  static Future<void> _json(
    HttpResponse response,
    int status,
    Object body,
  ) async {
    response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..add(utf8.encode(json.encode(body)));
    await response.close();
  }
}
