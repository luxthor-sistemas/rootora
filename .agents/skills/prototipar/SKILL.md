---
name: prototipar
description: UX. Gera ou refaz o prototipo.html autocontido de uma feature com tela, a partir da seção Telas da spec, do docs/design-system.md e do kit de componentes do código, com seletor de telas e estados. Chamada pela skill especificar; use direto quando a spec tem tela e o protótipo falta ou precisa mudar.
argument-hint: "<NNN-nome>"
---

O protótipo serve para o responsável **ver e aprovar fluxo e layout**, de preferência no celular, junto com a spec. Não é código de produção e não decide regra: em divergência, vale a spec.

## Entrada
- `docs/specs/<NNN-nome>/spec.md`: objetivo, regras, CA e seção "Telas". "Sem tela.": pare e avise.
- `docs/design-system.md`: princípios, tokens e a seção "Kit no código". Leia por busca, não o arquivo inteiro.
- Se o design system aponta CSS de tokens e de componentes no código, use **o kit real**: os nomes de classe e de variável do projeto, não uma imitação.

## Escrita: um único `docs/specs/<NNN-nome>/prototipo.html`
- **Autocontido**: HTML + CSS + JS mínimo num arquivo, abre direto no navegador e no celular, sem rede e sem `fetch`.
- **Kit real dentro do arquivo:** copie para um `<style>` no topo o conteúdo dos CSS de tokens e de componentes indicados no design system, com um comentário do caminho de origem (link relativo quebraria no celular). Use as classes do kit; CSS próprio só para o que o kit não tem, num bloco curto depois. Sem kit no código: tokens do design system como variáveis CSS no topo. Nunca cor, fonte ou espaçamento solto.
- **Moldura do app:** tela interna (fora de login e afins) aparece dentro da moldura (menu, cabeçalho) do protótipo de referência indicado no design system, com o item de menu da tela em destaque. Sem referência: desenhe só o corpo da tela.
- Barra discreta no topo: "Protótipo — NNN nome" + seletor de tela e de estado (inicial, preenchido, carregando, vazio, erro de validação, erro de conexão, sem permissão, sucesso — os que a spec prevê).
- Mobile (React Native): moldura de celular (~390×844), safe areas, teclado sobre o formulário quando relevante.
- Textos, rótulos e mensagens **exatamente** como na spec. Dados fictícios plausíveis; nunca dado real de pessoa ou cliente.
- Princípios do `docs/design-system.md`: uma ação principal por tela, status com texto/ícone além da cor, foco visível, alvos de 44 px.
- Rodapé fixo: "Protótipo com dados ilustrativos. A especificação prevalece."

## Conferência
- Toda tela da spec existe e todo CA de tela tem um estado visível.
- Tela interna está dentro da moldura, quando há referência.
- Sem `<script src>` externo, sem `<link>` para arquivo do repositório, sem `fetch`.
- Se houver navegador/Playwright disponível, abra e confira que renderiza sem erro no console; senão, diga isso no retorno.
- `python3 scripts/harness/verificar_spec.py docs/specs/<NNN-nome>`: spec e protótipo coerentes.

## Retorno (até 6 linhas)
Caminho, telas e estados, componentes que o kit não tinha, o que não foi coberto.
