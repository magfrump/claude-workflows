# cc-first-open.sh — cc-isolated's first-open check, a host tool (decision log row 71): install.sh's PAYLOAD ships it, the
# bless hashes it, and cc-isolated.sh checks it (verify_host_tools), then sources it after cc-exit-scan.sh, whose scan_vis
# it needs, as it needs projects_dir. Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5,
# research-2026-12-04-first-open-check-build.md, research-2026-12-09-first-open-wiring.md.
# shellcheck shell=bash
# Before a launch, on the host, it reads the checkout with plain file reads, find and jq (no git, no project code, no
# file's contents outside the checkout) and decides whether the session loads the project's own configuration. Off:
# claude starts with `--setting-sources user`, which drops the project's settings files, .mcp.json servers, skills,
# subagents, rules and CLAUDE.md, in the session and its subagents (probed on Claude Code 2.1.336). On: no flag, when
# the check completes and counts nothing, or the owner acknowledged the digest of what it counts now (cc-isolated
# --trust-config DIGEST [REPO]). What counts, is listed or cannot be acknowledged is the code's, not restated here:
# fo_scan's walk and case arms, fo_tree, fo_variant, fo_jq and fo_cmd. Anything counted it cannot model or read keeps settings off (H2).

FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"      # directory levels the walk reads
FO_MAX_FILES="${FO_MAX_FILES:-5000}"    # matching files
FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}" # size of one settings or .mcp.json file
FO_MAX_READ="${FO_MAX_READ:-67108864}"  # size of any checkout file the check reads
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk, and for the check's reads
# after them (checked per file, record and named script; the screen's print is not)
FO_JQ="${FO_JQ:-jq}"
# Project env keys that may be acknowledged: none of them changes what a command
# resolves to or loads (PATH, BASH_ENV, NODE_OPTIONS, LD_PRELOAD, PYTHONPATH and
# GIT_CONFIG_* would, and stay off). Padded with spaces for whole-word matching.
FO_ENV_OK=' BASH_DEFAULT_TIMEOUT_MS BASH_MAX_TIMEOUT_MS BASH_MAX_OUTPUT_LENGTH MAX_THINKING_TOKENS CLAUDE_CODE_MAX_OUTPUT_TOKENS MCP_TIMEOUT MCP_TOOL_TIMEOUT DISABLE_TELEMETRY DISABLE_ERROR_REPORTING DISABLE_AUTOUPDATER DISABLE_COST_WARNINGS CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC '
# Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of
# hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled.
# shellcheck disable=SC2016  # a literal key name, not an expansion
FO_INERT=' $schema permissions model includeCoAuthoredBy includeGitInstructions cleanupPeriodDays outputStyle language alwaysThinkingEnabled spinnerTipsEnabled respectGitignore enableAllProjectMcpServers enabledMcpjsonServers disabledMcpjsonServers claudeMdExcludes attribution autoMemoryEnabled disableAllHooks '
FO_HELPERS=' apiKeyHelper awsAuthRefresh awsCredentialExport otelHeadersHelper '
FO_INTERP=' bash sh node python3 python '   # reviewed interpreters: `I script [args]`
FO_SHOW=20                                  # lines shown per group
FO_CLAUDE=(--setting-sources user)          # narrowed until fo_launch widens it

# fo_vis STRING: one visible line. Backslash, newline and CR are escaped first, so a value from
# the checkout cannot start a line of its own; scan_vis then turns other non-printing bytes into '?'.
fo_vis() {
  local s="$1"
  s="${s//\\/\\\\}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"
  printf '%s\n' "$s" | scan_vis
}

fo_reset() {
  FO_STATE=off FO_DIGEST="" FO_ERR="" FO_NCONF=0
  FO_RUN=() FO_BAD=() FO_FETCH=() FO_INSTR=() FO_INSTALL=() FO_UNUSED=() FO_HOST=() FO_HIDE=() FO_GIT=() FO_SETTINGS=() FO_REC=() FO_NAMED=()
}

