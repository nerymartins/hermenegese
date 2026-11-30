import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'book_names.dart';
import 'library.dart';
import 'local_resource.dart';

enum TextKind {
  bible(
    'Bíblia',
    ['json', 'vpl', 'txt', 'usfm', 'sfm', 'osis', 'xml', 'csv', 'tsv'],
    ['json', 'vpl', 'usfm', 'osis', 'csv', 'tsv'],
  ),
  lexicon(
    'Léxico',
    ['json', 'csv', 'tsv'],
    ['json', 'csv', 'tsv'],
    LocalResourceKind.lexicon,
  ),
  commentary(
    'Comentário',
    ['json', 'csv', 'tsv'],
    ['json', 'csv', 'tsv'],
    LocalResourceKind.commentary,
  ),
  book(
    'Obra de referência',
    ['json', 'txt', 'md'],
    ['json', 'txt', 'md'],
    LocalResourceKind.book,
  );

  const TextKind(this.label, this.inputs, this.outputs, [this.resourceKind]);
  final String label;
  final List<String> inputs, outputs;
  final LocalResourceKind? resourceKind;
}

enum TextCompression {
  none('Sem compactação', ''),
  gzip('GZIP', '.gz'),
  zip('ZIP', '.zip');

  const TextCompression(this.label, this.suffix);
  final String label, suffix;
}

String importResourceFile(
  ({TextKind kind, String name, List<int> bytes}) request,
) {
  final (kind: kind, name: name, bytes: bytes) = request;
  final outer = _extension(name);
  try {
    if (outer == 'gz') return _readText(kind, _stem(name), gzip.decode(bytes));
    if (outer != 'zip') return _readText(kind, name, bytes);
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final files = archive.files
        .where(
          (file) =>
              file.isFile &&
              !file.name
                  .split('/')
                  .any((part) => part.startsWith('.') || part == '__MACOSX') &&
              kind.inputs.contains(_extension(file.name)),
        )
        .toList();
    if (files.length > 1 &&
        kind == TextKind.bible &&
        files.every(
          (file) => ['usfm', 'sfm'].contains(_extension(file.name)),
        )) {
      files.sort((left, right) => left.name.compareTo(right.name));
      return _bibleJson(
        _stem(name),
        files.expand(
          (file) => _usfmVerses(decodeLocalText(file.content as List<int>)),
        ),
        name,
      );
    }
    if (files.length != 1) {
      throw FormatException(
        'O ZIP precisa conter um único arquivo compatível de ${kind.label.toLowerCase()}.',
      );
    }
    final file = files.single;
    return _readText(
      kind,
      file.name.split('/').last,
      file.content as List<int>,
    );
  } on ArchiveException catch (error) {
    throw FormatException('Arquivo ZIP inválido. ${error.message}');
  } on RangeError {
    throw const FormatException('Arquivo compactado incompleto.');
  } on XmlException catch (error) {
    throw FormatException('XML inválido. $error');
  }
}

String _extension(String name) => name.split('.').last.toLowerCase();
String _stem(String name) => name.substring(0, name.lastIndexOf('.'));

