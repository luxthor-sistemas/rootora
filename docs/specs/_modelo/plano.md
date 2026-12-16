# Plano — NNN [Nome da feature]

- **Spec:** `./spec.md` · **Branch:** `feat/NNN-nome` · **Trilha:** padrão | crítica
- **Status:** planejado | em execução | bloqueado | concluído

## Painel (atualize a cada parada)
- **Feito:** [fatias concluídas, uma linha cada]
- **Falta:** [fatias pendentes]
- **Bloqueios / decisões pendentes:** [nenhum | pergunta objetiva + recomendação]
- **Próximo passo exato:** [ex.: "implementar fatia 02"]

## Impacto
- **Criar:** `caminho` — responsabilidade
- **Alterar:** `caminho` — o que muda (só arquivo que existe; o `verificar_spec.py` confere)
- **Consumidores:** [quem usa o contrato que muda (rota, campo, evento, função exportada) e a tarefa que o atualiza; ou "nenhum"]
- **Testes existentes afetados:** [arquivo — por quê; ou "nenhum"]
- **Configuração e dados:** [variável de ambiente, índice, segredo, migração de dados existentes; ou "nenhum"]
- **Riscos:** [ex.: migration com valor default; índice composto no Firestore; regra de segurança a ajustar]

## Matriz de rastreabilidade (CT → teste → evidência)
Contrato de teste da feature. O planejamento preenche as cinco primeiras colunas (uma linha por CT da spec); quem implementa preenche **Evidência** ao fechar a fatia, no formato `arquivo:linha · vermelho: <teste> falhou com "<asserção curta>"` (ou `sem vermelho: <motivo>` para tela e código de ligação). `python3 scripts/harness/rastrear.py docs/specs/NNN --fatia N` confere que o teste existe, tem o ID no nome, não está pulado e que a evidência aponta para ele. A revisão lê esta tabela e, para cada CT, só a função de teste citada na Evidência.

| CT | Fatia | Arquivo do teste | Entra por | Confere | Evidência |
|---|---|---|---|---|---|
| CT-01 | 01 | `caminho/do/teste` | [porta de produção] | [efeito] | |

## Fatias
Fatia = entrega vertical de 0,5 a 2 dias, demonstrável pelos seus testes, com os testes dentro da própria fatia. Ordem sugerida: dados e API antes da tela que os usa. Groundwork (schema, estrutura compartilhada) entra na fatia 01.

### [ ] Fatia 01 · api — [título]
- **Entrega:** CA-01, CA-02 · **Testes:** CT-01, CT-02
- **Tarefas** (ordem de execução):
  1. [arquivo e o que fazer; contrato público: rota/função/DTO/campos/tipos]
  2. Teste `CT-01: ...` (linha na matriz acima).
- **Pronto quando:** CTs da fatia verdes e `check.sh` verde.

### [ ] Fatia 02 · tela — [título]
- **Entrega:** CA-03 · **Testes:** CT-03
- **Tarefas:**
  1. [componentes, hooks, rótulos exatos, estados]

## Decisões tomadas na implementação
- [AAAA-MM-DD] [decisão de uma linha e motivo]
