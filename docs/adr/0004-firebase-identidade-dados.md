# ADR-0004: Firebase Auth e Firestore

- **Data:** 2026-12-14
- **Status:** Proposta

## Contexto
Integrações existentes e dados pessoais por UID.

## Decisão
Manter Auth e Firestore, modelagem por documentos e operações críticas na API.

## Alternativas consideradas
Postgres: útil se relações/consultas analíticas crescerem; trocar já tem custo sem evidência.

## Consequências
Baixa operação, custo por acesso; índices e agregações exigem disciplina.