String _readText(TextKind kind, String name, List<int> bytes) {
  final extension = _extension(name);
  if (!kind.inputs.contains(extension)) {
    throw FormatException(
      'Formatos de ${kind.label}: ${kind.inputs.join(", ")}.',
    );
  }
  final title = _stem(name);
  final text = decodeLocalText(
    bytes,
    legacyText: const ['vpl', 'txt', 'tsv', 'csv'].contains(extension),
  ).replaceFirst('\uFEFF', '');
  if (extension == 'json') {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic> ||
        (kind == TextKind.bible
            ? !decoded.containsKey('edicao') || decoded.containsKey('tipo')
            : normalize('${decoded['tipo']}') != kind.resourceKind!.code)) {
      throw FormatException('Este JSON não corresponde ao tipo ${kind.label}.');
    }
    return text;
  }
  if (extension == 'tsv' && kind == TextKind.bible && !text.contains('\t')) {
    return editionFromVpl(
      title,
      text,
      source: 'Arquivo local: $name',
      adaptation: 'Referências normalizadas pelo importador. $adaptationCredit',
    );
  }
  if (extension == 'csv' || extension == 'tsv') {
    final rows = _tableRows(text, extension == 'csv' ? ',' : '\t').toList();
    if (rows.isNotEmpty &&
        const [
          'referencia',
          'chave',
          'strong',
          'lema',
        ].contains(normalize(rows.first.$1)))
      rows.removeAt(0);
    if (kind == TextKind.bible) return _bibleJson(title, rows, name);
    final entries = <String, String>{};
    for (final (key, value) in rows) {
      if (entries.containsKey(key))
        throw FormatException('Chave repetida: $key.');
      entries[key] = value;
    }
    return jsonEncode({
      'tipo': kind.resourceKind!.code,
      'titulo': title,
      'entradas': entries,
    });
  }
  if (kind == TextKind.book) {
    return jsonEncode({'tipo': 'obra', 'titulo': title, 'texto': text});
  }
  if (extension == 'osis' || extension == 'xml') {
    final document = XmlDocument.parse(text);
    final osis = document
        .findAllElements('osisText', namespace: '*')
        .firstOrNull;
    if (osis == null)
      throw const FormatException(
        'O XML de Bíblia precisa estar no formato OSIS.',
      );
    final header = osis.childElements
        .where((node) => node.name.local == 'header')
        .firstOrNull;
    final osisTitle = header
        ?.findAllElements('title', namespace: '*')
        .firstOrNull
        ?.innerText;
    return _bibleJson(osisTitle ?? title, _osisVerses(osis), name);
  }
  if (extension == 'usfm' || extension == 'sfm') {
    return _bibleJson(title, _usfmVerses(text), name);
  }
  return editionFromVpl(
    title,
    text,
    source: 'Arquivo local: $name',
    adaptation: 'Referências normalizadas pelo importador. $adaptationCredit',
  );
}

String _bibleJson(
  String title,
  Iterable<(String, String)> entries,
  String source,
) {
  final verses = [
    for (final (reference, text) in entries)
      {
        'referencia': canonicalCitation(reference),
        'texto': requiredText(text, 'texto'),
      },
  ];
  if (verses.isEmpty)
    throw const FormatException('O arquivo não contém versículos.');
  final rtl = RegExp(r'[\u0590-\u08ff]');
  return jsonEncode({
    'edicao': title,
    'fonte': 'Arquivo local: $source',
    'adaptacao': 'Referências normalizadas pelo importador. $adaptationCredit',
    if (verses.take(8).every((verse) => rtl.hasMatch(verse['texto']!)))
      'direcao': 'rtl',
    'versiculos': verses,
  });
}

Iterable<(String, String)> _osisVerses(XmlElement osis) {
  String? reference;
  var content = StringBuffer();
  final verses = <(String, String)>[];
  void closeVerse() {
    if (reference != null) {
      final text = content.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (text.isNotEmpty) verses.add((reference!, text));
    }
    reference = null;
    content = StringBuffer();
  }

  void read(XmlNode node) {
    if (node is XmlText && reference != null) content.write(node.value);
    if (node is! XmlElement) return;
    if (const ['note', 'header', 'title'].contains(node.name.local)) return;
    if (node.name.local == 'verse') {
      closeVerse();
      if (node.getAttribute('eID') != null) return;
      final id = node.getAttribute('osisID') ?? node.getAttribute('sID');
      final parts = id?.split(RegExp(r'[.\s]+'));
      if (parts == null ||
          parts.length < 3 ||
          int.tryParse(parts[1]) == null ||
          int.tryParse(parts[2]) == null) {
        throw const FormatException(
          'Identificador de versículo OSIS inválido.',
        );
      }
      reference =
          '${bookFromOsis(parts[0]) ?? parts[0]} ${parts[1]}:${parts[2]}';
      if (node.getAttribute('sID') == null) {
        node.children.forEach(read);
        closeVerse();
      }
      return;
    }
    if (reference != null && ['p', 'lb', 'l'].contains(node.name.local))
      content.write(' ');
    node.children.forEach(read);
  }

  read(osis);
  closeVerse();
  return verses;
}

