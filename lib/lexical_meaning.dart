import 'library.dart';

part 'lexical_vocabulary.dart';

const lexicalSourcesDescription =
    'Fontes da análise lexical\n'
    'Dicionário de Hebraico Bíblico das Sociedades Bíblicas Unidas (UBS) · glosas em português.\n'
    'Dodson · revisão de glosas gregas selecionadas.\n'
    'Léxico Aberto de Hebraico e Aramaico (UHAL, unfoldingWord e Door43) · glosas e índice de raízes.\n'
    'Dicionários de James Strong · glosas e transliterações.\n'
    'Open Scriptures Hebrew Bible e Westminster (quando instalado) · lemas e morfologia hebraica.\n'
    'Códice de Leningrado de Westminster (WLC) · texto hebraico e exemplos de uso.\n'
    'Edição selecionada · texto e anotações disponíveis.';

final _glossSeparator = RegExp(r'[,;]');
final _leadingArticle = RegExp(
  r'^(?:um|uma|uns|umas|o|a|os|as)\s+',
  caseSensitive: false,
);
final _glossEnd = RegExp(r'[.?!:]+$');
final _glossWhitespace = RegExp(r'\s+');

// Redundancies from literal English renderings: verbs that already mean
// "go back" followed by "para trás"/"de volta" (e.g. "voltar para trás").
final _backRedundancy = RegExp(
  r'\b(voltar|retornar|regressar|recuar|retroceder)(?:-se)?\s+(?:para trás|de volta)\b',
  caseSensitive: false,
);

// Repeated terms from literal renderings, e.g. "virar ou virar".
final _repeatedTerm = RegExp(
  r'\b([\p{L}]+)\s+(?:(?:e|ou)\s+)?\1\b',
  caseSensitive: false,
  unicode: true,
);

// Explanatory or periphrastic expressions (relative clauses, euphemism
// paraphrases, journey idioms) are not meanings of the word itself.
final _expressionGloss = RegExp(
  r'^(?:-self\b|se\s+(?:literal|figurativ\w*)\b|portanto\s|epíteto\s+de\b|por\s+hebraismo\b|significando\b|particípio\b|tendo\s|como\s+(?:uma|um)\b|(?:usad|utilizad|empregad)\w*\b|e\s+(?!se\b)|(?:por\s+)?eufemisticamente\b|quem\s|que\s|o que\s|a que\s|os que\s|as que\s|aquele que\b|aquela que\b|pôr-se\s+a\b|por-se\s+a\b|continuar\s+(?:sua|seu)\b|levantar\s+(?:seu|sua)\b|cobrir\s+(?:os|as)\s+(?:pés|pé)\b|aliviar\s+(?:o\s+ventre|a\s+barriga)\b)',
  caseSensitive: false,
);

// Meta-adverbs from Strong glosses ("reflexivamente para mutilar",
// "permanecer figuramente"): explanatory, not meanings.
const _metaGlossWords = {
  'abstratamente',
  'adverbialmente',
  'alegoricamente',
  'ativamente',
  'causativamente',
  'claramente',
  'definitivamente',
  'especialmente',
  'frequentemente',
  'geralmente',
  'normalmente',
  'precisamente',
  'principalmente',
  'tipicamente',
  'usualmente',
  'eufemisticamente',
  'figuradamente',
  'figuramente',
  'figurativamente',
  'hebraismo',
  'impessoalmente',
  'interrogativamente',
  'intransitivamente',
  'literalmente',
  'corretamente',
  'exatamente',
  'elipticamente',
  'inferencialmente',
  'tecnicamente',
  'provavelmente',
  'objetivamente',
  'passivamente',
  'propriamente',
  'reflexivamente',
  'subjetivamente',
  'transitivamente',
  'especificamente',
  'consequentemente',
  'causalmente',
  'intensamente',
  'intensivamente',
  'fisicamente',
  'respectivamente',
  'simbolicamente',
  'interiormente',
  'transitoriamente',
  'literal',
  'literais',
  'figurativo',
  'figurativa',
  'figurativos',
  'figurativas',
  'figurado',
  'figurada',
};

// Pure grammatical labels ("advérbio", "pronome demonstrativo masculino").
const _grammaticalGlossWords = {
  'adjetivo',
  'advérbio',
  'conjunção',
  'definido',
  'demonstrativo',
  'epíteto',
  'feminino',
  'futuro',
  'gramatical',
  'imperativo',
  'indefinido',
  'indicativo',
  'infinitivo',
  'interrogativo',
  'masculino',
  'neutro',
  'passado',
  'pessoal',
  'plural',
  'possessivo',
  'preposição',
  'presente',
  'primeira',
  'pronome',
  'pronoun',
  'próprio',
  'reflexive',
  'reflexivo',
  'segunda',
  'self',
  'singular',
  'subjuntivo',
  'substantivo',
  'terceira',
  'verbo',
};

// Gloss fragments that are only a leftover preposition.
const _singlePrepositionGlosses = {
  'a',
  'ao',
  'à',
  'aos',
  'às',
  'com',
  'da',
  'das',
  'de',
  'do',
  'em',
  'na',
  'no',
  'para',
  'pela',
  'pelo',
  'por',
};

// Incomplete locutions ending in a bare preposition/article that still
// expects a complement ("com responsabilidade pela", "no momento da").
const _bareEndingPrepositions = {
  'a',
  'à',
  'ao',
  'aos',
  'às',
  'da',
  'das',
  'do',
  'dos',
  'na',
  'no',
  'pela',
  'pelo',
};

// Locutions start with a preposition (or gerund "tendo"): combined with a
// bare-ending preposition above they are incomplete fragments.
const _locutionStartWords = {
  'a',
  'ao',
  'à',
  'aos',
  'às',
  'com',
  'da',
  'das',
  'de',
  'do',
  'dos',
  'em',
  'na',
  'no',
  'para',
  'pela',
  'pelo',
  'por',
  'relativa',
  'relativo',
  'sobre',
  'sob',
  'tendo',
};

const _excludedSummaryGlosses = {
  'planta em flor',
  'planta verde',
  'ainda verde',
  'brotos verdes',
  'verdor',
  'concreto',
  // Explanatory fragments from Strong glosses, with no meaning of their own.
  'abstratamente',
  'adversativamente',
  'adverbialmente',
  'adverbialmente após',
  'alegoricamente',
  'ativamente',
  'causativamente',
  'esvanecer-se',
  'eufemisticamente',
  'figurativamente',
  'impessoalmente',
  'intransitivo',
  'intransitivo ou transitivo)',
  'intransitivamente',
  'literalmente',
  'objetivamente',
  'passivamente',
  'por extensão',
  'por implicação',
  'propriamente',
  'que é que',
  'reflexivamente',
  'subjetivamente',
  'transitivo',
  'transitivamente',
};

