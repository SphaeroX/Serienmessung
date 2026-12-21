import 'dart:convert';

import 'mcp_server_core.dart';

/// A guide an agent reads before a task: the workflow and the judgement the
/// tools' own descriptions do not carry. Markdown; its `##` and `###`
/// headings are the sections `guide_read` gives one at a time. A `##`
/// section with `<!-- read when: … -->` as its first line is left out of a
/// whole read and named under `later`, to be read when its moment comes.
class McpGuide {
  /// Its name in `guide_read`: lower case, words joined by hyphens.
  final String id;
  final String title;

  /// The task it is for, as the index says it: one line.
  final String when;

  /// Guides to read before this one, by id.
  final List<String> withGuides;

  /// Loads the text; called once, when the guide is first read.
  final Future<String> Function() text;

  const McpGuide({
    required this.id,
    required this.title,
    required this.when,
    required this.text,
    this.withGuides = const [],
  });
}

/// A heading as a name means it: lower case, without its number ("steps"
/// for "2. Steps", "by archetype" for "4a. By archetype").
String bareHeading(String heading) => heading
    .toLowerCase()
    .replaceFirst(RegExp(r'^[0-9]+[a-z]?\.\s*'), '')
    .trim();

/// The guides of one server and what an agent has read of them since the
/// server started.
class McpGuideLibrary {
  /// The most characters, as JSON, one `guide_read` answers: an agent's
  /// client may take no more than about 25 000 tokens of an answer.
  static const int defaultReadMost = 60000;

  static final RegExp _id = RegExp(r'^[a-z][a-z0-9]*(-[a-z0-9]+)*$');

  final Map<String, McpGuide> _guides;
  final int readMost;
  final Map<String, Set<String>> _reads = {};
  final Map<String, Future<String>> _loaded = {};
  bool _anyRead = false;

  McpGuideLibrary(List<McpGuide> guides, {this.readMost = defaultReadMost})
    : _guides = {} {
    for (final g in guides) {
      if (!_id.hasMatch(g.id)) {
        throw ArgumentError.value(
          g.id,
          'id',
          'not a guide id: lower case, words joined by hyphens',
        );
      }
      if (_guides.containsKey(g.id)) {
        throw ArgumentError.value(g.id, 'id', 'two guides share this id');
      }
      _guides[g.id] = g;
    }
  }

  /// Every guide, by id.
  List<McpGuide> get guides =>
      _guides.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  McpGuide? byId(String id) => _guides[id];

  /// Whether an agent has read any guide yet.
  bool get anyRead => _anyRead;

  /// The guides something was read of.
  Set<String> get readTopics => _reads.keys.toSet();

  /// Whether [section] of the guide [topic] was read, in a whole read or by
  /// name; [section] with or without its number.
  bool sectionRead(String topic, String section) =>
      _reads[topic]?.contains(bareHeading(section)) ?? false;

  void _markRead(String topic, Iterable<String> headings) {
    _anyRead = true;
    final had = _reads.putIfAbsent(topic, () => {});
    had.addAll(headings.map(bareHeading));
  }

  /// The text as served: line ends as LF, leading HTML comments left out.
  Future<String> _textOf(McpGuide g) => _loaded.putIfAbsent(
    g.id,
    () => g.text().then(
      (t) => t
          .replaceAll('\r\n', '\n')
          .replaceFirst(RegExp(r'^(\s*<!--[\s\S]*?-->\s*)+'), '')
          .trim(),
    ),
  );
}

/// About what a text costs an agent: four characters a token.
int _tokens(String text) =>
    ((text.length / 40).round() * 10).clamp(10, 1 << 30);

final RegExp _readWhen = RegExp(r'^<!--\s*read when:\s*(.+?)\s*-->$');
final RegExp _heading = RegExp(r'^(#{2,3}) (.+)$');

class _Section {
  final String heading;
  final int level;
  final String text;
  final String? when;

  const _Section(this.heading, this.level, this.text, this.when);
}

/// The marker's moment when [lines] (a section, its heading first) carry one
/// as their first line after the heading.
String? _whenOf(List<String> lines) {
  for (final l in lines.skip(1)) {
    if (l.trim().isEmpty) continue;
    return _readWhen.firstMatch(l.trim())?.group(1);
  }
  return null;
}

