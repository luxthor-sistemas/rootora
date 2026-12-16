# Infraestrutura e operação — proposta

Google Cloud Run (container do monólito), Firestore/Auth/FCM, Artifact Registry, Secret Manager; Cloud Scheduler para jobs necessários, não criar fila/Redis/Kubernetes sem evidência. Usar região compatível com o Firestore existente, latência e custos; confirmar localização imutável do banco e residência de dados antes de provisionar. Cloud Run min instances 0 inicialmente, limite max instances/concurrency/memória/timeout medidos. Jobs idempotentes com identidade de serviço, evitar tarefas em background não duráveis dentro de requisições.

## Ambientes
Local: Firebase Emulator Suite, fake IA/billing, sem dados reais. Dev/homologação: projeto Firebase/Cloud separado, credenciais isoladas, distribuição de teste. Produção: projeto existente, configuração de menor privilégio; aprovação antes de qualquer deploy/reset. Hosting legal atual aponta docs/legal (preservar). Landing page de marketing em configuração separada ou rota sem comprometer URLs legais.

## CI/CD alvo
PRs para release: harness/specs, lint/typecheck, testes relacionados e completos, Gradle Android, integração API, emuladores/rules, scans de segredos, contrato compartilhado. Alterações em contracts impactam mobile e API. Checks obrigatórios falham se dependências ausentes. Builds release verificam signing real (sem fallback debug).
GitHub Actions + Workload Identity Federation/OIDC para deploy Cloud; Artifact Registry imagem imutável por SHA; revisão/rollout gradual com rollback de revisão. Android AAB com versionCode crescente e assinatura protegida, testes fechados antes de produção. Sem deploy/merge automático por agente. Proteção remota de main/release/archive; confirmar regras GitHub. IaC somente se necessária; plan, revisão e apply autorizado.

## Custos e SLOs
Hipótese de planejamento: 10 mil MAU, 4 mil DAU, infraestrutura R$125–450/mês e reserva total R$1.500/mês, não cotação atual. IA separada por tokens/chamadas e custo real; custos dependem de leituras/gravações, egress, região, logs, duração, imagem e modelo. Medir consumo em beta, comparar faturamento com limites. Budget alerts não são teto de cobrança; cap aplicativo/quotas e max instances complementam. SLO proposto: medir p95 por endpoint, disponibilidade, cold start, falhas de sincronização, jobs e erro IA; metas numéricas após baseline. Runbook: rollback app/API, incidente, rotação segredos, exclusão de conta e backups conforme necessidade. Não provisionado neste commit.
