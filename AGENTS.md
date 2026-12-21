# Instruções do projeto para agentes

Fonte das regras deste repositório. O que depende da ferramenta (comandos, subagentes, hooks) está na seção "Ferramenta", no fim.

## Projeto

- **Produto:** Rootora, app Android em pt-BR de rotina e bem-estar, com assessor pessoal inteligente na visão do Rootora 2.0 em `docs/product-overview.md`.
- **Responsável:** Lucas Diogo. Decide regra de negócio, escopo, merge e deploy.
- **Stack atual:** React Native CLI, TypeScript, Kotlin no Android e Firebase Auth, Firestore, Analytics e Crashlytics. Use `stack-react-native`, `stack-firebase` e `stack-projeto`. O backend Node.js/TypeScript em Cloud Run faz parte da arquitetura-alvo em `docs/architecture.md`.
- **Mapa de pastas**
  - `src/screens/`, `src/components/`, `src/navigation/` e `src/theme/` concentram a interface.
  - `src/hooks/`, `src/domain/`, `src/services/` e `src/native/` contêm fluxos, regras, integrações e pontes nativas, com testes Jest junto ao código.
  - `android/` contém o app nativo e os testes Kotlin em `android/app/src/test/`.
  - `firestore.rules` e `firebase.json` configuram acesso a dados e hospedagem. `docs/` reúne decisões, specs e páginas legais.

## Comandos

- Verificação rápida (o que o hook roda): `bash scripts/harness/check.sh`
- Verificação completa (antes do PR): `bash scripts/harness/check.sh completo`
- Rodar local: `npm start` (Metro) e, em outro terminal, `npm run android`. Para Metro no WSL2 com emulador no Windows, use `npm run android:wsl`.
- Testes de um arquivo: `npm test -- --runInBand --runTestsByPath src/services/auth.test.ts`. Substitua o caminho pelo arquivo desejado.

No Rootora, o `check.sh` executa typecheck, lint e Jest. O Gradle do Android tem wrapper em `android/` e fica fora desse check. O log completo fica em `.harness/ultimo-check.log`.

## Fluxo de trabalho

Toda feature nasce na skill `especificar`: refinamento, entrevista até não sobrar dúvida, `spec.md`, `prototipo.html` (se tem tela) e `plano.md`, com uma única aprovação do responsável; ela publica a branch `feat/<NNN-nome>` e devolve o comando para seguir aqui. Caminho normal: sessão do claude.ai com o repositório e o Projeto do produto, onde ficam os documentos do cliente (`chat/INSTRUCOES-PROJETO.md`). Feature sem documento do cliente pode ser especificada aqui mesmo, pela mesma skill.

| Situação | Trilha | Caminho |
|---|---|---|
| Feature nova ou mudança de regra | padrão ou crítica | `especificar` → `iniciar-feature` → `implementar` (uma fatia, ou `todas`) → `revisar` → PR |
| Projeto novo, ou stack/estrutura mudou | — | `configurar-projeto` |
| Bug, ajuste visual, refactor pequeno, dependência (até ~1 dia, sem regra nova) | rápida | `ajuste-rapido` |
| "Onde estamos? O que falta?" | — | `status` |

- **Trilha crítica** quando a mudança toca algum caminho de `.agents/trilha-critica.txt` (autenticação, permissões, regras do Firebase, pagamento, migrations, infra, CI, harness). Muda só o rigor da revisão, não o fluxo.
- Uma feature = uma branch `feat/<NNN-nome>` = uma pasta `docs/specs/<NNN-nome>/` com `spec.md`, `plano.md`, `prototipo.html` (quando a seção Telas da spec lista tela; nunca em outra pasta) e `revisao.md`.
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
| PM e analista de requisitos | skills `produto` e `especificar` | Visão, escopo, roadmap; refinamento, entrevista, spec e plano com uma aprovação |
| UX | skill `prototipar` (chamada pela `especificar`) | Protótipo e estados de tela |
| Revisor de spec | `revisor-spec` (modelo forte) | Spec da trilha crítica ou grande, em contexto limpo, antes da aprovação |
| Gerente de projeto | skill `status` + `docs/roadmap.md` | Onde estamos, próximo passo, riscos |

