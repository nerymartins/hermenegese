import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart' show ZipDecoder;
import 'package:flutter/services.dart';

import 'inflate.dart';
import 'run_isolated.dart';
import 'study_platform.dart' show fetchStudyBytes;

import 'apparatus.dart';
import 'book_names.dart';
import 'library.dart';
import 'uhal.dart';
import 'ubs_lexicon.dart';
import 'bdb.dart';
import 'hebrew_parsing.dart';

const rp2005Edition = 'Novo Testamento Bizantino';
const wlcEdition = 'Hebraico · Westminster Leningrad Codex';
const bhtEdition = 'Bíblia Hebraica Transliterada (BHT)';

const acfEdition = 'Almeida Corrigida Fiel (ACF)';

const _corpora = [
  (
    id: 'acf',
    name: acfEdition,
    rtl: false,
    source: 'Sociedade Bíblica Trinitariana · Almeida Corrigida Fiel',
  ),
  (
    id: 'porbrbsl',
    name: 'Bíblia Portuguesa Mundial',
    rtl: false,
    source: 'eBible.org · domínio público',
  ),
  (
    id: 'engwebp',
    name: 'World English Bible',
    rtl: false,
    source: 'eBible.org · domínio público',
  ),
  (
    id: 'hebwlc',
    name: wlcEdition,
    rtl: true,
    source: 'Westminster Hebrew Institute · domínio público',
  ),
  (
    id: 'bht',
    name: bhtEdition,
    rtl: false,
    source: 'Westminster Leningrad Codex · transliteração SBL Academic',
  ),
  (
    id: 'rp2005',
    name: rp2005Edition,
    rtl: false,
    source: 'Maurice A. Robinson e William G. Pierpont · Byzantine Textform 2005 · domínio público',
  ),
  (
    id: 'grcbyz',
    name: 'Grego · Patriarcal de 1904',
    rtl: false,
    source: 'eBible.org · domínio público',
  ),
];

/// Name of the single-file startup archive built for the web
/// (`library-<hash>.zip`, passed by `tools/build-study.sh`). Empty on
/// desktop, where the individual assets are loaded directly.
const _startupArchive = String.fromEnvironment('STUDY_STARTUP_ARCHIVE');

/// Retries [action] with growing waits. The hosting CDN
/// intermittently answers asset requests with HTTP 429 for up to
/// about a minute, which must not abort the whole library load.
Future<T> _withRetry<T>(Future<T> Function() action) async {
  const waits = [1, 3, 6, 12, 24];
  Object? lastError;
  for (var attempt = 0; attempt <= waits.length; attempt++) {
    try {
      return await action();
    } catch (error) {
      lastError = error;
      if (attempt < waits.length) {
        await Future<void>.delayed(Duration(seconds: waits[attempt]));
      }
    }
  }
  throw lastError!;
}

/// Loads every startup corpus from the single archive built for the
/// web build, reducing the initial load to one request. Returns null
/// when the archive cannot be used, so callers fall back to the
/// individual asset files.
Future<({Map<String, Uint8List> files, String sample})?> _tryStartupArchive(
  String name,
) async {
  try {
    // Streamed by api.php: the static CDN path intermittently
    // answers these objects with HTTP 429.
    final bytes = await _withRetry(
      () => fetchStudyBytes('../api.php?action=asset&name=$name'),
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final files = <String, Uint8List>{};
    String? sample;
    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      final content = Uint8List.fromList((entry.content as List).cast<int>());
      if (entry.name == 'assets/biblioteca.json') {
        sample = utf8.decode(content);
      } else if (entry.name.startsWith('assets/corpora/') &&
          entry.name.endsWith('.json.gz')) {
        final base = entry.name.substring('assets/corpora/'.length);
        files[base.substring(0, base.length - '.json.gz'.length)] = content;
      }
    }
    if (sample == null || files.isEmpty) return null;
    return (files: files, sample: sample);
  } catch (_) {
    return null;
  }
}

Future<
  ({
    Library library,
    GreekApparatus apparatus,
    UhalLexicon uhal,
    UbsLexicon ubs,
    BdbLexicon bdb,
    Map<String, List<String>> portugueseGlosses,
    Map<String, dynamic> greekLexicon,
    Map<String, Map<String, List<String>>> hebrewExamples,
    Map<String, List<List<String>>> wiktionaryGlosses,
  })
