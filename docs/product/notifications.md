# Rootora 2.0 — Lembretes, notificações e proatividade

**Estado:** proposta de regras transversais, 2026-12-14. Complementa [especificação funcional](functional-specification.md), RN-T05 e [assessor](../architecture/assistant.md). Não define implementação pronta.

## 1. Propósito

Ajudar o usuário a cumprir um plano escolhido, não maximizar abertura do aplicativo. Notificações são opcionais, contextuais, discretas e revogáveis. O app continua utilizável sem permissão de notificação, sem coleta de uso e sem IA. Nunca usar interrupções coercitivas, bloqueio de outros apps, pressão por streak ou conteúdo de saúde na tela bloqueada.

## 2. Catálogo e canais

| Categoria | Gatilho | Canal preferencial | Controle |
|---|---|---|---|
| Rotina | atividade agendada, lembrete escolhido | local | por categoria e atividade |
| Hábitos/tarefas | horário configurado ou prazo explicitamente escolhido | local | por hábito/tarefa |
| Treino/refeições | horário planejado, se usuário habilitar | local | por área |
| Hidratação/sono | intervalo/horário ajustado pelo usuário | local | por área; não impor frequência |
| Foco | término de sessão iniciada pelo usuário | local/in-app | preferência de som/vibração |
| Revisão diária/semanal | janela escolhida e dados disponíveis | local; abrir evolução | por período |
| Sugestões do assessor | oportunidade relevante, consentimento e limites | in-app primeiro; push opcional | proatividade separada |
| Conta/assinatura | estado relevante verificado ou ação pendente | in-app; push genérico se autorizado | finalidade própria |
| Feedback | elegibilidade neutra e momento de uso adequado | in-app | convite dispensável; nunca push de review |

Notifee local para agenda determinística; FCM somente quando necessário para evento remoto, consentido e validado no backend. Não chamar IA para montar cada lembrete. Notificação de evento de conta não é propaganda; preferir estado confiável no aplicativo e não prometer entrega. Mensagens promocionais, se um dia existir estratégia, exigem finalidade/preferência própria. Não incluir oferta comercial no núcleo desta definição.

## 3. Preferências e valores iniciais propostos

- Solicitar permissão do Android no contexto de ativar primeiro lembrete, com benefício e opção recusar. Preferência interna e permissão do sistema são distintas; se sistema negar, mostrar alternativa e caminho voluntário para configurações. Não repetir pedido invasivo.
- Categorias desligadas até escolha explícita; proatividade do assessor desligada por padrão. Usuário pode selecionar horários, canais, som/vibração, antecedência e pausa temporária.
- Horário silencioso sugerido 22:00–07:00 no fuso atual; editável, inclusive intervalo que atravessa meia-noite. Lembretes de sono previamente escolhidos dentro da janela são exceção explícita por atividade, não autorização geral.
- Limite proposto de sugestões não solicitadas do assessor: no máximo 1 por dia civil e 3 por 7 dias móveis por conta, somando canais; respeitar intervalo mínimo de 24 horas entre sugestões entregues/tentadas quando entrega não for observável. Limite é teto, não meta. Lembretes agendados pelo usuário não consomem essa quota, mas sofrem coalescência de horários.
- Revisão diária no máximo uma por dia habilitado; semanal no máximo uma por semana habilitada. Não reenviar automaticamente se ignorada.
- Antecedência sugerida de 10 minutos para atividades com horário, personalizável; sem horário -> lembrete apenas quando usuário configurar. Não inventar prazos.
- Não solicitar feedback durante execução de atividade ou foco. Critérios de review/feedback em [feedback-review.md](feedback-review.md), não derivados de engajamento negativo ou nota interna.

Valores exatos são hipóteses de UX a aprovar nas specs; respeitar preferências e limites técnicos do Android, sem prometer disparo pontual.

## 4. Decisão de envio

Ordem determinística: evento válido -> autorização/preferência atual -> sessão/atividade ainda relevante -> validade temporal -> horário silencioso -> contexto conhecido de foco/execução -> deduplicação -> limites -> agendar/enviar. Se foco ou execução ativa for conhecida, suprimir sugestões não essenciais; sem contexto confiável, não alegar conhecimento do estado. No término de sessão, alerta solicitado pelo usuário pode ser entregue conforme sua configuração.

