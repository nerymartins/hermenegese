import 'dart:convert';

// Preserve the source text and fold diacritics only in the search index.
const _accented =
    'àáâãäåāăąçćĉċčèéêëēĕėęěìíîïĩīĭįñńņňòóôõöōŏőùúûüũūŭůűųýÿŷďĝğġģĥĵķĺļľŕŗřśŝşšţťŵźżžʹ;΅῁῭΅·ΐίϊἰἱἲἳἴἵἶἷὶίιῐῑῒΐῖῗάἀἁἂἃἄἅἆἇὰάᾀᾁᾂᾃᾄᾅᾆᾇᾰᾱᾲᾳᾴᾶᾷέἐἑἒἓἔἕὲέήἠἡἢἣἤἥἦἧὴήᾐᾑᾒᾓᾔᾕᾖᾗῂῃῄῆῇΰϋύὐὑὒὓὔὕὖὗὺύῠῡῢΰῦῧόὀὁὂὃὄὅὸόώὠὡὢὣὤὥὦὧὼώᾠᾡᾢᾣᾤᾥᾦᾧῲῳῴῶῷϓϔ῍῎῏῝῞῟ῤῥ`´ς';
const _plain =
    'aaaaaaaaaccccceeeeeeeeeiiiiiiiinnnnoooooooouuuuuuuuuuyyydgggghjklllrrrssssttwzzzʹ;¨¨¨¨·ιιιιιιιιιιιιιιιιιιιιααααααααααααααααααααααααααεεεεεεεεεηηηηηηηηηηηηηηηηηηηηηηηηυυυυυυυυυυυυυυυυυυυοοοοοοοοοωωωωωωωωωωωωωωωωωωωωωωωωϒϒ᾿᾿᾿῾῾῾ρρ`´σ';
final _folding = {
  for (var i = 0; i < _accented.length; i++)
    _accented.codeUnitAt(i): _plain.codeUnitAt(i),
  'ḥ'.codeUnitAt(0): 'h'.codeUnitAt(0),
  'ṣ'.codeUnitAt(0): 's'.codeUnitAt(0),
  'ṭ'.codeUnitAt(0): 't'.codeUnitAt(0),
  'ə'.codeUnitAt(0): 'e'.codeUnitAt(0),
};
final _marks = RegExp(
  r'[\u0300-\u036f\u0591-\u05bd\u05bf\u05c1\u05c2\u05c4\u05c5\u05c7]',
);
final _whitespace = RegExp(r'\s+');
final _tokens = RegExp(r"[\p{L}\p{N}]+(?:'[\p{L}\p{N}]+)*", unicode: true);
final _reference = RegExp(r'^(.*) (\d+):(\d+)$');

String normalize(String value) => String.fromCharCodes(
  value
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll(_marks, '')
      .codeUnits
      .map((unit) => _folding[unit] ?? unit),
).trim().replaceAll(_whitespace, ' ');

final _strongPadding = RegExp(r'^([HGA])0+(?=\d)');

String strongKey(String code) => code.trim().toUpperCase().replaceFirstMapped(
  _strongPadding,
  (match) => match[1]!,
);

Iterable<String> tokenize(String value) =>
    _tokens.allMatches(normalize(value)).map((match) => match.group(0)!);

enum SearchMode { passage, boolean, lemma, morphology, strong }

String requiredText(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Preencha o campo "$field" com texto.');
  }
  return value.trim();
}

class Word {
  Word(
    this.form,
    this.lemma,
    this.gloss,
    this.morphology, {
    this.strong = '',
    this.transliteration = '',
  });

  Word.fromJson(Map<String, dynamic> json)
    : form = requiredText(json['forma'], 'forma'),
      lemma = (json['lema'] as String?) ?? '',
      gloss = (json['glosa'] as String?) ?? '',
      morphology = (json['morfologia'] as String?) ?? '',
      strong = (json['strong'] as String?) ?? '',
      transliteration = (json['transliteracao'] as String?) ?? '';

  Map<String, dynamic> toJson() => {
    'forma': form,
    'lema': lemma,
    'glosa': gloss,
    'morfologia': morphology,
    'strong': strong,
    'transliteracao': transliteration,
  };

  final String form, lemma, gloss, morphology, strong, transliteration;
  late final String lemmaKey = normalize(lemma);
  late final List<String> morphologyKeys = [
    normalize(morphology),
    if (morphology.contains('/') && morphology.isNotEmpty)
      ...morphology
          .split('/')
          .skip(1)
          .map((part) => normalize('${morphology[0]}$part')),
  ];
}

class Verse {
  Verse(
    this.reference,
    this.text, [
    this.words = const [],
    this.hasPositionalWords = false,
  ]);