// Review complete glosses by lemma so other senses keep their wording.
const _reviewedGlosses = {
  'H329': {'espinho-árvore (especialmente o buckthorn)': 'árvore espinhosa'},
  'H781': {'desposar': 'prometer em casamento'},
  'H1223': {'fold': 'curral de ovelhas', 'sheep-': 'ovelhas'},
  'H1563': {'fold': 'dobrar', 'fold together': 'dobrar junto'},
  'H3925': {'para goad': 'estimular'},
  'H4356': {'fold': 'curral'},
  'H4451': {'ox-goad': 'aguilhão'},
  'H4586': {
    'meunite': 'meunita',
    "me'unim": 'meunitas',
    "me'unites": 'meunitas',
  },
  'H7021': {'frasco-gourde': 'cabaça', 'ricinus': 'mamona'},
  'H7292': {'sobrepujar': 'impressionar profundamente'},
  // נפל: expressões incomuns e compostos desnecessários fora; ficam os
  // núcleos usuais ("mostrar desagrado" para a face, "capturar" para cair
  // nas mãos, "afetar" para levar a, "esterilizar-se/definhar" para os
  // sentidos sexuais; "sortear" já vem do mapa geral).
  'H5307': {
    'deixar cair': '',
    'fazer cair': '',
    'fechar a cara': 'mostrar desagrado',
    'ficar de cara amarrada': '',
    'transtornar o rosto': '',
    'olhar enfurecido': '',
    'cair nas mãos': 'capturar',
    'cair em mal': 'cair em desgraça',
    'desgraça': '',
    'não haver mais': '',
    'deixar fora': '',
    'não contar': '',
    'não se cumprir': '',
    'levar a': 'afetar',
    'cair em': '',
    'lançar-se sobre o rosto': '',
    'não poder ter filhos': 'esterilizar-se',
    'órgãos sexuais definharem': 'definhar',
    'definhar a genitália': 'definhar',
    'atendir-se': '',
    'dar-se': '',
    'caber para': 'caber',
    'sortear-se': 'sortear',
    'caído': '',
    'ficar bamba': '',
    'desviar o olhar': '',
    'passar para': '',
    'cair para': '',
    'deserto': '',
    'prostrar-se antes': '',
    'queda': '',
    'mentira': '',
  },
  'A5308': {
    'deixar cair': '',
    'fazer cair': '',
    'fechar a cara': 'mostrar desagrado',
    'ficar de cara amarrada': '',
    'transtornar o rosto': '',
    'olhar enfurecido': '',
    'cair nas mãos': 'capturar',
    'cair em mal': 'cair em desgraça',
    'desgraça': '',
    'não haver mais': '',
    'deixar fora': '',
    'não contar': '',
    'não se cumprir': '',
    'levar a': 'afetar',
    'cair em': '',
    'lançar-se sobre o rosto': '',
    'não poder ter filhos': 'esterilizar-se',
    'órgãos sexuais definharem': 'definhar',
    'definhar a genitália': 'definhar',
    'atendir-se': '',
    'dar-se': '',
    'caber para': 'caber',
    'sortear-se': 'sortear',
    'caído': '',
    'ficar bamba': '',
    'desviar o olhar': '',
    'passar para': '',
    'cair para': '',
    'deserto': '',
    'prostrar-se antes': '',
    'queda': '',
    'mentira': '',
  },
  // נתן: locuções "dar/conceder + objeto" reduzidas ao verbo usual ou
  // omitidas quando o núcleo já consta ("dar honra" -> "honrar" etc. vêm
  // do mapa geral); fragmentos dos sentidos causativos e dos extras fora.
  'H5414': {
    'conceder uma aliança': 'firmar aliança',
    'forçar ao trabalho forçado': 'recrutar',
    'dar o próprio amor': 'amar',
    'deitar-se com': '',
    'dar uma estaca': '',
    'dar um lar estável': 'estabelecer-se',
    'designar um lugar': '',
    'promulgar uma lei': 'legislar',
    'parecer tentador': 'atrair',
    'mostrar esplendor': 'resplandecer',
    'ouvir a própria voz': '',
    'soar a própria voz': 'soar',
    'responsabilizar por': 'responsabilizar',
    'dar como esposa': 'dar em casamento',
    'dar uma lâmpada': '',
    'ter': '',
    'tornar-se responsável pelas próprias ações': 'responsabilizar-se',
    'ser culpado de derramamento de sangue em tempo de paz':
        'ser culpado de sangue',
    'tornar responsável por': 'responsabilizar',
    'pôr a mão': '',
    'assemelhar-se a': 'assemelhar-se',
    'colocar no trono': '',
    'colocar uma chave sobre o ombro': 'conferir autoridade',
    'pôr um espírito': 'infundir',
    'convocar uma assembleia': 'congregar',
    'colocar em lugares altos': '',
    'dar um trono acima do trono': '',
    'honrar um rei acima': '',
    'transformar em': 'transformar',
    'pôr um jugo': '',
    'dar cânticos na noite': '',
    'ensinar a cantar novamente': '',
    'pensar sobre': '',
    'colocar na mente': 'gravar na mente',
    'tomar por': 'considerar',
    'pôr diante': '',
    'trazer perigo': 'ameaçar',
    'armar uma armadilha': 'armar cilada',
    'submeter à própria lei': 'obedecer à lei',
    'pôr a própria lei no íntimo': '',
    'pôr sabedoria na mente': '',
    'dar o poder de falar': 'capacitar para falar',
    'prestar juramento de lealdade': '',
    'decidir-se firmemente': 'decidir-se',
    'voltar a mente para': 'atentar',
    'virar as costas': '',
    'virar um ombro rebelde': '',
    'conceder um remanescente': 'preservar',
    'dar um escudo de salvação': 'proteger',
    'se': '',
    'ah': '',
    'marca': 'marcar',
    'fazer de todo o coração': '',
    'entregar nas mãos': '',
    'pôr palavras na boca': '',
    'dar um novo cântico na boca': '',
    'virar o rosto': '',
    'dar um coração': '',
  },
  'A5415': {
    'conceder uma aliança': 'firmar aliança',
    'forçar ao trabalho forçado': 'recrutar',
    'dar o próprio amor': 'amar',
    'deitar-se com': '',
    'dar uma estaca': '',
    'dar um lar estável': 'estabelecer-se',
    'designar um lugar': '',
    'promulgar uma lei': 'legislar',
    'parecer tentador': 'atrair',
    'mostrar esplendor': 'resplandecer',
    'ouvir a própria voz': '',
    'soar a própria voz': 'soar',
    'responsabilizar por': 'responsabilizar',
    'dar como esposa': 'dar em casamento',
    'dar uma lâmpada': '',
    'ter': '',
    'tornar-se responsável pelas próprias ações': 'responsabilizar-se',
    'ser culpado de derramamento de sangue em tempo de paz':
        'ser culpado de sangue',
    'tornar responsável por': 'responsabilizar',
    'pôr a mão': '',
    'assemelhar-se a': 'assemelhar-se',
    'colocar no trono': '',
    'colocar uma chave sobre o ombro': 'conferir autoridade',
    'pôr um espírito': 'infundir',
    'convocar uma assembleia': 'congregar',
    'colocar em lugares altos': '',
    'dar um trono acima do trono': '',
    'honrar um rei acima': '',
    'transformar em': 'transformar',
    'pôr um jugo': '',
    'dar cânticos na noite': '',
    'ensinar a cantar novamente': '',
    'pensar sobre': '',
    'colocar na mente': 'gravar na mente',
    'tomar por': 'considerar',
    'pôr diante': '',
    'trazer perigo': 'ameaçar',
    'armar uma armadilha': 'armar cilada',
    'submeter à própria lei': 'obedecer à lei',
    'pôr a própria lei no íntimo': '',
    'pôr sabedoria na mente': '',
    'dar o poder de falar': 'capacitar para falar',
    'prestar juramento de lealdade': '',
    'decidir-se firmemente': 'decidir-se',
    'voltar a mente para': 'atentar',
    'virar as costas': '',
    'virar um ombro rebelde': '',
    'conceder um remanescente': 'preservar',
    'dar um escudo de salvação': 'proteger',
    'se': '',
    'ah': '',
    'marca': 'marcar',
    'fazer de todo o coração': '',
    'entregar nas mãos': '',
    'pôr palavras na boca': '',
    'dar um novo cântico na boca': '',
    'virar o rosto': '',
    'dar um coração': '',
  },
  // שוב: fragmentos com preposição final, idiomatismos de mão/pó e
  // formas dos extras fora; ficam os núcleos usuais.
  'H7725': {
    'voltar para': '',
    'retornar para': '',
    'voltar-se para': '',
    'voltar-se contra': 'opôr-se',
    'parar com': '',
    'retirar-se de': '',
    'afastar-se de': '',
    'voltar de': '',
    'desviar-se de': '',
    'renunciar a': '',
    'reter a mão': '',
    'fracassar na batalha': 'derrotar-se',
    'fazer bater em retirada': '',
    'voltar a mão contra': '',
    'retornar ao solo': '',
    'empurrar para trás': 'repelir',
    'pôr de volta': '',
    'fazer se desviar': '',
    'trazer de volta à vida': 'reviver',
    'pó retorna à terra': '',
    'voltar ao chão': '',
    'voltar à terra': '',
    'retornar ao pó': '',
    'levar à morte': 'matar',
    'transformar-se em': 'transformar-se',
    'retornar vazio': 'frustrar-se',
    'acontecer de novo': 'repetir-se',
    'recair sobre a cabeça': '',
    'levar a sério': '',
    'trazer à mente': '',
    'cair em si': 'lembrar',
    'mudar a sorte': '',
    'restaurar a vida': '',
    'renovar a vida': '',
    'colocar a mão novamente': 'repetir',
    'retirar a mão': '',
    'recolher a mão': '',
    'fazer com que retire a mão': '',
    'voltar daí': '',
    'virar-se para longe': '',
    'volta atrás': '',
    'novamente': '',
    'retorno': '',
    'venha': '',
    'arrependei-vos': '',
  },
  'A7726': {
    'voltar para': '',
    'retornar para': '',
    'voltar-se para': '',
    'voltar-se contra': 'opôr-se',
    'parar com': '',
    'retirar-se de': '',
    'afastar-se de': '',
    'voltar de': '',
    'desviar-se de': '',
    'renunciar a': '',
    'reter a mão': '',
    'fracassar na batalha': 'derrotar-se',
    'fazer bater em retirada': '',
    'voltar a mão contra': '',
    'retornar ao solo': '',
    'empurrar para trás': 'repelir',
    'pôr de volta': '',
    'fazer se desviar': '',
    'trazer de volta à vida': 'reviver',
    'pó retorna à terra': '',
    'voltar ao chão': '',
    'voltar à terra': '',
    'retornar ao pó': '',
    'levar à morte': 'matar',
    'transformar-se em': 'transformar-se',
    'retornar vazio': 'frustrar-se',
    'acontecer de novo': 'repetir-se',
    'recair sobre a cabeça': '',
    'levar a sério': '',
    'trazer à mente': '',
    'cair em si': 'lembrar',
    'mudar a sorte': '',
    'restaurar a vida': '',
    'renovar a vida': '',
    'colocar a mão novamente': 'repetir',
    'retirar a mão': '',
    'recolher a mão': '',
    'fazer com que retire a mão': '',
    'voltar daí': '',
    'virar-se para longe': '',
    'volta atrás': '',
    'novamente': '',
    'retorno': '',
    'venha': '',
    'arrependei-vos': '',
  },
  // בוא: locuções de aliança/juramento reduzidas ao núcleo; fragmentos dos extras fora.
  'H935': {
    'entrar em aliança': 'firmar aliança',
    'levar para uma aliança': '',
    'levar para o vínculo de uma aliança': '',
    'casar-se entre grupos diferentes': 'casar-se',
    'tornar-se culpado de derramamento de sangue': 'ser culpado de sangue',
    'encarregar alguém de': 'encarregar',
    'prender em uma rede': 'capturar',
    'chegar ao fim dos seus anos': 'morrer',
    'trazer sobre': '',
    'disparar no rim': '',
    'chegar a': '',
    'ser listado pelo nome': 'ser mencionado',
    'ser mencionado pelo nome': 'ser mencionado',
    'dar conselho': 'aconselhar',
    'trazer conselho': '',
    'levar a julgamento': 'julgar',
    'ter à mão': 'dispor de',
    'ter intimidade': '',
    'chegar à plenitude da feminilidade': '',
    'aplicar a mente': 'refletir',
    'prestar juramento em conjunto': 'jurar juntos',
    'colocar sob juramento': 'juramentar',
    'saliência': '',
    'rebordo': '',
    'lebo-hamate': '',
    'ir ou vir': '',
    'entre': '',
    'associar a': 'associar',
    'venha': '',
    'vai': '',
  },
  // יצא: fragmentos com preposição final e cláusulas para fora; ficam os núcleos.
  'H3318': {
    'ir para fora': '',
    'vir para fora': '',
    'trazer para fora': '',
    'carregar para fora': '',
    'tomar-se de pavor': 'apavorar-se',
    'derreter-se a alma': '',
    'dar vazão à ira': 'desabafar',
    'mostrar toda a sua raiva': '',
    'ser de um grupo': '',
    'vir de': '',
    'sair desde': '',
    'sair de': 'sair',
    'gerar-se': 'gerar',
    'sair do ventre': '',
    'sair livre': '',
    'ser declarado culpado': 'considerar culpado',
    'voltar a mão contra': '',
    'dar o último suspiro': '',
    'sair a vida': '',
    'ir a': '',
    'tirar de': 'tirar',
    'livrar de': 'livrar',
    'ter emissão de': 'sair',
    'proceder de': 'proceder',
    'espalhar notícia ruim': '',
    'divulgar má fama': '',
    'sorte caiu para': 'sortear',
    'cobrir despesas': '',
    'trazer para a luz': 'revelar',
    'ir em direção a': '',
    'passar para': '',
    'ser dito': '',
    'crescer de': 'crescer',
    'direta e próxima': '',
    'vai': '',
    'venha': '',
    'sai daí': '',
  },
  'H3319': {
    'ir para fora': '',
    'vir para fora': '',
    'trazer para fora': '',
    'carregar para fora': '',
    'tomar-se de pavor': 'apavorar-se',
    'derreter-se a alma': '',
    'dar vazão à ira': 'desabafar',
    'mostrar toda a sua raiva': '',
    'ser de um grupo': '',
    'vir de': '',
    'sair desde': '',
    'sair de': 'sair',
    'gerar-se': 'gerar',
    'sair do ventre': '',
    'sair livre': '',
    'ser declarado culpado': 'considerar culpado',
    'voltar a mão contra': '',
    'dar o último suspiro': '',
    'sair a vida': '',
    'ir a': '',
    'tirar de': 'tirar',
    'livrar de': 'livrar',
    'ter emissão de': 'sair',
    'proceder de': 'proceder',
    'espalhar notícia ruim': '',
    'divulgar má fama': '',
    'sorte caiu para': 'sortear',
    'cobrir despesas': '',
    'trazer para a luz': 'revelar',
    'ir em direção a': '',
    'passar para': '',
    'ser dito': '',
    'crescer de': 'crescer',
    'direta e próxima': '',
    'vai': '',
    'venha': '',
    'sai daí': '',
  },
  // קום: locuções reduzidas ao núcleo; fragmentos dos extras fora.
  'H6965': {
    'trazer à existência': 'criar',
    'suscitar descendência': 'procriar',
    'estabelecer como próprio': 'apossar-se',
    'adversário': '',
    'ficar em pé': 'ficar de pé',
    'ficar quieto': 'acalmar',
    'não recuar': 'manter-se firme',
    'ter êxito': 'prosperar',
    'estabelecer uma aliança': 'firmar aliança',
    'estar de pé': '',
    'subir em várias aplicações': '',
    'intensiva e causadora': '',
  },
  'A6966': {
    'trazer à existência': 'criar',
    'suscitar descendência': 'procriar',
    'estabelecer como próprio': 'apossar-se',
    'adversário': '',
    'ficar em pé': 'ficar de pé',
    'ficar quieto': 'acalmar',
    'não recuar': 'manter-se firme',
    'ter êxito': 'prosperar',
    'estabelecer uma aliança': 'firmar aliança',
    'estar de pé': '',
    'subir em várias aplicações': '',
    'intensiva e causadora': '',
  },
  'H5927': {
    'montar em': 'montar',
    'trazer para cima': 'elevar',
    'colocar em': 'fornecer',
    'subir em': '',
    'trazer sobre': 'sobrevir',
    'vir sobre': 'sobrevir',
    'levar-se': '',
    'tornar-se objeto de fofocas': 'ser comentado',
    'vir à mente': 'ocorrer',
    'pensar em': 'pensar',
    'pôr pensamento': 'pensar',
    'entrar no registro': '',
    'atirar para frente': 'atirar',
    'primários e secundários': '',
    'vai': '',
    'sobe': '',
    'excel': '',
  },
  'H7761': {
    'trazer sobre': 'atribuir',
    'atribuir a': 'atribuir',
    'cobrar de': 'cobrar',
    'transformar em': 'transformar',
    'fazer casa': 'edificar',
    'pôr o nome': 'nomear',
    'deixar nome e descendentes': 'perpetuar',
    'dar a paga': 'pagar',
    'colocar perante': 'apresentar',
    'dar nome': 'nomear',
    'dar glória': 'glorificar',
    'melhorar o caminho': 'preparar o caminho',
    'ficar em silêncio': 'calar-se',
    'não falar nada': '',
    'dizer o que falar': 'instruir',
    'dar na mão': 'entregar',
    'dar atenção': 'atentar',
    'preocupar-se com': 'preocupar-se',
    'considerar consigo mesmo': 'ponderar',
    'estabelecer um prazo': 'fixar um prazo',
    'marcar o tempo': 'fixar um prazo',
    'providenciar um lugar': 'providenciar lugar',
    'importar-se com': 'importar-se',
    'pôr a vida em risco': '',
    'decidir fazer': '',
    'fixar a mente em': 'atentar',
    'olhar sobre': '',
    'símbolo de azar': '',
    'carrancudo': '',
  },
  'H7311A': {
    'fazer alto': 'elevar',
    'construir no alto': '',
    'colocar alto': 'elevar',
    'crescer alto': 'crescer',
    'tomar sobre si': '',
    'prevalecido': 'prevalecente',
    'apreciar-se': 'orgulhar-se',
    'ficar orgulhoso': 'orgulhar-se',
    'tirar o jugo': 'aliviar',
    'aliviar as durezas': 'aliviar',
    'livrar da morte': 'livrar',
    'levantar a mão': 'jurar',
    'erguer a mão': 'jurar',
    'erguer a cabeça': 'ficar confiante',
    'erguer o chifre': 'vangloriar-se',
    'levantar o chifre': 'fortalecer',
    'erguer o seu pé': 'agir',
    'erguer-se contra': 'rebelar-se',
    'braço erguido': 'ameaçar',
    'alturas': '',
    'ficar quieto': 'acalmar',
  },
  'A7313': {
    'fazer alto': 'elevar',
    'construir no alto': '',
    'colocar alto': 'elevar',
    'crescer alto': 'crescer',
    'tomar sobre si': '',
    'prevalecido': 'prevalecente',
    'apreciar-se': 'orgulhar-se',
    'ficar orgulhoso': 'orgulhar-se',
    'tirar o jugo': 'aliviar',
    'aliviar as durezas': 'aliviar',
    'livrar da morte': 'livrar',
    'levantar a mão': 'jurar',
    'erguer a mão': 'jurar',
    'erguer a cabeça': 'ficar confiante',
    'erguer o chifre': 'vangloriar-se',
    'levantar o chifre': 'fortalecer',
    'erguer o seu pé': 'agir',
    'erguer-se contra': 'rebelar-se',
    'braço erguido': 'ameaçar',
    'alturas': '',
    'ficar quieto': 'acalmar',
  },
  'H5674': {
    'fazer um pacto': 'firmar aliança',
    'entrar em aliança': 'firmar aliança',
    'meter-se em': 'meter-se',
    'rolar por': 'rolar',
    'não ter limite': '',
    'fazer proclamação': 'proclamar',
    'soar a trombeta': 'tocar a trombeta',
    'ignorar uma ofensa': '',
    'falar sobre': 'falar',
    'passar para': 'passar',
    'pôr para': '',
    'ignorar-se': '',
    'desenhar através de': 'atravessar',
    'ser libertado do trabalho escravo': 'libertar-se',
    'mãos foram libertas do cesto': '',
    'vencir-se': 'vencer-se',
    'seja arrogante': '',
    'intensivo': '',
    'causador': '',
    'enfurecer-se': 'enfurecer-se',
  },
  'H5975': {
    'ficar em pé': 'ficar de pé',
    'estar em pé': 'ficar de pé',
    'ficar contra': 'opor-se',
    'ter o poder': 'prevalecer',
    'manter-se à distância': 'afastar-se',
    'juntar-se a': 'juntar-se',
    'serem convocados juntamente': '',
    'fazer o serviço': 'servir',
    'ficar à direita de': 'ficar à direita',
    'estar a serviço': '',
    'pôr a serviço': 'servir',
    'pôr-se': 'ficar em pé',
    'colocar no lugar': 'posicionar',
    'dar firmeza': 'firmar',
    'seja servo de': '',
    'em frente': '',
    'fazer uma posição': 'posicionar-se',
    'tomar uma posição': 'tomar posição',
    'segurar o chão da pessoa': '',
    'sede firmes': '',
    'intransitivas e transitivas': '',
    'assistir em': 'assistir',
    'fique parado': '',
    'atraso': '',
    'venha para a cena': '',
    'estar de pé': 'ficar de pé',
    'estar numa atitude de pé': 'ficar de pé',
  },
  'H5976': {
    'ficar em pé': 'ficar de pé',
    'estar em pé': 'ficar de pé',
    'ficar contra': 'opor-se',
    'ter o poder': 'prevalecer',
    'manter-se à distância': 'afastar-se',
    'juntar-se a': 'juntar-se',
    'serem convocados juntamente': '',
    'fazer o serviço': 'servir',
    'ficar à direita de': 'ficar à direita',
    'estar a serviço': '',
    'pôr a serviço': 'servir',
    'pôr-se': 'ficar em pé',
    'colocar no lugar': 'posicionar',
    'dar firmeza': 'firmar',
    'seja servo de': '',
    'em frente': '',
    'fazer uma posição': 'posicionar-se',
    'tomar uma posição': 'tomar posição',
    'segurar o chão da pessoa': '',
    'sede firmes': '',
    'intransitivas e transitivas': '',
    'assistir em': 'assistir',
    'fique parado': '',
    'atraso': '',
    'venha para a cena': '',
    'estar de pé': 'ficar de pé',
    'estar numa atitude de pé': 'ficar de pé',
  },
  'H5186': {
    'abaixar os ombros': '',
    'desviar o caminho': 'desencaminhar',
    'perverter a causa': 'perverter',
    'estender a mão': 'punir',
    'estender a linha de medir': 'medir',
    'estender o cordel': 'medir',
    'armar a tenda': 'acampar',
    'armar acampamento': 'acampar',
    'armar barracas': 'acampar',
    'estender seu braço': 'estender',
    'ir para o lado': 'desviar',
    'desviar do caminho': 'desviar-se',
    'inclinar-se para': 'inclinar-se',
    'ir em frente': 'seguir',
    'coração se inclina': '',
    'fazer com que o coração se incline': 'inclinar-se',
    'dispor o coração': 'dispor-se',
    'focar atenção em': 'focar a atenção',
    'fazer com que foque sua atenção': 'focar a atenção',
    'desviar-se de': 'desviar-se',
    'afastar-se de': 'afastar-se',
    'passar para o lado de': '',
    'desviar-se para seguir': '',
    'oferta': '',
    'curvar-se para longe': '',
    'dobrar': 'dobrar',
    'estiramento': '',
    'espalhem-se': '',
    'pitch': '',
  },
  'H4390': {
    'estar cheio de': 'estar cheio',
    'encher de': 'encher',
    'na plenitude': 'plenitude',
    'bem cheio': 'cheio',
    'todo vapor': '',
    'dar completamente': '',
    'instalar em ofício': 'instalar',
    'cobrir de vergonha': 'envergonhar',
    'encher de vergonha': '',
    'amontoar vergonha': '',
    'pôr na corda': 'encordoar',
    'puxar as cordas do arco': '',
    'disparar o arco': 'disparar',
    'estar totalmente disposto a': '',
    'ser inteiramente fiel a alguém': 'ser fiel',
    'em uma aplicação ampla': '',
  },
  'A4391': {
    'estar cheio de': 'estar cheio',
    'encher de': 'encher',
    'na plenitude': 'plenitude',
    'bem cheio': 'cheio',
    'todo vapor': '',
    'dar completamente': '',
    'instalar em ofício': 'instalar',
    'cobrir de vergonha': 'envergonhar',
    'encher de vergonha': '',
    'amontoar vergonha': '',
    'pôr na corda': 'encordoar',
    'puxar as cordas do arco': '',
    'disparar o arco': 'disparar',
    'estar totalmente disposto a': '',
    'ser inteiramente fiel a alguém': 'ser fiel',
    'em uma aplicação ampla': '',
  },
  'H4392': {
    'estar cheio de': 'estar cheio',
    'encher de': 'encher',
    'na plenitude': 'plenitude',
    'bem cheio': 'cheio',
    'todo vapor': '',
    'dar completamente': '',
    'instalar em ofício': 'instalar',
    'cobrir de vergonha': 'envergonhar',
    'encher de vergonha': '',
    'amontoar vergonha': '',
    'pôr na corda': 'encordoar',
    'puxar as cordas do arco': '',
    'disparar o arco': 'disparar',
    'estar totalmente disposto a': '',
    'ser inteiramente fiel a alguém': 'ser fiel',
    'em uma aplicação ampla': '',
  },
  'G1722': {
    'enquanto ao mesmo tempo': 'enquanto',
    'com o resultado que': '',
    'realmente': '',
    'insistir no valor da pessoa': 'valorizar',
    'reivindicar a importância de uma pessoa': 'valorizar',
    'por motivo de': '',
    'em união com': 'em união',
    'muito tempo': 'por muito tempo',
    'longo': '',
    'por um pouco': 'brevemente',
    'breve': '',
    'curto período de tempo': '',
    'sem muitos problemas': 'facilmente',
    'sem dificuldade': '',
    'por assim dizer': '',
    'de forma evidente': '',
    'bem conhecido': '',
    'rápido': 'rapidamente',
    'tempo muito curto': '',
    'em segredo': 'secretamente',
    'privado': '',
    'próxima': '',
    'in': '',
    'on': '',
    'pouco de tempo': 'brevemente',
  },
  'H8180': {
    'povo da cidade': 'concidadãos',
    'gente da cidade': '',
    'meus concidadãos': '',
    'porta da estrumeira': 'Portão do esterco',
    'porta de benjamim': 'Portão de Benjamim',
    'porta do vale': 'Portão do Vale',
    'porta do oleiro': 'Portão dos Cacos',
    'porta do fundamento': 'Portão do Fundamento',
    'porta velha': 'Portão Velho',
    'portão leste': '',
    'porta do rei': 'Portão do Rei',
    'porta do cavalo': 'Portão dos Cavalos',
    'porta de sur': 'Portão Sur',
    'porta salequete': 'portão de Salequete',
    'cem vezes': '',
    'medida': 'medir',
    'contabilização': '',
    'medidas': 'medir',
  },
  'H8179A': {
    'povo da cidade': 'concidadãos',
    'gente da cidade': '',
    'meus concidadãos': '',
    'porta da estrumeira': 'Portão do esterco',
    'porta de benjamim': 'Portão de Benjamim',
    'porta do vale': 'Portão do Vale',
    'porta do oleiro': 'Portão dos Cacos',
    'porta do fundamento': 'Portão do Fundamento',
    'porta velha': 'Portão Velho',
    'portão leste': '',
    'porta do rei': 'Portão do Rei',
    'porta do cavalo': 'Portão dos Cavalos',
    'porta de sur': 'Portão Sur',
    'porta salequete': 'portão de Salequete',
    'cem vezes': '',
    'medida': 'medir',
    'contabilização': '',
    'medidas': 'medir',
  },
  'H2388': {
    'mostrar sua força': '',
    'juntar suas forças': '',
    'fortalecer sua posição': '',
    'dar força': '',
    'ficar preso': 'prender-se',
    'repousar firmemente': 'firmar-se',
    'manter no lugar': '',
    'tomar coragem': 'animar-se',
    'cobrar ânimo': 'animar',
    'preparar-se para enfrentar': 'preparar-se',
    'agir com teimosia': '',
    'aderir a': 'aderir',
    'unir-se a': 'unir-se',
    'persistir em': 'persistir',
    'fortalecer o controle': '',
    'ser': '',
    'assim': '',
    'crescer forte': 'fortalecer-se',
    'ajuda': 'ajudar',
    'corajoso': '',
    'cura': 'curar',
    'reparo': 'reparar',
    'não fortaleci-o': '',
  },
  'H6437': {
    'seguir seus interesses': 'agir por conta própria',
    'olhar para': 'olhar',
    'voltar-se para': 'voltar-se',
    'inclinar-se para': 'inclinar-se',
    'para onde quer que se volte': '',
    'voltar-se para deixar': '',
    'virar-se para voltar': '',
    'virar as costas': 'afastar-se',
    'estar voltado para': 'voltar-se',
    'dar atenção a': 'atentar',
    'ter expectativa de': 'esperar',
    'esperar por': 'esperar',
    'começar a considerar': 'considerar',
    'decidir o que mais fazer': 'decidir',
    'resolver o que fazer': 'resolver',
    'se tornar': 'tornar-se',
    'dar as costas': 'afastar-se',
    'voltar as costas': 'afastar-se',
    'coração se desviar': '',
    'afastar-se de': 'afastar-se',
    'portão da esquina': '',
    'virar para a frente': 'virar',
    'virar e olhar': 'virar',
    'volta': '',
    'face': '',
    'declínio': '',
    'consideração': 'considerar',
  },
  'H6605': {
    'abrir a porta ou portão para': 'abrir',
    'habilitar a ouvir': 'capacitar para ouvir',
    'dar a fala': '',
    'fazer com que possa ter filhos': '',
    'fazer fecunda': 'fertilizar',
    'dar palavras ao lábios': '',
    'libertar mantidas injustamente em cativeiro': 'libertar',
    'tirar do poder': 'destituir',
    'pôr em liberdade': 'libertar',
    'olhos abertos': 'atento',
    'olhos vigilantes': 'atento',
    'abrir a mão': '',
    'abrir ampla': '',
    'pedras gravadas com as gravuras de um selo': '',
  },
  'A6606': {
    'abrir a porta ou portão para': 'abrir',
    'habilitar a ouvir': 'capacitar para ouvir',
    'dar a fala': '',
    'fazer com que possa ter filhos': '',
    'fazer fecunda': 'fertilizar',
    'dar palavras ao lábios': '',
    'libertar mantidas injustamente em cativeiro': 'libertar',
    'tirar do poder': 'destituir',
    'pôr em liberdade': 'libertar',
    'olhos abertos': 'atento',
    'olhos vigilantes': 'atento',
    'abrir a mão': '',
    'abrir ampla': '',
    'pedras gravadas com as gravuras de um selo': '',
  },
  'H7971': {
    'enviar contra': 'enviar',
    'divorciar-se de': 'divorciar-se',
    'mandar para casa': '',
    'dar cria': 'parir',
    'pôr fogo em': '',
    'lançar fora': 'lançar',
    'dar livre curso': 'soltar',
    'soltar as rédeas': '',
    'mandar sobre': '',
    'segurar o ramo da videira junto ao nariz': 'insultar',
    'deixar seu cabelo crescer': 'crescer o cabelo',
    'estender mão': 'estender a mão',
    'pôr a mão': '',
    'empurrar para o lado os pés': 'desviar-se',
    'para fora': '',
    'enviar para longe': 'enviar',
    'dar livre curso à boca': 'soltar',
    'soltar as rédeas da boca': '',
  },
  'A7972': {
    'enviar contra': 'enviar',
    'divorciar-se de': 'divorciar-se',
    'mandar para casa': '',
    'dar cria': 'parir',
    'pôr fogo em': '',
    'lançar fora': 'lançar',
    'dar livre curso': 'soltar',
    'soltar as rédeas': '',
    'mandar sobre': '',
    'segurar o ramo da videira junto ao nariz': 'insultar',
    'deixar seu cabelo crescer': 'crescer o cabelo',
    'estender mão': 'estender a mão',
    'pôr a mão': '',
    'empurrar para o lado os pés': 'desviar-se',
    'para fora': '',
    'enviar para longe': 'enviar',
    'dar livre curso à boca': 'soltar',
    'soltar as rédeas da boca': '',
  },
  'H3117': {
    'na hora em que': '',
    'dias futuros': '',
    'dias por vir': '',
    'primeiro': '',
    'logo': '',
    'em outros tempos': '',
    'mais de ano': 'mais de um ano',
    'tempo todo': '',
    'cada vez mais': '',
    'no curso do tempo': 'com o tempo',
    'no tempo devido': '',
    'avançado em idade': 'idoso',
    'idade bem avançada': 'idade avançada',
    'de muita idade': 'muito idoso',
    'farto': '',
    'ancião': 'ancião',
    'de um pôr do sol para o próximo': '',
    'seja literal do nascer do sol ao pôr do sol': '',
  },
  'H3118': {
    'na hora em que': '',
    'dias futuros': '',
    'dias por vir': '',
    'primeiro': '',
    'logo': '',
    'em outros tempos': '',
    'mais de ano': 'mais de um ano',
    'tempo todo': '',
    'cada vez mais': '',
    'no curso do tempo': 'com o tempo',
    'no tempo devido': '',
    'avançado em idade': 'idoso',
    'idade bem avançada': 'idade avançada',
    'de muita idade': 'muito idoso',
    'farto': '',
    'ancião': 'ancião',
    'de um pôr do sol para o próximo': '',
    'seja literal do nascer do sol ao pôr do sol': '',
  },
  'H3513': {
    'ser um peso': 'pesar',
    'dar trabalho': 'dificultar',
    'impor pesadas cargas': '',
    'coisa': '',
    'glorioso palavra': 'glorioso',
    'renomar-se': 'renomear-se',
    'fazer-se de importante': '',
    'fingir ser importante': '',
    'ser difícil de suportar': 'ser difícil',
    'carregado de': 'carregado',
    'prender com correntes pesadas': 'acorrentar',
    'ficar teimoso': 'obstinar-se',
    'agir de modo teimoso': 'obstinar-se',
    'em um mau sentido caroço': '',
    'fazer peso': 'pesar',
    'ricos': '',
    'honrados': '',
    'obstinar-se no coração': 'obstinar-se',
  },
  'H3947': {
    'tirar de': 'tirar',
    'passar por': '',
    'falar por conta própria': 'inventar',
    'inventar palavras': 'inventar',
    'levar palavras': 'proferir',
    'refletir sobre o que dizer': 'refletir',
    'determinar um tempo': '',
    'incluir em uma aliança': 'incluir na aliança',
    'tomar na mão': 'pegar',
    'transportar': 'transportar',
    'chumbo': '',
    'conduta': '',
    'captura': 'capturar',
  },
  'G2596': {
    'em todo o': '',
    'face': '',
    'offshore de': '',
    'realmente': '',
    'privado': '',
    'ter a cabeça coberta': '',
    'aceitar uma queixa em tribunal': 'receber acusação',
    'admitir uma queixa ao julgamento': '',
    'em pormenor': 'em detalhe',
    'item após o outro': '',
    'continuar com o propósito de': 'perseverar',
    'lutar para alcançar um objetivo': 'perseverar',
    'aspecto exterior': '',
  },
  'H6213': {
    'lidar com espíritos dos mortos e médiuns': 'consultar os mortos',
    'mandar fazer': 'encomendar',
    'cuidar de': 'cuidar',
    'fazer proezas': '',
    'proceder exemplarmente': '',
    'tornar o nome célebre': 'tornar célebre',
    'fazer nome': 'tornar-se famoso',
    'dar família': 'formar família',
    'estabelecer uma dinastia': 'estabelecer dinastia',
    'firmar a casa': 'estabelecer dinastia',
    'vir de': 'vir',
    'fazer carícias': '',
  },
  'H3240': {
    'ficar vazia': 'ficar vazio',
    'aberta': '',
    'dar vazão à raiva': 'desabafar',
    'achar descanso': 'descansar',
    'deixar seu lugar': '',
    'deixar para': '',
    'descer sobre': 'descer',
    'abrir mão de': 'abrir mão',
    'retirar mão': '',
    'abaixar a mão': '',
    'deixar as mãos à toa': '',
    'permitir a permanência': 'permitir permanência',
  },
  'H5117': {
    'ficar vazia': 'ficar vazio',
    'aberta': '',
    'dar vazão à raiva': 'desabafar',
    'achar descanso': 'descansar',
    'deixar seu lugar': '',
    'deixar para': '',
    'descer sobre': 'descer',
    'abrir mão de': 'abrir mão',
    'retirar mão': '',
    'abaixar a mão': '',
    'deixar as mãos à toa': '',
    'permitir a permanência': 'permitir permanência',
  },
  'H7896': {
    'fazer de': 'fazer',
    'pôr como': 'nomear',
    'dar um prazo': 'fixar um prazo',
    'marcar um tempo': 'fixar um prazo',
    'colocar mão': 'pôr a mão',
    'dar as mãos': '',
    'preocupar-se com': 'preocupar-se',
    'fazer de refúgio': 'refugiar-se',
    'pôr sua confiança': 'confiar',
    'ter preocupações': 'preocupar-se',
    'ter inquietações': 'preocupar-se',
    'falar contra os céus': 'blasfemar',
    'voltar-se para': 'voltar-se',
    'tomar uma posição': 'tomar posição',
    'mente a': '',
    'estação': '',
    'lay': '',
  },
  'H8371': {
    'fazer de': 'fazer',
    'pôr como': 'nomear',
    'dar um prazo': 'fixar um prazo',
    'marcar um tempo': 'fixar um prazo',
    'colocar mão': 'pôr a mão',
    'dar as mãos': '',
    'preocupar-se com': 'preocupar-se',
    'fazer de refúgio': 'refugiar-se',
    'pôr sua confiança': 'confiar',
    'ter preocupações': 'preocupar-se',
    'ter inquietações': 'preocupar-se',
    'falar contra os céus': 'blasfemar',
    'voltar-se para': 'voltar-se',
    'tomar uma posição': 'tomar posição',
    'mente a': '',
    'estação': '',
    'lay': '',
  },
  'G2192': {
    'ter um parecer': 'opinar',
    'manter uma visão': 'opinar',
    'ser capaz de': 'poder',
    'ter a capacidade de': 'poder',
    'experimentar junto com': 'compartilhar',
    'compartilhar na experiência': 'compartilhar',
    'ser um adivinho': 'adivinhar',
    'estar prestes a morrer': 'morrer',
    'segurar usado em aplicações muito diversas': '',
    'capacidade': '',
    'direta ou remota': '',
    'tais como a posse': '',
    'contiuidade': '',
    'relação ou condição': '',
  },
  'H7121': {
    'de renome': '',
    'dar nome': 'nomear',
    'ser de': '',
    'sair ao encontro': '',
    'trazer sobre': 'causar',
    'ser o caso': 'acontecer',
    'estar por acaso': '',
    'procurar por': 'procurar',
    'recorrer a': 'recorrer',
    'nome': '',
    'chamar a': 'chamar',
    'chamada': '',
    'pronuncie um som alto': '',
    'chorar': 'chorar',
    'endereço por nome': 'chamar pelo nome',
  },
  'H7122': {
    'de renome': '',
    'dar nome': 'nomear',
    'ser de': '',
    'sair ao encontro': '',
    'trazer sobre': 'causar',
    'ser o caso': 'acontecer',
    'estar por acaso': '',
    'procurar por': 'procurar',
    'recorrer a': 'recorrer',
    'nome': '',
    'chamar a': 'chamar',
    'chamada': '',
    'pronuncie um som alto': '',
    'chorar': 'chorar',
    'endereço por nome': 'chamar pelo nome',
  },
  'A7123': {
    'de renome': '',
    'dar nome': 'nomear',
    'ser de': '',
    'sair ao encontro': '',
    'trazer sobre': 'causar',
    'ser o caso': 'acontecer',
    'estar por acaso': '',
    'procurar por': 'procurar',
    'recorrer a': 'recorrer',
    'nome': '',
    'chamar a': 'chamar',
    'chamada': '',
    'pronuncie um som alto': '',
    'chorar': 'chorar',
    'endereço por nome': 'chamar pelo nome',
  },
  'H7125': {
    'de renome': '',
    'dar nome': 'nomear',
    'ser de': '',
    'sair ao encontro': '',
    'trazer sobre': 'causar',
    'ser o caso': 'acontecer',
    'estar por acaso': '',
    'procurar por': 'procurar',
    'recorrer a': 'recorrer',
    'nome': '',
    'chamar a': 'chamar',
    'chamada': '',
    'pronuncie um som alto': '',
    'chorar': 'chorar',
    'endereço por nome': 'chamar pelo nome',
  },
  'H1980': {
    'andar por': 'andar',
    'arrastar para': 'conduzir',
    'guiar para': 'guiar',
    'se acabar': 'acabar-se',
    'trazer vergonha': 'envergonhar',
    'fugir para salvar a vida': 'fugir',
    'ir até': 'ir',
    'estender-se até': 'estender-se',
    'vivo': '',
  },
  'A1981': {
    'andar por': 'andar',
    'arrastar para': 'conduzir',
    'guiar para': 'guiar',
    'se acabar': 'acabar-se',
    'trazer vergonha': 'envergonhar',
    'fugir para salvar a vida': 'fugir',
    'ir até': 'ir',
    'estender-se até': 'estender-se',
    'vivo': '',
  },
  'A1946': {
    'andar por': 'andar',
    'arrastar para': 'conduzir',
    'guiar para': 'guiar',
    'se acabar': 'acabar-se',
    'trazer vergonha': 'envergonhar',
    'fugir para salvar a vida': 'fugir',
    'ir até': 'ir',
    'estender-se até': 'estender-se',
    'vivo': '',
  },
  'H3212': {
    'andar por': 'andar',
    'arrastar para': 'conduzir',
    'guiar para': 'guiar',
    'se acabar': 'acabar-se',
    'trazer vergonha': 'envergonhar',
    'fugir para salvar a vida': 'fugir',
    'ir até': 'ir',
    'estender-se até': 'estender-se',
    'vivo': '',
  },
  'H3381': {
    'ir para baixo': '',
    'caminhar para baixo': 'descer',
    'levar para baixo': 'baixar',
    'trazer para baixo': 'baixar',
    'conduzir para baixo': 'baixar',
    'cair sobre a própria cabeça': 'perecer',
    'lançar para baixo': '',
    'trazer abaixo os cabelos brancos': 'morrer',
    'descer os cabelos brancos': 'morrer',
    'fluir abaixo': 'fluir',
    'derramar lágrimas': 'chorar',
    'chorar amargamente': 'chorar',
    'encher de lágrimas': 'chorar',
    'chorar abundantemente': 'chorar',
    'desfazer-se em lágrimas': 'chorar',
    'vir para baixo': 'descer',
    'ser derrubada': 'derrubar-se',
    'em lágrimas': '',
    'como a costa': '',
    'inimigo': '',
    'limite': '',
    'convencionalmente para uma região inferior': '',
    'venha': '',
    'desça': '',
    'bacia': '',
  },
  'H4672': {
    'ser capaz': 'poder',
    'ser capaz de ajudar': 'poder',
    'achar coragem': 'animar-se',
    'entregar nas mãos': 'entregar',
    'achar a sepultura': '',
    'se achar': 'achar-se',
    'levar para': 'levar',
    'estar em': 'estar',
    'achar-se em': 'achar-se',
    'achar favor': '',
    'achar graça': '',
    'de forma transitória': '',
    'vir adiante para': '',
    'luz sobre': '',
    'encontrar ou adquirir': 'encontrar',
    'encontrar ou estar presente': 'encontrar',
    'aparecer ou existir': 'aparecer',
    'find': '',
  },
  'H7218': {
    'andar de cabeça erguida': 'andar confiante',
    'cabeça é elevada': '',
    'erguer a cabeça': 'ficar confiante',
    'fazer confiante': 'encorajar',
    'ser uma ameaça': 'ameaçar',
    'libertar da prisão': 'libertar',
    'erva venenosa': 'meimendro',
    'envenenado': 'venenoso',
    'rôs': '',
    'de lugar': '',
    'seja literal ou figurativo em muitas aplicações': '',
    'tempo': '',
    'posto': '',
    'itc': '',
  },
  'H7219': {
    'andar de cabeça erguida': 'andar confiante',
    'cabeça é elevada': '',
    'erguer a cabeça': 'ficar confiante',
    'fazer confiante': 'encorajar',
    'ser uma ameaça': 'ameaçar',
    'libertar da prisão': 'libertar',
    'erva venenosa': 'meimendro',
    'envenenado': 'venenoso',
    'rôs': '',
    'de lugar': '',
    'seja literal ou figurativo em muitas aplicações': '',
    'tempo': '',
    'posto': '',
    'itc': '',
  },
  'H7220': {
    'andar de cabeça erguida': 'andar confiante',
    'cabeça é elevada': '',
    'erguer a cabeça': 'ficar confiante',
    'fazer confiante': 'encorajar',
    'ser uma ameaça': 'ameaçar',
    'libertar da prisão': 'libertar',
    'erva venenosa': 'meimendro',
    'envenenado': 'venenoso',
    'rôs': '',
    'de lugar': '',
    'seja literal ou figurativo em muitas aplicações': '',
    'tempo': '',
    'posto': '',
    'itc': '',
  },
  'G1537': {
    'em resultado de': 'como resultado de',
    'de todas as idades passadas': '',
    'desde o início dos tempos': '',
    'exclusivamente uma questão de': '',
    'de forma limitada': 'em parte',
    'conceder uma posição elevada': '',
    'sentar no lado direito de': 'sentar-se à direita de',
    'ser dado um estatuto um pouco menos elevado': 'sentar-se à esquerda de',
    'sentar no lado esquerdo de': 'sentar-se à esquerda de',
    'direto ou remoto': '',
  },
  'H7999': {
    'ser acabada': 'acabar-se',
    'ser terminada': 'acabar-se',
    'levar ao fim': 'acabar',
    'pôr fim em': 'findar',
    'pagar por': 'pagar',
    'ser levado a estar em paz': 'viver em paz',
    'viver em paz com': 'viver em paz',
    'fazer paz com': 'fazer paz',
    'ser': '',
    'fazer concluída': 'completar',
    'corpo ou propriedade': '',
  },
  'A8000': {
    'ser acabada': 'acabar-se',
    'ser terminada': 'acabar-se',
    'levar ao fim': 'acabar',
    'pôr fim em': 'findar',
    'pagar por': 'pagar',
    'ser levado a estar em paz': 'viver em paz',
    'viver em paz com': 'viver em paz',
    'fazer paz com': 'fazer paz',
    'ser': '',
    'fazer concluída': 'completar',
    'corpo ou propriedade': '',
  },
  'G2983': {
    'tomar conta de': 'tomar conta',
    'vir a acreditar': 'crer',
    'tirar proveito de por enganos': 'explorar',
    'explorar por engano': 'explorar',
    'fazer experiência': 'experimentar',
    'para se tornar um rei': 'tornar-se rei',
    'para se tornar confiante': 'confiar',
    'ter coragem': 'animar-se',
    'mostrar favoritismo': 'favorecer',
    'parcialidade': 'parcial',
    'estar preparado para sofrer até mesmo até a morte': '',
    'pegar a cruz da pessoa': 'pegar a cruz',
    'enquanto g138 é mais violento': '',
    'apreender ou remover': 'apreender',
  },
  'G5207': {
    'meu querido homem': '',
    'meu caro rapaz': '',
    'minha querida': '',
    'descendente do sexo masculino': 'descendente',
    'filho da': '',
    'pessoa de': '',
    'descendência de': '',
    'alguém que tem as características de': '',
    'nação de israel': '',
    'pessoas não religiosas': '',
    'pessoas desta idade': '',
    'convidados de casamento ou amigos do noivo': 'amigos do noivo',
  },
  'H637': {
    'face': '',
    'segurar o ramo da videira junto ao nariz': 'insultar',
    'é mesmo': '',
    'significa adesão': '',
    'também ou sima': '',
  },
  'A638': {
    'face': '',
    'segurar o ramo da videira junto ao nariz': 'insultar',
    'é mesmo': '',
    'significa adesão': '',
    'também ou sima': '',
  },
  'H639': {
    'face': '',
    'segurar o ramo da videira junto ao nariz': 'insultar',
    'é mesmo': '',
    'significa adesão': '',
    'também ou sima': '',
  },
  'H7235': {
    'ter muitas patas': 'ter muitas pernas',
    'em grande medida': 'grandemente',
    'fazer muito': 'multiplicar',
    'lucrar com uma venda': 'lucrar',
  },
  'A7236': {
    'ter muitas patas': 'ter muitas pernas',
    'em grande medida': 'grandemente',
    'fazer muito': 'multiplicar',
    'lucrar com uma venda': 'lucrar',
  },
  'H8210': {
    'derramar a ira': 'despejar',
    'dar a paga segundo as más ações': 'castigar',
    'despejar o castigo merecido': 'castigar',
    'derramar a queixa': 'queixar-se',
    'expor reclamações': 'reclamar',
    'vida se desvanecer': 'desvanecer',
    'dar seus favores': '',
    'despejar o desejo': 'desejar',
    'erguer uma rampa de ataque': 'erguer rampa',
    'pés escorregam': '',
    'estar profundamente triste': 'entristecer-se',
    'derramar desprezo': 'desprezar',
    'para montá-lo': '',
    'para se espalhar': 'espalhar-se',
    'derramar para fora sangue': 'derramar sangue',
    'dinheiro': '',
    'alma': '',
    'libação': '',
    'metal líquido': '',
    'até mesmo um sólido': '',
    'também para gastar vida': '',
    'reclamação': '',
  },
  'G1325': {
    'de depósito': 'em depósito',
    'colocar em um banco': 'depositar',
    'fazer experiência': 'experimentar',
    'fazer um pacto': 'firmar aliança',
    'fazer um acordo': 'firmar acordo',
    'jurar dizer a verdade': 'jurar',
    'promete diante de deus que dirás a verdade': 'jurar',
    'fazer o melhor de si': 'esforçar-se',
    'tentar muito duro': 'esforçar-se',
    'dar algo a alguém para dizer': 'ajudar a dizer',
    'ajudar alguém a dizer algo': 'ajudar a dizer',
    'dar frutos': 'produzir frutos',
    'dar a vida': 'morrer por',
    'dar utilizado em uma aplicação muito ampla': '',
    'muito modificado pela conexão': '',
    'dar a vida de alguém': 'morrer por',
  },
  'G4314': {
    'por razões de': 'por causa de',
    'ter como consequência': '',
    'terminar em': 'resultar',
    'resultado em': 'resultar',
    'ao grau que': 'até',
    'no parecer de': 'a juízo de',
    'no sentença de': '',
    'ser comparado com': 'comparar-se',
    'por um pouco': 'brevemente',
    'não muito': '',
    'para se ferir por reagir contra uma pessoa ou comando': '',
    'pouco de tempo': 'brevemente',
    'breve': '',
    'curto período de tempo': '',
    'realmente': '',
    'em segredo': 'secretamente',
    'privado': '',
    'para frente para': '',
    'para onde ou para onde se baseia': '',
    'lugar': '',
    'da direção': '',
    'lado de': '',
    'hora': '',
    'pertencente a': '',
    'ocasião': '',
    'juízo de': '',
  },
  'G5087': {
    'dar uma tarefa a': 'atribuir',
    'de depósito': 'em depósito',
    'colocar em um banco': 'depositar',
    'sujeitos a': 'submeter-se',
    'ouvir atentamente': 'ouvir com atenção',
    'para não esquecer': '',
    'guardar na mente como valioso': 'guardar',
    'colocar à disposição de alguém': 'disponibilizar',
    'virar para': 'virar',
    'ajoelhar-se': 'ajoelhar-se',
    'morrer voluntariamente': 'morrer',
    'em uma postura passiva ou horizontal': '',
    'colocar na aplicação mais ampla': '',
    'portanto': '',
    'diferente de g2476': '',
    'enquanto g2749 é adequadamente reflexiva e totalmente prostrada': '',
  },
  'G5342': {
    'conduzir ao longo': 'conduzir',
    'para chumbo': '',
    'suportar sob': 'suportar',
    'mostrar que algo aconteceu': 'demonstrar',
    'demonstrar que algo era real': 'demonstrar',
    'dar frutos': 'produzir frutos',
    'passar para': 'passar',
    'mudar para': 'mudar',
    'como segue': '',
  },
  'H1540': {
    'ser exposto': 'expor-se',
    'descobrir corpo': 'despir-se',
    'para o exílio': 'exilar-se',
    'ir para o exílio': 'exilar-se',
  },
  'A1541': {
    'ser exposto': 'expor-se',
    'descobrir corpo': 'despir-se',
    'para o exílio': 'exilar-se',
    'ir para o exílio': 'exilar-se',
  },
  'H2015': {
    'virar as costas': 'afastar-se',
    'virar de cabeça para baixo': '',
    'circular sobre': 'circular',
    'tornar-se em': 'tornar-se',
    'transformar-se em': 'transformar-se',
    'voltar-se contra': 'opôr-se',
    'transformar em': 'transformar',
    'converter em': 'converter',
    'mudar aparência': 'mudar de aparência',
    'apoderar-se de': 'apoderar-se',
    'ser entregue a': 'ser entregue',
    'passar para': 'passar',
    'virar à volta': 'virar',
    'mudar para': 'mudar',
    'vire-se': '',
    'capotagem': '',
    'alteração': '',
  },
  'H3045': {
    'ser perito em': 'ser perito',
    'ser hábil com': 'ser hábil',
    'saber como': 'saber',
    'ter algo a fazer com': '',
    'associar-se a': 'associar-se',
    'importar-se com': 'importar-se',
    'ter relações': '',
    'coabitar com': 'coabitar',
    'passar por': '',
    'dar uma lição': 'ensinar',
    'atentar para': 'atentar',
    'pensar sobre': 'pensar',
    'ter conhecimento': 'conhecer',
    'seja sábio': '',
    'ser habilidoso em': 'ser habilidoso',
    'estar familiarizado com': 'estar familiarizado',
    'aprender a saber': 'aprender',
    'descobrir e discernir': 'discernir',
    'conhecer uma pessoa': 'conhecer',
    'cuidado': '',
    'verificar por ver': '',
    'reconhecimento': 'reconhecer',
    'instrução': 'instruir',
    'designação': '',
    'punição': '',
    'não sei': '',
    'não esperar': '',
  },
  'A3046': {
    'ser perito em': 'ser perito',
    'ser hábil com': 'ser hábil',
    'saber como': 'saber',
    'ter algo a fazer com': '',
    'associar-se a': 'associar-se',
    'importar-se com': 'importar-se',
    'ter relações': '',
    'coabitar com': 'coabitar',
    'passar por': '',
    'dar uma lição': 'ensinar',
    'atentar para': 'atentar',
    'pensar sobre': 'pensar',
    'ter conhecimento': 'conhecer',
    'seja sábio': '',
    'ser habilidoso em': 'ser habilidoso',
    'estar familiarizado com': 'estar familiarizado',
    'aprender a saber': 'aprender',
    'descobrir e discernir': 'discernir',
    'conhecer uma pessoa': 'conhecer',
    'cuidado': '',
    'verificar por ver': '',
    'reconhecimento': 'reconhecer',
    'instrução': 'instruir',
    'designação': '',
    'punição': '',
    'não sei': '',
    'não esperar': '',
  },
  'H3615': {
    'passar dias': 'passar o tempo',
    'viver vida': 'viver',
    'consumir vida': '',
    'viver a vida': 'viver',
    'terminar os dias': 'terminar',
    'cumprir dias': 'cumprir',
    'passar os dias': 'passar o tempo',
    'estar para': '',
    'olhos desfalecem': '',
    'fazer com que os olhos desfaleçam': '',
    'se para cessar': '',
    'no fim': '',
    'perecer ou para completar': 'perecer',
    'falha': '',
    'plotado': '',
    'desperdícios': '',
  },
  'H3680': {
    'envolver-se abertamente': 'envolver-se',
    'evitar que': 'evitar',
    'livrar de': 'livrar',
    'encher as mãos com': 'enche as mãos',
    'estender-se por todo': 'estender-se',
    'para encorpado': '',
    'por consequência': '',
    'encher buracos': 'encher',
  },
  'H5060': {
    'chegar até': 'chegar',
    'estar perto de morrer': 'morrer',
    'aproximar-se da morte': 'aproximar-se',
    'chegar até o céu': '',
    'derrubar até o chão': 'derrubar',
    'ser capaz de pagar': 'pagar',
    'ter recursos para': 'ter recursos',
    'ser elevado à condição de': '',
    'colocar a mão sobre para qualquer finalidade': '',
    'atacar punir': 'atacar',
    'violentamente': '',
    'mentir com uma mulher': '',
    'toque': 'tocar',
    'greve': '',
    'alcance': '',
    'extensão a': '',
  },
  'H5221': {
    'tirar uma vida': 'matar',
    'passar a fio de espada': 'matar',
    'afligir com um mal': 'afligir',
    'coração se encheu de remorso': '',
    'golpear leve ou severamente': 'golpear',
  },
  'H6310A': {'abertura para cabeça': ''},
  'H6366': {'abertura para cabeça': ''},
  'H6485': {
    'fazer chamada': '',
    'lidar com': '',
    'confiar a': 'confiar',
    'entregar aos cuidados': 'entregar',
    'trazer a': '',
    'emitir um decreto': 'decretar',
    'amontoamentos': '',
    'despesas': '',
  },
  'H7489': {
    'ser mau para com': 'ser mau',
    'fazer bom para nada': '',
    'quebrar em pedaços': 'quebrar',
    'pode quebrar o ferro': '',
    'ruim física': '',
    'ferro proveniente do norte': '',
    'pausa': '',
    'fazer uma perversidade': 'cometer perversidade',
    'cometer um crime': 'cometer crime',
  },
  'A7490': {
    'ser mau para com': 'ser mau',
    'fazer bom para nada': '',
    'quebrar em pedaços': 'quebrar',
    'pode quebrar o ferro': '',
    'ruim física': '',
    'ferro proveniente do norte': '',
    'pausa': '',
    'fazer uma perversidade': 'cometer perversidade',
    'cometer um crime': 'cometer crime',
  },
  'H7993': {
    'jogar fora': 'jogar',
    'livrar-se de': 'livrar-se',
    'lançar por terra': 'derrubar',
    'pôr abaixo verdade': '',
    'glória': '',
    'jogar para trás': '',
    'arriscar a vida': 'arriscar-se',
    'expulsar da presença': 'expulsar',
    'dar as costas para': 'dar as costas',
    'para baixo ou para longe': '',
    'fora': '',
    'elenco': '',
    'derrubam': 'derrubar',
  },
  'H8138': {
    'ser de diferentes tipos': 'ser diferente',
    'ser de formatos diferentes': '',
    'poder de salvar muda': '',
    'mudar a expressão': 'mudar de aparência',
    'mudar a aparência': 'mudar de aparência',
    'alterar a fisionomia': 'mudar de aparência',
    'eu não mudo': '',
  },
  'A8133': {
    'ser de diferentes tipos': 'ser diferente',
    'ser de formatos diferentes': '',
    'poder de salvar muda': '',
    'mudar a expressão': 'mudar de aparência',
    'mudar a aparência': 'mudar de aparência',
    'alterar a fisionomia': 'mudar de aparência',
    'eu não mudo': '',
  },
  'G863': {
    'de sair': 'sair',
    'partir de': 'partir',
    'ao divórcio': 'divórcio',
    'perdoar uma dívida': 'perdoar',
    'cancelar uma dívida': 'cancelar',
    'não é isso que quero dizer': '',
    'não é essa a questão': '',
    'em várias aplicações': '',
  },
  'H1121A': {
    'habitantes de': 'habitantes',
    'originais de': 'originais',
    'com a idade de': 'idade',
    'bene': '',
    'porta dos filhos do povo': 'Portão do Povo',
    'morrer pelo filho': '',
    'título de uma canção popular': '',
  },
  'H1121B': {
    'habitantes de': 'habitantes',
    'originais de': 'originais',
    'com a idade de': 'idade',
    'bene': '',
    'porta dos filhos do povo': 'Portão do Povo',
    'morrer pelo filho': '',
    'título de uma canção popular': '',
  },
  'A1123': {
    'habitantes de': 'habitantes',
    'originais de': 'originais',
    'com a idade de': 'idade',
    'bene': '',
    'porta dos filhos do povo': 'Portão do Povo',
    'morrer pelo filho': '',
    'título de uma canção popular': '',
  },
  'H1122': {
    'habitantes de': 'habitantes',
    'originais de': 'originais',
    'com a idade de': 'idade',
    'bene': '',
    'porta dos filhos do povo': 'Portão do Povo',
    'morrer pelo filho': '',
    'título de uma canção popular': '',
  },
  'H4192': {
    'habitantes de': 'habitantes',
    'originais de': 'originais',
    'com a idade de': 'idade',
    'bene': '',
    'porta dos filhos do povo': 'Portão do Povo',
    'morrer pelo filho': '',
    'título de uma canção popular': '',
  },
  'H3499': {
    'bem educada': 'excelente',
    'refinada': 'excelente',
    'em abundância': 'abundantemente',
    'desprender a corda da tenda': 'soltar a corda',
    'desprender a corda do arco': 'soltar o arco',
    'para baixo': '',
    'overhanding': '',
    'também uma corda pequena': '',
  },
  'H3500': {
    'bem educada': 'excelente',
    'refinada': 'excelente',
    'em abundância': 'abundantemente',
    'desprender a corda da tenda': 'soltar a corda',
    'desprender a corda do arco': 'soltar o arco',
    'para baixo': '',
    'overhanding': '',
    'também uma corda pequena': '',
  },
  'H3501': {
    'bem educada': 'excelente',
    'refinada': 'excelente',
    'em abundância': 'abundantemente',
    'desprender a corda da tenda': 'soltar a corda',
    'desprender a corda do arco': 'soltar o arco',
    'para baixo': '',
    'overhanding': '',
    'também uma corda pequena': '',
  },
  'H5703': {
    'ao ponto de morrer': 'até a morte',
    'com alegria': 'alegremente',
    'com ou sem': '',
    'no sentido de adiantamento ou perpetuidade substantivamente como': '',
    'montanhas antigas': '',
  },
  'H5704': {
    'ao ponto de morrer': 'até a morte',
    'com alegria': 'alegremente',
    'com ou sem': '',
    'no sentido de adiantamento ou perpetuidade substantivamente como': '',
    'montanhas antigas': '',
  },
  'A5705': {
    'ao ponto de morrer': 'até a morte',
    'com alegria': 'alegremente',
    'com ou sem': '',
    'no sentido de adiantamento ou perpetuidade substantivamente como': '',
    'montanhas antigas': '',
  },
  'H5706': {
    'ao ponto de morrer': 'até a morte',
    'com alegria': 'alegremente',
    'com ou sem': '',
    'no sentido de adiantamento ou perpetuidade substantivamente como': '',
    'montanhas antigas': '',
  },
  'H7200': {
    'olhar uns para os outros': 'olhar-se mutuamente',
    'encarar um ao outro': 'encarar-se',
    'deixar ver': '',
    'ver a luz': 'viver',
    'ver o sol': 'viver',
    'ver sono': 'dormir',
    'fazer ver o bom': 'prosperar',
    'ou figurativamente em inúmeras aplicações': '',
    'diretas e implícitas': '',
    'transitivas': '',
    'intransitivas e causadoras': '',
  },
  'H7202': {
    'olhar uns para os outros': 'olhar-se mutuamente',
    'encarar um ao outro': 'encarar-se',
    'deixar ver': '',
    'ver a luz': 'viver',
    'ver o sol': 'viver',
    'ver sono': 'dormir',
    'fazer ver o bom': 'prosperar',
    'ou figurativamente em inúmeras aplicações': '',
    'diretas e implícitas': '',
    'transitivas': '',
    'intransitivas e causadoras': '',
  },
  'H7368': {
    'ficar longe': 'estar longe',
    'ir longe': 'afastar-se',
    'mandar para longe': 'afastar',
    'afastar de': 'afastar',
    'pôr longe': 'afastar',
    'estar longe de': 'estar longe',
    'deixar de': 'cessar',
    'afastar-se de': 'afastar-se',
    'tirar as mãos': '',
    'afastar para longe': 'afastar',
    'estender limites': 'ampliar limites',
    'ampliar fronteiras': 'ampliar limites',
    'de lugar ou de relação': '',
  },
  'H7503': {
    'abaixar as asas': 'desanimar',
    'afrouxar o cinto de alguém': 'afrouxar',
    'abate': 'abater',
    'afrouxar em muitas aplicações': 'afrouxar',
    'bacia': '',
  },
  'G1223': {
    'por razões de': 'por causa de',
    'por motivo de': 'por causa de',
    'em todo o': '',
    'alguns anos depois': 'anos depois',
    'alguns dias depois': 'dias depois',
    'por um pouco': 'brevemente',
    'breve': '',
    'curto período de tempo': '',
    'através em aplicações muito amplas': '',
    'locais': '',
    'causais ou ocasionais': '',
  },
  'G4098': {
    'cair antes': 'prostrar-se',
    'prostrar-se antes': 'prostrar-se',
    'experimentar a destruição': '',
    'acontecer a': 'acontecer',
    'cair de': 'cair',
    'para se tornar inadequado': 'tornar-se inadequado',
    'ser cercado por': 'ser cercado',
    'escolher por lote': 'sortear',
    'selecionar pelo lote': 'sortear',
    'honra ou desgraça depende da pessoa a quem se serve': '',
    'ser julgado culpado': 'condenar-se',
  },
  'G4151': {
    'espirito': '',
    'demónio': 'demônio',
    'respiração ou uma brisa': 'respiração',
  },
  'G4383': {
    'estar num lugar': 'estar presente',
    'fazer um julgamento superficial': 'julgar superficialmente',
    'julgar com base na aparência': 'julgar pela aparência',
    'julgar com base na reputação': '',
    'não prestar atenção ao estatuto de uma pessoa': '',
    'aspecto exterior': 'aparência',
    'mostrar favoritismo': 'favorecer',
    'parcialidade': 'parcial',
    'rosto': '',
  },
  'H376': {
    'avançado em anos': 'idoso',
    'pessoa que usa estola sacerdotal': 'sacerdote',
    'pessoa usando avental de linho': 'sacerdote',
    'homem armado de espada': 'guerreiro',
    'em tais casos': '',
    'homem como indivíduo ou homem': 'homem',
    'não expresso em tradução': '',
  },
  'H622': {
    'levantar a parte de trás de': '',
    'portanto': '',
    'remover destruir': 'remover',
    'reunir para qualquer fim': 'reunir',
    'ajuntar e levar': 'ajuntar',
  },
  'H1119': {'eu estou tão': '', 'parte igual': 'igualmente'},
  'H3427': {
    'assentar-se no trono': '',
    'assentar no trono': '',
    'viver em': 'viver',
    'permanecer quieto': 'ficar quieto',
    'para se casar': 'casar-se',
    'sentar-se especificamente como juiz. em emboscada': '',
    'sente-se': '',
    'tenha a sua morada': '',
    'sentado no seu lugar': 'sentado',
  },
  'H7675B': {
    'assentar-se no trono': '',
    'assentar no trono': '',
    'viver em': 'viver',
    'permanecer quieto': 'ficar quieto',
    'para se casar': 'casar-se',
    'sentar-se especificamente como juiz. em emboscada': '',
    'sente-se': '',
    'tenha a sua morada': '',
    'sentado no seu lugar': 'sentado',
  },
  'H5647': {
    'trabalhar terra': '',
    'linho': '',
    'fazer o trabalho': '',
    'desempenhar uma tarefa': 'desempenhar',
    'trabalhar ou servir': 'trabalhar',
    'transformar em': 'transformar',
    'com serviço levítico': '',
    'servir como sujeitos': 'servir',
    'até': '',
  },
  'A5648': {
    'trabalhar terra': '',
    'linho': '',
    'fazer o trabalho': '',
    'desempenhar uma tarefa': 'desempenhar',
    'trabalhar ou servir': 'trabalhar',
    'transformar em': 'transformar',
    'com serviço levítico': '',
    'servir como sujeitos': 'servir',
    'até': '',
  },
  'H6148': {
    'ser fiador de': 'ser fiador',
    'assumir responsabilidade por': 'assumir responsabilidade',
    'garantir a segurança de': 'garantir a segurança',
    'arriscar-se a': 'arriscar-se',
    'fazer no entardecer': 'ao entardecer',
    'fazer de tarde': 'de tarde',
    'para o tráfego': '',
    'dar em penhor': 'penhorar',
    'ir com certeza para': '',
    'assumir o compromisso': 'comprometer-se',
    'troca': '',
    'trança': '',
    'intermix': '',
    'também ou dar para ser segurança': '',
  },
  'H6149': {
    'ser fiador de': 'ser fiador',
    'assumir responsabilidade por': 'assumir responsabilidade',
    'garantir a segurança de': 'garantir a segurança',
    'arriscar-se a': 'arriscar-se',
    'fazer no entardecer': 'ao entardecer',
    'fazer de tarde': 'de tarde',
    'para o tráfego': '',
    'dar em penhor': 'penhorar',
    'ir com certeza para': '',
    'assumir o compromisso': 'comprometer-se',
    'troca': '',
    'trança': '',
    'intermix': '',
    'também ou dar para ser segurança': '',
  },
  'H6150': {
    'ser fiador de': 'ser fiador',
    'assumir responsabilidade por': 'assumir responsabilidade',
    'garantir a segurança de': 'garantir a segurança',
    'arriscar-se a': 'arriscar-se',
    'fazer no entardecer': 'ao entardecer',
    'fazer de tarde': 'de tarde',
    'para o tráfego': '',
    'dar em penhor': 'penhorar',
    'ir com certeza para': '',
    'assumir o compromisso': 'comprometer-se',
    'troca': '',
    'trança': '',
    'intermix': '',
    'também ou dar para ser segurança': '',
  },
  'A6151': {
    'ser fiador de': 'ser fiador',
    'assumir responsabilidade por': 'assumir responsabilidade',
    'garantir a segurança de': 'garantir a segurança',
    'arriscar-se a': 'arriscar-se',
    'fazer no entardecer': 'ao entardecer',
    'fazer de tarde': 'de tarde',
    'para o tráfego': '',
    'dar em penhor': 'penhorar',
    'ir com certeza para': '',
    'assumir o compromisso': 'comprometer-se',
    'troca': '',
    'trança': '',
    'intermix': '',
    'também ou dar para ser segurança': '',
  },
  'H6555': {
    'correr solto': 'espalhar-se',
    'não parar de': '',
    'insistir com': 'insistir',
    'para baixo': '',
    'sobre': '',
    'quebrar em pedaços': 'quebrar',
    'usar violência': 'atacar',
    'irromper em muitas aplicações': '',
    'direta e indireta': '',
    'pausa': '',
    'break open': '',
    'aumento': '',
    'rajada aberta': '',
  },
  'H6942': {
    'fazer consagrado': 'consagrar',
    'mostrar-se santo': 'santificar-se',
    'santificar o nome': 'santificar',
    'guardar a santidade': 'manter a santidade',
    'seja santificado': '',
    'ser': '',
    'pronunciar ou observar como limpo': 'declarar limpo',
    'tabus': '',
  },
  'H7043': {
    'ser tido em nenhuma conta': 'ser desprezado',
    'ser assunto trivial': 'ser trivial',
    'ser': '',
    'fazer leve': 'tornar leve',
    'etc. ou figurativamente fácil': '',
    'sejam rápidos': '',
  },
  'H7337': {
    'aumentar em tamanho': 'aumentar',
    'coração é ampliado': '',
    'conceder alívio nas tribulações': 'aliviar',
    'suavizar aflições': 'aliviar',
    'abrir bem a goela': 'abrir a boca',
    'alargar a goela': 'alargar a boca',
    'alargar os passos': 'alargar o passo',
  },
  'H7462': {
    'alimentar-se de': 'alimentar-se',
    'amigo de honra': 'companheiro',
    'casa de ligação dos pastores': '',
    'cuidar de um rebanho': 'cuidar do rebanho',
    'associar-se com': 'associar-se',
    'regra geral': '',
  },
  'H7465': {
    'alimentar-se de': 'alimentar-se',
    'amigo de honra': 'companheiro',
    'casa de ligação dos pastores': '',
    'cuidar de um rebanho': 'cuidar do rebanho',
    'associar-se com': 'associar-se',
    'regra geral': '',
  },
  'H7473': {
    'alimentar-se de': 'alimentar-se',
    'amigo de honra': 'companheiro',
    'casa de ligação dos pastores': '',
    'cuidar de um rebanho': 'cuidar do rebanho',
    'associar-se com': 'associar-se',
    'regra geral': '',
  },
  'G575': {
    'por um pouco': 'brevemente',
    'não muito': '',
    'por um': '',
    'após o outro': '',
    'de todas as idades passadas': '',
    'desde o início dos tempos': '',
    'em vários sentidos de lugar': '',
    'tempo': '',
  },
  'G906': {
    'causar a colocação': '',
    'sair de carro': '',
    'de depósito': 'em depósito',
    'colocar em um banco': 'depositar',
    'fazer com que decida': 'decidir',
    'usar uma foice': 'ceifar',
    'balançar uma foice': 'balançar a foice',
    'começar a colheita': 'começar a colher',
    'causar divisão': 'causar discórdia',
    'mais ou menos violentas ou intensas': '',
    'lançar em várias aplicações': '',
  },
  'G2476': {
    'aceitar a validade de': 'aceitar',
    'ser': '',
    'manter-se em vigor': 'manter-se',
    'permanecer firmemente': 'permanecer',
    'continuar firmemente': 'continuar',
    'permanecer com um parecer': 'manter opinião',
    'continuar a ser de opinião': 'manter opinião',
    'continuar em seus pontos de vista': '',
  },
  'G3936': {
    'causar a ser': 'fazer existir',
    'fazer com que sirva como': 'servir como',
    'fazer algo ser': '',
    'causar a existência': 'fazer existir',
    'apresentar à': 'apresentar',
    'disponibilização': 'disponibilizar',
    'virar para': 'virar',
    'mostrar que é verdade': '',
    'apresentar evidência da verdade': 'provar',
    'estar em frente a': 'estar em frente',
    'para expor': 'expor',
    'ajuda': 'ajudar',
  },
  'G5590': {
    'ser': '',
    'experimentar a angústia': 'angustiar-se',
    'virar alguém contra': 'alienar',
    'ficar cansado de': 'cansar-se',
    'salvar-se a si mesmo': 'salvar-se',
    'arriscar a vida da pessoa': 'arriscar a vida',
    'ser triste e angustiado': 'entristecer-se',
    'sentir dor e tristeza': 'sentir tristeza',
    'morrer voluntariamente': 'morrer',
    'ou o princípio senciente animal apenas': '',
    'por um lado': '',
    'do g4151': '',
    'assim distinguiu-se': '',
    'até mesmo das plantas: estes termos correspondem': '',
    'h7307 e h2416': '',
    'por outro lado': '',
    'do g2222': '',
    'aos hebraicos h5315': '',
  },
  'G5613': {
    'com base no fato de que': '',
    'para que isso': 'para que',
    'por assim dizer': '',
    'muito em breve': 'em breve',
    'como se segue': '',
    'dessa forma muito utilizado': '',
  },
  'G1096': {
    'vir para ser': 'vir a ser',
    'para se comportar': 'comportar-se',
    'conduta': '',
    'estar num lugar': 'estar presente',
    'tornar-se ou vir a existir': 'vir a existir',
  },
  'H539': {
    'parar quieto': '',
    'pôr fé': '',
    'permanente': 'durar',
    'crônico': 'durar',
    'carregar-se': 'carregar',
    'ser permanente ou quieto': '',
    'ser verdadeiro ou certo': '',
    'tornar firme ou fiel': '',
    'confiar ou crer': 'confiar',
    'acumular ou apoiar': '',
    'adotar como pai ou enfermeiro': '',
  },
  'H540': {
    'parar quieto': '',
    'pôr fé': '',
    'permanente': 'durar',
    'crônico': 'durar',
    'carregar-se': 'carregar',
    'ser permanente ou quieto': '',
    'ser verdadeiro ou certo': '',
    'tornar firme ou fiel': '',
    'confiar ou crer': 'confiar',
    'acumular ou apoiar': '',
    'adotar como pai ou enfermeiro': '',
  },
  'H2505': {
    'receber uma parte': 'receber',
    'destinar a': 'destinar',
    'aporte': '',
    'compartilhamento': 'compartilhar',
    'pilhagem': '',
  },
  'H3051': {
    'dar filhos': 'gerar',
    'vamos! venham! eia': '',
    'entregar nas mãos': 'entregar',
    'dar conta': 'prestar contas',
    'entregar o corpo': 'entregar-se',
    'escolher morrer': '',
    'pôr à disposição': 'disponibilizar',
    'em geral': '',
    'imperativamente vir': '',
  },
  'A3052': {
    'dar filhos': 'gerar',
    'vamos! venham! eia': '',
    'entregar nas mãos': 'entregar',
    'dar conta': 'prestar contas',
    'entregar o corpo': 'entregar-se',
    'escolher morrer': '',
    'pôr à disposição': 'disponibilizar',
    'em geral': '',
    'imperativamente vir': '',
  },
  'H3190': {
    'fazer famoso': 'tornar famoso',
    'fazer melhor': 'melhorar',
    'fazer direito': '',
    'ser fazer bem': '',
    'estar bem para': 'estar bem',
    'bem sucedido': 'bem-sucedido',
    'ir bem com': 'ir bem',
    'som': '',
    'bonito ou figurativamente feliz': 'bonito',
    'fica contente': '',
  },
  'A3191': {
    'fazer famoso': 'tornar famoso',
    'fazer melhor': 'melhorar',
    'fazer direito': '',
    'ser fazer bem': '',
    'estar bem para': 'estar bem',
    'bem sucedido': 'bem-sucedido',
    'ir bem com': 'ir bem',
    'som': '',
    'bonito ou figurativamente feliz': 'bonito',
    'fica contente': '',
  },
  'H5869A': {'prova de inocência': '', 'aim': 'Ai', 'ajin': ''},
  'H5869B': {'prova de inocência': '', 'aim': 'Ai', 'ajin': ''},
  'A5870': {'prova de inocência': '', 'aim': 'Ai', 'ajin': ''},
  'H5871': {'prova de inocência': '', 'aim': 'Ai', 'ajin': ''},
  'H6030': {
    'humilhar-se por jejuar': 'humilhar-se',
    'forçar a ter relação sexual': 'estuprar',
    'manter ocupado': '',
    'por extensão para começar a falar': '',
    'responder a': 'responder',
    'resposta': 'responder',
    'atende a todas as exigências': '',
    'fazer resposta': '',
  },
  'H6031': {
    'humilhar-se por jejuar': 'humilhar-se',
    'forçar a ter relação sexual': 'estuprar',
    'manter ocupado': '',
    'por extensão para começar a falar': '',
    'responder a': 'responder',
    'resposta': 'responder',
    'atende a todas as exigências': '',
    'fazer resposta': '',
  },
  'A6032': {
    'humilhar-se por jejuar': 'humilhar-se',
    'forçar a ter relação sexual': 'estuprar',
    'manter ocupado': '',
    'por extensão para começar a falar': '',
    'responder a': 'responder',
    'resposta': 'responder',
    'atende a todas as exigências': '',
    'fazer resposta': '',
  },
  'H7665A': {
    'levar ao parto': 'parir',
    'levar ao término': '',
    'pôr fim a': 'pôr fim',
    'quebrar o espírito': 'quebrar-se',
    'quebrar o auxílio do pão': '',
    'destruir a força': 'destruir',
    'quebrar o braço': '',
    'negociar em grãos': 'negociar grãos',
  },
  'H7666': {
    'levar ao parto': 'parir',
    'levar ao término': '',
    'pôr fim a': 'pôr fim',
    'quebrar o espírito': 'quebrar-se',
    'quebrar o auxílio do pão': '',
    'destruir a força': 'destruir',
    'quebrar o braço': '',
    'negociar em grãos': 'negociar grãos',
  },
  'H7737': {'local': '', 'rendimento': ''},
  'H7738': {'local': '', 'rendimento': ''},
  'A7739': {'local': '', 'rendimento': ''},
  'G2250': {
    'alguns dias depois': 'dias depois',
    'todo o 24 horas': '',
    'espaço de tempo entre o amanhecer ea escuridão': '',
  },
  'G4160': {
    'ao trabalho': 'trabalhar',
    'à moda': '',
    'fazer ao': '',
    'lidar com': 'lidar',
    'fazer com que as pessoas assumam responsabilidades por uma tarefa':
        'atribuir tarefa',
    'atribuir a uma tarefa': 'atribuir tarefa',
    'causar resultados': '',
    'agir de forma agradável': '',
    'fazer em uma aplicação muito ampla': '',
    'mais ou menos direta': '',
  },
  'G4561': {
    'inconveniência grave': '',
    'como símbolo do que é externo': '',
    'como meio de parentesco': '',
    'natureza humana e paixões': 'natureza humana',
  },
  'G3056': {
    'parece ser': '',
    'para uma mensagem a espalhar rapidamente': '',
    'ser conhecido rapidamente': 'ser conhecido',
    'ser do parecer': 'opinar',
    'manter uma visão': 'opinar',
    'também raciocínio ou motivo': 'raciocínio',
    'expressão divina': 'expressão divina',
  },
  'H410': {'dosagem': ''},
  'H411': {'dosagem': ''},
  'A412': {'dosagem': ''},
  'H415': {'dosagem': ''},
  'H416': {'dosagem': ''},
  'H1167': {
    'equipado com': 'equipado',
    'envolvido em': 'envolvido',
    'portanto': '',
  },
  'H1168': {
    'equipado com': 'equipado',
    'envolvido em': 'envolvido',
    'portanto': '',
  },
  'H1176': {
    'equipado com': 'equipado',
    'envolvido em': 'envolvido',
    'portanto': '',
  },
  'H1180': {
    'equipado com': 'equipado',
    'envolvido em': 'envolvido',
    'portanto': '',
  },
  'H1323': {'filha da árvore': 'ramo', 'bato': 'banho'},
  'H1324': {'filha da árvore': 'ramo', 'bato': 'banho'},
  'A1325': {'filha da árvore': 'ramo', 'bato': 'banho'},
  'H1516': {
    'vale de ben hinom': 'Vale do Filho de Hinom',
    'vale dos artesãos': 'Ge-Harasim',
    'gai': '',
    'mas não um ravina ou inverno-torrent': '',
    'assim': '',
  },
  'H2011': {
    'vale de ben hinom': 'Vale do Filho de Hinom',
    'vale dos artesãos': 'Ge-Harasim',
    'gai': '',
    'mas não um ravina ou inverno-torrent': '',
    'assim': '',
  },
  'H2398A': {
    'trazer culpa sobre si': 'culpar-se',
    'ser declarado culpado': 'considerar culpado',
    'trazer culpa sobre': 'trazer culpa',
    'fazer sacrifício pelo pecado': 'sacrificar pelo pecado',
    'apresentar oferta pelo pecado': 'apresentar oferta',
  },
  'H2803': {
    'pensar a respeito de': 'pensar',
    'solicitar um relatório': 'pedir contas',
    'solicitar prestação de contas': 'pedir contas',
    'estar a ponto de': 'estar prestes a',
    'considerar como': 'considerar',
    'ter em consideração': 'considerar',
    'pensar em': 'pensar',
    'entrar ou interpenetrar': 'entrar',
    'entrada': '',
    'tramar ou conspirar': 'tramar',
    'tecer ou para fabricar': 'tecer',
    'média': '',
    'estima': '',
    'consideração': 'considerar',
    'daí pensar': '',
  },
  'A2804': {
    'pensar a respeito de': 'pensar',
    'solicitar um relatório': 'pedir contas',
    'solicitar prestação de contas': 'pedir contas',
    'estar a ponto de': 'estar prestes a',
    'considerar como': 'considerar',
    'ter em consideração': 'considerar',
    'pensar em': 'pensar',
    'entrar ou interpenetrar': 'entrar',
    'entrada': '',
    'tramar ou conspirar': 'tramar',
    'tecer ou para fabricar': 'tecer',
    'média': '',
    'estima': '',
    'consideração': 'considerar',
    'daí pensar': '',
  },
  'H3220': {
    'mar ou uma grande massa de água': 'grande massa de água',
    'às vezes um grande rio': 'grande rio',
    'bacia artificial': '',
    'localmente': '',
  },
  'H3332': {
    'ser levado pelas águas': '',
    'fazer em fundição': '',
    'dar em': '',
    'afligir alguém': 'afligir',
    'pôr diante de': 'pôr',
    'despejar água em': 'despejar',
    'palavras gentis fluem dos lábios': '',
    'colocar firmemente': 'colocar',
    'derramar para fora': 'derramar',
    'derreter ou fundir como metal': 'fundir',
    'endurecer ou crescer duro': 'endurecer',
    'elenco': '',
  },
  'H3384A': {'ser atingido por flecha': 'ser atingido', 'colocar no lugar': ''},
  'H3384B': {'ser atingido por flecha': 'ser atingido', 'colocar no lugar': ''},
  'H3474': {
    'ir sempre reto em frente': 'ir reto',
    'fazer reto o seu caminho': 'endireitar o caminho',
    'cuidar de seus negócios': 'cuidar dos negócios',
    'olhar sempre em frente': 'olhar em frente',
    'fazer reta': 'endireitar',
    'ser': '',
    'fazer correto': 'corrigir',
    'vá em frente': '',
  },
  'H4513': {
    'reter o fruto do ventre': '',
    'ficar fora dos caminhos': 'afastar-se do caminho',
    'afastar os pés do caminho': '',
    'negar alegria': 'negar',
    'debar com benefício ou prejuízo': '',
    'negar alegria ao coração': 'negar',
  },
  'H4900': {
    'dar as mãos a zombadores': '',
    'arrastar semente': 'semear',
    'para som': '',
    'alegria': '',
    'trilha': '',
  },
  'H5493': {
    'virar-se para': 'virar-se',
    'desviar-se de': 'desviar-se',
    'afastar-se de': 'afastar-se',
    'fazer com que se afaste de': 'afastar',
    'sair de': 'sair',
    'partir de': 'partir',
    'apartar de si': 'apartar',
    'removir-se': 'remover-se',
  },
  'H3249': {
    'virar-se para': 'virar-se',
    'desviar-se de': 'desviar-se',
    'afastar-se de': 'afastar-se',
    'fazer com que se afaste de': 'afastar',
    'sair de': 'sair',
    'partir de': 'partir',
    'apartar de si': 'apartar',
    'removir-se': 'remover-se',
  },
  'A5709': {
    'cheiro pega': '',
    'para o enfeitar': 'enfeitar',
    'trazer um ornamento sobre': '',
    'passar adiante ou continuar': 'continuar',
  },
  'H5710': {
    'cheiro pega': '',
    'para o enfeitar': 'enfeitar',
    'trazer um ornamento sobre': '',
    'passar adiante ou continuar': 'continuar',
  },
  'H6186': {
    'formar-se em posição de combate': 'formar-se para combate',
    'formar em posição de combate': 'formar para combate',
    'dispor em posição de combate': 'dispor para combate',
    'estar armado para a batalha': 'estar armado',
    'pegar em': 'pegar',
    'colocar em ordem': 'ordenar',
    'definir em uma linha': 'definir',
    'imposto': '',
  },
  'H6256': {'hora de': 'hora', 'este tempo ano que vem': 'daqui a um ano'},
  'H7323': {'corredores': '', 'correr por qualquer razão': 'correr'},
  'H8085': {
    'julgar uma causa': 'julgar',
    'ouvir inteligentemente muitas vezes com de atenção': '',
    'obediência': 'obedecer',
    'audição foi concedida à sua voz': '',
    'fora-correntes': '',
  },
  'A8086': {
    'julgar uma causa': 'julgar',
    'ouvir inteligentemente muitas vezes com de atenção': '',
    'obediência': 'obedecer',
    'audição foi concedida à sua voz': '',
  },
  'H8213A': {
    'fazer baixo': 'abaixar',
    'assumir uma posição inferior': 'rebaixar-se',
    'ficar baixinho': 'ficar baixo',
    'deprimir ou afundar esperando': '',
  },
  'H8213B': {
    'fazer baixo': 'abaixar',
    'assumir uma posição inferior': 'rebaixar-se',
    'ficar baixinho': 'ficar baixo',
    'deprimir ou afundar esperando': '',
  },
  'A8214': {
    'fazer baixo': 'abaixar',
    'assumir uma posição inferior': 'rebaixar-se',
    'ficar baixinho': 'ficar baixo',
    'deprimir ou afundar esperando': '',
  },
  'G941': {
    'suportar sob': 'suportar',
    'prever a': '',
    'de dar a conhecer': 'dar a conhecer',
    'levar as marcas de um escravo': 'suportar servidão',
    'experimentar ser escravo de': 'experimentar escravidão',
    'estar preparado para sofrer até mesmo até a morte': '',
    'pegar a cruz da pessoa': 'pegar a cruz',
    'estar grávida de': 'estar grávida',
    'ou figurativamente endurar': '',
  },
  'G2920': {
    'tomar uma decisão legal': 'julgar',
    'chegar a um veredicto': 'chegar a veredito',
    'direito de julgar': 'autoridade para julgar',
    'base para o sentença': '',
    'favor ou contra': 'favor',
    'decisão subjectiva ou objectiva': '',
  },
  'G3173': {'em uma aplicação muito ampla': ''},
  'G4137': {
    'dar o verdadeiro significado a': 'dar o verdadeiro significado',
    'fornecer o real significado de': 'fornecer significado',
    'causar o que acontece': '',
    'fazer com que decida': 'decidir',
    'ser completamente': 'estar cheio',
    'ser inteiramente': 'estar cheio',
    'ser totalmente': 'estar cheio',
    'estar cheio de': 'estar cheio',
    'fazer repleto': 'encher',
    'fornecer ou impregnar': 'fornecer',
    'nível acima': '',
    'influência': '',
  },
  'H1': {
    'lugar de conforto': 'lar',
    'tribo de origem': 'tribo',
    'patrimônio familiar': 'patrimônio',
    'em uma aplicação literal e imediata': '',
    'pai do indivíduo': 'pai',
  },
  'H1431': {
    'falar com arrogância': 'jactar-se',
    'cuidar de': 'cuidar',
    'proclamar a grandeza': 'engrandecer',
    'ser grande em vários sentidos': '',
    'como no corpo': '',
    'mente': '',
    'propriedade ou honra': 'propriedade',
    'também no orgulho': '',
  },
  'H1432': {
    'falar com arrogância': 'jactar-se',
    'cuidar de': 'cuidar',
    'proclamar a grandeza': 'engrandecer',
    'ser grande em vários sentidos': '',
    'como no corpo': '',
    'mente': '',
    'propriedade ou honra': 'propriedade',
    'também no orgulho': '',
  },
  'H1556': {
    'rolar-se contra': 'rolar-se',
    'correr sem parar': 'correr',
    'jogar-se contra': 'atirar-se',
    'ser revolvido em': 'revolver-se',
    'revolver-se em': 'revolver-se',
  },
  'H1870': {
    'caminho de/para': '',
    'direção de': '',
    'curso de vida ou modo de ação': 'modo de ação',
  },
  'H2421': {
    'ganhar vida': 'reviver',
    'salvar sua vida': 'salvar-se',
    'proteger a vida': 'preservar a vida',
    'restaurar vida': 'restaurar',
    'quer': '',
  },
  'H2425': {
    'ganhar vida': 'reviver',
    'salvar sua vida': 'salvar-se',
    'proteger a vida': 'preservar a vida',
    'restaurar vida': 'restaurar',
    'quer': '',
  },
  'H2490': {
    'começar a usufruir': 'usufruir',
    'desgraçar a si mesmo': 'desgraçar-se',
    'desonrar a si mesmo': 'desonrar-se',
    'lugar ou coisa': '',
    'ao furo': '',
    'bem': '',
    'dentro de mim': '',
    'à ferida': '',
    'profanar uma pessoa': 'profanar',
  },
  'H3722': {
    'fazer propiciação': 'propiciar',
    'fazer reparação': 'reparar',
    'conseguir perdão': 'obter perdão',
    'fazer expiação': 'expiar',
    'expiar ou tolerar': 'expiar',
    'aplacar ou cancelar': 'apaziguar',
  },
  'H7126': {
    'segurar junto': 'segurar',
    'ter relações com': 'ter relações',
    'estar para': '',
    'aproximar-se de': 'aproximar-se',
    'volta': '',
    'aproximar-se para qualquer finalidade': 'aproximar-se',
  },
  'A7127': {
    'segurar junto': 'segurar',
    'ter relações com': 'ter relações',
    'estar para': '',
    'aproximar-se de': 'aproximar-se',
    'volta': '',
    'aproximar-se para qualquer finalidade': 'aproximar-se',
  },
  'H7931': {
    'fazer o seu nome habitar': 'habitar',
    'estabelecer seu nome': 'estabelecer nome',
    'permitir ficar': 'permitir',
    'habitar em casas de barro': 'habitar em casas',
  },
  'A7932': {
    'fazer o seu nome habitar': 'habitar',
    'estabelecer seu nome': 'estabelecer nome',
    'permitir ficar': 'permitir',
    'habitar em casas de barro': 'habitar em casas',
  },
  'H7933': {
    'fazer o seu nome habitar': 'habitar',
    'estabelecer seu nome': 'estabelecer nome',
    'permitir ficar': 'permitir',
    'habitar em casas de barro': 'habitar em casas',
  },
  'H3956': {'enseada de água': 'enseada'},
  'H4116': {
    'agir logo': 'apressar-se',
    'agir rapidamente': 'apressar-se',
    'desalentado de coração': 'desalentado',
    'não vingar': '',
    'ser logo': 'acontecer logo',
    'ser líquido ou fluir facilmente': 'fluir facilmente',
  },
  'H4117': {
    'agir logo': 'apressar-se',
    'agir rapidamente': 'apressar-se',
    'desalentado de coração': 'desalentado',
    'não vingar': '',
    'ser logo': 'acontecer logo',
    'ser líquido ou fluir facilmente': 'fluir facilmente',
  },
  'H4118A': {
    'agir logo': 'apressar-se',
    'agir rapidamente': 'apressar-se',
    'desalentado de coração': 'desalentado',
    'não vingar': '',
    'ser logo': 'acontecer logo',
    'ser líquido ou fluir facilmente': 'fluir facilmente',
  },
  'H4118B': {
    'agir logo': 'apressar-se',
    'agir rapidamente': 'apressar-se',
    'desalentado de coração': 'desalentado',
    'não vingar': '',
    'ser logo': 'acontecer logo',
    'ser líquido ou fluir facilmente': 'fluir facilmente',
  },
  'H4421': {
    'tomar posição de combate': 'formar-se para combate',
    'preparar a linha de batalha': 'preparar-se para batalha',
    'noivado': '',
  },
  'H4853': {
    'desejo do coração': 'desejo',
    'ânimo da alma': 'ânimo',
    'carga em volume': 'carga',
    'mental': '',
    'transporte de carga': 'transporte',
    'adoom': '',
  },
  'H4854': {
    'desejo do coração': 'desejo',
    'ânimo da alma': 'ânimo',
    'carga em volume': 'carga',
    'mental': '',
    'transporte de carga': 'transporte',
    'adoom': '',
  },
  'H4941': {
    'mesmo um estilo': 'estilo',
    'veredito pronunciado judicialmente': 'veredito',
    'individual ou coletiva': '',
    'incluir o ato': '',
    'incluir o direito ou privilégio de um participante': '',
  },
  'H5203': {
    'deixar de': 'deixar',
    'parar de': 'parar',
    'para baixo': '',
    'para fora ou sobre inclusive': '',
    'por como se batendo para fora': '',
    'muito menos': '',
    'expandir para dispersar': 'expandir',
    'licença': '',
  },
  'H5336': {
    'continuar com': 'continuar',
    'cuidar de': 'cuidar',
    'encarregar-se de': 'encarregar-se',
    'vigiar a porta dos lábios': 'calar-se',
  },
  'H5341': {
    'continuar com': 'continuar',
    'cuidar de': 'cuidar',
    'encarregar-se de': 'encarregar-se',
    'vigiar a porta dos lábios': 'calar-se',
  },
  'H5612A': {
    'livro da história dos reis da média e da pérsia':
        'Livro da História dos Reis da Média e da Pérsia',
  },
  'H6168': {
    'dar a sua vida': 'dar a vida',
    'derramar sua alma até a morte': '',
    'expor-se à morte': 'expor-se',
    'ser': '',
    'fazer desnuda': 'desnudar',
  },
  'H6845': {
    'ficar de tocaia': '',
    'acumular ou reservar': 'acumular',
    'mentira escondida': 'mentira',
  },
  'H6840': {
    'ficar de tocaia': '',
    'acumular ou reservar': 'acumular',
    'mentira escondida': 'mentira',
  },
  'H6963A': {
    'fazer em voz alta': 'falar alto',
    'falar graciosamente': '',
    'levar a voz': '',
  },
  'H7185': {
    'endurecer a cerviz': 'ser teimoso',
    'não baixar a cabeça': '',
    'fazer não baixar a cabeça': '',
    'endurecer o jugo': 'oprimir',
    'bem': '',
    'duro ou severo': 'duro',
  },
  'H7280': {
    'procurar descanso': 'descansar',
    'achar descanso': 'descansar',
    'jogar violentamente e de repente o mar com ondas': '',
    'pele com furúnculos': '',
  },
  'H7291': {
    'perseguir o vento leste': 'perseguir em vão',
    'pôr para correr': 'fazer fugir',
    'colocar em voo': 'fazer fugir',
    'correr atrás normalmente com intenção hostil': 'perseguir',
    'seguir após': 'seguir',
    'perseguição': 'perseguir',
    'perseguidores': 'perseguidor',
    'cão': '',
    'objetivo de garantir': '',
  },
  'H7646': {
    'deixar cheias': 'encher',
    'fartar-se de': 'fartar-se',
    'ficar farto de': 'ficar farto',
    'fartar de': 'fartar',
    'ser surfeitado com': 'estar farto',
    'preencher à satisfação': 'preencher',
  },
  'H7817': {'arco': '', 'afundar ou deprimir': 'afundar', 'sejam curvados': ''},
  'H8104': {
    'vigiar para não': 'vigiar',
    'estar encarregado de': 'estar encarregado',
    'cuidar de': 'cuidar',
    'esperar por': 'esperar',
    'observar por': 'observar',
    'têm carga de': '',
    'reserva': '',
  },
  'H8551': {
    'passos de alguém conduzem ao sheol': '',
    'colocar a mão': 'apoiar',
    'apoio': 'apoiar',
    'siga de perto': 'seguir de perto',
  },
  'H8610': {
    'ser apanhado nos próprios planos': 'ser apanhado',
    'para sobreposição': '',
    'colocar a mão': 'tocar',
    'usar de forma injustificada': 'usar indevidamente',
  },
  'G165': {
    'sistema mundial': 'mundo',
    'padrões mundiais': '',
    'de todas as idades passadas': '',
    'desde o início dos tempos': '',
    'régua': '',
    'pessoas não religiosas': '',
    'pessoas desta idade': '',
  },
  'G191': {
    'audição{n:001}': '',
    'faculdade de audição': 'audição',
    'ouvir e responder': 'ouvir',
    'prestar atenção e obedecer': 'obedecer',
    'prestar uma audição legal': 'julgar',
    'ser lento para entender': 'tardar a entender',
  },
  'G1391': {
    'poder glorioso': 'glória',
    'poderes surpreendentes': 'poderes surpreendentes',
    'objetiva ou subjetiva': '',
  },
  'G1453': {
    'fazer com que se levante': '',
    'despertar alguém': 'despertar',
    'causar a existência': 'criar',
    'elevar à vida': 'reviver',
    'causar novamente a ser': 'restaurar',
    'do sono': '',
    'do sentar ou mentir': '',
    'da doença': '',
    'da morte': '',
    'da obscuridade': '',
    'da inatividade': '',
    'da inexistência': '',
    'das ruínas': '',
  },
  'G1632': {
    'causar a experiência completa': '',
    'fluir para fora': 'fluir',
    'mergulhar em': 'mergulhar',
    'para a experiência completa': '',
    'para se envolver plenamente': 'envolver-se plenamente',
    'morrer como um sacrifício': 'morrer',
    'derramar adiante': 'derramar',
  },
  'G3326': {
    'no mesmo lado que': 'no mesmo lado',
    'menos íntimo do que g1722 e menos próximo do que g4862': '',
    'ocupar uma posição intermédia entre g575 ou g1537 e g1519 ou g4314': '',
    'modificado variadamente de acordo com o caso companhia genitiva': '',
    'sucessão acusativa com o qual é unido': '',
  },
  'G3708': {
    'para se preocupar com': 'preocupar-se',
    'tomar conhecimento de': 'tomar conhecimento',
    'saber sobre': 'saber',
    'aprender sobre': 'aprender',
    'para ver se algo acontece': '',
    'organizar para que algo aconteça': 'organizar',
    'ouça': '',
    'venha agora': '',
    'por': '',
  },
  'G3844': {
    'no parecer de': '',
    'no sentença de': '',
    'contrário a': 'contrário',
    'em maior grau do que': 'em maior grau',
    'sua família': 'família',
  },
  'G3962': {'enterrar': '', 'próximo ou mais remoto': ''},
  'G4750': {
    'borda de corte': 'borda afiada',
    'de pessoa para pessoa': 'face a face',
    'para não esconder nada de': '',
    'ser completamente aberto com': 'falar abertamente',
    'falar toda a verdade para': 'falar toda a verdade',
    'para o silêncio': 'calar-se',
    'remover qualquer razão para falar': '',
    'evitar danos': 'evitar dano',
    'frente ou a borda': 'frente',
  },
  'G4762': {
    'remover de': 'remover',
    'transformar em': 'transformar',
    'levar de volta para': 'levar de volta',
    'devolver um pagamento': 'devolver',
    'para se afastarem de': '',
    'para se virar para': 'virar-se',
    'vir para aceitar': 'aceitar',
    'voltar para': 'voltar',
    'para se arrepender': 'arrepender-se',
    'mudar os caminhos da pessoa': 'mudar de caminho',
    'sair e ir para': 'ir',
    'mudar para': 'mudar',
    'estabelecer uma relação com': 'relacionar-se',
    'virar ao contrário ou reverter': 'reverter',
  },
  'G5495': {
    'estar no controle de': 'estar no controle',
    'estar no poder de': 'estar no poder',
    'entregar ao controle de': 'entregar ao controle',
    'com a ajuda de': 'com ajuda de',
    'de prender': 'prender',
    'mas ter segundas ideias sobre continuar': '',
  },
  'H6': {
    'vagar sem rumo': 'vagar',
    'dar por perdido': 'desistir',
    'ter um fim': 'findar',
    'destruir uma vida': 'matar',
    'por em perecer': '',
  },
  'A7': {
    'vagar sem rumo': 'vagar',
    'dar por perdido': 'desistir',
    'ter um fim': 'findar',
    'destruir uma vida': 'matar',
    'por em perecer': '',
  },
  'H68': {
    'pedra na qual se tropeça': 'pedra de tropeço',
    'estender o prumo do caos sobre': '',
    'não-disposição': '',
  },
  'A69': {
    'pedra na qual se tropeça': 'pedra de tropeço',
    'estender o prumo do caos sobre': '',
    'não-disposição': '',
  },
  'H748': {
    'tornar mais longo': 'alongar',
    'abrir longos sulcos': 'sulcar',
    'ficar bastante tempo': 'ficar muito tempo',
    'sobreviver por bastante tempo': 'sobreviver muito tempo',
    'ser': '',
    'fazer longo': 'alongar',
  },
  'H1234': {
    'cair aos pedaços': 'cair em pedaços',
    'abrir-se ao meio': 'abrir-se',
    'abrir fissura': 'fender-se',
    'partir em pedaços': 'partir',
    'partir com machado': '',
    'quebrar através': 'quebrar',
    'pegar uma parte para si': 'apropriar-se',
    'sair da casca': 'eclodir',
    'abrir o ovo': 'chocar',
  },
  'H1350A': {
    'comprar sua liberdade': 'comprar a liberdade',
    'ao solo ou profanar': 'profanar',
  },
  'H1351': {
    'comprar sua liberdade': 'comprar a liberdade',
    'ao solo ou profanar': 'profanar',
  },
  'H1361': {
    'fazer estar nas alturas': '',
    'elevar seu coração': 'orgulhar-se',
    'ter coração ousado': '',
    'ter ar de superioridade': '',
    'sede exaltados': '',
  },
  'H1388': {'lugar na palestina': '', 'giba': ''},
  'H1389': {'lugar na palestina': '', 'giba': ''},
  'H1390': {'lugar na palestina': '', 'giba': ''},
  'H1394': {'lugar na palestina': '', 'giba': ''},
  'H1504': {
    'abocanhar e devorar': 'devorar',
    'dividir em duas partes': 'dividir',
    'excluir ou decidir': 'excluir',
  },
  'A1505': {
    'abocanhar e devorar': 'devorar',
    'dividir em duas partes': 'dividir',
    'excluir ou decidir': 'excluir',
  },
  'H1767': {'sábado apósábado': 'sábado após sábado'},
  'H1875': {
    'cuidar de': 'cuidar',
    'perguntar por': 'perguntar',
    'trabalhar por': 'trabalhar',
    'para a adoração': '',
    'procurar ou pedir': 'procurar',
    'procurar com aplicação': 'procurar',
    'buscar a divindade na oração e na adoração': '',
    'pisar ou freqüente': '',
    'cuidado com': 'cuidado',
    'pegada': '',
    'recorrer a': 'recorrer',
    'frequentes': '',
  },
  'H1878': {
    'ficar coberto de gordura': 'engordar',
    'ficar saturado de gordura': 'ficar saturado',
    'tirar as cinzas engorduradas': 'remover cinzas',
    'limpar as cinzas gordas': 'limpar cinzas',
    'find': '',
  },
  'H2266': {
    'discursar contra alguém': 'arengar',
    'juntar forças': 'unir forças',
    'ser juntada': 'juntar-se',
    'amarrar nós mágicos': '',
  },
  'A2370': {
    'ser de costume': 'ser comum',
    'receber um oráculo ou aparição': 'receber oráculo',
    'ter uma visão de': 'ter uma visão',
    'olhar para': 'olhar',
    'ver como um vidente no estado de êxtase': '',
  },
  'H2372': {
    'ser de costume': 'ser comum',
    'receber um oráculo ou aparição': 'receber oráculo',
    'ter uma visão de': 'ter uma visão',
    'olhar para': 'olhar',
    'ver como um vidente no estado de êxtase': '',
  },
  'A2418': {
    'ganhar vida': 'reviver',
    'salvar sua vida': 'salvar-se',
    'proteger a vida': 'preservar a vida',
    'restaurar vida': 'restaurar',
    'quer': '',
  },
  'H2342B': {
    'ter dores do parto': 'ter dores de parto',
    'dar à luz': 'parir',
    'trazer à existência': 'criar',
  },
  'H2498': {
    'passar por': '',
    'renovar forças': 'renovar as forças',
    'brotar outra vez': 'brotar novamente',
    'furar ou mudar': 'furar',
    'vamos lá': '',
    'ultrapassagem': '',
  },
  'A2499': {
    'passar por': '',
    'renovar forças': 'renovar as forças',
    'brotar outra vez': 'brotar novamente',
    'furar ou mudar': 'furar',
    'vamos lá': '',
    'ultrapassagem': '',
  },
  'H2706': {
    'pão diario': 'pão diário',
    'sondagem dos corações': '',
    'portanto': '',
    'trabalho ou uso': 'trabalho',
    'nomeação de tempo': 'nomeação',
  },
  'H2711': {
    'pão diario': 'pão diário',
    'sondagem dos corações': '',
    'portanto': '',
    'trabalho ou uso': 'trabalho',
    'nomeação de tempo': 'nomeação',
  },
  'H2790': {'ser incapaz de ouvir': 'ser surdo', 'para muito menos': ''},
  'H2794': {'ser incapaz de ouvir': 'ser surdo', 'para muito menos': ''},
  'H2856': {
    'impedir de funcionar': 'impedir',
    'guardar na memória': 'guardar',
    'fixar por vedação': 'selar',
  },
  'A2857': {
    'impedir de funcionar': 'impedir',
    'guardar na memória': 'guardar',
    'fixar por vedação': 'selar',
  },
  'H3205A': {
    'ser pai de': 'ser pai',
    'agir como parteira': 'partejar',
    'ajudar a dar à luz': 'ajudar no parto',
  },
  'H3245': {
    'colocar os fundamentos': 'pôr os fundamentos',
    'erguer uma fortaleza': 'fortificar',
    'fazer planos contra': '',
    'sentar-se juntos': 'sentar-se',
  },
  'H3254': {
    'anos são acrescentados': 'acrescentar anos',
    'permitir que viva mais tempo': 'permitir viver mais tempo',
    'acrescentar dias ou anos à vida': 'prolongar a vida',
    'continuar a fazer uma coisa': 'continuar a fazer',
    'adicionar ou aumentar muitas vezes adverbial': 'adicionar muitas vezes',
  },
  'A3255': {
    'anos são acrescentados': 'acrescentar anos',
    'permitir que viva mais tempo': 'permitir viver mais tempo',
    'acrescentar dias ou anos à vida': 'prolongar a vida',
    'continuar a fazer uma coisa': 'continuar a fazer',
    'adicionar ou aumentar muitas vezes adverbial': 'adicionar muitas vezes',
  },
  'H3256': {'estar encarregado de': 'estar encarregado', 'por isso': ''},
  'H3515': {
    'ser difícil de suportar': 'ser difícil',
    'ficar teimoso': 'obstinar-se',
    'em um bom sentido ou em um mau sentido grave': '',
  },
  'H3516': {
    'ser difícil de suportar': 'ser difícil',
    'ficar teimoso': 'obstinar-se',
    'em um bom sentido ou em um mau sentido grave': '',
  },
  'H3651': {
    'com outras partículas': '',
    'tempo e relação': '',
    'colocar em posição vertical': '',
    'pedestal ou estação': 'pedestal',
  },
  'A3652': {
    'com outras partículas': '',
    'tempo e relação': '',
    'colocar em posição vertical': '',
    'pedestal ou estação': 'pedestal',
  },
  'H3653': {
    'com outras partículas': '',
    'tempo e relação': '',
    'colocar em posição vertical': '',
    'pedestal ou estação': 'pedestal',
  },
  'H3654': {
    'com outras partículas': '',
    'tempo e relação': '',
    'colocar em posição vertical': '',
    'pedestal ou estação': 'pedestal',
  },
  'H3772': {
    'cortar em dois': 'cortar ao meio',
    'fazer uma aliança': 'firmar aliança',
    'fazer um tratado': 'firmar tratado',
    'tirar fora': 'tirar',
    'fazer uma aliança ou barganha': 'firmar aliança',
    'ao pacto': '',
    'destruir ou consumir': 'destruir',
    'cortar desligar': '',
    'descer ou desmontar': 'descer',
    'originalmente cortando carne e passando entre as peças': '',
  },
  'H4127': {
    'perder a coragem': 'amedrontar-se',
    'perder ânimo': 'desanimar',
    'desfalecer a alma': 'desfalecer',
    'causa para derreter': 'derreter',
    'fluir para baixo': 'fluir',
  },
  'H4422': {
    'sair de mansinho': 'sair sorrateiramente',
    'salvar a vida': 'salvar-se',
    'produzir jovens': 'parir',
    'libertar ou resgatar': 'libertar',
  },
  'H4639': {'poema ou propriedade': 'propriedade'},
  'H4910': {'dar domínio': 'dominar', 'ter o direito': 'ter direito'},
  'H4911A': {'dar domínio': 'dominar', 'ter o direito': 'ter direito'},
  'H4911B': {'dar domínio': 'dominar', 'ter o direito': 'ter direito'},
  'H4914': {'dar domínio': 'dominar', 'ter o direito': 'ter direito'},
  'H5181': {
    'cravar em': 'cravar',
    'levar para': 'levar',
    'pressionar ou conduzir para baixo': 'pressionar para baixo',
  },
  'A5182': {
    'cravar em': 'cravar',
    'levar para': 'levar',
    'pressionar ou conduzir para baixo': 'pressionar para baixo',
  },
  'H5234': {
    'dar atenção': 'prestar atenção',
    'entregar nas mãos': 'entregar',
    'ser estranho para com': 'ser estranho',
    'olhar atentamente para': 'olhar atentamente',
    'eles não são reconhecidos': '',
  },
  'H5337': {
    'tirar de': 'tirar',
    'arrebatar de': 'arrebatar',
    'salvar a si mesmo': 'salvar-se',
    'conseguir não ser pego': 'escapar',
    'remover de si mesmo': 'remover-se',
    'seja no bom ou no mau sentido': '',
  },
  'A5338': {
    'tirar de': 'tirar',
    'arrebatar de': 'arrebatar',
    'salvar a si mesmo': 'salvar-se',
    'conseguir não ser pego': 'escapar',
    'remover de si mesmo': 'remover-se',
    'seja no bom ou no mau sentido': '',
  },
  'H5362': {
    'terminar uma rodada': 'completar uma volta',
    'completar o turno': 'cumprir o turno',
    'estar em todo': 'estar em toda parte',
    'espalhar-se por': 'espalhar-se',
    'por em bater juntos': '',
    'atacar com mais ou menos violência bater': 'atacar',
    'cercar ou circular': 'cercar',
  },
  'H5381': {
    'chegar a': 'chegar',
    'ter recursos para': 'ter recursos',
    'estender-se até': 'estender-se',
    'mover sua mão': 'mover a mão',
    'tentar dar à luz': '',
    'causa para alcançar': 'derreter',
  },
  'H5564': {
    'confiar em': 'confiar',
    'depender de': 'depender',
    'para se apoiar ou agarrar': 'apoiar-se',
  },
  'H5641': {'escapar de sentir': 'escapar', 'impedir de conhecer': 'impedir'},
  'A5642A': {'escapar de sentir': 'escapar', 'impedir de conhecer': 'impedir'},
  'A5642B': {'escapar de sentir': 'escapar', 'impedir de conhecer': 'impedir'},
  'H5800': {
    'dar vazão': 'desabafar',
    'mudar o semblante': '',
    'esquecer da tristeza': '',
  },
  'H5805': {
    'dar vazão': 'desabafar',
    'mudar o semblante': '',
    'esquecer da tristeza': '',
  },
  'H5956': {
    'ser oculto a': 'ser oculto',
    'não olhar para': 'não olhar',
    'voltar as costas': 'afastar-se',
    'velar à vista': 'velar',
    'nosso segredo': 'segredo',
  },
  'H6565': {'dar em nada': 'frustrar'},
  'H6743': {
    'apossar-se de': 'apossar-se',
    'ser útil para': 'ser útil',
    'ter sucesso': 'prosperar',
    'ter êxito': 'prosperar',
  },
  'A6744': {
    'apossar-se de': 'apossar-se',
    'ser útil para': 'ser útil',
    'ter sucesso': 'prosperar',
    'ter êxito': 'prosperar',
  },
  'H7186': {
    'atribulado de espírito': 'atribulado',
    'de dura cerviz': 'teimoso',
  },
  'H7194': {
    'ser apegado a': 'apegar-se',
    'tramar contra': 'tramar',
    'compacto ou apaixonado': 'compacto',
  },
  'A7308': {
    'por espírito de semelhança': '',
    'mas apenas de um ser racional': '',
    'pela semelhança da respiração': '',
    'expiração sensível': 'expiração',
  },
  'H7592': {
    'fazer um pedido': 'pedir',
    'fazer uma petição': 'pedir',
    'dar o que é pedido': 'atender ao pedido',
    'à procura': 'procurar',
  },
  'A7593': {
    'fazer um pedido': 'pedir',
    'fazer uma petição': 'pedir',
    'dar o que é pedido': 'atender ao pedido',
    'à procura': 'procurar',
  },
  'H7667': {'quebrar o espírito': 'quebrar-se'},
  'H7668': {'quebrar o espírito': 'quebrar-se'},
  'H7669': {'quebrar o espírito': 'quebrar-se'},
  'H8121': {'parapeito de fortificação entalhado': ''},
  'H8552': {'em bom ou mau sentido': ''},
  'G71': {
    'para chumbo': '',
    'de sair': 'sair',
    'ser operacional': '',
    'ouça': '',
    'venha agora': '',
  },
  'G129': {'ao assassinato': '', 'também': ''},
  'G654': {
    'fazer com que se afastem': 'afastar',
    'remover de': 'remover',
    'transformar em': 'transformar',
    'para se afastarem de': '',
    'para se afastar': 'afastar-se',
    'desviar-se ou recuar': 'desviar-se',
  },
  'G746': {
    'limite da sua regra': 'limite',
    'régua': '',
    'lugar': '',
    'tempo': '',
    'chefe em várias aplicações de ordem': '',
  },
  'G991': {
    'para se tornar consciente de': 'tornar-se consciente de',
    'olhar para': 'olhar',
    'ser capaz de ver': 'poder ver',
    'tomar cuidado com': 'tomar cuidado',
    'cuidar de': 'cuidar',
    'para ver se algo acontece': '',
    'organizar para que algo aconteça': 'organizar',
    'fazer um julgamento superficial': 'julgar superficialmente',
    'julgar com base na aparência': 'julgar pela aparência',
    'julgar com base na reputação': '',
    'não prestar atenção ao estatuto de uma pessoa': '',
  },
  'G1849': {'poder de avaliação': 'poder de avaliar', 'direita': ''},
  'G2212': {
    'tentar aprender': 'aprender',
    'tentar descobrir': 'descobrir',
    'pedir com seriedade para': 'pedir com seriedade',
  },
  'G3313': {
    'por um pouco': 'brevemente',
    'não muito': '',
    'em uma aplicação ampla': '',
  },
  'G3398': {
    'quantidade limitada de': 'quantidade limitada',
    'por um pouco': 'brevemente',
    'breve': '',
    'curto período de tempo': '',
    'em um tempo muito curto': '',
    'muito em breve': 'em breve',
    'pequena em tamanho': 'pequeno em tamanho',
    'número ou dignidade': 'número',
  },
  'G3775': {'orelha{n:001}': 'orelha', 'para não esquecer': ''},
  'G3788': {
    'ser capaz de entender': 'compreender',
    'vir a perceber': 'perceber',
    'ter ficado muito sonolento': '',
    'fazer não entender': 'impedir de entender',
    'tornar incapaz de compreender': 'tornar incapaz',
  },
  'G4183': {
    'grande quantidade de': 'grande quantidade',
    'grande número de': 'grande número',
    'como': '',
    'muito ou muitos': 'muito',
    'como ou muitas vezes': 'muito',
  },
  'G4912': {
    'para se aglomerar': 'aglomerar-se',
    'continuar a entregar-se a': 'continuar a entregar-se',
    'continuar a aplicar-se a': 'continuar a aplicar-se',
    'para nos mantermos unidos': 'mantermo-nos unidos',
    'com uma multidão ou cerco ou prender': '',
  },
  'H215': {
    'trazer um sorriso': 'sorrir',
    'mostrar favor': 'sorrir para',
    'pôr fogo em': 'atear fogo',
    'acender um fogo': 'acender fogo',
    'ser': '',
    'fazer luminoso': 'iluminar',
    'causa para brilhar': 'fazer brilhar',
  },
  'H270A': {
    'se apoderar de': 'apoderar-se',
    'tomar conta de': 'tomar conta',
    'agarrar-se a': 'agarrar-se',
    'apegar-se a': 'apegar-se',
    'espadachim habilidoso': 'espadachim',
  },
  'H518': {
    'não ser': '',
    'se primeiro não': 'se não',
    'muito amplamente usado como demonstrativo': '',
    'lo': '',
    'interrogatório': '',
    'também oh isso': '',
    'não': '',
  },
  'H631': {
    'fazer voto': 'jurar',
    'para se juntar à batalha': 'juntar-se à batalha',
    'fazer o ataque': 'atacar',
    'ao jugo ou ao engate': '',
    'fixar em qualquer sentido': 'fixar',
  },
  'H905': {
    'chefe de uma cidade': 'chefe',
    'ramo de árvore': 'ramo',
    'barra de': 'barra',
    'cabo de madeira': 'cabo',
  },
  'H906': {
    'chefe de uma cidade': 'chefe',
    'ramo de árvore': 'ramo',
    'barra de': 'barra',
    'cabo de madeira': 'cabo',
  },
  'H907': {
    'chefe de uma cidade': 'chefe',
    'ramo de árvore': 'ramo',
    'barra de': 'barra',
    'cabo de madeira': 'cabo',
  },
  'H1245': {
    'considerar responsável': 'responsabilizar',
    'chamar a prestar contas': 'chamar a contas',
    'buscar ocasião contra': 'procurar ocasião',
    'em adoração ou oração': '',
    'procurar a segurança': 'procurar segurança',
    'lutar após': 'lutar',
    'pesquisar por qualquer método': 'pesquisar',
  },
  'A1247': {
    'com a idade de': 'idade',
    'por extensão país aberto': '',
    'grãos de qualquer espécie': 'grãos',
  },
  'H1248': {
    'com a idade de': 'idade',
    'por extensão país aberto': '',
    'grãos de qualquer espécie': 'grãos',
  },
  'H1249': {
    'com a idade de': 'idade',
    'por extensão país aberto': '',
    'grãos de qualquer espécie': 'grãos',
  },
  'H1250': {
    'com a idade de': 'idade',
    'por extensão país aberto': '',
    'grãos de qualquer espécie': 'grãos',
  },
  'A1251': {
    'com a idade de': 'idade',
    'por extensão país aberto': '',
    'grãos de qualquer espécie': 'grãos',
  },
  'H1396': {
    'dar força': 'fortalecer',
    'fazer a si mesmo forte': 'fortalecer-se',
  },
  // כרה: idiomatismo dos ouvidos vira o núcleo "ouvir"; a festa já é o
  // sentido "dar uma festa" (os substantivos festa/banquete dos extras
  // duplicam); fragmentos dos extras duplicam cavar/abrir/tramar.
  'A3735': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H3738': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H3738A': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H3738B': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H3739A': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H3739B': {
    'dar ouvidos abertos': 'ouvir',
    'abrir ouvidos': '',
    'oferecer um banquete': '',
    'festa': '',
    'banquete': '',
    'furar ou abrir': '',
    'para furar ou abrir': '',
    'conspirar': '',
  },
  'H8320': {'sorrel': 'castanho-avermelhado'},
  'G967': {'fig-house': 'casa de figos', 'beth-phage': 'Betfagé'},
  'G4519': {'sabaoth (ou seja tsebaoth)': 'dos Exércitos'},

  'H1794': {'quebrantar': 'esmagar'},
  'H1947': {'estultícia': 'tolice'},
  'H1948': {'estultícia': 'tolice'},
  'H2100': {'manar': 'fluir'},
  'H2296': {'cingir os lombos': 'prender a roupa com um cinto'},
  'H2534': {'peçonha': 'veneno'},
  'H2836': {'ligar com um varão': 'unir com uma barra'},
  'H4484': {
    'maneh': 'mina (unidade de peso e valor)',
    'mina': 'mina (unidade de peso e valor)',
  },
  'H4488': {
    'maneh': 'mina (unidade de peso e valor)',
    'mina': 'mina (unidade de peso e valor)',
  },
  'H3639': {'opróbrio': 'humilhação'},
  'H5098': {'bramir': 'rugir'},
  'H5265': {'desarraigar': 'arrancar'},
  'H5342': {'renovo': 'broto'},
  'H5749': {'admoestar': 'advertir'},
  'H6118': {'galardão': 'recompensa'},
  'H6635': {'hoste': 'exército'},
  'H6969': {'prantear': 'lamentar'},
  'H7901': {'jazer': 'estar deitado'},
  'H8591': {'escarnecer': 'zombar'},
  'G173': {'brier': 'espinheiro'},
  'G535': {'completação': 'conclusão'},
  'G892': {'chaff': 'cascas de grãos'},
  'G942': {'brier': 'espinheiro', 'arbusto de brier': 'espinheiro'},
  'G943': {'banho': 'bato', 'ou medida para líquidos': 'bato'},
  'G3031': {'censer': 'incensário'},
  'G4083': {'cubit': 'côvado'},
  'G5146': {'brier': 'cardo'},
  'G4228': {
    'ser muito hospitaleiro com': 'receber com hospitalidade',
    'agir humildemente': '',
    'para se comportar de forma humilde': 'comportar-se humildemente',
    'para virar para': '',
    'sob o controlo total de': 'estar sob o domínio de alguém',
  },
  'G2830': {'loow': ''},
  'G1247': {'esperar menialmente ou como anfitrião': ''},
  'G1350': {'rede de cerco com retenida': 'rede de cerco'},
  'G861': {'existência genitiva': ''},
  'G4729': {'para bainhar de perto': ''},
  'G2511': {'para curar e tornar ritualmente aceitável': ''},
  'G846': {'eu': '', 'você': '', 'nós mesmos': ''},
  'H1384': {'corcunda-backed': 'de costas curvadas'},
  'H5074': {'acenar para e fro': 'ir e vir'},
  'G4315': {'sabbath-eve': 'véspera do sábado'},
  'H8337': {'como ord. sexta': ''},
  'H786': {'are': ''},
  'G4464': {'to': ''},
  'G3938': {'by-road': 'caminho secundário'},
  'H3954': {'after-math': 'segunda colheita'},
  'G34': {'drive': 'manada'},
  'H619': {'espinho-brush': 'arbusto espinhoso'},
  'H5285': {'espinho-brush': 'arbusto espinhoso'},
  'G3835': {'all-working': 'trabalha em tudo'},
  'G3841': {'all-ruling': 'governa tudo'},
  'H3721': {'curvar': '', 'minha alma está inclinada': ''},
  'H5315': {
    'ganância': '',
    'animal de vitalidade': '',
    'criatura respirando': '',
    'acomodado ou': '',
    'substância respiratória ou o ser': '',
  },
  'H3284': {'ganância': ''},
  'H3559': {
    'estar no lugar': '',
    'ficar no lugar': 'permanecer',
    'colocar no lugar': '',
    'aprontar': '',
    'tornar confiante': '',
    'estar compromissado': 'comprometer-se',
    'estar compromissado (a algo ou alguém)': 'comprometer-se',
    'estar pronto (para agir)': 'aprontar-se',
    'fazer durar': '',
    'fazer provisões': 'prover',
    'deixar pronto': '',
    'estar certo': '',
    'com certeza': '',
    'estar seguro': '',
    'dar segurança': 'assegurar',
    'olhar firmemente': '',
    'ter sucesso': '',
    'para ser ereto': 'estar ereto',
    'ser ereto': 'estar ereto',
    'nomear': '',
    'se estabelecer': '',
    'em uma grande variedade de': '',
    'ficar perpendicular': '',
    'tornar certo': '',
    'adequado ou próspero': '',
    'soprar': '',
    'aplicar': '',
    'controlar a vida': '',
    'dirigir os passos': 'dirigir',
    'se literal estabelecer': '',
    'figurativo nomear': '',
    'fixar': '',
    'prosperar': '',
  },
  'G4255': {
    'para determinar com antecedência': 'determinar antes',
    'para decidir com antecedência': 'decidir antes',
  },
  'H254': {'fire-pot': 'braseiro'},
  'H780': {'ararateworld. kgm': 'Ararate'},
  'H4296': {'ninhada ou bier': 'ninhada'},
  'H35': {'baga de alcaparra': 'alcaparra'},
  'H6440': {
    'estar aberto': '',
    'estar a serviço de': '',
    'colocar diante de': '',
    'confundir com': '',
    'ficar com raiva': '',
    'olhar enfurecido': '',
    'deitar-se': '',
    'pão da proposição': '',
    'pão sagrado': '',
    'erguer o olhar sem vergonha': '',
    'fazer cara de coragem': '',
    'parecer corajoso': '',
    'desviar-se de': '',
    'trazer um sorriso': '',
    'de aparência feroz': '',
    'de semblante carregado': '',
    'mudar o semblante': '',
    'esquecer da tristeza': '',
    'rosto duro': '',
    'olhar irado': '',
    'rosto triste': '',
    'mudar a expressão': '',
    'mudar a aparência': '',
    'colocar perante': '',
    'ser parcial': '',
    'mostrar parcialidade': '',
    'buscar a presença': '',
    'olhar firmemente': '',
    'olhar para o alto': '',
    'estar a serviço': '',
    'fazer servir': '',
    'fazer atender': '',
    'pôr a serviço': '',
    'cobrir de vergonha': 'envergonhar',
    'encher de vergonha': '',
    'amontoar vergonha': '',
    'em mente': '',
    'decidir fazer': '',
    'fixar a mente em': '',
    'ser inflexível': 'inflexível',
    'agir com teimosia': '',
    'olhar para ou tratar com graça': '',
    'expulsar da presença': '',
    'ver': '',
    'faces': '',
    'face': '',
    'ficar de cara amarrada': '',
    'fechar a cara': '',
    'transtornar o rosto': '',
    'levantar o rosto': '',
    'desviar o rosto': '',
    'desviar o olhar': '',
    'fazer o rosto brilhar': '',
    'fazer o rosto brilhar sobre': '',
    'alegrar o rosto': '',
    'embelezar o rosto': '',
    'dureza de face': '',
    'cobrir o rosto': '',
    'lançar-se sobre o rosto': '',
    'levantar os olhos': '',
    'voltar o rosto contra': '',
    'esconder o rosto': '',
    'ver a face': '',
    'voltar o rosto': '',
    'virar o rosto de': '',
    'manter o rosto sem expressão': '',
    'triturar o rosto de': '',
    'também como antes': '',
  },
  'H3942': {
    'estar aberto': '',
    'estar a serviço de': '',
    'colocar diante de': '',
    'confundir com': '',
    'ficar com raiva': '',
    'olhar enfurecido': '',
    'deitar-se': '',
    'pão da proposição': '',
    'pão sagrado': '',
    'erguer o olhar sem vergonha': '',
    'fazer cara de coragem': '',
    'parecer corajoso': '',
    'desviar-se de': '',
    'trazer um sorriso': '',
    'de aparência feroz': '',
    'de semblante carregado': '',
    'mudar o semblante': '',
    'esquecer da tristeza': '',
    'rosto duro': '',
    'olhar irado': '',
    'rosto triste': '',
    'mudar a expressão': '',
    'mudar a aparência': '',
    'colocar perante': '',
    'ser parcial': '',
    'mostrar parcialidade': '',
    'buscar a presença': '',
    'olhar firmemente': '',
    'olhar para o alto': '',
    'estar a serviço': '',
    'fazer servir': '',
    'fazer atender': '',
    'pôr a serviço': '',
    'cobrir de vergonha': 'envergonhar',
    'encher de vergonha': '',
    'amontoar vergonha': '',
    'em mente': '',
    'decidir fazer': '',
    'fixar a mente em': '',
    'ser inflexível': 'inflexível',
    'agir com teimosia': '',
    'olhar para ou tratar com graça': '',
    'expulsar da presença': '',
    'anterior': '',
    'ficar de cara amarrada': '',
    'fechar a cara': '',
    'transtornar o rosto': '',
    'levantar o rosto': '',
    'desviar o rosto': '',
    'desviar o olhar': '',
    'fazer o rosto brilhar': '',
    'fazer o rosto brilhar sobre': '',
    'alegrar o rosto': '',
    'embelezar o rosto': '',
    'dureza de face': '',
    'cobrir o rosto': '',
    'lançar-se sobre o rosto': '',
    'levantar os olhos': '',
    'voltar o rosto contra': '',
    'esconder o rosto': '',
    'ver a face': '',
    'voltar o rosto': '',
    'virar o rosto de': '',
    'manter o rosto sem expressão': '',
    'triturar o rosto de': '',
    'também como antes': '',
  },
  'H1848': {'contra o filho de tua mãe tu alegas uma falta': ''},
  'H1984': {
    'para ser claro orig. de som': '',
    'fazer de tolo': 'fazer-se de tolo',
    'para se vangloriar': 'vangloriar-se',
    'para rave': '',
    'ser claro orig. de som': '',
    'por isso': '',
    'fazer um espetáculo': 'fazer espetáculo',
    'mas geralmente de cor': '',
    'também para stultify': '',
    'vangloria-te': '',
  },
  'H370': {'onde? apenas em conexão com prefixo preposicional': ''},
  'H100': {'bumbush': ''},
  'H1035': {'bete-lechem': 'Belém'},
  'H8074': {'devastar ou estopefar': 'devastar'},
  'A5020': {'nebukadnetstsar ou -retsar': 'Nabucodonosor'},
  'H7307': {
    'insubstancialidade': '',
    'por espírito de semelhança': '',
    'mas apenas de um ser racional': '',
    'pela semelhança da respiração': '',
    'expiração sensível': 'expiração',
  },
  'A2298': {'como ordinal': 'sexto'},
  'H6471': {
    'batida de casco': '',
    'passos': '',
    'viga': '',
    'fileira': '',
    'instância': '',
    'esta vez': '',
    'ou figurativamente em várias aplicações': '',
    'figurativamente em várias aplicações': '',
    'como se segue': '',
    'bater': '',
    'traço': '',
    'ocorrência': '',
  },
  'H1121': {'no sentido mais amplo de relação literal e figurativa': ''},
  'H3451': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'A4984': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'H5375': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'A5376': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'H5379': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'H7721': {
    'olhar nos olhos': '',
    'olhar face a face': '',
    'levantar a cabeça': '',
    'levantar o chifre': '',
    'levantar os olhos': '',
    'elevar os olhos': '',
    'levantar as mãos': '',
    'erguer as mãos': '',
    'ficar alto': '',
    'esperar por': 'esperar',
    'depender de': 'depender',
    'sublime': '',
    'encher-se de orgulho': 'orgulhar-se',
    'olhar com desdém': 'desprezar',
    'olhar com desprezo': '',
    'levar carga': 'carregar',
    'tirar a vida': 'matar',
    'passar por': '',
    'casar-se com': 'casar-se',
    'arranjar uma esposa': '',
    'trazer prosperidade': 'prosperar',
    'levantar a mão contra': '',
    'chegar até os céus': 'elevar-se',
    'começar a andar': 'partir',
    'fazer acepção de pessoas': 'ser parcial',
    'mostrar parcialidade': '',
    'olhar para o alto': 'olhar para cima',
    'chorar em alta voz': 'gritar',
    'levantar asas': 'voar',
    'abrir asas': 'voar',
    'mostrar sua grandeza': '',
    'erguer a mão': 'intervir',
    'olhar para ou tratar com graça': '',
    'desolação': '',
  },
  'H7760': {
    'fixar olhos': '',
    'voltar o rosto contra': '',
    'tapar a boca': '',
    'colocar na boca': '',
    'pôr na boca': '',
    'dar ouvidos': '',
    'guardar no coração': '',
    'propor no coração': '',
    'trazer sobre': 'atribuir',
    'atribuir a': 'atribuir',
    'cobrar de': 'cobrar',
    'transformar em': 'transformar',
    'fazer casa': 'edificar',
    'pôr o nome': 'nomear',
    'deixar nome e descendentes': 'perpetuar',
    'dar a paga': 'pagar',
    'colocar perante': 'apresentar',
    'dar nome': 'nomear',
    'dar glória': 'glorificar',
    'melhorar o caminho': 'preparar o caminho',
    'ficar em silêncio': 'calar-se',
    'não falar nada': '',
    'dizer o que falar': 'instruir',
    'dar na mão': 'entregar',
    'dar atenção': 'atentar',
    'preocupar-se com': 'preocupar-se',
    'considerar consigo mesmo': 'ponderar',
    'estabelecer um prazo': 'fixar um prazo',
    'marcar o tempo': 'fixar um prazo',
    'providenciar um lugar': 'providenciar lugar',
    'importar-se com': 'importar-se',
    'pôr a vida em risco': '',
    'decidir fazer': '',
    'fixar a mente em': 'atentar',
    'olhar sobre': '',
    'símbolo de azar': '',
    'carrancudo': '',
  },
  'A7761': {
    'fixar olhos': '',
    'voltar o rosto contra': '',
    'tapar a boca': '',
    'colocar na boca': '',
    'pôr na boca': '',
    'dar ouvidos': '',
    'guardar no coração': '',
    'propor no coração': '',
    'trazer sobre': 'atribuir',
    'atribuir a': 'atribuir',
    'cobrar de': 'cobrar',
    'transformar em': 'transformar',
    'fazer casa': 'edificar',
    'pôr o nome': 'nomear',
    'deixar nome e descendentes': 'perpetuar',
    'dar a paga': 'pagar',
    'colocar perante': 'apresentar',
    'dar nome': 'nomear',
    'dar glória': 'glorificar',
    'melhorar o caminho': 'preparar o caminho',
    'ficar em silêncio': 'calar-se',
    'não falar nada': '',
    'dizer o que falar': 'instruir',
    'dar na mão': 'entregar',
    'dar atenção': 'atentar',
    'preocupar-se com': 'preocupar-se',
    'considerar consigo mesmo': 'ponderar',
    'estabelecer um prazo': 'fixar um prazo',
    'marcar o tempo': 'fixar um prazo',
    'providenciar um lugar': 'providenciar lugar',
    'importar-se com': 'importar-se',
    'pôr a vida em risco': '',
    'decidir fazer': '',
    'fixar a mente em': 'atentar',
    'olhar sobre': '',
    'símbolo de azar': '',
    'carrancudo': '',
  },
  'G2588': {
    'para ser agudamente angustiado': '',
    'para abrir o coração para': '',
    'para encher o coração': '',
    'para ser purificado no coração': '',
    'para partir o coração': '',
    'para tesouro no coração': '',
  },
  'H1961': {
    'estar sobre a cabeça de alguém': '',
    'pôr as mãos': '',
    'olhos e o coração de alguém': '',
    'estar na boca de alguém': '',
    'algo está sobre o coração de alguém': '',
    'coração de alguém está inclinado': '',
    'literalmente: a espada de alguém está sobre seu próximo': '',
  },
  'H5437': {
    'desviar o rosto': '',
    'desviar os olhos de': '',
    'voltar coração para': '',
    'fazer o coração voltar': '',
    'mudar o coração': '',
  },
  'H4142': {
    'desviar o rosto': '',
    'desviar os olhos de': '',
    'voltar coração para': '',
    'fazer o coração voltar': '',
    'mudar o coração': '',
  },
  'H3709': {
    'pôr vida na mão': '',
    'recipiente para incenso': '',
    'bater palmas por raiva': '',
    'ficar por fiador': '',
    'bater mãos em penhor': '',
    'ter as mãos limpas de pecado': '',
    'lavar as mãos em inocência': '',
    'fazer sinal de recusa': '',
    'articulação': '',
    'cavidade': '',
    'estender suas mãos': '',
    'por as mãos': '',
    'da sola': '',
    'plano da mão': '',
    'mão oca ou palma da pata de um animal': '',
    'cabo de um parafuso': '',
  },
  'H3027': {
    'de braços caídos': '',
    'dar as mãos a zombadores': '',
    'dar as mãos': '',
    'bater mãos': '',
    'por as mãos': '',
    'erguer a mão': '',
    'retirar a mão': '',
    'desviar sua mão': '',
    'reter a mão de': '',
    'ter à mão': '',
    'pegar para si': 'apropriar-se',
    'suas forças decaírem': '',
    'não poder se sustentar': '',
    'fechar as mãos': '',
    'abrir a mão': '',
    'tapar a boca com a mão': '',
    'estender a mão': '',
    'levantar a mão': '',
    'estender mão': '',
    'com mão forte': '',
    'agitar a mão': '',
    'voltar a mão contra': '',
    'colocar as mãos': '',
    'estender a mão contra': '',
    'pôr as mãos': '',
    'meter a mão em': '',
    'dar a mão': '',
    'mão a aberta indicando poder': '',
    'à mão': '',
  },
  'G1909': {
    'ao grau que': '',
    'com base em': '',
    'para efeitos de': '',
    'por razões de': '',
    'muito em breve': '',
    'por algum tempo': '',
    'muito tempo': '',
    'sobre a cabeça de alguém': '',
    'para ser autoridade a respeito da lei de moisés': '',
    'por um longo tempo': '',
    'durante um período de tempo considerável': '',
    'de repouso em': '',
    'de repouso (com o caso dativo) em': '',
    'de direção para': '',
    'de direção (com o caso acusativo) para': '',
  },
  'G1519': {
    'ao grau que': '',
    'de local': '',
    'também em frases adverbiais': '',
    'finalidade resultado': '',
  },
  'H884': {'cerveja-sheba': 'Berseba'},
  'H1339': {'bath-sheba': 'Bate-Seba'},
  'G720': {'ser falso para si mesmo': ''},
  'G5286': {'escabelo de pé': 'apoio para os pés'},
  'H3596': {'knave': 'avaro'},
  'H4106': {'prompt': 'hábil'},
  'G735': {'prompt': 'pronto'},
  'H3839': {'choplar': 'estoraque'},
  'H6155': {'choplar': 'salgueiro'},
  'H7272': {'seguir': ''},
};

