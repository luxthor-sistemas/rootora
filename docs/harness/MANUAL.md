# Manual rápido do harness

Da instalação ao uso diário. O processo é o mesmo nas três instalações (só Claude Code, só Codex, os dois); muda a forma de chamar as coisas. As diferenças estão na seção 4.

---

## 1. Preparar a máquina (uma vez)

1. Instale `git`, `jq` e `python3` (3.11 ou mais novo): `sudo apt install git jq python3`. Para o Claude Code no Linux, também `bubblewrap` e `socat` (o sandbox depende deles): `sudo apt install bubblewrap socat`.
2. Descompacte o `harness-core.zip` em `~/harness-core` e versione:
   ```bash
   cd ~/harness-core && git init && git add -A && git commit -m "harness-core"
   bash testes/instalacao.sh        # tem de terminar com "instalacao.sh: ok"
   ```
3. Confira as versões das ferramentas que for usar: `claude --version`, `codex --version`. O Codex precisa ser recente para usar `gpt-6.1-terra` e `gpt-6.2-sol`.
4. No chat, crie **um Projeto por produto** (claude.ai ou ChatGPT) e cole nas instruções o bloco de `nucleo/chat/INSTRUCOES-PROJETO.md`.

---

## 2. Instalar num projeto

```bash
python3 ~/harness-core/instalar.py ~/projetos/meu-produto
```

O instalador pergunta:

| Pergunta | O que escolher |
|---|---|
| Repositório novo ou existente? | Ele sugere pela pasta. "Novo" cria a pasta e o git. |
| (existente com configuração) Zerar ou manter? | **Manter** para atualizar ou mesclar com o que já existe. **Zerar** para começar limpo: a configuração atual vai para `.harness-backup/<data-hora>/`. Docs de produto e specs não são tocados. |
| Para qual ferramenta? | Claude Code, Codex ou os dois (ver seção 4). |

Depois mostra o resumo e pede confirmação. Nada é alterado antes disso.

Para atualizar o harness ou trocar de ferramenta, rode o mesmo comando e escolha "manter". As regras que você preencheu e as skills próprias do projeto continuam.

### Projeto novo, do zero
1. **Chat:** peça "visão de produto", "arquitetura" e, se tem tela, "design system". Anexe os arquivos gerados e o modelo de spec ao Projeto do chat.
2. **Terminal:** rode o instalador (repositório novo) e copie os arquivos do chat para `docs/`.
3. Crie a base do código (`npm create vite@latest`, `npx create-expo-app`, `firebase init`...).
4. Na ferramenta, peça **`configurar-projeto`**. Ele preenche o arquivo de regras, escolhe a skill de stack, ajusta a trilha crítica e os protegidos e garante que a verificação rápida roda.
5. `bash scripts/harness/testes/rodar.sh` e o primeiro commit.

### Projeto que já existe
Faça numa branch (`git switch -c chore/harness`). Rode o instalador (repositório existente).
- **Com o harness antigo:** prefira **zerar**. Depois disso, leve do backup para a skill de stack ou para o arquivo de regras o que era específico do projeto.
- **Manter num projeto com harness antigo:** skills antigas com nome de skill do núcleo viram `<nome>-projeto` (aparece **CONFLITO** no relatório). Mescle e apague. Apague também skills e agentes antigos que duplicam o fluxo (ex.: `especificar`, `detalhar-fatia`, `adr`, `backend-dev`): duas skills para a mesma tarefa fazem o agente escolher a errada.
- Peça **`configurar-projeto`**, rode `bash scripts/harness/testes/rodar.sh`, commite e abra o PR.

---

## 3. O processo (igual nas três instalações)

```
chat: spec.md + prototipo.html ─▶ iniciar-feature ─▶ implementar [todas] ─▶ revisar ─▶ PR (o merge é seu)
feature pequena (até 3 CA, sem tela nova) ─▶ iniciar-feature especifica aqui mesmo
bug / ajuste pequeno ─▶ ajuste-rapido
retomar ─▶ status
```

