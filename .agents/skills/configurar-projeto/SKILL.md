---
name: configurar-projeto
description: Configura o harness para o projeto real - preenche Projeto e Comandos do AGENTS.md com comandos conferidos, registra as convenções do código na skill stack-projeto, ajusta trilha crítica (medindo a cobertura), protegidos e domínios do sandbox às pastas e manifestos do projeto, confere o check e prepara a especificação no claude.ai. Idempotente. Use depois de instalar o harness, depois de criar a base do código, ou quando estrutura, scripts ou stack mudarem.
---

Trabalho de inspeção, sem entrevista. Pergunte só o que não dá para descobrir no repositório, tudo de uma vez no fim.

Os arquivos das seções 5 a 7 (`scripts/check.local.sh`, `.agents/trilha-*.txt`, `.agents/protegidos.txt`, `.claude/settings.json`) controlam as proteções do harness: o guard pede confirmação ao responsável para cada um (no Codex, bloqueia). Prepare todas as mudanças, mostre-as juntas e só então grave. Se a sessão foi aberta com `HARNESS_AUTORIZAR_CONFIG=1`, grava direto.

**Idempotente de verdade:** rodar de novo reescreve o que esta skill gerou (bloco do projeto nas trilhas e nos protegidos, `stack-projeto`) a partir do repositório de hoje. Nada é só acrescentado, e o que sumiu do código sai.

## 1. Ler
- `docs/product-overview.md`, `docs/architecture.md`, `README.md`, `.env.example`, workflows de CI e a árvore até 3 níveis (sem `node_modules`, `build`, `dist`, `.git`).
- Manifestos e configuração de pacotes: `package.json` de cada pacote, `.npmrc`/`.yarnrc.yml`, `app.json`/`app.config.*`, `eas.json`, `firebase.json`, `firestore.rules`, `settings.gradle*`/`build.gradle*`, `pyproject.toml`/`pip.conf`.
- Código, por amostra: 2 ou 3 arquivos de cada camada (rota ou handler, caso de uso, persistência, tela), os testes que já existem e as migrations ou regras de dados.
- `git remote get-url origin`.

Use busca; não abra arquivo grande inteiro. Faltando `product-overview.md` ou `architecture.md` preenchidos: anote como lacuna (são feitos pelas skills `produto` e `arquitetura`, de preferência na sessão do claude.ai com o Projeto do produto) e siga com o que der.

## 2. `AGENTS.md` (só as seções "Projeto" e "Comandos")
- Produto em uma linha, responsável (se não souber, pergunte), stack, **skill de stack** (uma ou mais entre `stack-web-react`, `stack-firebase`, `stack-react-native`, `stack-backend`, mais `stack-projeto` quando a seção 3 a gerar), mapa de pastas em 3 a 6 linhas.
- **Comandos conferidos**, nunca inventados:
  - *testes de um arquivo*: rode-o contra um teste que já existe (o mais rápido) e confirme que roda só aquele arquivo e termina. É o comando que o `dev` usa para ver o teste falhar antes de corrigir.
  - *rodar local*: confirme que o script existe no manifesto; não suba o servidor.
  - Comando que não existe ou falhou: não grave. Deixe `[PREENCHER]` e diga no retorno o motivo e que esta skill deve rodar de novo.
- Mantenha o arquivo abaixo de ~130 linhas e não duplique regra que já está numa skill.
- Não altere o bloco entre os marcadores `harness:ferramenta`: o instalador o reescreve a cada atualização.

## 3. Convenções do código: skill `stack-projeto`
As skills de stack do núcleo são genéricas. As decisões que o `planejar` e o `dev` mais erram (onde fica cada coisa, como se chama, como se testa) são do projeto e estão no código. Registre-as para que ninguém decida de novo.
- **Só com código suficiente:** pelo menos um fluxo de ponta a ponta (rota → caso de uso → persistência, ou tela → API) com teste. Senão, lacuna: "rodar de novo depois da base do código".
- **Onde:** `stack-projeto/SKILL.md` na pasta de skills do projeto (`.agents/skills/`; na instalação só Claude Code, `.claude/skills/`). É skill do projeto: a reinstalação não a toca, e esta skill a reescreve inteira quando roda de novo.
- **Frontmatter:** `name: stack-projeto` e `description: Convenções reais deste projeto (camadas, nomes, testes, erros, dados, telas), tiradas do código. Use junto com a skill de stack do núcleo ao planejar, implementar ou revisar.`
- **Conteúdo** (até ~80 linhas), cada item com um exemplo `arquivo:linha` que existe hoje:
  - **Camadas:** onde fica rota ou handler, caso de uso, domínio, persistência, tela, hook ou cliente de dados; o que cada uma pode importar.
  - **Nomes:** arquivos, classes, funções, rotas, tabelas ou coleções.
  - **Testes:** framework, onde ficam, nome do arquivo, como entram pela porta de produção (cliente HTTP de teste, emulador, render da tela), fábricas e fixtures, como rodar um só.
  - **Erros:** formato da resposta de erro e como a tela o mostra.
  - **Dados:** como criar migration ou regra (nome, numeração, pasta), onde há transação.
  - **Telas** (se há UI): componentes do kit, como a tela chama a API, estados de carregando, vazio e erro.
