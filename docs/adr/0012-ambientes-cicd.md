# ADR-0012: Ambientes separados e integração por release

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
V1 preservado, sem usuários ativos no momento; release em paralelo.

## Decisão
Emuladores, dev separado e produção aprovada; feature branch da release, PR, checks, merge humano e deploy autorizado.

## Alternativas consideradas
Trabalhar direto main/prod: risco; duplicar toda infra antes de uso: custo.

## Consequências
Configurar harness base e regras remotas; sem apagar dados existentes.
