# Fontes dos corpora

As quatro edições eBible.org são publicadas em domínio público. O conversor
usa os arquivos VPL e preserva o texto de cada versículo com conteúdo.
Ele padroniza os rótulos dos livros em português, mantendo a numeração da
edição. A World English Bible é uma marca da eBible.org.

| Edição | Arquivo VPL | SHA-256 |
| --- | --- | --- |
| [Português](https://ebible.org/details.php?id=porbrbsl) | [porbrbsl_vpl.zip](https://ebible.org/Scriptures/porbrbsl_vpl.zip) | `a78a124ec8df9989f4cef67144a44b205efa84dc6d7db105e91e642106776ba9` |
| [Inglês](https://ebible.org/details.php?id=engwebp) | [engwebp_vpl.zip](https://ebible.org/Scriptures/engwebp_vpl.zip) | `f1e570fecb8ab80cf6d9e764172eb06e078b179aae3159a131ab98424267c3e6` |
| [Hebraico](https://ebible.org/details.php?id=hebwlc) | [hebwlc_vpl.zip](https://ebible.org/Scriptures/hebwlc_vpl.zip) | `e14a8d76893807a94a4ed9e550e703ad8121ccb55284bf806872e7cf4cf4853a` |
| [Grego Patriarcal](https://ebible.org/details.php?id=grcbyz) | [grcbyz_vpl.zip](https://ebible.org/Scriptures/grcbyz_vpl.zip) | `b18fa65234dbb2f037f64fa91084743788dc199503fd47b1f5a86134c6351ead` |

O texto e as etiquetas do [Robinson–Pierpont](https://github.com/byztxt/byzantine-majority-text/tree/788ffe7c909e4d9c564ebed7083e93dd13d10b7c)
e o [Strong grego em XML](https://github.com/morphgnt/strongs-dictionary-xml/tree/dd6758b82f46b620804a8ea677d715844679eea1)
são disponibilizados pelos responsáveis sob CC0. A preparação só associa
etiquetas a um versículo quando as sequências de formas estão alinhadas.
Quatro versículos da edição Robinson–Pierpont ficaram sem etiquetas.

Para reproduzir os dados, baixe os quatro arquivos VPL na mesma pasta e
clone as duas revisões acima. Na raiz deste projeto, execute:

```sh
python3 tools/prepare_corpora.py /pasta/dos/vpl /pasta/byzantine-majority-text /pasta/strongs-dictionary-xml/strongsgreek.xml
```

## Bíblia Hebraica Transliterada (BHT)

A BHT é gerada a partir de `hebwlc.json.gz`, mantendo a ordem e as referências
da edição local. Usa o esquema acadêmico (§§ 5.1.1 e 5.2) do
[*SBL Handbook of Style*](https://www.uu.se/download/18.5bbc4a9418f774ee94a32a04/1716369935454/c_821854-l_3-k_transliterations-hebrew-and-greek-ur-sbl-handbook-of-style-of-style.pdf),
conforme implementado por [hebrew-transliteration](https://github.com/charlesLoder/hebrew-transliteration)
(MIT). O conversor infere a silabificação, usa `yhwh` para o tetragrama,
representa o maqqef com hífen e o sof pasuq com ponto. Omite os sinais de
cantilação e as marcas escribais. As formas sem pontuação vocálica no WLC
local são transliteradas sem acrescentar vogais.

Para regenerar o arquivo, use Node.js 20.19 ou superior e execute na raiz do
projeto. A dependência fixa `havarotjs@0.25.4` é instalada pelo npm junto com
o conversor. O aplicativo usa o corpus empacotado e funciona offline.

```sh
npm install --prefix tools --no-save --no-package-lock hebrew-transliteration@2.11.0
node tools/prepare_bht.mjs
```

## Anotações, interlinear e referências cruzadas

- **Morfologia e lemas hebraicos.** Original work of the Open Scriptures Hebrew Bible available at https://github.com/openscriptures/morphhb. Usa a [revisão db6c5c9](https://github.com/openscriptures/morphhb/tree/db6c5c9b46b8f39346f10915ddb1a70dcd429901) sob [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). O conversor extrai formas e códigos, seleciona a entrada principal de Strong e mantém versículos alinhados ao WLC por sequência de consoantes. A tabela WLC–KJV usa apenas correspondências integrais com endereços simples do arquivo `VerseMap.xml`.
- **Strong hebraico.** *A Concise Dictionary of the Words in the Hebrew Bible*, James Strong (1894), XML de domínio público na [revisão 0acd2f2](https://github.com/openscriptures/strongs/blob/0acd2f251c2d35ff8db2dece4e0593979d3ac223/hebrew/StrongHebrewG.xml). Foram extraídos os lemas, suas transliterações e as notas de definição.
- **Interlinear reverso.** Tabelas Berean com forma-base, transliteração e segmentos ingleses associados. A edição foi [dedicada ao domínio público](https://berean.bible/terms.htm). [Arquivo oficial](https://bereanbible.com/bsb_tables.tsv), SHA-256 `aa2a9a0f004d015738cd1839c7c56c3be2549e0d4f4537090c2017268c223c60`.
- **Treasury of Scripture Knowledge.** Módulo TSK 1.4 publicado em [domínio público pela CrossWire](https://www.crosswire.org/sword/modules/ModInfo.jsp?modName=TSK). O conversor lê o índice zCom, expande intervalos no mesmo capítulo e filtra referências inválidas. [Arquivo](https://www.crosswire.org/ftpmirror/pub/sword/packages/rawzip/TSK.zip), SHA-256 `6784c7099465995a8e66f02ead82b0bca66603c1bdeaf8332949774b7bfd4293`.
- **Referências World English Bible.** Links explícitos de notas cruzadas no [USFX público](https://ebible.org/Scriptures/engwebp_usfx.zip), SHA-256 `766ff6b161d09300ff954f40f62d061c9f6774d735c2c2e1573a3b28d5211679`.

```sh
python3 tools/prepare_study_data.py /pasta/morphhb /pasta/StrongHebrewG.xml /pasta/engwebp_usfx.zip /pasta/bsb_tables.tsv /pasta/TSK.zip
```

## Aparato grego e catálogo

Dodson, J. Jeffrey, e Dwayne Green, eds. *The Greek New Testament According
to the Byzantine Text*. Guardian Press, 2026. A editora [dedicou a edição,
incluindo os aparatos, ao domínio público](https://greeknt.org/#public-domain).
O conversor extrai os dados publicados para consulta por versículo, mantém
as siglas e os marcadores de colchetes e traduz os rótulos dos livros.

| Dados | SHA-256 |
| --- | --- |
| [Aparato de edições](https://greeknt.org/notes-data.js) | `26ab438b2a3695e6840e620c1f394b34b82ea964b22a7e1cc59e9a2d06d045a3` |
| [Variantes e testemunhos](https://greeknt.org/data.js) | `77dbf59770fcc5575789b7743d35c2c3a0aa9b2179d658cef26c87f2ab53f408` |
| [Nomes e acervos](https://greeknt.org/manuscripts-data.js) | `0492a0a87b2ad2cf38b37880c1ff1d13ce767cb20fc9066474ef126db4916211` |

```sh
python3 tools/prepare_apparatus.py /pasta/notes-data.js /pasta/data.js /pasta/manuscripts-data.js
```

## Atlas e obras de referência

- **Atlas.** [Arquivo de localidades do OpenBible.info](https://www.openbible.info/geo/data/merged.txt), disponibilizado sob [Creative Commons Atribuição](https://www.openbible.info/geo/#about). Foram preservados nomes, posições indicativas e referências. O conversor traduz os nomes dos livros e acrescenta alguns aliases em português. SHA-256 `4c28b9232919ac89c094f8e4d3f978462b1117b5c73ce492b81c41175f967150`. A base de contorno terrestre é [Natural Earth 1:110m](https://www.naturalearthdata.com/downloads/110m-physical-vectors/), em [domínio público](https://www.naturalearthdata.com/about/terms-of-use/). [GeoJSON v5.1.2](https://raw.githubusercontent.com/nvkelso/natural-earth-vector/v5.1.2/geojson/ne_110m_land.geojson), SHA-256 `9e0729ee253ca7d7a5c4ae9395fb1902264c5377c52e224d13dd85010e2835d9`.
- **Comentário.** Robert Jamieson, A. R. Fausset e David Brown, *Commentary Critical and Explanatory on the Whole Bible* (1871). Módulo [JFB 3.0 da CrossWire](https://www.crosswire.org/sword/modules/ModInfo.jsp?modName=JFB) em domínio público. O conversor extrai o texto de consulta por versículo do [arquivo zCom4](https://www.crosswire.org/ftpmirror/pub/sword/packages/rawzip/JFB.zip), SHA-256 `d9fbf704d583c8d98cc1feb7e4a95a34bedf0bea7e5b1993d7cd321a439f572a`.
- **Comentário (Matthew Henry).** Matthew Henry, *An Exposition of the Old and New Testament* (1706–1721), obra em domínio público, extraída do arquivo de ajuda `REF-Matthew Henry\mhenry.chm` da mídia do BibleWorks 10 (`BibleWorks10rev2.iso`, `data1.cab`) pelo conversor `tools/extract_commentary_henry.py`. O aparato de Tischendorf (`tools/extract_apparatus_tischendorf.py`) vem do mesmo pacote (`REF-Tisch\tisch.chm`).
- **Gramática grega.** James Strong, *Greek in a Nutshell* (1876), obra histórica em [domínio público no catálogo do Project Gutenberg](https://www.gutenberg.org/ebooks/11130). Texto dos parágrafos extraído da [transcrição HTML do Full Text Archive](https://www.fulltextarchive.com/book/Greek-in-a-Nutshell/), SHA-256 `ce6d43f2fa9cd6ed02624c89054b42511130e7c04db2bbca35962b8329b707d4`.

```sh
python3 tools/prepare_atlas.py /pasta/merged.txt /pasta/ne_110m_land.geojson
python3 tools/prepare_commentary.py /pasta/JFB.zip
python3 tools/prepare_grammar.py /pasta/greek-in-a-nutshell.html
```

O conversor do comentário usa os endereços canônicos dos arquivos em
`assets/interlinear`. Gere esses arquivos antes de reconstruir o comentário.

## Unlocked Hebrew & Aramaic Lexicon (UHAL)

Original work available at https://door43.org/. Developed by unfoldingWord
and the Door43 World Missions Community, under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
The project packages the English [UHAL source revision](https://git.door43.org/unfoldingWord/en_uhal/src/commit/5a85fd931d471461039cf87d3b1b009f2af88a64)
as an offline lookup table keyed by Strong number. The conversion removes
editorial comments, empty template fields and Markdown link destinations,
preserves visible labels, and extracts one gloss for the analysis preview.
The converted dataset retains the same license. The upstream attribution
and license are included as `uhal.LICENSE`. To regenerate the asset, pass
the upstream revision ZIP to `python tools/prepare_uhal.py`.

## Brown–Driver–Briggs (BDB)

Transcrição digital abreviada em inglês da obra de Francis Brown, S. R. Driver
e Charles A. Briggs. O texto original está em domínio público. O XML e os
índices da transcrição são do **Open Scriptures Hebrew Bible Project** sob
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

O [repositório HebrewLexicon na revisão 21c9add](https://github.com/openscriptures/HebrewLexicon/tree/21c9add13bc727d3a951361778e97e3ff7afd1ce)
fornece `BrownDriverBriggs.xml`, `LexicalIndex.xml` e `AugIndex.xml`.
A conversão achata o XML em parágrafos, preserva a numeração dos sentidos e
as citações textuais, e reúne os identificadores BDB por número de Strong.
Quando o índice aponta para mais de um verbete, todos são apresentados.
Para regenerar o recurso, use `python tools/prepare_bdb.py /pasta/dos/xml`.

## Septuaginta de Alfred Rahlfs (LXT, módulo local)

*Septuaginta, id est Vetus Testamentum graece iuxta LXX interpretes*,
Alfred Rahlfs (ed.), Stuttgart, Württembergische Bibelanstalt, 1935.
A fonte eletrônica é o [CrossWire LXX 3.2](https://crosswire.org/sword/modules/ModInfo.jsp?modName=LXX),
derivado do CCAT/CATSS, publicado para distribuição não comercial.
O texto e as etiquetas ficam nos dados do usuário. A conversão descarta
elementos editoriais de OSIS e, quando o versículo tem duas variantes
marcadas, apresenta a primeira variante do módulo.
A comparação no painel usa as referências impressas.

O importador ZIP usa a tabela de numeração `lxt_sword_canon.json`, derivada
do PySword 0.2.8. A licença MIT está em `lxt_sword_canon.LICENSE`. A tabela
contém apenas nomes e contagens por capítulo.

## Robinson–Pierpont 2005

*The New Testament in the Original Greek: Byzantine Textform*, compilado e
organizado por Maurice A. Robinson e William G. Pierpont, Chilton Book
Publishing, 2005. Texto grego e análise de domínio público. A fonte
eletrônica é a [transcrição acentuada e anotada](https://github.com/biblicalhumanities/Byzantine-Textform-Robinson-Pierpont-2005/tree/0f77a817afe1f3f1eb24f77bda7f1664c22c898b),
com atualizações e integração de Ulrik Sandborg-Petersen.
Para reconstruir, passe `byzantine-textform-2005.txt` a
`python tools/prepare_rp2005.py`. Os números TVM adicionais são omitidos.

## Dicionários e domínios semânticos UBS em português

United Bible Societies, 2023. O *UBS Dictionary of Biblical Hebrew* deriva
do *Semantic Dictionary of Biblical Hebrew* (© UBS 2000–2023). O *UBS
Dictionary of the Greek New Testament* deriva do *Semantic Dictionary of
Biblical Greek* (© UBS 2018–2023) e do léxico de Johannes P. Louw e Eugene A.
Nida (© UBS 1988, 1989). Fonte: [UBS Open License](https://github.com/ubsicap/ubs-open-license).
O índice traduzido permanece sob [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

A edição hebraica v0.9.4 usa o arquivo em português que acompanhava o
acervo local. O dicionário grego v1.0 e os três catálogos de domínios foram
traduzidos automaticamente com Argos inglês–português 1.9. As traduções
automáticas ainda precisam de revisão humana. Foram preservados os lemas,
os códigos Strong e as referências estruturadas. O índice offline
seleciona glosas, definições, comentários, domínios e referências.
Para regenerá-lo a partir dos cinco JSON em português, execute
`python tools/prepare_ubs.py /pasta/dos/json`.

## Bíblia Grega Transliterada (BGT)

Derivada localmente da Septuaginta LXT de Rahlfs (CrossWire LXX 3.2) e
do Novo Testamento Bizantino (Robinson–Pierpont 2005). A transliteração
do aplicativo usa caracteres latinos, preserva a pontuação, as referências
impressas e as etiquetas lexicais e morfológicas das fontes.
O Antigo Testamento segue as condições não comerciais do módulo LXT.

## Equivalências de numeração da Septuaginta

A tabela de endereços LXX usa o dataset
[MT ↔ LXX verse pairing do Open Scriptorium](https://github.com/OpenScriptorium/lxx-morph/tree/master/db/seeds/mt_alignment),
sob [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
O dataset deriva em parte de **TVTMS (Tyndale Versification Traditions
Mapping System)**, criado pelo [STEPBible.org / Tyndale House Cambridge](https://github.com/STEPBible/STEPBible-Data)
e disponibilizado sob CC BY 4.0.
O conversor retém apenas endereços numéricos, seleciona as variantes
correspondentes à edição e divide Esdras B em Esdras e Neemias.
As referências de destino usam a numeração KJV. O arquivo convertido
não contém o texto da Bíblia ou o alinhamento de palavras.

SHA-256 de verse_pairs.jsonl:
3a91c571f1f32545f78397a256fdfa5124bcbcbc42902411a8a93209dcb2e985.

    python3 tools/prepare_lxx_versification.py verse_pairs.jsonl assets/corpora/lxx_versification.json.gz

## Glosas em português para a análise lexical

`lexical_glosses_pt.json.gz` contém traduções automáticas das glosas
empacotadas dos dicionários Strong grego e hebraico e das glosas de resumo
do UHAL (unfoldingWord e Door43 World Missions Community, CC BY-SA 4.0).
As traduções são distribuídas sob CC BY-SA 4.0. O aplicativo consulta o
índice offline, sem enviar as palavras selecionadas a um serviço externo.
Os verbetes originais continuam disponíveis nas seções expansíveis.

Para regenerar, instale `ctranslate2` e `sentencepiece` e execute
`python tools/prepare_lexical_glosses.py /pasta/do/modelo-argos-en-pt-1.9`
com o pacote inglês–português 1.9 do Argos Translate extraído.

## Revisão de glosas gregas com Dodson

O [Dodson Greek Lexicon](https://github.com/biblicalhumanities/Dodson-Greek-Lexicon)
(domínio público) foi consultado para revisar glosas gregas selecionadas.
A revisão distingue os dois sentidos de βάτος (G0942 e G0943) e
substitui glosas inglesas nas entradas de plantas G0173 e G5146.

## Revisão editorial das glosas em português

O resumo **Significado** usa equivalentes editoriais para anglicismos que
restaram nas glosas e para formas pouco usuais. A revisão é aplicada ao
resumo da UBS, do Strong e do UHAL. Quando um sentido depende do verbete,
o equivalente é vinculado ao seu código. Dicionários consultados para
equivalentes incluem [Cambridge inglês–português](https://dictionary.cambridge.org/dictionary/english-portuguese/),
[Michaelis](https://michaelis.uol.com.br/moderno-portugues/) e
[Priberam](https://dicionario.priberam.org/).

## Significados do Wikcionário (grego e hebraico/aramaico)

As glosas de `dicionario_pt.json.gz` vêm das definições dos verbetes
de grego antigo e de hebraico/aramaico bíblico do [Wikcionário](https://www.wiktionary.org/) (inglês e
português, CC BY-SA 4.0), traduzidas para o português: verbos sempre no
infinitivo, substantivos e adjetivos no singular, sem anglicismos nem
verbos compostos. Onde não há verbete, permanecem as glosas atuais da UBS
e do Strong. Para regenerar, execute
`python tools/prepare_wiktionary_pt.py <traduções.json>`.

## Textos de Qumran (ETCBC/dss)

Dead Sea Scrolls data: ETCBC/dss (https://github.com/ETCBC/dss), by Jarod
Jacobs, Martijn Naaijer and Dirk Roorda, based on the transcriptions and
morphological tagging of Martin Abegg, Jr. Licensed under CC BY-NC 4.0
(https://creativecommons.org/licenses/by-nc/4.0/). Version 2.0.6
(DOI 10.5281/zenodo.25013402). Changes: data reformatted for reading,
navigation and search in this application; manuscript names, line grouping
and Portuguese labels added. These data remain under CC BY-NC 4.0 and are
not covered by any "all rights reserved" notice of the site or application.
