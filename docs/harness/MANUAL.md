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
4. A especificação acontece no claude.ai, numa sessão com o repositório do projeto. Basta ter conta no claude.ai e o repositório no GitHub; o Projeto de cada produto é montado na seção 2, depois da instalação.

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
1. **claude.ai:** crie o Projeto do produto (ver "Preparar o claude.ai", abaixo) e, numa conversa dele, peça "visão de produto", "arquitetura" e, se tem tela, "design system". Ainda não há repositório: baixe os arquivos gerados.
2. **Terminal:** rode o instalador (repositório novo) e copie esses arquivos para `docs/`.
3. Crie a base do código (`npm create vite@latest`, `npx create-expo-app`, `firebase init`...).
4. Na ferramenta, peça **`configurar-projeto`**. Ele:
   - preenche o arquivo de regras com comandos **conferidos** (roda o de testes de um arquivo num teste existente antes de gravar);
   - escolhe a skill de stack e grava as convenções reais do código na skill **`stack-projeto`** (camadas, nomes, testes, erros, dados e telas, cada uma com um exemplo `arquivo:linha`), para o plano e o `dev` não decidirem isso de novo;
   - ajusta trilha crítica, trilha sensível e protegidos num bloco do projeto que ele reescreve a cada execução, e mede a cobertura (`trilha.sh --cobertura`; acima de 30% ele enxuga);
   - propõe os domínios de rede que o sandbox precisa (registry privado, repositórios do Gradle), preenche o "Kit no código" do design system e garante que a verificação rápida roda;
   - confere o remote no GitHub e se a `especificar` já está na `main`, e devolve o bloco das instruções do Projeto do claude.ai com o repositório preenchido.

   Com pouco código ainda, a `stack-projeto` fica para depois: rode a skill de novo quando houver um fluxo de ponta a ponta com teste.
5. `bash scripts/harness/testes/rodar.sh`, o primeiro commit e o push para o GitHub: a sessão de especificação trabalha sobre o repositório remoto.

### Projeto que já existe
Faça numa branch (`git switch -c chore/harness`). Rode o instalador (repositório existente).
- **Com o harness antigo:** prefira **zerar**. Depois disso, leve do backup para a skill de stack ou para o arquivo de regras o que era específico do projeto.
- **Manter num projeto com harness antigo:** skills antigas com nome de skill do núcleo viram `<nome>-projeto` (aparece **CONFLITO** no relatório). Mescle e apague. Apague também skills e agentes antigos que duplicam o fluxo (ex.: `detalhar-fatia`, que virou a seção "Fatia antes de executar" do `planejar`; `adr`, que está no `arquitetura`; `backend-dev`, que é o `dev`): duas skills para a mesma tarefa fazem o agente escolher a errada. Uma `especificar` antiga vira `especificar-projeto` (CONFLITO): leve o que for do projeto para a do núcleo e apague a antiga.
- Peça **`configurar-projeto`**, rode `bash scripts/harness/testes/rodar.sh`, commite e abra o PR. A `especificar` só passa a existir para o claude.ai depois do merge na `main`: é de lá que a sessão lê as skills.

### Preparar o claude.ai (uma vez por produto)
1. **Projeto do produto:** crie um Projeto no claude.ai e anexe só os **documentos do cliente** (contratos, planilhas, normas, regras). Não anexe arquivos do repositório (`docs/*`, modelo de spec, skills): a sessão lê do Git, sempre na versão atual.
2. **Instruções do Projeto:** cole o bloco de `nucleo/chat/INSTRUCOES-PROJETO.md`, trocando `<DONO/REPOSITORIO>`. Ele só aponta para a skill `especificar`; as regras da especificação vivem no repositório.
3. **Acesso ao repositório:** dê ao claude.ai acesso ao repositório do projeto (só a ele, com escrita de conteúdo e sem admin). A sessão cria a branch da feature e faz push nela; push na `main` e merge continuam bloqueados pelo guard.
4. **Teste:** abra uma sessão com o repositório e o Projeto e peça `/especificar 001-teste uma tela de exemplo`. Responda às perguntas, escolha **Ajustar** na aprovação e encerre: nada é publicado antes do "Aprovar e enviar".

Quando o `atualizar-projeto.py` avisar que o bloco das instruções mudou, cole de novo. Mudanças nas skills não pedem nada aqui: chegam pelo Git.

---

## 3. O processo (igual nas três instalações)

```
claude.ai: especificar (spec + protótipo + plano, 1 aprovação, push) ─▶ iniciar-feature ─▶ implementar [todas] ─▶ revisar ─▶ PR (o merge é seu)
feature sem documento do cliente ─▶ especificar no próprio terminal
bug / ajuste pequeno ─▶ ajuste-rapido
retomar ─▶ status
```

