# Publicação no GitHub

O usuário autorizou a publicação automática das mudanças do hermenegese
no repositório `origin` (`nerymartins/hermenegese`).

Ao concluir uma tarefa que altere o projeto, revise o diff, execute as
verificações pertinentes, faça commit das alterações validadas e envie-as
ao GitHub. Use o branch de trabalho e respeite as proteções do remoto.
Informe o commit publicado no resumo da tarefa.

Inclua os arquivos da tarefa. Mantenha arquivos de uso pessoal, módulos
bíblicos licenciados para instalação local, credenciais e saídas de
compilação fora do commit. Preserve alterações alheias à tarefa.
Se o envio falhar, informe o impedimento e o commit local, quando houver.

# Manual de uso

O README.md é a fonte do manual disponível em Ajuda → Manual de uso.
Atualize as instruções no mesmo commit sempre que adicionar ou modificar
uma função ou interação visível ao usuário.

# Projeto e sincronização com o Codex

Este arquivo (`AGENTS.md`) é a fonte única de instruções compartilhada
entre os agentes que trabalham neste repositório, incluindo o Codex e
o OpenCode. Não duplique instruções em `.codex/` ou `.agents/`: esses
diretórios guardam apenas estado local de cada ferramenta e ficam fora
do Git (ver `.gitignore`).

O hermenegese é um aplicativo Flutter (pubspec: `hermenegese`, Flutter
stable 3.50.1 ou posterior, Dart `^3.14.0`) de auxílio exegético em
português. A versão atual fica em `pubspec.yaml`; mudanças apenas de
documentação ou de instruções ao agente não exigem bump de versão.

O projeto foi renomeado de ScriptureForge para hermenegese, inclusive
no endereço do repositório (`nerymartins/hermenegese`). Sessões antigas
do Codex podem apontar para os caminhos anteriores
(`/home/hugo/ScriptureForge` e `/home/hugo/ScriptureForge Online`);
nesta máquina esses nomes são symlinks para as pastas atuais
(`hermenegese` e `hermenegese online`). Ao abrir o projeto numa
ferramenta, prefira o caminho atual `/home/hugo/hermenegese`.

A pasta irmã `hermenegese online` é um projeto separado (versão web),
com arquivos protegidos por direitos autorais de uso restrito ao site.
Nunca inclua arquivos dela neste repositório.

Antes de trabalhar, sincronize com o remoto e confirme a árvore limpa:

```sh
git fetch origin
git pull --ff-only   # ou: git status -sb
```

Codex e OpenCode trabalham na mesma pasta e no mesmo branch
(`master`); a fonte da verdade é `origin/master`. Não crie cópias
paralelas do código-fonte: divergência entre ferramentas se resolve
por commit e push, conforme a seção de publicação acima.

## Estrutura

| Pasta/arquivo | Conteúdo |
| --- | --- |
| `lib/` | Código Dart do aplicativo (`main.dart` e módulos de busca, léxico, leitura e ferramentas) |
| `assets/` | Corpora textuais, léxicos, glossas, fontes (Tinos) e dados de referência incluídos no app |
| `tools/prepare_*.py` | Geradores dos dados de `assets/`; ao regenerar, preserve créditos e licenças em `assets/corpora/SOURCES.md` |
| `android/`, `ios/`, `linux/`, `macos/`, `windows/` | Projetos nativos de cada plataforma |
| `.github/workflows/build.yml` | Workflow manual "Compilação nativa" das cinco plataformas |
| `README.md` | Manual de uso em português, distribuído dentro do aplicativo |
| `CHANGELOG.md` | Histórico por versão, acessível em Ajuda → Atualizações |

## Comandos

```sh
flutter pub get
flutter analyze                 # verificação mínima (não há suíte de testes versionada)
flutter run -d <dispositivo>    # desenvolvimento
flutter build linux             # ou windows, macos, apk
flutter build ios --release --no-codesign
```

Detalhes de pré-requisitos por plataforma estão na seção
"Executar e compilar" do `README.md`.

## Convenções

- Mensagens de commit em português, curtas, como no histórico
  (`Padroniza o painel contínuo de análise lexical`).
- Interface, manual e comentários voltados ao usuário em português.
- Ao alterar uma função visível ao usuário, atualize o `README.md` no
  mesmo commit (seção "Manual de uso" acima).
- Mantenha fora do Git: módulos bíblicos licenciados de instalação
  local (pasta `Textos Bíblicos/`), saídas de compilação (`build/`),
  credenciais e o estado local dos agentes (`.codex/`, `.agents/`).
- Preserve alterações alheias à tarefa que estejam na árvore.
