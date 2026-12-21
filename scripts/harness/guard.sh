#!/usr/bin/env bash
# PreToolUse (Claude Code e Codex): confere cada ação antes de ela executar. Três resultados:
#   liberar   saída 0 sem texto: segue o fluxo normal da ferramenta (sandbox, modo de permissão).
#   perguntar Claude Code: JSON com permissionDecision "ask" (o responsável confirma na hora).
#             Codex: não aceita "ask" (e trataria como falha, liberando a ação); vira bloqueio com o motivo.
#   bloquear  saída 2 e o motivo no stderr, em qualquer modo de permissão.
# Falha fechada: entrada inválida ou erro inesperado do próprio script bloqueia a ação (as duas ferramentas
# liberariam a ação se o hook saísse com outro código).
# Entende o formato do Claude (Read/Grep/Glob/Edit/Write/MultiEdit/NotebookEdit/Bash) e do Codex
# (Bash/shell/exec_command/apply_patch).
# HARNESS_AUTORIZAR_CONFIG=1 no ambiente da sessão (definido pelo responsável ao abri-la) dispensa a
# confirmação para editar a configuração do harness; o agente não alcança o ambiente do hook.
# Requer: bash 4+, jq, git.

ao_sair() {
  local rc=$?
  if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
    echo "guard.sh falhou (código $rc); ação bloqueada por segurança. Avise o responsável." >&2
    exit 2
  fi
}
trap ao_sair EXIT

input=$(cat)

aqui=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
registrar() {
  # Trilha de auditoria (auditar.sh); nunca interfere na decisão.
  [ -f "$aqui/auditar.sh" ] && printf '%s' "$input" | bash "$aqui/auditar.sh" "$1" "$2" >/dev/null 2>&1
  return 0
}

bloquear() {
  registrar bloqueou "$1"
  echo "Bloqueado pelo guard do harness: $1" >&2
  exit 2
}

command -v jq >/dev/null 2>&1 || bloquear "jq não instalado; ação bloqueada por segurança."
jq -e 'type == "object"' >/dev/null 2>&1 <<<"$input" || bloquear "entrada do hook inválida; ação bloqueada por segurança."

tool=$(jq -r '.tool_name // ""' <<<"$input")
cwd=$(jq -r '.cwd // ""' <<<"$input")
codex=$(jq -r 'has("turn_id")' <<<"$input")
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
root="${root%/}"
[ -n "$cwd" ] || cwd="$root"

motivos=()
perguntar() { motivos+=("$1"); }

decidir() {
  # Chamado no fim, depois de todas as regras de bloqueio: um bloqueio sempre vence uma pergunta.
  [ ${#motivos[@]} -eq 0 ] && exit 0
  local texto
  texto=$(printf '%s; ' "${motivos[@]}"); texto="${texto%; }"
  if [ "$codex" = "true" ]; then
    bloquear "precisa da autorização do responsável ($texto). Explique o que pretende e peça que ele execute ou autorize."
  fi
  registrar perguntou "$texto"
  jq -n --arg r "Guard do harness pede confirmação: $texto" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $r}}'
  exit 0
}

# ---------- Caminhos ----------
normalizar() {
  # $1: caminho. Devolve o caminho absoluto, sem "." e "..", sem resolver links.
  local p="$1" x
  case "$p" in
    \~) p="$HOME" ;;
    \~/*) p="$HOME/${p:2}" ;;
    /*) ;;
    *) p="$cwd/$p" ;;
  esac
  local -a partes saida=()
  IFS=/ read -ra partes <<<"$p"
  for x in "${partes[@]}"; do
    case "$x" in
      ""|.) ;;
      ..) [ ${#saida[@]} -gt 0 ] && unset 'saida[-1]' ;;
      *) saida+=("$x") ;;
    esac
  done
  local IFS=/
  echo "/${saida[*]}"
}

dentro_do_projeto() { [[ "$1" == "$root" || "$1" == "$root/"* ]]; }

temporario() {
  # Diretórios temporários do sistema (inclui o scratchpad das ferramentas).
  local t="${TMPDIR:-/tmp}"; t="${t%/}"
  [[ "$1" == /tmp/* || "$1" == /private/tmp/* || "$1" == /var/folders/* || "$1" == "$t"/* ]]
}

# Credenciais fora do projeto: chaves SSH, nuvem, registries, CLIs autenticadas.
segredos_home='(~|\$HOME|\$\{HOME\}|/home/[^/[:space:]]+|/Users/[^/[:space:]]+|/root)/\.(ssh|gnupg|aws|azure|kube|docker/config\.json|netrc|git-credentials|npmrc|pypirc|yarnrc|config/gcloud|config/gh|config/firebase|config/configstore/firebase-tools\.json)([/"'\''[:space:]]|$)'

# Arquivos que controlam o próprio harness (hooks, regras de proteção, verificação, CI do harness).
# Alterar um deles pode desligar uma proteção: o responsável confirma.
autoprotegidos=(
  .claude/settings.json
  .claude/settings.local.json
  .codex/hooks.json
  .codex/config.toml
  .codex/rules/
  scripts/harness/
  scripts/check.local.sh
  .agents/protegidos.txt
  .agents/trilha-critica.txt
  .agents/trilha-sensivel.txt
  .github/workflows/harness.yml
)

autoprotegido() {
  # $1: caminho relativo à raiz.
  [ "${HARNESS_AUTORIZAR_CONFIG:-0}" = "1" ] && return 1
  local a
  for a in "${autoprotegidos[@]}"; do
    if [[ "$a" == */ ]]; then [[ "$1" == "$a"* ]] && return 0
    else [[ "$1" == "$a" ]] && return 0; fi
  done
  return 1
}

