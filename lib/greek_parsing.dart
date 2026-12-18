/// Describes Robinson–Pierpont and CATSS morphology in Brazilian Portuguese.
String? describeGreekParsing(String code, {required bool septuagint}) {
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
  const declensions = {
    '1': '1ª declinação',
    '2': '2ª declinação',
    '3': '3ª declinação',
  };
  // Case → reto/oblíquo specification for personal pronouns
  final caseSpec = cases.map((code, name) {
    // Nominativo (N) is "reto"; all others (genitivo, dativo, acusativo, vocativo) are "oblíquo"
    final isReto = code == 'N';
    return MapEntry(code, '${name} ${isReto ? '(reto)' : '(oblíquo)'}');
  });

  final features = <String>[];
  void add(String? value) {
    if (value != null) features.add(value);
  }

  void nominal(String value) {
    final inflection = RegExp(r'^([123])?([NGDAV])([SPD])([MFN])?$')
        .firstMatch(value);
    if (inflection == null) return;
    add(persons[inflection[1]]);
    // Add declension (1ª/2ª/3ª declinação) for nouns and adjectives
    if (inflection[1] != null) {
      add(declensions[inflection[1]]);
    }
    // Add reto/oblíquo specification APENAS para pronomes pessoais
    // A presença do dígito de pessoa (1, 2, 3) indica pronome pessoal
    // Nominativo (N) → reto; todos os outros casos (G, D, A, V) → oblíquo
    if (inflection[1] != null) {
      final caseName = caseSpec[inflection[2]] ?? cases[inflection[2]]!;
      add(caseName);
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
      classes[category] ??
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
