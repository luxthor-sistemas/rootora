# ADR-0007: Bem-estar digital sem bloqueio

- **Data:** 2026-12-14
- **Status:** Aceita

## Contexto
Decisão do responsável: retirar interceptação e manter relatórios opcionais.

## Decisão
Eliminar AccessibilityService e bloqueio; UsageStatsManager independente, minimização e cobertura explícita.

## Alternativas consideradas
Manter bloqueio: risco de permissão e proposta incompatível; abandonar toda coleta: perde valor de relatório.

## Consequências
Menos permissões invasivas; não garante ausência de alerta bancário. Limitações do Android permanecem.
