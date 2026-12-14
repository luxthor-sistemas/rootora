---
name: iniciar-feature
description: Começa uma feature - recebe a spec vinda do chat (de qualquer pasta) ou especifica aqui uma feature pequena, valida, resolve lacunas com o responsável, cria a branch feat/<NNN-nome> e gera o plano.md. Use quando o usuário disser "inicia a feature X", "importa a spec", "nova feature" ou apontar um arquivo de spec.
argument-hint: "<NNN-nome | caminho da spec.md | descrição curta da feature>"
---

Entrada: o que o responsável passou ao chamar a skill.

## 1. Árvore e branch base
- `git status --porcelain`: mudança não commitada, pare e mostre.
- Resolva a integração com `base=$(bash scripts/harness/base.sh nome)`; se falhar, pare. Neste projeto é `release/rootora-2.0`. Nunca use a `main` como base de feature da 2.0.
- `git fetch origin` (se houver remoto). Se existe `origin/feat/<NNN-nome>` (spec publicada pelo chat), pule a troca para a integração e vá ao passo 2, caso "publicada pelo chat".
- Senão: `git switch "$base" && git pull --ff-only` (sem remoto, só `git switch "$base"`). Se não existir a branch local e existir no remoto, crie rastreando `origin/$base`. Não prossiga se a integração falhar.

## 2. Obter a spec
- **Publicada pelo chat na branch `origin/feat/<NNN-nome>`:** confira que pertence à linha de integração 2.0 (a base comum inclui a fundação 2.0); se foi criada da main antiga, pare e informe. `git switch feat/<NNN-nome>` (cria a local rastreando o remoto) e `git pull --ff-only`. Confira que `docs/specs/<NNN-nome>/spec.md` está lá e que `prototipo.html` existe se a spec diz "Tela: sim". Não mova nada. Pule o "Branch e registro" que cria a branch: ela já existe.
- **Veio do chat por download:** aceite o caminho em qualquer pasta (ex.: `~/Downloads/spec.md`). Procure `prototipo.html` ao lado. Sem número: próximo livre em `docs/specs/`, conferido com `docs/roadmap.md`. Mova para `docs/specs/<NNN-nome>/`.
- **Já está em `docs/specs/<NNN-nome>/`:** use.
- **Não há spec e a feature é pequena** (até 3 CA, sem tela nova, sem trilha crítica): especifique aqui. Entrevista curta, uma pergunta por vez com a sua recomendação, e grave no modelo `docs/specs/_modelo/spec.md`. Fonte das regras: "decisão do responsável em <data de hoje>".
- **Não há spec e a feature é maior:** pare e recomende especificar no chat (`chat/INSTRUCOES-PROJETO.md`). Lá ele tem os documentos do cliente e o protótipo.

## 3. Validar (barato, antes de gastar com planejamento)
- `python3 scripts/harness/verificar_spec.py docs/specs/<NNN-nome>`.
- Leia a spec inteira uma vez: regra ambígua, mensagem de erro sem texto, tela sem estados, conflito com o "Não inclui" do `docs/product-overview.md` ou com `docs/glossario.md`.
- **Testabilidade** (a revisão julga cada teste pelo "Entra por" e pelo "Confere", então a prova tem de estar escrita na spec): para cada CT, "Entra por" nomeia uma porta real da produção e "Confere" um efeito observável (não "retorna ok"); valor esperado de cálculo e limite está na spec; recurso por ID tem CT de isolamento; concorrência (saldo, estoque, "só um pode") tem CT; toda ameaça da seção 6 aponta para CA/RN/SEG. O que o script já cobre (forma, mensagem de erro, isolamento, ameaça sem controle) você não repete.
- Trilha: se a spec diz "padrão" mas toca algo de `.agents/trilha-critica.txt` (auth, permissões, regras do Firebase, pagamento, dados pessoais), corrija para "crítica" e avise.
- **Forma** (ID faltando, formatação, CT sem nome): corrija você.
- **Lacuna de regra:** não mande de volta para o chat. Pergunte ao responsável aqui, todas as lacunas numa rodada, cada uma com a sua recomendação. Grave as respostas na spec (regra com fonte "decisão do responsável em <data>" e linha na seção "Decisões do esclarecimento"). Volte ao chat só se a resposta mudar tela ou fluxo de forma que exija novo protótipo.

## 4. Branch e registro
- `git switch -c feat/<NNN-nome>` (ou troque para ela, se já existe, caso da spec publicada pelo chat).
- Termos novos que não estão em `docs/glossario.md`: acrescente. Roadmap: "em implementação". Spec: "aprovada".

## 5. Planejar, com o custo certo
- **Subagente `arquiteto`** (modelo forte) quando: trilha crítica, **ou** mais de 4 CA, **ou** mudança em mais de uma camada (dados + API + tela), **ou** schema/migration/regra do Firebase. Passe só: "planejar `docs/specs/<NNN-nome>`".
- **Na própria sessão**, seguindo a skill `planejar`, para o resto (feature pequena, uma camada). Planejar com o modelo forte uma feature de 2 CA desperdiça tokens sem ganho de qualidade.
- Sem subagentes disponíveis: skill `planejar` na sessão.

## 6. Commit e retorno
Se a spec veio da branch publicada pelo chat, ela segue naquela branch (o commit do chat fica no histórico). Commit `docs(<NNN-nome>): spec e plano`. Retorno em até 8 linhas: branch, trilha, quem planejou, fatias (número, tag, título), riscos e o próximo passo: `implementar` (uma fatia) ou `implementar todas`.
