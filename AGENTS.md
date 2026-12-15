# Instruções do projeto para agentes

Fonte das regras deste repositório. O que depende da ferramenta (comandos, subagentes, hooks) está na seção "Ferramenta", no fim.

## Projeto

- **Produto:** Rootora, app Android em português do Brasil para reduzir a procrastinação e o uso automático do celular com tarefas, sessões de foco e consulta ao tempo de uso. A 2.0 retira bloqueio e interceptação de apps e o streak da 1.x.
- **Responsável:** Lucas Diogo é o único membro da equipe. Ele desenvolve, decide regras e escopo, aprova as entregas, faz o merge e decide o deploy. Os agentes apoiam o trabalho técnico.
- **Stack:** React Native CLI, TypeScript, Android/Kotlin e Firebase Auth, Firestore, Analytics e Crashlytics, sem servidor próprio. Detalhes em `docs/architecture.md`. Skills `stack-react-native` (orientações aplicáveis ao React Native CLI) e `stack-firebase`.
- **Mapa de pastas**
  - `src/screens`, `src/components`, `src/navigation` e `src/theme` contêm a interface e a navegação.
  - `src/hooks`, `src/domain`, `src/services` e `src/native` contêm fluxos, regras de negócio, integração com Firebase e ponte nativa. Os testes Jest ficam junto ao código.
  - `android/` contém o motor de bloqueio e interceptação em Kotlin. Os testes ficam em `android/app/src/test/`.
  - `firestore.rules` define o acesso aos dados. `docs/specs` guarda as especificações de features, `docs/adr` registra decisões técnicas e `docs/legal` reúne os textos legais.
- **Referências de produto:** Para manutenção, consulte `docs/projeto/spec.md`, `docs/projeto/regras-de-negocio.md` e `docs/projeto/design-system.md`. `docs/product-overview.md`, `docs/roadmap.md` e `docs/design-system.md` descrevem a proposta 2.0. A spec aprovada de cada feature define o que muda. Atualize as referências vigentes afetadas no mesmo commit da implementação.

## Comandos

- Verificação rápida (o que o hook roda): `bash scripts/harness/check.sh`
- Verificação completa (antes do PR): `bash scripts/harness/check.sh completo`
- Instalar dependências com `npm ci` (Node 22.11 ou mais recente).
- Rodar local com `npm start` para iniciar o Metro e `npm run android` em outro terminal. Use `npm run android:wsl` com Metro no WSL2 e emulador no Windows.
- Rodar um arquivo de teste com `npm test -- --runTestsByPath src/services/auth.test.ts`.
- Rodar os testes Kotlin com `(cd android && ./gradlew test)`. Como o wrapper Gradle fica em `android/`, o `check.sh` na raiz não executa essa etapa.

O `check.sh` detecta Node, Gradle e Python sozinho e devolve só as falhas (log completo em `.harness/ultimo-check.log`). Se o projeto precisar de outra coisa, crie `scripts/check.local.sh`.

## Fluxo de trabalho

Feature com tela, várias regras ou documentos do cliente: especificação e protótipo nascem no chat (claude.ai ou ChatGPT, com `chat/INSTRUCOES-PROJETO.md`). Feature pequena pode ser especificada aqui pela própria `iniciar-feature`.

| Situação | Trilha | Caminho |
|---|---|---|
| Feature nova ou mudança de regra | padrão ou crítica | `iniciar-feature` → `implementar` (uma fatia, ou `todas`) → `revisar` → PR |
| Projeto novo, ou stack/estrutura mudou | — | `configurar-projeto` |
| Bug, ajuste visual, refactor pequeno, dependência (até ~1 dia, sem regra nova) | rápida | `ajuste-rapido` |
| "Onde estamos? O que falta?" | — | `status` |

- **Trilha crítica** quando a mudança toca algum caminho de `.agents/trilha-critica.txt` (autenticação, permissões, regras do Firebase, pagamento, migrations, infra, CI, harness). Muda só o rigor da revisão, não o fluxo.
- Uma feature = uma branch `feat/<NNN-nome>` = uma pasta `docs/specs/<NNN-nome>/` com `spec.md`, `plano.md`, `prototipo.html` (se tem tela) e `revisao.md`.
- Fatia = 1 commit (ou poucos) na branch, com seus testes. O estado vive no `plano.md`, não no histórico da conversa.

## Autonomia (o que você decide sozinho)

