import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'inflate.dart';
import 'run_isolated.dart';
import 'library.dart';
import 'script_typography.dart';

const commentaryEditions = {
  'jfb': 'Jamieson, Fausset e Brown (1871) · inglês · versificação KJV',
  'henry': 'Matthew Henry (1706–1721) · inglês · versificação KJV',
};

Future<List<String>> loadCommentary(
  Verse verse, {
  String? citation,
  String edition = 'jfb',
}) async {
  final dir = edition == 'henry'
      ? 'assets/reference_mhenry'
      : 'assets/reference';
  final path = '$dir/${verse.book}.json.gz';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  if (!assets.listAssets().contains(path)) return [];
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final address = (citation ?? verse.reference).split(' ').last;
  return runIsolated(() {
    final decoded =
        jsonDecode(utf8.decode(gunzipBytes(bytes))) as Map<String, dynamic>;
    final index = (decoded['index'] as Map)[address] as int?;
    if (index == null) return <String>[];
    return ((decoded['text'] as List)[index] as String).split('\n\n');
  });
}

class CommentaryPanel extends StatefulWidget {
  const CommentaryPanel({super.key, required this.verse, this.citation});

  final Verse verse;
  final String? citation;

  @override
  State<CommentaryPanel> createState() => _CommentaryPanelState();
}

class _CommentaryPanelState extends State<CommentaryPanel> {
  String edition = 'jfb';
  late Future<List<String>> paragraphs;

  @override
  void initState() {
    super.initState();
    paragraphs = _load();
  }

  Future<List<String>> _load() =>
      loadCommentary(widget.verse, citation: widget.citation, edition: edition);

  String query = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.citation ?? widget.verse.reference),
      DropdownButton<String>(
        value: edition,
        isExpanded: true,
        items: [
          for (final entry in commentaryEditions.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              edition = value;
              paragraphs = _load();
            });
          }
        },
      ),
      const SizedBox(height: 12),
      TextField(
        decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
        onChanged: (value) => setState(() => query = normalize(value)),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<String>>(
        future: paragraphs,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar o comentário.');
          final body = snapshot.data;
          if (body == null)
            return const Center(child: CircularProgressIndicator());
          final shown = query.isEmpty
              ? body
              : body
                    .where((paragraph) => normalize(paragraph).contains(query))
                    .toList();
          if (shown.isEmpty) return const Text('Nenhum parágrafo disponível.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final paragraph in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SelectableText(
                    paragraph,
                    style: const TextStyle(height: 1.5),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

void showUserManual(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _ManualReader(),
);

typedef _ManualSection = ({int level, String title, List<String> paragraphs});

List<_ManualSection> _manualSections(String text) {
  final body = text
      .split(RegExp(r'^## Executar e compilar\s*$', multiLine: true))
      .first;
  final sections = <_ManualSection>[];
  var section = (level: 1, title: 'Introdução', paragraphs: <String>[]);
  sections.add(section);
  var buffer = <String>[];
  var code = false;
  void flush() {
    if (buffer.isEmpty) return;
    if (buffer.first.startsWith('|')) {
      section.paragraphs.addAll(
        buffer
            .skip(2)
            .map(
              (row) => _manualPlainText(
                row
                    .trim()
                    .replaceFirst(RegExp(r'^\|'), '')
                    .replaceFirst(RegExp(r'\|$'), '')
                    .replaceFirst(RegExp(r'\s+\|\s+'), ' · ')
                    .trim(),
              ),
            ),
      );
    } else {
      section.paragraphs.add(_manualPlainText(buffer.join('\n')));
    }
    buffer = [];
  }

  for (final line in body.split('\n')) {
    if (line.startsWith('\x60\x60\x60')) code = !code;
    final heading = code ? null : RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(line);
    if (heading != null) {
      flush();
      if (heading[1]!.length == 1) continue;
      section = (
        level: heading[1]!.length,
        title: _manualPlainText(heading[2]!),
        paragraphs: [],
      );
      sections.add(section);
    } else if (line.trim().isEmpty && !code) {
      flush();
    } else {
      buffer.add(line);
    }
  }
  flush();
  return sections;
}

class _ManualReader extends StatefulWidget {
  const _ManualReader();

  @override
  State<_ManualReader> createState() => _ManualReaderState();
}

class _ManualReaderState extends State<_ManualReader> {
  late final loading = rootBundle.loadString('README.md').then(_manualSections);
  final anchors = <int, GlobalKey>{};
  final filter = TextEditingController();
  String query = '';
  bool showIndex = true;

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  void goTo(int section) {
    filter.clear();
    setState(() {
      query = '';
      showIndex = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (anchors[section]?.currentContext case final target?) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 230),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Manual de uso'),
    content: SizedBox(
      width: 850,
      height: 560,
      child: FutureBuilder<List<_ManualSection>>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar o manual.');
          final sections = snapshot.data;
          if (sections == null)
            return const Center(child: CircularProgressIndicator());
          final reader = SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (number, section) in sections.indexed)
                  if (query.isEmpty ||
                      normalize(section.title).contains(query) ||
                      section.paragraphs.any(
                        (text) => normalize(text).contains(query),
                      ))
                    Padding(
                      key: anchors.putIfAbsent(number, GlobalKey.new),
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            section.title,
                            style: section.level <= 2
                                ? Theme.of(context).textTheme.titleLarge
                                : Theme.of(context).textTheme.titleMedium,
                          ),
                          for (final text in section.paragraphs)
                            if (query.isEmpty ||
                                normalize(section.title).contains(query) ||
                                normalize(text).contains(query))
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SelectableText(
                                  text,
                                  style: const TextStyle(height: 1.45),
                                ),
                              ),
                        ],
                      ),
                    ),
              ],
            ),
          );
          return Column(
            children: [
              TextField(
                controller: filter,
                decoration: const InputDecoration(
                  labelText: 'Buscar no manual',
                ),
                onChanged: (value) => setState(() => query = normalize(value)),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 610;
                    final index = ListView(
                      children: [
                        for (final (number, section) in sections.indexed)
                          Semantics(
                            button: true,
                            onTap: () => goTo(number),
                            child: GestureDetector(
                              onDoubleTap: () => goTo(number),
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.only(
                                  left: section.level > 2 ? 24 : 8,
                                  right: 6,
                                ),
                                title: Text(
                                  section.title,
                                  style: TextStyle(
                                    fontWeight: section.level <= 2
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                                onTap: wide ? null : () => goTo(number),
                              ),
                            ),
                          ),
                      ],
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 235,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Índice'),
                                Expanded(child: index),
                              ],
                            ),
                          ),
                          const VerticalDivider(width: 20),
                          Expanded(child: reader),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextButton(
                          onPressed: () =>
                              setState(() => showIndex = !showIndex),
                          child: Text(
                            showIndex ? 'Ocultar índice' : 'Mostrar índice',
                          ),
                        ),
                        if (showIndex) Expanded(child: index),
                        Expanded(flex: 2, child: reader),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}

String _manualPlainText(String value) => value
    .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (match) => match[1]!)
    .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
    .replaceAll('**', '')
    .replaceAll(RegExp(r'^`{3}\w*$', multiLine: true), '')
    .replaceAll('`', '');