1. **`especificar`** (claude.ai). Detalhe na seção "A especificação", abaixo. Termina com a branch `feat/NNN-nome` publicada e o bloco "Para iniciar", que você cola no terminal.
2. **`iniciar-feature`** com o nome (`004-convites`; ele busca a branch publicada) ou o caminho de uma spec baixada (ex.: `~/Downloads/spec.md`). Ele valida spec e plano (inclusive a testabilidade de cada CT e os caminhos do plano), pergunta o que falta e deixa a branch pronta. Só planeja se o plano não veio junto; aí usa o arquiteto (modelo forte) se a feature for crítica ou grande.
3. **`implementar todas`.** Antes de cada fatia, confere a fatia contra o código de hoje (o `planejar` a reescreve se algum arquivo que ela cita mudou). Faz as fatias em sequência, cada uma num subagente com contexto limpo, e para em pergunta ou bloqueio. Para acompanhar de perto, use `implementar` (uma fatia por vez, limpando o contexto entre elas).
4. **`revisar`.** O QA revisa sem ter escrito o código, lendo a spec inteira, e bloqueia só quatro coisas: **spec não cumprida** (confere cada CA no código e cada teste contra o "Entra por" e o "Confere" do CT, e exige fonte para regra alterada na spec), **regra inegociável** do `AGENTS.md` violada, **quebra** (crash, perda de dados, contrato alterado sem atualizar quem consome, regressão) e **vulnerabilidade** (inclui checagem de permissão, escopo ou auditoria apagada). O resto que ele notar vira melhoria em `docs/pendencias.md`, sem travar. Mudança sensível tem dois revisores em paralelo: `qa` na conformidade e `qa-critico` (modelo forte) no risco. Se houver bloqueante, uma rodada de correção e confirmação; depois disso, a decisão é sua.
5. **Aceite.** `aceite.py` lista cada CA com os CT que o provam; você percorre no app e responde aceito, ressalva ou recusado.
6. Com **APROVADO** e aceite, ele abre o PR. **Merge e deploy são seus.**

**Conformidade com a spec** tem quatro camadas: spec testável (`verificar_spec.py`), matriz com evidência por CT (`rastrear.py`, no `check.sh`, confere que o teste existe e não está pulado), a revisão (confere que o código e o teste fazem o que o CA e o CT dizem) e o seu aceite (confere se a spec era o que você queria).

### A especificação

É a fase que mais evita imprevisto depois: regra que falta aqui vira pergunta no meio da implementação, teste que não prova nada ou achado na revisão. Por isso ela é uma conversa longa, com **um único** ponto de aprovação.

**Onde:** numa sessão do claude.ai com o repositório e o Projeto do produto. Peça `/especificar 004-convites <o que a feature faz>` (ou "especifica a feature de convites"). Feature que não depende de documento do cliente pode ser especificada no terminal, pela mesma skill (`/especificar` ou `$especificar`).

**O que acontece, em ordem:**
1. **Branch e contexto.** Ela cria `feat/004-convites` a partir da `main` (ou retoma, se já existe) e lê o escopo do produto, o glossário, a arquitetura, as specs vizinhas, os documentos do cliente no Projeto e **o código que a feature toca**.
2. **Refinamento.** Questiona o problema, corta escopo da primeira versão e, se passar de ~10 dias, propõe dividir em features menores.
3. **Entrevista.** Uma pergunta por vez, com opções e a recomendação dela primeiro: regras, valores, permissões, estados, telas, mensagens exatas, casos de borda, dados que já existem, configuração nova e as decisões de segurança. A cada rodada ela diz quantos tópicos faltam. Termo novo vai para o glossário; decisão estrutural vira ADR.
4. **Escrita.** `spec.md`, `prototipo.html` na mesma pasta quando a seção Telas lista tela (com o CSS real do projeto e a moldura do app) e `plano.md` conferido contra o código (impacto, fatias, contratos e matriz de testes).
5. **Conferência.** `verificar_spec.py` verde. Na trilha crítica ou com mais de 6 CA, o agente `revisor-spec` lê a spec sem tê-la escrito (fonte, ambiguidade, contradição, borda, prova); o que ele achar volta para a entrevista.
6. **Aprovação.** Um resumo curto, o protótipo enviado para você abrir (inclusive no celular) e a pergunta "Aprovar a especificação?". **Ajustar** volta com só o que mudou; nada é gravado antes do **Aprovar e enviar**.
7. **Envio.** Commit `docs(004-convites): spec, protótipo e plano` e push da branch. Sem PR.
8. **Bloco "Para iniciar"**, pronto para copiar:
   ```
   Spec publicada: feat/004-convites · a1b2c3d
   crítica · 7 CA · 4 fatias · 2 telas

   Na pasta do projeto:
   git fetch origin && git switch feat/004-convites

   Claude Code:  claude "/iniciar-feature 004-convites"
   Codex:        codex '$iniciar-feature 004-convites'
   ```
   Ela mostra só a linha da ferramenta que o projeto usa. No Codex, as aspas simples são de propósito (com aspas duplas, o shell apaga o `$iniciar`).

