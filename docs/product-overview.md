# PRD — Rootora 2.0

- **Tipo:** aplicativo mobile Android, B2C, por assinatura.
- **Versão deste documento:** 2.0 · atualizado em 2026-12-14.
- **Estado:** proposta de evolução consolidada a pedido do responsável; aprovação granular e implementação por feature ainda pendentes. Não descreve funcionalidades já publicadas quando indicadas como novas.
- **Referência vigente:** [spec original](projeto/spec.md), [regras de negócio](projeto/regras-de-negocio.md), [schema](projeto/schema.md). A especificação aprovada de cada feature prevalece sobre ideias deste PRD. Atualizar os documentos vigentes no mesmo commit da implementação.

## Problema e proposta de valor

Pessoas recorrem automaticamente ao celular para aliviar tédio, desconforto ou resistência a uma tarefa. A rolagem pode deslocar sono, atenção e atividades importantes. O Rootora 2.0 combina consulta ao tempo de uso, pequenas ações, educação fundamentada na ciência e substituição de hábitos. Não é tratamento de dependência, diagnóstico ou medidor de dopamina.

**Missão:** ajudar pessoas a recuperar o controle da atenção, enfrentar a procrastinação e trocar comportamentos automáticos por hábitos mais saudáveis, com autonomia e evidências científicas.

**Posicionamento:** menos estímulos, mais vida. O sucesso é viver melhor fora do app, não maximizar tempo dentro dele.

## Personas

- Adulto que trabalha ou estuda e usa redes sociais quando uma tarefa parece difícil; quer voltar ao trabalho em poucos minutos.
- Adulto que abre o celular por hábito, tédio ou à noite; quer controlar as distrações e recuperar tempo para descanso, movimento e relações.
- Adulto interessado em entender os próprios hábitos, sem linguagem clínica, culpa ou promessas milagrosas.

Público inicial 18+, Android, português do Brasil. Não presumir transtornos, dependência, diagnóstico ou causa individual.

## Pilares e ciclo

| Pilar | Valor |
|---|---|
| Conscientizar | Entender recompensa, atenção, regulação emocional e hábitos em lições curtas. |
| Escolher | Ajudar a pessoa a notar gatilhos e escolher uma próxima ação por iniciativa própria. |
| Substituir | Facilitar atividades fora da tela e passos pequenos de tarefas. |
| Evoluir | Observar comportamentos reais, ajustar estratégias, retornar sem vergonha. |

Perceber um gatilho ou consultar o tempo de uso → escolher uma tarefa ou atividade → refletir sobre o resultado, se fizer sentido.

## Escopo da versão 2.0

**Decisão do responsável em 2026-12-14.** A interação do Rootora 2.0 com outros apps fica limitada à consulta ao tempo de uso com o acesso de uso do Android. Saem o bloqueio permanente e temporário, a interceptação e a solicitação do Serviço de Acessibilidade. As demais funções do Rootora continuam definidas pelo escopo abaixo.

**Decisão do responsável em 2026-12-14.** A 2.0 retira o streak, incluindo contador de dias consecutivos, proteção semanal, redução, zeragem e celebrações por marcos da sequência. A conclusão de pelo menos uma tarefa essencial continua contando como dia cumprido. O histórico e os dias ativos acumulados registram o progresso, mesmo após uma pausa.

### Inclui

| Capacidade | Hoje | Alvo 2.0 |
|---|---|---|
| Hoje | Tarefas essenciais, recorrentes, contador de sequência, cooldown | Próxima ação prioritária, tarefas e foco. Reconhecer a conclusão de uma essencial no dia |
| Momento de foco e Estou travado | Fluxos existentes, com bloqueio temporário durante o foco quando habilitado | Acesso fácil ao cronômetro, à ajuda para começar e à conclusão explícita da tarefa |
| Hábitos | Sugestões fixas no AddTaskForm, recorrência | Catálogo curado por contexto e duração, plano opcional se–então, conclusão explicitamente registrada |
| Aprender | Não há biblioteca científica na UI | Lições finitas, leitura breve, referências, limitações e revisão editorial |
| Evolução | Histórico, desafios, uso de redes e reflexão semanal | Histórico, dias ativos acumulados, dias com essencial concluída no período e consulta ao tempo de uso. Exibir origem, período e ausência de dados |
| Retomada | Proteção e retorno após quebra da sequência | Ao voltar de uma pausa, facilitar a escolha de um próximo passo e manter visível o progresso acumulado |
| Perfil | Aba principal | Configurações acessíveis pelo cabeçalho; preservar conta, porquê, lembretes, tutorial e direitos de privacidade |
| Onboarding | Fluxo de ativação existente | Explicar os quatro pilares e oferecer primeira ação. Acesso de uso opcional para consultar os indicadores |