/// The lines without the marker and the blank lines after it.
List<String> _unmarked(List<String> lines) {
  var at = 1;
  while (at < lines.length && lines[at].trim().isEmpty) {
    at++;
  }
  if (at >= lines.length || !_readWhen.hasMatch(lines[at].trim())) {
    return lines;
  }
  var next = at + 1;
  while (next < lines.length && lines[next].trim().isEmpty) {
    next++;
  }
  return [...lines.sublist(0, at), ...lines.sublist(next)];
}

/// Its `##` and `###` sections, each running to the next heading of its
/// level or above.
List<_Section> _sections(String text) {
  final lines = text.split('\n');
  final heads = <(int, int, String)>[];
  for (var i = 0; i < lines.length; i++) {
    final m = _heading.firstMatch(lines[i]);
    if (m != null) heads.add((i, m.group(1)!.length, m.group(2)!.trim()));
  }
  return [
    for (var k = 0; k < heads.length; k++)
      () {
        final (start, level, heading) = heads[k];
        var end = lines.length;
        for (final n in heads.skip(k + 1)) {
          if (n.$2 <= level) {
            end = n.$1;
            break;
          }
        }
        final own = lines.sublist(start, end);
        return _Section(
          heading,
          level,
          _unmarked(own).join('\n').trim(),
          _whenOf(own),
        );
      }(),
  ];
}

List<int> _topStarts(List<String> lines) => [
  for (var i = 0; i < lines.length; i++)
    if (lines[i].startsWith('## ')) i,
];

/// The text without its marked `##` sections, and those sections with their
/// moments.
(String, List<Map<String, String>>) _deferred(String text) {
  final lines = text.split('\n');
  final starts = _topStarts(lines);
  final kept = lines.sublist(0, starts.isEmpty ? lines.length : starts.first);
  final later = <Map<String, String>>[];
  for (var k = 0; k < starts.length; k++) {
    final own = lines.sublist(
      starts[k],
      k + 1 < starts.length ? starts[k + 1] : lines.length,
    );
    final when = _whenOf(own);
    if (when == null) {
      kept.addAll(own);
    } else {
      later.add({'section': own.first.substring(3).trim(), 'when': when});
    }
  }
  return (kept.join('\n').trim(), later);
}

int _size(Object value) => json.encode(value).length;

/// A guide too long for one answer by itself: its opening and its `##`
/// sections while they fit (the first whatever its size), and the headings
/// of the rest under `sectionsLeft`.
Map<String, dynamic> _headOf(Map<String, dynamic> g, int readMost) {
  final lines = (g['text'] as String).split('\n');
  final starts = _topStarts(lines);
  if (starts.length < 2) return g;
  final blocks = [
    for (var k = 0; k < starts.length; k++)
      (
        lines[starts[k]].substring(3).trim(),
        lines
            .sublist(
              starts[k],
              k + 1 < starts.length ? starts[k + 1] : lines.length,
            )
            .join('\n'),
      ),
  ];
  var text = lines.sublist(0, starts.first).join('\n');
  var taken = 0;
  while (taken < blocks.length &&
      (taken == 0 ||
          _size({...g, 'text': '$text\n${blocks[taken].$2}'}) <= readMost)) {
    text += '\n${blocks[taken++].$2}';
  }
  return {
    ...g,
    'text': text.trim(),
    'sectionsLeft': [for (final b in blocks.skip(taken)) b.$1],
  };
}