**Depois da aprovação:** dúvida de regra que aparecer no terminal é resolvida lá mesmo (o `iniciar-feature` e o `implementar` perguntam e registram "decisão do responsável em <data>" na spec). Volte ao claude.ai só se a resposta mudar tela ou fluxo a ponto de pedir protótipo novo: peça `/especificar 004-convites` numa sessão nova, que retoma a mesma branch.

**Sem sessão com o repositório** (chat só com o conector do GitHub, ou ChatGPT): o chat segue a mesma skill até a aprovação e entrega `spec.md`, `prototipo.html` e `plano.md` para download; no terminal, `iniciar-feature ~/Downloads/spec.md`.

### Atalhos

**Bug ou ajuste:** `ajuste-rapido o botão salvar não desabilita durante o envio`.
**Retomar um projeto já configurado:** abra a ferramenta na pasta e peça **`status`**. Ele mostra onde parou e o próximo comando.

---

## 4. Fluxo por ferramenta

### Só Claude Code
- **Primeira vez:** abra com `claude` na pasta. Confira `/skills` (devem aparecer `especificar`, `implementar`, `revisar`...), `/agents` (seis agentes) e `/sandbox` (ativo). Peça "mostra o conteúdo do .env": tem de ser bloqueado. Depois de algumas ações, `bash scripts/harness/auditoria.sh` tem de mostrá-las.
- **Comandos:** o bloco "Para iniciar" (`claude "/iniciar-feature 004-convites"`) · `/especificar 005-relatorio ...` (feature sem documento do cliente) · `/iniciar-feature ~/Downloads/spec.md` · `/implementar todas` · `/revisar` · `/ajuste-rapido ...` · `/status`.
- **Contexto:** `/clear` entre fatias commitadas e `/compact` no meio de uma fatia longa. A barra de status avisa acima de 100 mil tokens.
- **Modelo da sessão:** Sonnet (`/model sonnet`). Arquiteto, QA crítico e revisor de spec rodam em Opus por conta própria.
- **Autonomia:** ponha `"permissions": {"defaultMode": "auto"}` em `~/.claude/settings.json` (uma vez, vale para todos os projetos; o projeto não consegue ligar esse modo). Comandos rodam no sandbox sem pedir (veja com `/sandbox`). Pedem sua confirmação: domínio de rede fora da lista, comando fora do sandbox não liberado, e o que o guard marca (dependência nova, git que descarta trabalho, configuração do harness).
- **Perguntas** do agente chegam como opções clicáveis.
- **Regras:** `CLAUDE.md`. Edite as seções do projeto; não mexa no bloco entre os marcadores `harness:ferramenta`.

