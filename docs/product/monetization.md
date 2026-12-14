# Monetização — hipóteses

Freemium; núcleo útil gratuitamente, premium com assessor mais amplo e análises/planejamentos avançados. Não impedir acesso/exclusão dos próprios dados por falta de assinatura. Proposta a testar R$24,90/mês ou R$199,90/ano (equivalente R$16,66/mês), sem preço final. Não prometer IA ilimitada. Avaliar conversão, retenção, receita líquida após taxa da loja/impostos, custo marginal e suporte.

## Billing
Android primeiro, Google Play Billing para bens digitais sujeitos às regras aplicáveis. Biblioteca e versão após pesquisa técnica/política da F025. Backend verifica compra junto ao Google, associa entitlement ao UID, idempotência e reconciliação de notificações/eventos; não confiar no booleano premium local. Restaurar compra, tratar pending, active, grace, expired, revoked e cancelamento conforme estado real da loja. Exibir condições, preço e gerenciamento/cancelamento. Sem cobrança até aprovação comercial. iOS futuro exige análise própria.

## Economia unitária
Orçamento anterior de referência (não cotação): 10.000 MAU, 4.000 DAU, 5% conversão, 5 interações gratuitas e 60 pagas/mês → 77.500 interações; R$275 infra central estimada. A R$24,90 e taxa hipotética 15%: receita bruta R$12.450, após taxa simulada R$10.582,50; IA variável por tokens/calls, não assumir custo fixo. Exclui impostos, marketing, suporte e trabalho. Custo real por ação e usuário medido em beta; margem contribuição = receita líquida - custos variáveis. Reserva de R$1.500 total/mês para este cenário é hipótese, não limite garantido.

Quotas sugeridas de teste, não regras aprovadas: 5 interações/mês grátis, 60 premium. Interação pode gerar múltiplas chamadas; definir unidades e limites de tokens/calls, caps diários e globais, UX quando quota acaba, proteção de usuários sem IA. Revisar preço e franquias com resultados de avaliação de modelos; nenhum provider selecionado.

## Oferta comercial e fronteira de valor

A matriz canônica de benefícios, ciclo e quotas é [plans-and-features.md](plans-and-features.md). Proposta: módulos manuais de rotina, hábitos, tarefas, foco, uso digital opcional, treino, refeições, compras, hidratação, sono e evolução básica disponíveis sem pagamento. Premium amplia IA, planejamento assistido e insights integrados; não bloqueia histórico, edição manual, exportação ou exclusão. Mensal/anual com mesmos benefícios. Hipóteses R$24,90/mês, R$199,90/ano; economia anual de R$98,90 (33,1%) ante 12 mensalidades, não oferta publicada. Sem teste grátis, anúncios ou compra de créditos aprovados.

Franquias propostas: 5 interações gratuitas e 60 premium por mês civil UTC, não cumulativas. Uma solicitação com resultado utilizável conta uma interação; retries técnicos idempotentes e falhas sem resultado não descontam a franquia comercial, mas custo real é medido. Reserva atômica, limites técnicos internos, orçamento global e reconciliar consumo real. Proatividade não gasta saldo sem escolha. Upgrade aplica teto novo menos uso corrente; downgrade preserva dados e aplica teto gratuito. Ver regras detalhadas no documento canônico.

## Sensibilidade financeira (simulação, não previsão)
Premissas: 10 mil MAU, todos pagantes mensais, taxa hipotética 15%, todos usam franquia integral, sem tributos/suporte. Custo IA unitário ilustrativo R$0,01; infraestrutura R$275 fixada apenas para comparação.
| Conversão | Pagantes | Interações | Receita após taxa | IA + infra | Saldo antes dos demais custos |
|---:|---:|---:|---:|---:|---:|
| 1% | 100 | 55.500 | R$2.116,50 | R$830 | R$1.286,50 |
| 3% | 300 | 66.500 | R$6.349,50 | R$940 | R$5.409,50 |
| 5% | 500 | 77.500 | R$10.582,50 | R$1.050 | R$9.532,50 |
Se custo unitário subir a R$0,05, IA no cenário 1% custa R$2.775 antes de infra e excede receita líquida simulada. O risco central é subsidiar gratuitos sem conversão suficiente; não prometer IA ilimitada. Custo unitário acima é parâmetro de sensibilidade, não preço de fornecedor. Mix anual reduz receita mensal equivalente e altera fluxo de caixa; separar reconhecimento mensal de recebimento antecipado.

## Estratégia de validação e lançamento
Beta: medir custo por interação, qualidade, frequência, abandono e disposição a pagar; comparar uso manual e assistido. Validar benefício premium antes de paywall, mostrar preço total/renovação/cancelamento. Sem oferta coercitiva ou segmentação por saúde. Avaliar conversão e margem com dados de [analytics.md](analytics.md), inclusive mix mensal/anual, tributos, suporte, retenção e reembolsos. F025 verifica políticas vigentes, biblioteca/SDK, produtos, restauração, eventos e estados; F026 revisão comercial/legal e teste real em ambiente de teste. Preços, franquias, margem mínima e fornecedor continuam pendentes de aprovação, sem cobrança configurada.
