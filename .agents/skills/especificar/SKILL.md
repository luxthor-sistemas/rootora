---
name: especificar
description: Refina e especifica uma feature numa sessão só - entrevista o responsável até não sobrar dúvida, escreve spec.md, prototipo.html (se tem tela) e plano.md e, com uma única aprovação, cria a branch feat/<NNN-nome>, faz commit e push e devolve o comando para iniciar no terminal. Caminho normal: sessão do claude.ai com o repositório e o Projeto do produto. Use quando o responsável pedir "especificar", "nova feature", "spec de X" ou descrever uma feature que ainda não tem spec.
argument-hint: "[NNN-nome] [o que a feature faz]"
---

Entrada: o que o responsável passou ao chamar a skill.

**Onde roda.** De preferência numa sessão do claude.ai com o repositório e o Projeto do produto: os documentos do cliente (contratos, planilhas, normas) ficam no Projeto, fora do Git, e o protótipo se vê no celular. Também roda no Claude Code ou no Codex local, para feature que não depende de documento do cliente. Em qualquer caso a sessão precisa do repositório: ela lê o código, grava em `docs/` e faz push.

**Ritmo.** O responsável pode estar no celular. Trabalhe sem confirmações intermediárias: há **um único ponto de aprovação** (passo 7). Pergunte sempre com a ferramenta de perguntas com opções (no Claude, `AskUserQuestion`), com a sua recomendação como primeira opção e o motivo; nunca em texto solto. Mensagens curtas.

## 1. Branch
- Nome `NNN-nome-kebab` (minúsculas, sem acento). Sem número: o próximo livre, olhando `docs/specs/` e `docs/roadmap.md`. Sem nome nem descrição: pergunte.
- `git status --porcelain`: se houver alteração, pare e mostre.
- `git fetch origin`, `git switch main`, `git pull --ff-only`.
- Se a branch `feat/<NNN-nome>` já existe (local ou em `origin`), troque para ela e continue de onde parou. Senão, `git switch -c feat/<NNN-nome>`.
- **Trilha crítica** se a feature toca um caminho de `.agents/trilha-critica.txt` ou trata de autenticação, permissões, pagamento, dados pessoais ou regras do Firebase; senão **padrão**. A trilha muda o rigor da conferência (passo 6) e da revisão, não o fluxo.

## 2. Contexto (por busca: leia a seção, não o arquivo inteiro)
- `docs/product-overview.md` (Inclui / Não inclui) e a linha da feature em `docs/roadmap.md`. Fora do escopo não entra na spec.
- Documentos do cliente: no Projeto (no claude.ai, pela ferramenta de Projetos). Se faltar o que a regra precisa, pergunte; não invente.
- `docs/glossario.md`, as seções relevantes de `docs/architecture.md` e os ADRs do assunto em `docs/adr/`.
- Specs que já existem e que a feature toca (`docs/specs/*/spec.md`): para não contradizer regra nem reusar um nome com outro sentido.
- **Código que a feature toca** (busca; subagente `explorador` se a busca for ampla): entidades, tabelas ou coleções, rotas, telas, mensagens e permissões que já existem, e quem consome o que vai mudar. Comportamento atual que muda entra na spec como regra ou critério; nunca suponha o que o código já faz.
- Skill `seguranca`, os itens que a feature toca. `[decisão]` vira regra (pergunta na entrevista se a documentação não responde); `[CA]` vira critério com CT; `[padrão]` **não entra na spec** (cite "padrão: SEG-xx" na tabela de ameaças). Não reclassifique: item que parecer no destino errado é pergunta ao responsável, registrada em "Decisões do esclarecimento".

## 3. Refinar (antes de entrevistar o detalhe)
- **Problema real:** quem sente a dor, com que frequência, como resolve hoje. Sem resposta, a feature não entra.
- **Escopo enxuto:** para cada item, a primeira versão funciona sem ele? O que puder sair vai para "Não inclui", com o motivo.
- **Tamanho:** mais de ~10 dias ou ~8 fatias, proponha dividir em features menores, cada uma com spec e branch próprias. Especifique só a primeira e acrescente as outras ao `docs/roadmap.md`.

## 4. Entrevista
A spec só fecha sem nenhuma dúvida.
- Liste as lacunas ao ler o contexto. Resolva pela documentação o que ela já responde, citando a fonte.
- O resto: **uma pergunta por vez**. Cubra: regras e exceções; valores, limites e vigência; permissões (quem pode o quê); estados e transições; telas, campos e mensagens exatas; casos de borda (vazio, limite, duplicado, sem permissão, outro tenant, duas ações simultâneas, sem conexão no mobile); dados que já existem (registros antigos diante de campo ou regra nova); configuração nova (variável de ambiente, índice, serviço externo); o que fica fora.
- A cada rodada, diga quantos tópicos faltam ("faltam ~4: permissões, bordas, telas, mensagens").
- **Vocabulário:** termo de negócio que conflite com `docs/glossario.md` (mesmo nome para outra coisa, outro nome para a mesma coisa): pergunte qual prevalece. Não deixe os dois circulando.
- **Decisão estrutural:** se passa nos três filtros de ADR da skill `arquitetura` (difícil de reverter, surpreendente sem contexto, trade-off real), crie o ADR por ela e cite-o como fonte da regra. Senão, uma linha em "Decisões do esclarecimento".
- Dúvida que depende de terceiro (cliente, contador, jurídico): peça uma decisão explícita, assumir (com motivo e quando revisar) ou tirar do escopo. Nunca deixe em aberto e nunca invente regra de negócio.
- Dúvida nova durante a escrita volta para esta etapa.

