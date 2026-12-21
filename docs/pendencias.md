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
| 2026-12-19 | 001-remocao-bloqueio | src/native/androidManifest.test.ts:6 | revisão 32db5e9 | [teste] Verificar os manifestos mesclados de debug e release no Gradle — o Jest atual cobre o XML fonte. |
| 2026-12-19 | 001-remocao-bloqueio | android/app/src/main/res/values/strings.xml:3; android/app/build.gradle:143 | revisão 32db5e9 | [legibilidade] Remover a descrição órfã do serviço de acessibilidade e verificar a dependência de testes `org.json` — os componentes que usavam esses itens foram retirados. |
| 2026-12-19 | 001-remocao-bloqueio | src/hooks/useRotina.ts:117 | revisão 32db5e9 | [desempenho] Limitar a releitura de consentimento à Rotina noturna — Hoje e Perfil também criam a assinatura, mas não usam o valor. |
| 2026-12-19 | 001-remocao-bloqueio | src/hooks/useColetaUsoApps.test.ts:18 | revisão 32db5e9 | [teste] Fixar o relógio dos testes — o evento de encerramento da fixture ocorre às 00h30 e pode cair fora da janela em execuções anteriores a esse horário. |
| 2026-12-19 | 001-remocao-bloqueio | src/hooks/useDailyTasks.ts:260, src/hooks/usePerfil.ts:88, src/hooks/useRotina.ts:63, src/utils/storage.ts:23 | revisão 32db5e9 | [doc] Retirar comentários órfãos sobre espelhos nativos e chave removida — descrevem funções que deixaram de existir. |
| 2026-12-19 | 001-remocao-bloqueio | src/config/debugFlags.ts:19 | revisão 32db5e9 | [estrutura] Remover a flag de semeadura do desafio legado — o consumidor foi retirado. |

## Regras para o harness
| Data | Feature | Skill de destino | Regra proposta |
|---|---|---|---|
| 2026-12-14 | 002 | configurar-projeto | Preservar base configurável nas próximas atualizações do núcleo; validar dependências compartilhadas quando monorepo existir |
| 2026-12-14 | 002 | criterios-revisao | Preservar classificação e rodada de revisão do núcleo atualizado; eventual mudança do gate exige decisão do responsável |
