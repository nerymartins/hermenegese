import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'inflate.dart';
import 'run_isolated.dart';
import 'library.dart';
import 'script_typography.dart';
import 'study_platform.dart' show browserStudy, fetchStudyBytes;

const commentaryEditions = {
  'jfb': 'Jamieson, Fausset e Brown (1871) · português',
  'henry': 'Matthew Henry (1706–1721) · português',
};

Future<List<String>> loadCommentary(
  Verse verse, {
  String? citation,
  String edition = 'jfb',
}) async {
  final dirs = edition == 'henry'
      ? ['assets/reference_mhenry_pt', 'assets/reference_mhenry']
      : ['assets/reference_pt', 'assets/reference'];
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  final available = assets.listAssets();
  String? path;
  for (final dir in dirs) {
    final candidate = '$dir/${verse.book}.json.gz';
    if (available.contains(candidate)) {
      path = candidate;
      break;
    }
  }
  if (path == null) return [];
  final data = await rootBundle.load(path);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final address = (citation ?? verse.reference).split(' ').last;
  return runIsolated(() {
    final decoded =
        jsonDecode(utf8.decode(gunzipBytes(bytes))) as Map<String, dynamic>;
    final index = (decoded['index'] as Map)[address] as int?;
    if (index == null) return <String>[];
    return ((decoded['text'] as List)[index] as String).split('\n\n');
  });
}

class CommentaryPanel extends StatefulWidget {
  const CommentaryPanel({super.key, required this.verse, this.citation});

  final Verse verse;
  final String? citation;

  @override
  State<CommentaryPanel> createState() => _CommentaryPanelState();
}

class _CommentaryPanelState extends State<CommentaryPanel> {
  String edition = 'jfb';
  late Future<List<String>> paragraphs;

  @override
  void initState() {
    super.initState();
    paragraphs = _load();
  }

  Future<List<String>> _load() =>
      loadCommentary(widget.verse, citation: widget.citation, edition: edition);

