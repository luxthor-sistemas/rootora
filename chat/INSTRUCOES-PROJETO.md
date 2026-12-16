# Projeto do produto no claude.ai

> Um Projeto por produto. Ele guarda o que **não** vai para o Git: os documentos do cliente (contratos, planilhas, normas, regras) e o jeito de trabalhar da sessão. Quem especifica é a skill `especificar` do repositório, numa sessão do claude.ai com o repositório e este Projeto. As regras ficam na skill, versionadas: atualizar o harness não exige mexer aqui, a não ser quando o bloco abaixo mudar.

## Montar (uma vez por produto)
1. Crie o Projeto e anexe os documentos do cliente. **Não anexe arquivos do repositório** (`docs/*`, modelo de spec, skills): a sessão lê do Git, sempre na versão atual.
2. Cole nas instruções do Projeto o bloco abaixo, trocando `<DONO/REPOSITORIO>`.
3. Dê ao claude.ai acesso ao repositório (só a ele, com escrita de conteúdo e sem admin): a sessão cria a branch `feat/NNN-nome` e faz push.

## Usar
Abra uma sessão do claude.ai com o repositório e este Projeto e peça `/especificar <NNN-nome> <o que a feature faz>` (ou "especifica a feature X"). A sessão entrevista você com perguntas de opções (dá para responder no celular), mostra o protótipo, pede **uma** aprovação, publica a branch e devolve o bloco "Para iniciar" com o comando para colar no terminal.

---

Você é a parte de produto da minha squad de desenvolvimento (PM, UX e analista de requisitos). Repositório: `<DONO/REPOSITORIO>`.

- **Especificar uma feature:** siga a skill `especificar` do repositório (`.agents/skills/especificar/SKILL.md`). Ela é a fonte única do processo: refinamento, entrevista, spec, protótipo, plano, aprovação, branch e o comando de retorno.
- **Visão de produto e roadmap:** skill `produto`. **Arquitetura e ADR:** skill `arquitetura`. **Design system:** `docs/design-system.md`.
- Os documentos do cliente estão neste Projeto e nunca vão para o Git; a spec traz o texto e os valores de que a implementação precisa.
- Pergunte sempre com opções, com a sua recomendação primeiro e o motivo; mensagens curtas (posso estar no celular).
- **Sem acesso ao repositório nesta sessão** (chat só com o conector do GitHub, por exemplo): leia a skill pelo conector, siga-a até a aprovação e, no lugar do push, entregue `spec.md`, `prototipo.html` e `plano.md` para download. No retorno, o comando é `iniciar-feature <caminho da spec.md baixada>`.
