# Plano — 001 Remoção do bloqueio de apps

- **Spec:** [spec.md](./spec.md) · **Branch:** `feat/001-remocao-bloqueio` · **Trilha:** crítica
- **Status:** implementado, aguardando revisão
- **Base de leitura:** `main` no commit `9bb31eada6172a7d1d4ca3482441ea49fcc0506a`. O código Android/JS analisado coincide com `release/rootora-2.0` no commit `55a7046ac48e3a3c5bbc5d40aec4645d12df8583`. Conferir a base de integração ao iniciar.

## Painel (atualize a cada parada)

- **Feito:** três fatias implementadas, manifestos mesclados debug/release conferidos e correções de revisão com provas de integração. Auth e Firestore emulados verificados na troca de conta da Home.
- **Falta:** decisão sobre os bloqueantes da confirmação independente e ensaios em aparelho físico no beta integrado da feature 026.
- **Bloqueios / decisões pendentes:** A3 e A5 ficaram pendentes na confirmação. A coleta ponta a ponta e a atualização com dados legados aguardam a validação final em Android físico.
- **Próximo passo exato:** registrar em `revisao.md` a decisão do responsável sobre A3 e A5. Levar os cenários físicos pendentes da matriz à validação integrada da 026.

## Impacto

- **Criar:** `android/app/src/main/java/com/luxthorapps/rootora/RootoraUsoAppsPackage.kt`, registrando apenas a ponte de uso. Registrar a evidência Android e Firebase nesta matriz e no resultado da revisão.
- **Alterar:** `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/java/com/luxthorapps/rootora/MainApplication.kt`, `android/app/src/main/java/com/luxthorapps/rootora/MainActivity.kt`, `android/app/src/main/java/com/luxthorapps/rootora/RootoraUsoAppsModule.kt`, `index.js` e `src/native/UsoApps.ts` — separar registro de uso e retirar entradas nativas legadas.
- **Alterar:** `src/hooks/useColetaUsoApps.ts`, `src/screens/perfil/DivulgacaoAcessoUsoScreen.tsx`, `src/screens/perfil/RotinaPerfilScreen.tsx`, `src/hooks/useRotina.ts` — manter dupla autorização, acesso existente e edição manual desacoplada.
- **Alterar:** `src/navigation/RootNavigator.tsx`, `src/navigation/MainTabNavigator.tsx`, `src/navigation/PerfilStack.tsx`, `src/navigation/HojeStack.tsx`, `src/screens/tutorial/TutorialScreen.tsx`, `src/components/tour/tourSteps.ts`, `src/screens/HomeScreen.tsx`, `src/screens/perfil/PerfilScreen.tsx`, `src/screens/MomentoFocoScreen.tsx`, `src/screens/intercept/SessaoFocoScreen.tsx`, `src/screens/intercept/TravadoFlowScreen.tsx`, `src/hooks/useFocusSession.ts` — limpar navegação, efeitos e referências a bloqueio sem perder os fluxos voluntários.
- **Alterar:** `src/navigation/ProgressoStack.tsx`, `src/screens/progress/ProgressoScreen.tsx`, `src/components/progress/DayDetailSheet.tsx`, `src/components/progress/ReflexaoSemanalSheet.tsx`, `src/hooks/useResumoRedes.ts`, `src/hooks/useDayDetail.ts`, `src/domain/resumoRedes.ts`, `src/services/firestore.ts` — remover superfícies e escritas dependentes, preservar leitura de históricos independentes.
- **Remover:** componentes, hooks, preferências, recebedores, serviços, alarmes, eventos analíticos e citações exclusivas do bloqueio que ficarem sem consumidores. Verificar por referência antes de remover. A pasta `screens/intercept` contém a sessão de foco e a ajuda de Hoje, que continuam em uso.
- **Consumidores:** o root RN `Intercept` e suas rotas deixam de existir; `HojeStack` e `MainTabNavigator` deixam de tratar destino de bloqueio. `HomeScreen`, `PerfilStack` e `DivulgacaoAcessoUsoScreen` continuam chamando o módulo de uso separado. `Momento de foco` e ajuda usam apenas a sessão de foco e ações voluntárias. `ProgressoScreen` deixa de passar lista de bloqueio, detalhes de redes e proposta de desafio; os hooks e componentes deixam de depender desses contratos.
- **Testes existentes afetados:** testes de manifesto e bridge, coleta e consentimento, RootNavigator e abas, tutorial e Perfil, Hoje e foco, Progresso e reflexão. Retirar testes de entradas que deixam de existir; seus casos de ausência passam a ser cobertos pela matriz.
- **Configuração e dados:** nenhum campo novo. Firestore conserva caminhos, regras e valores legados. A permissão de acesso de uso continua no manifesto. Declarações e visibilidade de pacotes justificadas apenas pelo bloqueio podem sair após confirmação de ausência de consumidores. Verificar o XML final e preservar permissões de bibliotecas justificadas por recursos independentes.
- **Riscos:** remover o pacote compartilhado antes de separar a ponte quebra a coleta. Remover toda a pasta `intercept` quebra foco iniciado em Hoje. Trocar o filtro do antigo desafio pela lista geral altera metas gravadas. Revogação durante coleta e alternância de UID podem expor ou misturar dados se guardas forem verificadas apenas na montagem.

