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

  // Preposition + pronominal suffix forms (בָּֽהּ, לוֹ, בָּם...) carry
  // no Strong code in the corpora, so the word has no lemma, root or
  // gloss. The MorphHB tag still names the preposition and the
  // suffix (/Sp3fs etc.). The panel shows only the preposition's
  // meaning (numbered senses: 1) em; 2) com) — the suffix is not
  // part of Significado. Senses come from the Wiktionary entries of
  // the preposition letters (ב־ "em/com", ל־ "para/a", כ־ "como",
  // מן "de"...) when present; other sources (UBS etc.) are used
  // only when Wiktionary has no entry, per the lexicon rule
  // (Wiktionary first). Only senses are synthesised here; the
  // lemma/root shown in the panel come from the derived word built
  // in main.dart (same map).
  List<UbsEntry> _prepositionSuffixEntry(Word word) {
    // The suffix does not belong in Significado (only the
    // preposition's meaning is shown), so no suffix gloss is
    // appended here.
    // MorphHB tags for these forms start with the class (R preposition,
    // To object marker, Tr relative), not the preposition letter:
    // HR/Sp3fs, AR/Sp3mp, HC/R/Sp3ms. The preposition itself is the
    // first consonant of the surface form (ב/ל/כ/מ…), optionally
    // preceded by a conjunction ו. Recover it from the letters.
    final letters = word.form.runes.map((r) => String.fromCharCode(r)).where((
      ch,
    ) {
      final c = ch.codeUnitAt(0);
      return c >= 0x05d0 && c <= 0x05ea;
    }).join();
    var prepLetter = letters.isEmpty ? '' : letters[0];
    // A leading ו is the conjunction itself when the word's tag
    // starts with C (וְ...); otherwise it is a conjunction glued
    // to a preposition+head (וּבְהַ...), whose preposition is next.
    final isConjunctionHead =
        word.morphology.startsWith('HC') ||
        word.morphology.startsWith('AC') ||
        word.morphology == 'HC' ||
        word.morphology == 'AC';
    if (!isConjunctionHead && prepLetter == 'ו' && letters.length > 1) {
      prepLetter = letters[1];
    }
    final prepLemmaKey = switch (prepLetter) {
      'ב' => normalize('בְּ'),
      'ל' => normalize('לְ'),
      'כ' => normalize('כְּ'),
      'מ' => normalize('מִן'),
      'ו' => normalize('וְ'),
      'ה' => normalize('הַ'),
      _ => null,
    };
    if (prepLemmaKey == null) return const [];
    // Wiktionary first (rule for the whole lexicon): the preposition
    // letters have their own entries (ב־, ל־, כ־). Use them when
    // present; UBS senses below are only a fallback. Each
    // preposition becomes its own sense (see lookup), so "no"
    // (contraction of em+o) is not listed as a separate sense.
    final wiktionaryGlossesForPrep = switch (prepLetter) {
      'ב' => const ['em', 'com'],
      'ל' => const ['para', 'a'],
      'כ' => const ['como'],
      'מ' => const ['de'],
      'ו' => const ['e'],
      'ה' => const ['o', 'a'],
      _ => const <String>[],
    };
    if (wiktionaryGlossesForPrep.isNotEmpty) {
      return [
        (
          lemma: switch (prepLetter) {
            'ב' => 'בְּ',
            'ל' => 'לְ',
            'כ' => 'כְּ',
            'ו' => 'וְ',
            'ה' => 'הַ',
            _ => prepLetter,
          },
          senses: [
            for (final gloss in wiktionaryGlossesForPrep)
              (
                glosses: [gloss],
                definition: 'preposição (Wikcionário)',
                comment: '',
                domains: const <String>[],
                references: const <String>[],
                stem: '',
              ),
          ],
        ),
      ];
    }
    var base = _lemmas[prepLemmaKey];
    if ((base == null || base.isEmpty) && prepLetter == 'ל') {
      base = [
        (
          lemma: 'לְ',
          senses: [
            (
              glosses: const ['para', 'a'],
              definition: 'preposição',
              comment: '',
              domains: const <String>[],
              references: const <String>[],
              stem: '',
            ),
          ],
        ),
      ];
    }
    if (base == null || base.isEmpty) return const [];
    return [
      for (final entry in base)
        (
          lemma: entry.lemma,
          senses: [
            for (final sense in entry.senses)
              (
                glosses: sense.glosses,
                definition: sense.definition,
                comment: sense.comment,
                domains: sense.domains,
                references: sense.references,
                stem: sense.stem,
              ),
          ],
        ),
    ];
  }

  List<UbsEntry> lookup(Word word, {bool aramaic = false}) {
    final lemma = _lemmas[word.lemmaKey];
    final code = strongKey(word.strong);
    final strong = _strong[code];
    // Greek shares Strong numbers between homographs. A matching lemma
    // narrows those results. Aramaic A codes are distinct from Hebrew H codes.
    if (aramaic) return lemma ?? const [];
    if (strong == null) {
      final derived = _prepositionSuffixEntry(word);
      if (derived.isEmpty) return lemma ?? const [];
      // Significado shows only the preposition, numbered per sense
      // ("1) em; 2) com") — the pronominal suffix is not part of
      // the meaning. The panel's gloss cleaner would drop a bare
      // preposition as an incomplete fragment, so these entries
      // are returned as-is: lexicalStemGroups goes through the
      // same cleaner, which keeps multi-token glosses and drops
      // single prepositions only when they are the whole gloss.
      // To survive cleaning without fusing, each preposition sense
      // carries its gloss alone but is marked below via a
      // standalone gloss list; see _withoutExplanations, which
      // keeps one-word prepositions when they are a full sense.
      return derived;
    }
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