Decida e siga em frente: nomes internos, estrutura de funções, bibliotecas já presentes no projeto, refactors locais necessários à fatia, casos de teste além dos CT da spec. Registre decisões não óbvias em uma linha na seção "Decisões" do `plano.md`.

Execução: editar, testar, instalar o que já está no lockfile, commitar, fazer push da branch da feature e abrir PR não pedem autorização. O sandbox da ferramenta e o `guard.sh` seguram o resto: quando o guard pedir confirmação ou bloquear, explique o motivo ao responsável; não procure outro caminho para a mesma ação.

Pare e pergunte ao responsável só quando:
1. a spec não cobre uma regra de negócio, ou parece errada (nunca invente regra);
2. a mudança aumentaria o escopo da spec;
3. a ação é irreversível ou sai do repositório (deploy, dados reais, push na `main`, apagar dados). Push da branch da feature e PR não contam;
4. precisa de dependência nova com impacto relevante (tamanho, licença, segurança).

Ao perguntar, traga a sua recomendação e o motivo. Uma pergunta por vez.

## Regras inegociáveis

1. Nada de segredo em arquivo versionado, log, teste ou comentário. `.env*` não é lido nem editado (só `.env.example`).
2. Toda regra crítica é garantida no servidor (API, Cloud Function ou regras do Firebase). UI só esconde.
3. Todo acesso a dado por ID confere dono/tenant na consulta (BOLA). Ver skill `seguranca`.
4. Comportamento novo ou alterado vem com teste. Cada CT da spec tem um teste com o ID no nome (`CT-03: ...`).
5. Migration ou regra de dados já aplicada não é editada; crie uma nova.
6. Não altere arquivos listados em `.agents/protegidos.txt` (o hook bloqueia). Se um parecer errado, descreva a divergência.
7. Não faça push na `main`, push forçado, merge de PR nem deploy. O responsável faz.
8. Não declare pronto com `check.sh` falhando. Se não conseguir resolver em 3 tentativas, pare e explique.
9. Mudança de regra, valor ou critério na `spec.md` durante a implementação só com confirmação do responsável, citando "decisão do responsável em AAAA-MM-DD".

## Economia de contexto (sem perder qualidade)

- Use busca (`grep`/`rg`/glob) antes de abrir arquivos; abra só o trecho necessário. Documentos longos: leia a seção, não o arquivo inteiro.
- Não releia um arquivo que você acabou de editar para conferir.
- Saída de teste e build: use `check.sh` (só falhas). Não cole logs inteiros na conversa.
- Subagentes recebem caminhos, não conteúdo colado; devolvem no máximo 15–20 linhas.
- Fatia concluída e commitada: comece a próxima em contexto limpo (comando na seção "Ferramenta"). O `plano.md` guarda o estado.
- Busca ampla ("onde está X?", "quem chama Y?"): delegue ao subagente `explorador`.

## Squad (subagentes)

Definidos uma vez em `.agents/agents/` (modelo e esforço por nível em `.agents/modelos.toml`) e gerados para a ferramenta por `python3 scripts/harness/gerar_agentes.py`. Não edite os arquivos gerados.

| Papel | Subagente / skill | Quando |
|---|---|---|
| Arquiteto sênior | `arquiteto` (modelo forte) | Planejar feature crítica, grande ou com várias camadas; decisão técnica difícil; ADR. Feature pequena a sessão planeja |
| Dev | sessão principal ou `dev` | Uma fatia: a sessão. `implementar todas`: um `dev` por fatia, em sequência, cada um com contexto limpo |
| QA | `qa` / `qa-critico` (risco de mudança sensível) | Revisão em contexto limpo, sem editar código: spec cumprida, regras inegociáveis, quebra e vulnerabilidade. Melhorias vão para `docs/pendencias.md` |
| Explorador | `explorador` (modelo leve) | Busca somente leitura |
| PM | skill `produto` (e o chat) | Visão, escopo, roadmap |
| UX | skill `prototipar` (e o chat) | Protótipo e estados de tela |
| Gerente de projeto | skill `status` + `docs/roadmap.md` | Onde estamos, próximo passo, riscos |

Como acionar um subagente: ver seção "Ferramenta". Se subagentes não estiverem disponíveis, execute a skill correspondente numa sessão nova.

## Skills

