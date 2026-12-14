#!/usr/bin/env bash
# Testes do risco.sh: só docs/estilo/teste = risco nenhum; código de API ou construção perigosa = alto risco.
set -u
dir=$(cd "$(dirname "$0")/.." && pwd)
# Sem pasta temporária, $tmp vazio faria o teste escrever no projeto real (git, .harness/auditoria.log).
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "$(basename "$0"): mktemp -d falhou (TMPDIR=${TMPDIR:-}); nada foi rodado" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
falhas=0
falha() { echo "FALHOU: $*"; falhas=$((falhas+1)); }

cd "$tmp" || exit 1
git init -q -b main . && git config user.email t@t && git config user.name t
mkdir -p src/api src/ui docs
echo base >README.md && git add -A && git commit -q -m base
git switch -q -c feat/001-x

echo "# x" >docs/a.md; echo "a{}" >src/ui/estilo.css; echo "it('CT-01', () => {})" >src/ui/a.test.ts
git add -A && git commit -q -m "so docs, estilo e teste"
saida=$(bash "$dir/risco.sh")
grep -q '^risco=nenhum' <<<"$saida" || { falha "docs/estilo/teste deveria ser risco=nenhum"; echo "$saida"; }

echo "export const f = () => 1" >src/ui/botao.ts
echo "export const h = (r) => r.body.id" >src/api/pedidos.ts
echo "el.innerHTML = x" >src/ui/perigoso.ts
echo '{"scripts":{}}' >package.json
git add -A && git commit -q -m codigo
saida=$(bash "$dir/risco.sh")
grep -q '^risco=presente' <<<"$saida" || falha "código deveria ser risco=presente"
grep -q '^\* src/api/pedidos.ts' <<<"$saida" || falha "arquivo de API deveria ser alto risco"
grep -q '^\* src/ui/perigoso.ts' <<<"$saida" || falha "innerHTML deveria ser alto risco"
grep -q '^  src/ui/botao.ts' <<<"$saida" || falha "botao.ts deveria ser risco comum"
grep -q '^\* package.json' <<<"$saida" || falha "package.json deveria ser alto risco (quebra build)"
grep -q 'estilo.css\|a.md\|a.test.ts' <<<"$saida" && falha "arquivos ignorados apareceram na lista"

[ "$falhas" -eq 0 ] && echo "risco.test.sh: ok" || { echo "risco.test.sh: $falhas falha(s)"; exit 1; }
