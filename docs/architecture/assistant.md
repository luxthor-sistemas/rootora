# Assessor inteligente — arquitetura e especificação macro

Um assessor pessoal contextual, não vários agentes independentes. Valor: ajudar a planejar, executar, compreender e ajustar atividades considerando tempo e preferências. Inicialmente conversa textual e propostas editáveis. Não é médico, nutricionista, terapeuta ou treinador presencial.

## Fluxo
1. Autenticar UID, consentimento e entitlement; reservar orçamento atomicamente.
2. Montar contexto mínimo: objetivos, disponibilidade, atividades pertinentes, agregados de uso e dados de saúde autorizados; sem enviar histórico inteiro.
3. Selecionar adapter/modelo por capacidade, custo e risco; prompts versionados, saídas estruturadas. Ferramentas somente allowlist, validação de schema, timeout e limite de chamadas.
4. Motor determinístico calcula conflitos, métricas, duração e limites. IA interpreta e sugere, não inventa números.
5. Exibir proposta com motivo, dados usados, alterações, impacto, incerteza e alternativas. Usuário edita/recusa/aprova.
6. Backend revalida UID, permissão, consentimento, versão e limites; executa por caso de uso idempotente; registra resultado mínimo. Em conflito, informar e pedir nova confirmação.
7. Registrar consumo real (tokens/calls/custo), latência, falhas sem conteúdo; reconciliar reserva. Falha não executa ação nem gera duplicação.

## Ferramentas propostas
| Ferramenta | Tipo | Limite |
|---|---|---|
| getUserContext, getRoutine, getAvailableTime | leitura | recorte do próprio UID |
| getScreenTimeSummary | leitura | cobertura e dados agregados consentidos |
| evaluateHabitProgress | cálculo | determinístico, período definido |
| proposeRoutineChanges | proposta | diferenças e versões, sem escrita de rotina |
| proposeWorkoutPlan, proposeMealPlan | proposta | validação de catálogo, preferências e restrições |
| generateShoppingList | proposta | lista/quantidade revisável |
| applyApprovedAction | comando de API, não ferramenta livre do modelo | confirmação explícita vinculada a proposta e versão |

Propostas: id, uid, tipo, inputRefs/versions, operações tipadas, rationale, expiresAt, status draft/proposed/approved/rejected/expired/applied/failed, idempotencyKey, timestamps. Aprovação expirada ou revogada não executa. Não oferecer shell, query arbitrária, URLs livremente buscadas ou acesso Admin ao modelo. Tratar texto do usuário, imports e resultados de ferramentas como dados não confiáveis (prompt injection); autorização fora do LLM.

## Saúde e segurança
Treino considera nível, equipamento, tempo e limitações informadas; não orientar execução com dor aguda, sinais de risco ou contraindicações sem avaliação profissional. Alimentação é educativa; não prescrever tratamento, dietas extremas ou prometer emagrecimento. Para condições médicas, gestação, transtornos alimentares ou sintomas, recomendar profissional; urgência: orientar atendimento adequado. Sem inferência de diagnóstico por hábitos ou tela. Usuário controla dados compartilhados; sem uso para treinamento do fornecedor sem base/aviso adequados.

## Proatividade
Regras determinísticas detectam oportunidades (ex.: janela de uso elevada em relação ao próprio histórico, atividade reagendada, agenda cheia). Não presumir que uso é ruim. Sugestão opcional com atividade alternativa factível, sem vergonha. Quiet hours, limites por dia/semana e desligamento; valores a aprovar na spec. Sem chamadas IA por lembrete simples. Sem push sensível em tela bloqueada.

## Avaliação e custos
Mock determinístico em CI; suíte versionada de casos de autorização cruzada, instrução maliciosa, falta de dados, conflito, saúde, alucinação e quota; testes reais controlados fora do CI normal, comparar qualidade/latência/custo antes de mudar modelo. Orçamento por UID e global, cap de entrada/saída/ferramentas, limites de concorrência, circuit breaker e alertas. Não prometer interações ilimitadas. Fornecedor/modelo e retenção de conversas ficam pendentes de validação. Sem vector DB ou multiagente no núcleo.

## Casos de uso integrados e qualidade de resposta
| Pedido | Contexto permitido | Resultado esperado |
|---|---|---|
| Organize minha semana | disponibilidade, atividades e preferências | proposta de agenda com durações, conflitos e descanso |
| Tenho pouco tempo para treinar | perfil/limitações e catálogo aprovado | proposta de treino compatível com tempo/equipamentos, revisável |
| Planeje minhas refeições | preferências e restrições informadas | opções editáveis, com ingredientes e ressalvas; dados quantitativos verificados |
| Gere a lista de compras | refeições escolhidas e lista alvo autorizada | itens/unidades consolidados para revisão, sem gravar antes de aprovação |
| Estou procrastinando | tarefa/contexto voluntário, uso agregado se permitido | alternativa curta e timer voluntário, sem interceptação |
| O que posso melhorar? | execução e cobertura por domínio | interpretação dos registros e ações concretas, sem diagnóstico |

O assessor deve funcionar também quando só um domínio está habilitado: explicar dados insuficientes e não exigir todos os consentimentos. Para plano/execução/compra usar ferramentas dos módulos correspondentes; não gerar SQL, caminhos Firestore ou comandos arbitrários. Testar os fluxos integrados com dados fictícios, incluindo proposta que altera mais de um módulo, rejeição, revogação, conflito de versão e retry.
