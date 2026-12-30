import 'library.dart' show normalize;

/// Describes Robinson–Pierpont and CATSS morphology in Brazilian Portuguese.
///
/// [lemma] and [strong] feed the declension label: the RP/CATSS codes
/// in the bundled corpora (`N-NSF`, `A-ASN`) do not carry a declension
/// digit, so the declension is derived from the lemma's nominative
/// ending, with a per-Strong exception table for the frequent lemmas
/// whose ending is misleading (e.g. τέλος, ἔθνος: genitive in -ους,
/// third declension). CATSS noun codes that encode it (`N1-`…`N3-`)
/// and the `A3` adjective class take precedence; `A1` thematic
/// adjectives follow the form's gender (1st declension feminine,
/// 2nd masculine/neuter).
String? describeGreekParsing(
  String code, {
  required bool septuagint,
  String lemma = '',
  String strong = '',
}) {
  // Compound/crasis codes (`C+RPNS`, `RA+AASN`) join two tagged
  // fragments; describe each fragment and join with '+'.
  if (code.contains('+')) {
    const prefixes = [
      'RP',
      'RD',
      'RA',
      'RR',
      'RI',
      'RX',
      'N1',
      'N2',
      'N3',
      'A1',
      'A2',
      'A3',
      'C',
      'P',
      'X',
      'D',
      'I',
      'M',
      'N',
      'A',
      'R',
      'T',
      'S',
      'F',
      'K',
      'Q',
    ];
    final described = <String>[];
    for (final fragment in code.split('+')) {
      String? text;
      for (final prefix in prefixes) {
        if (fragment == prefix) {
          text = describeGreekParsing(
            prefix,
            septuagint: septuagint,
            lemma: lemma,
            strong: strong,
          );
          break;
        }
        if (fragment.startsWith(prefix) && fragment.length > prefix.length) {
          text = describeGreekParsing(
            '${prefix}-${fragment.substring(prefix.length)}',
            septuagint: septuagint,
            lemma: lemma,
            strong: strong,
          );
          break;
        }
      }
      if (text != null) described.add(text);
    }
    return described.isEmpty ? null : described.join(' + ');
  }
  final parts = code.split('-');
  final category = parts.first;
  final classes = septuagint
      ? const {
          'C': 'Conjunção',
          'P': 'Preposição',
          'D': 'Advérbio',
          'I': 'Interjeição',
          'M': 'Numeral',
          'RA': 'Artigo',
          'RP': 'Pronome pessoal',
          'RD': 'Pronome demonstrativo',
          'RR': 'Pronome relativo',
          'RI': 'Pronome interrogativo',
          'RX': 'Pronome indefinido',
          'X': 'Forma indeclinável',
        }
      : const {
          'N': 'Substantivo',
          'A': 'Adjetivo',
          'T': 'Artigo',
          'P': 'Pronome pessoal',
          'R': 'Pronome relativo',
          'C': 'Pronome recíproco',
          'D': 'Pronome demonstrativo',
          'F': 'Pronome reflexivo',
          'S': 'Pronome possessivo',
          'K': 'Pronome correlativo',
          'I': 'Pronome interrogativo',
          'X': 'Pronome indefinido',
          'Q': 'Pronome correlativo interrogativo',
          'ADV': 'Advérbio',
          'CONJ': 'Conjunção',
          'PREP': 'Preposição',
          'PRT': 'Partícula',
          'COND': 'Conjunção condicional',
          'INJ': 'Interjeição',
          'HEB': 'Forma hebraica',
          'ARAM': 'Forma aramaica',
        };

  const cases = {
    'N': 'nominativo',
    'G': 'genitivo',
    'D': 'dativo',
    'A': 'acusativo',
    'V': 'vocativo',
  };
  const numbers = {'S': 'singular', 'P': 'plural', 'D': 'dual'};
  const genders = {'M': 'masculino', 'F': 'feminino', 'N': 'neutro'};
  const persons = {'1': '1ª pessoa', '2': '2ª pessoa', '3': '3ª pessoa'};
  const specials = {
    'PRI': 'nome próprio indeclinável',
    'NUI': 'numeral indeclinável',
    'LI': 'letra indeclinável',
    'OI': 'outra forma indeclinável',
    'C': 'comparativo',
    'S': 'superlativo',
    'ATT': 'ático',
    'I': 'interrogativa',
    'N': 'negativa',
    'K': 'correlativa',
  };
  // Case → reto/oblíquo specification for personal pronouns
  final caseSpec = cases.map((code, name) {
    // Nominativo (N) is "reto"; all others (genitivo, dativo, acusativo, vocativo) are "oblíquo"
    final isReto = code == 'N';
    return MapEntry(code, '${name} ${isReto ? '(reto)' : '(oblíquo)'}');
  });

  // CATSS noun categories carry the declension (`N1-`, `N2-`, `N3-`).
  // Adjective categories do not: `A1` is the thematic class (feminine
  // forms follow the 1st declension, masculine/neuter the 2nd) and
  // `A3` is the third-declension class. The base letter drives the
  // class lookup for digit-suffixed categories (`N1T`, `A3H`, …);
  // `ADV`, `ARAM` etc. stay whole.
  final nounDeclension = RegExp(r'^N([123])').firstMatch(category);
  final digitCategory = RegExp(r'^[NA][123]').hasMatch(category);
  final baseCategory = digitCategory ? category[0] : category;
  final formGender = RegExp(r'[NGDAV][SPD]([MFN])$')
      .firstMatch(parts.skip(1).join())?[1];
  final isPersonalPronoun = category == 'P' || category == 'RP';
  final indeclinable = parts.any(
    (part) => const {'PRI', 'NUI', 'LI', 'OI'}.contains(part),
  );

  final features = <String>[];
  void add(String? value) {
    if (value != null) features.add(value);
  }

  void nominal(String value) {
    // Possessive pronouns pack person before the case and repeat the
    // number (`S-1SASN` = 1ª pessoa, acusativo, singular, masculino);
    // the first number is the owner's, already implied by the person.
    final possessive = RegExp(r'^([123])[SPD]([NGDAV])([SPD])([MFN])?$')
        .firstMatch(value);
    if (possessive != null) {
      add(persons[possessive[1]]);
      add(cases[possessive[2]]);
      add(numbers[possessive[3]]);
      add(genders[possessive[4]]);
      return;
    }
    final inflection = RegExp(r'^([123])?([NGDAV])([SPD])([MFN])?$')
        .firstMatch(value);
    if (inflection == null) return;
    if (inflection[1] != null) {
      add(persons[inflection[1]]);
    } else if (isPersonalPronoun ||
        category == 'R' ||
        category == 'RR' ||
        (!septuagint && category == 'C')) {
      // αὐτός (3rd-person demosnstrative/personal), relative and
      // reciprocal pronouns carry no person digit in the code, but
      // their forms are third-person.
      add('3ª pessoa');
    }
    // Reto/oblíquo specification only for personal pronouns (P/RP):
    // nominativo (N) → reto; genitivo/dativo/acusativo/vocativo → oblíquo.
    // The leading digit here is the pronoun's person, never a declension.
    if (isPersonalPronoun) {
      add(caseSpec[inflection[2]] ?? cases[inflection[2]]);
    } else {
      add(cases[inflection[2]]);
    }
    add(numbers[inflection[3]]);
    add(genders[inflection[4]]);
  }

  if (category == 'V' || (septuagint && category.startsWith('V'))) {
    features.add('Verbo');
    final encoded = parts.skip(1).join();
    // CATSS (LXX modules) encodes the imperative mood as D and the
    // perfect/pluperfect tenses as X/Y; RP uses M, R and L instead.
    final verb = RegExp(
      r'^(2?)([PIFARXLY])([AMPEODNQ])([ISOMNPRD])([A-Z0-9]*)$',
    ).firstMatch(encoded);
    if (verb != null) {
      add(
        const {
          'P': 'presente',
          'I': 'imperfeito',
          'F': 'futuro',
          'A': 'aoristo',
          'R': 'perfeito',
          'X': 'perfeito',
          'L': 'mais-que-perfeito',
          'Y': 'mais-que-perfeito',
        }[verb[2]],
      );
      if (verb[1] == '2') features.add('segunda formação');
      add(
        const {
          'A': 'voz ativa',
          'M': 'voz média',
          'P': 'voz passiva',
          'E': 'voz média ou passiva',
          'D': 'depoente médio',
          'O': 'depoente passivo',
          'N': 'depoente médio ou passivo',
          'Q': 'impessoal',
        }[verb[3]],
      );
      add(
        const {
          'I': 'indicativo',
          'S': 'subjuntivo',
          'O': 'optativo',
          'M': 'imperativo',
          'D': 'imperativo',
          'N': 'infinitivo',
          'P': 'particípio',
          'R': 'particípio imperativo',
        }[verb[4]],
      );
      final ending = verb[5]!;
      if (RegExp(r'^[123][SPD]$').hasMatch(ending)) {
        add(persons[ending[0]]);
        add(numbers[ending[1]]);
      } else {
        nominal(ending);
      }
    }
  } else {
    add(
      classes[baseCategory] ??
          (septuagint
              ? (category.startsWith('N')
                    ? 'Substantivo'
                    : category.startsWith('A')
                    ? 'Adjetivo'
                    : category.startsWith('R')
                    ? 'Pronome'
                    : null)
              : null),
    );
    // Conjunctions, prepositions, particles and conditionals are
    // indeclinable: specify their type/regency by Strong/lemma so the
    // line is not just the bare class name.
    add(_greekFunctionSubtype(category, strong, lemma, septuagint));
    // Declension for nouns and adjectives comes from the category
    // digit (CATSS), the Strong exception table, or the lemma ending.
    if (!indeclinable && (baseCategory == 'N' || baseCategory == 'A')) {
      add(
        _declensionLabel(
          nounDeclension?[1] ??
              (baseCategory == 'A' && category.startsWith('A3') ? '3' : null),
          lemma,
          strong,
          adjective: baseCategory == 'A',
          thematicAdjective: category.startsWith('A1'),
          formGender: formGender,
        ),
      );
    }
    for (final part in parts.skip(1)) {
      nominal(part);
      // Truncated LXX tags carry only part of the inflection
      // (`N-G` case only, `N-SF` number+gender only).
      if ((baseCategory == 'N' || baseCategory == 'A') &&
          !RegExp(r'^([123])?[NGDAV][SPD][MFN]?$').hasMatch(part)) {
        final caseOnly = RegExp(r'^([NGDAV])$').firstMatch(part);
        final numberGender = RegExp(r'^([SPD])([MFN])$').firstMatch(part);
        if (caseOnly != null) {
          add(cases[caseOnly[1]]);
        } else if (numberGender != null) {
          add(numbers[numberGender[1]]);
          add(genders[numberGender[2]]);
        }
      }
      if (part == 'I' || part == 'N' || part == 'K') {
        // Interrogativa/negativa/correlativa concordam com o rótulo
        // da classe (Advérbio masculino, Partícula/Conjunção feminino)
        // e não se repetem se o subtipo já as expressa; o `K` de
        // COND-K (κἂν) já é expresso pelo subtipo da função.
        final stem = switch (part) {
          'I' => 'interrogat',
          'N' => 'negativ',
          _ => 'correlativ',
        };
        if (category == 'COND' && part == 'K') {
          // covered by _greekFunctionSubtype
        } else if (!features.any((feature) => feature.contains(stem))) {
          final masculine = category == 'ADV' || category == 'PREP';
          add(switch (part) {
            'I' => masculine ? 'interrogativo' : 'interrogativa',
            'N' => masculine ? 'negativo' : 'negativa',
            _ => masculine ? 'correlativo' : 'correlativa',
          });
        }
      } else {
        add(specials[part]);
      }
    }
  }
  final unique = <String>[];
  for (final feature in features) {
    if (!unique.contains(feature)) unique.add(feature);
  }
  return unique.isEmpty ? null : unique.join(' · ');
}

