# Revisão da feature 001 — Remoção do bloqueio de apps

## Rodada 1 — 2026-12-19

- **Tipo:** completa, trilha crítica.
- **Commit:** `32db5e9` · **Base:** `9bb31ea` (`origin/main`).
- **Verificação:** `bash scripts/harness/check.sh completo` verde. Typecheck, lint, 115 suítes Jest (1.106 testes), spec e rastreabilidade final passaram.
- **Veredito:** **BLOQUEADO**.
- **Ensaios físicos:** a decisão registrada no plano deixa a parte física dos CT-01, CT-03, CT-06 e CT-09 para o beta integrado 026. O QA de Android conferiu os manifestos mesclados de debug e release.

### Bloqueantes

1. **A1 [SPEC] — Os erros da medição podem levar dados da conta ao Crashlytics.** `src/hooks/useColetaUsoApps.ts:74` usa uma mensagem genérica, mas `src/hooks/useAuth.ts:28` e `src/services/crashlytics.ts:29` já associaram o UID aos relatórios do SDK. `src/hooks/useConsentimentoAcessoUso.ts:28` e `src/hooks/useResumoRedes.ts:72` também encaminham o erro externo integral. O CT-07 atual verifica a mensagem com o serviço simulado. A seção 6 da spec, RN-05, CA-06 e CT-07 exigem preservar esses dados. Trate as falhas da jornada sem enviar identificadores da conta ou o erro externo ao canal de telemetria. [Referência do Firebase Crashlytics](https://firebase.google.com/docs/reference/android/com/google/firebase/crashlytics/FirebaseCrashlytics).
2. **A2 [SPEC] — Voltar para Hoje pode deixar a coleta sem novo disparo.** `src/hooks/useColetaUsoApps.ts:80` dispara na montagem e no retorno do app ao primeiro plano. `src/navigation/MainTabNavigator.tsx:105` mantém a raiz de Hoje montada quando a pessoa vai a Perfil. Voltar a Hoje não aciona uma coleta se o evento anterior foi ignorado por um lote em andamento ou se falhou durante a divulgação. A seção 4, RN-05, CA-06 e CT-06 pedem que a entrada elegível em Hoje dispare a coleta. Observe o foco da tela e preserve os controles de concorrência, de permissão e de sessão.
3. **A3 [SPEC] — A divulgação pode anunciar recusa antes de receber o resultado do Android.** `src/screens/perfil/DivulgacaoAcessoUsoScreen.tsx:34` marca o retorno antes de `src/hooks/useAcessoUso.ts:20` atualizar a autorização. Na concessão bem-sucedida, a região acessível pode anunciar o estado anterior como se fosse uma recusa. A seção 4, CA-05 e CT-06 distinguem os dois resultados. Aguarde a verificação iniciada no retorno antes de exibir o aviso.
4. **A4 [SPEC] — As evidências de CT-02, CT-03 e CT-04 deixam etapas da jornada sem prova.** `src/navigation/RootNavigator.test.tsx:259` parte de uma sessão já autenticada e simula as telas, sem concluir o onboarding e ir ao Perfil. `src/screens/HomeScreen.test.tsx:186` e `:669` testam a abertura das ações, e `src/screens/MomentoFocoScreen.test.tsx:13` monta o foco isolado, sem provar a jornada de Hoje até o registro da sessão de ajuda e o acesso à edição manual. `src/screens/progress/ProgressoScreen.test.tsx:263` e `:484` separam a preservação do desafio da reflexão e simulam o resumo de redes, sem provar pela tela o consentimento, os quatro dias e a marcação semanal. Exercite as portas e os efeitos descritos nos CT com fixtures e as fronteiras necessárias simuladas.
5. **A5 [SPEC] — As evidências de CT-05, CT-06, CT-07 e CT-08 deixam a integração da medição sem prova.** `src/screens/perfil/RotinaPerfilScreen.test.tsx:218`, `src/screens/perfil/DivulgacaoAcessoUsoScreen.test.tsx:76` e `src/hooks/useConsentimentoAcessoUso.test.ts:46` verificam partes do CT-05 isoladamente, sem passar por Perfil, Rotina e divulgação. `src/hooks/useConsentimentoAcessoUso.test.ts:23` e `src/hooks/useColetaUsoApps.test.ts:104` não percorrem a concessão seguida da navegação para Hoje (CT-06). `src/hooks/useColetaUsoApps.test.ts:118` e `:62` montam o hook fora da Home (CT-07 e CT-08). A evidência separada no emulador comprova as regras, enquanto a troca de sessão da Home com Firebase de teste ainda precisa ser evidenciada. Exercite as jornadas pela navegação e pela Home, simule a borda Android e use contas sintéticas no emulador para a fronteira Auth/Firestore do CT-08.

### Cobertura

- **Conformidade:** 8 CA examinados. CA-01 e CA-08 têm evidência para a parte que cabe nesta etapa e conservam a ressalva física do plano. CA-02 a CA-07 têm bloqueantes vinculados à implementação ou à evidência dos CT.
- **Risco Android e ponte:** QA crítico, 22 arquivos e 2.852 linhas. Manifesto, entrada e ponte (6 arquivos e 121 linhas), remoções e compatibilidade (16 arquivos e 2.731 linhas). Sem bloqueantes nesse grupo.
- **Risco em autenticação, permissões, foco e medição:** QA crítico, 10 arquivos e 412 linhas. Bloqueantes A1, A2 e A3. As regras existentes vinculam perfil e agregados ao UID autenticado.
- **Risco no restante do JavaScript:** QA crítico, 67 arquivos e 6.629 linhas, incluindo arquivos com interfaces compartilhadas entre grupos. Domínio, ferramentas e serviços (10 arquivos e 1.472 linhas), componentes e navegação (18 e 1.123), hooks e telas mantidas (25 e 1.450), telas removidas (14 e 2.584). O QA corroborou A1 no Progresso.

### Correções da rodada 1

- **A1:** a coleta, o consentimento e a atualização do resumo tratam a falha localmente, preservando o aviso existente nas telas que o exibiam. Em `src/hooks/useColetaUsoApps.test.ts:154`, vermelho: esperava zero chamadas ao Crashlytics e recebeu uma; a suíte de consentimento e a de resumo também conferem a ausência de envio após as falhas tratadas.
- **A2:** a coleta depende do foco de Hoje e aguarda o lote anterior da mesma conta antes de reagir a um novo foco. O lote anterior cancela o trabalho que ainda não enviou. Em `src/hooks/useColetaUsoApps.test.ts:52`, vermelho: esperava duas coletas e recebeu uma. Em `src/hooks/useColetaUsoApps.test.ts:62`, vermelho: esperava uma leitura durante a gravação anterior e recebeu duas.
- **A3:** a divulgação aguarda a revalidação da permissão antes do aviso. Em `src/screens/perfil/DivulgacaoAcessoUsoScreen.test.tsx:95`, vermelho: a consulta ainda estava pendente, mas a tela já exibia o aviso.
- **A4:** os testes integrados entram pela última etapa do onboarding, pela Home nos dois caminhos de foco e pela tela de Progresso até reflexão, desafio e detalhe. CT-02 usa a prova separada do slide final do tutorial. CT-03 usa a prova separada da edição manual. A cobertura adicionada é evidência do comportamento existente. Os ensaios físicos permanecem no beta 026.
- **A5:** a navegação real até a divulgação está em `src/navigation/Entrada.integracao.test.tsx`. `src/screens/Feature001Medicao.test.tsx` usa uma stack de teste com divulgação e Home reais para provar gravação, retorno do Android simulado e coleta. A mesma suíte prova eventos e troca de sessão pela Home. Dois casos opcionais ligaram a Home aos emuladores Auth e Firestore por um adaptador HTTP de teste, com e sem consentimento de B, e confirmaram o isolamento dos documentos de A. A cobertura adicionada é evidência de integração, acompanhada dos testes vermelhos de comportamento de A1 a A3.

Para repetir o CT-08 em ambiente local, inicie `firebase emulators:start --only auth,firestore --project demo-rootora-001 --config firebase.ct08.json` e execute `ROOTORA_TEST_FIREBASE=1 npm test -- --runInBand --runTestsByPath src/screens/Feature001Medicao.test.tsx -t 'Auth e documentos'`. Os dois casos passaram contra os emuladores com as regras do repositório.

## Rodada 2 — 2026-12-21

- **Tipo:** confirmação independente da rodada de correção, trilha crítica.
- **Commit:** `84add2a` · **Rodada anterior:** `32db5e9` · **Base:** `9bb31ea` (`origin/main`).
- **Verificação:** `bash scripts/harness/check.sh completo` verde com 118 suítes Jest e 1.122 testes. Os dois casos opcionais do CT-08 passaram em Auth/Firestore emulados, por meio do adaptador HTTP de teste.
- **Veredito:** **BLOQUEADO**.

### Confirmação dos achados

1. **A1 CORRIGIDO** — os três caminhos indicados tratam as falhas sem envio ao Crashlytics. Os testes verificam a ausência do envio nos pontos anteriormente afetados.
2. **A2 CORRIGIDO** — voltar a Hoje dispara a coleta em foco. Uma coleta já iniciada para o mesmo UID termina antes de a nova começar, e as verificações de sessão e autorização continuam antes da escrita.
3. **A3 PENDENTE [SPEC]** — em `src/hooks/useAcessoUso.ts:20`, a checagem inicial e as checagens de retorno compartilham o mesmo indicador de carregamento. Uma resposta anterior com acesso desligado pode terminar enquanto a consulta atual ainda aguarda, limpar o indicador e fazer a divulgação anunciar a recusa antes do resultado atual (`src/screens/perfil/DivulgacaoAcessoUsoScreen.tsx:52`). A ponte também pode rejeitar a consulta em `android/app/src/main/java/com/luxthorapps/rootora/RootoraUsoAppsModule.kt:38` sem tratamento no hook. O teste `src/screens/perfil/DivulgacaoAcessoUsoScreen.test.tsx:95` fixa o indicador e não reproduz essas condições. Associar o estado à consulta mais recente, tratar a falha localmente e provar a ordem de respostas com a tela e o hook reais (CA-05 e CT-06).
4. **A4 CORRIGIDO** — o QA confirmou as provas integradas de onboarding até Perfil, dos dois caminhos de foco até a gravação e de Progresso com reflexão, detalhe e desafio legado (CT-02 a CT-04).
5. **A5 PENDENTE [SPEC]** — `src/screens/Feature001Medicao.test.tsx:39` fixa `useIsFocused` em verdadeiro. O CT-06 em `:303` usa uma stack de teste que monta Hoje ao sair da divulgação, sem provar o retorno pela navegação real para uma Home já montada. No CT-07 em `:141`, a espera por uma chamada a `temAcessoUso` pode aproveitar uma chamada anterior ao retorno e encerrar antes de a revogação ser verificada. Exercitar a mudança real de aba mantendo a Home montada e aguardar uma verificação exclusiva do retorno.

- **Conformidade:** QA confirmou os CT-02 a CT-08. Pendem as provas descritas nos CT-06 e CT-07. Os ensaios físicos seguem para o beta 026.
- **Risco:** QA crítico examinou 7 arquivos e 73 linhas de produção/configuração no diff da correção, além dos testes, e confirmou A1 e A2. A3 permanece pendente.
- **Aceite e PR:** aguardam a decisão do responsável sobre os bloqueantes pendentes após a confirmação.

### Correções autorizadas após a rodada 2

- **Decisão do responsável em 2026-12-21:** corrigir A3 e A5 e executar novamente a revisão independente.
- **A3:** somente a consulta de permissão mais recente pode atualizar a divulgação. Uma rejeição encerra a verificação sem apresentar o aviso de recusa, e o próximo retorno ao app pode consultar a ponte novamente. Em `src/screens/perfil/DivulgacaoAcessoUso.integracao.test.tsx:14`, vermelho antes da correção: a resposta antiga encerrou o carregamento, e a tela apresentou o aviso enquanto a resposta mais recente ainda estava pendente. A suíte passa pela tela e pelo hook reais e cobre também falha e recuperação da ponte.
- **A5:** o CT-06 percorre a navegação de produção em `src/navigation/Entrada.integracao.test.tsx:50`. A coleta permanece parada em Perfil após a concessão e grava os agregados ao retornar a Hoje já montada. Vermelho por perturbação do foco: esperava zero leituras em Perfil e recebeu uma. O CT-07 em `src/screens/Feature001Medicao.test.tsx:136` zera a contagem antes do retorno e aguarda a consulta da revogação. Vermelho por perturbação da permissão de retorno: esperava zero leituras e recebeu uma.

## Rodada 3 — 2026-12-21

- **Tipo:** confirmação independente das correções autorizadas, trilha crítica.
- **Commit de código:** `69d6605` · **Rodada anterior:** `84add2a` · **Base:** `9bb31ea` (`origin/main`).
- **Verificação:** `bash scripts/harness/check.sh completo` verde com 119 suítes Jest e 1.123 testes. Os dois casos do CT-08 também passaram em Auth/Firestore emulados após repetir a execução que excedeu o tempo limite na inicialização.
- **Veredito:** **APROVADO**.

### Confirmação dos achados

1. **A3 CORRIGIDO** — o QA crítico confirmou que o hook publica somente o resultado da consulta mais recente, descarta respostas após desmontagem e encerra o carregamento em caso de falha. A divulgação exibe recusa somente quando o Android confirma o acesso desligado. O teste usa a tela e o hook reais e cobre resposta obsoleta, rejeição e recuperação (`src/hooks/useAcessoUso.ts:25`, `src/screens/perfil/DivulgacaoAcessoUsoScreen.tsx:52`, `src/screens/perfil/DivulgacaoAcessoUso.integracao.test.tsx:14`).
2. **A5 CORRIGIDO** — o QA confirmou o retorno por RootNavigator, MainTabNavigator e PerfilStack de produção até a Home já montada. O CT-06 verifica a ordem do registro e da abertura dos ajustes, a ausência de coleta em Perfil e os agregados da janela de sete dias. O CT-07 aguarda uma consulta de permissão feita após o evento de retorno (`src/navigation/Entrada.integracao.test.tsx:50`, `src/screens/Feature001Medicao.test.tsx:136`).

- **Conformidade:** QA confirmou os CT-05 a CT-08 no escopo de A5. Os oito CA foram examinados ao longo da revisão. As provas em aparelho físico dos CT-01, CT-03, CT-06 e CT-09 seguem para o beta 026, conforme decisão registrada.
- **Risco:** QA crítico confirmou A3 em 2 arquivos de produção e 46 linhas alteradas, além dos testes associados. A1, A2 e A4 já estavam corrigidos na rodada anterior. Nenhum bloqueante novo.
- **Aceite:** abertura do PR para `main` autorizada pelo responsável em 2026-12-21. Os ensaios físicos já adiados continuam previstos para o beta 026.