Iterable<(String, String)> _tableRows(String text, String separator) sync* {
  final fields = <String>[];
  var field = StringBuffer();
  var quoted = false;
  for (var i = 0; i <= text.length; i++) {
    final char = i < text.length ? text[i] : '\n';
    if (char == '"') {
      if (quoted && i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else if (quoted || field.isEmpty) {
        quoted = !quoted;
      } else {
        field.write(char);
      }
    } else if (!quoted && (char == separator || char == '\n' || char == '\r')) {
      fields.add(field.toString());
      field = StringBuffer();
      if (char == separator) continue;
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      if (fields.length > 1 || fields.first.trim().isNotEmpty) {
        if (fields.length != 2)
          throw const FormatException(
            'Use duas colunas: chave ou referência e texto.',
          );
        yield (fields[0].trim(), fields[1]);
      }
      fields.clear();
    } else {
      field.write(char);
    }
  }
  if (quoted) throw const FormatException('Há aspas abertas na tabela.');
}

String _table(Iterable<(String, String)> rows, String separator) {
  String quote(String value) => '"${value.replaceAll('"', '""')}"';
  return rows
      .map((row) => '${quote(row.$1)}$separator${quote(row.$2)}\r\n')
      .join();
}

String serializeBible(
  String edition,
  Iterable<Verse> verses,
  String format, {
  required bool rtl,
  String? source,
}) => switch (format) {
  'json' => jsonEncode({
    'edicao': edition,
    if (source != null) 'fonte': source,
    if (rtl) 'direcao': 'rtl',
    'versiculos': [for (final verse in verses) verse.toJson()],
  }),
  'osis' => _osis(edition, verses),
  'usfm' => _usfm(edition, verses),
  'csv' || 'tsv' => _table([
    ('referencia', 'texto'),
    ...verses.map((verse) => (verse.reference, verse.text)),
  ], format == 'csv' ? ',' : '\t'),
  _ =>
    verses
        .map(
          (verse) =>
              '${verse.reference} ${verse.text.replaceAll(RegExp(r"[\r\n]+"), " ")}\n',
        )
        .join(),
};

String _osis(String title, Iterable<Verse> verses) {
  final books = <String, Map<String, List<Verse>>>{};
  for (final verse in verses) {
    final code = osisBookCode(verse.book);
    if (code == null)
      throw FormatException('Livro sem código OSIS: ${verse.book}.');
    final chapters = books.putIfAbsent(code, () => {});
    (chapters[verse.address![2]!] ??= []).add(verse);
  }
  final xml = XmlBuilder();
  xml.processing('xml', 'version="1.0" encoding="UTF-8"');
  xml.element(
    'osis',
    attributes: {
      'xmlns': 'http://www.bibletechnologies.net/2003/OSIS/namespace',
    },
    nest: () {
      xml.element(
        'osisText',
        attributes: {
          'osisIDWork': 'ScriptureForge',
          'osisRefWork': 'Bible',
          'xml:lang': 'und',
        },
        nest: () {
          xml.element(
            'header',
            nest: () {
              xml.element(
                'work',
                attributes: {'osisWork': 'ScriptureForge'},
                nest: () => xml.element('title', nest: title),
              );
              xml.element(
                'work',
                attributes: {'osisWork': 'Bible'},
                nest: () => xml.element('refSystem', nest: 'Bible'),
              );
            },
          );
          for (final book in books.entries) {
            xml.element(
              'div',
              attributes: {'type': 'book', 'osisID': book.key},
              nest: () {
                for (final chapter in book.value.entries) {
                  final id = '${book.key}.${chapter.key}';
                  xml.element(
                    'chapter',
                    attributes: {'osisID': id},
                    nest: () {
                      for (final verse in chapter.value) {
                        xml.element(
                          'verse',
                          attributes: {'osisID': '$id.${verse.address![3]}'},
                          nest: verse.text,
                        );
                      }
                    },
                  );
                }
              },
            );
          }
        },
      );
    },
  );
  return xml.buildDocument().toXmlString(pretty: true);
}

String serializeLocalResource(LocalResource resource, String format) =>
    switch (format) {
      'json' => jsonEncode(resource.toJson()),
      'csv' || 'tsv' => _table([
        (
          resource.kind == LocalResourceKind.commentary
              ? 'referencia'
              : 'chave',
          'texto',
        ),
        ...resource.entries.entries.map((entry) => (entry.key, entry.value)),
      ], format == 'csv' ? ',' : '\t'),
      _ => resource.text,
    };

Uint8List encodeResourceFile(
  String name,
  String text,
  TextCompression compression,
) {
  final bytes = utf8.encode(text);
  return switch (compression) {
    TextCompression.none => bytes,
    TextCompression.gzip => Uint8List.fromList(gzip.encode(bytes)),
    TextCompression.zip => Uint8List.fromList(
      ZipEncoder().encode(
        Archive()..addFile(ArchiveFile(name, bytes.length, bytes)),
      )!,
    ),
  };
}

// Text-only USFM. Notes, cross-references, headings and word attributes
// are omitted, while paragraph and poetry continuations are kept.
Iterable<(String, String)> _usfmVerses(String text) sync* {
  final cleaned = text
      .replaceAll(RegExp(r'\\(f|fe|x)\s.*?\\\1\*', dotAll: true), '')
      .replaceAllMapped(
        RegExp(r'\\\+?w\s+([^|\\]+)(?:\|[^\\]*)?\\\+?w\*'),
        (tag) => tag[1]!,
      );
  final markers = RegExp(
    r'\\(id|h|toc[123]|c|v|s\d*|ms\d*|r|d|sp|p|q\d*|m|b)(?=\s|$)',
  ).allMatches(cleaned).toList();
  String? book, chapter, reference;
  var parts = <String>[];
  for (final (i, marker) in markers.indexed) {
    final next = i + 1 == markers.length
        ? cleaned.length
        : markers[i + 1].start;
    final content = cleaned.substring(marker.end, next).trim();
    final type = marker[1]!;
    final continuation =
        const ['p', 'm', 'b'].contains(type) || type.startsWith('q');
    if (!continuation && reference != null) {
      if (parts.isNotEmpty) yield (reference, parts.join(' '));
      reference = null;
      parts = [];
    }
    final header = RegExp(r'^(\S+)\s*').firstMatch(content);
    switch (type) {
      case 'id':
        book = header == null ? null : biblicalBook(header[1]!);
        chapter = null;
        if (book == null)
          throw const FormatException('Código de livro USFM desconhecido.');
      case 'c':
        chapter = header?[1];
        if (chapter == null || int.tryParse(chapter) == null) {
          throw const FormatException('Capítulo USFM inválido.');
        }
      case 'v':
        final verse = header?[1];
        if (book == null ||
            chapter == null ||
            verse == null ||
            !RegExp(r'^\d+(?:-\d+)?$').hasMatch(verse)) {
          throw const FormatException('Versículo USFM inválido.');
        }
        reference = '$book $chapter:${verse.split('-').first}';
        parts.add(_stripUsfm(content.substring(header!.end)));
      default:
        if (continuation && reference != null && content.isNotEmpty)
          parts.add(_stripUsfm(content));
    }
  }
  if (reference != null && parts.isNotEmpty) yield (reference, parts.join(' '));
}

String _stripUsfm(String value) => value
    .replaceAll(RegExp(r'\\\+?[\w-]+(?:\*|\s*)'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String _usfm(String edition, Iterable<Verse> verses) {
  final output = StringBuffer();
  String? book, chapter;
  for (final verse in verses) {
    if (book != verse.book) {
      final code = usfmBookCode(verse.book);
      if (code == null)
        throw FormatException('Livro sem código USFM: ${verse.book}.');
      output.writeln(
        '\\id $code ${edition.replaceAll(RegExp(r"[\r\n\\]"), " ")}',
      );
      output.writeln('\\h ${verse.book}');
      book = verse.book;
      chapter = null;
    }
    if (chapter != verse.address![2]) {
      chapter = verse.address![2];
      output.writeln('\\c $chapter');
      output.writeln(r'\p');
    }
    output.writeln(
      '\\v ${verse.address![3]} ${verse.text.replaceAll(RegExp(r"[\r\n]+"), " ")}',
    );
  }
  return output.toString();
}