const _reviewedCompoundGlosses = {
  'G128': {'um Æthiopian (como um blackamoor)': 'etíope'},
  'G736': {
    'algo pendurado), ou seja, (especialmente) a vela superior (ou foresail ou jib) de um navio':
        'vela de proa',
  },
  'G1096': {
    'fazer ser ("gen"-erate), ou seja (reflexivamente) tornar-se (vir a ser), usado com grande latitude (literal, figurativa, intensiva, etc.)':
        'tornar-se ou vir a existir',
  },
  'G2431': {
    'propícia ou alegre ("hilarious"), ou seja, pronta ou disposta':
        'alegre ou disposto',
  },
  'G2897': {
    'corretamente, uma dor de cabeça (como uma convulsão de dor) da embriaguez, isto é (por implicação) um debauch (por analogia, um glut)':
        'embriaguez ou excesso na bebida',
  },
  'G3180': {'viajando, ou seja, travesty (trackery)': 'artimanha ou engano'},
  'G3464': {
    '"mirro", ou seja, (por implicação) óleo perfumado':
        'mirra ou óleo perfumado',
  },
  'G4543': {
    'Samo-thrace (Samos da Trácia), uma ilha no Mediterrâneo':
        'Samotrácia (ilha no mar Egeu)',
  },
  'G5157': {
    'uma volta ("trope"), ou seja, a revolução (figurativamente, variação)':
        'volta ou mudança',
  },
  'H3925': {
    'corretamente, para goad, ou seja (por implicação) para ensinar '
            '(a vara sendo um incentivo oriental)':
        'estimular ou ensinar',
  },
  'H8159': {
    'por implicação, para inspecionar, considerar, compassivo, ser '
            'não-plussed (como olhando ao redor em espanto) ou desnorteado':
        'examinar, considerar, compadecer-se ou ficar perplexo',
  },
  'H254': {'uma placa de incandescência ou chafing': 'recipiente para brasas'},
  'H3886': {
    'a gulp': 'engolir de uma vez',
    'figurativamente, para ser erupção cutânea': 'agir de forma precipitada',
  },
  'H5062': {
    'para empurrar, gore, derrota, stub (o dedo do pé), infligir (uma doença)':
        'empurrar ou golpear',
  },
  'H7087': {
    'encolher, ou seja, engrossar (como vinho não racked, leite coalhado, céu nublado, água congelada)':
        'encolher ou engrossar conforme o contexto',
  },

  'G5146': {
    'corretamente, um pé-de-cabra (obstrução de três pontas na guerra), '
            'ou seja (por analogia) uma planta espinhosa (caltrop)':
        'cardo',
  },

  // Corrupted EU-regulation text repeated in six Greek entries.
  'G2192': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
  'G2233': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
  'G2919': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
  'G3049': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
  'G3056': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
  'G5426': {
    'a) A Comissão pode decidir, em conformidade com o artigo 4.o, n.o 1, do Regulamento (CE) n.o 1807/2006, se as medidas de auxílio previstas no presente regulamento são conformes com o disposto no artigo 1.o, n.o 1, do Regulamento (CE) n.o 659/1999.':
        '',
  },
};

