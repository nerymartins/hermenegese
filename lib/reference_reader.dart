import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';

Future<List<String>> loadCommentary(Verse verse, {String? citation}) async {
  final path = 'assets/reference/${verse.book}.json.gz';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  if (!assets.listAssets().contains(path)) return [];
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final address = (citation ?? verse.reference).split(' ').last;
  return Isolate.run(() {
    final decoded =
        jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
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
  late final paragraphs = loadCommentary(
    widget.verse,
    citation: widget.citation,
  );
  String query = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.citation ?? widget.verse.reference),
      const Text(
        'Jamieson, Fausset e Brown (1871) · inglês · versificação KJV',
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

void showUserManual(BuildContext context) {
  final paragraphs = rootBundle.loadString('README.md').then((text) {
    final body = text
        .split(RegExp(r'^## Executar e compilar\s*$', multiLine: true))
        .first;
    return [
      for (final block in body.trim().split(RegExp(r'\n\s*\n')))
        if (block.startsWith('|'))
          for (final row in block.split('\n').skip(2))
            if (row.startsWith('|'))
              _manualPlainText(
                row
                    .split(RegExp(r'\s+\|\s+|^\|\s+|\s+\|$'))
                    .where((cell) => cell.trim().isNotEmpty)
                    .map((cell) => cell.trim())
                    .join(' · '),
              )
            else
              _manualPlainText(row)
        else
          _manualPlainText(block),
    ];
  });
  showDialog<void>(
    context: context,
    builder: (context) => ReferenceReader(
      title: 'Manual de uso',
      source: 'Scripture Forge · consulta offline',
      paragraphs: paragraphs,
    ),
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
          return SelectableText(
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
                    child: SelectableText(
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