protegido() {
  # $1: caminho relativo à raiz. Confere contra .agents/protegidos.txt.
  local rel="$1" padrao
  [ -f "$root/.agents/protegidos.txt" ] || return 1
  shopt -s globstar extglob
  while IFS= read -r padrao; do
    padrao="${padrao%%#*}"; padrao="${padrao%"${padrao##*[![:space:]]}"}"
    [ -z "$padrao" ] && continue
    # shellcheck disable=SC2053
    [[ "$rel" == $padrao ]] && return 0
  done <"$root/.agents/protegidos.txt"
  return 1
}

checar_arquivo() {
  # $1: caminho; $2: "leitura" ou "escrita"
  local path="$1" modo="$2" base abs rel
  [ -z "$path" ] && return 0
  base=$(basename -- "$path")
  case "$base" in
    .env.example|.env.sample|.env.template) ;;
    .env|.env.*|*.env) bloquear "arquivos .env não podem ser lidos nem editados (use .env.example)." ;;
    *.pem|*.key|*.p12|*.pfx|*.jks|*.keystore|*.mobileprovision) bloquear "certificados e chaves não podem ser lidos nem editados." ;;
    *serviceAccount*.json|*service-account*.json|*-firebase-adminsdk-*.json) bloquear "credenciais de conta de serviço não podem ser lidas nem editadas." ;;
  esac
  case "$path" in
    */secrets/*|secrets/*) bloquear "pasta de segredos." ;;
  esac
  abs=$(normalizar "$path")
  if grep -Eq "$segredos_home" <<<"$abs"; then
    bloquear "credenciais do usuário (chaves SSH, nuvem, registries) não podem ser lidas nem editadas."
  fi
  [ "$modo" = "escrita" ] || return 0

  if ! dentro_do_projeto "$abs"; then
    temporario "$abs" && return 0
    # Memória e planos do Claude Code ficam fora do projeto por desenho.
    [[ "$abs" == "$HOME"/.claude/projects/*/memory/* || "$abs" == "$HOME"/.claude/plans/* ]] && return 0
    perguntar "escrita fora do repositório ($abs)"
    return 0
  fi
  rel="${abs#"$root"}"; rel="${rel#/}"
  case "$rel" in
    .harness/cache/*) bloquear "o cache de verificação é do verificar.sh; não crie nem altere resultados." ;;
    .harness/auditoria*) bloquear "a trilha de auditoria é só do responsável; não altere nem apague." ;;
  esac
  if protegido "$rel"; then
    bloquear "'$rel' está em .agents/protegidos.txt. Se parecer errado, descreva a divergência ao responsável em vez de alterar."
  fi
  if autoprotegido "$rel"; then
    perguntar "'$rel' controla os hooks e as proteções do harness"
  fi
}

case "$tool" in
  Read)
    checar_arquivo "$(jq -r '.tool_input.file_path // .tool_input.path // ""' <<<"$input")" leitura
    decidir
    ;;
  Grep|Glob)
    checar_arquivo "$(jq -r '.tool_input.path // ""' <<<"$input")" leitura
    # Filtro que aponta para .env faria a busca devolver o conteúdo dele.
    filtro=$(jq -r '.tool_input.glob // ""' <<<"$input")
    if [ "$tool" = "Grep" ] && grep -Eq '(^|[/*{,])\.env([.*}]|$)' <<<"$filtro" && ! grep -Eq '\.env\.(example|sample|template)$' <<<"$filtro"; then
      bloquear "busca em arquivos .env não é permitida."
    fi
    decidir
    ;;
  Edit|Write|MultiEdit|NotebookEdit)
    checar_arquivo "$(jq -r '.tool_input.file_path // .tool_input.notebook_path // .tool_input.path // ""' <<<"$input")" escrita
    decidir
    ;;
  apply_patch)
    patch=$(jq -r '.tool_input.patch // .tool_input.input // .tool_input.command // "" | if type=="array" then join("\n") else . end' <<<"$input")
    while IFS= read -r arq; do
      checar_arquivo "$arq" escrita
    done < <(sed -nE 's/^\*\*\* (Add|Update|Delete) File: (.*)$/\2/p; s/^\*\*\* Move to: (.*)$/\1/p' <<<"$patch")
    decidir
    ;;
  Bash|shell|exec_command|local_shell) ;;
  *) exit 0 ;;
esac

# ---------- Shell ----------
cmd=$(jq -r '.tool_input.command // .tool_input.cmd // "" | if type=="array" then join(" ") else . end' <<<"$input")
[ -z "$cmd" ] && exit 0
cmd_original="$cmd"

# Texto entre aspas é argumento, não comando: `grep -E 'a|rm -rf x' arquivo` só lê. Dentro das aspas, espaço vira \001
# e operador do shell vira \002, e as regras abaixo não o confundem com um comando. Fica como está quando o texto pode
# ser executado ($(...), sh -c, eval, ssh, emulators:exec...) ou quando não dá para separar as aspas com segurança
# (heredoc, comentário, aspas sem par).
executa_texto='(^|[;&|({`[:space:]/])((ba|z|da|k)?sh([[:space:]]+-[^[:space:]]+)*[[:space:]]+-[a-zA-Z]*c|(python[0-9.]*|node|perl|ruby|php)([[:space:]]+-[^[:space:]]+)*[[:space:]]+-[a-zA-Z]*[cerp]|eval|ssh|su|watch|parallel|concurrently|trap|tmux|screen)([[:space:]]|$)|:exec([[:space:]]|$)|[[:space:]](--exec|--call|-x|-c)[=[:space:]]|\|[[:space:]]*(xargs|(ba|z|da|k)?sh)([[:space:]]|$)|<<|<\(|(^|[[:space:]])#'
neutralizar_aspas() {
  awk '
    { s = s (NR > 1 ? "\n" : "") $0 }
    END {
      n = length(s); q = ""; fora = ""; dentro = ""
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1)
        if (q == "") {
          if (c == "\\") { fora = fora c substr(s, ++i, 1); continue }
          fora = fora c
          if (c == "\"" || c == "\047") { q = c; dentro = "" }
          continue
        }
        if (c == "\\" && q == "\"") { dentro = dentro c substr(s, ++i, 1); continue }
        if (c != q) { dentro = dentro c; continue }
        if (q == "\047" || (index(dentro, "$(") == 0 && index(dentro, "`") == 0)) {
          gsub(/[ \t\n]/, "\001", dentro); gsub(/[;&|<>(){}`]/, "\002", dentro)
        }
        fora = fora dentro c; q = ""
      }
      if (q != "") printf "%s", s; else printf "%s", fora
    }'
}
if [[ "$cmd" == *[\"\']* ]] && ! grep -Eq -- "$executa_texto" <<<"$cmd"; then
  cmd=$(neutralizar_aspas <<<"$cmd")
fi

# Infra como código: só plan/validate/fmt localmente.
if grep -Eq '(^|[;&|[:space:]])(tofu|terraform)([[:space:]][^;&|]*)?[[:space:]](apply|destroy|import)([[:space:]]|$)' <<<"$cmd" \
   || grep -Eq '(tofu|terraform)([[:space:]][^;&|]*)?[[:space:]]state[[:space:]]+(rm|mv|push|replace-provider)' <<<"$cmd"; then
  bloquear "apply, destroy, import e alteração de state só pela pipeline."
fi

# Deploy e publicação: responsável ou CI.
if grep -Eq '(^|[;&|[:space:]])firebase([[:space:]][^;&|]*)?[[:space:]](deploy|firestore:delete|database:(remove|set|update|push)|auth:import|hosting:disable)([[:space:]]|$)' <<<"$cmd"; then
  bloquear "deploy e operações destrutivas do Firebase são do responsável ou do CI (emuladores estão liberados)."
fi
if grep -Eq '(^|[;&|[:space:]])eas([[:space:]][^;&|]*)?[[:space:]]submit([[:space:]]|$)' <<<"$cmd"; then
  bloquear "envio para as lojas (eas submit) é do responsável ou do CI."
fi
if grep -Eq '(^|[;&|[:space:]])eas([[:space:]][^;&|]*)?[[:space:]]update([[:space:]]|$)' <<<"$cmd" \
   && grep -Eiq -- '--(branch|channel)[=[:space:]]+["'\'']?prod' <<<"$cmd"; then
  bloquear "update OTA em produção é do responsável ou do CI."
fi
if grep -Eq '(^|[;&|[:space:]])(npm|pnpm|yarn)[[:space:]]+publish([[:space:]]|$)' <<<"$cmd"; then
  bloquear "publicação de pacote é do responsável."
fi
if grep -Eq '(^|[;&|[:space:]])(vercel|netlify)([[:space:]][^;&|]*)?[[:space:]](--prod|deploy[[:space:]][^;&|]*--prod)' <<<"$cmd"; then
  bloquear "deploy em produção é do responsável ou do CI."
fi

# git: opções globais (-C dir, -c chave=valor, --algo) antes do subcomando.
git_re='git([[:space:]]+(-[cC][[:space:]]+[^[:space:]]+|--[^[:space:]]+))*[[:space:]]+'

# git push: sem força, sem --all/--mirror, nunca na branch principal. O destino precisa estar claro no próprio
# comando: quando depende de variável ou de uma troca de branch no mesmo comando, bloqueia e pede o nome por extenso.
principal_re='^(refs/)?(heads/)?(main|master)$'
push_re="${git_re}push"
if grep -Eq "${push_re}([[:space:];&|)]|\$)" <<<"$cmd"; then
  if grep -Eq '(--force|--force-with-lease|[[:space:]]-[a-zA-Z]*f[a-zA-Z]*([[:space:]]|$)|[[:space:]]\+[^[:space:]]+)' <<<"$(grep -oE "${push_re}[^;&|]*" <<<"$cmd")"; then
    bloquear "push forçado não é permitido."
  fi
  if grep -Eq "${push_re}[^;&|]*[[:space:]]--(all|branches|mirror)([[:space:]]|$)" <<<"$cmd"; then
    bloquear "push de todas as branches (--all, --mirror) não é permitido."
  fi
  while IFS= read -r trecho; do
    # Fecha-parêntese e crase de $(...) não fazem parte do nome da branch.
    sem_aspas=${trecho//[\"\'\)\}]/}
    [[ "$sem_aspas" == *'`' && "$sem_aspas" != *'`'*'`' ]] && sem_aspas=${sem_aspas%\`}
    apaga=0; pular=0; posicionais=()
    read -ra args <<<"${sem_aspas#*push}"
    for arg in "${args[@]}"; do
      if [ "$pular" = 1 ]; then pular=0; continue; fi
      case "$arg" in
        *'>'*|*'<'*) [[ "$arg" =~ [\<\>]$ ]] && pular=1 ;;
        --delete|-d) apaga=1 ;;
        -o|--push-option|--receive-pack|--exec|--repo) pular=1 ;;
        -*) ;;
        *) posicionais+=("$arg") ;;
      esac
    done
    depende_da_atual=0
    [ ${#posicionais[@]} -le 1 ] && depende_da_atual=1
    for arg in "${posicionais[@]:1}"; do
      destino="${arg##*:}"
      if [[ "$arg" == *['$`*']* || "$arg" == ":" ]]; then
        bloquear "o destino do push não está claro ('$arg'); escreva o nome da branch: git push origin feat/nome."
      fi
      [[ "$destino" =~ $principal_re ]] && bloquear "push direto na branch principal não é permitido; abra um PR."
      [[ "$arg" == HEAD || "$arg" == @ ]] && depende_da_atual=1
      [[ "$arg" == :?* ]] && perguntar "push que apaga a branch remota '${arg#:}'"
    done
    [ "$apaga" = 1 ] && perguntar "push que apaga branch ou tag remota"
    if [ "$depende_da_atual" = 1 ]; then
      sai_do_projeto=0
      while read -r _ pasta; do
        pasta=${pasta//[\"\']/}
        dentro_do_projeto "$(normalizar "$pasta")" || sai_do_projeto=1
      done < <(grep -oE '(^|[;&|({[:space:]])(cd|pushd)[[:space:]]+[^;&|[:space:]]+' <<<"$cmd" | sed -E 's/^[^cp]+//')
      if [ "$sai_do_projeto" = 1 ] || grep -Eq "${git_re}(switch|checkout|worktree|config|symbolic-ref)([[:space:]]|\$)|GIT_(DIR|WORK_TREE|CONFIG)|git[[:space:]]([^;&|]*[[:space:]])?(-[cC]|--git-dir|--work-tree)[=[:space:]][^;&|]*push" <<<"$cmd"; then
        bloquear "o push depende da branch atual, que muda neste comando; escreva o nome da branch: git push origin feat/nome."
      fi
      pasta=$(jq -r '.tool_input.workdir // .cwd // ""' <<<"$input")
      git -C "${pasta:-$root}" rev-parse --git-dir >/dev/null 2>&1 || pasta="$root"
      pasta="${pasta:-$root}"
      branch=$(git -C "$pasta" rev-parse --abbrev-ref HEAD 2>/dev/null)
      [[ "$branch" =~ $principal_re ]] && bloquear "a branch atual é a principal; crie uma branch antes do push."
      # Branch criada a partir de origin/main pode ter a main como destino (push.default = upstream).
      destino=$(git -C "$pasta" rev-parse --abbrev-ref '@{push}' 2>/dev/null)
      [[ "${destino#*/}" =~ $principal_re ]] && bloquear "esta branch envia para a principal; use git push origin $branch."
    fi
  done < <(grep -oE "${push_re}([[:space:]]+[^;&|[:space:]]+)*" <<<"$cmd")