final _englishGlossPattern = RegExp(
  r'(?<![\p{L}\p{N}_])(?:' +
      (_englishGlossVocabulary.keys.toList()
            ..sort((a, b) => b.length.compareTo(a.length)))
          .map(RegExp.escape)
          .join('|') +
      r')(?![\p{L}\p{N}_])',
  caseSensitive: false,
  unicode: true,
);

final _currentGlossPattern = RegExp(
  r'(?<![\p{L}\p{N}_])(?:' +
      (_currentGlossVocabulary.keys.toList()
            ..sort((a, b) => b.length.compareTo(a.length)))
          .map(RegExp.escape)
          .join('|') +
      r')(?![\p{L}\p{N}_])',
  caseSensitive: false,
  unicode: true,
);

final _properNamePattern = RegExp(
  r'(?<![\p{L}\p{N}_])(?:' +
      (_properNameGlossVocabulary.keys.toList()
            ..sort((a, b) => b.length.compareTo(a.length)))
          .map(RegExp.escape)
          .join('|') +
      r')(?![\p{L}\p{N}_])',
  caseSensitive: false,
  unicode: true,
);

List<String> _cleanedParts(
  Iterable<String> glosses,
  String code,
  Set<String> seen,
) {
  final reviewed = _reviewedGlosses[code];
  final parts = <String>[];
  for (final gloss in glosses) {
    final phrase = _reviewedCompoundGlosses[code]?[gloss.trim()] ?? gloss;
    for (final part in phrase.split(_glossSeparator)) {
      final text = _normalizeGloss(part);
      final key = text.toLowerCase();
      if (key.isNotEmpty && !_excludedSummaryGlosses.contains(key)) {
        final reviewedText = reviewed?[key] ?? _modernGlossVocabulary[key];
        final plain =
            reviewedText ??
            text.replaceAllMapped(
              _englishGlossPattern,
              (match) => _englishGlossVocabulary[match[0]!.toLowerCase()]!,
            );
        final current = plain.replaceAllMapped(
          _currentGlossPattern,
          (match) => _currentGlossVocabulary[match[0]!.toLowerCase()]!,
        );
        final named = current.replaceAllMapped(
          _properNamePattern,
          (match) => _properNameGlossVocabulary[match[0]!.toLowerCase()]!,
        );
        final normalized = _normalizeGloss(named);
        var cleaned = _withoutExplanations(normalized);
        final reviewedCleaned = reviewed?[cleaned.toLowerCase()];
        if (reviewedCleaned == '') continue;
        if (reviewedCleaned != null && reviewedCleaned.isNotEmpty) {
          cleaned = reviewedCleaned;
        }
        final modernCleaned = _modernGlossVocabulary[cleaned.toLowerCase()];
        if (modernCleaned == '') continue;
        if (modernCleaned != null && modernCleaned.isNotEmpty) {
          cleaned = modernCleaned;
        }
        final plainKey = cleaned.toLowerCase();
        if (plainKey.isEmpty || _excludedSummaryGlosses.contains(plainKey)) {
          continue;
        }
        if (seen.add(plainKey)) parts.add(cleaned);
      }
    }
  }
  return parts;
}

