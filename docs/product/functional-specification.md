# Rootora 2.0 — especificação funcional do superapp

Data: 2026-12-14. Documento macro complementar ao [PRD](../product-overview.md), não substitui as specs individuais. Descreve o produto-alvo; detalhes quantitativos, textos de erro, contratos, critérios de aceite e escolhas pendentes são fechados por feature. Não constitui aprovação automática de novas regras.

## 1. Experiência integrada

O Rootora organiza a vida pessoal em um único ciclo: **planejar → executar → compreender → ajustar**. O usuário escolhe objetivos e disponibilidade, monta uma rotina realista, executa atividades, acompanha sua evolução e usa o assessor para ajustar o plano. A visão Hoje não é outro cadastro: agrega as instâncias do motor de rotina. O assessor não é requisito para criar ou concluir atividades manualmente.

Exemplo ilustrativo: o usuário trabalha presencialmente, dispõe de 45 minutos de manhã e quer treinar, alimentar-se melhor e reduzir distrações. O assessor propõe treino compatível com esse tempo, organiza refeições e sugere uma janela de foco; o usuário edita e confirma. Treino e refeições aparecem na rotina; compras são derivadas das refeições quando solicitadas. Ao concluir, os módulos registram a execução e a rotina reflete o resultado. Na revisão da semana, a IA considera os dados disponíveis e oferece ajustes concretos, sem alterar nada automaticamente.

## 2. Perfil e onboarding (005)
- Conta com Firebase Auth, Google/e-mail; criação, entrada, recuperação, logout e exclusão de conta com jornada segura.
- Objetivos pessoais (hábitos, foco, saúde e organização), disponibilidade semanal, horários preferidos e fuso; preferências editáveis.
- Dados de treino, alimentação e saúde coletados quando a funcionalidade os necessita, de forma opcional; restrições e preferências não são diagnóstico.
- Explicação de permissão de uso, notificações e compartilhamento com IA no contexto; recusar não impede acesso a funções independentes.
- Resultado: primeira rotina editável, manual ou sugerida quando IA disponível. Não exigir questionário completo para acessar o app.

## 3. Rotina e Hoje (006, 009)
- Calendário diário/semanal, atividades com duração, data, horário opcional, origem, prioridade quando aplicável e estado.
- Modelos recorrentes; distinguir editar ocorrência e série. Atividades sem horário podem ficar na lista do dia, sem fabricar horário.
- Criar, concluir, pular, reagendar e consultar histórico. Reagendamento não conta como conclusão.
- Mostrar conflitos e tempo disponível; usuário decide como resolver, sem alterações silenciosas.
- Hoje: próxima ação, ações pendentes/concluídas, resumo e acesso à rotina. Priorizar execução, não widgets de todos os módulos.
- Estados: dia vazio, carregando, offline, pendência de sincronização, conflito, erro, dia concluído.

## 4. Hábitos e tarefas (007, 008)
- Hábitos: objetivo, comportamento, frequência, meta e histórico de registros. Criar/editar/pausar e retomar; não apagar o histórico ao ajustar meta.
- Tarefas: ação pontual, descrição, prioridade, prazo opcional e etapas menores. Tarefa sem data permanece na lista até planejada; tarefa agendada aparece em Hoje.
- Tarefas concluídas, hábitos registrados e sessões executadas são contados uma vez para a adesão, mesmo exibidos em diferentes telas.
- Progresso informativo e recomeço. A conclusão de pelo menos uma tarefa essencial conta como dia cumprido. A Evolução mostra o histórico e os dias ativos acumulados, sem contador de dias consecutivos, proteção semanal, perda de sequência ou celebrações por marcos de streak. Regras de frequência, edição retroativa e metas quantitativas ficam nas specs.

