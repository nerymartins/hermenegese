import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'greek_parsing.dart';
import 'hebrew_parsing.dart';
import 'library.dart';
import 'verse_lists.dart';

enum ReportGrouping {
  book('Livro'),
  chapter('Capítulo'),
  verse('Versículo');

  const ReportGrouping(this.label);
  final String label;

  String key(Verse verse) => switch (this) {
    book => verse.book.isEmpty ? verse.reference : verse.book,
    chapter => verse.chapter.isEmpty ? verse.reference : verse.chapter,
    ReportGrouping.verse => verse.reference,
  };
}

Map<String, int> countBy(Iterable<Verse> verses, String Function(Verse) label) {
  final counts = <String, int>{};
  for (final verse in verses) {
    counts.update(label(verse), (count) => count + 1, ifAbsent: () => 1);
  }
  return counts;
}

class SearchReportDialog extends StatefulWidget {
  const SearchReportDialog({
    super.key,
    required this.matches,
    required this.corpus,
  });

  final List<Verse> matches;
  final Iterable<Verse> corpus;

  @override
  State<SearchReportDialog> createState() => _SearchReportDialogState();
}

class _SearchReportDialogState extends State<SearchReportDialog> {
  ReportGrouping grouping = ReportGrouping.book;
  bool normalized = false;
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    final found = countBy(widget.matches, grouping.key);
    final totals = countBy(widget.corpus, grouping.key);
    final groupNames = found.keys.toList();
    final maximum = found.values.fold(
      1,
      (max, count) => max < count ? count : max,
    );