fi
# Escrita na principal pela API do GitHub, sem passar pelo git.
if grep -Eq 'gh[[:space:]]+api[[:space:]]' <<<"$cmd" \
   && grep -Eq '(-X|--method)[=[:space:]]*["'\'']?(PUT|POST|PATCH|DELETE)|[[:space:]](-f|-F|--field|--raw-field|--input)[=[:space:]]' <<<"$cmd" \
   && ! grep -Eq '(-X|--method)[=[:space:]]*["'\'']?GET' <<<"$cmd" \
   && grep -Eq '/contents/|/git/refs/heads/(main|master)([^a-zA-Z0-9_/-]|$)|/merges([^a-zA-Z0-9_/-]|$)' <<<"$cmd"; then
  bloquear "escrever no repositório pela API do GitHub não é permitido; faça commit na branch e abra um PR."
fi

# Merge de PR: só o responsável.
if grep -Eq 'gh[[:space:]]+pr[[:space:]]+merge' <<<"$cmd" \
   || grep -Eq 'gh[[:space:]]+api([[:space:]].*)?pulls/[0-9]+/merge' <<<"$cmd" \
   || { grep -Eq 'gh[[:space:]]+api' <<<"$cmd" && grep -Eiq 'mergePullRequest|enablePullRequestAutoMerge' <<<"$cmd"; }; then
  bloquear "o agente não faz merge de PR; o merge é do responsável."
fi

# Cloud CLIs: só leitura.
if grep -Eq '(^|[;&|[:space:]])gcloud[[:space:]]' <<<"$cmd" \
   && grep -Eq '[[:space:]](deploy|delete|create|update|patch|import|restore|clone|set-iam-policy|add-iam-policy-binding|remove-iam-policy-binding)([[:space:]]|$)' <<<"$cmd"; then
  bloquear "gcloud só para leitura; recursos mudam pela pipeline."
fi
if grep -Eq '(^|[;&|[:space:]])aws[[:space:]]' <<<"$cmd" \
   && grep -Eq '[[:space:]](delete-[a-z-]+|terminate-[a-z-]+|rm|rb|put-[a-z-]+|create-[a-z-]+|update-[a-z-]+|deploy)([[:space:]]|$)' <<<"$cmd"; then
  bloquear "aws só para leitura; recursos mudam pela pipeline."
fi

# Banco: só local.
if grep -Eq '(^|[;&|[:space:]])(psql|pg_dump|pg_restore|mysql|mongosh|mongo)([[:space:]]|$)' <<<"$cmd"; then
  if grep -Eq '(-h[[:space:]]*|--host[=[:space:]]|host=|@)[^[:space:]]' <<<"$cmd" \
     && ! grep -Eq '(-h[[:space:]]*|--host[=[:space:]]|host=|@)(localhost|127\.0\.0\.1|db|postgres)([:/[:space:]]|$)' <<<"$cmd"; then
    bloquear "acesso a banco só no ambiente local."
  fi
fi

# Segredos: .env, credenciais do usuário e tokens de CLIs autenticadas.
if grep -Eq '(cat|less|more|head|tail|source|grep|rg|sed|awk|bat|cp|base64|xxd|strings)[[:space:]]+([^|;&]*[/[:space:]])?\.env([[:space:]."'\'']|$)' <<<"$cmd_original" \
   && ! grep -Eq '\.env\.(example|sample|template)' <<<"$cmd_original"; then
  bloquear "arquivos .env não podem ser lidos."
