import 'library.dart';

/// Derives a Strong code for Greek words that carry no Strong number
/// (common in locally imported LXX modules, e.g. κατέκαμψαν, the aorist
/// of κάμπτω, tagged without a number). The word form and its morphology
/// tag (Robinson or Packard style) are reduced to a stem — stripping
/// preverbs, augment and personal/case endings — and matched against
/// the stems of the bundled Strong lemmas. Only a unique best match is
/// accepted, so the panel simply shows no meaning when the derivation
/// is uncertain, exactly as before.
class GreekFormLemmatizer {
  GreekFormLemmatizer(Map<String, dynamic> strongs) {
    strongs.forEach((number, entry) {
      if (entry is! List || entry.isEmpty || entry[0] is! String) return;
      final raw = entry[0] as String;
      final normalized = normalize(raw);
      final code = 'G${int.parse(number)}';
      if (_verbLike(normalized)) {
        _verbs.add((_fold(_lemmaStem(normalized)), code));
      } else {
        // Proper-name lemmas (capitalized in the source) and adverbs in
        // -ως are not used as derivation targets.
        if (RegExp(r'^\p{Lu}', unicode: true).hasMatch(raw)) return;
        if (normalized.endsWith('ωσ')) return;
        _nouns.add((_nounLemmaStem(normalized), code));
      }
    });
  }

  final List<(String, String)> _verbs = [];
  final List<(String, String)> _nouns = [];
  final Map<String, String> _cache = {};

  /// Strong code (e.g. `G2578`) derived from [form] and its morphology
  /// [tag], or '' when no confident match exists.
  String strongFor(String form, String tag) {
    final key = '$form\u0000$tag';
    return _cache[key] ??= _derive(form, tag);
  }

  String _derive(String form, String tag) {
    final trimmed = tag.trim();
    if (trimmed.startsWith('RA')) return 'G3588'; // article ὁ
    if (trimmed.contains('PRI')) return ''; // proper noun: no derivation
    final fn = normalize(form).replaceAll(RegExp(r'[.,’·]+$'), '');
    if (fn.isEmpty) return '';
    if (trimmed.startsWith('V')) {
      var tense = '';
      var mood = '';
      final dash = trimmed.indexOf('-');
      if (dash >= 0) {
        var rest = trimmed.substring(dash + 1);
        if (rest.isNotEmpty && int.tryParse(rest[0]) != null) {
          rest = rest.substring(1);
        }
        if (rest.isNotEmpty) tense = rest[0];
        if (rest.length > 2) mood = rest[2];
      }
      return _best(_verbVariants(fn, tense, mood), _verbs, true) ?? '';
    }
    if (trimmed.startsWith('ADV') ||
        trimmed.startsWith('PREP') ||
        trimmed.startsWith('CONJ')) {
      return '';
    }
    if (trimmed.startsWith('N') || trimmed.startsWith('A')) {
      // Capitalized noun forms are overwhelmingly proper names in the
      // untagged corpora; deriving a common-noun lemma for them would
      // show a wrong meaning, so leave them without derivation.
      if (form.isNotEmpty && RegExp(r'^\p{Lu}', unicode: true).hasMatch(form)) {
        return '';
      }
      return _best([(stripSuffix(fn, _nounSuffixes), '')], _nouns, false) ?? '';
    }
    return '';
  }

  String? _best(
    List<(String, String)> variants,
    List<(String, String)> pool,
    bool isVerb,
  ) {
    var bestScore = -1;
    final best = <String>{};
    for (final (stem, preverb) in variants) {
      if (stem.length < 3) continue;
      for (final (lemmaStem, code) in pool) {
        final score = _relationScore(stem, lemmaStem, preverb, isVerb);
        if (score == null) continue;
        if (score > bestScore) {
          bestScore = score;
          best
            ..clear()
            ..add(code);
        } else if (score == bestScore) {
          best.add(code);
        }
      }
    }
    return best.length == 1 ? best.first : null;
  }