## 5. Foco e bem-estar digital (010, 013, 014)
- Temporizador voluntário associado ou não a tarefa, início, pausa, retomada e término; registrar duração efetiva, não tempo presumido.
- Ação “Estou procrastinando”: escolher atividade pequena, intervalo de foco ou pausa intencional. Não interceptar outros apps.
- Coleta Android opcional via acesso de uso: totais observáveis, categorias/apps conforme consentimento e metodologia, histórico e comparação diária/semanal.
- Explicar dados parciais, falta de permissão e limites de contagem; zero é diferente de desconhecido. Não equiparar tempo de tela a procrastinação.
- Assessor cruza janelas observadas com disponibilidade e metas e sugere alternativa viável, sem monitoramento de conteúdo ou bloqueio.
- Sem serviço de acessibilidade para interceptação, overlay forçado, captura de tela/teclado, leitura de notificações ou fiscalização de terceiros.

## 6. Treino (016–018)
- Catálogo revisado de exercícios com grupo muscular, equipamento, instruções e mídia licenciada quando disponível; indicar fonte e limitações.
- Perfil de treino: objetivo, experiência, dias disponíveis, tempo de sessão, equipamentos e limitações informadas voluntariamente.
- Criar/editar plano manualmente ou pedir proposta ao assessor. Proposta inclui divisão semanal, exercícios e volume inicial compatível com perfil; usuário revisa antes de adicionar à rotina.
- Execução: registrar séries, repetições, carga, duração e observações aplicáveis; ajustar ou substituir exercício e guardar histórico. Sessão planejada e sessão realizada são entidades distintas.
- Exibir progresso por exercício/período e histórico, sem afirmar ganho muscular calculado a partir de carga. Recomendação de progressão deve considerar contexto e tolerância; interromper diante de sinais de risco.
- Não prescrever reabilitação, tratamento, treino apesar de dor ou prometer resultado. Valores de séries/descanso e critérios de progressão exigem especificação e revisão de conteúdo.

## 7. Alimentação (019, 020)
- Preferências, horários, restrições alimentares e alergias autodeclaradas; não inferir ausência de alergia se dado não informado.
- Planejamento semanal de refeições, opções e substituições, ingredientes/porções editáveis. Usuário pode montar manualmente ou revisar proposta IA.
- Refeições aceitas aparecem na rotina; registrar realização voluntária, sem exigir contagem calórica.
- Gerar lista de compras a partir de refeições selecionadas, consolidar ingredientes apenas com unidades compatíveis e permitir edição antes de salvar.
- Conteúdo educativo, sem dietas terapêuticas ou metas extremas. Dados nutricionais e quantidades exatas devem vir de fontes verificadas, não da confiança em texto gerado. Contagem de macros/calorias automatizada não é requisito aprovado; avaliar separadamente.
- Sem reconhecimento de alimentos por câmera ou integração com delivery no escopo inicial.

## 8. Compras (015, 020)
- Criar listas e itens manualmente; nome, quantidade, unidade opcional, marcação de comprado, editar/remover e consultar lista.
- Importar itens de um planejamento alimentar escolhido, com prévia, origem e deduplicação explícita; sem sobrescrever itens manuais ou já comprados sem escolha.
- Uma nova geração não duplica automaticamente uma lista anterior; confirmar mesclar ou criar nova, conforme spec.
- Não incluir pagamentos, controle de estoque doméstico ou marketplace.

## 9. Hidratação e sono (021)
- Hidratação: meta ajustável e registros voluntários com quantidade e horário; progresso diário e lembretes opt-in. Não impor meta médica universal.
- Sono: horários planejados, registros manuais de dormir/acordar e duração quando informada; comparar tendência sem diagnóstico. Tratar passagem de meia-noite e fuso explicitamente.
- Sono não é medido pela ausência de uso do celular. Nenhuma detecção automática no núcleo; Health Connect é expansão posterior.
- Atividades de água/sono integram a rotina sem duplicar totais; valores ausentes continuam ausentes.

