import 'package:material_ui/material_ui.dart';

import 'library.dart';

typedef Dependency = ({
  int id,
  String form,
  String lemma,
  int head,
  String relation,
});

class SyntaxSentence {
  const SyntaxSentence(this.id, this.reference, this.tokens);
  final String id, reference;
  final Map<int, Dependency> tokens;
}

List<SyntaxSentence> parseConllu(String source) {
  final sentences = <SyntaxSentence>[];
  var reference = '';
  var id = '';
  var tokens = <int, Dependency>{};
  void finish() {
    if (tokens.isEmpty) return;
    for (final token in tokens.values) {
      if (token.head != 0 &&
          (!tokens.containsKey(token.head) || token.head == token.id)) {
        throw FormatException(
          'Núcleo inválido na frase ${id.isEmpty ? sentences.length + 1 : id}.',
        );
      }
    }
    sentences.add(
      SyntaxSentence(
        id.isEmpty ? '${sentences.length + 1}' : id,
        reference,
        tokens,
      ),
    );
    tokens = {};
    reference = '';
    id = '';
  }

  var lineno = 0;
  for (final row in source.split('\n')) {
    final line = row.trim();
    lineno++;
    if (line.isEmpty) {
      finish();
      continue;
    }
    if (line.startsWith('#')) {
      final metadata = RegExp(r'^#\s*(sent_id|ref)\s*=\s*(.*)$')
          .firstMatch(line);
      if (metadata != null) {
        if (metadata[1] == 'ref') {
          reference = metadata[2]!;
        } else {
          id = metadata[2]!;
        }
      }
      continue;
    }
    final fields = line.split('\t');
    if (fields.length != 10)
      throw FormatException('A linha $lineno deve ter dez colunas CoNLL-U.');
    if (RegExp(r'^\d+[-.]\d+$').hasMatch(fields[0])) continue;
    final token = int.tryParse(fields[0]);
    final head = int.tryParse(fields[6]);
    if (token == null ||
        token < 1 ||
        head == null ||
        head < 0 ||
        tokens.containsKey(token) ||
        fields[7].isEmpty ||
        fields[7] == '_') {
      throw FormatException('ID, núcleo ou relação inválida na linha $lineno.');
    }
    tokens[token] = (
      id: token,
      form: fields[1],
      lemma: fields[2] == '_' ? fields[1] : fields[2],
      head: head,
      relation: fields[7],
    );
  }
  finish();
  if (sentences.isEmpty)
    throw const FormatException('O corpus não contém frases anotadas.');
  return sentences;
}

typedef SyntaxHit = ({
  SyntaxSentence sentence,
  Dependency token,
  Dependency? head,
});

Iterable<SyntaxHit> findDependencies(
  Iterable<SyntaxSentence> sentences, {
  String relation = '',
  String headLemma = '',
  String dependentLemma = '',
}) sync* {
  final relationKey = normalize(relation);
  final headKey = normalize(headLemma);
  final dependentKey = normalize(dependentLemma);
  for (final sentence in sentences) {
    for (final token in sentence.tokens.values) {
      final head = sentence.tokens[token.head];
      if ((relationKey.isEmpty ||
              token.relation == relationKey ||
              token.relation.startsWith('$relationKey:')) &&
          (headKey.isEmpty || normalize(head?.lemma ?? '') == headKey) &&
          (dependentKey.isEmpty || normalize(token.lemma) == dependentKey)) {
        yield (sentence: sentence, token: token, head: head);
      }
    }
  }
}

class SyntaxDialog extends StatefulWidget {
  const SyntaxDialog({super.key, required this.sentences});
  final List<SyntaxSentence> sentences;

  @override
  State<SyntaxDialog> createState() => _SyntaxDialogState();
}

class _SyntaxDialogState extends State<SyntaxDialog> {
  String relation = '', head = '', dependent = '';
  List<SyntaxHit>? results;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Busca sintática'),
    content: SizedBox(
      width: 650,
      height: 500,
      child: Column(
        children: [
          Text('Corpus local · ${widget.sentences.length} frases'),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Relação, como nsubj ou obj',
            ),
            onChanged: (value) => relation = value,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Lema do núcleo',
                  ),
                  onChanged: (value) => head = value,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Lema dependente',
                  ),
                  onChanged: (value) => dependent = value,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => setState(() {
              results = findDependencies(
                widget.sentences,
                relation: relation,
                headLemma: head,
                dependentLemma: dependent,
              ).toList();
            }),
            icon: const Icon(Icons.search),
            label: const Text('Buscar dependências'),
          ),
          if (results case final hits?) ...[
            Text('${hits.length} relações'),
            Expanded(
              child: ListView.builder(
                itemCount: hits.length,
                itemBuilder: (context, index) {
                  final hit = hits[index];
                  final label = hit.sentence.reference.isEmpty
                      ? hit.sentence.id
                      : hit.sentence.reference;
                  return ExpansionTile(
                    title: Text(
                      '${hit.head?.form ?? 'Raiz'} → ${hit.token.form}',
                    ),
                    subtitle: Text('$label · ${hit.token.relation}'),
                    children: [
                      ListTile(
                        title: SelectableText(
                          hit.sentence.tokens.values
                              .map((token) => token.form)
                              .join(' '),
                        ),
                      ),
                      if (hit.sentence.reference.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, hit.sentence.reference),
                          child: const Text('Abrir referência'),
                        ),
                    ],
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
        onPressed: () => Navigator.pop(context, ''),
        child: const Text('Substituir corpus'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}
