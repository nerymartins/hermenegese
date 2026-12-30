import 'book_names.dart';
import 'library.dart';
import 'token_condition.dart';
import 'word_matching.dart';

typedef VersePredicate = bool Function(Verse verse);
typedef _Query = Set<int> Function(List<Verse> verses);
typedef _Token = ({String form, Word? word});
typedef _TokenPredicate = bool Function(_Token token);

_Query _onVerse(VersePredicate predicate) =>
    (verses) => {
      for (final (index, verse) in verses.indexed)
        if (predicate(verse)) index,
    };

bool _neighbors(List<Verse> verses, int a, int b, int distance) =>
    (a - b).abs() <= distance && verses[a].book == verses[b].book;

int _distance(String input) {
  final value = int.tryParse(input);
  if (value == null || value > 9999) {
    throw const FormatException('Informe uma distância de 0 a 9999.');
  }
  return value;
}

class SearchCommand {
  const SearchCommand(this.source, this._query, [this.highlights]);

  final SearchHighlight? highlights;

  static bool isExplicit(String input) => RegExp(
    r"^(?:[./('’;~]|(?:lema|strong|morf):)",
    caseSensitive: false,
  ).hasMatch(input.trim());

  factory SearchCommand.parse(String input) {
    final text = input.trim();
    if (text.isEmpty) return SearchCommand('', _onVerse((_) => true));
    if (hebrewLetters(text) == text) {
      return SearchCommand(
        text,
        _onVerse((verse) => verse.tokenSet.contains(text)),
        SearchHighlight.tokens([_tokenCondition(text)]),
      );
    }
    final strongOnly = RegExp(r'^\.(0?)([1-9]\d*)$').firstMatch(text);
    if (strongOnly != null) {
      final prefix = strongOnly[1]!.isEmpty ? 'G' : 'H';
      final match = _tokenCondition('strong:$prefix${strongOnly[2]}');
      return SearchCommand(
        text,
        _onVerse(
          (verse) =>
              verse.words.any((word) => match((form: word.form, word: word))),
        ),
        SearchHighlight.tokens([match]),
      );
    }
    final prefix = text[0];
    if (prefix == '~') {
      final pattern = text.substring(1).trimLeft();
      if (pattern.isEmpty)
        throw const FormatException('Digite a expressão regular.');
      final regex = RegExp(pattern, unicode: true);
      return SearchCommand(
        text,
        _onVerse((verse) => regex.hasMatch(verse.text)),
        SearchHighlight.regex(regex),
      );
    }
    if (const ["'", '’', ';'].contains(prefix)) {
      final phrase = _Phrase(text.substring(1), linear: prefix == ';');
      return SearchCommand(text, phrase.search, phrase.highlight);
    }
    if (!isExplicit(text))
      return SearchCommand(text, null, SearchHighlight.literal(text));
    final parser = _CommandParser(
      prefix == '.' || prefix == '/' ? text.substring(1) : text,
      lemmaSearch: prefix == '.',
    );
    final query = prefix == '('
        ? parser.readCompound()
        : parser.readGroup(any: prefix == '/');
    if (!parser.atEnd) {
      throw const FormatException(
        'Há um parêntese de fechamento sem abertura.',
      );
    }
    return SearchCommand(
      text,
      query,
      SearchHighlight.tokens(parser.highlights, phrases: parser.phrases),
    );
  }

  final String source;
  final _Query? _query;

