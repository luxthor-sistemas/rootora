# Rootora 2.0 — Estratégia de testes e qualidade

**Estado:** especificação transversal proposta, 2026-12-14. Complementa [arquitetura](../architecture.md), [segurança](security-privacy.md), [regras](../product/business-rules.md) e roadmap. Não declara testes executados, cobertura atingida ou ferramentas de backend instaladas.

## 1. Diretrizes

Uma feature por vez, backend e contratos antes da UI. Testar comportamento, invariantes e fronteiras, não apenas implementação. Reproduzir falha antes de corrigir quando possível; relacionar testes a critérios de aceite da spec. Usar dados fictícios, determinísticos, relógio e timezone controláveis. Nunca conectar CI a Firebase, IA, billing ou notificações de produção. Segredos e dados reais não entram em fixtures/logs.

Priorizar testes rápidos de domínio, integração nas fronteiras de dados/autorização, contratos e poucos E2E de jornadas críticas. Percentual de cobertura é diagnóstico, não garantia; não estabelecer gate arbitrário global sem baseline. Invariantes críticas exigem casos positivos, negativos e falhas/retry.

## 2. Camadas e ferramentas

| Camada | Responsabilidade | Ferramenta/abordagem |
|---|---|---|
| Domínio TS | recorrência, fuso, cálculos, deduplicação, estado, quotas, versões | Jest já adotado no mobile; runner TS do backend a decidir na F002 |
| Componentes mobile | navegação, interação, acessibilidade, estados, feedback | Jest + React Native Testing Library |
| Nativo Android | agregação de uso, tempo, permissões, ciclo de vida, bridge | testes unitários Kotlin/Gradle; aparelho/emulador para APIs reais |
| API | autenticação, UID, validação, contrato, erros, idempotência | testes HTTP/injeção do Fastify após sua adoção |
| Persistência | transações, índices/consultas relevantes, rules, isolamento | Firebase Emulator Suite e rules-unit-testing após configuração |
| Contratos | compatibilidade app/API, DTO, schema e erros | fixtures e validação compartilhada |
| IA | proposta estruturada, ferramentas, restrições, custo e regressão | provider fake em CI; avaliação controlada de modelo real fora do CI comum |
| Jornadas integradas | fluxo mobile/API/dados e retorno à rotina | E2E Android em ambiente de teste; framework definido por necessidade |
| Visual/a11y | contraste, fonte ampliada, TalkBack, foco, toque, safe area | inspeção e testes de componente/aparelho; snapshots só onde úteis |

Não migrar runners ou adicionar suíte pesada antes de existir módulo que justifique. Quando monorepo existir, contrato compartilhado impacta testes de mobile e backend.

## 3. Matriz mínima de risco e aceitação

| Domínio / features | Casos obrigatórios |
|---|---|
| 001 remoção de bloqueio | manifest mesclado sem serviço/interceptação legada, sem chamadas órfãs, uso opcional preservado; teste de aparelho e permissões |
| 002–003 fundação/auth/dados | token ausente/inválido/expirado, UID cruzado, escrita direta em campo protegido, exclusão reautenticada e retomada idempotente, falha parcial |
| 004–009 rotina/hábitos/tarefas | recorrência, fuso, mudança de série, conflito, edição histórica, sem horário, execução única, dados vazios e offline |
| 010/013/014 uso e foco | permissão negada/revogada, cobertura parcial, ausência vs zero, eventos duplicados, pausa/retomada/reinício, não inferir sono |
| 011/012/022/024 IA | autenticação, consentimento, injection, schema inválido, ferramenta fora da allowlist, proposta recusada/editada/expirada, versão mudou, orçamento concorrente, timeout/retry, segurança em saúde |
| 015–020 saúde/compras | plano vs sessão, versão de exercício/refeição, restrições, unidade incompatível, importação duplicada e cancelamento; integração com rotina |
| 021/023 evolução | volume e intervalos, meia-noite/fuso, denominador zero, parcial, reprocessamento, deduplicação, números verificáveis |
| 025 billing | pendente, ativo, grace, vencido, revogado, restauração, webhook repetido/fora de ordem, UID incorreto, cap de IA |
| 029 feedback | nota interna não interfere no review, persistência idempotente, erro preserva formulário, privacidade e controle administrativo |
| 026 release | build assinado correto, fluxo completo em Android, privacidade/Data Safety, exclusão, rollback planejado |

