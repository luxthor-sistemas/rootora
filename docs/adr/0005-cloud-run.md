# ADR-0005: Cloud Run para backend

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Evitar servidor permanente e operação manual.

## Decisão
Container Cloud Run, Artifact Registry, service account e Secret Manager; escala zero inicialmente.

## Alternativas consideradas
VPS: manutenção; Functions como API principal: fragmentação; Kubernetes: desnecessário.

## Consequências
Cold starts, custos variáveis; medir região/concurrency e quotas.