/// Subtipo/função de conjunções, preposições, partículas e
/// condicionais gregas por número de Strong (e, em falta, pelo
/// lema sem diacríticos): essas classes são invariáveis, por isso
/// o código sozinho só diz "Conjunção"/"Preposição".
String? _greekFunctionSubtype(
  String category,
  String strong,
  String lemma,
  bool septuagint,
) {
  final number = strong
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^0+'), '');
  final byStrong = <String, Map<String, String>>{
    'CONJ': const {
      '2532': 'coordenativa copulativa',
      '1161': 'coordenativa adversativa',
      '235': 'adversativa',
      '1063': 'explicativa causal',
      '2443': 'final/consecutiva',
      '3754': 'declarativa/causal',
      '1360': 'causal',
      '3767': 'conclusiva/transicional',
      '3761': 'negativa copulativa',
      '3777': 'negativa copulativa',
      '3752': 'temporal',
      '5613': 'comparativa/temporal/causal',
      '3704': 'final',
      '1487': 'condicional',
      '2228': 'disjuntiva',
    },
    'COND': const {
      '2579': 'condicional-concessiva',
      '1512': 'condicional enfática',
      '1437': 'condicional hipotética',
    },
    'PRT': const {
      '3361': 'negativa proibitiva/deprecativa',
      '3756': 'negativa declarativa',
      '3780': 'negativa interrogativa enfática',
      '2228': 'disjuntiva',
      '5037': 'copulativa',
      '3303': 'correlativa enfática',
      '302': 'potencial (ἄν)',
      '686': 'inferencial',
    },
    'PREP': const {
      '1722': 'invariável · rege dativo',
      '1519': 'invariável · rege acusativo',
      '1537': 'invariável · rege genitivo',
      '575': 'invariável · rege genitivo',
      '4314': 'invariável · rege acusativo',
      '1909': 'invariável · rege genitivo, dativo ou acusativo',
      '2596': 'invariável · rege genitivo ou acusativo',
      '1223': 'invariável · rege genitivo ou acusativo',
      '4012': 'invariável · rege genitivo ou acusativo',
      '3326': 'invariável · rege genitivo ou acusativo',
      '5259': 'invariável · rege genitivo ou acusativo',
      '5228': 'invariável · rege genitivo',
      '4862': 'invariável · rege dativo',
      '3844': 'invariável · rege genitivo, dativo ou acusativo',
      '4296': 'invariável · rege dativo',
      '2193': 'invariável · rege genitivo ou acusativo',
      '3549': 'invariável · rege dativo',
    },
  };
  if (category == 'CONJ' || (septuagint && category == 'C')) {
    final hit = byStrong['CONJ']?[number];
    if (hit != null) return hit;
    return switch (normalize(lemma)) {
      'και' => 'coordenativa copulativa',
      'δε' => 'coordenativa adversativa',
      'αλλα' => 'adversativa',
      'γαρ' => 'explicativa causal',
      'ινα' => 'final/consecutiva',
      'οτι' => 'declarativa/causal',
      'διοτι' => 'causal',
      'ουν' => 'conclusiva/transicional',
      'ουδε' || 'ουτε' => 'negativa copulativa',
      'οταν' => 'temporal',
      'ως' => 'comparativa/temporal/causal',
      'οπως' => 'final',
      _ => 'invariável',
    };
  }
  if (category == 'COND') {
    // εἰ (1487): o rótulo "Conjunção condicional" já é a especificação.
    if (number == '1487') return null;
    return byStrong['COND']?[number] ?? 'condicional';
  }
  if (category == 'PRT') {
    return byStrong['PRT']?[number];
  }
  if (category == 'PREP' || (septuagint && category == 'P')) {
    return byStrong['PREP']?[number] ?? 'invariável';
  }
  return null;
}