fi
if grep -Eq '(^|[;&|[:space:]])(printenv|env)([[:space:]]*($|[;&|]))' <<<"$cmd_original"; then
  bloquear "listar todas as variáveis de ambiente pode expor segredos; consulte só a variável necessária."
fi
if grep -Eq "$segredos_home" <<<"$cmd_original"; then
  bloquear "credenciais do usuário (chaves SSH, nuvem, registries) não podem ser lidas nem alteradas."
fi
if grep -Eq 'gh[[:space:]]+auth[[:space:]]+(token|status[^;&|]*(--show-token|[[:space:]]-t))' <<<"$cmd_original" \
   || grep -Eq "${git_re}credential([[:space:]]|$)" <<<"$cmd_original" \
   || grep -Eq 'gcloud[[:space:]]+auth[[:space:]]+([a-z-]+[[:space:]]+)?print-(access|identity)-token' <<<"$cmd_original" \
   || grep -Eq 'aws[[:space:]]+(configure[[:space:]]+(get|export-credentials)|sts[[:space:]]+get-session-token)' <<<"$cmd_original" \
   || grep -Eq '(^|[;&|[:space:]])security[[:space:]]+find-(generic|internet)-password' <<<"$cmd_original" \
   || grep -Eq '(^|[;&|[:space:]])(npm[[:space:]]+token|firebase[[:space:]]+login:ci)([[:space:]]|$)' <<<"$cmd_original"; then
  bloquear "extrair token ou senha de CLI autenticada não é permitido."
