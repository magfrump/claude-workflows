#!/bin/bash
# board.sh: the cross-project board. Host only, no LLM.
# Reads a registry of repos and prints each one's open `you:` questions as its
# default branch's commit holds them (plan D8: an answer counts once it reaches
# main, so the board shows what the dev cycle reads, never a working tree), and
# writes one owner answer back to a repo's main as an answers-class commit.
# Design: docs/working/research-2026-11-12-host-board-answer-route.md sections
# 3 to 6, docs/working/research-2026-11-12-host-board-listing.md (unit 1) and
# docs/working/research-2026-11-12-host-board-answer-commit.md (unit 2) and
# docs/working/research-2026-11-12-host-board-answer-in-place.md (unit 3); the
# feedback and weekly lines: docs/working/research-2026-11-20-board-pending-feedback.md.
# The parts: lib/board-collect.sh reads each repo into records, render_text
# below prints the listing from them, and lib/board-answer.sh writes an answer
# (docs/working/research-2026-11-23-board-split.md).
#
# Usage: ~/.claude/scripts/board.sh                          (the listing)
#        ~/.claude/scripts/board.sh answer PROJECT Q-NNN TEXT (one answer)
#        ~/.claude/scripts/board.sh answer-file FILE [--dry-run] (a saved listing's
#        answered lines, lib/board-answer-file.sh; exit 3 > 1 > 0 as answer's)
#        ~/.claude/scripts/board.sh html [OUT]                (the listing, and
#          the page: lib/board-html.py writes OUT, else BOARD_HTML, else ~/board.html)
# PROJECT is a registry line, or the last part of exactly one.
# Registry: BOARD_REGISTRY, else ~/.config/claude-board/repos: one absolute
# repo path per line; blank lines and lines starting # are skipped.
# Run log: one line per run appended to ~/.local/state/claude-board/runs.log.
# Exit: 0 every project read (answer: written, even if the run log then
# fails); 1 a bad registry line, an unreadable project, no project listed or
# the run log not written (answer: not written, and the line to paste printed
# with the reason, also when a command inside the answer fails before the
# branch moves); 3 (answer and answer-file) written to main, but the checkout
# with main checked out is behind it, and the repair is printed; 2 the run
# refused before reading any repo (a missing file beside this script, no perl
# or python3, no registry or one that cannot be read, no temp directory, bad
# arguments, an answers file that is not a readable file, a today that is not
# a real date, or html's OUT a directory or in no directory); html: 1 also
# when the page was not written (any old page is left as it was).
#
# Trust (H1): the repos are container-writable, so nothing from them runs here.
# questions.sh, harness-feedback.py and the libs are the copies beside it (the installed,
# install-reviewed ones on the host), every git call made in a repo runs under
# the lib's git_harden (the two before it, for git's own variable names and the
# owner's identity, run from / on purpose; python3 runs with -I), only git
# objects are read (no working tree, so no filter runs;
# the in-place write's one index update runs against an empty work tree, so
# git's racy-entry re-hash of other files cannot run a clean filter either),
# and everything printed once the arguments are checked passes through the
# lib's scrub (the refusals before that hold only this script's paths and the
# owner's own arguments). It assumes the
# owner's PATH holds no `.` or empty entry, since commands run with a repo as
# the current directory.
# shellcheck disable=SC2015  # A && B || C: C is the refusal when either fails
set -euo pipefail
export LC_ALL=C
HERE="$(cd -- "$(dirname -- "$0")" && pwd -P)"
SELF="$HERE/${0##*/}"
QS="$HERE/questions.sh"
LIB="$HERE/lib/dev-cycle-read.sh"
HF="$HERE/harness-feedback.py"
COLLECT="$HERE/lib/board-collect.sh"
ANSWER="$HERE/lib/board-answer.sh"
AFILE_LIB="$HERE/lib/board-answer-file.sh"
HTMLR="$HERE/lib/board-html.py"
die() { echo "board: $*" >&2 || :; exit 2; }  # || :: a message that cannot be written does not change the status
for f in "$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB" "$HTMLR"; do
  [[ -f "$f" ]] || die "refusing to run: $f is missing (questions.sh, harness-feedback.py, lib/dev-cycle-read.sh, lib/board-collect.sh, lib/board-answer.sh, lib/board-answer-file.sh and lib/board-html.py must sit beside board.sh)"
