import 'package:material_ui/material_ui.dart';

class VocabularyCard {
  const VocabularyCard({
    required this.prompt,
    required this.answer,
    required this.reference,
    required this.due,
    this.level = 0,
  });

  factory VocabularyCard.fromJson(Map<String, dynamic> json) => VocabularyCard(
    prompt: json['prompt'] as String,
    answer: json['answer'] as String,
    reference: json['reference'] as String,
    due: DateTime.parse(json['due'] as String),
    level: json['level'] as int,
  );

  final String prompt, answer, reference;
  final DateTime due;
  final int level;

  Map<String, Object> toJson() => {
    'prompt': prompt,
    'answer': answer,
    'reference': reference,
    'due': due.toUtc().toIso8601String(),
    'level': level,
  };

  VocabularyCard review({required bool remembered, required DateTime now}) {
    const intervals = [1, 3, 7, 14, 30];
    final next = remembered ? (level + 1).clamp(1, intervals.length) : 0;
    return VocabularyCard(
      prompt: prompt,
      answer: answer,
      reference: reference,
      level: next,
      due: now.toUtc().add(
        remembered
            ? Duration(days: intervals[next - 1])
            : const Duration(minutes: 10),
      ),
    );
  }
}

class FlashcardsDialog extends StatefulWidget {
  const FlashcardsDialog({
    super.key,
    required this.cards,
    required this.saveCard,
  });

  final Map<String, VocabularyCard> cards;
  final Future<bool> Function(String key, VocabularyCard? card) saveCard;

  @override
  State<FlashcardsDialog> createState() => _FlashcardsDialogState();
}

class _FlashcardsDialogState extends State<FlashcardsDialog> {
  late final Map<String, VocabularyCard> cards = {...widget.cards};
  bool revealed = false;
  bool saving = false;
  bool showAll = false;

  Future<void> grade(String key, VocabularyCard card, bool remembered) async {
    setState(() => saving = true);
    final next = card.review(remembered: remembered, now: DateTime.now());
    final stored = await widget.saveCard(key, next);
    if (!mounted) return;
    setState(() {
      saving = false;
      if (stored) {
        cards[key] = next;
        revealed = false;
      }
    });
  }

  Future<void> edit(String key, VocabularyCard card) async {
    var definition = card.answer;
    final answer = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(card.prompt),
        content: SizedBox(
          width: 420,
          child: TextFormField(
            initialValue: card.answer,
            onChanged: (value) => definition = value,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(labelText: 'Resposta'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, definition.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (!mounted || answer == null || answer.isEmpty) return;
    final updated = VocabularyCard(
      prompt: card.prompt,
      answer: answer,
      reference: card.reference,
      due: card.due,
      level: card.level,
    );
    setState(() => saving = true);
    final stored = await widget.saveCard(key, updated);
    if (!mounted) return;
    setState(() {
      saving = false;
      if (stored) cards[key] = updated;
    });
  }

  Future<void> remove(String key, VocabularyCard card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover cartão'),
        content: Text('Remover “${card.prompt}” do baralho?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => saving = true);
    final stored = await widget.saveCard(key, null);
    if (!mounted) return;
    setState(() {
      saving = false;
      if (stored) {
        cards.remove(key);
        revealed = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final due =
        cards.entries.where((entry) => !entry.value.due.isAfter(now)).toList()
          ..sort((a, b) => a.value.due.compareTo(b.value.due));
    final current = due.firstOrNull;
    return AlertDialog(
      title: const Text('Cartões de vocabulário'),
      content: SizedBox(
        width: 500,
        height: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${cards.length} no baralho · ${due.length} para revisar'),
            const SizedBox(height: 12),
            if (cards.isNotEmpty)
              SwitchListTile(
                title: const Text('Ver baralho'),
                value: showAll,
                onChanged: (value) => setState(() => showAll = value),
              ),
            Expanded(
              child: showAll
                  ? ListView(
                      children: [
                        for (final entry in cards.entries)
                          ListTile(
                            title: Text(entry.value.prompt),
                            subtitle: Text(
                              [
                                entry.value.reference,
                                entry.value.due
                                    .toLocal()
                                    .toIso8601String()
                                    .substring(0, 10),
                              ].where((value) => value.isNotEmpty).join(' · '),
                            ),
                            onTap: saving
                                ? null
                                : () => edit(entry.key, entry.value),
                            trailing: IconButton(
                              tooltip: 'Remover cartão',
                              onPressed: saving
                                  ? null
                                  : () => remove(entry.key, entry.value),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ),
                      ],
                    )
                  : current == null
                  ? Center(
                      child: Text(
                        cards.isEmpty
                            ? 'Adicione palavras pelo painel de análise lexical.'
                            : 'A revisão de hoje está concluída.',
                      ),
                    )
                  : ListView(
                      children: [
                        SelectableText(
                          current.value.prompt,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(current.value.reference),
                        const SizedBox(height: 12),
                        if (revealed) SelectableText(current.value.answer),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        if (current != null && !showAll)
          if (revealed) ...[
            TextButton(
              onPressed: saving
                  ? null
                  : () => grade(current.key, current.value, false),
              child: const Text('Revisar de novo'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () => grade(current.key, current.value, true),
              child: const Text('Lembrei'),
            ),
          ] else
            FilledButton(
              onPressed: () => setState(() => revealed = true),
              child: const Text('Revelar resposta'),
            ),
      ],
    );
  }
}
