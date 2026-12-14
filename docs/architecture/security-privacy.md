# Segurança e privacidade — requisitos de fundação

## Ameaças e controles
| Ameaça | Controle obrigatório |
|---|---|
| BOLA / acesso a outro usuário | ID token validado, UID extraído da sessão, consultas escopadas, testes cross-UID |
| Cliente altera entitlement, quota ou papel | coleções server-only, permissões negadas, verificação server-side |
| Admin SDK bypass de rules | autenticação/autorização explícita em toda operação, service account least privilege |
| Duplicação / concorrência | transação, idempotencyKey, versionamento e teste de retry |
| Segredos / logs | Secret Manager, WIF CI, sem chaves em repo; redaction de mensagens e PII |
| Prompt injection | contexto não confiável, allowlist, schema e autorização determinística |
| Abuso de API/IA | rate limit por UID/IP quando apropriado, quota atômica, caps, App Check como camada complementar |
| Dados no dispositivo | limpar cache de conta no logout, avaliar proteção local e notificações discretas |
| Exclusão parcial | reautenticação antes de job idempotente, retry, registro mínimo e verificação final |

Firebase Auth Google/e-mail; tokens em HTTPS, sem expor service account. Regras Firestore negam por padrão, validam tipos, limites, campos imutáveis e operações; testes em emulador: dono/terceiro/anônimo/campo protegido. Não dar acesso global a admin no cliente. Ações administrativas por identidade e permissão verificadas.

## Privacidade por desenho
Inventário por finalidade: conta (identificação), rotina (planejamento), saúde (voluntária, potencialmente sensível), uso digital (opt-in informado), IA (contexto autorizado), feedback (melhoria), billing (direitos e registros obrigatórios), analytics (minimizado). Determinar base legal, retenção, transferências e fornecedores antes de produção com avaliação jurídica; não tratar aceite genérico como consentimento para tudo. Revogar coleta de uso/saúde e compartilhamento com IA separadamente; explicar impacto, permitir exclusão conforme aplicável. Não coletar acessibilidade, conteúdo de tela, apps de terceiros sem necessidade, dados de crianças como público alvo inicial. Sem inferir condição médica.
Logs/analytics: eventos de produto com atributos mínimos; sem texto livre, dados de saúde, listas de apps, prompts, ID tokens ou e-mail. Push não contém conteúdo íntimo. Não reutilizar dados para publicidade segmentada de saúde ou treinamento sem autorização adequada. Feedback contactAllowed é opcional e não vinculado à nota.
Direitos: consultar/corrigir/excluir dados, exportação conforme necessidade legal, canal de privacidade. Exclusão: reautenticação, confirmação, bloquear novas escritas, job server-side recursivo, tratar dados externos/assinatura separadamente, preservar só obrigação legal justificada. Não cancelar conta ou assinatura automaticamente uma pela outra.

## Gates de release
Reescrever docs/legal, Data Safety e divulgação de Usage Access; validar política de saúde e billing, condições de processamento do provedor IA, retenção e resposta a incidentes. Teste real de manifest merged sem AccessibilityService/interceptação/overlays não necessários; permissão PACKAGE_USAGE_STATS opcional; manter outras permissões somente justificadas. Não afirmar que a remoção resolve alerta bancário sem teste. Não publicar antes de revisão do responsável.
