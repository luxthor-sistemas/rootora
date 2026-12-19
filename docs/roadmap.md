# Roadmap — Rootora 2.0

**Revisão:** 2026-12-14. Sequência de implementação revisada conforme a documentação macro do superapp. Os 31 IDs e nomes permanecem estáveis; nenhuma feature foi implementada por esta revisão. Prioridades: P0 = núcleo/gate de publicação; P1 = expansão e comercial da versão-alvo; P2 = hipótese posterior. P/M/G são tamanhos relativos, não prazos nem compromissos de entrega.

Escopo-alvo da primeira versão pública: 27 funcionalidades (001–026 e 029). Quatro posteriores (027, 028, 030, 031). P1 não significa opcional para o lançamento. Qualquer redução exige decisão explícita do responsável.

## Antes da primeira feature

Validar [PRD](product-overview.md), [especificação funcional](product/functional-specification.md), [arquitetura](architecture.md), [Design System](design-system.md), [mapa de telas](design/screen-map.md) e ADRs. Confirmar somente decisões que bloqueiem a próxima feature; não inventar aprovação de preços, quotas, fornecedores, curadoria ou textos legais. Avaliar código reaproveitável e baseline sem apagar dados reais. Uma feature por vez; backend e contratos antes da UI; revisão independente. Cada feature recebe spec e protótipo próprio quando necessário. Preservar main e archive/rootora-1.0, integrar features da 2.0 em release/rootora-2.0.

## Fila de funcionalidades

A tabela preserva as colunas originais. Referências canônicas abreviadas na coluna Documentos; PRD, regras transversais e estratégia de testes aplicam-se a todas as features pertinentes. Dependências são pré-requisitos de implementação, não ordem numérica obrigatória. Para publicação, além das dependências diretas da 026, todos os itens do escopo-alvo devem estar aprovados, ou ter alteração de escopo explicitamente autorizada.