Fluxo: `iniciar-feature`, `planejar`, `implementar`, `revisar`, `ajuste-rapido`, `status`, `configurar-projeto`.
Qualidade: `criterios-revisao` (fonte única do que bloqueia), `seguranca`, `testes`.
Produto e design: `produto`, `arquitetura`, `prototipar`.
Stack: `stack-web-react`, `stack-firebase`, `stack-react-native`, `stack-backend`.

## Pronto significa

Critérios (CA) da fatia atendidos, CT com teste passando e com evidência na matriz do `plano.md` (`rastrear.py` verde), `check.sh` verde, `plano.md` atualizado (fatia `[x]` e painel), commit feito. Feature pronta para PR só com `revisao.md` dizendo **APROVADO** no commit atual e o aceite do responsável registrado.

## Commits e PR

Conventional Commits (`feat(escopo): ...`, `fix`, `test`, `docs`, `refactor`, `chore`). PR com o modelo de `.github/pull_request_template.md`.

<!-- harness:ferramenta (gerado pelo instalador; não edite entre os marcadores) -->
## Ferramenta

### Claude Code

- **Skills:** `.claude/skills/`. Chame com `/nome` (ex.: `/implementar todas`) ou peça em linguagem natural.
- **Subagentes:** `.claude/agents/` (gerados). Acione pela ferramenta de agentes com o nome do subagente.
- **Contexto:** fatia commitada → `/clear`; contexto grande no meio da fatia → `/compact`. A barra de status avisa acima de 100 mil tokens.
- **Perguntas ao responsável:** use a ferramenta de perguntas com opções, com a sua recomendação primeiro.
- **Modelo da sessão:** Sonnet para implementar; troque com `/model`. Os subagentes têm o próprio modelo.
- **Permissões** (`.claude/settings.json`): edições aceitas sem perguntar (`acceptEdits`) e comandos rodando no sandbox sem perguntar (escrita no projeto e nos caches de pacote, rede só para registries e GitHub, credenciais do usuário ocultas). `git push/fetch/pull`, `gh` e `docker` rodam fora do sandbox, liberados pelas regras `allow`. Comando que falha por causa do sandbox (domínio fora da lista, escrita fora do projeto): diga o que precisa; não repita fora do sandbox sem explicar.
- **Hooks** (`.claude/settings.json`): `guard.sh` antes de cada ferramenta, `auditar.sh` depois de cada comando e edição (trilha em `.harness/auditoria.log`, que você não altera) e `verificar.sh` ao fim do turno. O guard libera, pede confirmação ao responsável (git que descarta trabalho, escrita fora do repositório, arquivos que controlam o harness) ou bloqueia. Se bloquear, corrija a causa; não tente contornar por outro comando ou outra ferramenta.

### Codex

- **Skills:** `.agents/skills/`. Chame com `$nome` (ex.: `$implementar todas`) ou peça em linguagem natural.
- **Subagentes:** `.codex/agents/*.toml` (gerados). Peça para criar (spawn) o agente pelo nome. No máximo 3 ao mesmo tempo e sem subagente criando subagente (`.codex/config.toml`).
- **Contexto:** fatia commitada → `/new`; contexto grande no meio da fatia → `/compact`.
- **Perguntas ao responsável:** opções numeradas em texto, com a sua recomendação primeiro.
- **Modelo da sessão:** `gpt-6.1-terra` para implementar; troque com `/model`. Os subagentes têm o próprio modelo.
- **Permissões** (`.codex/config.toml`): sandbox `workspace-write` com aprovação `on-request`. Edição e comando dentro do workspace rodam sem pedir; rede está desligada, então instalar pacote, `git fetch/push` e `gh` pedem aprovação. Peça a aprovação dizendo o comando e o motivo.
- **Hooks** (`.codex/hooks.json`, exigem projeto confiável e revisão em `/hooks`): `guard.sh` antes de shell e `apply_patch`, `auditar.sh` depois (trilha em `.harness/auditoria.log`, que você não altera), `verificar.sh` ao fim do turno. O Codex não tem confirmação vinda de hook: o que no Claude pediria confirmação (git que descarta trabalho, escrita fora do repositório, arquivos que controlam o harness) aqui é bloqueado com o motivo. Explique ao responsável e peça que ele execute; não contorne por outro comando. Mesmo assim, rode `bash scripts/harness/check.sh` antes de dizer que terminou (regra 8): a verificação de fim de turno pode não estar ativa.
<!-- /harness:ferramenta -->