  static int? _relationScore(
    String stem,
    String lemmaStem,
    String preverb,
    bool isVerb,
  ) {
    if (stem.length < 3 || lemmaStem.length < 3) return null;
    if (stem == lemmaStem) return 100 + lemmaStem.length;
    if (lemmaStem.startsWith(stem) &&
        lemmaStem.length - stem.length == 1 &&
        (preverb.isNotEmpty || lemmaStem.length >= 5)) {
      return 80 + lemmaStem.length;
    }
    if (stem.startsWith(lemmaStem) &&
        stem.length - lemmaStem.length == 1 &&
        (preverb.isNotEmpty || lemmaStem.length >= 5)) {
      return 80 + lemmaStem.length;
    }
    if (isVerb && preverb.isNotEmpty && lemmaStem.startsWith(preverb)) {
      final rest = lemmaStem.substring(preverb.length);
      if (stem.length >= 4 &&
          (rest == stem ||
              (rest.length == stem.length + 1 && rest.startsWith(stem)) ||
              (stem.length == rest.length + 1 && stem.startsWith(rest)))) {
        return 90 + lemmaStem.length;
      }
    }
    if (isVerb && stem.length >= 5) {
      if (lemmaStem.endsWith(stem)) return 70 + lemmaStem.length;
      if (lemmaStem.endsWith(stem.substring(0, stem.length - 1))) {
        return 60 + lemmaStem.length;
      }
    }
    var common = 0;
    while (common < stem.length &&
        common < lemmaStem.length &&
        stem[common] == lemmaStem[common]) {
      common++;
    }
    if (common >= 5 &&
        stem.length - common <= 1 &&
        lemmaStem.length - common <= 1) {
      return 75 + common;
    }
    return null;
  }

  List<(String, String)> _verbVariants(String fn, String tense, String mood) {
    final bases = <(String, String)>[(fn, '')];
    for (final preverb in _preverbs) {
      var stripped = false;
      for (final candidate in [
        preverb,
        if ('αεηιουω'.contains(preverb[preverb.length - 1]))
          preverb.substring(0, preverb.length - 1),
      ]) {
        if (fn.startsWith(candidate) && fn.length - candidate.length >= 4) {
          bases.add((fn.substring(candidate.length), preverb));
          stripped = true;
          break;
        }
      }
      if (stripped) break;
    }
    final suffixes = switch (mood) {
      'N' => _suffixesInfinitive,
      'P' => _suffixesParticiple,
      'D' => _suffixesImperative,
      _ => _suffixesIndicative,
    };
    final out = <(String, String)>[];
    final seen = <(String, String)>{};
    for (final (base, preverb) in bases) {
      for (final variant in _augmentVariants(base, tense, mood)) {
        final stem = _fold(stripSuffix(variant, suffixes));
        if (seen.add((stem, preverb))) out.add((stem, preverb));
      }
    }
    return out;
  }

  List<String> _augmentVariants(String s, String tense, String mood) {
    if (mood != 'I' || !const {'A', 'I', 'L', '2'}.contains(tense)) {
      return [s];
    }
    final out = [s];
    for (final augment in _augments) {
      if (s.startsWith(augment) && s.length - augment.length >= 3) {
        out.add(s.substring(augment.length));
        break;
      }
    }
    for (final (initial, restored) in _augmentRestores) {
      if (s.startsWith(initial) &&
          s.length - initial.length + restored.length >= 3) {
        out.add('$restored${s.substring(initial.length)}');
      }
    }
    return out;
  }

  static List<String> _longestFirst(List<String> suffixes) =>
      [...suffixes]..sort((a, b) => b.length.compareTo(a.length));

  static String stripSuffix(String s, List<String> suffixes) {
    for (final suffix in _longestFirst(suffixes)) {
      if (s.endsWith(suffix) && s.length - suffix.length >= 2) {
        return s.substring(0, s.length - suffix.length);
      }
    }
    return s;
  }

  static String _fold(String s) =>
      s.replaceAll('ψ', 'π').replaceAll('ξ', 'κ').replaceAll('σσ', 'σ');

  static bool _verbLike(String normalized) =>
      normalized.endsWith('ω') ||
      normalized.endsWith('ομαι') ||
      normalized.endsWith('μαι') ||
      normalized.endsWith('μι');

  static String _lemmaStem(String normalized) {
    for (final suffix in const ['ομαι', 'μαι', 'μι', 'ω']) {
      if (normalized.endsWith(suffix) &&
          normalized.length - suffix.length >= 2) {
        return normalized.substring(0, normalized.length - suffix.length);
      }
    }
    return normalized;
  }

