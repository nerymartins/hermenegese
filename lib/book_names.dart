import 'library.dart' show normalize;

// Canonical labels and aliases used by VPL and the command line.
const _bookNames = '''Gênesis|GEN|Genesis|Gen|Ge
Êxodo|EXO|Exodus|Exod|Ex
Levítico|LEV|Leviticus|Lev|Le
Números|NUM|Numbers|Num|Nu
Deuteronômio|DEU|Deuteronomy|Deut|De
Josué|JOS|Joshua|Josh|Jos
Juízes|JDG|Judges|Judg|Jud|Judg|Jdg
Rute|RUT|Ruth|Ruth|Ru
1 Samuel|1SA|1 Samuel|1Sam|1Sa
2 Samuel|2SA|2 Samuel|2Sam|2Sa
1 Reis|1KI|1 Kings|1Kgs|1Ki
2 Reis|2KI|2 Kings|2Kgs|2Ki
1 Crônicas|1CH|1 Chronicles|1Chr|1Ch
2 Crônicas|2CH|2 Chronicles|2Chr|2Ch
Esdras|EZR|Ezra|Ezra|Ezr
Neemias|NEH|Nehemiah|Neh|Ne
Ester|EST|Esther|Esth|Es
Jó|JOB|Job|Job|Job
Salmos|PSA|Psalm|Ps|Ps|Psa|Psalms|Pss
Provérbios|PRO|Proverbs|Prov|Pr
Eclesiastes|ECC|Ecclesiastes|Eccl|Ec
Cântico dos Cânticos|SOL|Song of Solomon|Song|So|SNG|Cant
Isaías|ISA|Isaiah|Isa|Isa
Jeremias|JER|Jeremiah|Jer|Jer
Lamentações|LAM|Lamentations|Lam|La
Ezequiel|EZE|Ezekiel|Ezek|Eze|EZK|Eze
Daniel|DAN|Daniel|Dan|Da
Oseias|HOS|Hosea|Hos|Ho
Joel|JOE|Joel|Joel|Joe|JOL
Amós|AMO|Amos|Amos|Am
Obadias|OBA|Obadiah|Obad|Ob
Jonas|JON|Jonah|Jonah|Jon
Miqueias|MIC|Micah|Mic|Mic
Naum|NAH|Nahum|Nah|Na|NAM
Habacuque|HAB|Habakkuk|Hab|Hab
Sofonias|ZEP|Zephaniah|Zeph|Zep
Ageu|HAG|Haggai|Hag|Hag
Zacarias|ZEC|Zechariah|Zech|Zec
Malaquias|MAL|Malachi|Mal|Mal
Mateus|MAT|Matthew|Mt|Mat|Matt|Mt
Marcos|MAR|Mark|Mr|MRK|Mark|Mar|Mk
Lucas|LUK|Luke|Lu
João|JOH|John|Joh|JHN|Jhn|Jn
Atos|ACT|Acts|Ac
Romanos|ROM|Romans|Ro
1 Coríntios|1CO|1 Corinthians|1Co
2 Coríntios|2CO|2 Corinthians|2Co
Gálatas|GAL|Galatians|Ga
Efésios|EPH|Ephesians|Eph
Filipenses|PHI|Philippians|Php|PHP|Php
Colossenses|COL|Colossians|Col
1 Tessalonicenses|1TH|1 Thessalonians|1Th
2 Tessalonicenses|2TH|2 Thessalonians|2Th
1 Timóteo|1TI|1 Timothy|1Ti
2 Timóteo|2TI|2 Timothy|2Ti
Tito|TIT|Titus|Tit
Filemom|PHM|Philemon|Phm
Hebreus|HEB|Hebrews|Heb
Tiago|JAM|James|Jas|JAS|Jas|Jam
1 Pedro|1PE|1 Peter|1Pe
2 Pedro|2PE|2 Peter|2Pe
1 João|1JO|1 John|1Jo|1JN
2 João|2JO|2 John|2Jo|2JN
3 João|3JO|3 John|3Jo|3JN
Judas|JUD|Jude|Jude|JDE|Jd|Jude
Apocalipse|REV|Revelation|Re
Tobias|TOB
Judite|JDT
Ester grego|ESG
Sabedoria|WIS
Eclesiástico|SIR
Baruque|BAR
Daniel grego|DNG
1 Macabeus|1MA
2 Macabeus|2MA
3 Macabeus|3MA
4 Macabeus|4MA
1 Esdras|1ES
4 Esdras|4ES
Oração de Manassés|PRM
Salmos de Salomão|PssSol|Psalms of Solomon
Carta de Jeremias|EpJer|Epistle of Jeremiah
Oração de Azarias|PrAzar|Prayer of Azariah
Susana|Sus|Susanna
Bel e o Dragão|Bel|Bel and the Dragon
1 Enoque|1En|1 Enoch
Odes|Odes
Salmos adicionais|PSX''';