## Matriz de rastreabilidade (CT → teste → evidência)

A evidência automatizada aponta para o teste com o ID no nome. Para validação manual, anexar variante, versão do Android, commit, resultado observado e registro sem dado real. Não considerar casos manuais como executados por causa de um teste Jest.

| CT | Fatia | Arquivo do teste | Entra por | Confere | Evidência |
|---|---|---|---|---|---|
| CT-01 | 02 | `src/native/androidManifest.test.ts` | Gradle mescla os manifests e a pessoa abre a rede durante um foco real de teste | Sem serviço, atividade ou receivers antigos nos manifests. A rede abre normalmente, e `PACKAGE_USAGE_STATS` permanece. | `src/native/androidManifest.test.ts:39` · sem vermelho: checagem declarativa; Gradle mesclou debug/release e ambos preservam PACKAGE_USAGE_STATS sem os componentes antigos. Ensaio de abertura durante foco adiado. |
| CT-02 | 02 | `src/navigation/Entrada.integracao.test.tsx`, `src/screens/tutorial/TutorialScreen.test.tsx` | Último slide do tutorial, conclusão do onboarding no RootNavigator e navegação para Perfil | Texto final sem promessa de bloqueio, próximo destino correto, Rotina noturna visível e caminhos bloqueantes ausentes. | `src/navigation/Entrada.integracao.test.tsx:50` · sem vermelho: prova nova da última etapa do onboarding, com e sem priming, seguida de Hoje → Perfil → Rotina noturna. O slide final real está coberto na suíte de Tutorial. |
| CT-03 | 02 | `src/navigation/HojeStack.test.tsx`, `src/screens/perfil/RotinaPerfilScreen.test.tsx` | Ações “Começar” e “Estou travado” numa tarefa de Hoje; iniciar, encerrar e verificar o lembrete geral existente | Um registro da sessão encerrada para o respectivo segmento, tarefa utilizável, ausência de efeito nativo de bloqueio e acesso às notificações e à edição manual. | `src/navigation/HojeStack.test.tsx:128` · sem vermelho: prova nova dos dois pontos de entrada na Home, com foco real e registro de um segmento pelo serviço Firestore sobre SDK simulado. A edição manual tem prova na suíte da Rotina e o lembrete real continua adiado. |
| CT-04 | 03 | `src/screens/progress/ProgressoReflexao.integracao.test.tsx`, `src/screens/progress/ProgressoScreen.test.tsx` | Aba Progresso, puxar para atualizar, abrir detalhe e reflexão | Tarefas visíveis, ausência de cartão/dados/desafio antigos, reflexão sem oferta só quando elegível, marcador gravado ao fechar e nenhum avanço automático do desafio antigo. | `src/screens/progress/ProgressoReflexao.integracao.test.tsx:76` · sem vermelho: prova nova de reflexão, tarefas, marcador semanal e preservação do desafio após atualização e reabertura, com tela e hooks reais e Firebase simulado. A suíte de Progresso exercita a virada de semana. |
| CT-05 | 01 | `src/navigation/Entrada.integracao.test.tsx`, `src/screens/perfil/DivulgacaoAcessoUsoScreen.test.tsx` | Perfil → Rotina noturna → “Medir tempo nas redes”; escolher “Agora não” ou “Permitir acesso de uso” e retornar dos ajustes | O atalho aparece na tela existente com autorização incompleta. “Agora não” volta à origem. Recusa no Android volta à divulgação com o aviso, e não inicia coleta. Na falha, ajustes não abrem. | `src/navigation/Entrada.integracao.test.tsx:50` · sem vermelho: prova nova da navegação Perfil → Rotina → divulgação, retorno à origem, recusa de acesso, falha de registro e rotina confirmada sem consentimento com acesso ativo. |
| CT-06 | 01 | `src/navigation/Entrada.integracao.test.tsx`, `src/screens/perfil/DivulgacaoAcessoUso.integracao.test.tsx`, `src/hooks/useColetaUsoApps.test.ts` | “Permitir acesso de uso” na divulgação, volta à divulgação e retorno subsequente a Hoje pela navegação do app | Escolha já gravada antes dos ajustes; coleta dos sete dias civis limitados à lista atual com agregados no documento da conta. | `src/navigation/Entrada.integracao.test.tsx:50` · vermelho por perturbação: com foco sempre verdadeiro, esperava zero leituras enquanto estava em Perfil e observou uma. A navegação real prova o registro antes dos ajustes e o disparo no retorno à aba Hoje já montada. Em `src/screens/perfil/DivulgacaoAcessoUso.integracao.test.tsx:14`, vermelho: uma resposta antiga exibiu o aviso enquanto a consulta atual estava pendente. A prova física segue para o beta 026. |
| CT-07 | 01 | `src/screens/Feature001Medicao.test.tsx`, `src/hooks/useColetaUsoApps.test.ts` | Montagem de Hoje e eventos de retorno ao app com uso/consentimento simulados na borda de produção | Agregados idempotentes só nos casos autorizados, sem novas leituras ou gravações fora das condições previstas, dados anteriores preservados e erro sem metadados sensíveis. | `src/screens/Feature001Medicao.test.tsx:122` · sem vermelho no teste de integração: entrada da Home com bordas simuladas. Em `src/screens/Feature001Medicao.test.tsx:136`, vermelho por perturbação: mantendo a permissão ativa no retorno, esperava zero leituras e observou uma. Em `src/hooks/useColetaUsoApps.test.ts:62`, vermelho: esperava uma leitura antes da conclusão da gravação anterior e observou duas. Em `src/hooks/useColetaUsoApps.test.ts:154`, vermelho: esperava zero chamadas para Crashlytics e observou uma. |
| CT-08 | 01 | `src/screens/Feature001Medicao.test.tsx`, `src/hooks/useColetaUsoApps.test.ts` | Autenticação no Firebase de teste, transição de sessão da Home e leitura/escrita dos documentos do titular | Lote e documentos de A não são reutilizados por B. B só inicia sua própria coleta quando elegível. Leitura e escrita de A por B/anônimo recusadas pelas regras. | `src/screens/Feature001Medicao.test.tsx:155` · sem vermelho na prova nova pela Home, com e sem consentimento de B. Em `src/screens/Feature001Medicao.test.tsx:183`, dois casos de integração com Auth/Firestore demo em 2026-12-19, usando ponte de teste HTTP no lugar do SDK nativo. A alternância não publica o lote de A, a conta B só grava com consentimento e B e sessão anônima não leem nem gravam os registros de A. O titular mantém seus valores. Ative com `ROOTORA_TEST_FIREBASE=1` e `firebase.ct08.json`. |
| CT-09 | 02, 03 | `src/navigation/RootNavigator.test.tsx`, `src/services/firestore.test.ts` | Atualizar o APK mantendo dados de teste, abrir pelo toque em aviso remanescente e reiniciar o Android de teste | Sem reativação, rota de bloqueio, novo aviso ou escrita em campos legados. Comparação confirma preservação dos valores da fixture. | `src/navigation/RootNavigator.test.tsx:337` · sem vermelho: regressão de navegação. `src/services/firestore.test.ts:246` confirma que editar tarefas preserva os campos legados; CT-04 cobre o desafio. Atualização do APK, reinício e aviso antigo no Android pendentes. |