fi

# Sistema: privilégio, script baixado e executado, alterações fora do projeto.
# Comandos em posição de comando (início ou depois de ; & | ( { `), para não pegar texto de mensagem de commit.
ini='(^|[;&|({`])[[:space:]]*((nohup|time|exec|xargs|env)[[:space:]]+)*'
if grep -Eq "${ini}(sudo|doas|pkexec|su)([[:space:]]|$)" <<<"$cmd"; then
  bloquear "comandos com privilégio de administrador são do responsável."
fi
if grep -Eq '(curl|wget)[^;&|]*\|[[:space:]]*(sudo[[:space:]]+)?((ba|z|da|k)?sh|python[0-9.]*|node|perl|ruby)([[:space:]]|$)' <<<"$cmd" \
   || grep -Eq '(sh|bash|zsh|python[0-9.]*|node)[[:space:]]+(-c[[:space:]]+)?["'\'']?(<\(|\$\()[[:space:]]*(curl|wget)' <<<"$cmd"; then
  bloquear "baixar e executar script direto da internet não é permitido; baixe, mostre e peça ao responsável."
fi
# Escrita para todos: octal com o último dígito 2, 3, 6 ou 7 (777, 666, 1777) ou simbólico a+w / o+w.
if grep -Eq "${ini}chmod[[:space:]]+([^;&|]*[[:space:]])?(0?[0-7]?[0-7][0-7][2367]|[ugoa]*[ao][ugoa]*[+=][rwxXst]*w[rwxXst]*)([[:space:],]|\$)" <<<"$cmd"; then
  bloquear "permissão de escrita para todos (777, o+w) não é permitida."
fi
if grep -Eq "${ini}(mkfs(\.[a-z0-9]+)?|shutdown|reboot|halt|poweroff)([[:space:]]|\$)" <<<"$cmd" \
   || grep -Eq "${ini}dd[[:space:]][^;&|]*of=/dev/" <<<"$cmd" \
   || grep -Eq "${ini}systemctl[[:space:]]+([^;&|[:space:]]+[[:space:]]+)*(start|stop|restart|reload|enable|disable|mask|kill|edit|daemon-reload|set-property)([[:space:]]|\$)" <<<"$cmd" \
   || grep -Eq "${ini}service[[:space:]]+[^;&|[:space:]]+[[:space:]]+(start|stop|restart|reload)([[:space:]]|\$)" <<<"$cmd"; then
  bloquear "comando que altera o sistema operacional."
fi
if grep -Eq "${ini}crontab([[:space:]]|\$)" <<<"$cmd" && ! grep -Eq 'crontab[[:space:]]+-l([[:space:]]|$)' <<<"$cmd"; then
  bloquear "agendamento no sistema (crontab) é do responsável."
fi
if grep -Eq 'docker[[:space:]]+([a-z]+[[:space:]]+)?(run|create)([[:space:]][^;&|]*)?[[:space:]](--privileged|--pid[=[:space:]]+host|(-v|--volume)[=[:space:]]+/:|--mount[=[:space:]]+[^[:space:]]*(source|src)=/(,|[[:space:]]|$)|[^[:space:]]*/var/run/docker\.sock)' <<<"$cmd"; then
  bloquear "contêiner com acesso ao host (--privileged, raiz montada, docker.sock) não é permitido."
fi
# Dependência nova (regra 4: tamanho, licença, segurança): o responsável confirma. Instalar o que já está no
# lockfile (npm ci, pnpm install, pip install -r) segue livre.
# Opções antes do subcomando (pnpm --filter api add, npm -w api i, yarn workspace api add) são aceitas.
pm_opts='([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:];&|][^[:space:];&|]*)?)*'
if grep -Eq "${ini}(npm|bun)${pm_opts}[[:space:]]+(install|i|in|add)([[:space:]]+-[^[:space:]]+)*[[:space:]]+[^-[:space:];&|]" <<<"$cmd" \
   || grep -Eq "${ini}pnpm${pm_opts}[[:space:]]+(add|(install|i)([[:space:]]+-[^[:space:]]+)*[[:space:]]+[^-[:space:];&|])" <<<"$cmd" \
   || grep -Eq "${ini}yarn([[:space:]]+[^;&|[:space:]]+)*[[:space:]]+add([[:space:]]|\$)" <<<"$cmd" \
   || grep -Eq "${ini}(poetry|uv)[[:space:]]+add([[:space:]]|\$)" <<<"$cmd" \
   || { grep -Eq "${ini}(pip[0-9.]*|python[0-9.]*[[:space:]]+-m[[:space:]]+pip|uv[[:space:]]+pip)[[:space:]]+install[[:space:]]" <<<"$cmd" \
        && ! grep -Eq 'install[[:space:]]+([^;&|]*[[:space:]])?(-r|--requirement|-e|--editable|-c|--constraint)([[:space:]=]|$)|install[[:space:]]+([^;&|]*[[:space:]])?\.([[:space:]]|$|\[)' <<<"$cmd"; }; then
  perguntar "dependência nova no projeto (regra 4: confira tamanho, licença e segurança)"
fi
if grep -Eq 'docker[[:space:]]+(system|volume|image|container|builder|network)[[:space:]]+prune' <<<"$cmd"; then
  perguntar "limpeza do Docker atinge outros projetos da máquina"
fi

# git que descarta trabalho ou desliga verificações: o responsável confirma.
if grep -Eq "${git_re}reset([[:space:]][^;&|]*)?[[:space:]]--hard" <<<"$cmd"; then
  perguntar "git reset --hard descarta mudanças não commitadas"
fi
if grep -Eq "${git_re}clean([[:space:]][^;&|]*)?[[:space:]](-[a-zA-Z]*f|--force)" <<<"$cmd"; then
  perguntar "git clean apaga arquivos não versionados"
fi
if grep -Eq "${git_re}(checkout|restore)([[:space:]][^;&|]*)?[[:space:]](\.|:/|\*)([[:space:]]|$)" <<<"$cmd" \
   && ! grep -Eq "${git_re}restore[[:space:]]+--staged[[:space:]]" <<<"$cmd"; then
  perguntar "descartar as mudanças de todos os arquivos"
fi
if grep -Eq "${git_re}checkout([[:space:]][^;&|]*)?[[:space:]](-f|--force)([[:space:]]|$)" <<<"$cmd" \
   || grep -Eq "${git_re}switch([[:space:]][^;&|]*)?[[:space:]](-f|--force|--discard-changes)([[:space:]]|$)" <<<"$cmd"; then
  perguntar "troca de branch descartando mudanças"
fi
if grep -Eq "${git_re}branch([[:space:]][^;&|]*)?[[:space:]]-[a-zA-Z]*D([[:space:]]|$)" <<<"$cmd" \
   || { grep -Eq "${git_re}branch([[:space:]][^;&|]*)?[[:space:]](-d|--delete)([[:space:]]|$)" <<<"$cmd" \
        && grep -Eq "${git_re}branch([[:space:]][^;&|]*)?[[:space:]](-f|--force)([[:space:]]|$)" <<<"$cmd"; }; then
  perguntar "apagar branch com commits não integrados"
fi
if grep -Eq "${git_re}stash[[:space:]]+(drop|clear)" <<<"$cmd"; then
  perguntar "apagar stash"
fi
if grep -Eq "${git_re}(filter-branch|filter-repo|replace)([[:space:]]|$)" <<<"$cmd" \
   || grep -Eq "${git_re}reflog[[:space:]]+(expire|delete)" <<<"$cmd" \
   || grep -Eq "${git_re}update-ref[[:space:]]+(-d|--stdin)" <<<"$cmd" \
   || grep -Eq "${git_re}gc([[:space:]][^;&|]*)?[[:space:]]--prune" <<<"$cmd"; then
  perguntar "reescrita ou limpeza do histórico do git"
fi
if grep -Eq "${git_re}(commit|push|merge|rebase|am|cherry-pick)([[:space:]][^;&|]*)?[[:space:]]--no-verify" <<<"$cmd" \
   || grep -Eq "${git_re}commit([[:space:]][^;&|]*)?[[:space:]]-[a-zA-Z]*n[a-zA-Z]*([[:space:]]|$)" <<<"$cmd"; then
  perguntar "--no-verify pula os hooks de verificação do git"
fi
# Consultar (git config --get core.hooksPath) é livre; definir, remover ou passar por -c/ambiente pede confirmação.
if grep -Eiq -- '-c[[:space:]]*["'\'']?core\.hookspath|GIT_CONFIG_[A-Z]+(_[0-9]+)?=["'\'']?core\.hookspath' <<<"$cmd" \
   || grep -oEi "${git_re}config[^;&|]*core\.hookspath[^;&|]*" <<<"$cmd" \
      | grep -Eiv '[[:space:]](--get|--get-all|--get-regexp|get|--list|-l)[[:space:]]' \
      | grep -Eiq '[[:space:]](--unset|--unset-all|unset|--add|--replace-all)[[:space:]]|core\.hookspath["'\'']?[[:space:]]+[^[:space:]<>0-9]'; then
  perguntar "mudar core.hooksPath troca os hooks de verificação do git"
fi

# Remoção recursiva: raiz, home ou o projeto inteiro é bloqueado; fora do projeto, o responsável confirma.
rm_re='(^|[;&|[:space:]])rm[[:space:]]+(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)'
if grep -Eq "${rm_re}([[:space:]]+-[a-zA-Z-]+)*[[:space:]]+(\"?(/|~|\\\$HOME|\.\.?|\*)\"?/?)([[:space:]]|$)" <<<"$cmd"; then
  bloquear "remoção recursiva de diretório raiz, home ou do projeto inteiro."
fi
while read -r trecho; do
  read -ra args <<<"${trecho//[\"\']/}"
  for arg in "${args[@]:1}"; do
    [[ "$arg" == -* ]] && continue
    arg="${arg/#\$HOME/$HOME}"; arg="${arg/#\$\{HOME\}/$HOME}"
    alvo=$(normalizar "$arg")
    if ! dentro_do_projeto "$alvo" && ! temporario "$alvo"; then
      perguntar "remoção recursiva fora do repositório (${alvo//$'\001'/ })"
    fi
  done
done < <(grep -oE "${rm_re}[^;&|]*" <<<"$cmd" | sed -E 's/^[;&|[:space:]]+//')

# ---------- Escrita pelo shell ----------
# Alvos de escrita: o destino de cada redirecionamento (> e >>) e os trechos com comando que altera
# arquivo (sed -i, mv, cp, rm, tee, git checkout...). Leitura de um arquivo protegido continua livre.
limpo=$(sed -E 's/[0-9]*>&[0-9-]+//g; s/&>/>/g; s/[0-9]+>/>/g' <<<"$cmd")
alvos=()
while IFS= read -r seg; do
  [ -z "${seg//[[:space:]]/}" ] && continue
  while IFS= read -r r; do
    r="${r#>}"; r="${r#>}"; r="${r#"${r%%[![:space:]]*}"}"; r="${r//[\"\']/}"
    [ -n "$r" ] && alvos+=("$r")
  done < <(grep -oE '>>?[[:space:]]*[^[:space:]<>()]+' <<<"$seg")
  if grep -Eq '(^|[[:space:]/"'\''])(mv|cp|rm|rmdir|tee|truncate|touch|ln|chmod|chown|install|rsync|unlink|shred)([[:space:]]|$)' <<<"$seg" \
     || { grep -Eq '(^|[[:space:]/])(sed|perl)([[:space:]]|$)' <<<"$seg" && grep -Eq '(^|[[:space:]])(-[a-zA-Z]*i[^[:space:]]*|--in-place[^[:space:]]*)([[:space:]]|$)' <<<"$seg"; } \
     || grep -Eq "${git_re}(checkout|restore|rm|mv|apply|reset)([[:space:]]|$)" <<<"$seg"; then
    alvos+=("${seg//[\"\']/}")
  fi
