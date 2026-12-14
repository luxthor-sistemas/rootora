---
name: revisar
description: Revisão independente da feature atual - spec cumprida, regras do projeto respeitadas, nada quebrado, nenhuma vulnerabilidade - com uma rodada de correção e aceite do responsável antes do PR. Melhorias vão para docs/pendencias.md sem bloquear. Use antes de abrir PR ou quando o usuário pedir revisão.
argument-hint: "[NNN-nome]"
---

A revisão bloqueia só quatro coisas: spec não cumprida, regra inegociável violada, quebra da aplicação e vulnerabilidade (fonte única: skill `criterios-revisao`). O resto do que o QA nota vira melhoria em `docs/pendencias.md`, sem travar o PR.

## 0. Preparar
- Mudanças não commitadas: commite antes. A revisão é sempre de um commit.
- Resolva a integração: `base=$(bash scripts/harness/base.sh nome)`; erro bloqueia. Só antes da primeira rodada: integre a branch configurada (`git fetch origin`; `base_ref=$(bash scripts/harness/base.sh ref)`; se `git merge-base --is-ancestor "$base_ref" HEAD` não passar, `git merge --no-edit "$base_ref"`). Nunca integre a main na feature da 2.0 por padrão. Conflito: `git merge --abort` e pergunte ao responsável se você resolve num commit próprio ou se segue sem integrar. Nunca deixe a árvore em merge.
- `bash scripts/harness/trilha.sh`: `trilha=nenhuma|padrao|critica` e `revisor=qa|qa-critico`. `nenhuma`: informe e pare.
- `bash scripts/harness/check.sh completo` uma vez (inclui `rastrear.py --final`). Vermelho: devolva ao `dev`; não gaste QA em código que não passa. Registre o resultado e o commit no `revisao.md`: o QA não roda de novo.
- `bash scripts/harness/risco.sh`: guarde a saída para o QA. `risco=nenhum` dispensa só o passo de risco; a conformidade roda sempre.
- Spec: `docs/specs/<NNN-nome>/` (do argumento ou do nome da branch). Arquivo da revisão: `docs/specs/<NNN-nome>/revisao.md`.

## 1. Decidir a rodada pelo `revisao.md`
- Não existe → rodada **completa**.
- Último veredito APROVADO no commit atual → já aprovado; informe e vá ao passo 4.
- Último veredito APROVADO num commit anterior com commits depois → rodada de **confirmação** só sobre esses commits.
- Último veredito BLOQUEADO → rodada de **confirmação** (ver passo 3).

## 2. Acionar o QA
Passe a cada acionamento: os `passos` pedidos, a trilha, a saída do `risco.sh`, o caminho da spec, o commit base (`bash scripts/harness/base.sh merge-base`) e, na confirmação, o `revisao.md` e o commit da rodada anterior. Não cole o diff.

| `revisor=` | Acionamentos (em paralelo quando há dois) |
|---|---|
| `qa` | um `qa` com `passos: conformidade, risco` |
| `qa-critico` | um `qa` com `passos: conformidade` e um `qa-critico` com `passos: risco` (o modelo forte fica no que vira brecha ou perda de dado) |

- `risco=nenhum`: só a conformidade, pelo `qa`.
- **Diff de risco grande** (`linhas=` do `risco.sh` acima de ~1500): o passo de risco vai em um acionamento por grupo de arquivos (os `*` primeiro). **Spec grande** (mais de ~15 CA): a conformidade vai em um acionamento por grupo de fatias.
- Sem subagentes: rode a skill `criterios-revisao` numa sessão nova (contexto limpo é o que dá independência), um passo por sessão.

Com os retornos:
1. Acrescente ao `revisao.md`: data, tipo de rodada, commit, agentes, resultado do `check.sh`, o **veredito** (BLOQUEADO se qualquer acionamento bloqueou), os **bloqueantes** e a linha de cobertura de cada acionamento.
2. Grave as **melhorias** (`M<n>`) em `docs/pendencias.md`, seção "Melhorias", uma linha por item: `| <data> | <NNN-nome> | <arquivo:linha> | revisão <commit curto> | [<categoria>] <sugestão> — <motivo> |`. Pule a que já estiver lá com o mesmo arquivo e o mesmo sentido.
3. Mostre ao responsável o veredito e os bloqueantes sem resumir, e as melhorias numa linha: `<n> melhorias registradas em docs/pendencias.md`.

## 3. Correção (uma rodada só)
- Bloqueantes: mande ao subagente `dev` (ou corrija na sessão, se forem 1–2 linhas) com o caminho do `revisao.md`. Ele segue "Correção de achados" (padrão em todas as ocorrências, vermelho primeiro). Grave o retorno dele na seção "Correções" do `revisao.md` e commite. Melhorias ficam em `docs/pendencias.md`: o `dev` corrige só bloqueantes.
- **Confirmação:** todo bloqueante volta ao agente que o achou (o `qa` ou o `qa-critico`), em contexto limpo, com o `revisao.md` e o commit da rodada anterior. Ele confere a correção, o diff desde aquela rodada e se o teste do achado falharia sem a correção (rodada de confirmação da `criterios-revisao`). `check.sh` verde e vermelho registrado pelo `dev` são pré-requisitos para acionar a confirmação; o `CORRIGIDO` só vale com o veredito do QA.
- Bloqueante PENDENTE depois da correção: não tente uma segunda vez. Pergunte ao responsável: "corrigir de outro jeito (diga como)", "rever a spec" ou "abrir o PR assim mesmo (decisão do responsável)". Bloqueante sempre termina CORRIGIDO ou com decisão do responsável registrada.
- Achado `[SEM REGRA]`: acrescente a regra proposta em `docs/pendencias.md` (seção Regras para o harness).

## 4. Aceite do responsável
- `python3 scripts/harness/aceite.py docs/specs/<NNN-nome>` imprime o roteiro (um item por CA, com os CT que o provam). Mostre ao responsável, peça que percorra no app ou no ambiente de teste e responda: aceito, aceito com ressalva (anote em `revisao.md`) ou recusado (volta à spec ou a uma fatia).
- Registre no `revisao.md`: "Aceite: <resposta> em <data>". A revisão confere o código contra a spec; o aceite confere se a spec era o que ele queria.

## 5. PR
- Só com APROVADO no commit atual **e** aceite registrado. Se a integração configurada andou, integre de novo; merge limpo não pede nova rodada, conflito resolvido pede confirmação só sobre ele.
- `bash scripts/harness/check.sh completo` verde (se não rodou neste commit).
- Abra o PR para a integração configurada (`gh pr create --base "$base"`, se o `gh` estiver disponível e o responsável quiser) com o modelo `.github/pull_request_template.md`, incluindo "Revisão: <n> rodadas, APROVADO em <commit>; <c>/<t> CA conferidos; aceite em <data>". Não faça merge.
- Atualize `docs/roadmap.md` (em revisão) e a spec (concluída, após o merge pelo responsável).