>
loadBundledLibrary() async {
  final ids = [
    ..._corpora.map((corpus) => corpus.id),
    'strongs',
    'hebrew_strongs',
    'uhal',
    'ubs_pt',
    'glossario_pt',
    'dicionario_pt',
    'bdb',
    'hebrew_morphology',
    'cross_references',
    'tsk_references',
    'wlc_versification',
    'lxx_versification',
    'greek_apparatus',
    'greek_apparatus_swete_v1',
    'greek_apparatus_tischendorf_v1',
    'greek_apparatus_derossi_v1',
    'greek_apparatus_brooke_v1',
  ];
  final startup = _startupArchive.isEmpty
      ? null
      : await _tryStartupArchive(_startupArchive);
  final Map<String, Uint8List> files;
  final String sample;
  if (startup != null && ids.every(startup.files.containsKey)) {
    files = {for (final id in ids) id: startup.files[id]!};
    sample = startup.sample;
  } else {
    files = {
      for (final id in ids)
        id: await _withRetry(
          () async =>
              (await rootBundle.load('assets/corpora/$id.json.gz')).buffer
                  .asUint8List(),
        ),
    };
    sample = await _withRetry(
      () => rootBundle.loadString('assets/biblioteca.json'),
    );
  }
  return runIsolated(() {
    Object? read(String id) => jsonDecode(utf8.decode(gunzipBytes(files[id]!)));
    final lexicon = read('strongs') as Map<String, dynamic>;
    final hebrewLexicon = read('hebrew_strongs') as Map<String, dynamic>;
    final hebrewMorphology = read('hebrew_morphology') as Map<String, dynamic>;
    final library = Library();
    void loadReferences(String id, Map<String, List<String>> target) {
      final source = read(id) as Map<String, dynamic>;
      for (final entry in source.entries) {
        target[normalize(entry.key)] = List<String>.from(entry.value as List);
      }
    }

    loadReferences('cross_references', library.crossReferences);
    loadReferences('tsk_references', library.treasuryReferences);
    final mapping = read('wlc_versification') as Map<String, dynamic>;
    for (final entry in mapping.entries) {
      library.wlcVersification[normalize(entry.key)] = entry.value as String;
    }
    final lxxMapping = read('lxx_versification') as Map<String, dynamic>;
    for (final item in lxxMapping.entries) {
      library.lxxVersification[normalize(canonicalCitation(item.key))] = [
        for (final target in (item.value as List).cast<String>())
          normalize(canonicalCitation(target)),
      ];
    }
    for (final corpus in _corpora) {
      library.addCorpus(
        corpus.name,
        read(corpus.id) as List,
        rtl: corpus.rtl,
        source: corpus.source,
        lexicon: corpus.rtl ? hebrewLexicon : lexicon,
        annotations: corpus.rtl ? hebrewMorphology : const {},
      );
    }
    library.wlcEditions.addAll([wlcEdition, bhtEdition]);
    // Keep existing study notes and manually tagged examples usable.
    for (final entry in jsonDecode(sample) as List) {
      library.importEdition(jsonEncode(entry));
    }
    return (
      library: library,
      greekLexicon: lexicon,
      hebrewExamples: indexHebrewVerbExamples(
        library.editions[wlcEdition]!.values.expand(
          (verse) => verse.words.map(
            (word) => (
              reference: verse.reference,
              strong: word.strong,
              code: word.morphology,
            ),
          ),
        ),
      ),
      bdb: BdbLexicon(read('bdb') as Map<String, dynamic>),
      portugueseGlosses: (read('glossario_pt') as Map<String, dynamic>).map(
        (source, glosses) => MapEntry(source, (glosses as List).cast<String>()),
      ),
      ubs: UbsLexicon(read('ubs_pt') as Map<String, dynamic>),
      uhal: UhalLexicon(read('uhal') as Map<String, dynamic>),
      // Dodson & Green (complete), Tischendorf (extracted from the
      // BibleWorks tisch.chm, see tools/extract_apparatus_tischendorf.py),
      // De Rossi (archive.org OCR, see tools/extract_apparatus_derossi.py),
      // Brooke-McLean Kingdoms/Chronicles (archive.org OCR, see
      // tools/extract_apparatus_brooke.py) and Swete vol. II (partial OCR
      // extraction, see tools/extract_apparatus_swete.py) have data;
      // Kennicott is registered (with no data) so the selector can show
      // it as unavailable instead of inventing notes.
      apparatus: GreekApparatus.multi({
        'dodson_green': read('greek_apparatus') as Map<String, dynamic>,
        'tischendorf':
            read('greek_apparatus_tischendorf_v1') as Map<String, dynamic>,
        'kennicott': {},
        'derossi': read('greek_apparatus_derossi_v1') as Map<String, dynamic>,
        'brooke_mclean':
            read('greek_apparatus_brooke_v1') as Map<String, dynamic>,
        'swete': read('greek_apparatus_swete_v1') as Map<String, dynamic>,
      }, 'dodson_green'),
      wiktionaryGlosses: (read('dicionario_pt') as Map<String, dynamic>).map(
        (code, senses) => MapEntry(code, [
          for (final sense in (senses as List).cast<List>())
            sense.cast<String>(),
        ]),
      ),
    );
  });
}
