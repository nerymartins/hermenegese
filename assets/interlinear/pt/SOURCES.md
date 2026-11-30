# Interlinear reverso em português

Os arquivos deste diretório são uma adaptação dos capítulos publicados pela
[Bíblia Interlinear (BLIVRE)](https://github.com/josafams/biblia-interlinear)
em [josafams.github.io](https://josafams.github.io/biblia-interlinear/).
A adaptação extrai os versículos, associa cada segmento do português à forma
original pelo alinhamento publicado, remove as barras de segmentação
morfêmica e ordena os grupos pelo texto português. Os vínculos são em grande
parte estatísticos e podem conter erros. Versículos sem ligação registrada
continuam disponíveis como texto corrido.

- Bíblia Livre, © Diego Santos, Mario Sérgio e Marco Teles,
  [projeto Bíblia Livre](https://sites.google.com/site/biblialivre).
  Usa a revisão de fevereiro de 2018 no Antigo Testamento, com lacunas
  preenchidas pela edição de 2017, também usada no Novo Testamento.
  Licenças [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) e
  [CC BY 3.0 Brasil](https://creativecommons.org/licenses/by/3.0/br/),
  respectivamente.
- Original work of the Open Scriptures Hebrew Bible available at
  https://github.com/openscriptures/morphhb. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- SBL Greek New Testament, © 2010 Society of Biblical Literature e Logos
  Bible Software. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
  A edição de origem omite os sinais do aparato da apresentação, e
  Romanos 16:25–27 vem do aparato.
- MorphGNT: edição SBLGNT, J. K. Tauber.
  [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- Alinhamento e preparação do corpus por Bíblia Interlinear (BLIVRE).
  Os arquivos derivados neste diretório são distribuídos sob
  [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
  [Créditos e licenças da fonte](https://github.com/josafams/biblia-interlinear/blob/main/docs/LICENCAS.md).

Foram convertidos 1.189 capítulos, com 31.166 referências. Para regenerar os
arquivos, organize os capítulos de origem como dados/cap/<livro>/<capítulo>.js
e execute na raiz do projeto:

    python3 tools/prepare_interlinear_pt.py /pasta/dados/cap assets/interlinear/pt