  List<Verse> search(
    Library library,
    String edition, {
    String? book,
    VersePredicate? within,
  }) {
    final editionVerses = library.editions[edition]?.values ?? const <Verse>[];
    if (_query case final query?) {
      if (book == null && within == null) {
        final verses = editionVerses.toList();
        final hits = query(verses);
        return [
          for (final (i, verse) in verses.indexed)
            if (hits.contains(i)) verse,
        ];
      }
      final found = <Verse>[];
      final segment = <Verse>[];
      void collect() {
        if (segment.isEmpty) return;
        final hits = query(segment);
        for (final (i, verse) in segment.indexed) {
          if (hits.contains(i)) found.add(verse);
        }
        segment.clear();
      }

      for (final verse in editionVerses) {
        if ((book == null || verse.book == book) &&
            (within == null || within(verse))) {
          segment.add(verse);
        } else {
          collect();
        }
      }
      collect();
      return found;
    }
    final citation = canonicalCitation(source);
    final normalized = normalize(citation);
    final interval = RegExp(r'^(.*?)\s+(\d+):(\d+)\s*[-–]\s*(?:(\d+):)?(\d+)$')
        .firstMatch(normalized);
    if (interval != null) {
      final firstChapter = int.tryParse(interval[2]!);
      final firstVerse = int.tryParse(interval[3]!);
      final lastChapter = int.tryParse(interval[4] ?? interval[2]!);
      final lastVerse = int.tryParse(interval[5]!);
      if (firstChapter == null ||
          firstVerse == null ||
          lastChapter == null ||
          lastVerse == null)
        return [];
      return editionVerses.where((verse) {
        if (normalize(verse.book) != interval[1] ||
            (book != null && verse.book != book))
          return false;
        final address = verse.address!;
        final chapter = int.tryParse(address[2]!);
        final verseNumber = int.tryParse(address[3]!);
        if (chapter == null || verseNumber == null) return false;
        return chapter >= firstChapter &&
            chapter <= lastChapter &&
            (chapter != firstChapter || verseNumber >= firstVerse) &&
            (chapter != lastChapter || verseNumber <= lastVerse);
      }).toList();
    }
    if (RegExp(r'\s\d+$').hasMatch(normalized)) {
      final chapter = editionVerses
          .where(
            (verse) =>
                (book == null || verse.book == book) &&
                normalize(verse.chapter) == normalized,
          )
          .toList();
      if (chapter.isNotEmpty ||
          biblicalBook(citation.replaceFirst(RegExp(r'\s+\d+$'), '')) != null)
        return chapter;
    }
    if (editionVerses.where((verse) => verse.key == normalized).firstOrNull
        case final exact?)
      return [exact];
    if (RegExp(r'\d:\d+$').hasMatch(citation)) return [];
    final results = library.search(edition, citation, book: book);
    return within == null ? results : results.where(within).toList();
  }
}

class _Phrase {
  _Phrase(String input, {bool linear = false}) {
    final context = RegExp(r';\s*(\d+)\s*$').firstMatch(input);
    if (context != null && !linear) {
      throw const FormatException(
        'Use ; no início para uma frase entre versículos.',
      );
    }
    span = context == null ? 0 : _distance(context[1]!);
    final value = context == null ? input : input.substring(0, context.start);
    terms = value.trim().split(RegExp(r'\s+'));
    if (terms.first.isEmpty) {
      throw const FormatException('Digite uma expressão depois do operador.');
    }
    for (final term in terms) {
      final gap = RegExp(r'^\*(\d+)$').firstMatch(term);
      if (gap != null) {
        steps.add((gap: _distance(gap[1]!), match: null));
      } else {
        final negative = term.startsWith('!');
        final raw = negative ? term.substring(1) : term;
        final match = _tokenCondition(raw);
        steps.add((
          gap: null,
          match: negative
              ? (token) =>
                    (!_isAnnotated(raw) || token.word != null) && !match(token)
              : match,
        ));
      }
    }
    annotated = terms.any(_isAnnotated);
  }

  late final List<String> terms;
  late final int span;
  late final bool annotated;
  final steps = <({int? gap, _TokenPredicate? match})>[];

  SearchHighlight get highlight => span == 0
      ? SearchHighlight.tokens(const [], phrases: [this])
      : SearchHighlight.tokens(_phraseHighlights(terms.join(' ')).toList());

  Set<int> endsAt(List<_Token> window, int start) {
    var candidates = {start};
    for (final step in steps) {
      candidates = {
        for (final position in candidates)
          if (step.gap case final gap?)
            for (var j = 0; j <= gap && position + j <= window.length; j++)
              position + j
          else if (position < window.length && step.match!(window[position]))
            position + 1,
      };
      if (candidates.isEmpty) break;
    }
    return candidates;
  }

