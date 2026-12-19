import 'library.dart';
import 'word_matching.dart';

const bgtEdition = 'Bíblia Grega Transliterada';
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

/// Precomposed Greek letters decomposed as base letter + flags:
/// R rough breathing, S smooth breathing, A acute, G grave,
/// C circumflex, D diaeresis, Y ypogegrammeni, M macron, B breve.
/// Covers every precomposed character occurring in the bundled
/// RP2005 and LXX texts.
const _decomposed = <String, String>{
  '\u0390': 'ιDA',
  '\u03ac': 'αA',
  '\u03ad': 'εA',
  '\u03ae': 'ηA',
  '\u03af': 'ιA',
  '\u03b0': 'υDA',
  '\u03ca': 'ιD',
  '\u03cb': 'υD',
  '\u03cc': 'οA',
  '\u03cd': 'υA',
  '\u03ce': 'ωA',
  '\u1f00': 'αS',
  '\u1f01': 'αR',
  '\u1f02': 'αSG',
  '\u1f03': 'αRG',
  '\u1f04': 'αSA',
  '\u1f05': 'αRA',
  '\u1f06': 'αSC',
  '\u1f08': 'αS',
  '\u1f09': 'αR',
  '\u1f0b': 'αRG',
  '\u1f0c': 'αSA',
  '\u1f0d': 'αRA',
  '\u1f0e': 'αSC',
  '\u1f10': 'εS',
  '\u1f11': 'εR',
  '\u1f13': 'εRG',
  '\u1f14': 'εSA',
  '\u1f15': 'εRA',
  '\u1f18': 'εS',
  '\u1f19': 'εR',
  '\u1f1b': 'εRG',
  '\u1f1c': 'εSA',
  '\u1f1d': 'εRA',
  '\u1f20': 'ηS',
  '\u1f21': 'ηR',
  '\u1f22': 'ηSG',
  '\u1f23': 'ηRG',
  '\u1f24': 'ηSA',
  '\u1f25': 'ηRA',
  '\u1f26': 'ηSC',
  '\u1f27': 'ηRC',
  '\u1f28': 'ηS',
  '\u1f29': 'ηR',
  '\u1f2a': 'ηSG',
  '\u1f2b': 'ηRG',
  '\u1f2c': 'ηSA',
  '\u1f2d': 'ηRA',
  '\u1f2e': 'ηSC',
  '\u1f30': 'ιS',
  '\u1f31': 'ιR',
  '\u1f33': 'ιRG',
  '\u1f34': 'ιSA',
  '\u1f35': 'ιRA',
  '\u1f36': 'ιSC',
  '\u1f37': 'ιRC',
  '\u1f38': 'ιS',
  '\u1f39': 'ιR',
  '\u1f3c': 'ιSA',
  '\u1f3d': 'ιRA',
  '\u1f40': 'οS',
  '\u1f41': 'οR',
  '\u1f42': 'οSG',
  '\u1f43': 'οRG',
  '\u1f44': 'οSA',
  '\u1f45': 'οRA',
  '\u1f48': 'οS',
  '\u1f49': 'οR',
  '\u1f4b': 'οRG',
  '\u1f4c': 'οSA',
  '\u1f4d': 'οRA',
  '\u1f50': 'υS',
  '\u1f51': 'υR',
  '\u1f52': 'υSG',
  '\u1f53': 'υRG',
  '\u1f54': 'υSA',
  '\u1f55': 'υRA',
  '\u1f56': 'υSC',
  '\u1f57': 'υRC',
  '\u1f59': 'υR',
  '\u1f5d': 'υRA',
  '\u1f60': 'ωS',
  '\u1f61': 'ωR',
  '\u1f62': 'ωSG',
  '\u1f63': 'ωRG',
  '\u1f64': 'ωSA',
  '\u1f65': 'ωRA',
  '\u1f66': 'ωSC',
  '\u1f67': 'ωRC',
  '\u1f68': 'ωS',
  '\u1f69': 'ωR',
  '\u1f6c': 'ωSA',
  '\u1f6d': 'ωRA',
  '\u1f6e': 'ωSC',
  '\u1f6f': 'ωRC',
  '\u1f70': 'αG',
  '\u1f72': 'εG',
  '\u1f74': 'ηG',
  '\u1f76': 'ιG',
  '\u1f78': 'οG',
  '\u1f7a': 'υG',
  '\u1f7c': 'ωG',
  '\u1f80': 'αSY',
  '\u1f84': 'αSAY',
  '\u1f85': 'αRAY',
  '\u1f86': 'αSCY',
  '\u1f8d': 'αRAY',
  '\u1f90': 'ηSY',
  '\u1f91': 'ηRY',
  '\u1f94': 'ηSAY',
  '\u1f96': 'ηSCY',
  '\u1f97': 'ηRCY',
  '\u1f9c': 'ηSAY',
  '\u1fa0': 'ωSY',
  '\u1fa4': 'ωSAY',
  '\u1fa7': 'ωRCY',
  '\u1faf': 'ωRCY',
  '\u1fb3': 'αY',
  '\u1fb4': 'αAY',
  '\u1fb6': 'αC',
  '\u1fb7': 'αCY',
  '\u1fc3': 'ηY',
  '\u1fc4': 'ηAY',
  '\u1fc6': 'ηC',
  '\u1fc7': 'ηCY',
  '\u1fd1': 'ιM',
  '\u1fd2': 'ιDG',
  '\u1fd6': 'ιC',
  '\u1fe2': 'υDG',
  '\u1fe5': 'ρR',
  '\u1fe6': 'υC',
  '\u1fec': 'ρR',
  '\u1ff3': 'ωY',
  '\u1ff4': 'ωAY',
  '\u1ff6': 'ωC',
  '\u1ff7': 'ωCY',
};