String lexicalMeaning(Iterable<String> glosses, {String strong = ''}) =>
    _cleanedParts(glosses, strongKey(strong), <String>{}).join(', ');

/// Groups cleaned glosses by sense: dictionary senses first, in order,
/// then any remaining glosses as a final group. Words already shown in
/// an earlier sense are not repeated.
List<List<String>> lexicalSenseGroups(
  List<Iterable<String>> senseGlosses,
  Iterable<String> extraGlosses, {
  String strong = '',
}) {
  final code = strongKey(strong);
  final seen = <String>{};
  final groups = <List<String>>[];
  for (final senses in senseGlosses) {
    final parts = _homogenizeVerbGlosses(
      _withoutContainedParaphrases(_cleanedParts(senses, code, seen)),
    );
    if (parts.isNotEmpty) groups.add(_byUsability(parts));
  }
  final extra = _homogenizeVerbGlosses(
    _withoutContainedParaphrases(_cleanedParts(extraGlosses, code, seen)),
  );
  if (extra.isNotEmpty) groups.add(_byUsability(extra));
  return groups;
}

/// [lexicalSenseGroups] rendered as text: numbered senses separated by
/// semicolons when there is more than one meaning.
String lexicalMeaningGrouped(
  List<Iterable<String>> senseGlosses,
  Iterable<String> extraGlosses, {
  String strong = '',
}) {
  final groups = lexicalSenseGroups(senseGlosses, extraGlosses, strong: strong);
  if (groups.length <= 1) {
    return groups.isEmpty ? '' : groups.first.join(', ');
  }
  return [
    for (var i = 0; i < groups.length; i++) '${i + 1}) ${groups[i].join(', ')}',
  ].join('; ');
}

