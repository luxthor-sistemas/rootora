---
name: iniciar-feature
description: Começa a implementação de uma feature - recebe a branch publicada pela skill especificar (ou uma spec de qualquer pasta), valida spec e plano contra o código, resolve lacunas com o responsável e deixa a branch feat/<NNN-nome> pronta para o implementar. Sem spec, encaminha para a especificar. Use quando o usuário disser "inicia a feature X", "importa a spec" ou apontar um arquivo de spec.
argument-hint: "<NNN-nome | caminho da spec.md | descrição curta da feature>"
---

Entrada: o que o responsável passou ao chamar a skill.

## 1. Árvore e branch base
- `git status --porcelain`: mudança não commitada, pare e mostre.
- `git fetch origin` (se houver remoto). Se existe `origin/feat/<NNN-nome>` (publicada pela `especificar`), pule a troca para a `main` e vá ao passo 2, caso "publicada".
- Senão: `git switch main && git pull --ff-only`.

## 2. Obter a spec
- **Publicada pela `especificar` na branch `origin/feat/<NNN-nome>`:** `git switch feat/<NNN-nome>` (cria a local rastreando o remoto, ou só troca se você já está nela) e `git pull --ff-only`. Confira que `docs/specs/<NNN-nome>/` tem `spec.md`, `plano.md` e, se a seção Telas lista tela, `prototipo.html`. Não mova nada. Pule o "Branch e registro" que cria a branch: ela já existe.
- **Veio por download** (chat sem acesso ao repositório): aceite o caminho em qualquer pasta (ex.: `~/Downloads/spec.md`). Procure `prototipo.html` e `plano.md` ao lado. Sem número: próximo livre em `docs/specs/`, conferido com `docs/roadmap.md`. Mova para `docs/specs/<NNN-nome>/`.
- **Já está em `docs/specs/<NNN-nome>/`:** use.
- **Não há spec:** quem especifica é a skill `especificar` (fonte única da entrevista). Se a feature depende de documento do cliente ou tem tela para aprovar no celular, recomende rodá-la numa sessão do claude.ai com o repositório e o Projeto do produto (`chat/INSTRUCOES-PROJETO.md`); senão, ofereça rodá-la aqui. Ela termina com a branch publicada; depois, siga daqui com o nome.

## 3. Validar (barato, antes de gastar com planejamento)
- `python3 scripts/harness/verificar_spec.py docs/specs/<NNN-nome>` (confere também o `plano.md`, se existe).
- Leia a spec inteira uma vez: regra ambígua, mensagem de erro sem texto, tela sem estados, conflito com o "Não inclui" do `docs/product-overview.md` ou com `docs/glossario.md`.
- **Testabilidade** (a revisão julga cada teste pelo "Entra por" e pelo "Confere", então a prova tem de estar escrita na spec): para cada CT, "Entra por" nomeia uma porta real da produção e "Confere" um efeito observável (não "retorna ok"); valor esperado de cálculo e limite está na spec; recurso por ID tem CT de isolamento; concorrência (saldo, estoque, "só um pode") tem CT; toda ameaça da seção 6 aponta para CA/RN/SEG. O que o script já cobre (forma, mensagem de erro, isolamento, ameaça sem controle) você não repete.
- Trilha: se a spec diz "padrão" mas toca algo de `.agents/trilha-critica.txt` (auth, permissões, regras do Firebase, pagamento, dados pessoais), corrija para "crítica" e avise.
- **Forma** (ID faltando, formatação, CT sem nome): corrija você.
- **Lacuna de regra:** não mande de volta para a sessão de especificação. Pergunte ao responsável aqui, todas as lacunas numa rodada, cada uma com a sua recomendação. Grave as respostas na spec (regra com fonte "decisão do responsável em <data>" e linha na seção "Decisões do esclarecimento"). Volte à `especificar` só se a resposta mudar tela ou fluxo de forma que exija novo protótipo.

## 4. Branch e registro
- `git switch -c feat/<NNN-nome>` (ou troque para ela, se já existe, caso da branch publicada pela `especificar`).
- Termos novos que não estão em `docs/glossario.md`: acrescente. Roadmap: "em implementação". Spec: "aprovada".

## 5. Planejar, com o custo certo
- **`plano.md` já existe** (veio da `especificar`) e passou no passo 3: não replaneje. Cada fatia é conferida contra o código na hora de executar (`implementar`, passo 0). Vá ao passo 6.
- **Subagente `arquiteto`** (modelo forte) quando: trilha crítica, **ou** mais de 4 CA, **ou** mudança em mais de uma camada (dados + API + tela), **ou** schema/migration/regra do Firebase. Passe só: "planejar `docs/specs/<NNN-nome>`".
- **Na própria sessão**, seguindo a skill `planejar`, para o resto (feature pequena, uma camada). Planejar com o modelo forte uma feature de 2 CA desperdiça tokens sem ganho de qualidade.
- Sem subagentes disponíveis: skill `planejar` na sessão.

## 6. Commit e retorno
Se a spec veio da branch publicada pela `especificar`, ela segue naquela branch (o commit dela fica no histórico). Commit `docs(<NNN-nome>): spec e plano` só do que você mudou (nada mudou: sem commit). Retorno em até 8 linhas: branch, trilha, quem planejou, fatias (número, tag, título), riscos e o próximo passo: `implementar` (uma fatia) ou `implementar todas`.
