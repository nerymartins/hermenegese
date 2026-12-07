# hermenegese · Manual de uso

Auxiliar exegético em português para pesquisar versículos, comparar edições,
examinar formas do texto original e guardar notas por referência. A interface
apresenta três painéis no desktop e três abas em telas estreitas. A biblioteca
e as notas ficam no dispositivo e podem ser usadas offline. A partir da
versão 0.9.24, o aplicativo se chama **hermenegese**. A edição atual
continua acessando os estudos, as preferências e os módulos já instalados.

## Área de trabalho

No desktop, a barra reúne **Arquivo**, **Exibir**, **Pesquisar**,
**Ferramentas**, **Recursos**, **Janela** e **Ajuda**. Arraste os divisores
para ajustar a largura dos painéis. Em **Pesquisar**, escolha a edição
ativa e os limites da consulta. Em **Exibir**, escolha as versões exibidas
e a ordem em que aparecem no painel de leitura. Em **Recursos**, acesse
os léxicos, as referências cruzadas e a biblioteca local. Em **Janela**,
alterne para painéis em abas ou ajuste quais painéis aparecem lado a lado.
Em telas estreitas, as mesmas categorias ficam no botão **Menu**.

O ícone no topo da leitura alterna entre o capítulo inteiro da edição ativa
e as versões em paralelo do versículo. Use as setas ao lado da sigla da
versão, do livro, do capítulo e do versículo para abrir uma passagem. As setas de avanço ao lado dos
números abrem o próximo capítulo ou versículo da edição ativa. As setas
de resultado ficam no painel de pesquisa, junto do relatório. Ao escolher outra versão, o leitor
mantém a passagem equivalente quando há mapeamento entre as numerações.

Em **Arquivo → Criar novo estudo**, pelo botão **+** ou com dois cliques ao
lado da última aba, abra uma área de estudo independente. Cada aba tem versão
de pesquisa, filtros, consulta, referência e versões exibidas próprias.
Use **Arquivo → Salvar estudo** e dê um nome ao conjunto de abas. Para
restaurá-lo, use **Abrir estudo**. Em **Fechar estudos**, marque as abas
que deseja fechar. Os estudos salvos continuam disponíveis para reabrir.

Em **Exibir → Fonte e tamanho**, escolha a família da fonte e ajuste o
tamanho base. **Aplicar a** começa em **Texto bíblico**, que inclui os
versículos na leitura, os trechos da pesquisa e a prévia de cópia. Escolha
**Coluna direita** para ajustar separadamente o painel de análise e suas abas. **Arquivo → Salvar preferências** grava a tipografia, as
versões, a ordem das abas e a disposição dos painéis.
Os caracteres em hebraico e grego, incluindo sinais vocálicos e acentos,
são exibidos em Tinos, uma fonte livre com métricas compatíveis com as
da Times New Roman. A família selecionada em **Fonte e tamanho** é
aplicada aos demais caracteres, inclusive às transliterações.
Para ordenar as versões da coluna central, pressione e segure o título
de uma versão e arraste-o para o título da outra.
Em **Ajuda → Atualizações**, consulte o histórico por versão.

A consulta e seus resultados permanecem ativos ao navegar pela leitura.
Use **Limpar comando ativo** para apagá-la. Digite **NTB** para selecionar
o **Novo Testamento Bizantino** de Robinson e Pierpont (2005). A edição
também pode ser marcada em **Exibir → Escolher versões exibidas**.

### Abas da coluna direita

Em **Exibir → Abas da coluna direita**, marque ou desmarque Léxico,
Referências, Notas, Interlinear reverso, Comentário bíblico e Gramática.
Pressione e segure uma aba e arraste-a sobre outra para mudar sua posição.
A ordem e a visibilidade são lembradas. A aba **Gramática** abre *Greek in
a Nutshell*, de James Strong, em inglês, com filtro de parágrafos.
Abra **Ajuda → Manual de uso** para consultar e pesquisar este guia offline.
O índice acompanha os capítulos, títulos e subtítulos. Dê dois cliques num
item para ir ao início da seção. Em telas estreitas, toque no item do índice.

### Copiar versículos e citações

- Selecione parte do texto de um versículo com o mouse ou os controles de
  toque. Clique com o botão direito na seleção e use **Copiar**, ou pressione
  **Ctrl+C** ou **⌘C** para copiar o trecho com a referência. O clique\n  direito mantém o trecho selecionado ao abrir o menu no ponto do cursor.
- No mesmo menu, use **Pesquisar na linha de comando** para consultar a
  edição selecionada. Para mais de uma palavra, escolha sequência exata,
  uma ou mais palavras, ou todas as palavras em qualquer ordem. A sequência
  exata realça somente as ocorrências completas da frase.
- Use o botão de cópia na versão desejada para copiar o versículo inteiro
  ou abrir uma sequência. Na visão de capítulo, clique no número do
  versículo inicial. Escolha **Último versículo** e depois **Copiar tudo**.
  Na prévia, o mesmo menu permite copiar ou pesquisar um trecho selecionado.
- A citação inclui aspas curvas, abreviatura do livro, capítulo, versículo
  e sigla da versão. Para uma sequência, a meia-risca indica o intervalo.

Exemplo: “Se eu lhes falei de coisas terrenas e vocês não creem, como
crerão se eu lhes falar das celestiais? Ninguém subiu ao céu, senão aquele
que desceu do céu, o Filho do Homem, que está no céu” (Jo 3:12–13 BPM)

### Numeração das edições paralelas

O endereço no topo pertence à edição principal de leitura. Quando uma edição
paralela tem um endereço equivalente diferente, seu capítulo e versículo
aparecem em vermelho junto ao título. Por exemplo, **Gn 31:55** na BPM
corresponde a **32:1** no WLC. A comparação usa as tabelas do WLC e da
Septuaginta nos trechos cobertos. Edições sem tabela usam a referência impressa.
A referência da citação acompanha a edição copiada.

### Linha de comando

Digite a consulta e pressione **Enter**. **Ctrl+L** ou **⌘L** foca a linha.

| Entrada | Resultado |
| --- | --- |
| `João 1:1` ou `Joh 1:1` | Localiza a referência na edição de pesquisa. |
| `João 1`, `João 1:1-5` ou `Gen 1:30-2:2` | Lista os versículos do capítulo ou intervalo. |
| `.luz vida` | Exige as duas palavras, em qualquer ordem. |
| `/luz vida` | Aceita uma ou ambas as palavras. |
| `'no princípio` | Exige uma sequência contígua de palavras. |
| `.luz (/vida verdade) -trevas` | Combina grupos e exclui versículos com o último termo. |
| `(.luz).(/vida verdade)!(.trevas)` | Liga grupos com ponto para E, barra para OU e exclamação para exclusão. |
| `.port*`, `.l?z` ou `'na port*` | Aplica curingas dentro de palavras, inclusive em expressões contíguas. |
| `WEB`, `WLC`, `BHT` ou `v Minha edição` | Muda a edição pesquisada. Os códigos da biblioteca incluem BPM, WEB, WLC, BHT, NTB, BGT, LXT e PAT. |
| `lema:λόγος`, `strong:G3056`, `morf:V-AAI*` | Busca etiquetas da edição ativa. |
| `;no princípio criou;2` | Busca uma frase em ordem que pode atravessar até dois versículos. |
| `'fé *3 obras` | Aceita até três palavras entre os termos. Um `*` isolado exige uma palavra. |
| `'jesus !o cristo` | Exclui uma palavra naquela posição da frase. |
| `.fé obras;3` | Busca os dois termos a até três versículos de distância no mesmo livro. |
| `(.graça).3(/fé obras)` | Combina grupos próximos e exibe as correspondências do segundo grupo. |
| `.wom{ae}n`, `.wom[a-e]n` | Usa conjuntos ou intervalos de caracteres. |
| `~^No princípio` | Pesquisa uma expressão regular com distinção entre maiúsculas e minúsculas. |
| `.*@G3056`, `.λόγος@N-*`, `.01254` | Consulta Strong ou morfologia nas edições anotadas. |
| `2:3` ou `5` | Usa o último livro ou capítulo visitado. |
| `WLC Salmos 3:2` | Consulta a referência em outra numeração quando existe uma equivalência WLC. |
| `l Joh`, `limits Rom 1:1-10`, `l nt` ou `l` | Limita por livro, intervalos ou testamento, ou remove o limite. |
| `display clear BPM WLC` ou `parallel BPM WEB WLC` | Organiza as edições no painel central. |

No campo de pesquisa, **↑** e **↓** recuperam comandos do histórico. **F2** volta
o foco para o campo.

A pesquisa por texto, referência e etiquetas usa a linha de comando.
O submenu **Ferramentas → Análise do texto** dá acesso à busca sintática
e à palavra-chave em contexto.

Ao digitar `.port*`, o painel de pesquisa mostra uma prévia das formas e um
botão para abrir a lista completa. A lista preserva os acentos e informa as
ocorrências e os versículos de cada forma na edição e no livro selecionados.
Selecione uma forma para pesquisá-la. Ao executar o curinga, os resultados
destacam as correspondências no versículo e no trecho de contexto.

Dê dois cliques em uma palavra da leitura para pesquisá-la na sua edição.
A linha de comando recebe um ponto antes do termo. Na leitura hebraica,
a consulta usa as letras sem vogais e a exibição preserva a vocalização.
Na aba Léxico, a raiz e o lema pesquisáveis mudam de cor ao passar o cursor.
Dê dois cliques neles para iniciar a pesquisa correspondente. No hebraico e
no aramaico, o clique no lema ou na raiz coloca na linha de comando o ponto
seguido das consoantes, sem sinais massoréticos (por exemplo, `.רגל`); no
grego, o ponto seguido da palavra sem sinais diacríticos (por exemplo,
`.αυτος`), como no duplo clique da leitura. A última letra usa sua forma
final quando a escrita a tem (sigma final no grego; formas finais no
hebraico e no aramaico).

No léxico, aponte para uma palavra no texto hebraico WLC ou grego
Robinson–Pierpont anotado. O painel acompanha a palavra e mostra o lema,
a morfologia, o número de Strong e os verbetes disponíveis. Em telas de toque,
toque na palavra.

As glosas e definições em português vêm dos léxicos UBS quando há um verbete
correspondente. Os textos originais de Strong, BDB e UHAL podem ser abertos
nos detalhes da fonte. Na BHT e na BGT, a análise também apresenta as formas
e os lemas em alfabeto latino. Para raízes hebraicas sem vocalização, são
transliteradas as consoantes. A morfologia grega tem descrições em português
para os códigos reconhecidos, com o código original junto da análise.

## Primeiros passos

1. Selecione uma edição e, se desejar, restrinja a pesquisa a um livro.
2. Digite uma referência, como `João 1:1`, ou um trecho, como `princípio`.
3. Abra um resultado para comparar edições ou ler o capítulo na edição selecionada.
4. Selecione uma forma anotada no grego Robinson–Pierpont ou no hebraico WLC
   para consultar o lema, o verbete de Strong e o código morfológico. Use **Buscar ocorrências**
   para abrir a concordância.
5. Escolha **Versículo** ou **Capítulo** em **Notas de estudo**. Use
   **Adicionar nota** para registrar observações. Para excluir uma nota, limpe
   seu texto e salve. Use **Marcar versículo** para guardar a referência.

No modo **Palavras e operadores**, use espaços para exigir todos os termos,
`|` para alternativas, `-` para excluir e aspas duplas para uma expressão.
Por exemplo, `luz vida | "boa notícia" -trevas` busca uma de duas combinações.
As buscas por lema e Strong usam correspondência exata. A busca morfológica aceita
um prefixo de código como `V-AAI` no grego ou `HVq` no hebraico.
Os botões ao lado da contagem abrem a frequência de palavras e copiam
a concordância em TSV. O painel de leitura apresenta o hebraico da direita para a
esquerda. A comparação encontra os equivalentes conhecidos e mostra a numeração de cada edição.

## Biblioteca de domínio público