Sugestão proativa: comparar dados com histórico próprio e cobertura válida (ex.: agenda sobrecarregada, sessão remarcada, janela de uso observada). A falta de atividade não prova procrastinação. Oferecer alternativa pequena e factível, com escolha “ver sugestão” ou dispensar; nenhuma alteração automática de rotina. IA só quando há valor e quota, preferencialmente ao abrir a sugestão. Conteúdo simples pré-definido, não gerar push sensível a partir de prompt. Sem permissão de uso -> proatividade baseada apenas em dados permitidos.

## 5. Agendamento e consistência

Modelo lógico (não schema final): notificationPreference por finalidade, timezone IANA, quietStart/quietEnd, enabled, version; reminder com id estável, owner, sourceType/sourceId, occurrenceId, dueAt UTC, localDate/time, timezone, channel, expiresAt, status lógico, idempotencyKey. Payload externo contém somente texto genérico e identificador opaco necessário; validar autorização ao abrir deep link. Não enviar tarefa, alimento, condição ou conversa em payload remoto.

- Criar/cancelar/reagendar com mudança de ocorrência, conclusão, pausa, exclusão, logout ou revogação. Cancelar os agendamentos locais conhecidos ao desligar categoria; backend invalida novos envios. Mensagem já entregue pelo sistema não pode ter retirada garantida.
- Recorrência usa data civil e timezone; ao mudar fuso, recalcular ocorrências futuras conforme política do plano (fixa no fuso original ou acompanha local, decisão da F006). Tratar hora inexistente/ambígua explicitamente; não duplicar. Reconciliar após reinício do aparelho, abertura e alteração de permissão, respeitando recursos do SO.
- Identidade idempotente por ocorrência, tipo de lembrete e versão; transação/claim do servidor para push, cancelar agendamento local anterior antes do novo. Evitar envio em todos os dispositivos quando o lembrete foi definido para um único dispositivo; estratégia multi-dispositivo na spec.
- Se janela expirar, descartar; não disparar fila inteira após offline/quiet hours. Coalescer lembretes próximos quando fizer sentido, sem ocultar ações solicitadas. Intervalo de coalescência proposto 10 minutos.
- FCM token associado à instalação/conta, atualização e remoção no logout/revogação. Não usar tópico público para dados privados. Push pode falhar, atrasar ou ser duplicado pelo sistema; estado de rotina não depende dele.
- Android: avaliar permissões necessárias na feature, canais e alarmes inexatos como padrão; não reintroduzir AccessibilityService, overlays ou permissões de alarme exato sem justificativa e revisão. Não usar serviço contínuo apenas para sugerir hábitos.

## 6. Tom e interação

Exemplos de cópia genérica na tela bloqueada: “Você tem uma atividade planejada.”, “Seu intervalo de foco terminou.”, “Há uma sugestão para sua rotina.” Dentro do app autenticado: explicar motivo e apresentar opção. Evitar “você falhou”, “perdeu seu progresso” ou metas clínicas. Ação de notificação abre tela autorizada; concluir, reagendar e aceitar proposta exigem operação de domínio correspondente, sem falsa confirmação. Não registrar leitura/entrega como fato se o sistema só retornou tentativa. Métricas genéricas em [analytics.md](analytics.md).

## 7. Validação e entregas

Testar recusa/permissão revogada, alteração de preferência, quiet hours cruzando meia-noite, mudança de fuso e horário de verão, replanejamento/conclusão, retry, dois dispositivos, logout e token inválido, reinício, app em background/fechado, ausência de cobertura, foco ativo, limite global de sugestões, expiração e payload sem dados sensíveis. Teste manual Android real para comportamento do SO. Nenhum push real no CI. F005 preferências; F006/007/008 lembretes de plano; F014 foco; F021 saúde; F024 proatividade; F025 conta; F026 validação final. Sem novo serviço até necessidade demonstrada.