| Nº | Feature | Depende de | Tela? | Tamanho | Status | Prioridade | Entrega | Documentos |
|---|---|---|---|---|---|---|---|---|
| 001 | remocao-bloqueio | — | sim | M | especificada | P0 | Retirar acessibilidade, interceptação, regras e UI de bloqueio; preservar coleta opcional. Validar manifest mesclado e aparelho. | [A](architecture.md), [S](architecture/security-privacy.md), [T](architecture/testing-strategy.md), [F](product/functional-specification.md) |
| 002 | fundacao-arquitetural | 001 | não | G | a especificar | P0 | Organizar monorepo, API mínima, contratos, ambientes e testes. Definir abstração de notificações e telemetria mínima, sem ativar coleta externa ou push. | [A](architecture.md), [D](architecture/data-model.md), [I](architecture/infrastructure.md), [API](architecture/api-standards.md), [T](architecture/testing-strategy.md), [N](product/notifications.md), [M](product/analytics.md) |
| 003 | seguranca-e-dados | 002 | não | G | a especificar | P0 | Auth e autorização por UID, regras, emuladores, inventário, consentimentos versionados, retenção e API de exclusão idempotente; definir exportação e limpeza de dados. | [S](architecture/security-privacy.md), [G](architecture/data-governance.md), [D](architecture/data-model.md), [API](architecture/api-standards.md), [T](architecture/testing-strategy.md) |
| 004 | design-system-navegacao | 002 | sim | M | a especificar | P0 | Tokens linho/verde/violeta, componentes, cinco destinos, estados, acessibilidade e navegação integrada. Validar protótipos no aparelho. | [V](design-system.md), [U](design/screen-map.md), [T](architecture/testing-strategy.md) |
| 005 | perfil-onboarding | 003,004 | sim | G | a especificar | P0 | Login, objetivos, disponibilidade, fuso, consentimentos graduais, preferências de lembretes e permissões; jornada de privacidade/exclusão e início do onboarding. Instrumentar eventos mínimos autorizados. | [F](product/functional-specification.md), [G](architecture/data-governance.md), [S](architecture/security-privacy.md), [N](product/notifications.md), [M](product/analytics.md), [V](design-system.md), [U](design/screen-map.md) |
| 006 | motor-rotina | 005 | sim | G | a especificar | P0 | Atividades, recorrência, versões, conflitos e execução única. Implementar agendamento local idempotente, cancelamento/reagendamento, fuso e horários silenciosos; primeiro plano manual e métrica de adesão. | [R](product/business-rules.md), [F](product/functional-specification.md), [D](architecture/data-model.md), [API](architecture/api-standards.md), [N](product/notifications.md), [M](product/analytics.md), [T](architecture/testing-strategy.md) |
| 007 | habitos-e-metas | 006 | sim | M | a especificar | P0 | Metas, frequência, registros, pausa/retomada, lembretes opcionais e progresso sem punição. | [F](product/functional-specification.md), [R](product/business-rules.md), [N](product/notifications.md), [M](product/analytics.md), [C](product/scientific-foundation.md) |
| 008 | tarefas | 006 | sim | M | a especificar | P0 | Tarefas pontuais, etapas, prazo, planejamento e lembretes opcionais; preservar histórico e deduplicar execução. | [F](product/functional-specification.md), [R](product/business-rules.md), [D](architecture/data-model.md), [N](product/notifications.md), [M](product/analytics.md) |
| 009 | painel-hoje | 006,007,008 | sim | M | a especificar | P0 | Próxima ação, agenda e estados do dia; ativação e ações significativas com métricas autorizadas, sem duplicar registros. | [F](product/functional-specification.md), [V](design-system.md), [U](design/screen-map.md), [M](product/analytics.md), [D](architecture/data-model.md) |
| 010 | bem-estar-digital | 001,003,004,005 | sim | G | a especificar | P0 | Uso Android consentido, agregados, cobertura, períodos, revogação e descarte. Validar metodologia no aparelho e ausência de acesso a conteúdo. | [F](product/functional-specification.md), [S](architecture/security-privacy.md), [G](architecture/data-governance.md), [D](architecture/data-model.md), [M](product/analytics.md), [T](architecture/testing-strategy.md) |
| 011 | fundacao-assessor | 003,006 | não | G | a especificar | P0 | Adapter IA, contexto mínimo, ferramentas allowlist, orçamento/quotas, reservas atômicas, propostas e avaliações. Validar fornecedor, tratamento de dados e custo antes de contexto real. | [IA](architecture/assistant.md), [G](architecture/data-governance.md), [S](architecture/security-privacy.md), [API](architecture/api-standards.md), [T](architecture/testing-strategy.md), [P](product/plans-and-features.md), [E](product/monetization.md) |
| 012 | assessor-conversa | 009,011 | sim | G | a especificar | P0 | Chat contextual, personalidade, prévia, edição/recusa/confirmação, conflito e quota; medir proposta apresentada, aprovada e aplicada separadamente. | [IA](architecture/assistant.md), [F](product/functional-specification.md), [V](design-system.md), [U](design/screen-map.md), [M](product/analytics.md), [P](product/plans-and-features.md), [T](architecture/testing-strategy.md) |
| 013 | analise-tempo-tela | 010,012 | sim | M | a especificar | P0 | Análise observacional com cobertura comparável; sugestões concretas, sem causalidade, culpa ou inferência de sono. | [IA](architecture/assistant.md), [M](product/analytics.md), [C](product/scientific-foundation.md), [F](product/functional-specification.md), [G](architecture/data-governance.md) |
| 014 | foco-e-procrastinacao | 008,009 | sim | M | a especificar | P0 | Timer voluntário independente, pausa, retomada, alerta de fim solicitado e alternativa de ação pequena; sem bloqueio. | [F](product/functional-specification.md), [N](product/notifications.md), [M](product/analytics.md), [C](product/scientific-foundation.md), [T](architecture/testing-strategy.md) |
| 015 | lista-compras | 003,004,005 | sim | M | a especificar | P1 | Listas e itens manuais, quantidades, unidades, estados e persistência autorizada. | [F](product/functional-specification.md), [R](product/business-rules.md), [D](architecture/data-model.md), [G](architecture/data-governance.md), [V](design-system.md) |
| 016 | catalogo-exercicios | 003,004 | sim | G | a especificar | P1 | Catálogo versionado, fontes, licenças, instruções e mídia revisadas; processo de curadoria e aprovação profissional antes de orientar execução. | [H](product/health-content.md), [C](product/scientific-foundation.md), [F](product/functional-specification.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md) |
| 017 | planejamento-treinos | 006,012,016 | sim | G | a especificar | P1 | Planos manuais/editáveis, equipamento e tempo, integração à rotina; sugestões individualizadas somente após gate profissional/jurídico e validação de protocolo. | [H](product/health-content.md), [C](product/scientific-foundation.md), [IA](architecture/assistant.md), [F](product/functional-specification.md), [R](product/business-rules.md), [D](architecture/data-model.md), [T](architecture/testing-strategy.md) |
| 018 | execucao-treinos | 017 | sim | M | a especificar | P1 | Sessões, séries, repetições, carga, duração, substituições revisadas e histórico versionado. | [H](product/health-content.md), [F](product/functional-specification.md), [R](product/business-rules.md), [D](architecture/data-model.md), [M](product/analytics.md), [T](architecture/testing-strategy.md) |
| 019 | planejamento-alimentacao | 006,012 | sim | G | a especificar | P1 | Curadoria de refeições, ingredientes e restrições, planos manuais, registro e substituições; IA personalizada apenas com revisão e fontes validadas. | [H](product/health-content.md), [C](product/scientific-foundation.md), [IA](architecture/assistant.md), [F](product/functional-specification.md), [D](architecture/data-model.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md) |
| 020 | compras-integradas | 015,019 | sim | M | a especificar | P1 | Derivação determinística de ingredientes, unidades compatíveis, prévia e mesclagem confirmada sem sobrescrever itens existentes. | [F](product/functional-specification.md), [R](product/business-rules.md), [D](architecture/data-model.md), [H](product/health-content.md), [T](architecture/testing-strategy.md) |
| 021 | hidratacao-e-sono | 006 | sim | M | a especificar | P1 | Registros voluntários, metas escolhidas, horários e lembretes; curadoria específica e limites, sem diagnóstico ou meta universal. | [H](product/health-content.md), [C](product/scientific-foundation.md), [N](product/notifications.md), [M](product/analytics.md), [G](architecture/data-governance.md), [D](architecture/data-model.md) |
| 022 | assessor-saude | 017,018,019,020,021 | sim | G | a especificar | P1 | Integrar contexto autorizado de saúde e compras, regras de catálogo, restrições, segurança e aprovação humana; liberar personalização somente com revisão profissional/jurídica e avaliações aprovadas. | [IA](architecture/assistant.md), [H](product/health-content.md), [C](product/scientific-foundation.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md), [P](product/plans-and-features.md) |
| 023 | relatorios-integrados | 009,010,014,018,019,020,021 | sim | G | a especificar | P1 | Evolução integrada com fórmulas, janelas, cobertura, denominadores, deduplicação e projeções verificáveis; separar dados pessoais de analytics externo. | [M](product/analytics.md), [F](product/functional-specification.md), [D](architecture/data-model.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md), [V](design-system.md) |
| 024 | proatividade-recomecar | 012,013,023 | sim | M | a especificar | P1 | Sugestões opt-in, limites e quiet hours, replanejamento aprovado; in-app primeiro, FCM só se necessário e autorizado; não consumir franquia silenciosamente. | [N](product/notifications.md), [IA](architecture/assistant.md), [M](product/analytics.md), [G](architecture/data-governance.md), [P](product/plans-and-features.md), [T](architecture/testing-strategy.md) |
| 025 | assinaturas | 003,011 | sim | G | a especificar | P1 | Aprovar oferta, preços, franquias e economia unitária; Play Billing, verificação, entitlement, restauração, quotas e downgrade sem perda de dados. | [E](product/monetization.md), [P](product/plans-and-features.md), [IA](architecture/assistant.md), [M](product/analytics.md), [S](architecture/security-privacy.md), [T](architecture/testing-strategy.md), [L](legal-drafts/README.md) |
| 026 | preparacao-release | 003,004,013,014,020,022,023,024,025,029 | sim | G | a especificar | P0 | Validar escopo, beta integrado, regressão, aparelho, conteúdo de saúde, privacidade/termos, Data Safety, billing, assinatura de release e rollback; publicação só com aprovação. | [PRD](product-overview.md), [F](product/functional-specification.md), [T](architecture/testing-strategy.md), [G](architecture/data-governance.md), [H](product/health-content.md), [L](legal-drafts/README.md), [P](product/plans-and-features.md), [I](architecture/infrastructure.md), [V](design-system.md) |
| 027 | health-connect | 021 | sim | G | a especificar | P2 | Integração opcional após avaliação de permissões, fontes, governança e políticas; sem substituir registros manuais. | [H](product/health-content.md), [G](architecture/data-governance.md), [S](architecture/security-privacy.md), [D](architecture/data-model.md), [T](architecture/testing-strategy.md) |
| 028 | importacao-e-voz | 012,022 | sim | G | a especificar | P2 | Hipóteses separáveis, reespecificar antes de construir; validar dados, consentimentos, mídia, limites e custos. | [IA](architecture/assistant.md), [G](architecture/data-governance.md), [H](product/health-content.md), [T](architecture/testing-strategy.md), [P](product/plans-and-features.md) |
| 029 | avaliacao-e-feedback | 003,004,009 | sim | M | a especificar | P1 | Pesquisa interna independente, persistência e suporte; review nativo com elegibilidade neutra, sem filtro por nota; eventos sem comentário/nota. | [FB](product/feedback-review.md), [M](product/analytics.md), [G](architecture/data-governance.md), [V](design-system.md), [T](architecture/testing-strategy.md) |
| 030 | painel-feedback | 029 | sim | M | a especificar | P2 | Admin restrito quando volume justificar; inicialmente console com IAM, sem acesso indiscriminado. | [FB](product/feedback-review.md), [S](architecture/security-privacy.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md) |
| 031 | classificacao-feedback-ia | 029,011 | não | M | a especificar | P2 | Agrupamento somente com minimização, finalidade autorizada, avaliação e orçamento; não enviar comentários brutos sem validação. | [FB](product/feedback-review.md), [IA](architecture/assistant.md), [G](architecture/data-governance.md), [T](architecture/testing-strategy.md), [P](product/plans-and-features.md) |

