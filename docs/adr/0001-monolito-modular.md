# ADR-0001: Monólito modular Node.js + Firebase

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Produto integrado, fundador solo e regras/IA server-side.

## Decisão
Uma API modular única, módulos com fachadas e casos de uso; Firebase como serviços gerenciados.

## Alternativas consideradas
Acesso direto apenas: pouca autoridade para operações críticas; microserviços: custo operacional prematuro.

## Consequências
Menos operação e fronteiras claras; risco de acoplamento exige testes de arquitetura.
