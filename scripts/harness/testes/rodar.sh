#!/usr/bin/env bash
# Roda todos os testes do harness no projeto instalado (local e CI). Confere só o que pertence ao alvo
# escolhido na instalação (.agents/harness.toml: claude, codex ou ambos).
set -u
dir=$(cd "$(dirname "$0")" && pwd)
raiz=$(cd "$dir/../../.." && pwd)
falhou=0
erro() { echo "ERRO: $*"; falhou=1; }
aviso() { echo "AVISO: $*"; }
tem_hook() { # $1 arquivo json, $2 evento, $3 script
  jq -e --arg e "$2" --arg s "$3" '[.hooks[$e][]?.hooks[]?.command // ""] | any(contains($s))' "$1" >/dev/null 2>&1
}

alvo=$(sed -nE 's/^alvo[[:space:]]*=[[:space:]]*"([a-z]+)".*/\1/p' "$raiz/.agents/harness.toml" 2>/dev/null)
alvo=${alvo:-ambos}
claude=0; codex=0
case "$alvo" in claude) claude=1 ;; codex) codex=1 ;; ambos) claude=1; codex=1 ;; *) erro "alvo '$alvo' inválido em .agents/harness.toml" ;; esac
echo "alvo: $alvo"

for t in "$dir"/*.test.sh; do bash "$t" || falhou=1; done
python3 "$raiz/scripts/harness/gerar_agentes.py" --check || falhou=1

# Arquivo de regras e skills de cada ferramenta
if [ "$claude" -eq 1 ]; then
  [ -f "$raiz/CLAUDE.md" ] || erro "falta CLAUDE.md"
  jq empty "$raiz/.claude/settings.json" 2>/dev/null || erro ".claude/settings.json ausente ou inválido"
  s="$raiz/.claude/settings.json"
  tem_hook "$s" PreToolUse scripts/harness/guard.sh || erro ".claude/settings.json sem o hook do guard (reinstale o harness)"
  tem_hook "$s" PostToolUse scripts/harness/auditar.sh || aviso ".claude/settings.json sem o hook de auditoria: nada é registrado"
  tem_hook "$s" Stop scripts/harness/verificar.sh || aviso ".claude/settings.json sem a verificação de fim de turno"
  jq -e '.sandbox.enabled == true' "$s" >/dev/null 2>&1 \
    || aviso "sandbox do Claude Code desligado em .claude/settings.json: os comandos pedem autorização e rodam sem isolamento"
  [ -f "$raiz/.claude/skills/implementar/SKILL.md" ] || erro ".claude/skills não tem as skills (reinstale)"
fi
if [ "$codex" -eq 1 ]; then
  [ -f "$raiz/AGENTS.md" ] || erro "falta AGENTS.md"
  jq empty "$raiz/.codex/hooks.json" 2>/dev/null || erro ".codex/hooks.json ausente ou inválido"
  tem_hook "$raiz/.codex/hooks.json" PreToolUse scripts/harness/guard.sh || erro ".codex/hooks.json sem o hook do guard (reinstale o harness)"
  tem_hook "$raiz/.codex/hooks.json" PostToolUse scripts/harness/auditar.sh || aviso ".codex/hooks.json sem o hook de auditoria: nada é registrado"
  cfg="$raiz/.codex/config.toml"
  if grep -Eq '^(sandbox_mode[[:space:]]*=|\[sandbox_workspace_write\])' "$cfg" 2>/dev/null; then
    aviso ".codex/config.toml com sandbox_mode: o Codex ignora o perfil de permissão, o .git fica somente leitura e todo commit pede aprovação"
  elif ! grep -Eq '^default_permissions[[:space:]]*=' "$cfg" 2>/dev/null; then
    aviso ".codex/config.toml sem default_permissions: o Codex usa o padrão da sua configuração pessoal"
  fi
  [ -f "$raiz/.codex/rules/harness.rules" ] || aviso "falta .codex/rules/harness.rules: git push, git fetch e gh pedem aprovação no Codex (reinstale)"
  [ -f "$raiz/.agents/skills/implementar/SKILL.md" ] || erro ".agents/skills não tem as skills (reinstale)"
  python3 -c "import tomllib,sys; [tomllib.load(open(f,'rb')) for f in sys.argv[1:]]" \
    "$raiz/.codex/config.toml" "$raiz"/.codex/agents/*.toml || erro "TOML inválido em .codex/"
fi
# Exclusividade: nada da outra ferramenta
if [ "$alvo" = "claude" ]; then
  for x in AGENTS.md .codex .agents/skills; do [ -e "$raiz/$x" ] && erro "instalação só Claude Code, mas existe $x"; done
  grep -rqs 'AGENTS\.md' "$raiz/CLAUDE.md" "$raiz/.claude/skills" "$raiz/.claude/agents" && erro "referência a AGENTS.md numa instalação só Claude Code"
fi
if [ "$alvo" = "codex" ]; then
  for x in CLAUDE.md .claude; do [ -e "$raiz/$x" ] && erro "instalação só Codex, mas existe $x"; done
fi

# Skills: name igual à pasta e description presente
skills="$raiz/.agents/skills"; [ "$alvo" = "claude" ] && skills="$raiz/.claude/skills"
for s in "$skills"/*/SKILL.md; do
  nome=$(basename "$(dirname "$s")")
  grep -q "^name: $nome$" "$s" || erro "skill sem name igual à pasta: $s"
  grep -q "^description: ." "$s" || erro "skill sem description: $s"
done

if command -v shellcheck >/dev/null 2>&1; then
  extras=(); [ -f "$raiz/.claude/statusline.sh" ] && extras+=("$raiz/.claude/statusline.sh")
  shellcheck -S warning "$raiz"/scripts/harness/*.sh "$raiz"/scripts/harness/testes/*.sh "${extras[@]}" || falhou=1
fi
[ "$falhou" -eq 0 ] && echo "harness: todos os testes passaram" || echo "harness: há falhas"
exit "$falhou"