### Jornadas desejadas

1. Abrir Hoje → escolher uma tarefa pendente → iniciar Momento de foco → parar ou registrar conclusão explicitamente.
2. Abrir Evolução → consultar o tempo de uso por período ou autorizar o acesso de uso no Android se quiser habilitar a consulta.
3. Abrir Hábitos → selecionar contexto/duração → escolher atividade → sair da tela para realizá-la → marcar feita opcionalmente.
4. Abrir Aprender → escolher tema → ler conteúdo curto com fonte e limitações → experimentar uma ação ou fechar.
5. Revisar Evolução → comparar períodos com dados disponíveis → ajustar plano; não penalizar recaídas.

### Não inclui

- IA gerando aconselhamento ou artigos científicos; feed infinito, rede social, ranking, XP, moedas, recompensas aleatórias.
- Detox/reset de dopamina, pontuação cerebral, diagnóstico, testes de saúde mental ou promessa de cura.
- Bloqueio e interceptação de apps, incluindo pausas obrigatórias, sessões de liberação, cooldown, saldo, acesso rápido/emergência e janelas de bloqueio.
- Streak diário, proteção contra perda de sequência e lembretes para preservá-la.
- Novo backend, microsserviços, wearables, iOS, multi-tema, integração com calendário ou conteúdo religioso nesta fase.
- CMS administrativo, recomendações algorítmicas e programas guiados de 7/14/30 dias antes de validar o núcleo.
- Implementação de assinatura como dependência técnica do redesign: frente própria, sujeita a aprovação comercial e jurídica.

## Modelo de cobrança

Manter como intenção vigente assinatura integral do app e oferta inicial de 7 dias, descritas na spec original, sem definir preço nesta entrega. Validar disposição a pagar, custos de loja, Firebase, suporte e conversão antes da publicação paga. Não migrar Firebase para Blaze nem ativar cobrança por este PRD. Compra, restauração, cancelamento e autorização de acesso exigem feature crítica própria. Acesso a dados da conta, exclusão e saídas de segurança não devem depender de um paywall.

## Métricas de sucesso

- **Principal proposta:** variação do tempo diário médio em apps-alvo, comparando janelas equivalentes de 7 dias com cobertura suficiente de dados. Usar baseline anterior quando disponível; definir cobertura mínima na spec antes de publicar.
- Atividades marcadas como realizadas pelo usuário; não inferir execução a partir de toque ou tempo decorrido.
- Sessões de foco iniciadas/concluídas conforme eventos reais, dias ativos acumulados e tarefas essenciais concluídas.
- Retomada após pausa, medida pela conclusão de uma tarefa essencial depois que a pessoa volta. A spec define o intervalo de pausa e a janela da medição.
- Retenção D7 (métrica histórica) como diagnóstico secundário, não meta de tempo no Rootora.
- Guardrails: cobertura das medições, acessibilidade, estabilidade, privacidade e feedback qualitativo sobre autonomia.

Sem metas numéricas inventadas. Medir baseline e amostra do teste fechado antes de fixar metas; não atribuir causalidade a comparação antes/depois. Sem acesso de uso, mostrar indisponibilidade, nunca zero presumido.

## Restrições e requisitos transversais

- Stack existente, modo offline para conteúdo estático, nenhuma nova permissão sem decisão.
- LGPD, minimização de dados, isolamento por UID, exclusão da conta e revisão legal quando novos dados forem coletados; sem texto pessoal no Analytics/Crashlytics.
- TalkBack, fonte ampliada, contraste WCAG AA, alvos de toque 48 dp, redução de movimento.
- Biblioteca científica com autoria, publicação, DOI/URL, população, evidência e limitações; revisão profissional antes de publicar. Ver [fundamentação e governança editorial](projeto/ciencia-rootora-2.md).
- Uma ação principal por tela, sem tom moralista ou compulsivo. Identidade em [design system 2.0](design-system.md).
- [Arquitetura](architecture.md) e [roadmap](roadmap.md); [diretrizes de evolução das regras](projeto/evolucao-2.md).

## Decisões a fechar por feature

Taxonomia final, critérios de registro e sincronização de atividades, planos ativos e prioridade de seleção, cobertura de métricas, migração dos dados legados de bloqueio e streak, tratamento dos desafios ligados a esses mecanismos, política editorial e revisão, preço e oferta. As propostas deste documento não são autorização para inventar regras ou alterar produção.
