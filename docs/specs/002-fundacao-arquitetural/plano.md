# Plano — 002 Fundação arquitetural do Rootora 2.0

- **Spec:** [spec.md](spec.md) · **Branch:** `feat/002-fundacao-arquitetural` · **Trilha:** crítica
- **Status:** planejado
- **Base e integração:** `main`; a 001 entrou pelo [PR #7](https://github.com/luxthor-sistemas/rootora/pull/7). Referência de leitura do código em [298439c](https://github.com/luxthor-sistemas/rootora/tree/298439c4b7b1c67c14f2cd7fc1180c02b36cccf2).
- **Estimativa:** quatro fatias de 0,5 a 2 dias de trabalho técnico cada, conforme disponibilidade de Android/WSL2.

## Painel (atualize a cada parada)

- **Feito:** escopo, contratos e matriz preparados. Nenhuma fatia implementada.
- **Falta:** fatias 01 a 04.
- **Bloqueios / decisões pendentes:** nenhuma decisão de negócio para implementar após aprovação; o aceite exige evidência do build Android e do fluxo WSL2.
- **Próximo passo exato:** implementar fatia 01.

## Impacto

- **Criar:** `backend/` com entrada HTTP, configuração, logger, scripts e testes; `packages/contracts/` com schemas e geração OpenAPI; `scripts/tests/mobile-layout.test.cjs`, `scripts/tests/android-debug.test.cjs`, `scripts/tests/foundation-checks.test.cjs`, `scripts/tests/wsl-smoke.test.cjs` e `docs/architecture/foundation-local.md`.
- **Mover:** arquivos de app da raiz (`App.tsx`, `index.js`, `app.json`, `src/`, `android/`, `ios/`, `__mocks__/`, `__tests__/`, `Gemfile`, `babel.config.js`, `metro.config.js`, `jest.config.js`, `tsconfig.json`, `.watchmanconfig` e `.bundle/`) para `apps/mobile/`. Identificar configurações relativas e consumidores no mesmo commit de realocação. Criar `apps/mobile/package.json` a partir do manifesto atual do app.
- **Alterar:** `package.json` e `package-lock.json` na raiz para os workspaces e comandos compatíveis.
- **Alterar:** `.github/workflows/harness.yml`, `verify.config.json`, `scripts/android-dev.sh`, `.gitignore`, `README.md` e `AGENTS.md` para checks, caminhos e comandos reais do monorepo.
- **Alterar:** `docs/architecture.md`, `docs/adr/0001-monolito-modular.md`, `docs/adr/0002-monorepo.md` e `docs/adr/0003-stack-backend.md` para registrar o recorte aprovado e o estado conferido após a implementação.
- **Alterar:** `docs/roadmap.md`, `docs/specs/001-remocao-bloqueio/spec.md` e `docs/specs/001-remocao-bloqueio/plano.md` apenas nos metadados da integração já feita. Preservar evidências históricas da 001 e o aceite físico registrado para a 026.
- **Consumidores:** entrypoint Metro/React Native, autolink Gradle e CocoaPods, React Native CLI, Jest e mocks, scripts Android e WSL, CI e verificador do harness. Preservar pontos de entrada da raiz. Consumidores da notificação local seguem com as funções e efeitos em §5.
- **Testes existentes afetados:** a suíte mobile, em especial `apps/mobile/src/native/androidManifest.test.ts`, cujos caminhos dependem do diretório de execução, e `apps/mobile/src/navigation/Entrada.integracao.test.tsx`, `apps/mobile/src/screens/Feature001Medicao.test.tsx` e `apps/mobile/src/services/notifications.test.ts`, que dependem dos mocks e do Jest realocados.
- **Configuração e dados:** somente `HOST` e `PORT` no processo novo. Firebase Hosting, regras e config de emulador usados na 001 seguem resolvendo caminhos na raiz. Nenhuma migração, alteração de identidade Android, assinatura ou publicação.
- **Riscos:** autolink e Metro com dependências instaladas na raiz, caminhos de SDK/keystore ignorados e da configuração nativa local, testes com caminhos absolutos, coleta legada fora de fixture, build CI verde com etapas puladas. Tratar enquanto a fatia correspondente ainda está pequena.

## Matriz de rastreabilidade (CT → teste → evidência)

| CT | Fatia | Arquivo do teste | Entra por | Confere | Evidência |
|---|---|---|---|---|---|
| CT-01 | 01 | `packages/contracts/test/openapi.test.cjs` | Workspace de contratos, gerador da OpenAPI e respostas pelo Fastify real | OpenAPI reproduz o arquivo versionado. Contrato de sucesso e erro aceita as respostas reais, com método, caminho, status, media type e x-request-id documentados. Entradas incompatíveis falham. | |
| CT-02 | 02 | `apps/mobile/src/navigation/Entrada.integracao.test.tsx`, `apps/mobile/src/navigation/HojeStack.test.tsx` | RootNavigator e HojeStack reais com os SDKs simulados e API desligada | As suítes preservam entrada autenticada, acesso voluntário à medição e as ações manuais de foco a partir de Hoje. | |
| CT-03 | 03 | `scripts/tests/android-debug.test.cjs` | `./gradlew :app:assembleDebug :app:testDebugUnitTest :app:processReleaseMainManifest` em `apps/mobile/android`, com fixture Firebase excluída do Git | APK debug mantém `com.luxthorapps.rootora`, manifestos mesclados preservam os critérios da 001 e testes Kotlin executam. Comparação com a base confirma identidade e política de assinatura/configuração da variante release sem usar credenciais de publicação. | |
| CT-04 | 01 | `backend/test/http.test.cjs` | Duas requisições concorrentes `GET /v1/health` ao servidor Fastify real | Dois 200 com corpo literal e correlações distintas, sem acesso a dependência externa. | |
| CT-05 | 01 | `backend/test/http.test.cjs` | Entradas HTTP no Fastify real, incluindo `GET /v1/me`, `HEAD /v1/health`, `GET /v1/health?check=1` e falha induzida no handler de produção | 404, 400 e 500 corretos. HEAD tem 404 e x-request-id, sem corpo. Para respostas com corpo, Problem Details tem campos e textos fixos e não reflete entrada, exceção ou correlação forjada. | |
| CT-06 | 04 | `backend/test/telemetry.test.cjs` | Servidor com destino de log real capturado em teste, com chamadas válidas, erro e entrada sintética identificável | Um registro por chamada, campos permitidos e correlação correta. Nenhum token, UID, corpo, caminho bruto, stack ou envio externo. | |
| CT-07 | 03 | `backend/test/container.test.cjs` | Imagem local com `PORT=18080` e processo direto com configuração ausente, limites e valores inválidos para HOST/PORT | Imagem responde em 18080, execução direta usa 127.0.0.1:8080, valores 1 e 65535 passam na validação e entradas inválidas encerram antes de abrir porta, com a mensagem prevista. Os limites só são validados como configuração, sem depender de abertura privilegiada de porta. | |
| CT-08 | 03 | `scripts/tests/foundation-checks.test.cjs` | Checkout limpo, `npm ci`, jobs/checks e regressão existente da 001 em Auth e Firestore emulados. Caso negativo em checkout descartável sem dependência ou artefato exigido | Instalação com lockfile único. Todos os workspaces verificados e falha explícita no caso negativo. Configuração de Hosting/regras mantém caminhos; a regressão de Auth/Firestore da 001 é executada explicitamente no projeto demo e o build Android usa somente fixture sintética. | |
| CT-09 | 03 | `scripts/tests/wsl-smoke.test.cjs` | `npm start` na raiz e `npm run android:wsl` com ADB e emulador WSL2 | Metro inicia, Gradle gera o APK esperado e ADB instala e abre a atividade existente. App recebe o bundle e registra o componente raiz. Em emulador limpo, a saída de rede em runtime é limitada ao Metro e aos emuladores locais que forem usados. | |
| CT-10 | 04 | `apps/mobile/src/hooks/useLocalNotifications.test.ts` | Hook `useLocalNotifications` e serviço local de produção, com SDKs simulados | Notifee recebe as mesmas chamadas, IDs, canais e gatilhos. As chamadas de telemetria legadas esperadas permanecem no mock; não há novo uso de FCM, Analytics ou Crashlytics. | |
| CT-11 | 02 | `scripts/tests/mobile-layout.test.cjs` | Metro real pela entrada que carrega simultaneamente a entrada de produção do app e o workspace de contratos | Metro resolve e empacota ambos no bundle, sem dependência de módulos Node. | |

Use o ID como início do nome do teste. Registre na coluna **Evidência** o arquivo e a linha com o teste de cada cenário, conforme `rastrear.py`. Quando um CT envolve mais de um cenário, registre a evidência de todos no arquivo correspondente.

## Fatias

### [ ] Fatia 01 · api — Contratos e API de saúde

- **Entrega:** CA-01 (API e OpenAPI), CA-03, CA-04 · **Testes:** CT-01, CT-04, CT-05.
- **Tarefas**
  1. Adicionar `backend/package.json` e `packages/contracts/package.json` aos workspaces da raiz, inicialmente com o app onde está. Usar Node.js 22 LTS com piso 22.11, TypeScript, Fastify 5 e Zod 4. Fixar as versões resolvidas no lockfile. Validar a compatibilidade no próprio check da fatia. Manter scripts e checks atuais do app funcionando durante a transição.
  2. Em `packages/contracts/src/index.ts`, exportar os quatro símbolos da spec, com schemas estritos para os corpos de sucesso e erro. Em `packages/contracts/scripts/generate-openapi.cjs`, gerar OpenAPI 3.1 usando os mesmos schemas e verificar o arquivo versionado `packages/contracts/openapi.json` em CI. Usar a conversão JSON Schema da biblioteca antes de considerar plugin adicional.
  3. Em `backend/src/app.ts` e `backend/src/server.ts`, ligar o Fastify a um único `GET /v1/health` e ao mapeamento dos demais métodos, rotas e erros da spec. Separar a composição da aplicação da abertura do listener para usar ambos no teste real. Definir tipos exportados só para fronteiras consumidas.
  4. Em `backend/src/config.ts`, aplicar a validação de HOST/PORT em §5. Garantir que correlação é criada no servidor e não usar o logger padrão que expõe metadados da requisição. Completar o registro operacional em fatia 04.
  5. Executar CT-04/05 no Fastify construído pelo bootstrap real, simulando apenas a falha interna. Executar CT-01 com schemas de produção e respostas do app HTTP real. Documentar os cabeçalhos de correlação e a exceção explícita para o método HEAD.
- **Pronto quando:** testes HTTP e de contrato passam, OpenAPI reproduzível e check atual do app verde. Nenhuma dependência de serviço externo para a API iniciar.

### [ ] Fatia 02 · mobile — Realocar o app e provar o workspace

- **Entrega:** CA-01 (Metro), CA-02 (regressão) e parte de CA-07 (comandos) · **Testes:** CT-02, CT-11.
- **Tarefas**
  1. Ajustar os metadados de integração da 001 antes de mover arquivos. Marcar a spec 001 como `concluída`, o plano como `concluído` e a linha da 001 no roadmap como `concluída`, pelo merge #7. Fixar a referência histórica da matriz no commit revisado `69d6605` e no PR #7. Preservar as provas físicas na 026 e os caminhos históricos da matriz. Rodar o verificador de todas as specs após realocar os arquivos.
  2. Fazer a realocação em um commit coerente com manifesto e lockfile. Ajustar `apps/mobile/metro.config.js`, `apps/mobile/android/settings.gradle`, `apps/mobile/android/app/build.gradle`, `apps/mobile/ios/Podfile`, configs de Jest/Babel/TypeScript e consumidores da raiz. Conferir resolução de React, Android autolink, Codegen e dependências hoisted a partir dos pontos de entrada reais. Preservar Pods e scripts iOS com a nova raiz, sem certificação de build iOS nesta Android-first.
  3. Preservar `npm start`, `npm run android`, `npm run android:wsl`, `npm run ios`, `npm test`, `npm run lint` e `npm run typecheck` na raiz. Atualizar `scripts/android-dev.sh` juntamente com a mudança de caminho e testar o wrapper localmente. Ajustar `.gitignore` à configuração nativa local e à assinatura nas novas pastas. Garantir que `firebase.json` continue apontando para as regras e o Hosting existentes.
  4. Executar CT-11 em `scripts/tests/mobile-layout.test.cjs` via Metro real com uma entrada de teste que importa a entrada do app e o schema compartilhado, sem introduzir chamada à API nas telas. Aproveitar as jornadas existentes em `apps/mobile/src/navigation/Entrada.integracao.test.tsx` e `apps/mobile/src/navigation/HojeStack.test.tsx` para CT-02, com as fronteiras externas simuladas.
- **Pronto quando:** instalação única, Jest do app e bundle Metro passam. O código mobile inicia com a API desligada e preserva as jornadas verificadas.

### [ ] Fatia 03 · infra — Ambiente local, CI e Android

- **Entrega:** CA-02 (build), CA-06, CA-07 · **Testes:** CT-03, CT-07, CT-08, CT-09.
- **Tarefas**
  1. Criar `backend/Dockerfile` com contexto na raiz e runtime Node.js 22, usando o lockfile para o build. Executar a aplicação compilada e configurar a imagem para escutar em `0.0.0.0` na porta recebida. Em `backend/test/container.test.cjs`, provar o boot em porta não padrão e a rejeição de configuração inválida. A etapa termina na imagem local, sem publicação.
  2. Ajustar `.github/workflows/harness.yml` para `npm ci` na raiz, checks explícitos de lint, typecheck, testes dos três workspaces e OpenAPI, smoke da imagem e job Android debug. Preservar a validação geral das specs, testes do harness e varredura de segredos. Na validação da implementação no PR, chamar `python3 scripts/harness/rastrear.py docs/specs/002-fundacao-arquitetural --final` explicitamente, inclusive sob checkout de PR sem branch local. Integrar aos comandos atuais do harness pela configuração do projeto ou `scripts/check.local.sh` criado para a necessidade. Preservar a verificação de spec e rastreabilidade do harness se houver delegação a script local.
  3. No job Android, preparar configuração Firebase sintética só para verificação, em caminho ignorado. Executar `assembleDebug`, `testDebugUnitTest` e `processReleaseMainManifest` no wrapper movido. Comparar a política de assinatura da variante release na configuração efetiva e conservar o que existe sem usar uma chave de publicação. Cobrar APK, manifesto mesclado e relatórios Kotlin como evidência de CT-03. Inspecionar propriedades da fixture e caminhos com CT-08. Manter configuração, projeto, dados e chaves reais fora do job.
  4. Usar o checkout descartável para a prova negativa de CT-08. Rodar os casos existentes de `apps/mobile/src/screens/Feature001Medicao.test.tsx` com `ROOTORA_TEST_FIREBASE=1`, `firebase.ct08.json` e emuladores Auth/Firestore no projeto `demo-rootora-001`. Rodar a configuração e a prova no mesmo ambiente de execução. Executar `npm start` e `npm run android:wsl` com um AVD dedicado e limpo em WSL2, fixture sintética e tráfego de runtime permitido somente para Metro e eventuais emuladores locais usados. Provar abertura registrada do componente raiz, sem reaproveitar uma instalação com conta ou configuração anteriores. Registrar em CT-09 a evidência de isolamento, saída da execução e versões usadas. Separar esse check de ambiente da suíte CI comum, sem considerar a verificação executada quando WSL2/ADB não estão disponíveis.
  5. Atualizar `README.md`, `AGENTS.md`, `docs/architecture.md` e criar `docs/architecture/foundation-local.md` com instalação, execução, checks, configuração válida e prova isolada. Registrar o recorte aceito dos ADRs 0001 a 0003 com ligação à decisão nesta spec.
- **Pronto quando:** checks de CI, smoke local e Gradle debug passam, e o teste em WSL2 tem evidência registrada. Nenhum build publicado ou ambiente externo provisionado.

### [ ] Fatia 04 · mobile — Fronteira de notificação e logs

- **Entrega:** CA-05, CA-08 · **Testes:** CT-06, CT-10.
- **Tarefas**
  1. Em `apps/mobile/src/services/notifications.ts`, manter a fachada pública de §5 e encapsular as chamadas Notifee como adaptação local, reutilizando a lógica existente. Ajustar testes do serviço e de `useLocalNotifications`. Cobrir permissão, substituição antes de recriar, cópia local, alerta antes/durante/depois das 20:00 e cancelamento em lote conforme a referência da spec. Registrar nos mocks o evento legado de decisão de permissão e conferir que os novos fluxos não fazem outras chamadas aos SDKs de Firebase. Não acrescentar porta de push ou cadastro de token sem consumidor.
  2. Em `backend/src/app.ts`, registrar uma linha estruturada por resposta terminada com o conjunto permitido em RN-04. Normalizar métodos desconhecidos para `OTHER` e caminhos sem rota para `unmatched`. Conservar detalhes técnicos de exceção fora de resposta e de logs da aplicação. Em `backend/test/telemetry.test.cjs`, capturar a saída real da API e comparar os IDs de correlação observáveis e os campos emitidos.
  3. Conferir critérios de isolamento com as suítes da 002 e executar `bash scripts/harness/check.sh completo`. Atualizar matriz, painel e estado das fatias. Preparar a revisão independente de implementação, antes do PR futuro para `main`.
- **Pronto quando:** todos os CTs têm evidência, check completo verde, logs da API confinados à saída local e Notifee segue com o comportamento exercitado pelo app.

## Decisões tomadas na implementação

Nenhuma. Registrar aqui as decisões de execução que preservarem o contrato aprovado.
