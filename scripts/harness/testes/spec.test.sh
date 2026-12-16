#!/usr/bin/env bash
# Testes do verificar_spec.py: o modelo cru tem de falhar; uma spec completa tem de passar; cada defeito de
# testabilidade (Entra por/Confere, mensagem de erro, isolamento, ameaça sem controle, RN órfã) tem de ser pego.
set -u
dir=$(cd "$(dirname "$0")/.." && pwd)
raiz=$(cd "$dir/../.." && pwd)
# Sem pasta temporária, $tmp vazio faria o teste escrever no projeto real (git, .harness/auditoria.log).
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "$(basename "$0"): mktemp -d falhou (TMPDIR=${TMPDIR:-}); nada foi rodado" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
falhas=0
falha() { echo "FALHOU: $*"; falhas=$((falhas+1)); }
passa() { python3 "$dir/verificar_spec.py" "$1" >/dev/null 2>&1; }

cp -r "$raiz/docs/specs/_modelo" "$tmp/modelo"
passa "$tmp/modelo" && falha "modelo cru passou"

mkdir -p "$tmp/base"
cat >"$tmp/base/spec.md" <<'SPEC'
# 001 — Cadastro de tarefa
- **Status:** aprovada
- **Trilha:** padrão
## 3. Regras de negócio
| ID | Regra | Fonte |
|---|---|---|
| RN-01 | Título obrigatório, até 120 caracteres | decisão do responsável em 2026-11-20 |
## 6. Permissões e dados sensíveis
**Ameaças**
| Ameaça | Controle (RN, CA ou "padrão: SEG-xx") |
|---|---|
| Título vazio grava lixo | CA-02 |
## 7. Telas
Sem tela.
## 8. Critérios de aceite
- **CA-01 (fluxo principal):** Dado um usuário logado, quando cria tarefa com título, então ela aparece na lista. (RN-01)
- **CA-02 (erro):** Dado título vazio, quando salva, então aparece "Informe o título" e nada é gravado. (RN-01)
## 9. Cenários de teste
| CT | CA | Cenário | Entra por | Confere |
|---|---|---|---|---|
| CT-01 | CA-01 | cria tarefa válida | POST /tarefas com sessão real | 201 e linha gravada |
| CT-02 | CA-02 | título vazio | POST /tarefas com título vazio | 422 com a mensagem e tabela vazia |
SPEC

novo() { rm -rf "${tmp:?}/$1"; cp -r "$tmp/base" "$tmp/$1"; }
trocar() { sed -i "$2" "$tmp/$1/spec.md"; }

passa "$tmp/base" || { falha "spec completa não passou"; python3 "$dir/verificar_spec.py" "$tmp/base"; }

novo t1; trocar t1 's/| POST \/tarefas com título vazio |/| |/'
passa "$tmp/t1" && falha "CT sem 'Entra por' passou"
novo t2; trocar t2 's/| 422 com a mensagem e tabela vazia |/| |/'
passa "$tmp/t2" && falha "CT sem 'Confere' passou"
novo t3; trocar t3 's/então aparece "Informe o título" e/então aparece uma mensagem e/'
passa "$tmp/t3" && falha "CA de erro sem mensagem exata passou"
novo t4; trocar t4 's/| Título vazio grava lixo | CA-02 |/| Título vazio grava lixo | |/'
passa "$tmp/t4" && falha "ameaça sem controle passou"
novo t5; trocar t5 's/| Título vazio grava lixo | CA-02 |/| Título vazio grava lixo | CA-09 |/'
passa "$tmp/t5" && falha "ameaça citando CA inexistente passou"
novo t6
sed -i '/^| RN-01 /a | RN-02 | Regra órfã | decisão do responsável em 2026-11-20 |' "$tmp/t6/spec.md"
passa "$tmp/t6" && falha "RN sem uso passou"
novo t7; trocar t7 's/| Título vazio grava lixo | CA-02 |/| Título vazio grava lixo | CA-02 |\n| Acesso a tarefa por ID de outro tenant | padrão: SEG-10 |/'
passa "$tmp/t7" && falha "acesso por ID sem CT de isolamento passou"
trocar t7 's/| CT-02 | CA-02 |/| CT-03 | CA-01 | outro tenant lê tarefa por ID | GET \/tarefas\/id como usuário do tenant B | 404 e ausente na listagem |\n| CT-02 | CA-02 |/'
passa "$tmp/t7" || { falha "com CT de isolamento deveria passar"; python3 "$dir/verificar_spec.py" "$tmp/t7"; }

