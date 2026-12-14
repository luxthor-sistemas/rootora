#!/usr/bin/env bash
# Barra de status: modelo, tamanho do contexto e uso da janela de 5 horas.
# Acima de 100 mil tokens de contexto, sugere /compact ou /clear: o custo de cada turno
# cresce com o contexto, e fatia concluída não precisa do histórico (o estado está no plano.md).
input=$(cat)

modelo=$(jq -r '.model.display_name // "?"' <<<"$input")
pct=$(jq -r '.context_window.used_percentage // 0' <<<"$input" | cut -d. -f1)
janela=$(jq -r '.context_window.context_window_size // 0' <<<"$input" | cut -d. -f1)
cinco_h=$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$input" | cut -d. -f1)

mil=$(( ${pct:-0} * ${janela:-0} / 100 / 1000 ))
linha="$modelo · contexto ${mil}k (${pct}%)"
[ -n "$cinco_h" ] && linha="$linha · 5h ${cinco_h}%"
if [ "$mil" -ge 100 ]; then
  linha="$linha · contexto grande: /compact ou, com a fatia commitada, /clear"
fi
echo "$linha"
