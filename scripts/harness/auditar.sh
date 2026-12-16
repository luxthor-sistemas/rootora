#!/usr/bin/env bash
# Trilha de auditoria: uma linha por ação em .harness/auditoria.log (fora do git), para o responsável conferir
# depois o que o agente fez sem pedir autorização.
#   PostToolUse (Claude Code e Codex): payload no stdin; registra "executou" (comando ou arquivo alterado).
#   guard.sh: auditar.sh <perguntou|bloqueou> "<motivo>", payload no stdin (ação barrada não chega ao PostToolUse).
# Linha (separada por TAB): data-hora, sessão, agente, modo de permissão, evento, ferramenta, alvo[, motivo].
# Tokens e senhas no comando são mascarados; conteúdo de arquivo nunca é gravado. Acima de 2 MB o log vira
# auditoria.log.1. Nunca bloqueia: sai sempre com 0. Desligar: HARNESS_SEM_AUDITORIA=1. Ver: auditoria.sh.

[ "${HARNESS_SEM_AUDITORIA:-0}" = "1" ] && exit 0
evento="${1:-executou}"
motivo="${2:-}"
input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0

root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
dir="$root/.harness"
mkdir -p "$dir" 2>/dev/null || exit 0
log="$dir/auditoria.log"

linha=$(jq -r --arg ev "$evento" --arg motivo "$motivo" --arg ts "$(date +%Y-%m-%dT%H:%M:%S%z)" '
  def mascarar:
    gsub("(?<k>bearer|basic|token)\\s+[A-Za-z0-9._~+/=-]{8,}"; "\(.k) ***"; "i")
    | gsub("(?<k>[A-Za-z_]*(?:pass(?:word|wd)?|secret|token|api[_-]?key|access[_-]?key|private[_-]?key|credential)[A-Za-z_]*\\s*[=:]\\s*)[^\\s&\"'"'"']+"; "\(.k)***"; "i")
    | gsub("(?<k>--?(?:password|passwd|token|secret|api-key))(?<s>[=\\s]+)[^\\s\"'"'"']+"; "\(.k)\(.s)***"; "i")
    | gsub("(?:gh[opusr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_-]{16,}|AKIA[0-9A-Z]{16}|xox[abprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{30,}|eyJ[A-Za-z0-9_-]{10,}\\.[A-Za-z0-9_-]{10,}\\.[A-Za-z0-9_-]+)"; "***")
    | gsub("(?<k>://)[^/\\s:@]+:[^/\\s@]+@"; "\(.k)***@");
  def texto: if type == "array" then join(" ") elif type == "string" then . else "" end;
  (.tool_name // "?") as $t
  | (if ($t | test("^(Bash|shell|exec_command|local_shell)$")) then (.tool_input.command // .tool_input.cmd | texto)
     elif $t == "apply_patch" then
       [(.tool_input.patch // .tool_input.input // .tool_input.command | if type == "array" then join("\n") else texto end)
        | scan("(?m)^\\*\\*\\* (?:Add|Update|Delete) File: (.+)$") | .[0]] | join(" ")
     else (.tool_input.file_path // .tool_input.notebook_path // .tool_input.path // .tool_input.pattern // "" | texto) end) as $alvo
  | [$ts, ((.session_id // "-") | tostring | .[0:8]), (.agent_type // "principal"), (.permission_mode // "-"), $ev, $t,
     ($alvo | mascarar | gsub("[\t\r\n]+"; " ⏎ ") | .[0:400])]
    + (if $motivo != "" then [$motivo | gsub("[\t\r\n]+"; " ")] else [] end)
  | join("\t")' <<<"$input" 2>/dev/null) || exit 0
[ -z "$linha" ] && exit 0

if [ -f "$log" ] && [ "$(wc -c <"$log")" -gt 2097152 ]; then
  mv -f "$log" "$log.1" 2>/dev/null
fi
printf '%s\n' "$linha" >>"$log" 2>/dev/null
exit 0
