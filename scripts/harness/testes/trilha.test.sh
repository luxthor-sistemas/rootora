#!/usr/bin/env bash
# Testes do trilha.sh: classificação da mudança (padrão, crítica, revisor) e --cobertura (quanto do projeto
# cai na trilha crítica, sem contar os arquivos do harness, com aviso acima de 30%).
set -u
dir=$(cd "$(dirname "$0")/.." && pwd)
# Sem pasta temporária, $tmp vazio faria o teste escrever no projeto real (git, .harness/auditoria.log).
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "$(basename "$0"): mktemp -d falhou (TMPDIR=${TMPDIR:-}); nada foi rodado" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
falhas=0
falha() { echo "FALHOU: $*"; falhas=$((falhas+1)); }

cd "$tmp" || exit 1
unset CLAUDE_PROJECT_DIR
git init -q -b main . && git config user.email t@t && git config user.name t
mkdir -p .agents src/auth src/ui src/pedidos scripts/harness
printf '# genéricos\n(^|/)auth/\n^\\.agents/\n^scripts/harness/\n' >.agents/trilha-critica.txt
printf '(^|/)auth/\n' >.agents/trilha-sensivel.txt
for f in src/ui/a.ts src/ui/b.ts src/pedidos/c.ts src/pedidos/d.ts src/pedidos/e.ts src/pedidos/f.ts src/pedidos/g.ts src/pedidos/h.ts src/pedidos/i.ts; do echo x >"$f"; done
echo x >src/auth/login.ts; echo x >scripts/harness/check.sh
git add -A && git commit -q -m base && git switch -q -c feat/001-x

echo y >>src/ui/a.ts
saida=$(bash "$dir/trilha.sh")
grep -q '^trilha=padrao$' <<<"$saida" || { falha "mudança em ui deveria ser padrão"; echo "$saida"; }
echo y >>src/auth/login.ts
saida=$(bash "$dir/trilha.sh")
grep -q '^trilha=critica$' <<<"$saida" && grep -q '^revisor=qa-critico$' <<<"$saida" \
  || { falha "mudança em auth deveria ser crítica com qa-critico"; echo "$saida"; }
git checkout -q -- .

# 10 arquivos do projeto (os do harness não contam), 1 crítico e sensível
saida=$(bash "$dir/trilha.sh" --cobertura)
grep -q '(10 arquivos do projeto' <<<"$saida" || { falha "cobertura deveria contar só os 10 arquivos do projeto"; echo "$saida"; }
grep -q '^critica=1 (10%)$' <<<"$saida" && grep -q '^sensivel=1 (10%)$' <<<"$saida" \
  || { falha "cobertura deveria ser 1 crítico e 1 sensível (10%)"; echo "$saida"; }
grep -q '^aviso:' <<<"$saida" && falha "10% não deveria avisar"

# Trilha que pega o módulo inteiro: 70% e aviso, com a pasta que mais pesa
echo '(^|/)pedidos/' >>.agents/trilha-critica.txt
saida=$(bash "$dir/trilha.sh" --cobertura)
grep -q '^critica=8 (80%)$' <<<"$saida" || { falha "cobertura deveria ser 8 (80%)"; echo "$saida"; }
grep -q '^  src/pedidos  7$' <<<"$saida" || { falha "deveria listar src/pedidos com 7 arquivos"; echo "$saida"; }
grep -q '^aviso:' <<<"$saida" || falha "80% deveria avisar"

[ "$falhas" -eq 0 ] && echo "trilha.test.sh: ok" || { echo "trilha.test.sh: $falhas falha(s)"; exit 1; }