# fo_target ROOT TOKEN: set FO_T to the checkout-relative path of the regular file
# TOKEN names, resolved from ROOT (the directory holding the .claude/ or .mcp.json,
# relative to the checkout); return 1 when it is not one inside the checkout.
# @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point.
fo_target() {
  local t="$2" p r
  case "$t" in
    @R/*) p="${1:+$1/}${t#@R/}" ;;
    /workspace/*) p="${t#/workspace/}" ;;
    /*|@*|-*|'') return 1 ;;
    *) p="${1:+$1/}$t" ;;
  esac
  r="$(readlink -f -- "$FO_WS/$p")" || return 1
  case "$r" in "$FO_WSR"/*) ;; *) return 1 ;; esac
  [ -f "$r" ] || return 1
  FO_T="${r#"$FO_WSR"/}"
}

# fo_prog ROOT LABEL SHOWN WORD... : the allowlist. A command is acknowledgeable
# only as an in-checkout file (a path with a slash), or a reviewed interpreter whose
# first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD.
fo_prog() {
  local root="$1" label="$2" shown="$3"; shift 3
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
  else
    FO_BAD+=("$label: $shown (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)")
    return 0
  fi
  FO_RUN+=("$label: $shown -> $FO_T")
  FO_NAMED+=("$FO_T")
}

# fo_cmd ROOT LABEL COMMAND: a shell-string command (hooks, helpers, status line).
# Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words
# are modelled: other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a
# newline) is unacknowledgeable. A literal @ is refused before @R stands in for the
# variable, so a path the shell reads as ./@R/x is never digested as ./x, and so is a
# first word holding =, which the shell runs as an assignment.
fo_cmd() {
  local c="$3" t w=() out=()
  if [[ "$c" == *@* ]]; then FO_BAD+=("$2: $3 (an @ the check does not model)"); return 0; fi
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
  if [[ "$c" == *[$'\n\r\t']* ]]; then FO_BAD+=("$2: $3 (spans lines)"); return 0; fi
  read -ra w <<< "$c"
  if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)"); return 0; fi
  for t in "${w[@]}"; do
    [[ "$t" =~ ^\"[^\"]*\"$ ]] && t="${t:1:${#t}-2}"
    if [[ "$t" =~ [^A-Za-z0-9@._/+:,%=-] ]]; then
      FO_BAD+=("$2: $3 (shell syntax the check does not model)"); return 0
    fi
    out+=("$t")
  done
  [ "${#out[@]}" -gt 0 ] || { FO_BAD+=("$2: empty command"); return 0; }
  # Claude Code runs these in the session's current directory, which a cd moves: only a
  # script anchored at the project root resolves to the file digested.
  t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || ( "$t" != "${out[0]}" && "${out[2]:-}" != @R/* && "${out[2]:-}" != /workspace/* ) ) ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
    else FO_BAD+=("$2: $3 (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"); fi; return 0; fi
  fo_prog "$1" "$2" "$3" "${out[@]}"
}

# fo_jq ROOT FILE KIND: parse one settings or .mcp.json file into NUL-separated
# (kind, label, value) records and model each.
fo_jq() {
  local root="$1" f="$2" kind="$3" k l v a=() prog recs argv fd
  if [ "$(wc -c < "$FO_WS/$f")" -gt "$FO_MAX_BYTES" ]; then FO_ERR="$f is larger than FO_MAX_BYTES ($FO_MAX_BYTES)"; return 1; fi
  if [ "$("$FO_JQ" -s length "$FO_WS/$f" 2>/dev/null)" != 1 ]; then FO_ERR="$f is not one valid JSON value"; return 1; fi
  # Never a jq `.` followed by a blank after `|`, `(`, `;`, `{` or a word such
  # as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source.
  if [ "$kind" = settings ]; then
    # shellcheck disable=SC2016  # jq program, not shell
    prog='def on($list; $w): $list | split(" ") | any(.==$w);
      if type != "object" then ["BAD","not a JSON object",""] else to_entries[] | .key as $k | .value as $v |
      if on($inert; $k) then empty
      elif $k == "hooks" then
        if ($v|type) != "object" then ["BAD","hooks is not an object",""] else $v | to_entries[] | .key as $e |
        if (.value|type) != "array" then ["BAD","hooks."+$e+" is not a list",""] else .value[] |
        if type != "object" or ((keys - ["matcher","hooks"])|length) > 0 or ((.hooks|type) != "array") then ["BAD","hooks."+$e+": a group of a shape the check does not model",""]
        else .hooks[] | if type == "object" and .type == "command" and (.command|type) == "string" and ((keys - ["type","command","timeout"])|length) == 0
          then ["CMD","hook "+$e, .command] else ["BAD","hooks."+$e+": a hook that is not a plain command: "+tojson,""] end end end end
      elif $k == "statusLine" then
        if ($v|type) == "object" and $v.type == "command" and ($v.command|type) == "string" and ((($v|keys) - ["type","command","padding"])|length) == 0
        then ["CMD","statusLine",$v.command] else ["BAD","statusLine of a shape the check does not model",""] end
      elif on($helpers; $k) then if ($v|type) == "string" then ["CMD",$k,$v] else ["BAD",$k+" is not a string",""] end
      elif $k == "env" then if ($v|type) != "object" then ["BAD","env is not an object",""]
        else $v | keys[] | select(on($envok; .) | not) | ["BAD","env key "+.+" (not on the reviewed list)",""] end
      elif $k == "enabledPlugins" or $k == "extraKnownMarketplaces" then ["FETCH",$k,($v|tojson)]
      else ["BAD","settings key "+$k+" (not on the reviewed list)",""] end end'
  else
    # shellcheck disable=SC2016
    prog='def on($list; $w): $list | split(" ") | any(.==$w);
      if type != "object" or ((keys - ["mcpServers"])|length) > 0 or ((.mcpServers // {}|type) != "object") then ["BAD","keys or shapes the check does not model",""]
      else (.mcpServers // {}) | to_entries[] | .key as $n | .value as $s |
      if ($s|type) != "object" or ((($s|keys) - ["type","command","args","env","url","headers"])|length) > 0
         or (($s.env // {}|type) != "object") or (($s.args // []|type) != "array") or ([$s.args // [] | .[] | strings] | length) != ($s.args // [] | length)
      then ["BAD","MCP server "+$n+": keys or shapes the check does not model",""]
      else ($s.env // {} | keys[] | select(on($envok; .) | not) | ["BAD","MCP server "+$n+": env key "+.+" (not on the reviewed list)",""]),
        (if ($s.command|type) == "string" then ["ARGV","MCP server "+$n, ([$s.command] + ($s.args // []) | tojson)]
         elif ($s.url|type) == "string" then ["FETCH","MCP server "+$n,$s.url]
         else ["BAD","MCP server "+$n+": neither a command nor a url",""] end) end end'
  fi
  # Whole output to a file first, so a jq that fails partway is an error, never
  # a shorter list of records (H2).
  recs="$(mktemp)"
  if ! "$FO_JQ" -j --arg inert "$FO_INERT" --arg helpers "$FO_HELPERS" --arg envok "$FO_ENV_OK" \
         "$prog"' | .[] | gsub("\u0000"; "\\0"), "\u0000"' "$FO_WS/$f" > "$recs" 2>/dev/null; then
    rm -f "$recs"; FO_ERR="jq could not read $f"; return 1
  fi
  # Opened first and checked: errexit is off here, and an unread list must be an error, never no records (H2).
  exec {fd}< "$recs" || { rm -f "$recs"; FO_ERR="could not read the records of $f"; return 1; }
  while IFS= read -r -d '' k && IFS= read -r -d '' l && IFS= read -r -d '' v; do
    ! fo_due || break; case "$k" in
      CMD) fo_cmd "$root" "$l ($f)" "$v" ;;
      ARGV) a=(); argv="$(mktemp)"
            if "$FO_JQ" -j '.[] | gsub("\u0000"; "\\0"), "\u0000"' <<< "$v" > "$argv" 2>/dev/null; then
              mapfile -d '' -t a < "$argv"
            fi
            rm -f "$argv"
            if [ "${#a[@]}" -eq 0 ]; then FO_BAD+=("$l ($f): an argument list jq could not read"); continue; fi
            # Claude Code expands ${VAR} in .mcp.json command and args: unmodelled.
            if [[ "${a[*]}" == *[\$@]* ]]; then FO_BAD+=("$l ($f): $(printf '%q ' "${a[@]}")(a \$ or @ the check does not model)"); continue; fi
            fo_prog "$root" "$l ($f)" "$(printf '%q ' "${a[@]}")" "${a[@]}" ;;
      FETCH) FO_FETCH+=("$l ($f): $v") ;;
      *) FO_BAD+=("$l ($f)") ;;
    esac
  done <&"$fd"
  exec {fd}<&-; rm -f "$recs"
}

# fo_rec PATH: a digest record — path, resolved path, executable bit and content hash — for a
# checkout-relative path that must resolve to a regular file inside the checkout.
fo_rec() {
  local r x=- q h
  r="$(readlink -f -- "$FO_WS/$1")" || r=""
  case "$r" in "$FO_WSR"/*) ;; *) FO_BAD+=("$1 (a link or path leaving the checkout)"); return 1 ;; esac
  [ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }
  [ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR="$1 is larger than FO_MAX_READ ($FO_MAX_READ)"; return 1; }
  h="$(sha256sum < "$r" 2>/dev/null | cut -d' ' -f1)" || h=""
  [ -n "$h" ] || { FO_ERR="$1 cannot be read"; return 0; }
  [ -x "$r" ] && x=x
  printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"
  FO_REC+=("$q")
}

# fo_frontmatter_runs FILE: true when FILE's front matter (between the first two
# --- lines) names hooks or mcpServers, which the check does not model: as a plain,
# quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF
# or a byte-order mark). A line that could spell a key some other way (a backslash
# escape; an explicit-key, alias, anchor or directive mark where a key starts)
# counts as naming them, so it keeps settings off.
fo_frontmatter_runs() {
  awk '{ sub(/\r$/, "") } NR == 1 { sub(/^\357\273\277/, "") }
       NR == 1 && $0 !~ /^---[ \t]*$/ { exit 1 } NR > 1 && $0 ~ /^---[ \t]*$/ { exit 1 }
       NR > 1 && /(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/ { found = 1; exit 0 }
       NR > 1 && (/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/) { found = 1; exit 0 }
       END { exit !found }' "$1" 2>/dev/null
}

# fo_linked PATH: an instruction file that is a link counts as configuration, so
# it is digested and one leaving the checkout cannot be acknowledged.
fo_linked() {
  [ -L "$FO_WS/$1" ] || return 0
  FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true
}

# fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END.
fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)}"; [ -n "$FO_ERR" ]; }

# fo_own PATH: PATH's resolved file when it is inside the checkout, /dev/null otherwise (the advisory reads).
fo_own() { local r; r="$(readlink -f -- "$FO_WS/$1")" && [[ "$r" == "$FO_WSR"/* ]] || r=/dev/null; printf '%s\n' "$r"; }

# fo_variant PATH: true when a name right after a .claude/ (settings files, skills, agents, commands, workflows), the
# .claude/ itself before one, or a .mcp.json is spelled in another case, at any position in PATH.
fo_variant() {
  local r="$1/" s prev=""
  while [ -n "$r" ]; do s="${r%%/*}"; r="${r#*/}"
    [[ "${prev,,}/${s,,}" != .claude/@(settings.json|settings.local.json|skills|agents|commands|workflows) || "$prev/$s" == ".claude/${s,,}" ]] || return 0
    [[ "${s,,}" != .mcp.json || "$s" == .mcp.json ]] || return 0; prev="$s"
  done; return 1
}

