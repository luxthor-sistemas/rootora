# Instruções do projeto para agentes

Fonte das regras deste repositório. O que depende da ferramenta (comandos, subagentes, hooks) está na seção "Ferramenta", no fim.

## Projeto

- **Produto:** Rootora 2.0, app Android B2C (pt-BR) de rotina e bem-estar, com assessor pessoal inteligente. Bloqueio/interceptação é legado a remover, não funcionalidade-alvo. Visão em `docs/product-overview.md`.
- **Responsável:** Lucas Diogo. É quem decide regra de negócio, escopo, merge e deploy.
- **Stack atual:** React Native CLI (bare), TypeScript, Kotlin no Android e Firebase Auth, Firestore, Analytics e Crashlytics. **Alvo proposto:** monólito modular Node.js/Fastify, Firebase e Cloud Run, conforme `docs/architecture.md` e ADRs; ainda não implementado. Skills: `stack-react-native` (sem Expo/EAS), `stack-firebase` e `stack-backend` quando aplicável.
- **Mapa de pastas atual:**
  - `src/screens`, `src/components`, `src/navigation`, `src/theme`: interface e navegação.
  - `src/hooks`, `src/domain`, `src/services`, `src/native`: fluxos, regras, Firebase e ponte nativa; testes Jest junto ao código.
  - `android/`: código Kotlin, incluindo legado de bloqueio a retirar; testes em `android/app/src/test/`.
  - `firestore.rules`, `docs/`, `docs/specs/`, `docs/adr/`, `docs/legal/`: regras de acesso e documentação oficial.
- **Integração:** `release/rootora-2.0`; fonte única em `.agents/base-branch.txt`; resolver via `bash scripts/harness/base.sh nome`. Fluxo de integração e limites em `docs/architecture/harness-configuration.md`. Nenhuma mudança de produção.

## Comandos

- Verificação rápida (o que o hook roda): `bash scripts/harness/check.sh`
- Verificação completa (antes do PR): `bash scripts/harness/check.sh completo`
- Instalar: `npm ci` (Node 22.11 ou mais recente).
- Rodar local: `npm start` (Metro) e `npm run android` em outro terminal; `npm run android:wsl` com Metro no WSL2 e emulador no Windows.
- Testes de um arquivo: `npm test -- --runTestsByPath src/services/auth.test.ts`
- Kotlin: `(cd android && ./gradlew test)`. Fora do `check.sh`: rodam no CI (job `kotlin` de `.github/workflows/harness.yml`) quando há mudança em `android/**`. Mudança que envolve bloqueio, permissões ou notificações também é validada em aparelho físico. Localmente, check.sh roda Gradle quando mudanças nativas são detectadas; o CI usa o job kotlin.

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
- Uma feature por vez, backend e contratos antes do frontend. Toda branch de feature parte da integração configurada e todo PR de feature tem essa base.
- Uma feature = uma branch `feat/<NNN-nome>` = uma pasta `docs/specs/<NNN-nome>/` com `spec.md`, `plano.md`, `prototipo.html` (se tem tela) e `revisao.md`.
- Fatia = 1 commit (ou poucos) na branch, com seus testes. O estado vive no `plano.md`, não no histórico da conversa.

## Autonomia (o que você decide sozinho)

Decida e siga em frente: nomes internos, estrutura de funções, bibliotecas já presentes no projeto, refactors locais necessários à fatia, casos de teste além dos CT da spec. Registre decisões não óbvias em uma linha na seção "Decisões" do `plano.md`.

Execução: editar, testar, instalar o que já está no lockfile, commitar, fazer push da branch da feature e abrir PR não pedem autorização. O sandbox da ferramenta e o `guard.sh` seguram o resto: quando o guard pedir confirmação ou bloquear, explique o motivo ao responsável; não procure outro caminho para a mesma ação.

Pare e pergunte ao responsável só quando:
1. a spec não cobre uma regra de negócio, ou parece errada (nunca invente regra);
2. a mudança aumentaria o escopo da spec;
3. a ação é irreversível ou sai do repositório (deploy, dados reais, push em branch protegida (`main`, integração, histórico), apagar dados). Push da branch da feature e PR não contam;
4. precisa de dependência nova com impacto relevante (tamanho, licença, segurança).

Ao perguntar, traga a sua recomendação e o motivo. Uma pergunta por vez.

## Regras inegociáveis

1. Nada de segredo em arquivo versionado, log, teste ou comentário. `.env*` não é lido nem editado (só `.env.example`).
2. Toda regra crítica é garantida no servidor (API, Cloud Function ou regras do Firebase). UI só esconde.
3. Todo acesso a dado por ID confere dono/tenant na consulta (BOLA). Ver skill `seguranca`.
4. Comportamento novo ou alterado vem com teste. Cada CT da spec tem um teste com o ID no nome (`CT-03: ...`).
5. Migration ou regra de dados já aplicada não é editada; crie uma nova.
6. Não altere arquivos listados em `.agents/protegidos.txt` (o hook bloqueia). Se um parecer errado, descreva a divergência.
7. Não faça push direto na `main`, na integração configurada ou em `archive/*`, não apague essas branches, não faça push forçado, merge de PR nem deploy. O responsável faz.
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