    return AlertDialog(
      title: const Text('Distribuição dos resultados'),
      content: SizedBox(
        width: 540,
        height: 470,
        child: Column(
          children: [
            DropdownButtonFormField<ReportGrouping>(
              initialValue: grouping,
              decoration: const InputDecoration(labelText: 'Agrupar por'),
              items: [
                for (final group in ReportGrouping.values)
                  DropdownMenuItem(value: group, child: Text(group.label)),
              ],
              onChanged: (value) => setState(() {
                grouping = value!;
                copied = false;
              }),
            ),
            SwitchListTile(
              title: const Text('Proporção do grupo na edição'),
              value: normalized,
              onChanged: (value) => setState(() => normalized = value),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: found.length,
                itemBuilder: (context, index) {
                  final group = groupNames[index];
                  final count = found[group]!;
                  final total = totals[group]!;
                  final ratio = count / total;
                  return ListTile(
                    dense: true,
                    title: Text(group),
                    trailing: Text(
                      normalized
                          ? '${(100 * ratio).toStringAsFixed(1)}%'
                          : '$count',
                    ),
                    subtitle: LinearProgressIndicator(
                      value: normalized ? ratio : count / maximum,
                      semanticsLabel: '$count versículos em $total',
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
          onPressed: () async {
            await Clipboard.setData(
              ClipboardData(
                text: [
                  'Grupo\tResultados\tVersículos na edição',
                  for (final entry in found.entries)
                    '${entry.key}\t${entry.value}\t${totals[entry.key]}',
                ].join('\n'),
              ),
            );
            if (mounted) setState(() => copied = true);
          },
          child: Text(copied ? 'Copiado' : 'Copiar TSV'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

enum VocabularyField {
  form('Forma'),
  lemma('Lema'),
  strong('Strong');

  const VocabularyField(this.label);
  final String label;
}

Map<String, int> vocabulary(Iterable<Verse> verses, VocabularyField field) {
  final counts = <String, int>{};
  for (final verse in verses) {
    final values = switch (field) {
      VocabularyField.form => verse.tokens,
      VocabularyField.lemma => verse.words.map((word) => word.lemmaKey),
      VocabularyField.strong => verse.words.map((word) => word.strong),
    };
    for (final word in values) {
      if (word.isEmpty) continue;
      counts.update(word, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  return counts;
}

class VocabularyDialog extends StatefulWidget {
  const VocabularyDialog({super.key, required this.sources});
  final Map<String, Iterable<Verse>> sources;

  @override
  State<VocabularyDialog> createState() => _VocabularyDialogState();
}

class _VocabularyDialogState extends State<VocabularyDialog> {
  late String left = widget.sources.keys.first;
  late String right = widget.sources.keys.last;
  final cache = <(String, VocabularyField), Map<String, int>>{};
  VocabularyField field = VocabularyField.form;
  ListOperation operation = ListOperation.single;
  String filter = '';
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    Map<String, int> getWords(String source) => cache.putIfAbsent((
      source,
      field,
    ), () => vocabulary(widget.sources[source]!, field));
    final a = getWords(left);
    final b = operation == ListOperation.single
        ? const <String, int>{}
        : getWords(right);
    final filterKey = normalize(filter);
    final wordKeys =
        combineReferences(
            a.keys.toList(),
            b.keys.toList(),
            operation,
          ).where((word) => normalize(word).contains(filterKey)).toList()
          ..sort((x, y) {
            final byCount = ((a[y] ?? 0) + (b[y] ?? 0)).compareTo(
              (a[x] ?? 0) + (b[x] ?? 0),
            );
            return byCount == 0 ? x.compareTo(y) : byCount;
          });

    Widget source(String label, String current, ValueChanged<String?> change) =>
        DropdownButtonFormField<String>(
          initialValue: current,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final name in widget.sources.keys)
              DropdownMenuItem(
                value: name,
                child: Text(name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: change,
        );

    return AlertDialog(
      title: const Text('Listas de palavras'),
      content: SizedBox(
        width: 550,
        height: 500,
        child: Column(
          children: [
            source(
              'Fonte A',
              left,
              (value) => setState(() {
                left = value!;
                copied = false;
              }),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<VocabularyField>(
                    initialValue: field,
                    decoration: const InputDecoration(labelText: 'Campo'),
                    items: [
                      for (final value in VocabularyField.values)
                        DropdownMenuItem(
                          value: value,
                          child: Text(value.label),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      field = value!;
                      copied = false;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<ListOperation>(
                    initialValue: operation,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Operação'),
                    items: [
                      for (final value in ListOperation.values)
                        DropdownMenuItem(
                          value: value,
                          child: Text(value.label),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      operation = value!;
                      copied = false;
                    }),
                  ),
                ),
              ],
            ),
            if (operation != ListOperation.single) ...[
              const SizedBox(height: 8),
              source(
                'Fonte B',
                right,
                (value) => setState(() {
                  right = value!;
                  copied = false;
                }),
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Filtrar palavras'),
              onChanged: (text) => setState(() {
                filter = text;
                copied = false;
              }),
            ),
            const SizedBox(height: 8),
            if (wordKeys.isEmpty)
              const Text('Nenhuma entrada para esta combinação.'),
            Expanded(
              child: ListView.builder(
                itemCount: wordKeys.length,
                itemBuilder: (context, index) {
                  final word = wordKeys[index];
                  return ListTile(
                    dense: true,
                    title: Text(word),
                    trailing: Text(
                      operation == ListOperation.single
                          ? '${a[word]}'
                          : 'A ${a[word] ?? 0} · B ${b[word] ?? 0}',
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
          onPressed: wordKeys.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: [
                        'Entrada\tFonte A\tFonte B',
                        for (final word in wordKeys)
                          '$word\t${a[word] ?? 0}\t${b[word] ?? 0}',
                      ].join('\n'),
                    ),
                  );
                  if (mounted) setState(() => copied = true);
                },
          child: Text(copied ? 'Copiado' : 'Copiar TSV'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

Map<({String form, String morphology}), int> inflections(
  Iterable<Verse> verses,
  Word selected,
) {
  final counts = <({String form, String morphology}), int>{};
  for (final verse in verses) {
    for (final word in verse.words) {
      final matches = selected.strong.isNotEmpty
          ? selected.strong == word.strong
          : selected.lemmaKey.isNotEmpty && selected.lemmaKey == word.lemmaKey;
      if (!matches) continue;
      final key = (form: word.form, morphology: word.morphology);
      counts.update(key, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  return counts;
}

void showInflections(
  BuildContext context,
  Iterable<Verse> verses,
  Word selected, {
  bool hebrew = false,
  bool septuagint = false,
}) {
  final counts = inflections(verses, selected).entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  String morphologyText(String form, String code) => hebrew
      ? hebrewMorphologyLine(form, code)
      : describeGreekParsing(
              code,
              lemma: selected.lemma,
              strong: selected.strong,
              septuagint: septuagint,
            ) ??
            code;
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        'Formas · ${selected.lemma.isEmpty ? selected.form : selected.lemma}',
      ),
      content: SizedBox(
        width: 460,
        height: 420,
        child: ListView.builder(
          itemCount: counts.length,
          itemBuilder: (context, index) {
            final entry = counts[index];
            return ListTile(
              title: Text(entry.key.form),
              subtitle: Text(
                morphologyText(entry.key.form, entry.key.morphology),
              ),
              trailing: Text('${entry.value}'),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(
            ClipboardData(
              text: [
                'Forma\tMorfologia\tOcorrências',
                for (final entry in counts)
                  '${entry.key.form}\t${morphologyText(entry.key.form, entry.key.morphology)}\t${entry.value}',
              ].join('\n'),
            ),
          ),
          child: const Text('Copiar TSV'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}