## Fatias

### [x] Fatia 01 · mobile — Isolar e comprovar a medição existente

- **Entrega:** CA-05, CA-06, CA-07; parte de CA-01. **Testes:** CT-05, CT-06, CT-07, CT-08.
- **Tarefas:**
  1. Criar `RootoraUsoAppsPackage.kt`. Atualizar `MainApplication.kt` e `RootoraAccessibilityPackage.kt` para registrar a bridge de uso exatamente uma vez e separadamente do legado. Preservar contratos públicos de `RootoraUsoApps` de §5 e `PACKAGE_USAGE_STATS`. Conferir correspondência da lista existente de `RootoraUsoAppsModule.kt` e `src/domain/redesSociais.ts`.
  2. Em `useColetaUsoApps.ts`, preservar a agregação atual e o método público `useColetaUsoApps(uid: string): void`. Confirmar consentimento da conta e a permissão nativa antes da leitura. Antes de iniciar novas escritas, validar que sessão, consentimento e permissão continuam elegíveis. Preservar a agregação de sete dias por UID/data, com cancelamento quando a origem é desmontada ou a conta muda. Erros reportam informação operacional genérica sem valores do evento ou da conta.
  3. Em `DivulgacaoAcessoUsoScreen.tsx`, aplicar o aviso de recusa de §7, manter registro antes dos ajustes e retorno sem coerção. Evitar envios concorrentes ao registrar consentimento. Em `RotinaPerfilScreen.tsx`, manter a ação na mesma tela sempre que faltar consentimento da conta ou acesso do Android, inclusive com rotina confirmada. Reaproveitar a leitura da conta que `useRotina.ts` já faz para informar o estado. Cobrir sucesso, falha, recusa e revogação.
  4. Usar Firebase de teste com contas sintéticas e as regras atuais. Abrir uma rede da lista e outra fora, voltar ao app e conferir os agregados. Repetir com o acesso desligado e com troca de A para B. No emulador de Firebase, tentar ler e escrever documentos de A com A, B e a sessão anônima, verificando permissões. Rodar os CTs no Jest e executar a prova de integração em Android físico no beta integrado da 026.