## 5. Escrita
Modelos em `docs/specs/_modelo/`; grave em `docs/specs/<NNN-nome>/`.
- **`spec.md`**, autossuficiente (quem implementa não vê esta conversa nem os documentos do cliente):
  - toda RN com fonte (documento do cliente, lei, ADR ou "decisão do responsável em AAAA-MM-DD" com a data de hoje) e com o texto e os valores de que a implementação precisa;
  - CA em Dado/Quando/Então apontando para a RN; CA de erro cita a mensagem exata entre aspas;
  - estados e transições, ou "Sem estado.";
  - CT com **Entra por** (porta de produção) e **Confere** (efeito observável); recurso por ID tem CT de isolamento; concorrência tem CT;
  - tabela de ameaças (trilha crítica, dado pessoal ou endpoint com ID): abuso (outro tenant, sem permissão, anônimo), duas execuções simultâneas, o que vai para banco e log, o que a resposta ou o erro revelam, o ator de rotinas sem sessão;
  - valor esperado de cálculo vem da fonte (cliente, contador, planilha); sem ela, pergunte. Não calcule por conta própria;
  - seção que não se aplica: "Não se aplica.". Status: `rascunho` até a aprovação.
- **Glossário:** termo novo que fechar entra em `docs/glossario.md` na hora, não em lote no fim.
- **Telas:** com tela nova ou alterada, preencha a seção Telas (tela, campos e ações, estados, CA) e siga a skill `prototipar` para gerar `prototipo.html` na mesma pasta. Sem tela: "Sem tela." na seção e nenhum protótipo.
- **Plano:** siga a skill `planejar` para gerar o `plano.md` contra o código de hoje (impacto, fatias, contratos públicos, matriz de rastreabilidade). Ele é conferido de novo contra o código antes de cada fatia (`implementar`): decida aqui o contrato público e deixe o detalhe interno para quem implementa.

## 6. Conferência antes de mostrar
- `python3 scripts/harness/verificar_spec.py docs/specs/<NNN-nome>` verde (forma, fontes, CA↔CT, mensagens, isolamento, ameaças, tela↔protótipo, CA e CT no plano, caminhos do plano).
- O que o script não vê: regra que admite duas leituras; conflito com o "Não inclui" ou com o glossário; item `[decisão]`/`[CA]` da `seguranca` que se aplica e não está na spec, ou item `[padrão]` copiado como regra; decisão estrutural sem ADR; CA de tela sem estado visível no protótipo; CT de cálculo sem valor esperado.
- **Trilha crítica ou mais de 6 CA:** acione o subagente `revisor-spec` (ele não escreveu a spec) com o caminho da pasta e, se a spec cita documento do cliente, os trechos citados como fonte, colados (não estão no Git). Corrija o que ele apontar; o que for regra volta à entrevista. Sem subagentes: faça você essa leitura numa passada própria, como quem não escreveu.

## 7. Aprovação (único ponto de parada)
Resumo para ler no celular, em até 25 linhas:
- objetivo (1 linha), trilha e branch;
- regras: ID e uma linha cada; critérios: quantidade e uma linha cada; cenários: quantidade e bordas cobertas;
- fatias: número, tag e título;
- telas e protótipo: no claude.ai, envie o `prototipo.html` para o responsável abrir no celular; local, dê o caminho;
- termos novos do glossário e ADRs criados;
- decisões de segurança: `SEG-xx → RN-yy`, uma linha cada;
- arquivos.

Depois pergunte "Aprovar a especificação de <NNN-nome>?", com as opções **Aprovar e enviar** e **Ajustar** (o responsável descreve o ajuste). Ajuste: altere, mostre só o que mudou e pergunte de novo. Nada de commit antes da aprovação.

## 8. Envio, depois da aprovação
1. Status da spec: `aprovada`. Linha da feature em `docs/roadmap.md`: `especificada` (crie a linha se não existir).
2. `git add` só do que mudou: `docs/specs/<NNN-nome>/`, `docs/glossario.md`, `docs/roadmap.md` e, se houve ADR, `docs/adr/` e `docs/architecture.md`.
3. `git commit -m "docs(<NNN-nome>): spec, protótipo e plano"` (sem protótipo: "spec e plano").
4. `git push -u origin feat/<NNN-nome>`.
5. Não abra PR e não escreva fora de `docs/`. A partir daqui a branch é da implementação; não volte a alterá-la nesta sessão.

## 9. Retorno: o bloco "Para iniciar"
Até 12 linhas, pronto para copiar. Inclua a linha de cada ferramenta que o projeto usa: `.claude/` no repositório → Claude Code; `.codex/` → Codex.

```
Spec publicada: feat/<NNN-nome> · <commit curto>
<trilha> · <n> CA · <n> fatias · <telas ou "sem tela">

Na pasta do projeto:
git fetch origin && git switch feat/<NNN-nome>

Claude Code:  claude "/iniciar-feature <NNN-nome>"
Codex:        codex '$iniciar-feature <NNN-nome>'
```

No Codex, aspas simples: com aspas duplas o shell troca `$iniciar` por uma variável vazia. Se a skill rodou no próprio terminal, em vez do bloco ofereça seguir com `iniciar-feature <NNN-nome>` na mesma sessão.
