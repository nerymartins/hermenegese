const _hebrewStems = {
  'q': 'Qal',
  'N': 'Nifal',
  'p': 'Piel',
  'P': 'Pual',
  'h': 'Hifil',
  'H': 'Hofal',
  't': 'Hitpael',
  'o': 'Polel',
  'O': 'Polal',
  'r': 'Hitpolel',
  'm': 'Poel',
  'M': 'Poal',
  'k': 'Palel',
  'K': 'Pulal',
  'Q': 'Qal passivo',
  'l': 'Pilpel',
  'L': 'Polpal',
  'f': 'Hitpalpel',
  'D': 'Nitpael',
  'j': 'Pealal',
  'i': 'Pilel',
  'u': 'Hotpaal',
  'c': 'Tifil',
  'v': 'Hishtafel',
  'w': 'Nitpalel',
  'y': 'Nitpoel',
  'z': 'Hitpoel',
};
const _aramaicStems = {
  'q': 'Peal',
  'Q': 'Peil',
  'u': 'Hitpeel',
  'p': 'Pael',
  'P': 'Itpaal',
  'M': 'Hitpaal',
  'a': 'Afél',
  'h': 'Hafél',
  's': 'Safél',
  'e': 'Shafél',
  'H': 'Hofal',
  'i': 'Itpeel',
  't': 'Hishtafel',
  'v': 'Ishtafel',
  'w': 'Hitafel',
  'o': 'Polel',
  'z': 'Itpoel',
  'r': 'Hitpolel',
  'f': 'Hitpalpel',
  'b': 'Hefal',
  'c': 'Tifel',
  'm': 'Poel',
  'l': 'Palpel',
  'L': 'Itpalpel',
  'O': 'Itpolel',
  'G': 'Ittafal',
};
const _westminsterStems = {
  'q': 'Qal',
  'n': 'Nifal',
  'p': 'Piel',
  'P': 'Pual',
  'h': 'Hifil',
  'H': 'Hofal',
  'Q': 'Qal passivo',
  't': 'Hitpael',
  'a': 'Palel',
  'b': 'Pealal',
  'c': 'Pilel',
  'd': 'Pilpel',
  'e': 'Polel',
  'k': 'Poel',
  'm': 'Tifil',
  'f': 'Polal',
  'g': 'Polpal',
  'i': 'Pulal',
  'l': 'Poal',
  'u': 'Hotpaal',
  'v': 'Hitpolel',
  'y': 'Hitpoel',
  'w': 'Hitpalpel',
  's': 'Hishtafel',
  'x': 'Nitpael',
  'N': 'Peal',
  'M': 'Pael',
  'O': 'Peil',
  'A': 'Afél',
  'B': 'Hafél',
  'S': 'Hitpaal',
  'F': 'Hitpeel',
  'G': 'Hitpolel',
  'I': 'Ishtafel',
  'L': 'Itpeel',
  'R': 'Shafél',
  'D': 'Hofal',
  'K': 'Itpaal',
  'V': 'Itpoel',
};
const _conjugations = {
  'p': 'Perfeito (qatal)',
  'q': 'Perfeito consecutivo (weqatal)',
  'i': 'Imperfeito (yiqtol)',
  'w': 'Imperfeito consecutivo (wayyiqtol)',
  'h': 'Coortativo',
  'j': 'Jussivo',
  'v': 'Imperativo',
  'r': 'Particípio ativo',
  's': 'Particípio passivo',
  'a': 'Infinitivo absoluto',
  'c': 'Infinitivo construto',
};
const _classes = {
  'A': 'Adjetivo',
  'C': 'Conjunção',
  'D': 'Advérbio',
  'N': 'Substantivo',
  'P': 'Pronome',
  'R': 'Preposição',
  'S': 'Sufixo',
  'T': 'Partícula',
};
const _person = {'1': '1ª pessoa', '2': '2ª pessoa', '3': '3ª pessoa'};
const _gender = {
  'm': 'masculino',
  'f': 'feminino',
  'b': 'ambos os gêneros',
  'c': 'gênero comum',
};
const _number = {'s': 'singular', 'p': 'plural', 'd': 'dual'};
const _state = {
  'a': 'estado absoluto',
  'c': 'estado construto',
  'd': 'estado determinado',
};

String? hebrewStem(String code) {
  if (code.length < 3 || !const ['H', 'A'].contains(code[0])) return null;
  final stems = code[0] == 'A' ? _aramaicStems : _hebrewStems;
  for (final part in code.substring(1).split('/')) {
    if (part.startsWith('V') && part.length > 1) return stems[part[1]];
  }
  return null;
}

String _features(String tail, List<Map<String, String>> fields) => [
  for (var i = 0; i < fields.length && i < tail.length; i++)
    if (fields[i][tail[i]] case final label?) label,
].join(', ');

