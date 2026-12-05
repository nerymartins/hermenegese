final _glossSeparator = RegExp(r'[,;]');
final _leadingArticle = RegExp(
  r'^(?:um|uma|uns|umas|o|a|os|as)\s+',
  caseSensitive: false,
);
final _glossEnd = RegExp(r'[.?!:]+$');
final _glossWhitespace = RegExp(r'\s+');

const _excludedSummaryGlosses = {
  'planta em flor',
  'planta verde',
  'ainda verde',
  'brotos verdes',
  'verdor',
};

// Review complete glosses by lemma so other senses keep their wording.
const _reviewedGlosses = {
  'H781': {'desposar': 'prometer em casamento'},
  'H1794': {'quebrantar': 'esmagar'},
  'H1947': {'estultícia': 'tolice'},
  'H1948': {'estultícia': 'tolice'},
  'H2100': {'manar': 'fluir'},
  'H2296': {'cingir os lombos': 'prender a roupa com um cinto'},
  'H2534': {'peçonha': 'veneno'},
  'H2836': {'ligar com um varão': 'unir com uma barra'},
  'H3639': {'opróbrio': 'humilhação'},
  'H5098': {'bramir': 'rugir'},
  'H5265': {'desarraigar': 'arrancar'},
  'H5342': {'renovo': 'broto'},
  'H5749': {'admoestar': 'advertir'},
  'H6118': {'galardão': 'recompensa'},
  'H6635': {'hoste': 'exército'},
  'H6969': {'prantear': 'lamentar'},
  'H7901': {'jazer': 'estar deitado'},
  'H8591': {'escarnecer': 'zombar'},
  'G535': {'completação': 'conclusão'},
  'G892': {'chaff': 'cascas de grãos'},
  'G3031': {'censer': 'incensário'},
  'G4083': {'cubit': 'côvado'},
  'G5286': {'escabelo de pé': 'apoio para os pés'},
};

const _historicalGlosses = {
  'côvado': 'côvado (medida de comprimento)',
  'siclo': 'siclo (unidade de peso e valor)',
  'éfode': 'éfode (veste ritual)',
};

final _strongPadding = RegExp(r'^([HGA])0+(?=\d)');

String lexicalMeaning(Iterable<String> glosses, {String strong = ''}) {
  final code = strong.trim().toUpperCase().replaceFirstMapped(
    _strongPadding,
    (match) => match[1]!,
  );
  final reviewed = _reviewedGlosses[code];
  final unique = <String, String>{};
  for (final gloss in glosses) {
    for (final part in gloss.split(_glossSeparator)) {
      final text = part
          .trim()
          .replaceFirst(_leadingArticle, '')
          .replaceFirst(_glossEnd, '')
          .trim()
          .replaceAll(_glossWhitespace, ' ');
      final key = text.toLowerCase();
      if (key.isNotEmpty && !_excludedSummaryGlosses.contains(key)) {
        final plain = reviewed?[key] ?? text;
        final plainKey = plain.toLowerCase();
        unique.putIfAbsent(
          plainKey,
          () => _historicalGlosses[plainKey] ?? plain,
        );
      }
    }
  }
  return unique.values.join(', ');
}
