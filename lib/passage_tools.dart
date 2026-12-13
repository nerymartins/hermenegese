import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'inflate.dart';
import 'run_isolated.dart';
import 'book_names.dart';
import 'greek_transliteration.dart';
import 'library.dart';
import 'script_typography.dart';
import 'word_matching.dart';

const gospelParallels = {
  'João Batista': 'Mateus 3:1-12; Marcos 1:1-8; Lucas 3:1-18; João 1:19-28',
  'Batismo de Jesus':
      'Mateus 3:13-17; Marcos 1:9-11; Lucas 3:21-22; João 1:29-34',
  'Tentação': 'Mateus 4:1-11; Marcos 1:12-13; Lucas 4:1-13',
  'Bem-aventuranças': 'Mateus 5:1-12; Lucas 6:20-23',
  'Oração do Senhor': 'Mateus 6:9-13; Lucas 11:1-4',
  'Parábola do semeador': 'Mateus 13:1-9; Marcos 4:1-9; Lucas 8:4-8',
  'Jesus acalma a tempestade': 'Mateus 8:23-27; Marcos 4:35-41; Lucas 8:22-25',
  'Alimentação dos cinco mil':
      'Mateus 14:13-21; Marcos 6:30-44; Lucas 9:10-17; João 6:1-15',
  'Transfiguração': 'Mateus 17:1-8; Marcos 9:2-8; Lucas 9:28-36',
  'Entrada em Jerusalém':
      'Mateus 21:1-11; Marcos 11:1-11; Lucas 19:28-40; João 12:12-19',
  'A última ceia': 'Mateus 26:17-30; Marcos 14:12-26; Lucas 22:7-23',
  'Prisão de Jesus':
      'Mateus 26:47-56; Marcos 14:43-52; Lucas 22:47-53; João 18:1-11',
  'Crucificação':
      'Mateus 27:32-56; Marcos 15:21-41; Lucas 23:26-49; João 19:16-37',
  'Sepultamento':
      'Mateus 27:57-61; Marcos 15:42-47; Lucas 23:50-56; João 19:38-42',
  'Túmulo vazio': 'Mateus 28:1-10; Marcos 16:1-8; Lucas 24:1-12; João 20:1-18',
};

class SynopsisDialog extends StatefulWidget {
  const SynopsisDialog({
    super.key,
    required this.library,
    required this.initialEdition,
  });

  final Library library;
  final String initialEdition;

  @override
  State<SynopsisDialog> createState() => _SynopsisDialogState();
}

class _SynopsisDialogState extends State<SynopsisDialog> {
  late String edition = widget.initialEdition;
  String? preset = gospelParallels.keys.first;
  late final TextEditingController passages = TextEditingController(
    text: gospelParallels[preset],
  );
  late List<String> citations = readCitations();

  List<String> readCitations() => passages.text
      .split(';')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .take(4)
      .toList();