  Set<int> search(List<Verse> verses) {
    final rows = [
      for (final verse in verses)
        if (annotated && verse.hasPositionalWords)
          [
            for (final word in verse.words)
              (form: word.form, word: word as Word?),
          ]
        else
          [for (final form in verse.tokens) (form: form, word: null as Word?)],
    ];
    final hits = <int>{};
    for (var i = 0; i < rows.length; i++) {
      final window = [...rows[i]];
      for (
        var j = i + 1;
        j < rows.length && _neighbors(verses, i, j, span);
        j++
      ) {
        window.addAll(rows[j]);
      }
      for (var start = 0; start < rows[i].length; start++) {
        if (endsAt(window, start).any((end) => end > start)) {
          hits.add(i);
          break;
        }
      }
    }
    return hits;
  }
}

bool _isAnnotated(String term) =>
    term.contains('@') ||
    term.contains('%') ||
    RegExp(r'^!?(?:lema|morf|strong):', caseSensitive: false).hasMatch(term);

_TokenPredicate _tokenCondition(String raw) {
  final pair = RegExp(r'^([^@%]*)[@%](.+)$').firstMatch(raw);
  if (pair != null) {
    final wordPattern = pair[1]!.isEmpty ? '*' : pair[1]!;
    final tag = pair[2]!;
    final negative = tag.startsWith('!');
    final value = negative ? tag.substring(1) : tag;
    final strong = RegExp(
      r'^[HG]?0*([1-9]\d*)$',
      caseSensitive: false,
    ).firstMatch(value);
    final morphology = strong == null && value != '-' && value != '*';
    final form = TokenCondition(TokenField.form, wordPattern);
    final lemma = TokenCondition(TokenField.lemma, wordPattern);
    final morph = morphology
        ? TokenCondition(TokenField.morphology, value)
        : null;
    final prefix = value.toUpperCase().startsWith('H')
        ? 'H'
        : value.toUpperCase().startsWith('G')
        ? 'G'
        : '[HG]';
    final strongMatcher = strong == null
        ? null
        : RegExp(
            '^$prefix'
            '0*${strong[1]}'
            r'$',
          );
    return (token) {
      final word = token.word;
      if (word == null ||
          (raw.contains('%') && !word.morphology.startsWith('A'))) {
        return false;
      }
      final tagged = switch (value) {
        '-' => word.strong.isEmpty,
        '*' => word.strong.isNotEmpty,
        _ when strongMatcher != null => strongMatcher.hasMatch(word.strong),
        _ => morph!.matches(token),
      };
      return (negative ? !tagged : tagged) &&
          (wordPattern == '*' || (morphology ? lemma : form).matches(token));
    };
  }
  final fieldMatch = RegExp(
    r'^(lema|strong|morf):(.*)$',
    caseSensitive: false,
  ).firstMatch(raw);
  final field = switch (fieldMatch?[1]?.toLowerCase()) {
    'lema' => TokenField.lemma,
    'strong' => TokenField.strong,
    'morf' => TokenField.morphology,
    _ => TokenField.form,
  };
  final value =
      fieldMatch?[2] ?? raw.replaceAll(RegExp(r'^[,:"“”]+|[.,:;“”"]+$'), '');
  if (value.isEmpty)
    throw const FormatException('Informe o termo da consulta.');
  return TokenCondition(field, value).matches;
}

class _CommandParser {
  _CommandParser(String text, {bool lemmaSearch = false})
    : tokens = _split(text),
      _lemmaSearch = lemmaSearch;

  // BibleWorks: a leading '.' searches by lemma (all inflected forms
  // of the lemma in annotated texts); '/' searches the exact form.
  bool _lemmaSearch;

  final List<String> tokens;
  int index = 0;
  final highlights = <_TokenPredicate>[];
  final phrases = <_Phrase>[];