# Formato antigo (coluna única "Prova") continua aceito
novo t8
python3 - "$tmp/t8/spec.md" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p,encoding="utf-8").read()
s=s.replace("| CT | CA | Cenário | Entra por | Confere |\n|---|---|---|---|---|","| CT | CA | Cenário | Prova |\n|---|---|---|---|")
s=s.replace("| POST /tarefas com sessão real | 201 e linha gravada |","| POST com sessão real → linha gravada |").replace("| POST /tarefas com título vazio | 422 com a mensagem e tabela vazia |","| mensagem e tabela vazia |")
open(p,"w",encoding="utf-8").write(s)
PY
passa "$tmp/t8" || { falha "formato antigo (Prova) deveria passar"; python3 "$dir/verificar_spec.py" "$tmp/t8"; }

# Plano precisa conter todos os CA e CT
novo t9
cat >"$tmp/t9/plano.md" <<'PLANO'
# Plano — 001
### [ ] Fatia 01 · api — criar tarefa
- **Entrega:** CA-01, CA-02 · **Testes:** CT-01
PLANO
passa "$tmp/t9" && falha "plano sem CT-02 passou"
sed -i 's/CT-01/CT-01, CT-02/' "$tmp/t9/plano.md"
passa "$tmp/t9" || { falha "plano completo deveria passar"; python3 "$dir/verificar_spec.py" "$tmp/t9"; }
sed -i 's/CA-01, CA-02/CA-01/' "$tmp/t9/plano.md"
passa "$tmp/t9" && falha "plano sem CA-02 passou"

# Tela: a seção Telas decide; com tela exige protótipo na pasta, "Sem tela." não pode ter protótipo
novo t10
python3 - "$tmp/t10/spec.md" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding="utf-8").read()
s=s.replace("## 7. Telas\nSem tela.\n", "## 7. Telas\n| Tela | Campos e ações | Estados | CA |\n|---|---|---|---|\n| Nova tarefa | título; salvar | inicial, erro de validação, sucesso | CA-01, CA-02 |\n")
open(p,"w",encoding="utf-8").write(s)
PY
passa "$tmp/t10" && falha "spec com tela sem protótipo passou"
touch "$tmp/t10/prototipo.html"
passa "$tmp/t10" || { falha "spec com tela e protótipo deveria passar"; python3 "$dir/verificar_spec.py" "$tmp/t10"; }
novo t12; touch "$tmp/t12/prototipo.html"
passa "$tmp/t12" && falha "\"Sem tela.\" com protótipo passou"
novo t16; sed -i 's/^Sem tela\.$/Não se aplica./' "$tmp/t16/spec.md"
passa "$tmp/t16" || { falha "Telas \"Não se aplica.\" deveria valer como sem tela"; python3 "$dir/verificar_spec.py" "$tmp/t16"; }
novo t13; sed -i '/^## 7. Telas$/,/^Sem tela\.$/d' "$tmp/t13/spec.md"
passa "$tmp/t13" && falha "spec sem a seção Telas passou"
# Cabeçalho antigo "Tela:": sozinho ainda vale; se existe a seção, tem de concordar com ela
sed -i 's/^- \*\*Trilha:\*\* padrão$/&\n- **Tela:** sim/' "$tmp/t13/spec.md"
passa "$tmp/t13" && falha "cabeçalho 'Tela: sim' sem seção e sem protótipo passou"
novo t14; sed -i 's/^- \*\*Trilha:\*\* padrão$/&\n- **Tela:** sim/' "$tmp/t14/spec.md"; touch "$tmp/t14/prototipo.html"
passa "$tmp/t14" && falha "cabeçalho 'Tela: sim' contra seção \"Sem tela.\" passou"

# Plano: arquivo em "Alterar" tem de existir (senão é "Criar")
novo t15
cat >"$tmp/t15/plano.md" <<'PLANO'
# Plano — 001
## Impacto
- **Alterar:** `scripts/harness/nao-existe.sh` — rota nova
### [ ] Fatia 01 · api — criar tarefa
- **Entrega:** CA-01, CA-02 · **Testes:** CT-01, CT-02
PLANO
passa "$tmp/t15" && falha "plano alterando arquivo inexistente passou"
sed -i 's#scripts/harness/nao-existe.sh#scripts/harness/check.sh#' "$tmp/t15/plano.md"
passa "$tmp/t15" || { falha "plano alterando arquivo que existe deveria passar"; python3 "$dir/verificar_spec.py" "$tmp/t15"; }

# Spec concluída (escrita antes das regras de testabilidade) não é reprovada por elas
novo t11; trocar t11 's/então aparece "Informe o título" e/então aparece uma mensagem e/'
passa "$tmp/t11" && falha "pré-condição: CA sem mensagem deveria falhar"
trocar t11 's/\*\*Status:\*\* aprovada/**Status:** concluída/'
passa "$tmp/t11" || { falha "spec concluída não deveria cair nas regras novas"; python3 "$dir/verificar_spec.py" "$tmp/t11"; }

[ "$falhas" -eq 0 ] && echo "spec.test.sh: ok" || { echo "spec.test.sh: $falhas falha(s)"; exit 1; }