- **Pronto quando:** CTs da fatia, isolamento por conta e `bash scripts/harness/check.sh` verdes.

### [x] Fatia 02 · mobile — Remover serviço, caminhos antigos e efeitos no foco

- **Entrega:** CA-01, CA-02, CA-03, CA-08. **Testes:** CT-01, CT-02, CT-03, CT-09.
- **Tarefas:**
  1. Retirar o root `Intercept` de `index.js`; no Android, remover a declaração e código de `InterceptActivity`, `RootoraAccessibilityService`, pacote de acessibilidade e XML de configuração, além dos receivers, auxiliares de aviso e destino antigo em `MainActivity.kt`. Preservar registro do app e notificações gerais. Eliminar dependências de espelhamento e consultas à ponte antiga em JS.
  2. Atualizar `RootNavigator.tsx`, `MainTabNavigator.tsx`, `HojeStack.tsx` e `PerfilStack.tsx`: a rota pós-onboarding passa diretamente aos próximos destinos já existentes. Retirar ativação, configuração, tela de divulgação de acessibilidade, alterações pendentes e consumo do destino antigo. Atualizar texto em `TutorialScreen.tsx` e `tourSteps.ts`; tirar a linha antiga de `PerfilScreen.tsx`.
  3. Em `HomeScreen.tsx`, remover a sincronização de regras/serviço, saldo e aviso de espera, deixando a coleta, tarefas e ações voluntárias. Em `MomentoFocoScreen.tsx`, `SessaoFocoScreen.tsx`, `TravadoFlowScreen.tsx` e `useFocusSession.ts`, remover side effects de bloqueio, a opção do timer que pausava apps e as esperas próprias. Preservar timer voluntário, durações e registro de sessão. Em `useRotina.ts`, retirar o espelhamento nativo sem alterar a edição de horários pelo titular.
  4. Mapear referências a incidentes, preferências e escritas antigas de bloqueio antes de remover código exclusivo. Remover promoção de regra pendente e chamadas que registravam estado de bloqueio. Manter os campos armazenados e as notificações comuns. Não adicionar script de limpeza para dados legados.
  5. Rodar a compilação e obter o manifesto mesclado de debug e release, por exemplo com `./gradlew :app:processDebugMainManifest :app:processReleaseMainManifest` a partir de `android/`. Em um aparelho de teste, verificar instalação limpa e atualização sobre versão com fixtures sintéticas, sem desinstalar. Reiniciar o Android, abrir rede medida e outra durante o foco, confirmar o lembrete geral e ausência da rota/aviso antigos. Se um aviso antigo ainda existir, tocar e conferir que ele não abre Bloqueio. Repetir a concessão, recusa e revogação do acesso de uso após a remoção nativa.