  _Query readPhrase(String input, {bool linear = false}) {
    final phrase = _Phrase(input, linear: linear);
    if (collecting) {
      if (phrase.span == 0) {
        phrases.add(phrase);
      } else {
        highlights.addAll(phrase.highlight.tokens);
      }
    }
    return phrase.search;
  }

  bool collecting = true;
  void _readWithHighlight(bool enabled, void Function() read) {
    final previous = collecting;
    collecting = previous && enabled;
    try {
      read();
    } finally {
      collecting = previous;
    }
  }

  bool get atEnd => index >= tokens.length;
  String? get next => atEnd ? null : tokens[index];

  static List<String> _split(String text) {
    if (text.split('"').length.isEven) {
      throw const FormatException('Feche a expressão com aspas duplas.');
    }
    return RegExp(
      r""" "[^"]*" | ;\s*\d+ | [()./;!\-'] | [^\s()".\/;!\-'][^\s()".\/;!]*(?:(?<=@)![^\s()]+)? """
          .replaceAll(' ', ''),
    ).allMatches(text).map((match) => match[0]!).toList();
  }

  _Query readCompound() {
    var left = readParenthesized(0);
    while (!atEnd) {
      var operator = next;
      if (!const ['.', '/', '!'].contains(operator)) {
        throw const FormatException(
          'Separe os grupos compostos com ponto, barra ou exclamação.',
        );
      }
      index++;
      if (operator == '.' && next == '!') {
        operator = '!';
        index++;
      }
      final distance = int.tryParse(next ?? '') == null
          ? 0
          : _distance(tokens[index++]);
      late final _Query right;
      _readWithHighlight(operator != '!', () => right = readParenthesized(0));
      final previous = left;
      left = (verses) {
        final first = previous(verses);
        final second = right(verses);
        if (operator == '/') return first.union(second);
        if (distance == 0) {
          return operator == '.'
              ? first.intersection(second)
              : first.difference(second);
        }
        bool near(Set<int> matches, int anchor) {
          for (
            var i = (anchor - distance).clamp(0, anchor);
            i < verses.length && i <= anchor + distance;
            i++
          ) {
            if (matches.contains(i) && _neighbors(verses, anchor, i, distance))
              return true;
          }
          return false;
        }

        return operator == '.'
            ? second.where((anchor) => near(first, anchor)).toSet()
            : first.where((anchor) => !near(second, anchor)).toSet();
      };
    }
    return left;
  }

  _Query readParenthesized(int depth) {
    if (next != '(')
      throw const FormatException('Abra o grupo com um parêntese.');
    index++;
    final mode = next;
    if (const ['.', '/', "'", ';'].contains(mode)) index++;
    final _Query group;
    if (mode == "'" || mode == ';') {
      final phrase = <String>[];
      while (!atEnd && next != ')') {
        final value = tokens[index++];
        if (value == '!' && !atEnd && next != ')') {
          phrase.add('!${tokens[index++]}');
        } else {
          phrase.add(value);
        }
      }
      final input = phrase.join(' ');
      group = readPhrase(input, linear: mode == ';');
    } else {
      final previousLemma = _lemmaSearch;
      if (mode == '.') _lemmaSearch = true;
      group = readGroup(any: mode == '/', depth: depth + 1);
      _lemmaSearch = previousLemma;
    }
    if (next != ')')
      throw const FormatException('Feche o grupo com um parêntese.');
    index++;
    return group;
  }

