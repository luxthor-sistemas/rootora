#!/usr/bin/env bash
# Testes do rastrear.py num projeto temporário: teste ausente, pulado, evidência falsa, teste enfraquecido.
set -u
dir=$(cd "$(dirname "$0")/.." && pwd)
# Sem pasta temporária, $tmp vazio faria o teste escrever no projeto real (git, .harness/auditoria.log).
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "$(basename "$0"): mktemp -d falhou (TMPDIR=${TMPDIR:-}); nada foi rodado" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
falhas=0
falha() { echo "FALHOU: $*"; falhas=$((falhas+1)); }

mkdir -p "$tmp/scripts/harness" "$tmp/docs/specs/001-x" "$tmp/src"
cp "$dir/rastrear.py" "$dir/base.sh" "$tmp/scripts/harness/"
cd "$tmp" || exit 1
git init -q -b main . && git config user.email t@t && git config user.name t
cat >src/a.test.ts <<'T'
describe("tarefa", () => {
  it("CT-01: cria tarefa válida", () => {
    expect(criar("a")).toBe(1);
    expect(listar()).toHaveLength(1);
  });
  it("CT-02: título vazio", () => {
    expect(() => criar("")).toThrow("Informe o título");
  });
});
T
cat >docs/specs/001-x/spec.md <<'S'
| CT-01 | CA-01 | x | a | b |
| CT-02 | CA-02 | x | a | b |
S
plano() { cat >docs/specs/001-x/plano.md <<P
# Plano
## Matriz de rastreabilidade
| CT | Fatia | Arquivo do teste | Entra por | Confere | Evidência |
|---|---|---|---|---|---|
| CT-01 | 01 | \`src/a.test.ts\` | POST | linha | $1 |
| CT-02 | 01 | \`src/a.test.ts\` | POST | msg | $2 |
## Fatias
### [x] Fatia 01 · api — criar
P
}
rodar() { python3 scripts/harness/rastrear.py docs/specs/001-x "$@" >"$tmp/saida" 2>&1; }

git add -A && git commit -q -m base
git switch -q -c feat/001-x

plano 'src/a.test.ts:2 · vermelho: CT-01 falhou com "expected 1"' 'src/a.test.ts:6 · sem vermelho: tela'
rodar --fatia 1 || { falha "caso válido não passou"; cat "$tmp/saida"; }
rodar --final   || { falha "final válido não passou"; cat "$tmp/saida"; }
rodar           || { falha "padrão (fatias [x]) válido não passou"; cat "$tmp/saida"; }

plano 'src/a.test.ts:2' 'src/a.test.ts:6 · sem vermelho: tela'
rodar --fatia 1 && falha "evidência sem 'vermelho' passou"

plano 'src/a.test.ts:30 · vermelho: x' 'src/a.test.ts:6 · sem vermelho: tela'
rodar --fatia 1 && falha "evidência com linha que não leva o ID passou"

plano '' 'src/a.test.ts:6 · sem vermelho: tela'
rodar --fatia 1 && falha "evidência vazia passou"
rodar && falha "fatia [x] com evidência vazia passou no modo padrão"

plano 'src/a.test.ts:2 · vermelho: x' 'src/a.test.ts:6 · sem vermelho: tela'
echo "| CT-03 | CA-03 | x | a | b |" >>docs/specs/001-x/spec.md
rodar --final && falha "CT da spec fora da matriz passou"
sed -i '$d' docs/specs/001-x/spec.md

sed -i 's/it("CT-02:/it.skip("CT-02:/' src/a.test.ts
rodar --fatia 1 && falha "teste pulado passou"
sed -i 's/it.skip("CT-02:/it("CT-02:/' src/a.test.ts

sed -i 's/it("CT-02: título vazio"/it("título vazio"/' src/a.test.ts
rodar --fatia 1 && falha "teste sem ID no nome passou"
sed -i 's/it("título vazio"/it("CT-02: título vazio"/' src/a.test.ts

sed -i '/expect(listar/d' src/a.test.ts
rodar --fatia 1 && falha "teste que perdeu asserção passou"
echo "teste removido: a.test.ts — duplicava o CT-02" >>docs/specs/001-x/plano.md
rodar --fatia 1 || { falha "perda de asserção justificada deveria passar"; cat "$tmp/saida"; }

# Integração com o check.sh: a spec da branch feat/* entra sozinha, sem arquivos informados
cp "$dir/check.sh" "$dir/verificar_spec.py" scripts/harness/
sed -i 's/it("CT-02:/it.skip("CT-02:/' src/a.test.ts
plano 'src/a.test.ts:2 · vermelho: x' 'src/a.test.ts:6 · sem vermelho: tela'
bash scripts/harness/check.sh >"$tmp/saida" 2>&1 && falha "check.sh passou com teste pulado"
grep -q 'FALHA rastreio docs/specs/001-x' "$tmp/saida" || { falha "check.sh não rodou o rastrear na spec da branch"; cat "$tmp/saida"; }

[ "$falhas" -eq 0 ] && echo "rastrear.test.sh: ok" || { echo "rastrear.test.sh: $falhas falha(s)"; exit 1; }
