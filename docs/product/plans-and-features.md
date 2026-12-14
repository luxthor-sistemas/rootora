# Rootora 2.0 — Planos, benefícios e franquias

**Estado:** proposta comercial para aprovação, 2026-12-14. Complementa [monetização](monetization.md), [PRD](../product-overview.md), [especificação funcional](functional-specification.md) e ADR-0011. Nenhum preço, SKU, benefício, quota ou pagamento foi configurado. Escopo funcional da primeira versão pública permanece o do roadmap, independentemente da divisão comercial.

## 1. Estratégia

Freemium: gratuito entrega o ciclo completo de organização manual e permite experimentar o assessor. Premium vende conveniência, personalização assistida e análises integradas de valor comprovado, não acesso aos próprios registros. Evitar assinatura que transforma áreas inteiras em telas vazias, múltiplos níveis ou cobrança por módulo antes de validar demanda. Não usar anúncios comportamentais de saúde, paywall em exclusão/privacidade ou avaliação pública incentivada. Uma oferta premium mensal e anual com os mesmos benefícios, mudando apenas período de cobrança.

| Plano | Preço de teste sugerido | Proposta |
|---|---:|---|
| Gratuito | R$ 0 | superapp manual útil, relatórios básicos e experiência limitada de IA |
| Premium mensal | R$ 24,90/mês | assessor ampliado, planejamento assistido e insights avançados |
| Premium anual | R$ 199,90/ano | mesmos benefícios do mensal; equivalente a R$ 16,66/mês |

Economia anual simulada: 12 x R$24,90 = R$298,80; diferença R$98,90 (~33,1%) ante doze mensalidades pelo preço de teste. Exibir valor total e periodicidade, não apenas equivalente mensal. Nenhum teste grátis, desconto introdutório, pacote extra ou preço definitivo aprovado; avaliar após beta e custo real. Não presumir taxa da loja, tributação ou preços atuais de fornecedores.

## 2. Matriz de funcionalidades (proposta)

“Manual” inclui criar, editar, executar e consultar os próprios dados conforme specs; não é modo de leitura reduzido. IA disponível somente para capacidades implementadas, validadas e autorizadas. Limites técnicos de segurança/rate limit são distintos de restrições comerciais.

| Área | Gratuito | Premium |
|---|---|---|
| Conta, perfil, consentimentos, exportação/exclusão | integral conforme disponibilidade do produto | igual |
| Hoje e rotina diária/semanal | planejamento manual, recorrência e execução | igual + planejamento/reorganização assistida dentro da franquia |
| Hábitos e tarefas | registro, metas e histórico | igual + sugestões contextuais |
| Foco / Estou procrastinando | timer e alternativas manuais | igual + sugestões contextualizadas pela IA |
| Bem-estar digital | coleta opcional, totais observáveis e relatórios básicos | igual + análise contextual e propostas assistidas |
| Treino | catálogo aprovado, plano manual, sessões e histórico | igual + planos/revisões assistidos quando validados |
| Alimentação | refeições manuais, registros e opções de catálogo aprovado | igual + sugestões assistidas e substituições validadas |
| Compras | listas manuais e derivação determinística de refeições | igual + proposta assistida de organização/ajustes |
| Hidratação e sono | metas voluntárias, registros, lembretes básicos e histórico | igual + insights contextuais autorizados |
| Evolução | dados pessoais, totais e tendências básicas por período | igual + comparações integradas e sugestões avançadas |
| Lembretes | lembretes configurados manualmente | igual + proatividade opcional avançada, dentro dos limites |
| Assessor | franquia experimental de 5 interações/mês | franquia experimental de 60 interações/mês |
| Feedback e suporte | pesquisa interna e suporte básico | igual |
| Avaliação pública nativa | elegibilidade neutra, independente de plano e nota interna | igual |
| Health Connect, voz, importação e painel administrativo | não fazem parte da oferta inicial; avaliar após implementação | idem |

Não limitar artificialmente quantidade de hábitos, tarefas, treinos, refeições ou listas nesta proposta; limites técnicos razoáveis e proteção contra abuso permanecem aplicáveis a ambos. Não bloquear acesso/exportação ao histórico por downgrade, nem transformar lembretes solicitados manualmente em premium. Diferença inicial concentra-se em IA e insights de valor, reduzindo complexidade de paywall e suporte.

## 3. Unidade e franquia de IA

Proposta: uma interação de produto = solicitação do usuário ao assessor que resulta em resposta utilizável ou proposta válida, incluindo chamadas internas e ferramentas dentro do mesmo processamento. Exibir saldo compreensível antes de enviar, sem expor tokens como única unidade comercial. Regeneração solicitada e nova pergunta contam como nova interação; editar/recusar/aprovar proposta existente não consome outra interação se não exigir nova geração. Retry técnico com a mesma chave não duplica cobrança. Erro/timeout sem resultado utilizável não desconta franquia comercial, mas custo real é contabilizado operacionalmente. Sem promessa de interações ilimitadas.