## Ordem recomendada de execução

| Fase | Ordem (uma feature por vez) | Resultado verificável |
|---|---|---|
| 1 — Fundação | 001 → 002 → 003 → 004 → 005 | App sem bloqueio; arquitetura, segurança, design, perfil e preferências prontos para rotina |
| 2 — Núcleo | 006 → 007 → 008 → 009 → 010 → 014 → 011 → 012 → 013 | Ciclo planejar/executar/compreender/ajustar, timer e uso opcional, assessor controlado |
| 3 — Feedback e validação inicial | 029 | Feedback interno disponível para aprender durante o beta; review público não ativado por nota |
| 4 — Superapp integrado | 015 → 016 → 017 → 018 → 019 → 020 → 021 → 022 → 023 → 024 | Saúde, compras, evolução e proatividade integradas; gates de conteúdo e IA |
| 5 — Comercial e publicação | 025 → 026 | Oferta validada, compra e quota, beta integrado, documentação legal vigente e release aprovado |
| 6 — Pós-lançamento | 027 → 028 → 030 → 031 (reavaliar necessidade e ordem) | Evoluções mediante dados e aprovação, não compromisso de lançamento |

Antecipar F014 em relação à IA: foco funciona manualmente e permite testar valor sem depender de fornecedor. Antecipar F029 após o núcleo para coletar feedback interno no beta; fluxo público nativo permanece independente, apenas em condições elegíveis verificadas. Não ativar solicitações de review real em testes automatizados. F026 encerra a versão-alvo, apesar da numeração posterior de F029. A ordem é recomendada e pode ser ajustada sem quebrar dependências. Tamanhos de F005, F016 e F023 revistos de M para G pelo escopo transversal adicional; confirmar esforço após specs.

