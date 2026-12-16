# Mapa de telas e jornadas — Rootora 2.0

Complemento do [Design System](../design-system.md) e da [especificação funcional](../product/functional-specification.md). Proposta de arquitetura da informação; não é protótipo final. Cinco destinos principais, sem uma aba por funcionalidade.

| Destino | Telas / subfluxos | Ação dominante |
|---|---|---|
| Entrada | login, cadastro, recuperar senha, onboarding, primeira rotina | entrar / começar |
| Hoje | resumo do dia, próxima atividade, detalhes, concluir/reagendar, foco, Estou procrastinando | executar próxima ação |
| Rotina | dia, semana, atividade, criar/editar, recorrência, conflitos, modelos | planejar |
| Assessor | conversa, contexto, proposta de rotina, proposta de treino/refeição, confirmação, histórico de ações, quota | conversar e decidir |
| Minha vida | áreas e atalhos para hábitos, tarefas, treinos, alimentação, compras, hidratação e sono | escolher área |
| Evolução | visão geral, período, relatórios por área, uso digital, comparação e recomeço | compreender e ajustar |
| Perfil (cabeçalho) | objetivos, disponibilidade, dados pessoais, consentimentos, uso de tela, notificações, plano/assinatura, privacidade, exclusão de conta | gerenciar preferências |

## Telas internas por área
- Hábitos: lista, criar/editar, detalhes, registro e histórico.
- Tarefas: lista, criar/editar, etapas, detalhe e planejamento.
- Treinos: catálogo/detalhe de exercício, plano semanal, editor, revisão de proposta, sessão em execução, registro de séries e histórico.
- Alimentação: plano semanal, refeições e ingredientes, editor, substituição, registro, prévia de lista de compras.
- Compras: listas, detalhe/checklist, adicionar item, prévia de integração, confirmar mesclagem.
- Hidratação: progresso, registro rápido, meta e histórico. Sono: plano/registro, histórico e preferências.
- Bem-estar digital: resumo de uso observado, período/categorias, detalhe e consentimento/permissão. Sem tela de bloquear apps.
- Comercial: comparar planos, compra/pendência/erro/restauração, gerenciar assinatura; pesquisa interna automática e confirmação. Review público nativo e independente, sem botão no perfil.

## Conexões essenciais
Hoje → atividade → tela de execução do módulo → atualização do dia. Rotina → criar atividade a partir de módulo ou proposta → revisão → salvar. Assessor → proposta → prévia → confirmar → abrir rotina/área atualizada. Alimentação → refeições selecionadas → prévia de compras → lista. Evolução → insight → assessor → proposta. Perfil → consentimento/permissão → retorno à tela com estado atualizado.

## Regras de apresentação
Cada tela tem objetivo dominante; ações secundárias em menus ou sheets, não adicionar abas extras. Mostrar dados reais ou estado vazio; não preencher métricas fictícias em produção. Estados obrigatórios conforme aplicável: carregando, vazio, erro recuperável, sucesso, offline/pendente, sem permissão, conflito e quota. Operação não confirmada não aparece como concluída. Para gráficos, mostrar período, unidade e cobertura, com leitura textual acessível. Textos finais e protótipos testáveis pertencem à spec de cada feature; exemplos de interface não são critérios de aceite aprovados.
