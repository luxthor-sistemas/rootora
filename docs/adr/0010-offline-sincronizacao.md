# ADR-0010: Offline com autoridade de escrita explícita

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Cache mobile e API podem divergir.

## Decisão
Dados simples allowlist com SDK quando autorizado; comandos críticos idempotentes, versões e fila quando necessário.

## Alternativas consideradas
Tudo direto Firestore: regra crítica espalhada; tudo offline irrestrito: conflitos; tudo online: UX pior.

## Consequências
Complexidade de reconciliação; offline por feature, não promessa geral.
