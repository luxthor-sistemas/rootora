#!/usr/bin/env bash
# Mapa de risco da branch para a revisão: quais arquivos o QA precisa ler e quais ele ignora.
# Saída: risco=nenhum|presente, linhas=<alteradas nos arquivos a ler>, a lista (* = alto risco) e o total ignorado.
# Alto risco (*): caminho de autenticação/permissão/API/dados/segredo/CI, configuração que quebra build ou deploy
# (package.json, firebase.json, app.json, eas.json, tsconfig, docker-compose), ou linha adicionada com construção
# perigosa (HTML cru, eval, comando de SO, SQL montado, localStorage...). Ignorados: docs, estilos, imagens,
# lockfiles, testes, snapshots e gerados (nada disso derruba produção nem abre brecha por si só).
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$root" || exit 1

base=""
for ref in origin/main origin/master main master; do
  git rev-parse -q --verify "$ref" >/dev/null 2>&1 && { base=$(git merge-base "$ref" HEAD 2>/dev/null) && break; }
done
[ -z "$base" ] && { echo "risco=presente"; echo "base não encontrada: leia o diff inteiro"; exit 0; }

ignorar='\.(md|mdx|txt|png|jpe?g|gif|svg|ico|webp|woff2?|ttf|css|scss|sass|less|snap|map|lock)$|(^|/)(package-lock\.json|pnpm-lock\.yaml|bun\.lockb?|go\.sum)$|^docs/|(^|/)(__snapshots__|__fixtures__|fixtures|dist|build|generated|\.harness)/|\.(test|spec)\.[a-z]+$|(^|/)(tests?|__tests__)/|(^|/)test_[^/]*\.py$|_test\.(py|go)$|Test\.(java|kt)$'
alto_caminho='(auth|login|session|permiss|roles?|acl|polic|guard|middleware|token|crypt|secret|password|senha|webhook|payment|pagamento|billing)|(^|/)(api|routes?|controllers?|handlers?|endpoints?|resolvers?|functions|repositor[a-z]*|dao|queries|schema|models?|migrations?)/|\.(rules|sql)$|(^|/)\.env|^\.github/|^scripts/harness/|Dockerfile|(^|/)(package\.json|firebase\.json|app\.json|app\.config\.[cm]?[jt]s|eas\.json|tsconfig[^/]*\.json|docker-compose[^/]*\.ya?ml)$'
perigoso='dangerouslySetInnerHTML|innerHTML|\beval\(|new Function|child_process|\bexec(Sync)?\(|\bspawn\(|\$queryRaw|\.raw\(|allow (read|write)|localStorage|AsyncStorage|Math\.random|\bmd5\b|\bsha1\b|process\.env|cors\(|rejectUnauthorized|verify\s*[:=]\s*false'

ler=(); n_ignorados=0; linhas=0; alto=0
while IFS=$'\t' read -r add del arq; do
  [ -z "$arq" ] && continue
  if grep -Eiq "$ignorar" <<<"$arq"; then n_ignorados=$((n_ignorados+1)); continue; fi
  [ "$add" = "-" ] && { add=0; del=0; }   # binário
  linhas=$((linhas+add+del))
  marca=" "
  if grep -Eiq "$alto_caminho" <<<"$arq" || git diff -U0 "$base"...HEAD -- "$arq" | grep '^+' | grep -Eq "$perigoso"; then
    marca="*"; alto=$((alto+1))
  fi
  ler+=("$marca $arq (+$add -$del)")
done < <(git diff --numstat "$base"...HEAD)

if [ ${#ler[@]} -eq 0 ]; then
  echo "risco=nenhum"
  echo "ignorados=$n_ignorados (docs, estilos, imagens, lockfiles, testes, gerados)"
  exit 0
fi
echo "risco=presente"
echo "linhas=$linhas alto_risco=$alto"
{ printf '%s\n' "${ler[@]}" | grep '^\*'; printf '%s\n' "${ler[@]}" | grep -v '^\*'; } | head -n 80   # alto risco primeiro
echo "ignorados=$n_ignorados (docs, estilos, imagens, lockfiles, testes, gerados)"
