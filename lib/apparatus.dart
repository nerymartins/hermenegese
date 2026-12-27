import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'library.dart';
import 'script_typography.dart';

class _EditionData {
  _EditionData(Map<String, dynamic> data)
    : _notes = (data['notes'] as List?) ?? const [],
      _index = GreekApparatus._byReference(
        (data['index'] as Map<String, dynamic>?) ?? const {},
      ),
      _variants = GreekApparatus._byReference(
        (data['variants'] as Map<String, dynamic>?) ?? const {},
      ),
      _witnesses = (data['witnesses'] as Map<String, dynamic>?) ?? const {};

  final List _notes;
  final Map<String, dynamic> _index, _variants, _witnesses;

  bool get hasData => _notes.isNotEmpty || _variants.isNotEmpty;

  late final List<String> orderedReferences = () {
    final keys = <String>{..._index.keys, ..._variants.keys}.toList();
    keys.sort(GreekApparatus._compareReferences);
    return List<String>.unmodifiable(keys);
  }();
}

class GreekApparatus {
  GreekApparatus(Map<String, dynamic> data)
    : this.multi({'dodson_green': data}, 'dodson_green');

  GreekApparatus.multi(
    Map<String, Map<String, dynamic>> editionsData,
    this._activeEdition,
  ) : _editions = {
        for (final entry in editionsData.entries)
          entry.key: _EditionData(entry.value),
      } {
    if (!_editions.containsKey(_activeEdition)) {
      throw ArgumentError('Edição de aparato desconhecida: $_activeEdition');
    }
  }

  final Map<String, _EditionData> _editions;
  String _activeEdition;

  _EditionData get _current => _editions[_activeEdition]!;

  List<String> get editionIds => List.unmodifiable(_editions.keys);
  String get activeEdition => _activeEdition;
  bool hasData(String editionId) => _editions[editionId]?.hasData ?? false;

  void selectEdition(String editionId) {
    if (!_editions.containsKey(editionId)) {
      throw ArgumentError('Edição de aparato desconhecida: $editionId');
    }
    _activeEdition = editionId;
  }

  static const editionLabels = <String, String>{
    'dodson_green': 'Dodson e Green · The Greek New Testament According to the Byzantine Text (2026)',
    'tischendorf': 'Tischendorf · Novum Testamentum Graece (século XIX)',
    'kennicott': 'Kennicott · Vetus Testamentum Hebraicum (1776–1780)',
    'derossi': 'De Rossi · Variae Lectiones Veteris Testamenti (1784–1788)',
    'brooke_mclean': 'Brooke e McLean · The Old Testament in Greek (1906–1940)',
    'swete': 'Swete · The Old Testament in Greek According to the Septuagint (vol. II, extração OCR parcial)',
  };

  String editionLabel(String editionId) =>
      editionLabels[editionId] ?? editionId;

  static int _compareReferences(String a, String b) {
    final matchA = _referenceAddress.firstMatch(a);
    final matchB = _referenceAddress.firstMatch(b);
    if (matchA == null || matchB == null) return a.compareTo(b);
    final bookA = _apparatusBookOrder[normalize(matchA.group(1)!)] ?? 9999;
    final bookB = _apparatusBookOrder[normalize(matchB.group(1)!)] ?? 9999;
    final book = bookA.compareTo(bookB);
    if (book != 0) return book;
    final chapter = int.parse(matchA.group(2)!)
        .compareTo(int.parse(matchB.group(2)!));
    if (chapter != 0) return chapter;
    return int.parse(matchA.group(3)!).compareTo(int.parse(matchB.group(3)!));
  }

  /// Nearest verses (in canonical order) that have apparatus data.
  ({String? previous, String? next}) neighboursOf(String reference) {
    final ordered = _current.orderedReferences;
    final index = ordered.indexOf(normalize(reference));
    if (index < 0) return (previous: null, next: null);
    final previous = index > 0 ? ordered[index - 1] : null;
    final next = index + 1 < ordered.length ? ordered[index + 1] : null;
    return (
      previous: previous == null ? null : canonicalCitation(previous),
      next: next == null ? null : canonicalCitation(next),
    );
  }

  static Map<String, dynamic> _byReference(Map<String, dynamic> entries) => {
    for (final entry in entries.entries) normalize(entry.key): entry.value,
  };

  List<List> notesFor(String reference) => [
    for (final number in (_current._index[normalize(reference)] as List?) ?? [])
      _current._notes[number as int] as List,
  ];

  List<Map<String, dynamic>> variantsFor(String reference) =>
      ((_current._variants[normalize(reference)] as List?) ?? [])
          .cast<Map<String, dynamic>>();

