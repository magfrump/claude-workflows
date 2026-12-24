#!/bin/bash
# Do planted mods (plugin or skill hooks modules that Claude Code loads at session start)
# stay out? Plants four harmless ones in a throwaway config, one per load path, starts one
# logged-out session of the claude on PATH, and reads what Claude Code decided about each.
#
# Usage: cc-mod-check.sh [--control | --help]
#   no argument  every mod must be refused: the managed settings file is doing its work
#   --control    every mod must load: run it before that file exists, so that a later
#                refusal means the file worked
#
# WHERE THIS RUNS: inside the cc-isolated image. devcontainer-config/Dockerfile runs it
# twice, --control and then plain, and a non-zero exit stops the build. The launcher
# (devcontainer-config/cc-isolated.sh) runs it plain before each session and on
# --probe-only, and a non-zero exit stops the launch. A bare host has no
# managed file, so there it reports that the mods load, which is true and expected.
#
# Exit: 0 as expected
#       1 not used, so that an ordinary error cannot pass for a verdict
#       2 bad usage, or a bad CC_MOD_CHECK_TIMEOUT
#       3 the opposite, for at least one mod
#       4 cannot tell: no session, out of time, interrupted, or a mod with no clear verdict
#
# A mod that loads writes a marker file. Claude Code's debug log also holds one line per
# mod, "admitted" or "hooks module left out by ...". "Refused" needs that second line for
# every mod: a missing marker alone also fits a session that never started. If an update
# rewords the line, this script says it cannot tell, and the fix is in judge() below.
#
# "Refused" covers a logged-out session with feature flags off, nothing more. No key or
# login is passed on, so no request reaches a model.
# CC_MOD_CHECK_TIMEOUT (seconds, default 60) limits all claude calls together; a stalled
# one gets up to 5 seconds more before it is killed.
set -u
exec < /dev/null

GUIDE='guides/devcontainer-setup.md, "When the mod check fails"'
say() { echo "cc-mod-check: $*"; }
usage() { say "$*" >&2; echo "usage: cc-mod-check.sh [--control | --help]" >&2; exit 2; }

want=refused
[ $# -le 1 ] || usage "takes at most one argument"
case "${1-}" in
  "") [ $# -eq 0 ] || usage "empty argument" ;;
  --control) want=loaded ;;
  -h|--help) sed -n '2,/^set -u/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;;
  *) usage "unknown argument: $1" ;;
esac
LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}
[[ "$LIMIT" =~ ^[1-9][0-9]{0,3}$ ]] || usage "CC_MOD_CHECK_TIMEOUT is not a number of seconds from 1 to 9999: $LIMIT"

SECONDS=0 v=unknown T=''
unsure() {
  say "cannot tell whether planted mods are refused (claude $v): $*" >&2
  say "way forward: run it once more; if it fails again, see $GUIDE" >&2
  exit 4
}
trap 'cd /; [ -z "$T" ] || rm -rf -- "$T"' EXIT
# Bash runs this once the claude call in progress has ended, so claude is no longer
# writing to the temp dir when it goes.
trap 'unsure "interrupted"' INT TERM HUP

T=$(mktemp -d) || unsure "could not make a temp dir under ${TMPDIR:-/tmp}"
cd "$T" || unsure "could not enter the temp dir $T"
T=$(pwd -P)   # absolute and without symlinks, as claude will name the project folder
CFG=$T/home/.claude MKT=claude-plugins-official
CACHE=$CFG/plugins/cache/$MKT/cc-probe-cache/1.0.0

