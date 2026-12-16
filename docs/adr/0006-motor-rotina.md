# ADR-0006: Rotina como núcleo integrador

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Módulos precisam representar o mesmo dia sem duplicar execução.

## Decisão
Atividade planejada referencia detalhes do módulo; execução única e projeções derivadas.

## Alternativas consideradas
Minisistemas independentes: duplicidade e visão inconsistente; superentidade com todos os campos: acoplamento.

## Consequências
Contratos claros, recorrência e versionamento precisam de testes.
