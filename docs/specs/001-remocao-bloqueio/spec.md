# 001 — Remoção do bloqueio de apps

- **Status:** aprovada
- **Aprovação:** Lucas, 2026-12-16
- **Trilha:** crítica
- **Data:** 2026-12-16
- **Branch de implementação:** `feat/001-remocao-bloqueio`, com integração em `release/rootora-2.0`.
- **Premissa:** zero usuários ativos na versão anterior. A premissa dispensa uma jornada de migração para usuários ativos e não autoriza apagar registros.

## 1. Objetivo

O Rootora Android 1.x usa um serviço de acessibilidade para interceptar a abertura de redes sociais e pode bloquear apps durante o foco. A primeira entrega do Rootora 2.0 retira essa funcionalidade da instalação e do uso diário. O app continua abrindo suas telas normais e executando tarefas e foco iniciados pela pessoa. A medição opcional já existente de tempo nas redes continua independente do bloqueio.

## 2. Escopo

**Inclui:**

- Retirada do serviço Android, atividade e root de interceptação, lembretes de bloqueio, regras e controles de bloqueio.
- Remoção de convites, atalhos de bloqueio, saldos, esperas e referências em fluxos reaproveitados. Retirada das partes do Progresso que dependem da seleção de apps bloqueados.
- Continuidade da medição opcional pelo caminho já existente em Rotina noturna e da reflexão semanal informativa já independente da lista de bloqueio.
- Verificação do manifesto mesclado, das permissões e das jornadas em Android real.

**Não inclui:**

- Novo atalho de medição, novo relatório de redes sociais, mudança na lista de apps ou no cálculo de uso. O módulo de Bem-estar Digital está no item 010 do roadmap.
- Redesign de navegação, tarefas, rotina, foco, streak ou notificações. Os estados de bloqueio são retirados das superfícies existentes.
- Migração, reset, exclusão, reclassificação ou reprocessamento de dados legados. Publicação e mudança nos textos legais hospedados seguem as etapas do roadmap.

## 3. Regras de negócio

