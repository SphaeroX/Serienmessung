import 'dart:convert';

import 'package:cyclescope/mcp/data/cyclescope_guides.dart';
import 'package:cyclescope/mcp/domain/mcp_guides.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late McpGuideLibrary library;

  setUp(() => library = cycleScopeGuideLibrary());

  Future<Map<String, dynamic>> read(Map<String, dynamic> args) =>
      buildGuideReadTool(library)
          .run(args)
          .then((t) => json.decode(t) as Map<String, dynamic>);

  test('the app has the studies and lines guides', () {
    expect([for (final g in library.guides) g.id], ['lines', 'studies']);
    expect(library.byId('lines')!.withGuides, ['studies']);
  });

  test('every guide loads from the assets and reads whole', () async {
    for (final g in library.guides) {
      final answer = await read({'topic': g.id});
      final guide = (answer['guides'] as List).single as Map;
      expect(guide['text'], startsWith('# '), reason: g.id);
      expect(guide['text'], isNot(contains('<!--')), reason: g.id);
    }
  });

  test('the lines guide keeps buffers and conveyors for later', () async {
    final answer = await read({'topic': 'lines'});
    final guide = (answer['guides'] as List).single as Map;
    expect(
      [for (final l in guide['later'] as List) l['section']],
      ['3. Buffers and conveyors'],
    );
  });

  test('every guide gate names a section that exists', () async {
    expect(cycleScopeGuideGates.keys, {
      'set_steps',
      'change_study_mode',
      'set_station',
      'set_buffer',
      'set_conveyor',
    });
    for (final MapEntry(key: tool, value: (topic, section))
        in cycleScopeGuideGates.entries) {
      final answer = await read({'topic': topic, 'section': section});
      expect(answer['text'], isNotEmpty, reason: tool);
    }
  });
}