final _bookAliases = {
  for (final row in _bookNames.split('\n').map((line) => line.split('|')))
    for (final alias in row) normalize(alias): row.first,
};

String? biblicalBook(String candidate) => _bookAliases[normalize(candidate)];

final _address = RegExp(r'^(.*?)\s+(\d+(?::\d+(?:\s*[-–]\s*(?:\d+:)?\d+)?)?)$');

String canonicalCitation(String citation) {
  final trimmed = citation.trim();
  final match = _address.firstMatch(trimmed);
  if (match == null) return trimmed;
  final name = biblicalBook(match[1]!);
  if (name == null) return trimmed;
  return '$name ${match[2]}';
}

final canonicalBibleBooks = List<String>.unmodifiable(
  _bookNames.split('\n').map((row) => row.split('|').first),
);

const _osisCodes =
    'Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan Hos Joel Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal Matt Mark Luke John Acts Rom 1Cor 2Cor Gal Eph Phil Col 1Thess 2Thess 1Tim 2Tim Titus Phlm Heb Jas 1Pet 2Pet 1John 2John 3John Jude Rev Tob Jdt AddEsth Wis Sir Bar AddDan 1Macc 2Macc 3Macc 4Macc 1Esd 2Esd PrMan PsSol EpJer PrAzar Sus Bel 1En Odes AddPs';
final _osisByBook = Map.fromIterables(
  _bookNames.split('\n').map((line) => line.split('|').first),
  _osisCodes.split(' '),
);
String? osisBookCode(String book) => _osisByBook[book];
String? bookFromOsis(String code) =>
    _osisByBook.entries
        .where((entry) => entry.value == code)
        .firstOrNull
        ?.key ??
    biblicalBook(code);

const _usfmAlternatives = {
  'Cântico dos Cânticos': 'SNG',
  'Joel': 'JOL',
  'Ezequiel': 'EZK',
  'Naum': 'NAM',
  'Marcos': 'MRK',
  'João': 'JHN',
  'Filipenses': 'PHP',
  'Tiago': 'JAS',
  '1 João': '1JN',
  '2 João': '2JN',
  '3 João': '3JN',
};
final _bookCodes = {
  for (final row in _bookNames.split('\n').map((line) => line.split('|')))
    row.first: row[1],
};
String? usfmBookCode(String book) =>
    _usfmAlternatives[book] ?? _bookCodes[book];

final _citationBooks = Map.fromIterables(
  _bookNames.split('\n').map((row) => row.split('|').first),
  'Gn Êx Lv Nm Dt Js Jz Rt 1Sm 2Sm 1Rs 2Rs 1Cr 2Cr Ed Ne Et Jó Sl Pv Ec Ct Is Jr Lm Ez Dn Os Jl Am Ob Jn Mq Na Hc Sf Ag Zc Ml Mt Mc Lc Jo At Rm 1Co 2Co Gl Ef Fp Cl 1Ts 2Ts 1Tm 2Tm Tt Fm Hb Tg 1Pe 2Pe 1Jo 2Jo 3Jo Jd Ap Tb Jt EtGr Sb Eclo Br DnGr 1Mc 2Mc 3Mc 4Mc 1Esd 4Esd OrMan SlSal CapJer OrAz Sus Bel 1En Odes SlAd'
      .split(' '),
);
String citationBookCode(String book) => _citationBooks[book] ?? book;
