# Roadmap — Rootora 2.0

Status: proposta inicial em 2026-12-14. IDs novos após limpeza da documentação; 029 preserva o número já discutido para feedback. Prioridade P0 = núcleo/gate de release, P1 = expansão/comercial, P2 = hipótese posterior. P/M/G são tamanhos relativos, não prazos. Status inicial a especificar para todas; nenhuma feature implementada pelo presente commit.

## Antes da primeira feature (Sprint 0)
Aprovar documentos/ADRs; configurar o Harness para branch base release/rootora-2.0 e retirar referências obsoletas antes de iniciar a 001; validar baseline de checks e registrar limitações. Ajustes de caminhos após realocação na 002. Não iniciar features em paralelo. Backend antes da UI, revisão independente. Specs criadas sob demanda com os templates existentes.

| Nº | Feature | Depende de | Tela? | Tamanho | Status | Prioridade | Entrega |
|---|---|---|---|---|---|---|---|
| 001 | remocao-bloqueio | — | sim | M | a especificar | P0 | Retirar acessibilidade, interceptação, UI e regras de bloqueio; manter uso opcional |
| 002 | fundacao-arquitetural | 001 | não | G | a especificar | P0 | Harness base, monorepo, API mínima, contratos, CI local |
| 003 | seguranca-e-dados | 002 | não | G | a especificar | P0 | Auth, regras, emuladores, schema, ambientes e exclusão de conta |
| 004 | design-system-navegacao | 002 | sim | M | a especificar | P0 | Tokens, componentes, navegação e novo visual |
| 005 | perfil-onboarding | 003,004 | sim | M | a especificar | P0 | Objetivos, disponibilidade e consentimentos |
| 006 | motor-rotina | 005 | sim | G | a especificar | P0 | Atividades, recorrência, edição e conflitos |
| 007 | habitos-e-metas | 006 | sim | M | a especificar | P0 | Metas, frequência, registros |
| 008 | tarefas | 006 | sim | M | a especificar | P0 | Tarefas pontuais e fatiamento |
| 009 | painel-hoje | 006,007,008 | sim | M | a especificar | P0 | Próxima ação e resumo diário |
| 010 | bem-estar-digital | 001,003,004 | sim | G | a especificar | P0 | Coleta opcional, cobertura, relatórios por período |
| 011 | fundacao-assessor | 003,006 | não | G | a especificar | P0 | Adapter IA, quotas, ferramentas, auditoria e avaliações |
| 012 | assessor-conversa | 009,011 | sim | G | a especificar | P0 | Chat contextual, propostas e aprovação |
| 013 | analise-tempo-tela | 010,012 | sim | M | a especificar | P0 | Sugestões situacionais e comparação |
| 014 | foco-e-procrastinacao | 008,009 | sim | M | a especificar | P0 | Timer e alternativa voluntária |
| 015 | lista-compras | 003,004 | sim | M | a especificar | P1 | Listas e itens editáveis |
| 016 | catalogo-exercicios | 003 | sim | M | a especificar | P1 | Catálogo revisado/licenciado |
| 017 | planejamento-treinos | 006,012,016 | sim | G | a especificar | P1 | Planos editáveis e sugestões |
| 018 | execucao-treinos | 017 | sim | M | a especificar | P1 | Séries, repetições, carga e histórico |
| 019 | planejamento-alimentacao | 006,012 | sim | G | a especificar | P1 | Refeições educativas e substituições |
| 020 | compras-integradas | 015,019 | sim | M | a especificar | P1 | Ingredientes para lista, revisão humana |
| 021 | hidratacao-e-sono | 006 | sim | M | a especificar | P1 | Registros voluntários e lembretes |
| 022 | assessor-saude | 017,018,019,021 | sim | G | a especificar | P1 | Contexto autorizado, limites de saúde |
| 023 | relatorios-integrados | 009,010,014 | sim | M | a especificar | P1 | Evolução por domínio e cobertura; expandir com saúde |
| 024 | proatividade-recomecar | 012,023 | sim | M | a especificar | P1 | Sugestões oportunas, quiet hours e replanejamento |
| 025 | assinaturas | 003,011 | sim | G | a especificar | P1 | Play Billing, entitlements, quotas, restauração |
| 026 | preparacao-release | 003,004,013,014,025,029 | sim | G | a especificar | P0 | Políticas, beta, testes nativos, publicação aprovada |
| 027 | health-connect | 021 | sim | G | a especificar | P2 | Integração opcional após avaliação de dados/permissões |
| 028 | importacao-e-voz | 012,022 | sim | G | a especificar | P2 | Hipóteses separáveis; reespecificar antes de construir |
| 029 | avaliacao-e-feedback | 003,004,009 | sim | M | a especificar | P1 | Review nativo automático e pesquisa interna independente |
| 030 | painel-feedback | 029 | sim | M | a especificar | P2 | Admin restrito; inicialmente console |
| 031 | classificacao-feedback-ia | 029,011 | não | M | a especificar | P2 | Agrupamento de feedback com minimização |

## Sequência e gates
- Fundação: 001–005, remover legado e validar segurança/navegação.
- Núcleo: 006–014, testar ciclo integrado de rotina e assessor sem esperar saúde.
- Expansão: 015–024 conforme validação; apenas dependências necessárias para beta. 023 e 024 podem antecipar módulos de saúde se suas specs limitarem escopo.
- Comercial: 025 e 029 antes de 026. O lançamento não inclui automaticamente todo P1; confirmar escopo com responsável, dependências e validação. 026 ocorre depois de seus pré-requisitos, apesar da numeração.
- Pós-lançamento: 027, 028, 030, 031 e eventual score não punitivo (hipótese, fora da fila). Não construir painel admin completo antes de volume justificar.

Beta fechado: ciclo planejar/executar/entender/ajustar demonstrado, isolamento e exclusão testados, ausência de bloqueio, controle de IA e métricas sem PII. Publicação: revisão de políticas, Data Safety, privacidade, testes em aparelho, assinatura release correta e aprovação de Lucas. Nenhuma data prometida.
