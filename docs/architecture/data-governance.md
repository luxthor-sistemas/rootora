# Rootora 2.0 — Governança e ciclo de vida dos dados

**Estado:** proposta de requisitos, 2026-12-14. Complementa [segurança e privacidade](security-privacy.md), [modelo de dados](data-model.md) e [especificação funcional](../product/functional-specification.md). Não é política de privacidade publicada, parecer jurídico, inventário de produção verificado ou autorização para apagar dados existentes. Antes da coleta real, confirmar controlador, finalidades, bases legais aplicáveis, fornecedores e prazos com revisão jurídica.

## 1. Princípios

Coletar somente o necessário para finalidade declarada; restringir acesso por UID e por operação, inclusive no Admin SDK. Dados de saúde e contexto capaz de revelar saúde exigem tratamento especialmente restrito. Tratar contexto de uso digital e conversas como informação pessoal de alto risco mesmo quando não contenham campos explicitamente clínicos. Não vender dados, criar perfis publicitários de saúde, monitorar terceiros, ler conteúdo de tela ou transmitir dados sem necessidade. O produto deve funcionar sem coleta opcional de uso, saúde ou compartilhamento com IA. Não confundir permissão do Android, aceite contratual e consentimento para tratamento.

## 2. Inventário lógico inicial

Os caminhos abaixo correspondem ao modelo alvo, não a coleções já criadas. Cada feature registra campos, finalidade, origem, autoridade de escrita, base legal validada, destinatários, retenção e mecanismo de exclusão antes de coletar.

| Classe | Dados mínimos / origem | Finalidade | Acesso e destino |
|---|---|---|---|
| Identidade e conta | UID, autenticação, nome preferido, e-mail quando necessário | conta, acesso e suporte | Auth, backend e titular; sem replicar credenciais |
| Preferências e consentimentos | objetivos, disponibilidade, fuso, escolhas e versão de aviso | personalização e prova de escolha | titular e serviços autorizados |
| Rotina, hábitos, tarefas, foco | planos, horários, registros de execução e duração | organizar e acompanhar ações | titular; API; contexto mínimo do assessor se permitido |
| Treinos | equipamento, experiência, restrições informadas, planos e sessões | apoiar organização de exercício | titular, serviços de treino; acesso IA separado |
| Alimentação | preferências, restrições/alergias, planos e registros | planejar refeições e compras | titular, nutrição; acesso IA separado |
| Hidratação e sono | metas voluntárias, volume e intervalos informados | evolução pessoal | titular e domínio correspondente; não inferir condições médicas |
| Compras | itens, unidades, quantidades, origem de importação | organização de compras | titular; não usar para publicidade |
| Uso digital | agregados de duração, janela, cobertura, categorias/apps autorizados | relatórios pessoais e sugestões opcionais | agregação local; titular e API; não enviar nomes de apps ao analytics ou IA por padrão |
| Assessor | mensagens, recorte de contexto, propostas, decisões e referências de execução | conversa e ajustes autorizados | titular, serviço do assessor e provedor contratado somente pelo necessário |
| Notificações | preferências, token de instalação, agenda, status lógico | lembretes opt-in | dispositivo, serviço e provedor de push; payload genérico |
| Billing e quota IA | entitlement, referência de compra, estado, consumo e custo | acesso e reconciliação | servidor; titular vê apenas o necessário; Google Play/provedor conforme função |
| Feedback | nota interna, comentário opcional, autorização de contato | suporte e melhoria | serviço, pessoal autorizado; sem seleção de review público |
| Telemetria e auditoria | eventos genéricos, códigos de erro, latência, ação administrativa mínima | qualidade, segurança e operação | acesso operacional restrito; sem texto livre, saúde, prompts ou credenciais |

