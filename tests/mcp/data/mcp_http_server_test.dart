import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:cyclescope/mcp/data/mcp_http_server.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';

void main() {
  const token = 'secret-token';
  late McpHttpServer server;
  late HttpClient client;

  setUp(() async {
    // flutter_test replaces HttpClient with a fake that answers 400; this
    // test talks to a real socket on the loopback interface.
    HttpOverrides.global = null;
    final core = McpServerCore(
      serverName: 'test',
      serverVersion: '1',
      tools: [
        McpTool(
          name: 'echo',
          description: 'Echo',
          inputSchema: const {'type': 'object'},
          run: (args) async => '${args['text']}',
        ),
      ],
    );
    server = await McpHttpServer.start(
      core: core,
      token: token,
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    client = HttpClient();
  });

  tearDown(() async {
    client.close(force: true);
    await server.close();
  });

  Future<HttpClientResponse> send(
    String method, {
    String path = '/mcp',
    Object? body,
    String? bearer = token,
    Map<String, String> headers = const {},
  }) async {
    final request = await client.open(
      method,
      InternetAddress.loopbackIPv4.address,
      server.port,
      path,
    );
    if (bearer != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
    }
    headers.forEach(request.headers.set);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(body is String ? body : json.encode(body));
    }
    return request.close();
  }

  Future<String> text(HttpClientResponse r) => r.transform(utf8.decoder).join();

  const ping = {'jsonrpc': '2.0', 'id': 1, 'method': 'ping'};

  test('answers a request with JSON', () async {
    final response = await send('POST', body: ping);
    expect(response.statusCode, 200);
    expect(response.headers.contentType?.mimeType, 'application/json');
    expect(json.decode(await text(response)), {
      'jsonrpc': '2.0',
      'id': 1,
      'result': <String, dynamic>{},
    });
  });

  test('keeps non-ASCII text intact', () async {
    final response = await send(
      'POST',
      body: {
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/call',
        'params': {
          'name': 'echo',
          'arguments': {'text': 'Wohnzimmer 21 °C'},
        },
      },
    );
    final decoded = json.decode(await text(response)) as Map<String, dynamic>;
    final content = (decoded['result'] as Map)['content'] as List;
    expect((content.single as Map)['text'], 'Wohnzimmer 21 °C');
  });

  test('accepts a notification with 202 and no body', () async {
    final response = await send(
      'POST',
      body: {'jsonrpc': '2.0', 'method': 'notifications/initialized'},
    );
    expect(response.statusCode, 202);
    expect(await text(response), isEmpty);
  });

  test('rejects a missing or wrong token with 401', () async {
    final missing = await send('POST', body: ping, bearer: null);
    expect(missing.statusCode, 401);
    await text(missing);

    final wrong = await send('POST', body: ping, bearer: 'guess');
    expect(wrong.statusCode, 401);
    await text(wrong);
  });

  test('rejects requests from web pages (Origin header) with 403', () async {
    final response = await send(
      'POST',
      body: ping,
      headers: {'Origin': 'http://evil.example'},
    );
    expect(response.statusCode, 403);
    await text(response);
  });

  test('only serves /mcp', () async {
    final response = await send('POST', path: '/other', body: ping);
    expect(response.statusCode, 404);
    await text(response);
  });

  test('GET (server-sent events stream) is not offered: 405', () async {
    final response = await send('GET');
    expect(response.statusCode, 405);
    expect(response.headers.value('allow'), 'POST');
    await text(response);
  });

  test('a body that is not JSON is a parse error', () async {
    final response = await send('POST', body: '{not json');
    expect(response.statusCode, 400);
    final decoded = json.decode(await text(response)) as Map<String, dynamic>;
    expect((decoded['error'] as Map)['code'], -32700);
  });

  test('close stops accepting connections', () async {
    final port = server.port;
    await server.close();
    await expectLater(
      client.post(InternetAddress.loopbackIPv4.address, port, '/mcp'),
      throwsA(isA<SocketException>()),
    );
    // Second close is harmless (tearDown calls it again).
    await server.close();
  });
}