## 10. Assessor (011–013, 022, 024)
- Um único assessor textual e contextual para organizar rotina, revisar hábitos, propor foco, treinos, alimentação e compras.
- Pode perguntar para obter restrições necessárias, consultar somente contexto autorizado e apresentar sugestões editáveis, com explicação do motivo e dos dados considerados.
- Proposta de ação mostra o que muda, horário/duração ou entidades afetadas. Confirmar ação explícita; recusar ou editar não executa a proposta original.
- Ao aprovar, verificar consentimento, versão, quota e autorização; conflito/falha não gera alterações parciais silenciosas. Histórico distingue sugestão de execução efetiva.
- Sugestões proativas opcionais a partir de situações observáveis, com horários silenciosos, limite de frequência e desligamento. Lembretes simples são determinísticos.
- Não ter acesso irrestrito ao banco, não executar transações externas, não diagnosticar nem substituir profissional de saúde. Ausência de dados gera pergunta ou ressalva, não invenção.

## 11. Evolução (023, 024)
- Visões dia/semana/mês conforme cobertura, adesão às atividades planejadas elegíveis, hábitos, tarefas, foco, uso digital, treino, refeições registradas, hidratação e sono.
- Indicar período, unidade, origem e dados ausentes. Denominadores e tratamento de reagendamentos, pulos e dias sem plano na spec.
- Comparações com histórico do próprio usuário, sem ranking social. Não agregar domínios heterogêneos em nota global de saúde/produtividade.
- Ação de recomeçar: revisar pendências e sugerir novo plano; não apagar dados nem reiniciar metas sem confirmação.

## 12. Assinatura e feedback (025, 029)
- Gratuito útil, premium com benefícios e franquias a aprovar; recursos manuais e acesso aos próprios dados não desaparecem quando assinatura expira.
- Compra e restauração por Google Play com estado verificado no backend; preço, planos, quota e tratamento de falhas definidos na spec.
- Avaliação pública solicitada automaticamente em momento neutro, sem botão manual; interface nativa da loja. Pesquisa interna independente com nota 1–5, comentário/categoria opcionais e consentimento de contato.
- **Não direcionar somente notas positivas à loja**: proposta de review gating não será implementada sem reconciliação com política da plataforma. O fluxo recomendado é independente da nota interna. Ver [feedback](feedback-review.md).

## 13. Fluxos transversais e gates
- Agenda/saúde/IA: alterar uma refeição ou treino aprovado atualiza as referências do plano; registros realizados mantêm suas versões. Não reescrever histórico.
- Operação offline: atividades e registros suportados indicam cache e pendências; IA, compra e operações críticas requerem conexão; nenhuma confirmação falsa.
- Consentimento revogado: cessar coleta/compartilhamento correspondente e explicar destino dos dados existentes; não usar a revogação como penalidade.
- Primeira versão pública alvo inclui módulos 1–12; beta do núcleo pode anteceder saúde. Gate: jornada diária, treino→rotina→execução, refeição→compras→rotina, uso→proposta→aprovação, assinatura, feedback, privacidade e exclusão testados. O responsável pode reduzir escopo após validação, não por omissão.
- Pós-lançamento: Health Connect, voz/importação, painel administrativo de feedback e classificação IA conforme demanda. Score global é hipótese separada.

## 14. Decisões a fechar
| Tema | Proposta atual / decisão pendente |
|---|---|
| Navegação | Hoje, Rotina, Assessor, Minha vida, Evolução; validar protótipos |
| Limites de planos e edição | definir recorrência, metas, registros, conflitos e histórico em cada spec |
| Treinos e alimentação | curadoria, fonte/licenças e revisão profissional; não definir prescrições no PRD |
| IA | provedor/modelos, orçamento, retenção e avaliação; validar custo e qualidade |
| Monetização | preço R$24,90/mês e R$199,90/ano e quotas são hipóteses |
| Privacidade | bases legais, retenção, compartilhamento, textos legais e Data Safety a validar antes de publicar |
| Avaliações | elegibilidade neutra, frequência e texto da pesquisa a validar |
| Lançamento | escopo-alvo completo proposto; decidir release apenas após gates |
