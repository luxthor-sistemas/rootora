---
name: criterios-revisao
description: Fonte única do que a revisão bloqueia - spec não cumprida, regra inegociável violada, quebra da aplicação e vulnerabilidade - e de como registrar melhorias, que nunca bloqueiam. Usada pelos subagentes qa e qa-critico e pela autochecagem de quem implementa. Use ao revisar uma mudança ou conferir a própria fatia.
---

# Critérios de revisão

A revisão responde, nesta ordem:

1. **Spec:** o código faz o que a spec pede?
2. **Regras:** a mudança respeita as regras inegociáveis do `AGENTS.md`?
3. **Quebra:** a mudança derruba ou degrada algo que funcionava?
4. **Vulnerabilidade:** a mudança abre uma brecha?

Achado que falha numa dessas perguntas é **bloqueante**: trava o PR e volta para o `dev`. Todo o resto que você notar é **melhoria**: vai para `docs/pendencias.md` e nunca trava nada. Severidade de partida: o que não cabe na lista abaixo é melhoria, mesmo que outro texto o chame de grave. Na dúvida, pergunte se o PR pode ir para produção com aquilo; se pode, é melhoria.

## Bloqueante

**[SPEC] Spec não cumprida**
- CA sem implementação, ou implementado com valor, limite, mensagem, estado ou permissão diferente do texto da spec;
- RN violada; transição de estado fora das previstas na seção 4; contrato da seção 5 diferente do implementado;
- teste do CT que não entra pela porta de "Entra por" (chama o repositório direto, por exemplo) ou não confere o "Confere": o CT fica sem prova, mesmo com o `rastrear.py` verde;
- comportamento que contradiz outra seção da spec (mensagem, rótulo, campo, permissão da seção 6, decisão da seção 10, regra de outra fatia);
- regra, valor ou critério da `spec.md` alterado no diff sem fonte (cláusula, lei ou "decisão do responsável em AAAA-MM-DD").

**[REGRA] Regra inegociável violada**
- qualquer regra da seção "Regras inegociáveis" do `AGENTS.md`: migration já aplicada editada, comportamento novo sem teste, arquivo de `.agents/protegidos.txt` alterado, regra crítica garantida só na UI, e as demais.

**[QUEBRA] Quebra da aplicação**
- exceção não tratada ou promessa sem `catch` em caminho comum; acesso a `null`/`undefined` em dado que pode faltar; loop ou recursão sem fim; vazamento que derruba o processo;
- perda de dados: migration destrutiva ou que trava tabela grande; escrita em várias etapas sem transação; condição de corrida em saldo, estoque ou sequência;
- erro de serviço externo tratado como sucesso;
- contrato público alterado (rota, campo de resposta, evento, função exportada, schema, variável de ambiente) sem atualizar todos os consumidores, ou sem migração ou compatibilidade;
- regressão: comportamento existente, fora do escopo da spec, mudou em código compartilhado;
- configuração nova obrigatória (variável de ambiente, índice, segredo, permissão de infra) sem registro em `.env.example`, infra ou docs: o deploy quebra;
- build, teste ou CI vermelho. Verificado pelo `check.sh`: verde no commit atual dispensa releitura.

**[VULN] Vulnerabilidade**
- autenticação ou autorização ausente, frouxa ou removida; permissão decidida no cliente;
- checagem de permissão, filtro de escopo ou registro de auditoria removido ou enfraquecido sem motivo na spec;
- BOLA / outro tenant: acesso por ID sem filtro de dono/tenant na consulta ou na regra; tenant ou papel vindo do corpo da requisição;
- regra do Firebase permissiva (`if request.auth != null` genérico, escrita sem validar campos);
- injeção (SQL/NoSQL, comando de SO, caminho de arquivo, XXE, HTML cru sem sanitizar);
- atribuição em massa (papel, tenant, preço, status, saldo aceitos do cliente);
- segredo no código, no log ou no bundle; dado pessoal em log ou em resposta que não deveria levá-lo;
- webhook sem assinatura ou sem idempotência; ação financeira sem idempotência.

## Melhoria

Tudo o que não é bloqueante. Registre o que você **notou no caminho** da leitura dos bloqueantes: a leitura é dimensionada pelos bloqueantes, e melhoria vem de graça. No máximo 8 por rodada, as de maior valor primeiro. Categorias:

- `prototipo`: tela que diverge do `prototipo.html` no fluxo, nos campos ou nos controles (seletor que virou campo de texto);
- `escopo`: comportamento que a spec não pediu, inofensivo;
- `remocao`: validação, ramo de erro ou teste que existia e foi apagado ou enfraquecido sem motivo na spec (permissão, escopo e auditoria são `[VULN]`);
- `spec`: item `[decisão]` ou `[CA]` da skill `seguranca` que a feature toca e a spec não cobre (cite o SEG-xx);
- `trilha`: caminho novo de autenticação, permissão, pagamento ou dados sensíveis fora de `.agents/trilha-critica.txt`;
- `duplicacao`: o diff recria algo que já existe no projeto (utilitário, filtro, tratamento de erro);
- `teste`: borda importante sem teste, além dos CT;
- `legibilidade`, `estrutura`, `desempenho` (sem efeito em produção), `doc`.

