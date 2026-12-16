#!/usr/bin/env bash
# Classifica a mudança da branch atual: trilha=nenhuma | padrao | critica, seguida dos arquivos alterados.
# Uso: trilha.sh            classifica a mudança atual
#      trilha.sh --cobertura  quanto do projeto cai na trilha crítica e na sensível
# Base: merge-base com origin/main (ou main/master local). Inclui mudanças não commitadas.
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$root" || exit 1

padroes_de() { [ -f "$1" ] && grep -vE '^[[:space:]]*(#|$)' "$1"; }

if [ "${1:-}" = "--cobertura" ]; then
  # Arquivos do projeto: versionados, sem os do próprio harness (que estão na trilha crítica de propósito).
  projeto=$(git ls-files 2>/dev/null | grep -vE '^(\.agents/|\.claude/|\.codex/|scripts/harness/|docs/harness/|AGENTS\.md$|CLAUDE\.md$)')
  total=$(grep -c . <<<"$projeto")
  [ "$total" -gt 0 ] || { echo "cobertura: nenhum arquivo do projeto versionado"; exit 0; }
  conta() {
    local p; p=$(padroes_de "$1")
    [ -n "$p" ] && grep -E -f <(echo "$p") <<<"$projeto" || true
  }
  crit=$(conta .agents/trilha-critica.txt); sens=$(conta .agents/trilha-sensivel.txt)
  nc=$(grep -c . <<<"$crit"); ns=$(grep -c . <<<"$sens")
  pc=$((nc * 100 / total)); ps=$((ns * 100 / total))
  echo "cobertura da trilha ($total arquivos do projeto, sem os do harness)"
  echo "critica=$nc ($pc%)"
  echo "sensivel=$ns ($ps%)"
  if [ "$nc" -gt 0 ]; then
    echo "pastas na trilha crítica (arquivos):"
    awk -F/ '{ if (NF > 3) print $1"/"$2"/"$3; else if (NF > 1) { NF--; print } else print "." }' OFS=/ <<<"$crit" \
      | sort | uniq -c | sort -rn | head -n 8 | awk '{ printf "  %s  %s\n", $2, $1 }'
  fi
  [ "$pc" -gt 30 ] && echo "aviso: mais de 30% do projeto está na trilha crítica; ela deixa de separar o que é risco. Deixe nela só autenticação, permissões, pagamento, dados pessoais, migrations, infra e CI."
  exit 0
fi

base=""
for ref in origin/main origin/master main master; do
  if git rev-parse -q --verify "$ref" >/dev/null 2>&1; then
    base=$(git merge-base "$ref" HEAD 2>/dev/null) && break
  fi
done

arquivos=$({
  [ -n "$base" ] && git diff --name-only "$base"...HEAD 2>/dev/null
  git diff --name-only HEAD 2>/dev/null
  git ls-files --others --exclude-standard 2>/dev/null
} | sort -u | grep -v -e '^$' -e '^\.harness/')

if [ -z "$arquivos" ]; then
  echo "trilha=nenhuma"
  exit 0
fi

trilha=padrao
criticos=""
if [ -f .agents/trilha-critica.txt ]; then
  padroes=$(padroes_de .agents/trilha-critica.txt)
  if [ -n "$padroes" ]; then
    criticos=$(grep -E -f <(echo "$padroes") <<<"$arquivos" || true)
    [ -n "$criticos" ] && trilha=critica
  fi
fi

# Revisor: o modelo forte (qa-critico) só onde um erro vira vulnerabilidade ou perda de dado (.agents/trilha-sensivel.txt).
# Sem esse arquivo (instalação antiga), toda mudança crítica vai ao qa-critico.
revisor=qa
if [ "$trilha" = critica ]; then
  revisor=qa-critico
  if [ -f .agents/trilha-sensivel.txt ]; then
    revisor=qa
    sens=$(padroes_de .agents/trilha-sensivel.txt)
    [ -n "$sens" ] && grep -Eq -f <(echo "$sens") <<<"$arquivos" && revisor=qa-critico
  fi
fi

echo "trilha=$trilha"
echo "revisor=$revisor"
echo "base=${base:-nenhuma}"
[ -n "$criticos" ] && { echo "arquivos críticos:"; sed 's/^/  /' <<<"$criticos" | head -n 30; }
echo "arquivos alterados ($(wc -l <<<"$arquivos")):"
sed 's/^/  /' <<<"$arquivos" | head -n 200