1. **Spec.** Com tela, várias regras ou documento do cliente, especifique no chat. Aprovado o protótipo, o chat cria a branch `feat/NNN-nome` no GitHub e comita `spec.md` e `prototipo.html` lá (sem GitHub no chat, ele entrega para download). Feature pequena: descreva direto no passo 2.
2. **`iniciar-feature`** com o nome (`004-convites`; ele busca a branch publicada pelo chat), o caminho da spec (ex.: `~/Downloads/spec.md`) ou a descrição da feature pequena. Ele valida a spec (inclusive a testabilidade de cada CT), pergunta o que falta, cria a branch `feat/NNN-nome` e gera o plano. Usa o arquiteto (modelo forte) só se a feature for crítica ou grande.
3. **`implementar todas`.** Faz as fatias em sequência, cada uma num subagente com contexto limpo, e para em pergunta ou bloqueio. Para acompanhar de perto, use `implementar` (uma fatia por vez, limpando o contexto entre elas).
4. **`revisar`.** O QA revisa sem ter escrito o código, lendo a spec inteira, e bloqueia só quatro coisas: **spec não cumprida** (confere cada CA no código e cada teste contra o "Entra por" e o "Confere" do CT, e exige fonte para regra alterada na spec), **regra inegociável** do `AGENTS.md` violada, **quebra** (crash, perda de dados, contrato alterado sem atualizar quem consome, regressão) e **vulnerabilidade** (inclui checagem de permissão, escopo ou auditoria apagada). O resto que ele notar vira melhoria em `docs/pendencias.md`, sem travar. Mudança sensível tem dois revisores em paralelo: `qa` na conformidade e `qa-critico` (modelo forte) no risco. Se houver bloqueante, uma rodada de correção e confirmação; depois disso, a decisão é sua.
5. **Aceite.** `aceite.py` lista cada CA com os CT que o provam; você percorre no app e responde aceito, ressalva ou recusado.
6. Com **APROVADO** e aceite, ele abre o PR. **Merge e deploy são seus.**

**Conformidade com a spec** tem quatro camadas: spec testável (`verificar_spec.py`), matriz com evidência por CT (`rastrear.py`, no `check.sh`, confere que o teste existe e não está pulado), a revisão (confere que o código e o teste fazem o que o CA e o CT dizem) e o seu aceite (confere se a spec era o que você queria).

**Bug ou ajuste:** `ajuste-rapido o botão salvar não desabilita durante o envio`.
**Retomar um projeto já configurado:** abra a ferramenta na pasta e peça **`status`**. Ele mostra onde parou e o próximo comando.

---

## 4. Fluxo por ferramenta

### Só Claude Code
- **Primeira vez:** abra com `claude` na pasta. Confira `/skills` (devem aparecer `implementar`, `revisar`...), `/agents` (cinco agentes) e `/sandbox` (ativo). Peça "mostra o conteúdo do .env": tem de ser bloqueado. Depois de algumas ações, `bash scripts/harness/auditoria.sh` tem de mostrá-las.
- **Comandos:** `/iniciar-feature ~/Downloads/spec.md` · `/implementar todas` · `/revisar` · `/ajuste-rapido ...` · `/status`.
- **Contexto:** `/clear` entre fatias commitadas e `/compact` no meio de uma fatia longa. A barra de status avisa acima de 100 mil tokens.
- **Modelo da sessão:** Sonnet (`/model sonnet`). Arquiteto e QA crítico rodam em Opus por conta própria.
- **Autonomia:** edições são aceitas e comandos rodam no sandbox sem pedir (veja com `/sandbox`). Pedem sua confirmação: domínio de rede fora da lista, comando fora do sandbox não liberado, e o que o guard marca (dependência nova, git que descarta trabalho, configuração do harness).
- **Perguntas** do agente chegam como opções clicáveis.
- **Regras:** `CLAUDE.md`. Edite as seções do projeto; não mexa no bloco entre os marcadores `harness:ferramenta`.

### Só Codex
- **Primeira vez:** abra com `codex` na pasta, **marque o projeto como confiável** (sem isso ele ignora `.codex/`) e revise os hooks com `/hooks` (de novo a cada atualização do harness que mude o `.codex/hooks.json`). Peça "mostra o conteúdo do .env": tem de ser bloqueado. Depois de algumas ações, `bash scripts/harness/auditoria.sh` tem de mostrá-las.
- **Comandos:** `$iniciar-feature ~/Downloads/spec.md` · `$implementar todas` · `$revisar` · `$ajuste-rapido ...` · `$status`. Pedir em linguagem natural também funciona.
- **Contexto:** `/new` entre fatias commitadas e `/compact` no meio de uma fatia longa.
- **Modelo da sessão:** `gpt-6.1-terra` (`/model`). Arquiteto e QA crítico rodam em `gpt-6.2-sol` por conta própria.
- **Autonomia:** sandbox `workspace-write` com aprovação `on-request` (`.codex/config.toml`). Roda sem pedir dentro do workspace; pede para usar a rede (instalar pacote, push, `gh`). O que o guard marcaria como confirmação, no Codex é bloqueado: faça você.
- **Perguntas** do agente chegam como opções numeradas: responda com o número.
- **Regras:** `AGENTS.md`. Mesma regra do bloco gerenciado.
- **Atenção:** se a verificação de fim de turno não estiver ativa na sua versão, o agente roda `check.sh` antes de concluir, porque a regra 8 exige.

