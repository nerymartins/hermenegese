import 'library.dart';

const ubsCredit =
    'United Bible Societies, 2023 · CC BY-SA 4.0 · tradução para português';

typedef UbsSense = ({
  List<String> glosses,
  String definition,
  String comment,
  List<String> domains,
  List<String> references,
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
            ),
        ],
      );
      _lemmas.putIfAbsent(normalize(lemma), () => []).add(entry);
      for (final code in (row[1] as List).cast<String>()) {
        _strong.putIfAbsent(_strongKey(code), () => []).add(entry);
      }
    }
  }

  final _lemmas = <String, List<UbsEntry>>{};
  final _strong = <String, List<UbsEntry>>{};

  static String _strongKey(String code) => code
      .trim()
      .toUpperCase()
      .replaceFirstMapped(RegExp(r'^([HGA])0+(?=\d)'), (match) => match[1]!);

  List<UbsEntry> lookup(Word word, {bool aramaic = false}) {
    final lemma = _lemmas[word.lemmaKey];
    final strong = _strong[_strongKey(word.strong)];
    // Greek shares Strong numbers between homographs. A matching lemma
    // narrows those results. Aramaic A codes are distinct from Hebrew H codes.
    if (aramaic) return lemma ?? const [];
    if (strong == null) return lemma ?? const [];
    final precise = strong
        .where((entry) => normalize(entry.lemma) == word.lemmaKey)
        .toList();
    return precise.isEmpty ? strong : precise;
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