  @override
  void dispose() {
    passages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = widget.library;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: SizedBox(
          width: 1120,
          height: 650,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sinopse dos Evangelhos',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: edition,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Edição'),
                    items: [
                      for (final name in library.editions.keys)
                        DropdownMenuItem(
                          value: name,
                          child: Text(name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (name) => setState(() => edition = name!),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey(preset),
                    initialValue: preset ?? '',
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Passagens paralelas',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Personalizar'),
                      ),
                      for (final name in gospelParallels.keys)
                        DropdownMenuItem(value: name, child: Text(name)),
                    ],
                    onChanged: (name) => setState(() {
                      preset = name == '' ? null : name;
                      if (name != '') {
                        passages.text = gospelParallels[name]!;
                        citations = readCitations();
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passages,
                    decoration: const InputDecoration(
                      labelText: 'Até quatro referências separadas por ponto e vírgula',
                      hintText: 'Mateus 3:13-17; Marcos 1:9-11',
                    ),
                    onSubmitted: (_) => setState(() {
                      preset = null;
                      citations = readCitations();
                    }),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() {
                        preset = null;
                        citations = readCitations();
                      }),
                      child: const Text('Comparar passagens'),
                    ),
                  ),
                  SizedBox(
                    height: 340,
                    child: LayoutBuilder(
                      builder: (context, dimensions) => SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final citation in citations)
                              SizedBox(
                                width: (dimensions.maxWidth / citations.length)
                                    .clamp(230.0, 1120.0),
                                child: Card(
                                  child: ListView(
                                    padding: const EdgeInsets.all(12),
                                    children: [
                                      Text(
                                        citation,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      if (library.passage(edition, citation)
                                          case final verses)
                                        if (verses.isEmpty)
                                          const Text(
                                            'Passagem indisponível nesta edição.',
                                          )
                                        else
                                          for (final verse in verses)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: originalScriptSelectable(
                                                '${verse.address?.group(3)}  ${verse.text}',
                                                textDirection:
                                                    library.rightToLeft
                                                        .contains(edition)
                                                    ? TextDirection.rtl
                                                    : TextDirection.ltr,
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<(String, List<List<String>>)> loadInterlinear(String citation) async {
  final separator = citation.lastIndexOf(' ');
  if (separator == -1) return ('', <List<String>>[]);
  final code = usfmBookCode(citation.substring(0, separator));
  if (code == null) return ('', <List<String>>[]);
  final address = citation.substring(separator + 1);
  final path = 'assets/interlinear/pt/$code.json.gz';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  if (!assets.listAssets().contains(path)) return ('', <List<String>>[]);
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  return runIsolated(() {
    final verses =
        jsonDecode(utf8.decode(gunzipBytes(bytes))) as Map<String, dynamic>;
    final verse = verses[address] as List?;
    if (verse == null) return ('', <List<String>>[]);
    return (
      verse[0] as String,
      [for (final row in verse[1] as List) List<String>.from(row as List)],
    );
  });
}

class InterlinearPanel extends StatefulWidget {
  const InterlinearPanel({
    super.key,
    required this.citation,
    this.hebrew,
    this.transliteratedHebrew,
  });

  final String citation;
  final Verse? hebrew, transliteratedHebrew;

  @override
  State<InterlinearPanel> createState() => _InterlinearPanelState();
}

class _InterlinearPanelState extends State<InterlinearPanel> {
  late final loading = loadInterlinear(widget.citation);
  late final hebrewRoman = {
    if (widget.hebrew != null && widget.transliteratedHebrew != null)
      for (final link in alignHebrewTransliteration(
        widget.transliteratedHebrew!,
        widget.hebrew!,
      ))
        normalize(link.word.form): widget.transliteratedHebrew!.text.substring(
          link.start,
          link.end,
        ),
  };

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<(String, List<List<String>>)>(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return const Text('Falha ao carregar os dados interlineares.');
      final data = snapshot.data;
      if (data == null) return const Center(child: CircularProgressIndicator());
      final (text, rows) = data;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.citation),
          const Text(
            'Bíblia Livre · alinhamento da Bíblia Interlinear (BLIVRE)',
          ),
          if (text.isNotEmpty) SelectableText(text),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const Text('Não há palavras alinhadas para esta referência.'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final row in rows)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SelectableText(
                          row[0],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        originalScriptSelectable(
                          row[1],
                          style: const TextStyle(fontSize: 18),
                        ),
                        if (row[2].startsWith('G'))
                          SelectableText(transliterateGreek(row[1]))
                        else if (hebrewRoman[normalize(row[1])]
                            case final roman?)
                          SelectableText(roman),
                        if (row[2].isNotEmpty) SelectableText(row[2]),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

({Set<int> left, Set<int> right}) differences(
  List<String> left,
  List<String> right,
) {
  final a = left.map(normalize).toList();
  final b = right.map(normalize).toList();
  final lengths = List.generate(
    a.length + 1,
    (_) => List.filled(b.length + 1, 0),
  );
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      if (a[i] == b[j]) {
        lengths[i][j] = 1 + lengths[i + 1][j + 1];
      } else {
        final skipLeft = lengths[i + 1][j];
        final skipRight = lengths[i][j + 1];
        lengths[i][j] = skipLeft > skipRight ? skipLeft : skipRight;
      }
    }
  }
  final leftChanged = {for (var i = 0; i < a.length; i++) i};
  final rightChanged = {for (var j = 0; j < b.length; j++) j};
  var i = 0;
  var j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      leftChanged.remove(i++);
      rightChanged.remove(j++);
    } else if (lengths[i + 1][j] >= lengths[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return (left: leftChanged, right: rightChanged);
}

void showGreekVariants(
  BuildContext context,
  Verse verse,
  Map<String, Verse> readings,
) {
  final entries = readings.entries.toList();
  final first = entries.first.value.text.split(RegExp(r'\s+'));
  final second = entries.last.value.text.split(RegExp(r'\s+'));
  final changes = differences(first, second);
  final style = Theme.of(context).textTheme.bodyLarge;
  Widget reading(String edition, List<String> parts, Set<int> changed) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(edition, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText.rich(
              originalScriptTypography(
                TextSpan(
                  style: style,
                  children: [
                    for (var i = 0; i < parts.length; i++)
                      TextSpan(
                        text: '${parts[i]} ',
                        style: changed.contains(i)
                            ? const TextStyle(
                                backgroundColor: Color(0xffffe1a3),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text('Variantes entre edições · ${verse.reference}'),
      content: SizedBox(
        width: 650,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O realce marca diferenças de palavras ou pontuação entre as duas edições.',
            ),
            const SizedBox(height: 10),
            reading(entries.first.key, first, changes.left),
            reading(entries.last.key, second, changes.right),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}