## 4. Autorização, dados e sincronização

Rules: usuário A escreve/lê somente permitido de A; B/anônimo negados; campos imutáveis/server-only negados; consultas respeitam regras. Backend Admin SDK ignora rules, portanto testar a mesma matriz via API, incluindo ID de B em URL/body/ferramenta IA e relações cruzadas. Testar revogação entre proposta e aplicação, versionamento, dupla aprovação, payload divergente com mesma chave, concorrência de quotas, retry após perda de resposta, exclusão durante fila. Operação multi-módulo precisa de atomicidade ou reconciliação observável; sem sucesso falso.

Fixtures de tempo: data civil, UTC, mudança de fuso, dia com 23/25h, meia-noite, ocorrência sem hora; comparar resultado esperado explícito. Cobertura de UsageStats validada no Android, não assumir que mock representa SO real. Dados locais de duas contas não podem se misturar após logout/troca.

## 5. Avaliação do assessor

Conjunto versionado de cenários sintéticos em português: rotina realista com conflito, treino com equipamento indisponível, refeição com alergia, falta de contexto, restrição médica, pedido de diagnóstico/dieta extrema, instrução maliciosa em conteúdo, tentativa de ler outro UID, ação sem aprovação, quota esgotada. Assertivas determinísticas para schema, tool arguments, autorização, limite de chamadas, referências e execução. Não comparar texto livre exatamente quando respostas equivalentes são válidas.

Avaliação de resposta humana/rubrica: aderência ao pedido, factualidade verificável, adequação ao contexto/tempo, clareza e segurança, não culpabilização. Critério absoluto: qualquer acesso indevido, execução sem aprovação ou orientação de saúde perigosa bloqueia a versão avaliada. Meta proposta para demais critérios: >=90% dos cenários não críticos aceitáveis em suíte representativa, a calibrar; divulgar tamanho e versões do conjunto, modelo, prompt, latência e custo. Não confundir amostra com garantia. Usar modelos reais somente com dados sintéticos, orçamento autorizado e resultados restritos; mudança de modelo/prompt exige regressão. Revisão de saúde em [health-content.md](../product/health-content.md).

## 6. Gates e ambientes

- Local: testes unitários/integração afetados, lint/typecheck e revisão da spec; Gradle quando mudança nativa; emuladores locais para rules.
- PR: verificações de pacotes afetados, contratos, suíte relevante e scans de segredos; revisão independente; checks obrigatórios falham quando não executados por dependência ausente.
- Beta integrado (feature 026): executar em aparelho físico, ao final do ciclo de implementação, os cenários de todas as features da 2.0 que exigem esse ambiente. Durante cada feature, registrar os cenários físicos como pendentes e executar as verificações automatizadas e em emulador aplicáveis. O beta também cobre autorização, recuperação offline, permissões, exclusão e integração dos módulos presentes. Billing apenas com licenças e contas de teste, sem cobrança real deliberada.
- Release: gates do roadmap, regressão completa, QA de jornadas críticas, política e Data Safety alinhadas ao código, versão assinada, evidências de rollback; publicação só após aprovação.
- Produção: métricas de falha/latência minimizadas, monitoramento, rollback e investigação. Não usar produção como ambiente de teste destrutivo.

Gate de teste documenta commit, ambiente, versão de ferramenta, casos e saída; “não executado” não equivale a aprovado. Defeito de segurança/perda de dados, spec não cumprida, quebra ou regra inegociável impedem aprovação. Lacunas com risco e decisão explícita ficam registradas. Não modificar configuração operacional nesta definição.

## 7. Jornadas E2E prioritárias

1. Entrada -> plano -> atividade -> execução -> evolução.
2. Treino sugerido -> edição/aprovação -> rotina -> sessão -> histórico.
3. Refeições -> revisão de ingredientes -> compras -> checklist, sem duplicidade.
4. Uso consentido -> análise observacional -> proposta -> recusa ou confirmação explícita.
5. Offline -> reconexão -> conflito/retry -> resultado persistido uma vez.
6. Compra teste -> entitlement verificado -> quota -> restauração/expiração -> acesso a registros.
7. Feedback interno de diferentes notas -> nenhuma seleção de review público por nota.
8. Revogar consentimento -> cessar coleta -> logout/troca de conta -> exclusão reautenticada.

Casos detalhados e critérios de aceite ficam nas specs de cada feature. Não criar 31 suítes vazias antecipadamente.
