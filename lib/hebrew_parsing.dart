const _hebrewStems = {
  'q': 'Qal',
  'N': 'Nifal',
  'p': 'Piel',
  'P': 'Pual',
  'h': 'Hifil',
  'H': 'Hofal',
  't': 'Hitpael',
  'o': 'Polel',
  'O': 'Polal',
  'r': 'Hitpolel',
  'm': 'Poel',
  'M': 'Poal',
  'k': 'Palel',
  'K': 'Pulal',
  'Q': 'Qal passivo',
  'l': 'Pilpel',
  'L': 'Polpal',
  'f': 'Hitpalpel',
  'D': 'Nitpael',
  'j': 'Pealal',
  'i': 'Pilel',
  'u': 'Hotpaal',
  'c': 'Tifil',
  'v': 'Hishtafel',
  'w': 'Nitpalel',
  'y': 'Nitpoel',
  'z': 'Hitpoel',
};
const _aramaicStems = {
  'q': 'Peal',
  'Q': 'Peil',
  'u': 'Hitpeel',
  'p': 'Pael',
  'P': 'Itpaal',
  'M': 'Hitpaal',
  'a': 'Afél',
  'h': 'Hafél',
  's': 'Safél',
  'e': 'Shafél',
  'H': 'Hofal',
  'i': 'Itpeel',
  't': 'Hishtafel',
  'v': 'Ishtafel',
  'w': 'Hitafel',
  'o': 'Polel',
  'z': 'Itpoel',
  'r': 'Hitpolel',
  'f': 'Hitpalpel',
  'b': 'Hefal',
  'c': 'Tifel',
  'm': 'Poel',
  'l': 'Palpel',
  'L': 'Itpalpel',
  'O': 'Itpolel',
  'G': 'Ittafal',
};
const _westminsterStems = {
  'q': 'Qal',
  'n': 'Nifal',
  'p': 'Piel',
  'P': 'Pual',
  'h': 'Hifil',
  'H': 'Hofal',
  'Q': 'Qal passivo',
  't': 'Hitpael',
  'a': 'Palel',
  'b': 'Pealal',
  'c': 'Pilel',
  'd': 'Pilpel',
  'e': 'Polel',
  'k': 'Poel',
  'm': 'Tifil',
  'f': 'Polal',
  'g': 'Polpal',
  'i': 'Pulal',
  'l': 'Poal',
  'u': 'Hotpaal',
  'v': 'Hitpolel',
  'y': 'Hitpoel',
  'w': 'Hitpalpel',
  's': 'Hishtafel',
  'x': 'Nitpael',
  'N': 'Peal',
  'M': 'Pael',
  'O': 'Peil',
  'A': 'Afél',
  'B': 'Hafél',
  'S': 'Hitpaal',
  'F': 'Hitpeel',
  'G': 'Hitpolel',
  'I': 'Ishtafel',
  'L': 'Itpeel',
  'R': 'Shafél',
  'D': 'Hofal',
  'K': 'Itpaal',
  'V': 'Itpoel',
};
const _conjugations = {
  'p': 'Perfeito (qatal)',
  'q': 'Perfeito consecutivo (weqatal)',
  'i': 'Imperfeito (yiqtol)',
  'w': 'Imperfeito consecutivo (wayyiqtol)',
  'h': 'Coortativo',
  'j': 'Jussivo',
  'v': 'Imperativo',
  'r': 'Particípio ativo',
  's': 'Particípio passivo',
  'a': 'Infinitivo absoluto',
  'c': 'Infinitivo construto',
};
const _classes = {
  'A': 'Adjetivo',
  'C': 'Conjunção',
  'D': 'Advérbio',
  'N': 'Substantivo',
  'P': 'Pronome',
  'R': 'Preposição',
  'S': 'Sufixo',
  'T': 'Partícula',
};
const _person = {'1': '1ª pessoa', '2': '2ª pessoa', '3': '3ª pessoa'};
const _gender = {
  'm': 'masculino',
  'f': 'feminino',
  'b': 'ambos os gêneros',
  'c': 'gênero comum',
};
const _number = {'s': 'singular', 'p': 'plural', 'd': 'dual'};
const _state = {
  'a': 'estado absoluto',
  'c': 'estado construto',
  'd': 'estado determinado',
};

