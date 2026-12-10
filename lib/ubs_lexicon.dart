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

  // Preposition + pronominal suffix forms (בָּֽהּ "nela", לוֹ "para ele",
  // בָּם "neles"...) carry no Strong code in the corpora, so the word
  // has no lemma, root or gloss. The MorphHB tag still names the
  // preposition (B/L/K/M… = ב/ל/כ/מ) and the suffix (/Sp3fs etc.).
  // Senses come from the Wiktionary entries of the preposition
  // letters (ב־ "em/no/com", ל־ "para/a", כ־ "como") when present;
  // other sources (UBS etc.) are used only when Wiktionary has no
  // entry, per the lexicon rule (Wiktionary first). The suffix gloss
  // is appended per person/gender/number. Only senses are
  // synthesised here; the lemma/root shown in the panel come from
  // the derived word built in main.dart (same map).
  static const _suffixGlosses = <String, String>{
    'Sp1cs': 'me',
    'Sp1cp': 'nós',
    'Sp2ms': 'ti',
    'Sp2fs': 'ti',
    'Sp2mp': 'vós',
    'Sp2fp': 'vós',
    'Sp3ms': 'ele',
    'Sp3fs': 'ela',
    'Sp3mp': 'eles',
    'Sp3fp': 'elas',
    'Sd': 'ele',
    'Sh': 'o',
  };

  String? _suffixGlossFor(Word word) {
    final key = _suffixKey(word.morphology);
    return key == null ? null : _suffixGlosses[key];
  }

  String? _suffixKey(String morphology) {
    for (final segment in morphology.split('/')) {
      if (segment.startsWith('Sp') ||
          segment.startsWith('Sd') ||
          segment == 'Sh') {
        return segment;
      }
    }
    return null;
  }

  List<UbsEntry> _prepositionSuffixEntry(Word word) {
    final suffix = _suffixKey(word.morphology);
    final suffixGloss = suffix == null ? null : _suffixGlosses[suffix];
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
    if (prepLetter == 'ו' && letters.length > 1) {
      prepLetter = letters[1];
    }
    final prepLemmaKey = switch (prepLetter) {
      'ב' => normalize('בְּ'),
      'ל' => normalize('לְ'),
      'כ' => normalize('כְּ'),
      'מ' => normalize('מִן'),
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
      _ => const <String>[],
    };
    if (wiktionaryGlossesForPrep.isNotEmpty) {
      return [
        (
          lemma: switch (prepLetter) {
            'ב' => 'בְּ',
            'ל' => 'לְ',
            'כ' => 'כְּ',
            _ => prepLetter,
          },
          senses: [
            (
              glosses: suffixGloss == null
                  ? wiktionaryGlossesForPrep
                  : [...wiktionaryGlossesForPrep, suffixGloss],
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
                glosses: suffixGloss == null
                    ? sense.glosses
                    : [...sense.glosses, suffixGloss],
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
      // The panel's gloss cleaner drops bare prepositions/articles
      // ("em", "no", "a", "com"...) as incomplete fragments, which
      // would hide the preposition itself. Give each preposition its
      // own numbered sense, with the suffix inside that sense
      // ("1) em ela; 2) com ela"), so the preposition survives
      // cleaning as part of a complete gloss and the senses stay
      // numbered instead of fused with "/" or with contractions
      // like "no" (em+o) listed as if it were a separate sense.
      // The standalone suffix gloss that the synthesized entry also
      // carries is skipped here (it is already inside each sense).
      final suffixGloss = _suffixGlossFor(word);
      return [
        for (final entry in derived)
          (
            lemma: entry.lemma,
            senses: [
              for (final sense in entry.senses)
                for (final gloss in sense.glosses)
                  if (gloss.trim().isNotEmpty &&
                      gloss.trim().toLowerCase() !=
                          suffixGloss?.toLowerCase() &&
                      !const {
                        'a',
                        'o',
                        'e',
                      }.contains(gloss.trim().toLowerCase()))
                    (
                      glosses: suffixGloss == null
                          ? [gloss]
                          : ['$gloss $suffixGloss'],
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
