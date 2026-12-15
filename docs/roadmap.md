# Roadmap — Rootora 2.0

> Ordem por dependência e valor. Atualizado em 2026-12-14. As features começam a especificar. O ID 007 foi retirado do roadmap com a decisão de encerrar o bloqueio e a interceptação na 2.0. Escopo em [PRD](product-overview.md).

| Nº | Feature | Depende de | Tela? | Tamanho | Status |
|---|---|---|---|---|---|
| 001 | fundacao-visual | — | sim | M | a especificar |
| 002 | hoje-proximo-passo | 001 | sim | G | a especificar |
| 003 | consulta-uso-e-configuracoes | 001, 002 | sim | G | a especificar |
| 004 | biblioteca-cientifica | 001 | sim | M | a especificar |
| 005 | catalogo-atividades | 001, 002 | sim | M | a especificar |
| 006 | planos-se-entao | 005 | sim | M | a especificar |
| 008 | evolucao-comportamental | 002, 003, 005 | sim | G | a especificar |
| 009 | onboarding-rootora-2 | 003, 004, 005, 008 | sim | M | a especificar |
| 010 | acabamento-e-recuperacao | 002, 003, 008, 009 | sim | M | a especificar |

Status possíveis: a especificar → especificada → em implementação → em revisão → concluída.

P = pequena, M = média, G = grande (dividir se exceder ~10 dias ou 8 fatias). Tamanhos qualitativos, sem prazo prometido. Executar uma feature por vez; a tabela define a ordem recomendada mesmo onde há independência técnica. Não criar abas sem destino funcional.

## Entregas, limites e gates

| Feature | Entrega vertical e verificação principal | Trilha prevista (confirmar caminhos na spec) |
|---|---|---|
| 001 | Tokens, botões, campos, estados, ícones, tipografia e composição base; contraste e TalkBack, regressão de telas existentes; corrigir dívida de contraste do botão | padrão se só tema/componentes |
| 002 | Home orientada à próxima ação, acesso ao foco e reconhecimento da essencial concluída. Retirar contador de sequência, proteção, redução, zeragem, marcos e lembretes ligados ao streak. Preservar histórico e dias ativos acumulados e especificar o tratamento dos campos legados e dos desafios dependentes da proteção | crítica se tocar persistência ou dados |
| 003 | Retirar bloqueio e interceptação, inclusive durante o foco, e remover o serviço Android e seu fluxo de ativação. Manter consulta de uso e gerenciamento dessa permissão, com Perfil convertido em Configurações. Especificar atualização da 1.x, dados legados e revisão de privacidade e da ficha da loja | crítica (Android, permissões e dados) |
| 004 | Biblioteca offline, lições finitas com fonte e limite; gate de revisão editorial; navegação Aprender | padrão, sem dados pessoais |
| 005 | Catálogo de atividades com filtros, escolha e conclusão explícita; reusar tarefas quando semântica permitir, definir persistência e integração | crítica se persistência/serviços tocados |
| 006 | Criar/editar/remover plano se–então e seleção previsível; sem diagnóstico; dados pessoais protegidos | crítica se dados/serviços tocados |
| 008 | Evolução com tempo de uso, fonte, período, cobertura, dias com essencial concluída, dias ativos acumulados e atividades. Preservar histórico e reflexão. Especificar desafios que dependam de dados legados de bloqueio | crítica (coleta/Analytics) |
| 009 | Onboarding explica missão e primeira ação, sem reiniciar usuários existentes. Explicar o acesso de uso opcional e permitir seguir sem concedê-lo | crítica |
| 010 | Feedback discreto e retomada após pausa com uma próxima ação. Validar retorno seguido de conclusão de uma essencial, acessibilidade, regressão física e prontidão para teste fechado | conforme caminhos, crítica se nativos/dados |

**Primeira feature a especificar:** 001-fundacao-visual. Aprovar tokens e amostras de tela antes de migrar toda a UI. Separar mudança de regra comportamental de refactor visual.

## Marcos de validação

- M1 (001–003) valida o fluxo renovado, o histórico preservado após a retirada do streak, a retirada do serviço de bloqueio e a consulta de uso em Android físico, inclusive ao atualizar da 1.x.
- M2 (004–006) valida a jornada voluntária de aprender, escolher uma atividade e colocá-la em prática. O teste fechado usa conteúdo revisado e observa atividades e tempo de uso disponível.
- M3 (008–010): indicadores confiáveis, onboarding coerente, revisão de privacidade/legal quando aplicável, teste de atualização desde versão anterior. Decisão humana antes de publicar.

## Procedimento do harness (cada feature)

1. Especificar no chat ou skill iniciar-feature; esclarecer regras/decisões; spec autossuficiente no modelo, RN com fonte, CA Dado/Quando/Então, CT com prova, estados e mensagens.
2. Criar branch feat/NNN-nome a partir da main atualizada e docs/specs/NNN-nome/ (spec.md, plano.md, prototipo.html se tela, revisao.md). Não usar esta branch documental para implementar tudo.
3. Arquiteto planeja fatias verticais de 0,5–2 dias, testes na própria fatia, dados/contratos antes da UI que depende deles. Validar python3 scripts/harness/verificar_spec.py docs/specs/NNN-nome.
4. Implementar uma fatia, testar CTs, bash scripts/harness/check.sh, atualizar painel do plano e commitar. Sem inventar RN. Se trilha crítica, aplicar segurança e testes de integração/propriedade, Gradle e aparelho conforme impacto.
5. Revisão independente (qa ou qa-critico), corrigir bloqueantes; registrar melhorias não bloqueantes em docs/pendencias.md. Revisão APROVADO no commit atual e check completo antes do PR. Responsável decide merge/deploy; nunca push direto na main.
6. Atualizar fontes vigentes (regras de negócio, schema, arquitetura, design, glossário, textos legais quando necessário) no mesmo commit/feature. Atualizar status do roadmap após evidência real.

## Fora do roadmap atual

- Assinatura e preço: frente crítica separada, já planejada historicamente; não bloquear validação do núcleo 2.0 por cobrança. Definir prioridade comercial e abrir ID próprio após decisão.
- Programas guiados de 7/14/30 dias, IA, CMS, gamificação e múltiplos temas: adiar até sinais de valor.
- iOS, wearables, integrações externas: custo de manutenção e permissões.
- Não prometer release por data sem especificação e capacidade confirmadas.
