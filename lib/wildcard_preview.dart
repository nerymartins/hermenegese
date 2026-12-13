import 'package:material_ui/material_ui.dart';

import 'run_isolated.dart';

import 'library.dart';
import 'search_limits.dart';
import 'word_matching.dart';

class WildcardPreview extends StatefulWidget {
  const WildcardPreview({
    super.key,
    required this.corpus,
    required this.pattern,
    required this.book,
    this.limits,
    required this.rtl,
    required this.onSelect,
  });

  final Map<String, Verse> corpus;
  final String pattern;
  final String? book;
  final SearchLimits? limits;
  final bool rtl;
  final ValueChanged<String> onSelect;

  @override
  State<WildcardPreview> createState() => _WildcardPreviewState();
}

class _WildcardPreviewState extends State<WildcardPreview> {
  late Future<List<WildcardForm>> forms;

  @override
  void initState() {
    super.initState();
    forms = load();
  }

  @override
  void didUpdateWidget(WildcardPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pattern != widget.pattern ||
        oldWidget.corpus != widget.corpus ||
        oldWidget.book != widget.book ||
        oldWidget.limits != widget.limits) {
      forms = load();
    }
  }

  Future<List<WildcardForm>> load() {
    final pattern = widget.pattern;
    final book = widget.book;
    final texts = [
      for (final verse in widget.corpus.values)
        if ((book == null || verse.book == book) &&
            (widget.limits?.contains(verse) ?? true))
          verse.text,
    ];
    return runIsolated(() => expandWildcard(texts, pattern));
  }

  void showAll(List<WildcardForm> items) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Formas de ${widget.pattern}'),
        content: SizedBox(
          width: 430,
          height: 440,
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                dense: true,
                title: Text(
                  item.form,
                  textDirection: widget.rtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
                trailing: Text(
                  '${item.occurrences} ocorr. · ${item.verses} vers.',
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  widget.onSelect(item.form);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<WildcardForm>>(
    future: forms,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator(
          semanticsLabel: 'Buscando formas do curinga',
        );
      }
      final items = snapshot.data;
      if (snapshot.hasError || items == null) {
        return const Text('Falha ao listar formas do curinga.');
      }
      if (items.isEmpty)
        return const Text('Nenhuma forma corresponde ao curinga.');
      final size = items.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => showAll(items),
            icon: const Icon(Icons.format_list_bulleted, size: 18),
            label: Text(
              size == 1 ? 'Ver 1 forma' : 'Ver todas as $size formas',
            ),
          ),
          Wrap(
            spacing: 5,
            children: [
              for (final item in items.take(4))
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(item.form),
                  onPressed: () => widget.onSelect(item.form),
                ),
            ],
          ),
        ],
      );
    },
  );
}