### Os dois
- Faça a "primeira vez" das duas ferramentas.
- Regras em `AGENTS.md`; o `CLAUDE.md` só importa esse arquivo.
- **Trocar de ferramenta no meio de uma feature:** termine e commite a fatia, abra a outra ferramenta na mesma pasta e peça `status`. O estado está em `plano.md` e `revisao.md`, não na conversa. Útil quando a cota de uma acaba, ou para planejar numa e implementar na outra.
- Não rode as duas ao mesmo tempo na mesma pasta: elas disputariam o git e a árvore de arquivos.

---

## 5. Quando algo trava

| Sintoma | O que fazer |
|---|---|
| "Bloqueado pelo guard do harness" | É intencional (segredo, push na main, deploy, arquivo protegido). Faça você, ou ajuste `.agents/protegidos.txt` se estiver errado. |
| "Guard do harness pede confirmação" (Claude Code) | A ação é permitida, mas precisa do seu ok: `git reset --hard`, `git clean`, apagar branch, `--no-verify`, escrita ou `rm -rf` fora do repositório, editar a configuração do harness (`.claude/settings*.json`, `.codex/`, `scripts/harness/`, `scripts/check.local.sh`, `protegidos.txt`, trilhas). No Codex, essas ações são bloqueadas com o motivo. |
| Configurar o harness sem confirmar cada arquivo | Abra a sessão com `HARNESS_AUTORIZAR_CONFIG=1 claude` (ou `codex`), por exemplo para a skill `configurar-projeto`. Só libera a configuração do harness; o resto do guard continua valendo. |
| A verificação falha no fim do turno | Ela bloqueia até 3 vezes por sessão e não repete o mesmo erro: depois do primeiro aviso, só lembra. Log em `.harness/ultimo-check.log`. |
| A verificação é lenta | Peça `configurar-projeto`: ele cria um script `check` que roda só os testes ligados aos arquivos alterados. |
| Comando falha no sandbox (Claude Code) | Domínio que o projeto usa sempre (registry privado, API de teste): acrescente em `sandbox.network.allowedDomains` do `.claude/settings.json`. Pasta fora do projeto: `sandbox.filesystem.allowWrite`. Linux sem `bubblewrap`/`socat`: os comandos rodam fora do sandbox e voltam a pedir autorização. |
| Codex pede aprovação para toda instalação ou push | É a rede desligada no sandbox. Para liberar: `network_access = true` em `[sandbox_workspace_write]` do `.codex/config.toml` (o Codex não filtra domínio no projeto: qualquer comando passa a alcançar a internet). |
| Desligar a verificação por um momento | `HARNESS_SEM_VERIFICAR=1 claude` (ou `codex`). |
| O `check.sh` não roda o que o projeto precisa | Crie `scripts/check.local.sh`; ele substitui a detecção automática. |
| O guard bloqueou ou pediu algo e você quer entender o padrão | `bash scripts/harness/auditoria.sh tudo`: os pedidos e bloqueios aparecem com o motivo. Pedido frequente e sempre aprovado é sinal para ajustar a regra. |
| Skill ou agente não aparece | Rode o instalador de novo (manter) e depois `bash scripts/harness/testes/rodar.sh`. |

---

## 6. Manutenção

- **Conferir o que o agente fez sem perguntar:** `bash scripts/harness/auditoria.sh` (hoje; ou uma data `AAAA-MM-DD`, ou `tudo`). Mostra totais, os pedidos e bloqueios do guard e as últimas ações. O log fica em `.harness/auditoria.log` (fora do git, segredos mascarados, sem conteúdo de arquivo); o agente não consegue alterá-lo nem apagá-lo. Desligar numa sessão: `HARNESS_SEM_AUDITORIA=1`.
- **De tempos em tempos:** abra `docs/pendencias.md`. A revisão grava ali sozinha as melhorias que notou (não bloqueiam o PR); acumuladas, viram um `ajuste-rapido`; regras para o harness viram mudança numa skill do `~/harness-core`.
- **Mudar o harness** (skill, modelo, script): edite em `~/harness-core/nucleo`, rode `bash testes/instalacao.sh`, commite e reinstale nos projetos (manter). Não edite as skills do núcleo dentro do projeto: a reinstalação sobrescreve. Skill própria do projeto (nome diferente) pode ser editada à vontade.
- **Trocar de modelo:** `~/harness-core/nucleo/.agents/modelos.toml`, depois reinstale. Exceção num projeto: `.agents/modelos.local.toml` e `python3 scripts/harness/gerar_agentes.py`.

## Adaptação Rootora 2.0

A integração desta versão é `release/rootora-2.0`, definida em `.agents/base-branch.txt`. Use `bash scripts/harness/base.sh nome` para obter a branch e `bash scripts/harness/base.sh merge-base` para a base do diff. Features e ajustes partem da integração; PRs apontam para ela. Main é produção; archive/rootora-1.0 é histórico. Não enviar push direto ou apagar branches protegidas. Veja `docs/architecture/harness-configuration.md` para checks, limites e pendências da configuração específica. Revise essas adaptações depois de cada atualização do núcleo.
