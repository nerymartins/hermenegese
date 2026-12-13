import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'interactive_verse.dart';
import 'library.dart';
import 'study_platform.dart';
import 'verse_quote.dart';

class OnlineBible {
  const OnlineBible(this.id, this.name, this.code);

  final String id;
  final String name;
  final String code;

  static Future<List<OnlineBible>> catalog() async {
    if (!browserStudy) return const [];
    try {
      final response = await _request({'action': 'versions'});
      return [
        for (final edition in response['versions'] as List)
          OnlineBible(
            edition['id'] as String,
            edition['name'] as String,
            edition['label'] as String,
          ),
      ];
    } catch (_) {
      // An unavailable remote catalog must not block the local library.
      return const [];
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
    this.onCopied,
  });

  final OnlineBible edition;
  final String passage;
  final TextStyle style;
  final String reference;
  final ValueChanged<String> onSearch;
  final VoidCallback? onCopied;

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
            Text(copyright, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (widget.onCopied != null && text.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () async {
                  await quotation.copy();
                  if (mounted) widget.onCopied!();
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copiar tudo'),
              ),
            ),
        ],
      );
    },
  );
}
