# Regras transversais do produto

Baseline; regras detalhadas/valores ainda não confirmados ficam na spec.

- RN-T01: usuário controla dados e rotina; recomendações não alteram atividades sem aprovação explícita.
- RN-T02: separar planejamento de execução; completar uma atividade registra uma execução única; reagendar preserva histórico. Descanso é atividade válida.
- RN-T03: informar ausência, cobertura parcial e zero medido de forma distinta. Tempo de tela não equivale a procrastinação; não usar ausência de eventos como sono.
- RN-T04: coleta de uso Android opcional, revogável, sem bloqueio/interceptação e sem leitura de conteúdo. App útil sem permissão.
- RN-T05: notificações opt-in, preferência e horários silenciosos, sem cobrança moral; não interromper foco/atividade. Limites exatos em spec.
- RN-T06: planos de treino/alimentação são apoio educativo e respeitam restrições informadas; sem diagnóstico, prescrição clínica ou promessa de resultado.
- RN-T07: acesso premium depende de entitlement validado; quota IA aplicada antes da chamada; perda de assinatura não apaga dados. Valores e franquias pendentes.
- RN-T08: feedback interno voluntário e separado de avaliação pública; nenhuma seleção de usuários por nota para review nativo. Ver feedback-review.md.
- RN-T09: excluir conta exige confirmação/reautenticação e processamento seguro; assinatura e exclusão têm jornadas distintas.
- RN-T10: nenhum dado V1 real é apagado pela reconstrução de documentação; reset/migração requer decisão explícita. A premissa é zero usuários ativos, não banco vazio.

## Integração entre módulos (propostas a consolidar nas specs)
- RN-T11: tarefa sem data fica fora das instâncias diárias até ser planejada; toda atividade agendada possui origem e identidade estáveis.
- RN-T12: ao editar plano de treino/refeição/rotina, preservar registros já realizados e suas referências; mudanças em série distinguem passado e ocorrências futuras.
- RN-T13: lista de compras derivada de refeições exige revisão; agregar quantidades somente com unidade compatível e não sobrescrever itens manuais/comprados sem escolha.
- RN-T14: não completar atividade por inferência de uso de tela ou ausência de evento; registro manual e observação automatizada têm origem explícita.
- RN-T15: sem conexão, IA e transações críticas não confirmam ações; sincronização eventual de funções suportadas mostra pendência e conflito.
- RN-T16: progresso é específico por domínio e período; não apresentar score clínico ou comparar usuários.
- RN-T17: se o usuário recusar uma proposta, nenhuma operação de domínio daquela proposta é executada. Edição material exige revisão da proposta resultante.

Detalhamento: [especificação funcional](functional-specification.md). Os IDs RN-T são referências macro, não critérios finais de uma feature.