## Entregas transversais (não criar features extras)

| Tema | Início | Evolução e verificação |
|---|---|---|
| Analytics e métricas | F002 define instrumentação mínima; F005 onboarding; F006 primeiro plano | F009 ativação e ações significativas, F010 cobertura, F012 propostas, F023 evolução pessoal, F025 conversão e custo, F029 feedback. Dados pessoais de evolução não são enviados ao analytics; inventário e autorização antes da coleta externa. |
| Notificações | F002 define abstração; F005 preferências/opt-in; F006 agendamento local | F007/008 lembretes, F014 fim de foco, F021 saúde, F024 proatividade e FCM somente se necessário. Agendamentos canceláveis, fuso, quiet hours e limites testados. |
| Governança de dados | F003 inventário, consentimentos, autorização, exclusão | F005 interface de direitos; cada feature registra campos/finalidade/base validada/retenção/destinatários antes de coleta; F010 uso; F011/F022 IA/saúde; F025 billing; F026 textos legais/Data Safety. |
| Testes e qualidade | F001 regressão nativa; F002 runners/contratos; F003 emuladores e matriz de autorização | Domínio, integração, UI, aparelho e IA conforme risco em cada spec. F026 regressão integral e jornadas E2E; nenhum check não executado equivale a aprovado. |
| Saúde e ciência | F016 curadoria/licenças; F017 parâmetros e revisão profissional | F019 alimentos/restrições, F021 hidratação/sono, F022 avaliação de escopo profissional/jurídico e testes de segurança. Sem conteúdo não aprovado ou personalização livre de IA; se gate falhar, bloquear capacidade, resolver pendência ou obter decisão explícita de escopo. |
| Assinatura e IA | F011 medição/reservas e limite técnico de custo | F012 UX de quota, F024 limites de proatividade, F025 oferta/entitlement verificados, F026 preço e termos efetivos. Valores e franquias são hipóteses até aprovação. |
| Design e acessibilidade | F004 tokens/componentes e navegação | Protótipo e estados específicos em cada spec de tela; testar fonte ampliada, toque, contraste, leitor de tela, teclado e dados ausentes. |