| ID | Regra | Fonte |
|---|---|---|
| RN-01 | O Rootora 2.0 deixa de interceptar, pausar ou bloquear o acesso a outros apps. O Android deixa de listar um serviço de acessibilidade do Rootora para esse fim. O app deixa de registrar a atividade de interceptação e os receptores do aviso de bloqueio desligado. Uma notificação antiga remanescente não abre tela de bloqueio. Recursos de acessibilidade usados pela pessoa no Android seguem disponíveis. | [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [roadmap 001](../../roadmap.md), [manifesto atual](../../../android/app/src/main/AndroidManifest.xml) |
| RN-02 | O tutorial deixa de prometer configuração de bloqueio. Ao concluir o onboarding, a pessoa segue para a tela existente de notificações, quando ela for devida, ou para Hoje. O Perfil perde a linha “Bloqueio de apps”, e as telas de configuração, divulgação de acessibilidade e alteração pendente deixam de ter rota. Hoje perde o aviso de espera por bloqueio. O tour de Perfil deixa de mencionar bloqueio. O app deixa de sugerir habilitar ou religar o serviço. | [Roadmap 001](../../roadmap.md), [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [navegação atual](../../../src/navigation/RootNavigator.tsx), [Perfil atual](../../../src/screens/perfil/PerfilScreen.tsx), [Hoje atual](../../../src/screens/HomeScreen.tsx) |
| RN-03 | As ações existentes “Começar” e “Estou travado” em Hoje continuam voluntárias. O temporizador mantém as durações de 2, 5 e 10 minutos, com 5 minutos pré-selecionados, encerramento e registro em `sessoesFoco`. As etapas e mensagens que pausavam apps ou exigiam esperar pelo bloqueio saem das jornadas manuais. Tarefas, edição manual da Rotina noturna e lembretes comuns continuam operando sem ponte de acessibilidade. | [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [arquitetura](../../architecture.md), [foco atual](../../../src/screens/MomentoFocoScreen.tsx), [Hoje atual](../../../src/screens/HomeScreen.tsx) |
| RN-04 | SEG-09 e SEG-13. A medição permanece restrita à conta autenticada do titular e à lista de redes já medida em `PACOTES_REDES_SOCIAIS`. “Medir tempo nas redes” continua no caminho existente Perfil → Rotina noturna, enquanto faltar consentimento na conta ou acesso de uso ativo, inclusive após confirmar a rotina. O mesmo caminho existente absorve a retirada do atalho que estava no cartão de bloqueio. “Permitir acesso de uso” registra a escolha na conta e abre as configurações Android após o registro bem-sucedido. “Agora não” volta à origem. O app exige consentimento registrado para a mesma medição e permissão Android ativa para coletar. A recusa mantém as funções manuais acessíveis. | [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [regras transversais RN-T04](../../product/business-rules.md), [Rotina noturna](../../../src/screens/perfil/RotinaPerfilScreen.tsx), [divulgação atual](../../../src/screens/perfil/DivulgacaoAcessoUsoScreen.tsx), [isolamento atual](../../../firestore.rules) |
| RN-05 | SEG-28. Mantêm-se a finalidade de informar o uso pessoal, a janela de coleta existente de hoje mais os seis dias anteriores e somente os agregados já gravados para a conta. A coleta em Hoje ou no retorno ao app exige as duas condições de RN-04. Perda de qualquer condição impede novas leituras nas coletas seguintes e interrompe novas gravações da coleta em curso quando constatada antes do envio. A mesma janela pode ser reprocessada sem somar duas vezes os mesmos eventos. Eventos brutos ficam no processamento local. Os dados de uso ficam acessíveis apenas ao titular e seguem a exclusão de conta existente. A 001 não altera prazos de retenção ou exportação e não apaga dados na revogação. | [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [segurança e privacidade](../../architecture/security-privacy.md), [coleta atual](../../../src/hooks/useColetaUsoApps.ts), [persistência atual](../../../src/services/firestore.ts), [governança de dados](../../architecture/data-governance.md) |
| RN-06 | O Progresso retira o cartão ligado ao bloqueio, os dados de bloqueio do detalhe do dia e o desafio legado `reducao_tempo_redes`, cuja meta usa a seleção antiga. O app deixa de criar, atualizar e concluir esse desafio. A reflexão semanal de uso já existente permanece informativa, com consentimento de acesso de uso registrado, pelo menos quatro dias com `usoApps` gravado na semana anterior e a lista atual. Depois de fechar, respeita-se o marcador existente de visualização da reflexão na semana civil atual; a proposta e o resultado do desafio antigo saem da reflexão. Histórico de tarefas e demais desafios continuam acessíveis. | [Decisão do responsável em 2026-12-16 — limitar a entrega à retirada](#10-decisões-do-esclarecimento), [ADR-0007](../../adr/0007-uso-sem-bloqueio.md), [progresso atual](../../../src/screens/progress/ProgressoScreen.tsx), [reflexão atual](../../../src/domain/resumoRedes.ts), [dependência do desafio](../../../src/hooks/useDesafioReducao.ts) |
| RN-07 | Regras de bloqueio, alterações pendentes, consentimento de acessibilidade e eventos e desafios legados ficam inativos, com os valores já gravados preservados. O app atualizado deixa de aplicar as regras antigas e de gravar ou promover esses estados. Um estado legado presente não altera a navegação, a coleta consentida ou o foco manual. | [Decisão do responsável em 2026-12-16 — zero usuários ativos](#10-decisões-do-esclarecimento), [PRD](../../product-overview.md), [RN-T10](../../product/business-rules.md) |

## 4. Estados e transições

| De | Para | Quando | Regra |
|---|---|---|---|
| Onboarding em andamento | Notificações ou Hoje | Última etapa concluída. A navegação usa a condição atual de exibir o pedido de notificações. | RN-02 |
| Medição inativa | Aguardando Android | Titular toca em “Permitir acesso de uso” e o consentimento é gravado na conta. | RN-04 |
| Aguardando Android | Medição habilitada | A pessoa retorna à divulgação com acesso de uso ativo. Ao voltar à origem e entrar em Hoje, ou na próxima execução elegível em Hoje, ocorre a medição. | RN-04, RN-05 |
| Aguardando Android | Medição inativa | A pessoa volta sem conceder acesso. Pode tentar novamente ou voltar. | RN-04 |
| Medição habilitada | Medição inativa | Uma das duas condições de coleta deixa de valer. Mantêm-se somente os agregados já gravados. | RN-05 |
| Foco pronto | Foco em curso → encerrado | A pessoa inicia e depois encerra ou deixa o temporizador concluir pelo fluxo próprio. | RN-03 |

## 5. Dados e contratos

- `users/{uid}.consentimentoAcessoUso`: data `YYYY-MM-DD` já usada. Ausente ou nula equivale a sem consentimento. A condição também depende da permissão efetiva no dispositivo.
- `users/{uid}/dailyLogs/{data}.usoApps`: agregado existente, com segundos e aberturas por pacote da lista atual e os campos de horário já existentes. Mantém o mesmo formato e janela móvel de sete dias civis no dispositivo. A função `gravarUsoAppsNoDia` aplica o comportamento de gravação existente. O documento `dailyLogs` continua recebendo os dados de tarefas e foco dos seus fluxos próprios.
- A ponte pública legado `RootoraUsoApps` preserva `temAcessoUso(): Promise<boolean>`, `abrirConfiguracoesAcessoUso(): void` e `lerEventosUso(inicioMs: number, fimMs: number): Promise<EventoUso[]>`. O módulo deixa de depender do registro do pacote de acessibilidade. Eventos retornados pela ponte são transitórios e não viram mensagens, telemetria ou novos campos.
- **Dados que já existem:** consentimento de acesso de uso e agregados continuam com a mesma finalidade. `regrasBloqueio`, `regrasBloqueioPendentes`, `consentimentoAcessibilidade`, `dailyLogs.{interceptacoes,resumoBloqueio,acessibilidade}` e documentos do desafio legado deixam de dirigir os fluxos retirados. Registros e preferências antigas não são migrados ou apagados nesta entrega.
- **Configuração nova:** nenhuma. Mantém-se a declaração Android de `PACKAGE_USAGE_STATS` para o acesso opcional existente. Não há nova permissão, API, variável, índice ou serviço.

## 6. Permissões e dados sensíveis

- **Quem pode fazer o quê:** titular autenticado pode consentir para a própria conta e conceder o acesso no Android. Acesso de uso no dispositivo, por si só, não autoriza coleta para uma conta sem consentimento. Sem sessão autenticada, não há leitura nem escrita de medição para a conta.
- **Isolamento:** as escritas e leituras do Firebase seguem o UID autenticado e as regras já existentes. A troca de conta cancela o lote em curso e impede reaproveitar o consentimento ou os documentos da sessão anterior. O Android fornece histórico de uso do dispositivo. Uma nova coleta iniciada com as duas autorizações da conta B pode observar novamente o uso do mesmo aparelho na janela autorizada. O app não atribui a uma pessoa quem usou o dispositivo.
- **Dados pessoais:** agregados de tempo, aberturas e horários das redes da lista já existente. Não há coleta de conteúdo de tela, notificações, teclado ou interação em outro app. Não enviar eventos brutos, pacotes, classes, horários individuais ou dados de conta em logs de erro e analytics.
- **Ator sem sessão:** Android apenas abre as configurações sob ação da pessoa. A coleta na Home exige conta ativa. O agendamento antigo de aviso de bloqueio perde seus pontos de entrada.
- **SEG aplicáveis:** SEG-09 e SEG-13 → RN-04; SEG-28 → RN-05. A entrega não cria login, job autônomo, autorização de terceiro ou ação de exclusão.

| Ameaça | Controle |
|---|---|
| Conta anônima ou de outro titular lê ou grava agregados | RN-04, CA-07; padrão: SEG-10, SEG-14 |
| Permissão negada, revogada ou concedida somente no Android | RN-04, RN-05, CA-05, CA-06 |
| Retornos simultâneos e troca de conta durante uma coleta | RN-05, CA-06, CA-07 |
| Evento bruto, pacote ou credencial em banco, log ou erro | RN-05, CA-06; padrão: SEG-26, SEG-27 |
| Estado legado volta a interceptar, emitir avisos ou atualizar regras | RN-01, RN-07, CA-01, CA-08 |
| Dispositivo ou conta sem permissão já recebe convite ou histórico privado de outra pessoa | RN-02, RN-04, CA-02, CA-07; padrão: SEG-29 |

## 7. Telas

| Tela | Campos e ações | Estados | CA |
|---|---|---|---|
| Tutorial / saída do onboarding | Tela final “Vamos começar pequeno.”, texto “Antes de tudo, queremos entender o que mais pesa pra você hoje. Leva menos de 2 minutos.”, ações existentes “Começar” e “Já tenho conta”. Após o onboarding, segue para notificações quando devidas ou para Hoje. | Tela final do tutorial; saída após onboarding. O pedido existente de notificações usa “Só 2 tipos de aviso, nada além disso”, “Permitir notificações” e “Agora não”. | CA-02 |
| Hoje e Momento de foco | “Começar” e “Estou travado” continuam em Hoje. Durações “2 min”, “5 min” e “10 min”, “Iniciar momento de foco” e “Voltar” continuam no foco. Apoio “Você pode parar quando quiser.” Na contagem, mantém “Parar aqui”. | Hoje com tarefas, foco antes e durante a sessão; sem saldo ou espera de bloqueio. | CA-02, CA-03 |
| Perfil e Rotina noturna | A linha “Rotina noturna” continua no lugar atual. O tour de Perfil exibe “Aqui ficam suas configurações — porquê, notificações e sua conta.” Jornada existente “Medir tempo nas redes” quando elegível; demais ações da rotina mantêm seus fluxos. | Perfil carregado; rotina, confirmada ou não, com a medição indisponível por falta de uma das autorizações. | CA-02, CA-05 |
| Medir seu tempo nas redes | Texto existente “Para mostrar quanto tempo você passa nas redes sociais, o Rootora usa o acesso de uso do Android. Medimos só os apps da lista de redes sociais: tempo de uso e quantas vezes cada um foi aberto. Os dados ficam na sua conta e são apagados se você excluir a conta.” Botões “Permitir acesso de uso” e “Agora não”. Ao voltar sem conceder, aviso “O acesso de uso está desligado. Você pode continuar usando o Rootora.” Se falhar o registro, aviso “Não conseguimos registrar seu consentimento agora. Tente de novo.” | Inicial, envio, retorno sem permissão, retorno com permissão, falha de registro. | CA-05 |
| Progresso, detalhe do dia e reflexão semanal | “Seu progresso”, “Últimos 7 dias” e desafios independentes continuam na tela. O detalhe do dia mantém as tarefas. “Sua semana nas redes” exibe a reflexão já existente quando houver base, com “Entendi” e “Agora não”. | Vazio, com histórico, detalhe do dia e reflexão informativa. | CA-04 |

## 8. Critérios de aceite

- **CA-01 (Android sem interceptação):** Dado o app atualizado em Android, quando se verifica o manifesto mesclado de debug e release, se abre uma rede da lista e se repete a abertura durante um foco, então não há serviço de acessibilidade do Rootora, `InterceptActivity`, receptores do aviso antigo, tela forçada ou mudança de acesso ao outro app. `PACKAGE_USAGE_STATS` continua declarada e os recursos normais de acessibilidade podem ser usados. (RN-01, RN-04)
- **CA-02 (entrada e navegação):** Dado um primeiro acesso ou o retorno com preferências herdadas, quando a pessoa termina o onboarding ou visita Hoje e Perfil, então o fluxo segue para Notificações ou Hoje conforme a regra já existente, e nenhuma tela, mensagem, convite ou botão de bloqueio permanece. O tutorial exibe o texto de §7 e “Rotina noturna” continua acessível. O tour mostra “Aqui ficam suas configurações — porquê, notificações e sua conta.” (RN-02, RN-07)
- **CA-03 (foco e tarefas):** Dado um dia com tarefa, quando a pessoa escolhe “Começar”, inicia e termina um momento de foco, então o timer e seu registro de foco funcionam e outros apps continuam abrindo, mesmo com regras antigas gravadas. Ao tocar “Estou travado”, a pessoa continua podendo escolher uma ação voluntária sem espera própria de bloqueio. A rotina manual e os lembretes gerais continuam funcionais. (RN-03, RN-07)
- **CA-04 (progresso):** Dado um perfil com atividades, dados históricos de bloqueio e registros de uso, quando a pessoa abre “Seu progresso” e o detalhe de um dia, então vê as tarefas e desafios independentes; o cartão, os campos do detalhe e o desafio legados saem da interface. A reflexão aparece com consentimento na conta, quatro ou mais dias com agregados na semana anterior e sem o marcador de visualização da semana atual. Ao fechar, grava-se o marcador atual. A reflexão não oferece nem exibe o resultado do desafio antigo. Os documentos do desafio preservam seu estado após visita, atualização e virada de período. (RN-06, RN-07)
- **CA-05 (consentimento, recusa e erro):** Dado o caminho “Medir tempo nas redes”, quando a pessoa toca “Agora não” na divulgação, então volta à origem. Quando retorna dos ajustes sem conceder acesso, então vê “O acesso de uso está desligado. Você pode continuar usando o Rootora.” Quando concede, então retorna à divulgação com consentimento gravado e acesso ativo. Quando falha a gravação da escolha, então vê “Não conseguimos registrar seu consentimento agora. Tente de novo.” e os ajustes não abrem. (RN-04)
- **CA-06 (coleta opcional e revogação):** Dado o app em Hoje, quando o app retorna ao primeiro plano com as duas autorizações ativas, sem consentimento, sem permissão, com acessos simultâneos à coleta ou com perda de permissão detectada antes de gravar, então apenas a janela autorizada gera agregados da lista existente. O mesmo conjunto de eventos não duplica os totais. Não há publicação de eventos brutos, nova coleta ou novas escritas sem os requisitos de RN-05. Os agregados anteriormente gravados permanecem. (RN-04, RN-05)
- **CA-07 (isolamento de conta):** Dadas contas de teste A e B no mesmo dispositivo e uma coleta em andamento para A, quando A sai ou B entra com ou sem consentimento próprio, então o lote em curso não grava em B e B não herda consentimento ou documentos de A. B só inicia lote próprio se suas duas autorizações estiverem ativas. Uma sessão anônima ou de B não acessa os registros de A por ID. (RN-04, RN-05)
- **CA-08 (atualização com legado):** Dada uma instalação de teste da versão anterior com regra, alteração pendente, eventos e aviso agendado, quando se atualiza o app, se reinicia o dispositivo ou se toca em uma notificação antiga ainda disponível, então o aviso não é reagendado, a rota antiga não abre, não há novas escritas de bloqueio e os valores históricos continuam guardados. (RN-01, RN-07)

## 9. Cenários de teste

| CT | CA | Cenário | Entra por | Confere |
|---|---|---|---|---|
| CT-01 | CA-01 | Manifestos finais de debug e release, mais aparelho com uma rede medida instalada | Gradle mescla os manifests e a pessoa abre a rede durante um foco real de teste | Sem serviço, atividade ou receivers antigos nos manifests. A rede abre normalmente, e `PACKAGE_USAGE_STATS` permanece. |
| CT-02 | CA-02 | Primeiro acesso e conta com flag antiga, notificações devidas e não devidas | Último slide do tutorial, conclusão do onboarding no RootNavigator e navegação para Perfil | Texto final sem promessa de bloqueio, próximo destino correto, Rotina noturna visível e caminhos bloqueantes ausentes. |
| CT-03 | CA-03 | Foco e ajuda iniciados manualmente com dados legados no ambiente de teste | Ações “Começar” e “Estou travado” numa tarefa de Hoje; iniciar, encerrar e verificar o lembrete geral existente | Um registro da sessão encerrada para o respectivo segmento, tarefa utilizável, ausência de efeito nativo de bloqueio e acesso às notificações e à edição manual. |
| CT-04 | CA-04 | Dados de tarefas, bloqueio, desafio vencido e pelo menos quatro dias de uso na semana anterior; comparar com conta sem consentimento, com base insuficiente ou com a reflexão já vista na semana | Aba Progresso, puxar para atualizar, abrir detalhe e reflexão | Tarefas visíveis, ausência de cartão/dados/desafio antigos, reflexão sem oferta só quando elegível, marcador gravado ao fechar e nenhum avanço automático do desafio antigo. |
| CT-05 | CA-05 | Toque em “Agora não” na divulgação, volta sem conceder nas configurações e falha da escrita de consentimento. Exercitar rotina já confirmada e conta sem consentimento com acesso Android previamente concedido | Perfil → Rotina noturna → “Medir tempo nas redes”; escolher “Agora não” ou “Permitir acesso de uso” e retornar dos ajustes | O atalho aparece na tela existente com autorização incompleta. “Agora não” volta à origem. Recusa no Android volta à divulgação com o aviso, e não inicia coleta. Na falha, ajustes não abrem. |
| CT-06 | CA-05, CA-06 | Aceite, concessão e volta pelo sistema | “Permitir acesso de uso” na divulgação, volta à divulgação e retorno subsequente a Hoje pela navegação do app | Escolha já gravada antes dos ajustes; coleta dos sete dias civis limitados à lista atual com agregados no documento da conta. |
| CT-07 | CA-06 | Sem consentimento; sem permissão; revogação antes de nova escrita; eventos repetidos e retornos concorrentes | Montagem de Hoje e eventos de retorno ao app com uso/consentimento simulados na borda de produção | Agregados idempotentes só nos casos autorizados, sem novas leituras ou gravações fora das condições previstas, dados anteriores preservados e erro sem metadados sensíveis. |
| CT-08 | CA-07 | Isolamento entre titular, outro usuário e anônimo; troca concorrente para B sem e com consentimento próprio | Autenticação no Firebase de teste, transição de sessão da Home e leitura/escrita dos documentos do titular | Lote e documentos de A não são reutilizados por B. B só inicia sua própria coleta quando elegível. Leitura e escrita de A por B/anônimo recusadas pelas regras. |
| CT-09 | CA-08 | Atualização sobre instalação antiga com regras, aviso e registros preexistentes sintéticos | Atualizar o APK mantendo dados de teste, abrir pelo toque em aviso remanescente e reiniciar o Android de teste | Sem reativação, rota de bloqueio, novo aviso ou escrita em campos legados. Comparação confirma preservação dos valores da fixture. |

## 10. Decisões do esclarecimento

| Pergunta | Decisão | Fonte |
|---|---|---|
| Qual é a fronteira desta entrega? | Retirar o bloqueio de apps da versão inicial da 2.0, com zero usuários ativos na 1.x. | Decisão do responsável em 2026-12-16. |
| Há migração para quem usava bloqueio? | A 001 não inclui jornada de transição. Dados e configurações legadas ficam inativos e preservados. | Decisão do responsável em 2026-12-16 e [RN-T10](../../product/business-rules.md). |
| A 001 muda a entrada e a experiência da medição? | Manter o acesso existente por Rotina noturna e a reflexão que já usa a lista medida. Ajuste derivado da retirada do atalho antigo de Progresso: manter o mesmo ponto acessível enquanto a medição não está autorizada. A retirada das superfícies dependentes do bloqueio não implica reconstruí-las nesta feature. | Aplicação da decisão do responsável em 2026-12-16 em conjunto com [ADR-0007](../../adr/0007-uso-sem-bloqueio.md) e [roadmap](../../roadmap.md). |
| Há termos novos ou decisão estrutural adicional? | Não se aplica. | [Glossário](../../glossario.md) e [ADR-0007](../../adr/0007-uso-sem-bloqueio.md). |