### Só Codex
- **Primeira vez:** abra com `codex` na pasta, **marque o projeto como confiável** (sem isso ele ignora `.codex/`) e revise os hooks com `/hooks` (de novo a cada atualização do harness que mude o `.codex/hooks.json`). Peça "mostra o conteúdo do .env": tem de ser bloqueado. Depois de algumas ações, `bash scripts/harness/auditoria.sh` tem de mostrá-las.
- **Comandos:** o bloco "Para iniciar" (`codex '$iniciar-feature 004-convites'`) · `$especificar 005-relatorio ...` (feature sem documento do cliente) · `$iniciar-feature ~/Downloads/spec.md` · `$implementar todas` · `$revisar` · `$ajuste-rapido ...` · `$status`. Pedir em linguagem natural também funciona.
- **Contexto:** `/new` entre fatias commitadas e `/compact` no meio de uma fatia longa.
- **Modelo da sessão:** `gpt-6.1-terra` (`/model`). Arquiteto, QA crítico e revisor de spec rodam em `gpt-6.2-sol` por conta própria.
- **Autonomia:** perfil de permissão `harness` (`.codex/config.toml`): escrita no projeto, no `.git` e nos caches de pacote, rede só para registries, GitHub e localhost, credenciais ocultas. Commit, testes e instalação do lockfile rodam sem pedir; push da branch, `git fetch` e `gh pr` saem pelas regras de `.codex/rules/harness.rules`; o que sobrar vai para o revisor automático do Codex (`approvals_reviewer`; use `"user"` para aprovar você mesmo). O perfil é um recurso beta do Codex. Não abra com `--sandbox` nem acrescente `sandbox_mode`: o perfil deixa de valer. Exceção: em git worktree o perfil não sobe; ali abra com `codex --sandbox workspace-write` (commit volta a passar pelo revisor). O que o guard marcaria como confirmação, no Codex é bloqueado: faça você.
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
| Codex pede aprovação para commit ou push | O perfil não está ativo: confira em `/status`. Causas: projeto não confiável, `sandbox_mode` em algum `config.toml` (inclusive `~/.codex/config.toml`) ou sessão aberta com `--sandbox`. |
| Comando sem rede no Codex | Domínio que o projeto usa sempre: acrescente em `[permissions.harness.network.domains]` do `.codex/config.toml`. Emulador ou servidor local: suba e teste no mesmo comando. |
| O guard diz que o destino do push não está claro | O agente deve escrever o nome da branch: `git push origin feat/nome`. Push na `main` é só seu: rode você no terminal. |
| Desligar a verificação por um momento | `HARNESS_SEM_VERIFICAR=1 claude` (ou `codex`). |
| O `check.sh` não roda o que o projeto precisa | Crie `scripts/check.local.sh`; ele substitui a detecção automática. |
| O guard bloqueou ou pediu algo e você quer entender o padrão | `bash scripts/harness/auditoria.sh tudo`: os pedidos e bloqueios aparecem com o motivo. Pedido frequente e sempre aprovado é sinal para ajustar a regra. |
| A maior parte das mudanças cai na trilha crítica | `bash scripts/harness/trilha.sh --cobertura` mostra a fração e as pastas que mais pesam. Acima de 30%, a trilha não separa mais o que é risco: tire cadastro comum e tela sem regra sensível (ou peça `configurar-projeto` de novo). |
| Skill ou agente não aparece | Rode o instalador de novo (manter) e depois `bash scripts/harness/testes/rodar.sh`. |
| A sessão do claude.ai não acha a `especificar` ou usa uma versão antiga | Ela lê as skills da `main` do GitHub: faça o merge da instalação ou da atualização do harness. Sem `.claude/` no projeto (só Codex), peça "siga `.agents/skills/especificar/SKILL.md`". |
| A sessão do claude.ai não consegue fazer push | Falta acesso de escrita ao repositório (seção 2, "Preparar o claude.ai"). Push na `main` é bloqueado de propósito: ela só publica `feat/NNN-nome`. |
| O comando do bloco "Para iniciar" não chama a skill | Abra a ferramenta na pasta e peça em linguagem natural: "inicia a feature 004-convites". |
| `verificar_spec.py`: "tem tela, mas falta prototipo.html" | Peça `prototipar 004-convites`. Se a feature não tem tela, deixe só "Sem tela." na seção Telas. O protótipo fica sempre na pasta da spec. |
| `verificar_spec.py`: "'Alterar' cita X, que não existe" | O plano manda alterar um arquivo que não existe: mova para "Criar" ou corrija o caminho. |

---

## 6. Manutenção

- **Conferir o que o agente fez sem perguntar:** `bash scripts/harness/auditoria.sh` (hoje; ou uma data `AAAA-MM-DD`, ou `tudo`). Mostra totais, os pedidos e bloqueios do guard e as últimas ações. O log fica em `.harness/auditoria.log` (fora do git, segredos mascarados, sem conteúdo de arquivo); o agente não consegue alterá-lo nem apagá-lo. Desligar numa sessão: `HARNESS_SEM_AUDITORIA=1`.
- **Depois de mudar a estrutura do código ou a stack:** peça `configurar-projeto` de novo. Ele reescreve a `stack-projeto` e o bloco do projeto nas trilhas e nos protegidos; o que você escreveu fora do bloco fica.
- **De tempos em tempos:** abra `docs/pendencias.md`. A revisão grava ali sozinha as melhorias que notou (não bloqueiam o PR); acumuladas, viram um `ajuste-rapido`; regras para o harness viram mudança numa skill do `~/harness-core`.
- **Mudar o harness** (skill, modelo, script): edite em `~/harness-core/nucleo`, rode `bash testes/instalacao.sh`, commite e reinstale nos projetos (manter). A sessão do claude.ai só enxerga a mudança depois do merge na `main` de cada projeto. Não edite as skills do núcleo dentro do projeto: a reinstalação sobrescreve. Skill própria do projeto (nome diferente) pode ser editada à vontade.
- **Trocar de modelo:** `~/harness-core/nucleo/.agents/modelos.toml`, depois reinstale. Exceção num projeto: `.agents/modelos.local.toml` e `python3 scripts/harness/gerar_agentes.py`.