Não criar campos clínicos (diagnósticos, medicamentos, prontuários) apenas para potencial uso futuro. Dados de restrição informados em texto livre podem conter saúde; não enviá-los a logs, suporte automático ou ferramentas não autorizadas. Idade mínima alvo 18+; não coletar data de nascimento completa se a confirmação de elegibilidade for suficiente, salvo necessidade validada.

## 3. Finalidade, escolhas e consentimento

Matriz de decisões: conta/execução do serviço, cobrança e registros obrigatórios, segurança, suporte, uso digital, saúde, IA contextual, notificações, analytics e marketing devem ser avaliados separadamente. Não definir uma base legal universal. Dados sensíveis exigem avaliação específica; não assumir que legítimo interesse ou aceite dos termos por si só autoriza tudo.

Para tratamentos baseados em consentimento, registro lógico versionado: purpose, noticeVersion, scope, status granted/revoked, grantedAt/revokedAt, source e versão; identificador do titular no servidor. Coleta ou transferência só começa quando a finalidade estiver autorizada e a permissão técnica necessária presente. Solicitar no contexto, sem caixas pré-marcadas. Revogação tem a mesma facilidade de concessão.

| Escolha | Efeito ao negar/revogar |
|---|---|
| Uso digital | cessar coleta/sync e novas análises desse dado; permitir consultar/excluir dados anteriores conforme opção e base aplicável |
| Dados de saúde opcionais | cessar coleta correspondente; explicar quais áreas ficam indisponíveis; acesso/exclusão dos registros não são bloqueados |
| Compartilhar contexto com IA | cessar inclusão daquele contexto em novas requisições; impedir aplicação de proposta dependente de contexto revogado; funções manuais continuam |
| Notificações | cancelar agendamentos conhecidos e impedir novos envios; invalidar associação de tokens quando aplicável |
| Analytics opcional | cessar eventos opcionais e revisar coleta automática dos SDKs; preservar somente registros operacionais com finalidade/base própria validada |
| Contato sobre feedback / marketing | cessar contato daquela finalidade; sem efeito sobre nota interna, assinatura ou uso do produto |

A revogação não equivale automaticamente à exclusão de toda a conta. Informar opções, dados já tratados e limites técnicos de retirada de mensagens já entregues. Validar estado atual no backend antes de cada ação IA, envio ou gravação dependente de autorização.

## 4. Retenção e descarte

Prazos seguintes são **propostas de engenharia para revisão**, não prazos legais afirmados. Definir política por classe e finalidade, mecanismo de limpeza e evidência verificável; fornecedor pode ter limites contratuais que precisam ser conferidos.

| Classe | Retenção proposta | Descarte |
|---|---|---|
| Conta e planos/execuções pessoais | enquanto conta ativa e titular mantiver dados | exclusão por titular ou job de conta; sem apagar histórico automaticamente |
| Uso digital bruto | somente processamento local necessário; não persistir eventos brutos no servidor | descartar após agregação validada |
| Agregados de uso | janela inicial de 12 meses, revisável e sujeita à escolha do titular | limpeza periódica e exclusão por área |
| Conversas e propostas IA | 90 dias para histórico de conversa; proposta não aplicada expira conforme spec (sugestão 24h); ação aplicada preserva referência mínima enquanto necessária | limpar conteúdo e derivados; nunca perder a execução de domínio aprovada por expiração do chat |
| Tokens de notificação | até desvinculação, revogação, invalidação ou fim da conta | desassociar e excluir tokens sem uso |
| Analytics opcionais | 90 dias de eventos identificáveis como hipótese; relatórios só agregados com risco de reidentificação avaliado | expirar no sistema e no fornecedor quando suportado |
| Logs de diagnóstico | 30 dias como hipótese; incidentes sob retenção específica justificada | expiração e acesso restrito |
| Feedback interno | 12 meses após resolução como hipótese; contato só pelo necessário | excluir/desidentificar onde viável |
| Billing, prova de consentimento e registros obrigatórios | período necessário conforme obrigação/finalidade validada; sem número arbitrário | separar retenção obrigatória, bloquear usos secundários, excluir ao fim |
| Backups | ciclo máximo proposto de 30 dias onde suportado | rotação; impedir ressurreição de dados excluídos em restauração |

