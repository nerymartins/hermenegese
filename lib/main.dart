import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, compute, kIsWeb;
import 'package:path_provider/path_provider.dart';

import 'run_isolated.dart';
import 'study_platform.dart' show fetchStudyBytes;
import 'apparatus.dart';
import 'atlas.dart';
import 'book_names.dart';
import 'bundled_exports.dart';
import 'bundled_library.dart';
import 'custom_lexicon.dart';
import 'context_search.dart';
import 'flashcards.dart';
import 'library.dart';
import 'script_typography.dart';
import 'interactive_verse.dart';
import 'local_resource.dart';
import 'online_bible.dart';
import 'passage_tools.dart';
import 'reference_reader.dart';
import 'resource_formats.dart';
import 'search_reports.dart';
import 'search_command.dart';
import 'search_limits.dart';
import 'syntax.dart';
import 'verse_lists.dart';
import 'verse_quote.dart';
import 'wildcard_preview.dart';
import 'word_matching.dart';
import 'westminster_morphology.dart';
import 'uhal.dart';
import 'ubs_lexicon.dart';
import 'lexical_meaning.dart';
import 'greek_transliteration.dart';
import 'edition_provenance.dart';
import 'bdb.dart';
import 'lxt.dart';
import 'hebrew_parsing.dart';
import 'greek_parsing.dart';
import 'greek_form_lemma.dart';

const ink = Color(0xff18362b);
const accent = Color(0xff176046);
const gold = Color(0xfff2cc55);
const paper = Color(0xfffaf7e9);

enum StudyTool {
  searchEdition('Escolher edição ativa de pesquisa'),
  readingEditions('Escolher versões exibidas'),
  enabledEditions('Habilitar versões bíblicas'),
  textSources('Habilitar fontes de texto'),
  readingOrder('Ordem de exibição das versões'),
  resultOrder('Inverter ordem dos resultados'),
  searchLimits('Definir limites da pesquisa'),
  clearHighlight('Limpar realce dos resultados'),
  lexicon('Léxicos de grego e hebraico'),
  references('Referências cruzadas'),
  notes('Notas de estudo'),
  chapter('Alternar entre versículo e capítulo'),
  interlinear('Interlinear reverso'),
  commentary('Comentário bíblico'),
  criticalApparatus('Aparato crítico'),
  copyResults('Copiar resultados'),
  toggleSearchPanel('Painel de pesquisa'),
  toggleAnalysisPanel('Painel de análise'),
  stackedPanels('Painéis em abas'),
  newWorkspace('Criar novo estudo'),
  openStudy('Abrir estudo'),
  closeStudies('Fechar estudos'),
  savePreferences('Salvar preferências'),
  typography('Fonte e tamanho'),
  updates('Atualizações'),
  closeWorkspace('Fechar aba de estudo'),
  sources('Fontes e informações bibliográficas'),
  about('Sobre o hermenegese'),
  synopsis('Sinopse dos Evangelhos'),
  manuscripts('Catálogo de manuscritos'),
  verseLists('Listas de versículos'),
  vocabulary('Listas de palavras'),
  contexts('Palavra-chave em contexto'),
  atlas('Atlas bíblico'),
  syntax('Busca sintática'),
  flashcards('Cartões de vocabulário'),
  grammar('Gramática grega'),
  importEdition('Bíblia'),
  importLexicon('Léxico'),
  importCommentary('Comentário'),
  importBook('Obra de referência'),
  exportEdition('Bíblia'),
  exportLexicon('Léxico'),
  exportCommentary('Comentário'),
  exportBook('Obra de referência'),
  pasteEdition('Importar JSON colado'),
  localResources('Biblioteca local'),
  importLxt('Importar Septuaginta Rahlfs (LXT)'),
  openLxt('Septuaginta grega (LXT)'),
  report('Distribuição dos resultados'),
  bookmarks('Versículos marcados'),
  commandHelp('Sintaxe dos comandos'),
  manual('Manual de uso'),
  saveWorkspace('Salvar estudo');

  const StudyTool(this.label);
  final String label;
}

enum AnalysisPage {
  word('Léxico'),
  references('Referências'),
  notes('Notas'),
  interlinear('Interlinear reverso'),
  commentary('Comentário bíblico'),
  grammar('Gramática');

  const AnalysisPage(this.label);
  final String label;
}

class MenuGroup {
  const MenuGroup(this.label, this.items);

  final String label;
  final List<Object> items;
}

const importMenu = MenuGroup('Importar', [
  StudyTool.importEdition,
  StudyTool.importLexicon,
  StudyTool.importCommentary,
  StudyTool.importBook,
  StudyTool.importLxt,
  StudyTool.pasteEdition,
]);

const exportMenu = MenuGroup('Exportar', [
  StudyTool.exportEdition,
  StudyTool.exportLexicon,
  StudyTool.exportCommentary,
  StudyTool.exportBook,
]);

const studyMenus = [
  MenuGroup('Arquivo', [
    StudyTool.newWorkspace,
    StudyTool.openStudy,
    StudyTool.saveWorkspace,
    StudyTool.closeStudies,
    StudyTool.savePreferences,
  ]),
  MenuGroup('Exibir', [
    StudyTool.typography,
    StudyTool.readingEditions,
    StudyTool.enabledEditions,
    StudyTool.textSources,
    StudyTool.readingOrder,
    StudyTool.resultOrder,
    MenuGroup('Abas da coluna direita', AnalysisPage.values),
    MenuGroup('Painel de leitura', [StudyTool.chapter]),
  ]),
  MenuGroup('Pesquisar', [
    StudyTool.searchEdition,
    StudyTool.searchLimits,
    StudyTool.clearHighlight,
    StudyTool.commandHelp,
  ]),
  MenuGroup('Ferramentas', [
    MenuGroup('Análise do texto', [
      StudyTool.syntax,
      StudyTool.contexts,
      StudyTool.report,
      StudyTool.vocabulary,
    ]),
    MenuGroup('Leitura do texto', [StudyTool.synopsis, StudyTool.interlinear]),
    MenuGroup('Importação e exportação', [
      importMenu,
      exportMenu,
      StudyTool.copyResults,
      StudyTool.verseLists,
    ]),
    MenuGroup('Ferramentas de idiomas', [
      StudyTool.flashcards,
      StudyTool.grammar,
    ]),
  ]),
  MenuGroup('Recursos', [
    StudyTool.openLxt,
    MenuGroup('Comentários', [StudyTool.commentary]),
    MenuGroup('Gramáticas gregas', [StudyTool.grammar]),
    MenuGroup('Mapas', [StudyTool.atlas]),
    MenuGroup('Crítica textual', [
      StudyTool.criticalApparatus,
      StudyTool.manuscripts,
    ]),
    StudyTool.references,
    StudyTool.lexicon,
    StudyTool.localResources,
    StudyTool.bookmarks,
  ]),
  MenuGroup('Janela', [
    StudyTool.toggleSearchPanel,
    StudyTool.toggleAnalysisPanel,
    StudyTool.stackedPanels,
    StudyTool.newWorkspace,
    StudyTool.closeWorkspace,
  ]),
  MenuGroup('Ajuda', [
    StudyTool.updates,
    StudyTool.manual,
    StudyTool.commandHelp,
    StudyTool.sources,
    StudyTool.about,
  ]),
];

typedef Workspace = ({
  String edition,
  String? readingSource,
  String reference,
  String search,
  String commandText,
  SearchCommand? command,
  SearchMode mode,
  String? book,
  SearchLimits? limits,
  bool chapterView,
  AnalysisPage analysisPage,
  List<String>? readingEditions,
});

void main() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/tinos/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Tinos'], license);
  });
  runApp(const Hermenegese());
}

class Hermenegese extends StatelessWidget {
  const Hermenegese({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'hermenegese',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent).copyWith(
          tertiary: const Color(0xff785700),
          tertiaryContainer: gold,
          onTertiaryContainer: const Color(0xff372800),
        ),
        scaffoldBackgroundColor: paper,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
      home: const SelectionArea(child: StudyScreen()),
    );
  }
}

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen>
    with SingleTickerProviderStateMixin {
  late final Library library;
  late final GreekApparatus apparatus;
  final search = TextEditingController();
  final commandInput = TextEditingController();
  final commandFocus = FocusNode();
  final commandHistory = <String>[];
  final commandVersions = <String, String>{};
  int historyIndex = -1;
  String historyDraft = '';
  SearchCommand? command;
  String? commandError;
  AnalysisPage analysisPage = AnalysisPage.word;
  List<AnalysisPage> analysisOrder = [...AnalysisPage.values];
  final hiddenAnalysisPages = <AnalysisPage>{};
  Iterable<AnalysisPage> get visibleAnalysisPages =>
      analysisOrder.where((page) => !hiddenAnalysisPages.contains(page));
  final workspaces = <Workspace?>[null];
  final workspaceNames = <int>[1];
  int activeWorkspace = 0;
  int nextWorkspaceName = 2;
  double navigationWidth = 290;
  double analysisWidth = 340;
  List<String>? readingEditions;
  Map<String, dynamic>? savedWorkspace;
  final notes = <String, String>{};
  final chapterNotes = <String, String>{};
  final cards = <String, VocabularyCard>{};
  bool chapterNoteSelected = false;
  final imports = <String>[];
  final localResources = <LocalResource>[];
  late final Future<String> versionLabel = rootBundle
      .loadString('version.json')
      .then((source) => (jsonDecode(source) as Map)['version'] as String);
  final bookmarks = <String, String>{};
  final glossary = <String, String>{};
  String syntaxSource = '';
  final verseLists = <String, List<String>>{};
  late final TabController tabs;
  late final Future<void> loading;
  static const lexicalSources = {
    'strong': 'Strong',
    'uhal': 'Unlocked Hebrew & Aramaic Lexicon (UHAL)',
    'ubsHebrew': 'UBS · Hebraico e aramaico',
    'ubsGreek': 'UBS · Grego do Novo Testamento',
    'hebrewDomains': 'UBS · Domínios lexicais hebraicos',
    'hebrewContexts': 'UBS · Domínios contextuais hebraicos',
    'greekDomains': 'UBS · Domínios lexicais gregos',
    'personal': 'Léxico pessoal',
    'westminster': 'Morfologia Westminster',
    'commentary': 'Comentário Jamieson–Fausset–Brown',
    'interlinear': 'Interlinear reverso · Bíblia Livre',
    'grammar': 'Gramática grega de James Strong',
    'webRefs': 'Referências cruzadas · World English Bible',
    'treasuryRefs': 'Referências cruzadas · Treasury of Scripture Knowledge',
  };
  final hiddenLexicalSources = <String>{};
  final disabledEditions = <String>{};
  Iterable<String> get enabledEditions =>
      library.editions.keys.where(editionEnabled);
  bool editionEnabled(String? name) =>
      library.editions.containsKey(name) && !disabledEditions.contains(name);

  // Online-only translations (API.Bible via api.php), available in the
  // web edition. The catalog is empty offline, so the desktop library
  // and search are unaffected.
  List<OnlineBible> onlineBibles = const [];
  String? onlineEditionId;
  bool onlineReading = false;
  Set<String>? visibleOnlineIds;
  OnlineBible? onlineBibleById(String id) =>
      onlineBibles.where((bible) => bible.id == id).firstOrNull;
  OnlineBible? get selectedOnlineBible =>
      onlineBibleById(onlineEditionId ?? '') ?? onlineBibles.firstOrNull;
  List<OnlineBible> get visibleOnlineBibles {
    final ids = visibleOnlineIds;
    if (ids != null) {
      return [
        for (final bible in onlineBibles)
          if (ids.contains(bible.id)) bible,
      ];
    }
    // Default pattern from the pre-fix web edition: only NAA and
    // NASB20 are shown; other online translations remain selectable
    // in the version selector and the display dialog.
    final priority = [
      for (final code in ['NAA', 'NASB20'])
        ?onlineBibles.where((bible) => bible.code == code).firstOrNull,
    ];
    return priority.isNotEmpty ? priority : onlineBibles;
  }

  /// Order of the online translations restored from the pre-fix web
  /// edition: the selected online translation first, then NAA and
  /// NASB20 in that order, then any remaining catalog entries. The
  /// online block precedes the local editions in the reading column.
  List<OnlineBible> orderOnlineBibles(List<OnlineBible> source) {
    final result = <OnlineBible>[];
    void add(OnlineBible? bible) {
      if (bible != null && source.contains(bible) && !result.contains(bible)) {
        result.add(bible);
      }
    }

    if (onlineReading) add(selectedOnlineBible);
    for (final code in ['NAA', 'NASB20']) {
      add(source.where((bible) => bible.code == code).firstOrNull);
    }
    for (final bible in source) {
      add(bible);
    }
    return result;
  }

  List<OnlineBible> get orderedOnlineBibles =>
      orderOnlineBibles(visibleOnlineBibles);

  /// Senses for LXX-only forms that have no Strong number at all (so
  /// no Wiktionary/UBS entry can be keyed by code), researched in
  /// Wiktionary PT → DE → EN. Key: normalized form stem (final sigma
  /// folds to σ). Value: (senses, citation lemma). One simple
  /// Portuguese equivalent per sense, no compound paraphrases.
  static const _lxxOnlyFormGlosses = <String, (List<List<String>>, String)>{
    'ακατασκευαστ': (
      [
        ['despreparado'],
      ],
      'ἀκατασκεύαστος',
    ),
    'akataskeuast': (
      [
        ['despreparado'],
      ],
      'ἀκατασκεύαστος',
    ),
    'στεαρ': (
      [
        ['gordura'],
      ],
      'στέαρ',
    ),
    'στεατ': (
      [
        ['gordura'],
      ],
      'στέαρ',
    ),
    'προσταγματ': (
      [
        ['decreto'],
      ],
      'πρόσταγμα',
    ),
    'διαψαλμα': (
      [
        ['interlúdio'],
      ],
      'διάψαλμα',
    ),
    'κριον': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'κριοι': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'κριου': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'κριων': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'τε': (
      [
        ['e'],
      ],
      'τέ',
    ),
    'ενθεν': (
      [
        ['daí'],
      ],
      'ἔνθεν',
    ),
    'αιγων': (
      [
        ['cabra'],
      ],
      'αἴξ',
    ),
    'αιγασ': (
      [
        ['cabra'],
      ],
      'αἴξ',
    ),
    'αιγα': (
      [
        ['cabra'],
      ],
      'αἴξ',
    ),
    'αιγεσ': (
      [
        ['cabra'],
      ],
      'αἴξ',
    ),
    'πεδιον': (
      [
        ['planície'],
      ],
      'πεδίον',
    ),
    'πεδιω': (
      [
        ['planície'],
      ],
      'πεδίον',
    ),
    'πεδιου': (
      [
        ['planície'],
      ],
      'πεδίον',
    ),
    'πεδια': (
      [
        ['planície'],
      ],
      'πεδίον',
    ),
    'λακκον': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    'λακκοσ': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    'λακκου': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    'λακκω': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    'λακκοι': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    'λακκων': (
      [
        ['cisterna'],
      ],
      'λάκκος',
    ),
    // Biblical proper names without a Strong number: the simple
    // Portuguese name is the equivalent (Wiktionary PT → DE → EN
    // order verified where an entry exists).
    'ιωναθ': (
      [
        ['Jônatas'],
      ],
      'Ἰωνάθαν',
    ),
    'μωαβ': (
      [
        ['Moabe'],
      ],
      'Μωάβ',
    ),
    'μωαβιτ': (
      [
        ['moabita'],
      ],
      'Μωαβίτης',
    ),
    'γαλααδ': (
      [
        ['Gileade'],
      ],
      'Γαλαάδ',
    ),
    'γαλααδιτ': (
      [
        ['gileadita'],
      ],
      'Γαλααδίτης',
    ),
    'σιωνα': (
      [
        ['Sião'],
      ],
      'Σιών',
    ),
    'σιων': (
      [
        ['Sião'],
      ],
      'Σιών',
    ),
    'αβιμελεχ': (
      [
        ['Abimeleque'],
      ],
      'Ἀβιμέλεχ',
    ),
    'αμμωνιτ': (
      [
        ['amonita'],
      ],
      'Ἀμμωνίτης',
    ),
    'αμμων': (
      [
        ['Amom'],
      ],
      'Ἀμμών',
    ),
    'ιωαβ': (
      [
        ['Joabe'],
      ],
      'Ἰωάβ',
    ),
    'ναβουχοδονοσορ': (
      [
        ['Nabucodonosor'],
      ],
      'Ναβουχοδονοσορ',
    ),
    'γεδεων': (
      [
        ['Gideão'],
      ],
      'Γεδεών',
    ),
    'δαν': (
      [
        ['Dã'],
      ],
      'Δάν',
    ),
    'αβεσσαλωμ': (
      [
        ['Absalão'],
      ],
      'Ἀβεσσαλώμ',
    ),
    'ασσυρι': (
      [
        ['assírio'],
      ],
      'Ἀσσύριος',
    ),
    'ησαυ': (
      [
        ['Esaú'],
      ],
      'Ἠσαῦ',
    ),
    'ιεροβοαμ': (
      [
        ['Jeroboão'],
      ],
      'Ἱεροβοάμ',
    ),
    'ελισαι': (
      [
        ['Eliseu'],
      ],
      'Ἐλισαῖος',
    ),
    'αχααβ': (
      [
        ['Acabe'],
      ],
      'Ἀχαάβ',
    ),
    'ιωασ': (
      [
        ['Joás'],
      ],
      'Ἰωάς',
    ),
    'χεβρων': (
      [
        ['Hebrom'],
      ],
      'Χεβρών',
    ),
    'ηλιου': (
      [
        ['Elias'],
      ],
      'Ἠλίας',
    ),
    'ηλιαν': (
      [
        ['Elias'],
      ],
      'Ἠλίας',
    ),
    'ηλιασ': (
      [
        ['Elias'],
      ],
      'Ἠλίας',
    ),
    'ηλια': (
      [
        ['Elias'],
      ],
      'Ἠλίας',
    ),
    'ηλι': (
      [
        ['Elias'],
      ],
      'Ἠλίας',
    ),
    'βαιθηλ': (
      [
        ['Betel'],
      ],
      'Βαιθήλ',
    ),
    'γαβαα': (
      [
        ['Gibeá'],
      ],
      'Γαβαά',
    ),
    'ραγουηλ': (
      [
        ['Reuel'],
      ],
      'Ῥαγουήλ',
    ),
    'ιωακιμ': (
      [
        ['Joaquim'],
      ],
      'Ἰωακείμ',
    ),
    'συμεων': (
      [
        ['Simeão'],
      ],
      'Συμεών',
    ),
    'αιλαμ': (
      [
        ['Elão'],
      ],
      'Αἰλάμ',
    ),
    'γιγνωσκ': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'γινωσκ': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'γνωσ': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'γνων': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'χανανα': (
      [
        ['cananeu'],
      ],
      'Χαναναῖος',
    ),
    'σικλ': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'δαρει': (
      [
        ['Dario'],
      ],
      'Δαρεῖος',
    ),
    'στραφη': (
      [
        ['voltar'],
      ],
      'στρέφω',
    ),
    'αβραμ': (
      [
        ['Abrão'],
      ],
      'Ἄβραμ',
    ),
    'περισπορ': (
      [
        ['subúrbio'],
      ],
      'περισπόριον',
    ),
    'δροσ': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'βαδιζ': (
      [
        ['andar'],
      ],
      'βαδίζω',
    ),
    'βαδισ': (
      [
        ['andar'],
      ],
      'βαδίζω',
    ),
    'αρσενικ': (
      [
        ['masculino'],
      ],
      'ἀρσενικός',
    ),
    'σισαρ': (
      [
        ['Sísara'],
      ],
      'Σισάρα',
    ),
    'συγκρι': (
      [
        ['comparação'],
      ],
      'σύγκρισις',
    ),
    'ασσουρ': (
      [
        ['Assur'],
      ],
      'Ἀσσούρ',
    ),
    'ασουρ': (
      [
        ['Assur'],
      ],
      'Ἀσσούρ',
    ),
    'ενιαυσι': (
      [
        ['anual'],
      ],
      'ἐνιαύσιος',
    ),
    'σπονδ': (
      [
        ['libação'],
      ],
      'σπονδή',
    ),
    'τραυματι': (
      [
        ['ferido'],
      ],
      'τραυματίας',
    ),
    'ασαφ': (
      [
        ['Asafe'],
      ],
      'Ἀσάφ',
    ),
    'οχυρ': (
      [
        ['forte'],
      ],
      'ὀχυρός',
    ),
    'ωμοσ': (
      [
        ['jurar'],
      ],
      'ὀμνύω',
    ),
    'ομοσ': (
      [
        ['jurar'],
      ],
      'ὀμνύω',
    ),
    'δυναστει': (
      [
        ['império'],
      ],
      'δυναστεία',
    ),
    'επισκεψ': (
      [
        ['visita'],
      ],
      'ἐπίσκεψις',
    ),
    'αωδ': (
      [
        ['Eúde'],
      ],
      'Ἀώδ',
    ),
    'αωδα': (
      [
        ['Eúde'],
      ],
      'Ἀώδ',
    ),
    'αωδασ': (
      [
        ['Eúde'],
      ],
      'Ἀώδ',
    ),
    'αποικ': (
      [
        ['colônia'],
      ],
      'ἀποικία',
    ),
    'επεθηκ': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'παλλακ': (
      [
        ['concubina'],
      ],
      'παλλακή',
    ),
    'μοχλ': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'ταμιει': (
      [
        ['depósito'],
      ],
      'ταμιεῖον',
    ),
    'ταμει': (
      [
        ['depósito'],
      ],
      'ταμεῖον',
    ),
    'πλημμελ': (
      [
        ['erro'],
      ],
      'πλημμέλεια',
    ),
    'επτακοσι': (
      [
        ['setecentos'],
      ],
      'ἑπτακόσιοι',
    ),
    'ναυη': (
      [
        ['Num'],
      ],
      'Ναυῆ',
    ),
    'χιραμ': (
      [
        ['Hirão'],
      ],
      'Χιράμ',
    ),
    'ειλατ': (
      [
        ['escolher'],
      ],
      'αἱρέω',
    ),
    'προειλατ': (
      [
        ['escolher'],
      ],
      'αἱρέω',
    ),
    'περιειλατ': (
      [
        ['escolher'],
      ],
      'αἱρέω',
    ),
    'εξειλατ': (
      [
        ['escolher'],
      ],
      'αἱρέω',
    ),
    'μηδιασ': (
      [
        ['Média'],
      ],
      'Μηδία',
    ),
    'μηδια': (
      [
        ['Média'],
      ],
      'Μηδία',
    ),
    'σαμαια': (
      [
        ['Semaías'],
      ],
      'Σαμαίας',
    ),
    'σαμαιασ': (
      [
        ['Semaías'],
      ],
      'Σαμαίας',
    ),
    'σαμαιου': (
      [
        ['Semaías'],
      ],
      'Σαμαίας',
    ),
    'σαμαιοσ': (
      [
        ['Semaίας'],
      ],
      'Σαμαίας',
    ),
    'σημασι': (
      [
        ['significado'],
      ],
      'σημασία',
    ),
    'αποσκευ': (
      [
        ['bagagem'],
      ],
      'ἀποσκευή',
    ),
    'πολεμιστ': (
      [
        ['guerreiro'],
      ],
      'πολεμιστής',
    ),
    'θνησιμαι': (
      [
        ['mortal'],
      ],
      'θνησιμαῖος',
    ),
    'εμπλησ': (
      [
        ['encher'],
      ],
      'ἐμπλήσσω',
    ),
    'καρπωμα': (
      [
        ['oferta'],
      ],
      'κάρπωμα',
    ),
    'πυλωρ': (
      [
        ['porteiro'],
      ],
      'πυλωρός',
    ),
    'σκυμν': (
      [
        ['filhote'],
      ],
      'σκύμνος',
    ),
    'αφαιρεμα': (
      [
        ['porção'],
      ],
      'ἀφαίρεμα',
    ),
    'παρησαν': (
      [
        ['presente'],
      ],
      'παρών',
    ),
    'παροντοσ': (
      [
        ['presente'],
      ],
      'παρών',
    ),
    'παρον': (
      [
        ['presente'],
      ],
      'παρών',
    ),
    'παροντεσ': (
      [
        ['presente'],
      ],
      'παρών',
    ),
    'κορυφη': (
      [
        ['topo'],
      ],
      'κορυφή',
    ),
    'διεσκεδασ': (
      [
        ['espalhar'],
      ],
      'διασκεδάννυμι',
    ),
    'διασκεδασ': (
      [
        ['espalhar'],
      ],
      'διασκεδάννυμι',
    ),
    'ενωτι': (
      [
        ['brinco'],
      ],
      'ἐνώτιον',
    ),
    'αρχιστρατηγ': (
      [
        ['comandante'],
      ],
      'ἀρχιστράτηγος',
    ),
    'ημιον': (
      [
        ['mula'],
      ],
      'ἡμίονος',
    ),
    'σκεπη': (
      [
        ['cobertura'],
      ],
      'σκέπη',
    ),
    'σκεπησ': (
      [
        ['cobertura'],
      ],
      'σκέπη',
    ),
    'προβλημα': (
      [
        ['sinal'],
      ],
      'πρόβλημα',
    ),
    'ετραπ': (
      [
        ['voltar'],
      ],
      'τρέπω',
    ),
    'ενετραπ': (
      [
        ['voltar'],
      ],
      'τρέπω',
    ),
    'σαρα': (
      [
        ['Sara'],
      ],
      'Σάρρα',
    ),
    'σαρασ': (
      [
        ['Sara'],
      ],
      'Σάρρα',
    ),
    'σαρου': (
      [
        ['Sara'],
      ],
      'Σάρρα',
    ),
    'λοβον': (
      [
        ['lóbulo'],
      ],
      'λοβός',
    ),
    'λοβουσ': (
      [
        ['lóbulo'],
      ],
      'λοβός',
    ),
    'κλοιον': (
      [
        ['colar'],
      ],
      'κλοιός',
    ),
    'κλοιουσ': (
      [
        ['colar'],
      ],
      'κλοιός',
    ),
    'κλοιου': (
      [
        ['colar'],
      ],
      'κλοιός',
    ),
    'κλοιω': (
      [
        ['colar'],
      ],
      'κλοιός',
    ),
    'νεφθαλι': (
      [
        ['Naftali'],
      ],
      'Νεφθαλί',
    ),
    'ιεριχω': (
      [
        ['Jericó'],
      ],
      'Ἱεριχώ',
    ),
    'χαλεβ': (
      [
        ['Calebe'],
      ],
      'Χαλέβ',
    ),
    'περσων': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'περσησ': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'περσασ': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'εδωμ': (
      [
        ['Edom'],
      ],
      'Ἐδώμ',
    ),
    'αμαληκ': (
      [
        ['Amaleque'],
      ],
      'Ἀμαλήκ',
    ),
    'λαβαν': (
      [
        ['Labão'],
      ],
      'Λάβαν',
    ),
    'αβεννηρ': (
      [
        ['Abner'],
      ],
      'Ἀβεννήρ',
    ),
    'αμαν': (
      [
        ['Amã'],
      ],
      'Ἀμάν',
    ),
    'ιωδαε': (
      [
        ['Joiada'],
      ],
      'Ἰωδαέ',
    ),
    'ευροσ': (
      [
        ['largura'],
      ],
      'εὖρος',
    ),
    'ευρουσ': (
      [
        ['largura'],
      ],
      'εὖρος',
    ),
    'βαλακ': (
      [
        ['Balaque'],
      ],
      'Βαλάκ',
    ),
    'τωβιασ': (
      [
        ['Tobias'],
      ],
      'Τωβίας',
    ),
    'απγγειλ': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'απηγγειλ': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'αρνων': (
      [
        ['cordeiro'],
      ],
      'ἀρήν',
    ),
    'τωβιτ': (
      [
        ['Tobit'],
      ],
      'Τωβίτ',
    ),
    'σηων': (
      [
        ['Seom'],
      ],
      'Σηών',
    ),
    'ισμαηλ': (
      [
        ['Ismael'],
      ],
      'Ἰσμαήλ',
    ),
    'εσθηρ': (
      [
        ['Ester'],
      ],
      'Ἐσθήρ',
    ),
    'κυρου': (
      [
        ['Ciro'],
      ],
      'Κύρος',
    ),
    'κυροσ': (
      [
        ['Ciro'],
      ],
      'Κύρος',
    ),
    'κααθ': (
      [
        ['Coate'],
      ],
      'Καάθ',
    ),
    'εσεβων': (
      [
        ['Hesbom'],
      ],
      'Ἐσεβών',
    ),
    'γαβαων': (
      [
        ['Gibeão'],
      ],
      'Γαβαών',
    ),
    'εξολεθρευσαι': (
      [
        ['destruir'],
      ],
      'ἐξολεθρεύω',
    ),
    'χιλιαδασ': (
      [
        ['milhar'],
      ],
      'χιλιάς',
    ),
    'γαι': (
      [
        ['Ai'],
      ],
      'Γαί',
    ),
    'ιερεμιαν': (
      [
        ['Jeremias'],
      ],
      'Ἰερεμίας',
    ),
    'ιερεμιασ': (
      [
        ['Jeremias'],
      ],
      'Ἰερεμίας',
    ),
    'ιερεμια': (
      [
        ['Jeremias'],
      ],
      'Ἰερεμίας',
    ),
    'βηλ': (
      [
        ['Bel'],
      ],
      'Βῆλ',
    ),
    'μεραρι': (
      [
        ['Merari'],
      ],
      'Μεραρί',
    ),
    'βηρσαβεε': (
      [
        ['Berseba'],
      ],
      'Βηρσαβεέ',
    ),
    'αζαρια': (
      [
        ['Azarias'],
      ],
      'Ἀζαρίας',
    ),
    'αμορραιων': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'βαλτασαρ': (
      [
        ['Baltazar'],
      ],
      'Βαλτάσαρ',
    ),
    'σινα': (
      [
        ['Sinai'],
      ],
      'Σινᾶ',
    ),
    'αδερ': (
      [
        ['Ader'],
      ],
      'Ἀδέρ',
    ),
    'χιμαρον': (
      [
        ['cabrito'],
      ],
      'χίμαρος',
    ),
    'σηιρ': (
      [
        ['Seir'],
      ],
      'Σηείρ',
    ),
    'ερουσιν': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'μασσηφα': (
      [
        ['Mispá'],
      ],
      'Μασσηφά',
    ),
    'ιεροβααλ': (
      [
        ['Jerubaal'],
      ],
      'Ἱεροβάαλ',
    ),
    'ιεσσαι': (
      [
        ['Jessé'],
      ],
      'Ἰεσσαί',
    ),
    'σεδραχ': (
      [
        ['Sadraque'],
      ],
      'Σεδράχ',
    ),
    'αφωρισμεν': (
      [
        ['separado'],
      ],
      'ἀφορίζω',
    ),
    'επανωθεν': (
      [
        ['acima'],
      ],
      'ἐπάνωθεν',
    ),
    'γενοιτο': (
      [
        ['acontecer'],
      ],
      'γίνομαι',
    ),
    'μισαχ': (
      [
        ['Mesaque'],
      ],
      'Μισάχ',
    ),
    'αβδεναγω': (
      [
        ['Abede-Nego'],
      ],
      'Ἀβδεναγώ',
    ),
    'επιγνωσ': (
      [
        ['reconhecer'],
      ],
      'ἐπιγιγνώσκω',
    ),
    'επεγνωσ': (
      [
        ['reconhecer'],
      ],
      'ἐπιγιγνώσκω',
    ),
    'επεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'προσεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'διεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'παρεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'εικοσαετ': (
      [
        ['vintenário'],
      ],
      'εἰκοσαετής',
    ),
    'σαβα': (
      [
        ['Sabá'],
      ],
      'Σαβᾶ',
    ),
    'σαβι': (
      [
        ['Sabá'],
      ],
      'Σαβᾶ',
    ),
    'σαβιν': (
      [
        ['Sabá'],
      ],
      'Σαβᾶ',
    ),
    'σαβων': (
      [
        ['Sabá'],
      ],
      'Σαβᾶ',
    ),
    'αρχιμαγειρ': (
      [
        ['copeiro'],
      ],
      'ἀρχιμάγειρος',
    ),
    'χουσι': (
      [
        ['Husai'],
      ],
      'Χουσί',
    ),
    'βουκολι': (
      [
        ['manada'],
      ],
      'βουκόλια',
    ),
    'διελθειν': (
      [
        ['atravessar'],
      ],
      'διέρχομαι',
    ),
    'διελει': (
      [
        ['atravessar'],
      ],
      'διέρχομαι',
    ),
    'διελθησ': (
      [
        ['atravessar'],
      ],
      'διέρχομαι',
    ),
    'κεδριν': (
      [
        ['cedrino'],
      ],
      'κέδρινος',
    ),
    'βοθρον': (
      [
        ['fosso'],
      ],
      'βόθρος',
    ),
    'βοθροσ': (
      [
        ['fosso'],
      ],
      'βόθρος',
    ),
    'βοθρου': (
      [
        ['fosso'],
      ],
      'βόθρος',
    ),
    'κατασκεψ': (
      [
        ['examinar'],
      ],
      'κατασκέπτομαι',
    ),
    'κατεσκεψ': (
      [
        ['examinar'],
      ],
      'κατασκέπτομαι',
    ),
    'αρχιευνουχ': (
      [
        ['eunuco'],
      ],
      'ἀρχιευνοῦχος',
    ),
    'λογει': (
      [
        ['placa'],
      ],
      'λογεῖον',
    ),
    'ημισει': (
      [
        ['metade'],
      ],
      'ἥμισυ',
    ),
    'ημισεισ': (
      [
        ['metade'],
      ],
      'ἥμισυ',
    ),
    'υπερασπιστ': (
      [
        ['defensor'],
      ],
      'ὑπερασπιστής',
    ),
    'δαλιδα': (
      [
        ['Dalila'],
      ],
      'Δαλιδά',
    ),
    'ολιγοστ': (
      [
        ['pouco'],
      ],
      'ὀλιγοστός',
    ),
    'κτησιν': (
      [
        ['possessão'],
      ],
      'κτῆσις',
    ),
    'κτησισ': (
      [
        ['possessão'],
      ],
      'κτῆσις',
    ),
    'κτησεων': (
      [
        ['possessão'],
      ],
      'κτῆσις',
    ),
    'δαγων': (
      [
        ['Dagom'],
      ],
      'Δαγών',
    ),
    'ελεγμ': (
      [
        ['refutação'],
      ],
      'ἐλεγμός',
    ),
    'καταιγισ': (
      [
        ['tempestade'],
      ],
      'καταιγίς',
    ),
    'αντιλημπτωρ': (
      [
        ['auxiliar'],
      ],
      'ἀντιλήμπτωρ',
    ),
    'αιλων': (
      [
        ['Elom'],
      ],
      'Αἰλών',
    ),
    'αιλουσ': (
      [
        ['Elom'],
      ],
      'Αἰλών',
    ),
    'αβατον': (
      [
        ['inacessível'],
      ],
      'ἄβατον',
    ),
    'μετεωρ': (
      [
        ['elevado'],
      ],
      'μετέωρος',
    ),
    'πλαγι': (
      [
        ['oblíquo'],
      ],
      'πλάγιος',
    ),
    'κειλα': (
      [
        ['Queila'],
      ],
      'Κεϊλά',
    ),
    'αμαξασ': (
      [
        ['carroça'],
      ],
      'ἅμαξα',
    ),
    'αμαξησ': (
      [
        ['carroça'],
      ],
      'ἅμαξα',
    ),
    'αμαξη': (
      [
        ['carroça'],
      ],
      'ἅμαξα',
    ),
    'αμαξα': (
      [
        ['carroça'],
      ],
      'ἅμαξα',
    ),
    'διαρπαγ': (
      [
        ['saque'],
      ],
      'διαρπαγή',
    ),
    'μακρυν': (
      [
        ['alongar'],
      ],
      'μακρύνω',
    ),
    'οπλην': (
      [
        ['casco'],
      ],
      'ὁπλή',
    ),
    'οπλασ': (
      [
        ['casco'],
      ],
      'ὁπλή',
    ),
    'οπλησ': (
      [
        ['casco'],
      ],
      'ὁπλή',
    ),
    'μενελαοσ': (
      [
        ['Menelau'],
      ],
      'Μενέλαος',
    ),
    'μενελαον': (
      [
        ['Menelau'],
      ],
      'Μενέλαος',
    ),
    'μενελαου': (
      [
        ['Menelau'],
      ],
      'Μενέλαος',
    ),
    'ηπατοσ': (
      [
        ['fígado'],
      ],
      'ἧπαρ',
    ),
    'ηπατα': (
      [
        ['fígado'],
      ],
      'ἧπαρ',
    ),
    'ηπαρ': (
      [
        ['fígado'],
      ],
      'ἧπαρ',
    ),
    'τριακοστ': (
      [
        ['tricentésimo'],
      ],
      'τριακοστός',
    ),
    'τιτρωσκ': (
      [
        ['ferir'],
      ],
      'τιτρώσκω',
    ),
    'τρωση': (
      [
        ['ferir'],
      ],
      'τιτρώσκω',
    ),
    'εντειν': (
      [
        ['estender'],
      ],
      'ἐντείνω',
    ),
    'ασηπτ': (
      [
        ['incorruptível'],
      ],
      'ἄσηπτος',
    ),
    'βροτοσ': (
      [
        ['mortal'],
      ],
      'βροτός',
    ),
    'βροτων': (
      [
        ['mortal'],
      ],
      'βροτός',
    ),
    'βροτον': (
      [
        ['mortal'],
      ],
      'βροτός',
    ),
    'βροτοι': (
      [
        ['mortal'],
      ],
      'βροτός',
    ),
    'καδησ': (
      [
        ['Cades'],
      ],
      'Κάδης',
    ),
    'ναθαν': (
      [
        ['Natã'],
      ],
      'Ναθάν',
    ),
    'λιβανου': (
      [
        ['Líbano'],
      ],
      'Λίβανος',
    ),
    'λιβανοσ': (
      [
        ['Líbano'],
      ],
      'Λίβανος',
    ),
    'κριουσ': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'λωτ': (
      [
        ['Ló'],
      ],
      'Λώτ',
    ),
    'λωτου': (
      [
        ['Ló'],
      ],
      'Λώτ',
    ),
    'μιχαιασ': (
      [
        ['Micaías'],
      ],
      'Μιχαίας',
    ),
    'μιχα': (
      [
        ['Miquéias'],
      ],
      'Μιχά',
    ),
    'γεθ': (
      [
        ['Gate'],
      ],
      'Γέθ',
    ),
    'φινεεσ': (
      [
        ['Fineias'],
      ],
      'Φινεές',
    ),
    'ζεβεε': (
      [
        ['Zebá'],
      ],
      'Ζεβεέ',
    ),
    'κοιλαδι': (
      [
        ['vale'],
      ],
      'κοιλάς',
    ),
    'δαβιρ': (
      [
        ['Debir'],
      ],
      'Δαβίρ',
    ),
    'γλυπτον': (
      [
        ['escultura'],
      ],
      'γλυπτόν',
    ),
    'καλλοσ': (
      [
        ['beleza'],
      ],
      'κάλλος',
    ),
    'εσδρασ': (
      [
        ['Esdras'],
      ],
      'Ἔσδρας',
    ),
    'δεββωρα': (
      [
        ['Débora'],
      ],
      'Δεββώρα',
    ),
    'ραφαηλ': (
      [
        ['Rafael'],
      ],
      'Ῥαφαήλ',
    ),
    'ιαβισ': (
      [
        ['Jabes'],
      ],
      'Ἰάβις',
    ),
    'ιεζραελ': (
      [
        ['Jezreel'],
      ],
      'Ἰεζραέλ',
    ),
    'ενταυθα': (
      [
        ['ali'],
      ],
      'ἐνταῦθα',
    ),
    'ιουδιθ': (
      [
        ['Judite'],
      ],
      'Ἰουδίθ',
    ),
    'εξομολογεισθε': (
      [
        ['confessar'],
      ],
      'ἐξομολογέομαι',
    ),
    'επιτηδευματ': (
      [
        ['prática'],
      ],
      'ἐπιτήδευμα',
    ),
    'διεμετρησ': (
      [
        ['medir'],
      ],
      'διαμετρέω',
    ),
    'παραταξιν': (
      [
        ['batalha'],
      ],
      'παράταξις',
    ),
    'ιωαναν': (
      [
        ['Joanã'],
      ],
      'Ἰωανάν',
    ),
    'αμνων': (
      [
        ['Amnom'],
      ],
      'Ἀμνὼν',
    ),
    'φυλιστιιμ': (
      [
        ['filisteu'],
      ],
      'Φυλιστιίμ',
    ),
    'εφραθα': (
      [
        ['Efrata'],
      ],
      'Ἐφραθά',
    ),
    'μαρδοχαιοσ': (
      [
        ['Mordecai'],
      ],
      'Μαρδοχαῖος',
    ),
    'μαρδοχαιου': (
      [
        ['Mordecai'],
      ],
      'Μαρδοχαῖος',
    ),
    'ναβατ': (
      [
        ['Nebate'],
      ],
      'Ναβάτ',
    ),
    'ιιηλ': (
      [
        ['Jeiel'],
      ],
      'Ἰιήλ',
    ),
    'ελιαβ': (
      [
        ['Eliabe'],
      ],
      'Ἐλιάβ',
    ),
    'μεμφιβοσθε': (
      [
        ['Mefibosete'],
      ],
      'Μεμφιβοσθέ',
    ),
    'υποκατωθεν': (
      [
        ['abaixo'],
      ],
      'ὑποκάτωθεν',
    ),
    'βαιθλεεμ': (
      [
        ['Belém'],
      ],
      'Βαιθλεέμ',
    ),
    'σοκχωθ': (
      [
        ['Sucote'],
      ],
      'Σοκχώθ',
    ),
    'περικυκλω': (
      [
        ['ao redor'],
      ],
      'περικύκλῳ',
    ),
    'βοοσ': (
      [
        ['Boaz'],
      ],
      'Βοόζ',
    ),
    'μιχαια': (
      [
        ['Micaías'],
      ],
      'Μιχαίας',
    ),
    'μαχιρ': (
      [
        ['Maquir'],
      ],
      'Μαχείρ',
    ),
    'σαμαρειαν': (
      [
        ['Samaria'],
      ],
      'Σαμάρεια',
    ),
    'ακκαρων': (
      [
        ['Ecrom'],
      ],
      'Ἀκκαρών',
    ),
    'εξαραι': (
      [
        ['tirar'],
      ],
      'ἐξαίρω',
    ),
    'και': (
      [
        ['e'],
      ],
      'καί',
    ),
    'ασα': (
      [
        ['Asa'],
      ],
      'Ἀσά',
    ),
    'μανωε': (
      [
        ['Manoá'],
      ],
      'Μανωέ',
    ),
    'γααλ': (
      [
        ['Gaal'],
      ],
      'Γαάλ',
    ),
    'μισαηλ': (
      [
        ['Misael'],
      ],
      'Μισαήλ',
    ),
    'βαιθσαμυσ': (
      [
        ['Bete-Semes'],
      ],
      'Βαιθσαμύς',
    ),
    'βαρουχ': (
      [
        ['Baruque'],
      ],
      'Βαρούχ',
    ),
    'δρυμου': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'βααλιμ': (
      [
        ['Baal'],
      ],
      'Βάαλ',
    ),
    'εξελεξατο': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'κατοπισθεν': (
      [
        ['atrás'],
      ],
      'κατόπισθεν',
    ),
    'χουν': (
      [
        ['poeira'],
      ],
      'χοῦς',
    ),
    'λαχισ': (
      [
        ['Laquis'],
      ],
      'Λαχίς',
    ),
    'εξημαρτεν': (
      [
        ['pecar'],
      ],
      'ἐξαμαρτάνω',
    ),
    'παρεταξαντο': (
      [
        ['combater'],
      ],
      'παρατάσσομαι',
    ),
    'διερρηξεν': (
      [
        ['rasgar'],
      ],
      'διαρρήγνυμι',
    ),
    'σαρραν': (
      [
        ['Sara'],
      ],
      'Σάρρα',
    ),
    'απαντην': (
      [
        ['encontro'],
      ],
      'ἀπαντή',
    ),
    'παραταξεωσ': (
      [
        ['batalha'],
      ],
      'παράταξις',
    ),
    'βαναιασ': (
      [
        ['Benaia'],
      ],
      'Βαναίας',
    ),
    'θαιμαν': (
      [
        ['Temã'],
      ],
      'Θαιμάν',
    ),
    'βαβυλωνιασ': (
      [
        ['Babilônia'],
      ],
      'Βαβυλωνία',
    ),
    'βαασα': (
      [
        ['Baasa'],
      ],
      'Βαάσα',
    ),
    'ερει': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'δορυ': (
      [
        ['lança'],
      ],
      'δόρυ',
    ),
    'σασαβασαρ': (
      [
        ['Sesbazar'],
      ],
      'Σασαβασάρ',
    ),
    'ναδαβ': (
      [
        ['Nadabe'],
      ],
      'Ναδάβ',
    ),
    'αζαηλ': (
      [
        ['Hazael'],
      ],
      'Ἀζαήλ',
    ),
    'ολοκαυτωσεωσ': (
      [
        ['holocausto'],
      ],
      'ὁλοκαύτωσις',
    ),
    'οινοχοοσ': (
      [
        ['copeiro'],
      ],
      'οἰνοχόος',
    ),
    'οινοχοον': (
      [
        ['copeiro'],
      ],
      'οἰνοχόος',
    ),
    'οινοχοω': (
      [
        ['copeiro'],
      ],
      'οἰνοχόος',
    ),
    'θαρσισ': (
      [
        ['Tarsis'],
      ],
      'Θαρσίς',
    ),
    'εγλωμ': (
      [
        ['Eglom'],
      ],
      'Ἐγλώμ',
    ),
    'αλληλουσ': (
      [
        ['mútuo'],
      ],
      'ἀλλήλων',
    ),
    'φαρεσ': (
      [
        ['Perez'],
      ],
      'Φάρες',
    ),
    'ενδοξωσ': (
      [
        ['gloriosamente'],
      ],
      'ἐνδόξως',
    ),
    'σενναχηριμ': (
      [
        ['Senaqueribe'],
      ],
      'Σενναχηρίμ',
    ),
    'γλυπτα': (
      [
        ['escultura'],
      ],
      'γλυπτόν',
    ),
    'ανανια': (
      [
        ['Ananias'],
      ],
      'Ἀνανίας',
    ),
    'ρεμμων': (
      [
        ['Rimom'],
      ],
      'Ῥεμμών',
    ),
    'εικαδι': (
      [
        ['vigésimo'],
      ],
      'εἰκάς',
    ),
    'αμωσ': (
      [
        ['Amós'],
      ],
      'Ἀμώς',
    ),
    'παρεβαλ': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'παρεμβαλ': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'νωεμιν': (
      [
        ['Noemi'],
      ],
      'Νωεμίν',
    ),
    'προσταγμασ': (
      [
        ['decreto'],
      ],
      'πρόσταγμα',
    ),
    'σηλω': (
      [
        ['Siló'],
      ],
      'Σηλώ',
    ),
    'παραταξασθαι': (
      [
        ['combater'],
      ],
      'παρατάσσομαι',
    ),
    'εξωλεθρευσ': (
      [
        ['destruir'],
      ],
      'ἐξολοθρεύω',
    ),
    'αβισαλωμ': (
      [
        ['Absalão'],
      ],
      'Ἀβεσσαλώμ',
    ),
    'ωγ': (
      [
        ['Ogue'],
      ],
      'Ὤγ',
    ),
    'οζιηλ': (
      [
        ['Uziel'],
      ],
      'Ὀζιήλ',
    ),
    'εζεκιαν': (
      [
        ['Ezequias'],
      ],
      'Ἐζεκίας',
    ),
    'εζεκιασ': (
      [
        ['Ezequias'],
      ],
      'Ἐζεκίας',
    ),
    'αμβακουμ': (
      [
        ['Habacuque'],
      ],
      'Ἀμβακούμ',
    ),
    'τωβιθ': (
      [
        ['Tobit'],
      ],
      'Τωβίτ',
    ),
    'σελμανα': (
      [
        ['Salmana'],
      ],
      'Σαλμανᾶ',
    ),
    'ολοφερνου': (
      [
        ['Holofernes'],
      ],
      'Ὀλοφέρνης',
    ),
    'ολοφερνησ': (
      [
        ['Holofernes'],
      ],
      'Ὀλοφέρνης',
    ),
    'ωρ': (
      [
        ['Ur'],
      ],
      'Ὤρ',
    ),
    'ναβαλ': (
      [
        ['Nabal'],
      ],
      'Νάβαλ',
    ),
    'αδαρ': (
      [
        ['Adar'],
      ],
      'Ἀδάρ',
    ),
    'αδρααζαρ': (
      [
        ['Hadadezer'],
      ],
      'Ἀδρααζάρ',
    ),
    'αχια': (
      [
        ['Aías'],
      ],
      'Ἀχιά',
    ),
    'κενεζ': (
      [
        ['Quenaz'],
      ],
      'Κενέζ',
    ),
    'θαμναθα': (
      [
        ['Timna'],
      ],
      'Θαμναθά',
    ),
    'αχιτοφελ': (
      [
        ['Aitofel'],
      ],
      'Ἀχιτόφελ',
    ),
    'αροηρ': (
      [
        ['Aroer'],
      ],
      'Ἀροήρ',
    ),
    'ιαβιν': (
      [
        ['Jabim'],
      ],
      'Ἰαβίν',
    ),
    'μακκαβαι': (
      [
        ['macabeu'],
      ],
      'Μακκαβαῖος',
    ),
    'βαιτυλουα': (
      [
        ['Betúlia'],
      ],
      'Βαιτυλουά',
    ),
    'ιεφοννη': (
      [
        ['Jefoné'],
      ],
      'Ἰεφοννῆ',
    ),
    'γαλγαλα': (
      [
        ['Gálgala'],
      ],
      'Γάλγαλα',
    ),
    'ναβουθαι': (
      [
        ['Nabote'],
      ],
      'Ναβουθαί',
    ),
    'θαβωρ': (
      [
        ['Tabor'],
      ],
      'Θαβώρ',
    ),
    'ιωσεδεκ': (
      [
        ['Josedeque'],
      ],
      'Ἰωσεδέκ',
    ),
    'σατραπ': (
      [
        ['sátrapa'],
      ],
      'σατράπης',
    ),
    'ζεβουλ': (
      [
        ['Zebul'],
      ],
      'Ζεβούλ',
    ),
    'σεδεκιασ': (
      [
        ['Zedequias'],
      ],
      'Σεδεκίας',
    ),
    'σεδεκια': (
      [
        ['Zedequias'],
      ],
      'Σεδεκίας',
    ),
    'ιαηλ': (
      [
        ['Jael'],
      ],
      'Ἰαήλ',
    ),
    'χωρηβ': (
      [
        ['Horebe'],
      ],
      'Χωρήβ',
    ),
    'ιαιρ': (
      [
        ['Jair'],
      ],
      'Ἰαΐρ',
    ),
    'ζαμβρι': (
      [
        ['Zinri'],
      ],
      'Ζαμβρί',
    ),
    'ιωαχασ': (
      [
        ['Jeoacaz'],
      ],
      'Ἰωαχάς',
    ),
    'ασαηλ': (
      [
        ['Asael'],
      ],
      'Ἀσαήλ',
    ),
    'ελκανα': (
      [
        ['Elcana'],
      ],
      'Ἐλκανά',
    ),
    'καιν': (
      [
        ['Caim'],
      ],
      'Κάιν',
    ),
    'αιμαν': (
      [
        ['Hemã'],
      ],
      'Αἱμάν',
    ),
    'νηρ': (
      [
        ['Ner'],
      ],
      'Νήρ',
    ),
    'μελχολ': (
      [
        ['Mical'],
      ],
      'Μελιχώλ',
    ),
    'ουριασ': (
      [
        ['Urias'],
      ],
      'Οὐρίας',
    ),
    'σαλωμων': (
      [
        ['Salomão'],
      ],
      'Σολομών',
    ),
    'γαζερ': (
      [
        ['Gezer'],
      ],
      'Γαζέρ',
    ),
    'γοθονιηλ': (
      [
        ['Otniel'],
      ],
      'Γοθονιήλ',
    ),
    'εσθαολ': (
      [
        ['Estaol'],
      ],
      'Ἐσθαόλ',
    ),
    'εφρων': (
      [
        ['Efrom'],
      ],
      'Ἐφρών',
    ),
    'πτολεμαι': (
      [
        ['Ptolomeu'],
      ],
      'Πτολεμαῖος',
    ),
    'ιοθορ': (
      [
        ['Jetro'],
      ],
      'Ἰοθόρ',
    ),
    'γοδολιαν': (
      [
        ['Gedalias'],
      ],
      'Γοδολίας',
    ),
    'γοδολιασ': (
      [
        ['Gedalias'],
      ],
      'Γοδολίας',
    ),
    'σταθμοσ': (
      [
        ['balança'],
      ],
      'σταθμός',
    ),
    'σταθμον': (
      [
        ['balança'],
      ],
      'σταθμός',
    ),
    'επηγαγεσ': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'ενεπυρισεν': (
      [
        ['queimar'],
      ],
      'ἐμπυρίζω',
    ),
    'απωλοντο': (
      [
        ['perecer'],
      ],
      'ἀπόλλυμι',
    ),
    'αινετοσ': (
      [
        ['louvável'],
      ],
      'αἰνετός',
    ),
    'αδωνιασ': (
      [
        ['Adonias'],
      ],
      'Ἀδωνίας',
    ),
    'γενηματων': (
      [
        ['fruto'],
      ],
      'γέννημα',
    ),
    'γενηματα': (
      [
        ['fruto'],
      ],
      'γέννημα',
    ),
    'απωκισεν': (
      [
        ['exilar'],
      ],
      'ἀποικίζω',
    ),
    'επεσκεψατο': (
      [
        ['visitar'],
      ],
      'ἐπισκέπτομαι',
    ),
    'παρεξ': (
      [
        ['exceto'],
      ],
      'πάρεξ',
    ),
    'εξανεστη': (
      [
        ['levantar'],
      ],
      'ἐξανίστημι',
    ),
    'ανηγαγεν': (
      [
        ['conduzir'],
      ],
      'ἀνάγω',
    ),
    'θημαρ': (
      [
        ['Tamar'],
      ],
      'Θημάρ',
    ),
    'ιωναδαβ': (
      [
        ['Jonadabe'],
      ],
      'Ἰωναδάβ',
    ),
    'ελιφασ': (
      [
        ['Elifaz'],
      ],
      'Ἐλιφάς',
    ),
    'ποκον': (
      [
        ['velo'],
      ],
      'πόκος',
    ),
    'σιβα': (
      [
        ['Ziba'],
      ],
      'Σιβά',
    ),
    'ακουσιωσ': (
      [
        ['involuntariamente'],
      ],
      'ἀκουσίως',
    ),
    'καλλουσ': (
      [
        ['beleza'],
      ],
      'κάλλος',
    ),
    'καλλει': (
      [
        ['beleza'],
      ],
      'κάλλος',
    ),
    'λιβανω': (
      [
        ['Líbano'],
      ],
      'Λίβανος',
    ),
    'οχοζιασ': (
      [
        ['Ocazias'],
      ],
      'Ὀχοζίας',
    ),
    'ερω': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'αρταξερξου': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'αχιτωβ': (
      [
        ['Aitube'],
      ],
      'Ἀχιτώβ',
    ),
    'καριαθιαριμ': (
      [
        ['Quiriate-Jearim'],
      ],
      'Καριαθιαρίμ',
    ),
    'αναβασεωσ': (
      [
        ['subida'],
      ],
      'ἀνάβασις',
    ),
    'χαμ': (
      [
        ['Cam'],
      ],
      'Χάμ',
    ),
    'γιγαντων': (
      [
        ['gigante'],
      ],
      'γίγας',
    ),
    'γιγαντεσ': (
      [
        ['gigante'],
      ],
      'γίγας',
    ),
    'χαβερ': (
      [
        ['Héber'],
      ],
      'Χαβέρ',
    ),
    'ιεβουσαιον': (
      [
        ['jebuseu'],
      ],
      'Ἰεβουσαῖος',
    ),
    'κεδρουσ': (
      [
        ['cedro'],
      ],
      'κέδρος',
    ),
    'χωνευτον': (
      [
        ['fundido'],
      ],
      'χωνευτός',
    ),
    'προσχεσ': (
      [
        ['advertir'],
      ],
      'προσέχω',
    ),
    'ειπασ': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'ειπησ': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'οιμμοι': (
      [
        ['ai'],
      ],
      'οἴμμοι',
    ),
    'αμασιασ': (
      [
        ['Amazias'],
      ],
      'Ἀμασίας',
    ),
    'καταβηθι': (
      [
        ['descer'],
      ],
      'καταβαίνω',
    ),
    'ολοκαυτωσεισ': (
      [
        ['holocausto'],
      ],
      'ὁλοκαύτωσις',
    ),
    'γνουσ': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'διελευσεται': (
      [
        ['atravessar'],
      ],
      'διέρχομαι',
    ),
    'καταφυγη': (
      [
        ['refúgio'],
      ],
      'καταφυγή',
    ),
    'κοιλαδα': (
      [
        ['vale'],
      ],
      'κοιλάς',
    ),
    'αντιγραφον': (
      [
        ['cópia'],
      ],
      'ἀντίγραφον',
    ),
    'αδελφιδοσ': (
      [
        ['amado'],
      ],
      'ἀδελφιδός',
    ),
    'αγιασματοσ': (
      [
        ['santuário'],
      ],
      'ἁγίασμα',
    ),
    'λοιπα': (
      [
        ['restante'],
      ],
      'λοιπός',
    ),
    'αποστρεψησ': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'χερουβ': (
      [
        ['querubim'],
      ],
      'χερουβίμ',
    ),
    'παρενεβαλ': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'ουτω': (
      [
        ['assim'],
      ],
      'οὕτως',
    ),
    'ιθαμαρ': (
      [
        ['Itamar'],
      ],
      'Ἰθαμάρ',
    ),
    'ιεζαβελ': (
      [
        ['Jezabel'],
      ],
      'Ἰεζάβελ',
    ),
    'ενενηκοντα': (
      [
        ['noventa'],
      ],
      'ἐνενήκοντα',
    ),
    'εξηνεγκεν': (
      [
        ['trazer'],
      ],
      'ἐκφέρω',
    ),
    'τι': (
      [
        ['algo'],
      ],
      'τίς',
    ),
    'τισ': (
      [
        ['alguém'],
      ],
      'τίς',
    ),
    'τινεσ': (
      [
        ['alguns'],
      ],
      'τίς',
    ),
    'τινα': (
      [
        ['algum'],
      ],
      'τίς',
    ),
    'τινοσ': (
      [
        ['alguém'],
      ],
      'τίς',
    ),
    'σικιμ': (
      [
        ['siquemita'],
      ],
      'Σικιμῖται',
    ),
    'σικιμα': (
      [
        ['Siquém'],
      ],
      'Σίκιμα',
    ),
    'σηλωμ': (
      [
        ['Siló'],
      ],
      'Σηλώ',
    ),
    'ασωρ': (
      [
        ['Hazor'],
      ],
      'Ἀσώρ',
    ),
    'εξωλεθρευθησεται': (
      [
        ['destruir'],
      ],
      'ἐξολοθρεύω',
    ),
    'προκατελαβετο': (
      [
        ['antecipar'],
      ],
      'προκαταλαμβάνω',
    ),
    'προκατελαβοντο': (
      [
        ['antecipar'],
      ],
      'προκαταλαμβάνω',
    ),
    'εξοδιον': (
      [
        ['partida'],
      ],
      'ἐξόδιον',
    ),
    'βαιθωρων': (
      [
        ['Bete-Horom'],
      ],
      'Βαιθωρών',
    ),
    'κεκλωσμενησ': (
      [
        ['fechada'],
      ],
      'κλείω',
    ),
    'κριω': (
      [
        ['carneiro'],
        ['aríete'],
      ],
      'κριός',
    ),
    'ορισμον': (
      [
        ['definição'],
      ],
      'ὁρισμός',
    ),
    'εκατοστου': (
      [
        ['centésimo'],
      ],
      'ἑκατοστός',
    ),
    'γαμβροσ': (
      [
        ['genro'],
      ],
      'γαμβρός',
    ),
    'στηλασ': (
      [
        ['coluna'],
      ],
      'στήλη',
    ),
    'στηλην': (
      [
        ['coluna'],
      ],
      'στήλη',
    ),
    'διεβη': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'κεδρων': (
      [
        ['Cedrom'],
      ],
      'Κέδρων',
    ),
    'χελκιου': (
      [
        ['Helcias'],
      ],
      'Χελκίας',
    ),
    'χελκιασ': (
      [
        ['Helcias'],
      ],
      'Χελκίας',
    ),
    'απεδρα': (
      [
        ['fugir'],
      ],
      'ἀποδιδράσκω',
    ),
    'εγκατελιπον': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'επαγω': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'παρεταξατο': (
      [
        ['combater'],
      ],
      'παρατάσσομαι',
    ),
    'ιδουμαιαν': (
      [
        ['Idumeia'],
      ],
      'Ἰδουμαία',
    ),
    'νομιμον': (
      [
        ['legal'],
      ],
      'νόμιμος',
    ),
    'νομιμα': (
      [
        ['legal'],
      ],
      'νόμιμος',
    ),
    'διαβηματα': (
      [
        ['passo'],
      ],
      'διάβημα',
    ),
    'αμβρι': (
      [
        ['Onri'],
      ],
      'Ἀμβρί',
    ),
    'αρθασασθα': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'ενδελεχωσ': (
      [
        ['continuamente'],
      ],
      'ἐνδελεχῶς',
    ),
    'οδολλαμ': (
      [
        ['Adulão'],
      ],
      'Ὀδολλἀμ',
    ),
    'διεσωθη': (
      [
        ['salvar'],
      ],
      'διασώζω',
    ),
    'ναιμαν': (
      [
        ['Naamã'],
      ],
      'Ναιμάν',
    ),
    'ρηχαβ': (
      [
        ['Recabe'],
      ],
      'Ῥηχάβ',
    ),
    'αφηγουμενοσ': (
      [
        ['narrar'],
      ],
      'ἀφηγέομαι',
    ),
    'ιωβαβ': (
      [
        ['Jobabe'],
      ],
      'Ἰωβάβ',
    ),
    'εχθεσ': (
      [
        ['ontem'],
      ],
      'ἐχθές',
    ),
    'εμμωρ': (
      [
        ['Emor'],
      ],
      'Ἐμμώρ',
    ),
    'ελισαμα': (
      [
        ['Elisama'],
      ],
      'Ἐλισαμά',
    ),
    'αχιμαασ': (
      [
        ['Aimaás'],
      ],
      'Ἀχιμάας',
    ),
    'εφουδ': (
      [
        ['éfode'],
      ],
      'ἐφούδ',
    ),
    'αχιωρ': (
      [
        ['Aquir'],
      ],
      'Ἀχιώρ',
    ),
    'ευγε': (
      [
        ['bem'],
      ],
      'εὖγε',
    ),
    'γαλγαλ': (
      [
        ['Gálgala'],
      ],
      'Γάλγαλα',
    ),
    'αερμων': (
      [
        ['Hermom'],
      ],
      'Ἀερμών',
    ),
    'γιεζι': (
      [
        ['Giezi'],
      ],
      'Γιεζί',
    ),
    'βαανα': (
      [
        ['Baaná'],
      ],
      'Βαανά',
    ),
    'ανταποδωσω': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'ανταποδωσει': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'στιχοσ': (
      [
        ['linha'],
      ],
      'στίχος',
    ),
    'αμναδασ': (
      [
        ['cordeira'],
      ],
      'ἀμνάς',
    ),
    'οζα': (
      [
        ['Uzá'],
      ],
      'Ὀζᾶ',
    ),
    'λουζα': (
      [
        ['Luz'],
      ],
      'Λουζᾶ',
    ),
    'κινυραισ': (
      [
        ['lira'],
      ],
      'κινύρα',
    ),
    'αναθωθ': (
      [
        ['Anatote'],
      ],
      'Ἀναθώθ',
    ),
    'σιν': (
      [
        ['Sim'],
      ],
      'Σίν',
    ),
    'ηλλοιωθη': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'φερεζαιον': (
      [
        ['ferezeu'],
      ],
      'Φερεζαῖος',
    ),
    'χετταιου': (
      [
        ['heteu'],
      ],
      'Χετταῖος',
    ),
    'σταθμω': (
      [
        ['balança'],
      ],
      'σταθμός',
    ),
    'δρυμω': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'αμεσσα': (
      [
        ['Amasai'],
      ],
      'Ἀμεσσαϊ',
    ),
    'ραμωθ': (
      [
        ['Ramote'],
      ],
      'Ῥαμώθ',
    ),
    'αβιγαια': (
      [
        ['Abigail'],
      ],
      'Ἀβίγαια',
    ),
    'πασσαλον': (
      [
        ['estaca'],
      ],
      'πάσσαλος',
    ),
    'χρισεωσ': (
      [
        ['juízo'],
      ],
      'χρίσις',
    ),
    'αραβα': (
      [
        ['Araba'],
      ],
      'Ἀραβᾶ',
    ),
    'ακραν': (
      [
        ['ponta'],
      ],
      'ἄκρα',
    ),
    'βαναια': (
      [
        ['Benaia'],
      ],
      'Βαναίας',
    ),
    'επηγαγεν': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'ιεβουσ': (
      [
        ['Jebus'],
      ],
      'Ἰεβούς',
    ),
    'επιθησεισ': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'εννακοσια': (
      [
        ['novecentos'],
      ],
      'ἐννακόσιοι',
    ),
    'θεραφιν': (
      [
        ['terafim'],
      ],
      'θεραφίν',
    ),
    'εσδρα': (
      [
        ['Esdras'],
      ],
      'Ἔσδρας',
    ),
    'ωρηβ': (
      [
        ['Orebe'],
      ],
      'Ὤρήβ',
    ),
    'χουσ': (
      [
        ['Cuxe'],
      ],
      'Χοὺς',
    ),
    'τρυφων': (
      [
        ['Trifão'],
      ],
      'Τρύφων',
    ),
    'ονιαν': (
      [
        ['Onias'],
      ],
      'Ὀνίας',
    ),
    'ζηβ': (
      [
        ['Zeebe'],
      ],
      'Ζήβ',
    ),
    'επωμιδοσ': (
      [
        ['ombreira'],
      ],
      'ἐπωμὶς',
    ),
    'θυρωματα': (
      [
        ['porta'],
      ],
      'θύρωμα',
    ),
    'αποθανετω': (
      [
        ['morrer'],
      ],
      'ἀποθνῄσκω',
    ),
    'σουσακιμ': (
      [
        ['Sisaque'],
      ],
      'Σουσακίμ',
    ),
    'ημαθ': (
      [
        ['Hamate'],
      ],
      'Ἁμάθ',
    ),
    'αιμαθ': (
      [
        ['Hamate'],
      ],
      'Ἁμάθ',
    ),
    'κιναιου': (
      [
        ['queneu'],
      ],
      'Κιναῖος',
    ),
    'ασκαλωνα': (
      [
        ['Ascalom'],
      ],
      'Ἀσκαλών',
    ),
    'νεχαω': (
      [
        ['Necao'],
      ],
      'Νεχαώ',
    ),
    'ενθυμηματα': (
      [
        ['pensamento'],
      ],
      'ἐνθύμημα',
    ),
    'αρμαθαιμ': (
      [
        ['Ramataim'],
      ],
      'Ἀρμαθαίμ',
    ),
    'εγενου': (
      [
        ['acontecer'],
      ],
      'γίνομαι',
    ),
    'ιαιριμ': (
      [
        ['Jearim'],
      ],
      'Ἰαρείμ',
    ),
    'ναασ': (
      [
        ['Naás'],
      ],
      'Ναάς',
    ),
    'γαβαηλω': (
      [
        ['Gabriel'],
      ],
      'Γαβαήλ',
    ),
    'γαβαηλ': (
      [
        ['Gabriel'],
      ],
      'Γαβαήλ',
    ),
    'βαθουηλ': (
      [
        ['Betuel'],
      ],
      'Βαθουήλ',
    ),
    'μαρδοχαιον': (
      [
        ['Mordecai'],
      ],
      'Μαρδοχαῖος',
    ),
    'αρφαξαδ': (
      [
        ['Arfaxade'],
      ],
      'Ἀρφαξάδ',
    ),
    'επιτηδευμασιν': (
      [
        ['prática'],
      ],
      'ἐπιτήδευμα',
    ),
    'αβδεδομ': (
      [
        ['Obede-Edom'],
      ],
      'Ἀβδεδόμ',
    ),
    'αχιαχαροσ': (
      [
        ['Aicar'],
      ],
      'Ἀχίαχαρος',
    ),
    'διενοηθην': (
      [
        ['pensar'],
      ],
      'διανοέομαι',
    ),
    'σαλπααδ': (
      [
        ['Salfaade'],
      ],
      'Σαλπαάδ',
    ),
    'κηδαρ': (
      [
        ['Quedar'],
      ],
      'Κηδάρ',
    ),
    'κατελαβοντο': (
      [
        ['ocupar'],
      ],
      'καταλαμβάνω',
    ),
    'ναβλαισ': (
      [
        ['lira'],
      ],
      'νάβλα',
    ),
    'σικιμων': (
      [
        ['siquemita'],
      ],
      'Σικιμῖται',
    ),
    'εξολεθρευθησεται': (
      [
        ['destruir'],
      ],
      'ἐξολοθρεύω',
    ),
    'εγκαταλιπησ': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'επαξω': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'αρταξασθα': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'ανταπεδωκεν': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'αμεσσαι': (
      [
        ['Amasai'],
      ],
      'Ἀμεσσαϊ',
    ),
    'επωμιδα': (
      [
        ['ombreira'],
      ],
      'ἐπωμὶς',
    ),
    'ιαρειμ': (
      [
        ['Jearim'],
      ],
      'Ἰαρείμ',
    ),
    'διανοηθην': (
      [
        ['pensar'],
      ],
      'διανοέομαι',
    ),
    'γεδσων': (
      [
        ['Gedeão'],
      ],
      'Γεδών',
    ),
    'σαραα': (
      [
        ['Sara'],
      ],
      'Σαραά',
    ),
    'αναπεποιημενησ': (
      [
        ['renovada'],
      ],
      'ἀναπεποιημένος',
    ),
    'μεχωνωθ': (
      [
        ['Meconotai'],
      ],
      'Μεχωνὼθ',
    ),
    'μοολι': (
      [
        ['Maoli'],
      ],
      'Μοολί',
    ),
    'λευκωματα': (
      [
        ['brancura'],
      ],
      'λεύκωμα',
    ),
    'ιεθερ': (
      [
        ['Jete'],
      ],
      'Ἰεθέρ',
    ),
    'ραγοισ': (
      [
        ['Raguel'],
      ],
      'Ῥαγουήλ',
    ),
    'νεικοσ': (
      [
        ['conflito'],
      ],
      'νεῖκος',
    ),
    'εισεπορευοντο': (
      [
        ['entrar'],
      ],
      'εἰσπορεύομαι',
    ),
    'γαδδι': (
      [
        ['Gadi'],
      ],
      'Γαδδί',
    ),
    'σουρ': (
      [
        ['Sur'],
      ],
      'Σούρ',
    ),
    'θυισκην': (
      [
        ['cabana'],
      ],
      'θυΐσκη',
    ),
    'σαλμανα': (
      [
        ['Salmana'],
      ],
      'Σαλμανᾶ',
    ),
    'αραδ': (
      [
        ['Arade'],
      ],
      'Ἀράδ',
    ),
    'ελιακειμ': (
      [
        ['Eliaquim'],
      ],
      'Ἐλιακείμ',
    ),
    'απελευσεται': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'μεσουλαμ': (
      [
        ['Mesulão'],
      ],
      'Μεσουλάμ',
    ),
    'ιωβηλ': (
      [
        ['jubileu'],
      ],
      'Ἰωβήλ',
    ),
    'εξεκκλησιασεν': (
      [
        ['reunir'],
      ],
      'ἐκκλησιάζω',
    ),
    'ιαφεθ': (
      [
        ['Jafé'],
      ],
      'Ἰάφεθ',
    ),
    'αιθιοπιασ': (
      [
        ['Etiópia'],
      ],
      'Αἰθιοπία',
    ),
    'σαραιασ': (
      [
        ['Seraías'],
      ],
      'Σαραίας',
    ),
    'αργυραν': (
      [
        ['prata'],
      ],
      'ἀργυροῦς',
    ),
    'οκτωκαιδεκα': (
      [
        ['dezoito'],
      ],
      'ὀκτωκαίδεκα',
    ),
    'ξηρασια': (
      [
        ['seca'],
      ],
      'ξηρασία',
    ),
    'παραταξει': (
      [
        ['batalha'],
      ],
      'παράταξις',
    ),
    'πλεονακισ': (
      [
        ['repetidamente'],
      ],
      'πλεονάκις',
    ),
    'βαιθσαν': (
      [
        ['Bete-Sã'],
      ],
      'Βαιθσάν',
    ),
    'κεδεσ': (
      [
        ['Quedes'],
      ],
      'Κέδες',
    ),
    'λεβητα': (
      [
        ['caldeirão'],
      ],
      'λέβης',
    ),
    'σεκελακ': (
      [
        ['Ziclague'],
      ],
      'Σεκελάκ',
    ),
    'σκηπτρα': (
      [
        ['cetro'],
      ],
      'σκῆπτρον',
    ),
    'σκηπτρον': (
      [
        ['cetro'],
      ],
      'σκῆπτρον',
    ),
    'ναγεβ': (
      [
        ['Neguebe'],
      ],
      'Νάγεβ',
    ),
    'αδωνιβεζεκ': (
      [
        ['Adoni-Bezeque'],
      ],
      'Ἀδωνιβεζέκ',
    ),
    'απηγαγεν': (
      [
        ['levar'],
      ],
      'ἀπάγω',
    ),
    'αναστη': (
      [
        ['levantar'],
      ],
      'ἀνίστημι',
    ),
    'αισχυνθητωσαν': (
      [
        ['envergonhar'],
      ],
      'αἰσχύνω',
    ),
    'γενναιωσ': (
      [
        ['corajosamente'],
      ],
      'γενναῖος',
    ),
    'βακχιδησ': (
      [
        ['Báquides'],
      ],
      'Βακχίδης',
    ),
    'βακχιδην': (
      [
        ['Báquides'],
      ],
      'Βακχίδης',
    ),
    'μααχα': (
      [
        ['Maaca'],
      ],
      'Μααχά',
    ),
    'αριηλ': (
      [
        ['Ariel'],
      ],
      'Ἀριήλ',
    ),
    'παραδωσ': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'αβιρων': (
      [
        ['Abirão'],
      ],
      'Ἀβιρών',
    ),
    'σαδδουκ': (
      [
        ['Sadoc'],
      ],
      'Σαδδούκ',
    ),
    'εβδομαδασ': (
      [
        ['semana'],
      ],
      'ἑβδομάς',
    ),
    'εβδομαδων': (
      [
        ['semana'],
      ],
      'ἑβδομάς',
    ),
    'εμπεσειται': (
      [
        ['cair'],
      ],
      'ἐμπίπτω',
    ),
    'ενδον': (
      [
        ['dentro'],
      ],
      'ἔνδον',
    ),
    'οστρακον': (
      [
        ['caco'],
      ],
      'ὄστρακον',
    ),
    'εθθι': (
      [
        ['Itai'],
      ],
      'Ἐθθί',
    ),
    'εξομολογησασθωσαν': (
      [
        ['confessar'],
      ],
      'ἐξομολογέομαι',
    ),
    'γνωτωσαν': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'αρραν': (
      [
        ['Harã'],
      ],
      'Ἀρρᾶν',
    ),
    'σεδεκιου': (
      [
        ['Zedequias'],
      ],
      'Σεδεκίας',
    ),
    'οζι': (
      [
        ['Uzi'],
      ],
      'Ὀζί',
    ),
    'αριωχ': (
      [
        ['Arioque'],
      ],
      'Ἀριώχ',
    ),
    'εκβατανοισ': (
      [
        ['Ecbátana'],
      ],
      'Ἐκβάτανα',
    ),
    'ασταρωθ': (
      [
        ['Astarote'],
      ],
      'Ἀσταρώθ',
    ),
    'φαραν': (
      [
        ['Parã'],
      ],
      'Φαράν',
    ),
    'ισσααρ': (
      [
        ['Isar'],
      ],
      'Ἰσσαάρ',
    ),
    'χαρτιον': (
      [
        ['papel'],
      ],
      'χαρτίον',
    ),
    'συμμαχιαν': (
      [
        ['aliança'],
      ],
      'συμμαχία',
    ),
    'ησαιαν': (
      [
        ['Isaías'],
      ],
      'Ἠσαΐας',
    ),
    'χετ': (
      [
        ['Hete'],
      ],
      'Χέτ',
    ),
    'αβδιου': (
      [
        ['Obdias'],
      ],
      'Ἀβδίας',
    ),
    'βεωρ': (
      [
        ['Beor'],
      ],
      'Βεώρ',
    ),
    'ιδιθων': (
      [
        ['Jedutum'],
      ],
      'Ἰδιθών',
    ),
    'ανεβοησαν': (
      [
        ['clamar'],
      ],
      'ἀναβοάω',
    ),
    'αρταξερξησ': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'αναβατην': (
      [
        ['cavaleiro'],
      ],
      'ἀναβάτης',
    ),
    'χετταιον': (
      [
        ['heteu'],
      ],
      'Χετταῖος',
    ),
    'φογωρ': (
      [
        ['Peor'],
      ],
      'Φογώρ',
    ),
    'γλυπτοισ': (
      [
        ['escultura'],
      ],
      'γλυπτόν',
    ),
    'κτησεωσ': (
      [
        ['possessão'],
      ],
      'κτῆσις',
    ),
    'ρομελιου': (
      [
        ['Remalias'],
      ],
      'Ῥομελίας',
    ),
    'φακεε': (
      [
        ['Peca'],
      ],
      'Φακεέ',
    ),
    'ιαβοκ': (
      [
        ['Jaboque'],
      ],
      'Ἰαβόκ',
    ),
    'ενεδυσατο': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'ναθινιμ': (
      [
        ['netineu'],
      ],
      'ναθινίμ',
    ),
    'γοθολια': (
      [
        ['Gotolias'],
      ],
      'Γοθολία',
    ),
    'μιτραν': (
      [
        ['mitra'],
      ],
      'μίτρα',
    ),
    'σηλων': (
      [
        ['Siló'],
      ],
      'Σηλώ',
    ),
    'βερζελλι': (
      [
        ['Barzilai'],
      ],
      'Βερζελλαί',
    ),
    'μαασαιου': (
      [
        ['Maaseias'],
      ],
      'Μαασαίας',
    ),
    'βαναιου': (
      [
        ['Benaia'],
      ],
      'Βαναίας',
    ),
    'παρεπικραναν': (
      [
        ['provocar'],
      ],
      'παραπικραίνω',
    ),
    'πρωιθεν': (
      [
        ['cedo'],
      ],
      'πρωίθεν',
    ),
    'δορατα': (
      [
        ['lança'],
      ],
      'δόρυ',
    ),
    'πολυανδριον': (
      [
        ['cemitério'],
      ],
      'πολυάνδριον',
    ),
    'αμβραμ': (
      [
        ['Abrão'],
      ],
      'Ἀμβράμ',
    ),
    'φρουραν': (
      [
        ['guarnição'],
      ],
      'φρουρά',
    ),
    'τυραννον': (
      [
        ['tirano'],
      ],
      'τύραννος',
    ),
    'αξιωμα': (
      [
        ['dignidade'],
      ],
      'ἀξίωμα',
    ),
    'αραβωθ': (
      [
        ['Araba'],
      ],
      'Ἀραβώθ',
    ),
    'αγγαιου': (
      [
        ['Ageu'],
      ],
      'Ἀγγαῖος',
    ),
    'σαναβαλλατ': (
      [
        ['Sambalate'],
      ],
      'Σαναβαλλάτ',
    ),
    'γεσεμ': (
      [
        ['Gesém'],
      ],
      'Γεσέμ',
    ),
    'επιθυμηματα': (
      [
        ['desejo'],
      ],
      'ἐπιθύμημα',
    ),
    'θυματα': (
      [
        ['vítima'],
      ],
      'θύμα',
    ),
    'δρυμον': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'ενθα': (
      [
        ['ali'],
      ],
      'ἔνθα',
    ),
    'ψαλτηριου': (
      [
        ['saltério'],
      ],
      'ψαλτήριον',
    ),
    'ηλα': (
      [
        ['Elá'],
      ],
      'Ἠλᾶ',
    ),
    'προσθειη': (
      [
        ['acrescentar'],
      ],
      'προστίθημι',
    ),
    'διαβασεισ': (
      [
        ['passagem'],
      ],
      'διάβασις',
    ),
    'εκατοστω': (
      [
        ['centésimo'],
      ],
      'ἑκατοστός',
    ),
    'εντιμωσ': (
      [
        ['honrosamente'],
      ],
      'ἔντιμος',
    ),
    'φυτον': (
      [
        ['planta'],
      ],
      'φυτόν',
    ),
    'βαμα': (
      [
        ['Bamá'],
      ],
      'Βαμᾶ',
    ),
    'αποθανουνται': (
      [
        ['morrer'],
      ],
      'ἀποθνῄσκω',
    ),
    'αχικαμ': (
      [
        ['Aicão'],
      ],
      'Ἀχικάμ',
    ),
    'καρμηλω': (
      [
        ['Carmelo'],
      ],
      'Κάρμηλος',
    ),
    'δεβλαθα': (
      [
        ['Deblata'],
      ],
      'Δεβλαθά',
    ),
    'κοινωσ': (
      [
        ['comumente'],
      ],
      'κοινός',
    ),
    'εδεσματα': (
      [
        ['alimento'],
      ],
      'ἔδεσμα',
    ),
    'χουσαρσαθαιμ': (
      [
        ['Cusã-Risataim'],
      ],
      'Χουσαρσαθαίμ',
    ),
    'αυναν': (
      [
        ['Onã'],
      ],
      'Αὐνάν',
    ),
    'παρην': (
      [
        ['estar presente'],
      ],
      'πάρειμι',
    ),
    'λαισ': (
      [
        ['Laís'],
      ],
      'Λαΐς',
    ),
    'μαμβρη': (
      [
        ['Manre'],
      ],
      'Μαμβρῆ',
    ),
    'αβιεζερ': (
      [
        ['Abiezer'],
      ],
      'Ἀβιεζέρ',
    ),
    'ερμων': (
      [
        ['Hermom'],
      ],
      'Ἑρμών',
    ),
    'κατωκισεν': (
      [
        ['habitar'],
      ],
      'κατοικίζω',
    ),
    'χρυσαι': (
      [
        ['dourado'],
      ],
      'χρυσοῦς',
    ),
    'ροαι': (
      [
        ['romã'],
      ],
      'ῥόα',
    ),
    'επρονομευσαν': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    'ενακειμ': (
      [
        ['enaquim'],
      ],
      'Ἐνακείμ',
    ),
    'μωδειν': (
      [
        ['Modim'],
      ],
      'Μωδεΐν',
    ),
    'δραγματα': (
      [
        ['feixe'],
      ],
      'δράγμα',
    ),
    'επελαθομην': (
      [
        ['esquecer'],
      ],
      'ἐπιλανθάνομαι',
    ),
    'ενδειαν': (
      [
        ['escassez'],
      ],
      'ἔνδεια',
    ),
    'πυρου': (
      [
        ['trigo'],
      ],
      'πυρός',
    ),
    'καδμιηλ': (
      [
        ['Cadmiel'],
      ],
      'Καδμιήλ',
    ),
    'αλληλουια': (
      [
        ['aleluia'],
      ],
      'ἀλληλουϊά',
    ),
    'μακηδα': (
      [
        ['Maquedá'],
      ],
      'Μακηδά',
    ),
    'περικαθιζω': (
      [
        ['cercar'],
      ],
      'περικαθίζω',
    ),
    'ραφαιν': (
      [
        ['refaim'],
      ],
      'Ῥαφαΐμ',
    ),
    'κατωθεν': (
      [
        ['abaixo'],
      ],
      'κάτωθεν',
    ),
    'χαλκαι': (
      [
        ['de bronze'],
      ],
      'χαλκοῦς',
    ),
    'εξαρω': (
      [
        ['tirar'],
      ],
      'ἐξαίρω',
    ),
    'αναβατασ': (
      [
        ['cavaleiro'],
      ],
      'ἀναβάτης',
    ),
    'δορατι': (
      [
        ['lança'],
      ],
      'δόρυ',
    ),
    'ανανιασ': (
      [
        ['Ananias'],
      ],
      'Ἀνανίας',
    ),
    'ενακιμ': (
      [
        ['enaquim'],
      ],
      'Ἐνακείμ',
    ),
    'παρεμβαλλω': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'ηραμ': (
      [
        ['Hirão'],
      ],
      'Ἡράμ',
    ),
    'τοι': (
      [
        ['te'],
      ],
      'τοί',
    ),
    'αγχιστευων': (
      [
        ['resgatar'],
      ],
      'ἀγχιστεύω',
    ),
    'αμαρια': (
      [
        ['amargura'],
      ],
      'ἁμαρία',
    ),
    'φασεχ': (
      [
        ['Páscoa'],
      ],
      'φάσεχ',
    ),
    'ελιακιμ': (
      [
        ['Eliaquim'],
      ],
      'Ἐλιακείμ',
    ),
    'σαραια': (
      [
        ['Seraías'],
      ],
      'Σαραίας',
    ),
    'αρσενοσ': (
      [
        ['macho'],
      ],
      'ἀρσενικός',
    ),
    'τειχηρεισ': (
      [
        ['amuralhado'],
      ],
      'τειχήρης',
    ),
    'λαισα': (
      [
        ['Laís'],
      ],
      'Λαΐς',
    ),
    'ηγαθυνθη': (
      [
        ['alegrar'],
      ],
      'ἀγαθύνω',
    ),
    'φαρα': (
      [
        ['Parã'],
      ],
      'Φαρά',
    ),
    'αγαθυνω': (
      [
        ['alegrar'],
      ],
      'ἀγαθύνω',
    ),
    'εισηκουσατε': (
      [
        ['ouvir'],
      ],
      'εἰσακούω',
    ),
    'εισηκουσαν': (
      [
        ['ouvir'],
      ],
      'εἰσακούω',
    ),
    'λιβυεσ': (
      [
        ['líbio'],
      ],
      'Λίβυς',
    ),
    'ακουστον': (
      [
        ['audível'],
      ],
      'ἀκουστόν',
    ),
    'επανεστησαν': (
      [
        ['levantar'],
      ],
      'ἐπανίστημι',
    ),
    'ουριου': (
      [
        ['Urias'],
      ],
      'Οὐρίας',
    ),
    'συνθεσεωσ': (
      [
        ['composição'],
      ],
      'σύνθεσις',
    ),
    'εισηνεγκαν': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'δαθαν': (
      [
        ['Datã'],
      ],
      'Δαθάν',
    ),
    'νεεμιασ': (
      [
        ['Neemias'],
      ],
      'Νεεμίας',
    ),
    'ρεβεκκαν': (
      [
        ['Rebeca'],
      ],
      'Ῥεβέκκα',
    ),
    'ουριαν': (
      [
        ['Urias'],
      ],
      'Οὐρίας',
    ),
    'μοσολλαμ': (
      [
        ['Mesulão'],
      ],
      'Μοσολλάμ',
    ),
    'ενοικουντεσ': (
      [
        ['habitante'],
      ],
      'ἐνοικέω',
    ),
    'ιωναν': (
      [
        ['Jonã'],
      ],
      'Ἰωνᾶν',
    ),
    'επιδεκατα': (
      [
        ['dízimo'],
      ],
      'ἐπιδέκατον',
    ),
    'επιδεκατον': (
      [
        ['dízimo'],
      ],
      'ἐπιδέκατον',
    ),
    'τρυγητοσ': (
      [
        ['vindima'],
      ],
      'τρύγητος',
    ),
    'βεδεκ': (
      [
        ['reparo'],
      ],
      'βέδεκ',
    ),
    'οχοζια': (
      [
        ['Ocazias'],
      ],
      'Ὀχοζίας',
    ),
    'οχοζιου': (
      [
        ['Ocazias'],
      ],
      'Ὀχοζίας',
    ),
    'σωφαρ': (
      [
        ['Sofar'],
      ],
      'Σωφάρ',
    ),
    'σηγωρ': (
      [
        ['Zoar'],
      ],
      'Σηγώρ',
    ),
    'εξολεθρευθησονται': (
      [
        ['destruir'],
      ],
      'ἐξολοθρεύω',
    ),
    'ανεπηδησεν': (
      [
        ['saltar'],
      ],
      'ἀναπηδάω',
    ),
    'σαφατια': (
      [
        ['Safatia'],
      ],
      'Σαφατία',
    ),
    'μαρδοχαιω': (
      [
        ['Mordecai'],
      ],
      'Μαρδοχαῖος',
    ),
    'σαλουμ': (
      [
        ['Salum'],
      ],
      'Σαλούμ',
    ),
    'ζεχρι': (
      [
        ['Zecri'],
      ],
      'Ζεχρί',
    ),
    'ωχυρωσεν': (
      [
        ['fortificar'],
      ],
      'ὀχυρόω',
    ),
    'παραπαν': (
      [
        ['totalmente'],
      ],
      'παράπαν',
    ),
    'μαχεμασ': (
      [
        ['Macmas'],
      ],
      'Μαχεμάς',
    ),
    'ηνομησαμεν': (
      [
        ['pecar'],
      ],
      'ἀνομέω',
    ),
    'επταπλασιωσ': (
      [
        ['sete vezes'],
      ],
      'ἑπταπλασίως',
    ),
    'αζαριου': (
      [
        ['Azarias'],
      ],
      'Ἀζαρίας',
    ),
    'δαλιλα': (
      [
        ['Dalila'],
      ],
      'Δαλιλά',
    ),
    'εξαρουσιν': (
      [
        ['tirar'],
      ],
      'ἐξαίρω',
    ),
    'ιωσιαν': (
      [
        ['Josias'],
      ],
      'Ἰωσίας',
    ),
    'επλημμελησεν': (
      [
        ['errar'],
      ],
      'πλημμελέω',
    ),
    'ρανει': (
      [
        ['aspergir'],
      ],
      'ῥαίνω',
    ),
    'πασσαλουσ': (
      [
        ['estacas'],
      ],
      'πάσσαλος',
    ),
    'επεκαλεσαντο': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'επεκαλεσατο': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'χαμωσ': (
      [
        ['Camos'],
      ],
      'Χαμώς',
    ),
    'εξουδενωσασ': (
      [
        ['desprezar'],
      ],
      'ἐξουδενόω',
    ),
    'πρωτογενηματα': (
      [
        ['primícia'],
      ],
      'πρωτογέννημα',
    ),
    'πρωτογενηματων': (
      [
        ['primícia'],
      ],
      'πρωτογέννημα',
    ),
    'κατεχρυσωσεν': (
      [
        ['dourar'],
      ],
      'καταχρυσόω',
    ),
    'θωλα': (
      [
        ['Tolá'],
      ],
      'Θωλᾶ',
    ),
    'αναβασει': (
      [
        ['subida'],
      ],
      'ἀνάβασις',
    ),
    'αμητω': (
      [
        ['colheita'],
      ],
      'ἀμητός',
    ),
    'χαρμι': (
      [
        ['Carmi'],
      ],
      'Χαρμί',
    ),
    'απαγγειλητε': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'χλοησ': (
      [
        ['erva'],
      ],
      'χλόη',
    ),
    'αβιεσδρι': (
      [
        ['Abiezer'],
      ],
      'Ἀβιεζέρ',
    ),
    'αλωσεται': (
      [
        ['capturar'],
      ],
      'ἁλίσκομαι',
    ),
    'λειαν': (
      [
        ['Lia'],
      ],
      'Λεία',
    ),
    'βεσελεηλ': (
      [
        ['Bezalel'],
      ],
      'Βεσελεήλ',
    ),
    'ασιηλ': (
      [
        ['Asiel'],
      ],
      'Ἀσιήλ',
    ),
    'μοσοχ': (
      [
        ['Mesoque'],
      ],
      'Μοσόχ',
    ),
    'εφωδ': (
      [
        ['éfode'],
      ],
      'ἐφούδ',
    ),
    'παραταξισ': (
      [
        ['batalha'],
      ],
      'παράταξις',
    ),
    'φυλαγματα': (
      [
        ['observância'],
      ],
      'φύλαγμα',
    ),
    'εξεζητησεν': (
      [
        ['buscar'],
      ],
      'ἐκζητέω',
    ),
    'πολεμιοισ': (
      [
        ['inimigo'],
      ],
      'πολέμιος',
    ),
    'παρεδωκασ': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'θρασει': (
      [
        ['ousadia'],
      ],
      'θράσος',
    ),
    'επαοιδουσ': (
      [
        ['encantador'],
      ],
      'ἐπαοιδός',
    ),
    'επαοιδοι': (
      [
        ['encantador'],
      ],
      'ἐπαοιδός',
    ),
    'απαγγειλον': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'ανεσ': (
      [
        ['soltar'],
      ],
      'ἀνίημι',
    ),
    'αγαγ': (
      [
        ['Agague'],
      ],
      'Ἄγαγ',
    ),
    'γαμβρου': (
      [
        ['genro'],
      ],
      'γαμβρός',
    ),
    'πεντεκαιδεκα': (
      [
        ['quinze'],
      ],
      'πεντεκαίδεκα',
    ),
    'γελβουε': (
      [
        ['Gelboé'],
      ],
      'Γελβουέ',
    ),
    'επεθετο': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'αλλοιοι': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'απεστρεψασ': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'θυισκασ': (
      [
        ['cabana'],
      ],
      'θυΐσκη',
    ),
    'ραββαθ': (
      [
        ['Rabá'],
      ],
      'Ῥαββάθ',
    ),
    'σαλαμιηλ': (
      [
        ['Salamiel'],
      ],
      'Σαλαμιήλ',
    ),
    'εξαξω': (
      [
        ['tirar'],
      ],
      'ἐξάγω',
    ),
    'τινι': (
      [
        ['alguém'],
      ],
      'τίς',
    ),
    'περιεζωσμενοσ': (
      [
        ['cingido'],
      ],
      'περικεζώννυμι',
    ),
    'αζεκα': (
      [
        ['Azeque'],
      ],
      'Ἀζεκᾶ',
    ),
    'δαιδαν': (
      [
        ['Dedã'],
      ],
      'Δαιδάν',
    ),
    'εξομολογησιν': (
      [
        ['confissão'],
      ],
      'ἐξομολόγησις',
    ),
    'κεδρου': (
      [
        ['cedro'],
      ],
      'κέδρος',
    ),
    'αχαρ': (
      [
        ['Acar'],
      ],
      'Ἀχάρ',
    ),
    'αυτοθι': (
      [
        ['ali'],
      ],
      'αὐτόθι',
    ),
    'εξεγερθητι': (
      [
        ['despertar'],
      ],
      'ἐξεγείρω',
    ),
    'ζακχουρ': (
      [
        ['Zacur'],
      ],
      'Ζακχούρ',
    ),
    'αμιηλ': (
      [
        ['Amiel'],
      ],
      'Ἀμιήλ',
    ),
    'οστρακω': (
      [
        ['caco'],
      ],
      'ὄστρακον',
    ),
    'δρυοσ': (
      [
        ['carvalho'],
      ],
      'δρῦς',
    ),
    'γαριζιν': (
      [
        ['Gerizim'],
      ],
      'Γαριζίν',
    ),
    'ηρρωστησεν': (
      [
        ['adoecer'],
      ],
      'ἀρρωστέω',
    ),
    'ωλιγοψυχησεν': (
      [
        ['desanimar'],
      ],
      'ὀλιγοψυχέω',
    ),
    'ραψακησ': (
      [
        ['Rabsaqué'],
      ],
      'Ῥαψάκης',
    ),
    'δαιβων': (
      [
        ['Dibom'],
      ],
      'Δαιβών',
    ),
    'αποκαταστησαι': (
      [
        ['restaurar'],
      ],
      'ἀποκαθίστημι',
    ),
    'ειρηκασ': (
      [
        ['dizer'],
      ],
      'λέγω',
    ),
    'αιλειμ': (
      [
        ['Elim'],
      ],
      'Αἰλείμ',
    ),
    'υπερυψουμενοσ': (
      [
        ['exaltado'],
      ],
      'ὑπερυψόω',
    ),
    'αληθινωσ': (
      [
        ['verdadeiramente'],
      ],
      'ἀληθινός',
    ),
    'κατησχυνθη': (
      [
        ['envergonhar'],
      ],
      'αἰσχύνω',
    ),
    'τεσσαρακοστω': (
      [
        ['quadragésimo'],
      ],
      'τεσσαρακοστός',
    ),
    'οφερ': (
      [
        ['Ofir'],
      ],
      'Ὄφερ',
    ),
    'αυτοχθων': (
      [
        ['autóctone'],
      ],
      'αὐτόχθων',
    ),
    'τινασ': (
      [
        ['alguns'],
      ],
      'τίς',
    ),
    'βανι': (
      [
        ['Bani'],
      ],
      'Βανί',
    ),
    'εκκαιδεκα': (
      [
        ['dezesseis'],
      ],
      'ἑκκαίδεκα',
    ),
    'φασεκ': (
      [
        ['Páscoa'],
      ],
      'φάσεχ',
    ),
    'ψαλτωδοι': (
      [
        ['salmista'],
      ],
      'ψαλτῳδός',
    ),
    'ωχοντο': (
      [
        ['partir'],
      ],
      'ὄχομαι',
    ),
    'καριαθβααλ': (
      [
        ['Quiriate-Baale'],
      ],
      'Καριαθβαάλ',
    ),
    'δωθαιμ': (
      [
        ['Dotaim'],
      ],
      'Δωθαΐμ',
    ),
    'ησχυνθη': (
      [
        ['envergonhar'],
      ],
      'αἰσχύνω',
    ),
    'γεργεσαιον': (
      [
        ['gergeseu'],
      ],
      'Γεργεσαῖος',
    ),
    'ηδυσματα': (
      [
        ['manjar'],
      ],
      'ἡδύσμα',
    ),
    'ζωμον': (
      [
        ['caldo'],
      ],
      'ζωμός',
    ),
    'σωβαλ': (
      [
        ['Sobal'],
      ],
      'Σωβάλ',
    ),
    'γενηθητωσαν': (
      [
        ['acontecer'],
      ],
      'γίνομαι',
    ),
    'ωμοσασ': (
      [
        ['jurar'],
      ],
      'ὀμνύω',
    ),
    'υπερασπιει': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'βαιθσουραν': (
      [
        ['Bete-Zur'],
      ],
      'Βαιθσουρά',
    ),
    'φουα': (
      [
        ['Puá'],
      ],
      'Φουά',
    ),
    'κατωκισθησαν': (
      [
        ['habitar'],
      ],
      'κατοικίζω',
    ),
    'ψαλτηριω': (
      [
        ['saltério'],
      ],
      'ψαλτήριον',
    ),
    'αβεδ': (
      [
        ['Abede'],
      ],
      'Ἀβέδ',
    ),
    'παραδοθη': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'προσοψισ': (
      [
        ['aparência'],
      ],
      'πρόσοψις',
    ),
    'εχωνευσεν': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'ενεδυσεν': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'περιεκαθισεν': (
      [
        ['cercar'],
      ],
      'περικαθίζω',
    ),
    'αλληλοισ': (
      [
        ['mútuo'],
      ],
      'ἀλλήλων',
    ),
    // Lote LXX sem significado (16)
    'εγγιγνωσκω': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωσθη': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωσθην': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωσθησ': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνων': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωσ': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωσαν': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'εγνωτε': (
      [
        ['conhecer'],
      ],
      'ἐγγιγνώσκω',
    ),
    'σικλοσ': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλοι': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλον': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλου': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλουσ': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλων': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'σικλω': (
      [
        ['siclo'],
      ],
      'σίκλος',
    ),
    'στραφω': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'διεστραφησαν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'κατεστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'μετεστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'μετεστραφησαν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'συνεστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'συνεστραφην': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'συνεστραφησαν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'απεστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'απεστραφησαν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'απεστραφητε': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'αποστραφεν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'αποστραφηναι': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'αποστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'επεστραφη': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'επεστραφησαν': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'επιστραφητε': (
      [
        ['virar'],
      ],
      'στράφω',
    ),
    'δροσοσ': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'δροσοι': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'δροσον': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'δροσου': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'δροσουσ': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'δροσω': (
      [
        ['orvalho'],
      ],
      'δρόσος',
    ),
    'οχυροσ': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρα': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρουσ': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυροι': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρασ': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρον': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρων': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'οχυρω': (
      [
        ['fortificado'],
      ],
      'ὀχυρός',
    ),
    'ομοω': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσατω': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσαι': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσαντεσ': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσατε': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσω': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοση': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ομοσον': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ωμοσα': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ωμοσαν': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'ωμοσε': (
      [
        ['jurar'],
      ],
      'ὁμόω',
    ),
    'μοχλοσ': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'μοχλοι': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'μοχλουσ': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'μοχλον': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'μοχλων': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'μοχλω': (
      [
        ['alavanca'],
      ],
      'μοχλός',
    ),
    'πυρειοσ': (
      [
        ['ígneo'],
      ],
      'πύρειος',
    ),
    'πυρειου': (
      [
        ['ígneo'],
      ],
      'πύρειος',
    ),
    'πυρειων': (
      [
        ['ígneo'],
      ],
      'πύρειος',
    ),
    'πυρεια': (
      [
        ['ígneo'],
      ],
      'πύρειος',
    ),
    'πυρειον': (
      [
        ['ígneo'],
      ],
      'πύρειος',
    ),
    'συνθηκη': (
      [
        ['aliança'],
      ],
      'συνθήκη',
    ),
    'συνθηκασ': (
      [
        ['aliança'],
      ],
      'συνθήκη',
    ),
    'συνθηκην': (
      [
        ['aliança'],
      ],
      'συνθήκη',
    ),
    'συνθηκων': (
      [
        ['aliança'],
      ],
      'συνθήκη',
    ),
    'διανοεω': (
      [
        ['pensar'],
      ],
      'διανοέω',
    ),
    'διανοηθησεται': (
      [
        ['pensar'],
      ],
      'διανοέω',
    ),
    'διανοηθησονται': (
      [
        ['pensar'],
      ],
      'διανοέω',
    ),
    'αλκιμοσ': (
      [
        ['valente'],
      ],
      'ἄλκιμος',
    ),
    'αλκιμω': (
      [
        ['valente'],
      ],
      'ἄλκιμος',
    ),
    'αλκιμον': (
      [
        ['valente'],
      ],
      'ἄλκιμος',
    ),
    'τεινω': (
      [
        ['estender'],
      ],
      'τείνω',
    ),
    'τεινοντεσ': (
      [
        ['estender'],
      ],
      'τείνω',
    ),
    'τεινων': (
      [
        ['estender'],
      ],
      'τείνω',
    ),
    'εξετεινα': (
      [
        ['estender'],
      ],
      'τείνω',
    ),
    'εξετειναν': (
      [
        ['estender'],
      ],
      'τείνω',
    ),
    'φονευτησ': (
      [
        ['assassino'],
      ],
      'φονευτής',
    ),
    'φονευτην': (
      [
        ['assassino'],
      ],
      'φονευτής',
    ),
    'φονευτου': (
      [
        ['assassino'],
      ],
      'φονευτής',
    ),
    'φονευτη': (
      [
        ['assassino'],
      ],
      'φονευτής',
    ),
    'λουτηρ': (
      [
        ['bacia'],
      ],
      'λουτήρ',
    ),
    'λουτηρων': (
      [
        ['bacia'],
      ],
      'λουτήρ',
    ),
    'λουτηρα': (
      [
        ['bacia'],
      ],
      'λουτήρ',
    ),
    'λουτηρασ': (
      [
        ['bacia'],
      ],
      'λουτήρ',
    ),
    'λουτηρεσ': (
      [
        ['bacia'],
      ],
      'λουτήρ',
    ),
    'τυμπανοσ': (
      [
        ['tambor'],
      ],
      'τύμπανος',
    ),
    'τυμπανων': (
      [
        ['tambor'],
      ],
      'τύμπανος',
    ),
    'τυμπανω': (
      [
        ['tambor'],
      ],
      'τύμπανος',
    ),
    'τυμπανον': (
      [
        ['tambor'],
      ],
      'τύμπανος',
    ),
    'υποχειριοσ': (
      [
        ['submisso'],
      ],
      'ὑποχείριος',
    ),
    'υποχειριοι': (
      [
        ['submisso'],
      ],
      'ὑποχείριος',
    ),
    'υποχειριον': (
      [
        ['submisso'],
      ],
      'ὑποχείριος',
    ),
    'υποχειριουσ': (
      [
        ['submisso'],
      ],
      'ὑποχείριος',
    ),
    'μαρσιπποσ': (
      [
        ['bolsa'],
      ],
      'μάρσιππος',
    ),
    'μαρσιππον': (
      [
        ['bolsa'],
      ],
      'μάρσιππος',
    ),
    'μαρσιππου': (
      [
        ['bolsa'],
      ],
      'μάρσιππος',
    ),
    'μαρσιππουσ': (
      [
        ['bolsa'],
      ],
      'μάρσιππος',
    ),
    'μαρσιππω': (
      [
        ['bolsa'],
      ],
      'μάρσιππος',
    ),
    'εγκαινισμοσ': (
      [
        ['dedicação'],
      ],
      'ἐγκαινισμός',
    ),
    'εγκαινισμου': (
      [
        ['dedicação'],
      ],
      'ἐγκαινισμός',
    ),
    'εγκαινισμον': (
      [
        ['dedicação'],
      ],
      'ἐγκαινισμός',
    ),
    'πρησσω': (
      [
        ['incendiar'],
      ],
      'πρήσσω',
    ),
    'πρησθησεται': (
      [
        ['incendiar'],
      ],
      'πρήσσω',
    ),
    'ενεπρησεν': (
      [
        ['incendiar'],
      ],
      'πρήσσω',
    ),
    'ενεπρησθη': (
      [
        ['incendiar'],
      ],
      'πρήσσω',
    ),
    'ενεπρησθησαν': (
      [
        ['incendiar'],
      ],
      'πρήσσω',
    ),
    'σκυλευω': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'σκυλευσει': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'σκυλευσετε': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'σκυλευσουσιν': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'σκυλευσον': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'εσκυλευσαν': (
      [
        ['despojar'],
      ],
      'σκυλεύω',
    ),
    'δεσποζω': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'δεσποζει': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'δεσποζειν': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'δεσποζοντα': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'δεσποζων': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'δεσποζη': (
      [
        ['dominar'],
      ],
      'δεσπόζω',
    ),
    'σουσον': (
      [
        ['Susã'],
      ],
      'Σοῦσα',
    ),
    'σουσοισ': (
      [
        ['Susã'],
      ],
      'Σοῦσα',
    ),
    'εδνα': (
      [
        ['Edna'],
      ],
      'Ἔδνα',
    ),
    'προσταγμα': (
      [
        ['decreto'],
      ],
      'πρόσταγμα',
    ),
    'ιν': (
      [
        ['hin'],
      ],
      'ἵν',
    ),
    'συντριβη': (
      [
        ['destruição'],
      ],
      'συντριβή',
    ),
    'ωχετο': (
      [
        ['partir'],
      ],
      'ὀχέω',
    ),
    'θερσα': (
      [
        ['Tirza'],
      ],
      'Θέρσα',
    ),
    'μαλα': (
      [
        ['Malá'],
      ],
      'Μαλά',
    ),
    'ενακ': (
      [
        ['Enaque'],
      ],
      'Ἐνάκ',
    ),
    'χιλιαδεσ': (
      [
        ['milhar'],
      ],
      'χιλιάς',
    ),
    'τωβια': (
      [
        ['Tobias'],
      ],
      'Τωβίας',
    ),
    'τωβιαν': (
      [
        ['Tobias'],
      ],
      'Τωβίας',
    ),
    'τωβιου': (
      [
        ['Tobias'],
      ],
      'Τωβίας',
    ),
    'αμορραι': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιου': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιον': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιοσ': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιοι': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιουσ': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιω': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'αμορραιασ': (
      [
        ['amorreu'],
      ],
      'Ἀμορραῖος',
    ),
    'εξολεθρευσιν': (
      [
        ['extermínio'],
      ],
      'ἐξολέθρευσις',
    ),
    'εξολεθρευσισ': (
      [
        ['extermínio'],
      ],
      'ἐξολέθρευσις',
    ),
    'εξολεθρευσεωσ': (
      [
        ['extermínio'],
      ],
      'ἐξολέθρευσις',
    ),
    'εξολεθρευματοσ': (
      [
        ['extermínio'],
      ],
      'ἐξολέθρευμα',
    ),
    // Lote LXX sem significado (17)
    'κουφοσ': (
      [
        ['leve'],
      ],
      'κοῦφος',
    ),
    'κουφη': (
      [
        ['leve'],
      ],
      'κοῦφος',
    ),
    'κουφησ': (
      [
        ['leve'],
      ],
      'κοῦφος',
    ),
    'κουφοι': (
      [
        ['leve'],
      ],
      'κοῦφος',
    ),
    'κουφον': (
      [
        ['leve'],
      ],
      'κοῦφος',
    ),
    'συμμικτοσ': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτου': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτουσ': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτων': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτω': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτοι': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'συμμικτον': (
      [
        ['misturado'],
      ],
      'σύμμικτος',
    ),
    'ασμα': (
      [
        ['cântico'],
      ],
      'ἄσμα',
    ),
    'μελετη': (
      [
        ['meditação'],
      ],
      'μελέτη',
    ),
    'μελετασ': (
      [
        ['meditação'],
      ],
      'μελέτη',
    ),
    'πολεμικοσ': (
      [
        ['guerreiro'],
      ],
      'πολεμικός',
    ),
    'πολεμικον': (
      [
        ['guerreiro'],
      ],
      'πολεμικός',
    ),
    'πολεμικα': (
      [
        ['guerreiro'],
      ],
      'πολεμικός',
    ),
    'πολεμικη': (
      [
        ['guerreiro'],
      ],
      'πολεμικός',
    ),
    'συσκεπω': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπαζοντεσ': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπαζων': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπασαι': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπαζομενοι': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπαζομενοσ': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπασθεισ': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'σκεπασθηναι': (
      [
        ['cobrir'],
      ],
      'συσκέπω',
    ),
    'λεπτυνω': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'λεπτυνει': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'λεπτυνουσιν': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'ελεπτυνα': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'ελεπτυναν': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'ελεπτυνεν': (
      [
        ['adelgaçar'],
      ],
      'λεπτύνω',
    ),
    'τεμνω': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'τεμνε': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'τεμεισ': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'τμηθεισ': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'τμηθηναι': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'τμηθη': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'ετμηθη': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'ετεμνον': (
      [
        ['cortar'],
      ],
      'τέμνω',
    ),
    'οργανον': (
      [
        ['instrumento'],
      ],
      'ὄργανον',
    ),
    'οργανοισ': (
      [
        ['instrumento'],
      ],
      'ὄργανον',
    ),
    'λατρευτοσ': (
      [
        ['adorado'],
      ],
      'λατρευτός',
    ),
    'λατρευτον': (
      [
        ['adorado'],
      ],
      'λατρευτός',
    ),
    'μηχανη': (
      [
        ['máquina'],
      ],
      'μηχανή',
    ),
    'μηχανασ': (
      [
        ['máquina'],
      ],
      'μηχανή',
    ),
    'μηχανην': (
      [
        ['máquina'],
      ],
      'μηχανή',
    ),
    'μηχανων': (
      [
        ['máquina'],
      ],
      'μηχανή',
    ),
    'σοφιστησ': (
      [
        ['sofista'],
      ],
      'σοφιστής',
    ),
    'σοφιστασ': (
      [
        ['sofista'],
      ],
      'σοφιστής',
    ),
    'σοφιστων': (
      [
        ['sofista'],
      ],
      'σοφιστής',
    ),
    'αρχιερωσυνη': (
      [
        ['sacerdócio'],
      ],
      'ἀρχιερωσύνη',
    ),
    'αρχιερωσυνην': (
      [
        ['sacerdócio'],
      ],
      'ἀρχιερωσύνη',
    ),
    'αρχιερωσυνησ': (
      [
        ['sacerdócio'],
      ],
      'ἀρχιερωσύνη',
    ),
    'τηγανη': (
      [
        ['frigideira'],
      ],
      'τηγάνι',
    ),
    'τηγανα': (
      [
        ['frigideira'],
      ],
      'τηγάνι',
    ),
    'τηγανον': (
      [
        ['frigideira'],
      ],
      'τηγάνι',
    ),
    'τηγανου': (
      [
        ['frigideira'],
      ],
      'τηγάνι',
    ),
    'τηγανων': (
      [
        ['frigideira'],
      ],
      'τηγάνι',
    ),
    'εγγαστριμυθοσ': (
      [
        ['ventríloquo'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'εγγαστριμυθον': (
      [
        ['ventríloquo'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'εγγαστριμυθουσ': (
      [
        ['ventríloquo'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'εγγαστριμυθων': (
      [
        ['ventríloquo'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'εγγαστριμυθω': (
      [
        ['ventríloquo'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'αναζευγνυμι': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'ανεζευξαν': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'ανεζευξεν': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'αναζευγνυειν': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'αναζευξασ': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'ανεζευγνυσαν': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'νοεω': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοησαντεσ': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοησατε': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοησουσιν': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοηση': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοησαι': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοει': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'νοησον': (
      [
        ['perceber'],
      ],
      'νοέω',
    ),
    'βουτυροσ': (
      [
        ['manteiga'],
      ],
      'βούτυρον',
    ),
    'βουτυρου': (
      [
        ['manteiga'],
      ],
      'βούτυρον',
    ),
    'βουτυρω': (
      [
        ['manteiga'],
      ],
      'βούτυρον',
    ),
    'βουτυρον': (
      [
        ['manteiga'],
      ],
      'βούτυρον',
    ),
    'αυλαια': (
      [
        ['cortina'],
      ],
      'αὐλαία',
    ),
    'αυλαιασ': (
      [
        ['cortina'],
      ],
      'αὐλαία',
    ),
    'ευθηνια': (
      [
        ['abundância'],
      ],
      'εὐθηνία',
    ),
    'ευθηνιασ': (
      [
        ['abundância'],
      ],
      'εὐθηνία',
    ),
    'αναβασισ': (
      [
        ['subida'],
      ],
      'ἀνάβασις',
    ),
    'αναβασιν': (
      [
        ['subida'],
      ],
      'ἀνάβασις',
    ),
    'αναβασεων': (
      [
        ['subida'],
      ],
      'ἀνάβασις',
    ),
    'γλυκαινω': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'γλυκαινειν': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'γλυκανει': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'γλυκανθησεται': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'γλυκανθη': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'εγλυκανθη': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'εγλυκανθησαν': (
      [
        ['adoçar'],
      ],
      'γλυκαίνω',
    ),
    'παραδειγμα': (
      [
        ['exemplo'],
      ],
      'παράδειγμα',
    ),
    'μηρυκισμοσ': (
      [
        ['ruminação'],
      ],
      'μηρυκισμός',
    ),
    'μηρυκισμον': (
      [
        ['ruminação'],
      ],
      'μηρυκισμός',
    ),
    'σταζω': (
      [
        ['pingar'],
      ],
      'στάζω',
    ),
    'σταζοντα': (
      [
        ['pingar'],
      ],
      'στάζω',
    ),
    'σταζουσαι': (
      [
        ['pingar'],
      ],
      'στάζω',
    ),
    'εσταξεν': (
      [
        ['pingar'],
      ],
      'στάζω',
    ),
    'τρυφεροσ': (
      [
        ['delicado'],
      ],
      'τρυφερός',
    ),
    'τρυφεροι': (
      [
        ['delicado'],
      ],
      'τρυφερός',
    ),
    'τρυφερα': (
      [
        ['delicado'],
      ],
      'τρυφερός',
    ),
    'πενια': (
      [
        ['pobreza'],
      ],
      'πενία',
    ),
    'πενιασ': (
      [
        ['pobreza'],
      ],
      'πενία',
    ),
    'στελεχοσ': (
      [
        ['tronco'],
      ],
      'στέλεχος',
    ),
    'στελεχη': (
      [
        ['tronco'],
      ],
      'στέλεχος',
    ),
    'στελεχων': (
      [
        ['tronco'],
      ],
      'στέλεχος',
    ),
    'ανιατοσ': (
      [
        ['incurável'],
      ],
      'ἀνίατος',
    ),
    'ανιατα': (
      [
        ['incurável'],
      ],
      'ἀνίατος',
    ),
    'ανιατον': (
      [
        ['incurável'],
      ],
      'ἀνίατος',
    ),
    'ανιατω': (
      [
        ['incurável'],
      ],
      'ἀνίατος',
    ),
    'αναιδησ': (
      [
        ['descarado'],
      ],
      'ἀναιδής',
    ),
    'αναιδουσ': (
      [
        ['descarado'],
      ],
      'ἀναιδής',
    ),
    'αναιδεσ': (
      [
        ['descarado'],
      ],
      'ἀναιδής',
    ),
    'αναιδη': (
      [
        ['descarado'],
      ],
      'ἀναιδής',
    ),
    'αοικητοσ': (
      [
        ['inabitado'],
      ],
      'ἀοίκητος',
    ),
    'αοικητον': (
      [
        ['inabitado'],
      ],
      'ἀοίκητος',
    ),
    'αοικητου': (
      [
        ['inabitado'],
      ],
      'ἀοίκητος',
    ),
    'αοικητουσ': (
      [
        ['inabitado'],
      ],
      'ἀοίκητος',
    ),
    'αοικητω': (
      [
        ['inabitado'],
      ],
      'ἀοίκητος',
    ),
    'ερπω': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'ερπουσησ': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'ερποντων': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'ερπει': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'ερποντα': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'ερπουσιν': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'γενναιοσ': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'γενναιουσ': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'γενναια': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'γενναιω': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'γενναιοι': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'γενναιον': (
      [
        ['nobre'],
      ],
      'γενναῖος',
    ),
    'επιγιγνωσκω': (
      [
        ['conhecer'],
      ],
      'ἐπιγιγνώσκω',
    ),
    'επιγνωναι': (
      [
        ['conhecer'],
      ],
      'ἐπιγιγνώσκω',
    ),
    'μηνιαιοσ': (
      [
        ['mensal'],
      ],
      'μηνιαῖος',
    ),
    'μηνιαιου': (
      [
        ['mensal'],
      ],
      'μηνιαῖος',
    ),
    'θραυσμα': (
      [
        ['fragmento'],
      ],
      'θραῦσμα',
    ),
    'διερω': (
      [
        ['romper'],
      ],
      'διαρρήγνυμι',
    ),
    'διερρηξα': (
      [
        ['romper'],
      ],
      'διαρρήγνυμι',
    ),
    'διερρηξαν': (
      [
        ['romper'],
      ],
      'διαρρήγνυμι',
    ),
    'διερρηγοτα': (
      [
        ['romper'],
      ],
      'διαρρήγνυμι',
    ),
    'διερρηχοτεσ': (
      [
        ['romper'],
      ],
      'διαρρήγνυμι',
    ),
    'πρασεα': (
      [
        ['canteiro'],
      ],
      'πρασιά',
    ),
    'πρασει': (
      [
        ['canteiro'],
      ],
      'πρασιά',
    ),
    'πρασεωσ': (
      [
        ['canteiro'],
      ],
      'πρασιά',
    ),
    'γονορρυησ': (
      [
        ['gonorreico'],
      ],
      'γονορρυής',
    ),
    'γονορρυουσ': (
      [
        ['gonorreico'],
      ],
      'γονορρυής',
    ),
    'γονορρυη': (
      [
        ['gonorreico'],
      ],
      'γονορρυής',
    ),
    'ενδελεχισμοσ': (
      [
        ['continuidade'],
      ],
      'ἐνδελεχισμός',
    ),
    'ενδελεχισμου': (
      [
        ['continuidade'],
      ],
      'ἐνδελεχισμός',
    ),
    'ευαι': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιου': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιουσ': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιων': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιω': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιοι': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιον': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'ευαιοσ': (
      [
        ['hiveu'],
      ],
      'Εὐαῖος',
    ),
    'λημμα': (
      [
        ['oráculo'],
      ],
      'λῆμμα',
    ),
    'σταθμιον': (
      [
        ['prumo'],
      ],
      'στάθμιον',
    ),
    'σταθμια': (
      [
        ['prumo'],
      ],
      'στάθμιον',
    ),
    'σταθμιων': (
      [
        ['prumo'],
      ],
      'στάθμιον',
    ),
    'σουβα': (
      [
        ['Zobá'],
      ],
      'Σουβά',
    ),
    'σουβασ': (
      [
        ['Zobá'],
      ],
      'Σουβά',
    ),
    'δωρ': (
      [
        ['Dor'],
      ],
      'Δῶρ',
    ),
    'δωρα': (
      [
        ['Dor'],
      ],
      'Δῶρ',
    ),
    'λειασ': (
      [
        ['Lia'],
      ],
      'Λεία',
    ),
    'καταβρωμα': (
      [
        ['alimento'],
      ],
      'κατάβρωμα',
    ),
    'σπαρτιον': (
      [
        ['cordão'],
      ],
      'σπαρτίον',
    ),
    'σπαρτιου': (
      [
        ['cordão'],
      ],
      'σπαρτίον',
    ),
    'ψωμον': (
      [
        ['bocado'],
      ],
      'ψωμός',
    ),
    'ψωμου': (
      [
        ['bocado'],
      ],
      'ψωμός',
    ),
    'ψωμω': (
      [
        ['bocado'],
      ],
      'ψωμός',
    ),
    'ψωμουσ': (
      [
        ['bocado'],
      ],
      'ψωμός',
    ),
    'ψωμοσ': (
      [
        ['bocado'],
      ],
      'ψωμός',
    ),
    'ξιφουσ': (
      [
        ['espada'],
      ],
      'ξίφος',
    ),
    'ξιφοσ': (
      [
        ['espada'],
      ],
      'ξίφος',
    ),
    'ξιφων': (
      [
        ['espada'],
      ],
      'ξίφος',
    ),
    'εχωνευσαν': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'χωνευθησεσθε': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'χωνευων': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'χωνευθηναι': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'χωνευσω': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'χωνευεται': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'αφεκ': (
      [
        ['Afeque'],
      ],
      'Ἀφεκ',
    ),
    'αφεκα': (
      [
        ['Afeque'],
      ],
      'Ἀφεκ',
    ),
    // Lote LXX sem significado (18)
    'κατακαλυμμα': (
      [
        ['véu'],
      ],
      'κατακάλυμμα',
    ),
    'ιστια': (
      [
        ['vela'],
      ],
      'ἱστίον',
    ),
    'καλαμισκοσ': (
      [
        ['junco'],
      ],
      'καλαμίσκος',
    ),
    'καλαμισκοι': (
      [
        ['junco'],
      ],
      'καλαμίσκος',
    ),
    'καλαμισκουσ': (
      [
        ['junco'],
      ],
      'καλαμίσκος',
    ),
    'καλαμισκων': (
      [
        ['junco'],
      ],
      'καλαμίσκος',
    ),
    'καλαμισκω': (
      [
        ['junco'],
      ],
      'καλαμίσκος',
    ),
    'θραυσισ': (
      [
        ['quebra'],
      ],
      'θραῦσις',
    ),
    'σχοινισμα': (
      [
        ['corda'],
      ],
      'σχοίνισμα',
    ),
    'σπιθαμη': (
      [
        ['palmo'],
      ],
      'σπιθαμή',
    ),
    'σπιθαμησ': (
      [
        ['palmo'],
      ],
      'σπιθαμή',
    ),
    'διαπεταννυμι': (
      [
        ['estender'],
      ],
      'διαπετάννυμι',
    ),
    'διαπεπετακοτα': (
      [
        ['estender'],
      ],
      'διαπετάννυμι',
    ),
    'διεπετασεν': (
      [
        ['estender'],
      ],
      'διαπετάννυμι',
    ),
    'λεχομαι': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'εκλελεκται': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'εκλεξηται': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'εκλεξωμαι': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'βρουχοσ': (
      [
        ['gafanhoto'],
      ],
      'βροῦχος',
    ),
    'βρουχου': (
      [
        ['gafanhoto'],
      ],
      'βροῦχος',
    ),
    'βρουχον': (
      [
        ['gafanhoto'],
      ],
      'βροῦχος',
    ),
    'τερεμινθοσ': (
      [
        ['terebinto'],
      ],
      'τερέμινθος',
    ),
    'τερεμινθον': (
      [
        ['terebinto'],
      ],
      'τερέμινθος',
    ),
    'τερεμινθου': (
      [
        ['terebinto'],
      ],
      'τερέμινθος',
    ),
    'επικλητοσ': (
      [
        ['invocado'],
      ],
      'ἐπίκλητος',
    ),
    'επικλητοι': (
      [
        ['invocado'],
      ],
      'ἐπίκλητος',
    ),
    'μανδρα': (
      [
        ['curral'],
      ],
      'μάνδρα',
    ),
    'μανδρασ': (
      [
        ['curral'],
      ],
      'μάνδρα',
    ),
    'μανδρων': (
      [
        ['curral'],
      ],
      'μάνδρα',
    ),
    'υποδυτησ': (
      [
        ['túnica'],
      ],
      'ὑποδύτης',
    ),
    'υποδυτην': (
      [
        ['túnica'],
      ],
      'ὑποδύτης',
    ),
    'υποδυτου': (
      [
        ['túnica'],
      ],
      'ὑποδύτης',
    ),
    'στρεπτοσ': (
      [
        ['torcido'],
      ],
      'στρεπτός',
    ),
    'στρεπτα': (
      [
        ['torcido'],
      ],
      'στρεπτός',
    ),
    'στρεπτην': (
      [
        ['torcido'],
      ],
      'στρεπτός',
    ),
    'στρεπτον': (
      [
        ['torcido'],
      ],
      'στρεπτός',
    ),
    'στρεπτων': (
      [
        ['torcido'],
      ],
      'στρεπτός',
    ),
    'ομιχλη': (
      [
        ['névoa'],
      ],
      'ὀμίχλη',
    ),
    'ομιχλην': (
      [
        ['névoa'],
      ],
      'ὀμίχλη',
    ),
    'ομιχλησ': (
      [
        ['névoa'],
      ],
      'ὀμίχλη',
    ),
    'ακροτομοσ': (
      [
        ['íngreme'],
      ],
      'ἀκρότομος',
    ),
    'ακροτομου': (
      [
        ['íngreme'],
      ],
      'ἀκρότομος',
    ),
    'ακροτομουσ': (
      [
        ['íngreme'],
      ],
      'ἀκρότομος',
    ),
    'ακροτομω': (
      [
        ['íngreme'],
      ],
      'ἀκρότομος',
    ),
    'ακροτομον': (
      [
        ['íngreme'],
      ],
      'ἀκρότομος',
    ),
    'διηγησισ': (
      [
        ['narrativa'],
      ],
      'διήγησις',
    ),
    'διηγησιν': (
      [
        ['narrativa'],
      ],
      'διήγησις',
    ),
    'απολοιποσ': (
      [
        ['restante'],
      ],
      'ἀπόλοιπος',
    ),
    'απολοιπου': (
      [
        ['restante'],
      ],
      'ἀπόλοιπος',
    ),
    'απολοιπα': (
      [
        ['restante'],
      ],
      'ἀπόλοιπος',
    ),
    'απολοιπον': (
      [
        ['restante'],
      ],
      'ἀπόλοιπος',
    ),
    'φλεγω': (
      [
        ['queimar'],
      ],
      'φλέγω',
    ),
    'φλεγει': (
      [
        ['queimar'],
      ],
      'φλέγω',
    ),
    'φλεγον': (
      [
        ['queimar'],
      ],
      'φλέγω',
    ),
    'φλεξει': (
      [
        ['queimar'],
      ],
      'φλέγω',
    ),
    'φλεγομενου': (
      [
        ['queimar'],
      ],
      'φλέγω',
    ),
    'δικαζω': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'εδικαζεν': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'εξεδικα': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'εξεδικησα': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'εξεδικησαν': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'περισπασμοσ': (
      [
        ['distração'],
      ],
      'περισπασμός',
    ),
    'περισπασμου': (
      [
        ['distração'],
      ],
      'περισπασμός',
    ),
    'περισπασμον': (
      [
        ['distração'],
      ],
      'περισπασμός',
    ),
    'περισπασμω': (
      [
        ['distração'],
      ],
      'περισπασμός',
    ),
    'μυκτηρ': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'μυκτηρων': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'μυκτηρα': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'μυκτηρασ': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'μυκτηρι': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'μυκτηρσιν': (
      [
        ['narina'],
      ],
      'μυκτήρ',
    ),
    'συσκιαζω': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζει': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζειν': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζοντα': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζονται': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζουσα': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζουσαι': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζουσησ': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'σκιαζοντων': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'μοσχαριον': (
      [
        ['bezerro'],
      ],
      'μοσχάριον',
    ),
    'ανδρεια': (
      [
        ['coragem'],
      ],
      'ἀνδρεία',
    ),
    'ινδικοσ': (
      [
        ['indiano'],
      ],
      'Ἰνδικός',
    ),
    'ινδικην': (
      [
        ['indiano'],
      ],
      'Ἰνδικός',
    ),
    'ινδικησ': (
      [
        ['indiano'],
      ],
      'Ἰνδικός',
    ),
    'ακακια': (
      [
        ['inocência'],
      ],
      'ἀκακία',
    ),
    'ακακιασ': (
      [
        ['inocência'],
      ],
      'ἀκακία',
    ),
    'προαιρεσισ': (
      [
        ['propósito'],
      ],
      'προαίρεσις',
    ),
    'προαιρεσιν': (
      [
        ['propósito'],
      ],
      'προαίρεσις',
    ),
    'κροκη': (
      [
        ['fio'],
      ],
      'κρόκη',
    ),
    'κροκησ': (
      [
        ['fio'],
      ],
      'κρόκη',
    ),
    'μαντεια': (
      [
        ['adivinhação'],
      ],
      'μαντεία',
    ),
    'μαντειασ': (
      [
        ['adivinhação'],
      ],
      'μαντεία',
    ),
    'τριβω': (
      [
        ['esfregar'],
      ],
      'τρίβω',
    ),
    'τριβουσιν': (
      [
        ['esfregar'],
      ],
      'τρίβω',
    ),
    'τριψον': (
      [
        ['esfregar'],
      ],
      'τρίβω',
    ),
    'εξετριψεν': (
      [
        ['esfregar'],
      ],
      'τρίβω',
    ),
    'ετριβον': (
      [
        ['esfregar'],
      ],
      'τρίβω',
    ),
    'υγιεια': (
      [
        ['saúde'],
      ],
      'ὑγίεια',
    ),
    'υγιειασ': (
      [
        ['saúde'],
      ],
      'ὑγίεια',
    ),
    'δορυφοροσ': (
      [
        ['guarda'],
      ],
      'δορυφόρος',
    ),
    'δορυφοροι': (
      [
        ['guarda'],
      ],
      'δορυφόρος',
    ),
    'δορυφορων': (
      [
        ['guarda'],
      ],
      'δορυφόρος',
    ),
    'θλαω': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'θλασον': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'θλασω': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'εθλασθησ': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'εθλασαν': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'εθλασεν': (
      [
        ['esmagar'],
      ],
      'θλάω',
    ),
    'εφοδοσ': (
      [
        ['ataque'],
      ],
      'ἔφοδος',
    ),
    'εφοδου': (
      [
        ['ataque'],
      ],
      'ἔφοδος',
    ),
    'εφοδω': (
      [
        ['ataque'],
      ],
      'ἔφοδος',
    ),
    'εφοδον': (
      [
        ['ataque'],
      ],
      'ἔφοδος',
    ),
    'στρωμνη': (
      [
        ['cama'],
      ],
      'στρωμνή',
    ),
    'στρωμνην': (
      [
        ['cama'],
      ],
      'στρωμνή',
    ),
    'στρωμνησ': (
      [
        ['cama'],
      ],
      'στρωμνή',
    ),
    'τερπω': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερπει': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερπεται': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερπου': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερψει': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερπομενων': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'τερπομενοι': (
      [
        ['alegrar'],
      ],
      'τέρπω',
    ),
    'ικετευω': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευον': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευσον': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευσαντων': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευει': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευοντεσ': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ικετευουσα': (
      [
        ['suplicar'],
      ],
      'ἱκετεύω',
    ),
    'ανομημα': (
      [
        ['iniquidade'],
      ],
      'ἀνόμημα',
    ),
    'στηλη': (
      [
        ['coluna'],
      ],
      'στήλη',
    ),
    'υπολειμμα': (
      [
        ['resto'],
      ],
      'ὑπόλειμμα',
    ),
    'θαμνα': (
      [
        ['Timna'],
      ],
      'Θαμνά',
    ),
    'εμμηρ': (
      [
        ['Imer'],
      ],
      'Ἐμμήρ',
    ),
    'εμμηρου': (
      [
        ['Imer'],
      ],
      'Ἐμμήρ',
    ),
    'ασαια': (
      [
        ['Asaías'],
      ],
      'Ἀσαια',
    ),
    'ασαιασ': (
      [
        ['Asaías'],
      ],
      'Ἀσαια',
    ),
    'σελευκου': (
      [
        ['Seleuco'],
      ],
      'Σέλευκος',
    ),
    'σελευκον': (
      [
        ['Seleuco'],
      ],
      'Σέλευκος',
    ),
    'σελευκω': (
      [
        ['Seleuco'],
      ],
      'Σέλευκος',
    ),
    'σελευκοσ': (
      [
        ['Seleuco'],
      ],
      'Σέλευκος',
    ),
    'γεραρων': (
      [
        ['Gerar'],
      ],
      'Γέραρα',
    ),
    'γεραρα': (
      [
        ['Gerar'],
      ],
      'Γέραρα',
    ),
    'ψελια': (
      [
        ['pulseira'],
      ],
      'ψέλιον',
    ),
    'ψελιον': (
      [
        ['pulseira'],
      ],
      'ψέλιον',
    ),
    'ψελιω': (
      [
        ['pulseira'],
      ],
      'ψέλιον',
    ),
    'διερραγη': (
      [
        ['romper'],
      ],
      'ῥήγνυμι',
    ),
    'ραγη': (
      [
        ['romper'],
      ],
      'ῥήγνυμι',
    ),
    'διερραγησαν': (
      [
        ['romper'],
      ],
      'ῥήγνυμι',
    ),
    // Lote LXX sem significado (19)
    'περιζωμα': (
      [
        ['cinto'],
      ],
      'περίζωμα',
    ),
    'φλια': (
      [
        ['soleira'],
      ],
      'φλιά',
    ),
    'φλιασ': (
      [
        ['soleira'],
      ],
      'φλιά',
    ),
    'εννακοσιοι': (
      [
        ['novecentos'],
      ],
      'ἐννακόσιοι',
    ),
    'οκτακοσιοι': (
      [
        ['oitocentos'],
      ],
      'ὀκτακόσιοι',
    ),
    'συνολοσ': (
      [
        ['total'],
      ],
      'σύνολος',
    ),
    'συνολον': (
      [
        ['total'],
      ],
      'σύνολος',
    ),
    'ομηρα': (
      [
        ['refém'],
      ],
      'ὅμηρον',
    ),
    'δραγμα': (
      [
        ['feixe'],
      ],
      'δράγμα',
    ),
    'κηρ': (
      [
        ['cera'],
      ],
      'κηρός',
    ),
    'κηροσ': (
      [
        ['cera'],
      ],
      'κηρός',
    ),
    'λεβησ': (
      [
        ['caldeirão'],
      ],
      'λέβης',
    ),
    'κιονισ': (
      [
        ['coluna'],
      ],
      'κίων',
    ),
    'κιονασ': (
      [
        ['coluna'],
      ],
      'κίων',
    ),
    'κιονων': (
      [
        ['coluna'],
      ],
      'κίων',
    ),
    'αβδησ': (
      [
        ['Abdom'],
      ],
      'Ἄβδων',
    ),
    'αβδι': (
      [
        ['Abdom'],
      ],
      'Ἄβδων',
    ),
    'αβδων': (
      [
        ['Abdom'],
      ],
      'Ἄβδων',
    ),
    'αμετρητοσ': (
      [
        ['imensurável'],
      ],
      'ἀμέτρητος',
    ),
    'αμετρητον': (
      [
        ['imensurável'],
      ],
      'ἀμέτρητος',
    ),
    'αμετρητω': (
      [
        ['imensurável'],
      ],
      'ἀμέτρητος',
    ),
    'μαλακιζομαι': (
      [
        ['amolecer'],
      ],
      'μαλακίζω',
    ),
    'μαλακισθεισ': (
      [
        ['amolecer'],
      ],
      'μαλακίζω',
    ),
    'μαλακισθηναι': (
      [
        ['amolecer'],
      ],
      'μαλακίζω',
    ),
    'μεμαλακισται': (
      [
        ['amolecer'],
      ],
      'μαλακίζω',
    ),
    'εμαλακισθη': (
      [
        ['amolecer'],
      ],
      'μαλακίζω',
    ),
    'βαλλισ': (
      [
        ['Bela'],
      ],
      'Βαλλά',
    ),
    'βαλλα': (
      [
        ['Bela'],
      ],
      'Βαλλά',
    ),
    'βαλλασ': (
      [
        ['Bela'],
      ],
      'Βαλλά',
    ),
    'τιγρισ': (
      [
        ['Tigre'],
      ],
      'Τίγρις',
    ),
    'τιγρησ': (
      [
        ['Tigre'],
      ],
      'Τίγρις',
    ),
    'τιγριν': (
      [
        ['Tigre'],
      ],
      'Τίγρις',
    ),
    'διαβουλια': (
      [
        ['deliberação'],
      ],
      'διαβουλία',
    ),
    'διαβουλιου': (
      [
        ['deliberação'],
      ],
      'διαβουλία',
    ),
    'διαβουλιων': (
      [
        ['deliberação'],
      ],
      'διαβουλία',
    ),
    'διαβουλιον': (
      [
        ['deliberação'],
      ],
      'διαβουλία',
    ),
    'εωθινοσ': (
      [
        ['matutino'],
      ],
      'ἑωθινός',
    ),
    'εωθινην': (
      [
        ['matutino'],
      ],
      'ἑωθινός',
    ),
    'εωθινησ': (
      [
        ['matutino'],
      ],
      'ἑωθινός',
    ),
    'εωθινη': (
      [
        ['matutino'],
      ],
      'ἑωθινός',
    ),
    'πηλινοσ': (
      [
        ['argiloso'],
      ],
      'πήλινος',
    ),
    'πηλινον': (
      [
        ['argiloso'],
      ],
      'πήλινος',
    ),
    'πηλινασ': (
      [
        ['argiloso'],
      ],
      'πήλινος',
    ),
    'πηλινω': (
      [
        ['argiloso'],
      ],
      'πήλινος',
    ),
    'καταρρακτησ': (
      [
        ['cachoeira'],
      ],
      'καταρράκτης',
    ),
    'καταρρακτασ': (
      [
        ['cachoeira'],
      ],
      'καταρράκτης',
    ),
    'καταρρακτην': (
      [
        ['cachoeira'],
      ],
      'καταρράκτης',
    ),
    'καταρρακτου': (
      [
        ['cachoeira'],
      ],
      'καταρράκτης',
    ),
    'καταρρακτων': (
      [
        ['cachoeira'],
      ],
      'καταρράκτης',
    ),
    'σφενδονη': (
      [
        ['funda'],
      ],
      'σφενδόνη',
    ),
    'σφενδονασ': (
      [
        ['funda'],
      ],
      'σφενδόνη',
    ),
    'σφενδονην': (
      [
        ['funda'],
      ],
      'σφενδόνη',
    ),
    'σφενδονησ': (
      [
        ['funda'],
      ],
      'σφενδόνη',
    ),
    'καλλονη': (
      [
        ['beleza'],
      ],
      'καλλονή',
    ),
    'καλλονην': (
      [
        ['beleza'],
      ],
      'καλλονή',
    ),
    'καλλονησ': (
      [
        ['beleza'],
      ],
      'καλλονή',
    ),
    'σπινθηρ': (
      [
        ['faísca'],
      ],
      'σπινθήρ',
    ),
    'σπινθηρα': (
      [
        ['faísca'],
      ],
      'σπινθήρ',
    ),
    'σπινθηρασ': (
      [
        ['faísca'],
      ],
      'σπινθήρ',
    ),
    'σπινθηρεσ': (
      [
        ['faísca'],
      ],
      'σπινθήρ',
    ),
    'σπινθηροσ': (
      [
        ['faísca'],
      ],
      'σπινθήρ',
    ),
    'ζευγνυμι': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'ζευξασ': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'ζευξατε': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'ζευξον': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'εζευξαν': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'εζευξεν': (
      [
        ['jungir'],
      ],
      'ζεύγνυμι',
    ),
    'εγχωριοσ': (
      [
        ['natural'],
      ],
      'ἐγχώριος',
    ),
    'εγχωριου': (
      [
        ['natural'],
      ],
      'ἐγχώριος',
    ),
    'εγχωριων': (
      [
        ['natural'],
      ],
      'ἐγχώριος',
    ),
    'εγχωριω': (
      [
        ['natural'],
      ],
      'ἐγχώριος',
    ),
    'εγχωριοι': (
      [
        ['natural'],
      ],
      'ἐγχώριος',
    ),
    'διαλευκοσ': (
      [
        ['alvo'],
      ],
      'διάλευκος',
    ),
    'διαλευκα': (
      [
        ['alvo'],
      ],
      'διάλευκος',
    ),
    'διαλευκοι': (
      [
        ['alvo'],
      ],
      'διάλευκος',
    ),
    'διαλευκον': (
      [
        ['alvo'],
      ],
      'διάλευκος',
    ),
    'διαλευκουσ': (
      [
        ['alvo'],
      ],
      'διάλευκος',
    ),
    'τοξευω': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'τοξευοντεσ': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'τοξευσατε': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'τοξευσει': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'τοξευσουσιν': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'τοξευσον': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'ετοξευσαν': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'ετοξευσεν': (
      [
        ['flechar'],
      ],
      'τοξεύω',
    ),
    'πιαινω': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιαινει': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιαινεται': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιανατω': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιανει': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιανθησεται': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'πιανθησονται': (
      [
        ['engordar'],
      ],
      'πιαίνω',
    ),
    'χωμα': (
      [
        ['monte'],
      ],
      'χῶμα',
    ),
    'κιδαρισ': (
      [
        ['turbante'],
      ],
      'κίδαρις',
    ),
    'κιδαριν': (
      [
        ['turbante'],
      ],
      'κίδαρις',
    ),
    'φαλακρωμα': (
      [
        ['calvície'],
      ],
      'φαλάκρωμα',
    ),
    'γιγασ': (
      [
        ['gigante'],
      ],
      'γίγας',
    ),
    'πεντηκονταετησ': (
      [
        ['quinquagenário'],
      ],
      'πεντηκονταετής',
    ),
    'πεντηκονταετουσ': (
      [
        ['quinquagenário'],
      ],
      'πεντηκονταετής',
    ),
    'φυγαδευτηριον': (
      [
        ['refúgio'],
      ],
      'φυγαδευτήριον',
    ),
    'μαχητησ': (
      [
        ['combatente'],
      ],
      'μαχητής',
    ),
    'μισοσ': (
      [
        ['ódio'],
      ],
      'μῖσος',
    ),
    'ευρεμα': (
      [
        ['achado'],
      ],
      'εὕρεμα',
    ),
    'ολοκαρπωσισ': (
      [
        ['holocausto'],
      ],
      'ὁλοκάρπωσις',
    ),
    'ολοκαρπωσιν': (
      [
        ['holocausto'],
      ],
      'ὁλοκάρπωσις',
    ),
    'ερμα': (
      [
        ['Hormá'],
      ],
      'Ἑρμά',
    ),
    'αδαδοσ': (
      [
        ['Hadade'],
      ],
      'Ἀδάδ',
    ),
    'αδαδ': (
      [
        ['Hadade'],
      ],
      'Ἀδάδ',
    ),
    'συντακησ': (
      [
        ['cota'],
      ],
      'σύνταξις',
    ),
    'συνταξιν': (
      [
        ['cota'],
      ],
      'σύνταξις',
    ),
    'συνταξισ': (
      [
        ['cota'],
      ],
      'σύνταξις',
    ),
    'περιστυλοσ': (
      [
        ['pórtico'],
      ],
      'περίστυλον',
    ),
    'περιστυλα': (
      [
        ['pórtico'],
      ],
      'περίστυλον',
    ),
    'περιστυλον': (
      [
        ['pórtico'],
      ],
      'περίστυλον',
    ),
    'περιστυλου': (
      [
        ['pórtico'],
      ],
      'περίστυλον',
    ),
    'περιστυλω': (
      [
        ['pórtico'],
      ],
      'περίστυλον',
    ),
    'ροισκοσ': (
      [
        ['romã'],
      ],
      'ῥοίσκος',
    ),
    'ροισκον': (
      [
        ['romã'],
      ],
      'ῥοίσκος',
    ),
    'ροισκουσ': (
      [
        ['romã'],
      ],
      'ῥοίσκος',
    ),
    'ροισκων': (
      [
        ['romã'],
      ],
      'ῥοίσκος',
    ),
    'επιπεμπτοσ': (
      [
        ['quinto'],
      ],
      'ἐπίπεμπτον',
    ),
    'επιπεμπτον': (
      [
        ['quinto'],
      ],
      'ἐπίπεμπτον',
    ),
    'αφορισμα': (
      [
        ['consagração'],
      ],
      'ἀφόρισμα',
    ),
    'σκωλοσ': (
      [
        ['espinho'],
      ],
      'σκῶλος',
    ),
    'σκωλα': (
      [
        ['espinho'],
      ],
      'σκῶλος',
    ),
    'σκωλον': (
      [
        ['espinho'],
      ],
      'σκῶλος',
    ),
    'εκκλησιαστησ': (
      [
        ['Eclesiastes'],
      ],
      'Ἐκκλησιαστής',
    ),
    'εκκλησιαστου': (
      [
        ['Eclesiastes'],
      ],
      'Ἐκκλησιαστής',
    ),
    'διαχεω': (
      [
        ['derramar'],
      ],
      'διαχέω',
    ),
    'διαχεηται': (
      [
        ['derramar'],
      ],
      'διαχέω',
    ),
    'διαχεομενησ': (
      [
        ['derramar'],
      ],
      'διαχέω',
    ),
    'μεγαλοπρεπεια': (
      [
        ['magnificência'],
      ],
      'μεγαλοπρέπεια',
    ),
    'μεγαλοπρεπειασ': (
      [
        ['magnificência'],
      ],
      'μεγαλοπρέπεια',
    ),
    'γοργια': (
      [
        ['Górgias'],
      ],
      'Γοργίας',
    ),
    'γοργιασ': (
      [
        ['Górgias'],
      ],
      'Γοργίας',
    ),
    'γοργιου': (
      [
        ['Górgias'],
      ],
      'Γοργίας',
    ),
    'παχνη': (
      [
        ['geada'],
      ],
      'πάχνη',
    ),
    'παχνην': (
      [
        ['geada'],
      ],
      'πάχνη',
    ),
    'εβδομηκοστοσ': (
      [
        ['septuagésimo'],
      ],
      'ἑβδομηκοστός',
    ),
    'εβδομηκοστου': (
      [
        ['septuagésimo'],
      ],
      'ἑβδομηκοστός',
    ),
    'εβδομηκοστον': (
      [
        ['septuagésimo'],
      ],
      'ἑβδομηκοστός',
    ),
    'εβδομηκοστω': (
      [
        ['septuagésimo'],
      ],
      'ἑβδομηκοστός',
    ),
    'ονια': (
      [
        ['Onias'],
      ],
      'Ὀνίας',
    ),
    'ονιασ': (
      [
        ['Onias'],
      ],
      'Ὀνίας',
    ),
    'οβολοσ': (
      [
        ['óbolo'],
      ],
      'ὀβολός',
    ),
    'οβολοι': (
      [
        ['óbolo'],
      ],
      'ὀβολός',
    ),
    'οβολουσ': (
      [
        ['óbolo'],
      ],
      'ὀβολός',
    ),
    'οβολου': (
      [
        ['óbolo'],
      ],
      'ὀβολός',
    ),
    'ιατρευω': (
      [
        ['curar'],
      ],
      'ἰατρεύω',
    ),
    'ιατρευθηναι': (
      [
        ['curar'],
      ],
      'ἰατρεύω',
    ),
    'ιατρευθησ': (
      [
        ['curar'],
      ],
      'ἰατρεύω',
    ),
    'ιατρευσαμεν': (
      [
        ['curar'],
      ],
      'ἰατρεύω',
    ),
    'ιατρευσω': (
      [
        ['curar'],
      ],
      'ἰατρεύω',
    ),
    'εμπυρισμοσ': (
      [
        ['incêndio'],
      ],
      'ἐμπυρισμός',
    ),
    'εμπυρισμον': (
      [
        ['incêndio'],
      ],
      'ἐμπυρισμός',
    ),
    'εμπυρισμω': (
      [
        ['incêndio'],
      ],
      'ἐμπυρισμός',
    ),
    'περιχρυσοσ': (
      [
        ['dourado'],
      ],
      'περίχρυσος',
    ),
    'περιχρυσα': (
      [
        ['dourado'],
      ],
      'περίχρυσος',
    ),
    'περιχρυσοι': (
      [
        ['dourado'],
      ],
      'περίχρυσος',
    ),
    'περιχρυσων': (
      [
        ['dourado'],
      ],
      'περίχρυσος',
    ),
    'περιαργυροσ': (
      [
        ['prateado'],
      ],
      'περιάργυρος',
    ),
    'περιαργυρα': (
      [
        ['prateado'],
      ],
      'περιάργυρος',
    ),
    'περιαργυροι': (
      [
        ['prateado'],
      ],
      'περιάργυρος',
    ),
    'περιαργυρων': (
      [
        ['prateado'],
      ],
      'περιάργυρος',
    ),
    'μουσι': (
      [
        ['Musi'],
      ],
      'Μουσί',
    ),
    'ουρια': (
      [
        ['Urias'],
      ],
      'Οὐρία',
    ),
    'αρνα': (
      [
        ['cordeiro'],
      ],
      'ἀρήν',
    ),
    'ανυψων': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'ανυψωσαι': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'ανυψωθηναι': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'παρη': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'παρουσιν': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'παρει': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'παρουσαν': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'παρουσα': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'συμπαρουσα': (
      [
        ['comparecer'],
      ],
      'πάρειμι',
    ),
    'προεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'απεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'κατεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'συνεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'υπεθεντο': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    // Lote LXX sem significado (20)
    'σκοπια': (
      [
        ['mirante'],
      ],
      'σκοπιά',
    ),
    'σκοπιασ': (
      [
        ['mirante'],
      ],
      'σκοπιά',
    ),
    'ενδοσθια': (
      [
        ['entranhas'],
      ],
      'ἐνδόσθιον',
    ),
    'ενδοσθιων': (
      [
        ['entranhas'],
      ],
      'ἐνδόσθιον',
    ),
    'αδροσ': (
      [
        ['robusto'],
      ],
      'ἁδρός',
    ),
    'αδροι': (
      [
        ['robusto'],
      ],
      'ἁδρός',
    ),
    'αδρουσ': (
      [
        ['robusto'],
      ],
      'ἁδρός',
    ),
    'κυριεια': (
      [
        ['domínio'],
      ],
      'κυριεία',
    ),
    'κυριειασ': (
      [
        ['domínio'],
      ],
      'κυριεία',
    ),
    'πλινθεια': (
      [
        ['tijolo'],
      ],
      'πλινθεία',
    ),
    'πλινθειασ': (
      [
        ['tijolo'],
      ],
      'πλινθεία',
    ),
    'πλινθειου': (
      [
        ['tijolo'],
      ],
      'πλινθεία',
    ),
    'γνωριμοσ': (
      [
        ['conhecido'],
      ],
      'γνώριμος',
    ),
    'γνωριμων': (
      [
        ['conhecido'],
      ],
      'γνώριμος',
    ),
    'γνωριμοι': (
      [
        ['conhecido'],
      ],
      'γνώριμος',
    ),
    'γνωριμον': (
      [
        ['conhecido'],
      ],
      'γνώριμος',
    ),
    'μαχιμοσ': (
      [
        ['guerreiro'],
      ],
      'μάχιμος',
    ),
    'μαχιμοι': (
      [
        ['guerreiro'],
      ],
      'μάχιμος',
    ),
    'μαχιμου': (
      [
        ['guerreiro'],
      ],
      'μάχιμος',
    ),
    'μαχιμουσ': (
      [
        ['guerreiro'],
      ],
      'μάχιμος',
    ),
    'μαχιμων': (
      [
        ['guerreiro'],
      ],
      'μάχιμος',
    ),
    'διαδικαζω': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'δικασον': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'δικασει': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'δικασηται': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'δικασω': (
      [
        ['julgar'],
      ],
      'δικάζω',
    ),
    'ραντοσ': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'ραντα': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'ραντοι': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'ραντουσ': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'ραντασ': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'ραντον': (
      [
        ['aspergido'],
      ],
      'ῥαντός',
    ),
    'μιαροσ': (
      [
        ['impuro'],
      ],
      'μιαρός',
    ),
    'μιαροι': (
      [
        ['impuro'],
      ],
      'μιαρός',
    ),
    'μιαρου': (
      [
        ['impuro'],
      ],
      'μιαρός',
    ),
    'μιαρα': (
      [
        ['impuro'],
      ],
      'μιαρός',
    ),
    'μιαρων': (
      [
        ['impuro'],
      ],
      'μιαρός',
    ),
    'περιπατοσ': (
      [
        ['passeio'],
      ],
      'περίπατος',
    ),
    'περιπατοι': (
      [
        ['passeio'],
      ],
      'περίπατος',
    ),
    'περιπατον': (
      [
        ['passeio'],
      ],
      'περίπατος',
    ),
    'περιπατου': (
      [
        ['passeio'],
      ],
      'περίπατος',
    ),
    'γεραιοσ': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'γεραιου': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'γεραια': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'γεραιον': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'γεραιασ': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'γεραιων': (
      [
        ['velho'],
      ],
      'γεραιός',
    ),
    'προσοδοσ': (
      [
        ['renda'],
      ],
      'πρόσοδος',
    ),
    'προσοδου': (
      [
        ['renda'],
      ],
      'πρόσοδος',
    ),
    'προσοδουσ': (
      [
        ['renda'],
      ],
      'πρόσοδος',
    ),
    'προσοδων': (
      [
        ['renda'],
      ],
      'πρόσοδος',
    ),
    'ηττων': (
      [
        ['menor'],
      ],
      'ἥττων',
    ),
    'ηττον': (
      [
        ['menor'],
      ],
      'ἥττων',
    ),
    'συνελευσισ': (
      [
        ['assembleia'],
      ],
      'συνέλευσις',
    ),
    'συνελευσιν': (
      [
        ['assembleia'],
      ],
      'συνέλευσις',
    ),
    'προφυλακη': (
      [
        ['guarda'],
      ],
      'προφυλακή',
    ),
    'τυχη': (
      [
        ['fortuna'],
      ],
      'τύχη',
    ),
    'ερυσιβη': (
      [
        ['ferrugem'],
      ],
      'ἐρυσίβη',
    ),
    'αναπληρωσισ': (
      [
        ['cumprimento'],
      ],
      'ἀναπλήρωσις',
    ),
    'αναπληρωσιν': (
      [
        ['cumprimento'],
      ],
      'ἀναπλήρωσις',
    ),
    'αβατοσ': (
      [
        ['inacessível'],
      ],
      'ἄβατος',
    ),
    'οκτακισχιλιοι': (
      [
        ['oito mil'],
      ],
      'ὀκτακισχίλιοι',
    ),
    'ακριβησ': (
      [
        ['exato'],
      ],
      'ἀκριβής',
    ),
    'αορασια': (
      [
        ['invisibilidade'],
      ],
      'ἀορασία',
    ),
    'λαπτω': (
      [
        ['lamber'],
      ],
      'λάπτω',
    ),
    'λαψη': (
      [
        ['lamber'],
      ],
      'λάπτω',
    ),
    'ελαττων': (
      [
        ['menor'],
      ],
      'ἐλάττων',
    ),
    'ελαττον': (
      [
        ['menor'],
      ],
      'ἐλάττων',
    ),
    'θερινοσ': (
      [
        ['estival'],
      ],
      'θερινός',
    ),
    'θερινον': (
      [
        ['estival'],
      ],
      'θερινός',
    ),
    'θερινω': (
      [
        ['estival'],
      ],
      'θερινός',
    ),
    'πατραδελφοσ': (
      [
        ['tio'],
      ],
      'πατράδελφος',
    ),
    'πατραδελφου': (
      [
        ['tio'],
      ],
      'πατράδελφος',
    ),
    'αγχιστευσ': (
      [
        ['parente'],
      ],
      'ἀγχιστεύς',
    ),
    'αγχιστει': (
      [
        ['parente'],
      ],
      'ἀγχιστεύς',
    ),
    'κινυρα': (
      [
        ['lira'],
      ],
      'κινύρα',
    ),
    'κινυρασ': (
      [
        ['lira'],
      ],
      'κινύρα',
    ),
    'ιλαομαι': (
      [
        ['expiar'],
      ],
      'ἱλάομαι',
    ),
    'εξιλασαι': (
      [
        ['expiar'],
      ],
      'ἱλάομαι',
    ),
    'ιλαρυναι': (
      [
        ['expiar'],
      ],
      'ἱλάομαι',
    ),
    'αμαυροσ': (
      [
        ['escuro'],
      ],
      'ἀμαυρός',
    ),
    'αμαυρα': (
      [
        ['escuro'],
      ],
      'ἀμαυρός',
    ),
    'αμαυρον': (
      [
        ['escuro'],
      ],
      'ἀμαυρός',
    ),
    'θυμωδησ': (
      [
        ['irado'],
      ],
      'θυμώδης',
    ),
    'θυμωδουσ': (
      [
        ['irado'],
      ],
      'θυμώδης',
    ),
    'φαρετρα': (
      [
        ['aljava'],
      ],
      'φαρέτρα',
    ),
    'φαρετρασ': (
      [
        ['aljava'],
      ],
      'φαρέτρα',
    ),
    'συστενω': (
      [
        ['gemer'],
      ],
      'συστένω',
    ),
    'στενουσι': (
      [
        ['gemer'],
      ],
      'συστένω',
    ),
    'στενουσιν': (
      [
        ['gemer'],
      ],
      'συστένω',
    ),
    'στενων': (
      [
        ['gemer'],
      ],
      'συστένω',
    ),
    'ατραποσ': (
      [
        ['caminho'],
      ],
      'ἀτραπός',
    ),
    'ατραπουσ': (
      [
        ['caminho'],
      ],
      'ἀτραπός',
    ),
    'ατραπον': (
      [
        ['caminho'],
      ],
      'ἀτραπός',
    ),
    'ατραπω': (
      [
        ['caminho'],
      ],
      'ἀτραπός',
    ),
    'αντιπροσωποσ': (
      [
        ['representante'],
      ],
      'ἀντιπρόσωπος',
    ),
    'αντιπροσωπα': (
      [
        ['representante'],
      ],
      'ἀντιπρόσωπος',
    ),
    'αντιπροσωποι': (
      [
        ['representante'],
      ],
      'ἀντιπρόσωπος',
    ),
    'αντιπροσωπον': (
      [
        ['representante'],
      ],
      'ἀντιπρόσωπος',
    ),
    'κληροδοσια': (
      [
        ['herança'],
      ],
      'κληροδοσία',
    ),
    'κληροδοσιασ': (
      [
        ['herança'],
      ],
      'κληροδοσία',
    ),
    'χυτρα': (
      [
        ['panela'],
      ],
      'χύτρα',
    ),
    'χυτρασ': (
      [
        ['panela'],
      ],
      'χύτρα',
    ),
    'απηλιωτησ': (
      [
        ['oriental'],
      ],
      'ἀπηλιώτης',
    ),
    'απηλιωτην': (
      [
        ['oriental'],
      ],
      'ἀπηλιώτης',
    ),
    'απηλιωτου': (
      [
        ['oriental'],
      ],
      'ἀπηλιώτης',
    ),
    'διαθεσισ': (
      [
        ['disposição'],
      ],
      'διάθεσις',
    ),
    'διαθεσιν': (
      [
        ['disposição'],
      ],
      'διάθεσις',
    ),
    'ευσταθεια': (
      [
        ['estabilidade'],
      ],
      'εὐστάθεια',
    ),
    'ευσταθειασ': (
      [
        ['estabilidade'],
      ],
      'εὐστάθεια',
    ),
    'σειρηνισ': (
      [
        ['sereia'],
      ],
      'σειρήν',
    ),
    'σειρηνων': (
      [
        ['sereia'],
      ],
      'σειρήν',
    ),
    'σειρηνεσ': (
      [
        ['sereia'],
      ],
      'σειρήν',
    ),
    'νιφετοσ': (
      [
        ['nevasca'],
      ],
      'νιφετός',
    ),
    'νιφετοι': (
      [
        ['nevasca'],
      ],
      'νιφετός',
    ),
    'ευιλατοσ': (
      [
        ['propício'],
      ],
      'εὐίλατος',
    ),
    'ευιλατ': (
      [
        ['propício'],
      ],
      'εὐίλατος',
    ),
    'ευιλατου': (
      [
        ['propício'],
      ],
      'εὐίλατος',
    ),
    'ρητινη': (
      [
        ['resina'],
      ],
      'ῥητίνη',
    ),
    'ρητινην': (
      [
        ['resina'],
      ],
      'ῥητίνη',
    ),
    'ρητινησ': (
      [
        ['resina'],
      ],
      'ῥητίνη',
    ),
    'οξυνω': (
      [
        ['amolar'],
      ],
      'ὀξύνω',
    ),
    'οξυνθη': (
      [
        ['amolar'],
      ],
      'ὀξύνω',
    ),
    'οξυνει': (
      [
        ['amolar'],
      ],
      'ὀξύνω',
    ),
    'οξυνου': (
      [
        ['amolar'],
      ],
      'ὀξύνω',
    ),
    'φορολογοσ': (
      [
        ['tributário'],
      ],
      'φορολόγος',
    ),
    'φορολογου': (
      [
        ['tributário'],
      ],
      'φορολόγος',
    ),
    'φορολογω': (
      [
        ['tributário'],
      ],
      'φορολόγος',
    ),
    'οικτοσ': (
      [
        ['compaixão'],
      ],
      'οἶκτος',
    ),
    'οικτου': (
      [
        ['compaixão'],
      ],
      'οἶκτος',
    ),
    'οικτον': (
      [
        ['compaixão'],
      ],
      'οἶκτος',
    ),
    'αβρα': (
      [
        ['serva'],
      ],
      'ἅβρα',
    ),
    'αβρασ': (
      [
        ['serva'],
      ],
      'ἅβρα',
    ),
    'βαγωασ': (
      [
        ['Bagoás'],
      ],
      'Βαγώας',
    ),
    'βαγωου': (
      [
        ['Bagoás'],
      ],
      'Βαγώας',
    ),
    'βαγωα': (
      [
        ['Bagoás'],
      ],
      'Βαγώας',
    ),
    'κατωτατοσ': (
      [
        ['ínfimo'],
      ],
      'κατώτατος',
    ),
    'κατωτατου': (
      [
        ['ínfimo'],
      ],
      'κατώτατος',
    ),
    'κατωτατω': (
      [
        ['ínfimo'],
      ],
      'κατώτατος',
    ),
    'κατωτατα': (
      [
        ['ínfimo'],
      ],
      'κατώτατος',
    ),
    'ανδραγαθια': (
      [
        ['bravura'],
      ],
      'ἀνδραγαθία',
    ),
    'ανδραγαθιασ': (
      [
        ['bravura'],
      ],
      'ἀνδραγαθία',
    ),
    'ανδραγαθιων': (
      [
        ['bravura'],
      ],
      'ἀνδραγαθία',
    ),
    'δηλωσισ': (
      [
        ['declaração'],
      ],
      'δήλωσις',
    ),
    'δηλωσιν': (
      [
        ['declaração'],
      ],
      'δήλωσις',
    ),
    'νυκτερινοσ': (
      [
        ['noturno'],
      ],
      'νυκτερινός',
    ),
    'νυκτερινασ': (
      [
        ['noturno'],
      ],
      'νυκτερινός',
    ),
    'νυκτερινου': (
      [
        ['noturno'],
      ],
      'νυκτερινός',
    ),
    'νυκτερινον': (
      [
        ['noturno'],
      ],
      'νυκτερινός',
    ),
    'νυκτερινη': (
      [
        ['noturno'],
      ],
      'νυκτερινός',
    ),
    'σφαλλω': (
      [
        ['tropeçar'],
      ],
      'σφάλλω',
    ),
    'σφαλουσιν': (
      [
        ['tropeçar'],
      ],
      'σφάλλω',
    ),
    'εσφαλησαν': (
      [
        ['tropeçar'],
      ],
      'σφάλλω',
    ),
    'εσφαλεν': (
      [
        ['tropeçar'],
      ],
      'σφάλλω',
    ),
    'αγκωνη': (
      [
        ['cotovelo'],
      ],
      'ἀγκώνη',
    ),
    'αγκωνα': (
      [
        ['cotovelo'],
      ],
      'ἀγκώνη',
    ),
    'αγκωνασ': (
      [
        ['cotovelo'],
      ],
      'ἀγκώνη',
    ),
    'αγκωνεσ': (
      [
        ['cotovelo'],
      ],
      'ἀγκώνη',
    ),
    'αγκωνοσ': (
      [
        ['cotovelo'],
      ],
      'ἀγκώνη',
    ),
    'γυπη': (
      [
        ['abutre'],
      ],
      'γύψ',
    ),
    'γυποσ': (
      [
        ['abutre'],
      ],
      'γύψ',
    ),
    'γυψιν': (
      [
        ['abutre'],
      ],
      'γύψ',
    ),
    'γυπα': (
      [
        ['abutre'],
      ],
      'γύψ',
    ),
    'γυψ': (
      [
        ['abutre'],
      ],
      'γύψ',
    ),
    'ανικητοσ': (
      [
        ['invencível'],
      ],
      'ἀνίκητος',
    ),
    'ανικητοι': (
      [
        ['invencível'],
      ],
      'ἀνίκητος',
    ),
    'ανικητον': (
      [
        ['invencível'],
      ],
      'ἀνίκητος',
    ),
    'ανικητου': (
      [
        ['invencível'],
      ],
      'ἀνίκητος',
    ),
    'ανικητουσ': (
      [
        ['invencível'],
      ],
      'ἀνίκητος',
    ),
    'καταφλεγω': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'κατεφλεγεν': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'κατεφλεξεν': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'καταφλεγον': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'καταφλεγοντεσ': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'καταφλεξη': (
      [
        ['queimar'],
      ],
      'καταφλέγω',
    ),
    'χορευω': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'χορευειν': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'χορευοντεσ': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'χορευουσαι': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'εχορευον': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'αποκνιζω': (
      [
        ['coçar'],
      ],
      'ἀποκνίζω',
    ),
    'απεκνισεν': (
      [
        ['coçar'],
      ],
      'ἀποκνίζω',
    ),
    'αποκνιζων': (
      [
        ['coçar'],
      ],
      'ἀποκνίζω',
    ),
    'αποκνισει': (
      [
        ['coçar'],
      ],
      'ἀποκνίζω',
    ),
    'αποκνιζε': (
      [
        ['coçar'],
      ],
      'ἀποκνίζω',
    ),
    'ιαχιν': (
      [
        ['Jaquim'],
      ],
      'Ἰαχίν',
    ),
    'ρεγμα': (
      [
        ['Regma'],
      ],
      'Ῥέγμα',
    ),
    'διψαν': (
      [
        ['sede'],
      ],
      'δίψα',
    ),
    'συνθεσιν': (
      [
        ['composição'],
      ],
      'σύνθεσις',
    ),
    'κορυφασ': (
      [
        ['topo'],
      ],
      'κορυφή',
    ),
    'μηριων': (
      [
        ['coxa'],
      ],
      'μηρία',
    ),
    'καλωδιοισ': (
      [
        ['cordão'],
      ],
      'καλῴδιον',
    ),
    'συριστι': (
      [
        ['siriacamente'],
      ],
      'συριστί',
    ),
    'προηχθη': (
      [
        ['conduzir'],
      ],
      'ἄγω',
    ),
    'μετηχθησαν': (
      [
        ['conduzir'],
      ],
      'ἄγω',
    ),
    'ηχθη': (
      [
        ['conduzir'],
      ],
      'ἄγω',
    ),
    // Lote LXX sem significado (21)
    'τριχωμα': (
      [
        ['cabelo'],
      ],
      'τρίχωμα',
    ),
    'εδρα': (
      [
        ['assento'],
      ],
      'ἕδρα',
    ),
    'εδρασ': (
      [
        ['assento'],
      ],
      'ἕδρα',
    ),
    'διατηρησισ': (
      [
        ['observância'],
      ],
      'διατήρησις',
    ),
    'διατηρησιν': (
      [
        ['observância'],
      ],
      'διατήρησις',
    ),
    'γευμα': (
      [
        ['refeição'],
      ],
      'γεῦμα',
    ),
    'βλεφαρον': (
      [
        ['pálpebra'],
      ],
      'βλέφαρον',
    ),
    'βλεφαροισ': (
      [
        ['pálpebra'],
      ],
      'βλέφαρον',
    ),
    'αλλαγμα': (
      [
        ['troca'],
      ],
      'ἄλλαγμα',
    ),
    'ομονοια': (
      [
        ['concórdia'],
      ],
      'ὁμόνοια',
    ),
    'προθυρον': (
      [
        ['pórtico'],
      ],
      'πρόθυρον',
    ),
    'προθυροισ': (
      [
        ['pórtico'],
      ],
      'πρόθυρον',
    ),
    'συστρεμμα': (
      [
        ['multidão'],
      ],
      'σύστρεμμα',
    ),
    'ρυστησ': (
      [
        ['salvador'],
      ],
      'ῥύστης',
    ),
    'εγκατα': (
      [
        ['entranhas'],
      ],
      'ἔγκατα',
    ),
    'ροπη': (
      [
        ['inclinação'],
      ],
      'ῥοπή',
    ),
    'αχωρ': (
      [
        ['Acor'],
      ],
      'ἄχωρ',
    ),
    'καταλοχισμοσ': (
      [
        ['alistamento'],
      ],
      'καταλοχισμός',
    ),
    'καταλοχισμω': (
      [
        ['alistamento'],
      ],
      'καταλοχισμός',
    ),
    'ανυποδετοσ': (
      [
        ['descalço'],
      ],
      'ἀνυπόδετος',
    ),
    'ανυποδετουσ': (
      [
        ['descalço'],
      ],
      'ἀνυπόδετος',
    ),
    'λειχω': (
      [
        ['lamber'],
      ],
      'λείχω',
    ),
    'λειξουσιν': (
      [
        ['lamber'],
      ],
      'λείχω',
    ),
    'εξελειξαν': (
      [
        ['lamber'],
      ],
      'λείχω',
    ),
    'σκνιφοσ': (
      [
        ['mosquito'],
      ],
      'σκνιφός',
    ),
    'σκνιφα': (
      [
        ['mosquito'],
      ],
      'σκνιφός',
    ),
    'σκνιφεσ': (
      [
        ['mosquito'],
      ],
      'σκνιφός',
    ),
    'ελαττωσισ': (
      [
        ['diminuição'],
      ],
      'ἐλάττωσις',
    ),
    'ελαττωσιν': (
      [
        ['diminuição'],
      ],
      'ἐλάττωσις',
    ),
    'θεραπαινα': (
      [
        ['serva'],
      ],
      'θεράπαινα',
    ),
    'θεραπαινησ': (
      [
        ['serva'],
      ],
      'θεράπαινα',
    ),
    'επιμικτοσ': (
      [
        ['misturado'],
      ],
      'ἐπίμικτος',
    ),
    'επιμικτοι': (
      [
        ['misturado'],
      ],
      'ἐπίμικτος',
    ),
    'εταζω': (
      [
        ['examinar'],
      ],
      'ἐτάζω',
    ),
    'εταζει': (
      [
        ['examinar'],
      ],
      'ἐτάζω',
    ),
    'εταζων': (
      [
        ['examinar'],
      ],
      'ἐτάζω',
    ),
    'ιστορια': (
      [
        ['história'],
      ],
      'ἱστορία',
    ),
    'ιστοριασ': (
      [
        ['história'],
      ],
      'ἱστορία',
    ),
    'ιστοριων': (
      [
        ['história'],
      ],
      'ἱστορία',
    ),
    'σπαρτιατησ': (
      [
        ['espartano'],
      ],
      'Σπαρτιάτης',
    ),
    'σπαρτιατασ': (
      [
        ['espartano'],
      ],
      'Σπαρτιάτης',
    ),
    'σπαρτιατων': (
      [
        ['espartano'],
      ],
      'Σπαρτιάτης',
    ),
    'συμμαχια': (
      [
        ['aliança'],
      ],
      'συμμαχία',
    ),
    'συμμαχιασ': (
      [
        ['aliança'],
      ],
      'συμμαχία',
    ),
    'συμφορα': (
      [
        ['desgraça'],
      ],
      'συμφορά',
    ),
    'συμφορασ': (
      [
        ['desgraça'],
      ],
      'συμφορά',
    ),
    'συμβιωτησ': (
      [
        ['companheiro'],
      ],
      'συμβιωτής',
    ),
    'συμβιωτασ': (
      [
        ['companheiro'],
      ],
      'συμβιωτής',
    ),
    'καρτεροσ': (
      [
        ['forte'],
      ],
      'καρτερός',
    ),
    'καρτεροι': (
      [
        ['forte'],
      ],
      'καρτερός',
    ),
    'καρτερασ': (
      [
        ['forte'],
      ],
      'καρτερός',
    ),
    'διοικητησ': (
      [
        ['governador'],
      ],
      'διοικητής',
    ),
    'διοικητασ': (
      [
        ['governador'],
      ],
      'διοικητής',
    ),
    'καμπη': (
      [
        ['curva'],
      ],
      'καμπή',
    ),
    'καμπησ': (
      [
        ['curva'],
      ],
      'καμπή',
    ),
    'καρπωσισ': (
      [
        ['fruto'],
      ],
      'κάρπωσις',
    ),
    'καρπωσιν': (
      [
        ['fruto'],
      ],
      'κάρπωσις',
    ),
    'καρπωσεων': (
      [
        ['fruto'],
      ],
      'κάρπωσις',
    ),
    'επαρσισ': (
      [
        ['elevação'],
      ],
      'ἔπαρσις',
    ),
    'επαρσιν': (
      [
        ['elevação'],
      ],
      'ἔπαρσις',
    ),
    'δρομευσ': (
      [
        ['corredor'],
      ],
      'δρομεύς',
    ),
    'δρομεωσ': (
      [
        ['corredor'],
      ],
      'δρομεύς',
    ),
    'επταπλασιοσ': (
      [
        ['séptuplo'],
      ],
      'ἑπταπλάσιος',
    ),
    'επταπλασια': (
      [
        ['séptuplo'],
      ],
      'ἑπταπλάσιος',
    ),
    'επταπλασιον': (
      [
        ['séptuplo'],
      ],
      'ἑπταπλάσιος',
    ),
    'θαλλω': (
      [
        ['florescer'],
      ],
      'θάλλω',
    ),
    'θαλλει': (
      [
        ['florescer'],
      ],
      'θάλλω',
    ),
    'θαλλον': (
      [
        ['florescer'],
      ],
      'θάλλω',
    ),
    'θαλλουσα': (
      [
        ['florescer'],
      ],
      'θάλλω',
    ),
    'επονειδιστοσ': (
      [
        ['desprezível'],
      ],
      'ἐπονείδιστος',
    ),
    'επονειδιστοι': (
      [
        ['desprezível'],
      ],
      'ἐπονείδιστος',
    ),
    'επονειδιστουσ': (
      [
        ['desprezível'],
      ],
      'ἐπονείδιστος',
    ),
    'διαιτα': (
      [
        ['dieta'],
      ],
      'δίαιτα',
    ),
    'διαιτησ': (
      [
        ['dieta'],
      ],
      'δίαιτα',
    ),
    'κατασκευη': (
      [
        ['construção'],
      ],
      'κατασκευή',
    ),
    'κατασκευησ': (
      [
        ['construção'],
      ],
      'κατασκευή',
    ),
    'γλυφω': (
      [
        ['esculpir'],
      ],
      'γλύφω',
    ),
    'γλυφοντεσ': (
      [
        ['esculpir'],
      ],
      'γλύφω',
    ),
    'γλυψαι': (
      [
        ['esculpir'],
      ],
      'γλύφω',
    ),
    'κατασκιοσ': (
      [
        ['sombrio'],
      ],
      'κατάσκιος',
    ),
    'κατασκιον': (
      [
        ['sombrio'],
      ],
      'κατάσκιος',
    ),
    'κατασκιου': (
      [
        ['sombrio'],
      ],
      'κατάσκιος',
    ),
    'κατασκιων': (
      [
        ['sombrio'],
      ],
      'κατάσκιος',
    ),
    'επτακαιδεκατοσ': (
      [
        ['decimossétimo'],
      ],
      'ἑπτακαιδέκατος',
    ),
    'επτακαιδεκατω': (
      [
        ['decimossétimo'],
      ],
      'ἑπτακαιδέκατος',
    ),
    'χειμερινοσ': (
      [
        ['invernal'],
      ],
      'χειμερινός',
    ),
    'χειμερινη': (
      [
        ['invernal'],
      ],
      'χειμερινός',
    ),
    'χειμερινον': (
      [
        ['invernal'],
      ],
      'χειμερινός',
    ),
    'χειμερινω': (
      [
        ['invernal'],
      ],
      'χειμερινός',
    ),
    'κλιμακισ': (
      [
        ['escada'],
      ],
      'κλιμακίς',
    ),
    'κλιμακασ': (
      [
        ['escada'],
      ],
      'κλιμακίς',
    ),
    'κλιμακοσ': (
      [
        ['escada'],
      ],
      'κλιμακίς',
    ),
    'κλιμαξ': (
      [
        ['escada'],
      ],
      'κλιμακίς',
    ),
    'κλιμακων': (
      [
        ['escada'],
      ],
      'κλιμακίς',
    ),
    'δεικνυμι': (
      [
        ['mostrar'],
      ],
      'δείκνυμι',
    ),
    'επεδειξε': (
      [
        ['mostrar'],
      ],
      'δείκνυμι',
    ),
    'επεδειξεν': (
      [
        ['mostrar'],
      ],
      'δείκνυμι',
    ),
    'επιδειξωμεθα': (
      [
        ['mostrar'],
      ],
      'δείκνυμι',
    ),
    'αμυθητοσ': (
      [
        ['inumerável'],
      ],
      'ἀμὐθητος',
    ),
    'αμυθητουσ': (
      [
        ['inumerável'],
      ],
      'ἀμὐθητος',
    ),
    'αμυθητων': (
      [
        ['inumerável'],
      ],
      'ἀμὐθητος',
    ),
    'αμυθητα': (
      [
        ['inumerável'],
      ],
      'ἀμὐθητος',
    ),
    'ενοπλοσ': (
      [
        ['armado'],
      ],
      'ἔνοπλος',
    ),
    'ενοπλου': (
      [
        ['armado'],
      ],
      'ἔνοπλος',
    ),
    'ενοπλουσ': (
      [
        ['armado'],
      ],
      'ἔνοπλος',
    ),
    'ενοπλων': (
      [
        ['armado'],
      ],
      'ἔνοπλος',
    ),
    'ενοπλοι': (
      [
        ['armado'],
      ],
      'ἔνοπλος',
    ),
    'θεσμοσ': (
      [
        ['lei'],
      ],
      'θεσμός',
    ),
    'θεσμουσ': (
      [
        ['lei'],
      ],
      'θεσμός',
    ),
    'θεσμον': (
      [
        ['lei'],
      ],
      'θεσμός',
    ),
    'θεσμων': (
      [
        ['lei'],
      ],
      'θεσμός',
    ),
    'αθανατοσ': (
      [
        ['imortal'],
      ],
      'ἀθάνατος',
    ),
    'αθανατου': (
      [
        ['imortal'],
      ],
      'ἀθάνατος',
    ),
    'αθανατουσ': (
      [
        ['imortal'],
      ],
      'ἀθάνατος',
    ),
    'εαρ': (
      [
        ['primavera'],
      ],
      'ἔαρ',
    ),
    'εαρι': (
      [
        ['primavera'],
      ],
      'ἔαρ',
    ),
    'εαροσ': (
      [
        ['primavera'],
      ],
      'ἔαρ',
    ),
    'πτερωτοσ': (
      [
        ['alado'],
      ],
      'πτερωτός',
    ),
    'πτερωτα': (
      [
        ['alado'],
      ],
      'πτερωτός',
    ),
    'πτερωτοι': (
      [
        ['alado'],
      ],
      'πτερωτός',
    ),
    'πτερωτου': (
      [
        ['alado'],
      ],
      'πτερωτός',
    ),
    'πτερωτον': (
      [
        ['alado'],
      ],
      'πτερωτός',
    ),
    'λυπηροσ': (
      [
        ['triste'],
      ],
      'λυπηρός',
    ),
    'λυπηρου': (
      [
        ['triste'],
      ],
      'λυπηρός',
    ),
    'λυπηρα': (
      [
        ['triste'],
      ],
      'λυπηρός',
    ),
    'λυπηρον': (
      [
        ['triste'],
      ],
      'λυπηρός',
    ),
    'βασκανοσ': (
      [
        ['invejoso'],
      ],
      'βάσκανος',
    ),
    'βασκανου': (
      [
        ['invejoso'],
      ],
      'βάσκανος',
    ),
    'βασκανω': (
      [
        ['invejoso'],
      ],
      'βάσκανος',
    ),
    'χαρμονη': (
      [
        ['alegria'],
      ],
      'χαρμονή',
    ),
    'χαρμονην': (
      [
        ['alegria'],
      ],
      'χαρμονή',
    ),
    'χαρμονησ': (
      [
        ['alegria'],
      ],
      'χαρμονή',
    ),
    'ποθεω': (
      [
        ['desejar'],
      ],
      'ποθέω',
    ),
    'ποθησατε': (
      [
        ['desejar'],
      ],
      'ποθέω',
    ),
    'ποθει': (
      [
        ['desejar'],
      ],
      'ποθέω',
    ),
    'ποθουσα': (
      [
        ['desejar'],
      ],
      'ποθέω',
    ),
    'ποθουσιν': (
      [
        ['desejar'],
      ],
      'ποθέω',
    ),
    'φυγαδισ': (
      [
        ['fugitivo'],
      ],
      'φύγαδις',
    ),
    'φυγαδα': (
      [
        ['fugitivo'],
      ],
      'φύγαδις',
    ),
    'φυγαδασ': (
      [
        ['fugitivo'],
      ],
      'φύγαδις',
    ),
    'φυγαδεσ': (
      [
        ['fugitivo'],
      ],
      'φύγαδις',
    ),
    'ρυθμοσ': (
      [
        ['ritmo'],
      ],
      'ῥυθμός',
    ),
    'ρυθμοι': (
      [
        ['ritmo'],
      ],
      'ῥυθμός',
    ),
    'ρυθμου': (
      [
        ['ritmo'],
      ],
      'ῥυθμός',
    ),
    'ρυθμον': (
      [
        ['ritmo'],
      ],
      'ῥυθμός',
    ),
    'βελτιστοσ': (
      [
        ['ótimo'],
      ],
      'βέλτιστος',
    ),
    'βελτιστα': (
      [
        ['ótimo'],
      ],
      'βέλτιστος',
    ),
    'βελτιστου': (
      [
        ['ótimo'],
      ],
      'βέλτιστος',
    ),
    'βελτιστη': (
      [
        ['ótimo'],
      ],
      'βέλτιστος',
    ),
    'διεκβολη': (
      [
        ['saída'],
      ],
      'διεκβολή',
    ),
    'διεκβολασ': (
      [
        ['saída'],
      ],
      'διεκβολή',
    ),
    'διεκβολην': (
      [
        ['saída'],
      ],
      'διεκβολή',
    ),
    'διεκβολησ': (
      [
        ['saída'],
      ],
      'διεκβολή',
    ),
    'ιπποδρομοσ': (
      [
        ['hipódromo'],
      ],
      'ἱππόδρομος',
    ),
    'ιπποδρομου': (
      [
        ['hipódromo'],
      ],
      'ἱππόδρομος',
    ),
    'ιπποδρομω': (
      [
        ['hipódromo'],
      ],
      'ἱππόδρομος',
    ),
    'ιπποδρομον': (
      [
        ['hipódromo'],
      ],
      'ἱππόδρομος',
    ),
    'επιτεινω': (
      [
        ['esticar'],
      ],
      'ἐπιτείνω',
    ),
    'επετεινον': (
      [
        ['esticar'],
      ],
      'ἐπιτείνω',
    ),
    'επιτεινεται': (
      [
        ['esticar'],
      ],
      'ἐπιτείνω',
    ),
    'επιτεινουσα': (
      [
        ['esticar'],
      ],
      'ἐπιτείνω',
    ),
    'επιτεινομενοσ': (
      [
        ['esticar'],
      ],
      'ἐπιτείνω',
    ),
    'εννοεω': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'ενενοηθησ': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'εννοηθητε': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'εννοηθησεται': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'εννοηθη': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'εννοησον': (
      [
        ['perceber'],
      ],
      'ἐννοέω',
    ),
    'καπνιζω': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπνιζον': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπνιζονται': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπνιζομενη': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπνιζομενων': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπνιζομενοσ': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'ραφιδιν': (
      [
        ['Refidim'],
      ],
      'Ῥαφιδίν',
    ),
    'αφεστηκεν': (
      [
        ['afastar'],
      ],
      'ἀφίστημι',
    ),
    'αφεστηκοσ': (
      [
        ['afastar'],
      ],
      'ἀφίστημι',
    ),
    'βασανιστηρια': (
      [
        ['tortura'],
      ],
      'βασανιστήριον',
    ),
    'βασανιστηριων': (
      [
        ['tortura'],
      ],
      'βασανιστήριον',
    ),
    'εφορα': (
      [
        ['vigiar'],
      ],
      'ἐφοράω',
    ),
    'κινναμωμον': (
      [
        ['canela'],
      ],
      'κιννάμωμον',
    ),
    'κινναμωμω': (
      [
        ['canela'],
      ],
      'κιννάμωμον',
    ),
    'κινναμωμου': (
      [
        ['canela'],
      ],
      'κιννάμωμον',
    ),
    'προπεπτωκοτων': (
      [
        ['cair'],
      ],
      'πίπτω',
    ),
    'διαπεπτωκοτα': (
      [
        ['cair'],
      ],
      'πίπτω',
    ),
    'προπεπτωκοτα': (
      [
        ['cair'],
      ],
      'πίπτω',
    ),
    'εποψομαι': (
      [
        ['ver'],
      ],
      'ἐποράω',
    ),
    'εποψη': (
      [
        ['ver'],
      ],
      'ἐποράω',
    ),
    'εποψεται': (
      [
        ['ver'],
      ],
      'ἐποράω',
    ),
    'εποψονται': (
      [
        ['ver'],
      ],
      'ἐποράω',
    ),
    'υπερασπιζων': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'υπερασπιζω': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'υπερασπιζοντα': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'υπερασπιζοντασ': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'υπερασπιζει': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'περιοντοσ': (
      [
        ['sobrar'],
      ],
      'περίειμι',
    ),
    'περιουσαν': (
      [
        ['sobrar'],
      ],
      'περίειμι',
    ),
    'περιον': (
      [
        ['sobrar'],
      ],
      'περίειμι',
    ),
    'περιοντεσ': (
      [
        ['sobrar'],
      ],
      'περίειμι',
    ),
    'περιθεσθαι': (
      [
        ['pôr'],
      ],
      'τίθημι',
    ),
    'καταδειξασ': (
      [
        ['mostrar'],
      ],
      'καταδείκνυμι',
    ),
    'κατεδειξεν': (
      [
        ['mostrar'],
      ],
      'καταδείκνυμι',
    ),
    // Lote LXX sem significado (22)
    'κατωδυνοσ': (
      [
        ['doloroso'],
      ],
      'κατώδυνος',
    ),
    'οφνισ': (
      [
        ['Hofni'],
      ],
      'ὀφνίς',
    ),
    'οφνι': (
      [
        ['Hofni'],
      ],
      'ὀφνίς',
    ),
    'ζυμωτοσ': (
      [
        ['fermentado'],
      ],
      'ζυμωτός',
    ),
    'ζυμωτον': (
      [
        ['fermentado'],
      ],
      'ζυμωτός',
    ),
    'αποπτωμα': (
      [
        ['queda'],
      ],
      'ἀπόπτωμα',
    ),
    'μολιβοσ': (
      [
        ['chumbo'],
      ],
      'μόλιβος',
    ),
    'ενατοσ': (
      [
        ['nono'],
      ],
      'ἔνατος',
    ),
    'πετρινοσ': (
      [
        ['pétreo'],
      ],
      'πέτρινος',
    ),
    'πετρινασ': (
      [
        ['pétreo'],
      ],
      'πέτρινος',
    ),
    'εργαλειον': (
      [
        ['ferramenta'],
      ],
      'ἐργαλεῖον',
    ),
    'εργαλεια': (
      [
        ['ferramenta'],
      ],
      'ἐργαλεῖον',
    ),
    'υφασμα': (
      [
        ['tecido'],
      ],
      'ὕφασμα',
    ),
    'λυσιτελεω': (
      [
        ['aproveitar'],
      ],
      'λυσιτελέω',
    ),
    'λυσιτελει': (
      [
        ['aproveitar'],
      ],
      'λυσιτελέω',
    ),
    'αναλωσισ': (
      [
        ['despesa'],
      ],
      'ἀνάλωσις',
    ),
    'αναλωσιν': (
      [
        ['despesa'],
      ],
      'ἀνάλωσις',
    ),
    'αυτοκρατωρ': (
      [
        ['imperador'],
      ],
      'αὐτοκράτωρ',
    ),
    'θυσιασμα': (
      [
        ['sacrifício'],
      ],
      'θυσίασμα',
    ),
    'κραταιωμα': (
      [
        ['fortaleza'],
      ],
      'κραταίωμα',
    ),
    'παγετοσ': (
      [
        ['geada'],
      ],
      'παγετός',
    ),
    'παγετω': (
      [
        ['geada'],
      ],
      'παγετός',
    ),
    'ατιμωρητοσ': (
      [
        ['impune'],
      ],
      'ἀτιμώρητος',
    ),
    'αδελφιδεοσ': (
      [
        ['irmãozinho'],
      ],
      'ἀδελφιδέος',
    ),
    'αδελφιδε': (
      [
        ['irmãozinho'],
      ],
      'ἀδελφιδέος',
    ),
    'ζηλοτυπια': (
      [
        ['ciúme'],
      ],
      'ζηλοτυπία',
    ),
    'ζηλοτυπιασ': (
      [
        ['ciúme'],
      ],
      'ζηλοτυπία',
    ),
    'αρρωστημα': (
      [
        ['doença'],
      ],
      'ἀρρώστημα',
    ),
    'ολοκαρπωμα': (
      [
        ['holocausto'],
      ],
      'ὁλοκάρπωμα',
    ),
    'τηλαυγησ': (
      [
        ['brilhante'],
      ],
      'τηλαυγής',
    ),
    'αγιαστηριον': (
      [
        ['santuário'],
      ],
      'ἁγιαστήριον',
    ),
    'φερνη': (
      [
        ['dote'],
      ],
      'φερνή',
    ),
    'φερνησ': (
      [
        ['dote'],
      ],
      'φερνή',
    ),
    'διαμετρησισ': (
      [
        ['medição'],
      ],
      'διαμέτρησις',
    ),
    'διαμετρησιν': (
      [
        ['medição'],
      ],
      'διαμέτρησις',
    ),
    'εγγλυφω': (
      [
        ['gravar'],
      ],
      'ἐγγλύφω',
    ),
    'εγλυψαν': (
      [
        ['gravar'],
      ],
      'ἐγγλύφω',
    ),
    'εγλυψεν': (
      [
        ['gravar'],
      ],
      'ἐγγλύφω',
    ),
    'αιτησισ': (
      [
        ['pedido'],
      ],
      'αἴτησις',
    ),
    'αιτησιν': (
      [
        ['pedido'],
      ],
      'αἴτησις',
    ),
    'παστοφοριον': (
      [
        ['câmara'],
      ],
      'παστοφόριον',
    ),
    'παστοφοριοισ': (
      [
        ['câmara'],
      ],
      'παστοφόριον',
    ),
    'ενεχυρωσ': (
      [
        ['penhor'],
      ],
      'ἐνεχύρως',
    ),
    'ενεχυρον': (
      [
        ['penhor'],
      ],
      'ἐνεχύρως',
    ),
    'ενεχυρω': (
      [
        ['penhor'],
      ],
      'ἐνεχύρως',
    ),
    'καρταλλοσ': (
      [
        ['cesto'],
      ],
      'κάρταλλος',
    ),
    'καρταλλον': (
      [
        ['cesto'],
      ],
      'κάρταλλος',
    ),
    'καρταλλω': (
      [
        ['cesto'],
      ],
      'κάρταλλος',
    ),
    'μεταβολη': (
      [
        ['mudança'],
      ],
      'μεταβολή',
    ),
    'μεταβολησ': (
      [
        ['mudança'],
      ],
      'μεταβολή',
    ),
    'παραλογισμοσ': (
      [
        ['engano'],
      ],
      'παραλογισμός',
    ),
    'παραλογισμοι': (
      [
        ['engano'],
      ],
      'παραλογισμός',
    ),
    'παραλογισμω': (
      [
        ['engano'],
      ],
      'παραλογισμός',
    ),
    'ευωχια': (
      [
        ['banquete'],
      ],
      'εὐωχία',
    ),
    'ευωχιασ': (
      [
        ['banquete'],
      ],
      'εὐωχία',
    ),
    'διαβιβαζω': (
      [
        ['transportar'],
      ],
      'διαβιβάζω',
    ),
    'διαβιβασετε': (
      [
        ['transportar'],
      ],
      'διαβιβάζω',
    ),
    'διεβιβασεν': (
      [
        ['transportar'],
      ],
      'διαβιβάζω',
    ),
    'βουλευτηριοσ': (
      [
        ['conselho'],
      ],
      'βουλευτήριος',
    ),
    'βουλευτηριον': (
      [
        ['conselho'],
      ],
      'βουλευτήριος',
    ),
    'βουλευτηριω': (
      [
        ['conselho'],
      ],
      'βουλευτήριος',
    ),
    'υπερμαχοσ': (
      [
        ['campeão'],
      ],
      'ὑπέρμαχος',
    ),
    'υπερμαχον': (
      [
        ['campeão'],
      ],
      'ὑπέρμαχος',
    ),
    'απροσδοκητοσ': (
      [
        ['inesperado'],
      ],
      'ἀπροσδόκητος',
    ),
    'απροσδοκητον': (
      [
        ['inesperado'],
      ],
      'ἀπροσδόκητος',
    ),
    'αλογιστοσ': (
      [
        ['irracional'],
      ],
      'ἀλόγιστος',
    ),
    'αλογιστον': (
      [
        ['irracional'],
      ],
      'ἀλόγιστος',
    ),
    'ευλογιστια': (
      [
        ['prudência'],
      ],
      'εὐλογιστία',
    ),
    'ευλογιστιασ': (
      [
        ['prudência'],
      ],
      'εὐλογιστία',
    ),
    'μιτρα': (
      [
        ['turbante'],
      ],
      'μίτρα',
    ),
    'μιτρασ': (
      [
        ['turbante'],
      ],
      'μίτρα',
    ),
    'εκτεμνω': (
      [
        ['cortar'],
      ],
      'ἐκτέμνω',
    ),
    'εκτεμειν': (
      [
        ['cortar'],
      ],
      'ἐκτέμνω',
    ),
    'εκτεμων': (
      [
        ['cortar'],
      ],
      'ἐκτέμνω',
    ),
    'βλεφαρισ': (
      [
        ['cílio'],
      ],
      'βλεφαρίς',
    ),
    'βλεφαρα': (
      [
        ['cílio'],
      ],
      'βλεφαρίς',
    ),
    'βλεφαρων': (
      [
        ['cílio'],
      ],
      'βλεφαρίς',
    ),
    'βακτηρια': (
      [
        ['bordão'],
      ],
      'βακτηρία',
    ),
    'βακτηριασ': (
      [
        ['bordão'],
      ],
      'βακτηρία',
    ),
    'ακηδια': (
      [
        ['desânimo'],
      ],
      'ἀκηδία',
    ),
    'ακηδιασ': (
      [
        ['desânimo'],
      ],
      'ἀκηδία',
    ),
    'ακηδιων': (
      [
        ['desânimo'],
      ],
      'ἀκηδία',
    ),
    'αποσταζω': (
      [
        ['pingar'],
      ],
      'ἀποστάζω',
    ),
    'αποσταζει': (
      [
        ['pingar'],
      ],
      'ἀποστάζω',
    ),
    'αποσταζουσιν': (
      [
        ['pingar'],
      ],
      'ἀποστάζω',
    ),
    'κιβδηλοσ': (
      [
        ['falso'],
      ],
      'κίβδηλος',
    ),
    'κιβδηλα': (
      [
        ['falso'],
      ],
      'κίβδηλος',
    ),
    'κιβδηλον': (
      [
        ['falso'],
      ],
      'κίβδηλος',
    ),
    'τελευταιοσ': (
      [
        ['último'],
      ],
      'τελευταῖος',
    ),
    'τελευταια': (
      [
        ['último'],
      ],
      'τελευταῖος',
    ),
    'τελευταιον': (
      [
        ['último'],
      ],
      'τελευταῖος',
    ),
    'λαμπτηρ': (
      [
        ['lâmpada'],
      ],
      'λαμπτήρ',
    ),
    'λαμπτηρα': (
      [
        ['lâmpada'],
      ],
      'λαμπτήρ',
    ),
    'τοκετοσ': (
      [
        ['parto'],
      ],
      'τοκετός',
    ),
    'τοκετου': (
      [
        ['parto'],
      ],
      'τοκετός',
    ),
    'τοκετω': (
      [
        ['parto'],
      ],
      'τοκετός',
    ),
    'προσοχη': (
      [
        ['atenção'],
      ],
      'προσοχή',
    ),
    'προσοχησ': (
      [
        ['atenção'],
      ],
      'προσοχή',
    ),
    'υπερασπισμοσ': (
      [
        ['defesa'],
      ],
      'ὑπερασπισμός',
    ),
    'υπερασπισμον': (
      [
        ['defesa'],
      ],
      'ὑπερασπισμός',
    ),
    'εκβαινω': (
      [
        ['sair'],
      ],
      'ἐκβαίνω',
    ),
    'εκβαινει': (
      [
        ['sair'],
      ],
      'ἐκβαίνω',
    ),
    'εκβαινων': (
      [
        ['sair'],
      ],
      'ἐκβαίνω',
    ),
    'πεταννυμι': (
      [
        ['estender'],
      ],
      'πετάννυμι',
    ),
    'πετασθησομαι': (
      [
        ['estender'],
      ],
      'πετάννυμι',
    ),
    'εξεπετασεν': (
      [
        ['estender'],
      ],
      'πετάννυμι',
    ),
    'στυγνοσ': (
      [
        ['sombrio'],
      ],
      'στυγνός',
    ),
    'στυγνην': (
      [
        ['sombrio'],
      ],
      'στυγνός',
    ),
    'φρικτοσ': (
      [
        ['terrível'],
      ],
      'φρικτός',
    ),
    'φρικτοι': (
      [
        ['terrível'],
      ],
      'φρικτός',
    ),
    'φρικτα': (
      [
        ['terrível'],
      ],
      'φρικτός',
    ),
    'διασκορπισμοσ': (
      [
        ['dispersão'],
      ],
      'διασκορπισμός',
    ),
    'διασκορπισμον': (
      [
        ['dispersão'],
      ],
      'διασκορπισμός',
    ),
    'διασκορπισμω': (
      [
        ['dispersão'],
      ],
      'διασκορπισμός',
    ),
    'σφιγγω': (
      [
        ['apertar'],
      ],
      'σφίγγω',
    ),
    'συνεσφιγξεν': (
      [
        ['apertar'],
      ],
      'σφίγγω',
    ),
    'εσφιγξαν': (
      [
        ['apertar'],
      ],
      'σφίγγω',
    ),
    'λεαινα': (
      [
        ['leoa'],
      ],
      'λέαινα',
    ),
    'λεαινησ': (
      [
        ['leoa'],
      ],
      'λέαινα',
    ),
    'υδροφοροσ': (
      [
        ['aguadeiro'],
      ],
      'ὑδρόφορος',
    ),
    'υδροφοροι': (
      [
        ['aguadeiro'],
      ],
      'ὑδρόφορος',
    ),
    'υδροφορου': (
      [
        ['aguadeiro'],
      ],
      'ὑδρόφορος',
    ),
    'υδροφορουσ': (
      [
        ['aguadeiro'],
      ],
      'ὑδρόφορος',
    ),
    'μαια': (
      [
        ['parteira'],
      ],
      'μαῖα',
    ),
    'μαιασ': (
      [
        ['parteira'],
      ],
      'μαῖα',
    ),
    'κρεμαστοσ': (
      [
        ['suspenso'],
      ],
      'κρεμαστός',
    ),
    'κρεμαστα': (
      [
        ['suspenso'],
      ],
      'κρεμαστός',
    ),
    'κρεμαστον': (
      [
        ['suspenso'],
      ],
      'κρεμαστός',
    ),
    'αλοιφη': (
      [
        ['unguento'],
      ],
      'ἀλοιφή',
    ),
    'αλοιφην': (
      [
        ['unguento'],
      ],
      'ἀλοιφή',
    ),
    'αλοιφησ': (
      [
        ['unguento'],
      ],
      'ἀλοιφή',
    ),
    'αδολεσχια': (
      [
        ['meditação'],
      ],
      'ἀδολεσχία',
    ),
    'αδολεσχιασ': (
      [
        ['meditação'],
      ],
      'ἀδολεσχία',
    ),
    'νυκτικοραξ': (
      [
        ['coruja'],
      ],
      'νυκτικόραξ',
    ),
    'νυκτικορακα': (
      [
        ['coruja'],
      ],
      'νυκτικόραξ',
    ),
    'σκιαω': (
      [
        ['sombrear'],
      ],
      'σκιάω',
    ),
    'σκιασει': (
      [
        ['sombrear'],
      ],
      'σκιάω',
    ),
    'εσκιασαν': (
      [
        ['sombrear'],
      ],
      'σκιάω',
    ),
    'μελαθρα': (
      [
        ['teto'],
      ],
      'μελάθρα',
    ),
    'μελαθρον': (
      [
        ['teto'],
      ],
      'μελάθρα',
    ),
    'τετραινω': (
      [
        ['furar'],
      ],
      'τετραίνω',
    ),
    'τρησει': (
      [
        ['furar'],
      ],
      'τετραίνω',
    ),
    'ετρησεν': (
      [
        ['furar'],
      ],
      'τετραίνω',
    ),
    'ανηκοοσ': (
      [
        ['desobediente'],
      ],
      'ἀνήκοος',
    ),
    'ανηκοοι': (
      [
        ['desobediente'],
      ],
      'ἀνήκοος',
    ),
    'αβραν': (
      [
        ['serva'],
      ],
      'ἅβρα',
    ),
    // Lote LXX sem significado (23)
    'ταχυνω': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'ταχυνει': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'ταχυνασ': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'ταχυνατε': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'απημαντοσ': (
      [
        ['inofensivo'],
      ],
      'ἀπήμαντος',
    ),
    'απημαντον': (
      [
        ['inofensivo'],
      ],
      'ἀπήμαντος',
    ),
    'απημαντουσ': (
      [
        ['inofensivo'],
      ],
      'ἀπήμαντος',
    ),
    'συναναστροφη': (
      [
        ['convívio'],
      ],
      'συναναστροφή',
    ),
    'συναναστροφην': (
      [
        ['convívio'],
      ],
      'συναναστροφή',
    ),
    'συναναστροφησ': (
      [
        ['convívio'],
      ],
      'συναναστροφή',
    ),
    'στοργη': (
      [
        ['afeição'],
      ],
      'στοργή',
    ),
    'στοργην': (
      [
        ['afeição'],
      ],
      'στοργή',
    ),
    'ευοδοσ': (
      [
        ['próspero'],
      ],
      'εὔοδος',
    ),
    'ευοδα': (
      [
        ['próspero'],
      ],
      'εὔοδος',
    ),
    'ευοδοι': (
      [
        ['próspero'],
      ],
      'εὔοδος',
    ),
    'καλοκαγαθια': (
      [
        ['excelência'],
      ],
      'καλοκἀγαθία',
    ),
    'καλοκαγαθιασ': (
      [
        ['excelência'],
      ],
      'καλοκἀγαθία',
    ),
    'καταπελτησ': (
      [
        ['catapulta'],
      ],
      'καταπέλτης',
    ),
    'καταπελτασ': (
      [
        ['catapulta'],
      ],
      'καταπέλτης',
    ),
    'καταπελτην': (
      [
        ['catapulta'],
      ],
      'καταπέλτης',
    ),
    'καταπελτη': (
      [
        ['catapulta'],
      ],
      'καταπέλτης',
    ),
    'βρομοσ': (
      [
        ['estrondo'],
      ],
      'βρόμος',
    ),
    'βρομον': (
      [
        ['estrondo'],
      ],
      'βρόμος',
    ),
    'βρομω': (
      [
        ['estrondo'],
      ],
      'βρόμος',
    ),
    'προσνοεω': (
      [
        ['prever'],
      ],
      'προσνοέω',
    ),
    'προσενοησα': (
      [
        ['prever'],
      ],
      'προσνοέω',
    ),
    'προσνοησει': (
      [
        ['prever'],
      ],
      'προσνοέω',
    ),
    'προσνοησω': (
      [
        ['prever'],
      ],
      'προσνοέω',
    ),
    'δειλαιοσ': (
      [
        ['covarde'],
      ],
      'δείλαιος',
    ),
    'δειλαια': (
      [
        ['covarde'],
      ],
      'δείλαιος',
    ),
    'δειλαιοι': (
      [
        ['covarde'],
      ],
      'δείλαιος',
    ),
    'κυμαινω': (
      [
        ['ondular'],
      ],
      'κυμαίνω',
    ),
    'κυμαινουσα': (
      [
        ['ondular'],
      ],
      'κυμαίνω',
    ),
    'κυμαινουσιν': (
      [
        ['ondular'],
      ],
      'κυμαίνω',
    ),
    'κυμαινουσησ': (
      [
        ['ondular'],
      ],
      'κυμαίνω',
    ),
    'κτηνοτροφοσ': (
      [
        ['pecuarista'],
      ],
      'κτηνότροφος',
    ),
    'κτηνοτροφοι': (
      [
        ['pecuarista'],
      ],
      'κτηνότροφος',
    ),
    'κτηνοτροφων': (
      [
        ['pecuarista'],
      ],
      'κτηνότροφος',
    ),
    'σκιαζω': (
      [
        ['sombrear'],
      ],
      'σκιάζω',
    ),
    'συσκιαζοντεσ': (
      [
        ['sombrear'],
      ],
      'σκιάζω',
    ),
    'συσκιαζοντοσ': (
      [
        ['sombrear'],
      ],
      'σκιάζω',
    ),
    'εσκιαζον': (
      [
        ['sombrear'],
      ],
      'σκιάζω',
    ),
    'αναγιγνωσκω': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'ανεγνων': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'ανεγιγνωσκεν': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'ανεγνωσθη': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'ανεγνωσθησαν': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'πασσω': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'πασσει': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'πασσοντοσ': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'πασσων': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'πασατω': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'ορμισκοσ': (
      [
        ['colar'],
      ],
      'ὁρμίσκος',
    ),
    'ορμισκοι': (
      [
        ['colar'],
      ],
      'ὁρμίσκος',
    ),
    'ορμισκον': (
      [
        ['colar'],
      ],
      'ὁρμίσκος',
    ),
    'ορμισκω': (
      [
        ['colar'],
      ],
      'ὁρμίσκος',
    ),
    'ονειροσ': (
      [
        ['sonho'],
      ],
      'ὄνειρος',
    ),
    'ονειρων': (
      [
        ['sonho'],
      ],
      'ὄνειρος',
    ),
    'ονειρω': (
      [
        ['sonho'],
      ],
      'ὄνειρος',
    ),
    'ονειροι': (
      [
        ['sonho'],
      ],
      'ὄνειρος',
    ),
    'ονειρον': (
      [
        ['sonho'],
      ],
      'ὄνειρος',
    ),
    'τρεπω': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'τρεψομαι': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'τραπησεται': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'τρεπομενοσ': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'ετρεψε': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'απληστοσ': (
      [
        ['insaciável'],
      ],
      'ἄπληστος',
    ),
    'απληστου': (
      [
        ['insaciável'],
      ],
      'ἄπληστος',
    ),
    'απληστω': (
      [
        ['insaciável'],
      ],
      'ἄπληστος',
    ),
    'απληστοι': (
      [
        ['insaciável'],
      ],
      'ἄπληστος',
    ),
    'συναντη': (
      [
        ['encontro'],
      ],
      'συναντή',
    ),
    'συναντην': (
      [
        ['encontro'],
      ],
      'συναντή',
    ),
    'κεδρον': (
      [
        ['cedro'],
      ],
      'κέδρον',
    ),
    'κεδροισ': (
      [
        ['cedro'],
      ],
      'κέδρον',
    ),
    'εννεακαιδεκατοσ': (
      [
        ['decimonono'],
      ],
      'ἐννεακαιδέκατος',
    ),
    'κυκλωμα': (
      [
        ['círculo'],
      ],
      'κύκλωμα',
    ),
    'διηγημα': (
      [
        ['narrativa'],
      ],
      'διήγημα',
    ),
    'ραμνοσ': (
      [
        ['espinheiro'],
      ],
      'ῥάμνος',
    ),
    'επιφυλλισ': (
      [
        ['restos'],
      ],
      'ἐπιφυλλίς',
    ),
    'ασυνθεσια': (
      [
        ['desacordo'],
      ],
      'ἀσυνθεσία',
    ),
    'προτερημα': (
      [
        ['vantagem'],
      ],
      'προτέρημα',
    ),
    'απαιτησισ': (
      [
        ['exigência'],
      ],
      'ἀπαίτησις',
    ),
    'απαιτησιν': (
      [
        ['exigência'],
      ],
      'ἀπαίτησις',
    ),
    'σμηγμα': (
      [
        ['sabão'],
      ],
      'σμῆγμα',
    ),
    'κωνωπιον': (
      [
        ['mosquiteiro'],
      ],
      'κωνώπιον',
    ),
    'πρωτοκουρια': (
      [
        ['primogenitura'],
      ],
      'πρωτοκουρία',
    ),
    'πρωτοκουριασ': (
      [
        ['primogenitura'],
      ],
      'πρωτοκουρία',
    ),
    'διοικησισ': (
      [
        ['administração'],
      ],
      'διοίκησις',
    ),
    'διοικησιν': (
      [
        ['administração'],
      ],
      'διοίκησις',
    ),
    'εκλογιστησ': (
      [
        ['contador'],
      ],
      'ἐκλογιστής',
    ),
    'εμπειρω': (
      [
        ['experimentar'],
      ],
      'ἐμπείρω',
    ),
    'καταστρατοπεδευω': (
      [
        ['acampar'],
      ],
      'καταστρατοπεδεύω',
    ),
    'κατεστρατοπεδευσαν': (
      [
        ['acampar'],
      ],
      'καταστρατοπεδεύω',
    ),
    'κονια': (
      [
        ['cal'],
      ],
      'κονία',
    ),
    'πορπη': (
      [
        ['fivela'],
      ],
      'πόρπη',
    ),
    'πορπην': (
      [
        ['fivela'],
      ],
      'πόρπη',
    ),
    'φρουριον': (
      [
        ['fortaleza'],
      ],
      'φρούριον',
    ),
    'φιλοπατωρ': (
      [
        ['Filopátor'],
      ],
      'φιλοπάτωρ',
    ),
    'κωλυτικοσ': (
      [
        ['impeditivo'],
      ],
      'κωλυτικός',
    ),
    'κωλυτικων': (
      [
        ['impeditivo'],
      ],
      'κωλυτικός',
    ),
    'γυμνωσισ': (
      [
        ['exposição'],
      ],
      'γύμνωσις',
    ),
    'γυμνωσιν': (
      [
        ['exposição'],
      ],
      'γύμνωσις',
    ),
    'εναντιοομαι': (
      [
        ['opor'],
      ],
      'ἐναντιόομαι',
    ),
    'εναντιουται': (
      [
        ['opor'],
      ],
      'ἐναντιόομαι',
    ),
    'αλαστοροσ': (
      [
        ['vingador'],
      ],
      'ἀλάστορος',
    ),
    'αλαστορα': (
      [
        ['vingador'],
      ],
      'ἀλάστορος',
    ),
    'ανονητοσ': (
      [
        ['inútil'],
      ],
      'ἀνόνητος',
    ),
    'ανονητοι': (
      [
        ['inútil'],
      ],
      'ἀνόνητος',
    ),
    'γερασ': (
      [
        ['prêmio'],
      ],
      'γέρας',
    ),
    'κημοσ': (
      [
        ['focinho'],
      ],
      'κημός',
    ),
    'κημω': (
      [
        ['focinho'],
      ],
      'κημός',
    ),
    'ολισθημα': (
      [
        ['escorregão'],
      ],
      'ὀλίσθημα',
    ),
    'κρυφια': (
      [
        ['segredo'],
      ],
      'κρυφία',
    ),
    'βεβηλωσισ': (
      [
        ['profanação'],
      ],
      'βεβήλωσις',
    ),
    'βεβηλωσιν': (
      [
        ['profanação'],
      ],
      'βεβήλωσις',
    ),
    'αιθιοπια': (
      [
        ['Etiópia'],
      ],
      'Αἰθιοπία',
    ),
    'διατριβη': (
      [
        ['demora'],
      ],
      'διατριβή',
    ),
    'γλαυκοσ': (
      [
        ['glauco'],
      ],
      'γλαυκός',
    ),
    'γλαυκα': (
      [
        ['glauco'],
      ],
      'γλαυκός',
    ),
    'επιδοκα': (
      [
        ['esperado'],
      ],
      'ἐπίδοκα',
    ),
    'επιδοξοσ': (
      [
        ['esperado'],
      ],
      'ἐπίδοκα',
    ),
    'περασμοσ': (
      [
        ['passagem'],
      ],
      'περασμός',
    ),
    'λωμα': (
      [
        ['barra'],
      ],
      'λῶμα',
    ),
    'κροσοσ': (
      [
        ['franja'],
      ],
      'κροσός',
    ),
    'κροσσουσ': (
      [
        ['franja'],
      ],
      'κροσός',
    ),
    'γλυμμα': (
      [
        ['escultura'],
      ],
      'γλύμμα',
    ),
    'ραδαμνοσ': (
      [
        ['ramo'],
      ],
      'ῥάδαμνος',
    ),
    'στροβεω': (
      [
        ['rodar'],
      ],
      'στροβέω',
    ),
    'στροβησει': (
      [
        ['rodar'],
      ],
      'στροβέω',
    ),
    'κλωνοσ': (
      [
        ['ramo'],
      ],
      'κλῶνος',
    ),
    'κλωνεσ': (
      [
        ['ramo'],
      ],
      'κλῶνος',
    ),
    'καλυπτηρ': (
      [
        ['cobertura'],
      ],
      'καλυπτήρ',
    ),
    'καλυπτηρα': (
      [
        ['cobertura'],
      ],
      'καλυπτήρ',
    ),
    'φροντισ': (
      [
        ['cuidado'],
      ],
      'φροντίς',
    ),
    'αγονοσ': (
      [
        ['estéril'],
      ],
      'ἄγονος',
    ),
    'πολυπειροσ': (
      [
        ['experiente'],
      ],
      'πολύπειρος',
    ),
    'ιατρεια': (
      [
        ['cura'],
      ],
      'ἰατρεία',
    ),
    'αβροχια': (
      [
        ['seca'],
      ],
      'ἀβροχία',
    ),
    'αβροχιασ': (
      [
        ['seca'],
      ],
      'ἀβροχία',
    ),
    'ορτυγομητρα': (
      [
        ['codorna'],
      ],
      'ὀρτυγομήτρα',
    ),
    'ομαλισμοσ': (
      [
        ['nivelamento'],
      ],
      'ὁμαλισμός',
    ),
    'ομαλισμον': (
      [
        ['nivelamento'],
      ],
      'ὁμαλισμός',
    ),
    'κολοκυνθη': (
      [
        ['abóbora'],
      ],
      'κολοκύνθη',
    ),
    'φρυαγμα': (
      [
        ['relincho'],
      ],
      'φρύαγμα',
    ),
    'βοσκημα': (
      [
        ['pasto'],
      ],
      'βόσκημα',
    ),
    'φυτευμα': (
      [
        ['plantação'],
      ],
      'φύτευμα',
    ),
    'χελιδων': (
      [
        ['andorinha'],
      ],
      'χελιδών',
    ),
    'λυδοσ': (
      [
        ['lídio'],
      ],
      'Λυδός',
    ),
    'λυδοι': (
      [
        ['lídio'],
      ],
      'Λυδός',
    ),
    'υγρασια': (
      [
        ['umidade'],
      ],
      'ὑγρασία',
    ),
    'καρχηδονιοσ': (
      [
        ['cartaginês'],
      ],
      'Καρχηδόνιος',
    ),
    'καρχηδονιοι': (
      [
        ['cartaginês'],
      ],
      'Καρχηδόνιος',
    ),
    'διασαφησισ': (
      [
        ['explicação'],
      ],
      'διασάφησις',
    ),
    'υπερφερησ': (
      [
        ['superior'],
      ],
      'ὑπερφερής',
    ),
    'μασμα': (
      [
        ['Masma'],
      ],
      'μάσμα',
    ),
    'σαραβαρα': (
      [
        ['calças'],
      ],
      'σαράβαρα',
    ),
    'αρκευθινοσ': (
      [
        ['zimbro'],
      ],
      'ἀρκεύθινος',
    ),
    'αρκευθινων': (
      [
        ['zimbro'],
      ],
      'ἀρκεύθινος',
    ),
    'αρκευθινα': (
      [
        ['zimbro'],
      ],
      'ἀρκεύθινος',
    ),
    'περιμετροσ': (
      [
        ['perímetro'],
      ],
      'περίμετρος',
    ),
    'περιμετρον': (
      [
        ['perímetro'],
      ],
      'περίμετρος',
    ),
    'περιμετρω': (
      [
        ['perímetro'],
      ],
      'περίμετρος',
    ),
    'στρογγυλοσ': (
      [
        ['redondo'],
      ],
      'στρογγύλος',
    ),
    'στρογγυλην': (
      [
        ['redondo'],
      ],
      'στρογγύλος',
    ),
    'στρογγυλον': (
      [
        ['redondo'],
      ],
      'στρογγύλος',
    ),
    'συγκλειστοσ': (
      [
        ['fechado'],
      ],
      'συγκλειστός',
    ),
    'συγκλειστα': (
      [
        ['fechado'],
      ],
      'συγκλειστός',
    ),
    'συγκλειστον': (
      [
        ['fechado'],
      ],
      'συγκλειστός',
    ),
    'συσκιοσ': (
      [
        ['sombreado'],
      ],
      'σύσκιος',
    ),
    'συσκιου': (
      [
        ['sombreado'],
      ],
      'σύσκιος',
    ),
    'γαισοσ': (
      [
        ['lança'],
      ],
      'γαῖσος',
    ),
    'γαισω': (
      [
        ['lança'],
      ],
      'γαῖσος',
    ),
    'γαισον': (
      [
        ['lança'],
      ],
      'γαῖσος',
    ),
    'καλαμινοσ': (
      [
        ['cana'],
      ],
      'καλάμινος',
    ),
    'καλαμινη': (
      [
        ['cana'],
      ],
      'καλάμινος',
    ),
    'καλαμινην': (
      [
        ['cana'],
      ],
      'καλάμινος',
    ),
    'πελεκανοσ': (
      [
        ['pelicano'],
      ],
      'πελεκανός',
    ),
    'πελεκανα': (
      [
        ['pelicano'],
      ],
      'πελεκανός',
    ),
    'πελεκανι': (
      [
        ['pelicano'],
      ],
      'πελεκανός',
    ),
    'λαφυρα': (
      [
        ['despojo'],
      ],
      'λάφυρα',
    ),
    'λαφυρων': (
      [
        ['despojo'],
      ],
      'λάφυρα',
    ),
    'επιπονεω': (
      [
        ['penar'],
      ],
      'ἐπιπονέω',
    ),
    'επονεσα': (
      [
        ['penar'],
      ],
      'ἐπιπονέω',
    ),
    'επονεσαν': (
      [
        ['penar'],
      ],
      'ἐπιπονέω',
    ),
    'προσβαινω': (
      [
        ['aproximar'],
      ],
      'προσβαίνω',
    ),
    'προσβαινοντασ': (
      [
        ['aproximar'],
      ],
      'προσβαίνω',
    ),
    'προσβαινουσιν': (
      [
        ['aproximar'],
      ],
      'προσβαίνω',
    ),
    'φορολογια': (
      [
        ['imposto'],
      ],
      'φορολογία',
    ),
    'φορολογιασ': (
      [
        ['imposto'],
      ],
      'φορολογία',
    ),
    'ευφυησ': (
      [
        ['dotado'],
      ],
      'εὐφυής',
    ),
    'ευφυη': (
      [
        ['dotado'],
      ],
      'εὐφυής',
    ),
    'συνιστημι': (
      [
        ['consistir'],
      ],
      'συνίστημι',
    ),
    'συνεστηκεν': (
      [
        ['consistir'],
      ],
      'συνίστημι',
    ),
    'συνεστηκοσ': (
      [
        ['consistir'],
      ],
      'συνίστημι',
    ),
    'γρυζω': (
      [
        ['grunhir'],
      ],
      'γρύζω',
    ),
    'γρυξει': (
      [
        ['grunhir'],
      ],
      'γρύζω',
    ),
    'εγρυξεν': (
      [
        ['grunhir'],
      ],
      'γρύζω',
    ),
    'ευχερησ': (
      [
        ['fácil'],
      ],
      'εὐχερής',
    ),
    'ευχερεσ': (
      [
        ['fácil'],
      ],
      'εὐχερής',
    ),
    'υδραγωγω': (
      [
        ['aqueduto'],
      ],
      'ὑδραγωγός',
    ),
    'υδραγωγον': (
      [
        ['aqueduto'],
      ],
      'ὑδραγωγός',
    ),
    'υδραγωγοσ': (
      [
        ['aqueduto'],
      ],
      'ὑδραγωγός',
    ),
    'αδινου': (
      [
        ['Adim'],
      ],
      'Ἀδίν',
    ),
    'αδινα': (
      [
        ['Adim'],
      ],
      'Ἀδίν',
    ),
    'αδινων': (
      [
        ['Adim'],
      ],
      'Ἀδίν',
    ),
    'γυναικωνα': (
      [
        ['harém'],
      ],
      'γυναικών',
    ),
    'γυναικωνι': (
      [
        ['harém'],
      ],
      'γυναικών',
    ),
    'γυναικωνοσ': (
      [
        ['harém'],
      ],
      'γυναικών',
    ),
    'αυτοχθονεσ': (
      [
        ['autóctone'],
      ],
      'αὐτόχθονος',
    ),
    'αυτοχθονι': (
      [
        ['autóctone'],
      ],
      'αὐτόχθονος',
    ),
    'αυτοχθονων': (
      [
        ['autóctone'],
      ],
      'αὐτόχθονος',
    ),
    'καπνισαι': (
      [
        ['fumegar'],
      ],
      'καπνίζω',
    ),
    'καπτειν': (
      [
        ['devorar'],
      ],
      'κάπτω',
    ),
    'εισιεναι': (
      [
        ['entrar'],
      ],
      'εἴσειμι',
    ),
    'εισηει': (
      [
        ['entrar'],
      ],
      'εἴσειμι',
    ),
    'ανετραφην': (
      [
        ['criar'],
      ],
      'τρέφω',
    ),
    'διατραφη': (
      [
        ['criar'],
      ],
      'τρέφω',
    ),
    'διετραφησαν': (
      [
        ['criar'],
      ],
      'τρέφω',
    ),
    'θισβησ': (
      [
        ['Tisbe'],
      ],
      'Θισβή',
    ),
    'χαννα': (
      [
        ['Ana'],
      ],
      'Χάννα',
    ),
    'σαρων': (
      [
        ['Sarom'],
      ],
      'Σαρών',
    ),
    'εξεδειραν': (
      [
        ['tirar'],
      ],
      'ἐξαίρω',
    ),
    'λαψασιν': (
      [
        ['lamber'],
      ],
      'λάπτω',
    ),
    'βαβυλωνα': (
      [
        ['Babilônia'],
      ],
      'Βαβυλών',
    ),
    'αδωνια': (
      [
        ['Adonias'],
      ],
      'Ἀδωνίας',
    ),
    'βασανιτιν': (
      [
        ['Basã'],
      ],
      'Βασάν',
    ),
    'βασανιτισ': (
      [
        ['Basã'],
      ],
      'Βασάν',
    ),
    // Lote LXX sem significado (24)
    'στρατοπεδευω': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'εστρατοπεδευσαν': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'εστρατοπεδευσατε': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'κορι': (
      [
        ['menina'],
      ],
      'κόρι',
    ),
    'κοριου': (
      [
        ['menina'],
      ],
      'κόρι',
    ),
    'κοριον': (
      [
        ['menina'],
      ],
      'κόρι',
    ),
    'καυλοσ': (
      [
        ['talo'],
      ],
      'καυλός',
    ),
    'καυλον': (
      [
        ['talo'],
      ],
      'καυλός',
    ),
    'αυχμωδησ': (
      [
        ['seco'],
      ],
      'αὐχμώδης',
    ),
    'αυχμωδουσ': (
      [
        ['seco'],
      ],
      'αὐχμώδης',
    ),
    'αχατησ': (
      [
        ['ágata'],
      ],
      'ἀχάτης',
    ),
    'αχατην': (
      [
        ['ágata'],
      ],
      'ἀχάτης',
    ),
    'στερεω': (
      [
        ['privar'],
      ],
      'στερέω',
    ),
    'στερησει': (
      [
        ['privar'],
      ],
      'στερέω',
    ),
    'εστερησεν': (
      [
        ['privar'],
      ],
      'στερέω',
    ),
    'αλυσιδωτοσ': (
      [
        ['encadeado'],
      ],
      'ἁλυσιδωτός',
    ),
    'αλυσιδωτα': (
      [
        ['encadeado'],
      ],
      'ἁλυσιδωτός',
    ),
    'αλυσιδωτον': (
      [
        ['encadeado'],
      ],
      'ἁλυσιδωτός',
    ),
    'παντοδυναμοσ': (
      [
        ['onipotente'],
      ],
      'παντοδύναμος',
    ),
    'παντοδυναμον': (
      [
        ['onipotente'],
      ],
      'παντοδύναμος',
    ),
    'ευπρεπησ': (
      [
        ['decoroso'],
      ],
      'εὐπρεπής',
    ),
    'ευπρεπη': (
      [
        ['decoroso'],
      ],
      'εὐπρεπής',
    ),
    'καταδυναστεια': (
      [
        ['opressão'],
      ],
      'καταδυναστεία',
    ),
    'καταδυναστειασ': (
      [
        ['opressão'],
      ],
      'καταδυναστεία',
    ),
    'καθοδοσ': (
      [
        ['descida'],
      ],
      'κάθοδος',
    ),
    'καθοδουσ': (
      [
        ['descida'],
      ],
      'κάθοδος',
    ),
    'ευηκοοσ': (
      [
        ['obediente'],
      ],
      'εὐήκοος',
    ),
    'ευηκοα': (
      [
        ['obediente'],
      ],
      'εὐήκοος',
    ),
    'ευηκοον': (
      [
        ['obediente'],
      ],
      'εὐήκοος',
    ),
    'καρυα': (
      [
        ['noz'],
      ],
      'καρύα',
    ),
    'καρυασ': (
      [
        ['noz'],
      ],
      'καρύα',
    ),
    'προσδεκτοσ': (
      [
        ['aceitável'],
      ],
      'προσδεκτός',
    ),
    'προσδεκτοι': (
      [
        ['aceitável'],
      ],
      'προσδεκτός',
    ),
    'προσδεκτα': (
      [
        ['aceitável'],
      ],
      'προσδεκτός',
    ),
    'ευγνωστοσ': (
      [
        ['conhecido'],
      ],
      'εὔγνωστος',
    ),
    'ευγνωστοι': (
      [
        ['conhecido'],
      ],
      'εὔγνωστος',
    ),
    'πολιορκια': (
      [
        ['cerco'],
      ],
      'πολιορκία',
    ),
    'πολιορκιασ': (
      [
        ['cerco'],
      ],
      'πολιορκία',
    ),
    'διαπυροσ': (
      [
        ['ardente'],
      ],
      'διάπυρος',
    ),
    'διαπυρον': (
      [
        ['ardente'],
      ],
      'διάπυρος',
    ),
    'ευκαταφρονητοσ': (
      [
        ['desprezível'],
      ],
      'εὐκαταφρόνητος',
    ),
    'ευκαταφρονητον': (
      [
        ['desprezível'],
      ],
      'εὐκαταφρόνητος',
    ),
    'συναπτω': (
      [
        ['unir'],
      ],
      'συνάπτω',
    ),
    'συναπτειν': (
      [
        ['unir'],
      ],
      'συνάπτω',
    ),
    'συναπτοντεσ': (
      [
        ['unir'],
      ],
      'συνάπτω',
    ),
    'ιππασια': (
      [
        ['cavalaria'],
      ],
      'ἱππασία',
    ),
    'ιππασιασ': (
      [
        ['cavalaria'],
      ],
      'ἱππασία',
    ),
    'οικτροσ': (
      [
        ['piedoso'],
      ],
      'οἰκτρός',
    ),
    'οικτρα': (
      [
        ['piedoso'],
      ],
      'οἰκτρός',
    ),
    'οικτρον': (
      [
        ['piedoso'],
      ],
      'οἰκτρός',
    ),
    'κατατεινω': (
      [
        ['esticar'],
      ],
      'κατατείνω',
    ),
    'κατατεινομενοσ': (
      [
        ['esticar'],
      ],
      'κατατείνω',
    ),
    'κατατενει': (
      [
        ['esticar'],
      ],
      'κατατείνω',
    ),
    'ανανδροσ': (
      [
        ['covarde'],
      ],
      'ἄνανδρος',
    ),
    'ανανδροι': (
      [
        ['covarde'],
      ],
      'ἄνανδρος',
    ),
    'καρτερια': (
      [
        ['perseverança'],
      ],
      'καρτερία',
    ),
    'καρτεριασ': (
      [
        ['perseverança'],
      ],
      'καρτερία',
    ),
    'επικρατεια': (
      [
        ['domínio'],
      ],
      'ἐπικράτεια',
    ),
    'επικρατειασ': (
      [
        ['domínio'],
      ],
      'ἐπικράτεια',
    ),
    'αιτιαομαι': (
      [
        ['acusar'],
      ],
      'αἰτιάομαι',
    ),
    'αιτιασεται': (
      [
        ['acusar'],
      ],
      'αἰτιάομαι',
    ),
    'αιτιαται': (
      [
        ['acusar'],
      ],
      'αἰτιάομαι',
    ),
    'πανσοφοσ': (
      [
        ['sapientíssimo'],
      ],
      'πάνσοφος',
    ),
    'πανσοφω': (
      [
        ['sapientíssimo'],
      ],
      'πάνσοφος',
    ),
    'βασκανια': (
      [
        ['feitiçaria'],
      ],
      'βασκανία',
    ),
    'βασκανιασ': (
      [
        ['feitiçaria'],
      ],
      'βασκανία',
    ),
    'γελοιοσ': (
      [
        ['ridículo'],
      ],
      'γέλοιος',
    ),
    'γελοιον': (
      [
        ['ridículo'],
      ],
      'γέλοιος',
    ),
    'μεταμελοσ': (
      [
        ['arrependido'],
      ],
      'μετάμελος',
    ),
    'μεταμελον': (
      [
        ['arrependido'],
      ],
      'μετάμελος',
    ),
    'ανατεινω': (
      [
        ['estender'],
      ],
      'ἀνατείνω',
    ),
    'ανετεινε': (
      [
        ['estender'],
      ],
      'ἀνατείνω',
    ),
    'ανατεινασ': (
      [
        ['estender'],
      ],
      'ἀνατείνω',
    ),
    'απρακτοσ': (
      [
        ['ineficaz'],
      ],
      'ἄπρακτος',
    ),
    'απρακτον': (
      [
        ['ineficaz'],
      ],
      'ἄπρακτος',
    ),
    'κεραυνοσ': (
      [
        ['relâmpago'],
      ],
      'κεραυνός',
    ),
    'κεραυνουσ': (
      [
        ['relâmpago'],
      ],
      'κεραυνός',
    ),
    'κεραυνων': (
      [
        ['relâmpago'],
      ],
      'κεραυνός',
    ),
    'ευημερια': (
      [
        ['prosperidade'],
      ],
      'εὐημερία',
    ),
    'ευημεριασ': (
      [
        ['prosperidade'],
      ],
      'εὐημερία',
    ),
    'αγερωχια': (
      [
        ['soberba'],
      ],
      'ἀγερωχία',
    ),
    'αγερωχιασ': (
      [
        ['soberba'],
      ],
      'ἀγερωχία',
    ),
    'επικαιροσ': (
      [
        ['oportuno'],
      ],
      'ἐπίκαιρος',
    ),
    'επικαιρουσ': (
      [
        ['oportuno'],
      ],
      'ἐπίκαιρος',
    ),
    'επικαιρων': (
      [
        ['oportuno'],
      ],
      'ἐπίκαιρος',
    ),
    'διονυσοσ': (
      [
        ['Dionísio'],
      ],
      'Διόνυσος',
    ),
    'διονυσου': (
      [
        ['Dionísio'],
      ],
      'Διόνυσος',
    ),
    'διονυσω': (
      [
        ['Dionísio'],
      ],
      'Διόνυσος',
    ),
    'δοριαλωτοσ': (
      [
        ['capturado'],
      ],
      'δοριάλωτος',
    ),
    'δοριαλωτον': (
      [
        ['capturado'],
      ],
      'δοριάλωτος',
    ),
    'δοριαλωτουσ': (
      [
        ['capturado'],
      ],
      'δοριάλωτος',
    ),
    'ασυλοσ': (
      [
        ['refúgio'],
      ],
      'ἄσυλος',
    ),
    'ασυλου': (
      [
        ['refúgio'],
      ],
      'ἄσυλος',
    ),
    'ασυλον': (
      [
        ['refúgio'],
      ],
      'ἄσυλος',
    ),
    'χορηγια': (
      [
        ['provisão'],
      ],
      'χορηγία',
    ),
    'χορηγιασ': (
      [
        ['provisão'],
      ],
      'χορηγία',
    ),
    'φορεια': (
      [
        ['maca'],
      ],
      'φορειά',
    ),
    'φορειω': (
      [
        ['maca'],
      ],
      'φορειά',
    ),
    'φορειον': (
      [
        ['maca'],
      ],
      'φορειά',
    ),
    'κατακλειστοσ': (
      [
        ['fechado'],
      ],
      'κατάκλειστος',
    ),
    'κατακλειστοι': (
      [
        ['fechado'],
      ],
      'κατάκλειστος',
    ),
    'κατακλειστουσ': (
      [
        ['fechado'],
      ],
      'κατάκλειστος',
    ),
    'ακαλυπτοσ': (
      [
        ['descoberto'],
      ],
      'ἀκάλυπτος',
    ),
    'ακαλυπτοι': (
      [
        ['descoberto'],
      ],
      'ἀκάλυπτος',
    ),
    'ακαλυπτον': (
      [
        ['descoberto'],
      ],
      'ἀκάλυπτος',
    ),
    'συντιμησισ': (
      [
        ['avaliação'],
      ],
      'συντίμησις',
    ),
    'συντιμησιν': (
      [
        ['avaliação'],
      ],
      'συντίμησις',
    ),
    'κραταιωσισ': (
      [
        ['fortalecimento'],
      ],
      'κραταίωσις',
    ),
    'κραταιωσιν': (
      [
        ['fortalecimento'],
      ],
      'κραταίωσις',
    ),
    'επανοδοσ': (
      [
        ['retorno'],
      ],
      'ἐπάνοδος',
    ),
    'επανοδον': (
      [
        ['retorno'],
      ],
      'ἐπάνοδος',
    ),
    'οδυνηροσ': (
      [
        ['doloroso'],
      ],
      'ὀδυνηρός',
    ),
    'οδυνηρασ': (
      [
        ['doloroso'],
      ],
      'ὀδυνηρός',
    ),
    'οδυνηρα': (
      [
        ['doloroso'],
      ],
      'ὀδυνηρός',
    ),
    'αλγηροσ': (
      [
        ['doloroso'],
      ],
      'ἀλγηρός',
    ),
    'αλγηρα': (
      [
        ['doloroso'],
      ],
      'ἀλγηρός',
    ),
    'αλγηρον': (
      [
        ['doloroso'],
      ],
      'ἀλγηρός',
    ),
    'μακροημερευσισ': (
      [
        ['longevidade'],
      ],
      'μακροημέρευσις',
    ),
    'μακροημερευσιν': (
      [
        ['longevidade'],
      ],
      'μακροημέρευσις',
    ),
    'δικτυωτοσ': (
      [
        ['reticulado'],
      ],
      'δικτυωτός',
    ),
    'δικτυωτου': (
      [
        ['reticulado'],
      ],
      'δικτυωτός',
    ),
    'δικτυωτον': (
      [
        ['reticulado'],
      ],
      'δικτυωτός',
    ),
    'δικτυωτω': (
      [
        ['reticulado'],
      ],
      'δικτυωτός',
    ),
    'διαβασισ': (
      [
        ['travessia'],
      ],
      'διάβασις',
    ),
    'διαβασιν': (
      [
        ['travessia'],
      ],
      'διάβασις',
    ),
    'διαβασεων': (
      [
        ['travessia'],
      ],
      'διάβασις',
    ),
    'καταλιμπανω': (
      [
        ['deixar'],
      ],
      'καταλιμπάνω',
    ),
    'καταλιμπανει': (
      [
        ['deixar'],
      ],
      'καταλιμπάνω',
    ),
    'καταλιμπανειν': (
      [
        ['deixar'],
      ],
      'καταλιμπάνω',
    ),
    'καταλιμπανουσιν': (
      [
        ['deixar'],
      ],
      'καταλιμπάνω',
    ),
    'αραομαι': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'αρασηται': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'αρασωμαι': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'αραται': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'εγκτητοσ': (
      [
        ['adquirido'],
      ],
      'ἔγκτητος',
    ),
    'εγκτητου': (
      [
        ['adquirido'],
      ],
      'ἔγκτητος',
    ),
    'εγκτητα': (
      [
        ['adquirido'],
      ],
      'ἔγκτητος',
    ),
    'εγκτητον': (
      [
        ['adquirido'],
      ],
      'ἔγκτητος',
    ),
    'μιθραδατησ': (
      [
        ['Mitridates'],
      ],
      'Μιθραδάτης',
    ),
    'μιθραδατου': (
      [
        ['Mitridates'],
      ],
      'Μιθραδάτης',
    ),
    'μιθραδατη': (
      [
        ['Mitridates'],
      ],
      'Μιθραδάτης',
    ),
    'χασκω': (
      [
        ['escancarar'],
      ],
      'χάσκω',
    ),
    'χασκοντεσ': (
      [
        ['escancarar'],
      ],
      'χάσκω',
    ),
    'χασκων': (
      [
        ['escancarar'],
      ],
      'χάσκω',
    ),
    'εχανεν': (
      [
        ['escancarar'],
      ],
      'χάσκω',
    ),
    'αντιζηλοσ': (
      [
        ['rival'],
      ],
      'ἀντίζηλος',
    ),
    'αντιζηλον': (
      [
        ['rival'],
      ],
      'ἀντίζηλος',
    ),
    'αντιζηλου': (
      [
        ['rival'],
      ],
      'ἀντίζηλος',
    ),
    'ευσταθησ': (
      [
        ['estável'],
      ],
      'εὐσταθής',
    ),
    'ευσταθουν': (
      [
        ['estável'],
      ],
      'εὐσταθής',
    ),
    'ευσταθουσ': (
      [
        ['estável'],
      ],
      'εὐσταθής',
    ),
    'ευσταθη': (
      [
        ['estável'],
      ],
      'εὐσταθής',
    ),
    'αταραχοσ': (
      [
        ['calmo'],
      ],
      'ἀτάραχος',
    ),
    'αταραχα': (
      [
        ['calmo'],
      ],
      'ἀτάραχος',
    ),
    'αταραχον': (
      [
        ['calmo'],
      ],
      'ἀτάραχος',
    ),
    'αταραχουσ': (
      [
        ['calmo'],
      ],
      'ἀτάραχος',
    ),
    'φυγαδευω': (
      [
        ['banir'],
      ],
      'φυγαδεύω',
    ),
    'φυγαδευοντεσ': (
      [
        ['banir'],
      ],
      'φυγαδεύω',
    ),
    'φυγαδευων': (
      [
        ['banir'],
      ],
      'φυγαδεύω',
    ),
    'εφυγαδευσεν': (
      [
        ['banir'],
      ],
      'φυγαδεύω',
    ),
    'αρσακεσ': (
      [
        ['Arsaces'],
      ],
      'ἄρσακες',
    ),
    'αρσακην': (
      [
        ['Arsaces'],
      ],
      'ἄρσακες',
    ),
    'αρσακησ': (
      [
        ['Arsaces'],
      ],
      'ἄρσακες',
    ),
    'αρσακη': (
      [
        ['Arsaces'],
      ],
      'ἄρσακες',
    ),
    'αβοηθητοσ': (
      [
        ['desamparado'],
      ],
      'ἀβοήθητος',
    ),
    'αβοηθητον': (
      [
        ['desamparado'],
      ],
      'ἀβοήθητος',
    ),
    'αβοηθητων': (
      [
        ['desamparado'],
      ],
      'ἀβοήθητος',
    ),
    'δυσχερησ': (
      [
        ['difícil'],
      ],
      'δυσχερής',
    ),
    'δυσχερεσ': (
      [
        ['difícil'],
      ],
      'δυσχερής',
    ),
    'δυσχερων': (
      [
        ['difícil'],
      ],
      'δυσχερής',
    ),
    'σπλαγχνισμοσ': (
      [
        ['compaixão'],
      ],
      'σπλαγχνισμός',
    ),
    'σπλαγχνισμουσ': (
      [
        ['compaixão'],
      ],
      'σπλαγχνισμός',
    ),
    'σπλαγχνισμον': (
      [
        ['compaixão'],
      ],
      'σπλαγχνισμός',
    ),
    'σπλαγχνισμω': (
      [
        ['compaixão'],
      ],
      'σπλαγχνισμός',
    ),
    'εφαπτω': (
      [
        ['tocar'],
      ],
      'ἐφάπτω',
    ),
    'εφαπτεσθαι': (
      [
        ['tocar'],
      ],
      'ἐφάπτω',
    ),
    'εφαπτομενοι': (
      [
        ['tocar'],
      ],
      'ἐφάπτω',
    ),
    'εφαπτομενοσ': (
      [
        ['tocar'],
      ],
      'ἐφάπτω',
    ),
    'ατρωτοσ': (
      [
        ['invulnerável'],
      ],
      'ἄτρωτος',
    ),
    'ατρωτουσ': (
      [
        ['invulnerável'],
      ],
      'ἄτρωτος',
    ),
    'ατρωτω': (
      [
        ['invulnerável'],
      ],
      'ἄτρωτος',
    ),
    'ατρωτον': (
      [
        ['invulnerável'],
      ],
      'ἄτρωτος',
    ),
    'αλιτηριοσ': (
      [
        ['culpado'],
      ],
      'ἀλιτήριος',
    ),
    'αλιτηριον': (
      [
        ['culpado'],
      ],
      'ἀλιτήριος',
    ),
    'αλιτηριουσ': (
      [
        ['culpado'],
      ],
      'ἀλιτήριος',
    ),
    'αλιτηριων': (
      [
        ['culpado'],
      ],
      'ἀλιτήριος',
    ),
    'αποτεμνω': (
      [
        ['cortar'],
      ],
      'ἀποτέμνω',
    ),
    'αποτεμνομενασ': (
      [
        ['cortar'],
      ],
      'ἀποτέμνω',
    ),
    'αποτεμοντασ': (
      [
        ['cortar'],
      ],
      'ἀποτέμνω',
    ),
    'αποτεμε': (
      [
        ['cortar'],
      ],
      'ἀποτέμνω',
    ),
    'κιχανω': (
      [
        ['alcançar'],
      ],
      'κιχάνω',
    ),
    'κιχρα': (
      [
        ['alcançar'],
      ],
      'κιχάνω',
    ),
    'κιχρω': (
      [
        ['alcançar'],
      ],
      'κιχάνω',
    ),
    'κιχρων': (
      [
        ['alcançar'],
      ],
      'κιχάνω',
    ),
    'πολυπλοκοσ': (
      [
        ['complexo'],
      ],
      'πολύπλοκος',
    ),
    'πολυπλοκων': (
      [
        ['complexo'],
      ],
      'πολύπλοκος',
    ),
    'πολυπλοκον': (
      [
        ['complexo'],
      ],
      'πολύπλοκος',
    ),
    'διατεινω': (
      [
        ['esticar'],
      ],
      'διατείνω',
    ),
    'διετειναν': (
      [
        ['esticar'],
      ],
      'διατείνω',
    ),
    'διατεινασ': (
      [
        ['esticar'],
      ],
      'διατείνω',
    ),
    'διατεινει': (
      [
        ['esticar'],
      ],
      'διατείνω',
    ),
    'μαρσιππιον': (
      [
        ['bolsa'],
      ],
      'μαρσίππιον',
    ),
    'μαρσιππιου': (
      [
        ['bolsa'],
      ],
      'μαρσίππιον',
    ),
    'μαρσιππιω': (
      [
        ['bolsa'],
      ],
      'μαρσίππιον',
    ),
    'προιημι': (
      [
        ['enviar'],
      ],
      'προί̈ημι',
    ),
    'προιεμαι': (
      [
        ['enviar'],
      ],
      'προί̈ημι',
    ),
    'προησεται': (
      [
        ['enviar'],
      ],
      'προί̈ημι',
    ),
    'προησομαι': (
      [
        ['enviar'],
      ],
      'προί̈ημι',
    ),
    'ταρταροσ': (
      [
        ['Tártaro'],
      ],
      'Τάρταρος',
    ),
    'ταρταρον': (
      [
        ['Tártaro'],
      ],
      'Τάρταρος',
    ),
    'ταρταρω': (
      [
        ['Tártaro'],
      ],
      'Τάρταρος',
    ),
    'παπυροσ': (
      [
        ['papiro'],
      ],
      'πάπυρος',
    ),
    'παπυρον': (
      [
        ['papiro'],
      ],
      'πάπυρος',
    ),
    'παπυρου': (
      [
        ['papiro'],
      ],
      'πάπυρος',
    ),
    'φιμοσ': (
      [
        ['mordaça'],
      ],
      'φιμός',
    ),
    'φιμου': (
      [
        ['mordaça'],
      ],
      'φιμός',
    ),
    'φιμον': (
      [
        ['mordaça'],
      ],
      'φιμός',
    ),
    'ηδεια': (
      [
        ['doce'],
      ],
      'ἡδύς',
    ),
    'ηδειασ': (
      [
        ['doce'],
      ],
      'ἡδύς',
    ),
    'επιζησασ': (
      [
        ['sobreviver'],
      ],
      'ἐπιζάω',
    ),
    'επεζησεν': (
      [
        ['sobreviver'],
      ],
      'ἐπιζάω',
    ),
    'περιζωσαι': (
      [
        ['cingir'],
      ],
      'περιζώννυμι',
    ),
    'εργωνται': (
      [
        ['impedir'],
      ],
      'εἴργω',
    ),
    'ηργει': (
      [
        ['impedir'],
      ],
      'εἴργω',
    ),
    // Lote LXX sem significado (25)
    'επιχαρησ': (
      [
        ['alegre'],
      ],
      'ἐπιχαρής',
    ),
    'συμπληρωσισ': (
      [
        ['cumprimento'],
      ],
      'συμπλήρωσις',
    ),
    'συμπληρωσιν': (
      [
        ['cumprimento'],
      ],
      'συμπλήρωσις',
    ),
    'διαλλαγη': (
      [
        ['reconciliação'],
      ],
      'διαλλαγή',
    ),
    'μακρυνω': (
      [
        ['alongar'],
      ],
      'μακρύνω',
    ),
    'εμακρυναν': (
      [
        ['alongar'],
      ],
      'μακρύνω',
    ),
    'δευτερονομιον': (
      [
        ['Deuteronômio'],
      ],
      'δευτερονόμιον',
    ),
    'συγκαλυμμα': (
      [
        ['cobertura'],
      ],
      'συγκάλυμμα',
    ),
    'πλεοναστοσ': (
      [
        ['excesso'],
      ],
      'πλεοναστός',
    ),
    'πλεοναστον': (
      [
        ['excesso'],
      ],
      'πλεοναστός',
    ),
    'αποφθεγμα': (
      [
        ['ditado'],
      ],
      'ἀπόφθεγμα',
    ),
    'κληματισ': (
      [
        ['videira'],
      ],
      'κληματίς',
    ),
    'πηγμα': (
      [
        ['coágulo'],
      ],
      'πῆγμα',
    ),
    'κατακρυπτω': (
      [
        ['esconder'],
      ],
      'κατακρύπτω',
    ),
    'κατεκρυβησαν': (
      [
        ['esconder'],
      ],
      'κατακρύπτω',
    ),
    'σκεπω': (
      [
        ['cobrir'],
      ],
      'σκέπω',
    ),
    'εσκεπασαν': (
      [
        ['cobrir'],
      ],
      'σκέπω',
    ),
    'θλιμμοσ': (
      [
        ['pressão'],
      ],
      'θλιμμός',
    ),
    'θλιμμον': (
      [
        ['pressão'],
      ],
      'θλιμμός',
    ),
    'αποκαλυμμα': (
      [
        ['véu'],
      ],
      'ἀποκάλυμμα',
    ),
    'πρωτογενησ': (
      [
        ['primogênito'],
      ],
      'πρωτογενής',
    ),
    'πρωτογενεσ': (
      [
        ['primogênito'],
      ],
      'πρωτογενής',
    ),
    'βαφη': (
      [
        ['tintura'],
      ],
      'βαφή',
    ),
    'εγκρισ': (
      [
        ['lampreia'],
      ],
      'ἐγκρίς',
    ),
    'γνοφωδησ': (
      [
        ['sombrio'],
      ],
      'γνοφώδης',
    ),
    'ενεχυρασμα': (
      [
        ['penhor'],
      ],
      'ἐνεχύρασμα',
    ),
    'διατρεπω': (
      [
        ['deter'],
      ],
      'διατρέπω',
    ),
    'διατρεπων': (
      [
        ['deter'],
      ],
      'διατρέπω',
    ),
    'αγχιστοσ': (
      [
        ['próximo'],
      ],
      'ἄγχιστος',
    ),
    'αγχιστεα': (
      [
        ['próximo'],
      ],
      'ἄγχιστος',
    ),
    'πτωχιζω': (
      [
        ['empobrecer'],
      ],
      'πτωχίζω',
    ),
    'πτωχιζει': (
      [
        ['empobrecer'],
      ],
      'πτωχίζω',
    ),
    'κρεαγρα': (
      [
        ['gancho'],
      ],
      'κρεάγρα',
    ),
    'συμπτωμα': (
      [
        ['acidente'],
      ],
      'σύμπτωμα',
    ),
    'συμβολη': (
      [
        ['encontro'],
      ],
      'συμβολή',
    ),
    'χαρμοσυνη': (
      [
        ['alegria'],
      ],
      'χαρμοσύνη',
    ),
    'σκυταλη': (
      [
        ['bordão'],
      ],
      'σκυτάλη',
    ),
    'σκυταλησ': (
      [
        ['bordão'],
      ],
      'σκυτάλη',
    ),
    'εκτυπωμα': (
      [
        ['imagem'],
      ],
      'ἐκτύπωμα',
    ),
    'χηρευω': (
      [
        ['enviudar'],
      ],
      'χηρεύω',
    ),
    'χηρευουσα': (
      [
        ['enviudar'],
      ],
      'χηρεύω',
    ),
    'βασταγμα': (
      [
        ['carga'],
      ],
      'βάσταγμα',
    ),
    'κυαμοσ': (
      [
        ['feijão'],
      ],
      'κύαμος',
    ),
    'κυαμον': (
      [
        ['feijão'],
      ],
      'κύαμος',
    ),
    'συστημα': (
      [
        ['sistema'],
      ],
      'σύστημα',
    ),
    'χυμα': (
      [
        ['monte'],
      ],
      'χύμα',
    ),
    'λαξευω': (
      [
        ['talhar'],
      ],
      'λαξεύω',
    ),
    'λαξευσον': (
      [
        ['talhar'],
      ],
      'λαξεύω',
    ),
    'τερμα': (
      [
        ['limite'],
      ],
      'τέρμα',
    ),
    'αρχιτεκτονια': (
      [
        ['arquitetura'],
      ],
      'ἀρχιτεκτονία',
    ),
    'αρχιτεκτονιασ': (
      [
        ['arquitetura'],
      ],
      'ἀρχιτεκτονία',
    ),
    'μεταστροφη': (
      [
        ['mudança'],
      ],
      'μεταστροφή',
    ),
    'πνευμονισ': (
      [
        ['pulmão'],
      ],
      'πνευμονίς',
    ),
    'πνευμονοσ': (
      [
        ['pulmão'],
      ],
      'πνευμονίς',
    ),
    'ευκινητοσ': (
      [
        ['móvel'],
      ],
      'εὐκίνητος',
    ),
    'ευκινητον': (
      [
        ['móvel'],
      ],
      'εὐκίνητος',
    ),
    'ανεκλιπησ': (
      [
        ['incessante'],
      ],
      'ἀνεκλιπής',
    ),
    'σπαργανον': (
      [
        ['fralda'],
      ],
      'σπάργανον',
    ),
    'σπαργανοισ': (
      [
        ['fralda'],
      ],
      'σπάργανον',
    ),
    'παρεδροσ': (
      [
        ['assessor'],
      ],
      'πάρεδρος',
    ),
    'παρεδρον': (
      [
        ['assessor'],
      ],
      'πάρεδρος',
    ),
    'ευκλεησ': (
      [
        ['ilustre'],
      ],
      'εὐκλεής',
    ),
    'δυσχρηστοσ': (
      [
        ['inútil'],
      ],
      'δύσχρηστος',
    ),
    'πολυοχλια': (
      [
        ['multidão'],
      ],
      'πολυοχλία',
    ),
    'πολυοχλιασ': (
      [
        ['multidão'],
      ],
      'πολυοχλία',
    ),
    'ιταμοσ': (
      [
        ['ousado'],
      ],
      'ἰταμός',
    ),
    'φυσητηρ': (
      [
        ['fole'],
      ],
      'φυσητήρ',
    ),
    'απαλλοτριωσισ': (
      [
        ['alienação'],
      ],
      'ἀπαλλοτρίωσις',
    ),
    'προαστειοσ': (
      [
        ['subúrbio'],
      ],
      'προάστειος',
    ),
    'προαστεια': (
      [
        ['subúrbio'],
      ],
      'προάστειος',
    ),
    'τολμη': (
      [
        ['ousadia'],
      ],
      'τόλμη',
    ),
    'φασμα': (
      [
        ['aparição'],
      ],
      'φάσμα',
    ),
    'θρυλημα': (
      [
        ['rumor'],
      ],
      'θρύλημα',
    ),
    'ανταποκρισισ': (
      [
        ['resposta'],
      ],
      'ἀνταπόκρισις',
    ),
    'ανταποκρισιν': (
      [
        ['resposta'],
      ],
      'ἀνταπόκρισις',
    ),
    'ολιγοβιοσ': (
      [
        ['efêmero'],
      ],
      'ὀλιγόβιος',
    ),
    'ευλαλοσ': (
      [
        ['eloquente'],
      ],
      'εὔλαλος',
    ),
    'αραχνη': (
      [
        ['aranha'],
      ],
      'ἀράχνη',
    ),
    'βουτομοσ': (
      [
        ['junco'],
      ],
      'βούτομος',
    ),
    'βουτομον': (
      [
        ['junco'],
      ],
      'βούτομος',
    ),
    'πτυελοσ': (
      [
        ['saliva'],
      ],
      'πτύελος',
    ),
    'πτυελον': (
      [
        ['saliva'],
      ],
      'πτύελος',
    ),
    'φθεγμα': (
      [
        ['som'],
      ],
      'φθέγμα',
    ),
    'ωριμοσ': (
      [
        ['maduro'],
      ],
      'ὥριμος',
    ),
    'δοξασμα': (
      [
        ['opinião'],
      ],
      'δόξασμα',
    ),
    'αποληγω': (
      [
        ['cessar'],
      ],
      'ἀπολήγω',
    ),
    'αποληγει': (
      [
        ['cessar'],
      ],
      'ἀπολήγω',
    ),
    'λεπυροσ': (
      [
        ['casca'],
      ],
      'λεπυρός',
    ),
    'λεπυρον': (
      [
        ['casca'],
      ],
      'λεπυρός',
    ),
    'δορκαδιον': (
      [
        ['gazela'],
      ],
      'δορκάδιον',
    ),
    'δορκαδι': (
      [
        ['gazela'],
      ],
      'δορκάδιον',
    ),
    'αργια': (
      [
        ['preguiça'],
      ],
      'ἀργία',
    ),
    'περιφερεια': (
      [
        ['arredores'],
      ],
      'περιφέρεια',
    ),
    'νευρον': (
      [
        ['nervo'],
      ],
      'νεῦρον',
    ),
    'νευροισ': (
      [
        ['nervo'],
      ],
      'νεῦρον',
    ),
    'θρασυκαρδιοσ': (
      [
        ['audaz'],
      ],
      'θρασυκάρδιος',
    ),
    'αισθητικοσ': (
      [
        ['percepção'],
      ],
      'αἰσθητικός',
    ),
    'αισθητικη': (
      [
        ['percepção'],
      ],
      'αἰσθητικός',
    ),
    'ηδυνω': (
      [
        ['adoçar'],
      ],
      'ἡδύνω',
    ),
    'ηδυνουσιν': (
      [
        ['adoçar'],
      ],
      'ἡδύνω',
    ),
    'αγροικοσ': (
      [
        ['rústico'],
      ],
      'ἄγροικος',
    ),
    'αλισκομαι': (
      [
        ['capturar'],
      ],
      'ἁλίσκομαι',
    ),
    'αλισκονται': (
      [
        ['capturar'],
      ],
      'ἁλίσκομαι',
    ),
    'πορνικοσ': (
      [
        ['prostituição'],
      ],
      'πορνικός',
    ),
    'πορνικον': (
      [
        ['prostituição'],
      ],
      'πορνικός',
    ),
    'λιπαινω': (
      [
        ['ungir'],
      ],
      'λιπαίνω',
    ),
    'λιπαινει': (
      [
        ['ungir'],
      ],
      'λιπαίνω',
    ),
    'στροφασ': (
      [
        ['cordão'],
      ],
      'στροφάς',
    ),
    'διμερησ': (
      [
        ['bipartido'],
      ],
      'διμερής',
    ),
    'διαλογη': (
      [
        ['escolha'],
      ],
      'διαλογή',
    ),
    'τερπνοσ': (
      [
        ['agradável'],
      ],
      'τερπνός',
    ),
    'τερπνον': (
      [
        ['agradável'],
      ],
      'τερπνός',
    ),
    'υμνησισ': (
      [
        ['louvor'],
      ],
      'ὕμνησις',
    ),
    'εκθεσισ': (
      [
        ['exposição'],
      ],
      'ἔκθεσις',
    ),
    'εκθεσιν': (
      [
        ['exposição'],
      ],
      'ἔκθεσις',
    ),
    'κατακαρποσ': (
      [
        ['frutífero'],
      ],
      'κατάκαρπος',
    ),
    'προληνιον': (
      [
        ['lagar'],
      ],
      'προλήνιον',
    ),
    'ωραιοτησ': (
      [
        ['beleza'],
      ],
      'ὡραιότης',
    ),
    'τερεβινθοσ': (
      [
        ['terebinto'],
      ],
      'τερέβινθος',
    ),
    'ηνυστρον': (
      [
        ['estômago'],
      ],
      'ἤνυστρον',
    ),
    'χωνευτηριον': (
      [
        ['fundição'],
      ],
      'χωνευτήριον',
    ),
    'αλγημα': (
      [
        ['dor'],
      ],
      'ἄλγημα',
    ),
    'παροικεσια': (
      [
        ['peregrinação'],
      ],
      'παροικεσία',
    ),
    'παροικεσιασ': (
      [
        ['peregrinação'],
      ],
      'παροικεσία',
    ),
    'αχει': (
      [
        ['até'],
      ],
      'ἄχει',
    ),
    'πεδιλον': (
      [
        ['sandália'],
      ],
      'πέδιλον',
    ),
    'πεδιλοισ': (
      [
        ['sandália'],
      ],
      'πέδιλον',
    ),
    'παιγνια': (
      [
        ['brincadeira'],
      ],
      'παιγνία',
    ),
    'καταρασισ': (
      [
        ['maldição'],
      ],
      'κατάρασις',
    ),
    'καταρασιν': (
      [
        ['maldição'],
      ],
      'κατάρασις',
    ),
    'προσκαυμα': (
      [
        ['combustível'],
      ],
      'πρόσκαυμα',
    ),
    'ευαρμοστοσ': (
      [
        ['harmônico'],
      ],
      'εὐάρμοστος',
    ),
    'ευαρμοστου': (
      [
        ['harmônico'],
      ],
      'εὐάρμοστος',
    ),
    'συμβιωσισ': (
      [
        ['convívio'],
      ],
      'συμβίωσις',
    ),
    'συμβιωσιν': (
      [
        ['convívio'],
      ],
      'συμβίωσις',
    ),
    'συμπαθεια': (
      [
        ['simpatia'],
      ],
      'συμπάθεια',
    ),
    'ισοδυναμοσ': (
      [
        ['equivalente'],
      ],
      'ἰσοδύναμος',
    ),
    'ισοδυναμον': (
      [
        ['equivalente'],
      ],
      'ἰσοδύναμος',
    ),
    'πανδεινοσ': (
      [
        ['terrível'],
      ],
      'πάνδεινος',
    ),
    'πανδεινον': (
      [
        ['terrível'],
      ],
      'πάνδεινος',
    ),
    'εμποδιστικοσ': (
      [
        ['obstrutivo'],
      ],
      'ἐμποδιστικός',
    ),
    'εμποδιστικων': (
      [
        ['obstrutivo'],
      ],
      'ἐμποδιστικός',
    ),
    'θηρ': (
      [
        ['fera'],
      ],
      'θήρ',
    ),
    'θηρσιν': (
      [
        ['fera'],
      ],
      'θήρ',
    ),
    'εκφυγη': (
      [
        ['fuga'],
      ],
      'ἐκφυγή',
    ),
    'εκφυγησ': (
      [
        ['fuga'],
      ],
      'ἐκφυγή',
    ),
    'φιλοτιμοσ': (
      [
        ['ambicioso'],
      ],
      'φιλότιμος',
    ),
    'φιλοτιμου': (
      [
        ['ambicioso'],
      ],
      'φιλότιμος',
    ),
    'στρεμμα': (
      [
        ['guirlanda'],
      ],
      'στρέμμα',
    ),
    'καταλιθοσ': (
      [
        ['pedregoso'],
      ],
      'κατάλιθος',
    ),
    'καταλιθον': (
      [
        ['pedregoso'],
      ],
      'κατάλιθος',
    ),
    'διεισ': (
      [
        ['passar'],
      ],
      'διέρχομαι',
    ),
    'ιθακ': (
      [
        ['Ítaca'],
      ],
      'Ιθάκη',
    ),
    'σουσα': (
      [
        ['Susã'],
      ],
      'Σοῦσα',
    ),
    'ωδοισ': (
      [
        ['ovo'],
      ],
      'ᾠόν',
    ),
    'χαλδαικην': (
      [
        ['caldeu'],
      ],
      'Χαλδαϊκός',
    ),
    'ηδεσθησ': (
      [
        ['envergonhar'],
      ],
      'αἰδέομαι',
    ),
    'προπυλα': (
      [
        ['pórtico'],
      ],
      'πρόπυλον',
    ),
    'επιπονον': (
      [
        ['doloroso'],
      ],
      'ἐπίπονος',
    ),
    'εξηκολουθησαν': (
      [
        ['seguir'],
      ],
      'ἀκολουθέω',
    ),
    'καρυισκουσ': (
      [
        ['avelã'],
      ],
      'καρύϊσκος',
    ),
    'στροφεισ': (
      [
        ['dobradiça'],
      ],
      'στροφεύς',
    ),
    // Lote LXX sem significado (26)
    'προδοσια': (
      [
        ['traição'],
      ],
      'προδοσία',
    ),
    'γευσισ': (
      [
        ['sabor'],
      ],
      'γεῦσις',
    ),
    'γευσιν': (
      [
        ['sabor'],
      ],
      'γεῦσις',
    ),
    'ευρεσισ': (
      [
        ['descoberta'],
      ],
      'εὕρεσις',
    ),
    'ημισευμα': (
      [
        ['metade'],
      ],
      'ἡμίσευμα',
    ),
    'νεογνοσ': (
      [
        ['neonato'],
      ],
      'νεογνός',
    ),
    'νεογνα': (
      [
        ['neonato'],
      ],
      'νεογνός',
    ),
    'περιφερησ': (
      [
        ['circular'],
      ],
      'περιφερής',
    ),
    'περιφερεσ': (
      [
        ['circular'],
      ],
      'περιφερής',
    ),
    'μεταμελεια': (
      [
        ['arrependimento'],
      ],
      'μεταμέλεια',
    ),
    'ευανδρια': (
      [
        ['virilidade'],
      ],
      'εὐανδρία',
    ),
    'ευανδριασ': (
      [
        ['virilidade'],
      ],
      'εὐανδρία',
    ),
    'ευρετησ': (
      [
        ['inventor'],
      ],
      'εὑρετής',
    ),
    'επευκτοσ': (
      [
        ['desejado'],
      ],
      'ἐπευκτός',
    ),
    'επευκτη': (
      [
        ['desejado'],
      ],
      'ἐπευκτός',
    ),
    'ηρακλεησ': (
      [
        ['Hércules'],
      ],
      'Ηρακλέης',
    ),
    'ηρακλεουσ': (
      [
        ['Hércules'],
      ],
      'Ηρακλέης',
    ),
    'γρηγορησισ': (
      [
        ['vigília'],
      ],
      'γρηγόρησις',
    ),
    'γρηγορησιν': (
      [
        ['vigília'],
      ],
      'γρηγόρησις',
    ),
    'επιτεμνω': (
      [
        ['cortar'],
      ],
      'ἐπιτέμνω',
    ),
    'επιτεμειν': (
      [
        ['cortar'],
      ],
      'ἐπιτέμνω',
    ),
    'νουμηνιοσ': (
      [
        ['Numênio'],
      ],
      'νουμήνιος',
    ),
    'χολερα': (
      [
        ['bile'],
      ],
      'χολέρα',
    ),
    'χολερασ': (
      [
        ['bile'],
      ],
      'χολέρα',
    ),
    'εγκαθημαι': (
      [
        ['sentar'],
      ],
      'ἐγκάθημαι',
    ),
    'εγκαθημενον': (
      [
        ['sentar'],
      ],
      'ἐγκάθημαι',
    ),
    'τερποσ': (
      [
        ['delícia'],
      ],
      'τέρπος',
    ),
    'τερψισ': (
      [
        ['delícia'],
      ],
      'τέρπος',
    ),
    'φιλελεημων': (
      [
        ['misericordioso'],
      ],
      'φιλελεήμων',
    ),
    'διαλιμπανω': (
      [
        ['deixar'],
      ],
      'διαλιμπάνω',
    ),
    'διελιμπανεν': (
      [
        ['deixar'],
      ],
      'διαλιμπάνω',
    ),
    'ανατεμνω': (
      [
        ['dedicar'],
      ],
      'ἀνατέμνω',
    ),
    'ανατεμε': (
      [
        ['dedicar'],
      ],
      'ἀνατέμνω',
    ),
    'εμπειροσ': (
      [
        ['experiente'],
      ],
      'ἔμπειρος',
    ),
    'αδιατρεπτοσ': (
      [
        ['imutável'],
      ],
      'ἀδιάτρεπτος',
    ),
    'αδιατρεπτω': (
      [
        ['imutável'],
      ],
      'ἀδιάτρεπτος',
    ),
    'αχρειοτησ': (
      [
        ['inutilidade'],
      ],
      'ἀχρειότης',
    ),
    'λεπω': (
      [
        ['descascar'],
      ],
      'λέπω',
    ),
    'λεπισαι': (
      [
        ['descascar'],
      ],
      'λέπω',
    ),
    'ερυθριαω': (
      [
        ['avermelhar'],
      ],
      'ἐρυθριάω',
    ),
    'ηρυθριων': (
      [
        ['avermelhar'],
      ],
      'ἐρυθριάω',
    ),
    'θεμιτοσ': (
      [
        ['lícito'],
      ],
      'θεμιτός',
    ),
    'θεμιτον': (
      [
        ['lícito'],
      ],
      'θεμιτός',
    ),
    'εφθοσ': (
      [
        ['cozido'],
      ],
      'ἑφθός',
    ),
    'εφθον': (
      [
        ['cozido'],
      ],
      'ἑφθός',
    ),
    'αγοραστησ': (
      [
        ['comprador'],
      ],
      'ἀγοραστής',
    ),
    'θηλυκοσ': (
      [
        ['feminino'],
      ],
      'θηλυκός',
    ),
    'θηλυκου': (
      [
        ['feminino'],
      ],
      'θηλυκός',
    ),
    'αναφορα': (
      [
        ['oferta'],
      ],
      'ἀναφορά',
    ),
    'αναφορεων': (
      [
        ['oferta'],
      ],
      'ἀναφορά',
    ),
    'διαγιγνωσκω': (
      [
        ['discernir'],
      ],
      'διαγιγνώσκω',
    ),
    'διεγνωσαν': (
      [
        ['discernir'],
      ],
      'διαγιγνώσκω',
    ),
    'νουθετησισ': (
      [
        ['advertência'],
      ],
      'νουθέτησις',
    ),
    'νουθετησιν': (
      [
        ['advertência'],
      ],
      'νουθέτησις',
    ),
    'τειχιζω': (
      [
        ['amuralhar'],
      ],
      'τειχίζω',
    ),
    'ετειχισαν': (
      [
        ['amuralhar'],
      ],
      'τειχίζω',
    ),
    'επικλυζω': (
      [
        ['inundar'],
      ],
      'ἐπικλύζω',
    ),
    'επικλυζων': (
      [
        ['inundar'],
      ],
      'ἐπικλύζω',
    ),
    'εκθεμα': (
      [
        ['exposto'],
      ],
      'ἔκθεμα',
    ),
    'μεθοδοσ': (
      [
        ['método'],
      ],
      'μέθοδος',
    ),
    'μεθοδων': (
      [
        ['método'],
      ],
      'μέθοδος',
    ),
    'μοχθηροσ': (
      [
        ['mau'],
      ],
      'μοχθηρός',
    ),
    'μοχθηρα': (
      [
        ['mau'],
      ],
      'μοχθηρός',
    ),
    'ακαιροσ': (
      [
        ['inoportuno'],
      ],
      'ἄκαιρος',
    ),
    'βιβλιοφυλακιον': (
      [
        ['arquivo'],
      ],
      'βιβλιοφυλάκιον',
    ),
    'βιβλιοφυλακιοισ': (
      [
        ['arquivo'],
      ],
      'βιβλιοφυλάκιον',
    ),
    'ακκοσ': (
      [
        ['Aco'],
      ],
      'ἀκκός',
    ),
    'ακκωσ': (
      [
        ['Aco'],
      ],
      'ἀκκός',
    ),
    'προσθεμα': (
      [
        ['acréscimo'],
      ],
      'πρόσθεμα',
    ),
    'επινικιοσ': (
      [
        ['vitorioso'],
      ],
      'ἐπινίκιος',
    ),
    'επινικια': (
      [
        ['vitorioso'],
      ],
      'ἐπινίκιος',
    ),
    'βιβαζω': (
      [
        ['conduzir'],
      ],
      'βιβάζω',
    ),
    'βιβασθηναι': (
      [
        ['conduzir'],
      ],
      'βιβάζω',
    ),
    'θηρευμα': (
      [
        ['caça'],
      ],
      'θήρευμα',
    ),
    'χαλκειον': (
      [
        ['fundição'],
      ],
      'χαλκεῖον',
    ),
    'χαλκειοισ': (
      [
        ['fundição'],
      ],
      'χαλκεῖον',
    ),
    'αναλημμα': (
      [
        ['plataforma'],
      ],
      'ἀνάλημμα',
    ),
    'επιγονη': (
      [
        ['descendência'],
      ],
      'ἐπιγονή',
    ),
    'θυμιατηριον': (
      [
        ['incensário'],
      ],
      'θυμιατήριον',
    ),
    'επηκοοσ': (
      [
        ['obediente'],
      ],
      'ἐπήκοος',
    ),
    'επηκοα': (
      [
        ['obediente'],
      ],
      'ἐπήκοος',
    ),
    'συστεμα': (
      [
        ['sistema'],
      ],
      'σύστεμα',
    ),
    'καθισισ': (
      [
        ['sessão'],
      ],
      'κάθισις',
    ),
    'καθισιν': (
      [
        ['sessão'],
      ],
      'κάθισις',
    ),
    'κυκνοσ': (
      [
        ['cisne'],
      ],
      'κύκνος',
    ),
    'κυκνον': (
      [
        ['cisne'],
      ],
      'κύκνος',
    ),
    'ικτινοσ': (
      [
        ['milhano'],
      ],
      'ἴκτινος',
    ),
    'ικτινα': (
      [
        ['milhano'],
      ],
      'ἴκτινος',
    ),
    'αποσπασμα': (
      [
        ['fragmento'],
      ],
      'ἀπόσπασμα',
    ),
    'πελυξ': (
      [
        ['taça'],
      ],
      'πέλυξ',
    ),
    'αποσφραγισμα': (
      [
        ['selo'],
      ],
      'ἀποσφράγισμα',
    ),
    'εστιατορια': (
      [
        ['banquete'],
      ],
      'ἑστιατορία',
    ),
    'περιτειχοσ': (
      [
        ['muralha'],
      ],
      'περίτειχος',
    ),
    'νοσεροσ': (
      [
        ['doente'],
      ],
      'νοσερός',
    ),
    'νοσερω': (
      [
        ['doente'],
      ],
      'νοσερός',
    ),
    'ελλιπησ': (
      [
        ['deficiente'],
      ],
      'ἐλλιπής',
    ),
    'σποδια': (
      [
        ['cinza'],
      ],
      'σποδιά',
    ),
    'σποδιασ': (
      [
        ['cinza'],
      ],
      'σποδιά',
    ),
    'λατομητοσ': (
      [
        ['lavrado'],
      ],
      'λατομητός',
    ),
    'λατομητουσ': (
      [
        ['lavrado'],
      ],
      'λατομητός',
    ),
    'εγκοιλιοσ': (
      [
        ['entranhas'],
      ],
      'ἐγκοίλιος',
    ),
    'εγκοιλια': (
      [
        ['entranhas'],
      ],
      'ἐγκοίλιος',
    ),
    'τοσοσ': (
      [
        ['tanto'],
      ],
      'τόσος',
    ),
    'τοσω': (
      [
        ['tanto'],
      ],
      'τόσος',
    ),
    'προφασιζομαι': (
      [
        ['pretextar'],
      ],
      'προφασίζομαι',
    ),
    'προφασιζεται': (
      [
        ['pretextar'],
      ],
      'προφασίζομαι',
    ),
    'παραθεμα': (
      [
        ['depósito'],
      ],
      'παράθεμα',
    ),
    'ποικιλτικοσ': (
      [
        ['variado'],
      ],
      'ποικιλτικός',
    ),
    'ποικιλτικα': (
      [
        ['variado'],
      ],
      'ποικιλτικός',
    ),
    'ποικιλτικην': (
      [
        ['variado'],
      ],
      'ποικιλτικός',
    ),
    'θεσισ': (
      [
        ['posição'],
      ],
      'θέσις',
    ),
    'θεσιν': (
      [
        ['posição'],
      ],
      'θέσις',
    ),
    'παλυνω': (
      [
        ['abrandar'],
      ],
      'παλύνω',
    ),
    'ηπαλυνθη': (
      [
        ['abrandar'],
      ],
      'παλύνω',
    ),
    'ηπαλυνθησαν': (
      [
        ['abrandar'],
      ],
      'παλύνω',
    ),
    'ελικτοσ': (
      [
        ['torcido'],
      ],
      'ἑλικτός',
    ),
    'ελικτα': (
      [
        ['torcido'],
      ],
      'ἑλικτός',
    ),
    'ελικτη': (
      [
        ['torcido'],
      ],
      'ἑλικτός',
    ),
    'ναυτικοσ': (
      [
        ['náutico'],
      ],
      'ναυτικός',
    ),
    'ναυτικοι': (
      [
        ['náutico'],
      ],
      'ναυτικός',
    ),
    'ναυτικουσ': (
      [
        ['náutico'],
      ],
      'ναυτικός',
    ),
    'μετοικια': (
      [
        ['exílio'],
      ],
      'μετοικία',
    ),
    'μετοικιασ': (
      [
        ['exílio'],
      ],
      'μετοικία',
    ),
    'φρουρα': (
      [
        ['guarda'],
      ],
      'φρουρά',
    ),
    'φρουρασ': (
      [
        ['guarda'],
      ],
      'φρουρά',
    ),
    'παραβιβαζω': (
      [
        ['transportar'],
      ],
      'παραβιβάζω',
    ),
    'παραβιβασον': (
      [
        ['transportar'],
      ],
      'παραβιβάζω',
    ),
    'παρεβιβασεν': (
      [
        ['transportar'],
      ],
      'παραβιβάζω',
    ),
    'στιππυινοσ': (
      [
        ['estopa'],
      ],
      'στιππύϊνος',
    ),
    'στιππυινου': (
      [
        ['estopa'],
      ],
      'στιππύϊνος',
    ),
    'στιππυινω': (
      [
        ['estopa'],
      ],
      'στιππύϊνος',
    ),
    'εργοδιωκτησ': (
      [
        ['capataz'],
      ],
      'ἐργοδιώκτης',
    ),
    'εργοδιωκτων': (
      [
        ['capataz'],
      ],
      'ἐργοδιώκτης',
    ),
    'εργοδιωκτασ': (
      [
        ['capataz'],
      ],
      'ἐργοδιώκτης',
    ),
    'χαλαστοσ': (
      [
        ['solto'],
      ],
      'χαλαστός',
    ),
    'χαλαστα': (
      [
        ['solto'],
      ],
      'χαλαστός',
    ),
    'χαλαστων': (
      [
        ['solto'],
      ],
      'χαλαστός',
    ),
    'ομοροσ': (
      [
        ['vizinho'],
      ],
      'ὅμορος',
    ),
    'ομορουσ': (
      [
        ['vizinho'],
      ],
      'ὅμορος',
    ),
    'ομορα': (
      [
        ['vizinho'],
      ],
      'ὅμορος',
    ),
    'διασκευη': (
      [
        ['preparação'],
      ],
      'διασκευή',
    ),
    'διασκευην': (
      [
        ['preparação'],
      ],
      'διασκευή',
    ),
    'αποπομπαιοσ': (
      [
        ['expiatório'],
      ],
      'ἀποπομπαῖος',
    ),
    'αποπομπαιου': (
      [
        ['expiatório'],
      ],
      'ἀποπομπαῖος',
    ),
    'αποπομπαιω': (
      [
        ['expiatório'],
      ],
      'ἀποπομπαῖος',
    ),
    'οσφραινομαι': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'οσφραινεσθαι': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'οσφραινεται': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'κολακευω': (
      [
        ['adular'],
      ],
      'κολακεύω',
    ),
    'κολακευει': (
      [
        ['adular'],
      ],
      'κολακεύω',
    ),
    'κολακευων': (
      [
        ['adular'],
      ],
      'κολακεύω',
    ),
    'ιερατικοσ': (
      [
        ['sacerdotal'],
      ],
      'ἱερατικός',
    ),
    'ιερατικασ': (
      [
        ['sacerdotal'],
      ],
      'ἱερατικός',
    ),
    'ιερατικην': (
      [
        ['sacerdotal'],
      ],
      'ἱερατικός',
    ),
    'ακολουθοσ': (
      [
        ['seguidor'],
      ],
      'ἀκόλουθος',
    ),
    'ακολουθα': (
      [
        ['seguidor'],
      ],
      'ἀκόλουθος',
    ),
    'εισφορα': (
      [
        ['tributo'],
      ],
      'εἰσφορά',
    ),
    'εισφορασ': (
      [
        ['tributo'],
      ],
      'εἰσφορά',
    ),
    'συλλογισμοσ': (
      [
        ['raciocínio'],
      ],
      'συλλογισμός',
    ),
    'συλλογισμον': (
      [
        ['raciocínio'],
      ],
      'συλλογισμός',
    ),
    'συλλογισμω': (
      [
        ['raciocínio'],
      ],
      'συλλογισμός',
    ),
    'καρπωτοσ': (
      [
        ['frutífero'],
      ],
      'καρπωτός',
    ),
    'καρπωτον': (
      [
        ['frutífero'],
      ],
      'καρπωτός',
    ),
    'πλατανοσ': (
      [
        ['plátano'],
      ],
      'πλάτανος',
    ),
    'πλατανου': (
      [
        ['plátano'],
      ],
      'πλάτανος',
    ),
    'βιβλιοθηκη': (
      [
        ['biblioteca'],
      ],
      'βιβλιοθήκη',
    ),
    'βιβλιοθηκην': (
      [
        ['biblioteca'],
      ],
      'βιβλιοθήκη',
    ),
    'εγκωμιοσ': (
      [
        ['elogio'],
      ],
      'ἐγκώμιος',
    ),
    'εγκωμιων': (
      [
        ['elogio'],
      ],
      'ἐγκώμιος',
    ),
    'εγκωμιω': (
      [
        ['elogio'],
      ],
      'ἐγκώμιος',
    ),
    'πορευτοσ': (
      [
        ['transitável'],
      ],
      'πορευτός',
    ),
    'πορευτην': (
      [
        ['transitável'],
      ],
      'πορευτός',
    ),
    'πορευτον': (
      [
        ['transitável'],
      ],
      'πορευτός',
    ),
    'ακινακησ': (
      [
        ['adaga'],
      ],
      'ἀκινάκης',
    ),
    'ακινακην': (
      [
        ['adaga'],
      ],
      'ἀκινάκης',
    ),
    'στορνυμι': (
      [
        ['estender'],
      ],
      'στόρνυμι',
    ),
    'κατεστρωσεν': (
      [
        ['estender'],
      ],
      'στόρνυμι',
    ),
    'καταστρωσατε': (
      [
        ['estender'],
      ],
      'στόρνυμι',
    ),
    'υποχρεοσ': (
      [
        ['obrigado'],
      ],
      'ὑπόχρεος',
    ),
    'υποχρεωσ': (
      [
        ['obrigado'],
      ],
      'ὑπόχρεος',
    ),
    'υποχρεω': (
      [
        ['obrigado'],
      ],
      'ὑπόχρεος',
    ),
    'περαω': (
      [
        ['atravessar'],
      ],
      'περάω',
    ),
    'περανη': (
      [
        ['atravessar'],
      ],
      'περάω',
    ),
    'εξεπερασεν': (
      [
        ['atravessar'],
      ],
      'περάω',
    ),
    'καδιν': (
      [
        ['jarro'],
      ],
      'κάδιν',
    ),
    'καδιον': (
      [
        ['jarro'],
      ],
      'κάδιν',
    ),
    'καδιω': (
      [
        ['jarro'],
      ],
      'κάδιν',
    ),
    'αθροιζω': (
      [
        ['reunir'],
      ],
      'ἀθροίζω',
    ),
    'αθροισον': (
      [
        ['reunir'],
      ],
      'ἀθροίζω',
    ),
    'ηθροισθη': (
      [
        ['reunir'],
      ],
      'ἀθροίζω',
    ),
    'ποιμενικοσ': (
      [
        ['pastoral'],
      ],
      'ποιμενικός',
    ),
    'ποιμενικα': (
      [
        ['pastoral'],
      ],
      'ποιμενικός',
    ),
    'ποιμενικω': (
      [
        ['pastoral'],
      ],
      'ποιμενικός',
    ),
    'πεζικοσ': (
      [
        ['infantaria'],
      ],
      'πεζικός',
    ),
    'πεζικασ': (
      [
        ['infantaria'],
      ],
      'πεζικός',
    ),
    'πεζικη': (
      [
        ['infantaria'],
      ],
      'πεζικός',
    ),
    'βρασσω': (
      [
        ['ferver'],
      ],
      'βράσσω',
    ),
    'εξεβρασεν': (
      [
        ['ferver'],
      ],
      'βράσσω',
    ),
    'εξεβρασθη': (
      [
        ['ferver'],
      ],
      'βράσσω',
    ),
    'συμμειγνυμι': (
      [
        ['misturar'],
      ],
      'συμμείγνυμι',
    ),
    'συμμειξασ': (
      [
        ['misturar'],
      ],
      'συμμείγνυμι',
    ),
    'συμμειξη': (
      [
        ['misturar'],
      ],
      'συμμείγνυμι',
    ),
    'προσβασισ': (
      [
        ['acesso'],
      ],
      'πρόσβασις',
    ),
    'προσβασιν': (
      [
        ['acesso'],
      ],
      'πρόσβασις',
    ),
    'περιστασισ': (
      [
        ['circunstância'],
      ],
      'περίστασις',
    ),
    'περιστασιν': (
      [
        ['circunstância'],
      ],
      'περίστασις',
    ),
    'αιδεομαι': (
      [
        ['envergonhar'],
      ],
      'αἰδέομαι',
    ),
    'αιδεσθεισ': (
      [
        ['envergonhar'],
      ],
      'αἰδέομαι',
    ),
    'αιδεισθαι': (
      [
        ['envergonhar'],
      ],
      'αἰδέομαι',
    ),
    'μιαιφονοσ': (
      [
        ['homicida'],
      ],
      'μιαίφονος',
    ),
    'μιαιφονον': (
      [
        ['homicida'],
      ],
      'μιαίφονος',
    ),
    'μιαιφονουσ': (
      [
        ['homicida'],
      ],
      'μιαίφονος',
    ),
    'προσβολη': (
      [
        ['ataque'],
      ],
      'προσβολή',
    ),
    'προσβολασ': (
      [
        ['ataque'],
      ],
      'προσβολή',
    ),
    'προσβολησ': (
      [
        ['ataque'],
      ],
      'προσβολή',
    ),
    'προηγοροσ': (
      [
        ['defensor'],
      ],
      'προήγορος',
    ),
    'προηγορον': (
      [
        ['defensor'],
      ],
      'προήγορος',
    ),
    'εμπνουσ': (
      [
        ['inspirado'],
      ],
      'ἔμπνους',
    ),
    'εμπνουν': (
      [
        ['inspirado'],
      ],
      'ἔμπνους',
    ),
    'θαυμασμοσ': (
      [
        ['admiração'],
      ],
      'θαυμασμός',
    ),
    'θαυμασμου': (
      [
        ['admiração'],
      ],
      'θαυμασμός',
    ),
    'θαυμασμω': (
      [
        ['admiração'],
      ],
      'θαυμασμός',
    ),
    'προγονικοσ': (
      [
        ['ancestral'],
      ],
      'προγονικός',
    ),
    'προγονικην': (
      [
        ['ancestral'],
      ],
      'προγονικός',
    ),
    'προγονικησ': (
      [
        ['ancestral'],
      ],
      'προγονικός',
    ),
    'αναζυγη': (
      [
        ['partida'],
      ],
      'ἀναζυγή',
    ),
    'αναζυγην': (
      [
        ['partida'],
      ],
      'ἀναζυγή',
    ),
    'αναζυγησ': (
      [
        ['partida'],
      ],
      'ἀναζυγή',
    ),
    'ανηκεστοσ': (
      [
        ['incurável'],
      ],
      'ἀνήκεστος',
    ),
    'ανηκεστον': (
      [
        ['incurável'],
      ],
      'ἀνήκεστος',
    ),
    'καταρατοσ': (
      [
        ['amaldiçoado'],
      ],
      'κατάρατος',
    ),
    'καταρατον': (
      [
        ['amaldiçoado'],
      ],
      'κατάρατος',
    ),
    'καταρατου': (
      [
        ['amaldiçoado'],
      ],
      'κατάρατος',
    ),
    'δεινοισ': (
      [
        ['terrível'],
      ],
      'δεινός',
    ),
    'προσθωσιν': (
      [
        ['empurrar'],
      ],
      'θώσσω',
    ),
    'ψωρα': (
      [
        ['crosta'],
      ],
      'ψώρα',
    ),
    'σταγων': (
      [
        ['gota'],
      ],
      'σταγών',
    ),
    'εναντιου': (
      [
        ['opor'],
      ],
      'ἀντίσταμαι',
    ),
    'εναντιωθηναι': (
      [
        ['opor'],
      ],
      'ἀντίσταμαι',
    ),
    'δειλωθητε': (
      [
        ['intimidar'],
      ],
      'δείλομαι',
    ),
    'εδειλωθησαν': (
      [
        ['intimidar'],
      ],
      'δείλομαι',
    ),
    'γαμαλι': (
      [
        ['Gamala'],
      ],
      'Γαμαλά',
    ),
    'γαμαλα': (
      [
        ['Gamala'],
      ],
      'Γαμαλά',
    ),
    'ευπολεμον': (
      [
        ['Eupolemo'],
      ],
      'Εὐπόλεμος',
    ),
    'ευπολεμου': (
      [
        ['Eupolemo'],
      ],
      'Εὐπόλεμος',
    ),
    'μεταλλευει': (
      [
        ['minerar'],
      ],
      'μεταλλεύω',
    ),
    'μεταλλευομενη': (
      [
        ['minerar'],
      ],
      'μεταλλεύω',
    ),
    'συνεξελευσεται': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'διεξελευση': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'σκνιπεσ': (
      [
        ['mosquito'],
      ],
      'σκνίψ',
    ),
    'σκνιπα': (
      [
        ['mosquito'],
      ],
      'σκνίψ',
    ),
    'προσηυχετο': (
      [
        ['orar'],
      ],
      'προσεύχομαι',
    ),
    'πλειαδα': (
      [
        ['Plêiades'],
      ],
      'Πλειάς',
    ),
    'πλειαδοσ': (
      [
        ['Plêiades'],
      ],
      'Πλειάς',
    ),
    // Lote LXX sem significado (27)
    'λιτανευω': (
      [
        ['suplicar'],
      ],
      'λιτανεύω',
    ),
    'λιτανευσουσιν': (
      [
        ['suplicar'],
      ],
      'λιτανεύω',
    ),
    'ελιτανευον': (
      [
        ['suplicar'],
      ],
      'λιτανεύω',
    ),
    'αντιπαλοσ': (
      [
        ['adversário'],
      ],
      'ἀντίπαλος',
    ),
    'αντιπαλουσ': (
      [
        ['adversário'],
      ],
      'ἀντίπαλος',
    ),
    'αντιπαλων': (
      [
        ['adversário'],
      ],
      'ἀντίπαλος',
    ),
    'θεοδοτοσ': (
      [
        ['Teodoto'],
      ],
      'θεόδοτος',
    ),
    'θεοδοτον': (
      [
        ['Teodoto'],
      ],
      'θεόδοτος',
    ),
    'κενεων': (
      [
        ['vazio'],
      ],
      'κενεών',
    ),
    'κενεωνα': (
      [
        ['vazio'],
      ],
      'κενεών',
    ),
    'κενεωνασ': (
      [
        ['vazio'],
      ],
      'κενεών',
    ),
    'συννυμφοσ': (
      [
        ['cunhado'],
      ],
      'σύννυμφος',
    ),
    'συννυμφου': (
      [
        ['cunhado'],
      ],
      'σύννυμφος',
    ),
    'υπαιθροσ': (
      [
        ['descoberto'],
      ],
      'ὕπαιθρος',
    ),
    'υπαιθρου': (
      [
        ['descoberto'],
      ],
      'ὕπαιθρος',
    ),
    'υπαιθρω': (
      [
        ['descoberto'],
      ],
      'ὕπαιθρος',
    ),
    'συριακοσ': (
      [
        ['sírio'],
      ],
      'Συριακός',
    ),
    'συριακησ': (
      [
        ['sírio'],
      ],
      'Συριακός',
    ),
    'συριακη': (
      [
        ['sírio'],
      ],
      'Συριακός',
    ),
    'θρασσω': (
      [
        ['ousar'],
      ],
      'θράσσω',
    ),
    'θρασυνθεντεσ': (
      [
        ['ousar'],
      ],
      'θράσσω',
    ),
    'θρασυνθεισ': (
      [
        ['ousar'],
      ],
      'θράσσω',
    ),
    'επιτηδευω': (
      [
        ['praticar'],
      ],
      'ἐπιτηδεύω',
    ),
    'επετηδευσαν': (
      [
        ['praticar'],
      ],
      'ἐπιτηδεύω',
    ),
    'επιτηδευει': (
      [
        ['praticar'],
      ],
      'ἐπιτηδεύω',
    ),
    'λιτανεια': (
      [
        ['súplica'],
      ],
      'λιτανεία',
    ),
    'λιτανειασ': (
      [
        ['súplica'],
      ],
      'λιτανεία',
    ),
    'τυραννικοσ': (
      [
        ['tirânico'],
      ],
      'τυραννικός',
    ),
    'τυραννικη': (
      [
        ['tirânico'],
      ],
      'τυραννικός',
    ),
    'τυραννικον': (
      [
        ['tirânico'],
      ],
      'τυραννικός',
    ),
    'πυριφλεγησ': (
      [
        ['flamejante'],
      ],
      'πυριφλεγής',
    ),
    'πυριφλεγη': (
      [
        ['flamejante'],
      ],
      'πυριφλεγής',
    ),
    'αφθονοσ': (
      [
        ['abundante'],
      ],
      'ἄφθονος',
    ),
    'αφθονουσ': (
      [
        ['abundante'],
      ],
      'ἄφθονος',
    ),
    'αφθονω': (
      [
        ['abundante'],
      ],
      'ἄφθονος',
    ),
    'ακινητοσ': (
      [
        ['imóvel'],
      ],
      'ἀκίνητος',
    ),
    'ακινητοι': (
      [
        ['imóvel'],
      ],
      'ἀκίνητος',
    ),
    'κακοηθησ': (
      [
        ['malicioso'],
      ],
      'κακοήθης',
    ),
    'κακοηθη': (
      [
        ['malicioso'],
      ],
      'κακοήθης',
    ),
    'οιστροσ': (
      [
        ['távão'],
      ],
      'οἶστρος',
    ),
    'οιστρων': (
      [
        ['távão'],
      ],
      'οἶστρος',
    ),
    'οιστρον': (
      [
        ['távão'],
      ],
      'οἶστρος',
    ),
    'ιδιωτικοσ': (
      [
        ['privado'],
      ],
      'ἰδιωτικός',
    ),
    'ιδιωτικα': (
      [
        ['privado'],
      ],
      'ἰδιωτικός',
    ),
    'ιδιωτικων': (
      [
        ['privado'],
      ],
      'ἰδιωτικός',
    ),
    'εποτρυνω': (
      [
        ['exortar'],
      ],
      'ἐποτρύνω',
    ),
    'εποτρυνοντεσ': (
      [
        ['exortar'],
      ],
      'ἐποτρύνω',
    ),
    'εποτρυνοντοσ': (
      [
        ['exortar'],
      ],
      'ἐποτρύνω',
    ),
    'ευπειθεια': (
      [
        ['obediência'],
      ],
      'εὐπείθεια',
    ),
    'ευπειθειασ': (
      [
        ['obediência'],
      ],
      'εὐπείθεια',
    ),
    'αθλοσ': (
      [
        ['prêmio'],
      ],
      'ἆθλος',
    ),
    'αθλων': (
      [
        ['prêmio'],
      ],
      'ἆθλος',
    ),
    'αθλα': (
      [
        ['prêmio'],
      ],
      'ἆθλος',
    ),
    'χαλεπαινω': (
      [
        ['irar'],
      ],
      'χαλεπαίνω',
    ),
    'χαλεπαινετε': (
      [
        ['irar'],
      ],
      'χαλεπαίνω',
    ),
    'εχαλεπαινεν': (
      [
        ['irar'],
      ],
      'χαλεπαίνω',
    ),
    'προασπιζω': (
      [
        ['defender'],
      ],
      'προασπίζω',
    ),
    'προασπιζει': (
      [
        ['defender'],
      ],
      'προασπίζω',
    ),
    'προασπιζοντα': (
      [
        ['defender'],
      ],
      'προασπίζω',
    ),
    'γενειασ': (
      [
        ['barba'],
      ],
      'γενειάς',
    ),
    'γενεια': (
      [
        ['barba'],
      ],
      'γενειάς',
    ),
    'γενειων': (
      [
        ['barba'],
      ],
      'γενειάς',
    ),
    'οβελισκοσ': (
      [
        ['obelisco'],
      ],
      'ὀβελίσκος',
    ),
    'οβελισκοι': (
      [
        ['obelisco'],
      ],
      'ὀβελίσκος',
    ),
    'οβελισκουσ': (
      [
        ['obelisco'],
      ],
      'ὀβελίσκος',
    ),
    'απονοια': (
      [
        ['loucura'],
      ],
      'ἀπόνοια',
    ),
    'απονοιασ': (
      [
        ['loucura'],
      ],
      'ἀπόνοια',
    ),
    'ταμιευω': (
      [
        ['economizar'],
      ],
      'ταμιεύω',
    ),
    'ταμιευεται': (
      [
        ['economizar'],
      ],
      'ταμιεύω',
    ),
    'ταμιευσεται': (
      [
        ['economizar'],
      ],
      'ταμιεύω',
    ),
    'υποσχεσισ': (
      [
        ['promessa'],
      ],
      'ὑπόσχεσις',
    ),
    'υποσχεσεων': (
      [
        ['promessa'],
      ],
      'ὑπόσχεσις',
    ),
    'υποσχεσιν': (
      [
        ['promessa'],
      ],
      'ὑπόσχεσις',
    ),
    'αδαμαστοσ': (
      [
        ['indomável'],
      ],
      'ἀδάμαστος',
    ),
    'αδαμαστα': (
      [
        ['indomável'],
      ],
      'ἀδάμαστος',
    ),
    'αδαμαντινοσ': (
      [
        ['adamantino'],
      ],
      'ἀδαμάντινος',
    ),
    'αδαμαντινον': (
      [
        ['adamantino'],
      ],
      'ἀδαμάντινος',
    ),
    'αδαμαντινου': (
      [
        ['adamantino'],
      ],
      'ἀδαμάντινος',
    ),
    'διαμαρτυρια': (
      [
        ['testemunho'],
      ],
      'διαμαρτυρία',
    ),
    'διαμαρτυριασ': (
      [
        ['testemunho'],
      ],
      'διαμαρτυρία',
    ),
    'κεντεω': (
      [
        ['picar'],
      ],
      'κεντέω',
    ),
    'κεντουσι': (
      [
        ['picar'],
      ],
      'κεντέω',
    ),
    'εξεκεντησα': (
      [
        ['picar'],
      ],
      'κεντέω',
    ),
    'τερσομαι': (
      [
        ['alegrar'],
      ],
      'τέρσομαι',
    ),
    'τερφθησεται': (
      [
        ['alegrar'],
      ],
      'τέρσομαι',
    ),
    'ετερφθην': (
      [
        ['alegrar'],
      ],
      'τέρσομαι',
    ),
    'καταθλαω': (
      [
        ['esmagar'],
      ],
      'καταθλάω',
    ),
    'κατεθλασα': (
      [
        ['esmagar'],
      ],
      'καταθλάω',
    ),
    'καταθλασαι': (
      [
        ['esmagar'],
      ],
      'καταθλάω',
    ),
    'κασια': (
      [
        ['cássia'],
      ],
      'κασία',
    ),
    'κασιασ': (
      [
        ['cássia'],
      ],
      'κασία',
    ),
    'ταραχωδησ': (
      [
        ['turbulento'],
      ],
      'ταραχώδης',
    ),
    'ταραχωδουσ': (
      [
        ['turbulento'],
      ],
      'ταραχώδης',
    ),
    'ταραχωδεσ': (
      [
        ['turbulento'],
      ],
      'ταραχώδης',
    ),
    'μηνιω': (
      [
        ['irar'],
      ],
      'μηνίω',
    ),
    'μηνιει': (
      [
        ['irar'],
      ],
      'μηνίω',
    ),
    'γηγενησ': (
      [
        ['terrestre'],
      ],
      'γηγενής',
    ),
    'γηγενουσ': (
      [
        ['terrestre'],
      ],
      'γηγενής',
    ),
    'γηγενων': (
      [
        ['terrestre'],
      ],
      'γηγενής',
    ),
    'οικητωρ': (
      [
        ['habitante'],
      ],
      'οἰκήτωρ',
    ),
    'οικητορασ': (
      [
        ['habitante'],
      ],
      'οἰκήτωρ',
    ),
    'οικητορεσ': (
      [
        ['habitante'],
      ],
      'οἰκήτωρ',
    ),
    'ακολαστοσ': (
      [
        ['dissoluto'],
      ],
      'ἀκόλαστος',
    ),
    'ακολαστου': (
      [
        ['dissoluto'],
      ],
      'ἀκόλαστος',
    ),
    'ακολαστον': (
      [
        ['dissoluto'],
      ],
      'ἀκόλαστος',
    ),
    'επιτιμησισ': (
      [
        ['repreensão'],
      ],
      'ἐπιτίμησις',
    ),
    'επιτιμησιν': (
      [
        ['repreensão'],
      ],
      'ἐπιτίμησις',
    ),
    'τανυω': (
      [
        ['estender'],
      ],
      'τανύω',
    ),
    'τανυσασ': (
      [
        ['estender'],
      ],
      'τανύω',
    ),
    'ετανυσαν': (
      [
        ['estender'],
      ],
      'τανύω',
    ),
    'πειρατησ': (
      [
        ['pirata'],
      ],
      'πειρατής',
    ),
    'πειρατου': (
      [
        ['pirata'],
      ],
      'πειρατής',
    ),
    'πειρατων': (
      [
        ['pirata'],
      ],
      'πειρατής',
    ),
    'ολεκω': (
      [
        ['destruir'],
      ],
      'ὀλέκω',
    ),
    'ολεκει': (
      [
        ['destruir'],
      ],
      'ὀλέκω',
    ),
    'ολεκομαι': (
      [
        ['destruir'],
      ],
      'ὀλέκω',
    ),
    'τραγελαφοσ': (
      [
        ['íbex'],
      ],
      'τραγέλαφος',
    ),
    'τραγελαφον': (
      [
        ['íbex'],
      ],
      'τραγέλαφος',
    ),
    'τραγελαφων': (
      [
        ['íbex'],
      ],
      'τραγέλαφος',
    ),
    'επιφημιζω': (
      [
        ['proclamar'],
      ],
      'ἐπιφημίζω',
    ),
    'επιφημιζει': (
      [
        ['proclamar'],
      ],
      'ἐπιφημίζω',
    ),
    'επιφημισηται': (
      [
        ['proclamar'],
      ],
      'ἐπιφημίζω',
    ),
    'ατελεστοσ': (
      [
        ['imperfeito'],
      ],
      'ἀτέλεστος',
    ),
    'ατελεστα': (
      [
        ['imperfeito'],
      ],
      'ἀτέλεστος',
    ),
    'ατελεστοι': (
      [
        ['imperfeito'],
      ],
      'ἀτέλεστος',
    ),
    'μακροβιοσ': (
      [
        ['longevo'],
      ],
      'μακρόβιος',
    ),
    'μακροβιοι': (
      [
        ['longevo'],
      ],
      'μακρόβιος',
    ),
    'μακροβιον': (
      [
        ['longevo'],
      ],
      'μακρόβιος',
    ),
    'ακηλιδωτοσ': (
      [
        ['imaculado'],
      ],
      'ἀκηλίδωτος',
    ),
    'ακηλιδωτον': (
      [
        ['imaculado'],
      ],
      'ἀκηλίδωτος',
    ),
    'συγγνωστοσ': (
      [
        ['perdoável'],
      ],
      'συγγνωστός',
    ),
    'συγγνωστοι': (
      [
        ['perdoável'],
      ],
      'συγγνωστός',
    ),
    'προγιγνωσκω': (
      [
        ['preconhecer'],
      ],
      'προγιγνώσκω',
    ),
    'προγνωσθηναι': (
      [
        ['preconhecer'],
      ],
      'προγιγνώσκω',
    ),
    'προεγνωσθη': (
      [
        ['preconhecer'],
      ],
      'προγιγνώσκω',
    ),
    'νοεροσ': (
      [
        ['mental'],
      ],
      'νοερός',
    ),
    'νοερον': (
      [
        ['mental'],
      ],
      'νοερός',
    ),
    'νοερων': (
      [
        ['mental'],
      ],
      'νοερός',
    ),
    'εικαζω': (
      [
        ['conjecturar'],
      ],
      'εἰκάζω',
    ),
    'εικαζει': (
      [
        ['conjecturar'],
      ],
      'εἰκάζω',
    ),
    'εικαζομεν': (
      [
        ['conjecturar'],
      ],
      'εἰκάζω',
    ),
    'γεωδησ': (
      [
        ['terroso'],
      ],
      'γεώδης',
    ),
    'γεωδουσ': (
      [
        ['terroso'],
      ],
      'γεώδης',
    ),
    'γεωδεσ': (
      [
        ['terroso'],
      ],
      'γεώδης',
    ),
    'αναβρασσω': (
      [
        ['ferver'],
      ],
      'ἀναβράσσω',
    ),
    'ανεβρασεν': (
      [
        ['ferver'],
      ],
      'ἀναβράσσω',
    ),
    'αναβρασσοντοσ': (
      [
        ['ferver'],
      ],
      'ἀναβράσσω',
    ),
    'θιασοσ': (
      [
        ['cortejo'],
      ],
      'θίασος',
    ),
    'θιασον': (
      [
        ['cortejo'],
      ],
      'θίασος',
    ),
    'θιασου': (
      [
        ['cortejo'],
      ],
      'θίασος',
    ),
    'γλυφη': (
      [
        ['entalhe'],
      ],
      'γλυφή',
    ),
    'γλυφησ': (
      [
        ['entalhe'],
      ],
      'γλυφή',
    ),
    'απαιδευσια': (
      [
        ['ignorância'],
      ],
      'ἀπαιδευσία',
    ),
    'απαιδευσιασ': (
      [
        ['ignorância'],
      ],
      'ἀπαιδευσία',
    ),
    'δοκιμασια': (
      [
        ['prova'],
      ],
      'δοκιμασία',
    ),
    'δοκιμασιασ': (
      [
        ['prova'],
      ],
      'δοκιμασία',
    ),
    'διπλασιοσ': (
      [
        ['dobro'],
      ],
      'διπλάσιος',
    ),
    'διπλασια': (
      [
        ['dobro'],
      ],
      'διπλάσιος',
    ),
    'πονεω': (
      [
        ['sofrer'],
      ],
      'πονέω',
    ),
    'πονεσει': (
      [
        ['sofrer'],
      ],
      'πονέω',
    ),
    'πονεσουσιν': (
      [
        ['sofrer'],
      ],
      'πονέω',
    ),
    'σηπη': (
      [
        ['podridão'],
      ],
      'σήπη',
    ),
    'σηψιν': (
      [
        ['podridão'],
      ],
      'σήπη',
    ),
    'ολισθανω': (
      [
        ['escorregar'],
      ],
      'ὀλισθάνω',
    ),
    'ολισθανειν': (
      [
        ['escorregar'],
      ],
      'ὀλισθάνω',
    ),
    'ολισθανων': (
      [
        ['escorregar'],
      ],
      'ὀλισθάνω',
    ),
    'πρωτογονοσ': (
      [
        ['primogênito'],
      ],
      'πρωτόγονος',
    ),
    'πρωτογονω': (
      [
        ['primogênito'],
      ],
      'πρωτόγονος',
    ),
    'πρωτογονα': (
      [
        ['primogênito'],
      ],
      'πρωτόγονος',
    ),
    'σιωπη': (
      [
        ['silêncio'],
      ],
      'σιωπή',
    ),
    'σιωπην': (
      [
        ['silêncio'],
      ],
      'σιωπή',
    ),
    'σιωπησ': (
      [
        ['silêncio'],
      ],
      'σιωπή',
    ),
    'μειγνυμι': (
      [
        ['misturar'],
      ],
      'μείγνυμι',
    ),
    'μισγουσι': (
      [
        ['misturar'],
      ],
      'μείγνυμι',
    ),
    'μισγουσιν': (
      [
        ['misturar'],
      ],
      'μείγνυμι',
    ),
    'εμπυροσ': (
      [
        ['inflamado'],
      ],
      'ἔμπυρος',
    ),
    'εμπυρων': (
      [
        ['inflamado'],
      ],
      'ἔμπυρος',
    ),
    'εμπυροι': (
      [
        ['inflamado'],
      ],
      'ἔμπυρος',
    ),
    'καταθυμιοσ': (
      [
        ['desejado'],
      ],
      'καταθύμιος',
    ),
    'καταθυμια': (
      [
        ['desejado'],
      ],
      'καταθύμιος',
    ),
    'καταθυμιον': (
      [
        ['desejado'],
      ],
      'καταθύμιος',
    ),
    'οιωνιζομαι': (
      [
        ['augurar'],
      ],
      'οἰωνίζομαι',
    ),
    'οιωνιζεται': (
      [
        ['augurar'],
      ],
      'οἰωνίζομαι',
    ),
    'οιωνιζομενοσ': (
      [
        ['augurar'],
      ],
      'οἰωνίζομαι',
    ),
    'προιμοσ': (
      [
        ['precoce'],
      ],
      'πρόϊμος',
    ),
    'προιμα': (
      [
        ['precoce'],
      ],
      'πρόϊμος',
    ),
    'προιμον': (
      [
        ['precoce'],
      ],
      'πρόϊμος',
    ),
    'ζιβυνη': (
      [
        ['azagaia'],
      ],
      'ζιβύνη',
    ),
    'ζιβυνασ': (
      [
        ['azagaia'],
      ],
      'ζιβύνη',
    ),
    'ζιβυνην': (
      [
        ['azagaia'],
      ],
      'ζιβύνη',
    ),
    'ιταμια': (
      [
        ['audácia'],
      ],
      'ἰταμία',
    ),
    'ιταμιασ': (
      [
        ['audácia'],
      ],
      'ἰταμία',
    ),
    'μονιμοσ': (
      [
        ['permanente'],
      ],
      'μόνιμος',
    ),
    'μονιμων': (
      [
        ['permanente'],
      ],
      'μόνιμος',
    ),
    'μονιμον': (
      [
        ['permanente'],
      ],
      'μόνιμος',
    ),
    'τριχαπτοσ': (
      [
        ['torcido'],
      ],
      'τρίχαπτος',
    ),
    'τριχαπτα': (
      [
        ['torcido'],
      ],
      'τρίχαπτος',
    ),
    'τριχαπτω': (
      [
        ['torcido'],
      ],
      'τρίχαπτος',
    ),
    'μαγειρεια': (
      [
        ['cozinha'],
      ],
      'μαγειρεία',
    ),
    'μαγειρειων': (
      [
        ['cozinha'],
      ],
      'μαγειρεία',
    ),
    'πανθηρ': (
      [
        ['pantera'],
      ],
      'πάνθηρ',
    ),
    'καρπιμοσ': (
      [
        ['frutífero'],
      ],
      'κάρπιμος',
    ),
    'καρπιμον': (
      [
        ['frutífero'],
      ],
      'κάρπιμος',
    ),
    'ελαω': (
      [
        ['conduzir'],
      ],
      'ἐλάω',
    ),
    'συνηλασαν': (
      [
        ['conduzir'],
      ],
      'ἐλάω',
    ),
    'ανειλατο': (
      [
        ['conduzir'],
      ],
      'ἐλάω',
    ),
    'μιλτοσ': (
      [
        ['ocre'],
      ],
      'μίλτος',
    ),
    'μιλτω': (
      [
        ['ocre'],
      ],
      'μίλτος',
    ),
    'χερσαιοσ': (
      [
        ['terrestre'],
      ],
      'χερσαῖος',
    ),
    'χερσαια': (
      [
        ['terrestre'],
      ],
      'χερσαῖος',
    ),
    'σηρων': (
      [
        ['Seir'],
      ],
      'Σήρ',
    ),
    'περιπολια': (
      [
        ['arredores'],
      ],
      'περιπόλιος',
    ),
    'υπεθηκεν': (
      [
        ['pôr'],
      ],
      'ὑποτίθημι',
    ),
    // Lote LXX sem significado (28)
    'εκτριβη': (
      [
        ['destruição'],
      ],
      'ἐκτριβή',
    ),
    'αμαυροω': (
      [
        ['escurecer'],
      ],
      'ἀμαυρόω',
    ),
    'αμαυροι': (
      [
        ['escurecer'],
      ],
      'ἀμαυρόω',
    ),
    'δραξ': (
      [
        ['punhado'],
      ],
      'δράξ',
    ),
    'χωνευσισ': (
      [
        ['fundição'],
      ],
      'χώνευσις',
    ),
    'χωνευσιν': (
      [
        ['fundição'],
      ],
      'χώνευσις',
    ),
    'αυρα': (
      [
        ['brisa'],
      ],
      'αὔρα',
    ),
    'αυρασ': (
      [
        ['brisa'],
      ],
      'αὔρα',
    ),
    'διφθερα': (
      [
        ['couro'],
      ],
      'διφθέρα',
    ),
    'διφθερασ': (
      [
        ['couro'],
      ],
      'διφθέρα',
    ),
    'ελλειχω': (
      [
        ['lamber'],
      ],
      'ἐλλείχω',
    ),
    'ελειξαν': (
      [
        ['lamber'],
      ],
      'ἐλλείχω',
    ),
    'συμβοηθοσ': (
      [
        ['ajudante'],
      ],
      'συμβοηθός',
    ),
    'συμβοηθοι': (
      [
        ['ajudante'],
      ],
      'συμβοηθός',
    ),
    'πτερον': (
      [
        ['asa'],
      ],
      'πτερόν',
    ),
    'πτεροισ': (
      [
        ['asa'],
      ],
      'πτερόν',
    ),
    'στρατοκηρυξ': (
      [
        ['arauto'],
      ],
      'στρατοκῆρυξ',
    ),
    'υδρισκη': (
      [
        ['jarra'],
      ],
      'ὑδρίσκη',
    ),
    'υδρισκην': (
      [
        ['jarra'],
      ],
      'ὑδρίσκη',
    ),
    'τολυπη': (
      [
        ['novelo'],
      ],
      'τολύπη',
    ),
    'τολυπην': (
      [
        ['novelo'],
      ],
      'τολύπη',
    ),
    'επισκαζω': (
      [
        ['mancar'],
      ],
      'ἐπισκάζω',
    ),
    'επεσκαζεν': (
      [
        ['mancar'],
      ],
      'ἐπισκάζω',
    ),
    'ακρωτηριον': (
      [
        ['promontório'],
      ],
      'ἀκρωτήριον',
    ),
    'ακρωτηριοισ': (
      [
        ['promontório'],
      ],
      'ἀκρωτήριον',
    ),
    'επιβατησ': (
      [
        ['passageiro'],
      ],
      'ἐπιβάτης',
    ),
    'συγκοπτω': (
      [
        ['cortar'],
      ],
      'συγκόπτω',
    ),
    'συγκοπτειν': (
      [
        ['cortar'],
      ],
      'συγκόπτω',
    ),
    'καταπατησισ': (
      [
        ['pisoteamento'],
      ],
      'καταπάτησις',
    ),
    'καταπατησιν': (
      [
        ['pisoteamento'],
      ],
      'καταπάτησις',
    ),
    'φιλογυναιοσ': (
      [
        ['mulherengo'],
      ],
      'φιλογύναιος',
    ),
    'ευπροσωποσ': (
      [
        ['formoso'],
      ],
      'εὐπρόσωπος',
    ),
    'ολοκαυτοσ': (
      [
        ['holocausto'],
      ],
      'ὁλόκαυτος',
    ),
    'εκπρεπησ': (
      [
        ['evidente'],
      ],
      'ἐκπρεπής',
    ),
    'εκπρεπη': (
      [
        ['evidente'],
      ],
      'ἐκπρεπής',
    ),
    'αδιαλυτοσ': (
      [
        ['indissolúvel'],
      ],
      'ἀδιάλυτος',
    ),
    'αδιαλυτον': (
      [
        ['indissolúvel'],
      ],
      'ἀδιάλυτος',
    ),
    'πατημα': (
      [
        ['pisada'],
      ],
      'πάτημα',
    ),
    'γεισον': (
      [
        ['beiral'],
      ],
      'γεῖσον',
    ),
    'γεισων': (
      [
        ['beiral'],
      ],
      'γεῖσον',
    ),
    'σκοπελοσ': (
      [
        ['rochedo'],
      ],
      'σκόπελος',
    ),
    'σκοπελον': (
      [
        ['rochedo'],
      ],
      'σκόπελος',
    ),
    'γνωριστησ': (
      [
        ['intérprete'],
      ],
      'γνωριστής',
    ),
    'γνωριστασ': (
      [
        ['intérprete'],
      ],
      'γνωριστής',
    ),
    'αβιδα': (
      [
        ['Abida'],
      ],
      'ἄβιδα',
    ),
    'αρανη': (
      [
        ['Arã'],
      ],
      'ἀράνη',
    ),
    'αραν': (
      [
        ['Arã'],
      ],
      'ἀράνη',
    ),
    'θαποσ': (
      [
        ['Tapua'],
      ],
      'θάπος',
    ),
    'θαπουσ': (
      [
        ['Tapua'],
      ],
      'θάπος',
    ),
    'εκτυπωσισ': (
      [
        ['impressão'],
      ],
      'ἐκτύπωσις',
    ),
    'εκτυπωσιν': (
      [
        ['impressão'],
      ],
      'ἐκτύπωσις',
    ),
    'πενταπλουσ': (
      [
        ['quíntuplo'],
      ],
      'πενταπλοῦς',
    ),
    'πενταπλασ': (
      [
        ['quíntuplo'],
      ],
      'πενταπλοῦς',
    ),
    'τετρακοσιοστοσ': (
      [
        ['quadringentésimo'],
      ],
      'τετρακοσιοστός',
    ),
    'τετρακοσιοστω': (
      [
        ['quadringentésimo'],
      ],
      'τετρακοσιοστός',
    ),
    'δαρδα': (
      [
        ['Darda'],
      ],
      'δάρδα',
    ),
    'πηδαω': (
      [
        ['saltar'],
      ],
      'πηδάω',
    ),
    'πηδαν': (
      [
        ['saltar'],
      ],
      'πηδάω',
    ),
    'βαλεκεσ': (
      [
        ['Balaque'],
      ],
      'βάλεκες',
    ),
    'βαλεκ': (
      [
        ['Balaque'],
      ],
      'βάλεκες',
    ),
    'κροκοδειλοσ': (
      [
        ['crocodilo'],
      ],
      'κροκόδειλος',
    ),
    'μυγαλη': (
      [
        ['musaranho'],
      ],
      'μυγαλῆ',
    ),
    'χαμαιλεων': (
      [
        ['camaleão'],
      ],
      'χαμαιλέων',
    ),
    'σαυρα': (
      [
        ['lagartixa'],
      ],
      'σαύρα',
    ),
    'τηλαυγημα': (
      [
        ['brilho'],
      ],
      'τηλαύγημα',
    ),
    'βασα': (
      [
        ['Baasa'],
      ],
      'βασά',
    ),
    'συλλοχισμοσ': (
      [
        ['raciocínio'],
      ],
      'συλλοχισμός',
    ),
    'δορατοφοροσ': (
      [
        ['lanceiro'],
      ],
      'δορατοφόρος',
    ),
    'δορατοφοροι': (
      [
        ['lanceiro'],
      ],
      'δορατοφόρος',
    ),
    'αρτοκοπικοσ': (
      [
        ['cesto'],
      ],
      'ἀρτοκοπικός',
    ),
    'αρτοκοπικον': (
      [
        ['cesto'],
      ],
      'ἀρτοκοπικός',
    ),
    'υπερμεγεθησ': (
      [
        ['enorme'],
      ],
      'ὑπερμεγέθης',
    ),
    'οφρυα': (
      [
        ['sobrancelha'],
      ],
      'ὀφρύα',
    ),
    'οφρυασ': (
      [
        ['sobrancelha'],
      ],
      'ὀφρύα',
    ),
    'διαβαθρα': (
      [
        ['degrau'],
      ],
      'διαβάθρα',
    ),
    'διαβαθρασ': (
      [
        ['degrau'],
      ],
      'διαβάθρα',
    ),
    'υποστημα': (
      [
        ['sedimento'],
      ],
      'ὑπόστημα',
    ),
    'επιστηριγμα': (
      [
        ['apoio'],
      ],
      'ἐπιστήριγμα',
    ),
    'επισαγμα': (
      [
        ['sela'],
      ],
      'ἐπίσαγμα',
    ),
    'εποικιον': (
      [
        ['colônia'],
      ],
      'ἐποίκιον',
    ),
    'εποικιοισ': (
      [
        ['colônia'],
      ],
      'ἐποίκιον',
    ),
    'αποκλυζω': (
      [
        ['lavar'],
      ],
      'ἀποκλύζω',
    ),
    'αποκλυζειν': (
      [
        ['lavar'],
      ],
      'ἀποκλύζω',
    ),
    'κορυνη': (
      [
        ['clava'],
      ],
      'κορύνη',
    ),
    'κορυνην': (
      [
        ['clava'],
      ],
      'κορύνη',
    ),
    'ποδιστηρ': (
      [
        ['grilhão'],
      ],
      'ποδιστήρ',
    ),
    'ποδιστηρασ': (
      [
        ['grilhão'],
      ],
      'ποδιστήρ',
    ),
    'αποπομπη': (
      [
        ['expulsão'],
      ],
      'ἀποπομπή',
    ),
    'αποπομπην': (
      [
        ['expulsão'],
      ],
      'ἀποπομπή',
    ),
    'οπλοφοροσ': (
      [
        ['armado'],
      ],
      'ὁπλοφόρος',
    ),
    'οπλοφορων': (
      [
        ['armado'],
      ],
      'ὁπλοφόρος',
    ),
    'εδνασ': (
      [
        ['dote'],
      ],
      'ἑδνάς',
    ),
    'ασεβημα': (
      [
        ['ímpiedade'],
      ],
      'ἀσέβημα',
    ),
    'μυσεροσ': (
      [
        ['detestável'],
      ],
      'μυσερός',
    ),
    'μυσερον': (
      [
        ['detestável'],
      ],
      'μυσερός',
    ),
    'ρωγασ': (
      [
        ['fenda'],
      ],
      'ῥωγάς',
    ),
    'οπλοθηκη': (
      [
        ['arsenal'],
      ],
      'ὁπλοθήκη',
    ),
    'οπλοθηκασ': (
      [
        ['arsenal'],
      ],
      'ὁπλοθήκη',
    ),
    'τετραπεδοσ': (
      [
        ['quadrúpede'],
      ],
      'τετράπεδος',
    ),
    'τετραπεδουσ': (
      [
        ['quadrúpede'],
      ],
      'τετράπεδος',
    ),
    'πτιλοσ': (
      [
        ['calvo'],
      ],
      'πτίλος',
    ),
    'επακουστοσ': (
      [
        ['audível'],
      ],
      'ἐπακουστός',
    ),
    'καρποω': (
      [
        ['frutificar'],
      ],
      'καρπόω',
    ),
    'καρπουσθαι': (
      [
        ['frutificar'],
      ],
      'καρπόω',
    ),
    'τεκτονικοσ': (
      [
        ['carpintaria'],
      ],
      'τεκτονικός',
    ),
    'τεκτονικα': (
      [
        ['carpintaria'],
      ],
      'τεκτονικός',
    ),
    'γενικοσ': (
      [
        ['geral'],
      ],
      'γενικός',
    ),
    'γενικησ': (
      [
        ['geral'],
      ],
      'γενικός',
    ),
    'δημαγωγια': (
      [
        ['demagogia'],
      ],
      'δημαγωγία',
    ),
    'δημαγωγιασ': (
      [
        ['demagogia'],
      ],
      'δημαγωγία',
    ),
    'ενδελεχησ': (
      [
        ['contínuo'],
      ],
      'ἐνδελεχής',
    ),
    'ενδελεχουσ': (
      [
        ['contínuo'],
      ],
      'ἐνδελεχής',
    ),
    'δαπανημα': (
      [
        ['despesa'],
      ],
      'δαπάνημα',
    ),
    'γαζοφυλαξ': (
      [
        ['tesouraria'],
      ],
      'γαζοφύλαξ',
    ),
    'γαζοφυλαξι': (
      [
        ['tesouraria'],
      ],
      'γαζοφύλαξ',
    ),
    'επιβολη': (
      [
        ['empreendimento'],
      ],
      'ἐπιβολή',
    ),
    'απαγωγη': (
      [
        ['rapto'],
      ],
      'ἀπαγωγή',
    ),
    'ευθαρσησ': (
      [
        ['corajoso'],
      ],
      'εὐθαρσής',
    ),
    'ελαινοσ': (
      [
        ['oliveira'],
      ],
      'ἐλάϊνος',
    ),
    'ελαινον': (
      [
        ['oliveira'],
      ],
      'ἐλάϊνος',
    ),
    'εμποδοστατησ': (
      [
        ['estorvo'],
      ],
      'ἐμποδοστάτης',
    ),
    'ονοματογραφια': (
      [
        ['onomástica'],
      ],
      'ὀνοματογραφία',
    ),
    'χρυσοειδησ': (
      [
        ['dourado'],
      ],
      'χρυσοειδής',
    ),
    'χρυσοειδη': (
      [
        ['dourado'],
      ],
      'χρυσοειδής',
    ),
    'χαμαιπετησ': (
      [
        ['rasteiro'],
      ],
      'χαμαιπετής',
    ),
    'ευκολοσ': (
      [
        ['fácil'],
      ],
      'εὔκολος',
    ),
    'ευκολοι': (
      [
        ['fácil'],
      ],
      'εὔκολος',
    ),
    'πενθικοσ': (
      [
        ['lutuoso'],
      ],
      'πενθικός',
    ),
    'πενθικα': (
      [
        ['lutuoso'],
      ],
      'πενθικός',
    ),
    'ισχιασ': (
      [
        ['quadril'],
      ],
      'ἰσχιάς',
    ),
    'ισχιων': (
      [
        ['quadril'],
      ],
      'ἰσχιάς',
    ),
    'επιχωρησισ': (
      [
        ['concessão'],
      ],
      'ἐπιχώρησις',
    ),
    'επιχωρησιν': (
      [
        ['concessão'],
      ],
      'ἐπιχώρησις',
    ),
    'εγκτησισ': (
      [
        ['aquisição'],
      ],
      'ἔγκτησις',
    ),
    'εγκτησιν': (
      [
        ['aquisição'],
      ],
      'ἔγκτησις',
    ),
    'διαπρασισ': (
      [
        ['venda'],
      ],
      'διάπρασις',
    ),
    'κατοχιμοσ': (
      [
        ['possuidor'],
      ],
      'κατόχιμος',
    ),
    'κατοχιμοι': (
      [
        ['possuidor'],
      ],
      'κατόχιμος',
    ),
    'επαρμα': (
      [
        ['elevação'],
      ],
      'ἔπαρμα',
    ),
    'εκουσιασμοσ': (
      [
        ['voluntariedade'],
      ],
      'ἑκουσιασμός',
    ),
    'εκουσιασμου': (
      [
        ['voluntariedade'],
      ],
      'ἑκουσιασμός',
    ),
    'επισκευαζω': (
      [
        ['reparar'],
      ],
      'ἐπισκευάζω',
    ),
    'επισκευαζη': (
      [
        ['reparar'],
      ],
      'ἐπισκευάζω',
    ),
    'φλογινοσ': (
      [
        ['ardente'],
      ],
      'φλόγινος',
    ),
    'φλογινην': (
      [
        ['ardente'],
      ],
      'φλόγινος',
    ),
    'σιτοδεια': (
      [
        ['fome'],
      ],
      'σιτοδεία',
    ),
    'σποδοειδησ': (
      [
        ['cinzento'],
      ],
      'σποδοειδής',
    ),
    'σποδοειδη': (
      [
        ['cinzento'],
      ],
      'σποδοειδής',
    ),
    'τιμημα': (
      [
        ['preço'],
      ],
      'τίμημα',
    ),
    'κουρα': (
      [
        ['tosquia'],
      ],
      'κούρα',
    ),
    'κρηνη': (
      [
        ['fonte'],
      ],
      'κρήνη',
    ),
    'κρηνησ': (
      [
        ['fonte'],
      ],
      'κρήνη',
    ),
    'ενορκοσ': (
      [
        ['jurado'],
      ],
      'ἔνορκος',
    ),
    'ενορκοι': (
      [
        ['jurado'],
      ],
      'ἔνορκος',
    ),
    'γευω': (
      [
        ['provar'],
      ],
      'γεύω',
    ),
    'γευσωμαι': (
      [
        ['provar'],
      ],
      'γεύω',
    ),
    'αζανια': (
      [
        ['Azânia'],
      ],
      'Αζανία',
    ),
    'καλλαισ': (
      [
        ['Calai'],
      ],
      'κάλλαϊς',
    ),
    'καλλαι': (
      [
        ['Calai'],
      ],
      'κάλλαϊς',
    ),
    'αφθοροσ': (
      [
        ['incorruptível'],
      ],
      'ἄφθορος',
    ),
    'αφθορα': (
      [
        ['incorruptível'],
      ],
      'ἄφθορος',
    ),
    'σμυρνινοσ': (
      [
        ['mirra'],
      ],
      'σμύρνινος',
    ),
    'σμυρνινω': (
      [
        ['mirra'],
      ],
      'σμύρνινος',
    ),
    'διαγωγη': (
      [
        ['comportamento'],
      ],
      'διαγωγή',
    ),
    'διαγωγην': (
      [
        ['comportamento'],
      ],
      'διαγωγή',
    ),
    'ενυπνιαστησ': (
      [
        ['sonhador'],
      ],
      'ἐνυπνιαστής',
    ),
    'στυρακινοσ': (
      [
        ['estoraque'],
      ],
      'στυράκινος',
    ),
    'στυρακινην': (
      [
        ['estoraque'],
      ],
      'στυράκινος',
    ),
    'πικρασμοσ': (
      [
        ['amargor'],
      ],
      'πικρασμός',
    ),
    'πικρασμω': (
      [
        ['amargor'],
      ],
      'πικρασμός',
    ),
    'θαρσυνω': (
      [
        ['encorajar'],
      ],
      'θαρσύνω',
    ),
    'θαρσυνον': (
      [
        ['encorajar'],
      ],
      'θαρσύνω',
    ),
    'καταμηνιοσ': (
      [
        ['mensal'],
      ],
      'καταμήνιος',
    ),
    'καταμηνιων': (
      [
        ['mensal'],
      ],
      'καταμήνιος',
    ),
    'χρωμα': (
      [
        ['cor'],
      ],
      'χρῶμα',
    ),
    'χειριζω': (
      [
        ['manipular'],
      ],
      'χειρίζω',
    ),
    'χειριζειν': (
      [
        ['manipular'],
      ],
      'χειρίζω',
    ),
    'μεταιτιοσ': (
      [
        ['cúmplice'],
      ],
      'μεταίτιος',
    ),
    'μεταιτιουσ': (
      [
        ['cúmplice'],
      ],
      'μεταίτιος',
    ),
    'ευγνωμοσυνη': (
      [
        ['gratidão'],
      ],
      'εὐγνωμοσύνη',
    ),
    'ευγνωμοσυνην': (
      [
        ['gratidão'],
      ],
      'εὐγνωμοσύνη',
    ),
    'επικρατησισ': (
      [
        ['domínio'],
      ],
      'ἐπικράτησις',
    ),
    'επικρατησιν': (
      [
        ['domínio'],
      ],
      'ἐπικράτησις',
    ),
    'κωθων': (
      [
        ['copo'],
      ],
      'κώθων',
    ),
    'ενορκιοσ': (
      [
        ['juramentado'],
      ],
      'ἐνόρκιος',
    ),
    'ενορκιον': (
      [
        ['juramentado'],
      ],
      'ἐνόρκιος',
    ),
    'βατανη': (
      [
        ['Bataneia'],
      ],
      'βατάνη',
    ),
    'στεμφυλισ': (
      [
        ['bagaço'],
      ],
      'στεμφυλίς',
    ),
    'στεμφυλων': (
      [
        ['bagaço'],
      ],
      'στεμφυλίς',
    ),
    'γιγαρτισ': (
      [
        ['semente'],
      ],
      'γιγαρτίς',
    ),
    'γιγαρτου': (
      [
        ['semente'],
      ],
      'γιγαρτίς',
    ),
    'επιστρατοπεδευω': (
      [
        ['acampar'],
      ],
      'ἐπιστρατοπεδεύω',
    ),
    'επεστρατοπεδευσαν': (
      [
        ['acampar'],
      ],
      'ἐπιστρατοπεδεύω',
    ),
    'καταβρωσισ': (
      [
        ['devoração'],
      ],
      'κατάβρωσις',
    ),
    'καταβρωσιν': (
      [
        ['devoração'],
      ],
      'κατάβρωσις',
    ),
    'γαυριαω': (
      [
        ['exultar'],
      ],
      'γαυριάω',
    ),
    'εγαυριασαν': (
      [
        ['exultar'],
      ],
      'γαυριάω',
    ),
    'αναστεμα': (
      [
        ['anatema'],
      ],
      'ἀνάστεμα',
    ),
    'απατησισ': (
      [
        ['engano'],
      ],
      'ἀπάτησις',
    ),
    'απατησιν': (
      [
        ['engano'],
      ],
      'ἀπάτησις',
    ),
    'παραζευγνυμι': (
      [
        ['jungir'],
      ],
      'παραζεύγνυμι',
    ),
    'παρεζευξαν': (
      [
        ['jungir'],
      ],
      'παραζεύγνυμι',
    ),
    'σπανιζω': (
      [
        ['escassear'],
      ],
      'σπανίζω',
    ),
    'εσπανισθη': (
      [
        ['escassear'],
      ],
      'σπανίζω',
    ),
    'επιτηδευμα': (
      [
        ['prática'],
      ],
      'ἐπιτήδευμα',
    ),
    'εφελκω': (
      [
        ['atrair'],
      ],
      'ἐφέλκω',
    ),
    'εφελκηται': (
      [
        ['atrair'],
      ],
      'ἐφέλκω',
    ),
    'ανθινοσ': (
      [
        ['florido'],
      ],
      'ἄνθινος',
    ),
    'ανθινον': (
      [
        ['florido'],
      ],
      'ἄνθινος',
    ),
    'χορεια': (
      [
        ['dança'],
      ],
      'χορεία',
    ),
    'ανυπερβλητοσ': (
      [
        ['insuperável'],
      ],
      'ἀνυπέρβλητος',
    ),
    'θυια': (
      [
        ['tuia'],
      ],
      'θυία',
    ),
    'κυνικοσ': (
      [
        ['cínico'],
      ],
      'κυνικός',
    ),
    'ακοντιζω': (
      [
        ['arremessar'],
      ],
      'ἀκοντίζω',
    ),
    'πλοκη': (
      [
        ['trama'],
      ],
      'πλοκή',
    ),
    'πλοκησ': (
      [
        ['trama'],
      ],
      'πλοκή',
    ),
    'καταναγκαζω': (
      [
        ['compelir'],
      ],
      'καταναγκάζω',
    ),
    'καταναγκαζοντεσ': (
      [
        ['compelir'],
      ],
      'καταναγκάζω',
    ),
    'αθροισμα': (
      [
        ['coleção'],
      ],
      'ἄθροισμα',
    ),
    'κοντοσ': (
      [
        ['curto'],
      ],
      'κοντός',
    ),
    'συλλοχαω': (
      [
        ['emboscar'],
      ],
      'συλλοχάω',
    ),
    'συνελοχησεν': (
      [
        ['emboscar'],
      ],
      'συλλοχάω',
    ),
    'συγκλητοσ': (
      [
        ['senado'],
      ],
      'σύγκλητος',
    ),
    'συγκλητοι': (
      [
        ['senado'],
      ],
      'σύγκλητος',
    ),
    'δειλαινω': (
      [
        ['temer'],
      ],
      'δειλαίνω',
    ),
    'δειλανθη': (
      [
        ['temer'],
      ],
      'δειλαίνω',
    ),
    'περιστηθιον': (
      [
        ['peitoral'],
      ],
      'περιστήθιον',
    ),
    'ευπατωρ': (
      [
        ['Eupátor'],
      ],
      'εὐπάτωρ',
    ),
    'κατακολουω': (
      [
        ['seguir'],
      ],
      'κατακολούω',
    ),
    'κατακολουθειν': (
      [
        ['seguir'],
      ],
      'κατακολούω',
    ),
    'συγκρουσμοσ': (
      [
        ['colisão'],
      ],
      'συγκρουσμός',
    ),
    'συγκρουσμου': (
      [
        ['colisão'],
      ],
      'συγκρουσμός',
    ),
    'οιωνισμα': (
      [
        ['presságio'],
      ],
      'οἰώνισμα',
    ),
    'επακροασισ': (
      [
        ['audiência'],
      ],
      'ἐπακρόασις',
    ),
    'δισχιλιασ': (
      [
        ['dois mil'],
      ],
      'δισχιλιάς',
    ),
    'δισχιλια': (
      [
        ['dois mil'],
      ],
      'δισχιλιάς',
    ),
    'ηγησισ': (
      [
        ['liderança'],
      ],
      'ἥγησις',
    ),
    'ηγησιν': (
      [
        ['liderança'],
      ],
      'ἥγησις',
    ),
    'ατελεια': (
      [
        ['imperfeição'],
      ],
      'ἀτέλεια',
    ),
    'ατελειασ': (
      [
        ['imperfeição'],
      ],
      'ἀτέλεια',
    ),
    'συναντομαι': (
      [
        ['encontrar'],
      ],
      'συνάντομαι',
    ),
    'συνηντων': (
      [
        ['encontrar'],
      ],
      'συνάντομαι',
    ),
    'τοπαρχια': (
      [
        ['província'],
      ],
      'τοπαρχία',
    ),
    'τοπαρχιασ': (
      [
        ['província'],
      ],
      'τοπαρχία',
    ),
    'σαμαριτησ': (
      [
        ['samaritano'],
      ],
      'Σαμαρίτης',
    ),
    'σαμαριτιν': (
      [
        ['samaritano'],
      ],
      'Σαμαρίτης',
    ),
    'πρεσβευτησ': (
      [
        ['embaixador'],
      ],
      'πρεσβευτής',
    ),
    'πρεσβευτασ': (
      [
        ['embaixador'],
      ],
      'πρεσβευτής',
    ),
    'κινημα': (
      [
        ['movimento'],
      ],
      'κίνημα',
    ),
    'οικησισ': (
      [
        ['habitação'],
      ],
      'οἴκησις',
    ),
    'οικησιν': (
      [
        ['habitação'],
      ],
      'οἴκησις',
    ),
    'κομμα': (
      [
        ['fragmento'],
      ],
      'κόμμα',
    ),
    'καταφθορα': (
      [
        ['ruína'],
      ],
      'καταφθορά',
    ),
    'καταφθορασ': (
      [
        ['ruína'],
      ],
      'καταφθορά',
    ),
    'παραστασισ': (
      [
        ['aparência'],
      ],
      'παράστασις',
    ),
    'παραστασιν': (
      [
        ['aparência'],
      ],
      'παράστασις',
    ),
    'χαλκευω': (
      [
        ['forjar'],
      ],
      'χαλκεύω',
    ),
    'χαλκευειν': (
      [
        ['forjar'],
      ],
      'χαλκεύω',
    ),
    'επιστρατηγοσ': (
      [
        ['general'],
      ],
      'ἐπιστράτηγος',
    ),
    'επιστρατηγον': (
      [
        ['general'],
      ],
      'ἐπιστράτηγος',
    ),
    'ογδοηκοστοσ': (
      [
        ['octogésimo'],
      ],
      'ὀγδοηκοστός',
    ),
    'ογδοηκοστου': (
      [
        ['octogésimo'],
      ],
      'ὀγδοηκοστός',
    ),
    'αντρον': (
      [
        ['caverna'],
      ],
      'ἄντρον',
    ),
    'εγχει': (
      [
        ['derramar'],
      ],
      'ἐγχέω',
    ),
    'ιστιοισ': (
      [
        ['vela'],
      ],
      'ἱστίον',
    ),
    'πωγωνι': (
      [
        ['barba'],
      ],
      'πώγων',
    ),
    'στημων': (
      [
        ['fio'],
      ],
      'στῆμα',
    ),
    'αμοριτην': (
      [
        ['amorreu'],
      ],
      'ἀμορίτης',
    ),
    'σκεπαρνοισ': (
      [
        ['enxó'],
      ],
      'σκέπαρνον',
    ),
    'σαλαμια': (
      [
        ['Salamina'],
      ],
      'Σαλαμίς',
    ),
    'σαγματα': (
      [
        ['carga'],
      ],
      'σάγμα',
    ),
    'ψαλτωδειν': (
      [
        ['salmodiar'],
      ],
      'ψαλτῳδέω',
    ),
    'υπεροψει': (
      [
        ['desprezar'],
      ],
      'ὑπεροράω',
    ),
    'λιχην': (
      [
        ['líquen'],
      ],
      'λιχήν',
    ),
    'ειργον': (
      [
        ['impedir'],
      ],
      'εἴργω',
    ),
    'ζυγοισ': (
      [
        ['jugo'],
      ],
      'ζυγόν',
    ),
    'πολυπληθυνω': (
      [
        ['multiplicar'],
      ],
      'πολυπληθύνω',
    ),
    'περιρραινων': (
      [
        ['aspergir'],
      ],
      'ῥαίνω',
    ),
    // Lote LXX sem significado (29)
    'επινεφησ': (
      [
        ['nublado'],
      ],
      'ἐπινεφής',
    ),
    'αντρωδησ': (
      [
        ['cavernoso'],
      ],
      'ἀντρώδης',
    ),
    'αντρωδη': (
      [
        ['cavernoso'],
      ],
      'ἀντρώδης',
    ),
    'περιβοητοσ': (
      [
        ['famoso'],
      ],
      'περιβόητος',
    ),
    'περιβοητον': (
      [
        ['famoso'],
      ],
      'περιβόητος',
    ),
    'συγγραφευσ': (
      [
        ['escritor'],
      ],
      'συγγραφεύς',
    ),
    'συγγραφει': (
      [
        ['escritor'],
      ],
      'συγγραφεύς',
    ),
    'διακοσμησισ': (
      [
        ['ornamento'],
      ],
      'διακόσμησις',
    ),
    'διακοσμησιν': (
      [
        ['ornamento'],
      ],
      'διακόσμησις',
    ),
    'μεταφρασισ': (
      [
        ['tradução'],
      ],
      'μετάφρασις',
    ),
    'μεταφρασιν': (
      [
        ['tradução'],
      ],
      'μετάφρασις',
    ),
    'συγχωρητεοσ': (
      [
        ['perdoável'],
      ],
      'συγχωρητέος',
    ),
    'συγχωρητεον': (
      [
        ['perdoável'],
      ],
      'συγχωρητέος',
    ),
    'ευηθησ': (
      [
        ['ingênuo'],
      ],
      'εὐήθης',
    ),
    'ευηθεσ': (
      [
        ['ingênuo'],
      ],
      'εὐήθης',
    ),
    'εκκομιδη': (
      [
        ['transporte'],
      ],
      'ἐκκομιδή',
    ),
    'εκκομιδην': (
      [
        ['transporte'],
      ],
      'ἐκκομιδή',
    ),
    'εμφανισμοσ': (
      [
        ['manifestação'],
      ],
      'ἐμφανισμός',
    ),
    'εμφανισμου': (
      [
        ['manifestação'],
      ],
      'ἐμφανισμός',
    ),
    'αρχιδεσμωτησ': (
      [
        ['carcereiro'],
      ],
      'ἀρχιδεσμώτης',
    ),
    'φρικασμοσ': (
      [
        ['horror'],
      ],
      'φρικασμός',
    ),
    'πανδημοσ': (
      [
        ['público'],
      ],
      'πάνδημος',
    ),
    'πανδημον': (
      [
        ['público'],
      ],
      'πάνδημος',
    ),
    'καταφρονησισ': (
      [
        ['desprezo'],
      ],
      'καταφρόνησις',
    ),
    'καταφρονησιν': (
      [
        ['desprezo'],
      ],
      'καταφρόνησις',
    ),
    'παμμιγησ': (
      [
        ['misturado'],
      ],
      'παμμιγής',
    ),
    'παμμιγη': (
      [
        ['misturado'],
      ],
      'παμμιγής',
    ),
    'παγκρατησ': (
      [
        ['onipotente'],
      ],
      'παγκρατής',
    ),
    'παγκρατη': (
      [
        ['onipotente'],
      ],
      'παγκρατής',
    ),
    'εκλυσισ': (
      [
        ['desmaio'],
      ],
      'ἔκλυσις',
    ),
    'εκλυσιν': (
      [
        ['desmaio'],
      ],
      'ἔκλυσις',
    ),
    'ανειμι': (
      [
        ['soltar'],
      ],
      'ἄνειμι',
    ),
    'ανεισ': (
      [
        ['soltar'],
      ],
      'ἄνειμι',
    ),
    'ευμεγεθησ': (
      [
        ['grande'],
      ],
      'εὐμεγέθης',
    ),
    'δορυφορια': (
      [
        ['guarda'],
      ],
      'δορυφορία',
    ),
    'δορυφοριασ': (
      [
        ['guarda'],
      ],
      'δορυφορία',
    ),
    'συνηθησ': (
      [
        ['habitual'],
      ],
      'συνήθης',
    ),
    'συνηθων': (
      [
        ['habitual'],
      ],
      'συνήθης',
    ),
    'ενδεικτησ': (
      [
        ['denunciante'],
      ],
      'ἐνδείκτης',
    ),
    'εφηβοσ': (
      [
        ['jovem'],
      ],
      'ἔφηβος',
    ),
    'εφηβων': (
      [
        ['jovem'],
      ],
      'ἔφηβος',
    ),
    'πετασοσ': (
      [
        ['chapéu'],
      ],
      'πέτασος',
    ),
    'πετασον': (
      [
        ['chapéu'],
      ],
      'πέτασος',
    ),
    'παλαιστρα': (
      [
        ['ginásio'],
      ],
      'παλαίστρα',
    ),
    'παλαιστρη': (
      [
        ['ginásio'],
      ],
      'παλαίστρα',
    ),
    'δισκοσ': (
      [
        ['disco'],
      ],
      'δίσκος',
    ),
    'δισκου': (
      [
        ['disco'],
      ],
      'δίσκος',
    ),
    'προσκλησισ': (
      [
        ['convite'],
      ],
      'πρόσκλησις',
    ),
    'προσκλησιν': (
      [
        ['convite'],
      ],
      'πρόσκλησις',
    ),
    'τιμωρητησ': (
      [
        ['vingador'],
      ],
      'τιμωρητής',
    ),
    'τιμωρητασ': (
      [
        ['vingador'],
      ],
      'τιμωρητής',
    ),
    'πενταετηρικοσ': (
      [
        ['quinquenal'],
      ],
      'πενταετηρικός',
    ),
    'πενταετηρικου': (
      [
        ['quinquenal'],
      ],
      'πενταετηρικός',
    ),
    'τριηρησ': (
      [
        ['trirreme'],
      ],
      'τριήρης',
    ),
    'τριηρεων': (
      [
        ['trirreme'],
      ],
      'τριήρης',
    ),
    'περιβλημα': (
      [
        ['cobertura'],
      ],
      'περίβλημα',
    ),
    'εντινασσω': (
      [
        ['sacudir'],
      ],
      'ἐντινάσσω',
    ),
    'ενετινασσον': (
      [
        ['sacudir'],
      ],
      'ἐντινάσσω',
    ),
    'θωρακισμοσ': (
      [
        ['fortificação'],
      ],
      'θωρακισμός',
    ),
    'θωρακισμουσ': (
      [
        ['fortificação'],
      ],
      'θωρακισμός',
    ),
    'τροπαια': (
      [
        ['troféu'],
      ],
      'τροπαία',
    ),
    'αποστατησ': (
      [
        ['apóstata'],
      ],
      'ἀποστάτης',
    ),
    'συχνοσ': (
      [
        ['frequente'],
      ],
      'συχνός',
    ),
    'συχνουσ': (
      [
        ['frequente'],
      ],
      'συχνός',
    ),
    'αταφοσ': (
      [
        ['insepulto'],
      ],
      'ἄταφος',
    ),
    'αταφων': (
      [
        ['insepulto'],
      ],
      'ἄταφος',
    ),
    'απενθητοσ': (
      [
        ['inconsolável'],
      ],
      'ἀπένθητος',
    ),
    'κηδεια': (
      [
        ['funeral'],
      ],
      'κηδεία',
    ),
    'κηδειασ': (
      [
        ['funeral'],
      ],
      'κηδεία',
    ),
    'παρορασισ': (
      [
        ['desprezo'],
      ],
      'παρόρασις',
    ),
    'χορτωδησ': (
      [
        ['herbáceo'],
      ],
      'χορτώδης',
    ),
    'χορτωδη': (
      [
        ['herbáceo'],
      ],
      'χορτώδης',
    ),
    'σιτοποιοσ': (
      [
        ['padeiro'],
      ],
      'σιτοποιός',
    ),
    'σιτοποιου': (
      [
        ['padeiro'],
      ],
      'σιτοποιός',
    ),
    'πλεονασμα': (
      [
        ['excesso'],
      ],
      'πλεόνασμα',
    ),
    'επικτητοσ': (
      [
        ['adquirido'],
      ],
      'ἐπίκτητος',
    ),
    'επικτητου': (
      [
        ['adquirido'],
      ],
      'ἐπίκτητος',
    ),
    'ακαριαιοσ': (
      [
        ['momentâneo'],
      ],
      'ἀκαριαῖος',
    ),
    'ακαριαιον': (
      [
        ['momentâneo'],
      ],
      'ἀκαριαῖος',
    ),
    'αλαστωρ': (
      [
        ['vingador'],
      ],
      'ἀλάστωρ',
    ),
    'αικιζω': (
      [
        ['maltratar'],
      ],
      'αἰκίζω',
    ),
    'αικιζομενοι': (
      [
        ['maltratar'],
      ],
      'αἰκίζω',
    ),
    'στοιχειωσισ': (
      [
        ['instrução'],
      ],
      'στοιχείωσις',
    ),
    'στοιχειωσιν': (
      [
        ['instrução'],
      ],
      'στοιχείωσις',
    ),
    'μειρακιον': (
      [
        ['jovem'],
      ],
      'μειράκιον',
    ),
    'μειρακιου': (
      [
        ['jovem'],
      ],
      'μειράκιον',
    ),
    'προσκυπτω': (
      [
        ['inclinar'],
      ],
      'προσκύπτω',
    ),
    'προσκυψασα': (
      [
        ['inclinar'],
      ],
      'προσκύπτω',
    ),
    'αικια': (
      [
        ['abuso'],
      ],
      'αἰκία',
    ),
    'αικιασ': (
      [
        ['abuso'],
      ],
      'αἰκία',
    ),
    'τετραμερησ': (
      [
        ['quádruplo'],
      ],
      'τετραμερής',
    ),
    'τετραμερεσ': (
      [
        ['quádruplo'],
      ],
      'τετραμερής',
    ),
    'επαρυστηρ': (
      [
        ['concha'],
      ],
      'ἐπαρυστήρ',
    ),
    'επαρυστηρα': (
      [
        ['concha'],
      ],
      'ἐπαρυστήρ',
    ),
    'οικιδιοσ': (
      [
        ['doméstico'],
      ],
      'οἰκίδιος',
    ),
    'οικιδιον': (
      [
        ['doméstico'],
      ],
      'οἰκίδιος',
    ),
    'μεσογεια': (
      [
        ['interior'],
      ],
      'μεσόγεια',
    ),
    'μεσογειου': (
      [
        ['interior'],
      ],
      'μεσόγεια',
    ),
    'περσεπολισ': (
      [
        ['Persépolis'],
      ],
      'περσέπολις',
    ),
    'περσεπολιν': (
      [
        ['Persépolis'],
      ],
      'περσέπολις',
    ),
    'παντεποπτησ': (
      [
        ['onividente'],
      ],
      'παντεπόπτης',
    ),
    'αφορητοσ': (
      [
        ['insuportável'],
      ],
      'ἀφόρητος',
    ),
    'αφορητον': (
      [
        ['insuportável'],
      ],
      'ἀφόρητος',
    ),
    'μαντισ': (
      [
        ['adivinho'],
      ],
      'μάντις',
    ),
    'μαντιν': (
      [
        ['adivinho'],
      ],
      'μάντις',
    ),
    'γελοιαω': (
      [
        ['rir'],
      ],
      'γελοιάω',
    ),
    'γελοιαζειν': (
      [
        ['rir'],
      ],
      'γελοιάω',
    ),
    'χυδαιοσ': (
      [
        ['vulgar'],
      ],
      'χυδαῖος',
    ),
    'χυδαιοι': (
      [
        ['vulgar'],
      ],
      'χυδαῖος',
    ),
    'συσκηνοσ': (
      [
        ['companheiro'],
      ],
      'σύσκηνος',
    ),
    'συσκηνου': (
      [
        ['companheiro'],
      ],
      'σύσκηνος',
    ),
    'δυσκωφοσ': (
      [
        ['surdo'],
      ],
      'δύσκωφος',
    ),
    'δυσκωφον': (
      [
        ['surdo'],
      ],
      'δύσκωφος',
    ),
    'κατατεμνω': (
      [
        ['cortar'],
      ],
      'κατατέμνω',
    ),
    'κατατεμουσιν': (
      [
        ['cortar'],
      ],
      'κατατέμνω',
    ),
    'λοιδορησισ': (
      [
        ['insulto'],
      ],
      'λοιδόρησις',
    ),
    'κρυφαιοσ': (
      [
        ['secreto'],
      ],
      'κρυφαῖος',
    ),
    'κρυφαια': (
      [
        ['secreto'],
      ],
      'κρυφαῖος',
    ),
    'ανυπομονητοσ': (
      [
        ['impaciente'],
      ],
      'ἀνυπομόνητος',
    ),
    'ανυπομονητω': (
      [
        ['impaciente'],
      ],
      'ἀνυπομόνητος',
    ),
    'επιζημιοσ': (
      [
        ['prejudicial'],
      ],
      'ἐπιζήμιος',
    ),
    'επιζημιον': (
      [
        ['prejudicial'],
      ],
      'ἐπιζήμιος',
    ),
    'αμνηστευτοσ': (
      [
        ['imperdoável'],
      ],
      'ἀμνήστευτος',
    ),
    'αμνηστευτον': (
      [
        ['imperdoável'],
      ],
      'ἀμνήστευτος',
    ),
    'κατασκεδαννυμι': (
      [
        ['espalhar'],
      ],
      'κατασκεδάννυμι',
    ),
    'κατεσκεδασεν': (
      [
        ['espalhar'],
      ],
      'κατασκεδάννυμι',
    ),
    'πολυπλασιοσ': (
      [
        ['multiforme'],
      ],
      'πολυπλάσιος',
    ),
    'πολυπλασια': (
      [
        ['multiforme'],
      ],
      'πολυπλάσιος',
    ),
    'προσαγγελλω': (
      [
        ['anunciar'],
      ],
      'προσαγγέλλω',
    ),
    'προσαγγελθη': (
      [
        ['anunciar'],
      ],
      'προσαγγέλλω',
    ),
    'οπλιτησ': (
      [
        ['hoplita'],
      ],
      'ὁπλίτης',
    ),
    'δισμυριοι': (
      [
        ['vinte mil'],
      ],
      'δισμύριοι',
    ),
    'ερυμνοσ': (
      [
        ['fortificado'],
      ],
      'ἐρυμνός',
    ),
    'ερυμνω': (
      [
        ['fortificado'],
      ],
      'ἐρυμνός',
    ),
    'κραδαω': (
      [
        ['brandir'],
      ],
      'κραδάω',
    ),
    'κραδαινων': (
      [
        ['brandir'],
      ],
      'κραδάω',
    ),
    'ελαττωμα': (
      [
        ['defeito'],
      ],
      'ἐλάττωμα',
    ),
    'παραιτιοσ': (
      [
        ['culpado'],
      ],
      'παραίτιος',
    ),
    'δημοφων': (
      [
        ['Demofonte'],
      ],
      'Δημοφῶν',
    ),
    'δυσσεβημα': (
      [
        ['impiedade'],
      ],
      'δυσσέβημα',
    ),
    'δυσμενεια': (
      [
        ['inimizade'],
      ],
      'δυσμένεια',
    ),
    'δυσμενειασ': (
      [
        ['inimizade'],
      ],
      'δυσμένεια',
    ),
    'οργανικοσ': (
      [
        ['orgânico'],
      ],
      'ὀργανικός',
    ),
    'οργανικων': (
      [
        ['orgânico'],
      ],
      'ὀργανικός',
    ),
    'καταρρυτοσ': (
      [
        ['irrigado'],
      ],
      'κατάρρυτος',
    ),
    'καταρρυτον': (
      [
        ['irrigado'],
      ],
      'κατάρρυτος',
    ),
    'δυσπροσιτοσ': (
      [
        ['inacessível'],
      ],
      'δυσπρόσιτος',
    ),
    'δυσπροσιτον': (
      [
        ['inacessível'],
      ],
      'δυσπρόσιτος',
    ),
    'ακμαοσ': (
      [
        ['vigoroso'],
      ],
      'ἄκμαος',
    ),
    'ακμαισ': (
      [
        ['vigoroso'],
      ],
      'ἄκμαος',
    ),
    'γοητεια': (
      [
        ['feitiçaria'],
      ],
      'γοητεία',
    ),
    'γοητειασ': (
      [
        ['feitiçaria'],
      ],
      'γοητεία',
    ),
    'ρωμαλεοσ': (
      [
        ['robusto'],
      ],
      'ῥωμαλέος',
    ),
    'ρωμαλεοι': (
      [
        ['robusto'],
      ],
      'ῥωμαλέος',
    ),
    'απειργω': (
      [
        ['impedir'],
      ],
      'ἀπείργω',
    ),
    'απειργει': (
      [
        ['impedir'],
      ],
      'ἀπείργω',
    ),
    'ειρωνεια': (
      [
        ['ironia'],
      ],
      'εἰρωνεία',
    ),
    'ειρωνειασ': (
      [
        ['ironia'],
      ],
      'εἰρωνεία',
    ),
    'αποκρημνοσ': (
      [
        ['íngreme'],
      ],
      'ἀπόκρημνος',
    ),
    'αποκρημνον': (
      [
        ['íngreme'],
      ],
      'ἀπόκρημνος',
    ),
    'επαρηγω': (
      [
        ['ajudar'],
      ],
      'ἐπαρήγω',
    ),
    'επαρηγουσαν': (
      [
        ['ajudar'],
      ],
      'ἐπαρήγω',
    ),
    'ευτολμια': (
      [
        ['audácia'],
      ],
      'εὐτολμία',
    ),
    'ευτολμιασ': (
      [
        ['audácia'],
      ],
      'εὐτολμία',
    ),
    'ευαπαντητοσ': (
      [
        ['acessível'],
      ],
      'εὐαπάντητος',
    ),
    'ευαπαντητον': (
      [
        ['acessível'],
      ],
      'εὐαπάντητος',
    ),
    'απροσδεησ': (
      [
        ['independente'],
      ],
      'ἀπροσδεής',
    ),
    'εισβαλλω': (
      [
        ['invadir'],
      ],
      'εἰσβάλλω',
    ),
    'εισβαλλοντων': (
      [
        ['invadir'],
      ],
      'εἰσβάλλω',
    ),
    'σχετλιοσ': (
      [
        ['miserável'],
      ],
      'σχέτλιος',
    ),
    'σχετλιον': (
      [
        ['miserável'],
      ],
      'σχέτλιος',
    ),
    'παρεργοσ': (
      [
        ['acessório'],
      ],
      'πάρεργος',
    ),
    'παιανισ': (
      [
        ['peã'],
      ],
      'παίανις',
    ),
    'παιανων': (
      [
        ['peã'],
      ],
      'παίανις',
    ),
    'πρωταγωνιστησ': (
      [
        ['protagonista'],
      ],
      'πρωταγωνιστής',
    ),
    'προτομη': (
      [
        ['busto'],
      ],
      'προτομή',
    ),
    'προτομην': (
      [
        ['busto'],
      ],
      'προτομή',
    ),
    'επιδηλοσ': (
      [
        ['notório'],
      ],
      'ἐπίδηλος',
    ),
    'επιδηλον': (
      [
        ['notório'],
      ],
      'ἐπίδηλος',
    ),
    'εφικτοσ': (
      [
        ['atingível'],
      ],
      'ἐφικτός',
    ),
    'εφικτον': (
      [
        ['atingível'],
      ],
      'ἐφικτός',
    ),
    'επιτερπησ': (
      [
        ['agradável'],
      ],
      'ἐπιτερπής',
    ),
    'επιτερπη': (
      [
        ['agradável'],
      ],
      'ἐπιτερπής',
    ),
    'αφαιρεσισ': (
      [
        ['remoção'],
      ],
      'ἀφαίρεσις',
    ),
    'αφαιρεσιν': (
      [
        ['remoção'],
      ],
      'ἀφαίρεσις',
    ),
    'πανυπερτατοσ': (
      [
        ['supremo'],
      ],
      'πανυπέρτατος',
    ),
    'πανυπερτατον': (
      [
        ['supremo'],
      ],
      'πανυπέρτατος',
    ),
    'αγερωχοσ': (
      [
        ['arrogante'],
      ],
      'ἀγέρωχος',
    ),
    'αγερωχον': (
      [
        ['arrogante'],
      ],
      'ἀγέρωχος',
    ),
    'ανεικαστοσ': (
      [
        ['incomparável'],
      ],
      'ἀνείκαστος',
    ),
    'θρασυνοσ': (
      [
        ['audaz'],
      ],
      'θράσυνος',
    ),
    'θρασυν': (
      [
        ['audaz'],
      ],
      'θράσυνος',
    ),
    'ανεφικτοσ': (
      [
        ['inalcançável'],
      ],
      'ἀνέφικτος',
    ),
    'προπατωρ': (
      [
        ['antepassado'],
      ],
      'προπάτωρ',
    ),
    'ενθεσμοσ': (
      [
        ['legal'],
      ],
      'ἔνθεσμος',
    ),
    'ενθεσμου': (
      [
        ['legal'],
      ],
      'ἔνθεσμος',
    ),
    'απαγγελια': (
      [
        ['anúncio'],
      ],
      'ἀπαγγελία',
    ),
    'κολαπτω': (
      [
        ['golpear'],
      ],
      'κολάπτω',
    ),
    'εκολαψεν': (
      [
        ['golpear'],
      ],
      'κολάπτω',
    ),
    'οικετικοσ': (
      [
        ['doméstico'],
      ],
      'οἰκετικός',
    ),
    'οικετικην': (
      [
        ['doméstico'],
      ],
      'οἰκετικός',
    ),
    'χαρασσω': (
      [
        ['gravar'],
      ],
      'χαράσσω',
    ),
    'χαρασσεσθαι': (
      [
        ['gravar'],
      ],
      'χαράσσω',
    ),
    'επιβαθρα': (
      [
        ['degrau'],
      ],
      'ἐπιβάθρα',
    ),
    'επιβαθρασ': (
      [
        ['degrau'],
      ],
      'ἐπιβάθρα',
    ),
    'δυσμενησ': (
      [
        ['hostil'],
      ],
      'δυσμενής',
    ),
    'αδιαστροφοσ': (
      [
        ['íntegro'],
      ],
      'ἀδιάστροφος',
    ),
    'αδιαστροφον': (
      [
        ['íntegro'],
      ],
      'ἀδιάστροφος',
    ),
    'διαστασισ': (
      [
        ['separação'],
      ],
      'διάστασις',
    ),
    'διαστασιν': (
      [
        ['separação'],
      ],
      'διάστασις',
    ),
    'ομοσπονδοσ': (
      [
        ['aliado'],
      ],
      'ὁμόσπονδος',
    ),
    'ομοσπονδουσ': (
      [
        ['aliado'],
      ],
      'ὁμόσπονδος',
    ),
    'επιστρατεια': (
      [
        ['expedição'],
      ],
      'ἐπιστρατεία',
    ),
    'επιστρατειασ': (
      [
        ['expedição'],
      ],
      'ἐπιστρατεία',
    ),
    'δυσκλεησ': (
      [
        ['infame'],
      ],
      'δυσκλεής',
    ),
    'δυσκλεη': (
      [
        ['infame'],
      ],
      'δυσκλεής',
    ),
    'δημοτελησ': (
      [
        ['público'],
      ],
      'δημοτελής',
    ),
    'απεχθεια': (
      [
        ['aversão'],
      ],
      'ἀπέχθεια',
    ),
    'απεχθειασ': (
      [
        ['aversão'],
      ],
      'ἀπέχθεια',
    ),
    'αληκτοσ': (
      [
        ['incessante'],
      ],
      'ἄληκτος',
    ),
    'αληκτον': (
      [
        ['incessante'],
      ],
      'ἄληκτος',
    ),
    'επικυφοσ': (
      [
        ['curvado'],
      ],
      'ἐπίκυφος',
    ),
    'επικυφον': (
      [
        ['curvado'],
      ],
      'ἐπίκυφος',
    ),
    'γαμικοσ': (
      [
        ['nupcial'],
      ],
      'γαμικός',
    ),
    'γαμικον': (
      [
        ['nupcial'],
      ],
      'γαμικός',
    ),
    'μυροβρεχησ': (
      [
        ['perfumado'],
      ],
      'μυροβρεχής',
    ),
    'μυροβρεχη': (
      [
        ['perfumado'],
      ],
      'μυροβρεχής',
    ),
    'στεφοσ': (
      [
        ['coroa'],
      ],
      'στέφος',
    ),
    'στεφεων': (
      [
        ['coroa'],
      ],
      'στέφος',
    ),
    'ακμαιοσ': (
      [
        ['vigoroso'],
      ],
      'ἀκμαῖος',
    ),
    'ακμαιασ': (
      [
        ['vigoroso'],
      ],
      'ἀκμαῖος',
    ),
    'ραθυμια': (
      [
        ['preguiça'],
      ],
      'ῥαθυμία',
    ),
    'ραθυμιασ': (
      [
        ['preguiça'],
      ],
      'ῥαθυμία',
    ),
    'δορα': (
      [
        ['pele'],
      ],
      'δορά',
    ),
    'ακλεησ': (
      [
        ['ignóbil'],
      ],
      'ἀκλεής',
    ),
    'ακλεη': (
      [
        ['ignóbil'],
      ],
      'ἀκλεής',
    ),
    'καταπονοσ': (
      [
        ['fatigado'],
      ],
      'κατάπονος',
    ),
    'καταπονον': (
      [
        ['fatigado'],
      ],
      'κατάπονος',
    ),
    'ανηνυτοσ': (
      [
        ['incompleto'],
      ],
      'ἀνήνυτος',
    ),
    'ανηνυτον': (
      [
        ['incompleto'],
      ],
      'ἀνήνυτος',
    ),
    'αρηγω': (
      [
        ['ajudar'],
      ],
      'ἀρήγω',
    ),
    'αρηγειν': (
      [
        ['ajudar'],
      ],
      'ἀρήγω',
    ),
    'γραφικοσ': (
      [
        ['escrito'],
      ],
      'γραφικός',
    ),
    'γραφικουσ': (
      [
        ['escrito'],
      ],
      'γραφικός',
    ),
    'αγχιστευτησ': (
      [
        ['redentor'],
      ],
      'ἀγχιστευτής',
    ),
    'ευκαταλλακτοσ': (
      [
        ['reconciliável'],
      ],
      'εὐκατάλλακτος',
    ),
    'ευκαταλλακτον': (
      [
        ['reconciliável'],
      ],
      'εὐκατάλλακτος',
    ),
    'επικινδυνοσ': (
      [
        ['perigoso'],
      ],
      'ἐπικίνδυνος',
    ),
    'επικινδυνον': (
      [
        ['perigoso'],
      ],
      'ἐπικίνδυνος',
    ),
    'ασταθησ': (
      [
        ['instável'],
      ],
      'ἀσταθής',
    ),
    'ασταθη': (
      [
        ['instável'],
      ],
      'ἀσταθής',
    ),
    'φαλαρισ': (
      [
        ['Fálaris'],
      ],
      'φαλαρίς',
    ),
    'καταστεμα': (
      [
        ['ornamento'],
      ],
      'κατάστεμα',
    ),
    'μανιωδησ': (
      [
        ['louco'],
      ],
      'μανιώδης',
    ),
    'μανιωδεσ': (
      [
        ['louco'],
      ],
      'μανιώδης',
    ),
    'κυησισ': (
      [
        ['gravidez'],
      ],
      'κύησις',
    ),
    'κυησιν': (
      [
        ['gravidez'],
      ],
      'κύησις',
    ),
    'οτρυνω': (
      [
        ['exortar'],
      ],
      'ὀτρύνω',
    ),
    'ωτρυνε': (
      [
        ['exortar'],
      ],
      'ὀτρύνω',
    ),
    'κομποσ': (
      [
        ['ostentação'],
      ],
      'κόμπος',
    ),
    'κομπω': (
      [
        ['ostentação'],
      ],
      'κόμπος',
    ),
    'ασινησ': (
      [
        ['ileso'],
      ],
      'ἀσινής',
    ),
    'ασινη': (
      [
        ['ileso'],
      ],
      'ἀσινής',
    ),
    'πτησσω': (
      [
        ['agachar'],
      ],
      'πτήσσω',
    ),
    'πτηξατω': (
      [
        ['agachar'],
      ],
      'πτήσσω',
    ),
    'βαρυθυμοσ': (
      [
        ['irado'],
      ],
      'βαρύθυμος',
    ),
    'βαρυθυμον': (
      [
        ['irado'],
      ],
      'βαρύθυμος',
    ),
    'δυσαιακτοσ': (
      [
        ['lamentável'],
      ],
      'δυσαίακτος',
    ),
    'δυσαιακτου': (
      [
        ['lamentável'],
      ],
      'δυσαίακτος',
    ),
    'οιμωγη': (
      [
        ['lamento'],
      ],
      'οἰμωγή',
    ),
    'οιμωγην': (
      [
        ['lamento'],
      ],
      'οἰμωγή',
    ),
    'λιχνεια': (
      [
        ['lamparina'],
      ],
      'λιχνεία',
    ),
    'λιχνειασ': (
      [
        ['lamparina'],
      ],
      'λιχνεία',
    ),
    'απολυσισ': (
      [
        ['libertação'],
      ],
      'ἀπόλυσις',
    ),
    'απολυσιν': (
      [
        ['libertação'],
      ],
      'ἀπόλυσις',
    ),
    'αφοδοσ': (
      [
        ['saída'],
      ],
      'ἄφοδος',
    ),
    'αφοδον': (
      [
        ['saída'],
      ],
      'ἄφοδος',
    ),
    'καθιδρυω': (
      [
        ['instalar'],
      ],
      'καθιδρύω',
    ),
    'καθιδρυσαντεσ': (
      [
        ['instalar'],
      ],
      'καθιδρύω',
    ),
    'γαστριμαργια': (
      [
        ['gulodice'],
      ],
      'γαστριμαργία',
    ),
    'γαστριμαργιασ': (
      [
        ['gulodice'],
      ],
      'γαστριμαργία',
    ),
    'λαιμαργια': (
      [
        ['gulodice'],
      ],
      'λαιμαργία',
    ),
    'απλαστοσ': (
      [
        ['informe'],
      ],
      'ἄπλαστος',
    ),
    'γαστριμαργοσ': (
      [
        ['guloso'],
      ],
      'γαστρίμαργος',
    ),
    'φιλαρχια': (
      [
        ['ambição'],
      ],
      'φιλαρχία',
    ),
    'φιλαρχιασ': (
      [
        ['ambição'],
      ],
      'φιλαρχία',
    ),
    'μεγαλαυχια': (
      [
        ['vanglória'],
      ],
      'μεγαλαυχία',
    ),
    'μεγαλαυχιασ': (
      [
        ['vanglória'],
      ],
      'μεγαλαυχία',
    ),
    'κομιδη': (
      [
        ['transporte'],
      ],
      'κομιδή',
    ),
    'εκριζωτησ': (
      [
        ['arrancador'],
      ],
      'ἐκριζωτής',
    ),
    'ανταγωνιστησ': (
      [
        ['adversário'],
      ],
      'ἀνταγωνιστής',
    ),
    'υπασπιστησ': (
      [
        ['guarda'],
      ],
      'ὑπασπιστής',
    ),
    'υπασπιστων': (
      [
        ['guarda'],
      ],
      'ὑπασπιστής',
    ),
    'παντευχια': (
      [
        ['armadura'],
      ],
      'παντευχία',
    ),
    'παντευχιασ': (
      [
        ['armadura'],
      ],
      'παντευχία',
    ),
    'κηδεμονια': (
      [
        ['cuidado'],
      ],
      'κηδεμονία',
    ),
    'κηδεμονιασ': (
      [
        ['cuidado'],
      ],
      'κηδεμονία',
    ),
    'φιλοσοφεω': (
      [
        ['filosofar'],
      ],
      'φιλοσοφέω',
    ),
    'φιλοσοφειν': (
      [
        ['filosofar'],
      ],
      'φιλοσοφέω',
    ),
    'εκθεσμοσ': (
      [
        ['ilícito'],
      ],
      'ἔκθεσμος',
    ),
    'εκθεσμον': (
      [
        ['ilícito'],
      ],
      'ἔκθεσμος',
    ),
    'νεαζω': (
      [
        ['florescer'],
      ],
      'νεάζω',
    ),
    'νεαζειν': (
      [
        ['florescer'],
      ],
      'νεάζω',
    ),
    'ευτρεπιζω': (
      [
        ['preparar'],
      ],
      'εὐτρεπίζω',
    ),
    'ευτρεπιζε': (
      [
        ['preparar'],
      ],
      'εὐτρεπίζω',
    ),
    'αρβηλοσ': (
      [
        ['Arbela'],
      ],
      'ἄρβηλος',
    ),
    'αρβηλα': (
      [
        ['Arbela'],
      ],
      'ἄρβηλος',
    ),
    'αθλητησ': (
      [
        ['atleta'],
      ],
      'ἀθλητής',
    ),
    'προσημαινομενου': (
      [
        ['significar'],
      ],
      'προσημαίνω',
    ),
    'μαλλωτασ': (
      [
        ['lanudo'],
      ],
      'μαλλωτός',
    ),
    'λυσιμαχοσ': (
      [
        ['Lisímaco'],
      ],
      'Λυσίμαχος',
    ),
    'λακεδαιμονιουσ': (
      [
        ['espartano'],
      ],
      'Λακεδαιμόνιος',
    ),
    'εποξυνειν': (
      [
        ['amolar'],
      ],
      'ἐποξύνω',
    ),
    'βαβυλωνια': (
      [
        ['Babilônia'],
      ],
      'Βαβυλωνία',
    ),
    'ανετειλαν': (
      [
        ['erguer'],
      ],
      'ἀναιρέω',
    ),
    'διηγησαμεθα': (
      [
        ['narrar'],
      ],
      'διηγέομαι',
    ),
    'υπογυου': (
      [
        ['próximo'],
      ],
      'ὑπόγυος',
    ),
    'θρακων': (
      [
        ['Trácia'],
      ],
      'Θρᾴκη',
    ),
    'στοχαζομενοσ': (
      [
        ['conjecturar'],
      ],
      'συστοχάζομαι',
    ),
    'καταπεπτωκοτων': (
      [
        ['cair'],
      ],
      'καταπίπτω',
    ),
    'ολοφυρομενων': (
      [
        ['lamentar'],
      ],
      'ὀλοφύρομαι',
    ),
    'διειληφαμεν': (
      [
        ['receber'],
      ],
      'διαλαμβάνω',
    ),
    'φωραθη': (
      [
        ['descobrir'],
      ],
      'φωράω',
    ),
    'ανηρουν': (
      [
        ['lavrar'],
      ],
      'ἀρόω',
    ),
    'καταιδεσθεντεσ': (
      [
        ['envergonhar'],
      ],
      'καταιδέομαι',
    ),
    'φλεγμονασ': (
      [
        ['inflamação'],
      ],
      'φλεγμονή',
    ),
    'αφηγεισθαι': (
      [
        ['narrar'],
      ],
      'ἀφηγέομαι',
    ),
    'χυλουσ': (
      [
        ['suco'],
      ],
      'χυλός',
    ),
    // Lote LXX sem significado (30)
    'απρεπησ': (
      [
        ['impróprio'],
      ],
      'ἀπρεπής',
    ),
    'απρεπεσ': (
      [
        ['impróprio'],
      ],
      'ἀπρεπής',
    ),
    'καθαρσιοσ': (
      [
        ['expiação'],
      ],
      'καθάρσιος',
    ),
    'καθαρσιον': (
      [
        ['expiação'],
      ],
      'καθάρσιος',
    ),
    'προκρημνοσ': (
      [
        ['íngreme'],
      ],
      'πρόκρημνος',
    ),
    'προκρημνον': (
      [
        ['íngreme'],
      ],
      'πρόκρημνος',
    ),
    'εμπυριστησ': (
      [
        ['incendiário'],
      ],
      'ἐμπυριστής',
    ),
    'εμπυριστην': (
      [
        ['incendiário'],
      ],
      'ἐμπυριστής',
    ),
    'πολυκεφαλοσ': (
      [
        ['multicéfalo'],
      ],
      'πολυκέφαλος',
    ),
    'πολυκεφαλον': (
      [
        ['multicéfalo'],
      ],
      'πολυκέφαλος',
    ),
    'ευμορφια': (
      [
        ['beleza'],
      ],
      'εὐμορφία',
    ),
    'ευμορφιασ': (
      [
        ['beleza'],
      ],
      'εὐμορφία',
    ),
    'τροχαντηρ': (
      [
        ['trocanter'],
      ],
      'τροχαντήρ',
    ),
    'τροχαντηρασ': (
      [
        ['trocanter'],
      ],
      'τροχαντήρ',
    ),
    'καταπατημα': (
      [
        ['pisoteamento'],
      ],
      'καταπάτημα',
    ),
    'αναφορευσ': (
      [
        ['carregador'],
      ],
      'ἀναφορεύς',
    ),
    'αναφορεισ': (
      [
        ['carregador'],
      ],
      'ἀναφορεύς',
    ),
    'αποστροφη': (
      [
        ['desejo'],
      ],
      'ἀποστροφή',
    ),
    'παραζωνη': (
      [
        ['cinto'],
      ],
      'παραζώνη',
    ),
    'παραζωνην': (
      [
        ['cinto'],
      ],
      'παραζώνη',
    ),
    'προπτωσισ': (
      [
        ['queda'],
      ],
      'πρόπτωσις',
    ),
    'προπτωσιν': (
      [
        ['queda'],
      ],
      'πρόπτωσις',
    ),
    'ερμηνευτησ': (
      [
        ['intérprete'],
      ],
      'ἑρμηνευτής',
    ),
    'ιερωνυμοσ': (
      [
        ['Jerônimo'],
      ],
      'ἱερώνυμος',
    ),
    'πταισμα': (
      [
        ['erro'],
      ],
      'πταῖσμα',
    ),
    'συμποτησ': (
      [
        ['companheiro'],
      ],
      'συμπότης',
    ),
    'συμποτων': (
      [
        ['companheiro'],
      ],
      'συμπότης',
    ),
    'εμβολη': (
      [
        ['investida'],
      ],
      'ἐμβολή',
    ),
    'εμβολησ': (
      [
        ['investida'],
      ],
      'ἐμβολή',
    ),
    'δυσκαταπαυστοσ': (
      [
        ['inquieto'],
      ],
      'δυσκατάπαυστος',
    ),
    'δυσκαταπαυστω': (
      [
        ['inquieto'],
      ],
      'δυσκατάπαυστος',
    ),
    'απροπτωτοσ': (
      [
        ['cauteloso'],
      ],
      'ἀπρόπτωτος',
    ),
    'απροπτωτω': (
      [
        ['cauteloso'],
      ],
      'ἀπρόπτωτος',
    ),
    'ολκη': (
      [
        ['peso'],
      ],
      'ὁλκή',
    ),
    'κερατιναισ': (
      [
        ['chifre'],
      ],
      'κερατίνη',
    ),
    'εμπνεον': (
      [
        ['respirar'],
      ],
      'ἐμπνέω',
    ),
    'ενετειλω': (
      [
        ['enrolar'],
      ],
      'ἐνειλέω',
    ),
    'απειλων': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'απειληθηναι': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'απειλησαντοσ': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'απειλει': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'απειλησαι': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'απειλη': (
      [
        ['ameaçar'],
      ],
      'ἀπειλέω',
    ),
    'σαρρα': (
      [
        ['Sara'],
      ],
      'Σάρρα',
    ),
    'σαβεε': (
      [
        ['Sabá'],
      ],
      'Σαβεέ',
    ),
    'χιμαρουσ': (
      [
        ['cabrito'],
      ],
      'χίμαρος',
    ),
    'σεπφωρ': (
      [
        ['Zipor'],
      ],
      'Σεπφώρ',
    ),
    'θοβελ': (
      [
        ['Tubal'],
      ],
      'Θοβέλ',
    ),
    'συνετισον': (
      [
        ['compreender'],
      ],
      'συνίημι',
    ),
    'δερρεισ': (
      [
        ['couro'],
      ],
      'δέρρις',
    ),
    'εξεδρων': (
      [
        ['pórtico'],
      ],
      'ἔξεδρα',
    ),
    'εξεδραι': (
      [
        ['pórtico'],
      ],
      'ἔξεδρα',
    ),
    'εντραπειησαν': (
      [
        ['envergonhar'],
      ],
      'ἐντρέπω',
    ),
    'τραπεισ': (
      [
        ['virar'],
      ],
      'τρέπω',
    ),
    'χερμελ': (
      [
        ['Carmelo'],
      ],
      'Χερμελ',
    ),
    'ασηδωθ': (
      [
        ['Asdode'],
      ],
      'Ἀσηδώθ',
    ),
    'σελλημ': (
      [
        ['Silém'],
      ],
      'Σελλήμ',
    ),
    'συναψεισ': (
      [
        ['unir'],
      ],
      'συνάπτω',
    ),
    'γαζαρα': (
      [
        ['Gezer'],
      ],
      'Γάζαρα',
    ),
    'αγκυλασ': (
      [
        ['argola'],
      ],
      'ἀγκύλη',
    ),
    'σαφφαν': (
      [
        ['Safã'],
      ],
      'Σαφφάν',
    ),
    'ελιουσ': (
      [
        ['Eliú'],
      ],
      'Ἐλιοῦς',
    ),
    'αιλιμ': (
      [
        ['Elim'],
      ],
      'Αἰλείμ',
    ),
    'αζηκα': (
      [
        ['Azeca'],
      ],
      'Ἀζηκά',
    ),
    'φυρασον': (
      [
        ['amassar'],
      ],
      'φυράω',
    ),
    'αποδυρεσθαι': (
      [
        ['lamentar'],
      ],
      'ἀποδύρομαι',
    ),
    'ελληνισμου': (
      [
        ['helenismo'],
      ],
      'Ἑλληνισμός',
    ),
    // Lote LXX sem significado (31)
    'αιδοιοσ': (
      [
        ['órgão genital'],
      ],
      'αἰδοῖος',
    ),
    'αιδοια': (
      [
        ['órgão genital'],
      ],
      'αἰδοῖος',
    ),
    'ευτελησ': (
      [
        ['simples'],
      ],
      'εὐτελής',
    ),
    'ευτελουσ': (
      [
        ['simples'],
      ],
      'εὐτελής',
    ),
    'ευτελη': (
      [
        ['simples'],
      ],
      'εὐτελής',
    ),
    'πολυελεοσ': (
      [
        ['muito misericordioso'],
      ],
      'πολυέλεος',
    ),
    'θηριαλωτοσ': (
      [
        ['apanhado por fera'],
      ],
      'θηριάλωτος',
    ),
    'θηριαλωτον': (
      [
        ['apanhado por fera'],
      ],
      'θηριάλωτος',
    ),
    'θηριαλωτου': (
      [
        ['apanhado por fera'],
      ],
      'θηριάλωτος',
    ),
    'πεντηκονταρχοσ': (
      [
        ['capitão de cinquenta'],
      ],
      'πεντηκόνταρχος',
    ),
    'πεντηκονταρχουσ': (
      [
        ['capitão de cinquenta'],
      ],
      'πεντηκόνταρχος',
    ),
    'πεντηκονταρχον': (
      [
        ['capitão de cinquenta'],
      ],
      'πεντηκόνταρχος',
    ),
    'αρχιδεσμοφυλαξ': (
      [
        ['carcereiro-mor'],
      ],
      'ἀρχιδεσμοφύλαξ',
    ),
    'αρχισιτοποιοσ': (
      [
        ['padeiro-mor'],
      ],
      'ἀρχισιτοποιός',
    ),
    'αρχισιτοποιον': (
      [
        ['padeiro-mor'],
      ],
      'ἀρχισιτοποιός',
    ),
    'αρχισιτοποιω': (
      [
        ['padeiro-mor'],
      ],
      'ἀρχισιτοποιός',
    ),
    'αρχισιτοποιου': (
      [
        ['padeiro-mor'],
      ],
      'ἀρχισιτοποιός',
    ),
    'αρχιοινοχοοσ': (
      [
        ['copeiro-mor'],
      ],
      'ἀρχιοινοχόος',
    ),
    'αρχιοινοχοω': (
      [
        ['copeiro-mor'],
      ],
      'ἀρχιοινοχόος',
    ),
    'αρχιοινοχοου': (
      [
        ['copeiro-mor'],
      ],
      'ἀρχιοινοχόος',
    ),
    'αρχιοινοχοον': (
      [
        ['copeiro-mor'],
      ],
      'ἀρχιοινοχόος',
    ),
    'μονοζωνοσ': (
      [
        ['soldado leve'],
      ],
      'μονόζωνος',
    ),
    'μονοζωνουσ': (
      [
        ['soldado leve'],
      ],
      'μονόζωνος',
    ),
    'μονοζωνοι': (
      [
        ['soldado leve'],
      ],
      'μονόζωνος',
    ),
    'μονοζωνον': (
      [
        ['soldado leve'],
      ],
      'μονόζωνος',
    ),
    'οπισθοτονοσ': (
      [
        ['opistótono'],
      ],
      'ὀπισθότονος',
    ),
    'ολοπορφυροσ': (
      [
        ['todo de púrpura'],
      ],
      'ὁλοπόρφυρος',
    ),
    'ολοπορφυρον': (
      [
        ['todo de púrpura'],
      ],
      'ὁλοπόρφυρος',
    ),
    'αβεσσα': (
      [
        ['Abisai'],
      ],
      'Αβεσσα',
    ),
    'αγχουσ': (
      [
        ['Aquis'],
      ],
      'Αγχους',
    ),
    'κλιτοσ': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'κλιτουσ': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'κλιτων': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'κλιτη': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'κλιτει': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'κλιτεσι': (
      [
        ['lado'],
      ],
      'κλίτος',
    ),
    'ιαζηρ': (
      [
        ['Jazer'],
      ],
      'Ἰαζήρ',
    ),
    'σαφαν': (
      [
        ['Safã'],
      ],
      'Σαφάν',
    ),
    'μυνδον': (
      [
        ['Mindos'],
      ],
      'Μύνδος',
    ),
    'αγγοσ': (
      [
        ['vaso'],
      ],
      'ἄγγος',
    ),
    'αγγι': (
      [
        ['Hagui'],
      ],
      'Ἀγγί',
    ),
    'αγγισ': (
      [
        ['Hagui'],
      ],
      'Ἀγγί',
    ),
    'αβινεεμ': (
      [
        ['Abinoão'],
      ],
      'Αβινεέμ',
    ),
    'βαρνη': (
      [
        ['Barneia'],
      ],
      'Βαρνή',
    ),
    'οιφι': (
      [
        ['efa'],
      ],
      'οἶφι',
    ),
    'ναβαυ': (
      [
        ['Nebo'],
      ],
      'Ναβαυ',
    ),
    // Lote LXX sem significado (32)
    'ενωπιον': (
      [
        ['diante'],
      ],
      'ἐνώπιον',
    ),
    'καθισατε': (
      [
        ['sentar'],
      ],
      'καθίζω',
    ),
    'καταχρυσωσεισ': (
      [
        ['dourar'],
      ],
      'καταχρυσόω',
    ),
    'ηψησεν': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'ικετειαν': (
      [
        ['súplica'],
      ],
      'ἱκετεία',
    ),
    'απελευση': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'αμητον': (
      [
        ['seara'],
      ],
      'ἀμητός',
    ),
    'αλω': (
      [
        ['capturar'],
      ],
      'ἁλίσκομαι',
    ),
    'υπερυμνητοσ': (
      [
        ['muito louvado'],
      ],
      'ὑπερύμνητος',
    ),
    'εγκατελιπεσ': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'κρικουσ': (
      [
        ['argola'],
      ],
      'κρίκος',
    ),
    'ελεφαντασ': (
      [
        ['elefante'],
      ],
      'ἐλέφας',
    ),
    'αρπαγματα': (
      [
        ['despojo'],
      ],
      'ἅρπαγμα',
    ),
    'ψαλτηριον': (
      [
        ['saltério'],
      ],
      'ψαλτήριον',
    ),
    'ωλετο': (
      [
        ['perecer'],
      ],
      'ὄλλυμι',
    ),
    'τεφραν': (
      [
        ['cinza'],
      ],
      'τέφρα',
    ),
    'χειροπεδαισ': (
      [
        ['algema'],
      ],
      'χειροπέδη',
    ),
    'απεδοθη': (
      [
        ['restituir'],
      ],
      'ἀποδίδωμι',
    ),
    'εξαπεστειλασ': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'παρεθεμην': (
      [
        ['depositar'],
      ],
      'παρατίθημι',
    ),
    'δρυμοσ': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'δρυν': (
      [
        ['carvalho'],
      ],
      'δρῦς',
    ),
    'αναγγειλατε': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'παρετεθη': (
      [
        ['pôr'],
      ],
      'παρατίθημι',
    ),
    'γενομενουσ': (
      [
        ['tornar-se'],
      ],
      'γίγνομαι',
    ),
    'αναπεποιημενη': (
      [
        ['renovada'],
      ],
      'ἀναπεποιημένος',
    ),
    'τυραννοι': (
      [
        ['tirano'],
      ],
      'τύραννος',
    ),
    'ηδυσ': (
      [
        ['agradável'],
      ],
      'ἡδύς',
    ),
    'ορνιθιον': (
      [
        ['pássaro'],
      ],
      'ὀρνίθιον',
    ),
    'στιππυον': (
      [
        ['estopa'],
      ],
      'στιππύϊον',
    ),
    'απανωθεν': (
      [
        ['de cima'],
      ],
      'ἀπάνωθεν',
    ),
    'εβροντησεν': (
      [
        ['trovejar'],
      ],
      'βροντάω',
    ),
    'φακον': (
      [
        ['lentilha'],
      ],
      'φακός',
    ),
    'δορατοσ': (
      [
        ['lança'],
      ],
      'δόρυ',
    ),
    'παστοφορια': (
      [
        ['aposento'],
      ],
      'παστοφόριον',
    ),
    'τοξοται': (
      [
        ['arqueiro'],
      ],
      'τοξότης',
    ),
    'εξιλασατο': (
      [
        ['expiar'],
      ],
      'ἐξιλάσκομαι',
    ),
    'επεκαλεσαμην': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'μαχηται': (
      [
        ['guerreiro'],
      ],
      'μαχητής',
    ),
    'καταισχυνθειησαν': (
      [
        ['envergonhar'],
      ],
      'καταισχύνω',
    ),
    'ανοισεισ': (
      [
        ['abrir'],
      ],
      'ἀνοίγω',
    ),
    'εθυσιασεν': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'διεχωρισεν': (
      [
        ['separar'],
      ],
      'διαχωρίζω',
    ),
    'ανυψωσεν': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'συνηψεν': (
      [
        ['unir'],
      ],
      'συνάπτω',
    ),
    'εξοπισθεν': (
      [
        ['atrás'],
      ],
      'ἐξόπισθεν',
    ),
    'ενατω': (
      [
        ['nono'],
      ],
      'ἔνατος',
    ),
    'γαιων': (
      [
        ['terra'],
      ],
      'γῆ',
    ),
    'απελιπεν': (
      [
        ['deixar'],
      ],
      'ἀπολείπω',
    ),
    'παρασιωπησησ': (
      [
        ['calar'],
      ],
      'παρασιωπάω',
    ),
    'ηλλοιωσεν': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'εξουδενωσεν': (
      [
        ['desprezar'],
      ],
      'ἐξουδενόω',
    ),
    'αποστειλατε': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'ανεβητε': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'καταβητε': (
      [
        ['descer'],
      ],
      'καταβαίνω',
    ),
    'τρισκαιδεκατη': (
      [
        ['décimo terceiro'],
      ],
      'τρισκαιδέκατος',
    ),
    // Lote LXX sem significado (33)
    'κονδυ': (
      [
        ['taça'],
      ],
      'κόνδυ',
    ),
    'ενεμεσσαρου': (
      [
        ['Enemessar'],
      ],
      'Ενεμέσσαρος',
    ),
    'ασχα': (
      [
        ['Acsa'],
      ],
      'Ἀσχά',
    ),
    'ασαβια': (
      [
        ['Hasabias'],
      ],
      'Ασαβια',
    ),
    'αρισωθ': (
      [
        ['Harosete'],
      ],
      'Αρισώθ',
    ),
    'χοβαρ': (
      [
        ['Quebar'],
      ],
      'Χοβάρ',
    ),
    'κοιλησ': (
      [
        ['Celessíria'],
      ],
      'Κοίλη',
    ),
    'φααθμωαβ': (
      [
        ['Paate-Moabe'],
      ],
      'Φααθμωάβ',
    ),
    'μανιακην': (
      [
        ['colar'],
      ],
      'μανιάκης',
    ),
    'σεβεγων': (
      [
        ['Zibeão'],
      ],
      'Σεβεγών',
    ),
    'βοχορι': (
      [
        ['Bicri'],
      ],
      'Βοχορί',
    ),
    'σουφιρ': (
      [
        ['Ofir'],
      ],
      'Σουφίρ',
    ),
    'απολλωνιοσ': (
      [
        ['Apolônio'],
      ],
      'Ἀπολλώνιος',
    ),
    'χετταιοσ': (
      [
        ['heteu'],
      ],
      'Χετταῖος',
    ),
    'χετταιων': (
      [
        ['heteu'],
      ],
      'Χετταῖος',
    ),
    'εμαθ': (
      [
        ['Hamate'],
      ],
      'Ἐμάθ',
    ),
    'βασεμμαθ': (
      [
        ['Basemate'],
      ],
      'Βασεμμάθ',
    ),
    'βασανιτιδι': (
      [
        ['Basã'],
      ],
      'Βασανῖτις',
    ),
    'ενωσ': (
      [
        ['Enos'],
      ],
      'Ἐνώς',
    ),
    'βαιθαραβα': (
      [
        ['Bete-Arabá'],
      ],
      'Βαιθαραβά',
    ),
    'ραμεσση': (
      [
        ['Ramessés'],
      ],
      'Ῥαμέσση',
    ),
    'εδναν': (
      [
        ['Edna'],
      ],
      'Ἐδνάν',
    ),
    'εκβατανα': (
      [
        ['Ecbátana'],
      ],
      'Ἐκβάτανα',
    ),
    'ζιφ': (
      [
        ['Zife'],
      ],
      'Ζίφ',
    ),
    'αιλωμ': (
      [
        ['Elom'],
      ],
      'Αἰλώμ',
    ),
    'ταφνασ': (
      [
        ['Tafnes'],
      ],
      'Ταφνάς',
    ),
    'περσαισ': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'αμεσσιου': (
      [
        ['Amazias'],
      ],
      'Ἀμεσσίας',
    ),
    'αμεσσιασ': (
      [
        ['Amazias'],
      ],
      'Ἀμεσσίας',
    ),
    'αστιν': (
      [
        ['Vasti'],
      ],
      'Ἀστιν',
    ),
    'μαθανια': (
      [
        ['Matanias'],
      ],
      'Μαθανία',
    ),
    'βαβυλωνιοι': (
      [
        ['babilônio'],
      ],
      'Βαβυλώνιος',
    ),
    'μωυσει': (
      [
        ['Moisés'],
      ],
      'Μωυσῆς',
    ),
    'λοβενι': (
      [
        ['Libni'],
      ],
      'Λοβενί',
    ),
    'εμιουδ': (
      [
        ['Amiúde'],
      ],
      'Ἐμιούδ',
    ),
    'αχιεζερ': (
      [
        ['Aiezer'],
      ],
      'Ἀχιεζέρ',
    ),
    'γαβεε': (
      [
        ['Gibeá'],
      ],
      'Γαβεέ',
    ),
    'χασελευ': (
      [
        ['quisleu'],
      ],
      'Χασελεύ',
    ),
    'ελισαφαν': (
      [
        ['Elisafã'],
      ],
      'Ἐλισαφάν',
    ),
    'αχιμελεχ': (
      [
        ['Aimeleque'],
      ],
      'Ἀχιμέλεχ',
    ),
    'ιωζαβαδ': (
      [
        ['Jozabade'],
      ],
      'Ἰωζαβάδ',
    ),
    'γεδσουρ': (
      [
        ['Gesur'],
      ],
      'Γεδσούρ',
    ),
    'ασηρωθ': (
      [
        ['Hazerote'],
      ],
      'Ἀσηρώθ',
    ),
    'ιερμια': (
      [
        ['Jeremias'],
      ],
      'Ἰερμίας',
    ),
    'ελιασιβ': (
      [
        ['Eliasibe'],
      ],
      'Ἐλιασίβ',
    ),
    'σεχενια': (
      [
        ['Secanias'],
      ],
      'Σεχενία',
    ),
    'αβδια': (
      [
        ['Obadias'],
      ],
      'Ἀβδία',
    ),
    'αιθαν': (
      [
        ['Etã'],
      ],
      'Αἰθάν',
    ),
    'ναβουζαρδαν': (
      [
        ['Nebuzaradã'],
      ],
      'Ναβουζαρδάν',
    ),
    'αιλαθ': (
      [
        ['Elate'],
      ],
      'Αἰλάθ',
    ),
    'αρβοκ': (
      [
        ['Arba'],
      ],
      'Ἀρβόκ',
    ),
    'μισωρ': (
      [
        ['planície'],
      ],
      'Μισώρ',
    ),
    'στηθυνιον': (
      [
        ['peito'],
      ],
      'στηθύνιον',
    ),
    // Lote LXX sem significado (34)
    'ενδυσαι': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'ακουστην': (
      [
        ['audível'],
      ],
      'ἀκουστής',
    ),
    'εκφωνησασ': (
      [
        ['proclamar'],
      ],
      'ἐκφωνέω',
    ),
    'ονυχεσ': (
      [
        ['unha'],
      ],
      'ὄνυξ',
    ),
    'αλλοιωθη': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'καθισον': (
      [
        ['sentar'],
      ],
      'καθίζω',
    ),
    'αφελει': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'επιθεματοσ': (
      [
        ['cobertura'],
      ],
      'ἐπίθεμα',
    ),
    'κεδροσ': (
      [
        ['cedro'],
      ],
      'κέδρος',
    ),
    'ουλη': (
      [
        ['cicatriz'],
      ],
      'οὐλή',
    ),
    'πωγωνοσ': (
      [
        ['barba'],
      ],
      'πώγων',
    ),
    'πωγωνα': (
      [
        ['barba'],
      ],
      'πώγων',
    ),
    'πεπεδημενουσ': (
      [
        ['acorrentado'],
      ],
      'πεδάω',
    ),
    'στημονι': (
      [
        ['urdume'],
      ],
      'στήμων',
    ),
    'εβιασατο': (
      [
        ['forçar'],
      ],
      'βιάζομαι',
    ),
    'απωσω': (
      [
        ['empurrar'],
      ],
      'ἀπωθέω',
    ),
    'εβδομαδεσ': (
      [
        ['semana'],
      ],
      'ἑβδομάς',
    ),
    'κωπηλαται': (
      [
        ['remador'],
      ],
      'κωπηλάτης',
    ),
    'επιτιμησεωσ': (
      [
        ['repreensão'],
      ],
      'ἐπιτίμησις',
    ),
    'αιθριον': (
      [
        ['átrio'],
      ],
      'αἴθριον',
    ),
    'καταιγιδοσ': (
      [
        ['tempestade'],
      ],
      'καταιγίς',
    ),
    'διηγησομαι': (
      [
        ['narrar'],
      ],
      'διηγέομαι',
    ),
    'ροων': (
      [
        ['romã'],
      ],
      'ῥοιά',
    ),
    'χνουσ': (
      [
        ['palha'],
      ],
      'χνοῦς',
    ),
    'αλγηδονων': (
      [
        ['dor'],
      ],
      'ἀλγηδών',
    ),
    'ευγενωσ': (
      [
        ['nobremente'],
      ],
      'εὐγενής',
    ),
    'ενωπλισμενοι': (
      [
        ['armado'],
      ],
      'ἐνωπλίζω',
    ),
    'χωνευτα': (
      [
        ['fundido'],
      ],
      'χωνευτός',
    ),
    'επεβη': (
      [
        ['subir'],
      ],
      'ἐπιβαίνω',
    ),
    'ενθυμημασιν': (
      [
        ['pensamento'],
      ],
      'ἐνθύμημα',
    ),
    'συνεγγυσ': (
      [
        ['perto'],
      ],
      'σύνεγγυς',
    ),
    'νεω': (
      [
        ['templo'],
      ],
      'νεώς',
    ),
    'αλγοσ': (
      [
        ['dor'],
      ],
      'ἄλγος',
    ),
    'εξαποστελεισ': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'χηρευσεωσ': (
      [
        ['viuvez'],
      ],
      'χήρευσις',
    ),
    'ονομαστον': (
      [
        ['famoso'],
      ],
      'ὀνομαστός',
    ),
    'επαοιδων': (
      [
        ['encantador'],
      ],
      'ἐπαοιδός',
    ),
    'τεσσαρακοστου': (
      [
        ['quadragésimo'],
      ],
      'τεσσαρακοστός',
    ),
    'υποστηναι': (
      [
        ['suportar'],
      ],
      'ὑφίστημι',
    ),
    'τοπαρχασ': (
      [
        ['governador'],
      ],
      'τοπάρχης',
    ),
    'επολιορκει': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'τεμενη': (
      [
        ['santuário'],
      ],
      'τέμενος',
    ),
    'διανοηθητι': (
      [
        ['pensar'],
      ],
      'διανοέομαι',
    ),
    'εθυσιαζεν': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'εξομολογησεωσ': (
      [
        ['confissão'],
      ],
      'ἐξομολόγησις',
    ),
    'εξιλασμου': (
      [
        ['expiação'],
      ],
      'ἐξιλασμός',
    ),
    'εξιλασμον': (
      [
        ['expiação'],
      ],
      'ἐξιλασμός',
    ),
    'γνωμεν': (
      [
        ['conhecer'],
      ],
      'γινώσκω',
    ),
    'κατεναντιον': (
      [
        ['diante'],
      ],
      'κατεναντίον',
    ),
    'κωφευσον': (
      [
        ['ensurdecer'],
      ],
      'κωφεύω',
    ),
    'ηχου': (
      [
        ['som'],
      ],
      'ἦχος',
    ),
    'αναμεμειγμενον': (
      [
        ['misturado'],
      ],
      'ἀναμιγνύω',
    ),
    'αναβαται': (
      [
        ['cavaleiro'],
      ],
      'ἀναβάτης',
    ),
    'κιδαρεισ': (
      [
        ['turbante'],
      ],
      'κίδαρις',
    ),
    'ακολουθωσ': (
      [
        ['conforme'],
      ],
      'ἀκόλουθος',
    ),
    'μηλον': (
      [
        ['maçã'],
      ],
      'μῆλον',
    ),
    'κερκον': (
      [
        ['cauda'],
      ],
      'κέρκος',
    ),
    'καλωδια': (
      [
        ['corda'],
      ],
      'καλώδιον',
    ),
    'ανατειλαι': (
      [
        ['nascer'],
      ],
      'ἀνατέλλω',
    ),
    'επεδεξαντο': (
      [
        ['receber'],
      ],
      'ἐπιδέχομαι',
    ),
    'επεταξε': (
      [
        ['ordenar'],
      ],
      'ἐπιτάσσω',
    ),
    'αφηρηται': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'διεθεμην': (
      [
        ['dispor'],
      ],
      'διατίθημι',
    ),
    'συλλημψεται': (
      [
        ['ajudar'],
      ],
      'συλλαμβάνω',
    ),
    'εισηκουσασ': (
      [
        ['ouvir'],
      ],
      'εἰσακούω',
    ),
    'κλειθρα': (
      [
        ['ferrolho'],
      ],
      'κλεῖθρον',
    ),
    'ονομαστοι': (
      [
        ['famoso'],
      ],
      'ὀνομαστός',
    ),
    'μαχητασ': (
      [
        ['guerreiro'],
      ],
      'μαχητής',
    ),
    'αλλοιωσαι': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'αποστησησ': (
      [
        ['afastar'],
      ],
      'ἀφίστημι',
    ),
    'ηθροισεν': (
      [
        ['ajuntar'],
      ],
      'ἀθροίζω',
    ),
    'εραστασ': (
      [
        ['amante'],
      ],
      'ἐραστής',
    ),
    'απερριψασ': (
      [
        ['lançar'],
      ],
      'ἀπορρίπτω',
    ),
    'απολεισ': (
      [
        ['destruir'],
      ],
      'ἀπόλλυμι',
    ),
    'επιλεκτων': (
      [
        ['escolhido'],
      ],
      'ἐπίλεκτος',
    ),
    'τρισσωσ': (
      [
        ['triplamente'],
      ],
      'τρισσός',
    ),
    'εσεβοντο': (
      [
        ['adorar'],
      ],
      'σέβομαι',
    ),
    'εταχυνεν': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'κτησει': (
      [
        ['propriedade'],
      ],
      'κτῆσις',
    ),
    'προσαγαγετε': (
      [
        ['trazer'],
      ],
      'προσάγω',
    ),
    'αποκτενεισ': (
      [
        ['matar'],
      ],
      'ἀποκτείνω',
    ),
    'εξηρται': (
      [
        ['depender'],
      ],
      'ἐξαρτάω',
    ),
    'υπεριδησ': (
      [
        ['desprezar'],
      ],
      'ὑπεροράω',
    ),
    'παχοσ': (
      [
        ['gordura'],
      ],
      'πάχος',
    ),
    'κατακαυματοσ': (
      [
        ['queimadura'],
      ],
      'κατακαῦμα',
    ),
    'ηνεωχθησαν': (
      [
        ['abrir'],
      ],
      'ἀνοίγω',
    ),
    // Lote LXX sem significado (35)
    'δωηκ': (
      [
        ['Doegue'],
      ],
      'Δωήκ',
    ),
    'χαιλων': (
      [
        ['Helom'],
      ],
      'Χαιλών',
    ),
    'αχιρε': (
      [
        ['Aira'],
      ],
      'Ἀχιρέ',
    ),
    'ζαρε': (
      [
        ['Zerá'],
      ],
      'Ζαρέ',
    ),
    'ζαραι': (
      [
        ['zeraíta'],
      ],
      'Ζαραϊ',
    ),
    'σαφατ': (
      [
        ['Safate'],
      ],
      'Σαφάτ',
    ),
    'λωταν': (
      [
        ['Lotã'],
      ],
      'Λωτάν',
    ),
    'ιασσα': (
      [
        ['Jaza'],
      ],
      'Ἰάσσα',
    ),
    'δησων': (
      [
        ['Disom'],
      ],
      'Δησών',
    ),
    'χορρι': (
      [
        ['Hori'],
      ],
      'Χορρί',
    ),
    'βεελφεγωρ': (
      [
        ['Baal-Peor'],
      ],
      'Βεελφεγώρ',
    ),
    'νουα': (
      [
        ['Noa'],
      ],
      'Νουά',
    ),
    'βαλε': (
      [
        ['Bela'],
      ],
      'Βάλε',
    ),
    'αχοβωρ': (
      [
        ['Acbor'],
      ],
      'Ἀχοβώρ',
    ),
    'ακραβιν': (
      [
        ['Acrabim'],
      ],
      'Ἀκραβίν',
    ),
    'βηρωθ': (
      [
        ['Beerote'],
      ],
      'Βηρώθ',
    ),
    'αμμανιτησ': (
      [
        ['amonita'],
      ],
      'Ἀμμανίτης',
    ),
    'λεβνα': (
      [
        ['Libna'],
      ],
      'Λεβνά',
    ),
    'ρωγηλ': (
      [
        ['Rogelim'],
      ],
      'Ῥωγήλ',
    ),
    'αδα': (
      [
        ['Ada'],
      ],
      'Ἄδα',
    ),
    'ζαβουλωνιτησ': (
      [
        ['zebulonita'],
      ],
      'Ζαβουλωνίτης',
    ),
    'ραφαια': (
      [
        ['Refaías'],
      ],
      'Ῥαφαία',
    ),
    'ουρι': (
      [
        ['Uri'],
      ],
      'Οὐρί',
    ),
    'σελλουμ': (
      [
        ['Salum'],
      ],
      'Σελλούμ',
    ),
    'ελιωηναι': (
      [
        ['Elioenai'],
      ],
      'Ἐλιωηναι',
    ),
    'ελιηλ': (
      [
        ['Eliel'],
      ],
      'Ἐλιήλ',
    ),
    'ατηρ': (
      [
        ['Ater'],
      ],
      'Ἀτήρ',
    ),
    'φελεθθι': (
      [
        ['peleteu'],
      ],
      'Φελεθθί',
    ),
    'χερεθθι': (
      [
        ['quereteu'],
      ],
      'Χερεθθί',
    ),
    'ηταμ': (
      [
        ['Etã'],
      ],
      'Ἠτάμ',
    ),
    'θαμνι': (
      [
        ['Timna'],
      ],
      'Θαμνί',
    ),
    'ηλαμ': (
      [
        ['Elão'],
      ],
      'Ἠλάμ',
    ),
    'εσερων': (
      [
        ['Esrom'],
      ],
      'Ἐσερών',
    ),
    'θεκωε': (
      [
        ['Tecoa'],
      ],
      'Θεκωέ',
    ),
    'θεκουε': (
      [
        ['Tecoa'],
      ],
      'Θεκουέ',
    ),
    'βανουι': (
      [
        ['Bani'],
      ],
      'Βανουί',
    ),
    'ραουμ': (
      [
        ['Reum'],
      ],
      'Ῥαούμ',
    ),
    'ιεριμωθ': (
      [
        ['Jerimote'],
      ],
      'Ἰεριμώθ',
    ),
    'ελισουβ': (
      [
        ['Elisua'],
      ],
      'Ἐλισούβ',
    ),
    'μαλουχ': (
      [
        ['Maluque'],
      ],
      'Μαλούχ',
    ),
    'πασχωρ': (
      [
        ['Pasur'],
      ],
      'Πασχώρ',
    ),
    'αραρατ': (
      [
        ['Ararate'],
      ],
      'Ἀραράτ',
    ),
    'γεδδουρ': (
      [
        ['Gedor'],
      ],
      'Γεδδούρ',
    ),
    'σαμεγαρ': (
      [
        ['Sangar'],
      ],
      'Σαμεγάρ',
    ),
    'σαλωμωθ': (
      [
        ['Selomote'],
      ],
      'Σαλωμώθ',
    ),
    'φερεζαιου': (
      [
        ['perizeu'],
      ],
      'Φερεζαῖος',
    ),
    'φερεζαιων': (
      [
        ['perizeu'],
      ],
      'Φερεζαῖος',
    ),
    'σεννααρ': (
      [
        ['Sinar'],
      ],
      'Σενναάρ',
    ),
    'ναυαθ': (
      [
        ['Naiote'],
      ],
      'Ναυάθ',
    ),
    'βεζεκ': (
      [
        ['Bezeque'],
      ],
      'Βεζέκ',
    ),
    'μααν': (
      [
        ['Maom'],
      ],
      'Μαάν',
    ),
    'αδδω': (
      [
        ['Adom'],
      ],
      'Ἀδδώ',
    ),
    'ροωβ': (
      [
        ['Reobe'],
      ],
      'Ῥοώβ',
    ),
    'γεδωρ': (
      [
        ['Gedor'],
      ],
      'Γεδώρ',
    ),
    'σαμιρ': (
      [
        ['Samir'],
      ],
      'Σαμίρ',
    ),
    'βαλα': (
      [
        ['Balá'],
      ],
      'Βαλά',
    ),
    'αμμαν': (
      [
        ['Amom'],
      ],
      'Ἀμμάν',
    ),
    // Lote LXX sem significado (36)
    'ασκαλωνοσ': (
      [
        ['Asquelom'],
      ],
      'Ἀσκαλών',
    ),
    'πεντεκαιεικοσαετουσ': (
      [
        ['vinte e cinco anos'],
      ],
      'πεντεκαιεικοσαετής',
    ),
    'ωμιασ': (
      [
        ['ombreira'],
      ],
      'ὠμία',
    ),
    'εξαρθησεται': (
      [
        ['faltar'],
      ],
      'ἐξαίρω',
    ),
    'ετροπωθη': (
      [
        ['derrotar'],
      ],
      'τροπόω',
    ),
    'εγκαθημενοισ': (
      [
        ['habitar'],
      ],
      'ἐγκαθίζω',
    ),
    'αδαμα': (
      [
        ['Admá'],
      ],
      'Ἄδαμα',
    ),
    'απολλωνιον': (
      [
        ['Apolônio'],
      ],
      'Ἀπολλώνιος',
    ),
    'αναξω': (
      [
        ['trazer'],
      ],
      'ἀνάγω',
    ),
    'ιωαχαζ': (
      [
        ['Jeoacaz'],
      ],
      'Ἰωαχάζ',
    ),
    'ανανιου': (
      [
        ['Hanani'],
      ],
      'Ἀνανίου',
    ),
    'καρμηλου': (
      [
        ['Carmelo'],
      ],
      'Κάρμηλος',
    ),
    'βαλδαδ': (
      [
        ['Bildade'],
      ],
      'Βαλδάδ',
    ),
    'αγαθυνθησεται': (
      [
        ['alegrar'],
      ],
      'ἀγαθύνω',
    ),
    'ραασσων': (
      [
        ['Rezom'],
      ],
      'Ῥαασσών',
    ),
    'συνεταιριδεσ': (
      [
        ['companheira'],
      ],
      'συνεταιρίς',
    ),
    'επιβεβηκοτεσ': (
      [
        ['subir'],
      ],
      'ἐπιβαίνω',
    ),
    'αφηγουμενοι': (
      [
        ['narrar'],
      ],
      'ἀφηγέομαι',
    ),
    'συριγγοσ': (
      [
        ['flauta'],
      ],
      'σύριγξ',
    ),
    'βαμματων': (
      [
        ['tintura'],
      ],
      'βάμμα',
    ),
    'αμαδαθου': (
      [
        ['Hamedata'],
      ],
      'Ἀμαδάθου',
    ),
    'σαμβυκησ': (
      [
        ['sambuca'],
      ],
      'σαμβύκη',
    ),
    'αγαλλιαματοσ': (
      [
        ['exultação'],
      ],
      'ἀγαλλίαμα',
    ),
    'σκυθων': (
      [
        ['cita'],
      ],
      'Σκύθης',
    ),
    'γενημα': (
      [
        ['produto'],
      ],
      'γένημα',
    ),
    'εξεκκλησιασθη': (
      [
        ['expulsar'],
      ],
      'ἐκκλησιάζω',
    ),
    'εγκρυφιασ': (
      [
        ['bolo'],
      ],
      'ἐγκρυφίας',
    ),
    'περιστομιον': (
      [
        ['abertura'],
      ],
      'περιστόμιον',
    ),
    'ανεβησ': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'κλεψιμαιον': (
      [
        ['roubado'],
      ],
      'κλεψιμαῖος',
    ),
    // Lote LXX sem significado (37)
    'εξομολογησει': (
      [
        ['confissão'],
        ['ação de graças'],
      ],
      'ἐξομολόγησις',
    ),
    'συγγραφην': (
      [
        ['contrato'],
      ],
      'συγγραφή',
    ),
    'αμητοσ': (
      [
        ['colheita'],
      ],
      'ἄμητος',
    ),
    'μωλαδα': (
      [
        ['Molada'],
      ],
      'Μωλαδά',
    ),
    'προσευξασθε': (
      [
        ['orar'],
      ],
      'προσεύχομαι',
    ),
    'επιστρεψωμεν': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'ασρων': (
      [
        ['Hezrom'],
      ],
      'Ἀσρών',
    ),
    'μασφα': (
      [
        ['Mispá'],
      ],
      'Μασφά',
    ),
    'αφηκασ': (
      [
        ['deixar'],
      ],
      'ἀφίημι',
    ),
    'εξαποστειλατε': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'βαιθσουρ': (
      [
        ['Bete-Zur'],
      ],
      'Βαιθσούρ',
    ),
    'ωχομην': (
      [
        ['partir'],
      ],
      'οἴχομαι',
    ),
    'γεσιρι': (
      [
        ['Gesur'],
      ],
      'Γεσιρί',
    ),
    'ερραχθη': (
      [
        ['quebrar'],
      ],
      'ῥήγνυμι',
    ),
    'εξαδελφοσ': (
      [
        ['primo'],
      ],
      'ἐξάδελφος',
    ),
    'στακτην': (
      [
        ['resina'],
      ],
      'στακτή',
    ),
    'εξομολογουμενοσ': (
      [
        ['confessar'],
        ['louvar'],
      ],
      'ἐξομολογέομαι',
    ),
    'γοσομ': (
      [
        ['Gósen'],
      ],
      'Γοσόμ',
    ),
    'αναθ': (
      [
        ['Anate'],
      ],
      'Ἀνάθ',
    ),
    'μαγεδδω': (
      [
        ['Megido'],
      ],
      'Μαγεδδώ',
    ),
    'νευρα': (
      [
        ['tendão'],
      ],
      'νεῦρον',
    ),
    'πισσαν': (
      [
        ['piche'],
      ],
      'πίσσα',
    ),
    'σκεψαι': (
      [
        ['considerar'],
      ],
      'σκέπτομαι',
    ),
    'ανεμοφθοροι': (
      [
        ['mirrado'],
      ],
      'ἀνεμόφθορος',
    ),
    'πιονων': (
      [
        ['gordo'],
      ],
      'πίων',
    ),
    'επλημμελησαν': (
      [
        ['transgredir'],
      ],
      'πλημμελέω',
    ),
    'απολλωνιου': (
      [
        ['Apolônio'],
      ],
      'Ἀπολλώνιος',
    ),
    'λεπται': (
      [
        ['fino'],
      ],
      'λεπτός',
    ),
    'γαβαθων': (
      [
        ['Gibetom'],
      ],
      'Γαβαθών',
    ),
    'επονηρευσαντο': (
      [
        ['agir mal'],
      ],
      'πονηρεύομαι',
    ),
    'φυτα': (
      [
        ['planta'],
      ],
      'φυτόν',
    ),
    'χερσον': (
      [
        ['terra seca'],
      ],
      'χέρσος',
    ),
    'εσκυλευσεν': (
      [
        ['saquear'],
      ],
      'σκυλεύω',
    ),
    'βελοστασεισ': (
      [
        ['máquina de guerra'],
      ],
      'βελοστάσις',
    ),
    'συμμαχον': (
      [
        ['aliado'],
      ],
      'σύμμαχος',
    ),
    'ολεθρευσαι': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'μεμφεωσ': (
      [
        ['Mênfis'],
      ],
      'Μέμφις',
    ),
    'εκαθισασ': (
      [
        ['sentar'],
      ],
      'καθίζω',
    ),
    'χεττιιν': (
      [
        ['heteu'],
      ],
      'Χεττιίν',
    ),
    'βηβαι': (
      [
        ['Bebai'],
      ],
      'Βηβαί',
    ),
    'ενθυμηματων': (
      [
        ['pensamento'],
      ],
      'ἐνθύμημα',
    ),
    'ιεβλααμ': (
      [
        ['Ibleão'],
      ],
      'Ἰεβλαάμ',
    ),
    'υπερενδοξοσ': (
      [
        ['glorioso'],
      ],
      'ὑπερένδοξος',
    ),
    'ηλιοδωρ': (
      [
        ['Heliodoro'],
      ],
      'Ἡλιόδωρος',
    ),
    'πασσαλ': (
      [
        ['estaca'],
      ],
      'πάσσαλος',
    ),
    'εξεπορευοντο': (
      [
        ['sair'],
      ],
      'ἐκπορεύομαι',
    ),
    'εξαγαγετε': (
      [
        ['tirar'],
      ],
      'ἐξάγω',
    ),
    'πονηρευομενων': (
      [
        ['agir mal'],
      ],
      'πονηρεύομαι',
    ),
    'περιεζωσατο': (
      [
        ['cingir'],
      ],
      'περιζώννυμι',
    ),
    'μανδυαν': (
      [
        ['manto'],
      ],
      'μανδύας',
    ),
    'γλυπτων': (
      [
        ['entalhado'],
      ],
      'γλυπτός',
    ),
    'εξαρεισ': (
      [
        ['tirar'],
      ],
      'ἐξαίρω',
    ),
    'προσεταγη': (
      [
        ['ordenar'],
      ],
      'προστάσσω',
    ),
    'συμπαντα': (
      [
        ['todo'],
      ],
      'σύμπας',
    ),
    'παντελωσ': (
      [
        ['completamente'],
      ],
      'παντελῶς',
    ),
    'σαφωσ': (
      [
        ['nitidamente'],
      ],
      'σαφῶς',
    ),
    'επεκαλουντο': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'παρωκησαν': (
      [
        ['habitar'],
      ],
      'παροικέω',
    ),
    'επικληθηναι': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'σφυραν': (
      [
        ['martelo'],
      ],
      'σφῦρα',
    ),
    'αφειλαντο': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'αβιασαφ': (
      [
        ['Abiasafe'],
      ],
      'Ἀβιασαφ',
    ),
    'χρυσοισ': (
      [
        ['dourado'],
      ],
      'χρυσοῦς',
    ),
    'εσταξαν': (
      [
        ['gotejar'],
      ],
      'στάζω',
    ),
    'γαιβαλ': (
      [
        ['Ebal'],
      ],
      'Γαιβάλ',
    ),
    'σαραβια': (
      [
        ['Serebias'],
      ],
      'Σαραβία',
    ),
    'εξερευνωντεσ': (
      [
        ['examinar'],
      ],
      'ἐξερευνάω',
    ),
    'λεκανη': (
      [
        ['bacia'],
      ],
      'λεκάνη',
    ),
    'χωνευμα': (
      [
        ['fundição'],
      ],
      'χώνευμα',
    ),
    'καθημενη': (
      [
        ['sentar'],
      ],
      'κάθημαι',
    ),
    'κατεβρωθησαν': (
      [
        ['devorar'],
      ],
      'κατεσθίω',
    ),
    'φασγα': (
      [
        ['Pisga'],
      ],
      'Φασγά',
    ),
    'σελχα': (
      [
        ['Salca'],
      ],
      'Σελχά',
    ),
    'προσθησ': (
      [
        ['acrescentar'],
      ],
      'προστίθημι',
    ),
    'αναμεηλ': (
      [
        ['Hanameel'],
      ],
      'Ἀναμεήλ',
    ),
    'ελκια': (
      [
        ['Hilquias'],
      ],
      'Ἐλκίας',
    ),
    'γουν': (
      [
        ['pois'],
      ],
      'γοῦν',
    ),
    'καταφαγοι': (
      [
        ['devorar'],
      ],
      'κατεσθίω',
    ),
    'διανοουμενοσ': (
      [
        ['pensar'],
      ],
      'διανοέομαι',
    ),
    'υπελιπετο': (
      [
        ['restar'],
      ],
      'ὑπολείπω',
    ),
    // Lote LXX sem significado (38)
    'γασιωνγαβερ': (
      [
        ['Eziom-Geber'],
      ],
      'Γασιωνγαβέρ',
    ),
    'αλγηδονασ': (
      [
        ['dor'],
      ],
      'ἀλγηδών',
    ),
    'αγχιστευοντοσ': (
      [
        ['vingar'],
      ],
      'ἀγχιστεύω',
    ),
    'φυγαδευτηριων': (
      [
        ['refúgio'],
      ],
      'φυγαδευτήριον',
    ),
    'εικαδοσ': (
      [
        ['vigésimo'],
      ],
      'εἰκάς',
    ),
    'καριαθαιμ': (
      [
        ['Quiriataim'],
      ],
      'Καριαθαίμ',
    ),
    'εξελευσεσθε': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'διαβωμεν': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'συνεχωρησεν': (
      [
        ['conceder'],
      ],
      'συγχωρέω',
    ),
    'φαραθωνιτησ': (
      [
        ['piratonita'],
      ],
      'Φαραθωνίτης',
    ),
    'συνηθροισεν': (
      [
        ['reunir'],
      ],
      'συναθροίζω',
    ),
    'σεβαμα': (
      [
        ['Sibma'],
      ],
      'Σέβαμα',
    ),
    'ακουστα': (
      [
        ['audível'],
      ],
      'ἀκουστός',
    ),
    'ελεαλη': (
      [
        ['Eleale'],
      ],
      'Ἐλεαλή',
    ),
    'βαβι': (
      [
        ['Bebai'],
      ],
      'Βαβί',
    ),
    'αταρωθ': (
      [
        ['Atarote'],
      ],
      'Ἀταρώθ',
    ),
    'εσκεπασεν': (
      [
        ['cobrir'],
      ],
      'ἐπισκεπάζω',
    ),
    'συνεταιρ': (
      [
        ['companheiro'],
      ],
      'συνέταιρος',
    ),
    'οικογενεισ': (
      [
        ['doméstico'],
      ],
      'οἰκογενής',
    ),
    'παρασιωπηση': (
      [
        ['calar'],
      ],
      'παρασιωπάω',
    ),
    'αγγαιοσ': (
      [
        ['Ageu'],
      ],
      'Ἀγγαῖος',
    ),
    'σαφεσ': (
      [
        ['claro'],
      ],
      'σαφής',
    ),
    'τρισκαιδεκα': (
      [
        ['treze'],
      ],
      'τρισκαίδεκα',
    ),
    'σελεμιου': (
      [
        ['Selemias'],
      ],
      'Σελεμίου',
    ),
    'δυναστευσει': (
      [
        ['dominar'],
      ],
      'δυναστεύω',
    ),
    'δρυι': (
      [
        ['carvalho'],
      ],
      'δρῦς',
    ),
    'απολεσησ': (
      [
        ['destruir'],
      ],
      'ἀπόλλυμι',
    ),
    'βοραν': (
      [
        ['alimento'],
      ],
      'βορᾶ',
    ),
    'βαγοι': (
      [
        ['Bagoi'],
      ],
      'Βαγοί',
    ),
    'ρεμμωθ': (
      [
        ['Ramote-Gileade'],
      ],
      'Ῥεμμώθ',
    ),
    'αξονασ': (
      [
        ['eixo'],
      ],
      'ἄξων',
    ),
    'αποστατων': (
      [
        ['rebelde'],
      ],
      'ἀποστάτης',
    ),
    'κεδροι': (
      [
        ['cedro'],
      ],
      'κέδρος',
    ),
    'αυλισθ': (
      [
        ['pernoitar'],
      ],
      'αὐλίζομαι',
    ),
    'ενδεικνυμενοι': (
      [
        ['mostrar'],
      ],
      'ἐνδείκνυμι',
    ),
    'επεσαξεν': (
      [
        ['selar'],
      ],
      'ἐπισάσσω',
    ),
    'κοιλην': (
      [
        ['Celessíria'],
      ],
      'Κοίλη',
    ),
    'ιεζεκιηλ': (
      [
        ['Ezequiel'],
      ],
      'Ἰεζεκιήλ',
    ),
    'απελθωμεν': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'αισχυνθειησαν': (
      [
        ['envergonhar'],
      ],
      'αἰσχύνω',
    ),
    'μετηλλαξεν': (
      [
        ['mudar'],
      ],
      'μεταλλάσσω',
    ),
    'επιστραφητι': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'απωχοντο': (
      [
        ['partir'],
      ],
      'οἴχομαι',
    ),
    'πολιαν': (
      [
        ['cabelo branco'],
        ['velhice'],
      ],
      'πολιά',
    ),
    'ου': (
      [
        ['não'],
      ],
      'οὐ',
    ),
    'σεφηλα': (
      [
        ['planície'],
      ],
      'Σεφηλά',
    ),
    'μαν': (
      [
        ['maná'],
      ],
      'μάν',
    ),
    'ανηγαγεσ': (
      [
        ['trazer'],
      ],
      'ἀνάγω',
    ),
    'επηκουσασ': (
      [
        ['ouvir'],
      ],
      'ἐπακούω',
    ),
    'αμασιαν': (
      [
        ['Amazias'],
      ],
      'Ἀμασίας',
    ),
    'οξεωσ': (
      [
        ['rapidamente'],
      ],
      'ὀξέως',
    ),
    'διεστειλεν': (
      [
        ['separar'],
      ],
      'διαστέλλω',
    ),
    'κρυφιων': (
      [
        ['oculto'],
      ],
      'κρύφιος',
    ),
    'σκηπτρου': (
      [
        ['cetro'],
      ],
      'σκῆπτρον',
    ),
    'υμνητοσ': (
      [
        ['louvado'],
      ],
      'ὑμνητός',
    ),
    'ζαχαριαν': (
      [
        ['Zacarias'],
      ],
      'Ζαχαρίας',
    ),
    'ξυρον': (
      [
        ['navalha'],
      ],
      'ξυρόν',
    ),
    'μεσσαβ': (
      [
        ['guarnição'],
      ],
      'μεσσαβ',
    ),
    'μαχμασ': (
      [
        ['Micmás'],
      ],
      'Μαχμάς',
    ),
    'μακροτητα': (
      [
        ['longevidade'],
      ],
      'μακρότης',
    ),
    'καρμηλον': (
      [
        ['Carmelo'],
      ],
      'Κάρμηλος',
    ),
    'εξακισχιλιοι': (
      [
        ['seis mil'],
      ],
      'ἑξακισχίλιοι',
    ),
    'χοδολλογομορ': (
      [
        ['Quedorlaomer'],
      ],
      'Χοδολλογομόρ',
    ),
    'εχραν': (
      [
        ['Ocrã'],
      ],
      'Ἐχράν',
    ),
    'γολιαθ': (
      [
        ['Golias'],
      ],
      'Γολιάθ',
    ),
    'σομορων': (
      [
        ['Samaria'],
      ],
      'Σόμορων',
    ),
    'στρουθων': (
      [
        ['pardal'],
      ],
      'στρουθός',
    ),
    'φαγαιηλ': (
      [
        ['Pagiel'],
      ],
      'Φαγαήλ',
    ),
    'εγκατελιπετε': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'αμισαδαι': (
      [
        ['Amisadai'],
      ],
      'Ἀμισαδαί',
    ),
    'κλιμακτηρεσ': (
      [
        ['degrau'],
      ],
      'κλιμακτήρ',
    ),
    'γαδεωνι': (
      [
        ['Gideoni'],
      ],
      'Γαδεωνί',
    ),
    'οπωροφυλακιον': (
      [
        ['cabana'],
      ],
      'ὀπωροφυλάκιον',
    ),
    'φαδασσουρ': (
      [
        ['Pedazur'],
      ],
      'Φαδασσούρ',
    ),
    'εδεμ': (
      [
        ['Éden'],
      ],
      'Ἐδέμ',
    ),
    'ηρυθροδανωμενα': (
      [
        ['tingido'],
      ],
      'ἐρυθροδανόω',
    ),
    'σωγαρ': (
      [
        ['Zuar'],
      ],
      'Σωγάρ',
    ),
    'σουρισαδαι': (
      [
        ['Zurisadai'],
      ],
      'Σουρισαδαί',
    ),
    'αθωωθησεται': (
      [
        ['absolver'],
      ],
      'ἀθῳόω',
    ),
    'σεδιουρ': (
      [
        ['Sedeur'],
      ],
      'Σεδιούρ',
    ),
    'ελισουρ': (
      [
        ['Elizur'],
      ],
      'Ἐλισούρ',
    ),
    'καταισχυνθειην': (
      [
        ['envergonhar'],
      ],
      'καταισχύνω',
    ),
    'ακουβ': (
      [
        ['Acube'],
      ],
      'Ἀκούβ',
    ),
    'ιεβοσθε': (
      [
        ['Isbosete'],
      ],
      'Ἰεβοσθέ',
    ),
    // Lote LXX sem significado (39)
    'εξερημωσω': (
      [
        ['arrasar'],
      ],
      'ἐξερημόω',
    ),
    'εξαναλωσει': (
      [
        ['consumir'],
      ],
      'ἐξαναλόω',
    ),
    'αδαια': (
      [
        ['Adaías'],
      ],
      'Ἀδαία',
    ),
    'ιαριμωθ': (
      [
        ['Jerimote'],
      ],
      'Ἰαριμώθ',
    ),
    'ευθηνων': (
      [
        ['prosperar'],
      ],
      'εὐθηνέω',
    ),
    'γεθθαιου': (
      [
        ['geteu'],
      ],
      'Γεθθαῖος',
    ),
    'εξαισια': (
      [
        ['extraordinário'],
      ],
      'ἐξαίσιος',
    ),
    'κεκλωσμενου': (
      [
        ['retorcido'],
      ],
      'κλώθω',
    ),
    'ετροπωσατο': (
      [
        ['derrotar'],
      ],
      'τροπόω',
    ),
    'αποκαταστησω': (
      [
        ['restituir'],
      ],
      'ἀποκαθίστημι',
    ),
    'διναν': (
      [
        ['Diná'],
      ],
      'Δινά',
    ),
    'πλεονασμον': (
      [
        ['juros'],
      ],
      'πλεονασμός',
    ),
    'εκφορια': (
      [
        ['produto'],
      ],
      'ἐκφόριον',
    ),
    'προσκειμενω': (
      [
        ['residente'],
      ],
      'προσκείμενος',
    ),
    'θυσιαζειν': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'ασγαδ': (
      [
        ['Azgade'],
      ],
      'Ἀσγάδ',
    ),
    'εβδομαδοσ': (
      [
        ['semana'],
      ],
      'ἑβδομάς',
    ),
    'θαυμαστωσ': (
      [
        ['maravilhosamente'],
      ],
      'θαυμαστῶς',
    ),
    'ωδουια': (
      [
        ['Hodavias'],
      ],
      'Ὠδουία',
    ),
    'νομιμων': (
      [
        ['lei'],
      ],
      'νόμιμον',
    ),
    'σερουχ': (
      [
        ['Serugue'],
      ],
      'Σερουχ',
    ),
    'αποκαθημενησ': (
      [
        ['sentar'],
      ],
      'ἀποκάθημαι',
    ),
    'δερρε': (
      [
        ['couro'],
      ],
      'δέρρις',
    ),
    'ιεθ': (
      [
        ['Jaate'],
      ],
      'Ἰεθ',
    ),
    'αδωνιραμ': (
      [
        ['Adonirão'],
      ],
      'Ἀδωνιράμ',
    ),
    'γαιφα': (
      [
        ['Efa'],
      ],
      'Γαιφά',
    ),
    'ραφα': (
      [
        ['gigante'],
      ],
      'Ῥαφά',
    ),
    'δαλαια': (
      [
        ['Delaías'],
      ],
      'Δαλαία',
    ),
    'αινετον': (
      [
        ['louvável'],
      ],
      'αἰνετός',
    ),
    'κοτυλην': (
      [
        ['medida'],
      ],
      'κοτύλη',
    ),
    'στηλογραφιαν': (
      [
        ['inscrição'],
      ],
      'στηλογραφία',
    ),
    'υπερυψουτω': (
      [
        ['exaltar'],
      ],
      'ὑπερυψόω',
    ),
    'αβισακ': (
      [
        ['Abisague'],
      ],
      'Ἀβισάκ',
    ),
    'αδωνιου': (
      [
        ['Adonias'],
      ],
      'Ἀδωνίου',
    ),
    'εσχαρα': (
      [
        ['grelha'],
      ],
      'ἐσχάρα',
    ),
    'τοπαρχαι': (
      [
        ['governador'],
      ],
      'τοπάρχης',
    ),
    'γιων': (
      [
        ['Giom'],
      ],
      'Γιών',
    ),
    'ελιφαλετ': (
      [
        ['Elifelete'],
      ],
      'Ἐλιφαλέτ',
    ),
    'υποστηριγματα': (
      [
        ['apoio'],
      ],
      'ὑποστήριγμα',
    ),
    'επαλξεισ': (
      [
        ['ameia'],
      ],
      'ἐπαλξις',
    ),
    'νομαδεσ': (
      [
        ['nômade'],
      ],
      'νομάς',
    ),
    'πευκινα': (
      [
        ['pinho'],
      ],
      'πεύκινος',
    ),
    'ζαβεδ': (
      [
        ['Zabade'],
      ],
      'Ζαβέδ',
    ),
    'σωσαν': (
      [
        ['Sesã'],
      ],
      'Σωσάν',
    ),
    'εξηνθησεν': (
      [
        ['florescer'],
      ],
      'ἐξανθέω',
    ),
    'διχηλει': (
      [
        ['fendido'],
      ],
      'διχηλής',
    ),
    'σαπρια': (
      [
        ['podridão'],
      ],
      'σαπρία',
    ),
    'καρηε': (
      [
        ['Careá'],
      ],
      'Καρηέ',
    ),
    'παχει': (
      [
        ['espessura'],
      ],
      'πάχος',
    ),
    'σοφονιαν': (
      [
        ['Sofonias'],
      ],
      'Σοφονίας',
    ),
    'καρμηλοσ': (
      [
        ['Carmelo'],
      ],
      'Κάρμηλος',
    ),
    'αδελφιδω': (
      [
        ['amado'],
      ],
      'ἀδελφιδός',
    ),
    'ασπιδισκασ': (
      [
        ['escudo'],
      ],
      'ἀσπιδίσκη',
    ),
    'ονυχιστηρασ': (
      [
        ['unha'],
      ],
      'ὀνυχιστήρ',
    ),
    'καταλειφθεντασ': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'μισητοσ': (
      [
        ['odiado'],
      ],
      'μισητός',
    ),
    'πιονι': (
      [
        ['gordo'],
      ],
      'πίων',
    ),
    'ροασ': (
      [
        ['romã'],
      ],
      'ῥόα',
    ),
    'σεβωιμ': (
      [
        ['Zeboim'],
      ],
      'Σεβωίμ',
    ),
    'λαγανα': (
      [
        ['bolo'],
      ],
      'λάγανον',
    ),
    'τελετασ': (
      [
        ['rito'],
      ],
      'τελετή',
    ),
    'υπερασπιω': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'παρωργισεν': (
      [
        ['irritar'],
      ],
      'παροργίζω',
    ),
    'προσχε': (
      [
        ['derramar'],
      ],
      'προσχέω',
    ),
    'λινουν': (
      [
        ['linho'],
      ],
      'λινοῦς',
    ),
    'προσηυξω': (
      [
        ['orar'],
      ],
      'προσεύχομαι',
    ),
    'ναβαιωθ': (
      [
        ['Nebaiote'],
      ],
      'Ναβαιώθ',
    ),
    'αμναδα': (
      [
        ['cordeira'],
      ],
      'ἀμνάς',
    ),
    'συσσεισμω': (
      [
        ['terremoto'],
      ],
      'συσσεισμός',
    ),
    'σεπφαρουαιν': (
      [
        ['Sefarvaim'],
      ],
      'Σεπφαρουαίν',
    ),
    'καρπωσαι': (
      [
        ['frutificar'],
      ],
      'καρπόω',
    ),
    'ιεζραηλιτου': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλίτης',
    ),
    'γωζαν': (
      [
        ['Gozã'],
      ],
      'Γωζάν',
    ),
    'ματαιωσ': (
      [
        ['em vão'],
      ],
      'ματαίως',
    ),
    'αλσωδουσ': (
      [
        ['frondoso'],
      ],
      'ἀλσώδης',
    ),
    'διηγησονται': (
      [
        ['narrar'],
      ],
      'διηγέομαι',
    ),
    'μυρεψου': (
      [
        ['perfumista'],
      ],
      'μυρεψός',
    ),
    'περιεθηκεν': (
      [
        ['pôr'],
      ],
      'περιτίθημι',
    ),
    'συνετριψασ': (
      [
        ['quebrar'],
      ],
      'συντρίβω',
    ),
    'συνεταξα': (
      [
        ['ordenar'],
      ],
      'συντάσσω',
    ),
    'επιχαρμα': (
      [
        ['zombaria'],
      ],
      'ἐπίχαρμα',
    ),
    // Lote LXX sem significado (40)
    'εκλειψει': (
      [
        ['falhar'],
      ],
      'ἐκλείπω',
    ),
    'ιουδαιστι': (
      [
        ['em judaico'],
      ],
      'Ἰουδαϊστί',
    ),
    'αρσιν': (
      [
        ['carga'],
      ],
      'ἄρσις',
    ),
    'αγαλλιασθωσαν': (
      [
        ['exultar'],
      ],
      'ἀγαλλιάζω',
    ),
    'αβδεμελεχ': (
      [
        ['Ebede-Meleque'],
      ],
      'Ἀβδεμέλεχ',
    ),
    'μαων': (
      [
        ['Maom'],
      ],
      'Μαών',
    ),
    'καρναιν': (
      [
        ['Carnaim'],
      ],
      'Καρναίν',
    ),
    'αποστρεφεισ': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'αιταμ': (
      [
        ['Etã'],
      ],
      'Αἰτάμ',
    ),
    'απωση': (
      [
        ['rejeitar'],
      ],
      'ἀπωθέω',
    ),
    'γαβρια': (
      [
        ['Gabrias'],
      ],
      'Γαβριά',
    ),
    'ανυψωσει': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'φουδ': (
      [
        ['Pute'],
      ],
      'Φούδ',
    ),
    'σκεπασω': (
      [
        ['cobrir'],
      ],
      'ἐπισκεπάζω',
    ),
    'βαλαεννων': (
      [
        ['Baal-Hanã'],
      ],
      'Βαλαεννών',
    ),
    'βαιθων': (
      [
        ['Bete-Áven'],
      ],
      'Βαιθών',
    ),
    'επανελευσεται': (
      [
        ['voltar'],
      ],
      'ἐπανέρχομαι',
    ),
    'ανανιηλ': (
      [
        ['Ananiel'],
      ],
      'Ἀνανιήλ',
    ),
    'ασαν': (
      [
        ['Asã'],
      ],
      'Ἀσάν',
    ),
    'θρασοσ': (
      [
        ['ousadia'],
      ],
      'θράσος',
    ),
    'περσαι': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'διαστειλασ': (
      [
        ['separar'],
      ],
      'διαστέλλω',
    ),
    'αυτου': (
      [
        ['dele'],
      ],
      'αὐτός',
    ),
    'περιεθετο': (
      [
        ['pôr'],
      ],
      'περιτίθημι',
    ),
    'γεθρεμμων': (
      [
        ['Gate-Rimom'],
      ],
      'Γεθρεμμών',
    ),
    'εξωλεθρευθησαν': (
      [
        ['exterminar'],
      ],
      'ἐξολεθρεύω',
    ),
    'σταισ': (
      [
        ['massa'],
      ],
      'σταῖς',
    ),
    'προσελευσεται': (
      [
        ['aproximar'],
      ],
      'προσέρχομαι',
    ),
    'μαγδωλου': (
      [
        ['Migdol'],
      ],
      'Μαγδώλος',
    ),
    'ολκησ': (
      [
        ['peso'],
      ],
      'ὁλκή',
    ),
    'σκυθρωπαζων': (
      [
        ['entristecer'],
      ],
      'σκυθρωπάζω',
    ),
    'επαξει': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'ευχερωσ': (
      [
        ['facilmente'],
      ],
      'εὐχερῶς',
    ),
    'κληρωτι': (
      [
        ['por sorte'],
      ],
      'κληρωτί',
    ),
    'νεβρωδ': (
      [
        ['Ninrode'],
      ],
      'Νεβρώδ',
    ),
    'ψογον': (
      [
        ['repreensão'],
      ],
      'ψόγος',
    ),
    'επιλεκτουσ': (
      [
        ['escolhido'],
      ],
      'ἐπίλεκτος',
    ),
    'κατεποντισεν': (
      [
        ['afundar'],
      ],
      'καταποντίζω',
    ),
    'εγκατελειφθη': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'γαασ': (
      [
        ['Gaás'],
      ],
      'Γαάς',
    ),
    'αβραι': (
      [
        ['delicado'],
      ],
      'ἅβρος',
    ),
    'παραταξωμεθα': (
      [
        ['lutar'],
      ],
      'παρατάσσομαι',
    ),
    'πετεφρη': (
      [
        ['Potífera'],
      ],
      'Πετεφρή',
    ),
    'ιεξαν': (
      [
        ['Jocsã'],
      ],
      'Ἰεξάν',
    ),
    'εμοιχωντο': (
      [
        ['adulterar'],
      ],
      'μοιχάω',
    ),
    'συγκατεβη': (
      [
        ['descer'],
      ],
      'συγκαταβαίνω',
    ),
    'γαμβρω': (
      [
        ['genro'],
      ],
      'γαμβρός',
    ),
    'καταστησεισ': (
      [
        ['designar'],
      ],
      'καθίστημι',
    ),
    'γαζαρην': (
      [
        ['tesoureiro'],
      ],
      'γαζαρηνός',
    ),
    'δεκαδαρχουσ': (
      [
        ['chefe de dez'],
      ],
      'δεκάδαρχος',
    ),
    'εκζητουντεσ': (
      [
        ['buscar'],
      ],
      'ἐκζητέω',
    ),
    'εσδρηλων': (
      [
        ['Esdrelom'],
      ],
      'Ἑσδρήλων',
    ),
    'λυσιμαχον': (
      [
        ['Lisímaco'],
      ],
      'Λυσίμαχος',
    ),
    'βαιθενεθ': (
      [
        ['Bete-Anate'],
      ],
      'Βαιθενέθ',
    ),
    'αναγγελεισ': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'καταναλωθησεται': (
      [
        ['consumir'],
      ],
      'καταναλίσκω',
    ),
    'αμραμ': (
      [
        ['Anrão'],
      ],
      'Ἀμράμ',
    ),
    'εκλυσεωσ': (
      [
        ['libertação'],
      ],
      'ἔκλυσις',
    ),
    'ασταρταισ': (
      [
        ['Astarote'],
      ],
      'Ἀστάρτη',
    ),
    'καθεσταμενοσ': (
      [
        ['designado'],
      ],
      'καθίστημι',
    ),
    'ακμη': (
      [
        ['auge'],
      ],
      'ἀκμή',
    ),
    'επεγνωμεν': (
      [
        ['conhecer'],
      ],
      'ἐπιγινώσκω',
    ),
    'αλσεσιν': (
      [
        ['bosque'],
      ],
      'ἄλσος',
    ),
    'οικογενησ': (
      [
        ['doméstico'],
      ],
      'οἰκογενής',
    ),
    'ζηλωσεωσ': (
      [
        ['ciúme'],
      ],
      'ζήλωσις',
    ),
    'επικαταρωμενου': (
      [
        ['amaldiçoado'],
      ],
      'ἐπικαταράομαι',
    ),
    'διχοτομηματα': (
      [
        ['pedaço'],
      ],
      'διχοτόμημα',
    ),
    'θυισκαι': (
      [
        ['concha'],
      ],
      'θυίσκη',
    ),
    'ενεπηξεν': (
      [
        ['cravar'],
      ],
      'ἐμπήγνυμι',
    ),
    'κερατιση': (
      [
        ['chifrar'],
      ],
      'κερατίζω',
    ),
    'διηνεκωσ': (
      [
        ['continuamente'],
      ],
      'διηνεκῶς',
    ),
    'ωλιγωθησαν': (
      [
        ['enfraquecer'],
      ],
      'ὀλιγόω',
    ),
    'θυσιαζων': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'εψησεισ': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'ψηφισμα': (
      [
        ['decreto'],
      ],
      'ψήφισμα',
    ),
    'απωσαντο': (
      [
        ['rejeitar'],
      ],
      'ἀπωθέω',
    ),
    'εκατεροσ': (
      [
        ['cada um'],
      ],
      'ἑκάτερος',
    ),
    'αρταξερξην': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'διεφωνησεν': (
      [
        ['discordar'],
      ],
      'διαφωνέω',
    ),
    'συμβησεται': (
      [
        ['acontecer'],
      ],
      'συμβαίνω',
    ),
    'σοφισταισ': (
      [
        ['sábio'],
      ],
      'σοφιστής',
    ),
    'κροταφω': (
      [
        ['têmpora'],
      ],
      'κρόταφος',
    ),
    'αποσταται': (
      [
        ['rebelde'],
      ],
      'ἀποστάτης',
    ),
    'εκαθισε': (
      [
        ['sentar'],
      ],
      'καθίζω',
    ),
    'κατεστησασ': (
      [
        ['estabelecer'],
      ],
      'καθίστημι',
    ),
    'προσκειμενοισ': (
      [
        ['residente'],
      ],
      'προσκείμενος',
    ),
    'εψεμα': (
      [
        ['cozido'],
      ],
      'ἕψεμα',
    ),
    // Lote LXX sem significado (41)
    'εξηρευνησεν': (
      [
        ['investigar'],
      ],
      'ἐξερευνάω',
    ),
    'αποστραφειησαν': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'ουβαλ': (
      [
        ['Ulai'],
      ],
      'Οὐβαλ',
    ),
    'εγινοντο': (
      [
        ['acontecer'],
      ],
      'γίνομαι',
    ),
    'διηλωσεν': (
      [
        ['cravar'],
      ],
      'διηλόω',
    ),
    'ανοιξασα': (
      [
        ['abrir'],
      ],
      'ἀνοίγω',
    ),
    'προαιρεσει': (
      [
        ['propósito'],
      ],
      'προαίρεσις',
    ),
    'προφυλακασ': (
      [
        ['guarda'],
      ],
      'προφύλαξ',
    ),
    'ασουβ': (
      [
        ['Hassube'],
      ],
      'Ἀσούβ',
    ),
    'συνεσ': (
      [
        ['entender'],
      ],
      'συνίημι',
    ),
    'εξερριψεν': (
      [
        ['lançar'],
      ],
      'ἐξαποστέλλω',
    ),
    'οσπριων': (
      [
        ['legume'],
      ],
      'ὄσπριον',
    ),
    'καθελεισ': (
      [
        ['derrubar'],
      ],
      'καθαιρέω',
    ),
    'ωλεθρευσεν': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'απεστειλατε': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'υπεραινετον': (
      [
        ['louvável'],
      ],
      'ὑπεραινετός',
    ),
    'καθησομαι': (
      [
        ['sentar'],
      ],
      'κάθημαι',
    ),
    'καθηρημενα': (
      [
        ['derrubado'],
      ],
      'καθαιρέω',
    ),
    'νεεμια': (
      [
        ['Neemias'],
      ],
      'Νεεμίας',
    ),
    'εκκλινουμεν': (
      [
        ['desviar'],
      ],
      'ἐκκλίνω',
    ),
    'σελεμια': (
      [
        ['Selemias'],
      ],
      'Σελεμία',
    ),
    'βαιθηρα': (
      [
        ['Bete-Bara'],
      ],
      'Βαιθηρά',
    ),
    'συμβη': (
      [
        ['acontecer'],
      ],
      'συμβαίνω',
    ),
    'μιαροφαγησαι': (
      [
        ['comer impuro'],
      ],
      'μιάρως',
    ),
    'ωβωθ': (
      [
        ['Obote'],
      ],
      'Ὠβώθ',
    ),
    'εσπερινησ': (
      [
        ['vespertino'],
      ],
      'ἑσπερινός',
    ),
    'ελναθαν': (
      [
        ['Elnatã'],
      ],
      'Ἐλναθάν',
    ),
    'μηνισκουσ': (
      [
        ['meia-lua'],
      ],
      'μηνίσκος',
    ),
    'ζαρετ': (
      [
        ['Zerede'],
      ],
      'Ζαρέθ',
    ),
    'ευνομιαν': (
      [
        ['ordem'],
      ],
      'εὐνομία',
    ),
    'ρησιν': (
      [
        ['palavra'],
      ],
      'ῥῆσις',
    ),
    'γλυκυτητα': (
      [
        ['doçura'],
      ],
      'γλυκύτης',
    ),
    'σαθαρβουζανα': (
      [
        ['Setar-Bozenai'],
      ],
      'Σαθαρβουζανά',
    ),
    'βηθμααλλων': (
      [
        ['Milo'],
      ],
      'Βηθμααλλών',
    ),
    'κυαθουσ': (
      [
        ['concha'],
      ],
      'κύαθος',
    ),
    'αγαυριαμα': (
      [
        ['exultação'],
      ],
      'ἀγαυρίαμα',
    ),
    'ομφαλου': (
      [
        ['umbigo'],
      ],
      'ὀμφαλός',
    ),
    'σαυχιτησ': (
      [
        ['suíta'],
      ],
      'Σαυχίτης',
    ),
    'αγορασμον': (
      [
        ['compra'],
      ],
      'ἀγορασμός',
    ),
    'σαμσαι': (
      [
        ['Sinsai'],
      ],
      'Σαμσαί',
    ),
    'επιθυμουντεσ': (
      [
        ['desejar'],
      ],
      'ἐπιθυμέω',
    ),
    'ηναδαδ': (
      [
        ['Henadade'],
      ],
      'Ἡναδάδ',
    ),
    'ωλιγωθη': (
      [
        ['enfraquecer'],
      ],
      'ὀλιγόω',
    ),
    'φυτων': (
      [
        ['planta'],
      ],
      'φυτόν',
    ),
    'νεκωδα': (
      [
        ['Necoda'],
      ],
      'Νεκωδά',
    ),
    'μονοκερωτοσ': (
      [
        ['unicórnio'],
      ],
      'μονόκερως',
    ),
    'εξαπεστειλατε': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'εισηκουσαμεν': (
      [
        ['ouvir'],
      ],
      'εἰσακούω',
    ),
    'παρελευσομαι': (
      [
        ['passar'],
      ],
      'παρέρχομαι',
    ),
    'προνομευσει': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    'τυραννιδα': (
      [
        ['tirania'],
      ],
      'τυραννίς',
    ),
    'συμβαντα': (
      [
        ['acontecer'],
      ],
      'συμβαίνω',
    ),
    'απεστειλε': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'επελαβοντο': (
      [
        ['pegar'],
      ],
      'ἐπιλαμβάνομαι',
    ),
    'αβαισαν': (
      [
        ['Ibsã'],
      ],
      'Ἀβαισάν',
    ),
    'θεκελ': (
      [
        ['tequel'],
      ],
      'θεκέλ',
    ),
    'ελληλ': (
      [
        ['Hilel'],
      ],
      'Ἐλληλ',
    ),
    'θρασυσ': (
      [
        ['ousado'],
      ],
      'θρασύς',
    ),
    'μαρσιπποισ': (
      [
        ['saco'],
      ],
      'μάρσιππος',
    ),
    'εσριηλ': (
      [
        ['Asriel'],
      ],
      'Ἐσριήλ',
    ),
    'αδωναιε': (
      [
        ['Senhor'],
      ],
      'Ἀδωναίε',
    ),
    'επελεξατο': (
      [
        ['escolher'],
      ],
      'ἐπιλέγομαι',
    ),
    'ηδρυνθη': (
      [
        ['crescer'],
      ],
      'ἡδρύνω',
    ),
    'αλισγηθη': (
      [
        ['contaminar'],
      ],
      'ἀλισγέω',
    ),
    'εγλα': (
      [
        ['Eglá'],
      ],
      'Ἐγλά',
    ),
    'φαυσιν': (
      [
        ['luz'],
      ],
      'φαῦσις',
    ),
    'συναπολεσησ': (
      [
        ['destruir'],
      ],
      'συναπόλλυμι',
    ),
    'ελεπισεν': (
      [
        ['descascar'],
      ],
      'λεπίζω',
    ),
    'καταναλωσουσιν': (
      [
        ['consumir'],
      ],
      'καταναλίσκω',
    ),
    'φαλλουσ': (
      [
        ['Palu'],
      ],
      'Φαλλούς',
    ),
    'ορισμ': (
      [
        ['decreto'],
      ],
      'ὁρισμός',
    ),
    'ησχυνοντο': (
      [
        ['envergonhar'],
      ],
      'αἰσχύνω',
    ),
    'εστολισμενοι': (
      [
        ['vestido'],
      ],
      'στολίζω',
    ),
    'οργανων': (
      [
        ['instrumento'],
      ],
      'ὄργανον',
    ),
    'περιηργυρωμεναι': (
      [
        ['de prata'],
      ],
      'περιἀργυρόω',
    ),
    'νυκτωρ': (
      [
        ['de noite'],
      ],
      'νύκτωρ',
    ),
    'απαρτιαν': (
      [
        ['partida'],
      ],
      'ἀπαρτία',
    ),
    'διαφαυση': (
      [
        ['amanhecer'],
      ],
      'διαφαύσκω',
    ),
    'ομοεθνεισ': (
      [
        ['compatriota'],
      ],
      'ὁμοεθνής',
    ),
    'καθεσταμεν': (
      [
        ['designado'],
      ],
      'καθίστημι',
    ),
    'αδωνικαμ': (
      [
        ['Adonicão'],
      ],
      'Ἀδωνικάμ',
    ),
    'διασματι': (
      [
        ['trama'],
      ],
      'διάσμα',
    ),
    'θιμωνια': (
      [
        ['monte'],
      ],
      'θιμωνιά',
    ),
    'ιεμουηλ': (
      [
        ['Jemuel'],
      ],
      'Ἰεμουήλ',
    ),
    'διανενησμενου': (
      [
        ['torcido'],
      ],
      'διανέω',
    ),
    'εθισμον': (
      [
        ['costume'],
      ],
      'ἐθισμός',
    ),
    // Lote LXX sem significado (42)
    'προηγουμενοι': (
      [
        ['precedente'],
      ],
      'προηγούμενος',
    ),
    'εξιχνιασαι': (
      [
        ['rastrear'],
      ],
      'ἐξιχνιάζω',
    ),
    'αδελφιδου': (
      [
        ['amado'],
      ],
      'ἀδελφιδός',
    ),
    'υπατο': (
      [
        ['cônsul'],
      ],
      'ὕπατος',
    ),
    'αρνεσ': (
      [
        ['cordeiro'],
      ],
      'ἀρνίον',
    ),
    'ονομαστουσ': (
      [
        ['célebre'],
      ],
      'ὀνομαστός',
    ),
    'επισεσαγμενων': (
      [
        ['selado'],
      ],
      'ἐπισφραγίζω',
    ),
    'τοξευμ': (
      [
        ['flecha'],
      ],
      'τόξευμα',
    ),
    'σελμωνα': (
      [
        ['Salmona'],
      ],
      'Σελμωνά',
    ),
    'παρελευσομεθα': (
      [
        ['passar'],
      ],
      'παρέρχομαι',
    ),
    'τινων': (
      [
        ['algum'],
      ],
      'τὶς',
    ),
    'ηφανισμενη': (
      [
        ['desaparecido'],
      ],
      'ἀφανίζω',
    ),
    'εισελθωμεν': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'αρταξερξη': (
      [
        ['Artaxerxes'],
      ],
      'Ἀρταξέρξης',
    ),
    'μελχιηλ': (
      [
        ['Malquiel'],
      ],
      'Μελχιήλ',
    ),
    'προσθωμεν': (
      [
        ['acrescentar'],
      ],
      'προστίθημι',
    ),
    'ωσφρανθη': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'μετηγαγεν': (
      [
        ['mudar'],
      ],
      'μετάγω',
    ),
    'χωνευτων': (
      [
        ['fundição'],
      ],
      'χωνευτός',
    ),
    'ενετειλαντο': (
      [
        ['ordenar'],
      ],
      'ἐντέλλω',
    ),
    'προτειχισμα': (
      [
        ['muralha'],
      ],
      'προτείχισμα',
    ),
    'διαταξει': (
      [
        ['ordem'],
      ],
      'διάταξις',
    ),
    'μααλων': (
      [
        ['Malom'],
      ],
      'Μααλών',
    ),
    'αντελαβοντο': (
      [
        ['ajudar'],
      ],
      'ἀντιλαμβάνομαι',
    ),
    'ασεμωνα': (
      [
        ['Azmom'],
      ],
      'Ἀσεμωνά',
    ),
    'ευρωστωσ': (
      [
        ['vigorosamente'],
      ],
      'εὐρώστως',
    ),
    'λωματοσ': (
      [
        ['orla'],
      ],
      'λώμμα',
    ),
    'μορω': (
      [
        ['morte'],
      ],
      'μόρος',
    ),
    'πανυ': (
      [
        ['muito'],
      ],
      'πάνυ',
    ),
    'διφρου': (
      [
        ['assento'],
      ],
      'δίφρος',
    ),
    'καθησεται': (
      [
        ['sentar'],
      ],
      'κάθημαι',
    ),
    'οζιαν': (
      [
        ['Uzias'],
      ],
      'Ὀζίας',
    ),
    'μιαρωτατε': (
      [
        ['impuro'],
      ],
      'μιάρως',
    ),
    'διπλοιδα': (
      [
        ['manto'],
      ],
      'διπλοΐς',
    ),
    'κωδωνασ': (
      [
        ['sino'],
      ],
      'κώδων',
    ),
    'υειων': (
      [
        ['porco'],
      ],
      'ὕειος',
    ),
    'πεταλον': (
      [
        ['placa'],
      ],
      'πέταλον',
    ),
    'επισκευασαι': (
      [
        ['reparar'],
      ],
      'ἐπισκευάζω',
    ),
    'μαντεισ': (
      [
        ['vidente'],
      ],
      'μάντις',
    ),
    'ασκαλων': (
      [
        ['Asquelom'],
      ],
      'Ἀσκαλών',
    ),
    'αντιλιβανον': (
      [
        ['Antilíbano'],
      ],
      'Ἀντιλίβανος',
    ),
    'αβιηλ': (
      [
        ['Abiel'],
      ],
      'Ἀβιήλ',
    ),
    'γραμματοεισαγωγεισ': (
      [
        ['oficial'],
      ],
      'γραμματοεισαγωγεύς',
    ),
    'περισκελη': (
      [
        ['apertado'],
      ],
      'περισκελής',
    ),
    'κατορθοι': (
      [
        ['prosperar'],
      ],
      'κατορθόω',
    ),
    'αργοβ': (
      [
        ['Argobe'],
      ],
      'Ἀργόβ',
    ),
    'ελυμηνατο': (
      [
        ['destruir'],
      ],
      'λυμαίνομαι',
    ),
    'σανιρ': (
      [
        ['Senir'],
      ],
      'Σανίρ',
    ),
    'εναρκησεν': (
      [
        ['adormecer'],
      ],
      'ναρκάω',
    ),
    'λαγανον': (
      [
        ['bolo'],
      ],
      'λάγανον',
    ),
    'αχινοομ': (
      [
        ['Ainoã'],
      ],
      'Ἀχινοόμ',
    ),
    'φαρυγ': (
      [
        ['garganta'],
      ],
      'φάρυγξ',
    ),
    'παρεθετο': (
      [
        ['pôr'],
      ],
      'παρατίθημι',
    ),
    'αποστειλω': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'βραχεωσ': (
      [
        ['brevemente'],
      ],
      'βραχέως',
    ),
    'διπλοιδοσ': (
      [
        ['manto'],
      ],
      'διπλοΐς',
    ),
    'θυματων': (
      [
        ['oferta'],
      ],
      'θύμα',
    ),
    'κατεφυτευσασ': (
      [
        ['plantar'],
      ],
      'καταφυτεύω',
    ),
    'εξακολουθουμεν': (
      [
        ['seguir'],
      ],
      'ἐξακολουθέω',
    ),
    'υφαινοντων': (
      [
        ['tecer'],
      ],
      'ὑφαίνω',
    ),
    'καταλελειμμενοι': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'γολιαδ': (
      [
        ['Golias'],
      ],
      'Γολιάδ',
    ),
    'προσοχθισματι': (
      [
        ['abominação'],
      ],
      'προσόχθισμα',
    ),
    'αναγγειλη': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'ολουνται': (
      [
        ['perecer'],
      ],
      'ὄλλυμι',
    ),
    'ιδιθουν': (
      [
        ['Jedutum'],
      ],
      'Ἰδιθούν',
    ),
    'νομβα': (
      [
        ['Nobe'],
      ],
      'Νομβά',
    ),
    'ολκην': (
      [
        ['peso'],
      ],
      'ὁλκή',
    ),
    'δινασ': (
      [
        ['Diná'],
      ],
      'Δινά',
    ),
    'δασεοσ': (
      [
        ['espesso'],
      ],
      'δασύς',
    ),
    'φαδαια': (
      [
        ['Pedaías'],
      ],
      'Φαδαία',
    ),
    'γοδολια': (
      [
        ['Gedalias'],
      ],
      'Γοδολία',
    ),
    'γραφιδι': (
      [
        ['estilete'],
      ],
      'γραφίς',
    ),
    'εισελευσεσθε': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'ουρουντα': (
      [
        ['urinar'],
      ],
      'οὐρέω',
    ),
    'αγαθωσαι': (
      [
        ['beneficiar'],
      ],
      'ἀγαθόω',
    ),
    'οργανα': (
      [
        ['instrumento'],
      ],
      'ὄργανον',
    ),
    'σεμιραμωθ': (
      [
        ['Semiramote'],
      ],
      'Σεμιραμώθ',
    ),
    'ρησεισ': (
      [
        ['palavra'],
      ],
      'ῥῆσις',
    ),
    // Lote LXX sem significado (43)
    'νεμησονται': (
      [
        ['pastar'],
      ],
      'νέμω',
    ),
    'αναθεματιειτε': (
      [
        ['amaldiçoar'],
      ],
      'ἀναθεματίζω',
    ),
    'εισενεγκαι': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'σαμαρια': (
      [
        ['Samaria'],
      ],
      'Σαμάρεια',
    ),
    'διφρον': (
      [
        ['assento'],
      ],
      'δίφρος',
    ),
    'προσδεχθειημεν': (
      [
        ['aceitar'],
      ],
      'προσδέχομαι',
    ),
    'συντετριμμενη': (
      [
        ['contrito'],
      ],
      'συντρίβω',
    ),
    'επιφυλλιδα': (
      [
        ['rebusco'],
      ],
      'ἐπιφυλλίς',
    ),
    'αυλωνι': (
      [
        ['curral'],
      ],
      'αὐλών',
    ),
    'εξοδιασ': (
      [
        ['saída'],
      ],
      'ἔξοδος',
    ),
    'εσμικρυνθημεν': (
      [
        ['diminuir'],
      ],
      'σμικρύνω',
    ),
    'προστεθησονται': (
      [
        ['acrescentar'],
      ],
      'προστίθημι',
    ),
    'ρεσφα': (
      [
        ['Rispa'],
      ],
      'Ρεσφά',
    ),
    'επονηρευσατο': (
      [
        ['agir mal'],
      ],
      'πονηρεύομαι',
    ),
    'προσοισεισ': (
      [
        ['oferecer'],
      ],
      'προσφέρω',
    ),
    'συμποδισαντασ': (
      [
        ['amarrar'],
      ],
      'συμποδίζω',
    ),
    'επηρθη': (
      [
        ['levantar'],
      ],
      'ἐπαίρω',
    ),
    'ασμωθ': (
      [
        ['Azmavete'],
      ],
      'Ἀσμώθ',
    ),
    'καλυμματα': (
      [
        ['cobertura'],
      ],
      'κάλυμμα',
    ),
    'συγκλεισμου': (
      [
        ['cerco'],
      ],
      'συγκλεισμός',
    ),
    'αποστρεψεισ': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'πολυημεροσ': (
      [
        ['longevo'],
      ],
      'πολυήμερος',
    ),
    'οκτακοσια': (
      [
        ['oitocentos'],
      ],
      'ὀκτακόσιοι',
    ),
    'ορκισμου': (
      [
        ['juramento'],
      ],
      'ὁρκισμός',
    ),
    'ωνω': (
      [
        ['Ono'],
      ],
      'Ὠνώ',
    ),
    'επαρυστριδασ': (
      [
        ['caldeirão'],
      ],
      'ἐπαρυστρίς',
    ),
    'μοωχα': (
      [
        ['Maaca'],
      ],
      'Μοωχά',
    ),
    'κατορθωσει': (
      [
        ['prosperar'],
      ],
      'κατορθόω',
    ),
    'αννων': (
      [
        ['Hanum'],
      ],
      'Ἀννών',
    ),
    'λεωπετριαν': (
      [
        ['rocha'],
      ],
      'λεωπετρία',
    ),
    'χλοην': (
      [
        ['erva'],
      ],
      'χλόη',
    ),
    'ουριηλ': (
      [
        ['Uriel'],
      ],
      'Ουριήλ',
    ),
    'ιωαχ': (
      [
        ['Joá'],
      ],
      'Ἰωάχ',
    ),
    'ευπατορα': (
      [
        ['Eupátor'],
      ],
      'Εὐπάτωρ',
    ),
    'περιβολον': (
      [
        ['recinto'],
      ],
      'περίβολος',
    ),
    'ιεγλομ': (
      [
        ['Jeús'],
      ],
      'Ἰεγλώμ',
    ),
    'γαζαρων': (
      [
        ['Gazer'],
      ],
      'Γαζάρων',
    ),
    'χιμαρου': (
      [
        ['bode'],
      ],
      'χίμαρος',
    ),
    'εξομολογησισ': (
      [
        ['confissão'],
        ['ação de graças'],
      ],
      'ἐξομολόγησις',
    ),
    'βαουριμ': (
      [
        ['Baurim'],
      ],
      'Βαουρίμ',
    ),
    'οολιβα': (
      [
        ['Oolibá'],
      ],
      'Ὀολιβά',
    ),
    'προσετι': (
      [
        ['além disso'],
      ],
      'προσέτι',
    ),
    'εξηκοστου': (
      [
        ['sexagésimo'],
      ],
      'ἑξηκοστός',
    ),
    'καταβητω': (
      [
        ['descer'],
      ],
      'καταβαίνω',
    ),
    'γαμερ': (
      [
        ['Gômer'],
      ],
      'Γαμέρ',
    ),
    'ανεπαυσατο': (
      [
        ['descansar'],
      ],
      'ἀναπαύω',
    ),
    'ιαριβ': (
      [
        ['Jaribe'],
      ],
      'Ἰαρίβ',
    ),
    'εξαναλωσω': (
      [
        ['consumir'],
      ],
      'ἐξαναλόω',
    ),
    'επιβηση': (
      [
        ['subir'],
      ],
      'ἐπιβαίνω',
    ),
    'επολιορκουν': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'δελτοισ': (
      [
        ['tábua'],
      ],
      'δέλτος',
    ),
    'γεργεσαιων': (
      [
        ['girgaseu'],
      ],
      'Γεργεσαῖος',
    ),
    'ειρηνικωσ': (
      [
        ['pacificamente'],
      ],
      'εἰρηνικῶς',
    ),
    'ελεαναν': (
      [
        ['Elanã'],
      ],
      'Ἐλεανά',
    ),
    'εξηρθη': (
      [
        ['levantar'],
      ],
      'ἐξαίρω',
    ),
    'αμμαουσ': (
      [
        ['Emaús'],
      ],
      'Ἀμμαοῦς',
    ),
    'παχναι': (
      [
        ['geada'],
      ],
      'πάχνη',
    ),
    'πλατυσμον': (
      [
        ['largura'],
      ],
      'πλατυσμός',
    ),
    'καθαριοτητα': (
      [
        ['pureza'],
      ],
      'καθαριότης',
    ),
    'εντειλαι': (
      [
        ['ordenar'],
      ],
      'ἐντέλλω',
    ),
    'νηπιοτητοσ': (
      [
        ['infância'],
      ],
      'νηπιότης',
    ),
    'ιωυαν': (
      [
        ['Javã'],
      ],
      'Ἰωυάν',
    ),
    'πεφυραμενην': (
      [
        ['misturado'],
      ],
      'φυράω',
    ),
    'αποστελεισ': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'εκλεξαι': (
      [
        ['escolher'],
      ],
      'ἐκλέγομαι',
    ),
    'εραστων': (
      [
        ['amante'],
      ],
      'ἐραστής',
    ),
    'σωμανιτιν': (
      [
        ['sunamita'],
      ],
      'Σωμανῖτις',
    ),
    'αγγιθ': (
      [
        ['Hagite'],
      ],
      'Ἀγγίθ',
    ),
    'εργοδιωκται': (
      [
        ['feitor'],
      ],
      'ἐργοδιώκτης',
    ),
    'εκκλησιασον': (
      [
        ['convocar'],
      ],
      'ἐκκλησιάζω',
    ),
    'συμβουλιαν': (
      [
        ['conselho'],
      ],
      'συμβουλία',
    ),
    'νομιστεον': (
      [
        ['suposto'],
      ],
      'νομιστέος',
    ),
    'γιγαντα': (
      [
        ['gigante'],
      ],
      'γίγας',
    ),
    'εξεπορευομην': (
      [
        ['sair'],
      ],
      'ἐκπορεύομαι',
    ),
    'ελιβεμασ': (
      [
        ['Elifaz'],
      ],
      'Ἐλιβέμας',
    ),
    'ουδαμου': (
      [
        ['em parte alguma'],
      ],
      'οὐδαμοῦ',
    ),
    'βαιθλαεμ': (
      [
        ['Belém'],
      ],
      'Βαιθλαέμ',
    ),
    'μαρρων': (
      [
        ['Merom'],
      ],
      'Μαρρών',
    ),
    'νομαδων': (
      [
        ['nômade'],
      ],
      'νομάς',
    ),
    'μαρισα': (
      [
        ['Maressa'],
      ],
      'Μαρίσα',
    ),
    // Lote LXX sem significado (44)
    'ελεασα': (
      [
        ['Eleasá'],
      ],
      'Ἐλεασά',
    ),
    'συμοων': (
      [
        ['Sinrom'],
      ],
      'Συμοών',
    ),
    'καταιγιδι': (
      [
        ['tempestade'],
      ],
      'καταιγίς',
    ),
    'μαχατι': (
      [
        ['maacatita'],
      ],
      'Μαχατί',
    ),
    'εξομολογησασθε': (
      [
        ['confessar'],
        ['louvar'],
      ],
      'ἐξομολογέομαι',
    ),
    'μυσ': (
      [
        ['rato'],
      ],
      'μῦς',
    ),
    'εισηχθη': (
      [
        ['entrar'],
      ],
      'εἰσάγω',
    ),
    'κριοσ': (
      [
        ['carneiro'],
      ],
      'κριός',
    ),
    'πυρριζουσα': (
      [
        ['vermelho'],
      ],
      'πυρρίζω',
    ),
    'παρακειμενα': (
      [
        ['adjacente'],
      ],
      'παράκειμαι',
    ),
    'παλαιστησ': (
      [
        ['palmo'],
      ],
      'παλαιστή',
    ),
    'συγκλεισματα': (
      [
        ['fechadura'],
      ],
      'συγκλείσματα',
    ),
    'λοιπην': (
      [
        ['restante'],
      ],
      'λοιπός',
    ),
    'λοφιασ': (
      [
        ['encosta'],
      ],
      'λοφιάς',
    ),
    'θυρωματοσ': (
      [
        ['porta'],
      ],
      'θύρωμα',
    ),
    'βαιθαγλα': (
      [
        ['Bete-Hogla'],
      ],
      'Βαιθαγλά',
    ),
    'ελισα': (
      [
        ['Elisa'],
      ],
      'Ἐλισά',
    ),
    'βαιων': (
      [
        ['Boã'],
      ],
      'Βαιών',
    ),
    'λαλημα': (
      [
        ['provérbio'],
      ],
      'λάλημα',
    ),
    'κρυπτωσ': (
      [
        ['ocultamente'],
      ],
      'κρυπτῶς',
    ),
    'αδολεσχησω': (
      [
        ['meditar'],
      ],
      'ἀδολεσχέω',
    ),
    'ναφθω': (
      [
        ['Neftoa'],
      ],
      'Ναφθώ',
    ),
    'ασταρτη': (
      [
        ['Astarote'],
      ],
      'Ἀστάρτη',
    ),
    'ταφεθ': (
      [
        ['Tofete'],
      ],
      'Ταφέθ',
    ),
    'ασιρ': (
      [
        ['Assir'],
      ],
      'Ἀσίρ',
    ),
    'ρηγματα': (
      [
        ['brecha'],
      ],
      'ῥῆγμα',
    ),
    'χελκια': (
      [
        ['Hilquias'],
      ],
      'Χελκίας',
    ),
    'γεισοσ': (
      [
        ['cornija'],
      ],
      'γεῖσον',
    ),
    'συλλαβετε': (
      [
        ['prender'],
      ],
      'συλλαμβάνω',
    ),
    'θολμι': (
      [
        ['Talmai'],
      ],
      'Θολμί',
    ),
    'αχσαν': (
      [
        ['Acsa'],
      ],
      'Ἀχσάν',
    ),
    'υγιασει': (
      [
        ['curar'],
      ],
      'ὑγιάζω',
    ),
    'διελευσονται': (
      [
        ['passar'],
      ],
      'διέρχομαι',
    ),
    'μωχα': (
      [
        ['Maaca'],
      ],
      'Μωχά',
    ),
    'αυλακασ': (
      [
        ['sulco'],
      ],
      'αὖλαξ',
    ),
    'διαχειται': (
      [
        ['derramar'],
      ],
      'διαχέω',
    ),
    'αλωσονται': (
      [
        ['capturar'],
      ],
      'ἁλίσκομαι',
    ),
    'θεσβιτησ': (
      [
        ['tesbita'],
      ],
      'Θεσβίτης',
    ),
    'ραψακου': (
      [
        ['Rabsaqué'],
      ],
      'Ῥαψάκης',
    ),
    'καρμηλιον': (
      [
        ['Carmelo'],
      ],
      'Καρμήλιον',
    ),
    'ελη': (
      [
        ['pântano'],
      ],
      'ἕλος',
    ),
    'γαδηρα': (
      [
        ['Gedera'],
      ],
      'Γαδηρά',
    ),
    'κυπαρισσοσ': (
      [
        ['cipreste'],
      ],
      'κυπάρισσος',
    ),
    'ραψακην': (
      [
        ['Rabsaqué'],
      ],
      'Ῥαψάκης',
    ),
    'σχιδακασ': (
      [
        ['lasca'],
      ],
      'σχίδαξ',
    ),
    'περιρρανει': (
      [
        ['aspergir'],
      ],
      'περιρραίνω',
    ),
    'αναιρουμενοσ': (
      [
        ['matar'],
      ],
      'ἀναιρέω',
    ),
    'ναμεσσι': (
      [
        ['Ninsi'],
      ],
      'Ναμεσσί',
    ),
    'λεμνα': (
      [
        ['Libna'],
      ],
      'Λέμνα',
    ),
    'πενηται': (
      [
        ['trabalhar'],
      ],
      'πένομαι',
    ),
    'ραγων': (
      [
        ['Rages'],
      ],
      'Ῥάγες',
    ),
    'εξαλειφθητωσαν': (
      [
        ['exterminar'],
      ],
      'ἐξαλείφω',
    ),
    'απηραν': (
      [
        ['partir'],
      ],
      'ἀπαίρω',
    ),
    'επιβη': (
      [
        ['subir'],
      ],
      'ἐπιβαίνω',
    ),
    'θαγλαθφελλασαρ': (
      [
        ['Tiglate-Pileser'],
      ],
      'Θαγλαθφελλασάρ',
    ),
    'ιεμλα': (
      [
        ['Inlá'],
      ],
      'Ἰεμλά',
    ),
    'κυνομυια': (
      [
        ['mosca'],
      ],
      'κυνόμυια',
    ),
    'διεσκορπισασ': (
      [
        ['dispersar'],
      ],
      'διασκορπίζω',
    ),
    'λινην': (
      [
        ['linho'],
      ],
      'λινόη',
    ),
    'μυιαν': (
      [
        ['mosca'],
      ],
      'μυῖα',
    ),
    'μανη': (
      [
        ['Mene'],
      ],
      'μανή',
    ),
    'αναπηδησασ': (
      [
        ['saltar'],
      ],
      'ἀναπηδάω',
    ),
    'επιβηναι': (
      [
        ['subir'],
      ],
      'ἐπιβαίνω',
    ),
    'οψα': (
      [
        ['iguaria'],
      ],
      'ὄψον',
    ),
    'επτακαιδεκα': (
      [
        ['dezessete'],
      ],
      'ἑπτακαίδεκα',
    ),
    'ενεδεδυκει': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'ρεμμαν': (
      [
        ['Rimom'],
      ],
      'Ρεμμάν',
    ),
    'εισηνεχθη': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'ακροδρυων': (
      [
        ['fruto'],
      ],
      'ἀκρόδρυον',
    ),
    'εζωπυρησεν': (
      [
        ['reacender'],
      ],
      'ζωπυρέω',
    ),
    'συνεπατησεν': (
      [
        ['pisar'],
      ],
      'συμπατέω',
    ),
    'καθειλεσ': (
      [
        ['derrubar'],
      ],
      'καθαιρέω',
    ),
    // Lote LXX sem significado (45)
    'ωσ': (
      [
        ['como'],
      ],
      'ὡς',
    ),
    'παροικησει': (
      [
        ['habitar'],
      ],
      'παροικέω',
    ),
    'προσευξαι': (
      [
        ['orar'],
      ],
      'προσεύχομαι',
    ),
    'εδραι': (
      [
        ['Eder'],
      ],
      'Ἐδραί',
    ),
    'κιναιοσ': (
      [
        ['quenita'],
      ],
      'Κιναῖος',
    ),
    'ηρρωστει': (
      [
        ['adoecer'],
      ],
      'ἀρρωστέω',
    ),
    'διμετρον': (
      [
        ['dois côvados'],
      ],
      'δίμετρος',
    ),
    'λοβενα': (
      [
        ['Libna'],
      ],
      'Λοβενά',
    ),
    'εξακισχιλιουσ': (
      [
        ['seis mil'],
      ],
      'ἑξακισχίλιοι',
    ),
    'επιβατην': (
      [
        ['cavaleiro'],
      ],
      'ἐπιβάτης',
    ),
    'τιθηνοι': (
      [
        ['educador'],
      ],
      'τιθηνός',
    ),
    'καθησονται': (
      [
        ['sentar'],
      ],
      'κάθημαι',
    ),
    'αγαθωσ': (
      [
        ['bem'],
      ],
      'ἀγαθῶς',
    ),
    'λατομοισ': (
      [
        ['pedreiro'],
      ],
      'λατόμος',
    ),
    'λελεπρωμενοσ': (
      [
        ['leproso'],
      ],
      'λεπράω',
    ),
    'απωσασθαι': (
      [
        ['rejeitar'],
      ],
      'ἀπωθέω',
    ),
    'επιστρεψησ': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'περιεζωσαντο': (
      [
        ['cingir'],
      ],
      'περιζώννυμι',
    ),
    'κοιλαδων': (
      [
        ['vale'],
      ],
      'κοιλάς',
    ),
    'κατενυγη': (
      [
        ['compungir'],
      ],
      'κατανύσσω',
    ),
    'θεσβιτην': (
      [
        ['tesbita'],
      ],
      'Θεσβίτης',
    ),
    'απωκισθη': (
      [
        ['deportar'],
      ],
      'ἀποικίζω',
    ),
    'χρισεισ': (
      [
        ['ungir'],
      ],
      'χρίω',
    ),
    'αδραμελεχ': (
      [
        ['Adrameleque'],
      ],
      'Ἀδραμέλεχ',
    ),
    'θααλα': (
      [
        ['fosso'],
      ],
      'θααλά',
    ),
    'εξαναστησεται': (
      [
        ['levantar'],
      ],
      'ἐξαναστήσασθαι',
    ),
    'επιθετωσαν': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'αρφαδ': (
      [
        ['Arpade'],
      ],
      'Ἀρφάδ',
    ),
    'εξειλαντο': (
      [
        ['tirar'],
      ],
      'ἐξαιρέω',
    ),
    'επισυνηγαγεν': (
      [
        ['reunir'],
      ],
      'ἐπισυνάγω',
    ),
    'καψακησ': (
      [
        ['vasilha'],
      ],
      'καψάκης',
    ),
    'σομναν': (
      [
        ['Sebna'],
      ],
      'Σομνάν',
    ),
    'σεγουβ': (
      [
        ['Segube'],
      ],
      'Σεγούβ',
    ),
    'προσοχθισματων': (
      [
        ['abominação'],
      ],
      'προσόχθισμα',
    ),
    'γαζουβα': (
      [
        ['Azuba'],
      ],
      'Γαζούβα',
    ),
    'επονεσεν': (
      [
        ['doer'],
      ],
      'πονέω',
    ),
    'αλσει': (
      [
        ['bosque'],
      ],
      'ἄλσος',
    ),
    'κολλυρια': (
      [
        ['bolo'],
      ],
      'κολλύριον',
    ),
    'αρρωστιαν': (
      [
        ['doença'],
      ],
      'ἀρρωστία',
    ),
    'ενοικουντασ': (
      [
        ['habitante'],
      ],
      'ἐνοικέω',
    ),
    'δευτερωσεωσ': (
      [
        ['segunda lei'],
      ],
      'δευτέρωσις',
    ),
    'θεκεμινασ': (
      [
        ['Tafnes'],
      ],
      'Θεκεμινάς',
    ),
    'μολοχ': (
      [
        ['Moloque'],
      ],
      'Μόλοχ',
    ),
    'αμιταλ': (
      [
        ['Hamutal'],
      ],
      'Ἀμιτάλ',
    ),
    'απελεκητα': (
      [
        ['lavrado'],
      ],
      'ἀπελέκητος',
    ),
    'αθετηματα': (
      [
        ['transgressão'],
      ],
      'ἀθέτημα',
    ),
    'επιστρεψωσιν': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'ωμιαι': (
      [
        ['ombreira'],
      ],
      'ὠμία',
    ),
    'στιχοι': (
      [
        ['fileira'],
      ],
      'στίχος',
    ),
    'ιεζονιασ': (
      [
        ['Jezanias'],
      ],
      'Ἰεζονίας',
    ),
    'δαισων': (
      [
        ['Disom'],
      ],
      'Δαισών',
    ),
    'αρσων': (
      [
        ['Hezrom'],
      ],
      'Ἀρσών',
    ),
    'επιθεματι': (
      [
        ['cobertura'],
      ],
      'ἐπίθεμα',
    ),
    'απελεκητων': (
      [
        ['lavrado'],
      ],
      'ἀπελεκήτων',
    ),
    'διαπεπετασμενα': (
      [
        ['estendido'],
      ],
      'διαπετάννυμι',
    ),
    'σχεδιασ': (
      [
        ['jangada'],
      ],
      'σχεδία',
    ),
    'γαβερ': (
      [
        ['Geber'],
      ],
      'Γαβέρ',
    ),
    'αρσεισ': (
      [
        ['carga'],
      ],
      'ἄρσις',
    ),
    'επεμαρτυραμην': (
      [
        ['testificar'],
      ],
      'ἐπιμαρτυρέω',
    ),
    'νετωφαθι': (
      [
        ['netofatita'],
      ],
      'Νετωφαθί',
    ),
    'αθωωσησ': (
      [
        ['absolver'],
      ],
      'ἀθῳόω',
    ),
    'σωμανιτισ': (
      [
        ['sunamita'],
      ],
      'Σωμανῖτις',
    ),
    'γαρηβ': (
      [
        ['Garebe'],
      ],
      'Γαρήβ',
    ),
    'νετωφαθιτησ': (
      [
        ['netofatita'],
      ],
      'Νετωφαθίτης',
    ),
    'απορριφησονται': (
      [
        ['lançar'],
      ],
      'ἀπορρίπτω',
    ),
    'ελιθεναν': (
      [
        ['Elioenai'],
      ],
      'Ἐλιθενάν',
    ),
    'απογονοι': (
      [
        ['descendente'],
      ],
      'ἀπόγονος',
    ),
    'προσχωμα': (
      [
        ['monte'],
      ],
      'πρόσχωμα',
    ),
    'ιγαβησ': (
      [
        ['Jabes'],
      ],
      'Ἰγαβής',
    ),
    'χαμααμ': (
      [
        ['Quimã'],
      ],
      'Χαμαάμ',
    ),
    'γενοιντο': (
      [
        ['acontecer'],
      ],
      'γίνομαι',
    ),
    'εστηλωσεν': (
      [
        ['erigir'],
      ],
      'στηλόω',
    ),
    'μαναιμ': (
      [
        ['Maanaim'],
      ],
      'Μαναΐμ',
    ),
    'αραχι': (
      [
        ['arquita'],
      ],
      'Ἀραχί',
    ),
    'αβισου': (
      [
        ['Abisua'],
      ],
      'Ἀβισού',
    ),
    'βωκαι': (
      [
        ['Buqui'],
      ],
      'Βωκαί',
    ),
    'καταρωμενοσ': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'μαριηλ': (
      [
        ['Meraiote'],
      ],
      'Μαριήλ',
    ),
    'κολλυριδασ': (
      [
        ['bolo'],
      ],
      'κολλυρίς',
    ),
    'θααθ': (
      [
        ['Taate'],
      ],
      'Θαάθ',
    ),
    'διηγαγεν': (
      [
        ['conduzir'],
      ],
      'διάγω',
    ),
    'αμασι': (
      [
        ['Amasi'],
      ],
      'Ἀμασί',
    ),
    'αμασιου': (
      [
        ['Amasias'],
      ],
      'Ἀμασίου',
    ),
    'αμασαι': (
      [
        ['Amasai'],
      ],
      'Ἀμασαί',
    ),
    'σεμμηρ': (
      [
        ['Semir'],
      ],
      'Σεμμήρ',
    ),
    'ιεσια': (
      [
        ['Jesia'],
      ],
      'Ἰεσία',
    ),
    'ιαδιηλ': (
      [
        ['Jadiel'],
      ],
      'Ἰαδιήλ',
    ),
    'παρακαλουντασ': (
      [
        ['consolar'],
      ],
      'παρακαλέω',
    ),
    'χλιδωνασ': (
      [
        ['ornamento'],
      ],
      'χλιδών',
    ),
    // Lote LXX sem significado (46)
    'πεδιοισ': (
      [
        ['campo'],
      ],
      'πεδίον',
    ),
    'ναασσων': (
      [
        ['Naassom'],
      ],
      'Ναασσών',
    ),
    'τυμπανοισ': (
      [
        ['tamborim'],
      ],
      'τύμπανον',
    ),
    'ενετεινεν': (
      [
        ['estender'],
      ],
      'ἐντείνω',
    ),
    'ενετειναν': (
      [
        ['estender'],
      ],
      'ἐντείνω',
    ),
    'γηων': (
      [
        ['Giom'],
      ],
      'Γιών',
    ),
    'υπνωσεν': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'μετεθηκεν': (
      [
        ['transferir'],
      ],
      'μετατίθημι',
    ),
    'τριωροφα': (
      [
        ['três andares'],
      ],
      'τριώροφος',
    ),
    'κιτιοι': (
      [
        ['quitim'],
      ],
      'Κίτιοι',
    ),
    'κυνηγοσ': (
      [
        ['caçador'],
      ],
      'κυνηγός',
    ),
    'ροωβωθ': (
      [
        ['Reobote'],
      ],
      'Ῥοωβώθ',
    ),
    'χαλαχ': (
      [
        ['Calá'],
      ],
      'Χαλάχ',
    ),
    'αμαθι': (
      [
        ['Hamate'],
      ],
      'Ἀμάθ',
    ),
    'λουδ': (
      [
        ['Lude'],
      ],
      'Λούδ',
    ),
    'ιεκταν': (
      [
        ['Joctã'],
      ],
      'Ἰεκτάν',
    ),
    'σαραν': (
      [
        ['Sarai'],
      ],
      'Σαράν',
    ),
    'αργυρωνητοσ': (
      [
        ['comprado'],
      ],
      'ἀργυρώνητος',
    ),
    'αποθνησκεισ': (
      [
        ['morrer'],
      ],
      'ἀποθνῄσκω',
    ),
    'συνωκηκυια': (
      [
        ['coabitar'],
      ],
      'συνοικέω',
    ),
    'οχοζαθ': (
      [
        ['Auzate'],
      ],
      'Ὀχοζάθ',
    ),
    'νυμφαγωγοσ': (
      [
        ['amigo'],
      ],
      'νυμφαγωγός',
    ),
    'φικολ': (
      [
        ['Ficol'],
      ],
      'Φικώλ',
    ),
    'αρουραν': (
      [
        ['lavoura'],
      ],
      'ἄρουρα',
    ),
    'καμουηλ': (
      [
        ['Quemuel'],
      ],
      'Καμουήλ',
    ),
    'χεττουρασ': (
      [
        ['Quetura'],
      ],
      'Χεττούρας',
    ),
    'πυρρακησ': (
      [
        ['ruivo'],
      ],
      'πυρράκης',
    ),
    'φαιον': (
      [
        ['cinzento'],
      ],
      'φαιός',
    ),
    'αρνασιν': (
      [
        ['cordeiro'],
      ],
      'ἀρνίον',
    ),
    'ζελφασ': (
      [
        ['Zilpa'],
      ],
      'Ζελφᾶς',
    ),
    'ελιβεμα': (
      [
        ['Oolibama'],
      ],
      'Ἐλιβεμά',
    ),
    'ιεουσ': (
      [
        ['Jeús'],
      ],
      'Ἰεούς',
    ),
    'αδασ': (
      [
        ['Ada'],
      ],
      'Ἀδᾶς',
    ),
    'ωμαρ': (
      [
        ['Omar'],
      ],
      'Ὤμαρ',
    ),
    'σομε': (
      [
        ['Samá'],
      ],
      'Σομέ',
    ),
    'μοζε': (
      [
        ['Mizá'],
      ],
      'Μοζέ',
    ),
    'ρισων': (
      [
        ['Disã'],
      ],
      'Ῥισών',
    ),
    'ιεθραν': (
      [
        ['Jetete'],
      ],
      'Ἰεθράν',
    ),
    'δενναβα': (
      [
        ['Dinabá'],
      ],
      'Δένναβα',
    ),
    'στακτησ': (
      [
        ['resina'],
      ],
      'στακτή',
    ),
    'διηγησασθε': (
      [
        ['narrar'],
      ],
      'διηγήσασθε',
    ),
    'ασεννεθ': (
      [
        ['Asenate'],
      ],
      'Ἀσεννέθ',
    ),
    'διεφαυσεν': (
      [
        ['amanhecer'],
      ],
      'διαφαύσκω',
    ),
    'απεδοσθε': (
      [
        ['restituir'],
      ],
      'ἀποδίδωμι',
    ),
    'ιεμνα': (
      [
        ['Imná'],
      ],
      'Ἰεμνά',
    ),
    'βαρια': (
      [
        ['Beria'],
      ],
      'Βαρία',
    ),
    'νοεμαν': (
      [
        ['Naamã'],
      ],
      'Νοεμάν',
    ),
    'θινων': (
      [
        ['colina'],
      ],
      'θίν',
    ),
    'αεναων': (
      [
        ['perpétuo'],
      ],
      'ἀείναος',
    ),
    'υπελιποντο': (
      [
        ['restar'],
      ],
      'ὑπολείπω',
    ),
    'ανταποδω': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'μαιαι': (
      [
        ['parteira'],
      ],
      'μαῖα',
    ),
    'ελοσ': (
      [
        ['pântano'],
      ],
      'ἕλος',
    ),
    'κερκου': (
      [
        ['cauda'],
      ],
      'κέρκος',
    ),
    'πλινθον': (
      [
        ['tijolo'],
      ],
      'πλίνθος',
    ),
    'ναφεκ': (
      [
        ['Nefegue'],
      ],
      'Ναφέκ',
    ),
    'διωρυγασ': (
      [
        ['canal'],
      ],
      'διῶρυξ',
    ),
    'χωματι': (
      [
        ['entulho'],
      ],
      'χώμα',
    ),
    'αποτρεχετω': (
      [
        ['correr'],
      ],
      'ἀποτρέχω',
    ),
    'βεελσεπφων': (
      [
        ['Baal-Zefom'],
      ],
      'Βεελσεπφών',
    ),
    'τριστατασ': (
      [
        ['oficial'],
      ],
      'τριστάτης',
    ),
    'εξεληλυθοτων': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'εσαββατισεν': (
      [
        ['descansar'],
      ],
      'σαββατίζω',
    ),
    'εξαναστασ': (
      [
        ['levantar'],
      ],
      'ἐξανίστημι',
    ),
    'κατακαυμα': (
      [
        ['queimadura'],
      ],
      'κατάκαυμα',
    ),
    'μοσχαρια': (
      [
        ['novilho'],
      ],
      'μοσχάριον',
    ),
    'κεκλωσμενην': (
      [
        ['retorcido'],
      ],
      'κλώθω',
    ),
    'κρατηρεσ': (
      [
        ['tigela'],
      ],
      'κρατήρ',
    ),
    'σφαιρωτ': (
      [
        ['botão'],
      ],
      'σφαιρωτήρ',
    ),
    'δερριν': (
      [
        ['couro'],
      ],
      'δέρρις',
    ),
    'κρικοι': (
      [
        ['argola'],
      ],
      'κρίκος',
    ),
    'ψαλιδεσ': (
      [
        ['arco'],
      ],
      'ψαλίς',
    ),
    'επωμιδεσ': (
      [
        ['ombreira'],
      ],
      'ἐπωμίς',
    ),
    'λιγυριον': (
      [
        ['ligúrio'],
      ],
      'λιγύριον',
    ),
    'ονυχιον': (
      [
        ['ônix'],
      ],
      'ὀνύχιον',
    ),
    'συμπεπλεγμενουσ': (
      [
        ['entrelaçado'],
      ],
      'συμπλέκω',
    ),
    'ωαν': (
      [
        ['lã'],
      ],
      'ᾤα',
    ),
    'πεφυραμενησ': (
      [
        ['misturado'],
      ],
      'φυράω',
    ),
    'αλειμμα': (
      [
        ['unção'],
      ],
      'ἄλειμμα',
    ),
    'πεταλα': (
      [
        ['placa'],
      ],
      'πέταλον',
    ),
    'ευρεισ': (
      [
        ['largo'],
      ],
      'εὐρύς',
    ),
    'διωστηρασ': (
      [
        ['varal'],
      ],
      'διωστήρ',
    ),
    'σκεπασεισ': (
      [
        ['cobrir'],
      ],
      'σκεπάζω',
    ),
    'επιστοιβασουσιν': (
      [
        ['empilhar'],
      ],
      'ἐπιστοιβάζω',
    ),
    'χιμαιραν': (
      [
        ['cabra'],
      ],
      'χίμαιρα',
    ),
    'εξαγορευσει': (
      [
        ['confessar'],
      ],
      'ἐξαγορεύω',
    ),
    'βυρσαν': (
      [
        ['couro'],
      ],
      'βύρσα',
    ),
    // Lote LXX sem significado (47)
    'διχηλουν': (
      [
        ['fendido'],
      ],
      'διχηλής',
    ),
    'ονυχιζει': (
      [
        ['ter unhas'],
      ],
      'ὀνυχίζω',
    ),
    'διαχυσει': (
      [
        ['espalhar'],
      ],
      'διαχέω',
    ),
    'ξανθιζουσα': (
      [
        ['loiro'],
      ],
      'ξανθίζω',
    ),
    'αναφαλαντωματι': (
      [
        ['calvície'],
      ],
      'ἀναφάλαντος',
    ),
    'εμμονοσ': (
      [
        ['persistente'],
      ],
      'ἔμμονος',
    ),
    'κεκλωσμενον': (
      [
        ['retorcido'],
      ],
      'κλώθω',
    ),
    'ορνιθιου': (
      [
        ['passarinho'],
      ],
      'ὀρνίθιον',
    ),
    'προσκειμενοσ': (
      [
        ['residente'],
      ],
      'προσκείμενος',
    ),
    'εντομιδασ': (
      [
        ['incisão'],
      ],
      'ἐντομίς',
    ),
    'βεβηλωσει': (
      [
        ['profanar'],
      ],
      'βεβηλόω',
    ),
    'σαλωμιθ': (
      [
        ['Selomite'],
      ],
      'Σαλωμίθ',
    ),
    'σαββατιει': (
      [
        ['descansar'],
      ],
      'σαββατίζω',
    ),
    'συντιμησεωσ': (
      [
        ['avaliação'],
      ],
      'συντίμησις',
    ),
    'αβιχαιλ': (
      [
        ['Abiail'],
      ],
      'Ἀβιχαήλ',
    ),
    'επικαταρωμενον': (
      [
        ['amaldiçoado'],
      ],
      'ἐπικαταράομαι',
    ),
    'γνωσει': (
      [
        ['conhecer'],
      ],
      'γιγνώσκω',
    ),
    'ελδαδ': (
      [
        ['Eldade'],
      ],
      'Ἐλδάδ',
    ),
    'νεμομενοι': (
      [
        ['pastar'],
      ],
      'νέμω',
    ),
    'κλωσμα': (
      [
        ['fio'],
      ],
      'κλῶσμα',
    ),
    'επεσκεπται': (
      [
        ['visitar'],
      ],
      'ἐπισκέπτομαι',
    ),
    'εβαρυθυμησεν': (
      [
        ['afligir'],
      ],
      'βαρυθυμέω',
    ),
    'ενδοθεν': (
      [
        ['por dentro'],
      ],
      'ἔνδοθεν',
    ),
    'αφαγνισθη': (
      [
        ['purificar'],
      ],
      'ἁγνίζω',
    ),
    'κατεμεινεν': (
      [
        ['permanecer'],
      ],
      'καταμένω',
    ),
    'εγκαθηται': (
      [
        ['sentar'],
      ],
      'ἐγκάθημαι',
    ),
    'αρασαι': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'σαττιν': (
      [
        ['Sitim'],
      ],
      'Σαττίν',
    ),
    'εχθραινετε': (
      [
        ['odiar'],
      ],
      'ἐχθραίνω',
    ),
    'εχθραινουσιν': (
      [
        ['odiar'],
      ],
      'ἐχθραίνω',
    ),
    'ναμουηλ': (
      [
        ['Nemuel'],
      ],
      'Ναμουήλ',
    ),
    'ταναχ': (
      [
        ['Taanaque'],
      ],
      'Τανάχ',
    ),
    'σαμι': (
      [
        ['Suão'],
      ],
      'Σαμί',
    ),
    'ουρ': (
      [
        ['Ur'],
      ],
      'Οὐρ',
    ),
    'μολιβου': (
      [
        ['chumbo'],
      ],
      'μόλιβος',
    ),
    'αφειλον': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'ετεβαθα': (
      [
        ['Jotbatá'],
      ],
      'Ἐτεβαθά',
    ),
    'καταμετρησετε': (
      [
        ['medir'],
      ],
      'καταμετρέω',
    ),
    'ανιηλ': (
      [
        ['Haniel'],
      ],
      'Ἀνιήλ',
    ),
    'συγκυρουντα': (
      [
        ['coincidir'],
      ],
      'συγκυρέω',
    ),
    'φυγαδευτηρια': (
      [
        ['refúgio'],
      ],
      'φυγαδευτήριον',
    ),
    'γαυλων': (
      [
        ['Golã'],
      ],
      'Γαυλών',
    ),
    'μακροημερευσητε': (
      [
        ['viver muito'],
      ],
      'μακροημερεύω',
    ),
    'αφανιεισ': (
      [
        ['destruir'],
      ],
      'ἀφανίζω',
    ),
    'διοδουσ': (
      [
        ['saída'],
      ],
      'διόδους',
    ),
    'επιδεομενω': (
      [
        ['necessitado'],
      ],
      'ἐπιδέομαι',
    ),
    'εκτοκιεισ': (
      [
        ['emprestar'],
      ],
      'ἐκτοκίζω',
    ),
    'διαβαντεσ': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'οικησεισ': (
      [
        ['habitação'],
      ],
      'οἴκησις',
    ),
    'μακροτησ': (
      [
        ['longevidade'],
      ],
      'μακρότης',
    ),
    'κατακληρονομησεισ': (
      [
        ['herdar'],
      ],
      'κατακληρονομέω',
    ),
    'αγρωστιν': (
      [
        ['grama'],
      ],
      'ἄγρωστις',
    ),
    'ολεθρευων': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'κρηπιδα': (
      [
        ['fundamento'],
      ],
      'κρηπίς',
    ),
    'διαβασεωσ': (
      [
        ['travessia'],
      ],
      'διάβασις',
    ),
    'λοιποσ': (
      [
        ['restante'],
      ],
      'λοιπός',
    ),
    'εγγυθεν': (
      [
        ['perto'],
      ],
      'ἐγγύθεν',
    ),
    'εξακισ': (
      [
        ['seis vezes'],
      ],
      'ἑξάκις',
    ),
    'αλαλαγμω': (
      [
        ['grito'],
      ],
      'ἀλαλαγμός',
    ),
    'αυχενα': (
      [
        ['pescoço'],
      ],
      'αὐχήν',
    ),
    'διασεσωσμενοσ': (
      [
        ['salvo'],
      ],
      'διασώζω',
    ),
    'επολιορκησεν': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'χενερεθ': (
      [
        ['Quinerete'],
      ],
      'Χενερέθ',
    ),
    'μαγεδων': (
      [
        ['Megido'],
      ],
      'Μαγεδών',
    ),
    'ζανω': (
      [
        ['Zanoa'],
      ],
      'Ζανώ',
    ),
    'σωχω': (
      [
        ['Socó'],
      ],
      'Σωχώ',
    ),
    'αδασα': (
      [
        ['Hadasa'],
      ],
      'Ἀδασά',
    ),
    'βηθδαγων': (
      [
        ['Bete-Dagom'],
      ],
      'Βηθδαγών',
    ),
    'κατοικουντι': (
      [
        ['habitante'],
      ],
      'κατοικέω',
    ),
    'επλημμελησατε': (
      [
        ['transgredir'],
      ],
      'πλημμελέω',
    ),
    'χεττιιμ': (
      [
        ['heteu'],
      ],
      'Χεττιίμ',
    ),
    'χουσαρσαθωμ': (
      [
        ['Cusã-Risataim'],
      ],
      'Χουσαρσαθώμ',
    ),
    'ησυχη': (
      [
        ['sossegadamente'],
      ],
      'ἡσυχῇ',
    ),
    'σκηπτρω': (
      [
        ['cetro'],
      ],
      'σκῆπτρον',
    ),
    'καταρασασθε': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'εξεζητουν': (
      [
        ['buscar'],
      ],
      'ἐκζητέω',
    ),
    'παρεμβεβληκεισαν': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'μααλλων': (
      [
        ['Milo'],
      ],
      'Μααλλών',
    ),
    'αφεισα': (
      [
        ['deixar'],
      ],
      'ἀφίημι',
    ),
    'σελμων': (
      [
        ['Salmom'],
      ],
      'Σελμών',
    ),
    // Lote LXX sem significado (48)
    // Lote LXX sem significado (49)
    'συνθημα': (
      [
        ['senha'],
      ],
      'σύνθημα',
    ),
    'γηρσωμ': (
      [
        ['Gérsom'],
      ],
      'Γηρσώμ',
    ),
    'χελαιων': (
      [
        ['Quiliom'],
      ],
      'Χελαιών',
    ),
    'φεννανα': (
      [
        ['Penina'],
      ],
      'Φεννάνα',
    ),
    'επεγερω': (
      [
        ['despertar'],
      ],
      'ἐπεγείρω',
    ),
    'εξελθετω': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'γεθθαιοι': (
      [
        ['geteu'],
      ],
      'Γεθθαῖος',
    ),
    'ωμιαν': (
      [
        ['ombro'],
      ],
      'ὠμία',
    ),
    'εκλελοιπασιν': (
      [
        ['acabar'],
      ],
      'ἐκλείπω',
    ),
    'εδεσματων': (
      [
        ['iguaria'],
      ],
      'ἔδεσμα',
    ),
    'παρηγαγεν': (
      [
        ['passar'],
      ],
      'παράγω',
    ),
    'κρυβη': (
      [
        ['escondido'],
      ],
      'κρυβῇ',
    ),
    'σχιζα': (
      [
        ['flecha'],
      ],
      'σχίζα',
    ),
    'εξαπεσταλκεν': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'σχιζασ': (
      [
        ['flecha'],
      ],
      'σχίζα',
    ),
    'ζιφαιοι': (
      [
        ['zifeu'],
      ],
      'Ζιφαῖος',
    ),
    'εχελα': (
      [
        ['Haquilá'],
      ],
      'Ἐχελά',
    ),
    'εγγαδδι': (
      [
        ['En-Gedi'],
      ],
      'Ἐγγαδδί',
    ),
    'ενετειλαμεθα': (
      [
        ['ordenar'],
      ],
      'ἐντέλλω',
    ),
    'παλαθασ': (
      [
        ['bolo de figo'],
      ],
      'παλάθη',
    ),
    'εναπεθανεν': (
      [
        ['morrer'],
      ],
      'ἐναποθνῄσκω',
    ),
    'αχινααμ': (
      [
        ['Ainoã'],
      ],
      'Ἀχιναάμ',
    ),
    'ιεζραηλιτισ': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλῖτις',
    ),
    'καρμηλιου': (
      [
        ['carmelita'],
      ],
      'Καρμήλιος',
    ),
    'αενδωρ': (
      [
        ['En-Dor'],
      ],
      'Ἀενδώρ',
    ),
    'εωσφορου': (
      [
        ['estrela da manhã'],
      ],
      'ἑωσφόρος',
    ),
    'κατεπηξαν': (
      [
        ['fixar'],
      ],
      'καταπήγνυμι',
    ),
    'απαγγελλοντι': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'ψοαν': (
      [
        ['estômago'],
      ],
      'ψόα',
    ),
    'ρεκχα': (
      [
        ['Recabe'],
      ],
      'Ῥεκχά',
    ),
    'σωβαβ': (
      [
        ['Sobabe'],
      ],
      'Σωβάβ',
    ),
    'τιτανων': (
      [
        ['titã'],
      ],
      'τιτάν',
    ),
    'κλαυθμωνοσ': (
      [
        ['choro'],
      ],
      'κλαυθμών',
    ),
    'γαζηρα': (
      [
        ['Gezer'],
      ],
      'Γαζηρά',
    ),
    'ανωρθωμενοσ': (
      [
        ['estabelecido'],
      ],
      'ἀνορθόω',
    ),
    'τριστατησ': (
      [
        ['capitão'],
      ],
      'τριστάτης',
    ),
    'αναγγειλωμεν': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'χωθαρ': (
      [
        ['capitel'],
      ],
      'χωθαρ',
    ),
    'σεμαα': (
      [
        ['Sema'],
      ],
      'Σεμαά',
    ),
    'βεριγα': (
      [
        ['Berias'],
      ],
      'Βεριγά',
    ),
    'ιαφαλητ': (
      [
        ['Jaflete'],
      ],
      'Ἰαφαλήτ',
    ),
    'λοδ': (
      [
        ['Lode'],
      ],
      'Λώδ',
    ),
    'ζαβαδια': (
      [
        ['Zebadias'],
      ],
      'Ζαβαδία',
    ),
    'αβαδων': (
      [
        ['Abdom'],
      ],
      'Ἀβαδών',
    ),
    'μελχισουε': (
      [
        ['Malquisua'],
      ],
      'Μελχισουέ',
    ),
    'μανθανιασ': (
      [
        ['Matanias'],
      ],
      'Μανθανίας',
    ),
    'ηλκανα': (
      [
        ['Elcana'],
      ],
      'Ἐλκανά',
    ),
    'νετωφατι': (
      [
        ['netofatita'],
      ],
      'Νετωφαθί',
    ),
    'κωρη': (
      [
        ['Coré'],
      ],
      'Κωρή',
    ),
    'σοβοχαι': (
      [
        ['Sibecai'],
      ],
      'Σοβοχαί',
    ),
    'αραρι': (
      [
        ['hararita'],
      ],
      'Ἀραρί',
    ),
    'πολεμικοισ': (
      [
        ['de guerra'],
      ],
      'πολεμικός',
    ),
    'ψαλτωδουσ': (
      [
        ['cantor'],
      ],
      'ψαλτῳδός',
    ),
    'κισαιου': (
      [
        ['Quis'],
      ],
      'Κίς',
    ),
    'χωνενιασ': (
      [
        ['Quenanias'],
      ],
      'Χωνενίας',
    ),
    'υπομνηματογραφοσ': (
      [
        ['cronista'],
      ],
      'ὑπομνηματογράφος',
    ),
    'σωβα': (
      [
        ['Soba'],
      ],
      'Σωβά',
    ),
    'θυρωματων': (
      [
        ['porta'],
      ],
      'θύρωμα',
    ),
    'ζιζα': (
      [
        ['Ziza'],
      ],
      'Ζιζα',
    ),
    'ρααβια': (
      [
        ['Reabias'],
      ],
      'Ῥααβία',
    ),
    'ισια': (
      [
        ['Issias'],
      ],
      'Ἰσία',
    ),
    'λαδαν': (
      [
        ['Ladã'],
      ],
      'Λαδάν',
    ),
    'γηρσωνι': (
      [
        ['gersonita'],
      ],
      'Γηρσωνίτης',
    ),
    'ζαβδιασ': (
      [
        ['Zebadias'],
      ],
      'Ζαβδίας',
    ),
    'υπεταγησαν': (
      [
        ['sujeitar'],
      ],
      'ὑποτάσσω',
    ),
    'χωθαρεθ': (
      [
        ['capitel'],
      ],
      'χωθαρεθ',
    ),
    'παραθεσεισ': (
      [
        ['estoque'],
      ],
      'παράθεσις',
    ),
    'εκφοραν': (
      [
        ['fogueira'],
      ],
      'ἐκφορά',
    ),
    'αυλωνα': (
      [
        ['vale'],
      ],
      'αὐλών',
    ),
    'οφλα': (
      [
        ['Ofel'],
      ],
      'Ὀφλά',
    ),
    'δρυμοισ': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'εξιλασαντο': (
      [
        ['expiar'],
      ],
      'ἐξιλάσκομαι',
    ),
    'κατωρθωθη': (
      [
        ['preparado'],
      ],
      'κατορθόω',
    ),
    'απηρξαντο': (
      [
        ['dar'],
      ],
      'ἀπάρχομαι',
    ),
    'κατωρθωσεν': (
      [
        ['restaurar'],
      ],
      'κατορθόω',
    ),
    'ηψησαν': (
      [
        ['cozer'],
      ],
      'ἅπτω',
    ),
    'ιεροψαλται': (
      [
        ['cantor santo'],
      ],
      'ἱεροψάλτης',
    ),
    'παρεδοθησαν': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'ανηνεχθη': (
      [
        ['levar'],
      ],
      'ἀναφέρω',
    ),
    'υπογεγραμμενην': (
      [
        ['escrito'],
      ],
      'ὑπογράφω',
    ),
    'υπογεγραμμενα': (
      [
        ['escrito'],
      ],
      'ὑπογράφω',
    ),
    'επεταξα': (
      [
        ['ordenar'],
      ],
      'ἐπιτάσσω',
    ),
    'αναζευξαντεσ': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    // Lote LXX sem significado (50)
    'σαραιου': (
      [
        ['Seraías'],
      ],
      'Σαραίας',
    ),
    'νεεμιου': (
      [
        ['Neemias'],
      ],
      'Νεεμίας',
    ),
    'ιεροδουλοι': (
      [
        ['servo do templo'],
      ],
      'ἱερόδουλος',
    ),
    'ταβαωθ': (
      [
        ['Tabaote'],
      ],
      'Ταβαώθ',
    ),
    'ιαιρου': (
      [
        ['Jair'],
      ],
      'Ἰαΐρ',
    ),
    'ασανα': (
      [
        ['Hassenaá'],
      ],
      'Ἀσενά',
    ),
    'βασαλωθ': (
      [
        ['Bazlute'],
      ],
      'Βασαλώθ',
    ),
    'σισιννησ': (
      [
        ['Sisinês'],
      ],
      'Σισίννης',
    ),
    'σαθραβουζανησ': (
      [
        ['Satrabuzanes'],
      ],
      'Σαθραβουζάνης',
    ),
    'ζαθουα': (
      [
        ['Zatu'],
      ],
      'Ζαθούα',
    ),
    'φασσουρ': (
      [
        ['Pasur'],
      ],
      'Φασσούρ',
    ),
    'βααλταμ': (
      [
        ['chanceler'],
      ],
      'βααλταμ',
    ),
    'ανυψωσαν': (
      [
        ['levantar'],
      ],
      'ἀνυψόω',
    ),
    'θανθαναι': (
      [
        ['Tatenai'],
      ],
      'Θανθαναί',
    ),
    'θυσιαζουσιν': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'ατουσ': (
      [
        ['Hatus'],
      ],
      'Ἅτους',
    ),
    'ιωαριβ': (
      [
        ['Joiaribe'],
      ],
      'Ἰωαρίβ',
    ),
    'ησαμ': (
      [
        ['Hasum'],
      ],
      'Ἡσάμ',
    ),
    'αναστωμεν': (
      [
        ['levantar'],
      ],
      'ἀνίστημι',
    ),
    'γησαμ': (
      [
        ['Gesém'],
      ],
      'Γησάμ',
    ),
    'ανανεηλ': (
      [
        ['Hananel'],
      ],
      'Ἀνανεήλ',
    ),
    'ακωσ': (
      [
        ['Hacoz'],
      ],
      'Ἀκώς',
    ),
    'βηθελισουβ': (
      [
        ['casa de Eliasibe'],
      ],
      'Βηθελισούβ',
    ),
    'λεξιν': (
      [
        ['língua'],
      ],
      'λέξις',
    ),
    'ενεφανισεν': (
      [
        ['informar'],
      ],
      'ἐμφανίζω',
    ),
    'προστεταχαμεν': (
      [
        ['ordenar'],
      ],
      'προτάσσω',
    ),
    'βιαιωσ': (
      [
        ['violentamente'],
      ],
      'βιαίως',
    ),
    'αντιγραφα': (
      [
        ['cópia'],
      ],
      'ἀντίγραφον',
    ),
    'αφελεσθαι': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'αχραθαιον': (
      [
        ['Hataque'],
      ],
      'Ἀχραθαῖος',
    ),
    'διαθεσει': (
      [
        ['disposição'],
      ],
      'διάθεσις',
    ),
    'εκβατανων': (
      [
        ['Ecbátana'],
      ],
      'Ἐκβάτανα',
    ),
    'ολοφερνην': (
      [
        ['Holofernes'],
      ],
      'Ὀλοφέρνης',
    ),
    'διοδοισ': (
      [
        ['passagem'],
      ],
      'δίοδος',
    ),
    'ονομαστη': (
      [
        ['famosa'],
      ],
      'ὀνομαστός',
    ),
    'εθυσιαζον': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'ελεφασιν': (
      [
        ['elefante'],
      ],
      'ἐλέφας',
    ),
    'αγιασματι': (
      [
        ['santuário'],
      ],
      'ἁγίασμα',
    ),
    'θυσιαζοντεσ': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'εταχυναν': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'καταπατουμενον': (
      [
        ['pisado'],
      ],
      'καταπατέω',
    ),
    'ενεφανιζεν': (
      [
        ['manifestar'],
      ],
      'ἐμφανίζω',
    ),
    'απεταξεν': (
      [
        ['destacar'],
      ],
      'ἀποτάσσω',
    ),
    'ιωσηπον': (
      [
        ['José'],
      ],
      'Ἰωσήπ',
    ),
    'τεμενοσ': (
      [
        ['templo'],
      ],
      'τέμενος',
    ),
    'ιαμνειαν': (
      [
        ['Jâmnia'],
      ],
      'Ἰάμνεια',
    ),
    'υπερηφανωσ': (
      [
        ['arrogantemente'],
      ],
      'ὑπερηφάνως',
    ),
    'συμμαχοισ': (
      [
        ['aliado'],
      ],
      'σύμμαχος',
    ),
    'αφεματα': (
      [
        ['remissão'],
      ],
      'ἀφέμημα',
    ),
    'σπαρτιαταισ': (
      [
        ['espartano'],
      ],
      'Σπαρτιάτης',
    ),
    'ενεδυσαντο': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'πρεσβευται': (
      [
        ['enviado'],
      ],
      'πρεσβευτής',
    ),
    'κενδεβαιοσ': (
      [
        ['Cendebeu'],
      ],
      'Κενδεβαῖος',
    ),
    'αθεσιαν': (
      [
        ['infidelidade'],
      ],
      'ἀθεσία',
    ),
    'ανυποστατοσ': (
      [
        ['irresistível'],
      ],
      'ἀνυπόστατος',
    ),
    'αγαλματα': (
      [
        ['imagem'],
      ],
      'ἄγαλμα',
    ),
    'ονιου': (
      [
        ['Ônias'],
      ],
      'Ὀνίας',
    ),
    'προχειρισαμενοσ': (
      [
        ['escolher'],
      ],
      'προχειρίζομαι',
    ),
    'υποδειξαντοσ': (
      [
        ['mostrar'],
      ],
      'ὑποδείκνυμι',
    ),
    'προειρημενον': (
      [
        ['mencionado'],
      ],
      'προλέγω',
    ),
    'συνορων': (
      [
        ['ver'],
      ],
      'συνοράω',
    ),
    'μεταλλαξαντοσ': (
      [
        ['mudar'],
      ],
      'μεταλλάσσω',
    ),
    'χειρωσασθαι': (
      [
        ['matar'],
      ],
      'χειρόω',
    ),
    'ελαττουσ': (
      [
        ['menor'],
      ],
      'ἐλάσσων',
    ),
    'αφειδωσ': (
      [
        ['sem piedade'],
      ],
      'ἀφειδῶς',
    ),
    'εβδομαδα': (
      [
        ['semana'],
      ],
      'ἑβδομάς',
    ),
    'υειον': (
      [
        ['de porco'],
      ],
      'ὕειος',
    ),
    'αυθαιρετωσ': (
      [
        ['voluntariamente'],
      ],
      'αὐθαιρέτως',
    ),
    'φιλοστοργιαν': (
      [
        ['afeição'],
      ],
      'φιλοστοργία',
    ),
    'εκθυμοσ': (
      [
        ['furioso'],
      ],
      'ἔκθυμος',
    ),
    'ισοπεδον': (
      [
        ['arrasado'],
      ],
      'ἰσόπεδος',
    ),
    'δισμυριων': (
      [
        ['vinte mil'],
      ],
      'δύο μυριάδες',
    ),
    'δυσσεβουσ': (
      [
        ['ímpio'],
      ],
      'δυσσεβής',
    ),
    'προηγουμενοσ': (
      [
        ['precedente'],
      ],
      'προηγούμενος',
    ),
    'ξανθικου': (
      [
        ['Xântico'],
      ],
      'Ξανθικός',
    ),
    'απηει': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'ωμοτητα': (
      [
        ['crueldade'],
      ],
      'ὠμότης',
    ),
    'δοσιθεοσ': (
      [
        ['Dositeu'],
      ],
      'Δοσίθεος',
    ),
    'ελεφαντων': (
      [
        ['elefante'],
      ],
      'ἐλέφας',
    ),
    'θαρραλεωσ': (
      [
        ['corajosamente'],
      ],
      'θαρραλέως',
    ),
    'επηγγειλω': (
      [
        ['prometer'],
      ],
      'ἐπαγγέλλω',
    ),
    'μορου': (
      [
        ['morte'],
      ],
      'μόρος',
    ),
    'περιχαρεισ': (
      [
        ['alegre'],
      ],
      'περιχαρής',
    ),
    'παραβεβηκοτασ': (
      [
        ['transgressor'],
      ],
      'παραβαίνω',
    ),
    'αυτοδεσποτοσ': (
      [
        ['senhor de si'],
      ],
      'αὐτοδεσπότης',
    ),
    'εκατερον': (
      [
        ['cada um'],
      ],
      'ἑκάτερος',
    ),
    'μεγαλοφρων': (
      [
        ['altivo'],
      ],
      'μεγαλόφρων',
    ),
    'πολιορκουμενη': (
      [
        ['sitiada'],
      ],
      'πολιορκέω',
    ),
    'στρεβλασ': (
      [
        ['tormento'],
      ],
      'στρέβλη',
    ),
    'οργανω': (
      [
        ['instrumento'],
      ],
      'ὄργανον',
    ),
    // Lote LXX sem significado (51)
    'μετελευσεται': (
      [
        ['alcançar'],
      ],
      'μεταέρχομαι',
    ),
    'φιλτρα': (
      [
        ['afeto'],
      ],
      'φίλτρον',
    ),
    'φιλοτεκνιαν': (
      [
        ['amor materno'],
      ],
      'φιλοτεκνία',
    ),
    'εθαυμαστωσεν': (
      [
        ['admirar'],
      ],
      'θαυμάζω',
    ),
    'πονηρευομενοσ': (
      [
        ['malfeitor'],
      ],
      'πονηρεύομαι',
    ),
    'διαβουλιοισ': (
      [
        ['conselho'],
      ],
      'διαβούλιον',
    ),
    'αθωοισ': (
      [
        ['inocente'],
      ],
      'ἀθῷος',
    ),
    'μονοκερωτων': (
      [
        ['unicórnio'],
      ],
      'μονόκερως',
    ),
    'ανομουντεσ': (
      [
        ['transgressor'],
      ],
      'ἀνομέω',
    ),
    'αλαλαγμου': (
      [
        ['júbilo'],
      ],
      'ἀλαλαγμός',
    ),
    'δεκαχορδω': (
      [
        ['de dez cordas'],
      ],
      'δέκαχορδος',
    ),
    'υποσκελισθησεται': (
      [
        ['escorregar'],
      ],
      'ὑποσκελίζω',
    ),
    'υπερυψουμενον': (
      [
        ['exaltado'],
      ],
      'ὑπερυψόω',
    ),
    'συνταρασσεισ': (
      [
        ['agitar'],
      ],
      'συνταράσσω',
    ),
    'εμφανωσ': (
      [
        ['abertamente'],
      ],
      'ἐμφανῶς',
    ),
    'απαξει': (
      [
        ['levar'],
      ],
      'ἀπάγω',
    ),
    'αβατω': (
      [
        ['impassável'],
      ],
      'ἄβατος',
    ),
    'ηδολεσχουν': (
      [
        ['meditar'],
      ],
      'ἀδολεσχέω',
    ),
    'σταγονεσ': (
      [
        ['gota'],
      ],
      'σταγών',
    ),
    'ισωθησεται': (
      [
        ['comparar'],
      ],
      'ἰσόω',
    ),
    'παρακληθητι': (
      [
        ['consolar'],
      ],
      'παρακαλέω',
    ),
    'κοιτασθησονται': (
      [
        ['deitar-se'],
      ],
      'κοιτάζω',
    ),
    'ημυναμην': (
      [
        ['defender'],
      ],
      'ἀμύνω',
    ),
    'εμακρυνθη': (
      [
        ['afastar'],
      ],
      'μακρύνω',
    ),
    'καθιουνται': (
      [
        ['assentar-se'],
      ],
      'καθίζω',
    ),
    'καταβαλεισ': (
      [
        ['derrubar'],
      ],
      'καταβάλλω',
    ),
    'γλωσσωδησ': (
      [
        ['falador'],
      ],
      'γλωσσώδης',
    ),
    'παριδησ': (
      [
        ['negligenciar'],
      ],
      'παροράω',
    ),
    'εγγυηση': (
      [
        ['servir de fiador'],
      ],
      'ἐγγυάω',
    ),
    'εξαπινησ': (
      [
        ['de repente'],
      ],
      'ἐξαπίνης',
    ),
    'ανδρειων': (
      [
        ['diligente'],
      ],
      'ἀνδρεῖος',
    ),
    'σκολιαζων': (
      [
        ['perverso'],
      ],
      'σκολιάζω',
    ),
    'ομφαξ': (
      [
        ['uva verde'],
      ],
      'ὄμφαξ',
    ),
    'ολλυται': (
      [
        ['perecer'],
      ],
      'ὄλλυμι',
    ),
    'διγλωσσοσ': (
      [
        ['de língua dupla'],
      ],
      'δίγλωσσος',
    ),
    'αωροι': (
      [
        ['prematuro'],
      ],
      'ἄωρος',
    ),
    'πλανησει': (
      [
        ['erro'],
      ],
      'πλάνησις',
    ),
    'υφισταται': (
      [
        ['suportar'],
      ],
      'ὑφίστημι',
    ),
    'ακαρδιοσ': (
      [
        ['insensato'],
      ],
      'ἀκάρδιος',
    ),
    'εγγυωμενοσ': (
      [
        ['fiador'],
      ],
      'ἐγγυάω',
    ),
    'καταπτησσει': (
      [
        ['tremer'],
      ],
      'καταπτήσσω',
    ),
    'νεβρω': (
      [
        ['cervo novo'],
      ],
      'νεβρός',
    ),
    'ηνθησεν': (
      [
        ['florescer'],
      ],
      'ἀνθέω',
    ),
    'ξιφεσιν': (
      [
        ['espada'],
      ],
      'ξίφος',
    ),
    'σθενοσ': (
      [
        ['força'],
      ],
      'σθένος',
    ),
    'χαλκειαι': (
      [
        ['de bronze'],
      ],
      'χαλκεῖος',
    ),
    'μιναιοσ': (
      [
        ['naamatita'],
      ],
      'Μιναῖος',
    ),
    'εωσφοροσ': (
      [
        ['estrela da manhã'],
      ],
      'ἑωσφόρος',
    ),
    'χωματοσ': (
      [
        ['pó'],
      ],
      'χῶμα',
    ),
    'συγκεκαυται': (
      [
        ['queimar'],
      ],
      'συκκαίομαι',
    ),
    'αμφιασιν': (
      [
        ['veste'],
      ],
      'ἀμφίασις',
    ),
    'γυρον': (
      [
        ['círculo'],
      ],
      'γῦρος',
    ),
    'συγκλεισμον': (
      [
        ['encerramento'],
      ],
      'συγκλεισμός',
    ),
    'εξιχνιασεν': (
      [
        ['esquadrinhar'],
      ],
      'ἐξιχνιάζω',
    ),
    'μεμψιν': (
      [
        ['queixa'],
      ],
      'μέμψις',
    ),
    'μαλαγμα': (
      [
        ['emplastro'],
      ],
      'μάλαγμα',
    ),
    'κρυφαιοισ': (
      [
        ['escondido'],
      ],
      'κρυφαῖος',
    ),
    'σκεπασθησεται': (
      [
        ['proteger'],
      ],
      'σκεπάζω',
    ),
    'ωλισθησεν': (
      [
        ['escorregar'],
      ],
      'ὀλισθάω',
    ),
    'παρελκυσησ': (
      [
        ['adiar'],
      ],
      'παρελκύω',
    ),
    'εμπιστευσησ': (
      [
        ['confiar'],
      ],
      'ἐμπιστεύω',
    ),
    'εμπεσησ': (
      [
        ['cair'],
      ],
      'ἐμπίπτω',
    ),
    'ενδελεχιζε': (
      [
        ['perseverar'],
      ],
      'ἐνδελεχίζω',
    ),
    'εξιλασμοσ': (
      [
        ['expiação'],
      ],
      'ἐξιλασμός',
    ),
    'υπερβησεται': (
      [
        ['ultrapassar'],
      ],
      'ὑπερβαίνω',
    ),
    'λυσιτελησει': (
      [
        ['aproveitar'],
      ],
      'λυσιτελέω',
    ),
    'διηγουμενοσ': (
      [
        ['contar'],
      ],
      'διηγέομαι',
    ),
    'ανυψωθην': (
      [
        ['exaltar'],
      ],
      'ἀνυψόω',
    ),
    'εδεσμασιν': (
      [
        ['iguaria'],
      ],
      'ἔδεσμα',
    ),
    'εξαρη': (
      [
        ['remover'],
      ],
      'ἐξαίρω',
    ),
    'απερριφη': (
      [
        ['rejeitar'],
      ],
      'ἀπορρίπτω',
    ),
    'πλανησεωσ': (
      [
        ['erro'],
      ],
      'πλάνησις',
    ),
    'αγρωστισ': (
      [
        ['erva'],
      ],
      'ἄγρωστις',
    ),
    'υποστη': (
      [
        ['suportar'],
      ],
      'ὑφίστημι',
    ),
    'ιξευτου': (
      [
        ['laço'],
      ],
      'ἰξευτής',
    ),
    'βασανιτιδοσ': (
      [
        ['de Basã'],
      ],
      'Βασανῖτις',
    ),
    'απωσμαι': (
      [
        ['rejeitar'],
      ],
      'ἀπωθέω',
    ),
    'συσκοτασει': (
      [
        ['escurecer'],
      ],
      'συσκοτάζω',
    ),
    'εμφραχθησεται': (
      [
        ['bloquear'],
      ],
      'ἐμφράσσω',
    ),
    'ανηψεν': (
      [
        ['acender'],
      ],
      'ἅπτω',
    ),
    'συσκοτασουσιν': (
      [
        ['escurecer'],
      ],
      'συσκοτάζω',
    ),
    'γοδολιου': (
      [
        ['Gedalias'],
      ],
      'Γοδολίας',
    ),
    'εχινοι': (
      [
        ['porco-espinho'],
      ],
      'ἐχῖνος',
    ),
    'παραταξεται': (
      [
        ['guerrear'],
      ],
      'παρατάσσω',
    ),
    'εψησουσιν': (
      [
        ['cozer'],
      ],
      'ἑψάω',
    ),
    'προνομευσουσιν': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    'ονοκενταυροι': (
      [
        ['bode selvagem'],
      ],
      'ὀνοκένταυρος',
    ),
    'καρχηδονοσ': (
      [
        ['Cartago'],
      ],
      'Καρχηδών',
    ),
    'μελανθιον': (
      [
        ['endro'],
      ],
      'μελάνθιον',
    ),
    'ιστοσ': (
      [
        ['mastro'],
      ],
      'ἱστός',
    ),
    // Lote LXX sem significado (52)
    'χρυσοχοοσ': (
      [
        ['ourives'],
      ],
      'χρυσοχόος',
    ),
    'εξαρατε': (
      [
        ['remover'],
      ],
      'ἐξαίρω',
    ),
    'προμαχωνασ': (
      [
        ['muro'],
      ],
      'προμαχών',
    ),
    'ποικιλματα': (
      [
        ['mancha'],
      ],
      'ποίκιλμα',
    ),
    'αναγνωση': (
      [
        ['ler'],
      ],
      'ἀναγινώσκω',
    ),
    'κεδεμ': (
      [
        ['Quedar'],
      ],
      'Κηδάρ',
    ),
    'ωρωναιμ': (
      [
        ['Horonaim'],
      ],
      'Ὡρωνάϊμ',
    ),
    'συλλημφθηση': (
      [
        ['capturar'],
      ],
      'συλλαμβάνω',
    ),
    'γαμαριου': (
      [
        ['Gemarias'],
      ],
      'Γαμαρίας',
    ),
    'ομφακα': (
      [
        ['uva verde'],
      ],
      'ὄμφαξ',
    ),
    'παραπικραναι': (
      [
        ['provocar'],
      ],
      'παραπικραίνω',
    ),
    'παθουρησ': (
      [
        ['Patros'],
      ],
      'Παθούρης',
    ),
    'κλητεον': (
      [
        ['chamado'],
      ],
      'κλητέος',
    ),
    'ηλεκτρου': (
      [
        ['metal incandescente'],
      ],
      'ἤλεκτρον',
    ),
    'διαγραψεισ': (
      [
        ['desenhar'],
      ],
      'διαγράφω',
    ),
    'εκκενωσω': (
      [
        ['desembainhar'],
      ],
      'ἐκκενόω',
    ),
    'κροτησον': (
      [
        ['bater'],
      ],
      'κροτέω',
    ),
    'ενεχυρασμον': (
      [
        ['penhor'],
      ],
      'ἐνεχυρασμός',
    ),
    'κολεου': (
      [
        ['bainha'],
      ],
      'κολεός',
    ),
    'οολα': (
      [
        ['Oolá'],
      ],
      'Ὀολά',
    ),
    'επιλεκτοι': (
      [
        ['escolhido'],
      ],
      'ἐπίλεκτος',
    ),
    'παραφυασιν': (
      [
        ['ramo'],
      ],
      'παραφυάς',
    ),
    'αφηγουμενω': (
      [
        ['príncipe'],
      ],
      'ἀφηγούμενος',
    ),
    'διαφθαρησεται': (
      [
        ['destruir'],
      ],
      'διαφθείρω',
    ),
    'ιρ': (
      [
        ['vigilante'],
      ],
      'ἰρ',
    ),
    'φυην': (
      [
        ['toco'],
      ],
      'φυή',
    ),
    'βαδδιν': (
      [
        ['linho'],
      ],
      'βαδδιν',
    ),
    'ολισθρημασιν': (
      [
        ['lisonja'],
      ],
      'ὀλίσθημα',
    ),
    'φισων': (
      [
        ['Pisom'],
      ],
      'Φισών',
    ),
    'γαιδαδ': (
      [
        ['Irade'],
      ],
      'Γαιδάδ',
    ),
    'μαιηλ': (
      [
        ['Meujael'],
      ],
      'Μαιηλ',
    ),
    'διενοηθη': (
      [
        ['considerar'],
      ],
      'διανοέομαι',
    ),
    'εξακοσιοστω': (
      [
        ['sexcentésimo'],
      ],
      'ἑξακοσιοστός',
    ),
    'καταρρακται': (
      [
        ['catarata'],
      ],
      'καταρράκτης',
    ),
    'μαδαι': (
      [
        ['Madai'],
      ],
      'Μαδαί',
    ),
    'θιρασ': (
      [
        ['Tiras'],
      ],
      'Θίρας',
    ),
    'ασχαναζ': (
      [
        ['Asquenaz'],
      ],
      'Ἀσχανάζ',
    ),
    'ριφαθ': (
      [
        ['Rifate'],
      ],
      'Ῥιφάθ',
    ),
    'θοργαμα': (
      [
        ['Togarma'],
      ],
      'Θοργαμά',
    ),
    'ροδιοι': (
      [
        ['rodio'],
      ],
      'Ῥόδιος',
    ),
    'μεσραιμ': (
      [
        ['Mizraim'],
      ],
      'Μεσραΐμ',
    ),
    'ευιλα': (
      [
        ['Havilá'],
      ],
      'Εὐιλά',
    ),
    'χαλαννη': (
      [
        ['Calné'],
      ],
      'Χαλαννί',
    ),
    'πλινθοσ': (
      [
        ['tijolo'],
      ],
      'πλίνθος',
    ),
    'επιθωνται': (
      [
        ['atacar'],
      ],
      'ἐπιτίθημι',
    ),
    'εστρατοπεδευσεν': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'φερεζαιοι': (
      [
        ['ferezeu'],
      ],
      'Φερεζαῖος',
    ),
    'διαχωρισθητι': (
      [
        ['separar-se'],
      ],
      'διαχωρίζω',
    ),
    'ζογορα': (
      [
        ['Zoar'],
      ],
      'Ζόγορα',
    ),
    'αμαρφαλ': (
      [
        ['Anrafel'],
      ],
      'Ἀμαρφάλ',
    ),
    'ελλασαρ': (
      [
        ['Elasar'],
      ],
      'Ἐλλασάρ',
    ),
    'θαργαλ': (
      [
        ['Tidal'],
      ],
      'Θαργάλ',
    ),
    'σαυη': (
      [
        ['Savé'],
      ],
      'Σαυή',
    ),
    'ασασανθαμαρ': (
      [
        ['Hazazom-Tamar'],
      ],
      'Ἀσασανθαμάρ',
    ),
    'εσχωλ': (
      [
        ['Escol'],
      ],
      'Ἐσχώλ',
    ),
    'τριετιζουσαν': (
      [
        ['de três anos'],
      ],
      'τριετίζουσα',
    ),
    'γεργεσαιουσ': (
      [
        ['girgesu'],
      ],
      'Γεργεσαῖος',
    ),
    'εξανασταντεσ': (
      [
        ['levantar'],
      ],
      'ἐξανίστημι',
    ),
    'πονηρευσησθε': (
      [
        ['praticar o mal'],
      ],
      'πονηρεύομαι',
    ),
    'εξαναστησωμεν': (
      [
        ['levantar'],
      ],
      'ἐξανίστημι',
    ),
    'γεραροισ': (
      [
        ['Gerar'],
      ],
      'Γέραρα',
    ),
    'απεγαλακτισθη': (
      [
        ['desmamar'],
      ],
      'ἀπογαλακτίζω',
    ),
    'τοξοτησ': (
      [
        ['flecheiro'],
      ],
      'τοξότης',
    ),
    'αμναδεσ': (
      [
        ['cordeira'],
      ],
      'ἀμνάς',
    ),
    'ωξ': (
      [
        ['Uz'],
      ],
      'Ὤξ',
    ),
    'κοιλωματι': (
      [
        ['caverna'],
      ],
      'κοίλωμα',
    ),
    'επεδραμεν': (
      [
        ['correr'],
      ],
      'ἐπιτρέχω',
    ),
    'υδρευσομαι': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'υδρευσατο': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'υδρευσασθαι': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'κατεπηδησεν': (
      [
        ['descer'],
      ],
      'καταπηδάω',
    ),
    'μαδαν': (
      [
        ['Medã'],
      ],
      'Μαδάν',
    ),
    'αφερ': (
      [
        ['Efer'],
      ],
      'Ἀφέρ',
    ),
    'ιδουμα': (
      [
        ['Dumá'],
      ],
      'Ἰδουμά',
    ),
    'χοδδαδ': (
      [
        ['Hadade'],
      ],
      'Χοδδάδ',
    ),
    'ναφεσ': (
      [
        ['Nafis'],
      ],
      'Νάφες',
    ),
    'κεδμα': (
      [
        ['Quedemá'],
      ],
      'Κεδμά',
    ),
    'δασυσ': (
      [
        ['peludo'],
      ],
      'δασύς',
    ),
    'αποδου': (
      [
        ['vender'],
      ],
      'ἀποδίδωμι',
    ),
    'φακου': (
      [
        ['lentilha'],
      ],
      'φακός',
    ),
    'εφαυλισεν': (
      [
        ['desprezar'],
      ],
      'φαυλίζω',
    ),
    'αποδραθι': (
      [
        ['fugir'],
      ],
      'ἀποδιδράσκω',
    ),
    'καθευδεισ': (
      [
        ['dormir'],
      ],
      'καθεύδω',
    ),
    'ζελφαν': (
      [
        ['Zilpa'],
      ],
      'Ζελφάν',
    ),
    'ζελφα': (
      [
        ['Zilpa'],
      ],
      'Ζελφά',
    ),
    'μηλα': (
      [
        ['maçã'],
      ],
      'μῆλον',
    ),
    'δινα': (
      [
        ['Diná'],
      ],
      'Δινά',
    ),
    'σποδοειδεισ': (
      [
        ['salpicado'],
      ],
      'σποδοειδής',
    ),
    'ητεκνωθησαν': (
      [
        ['abortar'],
      ],
      'τεκνόω',
    ),
    'προπορευομενοισ': (
      [
        ['precedente'],
      ],
      'προπορεύομαι',
    ),
    // Lote LXX sem significado (54)
    'επικαλυμματα': (
      [
        ['cobertura'],
      ],
      'ἐπικάλυμμα',
    ),
    'ιστιων': (
      [
        ['cortina'],
      ],
      'ἱστίον',
    ),
    'κροσσωτα': (
      [
        ['corrente'],
      ],
      'κροσσός',
    ),
    'τετραστιχον': (
      [
        ['de quatro fileiras'],
      ],
      'τετράστιχος',
    ),
    'συνδεδεμενα': (
      [
        ['engastado'],
      ],
      'συνδέω',
    ),
    'στιχον': (
      [
        ['fileira'],
      ],
      'στίχος',
    ),
    'εισιοντι': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'ακουστη': (
      [
        ['audível'],
      ],
      'ἀκουστή',
    ),
    'λινα': (
      [
        ['de linho'],
      ],
      'λινός',
    ),
    'πεφυραμενουσ': (
      [
        ['amassado'],
      ],
      'φυράω',
    ),
    'μυρεψικον': (
      [
        ['do perfumista'],
      ],
      'μυρεψικός',
    ),
    'κατηλεσεν': (
      [
        ['moer'],
      ],
      'καταλέω',
    ),
    'αφελεσθε': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'περιστολην': (
      [
        ['veste'],
      ],
      'περιστολή',
    ),
    'νεμεσθωσαν': (
      [
        ['pastar'],
      ],
      'νέμω',
    ),
    'χωνευτουσ': (
      [
        ['de fundição'],
      ],
      'χωνευτός',
    ),
    'περιδεξια': (
      [
        ['bracelete'],
      ],
      'περιδέξιον',
    ),
    'αχισαμακ': (
      [
        ['Aisamaque'],
      ],
      'Ἀχισαμάκ',
    ),
    'υφαναι': (
      [
        ['tecer'],
      ],
      'ὑφαίνω',
    ),
    'κεκλωσμενη': (
      [
        ['retorcido'],
      ],
      'κλώθω',
    ),
    'συμπεπλεγμενον': (
      [
        ['unido'],
      ],
      'συμπλέκω',
    ),
    'συνεχομενουσ': (
      [
        ['unido'],
      ],
      'συνέχω',
    ),
    'αγκυλαι': (
      [
        ['gancho'],
      ],
      'ἀγκύλη',
    ),
    'περιηργυρωμενοι': (
      [
        ['revestido de prata'],
      ],
      'περιαργυρόω',
    ),
    'διωστηρσιν': (
      [
        ['vara'],
      ],
      'διωστήρ',
    ),
    'λαμπαδια': (
      [
        ['lâmpada'],
      ],
      'λαμπάδιον',
    ),
    'λαμπαδιου': (
      [
        ['lâmpada'],
      ],
      'λαμπάδιον',
    ),
    'λαβιδασ': (
      [
        ['tesoura'],
      ],
      'λαβίς',
    ),
    'περιηργυρωσεν': (
      [
        ['revestir de prata'],
      ],
      'περιαργυρόω',
    ),
    'διακεχρισμενα': (
      [
        ['untado'],
      ],
      'διαχρίω',
    ),
    'καταλειφθεν': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'πεφρυγμενα': (
      [
        ['tostado'],
      ],
      'φρύγω',
    ),
    'χιδρα': (
      [
        ['grão tostado'],
      ],
      'χίδρα',
    ),
    'εκχυσεωσ': (
      [
        ['derramamento'],
      ],
      'ἔκχυσις',
    ),
    'περισκελεσ': (
      [
        ['calção'],
      ],
      'περισκελής',
    ),
    'κατακαρπωσιν': (
      [
        ['cinza'],
      ],
      'κατάκαρπωσις',
    ),
    'αναπεποιημενουσ': (
      [
        ['amassado'],
      ],
      'ἀναποιέω',
    ),
    'στηθυνιου': (
      [
        ['peito'],
      ],
      'στηθύνιον',
    ),
    'καταλελειμμενουσ': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'ονυχιζον': (
      [
        ['de casco fendido'],
      ],
      'ὀνυχίζω',
    ),
    'χηλων': (
      [
        ['casco'],
      ],
      'χηλή',
    ),
    'ονυχιζοντων': (
      [
        ['de casco fendido'],
      ],
      'ὀνυχίζω',
    ),
    'δασυποδα': (
      [
        ['arganaz'],
      ],
      'δασύπους',
    ),
    'χοιρογρυλλιον': (
      [
        ['coelho'],
      ],
      'χοιρογρύλλιος',
    ),
    'ονυχασ': (
      [
        ['casco'],
      ],
      'ὄνυξ',
    ),
    'γρυπα': (
      [
        ['abutre'],
      ],
      'γρύψ',
    ),
    'λαρον': (
      [
        ['gaivota'],
      ],
      'λάρος',
    ),
    'ιερακα': (
      [
        ['gavião'],
      ],
      'ἱέραξ',
    ),
    'ιβιν': (
      [
        ['coruja-grande'],
      ],
      'ἶβις',
    ),
    'ερωδιον': (
      [
        ['garça'],
      ],
      'ἐρωδιός',
    ),
    'χαραδριον': (
      [
        ['poupa'],
      ],
      'χαραδριών',
    ),
    'νυκτεριδα': (
      [
        ['morcego'],
      ],
      'νυκτερίς',
    ),
    'μαρυκαται': (
      [
        ['rumiar'],
      ],
      'μηρυκάω',
    ),
    'καλαβωτησ': (
      [
        ['lagarto'],
      ],
      'καλαβώτης',
    ),
    'καθαρσεωσ': (
      [
        ['purificação'],
      ],
      'κάθαρσις',
    ),
    'εγκοιλοτερα': (
      [
        ['mais profunda'],
      ],
      'ἐγκοίλιος',
    ),
    'διακεχυται': (
      [
        ['espalhar'],
      ],
      'διαχέω',
    ),
    'αυγασματα': (
      [
        ['mancha branca'],
      ],
      'αὔγασμα',
    ),
    'λευκαθιζοντα': (
      [
        ['esbranquiçado'],
      ],
      'λευκαθίζω',
    ),
    'μαδηση': (
      [
        ['perder o cabelo'],
      ],
      'μαδάω',
    ),
    'ερεοισ': (
      [
        ['lã'],
      ],
      'ἔριον',
    ),
    'στημονοσ': (
      [
        ['urdume'],
      ],
      'στήμων',
    ),
    'ορνιθια': (
      [
        ['ave'],
      ],
      'ὀρνίθιον',
    ),
    'αρσενι': (
      [
        ['macho'],
      ],
      'ἄρσην',
    ),
    'χιμαροσ': (
      [
        ['bode'],
      ],
      'χίμαρος',
    ),
    'επανατρυγησεισ': (
      [
        ['repassar'],
      ],
      'ἐπανατρυγάω',
    ),
    'κατασπερεισ': (
      [
        ['semear'],
      ],
      'κατασπείρω',
    ),
    'εγγαστριμυθοισ': (
      [
        ['médium'],
      ],
      'ἐγγαστρίμυθος',
    ),
    'σταθμιοισ': (
      [
        ['peso'],
      ],
      'στάθμιος',
    ),
    'αποισονται': (
      [
        ['levar'],
      ],
      'ἀποφέρω',
    ),
    'κυρτοσ': (
      [
        ['corcunda'],
      ],
      'κυρτός',
    ),
    'πρωτογενηματοσ': (
      [
        ['primícias'],
      ],
      'πρωτογενήματα',
    ),
    'θεματα': (
      [
        ['fileira'],
      ],
      'θέμα',
    ),
    'εξαριθμησεισ': (
      [
        ['contar'],
      ],
      'ἐξαριθμέω',
    ),
    'αλοητοσ': (
      [
        ['lavrador'],
      ],
      'ἁλοητός',
    ),
    'τρυγητον': (
      [
        ['vindima'],
      ],
      'τρύγητος',
    ),
    'ικτερον': (
      [
        ['icterícia'],
      ],
      'ἴκτερος',
    ),
    'οσφρανθω': (
      [
        ['sentir o cheiro'],
      ],
      'ὀσφραίνομαι',
    ),
    'καταλειφθεισιν': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'πενταετουσ': (
      [
        ['de cinco anos'],
      ],
      'πενταετής',
    ),
    'συνεπεσκεπησαν': (
      [
        ['recensear'],
      ],
      'συνεπισκοπέω',
    ),
    'λειτουργηματα': (
      [
        ['serviço'],
      ],
      'λειτούργημα',
    ),
    'υπεριδουσα': (
      [
        ['infiel'],
      ],
      'ὑπεροράω',
    ),
    'αφαγνισασθαι': (
      [
        ['purificar'],
      ],
      'ἀφαγνίζω',
    ),
    'εξηψεν': (
      [
        ['acender'],
      ],
      'ἅπτω',
    ),
    'σκεπαση': (
      [
        ['cobrir'],
      ],
      'σκεπάζω',
    ),
    // Lote LXX sem significado (55)
    'ελατασ': (
      [
        ['batido'],
      ],
      'ἐλατός',
    ),
    'εξαρσει': (
      [
        ['partida'],
      ],
      'ἔξαρσις',
    ),
    'διασκορπισθητωσαν': (
      [
        ['dispersar'],
      ],
      'διασκορπίζω',
    ),
    'τιθηνοσ': (
      [
        ['ama'],
      ],
      'τιθηνός',
    ),
    'επανεπαυσατο': (
      [
        ['repousar'],
      ],
      'ἀναπαύω',
    ),
    'μωδαδ': (
      [
        ['Medade'],
      ],
      'Μωδαδ',
    ),
    'λεπρωσα': (
      [
        ['leprosa'],
      ],
      'λεπράω',
    ),
    'ιγααλ': (
      [
        ['Igal'],
      ],
      'Ἰγαάλ',
    ),
    'αυση': (
      [
        ['Oseias'],
      ],
      'Αὐση',
    ),
    'φαλτι': (
      [
        ['Palti'],
      ],
      'Φαλτί',
    ),
    'εγκαθηνται': (
      [
        ['habitar'],
      ],
      'ἐγκάθημαι',
    ),
    'τειχηρεσιν': (
      [
        ['fortificado'],
      ],
      'τειχήρης',
    ),
    'αχιμαν': (
      [
        ['Aimã'],
      ],
      'Ἀχιμάν',
    ),
    'σεσσι': (
      [
        ['Sesai'],
      ],
      'Σεσσί',
    ),
    'εναχ': (
      [
        ['Enaque'],
      ],
      'Ἐνάχ',
    ),
    'τανιν': (
      [
        ['Tanis'],
      ],
      'Τάνις',
    ),
    'θρασυ': (
      [
        ['forte'],
      ],
      'θρασύς',
    ),
    'τετειχισμεναι': (
      [
        ['fortificado'],
      ],
      'τειχίζω',
    ),
    'κατεσιωπησεν': (
      [
        ['calar'],
      ],
      'κατασιωπάω',
    ),
    'ακουσιον': (
      [
        ['involuntário'],
      ],
      'ἀκούσιος',
    ),
    'φαλεθ': (
      [
        ['Pelete'],
      ],
      'Φαλέθ',
    ),
    'αποσχισθητε': (
      [
        ['apartar-se'],
      ],
      'ἀποσχίζω',
    ),
    'αποθεσ': (
      [
        ['colocar'],
      ],
      'ἀποτίθημι',
    ),
    'αφελωσιν': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'χανανισ': (
      [
        ['cananeu'],
      ],
      'Χανανίς',
    ),
    'κατεπρονομευσαν': (
      [
        ['saquear'],
      ],
      'καταπρονομεύω',
    ),
    'μανθαναιν': (
      [
        ['Mataná'],
      ],
      'Μανθανάιν',
    ),
    'νααλιηλ': (
      [
        ['Naaliel'],
      ],
      'Νααλιήλ',
    ),
    'βαμωθ': (
      [
        ['Bamote'],
      ],
      'Βαμώθ',
    ),
    'λελαξευμενου': (
      [
        ['lavrado'],
      ],
      'λαξεύω',
    ),
    'ζωγρειαν': (
      [
        ['sobrevivente'],
      ],
      'ζωγρεία',
    ),
    'επικαταρασαι': (
      [
        ['amaldiçoar'],
      ],
      'ἐπικαταράομαι',
    ),
    'παχη': (
      [
        ['gordura'],
      ],
      'πάχος',
    ),
    'κιτιαιων': (
      [
        ['Quitim'],
      ],
      'Κιτιεῖς',
    ),
    'σαλω': (
      [
        ['Salu'],
      ],
      'Σαλώ',
    ),
    'δολιοτητι': (
      [
        ['artimanha'],
      ],
      'δολιότης',
    ),
    'φαλλου': (
      [
        ['Palu'],
      ],
      'Φαλλού',
    ),
    'ιαμινι': (
      [
        ['imnita'],
      ],
      'Ἰαμινή',
    ),
    'σουνι': (
      [
        ['Suni'],
      ],
      'Σουνί',
    ),
    'αζενι': (
      [
        ['Ozni'],
      ],
      'Ἀζενί',
    ),
    'αροαδι': (
      [
        ['Arode'],
      ],
      'Ἀροαδί',
    ),
    'σουταλα': (
      [
        ['Sutela'],
      ],
      'Σουταλά',
    ),
    'γαυνι': (
      [
        ['Guni'],
      ],
      'Γαυνί',
    ),
    'κααθι': (
      [
        ['coatita'],
      ],
      'Κααθί',
    ),
    'εξιλασεωσ': (
      [
        ['expiação'],
      ],
      'ἐξιλασμός',
    ),
    'ροκομ': (
      [
        ['Requém'],
      ],
      'Ῥοκόμ',
    ),
    'εκπεπορευμενων': (
      [
        ['sair'],
      ],
      'ἐκπορεύομαι',
    ),
    'χλιδωνα': (
      [
        ['bracelete'],
      ],
      'χλιδών',
    ),
    'ενοπλισαμενοι': (
      [
        ['armado'],
      ],
      'ἐνοπλίζω',
    ),
    'τετειχισμεναισ': (
      [
        ['fortificado'],
      ],
      'τειχίζω',
    ),
    'σταθμοι': (
      [
        ['jornada'],
      ],
      'σταθμός',
    ),
    'σταθμουσ': (
      [
        ['jornada'],
      ],
      'σταθμός',
    ),
    'βουθαν': (
      [
        ['Etã'],
      ],
      'Βουθάν',
    ),
    'ειρωθ': (
      [
        ['Pi-Hairote'],
      ],
      'Εἵρωθ',
    ),
    'ραφακα': (
      [
        ['Dofca'],
      ],
      'Ραφακά',
    ),
    'ραθαμα': (
      [
        ['Ritmá'],
      ],
      'Ραθαμά',
    ),
    'λεμωνα': (
      [
        ['Libna'],
      ],
      'Λεμωνά',
    ),
    'δεσσα': (
      [
        ['Rissa'],
      ],
      'Δεσσά',
    ),
    'μακελλαθ': (
      [
        ['Queelata'],
      ],
      'Μακελλάθ',
    ),
    'σαφαρ': (
      [
        ['Sefer'],
      ],
      'Σαφάρ',
    ),
    'χαραδαθ': (
      [
        ['Harada'],
      ],
      'Χαραδάθ',
    ),
    'μακηλωθ': (
      [
        ['Macelote'],
      ],
      'Μακηλώθ',
    ),
    'κατααθ': (
      [
        ['Taate'],
      ],
      'Καταάθ',
    ),
    'ταραθ': (
      [
        ['Tera'],
      ],
      'Ταράθ',
    ),
    'ματεκκα': (
      [
        ['Mitca'],
      ],
      'Ματέκκα',
    ),
    'μασσουρουθ': (
      [
        ['Moserote'],
      ],
      'Μασσουρούθ',
    ),
    'εβρωνα': (
      [
        ['Abroná'],
      ],
      'Ἐβρωνά',
    ),
    'γεσιωνγαβερ': (
      [
        ['Eziom-Geber'],
      ],
      'Γεσιωνγαβέρ',
    ),
    'φινω': (
      [
        ['Punom'],
      ],
      'Φινώ',
    ),
    'γελμων': (
      [
        ['Almom'],
      ],
      'Γελμών',
    ),
    'αβαριμ': (
      [
        ['Abarim'],
      ],
      'Ἀβαρίμ',
    ),
    'ασερναιν': (
      [
        ['Zedade'],
      ],
      'Ἀσερναίν',
    ),
    'ωση': (
      [
        ['empurrar'],
      ],
      'ὠθέω',
    ),
    'μηνιν': (
      [
        ['ira'],
      ],
      'μῆνις',
    ),
    'φυγαδευτηριου': (
      [
        ['refúgio'],
      ],
      'φυγαδευτήριον',
    ),
    'μααλα': (
      [
        ['Maalá'],
      ],
      'Μααλά',
    ),
    'παραλιαν': (
      [
        ['beira-mar'],
      ],
      'παραλία',
    ),
    'συνεκπολεμησει': (
      [
        ['lutar'],
      ],
      'συνεκπολεμέω',
    ),
    'ετιτρωσκον': (
      [
        ['picar'],
      ],
      'τιτρώσκω',
    ),
    'χορραιον': (
      [
        ['horeu'],
      ],
      'Χορραῖος',
    ),
    'εναρξαι': (
      [
        ['começar'],
      ],
      'ἄρχω',
    ),
    'επρονομευσαμεν': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    // Lote LXX sem significado (56)
    'διεφυγεν': (
      [
        ['escapar'],
      ],
      'διαφεύγω',
    ),
    'καταναλωσει': (
      [
        ['consumir'],
      ],
      'καταναλίσκω',
    ),
    'οισθα': (
      [
        ['saber'],
      ],
      'οἶδα',
    ),
    'εμπλατυνη': (
      [
        ['alargar'],
      ],
      'πλατύνω',
    ),
    'κατακληρονομησησ': (
      [
        ['tomar posse'],
      ],
      'κατακληρονομέω',
    ),
    'χρεοσ': (
      [
        ['dívida'],
      ],
      'χρέος',
    ),
    'χρεουσ': (
      [
        ['dívida'],
      ],
      'χρέος',
    ),
    'επιδεεται': (
      [
        ['necessitar'],
      ],
      'ἐπιδέομαι',
    ),
    'τρυπησεισ': (
      [
        ['furar'],
      ],
      'τρυπάω',
    ),
    'αγχιστευοντι': (
      [
        ['vingador'],
      ],
      'ἀγχιστεύων',
    ),
    'συμβολοκοπων': (
      [
        ['comilão'],
      ],
      'συμβολοκοπέω',
    ),
    'κεκατηραμενοσ': (
      [
        ['maldito'],
      ],
      'καταράομαι',
    ),
    'ωων': (
      [
        ['ovo'],
      ],
      'ᾠόν',
    ),
    'προφασιστικουσ': (
      [
        ['falso'],
      ],
      'προσφαστικός',
    ),
    'βιασαμενοσ': (
      [
        ['forçar'],
      ],
      'βιάζω',
    ),
    'γενηθωσιν': (
      [
        ['nascer'],
      ],
      'γίνομαι',
    ),
    'ενεχυρασεισ': (
      [
        ['tomar em penhor'],
      ],
      'ἐνεχυράζω',
    ),
    'αυθημερον': (
      [
        ['no mesmo dia'],
      ],
      'αὐθημερόν',
    ),
    'ουραγιαν': (
      [
        ['retaguarda'],
      ],
      'οὐραγία',
    ),
    'λευιτη': (
      [
        ['levita'],
      ],
      'Λευίτης',
    ),
    'ερεθισμω': (
      [
        ['inflamação'],
      ],
      'ἐρεθισμός',
    ),
    'ανεμοφθορια': (
      [
        ['ferrugem'],
      ],
      'ἀνεμοφθορία',
    ),
    'αποσοβων': (
      [
        ['espantar'],
      ],
      'ἀποσοβέω',
    ),
    'κνημασ': (
      [
        ['perna'],
      ],
      'κνήμη',
    ),
    'συνητε': (
      [
        ['entender'],
      ],
      'συνίημι',
    ),
    'αρχιφυλοι': (
      [
        ['chefe'],
      ],
      'ἀρχίφυλος',
    ),
    'αποπλανησει': (
      [
        ['enganar'],
      ],
      'ἀποπλανάω',
    ),
    'φυλαρχουσ': (
      [
        ['chefe'],
      ],
      'φύλαρχος',
    ),
    'μωμητα': (
      [
        ['corrupto'],
      ],
      'μωμητός',
    ),
    'διεστραμμενη': (
      [
        ['perversa'],
      ],
      'διεστραμμένος',
    ),
    'συνετε': (
      [
        ['entender'],
      ],
      'συνίημι',
    ),
    'αυταρκησεν': (
      [
        ['cuidar'],
      ],
      'αὐταρκέω',
    ),
    'κοραν': (
      [
        ['menina'],
      ],
      'κόρη',
    ),
    'μεταφρενων': (
      [
        ['costas'],
      ],
      'μετάφρενον',
    ),
    'ελιπανθη': (
      [
        ['engordar'],
      ],
      'λιπαίνω',
    ),
    'εξεπικραναν': (
      [
        ['irritar'],
      ],
      'ἐκπικραίνω',
    ),
    'ατεκνωσει': (
      [
        ['privar de filhos'],
      ],
      'ἀτεκνόω',
    ),
    'μακροχρονισωσιν': (
      [
        ['durar muito'],
      ],
      'μακροχρονίζω',
    ),
    'συνεπιθωνται': (
      [
        ['juntar-se'],
      ],
      'συνεπιτίθημι',
    ),
    'καταδεξασθωσαν': (
      [
        ['receber'],
      ],
      'καταδέχομαι',
    ),
    'σκεπασται': (
      [
        ['proteção'],
      ],
      'σκεπαστής',
    ),
    'διαβηθι': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'ευζωνοι': (
      [
        ['armado'],
      ],
      'εὔζωνος',
    ),
    'εξεβησαν': (
      [
        ['subir'],
      ],
      'ἐκβαίνω',
    ),
    'κρηπιδοσ': (
      [
        ['base'],
      ],
      'κρηπίς',
    ),
    'διωρισεν': (
      [
        ['determinar'],
      ],
      'διορίζω',
    ),
    'παραπορευεσθωσαν': (
      [
        ['passar'],
      ],
      'παραπορεύομαι',
    ),
    'εισενεχθηναι': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'θεμελιωσει': (
      [
        ['fundar'],
      ],
      'θεμελιόω',
    ),
    'εμεκαχωρ': (
      [
        ['vale de Acor'],
      ],
      'Ἐμεκαχώρ',
    ),
    'ανεωγμενην': (
      [
        ['aberta'],
      ],
      'ἀνοίγω',
    ),
    'κεφιρα': (
      [
        ['Cefira'],
      ],
      'Κεφιρά',
    ),
    'ξυλοκοποι': (
      [
        ['lenhador'],
      ],
      'ξυλοκόπος',
    ),
    'αυτομολησαν': (
      [
        ['fugir'],
      ],
      'αὐτομολέω',
    ),
    'ιεφθα': (
      [
        ['Jafia'],
      ],
      'Ἰεφθά',
    ),
    'ωρωνιν': (
      [
        ['Bete-Horom'],
      ],
      'Ὠρωνίν',
    ),
    'διασεσωσμενον': (
      [
        ['sobrevivente'],
      ],
      'διασώζω',
    ),
    'αζιφ': (
      [
        ['Acsafe'],
      ],
      'Ἀζίφ',
    ),
    'ναφεδδωρ': (
      [
        ['colinas de Dor'],
      ],
      'Ναφεδδών',
    ),
    'βααλγαδ': (
      [
        ['Baal-Gade'],
      ],
      'Βααλγάδ',
    ),
    'μαιδαβα': (
      [
        ['Medeba'],
      ],
      'Μαιδαβά',
    ),
    'μααναιν': (
      [
        ['Maanaim'],
      ],
      'Μααναΐν',
    ),
    'μααναιμ': (
      [
        ['Maanaim'],
      ],
      'Μααναΐμ',
    ),
    'προσβασεωσ': (
      [
        ['subida'],
      ],
      'πρόσβασις',
    ),
    'ιαβνηλ': (
      [
        ['Jabneel'],
      ],
      'Ἰαβνήλ',
    ),
    'ασερων': (
      [
        ['Hazor'],
      ],
      'Ἀσερών',
    ),
    'αυιμ': (
      [
        ['Iim'],
      ],
      'Αὐίμ',
    ),
    'ραμεν': (
      [
        ['Zanoa'],
      ],
      'Ραμέν',
    ),
    'δεκαεξ': (
      [
        ['dezesseis'],
      ],
      'δεκαέξ',
    ),
    'γαδηρωθ': (
      [
        ['Gederote'],
      ],
      'Γαδηρώθ',
    ),
    'μαρησα': (
      [
        ['Maressa'],
      ],
      'Μαρησά',
    ),
    'ρεννα': (
      [
        ['Daná'],
      ],
      'Ρεννά',
    ),
    'θεκω': (
      [
        ['Tecoa'],
      ],
      'Θεκώ',
    ),
    'φαγωρ': (
      [
        ['Halul'],
      ],
      'Φαγωρ',
    ),
    'κουλον': (
      [
        ['Bete-Zur'],
      ],
      'Κουλών',
    ),
    'καρεμ': (
      [
        ['Gedor'],
      ],
      'Καρέμ',
    ),
    'μανοχω': (
      [
        ['Maarate'],
      ],
      'Μανοχώ',
    ),
    'βαδδαργισ': (
      [
        ['Bete-Dagom'],
      ],
      'Βαδδαργίς',
    ),
    'βηθηλ': (
      [
        ['Betel'],
      ],
      'Βηθήλ',
    ),
    'βωλα': (
      [
        ['Balá'],
      ],
      'Βωλά',
    ),
    // Lote LXX sem significado (58)
    'υπνωσαν': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'αγαθυνθητω': (
      [
        ['alegrar'],
      ],
      'ἀγαθύνω',
    ),
    'εκκλινωμεν': (
      [
        ['parar'],
      ],
      'ἐκκλίνω',
    ),
    'καταλυσησ': (
      [
        ['pernoitar'],
      ],
      'καταλύω',
    ),
    'αμφοτεροδεξιοι': (
      [
        ['canhoto'],
      ],
      'ἀμφοτερόδεξιος',
    ),
    'βααλθαμαρ': (
      [
        ['Baal-Tamar'],
      ],
      'Βααλθαμάρ',
    ),
    'τροπουμενοσ': (
      [
        ['fugir'],
      ],
      'τροπόω',
    ),
    'εκαλαμησαντο': (
      [
        ['colher'],
      ],
      'καλαμάω',
    ),
    'λεβωνα': (
      [
        ['Lebona'],
      ],
      'Λεβωνά',
    ),
    'χορευουσων': (
      [
        ['dançante'],
      ],
      'χορεύω',
    ),
    'ορφα': (
      [
        ['Orfa'],
      ],
      'Ὀρφά',
    ),
    'περιπτωματι': (
      [
        ['acaso'],
      ],
      'περίπτωμα',
    ),
    'αλφιτον': (
      [
        ['grão tostado'],
      ],
      'ἄλφιτον',
    ),
    'προσκολληθητι': (
      [
        ['apegar-se'],
      ],
      'προσκολλάω',
    ),
    'περιβαλεισ': (
      [
        ['estender'],
      ],
      'περιβάλλω',
    ),
    'ηγαθυνασ': (
      [
        ['fazer bem'],
      ],
      'ἀγαθύνω',
    ),
    'ειτοι': (
      [
        ['seja'],
      ],
      'εἴτοι',
    ),
    'αγχιστευεισ': (
      [
        ['resgatar'],
      ],
      'ἀγχιστεύω',
    ),
    'εσρων': (
      [
        ['Esrom'],
      ],
      'Ἐσρών',
    ),
    'σαλμαν': (
      [
        ['Salmom'],
      ],
      'Σαλμάν',
    ),
    'φλιων': (
      [
        ['limiar'],
      ],
      'φλιά',
    ),
    'νεβελ': (
      [
        ['odre'],
      ],
      'νεβέλ',
    ),
    'αβενεζερ': (
      [
        ['Ebenézer'],
      ],
      'Ἀβενεζέρ',
    ),
    'ραχισ': (
      [
        ['tronco'],
      ],
      'ῥάχις',
    ),
    'καθισατω': (
      [
        ['voltar'],
      ],
      'καθίζω',
    ),
    'πρωτοτοκουσασ': (
      [
        ['primogênito'],
      ],
      'πρωτοτόκος',
    ),
    'υδρευονται': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'ιεμιναιου': (
      [
        ['Jemini'],
      ],
      'Ἰεμινί',
    ),
    'διελθετω': (
      [
        ['passar'],
      ],
      'διέρχομαι',
    ),
    'εφηλατο': (
      [
        ['apoderar-se'],
      ],
      'ἐφάλλομαι',
    ),
    'διεθερμανθη': (
      [
        ['aquecer'],
      ],
      'διαθερμαίνω',
    ),
    'υπολελειμμενοι': (
      [
        ['restante'],
      ],
      'ὑπολείπω',
    ),
    'εξιλασμα': (
      [
        ['suborno'],
      ],
      'ἐξίλασμα',
    ),
    'επιεικεωσ': (
      [
        ['graciosamente'],
      ],
      'ἐπιεικέως',
    ),
    'συναπτουσιν': (
      [
        ['juntar-se'],
      ],
      'συνάπτω',
    ),
    'εγευσαμην': (
      [
        ['provar'],
      ],
      'γεύω',
    ),
    'καταπατουντων': (
      [
        ['opressor'],
      ],
      'καταπατέω',
    ),
    'εξουδενωμενον': (
      [
        ['desprezado'],
      ],
      'ἐξουδενόω',
    ),
    'εξολεθρευσον': (
      [
        ['destruir'],
      ],
      'ἐξολεθρεύω',
    ),
    'εξουδενωσει': (
      [
        ['rejeitar'],
      ],
      'ἐξουδενόω',
    ),
    'συμπεσετω': (
      [
        ['cair'],
      ],
      'συμπίπτω',
    ),
    'κενοταφια': (
      [
        ['imagem'],
      ],
      'κενοτάφιον',
    ),
    'αυτομολουντων': (
      [
        ['desertor'],
      ],
      'αὐτομολέω',
    ),
    'αυχμωδει': (
      [
        ['seco'],
      ],
      'αὐχμώδης',
    ),
    'λαθραιωσ': (
      [
        ['às escondidas'],
      ],
      'λαθραίως',
    ),
    'καρμηλιοσ': (
      [
        ['carmelita'],
      ],
      'Καρμήλιος',
    ),
    'ενδεδεμενη': (
      [
        ['ligada'],
      ],
      'δέω',
    ),
    'λαμπηνη': (
      [
        ['círculo'],
      ],
      'λαμπήνη',
    ),
    'παρεμβεβληκωσ': (
      [
        ['acampado'],
      ],
      'παρεμβάλλω',
    ),
    'τετειχισμενων': (
      [
        ['fortificado'],
      ],
      'τειχίζω',
    ),
    'εφυρασεν': (
      [
        ['amassar'],
      ],
      'φυράω',
    ),
    'εκατονταδασ': (
      [
        ['centena'],
      ],
      'ἑκατοντάς',
    ),
    'παλαθησ': (
      [
        ['bolo de figo'],
      ],
      'παλάθη',
    ),
    'αλγω': (
      [
        ['angustiar-se'],
      ],
      'ἀλγέω',
    ),
    'ωραιωθησ': (
      [
        ['formoso'],
      ],
      'ὡραιόω',
    ),
    'μαναεμ': (
      [
        ['Maanaim'],
      ],
      'Μαναέμ',
    ),
    'αβιταλ': (
      [
        ['Abital'],
      ],
      'Ἀβιτάλ',
    ),
    'περιζωσασθε': (
      [
        ['cingir-se de saco'],
      ],
      'περιζώννυμι',
    ),
    'ελιφαλαθ': (
      [
        ['Elifelete'],
      ],
      'Ἐλιφαλάθ',
    ),
    'θοου': (
      [
        ['Toí'],
      ],
      'Θοοῦ',
    ),
    'γαιμελε': (
      [
        ['vale do Sal'],
      ],
      'Γαιμελέ',
    ),
    'λαδαβαρ': (
      [
        ['Lodebar'],
      ],
      'Λαδαβάρ',
    ),
    'ιστωβ': (
      [
        ['Tobe'],
      ],
      'Ἰστώβ',
    ),
    'σωβακ': (
      [
        ['Sobac'],
      ],
      'Σωβάκ',
    ),
    'κατεβησ': (
      [
        ['descer'],
      ],
      'καταβαίνω',
    ),
    'θαμασι': (
      [
        ['Tebez'],
      ],
      'Θαμασί',
    ),
    'αγαθυνθη': (
      [
        ['alegrar'],
      ],
      'ἀγαθύνω',
    ),
    'θολμαι': (
      [
        ['Talmai'],
      ],
      'Θολμαί',
    ),
    'θεκωιτισ': (
      [
        ['de Tecoa'],
      ],
      'Θεκωῖτις',
    ),
    'γεθθαιον': (
      [
        ['geteu'],
      ],
      'Γεθθαῖος',
    ),
    'ροωσ': (
      [
        ['topo'],
      ],
      'Ροώς',
    ),
    'αρχι': (
      [
        ['arquita'],
      ],
      'Ἀρχί',
    ),
    'αποστελειτε': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'ιεμινι': (
      [
        ['benjamita'],
      ],
      'Ἰεμινί',
    ),
    'ητεκνωμενη': (
      [
        ['sem filhos'],
      ],
      'ἀτεκνόω',
    ),
    'απηγξατο': (
      [
        ['enforcar-se'],
      ],
      'ἀπάγχω',
    ),
    'ρωγελλιμ': (
      [
        ['Rogelim'],
      ],
      'Ῥωγελλίμ',
    ),
    'αναμνησαι': (
      [
        ['lembrar'],
      ],
      'ἀναμιμνήσκω',
    ),
    'διαβιβασαι': (
      [
        ['atravessar'],
      ],
      'διαβιβάζω',
    ),
    'εδευτερωσεν': (
      [
        ['repetir'],
      ],
      'δευτερόω',
    ),
    'βαιθμαχα': (
      [
        ['Bete-Maaca'],
      ],
      'Βαιθμαχά',
    ),
    // Lote LXX sem significado (57)
    'εθερ': (
      [
        ['Eter'],
      ],
      'Εθερ',
    ),
    'σαριδ': (
      [
        ['Saride'],
      ],
      'Σαρίδ',
    ),
    'χασαλωθ': (
      [
        ['Quislote'],
      ],
      'Χασαλώθ',
    ),
    'μασαλ': (
      [
        ['Misal'],
      ],
      'Μασάλ',
    ),
    'αμαθ': (
      [
        ['Hamate'],
      ],
      'Ἀμάθ',
    ),
    'καδεσ': (
      [
        ['Quedes'],
      ],
      'Κάδες',
    ),
    'ασορ': (
      [
        ['Hazor'],
      ],
      'Ἀσώρ',
    ),
    'βαιθαναθ': (
      [
        ['Bete-Anate'],
      ],
      'Βαιθανάθ',
    ),
    'σαλαβιν': (
      [
        ['Saalabim'],
      ],
      'Σαλαβίν',
    ),
    'αρχιπατριωται': (
      [
        ['chefe'],
      ],
      'ἀρχιπατριώτης',
    ),
    'καριαθαρβοκ': (
      [
        ['Quiriate-Arba'],
      ],
      'Καριαθαρβόκ',
    ),
    'υπολελειμμενοισ': (
      [
        ['restante'],
      ],
      'ὑπολείπω',
    ),
    'καταλελειμμενων': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'αποκεκομμενοι': (
      [
        ['cortado'],
      ],
      'ἀποκόπτω',
    ),
    'προκαταλαβηται': (
      [
        ['tomar primeiro'],
      ],
      'προκαταλαμβάνω',
    ),
    'ασχαν': (
      [
        ['Acsa'],
      ],
      'Ἀσχάν',
    ),
    'ακχω': (
      [
        ['Aco'],
      ],
      'Ἀκχώ',
    ),
    'ααλαφ': (
      [
        ['Ahlabe'],
      ],
      'Ἀαλάφ',
    ),
    'χελβα': (
      [
        ['Helba'],
      ],
      'Χελβά',
    ),
    'αρκοι': (
      [
        ['urso'],
      ],
      'ἄρκος',
    ),
    'κλαυθμωνα': (
      [
        ['Boquim'],
      ],
      'Κλαυθμών',
    ),
    'εμακροημερευσαν': (
      [
        ['sobreviver'],
      ],
      'μακροημερεύω',
    ),
    'πολιορκουντων': (
      [
        ['opressor'],
      ],
      'πολιορκέω',
    ),
    'εγκατελιπαν': (
      [
        ['abandonar'],
      ],
      'ἐγκαταλείπω',
    ),
    'αμφοτεροδεξιον': (
      [
        ['canhoto'],
      ],
      'ἀμφοτερόδεξιος',
    ),
    'κρυφιοσ': (
      [
        ['secreto'],
      ],
      'κρύφιος',
    ),
    'επεισηνεγκεν': (
      [
        ['entrar'],
      ],
      'ἐπεισφέρω',
    ),
    'λαβην': (
      [
        ['cabo'],
      ],
      'λαβή',
    ),
    'διατεταγμενουσ': (
      [
        ['ordenado'],
      ],
      'διατάσσω',
    ),
    'εσφηνωσεν': (
      [
        ['trancar'],
      ],
      'σφηνόω',
    ),
    'λαφιδωθ': (
      [
        ['Lapidote'],
      ],
      'Λαφιδώθ',
    ),
    'απαξω': (
      [
        ['levar'],
      ],
      'ἀπάγω',
    ),
    'διεξηλθεν': (
      [
        ['penetrar'],
      ],
      'διεξέρχομαι',
    ),
    'γναθω': (
      [
        ['têmpora'],
      ],
      'γνάθος',
    ),
    'ετροπωσεν': (
      [
        ['confundir'],
      ],
      'τροπόω',
    ),
    'συνεδρων': (
      [
        ['conselho'],
      ],
      'συνέδριον',
    ),
    'εξερριζωσεν': (
      [
        ['arrancar'],
      ],
      'ἐξερριζόω',
    ),
    'διηγησεωσ': (
      [
        ['narração'],
      ],
      'διήγησις',
    ),
    'κατακοπων': (
      [
        ['trabalhador'],
      ],
      'κατάκοπος',
    ),
    'αβιεζρι': (
      [
        ['abiezrita'],
      ],
      'Ἀβιεζρί',
    ),
    'επταετη': (
      [
        ['de sete anos'],
      ],
      'ἑπταετής',
    ),
    'κατεσκαμμενον': (
      [
        ['derrubado'],
      ],
      'κατασκάπτω',
    ),
    'εκκεκομμενον': (
      [
        ['cortado'],
      ],
      'ἐκκόπτω',
    ),
    'ποκου': (
      [
        ['lã'],
      ],
      'πόκος',
    ),
    'ποκω': (
      [
        ['lã'],
      ],
      'πόκος',
    ),
    'λαψαντων': (
      [
        ['lamber'],
      ],
      'λάπτω',
    ),
    'κερατιναι': (
      [
        ['trombeta'],
      ],
      'κερατίνη',
    ),
    'ταβαθ': (
      [
        ['Tabate'],
      ],
      'Ταβάθ',
    ),
    'βαιθβηρα': (
      [
        ['Bete-Bara'],
      ],
      'Βαιθβηρά',
    ),
    'καρκαρ': (
      [
        ['Carcor'],
      ],
      'Καρκάρ',
    ),
    'εκλελυμενοισ': (
      [
        ['exausto'],
      ],
      'ἐκλύω',
    ),
    'βαρακηνιμ': (
      [
        ['abrolho'],
      ],
      'βαρακηνίμ',
    ),
    'κατεξανεν': (
      [
        ['debular'],
      ],
      'ξαίνω',
    ),
    'βααλβεριθ': (
      [
        ['Baal-Berite'],
      ],
      'Βααλβερίθ',
    ),
    'βαλανω': (
      [
        ['carvalho'],
      ],
      'βάλανος',
    ),
    'ραμνω': (
      [
        ['espinheiro'],
      ],
      'ῥάμνος',
    ),
    'ραμνον': (
      [
        ['espinheiro'],
      ],
      'ῥάμνος',
    ),
    'κατηρασαντο': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'κατηρωντο': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'ιασα': (
      [
        ['Jaza'],
      ],
      'Ἰασά',
    ),
    'διασεσωσμενοι': (
      [
        ['fugitivo'],
      ],
      'διασώζω',
    ),
    'λαβδων': (
      [
        ['Abdom'],
      ],
      'Λαβδών',
    ),
    'φρααθωνιτησ': (
      [
        ['piratonita'],
      ],
      'Φρααθωνίτης',
    ),
    'ναζιραιον': (
      [
        ['nazireu'],
      ],
      'ναζιραῖος',
    ),
    'εξεδραμεν': (
      [
        ['correr'],
      ],
      'ἐκτρέχω',
    ),
    'ηκουτισεν': (
      [
        ['ouvir'],
      ],
      'ἀκουτίζω',
    ),
    'βρωτον': (
      [
        ['comida'],
      ],
      'βρωτός',
    ),
    'απαγγειλατω': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'προεβαλου': (
      [
        ['propor'],
      ],
      'προβάλλω',
    ),
    'απαγγειλω': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'απαγγειλασιν': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'κερκων': (
      [
        ['cauda'],
      ],
      'κέρκος',
    ),
    'εξερριφησαν': (
      [
        ['espalhar'],
      ],
      'ἐκρίπτω',
    ),
    'οσφρανθη': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'γαζαιοισ': (
      [
        ['gazita'],
      ],
      'Γαζαῖος',
    ),
    'στιππυου': (
      [
        ['estopa'],
      ],
      'στιππύον',
    ),
    'οσφρανθηναι': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'υφανησ': (
      [
        ['tecer'],
      ],
      'ὑφαίνω',
    ),
    'εγκρουσησ': (
      [
        ['fixar'],
      ],
      'ἐγκρούω',
    ),
    'υφανεν': (
      [
        ['tecer'],
      ],
      'ὑφαίνω',
    ),
    'βοστρυχουσ': (
      [
        ['trança'],
      ],
      'βόστρυχος',
    ),
    'θαραφιν': (
      [
        ['terafim'],
      ],
      'θαραφίν',
    ),
    'απαντησωσιν': (
      [
        ['encontrar'],
      ],
      'ἀπαντάω',
    ),
    // Lote LXX sem significado (59)
    'διενοειτο': (
      [
        ['intentar'],
      ],
      'διανοέομαι',
    ),
    'απεστην': (
      [
        ['afastar-se'],
      ],
      'ἀφίστημι',
    ),
    'οσιωθηση': (
      [
        ['benigno'],
      ],
      'ὁσιόω',
    ),
    'στρεβλου': (
      [
        ['perverso'],
      ],
      'στρεβλός',
    ),
    'υπερβησομαι': (
      [
        ['saltar'],
      ],
      'ὑπερβαίνω',
    ),
    'οκτακοσιουσ': (
      [
        ['oitocentos'],
      ],
      'ὀκτακόσιοι',
    ),
    'υδρευσαντο': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'πολλοστοσ': (
      [
        ['numeroso'],
      ],
      'πολλοστός',
    ),
    'θεκωιτησ': (
      [
        ['tecoíta'],
      ],
      'Θεκωίτης',
    ),
    'αζμωθ': (
      [
        ['Azmavete'],
      ],
      'Ἀζμώθ',
    ),
    'σαμμα': (
      [
        ['Samá'],
      ],
      'Σαμμά',
    ),
    'ιεθιραιοσ': (
      [
        ['itrita'],
      ],
      'Ἰεθιραῖος',
    ),
    'αποστειλαντι': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'εμπεσω': (
      [
        ['cair'],
      ],
      'ἐμπίπτω',
    ),
    'λατομων': (
      [
        ['pedreiro'],
      ],
      'λατόμος',
    ),
    'βααλαθ': (
      [
        ['Baalate'],
      ],
      'Βααλάθ',
    ),
    'κεκοπανισμενου': (
      [
        ['moído'],
      ],
      'κόπτω',
    ),
    'δορκαδων': (
      [
        ['gazela'],
      ],
      'δορκάς',
    ),
    'ζαχουρ': (
      [
        ['Zacur'],
      ],
      'Ζαχούρ',
    ),
    'θυμιωντεσ': (
      [
        ['queimar incenso'],
      ],
      'θυμιάω',
    ),
    'αχιλιδ': (
      [
        ['Ailude'],
      ],
      'Ἀχιλίδ',
    ),
    'θααναχ': (
      [
        ['Taanaque'],
      ],
      'Θαανάχ',
    ),
    'απεσταλκασ': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'εκοιλοσταθμησεν': (
      [
        ['revestir'],
      ],
      'κοιλοσταθμάω',
    ),
    'ενδεσμουσ': (
      [
        ['viga'],
      ],
      'ἔνδεσμος',
    ),
    'εγκολαπτα': (
      [
        ['entalhado'],
      ],
      'ἐγκολάπτω',
    ),
    'εγκεκολαμμενα': (
      [
        ['entalhado'],
      ],
      'ἐγκολάπτω',
    ),
    'πτυχαι': (
      [
        ['folha'],
      ],
      'πτυχή',
    ),
    'χυτροκαυλουσ': (
      [
        ['lavador'],
      ],
      'χυτρόκαυλος',
    ),
    'θερμαστρεισ': (
      [
        ['pá'],
      ],
      'θερμάστρα',
    ),
    'αρδην': (
      [
        ['completamente'],
      ],
      'ἄρδην',
    ),
    'εζυγωμενα': (
      [
        ['ligado'],
      ],
      'ζυγόω',
    ),
    'τερψεωσ': (
      [
        ['deleite'],
      ],
      'τέρψις',
    ),
    'αρασθαι': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'χωνευτηριου': (
      [
        ['fornalha'],
      ],
      'χωνευτήριον',
    ),
    'οινοχοουσ': (
      [
        ['copeiro'],
      ],
      'οἰνοχόος',
    ),
    'ναβλασ': (
      [
        ['harpa'],
      ],
      'νάβλα',
    ),
    'ελατα': (
      [
        ['batido'],
      ],
      'ἐλατός',
    ),
    'περιεχρυσωσεν': (
      [
        ['revestir'],
      ],
      'περιχρυσόω',
    ),
    'εκκλινωσιν': (
      [
        ['desviar'],
      ],
      'ἐκκλίνω',
    ),
    'γανηβαθ': (
      [
        ['Genubate'],
      ],
      'Γανηβάθ',
    ),
    'αχιασ': (
      [
        ['Aías'],
      ],
      'Ἀχίας',
    ),
    'παχυτερα': (
      [
        ['mais grosso'],
      ],
      'παχύτερος',
    ),
    'εξημαρτεσ': (
      [
        ['pecar'],
      ],
      'ἐξαμαρτάνω',
    ),
    'γωναθ': (
      [
        ['Ginate'],
      ],
      'Γωνάθ',
    ),
    'σεμηρ': (
      [
        ['Semer'],
      ],
      'Σεμήρ',
    ),
    'σελει': (
      [
        ['Sili'],
      ],
      'Σελεί',
    ),
    'συνεθετο': (
      [
        ['ajustar'],
      ],
      'συντίθημι',
    ),
    'παροργισματα': (
      [
        ['provocação'],
      ],
      'παροργισμός',
    ),
    'χορραθ': (
      [
        ['Querite'],
      ],
      'Χορράθ',
    ),
    'εγκρυφιαν': (
      [
        ['bolo'],
      ],
      'ἐγκρυφίας',
    ),
    'κατετεμνοντο': (
      [
        ['cortar-se'],
      ],
      'κατατέμνω',
    ),
    'εστοιβασεν': (
      [
        ['arrumar'],
      ],
      'στοιβάζω',
    ),
    'εδευτερωσαν': (
      [
        ['duplicar'],
      ],
      'δευτερόω',
    ),
    'τεταραγμενον': (
      [
        ['desgostoso'],
      ],
      'ταράσσω',
    ),
    'ιεζραηλιτην': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλίτης',
    ),
    'πεζοισ': (
      [
        ['soldado'],
      ],
      'πεζός',
    ),
    'εξελθωμεν': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'εξηνεγκασ': (
      [
        ['tirar'],
      ],
      'ἐκφέρω',
    ),
    'κερατιεισ': (
      [
        ['chifrar'],
      ],
      'κερατίζω',
    ),
    'διεσπαρμενον': (
      [
        ['disperso'],
      ],
      'διασπείρω',
    ),
    'εμηρ': (
      [
        ['Amom'],
      ],
      'Ἐμήρ',
    ),
    'ευστοχωσ': (
      [
        ['ao acaso'],
      ],
      'εὐστόχως',
    ),
    'ηνιοχω': (
      [
        ['cocheiro'],
      ],
      'ἡνίοχος',
    ),
    'αζουβα': (
      [
        ['Azuba'],
      ],
      'Ἀζουβά',
    ),
    'εντιμωθητω': (
      [
        ['ser precioso'],
      ],
      'ἐντιμάω',
    ),
    'αφφω': (
      [
        ['também'],
      ],
      'ἀφφώ',
    ),
    'ατεκνουμενη': (
      [
        ['estéril'],
      ],
      'ἀτεκνούμαι',
    ),
    'αποχεεισ': (
      [
        ['derramar'],
      ],
      'ἀποχέω',
    ),
    'λεβητι': (
      [
        ['panela'],
      ],
      'λέβης',
    ),
    'αναγγελειτε': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'παραθεσιν': (
      [
        ['banquete'],
      ],
      'παράθεσις',
    ),
    'επανεπαυετο': (
      [
        ['apoiar'],
      ],
      'ἐπαναπαύω',
    ),
    'επιβατασ': (
      [
        ['cavaleiro'],
      ],
      'ἐπιβάτης',
    ),
    'τριστατην': (
      [
        ['capitão'],
      ],
      'τριστάτης',
    ),
    'βαιθακαδ': (
      [
        ['Bete-Equede'],
      ],
      'Βαιθακάδ',
    ),
    'σαδηρωθ': (
      [
        ['fileira'],
      ],
      'σαδηρώθ',
    ),
    'εκροτησαν': (
      [
        ['bater'],
      ],
      'κροτέω',
    ),
    'τρωγλην': (
      [
        ['buraco'],
      ],
      'τρώγλη',
    ),
    'επισκοπων': (
      [
        ['supervisor'],
      ],
      'ἐπίσκοπος',
    ),
    'τειχισταισ': (
      [
        ['pedreiro'],
      ],
      'τειχιστής',
    ),
    'εξελογιζοντο': (
      [
        ['pedir contas'],
      ],
      'ἐκλογίζομαι',
    ),
    'αμεσσιαν': (
      [
        ['Amasias'],
      ],
      'Ἀμεσσίας',
    ),
    'συμμιξεων': (
      [
        ['refém'],
      ],
      'συμμίξεις',
    ),
    // Lote LXX sem significado (60)
    'χαλια': (
      [
        ['Jecolias'],
      ],
      'Χαλιά',
    ),
    'αφφουσωθ': (
      [
        ['casa separada'],
      ],
      'ἀφφουσωθ',
    ),
    'εξαμηνον': (
      [
        ['de seis meses'],
      ],
      'ἑξάμηνος',
    ),
    'φουλ': (
      [
        ['Pul'],
      ],
      'Φουλ',
    ),
    'φακειασ': (
      [
        ['Pecaías'],
      ],
      'Φακεΐας',
    ),
    'ιερουσα': (
      [
        ['Jerusa'],
      ],
      'Ἰερουσα',
    ),
    'αλαε': (
      [
        ['Hala'],
      ],
      'Ἀλαέ',
    ),
    'τεθλασμενην': (
      [
        ['esmagado'],
      ],
      'θλάω',
    ),
    'τοπαρχου': (
      [
        ['capitão'],
      ],
      'τοπάρχης',
    ),
    'λομνα': (
      [
        ['Libna'],
      ],
      'Λομνά',
    ),
    'θαρακα': (
      [
        ['Tiraca'],
      ],
      'Θαρακά',
    ),
    'ραφεσ': (
      [
        ['Rezefe'],
      ],
      'Ραφές',
    ),
    'ασορδαν': (
      [
        ['Esar-Hadom'],
      ],
      'Ἀσορδάν',
    ),
    'παλαθην': (
      [
        ['pasta de figos'],
      ],
      'παλάθη',
    ),
    'νεχωθα': (
      [
        ['tesouro'],
      ],
      'νεχωθά',
    ),
    'εκληδονιζετο': (
      [
        ['praticar adivinhação'],
      ],
      'κλήδονίζω',
    ),
    'οιωνιζετο': (
      [
        ['observar sinais'],
      ],
      'οἰωνίζω',
    ),
    'εισενεχθεν': (
      [
        ['trazido'],
      ],
      'εἰσφέρω',
    ),
    'ολδαν': (
      [
        ['Hulda'],
      ],
      'Ὀλδάν',
    ),
    'μαζουρωθ': (
      [
        ['planeta'],
      ],
      'μαζουρωθ',
    ),
    'θελητασ': (
      [
        ['disposto'],
      ],
      'θελητής',
    ),
    'προσοχθισματα': (
      [
        ['abominação'],
      ],
      'προσόχθισμα',
    ),
    'εξετυφλωσεν': (
      [
        ['vazar'],
      ],
      'ἐκτυφλόω',
    ),
    'σαβαχα': (
      [
        ['rede'],
      ],
      'σαβαχά',
    ),
    'μαχαθι': (
      [
        ['maacatita'],
      ],
      'Μαχαθί',
    ),
    'ωσαρ': (
      [
        ['Ezer'],
      ],
      'Ὠσάρ',
    ),
    'οζομ': (
      [
        ['Ozém'],
      ],
      'Ὀζόμ',
    ),
    'ιαδαε': (
      [
        ['Jadae'],
      ],
      'Ἰαδαέ',
    ),
    'σαλαδ': (
      [
        ['Selade'],
      ],
      'Σαλάδ',
    ),
    'αφφαιμ': (
      [
        ['Apaim'],
      ],
      'Ἀφφαίμ',
    ),
    'ισεμιηλ': (
      [
        ['Isi'],
      ],
      'Ἰσεμιήλ',
    ),
    'ιωχηλ': (
      [
        ['Jara'],
      ],
      'Ἰωχήλ',
    ),
    'αφαληλ': (
      [
        ['Eflal'],
      ],
      'Ἀφαλήλ',
    ),
    'ιηου': (
      [
        ['Jeú'],
      ],
      'Ἰηοῦ',
    ),
    'σοσομαι': (
      [
        ['Sismai'],
      ],
      'Σοσομαί',
    ),
    'ιερκααν': (
      [
        ['Jorqueão'],
      ],
      'Ἰερκαάν',
    ),
    'ιαδαι': (
      [
        ['Jadai'],
      ],
      'Ἰαδαί',
    ),
    'σαγαφ': (
      [
        ['Saafe'],
      ],
      'Σαγάφ',
    ),
    'μαναθι': (
      [
        ['manaatita'],
      ],
      'Μαναθί',
    ),
    'ναγε': (
      [
        ['Noga'],
      ],
      'Ναγέ',
    ),
    'ναφαγ': (
      [
        ['Nefegue'],
      ],
      'Ναφάγ',
    ),
    'ελιαδα': (
      [
        ['Eliada'],
      ],
      'Ἐλιαδά',
    ),
    'ισαια': (
      [
        ['Jesaías'],
      ],
      'Ἰσαία',
    ),
    'εζρικαμ': (
      [
        ['Azricão'],
      ],
      'Ἐζρικαμ',
    ),
    'οδουια': (
      [
        ['Hodavias'],
      ],
      'Ὀδουιά',
    ),
    'θοαδα': (
      [
        ['Naara'],
      ],
      'Θοαδά',
    ),
    'ασσαθων': (
      [
        ['Estom'],
      ],
      'Ἀσσαθών',
    ),
    'αλα': (
      [
        ['Ela'],
      ],
      'Ἀλά',
    ),
    'αδια': (
      [
        ['judia'],
      ],
      'Ἀδιά',
    ),
    'ισει': (
      [
        ['Issi'],
      ],
      'Ἰσεΐ',
    ),
    'ζωαθ': (
      [
        ['Zoa'],
      ],
      'Ζωάθ',
    ),
    'μιναιουσ': (
      [
        ['meunita'],
      ],
      'Μιναῖοι',
    ),
    'βεηρα': (
      [
        ['Beera'],
      ],
      'Βεηρά',
    ),
    'θαγλαθφαλνασαρ': (
      [
        ['Tiglate-Pileser'],
      ],
      'Θαγλαθφαλνασάρ',
    ),
    'εσδριηλ': (
      [
        ['Ezriel'],
      ],
      'Ἐσδριήλ',
    ),
    'ιεδιηλ': (
      [
        ['Jediael'],
      ],
      'Ἰεδιήλ',
    ),
    'ιωανασ': (
      [
        ['Joanã'],
      ],
      'Ἰωάννης',
    ),
    'ιωσαδακ': (
      [
        ['Jozadaque'],
      ],
      'Ἰωσαδάκ',
    ),
    'μαασια': (
      [
        ['Maaseias'],
      ],
      'Μαασία',
    ),
    'ιεζρια': (
      [
        ['Izraías'],
      ],
      'Ἰεζρία',
    ),
    'ιαουσ': (
      [
        ['Jeús'],
      ],
      'Ἰαοῦς',
    ),
    'ουλαμ': (
      [
        ['Ulão'],
      ],
      'Οὐλάμ',
    ),
    'εζερ': (
      [
        ['Ezer'],
      ],
      'Ἐζέρ',
    ),
    'ραφη': (
      [
        ['Rafa'],
      ],
      'Ῥαφή',
    ),
    'ιησουε': (
      [
        ['Josué'],
      ],
      'Ἰησουέ',
    ),
    'σωφα': (
      [
        ['Zofa'],
      ],
      'Σωφά',
    ),
    'ωσιμ': (
      [
        ['Husim'],
      ],
      'Ὠσίμ',
    ),
    'σαβια': (
      [
        ['Zíbia'],
      ],
      'Σαβιά',
    ),
    'αλφααλ': (
      [
        ['Elpaal'],
      ],
      'Ἀλφαάλ',
    ),
    'σωσηκ': (
      [
        ['Sasaque'],
      ],
      'Σωσήκ',
    ),
    'ελεηλ': (
      [
        ['Eliel'],
      ],
      'Ἐλεήλ',
    ),
    'γεδουρ': (
      [
        ['Gedor'],
      ],
      'Γεδουρ',
    ),
    'μακαλωθ': (
      [
        ['Miclote'],
      ],
      'Μακαλώθ',
    ),
    'μεριβααλ': (
      [
        ['Meribe-Baal'],
      ],
      'Μεριβαάλ',
    ),
    'μιχια': (
      [
        ['Mica'],
      ],
      'Μιχιά',
    ),
    'ιωιαδα': (
      [
        ['Joiada'],
      ],
      'Ἰωιάδα',
    ),
    'μαισα': (
      [
        ['Moza'],
      ],
      'Μαισά',
    ),
    // Lote LXX sem significado (61)
    'οσσα': (
      [
        ['Hosa'],
      ],
      'Ὀσσᾶ',
    ),
    'κοριται': (
      [
        ['coreíta'],
      ],
      'Κορῖται',
    ),
    'παστοφοριων': (
      [
        ['câmara'],
      ],
      'παστοφόριον',
    ),
    'μακελλωθ': (
      [
        ['Miclote'],
      ],
      'Μακελλώθ',
    ),
    'ισβααλ': (
      [
        ['Esbaal'],
      ],
      'Ἰσβαάλ',
    ),
    'μαριβααλ': (
      [
        ['Meribe-Baal'],
      ],
      'Μαριβαάλ',
    ),
    'ιαδα': (
      [
        ['Jadá'],
      ],
      'Ἰαδά',
    ),
    'μασα': (
      [
        ['Moza'],
      ],
      'Μασά',
    ),
    'εσδρικαμ': (
      [
        ['Azricão'],
      ],
      'Ἐσδρικαμ',
    ),
    'αχαμανι': (
      [
        ['Hacomoni'],
      ],
      'Ἀχαμανί',
    ),
    'φελωνι': (
      [
        ['pelonita'],
      ],
      'Φελωνί',
    ),
    'εκκησ': (
      [
        ['Iquês'],
      ],
      'Ἐκκῆς',
    ),
    'ιεθηρι': (
      [
        ['itrita'],
      ],
      'Ἰεθηρί',
    ),
    'σωκλαγ': (
      [
        ['Ziclague'],
      ],
      'Σωκλάγ',
    ),
    'αυλωνασ': (
      [
        ['vale'],
      ],
      'αὐλών',
    ),
    'ενεδυσε': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'ιωζαβαθ': (
      [
        ['Jozabade'],
      ],
      'Ἰωζαβάθ',
    ),
    'δορασιν': (
      [
        ['lança'],
      ],
      'δόρυ',
    ),
    'υπολελειμμενουσ': (
      [
        ['restante'],
      ],
      'ὑπολείπω',
    ),
    'διακοπη': (
      [
        ['brecha'],
      ],
      'διακοπή',
    ),
    'απιων': (
      [
        ['amoreira'],
      ],
      'ἀπίων',
    ),
    'ωνι': (
      [
        ['Uni'],
      ],
      'Ὠνί',
    ),
    'χωνενια': (
      [
        ['Quenanias'],
      ],
      'Χωνενία',
    ),
    'δευτερευων': (
      [
        ['segundo'],
      ],
      'δευτερεύων',
    ),
    'πονηρευεσθε': (
      [
        ['praticar o mal'],
      ],
      'πονηρεύομαι',
    ),
    'βομβησει': (
      [
        ['rugir'],
      ],
      'βομβέω',
    ),
    'θωα': (
      [
        ['Toí'],
      ],
      'Θωά',
    ),
    'σωφαχ': (
      [
        ['Sofa'],
      ],
      'Σωφάχ',
    ),
    'πριοσιν': (
      [
        ['serra'],
      ],
      'πρίων',
    ),
    'απογονοσ': (
      [
        ['descendente'],
      ],
      'ἀπόγονος',
    ),
    'καταναλωσεν': (
      [
        ['consumir'],
      ],
      'καταναλίσκω',
    ),
    'κολεον': (
      [
        ['bainha'],
      ],
      'κολεός',
    ),
    'λατομουσ': (
      [
        ['pedreiro'],
      ],
      'λατόμος',
    ),
    'ξυστουσ': (
      [
        ['lavrado'],
      ],
      'ξυστός',
    ),
    'υπεταγη': (
      [
        ['sujeitar'],
      ],
      'ὑποτάσσω',
    ),
    'ζεθομ': (
      [
        ['Zetã'],
      ],
      'Ζεθόμ',
    ),
    'βερια': (
      [
        ['Beria'],
      ],
      'Βερία',
    ),
    'αμαδια': (
      [
        ['Amarias'],
      ],
      'Ἀμαδιά',
    ),
    'εδερ': (
      [
        ['Eder'],
      ],
      'Ἐδέρ',
    ),
    'μιαμιν': (
      [
        ['Mijamim'],
      ],
      'Μιαμίν',
    ),
    'βουκιασ': (
      [
        ['Buquias'],
      ],
      'Βουκίας',
    ),
    'αζαραηλ': (
      [
        ['Azarel'],
      ],
      'Ἀζαραήλ',
    ),
    'γοδολλαθι': (
      [
        ['Gedalias'],
      ],
      'Γοδολλαθί',
    ),
    'ρωμεμθι‐ωδ': (
      [
        ['Romamti-Ezer'],
      ],
      'Ρωμεμθι‐ωδ',
    ),
    'ιεσβακασα': (
      [
        ['Jesbaquasa'],
      ],
      'Ἰεσβακασά',
    ),
    'μεαζωθ': (
      [
        ['Maaziote'],
      ],
      'Μεαζώθ',
    ),
    'δυνατωσ': (
      [
        ['poderosamente'],
      ],
      'δυνατῶς',
    ),
    'εσεφιν': (
      [
        ['depósito'],
      ],
      'εσεφίν',
    ),
    'ζαβδιηλ': (
      [
        ['Zabdiel'],
      ],
      'Ζαβδιήλ',
    ),
    'προθυμουμενοσ': (
      [
        ['disposto'],
      ],
      'προθυμέομαι',
    ),
    'νωτοφορων': (
      [
        ['carregador'],
      ],
      'νωτοφόρος',
    ),
    'οροφωματα': (
      [
        ['teto'],
      ],
      'ὄροφος',
    ),
    'βλαστουσ': (
      [
        ['flor'],
      ],
      'βλαστός',
    ),
    'γωλαθ': (
      [
        ['globo'],
      ],
      'γωλάθ',
    ),
    'συναχθεντασ': (
      [
        ['ajuntado'],
      ],
      'συνάγω',
    ),
    'πελτασται': (
      [
        ['escudeiro'],
      ],
      'πελταστής',
    ),
    'μαρισησ': (
      [
        ['Maresa'],
      ],
      'Μαρίσης',
    ),
    'εμπιστευσατε': (
      [
        ['crer'],
      ],
      'ἐμπιστεύω',
    ),
    'μαασαιαν': (
      [
        ['Maaseias'],
      ],
      'Μαασαίαν',
    ),
    'ενεχειρησεν': (
      [
        ['empreender'],
      ],
      'ἐνεχειρέω',
    ),
    'αχουχ': (
      [
        ['espinheiro'],
      ],
      'ἀχούχ',
    ),
    'επεσκευασεν': (
      [
        ['reparar'],
      ],
      'ἐπισκευάζω',
    ),
    'συρισμον': (
      [
        ['assobio'],
      ],
      'συρισμός',
    ),
    'απηρξατο': (
      [
        ['dar'],
      ],
      'ἀπάρχω',
    ),
    'σωρουσ': (
      [
        ['montão'],
      ],
      'σωρός',
    ),
    'εμφραξαι': (
      [
        ['tapar'],
      ],
      'ἐμφράσσω',
    ),
    'πρεσβευταισ': (
      [
        ['embaixador'],
      ],
      'πρέσβυς',
    ),
    'ωπτησαν': (
      [
        ['assar'],
      ],
      'ὀπτάω',
    ),
    'ληστηρια': (
      [
        ['bando'],
      ],
      'λῃστήριον',
    ),
    'ιεροδουλοισ': (
      [
        ['servo do templo'],
      ],
      'ἱερόδουλος',
    ),
    'μεριδαρχιαν': (
      [
        ['divisão'],
      ],
      'μεριδαρχία',
    ),
    'ευπρεπωσ': (
      [
        ['em ordem'],
      ],
      'εὐπρεπῶς',
    ),
    'μεριδαρχιασ': (
      [
        ['divisão'],
      ],
      'μεριδαρχία',
    ),
    'δυσσεβειασ': (
      [
        ['impiedade'],
      ],
      'δυσσέβεια',
    ),
    'ρηθεντων': (
      [
        ['falado'],
      ],
      'ῥηθέν',
    ),
    'κατασταντεσ': (
      [
        ['estabelecer-se'],
      ],
      'καθίστημι',
    ),
    'σαναβασσαρω': (
      [
        ['Sanabassar'],
      ],
      'Σαναβασσάρ',
    ),
    'κοιλη': (
      [
        ['Síria'],
      ],
      'Κοίλη',
    ),
    'αποστατιν': (
      [
        ['rebelde'],
      ],
      'ἀποστάτης',
    ),
    'υπομεινωσιν': (
      [
        ['suportar'],
      ],
      'ὑπομένω',
    ),
    'υπομνηματισμοισ': (
      [
        ['registro'],
      ],
      'ὑπομνηματισμός',
    ),
    // Lote LXX sem significado (62)
    'αποστατισ': (
      [
        ['rebelde'],
      ],
      'ἀποστάτης',
    ),
    'σωματοφυλακεσ': (
      [
        ['guarda-costas'],
      ],
      'σωματοφύλαξ',
    ),
    'χρυσωμασιν': (
      [
        ['de ouro'],
      ],
      'χρυσώμα',
    ),
    'εξεχωρισεν': (
      [
        ['apartar'],
      ],
      'ἐκχωρίζω',
    ),
    'αφορολογητον': (
      [
        ['isento de tributo'],
      ],
      'ἀφορολόγητος',
    ),
    'εκωθωνιζοντο': (
      [
        ['beber'],
      ],
      'κοθωνίζω',
    ),
    'νισαν': (
      [
        ['Nisã'],
      ],
      'Νισάν',
    ),
    'ασιφα': (
      [
        ['Asifa'],
      ],
      'Ἀσιφά',
    ),
    'ατιφα': (
      [
        ['Hatifa'],
      ],
      'Ἀτιφά',
    ),
    'επικειμενα': (
      [
        ['opressor'],
      ],
      'ἐπίκειμαι',
    ),
    'ξυστων': (
      [
        ['lavrado'],
      ],
      'ξυστός',
    ),
    'προσταξαντοσ': (
      [
        ['ordenar'],
      ],
      'προστάσσω',
    ),
    'αφηγουμενουσ': (
      [
        ['líder'],
      ],
      'ἀφηγοῦμαι',
    ),
    'ολοσχερωσ': (
      [
        ['completamente'],
      ],
      'ὁλοσχερῶς',
    ),
    'φυλαρχων': (
      [
        ['chefe'],
      ],
      'φύλαρχος',
    ),
    'αμαριου': (
      [
        ['Amarias'],
      ],
      'Ἀμαρίου',
    ),
    'ιεροψαλτων': (
      [
        ['cantor do templo'],
      ],
      'ἱεροψάλτης',
    ),
    'ιεροδουλων': (
      [
        ['servo do templo'],
      ],
      'ἱερόδουλος',
    ),
    'ζαθοησ': (
      [
        ['Zatu'],
      ],
      'Ζαθοης',
    ),
    'ιεζηλου': (
      [
        ['Jeiel'],
      ],
      'Ἰεζηλού',
    ),
    'ακαταν': (
      [
        ['Hacatã'],
      ],
      'Ἀκατάν',
    ),
    'βαγο': (
      [
        ['Bigvai'],
      ],
      'Βαγώ',
    ),
    'ουθι': (
      [
        ['Utai'],
      ],
      'Οὐθί',
    ),
    'ωσαιαν': (
      [
        ['Jesaías'],
      ],
      'Ὠσαίαν',
    ),
    'χρυσωματα': (
      [
        ['vaso de ouro'],
      ],
      'χρυσώμα',
    ),
    'διερρηγμενα': (
      [
        ['rasgado'],
      ],
      'διαρρήγνυμι',
    ),
    'παρεδοθημεν': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'ιεζιασ': (
      [
        ['Jazaías'],
      ],
      'Ἰεζίας',
    ),
    'σαββαταιοσ': (
      [
        ['Sabateu'],
      ],
      'Σαββαταῖος',
    ),
    'ιωζαβδοσ': (
      [
        ['Jozabade'],
      ],
      'Ἰωζάβδος',
    ),
    'καλιτασ': (
      [
        ['Quelita'],
      ],
      'Καλίτας',
    ),
    'ιερεμωθ': (
      [
        ['Jeremote'],
      ],
      'Ἰερεμώθ',
    ),
    'βαανι': (
      [
        ['Bani'],
      ],
      'Βαανί',
    ),
    'ιουηλ': (
      [
        ['Joel'],
      ],
      'Ἰουήλ',
    ),
    'ιωσηποσ': (
      [
        ['José'],
      ],
      'Ἰώσηπος',
    ),
    'λιπασματα': (
      [
        ['gordura'],
      ],
      'λίπασμα',
    ),
    'γλυκασματα': (
      [
        ['doçura'],
      ],
      'γλύκασμα',
    ),
    'ψυκτηρεσ': (
      [
        ['bacia'],
      ],
      'ψυκτήρ',
    ),
    'ζακχου': (
      [
        ['Zacai'],
      ],
      'Ζακχού',
    ),
    'αδιν': (
      [
        ['Adim'],
      ],
      'Ἀδίν',
    ),
    'νετωφα': (
      [
        ['Netofá'],
      ],
      'Νετωφά',
    ),
    'καφιρα': (
      [
        ['Quefira'],
      ],
      'Καφιρά',
    ),
    'αραμα': (
      [
        ['Ramá'],
      ],
      'Ἀραμά',
    ),
    'ναβου': (
      [
        ['Nebo'],
      ],
      'Ναβού',
    ),
    'τελμων': (
      [
        ['Talmom'],
      ],
      'Τελμών',
    ),
    'ατιτα': (
      [
        ['Hatita'],
      ],
      'Ἀτιτά',
    ),
    'ναθιναιοι': (
      [
        ['servo do templo'],
      ],
      'ναθιναῖος',
    ),
    'σουια': (
      [
        ['Sia'],
      ],
      'Σουιά',
    ),
    'φαδων': (
      [
        ['Padom'],
      ],
      'Φαδών',
    ),
    'ρασων': (
      [
        ['Rezim'],
      ],
      'Ρασών',
    ),
    'βακβουκ': (
      [
        ['Bacbuque'],
      ],
      'Βακβούκ',
    ),
    'αρουρ': (
      [
        ['Harur'],
      ],
      'Ἀρούρ',
    ),
    'αρησα': (
      [
        ['Harsa'],
      ],
      'Ἀρησά',
    ),
    'βαρκουσ': (
      [
        ['Barcos'],
      ],
      'Βάρκους',
    ),
    'θελμελεθ': (
      [
        ['Tel-Melá'],
      ],
      'Θελμελέθ',
    ),
    'χαρουβ': (
      [
        ['Harsa'],
      ],
      'Χαρούβ',
    ),
    'βερζελλαι': (
      [
        ['Barzilai'],
      ],
      'Βερζελλαί',
    ),
    'ηγχιστευθησαν': (
      [
        ['excluir'],
      ],
      'ἀγχιστεύω',
    ),
    'αθερσαθα': (
      [
        ['governador'],
      ],
      'Ἀθερσαθά',
    ),
    'ασουηρου': (
      [
        ['Assuero'],
      ],
      'Ἀσουήρου',
    ),
    'ταβεηλ': (
      [
        ['Tabeel'],
      ],
      'Ταβεήλ',
    ),
    'φυγαδια': (
      [
        ['fugitivo'],
      ],
      'φυγάδιον',
    ),
    'κακοποιησιν': (
      [
        ['prejuízo'],
      ],
      'κακοποίησις',
    ),
    'αφαρσαχαιοι': (
      [
        ['afarsaquita'],
      ],
      'Ἀφαρσαχαῖοι',
    ),
    'βαδων': (
      [
        ['bato'],
      ],
      'βάδος',
    ),
    'σαχανια': (
      [
        ['Secanias'],
      ],
      'Σαχανία',
    ),
    'ζαβδια': (
      [
        ['Zabdias'],
      ],
      'Ζαβδία',
    ),
    'αουε': (
      [
        ['Ava'],
      ],
      'Αουέ',
    ),
    'μακρυμμασιν': (
      [
        ['mistura'],
      ],
      'μακρύμμασις',
    ),
    'χανανι': (
      [
        ['Hanani'],
      ],
      'Χανανί',
    ),
    'παρηχθη': (
      [
        ['misturar'],
      ],
      'παράγω',
    ),
    'επαλλομην': (
      [
        ['ficar perplexo'],
      ],
      'ἐπάλλομαι',
    ),
    'ηρεμαζων': (
      [
        ['perplexo'],
      ],
      'ἠρεμάζω',
    ),
    'ιαζια': (
      [
        ['Jazaías'],
      ],
      'Ἰαζία',
    ),
    'μαασηα': (
      [
        ['Maaseias'],
      ],
      'Μαασηά',
    ),
    'μασαια': (
      [
        ['Maaseias'],
      ],
      'Μασαία',
    ),
    'φασουρ': (
      [
        ['Pasur'],
      ],
      'Φασούρ',
    ),
    'κωλια': (
      [
        ['Quelita'],
      ],
      'Κωλία',
    ),
    'αχαλια': (
      [
        ['Hacalias'],
      ],
      'Ἀχαλιά',
    ),
    'αρωνι': (
      [
        ['horonita'],
      ],
      'Ἀρωνί',
    ),
    'αραβι': (
      [
        ['árabe'],
      ],
      'Ἀραβί',
    ),
    'ιχθυηραν': (
      [
        ['do peixe'],
      ],
      'ἰχθυηρός',
    ),
    'θεκωιν': (
      [
        ['tecoíta'],
      ],
      'Θεκωίν',
    ),
    'μεραμωθ': (
      [
        ['Meremote'],
      ],
      'Μεραμώθ',
    ),
    'ροποπωλαι': (
      [
        ['mercador'],
      ],
      'ῥοπόλης',
    ),
    'παραταξασθε': (
      [
        ['lutar'],
      ],
      'παρατάσσω',
    ),
    'εκτετιναγμενων': (
      [
        ['equipado'],
      ],
      'ἐκτινάσσω',
    ),
    'εζωσμενοσ': (
      [
        ['cingido'],
      ],
      'ζώννυμι',
    ),
    // Lote LXX sem significado (63)
    'απαιτησει': (
      [
        ['exigir'],
      ],
      'ἀπαιτέω',
    ),
    'συναχθωμεν': (
      [
        ['encontrar-se'],
      ],
      'συνάγω',
    ),
    'ελουλ': (
      [
        ['Elul'],
      ],
      'Ἐλούλ',
    ),
    'ηδιν': (
      [
        ['Adim'],
      ],
      'Ἡδίν',
    ),
    'αριφ': (
      [
        ['Ara'],
      ],
      'Ἀρίφ',
    ),
    'γαδηλ': (
      [
        ['Gidel'],
      ],
      'Γαδήλ',
    ),
    'βησι': (
      [
        ['Besai'],
      ],
      'Βησί',
    ),
    'χοθωνωθ': (
      [
        ['veste'],
      ],
      'χοθωνώθ',
    ),
    'συνετιζοντεσ': (
      [
        ['ensinar'],
      ],
      'συνίημι',
    ),
    'συνετισαι': (
      [
        ['instruir'],
      ],
      'συνίημι',
    ),
    'γαναθων': (
      [
        ['Ginetom'],
      ],
      'Γαναθών',
    ),
    'ιωριβ': (
      [
        ['Joiada'],
      ],
      'Ἰωρίβ',
    ),
    'μαριωθ': (
      [
        ['Meraiote'],
      ],
      'Μαριώθ',
    ),
    'βεηρσαβεε': (
      [
        ['Berseba'],
      ],
      'Βεηρσαβέε',
    ),
    'ιωαδα': (
      [
        ['Joiada'],
      ],
      'Ἰωαδά',
    ),
    'περσου': (
      [
        ['persa'],
      ],
      'Πέρσης',
    ),
    'μαασιασ': (
      [
        ['Maaseias'],
      ],
      'Μαασίας',
    ),
    'νισα': (
      [
        ['Nisã'],
      ],
      'Νισά',
    ),
    'θαρρα': (
      [
        ['Tarra'],
      ],
      'Θαρρά',
    ),
    'ποικιλωσ': (
      [
        ['variadamente'],
      ],
      'ποικίλως',
    ),
    'μουχαιοσ': (
      [
        ['Memução'],
      ],
      'Μουχαῖος',
    ),
    'λοιπη': (
      [
        ['restante'],
      ],
      'λοιπός',
    ),
    'βιβλιαφορων': (
      [
        ['mensageiro'],
      ],
      'βιβλιαφόρος',
    ),
    'φειδουσ': (
      [
        ['misericórdia'],
      ],
      'φειδώ',
    ),
    'δυσμενεισ': (
      [
        ['inimigo'],
      ],
      'δυσμενής',
    ),
    'εντειλασθαι': (
      [
        ['ordenar'],
      ],
      'ἐντέλλομαι',
    ),
    'αχραθαιοσ': (
      [
        ['Hataque'],
      ],
      'Ἀχραθαῖος',
    ),
    'ηδυσματων': (
      [
        ['especiaria'],
      ],
      'ἡδύσμα',
    ),
    'απηλπισμενων': (
      [
        ['desesperado'],
      ],
      'ἀπελπίζω',
    ),
    'ζωσαρα': (
      [
        ['Zeres'],
      ],
      'Ζωσαρά',
    ),
    'απεσταλμενα': (
      [
        ['enviado'],
      ],
      'ἀποστέλλω',
    ),
    'υποτεταγμενουσ': (
      [
        ['sujeito'],
      ],
      'ὑποτάσσω',
    ),
    'ανοσιωσ': (
      [
        ['impiamente'],
      ],
      'ἀνοσίως',
    ),
    'επετηδευσεν': (
      [
        ['tentar'],
      ],
      'ἐπιτηδεύω',
    ),
    'αποδοντοσ': (
      [
        ['dar'],
      ],
      'ἀποδίδωμι',
    ),
    'επεχειρησεν': (
      [
        ['tentar'],
      ],
      'ἐπιχειρέω',
    ),
    'βεκτιλεθ': (
      [
        ['Bectile'],
      ],
      'Βεκτιλέθ',
    ),
    'επρονομευσεν': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    'βεβηλωσεωσ': (
      [
        ['profanação'],
      ],
      'βεβήλωσις',
    ),
    'ολοφερνη': (
      [
        ['Holofernes'],
      ],
      'Ὀλοφέρνης',
    ),
    'υπερασπιση': (
      [
        ['defender'],
      ],
      'ὑπερασπίζω',
    ),
    'εμεγαλορρημονησεν': (
      [
        ['vangloriar-se'],
      ],
      'μεγαλορρημονέω',
    ),
    'κορυφαισ': (
      [
        ['cume'],
      ],
      'κορυφή',
    ),
    'ωλιγοψυχησαν': (
      [
        ['desanimar'],
      ],
      'ὀλιγοψυχέω',
    ),
    'χαβριν': (
      [
        ['Cabri'],
      ],
      'Χαβρίν',
    ),
    'προνομευθησεται': (
      [
        ['saquear'],
      ],
      'προνομεύω',
    ),
    'πανουργευματα': (
      [
        ['astúcia'],
      ],
      'πανουργεύμα',
    ),
    'οπηνικα': (
      [
        ['quando'],
      ],
      'ὁπηνίκα',
    ),
    'αργυρωματα': (
      [
        ['peça de prata'],
      ],
      'ἀργύρωμα',
    ),
    'εβραιαν': (
      [
        ['hebreia'],
      ],
      'Ἑβραία',
    ),
    'υπεδεξαντο': (
      [
        ['receber'],
      ],
      'ὑποδέχομαι',
    ),
    'θυρσουσ': (
      [
        ['tirso'],
      ],
      'θύρσος',
    ),
    'επανιστανομενοισ': (
      [
        ['levantar-se'],
      ],
      'ἐπανίστημι',
    ),
    'τωβιηλ': (
      [
        ['Tobiel'],
      ],
      'Τωβιήλ',
    ),
    'αδουηλ': (
      [
        ['Aduel'],
      ],
      'Ἀδουήλ',
    ),
    'κυδιωσ': (
      [
        ['Quedes'],
      ],
      'Κυδιώς',
    ),
    'εκλεγεισησ': (
      [
        ['eleita'],
      ],
      'ἐκλέγω',
    ),
    'γαβρι': (
      [
        ['Gabrias'],
      ],
      'Γαβρί',
    ),
    'αναηλ': (
      [
        ['Anael'],
      ],
      'Ἀναήλ',
    ),
    'εκλογιστιαν': (
      [
        ['administração'],
      ],
      'ἐκλογιστία',
    ),
    'αχιχαροσ': (
      [
        ['Aquiacharo'],
      ],
      'Ἀχίχαρος',
    ),
    'ελυμαιδα': (
      [
        ['Elimaida'],
      ],
      'Ἐλυμαΐδα',
    ),
    'ηριθευετο': (
      [
        ['tecer'],
      ],
      'ἠριθεύω',
    ),
    'ιστον': (
      [
        ['tear'],
      ],
      'ἱστός',
    ),
    'απεκτεννεν': (
      [
        ['matar'],
      ],
      'ἀποκτείνω',
    ),
    'εντεταλσαι': (
      [
        ['mandar'],
      ],
      'ἐντέλλομαι',
    ),
    'εχαιρετισεν': (
      [
        ['saudar'],
      ],
      'χαιρετίζω',
    ),
    'οσφρανθησεται': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'συνεποδισεν': (
      [
        ['amarrar'],
      ],
      'συγκαταποδίζω',
    ),
    'συγκαταγηρασαι': (
      [
        ['envelhecer juntos'],
      ],
      'συγκαταγηράω',
    ),
    'χωσαι': (
      [
        ['sepultar'],
      ],
      'χώω',
    ),
    'ραγασ': (
      [
        ['Rages'],
      ],
      'Ῥάγας',
    ),
    'θυλακια': (
      [
        ['bolsa'],
      ],
      'θυλάκιον',
    ),
    'προδραμωμεν': (
      [
        ['correr'],
      ],
      'προτρέχω',
    ),
    'προσενοησεν': (
      [
        ['observar'],
      ],
      'προσνοέω',
    ),
    'τωβισ': (
      [
        ['Tobit'],
      ],
      'Τωβίς',
    ),
    'κανθων': (
      [
        ['canto'],
      ],
      'κανθός',
    ),
    'εκατεραισ': (
      [
        ['ambos'],
      ],
      'ἑκάτερος',
    ),
    'συμπαρημην': (
      [
        ['estar presente'],
      ],
      'συμπαραγίνομαι',
    ),
    'εξωμολογουντο': (
      [
        ['confessar'],
      ],
      'ἐξομολογέω',
    ),
    'αγαλλιασαι': (
      [
        ['alegrar-se'],
      ],
      'ἀγαλλιάω',
    ),
    'προμαχωνεσ': (
      [
        ['ameia'],
      ],
      'προμαχών',
    ),
    'ψηφολογηθησονται': (
      [
        ['pavimentar'],
      ],
      'ψηφολογέω',
    ),
    'κατηνεχθη': (
      [
        ['levar'],
      ],
      'καταφέρω',
    ),
    'τυραννων': (
      [
        ['tirano'],
      ],
      'τύραννος',
    ),
    'εξουδενωσιν': (
      [
        ['desprezo'],
      ],
      'ἐξουδένωσις',
    ),
    'υεια': (
      [
        ['porco'],
      ],
      'ὕεια',
    ),
    'κρυφοισ': (
      [
        ['esconderijo'],
      ],
      'κρύφος',
    ),
    'αυαραν': (
      [
        ['Avarã'],
      ],
      'Αὐαράν',
    ),
    'αδοξοσ': (
      [
        ['sem honra'],
      ],
      'ἄδοξος',
    ),
    // Lote LXX sem significado (64)
    'αφηρεθη': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'ακριτωσ': (
      [
        ['injustamente'],
      ],
      'ἀκρίτως',
    ),
    'ανταποδοτε': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'απολλυμενουσ': (
      [
        ['perecer'],
      ],
      'ἀπόλλυμι',
    ),
    'ενηλατο': (
      [
        ['lançar-se'],
      ],
      'ἐννήλατο',
    ),
    'δορυμενουσ': (
      [
        ['Dorímenes'],
      ],
      'Δορυμένης',
    ),
    'εξεπετασαν': (
      [
        ['abrir'],
      ],
      'ἐκπετάννυμι',
    ),
    'ιαμνειασ': (
      [
        ['Jâmnia'],
      ],
      'Ἰαμνεία',
    ),
    'τετροπωνται': (
      [
        ['derrotar'],
      ],
      'τρέπω',
    ),
    'ενεκαινισθη': (
      [
        ['dedicar'],
      ],
      'ἐγκαινίζω',
    ),
    'ενεπυρισε': (
      [
        ['queimar'],
      ],
      'ἐμπυρίζω',
    ),
    'επισυνηγμενα': (
      [
        ['reunido'],
      ],
      'ἐπισυνάγω',
    ),
    'συνειλημμενοι': (
      [
        ['aprisionado'],
      ],
      'συλλαμβάνω',
    ),
    'χασφω': (
      [
        ['Casfor'],
      ],
      'Χασφώ',
    ),
    'οκτακισχιλιουσ': (
      [
        ['oito mil'],
      ],
      'ὀκτακισχίλιοι',
    ),
    'ανδραγαθησαι': (
      [
        ['fazer proezas'],
      ],
      'ἀνδραγαθέω',
    ),
    'ανδρωδωσ': (
      [
        ['corajosamente'],
      ],
      'ἀνδρωδῶς',
    ),
    'βαιθζαχαρια': (
      [
        ['Bete-Zacarias'],
      ],
      'Βαιθζαχαρία',
    ),
    'ασιδαιοι': (
      [
        ['assideu'],
      ],
      'Ἀσιδαῖος',
    ),
    'κατηγορησεν': (
      [
        ['acusar'],
      ],
      'κατηγορέω',
    ),
    'συμμαχουσ': (
      [
        ['aliado'],
      ],
      'σύμμαχος',
    ),
    'καταλιπωμεν': (
      [
        ['deixar'],
      ],
      'καταλείπω',
    ),
    'θρουσ': (
      [
        ['ruído'],
      ],
      'θροῦς',
    ),
    'ενεποδισθη': (
      [
        ['impedir'],
      ],
      'ἐμποδίζω',
    ),
    'βαιθβασι': (
      [
        ['Bete-Basi'],
      ],
      'Βαιθβασι',
    ),
    'εξηκοστω': (
      [
        ['sexagésimo'],
      ],
      'ἑξηκοστός',
    ),
    'προφθασωμεν': (
      [
        ['antecipar'],
      ],
      'προφθάνω',
    ),
    'αφησομεν': (
      [
        ['deixar'],
      ],
      'ἀφίημι',
    ),
    'σαμαριτιδοσ': (
      [
        ['Samaria'],
      ],
      'Σαμαρῖτις',
    ),
    'προστεθεντασ': (
      [
        ['acrescentar'],
      ],
      'προστίθημι',
    ),
    'καταγελωτα': (
      [
        ['zombaria'],
      ],
      'καταγέλωτος',
    ),
    'εμπεπυρισμενον': (
      [
        ['queimado'],
      ],
      'ἐμπυρίζω',
    ),
    'αφελομενοσ': (
      [
        ['tirar'],
      ],
      'ἀφαιρεῖ',
    ),
    'λασθενει': (
      [
        ['Lastenes'],
      ],
      'Λασθένης',
    ),
    'ανθειστηκει': (
      [
        ['resistir'],
      ],
      'ἀνθίστημι',
    ),
    'αψαλωμου': (
      [
        ['Absalão'],
      ],
      'Ἀψαλώμ',
    ),
    'νουμηνιον': (
      [
        ['Numênio'],
      ],
      'Νουμήνιος',
    ),
    'προσωχυρωσεν': (
      [
        ['fortificar'],
      ],
      'προοχυρόω',
    ),
    'ανανεουμενοι': (
      [
        ['renovar'],
      ],
      'ἀνανεόω',
    ),
    'συμμαχοι': (
      [
        ['aliado'],
      ],
      'σύμμαχος',
    ),
    'εξεσται': (
      [
        ['permitir-se'],
      ],
      'ἔξεστιν',
    ),
    'κατεσκευασασ': (
      [
        ['preparar'],
      ],
      'κατασκευάζω',
    ),
    'παραδοτε': (
      [
        ['entregar'],
      ],
      'παραδίδωμι',
    ),
    'χρυσωματων': (
      [
        ['de ouro'],
      ],
      'χρυσώμα',
    ),
    'κενδεβαιον': (
      [
        ['Cendebeus'],
      ],
      'Κενδεβαῖος',
    ),
    'αβουβου': (
      [
        ['Abubo'],
      ],
      'Ἀβούβ',
    ),
    'σαβατ': (
      [
        ['Sebate'],
      ],
      'Σαβάτ',
    ),
    'παραταξαμενουσ': (
      [
        ['lutar'],
      ],
      'παρατάσσομαι',
    ),
    'φατνωματοσ': (
      [
        ['teto'],
      ],
      'φατνώμα',
    ),
    'προσδεξαι': (
      [
        ['aceitar'],
      ],
      'προσδέχομαι',
    ),
    'ανηλωθη': (
      [
        ['consumir'],
      ],
      'ἀναλίσκω',
    ),
    'περιλειπομενον': (
      [
        ['restante'],
      ],
      'περιλείπω',
    ),
    'φιλοτιμωσ': (
      [
        ['corajosamente'],
      ],
      'φιλοτίμως',
    ),
    'δυσχερειαν': (
      [
        ['dificuldade'],
      ],
      'δυσχέρεια',
    ),
    'επιτομησ': (
      [
        ['resumo'],
      ],
      'ἐπιτομή',
    ),
    'ραδιον': (
      [
        ['fácil'],
      ],
      'ῥᾴδιος',
    ),
    'συντομον': (
      [
        ['breve'],
      ],
      'σύντομος',
    ),
    'λεξεωσ': (
      [
        ['expressão'],
      ],
      'λέξις',
    ),
    'προσηγγειλεν': (
      [
        ['informar'],
      ],
      'προσαγγέλλω',
    ),
    'διεσαφησεν': (
      [
        ['explicar'],
      ],
      'διασαφέω',
    ),
    'δυσσεβησ': (
      [
        ['ímpio'],
      ],
      'δυσσεβής',
    ),
    'σωα': (
      [
        ['seguro'],
      ],
      'σῶος',
    ),
    'αγεληδον': (
      [
        ['em bando'],
      ],
      'ἀγεληδόν',
    ),
    'τραπηναι': (
      [
        ['tornar-se'],
      ],
      'τρέπω',
    ),
    'διαπρεπεισ': (
      [
        ['distinto'],
      ],
      'διαπρεπής',
    ),
    'εκατερου': (
      [
        ['ambos'],
      ],
      'ἑκάτερος',
    ),
    'ομοεθνων': (
      [
        ['compatriota'],
      ],
      'ὁμοεθνής',
    ),
    'μενεσθεωσ': (
      [
        ['Menesteu'],
      ],
      'Μενεσθεύς',
    ),
    'ομοφυλουσ': (
      [
        ['compatriota'],
      ],
      'ὁμόφυλος',
    ),
    'ακροπολιν': (
      [
        ['cidadela'],
      ],
      'ἀκρόπολις',
    ),
    'φιλομητοροσ': (
      [
        ['Filometor'],
      ],
      'Φιλομήτωρ',
    ),
    'μεγαλομερωσ': (
      [
        ['grandemente'],
      ],
      'μεγαλομερῶς',
    ),
    'επεγνωκωσ': (
      [
        ['conhecer'],
      ],
      'ἐπιγινώσκω',
    ),
    'εδειναζον': (
      [
        ['indignar-se'],
      ],
      'δεινάζω',
    ),
    'εδυσφορουν': (
      [
        ['inquietar-se'],
      ],
      'δυσφορέω',
    ),
    'ψυχικωσ': (
      [
        ['profundamente'],
      ],
      'ψυχικῶς',
    ),
    'ευταξιαν': (
      [
        ['boa ordem'],
      ],
      'εὐταξία',
    ),
    'αξιαν': (
      [
        ['merecido'],
      ],
      'ἀξία',
    ),
    'λυσιμαχου': (
      [
        ['Lisímaco'],
      ],
      'Λυσιμάχος',
    ),
    'διαδοθεισησ': (
      [
        ['espalhar'],
      ],
      'διαδίδωμι',
    ),
    'μεγαλοπρεπωσ': (
      [
        ['magnificamente'],
      ],
      'μεγαλοπρεπῶς',
    ),
    'σπειρηδον': (
      [
        ['em companhias'],
      ],
      'σπειρηδόν',
    ),
    'παντοιουσ': (
      [
        ['vários'],
      ],
      'παντοῖος',
    ),
    'αιφνιδιωσ': (
      [
        ['de repente'],
      ],
      'αἰφνιδίως',
    ),
    'συνετελεσατο': (
      [
        ['efetuar'],
      ],
      'συντελέω',
    ),
    'θρασουσ': (
      [
        ['audácia'],
      ],
      'θράσος',
    ),
    'δισμυριουσ': (
      [
        ['vinte mil'],
      ],
      'δισμύριοι',
    ),
    'λεληθοτωσ': (
      [
        ['secretamente'],
      ],
      'λεληθότως',
    ),
    'ευκλειασ': (
      [
        ['honra'],
      ],
      'εὐκλεία',
    ),
    'θεμισ': (
      [
        ['lícito'],
      ],
      'θέμις',
    ),
    // Lote LXX sem significado (65)
    'κηλιδα': (
      [
        ['mancha'],
      ],
      'κηλίς',
    ),
    'αιρετον': (
      [
        ['preferível'],
      ],
      'αἱρετός',
    ),
    'ευψυχωσ': (
      [
        ['corajosamente'],
      ],
      'εὐψύχως',
    ),
    'αεναου': (
      [
        ['eterno'],
      ],
      'ἀέναος',
    ),
    'απροσδοκητωσ': (
      [
        ['inesperadamente'],
      ],
      'ἀπροσδοκήτως',
    ),
    'επικλησεωσ': (
      [
        ['invocação'],
      ],
      'ἐπίκλησις',
    ),
    'ευθαρσεισ': (
      [
        ['corajoso'],
      ],
      'εὐθαρσής',
    ),
    'οπλολογησαντεσ': (
      [
        ['armar-se'],
      ],
      'ὁπλολογέω',
    ),
    'ηκισμενοισ': (
      [
        ['mutilado'],
      ],
      'αἰκίζω',
    ),
    'διαπραξαμενοι': (
      [
        ['fazer'],
      ],
      'διαπράσσομαι',
    ),
    'τρισαλιτηριοσ': (
      [
        ['três vezes amaldiçoado'],
      ],
      'τριαλιτήριος',
    ),
    'ροιζω': (
      [
        ['estrondo'],
      ],
      'ῥοῖζος',
    ),
    'αλγηδοσιν': (
      [
        ['dor'],
      ],
      'ἀλγηδών',
    ),
    'διεγνωκει': (
      [
        ['decidir'],
      ],
      'διαγινώσκω',
    ),
    'οιωνοβρωτουσ': (
      [
        ['alimento de aves'],
      ],
      'οἰωνόβρωτος',
    ),
    'ληγοντων': (
      [
        ['cessar'],
      ],
      'λήγω',
    ),
    'παρακειμενουσ': (
      [
        ['vizinho'],
      ],
      'παρακείμενος',
    ),
    'γεγονυιαν': (
      [
        ['cometido'],
      ],
      'γίνομαι',
    ),
    'ημυναντο': (
      [
        ['repelir'],
      ],
      'ἀμύνω',
    ),
    'ερυμνοτητι': (
      [
        ['fortaleza'],
      ],
      'ἐρυμνότης',
    ),
    'εισδεξαμενοι': (
      [
        ['receber'],
      ],
      'εἰσδέχομαι',
    ),
    'πολιορκουντα': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'εφιπποσ': (
      [
        ['cavaleiro'],
      ],
      'ἔφιππος',
    ),
    'συννοησασ': (
      [
        ['perceber'],
      ],
      'συνοέω',
    ),
    'τετραδι': (
      [
        ['quarto'],
      ],
      'τέτρατος',
    ),
    'καταπορευομενοισ': (
      [
        ['descer'],
      ],
      'καταπορεύομαι',
    ),
    'γεωργιαν': (
      [
        ['agricultura'],
      ],
      'γεωργία',
    ),
    'υπισχνουμενοι': (
      [
        ['prometer'],
      ],
      'ὑπισχνέομαι',
    ),
    'επικαλεσαμενοι': (
      [
        ['invocar'],
      ],
      'ἐπικαλέω',
    ),
    'καρνιον': (
      [
        ['Carnion'],
      ],
      'Κάρνιον',
    ),
    'εφορωντοσ': (
      [
        ['ver'],
      ],
      'ἐφοράω',
    ),
    'αλλαχη': (
      [
        ['para outro lado'],
      ],
      'ἀλλαχῇ',
    ),
    'εμπεσων': (
      [
        ['cair'],
      ],
      'ἐμπίπτω',
    ),
    'ατυχιασ': (
      [
        ['adversidade'],
      ],
      'ἀτυχία',
    ),
    'ευμενεισ': (
      [
        ['favorável'],
      ],
      'εὐμενής',
    ),
    'κατασταθησεσθαι': (
      [
        ['estabelecer'],
      ],
      'καθίστημι',
    ),
    'αμειξιασ': (
      [
        ['mistura'],
      ],
      'ἀμειξία',
    ),
    'καταπασαμενοι': (
      [
        ['prostrar-se'],
      ],
      'καταπάσσομαι',
    ),
    'δυσφορωσ': (
      [
        ['com dificuldade'],
      ],
      'δυσφόρως',
    ),
    'ευγενειασ': (
      [
        ['nobreza'],
      ],
      'εὐγένεια',
    ),
    'προτειναντα': (
      [
        ['estender'],
      ],
      'προτείνω',
    ),
    'τερατοποιον': (
      [
        ['fazedor de prodígios'],
      ],
      'τερατοποιός',
    ),
    'απηλλοτριωμενοσ': (
      [
        ['estranho'],
      ],
      'ἀπαλλοτριόω',
    ),
    'κονει': (
      [
        ['pó'],
      ],
      'κονίς',
    ),
    'διανοουμενου': (
      [
        ['intencionar'],
      ],
      'διανοέομαι',
    ),
    'πολλαχωσ': (
      [
        ['muitas vezes'],
      ],
      'πολλαχῶς',
    ),
    'ευτακτωσ': (
      [
        ['ordenadamente'],
      ],
      'εὐτάκτως',
    ),
    'επιγινομενοισ': (
      [
        ['posterior'],
      ],
      'ἐπιγίνομαι',
    ),
    'συστασιν': (
      [
        ['estrutura'],
      ],
      'σύστασις',
    ),
    'προκαταλαβετωσαν': (
      [
        ['antecipar'],
      ],
      'προκαταλαμβάνω',
    ),
    'επηρμενον': (
      [
        ['erguido'],
      ],
      'ἐπαίρω',
    ),
    'ευθυναν': (
      [
        ['prestação de contas'],
      ],
      'εὔθυνα',
    ),
    'καθειστηκεισαν': (
      [
        ['considerado'],
      ],
      'καθίστημι',
    ),
    'επισπωμενοι': (
      [
        ['atrair'],
      ],
      'ἐπισπάω',
    ),
    'ατιμητον': (
      [
        ['precioso'],
      ],
      'ἀτίμητος',
    ),
    'εμβιωσεωσ': (
      [
        ['existência'],
      ],
      'ἐμβίωσις',
    ),
    'αυθωρι': (
      [
        ['imediatamente'],
      ],
      'αὐθωρί',
    ),
    'σκυλμων': (
      [
        ['maus-tratos'],
      ],
      'σκυλμός',
    ),
    'γοουσ': (
      [
        ['lamento'],
      ],
      'γόος',
    ),
    'καθεστωτι': (
      [
        ['estabelecido'],
      ],
      'καθέστημι',
    ),
    'απεχθωσ': (
      [
        ['hostilmente'],
      ],
      'ἀπεχθῶς',
    ),
    'ελεφανταρχησ': (
      [
        ['chefe dos elefantes'],
      ],
      'ἐλεφαντάρχης',
    ),
    'ανυπερθετωσ': (
      [
        ['sem demora'],
      ],
      'ἀνυπερθέτως',
    ),
    'θοιναν': (
      [
        ['banquete'],
      ],
      'θοίνη',
    ),
    'υπηνεγκεν': (
      [
        ['suportar'],
      ],
      'ὑποφέρω',
    ),
    'μεταβολασ': (
      [
        ['mudança'],
      ],
      'μεταβολή',
    ),
    'ευωδεστατοισ': (
      [
        ['muito perfumado'],
      ],
      'εὐώδης',
    ),
    'φοβερωσ': (
      [
        ['terrivelmente'],
      ],
      'φοβερῶς',
    ),
    'ροπην': (
      [
        ['momento'],
      ],
      'ῥοπὴ',
    ),
    'απολεσον': (
      [
        ['destruir'],
      ],
      'ἀπόλλυμι',
    ),
    'αλκην': (
      [
        ['força'],
      ],
      'ἀλκὴ',
    ),
    'τυραννουσ': (
      [
        ['tirano'],
      ],
      'τύραννος',
    ),
    'συστησαμενοι': (
      [
        ['preparar'],
      ],
      'συστήνω',
    ),
    'εξομολογησεσιν': (
      [
        ['ação de graças'],
      ],
      'ἐξομολόγησις',
    ),
    'επιφι': (
      [
        ['Epifi'],
      ],
      'Ἐπιφί',
    ),
    'γεγενημενων': (
      [
        ['acontecido'],
      ],
      'γίνομαι',
    ),
    'αδειαν': (
      [
        ['licença'],
      ],
      'ἄδεια',
    ),
    'συμβουλευσαιμ\'': (
      [
        ['aconselhar'],
      ],
      'συμβουλεύω',
    ),
    'υπεριδοντεσ': (
      [
        ['desprezar'],
      ],
      'ὑπεριδέω',
    ),
    'αυτικα': (
      [
        ['imediatamente'],
      ],
      'αὐτίκα',
    ),
    'ενυδρων': (
      [
        ['aquático'],
      ],
      'ἐνυδρ',
    ),
    'ηδυπαθειασ': (
      [
        ['prazer sensual'],
      ],
      'ἡδυπάθεια',
    ),
    'ιδρων': (
      [
        ['suar'],
      ],
      'ἱδρόω',
    ),
    'απογευσαμενοσ': (
      [
        ['provar'],
      ],
      'ἀπογεύομαι',
    ),
    'σαρκοφαγιαν': (
      [
        ['comer carne'],
      ],
      'σαρκοφαγία',
    ),
    'καθεσταναι': (
      [
        ['estabelecido'],
      ],
      'καθέστημι',
    ),
    'μιαροφαγια': (
      [
        ['alimento impuro'],
      ],
      'μιαροφαγία',
    ),
    'σφοδροτερον': (
      [
        ['mais fortemente'],
      ],
      'σφοδρός',
    ),
    // Lote LXX sem significado (66)
    'νομιμου': (
      [
        ['legal'],
      ],
      'νόμιμος',
    ),
    'εκατερωθεν': (
      [
        ['dos dois lados'],
      ],
      'ἑκατέρωθεν',
    ),
    'κατακεκαυμενοσ': (
      [
        ['queimado'],
      ],
      'κατακαίω',
    ),
    'αντιψυχον': (
      [
        ['em troca'],
      ],
      'ἀντίψυχον',
    ),
    'θεοσεβειαν': (
      [
        ['piedade'],
      ],
      'θεοσέβεια',
    ),
    'κατελυσασ': (
      [
        ['destruir'],
      ],
      'καταλύω',
    ),
    'στρεβλων': (
      [
        ['instrumento de tortura'],
      ],
      'στρεβλή',
    ),
    'μειρακια': (
      [
        ['jovem'],
      ],
      'μειράκιον',
    ),
    'ταλανεσ': (
      [
        ['miserável'],
      ],
      'τάλας',
    ),
    'υπομειναντεσ': (
      [
        ['suportar'],
      ],
      'ὑπομένω',
    ),
    'μιαιφονιαν': (
      [
        ['assassinato'],
      ],
      'μιαιφονία',
    ),
    'αρθρα': (
      [
        ['articulação'],
      ],
      'ἄρθρον',
    ),
    'ονυξιν': (
      [
        ['garra'],
      ],
      'ὄνυξ',
    ),
    'δοραν': (
      [
        ['pele'],
      ],
      'δορὰ',
    ),
    'σταγονασ': (
      [
        ['gota'],
      ],
      'σταγών',
    ),
    'ταλασ': (
      [
        ['infeliz'],
      ],
      'τάλας',
    ),
    'επιχαρεντεσ': (
      [
        ['alegrar-se'],
      ],
      'ἐπιχαίρω',
    ),
    'γεγονοτασ': (
      [
        ['nascido'],
      ],
      'γίνομαι',
    ),
    'αικισμον': (
      [
        ['tortura'],
      ],
      'αἰκισμός',
    ),
    'μειρακεσ': (
      [
        ['jovem'],
      ],
      'μειράκιος',
    ),
    'υπερεφρονησεν': (
      [
        ['desprezar'],
      ],
      'ὑπερφρονέω',
    ),
    'προσιοντασ': (
      [
        ['aproximar-se'],
      ],
      'προσέρχομαι',
    ),
    'ανδρειοι': (
      [
        ['corajoso'],
      ],
      'ἀνδρεῖος',
    ),
    'φλεγομενον': (
      [
        ['ardente'],
      ],
      'φλέγω',
    ),
    'ποικιλιαν': (
      [
        ['variedade'],
      ],
      'ποικιλία',
    ),
    'ωλοφυρετο': (
      [
        ['lamentar'],
      ],
      'ὀλοφύρομαι',
    ),
    'λυμεων': (
      [
        ['destruidor'],
      ],
      'λυμεών',
    ),
    'υπνωσω': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'κατασκηνωσεισ': (
      [
        ['habitar'],
      ],
      'κατασκηνόω',
    ),
    'κατευθυνεισ': (
      [
        ['dirigir'],
      ],
      'κατευθύνω',
    ),
    'επετιμησασ': (
      [
        ['repreender'],
      ],
      'ἐπιτιμάω',
    ),
    'υπερηφανευεσθαι': (
      [
        ['ensoberbecer-se'],
      ],
      'ὑπερηφανεύομαι',
    ),
    'ανθεστηκοτων': (
      [
        ['adversário'],
      ],
      'ἀνθίστημι',
    ),
    'περιεζωσασ': (
      [
        ['cingir'],
      ],
      'περιζώννυμι',
    ),
    'παστου': (
      [
        ['quarto nupcial'],
      ],
      'παστός',
    ),
    'συνεποδισθησαν': (
      [
        ['amarrar'],
      ],
      'συγκαταποδίζω',
    ),
    'εστερησασ': (
      [
        ['privar'],
      ],
      'στερέω',
    ),
    'διελογισαντο': (
      [
        ['conspirar'],
      ],
      'διαλογίζομαι',
    ),
    'εξουδενημα': (
      [
        ['desprezo'],
      ],
      'ἐξουδένημα',
    ),
    'πιονεσ': (
      [
        ['gordo'],
      ],
      'πίων',
    ),
    'επαρθητε': (
      [
        ['erguer-se'],
      ],
      'ἐπαίρω',
    ),
    'καθισω': (
      [
        ['sentar-se'],
      ],
      'καθίζω',
    ),
    'απολωλοσ': (
      [
        ['perdido'],
      ],
      'ἀπόλλυμι',
    ),
    'παροικουντων': (
      [
        ['morador'],
      ],
      'παροικέω',
    ),
    'επιχαρειησαν': (
      [
        ['alegrar-se'],
      ],
      'ἐπιχαίρω',
    ),
    'ενδυσασθωσαν': (
      [
        ['vestir-se'],
      ],
      'ἐνδύω',
    ),
    'αγαλλιασαιντο': (
      [
        ['exultar'],
      ],
      'ἀγαλλιάω',
    ),
    'πονηρευομενοισ': (
      [
        ['malfeitor'],
      ],
      'πονηρεύω',
    ),
    'υποταγηθι': (
      [
        ['submeter-se'],
      ],
      'ὑποτάσσομαι',
    ),
    'πονηρευομενοι': (
      [
        ['malfeitor'],
      ],
      'πονηρεύω',
    ),
    'δολιοτητασ': (
      [
        ['engano'],
      ],
      'δολιότης',
    ),
    'ενδιεβαλλον': (
      [
        ['caluniar'],
      ],
      'διαβάλλω',
    ),
    'εκωφωθην': (
      [
        ['ensurdecer'],
      ],
      'κωφόω',
    ),
    'εξηρευξατο': (
      [
        ['derramar'],
      ],
      'ἐρεύγομαι',
    ),
    'ηκονημενα': (
      [
        ['afiado'],
      ],
      'ἀκονάω',
    ),
    'στακτη': (
      [
        ['estacte'],
      ],
      'στακτή',
    ),
    'πεποικιλμενη': (
      [
        ['bordado'],
      ],
      'ποικίλλω',
    ),
    'συγκλασει': (
      [
        ['quebrar'],
      ],
      'συγκλάω',
    ),
    'γηγενεισ': (
      [
        ['terrestre'],
      ],
      'γηγενής',
    ),
    'παρασυνεβληθη': (
      [
        ['comparado'],
      ],
      'παραβάλλω',
    ),
    'αντανελησ': (
      [
        ['retirar'],
      ],
      'ἀνταναιρέω',
    ),
    'αγαθυνον': (
      [
        ['favorecer'],
      ],
      'ἀγαθύνω',
    ),
    'ηκονημενον': (
      [
        ['afiado'],
      ],
      'ἀκονάω',
    ),
    'μαελεθ': (
      [
        ['Maalate'],
      ],
      'μαελέθ',
    ),
    'εξεγερθησομαι': (
      [
        ['despertar'],
      ],
      'ἐξεγείρω',
    ),
    'απηλλοτριωθησαν': (
      [
        ['desviar-se'],
      ],
      'ἀπαλλοτριόω',
    ),
    'διαπορευομενον': (
      [
        ['atravessar'],
      ],
      'διαπορεύομαι',
    ),
    'λιμωξουσιν': (
      [
        ['ter fome'],
      ],
      'λιμάω',
    ),
    'εξουδενωσεισ': (
      [
        ['desprezar'],
      ],
      'ἐξουδενόω',
    ),
    'διαμετρησω': (
      [
        ['medir'],
      ],
      'διαμετρέω',
    ),
    'απωσαμενοσ': (
      [
        ['rejeitar'],
      ],
      'ἀπωθέω',
    ),
    'ενεφραγη': (
      [
        ['fechar'],
      ],
      'ἐμφράσσω',
    ),
    'ηκονησαν': (
      [
        ['afiar'],
      ],
      'ἀκονάω',
    ),
    'κοιλαδεσ': (
      [
        ['vale'],
      ],
      'κοιλάς',
    ),
    'εκλιπετωσαν': (
      [
        ['faltar'],
      ],
      'ἐκλείπω',
    ),
    'οδοποιησατε': (
      [
        ['preparar caminho'],
      ],
      'ὁδοποιέω',
    ),
    'επιβεβηκοτι': (
      [
        ['montar'],
      ],
      'ἐπιβαίνω',
    ),
    'ωραιοτητι': (
      [
        ['beleza'],
      ],
      'ὡραιότης',
    ),
    'περιβαλεσθωσαν': (
      [
        ['vestir-se'],
      ],
      'περιβάλλω',
    ),
    'εξανθησουσιν': (
      [
        ['florescer'],
      ],
      'ἐξανθέω',
    ),
    'εξουδενωμενοσ': (
      [
        ['desprezado'],
      ],
      'ἐξουδενόω',
    ),
    'εξαγγειλαι': (
      [
        ['anunciar'],
      ],
      'ἐξαγγέλλω',
    ),
    'ικετων': (
      [
        ['suplicante'],
      ],
      'ἱκέτης',
    ),
    'συγκλασω': (
      [
        ['quebrar'],
      ],
      'συγκλάω',
    ),
    'διελογισαμην': (
      [
        ['meditar'],
      ],
      'διαλογίζομαι',
    ),
    'υπερανωθεν': (
      [
        ['de cima'],
      ],
      'ὑπεράνωθεν',
    ),
    'εκληροδοτησεν': (
      [
        ['dar por herança'],
      ],
      'κληροδοτέω',
    ),
    'πεπεδημενων': (
      [
        ['acorrentado'],
      ],
      'πεδάω',
    ),
    'περιποιησαι': (
      [
        ['obter'],
      ],
      'περιποιέω',
    ),
    // Lote LXX sem significado (67)
    'ζωωσεισ': (
      [
        ['vivificar'],
      ],
      'ζωόω',
    ),
    'ηγαλλιασαντο': (
      [
        ['exultar'],
      ],
      'ἀγαλλιάω',
    ),
    'εμακρυνασ': (
      [
        ['afastar'],
      ],
      'μακρύνω',
    ),
    'συμπροσεσται': (
      [
        ['ter comunhão'],
      ],
      'προσείμι',
    ),
    'ελαταισ': (
      [
        ['abeto'],
      ],
      'ἐλάτη',
    ),
    'κροτησουσιν': (
      [
        ['bater palmas'],
      ],
      'κροτέω',
    ),
    'επιβασιν': (
      [
        ['subida'],
      ],
      'ἐπίβασις',
    ),
    'οναγροι': (
      [
        ['jumento selvagem'],
      ],
      'ὄναγρος',
    ),
    'ηδυνθειη': (
      [
        ['ser agradável'],
      ],
      'ἡδύνω',
    ),
    'αυραν': (
      [
        ['calmaria'],
      ],
      'αὔρα',
    ),
    'αλμην': (
      [
        ['salobra'],
      ],
      'ἅλμη',
    ),
    'εξουδενωσισ': (
      [
        ['desprezo'],
      ],
      'ἐξουδένωσις',
    ),
    'ρινασ': (
      [
        ['nariz'],
      ],
      'ῥίς',
    ),
    'οσφρανθησονται': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'εξηγγειλα': (
      [
        ['declarar'],
      ],
      'ἐξαγγέλλω',
    ),
    'πλατυσμω': (
      [
        ['amplitude'],
      ],
      'πλατυσμός',
    ),
    'ομωμοκα': (
      [
        ['jurar'],
      ],
      'ὄμνυμι',
    ),
    'συκοφαντιασ': (
      [
        ['opressão'],
      ],
      'συκοφαντία',
    ),
    'αωρια': (
      [
        ['madrugada'],
      ],
      'ἀωρία',
    ),
    'εξετηκομην': (
      [
        ['derreter-se'],
      ],
      'ἐκτήκω',
    ),
    'υπνωσει': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'συγκαυσει': (
      [
        ['queimar'],
      ],
      'συγκαίω',
    ),
    'ευθηνουσιν': (
      [
        ['prosperar'],
      ],
      'εὐθηνέω',
    ),
    'στραγγαλιασ': (
      [
        ['desvio'],
      ],
      'στραγγαλιά',
    ),
    'ευθηνουσα': (
      [
        ['frutífera'],
      ],
      'εὐθηνέω',
    ),
    'νυσταγμον': (
      [
        ['sono'],
      ],
      'νυσταγμός',
    ),
    'εξαγαγοντι': (
      [
        ['tirar'],
      ],
      'ἐξάγω',
    ),
    'διαγαγοντι': (
      [
        ['conduzir'],
      ],
      'διάγω',
    ),
    'εξιχνιασασ': (
      [
        ['esquadrinhar'],
      ],
      'ἐξιχνιάζω',
    ),
    'κατωτατοισ': (
      [
        ['profundezas'],
      ],
      'κατώτατος',
    ),
    'κατερραγμενουσ': (
      [
        ['abatido'],
      ],
      'καταρρήγνυμι',
    ),
    'παρεδρευει': (
      [
        ['assentar-se'],
      ],
      'παρεδρεύω',
    ),
    'ακυρουσ': (
      [
        ['vão'],
      ],
      'ἄκυρος',
    ),
    'υπνωσωσιν': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'εξερριφη': (
      [
        ['lançar fora'],
      ],
      'ἐκρίπτω',
    ),
    'τεκταινεται': (
      [
        ['maquinar'],
      ],
      'τεκταίνομαι',
    ),
    'απολαυσωμεν': (
      [
        ['desfrutar'],
      ],
      'ἀπολαύω',
    ),
    'κρατηρα': (
      [
        ['taça'],
      ],
      'κρατήρ',
    ),
    'ανεξελεγκτοσ': (
      [
        ['insondável'],
      ],
      'ἀνεξέλεγκτος',
    ),
    'πυθμενα': (
      [
        ['fundo'],
      ],
      'πυθμήν',
    ),
    'πραυθυμοσ': (
      [
        ['manso'],
      ],
      'πραΰθυμος',
    ),
    'ολορριζοι': (
      [
        ['desarraigado'],
      ],
      'ὁλόρριζος',
    ),
    'μαντειον': (
      [
        ['oráculo'],
      ],
      'μαντεῖον',
    ),
    'αιρετωτεραι': (
      [
        ['mais preferível'],
      ],
      'αἱρετός',
    ),
    'φαυλιζει': (
      [
        ['desprezar'],
      ],
      'φαυλίζω',
    ),
    'γλωσσωδουσ': (
      [
        ['tagarela'],
      ],
      'γλωσσώδης',
    ),
    'παρανομωσ': (
      [
        ['ilegalmente'],
      ],
      'παρανόμως',
    ),
    'φονευται': (
      [
        ['assassino'],
      ],
      'φονευτής',
    ),
    'λυμανειται': (
      [
        ['devastar'],
      ],
      'λυμαίνομαι',
    ),
    'χερσωθησεται': (
      [
        ['tornar-se ermo'],
      ],
      'χερσόω',
    ),
    'βορεασ': (
      [
        ['vento norte'],
      ],
      'βορέας',
    ),
    'ποαν': (
      [
        ['erva'],
      ],
      'πόα',
    ),
    'ανδρειοσ': (
      [
        ['corajoso'],
      ],
      'ἀνδρεῖος',
    ),
    'μισητη': (
      [
        ['odiado'],
      ],
      'μισιτός',
    ),
    'κυκλουσ': (
      [
        ['ciclo'],
      ],
      'κύκλος',
    ),
    'διεστραμμενον': (
      [
        ['pervertido'],
      ],
      'διαστρέφω',
    ),
    'περιφοραν': (
      [
        ['loucura'],
      ],
      'περιφορά',
    ),
    'υπνωσαι': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'θυσιαζοντι': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'σταξει': (
      [
        ['gotejar'],
      ],
      'στάζω',
    ),
    'ωραιωθησαν': (
      [
        ['formoso'],
      ],
      'ὡραῖος',
    ),
    'φατνωματα': (
      [
        ['teto'],
      ],
      'φάτνωμα',
    ),
    'κυπαρισσοι': (
      [
        ['cipreste'],
      ],
      'κυπάρισσος',
    ),
    'τετρωμενη': (
      [
        ['ferido'],
      ],
      'τιτρώσκω',
    ),
    'κυπριζουσιν': (
      [
        ['florescer'],
      ],
      'κυπρίζω',
    ),
    'ακουτισον': (
      [
        ['ouvir'],
      ],
      'ἀκούω',
    ),
    'διδυμευουσαι': (
      [
        ['aos pares'],
      ],
      'διδυμεύω',
    ),
    'ατεκνουσα': (
      [
        ['estéril'],
      ],
      'ἄτεκνος',
    ),
    'νεβροι': (
      [
        ['gazela'],
      ],
      'νεβρός',
    ),
    'διδυμοι': (
      [
        ['gêmeo'],
      ],
      'δίδυμος',
    ),
    'δορκαδοσ': (
      [
        ['gazela'],
      ],
      'δορκάς',
    ),
    'εκαρδιωσασ': (
      [
        ['cativar'],
      ],
      'καρδιόω',
    ),
    'ψεκαδων': (
      [
        ['gota'],
      ],
      'ψεκάς',
    ),
    'αδελφιδον': (
      [
        ['amado'],
      ],
      'ἀδελφιδός',
    ),
    'πυξιον': (
      [
        ['buxo'],
      ],
      'πυξίον',
    ),
    'κνημαι': (
      [
        ['perna'],
      ],
      'κνήμη',
    ),
    'περιπτερα': (
      [
        ['labareda'],
      ],
      'περίπτερος',
    ),
    'συγκλυσουσιν': (
      [
        ['inundar'],
      ],
      'συγκλύζω',
    ),
    'αυσιτιδι': (
      [
        ['Uz'],
      ],
      'Αὐσῖτις',
    ),
    'συμπασαν': (
      [
        ['todo'],
      ],
      'σύμπας',
    ),
    'σαυχαιων': (
      [
        ['suíta'],
      ],
      'Σαυχαῖος',
    ),
    'δεδοικωσ': (
      [
        ['temer'],
      ],
      'δείδω',
    ),
    'εδεδοικειν': (
      [
        ['temer'],
      ],
      'δείδω',
    ),
    'επενοησεν': (
      [
        ['inventar'],
      ],
      'ἐπινοέω',
    ),
    'αταρ': (
      [
        ['porém'],
      ],
      'ἀτάρ',
    ),
    'ανελεημονωσ': (
      [
        ['cruelmente'],
      ],
      'ἀνελεημόνως',
    ),
    'κωφευσω': (
      [
        ['calar-se'],
      ],
      'κωφεύω',
    ),
    'επαφησω': (
      [
        ['derramar'],
      ],
      'ἐπαφίημι',
    ),
    // Lote LXX sem significado (68)
    'ετασιν': (
      [
        ['exame'],
      ],
      'ἔτασις',
    ),
    'πειρατηρια': (
      [
        ['provação'],
      ],
      'πειρατήριον',
    ),
    'διαιτη': (
      [
        ['tenda'],
      ],
      'δίαιτα',
    ),
    'αριθμητα': (
      [
        ['numerado'],
      ],
      'ἀριθμητός',
    ),
    'ολεσαισαν': (
      [
        ['destruir'],
      ],
      'ὄλλυμι',
    ),
    'εξαισιον': (
      [
        ['espantoso'],
      ],
      'ἐξαίσιος',
    ),
    'μολιβω': (
      [
        ['chumbo'],
      ],
      'μόλιβος',
    ),
    'υφειλατο': (
      [
        ['arrebatar'],
      ],
      'ὑφαιρέω',
    ),
    'αφειλου': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'ωφιρ': (
      [
        ['Ofir'],
      ],
      'Ὠφίρ',
    ),
    'εγυρωσεν': (
      [
        ['cercar'],
      ],
      'γυρόω',
    ),
    'δεδοικασιν': (
      [
        ['temer'],
      ],
      'δείδω',
    ),
    'προοιμιω': (
      [
        ['discurso'],
      ],
      'προοίμιον',
    ),
    'αλιμα': (
      [
        ['salgado'],
      ],
      'ἅλιμος',
    ),
    'εφαυλισα': (
      [
        ['desprezar'],
      ],
      'φαυλίζω',
    ),
    'εξαγορευσαι': (
      [
        ['confessar'],
      ],
      'ἐξαγορεύω',
    ),
    'βαραχιηλ': (
      [
        ['Baraquel'],
      ],
      'Βαραχιήλ',
    ),
    'βουζιτησ': (
      [
        ['Buzita'],
      ],
      'Βουζίτης',
    ),
    'λεξισ': (
      [
        ['palavra'],
      ],
      'λέξις',
    ),
    'πεπεδημενοι': (
      [
        ['acorrentado'],
      ],
      'πεδάω',
    ),
    'παλαιωματα': (
      [
        ['antiguidade'],
      ],
      'παλαίωμα',
    ),
    'βροντησει': (
      [
        ['trovejar'],
      ],
      'βροντάω',
    ),
    'ακρωτηριων': (
      [
        ['promontório'],
      ],
      'ἀκρωτήριον',
    ),
    'λαβρω': (
      [
        ['torrencial'],
      ],
      'λάβρος',
    ),
    'κεχυται': (
      [
        ['derramado'],
      ],
      'χέω',
    ),
    'ασιδα': (
      [
        ['cegonha'],
      ],
      'ἀσιδα',
    ),
    'γαυρια': (
      [
        ['orgulhar-se'],
      ],
      'γαυριάω',
    ),
    'κυπαρισσον': (
      [
        ['cipreste'],
      ],
      'κυπάρισσος',
    ),
    'ρινα': (
      [
        ['nariz'],
      ],
      'ῥίς',
    ),
    'κρικον': (
      [
        ['argola'],
      ],
      'κρίκος',
    ),
    'αγαθοτητι': (
      [
        ['bondade'],
      ],
      'ἀγαθότης',
    ),
    'αθωωσει': (
      [
        ['absolver'],
      ],
      'ἀθῳόω',
    ),
    'υπαρξαντεσ': (
      [
        ['existir'],
      ],
      'ὑπάρχω',
    ),
    'διαχυθησεται': (
      [
        ['dissipar-se'],
      ],
      'διαχέω',
    ),
    'πανταχη': (
      [
        ['por toda parte'],
      ],
      'πανταχῇ',
    ),
    'αωροσ': (
      [
        ['prematuro'],
      ],
      'ἄωρος',
    ),
    'διοδον': (
      [
        ['caminho'],
      ],
      'δίοδος',
    ),
    'χερσοσ': (
      [
        ['estéril'],
      ],
      'χέρσος',
    ),
    'διεμεινεν': (
      [
        ['durar'],
      ],
      'διαμένω',
    ),
    'υπηρεσιαν': (
      [
        ['serviço'],
      ],
      'ὑπηρεσία',
    ),
    'κνωδαλων': (
      [
        ['fera'],
      ],
      'κνώδαλον',
    ),
    'δηγματα': (
      [
        ['picada'],
      ],
      'δήγμα',
    ),
    'παρεσχεσ': (
      [
        ['dar'],
      ],
      'παρέχω',
    ),
    'εμπαιγματα': (
      [
        ['zombaria'],
      ],
      'ἐμπαῖγμα',
    ),
    'υπερειδεσ': (
      [
        ['negligenciar'],
      ],
      'ὑπεριδέω',
    ),
    'εξηριθμησεν': (
      [
        ['contar'],
      ],
      'ἐξαριθμέω',
    ),
    'ενοσσευσεν': (
      [
        ['aninhar'],
      ],
      'ἐννοσσεύω',
    ),
    'επιθυμηματων': (
      [
        ['desejo'],
      ],
      'ἐπιθύμημα',
    ),
    'αποδοχεια': (
      [
        ['depósito'],
      ],
      'ἀποδοχεῖον',
    ),
    'ολιγοψυχησησ': (
      [
        ['desanimar'],
      ],
      'ὀλιγοψυχέω',
    ),
    'εμπιστευση': (
      [
        ['confiar'],
      ],
      'ἐμπιστεύω',
    ),
    'ψιθυροσ': (
      [
        ['mexeriqueiro'],
      ],
      'ψίθυρος',
    ),
    'ακροασθαι': (
      [
        ['ouvir'],
      ],
      'ἀκροάομαι',
    ),
    'αδολεσχει': (
      [
        ['tagarelar'],
      ],
      'ἀδολέσχέω',
    ),
    'δευτερωσησ': (
      [
        ['repetir'],
      ],
      'δευτερόω',
    ),
    'απολωλεκωσ': (
      [
        ['perdido'],
      ],
      'ἀπόλλυμι',
    ),
    'ολισθησ': (
      [
        ['escorregar'],
      ],
      'ὀλισθάνω',
    ),
    'οικισθησεται': (
      [
        ['povoado'],
      ],
      'οἰκίζω',
    ),
    'ποσαχωσ': (
      [
        ['quanto'],
      ],
      'ποσαχῶς',
    ),
    'συνεδρευε': (
      [
        ['sentar-se'],
      ],
      'συνεδρεύω',
    ),
    'περδιξ': (
      [
        ['perdiz'],
      ],
      'πέρδιξ',
    ),
    'τεκταινει': (
      [
        ['maquinar'],
      ],
      'τεκταίνομαι',
    ),
    'επικροτησει': (
      [
        ['bater palmas'],
      ],
      'ἐπικροτέω',
    ),
    'αλλοιωσει': (
      [
        ['mudar'],
      ],
      'ἀλλοιόω',
    ),
    'πισσησ': (
      [
        ['piche'],
      ],
      'πίσσα',
    ),
    'αρπαγματι': (
      [
        ['rapina'],
      ],
      'ἁρπάγμα',
    ),
    'καθυστερησει': (
      [
        ['tardar'],
      ],
      'καθυστερέω',
    ),
    'δευτερωση': (
      [
        ['repetir'],
      ],
      'δευτερόω',
    ),
    'ενδελεχισθησεται': (
      [
        ['persistir'],
      ],
      'ἐνδελεχίζω',
    ),
    'συνηγμενον': (
      [
        ['ajuntado'],
      ],
      'συνάγω',
    ),
    'μολιβον': (
      [
        ['chumbo'],
      ],
      'μόλιβος',
    ),
    'τρυγητου': (
      [
        ['vindima'],
      ],
      'τρυγητός',
    ),
    'διωρυξ': (
      [
        ['canal'],
      ],
      'διῶρυξ',
    ),
    'εκκαησεται': (
      [
        ['acender'],
      ],
      'ἐκκαίω',
    ),
    'απληστευου': (
      [
        ['cobiçar'],
      ],
      'ἀπληστεύω',
    ),
    'περιστειλον': (
      [
        ['enrolar'],
      ],
      'περιστέλλω',
    ),
    'αχι': (
      [
        ['junco'],
      ],
      'ἄχι',
    ),
    'εκτιλησεται': (
      [
        ['arrancar'],
      ],
      'ἐκτίλλω',
    ),
    'διεθρυβησαν': (
      [
        ['despedaçar'],
      ],
      'διαθρύπτω',
    ),
    'επεγειρομενουσ': (
      [
        ['levantar-se'],
      ],
      'ἐπεγείρω',
    ),
    'επαραι': (
      [
        ['levantar'],
      ],
      'ἐπαίρω',
    ),
    'συνηγαγεσ': (
      [
        ['juntar'],
      ],
      'συνάγω',
    ),
    'κασσιτερον': (
      [
        ['estanho'],
      ],
      'κασσίτερος',
    ),
    'περιβολου': (
      [
        ['recinto'],
      ],
      'περίβολος',
    ),
    'συνεφυροντο': (
      [
        ['misturar-se'],
      ],
      'συμφύρω',
    ),
    'καταπιωσιν': (
      [
        ['engolir'],
      ],
      'καταπίνω',
    ),
    'απερριφησαν': (
      [
        ['rejeitado'],
      ],
      'ἀπορρίπτω',
    ),
    'δρυμοι': (
      [
        ['bosque'],
      ],
      'δρυμός',
    ),
    'ενοικουντων': (
      [
        ['morador'],
      ],
      'ἐνοικέω',
    ),
    'γομερ': (
      [
        ['Gômer'],
      ],
      'Γομέρ',
    ),
    // Lote LXX sem significado (69)
    'ουκ‐ηλεημενην': (
      [
        ['sem misericórdia'],
      ],
      'οὐκ ἠλεημένη',
    ),
    'μεμφισ': (
      [
        ['Mênfis'],
      ],
      'Μέμφις',
    ),
    'δαλοσ': (
      [
        ['tição'],
      ],
      'δαλός',
    ),
    'εξεσπασμενοσ': (
      [
        ['arrancado'],
      ],
      'ἐκσπάω',
    ),
    'προσκαλουμενοσ': (
      [
        ['chamar'],
      ],
      'προσκαλέω',
    ),
    'κατορυγωσιν': (
      [
        ['cavar'],
      ],
      'κατορύσσω',
    ),
    'αποσταλαξει': (
      [
        ['destilar'],
      ],
      'ἀποσταλάζω',
    ),
    'γλυκασμον': (
      [
        ['doçura'],
      ],
      'γλυκασμός',
    ),
    'ηφανισμενασ': (
      [
        ['devastado'],
      ],
      'ἀφανίζω',
    ),
    'χαοσ': (
      [
        ['abismo'],
      ],
      'χάος',
    ),
    'απωσμενην': (
      [
        ['rejeitado'],
      ],
      'ἀπωθέω',
    ),
    'επεγερθησονται': (
      [
        ['levantar-se'],
      ],
      'ἐπεγείρω',
    ),
    'σχοινων': (
      [
        ['Sitim'],
      ],
      'Σιττίμ',
    ),
    'διασωθωσιν': (
      [
        ['escapar'],
      ],
      'διασῴζω',
    ),
    'τρυγητω': (
      [
        ['vindima'],
      ],
      'τρυγητός',
    ),
    'συγκλεισμω': (
      [
        ['cerco'],
      ],
      'συγκλεισμός',
    ),
    'ροα': (
      [
        ['romã'],
      ],
      'ῥόα',
    ),
    'συντελεσθωσιν': (
      [
        ['completar'],
      ],
      'συντελέω',
    ),
    'δυσουσιν': (
      [
        ['pôr-se'],
      ],
      'δύω',
    ),
    'αθωωσω': (
      [
        ['absolver'],
      ],
      'ἀθῳόω',
    ),
    'απερριφησ': (
      [
        ['rejeitar-se'],
      ],
      'ἀπορρίπτω',
    ),
    'τρυγηται': (
      [
        ['vindimador'],
      ],
      'τρυγητής',
    ),
    'επιδησ': (
      [
        ['olhar'],
      ],
      'ἐπιδέω',
    ),
    'ανασωζομενουσ': (
      [
        ['sobrevivente'],
      ],
      'ἀνασῴζω',
    ),
    'κατοχοι': (
      [
        ['ferrolho'],
      ],
      'κάτοχος',
    ),
    'αναδειχθηση': (
      [
        ['mostrar-se'],
      ],
      'ἀναδείκνυμι',
    ),
    'διεθρυβη': (
      [
        ['despedaçar'],
      ],
      'διαθρύπτω',
    ),
    'εντενεισ': (
      [
        ['armar'],
      ],
      'ἐντείνω',
    ),
    'ολιγωσεισ': (
      [
        ['diminuir'],
      ],
      'ὀλιγόω',
    ),
    'ολολυγμοσ': (
      [
        ['uivo'],
      ],
      'ὀλολυγμός',
    ),
    'επηρμενοι': (
      [
        ['elevado'],
      ],
      'ἐπαίρω',
    ),
    'βολβιτα': (
      [
        ['esterco'],
      ],
      'βόλβιτον',
    ),
    'διορυγμασιν': (
      [
        ['buraco'],
      ],
      'διώρυγμα',
    ),
    'αγγαιον': (
      [
        ['Ageu'],
      ],
      'Ἀγγαῖος',
    ),
    'παρατετακται': (
      [
        ['decretado'],
      ],
      'παρατάσσω',
    ),
    'ψαροι': (
      [
        ['malhado'],
      ],
      'ψαρός',
    ),
    'κατορθωσαι': (
      [
        ['endireitar'],
      ],
      'κατορθόω',
    ),
    'σοφονιου': (
      [
        ['Sofonias'],
      ],
      'Σοφονίας',
    ),
    'μαχητου': (
      [
        ['guerreiro'],
      ],
      'μαχητής',
    ),
    'παραταξονται': (
      [
        ['lutar'],
      ],
      'παρατάσσομαι',
    ),
    'αστραγαλουσ': (
      [
        ['tornozelo'],
      ],
      'ἀστράγαλος',
    ),
    'δαλον': (
      [
        ['tição'],
      ],
      'δαλός',
    ),
    'επιτιθεμενα': (
      [
        ['oferecido'],
      ],
      'ἐπιτίθημι',
    ),
    'διεφθαρμενον': (
      [
        ['estragado'],
      ],
      'διαφθείρω',
    ),
    'πτερνιει': (
      [
        ['enganar'],
      ],
      'πτερνίζω',
    ),
    'πυρικαυστοι': (
      [
        ['queimado'],
      ],
      'πυρίκαυστος',
    ),
    'σικυηρατω': (
      [
        ['pepinal'],
      ],
      'σικυηρόν',
    ),
    'συγκοψουσιν': (
      [
        ['quebrar'],
      ],
      'συγκόπτω',
    ),
    'τρωγλασ': (
      [
        ['caverna'],
      ],
      'τρώγλη',
    ),
    'καθεμα': (
      [
        ['colar'],
      ],
      'κάθεμα',
    ),
    'σεραφιν': (
      [
        ['serafim'],
      ],
      'σεραφίν',
    ),
    'πολιορκησαι': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'ξυρω': (
      [
        ['navalha'],
      ],
      'ξυρόν',
    ),
    'εγκαθημενοι': (
      [
        ['assentado'],
      ],
      'ἐγκαθίζω',
    ),
    'πολιορκησουσιν': (
      [
        ['sitiar'],
      ],
      'πολιορκέω',
    ),
    'επεγερει': (
      [
        ['levantar'],
      ],
      'ἐπεγείρω',
    ),
    'πιονα': (
      [
        ['gordo'],
      ],
      'πίων',
    ),
    'χνουν': (
      [
        ['palha'],
      ],
      'χνούς',
    ),
    'διωρυγεσ': (
      [
        ['canal'],
      ],
      'διῶρυξ',
    ),
    'μεταβολοι': (
      [
        ['comerciante'],
      ],
      'μετάβολος',
    ),
    'αποκρυβηθι': (
      [
        ['esconder-se'],
      ],
      'ἀποκρύπτω',
    ),
    'ψελλιζουσαι': (
      [
        ['gaguejante'],
      ],
      'ψελλίζω',
    ),
    'αρφαθ': (
      [
        ['Arpade'],
      ],
      'Ἀρφαθ',
    ),
    'σεπφαριμ': (
      [
        ['Sefarvaim'],
      ],
      'Σεπφαρίμ',
    ),
    'κυπαρισσου': (
      [
        ['cipreste'],
      ],
      'κυπάρισσος',
    ),
    'εριθου': (
      [
        ['tear'],
      ],
      'ἐρίθος',
    ),
    'μαρωδαχ': (
      [
        ['Merodaque'],
      ],
      'Μαρωδάχ',
    ),
    'βαβυλωνιων': (
      [
        ['babilônio'],
      ],
      'Βαβυλώνιος',
    ),
    'ναπασ': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'εξευρεσισ': (
      [
        ['descoberta'],
      ],
      'ἐξεύρεσις',
    ),
    'οπτησασ': (
      [
        ['assar'],
      ],
      'ὀπτάω',
    ),
    'κυρω': (
      [
        ['Ciro'],
      ],
      'Κῦρος',
    ),
    'ανατειλατω': (
      [
        ['nascer'],
      ],
      'ἀνατέλλω',
    ),
    'διαβησονται': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'αισχυνθηση': (
      [
        ['envergonhar-se'],
      ],
      'αἰσχύνω',
    ),
    'εκδυσαι': (
      [
        ['soltar'],
      ],
      'ἐκδύω',
    ),
    'κεδρω': (
      [
        ['cedro'],
      ],
      'κέδρος',
    ),
    'εξηρημωμενασ': (
      [
        ['desolado'],
      ],
      'ἐρημόω',
    ),
    'λυμανουνται': (
      [
        ['fazer mal'],
      ],
      'λυμαίνομαι',
    ),
    'διοδων': (
      [
        ['rua'],
      ],
      'δίοδος',
    ),
    'επονηρευσω': (
      [
        ['praticar o mal'],
      ],
      'πονηρεύω',
    ),
    'καλαμασθε': (
      [
        ['rebuscar'],
      ],
      'καλαμάομαι',
    ),
    'χαυωνασ': (
      [
        ['bolo'],
      ],
      'χαῦνος',
    ),
    'εαλωσαν': (
      [
        ['capturado'],
      ],
      'ἁλίσκομαι',
    ),
    'αναγγειλατω': (
      [
        ['anunciar'],
      ],
      'ἀναγγέλλω',
    ),
    'χρυσοχοων': (
      [
        ['ourives'],
      ],
      'χρυσοχόος',
    ),
    'επονηρευσασθε': (
      [
        ['praticar o mal'],
      ],
      'πονηρεύω',
    ),
    'γενεσθωσαν': (
      [
        ['tornar-se'],
      ],
      'γίνομαι',
    ),
    'βικον': (
      [
        ['jarro'],
      ],
      'βῖκος',
    ),
    // Lote LXX sem significado (70)
    'σκυθρωπασει': (
      [
        ['escurecer'],
      ],
      'σκυθρωπάζω',
    ),
    'συγκεκλεικοτασ': (
      [
        ['cercar'],
      ],
      'συγκλείω',
    ),
    'πελεκυν': (
      [
        ['machado'],
      ],
      'πέλεκυς',
    ),
    'εξυλωμενα': (
      [
        ['revestido'],
      ],
      'ἐξυλόω',
    ),
    'καλαθοσ': (
      [
        ['cesto'],
      ],
      'κάλαθος',
    ),
    'συριγμον': (
      [
        ['assobio'],
      ],
      'συριγμός',
    ),
    'εαλωκεν': (
      [
        ['cair'],
      ],
      'ἁλίσκομαι',
    ),
    'εκερατιζετε': (
      [
        ['chifrar'],
      ],
      'κερατίζω',
    ),
    'εξεγερθησονται': (
      [
        ['levantar-se'],
      ],
      'ἐξεγείρω',
    ),
    'αιθαμ': (
      [
        ['Etã'],
      ],
      'Αἰθάμ',
    ),
    'επεσκεψαμην': (
      [
        ['visitar'],
      ],
      'ἐπισκέπτομαι',
    ),
    'μελχομ': (
      [
        ['Milcom'],
      ],
      'Μελχόμ',
    ),
    'βαδιειται': (
      [
        ['caminhar'],
      ],
      'βαδίζω',
    ),
    'κιραδασ': (
      [
        ['Quir'],
      ],
      'Κιράδ',
    ),
    'απωκισα': (
      [
        ['deportar'],
      ],
      'ἀποικίζω',
    ),
    'αναπειθετωσαν': (
      [
        ['seduzir'],
      ],
      'ἀναπείθω',
    ),
    'αχιαβ': (
      [
        ['Acabe'],
      ],
      'Ἀχιάβ',
    ),
    'νελαμιτην': (
      [
        ['neelamita'],
      ],
      'Νελαμίτης',
    ),
    'ανεγνωσμενον': (
      [
        ['aberto'],
      ],
      'ἀναγιγνώσκω',
    ),
    'αρχαβιν': (
      [
        ['recabita'],
      ],
      'Ἀρχαβίν',
    ),
    'ιεζονιαν': (
      [
        ['Jezonias'],
      ],
      'Ἰεζονίας',
    ),
    'γαμαριασ': (
      [
        ['Gemarias'],
      ],
      'Γαμαρίας',
    ),
    'ιωαχαλ': (
      [
        ['Jucal'],
      ],
      'Ἰωαχάλ',
    ),
    'εκκεκεντημενοι': (
      [
        ['perfurado'],
      ],
      'ἐκκεντέω',
    ),
    'κρυφαιωσ': (
      [
        ['secretamente'],
      ],
      'κρυφαίως',
    ),
    'παρεκατεθετο': (
      [
        ['confiar'],
      ],
      'παρακατατίθημι',
    ),
    'ανασεσωσμενοι': (
      [
        ['sobrevivente'],
      ],
      'ἀνασῴζω',
    ),
    'γεισουσ': (
      [
        ['beiral'],
      ],
      'γεῖσον',
    ),
    'απεστειλαμεν': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'απολλυμενοι': (
      [
        ['perecer'],
      ],
      'ἀπόλλυμι',
    ),
    'ηφανισμεναι': (
      [
        ['desolado'],
      ],
      'ἀφανίζω',
    ),
    'αποκαθημενην': (
      [
        ['solitária'],
      ],
      'ἀπόκειμαι',
    ),
    'εκνηψιν': (
      [
        ['descanso'],
      ],
      'ἔκνηψις',
    ),
    'επεσκεπασασ': (
      [
        ['cobrir'],
      ],
      'ἐπισκεπάζω',
    ),
    'συνεζευγμεναι': (
      [
        ['junto'],
      ],
      'συζεύγνυμι',
    ),
    'αλληλασ': (
      [
        ['ao outro'],
      ],
      'ἀλλήλων',
    ),
    'ναπαισ': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'πετροβολουσ': (
      [
        ['arremesso de pedras'],
      ],
      'πετροβόλος',
    ),
    'επιβολαια': (
      [
        ['véu'],
      ],
      'ἐπιβόλαιον',
    ),
    'χετταια': (
      [
        ['heteia'],
      ],
      'Χετταία',
    ),
    'αποκατασταθησονται': (
      [
        ['restaurar'],
      ],
      'ἀποκαθίστημι',
    ),
    'μεγαλοπτερυγοσ': (
      [
        ['asa grande'],
      ],
      'μεγαλοπτέρυξ',
    ),
    'απαλοτητοσ': (
      [
        ['tenro'],
      ],
      'ἁπαλότης',
    ),
    'βωλω': (
      [
        ['torrão'],
      ],
      'βῶλος',
    ),
    'αβαμα': (
      [
        ['Bamá'],
      ],
      'Ἀβαμα',
    ),
    'κεχυμενω': (
      [
        ['derramado'],
      ],
      'χέω',
    ),
    'στιλβωσιν': (
      [
        ['polir'],
      ],
      'στίλβω',
    ),
    'ανεμνησατε': (
      [
        ['lembrar'],
      ],
      'ἀναμιμνῄσκω',
    ),
    'εζωγραφημενουσ': (
      [
        ['pintado'],
      ],
      'ζωγραφέω',
    ),
    'πελται': (
      [
        ['escudo'],
      ],
      'πέλτη',
    ),
    'οολαν': (
      [
        ['Oolá'],
      ],
      'Ὀολάν',
    ),
    'θεργαμα': (
      [
        ['Togarma'],
      ],
      'Θεργαμά',
    ),
    'εκκενωσουσιν': (
      [
        ['desembainhar'],
      ],
      'ἐκκενόω',
    ),
    'συηνησ': (
      [
        ['Siena'],
      ],
      'Συήνη',
    ),
    'διοσπολει': (
      [
        ['Dióspole'],
      ],
      'Διόσπολις',
    ),
    'πελταισ': (
      [
        ['escudo'],
      ],
      'πέλτη',
    ),
    'αιθριου': (
      [
        ['átrio'],
      ],
      'αἴθριον',
    ),
    'εξεδρα': (
      [
        ['sala'],
      ],
      'ἐξέδρα',
    ),
    'αιλ': (
      [
        ['pórtico'],
      ],
      'αιλ',
    ),
    'λινασ': (
      [
        ['linho'],
      ],
      'λινός',
    ),
    'αφηγουμενου': (
      [
        ['príncipe'],
      ],
      'ἀφηγοῦμαι',
    ),
    'αυρανιτιδοσ': (
      [
        ['Aurã'],
      ],
      'Αὐρανῖτις',
    ),
    'φοινικωνοσ': (
      [
        ['Fenícia'],
      ],
      'Φοινικῶν',
    ),
    'μαριμωθ': (
      [
        ['Meribá'],
      ],
      'Μαριμώθ',
    ),
    'αφηγουμενων': (
      [
        ['príncipe'],
      ],
      'ἀφηγοῦμαι',
    ),
    'κατανενυγμενοι': (
      [
        ['inclinado'],
      ],
      'κατανεύω',
    ),
    'επηρωτωμεν': (
      [
        ['perguntar'],
      ],
      'ἐπερωτάω',
    ),
    'σχινον': (
      [
        ['lentisco'],
      ],
      'σχῖνος',
    ),
    'πρινον': (
      [
        ['azinheira'],
      ],
      'πρῖνος',
    ),
    'εκταξαντα': (
      [
        ['ordenar'],
      ],
      'ἐκτάσσω',
    ),
    'αμελσαδ': (
      [
        ['Asfenaz'],
      ],
      'Ἀμελσάδ',
    ),
    'γραμματικη': (
      [
        ['literatura'],
      ],
      'γραμματική',
    ),
    'αναγγελουμεν': (
      [
        ['declarar'],
      ],
      'ἀναγγέλλω',
    ),
    'οστρακου': (
      [
        ['argila'],
      ],
      'ὄστρακον',
    ),
    'συμμειγεισ': (
      [
        ['misturado'],
      ],
      'συμμειγής',
    ),
    'εμβληθησεσθε': (
      [
        ['lançar'],
      ],
      'ἐμβάλλω',
    ),
    'περιεπατουν': (
      [
        ['andar'],
      ],
      'περιπατέω',
    ),
    'ναφθαν': (
      [
        ['nafta'],
      ],
      'νάφθα',
    ),
    'κληματιδα': (
      [
        ['graveto'],
      ],
      'κληματίς',
    ),
    'διεχειτο': (
      [
        ['espalhar-se'],
      ],
      'διαχέω',
    ),
    'χλοη': (
      [
        ['relva'],
      ],
      'χλόη',
    ),
    'παρακοιτοι': (
      [
        ['concubina'],
      ],
      'παράκοιτος',
    ),
    'μανιακησ': (
      [
        ['colar'],
      ],
      'μανιάκης',
    ),
    'τακτικοι': (
      [
        ['oficial'],
      ],
      'τακτικός',
    ),
    'λεπτυνον': (
      [
        ['despedaçar'],
      ],
      'λεπτύνω',
    ),
    'κερατιζοντα': (
      [
        ['dar chifradas'],
      ],
      'κερατίζω',
    ),
    'φελμουνι': (
      [
        ['Felmuni'],
      ],
      'φελμουνί',
    ),
    'συγκερατισθησεται': (
      [
        ['misturar-se'],
      ],
      'συγκεράννυμι',
    ),
    'αρταβαι': (
      [
        ['artaba'],
      ],
      'ἀρτάβη',
    ),
    // Lote LXX sem significado (71)
    'εσεβετο': (
      [
        ['adorar'],
      ],
      'σέβομαι',
    ),
    'σωοι': (
      [
        ['intacto'],
      ],
      'σῶος',
    ),
    'ερποντι': (
      [
        ['rastejar'],
      ],
      'ἕρπω',
    ),
    'κυκλων': (
      [
        ['cercar'],
      ],
      'κυκλόω',
    ),
    'ερραψαν': (
      [
        ['coser'],
      ],
      'ῥάπτω',
    ),
    'αβελ': (
      [
        ['Abel'],
      ],
      'Ἄβελ',
    ),
    'η': (
      [
        ['que'],
      ],
      'ὅς',
    ),
    'αφεθηναι': (
      [
        ['perdoar'],
      ],
      'ἀφίημι',
    ),
    'εκδικουμενα': (
      [
        ['vingar'],
      ],
      'ἐκδικάζω',
    ),
    'ναιδ': (
      [
        ['Node'],
      ],
      'Ναΐδ',
    ),
    'ιωβελ': (
      [
        ['Jabal'],
      ],
      'Ἰωβέλ',
    ),
    'ιουβαλ': (
      [
        ['Jubal'],
      ],
      'Ἰουβάλ',
    ),
    'σφυροκοποσ': (
      [
        ['ferreiro'],
      ],
      'σφυροκόπος',
    ),
    'νοεμα': (
      [
        ['Naamá'],
      ],
      'Νοεμά',
    ),
    'διαναπαυσει': (
      [
        ['descansar'],
      ],
      'διαναπαύω',
    ),
    'κατεφθαρμενη': (
      [
        ['corrompido'],
      ],
      'καταφθείρω',
    ),
    'ασφαλτωσεισ': (
      [
        ['betumar'],
      ],
      'ἀσφαλτόω',
    ),
    'καταγαια': (
      [
        ['térreo'],
      ],
      'κατάγαιος',
    ),
    'διωροφα': (
      [
        ['dois andares'],
      ],
      'διώροφος',
    ),
    'ηλαττονουτο': (
      [
        ['diminuir'],
      ],
      'ἐλαττόω',
    ),
    'ολοκαρπωσεισ': (
      [
        ['holocausto'],
      ],
      'ὁλοκάρπωσις',
    ),
    'συννεφειν': (
      [
        ['cobrir'],
      ],
      'συννεφέω',
    ),
    'εγυμνωθη': (
      [
        ['despir-se'],
      ],
      'γυμνόω',
    ),
    'οπισθοφανωσ': (
      [
        ['de costas'],
      ],
      'ὀπισθοφανῶς',
    ),
    'οπισθοφανεσ': (
      [
        ['voltado'],
      ],
      'ὀπισθοφανής',
    ),
    'σαβακαθα': (
      [
        ['Sabtá'],
      ],
      'Σαβακαθά',
    ),
    'δαδαν': (
      [
        ['Dedã'],
      ],
      'Δαδάν',
    ),
    'αρχαδ': (
      [
        ['Acade'],
      ],
      'Ἀρχάδ',
    ),
    'δασεμ': (
      [
        ['Dasém'],
      ],
      'Δασέμ',
    ),
    'λουδιιμ': (
      [
        ['lúdio'],
      ],
      'Λουδιείμ',
    ),
    'ενεμετιιμ': (
      [
        ['anamita'],
      ],
      'Ἐνεμετιείμ',
    ),
    'λαβιιμ': (
      [
        ['leabita'],
      ],
      'Λαβιείμ',
    ),
    'πατροσωνιιμ': (
      [
        ['patrusita'],
      ],
      'Πατροσωνιείμ',
    ),
    'χασλωνιιμ': (
      [
        ['casluíta'],
      ],
      'Χασλωνιείμ',
    ),
    'καφθοριιμ': (
      [
        ['caftorita'],
      ],
      'Καφθοριείμ',
    ),
    'αρουκαιον': (
      [
        ['aruquita'],
      ],
      'Ἀρουκαῖος',
    ),
    'ασενναιον': (
      [
        ['asenita'],
      ],
      'Ἀσενναῖος',
    ),
    'αραδιον': (
      [
        ['arvadita'],
      ],
      'Ἀράδιος',
    ),
    'σαμαραιον': (
      [
        ['zemarita'],
      ],
      'Σαμαραῖος',
    ),
    'λασα': (
      [
        ['Lasa'],
      ],
      'Λασά',
    ),
    'ουλ': (
      [
        ['Uz'],
      ],
      'Οὔλ',
    ),
    'γαθερ': (
      [
        ['Geter'],
      ],
      'Γαθέρ',
    ),
    'σαλεφ': (
      [
        ['Salefe'],
      ],
      'Σαλέφ',
    ),
    'ασαρμωθ': (
      [
        ['Hazarmavete'],
      ],
      'Ἀσαρμώθ',
    ),
    'ιαραχ': (
      [
        ['Jera'],
      ],
      'Ἰαράχ',
    ),
    'οδορρα': (
      [
        ['Hadorã'],
      ],
      'Ὀδορρά',
    ),
    'αιζηλ': (
      [
        ['Ezal'],
      ],
      'Αἰζήλ',
    ),
    'δεκλα': (
      [
        ['Decla'],
      ],
      'Δεκλά',
    ),
    'αβιμεηλ': (
      [
        ['Abimael'],
      ],
      'Ἀβιμεήλ',
    ),
    'σαβευ': (
      [
        ['Sebá'],
      ],
      'Σαβεν',
    ),
    'ουφιρ': (
      [
        ['Ofir'],
      ],
      'Οὐφίρ',
    ),
    'πλινθευσωμεν': (
      [
        ['fazer tijolos'],
      ],
      'πλινθεύω',
    ),
    'πλινθουσ': (
      [
        ['tijolo'],
      ],
      'πλίνθος',
    ),
    'οπτησωμεν': (
      [
        ['cozer'],
      ],
      'ὀπτάω',
    ),
    'ιεσχα': (
      [
        ['Iscá'],
      ],
      'Ἰεσχά',
    ),
    'ετεκνοποιει': (
      [
        ['gerar'],
      ],
      'τεκνοποιέω',
    ),
    'ετασμοισ': (
      [
        ['praga'],
      ],
      'ἐτασμός',
    ),
    'συμπορευομενω': (
      [
        ['acompanhar'],
      ],
      'συμπορεύομαι',
    ),
    'αποσκηνωσασ': (
      [
        ['mudar-se'],
      ],
      'ἀποσκηνόω',
    ),
    'βαρσα': (
      [
        ['Bera'],
      ],
      'Βαρσά',
    ),
    'συμοβορ': (
      [
        ['Sinabe'],
      ],
      'Συμοβόρ',
    ),
    'ομμαιουσ': (
      [
        ['emin'],
      ],
      'Ὀμμαῖοι',
    ),
    'χορραιουσ': (
      [
        ['horeu'],
      ],
      'Χορραῖοι',
    ),
    'ανασωθεντων': (
      [
        ['sobrevivente'],
      ],
      'ἀνασῴζω',
    ),
    'περατη': (
      [
        ['hebreu'],
      ],
      'περάτης',
    ),
    'αμορισ': (
      [
        ['amorreu'],
      ],
      'Ἀμορις',
    ),
    'συνωμοται': (
      [
        ['aliado'],
      ],
      'συνωμότης',
    ),
    'μασεκ': (
      [
        ['Meseque'],
      ],
      'Μασεκ',
    ),
    'οικογενουσ': (
      [
        ['nascido em casa'],
      ],
      'οἰκογενής',
    ),
    'τριετιζοντα': (
      [
        ['de três anos'],
      ],
      'τριετίζω',
    ),
    'διχοτομηματων': (
      [
        ['metade'],
      ],
      'διχοτόμημα',
    ),
    'κεδμωναιουσ': (
      [
        ['cadmonita'],
      ],
      'Κεδμωναῖοι',
    ),
    'αιγυπτια': (
      [
        ['egípcia'],
      ],
      'Αἰγυπτία',
    ),
    'τεκνοποιησησ': (
      [
        ['gerar'],
      ],
      'τεκνοποιέω',
    ),
    'αιγυπτιαν': (
      [
        ['egípcia'],
      ],
      'Αἰγυπτία',
    ),
    'αργυρωνητουσ': (
      [
        ['comprado por prata'],
      ],
      'ἀργυρώνητος',
    ),
    'αργυρωνητοι': (
      [
        ['comprado por prata'],
      ],
      'ἀργυρώνητος',
    ),
    'σοδομιται': (
      [
        ['sodomita'],
      ],
      'Σοδομῖται',
    ),
    'εξεκαλουντο': (
      [
        ['chamar'],
      ],
      'ἐκκαλέω',
    ),
    'προσεωξεν': (
      [
        ['fechar'],
      ],
      'προσῴζω',
    ),
    'εισεσπασαντο': (
      [
        ['puxar'],
      ],
      'εἰσπάω',
    ),
    'γαμβροι': (
      [
        ['genro'],
      ],
      'γαμβρός',
    ),
    'ενιδων': (
      [
        ['ver'],
      ],
      'ἐνείδω',
    ),
    'συγχαρειται': (
      [
        ['alegrar-se'],
      ],
      'συγχαίρω',
    ),
    'αιγυπτιασ': (
      [
        ['egípcia'],
      ],
      'Αἰγυπτία',
    ),
    'ελατησ': (
      [
        ['arbusto'],
      ],
      'ἐλάτη',
    ),
    'ομουμαι': (
      [
        ['jurar'],
      ],
      'ὄμνυμι',
    ),
    'ολοκαρπωσεωσ': (
      [
        ['holocausto'],
      ],
      'ὁλοκάρπωσις',
    ),
    'συμποδισασ': (
      [
        ['amarrar'],
      ],
      'συμποδίζω',
    ),
    'φυτω': (
      [
        ['moita'],
      ],
      'φυτόν',
    ),
    // Lote LXX sem significado (72)
    'σαβεκ': (
      [
        ['mato'],
      ],
      'σαβέκ',
    ),
    'βαυξ': (
      [
        ['Buz'],
      ],
      'Βαύξ',
    ),
    'χασαδ': (
      [
        ['Quesede'],
      ],
      'Χασάδ',
    ),
    'αζαυ': (
      [
        ['Hazô'],
      ],
      'Ἀζαύ',
    ),
    'φαλδασ': (
      [
        ['Pildás'],
      ],
      'Φαλδάς',
    ),
    'ιεδλαφ': (
      [
        ['Jidlafe'],
      ],
      'Ἰεδλάφ',
    ),
    'ρεημα': (
      [
        ['Reumá'],
      ],
      'Ρεεμά',
    ),
    'ταβεκ': (
      [
        ['Tebá'],
      ],
      'Ταβέκ',
    ),
    'γααμ': (
      [
        ['Gaã'],
      ],
      'Γαάμ',
    ),
    'τοχοσ': (
      [
        ['Taas'],
      ],
      'Τόχος',
    ),
    'υδρευομεναι': (
      [
        ['buscar água'],
      ],
      'ὑδρεύομαι',
    ),
    'εξεκενωσεν': (
      [
        ['esvaziar'],
      ],
      'ἐκκενόω',
    ),
    'ποτιστηριον': (
      [
        ['bebedouro'],
      ],
      'ποτιστήριον',
    ),
    'απεσαξεν': (
      [
        ['tirar'],
      ],
      'ἀποσάσσω',
    ),
    'αδολεσχησαι': (
      [
        ['meditar'],
      ],
      'ἀδολέσχέω',
    ),
    'χεττουρα': (
      [
        ['Quetura'],
      ],
      'Χεττούρα',
    ),
    'ζεμραν': (
      [
        ['Zinrã'],
      ],
      'Ζεμράν',
    ),
    'ιεσβοκ': (
      [
        ['Isbaque'],
      ],
      'Ἰεσβόκ',
    ),
    'σωυε': (
      [
        ['Suá'],
      ],
      'Σωυέ',
    ),
    'λατουσιιμ': (
      [
        ['letusita'],
      ],
      'Λατουσιείμ',
    ),
    'λοωμιμ': (
      [
        ['leumita'],
      ],
      'Λοωμείμ',
    ),
    'αβιρα': (
      [
        ['Abida'],
      ],
      'Ἀβιρά',
    ),
    'ελραγα': (
      [
        ['Eldaá'],
      ],
      'Ἐλραγά',
    ),
    'μασσαμ': (
      [
        ['Mismá'],
      ],
      'Μασσάμ',
    ),
    'ιετουρ': (
      [
        ['Jetur'],
      ],
      'Ἰετουρ',
    ),
    'εσκιρτων': (
      [
        ['agitar-se'],
      ],
      'σκίρταω',
    ),
    'κυνηγειν': (
      [
        ['caçar'],
      ],
      'κυνηγέω',
    ),
    'πολυχρονιοσ': (
      [
        ['muito tempo'],
      ],
      'πολυχρόνιος',
    ),
    'εκατοστευουσαν': (
      [
        ['cem por um'],
      ],
      'ἑκατοστεύω',
    ),
    'εχθρια': (
      [
        ['Inimizade'],
      ],
      'Ἐχθρία',
    ),
    'ευρυχωρια': (
      [
        ['Reobote'],
      ],
      'Εὐρυχωρία',
    ),
    'βεηρ': (
      [
        ['Beeri'],
      ],
      'Βεήρ',
    ),
    'ημβλυνθησαν': (
      [
        ['enfraquecer'],
      ],
      'ἀμβλύνω',
    ),
    'δασειαι': (
      [
        ['cabeludo'],
      ],
      'δασύς',
    ),
    'εισενεγκασ': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'επτερνικεν': (
      [
        ['enganar'],
      ],
      'πτερνίζω',
    ),
    'ενεκοτει': (
      [
        ['guardar rancor'],
      ],
      'ἐγκοτέω',
    ),
    'ατεκνωθω': (
      [
        ['ficar sem filhos'],
      ],
      'ἀτεκνόω',
    ),
    'προσωχθικα': (
      [
        ['aborrecer'],
      ],
      'προσόχθισις',
    ),
    'παροικησεωσ': (
      [
        ['peregrinação'],
      ],
      'παροίκησις',
    ),
    'απωχετο': (
      [
        ['partir'],
      ],
      'ἀπῴχομαι',
    ),
    'ουλαμλουσ': (
      [
        ['Ulão-Luz'],
      ],
      'Οὐλαμλους',
    ),
    'ιουδα': (
      [
        ['Judá'],
      ],
      'Ἰούδα',
    ),
    'τεκνοποιησομαι': (
      [
        ['gerar'],
      ],
      'τεκνοποιέω',
    ),
    'συνανεστραφην': (
      [
        ['prevalecer'],
      ],
      'συναναστρέφω',
    ),
    'προσθετω': (
      [
        ['acrescentar'],
      ],
      'προσττίθημι',
    ),
    'οιωνισαμην': (
      [
        ['pressentir'],
      ],
      'οἰωνίζω',
    ),
    'αιξιν': (
      [
        ['cabra'],
      ],
      'αἴξ',
    ),
    'καρυινην': (
      [
        ['aveleira'],
      ],
      'καρυίνη',
    ),
    'λεπισματα': (
      [
        ['descascado'],
      ],
      'λέπισμα',
    ),
    'ποτιστηριων': (
      [
        ['bebedouro'],
      ],
      'ποτιστήριον',
    ),
    'εγκισσησωσιν': (
      [
        ['conceber'],
      ],
      'ἐγκισσάω',
    ),
    'ενεκισσησεν': (
      [
        ['conceber'],
      ],
      'ἐγκισσάω',
    ),
    'εγκισσησαι': (
      [
        ['conceber'],
      ],
      'ἐγκισσάω',
    ),
    'παρεκρουσατο': (
      [
        ['ludibriar'],
      ],
      'παρακρούω',
    ),
    'ενεκισσων': (
      [
        ['conceber'],
      ],
      'ἐγκισσάω',
    ),
    'καταβρωσει': (
      [
        ['consumir'],
      ],
      'καταβρώσκω',
    ),
    'εκλοποφορησασ': (
      [
        ['fugir furtivamente'],
      ],
      'κλοποφορέω',
    ),
    'απηγαγεσ': (
      [
        ['levar'],
      ],
      'ἀπάγω',
    ),
    'αιχμαλωτιδασ': (
      [
        ['cativo'],
      ],
      'αἰχμαλωτίς',
    ),
    'αφρονωσ': (
      [
        ['insensatamente'],
      ],
      'ἀφρόνως',
    ),
    'επιγνωθι': (
      [
        ['reconhecer'],
      ],
      'ἐπιγινώσκω',
    ),
    'ανενηνοχα': (
      [
        ['trazer'],
      ],
      'ἀναφέρω',
    ),
    'συγκαιομενοσ': (
      [
        ['abrasar'],
      ],
      'συγκαίω',
    ),
    'αμνασιν': (
      [
        ['cordeira'],
      ],
      'ἀμνάς',
    ),
    'παρεμβεβληκυιαν': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'παρωκησα': (
      [
        ['morar'],
      ],
      'παροικέω',
    ),
    'νευρου': (
      [
        ['nervo'],
      ],
      'νεῦρον',
    ),
    'επιδιειλεν': (
      [
        ['conduzir'],
      ],
      'ἐπιδιαιρέω',
    ),
    'λοχευονται': (
      [
        ['parir'],
      ],
      'λοχεύομαι',
    ),
    'πορευσεωσ': (
      [
        ['marcha'],
      ],
      'πορεία',
    ),
    'παρεσιωπησεν': (
      [
        ['calar-se'],
      ],
      'παρασιωπάω',
    ),
    'κατενυχθησαν': (
      [
        ['entristecer'],
      ],
      'κατανύσσω',
    ),
    'εγκτησασθε': (
      [
        ['adquirir'],
      ],
      'κτάομαι',
    ),
    'μισητον': (
      [
        ['odioso'],
      ],
      'μισιτός',
    ),
    'φερεζαιοισ': (
      [
        ['ferezeu'],
      ],
      'Φερεζαῖοι',
    ),
    'αναβωμεν': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'επακουσαντι': (
      [
        ['ouvir'],
      ],
      'ἐπακούω',
    ),
    'κατωτερον': (
      [
        ['abaixo'],
      ],
      'κατώτερος',
    ),
    'βαλανον': (
      [
        ['carvalho'],
      ],
      'βάλανος',
    ),
    'βαλανοσ': (
      [
        ['Carvalho do Pranto'],
      ],
      'Βάλανος',
    ),
    'χαβραθα': (
      [
        ['certa distância'],
      ],
      'χαβραθά',
    ),
    'εδυστοκησεν': (
      [
        ['parir'],
      ],
      'δυστοκέω',
    ),
    'γωλων': (
      [
        ['Golã'],
      ],
      'Γωλών',
    ),
    'σωφ': (
      [
        ['Zofã'],
      ],
      'Σώφ',
    ),
    'ωμαν': (
      [
        ['Omã'],
      ],
      'Ὠμάν',
    ),
    // Lote LXX sem significado (73)
    'αιε': (
      [
        ['Aié'],
      ],
      'Αιέ',
    ),
    'ωναν': (
      [
        ['Onã'],
      ],
      'Ὠνάν',
    ),
    'ωνασ': (
      [
        ['Onã'],
      ],
      'Ὠνᾶς',
    ),
    'αμαδα': (
      [
        ['Hamadã'],
      ],
      'Ἀμαδά',
    ),
    'ασβαν': (
      [
        ['Asbã'],
      ],
      'Ἀσβάν',
    ),
    'ζουκαμ': (
      [
        ['Zucã'],
      ],
      'Ζουκάμ',
    ),
    'ιωυκαμ': (
      [
        ['Jeucã'],
      ],
      'Ἰωυκάμ',
    ),
    'ουκαν': (
      [
        ['Ucã'],
      ],
      'Οὐκάν',
    ),
    'μαιτεβεηλ': (
      [
        ['Metabel'],
      ],
      'Μαιτεβεήλ',
    ),
    'ματραιθ': (
      [
        ['Matred'],
      ],
      'Ματραιθ',
    ),
    'μαιζοοβ': (
      [
        ['Mezaabe'],
      ],
      'Μαιζοόβ',
    ),
    'μαζαρ': (
      [
        ['Mazar'],
      ],
      'Μαζάρ',
    ),
    'ζαφωιμ': (
      [
        ['Zefô'],
      ],
      'Ζαφωίμ',
    ),
    'κατωκοδομημεναισ': (
      [
        ['habitado'],
      ],
      'κατοικοδομέω',
    ),
    'περιστραφεντα': (
      [
        ['inclinado'],
      ],
      'περιστρέφω',
    ),
    'ενυπνιασαμην': (
      [
        ['sonhar'],
      ],
      'ἐνυπνιάζω',
    ),
    'επονηρευοντο': (
      [
        ['maquinar'],
      ],
      'πονηρεύω',
    ),
    'σπαδοντι': (
      [
        ['eunuco'],
      ],
      'σπάδων',
    ),
    'γαμβρευσαι': (
      [
        ['casar-se'],
      ],
      'γαμβρεύω',
    ),
    'εισηρχετο': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'εκπεπορνευκεν': (
      [
        ['prostituir-se'],
      ],
      'ἐκπορνεύω',
    ),
    'κατακαυθητω': (
      [
        ['queimar'],
      ],
      'κατακαίω',
    ),
    'προεξηνεγκεν': (
      [
        ['estender'],
      ],
      'προεκφέρω',
    ),
    'υπαρχουσιν': (
      [
        ['bem'],
      ],
      'ὑπάρχω',
    ),
    'υπεξηρηται': (
      [
        ['tirar'],
      ],
      'ὑπεξαιρέω',
    ),
    'επεσπασατο': (
      [
        ['agarrar'],
      ],
      'ἐπισπάω',
    ),
    'αρχιδεσμοφυλακοσ': (
      [
        ['carcereiro-mor'],
      ],
      'ἀρχιδεσμοφύλαξ',
    ),
    'απηγμενουσ': (
      [
        ['preso'],
      ],
      'ἀπάγω',
    ),
    'ανενηνοχυια': (
      [
        ['brotar'],
      ],
      'ἀναφέρω',
    ),
    'πεπειροι': (
      [
        ['maduro'],
      ],
      'πέπειρος',
    ),
    'αρχιοινοχοιαν': (
      [
        ['copeiro-mor'],
      ],
      'ἀρχιοινοχόος',
    ),
    'χονδριτων': (
      [
        ['bolo'],
      ],
      'χονδρίτης',
    ),
    'εξηγητασ': (
      [
        ['intérprete'],
      ],
      'ἐξηγητής',
    ),
    'εξηγηταισ': (
      [
        ['intérprete'],
      ],
      'ἐξηγητής',
    ),
    'αποπεμπτωσατωσαν': (
      [
        ['enviar'],
      ],
      'ἀποπέμπω',
    ),
    'εξαρει': (
      [
        ['levantar'],
      ],
      'ἐξαιρέω',
    ),
    'ψονθομφανηχ': (
      [
        ['Zafenate-Paneach'],
      ],
      'Ψονθομφανήχ',
    ),
    'σιτοβολωνασ': (
      [
        ['celeiro'],
      ],
      'σιτοβολών',
    ),
    'ραθυμειτε': (
      [
        ['tardar'],
      ],
      'ῥᾳθυμέω',
    ),
    'κατεδεετο': (
      [
        ['suplicar'],
      ],
      'καταδέομαι',
    ),
    'ητεκνωσατε': (
      [
        ['deixar sem filhos'],
      ],
      'ἀτεκνόω',
    ),
    'ευδοκιμουν': (
      [
        ['aprovado'],
      ],
      'εὐδοκιμέω',
    ),
    'ανταπεδωκατε': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'οιωνιειται': (
      [
        ['adivinhar'],
      ],
      'οἰωνίζω',
    ),
    'θηριοβρωτοσ': (
      [
        ['devorado por fera'],
      ],
      'θηριόβρωτος',
    ),
    'αροτριασισ': (
      [
        ['lavoura'],
      ],
      'ἀροτρίασις',
    ),
    'καταλειψιν': (
      [
        ['remanescente'],
      ],
      'κατάλειψις',
    ),
    'αραβιασ': (
      [
        ['Arábia'],
      ],
      'Ἀραβία',
    ),
    'ταχυναντεσ': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'χανανιτιδοσ': (
      [
        ['cananeia'],
      ],
      'Χανανῖτις',
    ),
    'γηρσων': (
      [
        ['Gérson'],
      ],
      'Γηρσών',
    ),
    'ζαμβραμ': (
      [
        ['Sinrão'],
      ],
      'Ζαμβράμ',
    ),
    'σερεδ': (
      [
        ['Serede'],
      ],
      'Σερέδ',
    ),
    'αλοηλ': (
      [
        ['Elon'],
      ],
      'Ἀλοήλ',
    ),
    'σαυνισ': (
      [
        ['Suni'],
      ],
      'Σαυνίς',
    ),
    'θασοβαν': (
      [
        ['Tesbão'],
      ],
      'Θασοβάν',
    ),
    'αηδισ': (
      [
        ['Eri'],
      ],
      'Ἀηδίς',
    ),
    'αροηδισ': (
      [
        ['Arodi'],
      ],
      'Ἀροηδίς',
    ),
    'αροηλισ': (
      [
        ['Areli'],
      ],
      'Ἀροηλίς',
    ),
    'ιεσουα': (
      [
        ['Jessuá'],
      ],
      'Ἰεσουά',
    ),
    'χοβορ': (
      [
        ['Heber'],
      ],
      'Χοβόρ',
    ),
    'τααμ': (
      [
        ['Taan'],
      ],
      'Ταάμ',
    ),
    'χοβωρ': (
      [
        ['Heber'],
      ],
      'Χοβώρ',
    ),
    'αγχισ': (
      [
        ['Ai'],
      ],
      'Ἀγχίς',
    ),
    'οφιμιν': (
      [
        ['Ufim'],
      ],
      'Ὀφιμίν',
    ),
    'γωυνι': (
      [
        ['Guni'],
      ],
      'Γωυνί',
    ),
    'συλλημ': (
      [
        ['Silém'],
      ],
      'Συλλήμ',
    ),
    'ιωσφη': (
      [
        ['José'],
      ],
      'Ἰωσφῆ',
    ),
    'κατοικειτωσαν': (
      [
        ['habitar'],
      ],
      'κατοικέω',
    ),
    'εκτριβωμεν': (
      [
        ['exterminar'],
      ],
      'ἐκτρίβω',
    ),
    'αποπεμπτουν': (
      [
        ['enviar'],
      ],
      'ἀποπέμπω',
    ),
    'εβαρυωπησαν': (
      [
        ['enfraquecer'],
      ],
      'βαρυωπέω',
    ),
    'εστερηθην': (
      [
        ['privar'],
      ],
      'στερέω',
    ),
    'εναλλαξ': (
      [
        ['cruzado'],
      ],
      'ἐναλλάξ',
    ),
    'εξαιρετον': (
      [
        ['porção especial'],
      ],
      'ἐξαίρετος',
    ),
    'αθροισθητε': (
      [
        ['reunir-se'],
      ],
      'ἀθροίζω',
    ),
    'εξυβρισασ': (
      [
        ['exorbitar'],
      ],
      'ἐξυβρίζω',
    ),
    'εκζεσησ': (
      [
        ['ferver'],
      ],
      'ἐκζέω',
    ),
    'συστασει': (
      [
        ['reunião'],
      ],
      'σύστασις',
    ),
    'ενευροκοπησαν': (
      [
        ['cortar tendão'],
      ],
      'ἐνευροκοπέω',
    ),
    'αποκειμενα': (
      [
        ['reservado'],
      ],
      'ἀπόκειμαι',
    ),
    'ελικι': (
      [
        ['sarmento'],
      ],
      'ἕλιξ',
    ),
    'χαροποι': (
      [
        ['brilhante'],
      ],
      'χαροπός',
    ),
    'πειρατηριον': (
      [
        ['tropa'],
      ],
      'πειρατήριον',
    ),
    'ανειμενον': (
      [
        ['solto'],
      ],
      'ἀνείμι',
    ),
    'ενταφιασταισ': (
      [
        ['embalsamador'],
      ],
      'ἐνταφιαστής',
    ),
    'ενταφιασται': (
      [
        ['embalsamador'],
      ],
      'ἐνταφιαστής',
    ),
    'επανελευσομαι': (
      [
        ['voltar'],
      ],
      'ἐπανέρχομαι',
    ),
    // Lote LXX sem significado (74)
    'μνησικακηση': (
      [
        ['guardar rancor'],
      ],
      'μνησικακέω',
    ),
    'ενεδειξαντο': (
      [
        ['mostrar'],
      ],
      'ἐνδείκνυμι',
    ),
    'πιθωμ': (
      [
        ['Pitom'],
      ],
      'Πιθώμ',
    ),
    'κατεδουλουντο': (
      [
        ['escravizar'],
      ],
      'καταδουλόω',
    ),
    'μαιουσθε': (
      [
        ['partejar'],
      ],
      'μαιόομαι',
    ),
    'περιποιεισθε': (
      [
        ['viver'],
      ],
      'περιποιέω',
    ),
    'εβραιαι': (
      [
        ['hebreia'],
      ],
      'Ἑβραῖα',
    ),
    'ασφαλτοπισση': (
      [
        ['betume'],
      ],
      'ἀσφαλτόπισσα',
    ),
    'θιβει': (
      [
        ['arca'],
      ],
      'θῖβις',
    ),
    'τροφευουσαν': (
      [
        ['ama'],
      ],
      'τροφεύω',
    ),
    'αδρυνθεντοσ': (
      [
        ['crescer'],
      ],
      'ἁδρύνω',
    ),
    'διαπληκτιζομενουσ': (
      [
        ['lutar'],
      ],
      'διαπλεκτίζω',
    ),
    'δεξαμενασ': (
      [
        ['tanque'],
      ],
      'δεξαμενή',
    ),
    'εταχυνατε': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'ωπται': (
      [
        ['aparecer'],
      ],
      'ὁπτάνω',
    ),
    'επεσκεμμαι': (
      [
        ['visitar'],
      ],
      'ἐπισκέπτομαι',
    ),
    'ισχνοφωνοσ': (
      [
        ['de voz fraca'],
      ],
      'ἰσχνόφωνος',
    ),
    'βραδυγλωσσοσ': (
      [
        ['de língua pesada'],
      ],
      'βραδύγλωσσος',
    ),
    'πλινθουργιαν': (
      [
        ['fabricação de tijolos'],
      ],
      'πλινθουργία',
    ),
    'κατεβοησαν': (
      [
        ['clamar'],
      ],
      'καταβοάω',
    ),
    'σχολασται': (
      [
        ['folgado'],
      ],
      'σχολαστής',
    ),
    'παρωκηκασιν': (
      [
        ['habitar'],
      ],
      'παροικέω',
    ),
    'φοινισσησ': (
      [
        ['fenícia'],
      ],
      'Φοινίσσα',
    ),
    'σετρι': (
      [
        ['Setri'],
      ],
      'Σετρί',
    ),
    'φουτιηλ': (
      [
        ['Putiel'],
      ],
      'Φουτιήλ',
    ),
    'εποζεσει': (
      [
        ['feder'],
      ],
      'ἐποζέω',
    ),
    'αποτενειτε': (
      [
        ['afastar-se'],
      ],
      'ἀποτείνω',
    ),
    'εξαπατησαι': (
      [
        ['enganar'],
      ],
      'ἐξαπατάω',
    ),
    'επεσται': (
      [
        ['cair'],
      ],
      'ἐπιπίπτω',
    ),
    'ρητον': (
      [
        ['declarado'],
      ],
      'ῥητός',
    ),
    'αιθαλησ': (
      [
        ['fuligem'],
      ],
      'αἰθάλη',
    ),
    'αιθαλην': (
      [
        ['fuligem'],
      ],
      'αἰθάλη',
    ),
    'επασεν': (
      [
        ['espalhar'],
      ],
      'πάσσω',
    ),
    'εμποιη': (
      [
        ['opor-se'],
      ],
      'ἐμποιέω',
    ),
    'σπερματιζον': (
      [
        ['soltar sementes'],
      ],
      'σπερματίζω',
    ),
    'ολυρα': (
      [
        ['espelta'],
      ],
      'ὀλύρα',
    ),
    'προπαπποι': (
      [
        ['antepassado'],
      ],
      'πρόπαππος',
    ),
    'ψηλαφητον': (
      [
        ['palpável'],
      ],
      'ψηλαφῶ',
    ),
    'κατεγινοντο': (
      [
        ['habitar'],
      ],
      'καταγίνομαι',
    ),
    'προκυνησουσιν': (
      [
        ['prostrar-se'],
      ],
      'προσκυνέω',
    ),
    'αφηγη': (
      [
        ['conduzir'],
      ],
      'ἀφηγοῦμαι',
    ),
    'φλιαν': (
      [
        ['verga'],
      ],
      'φλιά',
    ),
    'ηψημενον': (
      [
        ['cozido'],
      ],
      'ἕψω',
    ),
    'ενδοσθιοισ': (
      [
        ['entranha'],
      ],
      'ἔνδοσθια',
    ),
    'αφανιειτε': (
      [
        ['eliminar'],
      ],
      'ἀφανίζω',
    ),
    'γειωραισ': (
      [
        ['estrangeiro'],
      ],
      'γηόρας',
    ),
    'καθιξετε': (
      [
        ['passar'],
      ],
      'καθίκω',
    ),
    'αιχμαλωτιδοσ': (
      [
        ['prisioneira'],
      ],
      'αἰχμαλωτίς',
    ),
    'κατεβιαζοντο': (
      [
        ['forçar'],
      ],
      'καταβιάζω',
    ),
    'ενδεδεμενα': (
      [
        ['amarrado'],
      ],
      'ἐνδέω',
    ),
    'αργυρωνητον': (
      [
        ['comprado por prata'],
      ],
      'ἀργυρώνητος',
    ),
    'προσελθοντι': (
      [
        ['prosélito'],
      ],
      'προσήλυτος',
    ),
    'οθομ': (
      [
        ['Etã'],
      ],
      'Ὄθομ',
    ),
    'στρατοπεδευσατωσαν': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'στρατοπεδευσεισ': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'συναπηγαγεν': (
      [
        ['reunir-se'],
      ],
      'συναπάγω',
    ),
    'παρεμβεβληκοτασ': (
      [
        ['acampar'],
      ],
      'παρεμβάλλω',
    ),
    'αναζευξατωσαν': (
      [
        ['partir'],
      ],
      'ἀναζεύγνυμι',
    ),
    'συνεμιξαν': (
      [
        ['aproximar-se'],
      ],
      'συμμίσγω',
    ),
    'υπηγαγεν': (
      [
        ['recuar'],
      ],
      'ὑπάγω',
    ),
    'αποκαταστητω': (
      [
        ['voltar'],
      ],
      'ἀποκαθίστημι',
    ),
    'επαναστραφεν': (
      [
        ['voltar'],
      ],
      'ἐπαναστρέφω',
    ),
    'μερρα': (
      [
        ['Mara'],
      ],
      'Μερρά',
    ),
    'μερρασ': (
      [
        ['Mara'],
      ],
      'Μερράς',
    ),
    'λεβητων': (
      [
        ['panela'],
      ],
      'λέβης',
    ),
    'εισακηκοεν': (
      [
        ['ouvir'],
      ],
      'εἰσακούω',
    ),
    'συσκηνιοισ': (
      [
        ['companheiro de tenda'],
      ],
      'σύσκηνος',
    ),
    'καταλιπετω': (
      [
        ['deixar'],
      ],
      'καταλείπω',
    ),
    'πεσσετε': (
      [
        ['cozer'],
      ],
      'πέσσω',
    ),
    'εψετε': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'καταλιπετε': (
      [
        ['guardar'],
      ],
      'καταλείπω',
    ),
    'αποθησεισ': (
      [
        ['guardar'],
      ],
      'ἀποτίθημι',
    ),
    'απεθετο': (
      [
        ['pôr'],
      ],
      'ἀποτίθημι',
    ),
    'ετρεψατο': (
      [
        ['derrotar'],
      ],
      'τρέπω',
    ),
    'συναντιλημψονται': (
      [
        ['ajudar'],
      ],
      'συναντιλαμβάνω',
    ),
    'γαμβρον': (
      [
        ['sogro'],
      ],
      'γαμβρός',
    ),
    'αφορισαι': (
      [
        ['limitar'],
      ],
      'ἀφορίζω',
    ),
    'βιαζεσθωσαν': (
      [
        ['irromper'],
      ],
      'βιάζω',
    ),
    'τμητουσ': (
      [
        ['lavrado'],
      ],
      'τμητός',
    ),
    'αναβαθμισιν': (
      [
        ['degrau'],
      ],
      'ἀναβαθμός',
    ),
    'ηγαπηκα': (
      [
        ['amar'],
      ],
      'ἀγαπάω',
    ),
    'τρυπησει': (
      [
        ['furar'],
      ],
      'τρυπάω',
    ),
    'οπητιω': (
      [
        ['furador'],
      ],
      'ὀπητίον',
    ),
    'καθωμολογησατο': (
      [
        ['desposar'],
      ],
      'καθομολογέω',
    ),
    'απολυτρωσει': (
      [
        ['resgatar'],
      ],
      'ἀπολυτρόω',
    ),
    'καθομολογησηται': (
      [
        ['desposar'],
      ],
      'καθομολογέω',
    ),
    'εκτυφλωση': (
      [
        ['cegar'],
      ],
      'ἐκτυφλόω',
    ),
    'κερατιστησ': (
      [
        ['chifrudo'],
      ],
      'κερατιστής',
    ),
    // Lote LXX sem significado (75)
    'διαμεμαρτυρημενοι': (
      [
        ['advertido'],
      ],
      'διαμαρτύρομαι',
    ),
    'διορυγματι': (
      [
        ['buraco'],
      ],
      'διόρυγμα',
    ),
    'εγκαλουμενησ': (
      [
        ['contestado'],
      ],
      'ἐγκαλέω',
    ),
    'αλουσ': (
      [
        ['culpado'],
      ],
      'ἁλίσκομαι',
    ),
    'φερνιει': (
      [
        ['dar o dote'],
      ],
      'φερνίζω',
    ),
    'ολεθρευθησεται': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'καταβοησωσι': (
      [
        ['clamar'],
      ],
      'καταβοάω',
    ),
    'ενεχυρασησ': (
      [
        ['penhorar'],
      ],
      'ἐνεχυράζω',
    ),
    'καθυστερησεισ': (
      [
        ['atrasar'],
      ],
      'καθυστερέω',
    ),
    'εμπλατυνω': (
      [
        ['alargar'],
      ],
      'ἐμπλατύνω',
    ),
    'εχθρευσω': (
      [
        ['ser inimigo'],
      ],
      'ἐχθρεύω',
    ),
    'εγκαθημενουσ': (
      [
        ['morador'],
      ],
      'ἐγκαθίζω',
    ),
    'εγκαθησονται': (
      [
        ['habitar'],
      ],
      'ἐγκαθίζω',
    ),
    'κρατηρασ': (
      [
        ['bacia'],
      ],
      'κρατήρ',
    ),
    'καθαριοτητι': (
      [
        ['limpeza'],
      ],
      'καθαριότης',
    ),
    'πυξια': (
      [
        ['tábua'],
      ],
      'πυξίον',
    ),
    'τορευτα': (
      [
        ['lavrado'],
      ],
      'τορευτός',
    ),
    'παλαιστου': (
      [
        ['palmo'],
      ],
      'παλαιστή',
    ),
    'κυματιον': (
      [
        ['moldura'],
      ],
      'κυμάτιον',
    ),
    'τορευτην': (
      [
        ['lavrado'],
      ],
      'τορευτός',
    ),
    'τορευτη': (
      [
        ['lavrado'],
      ],
      'τορευτός',
    ),
    'υποθεματα': (
      [
        ['suporte'],
      ],
      'ὑπόθεμα',
    ),
    'αλληλαισ': (
      [
        ['entre si'],
      ],
      'ἀλλήλων',
    ),
    'επιδιπλωσεισ': (
      [
        ['dobra'],
      ],
      'ἐπίδιπλωσις',
    ),
    'αγκυλων': (
      [
        ['gancho'],
      ],
      'ἀγκύλη',
    ),
    'αγκωνισκουσ': (
      [
        ['cantoneira'],
      ],
      'ἀγκωνίσκος',
    ),
    'συμβλησιν': (
      [
        ['encaixe'],
      ],
      'σύμβλησις',
    ),
    'διικνεισθω': (
      [
        ['atravessar'],
      ],
      'διικνέομαι',
    ),
    'επισπαστρον': (
      [
        ['cortina'],
      ],
      'ἐπίσπαστρον',
    ),
    'χωνευσεισ': (
      [
        ['fundir'],
      ],
      'χωνεύω',
    ),
    'περιχαλκωσεισ': (
      [
        ['revestir'],
      ],
      'περιχαλκόω',
    ),
    'σανιδωτον': (
      [
        ['de tábuas'],
      ],
      'σανιδωτός',
    ),
    'παραδειχθεν': (
      [
        ['mostrado'],
      ],
      'παραδείκνυμι',
    ),
    'ραφιδευτου': (
      [
        ['tecelão'],
      ],
      'ῥαφιδευτής',
    ),
    'κατηργυρωμενοι': (
      [
        ['revestido de prata'],
      ],
      'καταργυρόω',
    ),
    'ατρυγον': (
      [
        ['puro'],
      ],
      'ἄτρυγος',
    ),
    'κοσυμβωτον': (
      [
        ['bordado'],
      ],
      'κοσυμβωτός',
    ),
    'εξηρτημεναι': (
      [
        ['pendente'],
      ],
      'ἐξαρτάω',
    ),
    'επωμιδων': (
      [
        ['ombreira'],
      ],
      'ἐπωμίς',
    ),
    'γλυψεισ': (
      [
        ['gravar'],
      ],
      'γλύφω',
    ),
    'λιθουργικησ': (
      [
        ['lapidação'],
      ],
      'λιθουργικός',
    ),
    'διαγλυψεισ': (
      [
        ['gravar'],
      ],
      'διαγλύφω',
    ),
    'καταμεμιγμενα': (
      [
        ['entrelaçado'],
      ],
      'καταμίγνυμι',
    ),
    'παρωμιδασ': (
      [
        ['ombreira'],
      ],
      'παρωμίς',
    ),
    'καθυφανεισ': (
      [
        ['tecer'],
      ],
      'καθυφαίνω',
    ),
    'περικεκαλυμμενα': (
      [
        ['engastado'],
      ],
      'περικαλύπτω',
    ),
    'γλυφαι': (
      [
        ['gravura'],
      ],
      'γλυφή',
    ),
    'περιστομιου': (
      [
        ['abertura'],
      ],
      'περιστόμιον',
    ),
    'συνυφασμενην': (
      [
        ['tecido'],
      ],
      'συνυφαίνω',
    ),
    'κωδωνα': (
      [
        ['sino'],
      ],
      'κώδων',
    ),
    'εξιοντι': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'εκτυπωσεισ': (
      [
        ['gravar'],
      ],
      'ἐκτυπόω',
    ),
    'κοσυμβοι': (
      [
        ['bordado'],
      ],
      'κόσυμβος',
    ),
    'επαξονται': (
      [
        ['trazer'],
      ],
      'ἐπάγω',
    ),
    'προτεθειμενων': (
      [
        ['posto'],
      ],
      'προτίθημι',
    ),
    'αφωρισται': (
      [
        ['separado'],
      ],
      'ἀφορίζω',
    ),
    'σκυταλαισ': (
      [
        ['vara'],
      ],
      'σκυτάλη',
    ),
    'σκυταλασ': (
      [
        ['vara'],
      ],
      'σκυτάλη',
    ),
    'συνθετον': (
      [
        ['composto'],
      ],
      'σύνθετος',
    ),
    'πενομενοσ': (
      [
        ['pobre'],
      ],
      'πένης',
    ),
    'κατεργον': (
      [
        ['serviço'],
      ],
      'κάτεργον',
    ),
    'ονυχα': (
      [
        ['onicha'],
      ],
      'ὄνυξ',
    ),
    'χαλβανην': (
      [
        ['gálbano'],
      ],
      'χαλβάνη',
    ),
    'ηδυσμου': (
      [
        ['odoroso'],
      ],
      'ἡδυσμός',
    ),
    'συγκοψεισ': (
      [
        ['moer'],
      ],
      'συγκόπτω',
    ),
    'ανακεκλημαι': (
      [
        ['chamar'],
      ],
      'ἀνακαλέω',
    ),
    'αρχιτεκτονησαι': (
      [
        ['arquitetar'],
      ],
      'ἀρχιτεκτονέω',
    ),
    'λιθουργικα': (
      [
        ['lapidação'],
      ],
      'λιθουργικός',
    ),
    'αχισαμαχ': (
      [
        ['Aolisamaque'],
      ],
      'Ἀχισαμάχ',
    ),
    'γνωτε': (
      [
        ['saber'],
      ],
      'γιγνώσκω',
    ),
    'καταγεγραμμεναι': (
      [
        ['escrito'],
      ],
      'καταγράφω',
    ),
    'κεκολαμμενη': (
      [
        ['gravado'],
      ],
      'κολάπτω',
    ),
    'ιτω': (
      [
        ['vir'],
      ],
      'εἶμι',
    ),
    'πενθικοισ': (
      [
        ['luto'],
      ],
      'πενθικός',
    ),
    'κατενοουσαν': (
      [
        ['observar'],
      ],
      'κατανοέω',
    ),
    'απιοντοσ': (
      [
        ['partir'],
      ],
      'ἀπείμι',
    ),
    'απελυετο': (
      [
        ['voltar'],
      ],
      'ἀπέρχομαι',
    ),
    'συναποστελεισ': (
      [
        ['enviar'],
      ],
      'συναποστέλλω',
    ),
    'ελαξευσεν': (
      [
        ['lavrar'],
      ],
      'λαξεύω',
    ),
    'διανενησμενον': (
      [
        ['dobrado'],
      ],
      'διανέω',
    ),
    'παραρρυματα': (
      [
        ['cortina'],
      ],
      'παραρρύμματα',
    ),
    'διατονια': (
      [
        ['travessa'],
      ],
      'διατόνιον',
    ),
    'κατεργα': (
      [
        ['serviço'],
      ],
      'κάτεργον',
    ),
    'συνθεσεισ': (
      [
        ['cordão'],
      ],
      'σύνθεσις',
    ),
    'ανακεκληκεν': (
      [
        ['chamar'],
      ],
      'ἀνακαλέω',
    ),
    'αρχιτεκτονειν': (
      [
        ['arquitetar'],
      ],
      'ἀρχιτεκτονέω',
    ),
    'λιθουργησαι': (
      [
        ['lapidar'],
      ],
      'λιθουργέω',
    ),
    'προσκατελιπον': (
      [
        ['sobrar'],
      ],
      'προκαταλείπω',
    ),
    // Lote LXX sem significado (76)
    'συνυφαναι': (
      [
        ['tecer junto'],
      ],
      'συνηφαίνω',
    ),
    'διανενησμενω': (
      [
        ['dobrado'],
      ],
      'διανέω',
    ),
    'συμπεπορπημενουσ': (
      [
        ['preso'],
      ],
      'συμπορπάω',
    ),
    'περισεσιαλωμενουσ': (
      [
        ['envolto'],
      ],
      'περισειάω',
    ),
    'γεγλυμμενουσ': (
      [
        ['gravado'],
      ],
      'γλύφω',
    ),
    'εκκεκολαμμενουσ': (
      [
        ['esculpido'],
      ],
      'ἐκκολάπτω',
    ),
    'εκκολαμμα': (
      [
        ['escultura'],
      ],
      'ἐκκόλαμμα',
    ),
    'συνυφανθη': (
      [
        ['tecer'],
      ],
      'συνηφαίνω',
    ),
    'περικεκυκλωμενα': (
      [
        ['circundado'],
      ],
      'περικυκλόω',
    ),
    'εγγεγραμμενα': (
      [
        ['inscrito'],
      ],
      'ἐγγράφω',
    ),
    'συμβολασ': (
      [
        ['encaixe'],
      ],
      'συμβολή',
    ),
    'συνυφησ': (
      [
        ['tecido'],
      ],
      'συνηφής',
    ),
    'διυφασμενον': (
      [
        ['tecido'],
      ],
      'διυφαίνω',
    ),
    'συμπλεκτον': (
      [
        ['entrelaçado'],
      ],
      'συμπλέκω',
    ),
    'κωδων': (
      [
        ['sino'],
      ],
      'κώδων',
    ),
    'εκτετυπωμενα': (
      [
        ['gravado'],
      ],
      'ἐκτυπόω',
    ),
    'κατακεχρυσωμενουσ': (
      [
        ['dourado'],
      ],
      'καταχρυσόω',
    ),
    'ψαλιδασ': (
      [
        ['argola'],
      ],
      'ψαλίς',
    ),
    'εξισουμενον': (
      [
        ['igual'],
      ],
      'ἐξισόω',
    ),
    'συνεταγη': (
      [
        ['ordenar'],
      ],
      'συντάσσω',
    ),
    'ηρχιτεκτονησεν': (
      [
        ['arquitetar'],
      ],
      'ἀρχιτεκτονέω',
    ),
    'ραφιδευτα': (
      [
        ['bordado'],
      ],
      'ῥαφιδευτός',
    ),
    'βλαστοι': (
      [
        ['ramo'],
      ],
      'βλαστός',
    ),
    'εξισουμενοι': (
      [
        ['igual'],
      ],
      'ἐξισόω',
    ),
    'καρυωτα': (
      [
        ['copo'],
      ],
      'καρυωτός',
    ),
    'ενθεμια': (
      [
        ['receptáculo'],
      ],
      'ἐνθέμιον',
    ),
    'ενθεμιον': (
      [
        ['receptáculo'],
      ],
      'ἐνθέμιον',
    ),
    'καταστασιασασι': (
      [
        ['rebelar-se'],
      ],
      'καταστασιάζω',
    ),
    'κατοπτρων': (
      [
        ['espelho'],
      ],
      'κάτοπτρον',
    ),
    'κατεκοσμησεν': (
      [
        ['adornar'],
      ],
      'κατακοσμέω',
    ),
    'προκειμενουσ': (
      [
        ['posto'],
      ],
      'πρόκειμαι',
    ),
    'προθησεισ': (
      [
        ['pôr'],
      ],
      'προτίθημι',
    ),
    'διενεβαλεν': (
      [
        ['passar'],
      ],
      'διαβάλλω',
    ),
    'προεθηκεν': (
      [
        ['pôr'],
      ],
      'προτίθημι',
    ),
    'αναζυγαισ': (
      [
        ['marcha'],
      ],
      'ἀναζυγή',
    ),
    'εκδειραντεσ': (
      [
        ['esfolar'],
      ],
      'ἐκδείρω',
    ),
    'στραγγιει': (
      [
        ['derramar'],
      ],
      'στραγγίζω',
    ),
    'προλοβον': (
      [
        ['papo'],
      ],
      'πρόλοβος',
    ),
    'πεπεμμενην': (
      [
        ['cozido'],
      ],
      'πέσσω',
    ),
    'πεφυραμενη': (
      [
        ['amassar'],
      ],
      'φυράω',
    ),
    'διαθρυψεισ': (
      [
        ['esfarelar'],
      ],
      'διαθρύπτω',
    ),
    'ερικτα': (
      [
        ['tenro'],
      ],
      'ἐρικτός',
    ),
    'χιδρων': (
      [
        ['grão torrado'],
      ],
      'χίδρον',
    ),
    'ψοαισ': (
      [
        ['rim'],
      ],
      'ψόα',
    ),
    'προσρανει': (
      [
        ['aspergir'],
      ],
      'προσραίνω',
    ),
    'καρπωσεωσ': (
      [
        ['holocausto'],
      ],
      'κάρπωσις',
    ),
    'συνοιδεν': (
      [
        ['saber'],
      ],
      'σύνοιδα',
    ),
    'σφονδυλου': (
      [
        ['pescoço'],
      ],
      'σφόνδυλος',
    ),
    'καταστραγγιει': (
      [
        ['derramar'],
      ],
      'καταστραγγίζω',
    ),
    'αποτεισαι': (
      [
        ['restituir'],
      ],
      'ἀποτίνω',
    ),
    'καταναλωση': (
      [
        ['consumir'],
      ],
      'καταναλίσκω',
    ),
    'στοιβασει': (
      [
        ['empilhar'],
      ],
      'στοιβάζω',
    ),
    'πεφθησεται': (
      [
        ['cozer'],
      ],
      'πέσσω',
    ),
    'εισενεχθη': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'ζυμιταισ': (
      [
        ['fermentado'],
      ],
      'ζυμίτης',
    ),
    'θυσιαζη': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'καθηγιασμενον': (
      [
        ['consagrado'],
      ],
      'καθαγιάζω',
    ),
    'ερρανεν': (
      [
        ['aspergir'],
      ],
      'ῥαίνω',
    ),
    'εκρεανομησεν': (
      [
        ['cortar em pedaços'],
      ],
      'ἐκρεανομία',
    ),
    'προσερρανεν': (
      [
        ['aspergir'],
      ],
      'προσραίνω',
    ),
    'εψησατε': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'συντετακται': (
      [
        ['ordenar'],
      ],
      'συντάσσω',
    ),
    'στηθυνια': (
      [
        ['peito'],
      ],
      'στηθύνιον',
    ),
    'κατενυχθη': (
      [
        ['humilhar-se'],
      ],
      'κατανύσσομαι',
    ),
    'αποκιδαρωσετε': (
      [
        ['desgrenhar'],
      ],
      'ἀποκιδαρόω',
    ),
    'ενεπυρισθησαν': (
      [
        ['queimar'],
      ],
      'ἐμπυρίζω',
    ),
    'ενεπεπυριστο': (
      [
        ['queimar'],
      ],
      'ἐμπυρίζω',
    ),
    'εξιλασησθε': (
      [
        ['fazer expiação'],
      ],
      'ἐξιλάσκομαι',
    ),
    'προσαγειοχασιν': (
      [
        ['oferecer'],
      ],
      'προσάγω',
    ),
    'αττακην': (
      [
        ['gafanhoto'],
      ],
      'ἀττάκη',
    ),
    'οφιομαχην': (
      [
        ['saltador'],
      ],
      'ὀφιομάχης',
    ),
    'ασπαλαξ': (
      [
        ['toupeira'],
      ],
      'ἀσπάλαξ',
    ),
    'κυθροποδεσ': (
      [
        ['vaso'],
      ],
      'κυθρόπους',
    ),
    'σπερματισθη': (
      [
        ['conceber'],
      ],
      'σπερματίζω',
    ),
    'χωρισμου': (
      [
        ['separação'],
      ],
      'χωρισμός',
    ),
    'εξανθηση': (
      [
        ['espalhar-se'],
      ],
      'ἐξανθέω',
    ),
    'υγιασθη': (
      [
        ['cicatrizar'],
      ],
      'ὑγιάζω',
    ),
    'υγιασθεν': (
      [
        ['cicatrizado'],
      ],
      'ὑγιάζω',
    ),
    'τηλαυγεσ': (
      [
        ['brilhante'],
      ],
      'τηλαυγής',
    ),
    'υποπυρριζον': (
      [
        ['avermelhado'],
      ],
      'ὑποπυρρίζω',
    ),
    'εκλευκον': (
      [
        ['esbranquiçado'],
      ],
      'ἔκλευκος',
    ),
    'διαχυθη': (
      [
        ['espalhar'],
      ],
      'διαχέω',
    ),
    'ξανθησ': (
      [
        ['loiro'],
      ],
      'ξανθός',
    ),
    'υγιακεν': (
      [
        ['sarar'],
      ],
      'ὑγιάζω',
    ),
    'αλφοσ': (
      [
        ['mancha branca'],
      ],
      'ἀλφός',
    ),
    'φαλακροσ': (
      [
        ['calvo'],
      ],
      'φαλακρός',
    ),
    'αναφαλαντοσ': (
      [
        ['calvo frontal'],
      ],
      'ἀναφάλαντος',
    ),
    'μιανσει': (
      [
        ['impuro'],
      ],
      'μιαίνω',
    ),
    'ερεω': (
      [
        ['lã'],
      ],
      'ἐρεῖος',
    ),
    'χλωριζουσα': (
      [
        ['esverdeado'],
      ],
      'χλωρίζω',
    ),
    // Lote LXX sem significado (77)
    'στημονα': (
      [
        ['urdume'],
      ],
      'στήμων',
    ),
    'απορρηξει': (
      [
        ['rasgar'],
      ],
      'ἀπορρήγνυμι',
    ),
    'ερεου': (
      [
        ['lã'],
      ],
      'ἐρεῖος',
    ),
    'κλωστον': (
      [
        ['tecido'],
      ],
      'κλωστός',
    ),
    'κοτυλησ': (
      [
        ['copo'],
      ],
      'κοτύλη',
    ),
    'χλωριζουσασ': (
      [
        ['esverdeado'],
      ],
      'χλωρίζω',
    ),
    'απεξυσμενουσ': (
      [
        ['arrancado'],
      ],
      'ἀποξέω',
    ),
    'ορνιθιω': (
      [
        ['pássaro'],
      ],
      'ὀρνίθιον',
    ),
    'κεκλωσμενω': (
      [
        ['torcido'],
      ],
      'κεκλωσμένος',
    ),
    'ουλησ': (
      [
        ['cicatriz'],
      ],
      'οὐλή',
    ),
    'προσσιελιση': (
      [
        ['cuspir'],
      ],
      'προσσιελίσσω',
    ),
    'κοιταζηται': (
      [
        ['deitar-se'],
      ],
      'κοιτάζω',
    ),
    'αιμορροουση': (
      [
        ['fluxo de sangue'],
      ],
      'αἱμορροούσα',
    ),
    'λινη': (
      [
        ['linho'],
      ],
      'λινούς',
    ),
    'εκτισμενη': (
      [
        ['habitado'],
      ],
      'ἐκτίζω',
    ),
    'διεσταλμενον': (
      [
        ['enviado'],
      ],
      'διαστέλλω',
    ),
    'κατωκησατε': (
      [
        ['habitar'],
      ],
      'κατοικέω',
    ),
    'ενδογενουσ': (
      [
        ['nascida em casa'],
      ],
      'ἐνδογενής',
    ),
    'ομοπατρια': (
      [
        ['meio-irmã'],
      ],
      'ὁμοπατρία',
    ),
    'χωρισμω': (
      [
        ['separação'],
      ],
      'χωρισμός',
    ),
    'προσελευση': (
      [
        ['aproximar-se'],
      ],
      'προσέρχομαι',
    ),
    'σπερματισμον': (
      [
        ['acasalamento'],
      ],
      'σπερματισμός',
    ),
    'αθυτον': (
      [
        ['inaceitável'],
      ],
      'ἄθυτος',
    ),
    'κατοχευσεισ': (
      [
        ['cruzar'],
      ],
      'κατοχεύω',
    ),
    'ετεροζυγω': (
      [
        ['diverso'],
      ],
      'ἑτερόζυγος',
    ),
    'υφασμενον': (
      [
        ['tecido'],
      ],
      'ὑφαίνω',
    ),
    'διαπεφυλαγμενη': (
      [
        ['reservado'],
      ],
      'διαφυλάσσω',
    ),
    'περικαθαριειτε': (
      [
        ['limpar'],
      ],
      'περικαθαρίζω',
    ),
    'απερικαθαρτοσ': (
      [
        ['impuro'],
      ],
      'ἀπερικαθάρτης',
    ),
    'οιωνιεισθε': (
      [
        ['agourar'],
      ],
      'οἰωνίζω',
    ),
    'ορνιθοσκοπησεσθε': (
      [
        ['observar aves'],
      ],
      'ὀρνιθοσκοπέω',
    ),
    'σισοην': (
      [
        ['raspagem'],
      ],
      'σισόη',
    ),
    'στικτα': (
      [
        ['tatuado'],
      ],
      'στικτός',
    ),
    'προσγεγενημενων': (
      [
        ['prosélito'],
      ],
      'προσήλυτος',
    ),
    'υπεριδωσιν': (
      [
        ['desprezar'],
      ],
      'ὑπερίδω',
    ),
    'ομονοουντασ': (
      [
        ['concordar'],
      ],
      'ὁμονοέω',
    ),
    'κοιτασιαν': (
      [
        ['cópula'],
      ],
      'κοιτασία',
    ),
    'οικειοτητα': (
      [
        ['parentesco'],
      ],
      'οἰκειότης',
    ),
    'διωρισα': (
      [
        ['separar'],
      ],
      'διορίζω',
    ),
    'επαοιδοσ': (
      [
        ['encantador'],
      ],
      'ἐπαοιδός',
    ),
    'αποκιδαρωσει': (
      [
        ['descobrir'],
      ],
      'ἀποκιδαρόω',
    ),
    'κολοβορριν': (
      [
        ['mutilado no nariz'],
      ],
      'κολοβόῤῥις',
    ),
    'ωτοτμητοσ': (
      [
        ['mutilado'],
      ],
      'ὠτότμητος',
    ),
    'εφηλοσ': (
      [
        ['mancha'],
      ],
      'ἔφηλος',
    ),
    'μονορχισ': (
      [
        ['testículo'],
      ],
      'μόνορχις',
    ),
    'γλωσσοτμητον': (
      [
        ['mutilado a língua'],
      ],
      'γλωσσότμητος',
    ),
    'μυρμηκιωντα': (
      [
        ['verruga'],
      ],
      'μυρμηκιάω',
    ),
    'ψωραγριωντα': (
      [
        ['sarnento'],
      ],
      'ψωραγριάω',
    ),
    'ωτοτμητον': (
      [
        ['mutilado a orelha'],
      ],
      'ὠτότμητος',
    ),
    'κολοβοκερκον': (
      [
        ['cauda cortada'],
      ],
      'κολοβόκερκος',
    ),
    'θλαδιαν': (
      [
        ['esmagado'],
      ],
      'θλαδίας',
    ),
    'εκτεθλιμμενον': (
      [
        ['esmagado'],
      ],
      'ἐκθλίβω',
    ),
    'εκτομιαν': (
      [
        ['castrado'],
      ],
      'ἐκτομίας',
    ),
    'απεσπασμενον': (
      [
        ['arrancado'],
      ],
      'ἀποσπάω',
    ),
    'φθαρματα': (
      [
        ['defeito'],
      ],
      'φθάρμα',
    ),
    'εσπερινων': (
      [
        ['tarde'],
      ],
      'ἑσπερινός',
    ),
    'εζυμωμενοι': (
      [
        ['fermentado'],
      ],
      'ζυμόω',
    ),
    'πεφθησονται': (
      [
        ['assar'],
      ],
      'πέσσω',
    ),
    'καλλυνθρα': (
      [
        ['ramo de palmeira'],
      ],
      'κάλλυνθρον',
    ),
    'δασεισ': (
      [
        ['denso'],
      ],
      'δασύς',
    ),
    'ιτεασ': (
      [
        ['salgueiro'],
      ],
      'ἰτέα',
    ),
    'κατωκισα': (
      [
        ['habitar'],
      ],
      'κατοικίζω',
    ),
    'προκειμενα': (
      [
        ['posto'],
      ],
      'πρόκειμαι',
    ),
    'θυσιαζομενων': (
      [
        ['sacrificado'],
      ],
      'θυσιάζω',
    ),
    'δαβρι': (
      [
        ['Dibri'],
      ],
      'Δαβρί',
    ),
    'εκθερισεισ': (
      [
        ['ceifar'],
      ],
      'ἐκθερίζω',
    ),
    'εκτρυγησεισ': (
      [
        ['vindimar'],
      ],
      'ἐκτρυγάω',
    ),
    'οικητην': (
      [
        ['habitável'],
      ],
      'οἰκητός',
    ),
    'τετειχισμενη': (
      [
        ['murado'],
      ],
      'τειχίζω',
    ),
    'καταμεριειτε': (
      [
        ['dividir'],
      ],
      'καταμερίζω',
    ),
    'ψωραν': (
      [
        ['sarna'],
      ],
      'ψώρα',
    ),
    'σφακελιζοντασ': (
      [
        ['gangrenar'],
      ],
      'σφακελίζω',
    ),
    'πεψουσιν': (
      [
        ['assar'],
      ],
      'πέσσω',
    ),
    'εξαγορευσουσιν': (
      [
        ['confessar'],
      ],
      'ἐξαγορεύω',
    ),
    'εξηκονταετουσ': (
      [
        ['sessenta anos'],
      ],
      'ἑξηκονταετής',
    ),
    'εξηκονταετων': (
      [
        ['sessenta anos'],
      ],
      'ἑξηκονταετής',
    ),
    'ανθυφαιρεθησεται': (
      [
        ['deduzir'],
      ],
      'ἀνθυφαιρέω',
    ),
    'καθαγιασει': (
      [
        ['consagrar'],
      ],
      'καθαγιάζω',
    ),
    'ανακληθεντασ': (
      [
        ['mencionado'],
      ],
      'ἀνακαλέω',
    ),
    'επηξονουσαν': (
      [
        ['contar'],
      ],
      'ἐπαξονέω',
    ),
    'σημεασ': (
      [
        ['estandarte'],
      ],
      'σημαία',
    ),
    'εξηρον': (
      [
        ['levantar'],
      ],
      'ἐξαίρω',
    ),
    'λαηλ': (
      [
        ['Lael'],
      ],
      'Λαήλ',
    ),
    'σααρισ': (
      [
        ['Saar'],
      ],
      'Σααρίς',
    ),
    'σουριηλ': (
      [
        ['Zuriel'],
      ],
      'Σουριήλ',
    ),
    'εκλυτρωσιν': (
      [
        ['resgate'],
      ],
      'ἐκλύτρωσις',
    ),
    'συσκιαζον': (
      [
        ['sombrear'],
      ],
      'συσκιάζω',
    ),
    'ολεθρευσητε': (
      [
        ['exterminar'],
      ],
      'ὀλεθρεύω',
    ),
    'αποδιδομενον': (
      [
        ['restituído'],
      ],
      'ἀποδίδωμι',
    ),
    'πεπρησμενην': (
      [
        ['inchado'],
      ],
      'πιμπράω',
    ),
    // Lote LXX sem significado (78)
    'πρησαι': (
      [
        ['inchar'],
      ],
      'πρήθω',
    ),
    'εκσπερματιει': (
      [
        ['conceber'],
      ],
      'ἐκσπερματίζω',
    ),
    'σταφιδα': (
      [
        ['uva passa'],
      ],
      'σταφίς',
    ),
    'λαμπηνικασ': (
      [
        ['coberto'],
      ],
      'λαμπηνικός',
    ),
    'θυισκων': (
      [
        ['incensário'],
      ],
      'θυίσκος',
    ),
    'χιμαροι': (
      [
        ['cabrito'],
      ],
      'χίμαρος',
    ),
    'εγκαινωσισ': (
      [
        ['dedicação'],
      ],
      'ἐγκαίνωσις',
    ),
    'αφαγνιεισ': (
      [
        ['purificar'],
      ],
      'ἀφαγνίζω',
    ),
    'απαρωσιν': (
      [
        ['partir'],
      ],
      'ἀπαίρω',
    ),
    'μαδιανιτη': (
      [
        ['midianita'],
      ],
      'Μαδιανίτης',
    ),
    'σικυασ': (
      [
        ['pepino'],
      ],
      'σίκυος',
    ),
    'πεπονασ': (
      [
        ['melão'],
      ],
      'πέπων',
    ),
    'κρομμυα': (
      [
        ['cebola'],
      ],
      'κρόμμυον',
    ),
    'σκορδα': (
      [
        ['alho'],
      ],
      'σκόρδον',
    ),
    'καταξηροσ': (
      [
        ['seco'],
      ],
      'κατάξηρος',
    ),
    'ηψουν': (
      [
        ['cozinhar'],
      ],
      'ἕψω',
    ),
    'οψοσ': (
      [
        ['peixe'],
      ],
      'ὄψον',
    ),
    'επικαταλημψεται': (
      [
        ['alcançar'],
      ],
      'ἐπικαταλαμβάνω',
    ),
    'καταγεγραμμενων': (
      [
        ['registrado'],
      ],
      'καταγράφω',
    ),
    'εκελεκτοσ': (
      [
        ['escolhido'],
      ],
      'ἐκλέγω',
    ),
    'διπηχυ': (
      [
        ['dois côvados'],
      ],
      'δίπηχυς',
    ),
    'αιθιοπισσησ': (
      [
        ['etíope'],
      ],
      'Αἰθιόπισσα',
    ),
    'αιθιοπισσαν': (
      [
        ['etíope'],
      ],
      'Αἰθιόπισσα',
    ),
    'αφορισθητω': (
      [
        ['excluir'],
      ],
      'ἀφορίζω',
    ),
    'ραφου': (
      [
        ['Rafa'],
      ],
      'Ραφού',
    ),
    'σουδι': (
      [
        ['Sudi'],
      ],
      'Σουδί',
    ),
    'σαθουρ': (
      [
        ['Satur'],
      ],
      'Σαθούρ',
    ),
    'ναβι': (
      [
        ['Nabi'],
      ],
      'Ναβί',
    ),
    'ιαβι': (
      [
        ['Javi'],
      ],
      'Ἰαβί',
    ),
    'μακχι': (
      [
        ['Maqui'],
      ],
      'Μακχί',
    ),
    'ατειχιστοισ': (
      [
        ['sem muro'],
      ],
      'ἀτείχιστος',
    ),
    'εφααθ': (
      [
        ['Lebo-Hamate'],
      ],
      'Ἐφαάθ',
    ),
    'θελαμιν': (
      [
        ['Talmai'],
      ],
      'Θελαμίν',
    ),
    'υπερμηκεισ': (
      [
        ['alto'],
      ],
      'ὑπερμήκης',
    ),
    'εκτριψεισ': (
      [
        ['apagar'],
      ],
      'ἐκτρίβω',
    ),
    'επηκολουθησεν': (
      [
        ['seguir'],
      ],
      'ἐπακολουθέω',
    ),
    'γογγυσιν': (
      [
        ['murmuração'],
      ],
      'γόγγυσις',
    ),
    'κατηριθμημενοι': (
      [
        ['contado'],
      ],
      'καταριθμέω',
    ),
    'επισυνεσταμενη': (
      [
        ['reunido'],
      ],
      'ἐπισυνίστημι',
    ),
    'κατειπαντεσ': (
      [
        ['difamar'],
      ],
      'κατειπεῖν',
    ),
    'διαβιασαμενοι': (
      [
        ['ousar'],
      ],
      'διαβιάζομαι',
    ),
    'ετρεψαντο': (
      [
        ['repelir'],
      ],
      'τρέπω',
    ),
    'ερμαν': (
      [
        ['Horma'],
      ],
      'Ἑρμάν',
    ),
    'ακουσιων': (
      [
        ['involuntário'],
      ],
      'ἀκούσιος',
    ),
    'ακουσιασθεισησ': (
      [
        ['involuntário'],
      ],
      'ἀκουσιάζω',
    ),
    'αυν': (
      [
        ['On'],
      ],
      'Αὐν',
    ),
    'κατανιστασθε': (
      [
        ['exaltar-se'],
      ],
      'κατανίστημι',
    ),
    'καταρχεισ': (
      [
        ['chefe'],
      ],
      'κατάρχης',
    ),
    'επισυνεστησεν': (
      [
        ['reunir'],
      ],
      'ἐπισυνίστημι',
    ),
    'συναπολησθε': (
      [
        ['perecer'],
      ],
      'συναπόλλυμι',
    ),
    'κατακεκαυμενων': (
      [
        ['queimado'],
      ],
      'κατακαίω',
    ),
    'προσηνεχθησαν': (
      [
        ['apresentar'],
      ],
      'προσφέρω',
    ),
    'κατακεκαυμενοι': (
      [
        ['queimado'],
      ],
      'κατακαίω',
    ),
    'απεκταγκατε': (
      [
        ['matar'],
      ],
      'ἀποκτείνω',
    ),
    'ενηρκτο': (
      [
        ['começar'],
      ],
      'ἄρχω',
    ),
    'απεθηκεν': (
      [
        ['depositar'],
      ],
      'ἀποτίθημι',
    ),
    'ανηκοων': (
      [
        ['desobediente'],
      ],
      'ἀνήκοος',
    ),
    'εξανηλωμεθα': (
      [
        ['perecer'],
      ],
      'ἐξαναλίσκω',
    ),
    'απολωλαμεν': (
      [
        ['perecer'],
      ],
      'ἀπόλλυμι',
    ),
    'παρανηλωμεθα': (
      [
        ['perecer'],
      ],
      'παραναλίσκω',
    ),
    'προστεθητωσαν': (
      [
        ['juntar-se'],
      ],
      'προστίθημι',
    ),
    'αποδιδοασιν': (
      [
        ['dar'],
      ],
      'ἀποδίδωμι',
    ),
    'επιθεματων': (
      [
        ['oferta'],
      ],
      'ἐπίθεμα',
    ),
    'επιδεκατου': (
      [
        ['dízimo'],
      ],
      'ἐπιδέκατος',
    ),
    'επιδεκατων': (
      [
        ['dízimo'],
      ],
      'ἐπιδέκατος',
    ),
    'πυρραν': (
      [
        ['vermelha'],
      ],
      'πυρρός',
    ),
    'κατακεκαυμενησ': (
      [
        ['queimado'],
      ],
      'κατακαίω',
    ),
    'εξαξομεν': (
      [
        ['tirar'],
      ],
      'ἐξάγω',
    ),
    'αθαριν': (
      [
        ['Atarim'],
      ],
      'Ἀθαρίμ',
    ),
    'χανανιν': (
      [
        ['cananeu'],
      ],
      'Χανανίν',
    ),
    'διακενω': (
      [
        ['vil'],
      ],
      'διακενός',
    ),
    'αφελετω': (
      [
        ['tirar'],
      ],
      'ἀφαιρέω',
    ),
    'αχελγαι': (
      [
        ['Ije-Abarim'],
      ],
      'Ἀχελγαί',
    ),
    'ζωοβ': (
      [
        ['Zoabe'],
      ],
      'Ζωόβ',
    ),
    'εξαρχετε': (
      [
        ['brotar'],
      ],
      'ἐξάρχω',
    ),
    'ναπην': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'συγκυρουσαισ': (
      [
        ['vizinho'],
      ],
      'συγκυρέω',
    ),
    'αινιγματισται': (
      [
        ['poeta'],
      ],
      'αἰνιγματιστής',
    ),
    'βαλααμ': (
      [
        ['Balaão'],
      ],
      'Βαλαάμ',
    ),
    'φαθουρα': (
      [
        ['Petor'],
      ],
      'Φαθουρά',
    ),
    'επιβεβηκει': (
      [
        ['montar'],
      ],
      'ἐπιβαίνω',
    ),
    'αυλαξιν': (
      [
        ['sulco'],
      ],
      'αὖλαξ',
    ),
    'εμπεπαιχασ': (
      [
        ['zombar'],
      ],
      'ἐμπαίγω',
    ),
    'υπερορασει': (
      [
        ['desprezar'],
      ],
      'ὑπεροράω',
    ),
    'ανθεστηκασ': (
      [
        ['opor-se'],
      ],
      'ἀνθίστημι',
    ),
    'συμπορευθητι': (
      [
        ['acompanhar'],
      ],
      'συμπορεύομαι',
    ),
    'εξηκριβασατο': (
      [
        ['contar'],
      ],
      'ἐξακριβόω',
    ),
    // Lote LXX sem significado (79)
    'καταρασαι': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'διαρτηθηναι': (
      [
        ['mudar'],
      ],
      'διαρτάω',
    ),
    'οιωνισμοσ': (
      [
        ['agouro'],
      ],
      'οἰωνισμός',
    ),
    'γαυριωθησεται': (
      [
        ['rugir'],
      ],
      'γαυριάω',
    ),
    'οιωνοισ': (
      [
        ['agouro'],
      ],
      'οἰωνός',
    ),
    'εστρατοπεδευκοτα': (
      [
        ['acampar'],
      ],
      'στρατοπεδεύω',
    ),
    'ναπαι': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'καταρωμενοι': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'συνεκροτησεν': (
      [
        ['bater'],
      ],
      'συγκροτέω',
    ),
    'μαδιανιτιν': (
      [
        ['midianita'],
      ],
      'Μαδιανῖτις',
    ),
    'σειρομαστην': (
      [
        ['lança'],
      ],
      'σειρομάστης',
    ),
    'απεκεντησεν': (
      [
        ['trespassar'],
      ],
      'ἀπεκκεντέω',
    ),
    'εξανηλωσα': (
      [
        ['exterminar'],
      ],
      'ἐξαναλίσκω',
    ),
    'μαδιανιτιδοσ': (
      [
        ['midianita'],
      ],
      'Μαδιανῖτις',
    ),
    'μαδιανιτιδι': (
      [
        ['midianita'],
      ],
      'Μαδιανῖτις',
    ),
    'ομμωθ': (
      [
        ['Omot'],
      ],
      'Ὀμμώθ',
    ),
    'μαδιηναιοισ': (
      [
        ['midianita'],
      ],
      'Μαδιαναῖος',
    ),
    'φαλλουι': (
      [
        ['paluíta'],
      ],
      'Φαλλουί',
    ),
    'επισυσταντεσ': (
      [
        ['rebelar-se'],
      ],
      'ἐπισυνίστημι',
    ),
    'ιαμουνι': (
      [
        ['jamunita'],
      ],
      'Ἰαμουνί',
    ),
    'θωλαι': (
      [
        ['tolaíta'],
      ],
      'Θωλαΐ',
    ),
    'φουαι': (
      [
        ['puíta'],
      ],
      'Φουαΐ',
    ),
    'ιασουβι': (
      [
        ['jasubita'],
      ],
      'Ἰασουβί',
    ),
    'σαμαραν': (
      [
        ['Simrão'],
      ],
      'Σαμαράν',
    ),
    'σαμαρανι': (
      [
        ['simronita'],
      ],
      'Σαμαρανί',
    ),
    'σαρεδι': (
      [
        ['sardita'],
      ],
      'Σαρεδί',
    ),
    'αλλωνι': (
      [
        ['elonita'],
      ],
      'Ἀλλωνί',
    ),
    'σαφωνι': (
      [
        ['zafonita'],
      ],
      'Σαφωνί',
    ),
    'ιεσου': (
      [
        ['Jessuá'],
      ],
      'Ἰεσού',
    ),
    'ιεσουι': (
      [
        ['jesuíta'],
      ],
      'Ἰεσουί',
    ),
    'χοβερ': (
      [
        ['Heber'],
      ],
      'Χοβέρ',
    ),
    'χοβερι': (
      [
        ['heberita'],
      ],
      'Χοβερί',
    ),
    'χελεγ': (
      [
        ['Heleque'],
      ],
      'Χελέγ',
    ),
    'χελεγι': (
      [
        ['helequita'],
      ],
      'Χελεγί',
    ),
    'συμαερ': (
      [
        ['Semer'],
      ],
      'Συμαέρ',
    ),
    'συμαερι': (
      [
        ['semerita'],
      ],
      'Συμαερί',
    ),
    'οφερι': (
      [
        ['oferita'],
      ],
      'Ὀφερί',
    ),
    'σουταλαι': (
      [
        ['sutelaita'],
      ],
      'Σουταλαΐ',
    ),
    'εδεν': (
      [
        ['Éden'],
      ],
      'Ἐδέν',
    ),
    'εδενι': (
      [
        ['edenita'],
      ],
      'Ἐδενί',
    ),
    'βαλει': (
      [
        ['balaita'],
      ],
      'Βαλεϊ',
    ),
    'ασυβηρ': (
      [
        ['Asbir'],
      ],
      'Ἀσυβήρ',
    ),
    'ασυβηρι': (
      [
        ['asbirita'],
      ],
      'Ἀσυβηρί',
    ),
    'ιαχιραν': (
      [
        ['Iaquirã'],
      ],
      'Ἰαχιράν',
    ),
    'ιαχιρανι': (
      [
        ['iaquiranita'],
      ],
      'Ἰαχιρανί',
    ),
    'σωφαν': (
      [
        ['Sofã'],
      ],
      'Σωφάν',
    ),
    'σωφανι': (
      [
        ['sofanita'],
      ],
      'Σωφανί',
    ),
    'αδαρι': (
      [
        ['adarita'],
      ],
      'Ἀδαρί',
    ),
    'ιεσερ': (
      [
        ['Jézer'],
      ],
      'Ἰεσέρ',
    ),
    'ιεσερι': (
      [
        ['jeserita'],
      ],
      'Ἰεσερί',
    ),
    'επισυστασησ': (
      [
        ['reunido'],
      ],
      'ἐπισυνίστημι',
    ),
    'εκβεβλημενησ': (
      [
        ['divorciado'],
      ],
      'ἐκβάλλω',
    ),
    'μαδιανιτων': (
      [
        ['midianita'],
      ],
      'Μαδιανίτης',
    ),
    'ευιν': (
      [
        ['Evi'],
      ],
      'Εὐίν',
    ),
    'ροβοκ': (
      [
        ['Requém'],
      ],
      'Ῥοβόκ',
    ),
    'τετρωμενου': (
      [
        ['ferido'],
      ],
      'τρώγω',
    ),
    'αφαγνιειτε': (
      [
        ['purificar'],
      ],
      'ἀφαγνίζω',
    ),
    'κασσιτερου': (
      [
        ['estanho'],
      ],
      'κασσίτερος',
    ),
    'διαπεφωνηκεν': (
      [
        ['matar'],
      ],
      'διαφονεύω',
    ),
    'περιδεξιον': (
      [
        ['bracelete'],
      ],
      'περιδέξιον',
    ),
    'ναμβρα': (
      [
        ['Nambrá'],
      ],
      'Ναμβρά',
    ),
    'διαβιβασησ': (
      [
        ['passar'],
      ],
      'διαβιβάζω',
    ),
    'συνεπηκολουθησαν': (
      [
        ['seguir'],
      ],
      'συνεπακολουθέω',
    ),
    'διακεχωρισμενοσ': (
      [
        ['separado'],
      ],
      'διαχωρίζω',
    ),
    'συνεπηκολουθησεν': (
      [
        ['seguir'],
      ],
      'συνεπακολουθέω',
    ),
    'κατερρομβευσεν': (
      [
        ['vagar'],
      ],
      'καταρομβεύω',
    ),
    'εξανηλωθη': (
      [
        ['consumir'],
      ],
      'ἐξαναλίσκω',
    ),
    'καταμερισθωσιν': (
      [
        ['dividir'],
      ],
      'καταμερίζω',
    ),
    'εξοπλισησθε': (
      [
        ['armar-se'],
      ],
      'ἐξοπλίζω',
    ),
    'εκτεταγμενοι': (
      [
        ['ordenado'],
      ],
      'ἐκτάσσω',
    ),
    'ενωπλισμενοσ': (
      [
        ['armado'],
      ],
      'ἐνοπλίζω',
    ),
    'συγκατακληρονομηθησονται': (
      [
        ['herdar juntamente'],
      ],
      'συγκατακληρονομέω',
    ),
    'ναμβραν': (
      [
        ['Nambrã'],
      ],
      'Ναμβράν',
    ),
    'βαιθαραν': (
      [
        ['Bete-Arã'],
      ],
      'Βαιθαράν',
    ),
    'βεελμεων': (
      [
        ['Baal-Meom'],
      ],
      'Βεελμεών',
    ),
    'περικεκυκλωμενασ': (
      [
        ['cercado'],
      ],
      'περικυκλόω',
    ),
    'κανααθ': (
      [
        ['Kenate'],
      ],
      'Καναάθ',
    ),
    'ναβωθ': (
      [
        ['Nobo'],
      ],
      'Ναβώθ',
    ),
    'απαρσεισ': (
      [
        ['partida'],
      ],
      'ἄπαρσις',
    ),
    'αισιμωθ': (
      [
        ['Esimote'],
      ],
      'Αἰσιμώθ',
    ),
    'βελσαττιμ': (
      [
        ['Abel-Sitim'],
      ],
      'Βελσαττίμ',
    ),
    'εχθρευσουσιν': (
      [
        ['ser inimigo'],
      ],
      'ἐχθρεύω',
    ),
    'κυκλωσει': (
      [
        ['cercar'],
      ],
      'κυκλόω',
    ),
    'σαραδα': (
      [
        ['Zerada'],
      ],
      'Σαραδά',
    ),
    'δεφρωνα': (
      [
        ['Defrona'],
      ],
      'Δεφρωνά',
    ),
    'σεπφαμα': (
      [
        ['Sefama'],
      ],
      'Σεπφαμά',
    ),
    'σεπφαμ': (
      [
        ['Sefam'],
      ],
      'Σεπφάμ',
    ),
    'βηλα': (
      [
        ['Bela'],
      ],
      'Βηλά',
    ),
    'χεναρα': (
      [
        ['Quinerete'],
      ],
      'Χεναρά',
    ),
    // Lote LXX sem significado (80)
    'βακχιρ': (
      [
        ['Baquir'],
      ],
      'Βακχιρ',
    ),
    'εγλι': (
      [
        ['Egli'],
      ],
      'Ἐγλί',
    ),
    'ουφι': (
      [
        ['Ufi'],
      ],
      'Οὐφί',
    ),
    'φαρναχ': (
      [
        ['Parnaque'],
      ],
      'Φαρνάχ',
    ),
    'σελεμι': (
      [
        ['Selemi'],
      ],
      'Σελεμί',
    ),
    'φαδαηλ': (
      [
        ['Pedael'],
      ],
      'Φαδαήλ',
    ),
    'βεναμιουδ': (
      [
        ['Ben-Amihud'],
      ],
      'Βεναμιούδ',
    ),
    'φυγαδιον': (
      [
        ['refúgio'],
      ],
      'φυγάδιον',
    ),
    'αποκαταστησουσιν': (
      [
        ['restituir'],
      ],
      'ἀποκαθίστημι',
    ),
    'κατοικειτω': (
      [
        ['habitar'],
      ],
      'κατοικέω',
    ),
    'επαναστραφησεται': (
      [
        ['voltar'],
      ],
      'ἐπαναστρέφω',
    ),
    'φονοκτονησητε': (
      [
        ['contaminar'],
      ],
      'φονοκτονέω',
    ),
    'φονοκτονει': (
      [
        ['contaminar'],
      ],
      'φονοκτονέω',
    ),
    'εκχυθεντοσ': (
      [
        ['derramado'],
      ],
      'ἐκχέω',
    ),
    'αγχιστευουσα': (
      [
        ['herdeira'],
      ],
      'ἀγχιστεύω',
    ),
    'τοφολ': (
      [
        ['Tofol'],
      ],
      'Τοφόλ',
    ),
    'καταχρυσεα': (
      [
        ['Dizahab'],
      ],
      'καταχρύσεα',
    ),
    'χιλιοπλασιωσ': (
      [
        ['mil vezes'],
      ],
      'χιλιοπλασίως',
    ),
    'εφοδευσατωσαν': (
      [
        ['explorar'],
      ],
      'ἐφοδεύω',
    ),
    'πτηξητε': (
      [
        ['temer'],
      ],
      'πτήσσω',
    ),
    'ετροφοφορησεν': (
      [
        ['carregar'],
      ],
      'τροφοφορέω',
    ),
    'τροφοφορησει': (
      [
        ['carregar'],
      ],
      'τροφοφορέω',
    ),
    'επεδεηθησ': (
      [
        ['necessitar'],
      ],
      'ἐπιδέω',
    ),
    'ζομζομμιν': (
      [
        ['zamzumita'],
      ],
      'Ζομζομμίν',
    ),
    'καππαδοκεσ': (
      [
        ['capadócio'],
      ],
      'Καππάδοκες',
    ),
    'συναπτε': (
      [
        ['travar'],
      ],
      'συνάπτω',
    ),
    'κεδαμωθ': (
      [
        ['Quedemote'],
      ],
      'Κεδαμώθ',
    ),
    'σανιωρ': (
      [
        ['Senir'],
      ],
      'Σανιώρ',
    ),
    'γαργασι': (
      [
        ['Gesur'],
      ],
      'Γαργασί',
    ),
    'ομαχαθι': (
      [
        ['Maacá'],
      ],
      'Ὀμαχαθί',
    ),
    'αυωθ': (
      [
        ['Avot-Jair'],
      ],
      'Αὐώθ',
    ),
    'μαχαναρεθ': (
      [
        ['Macanarete'],
      ],
      'Μαχαναρέθ',
    ),
    'επαναστραφησεσθε': (
      [
        ['voltar'],
      ],
      'ἐπαναστρέφω',
    ),
    'ναπη': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'προσκειμενοι': (
      [
        ['apegar-se'],
      ],
      'προσκείμαι',
    ),
    'πολυχρονιειτε': (
      [
        ['viver muito tempo'],
      ],
      'πολυχρόνιός',
    ),
    'οσφρανθωσιν': (
      [
        ['cheirar'],
      ],
      'ὀσφραίνομαι',
    ),
    'μακροημεροι': (
      [
        ['longevo'],
      ],
      'μακροήμερος',
    ),
    'προσθωμεθα': (
      [
        ['acrescentar'],
      ],
      'προσττίθεμαι',
    ),
    'κοιταζομενοσ': (
      [
        ['deitar'],
      ],
      'κοιτάζω',
    ),
    'διανισταμενοσ': (
      [
        ['levantar-se'],
      ],
      'διανίστημι',
    ),
    'αφαψεισ': (
      [
        ['atar'],
      ],
      'ἀφάπτω',
    ),
    'εξελατομησασ': (
      [
        ['cavar'],
      ],
      'ἐκλατομέω',
    ),
    'γαμβρευσητε': (
      [
        ['aparentar-se'],
      ],
      'γαμβρεύω',
    ),
    'πολυπληθειτε': (
      [
        ['mais numerosos'],
      ],
      'πολυπληθέω',
    ),
    'εκτριβωσιν': (
      [
        ['destruir'],
      ],
      'ἐκτρίβω',
    ),
    'τρωθηση': (
      [
        ['ferir'],
      ],
      'τρωθῆναι',
    ),
    'προσοχθιεισ': (
      [
        ['abominar'],
      ],
      'προσοχθίζω',
    ),
    'ελιμαγχονησεν': (
      [
        ['faminto'],
      ],
      'λιμαγχονέω',
    ),
    'ετυλωθησαν': (
      [
        ['endurecer'],
      ],
      'τυλόω',
    ),
    'ενδεηθηση': (
      [
        ['necessitar'],
      ],
      'ἐνδεέω',
    ),
    'μεταλλευσεισ': (
      [
        ['minerar'],
      ],
      'μεταλλεύω',
    ),
    'ευμηκη': (
      [
        ['alto'],
      ],
      'εὐμήκης',
    ),
    'κατεγινομην': (
      [
        ['ficar'],
      ],
      'καταγίνομαι',
    ),
    'ελαξευσα': (
      [
        ['lavrar'],
      ],
      'λαξεύω',
    ),
    'απαρον': (
      [
        ['partir'],
      ],
      'ἀπαίρω',
    ),
    'λαχανειασ': (
      [
        ['horta'],
      ],
      'λαχανεία',
    ),
    'αφαψετε': (
      [
        ['atar'],
      ],
      'ἀφάπτω',
    ),
    'κοιταζομενουσ': (
      [
        ['deitar'],
      ],
      'κοιτάζω',
    ),
    'διανισταμενουσ': (
      [
        ['levantar-se'],
      ],
      'διανίστημι',
    ),
    'πολυημερευσητε': (
      [
        ['viver muitos dias'],
      ],
      'πολυημερεύω',
    ),
    'αντιλιβανου': (
      [
        ['Antilíbano'],
      ],
      'Ἀντιλίβανος',
    ),
    'λευιτην': (
      [
        ['levita'],
      ],
      'Λευίτης',
    ),
    'μακροτερον': (
      [
        ['mais longe'],
      ],
      'μακρός',
    ),
    'συνθελησεισ': (
      [
        ['concordar'],
      ],
      'συνθελέω',
    ),
    'επιποθησεισ': (
      [
        ['cobiçar'],
      ],
      'ἐπιποθέω',
    ),
    'σκεπασησ': (
      [
        ['esconder'],
      ],
      'σκεπάζω',
    ),
    'εμπρησεισ': (
      [
        ['queimar'],
      ],
      'ἐμπρήθω',
    ),
    'πανδημει': (
      [
        ['completamente'],
      ],
      'πανδημεί',
    ),
    'φοιβησετε': (
      [
        ['rapar'],
      ],
      'φοιβίζω',
    ),
    'βουβαλον': (
      [
        ['búfalo'],
      ],
      'βούβαλος',
    ),
    'πυγαργον': (
      [
        ['pigargo'],
      ],
      'πύγαργος',
    ),
    'ορυγα': (
      [
        ['órix'],
      ],
      'ὄρυξ',
    ),
    'καμηλοπαρδαλιν': (
      [
        ['girafa'],
      ],
      'καμηλοπάρδαλις',
    ),
    'διχηλουσιν': (
      [
        ['fender'],
      ],
      'διχηλόω',
    ),
    'καταρακτην': (
      [
        ['mergulhão'],
      ],
      'καταράκτης',
    ),
    'αποστερξεισ': (
      [
        ['endurecer'],
      ],
      'ἀποστερέω',
    ),
    'συσφιγξησ': (
      [
        ['cerrar'],
      ],
      'συσφίγγω',
    ),
    'επιδεομενου': (
      [
        ['necessitado'],
      ],
      'ἐπιδέω',
    ),
    'ενδεειται': (
      [
        ['necessitar'],
      ],
      'ἐνδέω',
    ),
    'πονηρευσηται': (
      [
        ['olhar com avareza'],
      ],
      'πονευρεύω',
    ),
    'εφοδιον': (
      [
        ['provisão'],
      ],
      'ἐφόδιον',
    ),
    'εφοδιασεισ': (
      [
        ['prover'],
      ],
      'ἐφοδιάζω',
    ),
    'οπητιον': (
      [
        ['sovela'],
      ],
      'ὀπήτιον',
    ),
    'εφετιον': (
      [
        ['salário'],
      ],
      'ἐφέτιος',
    ),
    'οπτησεισ': (
      [
        ['assar'],
      ],
      'ὀπτάω',
    ),
    'μακροχρονιση': (
      [
        ['prolongar'],
      ],
      'μακροχρονίζω',
    ),
    'σιαγονια': (
      [
        ['queixada'],
      ],
      'σιαγόνιον',
    ),
    'ενυστρον': (
      [
        ['bucho'],
      ],
      'ἔνυστρον',
    ),
    // Lote LXX sem significado (81)
    'κληδονιζομενοσ': (
      [
        ['adivinhar por presságio'],
      ],
      'κληδονίζομαι',
    ),
    'επαειδων': (
      [
        ['encantar'],
      ],
      'ἐπαείδω',
    ),
    'επαοιδην': (
      [
        ['encantamento'],
      ],
      'ἐπαοιδή',
    ),
    'τερατοσκοποσ': (
      [
        ['intérprete de presságios'],
      ],
      'τερατοσκόπος',
    ),
    'κληδονων': (
      [
        ['presságio'],
      ],
      'κληδών',
    ),
    'μαντειων': (
      [
        ['adivinhação'],
      ],
      'μαντεῖα',
    ),
    'στοχασαι': (
      [
        ['preparar'],
      ],
      'στοχάζω',
    ),
    'τριμεριεισ': (
      [
        ['dividir em três'],
      ],
      'τριμερίζω',
    ),
    'παρατεθερμανται': (
      [
        ['ferver'],
      ],
      'παραθερμαίνω',
    ),
    'συνεκπολεμησαι': (
      [
        ['lutar juntamente'],
      ],
      'συνεκπολεμέω',
    ),
    'φορολογητοι': (
      [
        ['tributário'],
      ],
      'φορολόγητος',
    ),
    'περικαθιεισ': (
      [
        ['sitiar'],
      ],
      'περικαθίζω',
    ),
    'περικαθισησ': (
      [
        ['sitiar'],
      ],
      'περικαθίζω',
    ),
    'καταλημψιν': (
      [
        ['conquista'],
      ],
      'κατάληψις',
    ),
    'καρποβρωτον': (
      [
        ['comestível'],
      ],
      'καρπόβρωτος',
    ),
    'χαρακωσιν': (
      [
        ['cerco'],
      ],
      'χάραξ',
    ),
    'εκμετρησουσιν': (
      [
        ['medir'],
      ],
      'ἐκμετρέω',
    ),
    'νευροκοπησουσιν': (
      [
        ['cortar os tendões'],
      ],
      'νευροκοπέω',
    ),
    'νενευροκοπημενησ': (
      [
        ['com tendões cortados'],
      ],
      'νευροκοπέω',
    ),
    'καθιεται': (
      [
        ['sentar-se'],
      ],
      'καθίζω',
    ),
    'συνοικισθηση': (
      [
        ['habitar com ela'],
      ],
      'συνοικίζω',
    ),
    'πρωτοτοκευσαι': (
      [
        ['primogenitura'],
      ],
      'πρωτοτοκεύω',
    ),
    'υπεριδων': (
      [
        ['desprezar'],
      ],
      'ὑπερεῖδον',
    ),
    'ερεθιστησ': (
      [
        ['rebelde'],
      ],
      'ἐρεθιστής',
    ),
    'οινοφλυγει': (
      [
        ['embriagar-se'],
      ],
      'οἰνοφλυγέω',
    ),
    'ωοισ': (
      [
        ['ovo'],
      ],
      'ᾠόν',
    ),
    'συνωκισμενησ': (
      [
        ['casado'],
      ],
      'συνοικίζω',
    ),
    'θλαδιασ': (
      [
        ['eunuco'],
      ],
      'θλαδίας',
    ),
    'αποκεκομμενοσ': (
      [
        ['mutilado'],
      ],
      'ἀποκόπτω',
    ),
    'προσαγορευσεισ': (
      [
        ['saudar'],
      ],
      'προσαγορεύω',
    ),
    'διακαθιζανησ': (
      [
        ['sentar'],
      ],
      'διακαθίζω',
    ),
    'προστεθειται': (
      [
        ['fugir'],
      ],
      'προστίθημι',
    ),
    'τελεσφοροσ': (
      [
        ['hieródulo'],
      ],
      'τελεσφόρος',
    ),
    'τελισκομενοσ': (
      [
        ['prostituído'],
      ],
      'τελίσκομαι',
    ),
    'επιμυλιον': (
      [
        ['pedra de moer'],
      ],
      'ἐπιμύλιον',
    ),
    'ενεχυραζει': (
      [
        ['penhorar'],
      ],
      'ἐνεχυράζω',
    ),
    'οτιουν': (
      [
        ['qualquer'],
      ],
      'οτιοῦν',
    ),
    'αποδοσει': (
      [
        ['restituir'],
      ],
      'ἀποδίδωμι',
    ),
    'απαδικησεισ': (
      [
        ['lesar'],
      ],
      'ἀπαδικέω',
    ),
    'επαναστραφηση': (
      [
        ['voltar'],
      ],
      'ἐπαναστρέφω',
    ),
    'ελαιαλογησησ': (
      [
        ['colher'],
      ],
      'ἐλαιαλογέω',
    ),
    'επαναστρεψεισ': (
      [
        ['voltar'],
      ],
      'ἐπαναστρέφω',
    ),
    'καλαμησασθαι': (
      [
        ['respigar'],
      ],
      'καλαμάομαι',
    ),
    'εξαλειψεισ': (
      [
        ['apagar'],
      ],
      'ἐξαλείφω',
    ),
    'εκαρπωσα': (
      [
        ['usar'],
      ],
      'ἐκκαρπόω',
    ),
    'δοξαστον': (
      [
        ['glorificado'],
      ],
      'δόξαστος',
    ),
    'εκλιμιαν': (
      [
        ['escassez'],
      ],
      'ἐκλιμία',
    ),
    'εξαναλωση': (
      [
        ['consumir'],
      ],
      'ἐξαναλίσκω',
    ),
    'ριγει': (
      [
        ['calafrio'],
      ],
      'ῥῖγος',
    ),
    'ωχρα': (
      [
        ['icterícia'],
      ],
      'ὤχρα',
    ),
    'απολεσωσιν': (
      [
        ['destruir'],
      ],
      'ἀπόλλυμι',
    ),
    'επικοπην': (
      [
        ['derrota'],
      ],
      'ἐπικοπή',
    ),
    'κνηφη': (
      [
        ['coceira'],
      ],
      'κνήφη',
    ),
    'παραπληξια': (
      [
        ['loucura'],
      ],
      'παραπληξία',
    ),
    'σφακελιζοντεσ': (
      [
        ['enfraquecer'],
      ],
      'σφακελίζω',
    ),
    'παραπληκτοσ': (
      [
        ['louco'],
      ],
      'παραπληκτός',
    ),
    'εκρυησεται': (
      [
        ['derramar'],
      ],
      'ἐκρύννυμι',
    ),
    'καθαιρεθωσιν': (
      [
        ['demolir'],
      ],
      'καθαιρέω',
    ),
    'καταλελειμμενα': (
      [
        ['restante'],
      ],
      'καταλείπω',
    ),
    'βαινειν': (
      [
        ['pisar'],
      ],
      'βαίνω',
    ),
    'τρυφεροτητα': (
      [
        ['delicadeza'],
      ],
      'τρυφερότης',
    ),
    'απαλοτητα': (
      [
        ['maciez'],
      ],
      'ἁπαλότης',
    ),
    'εξαρθησεσθε': (
      [
        ['arrancar'],
      ],
      'ἐξαίρω',
    ),
    'κρεμαμενη': (
      [
        ['suspenso'],
      ],
      'κρεμάννυμι',
    ),
    'ξυλοκοπου': (
      [
        ['lenhador'],
      ],
      'ξυλοκόπος',
    ),
    'κατωκησαμεν': (
      [
        ['habitar'],
      ],
      'κατοικέω',
    ),
    'συναπολεση': (
      [
        ['perecer'],
      ],
      'συναπόλλυμι',
    ),
    'κατακεκαυμενον': (
      [
        ['queimado'],
      ],
      'κατακαίω',
    ),
    'πολυωρησει': (
      [
        ['multiplicar'],
      ],
      'πολυωρέω',
    ),
    'πολυημεροι': (
      [
        ['longevo'],
      ],
      'πολυήμερος',
    ),
    'αναγνωσεσθε': (
      [
        ['ler'],
      ],
      'ἀναγιγνώσκω',
    ),
    'εκκλησιασασ': (
      [
        ['convocar'],
      ],
      'ἐκκλησιάζω',
    ),
    'κορησουσιν': (
      [
        ['fartar-se'],
      ],
      'κορέννυμι',
    ),
    'ερεθισμον': (
      [
        ['rebeldia'],
      ],
      'ἐρεθισμός',
    ),
    'εκκλησιασατε': (
      [
        ['convocar'],
      ],
      'ἐκκλησιάζω',
    ),
    'επεποθησεν': (
      [
        ['desejar'],
      ],
      'ἐπιποθέω',
    ),
    'μακροημερευσετε': (
      [
        ['viver muitos dias'],
      ],
      'μακροημερεύω',
    ),
    'αβαριν': (
      [
        ['Abarim'],
      ],
      'Ἀβαρίμ',
    ),
    'κερατιει': (
      [
        ['chifrar'],
      ],
      'κερατίζω',
    ),
    'εξοδια': (
      [
        ['saída'],
      ],
      'ἐξοδία',
    ),
    'εμπλατυνων': (
      [
        ['alargar'],
      ],
      'ἐμπλατύνω',
    ),
    'εκπηδησεται': (
      [
        ['saltar'],
      ],
      'ἐκπηδάω',
    ),
    'συννεφησ': (
      [
        ['nublado'],
      ],
      'συννεφής',
    ),
    'ημαυρωθησαν': (
      [
        ['escurecer'],
      ],
      'ἀμαυρόω',
    ),
    'χελυνια': (
      [
        ['sola'],
      ],
      'χελώνιον',
    ),
    'υπουργω': (
      [
        ['auxiliar'],
      ],
      'ὑπουργός',
    ),
    'υπεροψομαι': (
      [
        ['desamparar'],
      ],
      'ὑπεροράω',
    ),
    'αποδιαστελεισ': (
      [
        ['repartir'],
      ],
      'ἀποδιαστέλλω',
    ),
    'εισπεπορευνται': (
      [
        ['entrar'],
      ],
      'εἰσπορεύομαι',
    ),
    'λινοκαλαμη': (
      [
        ['palha de linho'],
      ],
      'λινοκαλάμη',
    ),
    // Lote LXX sem significado (82)
    'εστοιβασμενη': (
      [
        ['empilhado'],
      ],
      'ἐστοιβασμένη',
    ),
    'εκδησεισ': (
      [
        ['atar'],
      ],
      'ἐκδέω',
    ),
    'κατεβιβασασ': (
      [
        ['descer'],
      ],
      'καταβιβάζω',
    ),
    'κατεπτηκεν': (
      [
        ['derreter'],
      ],
      'καταπτήσσω',
    ),
    'απαρειτε': (
      [
        ['partir'],
      ],
      'ἀπαίρω',
    ),
    'ολεθρευσει': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'προχειρισασθε': (
      [
        ['escolher'],
      ],
      'προχειρίζω',
    ),
    'στρατοπεδεια': (
      [
        ['arraial'],
      ],
      'στρατοπεδεία',
    ),
    'ανακαλεσαμενοσ': (
      [
        ['chamar'],
      ],
      'ἀνακαλέω',
    ),
    'διεσκευασμενοι': (
      [
        ['preparado'],
      ],
      'διασκευάζω',
    ),
    'τετρακισμυριοι': (
      [
        ['quarenta mil'],
      ],
      'τετρακισμύριοι',
    ),
    'εκβητε': (
      [
        ['sair'],
      ],
      'ἐκβαίνω',
    ),
    'αποξηραναντοσ': (
      [
        ['secar'],
      ],
      'ἀποξηραίνω',
    ),
    'μαδβαριτιδι': (
      [
        ['deserto'],
      ],
      'Μαδβαρῖτις',
    ),
    'υγιασθησαν': (
      [
        ['sarar'],
      ],
      'ὑγιάζω',
    ),
    'εκαρπισαντο': (
      [
        ['comer'],
      ],
      'καρπίζω',
    ),
    'προστασσεισ': (
      [
        ['ordenar'],
      ],
      'προστάσσω',
    ),
    'συγκεκλεισμενη': (
      [
        ['cercado'],
      ],
      'συγκλείω',
    ),
    'ωχυρωμενη': (
      [
        ['fortificado'],
      ],
      'ὀχυρόω',
    ),
    'ουραγουντεσ': (
      [
        ['na retaguarda'],
      ],
      'οὐραγέω',
    ),
    'οπισθε': (
      [
        ['atrás'],
      ],
      'ὄπισθε',
    ),
    'περιποιησασθε': (
      [
        ['preservar'],
      ],
      'περιποιέω',
    ),
    'κατασκοπευσασιν': (
      [
        ['espiar'],
      ],
      'κατασκοπεύω',
    ),
    'κατασκοπευσαντασ': (
      [
        ['espiar'],
      ],
      'κατασκοπεύω',
    ),
    'διασωθεντι': (
      [
        ['salvo'],
      ],
      'διασῴζω',
    ),
    'εκπολιορκησατωσαν': (
      [
        ['atacar'],
      ],
      'ἐκπολιορκέω',
    ),
    'καταφερουσ': (
      [
        ['descida'],
      ],
      'καταφερέω',
    ),
    'κατωκισθημεν': (
      [
        ['habitar'],
      ],
      'κατοικίζω',
    ),
    'ψιλην': (
      [
        ['formosa'],
      ],
      'ψιλός',
    ),
    'εγκεκρυπται': (
      [
        ['esconder'],
      ],
      'ἐγκρύπτω',
    ),
    'εγκεκρυμμενα': (
      [
        ['escondido'],
      ],
      'ἐγκρύπτω',
    ),
    'ωλεθρευσασ': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'πρωην': (
      [
        ['antes'],
      ],
      'πρῴην',
    ),
    'εξαναστησεσθε': (
      [
        ['levantar-se'],
      ],
      'ἐξανίστημι',
    ),
    'εξαναστησονται': (
      [
        ['levantar-se'],
      ],
      'ἐξανίστημι',
    ),
    'διδυμου': (
      [
        ['duplo'],
      ],
      'δίδυμος',
    ),
    'αντιλιβανω': (
      [
        ['Antilíbano'],
      ],
      'Ἀντιλίβανος',
    ),
    'χετταιοι': (
      [
        ['heteu'],
      ],
      'Χετταῖοι',
    ),
    'γεργεσαιοι': (
      [
        ['girgaseu'],
      ],
      'Γεργεσαῖοι',
    ),
    'προσπορευομενοισ': (
      [
        ['juntar-se'],
      ],
      'προσπορεύομαι',
    ),
    'επεσιτισαντο': (
      [
        ['prover-se'],
      ],
      'ἐπισιτίζω',
    ),
    'κατερρωγοτασ': (
      [
        ['roto'],
      ],
      'καταρρήγνυμι',
    ),
    'αποδεδεμενουσ': (
      [
        ['amarrado'],
      ],
      'ἀποδέω',
    ),
    'καταπεπελματωμενα': (
      [
        ['remendado'],
      ],
      'καταπελματόω',
    ),
    'ευρωτιων': (
      [
        ['bolorento'],
      ],
      'εὐρωτιῶν',
    ),
    'διαθωμαι': (
      [
        ['pactuar'],
      ],
      'διατίθημι',
    ),
    'εφωδιασθημεν': (
      [
        ['prover'],
      ],
      'ἐφοδιάζω',
    ),
    'ξυλοκοποσ': (
      [
        ['lenhador'],
      ],
      'ξυλοκόπος',
    ),
    'ξυλοκοπουσ': (
      [
        ['lenhador'],
      ],
      'ξυλοκόπος',
    ),
    'ιερουσαλημ': (
      [
        ['Jerusalém'],
      ],
      'Ἰερουσαλήμ',
    ),
    'φιδων': (
      [
        ['Pirão'],
      ],
      'Φιδών',
    ),
    'εκπολεμησωμεν': (
      [
        ['lutar'],
      ],
      'ἐκπολεμέω',
    ),
    'εξεπολιορκουν': (
      [
        ['sitiar'],
      ],
      'ἐκπολιορκέω',
    ),
    'εκλυσησ': (
      [
        ['afrouxar'],
      ],
      'ἐκλύω',
    ),
    'επιπαρεγενετο': (
      [
        ['sobrevir'],
      ],
      'ἐπιπαραγίνομαι',
    ),
    'εισεπορευθη': (
      [
        ['marchar'],
      ],
      'εἰσπορεύομαι',
    ),
    'συντριψιν': (
      [
        ['derrota'],
      ],
      'σύντριψις',
    ),
    'συνεπολεμησεν': (
      [
        ['lutar juntamente'],
      ],
      'συνεπολεμέω',
    ),
    'εναρχομενουσ': (
      [
        ['chefe'],
      ],
      'ἐνάρχομαι',
    ),
    'συμπορευομενουσ': (
      [
        ['acompanhar'],
      ],
      'συμπορεύομαι',
    ),
    'κρεμαμενοι': (
      [
        ['pendurado'],
      ],
      'κρεμάννυμι',
    ),
    'ραβα': (
      [
        ['Rabá'],
      ],
      'Ῥαβά',
    ),
    'κενερωθ': (
      [
        ['Quinerete'],
      ],
      'Κενερώθ',
    ),
    'τετροπωμενουσ': (
      [
        ['derrotado'],
      ],
      'τρέπω',
    ),
    'νευροκοπησεισ': (
      [
        ['cortar tendões'],
      ],
      'νευροκοπέω',
    ),
    'μασερων': (
      [
        ['Meserefote'],
      ],
      'Μασερών',
    ),
    'μασσωχ': (
      [
        ['Misrefote'],
      ],
      'Μασσώχ',
    ),
    'ενευροκοπησεν': (
      [
        ['cortar tendões'],
      ],
      'νευροκοπέω',
    ),
    'ξιφει': (
      [
        ['espada'],
      ],
      'ξῖφος',
    ),
    'κεχωματισμενασ': (
      [
        ['fortificado'],
      ],
      'χωμάτιος',
    ),
    'αναβωθ': (
      [
        ['Anabe'],
      ],
      'Ἀναβώθ',
    ),
    'ασεδωθ': (
      [
        ['Asdode'],
      ],
      'Ἀσεδώθ',
    ),
    'ασιμωθ': (
      [
        ['Asimote'],
      ],
      'Ἀσιμώθ',
    ),
    'γεσουρι': (
      [
        ['Gesur'],
      ],
      'Γεσουρί',
    ),
    'χελχα': (
      [
        ['Heleque'],
      ],
      'Χελχά',
    ),
    'ερμαθ': (
      [
        ['Horma'],
      ],
      'Ἑρμάθ',
    ),
    'αραθ': (
      [
        ['Arade'],
      ],
      'Ἀραθ',
    ),
    'ταφουγ': (
      [
        ['Tafuá'],
      ],
      'Ταφούγ',
    ),
    'ιεκοναμ': (
      [
        ['Joconão'],
      ],
      'Ἰεκοναμ',
    ),
    'γωιμ': (
      [
        ['Goim'],
      ],
      'Γωίμ',
    ),
    'θαρσα': (
      [
        ['Tirsa'],
      ],
      'Θαρσά',
    ),
    'γαζαιω': (
      [
        ['gazita'],
      ],
      'Γαζαῖος',
    ),
    'αζωτιω': (
      [
        ['azotita'],
      ],
      'Ἀζώτιος',
    ),
    'γεθθαιω': (
      [
        ['getita'],
      ],
      'Γεθθαῖος',
    ),
    'γαβλι': (
      [
        ['Gebal'],
      ],
      'Γαβλί',
    ),
    'μασερεφωθμαιμ': (
      [
        ['Misrefote-Maim'],
      ],
      'Μασερεφωθμαιμ',
    ),
    'δαιβαν': (
      [
        ['Dibão'],
      ],
      'Δαιβάν',
    ),
    'καταμερισμοσ': (
      [
        ['divisão'],
      ],
      'καταμερισμός',
    ),
    'κατεμερισεν': (
      [
        ['repartir'],
      ],
      'καταμερίζω',
    ),
    'βαμωθβααλ': (
      [
        ['Bamote-Baal'],
      ],
      'Βαμωθβαάλ',
    ),
    // Lote LXX sem significado (83)
    'βεελμων': (
      [
        ['Belmão'],
      ],
      'Βεελμών',
    ),
    'κεδημωθ': (
      [
        ['Quedemote'],
      ],
      'Κεδημώθ',
    ),
    'μεφααθ': (
      [
        ['Mefaate'],
      ],
      'Μεφαάθ',
    ),
    'σεραδα': (
      [
        ['Zereda'],
      ],
      'Σεραδά',
    ),
    'εμακ': (
      [
        ['vale'],
      ],
      'Ἐμακ',
    ),
    'βαιθφογωρ': (
      [
        ['Bete-Peor'],
      ],
      'Βαιθφογώρ',
    ),
    'βαιθασιμωθ': (
      [
        ['Bete-Jesimote'],
      ],
      'Βαιθασιμώθ',
    ),
    'ροβε': (
      [
        ['Reba'],
      ],
      'Ροβέ',
    ),
    'εμεκ': (
      [
        ['vale'],
      ],
      'Ἐμέκ',
    ),
    'βαιθαραμ': (
      [
        ['Bete-Arã'],
      ],
      'Βαιθαράμ',
    ),
    'βαιθαναβρα': (
      [
        ['Bete-Ninrã'],
      ],
      'Βαιθαναβρά',
    ),
    'βασανι': (
      [
        ['Basã'],
      ],
      'Βασανί',
    ),
    'ημισεσιν': (
      [
        ['metade'],
      ],
      'ἥμισυς',
    ),
    'προσετεθησ': (
      [
        ['acompanhar'],
      ],
      'προστίθημι',
    ),
    'τεσσαρακοστον': (
      [
        ['quadragésimo quinto'],
      ],
      'τεσσαρακοστός',
    ),
    'προσαναβασεωσ': (
      [
        ['subida'],
      ],
      'προσαnaβάσεως',
    ),
    'εκπεριπορευεται': (
      [
        ['rodear'],
      ],
      'ἐκπεριπορεύω',
    ),
    'ασωρων': (
      [
        ['Azar-Adar'],
      ],
      'Ἀσωρών',
    ),
    'αδδαρα': (
      [
        ['Adar'],
      ],
      'Ἀδδαρά',
    ),
    'αδδαμιν': (
      [
        ['Adamim'],
      ],
      'Ἀδδαμίν',
    ),
    'ασσαρεσ': (
      [
        ['Asar'],
      ],
      'Ἀσσαρές',
    ),
    'σακχαρωνα': (
      [
        ['Sacarona'],
      ],
      'Σακχαρωνά',
    ),
    'αχιμα': (
      [
        ['Aimã'],
      ],
      'Ἀχιμά',
    ),
    'καιβαισελεηλ': (
      [
        ['Cabseel'],
      ],
      'Καιβαισελεήλ',
    ),
    'καβσεηλ': (
      [
        ['Cabseel'],
      ],
      'Καβσεήλ',
    ),
    'ιαγουρ': (
      [
        ['Jagur'],
      ],
      'Ἰαγούρ',
    ),
    'ικαμ': (
      [
        ['Jecão'],
      ],
      'Ἰκάμ',
    ),
    'αρουηλ': (
      [
        ['Aroel'],
      ],
      'Ἀρουήλ',
    ),
    'κινα': (
      [
        ['Ciná'],
      ],
      'Κινά',
    ),
    'διμωνα': (
      [
        ['Dimona'],
      ],
      'Διμωνά',
    ),
    'αδαδα': (
      [
        ['Adada'],
      ],
      'Ἀδαδά',
    ),
    'ασοριωναιν': (
      [
        ['Hazor-Hadatta'],
      ],
      'Ἀσοριωναίν',
    ),
    'ιθναζιφ': (
      [
        ['Itnan'],
      ],
      'Ἰθναζίφ',
    ),
    'βαλμαιναν': (
      [
        ['Baalate'],
      ],
      'Βαλμαινάν',
    ),
    'τελεμ': (
      [
        ['Telem'],
      ],
      'Τελέμ',
    ),
    'βαλωθ': (
      [
        ['Bealote'],
      ],
      'Βαλωθ',
    ),
    'σαλμαα': (
      [
        ['Salmá'],
      ],
      'Σαλμαά',
    ),
    'αμαμ': (
      [
        ['Amã'],
      ],
      'Ἀμάμ',
    ),
    'σερι': (
      [
        ['Séri'],
      ],
      'Σερί',
    ),
    'βαιφαλαδ': (
      [
        ['Bete-Pelete'],
      ],
      'Βαιφαλάδ',
    ),
    'ασεργαδδα': (
      [
        ['Hazar-Sual'],
      ],
      'Ἀσεργαδδά',
    ),
    'βαιθφαλεθ': (
      [
        ['Bete-Pelete'],
      ],
      'Βαιθφαλέθ',
    ),
    'χολασεωλα': (
      [
        ['Hazar-Sual'],
      ],
      'Χολασεωλά',
    ),
    'ασαρσουλα': (
      [
        ['Hazar-Susim'],
      ],
      'Ἀσαρσουλᾶ',
    ),
    'βακωκ': (
      [
        ['Bocu'],
      ],
      'Βακώκ',
    ),
    'βααλα': (
      [
        ['Baalá'],
      ],
      'Βααλά',
    ),
    'ελβωυδαδ': (
      [
        ['Eltolade'],
      ],
      'Ἐλβωυδάδ',
    ),
    'ελθωδαδ': (
      [
        ['Eltolade'],
      ],
      'Ἐλθωδάδ',
    ),
    'χασιλ': (
      [
        ['Hazil'],
      ],
      'Χασίλ',
    ),
    'μαχαριμ': (
      [
        ['Macarim'],
      ],
      'Μαχαρίμ',
    ),
    'σεθεννακ': (
      [
        ['Zetenac'],
      ],
      'Σεθεννάκ',
    ),
    'σικελεγ': (
      [
        ['Ziclague'],
      ],
      'Σικελέγ',
    ),
    'μεδεβηνα': (
      [
        ['Madmana'],
      ],
      'Μεδεβηνά',
    ),
    'σανσαννα': (
      [
        ['Sansana'],
      ],
      'Σανσαννά',
    ),
    'λαβωσ': (
      [
        ['Lebaote'],
      ],
      'Λαβώς',
    ),
    'σαλη': (
      [
        ['Silim'],
      ],
      'Σαλή',
    ),
    'ερωμωθ': (
      [
        ['Ramote'],
      ],
      'Ἐρωμώθ',
    ),
    'λαβωθ': (
      [
        ['Lebaote'],
      ],
      'Λαβώθ',
    ),
    'σελειμ': (
      [
        ['Selim'],
      ],
      'Σελεϊμ',
    ),
    'ασταωλ': (
      [
        ['Estaol'],
      ],
      'Ἀσταώλ',
    ),
    'ραα': (
      [
        ['Raá'],
      ],
      'Ῥαά',
    ),
    'ασσα': (
      [
        ['Assá'],
      ],
      'Ἀσσά',
    ),
    'ασνα': (
      [
        ['Asná'],
      ],
      'Ἀσνά',
    ),
    'τανω': (
      [
        ['Tanó'],
      ],
      'Τανώ',
    ),
    'ιλουθωθ': (
      [
        ['Ilutó'],
      ],
      'Ἰλουθώθ',
    ),
    'μαιανι': (
      [
        ['Maani'],
      ],
      'Μαιανί',
    ),
    'αδιαθαιμ': (
      [
        ['Aditaim'],
      ],
      'Ἀδιαθαΐμ',
    ),
    'ηναιμ': (
      [
        ['Enaim'],
      ],
      'Ἡναΐμ',
    ),
    'ιερμουθ': (
      [
        ['Jarmute'],
      ],
      'Ἰερμούθ',
    ),
    'μεμβρα': (
      [
        ['Marsha'],
      ],
      'Μεμβρά',
    ),
    'σαωχω': (
      [
        ['Socó'],
      ],
      'Σαωχώ',
    ),
    'νεμρα': (
      [
        ['Nimra'],
      ],
      'Νεμβρά',
    ),
    'σακαριμ': (
      [
        ['Sacarim'],
      ],
      'Σακαρίμ',
    ),
    'σαργαριμ': (
      [
        ['Zorá'],
      ],
      'Σαργαρίμ',
    ),
    'μαγαδαγαδ': (
      [
        ['Magdala-Gade'],
      ],
      'Μαγαδαγαδ',
    ),
    'σενναν': (
      [
        ['Senã'],
      ],
      'Σεννάν',
    ),
    'μαγδαλγαδ': (
      [
        ['Magdala-Gade'],
      ],
      'Μαγδάλγαδ',
    ),
    'δαλαλ': (
      [
        ['Dalal'],
      ],
      'Δαλάλ',
    ),
    'ιακαρεηλ': (
      [
        ['Jecã'],
      ],
      'Ἰακαρεήλ',
    ),
    'δαλααν': (
      [
        ['Dalã'],
      ],
      'Δαλαάν',
    ),
    'ιεχθαηλ': (
      [
        ['Jetá'],
      ],
      'Ἰεχθαήλ',
    ),
    'λαχησ': (
      [
        ['Laquis'],
      ],
      'Λαχής',
    ),
    'βασηδωθ': (
      [
        ['Boscate'],
      ],
      'Βασηδώθ',
    ),
    'ιδεαδαλεα': (
      [
        ['Idalá'],
      ],
      'Ἰδεαδαλέα',
    ),
    'βαζκαθ': (
      [
        ['Bozecate'],
      ],
      'Βαζκάθ',
    ),
    'αγλων': (
      [
        ['Eglom'],
      ],
      'Ἀγλών',
    ),
    'χαβρα': (
      [
        ['Hebrão'],
      ],
      'Χαβρά',
    ),
    'μααχωσ': (
      [
        ['Maacós'],
      ],
      'Μααχώς',
    ),
    'χαββα': (
      [
        ['Hebá'],
      ],
      'Χαββά',
    ),
    // Lote LXX sem significado (84)
    'λαμασ': (
      [
        ['Lamá'],
      ],
      'Λαμάς',
    ),
    'χαθλωσ': (
      [
        ['Hatlós'],
      ],
      'Χαθλώς',
    ),
    'γεδδωρ': (
      [
        ['Gedor'],
      ],
      'Γεδδώρ',
    ),
    'βαγαδιηλ': (
      [
        ['Bagadiel'],
      ],
      'Βαγαδιήλ',
    ),
    'νωμαν': (
      [
        ['Noman'],
      ],
      'Νωμάν',
    ),
    'νωμα': (
      [
        ['Noma'],
      ],
      'Νωμά',
    ),
    'αθερ': (
      [
        ['Ater'],
      ],
      'Ἀθέρ',
    ),
    'ανωχ': (
      [
        ['Anoch'],
      ],
      'Ἀνώχ',
    ),
    'ιανα': (
      [
        ['Jana'],
      ],
      'Ἰανά',
    ),
    'ασεννα': (
      [
        ['Asena'],
      ],
      'Ἀσεννά',
    ),
    'νεσιβ': (
      [
        ['Nesib'],
      ],
      'Νεσίβ',
    ),
    'ακιεζι': (
      [
        ['Aczi'],
      ],
      'Ἀκιεζί',
    ),
    'κεζιβ': (
      [
        ['Acsibe'],
      ],
      'Κεζίβ',
    ),
    'βαθησαρ': (
      [
        ['Bete-Sar'],
      ],
      'Βαθησάρ',
    ),
    'αχζιβ': (
      [
        ['Aczibe'],
      ],
      'Ἀχζίβ',
    ),
    'γεμνα': (
      [
        ['Gemna'],
      ],
      'Γεμνά',
    ),
    'ασδωδ': (
      [
        ['Asdode'],
      ],
      'Ἀσδώδ',
    ),
    'ασιεδωθ': (
      [
        ['Asdode'],
      ],
      'Ἀσιεδώθ',
    ),
    'σωχα': (
      [
        ['Socó'],
      ],
      'Σωχά',
    ),
    'σαφιρ': (
      [
        ['Safir'],
      ],
      'Σαφίρ',
    ),
    'ανων': (
      [
        ['Anon'],
      ],
      'Ἀνών',
    ),
    'εσκαιμαν': (
      [
        ['Escaimã'],
      ],
      'Ἐσκαιμάν',
    ),
    'αισαμ': (
      [
        ['Aissã'],
      ],
      'Αἰσάμ',
    ),
    'ανωβ': (
      [
        ['Anob'],
      ],
      'Ἀνώβ',
    ),
    'εσθεμω': (
      [
        ['Estemo'],
      ],
      'Ἐσθεμώ',
    ),
    'ανιμ': (
      [
        ['Anim'],
      ],
      'Ἀνίμ',
    ),
    'χαλου': (
      [
        ['Calu'],
      ],
      'Χαλού',
    ),
    'χιλουων': (
      [
        ['Hiluã'],
      ],
      'Χιλουών',
    ),
    'γηλων': (
      [
        ['Guilom'],
      ],
      'Γηλών',
    ),
    'αιρεμ': (
      [
        ['Irém'],
      ],
      'Αἰρέμ',
    ),
    'ρεμνα': (
      [
        ['Remna'],
      ],
      'Ρεμνά',
    ),
    'σομα': (
      [
        ['Somá'],
      ],
      'Σωμά',
    ),
    'ερεβ': (
      [
        ['Ereb'],
      ],
      'Ἐρέβ',
    ),
    'εσαν': (
      [
        ['Esã'],
      ],
      'Ἐσάν',
    ),
    'ιεμαιν': (
      [
        ['Jemaín'],
      ],
      'Ἰεμαΐν',
    ),
    'βαιθαχου': (
      [
        ['Bete-Acu'],
      ],
      'Βαιθαχού',
    ),
    'φακουα': (
      [
        ['Facuá'],
      ],
      'Φακουά',
    ),
    'ιανουμ': (
      [
        ['Janum'],
      ],
      'Ἰανούμ',
    ),
    'βαιθθαπφουε': (
      [
        ['Bete-Tafúa'],
      ],
      'Βαιθθαπφουέ',
    ),
    'αφακα': (
      [
        ['Afeca'],
      ],
      'Ἀφακά',
    ),
    'ευμα': (
      [
        ['Eumá'],
      ],
      'Εὐμά',
    ),
    'σωρθ': (
      [
        ['Sorte'],
      ],
      'Σωρθ',
    ),
    'χαμματα': (
      [
        ['Hamata'],
      ],
      'Χαμματα',
    ),
    'αρβο': (
      [
        ['Arbô'],
      ],
      'Ἀρβώ',
    ),
    'μαωρ': (
      [
        ['Maor'],
      ],
      'Μαώρ',
    ),
    'οζιβ': (
      [
        ['Ozibe'],
      ],
      'Ὀζίβ',
    ),
    'ιταν': (
      [
        ['Itã'],
      ],
      'Ἰτάν',
    ),
    'ιεττα': (
      [
        ['Jetá'],
      ],
      'Ἰεττά',
    ),
    'ιαρικαμ': (
      [
        ['Jaricam'],
      ],
      'Ἰαρικάμ',
    ),
    'ζακαναιμ': (
      [
        ['Zacanaim'],
      ],
      'Ζακαναΐμ',
    ),
    'ιεκδααμ': (
      [
        ['Jecdã'],
      ],
      'Ἰεκδαάμ',
    ),
    'ζανωακιμ': (
      [
        ['Zanoaquim'],
      ],
      'Ζανωακίμ',
    ),
    'αλουα': (
      [
        ['Aluá'],
      ],
      'Ἀλουά',
    ),
    'γεδδων': (
      [
        ['Gedum'],
      ],
      'Γεδδών',
    ),
    'αλουλ': (
      [
        ['Alul'],
      ],
      'Ἀλούλ',
    ),
    'μαγαρωθ': (
      [
        ['Magarote'],
      ],
      'Μαγαρώθ',
    ),
    'βαιθαναμ': (
      [
        ['Bete-Anã'],
      ],
      'Βαιθανάμ',
    ),
    'θεκουμ': (
      [
        ['Tecum'],
      ],
      'Θεκούμ',
    ),
    'αιταν': (
      [
        ['Etã'],
      ],
      'Αἰτάν',
    ),
    'ταταμ': (
      [
        ['Tatã'],
      ],
      'Τατάμ',
    ),
    'εωβησ': (
      [
        ['Eobes'],
      ],
      'Ἐωβής',
    ),
    'γαλεμ': (
      [
        ['Galem'],
      ],
      'Γαλέμ',
    ),
    'θεθηρ': (
      [
        ['Teter'],
      ],
      'Θεθίρ',
    ),
    'μαρωθ': (
      [
        ['Marote'],
      ],
      'Μαρώθ',
    ),
    'βαιθανωθ': (
      [
        ['Bete-Anote'],
      ],
      'Βαιθανώθ',
    ),
    'ελθεκεν': (
      [
        ['Eltequém'],
      ],
      'Ἐλθεκέν',
    ),
    'ταταμι': (
      [
        ['Tatami'],
      ],
      'Ταταμί',
    ),
    'σωρησ': (
      [
        ['Sores'],
      ],
      'Σωρις',
    ),
    'γαλλιμ': (
      [
        ['Galim'],
      ],
      'Γαλλίμ',
    ),
    'βαιθηρ': (
      [
        ['Bete-Ir'],
      ],
      'Βαιθίρ',
    ),
    'σωθηβα': (
      [
        ['Rabá'],
      ],
      'Σωθηβά',
    ),
    'αρεββα': (
      [
        ['Araba'],
      ],
      'Ἀρεββά',
    ),
    'θαραβααμ': (
      [
        ['Tarabaam'],
      ],
      'Θαραβαάμ',
    ),
    'αιχιοζα': (
      [
        ['Ai-Josá'],
      ],
      'Αἰχιοζά',
    ),
    'βηθαραβα': (
      [
        ['Bete-Araba'],
      ],
      'Βηθαραβά',
    ),
    'σοχοχα': (
      [
        ['Sococha'],
      ],
      'Σοχοχά',
    ),
    'ναφλαζων': (
      [
        ['Naflazom'],
      ],
      'Ναφλαζών',
    ),
    'σαδωμ': (
      [
        ['Sodoma'],
      ],
      'Σαδώμ',
    ),
    'ανκαδησ': (
      [
        ['En-Gedi'],
      ],
      'Ἀνκαδής',
    ),
    'νεβσαν': (
      [
        ['Nebesã'],
      ],
      'Νεβσάν',
    ),
    'ηνγαδδι': (
      [
        ['En-Gedi'],
      ],
      'Ἡνγαδδί',
    ),
    'χαταρωθι': (
      [
        ['Atarote-Adar'],
      ],
      'Χαταρωθί',
    ),
    'απταλιμ': (
      [
        ['Apitalim'],
      ],
      'Ἀπταλίμ',
    ),
    'εροκ': (
      [
        ['Eroc'],
      ],
      'Ἐρόκ',
    ),
    'ικασμων': (
      [
        ['Jasmom'],
      ],
      'Ἰκασμών',
    ),
    'θερμα': (
      [
        ['Terma'],
      ],
      'Θερμά',
    ),
    'θηνασα': (
      [
        ['Tenasa'],
      ],
      'Θηνάσα',
    ),
    'σελλησα': (
      [
        ['Selisa'],
      ],
      'Σελλησά',
    ),
    'ιανωκα': (
      [
        ['Janoá'],
      ],
      'Ἰανωκά',
    ),
    'ταφου': (
      [
        ['Tafu'],
      ],
      'Ταφοῦ',
    ),
    // Lote LXX sem significado (85)
    'χελκανα': (
      [
        ['Helcana'],
      ],
      'Χελκανά',
    ),
    'ιεζερ': (
      [
        ['Iezer'],
      ],
      'Ἰεζέρ',
    ),
    'κελεζ': (
      [
        ['Queles'],
      ],
      'Κελέζ',
    ),
    'συμαριμ': (
      [
        ['Simri'],
      ],
      'Συμαρίμ',
    ),
    'σχοινισμοσ': (
      [
        ['sorteio'],
      ],
      'σχοινισμός',
    ),
    'ανασσα': (
      [
        ['Anessa'],
      ],
      'Ἀνασσά',
    ),
    'λαβεκ': (
      [
        ['Labeco'],
      ],
      'Λαβέκ',
    ),
    'δηλαναθ': (
      [
        ['Delanate'],
      ],
      'Δηλαναθ',
    ),
    'ιασσιβ': (
      [
        ['Jasib'],
      ],
      'Ἰασσίβ',
    ),
    'θαφθωθ': (
      [
        ['Tafuat'],
      ],
      'Θαφθώθ',
    ),
    'θαφεθ': (
      [
        ['Tafete'],
      ],
      'Θαφέθ',
    ),
    'καρανα': (
      [
        ['Carana'],
      ],
      'Καρανά',
    ),
    'ναφετα': (
      [
        ['Nafeta'],
      ],
      'Ναφετά',
    ),
    'επιλεκτοσ': (
      [
        ['escolhido'],
      ],
      'ἐπίλεκτος',
    ),
    'εκκαθαριεισ': (
      [
        ['limpar'],
      ],
      'ἐκκαθαρίζω',
    ),
    'υπερισχυεισ': (
      [
        ['prevalecer'],
      ],
      'ὑπερισχύω',
    ),
    'διαγραψατωσαν': (
      [
        ['descrever'],
      ],
      'διαγράφω',
    ),
    'χωροβατησαι': (
      [
        ['percorrer'],
      ],
      'χωροβατέω',
    ),
    'χωροβατησατε': (
      [
        ['percorrer'],
      ],
      'χωροβατέω',
    ),
    'παραγενηθητε': (
      [
        ['vir'],
      ],
      'παραγίνομαι',
    ),
    'εχωροβατησαν': (
      [
        ['percorrer'],
      ],
      'χωροβατέω',
    ),
    'μαδβαριτισ': (
      [
        ['deserto'],
      ],
      'Μαδβαρῖτις',
    ),
    'μααταρωθορεχ': (
      [
        ['Maatarot'],
      ],
      'Μααταρωθορέχ',
    ),
    'καριαθιαριν': (
      [
        ['Quiriate-Jearim'],
      ],
      'Καριαθιαρίν',
    ),
    'γασιν': (
      [
        ['Gasim'],
      ],
      'Γασίν',
    ),
    'ναπησ': (
      [
        ['vale'],
      ],
      'νάπη',
    ),
    'ονναμ': (
      [
        ['Onã'],
      ],
      'Ὀννάμ',
    ),
    'εμεκραφαιν': (
      [
        ['Vale dos Refains'],
      ],
      'Ἑμεκραφαΐν',
    ),
    'γαιεννα': (
      [
        ['Geena'],
      ],
      'Γαιέννα',
    ),
    'γαλιλωθ': (
      [
        ['Galilote'],
      ],
      'Γαλιλωθ',
    ),
    'αιθαμιν': (
      [
        ['Adumim'],
      ],
      'Αἰθαμίν',
    ),
    'λοφιαν': (
      [
        ['colina'],
      ],
      'λοφιά',
    ),
    'βαιθεγλιω': (
      [
        ['Bete-Gilgala'],
      ],
      'Βαιθεγλιώ',
    ),
    'αμεκασισ': (
      [
        ['Amecasis'],
      ],
      'Ἀμεκασίς',
    ),
    'βηθαγλα': (
      [
        ['Bete-Galgala'],
      ],
      'Βηθαγλά',
    ),
    'αμεκκασισ': (
      [
        ['Amecasis'],
      ],
      'Ἀμεκκασίς',
    ),
    'βαιθαβαρα': (
      [
        ['Bete-Abara'],
      ],
      'Βαιθαβαρά',
    ),
    'βησανα': (
      [
        ['Besana'],
      ],
      'Βησανά',
    ),
    'σεμριμ': (
      [
        ['Semrim'],
      ],
      'Σεμρίμ',
    ),
    'αιιν': (
      [
        ['Ai'],
      ],
      'Αἰίν',
    ),
    'αφαρ': (
      [
        ['Afar'],
      ],
      'Ἀφάρ',
    ),
    'αφρα': (
      [
        ['Afra'],
      ],
      'Ἀφρά',
    ),
    'καραφα': (
      [
        ['Carafa'],
      ],
      'Καραφά',
    ),
    'μονι': (
      [
        ['Moni'],
      ],
      'Μονί',
    ),
    'αικαρεν': (
      [
        ['Ecrom'],
      ],
      'Αἰκαρέν',
    ),
    'καφηραμμιν': (
      [
        ['Cafira'],
      ],
      'Καφηραμμίν',
    ),
    'βεηρωθα': (
      [
        ['Beerote'],
      ],
      'Βεηρωθά',
    ),
    'μασσημα': (
      [
        ['Massema'],
      ],
      'Μασσημά',
    ),
    'μιρων': (
      [
        ['Miron'],
      ],
      'Μιρών',
    ),
    'αμωκη': (
      [
        ['Amocê'],
      ],
      'Ἀμωκή',
    ),
    'χεφιρα': (
      [
        ['Quefira'],
      ],
      'Χεφιρά',
    ),
    'αμωσα': (
      [
        ['Amosa'],
      ],
      'Ἀμωσά',
    ),
    'φιρα': (
      [
        ['Fira'],
      ],
      'Φιρά',
    ),
    'καφαν': (
      [
        ['Cafã'],
      ],
      'Καφάν',
    ),
    'νακαν': (
      [
        ['Nacã'],
      ],
      'Νακάν',
    ),
    'σεληκαν': (
      [
        ['Selequém'],
      ],
      'Σεληκάν',
    ),
    'θαρεηλα': (
      [
        ['Tarala'],
      ],
      'Θαρεηλά',
    ),
    'ρεκεμ': (
      [
        ['Recém'],
      ],
      'Ρεκέμ',
    ),
    'ιερφαηλ': (
      [
        ['Jirfael'],
      ],
      'Ἰερφαήλ',
    ),
    'θαραλα': (
      [
        ['Tarala'],
      ],
      'Θαραλά',
    ),
    'γαβαωθιαριμ': (
      [
        ['Gabaoth-Jearim'],
      ],
      'Γαβαωθιαρίμ',
    ),
    'σηλαλεφ': (
      [
        ['Silalefe'],
      ],
      'Σηλαλέφ',
    ),
    'κωλαδαμ': (
      [
        ['Coladã'],
      ],
      'Κωλαδάμ',
    ),
    'αρσωλα': (
      [
        ['Arsola'],
      ],
      'Ἀρσωλά',
    ),
    'ασερσουαλ': (
      [
        ['Asser-Sualé'],
      ],
      'Ἀσερσουάλ',
    ),
    'βαθουλ': (
      [
        ['Batuel'],
      ],
      'Βαθουλ',
    ),
    'ελθουλα': (
      [
        ['Eltolade'],
      ],
      'Ἐλθουλᾶ',
    ),
    'βουλα': (
      [
        ['Bulá'],
      ],
      'Βουλᾶ',
    ),
    'ελθουλαδ': (
      [
        ['Eltolade'],
      ],
      'Ἐλθουλάδ',
    ),
    'σικελακ': (
      [
        ['Ziclague'],
      ],
      'Σικελάκ',
    ),
    'βαιθμαχερεβ': (
      [
        ['Bete-Marcabote'],
      ],
      'Βαιθμαχερέβ',
    ),
    'σαρσουσιν': (
      [
        ['Sarsusim'],
      ],
      'Σαρσουσίν',
    ),
    'σεκελα': (
      [
        ['Zecala'],
      ],
      'Σεκελά',
    ),
    'βαιθαμμαρχαβωθ': (
      [
        ['Bete-Marcabote'],
      ],
      'Βαιθαμμαρχαβώθ',
    ),
    'ασερσουσιμ': (
      [
        ['Asser-Susim'],
      ],
      'Ἀσερσουσίμ',
    ),
    'βαθαρωθ': (
      [
        ['Batarote'],
      ],
      'Βαθαρώθ',
    ),
    'βαιθλαβαθ': (
      [
        ['Bete-Lebaote'],
      ],
      'Βαιθλαβαθ',
    ),
    'ερεμμων': (
      [
        ['Remom'],
      ],
      'Ερεμμών',
    ),
    'θαλχα': (
      [
        ['Talhá'],
      ],
      'Θαλχᾶ',
    ),
    'αιν': (
      [
        ['Aim'],
      ],
      'Αἰν',
    ),
    'βαρεκ': (
      [
        ['Bareque'],
      ],
      'Βαρέκ',
    ),
    'βαμεθ': (
      [
        ['Bamote'],
      ],
      'Βαμέθ',
    ),
    'βααλεθβηρραμωθ': (
      [
        ['Baalate-Beer-Ramote'],
      ],
      'Βααλεθβηρραμώθ',
    ),
    'ιαμεθ': (
      [
        ['Jamim'],
      ],
      'Ἰαμέθ',
    ),
    'εσεδεκ': (
      [
        ['Esdequém'],
      ],
      'Ἐσεδέκ',
    ),
    'μαραγελλα': (
      [
        ['Marala'],
      ],
      'Μαραγέλλα',
    ),
    'ιεκμαν': (
      [
        ['Jocneão'],
      ],
      'Ἰεκμάν',
    ),
    'μαραλα': (
      [
        ['Maralá'],
      ],
      'Μαραλά',
    ),
    'δαβασθαι': (
      [
        ['Dabeste'],
      ],
      'Δαβασθαί',
    ),
    // Lote LXX sem significado (86)
    'ιεκναμ': (
      [
        ['Jocneão'],
      ],
      'Ἰεκνάμ',
    ),
    'σεδδουκ': (
      [
        ['Sedduque'],
      ],
      'Σεδδουκ',
    ),
    'χασελωθαιθ': (
      [
        ['Heselot-Tabor'],
      ],
      'Χασελωθαίθ',
    ),
    'φαγγαι': (
      [
        ['Fangai'],
      ],
      'Φαγγαί',
    ),
    'σαμσ': (
      [
        ['Suném'],
      ],
      'Σάμς',
    ),
    'δαβραθ': (
      [
        ['Daberate'],
      ],
      'Δαβραθ',
    ),
    'ιαφαγαι': (
      [
        ['Jafia'],
      ],
      'Ἰαφαγαί',
    ),
    'γεβερε': (
      [
        ['Gebere'],
      ],
      'Γεβερέ',
    ),
    'κατασεμ': (
      [
        ['Catassém'],
      ],
      'Κατασέμ',
    ),
    'αμαθαρ': (
      [
        ['Amatear'],
      ],
      'Ἀμαθάρ',
    ),
    'αοζα': (
      [
        ['Aozá'],
      ],
      'Ἀοζά',
    ),
    'κασιμ': (
      [
        ['Casim'],
      ],
      'Κασίμ',
    ),
    'αμμαθαριμ': (
      [
        ['Amatearim'],
      ],
      'Ἀμμαθαρίμ',
    ),
    'αννουα': (
      [
        ['Anuá'],
      ],
      'Ἀννουά',
    ),
    'αμωθ': (
      [
        ['Amote'],
      ],
      'Ἀμώθ',
    ),
    'ενναθωθ': (
      [
        ['Enatote'],
      ],
      'Ἐνναθώθ',
    ),
    'γαιιεφθαηλ': (
      [
        ['Ge-Jeftael'],
      ],
      'Γαιιεφθαήλ',
    ),
    'καταναθ': (
      [
        ['Catanate'],
      ],
      'Καταναθ',
    ),
    'ναβααλ': (
      [
        ['Nabala'],
      ],
      'Ναβαάλ',
    ),
    'βαιθμαν': (
      [
        ['Betemã'],
      ],
      'Βαιθμάν',
    ),
    'κατταθ': (
      [
        ['Catate'],
      ],
      'Κατταθ',
    ),
    'νααλωλ': (
      [
        ['Nalol'],
      ],
      'Νααλωλ',
    ),
    'σεμρων': (
      [
        ['Simrom'],
      ],
      'Σεμρών',
    ),
    'ιαδηλα': (
      [
        ['Jadala'],
      ],
      'Ἰαδηλά',
    ),
    'ιαζηλ': (
      [
        ['Jaziel'],
      ],
      'Ἰαζήλ',
    ),
    'σουναν': (
      [
        ['Suném'],
      ],
      'Σουναν',
    ),
    'αχασελωθ': (
      [
        ['Hassalote'],
      ],
      'Ἀχασελώθ',
    ),
    'σουναμ': (
      [
        ['Suném'],
      ],
      'Σουναμ',
    ),
    'αγιν': (
      [
        ['Agin'],
      ],
      'Ἀγίν',
    ),
    'ρεηρωθ': (
      [
        ['Reerote'],
      ],
      'Ρεηρώθ',
    ),
    'αναχερεθ': (
      [
        ['Anagerote'],
      ],
      'Ἀναχερέθ',
    ),
    'αφεραιμ': (
      [
        ['Afarim'],
      ],
      'Ἀφεραΐμ',
    ),
    'σιαν': (
      [
        ['Siã'],
      ],
      'Σίαν',
    ),
    'ρεναθ': (
      [
        ['Renate'],
      ],
      'Ρενάθ',
    ),
    'αναρεθ': (
      [
        ['Anarote'],
      ],
      'Ἀναρέθ',
    ),
    'ρεβεσ': (
      [
        ['Rebes'],
      ],
      'Ρεβές',
    ),
    'ραββωθ': (
      [
        ['Rabote'],
      ],
      'Ραββωθ',
    ),
    'κεσιων': (
      [
        ['Cesiom'],
      ],
      'Κεσιών',
    ),
    'αεμε': (
      [
        ['Aeme'],
      ],
      'Ἀεμέ',
    ),
    'ρεμμασ': (
      [
        ['Remas'],
      ],
      'Ρεμμᾶς',
    ),
    'ιεων': (
      [
        ['Ieom'],
      ],
      'Ἰεών',
    ),
    'τομμαν': (
      [
        ['Tomã'],
      ],
      'Τομμάν',
    ),
    'αιμαρεκ': (
      [
        ['Aimareque'],
      ],
      'Αἰμαρέκ',
    ),
    'βηρσαφησ': (
      [
        ['Bersafes'],
      ],
      'Βηρσαφῆς',
    ),
    'ραμαθ': (
      [
        ['Ramate'],
      ],
      'Ῥαμάθ',
    ),
    'ηνγαννιμ': (
      [
        ['Enganim'],
      ],
      'Ἡνγαννίμ',
    ),
    'ηναδδα': (
      [
        ['Enada'],
      ],
      'Ἡναδδᾶ',
    ),
    'βαιθφασησ': (
      [
        ['Betefasses'],
      ],
      'Βαιθφασῆς',
    ),
    'γαιθβωρ': (
      [
        ['Gethbor'],
      ],
      'Γαιθβώρ',
    ),
    'σαλιμ': (
      [
        ['Salim'],
      ],
      'Σαλίμ',
    ),
    'θαβωθ': (
      [
        ['Tabor'],
      ],
      'Θαβώθ',
    ),
    'σασιμα': (
      [
        ['Sassimá'],
      ],
      'Σασιμά',
    ),
    'βαιθσμασ': (
      [
        ['Bete-Semas'],
      ],
      'Βαιθσμάς',
    ),
    'ελεκεθ': (
      [
        ['Eleque'],
      ],
      'Ἐλεκεθ',
    ),
    'αλεφ': (
      [
        ['Alefe'],
      ],
      'Ἀλέφ',
    ),
    'βαιθοκ': (
      [
        ['Bete-Oque'],
      ],
      'Βαιθοκ',
    ),
    'κεαφ': (
      [
        ['Ceafe'],
      ],
      'Κεάφ',
    ),
    'χελκαθ': (
      [
        ['Helcate'],
      ],
      'Χελκαθ',
    ),
    'οολι': (
      [
        ['Ouli'],
      ],
      'Ὄολί',
    ),
    'βατνε': (
      [
        ['Batne'],
      ],
      'Βατνέ',
    ),
    'αχσαφ': (
      [
        ['Acsafe'],
      ],
      'Ἀχσάφ',
    ),
    'ελιμελεκ': (
      [
        ['Elimeleque'],
      ],
      'Ἐλιμελέκ',
    ),
    'μαασα': (
      [
        ['Maasá'],
      ],
      'Μαασά',
    ),
    'αμαδ': (
      [
        ['Amade'],
      ],
      'Ἀμάδ',
    ),
    'βαιθεγενεθ': (
      [
        ['Bete-Genete'],
      ],
      'Βαιθεγενέθ',
    ),
    'φθαιηλ': (
      [
        ['Ftiel'],
      ],
      'Φθαίηλ',
    ),
    'σαφθαιβαιθμε': (
      [
        ['Safte-Beteme'],
      ],
      'Σαφθαιβαιθμε',
    ),
    'ιναηλ': (
      [
        ['Inal'],
      ],
      'Ἰναήλ',
    ),
    'μασομελ': (
      [
        ['Masomel'],
      ],
      'μασομελ',
    ),
    'ιεφθαηλ': (
      [
        ['Jeftael'],
      ],
      'Ἰεφθαήλ',
    ),
    'σαφθαβηθαεμεκ': (
      [
        ['Safte-Bete-Emeque'],
      ],
      'Σαφθαβηθαεμέκ',
    ),
    'χαβωλ': (
      [
        ['Cabul'],
      ],
      'Χαβώλ',
    ),
    'ελβων': (
      [
        ['Elbom'],
      ],
      'Ἐλβών',
    ),
    'εμεμαων': (
      [
        ['Ememaom'],
      ],
      'Ἐμεμαών',
    ),
    'κανθαν': (
      [
        ['Cantã'],
      ],
      'Κανθάν',
    ),
    'αχραν': (
      [
        ['Acrã'],
      ],
      'Ἀχράν',
    ),
    'κανα': (
      [
        ['Caná'],
      ],
      'Κανᾶ',
    ),
    'ιασιφ': (
      [
        ['Jasife'],
      ],
      'Ἰασίφ',
    ),
    'λεβ': (
      [
        ['Lebe'],
      ],
      'Λέβ',
    ),
    'εχοζοβ': (
      [
        ['Ecozobe'],
      ],
      'Ἐχοζόβ',
    ),
    'αχζιφ': (
      [
        ['Aczibe'],
      ],
      'Ἀχζίφ',
    ),
    'αρχωβ': (
      [
        ['Arcobe'],
      ],
      'Ἀρχώβ',
    ),
    'ρααυ': (
      [
        ['Raabe'],
      ],
      'Ῥααύ',
    ),
    'αμμα': (
      [
        ['Amá'],
      ],
      'Ἀμμά',
    ),
    'ραωβ': (
      [
        ['Reobe'],
      ],
      'Ῥαώβ',
    ),
    'μοολαμ': (
      [
        ['Molam'],
      ],
      'Μοολάμ',
    ),
    'μωλα': (
      [
        ['Molá'],
      ],
      'Μωλά',
    ),
    'βεσεμιιν': (
      [
        ['Besemin'],
      ],
      'Βεσεμιίν',
    ),
    'ναβωκ': (
      [
        ['Naboque'],
      ],
      'Ναβώκ',
    ),
    'ιεφθαμαι': (
      [
        ['Jeftamai'],
      ],
      'Ἰεφθαμαί',
    ),
    // Lote LXX sem significado (87)
    'δωδαμ': (
      [
        ['Dodã'],
      ],
      'Δωδαμ',
    ),
    'μεελεφ': (
      [
        ['Meelefe'],
      ],
      'Μεελέφ',
    ),
    'μαηλων': (
      [
        ['Maelom'],
      ],
      'Μαηλών',
    ),
    'βεσενανιμ': (
      [
        ['Bete-Seã'],
      ],
      'Βεσενανίμ',
    ),
    'αρμαι': (
      [
        ['Armai'],
      ],
      'Ἀρμαί',
    ),
    'νακεβ': (
      [
        ['Nakebe'],
      ],
      'Νακεβ',
    ),
    'λακου': (
      [
        ['Lacú'],
      ],
      'Λακού',
    ),
    'εναθ': (
      [
        ['Enate'],
      ],
      'Ἐναθ',
    ),
    'ιακανα': (
      [
        ['Jacaná'],
      ],
      'ἰακανά',
    ),
    'αζανωθ': (
      [
        ['Azanote'],
      ],
      'Ἀζανώθ',
    ),
    'ικωκ': (
      [
        ['Icoque'],
      ],
      'Ἰκώκ',
    ),
    'ωμαθα': (
      [
        ['Omá'],
      ],
      'Ὠμαθά',
    ),
    'δακεθ': (
      [
        ['Quedes'],
      ],
      'Δακεθ',
    ),
    'κενερεθ': (
      [
        ['Quinerete'],
      ],
      'Κενερέθ',
    ),
    'ρεκκαθ': (
      [
        ['Recate'],
      ],
      'Ῥεκκάθ',
    ),
    'αρμαιθ': (
      [
        ['Armaite'],
      ],
      'Ἀρμαίθ',
    ),
    'αραηλ': (
      [
        ['Araél'],
      ],
      'Ἀραήλ',
    ),
    'αδαμι': (
      [
        ['Adami'],
      ],
      'Ἀδαμί',
    ),
    'ασσαρι': (
      [
        ['Assari'],
      ],
      'Ἀσσαρί',
    ),
    'κερωε': (
      [
        ['Querô'],
      ],
      'Κερωέ',
    ),
    'βαιθθαμε': (
      [
        ['Bete-Tame'],
      ],
      'Βαιθθαμέ',
    ),
    'θεσσαμυσ': (
      [
        ['Tessâmus'],
      ],
      'Θεσσαμύς',
    ),
    'ιαριων': (
      [
        ['Jariom'],
      ],
      'Ἰαριών',
    ),
    'μαγδαλιηλ': (
      [
        ['Magdaliel'],
      ],
      'Μαγδαλιήλ',
    ),
    'ωραμ': (
      [
        ['Orã'],
      ],
      'Ὠράμ',
    ),
    'θασμουσ': (
      [
        ['Tasmos'],
      ],
      'Θασμούς',
    ),
    'σαραθ': (
      [
        ['Sarate'],
      ],
      'Σαράθ',
    ),
    'σαμμαυσ': (
      [
        ['Samus'],
      ],
      'Σαμμαύς',
    ),
    'σαμεσ': (
      [
        ['Semes'],
      ],
      'Σαμές',
    ),
    'σιλαθα': (
      [
        ['Silata'],
      ],
      'Σιλαθά',
    ),
    'ιααλων': (
      [
        ['Jaalão'],
      ],
      'Ἰααλών',
    ),
    'ιεθλα': (
      [
        ['Jetlá'],
      ],
      'Ἰεθλά',
    ),
    'αλκαθα': (
      [
        ['Alkata'],
      ],
      'Ἀλκαθά',
    ),
    'βεγεθων': (
      [
        ['Begetom'],
      ],
      'Βεγεθών',
    ),
    'γεβεελαν': (
      [
        ['Gebelã'],
      ],
      'Γεβεελάν',
    ),
    'ελθεκω': (
      [
        ['Elteco'],
      ],
      'Ἐλθεκώ',
    ),
    'βααλων': (
      [
        ['Baalão'],
      ],
      'Βααλών',
    ),
    'βαναιβακατ': (
      [
        ['Bene-Barac'],
      ],
      'Βαναιβακάτ',
    ),
    'ιουθ': (
      [
        ['Jut'],
      ],
      'Ἰούθ',
    ),
    'βανηβαρακ': (
      [
        ['Bene-Baraque'],
      ],
      'Βανηβαράκ',
    ),
    'ιερακων': (
      [
        ['Jeraquom'],
      ],
      'Ἰερακών',
    ),
    'λασενδακ': (
      [
        ['Lassendac'],
      ],
      'Λασενδάκ',
    ),
    'ελωμ': (
      [
        ['Elom'],
      ],
      'Ἐλώμ',
    ),
    'σαλαμιν': (
      [
        ['Salbit'],
      ],
      'Σαλαμίν',
    ),
    'αρημωθ': (
      [
        ['Ramote'],
      ],
      'Ἀρημώθ',
    ),
    'αρχιφυλουσ': (
      [
        ['patriarca'],
      ],
      'ἀρχιφύλος',
    ),
    'τεμα': (
      [
        ['Tema'],
      ],
      'Τεμά',
    ),
    'γελλα': (
      [
        ['Gela'],
      ],
      'Γελλα',
    ),
    'τανυ': (
      [
        ['Anatote'],
      ],
      'Τανύ',
    ),
    'γαθεθ': (
      [
        ['Gate'],
      ],
      'Γαθέθ',
    ),
    'καβσαιμ': (
      [
        ['Cabesaim'],
      ],
      'Καβσαϊμ',
    ),
    'ελκωθαιμ': (
      [
        ['Elcoim'],
      ],
      'Ἐλκωθαίμ',
    ),
    'γεθεδαν': (
      [
        ['Getedã'],
      ],
      'Γεθεδάν',
    ),
    'γεθερεμμων': (
      [
        ['Gate-Rimom'],
      ],
      'Γεθερεμμών',
    ),
    'ιεβαθα': (
      [
        ['Jebatha'],
      ],
      'Ἰεβαθά',
    ),
    'βοσοραν': (
      [
        ['Bosorã'],
      ],
      'Βοσοράν',
    ),
    'δεββα': (
      [
        ['Debá'],
      ],
      'Δεββά',
    ),
    'βασελλαν': (
      [
        ['Basselã'],
      ],
      'Βασελλάν',
    ),
    'δαββων': (
      [
        ['Dabom'],
      ],
      'Δαββών',
    ),
    'χελκατ': (
      [
        ['Helcate'],
      ],
      'Χελκάτ',
    ),
    'εμμαθ': (
      [
        ['Emat'],
      ],
      'Ἐμμάθ',
    ),
    'θεμμων': (
      [
        ['Temom'],
      ],
      'Θεμμών',
    ),
    'δεμνα': (
      [
        ['Demna'],
      ],
      'Δεμνά',
    ),
    'δεκμων': (
      [
        ['Decmom'],
      ],
      'Δεκμών',
    ),
    'μαφα': (
      [
        ['Mafa'],
      ],
      'Μαφά',
    ),
    'καμιν': (
      [
        ['Camin'],
      ],
      'Κάμιν',
    ),
    'αποστατασ': (
      [
        ['apóstata'],
      ],
      'ἀποστάτης',
    ),
    'γενηθητε': (
      [
        ['tornar-se'],
      ],
      'γιγνέσθαι',
    ),
    'επλημμελησαμεν': (
      [
        ['transgredir'],
      ],
      'ἐπλημμελέω',
    ),
    'εκπολεμησασ': (
      [
        ['lutar'],
      ],
      'ἐκπολεμέω',
    ),
    'επερριφα': (
      [
        ['lançar'],
      ],
      'ἐπιρρίπτω',
    ),
    'επιγαμιασ': (
      [
        ['casamento misto'],
      ],
      'ἐπιγαμία',
    ),
    'συγκαταμιγητε': (
      [
        ['misturar-se'],
      ],
      'συγκαταμίγνυμι',
    ),
    'προσθη': (
      [
        ['acrescentar'],
      ],
      'προσττίθημι',
    ),
    'αρασασθαι': (
      [
        ['amaldiçoar'],
      ],
      'ἀράομαι',
    ),
    'φερεζαιοσ': (
      [
        ['ferezeu'],
      ],
      'Φερεζαῖος',
    ),
    'γεργεσαιοσ': (
      [
        ['girgaseu'],
      ],
      'Γεργεσαῖος',
    ),
    'σφηκιαν': (
      [
        ['vespa'],
      ],
      'σφηκιά',
    ),
    'κατωκισθητε': (
      [
        ['habitar'],
      ],
      'κατοικίζω',
    ),
    'ελεσθε': (
      [
        ['escolher'],
      ],
      'αἱρέω',
    ),
    'εφειλκυσαν': (
      [
        ['prolongar'],
      ],
      'ἐφέλκω',
    ),
    'αμναδων': (
      [
        ['cordeira'],
      ],
      'ἀμνάς',
    ),
    'καριαθαρβοξεφερ': (
      [
        ['Quiriate-Arba'],
      ],
      'Καριαθαρβοξεφέρ',
    ),
    'αχινααν': (
      [
        ['Ainaã'],
      ],
      'Ἀχιναάν',
    ),
    'καριαθαρβοκσεφερ': (
      [
        ['Quiriate-Arba'],
      ],
      'Καριαθαρβοκσεφέρ',
    ),
    'καριαθσωφαρ': (
      [
        ['Quiriate-Sefar'],
      ],
      'Καριαθσωφάρ',
    ),
    'σεφεκ': (
      [
        ['Sefes'],
      ],
      'Σεφέκ',
    ),
    'σεφεθ': (
      [
        ['Sefete'],
      ],
      'Σεφέθ',
    ),
    'θανακ': (
      [
        ['Tanac'],
      ],
      'Θανάκ',
    ),
    'εκθανααδ': (
      [
        ['Ectanaade'],
      ],
      'Ἐκθαναάδ',
    ),
    // Lote LXX sem significado (88)
    'δωμανα': (
      [
        ['Domã'],
      ],
      'Δωμᾶνα',
    ),
    'ενααλα': (
      [
        ['Enalá'],
      ],
      'Ἐνααλά',
    ),
    'ασχαζι': (
      [
        ['Askazi'],
      ],
      'Ἀσχαζι',
    ),
    'αχαζιβ': (
      [
        ['Aczibe'],
      ],
      'Ἀχαζιβ',
    ),
    'μυρσινωνι': (
      [
        ['Mirsinon'],
      ],
      'Μυρσινῶνι',
    ),
    'θαλαβιν': (
      [
        ['Talabim'],
      ],
      'Θαλαβίν',
    ),
    'μυρσινωνοσ': (
      [
        ['Mirsinô'],
      ],
      'Μυρσινῶνός',
    ),
    'κλαυθμωνεσ': (
      [
        ['Boquim'],
      ],
      'Κλαυθμῶνες',
    ),
    'εθυσιασαν': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'κλαυθμων': (
      [
        ['Boquim'],
      ],
      'Κλαυθμών',
    ),
    'λαβωεμαθ': (
      [
        ['Labo-Hamate'],
      ],
      'Λαβωεμάθ',
    ),
    'βαλαερμων': (
      [
        ['Baal-Hermon'],
      ],
      'Βαλαερμών',
    ),
    'λοβωημαθ': (
      [
        ['Labo-Hamate'],
      ],
      'Λοβωημάθ',
    ),
    'εφεστωτασ': (
      [
        ['assistente'],
      ],
      'ἐφίστημι',
    ),
    'εσφηνωμεναι': (
      [
        ['trancado'],
      ],
      'σφηνόω',
    ),
    'αποκεκλεισμεναι': (
      [
        ['fechado'],
      ],
      'ἀποκλείω',
    ),
    'αποχωρησει': (
      [
        ['aposento'],
      ],
      'ἀποχώρησις',
    ),
    'σετιρωθα': (
      [
        ['Setirote'],
      ],
      'Σετιρωθά',
    ),
    'σειρωθα': (
      [
        ['Seirota'],
      ],
      'Σεϊρωθά',
    ),
    'διναχ': (
      [
        ['Diná'],
      ],
      'Δινάχ',
    ),
    'αροτροποδι': (
      [
        ['aguilhão'],
      ],
      'ἀροτρόπους',
    ),
    'επιβολαιω': (
      [
        ['manta'],
      ],
      'ἐπιβόλαιον',
    ),
    'απεσκαρισεν': (
      [
        ['desmaiar'],
      ],
      'ἀποσκαρᾶ́',
    ),
    'εξεψυξεν': (
      [
        ['expirar'],
      ],
      'ἐκψύχω',
    ),
    'ελωι': (
      [
        ['Deus'],
      ],
      'Ἐλωί',
    ),
    'φραζων': (
      [
        ['líder'],
      ],
      'φραζών',
    ),
    'σιρομαστων': (
      [
        ['lança'],
      ],
      'σειρομάστης',
    ),
    'λαμπηνων': (
      [
        ['liteira'],
      ],
      'λαμπήνη',
    ),
    'διηγεισθε': (
      [
        ['contar'],
      ],
      'διηγέομαι',
    ),
    'υδρευομενων': (
      [
        ['tirar água'],
      ],
      'ὑδρεύομαι',
    ),
    'εξανιστασο': (
      [
        ['levantar-se'],
      ],
      'ἐξανίσταμαι',
    ),
    'ηγησεωσ': (
      [
        ['líder'],
      ],
      'ἡγήσις',
    ),
    'κοιλασιν': (
      [
        ['vale'],
      ],
      'κοιλάς',
    ),
    'εξικνουμενοι': (
      [
        ['distante'],
      ],
      'ἐξικνέομαι',
    ),
    'ακριβασμοι': (
      [
        ['resolução'],
      ],
      'ἀκριβασμός',
    ),
    'διγομιασ': (
      [
        ['dúvida'],
      ],
      'διγομία',
    ),
    'συρισμου': (
      [
        ['assobio'],
      ],
      'συρισμός',
    ),
    'εξετασμοι': (
      [
        ['decisão'],
      ],
      'ἐξετασμός',
    ),
    'μοσφαθαιμ': (
      [
        ['mosfataim'],
      ],
      'μοσφαθαίμ',
    ),
    'συρισμουσ': (
      [
        ['assobio'],
      ],
      'συρισμός',
    ),
    'εξιχνιασμοι': (
      [
        ['decisão'],
      ],
      'ἐξιχνιασμός',
    ),
    'θανααχ': (
      [
        ['Taanac'],
      ],
      'Θαναάχ',
    ),
    'μεγεδδω': (
      [
        ['Megido'],
      ],
      'Μεγεδδώ',
    ),
    'θενναχ': (
      [
        ['Tenac'],
      ],
      'Θεννάχ',
    ),
    'καδημιμ': (
      [
        ['antigo'],
      ],
      'καδημίμ',
    ),
    'ενεποδισθησαν': (
      [
        ['tropeçar'],
      ],
      'ἐμποδίζω',
    ),
    'αμαδαρωθ': (
      [
        ['rapidamente'],
      ],
      'ἀμαδαρώθ',
    ),
    'μηρωζ': (
      [
        ['Meroze'],
      ],
      'Μηρώζ',
    ),
    'μαρωζ': (
      [
        ['Meroze'],
      ],
      'Μαρωζ',
    ),
    'καταρασει': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'ενοικουσ': (
      [
        ['habitante'],
      ],
      'ἔνοικος',
    ),
    'λακανη': (
      [
        ['tigela'],
      ],
      'λακάνη',
    ),
    'εσφυροκοπησεν': (
      [
        ['bater'],
      ],
      'σφυροκοπέω',
    ),
    'κροταφον': (
      [
        ['têmpora'],
      ],
      'κρόταφον',
    ),
    'απετριψεν': (
      [
        ['esmagar'],
      ],
      'ἀποτρίβω',
    ),
    'γναθον': (
      [
        ['queixada'],
      ],
      'γνάθος',
    ),
    'τοξικου': (
      [
        ['treliça'],
      ],
      'τοξικόν',
    ),
    'δικτυωτησ': (
      [
        ['treliça'],
      ],
      'δικτυωτῆς',
    ),
    'ησχατισεν': (
      [
        ['atrasar'],
      ],
      'ἐσχατίζω',
    ),
    'ανταπεκριναντο': (
      [
        ['responder'],
      ],
      'ἀνταποκρίνομαι',
    ),
    'βαμματα': (
      [
        ['tingido'],
      ],
      'βάμμα',
    ),
    'φιλιαζων': (
      [
        ['beijar'],
      ],
      'φιλάζω',
    ),
    'συνανεβαινον': (
      [
        ['subir juntamente'],
      ],
      'συναναβαίνω',
    ),
    'υπελειποντο': (
      [
        ['restar'],
      ],
      'ὑπολείπω',
    ),
    'ολεθρευσεισ': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύω',
    ),
    'μαουεκ': (
      [
        ['Maueque'],
      ],
      'Μαουέκ',
    ),
    'μαωζ': (
      [
        ['Maose'],
      ],
      'Μαώζ',
    ),
    'καθηρητο': (
      [
        ['demolir'],
      ],
      'καθαιρέω',
    ),
    'ωλεθρευτο': (
      [
        ['destruir'],
      ],
      'ὀλεθρεύε',
    ),
    'ανηνεγμενοσ': (
      [
        ['oferecido'],
      ],
      'ἀναφέρω',
    ),
    'ανηταζον': (
      [
        ['buscar'],
      ],
      'ἀναζητέω',
    ),
    'αντεδικησεν': (
      [
        ['defender'],
      ],
      'ἀντιδικέω',
    ),
    'ιαρβααλ': (
      [
        ['Jerubaal'],
      ],
      'Ἰαρβααλ',
    ),
    'δικασασθω': (
      [
        ['contendente'],
      ],
      'δικασάσθω',
    ),
    'δικαστηριον': (
      [
        ['tribunal'],
      ],
      'Δικαστήριον',
    ),
    'εζερεελ': (
      [
        ['Jezreel'],
      ],
      'Ἐζερεέλ',
    ),
    'απεπιασεν': (
      [
        ['espremer'],
      ],
      'ἀποπιέζω',
    ),
    'ιαρβαλ': (
      [
        ['Jerubaal'],
      ],
      'Ἰαρβαλ',
    ),
    'αμωρα': (
      [
        ['Moré'],
      ],
      'Ἀμωρά',
    ),
    'αρωεδ': (
      [
        ['Harode'],
      ],
      'Ἀρωέδ',
    ),
    'επιστρεφετω': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'εκχωρειτω': (
      [
        ['retirar-se'],
      ],
      'ἐκχωρέω',
    ),
    'μεταστησεισ': (
      [
        ['separar'],
      ],
      'μεθίστημι',
    ),
    'εξηγησιν': (
      [
        ['interpretação'],
      ],
      'ἐξήγησις',
    ),
    'βηθσεεδτα': (
      [
        ['Bete-Seeda'],
      ],
      'Βηθσεεδτά',
    ),
    'γαραγαθα': (
      [
        ['Cererate'],
      ],
      'Γαραγαθά',
    ),
    'αβωμεουλα': (
      [
        ['Abel-Meolá'],
      ],
      'Ἀβωμεουλᾶ',
    ),
    'βαιθασεττα': (
      [
        ['Bete-Setta'],
      ],
      'Βαιθασεττά',
    ),
    'συνηγμενη': (
      [
        ['ajuntado'],
      ],
      'συνάγω',
    ),
    // Lote LXX sem significado (89)
    'αβελμεουλα': (
      [
        ['Abel-Meolá'],
      ],
      'Αβελμεουλᾶ',
    ),
    'ιακεφζηφ': (
      [
        ['Jaquef-Zife'],
      ],
      'Ἰακεφζήφ',
    ),
    'σουριν': (
      [
        ['Surim'],
      ],
      'Σουρίν',
    ),
    'ιακεφζηβ': (
      [
        ['Jaquef-Zibe'],
      ],
      'Ἰακεφζήβ',
    ),
    'διελεξαντο': (
      [
        ['contendente'],
      ],
      'διαλέγω',
    ),
    'επιφυλλιδεσ': (
      [
        ['rebusco'],
      ],
      'ἐπιφυλλίς',
    ),
    'ολιγοψυχουντεσ': (
      [
        ['enfraquecer'],
      ],
      'ὀλιγοψυχέω',
    ),
    'αβαρκηνιν': (
      [
        ['cardo'],
      ],
      'ἀβαρκήνις',
    ),
    'βαρκοννιμ': (
      [
        ['cardo'],
      ],
      'βαρκοννίν',
    ),
    'ναβαι': (
      [
        ['Nobá'],
      ],
      'Ναβαί',
    ),
    'ιεγεβαλ': (
      [
        ['Gebal'],
      ],
      'Ἰεγεβάλ',
    ),
    'ναβεθ': (
      [
        ['Nabet'],
      ],
      'Ναβέθ',
    ),
    'απεγραψατο': (
      [
        ['registrar'],
      ],
      'ἀπογράφω',
    ),
    'μηνισκων': (
      [
        ['crescente'],
      ],
      'μηνίσκος',
    ),
    'στραγγαλιδων': (
      [
        ['coleira'],
      ],
      'στραγγαλᾶ',
    ),
    'πορφυριδων': (
      [
        ['púrpura'],
      ],
      'πορφύρῐς',
    ),
    'περιθεματων': (
      [
        ['pendente'],
      ],
      'περίθεμα',
    ),
    'σιρωνων': (
      [
        ['colar'],
      ],
      'σειρών',
    ),
    'ενφωθ': (
      [
        ['ornamento'],
      ],
      'ἐνφώθ',
    ),
    'πορφυρων': (
      [
        ['púrpura'],
      ],
      'πορφύρα',
    ),
    'εφωθ': (
      [
        ['éfode'],
      ],
      'ἐφώθ',
    ),
    'εκπεπορευμενοι': (
      [
        ['nascido'],
      ],
      'ἐκπορεύω',
    ),
    'ιωαθαμ': (
      [
        ['Jotão'],
      ],
      'Ἰωαθάμ',
    ),
    'βηθμααλων': (
      [
        ['Bete-Milô'],
      ],
      'Βηθμααλών',
    ),
    'ευρετη': (
      [
        ['carvalho'],
      ],
      'εὑρετή',
    ),
    'ραμνου': (
      [
        ['sarça'],
      ],
      'ῥάμνος',
    ),
    'βαιηρ': (
      [
        ['Beer'],
      ],
      'Βαιήρ',
    ),
    'ραρα': (
      [
        ['Rará'],
      ],
      'Ῥαρά',
    ),
    'αποκτειναντα': (
      [
        ['matar'],
      ],
      'ἀποκτείνω',
    ),
    'κατισχυσαντασ': (
      [
        ['fortalecer'],
      ],
      'κατισχύω',
    ),
    'διαπορευομενουσ': (
      [
        ['passante'],
      ],
      'διαπορεύομαι',
    ),
    'ελλουλιμ': (
      [
        ['louvor'],
      ],
      'ἑλλουλίμ',
    ),
    'παραγεγονασιν': (
      [
        ['vir'],
      ],
      'παραγίνομαι',
    ),
    'πολιορκουσιν': (
      [
        ['cercar'],
      ],
      'πολιορκέω',
    ),
    'κορυφων': (
      [
        ['cimo'],
      ],
      'κορυφή',
    ),
    'ηλωνμαωνενιμ': (
      [
        ['Elon-Meonenim'],
      ],
      'Ἡλωνμαωνενίμ',
    ),
    'αρημα': (
      [
        ['Arumá'],
      ],
      'Ἀρημά',
    ),
    'αριμα': (
      [
        ['Arimá'],
      ],
      'Ἀριμά',
    ),
    'ενεπυρισαν': (
      [
        ['incendiar'],
      ],
      'ἐμπυρίζω',
    ),
    'θηβησ': (
      [
        ['Tebes'],
      ],
      'Θηβῆς',
    ),
    'θεβεσ': (
      [
        ['Tebes'],
      ],
      'Θεβές',
    ),
    'επιμυλιου': (
      [
        ['pedra superior'],
      ],
      'ἐπιμύλιον',
    ),
    'ραμνων': (
      [
        ['Ramom'],
      ],
      'Ῥαμνών',
    ),
    'ραμμω': (
      [
        ['Ramô'],
      ],
      'Ῥαμμώ',
    ),
    'αμορρι': (
      [
        ['amorreu'],
      ],
      'Ἀμορρί',
    ),
    'εσαθρωσαν': (
      [
        ['esmagar'],
      ],
      'ἐσαθρόω',
    ),
    'επηρμενοσ': (
      [
        ['poderoso'],
      ],
      'ἐπαίρω',
    ),
    'συνελεγοντο': (
      [
        ['ajuntar-se'],
      ],
      'συλλέγω',
    ),
    'λιτοι': (
      [
        ['indigente'],
      ],
      'λιτός',
    ),
    'συνεξεπορευοντο': (
      [
        ['acompanhar'],
      ],
      'συνεξεπορεύομαι',
    ),
    'παραταξη': (
      [
        ['lutar'],
      ],
      'παρατάσσω',
    ),
    'εβελχαρμιν': (
      [
        ['Abel-Cheramim'],
      ],
      'Ἐβελχαρμίν',
    ),
    'σεμωιθ': (
      [
        ['Minite'],
      ],
      'Σεμωίθ',
    ),
    'εμπεποδοστατηκασ': (
      [
        ['tropeçar'],
      ],
      'ἐμποδοστατέω',
    ),
    'εκδικησεισ': (
      [
        ['vingar'],
      ],
      'ἐκδικέω',
    ),
    'παρηλθεσ': (
      [
        ['passar'],
      ],
      'παρέρχομαι',
    ),
    'σεφινα': (
      [
        ['Zafina'],
      ],
      'Σεφίνα',
    ),
    'αντιδικων': (
      [
        ['adversário'],
      ],
      'ἀντιδικέω',
    ),
    'εφραθιτησ': (
      [
        ['efraimita'],
      ],
      'Ἐφραθίτης',
    ),
    'κατηυθυναν': (
      [
        ['pronunciar'],
      ],
      'κατευθύνω',
    ),
    'εξαπεσταλμεναι': (
      [
        ['enviado'],
      ],
      'ἐξαποστέλλω',
    ),
    'φαραθωμ': (
      [
        ['Paratã'],
      ],
      'Φαραθώμ',
    ),
    'φρααθων': (
      [
        ['Piratão'],
      ],
      'Φρααθών',
    ),
    'λανακ': (
      [
        ['Amaleque'],
      ],
      'Λανακ',
    ),
    'δανι': (
      [
        ['danita'],
      ],
      'Δᾱνί',
    ),
    'συλλημψη': (
      [
        ['conceber'],
      ],
      'συλλαμβάνω',
    ),
    'ναζιρ': (
      [
        ['nazireu'],
      ],
      'ναζίρ',
    ),
    'βιασωμεθα': (
      [
        ['insistir'],
      ],
      'βιάζομαι',
    ),
    'βιαση': (
      [
        ['insistir'],
      ],
      'βιάζω',
    ),
    'προσκατεστησαν': (
      [
        ['designar'],
      ],
      'προσκαθίστημι',
    ),
    'κατακαυσωμεν': (
      [
        ['queimar'],
      ],
      'κατακαίω',
    ),
    'εμπυρισωμεν': (
      [
        ['incendiar'],
      ],
      'ἐμπυρίζω',
    ),
    'απηγγελκα': (
      [
        ['anunciar'],
      ],
      'ἀπαγγέλλω',
    ),
    'παρενωχλησεν': (
      [
        ['importunar'],
      ],
      'παρενοχλέω',
    ),
    'δυναι': (
      [
        ['pôr-se'],
      ],
      'δύνω',
    ),
    'εφιλιασεν': (
      [
        ['amar'],
      ],
      'φιλέω',
    ),
    'συνωκησεν': (
      [
        ['viver com'],
      ],
      'συνοικέω',
    ),
    'νυμφαγωγω': (
      [
        ['companheiro'],
      ],
      'νυμφαγωγός',
    ),
    'ηθωωμαι': (
      [
        ['inocente'],
      ],
      'ἀθῳόω',
    ),
    'προτεθερισμενα': (
      [
        ['ceifado'],
      ],
      'προθερίζω',
    ),
    'κνημην': (
      [
        ['perna'],
      ],
      'κνήμη',
    ),
    'λεχι': (
      [
        ['Leí'],
      ],
      'Λεχί',
    ),
    'σιαγονοσ': (
      [
        ['queixada'],
      ],
      'σιαγών',
    ),
    'εκρεριμμενην': (
      [
        ['atirado'],
      ],
      'ἐκρίπτω',
    ),
    'εμπεσουμαι': (
      [
        ['cair'],
      ],
      'ἐμπίπτω',
    ),
    'ανεψυξεν': (
      [
        ['revigorar'],
      ],
      'ἀναψύχω',
    ),
    'σταθμοισ': (
      [
        ['umbral'],
      ],
      'σταθμός',
    ),
    'αλσωρηχ': (
      [
        ['Soreque'],
      ],
      'Ἀλσωρήχ',
    ),
    'σωρηχ': (
      [
        ['Soreque'],
      ],
      'Σωρήχ',
    ),
    // Lote LXX sem significado (90)
    'νευρεαισ': (
      [
        ['corda'],
      ],
      'νευρέα',
    ),
    'διεφθαρμεναισ': (
      [
        ['estragado'],
      ],
      'διαφθείρω',
    ),
    'διεφθαρμενασ': (
      [
        ['estragado'],
      ],
      'διαφθείρω',
    ),
    'νευρεασ': (
      [
        ['corda'],
      ],
      'νευρά',
    ),
    'αποσπασοι': (
      [
        ['romper'],
      ],
      'ἀποσπάω',
    ),
    'αποτιναγματοσ': (
      [
        ['estalo'],
      ],
      'ἀποτίναγμα',
    ),
    'ραμμα': (
      [
        ['fio'],
      ],
      'ῥάμμα',
    ),
    'διασματοσ': (
      [
        ['tecido'],
      ],
      'διάσμα',
    ),
    'εδιασατο': (
      [
        ['entretecer'],
      ],
      'διαφαίνω',
    ),
    'εκτασεωσ': (
      [
        ['estiramento'],
      ],
      'ἔκτασις',
    ),
    'διασμα': (
      [
        ['arrancado'],
      ],
      'δίασμα',
    ),
    'ναζιραιοσ': (
      [
        ['nazireu'],
      ],
      'ναζιραῖος',
    ),
    'κουρεα': (
      [
        ['barbeiro'],
      ],
      'κουρεύς',
    ),
    'επεδησαν': (
      [
        ['amarrar'],
      ],
      'ἐπιδέω',
    ),
    'χαλκειαισ': (
      [
        ['bronze'],
      ],
      'χαλκείαι',
    ),
    'εξερημουντα': (
      [
        ['devastar'],
      ],
      'ἐξερημόω',
    ),
    'επεστηρικται': (
      [
        ['apoiar'],
      ],
      'ἐπιστηρίζω',
    ),
    'εμπαιζομενον': (
      [
        ['zombar'],
      ],
      'ἐμπαίζω',
    ),
    'επεστηρισατο': (
      [
        ['apoiar-se'],
      ],
      'ἐπιστηρίζω',
    ),
    'ηρασω': (
      [
        ['chamar'],
      ],
      'ἐράω',
    ),
    'προσειπασ': (
      [
        ['falar'],
      ],
      'προσεῖπον',
    ),
    'εξωρκισασ': (
      [
        ['conjurar'],
      ],
      'ἐξορκίζω',
    ),
    'χωνευτη': (
      [
        ['fundidor'],
      ],
      'χωνευτής',
    ),
    'αγαθυνει': (
      [
        ['beneficiar'],
      ],
      'ἀγαθύνω',
    ),
    'εξιχνιασατε': (
      [
        ['rastrear'],
      ],
      'ἐξιχνιάζω',
    ),
    'εξεραυνησατε': (
      [
        ['sondar'],
      ],
      'ἐξεραυνάω',
    ),
    'εισηλθαμεν': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'ενεπεριεπατησαμεν': (
      [
        ['percorrer'],
      ],
      'ἐπεριπατέω',
    ),
    'απεχοντεσ': (
      [
        ['distante'],
      ],
      'ἀπέχω',
    ),
    'ανεζωσμενοι': (
      [
        ['cingido'],
      ],
      'ἀναζώννυμι',
    ),
    'εστηλωμενοι': (
      [
        ['posto'],
      ],
      'ἐστηλωμένος',
    ),
    'εστηλωμενοσ': (
      [
        ['posto'],
      ],
      'ἐστηλωμένος',
    ),
    'πανοικιαν': (
      [
        ['toda a família'],
      ],
      'πανοικία',
    ),
    'μεμακρυγκοτων': (
      [
        ['afastado'],
      ],
      'μακρύω',
    ),
    'κατοπισω': (
      [
        ['atrás'],
      ],
      'κατόπισω',
    ),
    'κατωδυνοι': (
      [
        ['amargurado'],
      ],
      'κατώδυνος',
    ),
    'ουλαμαισ': (
      [
        ['Ulaim'],
      ],
      'Οὐλαμαίς',
    ),
    'γηρσομ': (
      [
        ['Gersom'],
      ],
      'Γηρσώμ',
    ),
    'στρατευθητι': (
      [
        ['acampar'],
      ],
      'στρατεύομαι',
    ),
    'προβεβηκει': (
      [
        ['avançar'],
      ],
      'προβαίνω',
    ),
    'αγαθυνοντεσ': (
      [
        ['alegrar-se'],
      ],
      'ἀγαθύνω',
    ),
    'αγαθυνθεντων': (
      [
        ['alegrar-se'],
      ],
      'ἀγαθύνω',
    ),
    'εισεληλυθεναι': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'διαφωσαι': (
      [
        ['amanhecer'],
      ],
      'διαφάσκω',
    ),
    'ζεμα': (
      [
        ['vilania'],
      ],
      'ζέμα',
    ),
    'επελαβομην': (
      [
        ['tomar'],
      ],
      'ἐπιλαμβάνομαι',
    ),
    'εισπορευομενοισ': (
      [
        ['entrar'],
      ],
      'εἰσπορεύομαι',
    ),
    'εκκαθαριουμεν': (
      [
        ['purificar'],
      ],
      'ἐκκαθαρίζω',
    ),
    'βελιαλ': (
      [
        ['Belial'],
      ],
      'Βελιάλ',
    ),
    'διαμαρτανοντεσ': (
      [
        ['errar'],
      ],
      'διαμαρτάνω',
    ),
    'επισχωμεν': (
      [
        ['ficar'],
      ],
      'ἐπέχω',
    ),
    'εκκενωσωμεν': (
      [
        ['esvaziar'],
      ],
      'ἐκκενόω',
    ),
    'εκσπασωμεν': (
      [
        ['arrancar'],
      ],
      'ἐκσπάω',
    ),
    'επηρχετο': (
      [
        ['avançar'],
      ],
      'ἐπέρχομαι',
    ),
    'μααραγαβε': (
      [
        ['Maaragabe'],
      ],
      'Μααραγαβέ',
    ),
    'αφηπται': (
      [
        ['tocar'],
      ],
      'ἁφήπτω',
    ),
    'τετροπωται': (
      [
        ['derrotado'],
      ],
      'τρέπω',
    ),
    'συνταγη': (
      [
        ['sinal'],
      ],
      'συνταγή',
    ),
    'πυρσον': (
      [
        ['tocha'],
      ],
      'πυρσός',
    ),
    'τροπουται': (
      [
        ['derrotado'],
      ],
      'τροπόω',
    ),
    'πυρσοσ': (
      [
        ['chama'],
      ],
      'πυρσός',
    ),
    'κατεφθασεν': (
      [
        ['alcançar'],
      ],
      'καταφθάνω',
    ),
    'γεδαν': (
      [
        ['Gedã'],
      ],
      'Γεδάν',
    ),
    'γαδααμ': (
      [
        ['Gadaã'],
      ],
      'Γαδαάμ',
    ),
    'μεθλα': (
      [
        ['Metlá'],
      ],
      'Μεθλά',
    ),
    'αναβεβηκοσιν': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'αναβαντι': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'ειδυιαν': (
      [
        ['conhecer'],
      ],
      'εἴδω',
    ),
    'ηφανισται': (
      [
        ['destruído'],
      ],
      'ἀφανίζω',
    ),
    'διασεσωσμενη': (
      [
        ['sobrevivente'],
      ],
      'διασῴζω',
    ),
    'αναβαινουση': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'χορευσαι': (
      [
        ['dançar'],
      ],
      'χορεύω',
    ),
    'αδρυνθωσιν': (
      [
        ['crescer'],
      ],
      'ἁδρύνω',
    ),
    'απαντησαι': (
      [
        ['deixar'],
      ],
      'ἀπαντάω',
    ),
    'ηχησεν': (
      [
        ['clamar'],
      ],
      'ἠχέω',
    ),
    'πικραν': (
      [
        ['Amarga'],
      ],
      'Πικράν',
    ),
    'εφεστωτι': (
      [
        ['encarregado'],
      ],
      'ἐφίστημι',
    ),
    'αποστραφεισα': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'υδρευωνται': (
      [
        ['tirar água'],
      ],
      'ὑδρεύω',
    ),
    'εβουνισεν': (
      [
        ['servir'],
      ],
      'βουνίζω',
    ),
    'συλλεγετω': (
      [
        ['recolher'],
      ],
      'συλλέγω',
    ),
    'βεβουνισμενων': (
      [
        ['montão'],
      ],
      'βουνός',
    ),
    'ερραβδισεν': (
      [
        ['debulhar'],
      ],
      'ῥαβδίζω',
    ),
    'αγχιστευοντων': (
      [
        ['resgatador'],
      ],
      'ἀγχιστεύω',
    ),
    'αγχιστευετω': (
      [
        ['resgatar'],
      ],
      'ἀγχιστεύω',
    ),
    'κρυφιε': (
      [
        ['à parte'],
      ],
      'κρύφιον',
    ),
    'επιστρεφουση': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'αγχιστευε': (
      [
        ['resgatar'],
      ],
      'ἀγχιστεύω',
    ),
    'υπελυετο': (
      [
        ['descalçar'],
      ],
      'ὑπελύω',
    ),
    'υπελυσατο': (
      [
        ['descalçar'],
      ],
      'ὑπελύω',
    ),
    // Lote LXX sem significado (91)
    'τιθηνον': (
      [
        ['ama'],
      ],
      'τιθηνός',
    ),
    'σιφα': (
      [
        ['Sifá'],
      ],
      'Σιφά',
    ),
    'θοκε': (
      [
        ['Toque'],
      ],
      'Θωκέ',
    ),
    'αθυμιαν': (
      [
        ['amargura'],
      ],
      'ἀθυμία',
    ),
    'αδωναι': (
      [
        ['Adonai'],
      ],
      'Ἀδωναί',
    ),
    'ελωαι': (
      [
        ['Deus'],
      ],
      'ἑλωαί',
    ),
    'εκτετακα': (
      [
        ['derramar'],
      ],
      'ἐκτείνω',
    ),
    'απογαλακτισω': (
      [
        ['desmamar'],
      ],
      'ἀπογαλακτίζω',
    ),
    'απογαλακτισησ': (
      [
        ['desmamar'],
      ],
      'ἀπογαλακτίζω',
    ),
    'απογαλακτιση': (
      [
        ['desmamar'],
      ],
      'ἀπογαλακτίζω',
    ),
    'τριετιζοντι': (
      [
        ['de três anos'],
      ],
      'τριετίζω',
    ),
    'μεγαλορρημοσυνη': (
      [
        ['soberba'],
      ],
      'μεγαλορρημοσύνη',
    ),
    'ηψηθη': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'τριοδουσ': (
      [
        ['tridente'],
      ],
      'τριόδους',
    ),
    'κυθραν': (
      [
        ['panela'],
      ],
      'κύθρα',
    ),
    'οπτησαι': (
      [
        ['assar'],
      ],
      'ὀπτάω',
    ),
    'λεβητοσ': (
      [
        ['caldeirão'],
      ],
      'λέβης',
    ),
    'επισκευασθηναι': (
      [
        ['preparar'],
      ],
      'ἐπισκευάζω',
    ),
    'ιεμιναιοσ': (
      [
        ['benjamita'],
      ],
      'Ἰεμιναῖος',
    ),
    'περιεστηκοσιν': (
      [
        ['ao redor'],
      ],
      'περιίστημι',
    ),
    'οπισθιωσ': (
      [
        ['para trás'],
      ],
      'ὀπισθίως',
    ),
    'συνειληφυια': (
      [
        ['conceber'],
      ],
      'συλλαμβάνω',
    ),
    'βαρχαβωθ': (
      [
        ['Bar-Cabô'],
      ],
      'βαρχαβώθ',
    ),
    'απωκισται': (
      [
        ['partir'],
      ],
      'ἀποικίζω',
    ),
    'αβεννεζερ': (
      [
        ['Ebenezer'],
      ],
      'Ἀβεννεζέρ',
    ),
    'αζωτιοι': (
      [
        ['azotita'],
      ],
      'Ἀζώτιοι',
    ),
    'αζωτιουσ': (
      [
        ['azotita'],
      ],
      'Ἀζώτιοι',
    ),
    'αφηρημενα': (
      [
        ['arrancado'],
      ],
      'ἀφαιρέω',
    ),
    'αμαφεθ': (
      [
        ['palma'],
      ],
      'ἀμαφέθ',
    ),
    'μυεσ': (
      [
        ['rato'],
      ],
      'μῦς',
    ),
    'μετελθετω': (
      [
        ['passar'],
      ],
      'μετέρχομαι',
    ),
    'μυασ': (
      [
        ['rato'],
      ],
      'μῦς',
    ),
    'μυων': (
      [
        ['rato'],
      ],
      'μῦς',
    ),
    'θεματι': (
      [
        ['caixa'],
      ],
      'θέμα',
    ),
    'βερσεχθαν': (
      [
        ['Bersectã'],
      ],
      'βερσεχθάν',
    ),
    'εξαποστελειτε': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'απελασατε': (
      [
        ['despedir'],
      ],
      'ἀπελαύνω',
    ),
    'μεθισταντο': (
      [
        ['desviar-se'],
      ],
      'μεθίστημι',
    ),
    'εστερεωμενησ': (
      [
        ['fortificado'],
      ],
      'στερεόω',
    ),
    'ησμενισαν': (
      [
        ['alegrar-se'],
      ],
      'ἀσμενίζω',
    ),
    'απεστροφασιν': (
      [
        ['devolver'],
      ],
      'ἀποστρέφω',
    ),
    'αναγαγετε': (
      [
        ['trazer'],
      ],
      'ἀνάγω',
    ),
    'αθροισατε': (
      [
        ['ajuntar'],
      ],
      'ἀθροίζω',
    ),
    'γαλαθηνον': (
      [
        ['de leite'],
      ],
      'γαλαθηνός',
    ),
    'βαιθχορ': (
      [
        ['Bete-Cor'],
      ],
      'Βαιθχώρ',
    ),
    'αζοβ': (
      [
        ['Azobe'],
      ],
      'Ἀζώβ',
    ),
    'εξουθενηκασιν': (
      [
        ['desprezar'],
      ],
      'ἐξουθενέω',
    ),
    'εξουδενωκασιν': (
      [
        ['desprezar'],
      ],
      'ἐξουδενόω',
    ),
    'μαγειρισσασ': (
      [
        ['cozinheira'],
      ],
      'μαγειρίσσα',
    ),
    'εασακεμ': (
      [
        ['Xaalim'],
      ],
      'Ἐασακέμ',
    ),
    'εξεληλυθοτα': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'τριταιων': (
      [
        ['terceiro dia'],
      ],
      'τριταῖος',
    ),
    'κωλεαν': (
      [
        ['pernil'],
      ],
      'κωλέα',
    ),
    'εδαψιλευσατο': (
      [
        ['preocupar'],
      ],
      'δαψιλεύομαι',
    ),
    'αιγιδια': (
      [
        ['cabrinha'],
      ],
      'αἰγίδιον',
    ),
    'απαντησεισ': (
      [
        ['encontro'],
      ],
      'ἀπάντησις',
    ),
    'ναβλα': (
      [
        ['saltério'],
      ],
      'νάβλα',
    ),
    'διαλειψεισ': (
      [
        ['esperar'],
      ],
      'διαλείπω',
    ),
    'αβιεζεκ': (
      [
        ['Abiezér'],
      ],
      'Ἀβιεζέκ',
    ),
    'διαθερμαναντοσ': (
      [
        ['aquecer'],
      ],
      'διαθερμαίνω',
    ),
    'εγκαινισωμεν': (
      [
        ['renovar'],
      ],
      'ἐγκαινίζω',
    ),
    'κατεδυναστευσασ': (
      [
        ['oprimir'],
      ],
      'καταδυναστεύω',
    ),
    'εθλασασ': (
      [
        ['ferir'],
      ],
      'θλίβω',
    ),
    'εξελουνται': (
      [
        ['livrar-se'],
      ],
      'ἐξαιρέω',
    ),
    'βοθροισ': (
      [
        ['cova'],
      ],
      'βόθρος',
    ),
    'διεταξω': (
      [
        ['ordenar'],
      ],
      'διατάσσω',
    ),
    'ενεκρατευσαμην': (
      [
        ['conter-se'],
      ],
      'ἐγκρατεύομαι',
    ),
    'σωγαλ': (
      [
        ['Sogal'],
      ],
      'Σωγάλ',
    ),
    'εισκυπτουσαν': (
      [
        ['inclinar'],
      ],
      'εἰσκύπτω',
    ),
    'ροαν': (
      [
        ['romãzeira'],
      ],
      'ῥόα',
    ),
    'μαγδων': (
      [
        ['Magdom'],
      ],
      'Μαγδών',
    ),
    'ιωχαβηδ': (
      [
        ['Icabode'],
      ],
      'Ἰωχαβήδ',
    ),
    'βαζεσ': (
      [
        ['Bozez'],
      ],
      'Βαζές',
    ),
    'τρωγλων': (
      [
        ['caverna'],
      ],
      'τρωγλή',
    ),
    'πετροβολοισ': (
      [
        ['funda'],
      ],
      'πετροβόλος',
    ),
    'κοχλαξιν': (
      [
        ['seixo'],
      ],
      'κόχλαξ',
    ),
    'διεσπαρμενοσ': (
      [
        ['espalhado'],
      ],
      'διασπείρω',
    ),
    'ιααρ': (
      [
        ['bosque'],
      ],
      'ἰααρ',
    ),
    'μελισσωνοσ': (
      [
        ['mel'],
      ],
      'μελισσῶνος',
    ),
    'μελισσωνα': (
      [
        ['favo de mel'],
      ],
      'μελισσών',
    ),
    'απηλλαχεν': (
      [
        ['livrar'],
      ],
      'ἀπαλλάσσω',
    ),
    'γεθθεμ': (
      [
        ['Gilgal'],
      ],
      'Γεθθέμ',
    ),
    'υπολιπωμεν': (
      [
        ['deixar'],
      ],
      'ὑπολείπω',
    ),
    'προσελθωμεν': (
      [
        ['aproximar-se'],
      ],
      'προσέρχομαι',
    ),
    'κατακληρωσηται': (
      [
        ['sortear'],
      ],
      'κατακληρόω',
    ),
    'βαιθεωρ': (
      [
        ['Bete-Or'],
      ],
      'Βαιθεώρ',
    ),
    'μεροβ': (
      [
        ['Merabe'],
      ],
      'Μερόβ',
    ),
    'αναθεματιεισ': (
      [
        ['consagrar à destruição'],
      ],
      'ἀναθεματίζω',
    ),
    // Lote LXX sem significado (92)
    'κιναιον': (
      [
        ['queneu'],
      ],
      'Κιναῖος',
    ),
    'παρακεκλημαι': (
      [
        ['arrepender-se'],
      ],
      'παρακαλέω',
    ),
    'ανεστακεν': (
      [
        ['erguer'],
      ],
      'ἀνίστημι',
    ),
    'θελητον': (
      [
        ['agradável'],
      ],
      'θελητός',
    ),
    'ητεκνωσεν': (
      [
        ['deixar sem filhos'],
      ],
      'ἀτεκνόω',
    ),
    'ατεκνωθησεται': (
      [
        ['ficar sem filhos'],
      ],
      'ἀτεκνόω',
    ),
    'κατακλιθωμεν': (
      [
        ['sentar-se'],
      ],
      'κατακλίνω',
    ),
    'εισαγαγετε': (
      [
        ['trazer'],
      ],
      'εἰσάγω',
    ),
    'βηθλεεμιτην': (
      [
        ['belemita'],
      ],
      'Βηθλεεμίτης',
    ),
    'παριστασθω': (
      [
        ['ficar'],
      ],
      'παρίστημι',
    ),
    'εφερμεμ': (
      [
        ['Efes-Damim'],
      ],
      'Ἐφερμεμ',
    ),
    'ενδεδυκωσ': (
      [
        ['vestir'],
      ],
      'ἐνδύω',
    ),
    'κνημιδεσ': (
      [
        ['greva'],
      ],
      'κνημίς',
    ),
    'μεσακλον': (
      [
        ['lançadeira'],
      ],
      'μέσακλον',
    ),
    'εκλεξασθε': (
      [
        ['escolher'],
      ],
      'ἐκλέγω',
    ),
    'μονομαχησομεν': (
      [
        ['duelar'],
      ],
      'μονομαχέω',
    ),
    'αρκου': (
      [
        ['urso'],
      ],
      'ἄρκτος',
    ),
    'μανδυου': (
      [
        ['manto'],
      ],
      'μάνδυς',
    ),
    'περιπατησασ': (
      [
        ['andar'],
      ],
      'περιπατέω',
    ),
    'συλλογην': (
      [
        ['alforje'],
      ],
      'συλλογή',
    ),
    'χειρω': (
      [
        ['pior'],
      ],
      'χείρ',
    ),
    'εσφενδονησεν': (
      [
        ['atirar com funda'],
      ],
      'σφενδονάω',
    ),
    'διεδυ': (
      [
        ['atravessar'],
      ],
      'διαδύω',
    ),
    'ηρειτο': (
      [
        ['amar'],
      ],
      'αἱρέω',
    ),
    'σεφι': (
      [
        ['Sefi'],
      ],
      'Σεφί',
    ),
    'εμπεπλησται': (
      [
        ['cumprido'],
      ],
      'ἐμπίπλημι',
    ),
    'παραιτουμενοσ': (
      [
        ['desculpar-se'],
      ],
      'παραιτέομαι',
    ),
    'παρητησατο': (
      [
        ['desculpar-se'],
      ],
      'παραίτεομαι',
    ),
    'τρισσευσεισ': (
      [
        ['três vezes'],
      ],
      'τρισσεύω',
    ),
    'τρισσευσω': (
      [
        ['três vezes'],
      ],
      'τρισσεύω',
    ),
    'σχιζαισ': (
      [
        ['flecha'],
      ],
      'σχίζα',
    ),
    'αματταρι': (
      [
        ['alvo'],
      ],
      'ἀμάτταρι',
    ),
    'σχιζαν': (
      [
        ['seta'],
      ],
      'σχίζα',
    ),
    'ηκοντιζε': (
      [
        ['atirar'],
      ],
      'ἀκοντίζω',
    ),
    'σχιζη': (
      [
        ['seta'],
      ],
      'σχίζα',
    ),
    'σχιζησ': (
      [
        ['seta'],
      ],
      'σχίζα',
    ),
    'ηκοντιζεν': (
      [
        ['atirar'],
      ],
      'ἀκοντίζω',
    ),
    'ομωμοκαμεν': (
      [
        ['jurar'],
      ],
      'ὄμνυμι',
    ),
    'αφηρημενοι': (
      [
        ['retirado'],
      ],
      'ἀφαιρέω',
    ),
    'νεεσσαραν': (
      [
        ['detido'],
      ],
      'νεεσσαράν',
    ),
    'νεμων': (
      [
        ['pastor'],
      ],
      'νέμω',
    ),
    'ενειλημενη': (
      [
        ['enrolado'],
      ],
      'εἰλέω',
    ),
    'προσεποιησατο': (
      [
        ['fingir'],
      ],
      'προσποιέομαι',
    ),
    'σιελα': (
      [
        ['saliva'],
      ],
      'σίελον',
    ),
    'επιλημπτον': (
      [
        ['endemoniado'],
      ],
      'ἐπίλημπτος',
    ),
    'εισηγαγετε': (
      [
        ['trazer'],
      ],
      'εἰσάγω',
    ),
    'επιλημπτων': (
      [
        ['louco'],
      ],
      'ἐπίλημπτος',
    ),
    'εισαγειοχατε': (
      [
        ['trazer'],
      ],
      'εἰσάγω',
    ),
    'επιλημπτευεσθαι': (
      [
        ['fingir-se louco'],
      ],
      'ἐπιλημπτεύομαι',
    ),
    'γινεσθωσαν': (
      [
        ['ficar'],
      ],
      'γιγνέσθαι',
    ),
    'σαριχ': (
      [
        ['Saricol'],
      ],
      'Σαρίχ',
    ),
    'συγκεισθε': (
      [
        ['conspirar'],
      ],
      'σύγκειμαι',
    ),
    'συνεθου': (
      [
        ['conspirar'],
      ],
      'συνηθίζω',
    ),
    'παραγγελματοσ': (
      [
        ['comando'],
      ],
      'παράγγελμα',
    ),
    'εφεστηκοσιν': (
      [
        ['assistente'],
      ],
      'ἐφίστημι',
    ),
    'ηιδειν': (
      [
        ['saber'],
      ],
      'εἴδω',
    ),
    'μασερεμ': (
      [
        ['Maserém'],
      ],
      'Μασερέμ',
    ),
    'πανουργευσηται': (
      [
        ['agir com astúcia'],
      ],
      'πανουργεύομαι',
    ),
    'σαδαιεμ': (
      [
        ['Sadaiém'],
      ],
      'Σαδαιέμ',
    ),
    'ανασταντασ': (
      [
        ['levantar-se'],
      ],
      'ἀνίστημι',
    ),
    'απεκταγκα': (
      [
        ['matar'],
      ],
      'ἀποκτείνω',
    ),
    'καταδιωκεισ': (
      [
        ['perseguir'],
      ],
      'καταδιώκω',
    ),
    'ψυλλου': (
      [
        ['pulga'],
      ],
      'ψύλλος',
    ),
    'ανταπεδωκασ': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'ανταπεδωκα': (
      [
        ['retribuir'],
      ],
      'ἀνταποδίδωμι',
    ),
    'ανταποτεισει': (
      [
        ['recompensar'],
      ],
      'ἀνταποτίνω',
    ),
    'αναχωρουντεσ': (
      [
        ['desertar'],
      ],
      'ἀναχωρέω',
    ),
    'αλφιτου': (
      [
        ['farinha'],
      ],
      'ἄλφιτον',
    ),
    'σταφιδοσ': (
      [
        ['uva passa'],
      ],
      'σταφίς',
    ),
    'ρομμα': (
      [
        ['Romá'],
      ],
      'Ῥομμά',
    ),
    'σκεπαζεται': (
      [
        ['esconder-se'],
      ],
      'σκεπάζω',
    ),
    'εμπεπηγοσ': (
      [
        ['fincado'],
      ],
      'ἐμπεπηγός',
    ),
    'δευτερωσω': (
      [
        ['repetir'],
      ],
      'δευτερόω',
    ),
    'υπνουντεσ': (
      [
        ['dormir'],
      ],
      'ὑπνόω',
    ),
    'θανατωσεωσ': (
      [
        ['morte'],
      ],
      'θανάτωσις',
    ),
    'φακοσ': (
      [
        ['odre'],
      ],
      'φακός',
    ),
    'οσφρανθειη': (
      [
        ['aceitar'],
      ],
      'ὀσφραίνομαι',
    ),
    'προστεθησομαι': (
      [
        ['entregar'],
      ],
      'προσττίθημι',
    ),
    'αμμαχ': (
      [
        ['Amaque'],
      ],
      'Ἀμμᾱ́χ',
    ),
    'επετιθεντο': (
      [
        ['atacar'],
      ],
      'ἐπιτίθημι',
    ),
    'γελαμψουρ': (
      [
        ['Gesur'],
      ],
      'Γελαμψούρ',
    ),
    'ιεσμεγα': (
      [
        ['Jezmeja'],
      ],
      'Ἰεσμέγᾶ',
    ),
    'ησχυνται': (
      [
        ['envergonhar-se'],
      ],
      'αἰσχύνομαι',
    ),
    'εξελευσει': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'αρχισωματοφυλακα': (
      [
        ['guarda-costas-mor'],
      ],
      'ἀρχισωματοφύλαξ',
    ),
    'σωμαν': (
      [
        ['Suném'],
      ],
      'Σωμάν',
    ),
    'ορθιον': (
      [
        ['ereto'],
      ],
      'ὄρθιος',
    ),
    'αναβεβλημενοσ': (
      [
        ['vestido'],
      ],
      'ἀναβάλλω',
    ),
    // Lote LXX sem significado (93)
    'εμπεπυρισται': (
      [
        ['queimar'],
      ],
      'ἐμπυρίζω',
    ),
    'ηνωχληθην': (
      [
        ['adoecer'],
      ],
      'ἐνοχλέω',
    ),
    'τριταιοσ': (
      [
        ['terceiro dia'],
      ],
      'τριταῖος',
    ),
    'χολθι': (
      [
        ['Colite'],
      ],
      'Χολθί',
    ),
    'χελουβ': (
      [
        ['Calebe'],
      ],
      'Χελούβ',
    ),
    'διακεχυμενοι': (
      [
        ['espalhado'],
      ],
      'διαχέω',
    ),
    'επιβεβηκοτα': (
      [
        ['montado'],
      ],
      'ἐπιβαίνω',
    ),
    'εκλυθεντασ': (
      [
        ['enfraquecer'],
      ],
      'ἐκλύω',
    ),
    'απαγεσθωσαν': (
      [
        ['partir'],
      ],
      'ἀπάγω',
    ),
    'αποστρεφετωσαν': (
      [
        ['voltar'],
      ],
      'ἀποστρέφω',
    ),
    'επερχομενον': (
      [
        ['vir'],
      ],
      'ἐπέρχομαι',
    ),
    'ιεθθορ': (
      [
        ['Jetor'],
      ],
      'Ἰεθθώρ',
    ),
    'αμμαδι': (
      [
        ['Amadi'],
      ],
      'Ἀμμαδί',
    ),
    'σαφι': (
      [
        ['Safi'],
      ],
      'Σαφί',
    ),
    'εσθιε': (
      [
        ['Estemoa'],
      ],
      'Ἐσθίε',
    ),
    'κιναν': (
      [
        ['Quenaze'],
      ],
      'Κιναίν',
    ),
    'σαφεκ': (
      [
        ['Safec'],
      ],
      'Σαφέκ',
    ),
    'θιμαθ': (
      [
        ['Timá'],
      ],
      'Θιμάθ',
    ),
    'ιεραμηλι': (
      [
        ['jerameelita'],
      ],
      'Ἰεραμηλί',
    ),
    'νοο': (
      [
        ['Noá'],
      ],
      'Νοό',
    ),
    'ακοντισται': (
      [
        ['arqueiro'],
      ],
      'ἀκοντιστής',
    ),
    'υποχονδρια': (
      [
        ['entranha'],
      ],
      'ὑποχόνδριον',
    ),
    'αποκεντησον': (
      [
        ['trespassar'],
      ],
      'ἀποκεντέω',
    ),
    'αποκεντησωσιν': (
      [
        ['trespassar'],
      ],
      'ἀποκεντέω',
    ),
    'ασταρτειον': (
      [
        ['Astarteion'],
      ],
      'Ἀσταρτεῖον',
    ),
    'ιππαρχαι': (
      [
        ['cavalaria'],
      ],
      'ἱππαρχία',
    ),
    'στηλωσον': (
      [
        ['inscrever'],
      ],
      'στηλόω',
    ),
    'διακεχωρισμενοι': (
      [
        ['separado'],
      ],
      'διαχωρίζω',
    ),
    'θασιρι': (
      [
        ['Tasri'],
      ],
      'Θασιρί',
    ),
    'συναντωσιν': (
      [
        ['encontrar-se'],
      ],
      'συναντάω',
    ),
    'αβεννερ': (
      [
        ['Abner'],
      ],
      'Ἀβεννέρ',
    ),
    'κατασχε': (
      [
        ['pegar'],
      ],
      'κατέχω',
    ),
    'υφιστατο': (
      [
        ['parar'],
      ],
      'ὑφίστημι',
    ),
    'εννεακαιδεκα': (
      [
        ['dezenove'],
      ],
      'ἐννεακαίδεκα',
    ),
    'ιεζραηλιτιδοσ': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλῖτις',
    ),
    'δαλουια': (
      [
        ['Daluyá'],
      ],
      'Δαλουιά',
    ),
    'καρμηλιασ': (
      [
        ['carmelita'],
      ],
      'Καρμηλίας',
    ),
    'γεσιρ': (
      [
        ['Gesur'],
      ],
      'Γεσίρ',
    ),
    'φεγγιθ': (
      [
        ['Feggite'],
      ],
      'Φεγγίθ',
    ),
    'σαβατια': (
      [
        ['Sabatias'],
      ],
      'Σαβατία',
    ),
    'αιγλα': (
      [
        ['Egla'],
      ],
      'Αἰγλᾶ',
    ),
    'ιαλ': (
      [
        ['Aiá'],
      ],
      'Ἰαλ',
    ),
    'ηυτομολησα': (
      [
        ['desertar'],
      ],
      'αὐτομολέω',
    ),
    'θαιλαμ': (
      [
        ['Tailã'],
      ],
      'Θαϊλάμ',
    ),
    'βαρακιμ': (
      [
        ['Baraquim'],
      ],
      'Βαρακίμ',
    ),
    'απεσταλκει': (
      [
        ['enviar'],
      ],
      'ἀποστέλλω',
    ),
    'απεληλυθει': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'εξαπεσταλκασ': (
      [
        ['enviar'],
      ],
      'ἐξαποστέλλω',
    ),
    'απεληλυθεν': (
      [
        ['partir'],
      ],
      'ἀπέρχομαι',
    ),
    'σειραμ': (
      [
        ['Seira'],
      ],
      'Σεϊράμ',
    ),
    'καταντησατωσαν': (
      [
        ['cair'],
      ],
      'καταντάω',
    ),
    'διεπαρετηρουντο': (
      [
        ['vigiar'],
      ],
      'διεπαρετηρέω',
    ),
    'εχωλανθη': (
      [
        ['mancar'],
      ],
      'χωλαίνω',
    ),
    'διελαθον': (
      [
        ['passar'],
      ],
      'διελαύνω',
    ),
    'εισελευσει': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'παραξιφιδι': (
      [
        ['canal'],
      ],
      'παραξίδιον',
    ),
    'εβεαρ': (
      [
        ['Eber'],
      ],
      'Ἐβεάρ',
    ),
    'ελισουσ': (
      [
        ['Elious'],
      ],
      'Ἐλισοῦς',
    ),
    'ιεφιεσ': (
      [
        ['Jefias'],
      ],
      'Ἰεφιές',
    ),
    'ελιδαε': (
      [
        ['Elidaé'],
      ],
      'Ἐλιδαέ',
    ),
    'σαμαε': (
      [
        ['Samaé'],
      ],
      'Σαμαέ',
    ),
    'ιεσσιβαθ': (
      [
        ['Jesibate'],
      ],
      'Ἰεσσιβάθ',
    ),
    'γαλαμααν': (
      [
        ['Galamaã'],
      ],
      'Γαλαμαάν',
    ),
    'ιεβααρ': (
      [
        ['Iebaar'],
      ],
      'Ἰεβαάρ',
    ),
    'θεησουσ': (
      [
        ['Teesú'],
      ],
      'Θεησοῦς',
    ),
    'ελφαλατ': (
      [
        ['Elphalate'],
      ],
      'Ἐλφαλατ',
    ),
    'ναγεδ': (
      [
        ['Nagede'],
      ],
      'Ναγέδ',
    ),
    'ιαναθα': (
      [
        ['Natã'],
      ],
      'Ἰαναθά',
    ),
    'λεασαμυσ': (
      [
        ['Leasamim'],
      ],
      'Λεασαμύς',
    ),
    'παρεσει': (
      [
        ['vir'],
      ],
      'παρέρχομαι',
    ),
    'καταβησει': (
      [
        ['descer'],
      ],
      'καταβαίνω',
    ),
    'νωδαβ': (
      [
        ['Nodebe'],
      ],
      'Νωδάβ',
    ),
    'εξαλλον': (
      [
        ['extraordinário'],
      ],
      'ἔξαλλος',
    ),
    'ανακρουομενον': (
      [
        ['tocar'],
      ],
      'ἀνακρούομαι',
    ),
    'κολλυριδα': (
      [
        ['bolo'],
      ],
      'κολλυρίς',
    ),
    'εσχαριτην': (
      [
        ['bolo de frigideira'],
      ],
      'ἐσχαρίτης',
    ),
    'κατεσμικρυνθη': (
      [
        ['humilhar-se'],
      ],
      'κατασμικρύνω',
    ),
    'κοιμισασ': (
      [
        ['fez deitar'],
      ],
      'κοιμίζω',
    ),
    'μασβακ': (
      [
        ['Masbaque'],
      ],
      'Μασβάκ',
    ),
    'ιεδδουραν': (
      [
        ['Jedurã'],
      ],
      'Ἰεδδουράν',
    ),
    'υπομνηματων': (
      [
        ['anais'],
      ],
      'ὑπόμνημα',
    ),
    'χελεθθι': (
      [
        ['peleteu'],
      ],
      'Χελεθθί',
    ),
    'φελεττι': (
      [
        ['peleteu'],
      ],
      'Φελεττί',
    ),
    'αυλαρχαι': (
      [
        ['chefe'],
      ],
      'αὐλάρχης',
    ),
    'υπολελειμμενοσ': (
      [
        ['sobrevivente'],
      ],
      'ὑπολείπω',
    ),
    'κατασκοπησωσιν': (
      [
        ['espiar'],
      ],
      'κατασκοπέω',
    ),
    'μανδυασ': (
      [
        ['túnica'],
      ],
      'μανδύας',
    ),
    'βαιθροωβ': (
      [
        ['Bete-Reobe'],
      ],
      'Βαιθροώβ',
    ),
    'χαλαμακ': (
      [
        ['Calamaque'],
      ],
      'Χαλαμάκ',
    ),
    'ηυτομολησαν': (
      [
        ['desertar'],
      ],
      'αὐτομολέω',
    ),
    // Lote LXX sem significado (94)
    'αρσισ': (
      [
        ['porção'],
      ],
      'ἄρσις',
    ),
    'εφαυλισασ': (
      [
        ['desprezar'],
      ],
      'φαυλίζω',
    ),
    'ψιθυριζουσιν': (
      [
        ['cochichar'],
      ],
      'ψιθυρίζω',
    ),
    'ιδεδι': (
      [
        ['Jedidias'],
      ],
      'Ἰδεδί',
    ),
    'κατελαβομην': (
      [
        ['tomar'],
      ],
      'καταλαμβάνω',
    ),
    'προκαταλαβωμαι': (
      [
        ['tomar'],
      ],
      'προκαταλαμβάνομαι',
    ),
    'πριονι': (
      [
        ['serra'],
      ],
      'πρίων',
    ),
    'αρρωστειν': (
      [
        ['adoecer'],
      ],
      'ἀρρωστέω',
    ),
    'μαλακισθητι': (
      [
        ['fingir'],
      ],
      'μαλακίζω',
    ),
    'κολλυρισατω': (
      [
        ['preparar bolos'],
      ],
      'κολλυρίζω',
    ),
    'εκολλυρισεν': (
      [
        ['preparar'],
      ],
      'κολλυρίζω',
    ),
    'κατεκενωσεν': (
      [
        ['esvaziar'],
      ],
      'κατεκκενόω',
    ),
    'ενεδιδυσκοντο': (
      [
        ['vestir-se'],
      ],
      'ἐνδιδύσκω',
    ),
    'διετηριδα': (
      [
        ['desolada'],
      ],
      'διετηρίς',
    ),
    'βελασωρ': (
      [
        ['Baal-Hazor'],
      ],
      'Βελασώρ',
    ),
    'ωρωνην': (
      [
        ['Horonaim'],
      ],
      'Ὠρωνήν',
    ),
    'μαχαδ': (
      [
        ['Maacá'],
      ],
      'Μαχάδ',
    ),
    'καταφερομενον': (
      [
        ['descer'],
      ],
      'καταφέρω',
    ),
    'παραγινομενοισ': (
      [
        ['vir'],
      ],
      'παραγίνομαι',
    ),
    'ιδιοποιειτο': (
      [
        ['conquistar'],
      ],
      'ἰδιοποιέω',
    ),
    'γελμωναιον': (
      [
        ['gelmonita'],
      ],
      'Γελμωναῖος',
    ),
    'ταχυνη': (
      [
        ['apressar'],
      ],
      'ταχύνω',
    ),
    'εξωση': (
      [
        ['impelir'],
      ],
      'ἐξωθέω',
    ),
    'φελετθι': (
      [
        ['peleteu'],
      ],
      'Φελετθί',
    ),
    'μετωκηκασ': (
      [
        ['mudar'],
      ],
      'μετοικίζω',
    ),
    'μεταναστησεισ': (
      [
        ['mudar de lugar'],
      ],
      'μεταναστήω',
    ),
    'εξελευσισ': (
      [
        ['partida'],
      ],
      'ἐξέλευσις',
    ),
    'γεθθαιοσ': (
      [
        ['gateu'],
      ],
      'Γεθθαῖος',
    ),
    'βαιθαρ': (
      [
        ['Betar'],
      ],
      'Βαιθάρ',
    ),
    'επιστρεφεισ': (
      [
        ['voltar'],
      ],
      'ἐπιστρέφω',
    ),
    'επικεκαλυμμενοσ': (
      [
        ['coberto'],
      ],
      'ἐπικαλύπτω',
    ),
    'διερρηχωσ': (
      [
        ['rasgar'],
      ],
      'διαρρήγνυμι',
    ),
    'διεληλυθασιν': (
      [
        ['passar'],
      ],
      'διέρχομαι',
    ),
    'διεληλυθεν': (
      [
        ['passar'],
      ],
      'διέρχομαι',
    ),
    'αρτιωσ': (
      [
        ['agora'],
      ],
      'ἀρτίως',
    ),
    'σταφιδεσ': (
      [
        ['uva passa'],
      ],
      'σταφίς',
    ),
    'διαβησομαι': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'καταρασθω': (
      [
        ['amaldiçoar'],
      ],
      'καταράομαι',
    ),
    'χοι': (
      [
        ['pó'],
      ],
      'χοῦς',
    ),
    'απηλθεσ': (
      [
        ['ir'],
      ],
      'ἀπέρχομαι',
    ),
    'εκλελυμενοσ': (
      [
        ['exausto'],
      ],
      'ἐκλύω',
    ),
    'καταπικροι': (
      [
        ['feroz'],
      ],
      'κατάπικρος',
    ),
    'αραφωθ': (
      [
        ['Arafote'],
      ],
      'Ἀραφώθ',
    ),
    'ουεσβι': (
      [
        ['Sobí'],
      ],
      'Οὐεσβί',
    ),
    'λωδαβαρ': (
      [
        ['Lodebar'],
      ],
      'Λωδαβάρ',
    ),
    'αμφιταπουσ': (
      [
        ['leito'],
      ],
      'ἀμφιτάπους',
    ),
    'σαφφωθ': (
      [
        ['Safote'],
      ],
      'Σαφφώθ',
    ),
    'πεινων': (
      [
        ['faminto'],
      ],
      'πεινάω',
    ),
    'δασοσ': (
      [
        ['bosque'],
      ],
      'δάσος',
    ),
    'κεχαρ': (
      [
        ['planície'],
      ],
      'Κεχάρ',
    ),
    'ευαγγελιαν': (
      [
        ['boas novas'],
      ],
      'εὐαγγελία',
    ),
    'στηλωθητι': (
      [
        ['ficar'],
      ],
      'στηλόω',
    ),
    'εξαιρουμενων': (
      [
        ['salvar'],
      ],
      'ἐξαιρέω',
    ),
    'κωφευετε': (
      [
        ['insensível'],
      ],
      'κωφεύω',
    ),
    'διαλογισασθω': (
      [
        ['considerar'],
      ],
      'διαλογίζομαι',
    ),
    'ωνυχισατο': (
      [
        ['aparar'],
      ],
      'ὀνυχίζω',
    ),
    'μυστακα': (
      [
        ['barba'],
      ],
      'μύσταξ',
    ),
    'παρελογισατο': (
      [
        ['enganar'],
      ],
      'παραλογίζομαι',
    ),
    'επισαξον': (
      [
        ['ensilhar'],
      ],
      'ἐπισάσσω',
    ),
    'επιβω': (
      [
        ['montar'],
      ],
      'ἐπιβαίνω',
    ),
    'μεθωδευσεν': (
      [
        ['enganar'],
      ],
      'μεθοδεύω',
    ),
    'διαβητω': (
      [
        ['atravessar'],
      ],
      'διαβαίνω',
    ),
    'διεβιβασαν': (
      [
        ['atravessar'],
      ],
      'διαβιβάζω',
    ),
    'εζευγμενην': (
      [
        ['cingido'],
      ],
      'ζεύγνυμι',
    ),
    'κολεω': (
      [
        ['bainha'],
      ],
      'κολεός',
    ),
    'πεφυρμενοσ': (
      [
        ['ensopado'],
      ],
      'πεφυρμένος',
    ),
    'ενοουσαν': (
      [
        ['planejar'],
      ],
      'ἐνοέω',
    ),
    'στηριγματων': (
      [
        ['fortaleza'],
      ],
      'στήριγμα',
    ),
    'καταποντιζεισ': (
      [
        ['devorar'],
      ],
      'καταποντίζω',
    ),
    'αχιλουθ': (
      [
        ['Aqilude'],
      ],
      'Ἀχιλοῦθ',
    ),
    'αφανισωμεν': (
      [
        ['exterminar'],
      ],
      'ἀφανίζω',
    ),
    'εξηλιασωμεν': (
      [
        ['enforcar'],
      ],
      'ἐξηλιάζω',
    ),
    'μιχολ': (
      [
        ['Micol'],
      ],
      'Μιχόλ',
    ),
    'μοουλαθι': (
      [
        ['Moolatita'],
      ],
      'Μοουλαθί',
    ),
    'απογονων': (
      [
        ['descendente'],
      ],
      'ἀπόγονος',
    ),
    'εξηλιασμενων': (
      [
        ['enforcado'],
      ],
      'ἐξηλιάζω',
    ),
    'ιεσβι': (
      [
        ['Jesbi'],
      ],
      'Ἰεσβί',
    ),
    'σεβοχα': (
      [
        ['Sebocá'],
      ],
      'Σεβοχά',
    ),
    'αστατωθι': (
      [
        ['Astarote'],
      ],
      'Ἀστατωθί',
    ),
    'σεφ': (
      [
        ['Sefe'],
      ],
      'Σέφ',
    ),
    'γοβ': (
      [
        ['Gob'],
      ],
      'Γόβ',
    ),
    'αριωργιμ': (
      [
        ['Ariorgim'],
      ],
      'Ἀριωργίμ',
    ),
    'αντιον': (
      [
        ['lançadeira'],
      ],
      'ἀντίον',
    ),
    'επιτιμησει': (
      [
        ['repreender'],
      ],
      'ἐπιτιμάω',
    ),
    'ιστων': (
      [
        ['sobre alturas'],
      ],
      'ἱστῶν',
    ),
    'ελεανα': (
      [
        ['moer'],
      ],
      'ἐλέανα',
    ),
    'συγκλεισμων': (
      [
        ['refúgio'],
      ],
      'συγκλεισμός',
    ),
    'υψωσεισ': (
      [
        ['exaltar'],
      ],
      'ὑψόω',
    ),
    'ασωναιοσ': (
      [
        ['eznita'],
      ],
      'Ἀσωναῖος',
    ),
    // Lote LXX sem significado (95)
    'σουσιτου': (
      [
        ['Aohita'],
      ],
      'Σουσίτου',
    ),
    'σερραν': (
      [
        ['Serã'],
      ],
      'Σερράν',
    ),
    'αρουχαιοσ': (
      [
        ['harodita'],
      ],
      'Ἀρουχαῖος',
    ),
    'εστηλωθη': (
      [
        ['postar-se'],
      ],
      'στηλόω',
    ),
    'κασων': (
      [
        ['Adulão'],
      ],
      'Κασών',
    ),
    'ραφαιμ': (
      [
        ['Refains'],
      ],
      'Ραφαϊμ',
    ),
    'καβεσεηλ': (
      [
        ['Cabseel'],
      ],
      'Καβεσεήλ',
    ),
    'δουδι': (
      [
        ['Dudi'],
      ],
      'Δουδί',
    ),
    'αρουδαιοσ': (
      [
        ['harodita'],
      ],
      'Ἀρουδαῖος',
    ),
    'ελικα': (
      [
        ['Eliá'],
      ],
      'Ἐλικά',
    ),
    'αρωδαιοσ': (
      [
        ['harodita'],
      ],
      'Ἀρωδαῖος',
    ),
    'ελλησ': (
      [
        ['Heles'],
      ],
      'Ἑλλῆς',
    ),
    'φελωθι': (
      [
        ['peletita'],
      ],
      'Φελωθί',
    ),
    'εκκασ': (
      [
        ['Iqués'],
      ],
      'Ἐκκάς',
    ),
    'ασωθιτου': (
      [
        ['anapotita'],
      ],
      'Ἀσωθίτου',
    ),
    'αωιτησ': (
      [
        ['ahoíta'],
      ],
      'Ἀωίτης',
    ),
    'μοορε': (
      [
        ['More'],
      ],
      'Μοορέ',
    ),
    'ελα': (
      [
        ['Elá'],
      ],
      'Ἐλά',
    ),
    'ριβα': (
      [
        ['Ribai'],
      ],
      'Ῥίβα',
    ),
    'γαβαεθ': (
      [
        ['Gibeá'],
      ],
      'Γαβαέθ',
    ),
    'ναχαλιγαιασ': (
      [
        ['Nahal-Gaaí'],
      ],
      'Ναχαλιγαίας',
    ),
    'βαρσαμιτησ': (
      [
        ['baharumita'],
      ],
      'Βαρσαμίτης',
    ),
    'ελιασου': (
      [
        ['Eliasu'],
      ],
      'Ἐλιασού',
    ),
    'σαλαβωνιτησ': (
      [
        ['salbonita'],
      ],
      'Σαλαβωνίτης',
    ),
    'ιασαν': (
      [
        ['Jasã'],
      ],
      'Ἰασάν',
    ),
    'αρωδιτησ': (
      [
        ['hararito'],
      ],
      'Ἀρωδίτης',
    ),
    'αχιαν': (
      [
        ['Ahiã'],
      ],
      'Ἀχιαν',
    ),
    'σαραδ': (
      [
        ['Sarar'],
      ],
      'Σαράδ',
    ),
    'αραουριτησ': (
      [
        ['ararita'],
      ],
      'Ἀραουρίτης',
    ),
    'αλιφαλεθ': (
      [
        ['Alifalete'],
      ],
      'Ἀλιφαλέθ',
    ),
    'ασβιτου': (
      [
        ['Esbaita'],
      ],
      'Ἀσβίτου',
    ),
    'γελωνιτου': (
      [
        ['guelomita'],
      ],
      'Γελωνίτου',
    ),
    'ασαραι': (
      [
        ['Asarai'],
      ],
      'Ἀσαραί',
    ),
    'φαραι': (
      [
        ['Farai'],
      ],
      'Φαραΐ',
    ),
    'ερχι': (
      [
        ['Erqui'],
      ],
      'Ἐρχί',
    ),
    'ελιε': (
      [
        ['Elie'],
      ],
      'Ἐλιέ',
    ),
    'γελωραι': (
      [
        ['Gerorai'],
      ],
      'Γελωραί',
    ),
    'θαβασων': (
      [
        ['Tabase'],
      ],
      'Θαβάσων',
    ),
    'δανιδαν': (
      [
        ['Dã-Jaan'],
      ],
      'Δανιδάν',
    ),
    'ουδαν': (
      [
        ['Udã'],
      ],
      'Οὐδάν',
    ),
    'μαψαρ': (
      [
        ['Mafsar'],
      ],
      'Μαψάρ',
    ),
    'μαχητων': (
      [
        ['guerreiro'],
      ],
      'μαχητής',
    ),
    'διαφθειροντι': (
      [
        ['destruir'],
      ],
      'διαφθείρω',
    ),
    'ανενεγκετω': (
      [
        ['oferecer'],
      ],
      'ἀναφέρω',
    ),
    'επηρετο': (
      [
        ['exaltar-se'],
      ],
      'ἐπαίρω',
    ),
    'ρηι': (
      [
        ['Rei'],
      ],
      'Ῥηί',
    ),
    'ζωελεθ': (
      [
        ['Zoheleth'],
      ],
      'Ζωελέθ',
    ),
    'αγαθυναι': (
      [
        ['agradar'],
      ],
      'ἀγαθύνω',
    ),
    'στρατηγιαν': (
      [
        ['comando'],
      ],
      'στρατηγία',
    ),
    'κατωρθουτο': (
      [
        ['prosperar'],
      ],
      'κατορθόω',
    ),
    'μαγδω': (
      [
        ['Megido'],
      ],
      'Μαγδώ',
    ),
    'επεσαξε': (
      [
        ['ensilhar'],
      ],
      'ἐπισάσσω',
    ),
    'δυναστευματα': (
      [
        ['fortaleza'],
      ],
      'δυναστεύματα',
    ),
    'θερμαι': (
      [
        ['Terma'],
      ],
      'Θερμαί',
    ),
    'αζαριον': (
      [
        ['Azarias'],
      ],
      'Ἀζάριον',
    ),
    'ορνιου': (
      [
        ['Orni'],
      ],
      'Ὄρνιου',
    ),
    'εφεστηκοτων': (
      [
        ['governante'],
      ],
      'ἐφίστημι',
    ),
    'εδραμ': (
      [
        ['Adorã'],
      ],
      'Ἐδράμ',
    ),
    'αχιθαλαμ': (
      [
        ['Aquitalam'],
      ],
      'Ἀχιθαλάμ',
    ),
    'αβι': (
      [
        ['Abi'],
      ],
      'Ἄβι',
    ),
    'αυλαρχιασ': (
      [
        ['guarda'],
      ],
      'αὐλαρχία',
    ),
    'τοκαδεσ': (
      [
        ['éguas'],
      ],
      'τοκᾶδες',
    ),
    'ελιαρεφ': (
      [
        ['Eliorefe'],
      ],
      'Ἐλιαρέφ',
    ),
    'σαδουχ': (
      [
        ['Sadoque'],
      ],
      'Σαδούχ',
    ),
    'ζαβουθ': (
      [
        ['Zabude'],
      ],
      'Ζαβούθ',
    ),
    'σαφ': (
      [
        ['Saf'],
      ],
      'Σάφ',
    ),
    'εφρα': (
      [
        ['Abda'],
      ],
      'Ἐφρά',
    ),
    'βενωρ': (
      [
        ['Ben-Hur'],
      ],
      'Βενώρ',
    ),
    'βηθαλαμιν': (
      [
        ['Bete-Semes'],
      ],
      'Βηθαλαμίν',
    ),
    'βαιθαναν': (
      [
        ['Bete-Hanã'],
      ],
      'Βαιθανάν',
    ),
    'βηρβηθνεμα': (
      [
        ['Bertoth-Nemá'],
      ],
      'Βηρβηθνεμά',
    ),
    'λουσαμηνχα': (
      [
        ['Lusamenhá'],
      ],
      'Λουσαμηνχᾶ',
    ),
    'ρησφαρα': (
      [
        ['Resfarã'],
      ],
      'Ρησφαρά',
    ),
    'χιναναδαβ': (
      [
        ['Hinanaad'],
      ],
      'Χιναναδάβ',
    ),
    'αναφαθι': (
      [
        ['Anafat'],
      ],
      'Ἀναφαθί',
    ),
    'ταβληθ': (
      [
        ['Tafat'],
      ],
      'Ταβλήθ',
    ),
    'βακχα': (
      [
        ['Baasá'],
      ],
      'Βακχά',
    ),
    'μεκεδω': (
      [
        ['Megido'],
      ],
      'Μεκεδώ',
    ),
    'σαν': (
      [
        ['San'],
      ],
      'Σάν',
    ),
    'σεσαθαν': (
      [
        ['Sesatã'],
      ],
      'Σεσαθάν',
    ),
    'εσραε': (
      [
        ['Jezreel'],
      ],
      'Ἐσραέ',
    ),
    'βαισαφουδ': (
      [
        ['Besafude'],
      ],
      'Βαισαφούδ',
    ),
    'εβελμαωλα': (
      [
        ['Abel-Meolá'],
      ],
      'Ἐβελμαωλᾶ',
    ),
    'μαεβερ': (
      [
        ['Maaber'],
      ],
      'Μαεβέρ',
    ),
    'λουκαμ': (
      [
        ['Lucão'],
      ],
      'Λουκάμ',
    ),
    'ρεμαθ': (
      [
        ['Ramá'],
      ],
      'Ρεμάθ',
    ),
    'ερεγαβα': (
      [
        ['Argobe'],
      ],
      'Ἐρεγαβά',
    ),
    'αχιναδαβ': (
      [
        ['Abinadab'],
      ],
      'Ἀχιναδάβ',
    ),
    'μααλαθ': (
      [
        ['Maalat'],
      ],
      'Μααλάθ',
    ),
    'αδαι': (
      [
        ['Adai'],
      ],
      'Ἀδάι',
    ),
    // Lote LXX sem significado (96)
    'νασιφ': (
      [
        ['Násif'],
      ],
      'νασίφ',
    ),
    'φουασουδ': (
      [
        ['Fuásude'],
      ],
      'Φουασούδ',
    ),
    'διαγγελματα': (
      [
        ['provisão'],
      ],
      'διάγγελμα',
    ),
    'γαιθαν': (
      [
        ['Etã'],
      ],
      'Γαιθάν',
    ),
    'εζραιτην': (
      [
        ['ezraíta'],
      ],
      'Ἐζραΐτης',
    ),
    'χαλκαλ': (
      [
        ['Calcol'],
      ],
      'Χαλκάλ',
    ),
    'μαλ': (
      [
        ['Mal'],
      ],
      'Μάλ',
    ),
    'χανανιτην': (
      [
        ['cananeu'],
      ],
      'Χανανίτης',
    ),
    'μεργαβ': (
      [
        ['Gezer'],
      ],
      'Μεργάβ',
    ),
    'βεθ': (
      [
        ['bato'],
      ],
      'βέθ',
    ),
    'απελεκητουσ': (
      [
        ['não lavrado'],
      ],
      'ἀπελέκητος',
    ),
    'νισω': (
      [
        ['Ziv'],
      ],
      'Νισώ',
    ),
    'ακροτομοισ': (
      [
        ['talhado'],
      ],
      'ἀκρότομος',
    ),
    'πελεκυσ': (
      [
        ['machado'],
      ],
      'πέλεκυς',
    ),
    'εσταθμωμενον': (
      [
        ['medido'],
      ],
      'σταθμάω',
    ),
    'θυρωματι': (
      [
        ['soleira'],
      ],
      'θυρώμα',
    ),
    'πευκινων': (
      [
        ['pinho'],
      ],
      'πευκίνος',
    ),
    'φλιαι': (
      [
        ['portal'],
      ],
      'φλιά',
    ),
    'τετραπλωσ': (
      [
        ['quádruplo'],
      ],
      'τετραπλοῦς',
    ),
    'καταγομενω': (
      [
        ['dourado'],
      ],
      'κατάγνυμι',
    ),
    'στιχουσ': (
      [
        ['fiada'],
      ],
      'στίχος',
    ),
    'κατειργασμενησ': (
      [
        ['trabalhado'],
      ],
      'κατεργάζω',
    ),
    'κοιλωματα': (
      [
        ['fenda'],
      ],
      'κοίλωμα',
    ),
    'επιθεματα': (
      [
        ['capitel'],
      ],
      'ἐπίθεμα',
    ),
    'δεδικτυωμενοι': (
      [
        ['rede'],
      ],
      'δικτυόω',
    ),
    'ιαχουμ': (
      [
        ['Jaquim'],
      ],
      'Ἰαχούμ',
    ),
    'βααζ': (
      [
        ['Boaz'],
      ],
      'Βααζ',
    ),
    'ωμοι': (
      [
        ['ombro'],
      ],
      'ὦμος',
    ),
    'χοεισ': (
      [
        ['medida'],
      ],
      'χοῦς',
    ),
    'χυτροκαυλον': (
      [
        ['caldeirão'],
      ],
      'χυτρόκαυλον',
    ),
    'μετρησει': (
      [
        ['medir'],
      ],
      'μετρέω',
    ),
    'χυτροκαυλοσ': (
      [
        ['caldeirão'],
      ],
      'χυτρόκαυλος',
    ),
    'σιρα': (
      [
        ['Tzartan'],
      ],
      'Σιρά',
    ),
    'στιχων': (
      [
        ['fiada'],
      ],
      'στίχος',
    ),
    'εφατνωσεν': (
      [
        ['revestir'],
      ],
      'ἐφατνόω',
    ),
    'μεμελαθρωμεναι': (
      [
        ['acabado'],
      ],
      'μελαθρόω',
    ),
    'κεκολαμμενα': (
      [
        ['esculpido'],
      ],
      'κολάπτω',
    ),
    'δεκαπηχεσιν': (
      [
        ['dez côvados'],
      ],
      'δεκάπηχυς',
    ),
    'οκταπηχεσιν': (
      [
        ['oito côvados'],
      ],
      'ὀκταπήχης',
    ),
    'κεκολαμμενησ': (
      [
        ['esculpido'],
      ],
      'κολάπτω',
    ),
    'αθανιν': (
      [
        ['Etanim'],
      ],
      'Ἀθανίν',
    ),
    'ωπτανοντο': (
      [
        ['avistar'],
      ],
      'ὀπτάνω',
    ),
    'εξαγορευση': (
      [
        ['confessar'],
      ],
      'ἐξαγορεύω',
    ),
    'μετηγαγεσ': (
      [
        ['trazer'],
      ],
      'μετάγω',
    ),
    'οκλακωσ': (
      [
        ['ajoelhado'],
      ],
      'ὀκλάζω',
    ),
    'πευκινοισ': (
      [
        ['pinho'],
      ],
      'πεύκινος',
    ),
    'παρεωραμενοσ': (
      [
        ['oculto'],
      ],
      'παρεωράω',
    ),
    'ενησαν': (
      [
        ['estar'],
      ],
      'ἔνειμι',
    ),
    'προτομαι': (
      [
        ['faces'],
      ],
      'προτομή',
    ),
    'συγκεκλεισμενα': (
      [
        ['fechado'],
      ],
      'συγκλείω',
    ),
    'τορευτων': (
      [
        ['lavrado'],
      ],
      'τορευτός',
    ),
    'πελεκητων': (
      [
        ['talhado'],
      ],
      'πελεκητός',
    ),
    'επραγματευσατο': (
      [
        ['comerciar'],
      ],
      'ἐπραγματεύομαι',
    ),
    'γεργεσαιου': (
      [
        ['girgaseu'],
      ],
      'Γεργεσαῖος',
    ),
    'υπολελειμμενα': (
      [
        ['restante'],
      ],
      'ὑπολείπω',
    ),
    'συρασ': (
      [
        ['síria'],
      ],
      'Σύρας',
    ),
    'χετταιασ': (
      [
        ['heteia'],
      ],
      'Χετταία',
    ),
    'ελιαδαε': (
      [
        ['Eliadá'],
      ],
      'Ἐλιαδαε',
    ),
    'ραεμμαθ': (
      [
        ['Reumá'],
      ],
      'Ραεμμάθ',
    ),
    'αδραζαρ': (
      [
        ['Hadadezer'],
      ],
      'Ἀδραζάρ',
    ),
    'δαμασεκ': (
      [
        ['Damasco'],
      ],
      'Δαμάσεκ',
    ),
    'θεκεμινα': (
      [
        ['Tecumina'],
      ],
      'Θεκεμῖνα',
    ),
    'εφραθι': (
      [
        ['efrateu'],
      ],
      'Ἐφραθί',
    ),
    'επεσασσετο': (
      [
        ['sobrecarregar'],
      ],
      'ἐπισάττω',
    ),
    'αναστραφητε': (
      [
        ['voltar'],
      ],
      'ἀναστρέφω',
    ),
    'νααναν': (
      [
        ['Naamá'],
      ],
      'Ναανάν',
    ),
    'ηρρωστησε': (
      [
        ['adoecer'],
      ],
      'ἀρρωστέω',
    ),
    'ημβλυωπουν': (
      [
        ['enfraquecer'],
      ],
      'ἀμβλυωπέω',
    ),
    'ελαμι': (
      [
        ['elamita'],
      ],
      'Ἐλαμί',
    ),
    'εισεληλυθοσ': (
      [
        ['entrar'],
      ],
      'εἰσέρχομαι',
    ),
    'ενισταμενου': (
      [
        ['começar'],
      ],
      'ἐνίστημι',
    ),
    'επισαξατε': (
      [
        ['ensilhar'],
      ],
      'ἐπισάσσω',
    ),
    'επεσαξαν': (
      [
        ['ensilhar'],
      ],
      'ἐπισάσσω',
    ),
    'παρεπικρανασ': (
      [
        ['irritar'],
      ],
      'παραπικραίνω',
    ),
    'ερριμμενον': (
      [
        ['jogado'],
      ],
      'ἐρρίπτω',
    ),
    'νααμα': (
      [
        ['Naamá'],
      ],
      'Νααμά',
    ),
    'παρεζηλωσεν': (
      [
        ['provocar a ira'],
      ],
      'παραζηλόω',
    ),
    'απηρειδοντο': (
      [
        ['guardar'],
      ],
      'ἀπηρείδω',
    ),
    'καταδυσεισ': (
      [
        ['Asserá'],
      ],
      'κατάδυσις',
    ),
    'ταβερεμμαν': (
      [
        ['Taber-Rimão'],
      ],
      'Ταβερεμμάν',
    ),
    'αζιν': (
      [
        ['Azim'],
      ],
      'Ἀζίν',
    ),
    'αβελμαα': (
      [
        ['Abel-Maaca'],
      ],
      'Ἀβελμαά',
    ),
    'χεζραθ': (
      [
        ['Hazor'],
      ],
      'Χεζράθ',
    ),
    'αινακιμ': (
      [
        ['Aim'],
      ],
      'Αἰνακίμ',
    ),
    'βελααν': (
      [
        ['Belaã'],
      ],
      'Βελαάν',
    ),
    'προκατειλημπται': (
      [
        ['tomar antes'],
      ],
      'προκαταλαμβάνομαι',
    ),
    'σαεμηρων': (
      [
        ['Semer'],
      ],
      'Σαεμηρών',
    ),
    'συμπλοκων': (
      [
        ['atos anexos'],
      ],
      'συμπλοκή',
    ),
    'νασιβ': (
      [
        ['Natsibe'],
      ],
      'νασίβ',
    ),
    // Lote LXX sem significado (97)
    'σωφιρ': (
      [
        ['Ofir'],
      ],
      'Σωφίρ',
    ),
    'ιεθεβααλ': (
      [
        ['Jethebaal'],
      ],
      'Ἰεθεβαάλ',
    ),
    'θεσβων': (
      [
        ['tesbita'],
      ],
      'Θεσβών',
    ),
    'σιδωνιασ': (
      [
        ['sidônia'],
      ],
      'Σιδωνία',
    ),
    'καψακη': (
      [
        ['botija'],
      ],
      'καψάκης',
    ),
    'ξυλαρια': (
      [
        ['graveto'],
      ],
      'ξυλάριον',
    ),
    'χωλανειτε': (
      [
        ['vacilar'],
      ],
      'χωλαίνω',
    ),
    'ιγνυαισ': (
      [
        ['pernas'],
      ],
      'ἰγνύα',
    ),
    'μελισατωσαν': (
      [
        ['cortar em pedaços'],
      ],
      'μελίζω',
    ),
    'επιθητε': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'σειρομασταισ': (
      [
        ['chicote'],
      ],
      'σειρομάστης',
    ),
    'δευτερωσατε': (
      [
        ['repetir'],
      ],
      'δευτερόω',
    ),
    'ετρισσευσαν': (
      [
        ['triplicar'],
      ],
      'τρισσόω',
    ),
    'εξελιξεν': (
      [
        ['lamber'],
      ],
      'ἐκλείχω',
    ),
    'ραθμ': (
      [
        ['zimbro'],
      ],
      'ῥάθμ',
    ),
    'ολυριτησ': (
      [
        ['bolo'],
      ],
      'ὀλυρίτης',
    ),
    'συσσεισμοσ': (
      [
        ['terremoto'],
      ],
      'συσσεισμός',
    ),
    'συσσεισμον': (
      [
        ['terremoto'],
      ],
      'συσσεισμός',
    ),
    'αβελμαουλα': (
      [
        ['Abel-Meolá'],
      ],
      'Ἀβελμαουλᾶ',
    ),
    'ιεζραηλιτη': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλίτης',
    ),
    'πρωσωπον': (
      [
        ['rosto'],
      ],
      'πρόσωπον',
    ),
    'εγκαθισατε': (
      [
        ['sentar'],
      ],
      'ἐγκαθίζω',
    ),
    'καταμαρτυρησατωσαν': (
      [
        ['testemunhar'],
      ],
      'καταμαρτυρέω',
    ),
    'εξαγαγετωσαν': (
      [
        ['tirar'],
      ],
      'ἐξάγω',
    ),
    'ιεζραηλιτησ': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλίτης',
    ),
    'παροργισματων': (
      [
        ['provocação'],
      ],
      'παροργισμός',
    ),
    'παρωργισασ': (
      [
        ['provocar'],
      ],
      'παροργίζω',
    ),
    'επιβαλωσι': (
      [
        ['lançar'],
      ],
      'ἐπιβάλλω',
    ),
    'ανταπεστειλεν': (
      [
        ['responder'],
      ],
      'ἀνταποστέλλω',
    ),
    'εξελθατωσαν': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'επιθωμεθα': (
      [
        ['pôr'],
      ],
      'ἐπιτίθημι',
    ),
    'οιωνισαντο': (
      [
        ['agourar'],
      ],
      'οἰωνίζομαι',
    ),
    'αποτρεχεισ': (
      [
        ['fugir'],
      ],
      'ἀποτρέχω',
    ),
    'κατεδησατο': (
      [
        ['vendar'],
      ],
      'καταδέω',
    ),
    'τελαμωνι': (
      [
        ['faixa'],
      ],
      'τελαμών',
    ),
    'εκπηδων': (
      [
        ['saltar'],
      ],
      'ἐκπηδάω',
    ),
    'εκπηδηση': (
      [
        ['saltar'],
      ],
      'ἐκπηδάω',
    ),
    'τελαμωνα': (
      [
        ['faixa'],
      ],
      'τελαμών',
    ),
    'συγκεχυμενοσ': (
      [
        ['confuso'],
      ],
      'συγχέω',
    ),
    'τετρωμαι': (
      [
        ['ferido'],
      ],
      'τιτρώσκω',
    ),
    'απεχυννε': (
      [
        ['derramar'],
      ],
      'ἀποχέω',
    ),
    'αναβαντοσ': (
      [
        ['subir'],
      ],
      'ἀναβαίνω',
    ),
    'αναλαμβανομενον': (
      [
        ['arrebatar'],
      ],
      'ἀναλαμβάνω',
    ),
    'επαναπεπαυται': (
      [
        ['repousar'],
      ],
      'ἐπαναπαύω',
    ),
    'φαλακρε': (
      [
        ['calvo'],
      ],
      'φαλακρός',
    ),
    'ανερρηξαν': (
      [
        ['rasgar'],
      ],
      'ἀναρρήγνυμι',
    ),
    'νωκηδ': (
      [
        ['pastor de rebanhos'],
      ],
      'νωκηδ',
    ),
    'επαναστασει': (
      [
        ['tributo'],
      ],
      'ἐπανάστασις',
    ),
    'ποκων': (
      [
        ['lã'],
      ],
      'πόκος',
    ),
    'επιζητησωμεν': (
      [
        ['consultar'],
      ],
      'ἐπιζητέω',
    ),
    'καταβαλειτε': (
      [
        ['derrubar'],
      ],
      'καταβάλλω',
    ),
    'εμφραξετε': (
      [
        ['entupir'],
      ],
      'ἐμφράσσω',
    ),
    'περιεζωσμενου': (
      [
        ['cingido'],
      ],
      'περιζώννυμι',
    ),
    'καθηρημενουσ': (
      [
        ['demolir'],
      ],
      'καθαιρέω',
    ),
    'ολιγωσησ': (
      [
        ['diminuir'],
      ],
      'ὀλιγόω',
    ),
    'αποτεισεισ': (
      [
        ['pagar'],
      ],
      'ἀποτίνω',
    ),
    'σουμαν': (
      [
        ['Suném'],
      ],
      'Σουμάν',
    ),
    'περιειληφυια': (
      [
        ['abraçar'],
      ],
      'περιλαμβάνω',
    ),
    'κεκοιμισμενον': (
      [
        ['adormecido'],
      ],
      'κοιμίζω',
    ),
    'αριωθ': (
      [
        ['cabaça'],
      ],
      'ἀριώθ',
    ),
    'εψηματοσ': (
      [
        ['cozido'],
      ],
      'ἕψημα',
    ),
    'βαιθσαρισα': (
      [
        ['Bete-Sarisá'],
      ],
      'Βαιθσαρίσα',
    ),
    'αποσυναξεισ': (
      [
        ['purificar'],
      ],
      'ἀποσυνάγω',
    ),
    'αβανα': (
      [
        ['Abana'],
      ],
      'Ἀβανα',
    ),
    'φαρφαρ': (
      [
        ['Pharpar'],
      ],
      'Φαρφάρ',
    ),
    'δεβραθα': (
      [
        ['rapidamente'],
      ],
      'δεβραθά',
    ),
    'διταλαντον': (
      [
        ['dois talentos'],
      ],
      'διτάλαντον',
    ),
    'θυλακοισ': (
      [
        ['bolsa'],
      ],
      'θυλάκιον',
    ),
    'επεπολασεν': (
      [
        ['flutuar'],
      ],
      'ἐπιπολάζω',
    ),
    'ελμωνι': (
      [
        ['Elmoni'],
      ],
      'ἐλμωνί',
    ),
    'καβου': (
      [
        ['cabo'],
      ],
      'κάβος',
    ),
    'ηψησαμεν': (
      [
        ['cozer'],
      ],
      'ἕψω',
    ),
    'παροικησησ': (
      [
        ['peregrinar'],
      ],
      'παροικέω',
    ),
    'μαναα': (
      [
        ['dádiva'],
      ],
      'μαναά',
    ),
    'ενσεισεισ': (
      [
        ['arremessar'],
      ],
      'ἐνσείω',
    ),
    'αναρρηξεισ': (
      [
        ['rachar'],
      ],
      'ἀναρρήγνυμι',
    ),
    'μαχμα': (
      [
        ['pano molhado'],
      ],
      'μαχμά',
    ),
    'ανασταντοσ': (
      [
        ['levantar-se'],
      ],
      'ἀνίστημι',
    ),
    'επιλημπτοσ': (
      [
        ['louco'],
      ],
      'ἐπίλημπτος',
    ),
    'γαρεμ': (
      [
        ['degrau'],
      ],
      'γαρέμ',
    ),
    'ιππευσεν': (
      [
        ['cavalgar'],
      ],
      'ἱππεύω',
    ),
    'αραμιν': (
      [
        ['sírio'],
      ],
      'Ἀραμίν',
    ),
    'ραμμαθ': (
      [
        ['Ramá'],
      ],
      'Ῥαμμάθ',
    ),
    'βαδεκαρ': (
      [
        ['Bidecar'],
      ],
      'Βαδεκάρ',
    ),
    'βαιθαγγαν': (
      [
        ['Bet-Ha-Gan'],
      ],
      'Βαιθαγγάν',
    ),
    'εστιμισατο': (
      [
        ['pintar'],
      ],
      'ἐστιμίζομαι',
    ),
    'ηγαθυνεν': (
      [
        ['aformosear'],
      ],
      'ἀγαθύνω',
    ),
    'κατηραμενην': (
      [
        ['maldita'],
      ],
      'καταράομαι',
    ),
    'θεσβιτου': (
      [
        ['tesbita'],
      ],
      'Θεσβίτης',
    ),
    // Lote LXX sem significado (98)
    'τιθηνουσ': (
      [
        ['tutor'],
      ],
      'τιθηνός',
    ),
    'καρταλλοισ': (
      [
        ['cesto'],
      ],
      'κάρταλλος',
    ),
    'δυναστευουσησ': (
      [
        ['governante'],
      ],
      'δυναστεύουσα',
    ),
    'πτερνισμω': (
      [
        ['fingimento'],
      ],
      'πτερνισμός',
    ),
    'ιερειαν': (
      [
        ['assembleia'],
      ],
      'ἱερεία',
    ),
    'απολειφθη': (
      [
        ['escapar'],
      ],
      'ἀπολείπω',
    ),
    'μεσθααλ': (
      [
        ['Meshaal'],
      ],
      'μεσθαάλ',
    ),
    'στολιστησ': (
      [
        ['vestidor'],
      ],
      'στολιστής',
    ),
    'τρισταταισ': (
      [
        ['capitão'],
      ],
      'τριζτάτης',
    ),
    'τρισταται': (
      [
        ['capitão'],
      ],
      'τριζτάται',
    ),
    'λυτρωνασ': (
      [
        ['latrina'],
      ],
      'λυτρών',
    ),
    'ιωσαβεε': (
      [
        ['Jeosabeque'],
      ],
      'Ἰωσαβέε',
    ),
    'νεζερ': (
      [
        ['coroa'],
      ],
      'νεζέρ',
    ),
    'εισοδιαζομενον': (
      [
        ['entrar'],
      ],
      'εἰσοδιάζω',
    ),
    'σανιδοσ': (
      [
        ['tábua'],
      ],
      'σανίς',
    ),
    'ιαμιβιν': (
      [
        ['Iamim'],
      ],
      'ἰαμιβίν',
    ),
    'εξεδοσαν': (
      [
        ['entregar'],
      ],
      'ἐκδίδωμι',
    ),
    'εισενεχθεντοσ': (
      [
        ['trazer'],
      ],
      'εἰσφέρω',
    ),
    'μαλλω': (
      [
        ['Malô'],
      ],
      'Μαλλώ',
    ),
    'γααλλα': (
      [
        ['Gaalá'],
      ],
      'Γααλλά',
    ),
    'ιεζιχαρ': (
      [
        ['Jezikar'],
      ],
      'Ἰεζιχάρ',
    ),
    'ιεμουαθ': (
      [
        ['Jemuate'],
      ],
      'Ἰεμουάθ',
    ),
    'ιεζεβουθ': (
      [
        ['Jezebuque'],
      ],
      'Ἰεζεβούθ',
    ),
    'σωμηρ': (
      [
        ['Somer'],
      ],
      'Σωμήρ',
    ),
    'ιωαδιν': (
      [
        ['Joadim'],
      ],
      'Ἰωαδίν',
    ),
    'καθοηλ': (
      [
        ['Catoel'],
      ],
      'Καθοήλ',
    ),
    'ενδοξασθητι': (
      [
        ['glorificar-se'],
      ],
      'ἐνδοξάζω',
    ),
    'αιλωθ': (
      [
        ['Elote'],
      ],
      'Αἰλώθ',
    ),
    'γεθχοβερ': (
      [
        ['Get-Hofer'],
      ],
      'Γεθχοβέρ',
    ),
    'εσπανισμενουσ': (
      [
        ['escasso'],
      ],
      'σπανίζω',
    ),
    'κεβλααμ': (
      [
        ['Queblaã'],
      ],
      'Κεβλαάμ',
    ),
    'θαρσιλα': (
      [
        ['Tirsa'],
      ],
      'Θαρσιλά',
    ),
    'ανερρηξεν': (
      [
        ['rasgar'],
      ],
      'ἀναρρήγνυμι',
    ),
    'αρια': (
      [
        ['Aria'],
      ],
      'Ἀρία',
    ),
    'φακειου': (
      [
        ['Peca'],
      ],
      'Φακεϊου',
    ),
    'αβελβαιθαμααχα': (
      [
        ['Abel-Bete-Maaca'],
      ],
      'Ἀβελβαιθαμαάχα',
    ),
    'ιανωχ': (
      [
        ['Janoá'],
      ],
      'Ἰανώχ',
    ),
    'πιστωσ': (
      [
        ['fielmente'],
      ],
      'πιστῶς',
    ),
    'εσπερινην': (
      [
        ['vespertino'],
      ],
      'ἑσπερινός',
    ),
    'σαλαμανασαρ': (
      [
        ['Salmana'],
      ],
      'Σαλαμανασάρ',
    ),
    'εστηλωσαν': (
      [
        ['erguer'],
      ],
      'στηλόω',
    ),
    'εχαραξαν': (
      [
        ['gravar'],
      ],
      'χαράσσω',
    ),
    'οιωνιζοντο': (
      [
        ['agourar'],
      ],
      'οἰωνίζομαι',
    ),
    'εξεωσεν': (
      [
        ['expulsar'],
      ],
      'ἐξωθέω',
    ),
    'χουνθα': (
      [
        ['Cutá'],
      ],
      'Χουνθά',
    ),
    'απωκισασ': (
      [
        ['deportar'],
      ],
      'ἀποικίζω',
    ),
    'αντεκαθισασ': (
      [
        ['assentar'],
      ],
      'ἀντιακαθίζω',
    ),
    'απωκισαν': (
      [
        ['deportar'],
      ],
      'ἀποικίζω',
    ),
    'σαμαριται': (
      [
        ['samaritano'],
      ],
      'Σαμαρῖται',
    ),
    'χουθ': (
      [
        ['Cutá'],
      ],
      'Χουθ',
    ),
    'νηριγελ': (
      [
        ['Nergal'],
      ],
      'Νηριγέλ',
    ),
    'ασιμαθ': (
      [
        ['Asima'],
      ],
      'Ἀσιμάθ',
    ),
    'εβλαζερ': (
      [
        ['Ablazer'],
      ],
      'Ἐβλαζέρ',
    ),
    'θαρθακ': (
      [
        ['Tartak'],
      ],
      'Θαρθάκ',
    ),
    'ανημελεχ': (
      [
        ['Anameleque'],
      ],
      'Ἀνημελέχ',
    ),
    'κατωκισαν': (
      [
        ['instalar'],
      ],
      'κατοικίζω',
    ),
    'θυσιασετε': (
      [
        ['sacrificar'],
      ],
      'θυσιάζω',
    ),
    'αβου': (
      [
        ['Abi'],
      ],
      'Ἄβου',
    ),
    'νεεσθαν': (
      [
        ['Neustã'],
      ],
      'Νεεσθάν',
    ),
    'σαλαμανασσαρ': (
      [
        ['Salmana'],
      ],
      'Σαλαμανασσάρ',
    ),
    'θαρθαν': (
      [
        ['Tartã'],
      ],
      'Θαρθάν',
    ),
    'επελπιζετω': (
      [
        ['confiar'],
      ],
      'ἐπελπίζω',
    ),
    'θαεσθεν': (
      [
        ['Tasten'],
      ],
      'Θαεσθέν',
    ),
    'αυα': (
      [
        ['Ava'],
      ],
      'Αὐά',
    ),
    'εξουδενησεν': (
      [
        ['desprezar'],
      ],
      'ἐξουδενέω',
    ),
    'κυπαρισσων': (
      [
        ['cipreste'],
      ],
      'κυπάρισσος',
    ),
    'μελον': (
      [
        ['cume'],
      ],
      'μέλον',
    ),
    'εξηρημωσα': (
      [
        ['devastar'],
      ],
      'ἐξηρεμώω',
    ),
    'επαρσεισ': (
      [
        ['elevação'],
      ],
      'ἐπάρσεις',
    ),
    'υπολειφθεν': (
      [
        ['remanescente'],
      ],
      'ὑπολειφθὲν',
    ),
    'νεσεραχ': (
      [
        ['Nisroque'],
      ],
      'Νεσεραχ',
    ),
    'μαρωδαχβαλαδαν': (
      [
        ['Merodaque-Baladã'],
      ],
      'Μαρωδαχβαλαδάν',
    ),
    'βαλαδαν': (
      [
        ['Baladã'],
      ],
      'Βαλαδάν',
    ),
    'οψιβα': (
      [
        ['Hepsibá'],
      ],
      'Ὄψιβα',
    ),
    'θελητην': (
      [
        ['médium'],
      ],
      'θελητή',
    ),
    'αρουσ': (
      [
        ['Haruz'],
      ],
      'Ἄρους',
    ),
    'ιετεβα': (
      [
        ['Joteba'],
      ],
      'Ἰετεβᾶ',
    ),
    'συστραφεντασ': (
      [
        ['conspirador'],
      ],
      'συστρέφω',
    ),
    'ιεδιδα': (
      [
        ['Jedidá'],
      ],
      'Ἰεδιδᾶ',
    ),
    'εδεια': (
      [
        ['Adaías'],
      ],
      'Ἐδεϊά',
    ),
    'βασουρωθ': (
      [
        ['Boscurate'],
      ],
      'Βασουρώθ',
    ),
    'εσελιου': (
      [
        ['Eseliau'],
      ],
      'Ἐσελίου',
    ),
    'μιχαιου': (
      [
        ['Micaias'],
      ],
      'Μιχαίου',
    ),
    'εκκεκαυμενη': (
      [
        ['aceso'],
      ],
      'ἐκκαίω',
    ),
    'αραασ': (
      [
        ['Harás'],
      ],
      'Ἀραάς',
    ),
    'ιματιοφυλακοσ': (
      [
        ['guarda-roupa'],
      ],
      'ἱματιοφύλαξ',
    ),
    'μασενα': (
      [
        ['segundo bairro'],
      ],
      'μασενά',
    ),
    'σαδημωθ': (
      [
        ['Sadimote'],
      ],
      'σαδημώθ',
    ),
    'χωμαριμ': (
      [
        ['sacerdote idólatra'],
      ],
      'χωμαρίμ',
    ),
    'θυμιωντασ': (
      [
        ['queimar incenso'],
      ],
      'θυμιάω',
    ),
    // Lote LXX sem significado (99)
    'υφαινον': (
      [
        ['tecer'],
      ],
      'ὑφαίνω',
    ),
    'φαρουριμ': (
      [
        ['subúrbios'],
      ],
      'φαρουρίμ',
    ),
    'μοσοαθ': (
      [
        ['Mossá'],
      ],
      'Μοσοάθ',
    ),
    'εξεληλυθωσ': (
      [
        ['sair'],
      ],
      'ἐξέρχομαι',
    ),
    'ετιμογραφησεν': (
      [
        ['taxar'],
      ],
      'τιμογραφέω',
    ),
    'ιελδαφ': (
      [
        ['Heldá'],
      ],
      'Ἰελδάφ',
    ),
    'φεδεια': (
      [
        ['Pedaías'],
      ],
      'Φεδεια',
    ),
    'νεσθα': (
      [
        ['Neustá'],
      ],
      'Νεσθά',
    ),
    'ελλαναθαν': (
      [
        ['Elnatã'],
      ],
      'Ἐλλαναθάν',
    ),
    'μαθθανιαν': (
      [
        ['Matanias'],
      ],
      'Μαθθανίαν',
    ),
    'στηριγματοσ': (
      [
        ['apoio'],
      ],
      'στήριγμα',
    ),
    'γαβιν': (
      [
        ['cultivador'],
      ],
      'γαβίν',
    ),
    'θανεμαθ': (
      [
        ['Tanumete'],
      ],
      'Θανεμάθ',
    ),
    'ευιλμαρωδαχ': (
      [
        ['Evil-Merodaque'],
      ],
      'Εὐιλμαρωδάχ',
    ),
    'μεστραιμ': (
      [
        ['Mizraim'],
      ],
      'Μεστραίμ',
    ),
    'σεβεκαθα': (
      [
        ['Sabtecá'],
      ],
      'Σεβεκαθά',
    ),
    'ουδαδαν': (
      [
        ['Dadã'],
      ],
      'Οὐδαδάν',
    ),
    'μαβσαν': (
      [
        ['Mabsã'],
      ],
      'Μαβσάν',
    ),
    'ιεττουρ': (
      [
        ['Jetur'],
      ],
      'Ἰεττούρ',
    ),
    'ζεμβραν': (
      [
        ['Zinrã'],
      ],
      'Ζεμβράν',
    ),
    'σοβακ': (
      [
        ['Sobá'],
      ],
      'Σοβάκ',
    ),
    'σωε': (
      [
        ['Sué'],
      ],
      'Σωέ',
    ),
    'ελδαα': (
      [
        ['Eldaá'],
      ],
      'Ἐλδαά',
    ),
    'γοωθαμ': (
      [
        ['Gótam'],
      ],
      'Γοωθάμ',
    ),
    'ναχεθ': (
      [
        ['Naquete'],
      ],
      'Ναχέθ',
    ),
    'ναμνα': (
      [
        ['Namna'],
      ],
      'Ναμνά',
    ),
    'γωλαμ': (
      [
        ['Golã'],
      ],
      'Γωλάμ',
    ),
    'σωβ': (
      [
        ['Sob'],
      ],
      'Σώβ',
    ),
    'ωναμ': (
      [
        ['Onã'],
      ],
      'Ὤνάμ',
    ),
    'εμερων': (
      [
        ['Emerom'],
      ],
      'Ἐμερών',
    ),
    'εσεβαν': (
      [
        ['Esebã'],
      ],
      'Ἐσεβάν',
    ),
    'ζουκαν': (
      [
        ['Zucã'],
      ],
      'Ζουκάν',
    ),
    'ιωκαν': (
      [
        ['Jocã'],
      ],
      'Ἰωκάν',
    ),
    'θαμανα': (
      [
        ['Timna'],
      ],
      'Θαμάνᾶ',
    ),
    'ιεθετ': (
      [
        ['Jete'],
      ],
      'Ἰεθέτ',
    ),
    'ελιβαμασ': (
      [
        ['Elibamá'],
      ],
      'Ἐλιβαμᾶς',
    ),
    'μαβσαρ': (
      [
        ['Mabsar'],
      ],
      'Μαβσάρ',
    ),
    'σαυασ': (
      [
        ['Sauás'],
      ],
      'Σαυάς',
    ),
    'χαναανιτιδοσ': (
      [
        ['cananeia'],
      ],
      'Χαναανῖτις',
    ),
    'χαλχαλ': (
      [
        ['Calcol'],
      ],
      'Χαλχάλ',
    ),
    'δαρα': (
      [
        ['Dará'],
      ],
      'Δαρά',
    ),
    'ιραμεηλ': (
      [
        ['Jerameel'],
      ],
      'Ἰραμεήλ',
    ),
    'ραδδαι': (
      [
        ['Radaí'],
      ],
      'Ῥαδδαί',
    ),
    'ιεριωθ': (
      [
        ['Jeriote'],
      ],
      'Ἰεριώθ',
    ),
    'ιωασαρ': (
      [
        ['Joasar'],
      ],
      'Ἰωασάρ',
    ),
    'εφραθ': (
      [
        ['Efrate'],
      ],
      'Ἐφράθ',
    ),
    'καναθ': (
      [
        ['Kenate'],
      ],
      'Καναθ',
    ),
    'ασχωδ': (
      [
        ['Ascode'],
      ],
      'Ἀσχώδ',
    ),
    'αταρα': (
      [
        ['Atara'],
      ],
      'Ἀταρᾶ',
    ),
    'μαασ': (
      [
        ['Maás'],
      ],
      'Μαάς',
    ),
    'ακορ': (
      [
        ['Acor'],
      ],
      'Ἀκώρ',
    ),
    'αχαβαρ': (
      [
        ['Acabar'],
      ],
      'Ἀχαβάρ',
    ),
    'μωλιδ': (
      [
        ['Molide'],
      ],
      'Μωλίδ',
    ),
    'αχλαι': (
      [
        ['Ahlai'],
      ],
      'Ἀχλαί',
    ),
    'αχισαμαι': (
      [
        ['Aquissamai'],
      ],
      'Ἀχισαμαί',
    ),
    'οζαζα': (
      [
        ['Ozazá'],
      ],
      'Ὀζαζά',
    ),
    'ιεχεμιαν': (
      [
        ['Jequemias'],
      ],
      'Ἰεχεμιάν',
    ),
    'ιεχεμιασ': (
      [
        ['Jequemias'],
      ],
      'Ἰεχεμίας',
    ),
    'ρεκομ': (
      [
        ['Recome'],
      ],
      'Ῥεκόμ',
    ),
    'ραεμ': (
      [
        ['Raém'],
      ],
      'Ῥαέμ',
    ),
    'ραγεμ': (
      [
        ['Raguém'],
      ],
      'Ῥαγέμ',
    ),
    'φαλετ': (
      [
        ['Falet'],
      ],
      'Φαλέτ',
    ),
    'σαβερ': (
      [
        ['Sabé'],
      ],
      'Σαβέρ',
    ),
    'θαρχνα': (
      [
        ['Tarcaná'],
      ],
      'Θαρχνά',
    ),
    'μαρμηνα': (
      [
        ['Marmina'],
      ],
      'Μαρμηνᾶ',
    ),
    'σαου': (
      [
        ['Sau'],
      ],
      'Σαού',
    ),
    'μαχαβηνα': (
      [
        ['Macabená'],
      ],
      'Μαχαβηνᾶ',
    ),
    'γαιβαα': (
      [
        ['Gaiba'],
      ],
      'Γαιβαά',
    ),
    'βαιθγεδωρ': (
      [
        ['Bete-Gedor'],
      ],
      'Βαιθγεδώρ',
    ),
    'αραα': (
      [
        ['Haroe'],
      ],
      'Ἀραά',
    ),
    'εσι': (
      [
        ['Esi'],
      ],
      'Ἐσι',
    ),
    'εμοσφεωσ': (
      [
        ['Emosfews'],
      ],
      'Ἐμοσφέως',
    ),
    'αιθαλιμ': (
      [
        ['Aitalim'],
      ],
      'Αἰθαλίμ',
    ),
    'μιφιθιμ': (
      [
        ['Mifitim'],
      ],
      'Μιφιθίμ',
    ),
    'ησαμαθιμ': (
      [
        ['Isamatim'],
      ],
      'Ἡσαμαθίμ',
    ),
    'ημασαραιμ': (
      [
        ['Hamasarim'],
      ],
      'Ἡμασαραΐμ',
    ),
    'σαραθαιοι': (
      [
        ['zorita'],
      ],
      'Σαραθαῖοι',
    ),
    'εσθαωλαιοι': (
      [
        ['estaolita'],
      ],
      'Ἐσθαωλαῖοι',
    ),
    'ησαρει': (
      [
        ['Isarei'],
      ],
      'Ἡσαρεί',
    ),
    'ιαβεσ': (
      [
        ['Jabes'],
      ],
      'Ἰαβές',
    ),
    'θαργαθιιμ': (
      [
        ['Targatim'],
      ],
      'Θαργαθίιμ',
    ),
    'σαμαθιιμ': (
      [
        ['Samatim'],
      ],
      'Σαμαθίιμ',
    ),
    'σωκαθιιμ': (
      [
        ['Socatim'],
      ],
      'Σωκαθίιμ',
    ),
    'κιναιοι': (
      [
        ['quenita'],
      ],
      'Κιναῖοι',
    ),
    'μεσημα': (
      [
        ['Mesemá'],
      ],
      'Μεσημᾶ',
    ),
    'ιεζραηλιτιδι': (
      [
        ['jezreelita'],
      ],
      'Ἰεζραηλῖτιδι',
    ),
    'καρμηλια': (
      [
        ['carmelita'],
      ],
      'Καρμηλίᾳ',
    ),
    'ιεθρααμ': (
      [
        ['Jetraão'],
      ],
      'Ἰεθραάμ',
    ),
    'αγλα': (
      [
        ['Egla'],
      ],
      'Ἀγλά',
    ),
    'ιανουε': (
      [
        ['Janué'],
      ],
      'Ἰανουέ',
    ),
    // Lote LXX sem significado (100)
    'ιεχονια‐ασιρ': (
      [
        ['Jeconias o Prisioneiro'],
      ],
      'Ἰεχονια‐ασίρ',
    ),
    'μελχιραμ': (
      [
        ['Melqui-Ram'],
      ],
      'Μελχιράμ',
    ),
    'σανεσαρ': (
      [
        ['Senesar'],
      ],
      'Σανεσάρ',
    ),
    'ιεκεμια': (
      [
        ['Jequemias'],
      ],
      'Ἰεκεμιά',
    ),
    'ωσαμω': (
      [
        ['Hosamó'],
      ],
      'Ὠσαμώ',
    ),
    'δενεθι': (
      [
        ['Deneti'],
      ],
      'Δενεθί',
    ),
    'οολ': (
      [
        ['Ol'],
      ],
      'Ὄολ',
    ),
    'ασαδια': (
      [
        ['Asadias'],
      ],
      'Ἀσαδία',
    ),
    'ασοβαεσδ': (
      [
        ['Asobe-Ezde'],
      ],
      'Ἀσοβαεσδ',
    ),
    'φαλλετια': (
      [
        ['Faletia'],
      ],
      'Φαλλετία',
    ),
    'χαττουσ': (
      [
        ['Hatus'],
      ],
      'Χάττους',
    ),
    'σαφαθ': (
      [
        ['Safate'],
      ],
      'Σαφάθ',
    ),
    'φαλαια': (
      [
        ['Falaia'],
      ],
      'Φαλαιᾶ',
    ),
    'ακουν': (
      [
        ['Acum'],
      ],
      'Ἀκούν',
    ),
    'ραια': (
      [
        ['Raia'],
      ],
      'Ῥαϊά',
    ),
    'αχιμι': (
      [
        ['Aquimi'],
      ],
      'Ἀχιμί',
    ),
    'λααδ': (
      [
        ['Lada'],
      ],
      'Λαάδ',
    ),
    'σαραθι': (
      [
        ['Sarati'],
      ],
      'Σαραθί',
    ),
    'ιεζραηλ': (
      [
        ['Jezreel'],
      ],
      'Ἰεζραήλ',
    ),
    'ιαβασ': (
      [
        ['Jabaz'],
      ],
      'Ἰαβάς',
    ),
    'εσηλεββων': (
      [
        ['Eselebom'],
      ],
      'Ἐσηλεββών',
    ),
    'αζηρ': (
      [
        ['Azer'],
      ],
      'Ἀζήρ',
    ),
    'σαουρ': (
      [
        ['Saur'],
      ],
      'Σαούρ',
    ),
    'ωχαζαμ': (
      [
        ['Ohazam'],
      ],
      'Ὠχαζάμ',
    ),
    'ηφαδ': (
      [
        ['Hefade'],
      ],
      'Ἡφάδ',
    ),
    'ασθηραν': (
      [
        ['Astherã'],
      ],
      'Ἀσθηράν',
    ),
    'σαρεθ': (
      [
        ['Serete'],
      ],
      'Σαρέθ',
    ),
    'εθναν': (
      [
        ['Etnam'],
      ],
      'Ἐθνάν',
    ),
    'ενωβ': (
      [
        ['Enobe'],
      ],
      'Ἐνώβ',
    ),
    'σαβηβα': (
      [
        ['Sabeba'],
      ],
      'Σαβήβα',
    ),
    'γαβησ': (
      [
        ['Jabes'],
      ],
      'γαβής',
    ),
    'βαθρεφαν': (
      [
        ['Bate-Refã'],
      ],
      'Βαθρεφάν',
    ),
    'φεσσηε': (
      [
        ['Fesse'],
      ],
      'Φεσσηέ',
    ),
    'θανα': (
      [
        ['Tana'],
      ],
      'Θανά',
    ),
    'εσελων': (
      [
        ['Eselom'],
      ],
      'Ἐσελών',
    ),
    'ρηφα': (
      [
        ['Refá'],
      ],
      'Ῥηφᾶ',
    ),
    'αθαθ': (
      [
        ['Atate'],
      ],
      'Ἀθάθ',
    ),
    'αγεαδδαιρ': (
      [
        ['Age-Harashim'],
      ],
      'Ἀγεαδδαΐρ',
    ),
    'νοομ': (
      [
        ['Naom'],
      ],
      'Νοόμ',
    ),
    'γεσεηλ': (
      [
        ['Gehseel'],
      ],
      'Γεσεήλ',
    ),
    'αμηαχι': (
      [
        ['Amiahi'],
      ],
      'Ἀμηαχί',
    ),
    'ζαφα': (
      [
        ['Zafá'],
      ],
      'Ζαφᾶ',
    ),
    'ζαιρα': (
      [
        ['Zaira'],
      ],
      'Ζαΐρα',
    ),
    'εσεραηλ': (
      [
        ['Esderael'],
      ],
      'Ἐσεραήλ',
    ),
    'εσρι': (
      [
        ['Esri'],
      ],
      'Ἐσρί',
    ),
    'μωραδ': (
      [
        ['Morade'],
      ],
      'Μωράδ',
    ),
    'ιαλων': (
      [
        ['Jalom'],
      ],
      'Ἰαλών',
    ),
    'μαρων': (
      [
        ['Marom'],
      ],
      'Μαρών',
    ),
    'σεμαι': (
      [
        ['Semei'],
      ],
      'Σεμαί',
    ),
    'μαρεθ': (
      [
        ['Marete'],
      ],
      'Μαρέθ',
    ),
    'εσθεμων': (
      [
        ['Estemo'],
      ],
      'Ἐσθεμών',
    ),
    'αβερ': (
      [
        ['Aber'],
      ],
      'Ἀβέρ',
    ),
    'σωχων': (
      [
        ['Sochom'],
      ],
      'Σωχών',
    ),
    'ιεκθιηλ': (
      [
        ['Jectiel'],
      ],
      'Ἰεκθιήλ',
    ),
    'γελια': (
      [
        ['Geília'],
      ],
      'Γελία',
    ),
    'μωρηδ': (
      [
        ['Mored'],
      ],
      'Μωρῆδ',
    ),
    'ιδουιασ': (
      [
        ['Hoduia'],
      ],
      'Ἰδουίας',
    ),
    'ναχεμ': (
      [
        ['Naém'],
      ],
      'Ναχέμ',
    ),
    'δαλια': (
      [
        ['Dalia'],
      ],
      'Δαλιά',
    ),
    'ιωμαν': (
      [
        ['Jomã'],
      ],
      'Ἰωμάν',
    ),
    'ναημ': (
      [
        ['Noém'],
      ],
      'Ναήμ',
    ),
    'αγαρμι': (
      [
        ['Agarmi'],
      ],
      'Ἀγαρμί',
    ),
    'εσθεμωη': (
      [
        ['Estemo'],
      ],
      'Ἐσθεμωή',
    ),
    'σεμιων': (
      [
        ['Semim'],
      ],
      'Σεμιών',
    ),
    'ρανα': (
      [
        ['Rana'],
      ],
      'Ῥανᾶ',
    ),
    'θιλων': (
      [
        ['Tilom'],
      ],
      'Θιλών',
    ),
    'ληχα': (
      [
        ['Leca'],
      ],
      'Ληχᾶ',
    ),
    'λααδα': (
      [
        ['Lada'],
      ],
      'Λααδᾶ',
    ),
    'αβακ': (
      [
        ['Abac'],
      ],
      'ἀβάκ',
    ),
    'εσοβα': (
      [
        ['Esoba'],
      ],
      'Ἐσοβᾶ',
    ),
    'χωζηβα': (
      [
        ['Cozebá'],
      ],
      'Χωζηβᾶ',
    ),
    'σαραφ': (
      [
        ['Sarafe'],
      ],
      'Σαραφ',
    ),
    'αβεδηριν': (
      [
        ['Abedrin'],
      ],
      'ἀβεδηρίν',
    ),
    'αθουκιιν': (
      [
        ['Atuquim'],
      ],
      'ἀθουκίιν',
    ),
    'ναταιμ': (
      [
        ['Netaim'],
      ],
      'Ναταΐμ',
    ),
    'σαλεμ': (
      [
        ['Salem'],
      ],
      'Σαλέμ',
    ),
    'μαβασαμ': (
      [
        ['Mabasam'],
      ],
      'Μαβασάμ',
    ),
    'αμουηλ': (
      [
        ['Amuel'],
      ],
      'Ἀμουήλ',
    ),
    'σαβουδ': (
      [
        ['Sabude'],
      ],
      'Σαβούδ',
    ),
    'εσηρσουαλ': (
      [
        ['Esersual'],
      ],
      'Ἐσηρσουάλ',
    ),
    'βοασομ': (
      [
        ['Boasom'],
      ],
      'Βοασόμ',
    ),
    'θουλαδ': (
      [
        ['Tulade'],
      ],
      'Θουλάδ',
    ),
    'σεκλαγ': (
      [
        ['Ziclague'],
      ],
      'Σεκλάγ',
    ),
    'βαιθμαρχαβωθ': (
      [
        ['Bete-Marcabote'],
      ],
      'Βαιθμαρχαβώθ',
    ),
    'σωσιμ': (
      [
        ['Susim'],
      ],
      'Σωσίμ',
    ),
    'βαρουμσεωριμ': (
      [
        ['Barum-Seorim'],
      ],
      'Βαρουμσεωρίμ',
    ),
    'ηνρεμμων': (
      [
        ['Henremom'],
      ],
      'Ἡνρεμμών',
    ),
    'θοκκαν': (
      [
        ['Toccã'],
      ],
      'Θοκκάν',
    ),
    'αισαν': (
      [
        ['Aisã'],
      ],
      'Αἰσάν',
    ),
    // Lote LXX sem significado (101)
    'μοσωβαβ': (
      [
        ['Mosobabe'],
      ],
      'Μοσωβαβ',
    ),
    'ιεμολοχ': (
      [
        ['Jemoloque'],
      ],
      'Ἰεμολόχ',
    ),
    'ισαβια': (
      [
        ['Isabia'],
      ],
      'Ἰσαβία',
    ),
    'ιακαβα': (
      [
        ['Jacaba'],
      ],
      'Ἰακαβᾶ',
    ),
    'ιασουια': (
      [
        ['Josuia'],
      ],
      'Ἰασουία',
    ),
    'εδιηλ': (
      [
        ['Edieel'],
      ],
      'Ἐδιήλ',
    ),
    'ζουζα': (
      [
        ['Zuza'],
      ],
      'Ζουζᾶ',
    ),
    'σεφει': (
      [
        ['Sefei'],
      ],
      'Σεφεΐ',
    ),
    'ιεδια': (
      [
        ['Jedia'],
      ],
      'Ἰεδία',
    ),
    'σαμαρι': (
      [
        ['Samari'],
      ],
      'Σαμαρί',
    ),
    'πιονασ': (
      [
        ['pior'],
      ],
      'πίνας',
    ),
    'φαλεττια': (
      [
        ['Faletia'],
      ],
      'Φαλεττία',
    ),
    'ιεσι': (
      [
        ['Jesi'],
      ],
      'Ἰεσί',
    ),
    'γουγ': (
      [
        ['Gogue'],
      ],
      'Γούγ',
    ),
    'ρηχα': (
      [
        ['Reha'],
      ],
      'Ῥηχᾶ',
    ),
    'καταλοχισμοισ': (
      [
        ['recenseamento'],
      ],
      'καταλοχισμός',
    ),
    'οζουζ': (
      [
        ['Ozuz'],
      ],
      'Ὀζούζ',
    ),
    'βεελμαων': (
      [
        ['Beelmaom'],
      ],
      'Βεελμαών',
    ),
    'σαφαμ': (
      [
        ['Safá'],
      ],
      'Σαφάμ',
    ),
    'ιανι': (
      [
        ['Jani'],
      ],
      'Ἰανί',
    ),
    'σεβεε': (
      [
        ['Sebebe'],
      ],
      'Σεβεέ',
    ),
    'ιωρεε': (
      [
        ['Jore'],
      ],
      'Ἰωρεέ',
    ),
    'ιαχαν': (
      [
        ['Jacã'],
      ],
      'Ἰαχάν',
    ),
    'ζουε': (
      [
        ['Zu'],
      ],
      'Ζουέ',
    ),
    'ιδαι': (
      [
        ['Iddai'],
      ],
      'Ἰδαΐ',
    ),
    'ισαι': (
      [
        ['Issai'],
      ],
      'Ἰσαΐ',
    ),
    'ιουρι': (
      [
        ['Júri'],
      ],
      'Ἰουρί',
    ),
    'ζαβουχαμ': (
      [
        ['Zabuque'],
      ],
      'Ζαβουχάμ',
    ),
    'αβδιηλ': (
      [
        ['Abdiel'],
      ],
      'Ἀβδιήλ',
    ),
    'γουνι': (
      [
        ['Guni'],
      ],
      'Γουνί',
    ),
    'αγαρηνων': (
      [
        ['agarino'],
      ],
      'Ἀγαρηνῶν',
    ),
    'ναφισαιων': (
      [
        ['nafita'],
      ],
      'Ναφισαίων',
    ),
    'αγαραιοι': (
      [
        ['agareno'],
      ],
      'Ἀγαραῖοι',
    ),
    'βααλερμων': (
      [
        ['Baal-Hermon'],
      ],
      'Βααλερμών',
    ),
    'φαλωχ': (
      [
        ['Pul'],
      ],
      'Φαλώχ',
    ),
    'χαβωρ': (
      [
        ['Habor'],
      ],
      'Χαβώρ',
    ),
    'ιεεθ': (
      [
        ['Jeét'],
      ],
      'Ἰεέθ',
    ),
    'ζεμμα': (
      [
        ['Zema'],
      ],
      'Ζεμμᾶ',
    ),
    'ιεθρι': (
      [
        ['Jethri'],
      ],
      'Ἰεθρί',
    ),
    'αχιμωθ': (
      [
        ['Aquimote'],
      ],
      'Ἀχιμώθ',
    ),
    'σουφι': (
      [
        ['Zufi'],
      ],
      'Σουφί',
    ),
    'νααθ': (
      [
        ['Naate'],
      ],
      'Ναάθ',
    ),
    'ιδαερ': (
      [
        ['Idaer'],
      ],
      'Ἰδαέρ',
    ),
    'σομεα': (
      [
        ['Somea'],
      ],
      'Σομεά',
    ),
    'αγγια': (
      [
        ['Angia'],
      ],
      'Ἀγγιά',
    ),
    'ψαλτωδοσ': (
      [
        ['cantor'],
      ],
      'ψαλτῳδός',
    ),
    'ηδαδ': (
      [
        ['Hedad'],
      ],
      'Ἡδάδ',
    ),
    'θιε': (
      [
        ['Tie'],
      ],
      'Θιέ',
    ),
    'σουφ': (
      [
        ['Zuf'],
      ],
      'Σούφ',
    ),
    'μεθ': (
      [
        ['Met'],
      ],
      'Μέθ',
    ),
    'αθανι': (
      [
        ['Athani'],
      ],
      'Ἀθανί',
    ),
    'ζαμμα': (
      [
        ['Zamá'],
      ],
      'Ζαμμά',
    ),
    'ηχα': (
      [
        ['Hacá'],
      ],
      'Ἡχᾶ',
    ),
    'κισαι': (
      [
        ['Kisai'],
      ],
      'Κισαί',
    ),
    'μαλωχ': (
      [
        ['Maluque'],
      ],
      'Μαλώχ',
    ),
    'αμεσσια': (
      [
        ['Amessia'],
      ],
      'Ἀμεσσία',
    ),
    'λοβνα': (
      [
        ['Libna'],
      ],
      'Λόβνα',
    ),
    'σελνα': (
      [
        ['Selna'],
      ],
      'Σελνά',
    ),
    'εσθαμω': (
      [
        ['Estemo'],
      ],
      'Ἐσθαμώ',
    ),
    'ιεθθαρ': (
      [
        ['Jettar'],
      ],
      'Ἰετθάρ',
    ),
    'ατταν': (
      [
        ['Atã'],
      ],
      'Ἀττάν',
    ),
    'βασαμυσ': (
      [
        ['Basamis'],
      ],
      'Βασαμύς',
    ),
    'αγχωχ': (
      [
        ['Ancoque'],
      ],
      'Ἀγχώχ',
    ),
    'ιεκμααμ': (
      [
        ['Jecmaam'],
      ],
      'Ἰεκμαάμ',
    ),
    'εγλαμ': (
      [
        ['Egla'],
      ],
      'Ἐγλάμ',
    ),
    'αναρ': (
      [
        ['Anar'],
      ],
      'Ἀνάρ',
    ),
    'γωλαν': (
      [
        ['Golã'],
      ],
      'Γωλάν',
    ),
    'δεβερι': (
      [
        ['Deberi'],
      ],
      'Δεβερί',
    ),
    'δαβωρ': (
      [
        ['Dabor'],
      ],
      'Δαβώρ',
    ),
    'αναμ': (
      [
        ['Anam'],
      ],
      'Ἀνάμ',
    ),
    'αβαραν': (
      [
        ['Abarã'],
      ],
      'Ἀβαράν',
    ),
    'ικακ': (
      [
        ['Ikak'],
      ],
      'Ἰκάκ',
    ),
    'χαμωθ': (
      [
        ['Hamote'],
      ],
      'Χαμώθ',
    ),
    'θαχχια': (
      [
        ['Tahia'],
      ],
      'Θαχχία',
    ),
    'καδημωθ': (
      [
        ['Cademote'],
      ],
      'Καδημώθ',
    ),
    'μωφααθ': (
      [
        ['Mofaate'],
      ],
      'Μωφαάθ',
    ),
    'ιεμου': (
      [
        ['Jemul'],
      ],
      'Ἰεμού',
    ),
    'ιεβασαμ': (
      [
        ['Jebasam'],
      ],
      'Ἰεβασάμ',
    ),
    'οβδια': (
      [
        ['Obdia'],
      ],
      'Ὀβδία',
    ),
    'ζαμαριασ': (
      [
        ['Zamarias'],
      ],
      'Ζαμαρίας',
    ),
    'γεμεεθ': (
      [
        ['Gimete'],
      ],
      'Γεμεέθ',
    ),
    'αωθ': (
      [
        ['Aoth'],
      ],
      'Ἀώθ',
    ),
    'ζαιθαν': (
      [
        ['Zaitã'],
      ],
      'Ζαϊθάν',
    ),
    'ραμεσσαι': (
      [
        ['Ramsai'],
      ],
      'Ῥαμεσσαί',
    ),
    'αχισααρ': (
      [
        ['Akhisaar'],
      ],
      'Ἀχισαάρ',
    ),
    'σαπφιν': (
      [
        ['Safim'],
      ],
      'Σαπφίν',
    ),
    'απφιν': (
      [
        ['Afim'],
      ],
      'Ἀπφίν',
    ),
    'ραωμ': (
      [
        ['Raom'],
      ],
      'Ῥαώμ',
    ),
    'αερ': (
      [
        ['Aer'],
      ],
      'Ἀέρ',
    ),
    'ιασιηλ': (
      [
        ['Jasiel'],
      ],
      'Ἰασιήλ',
    ),
    // Lote LXX sem significado (102)
    'ισσιηρ': (
      [
        ['Issir'],
      ],
      'Ἰσσιήρ',
    ),
    'ασεριηλ': (
      [
        ['Asriel'],
      ],
      'Ἀσεριήλ',
    ),
    'αμφιν': (
      [
        ['Amfim'],
      ],
      'Ἀμφίν',
    ),
    'βαδαν': (
      [
        ['Badan'],
      ],
      'Βαδάν',
    ),
    'μαλεχεθ': (
      [
        ['Maleque'],
      ],
      'Μαλεχέθ',
    ),
    'ισαδεκ': (
      [
        ['Isadeque'],
      ],
      'Ἰσαδέκ',
    ),
    'μαελα': (
      [
        ['Maacá'],
      ],
      'Μαελᾶ',
    ),
    'σεμιρα': (
      [
        ['Semira'],
      ],
      'Σεμιρά',
    ),
    'ιααιμ': (
      [
        ['Iaím'],
      ],
      'Ἰααίμ',
    ),
    'λακει': (
      [
        ['Lacói'],
      ],
      'Λακεΐ',
    ),
    'ανιαμ': (
      [
        ['Aniam'],
      ],
      'Ἀνιαμ',
    ),
    'σωθαλα': (
      [
        ['Sotalá'],
      ],
      'Σωθαλᾶ',
    ),
    'ελεαδα': (
      [
        ['Eleadá'],
      ],
      'Ἐλεαδᾶ',
    ),
    'νομεε': (
      [
        ['Nomee'],
      ],
      'Νομεέ',
    ),
    'σωθελε': (
      [
        ['Sotelee'],
      ],
      'Σωθελέ',
    ),
    'ελεαδ': (
      [
        ['Eleade'],
      ],
      'Ἐλεάδ',
    ),
    'βαραγα': (
      [
        ['Beriah'],
      ],
      'Βαραγᾶ',
    ),
    'σεηρα': (
      [
        ['Seira'],
      ],
      'Σεηρᾶ',
    ),
    'ρασεφ': (
      [
        ['Rasefe'],
      ],
      'Ῥασεφ',
    ),
    'θαλε': (
      [
        ['Tale'],
      ],
      'Θαλέ',
    ),
    'θαεν': (
      [
        ['Taen'],
      ],
      'Θαέν',
    ),
    'αμιουδ': (
      [
        ['Amiud'],
      ],
      'Ἀμιούδ',
    ),
    'νουμ': (
      [
        ['Num'],
      ],
      'Νούμ',
    ),
    'νααραν': (
      [
        ['Naaran'],
      ],
      'Νααράν',
    ),
    'γαιαν': (
      [
        ['Gaã'],
      ],
      'Γαϊάν',
    ),
    'βαιθσααν': (
      [
        ['Bete-Seã'],
      ],
      'Βαιθσαάν',
    ),
    'βαλαδ': (
      [
        ['Balade'],
      ],
      'Βαλάδ',
    ),
    'ισουα': (
      [
        ['Issu'],
      ],
      'Ἰσουᾶ',
    ),
    'ισουι': (
      [
        ['Isui'],
      ],
      'Ἰσουί',
    ),
    'βερζαιθ': (
      [
        ['Berzai'],
      ],
      'Βερζαίθ',
    ),
    'χωθαμ': (
      [
        ['Hotam'],
      ],
      'Χωθάμ',
    ),
    'φεσηχι': (
      [
        ['Fasequi'],
      ],
      'Φεσηχί',
    ),
    'βαμαηλ': (
      [
        ['Bamael'],
      ],
      'Βαμαήλ',
    ),
    'ασιθ': (
      [
        ['Asith'],
      ],
      'Ἀσίθ',
    ),
    'αχιουραογα': (
      [
        ['Achiuraoga'],
      ],
      'Ἀχιουραογά',
    ),
    'οβα': (
      [
        ['Oba'],
      ],
      'Ὄβα',
    ),
    'βανηελαμ': (
      [
        ['Baneelam'],
      ],
      'Βανηελᾶμ',
    ),
    'ιμανα': (
      [
        ['Imana'],
      ],
      'Ἰμανᾶ',
    ),
    'αμαλ': (
      [
        ['Amal'],
      ],
      'Ἀμάλ',
    ),
    'χουχι': (
      [
        ['Huqui'],
      ],
      'Χουχί',
    ),
    'αρναφαρ': (
      [
        ['Arnafar'],
      ],
      'Ἀρναφάρ',
    ),
    'σουαλ': (
      [
        ['Sual'],
      ],
      'Σουάλ',
    ),
    'βαρι': (
      [
        ['Beri'],
      ],
      'Βαρί',
    ),
    'ιμαρη': (
      [
        ['Imari'],
      ],
      'Ἰμαρή',
    ),
    'σοβαλ': (
      [
        ['Sobol'],
      ],
      'Σοβάλ',
    ),
    'ωδ': (
      [
        ['Od'],
      ],
      'Ὤδ',
    ),
    'σεμμα': (
      [
        ['Semma'],
      ],
      'Σεμμᾶ',
    ),
    'σαλισα': (
      [
        ['Salisa'],
      ],
      'Σαλισᾶ',
    ),
    'ιφινα': (
      [
        ['Jifina'],
      ],
      'Ἰφινᾶ',
    ),
    'φασφα': (
      [
        ['Fasfa'],
      ],
      'Φασφᾶ',
    ),
    'ωλα': (
      [
        ['Olá'],
      ],
      'Ὠλᾶ',
    ),
    'ρασια': (
      [
        ['Rasia'],
      ],
      'Ῥασία',
    ),
    'ααρα': (
      [
        ['Aara'],
      ],
      'Ἀαρᾶ',
    ),
    'νωα': (
      [
        ['Noa'],
      ],
      'Νωᾶ',
    ),
    'ωιμ': (
      [
        ['Oim'],
      ],
      'Ὠίμ',
    ),
    'μετωκισαν': (
      [
        ['transferir'],
      ],
      'μετοικίζω',
    ),
    'μαναχαθι': (
      [
        ['Manaati'],
      ],
      'Μαναχαθί',
    ),
    'ιγλααμ': (
      [
        ['Eglam'],
      ],
      'ἱγλαάμ',
    ),
    'ναανα': (
      [
        ['Naana'],
      ],
      'Ναανᾶ',
    ),
    'αχιχωδ': (
      [
        ['Akichod'],
      ],
      'Ἀχιχωδ',
    ),
    'σααρημ': (
      [
        ['Saharim'],
      ],
      'Σααρήμ',
    ),
    'βααδα': (
      [
        ['Bada'],
      ],
      'Βααδᾶ',
    ),
    'σεβια': (
      [
        ['Sebia'],
      ],
      'Σεβία',
    ),
    'μισα': (
      [
        ['Missa'],
      ],
      'Μισᾶ',
    ),
    'μελχαμ': (
      [
        ['Melcham'],
      ],
      'Μελχάμ',
    ),
    'ιαωσ': (
      [
        ['Jaos'],
      ],
      'Ἰαώς',
    ),
    'μαρμα': (
      [
        ['Marma'],
      ],
      'Μαρμά',
    ),
    'αβιτωβ': (
      [
        ['Abitob'],
      ],
      'Ἀβιτώβ',
    ),
    'μεσσααμ': (
      [
        ['Messam'],
      ],
      'Μεσσαάμ',
    ),
    'ωρηρ': (
      [
        ['Orei'],
      ],
      'Ὠρήρ',
    ),
    'ιεσφα': (
      [
        ['Jesfa'],
      ],
      'Ἰεσφᾶ',
    ),
    'ιωχα': (
      [
        ['Jocha'],
      ],
      'Ἰωχᾶ',
    ),
    'βαριγα': (
      [
        ['Bariga'],
      ],
      'Βαριγᾶ',
    ),
    'αζακι': (
      [
        ['Azaki'],
      ],
      'Ἀζακί',
    ),
    'αβαρ': (
      [
        ['Abar'],
      ],
      'Ἄβαρ',
    ),
    'ισαμαρι': (
      [
        ['Isamari'],
      ],
      'Ἰσαμαρί',
    ),
    'ιεζλια': (
      [
        ['Jezlia'],
      ],
      'Ἰεζλία',
    ),
    'ελφααλ': (
      [
        ['Elfaal'],
      ],
      'Ἐλφααλ',
    ),
    'ζαβδι': (
      [
        ['Zabdi'],
      ],
      'Ζαβδί',
    ),
    'σαλθι': (
      [
        ['Salti'],
      ],
      'Σαλθί',
    ),
    'βαραια': (
      [
        ['Baraia'],
      ],
      'Βαραιᾶ',
    ),
    'σαμαραθ': (
      [
        ['Samarath'],
      ],
      'Σαμαράθ',
    ),
    'σαμαι': (
      [
        ['Samai'],
      ],
      'Σαμαΐ',
    ),
    'ισφαν': (
      [
        ['Isfan'],
      ],
      'Ἰσφάν',
    ),
    'αθιν': (
      [
        ['Athin'],
      ],
      'Ἀθίν',
    ),
    'ιεφερια': (
      [
        ['Jeferia'],
      ],
      'Ἰεφερία',
    ),
    'φελιηλ': (
      [
        ['Feliel'],
      ],
      'Φελιήλ',
    ),
    'σαμσαρια': (
      [
        ['Samsaria'],
      ],
      'Σαμσαρία',
    ),
    'σααρια': (
      [
        ['Saaria'],
      ],
      'Σααρία',
    ),
    'ογοθολια': (
      [
        ['Ogotholia'],
      ],
      'Ὄγοθολία',
    ),
  };

  late final UbsLexicon ubs;
  late final Map<String, List<String>> portugueseGlosses;
  late final Map<String, List<List<String>>> wiktionaryGlosses;
  CustomLexicon customLexicon = CustomLexicon.empty;
  late final File preferencesFile;
  Map<String, Object?>? lastSearchSnapshot;
  Future<void> preferenceWrites = Future.value();

  bool showLexicalSource(String id) => !hiddenLexicalSources.contains(id);

  final savedStudies = <String, Map<String, dynamic>>{};
  late final File stateFile;
  late final File lxtFile;
  late final Map<String, dynamic> greekLexicon;
  late final GreekFormLemmatizer greekFormLemmatizer;
  bool importingLxt = false;
  late final File westminsterFile;
  late final UhalLexicon uhal;
  late final BdbLexicon bdb;
  late final Map<String, Map<String, List<String>>> hebrewExamples;
  WestminsterMorphology? westminster;
  String edition = '';
  String reference = '';
  String? readingSource;
  String get readingEdition => readingSource ?? edition;
  SearchMode mode = SearchMode.passage;
  String? book;
  SearchLimits? limits;
  Verse? lastReadVerse;
  List<Verse> results = [];
  bool chapterView = false;
  final readingAddresses = <String, Map<String, Map<int, Map<int, Verse>>>>{};
  bool reverseResults = false;
  bool highlightResults = true;
  Set<String> resultKeys = {};
  static const fontFamilies = {
    'system': 'Do sistema',
    'serif': 'Com serifa',
    'sans-serif': 'Sem serifa',
    'monospace': 'Monoespaçada',
  };
  static const fontFallbacks = {
    'serif': ['Times New Roman', 'Georgia', 'Liberation Serif', 'DejaVu Serif'],
    'sans-serif': ['Arial', 'Helvetica', 'Liberation Sans', 'DejaVu Sans'],
    'monospace': [
      'Courier New',
      'Menlo',
      'Liberation Mono',
      'DejaVu Sans Mono',
    ],
  };
  List<String> get readingFontFallback =>
      fontFallbacks[fontFamily == 'system' ? 'serif' : fontFamily]!;
  String fontFamily = 'system';
  double fontSize = 14;
  String analysisFontFamily = 'system';
  double analysisFontSize = 14;
  bool showSearchPanel = true;
  bool showAnalysisPanel = true;
  bool stackedPanels = false;
  bool saving = false;
  Word? selectedWord;
  String? selectedWordEdition;
  String? selectedLatinForm;
  bool selectedTransliteration = false;
  final patriarchalAnnotations = <String, Verse>{};
  String? inspectedEdition;
  String? selectedWordReference;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(handleCommandKey);
    tabs = TabController(length: 3, vsync: this);
    loading = load();
  }

  Future<void> load() async {
    final bundled = await loadBundledLibrary();
    library = bundled.library;
    apparatus = bundled.apparatus;
    uhal = bundled.uhal;
    ubs = bundled.ubs;
    portugueseGlosses = bundled.portugueseGlosses;
    wiktionaryGlosses = bundled.wiktionaryGlosses;
    customLexicon = await CustomLexicon.load();
    bdb = bundled.bdb;
    greekLexicon = bundled.greekLexicon;
    greekFormLemmatizer = GreekFormLemmatizer(greekLexicon);
    hebrewExamples = bundled.hebrewExamples;
    edition = library.editions.keys.first;
    updateSelection();
    if (kIsWeb) {
      // Fetch the online-only translations without blocking the local
      // library; the first catalog entry becomes the default online
      // translation, as in the simple web reader.
      OnlineBible.catalog().then((catalog) {
        if (!mounted || catalog.isEmpty) return;
        setState(() {
          onlineBibles = catalog;
          if (onlineEditionId == null ||
              !catalog.any((bible) => bible.id == onlineEditionId)) {
            onlineEditionId = catalog.first.id;
          }
        });
      });
    }
    if (!kIsWeb) {
      final support = await getApplicationSupportDirectory();
      // Windows derives this folder from the product name in the executable.
      final legacy = Directory(
        '${support.parent.path}${Platform.pathSeparator}scripture_forge',
      );
      final directory = Platform.isWindows && await legacy.exists()
          ? legacy
          : support;
      await directory.create(recursive: true);
      stateFile = File('${directory.path}${Platform.pathSeparator}estudo.json');
      preferencesFile = File(
        '${directory.path}${Platform.pathSeparator}preferencias.json',
      );
      westminsterFile = File(
        '${directory.path}${Platform.pathSeparator}westminster.wts',
      );
      if (await westminsterFile.exists()) {
        try {
          westminster = await compute(
            WestminsterMorphology.parse,
            await westminsterFile.readAsString(),
          );
        } on FormatException {
          // A damaged optional module must not prevent opening the library.
        } on FileSystemException {
          // The file may have been moved while the library was starting.
        }
      }
      lxtFile = File('${directory.path}${Platform.pathSeparator}lxt.json.gz');
      if (await lxtFile.exists()) {
        try {
          final bytes = await lxtFile.readAsBytes();
          final verses = await compute(parseLxt, (
            bytes: bytes,
            lexicon: greekLexicon,
          ));
          registerLxt(verses, await buildBgt(verses));
        } on FormatException {
          // A damaged optional edition can be reimported from Arquivo.
        } on FileSystemException {
          // The optional edition may have been removed during startup.
        }
      }
    }
    if (!library.editions.containsKey(bgtEdition)) {
      library.editions[bgtEdition] = await buildBgt(const {});
      library.sources[bgtEdition] = 'Transliteração grega em alfabeto latino · NT: Robinson–Pierpont 2005 (NTB)';
    }
    if (kIsWeb && !library.editions.containsKey(lxtEdition)) {
      await registerBundledLxt();
    }
    if (!kIsWeb) {
      if (await stateFile.exists()) {
        final saved = jsonDecode(
          await stateFile.readAsString(encoding: utf8),
        ) as Map<String, dynamic>;
        imports.addAll(List<String>.from(saved['imports'] as List));
        for (final source in (saved['localResources'] as List? ?? [])) {
          localResources.add(
            LocalResource.fromJson(Map<String, dynamic>.from(source as Map)),
          );
        }
        notes.addAll(Map<String, String>.from(saved['notes'] as Map));
        chapterNotes.addAll(
          Map<String, String>.from((saved['chapterNotes'] ?? {}) as Map),
        );
        final savedCards = (saved['cards'] ?? {}) as Map;
        for (final entry in savedCards.entries) {
          cards[entry.key as String] = VocabularyCard.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
        bookmarks.addAll(
          Map<String, String>.from((saved['bookmarks'] ?? {}) as Map),
        );
        glossary.addAll(
          Map<String, String>.from((saved['glossary'] ?? {}) as Map),
        );
        syntaxSource = (saved['syntaxSource'] as String?) ?? '';
        final savedLists = (saved['verseLists'] ?? {}) as Map;
        for (final entry in savedLists.entries) {
          verseLists[entry.key as String] = List<String>.from(
            entry.value as List,
          );
        }
        for (final source in imports) {
          library.importEdition(source);
        }
        final session = saved['workspaceSession'];
        if (session is Map<String, dynamic>) loadWorkspaceSession(session);
        if (saved['savedStudies'] case final Map<String, dynamic> stored) {
          for (final entry in stored.entries) {
            if (entry.value case final Map<String, dynamic> data) {
              savedStudies[entry.key] = data;
            }
          }
        } else if (session is Map<String, dynamic>) {
          savedStudies['Sessão anterior'] = session;
        }
      }
    }
    await loadPreferences();
  }

  bool get hasActiveSearch =>
      command?.source.isNotEmpty == true || search.text.trim().isNotEmpty;

  void saveSearchPreference() {
    lastSearchSnapshot = hasActiveSearch
        ? encodeWorkspace(captureWorkspace())
        : null;
    savePreferences();
  }

  /// Ensures an enabled edition is selected and a verse is available for
  /// the reading panel when no saved position exists (for example, the
  /// first web visit, where there is no local preferences file).
  void ensureReadingSelection() {
    if (!editionEnabled(edition) && enabledEditions.firstOrNull != null) {
      final previousReading = readingEdition;
      edition = enabledEditions.first;
      if (editionEnabled(previousReading)) readingSource = previousReading;
      book = null;
    }
    if (currentVerse == null) {
      readingSource = null;
      reference = editionEnabled(edition)
          ? library.editions[edition]!.keys.firstOrNull ?? ''
          : '';
    }
  }

  Future<void> loadPreferences() async {
    if (kIsWeb) {
      ensureReadingSelection();
      updateSelection(preserveReading: true);
      return;
    }
    try {
      if (await preferencesFile.exists()) {
        final data = jsonDecode(
          await preferencesFile.readAsString(),
        ) as Map<String, dynamic>;
        final family = data['fontFamily'];
        if (family is String && fontFamilies.containsKey(family))
          fontFamily = family;
        final analysisFamily = data['analysisFontFamily'];
        if (analysisFamily is String &&
            fontFamilies.containsKey(analysisFamily)) {
          analysisFontFamily = analysisFamily;
        }
        if (data['analysisFontSize'] case final num size) {
          analysisFontSize = size.toDouble().clamp(12.0, 24.0);
        }
        final savedSize = data['fontSize'];
        if (savedSize is num) fontSize = savedSize.toDouble().clamp(12.0, 24.0);
        if (data['navigationWidth'] case final num width)
          navigationWidth = width.toDouble();
        if (data['analysisWidth'] case final num width)
          analysisWidth = width.toDouble();
        if (data['showSearchPanel'] case final bool visible)
          showSearchPanel = visible;
        if (data['showAnalysisPanel'] case final bool visible)
          showAnalysisPanel = visible;
        if (data['stackedPanels'] case final bool stacked)
          stackedPanels = stacked;
        final byName = AnalysisPage.values.asNameMap();
        if (data['analysisOrder'] case final List savedOrder) {
          analysisOrder = {
            ...savedOrder
                .whereType<String>()
                .map((name) => byName[name])
                .nonNulls,
            ...AnalysisPage.values,
          }.toList();
        }
        if (data['hiddenAnalysisPages'] case final List hidden) {
          hiddenAnalysisPages.addAll(
            hidden.whereType<String>().map((name) => byName[name]).nonNulls,
          );
        }
        keepAnalysisPageVisible();
        hiddenLexicalSources.addAll(
          (data['hiddenLexicalSources'] as List? ?? []).whereType<String>(),
        );
        disabledEditions.addAll(
          (data['disabledEditions'] as List? ?? []).whereType<String>(),
        );
        if (data.containsKey('lastSearch')) {
          final saved = decodeWorkspace(data['lastSearch']);
          lastSearchSnapshot = saved == null ? null : encodeWorkspace(saved);
          command = saved?.command;
          commandInput.text = saved?.commandText ?? '';
          search.text = saved?.search ?? '';
          if (saved != null) {
            edition = saved.edition;
            reference = saved.reference;
            mode = saved.mode;
            book = saved.book;
            limits = saved.limits;
            chapterView = saved.chapterView;
          }
        }
        final savedEdition = currentEditionName(
          data['searchEdition'] as String?,
        );
        if (editionEnabled(savedEdition)) edition = savedEdition!;
        if (data['readingEditions'] case final List selected) {
          readingEditions = selected
              .whereType<String>()
              .map(currentEditionName)
              .whereType<String>()
              .toList();
        }
        if (data['reading'] case final Map reading) {
          final source = currentEditionName(reading['edition'] as String?);
          final key = reading['reference'] as String?;
          if (source != null &&
              key != null &&
              editionEnabled(source) &&
              library.editions[source]!.containsKey(key)) {
            readingSource = source == edition ? null : source;
            reference = key;
            chapterView = reading['chapterView'] == true;
          }
        }
      }
    } on FormatException {
      // Leave the restored workspace usable if preferences are damaged.
    } on TypeError {
      // Older preference files may be incomplete.
    } on FileSystemException {
      // Missing preferences do not prevent access to the library.
    }
    ensureReadingSelection();
    updateSelection(preserveReading: true);
    if (lastSearchSnapshot == null && hasActiveSearch) {
      lastSearchSnapshot = encodeWorkspace(captureWorkspace());
    }
  }

  void savePreferences({bool confirm = false}) {
    if (kIsWeb) return;
    final data = jsonEncode({
      'lastSearch': lastSearchSnapshot,
      'fontFamily': fontFamily,
      'fontSize': fontSize,
      'analysisFontFamily': analysisFontFamily,
      'analysisFontSize': analysisFontSize,
      'navigationWidth': navigationWidth,
      'analysisWidth': analysisWidth,
      'showSearchPanel': showSearchPanel,
      'showAnalysisPanel': showAnalysisPanel,
      'stackedPanels': stackedPanels,
      'searchEdition': edition,
      'readingEditions': readingEditions,
      'disabledEditions': disabledEditions.toList(),
      'reading': {
        'edition': readingEdition,
        'reference': reference,
        'chapterView': chapterView,
      },
      'hiddenLexicalSources': hiddenLexicalSources.toList(),
      'analysisOrder': analysisOrder.map((page) => page.name).toList(),
      'hiddenAnalysisPages': hiddenAnalysisPages
          .map((page) => page.name)
          .toList(),
    });
    preferenceWrites = preferenceWrites.then((_) async {
      try {
        final temporary = File('${preferencesFile.path}.tmp');
        await temporary.writeAsString(data, flush: true);
        await temporary.rename(preferencesFile.path);
        if (confirm && mounted) message('Preferências salvas.');
      } on FileSystemException {
        if (mounted) message('Não foi possível salvar as preferências locais.');
      }
    });
  }

  Future<void> save(
    List<String> editions,
    Map<String, String> annotations,
    VoidCallback apply, {
    Map<String, String>? savedBookmarks,
    Map<String, String>? savedGlossary,
    Map<String, List<String>>? savedLists,
    String? savedSyntax,
    Map<String, String>? savedChapterNotes,
    Map<String, VocabularyCard>? savedCards,
    Map<String, dynamic>? workspaceSession,
    Map<String, Map<String, dynamic>>? studySessions,
    List<LocalResource>? savedResources,
  }) async {
    if (saving) return;
    if (kIsWeb) {
      if (mounted) setState(apply);
      return;
    }
    setState(() => saving = true);
    try {
      final temporary = File('${stateFile.path}.tmp');
      await temporary.writeAsString(
        jsonEncode({
          'imports': editions,
          'notes': annotations,
          'chapterNotes': savedChapterNotes ?? chapterNotes,
          'cards': (savedCards ?? cards).map(
            (key, card) => MapEntry(key, card.toJson()),
          ),
          'bookmarks': savedBookmarks ?? bookmarks,
          'glossary': savedGlossary ?? glossary,
          'verseLists': savedLists ?? verseLists,
          'syntaxSource': savedSyntax ?? syntaxSource,
          'workspaceSession': workspaceSession ?? savedWorkspace,
          'savedStudies': studySessions ?? savedStudies,
          'localResources': (savedResources ?? localResources)
              .map((resource) => resource.toJson())
              .toList(),
        }),
        encoding: utf8,
        flush: true,
      );
      await temporary.rename(stateFile.path);
      if (mounted) setState(apply);
    } on FileSystemException catch (error) {
      if (mounted) message('Falha ao salvar os dados locais. ${error.message}');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<String?> editText(String title, String initial, String hint) async {
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 540,
          child: TextFormField(
            initialValue: initial,
            onChanged: (text) => value = text,
            decoration: InputDecoration(hintText: hint),
            minLines: 6,
            maxLines: 10,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, value),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> importPastedJson() async {
    final source = await editText(
      'Importar JSON',
      '',
      '{"edicao":"Minha edição","versiculos":[{"referencia":"João 1:1","texto":"…"}]}',
    );
    if (source == null || !mounted) return;
    try {
      await installLocalJson(source);
    } on FormatException catch (error) {
      if (mounted) message('Falha na importação. ${error.message}');
    }
  }

  Future<Map<String, Verse>> buildBgt(Map<String, Verse> oldTestament) {
    final newTestament = library.editions[rp2005Edition]!;
    return runIsolated(
      () => transliteratedBible(oldTestament.values, newTestament.values),
    );
  }

  /// Fetches a bundled web asset streamed by `api.php`, with retries
  /// for the CDN's intermittent HTTP 429 responses.
  Future<List<int>> fetchBundledAsset(String name) async {
    const waits = [1, 3, 6, 12];
    Object? lastError;
    for (var attempt = 0; attempt <= waits.length; attempt++) {
      try {
        return await fetchStudyBytes('../api.php?action=asset&name=$name');
      } catch (error) {
        lastError = error;
        if (attempt < waits.length) {
          await Future<void>.delayed(Duration(seconds: waits[attempt]));
        }
      }
    }
    throw lastError!;
  }

  /// Registers the bundled Septuaginta (CrossWire LXX 3.2) on the web
  /// so the Old Testament reading order includes it, as it did before
  /// the web fixes. Failure only leaves the edition unavailable.
  Future<void> registerBundledLxt() async {
    try {
      final zipBytes = await fetchBundledAsset('LXX-3.2.zip');
      final canonBytes = await fetchBundledAsset('lxt_sword_canon.json');
      final module = await runIsolated(
        () => prepareLxtImport((
          bytes: zipBytes,
          lexicon: greekLexicon,
          canon: utf8.decode(canonBytes),
        )),
      );
      registerLxt(module.verses, await buildBgt(module.verses));
    } catch (_) {
      // The Septuaginta is optional; the library still opens without it.
    }
  }

  bool isNewTestamentVerse(Verse verse) {
    final index = canonicalBibleBooks.indexOf(verse.book);
    return index >= 39 && index < 66;
  }

  void registerLxt(
    Map<String, Verse> verses,
    Map<String, Verse> transliterated,
  ) {
    library.lxxEditions.addAll([lxtEdition, bgtEdition]);
    library.editions[lxtEdition] = verses;
    library.sources[lxtEdition] = lxtAttribution;
    readingAddresses.remove(lxtEdition);
    library.editions[bgtEdition] = transliterated;
    library.sources[bgtEdition] = 'Transliteração grega em alfabeto latino · AT: Rahlfs (LXT) · NT: Robinson–Pierpont 2005 (NTB)';
    readingAddresses.remove(bgtEdition);
  }

  void openLxt() {
    if (!library.editions.containsKey(lxtEdition)) {
      importLxt();
      return;
    }
    setState(() {
      disabledEditions.remove(lxtEdition);
      readingEditions = {
        ...(readingEditions ?? defaultEditionOrder),
        lxtEdition,
      }.toList();
    });
    if (currentVerse == null ||
        readingEdition != lxtEdition ||
        edition != lxtEdition) {
      changeReadingEdition(lxtEdition);
    }
    tabs.animateTo(1);
    savePreferences();
  }

  Future<void> importLxt() async {
    if (kIsWeb) {
      message('A Septuaginta LXT local não pode ser instalada na versão web.');
      return;
    }
    setState(() => importingLxt = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Septuaginta Rahlfs',
            extensions: ['zip', 'gz'],
            mimeTypes: ['application/zip', 'application/gzip'],
            uniformTypeIdentifiers: [
              'public.zip-archive',
              'org.gnu.gnu-zip-archive',
            ],
          ),
        ],
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      final canon = file.name.toLowerCase().endsWith('.zip')
          ? await rootBundle.loadString('assets/corpora/lxt_sword_canon.json')
          : null;
      final module = await compute(prepareLxtImport, (
        bytes: bytes,
        lexicon: greekLexicon,
        canon: canon,
      ));
      if (!mounted) return;
      final temporary = File('${lxtFile.path}.tmp');
      await temporary.writeAsBytes(module.bytes, flush: true);
      await temporary.rename(lxtFile.path);
      if (!mounted) return;
      final bgt = await buildBgt(module.verses);
      if (!mounted) return;
      setState(() => registerLxt(module.verses, bgt));
      openLxt();
      message('Septuaginta LXT instalada na biblioteca local.');
    } on FormatException catch (error) {
      if (mounted) message(error.message);
    } on FileSystemException catch (error) {
      if (mounted)
        message('Falha ao abrir ou salvar a Septuaginta. ${error.message}');
    } on PlatformException catch (error) {
      if (mounted)
        message(error.message ?? 'Falha ao abrir o seletor de arquivos.');
    } finally {
      if (mounted) setState(() => importingLxt = false);
    }
  }

  Future<void> importLocalFile(TextKind kind) async {
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            label: kind.label,
            extensions: [...kind.inputs, 'gz', 'zip'],
            mimeTypes: [
              'application/json',
              'text/plain',
              'text/csv',
              'text/markdown',
              'text/tab-separated-values',
              'application/xml',
              'text/xml',
              'application/gzip',
              'application/zip',
              'application/octet-stream',
            ],
            uniformTypeIdentifiers: [
              'public.json',
              'public.plain-text',
              'public.comma-separated-values-text',
              'public.tab-separated-values-text',
              'public.xml',
              'public.zip-archive',
              'org.gnu.gnu-zip-archive',
              'public.data',
            ],
          ),
        ],
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      final source = await compute(importResourceFile, (
        kind: kind,
        name: file.name,
        bytes: bytes,
      ));
      if (mounted) await installLocalJson(source);
    } on FormatException catch (error) {
      if (mounted) message('Falha na importação. ${error.message}');
    } on FileSystemException catch (error) {
      if (mounted) message('Não foi possível ler o arquivo. ${error.message}');
    } on PlatformException catch (error) {
      if (mounted)
        message(
          error.message ?? 'Não foi possível abrir o seletor de arquivos.',
        );
    }
  }

  Future<void> exportText(TextKind kind) async {
    final sources = <String, LocalResource?>{
      if (kind == TextKind.bible)
        for (final name in library.editions.keys) name: null
      else ...{
        for (final name in builtInExports[kind]!) name: null,
        for (final resource in localResources)
          if (resource.kind == kind.resourceKind) resource.title: resource,
      },
    };
    if (sources.isEmpty) {
      message('Importe um recurso deste tipo para exportá-lo.');
      return;
    }
    var title = sources.containsKey(edition) ? edition : sources.keys.first;
    var format = kind.outputs.first;
    var compression = TextCompression.none;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Exportar ${kind.label.toLowerCase()}'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField(
                initialValue: title,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Texto'),
                items: [
                  for (final name in sources.keys)
                    DropdownMenuItem(
                      value: name,
                      child: Text(name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => title = value!,
              ),
              DropdownButtonFormField(
                initialValue: format,
                decoration: const InputDecoration(labelText: 'Formato'),
                items: [
                  for (final value in kind.outputs)
                    DropdownMenuItem(
                      value: value,
                      child: Text(value.toUpperCase()),
                    ),
                ],
                onChanged: (value) => format = value!,
              ),
              DropdownButtonFormField(
                initialValue: compression,
                decoration: const InputDecoration(labelText: 'Compactação'),
                items: [
                  for (final value in TextCompression.values)
                    DropdownMenuItem(value: value, child: Text(value.label)),
                ],
                onChanged: (value) => compression = value!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Exportar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final base = title
          .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '_')
          .replaceFirst(RegExp(r'[. ]+$'), '');
      final name = '$base.$format';
      final fileName = '$name${compression.suffix}';
      final text = kind != TextKind.bible
          ? serializeLocalResource(
              sources[title] ?? await loadBuiltInExport(kind, title),
              format,
            )
          : serializeBible(
              title,
              library.editions[title]!.values,
              format,
              rtl: library.rightToLeft.contains(title),
              source: library.sources[title],
            );
      final bytes = await compute(
        (input) => encodeResourceFile(input.$1, input.$2, input.$3),
        (name, text, compression),
      );
      if (!mounted) return;
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final saved = await const MethodChannel('scripture_forge/export')
            .invokeMethod<bool>('save', {'name': fileName, 'bytes': bytes});
        if (saved != true) return;
      } else {
        final location = await getSaveLocation(suggestedName: fileName);
        if (location == null) return;
        await XFile.fromData(bytes, name: fileName).saveTo(location.path);
      }
      if (mounted) message('Arquivo exportado.');
    } on FormatException catch (error) {
      if (mounted) message('Falha na exportação. ${error.message}');
    } on FileSystemException catch (error) {
      if (mounted) message('Falha ao salvar. ${error.message}');
    } on PlatformException catch (error) {
      if (mounted) message(error.message ?? 'Falha ao salvar o arquivo.');
    }
  }

  Future<void> installLocalJson(String source) async {
    final raw = jsonDecode(source);
    if (raw is! Map<String, dynamic>)
      throw const FormatException('O JSON precisa conter um objeto.');
    if (raw.containsKey('tipo')) {
      final resource = LocalResource.fromJson(raw);
      if (localResources.any(
        (item) => normalize(item.title) == normalize(resource.title),
      )) {
        throw FormatException(
          'Já existe um recurso chamado “${resource.title}”.',
        );
      }
      final updated = [...localResources, resource];
      await save(
        imports,
        notes,
        () => localResources.add(resource),
        savedResources: updated,
      );
      if (mounted && localResources.contains(resource))
        message('Recurso salvo na biblioteca local.');
      return;
    }
    final staging = Library()..editions.addAll(library.editions);
    final name = staging.importEdition(source);
    await save([...imports, source], notes, () {
      imports.add(source);
      library.editions[name] = staging.editions[name]!;
      if (staging.rightToLeft.contains(name)) library.rightToLeft.add(name);
      if (staging.sources[name] case final source?)
        library.sources[name] = source;
      edition = name;
      search.clear();
      commandInput.text = command?.source ?? commandInput.text;
      mode = SearchMode.passage;
      book = null;
      limits = null;
      updateSelection();
      tabs.animateTo(0);
    });
  }

  void openLocalResource(LocalResource resource, {String? entry}) {
    if (!showLexicalSource('local:${resource.title}')) {
      message('Esta fonte está desabilitada.');
      return;
    }
    final paragraphs = entry != null
        ? entry.split(RegExp(r'\n\s*\n'))
        : resource.kind == LocalResourceKind.book
        ? resource.text.split(RegExp(r'\n\s*\n'))
        : resource.entries.entries
              .map((item) => '${item.key}\n${item.value}')
              .toList();
    showDialog<void>(
      context: context,
      builder: (context) => ReferenceReader(
        title: resource.title,
        source: resource.source.isEmpty
            ? '${resource.kind.label} · Arquivo local'
            : resource.source,
        paragraphs: Future.value(paragraphs),
      ),
    );
  }

  void showLocalResources() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Biblioteca local'),
        content: SizedBox(
          width: 460,
          height: 400,
          child: localResources.isEmpty
              ? const Center(
                  child: Text('Importe edições e obras pelo menu Ferramentas.'),
                )
              : ListView(
                  children: [
                    for (final resource in localResources)
                      ListTile(
                        title: Text(resource.title),
                        subtitle: Text(resource.kind.label),
                        onTap: () {
                          Navigator.pop(dialogContext);
                          openLocalResource(resource);
                        },
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> editNote({required String key, required bool byChapter}) async {
    final target = byChapter ? chapterNotes : notes;
    final updated = await editText(
      byChapter ? 'Nota do capítulo' : 'Nota do versículo',
      target[key] ?? '',
      'Registre suas observações.',
    );
    if (updated == null || !mounted) return;
    final annotations = {...target};
    if (updated.trim().isEmpty) {
      annotations.remove(key);
    } else {
      annotations[key] = updated.trim();
    }
    await save(imports, byChapter ? notes : annotations, () {
      target
        ..clear()
        ..addAll(annotations);
    }, savedChapterNotes: byChapter ? annotations : null);
  }

  Future<bool> storeCard(String key, VocabularyCard? card) async {
    if (saving) return false;
    final updated = {...cards};
    if (card == null) {
      updated.remove(key);
    } else {
      updated[key] = card;
    }
    await save(imports, notes, () {
      cards
        ..clear()
        ..addAll(updated);
    }, savedCards: updated);
    return identical(cards[key], card);
  }

  Future<void> addCard(Word word) async {
    final key = glossaryKey(word);
    if (cards.containsKey(key)) return;
    final prompt = word.lemma.isEmpty ? word.form : word.lemma;
    final answer = await editText(
      'Novo cartão · $prompt',
      word.gloss,
      'Digite uma glosa ou tradução.',
    );
    if (!mounted || answer == null || answer.trim().isEmpty) return;
    final verse = currentVerse;
    final card = VocabularyCard(
      prompt: prompt,
      answer: answer.trim(),
      reference: selectedWordReference ?? verse?.reference ?? '',
      due: DateTime.now().toUtc(),
    );
    if (await storeCard(key, card) && mounted)
      message('Cartão adicionado ao baralho.');
  }

  void showFlashcards() {
    showDialog<void>(
      context: context,
      builder: (context) => FlashcardsDialog(cards: cards, saveCard: storeCard),
    );
  }

  String glossaryKey(Word word) => word.strong.isNotEmpty
      ? word.strong
      : normalize(word.lemma.isEmpty ? word.form : word.lemma);

  Future<void> editGlossary(Word word) async {
    final key = glossaryKey(word);
    final updated = await editText(
      'Entrada do léxico pessoal',
      glossary[key] ?? '',
      word.lemma,
    );
    if (!mounted || updated == null) return;
    final snapshot = {...glossary};
    if (updated.trim().isEmpty) {
      snapshot.remove(key);
    } else {
      snapshot[key] = updated.trim();
    }
    await save(imports, notes, () {
      glossary
        ..clear()
        ..addAll(snapshot);
    }, savedGlossary: snapshot);
  }

  Future<void> storeVerseList(List<String> references) async {
    if (references.isEmpty || saving) return;
    final name = await editText(
      'Salvar lista de versículos',
      '',
      'Nome da lista',
    );
    if (!mounted || name == null || name.trim().isEmpty) return;
    final title = name.trim();
    if (title == 'Marcadores' || verseLists.containsKey(title)) {
      message('Escolha um nome que ainda não esteja em uso.');
      return;
    }
    final updated = {...verseLists, title: references};
    await save(
      imports,
      notes,
      () => verseLists[title] = references,
      savedLists: updated,
    );
  }

  Future<void> showVerseLists() async {
    if (verseLists.isEmpty && bookmarks.isEmpty) {
      message(
        'Salve resultados de pesquisa em uma lista ou marque um versículo.',
      );
      return;
    }
    final output = await showDialog<({String? reference, List<String>? list})>(
      context: context,
      builder: (context) => VerseListsDialog(
        lists: {
          if (bookmarks.isNotEmpty) 'Marcadores': bookmarks.values.toList(),
          ...verseLists,
        },
      ),
    );
    if (!mounted || output == null) return;
    if (output.reference case final reference?) {
      openReference(reference);
    } else if (output.list case final list?) {
      await storeVerseList(list);
    }
  }

  Workspace captureWorkspace() => (
    edition: edition,
    readingSource: readingSource,
    reference: reference,
    search: search.text,
    commandText: commandInput.text,
    command: command,
    mode: mode,
    book: book,
    limits: limits,
    chapterView: chapterView,
    analysisPage: analysisPage,
    readingEditions: readingEditions,
  );

  Map<String, Object?> encodeWorkspace(Workspace workspace) => {
    'edition': workspace.edition,
    'reference': workspace.reference,
    'readingSource': workspace.readingSource,
    'search': workspace.search,
    'commandText': workspace.commandText,
    'command': workspace.command?.source,
    'mode': workspace.mode.name,
    'book': workspace.book,
    'limits': workspace.limits?.source,
    'chapterView': workspace.chapterView,
    'analysisPage': workspace.analysisPage.name,
    'readingEditions': workspace.readingEditions?.toList(),
  };

  String? currentEditionName(String? name) => switch (name) {
    'Grego · Robinson–Pierpont' ||
    'Grego · Robinson–Pierpont 2005' => rp2005Edition,
    _ => name,
  };

  Workspace? decodeWorkspace(Object? value) {
    if (value == null) return null;
    final data = value as Map<String, dynamic>;
    final savedEdition = currentEditionName(data['edition'] as String?);
    if (savedEdition == null || !library.editions.containsKey(savedEdition)) {
      return null;
    }
    final activeCommand = data['command'] as String?;
    return (
      edition: savedEdition,
      reference: data['reference'] as String,
      readingSource: currentEditionName(data['readingSource'] as String?),
      search: data['search'] as String,
      commandText: data['commandText'] as String,
      command: activeCommand == null
          ? null
          : SearchCommand.parse(activeCommand),
      mode: SearchMode.values.byName(data['mode'] as String),
      book: data['book'] as String?,
      limits: data['limits'] is String
          ? SearchLimits.parse(data['limits'] as String)
          : null,
      chapterView: data['chapterView'] as bool,
      analysisPage: AnalysisPage.values.byName(data['analysisPage'] as String),
      readingEditions: (data['readingEditions'] as List?)
          ?.whereType<String>()
          .map(currentEditionName)
          .whereType<String>()
          .where(library.editions.containsKey)
          .toSet()
          .toList(),
    );
  }

  void loadWorkspaceSession(Map<String, dynamic> synced) {
    try {
      final restored = (synced['workspaces'] as List)
          .map(decodeWorkspace)
          .toList();
      final names = List<int>.from(synced['names'] as List);
      final active = synced['active'] as int;
      if (restored.isEmpty ||
          names.length != restored.length ||
          active < 0 ||
          active >= restored.length)
        return;
      workspaces
        ..clear()
        ..addAll(restored);
      workspaceNames
        ..clear()
        ..addAll(names);
      nextWorkspaceName = names.reduce((a, b) => a > b ? a : b) + 1;
      activeWorkspace = active;
      commandHistory.clear();
      commandVersions.clear();
      commandHistory.addAll(
        (synced['history'] as List? ?? []).cast<String>().take(15),
      );
      if (synced['historyVersions'] case final Map<String, dynamic> versions)
        commandVersions.addAll(
          versions.map((key, value) => MapEntry(key, value as String)),
        );
      navigationWidth =
          (synced['navigationWidth'] as num?)?.toDouble() ?? navigationWidth;
      analysisWidth =
          (synced['analysisWidth'] as num?)?.toDouble() ?? analysisWidth;
      savedWorkspace = synced;
      restoreWorkspace(restored[active]);
    } on FormatException {
      // An unreadable command in a saved session must not block the library.
    } on TypeError {
      // Older or incomplete session data can be omitted safely.
    } on ArgumentError {
      // Skip modes or tabs that are no longer available.
    }
  }

  Future<void> saveWorkspaceSession() async {
    if (saving) return;
    final entered = await editText('Salvar estudo', '', 'Nome do estudo');
    final title = entered?.trim() ?? '';
    if (!mounted || saving || title.isEmpty) return;
    if (savedStudies.containsKey(title)) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Substituir estudo salvo?'),
          content: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Substituir'),
            ),
          ],
        ),
      );
      if (!mounted || replace != true || saving) return;
    }
    final session = <String, dynamic>{
      'workspaces': [
        for (var i = 0; i < workspaces.length; i++)
          if (i == activeWorkspace)
            encodeWorkspace(captureWorkspace())
          else if (workspaces[i] case final workspace?)
            encodeWorkspace(workspace)
          else
            null,
      ],
      'names': [...workspaceNames],
      'active': activeWorkspace,
      'history': [...commandHistory],
      'historyVersions': Map.of(commandVersions),
      'navigationWidth': navigationWidth,
      'analysisWidth': analysisWidth,
    };
    await save(
      imports,
      notes,
      () {
        savedWorkspace = session;
        savedStudies[title] = session;
      },
      workspaceSession: session,
      studySessions: {...savedStudies, title: session},
    );
    if (mounted && identical(savedWorkspace, session)) {
      saveSearchPreference();
      message('Estudo salvo.');
    }
  }

  Future<void> openSavedStudy() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Abrir estudo'),
        children: [
          if (savedStudies.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Nenhum estudo salvo. Use Arquivo → Salvar estudo.'),
            ),
          for (final title in savedStudies.keys)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, title),
              child: Text(title),
            ),
        ],
      ),
    );
    if (!mounted || name == null) return;
    final session = savedStudies[name];
    if (session == null) return;
    setState(() => loadWorkspaceSession(session));
    saveSearchPreference();
  }

  Future<void> chooseStudiesToClose() async {
    final selected = <int>{activeWorkspace};
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Fechar estudos'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, name) in workspaceNames.indexed)
                CheckboxListTile(
                  title: Text('Estudo $name'),
                  value: selected.contains(index),
                  onChanged: (checked) => refresh(() {
                    if (checked == true) {
                      selected.add(index);
                    } else {
                      selected.remove(index);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, true),
              child: const Text('Fechar selecionados'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    if (selected.length == workspaces.length) {
      setState(() {
        workspaces
          ..clear()
          ..add(null);
        workspaceNames
          ..clear()
          ..add(nextWorkspaceName++);
        activeWorkspace = 0;
        restoreWorkspace(null);
      });
    } else {
      for (final index in selected.toList()..sort((a, b) => b.compareTo(a))) {
        closeWorkspace(index);
      }
    }
    saveSearchPreference();
  }

  Future<void> configureTypography() async {
    var editAnalysis = false;
    var family = fontFamily;
    var size = fontSize;
    var rightFamily = analysisFontFamily;
    var rightSize = analysisFontSize;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Fonte e tamanho'),
          content: SizedBox(
            width: 365,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<bool>(
                  initialValue: editAnalysis,
                  decoration: const InputDecoration(labelText: 'Aplicar a'),
                  items: const [
                    DropdownMenuItem(
                      value: false,
                      child: Text('Texto bíblico'),
                    ),
                    DropdownMenuItem(
                      value: true,
                      child: Text('Coluna direita'),
                    ),
                  ],
                  onChanged: (value) =>
                      refresh(() => editAnalysis = value ?? false),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(editAnalysis),
                  initialValue: editAnalysis ? rightFamily : family,
                  decoration: const InputDecoration(labelText: 'Tipo de fonte'),
                  items: [
                    for (final entry in fontFamilies.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    refresh(() {
                      if (editAnalysis) {
                        rightFamily = value;
                      } else {
                        family = value;
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Tamanho base: ${(editAnalysis ? rightSize : size).round()}',
                ),
                Slider(
                  min: 12,
                  max: 24,
                  divisions: 12,
                  value: editAnalysis ? rightSize : size,
                  onChanged: (value) => refresh(() {
                    if (editAnalysis) {
                      rightSize = value;
                    } else {
                      size = value;
                    }
                  }),
                ),
                Text(
                  editAnalysis
                      ? 'Léxico · Análise da forma'
                      : 'No princípio · Ἐν ἀρχῇ · בְּרֵאשִׁית',
                  style: TextStyle(
                    fontSize: editAnalysis ? rightSize : size * 23 / 14,
                    fontFamily: editAnalysis
                        ? (rightFamily == 'system' ? null : rightFamily)
                        : (family == 'system' ? 'serif' : family),
                    fontFamilyFallback:
                        fontFallbacks[editAnalysis
                            ? rightFamily
                            : (family == 'system' ? 'serif' : family)],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      fontFamily = family;
      fontSize = size;
      analysisFontFamily = rightFamily;
      analysisFontSize = rightSize;
    });
    savePreferences();
  }

  void restoreWorkspace(Workspace? workspace) {
    edition = workspace?.edition ?? library.editions.keys.first;
    reference = workspace?.reference ?? '';
    final source = workspace?.readingSource;
    readingSource = library.editions.containsKey(source) ? source : null;
    search.text = workspace?.search ?? '';
    commandInput.text = workspace?.commandText ?? '';
    command = workspace?.command;
    mode = workspace?.mode ?? SearchMode.passage;
    book = workspace?.book;
    limits = workspace?.limits;
    lastReadVerse = null;
    chapterView = workspace?.chapterView ?? false;
    analysisPage = workspace?.analysisPage ?? AnalysisPage.word;
    keepAnalysisPageVisible();
    readingEditions = workspace?.readingEditions;
    commandError = null;
    updateSelection(preserveReading: true);
  }

  void selectWorkspace(int index) {
    if (index == activeWorkspace) return;
    setState(() {
      workspaces[activeWorkspace] = captureWorkspace();
      activeWorkspace = index;
      restoreWorkspace(workspaces[index]);
    });
  }

  void addWorkspace() {
    setState(() {
      workspaces[activeWorkspace] = captureWorkspace();
      workspaces.add(null);
      workspaceNames.add(nextWorkspaceName++);
      activeWorkspace = workspaces.length - 1;
      restoreWorkspace(null);
      tabs.animateTo(0);
    });
  }

  void closeWorkspace(int index) {
    if (workspaces.length == 1) return;
    setState(() {
      workspaces[activeWorkspace] = captureWorkspace();
      workspaces.removeAt(index);
      workspaceNames.removeAt(index);
      if (index < activeWorkspace) {
        activeWorkspace--;
      } else if (index == activeWorkspace) {
        if (activeWorkspace >= workspaces.length) activeWorkspace--;
        restoreWorkspace(workspaces[activeWorkspace]);
      }
    });
  }

  void rememberCommand(String source) {
    if (source.isEmpty) return;
    commandHistory.remove(source);
    commandHistory.insert(0, source);
    commandVersions[source] = edition;
    if (commandHistory.length > 15) {
      commandVersions.remove(commandHistory.removeLast());
    }
  }

  String? commandEdition(String input) {
    final explicit = RegExp(
      r'^v\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(input);
    final key = normalize(explicit?.group(1) ?? input);
    if (const ['rp', 'rp2005'].contains(key) && editionEnabled(rp2005Edition))
      return rp2005Edition;
    final known = editionCodes.entries
        .where((entry) => entry.value.toLowerCase() == key)
        .firstOrNull
        ?.key;
    if (known != null && editionEnabled(known)) return known;
    return enabledEditions.where((name) => normalize(name) == key).firstOrNull;
  }

  void recallCommand(String input, {bool execute = false}) {
    final version = commandVersions[input];
    if (version != null &&
        version != edition &&
        library.editions.containsKey(version)) {
      setState(() {
        edition = version;
        book = null;
        limits = null;
        updateSelection();
      });
    }
    if (execute) {
      runCommand(input);
    } else {
      commandInput.value = TextEditingValue(
        text: input,
        selection: TextSelection.collapsed(offset: input.length),
      );
    }
  }

  void cycleHistory(int direction) {
    if (commandHistory.isEmpty) return;
    if (historyIndex == -1) historyDraft = commandInput.text;
    historyIndex = (historyIndex + direction).clamp(
      -1,
      commandHistory.length - 1,
    );
    recallCommand(
      historyIndex == -1 ? historyDraft : commandHistory[historyIndex],
    );
  }

  void clearCommandLine() {
    commandInput.text = command?.source ?? '';
    setState(() {
      commandError = null;
      historyIndex = -1;
    });
  }

  bool runDisplayCommand(String text) {
    final match = RegExp(
      r'^(display|d|parallel|p)(?:\s+(.+))?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return false;
    final parallel = ['p', 'parallel'].contains(match[1]!.toLowerCase());
    final args = match[2];
    if (args == null)
      throw const FormatException('Informe as siglas das edições.');
    final chosen = parallel
        ? <String>{}
        : (readingEditions ?? defaultEditionOrder).toSet();
    for (final item in args.split(RegExp(r'\s+'))) {
      if (item.toLowerCase() == 'clear') {
        chosen.clear();
        continue;
      }
      if (item.toLowerCase() == 'all') {
        chosen.addAll(enabledEditions);
        continue;
      }
      final language = switch (normalize(item)) {
        'grego' || 'greek' => const [
          rp2005Edition,
          bgtEdition,
          'Grego · Patriarcal de 1904',
          lxtEdition,
        ],
        'hebraico' || 'hebrew' => const [wlcEdition, bhtEdition],
        'ingles' || 'english' => const ['World English Bible'],
        'portugues' || 'portuguese' => const ['Bíblia Portuguesa Mundial'],
        _ => null,
      };
      if (language != null) {
        chosen.addAll(language.where(editionEnabled));
        continue;
      }
      final remove = item.startsWith('-');
      final name = commandEdition(
        item.startsWith(RegExp(r'[+-]')) ? item.substring(1) : item,
      );
      if (name == null) throw FormatException('Edição desconhecida: $item.');
      if (remove) {
        chosen.remove(name);
      } else {
        chosen.add(name);
      }
    }
    setState(() {
      readingEditions = chosen.toList();
      commandError = null;
      rememberCommand(text);
      if (parallel) {
        chapterView = false;
        tabs.animateTo(1);
      }
    });
    savePreferences();
    return true;
  }

  String expandCommandReference(String text) {
    final qualified = RegExp(r'^(\S+)\s+(.+\d:\d+)$').firstMatch(text);
    if (qualified != null) {
      final version = commandEdition(qualified[1]!);
      if (version != null) {
        final citation = canonicalCitation(qualified[2]!);
        final verse = library.editions[version]?[normalize(citation)];
        if (verse != null) {
          return library.equivalentVerse(verse, version, edition)?.reference ??
              citation;
        }
        return citation;
      }
    }
    final numeric = RegExp(r'^(\d+)(?::(\d+))?$').firstMatch(text);
    final last = currentVerse ?? lastReadVerse;
    if (numeric == null || last?.address == null) return text;
    return numeric[2] == null
        ? '${last!.chapter}:$text'
        : '${last!.book} $text';
  }

  void runCommand(String input) {
    final text = input.trim();
    historyIndex = -1;
    if (text.isEmpty) return;
    if (commandEdition(text) case final selected?) {
      setState(() {
        edition = selected;
        book = null;
        limits = null;
        commandInput.text = command?.source ?? text;
        commandError = null;
        rememberCommand(text);
        updateSelection();
      });
      if (hasActiveSearch) saveSearchPreference();
      return;
    }
    if (RegExp(r'^v\s+', caseSensitive: false).hasMatch(text)) {
      setState(() => commandError = 'Edição não encontrada.');
      return;
    }
    if (const ['clear', 'c'].contains(text.toLowerCase())) {
      clearCommandLine();
      return;
    }
    final limit = RegExp(
      r'^(?:l|limits)(?:\s+(.+))?$',
      caseSensitive: false,
    ).firstMatch(text);
    try {
      if (runDisplayCommand(text)) return;
      if (limit != null) {
        final filter = limit[1];
        final name = filter == null
            ? null
            : searchBooks
                  .where(
                    (candidate) =>
                        normalize(candidate) ==
                        normalize(biblicalBook(filter) ?? filter),
                  )
                  .firstOrNull;
        final range = filter != null && name == null
            ? SearchLimits.parse(filter)
            : null;
        setState(() {
          book = name;
          limits = range;
          commandError = null;
          commandInput.text = command?.source ?? text;
          rememberCommand(text);
          updateSelection();
        });
        if (hasActiveSearch) saveSearchPreference();
        return;
      }
      final expanded = expandCommandReference(text);
      final parsed = SearchCommand.parse(expanded);
      final wholeChapter =
          !SearchCommand.isExplicit(expanded) &&
          RegExp(r'^.+\s+\d+$').hasMatch(canonicalCitation(expanded));
      setState(() {
        command = parsed;
        highlightResults = true;
        commandError = null;
        search.clear();
        commandInput.text = text;
        chapterView = wholeChapter;
        rememberCommand(text);
        updateSelection();
        if (currentVerse != null &&
            !SearchCommand.isExplicit(expanded) &&
            RegExp(r'\d').hasMatch(expanded)) {
          tabs.animateTo(1);
        }
      });
      saveSearchPreference();
    } on FormatException catch (error) {
      setState(() => commandError = error.message);
    }
  }

  void showCommandHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Linha de comando'),
        scrollable: true,
        content: const Text(
          'REFERÊNCIAS\n'
          'João 1:1 abre o versículo. João 1 abre o capítulo.\n'
          'João 1:1-5 abre um intervalo. Digite 2:3 ou 5 para usar o último livro ou capítulo.\n'
          'WLC Salmos 3:2 converte a referência quando houver equivalência conhecida.\n\n'
          'BUSCAS\n'
          '.luz vida exige ambos. /luz vida aceita qualquer um. !trevas exclui o termo.\n'
          '.port* e .wom{ae}n usam curingas e conjuntos de caracteres.\n'
          "'luz * vida aceita uma palavra entre os termos. 'luz *3 vida aceita até três.\n"
          "'jesus !o cristo exclui uma palavra naquela posição.\n"
          'A busca .fé obras;3 encontra os termos a até três versículos de distância.\n'
          ';no princípio criou;2 permite que a frase atravesse versículos.\n'
          '(.graça).3(/fé obras) combina buscas em versículos próximos.\n'
          '~^No princípio é uma expressão regular sensível a maiúsculas.\n'
          'lema:λόγος, .*@G3056 e .λόγος@N-* consultam edições anotadas.\n\n'
          'ATALHOS\n'
          'l nt ou limits Rom 1:1-10 limita a busca. l limpa os limites.\n'
          'WEB muda a edição ativa. display clear BPM WLC organiza a leitura.\n'
          'parallel BPM WEB WLC abre as edições no painel central.\n'
          'Use ↑ e ↓ para o histórico e F2 para focar o campo. Para apagar a consulta, use Limpar comando ativo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void updateSelection({bool preserveReading = false}) {
    if (!preserveReading) readingSource = null;
    if (!hasActiveSearch || !editionEnabled(edition)) {
      results = [];
    } else if (command case final active?) {
      results = active.search(
        library,
        edition,
        book: book,
        within: limits?.contains,
      );
    } else if (mode == SearchMode.passage &&
        SearchCommand.isExplicit(search.text)) {
      try {
        results = SearchCommand.parse(search.text)
            .search(library, edition, book: book, within: limits?.contains);
      } on FormatException {
        results = [];
      }
    } else {
      results = library.search(
        edition,
        mode == SearchMode.passage
            ? canonicalCitation(search.text)
            : search.text,
        mode: mode,
        book: book,
      );
    }
    if (command == null && limits != null) {
      final scope = limits!;
      results = results.where(scope.contains).toList();
    }
    if (reverseResults) results = results.reversed.toList();
    resultKeys = {for (final verse in results) verse.key};
    if ((!preserveReading || currentVerse == null) &&
        results.every((verse) => verse.key != reference)) {
      reference = results.isEmpty ? '' : results.first.key;
    }
    lastReadVerse = currentVerse ?? lastReadVerse;
    selectedWord = null;
    inspectedEdition = null;
  }

  void findWord(
    String query,
    SearchMode searchMode,
    String wordEdition, {
    String? displayText,
  }) {
    setState(() {
      edition = wordEdition;
      search.text = query;
      commandInput.text =
          displayText ??
          switch (searchMode) {
            SearchMode.strong => 'strong:$query',
            SearchMode.lemma => 'lema:$query',
            _ => query,
          };
      mode = searchMode;
      command = null;
      highlightResults = true;
      book = null;
      limits = null;
      updateSelection();
      tabs.animateTo(0);
    });
    saveSearchPreference();
  }

  void openReference(
    String citation, {
    String? preferredEdition,
    bool fromReading = false,
  }) {
    citation = canonicalCitation(citation);
    final key = normalize(citation);
    String? target;
    final current = preferredEdition ?? edition;
    if (editionEnabled(current) &&
        library.editions[current]!.containsKey(key)) {
      target = current;
    } else {
      for (final entry in library.editions.entries) {
        if (editionEnabled(entry.key) && entry.value.containsKey(key)) {
          target = entry.key;
          break;
        }
      }
    }
    if (target == null) {
      message('Esta referência está indisponível na biblioteca.');
      return;
    }
    setState(() {
      readingSource = target == edition ? null : target;
      reference = key;
      selectedWord = null;
      inspectedEdition = null;
      lastReadVerse = currentVerse;
      if (!fromReading) chapterView = false;
      tabs.animateTo(1);
    });
    savePreferences();
  }

  void showSynopsis() {
    showDialog<void>(
      context: context,
      builder: (context) =>
          SynopsisDialog(library: library, initialEdition: edition),
    );
  }

  Future<void> copySearchResults() => copyText(
    results.map((verse) => '${verse.reference}\t${verse.text}').join('\n'),
    'Concordância copiada como TSV.',
  );

  Future<void> copyText(String value, String feedback) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) message(feedback);
  }

  Future<void> toggleBookmark(Verse verse) async {
    final updated = {...bookmarks};
    if (updated.remove(verse.key) == null) {
      updated[verse.key] = verse.reference;
    }
    await save(imports, notes, () {
      bookmarks
        ..clear()
        ..addAll(updated);
    }, savedBookmarks: updated);
  }

  void showBookmarks() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Versículos marcados'),
        content: SizedBox(
          width: 400,
          height: 360,
          child: bookmarks.isEmpty
              ? const Center(child: Text('Nenhum versículo marcado.'))
              : ListView(
                  children: [
                    for (final entry in bookmarks.entries)
                      ListTile(
                        title: Text(entry.value),
                        onTap: () {
                          Navigator.pop(context);
                          openReference(entry.value);
                        },
                      ),
                  ],
                ),
        ),
        actions: [
          if (currentVerse case final verse?)
            TextButton(
              onPressed: saving
                  ? null
                  : () {
                      Navigator.pop(context);
                      toggleBookmark(verse);
                    },
              child: Text(
                bookmarks.containsKey(verse.key)
                    ? 'Remover marcador atual'
                    : 'Marcar versículo atual',
              ),
            ),
          TextButton(
            onPressed: bookmarks.isEmpty
                ? null
                : () => copyText(
                    bookmarks.values.join('\n'),
                    'Referências copiadas.',
                  ),
            child: const Text('Copiar referências'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> showAtlas() async {
    final currentlyReading = reference.isEmpty ? null : reference;
    final loadingAtlas = loadAtlas();
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => FutureBuilder<AtlasData>(
        future: loadingAtlas,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return AtlasDialog(
              data: snapshot.data!,
              currentReference: currentlyReading,
            );
          }
          return AlertDialog(
            title: const Text('Atlas bíblico'),
            content: snapshot.hasError
                ? const Text('Falha ao carregar o atlas.')
                : const Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: CircularProgressIndicator(),
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      ),
    );
    if (mounted && selected != null) openReference(selected);
  }

  Future<void> showSyntax() async {
    while (mounted) {
      if (syntaxSource.isNotEmpty) {
        final sentences = parseConllu(syntaxSource);
        final selected = await showDialog<String>(
          context: context,
          builder: (context) => SyntaxDialog(sentences: sentences),
        );
        if (!mounted || selected == null) return;
        if (selected.isNotEmpty) {
          openReference(selected);
          return;
        }
      }
      if (saving) return;
      final input = await editText(
        'Importar corpus CoNLL-U',
        syntaxSource,
        'Cole o conteúdo de um corpus CoNLL-U. Use # ref = Gênesis 1:1 para vincular uma frase.',
      );
      if (!mounted || input == null) return;
      try {
        parseConllu(input);
        await save(
          imports,
          notes,
          () => syntaxSource = input,
          savedSyntax: input,
        );
        if (syntaxSource != input) return;
      } on FormatException catch (error) {
        message(error.message);
        return;
      }
    }
  }

  Future<void> showContexts() async {
    final citation = await showDialog<String>(
      context: context,
      builder: (context) => ContextSearchDialog(
        corpus: library.editions[edition]!.values.where(
          (verse) => book == null || verse.book == book,
        ),
        initial: search.text,
        rtl: library.rightToLeft.contains(edition),
      ),
    );
    if (mounted && citation != null) openReference(citation);
  }

  void showVocabulary() {
    final corpus = library.editions[edition]!;
    final sources = <String, Iterable<Verse>>{
      'Resultados da pesquisa': results,
      'Edição atual': corpus.values,
      for (final name
          in corpus.values
              .map((verse) => verse.book)
              .where((name) => name.isNotEmpty)
              .toSet())
        'Livro · $name': corpus.values.where((verse) => verse.book == name),
      for (final entry in verseLists.entries)
        'Lista · ${entry.key}': entry.value
            .map((ref) => corpus[normalize(ref)])
            .whereType<Verse>(),
    };
    showDialog<void>(
      context: context,
      builder: (context) => VocabularyDialog(sources: sources),
    );
  }

  void showSearchReport() {
    showDialog<void>(
      context: context,
      builder: (context) => SearchReportDialog(
        matches: results,
        corpus: library.editions[edition]!.values,
      ),
    );
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(handleCommandKey);
    search.dispose();
    commandInput.dispose();
    commandFocus.dispose();
    tabs.dispose();
    super.dispose();
  }

  Verse? get currentVerse => editionEnabled(readingEdition)
      ? (library.editions[readingEdition]?[reference])
      : null;

  Set<String> get searchBooks => library.editions[edition]!.values
      .map((verse) => verse.book)
      .where((name) => name.isNotEmpty)
      .toSet();

  void setSearchBook(String? name) {
    setState(() {
      book = name;
      limits = null;
      updateSelection();
    });
    if (hasActiveSearch) saveSearchPreference();
  }

  Future<void> configureSearchLimits() async {
    final selection = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Limitar pesquisa por livro'),
        children: [
          for (final name in ['', ...searchBooks])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, name),
              child: Text(name.isEmpty ? 'Todos os livros' : name),
            ),
        ],
      ),
    );
    if (mounted && selection != null) {
      setSearchBook(selection.isEmpty ? null : selection);
    }
  }

  void keepAnalysisPageVisible() {
    if (hiddenAnalysisPages.contains(analysisPage)) {
      analysisPage = visibleAnalysisPages.firstOrNull ?? analysisPage;
    }
  }

  void toggleAnalysisPage(AnalysisPage page) {
    setState(() {
      if (hiddenAnalysisPages.remove(page)) {
        if (visibleAnalysisPages.length == 1) analysisPage = page;
      } else {
        hiddenAnalysisPages.add(page);
        keepAnalysisPageVisible();
      }
    });
    savePreferences();
  }

  void moveAnalysisPage(AnalysisPage page, AnalysisPage target) {
    final newIndex = analysisOrder.indexOf(target);
    setState(() {
      analysisOrder.remove(page);
      analysisOrder.insert(newIndex, page);
    });
    savePreferences();
  }

  void openAnalysisPage(AnalysisPage page) {
    final wasHidden = hiddenAnalysisPages.contains(page);
    setState(() {
      hiddenAnalysisPages.remove(page);
      analysisPage = page;
      showAnalysisPanel = true;
      tabs.animateTo(2);
    });
    if (wasHidden) savePreferences();
  }

  void showSources() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Fontes e informações bibliográficas'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in library.sources.entries)
            ListTile(title: Text(entry.key), subtitle: Text(entry.value)),
          const ListTile(
            title: Text('Anotações hebraicas'),
            subtitle: Text('Open Scriptures Hebrew Bible · CC BY 4.0'),
          ),
          const ListTile(title: Text(uhalName), subtitle: Text(uhalCredit)),
          const ListTile(
            title: Text('Léxicos e domínios UBS'),
            subtitle: Text(ubsCredit),
          ),
          const ListTile(title: Text(bdbName), subtitle: Text(bdbCredit)),
          const ListTile(
            title: Text('Comentário bíblico'),
            subtitle: Text('Robert Jamieson, A. R. Fausset e David Brown'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );

  void selectTool(StudyTool tool) {
    switch (tool) {
      case StudyTool.resultOrder:
        setState(() {
          reverseResults = !reverseResults;
          results = results.reversed.toList();
        });
      case StudyTool.searchLimits:
        configureSearchLimits();
      case StudyTool.clearHighlight:
        setState(() => highlightResults = false);
      case StudyTool.lexicon:
        openAnalysisPage(AnalysisPage.word);
      case StudyTool.references:
        openAnalysisPage(AnalysisPage.references);
      case StudyTool.notes:
        openAnalysisPage(AnalysisPage.notes);
      case StudyTool.chapter:
        setState(() {
          chapterView = !chapterView;
          tabs.animateTo(1);
        });
        savePreferences();
      case StudyTool.interlinear:
        openAnalysisPage(AnalysisPage.interlinear);
      case StudyTool.commentary:
        openAnalysisPage(AnalysisPage.commentary);
      case StudyTool.criticalApparatus:
        if (currentVerse case final verse?) apparatus.show(context, verse);
      case StudyTool.copyResults:
        copySearchResults();
      case StudyTool.toggleSearchPanel:
        setState(() => showSearchPanel = !showSearchPanel);
      case StudyTool.toggleAnalysisPanel:
        setState(() => showAnalysisPanel = !showAnalysisPanel);
      case StudyTool.stackedPanels:
        setState(() => stackedPanels = !stackedPanels);
      case StudyTool.newWorkspace:
        addWorkspace();
      case StudyTool.closeWorkspace:
        closeWorkspace(activeWorkspace);
      case StudyTool.sources:
        showSources();
      case StudyTool.about:
        versionLabel.then((version) {
          if (mounted)
            showAboutDialog(
              context: context,
              applicationName: 'hermenegese',
              applicationVersion: version,
              applicationIcon: const Icon(Icons.auto_stories_outlined),
              children: const [
                Text('Auxiliar de leitura, pesquisa e estudo bíblico.'),
              ],
            );
        });
      case StudyTool.searchEdition:
        configureSearchEdition();
      case StudyTool.readingEditions:
        configureReadingEditions();
      case StudyTool.enabledEditions:
        configureEnabledEditions();
      case StudyTool.textSources:
        configureLexicalSources();
      case StudyTool.readingOrder:
        configureReadingOrder();
      case StudyTool.synopsis:
        showSynopsis();
      case StudyTool.manuscripts:
        apparatus.showCatalogue(context);
      case StudyTool.verseLists:
        showVerseLists();
      case StudyTool.atlas:
        showAtlas();
      case StudyTool.flashcards:
        showFlashcards();
      case StudyTool.grammar:
        openAnalysisPage(AnalysisPage.grammar);
      case StudyTool.manual:
        showUserManual(context);
      case StudyTool.syntax:
        showSyntax();
      case StudyTool.contexts:
        showContexts();
      case StudyTool.vocabulary:
        showVocabulary();
      case StudyTool.importLxt:
        importLxt();
      case StudyTool.openLxt:
        openLxt();
      case StudyTool.importEdition:
        importLocalFile(TextKind.bible);
      case StudyTool.importLexicon:
        importLocalFile(TextKind.lexicon);
      case StudyTool.importCommentary:
        importLocalFile(TextKind.commentary);
      case StudyTool.importBook:
        importLocalFile(TextKind.book);
      case StudyTool.exportEdition:
        exportText(TextKind.bible);
      case StudyTool.exportLexicon:
        exportText(TextKind.lexicon);
      case StudyTool.exportCommentary:
        exportText(TextKind.commentary);
      case StudyTool.exportBook:
        exportText(TextKind.book);
      case StudyTool.pasteEdition:
        importPastedJson();
      case StudyTool.localResources:
        showLocalResources();
      case StudyTool.report:
        showSearchReport();
      case StudyTool.bookmarks:
        showBookmarks();
      case StudyTool.commandHelp:
        showCommandHelp();
      case StudyTool.saveWorkspace:
        saveWorkspaceSession();
      case StudyTool.openStudy:
        openSavedStudy();
      case StudyTool.closeStudies:
        chooseStudiesToClose();
      case StudyTool.savePreferences:
        savePreferences(confirm: true);
      case StudyTool.typography:
        configureTypography();
      case StudyTool.updates:
        showDialog<void>(
          context: context,
          builder: (context) => ReferenceReader(
            title: 'Atualizações',
            source: 'Histórico de versões',
            paragraphs: rootBundle
                .loadString('CHANGELOG.md')
                .then(
                  (text) => text
                      .split(RegExp(r'(?=^## )', multiLine: true))
                      .skip(1)
                      .map(
                        (block) => block.trim().replaceFirst('## ', 'Versão '),
                      )
                      .toList(),
                ),
          ),
        );
    }
  }

  bool toolEnabled(StudyTool tool) => switch (tool) {
    StudyTool.importEdition ||
    StudyTool.importLexicon ||
    StudyTool.importCommentary ||
    StudyTool.importBook ||
    StudyTool.pasteEdition ||
    StudyTool.saveWorkspace => !saving,
    StudyTool.report || StudyTool.copyResults => results.isNotEmpty,
    StudyTool.resultOrder => results.length > 1,
    StudyTool.importLxt || StudyTool.openLxt => !importingLxt,
    StudyTool.clearHighlight => activeHighlight() != null && results.isNotEmpty,
    StudyTool.chapter => currentVerse?.chapter.isNotEmpty ?? false,
    StudyTool.interlinear || StudyTool.commentary => currentVerse != null,
    StudyTool.criticalApparatus =>
      currentVerse != null && apparatus.covers(currentVerse!.reference),
    StudyTool.closeWorkspace => workspaces.length > 1,
    StudyTool.toggleSearchPanel || StudyTool.toggleAnalysisPanel =>
      !stackedPanels && MediaQuery.sizeOf(context).width >= 1060,
    StudyTool.stackedPanels => MediaQuery.sizeOf(context).width >= 1060,
    _ => true,
  };

  bool? toolChecked(StudyTool tool) => switch (tool) {
    StudyTool.toggleSearchPanel => showSearchPanel,
    StudyTool.toggleAnalysisPanel => showAnalysisPanel,
    StudyTool.stackedPanels => stackedPanels,
    StudyTool.resultOrder => reverseResults,
    _ => null,
  };

  Widget menuItem(Object item) => switch (item) {
    MenuGroup(:final label, :final items) => SubmenuButton(
      menuChildren: items.map(menuItem).toList(),
      child: Text(label),
    ),
    final AnalysisPage page => CheckboxMenuButton(
      value: !hiddenAnalysisPages.contains(page),
      closeOnActivate: false,
      onChanged: (_) => toggleAnalysisPage(page),
      child: Text(page.label),
    ),
    final StudyTool tool => MenuItemButton(
      onPressed: toolEnabled(tool) ? () => selectTool(tool) : null,
      leadingIcon: switch (toolChecked(tool)) {
        true => const Icon(Icons.check_box),
        false => const Icon(Icons.check_box_outline_blank),
        null => null,
      },
      child: Text(tool.label),
    ),
    _ => throw ArgumentError.value(item),
  };

  Widget desktopMenus() => ColoredBox(
    color: const Color(0xffedf2e8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: MenuBar(
        style: const MenuStyle(
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
          elevation: WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
        ),
        children: studyMenus.map(menuItem).toList(),
      ),
    ),
  );

  Future<void> showMobileMenu() async {
    var group = const MenuGroup('Menu', studyMenus);
    while (mounted) {
      final selected = await showDialog<Object>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(group.label),
          children: [
            for (final item in group.items)
              ListTile(
                title: Text(switch (item) {
                  MenuGroup(:final label) => label,
                  final StudyTool tool => tool.label,
                  final AnalysisPage page => page.label,
                  _ => throw ArgumentError.value(item),
                }),
                trailing: switch (item) {
                  MenuGroup() => const Icon(Icons.chevron_right),
                  final AnalysisPage page => Icon(
                    hiddenAnalysisPages.contains(page)
                        ? Icons.check_box_outline_blank
                        : Icons.check_box,
                  ),
                  _ => null,
                },
                enabled: item is! StudyTool || toolEnabled(item),
                onTap: () => Navigator.pop(context, item),
              ),
          ],
        ),
      );
      if (!mounted || selected == null) return;
      if (selected is MenuGroup) {
        group = selected;
      } else if (selected is AnalysisPage) {
        toggleAnalysisPage(selected);
      } else if (selected is StudyTool) {
        selectTool(selected);
        return;
      }
    }
  }

  Widget workspaceStrip() => Material(
    color: const Color(0xffe3ecdf),
    child: SizedBox(
      height: 43,
      child: Row(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                for (var i = 0; i < workspaces.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: Material(
                      color: activeWorkspace == i
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: () => selectWorkspace(i),
                            child: Text('Estudo ${workspaceNames[i]}'),
                          ),
                          if (workspaces.length > 1)
                            IconButton(
                              tooltip: 'Fechar estudo ${workspaceNames[i]}',
                              onPressed: () => closeWorkspace(i),
                              icon: const Icon(Icons.close, size: 16),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ),
                  ),
                Tooltip(
                  message: 'Dois cliques para criar um estudo',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onDoubleTap: addWorkspace,
                    child: const SizedBox(width: 100),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: addWorkspace,
            tooltip: 'Nova aba de estudo',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    ),
  );

  Widget resizeHandle(ValueChanged<double> onDelta) => MouseRegion(
    cursor: SystemMouseCursors.resizeColumn,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (event) => onDelta(event.delta.dx),
      child: const SizedBox(
        width: 9,
        child: Center(child: VerticalDivider(width: 1, thickness: 1)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wideScreen = MediaQuery.sizeOf(context).width >= 1060;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        toolbarHeight: wideScreen ? 42 : 54,
        title: FutureBuilder<String>(
          future: versionLabel,
          builder: (context, snapshot) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Flexible(
                child: Text(
                  'hermenegese',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (snapshot.data case final version?)
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    version,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xffffe8a6),
                    ),
                  ),
                ),
            ],
          ),
        ),
        leading: const Icon(Icons.auto_stories_outlined, color: gold),
        actions: [
          if (!wideScreen)
            FutureBuilder<void>(
              future: loading,
              builder: (context, snapshot) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu),
                onPressed:
                    snapshot.connectionState == ConnectionState.done &&
                        !snapshot.hasError
                    ? showMobileMenu
                    : null,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<void>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Falha ao abrir a biblioteca. ${snapshot.error}'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Carregando a biblioteca…'),
                ],
              ),
            );
          }
          return SafeArea(
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.keyL, control: true):
                    focusCommand,
                const SingleActivator(LogicalKeyboardKey.keyL, meta: true):
                    focusCommand,
                const SingleActivator(LogicalKeyboardKey.f2): focusCommand,
              },
              child: Focus(
                autofocus: true,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1060;
                    final leftWidth = wide
                        ? navigationWidth.clamp(
                            235.0,
                            constraints.maxWidth * .36,
                          )
                        : navigationWidth;
                    final rightWidth = wide
                        ? analysisWidth.clamp(
                            275.0,
                            constraints.maxWidth - leftWidth - 345,
                          )
                        : analysisWidth;
                    return Column(
                      children: [
                        if (wide) desktopMenus(),
                        workspaceStrip(),
                        Expanded(
                          child: wide && !stackedPanels
                              ? Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (showSearchPanel) ...[
                                      SizedBox(
                                        width: leftWidth,
                                        child: navigation(),
                                      ),
                                      resizeHandle(
                                        (delta) => setState(() {
                                          navigationWidth = (leftWidth + delta)
                                              .clamp(
                                                235.0,
                                                constraints.maxWidth * .36,
                                              );
                                        }),
                                      ),
                                    ],
                                    Expanded(child: reading()),
                                    if (showAnalysisPanel) ...[
                                      resizeHandle(
                                        (delta) => setState(() {
                                          analysisWidth = (rightWidth - delta)
                                              .clamp(
                                                275.0,
                                                constraints.maxWidth -
                                                    leftWidth -
                                                    345,
                                              );
                                        }),
                                      ),
                                      SizedBox(
                                        width: rightWidth,
                                        child: analysis(),
                                      ),
                                    ],
                                  ],
                                )
                              : Column(
                                  children: [
                                    Material(
                                      color: Colors.white,
                                      child: TabBar(
                                        controller: tabs,
                                        tabs: const [
                                          Tab(
                                            text: 'Pesquisa',
                                            icon: Icon(Icons.search),
                                          ),
                                          Tab(
                                            text: 'Leitura',
                                            icon: Icon(
                                              Icons.menu_book_outlined,
                                            ),
                                          ),
                                          Tab(
                                            text: 'Análise',
                                            icon: Icon(Icons.subject),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: TabBarView(
                                        controller: tabs,
                                        children: [
                                          navigation(),
                                          reading(),
                                          analysis(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget heading(String title, {double size = 24}) => originalScriptText(
    title,
    style: TextStyle(color: ink, fontSize: size, fontWeight: FontWeight.w700),
  );

  void focusCommand() {
    if (!showSearchPanel) setState(() => showSearchPanel = true);
    if (stackedPanels || MediaQuery.sizeOf(context).width < 1060) {
      tabs.animateTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) commandFocus.requestFocus();
    });
  }

  KeyEventResult handleCommandKey(KeyEvent event) {
    if (!commandFocus.hasFocus || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isShiftPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        cycleHistory(1);
      case LogicalKeyboardKey.arrowDown:
        cycleHistory(-1);
      case LogicalKeyboardKey.escape:
        clearCommandLine();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget commandLine() => TextField(
    controller: commandInput,
    focusNode: commandFocus,
    textInputAction: TextInputAction.search,
    onEditingComplete: commandFocus.requestFocus,
    onSubmitted: runCommand,
    onChanged: (_) {
      if (commandError != null) setState(() => commandError = null);
    },
    decoration: InputDecoration(
      labelText: 'Linha de comando',
      hintText: "João 1:1 · .luz vida",
      errorText: commandError,
      errorMaxLines: 3,
      prefixIcon: commandHistory.isEmpty
          ? const Icon(Icons.terminal)
          : PopupMenuButton<String>(
              tooltip: 'Histórico de comandos',
              onSelected: (value) => recallCommand(value, execute: true),
              itemBuilder: (context) => [
                for (final item in commandHistory)
                  PopupMenuItem(
                    value: item,
                    child: Text(item, overflow: TextOverflow.ellipsis),
                  ),
              ],
              icon: const Icon(Icons.history),
            ),
      suffixIcon: IconButton(
        tooltip: 'Executar comando',
        onPressed: () => runCommand(commandInput.text),
        icon: const Icon(Icons.arrow_forward),
      ),
    ),
  );

  SearchHighlight? activeHighlight() {
    if (!highlightResults || !hasActiveSearch || results.isEmpty) return null;
    if (command case final active?) return active.highlights;
    final input = search.text.trim();
    if (input.isEmpty) return null;
    return switch (mode) {
      SearchMode.passage =>
        SearchCommand.isExplicit(input)
            ? SearchCommand.parse(input).highlights
            : SearchHighlight.literal(input),
      SearchMode.boolean => SearchHighlight.boolean(input),
      SearchMode.lemma => SearchCommand.parse('lema:$input').highlights,
      SearchMode.morphology => SearchCommand.parse('morf:$input*').highlights,
      SearchMode.strong => SearchCommand.parse('strong:$input').highlights,
    };
  }

  List<HitRange> readingHits(
    Verse verse,
    String source,
    SearchHighlight? highlight,
  ) {
    if (highlight == null ||
        !library
            .equivalentVerses(verse, source, edition)
            .any((match) => resultKeys.contains(match.key))) {
      return [];
    }
    final direct = highlight.ranges(verse);
    if (source == bhtEdition &&
        (library.rightToLeft.contains(edition) ||
            library.wlcEditions.contains(edition))) {
      final original = library.editions[wlcEdition]?[verse.key];
      if (original == null) return direct;
      final originalHits = highlight.ranges(original);
      final words = mapAnnotatedWords(original);
      final matched = {
        for (final part in words)
          if (originalHits.any(
            (hit) => hit.start < part.end && hit.end > part.start,
          ))
            part.word,
      };
      return [
        for (final link in alignHebrewTransliteration(verse, original))
          if (matched.contains(link.word)) (start: link.start, end: link.end),
      ];
    }
    if (source == bgtEdition && source != edition) {
      final original = [lxtEdition, rp2005Edition]
          .map((name) => library.editions[name]?[verse.key])
          .nonNulls
          .where(
            (candidate) => transliterateGreek(candidate.text) == verse.text,
          )
          .firstOrNull;
      if (original == null) return direct;
      final originalHits = highlight.ranges(original);
      final written = surfaceWords.allMatches(verse.text).toList();
      final greek = surfaceWords.allMatches(original.text).toList();
      if (written.length != greek.length) return direct;
      return [
        for (final (index, token) in greek.indexed)
          if (originalHits.any(
            (hit) => hit.start < token.end && hit.end > token.start,
          ))
            (start: written[index].start, end: written[index].end),
      ];
    }
    return direct;
  }

  Widget buildInterlinear(Verse verse) {
    final hebrewReading = library.wlcEditions.contains(readingEdition);
    final citation = hebrewReading
        ? library.wlcVersification[verse.key] ?? verse.reference
        : verse.reference;
    final hebrewKey = hebrewReading
        ? verse.key
        : library.wlcVersification.entries
                  .where((item) => normalize(item.value) == verse.key)
                  .firstOrNull
                  ?.key ??
              verse.key;
    return InterlinearPanel(
      key: ValueKey((readingEdition, reference)),
      citation: citation,
      hebrew: library.editions[wlcEdition]?[hebrewKey],
      transliteratedHebrew: library.editions[bhtEdition]?[hebrewKey],
    );
  }

  Widget wildcardPreview() => ValueListenableBuilder<TextEditingValue>(
    valueListenable: commandInput,
    builder: (context, value, child) {
      final input =
          commandFocus.hasFocus || command != null || search.text.isEmpty
          ? value.text
          : mode == SearchMode.passage
          ? search.text
          : '';
      final pattern = WordWildcard.patternIn(input);
      if (pattern == null) return const SizedBox.shrink();
      return WildcardPreview(
        corpus: library.editions[edition]!,
        pattern: pattern,
        book: book,
        limits: limits,
        rtl: library.rightToLeft.contains(edition),
        onSelect: (form) => runCommand('.$form'),
      );
    },
  );

  void inspectWord(
    Verse verse,
    String source,
    Word word, {
    required bool tapped,
    String? latinForm,
    bool transliterated = false,
  }) {
    // Holding Shift freezes the right column on the current word:
    // hover (tapped=false) must not change it while the mouse keeps
    // moving. A click/tap still selects explicitly.
    if (!tapped && HardwareKeyboard.instance.isShiftPressed) return;
    if (hiddenAnalysisPages.contains(AnalysisPage.word) ||
        !tapped && analysisPage != AnalysisPage.word)
      return;
    if (inspectedEdition == null &&
        identical(selectedWord, word) &&
        selectedWordEdition == source &&
        selectedLatinForm == latinForm &&
        selectedTransliteration == transliterated &&
        selectedWordReference == verse.reference &&
        !tapped)
      return;
    setState(() {
      inspectedEdition = null;
      selectedWord = word;
      selectedWordEdition = source;
      selectedLatinForm = latinForm;
      selectedTransliteration = transliterated;
      selectedWordReference = verse.reference;
      analysisPage = AnalysisPage.word;
      if (tapped) {
        showAnalysisPanel = true;
        tabs.animateTo(2);
      }
    });
  }

  /// Switches the lexical analysis to a prefix's standalone lemma
  /// (בְּ, לְ, וְ, הַ...) when its link in "Morfologia da forma" is
  /// double-clicked. Builds a synthetic word for that lemma in the
  /// current verse/edition so the usual panel (lemma, root,
  /// morphology, meaning) describes the prefix itself.
  void inspectPrefixWord(String lemma) {
    final verse = currentVerse;
    final source = selectedWordEdition;
    if (verse == null || source == null || lemma.isEmpty) return;
    final morphology = switch (lemma) {
      'בְּ' => 'HR',
      'לְ' => 'HR',
      'כְּ' => 'HR',
      'מִן' => 'HR',
      'וְ' => 'HC',
      'הַ' => 'HTd',
      _ => 'HR',
    };
    final prefixWord = Word(lemma, lemma, '', morphology);
    inspectWord(verse, source, prefixWord, tapped: true);
  }

  void searchReadingText(String source, String query) {
    setState(() {
      if (edition != source) {
        edition = source;
        book = null;
        limits = null;
      }
    });
    runCommand(query);
    tabs.animateTo(0);
  }

  Verse annotatedPatriarchal(Verse verse) =>
      patriarchalAnnotations.putIfAbsent(verse.key, () {
        final parallel = library.editions[rp2005Edition]?[verse.key];
        if (parallel == null || parallel.words.isEmpty) return verse;
        final candidates = <String, List<Word>>{};
        for (final word in parallel.words) {
          final key = tokenize(word.form).firstOrNull;
          if (key != null) (candidates[key] ??= []).add(word);
        }
        return Verse(verse.reference, verse.text, [
          for (final surface in surfaceWords.allMatches(verse.text))
            if (candidates[normalize(surface[0]!)] case final choices?
                when choices.every(
                  (word) =>
                      word.strong == choices.first.strong &&
                      word.morphology == choices.first.morphology,
                ))
              Word(
                surface[0]!,
                choices.first.lemma,
                choices.first.gloss,
                choices.first.morphology,
                strong: choices.first.strong,
                transliteration: choices.first.transliteration,
              )
            else
              Word(surface[0]!, '', '', ''),
        ], true);
      });

  Widget verseText(
    Verse verse,
    String source,
    SearchHighlight? highlight, {
    double size = 23,
  }) => InteractiveVerse(
    key: ValueKey((source, verse.key)),
    verse: source == 'Grego · Patriarcal de 1904'
        ? annotatedPatriarchal(verse)
        : verse,
    editionCode: editionCode(source),
    originalHebrew: source == bhtEdition
        ? (library.editions[wlcEdition]?[verse.key])
        : null,
    rtl: library.rightToLeft.contains(source),
    style: TextStyle(
      fontSize: size * fontSize / 14,
      height: 1.55,
      fontFamily: fontFamily == 'system' ? 'serif' : fontFamily,
      fontFamilyFallback: readingFontFallback,
      color: ink,
    ),
    hits: readingHits(verse, source, highlight),
    onSearch: (query) => searchReadingText(source, query),
    onWord: (word, {required tapped}) {
      if (word.lemma.isEmpty && word.morphology.isEmpty && word.strong.isEmpty)
        return;
      final original = source == bhtEdition
          ? (library.editions[wlcEdition]?[verse.key])
          : null;
      final linked = original == null
          ? null
          : alignHebrewTransliteration(
              verse,
              original,
            ).where((part) => identical(part.word, word)).firstOrNull;
      inspectWord(
        verse,
        switch (source) {
          bhtEdition => wlcEdition,
          'Grego · Patriarcal de 1904' => rp2005Edition,
          _ => source,
        },
        word,
        tapped: tapped,
        transliterated: source == bhtEdition || source == bgtEdition,
        latinForm: linked == null
            ? null
            : verse.text.substring(linked.start, linked.end),
      );
    },
  );

  Widget resultTool(String label, IconData icon, VoidCallback? action) =>
      IconButton(
        tooltip: label,
        iconSize: 18,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          minimumSize: const Size(28, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: action,
        icon: Icon(icon),
      );

  Widget navigation() {
    final matches = results;
    final selected = currentVerse == null
        ? -1
        : matches.indexWhere((verse) => verse.key == reference);
    final highlight = activeHighlight();
    return ColoredBox(
      color: Colors.white,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading('Pesquisa', size: 19),
                  const SizedBox(height: 10),
                  commandLine(),
                  wildcardPreview(),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey((edition, book)),
                    initialValue: book ?? '',
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Livro'),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Todos os livros'),
                      ),
                      for (final name in searchBooks)
                        DropdownMenuItem(
                          value: name,
                          child: Text(name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) =>
                        setSearchBook(value == '' ? null : value),
                  ),
                  const SizedBox(height: 12),
                  if (limits case final scope?)
                    Text('Limites · ${scope.source}'),
                  if (command?.source.isNotEmpty == true ||
                      search.text.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          command = null;
                          commandInput.clear();
                          search.clear();
                          mode = SearchMode.passage;
                          updateSelection(preserveReading: true);
                        });
                        saveSearchPreference();
                      },
                      icon: const Icon(Icons.close),
                      label: const Text('Limpar comando ativo'),
                    ),
                  if (hasActiveSearch) ...[
                    const SizedBox(height: 8),
                    const Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            matches.length == 1
                                ? '1 versículo'
                                : '${matches.length} versículos',
                          ),
                        ),
                        resultTool(
                          'Resultado anterior',
                          Icons.chevron_left,
                          selected > 0
                              ? () => selectResult(matches[selected - 1])
                              : null,
                        ),
                        resultTool(
                          'Próximo resultado',
                          Icons.chevron_right,
                          selected >= 0 && selected + 1 < matches.length
                              ? () => selectResult(matches[selected + 1])
                              : null,
                        ),
                        resultTool(
                          'Distribuição dos resultados',
                          Icons.bar_chart,
                          matches.isEmpty ? null : showSearchReport,
                        ),
                        resultTool(
                          'Salvar resultados em lista',
                          Icons.playlist_add,
                          matches.isEmpty || saving
                              ? null
                              : () => storeVerseList(
                                  matches
                                      .map((verse) => verse.reference)
                                      .toList(),
                                ),
                        ),
                        resultTool(
                          'Copiar concordância',
                          Icons.content_copy,
                          matches.isEmpty ? null : copySearchResults,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (hasActiveSearch && matches.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('Nenhum versículo encontrado.')),
            )
          else if (matches.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              sliver: SliverList.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final verse = matches[index];
                  final key = normalize(verse.reference);
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    selected: reference == key,
                    selectedTileColor: const Color(0xffe6f2ee),
                    title: Text(
                      verse.reference,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text.rich(
                      style: TextStyle(
                        fontFamily: fontFamily == 'system' ? null : fontFamily,
                        fontFamilyFallback: fontFamily == 'system'
                            ? null
                            : readingFontFallback,
                        fontSize: fontSize,
                      ),
                      verseExcerpt(
                        verse.text,
                        highlight?.ranges(verse) ?? const [],
                      ),
                      textDirection: library.rightToLeft.contains(edition)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      selectResult(verse);
                      tabs.animateTo(1);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // The local BibleWorks configuration prioritizes Portuguese, Hebrew,
  // Greek and English. These editions cover those languages in this library.
  static const defaultEditionOrder = [
    'Bíblia Portuguesa Mundial',
    wlcEdition,
    bhtEdition,
    rp2005Edition,
    bgtEdition,
    'Grego · Patriarcal de 1904',
    'World English Bible',
  ];

  List<String> get visibleEditions {
    final selected = readingEditions;
    if (selected == null) {
      return {...defaultEditionOrder, edition}.where(editionEnabled).toList();
    }
    if (selected.isEmpty) return [if (editionEnabled(edition)) edition];
    return selected.where(editionEnabled).toList();
  }

  Future<void> configureSearchEdition() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Edição ativa de pesquisa'),
        children: [
          for (final name in {...visibleEditions, ...enabledEditions})
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, name),
              child: Row(
                children: [
                  Icon(
                    name == edition
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(name == lxtEdition ? 'LXT · $name' : name),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (!mounted || selected == null || selected == edition) return;
    setState(() {
      edition = selected;
      book = null;
      limits = null;
      updateSelection();
    });
    saveSearchPreference();
  }

  Future<void> configureEnabledEditions() async {
    final disabled = {...disabledEditions};
    final chosen = await showHiddenItems('Habilitar versões bíblicas', {
      for (final name in library.editions.keys) name: name,
    }, disabled);
    if (!mounted || chosen == null) return;
    setState(() {
      disabledEditions
        ..clear()
        ..addAll(chosen);
      if (!editionEnabled(edition) && enabledEditions.firstOrNull != null) {
        edition = enabledEditions.first;
        book = null;
      }
      if (!editionEnabled(readingSource)) readingSource = null;
      updateSelection(preserveReading: true);
      if (currentVerse == null && editionEnabled(edition)) {
        reference = library.editions[edition]!.keys.first;
      }
    });
    saveSearchPreference();
  }

  Future<void> configureReadingEditions() async {
    final chosen = (readingEditions ?? defaultEditionOrder).toSet();
    final onlineChosen = {
      ...(visibleOnlineIds ??
          visibleOnlineBibles.map((bible) => bible.id).toSet()),
    };
    final selection = await showDialog<List<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Escolher versões exibidas'),
          content: SizedBox(
            width: 460,
            height: 410,
            child: ListView(
              children: [
                for (final name in enabledEditions)
                  CheckboxListTile(
                    title: Text(name),
                    subtitle: name == edition
                        ? const Text(
                            'Visível enquanto for a edição de pesquisa',
                          )
                        : null,
                    value: chosen.contains(name),
                    onChanged: (value) => refresh(() {
                      if (value == true) {
                        chosen.add(name);
                      } else {
                        chosen.remove(name);
                      }
                    }),
                  ),
                if (onlineBibles.isNotEmpty) ...[
                  const Divider(),
                  const ListTile(
                    title: Text(
                      'Versões online (API.Bible)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (final bible in onlineBibles)
                    CheckboxListTile(
                      title: Text(bible.name),
                      subtitle: Text(bible.code),
                      value: onlineChosen.contains(bible.id),
                      onChanged: (value) => refresh(() {
                        if (value == true) {
                          onlineChosen.add(bible.id);
                        } else {
                          onlineChosen.remove(bible.id);
                        }
                      }),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, chosen.toList()),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (mounted && selection != null) {
      setState(() {
        readingEditions = selection;
        visibleOnlineIds = onlineChosen;
      });
      savePreferences();
    }
  }

  Future<void> configureReadingOrder() async {
    final ordered = (readingEditions ?? defaultEditionOrder)
        .where(editionEnabled)
        .toList();
    final selection = await showDialog<List<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Ordem das versões na coluna central'),
          content: SizedBox(
            width: 460,
            height: 410,
            child: ReorderableListView(
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) => refresh(() {
                ordered.insert(to, ordered.removeAt(from));
              }),
              children: [
                for (var i = 0; i < ordered.length; i++)
                  ListTile(
                    key: ValueKey(ordered[i]),
                    title: Text(ordered[i]),
                    leading: Text('${i + 1}'),
                    trailing: ReorderableDragStartListener(
                      index: i,
                      child: const Tooltip(
                        message: 'Arrastar para reordenar',
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, ordered),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (mounted && selection != null) {
      setState(() => readingEditions = selection);
      savePreferences();
    }
  }

  static const editionCodes = {
    'Bíblia Portuguesa Mundial': 'BPM',
    'World English Bible': 'WEB',
    wlcEdition: 'WLC',
    lxtEdition: 'LXT',
    bhtEdition: 'BHT',
    rp2005Edition: 'NTB',
    bgtEdition: 'BGT',
    'Grego · Patriarcal de 1904': 'PAT',
  };

  String editionCode(String name) {
    if (editionCodes[name] case final known?) return known;
    final initials = RegExp(r'\p{L}[\p{L}\p{N}]*', unicode: true)
        .allMatches(name)
        .take(4)
        .map((part) => String.fromCharCode(part[0]!.runes.first).toUpperCase())
        .join();
    return initials.isEmpty ? name : initials;
  }

  Map<String, Map<int, Map<int, Verse>>> addressesFor(String name) =>
      readingAddresses.putIfAbsent(name, () {
        final index = <String, Map<int, Map<int, Verse>>>{};
        for (final verse in library.editions[name]!.values) {
          final address = verse.address;
          if (address == null) continue;
          final chapter = int.tryParse(address[2]!);
          final number = int.tryParse(address[3]!);
          if (chapter == null || number == null) continue;
          final chapters = index.putIfAbsent(address[1]!, SplayTreeMap.new);
          final verses = chapters.putIfAbsent(chapter, SplayTreeMap.new);
          verses[number] = verse;
        }
        return index;
      });

  void navigateReading(Verse verse, {String? version}) {
    openReference(
      verse.reference,
      preferredEdition: version ?? readingEdition,
      fromReading: true,
    );
  }

  void changeReadingEdition(String version) {
    if (version == edition && version == readingEdition && currentVerse != null)
      return;
    final current = currentVerse;
    final corpus = library.editions[version]!;
    final sameVerse = current == null
        ? null
        : library.equivalentVerse(current, readingEdition, version);
    setState(() {
      edition = version;
      onlineReading = false;
      book = null;
      limits = null;
      updateSelection();
    });
    if (sameVerse != null) {
      navigateReading(sameVerse, version: version);
      saveSearchPreference();
      return;
    }
    final sameBook = current == null
        ? null
        : addressesFor(version)[current.book];
    final chapter = int.tryParse(current?.address?[2] ?? '');
    final nearby = sameBook?[chapter];
    final first =
        nearby?.values.first ??
        sameBook?.values.first.values.first ??
        corpus.values.first;
    navigateReading(first, version: version);
    saveSearchPreference();
    if (current != null) {
      message(
        '${current.reference} não consta nessa edição. Aberto: ${first.reference}.',
      );
    }
  }

  void selectOnlineEdition(String id) {
    if (!onlineBibles.any((bible) => bible.id == id)) return;
    setState(() {
      onlineEditionId = id;
      onlineReading = true;
    });
    savePreferences();
  }

  TextStyle onlineReadingStyle({double size = 23}) => TextStyle(
    fontSize: size * fontSize / 14,
    height: 1.55,
    fontFamily: fontFamily == 'system' ? 'serif' : fontFamily,
    fontFamilyFallback: readingFontFallback,
    color: ink,
  );

  Widget readingSelector<T>({
    required String label,
    required String tooltip,
    required Iterable<T> options,
    T? selected,
    required String Function(T) text,
    required ValueChanged<T> onSelected,
  }) => MenuAnchor(
    style: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(290, 360))),
    menuChildren: [
      for (final item in options)
        MenuItemButton(
          leadingIcon: item == selected
              ? const Icon(Icons.check, size: 16)
              : null,
          onPressed: () => onSelected(item),
          child: Text(text(item)),
        ),
    ],
    builder: (context, controller, child) => Tooltip(
      message: tooltip,
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          minimumSize: const Size(44, 42),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: options.isEmpty
            ? null
            : () => controller.isOpen ? controller.close() : controller.open(),
        child: child!,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        const Icon(Icons.arrow_drop_down, size: 18),
      ],
    ),
  );

  Widget readingNavigation(Verse? verse) {
    final index = editionEnabled(readingEdition)
        ? addressesFor(readingEdition)
        : const <String, Map<int, Map<int, Verse>>>{};
    final bookName = verse?.address?[1];
    final chapterNumber = int.tryParse(verse?.address?[2] ?? '');
    final verseNumber = int.tryParse(verse?.address?[3] ?? '');
    final chapters = index[bookName] ?? const <int, Map<int, Verse>>{};
    final verses = chapters[chapterNumber] ?? const <int, Verse>{};
    final followingBook = bookName == null
        ? null
        : index.keys.skipWhile((name) => name != bookName).skip(1).firstOrNull;
    final followingChapter = chapterNumber == null
        ? null
        : chapters.keys.where((number) => number > chapterNumber).firstOrNull;
    final nextChapter = followingChapter != null
        ? chapters[followingChapter]!.values.first
        : index[followingBook]?.values.first.values.first;
    final followingVerse = verseNumber == null
        ? null
        : verses.keys.where((number) => number > verseNumber).firstOrNull;
    final nextVerse = verses[followingVerse] ?? nextChapter;
    return Material(
      color: const Color(0xffedf2e8),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: chapterView
                    ? 'Voltar ao versículo'
                    : 'Mostrar capítulo inteiro',
                isSelected: chapterView,
                onPressed: verse == null || verse.chapter.isEmpty
                    ? null
                    : () {
                        setState(() => chapterView = !chapterView);
                        savePreferences();
                      },
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
              ),
              readingSelector<String>(
                label: onlineReading && selectedOnlineBible != null
                    ? selectedOnlineBible!.code
                    : editionCode(edition),
                tooltip: onlineReading && selectedOnlineBible != null
                    ? 'Tradução online · ${selectedOnlineBible!.name}'
                    : 'Versão de pesquisa · $edition',
                options: {
                  for (final bible in orderOnlineBibles(onlineBibles))
                    'online:${bible.id}',
                  ...visibleEditions,
                  ...enabledEditions,
                },
                selected: onlineReading ? 'online:$onlineEditionId' : edition,
                text: (name) {
                  if (!name.startsWith('online:')) {
                    return '${editionCode(name)} · $name';
                  }
                  final bible = onlineBibleById(name.substring(7));
                  return bible == null ? name : '${bible.code} · ${bible.name}';
                },
                onSelected: (name) => name.startsWith('online:')
                    ? selectOnlineEdition(name.substring(7))
                    : changeReadingEdition(name),
              ),
              readingSelector<String>(
                label: bookName ?? 'Livro',
                tooltip: 'Selecionar livro',
                options: index.keys,
                selected: bookName,
                text: (name) => name,
                onSelected: (name) =>
                    navigateReading(index[name]!.values.first.values.first),
              ),
              readingSelector<int>(
                label: chapterNumber?.toString() ?? 'Capítulo',
                tooltip: 'Selecionar capítulo',
                options: chapters.keys,
                selected: chapterNumber,
                text: (number) => number.toString(),
                onSelected: (number) =>
                    navigateReading(chapters[number]!.values.first),
              ),
              resultTool(
                'Próximo capítulo',
                Icons.chevron_right,
                nextChapter == null ? null : () => navigateReading(nextChapter),
              ),
              readingSelector<int>(
                label: verseNumber?.toString() ?? 'Versículo',
                tooltip: 'Selecionar versículo',
                options: verses.keys,
                selected: verseNumber,
                text: (number) => number.toString(),
                onSelected: (number) => navigateReading(verses[number]!),
              ),
              resultTool(
                'Próximo versículo',
                Icons.chevron_right,
                nextVerse == null ? null : () => navigateReading(nextVerse),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget reading() => Column(
    children: [
      readingNavigation(currentVerse),
      Expanded(child: readingContent()),
    ],
  );

  void moveReadingEdition(String name, String target) {
    final order = (readingEditions ?? visibleEditions.toList()).toList();
    final targetIndex = order.indexOf(target);
    if (targetIndex < 0 || !order.remove(name)) return;
    order.insert(targetIndex, name);
    setState(() => readingEditions = order);
    savePreferences();
  }

  Widget draggableEditionTitle(String name) {
    final title = readingEditionTitle(name);
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => details.data != name,
      onAcceptWithDetails: (details) => moveReadingEdition(details.data, name),
      builder: (context, candidates, rejected) => LongPressDraggable<String>(
        data: name,
        maxSimultaneousDrags: 1,
        feedback: Material(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xfff9e7a6),
          child: Padding(padding: const EdgeInsets.all(10), child: Text(name)),
        ),
        childWhenDragging: Opacity(opacity: .35, child: title),
        child: ColoredBox(
          color: candidates.isEmpty
              ? Colors.transparent
              : const Color(0xfff9e7a6),
          child: title,
        ),
      ),
    );
  }

  Widget readingEditionTitle(String name) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => inspectEdition(name),
    child: GestureDetector(
      onTap: () => inspectEdition(name, reveal: true),
      onDoubleTap: () {
        changeReadingEdition(name);
        inspectEdition(name);
      },
      child: Text(
        name,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: accent,
        ),
      ),
    ),
  );

  void inspectEdition(String name, {bool reveal = false}) {
    if (hiddenAnalysisPages.contains(AnalysisPage.word)) return;
    if (inspectedEdition == name &&
        analysisPage == AnalysisPage.word &&
        !reveal)
      return;
    setState(() {
      inspectedEdition = name;
      analysisPage = AnalysisPage.word;
      showAnalysisPanel = true;
      if (reveal && MediaQuery.sizeOf(context).width < 1060) tabs.animateTo(2);
    });
  }

  List<Widget> editionDetails(String name) {
    final record = editionProvenance[name];
    return [
      heading(name, size: 20),
      const SizedBox(height: 10),
      SelectableText(
        name == bgtEdition && !library.editions.containsKey(lxtEdition)
            ? library.sources[name]!
            : record?.source ??
                  library.sources[name] ??
                  'Edição local. O arquivo importado não informa a origem.',
      ),
      if (record != null) ...[
        const SizedBox(height: 12),
        const Text(
          'Origem e download',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        for (final url in record.downloads)
          if (name != bgtEdition ||
              library.editions.containsKey(lxtEdition) ||
              !url.contains('crosswire'))
            SelectableText(url),
        const Divider(height: 24),
        SelectableText(
          name == bgtEdition && !library.editions.containsKey(lxtEdition)
              ? 'Transliteração em alfabeto latino do NTB, com as etiquetas disponíveis na fonte.'
              : record.preparation,
        ),
        const SizedBox(height: 6),
        const SelectableText(adaptationCredit),
      ],
    ];
  }

  void showPassageQuotation(Verse start, String source) {
    final chapters = addressesFor(source)[start.book];
    final number = int.tryParse(start.address?[2] ?? '');
    if (chapters == null || number == null) return;
    final following = [start];
    final candidates = chapters.entries
        .where((entry) => entry.key >= number)
        .expand((entry) => entry.value.values)
        .skipWhile((verse) => verse.key != start.key)
        .skip(1)
        .take(149);
    for (final next in candidates) {
      final previous = following.last;
      final previousChapter = int.parse(previous.address![2]!);
      final previousNumber = int.parse(previous.address![3]!);
      final nextChapter = int.parse(next.address![2]!);
      final nextNumber = int.parse(next.address![3]!);
      final consecutive = nextChapter == previousChapter
          ? nextNumber == previousNumber + 1
          : nextChapter == previousChapter + 1 && nextNumber == 1;
      if (!consecutive) break;
      following.add(next);
    }

    var last = 0;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) {
          final quotation = VerseQuotation(
            following.take(last + 1).toList(),
            editionCode(source),
          );
          return AlertDialog(
            title: Text('Copiar texto · ${editionCode(source)}'),
            content: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Início: ${start.reference}'),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: last,
                    decoration: const InputDecoration(
                      labelText: 'Último versículo',
                    ),
                    items: [
                      for (final (index, verse) in following.indexed)
                        DropdownMenuItem(
                          value: index,
                          child: Text(verse.reference),
                        ),
                    ],
                    onChanged: (value) => update(() => last = value ?? 0),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: QuotationSelection(
                        key: ValueKey(last),
                        quotation: quotation,
                        onSearch: (query) {
                          Navigator.pop(dialogContext);
                          searchReadingText(source, query);
                        },
                        builder: (onSelectionChanged, contextMenuBuilder) =>
                            SelectableText.rich(
                              originalScriptTypography(
                                TextSpan(text: quotation.text),
                              ),
                              style: TextStyle(
                                fontFamily: fontFamily == 'system'
                                    ? 'serif'
                                    : fontFamily,
                                fontFamilyFallback: readingFontFallback,
                                fontSize: fontSize,
                              ),
                              textDirection:
                                  library.rightToLeft.contains(source)
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              onSelectionChanged: onSelectionChanged,
                              contextMenuBuilder: contextMenuBuilder,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Fechar'),
              ),
              FilledButton.icon(
                onPressed: () async {
                  await quotation.copy();
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted) message('Citação copiada.');
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copiar tudo'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget copyPassageButton(Verse verse, String source) => IconButton(
    tooltip: 'Copiar versículo ou intervalo',
    icon: const Icon(Icons.content_copy_outlined, size: 18),
    onPressed: () => showPassageQuotation(verse, source),
  );

  Widget readingContent() {
    final verse = currentVerse;
    if (verse == null)
      return const Center(child: Text('Selecione um versículo na pesquisa.'));
    final highlight = activeHighlight();
    // Default order restored from the pre-fix web edition: after the
    // online translations, the local editions follow the testament —
    // AT: WLC, BHT, Septuaginta, Bíblia Grega Transliterada;
    // NT: Novo Testamento Bizantino, Bíblia Grega Transliterada.
    // A customized selection (readingEditions) keeps its own order.
    final versions = readingEditions == null && onlineBibles.isNotEmpty
        ? (isNewTestamentVerse(verse)
                  ? [rp2005Edition, bgtEdition]
                  : [wlcEdition, bhtEdition, lxtEdition, bgtEdition])
              .where(editionEnabled)
              .toList()
        : visibleEditions;
    final online = onlineReading ? selectedOnlineBible : null;
    final onlineChapterPassage = online == null
        ? null
        : OnlineBible.passageId(verse, chapter: true);
    final onlineVersePassage = OnlineBible.passageId(verse);
    final greekReadings = {
      for (final entry in library.editions.entries)
        if (entry.key == rp2005Edition ||
            entry.key == 'Grego · Patriarcal de 1904')
          if (entry.value[reference] case final reading?) entry.key: reading,
    };
    return ListView(
      key: ValueKey((readingEdition, reference, chapterView)),
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          verse.reference,
          style: const TextStyle(
            fontSize: 36,
            color: ink,
            fontFamily: 'serif',
            fontWeight: FontWeight.w700,
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (chapterView) copyPassageButton(verse, readingEdition),
            if (apparatus.covers(verse.reference))
              IconButton(
                tooltip: 'Aparato crítico',
                onPressed: () => apparatus.show(context, verse),
                icon: const Icon(Icons.receipt_long_outlined),
              ),
            if (greekReadings.length == 2)
              IconButton(
                tooltip: 'Variantes entre edições gregas',
                onPressed: () =>
                    showGreekVariants(context, verse, greekReadings),
                icon: const Icon(Icons.difference_outlined),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (chapterView &&
            verse.chapter.isNotEmpty &&
            online != null &&
            onlineChapterPassage != null) ...[
          heading(verse.chapter),
          const SizedBox(height: 8),
          Text(
            online.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 8),
          OnlineBibleReading(
            edition: online,
            passage: onlineChapterPassage,
            style: onlineReadingStyle(size: 20),
            reference: verse.chapter,
            onSearch: (query) => searchReadingText(edition, query),
            onCopied: () => message('Passagem copiada.'),
          ),
        ] else if (chapterView && verse.chapter.isNotEmpty) ...[
          heading(verse.chapter),
          const SizedBox(height: 8),
          readingEditionTitle(readingEdition),
          for (final line
              in addressesFor(
                    readingEdition,
                  )[verse.book]?[int.tryParse(verse.address![2]!)]?.values ??
                  const <Verse>[])
            Container(
              color: line.key == reference ? const Color(0xffe6f2ee) : null,
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: library.rightToLeft.contains(readingEdition)
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    child: InkWell(
                      onTap: () => showPassageQuotation(line, readingEdition),
                      child: Tooltip(
                        message: 'Copiar a partir de ${line.reference}',
                        child: Text(line.address![3]!),
                      ),
                    ),
                  ),
                  Expanded(
                    child: verseText(line, readingEdition, highlight, size: 20),
                  ),
                ],
              ),
            ),
        ] else ...[
          if (onlineVersePassage != null)
            for (final bible in orderedOnlineBibles)
              Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xffdfded7)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${bible.name} · ${bible.code}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      OnlineBibleReading(
                        edition: bible,
                        passage: onlineVersePassage,
                        style: onlineReadingStyle(),
                        reference: verse.reference,
                        onSearch: (query) => searchReadingText(edition, query),
                        onCopied: () => message('Passagem copiada.'),
                      ),
                    ],
                  ),
                ),
              ),
          for (final name in versions)
            for (final parallel in library.equivalentVerses(
              verse,
              readingEdition,
              name,
            ))
              Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xffdfded7)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: draggableEditionTitle(name)),
                          if (parallel.key != verse.key)
                            Tooltip(
                              message: 'Referência equivalente nesta edição',
                              child: Text(
                                '${parallel.book == verse.book ? '' : '\${citationBookCode(parallel.book)} '}'
                                '${parallel.address?[2]}:${parallel.address?[3]}',
                                style: const TextStyle(
                                  color: Color(0xffac2424),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          copyPassageButton(parallel, name),
                        ],
                      ),
                      verseText(parallel, name, highlight),
                      if (parallel.words.isNotEmpty) ...[
                        if (mapAnnotatedWords(parallel).isEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final word in parallel.words)
                                ChoiceChip(
                                  label: originalScriptText(word.form),
                                  selected: identical(selectedWord, word),
                                  onSelected: (_) => inspectWord(
                                    parallel,
                                    name,
                                    word,
                                    tapped: true,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ],
    );
  }

  void selectResult(Verse verse) {
    setState(() {
      readingSource = null;
      lastReadVerse = verse;
      reference = verse.key;
      selectedWord = null;
      inspectedEdition = null;
    });
    savePreferences();
  }

  Widget crossReferences() {
    final mapped = library.wlcEditions.contains(readingEdition)
        ? library.wlcVersification[reference]
        : null;
    final key = mapped == null ? reference : normalize(mapped);
    final web = showLexicalSource('webRefs')
        ? library.crossReferences[key] ?? const <String>[]
        : const <String>[];
    final treasury = showLexicalSource('treasuryRefs')
        ? library.treasuryReferences[key] ?? const <String>[]
        : const <String>[];
    if (web.isEmpty && treasury.isEmpty) {
      return Text(
        reference.isEmpty
            ? 'Selecione um versículo para consultar as referências.'
            : 'Nenhuma referência cruzada disponível.',
      );
    }

    void navigate(String citation) {
      openReference(citation, preferredEdition: 'World English Bible');
    }

    void showAll() {
      final groups = <Widget>[
        if (treasury.isNotEmpty) ...[
          const ListTile(title: Text('Treasury of Scripture Knowledge')),
          for (final citation in treasury)
            ListTile(
              dense: true,
              title: Text(citation),
              onTap: () {
                Navigator.pop(context);
                navigate(citation);
              },
            ),
        ],
        if (web.isNotEmpty) ...[
          const ListTile(title: Text('World English Bible')),
          for (final citation in web)
            ListTile(
              dense: true,
              title: Text(citation),
              onTap: () {
                Navigator.pop(context);
                navigate(citation);
              },
            ),
        ],
      ];
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Referências cruzadas'),
          content: SizedBox(
            width: 390,
            height: 440,
            child: ListView(children: groups),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading('Referências cruzadas', size: 20),
        if (mapped != null) Text('Referência equivalente na KJV · $mapped'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (final citation in {...web, ...treasury}.take(6))
              ActionChip(
                label: Text(citation),
                onPressed: () => navigate(citation),
              ),
          ],
        ),
        TextButton(
          onPressed: showAll,
          child: const Text('Ver referências por fonte'),
        ),
        const Divider(),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<Set<String>?> showHiddenItems(
    String title,
    Map<String, String> sources,
    Set<String> hidden,
  ) => showDialog<Set<String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, refresh) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final source in sources.entries)
                  CheckboxListTile(
                    title: Text(source.value),
                    value: !hidden.contains(source.key),
                    onChanged: (enabled) => refresh(() {
                      if (enabled == true) {
                        hidden.remove(source.key);
                      } else {
                        hidden.add(source.key);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, hidden),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    ),
  );

  Future<void> configureLexicalSources() async {
    final hidden = {...hiddenLexicalSources};
    final sources = {
      ...lexicalSources,
      for (final resource in localResources)
        'local:${resource.title}': resource.title,
    };
    final selection = await showHiddenItems(
      'Habilitar fontes de texto',
      sources,
      hidden,
    );
    if (!mounted || selection == null) return;
    setState(
      () => hiddenLexicalSources
        ..clear()
        ..addAll(selection),
    );
    savePreferences();
  }

  Widget lexicalSearchText(String value, VoidCallback search) => Tooltip(
    message:
        'Clique duas vezes para pesquisar todas as formas na linha de comando',
    child: _LexicalSearchLink(value: value, onSearch: search),
  );

  // "Morfologia da forma" line with each conjunction/preposition/
  // article prefix as an inline double-click link to that prefix's
  // own lemma (בְּ, לְ, וְ, הַ…): "Preposição ב (b) + Substantivo…".
  // The head description stays plain selectable text.
  Widget hebrewMorphologyText(String form, String morphology) {
    final prefixes = hebrewPrefixes(form, morphology);
    final line = hebrewMorphologyLine(form, morphology);
    if (prefixes.isEmpty) return SelectableText(line);
    final parts = describeHebrewParsing(morphology);
    final head = parts
        .skipWhile((p) {
          final headWord = p.split(' ').first;
          return headWord == 'Conjunção' ||
              headWord == 'Preposição' ||
              headWord == 'Partícula';
        })
        .join(' + ');
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < prefixes.length; i++) ...[
          if (i > 0) const Text(' + '),
          lexicalSearchText(
            '${prefixes[i].kind} ${prefixes[i].letter} (${prefixes[i].translit})',
            () => inspectPrefixWord(prefixes[i].lemma),
          ),
        ],
        if (head.isNotEmpty) ...[const Text(' + '), SelectableText(head)],
      ],
    );
  }

  // Visible command-line term for a lexical citation/root search:
  // '.' followed by the form's letters only (no diacritics), in the
  // displayed script — transliterated Latin when transliteration is
  // on — never the Strong code.
  String lexicalCommandTerm(Word word, {String? root}) {
    final source = selectedWordEdition;
    final hebrewAramaicWord =
        word.strong.startsWith('H') ||
        word.strong.startsWith('A') ||
        word.morphology.startsWith('A') ||
        (source != null && library.rightToLeft.contains(source));
    final form = root ?? word.lemma;
    if (form.isEmpty) return '';
    if (hebrewAramaicWord) {
      if (selectedTransliteration) {
        return normalize(transliterateHebrewConsonants(form))
            .replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
      }
      return hebrewWithFinalForms(hebrewLetters(form));
    }
    if (selectedTransliteration) {
      return normalize(transliterateGreek(form))
          .replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
    }
    return greekWithFinalSigma(
      normalize(form).replaceAll(RegExp(r'[^\p{L}]', unicode: true), ''),
    );
  }

  void searchLexicalForm(Word word, {String? root}) {
    final source = selectedWordEdition;
    if (source == null || !editionEnabled(source)) return;
    // Double-clicking a citation line (Infinitivo/Nominativo/Lema for
    // Greek, Hebrew or Aramaic) or the root line shows '.' followed by
    // that form with only letters and no diacritics in the command
    // line, but searches underneath by lemma (every form of the word
    // in annotated editions) or, for a root, by every Strong code of
    // the root family.
    final hebrewAramaicWord =
        word.strong.startsWith('H') ||
        word.strong.startsWith('A') ||
        word.morphology.startsWith('A') ||
        library.rightToLeft.contains(source);
    if (root != null || hebrewAramaicWord) {
      final term = lexicalCommandTerm(word, root: root);
      if (term.isEmpty) {
        findWord(word.lemma, SearchMode.lemma, source);
        return;
      }
      if (root == null) {
        findWord(word.lemma, SearchMode.lemma, source, displayText: '.$term');
        return;
      }
      final codes = {
        ...uhal.strongForRoot(root),
        if (word.strong.isNotEmpty) word.strong,
      };
      if (codes.isEmpty) {
        searchReadingText(source, '.$term');
        return;
      }
      setState(() {
        edition = source;
        limits = null;
        book = null;
      });
      runCommand('/${codes.map((code) => 'strong:$code').join(' ')}');
      setState(() => commandInput.text = '.$term');
      tabs.animateTo(0);
      saveSearchPreference();
      return;
    }
    if (word.lemma.isNotEmpty) {
      final term = lexicalCommandTerm(word);
      if (term.isNotEmpty) {
        findWord(word.lemma, SearchMode.lemma, source, displayText: '.$term');
        return;
      }
    }
    findWord(word.lemma, SearchMode.lemma, source);
  }

  Widget analysisTab(AnalysisPage page) {
    final label = ChoiceChip(
      selected: analysisPage == page,
      showCheckmark: false,
      label: Text(page.label),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(() => analysisPage = page),
    );
    return DragTarget<AnalysisPage>(
      key: ValueKey(page),
      onWillAcceptWithDetails: (details) => details.data != page,
      onAcceptWithDetails: (details) => moveAnalysisPage(details.data, page),
      builder: (context, candidates, rejected) =>
          LongPressDraggable<AnalysisPage>(
            data: page,
            maxSimultaneousDrags: 1,
            feedback: Material(child: Chip(label: Text(page.label))),
            childWhenDragging: Opacity(opacity: .4, child: label),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: candidates.isEmpty ? null : const Color(0xffc3e4dc),
                borderRadius: BorderRadius.circular(8),
              ),
              child: label,
            ),
          ),
    );
  }

  Widget analysis() {
    final theme = Theme.of(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(
          MediaQuery.textScalerOf(context).scale(analysisFontSize) / 14,
        ),
      ),
      child: Theme(
        data: analysisFontFamily == 'system'
            ? theme
            : theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamily: analysisFontFamily,
                  fontFamilyFallback: fontFallbacks[analysisFontFamily],
                ),
              ),
        child: Builder(builder: analysisContent),
      ),
    );
  }

  Widget analysisContent(BuildContext context) {
    if (visibleAnalysisPages.isEmpty) {
      return const Center(
        child: Text('Ative uma aba em Exibir → Abas da coluna direita.'),
      );
    }
    final word = selectedWord;
    final uhalEntry = word == null || !showLexicalSource('uhal')
        ? null
        : uhal.lookup(word.strong);
    final isHebrew =
        word != null &&
        (word.strong.startsWith('H') ||
            library.rightToLeft.contains(selectedWordEdition));
    final isAramaic =
        word != null &&
        (word.strong.startsWith('A') || word.morphology.startsWith('A'));
    var matches = word == null
        ? const <UbsEntry>[]
        : (isHebrew || isAramaic)
        ? ubs.hebrew.lookup(word, aramaic: isAramaic)
        : ubs.greek.lookup(word);
    // Greek words without a Strong number (frequent in imported LXX
    // modules) usually find no dictionary entry by form alone. Derive
    // the likely lemma from the form and tag so the usual senses and
    // reviewed glosses apply; the displayed meaning stays in the
    // citation form (verb infinitive, noun nominative singular).
    var lexicalWord = word;
    if (word != null &&
        matches.isEmpty &&
        !isHebrew &&
        !isAramaic &&
        word.lemma.isEmpty) {
      final code = greekFormLemmatizer.strongFor(word.form, word.morphology);
      final entry = code.isEmpty
          ? null
          : greekLexicon[code.substring(1)] as List?;
      if (entry != null) {
        // The derivation strips the preverb (συνέπεσεν -> πίπτω);
        // the citation infinitive always keeps it (συμπίπτω), even
        // under the base code's senses. Meaning/code are unchanged.
        var lemma = entry[0] as String;
        final normalizedLemma = normalize(lemma);
        final normalizedForm = normalize(word.form);
        const preverbs = [
          'κατα',
          'παρα',
          'αντι',
          'απο',
          'προσ',
          'περι',
          'υπερ',
          'μετα',
          'ανα',
          'συμ',
          'συν',
          'προ',
          'υπο',
          'δια',
          'επι',
          'αμφι',
          'ομο',
          'συ',
          'εκ',
          'εξ',
          'εις',
          'εν',
        ];
        for (final preverb in preverbs) {
          if (!normalizedForm.startsWith(preverb)) continue;
          if (normalizedLemma.startsWith(preverb)) break;
          var compoundLemma = greekFormLemmatizer.compoundLemma(
            normalizedLemma,
            preverb,
          );
          // Always keep the form's preverb in the citation
          // infinitive, even when the compound has no entry of its
          // own (συμπίπτω is UBS-only): rebuild it from the preverb
          // as written in the form (συν- assimilates to συμ- before
          // labials). The meaning/code stay those of the base verb.
          if (compoundLemma == null) {
            final first = normalizedLemma.isEmpty ? '' : normalizedLemma[0];
            final joinedPreverb =
                (preverb == 'συν' &&
                    const {'π', 'β', 'φ', 'ψ', 'μ'}.contains(first))
                ? 'συμ'
                : preverb;
            compoundLemma = '$joinedPreverb$lemma';
          }
          lemma = compoundLemma;
          break;
        }
        lexicalWord = Word(
          word.form,
          lemma,
          entry[1] as String,
          word.morphology,
          strong: code,
          transliteration: entry.length > 2 ? entry[2] as String : '',
        );
        matches = ubs.greek.lookup(lexicalWord);
      }
      if (entry == null) {
        final inserted = greekFormLemmatizer.insertedLemmaFor(
          word.form,
          word.morphology,
        );
        if (inserted != null) {
          lexicalWord = Word(word.form, inserted, '', word.morphology);
        }
      }
    }
    final ubsEntries =
        showLexicalSource((isHebrew || isAramaic) ? 'ubsHebrew' : 'ubsGreek')
        ? matches
        : const <UbsEntry>[];
    final editionGloss = lexicalWord != null && showLexicalSource('strong')
        ? lexicalWord.gloss.trim()
        : '';
    final editionTranslation = portugueseGlosses[editionGloss];
    bool isGreekVerbLemma(String lemma) {
      final normalized = normalize(lemma);
      return normalized.endsWith('ω') ||
          normalized.endsWith('ομαι') ||
          normalized.endsWith('μαι') ||
          normalized.endsWith('μι');
    }

    final wordMorphology = lexicalWord?.morphology ?? '';
    // Part of speech of this occurrence. Greek tags start with the
    // class (V-…, N-…, ADV…). Hebrew/Aramaic (MorphHB) tags may carry
    // one-letter prefixes (C conjunction, T article/relative, R
    // preposition) before the class segment, e.g. HPp3ms (pronoun),
    // HTd/Pp3ms, HC/Vqw3ms (verb): the class is the first segment
    // that is not a bare prefix, after stripping the leading H/A.
    String morphologyClass(String morphology) {
      for (final rawSegment in morphology.split('/')) {
        var segment = rawSegment;
        if (segment.length > 1 &&
            (segment.startsWith('H') || segment.startsWith('A')) &&
            segment[1].toUpperCase() == segment[1] &&
            segment[1] != segment[1].toLowerCase()) {
          segment = segment.substring(1);
        }
        if (segment.length == 1 && 'CTR'.contains(segment)) continue;
        return segment;
      }
      return '';
    }

    final morphologyClassOfWord = morphologyClass(wordMorphology);
    final isVerbWord =
        lexicalWord != null &&
        (morphologyClassOfWord.startsWith('V') ||
            wordMorphology.startsWith('V') ||
            wordMorphology.startsWith('v') ||
            (!isHebrew &&
                !isAramaic &&
                lexicalWord.lemma.isNotEmpty &&
                isGreekVerbLemma(lexicalWord.lemma) &&
                (morphologyClassOfWord.isEmpty ||
                    morphologyClassOfWord.startsWith('V') ||
                    morphologyClassOfWord.startsWith('N') ||
                    morphologyClassOfWord.startsWith('A'))));
    // Greek adverbs are tagged ADV; Hebrew/Aramaic ones are D (bare
    // HD/AD, or a /D segment after prefixes, e.g. HC/D, HR/D).
    final morphologySegments = wordMorphology.split('/');
    final isAdverbWord =
        wordMorphology.startsWith('ADV') ||
        morphologySegments.first == 'HD' ||
        morphologySegments.first == 'AD' ||
        morphologySegments.any((segment) => segment == 'D');
    // UBS phraseological sub-senses (definitions such as "(uma
    // expressão, literalmente: ter no útero)") are meanings of the
    // whole expression, not of this word: keeping their glosses here
    // would show "grávida" or "brevemente" as senses of ἐν itself.
    bool isExpressionSense(String definition) {
      final text = definition.trimLeft().toLowerCase();
      return text.startsWith('(uma expressão') ||
          text.startsWith('(a expression') ||
          text.startsWith('(an expression');
    }

    // Wiktionary meanings (translated) replace the UBS senses where
    // present; lemmas without a Wiktionary entry keep the UBS senses
    // and supplementary glosses below as fallback.
    final wiktionarySenses =
        showLexicalSource((isHebrew || isAramaic) ? 'ubsHebrew' : 'ubsGreek')
        ? wiktionaryGlosses[strongKey(lexicalWord?.strong ?? '')]
        : null;
    // Forms whose lemma exists only in the Septuagint (no Strong
    // number in the SWORD module, so no source above carries their
    // meaning) get their researched senses from _lxxOnlyFormGlosses
    // (Wiktionary PT → DE → EN), matched on the normalized stem
    // (normalize() folds final sigma ς to σ). E.g. ἀκατασκεύαστος
    // (DE: "nicht vollendet; unbearbeitet, roh") = "despreparado".
    final selectedFormKey = normalize(
      [
        lexicalWord?.form ?? '',
        lexicalWord?.lemma ?? '',
        word?.form ?? '',
        word?.lemma ?? '',
      ].join(' '),
    );
    final formTokens = selectedFormKey.split(' ');
    final lxxOnlyGloss =
        (_lxxOnlyFormGlosses.entries.toList()
              ..sort((a, b) => b.key.length.compareTo(a.key.length)))
            .where(
              (entry) => formTokens.any(
                (token) =>
                    token == entry.key ||
                    (entry.key.length >= 5 && token.startsWith(entry.key)),
              ),
            )
            .firstOrNull
            ?.value;
    // Gendered personal pronouns: the dictionary entry (Strong) does
    // not split by gender, but the occurrence does (MorphHB Pp3ms /
    // Pp3fs, Pp3mp / Pp3fp, …). For הוּא/הִוא (H1931/H1932) the
    // feminine form means "ela"; the masculine "ele". The reviewed
    // glosses in lexical_meaning.dart already suppress the verb
    // senses of the homographic verb entry (ser/existir) and the
    // demonstrative sense; here a feminine occurrence of these
    // codes gets "ela" in place of "ele".
    final pronounCode = strongKey(lexicalWord?.strong ?? word?.strong ?? '');
    final isFemininePronounOccurrence =
        (pronounCode == 'H1931' || pronounCode == 'H1932') &&
        (morphologyClassOfWord.contains('3fs') ||
            morphologyClassOfWord.contains('3fp') ||
            RegExp(r'3f[sp]').hasMatch(wordMorphology));
    // Greek gendered articles/pronouns: the dictionary entry does not
    // split by gender, but the occurrence does (e.g. T-NSF = feminine
    // nominative singular). The feminine of ὁ is ἡ = "a" (not "o");
    // αὐτός/αὐτή = ele/ela, οὗτος/αὕτη = este/esta, ἐκεῖνος/ἐκείνη =
    // aquele/aquela, ὅδε/ἥδε = este/esta. Lone forms like "a", "da"
    // and "à" would be dropped by the gloss cleaner as fragments, so
    // the article is injected through the synthesized-preposition
    // bypass in lexicalStemGroups (marker below).
    final occurrenceGender = RegExp(r'[SP]([MFN])$')
        .firstMatch(morphologyClassOfWord)
        ?.group(1);
    String? greekArticleGloss() {
      if (pronounCode != 'G3588') return null;
      final m = RegExp(r'([NAGDV])([SP])([MFN])$')
          .firstMatch(morphologyClassOfWord);
      if (m == null) return null;
      final caseLetter = m.group(1)!;
      final number = m.group(2)!;
      final gender = m.group(3)!;
      if (number == 'P') {
        return switch (caseLetter) {
          'G' => gender == 'F' ? 'das' : 'dos',
          'D' => gender == 'F' ? 'às' : 'aos',
          _ => gender == 'F' ? 'as' : 'os',
        };
      }
      return switch (caseLetter) {
        'G' => gender == 'F' ? 'da' : 'do',
        'D' => gender == 'F' ? 'à' : 'ao',
        _ => gender == 'F' ? 'a' : 'o',
      };
    }

    final articleGloss = greekArticleGloss();
    List<List<String>>? genderedGreekSenses() {
      if (wiktionarySenses == null || occurrenceGender == null) return null;
      final Map<String, String> replacements;
      final gender = occurrenceGender;
      if (pronounCode == 'G846') {
        replacements = gender == 'F'
            ? {'ele': 'ela', 'ele mesmo': 'ela mesma'}
            : {'ela': 'ele', 'ela mesma': 'ele mesmo'};
      } else if (pronounCode == 'G3778' || pronounCode == 'G3592') {
        replacements = switch (gender) {
          'F' => {'este': 'esta', 'isto': 'esta'},
          'N' => {'este': 'isto', 'esta': 'isto'},
          _ => {'esta': 'este', 'isto': 'este'},
        };
      } else if (pronounCode == 'G1565') {
        replacements = switch (gender) {
          'F' => {'aquele': 'aquela'},
          'N' => {'aquele': 'aquilo', 'aquela': 'aquilo'},
          _ => {'aquela': 'aquele'},
        };
      } else {
        return null;
      }
      return [
        for (final sense in wiktionarySenses)
          [
            for (final gloss in sense)
              gloss
                  .split(',')
                  .map((part) {
                    final trimmed = part.trim();
                    return replacements[trimmed.toLowerCase()] ?? part;
                  })
                  .join(', '),
          ],
      ];
    }

    final wiktionarySensesForWord = articleGloss != null
        ? [
            [articleGloss],
          ]
        : (lxxOnlyGloss != null && wiktionarySenses == null)
        ? lxxOnlyGloss.$1
        : genderedGreekSenses() ??
              (isFemininePronounOccurrence && wiktionarySenses != null
                  ? [
                      for (final sense in wiktionarySenses)
                        [
                          for (final gloss in sense)
                            gloss.trim().toLowerCase() == 'ele' ? 'ela' : gloss,
                        ],
                    ]
                  : wiktionarySenses);
    // Palavras gregas do NT: Morfologia da forma e Significado vêm primeiro
    // do léxico personalizado (lib/custom_lexicon.dart), quando ele tem a
    // entrada; sem entrada nesse léxico, vale o comportamento normal
    // (UBS/Strong/UHAL/Wikcionário). Hebraico, aramaico e Septuaginta
    // não são afetados.
    final isSeptuagintWord =
        selectedWordEdition == lxtEdition ||
        (selectedWordEdition == bgtEdition &&
            library.editions[lxtEdition]?.containsKey(
                  normalize(selectedWordReference ?? ''),
                ) ==
                true);
    final useCustomLexicon =
        customLexiconReplacesGreek &&
        word != null &&
        !isHebrew &&
        !isAramaic &&
        !isSeptuagintWord;
    final customMorphology = useCustomLexicon
        ? customLexicon.morphology(word.morphology)
        : null;
    final customMeaning = useCustomLexicon
        ? customLexicon.meaning(
            (lexicalWord?.lemma.isNotEmpty ?? false)
                ? lexicalWord!.lemma
                : word.lemma,
          )
        : null;
    final meaningSections = lexicalStemGroups(
      wiktionarySensesForWord ??
          [
            for (final entry in ubsEntries)
              for (final sense in entry.senses)
                if (!isExpressionSense(sense.definition)) sense.glosses,
          ],
      wiktionarySensesForWord != null
          ? [
              for (final _ in wiktionarySensesForWord)
                // Jazer (Ἰαζήρ) would be cleaned to "deitar-se"; the
                // synthesized-preposition bypass keeps it verbatim.
                (articleGloss != null ||
                        (lxxOnlyGloss?.$1.any(
                              (sense) => sense.contains('Jazer'),
                            ) ??
                            false))
                    ? 'preposição (Wikcionário)'
                    : '',
            ]
          : [
              for (final entry in ubsEntries)
                for (final sense in entry.senses)
                  if (!isExpressionSense(sense.definition))
                    sense.definition.startsWith('preposição (Wikcionário)')
                        ? 'preposição (Wikcionário)'
                        : sense.stem,
            ],
      wiktionarySensesForWord != null
          ? const <String>[]
          : [
              ...?editionTranslation,
              if (uhalEntry != null)
                ...?portugueseGlosses[uhalEntry.gloss.trim()],
            ],
      strong: lexicalWord?.strong ?? '',
      isVerb: isVerbWord,
      isAdverb: isAdverbWord,
    );
    // Greek citation line below the term, replacing the generic
    // "Lema" label: nouns/adjectives/prepositions/adverbs show the
    // nominative (lemma) form, verbs the Greek infinitive (Strong
    // lemma, e.g. "Infinitivo συμπίπτω" for the conjugated
    // συνέπεσεν). The Portuguese infinitive stays in Significado.
    // In the transliterated Greek Bible the same pattern is kept in
    // Latin script only: "Infinitivo: sympiptō" (no Greek letter).

    String lexicalSpelling(String original, {String? vocalized}) {
      if (!selectedTransliteration) return original;
      if (!isHebrew) return transliterateGreek(original);
      return vocalized != null && vocalized.isNotEmpty
          ? vocalized
          : transliterateHebrewConsonants(original);
    }

    final greekCitation =
        !isHebrew &&
            !isAramaic &&
            lexicalWord != null &&
            lexicalWord.lemma.isNotEmpty
        ? isVerbWord
              ? selectedTransliteration
                    ? 'Infinitivo: ${transliterateGreek(lexicalWord.lemma)}'
                    : 'Infinitivo ${lexicalSpelling(lexicalWord.lemma, vocalized: lexicalWord.transliteration)}'
              : selectedTransliteration
              ? 'Nominativo: ${transliterateGreek(lexicalWord.lemma)}'
              : 'Nominativo ${lexicalSpelling(lexicalWord.lemma)}'
        : lxxOnlyGloss != null
        ? (selectedTransliteration
              ? '${isVerbWord ? 'Infinitivo' : 'Nominativo'}: ${transliterateGreek(lxxOnlyGloss.$2)}'
              : '${isVerbWord ? 'Infinitivo' : 'Nominativo'} ${lexicalSpelling(lxxOnlyGloss.$2)}')
        : '';

    final usage = word == null ? null : hebrewExamples[word.strong];
    final verbalLemma = word == null ? '' : hebrewLetters(word.lemma);
    // Preposition+pronominal-suffix forms without a Strong code
    // (בָּֽהּ, לוֹ, בָּם...) get their lemma from the UBS preposition
    // entry synthesized in ubs_lexicon.dart; the root shown is the
    // preposition letter itself.
    final prepSuffixLemma = word != null && word.strong.isEmpty
        ? () {
            final letters = hebrewLetters(word.form);
            if (letters.isEmpty) return '';
            var head = letters[0];
            if (head == 'ו' && letters.length > 1) head = letters[1];
            return switch (head) {
              'ב' => 'בְּ',
              'ל' => 'לְ',
              'כ' => 'כְּ',
              'מ' => 'מִן',
              _ => '',
            };
          }()
        : '';
    final displayLemma =
        word != null && word.lemma.isEmpty && prepSuffixLemma.isNotEmpty
        ? prepSuffixLemma
        : (word?.lemma ?? '');
    final root = word == null
        ? null
        : (uhal.rootFor(word.strong) ??
              (prepSuffixLemma.isNotEmpty ? prepSuffixLemma : null));
    final annotationVerse =
        selectedWordEdition == wlcEdition && selectedWordReference != null
        ? (library.editions[wlcEdition]?[normalize(selectedWordReference!)])
        : null;
    final readings =
        word == null ||
            annotationVerse == null ||
            !showLexicalSource('westminster')
        ? const <WestminsterReading>[]
        : westminster?.readingsFor(annotationVerse, word) ??
              const <WestminsterReading>[];
    final current = currentVerse;
    final chapter = current?.chapter ?? '';
    final byChapter = chapterNoteSelected && chapter.isNotEmpty;
    final noteKey = byChapter ? normalize(chapter) : reference;
    final note = (byChapter ? chapterNotes : notes)[noteKey];
    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 3),
            child: Wrap(
              spacing: 5,
              runSpacing: 3,
              children: [
                for (final page in visibleAnalysisPages) analysisTab(page),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              key: ValueKey(analysisPage),
              padding: const EdgeInsets.all(17),
              children: [
                if (analysisPage == AnalysisPage.interlinear ||
                    analysisPage == AnalysisPage.commentary) ...[
                  heading(analysisPage.label, size: 20),
                  const SizedBox(height: 10),
                  if (current == null)
                    const Text(
                      'Selecione um versículo para consultar este recurso.',
                    )
                  else if (analysisPage == AnalysisPage.interlinear &&
                      showLexicalSource('interlinear'))
                    buildInterlinear(current)
                  else if (analysisPage == AnalysisPage.commentary &&
                      showLexicalSource('commentary'))
                    CommentaryPanel(
                      key: ValueKey((edition, reference)),
                      verse: current,
                      citation: library.wlcEditions.contains(readingEdition)
                          ? library.wlcVersification[reference]
                          : null,
                    )
                  else
                    const Text('Esta fonte está desabilitada.'),
                ],
                if (analysisPage == AnalysisPage.grammar)
                  if (showLexicalSource('grammar'))
                    const GrammarPanel()
                  else
                    const Text('Esta fonte está desabilitada.'),
                if (analysisPage == AnalysisPage.word) ...[
                  Tooltip(
                    message: lexicalSourcesDescription,
                    child: heading('Análise lexical'),
                  ),
                  const SizedBox(height: 16),
                  if (inspectedEdition case final name?)
                    ...editionDetails(name)
                  else if (word == null)
                    const Text(
                      'Aponte ou toque em uma palavra anotada no painel de leitura.',
                    )
                  else ...[
                    Align(
                      alignment: isHebrew && !selectedTransliteration
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: heading(
                        selectedLatinForm ?? lexicalSpelling(word.form),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (selectedTransliteration && selectedLatinForm != null)
                      originalScriptSelectable(word.form),
                    if (greekCitation.isNotEmpty)
                      lexicalSearchText(
                        [
                          greekCitation,
                          if (!selectedTransliteration &&
                              lexicalWord!.transliteration.isNotEmpty)
                            lexicalWord.transliteration,
                        ].join(' · '),
                        () => searchLexicalForm(lexicalWord!),
                      )
                    else if (displayLemma.isNotEmpty)
                      lexicalSearchText(
                        [
                          'Lema ${lexicalSpelling(displayLemma, vocalized: word.transliteration)}',
                          if (!selectedTransliteration &&
                              word.transliteration.isNotEmpty)
                            word.transliteration,
                        ].join(' · '),
                        () => searchLexicalForm(word),
                      ),
                    if (root != null)
                      lexicalSearchText(
                        'Raiz ${lexicalSpelling(root)}',
                        () => searchLexicalForm(word, root: root),
                      )
                    else if (usage != null &&
                        (verbalLemma.length == 3 || verbalLemma.length == 4))
                      lexicalSearchText(
                        'Raiz ${lexicalSpelling(verbalLemma)}',
                        () => searchLexicalForm(word, root: verbalLemma),
                      ),
                    if (customMorphology != null) ...[
                      const Divider(height: 24),
                      Text(
                        'Morfologia da forma',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      SelectableText(customMorphology),
                    ] else ...[
                      const Divider(height: 24),
                      Text(
                        'Morfologia da forma',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      if (readings.isNotEmpty) ...[
                        for (final reading in readings)
                          SelectableText(
                            [
                              if (normalize(reading.lemma) != word.lemmaKey)
                                lexicalSpelling(reading.lemma),
                              ...describeHebrewParsing(
                                reading.code,
                                westminster: true,
                              ),
                            ].join(' · '),
                          ),
                      ] else if (isHebrew)
                        // The prefix link sits directly in the
                        // morphology line ("Preposição ב (b) + ..."):
                        // double-clicking the prefixed description
                        // switches the analysis to that prefix lemma.
                        hebrewMorphologyText(word.form, word.morphology)
                      else
                        SelectableText(
                          describeGreekParsing(
                                word.morphology,
                                septuagint:
                                    selectedWordEdition == lxtEdition ||
                                    (selectedWordEdition == bgtEdition &&
                                        library.editions[lxtEdition]
                                                ?.containsKey(
                                                  normalize(
                                                    selectedWordReference ?? '',
                                                  ),
                                                ) ==
                                            true),
                              ) ??
                              word.morphology,
                        ),
                    ],
                    if (customMeaning != null ||
                        (!useCustomLexicon &&
                            meaningSections.any(
                              (section) => section.groups.isNotEmpty,
                            ))) ...[
                      const Divider(height: 24),
                      Text(
                        'Significado',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      if (customMeaning != null)
                        SelectableText(customMeaning)
                      else
                        SelectableText.rich(
                          originalScriptTypography(
                            TextSpan(
                              children: [
                                for (
                                  var s = 0;
                                  s < meaningSections.length;
                                  s++
                                ) ...[
                                  if (s > 0) const TextSpan(text: '\n'),
                                  if (meaningSections[s].stem.isNotEmpty)
                                    TextSpan(
                                      text: '${meaningSections[s].stem}: ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  TextSpan(
                                    text: meaningSections[s].groups.length <= 1
                                        ? meaningSections[s].groups.isEmpty
                                              ? ''
                                              : meaningSections[s].groups.first
                                                    .join(', ')
                                        : [
                                            for (
                                              var i = 0;
                                              i <
                                                  meaningSections[s]
                                                      .groups
                                                      .length;
                                              i++
                                            )
                                              '${i + 1}) ${meaningSections[s].groups[i].join(', ')}',
                                          ].join('; '),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                    if (usage != null) ...[
                      const Divider(height: 24),
                      Text(
                        'Ocorrências por tema verbal',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const Text('Exemplos do corpus hebraico WLC'),
                      for (final group in usage.entries) ...[
                        const SizedBox(height: 6),
                        Text(
                          group.key,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Wrap(
                          children: [
                            for (final citation in group.value)
                              TextButton(
                                onPressed: () => openReference(
                                  citation,
                                  preferredEdition: wlcEdition,
                                ),
                                child: Text(citation),
                              ),
                          ],
                        ),
                      ],
                    ],
                    for (final resource in localResources)
                      if (showLexicalSource('local:${resource.title}'))
                        if (resource.forWord(word) case final entry?) ...[
                          const Divider(height: 24),
                          TextButton(
                            onPressed: () =>
                                openLocalResource(resource, entry: entry),
                            child: Text(resource.title),
                          ),
                        ],
                    const Divider(height: 24),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar ocorrências'),
                      onPressed: () {
                        final source = selectedWordEdition!;
                        final term = lexicalCommandTerm(lexicalWord ?? word);
                        final displayText = term.isEmpty ? null : '.$term';
                        if (word.strong.isNotEmpty) {
                          findWord(
                            word.strong,
                            SearchMode.strong,
                            source,
                            displayText: displayText,
                          );
                        } else {
                          findWord(
                            word.lemma,
                            SearchMode.lemma,
                            source,
                            displayText: displayText,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    if (word.strong.isNotEmpty || word.lemma.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          final source = library.editions[selectedWordEdition]!;
                          showInflections(context, source.values, word);
                        },
                        icon: const Icon(Icons.list_alt_outlined),
                        label: const Text('Formas e frequência'),
                      ),
                    const Divider(height: 24),
                    if (showLexicalSource('personal'))
                      if (glossary[glossaryKey(word)] case final personal?)
                        SelectableText(personal),
                    TextButton.icon(
                      onPressed: saving ? null : () => editGlossary(word),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Léxico pessoal'),
                    ),
                    TextButton.icon(
                      onPressed: saving || cards.containsKey(glossaryKey(word))
                          ? null
                          : () => addCard(word),
                      icon: const Icon(Icons.style_outlined),
                      label: Text(
                        cards.containsKey(glossaryKey(word))
                            ? 'Já está no baralho'
                            : 'Criar cartão',
                      ),
                    ),
                  ],
                ],
                if (analysisPage == AnalysisPage.references) ...[
                  crossReferences(),
                  if (current != null)
                    for (final resource in localResources)
                      if (showLexicalSource('local:${resource.title}'))
                        if (resource.forVerse(current) case final entry?)
                          TextButton.icon(
                            onPressed: () =>
                                openLocalResource(resource, entry: entry),
                            icon: const Icon(Icons.comment_outlined),
                            label: Text(resource.title),
                          ),
                ],
                if (analysisPage == AnalysisPage.notes) ...[
                  heading('Notas de estudo', size: 20),
                  const SizedBox(height: 10),
                  if (reference.isEmpty)
                    const Text(
                      'Selecione um versículo para registrar uma nota.',
                    )
                  else ...[
                    if (chapter.isNotEmpty) ...[
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Versículo')),
                          ButtonSegment(value: true, label: Text('Capítulo')),
                        ],
                        showSelectedIcon: false,
                        selected: {byChapter},
                        onSelectionChanged: (selection) => setState(
                          () => chapterNoteSelected = selection.single,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (byChapter)
                      Text(
                        chapter,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    SelectableText(
                      note ?? 'Ainda não há uma nota para esta referência.',
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: saving
                          ? null
                          : () => editNote(key: noteKey, byChapter: byChapter),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        note == null ? 'Adicionar nota' : 'Editar nota',
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LexicalSearchLink extends StatefulWidget {
  const _LexicalSearchLink({required this.value, required this.onSearch});
  final String value;
  final VoidCallback onSearch;

  @override
  State<_LexicalSearchLink> createState() => _LexicalSearchLinkState();
}

class _LexicalSearchLinkState extends State<_LexicalSearchLink> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => hovered = true),
    onExit: (_) => setState(() => hovered = false),
    child: GestureDetector(
      onDoubleTap: widget.onSearch,
      child: originalScriptText(
        widget.value,
        style: hovered
            ? const TextStyle(
                color: accent,
                decoration: TextDecoration.underline,
              )
            : null,
      ),
    ),
  );
}
