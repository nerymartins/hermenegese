import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';

typedef ContextHit = ({
  String reference,
  String before,
  String match,
  String after,
});

final _words = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);

Iterable<ContextHit> contexts(
  Iterable<Verse> corpus,
  String input, {
  int width = 5,
}) sync* {
  final query = tokenize(input).toList();
  if (query.isEmpty) return;
  for (final verse in corpus) {
    if (!query.every(verse.tokenSet.contains)) continue;
    final words = _words.allMatches(verse.text).toList();
    final text = words.map((word) => normalize(word.group(0)!)).toList();
    for (var start = 0; start + query.length <= text.length; start++) {
      if (!query.asMap().entries.every(
        (item) => item.value == text[start + item.key],
      ))
        continue;
      final end = start + query.length - 1;
      final left = (start - width).clamp(0, end);
      final right = (end + width).clamp(end, words.length - 1);
      yield (
        reference: verse.reference,
        before: verse.text.substring(words[left].start, words[start].start),
        match: verse.text.substring(words[start].start, words[end].end),
        after: verse.text.substring(words[end].end, words[right].end),
      );
    }
  }
}

class ContextSearchDialog extends StatefulWidget {
  const ContextSearchDialog({
    super.key,
    required this.corpus,
    required this.initial,
    required this.rtl,
  });

  final Iterable<Verse> corpus;
  final String initial;
  final bool rtl;

  @override
  State<ContextSearchDialog> createState() => _ContextSearchDialogState();
}

class _ContextSearchDialogState extends State<ContextSearchDialog> {
  late String query = widget.initial;
  int width = 5;
  List<ContextHit>? matches;

  void execute() => setState(
    () => matches = contexts(widget.corpus, query, width: width).toList(),
  );

  @override
  Widget build(BuildContext context) {
    final hits = matches;
    return AlertDialog(
      title: const Text('Palavra-chave em contexto'),
      content: SizedBox(
        width: 650,
        height: 490,
        child: Column(
          children: [
            TextFormField(
              initialValue: query,
              decoration: const InputDecoration(
                labelText: 'Palavra ou expressão',
              ),
              onChanged: (value) => query = value,
              onFieldSubmitted: (_) => execute(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: width,
                    decoration: const InputDecoration(
                      labelText: 'Palavras de contexto',
                    ),
                    items: [
                      for (final value in [3, 5, 8, 12])
                        DropdownMenuItem(
                          value: value,
                          child: Text('$value de cada lado'),
                        ),
                    ],
                    onChanged: (value) => setState(() => width = value!),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(onPressed: execute, child: const Text('Buscar')),
              ],
            ),
            const SizedBox(height: 8),
            if (hits != null) ...[
              Text('${hits.length} ocorrências'),
              Expanded(
                child: ListView.builder(
                  itemCount: hits.length,
                  itemBuilder: (context, index) {
                    final line = hits[index];
                    return ListTile(
                      title: Text(line.reference),
                      subtitle: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: line.before),
                            TextSpan(
                              text: line.match,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: line.after),
                          ],
                        ),
                        textDirection: widget.rtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                      ),
                      onTap: () => Navigator.pop(context, line.reference),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: hits == null || hits.isEmpty
              ? null
              : () => Clipboard.setData(
                  ClipboardData(
                    text: [
                      'Referência\tAntes\tOcorrência\tDepois',
                      for (final hit in hits)
                        '${hit.reference}\t${hit.before}\t${hit.match}\t${hit.after}',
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
    );
  }
}