done
# html takes no flag: an OUT starting with - (--help, --dry-run) is a slip, not a file name (./-x names one).
[[ $# -eq 0 || ( $# -eq 4 && "$1" == answer ) || ( $# -le 2 && "$1" == html && "${2-}" != -* ) \
   || ( "$1" == answer-file && ( $# -eq 2 || ( $# -eq 3 && "$3" == --dry-run ) ) ) ]] \
  || die "usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, board.sh answer-file FILE [--dry-run], or board.sh html [OUT]"
[[ "${1-}" != answer || "$3" =~ ^Q-[0123456789]+$ ]] || die "not a question ID (Q- and digits): $3"
command -v perl >/dev/null 2>&1 || die "refusing to run: perl is missing, and the output scrub needs it"
command -v python3 >/dev/null 2>&1 || die "refusing to run: python3 is missing, and questions.sh check needs it"
# shellcheck source=lib/dev-cycle-read.sh
source "$LIB"
# shellcheck source=lib/board-collect.sh
source "$COLLECT"
# shellcheck source=lib/board-answer.sh
source "$ANSWER"
# shellcheck source=lib/board-answer-file.sh
source "$AFILE_LIB"
scrub_reexec "$SELF" "$@"
# The answers file by its real path, before the cd below. DRY and WANT_SLUG
# are set here, never inherited, so a single answer is never a dry run.
# shellcheck disable=SC2034  # DRY and WANT_SLUG are read by answer (lib/board-answer.sh)
DRY="" WANT_SLUG="" AFILE=""
if [[ "${1:-}" == answer-file ]]; then
  AFILE="$(realpath -e -- "$2" 2>/dev/null)" && [[ -f "$AFILE" && -r "$AFILE" ]] || die "refusing to run: $2 is not a readable file"
  # shellcheck disable=SC2034  # read by answer and answer_file
  [[ $# -eq 2 ]] || DRY=1
fi
# Today, the local date as the digest takes it (BOARD_TODAY: tests pin it).
TODAY="${BOARD_TODAY:-$(date +%F)}"
realday "$TODAY" || die "refusing to run: today's date ($TODAY) is not a real YYYY-MM-DD date"
# The page's path, made absolute while the caller's directory is current.
OUT=""
if [[ "${1-}" == html ]]; then
  OUT="${2:-${BOARD_HTML:-$HOME/board.html}}"; [[ "$OUT" == /* ]] || OUT="$PWD/$OUT"
  [[ ! -d "$OUT" ]] || die "refusing to run: the page's path $OUT is a directory"
  [[ -d "${OUT%/*}/" ]] || die "refusing to run: the page's directory ${OUT%/*}/ does not exist"
fi
# The registry's path too, so a relative BOARD_REGISTRY names the same file a
# relative OUT or FILE would (it used to be read after the cd, against /).
REG="${BOARD_REGISTRY:-$HOME/.config/claude-board/repos}"; [[ "$REG" == /* ]] || REG="$PWD/$REG"
# Away from every repo before the first git call, so no repo's config is read
# unhardened; then drop an inherited GIT_DIR and the like, and harden.
cd /
# shellcheck disable=SC2046  # one variable name per line
unset $(git rev-parse --local-env-vars)
# The answer's identity is the owner's (the environment, then the global and
# system config), read here, outside any repo and before git_harden hides that
# config, so commit-tree never falls back to a repo-local identity a container
# can write (FP-177: an identity held in the environment counts too).
IDENT=""
if [[ $# -eq 4 || "${1:-}" == answer-file ]]; then
  IDENT=1
  for w in AUTHOR COMMITTER; do
    # shellcheck disable=SC2034  # IDENT is read by answer (lib/board-answer.sh)
    x="$(git -c user.useConfigOnly=true var "GIT_${w}_IDENT" 2>/dev/null)" \
      && [[ "$x" =~ ^([^\<\>]+)\ \<([^\<\>]+)\>\ [0123456789]+\ [-+][0123456789]{4}$ ]] || { IDENT=""; break; }
    export "GIT_${w}_NAME=${BASH_REMATCH[1]}" "GIT_${w}_EMAIL=${BASH_REMATCH[2]}"
  done
fi
git_harden
[[ -f "$REG" ]] || die "no registry at $REG: write one absolute repo path per line (guides/cross-project-board.md)"
[[ -r "$REG" ]] || die "refusing to run: the registry $REG cannot be read"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/claude-board.XXXXXX")" || die "refusing to run: no temp directory could be made under ${TMPDIR:-/tmp}"
# RUN_TMP, not TMP: answer-file points TMP at one directory per line while that
# line's answer runs, and an exit then must still remove the whole run's.
RUN_TMP="$TMP"
trap 'rm -rf -- "$RUN_TMP"' EXIT
# A line the loop prints that is not a project's: printed, and kept for the page.
RECS=(); : > "$TMP/notes"
say() { printf '%s\n' "$1"; printf '%s\0' "$1" >> "$TMP/notes"; }

# The listing from one project's records ($1, lib/board-collect.sh's format).
# The loop below writes the head record itself, so a read that stopped at once
# still prints its head and the stop. A record this cannot read (a type it
# does not know, a main or entry record of the wrong shape, a last record cut
# short: the cases lib/board-html.py refuses the page for) prints an
# UNREADABLE line in the block and returns 1, the other records printed.
# The lines printed here and the footer's are also what
# lib/board-answer-file.sh reads back (board_line, entry_line): a line kind
# added or reworded here changes what an answers file skips, and the case
# "answer-file: every line the listing and the page's run print ..." in
# test/scripts/board.bats fails until that file knows it.
render_text() {
  local r="" t v id route rc=0 T=$'\t' why
  [[ -f "$1" ]] || return 0
  while IFS= read -r -d '' r; do
    t="${r%%$'\t'*}"; v="${r#*$'\t'}"; why=""
    case "$t" in
      head) printf '\n== %s\n' "$v" ;;
      unreadable|feedback|weekly) printf '   %s\n' "$v" ;;
      main) if [[ "$v" =~ ^[^${T}]+${T}[0123456789]+$ ]]; then
          id="${v%%$'\t'*}"; v="${v#*$'\t'}"
          printf '   main %s · %d open watch%s\n' "$id" "$v" "$([[ $v -eq 1 ]] || echo es)"
        else why="a main record of the wrong shape"; fi ;;
      entry) if [[ "$v" == *$'\t'*$'\t'*$'\t'* ]]; then
          id="${v%%$'\t'*}"; v="${v#*$'\t'}"; route="${v%%$'\t'*}"; v="${v#*$'\t'}"  # past OPENED (the page's)
          printf '   %s  %-16s  %s\n' "$id" "$route" "${v#*$'\t'}"
        else why="an entry record of the wrong shape"; fi ;;
      end) [[ "$v" != 0 ]] || echo "   nothing open for you" ;;
      *) why="a record of a type it does not know" ;;
    esac
    [[ -z "$why" ]] || { echo "   UNREADABLE: the board could not read its own record of this project ($why)"; rc=1; }
  done < "$1"
  # read leaves a last record with no NUL after it in r.
  [[ -z "$r" ]] || { echo "   UNREADABLE: the board could not read its own record of this project (the last record is cut short)"; rc=1; }
  return "$rc"
}

if [[ $# -eq 4 ]]; then
  # shellcheck disable=SC2034  # read by run_answer and answer (lib/board-answer.sh)
  PROJ="$2" QID="$3" TEXT="$4"
  set +e; run_answer; rc=$?; set -e; exit "$rc"
fi

if [[ -n "$AFILE" ]]; then answer_file; fi  # it exits
find_harness

n=0; projects=0; bad=0; total=0
while IFS= read -r line || [[ -n "$line" ]]; do
  n=$((n + 1))
  line="$(trim "$line")"
  [[ -z "$line" || "$line" == \#* ]] && continue
  why=""
  if [[ "$line" != /* ]]; then why="not an absolute path"
  elif [[ ! -d "$line" ]]; then why="not a directory"
  elif ! err="$(git -C "$line" rev-parse --git-dir 2>&1 >/dev/null)"; then why="not a git repository (git: ${err%%$'\n'*})"
  fi
  if [[ -n "$why" ]]; then say "REGISTRY LINE $n: $why: $line"; bad=$((bad + 1)); continue; fi
  projects=$((projects + 1))
  REC="$TMP/$n.rec"; RECS+=("$REC")
  rec head "$line"  # here, not in collect_repo: a read that stops at once still has its head
  # Not under if or ||, which would switch errexit off inside the subshell.
  set +e; ( set -e; collect_repo "$n" "$line" ); rc=$?; set -e
  # A stop is named whatever its status: collect_repo returns 3 after recording
  # why, but a bare command failing with 3 under errexit stops it the same way,
  # so 3 counts as "the reason is recorded" only when the last record is one.
  if [[ $rc -ne 0 ]]; then
    last="$(tr '\0' '\n' < "$REC" | tail -n 1)"
    [[ $rc -eq 3 && "${last%%$'\t'*}" == unreadable ]] || rec unreadable "UNREADABLE: the board stopped reading this repo (exit $rc)"
  fi
  render_text "$REC" || : > "$TMP/$n.bad"
  if [[ $rc -ne 0 ]]; then
    bad=$((bad + 1))
  else
    total=$((total + $(cat -- "$TMP/$n.count"))); [[ ! -e "$TMP/$n.bad" ]] || bad=$((bad + 1))  # an UNREADABLE feedback or weekly line
  fi
done < "$REG"

status=0
[[ $bad -eq 0 && $projects -gt 0 ]] || status=1
[[ $projects -gt 0 ]] || say "board: the registry $REG lists no project"
[[ ! -e "$TMP/fb-uncompared" ]] || say "feedback not compared: no registered repo holds the harness (guides/harness-feedback.md and scripts/harness-feedback.py on main)"
COUNTS="$(printf '%d project%s, %d open for you, %d unreadable or refused' "$projects" \
  "$([[ $projects -eq 1 ]] || echo s)" "$total" "$bad")"
if [[ -n "$OUT" ]]; then
  # -I: no PYTHON* variables, current directory or script directory on sys.path.
  if err="$(python3 -I "$HTMLR" "$OUT" "$TODAY" "$COUNTS" "$TMP/notes" "${RECS[@]}" 2>&1)"; then
    echo "board: wrote the page $OUT"
  else
    echo "board: the page was not written to $OUT: ${err##*$'\n'}" >&2; status=1
  fi
fi
LOG_DIR="$HOME/.local/state/claude-board"
if ! { mkdir -p -- "$LOG_DIR" && printf '%s projects=%d open=%d unreadable=%d exit=%d\n' \
         "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$projects" "$total" "$bad" "$status" >> "$LOG_DIR/runs.log"; }; then
  echo "board: could not append to $LOG_DIR/runs.log" >&2; status=1
fi
printf '\n%s; exit %d\n' "$COUNTS" "$status"
echo "To answer: board.sh answer PROJECT Q-NNN TEXT (PROJECT: the path above, or its last part)."
exit "$status"
