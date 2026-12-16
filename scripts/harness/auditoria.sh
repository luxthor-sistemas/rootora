#!/usr/bin/env bash
# Mostra a trilha de auditoria (.harness/auditoria.log) para o responsável.
#   bash scripts/harness/auditoria.sh                 hoje: totais, pedidos e bloqueios, últimas 20 ações
#   bash scripts/harness/auditoria.sh 2026-12-14      um dia
#   bash scripts/harness/auditoria.sh tudo            o log inteiro (inclui auditoria.log.1)
#   bash scripts/harness/auditoria.sh hoje 50         últimas 50 ações em vez de 20 (0: só totais, pedidos e bloqueios)
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
log="$root/.harness/auditoria.log"
periodo="${1:-hoje}"
ultimas="${2:-20}"
[ "$periodo" = "hoje" ] && periodo=$(date +%Y-%m-%d)

if [ ! -f "$log" ] && [ ! -f "$log.1" ]; then
  echo "Sem auditoria ainda (.harness/auditoria.log)."
  exit 0
fi
linhas=$(cat "$log.1" "$log" 2>/dev/null)
[ "$periodo" != "tudo" ] && linhas=$(awk -v p="$periodo" "index(\$0, p) == 1" <<<"$linhas")
if [ -z "$linhas" ]; then
  echo "Nada registrado em $periodo."
  exit 0
fi

formatar() { # dia e hora, evento, ferramenta, alvo (relativo ao projeto), subagente, motivo
  awk -F'\t' -v raiz="$root/" '{
    hora = substr($1, 12, 5); dia = substr($1, 6, 5)
    alvo = $7; if (index(alvo, raiz) == 1) alvo = substr(alvo, length(raiz) + 1)
    ag = ($3 == "principal") ? "" : "  [" $3 "]"
    mot = ($8 != "") ? "  — " $8 : ""
    printf "  %s %s %-9s %-6s %s%s%s\n", dia, hora, $5, $6, alvo, ag, mot
  }'
}

total=$(wc -l <<<"$linhas")
resumo=$(awk -F'\t' '{n[$5]++} END {for (e in n) printf "%s %d, ", e, n[e]}' <<<"$linhas")
sessoes=$(awk -F'\t' '{print $2}' <<<"$linhas" | sort -u | wc -l)
echo "Auditoria ($periodo): $total registros em $sessoes sessão(ões): ${resumo%, }"

decisoes=$(awk -F'\t' '$5 == "perguntou" || $5 == "bloqueou"' <<<"$linhas")
if [ -n "$decisoes" ]; then
  echo "Pedidos e bloqueios do guard:"
  formatar <<<"$decisoes" | tail -n 30
fi
[ "$ultimas" -gt 0 ] 2>/dev/null || exit 0
echo "Últimas $ultimas ações:"
awk -F'\t' '$5 == "executou"' <<<"$linhas" | tail -n "$ultimas" | formatar
