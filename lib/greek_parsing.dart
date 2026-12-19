import 'library.dart' show normalize;

/// Describes Robinson–Pierpont and CATSS morphology in Brazilian Portuguese.
///
/// [lemma] and [strong] feed the declension label: the RP/CATSS codes
/// in the bundled corpora (`N-NSF`, `A-ASN`) do not carry a declension
/// digit, so the declension is derived from the lemma's nominative
/// ending, with a per-Strong exception table for the frequent lemmas
/// whose ending is misleading (e.g. τέλος, ἔθνος: genitive in -ους,
/// third declension). CATSS codes that do encode it (`N1-`, `A2-`, …)
/// take precedence.
String? describeGreekParsing(
  String code, {
  required bool septuagint,
  String lemma = '',
  String strong = '',
}) {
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
  };
  // Case → reto/oblíquo specification for personal pronouns
  final caseSpec = cases.map((code, name) {
    // Nominativo (N) is "reto"; all others (genitivo, dativo, acusativo, vocativo) are "oblíquo"
    final isReto = code == 'N';
    return MapEntry(code, '${name} ${isReto ? '(reto)' : '(oblíquo)'}');
  });

  // CATSS codes may carry the declension in the category (`N1-`, `A3-`);
  // the base letter drives the class lookup either way.
  final categoryDeclension = RegExp(r'^[NA]([123])').firstMatch(category);
  final baseCategory =
      (category.startsWith('N') || category.startsWith('A'))
      ? category[0]
      : category;
  final isPersonalPronoun = category == 'P' || category == 'RP';
  final indeclinable = parts.any(
    (part) => const {'PRI', 'NUI', 'LI', 'OI'}.contains(part),
  );

  final features = <String>[];
  void add(String? value) {
    if (value != null) features.add(value);
  }

  void nominal(String value) {
    final inflection = RegExp(r'^([123])?([NGDAV])([SPD])([MFN])?$')
        .firstMatch(value);
    if (inflection == null) return;
    add(persons[inflection[1]]);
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
    final verb = RegExp(r'^(2?)([PIFARXL])([AMPEODNQ])([ISOMNPR])([A-Z0-9]*)$')
        .firstMatch(encoded);
    if (verb != null) {
      add(
        const {
          'P': 'presente',
          'I': 'imperfeito',
          'F': 'futuro',
          'A': 'aoristo',
          'R': 'perfeito',
          'L': 'mais-que-perfeito',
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
    // Declension for nouns and adjectives comes from the category
    // digit (CATSS), the Strong exception table, or the lemma ending.
    if (!indeclinable && (baseCategory == 'N' || baseCategory == 'A')) {
      add(
        _declensionLabel(
          categoryDeclension?[1],
          lemma,
          strong,
          adjective: baseCategory == 'A',
        ),
      );
    }
    for (final part in parts.skip(1)) {
      nominal(part);
      if (category == 'PRT' && part == 'N') {
        features.add('negativa');
      } else {
        add(specials[part]);
      }
    }
  }
  return features.isEmpty ? null : features.join(' · ');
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
}) {
  const labels = {
    '1': '1ª declinação',
    '2': '2ª declinação',
    '3': '3ª declinação',
  };
  if (encoded != null) return labels[encoded];
  if (lemma.trim().isEmpty) return null;
  // Dictionary-form proper names (capitalized lemma) are indeclinable
  // in the corpus tagging; showing a guessed declension would mislead.
  if (RegExp(r'^\p{Lu}', unicode: true).hasMatch(lemma.trim())) return null;
  final number = strong
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^0+'), '');
  final exception = _declensionExceptions[number];
  if (exception != null) return labels[exception];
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