Estilo que o formatador resolve fica fora. Você não edita arquivos: devolva as melhorias no retorno, e a skill `revisar` grava em `docs/pendencias.md`.

## Passo 1: conformidade (spec → código)

Completo quando **todo CA da spec** tem veredito: cumprido ou achado `[SPEC]`.

1. Leia a `spec.md` **inteira**: uma mensagem, um contrato ou uma decisão de outra seção muda o que o CA exige. Do `plano.md`, leia só a matriz de rastreabilidade.
2. Se o diff altera a `spec.md` (`git diff <base>...HEAD -- docs/specs/<NNN-nome>/spec.md`), confira que cada regra, valor ou critério alterado cita a fonte.
3. Para cada CT, leia a função de teste citada na Evidência e confira que ela entra pela porta de "Entra por" e afirma o "Confere".
4. Para cada CA, siga o código de produção de ponta a ponta (rota → caso de uso → persistência, ou tela → API) até o efeito, e confira valor, limite, mensagem exata, estado e permissão contra o texto da spec: o efeito tem de acontecer de fato, não só o teste passar. CA de tela: confira o componente que renderiza a mensagem e os estados, e compare com o `prototipo.html`.

## Passo 2: risco (diff → fora do diff)

1. Leia a `spec.md` inteira (contratos, permissões e decisões dizem o que é quebra ou brecha) e rode `bash scripts/harness/risco.sh`. `risco=nenhum` (só docs, estilo, imagens, testes, gerados): pule os itens 2 a 5 e diga no retorno.
2. Leia **só o diff dos arquivos listados**, começando pelos `*` (alto risco), e confira cada trecho contra as regras inegociáveis do `AGENTS.md`.
3. Para cada contrato público alterado no diff (rota, campo de resposta, função exportada, schema, variável de ambiente), procure os consumidores com `rg` no repositório inteiro e confirme que continuam funcionando.
4. Nos endpoints, funções, regras e consultas alterados, siga o caminho de produção (entrada → permissão → consulta → resposta) até confirmar que a defesa existe de fato. Procure também o que o diff **apagou**: checagem, filtro, auditoria, ramo de erro, teste.
5. Use a skill `seguranca` como checklist dos itens `[padrão]` e `[CA]` que o diff toca.

Quando o acionamento pede só um dos passos (`passos: conformidade` ou `passos: risco`), faça só esse.

## Revisão completa

- Liste **todos** os bloqueantes de uma vez: bloqueante escondido obriga outra rodada.
- **Achado de padrão, não de linha:** ao achar um problema, procure o mesmo padrão no resto do que leu e cite todas as ocorrências no mesmo achado. Descreva a causa, não só o sintoma, para a correção não parar na primeira ocorrência.
- Não rode o `check.sh` se o commit atual já tem o resultado registrado (no `revisao.md` ou no retorno do `dev`).

## Rodada de confirmação

Leitura: a `spec.md` inteira (a correção pode contradizer regra que o achado não cita), o `revisao.md` e `git diff <commit>..HEAD`. Do resto do código, só o que esse diff toca ou chama.

- **Só bloqueantes.** Para cada um: `CORRIGIDO` ou `PENDENTE`, com evidência (`arquivo:linha`). Melhorias da rodada anterior não são conferidas. Revise como mudança nova só o diff desde a rodada anterior, procurando só bloqueantes: correção também introduz problema. Itens fora desse diff ficam como estavam, a menos que a correção os afete.
- **Vermelho primeiro:** a seção "Correções" do `revisao.md` diz que o teste do achado falhou na asserção antes da correção, e com qual mensagem. Confira que a mensagem corresponde ao achado **e** que o teste, lido, falharia sem a correção (corrida sem ordem forçada, ou busca cujo dado satisfaz mais de um critério, passam com o defeito). Sem essa evidência, ou com teste que passaria sem a correção: `PENDENTE`.
- Com merge da integração configurada no intervalo, revise os commits próprios (`git log --first-parent --no-merges -p <commit>..HEAD`) e o `git show --remerge-diff` de cada merge (é na resolução de conflito que o defeito se esconde), não o que a integração trouxe.

## Retorno

1. Primeira linha: **APROVADO** (nenhum bloqueante, mesmo com melhorias) ou **BLOQUEADO**.
2. Bloqueantes, do mais grave ao menos grave, numerados (A1, A2...; na confirmação, mantenha os números e continue do último):
   `A<n> [SPEC|REGRA|QUEBRA|VULN] arquivo:linha — problema (causa) — regra (spec: CA/RN/CT, AGENTS, skill) — correção sugerida`
   Bloqueante sem regra escrita nesta skill, nas skills citadas, no `AGENTS.md` ou na spec: acrescente `[SEM REGRA]` e proponha, em uma linha, a regra e a skill de destino. Melhoria não propõe regra.
   Na confirmação, antes dos novos: `A<n> CORRIGIDO|PENDENTE — resumo — evidência`.
3. Uma linha de cobertura: `Conformidade: <c> de <t> CA cumpridos · Risco: <n> arquivos, <l> linhas` (ou `risco=nenhum`, ou o passo que não foi pedido).
4. `Melhorias:` e uma por linha, até 8: `M<n> [categoria] arquivo:linha — sugestão — motivo`.

Máximo de 25 linhas no total.
