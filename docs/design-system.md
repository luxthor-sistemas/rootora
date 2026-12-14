# Rootora 2.0 — Design System

Status: direção criativa proposta, 2026-12-14. Referência para protótipos; tokens não estão implementados no app. Wellness Tech Premium: simples, marcante, natural e tecnológico, sem infantilização ou excesso de gráficos.

## Princípios
Uma ação dominante por tela; informação útil antes de métricas; texto direto, sem culpa; recomeço sempre possível. Ícones acompanhados de rótulos quando ambíguos. Contraste verificável (WCAG AA como meta), fonte dinâmica, leitor de tela, foco e ordem de navegação, toque >=48dp no Android, não depender só de cor. Respeitar redução de movimento e safe areas.

## Tokens iniciais (tema claro)
| Token | Valor | Uso |
|---|---|---|
| primary | #204735 | ação principal/texto de destaque |
| onPrimary | #FFFFFF | texto sobre primary |
| secondary | #78967A | detalhes e gráficos, não texto pequeno sem contraste |
| accent | #B8D5A8 | progresso e fundos suaves |
| background | #F3F5F0 | fundo |
| surface | #FFFFFF | cartões e sheets |
| text | #202822 | texto principal |
| muted | #536653 | texto secundário |
| border | #DCE3DA | divisores |
| success | #2F6B45 | confirmação |
| warning | #875A19 | alerta |
| error | #A12C32 | erro |
| focus | #305C89 | contorno de foco |
Escala 4/8/12/16/24/32/48dp; raios 8/12/16/24dp; sombra discreta. Tipografia proposta: sistema (Roboto no Android), tamanhos 12/14/16/20/24/32sp, line-height confortável, títulos semibold. Fontes e tema escuro dependem de validação, não bloquear o núcleo. Ícones Lucide existentes. Tokens semânticos centralizados futuramente em apps/mobile/src/shared/theme/; não espalhar hex.

## Componentes
AppBar (saudação/data/perfil), BottomTabs (5 destinos), PrimaryButton, SecondaryButton, TextButton, Card, ActivityRow (tipo, título, hora, estado e ação), ProgressCard, MetricCard (período, cobertura, legenda), HabitChip, EmptyState, Skeleton, InlineError, ConsentSheet, ConfirmActionSheet, FormField, Toast, DatePicker, RatingSelector interno acessível. Variantes normal/pressionado/desabilitado/carregando/foco; erros inline e recuperação. Ações destrutivas confirmadas; evitar botões falsos ou navegação escondida.

## Navegação proposta
| Aba | Primeira tela | Jornadas |
|---|---|---|
| Hoje | saudação, próxima ação, rotina e progresso | concluir, reagendar, iniciar foco |
| Rotina | dia/semana e disponibilidade | criar atividade, repetir, editar |
| Assessor | conversa e propostas | revisar alterações, confirmar/recusar |
| Minha vida | áreas de hábitos, saúde, compras, preferências | treinos, refeições, água, sono, conta |
| Evolução | semana/mês, comparações e uso de tela | abrir relatório, selecionar período |
Perfil e privacidade acessíveis por cabeçalho. Permissões solicitadas no contexto, não obrigatórias na abertura. Evitar telas com abas dentro de abas.

## Jornadas e estados
Onboarding: propósito → objetivos/disponibilidade → primeira rotina → início; permissões opcionais explicadas separadamente. Hoje: sem atividades mostra criar plano; offline mostra dados disponíveis e pendências; erros preservam entradas. Rotina: reagendar não apaga histórico. Assessor: digitando/gerando, proposta estruturada com diferenças e impacto, confirmar/recusar, erro e quota; nenhuma escrita silenciosa. Uso: sem permissão, sem dados, cobertura parcial e zero medido são distintos. Saúde: editar plano, registrar execução, indicar limitações; sem diagnóstico. Feedback interno: 1–5 estrelas com texto e categorias, enviar/cancelar, erro e confirmação. Avaliação da loja usa UI nativa não customizada, independente da pesquisa; sem botão manual na proposta atual.

## Mapa de telas e integração
Consultar [mapa de telas e jornadas](design/screen-map.md) para todos os módulos do superapp. Treinos, refeições, compras, hidratação e sono ficam em Minha vida e se conectam às atividades de Hoje/Rotina; não criar navegação paralela nem duplicar cadastros. Assessor é destino único e suas propostas apresentam prévia das alterações. Cada protótipo futuro deve representar as jornadas próprias do módulo e o retorno à rotina.

## Protótipos
[Conceito de navegação](design/prototipos/conceito-rootora.html) e [feedback interno](design/prototipos/feedback.html) são simulações, não especificações aprovadas nem UI de produção. Cada feature de tela exige protótipo e estados próprios na spec.