Não prometer esses prazos publicamente até testar capacidade de execução e verificar SDKs, logs, backups, Firebase e contratos do provedor de IA. TTL não substitui exclusão recursiva ou sincronização de terceiros. Qualquer retenção excepcional registra motivo, prazo e acesso restrito.

## 5. Direitos do titular e exclusão

Oferecer revisão/correção dos dados e consentimentos no perfil; canal de privacidade e processo de solicitações (acesso/exportação/exclusão conforme aplicável). Exportação por meio autenticado, formato legível e estruturado, sem dados de terceiros, segredos ou conteúdo interno do sistema; link temporário e autorizado se existir. Escopo, formatos e prazos legais a validar.

Fluxo de exclusão de conta:
1. Informar alcance, efeitos e distinção de assinatura da loja. Não afirmar que excluir conta cancela cobrança; orientar gestão de assinatura sem impedir exclusão.
2. Confirmar intenção e reautenticar antes de iniciar. Cancelamento nessa etapa não altera dados.
3. Registrar solicitação idempotente no servidor, bloquear novas escritas e invalidar sessões conforme desenho; cessar coleta, revogar acesso e cancelar filas/envios.
4. Remover subcoleções, feedbacks vinculados, projeções, cache, tokens, dados de conversa/propostas, arquivos e referências externas aplicáveis; tratar Auth e objetos dependentes na ordem segura definida na spec. Retenção legal excepcional segregada.
5. Reconciliar falhas com retry e verificar todas as fontes; informar processamento/resultado por canal seguro quando suportado. Não marcar concluído só porque Auth foi removido.
6. Backups expiram conforme política; restauração deve reaplicar exclusões pendentes/concluídas. Guardar registro mínimo de execução pelo período necessário, sem conteúdo removido.

Exclusão por módulo não apaga indiscriminadamente dados de outros domínios. Projeções são recalculadas ou marcadas indisponíveis; preservar consistência do histórico permitido. Sem reset de Firebase V1/produção por causa do novo schema.

## 6. Fornecedores e acesso operacional

Antes de habilitar Firebase/Google Cloud, Play Billing, FCM, analytics ou IA em produção: inventariar fluxo e região, papéis e subprocessadores, termos de processamento, retenção/treinamento, transferências, exclusão/exportação, incidentes e limitações. Selecionar provedor IA somente após verificar condições de uso de dados; não enviar contexto real em benchmark de modelo. Minimização por ferramenta: não enviar e-mail/UID bruto, lista completa de apps, históricos inteiros, tokens ou campos de saúde fora da finalidade. Nunca disponibilizar credencial Admin ao modelo.

IAM de menor privilégio, autenticação forte de acesso administrativo, trilha de acesso a dados, revisão de permissões, ambientes separados. Acesso de suporte por necessidade e registro, não por consulta irrestrita. Logs e analytics respeitam [analytics.md](../product/analytics.md); notificações seguem [notifications.md](../product/notifications.md).

## 7. Incidentes e gates

Registrar procedimento: conter acesso, revogar/rotacionar credenciais, preservar evidência mínima protegida, avaliar dados/titulares afetados, corrigir, documentar e decidir comunicação conforme obrigações e orientação jurídica. Não estabelecer prazo legal sem validação.

F003: inventário inicial, regras, autorização cruzada, exclusão e emuladores. Cada feature amplia inventário e testes. F010: divulgação e opt-in de uso. F011/F022: contrato do provedor, contexto mínimo e segurança de saúde. F025: retenção/compra. F026: alinhar política, termos, Data Safety e permissões com comportamento real, verificar limpeza/retirada de consentimento, resposta a incidentes e contato do responsável. Nenhuma mudança dos documentos legais hospedados nesta etapa.
