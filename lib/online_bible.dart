import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'interactive_verse.dart';
import 'library.dart';
import 'study_platform.dart';
import 'verse_quote.dart';

String _compactCredit(String code, String full) {
  const known = {
    'NAA': 'NAA © 2017 Sociedade Bíblica do Brasil',
    'NASB20': 'NASB20 © 2020 The Lockman Foundation',
  };
  final short = known[code];
  if (short != null) return short;
  return full.length > 90 ? '${full.substring(0, 90).trimRight()}…' : full;
}

class OnlineBible {
  const OnlineBible(this.id, this.name, this.code);

  // NAA (versão padrão do site) e NASB20 estão sempre disponíveis; a
  // ARC não é garantida — só aparece quando o catálogo ao vivo a
  // retorna. A restrição da NAA é ao uso para treinar IA, não à
  // exibição no site.
  static const fallbackCatalog = [
    OnlineBible('1368c5774fbd64c0-01', 'Nova Almeida Atualizada', 'NAA'),
    OnlineBible(
      'a761ca71e0b3ddcf-01',
      'New American Standard Bible 2020',
      'NASB20',
    ),
  ];

  final String id;
  final String name;
  final String code;

  static Future<List<OnlineBible>> catalog() async {
    if (!browserStudy) return const [];
    try {
      final response = await _request({'action': 'versions'});
      final live = [
        for (final edition in response['versions'] as List)
          OnlineBible(
            edition['id'] as String,
            edition['name'] as String,
            edition['label'] as String,
          ),
      ];
      // NAA e NASB20 nunca somem: entra a edição ao vivo quando o
      // catálogo a retorna e o fallback quando não retorna. A ARC só
      // entra como extra ao vivo, sem garantia de fallback.
      return [
        for (final fallback in fallbackCatalog)
          live.where((bible) => bible.code == fallback.code).firstOrNull ??
              fallback,
        for (final bible in live)
          if (!fallbackCatalog.any((f) => f.code == bible.code)) bible,
      ];
    } catch (_) {
      // An unavailable remote catalog must not block the local library.
      return fallbackCatalog;
    }
  }

  Future<Map<String, dynamic>> read(String passage) =>
      _request({'action': 'reading', 'version': id, 'ref': passage});

  Future<Map<String, dynamic>> search(String query, int offset) async {
    final result = await _request({
      'action': 'search',
      'version': id,
      'q': query,
      'offset': '$offset',
    });
    track(result);
    return result;
  }

  static void track(Map<String, dynamic> result) {
    trackOnlineBible(
      result['fumsToken'] as String? ?? '',
      result['fumsId'] as String? ?? '',
    );
  }

  static String? passageId(Verse verse, {bool chapter = false}) {
    final address = verse.address;
    if (address == null) return null;
    final book = usfmBookCode(address[1]!);
    return book == null
        ? null
        : '$book.${address[2]}${chapter ? '' : '.${address[3]}'}';
  }

  static String resultReference(Map item) {
    final id = (item['id'] as String? ?? '').split('-').first.split('.');
    if (id.length == 3) {
      final book = canonicalBibleBooks
          .where((name) => usfmBookCode(name) == id.first)
          .firstOrNull;
      final number = RegExp(r'^\d+').stringMatch(id[2]);
      if (book != null && number != null) return '$book ${id[1]}:$number';
    }
    return canonicalCitation(item['reference'] as String? ?? '');
  }

  static Future<Map<String, dynamic>> _request(
    Map<String, String> parameters,
  ) async {
    final response = await requestOnlineBible(
      Uri(queryParameters: parameters).query,
    );
    final decoded = jsonDecode(response) as Map<String, dynamic>;
    if (decoded['error'] case final String message)
      throw OnlineBibleError(message);
    return decoded;
  }
}

class OnlineBibleError implements Exception {
  const OnlineBibleError(this.message);
  final String message;
}

class OnlineBibleReading extends StatefulWidget {
  const OnlineBibleReading({
    super.key,
    required this.edition,
    required this.passage,
    required this.style,
    required this.reference,
    required this.onSearch,
  });

  final OnlineBible edition;
  final String passage;
  final TextStyle style;
  final String reference;
  final ValueChanged<String> onSearch;

  @override
  State<OnlineBibleReading> createState() => _OnlineBibleReadingState();
}

class _OnlineBibleReadingState extends State<OnlineBibleReading> {
  late Future<Map<String, dynamic>> reading = fetch();

  Future<Map<String, dynamic>> fetch() async {
    final result = await widget.edition.read(widget.passage);
    if (mounted) OnlineBible.track(result);
    return result;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: reading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('Carregando passagem…'),
        );
      }
      if (snapshot.hasError) {
        final error = snapshot.error;
        return Row(
          children: [
            Expanded(
              child: Text(
                error is OnlineBibleError
                    ? error.message
                    : 'A conexão com a API.Bible falhou.',
              ),
            ),
            TextButton(
              onPressed: () => setState(() => reading = fetch()),
              child: const Text('Tentar novamente'),
            ),
          ],
        );
      }
      final result = snapshot.requireData;
      final copyright = result['copyright'] as String? ?? '';
      final text = (result['text'] as String? ?? '').trim();
      final verse = Verse(widget.reference, text);
      final quotation = VerseQuotation(
        [verse],
        widget.edition.code,
        referenceOverride: widget.reference,
        credit: copyright,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InteractiveVerse(
            verse: verse,
            rtl: false,
            style: widget.style,
            editionCode: widget.edition.code,
            quotation: quotation,
            onSearch: widget.onSearch,
            keywordSearchOnly: true,
          ),
          if (copyright.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _compactCredit(widget.edition.code, copyright),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      );
    },
  );
}