  Verse.fromJson(Map<String, dynamic> json)
    : hasPositionalWords = json['palavrasPosicionais'] == true,
      reference = requiredText(json['referencia'], 'referencia'),
      text = requiredText(json['texto'], 'texto'),
      words = List.unmodifiable(
        ((json['palavras'] ?? []) as List).map(
          (item) => Word.fromJson(item as Map<String, dynamic>),
        ),
      );

  Map<String, dynamic> toJson() => {
    'referencia': reference,
    'texto': text,
    if (hasPositionalWords) 'palavrasPosicionais': true,
    if (words.isNotEmpty) 'palavras': [for (final word in words) word.toJson()],
  };

  final String reference, text;
  final List<Word> words;
  late final key = normalize(reference);
  late final textKey = normalize(text);
  late final address = _reference.firstMatch(reference);
  String get book => address?.group(1) ?? '';
  String get chapter => address == null ? '' : '$book ${address!.group(2)}';
  final bool hasPositionalWords;
  late final tokens = _tokens
      .allMatches(textKey)
      .map((match) => match.group(0)!)
      .toList();
  late final tokenSet = tokens.toSet();
}

class Library {
  final Map<String, Map<String, Verse>> editions = {};

  final rightToLeft = <String>{};
  final sources = <String, String>{};
  final crossReferences = <String, List<String>>{};
  final treasuryReferences = <String, List<String>>{};
  final wlcEditions = <String>{};
  final wlcVersification = <String, String>{};
  final lxxEditions = <String>{};
  final lxxVersification = <String, List<String>>{};

  late final _wlcByStandard = _indexReferences(
    wlcVersification.map((key, value) => MapEntry(key, [normalize(value)])),
  );
  late final _lxxByStandard = _indexReferences(lxxVersification);
  late final _lxxBooks = {
    for (final key in lxxVersification.keys) _bookKey(key),
  };

  String _bookKey(String reference) {
    final end = reference.lastIndexOf(' ');
    return end < 0 ? reference : reference.substring(0, end);
  }

  Map<String, List<String>> _indexReferences(
    Map<String, List<String>> references,
  ) {
    final index = <String, List<String>>{};
    for (final item in references.entries) {
      for (final key in item.value) {
        (index[key] ??= []).add(item.key);
      }
    }
    return index;
  }

  List<Verse> equivalentVerses(Verse verse, String source, String target) {
    final corpus = editions[target];
    if (corpus == null) return [];
    final fromHebrew = wlcEditions.contains(source);
    final toHebrew = wlcEditions.contains(target);
    final fromLxx = lxxEditions.contains(source);
    final toLxx = lxxEditions.contains(target);
    if (fromHebrew == toHebrew && fromLxx == toLxx) {
      return [if (corpus[verse.key] case final reading?) reading];
    }

    final standard = fromLxx
        ? lxxVersification[verse.key] ??
              (_lxxBooks.contains(normalize(verse.book))
                  ? const <String>[]
                  : [verse.key])
        : fromHebrew && wlcVersification.containsKey(verse.key)
        ? [normalize(wlcVersification[verse.key]!)]
        : fromHebrew && _wlcByStandard.containsKey(verse.key)
        ? const <String>[]
        : [verse.key];
    final keys = <String>{
      for (final key in standard)
        if (toLxx)
          ...(_lxxByStandard[key] ??
              (_lxxBooks.contains(_bookKey(key)) ? const <String>[] : [key]))
        else if (toHebrew) ...[
          if (_wlcByStandard[key] case final hebrew?)
            ...hebrew
          else if (!wlcVersification.containsKey(key))
            key,
        ] else
          key,
    };
    return [
      for (final key in keys)
        if (corpus[key] case final reading?) reading,
    ];
  }

  Verse? equivalentVerse(Verse verse, String source, String target) =>
      equivalentVerses(verse, source, target).firstOrNull;

  List<Verse> passage(String edition, String citation) {
    final match = RegExp(r'^(.* \d+:)(\d+)(?:[-–](\d+))?$')
        .firstMatch(citation.trim());
    final verses = editions[edition];
    if (match == null || verses == null) return [];
    final prefix = normalize(match.group(1)!);
    final first = int.parse(match.group(2)!);
    final last = int.parse(match.group(3) ?? match.group(2)!);
    if (last < first || last - first > 150) return [];
    return [
      for (var i = first; i <= last; i++)
        if (verses['$prefix$i'] case final verse?) verse,
    ];
  }