class _Token {
  const _Token(this.base, this.flags, this.upper);
  final String base;
  final String flags;
  final bool upper;
}

String _flagForMark(int rune) => switch (rune) {
  0x0300 => 'G',
  0x0301 => 'A',
  0x0304 => 'M',
  0x0306 => 'B',
  0x0308 => 'D',
  0x0313 => 'S',
  0x0314 => 'R',
  0x0342 => 'C',
  0x0345 => 'Y',
  _ => '',
};

List<_Token> _tokens(String word) {
  final tokens = <_Token>[];
  String? base;
  var flags = '';
  var upper = false;
  void flush() {
    if (base != null) tokens.add(_Token(base, flags, upper));
  }

  for (final rune in word.runes) {
    if (rune >= 0x0300 && rune <= 0x036f) {
      if (base != null) flags += _flagForMark(rune);
      continue;
    }
    flush();
    final ch = String.fromCharCode(rune);
    final decomposed = _decomposed[ch];
    if (decomposed != null) {
      base = decomposed[0];
      flags = decomposed.substring(1);
    } else {
      var lowered = ch.toLowerCase();
      if (lowered == 'ς') lowered = 'σ';
      base = lowered;
      flags = '';
    }
    upper = ch != ch.toLowerCase();
  }
  flush();
  return tokens;
}

/// Academic transliteration preserving the diacritics carried by the
/// source text: rough breathing (`h-`, `rh-`), acute and circumflex
/// accents, diaeresis (`ï`, `ÿ`/`ü`), vowel length (`ē`, `ō` and
/// macrons from circumflex/macron marks), and iota subscript as a
/// long vowel plus `i` (`ᾳ` -> `āi`, `ῃ` -> `ēi`, `ῳ` -> `ōi`).
/// The grave accent is not marked, following scholarly practice.
String _transliterateWord(String word) {
  final tokens = _tokens(word);
  if (tokens.isEmpty || !_latin.containsKey(tokens.first.base)) return word;
  // Rough breathing of an initial diphthong is written on its second
  // vowel (οὗτος, αὕτη, εὗρον) but belongs to the whole syllable.
  final initialRough =
      tokens.first.flags.contains('R') ||
      (tokens.length > 1 &&
          !tokens.first.flags.contains('S') &&
          tokens[1].flags.contains('R') &&
          'αεηιουω'.contains(tokens.first.base) &&
          'ιυ'.contains(tokens[1].base));
  final latin = StringBuffer();
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    final flags = token.flags;
    final next = i + 1 < tokens.length ? tokens[i + 1].base : '';
    final prev = i > 0 ? tokens[i - 1].base : '';
    final rough = flags.contains('R');
    if (i == 0 && initialRough && token.base != 'ρ') latin.write('h');
    final diphthongU = token.base == 'υ' && i > 0 && 'αεηο'.contains(prev);
    if (flags.contains('Y')) {
      var emit =
          const {'α': 'āi', 'η': 'ēi', 'ω': 'ōi'}[token.base] ??
          '${_latin[token.base] ?? token.base}i';
      if (flags.contains('A') || flags.contains('C')) {
        final mark = flags.contains('A') ? '\u0301' : '\u0302';
        emit =
            '${emit.substring(0, emit.length - 1)}$mark'
            'i';
      }
      latin.write(emit);
      continue;
    }
    final String emit;
    if (token.base == 'γ' && const ['γ', 'κ', 'ξ', 'χ'].contains(next)) {
      emit = 'n';
    } else if (flags.contains('D') && token.base == 'ι') {
      emit = 'ï';
    } else if (flags.contains('D') && token.base == 'υ') {
      emit = diphthongU ? 'ü' : 'ÿ';
    } else if (diphthongU) {
      emit = 'u';
    } else if (flags.contains('M')) {
      emit =
          const {'α': 'ā', 'ι': 'ī', 'υ': 'ū'}[token.base] ??
          _latin[token.base] ??
          token.base;
    } else if (flags.contains('B')) {
      emit =
          const {
            'α': 'ă',
            'ε': 'ĕ',
            'ι': 'ĭ',
            'ο': 'ŏ',
            'υ': 'ŭ',
          }[token.base] ??
          _latin[token.base] ??
          token.base;
    } else if (flags.contains('C') &&
        const {'α', 'ι', 'υ'}.contains(token.base)) {
      emit = const {'α': 'ā', 'ι': 'ī', 'υ': 'ū'}[token.base]!;
    } else {
      emit = _latin[token.base] ?? token.base;
    }
    latin.write(emit);
    if (i == 0 && rough && token.base == 'ρ') latin.write('h');
    if (flags.contains('A')) latin.write('\u0301');
    if (flags.contains('C')) latin.write('\u0302');
  }
  final result = latin.toString();
  return tokens.first.upper && result.isNotEmpty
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