String _describePart(
  String part,
  Map<String, String> stems, {
  required bool westminster,
}) {
  if (part.isEmpty) return '';
  if (part[0] == (westminster ? 'v' : 'V') && part.length >= 3) {
    final type = part[2];
    final participle = type == (westminster ? 'P' : 'r') || type == 's';
    final infinitive = type == 'a' || type == 'c';
    final details = infinitive
        ? ''
        : _features(
            part.substring(3),
            participle
                ? [_gender, _number, _state]
                : [_person, _gender, _number],
          );
    return [
      'Verbo',
      if (stems[part[1]] case final stem?) stem,
      if (westminster && type == 'P')
        'Particípio ativo'
      else if (_conjugations[type] case final form?)
        form,
      if (details.isNotEmpty) details,
    ].join(' · ');
  }
  final kind = westminster && part[0] == 'n' ? 'N' : part[0];
  final label = _classes[kind];
  if (label == null) return '';
  final subtype = part.length < 2
      ? null
      : switch (kind) {
          'N' => const {
            'c': 'comum',
            'g': 'gentílico',
            'p': 'próprio',
          }[part[1]],
          'A' => const {
            'c': 'cardinal',
            'o': 'ordinal',
            'g': 'gentílico',
          }[part[1]],
          'S' => const {'p': 'possessivo'}[part[1]],
          'T' ||
          'P' when westminster && part.startsWith('Pa') => 'artigo definido',
          _ => null,
        };
  final details = part.length < 2
      ? ''
      : switch (kind) {
          'N' ||
          'A' => _features(part.substring(2), [_gender, _number, _state]),
          'P' || 'S' when !westminster => _features(part.substring(2), [
            _person,
            _gender,
            _number,
          ]),
          _ => '',
        };
  return [
    label,
    if (subtype != null) subtype,
    if (details.isNotEmpty) details,
  ].join(' · ');
}

/// One conjunction/preposition/article prefix of a Hebrew/Aramaic
/// word: its class label ("Preposição"), Hebrew letter ("ב") and
/// transliteration ("b"), plus the standalone lemma it links to
/// on double-click (see [hebrewPrefixLemma]).
typedef HebrewPrefix = ({
  String kind,
  String letter,
  String translit,
  String lemma,
});

/// Link target for a prefix letter: the standalone word whose
/// lexical analysis the panel should show when the prefix is
/// double-clicked. Prepositions/conjunction/article link to their
/// own entries (בְּ/לְ/כְּ/מִן/וְ/הַ, synthesized from Wiktionary
/// when present in ubs_lexicon.dart). Returns '' when the prefix
/// has no standalone lemma (relative ש).
String hebrewPrefixLemma(String letter) => switch (letter) {
  'ב' => 'בְּ',
  'ל' => 'לְ',
  'כ' => 'כְּ',
  'מ' => 'מִן',
  'ו' => 'וְ',
  'ה' => 'הַ',
  _ => '',
};

/// Prefix letters (conjunction/preposition/article) shown before
/// the head description in "Morfologia da forma", as
/// "Preposição ב (b)", "Conjunção ו (w)", "Artigo ה (h)".
/// Determined from the MorphHB tag segments in order: a bare
/// single-letter C (conjunction), R (preposition) or T (article,
/// including the Td/Ti definite-article forms) segment before the
/// head is a prefix; its Hebrew letter is the first consonant of
/// the surface form (skipping a leading conjunctive ו when the
/// prefix itself is the conjunction, and skipping article ה
/// doubling). Returns null when there is no such prefix.
List<HebrewPrefix> hebrewPrefixes(String form, String code) {
  if (code.isEmpty || !const ['H', 'A'].contains(code[0])) return const [];
  final segments = code.substring(1).split('/');
  // Head = first segment that is not a prefix segment. MorphHB
  // prefixes appear as bare C/R/T and, when the next morpheme
  // follows directly, with a trailing d/t/r attached (Rd = definite
  // preposition, Td/Ti = article, Tr = relative marker).
  bool isPrefixSegment(String seg) =>
      seg == 'C' ||
      seg == 'R' ||
      seg == 'Rd' ||
      seg == 'Tr' ||
      seg.startsWith('Td') ||
      seg.startsWith('Ti') ||
      seg == 'T';
  var headIndex = segments.length;
  for (var i = 0; i < segments.length; i++) {
    if (isPrefixSegment(segments[i])) continue;
    headIndex = i;
    break;
  }
  if (headIndex == 0) return const [];
  // Letters of the surface form (no vowel points/cantillation).
  final letters = form.runes.map((r) => String.fromCharCode(r)).where((ch) {
    final c = ch.codeUnitAt(0);
    return c >= 0x05d0 && c <= 0x05ea;
  }).toList();
  if (letters.isEmpty) return const [];
  final prefixes = <HebrewPrefix>[];
  var letterPos = 0;
  for (var i = 0; i < headIndex; i++) {
    final seg = segments[i];
    final String? kind;
    if (seg == 'C') {
      kind = 'Conjunção';
    } else if (seg == 'R' || seg == 'Rd') {
      kind = 'Preposição';
    } else if (seg == 'Tr') {
      kind = 'Relativo';
    } else if (seg.startsWith('T')) {
      kind = 'Artigo';
    } else {
      return const [];
    }
    if (letterPos >= letters.length) return const [];
    final letter = letters[letterPos];
    final translit = _hebrewLatinLetters[letter] ?? '';
    // Article ה often doubles (הַהוּא): keep pointing at the first.
    prefixes.add((
      kind: kind,
      letter: letter,
      translit: translit,
      lemma: hebrewPrefixLemma(letter),
    ));
    letterPos++;
  }
  return prefixes;
}

