import 'dart:convert';

import 'inflate.dart';
import 'book_names.dart';
import 'library.dart';
import 'lxt_sword.dart';

const lxtEdition = 'Septuaginta · Alfred Rahlfs (1935)';
const lxtAttribution =
    'Alfred Rahlfs · Württembergische Bibelanstalt, Stuttgart (1935). '
    'Módulo CrossWire LXX 3.2, baseado no CCAT/CATSS. Uso não comercial.';

({List<int> bytes, Map<String, Verse> verses}) prepareLxtImport(
  ({List<int> bytes, Map<String, dynamic> lexicon, String? canon}) input,
) {
  try {
    final bytes = input.canon == null
        ? input.bytes
        : convertSwordLxt(input.bytes, input.canon!);
    return (
      bytes: bytes,
      verses: parseLxt((bytes: bytes, lexicon: input.lexicon)),
    );
  } on RangeError {
    throw const FormatException('O ZIP da Septuaginta está incompleto.');
  } on StateError {
    throw const FormatException('O ZIP da Septuaginta está inválido.');
  }
}

Map<String, Verse> parseLxt(
  ({List<int> bytes, Map<String, dynamic> lexicon}) input,
) {
  try {
    final data = jsonDecode(utf8.decode(gunzipBytes(input.bytes)));
    if (data is! Map || data['format'] != 'scripture-forge-lxt-v1') {
      throw const FormatException('Formato de módulo LXT desconhecido.');
    }
    final rows = data['rows'] as List;
    if (rows.isEmpty) {
      throw const FormatException('O módulo LXT está vazio.');
    }
    final staging = Library();
    staging.addCorpus(
      lxtEdition,
      [
        for (final row in rows.cast<List>())
          [canonicalCitation(row[0] as String), row[1], row[2]],
      ],
      lexicon: input.lexicon,
      source: lxtAttribution,
    );
    return staging.editions[lxtEdition]!;
  } on TypeError {
    throw const FormatException('Estrutura inválida no módulo LXT.');
  } on RangeError {
    throw const FormatException('Há registros incompletos no módulo LXT.');
  }
}