  void addCorpus(
    String name,
    List<dynamic> rows, {
    Map<String, dynamic> lexicon = const {},
    Map<String, dynamic> annotations = const {},
    bool rtl = false,
    required String source,
  }) {
    final verses = <String, Verse>{};
    for (final row in rows.cast<List>()) {
      final words = <Word>[];
      final tokens = (row.length == 3 ? row[2] : annotations[row[0]]) as List?;
      if (tokens != null) {
        for (final token in tokens.cast<List>()) {
          final [form as String, number as String, tag as String] = token;
          final entry = lexicon[number] as List?;
          words.add(
            Word(
              form,
              entry?[0] as String? ?? '',
              entry?[1] as String? ?? '',
              tag,
              transliteration: entry != null && entry.length > 2
                  ? entry[2] as String
                  : '',
              strong: number.isEmpty ? '' : '${rtl ? 'H' : 'G'}$number',
            ),
          );
        }
      }
      final verse = Verse(
        row[0] as String,
        row[1] as String,
        words,
        words.isNotEmpty,
      );
      if (verses.containsKey(verse.key)) {
        throw FormatException('Referência repetida: ${verse.reference}.');
      }
      verses[verse.key] = verse;
    }
    editions[name] = verses;
    sources[name] = source;
    if (rtl) rightToLeft.add(name);
  }

  String importEdition(String source) {
    try {
      final json = jsonDecode(source) as Map<String, dynamic>;
      final name = requiredText(json['edicao'], 'edicao');
      final verses = <String, Verse>{};
      for (final item in json['versiculos'] as List) {
        final verse = Verse.fromJson(item as Map<String, dynamic>);
        final key = normalize(verse.reference);
        if (verses.containsKey(key)) {
          throw FormatException('Referência repetida: ${verse.reference}.');
        }
        verses[key] = verse;
      }
      if (verses.isEmpty) throw const FormatException('A edição está vazia.');
      if (editions.containsKey(name)) {
        throw FormatException('Já existe uma edição chamada "$name".');
      }
      final metadata = [
        for (final field in [
          'fonte',
          'source',
          'autor',
          'editora',
          'licenca',
          'copyright',
          'url',
          'adaptacao',
        ])
          if (json[field] case final String value when value.trim().isNotEmpty)
            value.trim(),
      ];
      if (metadata.isNotEmpty) sources[name] = metadata.join('\n');
      editions[name] = verses;
      if (json['direcao'] == 'rtl') rightToLeft.add(name);
      return name;
    } on TypeError {
      throw const FormatException(
        'Estrutura inválida. Confira o modelo de importação.',
      );
    }
  }

  List<Verse> search(
    String edition,
    String query, {
    SearchMode mode = SearchMode.passage,
    String? book,
  }) {
    final needle = normalize(query);
    final exactReference = _reference.hasMatch(needle);
    final alternatives = mode == SearchMode.boolean && needle.isNotEmpty
        ? _booleanGroups(needle)
        : const <List<({String text, bool excluded, bool phrase})>>[];
    bool matches(Verse verse) {
      if (book != null && verse.book != book) return false;
      if (needle.isEmpty) return true;
      return switch (mode) {
        SearchMode.passage =>
          exactReference
              ? verse.key == needle
              : verse.key.contains(needle) || verse.textKey.contains(needle),
        SearchMode.lemma => verse.words.any((word) => word.lemmaKey == needle),
        SearchMode.morphology => verse.words.any(
          (word) => word.morphologyKeys.any((code) => code.startsWith(needle)),
        ),
        SearchMode.strong => verse.words.any(
          (word) => normalize(word.strong) == needle,
        ),
        SearchMode.boolean => alternatives.any(
          (group) => group.every((term) {
            final found = term.phrase
                ? verse.textKey.contains(term.text)
                : verse.tokenSet.contains(term.text);
            return term.excluded ? !found : found;
          }),
        ),
      };
    }

    return (editions[edition]?.values ?? const <Verse>[])
        .where(matches)
        .toList();
  }
}

final _booleanToken = RegExp(r'-?"[^"]+"|\||-?[\p{L}\p{N}]+', unicode: true);

List<List<({String text, bool excluded, bool phrase})>> _booleanGroups(
  String query,
) {
  final groups = <List<({String text, bool excluded, bool phrase})>>[[]];
  for (final match in _booleanToken.allMatches(query)) {
    var token = match.group(0)!;
    if (token == '|') {
      if (groups.last.isNotEmpty) groups.add([]);
      continue;
    }
    final excluded = token.startsWith('-');
    if (excluded) token = token.substring(1);
    final phrase = token.startsWith('"');
    groups.last.add((
      text: phrase ? token.substring(1, token.length - 1) : token,
      excluded: excluded,
      phrase: phrase,
    ));
  }
  return groups.where((group) => group.isNotEmpty).toList();
}
