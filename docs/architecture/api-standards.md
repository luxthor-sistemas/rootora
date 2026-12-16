# Padrões de API

REST JSON em /v1; OpenAPI gerado/validado a partir de schemas versionados. DTOs compartilháveis sem SDK server-side. Auth Bearer Firebase ID token, App Check quando aplicável, UID somente da sessão. Sem PII em URL ou logs. Validação Zod ou equivalente aprovado; limites de corpo/paginação/strings, campos extras rejeitados em comandos críticos.

## Convenções
GET para leitura, POST para comando/criação, PATCH com versão esperada para edição, DELETE apenas operação autorizada com semântica documentada. Cursor opaco, limit limitado, filtros allowlist. Erros application/problem+json (RFC 9457): type, title, status, code, traceId e detail seguro. 400/422 entrada inválida, 401 sessão, 403 permissão, 404 recurso indisponível (evitar revelar outro UID), 409 conflito, 429 quota/rate, 503 dependência. Não retornar stack.
Idempotency-Key em criação/execução/retry; escopo UID + operação + payload hash, resultado persistido com retenção definida; chave com payload diferente retorna conflito. Transação para efeitos relacionados; integração externa fora da transação e reconciliação quando necessário.

## Rotas conceituais, não implementadas
GET /v1/me; GET /v1/routine?date=...; POST /v1/routine/activities; PATCH /v1/routine/activities/{id}; POST /v1/routine/activities/{id}/complete; GET /v1/insights; POST /v1/screen-time/sync; POST /v1/assistant/messages; POST /v1/assistant/proposals/{id}/approve; POST /v1/feedback; POST /v1/billing/verify; POST /v1/account/deletion. Cada spec define contrato completo, autorização, estados, exemplos e CTs. Webhooks billing autenticados e idempotentes. Health/liveness sem informação sensível.
