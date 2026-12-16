# Pendências — Rootora 2.0

Backlog técnico inicial identificado na análise estática do V1; não é registro de execução ou de revisão concluída.

| Data | Feature | Arquivo / área | Origem | Sugestão |
|---|---|---|---|---|
| 2026-12-14 | 001 | Android/JS bloqueio | auditoria | Separar registro do módulo de uso antes de retirar acessibilidade e dependências |
| 2026-12-14 | 002 | AGENTS.md, iniciar-feature, revisar, trilha.sh | auditoria | Base configurada e referências atualizadas; confirmar testes do Harness e validar fluxo PR antes da primeira feature |
| 2026-12-14 | 002 | check.sh, verify.config.json | auditoria | Checks fail-closed e Gradle local ajustados; confirmar CI e consumidor do criteriaTag CA em verify.config.json; atualizar após realocação |
| 2026-12-14 | 002 | build.gradle/CI | auditoria | Release não pode cair em assinatura debug; validar pipeline existente sem merge automático |
| 2026-12-14 | 003 | firestore.rules e firestore.ts | auditoria | Isolamento granular, campos server-only, exclusão de conta reautenticada, evitar arrays concorrentes |
| 2026-12-14 | 010 | RootoraUsoAppsModule / usoApps.ts | auditoria | Verificar reaberturas, cobertura, fuso, conjunto de apps e substituição de mapas antigos |
| 2026-12-14 | 026 | docs/legal | análise | Reescrever termos, privacidade, Data Safety e fluxos de exclusão antes de release |
| 2026-12-14 | 002 | GitHub | auditoria | Proteger main, archive e release com regras remotas; hooks não substituem proteção |
| 2026-12-14 | 002 | docs/rootora-2.0 (branch antiga) | operação | Exclusão da branch antiga pendente por ausência de ferramenta de remoção; não confundir com release |

## Melhorias (achados não bloqueantes)
| Data | Feature | Arquivo | Origem | Sugestão |
|---|---|---|---|---|
| 2026-12-16 | Integração 2.0 | scripts/harness/testes/guard.test.sh:8 | revisão a501878 | [teste] Tornar determinístico o caminho usado nos casos de acesso fora do projeto. Com um `TMPDIR` aninhado, o caminho do teste pode continuar sob a pasta temporária que o guard libera. |

## Regras para o harness
| Data | Feature | Skill de destino | Regra proposta |
|---|---|---|---|
| 2026-12-14 | 002 | configurar-projeto | Preservar base configurável nas próximas atualizações do núcleo; validar dependências compartilhadas quando monorepo existir |
| 2026-12-14 | 002 | criterios-revisao | Preservar classificação e rodada de revisão do núcleo atualizado; eventual mudança do gate exige decisão do responsável |