/// Joined prefix label ("Preposição ב (b) + Artigo ה (h)"), or null
/// when the word has no conjunction/preposition/article prefix.
String? hebrewPrefixLabel(String form, String code) {
  final prefixes = hebrewPrefixes(form, code);
  if (prefixes.isEmpty) return null;
  return [for (final p in prefixes) '${p.kind} ${p.letter} (${p.translit})']
      .join(' + ');
}

final Map<String, String> _hebrewLatinLetters = {
  'א': 'ʾ',
  'ב': 'b',
  'ג': 'g',
  'ד': 'd',
  'ה': 'h',
  'ו': 'w',
  'ז': 'z',
  'ח': 'ḥ',
  'ט': 'ṭ',
  'י': 'y',
  'כ': 'k',
  'ך': 'k',
  'ל': 'l',
  'מ': 'm',
  'ם': 'm',
  'נ': 'n',
  'ן': 'n',
  'ס': 's',
  'ע': 'ʿ',
  'פ': 'p',
  'ף': 'p',
  'צ': 'ṣ',
  'ץ': 'ṣ',
  'ק': 'q',
  'ר': 'r',
  'ש': 'š',
  'ת': 't',
};

List<String> describeHebrewParsing(String code, {bool westminster = false}) {
  if (code.isEmpty) return [];
  if (westminster) {
    // In Westminster, uppercase P can also introduce an independent particle.
    final particle = const {
      'Pa': 'Artigo definido',
      'Pp': 'Preposição',
      'Pc': 'Conjunção',
      'Po': 'Marcador de objeto direto',
    }[code];
    if (particle != null) return [particle];
    final description = _describePart(
      code,
      _westminsterStems,
      westminster: true,
    );
    return [if (description.isNotEmpty) description];
  }
  if (!const ['H', 'A'].contains(code[0])) return [];
  final stems = code[0] == 'A' ? _aramaicStems : _hebrewStems;
  return [
    for (final part in code.substring(1).split('/'))
      if (_describePart(part, stems, westminster: false) case final text
          when text.isNotEmpty)
        text,
  ];
}

/// Gênero, número e estado de um código MorphHB nominal
/// (substantivo, adjetivo ou nome próprio), em português.
({String gender, String number, String state})? hebrewNominalParsing(
  String code,
) {
  if (code.isEmpty) return null;
  var normalized = code;
  if (const ['H', 'A'].contains(code[0])) normalized = code.substring(1);
  for (final part in normalized.split('/')) {
    if (!part.startsWith('N') && !part.startsWith('A')) continue;
    if (part.length < 3) return null;
    final tail = part.substring(2);
    return (
      gender: tail.isNotEmpty ? (_gender[tail[0]] ?? '') : '',
      number: tail.length > 1 ? (_number[tail[1]] ?? '') : '',
      state: tail.length > 2 ? (_state[tail[2]] ?? '') : '',
    );
  }
  return null;
}

/// Full "Morfologia da forma" line for a Hebrew/Aramaic word: any
/// conjunction/preposition/article prefix is shown with its Hebrew
/// letter and transliteration ("Preposição ב (b)"), followed by
/// the rest of the parsing ("Substantivo · comum · feminino,
/// singular, estado absoluto"). Falls back to [code] alone when
/// the parsing is empty.
String hebrewMorphologyLine(String form, String code) {
  final parts = describeHebrewParsing(code);
  if (parts.isEmpty) return code;
  final prefix = hebrewPrefixLabel(form, code);
  if (prefix == null) return parts.join(' + ');
  // Drop the bare prefix classes from the tail (they are now shown
  // with letter/transliteration); keep the head description.
  final head = parts
      .skipWhile((p) {
        final headWord = p.split(' ').first;
        return headWord == 'Conjunção' ||
            headWord == 'Preposição' ||
            headWord == 'Partícula';
      })
      .join(' + ');
  return head.isEmpty ? prefix : '$prefix + $head';
}

Map<String, Map<String, List<String>>> indexHebrewVerbExamples(
  Iterable<({String reference, String strong, String code})> words,
) {
  final index = <String, Map<String, List<String>>>{};
  for (final word in words) {
    final stem = hebrewStem(word.code);
    if (word.strong.isEmpty || stem == null) continue;
    final examples = index
        .putIfAbsent(word.strong, () => {})
        .putIfAbsent(stem, () => []);
    if (examples.length < 3 && !examples.contains(word.reference)) {
      examples.add(word.reference);
    }
  }
  return index;
}