| Idioma | Edição | Cobertura |
| --- | --- | --- |
| Português | [Bíblia Portuguesa Mundial](https://ebible.org/details.php?id=porbrbsl) | Bíblia e deuterocanônicos/apócrifos da edição |
| Inglês | [World English Bible](https://www.ebible.org/find/details.php?id=engwebp) | Bíblia, edição de 66 livros |
| Hebraico e aramaico | [Westminster Leningrad Codex](https://ebible.org/bible/details.php?id=hebwlc) | Bíblia Hebraica |
| Hebraico e aramaico transliterados | Bíblia Hebraica Transliterada (BHT) | Texto integral do WLC, em estilo SBL Academic |
| Grego | [Novo Testamento Patriarcal de 1904](https://ebible.org/details.php?id=grcbyz) | Novo Testamento |
| Grego | [Novo Testamento Bizantino](https://github.com/biblicalhumanities/Byzantine-Textform-Robinson-Pierpont-2005) | Novo Testamento, 7.953 versículos com morfologia alinhada |

A BHT mantém a versificação do WLC e pode ser lida e pesquisada em alfabeto
latino. A transliteração é automática e usa `yhwh` para o tetragrama.

Os léxicos de Strong estão em inglês. As etiquetas hebraicas abrangem 23.202
versículos alinhados ao WLC e são uma camada de anotação do Open Scriptures
Hebrew Bible Project, sob CC BY 4.0. O texto hebraico está em domínio público. A [documentação dos códigos
morfológicos](https://github.com/byztxt/robinson-documentation) descreve o significado
de cada código. As edições de estudo originais de João 1:1–5 e 1:14 também
permanecem disponíveis.

Os corpora são incluídos no aplicativo e funcionam offline. Veja as
[fontes e instruções de preparação](assets/corpora/SOURCES.md).

## Morfologia hebraica Westminster

O aplicativo continua reconhecendo uma base Westminster já instalada
localmente. A análise usa o Open Scriptures Hebrew Bible quando a base
Westminster não estiver disponível.

Na aba **Análise**, o Westminster tem prioridade para a morfologia e os lemas
do texto hebraico WLC quando a sequência de letras do versículo coincide.
O Open Scriptures Hebrew Bible cobre os demais casos e continua a fornecer
as etiquetas do índice de busca. A base Westminster é obtida separadamente
nas condições do [Groves Center](https://grovescenter.org/file-downloads/).

Na **Análise lexical**, a forma hebraica fica alinhada à direita. Consulte a forma, o lema, a transliteração e a
morfologia da palavra selecionada. O número de Strong continua disponível
como índice para **Buscar ocorrências**.

**Significado** reúne as glosas das fontes habilitadas em uma lista separada
por vírgulas, sem duplicatas, sem artigos iniciais, sem explicações entre
parênteses e sem redundâncias literais do inglês, como “voltar para trás”, sem
fragmentos explicativos repetidos (“por implicação”, “figurativamente”) e com
termos arcaicos ou pouco usuais substituídos por formas correntes, inclusive
depois da tradução. Quando há mais de um sentido, eles aparecem numerados
(`1) …; 2) …`), na ordem dos sentidos do dicionário, com as palavras mais
usuais primeiro dentro de cada sentido; marcações como “[não traduzido]” e
expressões explicativas (“quem passa”, “que segue”, “pôr-se a caminho”) são
omitidas. Particípios adjetivos isolados em sentidos predominantemente
verbais aparecem na forma verbal correspondente — ou são omitidos quando
o verbo já consta do mesmo sentido — para não misturar adjetivos e verbos
no mesmo termo. Infinitivos precedidos de “para” aparecem sem a preposição
(“para cavar” → “cavar”, sem repetir o verbo já listado), cláusulas
explicativas (“espírito está agitado”) são omitidas e idiomatismos
literais com partes do corpo (“abrir ouvidos”) são reduzidos ao núcleo
(“ouvir”) ou omitidos quando o sentido já consta de outra forma.
Gerúndios aparecem como infinitivo (“brilhando” → “brilhar”, “continuar
pensando sobre” → “pensar sobre”), advérbios meta isolados
(“especificamente”) são omitidos, “algo escrito” aparece sem o pronome
(“escrito”) e idiomatismos literais com olhos, boca e coração (“fechar os
olhos”, “guardar no coração”) são reduzidos ao verbo ou omitidos quando o
núcleo já consta do sentido; compostos nominais (“coração de pedra”),
frases verbais completas com “alguém” e verbetes adverbiais (“eternamente”)
permanecem. Fragmentos sobre o uso da palavra (“literal ou figurativo”,
“sentido figurado”) são omitidos; “ser/estar” + particípio aparece como
infinitivo (“ser destruído” → “destruir-se”, “ser conhecido” → “conhecer”);
“fazer” + infinitivo aparece sem o causativo (“fazer cair” → “cair”) e
locuções como “ter medo” aparecem como verbo simples (“temer”, “ter
paciência” → “ser paciente”). “Ser/estar” + adjetivo (“ser forte”, “estar
cheio”) e colocações lexicalizadas (“fazer justiça”) permanecem. Locuções
com ficar/deixar/dar aparecem como verbo simples (“ficar com medo” →
“amedrontar-se”, “deixar cair” → “cair”, “dar à luz” → “parir”, “fazer
sorteio” → “sortear”), formas conjugadas (“sorte caiu”, “deus julgou”) são
omitidas e idiomatismos com cara, rosto e face seguem a mesma redução dos
demais (“levantar o rosto” → “levantar”). Verbos muito longos e
frequentes (נתן, שוב, נשׂא, בוא, יצא, קום, עלה, שׂים, רום, עבר, עמד, נטה,
מלא, ἐν, שער, חזק, פנה, פתח, שלח, יום, כבד, לקח, κατά, עשׂה, ἔχω, נוח,
שׁית, קרא, הלך, ירד, מצא, ראש, ἐκ, שלם, λαμβάνω, υἱός, אף, רבה, שפך,
δίδωμι, πρός, τίθημι, φέρω, גלה, הפך, ידע, כלה, כסה, נגע, נכה, פה, פקד, רשע, שלך, שנה, ἀφίημι,
בן, יתר, עד, ראה, רחק, רפה, διά, πίπτω, πνεῦμα, πρόσωπον, אישׁ, אסף, בּ, ישב, עבד, ערב,
פרץ, קדשׁ, קלל, רחב, רעה, ἀπό, βάλλω, γίνομαι, ἵστημι, παρίστημι, ψυχή, ὡς,
אמן, חלק, יהב, יטב, עין, ענה, שבר, שוה, ἡμέρα, λόγος, ποιέω, σάρξ, אלה, בעל, בת, גיא, חטא, חשׁב, ים, יצק, ירה, ישר, מנע, משׁך,
סור, עבר, ערך, עת, רוץ, שׁמע, שׁפל, βαστάζω, κρίσις, μέγας, πληρόω, אב, בער, גדל, גלל, דרך, חיה, חלל, כפר, קרב, שכן, לשון, מהר, מלחמה, משא, משפט, נטשׁ, נצר, ספר, ערה, צפן, קול, קשׁה, רגע, רדף, שבע, שׁחח, שׁמר, תמך, תפשׂ, αἰών, ἀκούω, δόξα, ἐγείρω, ἐκχέω, μετά, ὁράω, παρά, πατήρ, στόμα, στρέφω, χείρ, אבד, אבן, ארך, בקע, גאל, גבה, גבעה, גזר, די, דרשׁ, דשׁן, הלל, חבר, חזה, חיה, חיל, חלף, חק, חרוץ, חרשׁ, חתם, ילד, יסד, יסף, יסר, כבד, כן, כרת, מוג, מלט, מעשׂה, משׁל, נחת, נכר, נצל, נקף, נשׂג, סמך, סתר, עזב, עלם, פרר, צלח, צרר, קשׁה, קשׁר, רוח, רך, שׁאל, שבער, שׁמשׁ, תמם, ἄγω, αἷμα, ἀποστρέφω, ἀρχή, βλέπω, ἐξουσία, ζητέω, μέρος, μικρός, οὖς, ὀφθαλμός, πολύς, συνέχω, אור, אחז, אם, אסר, בד, בקשׁ, בר, גבר, דבק, דמה, דרך, זרע, חלה, חלק, חמם, חשׂך, חתת, טהר, טעֵם, יד, ינק, ירשׁ, כתף, מגדל, מדה, מוצא, מושׁ, אביר, אהל, אח, אלהים, אלון, אמה, אמץ, אשׁם, באשׁ, בהל, בית, בצע, ברר, דוה, זרה, חבא, חגר, חיק, חך, חפר, חפשׂ, חרם, טמא, יכח, יצב, ירך, כבס, כשׁל, לאה, לב, מדד, מוט, מועד, מנה, מעט, מעל, מעלה, מקור, מר, מתנים, נבל, נגשׁ, נדח, נוף, נחת, נער, נצב, נקב, סכן, סער, ספה, עדי, עות, פוח, פוץ, פטר, פלט, פנה, פשט, צדק, עוד, עז, צור, צלע, צפה, צרף, קרה, ראשית, רב, רוה, רמה, רצה, רק, שור, שׁחט, שׂכל, שׁכם, שׁלם, שׁמם, שׁעע, שׂער, שׁקט, תקע, נוד, שׁפט, ἀναπληρόω, ἀνίστημι, ἀνοίγω, ἀποδίδωμι, ἀπόλλυμι, ἀπολύω, βάθος, γῆ, γινώσκω, δέω, διακρίνω, δύναμις, ἐκπίπτω, ἐπιλαμβάνομαι, ἐπιστρέφω, εὐλογία, καλῶς, καταλείπω, κατέχω, κλῆρος, κλίνω, κρίμα, ξύλον, οἶκος, οὐρανός, παραλαμβάνω, πᾶς, πείθω, περισσεύω, περισσός, πίστις, σκανδαλίζω, σῶμα, ταπεινόω, τέκνον, τελειόω, τέλος, אחר, אכל, אלוף, אמר, ἅγιος, αἰτία, ἀντί, ἀπάγω, ἀπέρχομαι, ἀπέχω, ἀπολαμβάνω, ἀργός, ἄρτος, βρῶσις, γεννάω, διακονία, διώκω, δοκέω, δυνατός, εἰ, אפק, אפס, אשר, באר, בוש, בחר, בין, בלע, בעה, בצר, ברא, ברך, בשר, גב, דבר, οἶδα, ἐξομολογέω, ἐπίκειμαι, θέλω, θρόνος, θυγάτηρ, ἴδιος, καθίζω, καθώς, καιρός, καλός, καταλύω, καταργέω, κατεσθίω, κοιλία, κρατέω, דכא, דלל, דמם, הדר, זור, זכר, זלל, חבל, חבשׁ, חושׁ, חיה, חלץ, חמר, חנן, חנף, חסר, חצב, חקק, חרב, חרד, חשׁך, טוב, טוּב, טול, יאר, ידה, יער, ישר, כאב, כבוד, כהה, כחשׁ, כרע, לבשׁ, ליץ, לחם, לכד, מול, מרט, מכה, מכר, מלל, מנוח, מסלה, מסס, מעט, מצור, מצער, מרום, מרר, משמרת, נגר, נדד, נזר, נחל, נחלה, נכח, נסה, נפח, נתך, נתשׁ, סבל, סגור, סוג, סוד, סכן, סלל, עז, עזז, עטף, עיר, עמק, עצב, עצה, ערך, ערל, פגע, פוק, פחד, פלח, פֹּעַל, פַּעַם, פקח, פרע, צוה, ציר, צלל, צפון, קדם, קו, קטן, קלה, קפץ, קצר, קרן, רבץ, רגז, ריק, רחוק, רק, רכב, רע, רפא, רקע, שאף, שאר, שבט, שבע, שגה, שדה, שלח, שלש, שם, שן, שעה, שרפה, תהלה, תוך, תוצאות, תור, תכן, תמים, κτίσις, λέγω, λοιπός, μάχαιρα, ὀνομάζω, παραιτέομαι, παρέρχομαι, πέμπω, περί, πιστός, πορεύομαι, πρό, προάγω, προσλαμβάνω, πρῶτος, σπλάγχνον, συμβάλλω, συνίστημι, σφραγίζω, τάσσω, τέλειος, τελέω, τράπεζα, ὑπάγω, ὑπέρ, ὑψηλός, φρονέω, φυλακή, φωνέω, φῶς, אגדה, אוה, און, און, אוץ, אור, אזר, אחד, אחרית, אי, אי, איל, איתן, אך, אלה, אלף, אמונה, אמת, אנה, ארח, בדל, בטן, בלל, בעד, בעלה, ברח, ברכה, ἀγαθός, ἀνά, ἀναβαίνω, ἀνακρίνω, ἀνάπαυσις, ἀναπαύω, ἄνωθεν, ἄπιστος, ἀπολείπω, ἅπτω, ἁρπάζω, ἄρχων, ἀσθενής, ἀσπάζομαι, αὐξάνω, ἀφανίζω, ἀφίστημι, ἄχρις, βαρύς, βραχύς, γενεά, γένεσις, γνωστός, γόνυ, γράμμα, δεξιός, δέχομαι, διαμερίζω, διανοίγω, διαφέρω, διεγείρω, διέρχομαι, δικαιοσύνη, δοξάζω, εἰσέρχομαι, εἰσφέρω, ἐκλείπω, ἐκτός, ἐμφανίζω, ἐξέρχομαι, בשל, גבל, גבר, גדול, גלגל, גליל, גם, גמל, גמר, גרן, גרע, דבר, דוד, דור, דל, דלק, דלת, דעת, הבל, הגה, המון, הנה, זכה, זכרון, זנה, חדל, חוה, חוץ, חר, חזק, חטאת, חמר, חפץ, חץ, חצה, חרב, חרדה, חרה, חרף, טהור, טוב, טמן, טעם, יעד, יעץ, יפה, יצג, יקר, ישׁן, כביר, כול, כיור, ככר, כלא, כסיל, כר, כרמל, כתב, כתר, כתת, לבב, לבן, להב, לוה, לוז, לחץ, מבוא, מד, מוט, מחא, מחיה, מחץ, מים, מלה, מלח, מלך, מסה, מעגל, מעה, מעון, מעלה, מערכה, מפקד, מצוד, מקק, מרבית, משחית, משנה, משפח, נגשׂ, נוב, נחם, נחשת, נטל, ὑπάρχω, ὑπολαμβάνω, ὑπομένω, ὑστερέω, ὕψος, φαίνω, φθάνω, φυλάσσω, φωνή, χαρίζομαι, χάρις, χράομαι, χώρα, χωρέω, χωρίζω, מלל, נצח, נציב, נקה, נשׁא, נשׁך, נשׁק, סאה, סוף, סור, סעד, סף, ספק, עבט, עבר, עדר, עוף, עטה, עמל, עמל, עצ, ערבה, ערוה, ערף, עשׁק, עשׁר, עתר, פאה, פאר, פגשׁ, פוג, פזר, פחד, פלא, פלס, פסח, פרה, פרד, פרי, פרס, פרץ, פרק, פרשׂ, פתל, צד, צוק, ציץ, צעד, צעה, צעיר, צר, קבץ, קדם, קדמה, קדמוני, קדר, קדש, קטן, קצה, קציר, קרע, ראמות, רבב, רבע, רגל, רוח, רום, ריב, רכך, רמה, רמם, רנה, רע, רעם, רעש, רצון, רצץ, רשף, שאה, שאון, שאת, שבח, שבע, שבת, שׂור, שושן, שׂחק, שחר, שׂיח, שׁכח, שלה, שלט, שם, שמה, שמן, שמר, שן, שסע, שעיר, שקע, שקר, שרף, שרש, שרת, שש, שת, תבנית, תודה, תם, תקוה, תקן, תקף, חי, מטא, נפק, ἔξω, ἔξωθεν, ἐπέχω, ἐπιβλέπω, ἐπιγινώσκω, ἐπίγνωσις, ἐπικαλέω, ἐπισκέπτομαι, ἐπουράνιος, εἶπον, ἐργάζομαι, ἔρημος, ἔρχομαι, εὐνοῦχος, ζηλόω, καθαιρέω, κακός, κακῶς, καλέω, κατανοέω, καταπίνω, καταφέρω, κατεργάζομαι, κενός, κέντρον, κεφαλή, κινέω, κοινός, κοίτη, κόλπος, κομίζω, κρεμάω, κρύπτω, κύριος, λαός, λογίζομαι, μεθίστημι, μένω, μερίζω, μή, νόμος, ὀλίγος, ὅπου, ὅσος, ὀφείλω, παραβολή, παρακαλέω, παρατίθημι, πειράζω, περιαιρέω, περιέχω, πιστεύω, πλεονάζω, πληγή, πληροφορέω, πρεσβύτερος, προκόπτω, προσέχω, προστίθημι, προσφέρω, πυρόω, ῥήγνυμι, ῥίπτω, σκήνωμα, σκληρός, σκοπέω, σκότος, σπέρμα, σπουδή, συμβιβάζω, συνάγω, σφραγίς, τιμή, אבחה, אביב, אבל, אבק, אדם, אוב, אות, אז, אזל, אזן, אחור, אחרון, אכלה, אמנה, אנשׁ, אצל, ארג, אריאל, ארע, ארץ, אשה, אשמה, את, אתה, בור, בגד, בוס, בחן, בטח, בכר, בלה, בלי, בלתי, במה, בנה, בעת, בצור, בקק, ברה, בריא, ברק, בתר, גאה, גבורה, גבירה, גדד, גדע, גדר, גדרה, גו, גור, גורל, גז, גל, גנב, גף, גרר, גרשׁ, גת, דברָה, דג, דגל, דחל, דלג, דלה, דרור, הגיון, הדף, הום, הליכה, המה, המם, הרס, זהר, זיו, זכך, זלעפה, זמה, זמרה, זנב, זעם, זעף, זקן, זרוע, זרח, חבק, חגג, חדה, חדר, חדשׁ, חוֹחַ, יחל, חול, חוּר, חָזוֹן, חזות, חזיון, חכם, חלב, חליפה, חלם, חלקה, חם, חמישי, חמס, חמת, חן, חנה, חנם, חסד, חפה, חציר, חצץ, חרי, חרס, חרפּה, חשׁמן, חתן, טבח, טובה, טור, טירה, יאל, יבשׁ, יגה, יהודי, יתר, יחד, יחיד, יכל, ימין, יעט, יעל, יצר, יקע, יקשׁ, ירא, יריעה, יתב, יתד, כבשׁ, כזב, כחד, כליה, כלל, כ, כנע, כסא, כסות, כסל, כפתור, כשׁר, כתנת, להט, לין, לחשׁ, לטשׁ, למּוד, מאס, מבצר, מגן, מגר, מדון, מההּ, מוטה, מולדת, מעד, מוצק, מור, מורה, מות, מזרח, מחתה, מטה, מטרה, מיץ, מישור, מכשול, ממשלה, מנוס, מנחה, מנת, מסב, מסכה, מעך, מצב, מצבה, מצפה, מקל, מקנה, קצע, מקרא, מרוצה, מרמה, מרעית, מרפא, משכב, משכית, משכן, משמר, משקה, משקל, משתה, מתים, מתג, נבע, נגח, נגינה, נדב, נהג, נהל, נוה, נוס, נזיר, נחה, נטע, נטף, נטר, נכרי, נס, נסח, נסיך, נסס, נעם, נצה, נקודים, נקר, נקשׁ, נשׁל, נתק, סוך, סוס, סחר, סכר, סלע, סלף, ספח, סקל, עב, עברה, עבות, עגלָה, עוז, עוים, עזרה, עטר, עיפה, נחשׁ, עכר, עלוה, עליון, עלילה, עלס, עלף, עמה, עמוד, עמס, ענג, ענן, עפל, עפעפים, עצום, עקב, עקר, עקשׁ, ערם, ערץ, ערק, עשׂור, עשׁן, עשׁת, עתה, פדה, פזז, פלג, פלל, פעלה, פצה, פצר, פרח, פתה, צבא, צו, צחק, צי, צלם, צמד, צמח, צמת, צפור, צרור, קדושׁ, קדים, קיץ, קורה, קיא, קין, קוץ, קן, קנא, קנה, קצץ, קרח, קרץ, קשת, רביעי, רושׁ, רזון, רחם, ריח, רמון, רמשׂ, רסן, רפד, רפידה, רפשׂ, רתח, שואה, שוט, שבא, שבה, שבּלת, שבק, שׂגא, שׂגיא, שׁוא, שוע, שטח, שכבה, שכך, שלום, שלישׁ, שלל, שמט, שמיר, שנן, שען, שפת, שׁקד, שׁקה, שקוץ, שקף, שקק, שׁר, שׁשׁי, שׁתה, תוה, תולדות, תועבה, תועפות, תורה, תחנה, תכונה, תכלית, תלא, תמורה, תעב, תעה, תף, תפל, תפר, תקופה, תשובה, ἁγιάζω, ἀγρός, ἀδελφός, ἀδικέω, αἵρεσις, ἀκολουθέω, ἀληθής, ἀλλά, ἀλλότριος, ἀνάγκη, ἀνάγω, ἀναιρέω, ἀνακλίνω, ἀναλαμβάνω, ἀνατέλλω, ἀνατολή, ἀναφέρω, ἀνίημι, ἄνομος, ἀντέχω, ἀντιλογία, ἀξιόω, ἀπαλλάσσω, ἅπαξ, ἀπαρνέομαι, ἀπαρχή, ἀπιστέω, ἀπιστία, ἀποδείκνυμι, ἀποδέχομαι, ἀπόκειμαι, ἀποσπάω, ἀποστέλλω, ἀποστερέω, ἀποτάσσω, ἀργύριον, ἅρπαξ, ἄρτι, ἀσθένεια, ἀφορίζω, βαπτίζω, βάρβαρος, βαρέω, βέβαιος, βεβαιόω, βόσκω, γαστήρ, γένος, γνώμη, γνῶσις, γραφή, γρηγορέω, δαπανάω, δεῖπνον, δεσμός, διάβολος, διαθήκη, διαλογισμός, διαμαρτύρομαι, διαμένω, διάνοια, διαστρέφω, διατίθημι, διαφθείρω, διΐστημι, δίκαιος, δικαιόω, δικαίωμα, δοκιμή, δόκιμος, δουλεύω, δωρεάν, ἐάν, ἐγκαταλείπω, εἰκῇ, εἰκών, ἔκβασις, ἐκδέχομαι, ἐκδικέω, ἐκδίκησις, ἐκκλίνω, ἐκπειράζω, ἐκτρέπω, ἐκφέρω, ἐλάσσων, ἐλάχιστος, ἐμβριμάομαι, ἐμπίπλημι, ἔμπροσθεν, ἐναντίον, ἐναντίος, ἐνεργέω, ἐνέχω, ἐνίστημι, ἔνοχος, ἐξαγοράζω, ἐξαιρέω, ἐξεγείρω, ἐξίστημι, ἐπάνω, ἐπέρχομαι, ἐπερωτάω, ἐπιπίπτω, ἐπιρίπτω, ἐπισκοπέω, ἐπισκοπή, ἐπιτελέω, ἐργασία, ἔσωθεν, ἕτερος, εὐδοκέω, εὐθύς, εὐλογέω, εὐνοέω, εὐοδόω, εὑρίσκω, εὐφραίνω, ἐφάπαξ, ἕως, ζῆλος, ἡγέομαι, ἥκω, ἡλικία, ἡσυχάζω, ἡσυχία, θάνατος, θέλημα, θεμέλιος, θεός, θεωρέω, θηρίον, θησαυρός, θλίβω, θύρα, ἵνα, Ἰουδαῖος, ἰσχύω, καθίστημι, καινός, κακία, κάλαμος, καταβάλλω, κατάγω, κατακαυχάομαι, κατάκειμαι, καταντάω, καταρτίζω, κατασκευάζω, κατισχύω, καύχημα, κεῖμαι, κέρας, κηρύσσω, κοινωνέω, κοινωνία, κολλάω, κοπιάω, κρυπτός, κτάομαι, λαγχάνω, λαμπρός, λανθάνω, λείπω, λειτουργία, λίθος, μαρτυρία, μεγαλύνω, μελετάω, μέλλω, μενοῦν, μετατίθημι, μετέχω, μήποτε, μνημονεύω, μωραίνω, νεκρός, νηστεία, νίπτω, νοέω, νομικός, νουθετέω, ξένος, ξηραίνω, ξηρός, οἰκία, οἰκοδομή, οἰκονομία, οἰκονόμος, οἰκουμένη, ὁμολογέω, ὅμως, ὄπισθεν, ὅπως, ὅσιος, ὀσφῦς, ὅταν, ὅτι, ὀφειλέτης, ὀφείλημα, ὀψέ, ὀψώνιον, παγίς, παιδεία, παιδεύω, παιδίον, παῖς, πάλαι, παλαιός, πάλιν, παραγίνομαι, παράγω, παρακολουθέω, παρακούω, παρακύπτω, παραφέρω, πάρειμι, παρέχω, παρθένος, πάσχα, πατέω, περιπατέω, περιπίπτω, πηγή, πίνω, πλανάω, πλάνη, πίμπλημι, πλήρης, πλήρωμα, πλουτέω, πνευματικῶς, πνίγω, πόθεν, ποιμαίνω, πολυμερῶς, πόσος, ποτήριον, πρᾶγμα, πράσσω, προέρχομαι, προΐστημι, προλέγω, προσδέχομαι, προσέρχομαι, προσκαρτερέω, προσκόπτω, προφήτης, πρωτότοκος, πτωχός, πῦρ, πύρωσις, ῥαντίζω, ῥῆμα, ῥομφαία, σάββατον, σαλεύω, σαρκικός, σάρκινος, σβέννυμι, σείω, σιωπάω, σκοτία, σοφία, σπεύδω, σπουδάζω, στάσις, στερεόω, στέφανος, στήκω, στηρίζω, στοιχεῖον, στυγνάζω, συλλαμβάνω, συμπνίγω, συναγωγή, συναπάγω, συνείδησις, συνέρχομαι, συντελέω, συντρίβω, συστέλλω, σῴζω, σωτήριος, τάξις, ταπεινός, τηρέω, τήρησις, τιμάω, τοσοῦτος, τρέφω, τρέχω, ὕβρις, ὑποστρέφω, ὕψωμα, φεύγω, φθείρω, φθορά, φιμόω, φοβέω, φόβος, φορέω, φράσσω, φυλή, χαλκός, χλωρός, χρηστός, χρόνος, χρυσίον, ψυχικός, ὥρα, אבה, אבר, אגם, אדיר, אדמה, אדר, אדרת, אהב, אולי, אולם, אוצר, אורה, אזור, אזני, אזרח, אחוה, אטם, איב, איה, אימה, אין, איפה, אשש, אכן, אלו, אליל, אלם, אמון, אמיץ, ימן, אמש, און, אנוש, אוני, אנס, אנקה, אסור, אסיר, אע, אפוד, אפה, אפף, אפרים, אפרתי, אפתם, אצבע, אציל, אצר, אראלי, ארבע, ארודי, ארוה, ארוכה, אריה, ארם, ארן, ארר, אשדה, אשור, אשכול, אשפה, אשפת, אשרה, תמול, בהיר, בהמה, בוז, בוזי, בול, בזא, בטל, בירה, בית שמש, בכא, בליעל, בלעדי, בלעם, אבינדב, בנימן, בעט, עי, בצרה, בקיע, בקר, בריח, בשרה, בשם, בשת, בתולים, בתרון, גאוה, גאון, גאות, גאלה, גוב, גבחת, גביע, גג, גד, גדוד, גדולה, גדי, גדיש, גדיל, זה, גוא, גוה, גוז, גוים, גוני, גזז, גזרה, גיח, גיל, גלח, גליון, גלע, גמא, גמול, גמולה, גן, גנבה, גנז, געל, געש, גפן, גרה, גרם, גרס, גרשום, גשורי, גשם, גשן, דבה, דבורה, דביר, דבשת, דדה, דומה, דחף, דחק, דין, דישון, דלי, דמות, דעך, דפק, דק, דקק, דרום, דשא, הא, הגרי, הדורם, הוד, הוה, הוי, הון, היכל, הלאה, הלולים, הלם, הנחה, הסה, הר, זאב, זבד, זבוד, זבל, זבח, זבי, זהב, זו, זיד, זר, זרר, זחל, זיז, זך, זמורה, זמיר, זמר, זנח, זעק, זקף, זקק, זרם, זרק, חג, חגב, חגי, חדד, חוב, חומה, חוף, חורם, חותם, חזקה, חח, חטאה, חטב, חידה, חיצון, חירם, חלאה, חלד, חלי, חלמות, חלקלק, חלש, חמד, חמור, חמל, חמץ, חמק, חמש, חנך, חנק, חסה, חסידה, חסם, חסן, חפז, חפצי בה, חצי, חצר, חקה, חרבה, חרון, חרט, חריץ, חרך, חרץ, חרר, חשבון, חשׁה, חשׁל, חשמל, חשׂף, חת, חתה, חתר, טבור, טבחה, טבע, טבעת, טחות, טחן, טחרים, טלא, טלל, טען, טף, טפח, טרד, טרף, יאזניה, יאשׁ, יבב, יבל, יגיע, יגע, יהוד, יהוחנן, יהויקים, יהויריב, יהושפט, יהואחז, יובל, יהוזבד, יון, יונה, יורה, יזרחיה, יחזקיה, יחם, יליד, לעע, ימנה, ימר, יסוד, יען, יעף, יפח, יפע, יפתח, יצהר, יצוע, צחר, יצע, יצרי, יצת, יקב, יקיר, יקץ, ירח, ירט, יריב, ירקון, ירקרק, ישוי, ישוע, ישע, כבה, כבודה, כבר, כברה, כהן, כנניה, כוס, כוש, כושי, כח, כלב, כלוב, כלח, כלי, כליון, כליל, כלם, כמהם, כמר, כנה, כנס, כנען, כנעני, כנף, כנשׁ, כסלה, כסף, כעס, כפה, כפור, כפל, כרוב, כרמי, כרתי, כשדים, כשׁף, כשרון, כתרת, לוט, לבונה, לבנה, לבני, להבה, לוח, לוי, לחי, לחך, לט, לטאה, לעג, לענה, לפיד, לפת, לקט, לשד, לשם, מאה, מום, מאור, מאר, מבחר, מגדל עדר, מגור, מדבר, מדי, מדין, מדמנה, מדע, מהלך, מהפכת, מהרה, מוסדה, מופת, מוצאה, מורא, מורד, מורש, מורשה, מושי, מזוזה, מזור, מזח, מזמה, מזער, מחברת, מחברות, מחבת, מחול, מחיר, מחלי, מחלקת, מחמד, מחנה, מחסה, מחסור, מחצית, מחר, מחשבה, מטע, מיכאל, מיכה, מיכיהו, מכאוב, מכון, מכונה, מכך, מכשלה, מכתב, מכתש, מלאים, מלאכה, מלאת, מלבן, מלוא, מלוכה, מליצה, מלכו, מלכות, ממכר, ממלכה, ממשל, מן, מנון, מנשה, מס, מסגר, מסגרת, מסך, מסע, מסר, מעבר, מעדנות, מעוז, מעכה, מעלל, למען, מעצור, מער, מערב, מערה, מערכת, מעשר, מפל, מפלת, מפרש, מצה, מצולה, מצורה, מצעד, צעירה, מצרים, מקבת, מקדש, מקרה, מקשה, מרא, מראה, מרבה, מרד, מרה, מרחב, מריבה, מרכב, מרץ, מרק, מרקחה, מררה, מררי, משובה, משלחת, משמה, משמן, משמע, משמעת, משפתים, משש, מתוק, מתכנת, מתק, נאה, נאוה, נבוב, נבו, נבט, נבלה, נגב, נגד, נגה, נגיד, נגן, נגף, נדבה, נדה, נדיב, נדיבה, נדף, נהלל, נהמה, נהר, נוא, ניב, נולו, נועדיה, נזה, נזל, ניד, נידה, ניר, נכל, נסך, סלק, נעים, נעל, נערה, נפה, נץ, נצץ, נקיון, נר, נשב, נשיא, נשמה, נתיב, נתץ, סביב, סגלה, סופה, סין, סכל, סלה, סנואה, סעיף, ספן, סר, סרה, סרח, סרוח, סריס, סרן, סתם, עבודה, עבור, עברי, עגב, עדה, עדות, עדין, עדן, עוגב, עויל, עול, עוץ, עוק, עור, עזוז, עזר, עט, עטרה, עיט, עים, עיף, עכס, עלי, עמם, עמר, עני, ענף, ענק, ענשׁ, עצם, עצר, עצרה, עקלקל, ער, ערד, ערום, ערי, ערלה, ערער, ערר, עשׁ, עשירי, עתד, עתוד, עתיד, עתיק, פגר, פוך, פור, פושׁ, פח, פלגה, פלדה, פלה, פלני, פלטי, פלך, פס, פצח, פצל, פרז, פריץ, פרעשׁ, פשת, פת, צאן, צב, צבה, צבוע, צבי, צבע, צבעים, צדה, צדקה, צהל, צאה, צוף, צוץ, צח, ציד, ציה, צלה, צמיד, צמים, צן, צנה, צנור, צנח, צנף, צעדה, צעק, צער, צפוני, צפיה, צפירה, צפרן, צרדה, צרה, קבורה, קבל, קבר, קדח, קדיש, קהה, קהל, קוה, קטר, קטרת, קינה, קל, קללה, קלס, קלע, קמט, קמץ, קנאה, קנין, קסם, קצב, קציעה, קצף, קצת, קר, קרחת, קריות, קרעים, קרקע, קרש, קשח, קשקשת, קששׁ, ראי, ראשון, רדד, רדה, רדם, רהב, רוד, רויה, רוע, רזה, רזם, רחוב, רחבות, רחל, רחף, רחץ, ריבה, רכל, רכלה, רמיה, רמס, רסיס, רעב, רעו, רעות, רעיון, רעל, רעמה, רעץ, רפאים, רצח, רצף, רצפה, רקב, רקה, רקח, רקם, רקמה, רתק, שאלה, שארית, שבוע, שבועה, שבי, שביה, שבכה, שבץ, שברון, שברים, שגע, שד, שדי, שדרה, שהם, שובב, שוחה, שוני, שוף, שוק, שרק, שחה, שחוק, שחית, שטה, שטם, שטן, שטנה, שטף, שיבה, שיג, שיד, שכיר, שכר, שכרון, של, שלו, שלוחים, שלישי, שליט, שלכת, שלמה, שלף, שמאל, שמח, שמים, שמיני, שמלה, שמנה, שמעא, שנא, שעירה, שעל, שפה, שפן, שפעה, שפר, שפרה, שפתים, שק, שקוי, שקץ, שרב, שרג, שרה, שרט, שריד, שרע, שרץ, שרקה, שרר, שתת, שתי, שתק, תאב, תאוה, תואמם, תאר, תבואה, תבור, תהו, תהום, תוב, תועה, תחמס, תחש, תיכון, תימא, תימן, תכנית, תל, תלאה, תלה, תלפיות, תלת, תמה, תמר, תמרוק, תמרורים, תנין, תנה, תנופה, תנור, תנשמת, תעודה, תעלה, תעלולים, תעלמה, תער, תפוח, תפף, תפת, תרומה, תרע, תרשיש, תשע, ἀβραάμ, ἀγαθωσύνη, ἀγαπάω, ἀγάπη, ἄγγελος, ἁγιωσύνη, ἁγνίζω, ἀγνοέω, ἀγνωσία, ἀγοράζω, ἀγοραῖος, ἀγρυπνέω, ἀγών, ἀγωνίζομαι, ᾅδης, ἄδικος, ἀδόκιμος, ἀδύνατος, ἀήρ, ἀθέμιτος, ἀθετέω, ἀθέτησις, αἴνιγμα, αἴτιος, αἰώνιος, ἄκακος, ἄκαρπος, ἀκαταστασία, ἀκροβυστία, ἄκρον, ἀλαλάζω, ἀληθινός, ἅλλομαι, ἄλογος, ἅλυσις, ἅλων, ἀλώπηξ, ἅμα, ἁμαρτία, ἀμφιέννυμι, ἄμωμος, ἀναβλέπω, ἀναγκαῖος, ἀναδείκνυμι, ἀναδέχομαι, ἀναζάω, ἀνάθεμα, ἀναθεωρέω, ἀνακάμπτω, ἀνάκειμαι, ἀναλύω, ἀναμιμνῄσκω, ἀναξίως, ἀναπέμπω, ἀναπίπτω, ἀνάστασις, ἀναστρέφω, ἀνάψυξις, ἄνεσις, ἀνέχω, ἀνήρ, ἄνοια, ἀνορθόω, ἀνταποδίδωμι, ἀνταπόδομα, ἀνταποκρίνομαι, ἀντίδικος, ἀντιλαμβάνω, ἀνυπότακτος, ἄνω, ἀνώτερος, ἄξιος, ἀπαγγέλλω, ἀπείθεια, ἄπειμι, ἀπεῖπον, ἀπεκδέχομαι, ἀπέναντι, ἁπλότης, ἁπλοῦς, ἀποβαίνω, ἀποβάλλω, ἀπογίνομαι, ἀποδεκατόω, ἀποδιορίζω, ἀποθνῄσκω, ἀποκαθιστάνω, ἀποκρίνομαι, ἀποκτείνω, ἀποκυέω, ἀπολογία, ἀποπλανάω, ἀποπνίγω, ἀπόστολος, ἀποφέρω, ἀποψύχω, ἀπρόσκοπος, ἀπωθέω, ἀπώλεια, ἄρα, ἄργυρος, ἄρειος πάγος, ἀρεστός, ἀρετή, ἀριστάω, ἄριστον, ἀρκέω, ἀρνίον, ἁρπαγή, ἁρπαγμός, ἀρχηγός, ἀρχιερεύς, ἀσάλευτος, ἄσπιλος, ἀστατέω, ἀστραπή, ἄστρον, ἀσχημοσύνη, ἀτιμάζω, ἄτοπος, αὐλή, αὐτάρκεια, ἀφαιρέω, ἄφεσις, ἀφόβως, ἀφοράω, ἀφορμή, ἄφωνος, ἀχρεῖος, βαθύς, βαπτισμός, βάρος, βασιλεία, βασιλικός, βασκαίνω, βατταλογέω, βῆμα, βιάζω, βίος, βλαστάνω, βλασφημία, βοήθεια, βουλεύω, βουλή, βούλημα, βούλομαι, βραχίων, βρέφος, βρέχω, βρύχω, βρῶμα, βυθίζω, γαζοφυλάκιον, γάμος, γάρ, γέννημα, γεύομαι, γραμματεύς, γράφω, γυμνάζω, γυμνός, γυνή, δαιμόνιον, δεῖ, δεκατόω, δεκτός, δεσπότης, δεῦρο, δεύτερος, δηλόω, διαγγέλλω, διαγινώσκω, διαίρεσις, διάκονος, διάκρισις, διαλέγομαι, διαλογίζομαι, διανέμω, διανύω, διασαφέω, διασκορπίζω, διασῴζω, διατάσσω, διδασκαλία, διδαχή, διερμηνεύω, διθάλασσος, δικαίωσις, δίκη, διόρθωσις, διότι, δίς, διχοτομέω, διψάω, δόγμα, δοκιμάζω, δοκίμιον, δοῦλος, δουλόω, δρέπανον, δρόμος, δώδεκα, δῶμα, ἑαυτοῦ, ἐάω, ἐγγίζω, ἐγκόπτω, ἔθνος, εἴδωλον, εἰρήνη, εἰσάγω, εἴσοδος, εἶτα, ἐκδημέω, ἐκδιώκω, ἐκεῖνος, ἐκζητέω, ἐκκλησία, ἐκκόπτω, ἐκκρεμάννυμι, ἐκλογή, ἐκλύω, ἑκουσίως, ἔκπαλαι, ἐκπορεύομαι, ἔκστασις, ἐκτείνω, ἐκτενής, ἐκτενῶς, ἐκτίθημι, ἐκτρέφω, ἐλαία, ἐλαττόω, ἐλαφρός, ἐλεημοσύνη, ἐλεύθερος, Ἕλλην, Ἑλληνίς, ἐλλογέω, ἐλπίς, ἐμβαίνω, ἐμβλέπω, ἐμμένω, ἐμπίπτω, ἐμπορεύομαι, ἐμφανής, ἔναντι, ἐνδείκνυμι, ἐνδημέω, ἔνδοξος, ἐνεδρεύω, ἐνισχύω, ἔννοια, ἔννομος, ἐνοχλέω, ἐντεῦθεν, ἔντιμος, ἐντός, ἐντρέπω, ἔντρομος, ἐντυγχάνω, ἐντυλίσσω, ἐνώπιον, ἐξακολουθέω, ἐξαλείφω, ἐξανίστημι, ἐξαποστέλλω, ἐξαρτίζω, ἔξεστι, ἐξετάζω, ἐξηγέομαι, ἔξοδος, ἐξωθέω, ἐπαγγελία, ἐπαγγέλλομαι, ἔπαινος, ἐπανάγω, ἐπαναπαύομαι, ἐπαρκέω, ἐπειδή, ἐπεκτείνομαι, ἐπιβαίνω, ἐπίγειος, ἐπιδείκνυμι, ἐπιδέχομαι, ἐπιδίδωμι, ἐπιζητέω, ἐπιθυμέω, ἐπιθυμία, ἐπιλανθάνομαι, ἐπιλέγω, ἐπιλύω, ἐπιμένω, ἐπιορκέω, ἐπιούσιος, ἐπιποθέω, ἐπίσκοπος, ἐπίσταμαι, ἐπιστολή, ἐπιστροφή, ἐπισυνάγω, ἐπισυναγωγή, ἐπίστασις, ἐπιταγή, ἐπιτιμάω, ἐπίτροπος, ἐπιτυγχάνω, ἐπιφαίνω, ἐπιχορηγέω, ἐποικοδομέω, ἐργάτης, ἔργον, ἐρεθίζω, ἐρήμωσις, ἐριθεία, ἔρις, ἐρωτάω, ἔσχατος, ἔσω, ἔτι, ἔτος, εὐγενής, εὔθετος, εὐθύνω, εὐκαιρέω, εὐλαβέομαι, εὐνουχίζω, εὐπορία, εὐπρόσδεκτος, εὐσεβέω, εὐσχημόνως, εὐσχήμων, εὐχαριστέω, εὐχάριστος, εὐχή, εὔχομαι, Ἐφέσιος, ἔχιδνα, ζάω, ζηλωτής, ζημιόω, ζήτησις, ζυγός, ζύμη, ζωννύω, ζῳογονέω, ζῷον, ἡγεμών, ἤδη, ἡδονή, ἡλίκος, ἐγώ, ἠχέω, ἦχος, θάπτω, θαῦμα, θαυμάζω, θεάομαι, θέατρον, θεῖος, θεμελιόω, θεραπεία, θεραπεύω, θηλάζω, θήρα, θησαυρίζω, θιγγάνω, θορυβέω, θόρυβος, θριαμβεύω, θυμίαμα, θυμομαχέω, θυμός, θύω, θώραξ, ἱερός, ἱεροσυλέω, ἱερόσυλος, ἱλάσκομαι, ἱλαστήριος, ἵλεως, ἱμάς, ἱμάτιον, ἰός, Ἰούδας, ἰσχυρός, καθαίρεσις, καθαίρω, καθεύδω, κάθημαι, καθό, καθότι, Καισάρεια, καίω, κἀκεῖθεν, κακοποιέω, κακόω, καλύπτω, κάμνω, κανών, καρποφορέω, καταβολή, κατακλίνω, κατακυριεύω, κατάλυμα, καταπατέω, καταπαύω, καταπονέω, κατάρα, καταστροφή, κατάσχεσις, καταχράομαι, κατέναντι, κατενώπιον, κατευθύνω, κατηχέω, κατοπτρίζω, καύχησις, κενόω, κεφάλαιον, κιβωτός, κινδυνεύω, κλάω, κληρονομέω, κληρονομία, κλῆσις, κλητός, κοιμάομαι, κοινόω, κόκκινος, κολαφίζω, κονιάω, κόπος, κόπτω, κορέννυμι, κόσμιος, κοσμοκράτωρ, κράσπεδον, κραταιόω, κράτος, κραυγή, κρείττων, κριτήριον, κυκλόθεν, κυριότης, κυρόω, κύων, κωφός, λαλέω, λειτουργέω, λῃστής, λιμός, λόγιος, λογισμός, λοιμός, λυμαίνω, λυπέω, μάγος, μαθητεύω, μαθητής, μακροθυμέω, μακρός, μαλακός, μᾶλλον, μανθάνω, μαρτυρέω, μαρτύριον, μαρτύρομαι, μαστιγόω, μάστιξ, μεγαλειότης, μεγαλοπρεπής, μεγαλωσύνη, μεθύω, μέν, μέριμνα, μερίς, μερισμός, μέσος, μεστός, μεταβαίνω, μετάθεσις, μεταλαμβάνω, μεταμέλομαι, μεταξύ, μετασχηματίζω, μετρέω, μέτρον, μέχρι, μηδέ, μήτηρ, μιαίνω, μισθός, μνεία, μνημεῖον, μόνος, μορφή, μύλος, μύριοι, μωρός, Μωϋσῆς, ναός, νέκρωσις, νέος, νήφω, νόημα, νομή, νομίζω, νότος, νουθεσία, νοῦς, νύμφη, νῦν, νυνί, νύξ, νωθρός, ξενία, ξενίζω, ὅδε, ὁδηγέω, ὀδυνάω, ὅθεν, οἰκέω, οἰκοδομέω, οἶνος, ὀκνηρός, ὄλεθρος, ὅλος, ὅλως, ὁμοιόω, ὀνειδίζω, ὀξύς, ὀπίσω, ὅπλον, ὅρασις, ὀργή, ὀρθός, ὄρθρος, ὁρίζω, ὁρμή, ὀρφανός, ὁσιότης, ὅτε, οὐ, οὗ, οὐδέ, οὖν, οὐράνιος, οὕτω, ὀφειλή, ὄφις, ὄχλος, ὄψιος, ὄψις, πάθημα, παιδευτής, παίω, παλαιότης, παλαιόω, παλιγγενεσία, παντελής, πάντοθεν, πάντως, παραβαίνω, παραδέχομαι, παράδοξος, παράκλησις, παράκλητος, παραλύω, παραμένω, παράσημος, παρασκευάζω, παρατηρέω, παρεμβολή, παρηγορία, παροικέω, παροιμία, παροξυσμός, παρουσία, παρρησιάζομαι, πάσχω, πατάσσω, πατριά, Παῦλος, παύω, πεινάω, πειρασμός, πέρας, περιάγω, περιβάλλω, περιβόλαιον, περίεργος, περιέρχομαι, περιζώννυμι, περιΐστημι, περιούσιος, περιποιέω, περιποίησις, περισσεία, περιτίθημι, περιτομή, πετεινός, πηλίκος, πιάζω, πικραίνω, πικρία, πικρός, πίμπρημι, πιότης, πλεονεξία, πλέω, πλῆθος, πλησίον, πλούσιος, πλουσίως, πλοῦτος, πνοή, ποιητής, ποίμνη, πολεμέω, πόλις, πολιτεία, πονηρία, πόνος, πορεία, πόρρω, πόρρωθεν, πορφυροῦς, πόσις, ποτέ, ποτίζω, πού, ποῦ, πραιτώριον, πρᾶξις, πρεσβυτέριον, προβαίνω, προβλέπω, προγινώσκω, πρόγνωσις, προγράφω, προηγέομαι, πρόθεσις, πρόκειμαι, προλαμβάνω, προνοέω, προοράω, προπέμπω, προσάγω, προσανατίθημι, προσδοκάω, προσευχή, προσκαλέω, πρόσκομμα, προσκοπή, προσκυνέω, προσμένω, προσπίπτω, προστάσσω, προσφωνέω, προσψαύω, προτίθημι, πρόφασις, προφητεία, πρωϊνός, πτέρνα, πτῶσις, πυκνός, πύλη, πυλών, πυνθάνομαι, ῥίζα, ῥυπαρός, ῥώννυμι, Σαλήμ, σαλπίζω, σαπρός, σέβασμα, σεβαστός, σεισμός, Σιδώνιος, σιτευτός, σκάνδαλον, σκηνή, σκιρτάω, σκληρύνω, σκολιός, σκόλοψ, σκορπίζω, σκοτίζω, σκοτόω, σκύλλω, σύ, σοφίζω, σοφός, σπεκουλάτωρ, σπερμολόγος, σπιλάς, σπουδαίως, στέλλω, στενάζω, στερεός, στεφανόω, στηριγμός, στίγμα, στοιχέω, στράτευμα, στρατεύω, στρατηγός, στρατιά, στρατολογέω, στρωννύω, στῦλος, συγκαθίζω, συγκλείω, συγκοινωνός, συγκρίνω, συζητέω, συμβουλεύω, συμβούλιον, συμπληρόω, συμπορεύομαι, συμφέρω, συμφωνέω, σύν, συναλίζομαι, συναρπάζω, σύνδεσμος, συνέδριον, σύνεσις, συνίημι, συντηρέω, συντρέχω, σύντροφος, σύρω, συστρέφω, συστροφή, σφαγή, σχῆμα, σχίζω, σχίσμα, σχολάζω, σωρεύω, σωτηρία, σωφρονέω, σωφρονισμός, σωφροσύνη, ταμεῖον, ταπείνωσις, ταράσσω, τάραχος, ταχέως, ταχινός, ταχύς, τελειότης, τελείωσις, τηλικοῦτος, τίκτω, τίμιος, τὶς, τίς, τοιοῦτος, τράχηλος, τρέμω, τρίτος, τρόπος, τροχός, τυγχάνω, τύπτω, τυφλόω, ὑβρίζω, ὑβριστής, ὑγιαίνω, ὑγιής, ὕλη, ὑπακούω, ὑπαντάω, ὑπεραίρω, ὑπεράνω, ὑπερέχω, ὑπερπερισσεύω, ὑπηρετέω, ὑποδείκνυμι, ὑπομιμνῄσκω, ὑπόστασις, ὑποστέλλω, ὑποτάσσω, ὑποτίθημι, ὑπωπιάζω, ὕστερος, ὕψιστος, ὑψόω, ἐσθίω, φανερός, φανερόω, φανερῶς, φείδομαι, φημί, φθόγγος, φιλανθρωπία, φιλέω, Φίλιππος, φραγμός, φρέαρ, φρόνησις, φύραμα, φυσιόω, φύσις, φωστήρ, φωτεινός, φωτίζω, φωτισμός, χαίρω, χαλεπός, χαρά, χάραγμα, χάριν, χεῖλος, χείμαρρος, χειμών, χειροτονέω, χιτών, χοϊκός, χολή, χορτάζω, χόρτος, χρεία, χρῆμα, χρηματίζω, χρηστότης, χρονίζω, χρυσός, χωρίς, ψηλαφάω, ψηφίζω, ψωμίζω, ὧδε, ὠδίν, ὠδίνω, ὡραῖος, ὡσεί, ὠφελέω, אבגתא, אבדה, אבדון, אבדן, אבי, אבוי, אבוס, אבטיח, אביאסף, אביגיל, אבידן, אבידע, אביה, אביהוא, אביהוד, אבי העזרי, אביון, אביטוב, אביטל, אביים, אבימאל, אבינעם, אביסף, אבי עלבון, אבישג, אבישוע, אבישור, אביתר, אבך, אבל בית מעכה, אבל השטים, אבל כרמים, אבל מחולה, אבל מים, אבל מצרים, אבנה, אבן העזר, אבנט, אבנר, אבס, אבאבעה, אבץ, אבצן, אבקה, אברהם, אברך, אברם, אבת, אגע, אגג, אגגי, אגוז, אגור, אגורה, אגל, אגלים, אגן, אגף, אגר, אגרה, אגרטל, אגרף, אגרת, אד, אדב, אדבאל, אדד, אדו, אדון, אדוריים, אדליא, אדום, אדמי הנקב, אדומי, מעלה אדמים, אדמוני, אדמתא, אדן, אדן, אדני בזק, אדני צדק, אדניקם, אדנירם, אדרגזר, אדרזדא, אדרכון, אדורם, אדרמלך, דוש, אהבה, אהד, אהה, אהוא, אהלה, אהלאב, אהליבה, אהליבמה, אהלות, אהרן, או, אואל, אוביל, אובל, אוד, אוזי, אוזל, אוי, אוי, אויה, אויל, אויל מרודך, אול, אילם, אולת, אומר, אונו, אונן, אופז, אוריה, אזא, אזבי, אזדא, אזי, אזכרה, אבן האזל, אזן שארה, אזנות תבור, אזניה, אזקים, אזרוע, אזרחי, אחבן, אחו, אהוד, אחוח, אחוחי, אחומי, אחות, אחזה, אחזי, אחזם, אחזת, אחי, אחי, אחים, אחידה, אחיה, אחיהוד, אחיו, אחיחד, אחיטוב, אחילוד, אחימות, אחימלך, אחימן, אחימעץ, אחין, אחינדב, אחינעם, אחיסמך, אחיעזר, אחיקם, אחירם, אחירע, אחישחר, אחישר, אחיתפל, אחלב, אחלי, אחלמה, אחמתא, אחסבי, אחרח, אחרחל, אחרי, אחרין, אחרנית, אחשדרפן, אחשורוש, האחשתרי, אחשתרן, אטון, אטר, אטר, איבה, איד, איוב, איזבל, איכה, איכבוד, אילה, אילון, אילון בית חנן, אילות, איל פארן, איום, אימים, איעזר, איעזרי, איש בושת, אישהוד, אישון, איתי, אתיאל, אתמר, אכד, אכזב, אכזיב, אכזר, אכזרי, אכזריות, אכילה, אכיש, אכף, אכר, אכשף, אלה, אלגביש, אלגומין, אלדד, אלדעה, אלוה, אלול, בכות, אלני, אלוש, אלזבד, אלח, אלחנן, אליתא, אלידע), אליה, אליהו, אליחבא, אליחרף, אלימלך, אלין, אליסף, אליעני, אליעם, אליפל, אליפלהו, אליצור, אליקא, אליקים, אלישבע, אלישה, אלישוע, אלישיב, אלישע, אלישפט, אלך, אלמגים, אלמה, אלמודד, אלמון, אלמוני, אלמלך, אלמן, אלמנה, אלמנות, אלנעם, אלסר, אלעד, אלעדה, אלעוזי, אלעזר, אלעלה, אלעשה, אלפעל, אלץ, אלקום, אלקשי, אלתולד, אלתקא, אלתקן, אמוץ, אמי, אמיר, אמל, אמלל, אמם, אמנון, אמנם, אמצה, אמצי, אמציה, אמרה, אמרי, אמרפל, אמתחת, אמתי, אימתני, אנא, אנחה, אנחרת, אניה, אניעם, אנכי, אנך, אנן, אנף, אנפה, אנק, אנתון, אסא, אסוך, אסון, אסיף, אסם, אסנפר, אסנת, אספה, אספסף, אספתא, אסר חדן, אסתר, אפד, אפדה, אפדן, אפוא, אפיח, אפיל, אפים, אפל, אפלה, אפלל, אפן, אפס דמים, אפע, אפעה, אפקה, אפר, אפרח, אפריון, אפדה, אפרסי, אפרת, אפרתה, אצבון, אצליהו, אצם, אצעדה, אקדח, אקו, ארא, אראל, ארב, ארבה, ארבות, ארבי, ארגב, ארגז, ארגמן, ארד, ארדון, ארדי, ארה, ארוד, ארומה, ארון, ארונה, ארוז, ארז, ארזה, ארחה, ארידתא, אריוך, אריסי, ארוחה, אריך, ארכה, ארכוי, ארכי, ארם צובא, ארמון, ארמי, ארמית, ארם נהרים, ארמני, ארנון, ארנן, ארפד, ארפכשד, ארצא, ארק, ארשת, ארתחשסתא, אשבל, אשבלי, אשבן, אשבעל, בית אשבע, אש, אשדוד, אשדודי, אשדודית, אשחור, אשיה, אשימא, אשישה, אשכנז, אשכר, אשל, אשמן, אשנב, אשנה, אשען, אשף, אשפנז, אשפר, אשקלון, אשקלוני, אשראל, אשראלה, אשרי, תאשור, אשריאלי, אשרן, אשתאל, אשתאלי, אשתדור, אשתון, אתבעל, אתון, אתיק, אתם, אתנה, אתני, אתנן, אתר, אתרים, באתר, באה, באיש, באר אילים, בארא, בארה, בארות, בארת בני יעקן, בארתי, באושים, באשה, בבה, בבי, בבל, בג, בגדות, בגוי, בגתא, בגתן, בדד, בדיה, בדיל, בדלח, בדן, בדק, בדקר, בהו, בהט, בהילו, אבן בהן בן ראובן, בהלה, בהמות, בהן, בהק, בהרת, בוזה, בוי, בוך, בונה, בוץ, בוצץ, בוקר, בז, בזה, בזז, בזיון, בזיותיה, בזק, בזר, בזתא, בחון, בחור, בחורים, בחיר, בחל, בחרומי, בטה, בטחה, בטנים, בי, בינה, בית און, בית אל, בית ארבאל, בית בראי, בית ברה, בית גדר, בית גמול, בית דבלתים, בית דגון, בית האלי, בית האצל, בית הגלגל, בית הישימות, בית הכרם, בית הלחמי, בית המרכבות, בית העמק, בית הערבה, בית הרם, בית הרן, בית השטה, בית השמשי, בית חגלה, בית חורון, בית כר, בית לבאות, בית לעפרה, בית מלוא, בית נמרה, בית עדן, בית עזמות, בית ענות, בית ענת, בית עקד, בית פלט, בית פעור, בית פצץ, בית צור, ארם ביתרחוב, בית רחוב, בית רפא, בית שאן, בית תפוח, ביתן, בכה, בכור, בכורים, בכורה, בכורת, בכים, בכירה, בכית, בכרה, בכרו, בכרי, בל, בלאדן, בלג, בלגי, בלדד, בלהה, בלו, בלוי, בלטשאצר, בלאשצר, בליל, בלם, בלס, בלעי, בלק, בלשאצר, בלשן, במהל, במות, במות בעל, בן אוני, בן גבר, בן דקר, בן הדד, בן זוחת, בנוי, בןחור, בן חיל, בן חנן, בןחסד, בני, בני ברק, בניה, בניהו, בןימיני, בן עמי, בני יעקן, בנים, בנינו, בנס, בנעא, בסודיה, בסי, בסר, בעור, בעות, בעז, בעיר, בעל ברית, בעל גד, בעל המון, בעל חנן, בעל חצור, בעל חרמון, בעלות, בעלידע, בעליה, בעל מעון, בעל פעור, בעל פרצים, בעל צפן, בעל שלשה, בעלי יהודה, בעליס, בעלת, בעל תמר, בעלת באר, בען, בענא, בערא, בערה, בעשא, בעשיה, בעשתרה, בעתה, בץ, בצי, בציר, בצלאל, בצק, בצקת, בצרת, בקבוק, בקבק, בקבקיה, בקבקר, בקי, בקיהו, בקעה, בקרה, בקרת, בקשה, בראדך בלאדן, בראיה, ברבור, ברד, ברוש, ברות, ברזית, ברזל, ברחמי, ברי, ברים, ברמים, בריאה, בריה, בריעי, ברית, ברכאל, ברם, ברע, ברקוס, ברקן, ברקת, ברשע, בשור, בשלם, בשמת, בשן, בשס, בתה, בתול, בתולה, בתיה, בתק, בת רבים, בת שוע, גא, גאואל, גאיון, גבא, גבהות, גבול, גבולה, גבור, גבח, גבי, גבים, גביר, גבלות, גבלי, גבנה, גבנן, גבע, גבעון, גבעוני, גבעל, גבעתי, גבריאל, גבתון, גדגדה, גדה, גדודה, גדופה, גדיאל, גדיה, גדלתי, גדעון, גדעם, גדעני, גדף, גדרות, גדרי, גדרתי, גדרתים, גהה, גהר, גוג, גוד, גוזל, יגב, גוזן, גוי, גויה, גולה, גולן, גומץ, גוע, גוף, גור בעל, גוש, גזה, גזוני, גזית, גזל, מעלה גור, גזלה, גזם, גזע, גחון, גחם, גחר, גיד, גוח, גיחון, גיחזי, גילה, גילני, גינת, גיר, גישן, גלב, גלבע, גלו, גלול, גלום, גלות, גלילה, גלילות, גלים, גלית, גללי, גלם, גלמוד, גלעד, גלעדי, גלש, גמד, גמדים, גמזו, גמלי, גמליאל, גמריה, גנבת, גנה, גנן, גנתון, געה, גער, געתם, גפר, גפרית, גר, גרב, גרגר, גרגרת, גרגשי, גרד, גרות, גרז, גרזים, גרזן, גרמי, גרף, גרשה, גרשון, גרשני, גשור, גשמו, גשפא, גשש, גת החפר, גתי, גת רמון, גתים, גתית, גתר, דא, דאב, דאבה, דאבון, דאג, דאגה, דאה, דבא, דבב, דביונים, דואג, דבלה, דבלים, דברות, דברי, דברת, דבש, דגה, דגון, דגן, דגר, דד, דדן, דדני, דהם, דהר, דדוהו, דהרה, דוב, דוגה, דודאים, דודו, דודי, דוח, דוי, דוך, דוכיפת, דומיה, דומם, דוץ, דורא, דחה, דחוה, דחי, די זהב, דיבון, דיג, דיה, דימון, דימונה, דינה, דיניא, דיק, דיש, דישן, דך, דכי, דכן, דכר, דלח, דלילה, דלית, דלען, דלף, דלפון, דלקת, דם, דמיון, דממה, דמן, דמנה, דמע, ארם דמשק, דמעה, דמשק, דן, דנה, דנהבה, דני, דן יען, דניאל, דע, דעואל, דפקה, דקלה, דקר, דר, דראון, דרדע, דרדר, דריוש, דרכמון, דרע, דרקון, דת, דתא, דתן, האח, הבר, הגות, הגי, הגיג, הגינה, הגר, הד, הדבר, הדד רמון, הדדעזר, הדה, הדו, הדי, הדך, הדם, הדס, הדסה, הדרה, הה, הו, הוא, הודוה, הודויה, הודויהו, הודיה, הוהם, הומם, הושמע, הושע, הותיר, הזה, הי, הידד, הידות, הילל, הימם, הימן, הין, הכר, הכרה, הלא, הלז, הלזה, הלזו, הליך, הלמות, גיא המון גוג, הם, המונה, המלה, המן, המניך, המס, הנע, הפוגה, הפכה, הפכפך, הצלה, הצן, הרא, הראל, הרג, הרגה, הרה, הרהר, הרום, הרורי, הריסה, הריסות, הרם, הות, הרמון, הרן, הררי, השם, השמעות, התך, התלים, ודן, והב, וו, וזר, ויזתא, ולד, וניה, ופסי, ושני, ושתי, זבדיאל, זבוב, זבולון, זבולני, זבינא, זבן, זג, זד, זהיר, זהם, זוב, זוזים, זוחת, זוית, זול, זולה, זון, זוע, זועה, יזן, אבן הזחלת, זזא, זחח, זחלת, זידון, זיזה, זינא, זיע, זיף, זיפה, זיפי, זיקה, זית, זיתן, זכו, זכוכית, זכור, זק, זכי, זלות, זלזל, זלפה, זמזמים, זמירה, זמם, זמן, זמרי, זמרן, זן, זנוח, זנונים, זנות, זנק, זעון, זעיר, זעך, זעקה, זפרון, זפת, זרא, זרב, זרבבל, זרד, זרזיף, זרזיר, זרחי, זרחיה, זרמה, זרש, זרת, זתוא, זתם, זתר, חב, חבב, חבה, חבולה, חבור, חבורה, חבט, חביה, חביון, חבצלת, חבצניה, חבקוק, חברברות, חברה, חברון, חברוני, חברי, חברת, חבתים, חגא, חגבה, חגו, חגור, חגיה, חגית, חגלה, חד, חדוד, חדוה, חדיד, חדלי, חדק, חדקל, חדרך, חדשה, חדת, חובה, חוג, חוד, חוזי, חוט, יחט, חוי, חוילה, חום, חוס, חופם, חופמי, חורי, חורן, חושה, חושי, חושים, חזאל, חזו, חשם, חזיאל, חזיה, חזיז, חזיר, חזקי, חזקיה, חטבות, חטה, חטוש, חטיטא, חטיל, חטיפא, חטם, חטף, חטר, חיאל, חיות, חיים, חילם, חיץ, חירה, חיש, חכה, חכילה, חכים, חכליה, חכליל, חכלילות, חכמוני, חל, חלא, חלבה, חלבון, חלבנה, חלדה, חלדי, חלון, חלוף, חלושה, חלח, חלחול, חלחלה, חלט, חליה, חליל, חלילה, חליצה, חלכה, חלמיש, חלן, חלקי, חלקיה, חלקת, חלקת הצרים, חמאה, חמדה, חמדות, חמדן, חמה, חמואל, חמול, חמולי, חמון, חמוץ, חמוק, חמות, חמט, חמטה, חמיץ, חמלה, חמן, חמרן, חמת דאר, חמתי, חנדד, חנוך, חנון, חנות, חנט, חניאל, חניך, חנינה, חנית, חנכה, חנכי, חנמאל, חנמל, חננאל, חנני, חנניה, חנס, חנפה, חנתן, חסדיה, חסות, חסיד, חסיל, חסין, חסיר, חסל, חסף, חספס, חסרה, חף, חפא, חפזון, חפים, חפן, חפני, חפף, חפרי, חפרים, חפרפרה, חפשי, חצור, חצור חדתה, חצות, חצן, חצף, חצצון תמר, חצצר, חצר אדר, חצר גדה, מנחות, חצר התיכון, חצר סוסה, חצר סוסים, חצר עינון, חצרון, חצרוני, חצרות, חצרמות, חוקק, חצר עינן, חצר שועל, חקופא, חקר, חראים, חרבון, חר הגדגד, חרבונא, חרג, חרגל, חרדי, חרהיה, חרוזים, חרול, חרומף, חרחור, חרחס, חרחר, חרטם, חריט, חריף, חורנים, חריש, חרישי, חרמה, חרמון, חרן, חרני, חרנפר, חרסית, חרצב, חרצן, חרק, חררים, חרשא, נחר, חרשת, חרשת הגוים, חרת, חשבדנה, חשבה, חשבנה, חשבניה, חשוב, חשוך, חשופא, חשיף, חשכה, חשמון, חשמנה, חשן, חשוק, חשק, חשר, חשרה, חשש, חשתי, חתול, חתחת, חתי, חתך, חתל, חתלה, חתלן, חתמת, חתף, טאב, טב, טבול, טבחת, טבל, טבליהו, טבעות, טברמן, טבת, טהרה, טוב אדוניה, טוה, טוטפות, טוש, טות, טחה, טחון, טחנה, טיח, טיט, טין, טל, טלה, טלאים, טלטלה, טלם, טלמון, טמאה, טמה, טנא, טנף, טעה, טפחה, טפחים, טפל, טפסר, טפף, טפר, טפש, טפת, טרח, טרי, טרם, טרפה, טרפלי, יאב, איתון, יאה, יאיר, יארי, יאתרי, יבול, יבוס, יבוסי, יבחר, יבין, יבלעם, יבלת, יבם, יבנה, יבניה, יבק, יברכיהו, יבשה, יבשם, יגאל, יגבהה, יגדליהו, יגון, יגור, יגיעה, יגלי, יגר, ידאלה, שהדו, ידבש, ידד, ידדות, ידון, ידוע, ידותון, ידיד, ידידה, ידידיה, ידיה, ידלף, ידעיה, ידעני, יה, יהד, יהדי, יהואש, יהודה, יהודית, יהוה, יהוידע, יהויכין, יהוכל, יהונתן, יהועדה, יהועדן, יהוצדק, יהורם, יהושבע, יוסף, יהושע, יהיר, יהללאל, יהלם, יהץ, יואח, יוב, יוחא, יוכבד, יומם, יוני, יונק, יונקת, יוספיה, יועאלה, יועד, יועזר, יוקים, יורי, יושב חסד, יושביה, יושה, יושויה, יזיאל, יזיה, יזיז, יזליאה, יזע, יזרח, יזרעאל, יזרעאלי, יחדו, יחדיאל, יחדיהו, יחזיאל, יחזיה, יחזקאל, יחזרה, יחיאל, יחיאלי, יחיה, יחיל, יחלאל, יחלאלי, יחמור, יחמי, יחף, יחצאל, יחצאלי, יחש, יחת, יטבה, יטבתה, יטה, יטור, יין, יכיני, יכליהו, ילדות, ילון, ילל, יללה, ילפת, ילק, ילקוט, ימואל, ימימה, ימם, ימיני, ימלה, ימלך, ימני, ימנע, ימרה, ינה, ינוח, ינום, יניקה, ינשוף, יסודה, יסור, יסך, יסכה, יסמכיהו, יעבץ, יעדו, יעה, יעוץ, יעז, יעיר, יעזיאל, יעזיהו, יעזר, יעכן, יעלא, יעלה, יעלם, יעני, יעקב, יעקבה, יעקן, יערה, יערי ארגים, יערשיה, יעשי, יעשיאל, יפדיה, יפה פיה, יפו, יפיע, יפלט, יפלטי, יפעה, יפת, יוצר, יפתח אל, יצהרי, יצחק, יציא, יציב, יצקה, יצרים, יקבצאל, יקד, יקדה, יקדעם, יקה, יקום, יקוש, יקותיאל, יקטן, יקמיה, יקמעם, יקנעם, יקשן, יקתאל, יראה, יראון, יראייה, ירב, ירבעל, ירבעם, ירבשת, ירדן, ירואל, ירוח, ירוק, ירושל͏ם, ירחם, ירחמאל, ירחמאלי, ירחע, ירחו, יריאל, יריבי, יריעות, ירכה, ירמות, ירמי, ירמיה, ירע, ירפאל, ירק, ירקעם, ירשה, ישב בשבת, ישבאב, ישבח, ישבי בנב, ישבי לחם, ישבעם, ישבק, ישובי, ישבקשה, ישוה, ישוחיה, ישועה, ישח, ישט, ישי, ישימאל, ישימון, ישיש, ישישי, ישם, ישמא, ישמעאל, ישמעאלי, ישמרי, ישנה, ישעי, ישעיהו, ישפה, ישפן, ישראל, ישראלה, ישראלי, ישרון, ישש, יששכר, ית, יתום, יתלה, יתמה, יתניאל, יתנן, יתרה, יתרו, יתרון, יתרי, יתרן, יתרעם, יתרת, יתת, כאה, כבדת, כבון, כבל, כבשה, כבשן, כד, כדבה, כדכד, כדרלעמר, כה, כוב, בור עשן, כוה, כויה, כוכב, כומז, כון, כור, כורש, כושן, כושן רשעתים, כושרה, כות, כזבא, כזבי, כזיב, כחל, כיד, כידוד, כידון, כידור, כיון, כילף, כימה, כיס, כיר, כישור, ככה, כלאב, כלאים, כלחזה, כלבי, כלובי, כלוהו, כלולות, כלכל, כלמד, כלמות, כלנה, כמה, כמוש, כמן, כמס, כמריר, כנור, כנני, מרירי, כנעה, כנרת, כסוי, כסח, כסילות, כסלו, כסלון, כשדי, כסלות, כסלחים, כסלת תבור, כסם, כסמת, כסס, כספיא, כסת, כענת, כף, כפירה, כפירים, כפן, כפר העמנה, כפרת, כפש, כפת, כפתרים, כרבל, כרבלה, כרה, כרי, כרית, כריתות, כרכב, כרכמיש, כרכס, כרם, כרמיל, כרמלי, כרן, כרסם, כרעים, כרפס, כרר, כרש, כרשנא, כרתות, כשב, כשבה, כשד, כשה, כשיל, כשלון, כתבת, כתיים, כתית, כתל, כתליש, כתם, כתש, לא דבר, לא עמי, לא רחמה, לאל, לאם, לאמים, לבאות, לבוש, להטים, לבבה, לבט, לבנון, לג, לד, להבים, להג, להד, להם, להקה, לוב, לוד, לודים, לוחית, לוחש, לוטן, לויה, לויתן, לול, לון, לוש, לות, לזות, לח, לחום, לחמי, לחמס, לטושים, ליה, לילה, לילי, לילית, לולאה, ליש, לישה, לכה, לכיש, למואל, למך, לע, לעב, לעדה, לעדן, לעז, לעט, לפידות, לצון, לקום, לקחי, לקק, לקש, לשכה, לשן, לשע, לתך, מאבוס, מאומה, מאוס, מאורה, מאזנא, מאזנים, מאכל, מה, מאכלת, מאמץ, מאמר, מאן, מאפה, מאפל, מאפליה, מארב, מארה, מבדלה, מבוכה, מבול, מבוסה, מבוע, מבחור, מבט, מבטא, מבטח, מבליגית, מבנה, מבני, מבושים, מברח, מבשלות, מגביש, מגבלת, מגבעה, מגד, מגדו, מגדיאל, מגדל אל, מגדל גד, מגדנות, מגוג, מגורה, מגזרה, מגמה, מגנה, מגערת, מגפה, מגפיעש, מגרה, מגרון, מגרע, מגרפה, מגרש, מדבח, מדהבה, מדו, מדוחים, מדוע, מדור, מדורה, מדחה, מדחפה, מדינה, מדיני, מדכה, מדמן, המדתא, מדן, מדקרה, מדרגה, מדרך, מדרש, מדשה, למה, מה, מהומה, מהומן, מהיטבאל, מהל, מהלל, מהללאל, מהלמות, מהמר, מהפכה, מהר שלל חש בז, מהרי, מהתלה, מואב, מואבי, מוד, קיר מואב, מדעת, מוך, מולדה, מוליד, מוסב, מוסד, מוסר, מוסרה, מועדה, מועדיה, מועף, מועצה, מועקה, מיפעת, מץ, מוק, מוקדה, מוקש, מורג, מוריה, מורשת גת, מורשתי, קד, מושעה, מותר, מזג, מזה, מזו, מזון, משכות, מזל, מזמור, מזמרה, מזמרת, מזר, מזרה, מזרים, מזרע, מזרק, מח, מחגרת, מחוגה, מחוז, מחויאל, מחוים, מחזה, מחזיאות, מחי, מחידא, מחלה, מחלון, מחליים, מחלפה, מחלצות, מחלקה, מחלת, מחלתי, מחנה דן, מחנים, מחנק, מחסום, מחסיה, מחצב, מחק, מחקר, מחראה, מחרשה, מחרת, מחשף, מחת, מחתרת, מטאטא, מטבח, מטוה, מטיל, מטמון, מטעם, מטפחת, מטר, מטרד, מטרי, מי, מי הירקון, מי זהב, מידבא, מידד, מיטב, מיכיה, מוסך, מיכל, מימין, מין, מישא, מישאל, מישך, מישע, מיתר, מכבנה, מכבני, מכבר, מכוה, מכורה, מכי, מכיר, מכירי, מכלול, מכלות, מכלל, מכלת, מכמן, מכמר, מכמרת, מכמש, מכמתת, מכנדבי, מכנה, מכנסים, מכס, מכסה, מכפלה, מכרה, מכרי, מכרתי, מכתה, מכתם, מלאה, מלאך, מלאכי, מלבוש, מלוח, מלון, מלונה, מלותי, מלחה, מלטיה, מלילה, מלכדת, מלכה, מלכי צדק, מלכי שוע, מלכיאל, מלכיאלי, מלכירם, מלכם, מלכת, מללי, מלץ, מלצר, מלק, מלקוש, מלקחים, מלתחה, ממגורה, ממד, ממוכן, ממות, ממזר, ממכרת, מתלעות, ממלכות, ממסך, ממר, ממרא, ממררים, ממשח, ממשק, ממתקים, מנא, מנגינה, מנדע, מנהג, מנהרה, מנוד, מנוסה, מנור, מנורה, מנזר, מנחם, מני, מנימין, מנין, מנית, מנלה, מנעול, מנעל, מנעמים, מנענעים, מנקית, מנשי, מסד, מסדרון, מסוכה, מסח, מסחר, מסכן, מסכנות, מסכנת, מסכת, מסלול, מסעד, מספד, מספוא, מספחה, מספחת, מספרת, מסרת, מסתור, מסתר, מעבד, מעבה, מעברה, מעדי, מעדיה, מעדנים, מעוג, מעוך, מעונתי, מעור, מעזיה, מענה, ארם מעכה, מעטה, מעטפת, מעי, מעיל, מעין, מעכתי, מעמד, מעמסה, מעמקים, מעץ, מעצבה, מעצד, עקרב, מעקשים, מערך, מערם, מערצה, מערת, מעשי, מעשקות, נף, מפגע, מפוח, מפח, מפים, מפיץ, מפלאה, מפלגה, מפלה, מפלט, מפלצת, מפלש, מפעל, מפץ, מפרץ, מפרקת, מפשעה, מפתח, מפתן, מצביה, מצהלה, מצוה, מצוק, מצוקה, מצח, מצחה, מצלה, מצלתים, מצנפת, מצע, מצפון, מצץ, מצר, מצרי, מצרף, מק, מקדה, מקהל, מקהלת, מקוה, מקום, מקח, מקחות, מקטר, מקטרת, מקלות, מקלעת, מקניהו, מקסם, מקץ, מקצוע, מקצועה, מרדך בלאדן, מראשות, מרב, מרבד, מרבץ, מרבק, מרגוע, מרשה, מרגלות, מרגמה, מרגעה, מרדות, מרדך, מרדכי, מרדף, מרוד, מרוז, מרוח, מרוץ, מרוקים, מרות, מרזח, מרח, מרחק, מרחשת, מרי, מריא, מריב בעל, מריה, מריות, מרים, מרירות, מרך, מרכלת, מרמס, מרנתי, מרס, מרסנא, מרע, מרעה, מרעלה, מרפש, מרצע, מרקח, מרקחת, מרשעת, מרתים, מש, משאב, משאון, משאל, משאלה, משארת, משבצות, משבר, משבת, משגב, משה, משואה, משואות, משובב, משוכה, משור, משוש, משח, משסה, משחה, משחק, משחר, משחת, משטוח, משטמה, משטר, משי, משיזבאל, משיח, משכיל, משכרת, משלוח, משלח, משלמות, משלמית, משלמת, משמנה, משמרה, משעול, משעי, משעם, משען, משענת, משפחה, משק, משקול, משקוף, משקלת, משקע, משרה, משרוקי, משרעי, משרפות, משרפות מים, משרקה, משרת, מתבן, מתושאל, מתושלח, מתח, מתי, מתם, מתן, מתנה, מתני, מתקה, מתרדת, מתתה, נא, נאד, נאם, נאף, נאץ, נאק, נאקה, נאר, נב, נבא, נבואה, נבוזראדן, נבוכדראצר, נבושזבן, נבות, נבזבה, נבח, נבחז, נביא, נביאה, נביות, נבך, נבלות, נבלט, נברשה, נבשן, נגהות, נד, נדביה, נדבך, נדדים, נדר, נה, נהה, נהי, נהם, נהק, נהרה, נודב, נוחה, ניבי, נוט, נום, נון, נוץ, נוש, נזיד, ניות, נין, נזם, נזק, נח, נחבי, נחום, נחומים, נחור, נחוש, נחושה, נחילות, נחיר, נחליאל, נחלמי, נחמה, נחמיה, נחמני, נחץ, נחרי, נחשון, נחשתא, נחשתן, נטיל, נטופה, נטופתי, נטיפה, נטישה, נטעים, ני, ניחוח, נינוה, ניסן, נכא, נכאת, נכד, נכו, נכסים, נכת, נלה, נמואלי, נמלה, נמר, נמרד, נמרה, נמרים, נמשי, נסבה, נסרך, נעה, נעיאל, נעמה, נעמי, נעמנים, נעמתי, נערי, נעריה, נערן, נערת, נפג, נפוסים, נפילים, נפיש, נפישסים, נפך, נפל, נפץ, נפקה, נפש, נפת, נפתוח, נפתולים, נפתחים, נפתלי, נצא, נצבה, נציח, נקא, נקד, נקדה, נקודא, קוט, נקם, נקמה, נקע, נקפה, נקרה, נרגל, נרגל שר אצר, רגן, נרד, נריה, נשה, נשואה, נשין, נשכה, נשם, נשף, נשר, נשת, נשתון, נתח, נתיבה, נתין, נתן מלך, נתס, נתע, נתר, סאון, סאן, סבא, סבאי, סבה, סבך, סבכי, סבלות, סבלת, סבר, סברים, סבתא, סבתכא, סגן, סגריר, סד, סדין, סדם, סדר, סהר, סוא, סוגר, סודי, סוח, סוחה, סוטי, סונה, סוסי, סות, סחב, סחבה, סחה, סחי, סחף, סחרה, סחרת, סיג, סיון, סיחון, סיני, סינים, סירה, סך, סכה, סכות, סכות בנות, סכיים, סככה, סכלות, סכת, סל, סלא, סלד, סלון, סלח, סלכה, סללה, סלסלה, סלע המחלקות, סלעם, סלת, סם, סמגר נבו, סמדר, סמכיהו, סמל, סמן, סמר, סנבלט, סנה, סנורים, סנחריב, סנסנה, ססמי, סעה, סעף, ספד, ספחת, ספי, ספיח, ספינה, ספיר, ספל, שפח, ספף, ספרד, ספרוים, ספרות, ספרת, סרב, סרגון, בור הסרה, סרד, סרדי, סריון, סרך, סרף, סרר, סתור, סתרי, עבד מלך, עבד אדם, עבדא, עבדאל, עבדה, עבדון, עבדיאל, בעבור, עבד נגו, עבה, עבוט, עבטיט, עבי, עבידה, עברים, עברן, עברנה, עבש, עבת, עגבה, עגה, עגיל, עגל, עגלון, עגם, עגן, עדינא, עדינו, עדיתים, עדלי, עדלם, עדלמי, עדנה, עדעדה, עדף, עדריאל, עדשה, עוב, עובל, עוג, עודד, עוה, עויה, עוית, עולם, עון, עועים, עוש, עותה, עיפי, עזא, עזאזל, עזבון, עזבוק, עזגד, עזה, עזובה, עזור, עזי, עזיא, עזיאל, עזיאלי, עזיזא, עזן, עזניה, עזק, עזקה, עזרא, עזרי, עזריה, עזריקם, עזתי, עטין, עטישה, עטרות, עטרות אדר, עטרות בית יואב, עטרת שופן, עיבל, עיון, עיטם, עיי העברים, עיים, עילי, עילם, עין גדי, עין גנים, עין דור, עין הקורא, עין חדה, עין חצור, עין חרד, עין משפט, עין עגלים, עינן, עין התנין, עין רגל, עין רמון, עין שמש, עין תפוח, עיר המלח, עיר התמרים, עירד, עיר שמש, עירו, עירי, עירם, עיש, עכבור, עכו, עכור, עכן, עכסה, עכרן, עכשוב, עלא, עלג, עמק עכור, עלומים, עלז, עלטה, עליה, עליז, עליל, עליליה, עליצות, עללות, עלמה, עלמון, עלמות, עלמי, עלמן דבלתימה, עלמת, עלע, עלפה, עלץ, עם, עמדה, עמון, עמוני, עמוס, עמוק, עמיזבד, עמיר, עמישדי, עמית, עמלק, עמלקי, עמנו אל, עמסיה, עמעד, עמק, עמק עכור, עמק קציץ, עמרה, עמרי, עמרם, עמרמי, עמשסי, ענב, ענד, ענו, ענוב, ענוה, ענות, עניה, ענים, ענין, ענם, ענמים, ענמלך, עננה, ענני, ענניה, ענקים, ענר, ענת, ענתות, ענתתי, ענתתיה, עסיס, עסס, עפי, עפני, עפר, עפרון, עצבון, עצבת, עציב, עציון גבר, עצל, עצלות, עצמה, עצמון, עצמות, עצני, עקבה, עקד, עקה, מעלה עקרבים, עקוב, עקל, עקלתון, עקן, עקרב, עקרון, עקרוני, עקשות, עורב, ערבון, ערבי, ערבתי, ערג, ערוגה, ערוער, ערוץ, עריה, עריסה, עריפים, עריץ, ערירי, ערמה, ערמון, ערן, ערני, ערערי, ערפה, ערפל, ערקי, ערש, עשב, עשו, עשוק, עשוקים, עשות, עשיאל, עשיה, עשיר, עשקה, עשרון, עשרין, עשש, עשתון, עשתות, עשתי, עשתרת, עשתרת קרנים, עשתרתי, עתי, עתיה, עתך, עת קצין, עתלי, עתליה, עתם, עתני, עתניאל, עתק, פארור, פארן, פג, פגול, פגעיאל, פדהאל, פדהצור, פדוים, פדון, פדות, פדן, פדן ארם, פדע, פדר, פוגה, פוט, פוטיאל, פוטי פרע, פוטיפר, פול, פון, פוני, פונן, פועה, פוקה, פורה, פורתא, פותי, פז, פחדה, פחה, פצץ, פחז, פחזות, פחח, פחם, פחת, פחת מואב, פחתת, פטדה, פטיש, פי בסת, פי החירת, פיד, פיח, פיכל, פילגש, פימה, פינחס, פינן, פיפיות, פיק, פישון, פיתון, פך, פכה, פכרת הצביים, פלאי, פלדש, פלוא, פלחא, פלחן, פליטה, פליל, פלילה, פלילי, פליליה, פלליה, פלמוני, פלץ, פלצות, פלש, פלשת, פלשתי, פלת, פלתי, פם, פנג, פנימה, פנינים, פננה, פנק, פס דמים, פסג, פסגה, פסה, פסיל, פסך, פסל, פסנתרין, פסס, פספה, פעה, פעור, פעלתי, פעמון, פער, פערי, פצירה, פצלות, פצם, פצע, פקדון, פקדת, פקוד, פקודים, פקחיה, פקח קוח, פקיד, פקעים, פקעת, פר, פראם, פרבר, פרדה, פרדות, פרדס, פרוח, פרוים, פרור, פרזון, פרזות, פרזי, פרחח, פרט, פרך, פרכת, פרם, פרמשתא, פרנך, חפרע, פרסה, פרסי, פרעה, פרעתון, פרעתוני, פרפר, פרץ עזה, פרצי, פרצים, פרשגן, פרשדן, פרשה, פרשנדתא, פרת, פרתמים, פש, פשה, פשח, פשחור, פשע, פשק, פשר, פתבג, פתאם, פתגם, פתואל, פתוח, פתור, פתחון, פתחיה, פתי, פתיגיל, פתיות, פתיחה, פתיל, פתלתל, פתם, פתן, פתע, פתר, פתרוס, פתרסים, פתת, הצבבה, צאלים, צאנן, צאצא, צבאים, צבו, צבט, צביא, צביה, צבעון, צבר, צבת, צדא, צדד, צדוק, צדיה, צדים, צדיק, צדקיה, צהב, צהר, צאי, צואר, צובא, צוד, צוח, צוחה, צולה, צום, צוער, צופח, צופי, צופר, צורה, צוריאל, צורישדי, צות, צחה, צחח, צחיח, צחיחה, צחנה, צחצחות, ציבא, צידה, צידון, צידני, ציון, ציחא, צינק, ציער, ציצה, ציצת, צל, צלחית, צלחת, צליל, הצללפוני, צלי, צלמון, צלמות, צלמנה, צלמנע, צלף, צלפחד, צלצח, צלק, צלתי, צמא, צמאה, צמאון, צמה, צמוקים, צמיתת, צמק, צמרי, צמרים, צמרת, צנינים, צנם, צנן, צנפה, צנצנת, צנתרות, צעיף, צען, צעננים, צעצעים, צעקה, צפד, צפוי, צפחת, צפיון, צפיע, צפיחת, צפיעה, צפיר, צפית, צפניה, צפנת פענח, צפע, צפף, צפר, צפרדע, צפרה, צפת, צקלג, צקלון, צרב, צרויה, צרועה, צרח, צרי, צריח, צרע, צרעה, צרעת, צרפי, צרפת, צררה, צרת, צרת השחר, צרתן, קאת, קב, קבב, קבה, קבוץ, קבע, קבצאל, קבצה, קבצים, קברות התאוה, קדד, קדה, קדומים, קדחת, קדמות, קדמיאל, קדקד, קדרון, קדרות, קדרנית, קדש ברנע, קהלה, קהלת, קהלתה, קהת, קהתי, קוליה, קוממיות, קוע, קוף, קוצות, קור, קוש, קושיהו, קט, קרר, הקטן, קטב, קטורה, קטל, קטף, קטרון, קטרות, קטת, קיט, קיטור, קים, קימה, קיני, קינן, קיצון, קיקלון, קיר, קיר מואב, קירס, קישון, קישי, קלון, קלחת, קלט, קלי, קליה, קליטא, קלסה, קלקל, קלשון, קמה, קמון, קמוש, קמח, קמל, קנוא, קנז, קנזי, קנמון, קנן, קנץ, קנת, קסס, קסת, קעילה, קעקע, קערה, קפא, קפאון, קפד, קפדה, קפוז, קץ, קצח, קצין, קצפה, קרבה, קרחה, קרחי, קרי, קריא, קריאה, קריה, קרית ארבע, קרית בעל, קרית חצות, קרית יערים, קריתים, קרם, קרן הפוך, קרס, קרקר, קרתה, קרתן, קש, קשאה, קשב, קשוה, הראה, קשט, קשי, קשיון, קשיטה, קשרים, ראובן, ראובני, ראומה, ראות, ראיה, ראם, ראשה, רבבה, רבד, רבו, רביבים, רביד, רבית, מג, רבך, רבלה, רבקה, רברבנין, רגב, רגזה, רגלי, רגלים, רגם, רגם מלך, רגמה, רגש, רדי, רדיד, רהגה, רהט, רו, רוחה, רומה, רומם, רות, רז, רזי, רזן, ריר, רממתי עזר, רפף, רהיט, רחבעם, רחום, רחים, רחיק, רחם, רחמה, רחמים, רחמין, רחמני, רחצה, רחש, רחת, רטב, רטט, רטפש, רטש, רי, ריבי, ריפות, רכבה, רכוב, רכוש, רכיל, רכס, רכש, רם, רמונו, רמות, רוממת, רמון פרץ, רמח, רמכה, רמליהו, רמת, רמתי, רן, רון, רנן, רננה, רננים, רסה, רסס, רעבון, רעד, רעואל, רעי, רעיה, רעלה, רעליה, רעמיה, רעמסס, רענן, רפאל, רפוא, רפואה, רפח, רפידים, רפיה, רפיון, רפסדות, רפק, רפת, רץ, רצא, רצד, רציא, רצין, רצע, רקבון, רקד, רקון, רקיע, רקיק, רקק, רקת, רשיון, רשם, רשעה, רשש, רשת, רתוק, רתם, רתמה, רתקה, רתת, שאב, שאג, שאגה, שאול, שאולי, שאט, שאיה, שאלתיאל, שאן, שאנן, שאר ישוב, שארה, שבאים, שבבים, שבו, שבעה, שכיה, שביל, שביס, שבית, שבל, שבלול, שבנא, שגוב, שבש, שבתון, שבתי, שגג, שגגה, שגח, שגיאה, שדד, שדים, שגיון, שגל, שגר, שדיאור, שדמה, שה, שהרנים, שובך, שדף, שדרך, שובה, שוח, שוך, שובל, שובק, שוחי, שוחם, שוחמי, שוכה, שוכתי, שול, שולל, שולמית, שומר, שונם, שונמית, שועא, שועה, שועל, שוער, שופך, שופמי, שופר, יזב, שורה, שוש, שושא, שושנכי, שותלח, שזף, שזר, שח, שחו, שחיף, שחד, שחור, שחין, שחל, שחלת, שחף, שחפת, שחץ, שחצים, שחרות, שחרחר, שט, שוטר, שחריה, שחרים, שחת, שטט, שטים, שרטי, שב, שיא, שיאון, שיב, שיאן, שיה, שיזא, שיחה, שיחור, שיחור לבנת, שיט, שילה, שילני, שך, שימון, שיש, שישא, שישק, שכבת, שכה, שכו, שכוי, שכלתנו, שכול, שכור, שכלים, שכמי, ש, שלאנן, שלב, שלג, שלוה, שלון, שלחות, שלחי, שלחים, שלחן, שלטון, שלטן, שלמון, שלטת, שלי, שליה, שלמות, שלמי, שלמיאל, שלמית, שלמן, שלמנאסר, שלמנים, שלני, שלשה, שלשים, שמאלי, שלשום, שמא, שמאבר, שמאה, שמאם, שמגר, שמד, שמהות, שמואל, שמוע, שמועה, שמות, שמטה, שמי, שמידע, שמיכה, שממית, שמידעי, שמין, שמירמות, שממה, שממון, שמעה, שמעון, שמעי, שמעני, שמעת, שמעתי, שמץ, שמצה, שמרים, שמרה, שמרון, שמרון מראון, שמרי, שמרין, שמרית, שמרני, שמרת, שמשון, שמשי, שמשרי, שמתי, שנאב, שנאה, שניא, שנאן, שנאצר, שנהבים, שני, שנים, שניר, שנינה, שנס, שנער, שסה, שסס, שסף, שעטה, שערה, שעטנז, שעלבים, שעלבני, שעלים, שעף, שערים, שעריה, שעשגז, שעשעים, שפוט, שפות, שפי, שפחה, שפטן, שפיפן, שפיר, שפכה, שפלה, שפם, משקד, שפמות, שפלות, שפמי, שפע, שפעי, שפריר, שצף, שראצר, שקל, שקמה, שקערורה, שקפים, שקת, שרביה, שרד, שרוג, שרוך, שרביט, שרוחן, שרון, שרח, שרי, שריג, שרין, שריק, שרוני, שריון, שר סכים, שרך, שרעפים, שורר, שריר, שררות, שרשי, שרשרת, ששון, ששא, ששבצר, ששה, ששך, ששן, ששק, שין, ששר, שתיה, שתיל, שתל, שתלחי, שתר, שתר בוזני, תא, תאבה, תאה, תאו, תאלה, תאם, תאנה, תאנים, תאנת שלה, תארע, תבה, תבונה, תבוסה, תבל, תבלית, תבלל, תבן, תבני, תבערה, תבץ, תגלת פלאסר, תגמול, תגרה, תדהר, תדיר, תדמר, תדעל, תהפוכה, תו, תובל קין, תוגה, תוגרמה, תוח, תוחלת, תוכחת, תולד, תולל, תילון, תולע, תולעה, תולעי, תושב, תושיה, תותח, תקהת, תזז, תזנות, תחבולות, תחו, תחות, תחכמני, תחלאים, תחלה, תחן, תחנון, תחני, תחפנחס, תחפניס, תחרא, תחרע, תחתון, תחתי, תימני, תימרה, תיצי, תירוש, תיריא, תירס, תיש, תך, תכה, תכי, תכלה, תכלת, תכריך, תל אביב, תל חרשא, תלאבות, תלאשר, תלבשת, תלח, תלי, תלנות, תל מלח, תלול, תלם, תלמיד, תלע, תלתין, תלתלים, תמהון, תמוז, תמונה, תמותה, תמח, תמיד, תמנה, תמני, תמס, תמרה, תן, תנואה, תנובה, תנוך, תנחום, תנחמת, תענוג, תענית, תענך, תעצמות, תערובה, תעתעים, תפוצה, תפינים, תפלה, תפלצת, תפסח, תפתה, תפתי, תקומה, תקומם, תקוע, תקועי, תראלה, תרבות, תרבית, תרגם, תרדמה, תרהקה, תרומיה, תרועה, תרזה, תרח, תרחנה, תרמה, תרן, תרעלה, תרעתים, תרפים, תרצה, תרש, תרשתא, תרתן, תרתק, תשאה, תשבי, תשבץ, תשומת, תשועה, תשוקה, תתני, Ἀαρών, Ἀβαδδών, ἀβαρής, ἀββά, Ἅβελ, Ἀβιαθάρ, Ἀβιληνή, Ἀβιούδ, ἄβυσσος, Ἅγαβος, ἀγαθοεργέω, ἀγαθοποιέω, ἀγαθοποιΐα, ἀγαλλίασις, ἀγαλλιάω, ἄγαμος, ἀγανακτέω, ἀγαπητός, Ἁγάρ, ἀγγαρεύω, ἀγγελία, ἀγενεαλόγητος, ἀγενής, ἁγιασμός, ἁγιότης, ἀγκάλη, ἄγκιστρον, ἄγναφος, ἁγνεία, ἁγνισμός, ἀγνόημα, ἄγνοια, ἁγνός, ἁγνότης, ἁγνῶς, ἀγορά, ἄγρα, ἀγράμματος, ἀγραυλέω, ἀγρεύω, ἀγριέλαιος, ἄγριος, Ἀγρίππας, ἀγρυπνία, ἀγωγή, ἀγωνία, Ἀδάμ, ἀδάπανος, Ἀδδί, ἀδελφή, ἀδελφότης, ἄδηλος, ἀδήλως, ἀδημονέω, ἀδιάκριτος, ἀδιάλειπτος, ἀδιαλείπτως, ἀδίκημα, ἀδικία, ἄδολος, Ἀδραμυττηνός, ἁδρότης, ἀδυνατέω, ἀεί, ἄζυμος, Ἀζώρ, Ἄζωτος, ἀθανασία, ἄθεος, ἄθεσμος, Ἀθῆναι, Ἀθηναῖος, ἀθλέω, ἄθλησις, ἀθυμέω, αἴγειος, Αἰγύπτιος, Αἴγυπτος, ἀΐδιος, αἰδώς, αἱματεκχυσία, αἱμορροέω, Αἰνέας, αἴνεσις, αἶνος, Αἰνών, αἱρέω, αἱρετίζω, αἱρετικός, αἰσθάνομαι, αἴσθησις, αἰσθητήριον, αἰσχροκερδής, αἰσχροκερδῶς, αἰσχρολογία, αἰσχρός, αἰσχρότης, αἰσχύνη, αἰσχύνω, αἰτέω, αἴτημα, αἰφνίδιος, αἰχμαλωτεύω, αἰχμάλωτος, ἀκαθαρσία, ἀκάθαρτος, ἀκαιρέομαι, ἀκαίρως, ἀκάνθινος, ἀκατάγνωστος, ἀκατακάλυπτος, ἀκατάλυτος, ἀκατάπαυστος, ἀκατάστατος, Ἁκελδαμάχ, ἀκέραιος, ἀκλινής, ἀκμάζω, ἀκμήν, ἀκρασία, ἀκρατής, ἀκρίβεια, ἀκριβής, ἀκριβόω, ἀκρίς, ἀκροατήριον, ἀκροατής, ἀκρογωνιαῖος, ἀκροθίνιον, Ἀκύλας, ἀκυρόω, ἀκωλύτως, ἄκων, ἀλάβαστρος, ἀλαζονεία, ἅλς, ἀλείφω, ἀλεκτοροφωνία, Ἀλεξανδρεύς, Ἀλεξανδρῖνος, Ἀλέξανδρος, ἄλευρον, ἀλήθεια, ἀληθεύω, ἀλήθω, ἁλιεύς, ἁλιεύω, ἁλίζω, ἀλίσγημα, ἀλλάσσω, ἀλληγορέω, ἁλληλουϊά, ἀλλογενής, ἄλλος, ἀλλοτριεπίσκοπος, ἀλοάω, ἁλυκός, ἄλυπος, ἀλυσιτελής, Ἁλφαῖος, ἀμαράντινος, ἀμάραντος, ἁμαρτάνω, ἀμάρτυρος, ἁμαρτωλός, ἀμάω, ἀμελέω, ἄμεμπτος, ἀμέμπτως, ἀμέριμνος, ἀμετακίνητος, ἀμεταμέλητος, ἄμετρος, ἀμήν, ἀμήτωρ, ἀμίαντος, Ἀμιναδάβ, ἄμμος, ἀμοιβή, ἀμπελουργός, Ἀμπλιᾶτος, ἀμύνομαι, ἀμφίβληστρον, ἀμφιέζω, Ἀμφίπολις, ἄμφοδον, ἀμφότεροι, ἀμώμητος, Ἀμώς, ἄν, ἀναβαθμός, ἀναβάλλω, ἀναβιβάζω, ἀνάβλεψις, ἀναβολή, ἀναγεννάω, ἀναγινώσκω, ἀναγκάζω, ἀναγκαστῶς, ἀναγνωρίζω, ἀνάδειξις, ἀναζώννυμι, ἀναζωπυρέω, ἀναθάλλω, ἀναθεματίζω, ἀνάθημα, ἀναίδεια, ἀνακαθίζω, ἀνακαινόω, ἀνακαλύπτω, ἀνακεφαλαιόω, ἀνάκρισις, ἀνακύπτω, ἀνάλημψις, ἀναλίσκω, ἀναλογίζομαι, ἄναλος, ἀνάμνησις, ἀνανεόω, ἀνανήφω, ἀναντιρρήτως, ἀνάξιος, ἀναπολόγητος, ἀναπτύσσω, ἀναρίθμητος, ἀνασείω, ἀνασκευάζω, ἀνασπάω, ἀναστατόω, ἀνασταυρόω, ἀνατίθημι, ἀνατρέπω, ἀνατρέφω, ἀναφαίνω, ἀναφωνέω, ἀνάχυσις, ἀναχωρέω, ἀναψύχω, ἀνδραποδιστής, Ἀνδρέας, ἀνδρίζομαι, Ἀνδρόνικος, ἀνέγκλητος, ἀνεκδιήγητος, ἀνέκλειπτος, ἀνεκτός, ἀνεμίζω, ἄνεμος, ἀνένδεκτος, ἀνεξεραύνητος, ἀνεξίκακος, ἀνεξιχνίαστος, ἀνεπαίσχυντος, ἀνεπίλημπτος, ἀνετάζω, ἀνεύθετος, ἀνευρίσκω, ἀνεψιός, ἀνήκω, ἀνήμερος, ἀνθίστημι, ἀνθομολογέομαι, ἀνθρακιά, ἄνθραξ, ἀνθρωπάρεσκος, ἀνθρώπινος, ἀνθρωποκτόνος, ἀνθύπατος, ἄνιπτος, Ἅννα, Ἅννας, ἀνόητος, ἄνοιξις, ἀνομία, ἀνόμως, ἀνόσιος, ἀνοχή, ἀντάλλαγμα, ἀνταναπληρόω, ἀνταπόδοσις, ἀντιβάλλω, ἀντιδιατίθημι, ἀντίθεσις, ἀντικαθίστημι, ἀντικαλέω, ἀντίκειμαι, ἀντιλέγω, ἀντίλημψις, ἀντιλοιδορέω, ἀντίλυτρον, ἀντιμετρέω, ἀντιμισθία, Ἀντιόχεια, Ἀντιοχεύς, ἀντιπαρέρχομαι, Ἀντιπᾶς, Ἀντιπατρίς, ἀντιπέρα, ἀντιπίπτω, ἀντιστρατεύω, ἀντιτάσσω, ἀντίτυπος, ἀντίχριστος, ἀντλέω, ἄντλημα, ἀντοφθαλμέω, ἄνυδρος, ἀνυπόκριτος, ἀνωτερικός, ἀξίνη, ἀξίως, ἀπάγχω, ἀπαίδευτος, ἀπαίρω, ἀπαιτέω, ἀπαλγέω, ἀπαλλοτριόω, ἁπαλός, ἀπαντάω, ἀπάντησις, ἀπαράβατος, ἅπας, ἀπατάω, ἀπάτη, ἀπάτωρ, ἀπαύγασμα, ἀπειθέω, ἀπειθής, ἀπειλέω, ἀπείραστος, ἄπειρος, ἀπεκδύομαι, ἀπέκδυσις, ἀπελαύνω, ἀπελεγμός, Ἀπελλῆς, ἀπελπίζω, ἀπέραντος, ἀπερισπάστως, ἀπερίτμητος, ἁπλῶς, ἀποβλέπω, ἀπόβλητος, ἀποβολή, ἀπογραφή, ἀπογράφω, ἀπόδειξις, ἀπόδεκτος, ἀποδημέω, ἀπόδημος, ἀποδοκιμάζω, ἀπόθεσις, ἀποθήκη, ἀποθησαυρίζω, ἀποθλίβω, ἀποκαλύπτω, ἀποκάλυψις, ἀποκαραδοκία, ἀποκαταλλάσσω, ἀποκατάστασις, ἀποκλείω, ἀποκόπτω, ἀποκρύπτω, ἀπόκρυφος, ἀποκυλίω, ἀπόλαυσις, Ἀπολλύων, Ἀπολλωνία, Ἀπολλῶς, ἀπολογέομαι, ἀπολούω, ἀπολύτρωσις, ἀπομάσσω, ἀπονέμω, ἀπονίζω, ἀποπλέω, πλύνω, ἀπορέω, ἀπορία, ἀπορίπτω, ἀπορφανίζω, ἀποσκίασμα, ἀποστασία, ἀποστάσιον, ἀποστεγάζω, ἀποστολή, ἀποστοματίζω, ἀποστυγέω, ἀποσυνάγωγος, ἀποτελέω, ἀποτίθημι, ἀποτινάσσω, ἀποτίνω, ἀποτολμάω, ἀποτομία, ἀποτόμως, ἀποτρέπω, ἀπουσία, ἀποφθέγγομαι, ἀπόχρησις, ἀποχωρίζω, Ἀππίου Φόρον, ἀπρόσιτος, ἀπροσωπολήμπτως, ἄπταιστος, Ἀπφία, ἀρά, Ἀραβία, Ἄραψ, ἀργέω, ἀργυροκόπος, Ἀρεοπαγίτης, ἀρεσκεία, ἀρέσκω, Ἁρέτας, ἀριθμέω, ἀριθμός, Ἁριμαθαία, Ἀρίσταρχος, ἀριστερός, Ἀριστόβουλος, ἀρκετός, ἅρμα, Ἁρμαγεδών, ἁρμόζω, ἄρσην, ἄρρωστος, ἀρσενοκοίτης, Ἀρτεμᾶς, ἀρτέμων, ἀρτιγέννητος, ἄρτιος, ἀρτύω, Ἀρφαξάδ, ἀρχάγγελος, ἀρχαῖος, Ἀρχέλαος, ἀρχιερατικός, Ἄρχιππος, ἀρχισυνάγωγος, ἀρχιτέκτων, ἀρχιτελώνης, ἀρχιτρίκλινος, ἄρχω, ἄρωμα, ἄσβεστος, ἀσέβεια, ἀσεβέω, ἀσεβής, ἀσέλγεια, ἄσημος, Ἀσήρ, ἀσθενέω, ἀσθένημα, Ἀσία, Ἀσιανός, Ἀσιάρχης, ἀσιτία, ἀσκέω, ἀσκός, ἀσπασμός, ἀσπίς, ἄσπονδος, ἀσσάριον, ἆσσον, Ἆσσος, ἀστεῖος, ἀστήρ, ἀστήρικτος, ἄστοργος, ἀστοχέω, ἀστράπτω, Ἀσύγκριτος, ἀσύμφωνος, ἀσύνετος, ἀσύνθετος, ἀσφάλεια, ἀσφαλής, ἀσφαλίζω, ἀσφαλῶς, ἀσχημονέω, ἀσχήμων, ἀσωτία, ἀσώτως, ἀτακτέω, ἄτακτος, ἀτενίζω, ἄτερ, ἀτιμία, ἄτιμος, ἀτμίς, ἄτομος, Ἀττάλεια, αὐγάζω, αὐγή, Αὐγοῦστος, αὐθάδης, αὐθαίρετος, αὐθεντέω, αὐλέω, αὐλητής, αὐλίζομαι, αὔριον, αὐστηρός, αὐτάρκης, αὐτοκατάκριτος, αὐτόματος, αὐτόπτης, αὐτοῦ, αὐτόχειρ, αὐχμηρός, ἀφανής, ἀφανισμός, ἄφαντος, ἀφεδρών, ἀφειδία, ἀφελότης, ἄφθαρτος, ἀφικνέομαι, ἀφιλάγαθος, ἀφιλάργυρος, ἄφιξις, ἄφνω, ἀφομοιόω, ἀφρός, ἀφροσύνη, ἄφρων, ἀφυπνόω, Ἀχάζ, Ἀχαΐα, Ἀχαϊκός, Ἀχίμ, ἀχειροποίητος, ἀχλύς, ἀχρειόω, ἄχρηστος, ἀψευδής, ἄψινθος, Βάαλ, Βαβυλών, βαθμός, βαθύνω, βάϊον, Βαλαάμ, Βαλάκ, βάπτισμα, βαπτιστής, βάπτω, Βαραββᾶς, Βαράκ, Βαραχίας, βαρέως, Βαρθολομαῖος, Βαριησοῦς, Βαριωνᾶ, Βαρναβᾶς, Βαρσαββᾶς, Βαρτιμαῖος, βαρύτιμος, βασανισμός, βάσανος, βασίλειος, βασιλεύς, βασιλεύω, βασίλισσα, βάσις, βδέλυγμα, βδελυκτός, βδελύσσομαι, βεβαίωσις, βέβηλος, βεβηλόω, Βεελζεβούλ, Βελιάρ, βέλος, βελτίων, Βενιαμίν, Βερνίκη, Βέροια, Βεροιαῖος, Βηθανία, Βηθζαθά, Βηθλέεμ, Βηθσαϊδά, βιαστής, βιβλαρίδιον, βιβλίον, βίβλος, Βιθυνία, βιόω, βίωσις, βιωτικός, βλάπτω, Βλάστος, βλασφημέω, βλάσφημος, βλητέος, Βοανηργές, βοή, βοηθέω, βοηθός, βόθυνος, βορρᾶς, Βοσόρ, βοτάνη, βότρυς, βουλευτής, βοῦς, βραβεῖον, βραβεύω, βραδύς, βρόχος, βρυγμός, βρύω, βυθός, βυρσεύς, βύσσινος, βύσσος, βωμός, Γαββαθά, Γαβριήλ, γάγγραινα, Γάδ, Γαδαρηνός, γάζα, Γάζα, Γάϊος, Γαλάτης, Γαλατία, Γαλατικός, γαλήνη, Γαλιλαία, Γαλιλαῖος, Γαλλίων, Γαμαλιήλ, γαμίζω, Γεδεών, γέεννα, Γεθσημανί, γείτων, γεμίζω, γέμω, γενεαλογέω, γενεαλογία, γενέσια, Γεννησαρέτ, Γερασηνός, γερουσία, γέρων, γεωργέω, γεώργιον, γεωργός, γῆρας, γηράσκω, γλεῦκος, γλυκύς, γλωσσόκομον, γναφεύς, γνήσιος, γνησίως, γνόφος, γνωρίζω, γνώστης, γογγυσμός, γόης, Γολγοθᾶ, Γόμορρα, γονεύς, γονυπετέω, γραπτός, γραώδης, γυμνασία, γυμνιτεύω, γυναικάριον, Γώγ, γωνία, Δαυίδ, δαιμονίζομαι, δαιμονιώδης, δαίμων, δάκνω, δάκρυον, δακρύω, δακτύλιος, δάκτυλος, Δαλμανουθά, Δαλματία, δαμάζω, Δάμαρις, Δαμασκηνός, Δαμασκός, δανίζω, δάνειον, Δανιήλ, δέησις, δεῖγμα, δειγματίζω, δείκνυμι, δειλιάω, δειλός, δεῖνα, δεινῶς, δειπνέω, δεκαπέντε, Δεκάπολις, δεκατέσσαρες, δέκατος, δελεάζω, δεξιολάβος, δέομαι, Δερβαῖος, Δέρβη, δέρμα, δερμάτινος, δέρω, δεσμεύω, δέσμιος, δεσμωτήριον, δεσμώτης, δευτεραῖος, δή, Δημᾶς, δημηγορέω, δημιουργός, δῆμος, δημόσιος, δήπου, διαβαίνω, διαβεβαιόομαι, διαβλέπω, διαγίνομαι, διάγνωσις, διαγογγύζω, διαγρηγορέω, διάγω, διαδέχομαι, διαδίδωμι, διάδοχος, διαζώννυμι, διαιρέω, διακαθαρίζω, διακατελέγχομαι, διακούω, διακωλύω, διαλαλέω, διαλείπω, διάλεκτος, διαλλάσσω, διαλύω, διαμάχομαι, διανεύω, διάνοημα, διανυκτερεύω, διαπεράω, διαπονέομαι, διαπορεύομαι, διαπορέω, διαπραγματεύομαι, διαπρίω, διαρπάζω, διαρρήγνυμι, διασείω, διασπάω, διασπείρω, διασπορά, διαστέλλω, διαστολή, διαταγή, διάταγμα, διαταράσσω, διατελέω, διατηρέω, διατρίβω, διατροφή, διαυγάζω, διαυγής, διαφεύγω, διαφημίζω, διάφορος, διαφυλάσσω, διαχειρίζω, διαχωρίζω, διδακτικός, διδακτός, δίδραχμον, Δίδυμος, διέξοδος, διερμηνευτής, διερωτάω, διετής, διετία, διηγέομαι, διήγησις, διηνεκής, διϊκνέομαι, διϊσχυρίζομαι, δικαιοκρισία, δικαίως, δίλογος, διό, Διονύσιος, διόπερ, διοπετής, διορύσσω, Διόσκουροι, Διοτρέφης, διπλοῦς, διπλόω, διστάζω, δίστομος, διϋλίζω, διχάζω, διχοστασία, δίψυχος, δογματίζω, δοκός, δόλιος, δολιόω, δόλος, δολόω, Δορκάς, δόσις, δότης, δουλαγωγέω, δοχή, δράκων, δράσσομαι, δραχμή, Δρούσιλλα, δύναμαι, δυνάστης, δυνατέω, δυσβάστακτος, δύσκολος, δυσκόλως, δυσμή, δυσνόητος, δωδεκάφυλον, δωρέομαι, δῶρον, ἔα, Ἔβερ, Ἑβραῖος, Ἑβραΐς, Ἑβραϊστί, ἐγγράφω, ἔγγυος, ἐγγύς, ἔγερσις, ἐγκάθετος, ἐγκαίνια, ἐγκαινίζω, ἐγκαλέω, ἐγκατοικέω, ἐγκεντρίζω, ἔγκλημα, ἐγκομβόομαι, ἐγκράτεια, ἐγκρατεύομαι, ἐγκρατής, ἐγκρίνω, ἐγκρύπτω, ἔγκυος, ἐγχρίω, ἐδαφίζω, ἔδαφος, ἑδραῖος, ἑδραίωμα, Ἑζεκίας, ἐθελοθρησκία, ἐθίζω, ἐθνάρχης, ἐθνικός, ἐθνικῶς, ἔθος, εἶδος, εἰδωλεῖον, εἰδωλόθυτος, εἰδωλολατρία, εἰδωλολάτρης, εἴκοσι, εἴκω, εἰλικρίνεια, εἰλικρινής, εἴπερ, εἰρηνεύω, εἰρηνικός, εἰρηνοποιέω, εἰρηνοποιός, εἷς, εἰσακούω, εἰσδέχομαι, εἰσπηδάω, εἰσπορεύομαι, εἰστρέχω, ἑκατονταετής, ἑκατοντάρχης, ἐκβολή, ἔκγονος, ἐκδαπανάω, ἔκδηλος, ἐκδίδωμι, ἐκδιηγέομαι, ἔκδικος, ἔκδοτος, ἐκδύω, ἐκεῖ, ἐκεῖθεν, ἐκεῖσε, ἐκθαμβέω, ἔκθαμβος, ἔκθετος, ἐκκαθαίρω, ἐκκαίω, ἐκκεντέω, ἐκκλάω, ἐκκλείω, ἐκκολυμβάω, ἐκκομίζω, ἐκλαλέω, ἐκλάμπω, ἐκλανθάνομαι, ἐκλέγω, ἐκλεκτός, ἐκμάσσω, ἐκμυκτηρίζω, ἐκνεύω, ἐκνήφω, ἑκούσιος, ἐκπετάννυμι, ἐκπλέω, ἐκπληρόω, ἐκπλήσσω, ἐκπνέω, ἐκπορνεύω, ἐκπτύω, ἐκστρέφω, ἐκταράσσω, ἐκτελέω, ἐκτένεια, ἐκτινάσσω, ἔκτρωμα, ἐκφεύγω, ἐκφοβέω, ἔκφοβος, ἐκφύω, ἐκψύχω, ἑκών, ἐλαιών, Ἑλαμίτης, ἐλαττονέω, ἐλαύνω, ἐλαφρία, Ἑλεάζαρ, ἔλεγξις, ἔλεγχος, ἐλέγχω, ἐλεεινός, ἐλεάω, ἐλεήμων, ἔλεος, ἐλευθερία, ἐλευθερόω, ἔλευσις, ἐλεφάντινος, Ἐλιακίμ, Ἐλιέζερ, Ἐλιούδ, Ἐλισάβετ, Ἐλισαῖος, ἑλίσσω, ἑλκόω, ἕλκω, Ἑλλάς, Ἑλληνικός, Ἑλληνιστής, Ἑλληνιστί, Ἐλμαδάμ, ἐλπίζω, Ἐλύμας, ἐμβάλλω, ἐμβάπτω, ἐμβιβάζω, ἐμμαίνομαι, Ἐμμανουήλ, Ἐμμαοῦς, Ἑμμώρ, ἐμπαιγμός, ἐμπαίζω, ἐμπαίκτης, ἐμπεριπατέω, ἐμπλέκω, ἐμπλοκή, ἐμπνέω, ἐμπορία, ἐμπόριον, ἐμπίπρημι, ἐμπτύω, ἔμφοβος, ἐμφυσάω, ἐναγκαλίζομαι, ἐνάλιος, ἐνάρχομαι, ἐνδεής, ἑνδέκατος, ἐνδέχομαι, ἐνδιδύσκω, ἔνδικος, ἐνδώμησις, ἐνδοξάζομαι, ἐνδυναμόω, ἐνδύνω, ἔνδυσις, ἐνδύω, ἐνέδρα, ἔνειμι, ἕνεκα, ἐνέργεια, ἐνέργημα, ἐνεργής, ἐνευλογέω, ἐνθάδε, ἐνθυμέομαι, ἐνθύμησις, ἔνι, ἐνιαυτός, ἐννεύω, ἐνοικέω, ἑνότης, ἔνταλμα, ἐνταφιάζω, ἐνταφιασμός, ἐντέλλομαι, ἔντευξις, ἐντολή, ἐντόπιος, ἐντρέφω, ἐντροπή, ἐντρυφάω, ἐντυπόω, ἐνύπνιον, Ἐνώς, ἐνωτίζομαι, Ἑνώχ, ἐξαγγέλλω, ἐξάγω, ἐξαίρω, ἐξαιτέω, ἐξαίφνης, ἐξάλλομαι, ἐξανάστασις, ἐξανατέλλω, ἐξαπατάω, ἐξάπινα, ἐξαπορέομαι, ἐξαστράπτω, ἐξαυτῆς, ἔξειμι, ἐξέλκω, ἐξέραμα, ἐξεραυνάω, ἑξῆς, ἐξηχέω, ἕξις, ἐξισχύω, ἐξολεθρεύω, ἐξορκίζω, ἐξορύσσω, ἐξουδενέω, ἐξουσιάζω, ἐξοχή, ἔξυπνος, ἐξώτερος, ἑορτάζω, ἐπάγγελμα, ἐπάγω, ἐπαθροίζω, Ἐπαίνετος, ἐπαινέω, ἐπαισχύνομαι, ἐπαιτέω, ἐπακολουθέω, ἐπάν, ἐπάναγκες, ἐπαναμιμνῄσκω, ἐπανέρχομαι, ἐπανίστημι, ἐπανόρθωσις, ἐπαρχεία, ἔπαυλις, ἐπαύριον, Ἐπαφρᾶς, ἐπαφρίζω, Ἐπαφρόδιτος, ἐπεγείρω, ἐπεί, ἐπειδήπερ, ἐπεῖδον, ἐπεισαγωγή, ἐπέκεινα, ἐπενδύω, ἐπενδύτης, ἐπερώτημα, ἐπηρεάζω, ἐπιβαρέω, ἐπίβλημα, ἐπιβουλή, ἐπιγαμβρεύω, ἐπιγίνομαι, ἐπιγράφω, ἐπιδημέω, ἐπιδιατάσσομαι, ἐπιδιορθόω, ἐπιδύω, ἐπιείκεια, ἐπιεικής, ἐπίθεσις, ἐπικαθίζω, ἐπικάλυμμα, ἐπικαλύπτω, ἐπικατάρατος, Ἐπικούρειος, ἐπικουρία, ἐπικρίνω, ἐπιλείπω, ἐπιλησμονή, ἐπίλοιπος, ἐπίλυσις, ἐπιμαρτυρέω, ἐπιμέλεια, ἐπιμελέομαι, ἐπινεύω, ἐπίνοια, ἐπιπλήσσω, ἐπιπόθησις, ἐπιπόθητος, ἐπιποθία, ἐπιπορεύομαι, ἐπιράπτω, ἐπίσημος, ἐπισιτισμός, ἐπισκηνόω, ἐπισκιάζω, ἐπισπάομαι, ἐπιστάτης, ἐπιστέλλω, ἐπιστηρίζω, ἐπιστομίζω, ἐπισυντρέχω, ἐπισφαλής, ἐπισχύω, ἐπισωρεύω, ἐπιτάσσω, ἐπιτήδειος, ἐπιτιμία, ἐπιτρέπω, ἐπιτροπή, ἐπιφάνεια, ἐπιφανής, ἐπιφέρω, ἐπιφωνέω, ἐπιφώσκω, ἐπιχειρέω, ἐπιχορηγία, ἐπιχρίω, ἐπονομάζω, ἐποπτεύω, ἐπόπτης, ἔπος, ἑπτακισχίλιοι, Ἔραστος, ἐρείδω, ἐρεύγομαι, ἐρημία, ἐρημόω, ἐρίφιον, ἔριφος, Ἑρμᾶς, Ἑρμῆς, Ἑρμογένης, ἑρπετόν, ἐρυθρός, ἐσθής, Ἑσλί, Ἑσρώμ, ἐσχάτως, ἑταῖρος, ἑτερόγλωσσος, ἑτεροδιδασκαλέω, ἑτεροζυγέω, ἑτοιμασία, ἕτοιμος, ἑτοίμως, εὖ, Εὕα, εὐαγγελίζω, εὐαγγέλιον, εὐαγγελιστής, εὐαρεστέω, εὐάρεστος, εὐαρέστως, Εὔβουλος, εὐδία, εὐδοκία, εὐεργεσία, εὐεργετέω, εὐεργέτης, εὐθέως, εὐθυδρομέω, εὐθυμέω, εὔθυμος, εὐκαιρία, εὔκαιρος, εὐκαίρως, εὔκοπος, εὐλάβεια, εὐλαβής, εὐλογητός, εὐμετάδοτος, Εὐνίκη, εὔνοια, Εὐοδία, εὐπειθής, εὐπερίστατος, εὐποιΐα, εὐπορέω, εὐπρέπεια, εὐπροσωπέω, εὐσέβεια, εὐσεβής, εὐσεβῶς, εὔσημος passaram por revisão editorial
individual dos sentidos, com as locuções substituídas pelo núcleo usual
(“dar honra” → “honrar”, “trazer de volta à vida” → “reviver”).
Passe o cursor sobre **Análise lexical** para ver as fontes utilizadas. A revisão em português
traduz anglicismos identificados, como “potsherd” para “caco de cerâmica”,
e prefere formas correntes, como “recompensa” para “galardão”. Glosas
redundantes podem ser omitidas. Nos verbetes gregos revisados
com Dodson, a análise distingue **espinheiro** de **bato**
conforme o código da palavra selecionada. As glosas do Strong e
do UHAL incluídas com o aplicativo têm tradução automática para português,
disponível offline.

Use **Fontes** para escolher o que aparece.
Passe o mouse sobre **Análise lexical** para consultar os créditos e a
contribuição das fontes. As referências por tema verbal continuam clicáveis
e levam a exemplos do corpus hebraico WLC.

## Septuaginta de Alfred Rahlfs (LXT)

Use **Recursos → Septuaginta grega (LXT)** para abrir a edição instalada.
O atalho habilita a LXT e a inclui nas versões exibidas. Se o módulo estiver
ausente, abre o seletor de arquivo para instalação. A LXT cobre o Antigo
Testamento.

Digite **LXT** na linha de comando ou escolha a Septuaginta na lista de
versões de pesquisa depois de instalar o módulo. A referência usa a
numeração do módulo CrossWire, que pode divergir das demais edições.
As etiquetas de morfologia Packard e os números de Strong disponíveis
no módulo alimentam a análise lexical.

Para instalar no Windows ou Linux, obtenha o [módulo CrossWire LXX 3.2](https://crosswire.org/sword/modules/ModInfo.jsp?modName=LXX)
sob as condições de uso não comercial. Em **Ferramentas → Importação e exportação → Importar → Importar Septuaginta
Rahlfs (LXT)**, escolha diretamente o arquivo `LXX.zip`. O importador também
aceita o formato `lxt.json.gz` da versão anterior. O texto é armazenado na
pasta local do aplicativo.
Ao trocar de edição de pesquisa, a LXT sai da leitura paralela, a menos que
tenha sido escolhida explicitamente em **Exibir → Escolher versões exibidas**.


Os dicionários **UBS** em português aparecem na aba **Léxico**. Use
**Fontes** para habilitar ou ocultar Strong e cada dicionário. **Domínios UBS**
abre os catálogos lexicais e contextuais. As preferências e a última busca
são salvas automaticamente. Uma biblioteca sem busca anterior abre com a
lista de resultados vazia.

A **Bíblia Grega Transliterada (BGT)** é gerada ao carregar o módulo local
LXT. Usa a Septuaginta de Rahlfs no Antigo Testamento e o Novo Testamento
Bizantino de 2005 no Novo Testamento. O texto é apresentado em alfabeto
latino, com análise lexical ligada às etiquetas do original.

O leitor restaura a última passagem e as versões exibidas. Em **Exibir**,
use **Habilitar versões bíblicas** e **Habilitar fontes de texto**. Na aba
**Léxico**, dê dois cliques no lema para pesquisar as formas flexionadas,
ou na raiz para pesquisar a família identificada no índice UHAL.

Passe o cursor sobre o nome de uma versão no leitor para consultar sua
origem e seus créditos na aba **Léxico**. Dê dois cliques no título para
torná-la a edição de pesquisa. Na **BHT**, aponte para uma forma
transliterada para consultar a anotação da palavra hebraica correspondente
quando há alinhamento com o WLC.

As ocorrências da pesquisa são marcadas em amarelo na lista de resultados
e na leitura. BHT e BGT marcam também a forma transliterada quando a
correspondência com o original está disponível.

## Ferramentas exegéticas

| Ferramenta | Uso e cobertura |
| --- | --- |
| Sinopse | Abra **Sinopse dos Evangelhos** no menu de ferramentas. Selecione um dos 15 paralelos iniciais ou informe até quatro referências separadas por ponto e vírgula. Os intervalos personalizados ficam no mesmo capítulo, como `Marcos 1:9-11`. |
| Interlinear reverso | Abra a aba **Interlinear reverso** no painel de análise. A ferramenta usa a Bíblia Livre e ordena os pares pelo texto em português. Mostra a forma original, o número de Strong e a transliteração quando disponível. O alinhamento é em grande parte estatístico. Consulte os créditos em [Fontes do interlinear](assets/interlinear/pt/SOURCES.md). |
| Referências cruzadas | O painel de análise mostra vínculos do Treasury of Scripture Knowledge e da World English Bible. Na edição hebraica, o aplicativo aplica equivalências integrais conhecidas do WLC para a KJV. A seleção de um vínculo abre a World English Bible onde a referência estiver disponível. |
| Aparato crítico | Consulte as notas de variantes por versículo e, em 50 passagens, os testemunhos manuscritos. As notas são as da edição Dodson–Green de 2026 baseada em Robinson–Pierpont 2026. O NTB do leitor usa Robinson–Pierpont 2005. |
| Catálogo de manuscritos | Consulte 125 testemunhos citados pelo aparato, com siglas, datação e acervo quando disponíveis. |
| Léxico pessoal | Acrescente uma observação local a um número de Strong ou lema pelo painel de análise. |
| Listas de versículos | Salve resultados, combine listas e marcadores por união, interseção ou diferença e copie a lista resultante. |
| Notas por capítulo | Selecione **Capítulo** em **Notas de estudo**. As notas de capítulo são compartilhadas pelos versículos com o mesmo rótulo de capítulo e ficam separadas das notas de versículo. |
| Cartões de vocabulário | Use **Criar cartão** ao selecionar uma palavra anotada. Abra o baralho pelo menu de ferramentas para revisar, editar ou remover cartões. A revisão correta agenda intervalos de 1, 3, 7, 14 e 30 dias. Um erro reinicia a sequência e agenda nova revisão em 10 minutos. |
| Palavra-chave em contexto | Pesquise uma expressão na edição ativa. Escolha a quantidade de palavras de cada lado, abra a referência ou copie os resultados em TSV. |
| Relatório de pesquisa | O botão de distribuição junto à contagem agrupa versículos encontrados por livro, capítulo ou versículo. Mostra valores absolutos ou proporções do grupo na edição e exporta TSV. |
| Listas de palavras | Compare resultados, livros e listas de versículos por forma, lema ou Strong. Consulte contagens e exporte a união, a interseção ou a diferença. |
| Formas e frequência | Abra pelo painel de análise de uma palavra anotada para contar suas formas e códigos morfológicos na edição. |
| Busca sintática | Importe um corpus local em CoNLL-U. Pesquise relações de dependência por rótulo, lema do núcleo e lema dependente. Use `# ref = João 1:1` para vincular uma frase ao leitor. |
| Atlas bíblico | Explore o Mediterrâneo e o Oriente Próximo, pesquise 1.274 topônimos e abra as referências associadas. A base apresenta pontos indicativos e marca localizações aproximadas. |
| Obras de referência | Leia o comentário bíblico Jamieson–Fausset–Brown na aba **Comentário bíblico**, pela referência e a gramática grega de James Strong pelo menu de ferramentas. Ambas estão em inglês e disponíveis offline. |
| Variantes entre edições gregas | Compare o Novo Testamento Bizantino (2005) e o Patriarcal de 1904 com realce de diferenças por palavra ou pontuação. |

### Cobertura em relação ao BibleWorks 10

| Área | Cobertura do hermenegese |
| --- | --- |
| Análise sintática | Consulta de dependências diretas em corpus CoNLL-U importado. Falta um corpus sintático bíblico incluído e consultas estruturais sobre várias dependências. |
| Estudo textual | Aparato grego, sinopse, variantes entre edições, catálogo de manuscritos e interlinear reverso da Bíblia Livre. Faltam fac-símiles navegáveis por versículo, módulos comerciais, alinhamento palavra a palavra para outras traduções e uma sinopse exaustiva. |
| Biblioteca e atlas | Cinco versões principais, dois léxicos de Strong, o comentário JFB, uma gramática grega e atlas de localidades. Faltam gramáticas hebraicas, outros comentários e léxicos, biblioteca fotográfica, camadas históricas e coleções extrabíblicas. |
| Organização e ensino | Notas por versículo e capítulo, cartões de vocabulário com revisão espaçada, léxico pessoal, listas, concordância, relatórios e exportação TSV. Faltam editor de texto rico, leitura em voz alta e gerenciador de links. |
| Versificação | Equivalências integrais conhecidas WLC–KJV para referências cruzadas e comentário. A comparação geral de edições usa as referências impressas. |

## Importar edições e obras locais

Em **Ferramentas → Importação e exportação**, abra **Importar** ou **Exportar** e escolha o tipo de texto.
Importações ficam no dispositivo. **Importar JSON colado** aceita o conteúdo
copiado para a área de transferência.

| Tipo | Importação | Exportação |
| --- | --- | --- |
| Bíblia | JSON, VPL/TXT, OSIS/XML, USFM/SFM, CSV e TSV | JSON, VPL, OSIS, USFM, CSV e TSV |
| Léxico | JSON, CSV e TSV | JSON, CSV e TSV |
| Comentário | JSON, CSV e TSV | JSON, CSV e TSV |
| Obra de referência | JSON, TXT e Markdown | JSON, TXT e Markdown |

Todos os tipos aceitam ZIP com um texto compatível ou GZIP com a extensão
interna no nome, como arq.json.gz. A importação de Bíblia também aceita ZIP
com vários livros USFM. A exportação oferece ZIP, GZIP e arquivo simples.
Em CSV e TSV, use duas colunas, com referência ou identificador na primeira
e conteúdo na segunda. Separe com vírgula em CSV ou tabulação em TSV.

O JSON da Bíblia preserva as anotações de palavras e a direção de leitura.
OSIS e USFM são importados e exportados como texto dos versículos. Módulos
compilados ou protegidos do BibleWorks requerem conversão autorizada para um
formato compatível. O importador LXT continua disponível.

### Edições bíblicas

O formato versículo por linha (VPL) usa uma referência seguida do texto,
como no *Version Database Compiler* do BibleWorks. O hermenegese aceita
`.txt`, `.vpl` e `.tsv`, finais de linha LF ou CRLF, comentários de linha
iniciados com `//` e UTF-8 por padrão. UTF-16 com BOM e Windows-1252
também são aceitos na importação.
Para grego e hebraico, escolha a opção Unicode quando exportar.

```text
// Exemplo de formato, com texto próprio
Gen 1:1 Texto do primeiro versículo.
Joh 1:1 Texto de outro versículo.
```

Também é possível importar uma edição anotada em JSON:

```json
{
  "edicao": "Minha edição",
  "versiculos": [
    {
      "referencia": "João 1:1",
      "texto": "Ἐν ἀρχῇ ἦν ὁ λόγος.",
      "palavras": [
        {
          "forma": "λόγος",
          "lema": "λόγος",
          "glosa": "palavra, discurso",
          "morfologia": "N-NSM",
          "strong": "G3056"
        }
      ]
    }
  ]
}
```

O campo `palavras` é opcional. Use `"palavrasPosicionais":true` quando as
anotações estiverem na ordem das palavras do versículo. Edições em hebraico
ou árabe podem
incluir `"direcao":"rtl"`. Cada edição precisa de um nome exclusivo e de
referências sem duplicatas. A edição importada fica disponível no seletor
de pesquisa e na comparação de edições.

### Comentários, léxicos e livros

Use os seguintes formatos JSON. Também é possível abrir um arquivo de texto
ou Markdown como obra de referência em texto simples.

```json
{"tipo":"comentario","titulo":"Meu comentário","entradas":{"Joh 1:1":"Observação sobre o texto."}}
```

```json
{"tipo":"lexico","titulo":"Meu léxico","entradas":{"G3056":"Verbete associado ao número de Strong."}}
```

```json
{"tipo":"obra","titulo":"Minha obra","texto":"Primeiro parágrafo.\n\nSegundo parágrafo."}
```

Abra esses recursos em **Recursos → Biblioteca local**. Os comentários
também aparecem em **Referências** quando há uma entrada para o versículo
ou capítulo atual. Os léxicos aparecem em **Léxico** ao selecionar uma
palavra com número de Strong, lema ou forma correspondente.

## Executar e compilar

Instale o [Flutter stable 3.50.1 ou posterior](https://docs.flutter.dev/install) e configure as
[ferramentas da plataforma](https://docs.flutter.dev/platform-integration).
Execute `flutter doctor -v` para diagnosticar a configuração e `flutter pub get`
para baixar as dependências.

| Destino | Ambiente de compilação | Comando |
| --- | --- | --- |
| Linux | Linux com Clang, CMake, Ninja e GTK 3 | `flutter build linux` |
| Windows | Windows com Visual Studio e a carga de trabalho C++ para desktop | `flutter build windows` |
| macOS | macOS com Xcode | `flutter build macos` |
| Android | Android SDK 36, NDK 28.2.13676358 e JDK 21 | `flutter build apk` |
| iPhone | macOS com Xcode | `flutter build ios --release --no-codesign` |

Para executar em desenvolvimento, use `flutter run -d <dispositivo>`. Para
distribuir no iPhone, configure a equipe e a assinatura no Xcode e use
[`flutter build ipa`](https://docs.flutter.dev/deployment/ios).
Para publicar no Google Play, configure a assinatura Android e use
`flutter build appbundle`.

O workflow **Compilação nativa** pode ser disparado manualmente no GitHub
Actions para verificar as cinco compilações. A compilação iOS nele é sem assinatura.
Os arquivos gerados ficam disponíveis na seção **Artifacts** da execução.
O pacote iOS sem assinatura serve para verificar a compilação. A instalação
em um iPhone exige assinatura e provisionamento. O APK da configuração inicial
usa uma chave de depuração para testes em dispositivos Android.