  bool covers(String reference) =>
      _current._index.containsKey(normalize(reference)) ||
      _current._variants.containsKey(normalize(reference));

  String witnessLabel(String ga) {
    final info = _current._witnesses[ga] as List?;
    final siglum = info?.first as String? ?? '';
    return siglum.isEmpty ? ga : '$siglum ($ga)';
  }

  void showWitness(BuildContext context, String ga) {
    final info = _current._witnesses[ga] as List?;
    if (info == null) return;
    final [
      _,
      date as String,
      name as String,
      library as String,
      city as String,
      shelfmark as String,
    ] = info;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(witnessLabel(ga)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (name.isNotEmpty) Text(name),
            Text('Século $date'),
            if (library.isNotEmpty) Text(library),
            if (city.isNotEmpty) Text(city),
            if (shelfmark.isNotEmpty) SelectableText(shelfmark),
          ],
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

  void showCatalogue(BuildContext context) {
    final ids = _current._witnesses.keys.toList();
    if (ids.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (context) {
        var filter = '';
        return StatefulBuilder(
          builder: (context, setState) {
            final results = ids
                .where(
                  (ga) => normalize(
                    '${witnessLabel(ga)} ${(_current._witnesses[ga] as List).skip(1).join(' ')}',
                  ).contains(normalize(filter)),
                )
                .toList();
            return AlertDialog(
              title: const Text('Catálogo de testemunhos gregos'),
              content: SizedBox(
                width: 480,
                height: 440,
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Sigla, manuscrito, século ou acervo',
                      ),
                      onChanged: (text) => setState(() => filter = text),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final ga = results[index];
                          final info = _current._witnesses[ga] as List;
                          return ListTile(
                            title: Text(witnessLabel(ga)),
                            subtitle: Text('${info[1]} · ${info[2]}'),
                            onTap: () => showWitness(context, ga),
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
          },
        );
      },
    );
  }

  /// Renders the active edition's apparatus for one verse. Shared by the
  /// analysis panel and the legacy dialog entry point.
  List<Widget> build(BuildContext context, Verse verse) {
    final notes = notesFor(verse.reference);
    final variants = variantsFor(verse.reference);
    return [
      Text(editionLabel(_activeEdition)),
      if (variants.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(
          'Testemunhos manuscritos',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        for (final variant in variants)
          ExpansionTile(
            title: Text('${variant['citation']} · p. ${variant['page']}'),
            subtitle: Text(variant['summary'] as String),
            children: [
              for (final item
                  in (variant['readings'] as List).cast<Map<String, dynamic>>())
                ListTile(
                  title: originalScriptSelectable(
                    (item['text'] as String).isEmpty
                        ? item['label'] as String
                        : item['text'] as String,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['label'] as String),
                      if (item['status'] == 'unreadable')
                        const Text('Trecho ilegível'),
                      if (item['status'] == 'inaccessible')
                        const Text('Trecho inacessível'),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final witness
                              in (item['witnesses'] as List).cast<List>())
                            ActionChip(
                              label: Text(
                                '${witnessLabel(witness[0] as String)}${witness[1] == '' ? '' : ' ${witness[1]}'}',
                              ),
                              onPressed: () =>
                                  showWitness(context, witness[0] as String),
                            ),
                        ],
                      ),
                      for (final note in (item['notes'] as List).cast<List>())
                        Text('${note[0]} · ${note[1]}'),
                    ],
                  ),
                ),
            ],
          ),
      ],
      if (notes.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(
          'Leituras em edições impressas',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        for (final note in notes)
          ExpansionTile(
            title: originalScriptText(note[3] as String),
            subtitle: Text('${note[0]} · p. ${note[1]}, nota ${note[2]}'),
            children: [
              for (final reading in (note[4] as List).cast<List>())
                ListTile(
                  dense: true,
                  title: originalScriptSelectable(
                    (reading[2] as String).isNotEmpty
                        ? reading[2] as String
                        : switch (reading[1]) {
                            'txt' => 'Texto-base',
                            'om.' => 'Omissão',
                            final String text => text,
                            _ => '',
                          },
                  ),
                  subtitle: Text(reading[0] as String),
                ),
              if (note[5] as bool)
                const ListTile(
                  dense: true,
                  title: Text('ECM† indica leitura dividida.'),
                ),
            ],
          ),
      ],
    ];
  }

  void show(BuildContext context, Verse verse) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Aparato crítico · ${verse.reference}'),
        content: SizedBox(
          width: 660,
          height: 470,
          child: ListView(children: build(context, verse)),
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
}

final _referenceAddress = RegExp(r'^(.+?)\s+(\d+):(\d+)$');
final _apparatusBookOrder = {
  for (final (index, name) in canonicalBibleBooks.indexed)
    normalize(name): index,
};