  String query = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.citation ?? widget.verse.reference),
      DropdownButton<String>(
        value: edition,
        isExpanded: true,
        items: [
          for (final entry in commentaryEditions.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              edition = value;
              paragraphs = _load();
            });
          }
        },
      ),
      const SizedBox(height: 12),
      TextField(
        decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
        onChanged: (value) => setState(() => query = normalize(value)),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<String>>(
        future: paragraphs,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar o comentário.');
          final body = snapshot.data;
          if (body == null)
            return const Center(child: CircularProgressIndicator());
          final shown = query.isEmpty
              ? body
              : body
                    .where((paragraph) => normalize(paragraph).contains(query))
                    .toList();
          if (shown.isEmpty) return const Text('Nenhum parágrafo disponível.');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final paragraph in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SelectableText(
                    paragraph,
                    style: const TextStyle(height: 1.5),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

void showUserManual(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _ManualReader(),
);

typedef _ManualSection = ({int level, String title, List<String> paragraphs});

List<_ManualSection> _manualSections(String text) {
  final body = text
      .split(RegExp(r'^## Executar e compilar\s*$', multiLine: true))
      .first;
  final sections = <_ManualSection>[];
  var section = (level: 1, title: 'Introdução', paragraphs: <String>[]);
  sections.add(section);
  var buffer = <String>[];
  var code = false;
  void flush() {
    if (buffer.isEmpty) return;
    if (buffer.first.startsWith('|')) {
      section.paragraphs.addAll(
        buffer
            .skip(2)
            .map(
              (row) => _manualPlainText(
                row
                    .trim()
                    .replaceFirst(RegExp(r'^\|'), '')
                    .replaceFirst(RegExp(r'\|$'), '')
                    .replaceFirst(RegExp(r'\s+\|\s+'), ' · ')
                    .trim(),
              ),
            ),
      );
    } else {
      section.paragraphs.add(_manualPlainText(buffer.join('\n')));
    }
    buffer = [];
  }

  for (final line in body.split('\n')) {
    if (line.startsWith('\x60\x60\x60')) code = !code;
    final heading = code ? null : RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(line);
    if (heading != null) {
      flush();
      if (heading[1]!.length == 1) continue;
      section = (
        level: heading[1]!.length,
        title: _manualPlainText(heading[2]!),
        paragraphs: [],
      );
      sections.add(section);
    } else if (line.trim().isEmpty && !code) {
      flush();
    } else {
      buffer.add(line);
    }
  }
  flush();
  return sections;
}

class _ManualReader extends StatefulWidget {
  const _ManualReader();

  @override
  State<_ManualReader> createState() => _ManualReaderState();
}

class _ManualReaderState extends State<_ManualReader> {
  late final loading = rootBundle.loadString('README.md').then(_manualSections);
  final anchors = <int, GlobalKey>{};
  final filter = TextEditingController();
  String query = '';
  bool showIndex = true;

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  void goTo(int section) {
    filter.clear();
    setState(() {
      query = '';
      showIndex = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (anchors[section]?.currentContext case final target?) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 230),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Manual de uso'),
    content: SizedBox(
      width: 850,
      height: 560,
      child: FutureBuilder<List<_ManualSection>>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar o manual.');
          final sections = snapshot.data;
          if (sections == null)
            return const Center(child: CircularProgressIndicator());
          final reader = SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (number, section) in sections.indexed)
                  if (query.isEmpty ||
                      normalize(section.title).contains(query) ||
                      section.paragraphs.any(
                        (text) => normalize(text).contains(query),
                      ))
                    Padding(
                      key: anchors.putIfAbsent(number, GlobalKey.new),
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            section.title,
                            style: section.level <= 2
                                ? Theme.of(context).textTheme.titleLarge
                                : Theme.of(context).textTheme.titleMedium,
                          ),
                          for (final text in section.paragraphs)
                            if (query.isEmpty ||
                                normalize(section.title).contains(query) ||
                                normalize(text).contains(query))
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SelectableText(
                                  text,
                                  style: const TextStyle(height: 1.45),
                                ),
                              ),
                        ],
                      ),
                    ),
              ],
            ),
          );
          return Column(
            children: [
              TextField(
                controller: filter,
                decoration: const InputDecoration(
                  labelText: 'Buscar no manual',
                ),
                onChanged: (value) => setState(() => query = normalize(value)),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 610;
                    final index = ListView(
                      children: [
                        for (final (number, section) in sections.indexed)
                          Semantics(
                            button: true,
                            onTap: () => goTo(number),
                            child: GestureDetector(
                              onDoubleTap: () => goTo(number),
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.only(
                                  left: section.level > 2 ? 24 : 8,
                                  right: 6,
                                ),
                                title: Text(
                                  section.title,
                                  style: TextStyle(
                                    fontWeight: section.level <= 2
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                                onTap: wide ? null : () => goTo(number),
                              ),
                            ),
                          ),
                      ],
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 235,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Índice'),
                                Expanded(child: index),
                              ],
                            ),
                          ),
                          const VerticalDivider(width: 20),
                          Expanded(child: reader),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextButton(
                          onPressed: () =>
                              setState(() => showIndex = !showIndex),
                          child: Text(
                            showIndex ? 'Ocultar índice' : 'Mostrar índice',
                          ),
                        ),
                        if (showIndex) Expanded(child: index),
                        Expanded(flex: 2, child: reader),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}

String _manualPlainText(String value) => value
    .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (match) => match[1]!)
    .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
    .replaceAll('**', '')
    .replaceAll(RegExp(r'^`{3}\w*$', multiLine: true), '')
    .replaceAll('`', '');

class GrammarPanel extends StatefulWidget {
  const GrammarPanel({super.key});

  @override
  State<GrammarPanel> createState() => _GrammarPanelState();
}

class _GrammarPanelState extends State<GrammarPanel> {
  late final paragraphs = rootBundle
      .loadString('assets/reference/greek-grammar.txt')
      .then((text) => text.split('\n\n'));
  String query = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Greek in a Nutshell',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const Text('James Strong (1876) · gramática grega em inglês'),
      const SizedBox(height: 12),
      TextField(
        decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
        onChanged: (value) => setState(() => query = normalize(value)),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<String>>(
        future: paragraphs,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Text('Falha ao carregar a gramática.');
          final body = snapshot.data;
          if (body == null)
            return const Center(child: CircularProgressIndicator());
          final entries = body
              .where(
                (paragraph) =>
                    query.isEmpty || normalize(paragraph).contains(query),
              )
              .toList();
          if (entries.isEmpty)
            return const Text('Nenhum parágrafo encontrado.');
          return originalScriptSelectable(
            entries.join('\n\n'),
            style: const TextStyle(height: 1.5),
          );
        },
      ),
    ],
  );
}

