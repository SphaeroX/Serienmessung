import 'dart:convert';

import 'package:cyclescope/mcp/domain/mcp_guides.dart';
import 'package:cyclescope/mcp/domain/mcp_server_core.dart';
import 'package:flutter_test/flutter_test.dart';

const _setup = '''
<!-- licence comment -->

# Setting up a study

Opening line.

## 1. Modes

Pick the mode by the task.

### Simple

A stopwatch.

### Time study

Steps in order.

## 2. Steps

<!-- read when: before the first set_steps -->

Name steps by their end point.

## 3. Checking

Read get_study.
''';

McpGuide _guide(String id, String text, {List<String> withGuides = const []}) =>
    McpGuide(
      id: id,
      title: 'Title of $id',
      when: 'When you do $id.',
      withGuides: withGuides,
      text: () async => text,
    );

void main() {
  late McpGuideLibrary library;
  late McpTool read;

  setUp(() {
    library = McpGuideLibrary([
      _guide('studies', _setup),
      _guide('lines', '# Lines\n\n## Stations\n\nOne station.\n'),
    ]);
    read = buildGuideReadTool(library);
  });

  Future<Map<String, dynamic>> call([Map<String, dynamic> args = const {}]) =>
      read.run(args).then((t) => json.decode(t) as Map<String, dynamic>);

  Future<McpToolException> refusal(Map<String, dynamic> args) async {
    try {
      await read.run(args);
    } on McpToolException catch (e) {
      return e;
    }
    fail('guide_read did not refuse $args');
  }

  group('library', () {
    test('lists the guides by id', () {
      expect([for (final g in library.guides) g.id], ['lines', 'studies']);
      expect(library.byId('lines')!.title, 'Title of lines');
      expect(library.byId('nope'), isNull);
    });

    test('refuses an id that is not lower case words joined by hyphens', () {
      expect(
        () => McpGuideLibrary([_guide('Line Setup', '')]),
        throwsArgumentError,
      );
    });

    test('refuses two guides with one id', () {
      expect(
        () => McpGuideLibrary([_guide('a', ''), _guide('a', '')]),
        throwsArgumentError,
      );
    });

    test('a bare heading has no number and is lower case', () {
      expect(bareHeading('2. Steps'), 'steps');
      expect(bareHeading('4a. By Archetype'), 'by archetype');
      expect(bareHeading('Simple'), 'simple');
    });

    test('nothing is read at the start', () {
      expect(library.anyRead, isFalse);
      expect(library.sectionRead('studies', 'Modes'), isFalse);
    });
  });

  group('guide_read', () {
    test('is read-only and its description lists the guides', () {
      expect(read.name, 'guide_read');
      expect(read.description, contains('lines — When you do lines.'));
      expect(read.description, contains('studies — When you do studies.'));
      expect(read.inputSchema['type'], 'object');
    });

    test('without a topic gives the index with sections and tokens, and '
        'records no read', () async {
      final index = await call();
      final guides = index['guides'] as List;
      expect([for (final g in guides) g['topic']], ['lines', 'studies']);
      final studies = guides[1] as Map<String, dynamic>;
      expect(studies['title'], 'Title of studies');
      expect(studies['when'], 'When you do studies.');
      expect(studies['tokens'], greaterThanOrEqualTo(10));
      final sections = studies['sections'] as List;
      expect(
        [for (final s in sections) s['heading']],
        ['1. Modes', 'Simple', 'Time study', '2. Steps', '3. Checking'],
      );
      expect((sections[1] as Map)['level'], 3);
      expect((sections[0] as Map).containsKey('level'), isFalse);
      expect((sections[3] as Map)['when'], 'before the first set_steps');
      expect(library.anyRead, isFalse);
    });

    test('a whole read leaves out the sections kept for later and names '
        'them', () async {
      final answer = await call({'topic': 'studies'});
      final guide = (answer['guides'] as List).single as Map<String, dynamic>;
      expect(guide['topic'], 'studies');
      final text = guide['text'] as String;
      expect(text, startsWith('# Setting up a study'));
      expect(text, isNot(contains('licence')));
      expect(text, contains('## 1. Modes'));
      expect(text, contains('## 3. Checking'));
      expect(text, isNot(contains('end point')));
      expect(guide['later'], [
        {'section': '2. Steps', 'when': 'before the first set_steps'},
      ]);
      expect(answer['note'], contains('section: "2. Steps"'));
    });

    test(
      'a whole read records its sections, not the ones kept for later',
      () async {
        await call({'topic': 'studies'});
        expect(library.anyRead, isTrue);
        expect(library.readTopics, {'studies'});
        expect(library.sectionRead('studies', 'Modes'), isTrue);
        expect(library.sectionRead('studies', 'Time study'), isTrue);
        expect(library.sectionRead('studies', '2. Steps'), isFalse);
      },
    );

    test('a section is read by its heading without its number', () async {
      final answer = await call({'topic': 'studies', 'section': 'steps'});
      expect(answer['topic'], 'studies');
      expect(answer['section'], '2. Steps');
      expect(answer['text'], contains('end point'));
      expect(answer['text'], isNot(contains('read when')));
      expect(library.sectionRead('studies', 'Steps'), isTrue);
      expect(library.sectionRead('studies', 'Modes'), isFalse);
    });

    test('a ## section read records its ### parts too', () async {
      await call({'topic': 'studies', 'section': 'Modes'});
      expect(library.sectionRead('studies', 'Simple'), isTrue);
    });

    test('a ### part is read alone', () async {
      final answer = await call({'topic': 'studies', 'section': 'simple'});
      expect(answer['text'], '### Simple\n\nA stopwatch.');
    });

    test('refuses an unknown guide and names the guides', () async {
      final e = await refusal({'topic': 'nope'});
      expect(e.code, McpErrorCode.notFound);
      expect(e.message, contains('lines, studies'));
    });

    test('refuses an unknown section and names the sections', () async {
      final e = await refusal({'topic': 'studies', 'section': 'Cycles'});
      expect(e.code, McpErrorCode.notFound);
      expect(e.message, contains('"2. Steps"'));
    });

    test('refuses a section name that matches several sections', () async {
      final e = await refusal({'topic': 'studies', 'section': 'i'});
      expect(e.code, McpErrorCode.invalidInput);
    });

    test('refuses a section without one topic', () async {
      expect(
        (await refusal({'section': 'Modes'})).code,
        McpErrorCode.invalidInput,
      );
      expect(
        (await refusal({
          'topic': ['studies', 'lines'],
          'section': 'Modes',
        })).code,
        McpErrorCode.invalidInput,
      );
    });

    test('reads several guides in order', () async {
      final answer = await call({
        'topic': ['lines', 'studies'],
      });
      expect(
        [for (final g in answer['guides'] as List) g['topic']],
        ['lines', 'studies'],
      );
      expect(answer.containsKey('next'), isFalse);
    });

    test('names the guides that do not fit in one answer in next', () async {
      library = McpGuideLibrary([
        _guide('a', '# A\n\n${'x' * 300}'),
        _guide('b', '# B\n\n${'y' * 300}'),
      ], readMost: 500);
      read = buildGuideReadTool(library);
      final answer = await call({
        'topic': ['a', 'b'],
      });
      expect([for (final g in answer['guides'] as List) g['topic']], ['a']);
      expect(answer['next'], ['b']);
      expect(answer['note'], contains('guide_read { topic: "b" }'));
      expect(library.readTopics, {'a'});
    });

    test('cuts a guide too long by itself to the sections that fit', () async {
      library = McpGuideLibrary([
        _guide(
          'long',
          '# Long\n\n## One\n\n${'a' * 200}\n\n## Two\n\n${'b' * 200}\n\n'
              '## Three\n\n${'c' * 200}',
        ),
      ], readMost: 500);
      read = buildGuideReadTool(library);
      final answer = await call({'topic': 'long'});
      final guide = (answer['guides'] as List).single as Map<String, dynamic>;
      expect(guide['text'], contains('## One'));
      expect(guide['text'], isNot(contains('## Three')));
      expect(guide['sectionsLeft'], contains('Three'));
      expect(answer['note'], contains('section: "'));
      expect(library.sectionRead('long', 'Three'), isFalse);
    });

    test('names the guides a guide is read with', () async {
      library = McpGuideLibrary([
        _guide('studies', _setup),
        _guide('lines', '# Lines', withGuides: ['studies']),
      ]);
      read = buildGuideReadTool(library);
      final answer = await call({'topic': 'lines'});
      expect(answer['with'], ['studies']);
      expect(answer['note'], contains('studies'));
      expect(read.description, contains('read with studies, first'));
    });

    test('a guide with CRLF line ends reads like one with LF', () async {
      library = McpGuideLibrary([
        _guide('crlf', '# C\r\n\r\n## Part\r\n\r\nText.\r\n'),
      ]);
      read = buildGuideReadTool(library);
      final answer = await call({'topic': 'crlf', 'section': 'Part'});
      expect(answer['text'], '## Part\n\nText.');
    });
  });

  group('guide gate', () {
    late int runs;

    McpTool tool(Object answer) => McpTool(
      name: 'set_buffer',
      description: 'Sets a buffer.',
      inputSchema: const {'type': 'object'},
      run: (_) async {
        runs++;
        return json.encode(answer);
      },
    );

    setUp(() => runs = 0);

    test(
      'the first answer while the section is unread says to read it',
      () async {
        final gated = withGuideGate(
          tool({'ok': true}),
          library,
          topic: 'studies',
          section: '2. Steps',
        );
        expect(gated.name, 'set_buffer');
        expect(gated.description, 'Sets a buffer.');
        final first = json.decode(await gated.run({})) as Map;
        expect(first['ok'], isTrue);
        expect(
          first['guide'],
          contains('guide_read { topic: "studies", section: "2. Steps" }'),
        );
        final second = json.decode(await gated.run({})) as Map;
        expect(second.containsKey('guide'), isFalse);
        expect(runs, 2);
      },
    );

    test('says nothing once the section was read', () async {
      await call({'topic': 'studies', 'section': 'Steps'});
      final gated = withGuideGate(
        tool({'ok': true}),
        library,
        topic: 'studies',
        section: '2. Steps',
      );
      final answer = json.decode(await gated.run({})) as Map;
      expect(answer.containsKey('guide'), isFalse);
    });

    test('leaves an answer that is no object as it is', () async {
      final gated = withGuideGate(
        tool([1, 2]),
        library,
        topic: 'studies',
        section: 'Steps',
      );
      expect(json.decode(await gated.run({})), [1, 2]);
    });

    test(
      'a refused call says nothing and keeps the hint for the next',
      () async {
        var refuse = true;
        final gated = withGuideGate(
          McpTool(
            name: 't',
            description: 'd',
            inputSchema: const {'type': 'object'},
            run: (_) async {
              if (refuse) throw const McpToolException('no');
              return '{}';
            },
          ),
          library,
          topic: 'studies',
          section: 'Steps',
        );
        await expectLater(gated.run({}), throwsA(isA<McpToolException>()));
        refuse = false;
        expect((json.decode(await gated.run({})) as Map)['guide'], isNotNull);
      },
    );
  });
}