- **Implementação pronta quando:** testes automatizados dos CTs verdes, manifesto final confirmado e `bash scripts/harness/check.sh` verde. Registrar a execução dos ensaios em aparelho físico na validação integrada da 026.

### [x] Fatia 03 · tela — Retirar dependências restantes no Progresso

- **Entrega:** CA-04 e preservação de CA-08. **Testes:** CT-04 e CT-09.
- **Tarefas:**
  1. Em `ProgressoScreen.tsx`, `ProgressoStack.tsx`, `useResumoRedes.ts`, `useDayDetail.ts` e `DayDetailSheet.tsx`, tirar o cartão acoplado à seleção de bloqueio, seu atalho e o bloco de detalhe que inclui contadores e intenções de bloqueio. Remover funções de domínio exclusivas se ficarem sem consumidores; manter as usadas pela reflexão.
  2. Em `ProgressoScreen.tsx` e `ReflexaoSemanalSheet.tsx`, deixar de chamar `useDesafioReducao` e de mostrar oferta ou resultado desse desafio. Verificar se fluxos gerais de desafios filtram o tipo legado antes de atualizar documentos. Desativar ferramentas de fixture que reativem a rotina antiga em build de produção. Manter estado persistido, tarefas, desafios independentes e reflexão (consentimento gravado, quatro dias cobertos na semana anterior e limite semanal existente).
  3. Comparar antes/depois de abrir, atualizar e revisitar Progresso após o prazo do desafio sintético. Conferir ausência de mutação no documento de desafio. Cobrir histórico vazio, detalhe com tarefa, reflexão com e sem consentimento, base insuficiente e marcador da semana. Buscar referências restantes a serviço, destino, rotas, flags e mensagens de bloqueio em pontos de produção. Revisar código, manifesto, telas e dados com a estratégia de testes.
- **Pronto quando:** CTs verdes, teste atualizado sobre as mesmas fixtures do Android, nenhum consumidor de bloqueio em produção e `bash scripts/harness/check.sh completo` verde.

## Decisões tomadas na implementação