  _Query readGroup({required bool any, int depth = 0}) {
    if (depth > 12)
      throw const FormatException('A consulta contém grupos demais.');
    final included = <_Query>[];
    final excluded = <_Query>[];
    var distance = 0;
    while (!atEnd && next != ')') {
      if (next!.startsWith(';')) {
        final parameter = tokens[index++].substring(1).trim();
        distance = _distance(parameter);
        if (any || (!atEnd && next != ')')) {
          throw const FormatException(
            'Use a distância ;N no fim de uma busca E.',
          );
        }
        break;
      }
      final negate = next == '-' || next == '!';
      if (negate) index++;
      final token = next;
      if (token == null ||
          const [')', '-', '.', '/', '!', "'", ';'].contains(token)) {
        throw const FormatException('Digite um termo ou grupo de pesquisa.');
      }
      late final _Query term;
      _readWithHighlight(!negate, () {
        term = token == '(' ? readParenthesized(depth) : _term(tokens[index++]);
      });
      (negate ? excluded : included).add(term);
    }
    if (included.isEmpty && excluded.isEmpty) {
      throw const FormatException('A consulta precisa de pelo menos um termo.');
    }
    return (verses) {
      final positive = included.map((term) => term(verses)).toList();
      final negative = excluded.expand((term) => term(verses)).toSet();
      if (distance == 0) {
        final candidates = positive.isEmpty
            ? {for (var i = 0; i < verses.length; i++) i}
            : positive.reduce((a, b) => any ? a.union(b) : a.intersection(b));
        return candidates.difference(negative);
      }
      return _contextHits(verses, distance, positive, negative);
    };
  }

  static Set<int> _contextHits(
    List<Verse> verses,
    int distance,
    List<Set<int>> terms,
    Set<int> excluded,
  ) {
    if (terms.isEmpty) return {};
    final counts = List<int>.filled(terms.length, 0);
    final covered = List<int>.filled(verses.length + 1, 0);
    var start = 0;
    for (var end = 0; end < verses.length; end++) {
      if (excluded.contains(end) ||
          (end > 0 && verses[end].book != verses[end - 1].book)) {
        counts.fillRange(0, counts.length, 0);
        start = excluded.contains(end) ? end + 1 : end;
      }
      if (start > end) continue;
      while (end - start > distance) {
        for (final (number, term) in terms.indexed) {
          if (term.contains(start)) counts[number]--;
        }
        start++;
      }
      for (final (number, term) in terms.indexed) {
        if (term.contains(end)) counts[number]++;
      }
      if (counts.every((count) => count > 0)) {
        covered[start]++;
        covered[end + 1]--;
      }
    }
    final anchors = terms.expand((term) => term).toSet();
    var windows = 0;
    return {
      for (var i = 0; i < verses.length; i++)
        if ((windows += covered[i]) > 0 && anchors.contains(i)) i,
    };
  }

  _Query _term(String raw) {
    if (raw.startsWith('"')) {
      final phrase = raw.substring(1, raw.length - 1);
      return readPhrase(phrase);
    }
    if (_lemmaSearch && !_isAnnotated(raw)) {
      // '.' do BibleWorks: casa pelo lema em textos anotados (todas
      // as flexões), caindo para a forma onde não há anotação.
      final lemmaMatch = _tokenCondition('lema:$raw');
      if (collecting) highlights.add(lemmaMatch);
      final key = normalize(
        raw.replaceAll(RegExp(r'^[,:"“”]+|[.,:;“”"]+$'), ''),
      );
      return _onVerse((verse) {
        if (verse.words.isNotEmpty) {
          return verse.words.any(
            (word) => lemmaMatch((form: word.form, word: word)),
          );
        }
        return verse.tokenSet.contains(key);
      });
    }
    final match = _tokenCondition(raw);
    if (collecting) highlights.add(match);
    final annotated = _isAnnotated(raw);
    if (!annotated && !hasWordPattern(raw)) {
      final key = normalize(
        raw.replaceAll(RegExp(r'^[,:"“”]+|[.,:;“”"]+$'), ''),
      );
      return _onVerse((verse) => verse.tokenSet.contains(key));
    }
    return _onVerse(
      (verse) => annotated
          ? verse.words.any((word) => match((form: word.form, word: word)))
          : verse.tokens.any((form) => match((form: form, word: null))),
    );
  }
}

