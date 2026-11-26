import 'book_names.dart';
import 'library.dart';
import 'word_matching.dart';

const westminsterMorphologyName =
    'Groves–Wheeler Westminster Morphology and Lemma';

const _wtsBooks = [
  'gn',
  'ex',
  'lv',
  'nu',
  'dt',
  'js',
  'ju',
  '1s',
  '2s',
  '1k',
  '2k',
  'is',
  'je',
  'ek',
  'ho',
  'jl',
  'am',
  'ob',
  'jn',
  'mi',
  'na',
  'hb',
  'zp',
  'hg',
  'zc',
  'ma',
  '1c',
  '2c',
  'ps',
  'jb',
  'pr',
  'ru',
  'ca',
  'ec',
  'lm',
  'es',
  'da',
  'er',
  'ne',
];
const _books = [
  'GEN',
  'EXO',
  'LEV',
  'NUM',
  'DEU',
  'JOS',
  'JDG',
  '1SA',
  '2SA',
  '1KI',
  '2KI',
  'ISA',
  'JER',
  'EZE',
  'HOS',
  'JOE',
  'AMO',
  'OBA',
  'JON',
  'MIC',
  'NAH',
  'HAB',
  'ZEP',
  'HAG',
  'ZEC',
  'MAL',
  '1CH',
  '2CH',
  'PSA',
  'JOB',
  'PRO',
  'RUT',
  'SOL',
  'ECC',
  'LAM',
  'EST',
  'DAN',
  'EZR',
  'NEH',
];
const _transliteration = {
  ')': 'א',
  'B': 'ב',
  'G': 'ג',
  'D': 'ד',
  'H': 'ה',
  'W': 'ו',
  'Z': 'ז',
  'X': 'ח',
  '+': 'ט',
  'Y': 'י',
  'K': 'כ',
  'L': 'ל',
  'M': 'מ',
  'N': 'נ',
  'S': 'ס',
  '(': 'ע',
  'P': 'פ',
  'C': 'צ',
  'Q': 'ק',
  'R': 'ר',
  '&': 'ש',
  r'$': 'ש',
  '#': 'ש',
  'T': 'ת',
  '{': 'ע',
  '}': 'א',
};
const _medial = {'ך': 'כ', 'ם': 'מ', 'ן': 'נ', 'ף': 'פ', 'ץ': 'צ'};
const _final = {'כ': 'ך', 'מ': 'ם', 'נ': 'ן', 'פ': 'ף', 'צ': 'ץ'};

String _fromMichigan(String text) =>
    text.split('').map((letter) => _transliteration[letter] ?? '').join();

typedef WestminsterReading = ({String lemma, String code});
typedef _Morpheme = ({String letters, WestminsterReading reading});

WestminsterReading _reading(String lemma, String code) {
  final homograph = RegExp(r'_([0-9]+)$').firstMatch(lemma);
  var hebrew = _fromMichigan(
    homograph == null ? lemma : lemma.substring(0, homograph.start),
  );
  if (hebrew.isNotEmpty) {
    final last = hebrew[hebrew.length - 1];
    hebrew = hebrew.substring(0, hebrew.length - 1) + (_final[last] ?? last);
  }
  return (
    lemma: hebrew.isEmpty
        ? lemma
        : homograph == null
        ? hebrew
        : '$hebrew (${homograph[1]})',
    code: code,
  );
}

class WestminsterMorphology {
  WestminsterMorphology._(this._verses, this.version);

  final Map<String, List<_Morpheme>> _verses;
  final String? version;

  factory WestminsterMorphology.parse(String source) {
    final lines = RegExp(
      r'^([a-z0-9]{2})(\d+:\d+),\d+\.\d+[ \t]+(\S+)[ \t]+([^\s@]+)@(\S+)',
      multiLine: true,
    );
    final names = {
      for (var i = 0; i < _books.length; i++)
        _wtsBooks[i]: biblicalBook(_books[i])!,
    };
    final verses = <String, List<_Morpheme>>{};
    for (final line in lines.allMatches(source)) {
      final name = names[line[1]];
      final surface = line[3]!;
      if (name == null || surface.startsWith('*')) continue;
      final letters = _fromMichigan(surface);
      if (letters.isEmpty) continue;
      final key = normalize('$name ${line[2]}');
      verses.putIfAbsent(key, () => []).add((
        letters: letters,
        reading: _reading(line[4]!, line[5]!),
      ));
    }
    if (verses.isEmpty) {
      throw const FormatException(
        'O arquivo não contém dados Westminster no formato WTS.',
      );
    }
    final version = RegExp(r'Morph (\d+\.\d+)').firstMatch(source)?[1];
    return WestminsterMorphology._(verses, version);
  }

  List<WestminsterReading> readingsFor(Verse verse, Word word) {
    final records = _verses[verse.key];
    if (records == null) return [];
    final span = mapAnnotatedWords(verse)
        .where((annotation) => identical(annotation.word, word))
        .firstOrNull;
    if (span == null) return [];
    String letters(String text) =>
        hebrewLetters(text).split('').map((c) => _medial[c] ?? c).join();
    final text = letters(verse.text);
    if (records.map((record) => record.letters).join() != text) return [];
    final start = letters(verse.text.substring(0, span.start)).length;
    final end = letters(verse.text.substring(0, span.end)).length;
    var offset = 0;
    final readings = <WestminsterReading>[];
    for (final record in records) {
      final next = offset + record.letters.length;
      if (offset >= end) break;
      if (next > start) readings.add(record.reading);
      offset = next;
    }
    return readings;
  }
}
