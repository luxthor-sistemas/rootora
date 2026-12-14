# Rootora 2.0 — Métricas, analytics e evolução

**Estado:** definição macro proposta, 2026-12-14. Nenhum evento implementado ou resultado observado. Complementa [PRD](../product-overview.md), [especificação funcional](functional-specification.md), [regras](business-rules.md) e [governança](../architecture/data-governance.md).

## 1. Objetivo e separação de dados

Medir se o Rootora ajuda o usuário a planejar, executar, compreender e ajustar sua rotina. Tempo dentro do aplicativo não é objetivo primário. Há dois sistemas distintos:
- **Evolução pessoal:** dados privados do próprio usuário; cálculos determinísticos a partir dos registros de domínio autorizados. Não enviar registros de saúde, hábitos, conteúdo ou apps utilizados ao Firebase Analytics.
- **Analytics de produto:** eventos mínimos e agregáveis de jornada, confiabilidade e conversão, conforme base legal e preferências. Não é fonte de verdade dos registros pessoais, das assinaturas ou da cobrança de IA.

Não criar score global de saúde, ranking social, penalidade por desativar coleta ou inferência de causalidade entre uso digital e bem-estar.

## 2. Indicadores de produto

Definições e metas abaixo são propostas para validação de beta, não benchmarks comprovados. Coortes excluem contas internas/testes identificadas por ambiente e eventos duplicados. Reportar tamanho da amostra, cobertura de coleta e janela. Opt-out e exclusão devem ser tratados como ausência de observação/censura, não fracasso automático.

| Indicador | Definição proposta | Hipótese inicial |
|---|---|---|
| Onboarding | contas distintas que concluem onboarding / contas que iniciaram na mesma coorte, em até 7 dias | >=75% |
| Ativação | conta cria ou confirma primeiro plano e realiza pelo menos uma atividade válida em até 7 dias após início | estabelecer baseline |
| Tempo até primeiro plano | mediana e p90 entre início de onboarding e primeiro plano persistido; mostrar fração sem plano ao fim da janela | reduzir atrito |
| D7 | contas ativadas com ação significativa no 7º dia civil após ativação / coorte ativada com janela D7 madura | >=35% |
| D30 | mesma definição no 30º dia civil, com janela madura | >=20% |
| Aceitação de propostas | propostas distintas aprovadas / propostas distintas efetivamente apresentadas, com janela de decisão definida | >=30% |
| Aplicação bem-sucedida | propostas aprovadas efetivamente aplicadas / propostas aprovadas com prazo de execução maturado | monitorar falhas |
| Conversão premium | contas elegíveis inicialmente gratuitas que ativam entitlement pago verificado em até 30 dias / coorte elegível com janela madura | >=3% |
| Confiabilidade | proporção de operações válidas concluídas; latência p50/p95, falhas por código não sensível | estabelecer SLO em beta |
| Custo IA | custo efetivo do provedor por interação e usuário ativo, em relatório operacional restrito | manter orçamento |

Ação significativa para retenção: criar/editar plano, registrar/concluir atividade, iniciar sessão voluntária de foco ou enviar solicitação ao assessor. Abertura de tela, recebimento de push e review da loja não contam. Usar data civil no fuso registrado para a coorte; não misturar retenção exata do dia com retenção acumulada. Indicador primário sugerido: proporção semanal de contas ativadas com plano e ao menos uma execução válida; não confundir com eficácia clínica.

## 3. Evolução do usuário — contratos de cálculo propostos

Janelas dia/semana/mês em data civil no fuso aplicável; instantes UTC. Semana proposta segunda a domingo. Período atual parcial identificado. Registros realizados não são reescritos por alterações futuras no plano; agregadores versionados. Ausência, zero observado, dado parcial e indisponível são estados distintos.

| Métrica | Fórmula ou regra | Origem lógica |
|---|---|---|
| Adesão da rotina | ocorrências elegíveis concluídas / ocorrências elegíveis previstas com prazo já decorrido; apresentar também próximas e puladas | routineActivities + referência de execução |
| Hábitos | cumprimento por meta e janela da versão vigente; ocorrência binária ou quantidade conforme tipo, não média de unidades distintas | habits + executionLogs |
| Tarefas | concluídas e pendentes por período; conclusão de tarefa não duplica conclusão da atividade vinculada | tasks + execução |
| Foco | soma de intervalos efetivos de sessão sem pausas, deduplicados | focusSessions |
| Tempo de tela | segundos observados não sobrepostos na janela suportada, por app/categoria somente quando permitido; cobertura e método explícitos | screenTimeDaily |
| Treinos | sessões efetivamente realizadas, duração observada/informada, histórico por exercício e carga; não inferir ganho muscular | workoutSessions |
| Alimentação | refeições registradas / refeições planejadas elegíveis apenas se houver denominador válido; não chamar de qualidade nutricional | mealPlans/mealLogs |
| Hidratação | volume registrado em mL e proporção da meta voluntária válida do dia, se definida | hydrationLogs |
| Sono | duração informada ou diferença válida entre instantes de dormir/acordar, com origem e cobertura | sleepLogs |
| Compras | itens marcados comprados / itens válidos da lista; quantidade comprada não equivale a consumo | shoppingLists/items |

