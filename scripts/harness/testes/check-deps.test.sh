#!/usr/bin/env bash
# Dependência obrigatória ausente não pode ser check verde.
set -eu
dir=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q -b main
printf '{"scripts":{"test":"exit 1"}}\n' >package.json
export CLAUDE_PROJECT_DIR="$tmp"
if saida=$(bash "$dir/check.sh" completo 2>&1); then echo "FALHOU: check sem dependências passou"; exit 1; fi
grep -q "FALHA" <<<"$saida"
echo "check-deps.test.sh: ok"
