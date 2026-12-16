# Padrões de engenharia — Rootora 2.0

Aplica-se ao código atual e à arquitetura-alvo quando implantada. Segurança em architecture/security-privacy.md; contratos em architecture/api-standards.md; regras gerais do Harness no AGENTS.md.

- TypeScript estrito nos novos módulos; evitar any, casts sem validação e dependência circular. Código de domínio puro; UI renderiza/captura eventos, hooks orquestram, camada de dados encapsula SDK/HTTP. Reutilizar componentes existentes quando adequados.
- Backend: módulo tem fachada pública, casos de uso e adaptadores; controllers finos; DTO validado por operação; autorização por UID em todas as consultas e comandos. Admin SDK não é barreira de segurança. Regras críticas não dependem da UI.
- Firestore: documentos pequenos, índices versionados, paginação, transações/batch para alterações relacionadas, operações idempotentes. Nunca sobrescrever arrays completos concorrentes para representar entidades independentes. Campos server-only não graváveis pelo cliente.
- Um conceito, um nome (glossario.md). Instantes UTC, fuso IANA e data civil explícitos; valores monetários em centavos inteiros. Estado ausente não é zero. Relógio e IDs injetáveis em domínio/testes.
- Configuração por ambiente; segredos em Secret Manager, sem chaves estáticas nem .env versionado. Falhar na inicialização se configuração obrigatória ausente. Timeouts e retry com backoff limitado só quando seguro.
- Erros explícitos e recuperáveis; logs estruturados sem PII, mensagens, prompts ou tokens. Não engolir exceções. Dep nova: justificar manutenção, segurança, licença e impacto mobile.
- Testar comportamento novo/alterado: CT-XX no nome; integração pelo caminho real, prova do efeito; isolamento, concorrência, falha e retry. Mock de IA nas suítes determinísticas. Native Gradle e aparelho físico para permissões/uso/notificação. Não enfraquecer testes para passar.
- Uma feature por vez; contratos/backend antes da tela. Commits por fatia, estado em plano.md, revisão independente e checks. Política vigente do Harness 0afce46: corrigir bloqueantes (spec, regra inegociável, quebra, vulnerabilidade), registrar demais melhorias em pendencias.md; revisão independente e aceite do responsável antes do PR. Divergências de classificação escaladas ao responsável.
- Não apagar dados reais, fazer deploy, merge ou push direto na main, integração ou histórico. Features partem da base configurada; alterações do fluxo e scripts exigem autorização. Não declarar check verde se etapas obrigatórias foram puladas.
