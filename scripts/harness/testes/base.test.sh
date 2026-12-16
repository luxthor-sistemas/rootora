#!/usr/bin/env bash
# Regressão: a integração não é main; diff e risco não incluem mudanças já integradas.
set -eu
dir=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main
git config user.name teste
git config user.email teste@example.com
git commit -q --allow-empty -m base
main=$(git rev-parse HEAD)
git switch -q -c release/rootora-2.0
mkdir -p .agents src/api src/ui
printf "release/rootora-2.0\n" >.agents/base-branch.txt
printf "^src/api/\n" >.agents/trilha-critica.txt
printf "integrado\n" >src/api/integrado.ts
git add . && git commit -qm integracao
integracao=$(git rev-parse HEAD)
git switch -q -c feat/001-x
printf "novo\n" >src/ui/botao.ts
git add . && git commit -qm feature
export CLAUDE_PROJECT_DIR="$tmp"
[ "$(bash "$dir/base.sh" nome)" = release/rootora-2.0 ]
[ "$(bash "$dir/base.sh" merge-base)" = "$integracao" ]
[ "$main" != "$integracao" ]
trilha=$(bash "$dir/trilha.sh")
grep -q "^trilha=padrao" <<<"$trilha"
grep -q "src/ui/botao.ts" <<<"$trilha"
if grep -q "src/api/integrado.ts" <<<"$trilha"; then exit 1; fi
risco=$(bash "$dir/risco.sh")
grep -q "src/ui/botao.ts" <<<"$risco"
if grep -q "src/api/integrado.ts" <<<"$risco"; then exit 1; fi
printf "release/inexistente\n" >.agents/base-branch.txt
if bash "$dir/base.sh" merge-base >/dev/null 2>&1; then exit 1; fi
if bash "$dir/trilha.sh" >/dev/null 2>&1; then exit 1; fi
printf "nome invalido\n" >.agents/base-branch.txt
if bash "$dir/base.sh" nome >/dev/null 2>&1; then exit 1; fi
echo "base.test.sh: ok"
