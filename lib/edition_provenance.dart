import 'bundled_library.dart';
import 'greek_transliteration.dart';
import 'lxt.dart';

const adaptationCredit =
    'adaptado por Hugo Martins do site estudosadventistas.com.br com auxílio de inteligência virtual';

typedef EditionProvenance = ({
  String source,
  List<String> downloads,
  String preparation,
});

const editionProvenance = <String, EditionProvenance>{
  'Bíblia Portuguesa Mundial': (
    source: 'Bíblia Portuguesa Mundial · eBible.org · domínio público',
    downloads: ['https://ebible.org/Scriptures/porbrbsl_vpl.zip'],
    preparation: 'Referências com nomes de livros padronizados em português.',
  ),
  'World English Bible': (
    source: 'World English Bible · eBible.org · domínio público',
    downloads: ['https://ebible.org/Scriptures/engwebp_vpl.zip'],
    preparation: 'Referências com nomes de livros padronizados em português.',
  ),
  wlcEdition: (
    source: 'Westminster Leningrad Codex · Westminster Hebrew Institute · domínio público. Anotações do Open Scriptures Hebrew Bible (CC BY 4.0).',
    downloads: [
      'https://ebible.org/Scriptures/hebwlc_vpl.zip',
      'https://github.com/openscriptures/morphhb',
    ],
    preparation: 'Referências em português e alinhamento lexical com o Open Scriptures Hebrew Bible.',
  ),
  bhtEdition: (
    source: 'Westminster Leningrad Codex · transliteração acadêmica SBL.',
    downloads: [
      'https://ebible.org/Scriptures/hebwlc_vpl.zip',
      'https://github.com/charlesLoder/hebrew-transliteration',
    ],
    preparation: 'Transliteração em alfabeto latino vinculada às anotações do texto hebraico.',
  ),
  rp2005Edition: (
    source: 'The New Testament in the Original Greek: Byzantine Textform · Maurice A. Robinson e William G. Pierpont · Chilton Book Publishing, 2005 · domínio público.',
    downloads: [
      'https://github.com/biblicalhumanities/Byzantine-Textform-Robinson-Pierpont-2005/tree/0f77a817afe1f3f1eb24f77bda7f1664c22c898b',
    ],
    preparation: 'Transcrição eletrônica anotada de Ulrik Sandborg-Petersen, com referências padronizadas em português.',
  ),
  'Grego · Patriarcal de 1904': (
    source: 'Novo Testamento Grego · edição Patriarcal de 1904 · eBible.org · domínio público',
    downloads: ['https://ebible.org/Scriptures/grcbyz_vpl.zip'],
    preparation: 'Referências com nomes de livros padronizados em português.',
  ),
  lxtEdition: (
    source: lxtAttribution,
    downloads: ['https://crosswire.org/sword/modules/ModInfo.jsp?modName=LXX'],
    preparation: 'Conversão do módulo local CrossWire LXX. A primeira variante do módulo é usada quando o versículo contém duas variantes.',
  ),
  bgtEdition: (
    source: 'Septuaginta de Alfred Rahlfs (LXT) e Novo Testamento Bizantino de Robinson–Pierpont (2005).',
    downloads: [
      'https://crosswire.org/sword/modules/ModInfo.jsp?modName=LXX',
      'https://github.com/biblicalhumanities/Byzantine-Textform-Robinson-Pierpont-2005',
    ],
    preparation: 'Junção e transliteração das duas edições em alfabeto latino, com as etiquetas disponíveis nas fontes.',
  ),
};
