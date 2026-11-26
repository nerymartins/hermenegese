import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';

enum ListOperation {
  single('Lista A'),
  union('União'),
  intersection('Interseção'),
  difference('A menos B');

  const ListOperation(this.label);
  final String label;
}

List<String> combineReferences(
  List<String> first,
  List<String> second,
  ListOperation operation,
) {
  final rightKeys = second.map(normalize).toSet();
  final seen = <String>{};
  return switch (operation) {
    ListOperation.single => first,
    ListOperation.union => [
      for (final reference in [...first, ...second])
        if (seen.add(normalize(reference))) reference,
    ],
    ListOperation.intersection => [
      for (final reference in first)
        if (rightKeys.contains(normalize(reference))) reference,
    ],
    ListOperation.difference => [
      for (final reference in first)
        if (!rightKeys.contains(normalize(reference))) reference,
    ],
  };
}

class VerseListsDialog extends StatefulWidget {
  const VerseListsDialog({super.key, required this.lists});

  final Map<String, List<String>> lists;

  @override
  State<VerseListsDialog> createState() => _VerseListsDialogState();
}

class _VerseListsDialogState extends State<VerseListsDialog> {
  late String left = widget.lists.keys.first;
  late String right = widget.lists.keys.last;
  ListOperation operation = ListOperation.single;
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    final references = combineReferences(
      widget.lists[left]!,
      widget.lists[right]!,
      operation,
    );
    Widget choose(
      String label,
      String value,
      ValueChanged<String?> onChanged,
    ) => DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final name in widget.lists.keys)
          DropdownMenuItem(
            value: name,
            child: Text(name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );

    return AlertDialog(
      title: const Text('Listas de versículos'),
      content: SizedBox(
        width: 500,
        height: 430,
        child: Column(
          children: [
            choose(
              'Lista A',
              left,
              (value) => setState(() {
                left = value!;
                copied = false;
              }),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<ListOperation>(
              initialValue: operation,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Operação'),
              items: [
                for (final value in ListOperation.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) => setState(() {
                operation = value!;
                copied = false;
              }),
            ),
            const SizedBox(height: 8),
            if (operation != ListOperation.single)
              choose(
                'Lista B',
                right,
                (value) => setState(() {
                  right = value!;
                  copied = false;
                }),
              ),
            const SizedBox(height: 8),
            Text('${references.length} referências'),
            Expanded(
              child: ListView.builder(
                itemCount: references.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(references[i]),
                  dense: true,
                  onTap: () => Navigator.pop(context, (
                    reference: references[i],
                    list: null,
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: references.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(
                    ClipboardData(text: references.join('\n')),
                  );
                  if (mounted) setState(() => copied = true);
                },
          child: Text(copied ? 'Copiada' : 'Copiar lista'),
        ),
        TextButton(
          onPressed: references.isEmpty || operation == ListOperation.single
              ? null
              : () =>
                    Navigator.pop(context, (reference: null, list: references)),
          child: const Text('Salvar resultado'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}