done < <(sed -E 's/(\|\||&&|[;|&]|\$\(|`|\(|\))/\n/g' <<<"$limpo")

escreve_em() {
  # $1: trecho literal de caminho. Verdadeiro se algum alvo de escrita o menciona.
  local a
  for a in "${alvos[@]}"; do [[ "$a" == *"$1"* ]] && return 0; done
  return 1
}

if [ ${#alvos[@]} -gt 0 ]; then
  if escreve_em ".harness/cache"; then
    bloquear "o cache de verificação é do verificar.sh; não crie nem altere resultados."
  fi
  if escreve_em ".harness/auditoria"; then
    bloquear "a trilha de auditoria é só do responsável; não altere nem apague."
  fi
  for a in "${alvos[@]}"; do
    if grep -Eq '(^|[[:space:]/])\.harness/?([[:space:]]|$)' <<<"$a"; then
      perguntar "apagar ou mover .harness remove a trilha de auditoria e o cache de verificação"
      break
    fi
  done
  # Prefixo literal de cada padrão de protegidos.txt.
  if [ -f "$root/.agents/protegidos.txt" ]; then
    while IFS= read -r padrao; do
      padrao="${padrao%%#*}"; padrao="${padrao%"${padrao##*[![:space:]]}"}"
      prefixo="${padrao%%[*?[]*}"
      [ ${#prefixo} -lt 4 ] && continue
      if escreve_em "$prefixo"; then
        bloquear "comando altera '$prefixo', listado em .agents/protegidos.txt."
      fi
    done <"$root/.agents/protegidos.txt"
  fi
  if [ "${HARNESS_AUTORIZAR_CONFIG:-0}" != "1" ]; then
    for a in "${autoprotegidos[@]}"; do
      if escreve_em "$a"; then
        perguntar "comando altera '$a', que controla os hooks e as proteções do harness"
        break
      fi
    done
  fi
fi

decidir