Quotas iniciais de teste 5 gratuitas e 60 premium por mês, não cumulativas. Proposta de janela: mês civil UTC para todos os planos, com data de renovação mostrada no fuso local; não confundir com ciclo de faturamento do Google Play. Upgrade libera teto premium na janela corrente descontando interações já usadas; downgrade ao perder entitlement aplica teto gratuito sem apagar consumo ou dados. Se uso já exceder teto gratuito, novas solicitações aguardam próxima janela; funções manuais continuam. Reinstalação/troca de dispositivo não reinicia quota. Regras de prorrata, transição e exibição dependem de validação na F025.

Cada interação tem teto interno de tokens/chamadas/ferramentas/tempo, concorrência, limites diários e orçamento global. Fixar valores após avaliação de modelos/custo; não tornar resultado inseguro para economizar. Proatividade não solicitada não deve gastar silenciosamente a franquia do usuário: regra determinística para detectar oportunidade, push genérico e geração IA ao aceitar iniciar interação, com custo/limite informado. Se geração autônoma futura existir, orçamento separado e opt-in explícito.

Reserva atômica no servidor antes de chamar provedor, por UID e janela, com idempotencyKey; reconciliar uso comercial e custo real separadamente, liberar reserva em falha conforme política, expirar reservas órfãs sem duplicar execução. Nunca confiar em contador do cliente. Quando limite acabar, informar próxima janela e alternativas manuais; upgrade opcional sem coerção.

## 4. Entitlement e estados da assinatura

Google Play Billing para oferta Android conforme [monetização](monetization.md), sujeita à verificação de políticas e escolha de biblioteca na F025. Servidor verifica compra, vínculo à conta, validade, estado, expiração e reconciliação de eventos. SKU/offer IDs, versão da API, biblioteca, acknowledgement e estratégia de testes ficam na spec. Não conceder acesso só por resposta local.

| Estado lógico | Comportamento de produto |
|---|---|
| Gratuito / sem direito ativo | funcionalidades gratuitas |
| Compra pendente | manter direito anterior; mostrar pendência e opção de verificar |
| Premium ativo verificado | benefícios premium até validade verificada |
| Cancelamento com período ainda válido | manter acesso durante período confirmado; informar renovação desativada |
| Grace / hold / indisponibilidade | aplicar estado e direitos verificados conforme regras da loja; não presumir que todos concedem acesso |
| Expirado / revogado | voltar ao gratuito; preservar dados e permitir gestão/restauração |
| Sem rede / verificação impossível | cache limitado de último direito válido apenas conforme política de expiração aprovada; nenhuma nova autorização premium ou compra confirmada sem servidor |

Restauração: revalidar compra e associação de UID; tratar conflito de conta sem transferir automaticamente; suporte com evidência mínima. Webhooks fora de ordem/duplicados reconciliam estado atual e não multiplicam quota. Cancelar assinatura e excluir conta são processos distintos. Sem bloquear direitos de privacidade, acesso aos próprios registros ou segurança em função do plano.

## 5. Experiência e comunicação

Paywall contextual quando ação premium solicitada ou usuário abre plano, com comparação objetiva, benefícios efetivamente disponíveis, preço total, periodicidade, renovação/cancelamento e botão de fechar. Nenhuma falsa escassez, cronômetro ou oferta inventada. Evitar paywall obrigatório no onboarding; primeiro entregar valor manual. Não usar sintomas, alergias, insatisfação corporal ou nota interna para direcionar compra. Sem avaliação pública condicionada à assinatura.

No limite da IA: mostrar saldo/renovação e oferecer ação manual útil. No downgrade: manter planos/sessões já gerados, edição manual e histórico; desativar somente novas operações premium e proatividade correspondente. Não apagar dados nem esconder exportação. Falha de cobrança ou compra pendente não altera atividade registrada.

## 6. Economia e validação

Cenário ilustrativo existente: 10.000 MAU, 5% pagantes (500), 9.500 gratuitos, uso integral das franquias -> 9.500 x 5 + 500 x 60 = 77.500 interações/mês. Receita bruta hipotética se todos pagantes forem mensais = R$12.450; taxa de loja de 15% apenas para simulação -> R$10.582,50 antes de impostos, suporte, infra e IA. Não é previsão e não reflete mix anual ou consumo real.

Medir custo médio/p95 por interação, chamadas/tokens por ação, uso de franquia, conversão, retenção, cancelamentos, receita líquida e margem de contribuição; usar métricas de [analytics.md](analytics.md). Cenários de estresse: conversão baixa, usuários gratuitos consumindo toda quota, usuários premium intensivos, falhas/retries com custo e reajuste de provedor. Teto financeiro real não é alerta de orçamento; combinar cap por aplicação e usuário, limites do provedor e operação. Definir margem mínima e reserva após dados de beta, sem prometer sustentabilidade pela simulação.

## 7. Decisões e gates

Pendentes de aprovação: preço, divisão comercial, definição exata de insights avançados, limites de IA, janela e transições, modelo/provedor, biblioteca Play Billing, política de cache, descontos e oferta. F011 define medição/reservas; F025 implementa produtos e valida direitos, reconciliação, restauração, quotas e UI; F026 verifica políticas vigentes, textos legais, dados e teste de compra. Testar concorrência, upgrade/downgrade, troca de conta, expiração, offline, falha de provedor e acesso ao histórico. Sem lançar premium antes de medir custo e comprovar valor; não reescrever PRD ou restringir módulos sem decisão do responsável.
