---
name: planejar
description: Gera ou atualiza o plano.md de uma feature a partir da spec e do código atual - impacto, fatias verticais, contratos públicos, teste de cada CT e riscos. Usada pela skill especificar e pelo subagente arquiteto; antes de cada fatia, o implementar a usa para conferir a fatia contra o código de hoje.
argument-hint: "docs/specs/<NNN-nome> [número da fatia para replanejar só ela]"
---

Objetivo: um plano que um modelo médio execute sem decidir projeto, mas sem ditar detalhe interno. Contrato público é decisão do plano; implementação interna é decisão de quem codifica.

## 1. Ler (só o necessário)
- `spec.md` inteira. Regra faltando ou contraditória: pare e devolva a pergunta (na `especificar`, ela volta à entrevista). Não altere regra.
- `docs/architecture.md` (seções relevantes), ADRs citados, a skill de stack do projeto.
- Código: use busca para achar o que já existe (módulos, serviços, componentes, coleções/tabelas, migrations, utilitários, padrões de teste). Reuse antes de criar. Todo caminho citado no plano existe (conferido) ou está marcado "criar".
- Se `plano.md` já existe e só uma fatia foi pedida: siga a seção "Fatia antes de executar".

## 2. Impacto
Na seção "Impacto" do plano, além do que criar e alterar:
- **Consumidores** de todo contrato que muda (rota, campo, evento, função exportada, schema): quem chama e o que muda para ele. Cada um vira tarefa numa fatia.
- **Testes existentes** que a mudança afeta e por quê.
- **Configuração nova** (variável de ambiente, índice, segredo, permissão de infra) e **dados que já existem** (migração, valor padrão): tarefa e registro onde o deploy precisa (`.env.example`, infra, docs).
- "Alterar" cita só arquivo que existe (o `verificar_spec.py` confere); o resto vai em "Criar".

## 3. Fatiar
- Fatias verticais de 0,5 a 2 dias, cada uma demonstrável pelos próprios testes. Os testes ficam **dentro** da fatia, não numa fatia final: bug achado cedo é barato.
- Ordem: groundwork (schema, regras do Firebase, estrutura compartilhada) na 01; dados e API antes da tela que os consome; o resto por valor.
- Marque cada fatia com `· api`, `· tela`, `· mobile`, `· infra` ou `· dados` no título.
- Todo CA em pelo menos uma fatia; CA com parte servidor e parte tela aparece nas duas.
- Feature com mais de ~8 fatias ou ~10 dias: proponha ao responsável dividir em duas specs antes de seguir.

## 4. Escrever cada fatia (modelo `docs/specs/_modelo/plano.md`)
- **Tarefas** em ordem, com caminho completo dos arquivos.
- **Contratos públicos:** rotas (verbo, caminho, códigos), assinaturas de funções exportadas, DTOs/documentos com campos e tipos, nomes de coleções/tabelas, componentes e rótulos exatos na tela, permissão exigida.
- **Teste de cada CT:** uma linha na **Matriz de rastreabilidade** do `plano.md` (CT, fatia, arquivo do teste, "Entra por" e "Confere" copiados da spec). O nome do teste começa com o ID (`CT-03: ...`). Não deixe Evidência preenchida: é de quem implementa.
- **Valores esperados** de cálculos e validações em tabela, tirados da spec. Se a spec não dá o valor, pergunte; não calcule por conta própria.
- **Riscos** da fatia (ex.: índice composto no Firestore, migration expand/contract, regra de segurança a atualizar).
- Segurança: para cada item `[decisão]`/`[CA]` da skill `seguranca` que a spec cobre, a tarefa que o implementa.

## 5. Conferir
- `python3 scripts/harness/verificar_spec.py docs/specs/<NNN-nome>` verde (inclui: todo CA e todo CT da spec aparecem no plano).
- **Testabilidade:** toda linha da matriz tem arquivo, "Entra por" e "Confere". Se você não consegue montar uma linha (a porta de produção não existe, o efeito não é observável, o CT depende de dado que a spec não dá), é **lacuna de testabilidade**: liste em "Perguntas pendentes" no retorno. É mais barato resolver agora que na revisão.
- Painel preenchido com "Próximo passo exato: implementar fatia 01".

## 6. Fatia antes de executar (pedida pelo `implementar`)
Objetivo: a fatia chega a quem implementa conferida contra o código de hoje, sem decisão de projeto sobrando.
1. **Está em dia?** A fatia tem tarefas com caminho completo e contratos públicos, **e** nenhum arquivo que ela cita mudou desde que o plano foi escrito: `git diff --name-only $(git log --diff-filter=A --format=%h -1 -- docs/specs/<NNN-nome>/plano.md)..HEAD`, cruzado com os caminhos da fatia. Então responda "fatia em dia" e pare.
2. Senão, reescreva **só essa fatia**: confira cada caminho (existe ou "criar"), assinaturas e nomes contra o código atual (inclusive o que as fatias anteriores fizeram), reuse o que já existe e atualize as linhas da fatia na matriz (sem tocar na Evidência). Não mexa nas outras fatias nem na marca `[ ]`/`[x]`.
3. Regra faltando ou contraditória: pare e devolva a pergunta; não altere a spec.
4. Retorno em até 6 linhas: o que mudou na fatia e as divergências entre plano e código que você corrigiu.

## 7. Retorno (até 12 linhas)
Fatias (número, título, tag), riscos, divergências entre spec e código encontradas, lacunas de testabilidade, perguntas pendentes.