/// `guide_read`: the index, one guide or several whole, or one section of
/// one. Every read is recorded in [library].
McpTool buildGuideReadTool(
  McpGuideLibrary library, {
  String appName = 'CycleScope',
}) {
  String known() => [for (final g in library.guides) g.id].join(', ');

  McpGuide named(String id) =>
      library.byId(id) ??
      (throw McpToolException(
        'There is no guide "$id"; the guides are ${known()}.',
        code: McpErrorCode.notFound,
      ));

  _Section sectionNamed(McpGuide g, List<_Section> all, String name) {
    final want = bareHeading(name);
    final exact = all
        .where(
          (s) =>
              bareHeading(s.heading) == want ||
              s.heading.toLowerCase() == name.toLowerCase(),
        )
        .toList();
    if (exact.length == 1) return exact.single;
    final part = exact.isNotEmpty
        ? exact
        : all.where((s) => bareHeading(s.heading).contains(want)).toList();
    if (part.length == 1) return part.single;
    final list = (part.isNotEmpty ? part : all)
        .map((s) => '"${s.heading}"')
        .join(', ');
    throw part.isNotEmpty
        ? McpToolException(
            '"$name" is more than one section; which of $list?',
            code: McpErrorCode.invalidInput,
          )
        : McpToolException(
            'The guide "${g.id}" has no section "$name"; its sections are '
            '$list.',
            code: McpErrorCode.notFound,
          );
  }

  final index = [
    for (final g in library.guides)
      '${g.id} — ${g.when}'
          '${g.withGuides.isEmpty ? '' : ' (read with ${g.withGuides.join(' and ')}, first)'}',
  ].join('; ');
  final kilo = (library.readMost / 1000).round();

  Future<String> run(Map<String, dynamic> a) async {
    final rawTopic = a['topic'];
    final section = a['section'];
    if (section != null && (section is! String || section.isEmpty)) {
      throw const McpToolException(
        'section must be a heading',
        code: McpErrorCode.invalidInput,
      );
    }
    if (rawTopic == null) {
      if (section != null) {
        throw const McpToolException(
          'section needs the topic it is in.',
          code: McpErrorCode.invalidInput,
        );
      }
      return json.encode({
        'guides': [
          for (final g in library.guides)
            await () async {
              final text = await library._textOf(g);
              return {
                'topic': g.id,
                'title': g.title,
                'when': g.when,
                if (g.withGuides.isNotEmpty) 'with': g.withGuides,
                'tokens': _tokens(text),
                'sections': [
                  for (final s in _sections(text))
                    {
                      'heading': s.heading,
                      if (s.level == 3) 'level': 3,
                      'tokens': _tokens(s.text),
                      'when': ?s.when,
                    },
                ],
              };
            }(),
        ],
      });
    }
    final List<String> ids;
    if (rawTopic is String) {
      ids = [rawTopic];
    } else if (rawTopic is List &&
        rawTopic.isNotEmpty &&
        rawTopic.every((t) => t is String)) {
      ids = rawTopic.cast<String>();
    } else {
      throw const McpToolException(
        'topic must be a guide id or a list of them',
        code: McpErrorCode.invalidInput,
      );
    }
    final guides = ids.map(named).toList();

    if (section != null) {
      if (guides.length != 1) {
        throw const McpToolException(
          'section is one section of one guide: give one topic with it.',
          code: McpErrorCode.invalidInput,
        );
      }
      final g = guides.single;
      final s = sectionNamed(g, _sections(await library._textOf(g)), section);
      library._markRead(g.id, _sections(s.text).map((x) => x.heading));
      return json.encode({
        'topic': g.id,
        'section': s.heading,
        'tokens': _tokens(s.text),
        'text': s.text,
      });
    }

    final all = <Map<String, dynamic>>[
      for (final g in guides)
        await () async {
          final (text, later) = _deferred(await library._textOf(g));
          return {
            'topic': g.id,
            'title': g.title,
            'text': text,
            if (later.isNotEmpty) 'later': later,
          };
        }(),
    ];
    if (_size(all.first) > library.readMost) {
      all[0] = _headOf(all.first, library.readMost);
    }
    final left = (all.first['sectionsLeft'] as List<String>?) ?? const [];
    var size = 0;
    var fit = 0;
    while (fit < all.length &&
        (fit == 0 ||
            (left.isEmpty && size + _size(all[fit]) <= library.readMost))) {
      size += _size(all[fit++]);
    }
    final served = all.sublist(0, fit);
    final next = [for (final g in all.skip(fit)) g['topic'] as String];
    for (final g in served) {
      library._markRead(
        g['topic'] as String,
        _sections(g['text'] as String).map((s) => s.heading),
      );
    }
    final missing = {for (final g in guides) ...g.withGuides}
        .where((id) => !ids.contains(id))
        .toList();

    final notes = <String>[
      for (final g in served)
        if (g['later'] case final List<Map<String, String>> later)
          '${g['topic']} keeps '
              '${later.map((l) => '"${l['section']}" (${l['when']})').join(', ')}'
              ' for later: read ${later.length > 1 ? 'each' : 'it'} when that '
              'moment comes, before the step it is for — guide_read { topic: '
              '"${g['topic']}", section: "${later.first['section']}" }.',
      if (left.isNotEmpty)
        '${served.first['topic']} is longer than one answer carries: its '
            '${left.map((h) => '"$h"').join(', ')} '
            '${left.length > 1 ? 'sections are' : 'section is'} left out — '
            'read each when you need it, guide_read { topic: '
            '"${served.first['topic']}", section: "${left.first}" }.',
      if (next.isNotEmpty)
        '${next.join(' and ')} did not fit in this answer: read '
            '${next.length > 1 ? 'them' : 'it'} next — guide_read { topic: '
            '${next.length > 1 ? json.encode(next) : '"${next.single}"'} }.',
      if (missing.isNotEmpty)
        '${missing.join(' and ')} ${missing.length > 1 ? 'are' : 'is'} read '
            'with ${guides.length > 1 ? 'these' : 'this one'}: read '
            '${missing.length > 1 ? 'them' : 'it'} too, unless you have in '
            'this task.',
    ];
    return json.encode({
      'guides': served,
      if (next.isNotEmpty) 'next': next,
      if (missing.isNotEmpty) 'with': missing,
      if (notes.isNotEmpty) 'note': notes.join(' '),
    });
  }

  return McpTool(
    name: 'guide_read',
    description: [
      'How to do a task with $appName: the workflow, the judgement and the '
          'traps the tools’ own descriptions do not carry, written for this '
          'app version. Read the guide for your task, whole, before its '
          'first step, and a section again when you need it.',
      index.isEmpty ? 'This version has no guides.' : 'The guides: $index.',
      'topic: a guide, or several read in order, as many as fit in about '
          '$kilo k characters; the rest are named in next. A guide longer '
          'than that by itself answers its sections in order while they fit '
          'and names the rest in sectionsLeft.',
      'Sections for one moment of the task are not in the whole read: '
          'later names each with when to read it; read it by section then.',
      'section: one section of one guide by its heading (## or ###, with or '
          'without its number). With no topic: the index, each guide with '
          'its sections and what each costs in tokens. Changes nothing.',
    ].join(' '),
    inputSchema: {
      'type': 'object',
      'properties': {
        'topic': {
          'description':
              'A guide by its id, or several to read in order. Leave it out '
              'for the index.',
          'oneOf': [
            {'type': 'string'},
            {
              'type': 'array',
              'items': {'type': 'string'},
              'minItems': 1,
              'maxItems': 8,
            },
          ],
        },
        'section': {
          'type': 'string',
          'minLength': 1,
          'description':
              'One section of the guide by its heading: one a whole read '
              'named in later, when its moment comes, or one to read again. '
              'Only with one topic.',
        },
      },
    },
    run: run,
  );
}

/// [tool] with a reminder: the first successful answer while [section] of
/// the guide [topic] is unread carries a `guide` field that says to read it.
/// Once said, it is not said again.
McpTool withGuideGate(
  McpTool tool,
  McpGuideLibrary library, {
  required String topic,
  required String section,
}) {
  var warned = false;
  return McpTool(
    name: tool.name,
    description: tool.description,
    inputSchema: tool.inputSchema,
    run: (args) async {
      final text = await tool.run(args);
      if (warned || library.sectionRead(topic, section)) return text;
      final answer = json.decode(text);
      if (answer is! Map<String, dynamic>) return text;
      warned = true;
      return const JsonEncoder.withIndent(' ').convert({
        ...answer,
        'guide':
            'The guide section for this step was not read: guide_read { '
            'topic: "$topic", section: "$section" } before the next one.',
      });
    },
  );
}