- **Regras:** só o que você viu no código. Nada que já está em `docs/coding-standards.md` ou na skill de stack do núcleo. Dois jeitos convivendo para a mesma coisa: pergunte ao responsável qual vale (no fim, junto com as outras perguntas) e registre o outro como "não copiar".

## 4. `docs/design-system.md` (só se o projeto tem UI)
Preencha "Arquivo de tokens no código" e a seção "Kit no código" com os caminhos **reais** (CSS de tokens, CSS de componentes e, se já existe, um `prototipo.html` aprovado com a moldura do app). O `prototipar` copia esses arquivos para o protótipo. O que não existe: "não há".

## 5. Verificação rápida
- `bash scripts/harness/check.sh` precisa rodar algo útil e terminar em poucos minutos. Se não roda nada, ou demora demais, proponha (e, com ok, crie) um script `"check"` no `package.json` que use os arquivos alterados: `vitest related --run $HARNESS_ARQUIVOS` ou `jest --findRelatedTests $HARNESS_ARQUIVOS`, mais typecheck e lint.
- Projeto que precisa de emulador, ordem entre pacotes ou outra linguagem: crie `scripts/check.local.sh` mínimo.

## 6. Trilha crítica, trilha sensível e protegidos
- **Bloco do projeto:** em `.agents/trilha-critica.txt`, `.agents/trilha-sensivel.txt` e `.agents/protegidos.txt`, as linhas do projeto ficam entre `# >>> projeto (configurar-projeto)` e `# <<< projeto`. A cada execução, reescreva o bloco inteiro a partir das pastas reais de hoje (pasta que sumiu sai). Fora do bloco ficam os padrões genéricos do núcleo e as linhas que o responsável escreveu à mão: não mexa nelas, e não repita no bloco o que já está fora. Arquivo sem os marcadores (instalação antiga): crie o bloco no fim e, para linha que parece ter vindo de uma execução antiga, pergunte se pode ir para o bloco.
- **Trilha crítica:** regex das pastas reais que tocam autenticação e sessão, permissões e papéis, regras do Firebase, pagamento e cobrança, dados pessoais, migrations, infraestrutura, deploy e CI.
- **Trilha sensível** (a parte da crítica revisada pelo modelo forte): só o que, se errado, vira vulnerabilidade, perda de dado ou cobrança errada (autenticação, permissões, pagamento, migrations, regras de acesso, infraestrutura). CI e funções em geral ficam só na crítica.
- **Meça:** `bash scripts/harness/trilha.sh --cobertura` antes e depois. Acima de 30% (o script avisa), a trilha deixou de separar o que é risco: cadastro comum e tela sem regra sensível saem, mesmo que pareçam importantes. Confira um caso com `bash scripts/harness/trilha.sh` numa mudança simulada.
- **Protegidos:** proponha só o que de fato não deve ser editado por agente (testes de referência com valor de fonte externa, migrations já aplicadas em produção, arquivos gerados). Na dúvida, não proteja: arquivo protegido demais vira atrito.

## 7. Domínios do sandbox
Os domínios que install, build e testes usam e que não estão em `sandbox.network.allowedDomains` do `.claude/settings.json` nem em `[permissions.harness.network.domains]` do `.codex/config.toml` (os que existirem no projeto): o registry do `.npmrc`/`.yarnrc.yml`, os repositórios do `settings.gradle*`/`build.gradle*`, o `index-url` do pip ou do `pyproject.toml`. Só domínio escrito num desses arquivos; não invente. Proponha junto com as outras mudanças de proteção. O agente do Codex não grava em `.codex/`: rodando nele, cite as linhas no retorno para o responsável colar.

## 8. Especificação no claude.ai
A skill `especificar` roda numa sessão do claude.ai sobre o repositório no GitHub, lendo as skills da `main`.
- Do `git remote get-url origin`, tire `dono/repositorio`. Sem remote no GitHub: lacuna ("a especificação no claude.ai precisa do repositório no GitHub").
- `git fetch origin` e `git ls-tree -d origin/main` no caminho da pasta de skills do projeto mais `/especificar`. Ausente: "a `especificar` só aparece para o claude.ai depois do merge do harness na `main`".
- No retorno, entregue o bloco de `chat/INSTRUCOES-PROJETO.md` (o trecho depois do `---`) com `<DONO/REPOSITORIO>` trocado, pronto para colar nas instruções do Projeto. Não edite o arquivo: o instalador o sobrescreve.

## 9. Conferir e retornar
- `bash scripts/harness/testes/rodar.sh` verde.
- Retorno em até 15 linhas: o que foi preenchido; comandos conferidos (e os que ficaram `[PREENCHER]`, com o motivo); `stack-projeto` criada, atualizada ou adiada; cobertura da trilha crítica e da sensível, antes e depois; o que foi protegido; domínios propostos; repositório e se a `especificar` já está na `main`; lacunas; perguntas; e se a skill precisa rodar de novo (ex.: depois da base do código).
- Depois das 15 linhas, o bloco das instruções do Projeto (seção 8), se houver remote.