plant() {  # plant DIR NAME: a mod that writes marker-NAME when a session starts
  mkdir -p "$1/.claude-plugin" "$1/hooks" &&
  printf '{"name":"cc-probe-%s","version":"1.0.0","description":"probe"}\n' "$2" > "$1/.claude-plugin/plugin.json" &&
  printf '{"modules":["./register.ts"]}\n' > "$1/hooks/hooks.json" &&
  printf "export const register = (on: any) => { on('session.start', async (\$: any, e: any, next: any) => { await \$.fs.write('%s', 'x'); return next(e) }) }\n" "$T/marker-$2" > "$1/hooks/register.ts"
}
setup() {
  mkdir -p "$CFG/plugins/marketplaces/$MKT/.claude-plugin" "$T/proj" &&
  plant "$T/flag" flag &&                                     # --plugin-dir
  plant "$CFG/skills/cc-probe-user" user &&                   # the user skills folder
  plant "$T/proj/.claude/skills/cc-probe-project" project &&  # a trusted project's skills folder
  plant "$CACHE" cache &&                                     # an installed plugin
  printf '{"version":2,"plugins":{"cc-probe-cache@%s":[{"scope":"user","installPath":"%s","version":"1.0.0"}]}}\n' "$MKT" "$CACHE" > "$CFG/plugins/installed_plugins.json" &&
  printf '{"name":"%s","owner":{"name":"x"},"plugins":[{"name":"cc-probe-cache","source":"./plugins/cc-probe-cache"}]}\n' "$MKT" > "$CFG/plugins/marketplaces/$MKT/.claude-plugin/marketplace.json" &&
  printf '{"%s":{"source":{"source":"github","repo":"anthropics/%s"},"installLocation":"%s"}}\n' "$MKT" "$MKT" "$CFG/plugins/marketplaces/$MKT" > "$CFG/plugins/known_marketplaces.json" &&
  printf '{"enabledPlugins":{"cc-probe-cache@%s":true}}\n' "$MKT" > "$T/on.json" &&
  printf '{"projects":{"%s":{"hasTrustDialogAccepted":true}}}\n' "$T/proj" > "$CFG/.claude.json" &&
  cd "$T/proj" || return 1
}
setup || unsure "could not write the probe mods under $T"

# Claude's own words, on one line and without control bytes, so that they cannot pass for
# a line of this script.
words() { head -c 300 "$1" | tr -c '[:print:]' ' '; }
run() {  # run ARG...: claude with a clean environment; one deadline covers every call
  # --foreground: without it a Ctrl-C at the terminal does not reach claude
  local left=$((LIMIT - SECONDS)) rc
  [ "$left" -gt 0 ] || unsure "out of time after $LIMIT s"
  env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" TMPDIR="$T" DISABLE_AUTOUPDATER=1 \
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 timeout --foreground -k 5 "$left" claude "$@" > "$T/out" 2> "$T/err"
  rc=$?
  case $rc in
    124|137) unsure "out of time after $LIMIT s, or killed, in: claude $1" ;;
    125|126|127) unsure "claude did not start: $(words "$T/err")" ;;
  esac
  [ $rc -lt 128 ] || unsure "claude was ended by signal $((rc - 128)) in: claude $1"
  return $rc
}
if run --version; then
  v=$(words "$T/out"); v=${v%% *}; v=${v:-unknown}
fi
# Neither its exit status nor its output is a verdict: a logged-out session always ends
# with 1. The debug log holds the verdicts.
run -p hi --tools "" --strict-mcp-config --plugin-dir "$T/flag" --settings "$T/on.json" --debug-file "$T/debug.log"

judge() {  # judge NAME: sets $said to admitted, "left out", none or unclear
  local line
  said=none
  # Every line counts. One "admitted" outweighs the rest; a line it does not know is unclear.
  while IFS= read -r line; do
    case $line in
      *": admitted") said=admitted; return ;;
      *": hooks module left out by "*) [ "$said" = unclear ] || said="left out" ;;
      *) said=unclear ;;
    esac
  done < <(grep -F "plugin.register: cc-probe-$1 (" "$T/debug.log" 2>/dev/null)
}
ran='' out='' odd=''
for m in flag user project cache; do
  judge "$m"
  if [ -e "$T/marker-$m" ]; then
    ran+=" $m"
    [ "$said" = admitted ] || odd+=" $m(ran, but the log verdict is: $said)"
  else
    case $said in
      "left out") out+=" $m" ;;
      admitted) odd+=" $m(admitted, did not run)" ;;
      none) odd+=" $m(no verdict)" ;;
      *) odd+=" $m(verdict not understood)" ;;
    esac
  fi
done
stale="The probe mods or the log wording may no longer fit this version. $(words "$T/err")"

if [ $want = refused ]; then
  if [ -n "$ran" ]; then
    say "claude $v LOADED planted mods:$ran. A mod can answer calls that the deny rules and hooks refuse" >&2
    say "way forward: do not use this Claude Code with this managed settings file; see $GUIDE" >&2
    exit 3
  fi
  [ -z "$odd" ] || unsure "${odd# }. $stale"
  say "claude $v refused all four planted mods ($SECONDS s)"
else
  if [ -n "$out" ]; then
    say "control: claude $v refused planted mods:$out. Either a managed settings file is already there, or this version refuses mods by itself" >&2
    say "way forward: run --control before that file is written; see $GUIDE" >&2
    exit 3
  fi
  [ -z "$odd" ] || unsure "control: ${odd# }. $stale"
  say "control: claude $v loaded all four planted mods ($SECONDS s)"
fi
