import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';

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
                                              child: SelectableText(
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

Future<List<List<String>>> loadInterlinear(Verse verse) async {
  final address = verse.reference.split(' ').last;
  final path = 'assets/interlinear/${verse.book}.json.gz';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  if (!assets.listAssets().contains(path)) return [];
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  return Isolate.run(() {
    final chapters =
        jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
    return [
      for (final row in (chapters[address] as List?) ?? [])
        List<String>.from(row as List),
    ];
  });
}

class InterlinearPanel extends StatefulWidget {
  const InterlinearPanel({super.key, required this.verse});

  final Verse verse;

  @override
  State<InterlinearPanel> createState() => _InterlinearPanelState();
}

class _InterlinearPanelState extends State<InterlinearPanel> {
  late final loading = loadInterlinear(widget.verse);

  @override
  Widget build(BuildContext context) => FutureBuilder<List<List<String>>>(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Text('Falha ao carregar os dados interlineares.');
      }
      final rows = snapshot.data;
      if (rows == null) return const Center(child: CircularProgressIndicator());
      if (rows.isEmpty) {
        return const Text(
          'Não há alinhamento para esta referência na Berean Bible.',
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.verse.reference),
          const Text('Berean Bible · ordem do inglês e numeração Berean'),
          const SizedBox(height: 12),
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
                        Text(
                          row[2],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(row[0], style: const TextStyle(fontSize: 18)),
                        if (row[1].isNotEmpty) Text(row[1]),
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
              TextSpan(
                style: style,
                children: [
                  for (var i = 0; i < parts.length; i++)
                    TextSpan(
                      text: '${parts[i]} ',
                      style: changed.contains(i)
                          ? const TextStyle(backgroundColor: Color(0xffffe1a3))
                          : null,
                    ),
                ],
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
