import 'library.dart';
import 'token_condition.dart';

final surfaceWords = RegExp(
  r"[\p{L}\p{N}][\p{L}\p{N}\p{M}]*(?:['’][\p{L}\p{N}][\p{L}\p{N}\p{M}]*)*",
  unicode: true,
);
final _singleWildcard = RegExp(
  r"^[./]([\p{L}\p{N}\p{M}*?\[\]{}\x27’-]+)$",
  unicode: true,
);

final _hebrewLetter = RegExp(r'[\u05d0-\u05ea\u05ef-\u05f2]');

String hebrewLetters(String surface) =>
    _hebrewLetter.allMatches(surface).map((match) => match.group(0)!).join();

/// Hebrew/Aramaic letters spelled with five, with final forms at the end.
String hebrewWithFinalForms(String letters) {
  if (letters.isEmpty) return letters;
  const medialToFinal = {'כ': 'ך', 'מ': 'ם', 'נ': 'ן', 'פ': 'ף', 'צ': 'ץ'};
  const finalToMedial = {'ך': 'כ', 'ם': 'מ', 'ן': 'נ', 'ף': 'פ', 'ץ': 'צ'};
  final runes = letters.runes.toList();
  for (var i = 0; i < runes.length; i++) {
    var letter = String.fromCharCode(runes[i]);
    letter =
        (i == runes.length - 1 ? medialToFinal : finalToMedial)[letter] ??
        letter;
    runes[i] = letter.runes.first;
  }
  return String.fromCharCodes(runes);
}

/// Greek words end in final sigma (ς), never medial sigma (σ).
String greekWithFinalSigma(String term) =>
    term.endsWith('σ') ? '${term.substring(0, term.length - 1)}ς' : term;

class WordWildcard {
  WordWildcard(this.pattern) : _matcher = wordPattern(pattern);

  static String? patternIn(String input) {
    final term = _singleWildcard.firstMatch(input.trim())?.group(1);
    if (term == null || !hasWordPattern(term)) return null;
    try {
      wordPattern(term);
      return term;
    } on FormatException {
      return null;
    }
  }

  final String pattern;
  final RegExp _matcher;

  bool matches(String surface) => _matcher.hasMatch(normalize(surface));

  Iterable<RegExpMatch> matchingWords(String text) =>
      surfaceWords.allMatches(text).where((match) => matches(match.group(0)!));
}

typedef WildcardForm = ({String form, int occurrences, int verses});

List<WildcardForm> expandWildcard(Iterable<String> texts, String pattern) {
  final wildcard = WordWildcard(pattern);
  final counts = <String, (int occurrences, int verses)>{};
  for (final text in texts) {
    final seen = <String>{};
    for (final word in wildcard.matchingWords(text)) {
      final form = word.group(0)!.toLowerCase();
      final previous = counts[form] ?? (0, 0);
      counts[form] = (previous.$1 + 1, previous.$2 + (seen.add(form) ? 1 : 0));
    }
  }
  return [
    for (final entry in counts.entries)
      (form: entry.key, occurrences: entry.value.$1, verses: entry.value.$2),
  ]..sort((a, b) {
    final primary = normalize(a.form).compareTo(normalize(b.form));
    return primary == 0 ? a.form.compareTo(b.form) : primary;
  });
}

typedef AnnotatedWord = ({int start, int end, Word word});

List<AnnotatedWord> mapAnnotatedWords(Verse verse) {
  if (!verse.hasPositionalWords) return [];
  final tokens = surfaceWords.allMatches(verse.text).iterator;
  final annotated = <AnnotatedWord>[];
  for (final word in verse.words) {
    if (!tokens.moveNext()) return [];
    final token = tokens.current;
    final expected = surfaceWords
        .allMatches(word.form)
        .map((match) => normalize(match.group(0)!))
        .join();
    var actual = normalize(token.group(0)!);
    var end = token.end;
    while (actual.length < expected.length && expected.startsWith(actual)) {
      if (!tokens.moveNext()) return [];
      actual += normalize(tokens.current.group(0)!);
      end = tokens.current.end;
    }
    if (actual != expected) return [];
    annotated.add((start: token.start, end: end, word: word));
  }
  return annotated;
}

/// Links Latin reading spans to the original Word objects from the WLC.
List<AnnotatedWord> alignHebrewTransliteration(Verse latin, Verse hebrew) {
  final annotations = mapAnnotatedWords(hebrew);
  if (annotations.isEmpty) return [];
  final groups = RegExp(r'\S+');
  final originals = groups
      .allMatches(hebrew.text)
      .where(
        (group) =>
            group[0] != 'פ' &&
            group[0] != 'ס' &&
            hebrewLetters(group[0]!).isNotEmpty,
      )
      .toList();
  final rendered = groups
      .allMatches(latin.text)
      .where((group) => surfaceWords.hasMatch(group[0]!))
      .toList();
  if (originals.length != rendered.length) return [];

  final aligned = <AnnotatedWord>[];
  var annotation = 0;
  for (final (index, original) in originals.indexed) {
    final originalWords = surfaceWords
        .allMatches(hebrew.text, original.start)
        .takeWhile((word) => word.start < original.end)
        .toList();
    final renderedGroup = rendered[index];
    final latinWords = surfaceWords
        .allMatches(latin.text, renderedGroup.start)
        .takeWhile((word) => word.start < renderedGroup.end)
        .toList();
    if (originalWords.length != latinWords.length && originalWords.length != 1)
      continue;
    for (final (position, token) in originalWords.indexed) {
      while (annotation < annotations.length &&
          annotations[annotation].end <= token.start) {
        annotation++;
      }
      if (annotation >= annotations.length ||
          annotations[annotation].start > token.start)
        continue;
      final written = latinWords[position];
      aligned.add((
        start: written.start,
        end: originalWords.length == 1 ? latinWords.last.end : written.end,
        word: annotations[annotation].word,
      ));
    }
  }
  return aligned;
}

/// Romanization of an unvocalized label, without supplying vowels.
String transliterateHebrewConsonants(String text) {
  const latin = {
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
  return text.replaceAllMapped(
    RegExp(r'[\u0591-\u05C7\u05D0-\u05EA]'),
    (match) => latin[match[0]] ?? '',
  );
}