Adesão: proposta de contabilização — pulada entra no denominador quando a ocorrência era elegível; cancelada antes da janela não entra; reagendada mantém histórico e é contada apenas na nova ocorrência elegível, não como duas. Após encerramento da janela, alterações retroativas precisam de política específica na spec (006/023) e versão da projeção; não apagar insucesso por mudança posterior. Descanso planejado é atividade legítima; não tratá-lo como inatividade. Denominador zero -> mostrar “sem atividades elegíveis”, nunca 0% ou 100%. Atividade futura fora do denominador; atividades sem horário tornam-se elegíveis ao encerrar a data. Exemplo: 3 concluídas, 1 pulada, 1 pendente vencida, 2 futuras e 1 ocorrência substituída por reagendamento = 3/5, 60%, assumindo que a nova ocorrência ainda é futura.

Tempo de tela: comparar períodos equivalentes e cobertura comparável; variação percentual = (atual - anterior) / anterior * 100, somente anterior >0. Sem cobertura suficiente -> não calcular variação. Não extrapolar registros de aplicativos autorizados para todo o dispositivo; não inferir sono ou procrastinação. Agregação horária depende da validação de UsageStats na F010. Dados em fontes/versões diferentes não são diretamente comparáveis sem normalização validada.

## 4. Catálogo inicial de eventos

Nomes estáveis snake_case, emitidos uma vez por transição confirmada, não por renderização. Schema allowlist e revisão de privacidade antes de ligar cada evento. Nome técnico não autoriza coleta. Eventos de saúde ou uso específicos não são enviados à plataforma de analytics; evolução é calculada internamente. Em analytics, usar apenas eventos genéricos de rotina se não revelarem categorias sensíveis.

| Evento | Disparo | Parâmetros permitidos propostos |
|---|---|---|
| onboarding_started / onboarding_completed | início real / persistência concluída | schema_version, app_version |
| first_plan_created | primeiro plano persistido, uma vez por conta | schema_version |
| meaningful_action | ação genérica confirmada elegível à retenção | schema_version; sem título, domínio sensível, conteúdo ou horário de rotina |
| assistant_proposal_presented | proposta de fato exibida | schema_version |
| assistant_proposal_decided | decisão confirmada | outcome (approved/rejected/expired quando observável) |
| assistant_action_result | aplicação confirmada ou falha | outcome, error_category em allowlist |
| paywall_viewed | comparação de planos exibida | entrypoint genérico aprovado |
| purchase_result | retorno reconciliado da compra | outcome genérico; sem token, preço individual ou transactionId |
| notification_opened | abertura verificável por ação do usuário | channel genérico aprovado, sem payload |
| feedback_submitted | feedback persistido | schema_version; sem nota, comentário ou categoria |
| operation_failed | falha final observável | operation_class genérica, error_category |

Identificadores de deduplicação e correlação permanecem no backend operacional; não colocar UID, e-mail, IDs de recursos, mensagens, prompts, nomes de apps, conteúdo de notificação, medidas de saúde, dados de compra ou texto livre nos parâmetros externos. SDKs podem coletar identificadores/metadados próprios: inventariar coleta automática e configurar conforme governança; não presumir anonimato. Eventos de aceitação/conversão/custo preferencialmente calculados sobre estado confiável do servidor com acesso restrito. Não ligar captura automática de telas com nomes que revelem saúde.

## 5. Qualidade, operação e validação

Eventos com versão, finalidade, origem, responsável, retenção e regra de deduplicação cadastrados antes do uso. Métricas no backend por fatos confirmados, idempotência, fuso e janela; não somar duas fontes para o mesmo fato. Relatórios operacionais sem texto livre. Dashboard inicial simples; nenhuma infraestrutura analítica extra até volume justificar.

Testar: denominador zero; futuro; reagendamento/recorrência; duplicidade e retry; registro offline; passagem de meia-noite/fuso; revogação e cobertura parcial; proposta exibida duas vezes; pagamento pendente não convertido; coortes imaturas; ausência de dados sensíveis no SDK e logs. Revisar cálculos com exemplos conhecidos antes de usar em produção. F005–F014 introduzem eventos necessários; F023 consolida evolução; F025 valida conversão; F029 feedback; F026 verifica inventário final.
