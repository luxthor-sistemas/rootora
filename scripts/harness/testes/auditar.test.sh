#!/usr/bin/env bash
# Testes da trilha de auditoria (auditar.sh) e do resumo (auditoria.sh).
set -u
dir=$(cd "$(dirname "$0")/.." && pwd)
# Sem pasta temporária, $tmp vazio faria o teste escrever no projeto real (git, .harness/auditoria.log).
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "$(basename "$0"): mktemp -d falhou (TMPDIR=${TMPDIR:-}); nada foi rodado" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT
export CLAUDE_PROJECT_DIR="$tmp"
unset HARNESS_SEM_AUDITORIA
log="$tmp/.harness/auditoria.log"
falhas=0
falhou() { echo "FALHOU: $*"; falhas=$((falhas+1)); }
auditar() { bash "$dir/auditar.sh" "$@"; local c=$?; [ "$c" -eq 0 ] || falhou "auditar.sh saiu com $c (deveria ser sempre 0)"; }
bash_() { jq -n --arg c "$1" '{session_id:"abcdef123456", permission_mode:"acceptEdits", tool_name:"Bash", tool_input:{command:$c}}'; }
ultima() { tail -n 1 "$log"; }
campo() { ultima | awk -F'\t' -v n="$1" '{print $n}'; }

# Comando: formato da linha
bash_ 'pnpm test' | auditar
[ "$(campo 2)" = "abcdef12" ] || falhou "sessão curta: $(campo 2)"
[ "$(campo 3)" = "principal" ] && [ "$(campo 4)" = "acceptEdits" ] || falhou "agente/modo: $(ultima)"
[ "$(campo 5)" = "executou" ] && [ "$(campo 6)" = "Bash" ] && [ "$(campo 7)" = "pnpm test" ] || falhou "evento/ferramenta/alvo: $(ultima)"
[[ "$(campo 1)" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T ]] || falhou "data-hora: $(campo 1)"

# Segredos mascarados
segredos=(
  'curl -H "Authorization: Bearer abcdefghij0123456789" https://api.exemplo.com'
  'GITHUB_TOKEN=ghp_abcdefghijklmnopqrstuvwxyz0123 gh pr list'
  'mysql --password=SuperSenha123 -u app'
  'git clone https://fulano:SuperSenha123@github.com/org/repo.git'
  'curl -d api_key=SuperSenha123 https://x'
  'export OPENAI_API_KEY=sk-abcdefghijklmnop1234'
  'aws s3 ls # AKIAABCDEFGHIJKLMNOP'
)
for s in "${segredos[@]}"; do
  bash_ "$s" | auditar
  if grep -Eq 'abcdefghij0123456789|ghp_abcdefghijklmnop|SuperSenha123|sk-abcdefghijklmnop|AKIAABCDEFGHIJKLMNOP' <<<"$(ultima)"; then
    falhou "segredo não mascarado: $(campo 7)"
  fi
done
bash_ 'git commit -m "feat: token de sessão expira"' | auditar
[ "$(campo 7)" = 'git commit -m "feat: token de sessão expira"' ] || falhou "texto comum foi mascarado: $(campo 7)"

# Várias linhas viram uma; alvo longo é cortado
bash_ $'echo a\necho b' | auditar
[ "$(campo 7)" = "echo a ⏎ echo b" ] || falhou "quebra de linha: $(campo 7)"
bash_ "echo $(printf 'x%.0s' {1..600})" | auditar
[ "$(campo 7 | wc -m)" -le 401 ] || falhou "alvo longo não cortado"

# Arquivos: só o caminho, nunca o conteúdo
jq -n '{session_id:"s1", tool_name:"Write", agent_type:"dev", tool_input:{file_path:"/p/src/a.ts", content:"SEGREDO_NO_CONTEUDO"}}' | auditar
[ "$(campo 6)" = "Write" ] && [ "$(campo 7)" = "/p/src/a.ts" ] && [ "$(campo 3)" = "dev" ] || falhou "Write: $(ultima)"
grep -q SEGREDO_NO_CONTEUDO "$log" && falhou "conteúdo de arquivo gravado no log"
jq -n --arg p $'*** Begin Patch\n*** Update File: src/a.ts\n@@\n-1\n+2\n*** Add File: src/b.ts\n+x\n*** End Patch' \
  '{session_id:"s2", turn_id:"t", tool_name:"apply_patch", tool_input:{command:$p}}' | auditar
[ "$(campo 7)" = "src/a.ts src/b.ts" ] || falhou "apply_patch: $(campo 7)"
jq -n '{session_id:"s3", turn_id:"t", tool_name:"exec_command", tool_input:{cmd:["git","status"]}}' | auditar
[ "$(campo 7)" = "git status" ] || falhou "Codex exec_command: $(campo 7)"

# Decisão do guard, com motivo
bash_ 'git reset --hard' | auditar perguntou "git reset --hard descarta mudanças"
[ "$(campo 5)" = "perguntou" ] && [ "$(campo 8)" = "git reset --hard descarta mudanças" ] || falhou "decisão: $(ultima)"

# Nunca quebra
antes=$(wc -l <"$log")
echo 'não é json' | auditar
echo '' | auditar
[ "$(wc -l <"$log")" = "$antes" ] || falhou "entrada inválida gerou linha"
HARNESS_SEM_AUDITORIA=1 auditar <<<"$(bash_ 'ls')"
[ "$(wc -l <"$log")" = "$antes" ] || falhou "HARNESS_SEM_AUDITORIA não desligou"

# Rotação acima de 2 MB
head -c 2200000 /dev/zero | tr '\0' 'x' >"$log"
bash_ 'ls' | auditar
[ -f "$log.1" ] && [ "$(wc -l <"$log")" = 1 ] || falhou "rotação do log"

# Resumo
rm -f "$log" "$log.1"
bash_ 'pnpm test' | auditar
bash_ 'git reset --hard' | auditar bloqueou "precisa da autorização do responsável"
saida=$(bash "$dir/auditoria.sh")
grep -q "2 registros" <<<"$saida" || falhou "resumo sem total: $saida"
grep -q "Pedidos e bloqueios" <<<"$saida" && grep -q "bloqueou" <<<"$saida" || falhou "resumo sem bloqueios: $saida"
grep -q "pnpm test" <<<"$saida" || falhou "resumo sem últimas ações: $saida"
grep -q "Últimas" <<<"$(bash "$dir/auditoria.sh" hoje 0)" && falhou "hoje 0 não deveria listar ações"
grep -q "Nada registrado" <<<"$(bash "$dir/auditoria.sh" 1999-01-01)" || falhou "dia sem registro"
rm -f "$log"
grep -q "Sem auditoria" <<<"$(bash "$dir/auditoria.sh")" || falhou "sem log"

[ "$falhas" -eq 0 ] && echo "auditar.test.sh: ok" || { echo "auditar.test.sh: $falhas falha(s)"; exit 1; }