List<String> _byUsability(List<String> parts) {
  final indexed = [for (var i = 0; i < parts.length; i++) (i, parts[i])];
  indexed.sort((a, b) {
    final byRank = _glossRank(a.$2).compareTo(_glossRank(b.$2));
    return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
  });
  return [for (final entry in indexed) entry.$2];
}

int _glossRank(String gloss) {
  final match = RegExp(r'[^\W\d_]+', unicode: true).firstMatch(gloss);
  return match == null
      ? 1 << 30
      : (_glossTokenRank[match[0]!.toLowerCase()] ?? 1 << 30);
}

/// Within one sense, repeated paraphrases of the same gloss are dropped:
/// a gloss that merely extends another ("para se comportar corretamente"
/// next to "para se comportar"), or one with the same content words in
/// another arrangement (reflexive, leading "para", word order).
List<String> _withoutContainedParaphrases(List<String> parts) {
  const stopwords = {
    'a',
    'ao',
    'à',
    'aos',
    'às',
    'as',
    'com',
    'da',
    'das',
    'de',
    'do',
    'dos',
    'e',
    'em',
    'na',
    'no',
    'o',
    'os',
    'ou',
    'para',
    'pela',
    'pelo',
    'por',
    'que',
    'se',
    'seu',
    'sua',
    'seus',
    'suas',
    'um',
    'uma',
    'uns',
    'umas',
  };
  String paraphraseKey(String part) {
    final tokens =
        part
            .toLowerCase()
            .split(RegExp(r'[^\p{L}]+', unicode: true))
            .where((t) => t.isNotEmpty && !stopwords.contains(t))
            .toSet()
            .toList()
          ..sort();
    return tokens.join(' ');
  }

  final lowered = [for (final part in parts) part.toLowerCase()];
  final tokenSets = [
    for (final part in parts)
      part
          .toLowerCase()
          .split(RegExp(r'[^\p{L}]+', unicode: true))
          .where((t) => t.isNotEmpty && !stopwords.contains(t))
          .toSet(),
  ];
  final survivors = [
    for (var i = 0; i < parts.length; i++)
      if (!lowered.asMap().entries.any(
        (e) =>
            e.key != i &&
            ((lowered[e.key].length < lowered[i].length &&
                    (lowered[i].startsWith('${lowered[e.key]} ') ||
                        lowered[i].endsWith(' ${lowered[e.key]}') ||
                        lowered[i].contains(' ${lowered[e.key]} '))) ||
                (tokenSets[e.key].isNotEmpty &&
                    tokenSets[e.key].length < tokenSets[i].length &&
                    tokenSets[i].length - tokenSets[e.key].length <= 2 &&
                    tokenSets[i].containsAll(tokenSets[e.key]))),
      ))
        i,
  ];
  final byKey = <String, int>{};
  for (final i in survivors) {
    final key = paraphraseKey(parts[i]);
    if (key.isEmpty) continue;
    final previous = byKey[key];
    if (previous == null || parts[i].length < parts[previous].length) {
      byKey[key] = i;
    }
  }
  final keep = byKey.values.toSet();
  return [
    for (var i = 0; i < parts.length; i++)
      if (survivors.contains(i) &&
          (paraphraseKey(parts[i]).isEmpty || keep.contains(i)))
        parts[i],
  ];
}

