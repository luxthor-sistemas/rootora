#!/usr/bin/env bash
# Uso: bash scripts/harness/base.sh nome|ref|merge-base [raiz]
set -u
modo=${1:-nome}
root=${2:-${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}}
[ -n "$root" ] && cd "$root" || exit 1
nome=main
if [ -f .agents/base-branch.txt ]; then
  nome=$(cat .agents/base-branch.txt) || exit 1
fi
if ! git check-ref-format --branch "$nome" >/dev/null 2>&1 || [[ "$nome" == @* || "$nome" == -* || "$nome" == *[[:space:]]* ]]; then
  echo "base.sh: branch de integração inválida" >&2; exit 1
fi
case "$modo" in
  nome) printf "%s\n" "$nome"; exit 0 ;;
  ref|merge-base) ;;
  *) echo "base.sh: modo inválido" >&2; exit 1 ;;
esac
for ref in "refs/remotes/origin/$nome" "refs/heads/$nome"; do
  if git rev-parse -q --verify "$ref^{commit}" >/dev/null 2>&1; then
    if [ "$modo" = ref ]; then printf "%s\n" "$ref"; else git merge-base "$ref" HEAD; fi
    exit $?
  fi
done
echo "base.sh: integração $nome não encontrada; confira git fetch origin" >&2
exit 1