- Decisão do responsável em 2026-12-16: concluir a implementação sem aguardar aparelho físico. Registrar os ensaios físicos como pendentes e indicar na matriz quais efeitos foram comprovados automaticamente.
- A validação em aparelho físico da 001 integra o beta final do Rootora 2.0, na feature 026, junto dos cenários físicos pendentes das demais features.

### Cobertura retirada na fatia 02

- teste removido: AvisoDesligamentoMaquinaTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AvisoDesligamentoPrefsTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AvisoSessaoTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: BloqueioPrefsTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: SaldoBloqueioMaquinaTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: SaldoBloqueioPrefsTest.kt — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AppListItem.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: SecaoConfig.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: SeletorDiasSemana.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: SessoesInfoSheet.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: CooldownBanner.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: InterceptLayout.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useAbrirDestinoDaNotificacao.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useAccessibilityPermission.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useAtivacaoBloqueio.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useBloqueioSaldo.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useConsentimentoAcessibilidade.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useCooldownRestante.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useDailyTasks.test.ts — espelhamento nativo das tarefas retirado; persistência de tarefas segue coberta.
- teste removido: useFocusSession.test.ts — apenas cenários de espelhamento ou encerramento nativo foram retirados; timer e persistência seguem cobertos.
- teste removido: useIntercept.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: usePausaNoturna.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: usePerfil.test.ts — espelhamento das notificações para o serviço antigo retirado; preferências e notificações preservadas.
- teste removido: useRegrasBloqueio.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useRotina.test.ts — espelhamento nativo da rotina retirado; edição manual e persistência seguem cobertas.
- teste removido: useSincronizarAcessibilidade.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: useSincronizarRegrasBloqueio.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AccessibilityDetection.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: EventosAcessibilidade.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: androidManifest.test.ts — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AtivacaoStack.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: RootNavigator.test.tsx — convite de ativação retirado; preservados os destinos de entrada (CT-02/09).
- teste removido: HomeScreen.test.tsx — banner, sincronização e destino do aviso retirados; foco e coleta mantidos (CT-03).
- teste removido: AtivacaoConviteScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: EsperaAcessoRapidoScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: EsperaBloqueioScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: InterceptRoot.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: InterceptScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: MomentoFocoInterceptScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: PausaIntencaoScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: RespiracaoEmergenciaScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: TarefasExtrasScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: AvisoAlteracaoPendenteScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: BloqueioAppsScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: DivulgacaoAcessibilidadeScreen.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: PerfilScreen.test.tsx — linha e estados de bloqueio retirados; rotina e notificações seguem testadas (CT-02).
- teste removido: EsperaAcessoRapidoNoturna.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: PausaIntencaoNoturna.test.tsx — comportamento exclusivo do bloqueio retirado pela 001.
- teste removido: firestore.test.ts — escritas de bloqueio, interceptação e serviço de acessibilidade retiradas; testes de persistência do foco e do acesso de uso preservados.

### Cobertura retirada na fatia 03

- teste removido: AppChip.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: ContagemEspera.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: ValvulaRow.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: DayDetailSheet.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: ReflexaoSemanalSheet.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: appBlock.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: avisoBloqueio.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: saldoBloqueio.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: useDayDetail.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: useResumoRedes.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: DestinoNotificacao.test.ts — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.
- teste removido: ProgressoScreen.test.tsx — funcionalidade legada retirada, com tarefas, reflexão e desafios independentes preservados.

- teste removido: ResumoRedesCard.test.tsx — código de desafio ou cartão legado removido.
- teste removido: desafioReducao.test.ts — código de desafio ou cartão legado removido.
- teste removido: useDesafioReducao.test.ts — código de desafio ou cartão legado removido.
- teste removido: analytics.test.ts — eventos exclusivos de bloqueio e de redução retirados; foco, notificações e reflexão preservados.
- teste removido: resumoRedes.test.ts — funções exclusivas do cartão e detalhe de bloqueio retiradas; cálculos da reflexão e formatação preservados.