class ReferenceReader extends StatefulWidget {
  const ReferenceReader({
    super.key,
    required this.title,
    required this.source,
    required this.paragraphs,
  });

  final String title, source;
  final Future<List<String>> paragraphs;

  @override
  State<ReferenceReader> createState() => _ReferenceReaderState();
}

class _ReferenceReaderState extends State<ReferenceReader> {
  String query = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 680,
      height: 515,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.source),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(labelText: 'Filtrar parágrafos'),
            onChanged: (value) => setState(() => query = normalize(value)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<String>>(
              future: widget.paragraphs,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Text('Falha ao carregar a obra.');
                final body = snapshot.data;
                if (body == null)
                  return const Center(child: CircularProgressIndicator());
                final shown = query.isEmpty
                    ? body
                    : body
                          .where(
                            (paragraph) => normalize(paragraph).contains(query),
                          )
                          .toList();
                if (shown.isEmpty)
                  return const Text('Nenhum parágrafo disponível.');
                return ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: originalScriptSelectable(
                      shown[index],
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}

// Corpus Qumran (ETCBC/DSS), servido só na edição web por
// api.php?action=qumran; fora dela a busca falha e o erro é exibido.
typedef QumranRecord = ({
  String sigla,
  String fragmentoLinha,
  String referenciaBiblica,
  String textoPreservado,
  String statusLeitura,
  String reconstrucao,
  String incerteza,
  String license,
  String morph,
  String lex,
  String sp,
  String ps,
  String gn,
  String nu,
  String vt,
  String vs,
});

Future<List<QumranRecord>> loadQumranRecords() async {
  final bytes = browserStudy
      ? await fetchStudyBytes('../api.php?action=qumran')
      : (await rootBundle.load('assets/corpora/qumran_etcbc_dss.json.gz'))
            .buffer
            .asUint8List();
  // api.php serve o arquivo .gz com Content-Encoding: gzip; o fetch do
  // navegador descomprime a transferência e entrega o JSON puro.
  // Aceitar os dois formatos (gzip ou texto) conforme a assinatura.
  final text = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b
      ? utf8.decode(gunzipBytes(bytes))
      : utf8.decode(bytes);
  final decoded = jsonDecode(text) as Map<String, dynamic>;
  return [
    for (final item in decoded['manuscripts'] as List)
      (
        sigla: (item['sigla'] ?? '').toString(),
        fragmentoLinha: (item['fragmentoLinha'] ?? '').toString(),
        referenciaBiblica: (item['referenciaBiblica'] ?? '').toString(),
        textoPreservado: (item['textoPreservado'] ?? '').toString(),
        statusLeitura: (item['statusLeitura'] ?? '').toString(),
        reconstrucao: (item['reconstrucao'] ?? '').toString(),
        incerteza: (item['incerteza'] ?? '').toString(),
        license: (item['license'] ?? '').toString(),
        morph: (item['morph'] ?? '').toString(),
        lex: (item['lex'] ?? '').toString(),
        sp: (item['sp_etcbc'] ?? '').toString(),
        ps: (item['ps_etcbc'] ?? '').toString(),
        gn: (item['gn_etcbc'] ?? '').toString(),
        nu: (item['nu_etcbc'] ?? '').toString(),
        vt: (item['vt_etcbc'] ?? '').toString(),
        vs: (item['vs_etcbc'] ?? '').toString(),
      ),
  ];
}

/// Remove sinais hebraicos conforme as opções de exibição do
/// BibleWorks ("Show Vowel Points" / "Show Cantillation Marks"):
/// vogais = niqqud (05B0–05BC, 05C1–05C2, 05C4–05C5, 05C7);
/// cantilação = acentos (0591–05AF, 05BD, 05BF, 05C0, 05C3, 05C6).
/// Retorna também o mapa de deslocamentos (UTF-16) do texto original
/// para o texto sem sinais, para remapear realces de busca.
({String text, List<int> offsets}) stripHebrewMarksMapped(
  String text, {
  bool vowels = true,
  bool cantillation = true,
}) {
  bool keep(int cu) {
    final isVowel =
        (cu >= 0x05b0 && cu <= 0x05bc) ||
        cu == 0x05c1 ||
        cu == 0x05c2 ||
        cu == 0x05c4 ||
        cu == 0x05c5 ||
        cu == 0x05c7;
    final isCantillation =
        (cu >= 0x0591 && cu <= 0x05af) ||
        cu == 0x05bd ||
        cu == 0x05bf ||
        cu == 0x05c0 ||
        cu == 0x05c3 ||
        cu == 0x05c6;
    return (vowels || !isVowel) && (cantillation || !isCantillation);
  }

  final buffer = StringBuffer();
  final offsets = <int>[0];
  for (var i = 0; i < text.length; i++) {
    final cu = text.codeUnitAt(i);
    if (keep(cu)) buffer.writeCharCode(cu);
    offsets.add(buffer.length);
  }
  return (text: buffer.toString(), offsets: offsets);
}

String stripHebrewMarks(
  String text, {
  bool vowels = true,
  bool cantillation = true,
}) => stripHebrewMarksMapped(
  text,
  vowels: vowels,
  cantillation: cantillation,
).text;

const qumranEdition = 'Textos de Qumran · ETCBC/DSS';
const qumranTransliteratedEdition =
    'Textos de Qumran · Transliteração acadêmica (QSMT)';

/// Edição Qumran pesquisável: linhas com referência bíblica
/// (ex.: "Gen 1:28") agrupadas por versículo canônico em português e
/// as demais linhas como ocorrências do próprio manuscrito
/// ("1QS 1:1"), para que a pesquisa encontre também os textos não
/// bíblicos. A ordem dos livros bíblicos é sempre a canônica.
Future<Map<String, Verse>> loadQumranEdition() async =>
    buildQumranEdition(await loadQumranRecords());

final _qumranReferencePattern = RegExp(r'^(.*) (\d+):(\d+)$');

({String book, int chapter, int verse})? _canonicalRefParts(String reference) {
  final match = _qumranReferencePattern.firstMatch(reference);
  if (match == null) return null;
  final chapter = int.tryParse(match.group(2)!);
  final verse = int.tryParse(match.group(3)!);
  if (chapter == null || verse == null) return null;
  return (book: match.group(1)!, chapter: chapter, verse: verse);
}

String _hebrewConsonantsOnly(String text) {
  // Formas finais normalizadas para mediais (ם→מ, ן→נ, ך→כ…):
  // o lexema סְרַךְ casa com o token סרכנא (כ medial + sufixo).
  const finals = {'ך': 'כ', 'ם': 'מ', 'ן': 'נ', 'ף': 'פ', 'ץ': 'צ'};
  return [
    for (final rune in text.runes)
      if (rune >= 0x05d0 && rune <= 0x05ea)
        finals[String.fromCharCode(rune)] ?? String.fromCharCode(rune),
  ].join();
}

/// O lexema do DSS corresponde ao token? (igual, com prefixo/sufixo,
/// ou tema com final fraca substituída por sufixo flexional —
/// עָשָׂה→עֲשׂוֹת, מַעֲשֶׂה→מַעֲשַׂי.) Sem isto a busca por lema
/// (duplo clique '.lema' do BibleWorks) não encontra nada em Qumran.
bool _qumranLexemeFitsToken(String token, String lexeme) {
  final tokenCons = _hebrewConsonantsOnly(token);
  final lexCons = _hebrewConsonantsOnly(lexeme);
  if (tokenCons.isEmpty || lexCons.isEmpty) return false;
  if (tokenCons == lexCons) return true;
  if (lexCons.length < 2) return false;
  if (tokenCons.startsWith(lexCons) || tokenCons.endsWith(lexCons)) {
    return true;
  }
  if (tokenCons.length >= 2 && lexCons.startsWith(tokenCons)) return true;
  // Mater lectionis (grafia plena/defectiva): as consoantes do lexema
  // aparecem em ordem no token (דרשׁ → דרוש), ou vice-versa.
  bool subsequence(String needle, String haystack) {
    var i = 0;
    for (final c in haystack.split('')) {
      if (i < needle.length && needle[i] == c) i++;
    }
    return i == needle.length;
  }

  if ((tokenCons.length - lexCons.length).abs() <= 2 &&
      (subsequence(lexCons, tokenCons) || subsequence(tokenCons, lexCons))) {
    return true;
  }
  const weakFinals = {'ה', 'א', 'י', 'ו'};
  if (lexCons.length >= 3 && weakFinals.contains(lexCons[lexCons.length - 1])) {
    final stem = lexCons.substring(0, lexCons.length - 1);
    if (stem.length >= 2 && tokenCons.startsWith(stem)) {
      const endings = {
        'ות',
        'ת',
        'ה',
        'י',
        'יו',
        'יך',
        'יה',
        'יהם',
        'יהן',
        'ו',
        'ם',
        'ן',
        'ינו',
        'יכה',
        'כם',
        'כן',
        'הם',
        'הן',
        'נו',
        'ני',
        'את',
        'תי',
        'הו',
      };
      if (endings.contains(tokenCons.substring(stem.length))) return true;
    }
  }
  return false;
}

/// Palavras anotadas de um registro do DSS para a busca por lema na
/// edição de Qumran (Lemma=Fits? lexema do DSS : token).
List<Word> _qumranRecordWords(QumranRecord record) {
  // Token/lexema alinham pelas sequências não vazias: o texto
  // preservado tem espaços duplos nas lacunas, o lexema não.
  final tokens = record.textoPreservado
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  final lexemes = record.lex
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  return [
    for (var i = 0; i < tokens.length; i++)
      if (tokens[i].isNotEmpty)
        Word(
          tokens[i],
          (i < lexemes.length && _qumranLexemeFitsToken(tokens[i], lexemes[i]))
              ? lexemes[i]
              : tokens[i],
          '',
          '',
        ),
  ];
}

/// Transliteração acadêmica (SBL) de uma palavra hebraica vocalizada
/// (a do lexema no DSS): consoantes com diacríticos e vogais dos
/// pontos. Begadkefat segue a lenição tibérica: פּ p / פ f,
/// בּ b / ב v, כּ k / כ ḵ conforme o dagesh presente na vocalização.
const _sblVowels = {
  '\u05b0': 'ə',
  '\u05b1': 'ă',
  '\u05b2': 'ŏ',
  '\u05b3': 'ĕ',
  '\u05b4': 'i',
  '\u05b5': 'ē',
  '\u05b6': 'e',
  '\u05b7': 'a',
  '\u05b8': 'ā',
  '\u05b9': 'ō',
  '\u05bb': 'ō',
};

String _sblConsonant(String letter, {bool dagesh = true, bool sin = false}) =>
    switch (letter) {
      'א' => 'ʾ',
      'ב' => dagesh ? 'b' : 'v',
      'ג' => 'g',
      'ד' => 'd',
      'ה' => 'h',
      'ו' => 'w',
      'ז' => 'z',
      'ח' => 'ḥ',
      'ט' => 'ṭ',
      'י' => 'y',
      'כ' => dagesh ? 'k' : 'ḵ',
      'ל' => 'l',
      'מ' => 'm',
      'נ' => 'n',
      'ס' => 's',
      'ע' => 'ʿ',
      'פ' => dagesh ? 'p' : 'f',
      'צ' => 'ṣ',
      'ק' => 'q',
      'ר' => 'r',
      'ש' => sin ? 'ś' : 'š',
      'ת' => 't',
      _ => letter,
    };

/// Segmentos (consoante, vogais seguintes, dagesh, sin) de uma forma
/// vocalizada, ignorando cantilina e pontos não vocálicos.
List<
  ({String letter, String vowels, bool dagesh, bool sin, int raw, String marks})
>
_parseVocalizedHebrew(String text) {
  const finals = {'ך': 'כ', 'ם': 'מ', 'ן': 'נ', 'ף': 'פ', 'ץ': 'צ'};
  final runes = text.runes.toList();
  final letters = <String>[];
  final vowels = <String>[];
  final dagesh = <bool>[];
  final sin = <bool>[];
  final raws = <int>[];
  final marks = <String>[];
  var rawCount = 0;
  for (var i = 0; i < runes.length; i++) {
    final rune = runes[i];
    final ch = String.fromCharCode(rune);
    // Mater final: יִ após hiriq (= î, ex.: בְּרֵאשִׁית bərēʾšît) e
    // ה final após a/ā (= â, ex.: מֶרְכָּבָה markāvâ) são vogais.
    final isLastConsonant = !runes
        .skip(i + 1)
        .any((r) => r >= 0x05d0 && r <= 0x05ea);
    if (letters.isNotEmpty &&
        ((ch == 'י' && vowels.last == 'i') ||
            (ch == 'ה' &&
                isLastConsonant &&
                (vowels.last == 'a' || vowels.last == 'ā')))) {
      vowels[vowels.length - 1] = ch == 'י' ? 'î' : 'â';
      marks[marks.length - 1] += ch;
      rawCount++;
      continue;
    }
    // וֹ/וּ e יִ após consoante são vogais (ō/û/î), não consoantes.
    if (letters.isNotEmpty &&
        ((ch == 'ו' &&
                i + 1 < runes.length &&
                (runes[i + 1] == 0x05b9 || runes[i + 1] == 0x05bb)) ||
            (ch == 'ו' && i + 1 < runes.length && runes[i + 1] == 0x05bc) ||
            (ch == 'י' && i + 1 < runes.length && runes[i + 1] == 0x05b4))) {
      vowels[vowels.length - 1] += ch == 'י'
          ? 'î'
          : runes[i + 1] == 0x05bc
          ? 'û'
          : 'ō';
      marks[marks.length - 1] += ch + String.fromCharCode(runes[i + 1]);
      rawCount++;
      i++; // pula o ponto vocálico já incorporado (ֹ/ּ/ִ)
      continue;
    }
    if (rune >= 0x05d0 && rune <= 0x05ea) {
      letters.add(finals[ch] ?? ch);
      vowels.add('');
      dagesh.add(i + 1 < runes.length && runes[i + 1] == 0x05bc);
      sin.add(false);
      raws.add(rawCount++);
      marks.add('');
    } else if (rune == 0x05bc) {
      // dagesh já registrado pela consoante anterior; guarda a marca
      if (marks.isNotEmpty) marks[marks.length - 1] += ch;
    } else if (rune == 0x05e8 && letters.isNotEmpty) {
      sin[letters.length - 1] = true; // ponto sin (שׂ)
      marks[marks.length - 1] += ch;
    } else if (_sblVowels[ch] case final vowel? when letters.isNotEmpty) {
      vowels[vowels.length - 1] += vowel;
      marks[marks.length - 1] += ch;
    } else if (rune >= 0x0591 && rune <= 0x05c7 && marks.isNotEmpty) {
      marks[marks.length - 1] += ch;
    }
  }
  // Como no BHT (hebrew-transliteration/havarotjs): o shewa é
  // transliterado ə quando pronunciado e omitido quando silencioso —
  // no fim da palavra (exceto monossílabo: בְּ → bə, não *b) e diante
  // de consoante sem vogal ou geminada após vogal curta.
  bool shewaVocal(int i) {
    if (vowels[i] != 'ə') return true;
    if (letters.length == 1) return true;
    if (i == letters.length - 1) return false;
    if (vowels[i + 1].isEmpty) return false;
    if (dagesh[i + 1] &&
        i > 0 &&
        const {'a', 'e', 'i'}.contains(vowels[i - 1])) {
      return false;
    }
    return true;
  }

  return [
    for (var i = 0; i < letters.length; i++)
      (
        letter: letters[i],
        vowels: shewaVocal(i) ? vowels[i] : '',
        dagesh: dagesh[i],
        sin: sin[i],
        raw: raws[i],
        marks: marks[i],
      ),
  ];
}

/// Forma vocalizada (hebraica) de um token de Qumran a partir do
/// lexema etiquetado no DSS: as marcas do lexema são aplicadas às
/// consoantes do token casadas por subsequência (prefixos, sufixos
/// e *matres lectionis* do token ficam sem marca). É a vocalização
/// editorial da QSM — o manuscrito em si é consonantal.
String vocalizeQumranToken(String token, String? lexeme) {
  if (lexeme == null || lexeme.isEmpty) return token;
  if (token.contains('\u05be')) {
    return token
        .split('\u05be')
        .map((part) => vocalizeQumranToken(part, lexeme))
        .join('\u05be');
  }
  final tokenChars = [
    for (final rune in token.runes)
      if (rune >= 0x05d0 && rune <= 0x05ea) String.fromCharCode(rune),
  ];
  final tokenCons = _hebrewConsonantsOnly(token).split('');
  final lexCons = _hebrewConsonantsOnly(lexeme).split('');
  // Casa as consoantes do lexema no token, em ordem.
  final positions = <int>[];
  var from = 0;
  for (final cons in lexCons) {
    var found = -1;
    for (var i = from; i < tokenCons.length; i++) {
      if (tokenCons[i] == cons) {
        found = i;
        break;
      }
    }
    if (found < 0) return token;
    positions.add(found);
    from = found + 1;
  }
  final segments = _parseVocalizedHebrew(lexeme);
  final segmentByRaw = {for (final seg in segments) seg.raw: seg};
  final buffer = StringBuffer();
  var rawIndexAt = {for (var i = 0; i < positions.length; i++) positions[i]: i};
  for (var t = 0; t < tokenChars.length; t++) {
    final raw = rawIndexAt[t];
    if (raw == null) {
      buffer.write(tokenChars[t]);
    } else if (segmentByRaw[raw] case final seg?) {
      buffer.write(tokenChars[t]);
      buffer.write(seg.marks);
    }
    // Consoante vocalizada já incorporada nas marcas do segmento
    // anterior (וֹ/וּ/יִ): nada a escrever.
  }
  return buffer.toString();
}

String _transliterateQumranToken(String token, String? lexeme) {
  if (token.contains('\u05be')) {
    return token
        .split('\u05be')
        .map((part) => _transliterateQumranToken(part, lexeme))
        .join('-');
  }
  final tokenCons = _hebrewConsonantsOnly(token).split('');
  if (lexeme == null || lexeme.isEmpty) {
    return [for (final c in tokenCons) _sblConsonant(c)].join();
  }
  final segments = _parseVocalizedHebrew(lexeme);
  // Alinha pelas consoantes cruas do lexema (incl. ו/י vocálicos,
  // que viram vogal no segmento anterior): טוֹב casa com טוֹב.
  final lexCons = _hebrewConsonantsOnly(lexeme).split('');
  var common = 0;
  while (common < tokenCons.length &&
      common < lexCons.length &&
      tokenCons[common] == lexCons[common]) {
    common++;
  }
  final buffer = StringBuffer();
  for (var i = 0; i < segments.length; i++) {
    final seg = segments[i];
    if (seg.raw >= common) break;
    final consonant = _sblConsonant(
      seg.letter,
      dagesh: seg.dagesh,
      sin: seg.sin,
    );
    buffer.write(consonant);
    // Dagesh forte (após vogal) dobra a consoante: הַיַּחַד → hayyaḥad.
    if (seg.dagesh && i > 0 && segments[i - 1].vowels.isNotEmpty) {
      buffer.write(consonant);
    }
    buffer.write(seg.vowels);
  }
  for (var i = common; i < tokenCons.length; i++) {
    buffer.write(_sblConsonant(tokenCons[i]));
  }
  return buffer.toString();
}

/// Transliteração acadêmica (SBL) de um token de Qumran usando a
/// vocalização do lexema do DSS quando ele casa com o token.
String transliterateQumranToken(String token, String? lexeme) =>
    _transliterateQumranToken(token, lexeme);

/// Transliteração acadêmica (SBL, padrão BHT deste projeto) de uma
/// forma hebraica vocalizada — usada também para o lema no painel,
/// em vez da transliteração do Strong (shewa em sobrescrito ᵉ).
String transliterateHebrewAcademic(String vocalized) =>
    _transliterateQumranToken(vocalized, vocalized);

/// Texto de um registro do DSS, hebraico ou transliterado (QSMT).
String qumranRecordText(QumranRecord record, bool transliterate) =>
    _qumranRecordText(record, transliterate);

String _qumranRecordText(QumranRecord record, bool transliterate) {
  final tokens = record.textoPreservado
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  final lexemes = record.lex
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  return [
    for (var i = 0; i < tokens.length; i++)
      if (tokens[i].isNotEmpty)
        transliterate
            ? _transliterateQumranToken(
                tokens[i],
                i < lexemes.length &&
                        _qumranLexemeFitsToken(tokens[i], lexemes[i])
                    ? lexemes[i]
                    : null,
              )
            : vocalizeQumranToken(
                tokens[i],
                i < lexemes.length &&
                        _qumranLexemeFitsToken(tokens[i], lexemes[i])
                    ? lexemes[i]
                    : null,
              ),
  ].join(' ');
}

Map<String, Verse> buildQumranEdition(
  List<QumranRecord> records, {
  Map<String, ({String sigla, String fragment, int line})>? targets,
  bool transliterate = false,
}) {
  // versículo -> manuscrito -> linhas, na ordem do corpus: cada
  // manuscrito vira um parágrafo corrido, como um texto no BibleWorks.
  final grouped = <String, Map<String, List<QumranRecord>>>{};
  final canonicalRefs = <String, String>{};
  final extras = <String, Verse>{};
  final lineCounters = <String, int>{};
  final pattern = RegExp(r'^(\S+)\s+(\d+):(\d+)$');
  for (final record in records) {
    final fragment = record.fragmentoLinha.split(':').first;
    final counterKey = '${record.sigla}|$fragment';
    final line = lineCounters[counterKey] = (lineCounters[counterKey] ?? 0) + 1;
    final target = (sigla: record.sigla, fragment: fragment, line: line);
    final match = pattern.firstMatch(record.referenciaBiblica.trim());
    final book = match == null ? null : biblicalBook(match.group(1)!);
    if (match != null && book != null) {
      final canonical = '$book ${match.group(2)}:${match.group(3)}';
      final key = normalize(canonical);
      (grouped[key] ??= {})[record.sigla] ??= [];
      grouped[key]![record.sigla]!.add(record);
      canonicalRefs[key] = canonical;
      targets?.putIfAbsent(key, () => target);
    } else {
      final label = fragment == '?'
          ? 'frag. ?'
          : fragment.startsWith('f')
          ? 'frag. ${fragment.substring(1)}'
          : fragment;
      final reference = '${record.sigla} $label:$line';
      final key = normalize(reference);
      if (!extras.containsKey(key)) {
        extras[key] = Verse(
          reference,
          _qumranRecordText(record, transliterate),
          _qumranRecordWords(record),
        );
        targets?[key] = target;
      }
    }
  }
  final bookIndex = {
    for (final (index, name) in canonicalBibleBooks.indexed)
      normalize(name): index,
  };
  final canonicalKeys = grouped.keys.toList()
    ..sort((a, b) {
      final ra = _canonicalRefParts(canonicalRefs[a]!);
      final rb = _canonicalRefParts(canonicalRefs[b]!);
      if (ra == null || rb == null) return a.compareTo(b);
      final ba = bookIndex[normalize(ra.book)] ?? canonicalBibleBooks.length;
      final bb = bookIndex[normalize(rb.book)] ?? canonicalBibleBooks.length;
      final byBook = ba.compareTo(bb);
      if (byBook != 0) return byBook;
      if (ba == canonicalBibleBooks.length) {
        final byName = normalize(ra.book).compareTo(normalize(rb.book));
        if (byName != 0) return byName;
      }
      final byChapter = ra.chapter.compareTo(rb.chapter);
      if (byChapter != 0) return byChapter;
      return ra.verse.compareTo(rb.verse);
    });
  return {
    for (final key in canonicalKeys)
      key: Verse(
        canonicalRefs[key]!,
        [
          for (final ms in grouped[key]!.entries)
            '${ms.key} ${ms.value.map((r) => _qumranRecordText(r, transliterate)).join(' ')}',
        ].join('\n\n'),
        [
          for (final ms in grouped[key]!.entries)
            for (final record in ms.value) ..._qumranRecordWords(record),
        ],
      ),
    ...extras,
  };
}

void showQumran(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _QumranReader(),
);

class _QumranReader extends StatefulWidget {
  const _QumranReader();

  @override
  State<_QumranReader> createState() => _QumranReaderState();
}

class _QumranReaderState extends State<_QumranReader> {
  late final loading = loadQumranRecords();
  String query = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Textos de Qumran · ETCBC/DSS'),
    content: SizedBox(
      width: 620,
      height: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixText: '• ',
              labelText: 'Filtrar por texto, lema ou morfologia',
            ),
            onChanged: (value) => setState(() => query = normalize(value)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<QumranRecord>>(
              future: loading,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Não foi possível carregar Qumran: ${snapshot.error}',
                  );
                }
                final records = snapshot.data;
                if (records == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final shown = [
                  for (final record in records)
                    if (query.isEmpty ||
                        normalize(
                          '${record.sigla} ${record.fragmentoLinha} '
                          '${record.referenciaBiblica} '
                          '${record.textoPreservado} ${record.lex} '
                          '${record.morph}',
                        ).contains(query))
                      record,
                ].take(500).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${shown.length} linhas exibidas (máximo 500)'),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, index) {
                          final record = shown[index];
                          final fragment = record.fragmentoLinha
                              .split(':')
                              .first;
                          return ListTile(
                            title: Text(
                              '${record.sigla} · ${fragment == '?'
                                  ? 'frag. ?'
                                  : fragment.startsWith('f')
                                  ? 'frag. ${fragment.substring(1)}'
                                  : 'col. $fragment'}',
                            ),
                            subtitle: Text(
                              '${record.textoPreservado}\n'
                              '${record.referenciaBiblica}',
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}
