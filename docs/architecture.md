# Rootora 2.0 — arquitetura e stack

Status: arquitetura-alvo proposta em 2026-12-14; não confundir com o código 1.14 presente na branch. ADRs marcam escolhas ainda não formalmente aprovadas. Sem microserviços inicialmente.

## Estilo
Monólito modular em Node.js/TypeScript hospedado em Cloud Run, aplicativo React Native e serviços Firebase. Módulos com fronteiras explícitas; regra de negócio pura separada de UI, HTTP e persistência. A API concentra operações críticas e integrações; o SDK cliente pode acessar somente dados simples do dono explicitamente autorizados pelas regras, de acordo com [modelo de dados](architecture/data-model.md). Uma autoridade de escrita por entidade/operação.

## Stack
| Camada | Escolha / estado |
|---|---|
| Mobile | React Native CLI 0.87.0, React 19.2.3 e Kotlin existentes; TypeScript 6.0.3 atual, versões a validar |
| Navegação | React Navigation existente; nova estrutura por domínio |
| Backend | Node.js >=22.11 no projeto atual; selecionar LTS suportada, Fastify, Zod, OpenAPI propostos |
| Banco/auth | Firestore, Firebase Auth e Admin SDK; identidade por UID |
| Infra | Cloud Run, Artifact Registry, Secret Manager; Scheduler/FCM conforme necessidade |
| Notificação | Notifee local, FCM remoto mediante consentimento |
| IA | Adapter para fornecedor/modelo, ferramentas tipadas e autorização; fornecedor não escolhido |
| Observabilidade | Analytics/Crashlytics já presentes, logs estruturados e métricas Cloud |
| Testes | Jest, Testing Library, Gradle/Kotlin, emuladores Firebase; integração HTTP e avaliações IA |

## Estrutura alvo
```text
apps/mobile/             # React Native CLI, src e projetos android/ios
  src/features/          # hoje, rotina, tarefas, hábitos, foco, uso, saúde, assessor...
  src/shared/            # UI, tema, navegação, utilitários
  src/native/            # integração Android
backend/
  src/core/              # auth, config, erros, observabilidade
  src/modules/<dominio>/ # domain, application, adapters, api (quando necessário)
  src/server.ts
  tests/
  Dockerfile
packages/contracts/      # DTOs/schema de fronteira, sem Firebase Admin ou Node no mobile
firebase/               # rules, índices, configurações, emuladores
infra/                  # IaC quando necessário; sem provisionar antecipadamente
docs/                   # documentação, ADRs, specs
scripts/                # harness, checks do projeto
```
No estado atual, src/, android/, ios/, package.json e firebase.json continuam na raiz. Realocar apenas na feature de fundação, com testes Metro/Gradle/CI/WSL. Usar um lockfile/workspaces npm se validado. Não criar todos os módulos vazios nem adotar dependência sem justificativa.

## Fronteiras e propriedade
Rotina: planejamento/instâncias de atividades. Tarefas/hábitos/saúde/foco: detalhes e registros próprios. Relatórios: projeções e cálculos derivados, não origem dos eventos. Assessor: conversas, propostas e execução via APIs de domínio. Billing: entitlements/quotas server-only. Feedback: mensagens e nota interna server-only. Um módulo não acessa diretamente os repositórios de outro; usa fachada/contrato. Dependências de domínio não conhecem Fastify/Firebase/LLM. CRUD simples pode ter menos camadas.

## Fluxos
- Login: Firebase Auth no dispositivo → ID token no HTTPS → backend valida token e autorização; nunca aceita UID do body como identidade. Admin SDK ignora Security Rules, portanto verificação no backend é obrigatória.
- Rotina: app consulta atividades autorizadas e envia comandos conforme autoridade de escrita. Recorrência é determinística, transações e versão evitam duplicação; app mostra pendências offline e conflitos.
- Assessor: API verifica quota e consentimentos → coleta contexto mínimo por ferramentas → valida proposta estruturada → usuário confirma alterações → revalida versão e executa por caso de uso idempotente.
- Uso Android: UsageStatsManager opcional → agregação local por data/fuso/categoria → sync idempotente → relatório de cobertura e comparação; sem AccessibilityService.
- Assinatura: Play Billing → backend valida compra e eventos, reconcilia estado e atualiza entitlement; cliente não autoriza premium por conta própria.

## Padrões
HTTPS/REST versionado; Problem Details RFC 9457, traceId, sem PII em erro. Datas UTC para instantes, data civil e timezone IANA para planejamento, duração em minutos, moeda em centavos. Logs sem prompts, tokens, textos de saúde e dados pessoais. Testes por fronteira, contratos tipados, timeout e retry só idempotente. Configuração validada no boot, service account sem chave estática.
Ambientes separados: emulador local, dev/homologação sem dados reais, produção existente após aprovação. Ver [infra](architecture/infrastructure.md), [API](architecture/api-standards.md), [segurança](architecture/security-privacy.md) e [assessor](architecture/assistant.md).

## Transição do V1
Retirar bloqueio e todos os caminhos nativos/JS dependentes; separar pacote de UsageStats antes de remover acessibilidade. Preservar Auth, componentes/testes reaproveitáveis, temporizador desacoplado, integração Firebase e identidade de publicação. Rever coleta de reaberturas e soma de uso; não migrar schema automaticamente. Preservar branch histórica; nenhum reset de Firebase sem autorização específica. Ver roadmap.

## Decisões
ADRs 0001–0012 em docs/adr; status em cada arquivo. As decisões de produto sobre descontinuação do bloqueio e ausência de usuários ativos são premissas; a arquitetura-alvo exige aprovação antes da fundação.

## Integração funcional do superapp

O contrato de integração é o motor de rotina, não a UI nem a IA. Módulos de domínio (tasks, habits, workouts, nutrition, shopping, focus, hydration, sleep, digital-wellbeing) expõem casos de uso próprios; routine cria referências planejadas e recebe resultados por fachadas. Hoje/Evolução são consultas/projeções, não novos registros. Consultar [especificação funcional](product/functional-specification.md) para responsabilidades e jornadas.

| Fluxo | Autoridade / efeito |
|---|---|
| Planejar treino/refeição | domínio versiona plano; rotina cria/atualiza instâncias futuras autorizadas |
| Executar atividade | domínio grava realização; rotina vincula resultado sem duplicar contagem |
| Refeição → compras | nutrição calcula candidatos por ingredientes; compras revisa e persiste após confirmação |
| IA → proposta → aprovação | assessor guarda proposta; caso de uso de domínio valida e executa; resultado auditável |
| Relatórios | projeções determinísticas de registros válidos com cobertura, versão e período |

Para operações multi-módulo, validar referências e autorização no serviço de aplicação, definir atomicidade ou reconciliação explícita e idempotência na spec. Não permitir que cada módulo escreva diretamente nas coleções privadas dos demais. Não criar microserviços nem infraestrutura adicional por domínio.
