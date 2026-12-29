import 'dart:convert';

import 'package:flutter/services.dart';

import 'inflate.dart';
import 'local_resource.dart';
import 'resource_formats.dart';

const builtInExports = {
  TextKind.commentary: ['Jamieson, Fausset e Brown (1871)'],
  TextKind.lexicon: ['Strong grego', 'Strong hebraico'],
  TextKind.book: ['Gramática grega de James Strong'],
};

Future<LocalResource> loadBuiltInExport(TextKind kind, String title) async {
  Future<Map<String, dynamic>> read(String path) async {
    // The CDN intermittently answers asset bursts with HTTP 429; retry
    // with backoff before giving up (mirrors fetchBundledAsset).
    const waits = [1, 3, 6, 12];
    Object? lastError;
    for (var attempt = 0; attempt <= waits.length; attempt++) {
      try {
        final data = await rootBundle.load(path);
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        return jsonDecode(utf8.decode(gunzipBytes(bytes)))
            as Map<String, dynamic>;
      } catch (error) {
        lastError = error;
        if (attempt == waits.length) rethrow;
        await Future<void>.delayed(Duration(seconds: waits[attempt]));
      }
    }
    throw lastError!;
  }

  final document = <String, dynamic>{
    'tipo': kind.resourceKind!.code,
    'titulo': title,
  };
  switch (kind) {
    case TextKind.lexicon:
      final hebrew = title == 'Strong hebraico';
      final prefix = hebrew ? 'H' : 'G';
      final data = await read(
        hebrew
            ? 'assets/corpora/hebrew_strongs.json.gz'
            : 'assets/corpora/strongs.json.gz',
      );
      document['entradas'] = {
        for (final entry in data.entries)
          '$prefix${entry.key}': (entry.value as List)
              .whereType<String>()
              .where((part) => part.trim().isNotEmpty)
              .join('\n'),
      };
      document['fonte'] = 'James Strong · domínio público';
    case TextKind.commentary:
      final entries = <String, String>{};
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets();
      final books = <String>{};
      for (final path in assets) {
        if (path.startsWith('assets/reference_pt/') &&
            path.endsWith('.json.gz')) {
          books.add(
            path.substring(
              'assets/reference_pt/'.length,
              path.length - '.json.gz'.length,
            ),
          );
        }
      }
      for (final path in assets) {
        String? book;
        if (path.startsWith('assets/reference_pt/') &&
            path.endsWith('.json.gz')) {
          book = path.substring(
            'assets/reference_pt/'.length,
            path.length - '.json.gz'.length,
          );
        } else if (path.startsWith('assets/reference/') &&
            path.endsWith('.json.gz')) {
          book = path.substring(
            'assets/reference/'.length,
            path.length - '.json.gz'.length,
          );
          if (books.contains(book)) continue;
        }
        if (book == null) continue;
        final data = await read(path);
        if (data['index'] is! Map) continue;
        final texts = data['text'] as List;
        for (final entry in (data['index'] as Map).entries) {
          entries['$book ${entry.key}'] = texts[entry.value as int] as String;
        }
      }
      document['entradas'] = entries;
      document['fonte'] = 'Tradução para português · Módulo JFB 3.0 CrossWire · domínio público';
    case TextKind.book:
      document['texto'] = await rootBundle.loadString(
        'assets/reference/greek-grammar.txt',
      );
      document['fonte'] =
          'Greek in a Nutshell · James Strong · domínio público';
    case TextKind.bible:
      throw const FormatException('Escolha uma edição da biblioteca.');
  }
  return LocalResource.fromJson(document);
}