Como acionar um subagente: ver seção "Ferramenta". Se subagentes não estiverem disponíveis, execute a skill correspondente numa sessão nova.

## Skills

Fluxo: `especificar`, `iniciar-feature`, `planejar`, `implementar`, `revisar`, `ajuste-rapido`, `status`, `configurar-projeto`.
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
- **Permissões** (`.claude/settings.json`): o modo vem de `~/.claude/settings.json` do responsável (recomendado: `auto`); comandos rodam no sandbox sem perguntar (escrita no projeto e nos caches de pacote, rede só para registries e GitHub, credenciais do usuário ocultas). `git push/fetch/pull`, `gh` e `docker` rodam fora do sandbox, liberados pelas regras `allow`. No push, escreva sempre o destino: `git push origin feat/<nome>`. Comando que falha por causa do sandbox (domínio fora da lista, escrita fora do projeto): diga o que precisa; não repita fora do sandbox sem explicar.
- **Hooks** (`.claude/settings.json`): `guard.sh` antes de cada ferramenta, `auditar.sh` depois de cada comando e edição (trilha em `.harness/auditoria.log`, que você não altera) e `verificar.sh` ao fim do turno. O guard libera, pede confirmação ao responsável (git que descarta trabalho, escrita fora do repositório, arquivos que controlam o harness) ou bloqueia. Se bloquear, corrija a causa; não tente contornar por outro comando ou outra ferramenta.

### Codex

- **Skills:** `.agents/skills/`. Chame com `$nome` (ex.: `$implementar todas`) ou peça em linguagem natural.
- **Subagentes:** `.codex/agents/*.toml` (gerados). Peça para criar (spawn) o agente pelo nome. No máximo 3 ao mesmo tempo e sem subagente criando subagente (`.codex/config.toml`).
- **Contexto:** fatia commitada → `/new`; contexto grande no meio da fatia → `/compact`.
- **Perguntas ao responsável:** opções numeradas em texto, com a sua recomendação primeiro.
- **Modelo da sessão:** `gpt-6.1-terra` para implementar; troque com `/model`. Os subagentes têm o próprio modelo.
- **Permissões:** perfil de permissão `harness` (`.codex/config.toml`): escrita no projeto, no `.git` e nos caches de pacote, rede só para registries, GitHub e localhost, credenciais ocultas. Editar, testar, `git add`, `commit`, `switch` e `merge` rodam direto: não peça aprovação para eles. `git fetch origin`, `git pull --ff-only`, `git push origin feat/<nome>` e `gh pr create/view/list/diff/checks` usam a credencial do responsável e rodam fora do sandbox sem pedir (`.codex/rules/harness.rules`), desde que o comando vá sozinho, sem redirecionamento, variável ou `$(...)`. O resto que precisar sair do sandbox vai para o revisor automático: peça com o comando e o motivo.
- **Emulador, servidor local e teste:** cada comando tem a própria rede. Suba o serviço e rode o teste no mesmo comando (ex.: `firebase emulators:exec "npm test"`).
- **Hooks** (`.codex/hooks.json`, exigem projeto confiável e revisão em `/hooks`): `guard.sh` antes de shell e `apply_patch`, `auditar.sh` depois (trilha em `.harness/auditoria.log`, que você não altera), `verificar.sh` ao fim do turno. O Codex não tem confirmação vinda de hook: o que no Claude pediria confirmação (git que descarta trabalho, escrita fora do repositório, arquivos que controlam o harness) aqui é bloqueado com o motivo. Explique ao responsável e peça que ele execute; não contorne por outro comando. Mesmo assim, rode `bash scripts/harness/check.sh` antes de dizer que terminou (regra 8): a verificação de fim de turno pode não estar ativa.
<!-- /harness:ferramenta -->
