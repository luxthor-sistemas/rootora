# Rootora 2.0 — visão do produto (PRD)

- Responsável: Lucas Diogo / Luxthor
- Data: 2026-12-14
- Status: especificação macro consolidada do superapp; não representa funcionalidades já implementadas. Hipóteses e decisões pendentes são identificadas abaixo.
- Tipo: aplicativo mobile B2C, Android primeiro, pt-BR.
- Contexto: reconstrução sem usuários ativos; a versão 1.x foi preservada na branch archive/rootora-1.0. Sem obrigação de migrar usuários ativos; nenhuma autorização para apagar dados reais.

## Problema e propósito
Pessoas com rotinas intensas alternam entre apps de tarefas, exercícios, alimentação e controle de celular, sem uma visão integrada do tempo. O Rootora ajuda a transformar intenção em ações viáveis e a ajustar o dia sem cobrança por perfeição.

**Rootora — Cultive uma vida melhor.** Posicionamento proposto: assessor pessoal inteligente de rotina e bem-estar. Menos distrações, mais tempo para o que importa. A marca não promete cura, perda de peso, produtividade extrema ou resultados garantidos.

## Público e hipótese de valor
Adultos de 25–45 anos que trabalham, querem hábitos saudáveis e têm dificuldades de consistência. Segmento inicial a validar: profissionais com agenda cheia e desejo de conciliar saúde e vida pessoal. Jornada de descoberta: reconhecer uma dificuldade → experimentar planejamento integrado → perceber valor → manter uso → eventualmente assinar. A faixa etária é hipótese de marketing; o lançamento deve limitar o público a adultos até avaliação específica de proteção de menores.

## Ciclo central
1. Planejar a semana e o dia considerando disponibilidade, prioridades e descanso.
2. Executar atividades, concluir, pular ou reagendar; registrar o que aconteceu.
3. Entender hábitos e tempo de tela com dados observados e limitações explícitas.
4. Ajustar a próxima rotina com sugestões do assessor, sempre sob controle do usuário.
Uma atividade realizada gera um registro de execução, não pontos duplicados em módulos diferentes.

## Capacidades do produto
| Domínio | Valor entregue | Entrega |
|---|---|---|
| Perfil e onboarding | Objetivos, horários, preferências e consentimentos graduais | núcleo |
| Rotina | Agenda diária/semanal, recorrência, prioridades, descanso e reagendamento | núcleo |
| Hábitos e tarefas | Metas, pequenas ações, conclusão e progresso | núcleo |
| Hoje | Próximas ações e panorama do dia, sem sobrecarregar | núcleo |
| Bem-estar digital | Coleta opcional de uso Android, totais/categorias/horários observáveis e tendências; sem bloqueio | núcleo |
| Foco | Temporizador independente, pausa e opção Estou procrastinando; ações alternativas | núcleo |
| Assessor IA | Conversa contextual, análise da rotina/tempo de tela, propostas de ajustes e execução aprovada | núcleo |
| Treinos | Planejar exercícios conforme objetivos, equipamento, experiência e disponibilidade; registrar sessões | expansão |
| Alimentação | Planejamento educativo, refeições, substituições e lista de compras; não prescrição clínica | expansão |
| Compras | Lista manual ou derivada de refeições, itens e quantidades editáveis | expansão |
| Hidratação e sono | Registro voluntário, preferências, lembretes e tendências | expansão |
| Evolução | Resumos de adesão e comparação temporal, cobertura dos dados e recomeço | núcleo/expansão |
| Feedback | Solicitação automática de avaliação pública nativa e pesquisa interna independente | comercial |
| Assinaturas | Plano gratuito útil, premium com orçamento de IA e entitlements verificados | comercial |

O agente integra os domínios; não será uma coleção de chats independentes. **Superapp** significa uma experiência única de rotina e bem-estar, não um conjunto de aplicativos desconectados. Rotina é a visão temporal comum; cada domínio conserva seus dados próprios. A primeira versão pública completa tem como escopo-alvo todas as capacidades acima, inclusive treino, alimentação, compras, hidratação e sono. Núcleo e expansão descrevem ordem de construção, não exclusão do escopo final. Um beta fechado mais enxuto pode validar o ciclo central antes da expansão. Escopo final e data dependem de aprovação e qualidade; não há compromisso de lançamento.
 
Detalhamento por módulo, jornadas integradas, limites e decisões abertas: [especificação funcional](product/functional-specification.md). A [matriz de telas e jornadas](design/screen-map.md) orienta os protótipos de cada funcionalidade.

## Fora de escopo
**Decisão do responsável em 2026-12-14.** A Rootora 2.0 retira o streak da 1.x, incluindo o contador de dias consecutivos, a proteção semanal, a redução e a zeragem da sequência e as celebrações por marcos de sequência. A conclusão de pelo menos uma tarefa essencial continua contando como dia cumprido. A Evolução mostra o histórico e os dias ativos acumulados, inclusive após uma pausa.

Bloqueio de aplicativos, serviço de acessibilidade para interceptação, sobreposição forçada, vigilância de conteúdo ou de terceiros, gestão financeira, rede social, marketplace, gestão de projetos empresariais, diagnóstico/tratamento médico, dietas terapêuticas. Não usar ausência de eventos como prova de sono ou rotular automaticamente qualquer uso de celular como procrastinação. Health Connect, voz, importações e score global são hipóteses posteriores; não entram no núcleo.

## Experiência e diferenciação
Hoje, Rotina, Assessor, Minha vida e Evolução são navegação proposta (validar protótipo). A primeira sessão deve entregar uma rotina simples sem exigir todas as permissões. O app deve ser útil sem IA, sem monitoramento e com conectividade intermitente nos fluxos suportados. Nunca forçar compartilhamento de saúde/uso para liberar funções não relacionadas.

## Modelo comercial
Freemium; hipóteses R$ 24,90/mês e R$ 199,90/ano, sem promessa de IA ilimitada. Valores e quotas dependem de pesquisa e custo real; ver [monetização](product/monetization.md). Sem anúncios comportamentais de saúde como modelo inicial.

## Métricas e validação
Metas experimentais: onboarding concluído >=75% dos iniciados; D7 >=35% e D30 >=20% das coortes ativadas; aceitação de sugestões >=30% das propostas apresentadas; conversão premium inicial >=3% dos elegíveis. Acompanhar tempo até primeiro plano, adesão por atividade, recomeços, custo por usuário/ação e erros. Definir denominadores, eventos e janelas nas specs; exclusão de dados/opt-out não vira falha de usuário. Não otimizar tempo dentro do app como meta principal.

## Restrições e governança
LGPD, segurança por UID, transparência de IA e permissões Android; Android primeiro com identidade existente com.luxthorapps.rootora. Preservar a identidade do aplicativo e a versão 1.x em archive/rootora-1.0; não alterar produção até aprovação do release. O código atual pode ser reaproveitado seletivamente, mas não condiciona o novo produto. Uma feature por vez, backend antes da tela; decisões em ADR e critérios testáveis em specs. A arquitetura, regras transversais, design e roadmap são documentos complementares, não cópias do PRD.
