import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'inflate.dart';

/// Converts the official CrossWire LXX 3.2 ZIP without extracting any files.
List<int> convertSwordLxt(List<int> bytes, String canon) {
  final archive = ZipDecoder().decodeBytes(bytes);
  Uint8List entry(String filename) {
    final file = archive.findFile(filename);
    if (file == null || !file.isFile || file.size > 32 * 1024 * 1024) {
      throw const FormatException(
        'O ZIP precisa conter os arquivos do módulo CrossWire LXX.',
      );
    }
    return Uint8List.fromList((file.content as List).cast<int>());
  }

  final config = utf8.decode(entry('mods.d/lxx.conf'));
  if (!const [
    '[LXX]',
    'ModDrv=zText',
    'BlockType=BOOK',
    'CompressType=ZIP',
    'Versification=LXX',
    'Version=3.2',
  ].every((value) => config.split(RegExp(r'\r?\n')).contains(value))) {
    throw const FormatException(
      'Selecione o ZIP oficial do CrossWire LXX 3.2.',
    );
  }

  const prefix = 'modules/texts/ztext/lxx/ot.bz';
  final verseTable = ByteData.sublistView(entry('${prefix}v'));
  final blockTable = ByteData.sublistView(entry('${prefix}s'));
  final module = entry('${prefix}z');
  const little = Endian.little;
  var bufferedBlock = -1;
  var buffer = <int>[];

  String verseXml(int index) {
    final record = index * 10;
    final block = verseTable.getUint32(record, little);
    final start = verseTable.getUint32(record + 4, little);
    var length = verseTable.getUint16(record + 8, little);
    if (length == 0) return '';
    final next = record + 10;
    if (next + 10 <= verseTable.lengthInBytes &&
        verseTable.getUint32(next, little) == block) {
      final span = verseTable.getUint32(next + 4, little) - start;
      // Long SWORD entries can overflow the 16-bit record size.
      if (span > length && (span - length) % 65536 == 0) length = span;
    }
    if (block != bufferedBlock) {
      final start = blockTable.getUint32(block * 12, little);
      final size = blockTable.getUint32(block * 12 + 4, little);
      buffer = zlibDecodeBytes(
        Uint8List.sublistView(module, start, start + size),
      );
      bufferedBlock = block;
    }
    return utf8.decode(buffer.sublist(start, start + length));
  }

  final books = jsonDecode(canon) as List;
  final rows = <List<Object>>[];
  var index = 3; // Initial headings, before the first chapter.
  for (final book in books.cast<List>()) {
    final name = book[0] as String;
    final lengths = (book[1] as List).cast<int>();
    for (final (chapter, length) in lengths.indexed) {
      index++; // Chapter heading
      for (var number = 1; number <= length; number++, index++) {
        final raw = verseXml(index);
        if (raw.trim().isEmpty) continue;
        final reference = '$name ${chapter + 1}:$number';
        final verse = _parseSwordVerse(raw);
        if (verse.text.isNotEmpty)
          rows.add([reference, verse.text, verse.words]);
      }
    }
    index++; // Next book heading
  }

  if (rows.isEmpty)
    throw const FormatException('O ZIP não contém versículos LXT.');
  return gzipEncodeBytes(
    utf8.encode(jsonEncode({'format': 'scripture-forge-lxt-v1', 'rows': rows})),
  );
}

final _whiteSpace = RegExp(r'\s+');
final _strong = RegExp(r'(?:^|\s)strong:G0*([1-9]\d*)\b');

({String text, List<List<String>> words}) _parseSwordVerse(String raw) {
  final root = XmlDocument.parse('<verse>$raw</verse>').rootElement;
  final variants = root
      .findElements('seg')
      .where((element) => element.getAttribute('type') == 'x-variant')
      .toList();
  final selected =
      variants
          .where((element) => element.getAttribute('subType') == 'x-1')
          .firstOrNull ??
      variants.firstOrNull;
  for (final variant in variants) {
    if (variant != selected) variant.remove();
  }
  for (final node
      in root.descendants
          .whereType<XmlElement>()
          .where((node) => const ['note', 'title'].contains(node.name.local))
          .toList()) {
    node.remove();
  }

  String clean(String text) => text.trim().replaceAll(_whiteSpace, ' ');
  final words = <List<String>>[];
  for (final word in root.findAllElements('w')) {
    final form = clean(word.innerText);
    if (form.isEmpty) continue;
    final number =
        _strong.firstMatch(word.getAttribute('lemma') ?? '')?[1] ?? '';
    final morphology = (word.getAttribute('morph') ?? '').replaceFirst(
      RegExp(r'^packard:'),
      '',
    );
    words.add([form, number, morphology]);
  }
  return (text: clean(root.innerText), words: words);
}