## Marcos de validação e gates

### M1 — Fundação validada (001–005)
- Manifest e aparelho sem fluxo legado de bloqueio/interceptação, com uso opcional preservado; nenhuma afirmação de resolução de alerta bancário sem evidência.
- API e ambiente de teste, regras/isolamento por UID, exclusão reautenticada e preferências de consentimento verificadas. Dados fictícios, sem reset de produção.
- Componentes e cinco destinos navegáveis, login/perfil/onboarding básico e alternativa sem permissões opcionais. Primeiro plano definitivo é entregue em F006.
- Evidências: testes de fundação, autorização cruzada, manifest, protótipo/aparelho e revisão.

### M2 — Validação interna do núcleo (006–014)
- Executar jornada completa: criar plano → concluir atividade uma vez → consultar progresso básico → ajustar com proposta confirmada; uso digital opcional e cobertura explícita; timer independente.
- Lembretes locais respeitam preferências e mudanças de agenda; desativação e fuso testados. Dados indisponíveis não viram zero.
- IA com autorização, reserva de quota, limites de ferramentas, avaliações de segurança/custo, aprovação explícita e recuperação de erro; fornecedor e tratamento de dados verificados antes de dados reais.
- Eventos de onboarding, primeiro plano, ativação e propostas medidos conforme autorização, sem dados sensíveis no analytics.
- Evidências: jornadas integradas, testes de risco e métricas iniciais com amostra e cobertura. Não prometer eficácia.

### M3 — Beta fechado do núcleo (M2 + 029)
- Participantes elegíveis, ambiente/distribuição de teste, consentimentos e documentos adequados ao comportamento real antes de coleta com pessoas reais. Nenhum texto legal legado usado para justificar nova coleta.
- Feedback interno 1–5 independente da avaliação pública; coletar dificuldades e hipóteses de valor, sem selecionar review por nota.
- Monitorar ativação, adesão, D7/D30 apenas quando coortes amadurecem, custo IA e erros. Metas em analytics.md são experimentais, não resultados nem garantia.
- Registrar problemas bloqueantes e ajustar próximas specs; não exigir saúde completa para este marco.

