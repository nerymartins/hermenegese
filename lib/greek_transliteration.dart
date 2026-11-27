import 'library.dart';
import 'word_matching.dart';

const bgtEdition = 'Bíblia Grega Transliterada';
const _rough =
    'ἁἃἅἇἉἋἍἏἑἓἕἙἛἝἡἣἥἧἩἫἭἯἱἳἵἷἹἻἽἿὁὃὅὉὋὍὑὓὕὗὙὛὝὟὡὣὥὧὩὫὭὯᾁᾃᾅᾇᾉᾋᾍᾏᾑᾓᾕᾗᾙᾛᾝᾟᾡᾣᾥᾧᾩᾫᾭᾯῥῬ';
const _latin = {
  'α': 'a',
  'β': 'b',
  'γ': 'g',
  'δ': 'd',
  'ε': 'e',
  'ζ': 'z',
  'ϝ': 'w',
  'η': 'ē',
  'θ': 'th',
  'ι': 'i',
  'κ': 'k',
  'λ': 'l',
  'μ': 'm',
  'ν': 'n',
  'ξ': 'x',
  'ο': 'o',
  'π': 'p',
  'ρ': 'r',
  'σ': 's',
  'τ': 't',
  'υ': 'y',
  'φ': 'ph',
  'χ': 'ch',
  'ψ': 'ps',
  'ω': 'ō',
};

String _transliterateWord(String word) {
  final greek = normalize(word).replaceAll('\u0314', '');
  if (greek.isEmpty || !_latin.containsKey(greek[0])) return word;
  final rough = word.contains('\u0314') || word.split('').any(_rough.contains);
  final latin = StringBuffer();
  if (rough && greek[0] != 'ρ') latin.write('h');
  for (var i = 0; i < greek.length; i++) {
    final char = greek[i];
    final next = i + 1 < greek.length ? greek[i + 1] : '';
    if (char == 'γ' && const ['γ', 'κ', 'ξ', 'χ'].contains(next)) {
      latin.write('n');
    } else if (char == 'υ' && i > 0 && 'αεηο'.contains(greek[i - 1])) {
      latin.write('u');
    } else {
      latin.write(_latin[char] ?? char);
    }
    if (rough && i == 0 && char == 'ρ') latin.write('h');
  }
  final result = latin.toString();
  return word[0] == word[0].toUpperCase()
      ? result[0].toUpperCase() + result.substring(1)
      : result;
}

String transliterateGreek(String text) => text.replaceAllMapped(
  surfaceWords,
  (match) => _transliterateWord(match[0]!),
);

Map<String, Verse> transliteratedBible(
  Iterable<Verse> oldTestament,
  Iterable<Verse> newTestament,
) {
  final cache = <String, String>{};
  String convert(String text) => text.replaceAllMapped(surfaceWords, (match) {
    final word = match[0]!;
    return cache.putIfAbsent(word, () => _transliterateWord(word));
  });
  return {
    for (final verse in [...oldTestament, ...newTestament])
      verse.key: Verse(verse.reference, convert(verse.text), [
        for (final word in verse.words)
          Word(
            convert(word.form),
            word.lemma,
            word.gloss,
            word.morphology,
            strong: word.strong,
            transliteration: word.transliteration,
          ),
      ], verse.hasPositionalWords),
  };
}
