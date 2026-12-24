# 002 — Fundação arquitetural do Rootora 2.0

- **Status:** aprovada
- **Aprovação:** Lucas, 2026-12-23
- **Trilha:** crítica
- **Data:** 2026-12-21
- **Branch:** `feat/002-fundacao-arquitetural`, a partir da `main`, com PR futuro para `main`.
- **Dependência:** 001 — Remoção do bloqueio de apps, integrada na `main` pelo [PR #7](https://github.com/luxthor-sistemas/rootora/pull/7).

## 1. Objetivo

Lucas hoje mantém o app React Native, o código Android e a automação juntos na raiz. A 003 precisa de uma API executável e de contratos verificáveis, e a 004 precisa de um app que continue compilando. A 002 entrega uma base que permite instalar, compilar e testar esses componentes num checkout limpo, preservando a identidade do app, as jornadas atuais e a remoção de bloqueio já integrada.

## 2. Escopo

**Inclui**

- Monorepo npm com três workspaces, lockfile único e realocação do app sem reorganização interna de módulos.
- Monólito modular Node.js/TypeScript com Fastify, rota de saúde, erros padronizados, contrato compartilhado e OpenAPI validada.
- Inicialização local, imagem executável localmente compatível com Cloud Run e verificações de CI sem acesso a serviços do Rootora.
- Fronteira de notificação local sobre o serviço Notifee existente e saída operacional estruturada da API.

**Não inclui**

- Autenticação ou operações de conta na API, acesso a Firestore, novos dados e mudanças de regras, índices, exclusão ou consentimento. Esses trabalhos dependem da 003 e das specs de cada domínio.
- Telas, navegação nova, reorganização por domínio, mudanças de permissões ou remoção de streak. A 004 e as specs de produto cobrem as mudanças dessas jornadas.
- Provisionamento, credenciais, deploy, distribuição Android, mudança de assinatura ou publicação. A 002 valida a fundação local e em CI. A entrada da aplicação em homologação e em produção tem aprovação própria.
- Novos eventos em Analytics/Crashlytics, ativação de coleta, novos agendamentos ou envio push. Preferências, agendamento e proatividade são cobertos por suas specs.

## 3. Regras de negócio

| ID | Regra | Fonte |
|---|---|---|
| RN-01 | Uma instalação `npm ci` na raiz prepara `apps/mobile`, `backend` e `packages/contracts` com um lockfile. Preservar os comandos de desenvolvimento atuais na raiz e a resolução do contrato pelos pontos de entrada reais do app e da API. O pacote de contratos deve funcionar sem SDK de servidor nem módulos nativos do Node no bundle mobile. | [Roadmap 002](../../roadmap.md), [ADR-0002](../../adr/0002-monorepo.md), [workspaces npm](https://docs.npmjs.com/cli/v11/using-npm/workspaces/) |
| RN-02 | A realocação preserva a identidade Android `com.luxthorapps.rootora`, o componente de entrada `raizApp`, as permissões, os fluxos nativos e JS que passaram na 001, a assinatura e configuração de publicação, além dos consumidores existentes do Firebase. As URLs legais, o caminho público do Hosting e a resolução das regras atuais permanecem válidos. O app pode abrir e executar suas jornadas atuais com a nova API desligada. | [Arquitetura](../../architecture.md), [ADR-0004](../../adr/0004-firebase-identidade-dados.md), [spec 001](../001-remocao-bloqueio/spec.md), [configuração Firebase](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/firebase.json) |
| RN-03 | **SEG-09 e SEG-13.** Qualquer cliente, inclusive anônimo, pode chamar `GET /v1/health`. É a única operação HTTP exposta pela 002. A rota não aceita parâmetros de consulta. O corpo de sucesso informa exclusivamente que o processo responde, sem consultar dependências, abrir sessão, ler conta, acessar banco ou expor configuração. O contrato de respostas em §5 tem uma fonte de schema compartilhada e a OpenAPI é derivada dela. | [ADR-0001](../../adr/0001-monolito-modular.md), [ADR-0003](../../adr/0003-stack-backend.md), [padrões de API](../../architecture/api-standards.md), [roadmap 002](../../roadmap.md) |
| RN-04 | **SEG-13.** Erros da API retornam o envelope e textos de §5. A API gera a correlação de cada requisição no servidor e usa o mesmo valor no erro e no registro operacional correspondente. O registro novo é JSON na saída local do processo com apenas nível, correlação, método HTTP reconhecido, rota normalizada e status, sem cabeçalhos da requisição, caminho bruto, corpo, credenciais, UID, stack trace ou dados pessoais. Nenhum exportador é ativado. | [Padrões de API](../../architecture/api-standards.md), [segurança e privacidade](../../architecture/security-privacy.md), [analytics](../../product/analytics.md), [RFC 9457](https://www.rfc-editor.org/rfc/rfc9457.html) |
| RN-05 | Os checks locais e de CI usam fixtures ou mocks, sem credenciais, contas ou acesso a projetos do Rootora. O smoke WSL usa um emulador limpo com saída de rede restrita aos destinos de teste locais durante a execução do app. A API valida a configuração no boot e funciona sem Firebase. A imagem para smoke test liga a API à porta configurada via `PORT`; a execução direta usa loopback por padrão. O projeto de homologação, a região e as credenciais de cloud não são vinculados nessa entrega. | [ADR-0005](../../adr/0005-cloud-run.md), [ADR-0012](../../adr/0012-ambientes-cicd.md), [infraestrutura](../../architecture/infrastructure.md), [contrato Cloud Run](https://docs.cloud.google.com/run/docs/container-contract) |
| RN-06 | Os checks obrigatórios da 002 executam instalação, lint, typecheck, Jest, testes HTTP e de contratos, smoke da imagem e build debug/testes nativos Android. Ausência de dependência ou de artefato obrigatório falha o respectivo check. O CI rastreia a spec 002 explicitamente mesmo quando o checkout do PR não está em uma branch local. Validar o comando WSL em emulador e registrar a evidência antes do PR. | [Estratégia de testes](../../architecture/testing-strategy.md), [CI atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/.github/workflows/harness.yml), [script WSL atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/scripts/android-dev.sh) |
| RN-07 | A fronteira local de notificações mantém as operações já existentes de permissão, agendamento, cancelamento e alerta de risco, com o adaptador Notifee, os IDs, horários, mensagens e comportamento atuais. A 002 não adiciona emissor remoto, nem altera os fluxos existentes de Firebase Analytics e Crashlytics. Nos testes da 002, o SDK legado fica simulado ou sem acesso externo. | [Roadmap 002](../../roadmap.md), [notificações](../../product/notifications.md), [analytics](../../product/analytics.md), [serviço atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/src/services/notifications.ts), [analytics atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/src/services/analytics.ts), [Crashlytics atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/src/services/crashlytics.ts) |

## 4. Estados e transições

Sem estado de negócio. A API passa de inicializando para disponível após validar a configuração e abrir a porta. Configuração inválida encerra o processo com código diferente de zero antes de abrir a porta. Chamadas de saúde são independentes e não alteram estado.

## 5. Dados e contratos

**HTTP**

| Entrada | Status e conteúdo |
|---|---|
| `GET /v1/health`, sem corpo nem parâmetros de negócio | `200 application/json`, exatamente `{"status":"ok"}`. O cabeçalho para correlação é `x-request-id`, gerado nesta API. |
| Rota ou método sem operação registrada, inclusive `GET /v1/me` (exceto a regra de HEAD abaixo) | `404 application/problem+json`, `code: "ROUTE_NOT_FOUND"`, `title: "Rota indisponível"`, `detail: "Rota indisponível."` |
| Falha inesperada durante requisição | `500 application/problem+json`, `code: "INTERNAL_ERROR"`, `title: "Erro interno"`, `detail: "Não foi possível atender à solicitação."` |
| `HEAD` em qualquer caminho | `404`, com `x-request-id` gerado pelo servidor e sem corpo. |
| `GET /v1/health` com qualquer parâmetro de consulta | `400 application/problem+json`, `code: "INVALID_REQUEST"`, `title: "Requisição inválida"`, `detail: "Requisição inválida."`. Erro de conexão anterior ao HTTP da aplicação fica a cargo da plataforma. |

- O contrato de erro tem apenas `type` (respectivamente `urn:rootora:problem:route-not-found`, `urn:rootora:problem:internal-error` e `urn:rootora:problem:invalid-request`), `title`, `status` (inteiro), `code`, `traceId` e `detail`. O valor de `traceId` é o mesmo de `x-request-id` e do log quando houver erro. Ignorar qualquer valor de correlação fornecido pelo cliente. O schema da consulta é um objeto vazio estrito. Parâmetros da consulta e cabeçalhos extras não são refletidos nem logados. O corpo de requisição não faz parte do contrato. Erros de parsing que chegam ao tratador da aplicação conservam o status 4xx indicado pelo Fastify e usam os campos fixos de `INVALID_REQUEST`; rejeições da conexão anteriores ao Fastify ficam a cargo da plataforma.
- `@rootora/contracts` exporta `HealthResponseSchema`, `ProblemDetailsSchema` e os tipos `HealthResponse` e `ProblemDetails`, sem dependência de Fastify ou Firebase. OpenAPI 3.1 versionada, gerada a partir dos mesmos schemas. Nenhuma rota de documentação pública. Uma entrada de teste do Metro carrega o pacote e a entrada de produção do app no mesmo bundle. Nenhuma tela ou jornada chama o healthcheck.
- O serviço local mobile preserva as funções `solicitarPermissao(): Promise<void>`, `agendarLembreteDiario(horario: string): Promise<void>`, `cancelarLembreteDiario(): Promise<void>`, `avaliarNecessidadeAlertaRisco(essencialConcluida: boolean): Promise<void>` e `cancelarTodasNotificacoes(): Promise<void>`, com efeitos e rejeições existentes. A referência é a versão na [base 298439c](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/src/services/notifications.ts). O canal é `lembretes-rootora`; o lembrete `lembrete-diario` é cancelado antes de ser recriado para a próxima ocorrência em horário local e repete diariamente. O alerta `risco-streak-<data-civil-ISO>` cancela sempre o agendamento anterior do dia. Só recria se a tarefa essencial estiver pendente e o horário local for anterior às 20:00. Preservar os textos, o reforço sorteado e a operação de cancelamento em lote da referência.
- **Dados que já existem:** nenhuma migration, exclusão ou nova gravação do backend. Identidade do app, configuração publicada e dados locais e remotos seguem utilizáveis pelo código existente.
- **Configuração nova:** `HOST` usa `127.0.0.1` por padrão. A imagem usa `0.0.0.0`; somente esses dois valores são válidos. `PORT` é um inteiro decimal de 1 a 65535 e usa `8080` se ausente. Valor fornecido vazio ou inválido encerra o boot antes de escutar, com mensagem fixa `"Configuração da API inválida."` e sem ecoar o valor. Nenhum segredo ou campo de configuração Firebase é exigido pela API.

## 6. Permissões e dados sensíveis

- **Quem pode fazer o quê:** qualquer cliente pode verificar a saúde do processo. A API não expõe recursos de usuário nem operações autenticadas nesta entrega (RN-03).
- **Isolamento:** o processo da API não abre conexão com armazenamento ou provedores. Ambientes de teste não usam Firebase do Rootora (RN-05).
- **Dados pessoais/sensíveis:** o novo processo não coleta ou persiste dados pessoais. Os registros operacionais seguem RN-04. A gestão dos dados e as permissões dos fluxos legados permanecem no app; nenhuma regra nova de retenção ou exportação é introduzida.

| Ameaça | Controle |
|---|---|
| Cliente anônimo ou autenticado tenta acessar uma conta | RN-03 e CA-04. Não existem recursos ou rotas de conta nesta feature. |
| Chamadas simultâneas se misturam ou disparam escrita | RN-03, RN-04, CA-03. Operação sem efeito persistente e correlação independente. |
| Token, UID, corpo, path ou exceção expostos em log | RN-04, CA-04 e CA-05. padrão: SEG-26 e SEG-27. |
| SDK, configuração de teste ou build acessa produção | RN-05, RN-07 e CA-06. padrão: SEG-25 e SEG-29. |
| Resposta de erro revela detalhes internos | RN-04 e CA-04. padrão: SEG-27. |
| Rotinas sem sessão acessam o banco | RN-03. Nenhum job, webhook ou ator de sistema é criado. |

## 7. Telas

Sem tela.

## 8. Critérios de aceite

- **CA-01 (instalação e contrato):** Dado um checkout limpo, quando se instala na raiz e se compilam os consumers com suas entradas reais, então a instalação tem um lockfile e backend e Metro resolvem o contrato compartilhado. A especificação OpenAPI gerada coincide com a versão em Git. (RN-01, RN-03)
- **CA-02 (regressão mobile):** Dado o app realocado e a API desligada, quando os checks existentes do app e o build Android debug rodam, então o app mantém componente de entrada, pacote e manifesto esperados pela 001 e as jornadas simuladas continuam passando. (RN-01, RN-02, RN-06)
- **CA-03 (saúde):** Dado o servidor iniciado sem SDK ou credencial de Firebase, quando clientes anônimos consultam `GET /v1/health` simultaneamente, então cada resposta é `200`, com `{"status":"ok"}` e correlação própria, sem acessar rede externa ou banco. (RN-03, RN-04, RN-05)
- **CA-04 (erros HTTP):** Dadas uma rota de conta inexistente, uma consulta com parâmetro extra ou uma falha interna simulada, quando atingem a fronteira HTTP, então cada caso recebe o código e envelope de §5 com `"Rota indisponível."`, `"Requisição inválida."` ou `"Não foi possível atender à solicitação."`, respectivamente. A correlação é criada pelo servidor e os dados de entrada e a exceção não são expostos. (RN-03, RN-04)
- **CA-05 (telemetria local):** Dadas uma chamada válida e outras com erros e valores sintéticos identificáveis, quando se captura a saída real da API, então cada chamada produz um registro operacional com os campos de RN-04. A saída não contém os valores de entrada, stack trace ou exportação externa. (RN-04)
- **CA-06 (ambientes e configuração):** Dada a imagem local sem credenciais, quando se informa uma porta válida e o serviço é consultado nessa porta, então o healthcheck responde. Se `HOST` ou `PORT` forem inválidos, o processo encerra antes de escutar e emite `"Configuração da API inválida."`. O build de CI usa configuração Firebase sintética, enquanto o Hosting e as regras existentes mantêm suas referências. (RN-02, RN-05, RN-06, RN-07)
- **CA-07 (verificações obrigatórias):** Dado um checkout limpo, quando o CI e os comandos da raiz rodam, então o check cobre os três workspaces e o job Android executa explicitamente o Gradle. Falta de dependência ou artefato obrigatório falha a respectiva etapa. Em WSL2, o comando existente compila, instala e abre o app no emulador com Metro configurado. (RN-01, RN-02, RN-06)
- **CA-08 (notificação local):** Dadas as jornadas atuais e um SDK Notifee simulado, quando o app pede permissão, agenda, substitui ou cancela seus lembretes e alertas atuais, então o adaptador executa os efeitos existentes e o mock registra somente as chamadas de telemetria legadas esperadas, como a decisão de permissão, sem novo uso de FCM, Analytics ou Crashlytics. (RN-07)

## 9. Cenários de teste

| CT | CA | Cenário | Entra por | Confere |
|---|---|---|---|---|
| CT-01 | CA-01 | Contrato e OpenAPI | Workspace de contratos, gerador da OpenAPI e respostas pelo Fastify real | OpenAPI reproduz o arquivo versionado. Contrato de sucesso e erro aceita as respostas reais, com método, caminho, status, media type e x-request-id documentados. Entradas incompatíveis falham. |
| CT-02 | CA-02 | Regressão de jornadas | RootNavigator e HojeStack reais com os SDKs simulados e API desligada | As suítes preservam entrada autenticada, acesso voluntário à medição e as ações manuais de foco a partir de Hoje. |
| CT-03 | CA-02, CA-06, CA-07 | Build Gradle e manifesto mesclado | `./gradlew :app:assembleDebug :app:testDebugUnitTest :app:processReleaseMainManifest` em `apps/mobile/android`, com fixture Firebase excluída do Git | APK debug mantém `com.luxthorapps.rootora`, manifestos mesclados preservam os critérios da 001 e testes Kotlin executam. Comparação com a base confirma identidade e política de assinatura/configuração da variante release sem usar credenciais de publicação. |
| CT-04 | CA-03 | Saúde anônima em paralelo | Duas requisições concorrentes `GET /v1/health` ao servidor Fastify real | Dois 200 com corpo literal e correlações distintas, sem acesso a dependência externa. |
| CT-05 | CA-04 | Erros HTTP e exposição | Entradas HTTP no Fastify real, incluindo `GET /v1/me`, `HEAD /v1/health`, `GET /v1/health?check=1` e falha induzida no handler de produção | 404, 400 e 500 corretos. HEAD tem 404 e x-request-id, sem corpo. Para respostas com corpo, Problem Details tem campos e textos fixos e não reflete entrada, exceção ou correlação forjada. |
| CT-06 | CA-05 | Logs reais | Servidor com destino de log real capturado em teste, com chamadas válidas, erro e entrada sintética identificável | Um registro por chamada, campos permitidos e correlação correta. Nenhum token, UID, corpo, caminho bruto, stack ou envio externo. |
| CT-07 | CA-06 | Smoke da imagem e configuração inválida | Imagem local com `PORT=18080` e processo direto com configuração ausente, limites e valores inválidos para HOST/PORT | Imagem responde em 18080, execução direta usa 127.0.0.1:8080, valores 1 e 65535 passam na validação e entradas inválidas encerram antes de abrir porta, com a mensagem prevista. Os limites só são validados como configuração, sem depender de abertura privilegiada de porta. |
| CT-08 | CA-01, CA-06, CA-07 | Instalação e CI, incluindo falha obrigatória | Checkout limpo, `npm ci`, jobs/checks e regressão existente da 001 em Auth e Firestore emulados. Caso negativo em checkout descartável sem dependência ou artefato exigido | Instalação com lockfile único. Todos os workspaces verificados e falha explícita no caso negativo. Configuração de Hosting/regras mantém caminhos; a regressão de Auth/Firestore da 001 é executada explicitamente no projeto demo e o build Android usa somente fixture sintética. |
| CT-09 | CA-07 | Desenvolvimento Android e WSL | `npm start` na raiz e `npm run android:wsl` com ADB e emulador WSL2 | Metro inicia, Gradle gera o APK esperado e ADB instala e abre a atividade existente. App recebe o bundle e registra o componente raiz. Em emulador limpo, a saída de rede em runtime é limitada ao Metro e aos emuladores locais que forem usados. |
| CT-10 | CA-08 | Efeitos do lembrete local | Hook `useLocalNotifications` e serviço local de produção, com SDKs simulados | Notifee recebe as mesmas chamadas, IDs, canais e gatilhos. As chamadas de telemetria legadas esperadas permanecem no mock; não há novo uso de FCM, Analytics ou Crashlytics. |
| CT-11 | CA-01 | Resolução do contrato no bundle | Metro real pela entrada que carrega simultaneamente a entrada de produção do app e o workspace de contratos | Metro resolve e empacota ambos no bundle, sem dependência de módulos Node. |

## 10. Decisões do esclarecimento

| Pergunta | Decisão | Fonte |
|---|---|---|
| Qual branch recebe a implementação? | Criar a feature a partir da `main` que contém a 001. O PR futuro da 002 tem `main` como destino. Esta decisão tem alcance de 002. | Decisão do responsável em 2026-12-21. |
| Quanto da arquitetura-alvo entra agora? | Monólito de um processo, realocação mobile, API de saúde, contrato e ambiente local. Manter Hosting/regras na raiz durante a fundação. O suporte a containers não provisiona cloud. | Roadmap 002, arquitetura e ADRs 0001, 0002, 0003, 0005 e 0012. |
| Qual runtime e runner? | Node.js 22 LTS com piso 22.11, já usado no CI. Fastify 5 e Zod 4, com versões fixadas pelo lockfile e compatibilidade validada no primeiro check. Testes da API com `node:test` sobre código compilado e `Fastify.inject()`. Mobile mantém Jest. | [Manifesto atual](https://github.com/luxthor-sistemas/rootora/blob/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2/package.json), [estratégia de testes](../../architecture/testing-strategy.md), [Node.js LTS](https://nodejs.org/en/about/previous-releases), [testes Fastify](https://fastify.dev/docs/latest/Guides/Testing/). |
| Quais decisões de arquitetura a aprovação ratifica? | ADRs 0001–0003 no recorte da fundação descrita aqui. A configuração futura do Firebase, a infraestrutura remota e a estratégia global de branches continuam em suas decisões próprias. | ADRs 0001–0005 e 0012, decisão do responsável sobre a branch da 002 em 2026-12-21. |
