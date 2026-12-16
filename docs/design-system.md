# Rootora 2.0 — Design System

**Revisão visual:** 2026-12-14 · **Estado:** especificação de design baseada no painel conceitual de sete telas do Rootora 2.0 apresentado no chat. Referência normativa para próximos protótipos e implementação, ainda não aplicada ao código. As regras funcionais continuam em [PRD](product-overview.md), [especificação funcional](product/functional-specification.md) e [mapa de telas](design/screen-map.md).

## 1. Direção criativa — Wellness Tech Premium

Uma interface contemporânea, natural e marcante: linho quente, verde profundo e violeta sereno, com cartões arredondados, camadas leves, tipografia limpa, imagens pontuais e navegação flutuante. A sensação é de organização e crescimento, não de cobrança.

Referências visuais fornecidas pelo responsável:
- Organização em cartões compactos, chips e navegação em cápsula da primeira referência.
- Atmosfera premium, hierarquia tipográfica, superfícies verdes e gráficos integrados da segunda.
- Proporção cromática 60/30/10 da terceira.
- Linho Claro, Verde Respiro e Violeta Sereno da quarta (violeta de referência #7462D2).
- Painel Rootora gerado no chat: Hoje, Rotina, Assessor, Treino, Alimentação, Compras e Evolução.

Não copiar identidade, logotipo, telas ou conteúdo de terceiros. O painel é referência estética, não fonte de regras de negócio. Os HEX abaixo são escolhas de normalização para implementação, não amostras exatas dos pixels da imagem. Dados, avatar, exercícios, alimentação e métricas do painel são fictícios.

### Princípios
1. Uma ação dominante por tela; mostrar a próxima ação antes de indicadores.
2. Integração entre domínios sem duplicar cadastro ou navegação.
3. Hierarquia por espaço, contraste e tipografia; cor é reforço, não única informação.
4. Densidade equilibrada, leitura rápida, interação confortável com uma mão.
5. Tom acolhedor e objetivo, sem culpa, competição ou promessas clínicas.
6. Materialidade discreta: sombras suaves, gradientes localizados, poucos elementos decorativos.

## 2. Cor — regra 60/30/10

Proporção aproximada da composição visual geral, não contagem rígida de pixels por tela.

| Família | Cor principal | Proporção | Aplicação |
|---|---|---:|---|
| Linho Claro | #F6F2E9 | 60% | fundos, áreas de leitura, cartões neutros |
| Verde Respiro | #304B3C | 30% | identidade, navegação ativa, cards hero, ações primárias regulares |
| Violeta Sereno | #7462D2 | 10% | assessor IA, propostas, foco e ênfase seletiva |

O verde continua a assinatura da marca. Violeta não substitui o verde em toda ação, nem funciona como cor de erro. Usar acento diluído nas superfícies, acento escuro para texto/botões. Não atribuir uma nova cor saturada a cada módulo.

### Tokens semânticos — tema claro

| Token | HEX | Uso |
|---|---|---|
| background | #F6F2E9 | linho, canvas |
| surface | #FFFCF7 | cartões, dock, sheets |
| surfaceRaised | #FFFFFF | dialogs, campos de alta prioridade |
| surfaceMuted | #EDE9DF | superfícies neutras secundárias |
| primary | #304B3C | Verde Respiro |
| primaryDeep | #203B2D | cards hero e início de gradiente |
| onPrimary | #FFFFFF | conteúdo sobre verde |
| primarySoft | #E3EBDD | seleção, cards e progresso suave |
| onPrimarySoft | #304B3C | conteúdo sobre verde suave |
| secondary | #78967A | elementos de apoio, gráficos e decoração |
| accent | #7462D2 | Violeta Sereno, identidade do assessor |
| accentAction | #6652BA | CTA do assessor/foco, texto e ícones de ênfase |
| onAccent | #FFFFFF | conteúdo sobre accentAction |
| accentSoft | #EDE7FA | sugestões, mensagens do usuário, chips especiais |
| onAccentSoft | #6652BA | conteúdo sobre violeta suave |
| text | #202822 | título e corpo |
| muted | #526157 | rótulo secundário e metadado |
| border | #D7D8CD | separação decorativa; não usar como único contorno funcional |
| controlOutline | #7A8278 | borda de campo e controles não selecionados |
| success | #2F6B45 | conclusão com ícone e texto |
| successSoft | #E3EBDD | superfície de sucesso |
| warning | #875A19 | atenção |
| warningSoft | #FAEFD9 | superfície de alerta |
| error | #A12C32 | erro ou ação destrutiva |
| errorSoft | #FBE7E6 | superfície de erro |
| focus | #6652BA | anel de foco |
| scrim | #20282299 | backdrop translúcido; formato RGBA hexadecimal |

Contrastes calculados para as combinações principais (sRGB): text/background 13,54:1; muted/background 5,86:1; onPrimary/primary 9,56:1; onAccent/accentAction 6,03:1; onAccentSoft/accentSoft 5,00:1; onPrimarySoft/primarySoft 7,82:1; controlOutline/surface 3,88:1; warning/background 5,36:1; error/background 6,43:1. Validar novamente quando usar imagens, gradientes, transparências ou estados desabilitados. Meta WCAG AA: 4,5:1 para texto normal, 3:1 para texto grande e componentes relevantes. Não declarar conformidade do aplicativo antes de testes de acessibilidade.

### Gradientes
- Hero verde: primaryDeep → primary (ângulo visual diagonal), ilustração orgânica discreta no lado oposto ao texto. Garantir área sólida/escurecida sob conteúdo.
- Destaque IA: accentSoft → surface; violeta saturado restrito ao ícone ou botão.
- Evitar gradiente em todos os cards, texto com gradiente, vidro com contraste imprevisível e brilho excessivo.
- Tema escuro fica como evolução; não derivar invertendo as cores. Especificar tokens próprios antes de disponibilizar.

## 3. Tipografia

Sans-serif de sistema (Roboto no Android, fonte de sistema no iOS se houver suporte futuro). Usar pesos nativos 400, 500, 600 e 700. Nenhuma nova fonte ou licença é exigida. Personalidade vem da hierarquia, não de fonte decorativa. Valores em sp com escalonamento de acessibilidade habilitado.

| Estilo | Tamanho / entrelinha | Peso | Aplicação |
|---|---|---:|---|
| display | 32 / 40 | 700 | saudação e indicador principal |
| title | 24 / 30 | 700 | título de tela |
| section | 20 / 26 | 600 | seções |
| cardTitle | 16 / 22 | 600 | cartão e atividade |
| body | 14 / 20 | 400 | descrição, chat e instruções |
| bodyLarge | 16 / 24 | 400 | leitura longa e formulários |
| label | 14 / 20 | 600 | botões, chips e campos |
| caption | 12 / 16 | 400 ou 500 | hora, fonte e legenda |
| metric | 28 / 34 | 700 | duração, volume, quantidade |
| navLabel | 12 / 16 | 500 ou 600 | rótulo de aba |

Números de métricas e horários com algarismos tabulares quando suportados. Evitar texto menor que 12sp e caixa alta extensa. Não truncar instruções essenciais, erros ou informações de saúde. Layout deve refluír com fonte ampliada.

## 4. Layout, espaçamento e forma

Unidades dp; escala base de 4. Margem horizontal padrão 20dp (16dp em tela estreita); gutters 12dp; espaçamento entre seções 24dp; padding interno de cartão 16dp; hero 20dp. Escala: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Para cards lado a lado, usar duas colunas quando texto e toque couberem; empilhar em fontes ampliadas ou telas estreitas. Nunca reduzir texto para encaixar.

| Token | Valor | Aplicação |
|---|---:|---|
| radius-sm | 8dp | chips pequenos e elementos internos |
| radius-md | 12dp | campos, itens de lista |
| radius-lg | 16dp | botões, cards compactos |
| radius-xl | 20dp | cards principais |
| radius-2xl | 28dp | hero e bottom sheet |
| radius-pill | 999dp | abas, navegação e filtros |
| touch-min | 48dp | área interativa mínima |
| icon-sm / md / lg | 16 / 20 / 24dp | metadados, listas, navegação |
| elevation-card | 0–2 | sombra leve e borda opcional |
| elevation-dock | 4–6 | dock e ação flutuante |
| elevation-modal | 8 | sheet/modal |

Cards de fundo colorido não precisam de sombra forte. Não usar cartão dentro de cartão sem diferença funcional. Layout respeita safe areas, barra do sistema, teclado, rolagem e espaçamento inferior do dock; nenhum conteúdo ou CTA fica atrás dele. Usar flex e medidas adaptativas, não posições absolutas copiadas da imagem.

## 5. Iconografia e imagens

Lucide React Native já presente: traço uniforme, aproximadamente 1,75–2dp, ícones de navegação 24dp; ações com ícone de 20dp. Usar rótulo ao lado/abaixo dos ícones de significado não óbvio. Preenchimento/seleção via fundo em cápsula, mantendo a mesma família de ícones. Não misturar emojis, ícones 3D e line icons como sistema de controle. Emoji pode aparecer em saudação opcional, não como botão único.

| Área | Ícone sugerido |
|---|---|
| Hoje | House |
| Rotina | CalendarDays |
| Assessor | Sparkles |
| Minha vida | LayoutGrid |
| Evolução | ChartNoAxesColumnIncreasing |
| Hábitos / tarefas | Repeat / ListChecks |
| Treinos / alimentação | Dumbbell / Utensils |
| Compras / hidratação / sono | ShoppingCart / Droplets / Moon |
| Foco / tempo de tela | Timer / Smartphone |

Verificar nomes exportados na versão da biblioteca antes de implementar. Ilustrações orgânicas em hero, equipamentos e alimentos em miniaturas apenas quando ajudam reconhecimento. Exercícios precisam de mídia correta, revisada e licenciada; não usar figuras geradas incorretas como instrução técnica. Comida ilustrativa não prova composição nutricional. Imagens não são obrigatórias para executar tarefas. Carregamento com proporção reservada e fallback neutro. Logo/ícone definitivo continua dependente de aprovação; o símbolo de folha da imagem não é asset final.

## 6. Componentes e variantes

| Componente | Especificação |
|---|---|
| AppBar | Cabeçalho leve; avatar/perfil ou voltar à esquerda, título/saudação e ações contextuais à direita. Área de toque 48dp. |
| BottomTabs | Dock flutuante sobre surface, cápsula com sombra suave, cinco destinos, ícone + rótulo. Ativo com fundo verde e conteúdo branco; alternativa compacta com primarySoft. Altura visual 64–72dp + safe area. Ocultar quando uma jornada de detalhe ou sessão imersiva exigir. |
| SegmentedControl | Superfície neutra, cápsula selecionada primary/onPrimary, 2–3 opções curtas, seleção anunciada e toque ≥48dp. |
| PrimaryButton | Fundo primary, texto onPrimary, altura mínima 52dp, padding horizontal 20dp, radius 16dp. Ação principal comum. |
| AccentButton | Fundo accentAction, texto onAccent; reservado para assessor, proposta e início de foco/treino em destaque. |
| SecondaryButton | Fundo primarySoft ou surface, texto primary; contorno funcional quando necessário. |
| TextButton | Texto primary/accentAction, área mínima de toque; ação secundária. |
| IconButton / FAB | 48dp / 56dp; botão flutuante para criação contextual, não duplicar CTA equivalente. |
| HeroCard | Verde profundo/gradiente, título, contexto temporal, CTA; ilustração pequena opcional à direita. Padding 20dp, radius 28dp. |
| ModuleCard | Ícone, título, valor real e indicador opcional. Fundo neutro, primarySoft ou accentSoft com moderação. Duas colunas adaptáveis. |
| ActivityRow | Hora externa ou interna, ícone de tipo, título, duração/estado, ação. Checkbox/status explícito. Não concluir ao tocar em qualquer área da linha. |
| WeekStrip / Timeline | Sete dias, data selecionada em cápsula; timeline com horários alinhados. Sem horário em seção própria. Reagendamento com ação acessível alternativa a arrastar. |
| HabitChip / FilterChip | Rótulo, estado, ícone opcional; indicador selecionado explícito e contraste suficiente. |
| ProgressCard / MetricCard | Unidade, valor, período, origem/cobertura quando necessário; barras ou anéis somente com denominador válido. |
| CheckListItem | Checkbox, título, quantidade/unidade, estado comprado; toque no checkbox/rótulo, ação de edição separada. |
| ExerciseRow / MealRow | Miniatura opcional, nome, detalhes de série/rep/carga ou refeição/horário; status e ação. Não confundir plano e execução. |
| HydrationTracker | Volume registrado e meta voluntária, progresso textual, adicionar quantidade configurável. Copos são ilustração, não unidade fixa sem definição. |
| ChatBubble / ChatComposer | Usuário em accentSoft, assessor em surface, texto e autoria claros. Composer acima de teclado/dock, enviar com área de toque e estado carregando. |
| ProposalCard | Fundo accentSoft ou primarySoft, título, motivo, alterações e referências relevantes, prévia, editar/recusar/confirmar. Confirmação explícita; nada aplicado no estado de prévia. |
| ChartCard | Rótulo, período, unidades, legenda, resumo textual e cobertura; cores distinguíveis por forma/marcador, não só tonalidade. |
| FormField / DatePicker | Rótulo persistente, valor, ajuda/erro inline, controlOutline, foco em accentAction. Não depender apenas de placeholder. |
| BottomSheet / ConfirmActionSheet | radius 28dp, título, consequência, ações e fechar acessível; destrutiva em error, confirmação explícita. |
| ConsentSheet | Finalidade, dados acessados, benefício, recusar/aceitar, acesso posterior às preferências. Não usar botão coercitivo. |
| EmptyState / Skeleton / InlineError / Toast | Explicar vazio/erro e próxima ação; skeleton sem informação fictícia; toast para confirmação breve, nunca único registro de erro crítico. |
| RatingSelector | 1–5 estrelas com rótulos e estado acessível; pesquisa interna independente, sem redirecionamento à loja por nota. |

Todos os controles: normal, pressionado, foco, desabilitado e carregando quando aplicável. Variantes de erro, seleção e sucesso incluem texto/ícone além da cor. Desabilitado não comunica estado de erro; fornecer motivo quando necessário. Botões em loading não disparam duplicação.

## 7. Navegação e telas de referência

O painel gerado tem quatro abas na sua amostra. A especificação funcional vigente tem cinco; **manter Minha vida** como quinto destino, evitando esconder áreas do superapp. Não criar aba extra para cada módulo. Layout final a validar em protótipo navegável, com rótulos em português.

| Destino principal | Composição |
|---|---|
| Hoje | Saudação/aviso, HeroCard da próxima atividade, grade compacta de módulos relevantes, resumo de uso observado, dock. Evitar excesso de cards na primeira dobra. |
| Rotina | Dia/Semana, WeekStrip, agenda temporal, atividades sem horário e hábitos. Criar/reagendar com prévia de conflito. |
| Assessor | Header com Sparkles, chat, ProposalCard com alterações concretas, composer. CTA confirmar/recusar/editar separado da conversa. |
| Minha vida | Atalhos de hábitos, tarefas, treino, alimentação, compras, hidratação e sono, organizados por contexto. Perfil no cabeçalho. |
| Evolução | Seletor de período, métricas de domínio, gráficos e interpretação, ação de ajustar rotina com assessor. |

### Telas internas do painel
- **Treino:** hero verde com plano/duração, abas internas Hoje/Plano/Evolução quando fizer sentido, lista de exercícios, iniciar sessão. Na execução, registrar séries/carga/repetições e concluir. Sem ilustrações incorretas.
- **Alimentação:** cartões de refeições com miniatura, horário/descrição e estado; hidratação contextual; CTA gerar lista com prévia. Não exibir nota de qualidade nutricional não definida.
- **Compras:** grupos de itens com quantidade/unidade e checkbox; progresso por itens comprados, adicionar/editar e revisar importação. Sem confundir marcar item com selecionar para edição.
- **Evolução:** separar minutos de uso e contagem/percentual de atividades; se houver gráfico combinado, explicitar eixos/unidades ou usar painéis separados. Comparação observacional não implica causalidade. Exibir cobertura parcial, origem e período.

### Telas complementares
Onboarding em etapas curtas com linho predominante e ilustração seletiva. Perfil, permissões, assinaturas e exclusão seguem navegação de lista e sheets, sem dark pattern. Foco usa temporizador grande e superfícies verdes/violetas, com iniciar/pausar/encerrar acessíveis; não bloqueia outros apps. Sono, hidratação, tarefas e hábitos reutilizam componentes do sistema, sem identidades visuais isoladas.

Ver [mapa de telas](design/screen-map.md) e [especificação funcional](product/functional-specification.md) para escopo e jornadas. Protótipo individual deve detalhar texto, estado e comportamento antes de implementação.

## 8. Estados, movimento e acessibilidade

- Vazio: não inventar atividades ou valores; explicar como iniciar. Sem permissão: convite contextual, alternativa disponível e acesso às preferências.
- Offline: dados locais identificados, gravação pendente e conflito explícito. Não exibir confirmação falsa.
- Carregando: skeleton estável, sem mudança brusca de layout; enviar proposta com estado de espera, cancelar quando suportado.
- Erro: mensagem específica e recuperação; preservar entrada do usuário. Quota: explicar limite e opções reais sem pressionar compra.
- Sucesso: feedback discreto, status persistente quando relevante. Ações irreversíveis exigem confirmação.
- Movimento: transições curtas 150–250ms, expansão de card/sheet 200–300ms; respeitar redução de movimento. Sem animações contínuas, vibração ou confete obrigatórios.
- TalkBack/leitor de tela: nome, papel, estado, ordem lógica, anúncios de alterações importantes e alternativa para gestos. Alvos ≥48dp e espaçamento suficiente. Testar fonte ampliada, alto contraste, teclado e foco. Não usar cor como único canal.
- Dados de saúde: linguagem não diagnóstica. Uso digital: desconhecido/sem cobertura ≠ zero. Não mostrar percentuais, score clínico ou causalidade inexistentes.
- Avaliação pública: fluxo nativo independente da pesquisa interna. Pesquisa em sheet ou tela dedicada, estrelas com descrição; nenhuma avaliação positiva encaminhada seletivamente à loja.

## 9. Implementação e manutenção

Tokens centralizados no tema atual durante a transição (`src/theme/`) e no futuro `apps/mobile/src/shared/theme/`. Separar primitivas de tokens semânticos, tipografia, spacing, radius, elevation e motion. Componentes recebem tokens e variantes, não HEX repetidos; exceção somente assets/gradientes documentados. Preservar suporte à plataforma e não adicionar biblioteca de UI/ícones/fontes sem necessidade.

**Arquivo de tokens no código.** [src/theme/index.ts](../src/theme/index.ts) reúne [cores](../src/theme/colors.ts), [tipografia](../src/theme/typography.ts), [espaçamento e raios](../src/theme/spacing.ts) do app atual. CSS de tokens — não há.

### Kit no código

- Os componentes React Native ficam em [src/components/](../src/components/), com estilos via `StyleSheet`. Exemplos de formulário e ação disponíveis no app atual incluem [TextField](../src/components/TextField.tsx), [PrimaryButton](../src/components/PrimaryButton.tsx) e [SecondaryButton](../src/components/SecondaryButton.tsx).
- CSS de componentes — não há.
- `prototipo.html` de feature aprovado e reutilizável como moldura do app — não há.

Critérios de revisão visual: paleta coerente, contraste real, safe areas, escala de texto, hierarquia/CTA, estados obrigatórios, acessibilidade de navegação, fidelidade aos dados e consistência entre módulos. Validar em Android de tela pequena e grande, teclado aberto e fonte ampliada; testes de comportamento complementam inspeção visual. Não declarar implementação ou acessibilidade verificadas só com o documento.

## 10. Protótipos e status

O painel de sete telas apresentado no chat em 14/12/2026 é a referência de direção visual. As simulações HTML ([superapp](design/prototipos/conceito-rootora.html), [feedback](design/prototipos/feedback.html)) foram atualizadas nesta revisão complementar para a nova paleta e navegação. Ver [instruções e limitações](design/prototipos/README.md). São demonstrações locais com dados fictícios, não componentes de produção. A imagem do painel não é protótipo funcional nem biblioteca de componentes; revisar protótipos navegáveis por feature conforme este sistema. A navegação de cinco destinos, regras de confirmação e métricas válidas prevalecem sobre simplificações da imagem.
