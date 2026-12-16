# Modelo de dados — proposta

Firestore; IDs opacos por entidade, dados do usuário sob users/{uid}, sem tenant empresarial. Lista de coleções é alvo lógico, criada por feature. Esquema final e índices são contratos nas specs, não migrations executadas.

| Coleção (sob users/{uid} salvo indicação) | Conteúdo | Autoridade de escrita proposta |
|---|---|---|
| preferences, goals, consents | preferências, objetivos, aceite versionado/revogação | API para consentimento e campos críticos |
| routineTemplates, routineActivities | recorrência e plano por dia/fuso | API |
| tasks, habits | definição e metas | API inicialmente; acesso direto apenas se validado |
| executionLogs | referência de atividade, fonte, ocorridoEm, estado | API idempotente |
| focusSessions | início/fim/duração | cliente dono com regras estritas ou API (fixar na spec) |
| workoutPlans, workoutSessions | plano versionado e execução | API; registros offline mediante fila |
| mealPlans, mealLogs | planejamento e registro voluntário | API |
| shoppingLists/{id}/items | listas e itens | cliente dono se regras testadas |
| hydrationLogs, sleepLogs | registros informados | cliente dono se regras testadas |
| screenTimeDaily | agregação por período e fonte | ingestão API, idempotente |
| dailySummaries, weeklyInsights | projeções recalculáveis | servidor |
| assistantConversations, assistantRecommendations, assistantActions | contexto mínimo, proposta e trilha | servidor |
| subscriptions, aiUsage | entitlement, uso e orçamento | servidor, leitura limitada |
| feedbacks/{feedbackId} (global) | nota interna e mensagem | servidor; admin restrito |
| exerciseCatalog, activityCatalog (global) | conteúdo revisado/licenciado | servidor; leitura controlada |

## Contrato conceitual da rotina
RoutineActivity: id, type (task/habit/workout/meal/focus/hydration/sleep/rest/custom), sourceId opcional, title, scheduledDate YYYY-MM-DD, scheduledTime opcional HH:mm, timezone IANA, estimatedDurationMin, status (pending/completed/skipped/rescheduled), completedAt opcional, version, createdAt, updatedAt. Reagendamento mantém referência/histórico; recorrência usa ID determinístico por modelo + ocorrência, com política explícita de edição da série. Execução é única por operação e alimenta projeções. Registros efetivos não são duplicados para contabilizar adesão.

## Uso digital
Resumo por data, timezone, janela, cobertura (complete/partial/unavailable), versão do agregador e categorias/apps autorizados: segundos observados, contagem de aberturas somente se método validado, buckets horários quando suportados. Dado ausente/null não equivale a 0. Não capturar conteúdo, notificações, URL, teclado ou histórico de terceiros. Não inferir sono por ausência. Substituir agregado versionado em vez de merge de mapa que mantém chaves antigas.

## Sincronização e integridade
Cada operação tem uma autoridade de escrita; não misturar Admin SDK e gravações cliente para o mesmo campo crítico. Cliente offline mostra cache e pendência; comandos de API offline entram em fila local persistente, idempotencyKey, version/expectedVersion e confirmação de servidor; conflito 409 exige recarregar/reaplicar explicitamente. Dados simples aprovados podem usar cache do SDK com regras testadas. Não expor saúde em cache desprotegido; avaliar armazenamento local e limpeza no logout. Definir políticas por entidade na spec antes de habilitar offline.

Índices compostos por consulta, limit/cursor, timestamps servidor, contadores derivados, transações/batch dentro de limites. Sem arrays crescentes ou listeners irrestritos. Regras negam por default; acesso direto é allowlist, coleções privadas server-only. Admin SDK exige autorização explícita por caminho e UID. Exclusão de conta abrange subcoleções, feedbacks e fornecedores conforme retenção legal; reautenticar antes de iniciar job idempotente. Sem reset automático de dados existentes; novo schema em ambiente dev primeiro.

## Referências de integração (contrato conceitual)
- Tarefa/hábito/plano têm ID estável; atividade referencia origem e versão quando relevante. Tarefa sem agendamento não exige RoutineActivity.
- WorkoutSession referencia workoutPlanId/versão, atividade quando vinculada e conjunto de exercícios realizados; não copiar a sessão em outro log de domínio para calcular métricas.
- MealLog referencia refeição/plano e versão se houver; itens derivados de compras guardam referência de origem suficiente para revisar duplicidade, sem tornar compras dependente do histórico de refeições.
- ExecutionLog referencia evento de domínio com sourceId/sourceType e chave idempotente; o mesmo fato não gera dois resultados contabilizados. Decidir na spec se é referência de conclusão ou projeção, não segunda fonte de verdade.
- Hidratação registra volume/unidade e instante; sono guarda intervalo ou dados parciais com fuso e origem manual/importada quando suportada. Não converter falta de dados em zero.
- Planos editados não sobrescrevem a versão usada em sessões/realizações passadas. Agregações podem ser reprocessadas a partir de registros e critérios versionados.
Campos físicos, índices, retenção, regras de exclusão e transação são definidos na spec de cada módulo, sem antecipar coleções desnecessárias.
