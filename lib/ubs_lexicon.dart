import 'library.dart';

const ubsCredit =
    'United Bible Societies, 2023 · CC BY-SA 4.0 · tradução para português';

typedef UbsSense = ({
  List<String> glosses,
  String definition,
  String comment,
  List<String> domains,
  List<String> references,
  String stem,
});
typedef UbsEntry = ({String lemma, List<UbsSense> senses});

enum UbsDomainCatalog {
  hebrew('Hebraico · domínios lexicais', 'hebrewDomains'),
  context('Hebraico · domínios contextuais', 'hebrewContexts'),
  greek('Grego · domínios lexicais', 'greekDomains');

  const UbsDomainCatalog(this.label, this.key);
  final String label;
  final String key;
}

class UbsDictionary {
  UbsDictionary(List<dynamic> data) {
    for (final row in data.cast<List>()) {
      final String lemma = row[0] as String;
      final entry = (
        lemma: lemma,
        senses: [
          for (final sense in (row[2] as List).cast<List>())
            (
              glosses: (sense[0] as List).cast<String>(),
              definition: sense[1] as String,
              comment: sense[2] as String,
              domains: (sense[3] as List).cast<String>(),
              references: (sense[4] as List).cast<String>(),
              stem: sense.length > 5 ? sense[5] as String : '',
            ),
        ],
      );
      _lemmas.putIfAbsent(normalize(lemma), () => []).add(entry);
      for (final code in (row[1] as List).cast<String>()) {
        _strong.putIfAbsent(strongKey(code), () => []).add(entry);
      }
    }
  }

  final _lemmas = <String, List<UbsEntry>>{};
  final _strong = <String, List<UbsEntry>>{};

  List<UbsEntry> lookup(Word word, {bool aramaic = false}) {
    final lemma = _lemmas[word.lemmaKey];
    final code = strongKey(word.strong);
    final strong = _strong[code];
    // Greek shares Strong numbers between homographs. A matching lemma
    // narrows those results. Aramaic A codes are distinct from Hebrew H codes.
    if (aramaic) return lemma ?? const [];
    if (strong == null) return lemma ?? const [];
    final precise = strong
        .where((entry) => normalize(entry.lemma) == word.lemmaKey)
        .toList();
    final entries = precise.isEmpty ? strong : precise;
    if (code != 'G942' && code != 'G943') return entries;

    // UBS groups both senses of βάτος. The annotated Strong code
    // distinguishes the liquid measure from the plant (Dodson).
    return [
      for (final entry in entries)
        if (normalize(entry.lemma) == normalize('βάτος'))
          (
            lemma: entry.lemma,
            senses: [
              for (final sense in entry.senses)
                if (sense.glosses.contains('banho') == (code == 'G943'))
                  if (code == 'G943')
                    (
                      glosses: const ['bato'],
                      definition:
                          'Unidade hebraica de capacidade para líquidos.',
                      comment: sense.comment,
                      domains: sense.domains,
                      references: sense.references,
                      stem: sense.stem,
                    )
                  else
                    sense,
            ],
          )
        else
          entry,
    ];
  }
}

class UbsLexicon {
  UbsLexicon(Map<String, dynamic> data)
    : hebrew = UbsDictionary(data['hebrew'] as List),
      greek = UbsDictionary(data['greek'] as List),
      domains = {
        for (final type in UbsDomainCatalog.values)
          type: (data[type.key] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as List).cast<String>()),
          ),
      };

  final UbsDictionary hebrew;
  final UbsDictionary greek;
  final Map<UbsDomainCatalog, Map<String, List<String>>> domains;
}