/// Uniformiza grupos com verbos: um particípio solto ("cortado" ao lado
/// de "cortar", "destruído" ao lado de "morrer") é adjetivo deslocado no
/// meio de verbos. Quando a raiz do particípio já aparece como verbo no
/// grupo, ele é duplicata e sai; senão, vira o infinitivo correspondente
/// ("destruído" -> "destruir"). Grupos sem verbo ficam intactos, assim
/// como substantivos derivados em -ado/-ida ("vida", "entrada").
List<String> _homogenizeVerbGlosses(List<String> parts) {
  if (parts.isEmpty) return parts;
  String fold(String s) => s
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('à', 'a')
      .replaceAll('â', 'a')
      .replaceAll('ã', 'a')
      .replaceAll('é', 'e')
      .replaceAll('ê', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ô', 'o')
      .replaceAll('õ', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ç', 'c');

  const verbStarts = {
    'estar',
    'ser',
    'ficar',
    'tornar',
    'fazer',
    'para',
    'ir',
    'vir',
    'ter',
    'dar',
    'por',
    'pôr',
    'haver',
    'deixar',
    'mostrar',
    'colocar',
    'voltar',
    'chegar',
    'passar',
    'entrar',
    'sair',
    'levantar',
    'erguer',
    'tomar',
    'pegar',
    'levar',
    'trazer',
    'enviar',
    'mandar',
    'conceder',
    'permitir',
    'impedir',
    'procurar',
    'buscar',
    'receber',
    'conhecer',
    'saber',
    'querer',
    'poder',
    'dever',
    'começar',
    'continuar',
    'terminar',
    'acabar',
    'permanecer',
  };
  const infinitiveNouns = {'lugar', 'altar', 'mar', 'lar', 'par'};
  final verbStems = <String>{};
  var hasVerb = false;
  for (final part in parts) {
    final tokens = fold(part).split(RegExp(r'[^\p{L}]+', unicode: true));
    if (tokens.isNotEmpty && verbStarts.contains(tokens.first)) {
      hasVerb = true;
    }
    for (final token in tokens) {
      var t = token;
      if (t.endsWith('se') && t.length > 4) t = t.substring(0, t.length - 2);
      if (t.length >= 5 &&
          (t.endsWith('ar') || t.endsWith('er') || t.endsWith('ir')) &&
          !infinitiveNouns.contains(t)) {
        hasVerb = true;
        verbStems.add(t.substring(0, t.length - 2));
      }
    }
  }
  if (!hasVerb) return parts;

  const participleNouns = {
    'vida',
    'partida',
    'entrada',
    'chamada',
    'medida',
    'duvida',
    'significado',
    'pedido',
    'ferida',
    'pegada',
    'picada',
    'ninhada',
    'telhado',
    'marido',
    'vinda',
    'descida',
    'subida',
    'saida',
    'cuidado',
    'estado',
    'mercado',
    'legado',
    'pecado',
    'cercado',
    'soldado',
    'noivado',
    'sentido',
    'partido',
    'ouvido',
    'vestido',
    'comprido',
    'ida',
    'rapido',
    'palido',
    'palida',
    'liquido',
    'liquida',
    'agrado',
    'estupido',
    'estupida',
    'enseada',
    'decada',
    'fetido',
    'fetida',
    'sortido',
    'camada',
    'bebado',
    'apostolado',
    'consumado',
    'descuido',
    'magistrado',
    'deputado',
    'palicada',
    'querido',
    'bebida',
    'tecido',
    'quadrado',
    'quadrada',
    'variegado',
    'plotado',
    'alvorada',
    'caminhada',
    'morada',
    'chegada',
    'emboscada',
    'tomada',
    'retirada',
    'balaustrada',
    'advogado',
    'convidado',
    'cruzado',
    'gravido',
    'gravida',
    'timido',
    'timida',
    'translucido',
    'translucida',
    'flacido',
    'flacida',
    'dolorido',
    'dolorida',
  };
  final participle = RegExp(r'^(.+?)(ado|ada|ido|ida)$');
  final existing = {for (final p in parts) p.toLowerCase()};
  // Idiomatismos literais com ouvidos/orelhas ("dar ouvidos abertos",
  // "abrir ouvidos", "ter comichão nas orelhas"): a frase literal não é
  // o significado; o núcleo é o ato de ouvir. Com outros termos no grupo
  // a frase sai; sozinha no grupo, vira "ouvir".
  bool isEarIdiom(String p) {
    final f = fold(p);
    if (!f.contains('ouvido') && !f.contains('orelha')) return false;
    final toks = f
        .split(RegExp(r'[^\p{L}]+', unicode: true))
        .where((t) => t.isNotEmpty)
        .toList();
    if (toks.isEmpty) return false;
    bool infinitiveToken(String t) =>
        t.length >= 4 &&
        (t.endsWith('ar') || t.endsWith('er') || t.endsWith('ir')) &&
        !infinitiveNouns.contains(t);
    if (verbStarts.contains(toks.first)) return true;
    if (toks.first == 'para' && toks.length > 1 && infinitiveToken(toks[1])) {
      return true;
    }
    return toks.length > 1 && infinitiveToken(toks.first);
  }

  // Idiomatismos literais com olhos/boca/coração ("fechar os olhos",
  // "guardar no coração", "ter o coração endurecido"): como os ouvidos,
  // a frase literal não é o significado. Com outros termos no grupo,
  // sai; sozinha, reduz ao núcleo verbal (sem a cauda com o corpo, ou
  // pelo particípio quando o início é auxiliar: ter/endurecido ->
  // endurecer). Substantivos e compostos ("coração de pedra",
  // "pingente de orelha") não são frases verbais e ficam intactos.
  const bodyTokens = {
    'olho',
    'olhos',
    'boca',
    'coracao',
    'coracoes',
    'cara',
    'rosto',
    'face',
    'faces',
  };
  bool isBodyIdiom(String p) {
    final toks = fold(p)
        .split(RegExp(r'[^\p{L}]+', unicode: true))
        .where((t) => t.isNotEmpty)
        .toList();
    if (toks.length < 2) return false;
    if (!toks.any(bodyTokens.contains)) return false;
    bool infinitiveToken(String t) =>
        t.length >= 4 &&
        (t.endsWith('ar') || t.endsWith('er') || t.endsWith('ir')) &&
        !infinitiveNouns.contains(t);
    if (verbStarts.contains(toks.first)) return true;
    if (toks.first == 'para' && toks.length > 1 && infinitiveToken(toks[1])) {
      return true;
    }
    return infinitiveToken(toks.first);
  }

  String reduceBodyIdiom(String p) {
    final origWords = p.trim().split(RegExp(r'\s+'));
    final foldedWords = [
      for (final w in origWords)
        fold(w).replaceAll(RegExp(r'^[^\p{L}]+|[^\p{L}]+$', unicode: true), ''),
    ];
    final bodyIdx = foldedWords.indexWhere(bodyTokens.contains);
    if (bodyIdx < 0) return p;
    if (foldedWords.first == 'ficar') return p;
    const auxFirst = {'ter', 'ser', 'estar', 'fazer'};
    if (auxFirst.contains(foldedWords.first)) {
      for (final fw in foldedWords.sublist(bodyIdx + 1)) {
        final conv = _irregularParticiples[fw];
        if (conv != null) return conv;
        final m = RegExp(r'^(.+?)(ado|ada|ido|ida)$').firstMatch(fw);
        if (m != null && m.group(1)!.length >= 3) {
          return m.group(2) == 'ado' || m.group(2) == 'ada'
              ? '${m.group(1)}ar'
              : '${m.group(1)}ir';
        }
      }
    }
    const tailStop = {
      'o',
      'a',
      'os',
      'as',
      'um',
      'uma',
      'uns',
      'umas',
      'no',
      'na',
      'nos',
      'nas',
      'de',
      'do',
      'da',
      'dos',
      'das',
      'em',
      'ao',
      'aos',
      'à',
      'com',
      'por',
      'para',
      'seu',
      'sua',
      'seus',
      'suas',
      'que',
      'sobre',
    };
    var end = bodyIdx;
    while (end > 0 && tailStop.contains(foldedWords[end - 1])) {
      end--;
    }
    if (end <= 0) return p;
    final reduced = origWords.sublist(0, end).join(' ');
    if (auxFirst.contains(fold(reduced).trim())) return p;
    return reduced;
  }

  final hasNonEar = parts.any((p) => !isEarIdiom(p));
  final hasNonBody = parts.any((p) => !isBodyIdiom(p));
  var earConverted = false;
  final result = <String>[];
  for (final part in parts) {
    final trimmed = part.trim();
    if (isEarIdiom(part)) {
      if (!hasNonEar && !earConverted && !existing.contains('ouvir')) {
        result.add('ouvir');
      }
      earConverted = true;
      continue;
    }
    if (isBodyIdiom(part)) {
      if (hasNonBody) continue;
      final reduced = reduceBodyIdiom(part);
      final key = reduced.toLowerCase();
      if (key != part.toLowerCase() && existing.contains(key)) continue;
      existing.add(key);
      result.add(reduced);
      continue;
    }
    if (trimmed.contains(' ') || trimmed.contains('-')) {
      result.add(part);
      continue;
    }
    final folded = fold(trimmed);
    final match = participle.firstMatch(folded);
    if (match == null) {
      // Adjetivo derivado da raiz de um verbo do grupo ("duradouro" ao
      // lado de "durar") ou advérbio meta ("especificamente") em grupo
      // verbal: duplicata/ruído, sai. Sem verbo no grupo, ficam intactos.
      const metaAdverbs = {
        'especificamente',
        'consequentemente',
        'causalmente',
        'intensamente',
        'intensivamente',
        'fisicamente',
        'respectivamente',
        'simbolicamente',
        'interiormente',
        'transitoriamente',
      };
      final derivedAdjective = RegExp(
        r'(oso|osa|ouro|oura|avel|ivel|ente|ante|iva|ivo)$',
      ).hasMatch(folded);
      final sharesVerbRoot =
          derivedAdjective &&
          verbStems.any(
            (verbStem) => verbStem.length >= 3 && folded.startsWith(verbStem),
          );
      if (sharesVerbRoot ||
          (verbStems.isNotEmpty && metaAdverbs.contains(folded))) {
        continue;
      }
      result.add(part);
      continue;
    }
    if (participleNouns.contains(folded)) {
      result.add(part);
      continue;
    }
    final stem = match.group(1)!;
    final suffix = match.group(2)!;
    if (stem.length < 3 && !_irregularParticiples.containsKey(folded)) {
      result.add(part);
      continue;
    }
    var duplicate = false;
    for (final verbStem in verbStems) {
      if (verbStem.length < 3 || stem.length < 3) continue;
      if (stem == verbStem ||
          stem.startsWith(verbStem) ||
          verbStem.startsWith(stem)) {
        duplicate = true;
        break;
      }
    }
    if (duplicate) continue;
    final converted =
        _irregularParticiples[folded] ??
        (suffix == 'ado' || suffix == 'ada' ? '${stem}ar' : '${stem}ir');
    if (existing.contains(converted)) continue;
    existing.add(converted);
    result.add(converted);
  }
  return result;
}

String _normalizeGloss(String gloss) => gloss
    .trim()
    .replaceFirst(RegExp(r'^[-–—•]\s+'), '')
    .replaceAll(RegExp(r'/[ao]\b'), '')
    .replaceFirst(_leadingArticle, '')
    .replaceFirst(_glossEnd, '')
    .replaceFirst(RegExp(r'^[\u0022\u0027\u201C\u201D\u2018\u2019]+'), '')
    .replaceFirst(RegExp(r'[\u0022\u0027\u201C\u201D\u2018\u2019]+$'), '')
    .trim()
    .replaceAll(_glossWhitespace, ' ');

String _foldAccents(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('à', 'a')
    .replaceAll('â', 'a')
    .replaceAll('ã', 'a')
    .replaceAll('é', 'e')
    .replaceAll('ê', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ô', 'o')
    .replaceAll('õ', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

const _irregularParticiples = {
  'perdido': 'perder-se',
  'escondido': 'esconder-se',
  'escolhido': 'escolher',
  'conhecido': 'conhecer',
  'desconhecido': 'desconhecer',
  'aprendido': 'aprender',
  'defendido': 'defender',
  'vendido': 'vender',
  'respondido': 'responder',
  'pretendido': 'pretender',
  'compreendido': 'compreender',
  'entendido': 'entender',
  'ofendido': 'ofender',
  'protegido': 'proteger',
  'convencido': 'convencer',
  'submetido': 'submeter',
  'contido': 'conter',
  'sucedido': 'suceder',
  'arruinado': 'arruinar-se',
  'deslocado': 'deslocar-se',
  'estabelecido': 'estabelecer',
  'irado': 'irar-se',
  'entristecido': 'entristecer',
  'empobrecido': 'empobrecer',
  'oferecido': 'oferecer',
  'estendido': 'estender',
  'enfraquecido': 'enfraquecer',
  'atrevido': 'atrever-se',
  'obedecido': 'obedecer',
  'rompido': 'romper',
  'recolhido': 'recolher',
  'controvertido': 'controverter',
  'encolhido': 'encolher',
  'entretecido': 'entretecer',
  'abatido': 'abater',
  'pervertido': 'perverter',
  'obstinado': 'obstinar-se',
  'endurecido': 'endurecer',
  'fortalecido': 'fortalecer',
  'envelhecido': 'envelhecer',
  'enriquecido': 'enriquecer',
  'esclarecido': 'esclarecer',
  'aquecido': 'aquecer',
  'aparecido': 'aparecer',
  'desaparecido': 'desaparecer',
  'agradecido': 'agradecer',
  'adormecido': 'adormecer',
  'desfalecido': 'desfalecer',
  'enfurecido': 'enfurecer',
  'envolvido': 'envolver',
  'detido': 'deter',
  'escurecido': 'escurecer',
  'enraivecido': 'enraivecer',
  'aborrecido': 'aborrecer',
  'colhido': 'colher',
  'acolhido': 'acolher',
  'absolvido': 'absolver',
  'obscurecido': 'obscurecer',
  'capturado': 'capturar',
};

/// Infinitivo correspondente a um gerúndio solto ("brilhando" ->
/// "brilhar", "vendo" -> "ver"), ou null se o token não for gerúndio
/// verbal (exceções nominais: "lindo", "bando", "comando", "quando").
String? _gerundToInfinitive(String token) {
  final t = token.toLowerCase();
  if (t.endsWith('-se')) {
    final base = _gerundToInfinitive(t.substring(0, t.length - 3));
    return base == null ? null : '$base-se';
  }
  if (t.contains('-')) return null;
  const exceptions = {
    'lindo',
    'linda',
    'bando',
    'quando',
    'comando',
    'memorando',
  };
  if (exceptions.contains(t)) return null;
  if (t == 'pondo') return 'pôr';
  final String? suffix;
  if (t.endsWith('ando')) {
    suffix = 'ar';
  } else if (t.endsWith('endo')) {
    suffix = 'er';
  } else if (t.endsWith('indo')) {
    suffix = 'ir';
  } else {
    return null;
  }
  if (t.length < 4) return null;
  return '${t.substring(0, t.length - 4)}$suffix';
}

String _withoutExplanations(String gloss) {
  var text = gloss.replaceAll(
    RegExp(r'\[não traduzido\]', caseSensitive: false),
    ' ',
  );
  final parentheses = RegExp(r'\([^)]*\)');
  while (parentheses.hasMatch(text)) {
    text = text.replaceAll(parentheses, ' ');
  }
  text = text.replaceAll(RegExp(r'\[[^\]]*\]'), ' ');
  text = text.replaceAll('(', ' ').replaceAll(')', ' ');
  text = text.replaceAll(_glossWhitespace, ' ').trim();
  text = text.replaceFirst(RegExp(r'[.,;:]+$'), '');
  if (RegExp(r'^[.,;:!?]').hasMatch(text)) return '';
  if (text.contains(' = ')) text = text.split(' = ').last.trim();
  if (text.contains('>')) text = text.split('>').first.trim();
  var previous = '';
  while (text != previous) {
    previous = text;
    text = text.replaceAllMapped(_repeatedTerm, (match) => match[1]!);
  }
  text = text.replaceAllMapped(_backRedundancy, (match) => match[1]!);
  text = text.replaceFirst(
    RegExp(r'^(?:ou seja|isto é)(?:\s+|$)', caseSensitive: false),
    '',
  );
  text = text.replaceFirst(
    RegExp(r'\s+(?:ou seja|isto é)$', caseSensitive: false),
    '',
  );
  if (text.toLowerCase().startsWith('por implicação')) return '';
  final lowerText = text.toLowerCase();
  if (lowerText.startsWith('nome de ') ||
      lowerText.contains('variedade de aplicações') ||
      lowerText.contains('no sentido mais amplo') ||
      lowerText.contains('no mesmo sentido')) {
    return '';
  }
  // Fragmentos truncados com reticências ("alguém ... seu irmão") e
  // advérbios meta isolados ("especificamente") não são glosas.
  if (text.contains('...') || text.contains('…')) return '';
  const metaSingleAdverbs = {
    'especificamente',
    'consequentemente',
    'causalmente',
    'intensamente',
    'intensivamente',
    'fisicamente',
    'respectivamente',
    'simbolicamente',
    'interiormente',
    'transitoriamente',
  };
  if (metaSingleAdverbs.contains(text.toLowerCase())) return '';
  // "algo escrito/cozido/separado" é estilo definicional: o núcleo é o
  // restante sem o pronome indefinido.
  if (lowerText.startsWith('algo ')) {
    text = text.substring(5).trim();
  }
  // Fragmentos meta sobre o uso ("literal ou figurativo", "seja literal
  // ou figurativo", "em vários sentidos literais ou figurativos"): não
  // dizem o significado do verbete.
  final literalTokens = text
      .toLowerCase()
      .split(' ')
      .map(
        (t) =>
            t.replaceAll(RegExp(r'^[^\p{L}]+|[^\p{L}]+$', unicode: true), ''),
      )
      .where((t) => t.isNotEmpty)
      .toList();
  const literalAllowed = {
    'literal',
    'literais',
    'literalmente',
    'figurativo',
    'figurativa',
    'figurativos',
    'figurativas',
    'figuradamente',
    'figurado',
    'figurada',
    'seja',
    'é',
    'em',
    'no',
    'sentido',
    'sentidos',
    'forma',
    'de',
    'uso',
    'ou',
    'e',
    'como',
    'também',
    'mas',
    'apenas',
    'quer',
    'tanto',
    'um',
    'uma',
    'o',
    'a',
    'os',
    'as',
    'vários',
    'várias',
    'dar',
    'usado',
    'usada',
    'utilizado',
    'utilizada',
  };
  if (literalTokens.isNotEmpty &&
      literalTokens.every(literalAllowed.contains) &&
      literalTokens.any(
        (t) => t.startsWith('literal') || t.startsWith('figur'),
      )) {
    return '';
  }
  // Cláusulas explicativas com sujeito ("espírito está agitado", "sol
  // está quente", "algo que não está certo") não são glosas do termo.
  final firstWord = lowerText.split(' ').first;
  if (RegExp(
        r'(?<![\p{L}])(?:está|estão)(?![\p{L}])',
        unicode: true,
      ).hasMatch(lowerText) &&
      firstWord != 'está' &&
      firstWord != 'estão') {
    return '';
  }
  // Forma verbal conjugada no fim ("sorte caiu", "deus julgou", "eles se
  // despiram"): cláusula/exemplo, não glosa no infinitivo.
  final lastWord = lowerText.split(' ').last;
  if (lastWord.length >= 4 &&
      RegExp(r'(ou|iu|aram|eram|iram)$').hasMatch(lastWord)) {
    return '';
  }
  final ouTokens = text.split(' ');
  if (ouTokens.first.toLowerCase() == 'ou') {
    if (ouTokens.length <= 2) return '';
    text = ouTokens.sublist(1).join(' ');
  }
  if (RegExp(
        r'\bcaso\s+(?:genitivo|dativo|acusativo|nominativo|vocativo)\b',
        caseSensitive: false,
      ).hasMatch(text) ||
      RegExp(
        r'\b(?:primeira|segunda|terceira)\s+pessoa\b',
        caseSensitive: false,
      ).hasMatch(text) ||
      text.toLowerCase().contains('particípio')) {
    return '';
  }
  final tokens = text.toLowerCase().split(' ');
  if (tokens.any((t) => _metaGlossWords.contains(t)) &&
      tokens.any(
        (t) =>
            t.startsWith('usad') ||
            t.startsWith('utilizad') ||
            t.startsWith('empregad'),
      )) {
    return '';
  }
  if (tokens.contains('etc')) return '';
  if (tokens.any((t) => t == 'i.e' || t == 'i.e.')) return '';
  final lastToken = tokens.last.split('.').last;
  if (lastToken == 'ou' || lastToken == 'e') return '';
  if (_singlePrepositionGlosses.contains(text.toLowerCase())) return '';
  final firstToken = tokens.first;
  if (_bareEndingPrepositions.contains(tokens.last) &&
      _locutionStartWords.contains(firstToken)) {
    return '';
  }
  var words = text.split(' ');
  while (words.length > 1 &&
      _metaGlossWords.contains(
        words.first.toLowerCase().replaceAll(RegExp(r'[:;,]+$'), ''),
      )) {
    words = words.sublist(1);
  }
  while (words.length > 1 &&
      _metaGlossWords.contains(
        words.last.toLowerCase().replaceAll(RegExp(r'[:;,]+$'), ''),
      )) {
    words = words.sublist(0, words.length - 1);
  }
  text = words.join(' ');
  final rest = text.toLowerCase().split(' ');
  if (rest.last.split('.').last == 'ou' || rest.last == 'e') return '';
  if (rest.every(
    (t) =>
        _metaGlossWords.contains(t) ||
        _grammaticalGlossWords.contains(t) ||
        t == 'ou' ||
        t == 'e',
  )) {
    return '';
  }
  if (text.split(' ').length > 14 || _expressionGloss.hasMatch(text)) {
    return '';
  }
  if (text.contains('"') || text.contains('“')) return '';
  // "para + infinitivo" é artefato da tradução ("to dig" -> "para
  // cavar"); a glosa é o infinitivo. Locuções com substantivo ("para
  // sempre", "para o luto") ficam intactas.
  final paraMatch = RegExp(
    r'^para\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(text);
  if (paraMatch != null) {
    final restText = paraMatch.group(1)!;
    final second = restText.toLowerCase().split(' ').first;
    const auxVerbs = {'ir', 'vir', 'ser', 'estar', 'ter', 'dar', 'pôr', 'por'};
    final isInfinitive =
        auxVerbs.contains(second) ||
        (second.length >= 4 &&
            RegExp(
              r'^[\p{L}]+(ar|er|ir)(-se)?$',
              unicode: true,
            ).hasMatch(second) &&
            !{'altar', 'lugar', 'pomar'}.contains(second));
    if (isInfinitive) text = restText.trim();
  }
  // Locuções lexicalizadas com ter/fazer equivalem a um verbo simples
  // ("ter medo" -> "temer", "fazer grande" -> "engrandecer").
  const compoundVerbMap = {
    'ter medo': 'temer',
    'ter vergonha': 'envergonhar-se',
    'ter paciência': 'ser paciente',
    'ter sucesso': 'prosperar',
    'ter domínio': 'dominar',
    'ter domínio sobre': 'dominar sobre',
    'ter poder sobre': 'prevalecer sobre',
    'ter auto-controle': 'dominar-se',
    'ter autocontrole': 'dominar-se',
    'ter compaixão': 'compadecer-se',
    'ter prazer': 'deleitar-se',
    'ter prazer em': 'deleitar-se em',
    'ter afeição por': 'gostar de',
    'ter intenção de': 'pretender',
    'ter lugar': 'acontecer',
    'ter em mente': 'lembrar',
    'fazer grande': 'engrandecer',
    'fazer forte': 'fortalecer',
    'fazer novo': 'renovar',
    'fazer um censo': 'recensear',
    'fazer contagem': 'contar',
    'fazer um recenseamento': 'recensear',
    'ficar com medo': 'amedrontar-se',
    'perder coragem': 'amedrontar-se',
    'ficar com raiva': 'irar-se',
    'ficar furioso': 'enfurecer-se',
    'ficar fraco': 'enfraquecer',
    'ficar triste': 'entristecer-se',
    'ficar bêbado': 'embriagar-se',
    'ficar de cama': 'adoecer',
    'cair de cama': 'adoecer',
    'dar à luz': 'parir',
    'ser dado à luz': 'nascer',
    'vir sobre': 'sobrevir',
    'cair sobre': 'sobrevir',
    'fazer sorteio': 'sortear',
    'fazer uma aposta': 'apostar',
    'fazer uma distinção': 'distinguir',
    'fazer confissão': 'confessar',
    'deixar para trás': 'abandonar',
    'trazer de volta': 'devolver',
    'chegar ao fim': 'findar',
    'levar a sério': 'considerar',
    'dar relatório': 'relatar',
    'abandonar a fé': 'apostatar',
    'recuperar o fôlego': 'respirar',
    'mover-se para trás': 'retroceder',
    'bater em retirada': 'retirar-se',
    'dar honra': 'honrar',
    'conceder proteção': 'proteger',
    'dar uma ordem': 'ordenar',
    'pronunciar uma bênção': 'abençoar',
    'fazer um juramento': 'jurar',
    'fazer morada': 'habitar',
    'ficar em pé': 'ficar de pé',
    'dar vazão à ira': 'desabafar',
    'ir para': 'ir',
    'vir para': 'vir',
  };
  final compoundValue = compoundVerbMap[text.toLowerCase()];
  if (compoundValue != null) text = compoundValue;
  // "fazer + infinitivo" é causativo perifrástico: a forma simples é o
  // infinitivo ("fazer cair" -> "cair").
  final fazerMatch = RegExp(
    r'^fazer(?:-se)?\s+(?:se\s+)?(.+)$',
    caseSensitive: false,
  ).firstMatch(text);
  if (fazerMatch != null) {
    final restText = fazerMatch.group(1)!;
    final second = restText.toLowerCase().split(' ').first;
    const auxVerbs = {'ir', 'vir', 'ser', 'estar', 'ter', 'dar', 'pôr', 'por'};
    final isInfinitive =
        auxVerbs.contains(second) ||
        (second.length >= 4 &&
            RegExp(
              r'^[\p{L}]+(ar|er|ir)(-se)?$',
              unicode: true,
            ).hasMatch(second) &&
            !{'altar', 'lugar', 'pomar'}.contains(second));
    if (isInfinitive) text = restText.trim();
  }
  // "deixar + infinitivo" idem ("deixar cair" -> "cair"); "deixar de..."
  // (parar de) e "deixar + adjetivo" ("deixar claro") ficam intactos.
  final deixarMatch = RegExp(
    r'^deixar(?:-se)?\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(text);
  if (deixarMatch != null) {
    final restText = deixarMatch.group(1)!;
    final second = restText.toLowerCase().split(' ').first;
    const auxVerbs = {'ir', 'vir', 'ser', 'estar', 'ter', 'dar', 'pôr', 'por'};
    final isInfinitive =
        auxVerbs.contains(second) ||
        (second.length >= 4 &&
            RegExp(
              r'^[\p{L}]+(ar|er|ir)(-se)?$',
              unicode: true,
            ).hasMatch(second) &&
            !{'altar', 'lugar', 'pomar'}.contains(second));
    if (isInfinitive) text = restText.trim();
  }
  // "poder + infinitivo" é paráfrase modal ("poder respirar" ->
  // "respirar"); a forma simples é o infinitivo.
  final poderMatch = RegExp(
    r'^poder\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(text);
  if (poderMatch != null) {
    final restText = poderMatch.group(1)!;
    final second = restText.toLowerCase().split(' ').first;
    const auxVerbs = {'ir', 'vir', 'ser', 'estar', 'ter', 'dar', 'pôr', 'por'};
    final isInfinitive =
        auxVerbs.contains(second) ||
        (second.length >= 4 &&
            RegExp(
              r'^[\p{L}]+(ar|er|ir)(-se)?$',
              unicode: true,
            ).hasMatch(second) &&
            !{'altar', 'lugar', 'pomar'}.contains(second));
    if (isInfinitive) text = restText.trim();
  }
  // Gerúndios viram infinitivo ("brilhando" -> "brilhar"); perífrases
  // com continuar/ir/estar/ser/ficar + gerúndio idem ("continuar
  // pensando sobre" -> "pensar sobre", "ir desaparecendo" ->
  // "desaparecer"). Gerúndio inicial de frase idem ("dando à luz" ->
  // "dar à luz").
  final gerundWords = text.split(' ');
  final gerundLower = [for (final w in gerundWords) w.toLowerCase()];
  if (gerundWords.length >= 2 &&
      (gerundLower.first == 'continuar' ||
          gerundLower.first == 'ir' ||
          gerundLower.first == 'vir') &&
      _gerundToInfinitive(gerundLower[1]) != null) {
    text = [
      _gerundToInfinitive(gerundLower[1]),
      ...gerundWords.sublist(2),
    ].join(' ');
  } else if (gerundWords.length == 2 &&
      (gerundLower.first == 'estar' ||
          gerundLower.first == 'ser' ||
          gerundLower.first == 'ficar') &&
      _gerundToInfinitive(gerundLower[1]) != null) {
    text = _gerundToInfinitive(gerundLower[1])!;
  } else if (gerundWords.length == 1 &&
      _gerundToInfinitive(gerundLower.first) != null) {
    text = _gerundToInfinitive(gerundLower.first)!;
  } else if (gerundWords.length > 1 &&
      _gerundToInfinitive(gerundLower.first) != null) {
    text = [
      _gerundToInfinitive(gerundLower.first),
      ...gerundWords.sublist(1),
    ].join(' ');
  }
  final participle = RegExp(
    r'^(?:estar|ser|ficar|ter)\s+([\p{L}]+)ado$',
    unicode: true,
  ).firstMatch(text.toLowerCase());
  if (participle != null) {
    return _normalizeGloss('${participle.group(1)}ar-se');
  }
  // "ser/estar + particípio em -ido" idem ("ser destruído" ->
  // "destruir-se", "ser conhecido" -> "conhecer"); adjetivos que só
  // parecem particípios ("ser estúpido", "ser rápido") ficam intactos.
  final idoParticiple = RegExp(
    r'^(?:estar|ser|ficar|ter)\s+([\p{L}]+)$',
    unicode: true,
  ).firstMatch(text.toLowerCase());
  if (idoParticiple != null) {
    final token = idoParticiple.group(1)!;
    final folded = _foldAccents(token);
    const idoExceptions = {
      'estupido',
      'estupida',
      'rapido',
      'rapida',
      'palido',
      'palida',
      'liquido',
      'liquida',
      'querido',
      'querida',
      'sentido',
      'sentida',
      'vestido',
      'vestida',
      'comprido',
      'comprida',
      'bebido',
      'bebida',
      'devido',
      'devida',
      'sabido',
      'sabida',
      'gravido',
      'gravida',
      'timido',
      'timida',
      'translucido',
      'translucida',
      'flacido',
      'flacida',
      'dolorido',
      'dolorida',
    };
    if (!idoExceptions.contains(folded)) {
      final conv = _irregularParticiples[folded];
      if (conv != null) return _normalizeGloss(conv);
      final m = RegExp(r'^(.+?)(ido|ida)$').firstMatch(folded);
      if (m != null && m.group(1)!.length >= 2) {
        return _normalizeGloss('${m.group(1)}ir-se');
      }
    }
  }
  return _normalizeGloss(text);
}