/// Per-Strong declensions whose nominative ending misleads the general
/// rule below (e.g. τέλος/ἔθνος: third declension despite ending -ος).
/// Derived from the genitive singular forms in the RP2005 corpus.
const _declensionExceptions = <String, String>{
  '899': '3', // βάθος
  '1025': '3', // βρέφος
  '1051': '3', // γάλα
  '1085': '3', // γένος
  '1098': '3', // γλεῦκος
  '1135': '3', // γυνή
  '1484': '3', // ἔθνος
  '1491': '3', // εἶδος
  '1656': '3', // ἔλεος
  '2118': '3', // εὐθύτης
  '2285': '3', // θάμβος
  '2771': '3', // κέρδος
  '2785': '3', // κῆτος
  '2904': '3', // κράτος
  '3064': '2', // λοιπόν
  '3313': '3', // μέρος
  '3617': '2', // οἰκοδεσπότης
  '3690': '3', // ὄξος
  '3735': '3', // ὄρος
  '3827': '2', // πάμπολυς
  '4128': '3', // πλῆθος
  '4144': '3', // πλόος
  '4183': '2', // πολύς
  '4210': '2', // πορφυροῦς
  '4240': '3', // πραΰτης
  '4470': '3', // ῥάκος
  '4636': '3', // σκῆνος
  '4655': '3', // σκότος
  '4764': '3', // στρῆνος
  '5038': '3', // τεῖχος
  '5056': '3', // τέλος
  '5311': '3', // ὕψος
  '5579': '3', // ψεῦδος
};