class GrammarPanel extends StatefulWidget {
  const GrammarPanel({super.key});

  @override
  State<GrammarPanel> createState() => _GrammarPanelState();
}

class _GrammarPanelState extends State<GrammarPanel> {
  late final paragraphs = rootBundle
      .loadString('assets/reference/greek-grammar.txt')
      .then((text) => text.split('\n\n'));
  String query = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Greek in a Nutshell',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const Text('James Strong (1876) · gramática grega em inglês'),
      const SizedBox(height: 12),
      TextField(
        decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
        onChanged: (value) => setState(() => query = normalize(value)),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<String>>(
        future: paragraphs,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar a gramática.');
          final body = snapshot.data;
          if (body == null)
            return const Center(child: CircularProgressIndicator());
          final entries = body
              .where(
                (paragraph) =>
                    query.isEmpty || normalize(paragraph).contains(query),
              )
              .toList();
          if (entries.isEmpty)
            return const Text('Nenhum parágrafo encontrado.');
          return originalScriptSelectable(
            entries.join('\n\n'),
            style: const TextStyle(height: 1.5),
          );
        },
      ),
    ],
  );
}

class ReferenceReader extends StatefulWidget {
  const ReferenceReader({
    super.key,
    required this.title,
    required this.source,
    required this.paragraphs,
  });

  final String title, source;
  final Future<List<String>> paragraphs;

  @override
  State<ReferenceReader> createState() => _ReferenceReaderState();
}

class _ReferenceReaderState extends State<ReferenceReader> {
  String query = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 680,
      height: 515,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.source),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
            onChanged: (value) => setState(() => query = normalize(value)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<String>>(
              future: widget.paragraphs,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Text('Falha ao carregar a obra.');
                final body = snapshot.data;
                if (body == null)
                  return const Center(child: CircularProgressIndicator());
                final shown = query.isEmpty
                    ? body
                    : body
                          .where(
                            (paragraph) => normalize(paragraph).contains(query),
                          )
                          .toList();
                if (shown.isEmpty)
                  return const Text('Nenhum parágrafo disponível.');
                return ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: originalScriptSelectable(
                      shown[index],
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}
