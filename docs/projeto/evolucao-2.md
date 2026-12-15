# Rootora 2.0 — Diretrizes de evolução das regras

**Status:** proposta de requisitos, atualizada em 2026-12-14. As decisões de retirar o bloqueio e o streak na 2.0 estão registradas no [PRD](../product-overview.md). Cada feature ainda passa por especificação, planejamento, protótipo quando aplicável e revisão do harness. As regras da versão publicada são atualizadas junto da implementação.

## Invariantes de regressão

- Preservar a regra do dia cumprido (ao menos uma essencial explicitamente concluída), o limite de três essenciais, o histórico e os dias ativos acumulados. Aprender, registrar atividades, consultar tempo de uso e concluir o cronômetro não cumprem o dia.
- O Momento de foco conserva cronômetro e saída explícita. Somente uma ação explícita conclui a tarefa. O bloqueio temporário sai junto do motor de bloqueio.
- Preservar exclusão de conta, notificações independentes do bloqueio e do streak, acessibilidade da interface e comportamento de Voltar.
- Textos pessoais não entram em Analytics; acesso por UID e exclusão de novos dados quando aplicável.

## Mudanças propostas por fluxo

| Fluxo | Manter | Proposta e limite |
|---|---|---|
| Hoje | CRUD, recorrência, essencial, conclusão e início | Próxima ação em destaque e feedback após concluir uma essencial. Critério de escolha da próxima tarefa a definir |
| Tempo de uso | Consulta de uso baseada no Android | Mostrar em Evolução, com período e estado do acesso de uso. Sem permissão ou cobertura, informar indisponibilidade |
| Hábitos | Sugestões e tarefas recorrentes | Catálogo finito de leitura, movimento, atenção, conexão, criatividade, natureza, organização e descanso. Duração é estimativa de UX; atividade não se torna essencial sem ação explícita segundo regra vigente |
| Aprender | — | Lições finitas: explicação, impacto, ação, fonte, limite. Sem diagnóstico, feed ou geração automática |
| Plano se–então | Porquê | Plano opcional de gatilho e ação, acessível por iniciativa do usuário |
| Bloqueio e interceptação | Recursos legados da 1.x | Retirar seleção de apps para bloqueio, janelas, pausa, sessões, cooldown, saldo, acesso rápido/emergência, avisos e solicitação do Serviço de Acessibilidade |
| Evolução | Histórico semanal, dias ativos acumulados, resumo de redes, reflexão | Mostrar dias com essencial concluída no período e progresso acumulado. A spec trata desafios que dependam de dados de bloqueio ou de dias protegidos |
| Configurações | Conta, porquê, lembrete, tutorial, termos/exclusão | Acesso pelo cabeçalho. Gerenciar acesso de uso e adequar tutorial e avisos ao escopo 2.0 |
| Streak e retomada | Histórico e motivo pessoal do usuário | Retirar sequência, proteção, redução, zeragem, marcos e alertas de risco. Sugerir uma próxima ação ao voltar de uma pausa |

## Questões de negócio a resolver antes de cada spec

- Como selecionar próxima tarefa quando há várias; qual comportamento sem essenciais pendentes?
- Atividade é sessão separada, tarefa comum ou ambas com relação explícita? Qual ação registra conclusão, como evitar duplicação, editar/desfazer, sincronizar e excluir?
- Planos: quantidade ativa, gatilhos permitidos, relação com app/tarefa/atividade, prioridade e fallback quando não houver correspondência.
- Atualização da 1.x: como tratar dados e configurações de bloqueio, histórico e desafios que usam essas informações?
- Streak legado: como migrar os campos da sequência e tratar dias protegidos no histórico e nos desafios, preservando os registros originais? Quando sugerir uma próxima ação após uma pausa?
- Conteúdo: quais lições revisadas entram, quem revisa, quando corrigir/remover e como mostrar fonte offline.
- Métricas: evento elegível, denominadores, deduplicação, cobertura mínima, fuso, períodos parciais, retenção e dados ausentes.
- Onboarding de usuários novos e existentes: quando explicar o acesso de uso e como prosseguir sem a permissão?
- Redução de celebrações: o que passa a ser inline sem prejudicar recuperação e acessibilidade.
- Monetização: preço, trial, acesso após expiração e segurança em spec própria.

## Critérios transversais para todas as features

Cada CA observável deve ter CT com prova pelo caminho de produção. Testar vazio, erro, offline, retorno, toque duplo, permissões, outro UID e concorrência quando aplicáveis. Testar TalkBack, texto ampliado e contraste. Ao retirar o streak, validar que o histórico e os totais sobrevivem à atualização e que a primeira essencial concluída após uma pausa conta normalmente. Na retirada do bloqueio, validar em Android físico a atualização com serviço antes ativo, a abertura normal dos apps, o foco e a consulta de uso com permissão concedida, recusada e revogada. O teste fechado precisa avaliar valor percebido e segurança antes da versão pública.

Não alterar as regras acima por este documento; vincular [roadmap](../roadmap.md), [PRD](../product-overview.md), [design](../design-system.md) e [ciência](ciencia-rootora-2.md).