### M4 — Superapp integrado (015–024 e M3)
- Treino → rotina → sessão → histórico; refeição → prévia de compras → lista; hidratação/sono manuais e lembretes; evolução por domínio com fórmulas/cobertura; assessor e replanejamento sem alteração silenciosa.
- Catálogos/fontes/licenças e protocolos aprovados, revisão profissional e avaliação jurídica aplicável antes de liberar personalização de saúde. Restrições e segurança testadas com dados sintéticos. Se revisão não estiver disponível, capacidade personalizada permanece bloqueada; a versão pública completa não é presumida aprovada.
- Testar sincronização, conflitos, deduplicação, revogação, notificações e exclusão nos novos domínios. Revisar custo e qualidade antes da oferta comercial.
- Evidências: E2E das jornadas, avaliações IA, inventário atualizado, revisão de conteúdo e métricas do beta.

### M5 — Beta integrado e publicação oficial (025–026 + todas as features alvo)
- Definir e aprovar oferta, preço, franquia e limites com custo medido; validar compra de teste, entitlement server-side, cancelamento/restauração, expiração, upgrade/downgrade e acesso aos dados.
- Executar beta integrado com escopo autorizado, regressão de mobile/API/rules, UX/acessibilidade, segurança IA e conteúdo de saúde. Na feature 026, validar em aparelho físico os cenários pendentes de todas as features da 2.0 que exigem Android real, ao final da implementação. Resolver bloqueantes e registrar evidências por commit antes da publicação.
- Concluir revisão jurídica/técnica das minutas V2 conforme código real, controlador, fornecedores, retenção, consentimentos, exclusão no app/web, Data Safety e políticas vigentes. Substituir e publicar documentos legais somente com autorização, preservando URLs atuais. Conferir permissões Android e assinatura release correta.
- Verificar ambiente e rollback, aprovação explícita de Lucas para publicação. Nenhuma promessa de data. Se faltar gate, não publicar como versão completa; alternativa de escopo exige aprovação explícita e atualização de PRD/roadmap.

### M6 — Evolução pós-lançamento
Reavaliar Health Connect, importação/voz, painel e classificação de feedback com base em demanda, segurança e custo. Score global não punitivo continua hipótese fora da fila, sem compromisso. Não construir painel/admin ou novos serviços sem volume que justifique.

## Decisões ainda abertas

| Decisão | Fechar antes de | Referência |
|---|---|---|
| ADRs de fundação, stack e monorepo | F002 | [ADRs](adr/), [arquitetura](architecture.md) |
| Controlador, bases legais, consentimentos e retenção aplicáveis | F003/F005 e antes de cada nova coleta | [governança](architecture/data-governance.md) |
| Fórmulas finais, eventos e janelas | F005/F006; consolidar F023 | [analytics](product/analytics.md) |
| Frequência, antecedência, quiet hours e estratégia de dispositivos | F005/F006; proatividade F024 | [notificações](product/notifications.md) |
| Provedor/modelo IA, tratamento de dados, custo e avaliação | F011 antes de contexto real | [assessor](architecture/assistant.md) |
| Curadoria, licenças, parâmetros de saúde e revisão profissional/jurídica | F016/F017/F019/F021/F022, antes de liberar capacidade correspondente | [saúde](product/health-content.md), [ciência](product/scientific-foundation.md) |
| Preço, benefícios, quotas e integração de billing | F025 (limites técnicos de IA desde F011) | [planos](product/plans-and-features.md), [monetização](product/monetization.md) |
| Elegibilidade neutra e frequência de feedback/review | F029 | [feedback](product/feedback-review.md) |
| Textos legais definitivos e publicação | F026; avisos adequados antes de qualquer beta real | [minutas](legal-drafts/README.md) |

## Referências complementares
[Identidade de marca](design/brand-identity.md), [protótipos](design/prototipos/README.md), [estratégia de marketing](marketing/strategy.md) e [pendências](pendencias.md). Marketing de pré-lançamento pode ocorrer em paralelo apenas como atividade editorial/validação, sem anunciar recurso inexistente, benefício clínico ou data não aprovada. O roadmap não é uma lista de features implementadas.