String? hebrewStem(String code) {
  if (code.length < 3 || !const ['H', 'A'].contains(code[0])) return null;
  final stems = code[0] == 'A' ? _aramaicStems : _hebrewStems;
  for (final part in code.substring(1).split('/')) {
    if (part.startsWith('V') && part.length > 1) return stems[part[1]];
  }
  return null;
}

String _features(String tail, List<Map<String, String>> fields) => [
  for (var i = 0; i < fields.length && i < tail.length; i++)
    if (fields[i][tail[i]] case final label?) label,
].join(', ');

String _describePart(
  String part,
  Map<String, String> stems, {
  required bool westminster,
}) {
  if (part.isEmpty) return '';
  if (part[0] == (westminster ? 'v' : 'V') && part.length >= 3) {
    final type = part[2];
    final participle = type == (westminster ? 'P' : 'r') || type == 's';
    final infinitive = type == 'a' || type == 'c';
    final details = infinitive
        ? ''
        : _features(
            part.substring(3),
            participle
                ? [_gender, _number, _state]
                : [_person, _gender, _number],
          );
    return [
      'Verbo',
      if (stems[part[1]] case final stem?) stem,
      if (westminster && type == 'P')
        'Particípio ativo'
      else if (_conjugations[type] case final form?)
        form,
      if (details.isNotEmpty) details,
    ].join(' · ');
  }
  final kind = westminster && part[0] == 'n' ? 'N' : part[0];
  final label = _classes[kind];
  if (label == null) return '';
  final subtype = part.length < 2
      ? null
      : switch (kind) {
          'N' => const {
            'c': 'comum',
            'g': 'gentílico',
            'p': 'próprio',
          }[part[1]],
          'A' => const {
            'c': 'cardinal',
            'o': 'ordinal',
            'g': 'gentílico',
          }[part[1]],
          'T' ||
          'P' when westminster && part.startsWith('Pa') => 'artigo definido',
          _ => null,
        };
  final details = part.length < 2
      ? ''
      : switch (kind) {
          'N' ||
          'A' => _features(part.substring(2), [_gender, _number, _state]),
          'P' || 'S' when !westminster => _features(part.substring(2), [
            _person,
            _gender,
            _number,
          ]),
          _ => '',
        };
  return [
    label,
    if (subtype != null) subtype,
    if (details.isNotEmpty) details,
  ].join(' · ');
}

List<String> describeHebrewParsing(String code, {bool westminster = false}) {
  if (code.isEmpty) return [];
  if (westminster) {
    // In Westminster, uppercase P can also introduce an independent particle.
    final particle = const {
      'Pa': 'Artigo definido',
      'Pp': 'Preposição',
      'Pc': 'Conjunção',
      'Po': 'Marcador de objeto direto',
    }[code];
    if (particle != null) return [particle];
    final description = _describePart(
      code,
      _westminsterStems,
      westminster: true,
    );
    return [if (description.isNotEmpty) description];
  }
  if (!const ['H', 'A'].contains(code[0])) return [];
  final stems = code[0] == 'A' ? _aramaicStems : _hebrewStems;
  return [
    for (final part in code.substring(1).split('/'))
      if (_describePart(part, stems, westminster: false) case final text
          when text.isNotEmpty)
        text,
  ];
}

Map<String, Map<String, List<String>>> indexHebrewVerbExamples(
  Iterable<({String reference, String strong, String code})> words,
) {
  final index = <String, Map<String, List<String>>>{};
  for (final word in words) {
    final stem = hebrewStem(word.code);
    if (word.strong.isEmpty || stem == null) continue;
    final examples = index
        .putIfAbsent(word.strong, () => {})
        .putIfAbsent(stem, () => []);
    if (examples.length < 3 && !examples.contains(word.reference)) {
      examples.add(word.reference);
    }
  }
  return index;
}
