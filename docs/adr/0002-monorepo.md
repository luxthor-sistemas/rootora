# ADR-0002: Monorepo mobile, backend e contratos

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Código RN está na raiz; API nova precisa compartilhar contratos.

## Decisão
Estrutura apps/mobile, backend e packages/contracts; migrar na fundação com CI/Metro/Gradle validados.

## Alternativas consideradas
Repos separados: sincronização de contratos; manter RN na raiz: alternativa válida se realocação custar demais.

## Consequências
Mudança de caminhos e build; rollback por commit, sem exigir mover antes de validar.