# fo_tree PATH: a file in a skill, subagent, command or workflow tree, or another path the walk took under a .claude/
# (fo_scan's case arms say which): counted, and digested unless fo_rec refuses it (a link leaving the checkout, not a
# file); refused when a configuration name in it is spelled another way, a non-ASCII name stands where one would, or
# its front matter names hooks or mcpServers; listed if it is a workflow or holds a shell line.
fo_tree() {
  local p="$1"
  FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || return 0
  if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || fo_variant "$p"; then
    FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
  elif [[ "/$p" == */.claude/workflows/* ]]; then FO_RUN+=("workflow script, runs when workflows are on: $p")
  elif [ -f "$FO_WS/$p" ] && fo_frontmatter_runs "$FO_WS/$p"; then FO_BAD+=("$p (front matter names hooks or mcpServers)")
  elif [ -f "$FO_WS/$p" ] && grep -q '!`' "$FO_WS/$p" 2>/dev/null; then FO_RUN+=("shell line, runs when invoked: $p")
  fi
}

# fo_scan WS: fill the groups, FO_REC and FO_ERR from the checkout's files.
fo_scan() {
  FO_WS="$1"; FO_END=""
  local list err rc p d deep fd; local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale
  # Every containment test compares against FO_WSR: an empty one would accept any path.
  FO_WSR="$(readlink -f -- "$1")" && [ -n "$FO_WSR" ] || { FO_ERR="the checkout's path could not be resolved"; return 0; }
  list="$(mktemp)"; err="$(mktemp)"
  rc=0
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" \( -name .git ! -ipath '*/.claude/*' \) -prune -o \
      \( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
         -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o -iname '.mcp.j*on' -o \( -iname .claude -type l \) \
         -o \( \( -type l -ipath '*/.claude/*' -o -ipath '*/.claude/*[! -~]*' \) \( ! -path '*/.claude/worktrees/*/*' -o -ipath '*/.claude/worktrees/*/.claude/*' \) \) \
         -o -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md -o -name .gitattributes \
         -o -name .gitmodules -o -name .lfsconfig -o -path '*/.vscode/tasks.json' -o -name .envrc -o -name .devcontainer \) \
      \( ! -type d -o -name .devcontainer \) -print0 ) > "$list" 2> "$err" || rc=$?
  if [ "$rc" = 124 ]; then FO_ERR="the walk took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"
  elif [ "$rc" != 0 ]; then FO_ERR="the walk could not read every path: $(head -n1 "$err")"
  elif ! deep="$(cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -mindepth "$((FO_MAX_DEPTH + 1))" -print -quit 2>/dev/null)"; then
    FO_ERR="the depth walk failed or took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"
  elif [ -n "$deep" ]; then
    FO_ERR="the checkout is deeper than FO_MAX_DEPTH ($FO_MAX_DEPTH levels)"
  elif [ "$(tr -cd '\0' < "$list" | wc -c)" -gt "$FO_MAX_FILES" ]; then
    FO_ERR="more than FO_MAX_FILES ($FO_MAX_FILES) matching files"
  fi
  rm -f "$err"
  [ -z "$FO_ERR" ] || { rm -f "$list"; return 0; }
  # Opened first and checked: errexit is off here, and an unread list must not count as nothing to count (H2).
  exec {fd}< "$list" || { rm -f "$list"; FO_ERR="could not read the walk's list of matching files"; return 0; }
  FO_END=$((SECONDS + FO_TIMEOUT))
  while IFS= read -r -d '' p; do
    p="${p#./}"
    ! fo_due || break
    # A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block.
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
    elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then
      FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi
    case "/$p" in
      */.claude/settings.json|*/.claude/settings.local.json|*/.mcp.json)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue; FO_SETTINGS+=("$p")
        d="${p%/*}"; [ "$d" != "$p" ] || d=""
        case "$p" in
          *.mcp.json) fo_jq "$d" "$p" mcp || break ;;
          *) d="${d%.claude}"; d="${d%/}"; fo_jq "$d" "$p" settings || break ;;
        esac ;;
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*) fo_tree "$p" ;;
      # Listed names count (fo_tree) in a configuration tree of any case, and under a .claude/ but for its rules and
      # CLAUDE.md and a nested checkout's other files (below .claude/worktrees/NAME/, outside any .claude/ in it).
      */.claude/rules/*|*/.claude/CLAUDE.md|*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md|*/.gitattributes|*/.gitmodules|*/.lfsconfig|*/.devcontainer|*/.vscode/tasks.json|*/.envrc)
        if [[ "/${p,,}" == */.claude/@(skills|agents|commands|workflows)/* ]] || { [[ "/$p" == */.claude/* && "/$p" != */.claude/@(rules/*|CLAUDE.md) ]] &&
             [[ "/$p" != */.claude/worktrees/*/* || "/${p,,}" == */.claude/worktrees/*/.claude/* ]]; }; then fo_tree "$p"; continue; fi ;;&
      */.claude/rules/*|*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$(fo_own "$p")" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
      */.gitattributes) while IFS= read -r d; do FO_HIDE+=("$p: $d"); done \
                          < <(grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$(fo_own "$p")" 2>/dev/null | cut -c1-500 || true) ;;
      */.gitmodules|*/.lfsconfig) FO_GIT+=("$p")
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' "$(fo_own "$p")" 2>/dev/null | cut -c1-500 || true) ;;
      */.devcontainer) FO_UNUSED+=("$p (cc-isolated builds its own container)") ;;
      */.vscode/tasks.json|*/.envrc) FO_HOST+=("$p") ;;
      */.claude|*/.claude/*) fo_tree "$p" ;;  # any other path the walk took under a .claude/
      *) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (another case or spelling of a configuration name: not modelled)") ;;
    esac
  done <&"$fd"
  exec {fd}<&-; rm -f "$list"
  for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done
  for p in package.json .npmrc .yarnrc .yarnrc.yml bunfig.toml pnpm-workspace.yaml conftest.py pytest.ini tox.ini \
           setup.py pyproject.toml noxfile.py build.rs .cargo/config.toml Makefile justfile gradlew mise.toml; do
    [ -e "$FO_WS/$p" ] && FO_INSTALL+=("$p")
  done
  fo_due || true  # an overrun in the last file, record or script is reported too
}

# fo_group TITLE ITEM...: one titled group, FO_SHOW lines at most, the rest counted.
fo_group() {
  local title="$1" i=0 it; shift
  [ $# -gt 0 ] || return 0
  echo "  $title"
  for it in "$@"; do
    i=$((i + 1)); [ "$i" -le "$FO_SHOW" ] || { echo "    ... and $(($# - FO_SHOW)) more not shown"; break; }
    printf '    %s\n' "$(fo_vis "$it")"
  done
}

fo_record_path() { echo "$(projects_dir)/$1.first-open"; }

# fo_check WS PID: scan and decide. Sets FO_STATE (on|off), FO_DIGEST, FO_ERR.
fo_check() {
  fo_reset
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  local rec; rec="$(fo_record_path "$2")"
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
  return 0
}

# fo_screen WS: what the owner reads before acknowledging.
fo_screen() {
  local f
  echo "First-open check of $(fo_vis "$1")"
  fo_group "Runs as a command once you acknowledge (hooks, helpers, status line, MCP servers, skills, workflows):" "${FO_RUN[@]}"
  fo_group "Cannot be acknowledged, so project settings stay off:" "${FO_BAD[@]}"
  fo_group "Fetched from outside the checkout, not inspected:" "${FO_FETCH[@]}"
  fo_group "Loads as instructions once you acknowledge:" "${FO_INSTR[@]}"
  fo_group "Runs when you install, build or test (advisory: the container is the control; root only):" "${FO_INSTALL[@]}"
  fo_group "Not used by cc-isolated:" "${FO_UNUSED[@]}"
  fo_group "Acts on the host if you open the checkout there:" "${FO_HOST[@]}"
  fo_group "Can hide a diff from a plain git diff:" "${FO_HIDE[@]}"
  fo_group "Fetched by git or git-lfs if you run it:" "${FO_GIT[@]}"
  for f in "${FO_SETTINGS[@]}"; do
    echo "  --- $(fo_vis "$f") in full:"
    "$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis \
      | awk '{ if (NR <= 200) print "    " $0 } END { if (NR > 200) print "    ... " NR - 200 " more lines: read the file itself" }' || true
  done
}

# fo_launch WS PID: called by the launch action before the container starts. Sets
# FO_CLAUDE (claude options); it starts narrowed, and only a completed check
# widens it.
# shellcheck disable=SC2034  # FO_CLAUDE is read by cc-isolated.sh
fo_launch() {
  FO_CLAUDE=(--setting-sources user)
  fo_check "$1" "$2"
  if [ "$FO_STATE" = on ]; then
    FO_CLAUDE=()
    if [ -n "$FO_DIGEST" ]; then echo "Project settings: on (you acknowledged digest $FO_DIGEST)."
    else echo "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude, a nested checkout's other files aside)."; fi
    return 0
  fi
  if [ -n "$FO_ERR" ]; then
    echo "Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))."
    echo "  claude starts with --setting-sources user: the project's CLAUDE.md, skills, hooks, env and MCP servers do not load."
    return 0
  fi
  fo_screen "$1"
  echo "Digest: $FO_DIGEST"
  [ ! -f "$(fo_record_path "$2")" ] || echo "Changed since your last acknowledgement of this checkout."
  echo "Project settings: OFF for this session: claude starts with --setting-sources user, so the"
  echo "  project's CLAUDE.md, skills, hooks, env and MCP servers do not load."
  if [ "${#FO_BAD[@]}" = 0 ]; then
    echo "  To turn them on from the next launch, after reading the above:"
    echo "    cc-isolated --trust-config $FO_DIGEST $(printf '%q' "$1")"
  fi
}

# fo_trust WS PID DIGEST: record an acknowledgement, only of the digest the
# checkout has now and only when everything in it is modelled.
fo_trust() {
  local rec tmp=""
  [[ "$3" =~ ^[0-9a-f]{64}$ ]] || { echo "ERROR: --trust-config needs the 64-hex digest a launch printed." >&2; return 2; }
  fo_check "$1" "$2"
  if [ -n "$FO_ERR" ]; then echo "ERROR: the check could not complete: $(fo_vis "$FO_ERR"). Nothing recorded." >&2; return 1; fi
  if [ "$FO_NCONF" = 0 ]; then echo "Nothing to acknowledge: the checkout holds no project configuration; settings are already on."; return 0; fi
  if [ "${#FO_BAD[@]}" -gt 0 ]; then
    { echo "ERROR: these cannot be acknowledged, so project settings stay off. Nothing recorded:"
      fo_group "Cannot be acknowledged:" "${FO_BAD[@]}"; } >&2
    return 1
  fi
  if [ "$3" != "$FO_DIGEST" ]; then
    echo "ERROR: the checkout changed since that screen (digest now $FO_DIGEST). Nothing recorded." >&2
    echo "  Launch again to read the new screen, then acknowledge the digest it prints." >&2
    return 1
  fi
  rec="$(fo_record_path "$2")"
  # Each step checked: the launcher calls this left of `||`, where errexit is off.
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
  fi
  echo "Acknowledged $FO_DIGEST for $(fo_vis "$1"): project settings load from the next launch."
  echo "  Any change to what that digest covers turns them off again. To withdraw: rm $(printf '%q' "$rec")"
}