  static String _nounLemmaStem(String normalized) {
    for (final suffix in _longestFirst(_nomEndings)) {
      if (normalized.endsWith(suffix) &&
          normalized.length - suffix.length >= 3) {
        return normalized.substring(0, normalized.length - suffix.length);
      }
    }
    return normalized;
  }

  static const _preverbs = [
    'κατα',
    'παρα',
    'αντι',
    'απο',
    'προσ',
    'περι',
    'υπερ',
    'μετα',
    'ανα',
    'συμ',
    'συν',
    'προ',
    'υπο',
    'δια',
    'επι',
    'αμφι',
    'ομο',
    'συ',
    'εκ',
    'εξ',
    'εις',
    'εν',
  ];
  static const _augments = [
    'ου',
    'ει',
    'οι',
    'αυ',
    'ευ',
    'ε',
    'η',
    'ω',
    'α',
    'ο',
  ];
  static const _augmentRestores = [
    ('η', 'α'),
    ('ω', 'ο'),
    ('ου', 'ο'),
    ('ει', 'ε'),
  ];
  static const _suffixesIndicative = [
    'θησομεθα',
    'θησεσθε',
    'θησονται',
    'θησομαι',
    'θησεται',
    'θησει',
    'θησε',
    'θησ',
    'θημεθα',
    'θησαν',
    'θητε',
    'θημαι',
    'θην',
    'θη',
    'σαμεν',
    'σατε',
    'σαν',
    'σαι',
    'σα',
    'αμεν',
    'ατε',
    'αν',
    'ομεθα',
    'εσθε',
    'ονται',
    'ομαι',
    'εται',
    'εσαι',
    'ειται',
    'ουμαι',
    'ουσιν',
    'ουσι',
    'ομεν',
    'ετε',
    'εις',
    'ει',
    'ω',
    'ο',
    'ε',
    'μεθα',
    'νται',
    'μαι',
    'ται',
    'μι',
    'ησαν',
    'ητε',
    'ημεν',
    'ης',
    'η',
    'ον',
    'ες',
    'ας',
    'α',
  ];
  static const _suffixesInfinitive = [
    'εσθαι',
    'ασθαι',
    'ισθαι',
    'σθαι',
    'ηναι',
    'ειναι',
    'θηναι',
    'θειν',
    'ειν',
    'σαι',
    'ναι',
    'αι',
  ];
  static const _suffixesParticiple = [
    'ομενησ',
    'ομενοσ',
    'ομενοι',
    'ομενων',
    'ομενους',
    'ομεναι',
    'ομενασ',
    'ομενου',
    'ομενη',
    'ομενο',
    'θεισα',
    'θεισαν',
    'θεισησ',
    'θεισαι',
    'θεντεσ',
    'θεντων',
    'θεντα',
    'θεντοσ',
    'θεισ',
    'σαντεσ',
    'σαντων',
    'σαντα',
    'σαντοσ',
    'σασα',
    'σασαν',
    'σασησ',
    'ουσα',
    'ουσαν',
    'ουσαι',
    'ουσασ',
    'ουσησ',
    'ουσιν',
    'ουσι',
    'οντεσ',
    'οντων',
    'οντα',
    'οντασ',
    'οντοσ',
    'ον',
    'ων',
  ];
  static const _suffixesImperative = [
    'εσθω',
    'εσθε',
    'ατω',
    'ατε',
    'αθι',
    'ου',
    'ε',
    'ον',
  ];
  static const _nounSuffixes = [
    'εων',
    'οων',
    'ων',
    'ουσ',
    'ουν',
    'εα',
    'εασ',
    'οσ',
    'ου',
    'ω',
    'οις',
    'οι',
    'ον',
    'ο',
    'ασ',
    'α',
    'εσ',
    'ησ',
    'ην',
    'η',
    'υσ',
    'υ',
    'ωσ',
    'ισ',
    'ιν',
    'ι',
  ];
  static const _nomEndings = [
    'ουσ',
    'εωσ',
    'ωσ',
    'οσ',
    'ασ',
    'ησ',
    'εσ',
    'α',
    'η',
    'ο',
    'ν',
    'ισ',
    'υσ',
    'υ',
    'ω',
  ];
}