Iterable<_TokenPredicate> _phraseHighlights(String phrase) sync* {
  for (final term
      in phrase
          .replaceFirst(RegExp(r';\s*\d+\s*$'), '')
          .trim()
          .split(RegExp(r'\s+'))) {
    if (!term.startsWith('!') && !RegExp(r'^\*\d+$').hasMatch(term)) {
      yield _tokenCondition(term);
    }
  }
}

typedef HitRange = ({int start, int end});

class SearchHighlight {
  const SearchHighlight.tokens(this.tokens, {this.phrases = const []})
    : expression = null,
      needle = null;
  const SearchHighlight.regex(this.expression)
    : tokens = const [],
      needle = null,
      phrases = const [];
  factory SearchHighlight.boolean(String text) => SearchHighlight.tokens([
    for (final term in RegExp(
      r'-?"[^"]+"|[\p{L}\p{N}\p{M}]+|-',
      unicode: true,
    ).allMatches(text))
      if (!term[0]!.startsWith('-') &&
          (term.start == 0 || text[term.start - 1] != '-'))
        for (final word in surfaceWords.allMatches(term[0]!))
          TokenCondition(TokenField.form, word[0]!).matches,
  ]);

  SearchHighlight.literal(String text)
    : needle = normalize(text),
      expression = null,
      tokens = const [],
      phrases = const [];

  final List<_Phrase> phrases;
  final List<_TokenPredicate> tokens;
  final RegExp? expression;
  final String? needle;

  List<HitRange> ranges(Verse verse, {List<AnnotatedWord>? annotations}) {
    final text = verse.text;
    if (expression case final regex?) {
      return [
        for (final hit in regex.allMatches(text))
          if (hit.start != hit.end) (start: hit.start, end: hit.end),
      ];
    }
    if (needle case final value? when value.isNotEmpty) {
      // Map each folded code point back to the original UTF-16 span so
      // Hebrew vowel points and Greek accents stay inside the highlight.
      final folded = StringBuffer();
      final offsets = <HitRange>[];
      for (final unit in RegExp(
        r'\s+|[^\s\p{M}]\p{M}*|\p{M}+',
        unicode: true,
      ).allMatches(text)) {
        final raw = unit[0]!;
        final space = raw.trim().isEmpty;
        if (space && offsets.isEmpty) continue;
        final part = space ? ' ' : normalize(raw);
        folded.write(part);
        offsets.addAll(
          List.filled(part.length, (start: unit.start, end: unit.end)),
        );
      }
      final normalized = folded.toString();
      return [
        for (final hit in RegExp(RegExp.escape(value)).allMatches(normalized))
          (start: offsets[hit.start].start, end: offsets[hit.end - 1].end),
      ];
    }
    if (tokens.isEmpty && phrases.isEmpty) return [];
    final linked = annotations ?? mapAnnotatedWords(verse);
    var index = 0;
    final hits = <HitRange>[];
    final positions = <({int start, int end, Word? word, String form})>[];
    for (final surface in surfaceWords.allMatches(text)) {
      while (index < linked.length && linked[index].end <= surface.start) {
        index++;
      }
      final word = index < linked.length && linked[index].start <= surface.start
          ? linked[index].word
          : null;
      positions.add((
        start: surface.start,
        end: surface.end,
        word: word,
        form: surface[0]!,
      ));
      if (tokens.any((test) => test((form: surface[0]!, word: word)))) {
        hits.add((start: surface.start, end: surface.end));
      }
    }
    for (final phrase in phrases) {
      final row = phrase.annotated && verse.hasPositionalWords
          ? [
              for (final item in linked)
                (
                  start: item.start,
                  end: item.end,
                  word: item.word as Word?,
                  form: item.word.form,
                ),
            ]
          : positions;
      final input = [
        for (final item in row) (form: item.form, word: item.word),
      ];
      for (var start = 0; start < input.length; start++) {
        for (final end in phrase.endsAt(input, start)) {
          if (end > start)
            hits.add((start: row[start].start, end: row[end - 1].end));
        }
      }
    }
    hits.sort((a, b) => a.start.compareTo(b.start));
    return hits;
  }
}
