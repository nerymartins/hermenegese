import 'dart:convert';

import 'book_names.dart';
import 'library.dart';

const adaptationCredit =
    'adaptado por Hugo Martins do site estudosadventistas.com.br com auxílio de inteligência virtual';

enum LocalResourceKind {
  commentary('comentario', 'Comentário'),
  lexicon('lexico', 'Léxico'),
  book('obra', 'Obra de referência');

  const LocalResourceKind(this.code, this.label);
  final String code, label;
}

class LocalResource {
  LocalResource.fromJson(Map<String, dynamic> json)
    : title = requiredText(json['titulo'], 'titulo'),
      source = json['fonte'] is String ? (json['fonte'] as String).trim() : '',
      kind = LocalResourceKind.values.firstWhere(
        (kind) => kind.code == normalize(requiredText(json['tipo'], 'tipo')),
        orElse: () => throw const FormatException(
          'Tipo desconhecido. Use comentario, lexico ou obra.',
        ),
      ) {
    if (kind == LocalResourceKind.book) {
      text = requiredText(json['texto'], 'texto');
    } else {
      final raw = json['entradas'];
      if (raw is! Map<String, dynamic> || raw.isEmpty) {
        throw const FormatException(
          'Informe um objeto "entradas" com referências ou identificadores e seus textos.',
        );
      }
      for (final row in raw.entries) {
        final key = kind == LocalResourceKind.commentary
            ? normalize(canonicalCitation(row.key))
            : lexicalKey(row.key);
        if (key.isEmpty || entries.containsKey(key)) {
          throw FormatException('Identificador vazio ou repetido: ${row.key}.');
        }
        entries[key] = requiredText(row.value, 'entradas');
      }
    }
  }

  final String title, source;
  final LocalResourceKind kind;
  final entries = <String, String>{};
  String text = '';

  Map<String, dynamic> toJson() => {
    'titulo': title,
    'tipo': kind.code,
    if (source.isNotEmpty) 'fonte': source,
    if (kind == LocalResourceKind.book) 'texto': text else 'entradas': entries,
  };

  String? forVerse(Verse verse) => kind == LocalResourceKind.commentary
      ? entries[normalize(canonicalCitation(verse.reference))] ??
            entries[normalize(verse.chapter)]
      : null;

  String? forWord(Word word) => kind == LocalResourceKind.lexicon
      ? entries[lexicalKey(word.strong)] ??
            entries[word.lemmaKey] ??
            entries[normalize(word.form)]
      : null;
}

final _strongNumber = RegExp(r'^([gh])0*(\d+)$');

String lexicalKey(String text) {
  final key = normalize(text);
  final match = _strongNumber.firstMatch(key);
  return match == null ? key : '${match[1]}${match[2]}';
}

final _verseLine = RegExp(r'^(.+?)\s+(\d+:\d+)\s+(.+)$');

String editionFromVpl(
  String title,
  String data, {
  String? source,
  String? adaptation,
}) {
  final verses = <Map<String, String>>[];
  final seen = <String>{};
  for (final (index, original) in const LineSplitter().convert(data).indexed) {
    final line = original.trim();
    if (line.isEmpty || line.startsWith('//') || line.startsWith('#')) continue;
    final match = _verseLine.firstMatch(line);
    if (match == null) {
      throw FormatException(
        'Linha ${index + 1}: use uma referência seguida do texto, como Gen 1:1.',
      );
    }
    final reference = canonicalCitation('${match[1]} ${match[2]}');
    if (!seen.add(normalize(reference))) {
      throw FormatException(
        'Linha ${index + 1}: referência repetida ($reference).',
      );
    }
    verses.add({'referencia': reference, 'texto': match[3]!.trim()});
  }
  if (verses.isEmpty)
    throw const FormatException('O arquivo não contém versículos.');
  final rtl = RegExp(r'[\u0590-\u08ff]');
  return jsonEncode({
    'edicao': title,
    if (source != null) 'fonte': source,
    if (adaptation != null) 'adaptacao': adaptation,
    if (verses.take(8).every((verse) => rtl.hasMatch(verse['texto']!)))
      'direcao': 'rtl',
    'versiculos': verses,
  });
}

const _windowsSpecial = [
  0x20ac,
  0x81,
  0x201a,
  0x192,
  0x201e,
  0x2026,
  0x2020,
  0x2021,
  0x2c6,
  0x2030,
  0x160,
  0x2039,
  0x152,
  0x8d,
  0x17d,
  0x8f,
  0x90,
  0x2018,
  0x2019,
  0x201c,
  0x201d,
  0x2022,
  0x2013,
  0x2014,
  0x2dc,
  0x2122,
  0x161,
  0x203a,
  0x153,
  0x9d,
  0x17e,
  0x178,
];

String decodeLocalText(List<int> bytes, {bool legacyText = false}) {
  if (bytes.length >= 2) {
    final littleEndian = bytes[0] == 0xff && bytes[1] == 0xfe;
    final bigEndian = bytes[0] == 0xfe && bytes[1] == 0xff;
    if (littleEndian || bigEndian) {
      if (bytes.length.isOdd)
        throw const FormatException('Arquivo UTF-16 incompleto.');
      return String.fromCharCodes([
        for (var i = 2; i < bytes.length; i += 2)
          littleEndian
              ? bytes[i] | (bytes[i + 1] << 8)
              : (bytes[i] << 8) | bytes[i + 1],
      ]);
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    if (!legacyText)
      throw const FormatException('Salve o JSON em UTF-8 ou UTF-16 com BOM.');
    return String.fromCharCodes(
      bytes.map(
        (byte) =>
            byte >= 0x80 && byte < 0xa0 ? _windowsSpecial[byte - 0x80] : byte,
      ),
    );
  }
}