String? _declensionLabel(
  String? encoded,
  String lemma,
  String strong, {
  required bool adjective,
  bool thematicAdjective = false,
  String? formGender,
}) {
  const labels = {
    '1': '1ª declinação',
    '2': '2ª declinação',
    '3': '3ª declinação',
  };
  if (encoded != null) return labels[encoded];
  // Thematic (A1) adjectives follow the 1st declension in the
  // feminine and the 2nd in the masculine/neuter, by the form itself.
  if (thematicAdjective && formGender != null && lemma.trim().isEmpty) {
    return labels[formGender == 'F' ? '1' : '2'];
  }
  final number = strong
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^0+'), '');
  final exception = _declensionExceptions[number];
  if (exception != null) return labels[exception];
  if (lemma.trim().isEmpty) return null;
  // Dictionary-form proper names (capitalized lemma) are indeclinable
  // in the corpus tagging; showing a guessed declension would mislead.
  if (RegExp(r'^\p{Lu}', unicode: true).hasMatch(lemma.trim())) return null;
  final folded = normalize(lemma);
  // Neuters in -μα and abstracts in -ότης are third declension even
  // though the nominative ends in -α / -ης.
  if (folded.endsWith('μα') || folded.endsWith('οτησ')) {
    return labels['3'];
  }
  if (folded.endsWith('α') ||
      folded.endsWith('η') ||
      folded.endsWith('ασ') ||
      (folded.endsWith('ησ') && !adjective)) {
    return labels['1'];
  }
  if (folded.endsWith('οσ') || folded.endsWith('ον')) {
    return labels['2'];
  }
  return labels['3'];
}
