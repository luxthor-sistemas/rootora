# ADR-0009: Isolamento por UID e autorização no servidor

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Admin SDK ignora regras; dados de rotina e saúde sensíveis.

## Decisão
Negar por default, owner checks server-side, consentimentos por finalidade, dados server-only e exclusão segura.

## Alternativas consideradas
Confiar no cliente ou só em rules para Admin SDK: insuficiente.

## Consequências
Mais testes e governança; menor superfície de exposição.
