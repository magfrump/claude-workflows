#!/usr/bin/env bash
# Gather the mechanical signals for one dev cycle into a markdown digest.
#
# The dev-cycle skill (skills/dev-cycle/SKILL.md) runs the judgment steps on
# top of this digest. Everything that needs no judgment lives here, because
# steps that only prose asks for do not run (scripts/questions.sh header; Q-074).
#
# Usage: scripts/dev-cycle.sh [--since=YYYY-MM-DD] [--sample=N]
#        scripts/dev-cycle.sh --check-path PATH-OR-GLOB...
#        scripts/dev-cycle.sh --check-write PATH...
#        scripts/dev-cycle.sh --check-brief PATH...
#        scripts/dev-cycle.sh --check-branch NAME...
#        scripts/dev-cycle.sh --check-fix PATH...
#        scripts/dev-cycle.sh --check-answer Q-NNN...
#        scripts/dev-cycle.sh --check-level BRIEF...|all
#        scripts/dev-cycle.sh --git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)
#
#   --since   start of the cycle window: commits whose committer date, in the
#             committer's own time zone (git's %cs), is on or after this date.
#             Default: the date in the newest cycle-YYYY-MM-DD.md in docs/working/cycles
#             that is a plain file, a real date and not future-dated (only its name is read), else
#             14 days ago. The digest says which.
#   --sample  how many merges to sample for the spot-check (default 2).
#   --check-path  instead of a digest, apply the dev-cycle skill's rule for paths
#             taken from repo text: "ok <path>" for each file that may be read (a
#             tracked file, or a gitignored one under docs/working/; at most 50
#             per argument), "skip <arg or match>: <reason>" otherwise.
#   --check-write  the same for one of the cycle's own bookkeeping files
#             (roadmap, questions files, idea log, watching.md, priorities.md, the listing
#             `questions.sh migrate` leaves for the roadmap, cycle records,
#             weekly digests, open briefs and briefs/closed/); the file need
#             not exist yet.
#   --check-brief  for a build brief path (docs/working/briefs/[closed/]
#             YYYY-MM-DD-<slug>.md): "ok <path> new" when the default branch has no file
#             there (not landed, or moved to closed/), else "ok <path>
#             open|done|dropped <commit>" from its first unfenced "Status:" line
#             on the default branch and the commit in its first-parent history
#             that last added or removed a "Status: " line there (a merge
#             commit, the branch's own commit after a fast-forward, or a later
#             move or quoted Status line); "skip <path>: <reason>" otherwise,
#             including a brief the reader cannot trust, naming the line and
#             the reason: a code fence never closed or not in plain column-0
#             form, a line leaving a <!-- open, a stray carriage return, a
#             NUL byte, or a byte-order mark on line 1 (an HTML line or a
#             link-reference-like line is text).
#   --check-branch  "ok <name> <commit> <n> <YYYY-MM-DD>" for a brief's branch
#             that exists (n: its commits not on the default branch; the date
#             of its tip commit), "absent <name>" for
#             one that does not, "skip <name>: <reason>" for a name outside
#             letters, digits, . _ - /, starting with -, not a valid branch name
#             (HEAD, refs/...) or the default branch, or a branch whose count
#             or date cannot be read (a broken config). The commit is
#             refs/heads/<name>'s own, never a same-named tag's.
#   --check-fix  "ok <path>" for a file an in-cycle fix may edit: a tracked .md
#             file under docs/ (not the cycle's own files, working/,
#             human-author/, reviews/, decisions/, dev-cycle.md, constraints.md,
#             failure-patterns.md, a dot-directory
#             or dotfile, an instruction or prompt file, or a file one
#             names after an @, read broadly; compared ignoring case) or README.md; "skip <path>: <reason>"
#             otherwise, and for every path when the import walk fails (the
#             lib's walk rules: plain @path imports in this checkout's
#             instruction and prompt files).
#   --check-answer  "<option> Q-NNN" for a keep-or-drop-or-done question, read
#             from docs/working/questions.md or its archive on the default
#             branch's commit (an answer only in the working tree is not seen:
#             it reads what main's copy says until it lands there): keep, drop, done,
#             open (not marked ANSWERED yet) or unrecognized (answered, but no
#             answer line was found, or the first one's text does not start
#             with one of the options; or, with " from PATH:LINE" after it, a
#             prose line in an answers file, below); "skip Q-NNN:
#             <reason>" when it cannot be read (not a question ID, no such
#             entry, a heading twice in one file or in both files, a code fence never closed or not in plain column-0
#             form, a line leaving a <!-- open, a stray carriage return, a
#             NUL byte, a byte-order mark on line 1, a question heading
#             inside a fence, a questions file that is not a regular file
#             under plain directories on the default branch, or a default
#             branch whose tree or file could not be read) or two answers to
#             it disagree. The owner's
#             answers files on that commit count too (docs/human-author/answers-NAME,
#             mode 100644, its newest first-parent add dated on or after the
#             entry's Opened: date): "<option> Q-NNN from PATH:LINE" when only a
#             file answers an open entry (<option> unrecognized when that line
#             is prose: the owner answered, not as an option), and a skip naming
#             both sides when two answers disagree (a recorded keep, drop or
#             done wins over a prose file line, unless the line is a bare
#             "Q-NNN:" whose next line starts with another option; a recorded
#             prose answer wins over any prose line) or such a file cannot be
#             read; also a skip, for an open entry, when it has no Opened: date
#             that is a real day and a file names it, or when its line is in a file added before
#             Opened: but changed since (an answered entry compares that line).
#             A range line there, "Q-A..B: [N]" (or "Q-A..Q-B: [N]"), is that
#             line for each entry numbered A to B, read only within limits
#             (one plain option and no text after or under it, B not below A,
#             at most 20 entries, and only for an entry on main when that line
#             last changed); a range line outside them, and a line that only looks
#             like a range, is a skip naming it for an open entry
#             (check_answer's rows 23 to 25 say when). A range line
#             refused for its text, order, width or date can be a skip for an
#             answered entry too, when it starts with an option other than the
#             recorded keep, drop or done, and so can a plain one when a questions
#             file at the commit that last changed it cannot be read (row 26).
#             The lib's check_answer comment lists every case.
#   --check-level  where the owner's priority list, docs/working/priorities.md
#             on the default branch's commit, holds a brief, or the whole list
#             (all): "go BRIEF N" (level 1, in the owner's order), "no BRIEF
#             LEVEL", "unlisted BRIEF", "none BRIEF" (no list) or "skip BRIEF:
#             WHY"; the lib's check_level comment says more, and gives all's lines.
#   --git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) when --check-answer's reading of Q-NNN is
#             "keep Q-NNN" and the entry's heading is "Q-NNN · git-exec-state-" and the current hash's first 16 digits (section 7c prints it).
#             One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to
#             --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY".
#   --check-brief, --check-branch, --check-answer, --check-level and --git-exec-baseline need a default branch
#   found by name (origin/HEAD, main or master): they read its commit.
#
# Every revisit trigger is printed every run (an output line over 4096 bytes is cut);
# nothing carries forward. A record whose trigger names lib/runtime-log.sh's
# fixed log (decision 039's) is followed by "Runtime evidence": its FAIL lines
# by class and by name and address, or a bold "NOT read" line (one at the top
# of section 2 when the lib is missing, a symlink or unparseable); the lib's
# header says more. Section 6b lists each first-parent commit in the window
# that changes skills/, workflows/, scripts/ or hooks/ and is not a
# build-loop merge (no Build-loop-gate: line), with the code-review rubric it
# carried and that rubric's open rows (lib/landings.sh; advisory, no verdict).
# Acts on $PWD's git repo (like questions.sh), so the installed copy serves any
# project. Its git reads are hardened (the lib's git_harden): they read no user
# or system git config (a repository owned by another user that needs a global
# safe.directory reads as "Not inside a git repository") and no transport (a
# partial clone's missing object fails). Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot).
# Exit: 0 digest printed (or, for the check modes, every argument answered: a
# skip is an answer, not an error; --git-exec-baseline's refusals too); 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN), a GIT_CONFIG_COUNT that is not
# plain decimal, not a git repo, no perl or lib/dev-cycle-read.sh, or no
# default branch (for the digest, --check-brief, --check-branch, --check-answer, --check-level and --git-exec-baseline); a failed step exits non-zero mid-digest. Printed repo text is data.

set -euo pipefail

command -v perl >/dev/null || { echo "dev-cycle.sh needs perl (to scrub its output)" >&2; exit 1; }
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"  # before the cd: relative paths work
# The reader, kept in a lib so scripts/build-loop.sh can share it,
# from this script's own directory: the scrub, the file and path rules,
# FENCE_AWK, the brief, branch and answer checks, the instruction-file import
# walk, and the default branch.
READ_LIB="$SCRIPT_DIR/lib/dev-cycle-read.sh"
[[ -f "$READ_LIB" ]] || { echo "dev-cycle.sh needs $READ_LIB" >&2; exit 1; }
# shellcheck source=lib/dev-cycle-read.sh
source "$READ_LIB"
scrub_reexec "${BASH_SOURCE[0]}" "$@"

SINCE=""
SAMPLE=2
CHECK=""; CHECK_ARGS=()
need() { [[ -n "$2" ]] || { echo "$1 needs a value" >&2; exit 1; }; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --since) need --since "${2:-}"; SINCE="$2"; shift 2 ;;
    --since=*) SINCE="${1#--since=}"; need --since "$SINCE"; shift ;;
    --sample) need --sample "${2:-}"; SAMPLE="$2"; shift 2 ;;
    --sample=*) SAMPLE="${1#--sample=}"; need --sample "$SAMPLE"; shift ;;
    --check-path|--check-write|--check-brief|--check-branch|--check-fix|--check-answer|--check-level)
      CHECK="$1"; shift; CHECK_ARGS=("$@")
      [[ ${#CHECK_ARGS[@]} -gt 0 ]] || { echo "$CHECK needs at least one argument" >&2; exit 1; }
      break ;;
    # The header: from line 2 to the first non-empty line not starting with # (no fixed range to go stale).
    -h|--help) sed -n '2,/^[^#]/{/^#/p}' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done
[[ "$SAMPLE" =~ ^[0-9]+$ ]] || { echo "--sample must be a non-negative integer" >&2; exit 1; }

# Every git call from here on, the lib's and questions.sh's included, runs
# hardened, as build-loop.sh's do (the lib's git_harden: no hook, fsmonitor,
# replace ref, user or system config, or transport, and message text in UTF-8
# whatever the repo's log output encoding): D6 runs the digest as gate code.
# File names are literal, not pathspecs.
git_harden
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Not inside a git repository" >&2; exit 1; }
cd "$ROOT"
# shellcheck disable=SC2034  # read by the lib's file rules and import walk
ROOT_REAL="$(pwd -P)"
skipdir() { skipped "$1" dir; }
skipnote() { echo "$1 is not read: $SKIP_AT is not a plain file or directory (section 8)."; }
# DEV_CYCLE_TODAY exists only so tests can pin the date.
TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"

# Every grep here runs in the C locale (set through env, which bash does not
# apply to its own locale), so a name that is not UTF-8 still passes, to be
# skipped by the form check.
exact() {  # $1 the argument: a plain path keeps only itself (not a directory's contents)
  if [[ "$1" == *[*?]* ]]; then cat; else env LC_ALL=C grep -zxF -- "$1" || true; fi
}
matches() {  # $1 pathspec, $2 the argument; NUL-separated tracked files, then ignored ones under docs/working/
  local fixed="${2%%[*?]*}"
  GIT_LITERAL_PATHSPECS=0 git ls-files -z -- "$1" | exact "$2"
  # Ignored files count only under docs/working/; skip the query when the
  # argument's fixed prefix cannot lead there (it lists every ignored match).
  if [[ "$fixed" == docs/working/* || docs/working/ == "$fixed"* ]]; then
    GIT_LITERAL_PATHSPECS=0 git ls-files -z --others --ignored --exclude-standard -- "$1" \
      | { env LC_ALL=C grep -z '^docs/working/' || true; } | exact "$2"
  fi
}
check_path() {
  local a="$1" spec m n=0 max=50
  if ! pathform "$a" glob; then echo "skip ${a//$'\n'/ }: not an allowed path form"; return; fi
  if [[ "$a" == *[*?]* ]]; then spec=":(glob)$a"; else spec=":(literal)$a"; fi
  while IFS= read -r -d '' m; do
    [[ "$a" == *[*?]* || "$m" == "$a" ]] || continue  # a plain path names one file, not a directory
    n=$((n + 1))
    if [[ $n -gt $max ]]; then echo "skip $a: matches more than $max files; the rest are not listed (narrow the glob)"; break; fi
    if ! pathform "$m"; then echo "skip ${m//$'\n'/ }: not an allowed path form"
    elif ! inrepo "$m"; then echo "skip $m: reached through a symlink, or not a regular file"
    else echo "ok $m"; fi
  done < <(matches "$spec" "$a")
  if [[ $n -gt 0 ]]; then return; fi
  if [[ "$a" != *[*?]* ]] && dirok "$a"; then echo "skip $a: a directory, not a file"
  else echo "skip $a: no tracked file (or ignored file under docs/working/) matches"; fi
}
check_write() {
  local a="$1"
  if ! pathform "$a"; then echo "skip ${a//$'\n'/ }: not an allowed path form"
  elif ! writable "$a"; then echo "skip $a: not one of the dev cycle's own files"
  elif [[ -n "$(blocker "$a" file)" ]]; then echo "skip $a: reached through a symlink, or not a regular file"
  else echo "ok $a"; fi
}
# An in-cycle fix edits documentation only; the header's --check-fix paragraph
# is the rule, and the skip messages below repeat it. constraints.md is the
# user's (plan D2); docs/failure-patterns.md (and its old path under docs/thoughts/)
# is a record the gate reads; the rest of docs/thoughts/ stays fixable. Anything else is filed. The denials it shares with the
# self-merge floor and --cycle-diff are the lib's truthrule.
check_fix() {
  local a="$1" lp
  if [[ "$a" == *[*?]* ]]; then echo "skip ${a//$'\n'/ }: --check-fix takes one file, not a glob"; return; fi
  if ! pathform "$a"; then echo "skip ${a//$'\n'/ }: not an allowed path form"; return; fi
  # Compared lower-cased: on a case-insensitive filesystem docs/Working/ is docs/working/.
  if ! lp="$(lower "$a")"; then echo "skip $a: the path could not be lower-cased; file it instead"; return; fi
  if truthrule "$lp" && [[ "$TRUTH_WHY" == cycle ]]; then echo "skip $a: one of the cycle's own files (the cycle writes it with no pre-write check; step 9's --cycle-diff bounds what lands)"
  elif [[ -n "$TRUTH_WHY" || ! "$lp" =~ ^docs/.*\.md$|^readme\.md$ || "$lp" =~ ^docs/(working|reviews)/ ]]; then
    echo "skip $a: in-cycle fixes edit only tracked .md documentation under docs/ (not working/, human-author/, reviews/, decisions/, dev-cycle.md, constraints.md, failure-patterns.md, dot-directories or dotfiles, or instruction files) and README.md; file it instead"
  elif truthwalk tree "$lp"; then
    if [[ "$TRUTH_WHY" == walk ]]; then echo "skip $a: the instruction-file import walk failed, so an import of it cannot be ruled out${TRUTH_WHERE:+: $TRUTH_WHERE}; file it instead"
    else echo "skip $a: an instruction file names it after an @ (directly or through another import), so it may be read as instructions; file it instead"; fi
  else check_path "$a"; fi
}
resolve_main || [[ -n "$CHECK" ]] || { echo "Could not resolve a default branch (tried origin/HEAD, main, master, the current branch)" >&2; exit 1; }
# The check modes run here. --check-brief, --check-branch, --check-answer,
# --check-level and --git-exec-baseline read the default branch's commit, so they need one found by name
# (origin/HEAD, main or master), not the current branch; the other modes do
# not use it.
if [[ "$CHECK" == --check-brief || "$CHECK" == --check-branch || "$CHECK" == --check-answer || "$CHECK" == --check-level || "$CHECK" == --git-exec-baseline ]] && ! main_by_name; then
  echo "$CHECK needs a default branch (origin/HEAD, main or master); found none" >&2; exit 1
fi
GES_LIB="$SCRIPT_DIR/lib/git-exec-state.sh"  # section 7c and --git-exec-baseline; checked before use, as lib/migrations.sh
# shellcheck source=lib/git-exec-state.sh
ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n -- "$GES_LIB" 2>/dev/null && source "$GES_LIB"; }
if [[ "$CHECK" == --git-exec-baseline ]]; then
  ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"; exit 0; }
  ges_run ges_baseline "${CHECK_ARGS[0]}"; exit
fi
if [[ -n "$CHECK" ]]; then
  for a in "${CHECK_ARGS[@]}"; do
    case "$CHECK" in
      --check-path) check_path "$a" ;;
      --check-write) check_write "$a" ;;
      --check-brief) check_brief "$a" ;;
      --check-branch) check_branch "$a" ;;
      --check-fix) check_fix "$a" ;;
      --check-answer) check_answer "$a" ;;
      --check-level) check_level "$a" ;;
    esac
  done
  exit 0
fi

last_record=""; skipped_record=""
if dirok docs/working/cycles; then
  for f in docs/working/cycles/cycle-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md; do
    d="${f##*/cycle-}"; d="${d%.md}"
    if ! rawfile "$f"; then
      # Keep the newest skipped date (not future-dated) to warn when it is newer
      # than the record the window starts from.
      skipped "$f" && [[ "$SKIP_AT" == "$f" && "$d" > "$skipped_record" && ! "$d" > "$TODAY" ]] \
        && realday "$d" && skipped_record="$d"
      continue
    fi
    realday "$d" || continue  # a name that is not a real date
    [[ "$d" > "$last_record" && ! "$d" > "$TODAY" ]] && last_record="$d"  # ignore future-dated
  done
else
  skipdir docs/working/cycles || true
fi
records_skipped=${#SKIPPED[@]}
if [[ -n "$SINCE" ]]; then
  source_note="--since"
elif [[ -n "$last_record" ]]; then
  SINCE="$last_record"; source_note="the last cycle record, docs/working/cycles/cycle-$last_record.md"
  if [[ "$skipped_record" > "$last_record" ]]; then
    source_note+="; a newer record, docs/working/cycles/cycle-$skipped_record.md, was skipped as not a plain file (section 8), so this window may start too early"
  fi
else
  SINCE="$(date -u -d "$TODAY - 14 days" +%F)"  # UTC: a skipped local midnight is no time
  if [[ $records_skipped -gt 0 ]]; then
    source_note="no readable cycle record (records, or a directory above them, were skipped as not a plain file or directory: section 8), so the default of 14 days"
  else
    source_note="no cycle record found, so the default of 14 days (the previous cycle, if any, did not write its record)"
  fi
fi
if ! realday "$SINCE"; then echo "--since must be a real YYYY-MM-DD date" >&2; exit 1; fi

echo "# Dev-cycle digest — $TODAY"
echo
echo "Window: since $SINCE (from $source_note). Merges, commits and section 7's changed files: those on \`$MAIN\` at ${MAIN_SHA:0:7} whose committer date (in the committer's time zone) is on or after $SINCE, filtered after a full walk. Triggers: all of them, from the working tree. Questions, roadmap, idea log: the working tree."

echo
echo "## 1. Activity"
# Walk all of history and filter by committer date afterwards: `--since` stops
# at the first old-dated commit, so one such commit hid every merge behind it.
# %cs is the committer date as YYYY-MM-DD, which compares as a string.
merges_full="$(git log "$MAIN_SHA" --first-parent --merges --format='%cs %H %h %ad %s' --date=short | awk -v s="$SINCE" '$1 >= s')"
merges="$(printf '%s' "$merges_full" | cut -d' ' -f3-)"
n_merges="$(printf '%s' "$merges" | grep -c . || true)"
commits="$(git log "$MAIN_SHA" --format=%cs | awk -v s="$SINCE" '$1 >= s' | wc -l)"
echo
echo "$n_merges merge(s) on \`$MAIN\`'s first-parent line; $commits commit(s) reachable from it, merged branches included."
[[ -n "$merges" ]] && { echo; echo '```'; printf '%s\n' "$merges" | sed -n '1,30p'; [[ "$n_merges" -gt 30 ]] && echo "… $((n_merges - 30)) more"; echo '```'; }

printf '\n%s\n\n' "## 2. Revisit triggers"
# lib/runtime-log.sh, beside the reader lib: runtime evidence for a trigger
# that names its fixed log (decision 039). Without it, say so once, here.
# Dispatch keys on rt_loaded, never on RT_LOG alone: the caller's
# environment may carry an RT_LOG of its own.
rl="$SCRIPT_DIR/lib/runtime-log.sh"; rt_loaded=0; unset RT_LOG RT_PINS
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"; rt_loaded=1
else
  echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: decide any trigger naming a runtime log \"cannot tell\"."; echo
fi
echo "Every trigger, in full: each decision record's \`## Revisit triggers\` section and each decision-log row that mentions revisiting, numbered or date-first (a trigger written elsewhere in a record, or in a docs/working/ design doc such as dd-*.md, is not found; an output line over 4096 bytes is cut: read the record itself then). Decide each: fired / not fired / cannot tell, with the evidence. A fired trigger becomes roadmap agent work, or a questions.md entry when it reopens a choice. The last cycle record's verdicts are context, not answers."
found=0
trig() { awk '/^## Revisit triggers/ { on = 1; next } on && /^## / { exit } on && NF { print }'; }
n_before_triggers=${#SKIPPED[@]}
decisions_glob=()
if dirok docs/decisions; then decisions_glob=(docs/decisions/[0-9][0-9][0-9]-*.md); else skipdir docs/decisions || true; fi
# Each record's last commit date, from one path-limited walk (newest first, so
# the first date seen per path wins) instead of one `git log` per record, which
# cost records x history. Merges list the files their result changed against
# every parent (combined), as a per-file `git log` counts them. A name git still
# quotes (a quote, backslash or control character) misses the map and, if it
# is in HEAD, falls back to its own lookup. Around merges the date can differ from per-file
# `git log -1`, in either direction: one walk over the whole directory does not
# simplify history per file, so a change a merge discarded, or the same change
# made on both sides, can decide the date. It is always a real commit on this
# branch that touched the record; it is shown as evidence only.
declare -A last_date=()
if [[ ${#decisions_glob[@]} -gt 0 ]]; then
  while IFS=$'\t' read -r path day; do last_date["$path"]="$day"; done < <(
    git -c core.quotePath=false log --diff-merges=combined --format='@%cd' --date=short --name-only -- docs/decisions \
      | awk '/^@/ { d = substr($0, 2); next } NF && !seen[$0]++ { print $0 "\t" d }')
fi
for f in "${decisions_glob[@]}"; do
  rawfile "$f" || { skipped "$f" || true; continue; }
  grep -q '^## Revisit triggers' "$f" || continue
  found=1
  echo
  d="${last_date[$f]-}"
  # Fall back only for a record present in HEAD's tree (one object lookup, no
  # history walk): a record the map missed (a name git quotes) that is absent
  # from HEAD prints "never, uncommitted" without a full walk to prove it (~1 s
  # per record on a 220k-commit repo), even if it was committed once and later
  # removed. A plain-named record keeps the map's date, removal included.
  if [[ -z "${last_date[$f]+set}" ]] && git cat-file -e "HEAD:$f" 2>/dev/null; then
    d="$(git log -1 --format=%cd --date=short -- "$f")"
  fi
  # A newline in a file name would otherwise print a line of its own.
  echo "### ${f//$'\n'/ } (last committed on this branch: ${d:-never, uncommitted})"
  t="$(trig < "$f")"
  [[ -z "$t" ]] || printf '%s\n' "$t" | sed 's/^/> /'
  # A trigger naming the lib's fixed log gets its evidence (read-only).
  [[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section
done
if inrepo docs/decisions/log.md; then
  # Two log layouts are read. Numbered (this repo's): | N | date | ... |, named
  # "log row N (date)". Date-first (no number column): | YYYY-MM-DD | ... |,
  # named "log row L<line in log.md> (date)". An L-number is a handle for this
  # cycle only: it moves when lines above the row change. Other table rows (a
  # header, an explanatory table) are not decisions, except that a row in a
  # table that has data rows, mentioning revisiting with a first cell in
  # neither shape (`| **2** |`, `| 2026/01/03 |`), prints as "log row L<line>
  # (first cell not parsed)" rather than being dropped. awk emits one
  # US-separated record per printed row, then "S" with the count of data rows
  # and of other body rows (separators and header rows, the row just above a
  # separator, excluded). US (\037) rather than a tab: `read` would collapse an
  # empty tab field. A CR is stripped first, so CRLF logs parse alike.
  log_data=0 log_other=0
  while IFS=$'\037' read -r kind n d row; do
    if [[ "$kind" == S ]]; then log_data="$n" log_other="$d"; continue; fi
    found=1
    # The whole clause to the cell's end; prefer a capitalised "Revisit" (the
    # trigger sentence) over an earlier "revisit-trigger verdicts" mention.
    # LC_ALL=C: an invalid UTF-8 byte must not end the match early.
    text="$(env LC_ALL=C grep -oE 'Revisit[^|]*' <<< "$row" | head -1 || true)"
    [[ -n "$text" ]] || text="$(env LC_ALL=C grep -oiE 'revisit[^|]*' <<< "$row" | head -1 || true)"
    echo "- log row $n ($d): > $text"
  done < <(LC_ALL=C awk -F'|' '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    { sub(/\r$/, "") }
    !/^\|/ { prev_other = 0; intable = 0; next }
    !intable { intable = 1; tbl++ }
    /^\|[|: \t-]*-[|: \t-]*$/ {
      if (prev_other) { other--; if (nu && uline[nu] == NR - 1) nu-- }
      prev_other = 0; next
    }
    {
      c1 = trim($2); prev_other = 0
      if (c1 ~ /^[0-9]+$/) { label = c1; d = $3; gsub(/[ \t]/, "", d) }
      else if (c1 ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) { label = "L" NR; d = c1 }
      else {
        other++; prev_other = 1
        if (tolower($0) ~ /revisit/) { nu++; uline[nu] = NR; utbl[nu] = tbl; urow[nu] = $0 }
        next
      }
      data++; tdata[tbl]++
      if (tolower($0) ~ /revisit/) print "R\037" label "\037" d "\037" $0
    }
    END {
      for (i = 1; i <= nu; i++)
        if (tdata[utbl[i]]) print "U\037L" uline[i] "\037first cell not parsed\037" urow[i]
      print "S\037" data + 0 "\037" other + 0
    }' docs/decisions/log.md)
  # Never a silent zero: table rows that parse as neither layout mean the log
  # was not read, not that it holds no triggers.
  if [[ "$log_data" -eq 0 && "$log_other" -gt 0 ]]; then
    found=1
    echo
    echo "**Decision log revisit triggers were NOT checked** — its rows are in neither recognized layout (first cell a row number, or a YYYY-MM-DD date). Read docs/decisions/log.md by hand."
  fi
else
  skipped docs/decisions/log.md || true
fi
# Name every decision input skipped here, even when other triggers printed: a
# reader of this section alone must see that some were not read.
if [[ ${#SKIPPED[@]} -gt $n_before_triggers ]]; then
  echo
  printf '%s\n' "${SKIPPED[@]:$n_before_triggers}" | sort -u | while IFS= read -r p; do
    echo "Not read: $p is not a plain file or directory (section 8); its triggers are missing above."
  done
fi
if [[ $found -eq 0 ]]; then
  if [[ ${#SKIPPED[@]} -gt $n_before_triggers ]]; then echo "No revisit triggers in the decision inputs that were read; the skipped ones above were not read."
  else echo "No revisit triggers recorded."; fi
fi

printf '\n%s\n\n' "## 3. Watched questions (trigger and deferred routes)"
open_ok=0; open_q=""
QS="$SCRIPT_DIR/questions.sh"
[[ -f "$QS" ]] || QS="$HOME/.claude/scripts/questions.sh"
QA=docs/working/questions-archive.md
QW=docs/working/watching.md
# questions.sh checks that the archive exists, and reads watching.md, with
# tests that follow a symlink, which would answer "does this host path
# exist?" (or read it), so both pass the same check first. They are checked
# once, up front, so a non-plain one is listed in section 8 whatever branch
# below runs. Watches live in watching.md (decision 040); `open` lists its
# open ones with the live file's, where legacy watches stay until `migrate`.
qa_at=""; skipped "$QA" && qa_at="$SKIP_AT"
qw_at=""; skipped "$QW" && qw_at="$SKIP_AT"
nc="**Watched questions were NOT checked** —"
if skipped docs/working/questions.md; then
  echo "$nc $(skipnote docs/working/questions.md)"
elif ! inrepo docs/working/questions.md && [[ -n "$qw_at" || -f "$QW" ]]; then
  # `questions.sh open` refuses a missing live file, so watching.md's watches
  # go unread: section 5 must not report the items they hold as unheld. (With
  # qw_at empty, -f follows no symlink: blocker found none on the path.)
  if [[ -n "$qw_at" ]]; then SKIP_AT="$qw_at"; echo "$nc $(skipnote "$QW") docs/working/questions.md does not exist either."
  else echo "$nc $QW exists but docs/working/questions.md does not, so no watch was read (\`questions.sh init\` creates the missing file)."; fi
elif ! inrepo docs/working/questions.md; then
  echo "No docs/working/questions.md in this repo."
  open_ok=1   # no questions file and no watching.md: section 5 lists every item as unheld
elif [[ ! -f "$QS" ]]; then
  echo "$nc questions.sh was not found (next to this script or in ~/.claude/scripts)."
elif [[ -n "$qa_at" ]]; then
  SKIP_AT="$qa_at"; echo "$nc $(skipnote "$QA")"
elif [[ -n "$qw_at" ]]; then
  SKIP_AT="$qw_at"; echo "$nc $(skipnote "$QW")"
else
  qs_err="$(mktemp)"; trap 'rm -f "$qs_err"' EXIT
  [[ -f "$QW" ]] || echo "No $QW in this repo: watches are read from docs/working/questions.md only (\`questions.sh init\` creates it)."
  # The three paths pinned to the ones checked above, whatever the caller
  # exported. The second call names a watching file that does not exist (it
  # reads as empty; /dev/null would be refused as not a regular file), so it
  # lists the live file alone: its watches are legacy.
  qopen() { QUESTIONS_LIVE="$ROOT/docs/working/questions.md" QUESTIONS_ARCHIVE="$ROOT/$QA" QUESTIONS_WATCHING="$1" bash "$QS" open; }
  if open_q="$(qopen "$ROOT/$QW" 2>"$qs_err")" && open_l="$(qopen "$qs_err.none" 2>>"$qs_err")"; then
    open_ok=1   # section 5 reads open_q too
    # `open` prints "ID  ROUTE  slug", ROUTE padded to 16 (the longest
    # route); it is read by position, since a route can hold a space ("you:
    # judgment") or be empty (a malformed entry) and a slug can hold
    # "trigger". Every line whose route is not an owner's or `agent` is
    # listed: a route that is no watch's is a malformed entry, which must
    # not drop out of the list (questions.sh check names it).
    watched="$(printf '%s\n' "$open_q" | awk '{ r = substr($0, index($0, "  ") + 2, 16); sub(/ +$/, "", r) }
      r !~ /^(you: (judgment|walkthrough|terminal|fyi)|agent)$/ { print (r == "trigger" || r == "deferred" ? "w" : "m") $0 }')"
    legacy=" $(printf '%s\n' "$open_l" | awk '{ printf "%s ", $1 }')"
    if [[ -n "$watched" ]]; then
      while IFS= read -r line; do
        k="${line:0:1}"; line="${line:1}"
        if [[ "$k" == m ]]; then echo "- $line (malformed route: \`questions.sh check\` names it)"
        elif [[ "$legacy" == *" ${line%%  *} "* ]]; then echo "- $line (legacy, in questions.md: step 1b's \`questions.sh migrate\` moves it)"
        else echo "- $line"; fi
      done <<< "$watched"
    else
      echo "None open."
    fi
    echo
    routes="$(printf '%s\n' "$open_q" | awk -F'  +' 'NF >= 2 { print $2 }' | sort | uniq -c | awk '{ c = $1; $1 = ""; printf "%s%s=%s", sep, substr($0, 2), c; sep = ", " }')"
    echo "Open by route: ${routes:-none}"
  else
    echo "$nc questions.sh open failed. Its error:"
    echo
    echo '```'; cat "$qs_err"; echo '```'
  fi
fi

printf '\n%s\n\n' "## 4. Spot-check sample"
if [[ -n "$merges" && "$SAMPLE" -gt 0 ]]; then
  # Seeded by a hash of the date: same day, same merges; different days usually
  # differ. (The raw date seeded almost nothing: dates share their first bytes.)
  seed="$(printf '%s' "$TODAY" | sha256sum | cut -c1-64)"
  printf '%s\n' "$merges" | shuf -n "$SAMPLE" --random-source=<(yes "$seed") | sed 's/^/- /'
else
  if [[ -z "$merges" ]]; then echo "No merges in the window to sample."; else echo "Sample size 0: no spot-check requested."; fi
fi

printf '\n%s\n\n' "## 5. Roadmap"
if inrepo docs/roadmap.md; then
  d="$(git log -1 --format=%cd --date=short -- docs/roadmap.md)"
  echo "docs/roadmap.md last committed on this branch: ${d:-never, uncommitted}. Its Next section:"
  echo
  awk '{ sub(/\r$/, ""); t = tolower($0) } t == "## next" || index(t, "## next ") == 1 || index(t, "## next(") == 1 { on = 1; next } on && /^## / { exit } on && NF { print "> " $0 }' docs/roadmap.md
  # Each column-0 item of Now and Next, with the open entries and watches it
  # names (section 3's open_q), so step 6 sees every item nothing open holds.
  # An item names old answered IDs in its history, so only an open one counts:
  # `questions.sh open` lists every live-file entry whatever its status, so an
  # entry marked ANSWERED but not archived yet (step 1 archives after this
  # digest runs) is left out here too. An item is its column-0 line and the
  # indented lines under it; a column-0 line that is no item (prose, a ###
  # heading) ends it. Only the first Now, Next and Ideas heading count, as
  # in section 7. Each line prints the verdict before the item's title, the
  # title quoted, so a title cannot stand where step 6 reads the verdict.
  # One record per item: SECTION, N, TITLE (its first bold span, else its
  # first 80 bytes, cut back to a character boundary; one trailing
  # period dropped), KIND, PARKED (both Ideas only), IDS, joined by \x1f,
  # which the awk first turns to a space wherever the roadmap holds one (a tab
  # is IFS whitespace: an empty field would collapse and shift the rest).
  echo
  if [[ "$open_ok" != 1 ]]; then
    echo "**Now and Next items were NOT checked against open entries and watches** — section 3 did not read the questions files (see it above). Step 6 reports this; it never reads as every item held. Ideas carrying reported friction were not listed either."
  else
    # IDs whose live-file Status is exactly ANSWERED, read as questions.sh's
    # parse_entries reads a well-formed entry (all three fields present,
    # which `check` requires): the Status field of the last
    # **Needs:** line under a "### Q-NNN " heading, the fields split on " · ",
    # compared whole, as `archive` compares it. Section 3's list still
    # carries these entries.
    answered=" "
    if [[ -f docs/working/questions.md ]]; then
      answered=" $(awk 'function fl() { if (id != "" && st == "ANSWERED") printf "%s ", id; id = ""; st = "" }
        /^### Q-[0-9]+ / { fl(); id = $2; next }
        /^\*\*Needs:\*\*/ && id != "" { l = $0; gsub(/\*\*/, "", l); n = split(l, f, " · ")
          for (i = 1; i <= n; i++) if (f[i] ~ /^Status:/) st = substr(f[i], 9) }
        END { fl() }' docs/working/questions.md) "
    fi
    # LC_ALL=C: substr counts bytes under any awk, and the title then drops
    # a trailing incomplete sequence (a lead byte and what the cut kept of it; a
    # split character is invalid UTF-8, and grep reads the digest as binary;
    # questions.sh drops any trailing multibyte one, FP-170), keeping a whole one.
    # The first Ideas section's items are kept only when they carry reported
    # friction (KIND): a harness-feedback entry ID (F-NNN, not FP-NNN) or an
    # owner report in so many words; PARKED is 1 when the item's head (its text
    # before the first "Signal:", where the Ideas shapes put "parked" or a
    # "Dropped" lead with the answer behind it) says parked or dropped, so a
    # report of dropped events in the signal is no parking (an item with no
    # "Signal:" is read whole: the Ideas shapes always carry one).
    items="$(LC_ALL=C awk '
      function flush(   title, ids, s, id, seen, lt, kind, parked, head) {
        if (cur == "") return
        kind = ""; parked = 0
        if (cur == "Ideas") {
          lt = tolower(text)
          if (match(text, /(^|[^A-Za-z0-9])F-[0-9]+/)) kind = "feedback entry"
          if (lt ~ /owner[- ](request|report|reported|brainstorm)|owner(.|\342\200\231)s (request|report)/) kind = kind (kind == "" ? "" : ", ") "owner report"
          if (kind == "") { cur = ""; return }
          head = lt; if (index(head, "signal:")) head = substr(head, 1, index(head, "signal:") - 1)
          parked = (head ~ /(^|[^a-z])(parked|dropped)([^a-z]|$)/)
        }
        if (match(text, /\*\*[^*]+\*\*/)) title = substr(text, RSTART + 2, RLENGTH - 4)
        else { title = text; sub(/^([-*] |[0-9]+\. )/, "", title); title = substr(title, 1, 80); sub(/([\302-\337]|[\340-\357][\200-\277]?|[\360-\364][\200-\277]?[\200-\277]?)$/, "", title); sub(/ +$/, "", title) }
        sub(/\.$/, "", title)
        ids = ""; s = text
        while (match(s, /Q-[0-9]+/)) { id = substr(s, RSTART, RLENGTH); if (!(id in seen)) { seen[id] = 1; ids = ids " " id }; s = substr(s, RSTART + RLENGTH) }
        printf "%s\037%d\037%s\037%s\037%d\037%s\n", cur, num, title, kind, parked, ids
        cur = ""
      }
      { sub(/\r$/, ""); gsub(/[\t\037]/, " "); t = tolower($0) }
      /^## / { flush(); sec = ""
        if (!seen_now && (t == "## now" || index(t, "## now ") == 1 || index(t, "## now(") == 1)) { sec = "Now"; seen_now = 1 }
        else if (!seen_next && (t == "## next" || index(t, "## next ") == 1 || index(t, "## next(") == 1)) { sec = "Next"; seen_next = 1 }
        else if (!seen_ideas && (t == "## ideas" || index(t, "## ideas ") == 1 || index(t, "## ideas(") == 1)) { sec = "Ideas"; seen_ideas = 1 }
        next }
      sec != "" && /^([-*] |[0-9]+\. )/ { flush(); cur = sec; num = ++n[sec]; text = $0; next }
      cur != "" && /^[ ]/ && NF { text = text " " $0; next }
      NF { flush() }
      END { flush() }' docs/roadmap.md)"
    # One printer for both lists (Now and Next first, then the Ideas that
    # carry reported friction), each filtered from the records by section.
    s5_list() {  # $1: NowNext or Ideas
      local sec num title kind parked ids held id r pre id_list
      while IFS=$'\x1f' read -r sec num title kind parked ids; do
        [[ -n "$sec" ]] || continue
        if [[ "$1" == Ideas ]]; then [[ "$sec" == Ideas ]] || continue; else [[ "$sec" != Ideas ]] || continue; fi
        held=""
        # read -a splits without pathname expansion; each word is checked
        # again against the ID shape the awk extracts.
        read -ra id_list <<< "$ids"
        for id in "${id_list[@]}"; do
          [[ "$id" =~ ^Q-[0-9]+$ && "$answered" != *" $id "* ]] || continue
          # A here-string, not `printf | awk`: awk exits at the match, and a
          # long open list (over 64 KiB) killed printf with SIGPIPE, so under
          # pipefail the assignment failed and `set -e` ended the digest (FP-175).
          r="$(awk -v id="$id" '$1 == id { r = substr($0, index($0, "  ") + 2, 16); sub(/ +$/, "", r); print r; exit }' <<< "$open_q")"
          [[ -z "$r" ]] || held+="${held:+, }$id ($r)"
        done
        pre="- $sec $num · "; [[ "$sec" != Ideas ]] || pre+="$kind · "
        if [[ -n "$held" ]]; then echo "${pre}open: $held · \"$title\""
        elif [[ "$sec" == Ideas && "$parked" == 1 ]]; then echo "${pre}says parked or dropped · \"$title\""
        else echo "${pre}no open entry or watch names it · \"$title\""; fi
      done <<< "$items"
    }
    nn=0; ni=0
    while IFS=$'\x1f' read -r sec _; do
      if [[ "$sec" == Ideas ]]; then ni=$((ni + 1)); elif [[ -n "$sec" ]]; then nn=$((nn + 1)); fi
    done <<< "$items"
    if [[ "$nn" -eq 0 ]]; then
      echo "No items in Now or Next."
    else
      echo "Now and Next items, each with the open entries and watches it names, then its title (step 6 moves or explains every item none names):"
      echo
      s5_list NowNext
    fi
    echo
    shapes="a feedback entry F-NNN, or the words owner request, owner report, owner-reported, owner brainstorm, owner's request or owner's report"
    if [[ "$ni" -eq 0 ]]; then
      echo "No Idea carries reported friction ($shapes)."
    else
      echo "Ideas carrying reported friction ($ni; $shapes), each with what it carries, then the open entries and watches it names, then its title (step 6 moves to Now, or asks about, every one none names and that does not say parked or dropped):"
      echo
      s5_list Ideas
    fi
  fi
elif skipped docs/roadmap.md; then
  skipnote docs/roadmap.md
else
  echo "No docs/roadmap.md yet — create it this cycle from the template in the dev-cycle skill."
fi

printf '\n%s\n\n' "## 6. Merges with code but no docs"
# A merge whose diff against its first parent touches files but no doc (a path
# under docs/, a *.md file, or a file named README or README.*, all any case): step 4
# checks each one (rule: undocumented is broken). Listed up to 30.
flagged=()
while read -r _ full rest; do
  [[ -n "$full" ]] || continue
  counts="$(git diff --name-only -z "$full^1" "$full" | awk -v RS='\0' 'NF { b = tolower($0); sub(/.*\//, "", b); p = tolower($0); if (p ~ /^docs\// || p ~ /\.md$/ || b == "readme" || index(b, "readme.") == 1) d++; else c++ } END { print c + 0, d + 0 }')"
  read -r n_code n_docs <<< "$counts"
  [[ "$n_code" -gt 0 && "$n_docs" -eq 0 ]] && flagged+=("- $rest ($n_code file(s), no doc change)")
done <<< "$merges_full"
if [[ ${#flagged[@]} -eq 0 ]]; then
  echo "None in the window."
else
  printf '%s\n' "${flagged[@]:0:30}"
  [[ ${#flagged[@]} -le 30 ]] || echo "… $((${#flagged[@]} - 30)) more"
fi

printf '\n%s\n\n' "## 6b. Code landings outside the build loop"
# lib/landings.sh's landings_section, over lib/rubric-check.sh's rubric_lines,
# both beside the reader lib: step 4 files each landing it lists.
nl="**Out-of-loop landings were NOT checked** —"
for f in rubric-check landings; do
  f="$SCRIPT_DIR/lib/$f.sh"
  if [[ ! -f "$f" || -L "$f" ]]; then echo "$nl lib/${f##*/} is missing beside this script."; nl=""; break; fi
  if ! bash -n -- "$f" 2>/dev/null; then echo "$nl lib/${f##*/} does not parse."; nl=""; break; fi
  # shellcheck source=/dev/null  # lib/rubric-check.sh, then lib/landings.sh
  source "$f"
done
if [[ -n "$nl" ]]; then
  trap 'rm -f -- "${qs_err:-/nonexistent}"; [[ -z "$GATE_TMP" ]] || rm -rf -- "$GATE_TMP"' EXIT
  landings_section "$SINCE"
fi

printf '\n%s\n\n' "## 7. Inputs for steps 4b and 5"
# Every file any first-parent commit in the window touched (a merge counts its
# diff against its first parent), not a net diff: a change reverted inside the
# window still counts. "@" lines carry each commit's date. core.quotePath=false
# prints non-ASCII names as they are; git still quotes a name holding a control
# character (so each name is one line), and the patterns below accept the quote.
changed="$(git -c core.quotePath=false log "$MAIN_SHA" --first-parent --diff-merges=first-parent --name-only --format='@%cs' -- skills workflows docs/decisions \
  | awk -v s="$SINCE" '/^@/ { on = (substr($0, 2) >= s); next } on && NF' | sort -u)"
skills_changed="$(printf '%s\n' "$changed" | grep -E '^"?(skills|workflows)/' || true)"
records_changed="$(printf '%s\n' "$changed" | grep -E '^"?docs/decisions/[0-9]{3}-[^/]*\.md"?$' || true)"
echo "Step 4b (deep-audit triggers). The model version is not in git: compare it with the last cycle record's."
for kind in skills records; do
  if [[ $kind == skills ]]; then list="$skills_changed"; label="Skill or workflow files changed on \`$MAIN\` in the window"
  else list="$records_changed"; label="Decision records added or changed on \`$MAIN\` in the window (is any a major design decision?)"; fi
  n="$(printf '%s' "$list" | grep -c . || true)"
  echo "- $label: $n"
  [[ -z "$list" ]] || printf '%s\n' "$list" | sed -n '1,20s/^/    - /p'
  [[ "$n" -le 20 ]] || echo "    - … $((n - 20)) more"
done
echo
echo "Step 5 (brainstorm triggers; the thresholds are the skill's; seeds and Now are new since the commit that added the last brainstorm heading):"
if inrepo docs/roadmap.md; then
  for sec in Now "In flight" Next; do
    n="$(awk -v h="## $sec" '{ sub(/\r$/, ""); t = tolower($0); g = tolower(h) } t == g || index(t, g " ") == 1 || index(t, g "(") == 1 { on = 1; next } on && /^## / { exit } on && /^([-*] |[0-9]+\. )/ { c++ } END { print c + 0 }' docs/roadmap.md)"
    echo "- Roadmap $sec: $n item(s)"
  done
elif skipped docs/roadmap.md; then
  echo "- $(skipnote docs/roadmap.md)"
else
  echo "- Roadmap: none yet (nothing to brief)"
fi
LOG=docs/working/idea-log.md
if inrepo "$LOG"; then
  # The skill's step 5 appends "## Brainstorm YYYY-MM-DD"; seeding appends
  # "- <idea> (signal: …)" lines, and only lines of that shape count. A brainstorm
  # may write its own ideas in that shape below its heading, so a seed counts only
  # when its text is not in the log as committed by the commit that added the last
  # heading (blame, checked: that commit raises the heading's count over its
  # parent's), whatever the line order after merges. Now is compared with its text
  # at that commit (the iteration lands the roadmap with it). No such commit (an
  # uncommitted heading, a shallow clone): count from the heading, and Now is
  # "cannot tell", read as changed.
  last_bs="$(grep -oE '^## Brainstorm [0-9]{4}-[0-9]{2}-[0-9]{2}' "$LOG" | tail -1 | cut -d' ' -f3 || true)"
  bs_n="$(grep -nE '^## Brainstorm [0-9]{4}-[0-9]{2}-[0-9]{2}' "$LOG" | tail -1 | cut -d: -f1 || true)"
  bs_c="" bs_how="no brainstorm heading: the whole log" bs_old="" bs_from=0
  # Lines equal to $1 (CR stripped) in blob $2; a missing blob has none.
  bs_count() { { git cat-file blob "$2" 2>/dev/null || true; } | awk -v h="$1" '{ sub(/\r$/, "") } $0 == h { c++ } END { print c + 0 }'; }
  if [[ -n "$bs_n" ]]; then
    bs_from="$bs_n" bs_how="counted from the last brainstorm heading: no commit found for it"
    bs_h="$(awk -v n="$bs_n" 'NR == n { sub(/\r$/, ""); print }' "$LOG")"
    [[ "$(git rev-parse --is-shallow-repository 2>/dev/null)" == false ]] &&
      bs_c="$(git blame --root --porcelain -L "$bs_n,$bs_n" -- "$LOG" 2>/dev/null | awk 'NR == 1 { print $1 }' || true)"
    if [[ "$bs_c" =~ ^[0-9a-f]{40,64}$ && "$bs_c" =~ [1-9a-f] ]] && git cat-file -e "$bs_c:$LOG" 2>/dev/null &&
       (( $(bs_count "$bs_h" "$bs_c:$LOG") > $(bs_count "$bs_h" "$bs_c^:$LOG") )); then
      bs_old="$bs_c:$LOG" bs_from=0 bs_c="$(git rev-parse --short "$bs_c")"
      bs_how="absent from the log at $bs_c, the commit that added the last brainstorm heading"
    else
      bs_c=""
    fi
  fi
  # No {n} intervals in the awk regex: mawk, Debian's default awk, lacks them.
  # Each committed copy of a line cancels one working-tree copy (a multiset difference).
  seeded="$(awk -v from="$bs_from" '{ sub(/\r$/, "") } FILENAME == ARGV[1] { old[$0]++; next } FNR > from && /^- [^ ]/ && index(substr($0, 4), "(signal: ") && /\)[[:space:]]*$/ { if (old[$0] > 0) old[$0]--; else c++ } END { print c + 0 }' <(if [[ -n "$bs_old" ]]; then git cat-file blob "$bs_old"; fi) "$LOG")"
  if [[ -n "$last_bs" ]] && realday "$last_bs"; then
    echo "- Last brainstorm: $last_bs ($(( ($(date -u -d "$TODAY" +%s) - $(date -u -d "$last_bs" +%s)) / 86400 )) day(s) ago)"
  else
    echo "- Last brainstorm: none recorded in $LOG"
  fi
  echo "- Ideas seeded since: $seeded ($bs_how)"
  # Now's non-blank lines, CR stripped, from its first "## Now" heading (section 5's rule).
  now_of() { awk '{ sub(/\r$/, ""); t = tolower($0) } on && /^## / { on = 0; d = 1 } !d && !on && (t == "## now" || index(t, "## now ") == 1 || index(t, "## now(") == 1) { on = 1; next } on && NF { print }'; }
  bs_now="cannot tell (no commit found for the heading); read it as changed"
  if [[ -z "$bs_n" ]]; then bs_now="no brainstorm recorded"
  elif [[ -n "$bs_c" ]] && ! inrepo docs/roadmap.md; then bs_now="cannot tell (docs/roadmap.md is not read); read it as changed"
  elif [[ -n "$bs_c" ]] && ! git cat-file -e "$bs_c:docs/roadmap.md" 2>/dev/null; then bs_now="changed since $bs_c (no docs/roadmap.md there)"
  elif [[ -n "$bs_c" ]]; then
    if [[ "$(git cat-file blob "$bs_c:docs/roadmap.md" | now_of)" == "$(now_of < docs/roadmap.md)" ]]; then bs_now="unchanged since $bs_c"
    else bs_now="changed since $bs_c"; fi
  fi
  echo "- Roadmap Now since the last brainstorm: $bs_now"
elif skipped "$LOG"; then
  echo "- $(skipnote "$LOG")"
else
  echo "- No $LOG: no ideas seeded, no brainstorm recorded"
fi

printf '\n%s\n\n' "## 7b. Pending migrations"
# The registry (lib/migrations.sh, beside the reader lib) names, per convention
# change, a file and a pattern only its old shape matches; one still matching
# is a migration this repo has not run (the skill's step 1b). Only the line
# number is printed, never the line.
MIG_LIB="$SCRIPT_DIR/lib/migrations.sh"
nm="**Migrations were NOT checked** —"
if [[ ! -f "$MIG_LIB" || -L "$MIG_LIB" ]]; then
  echo "$nm lib/migrations.sh is missing beside this script (a copy older than this section)."
elif ! bash -n -- "$MIG_LIB" 2>/dev/null; then
  echo "$nm lib/migrations.sh does not parse."
else
  # shellcheck source=lib/migrations.sh
  source "$MIG_LIB"
  if [[ ${#MIG_BAD[@]} -gt 0 ]]; then
    echo "$nm its registry has malformed lines:"; printf -- '- %s\n' "${MIG_BAD[@]}"
  else
    mig_out=(); mig_n=0
    for i in "${!MIG_ID[@]}"; do
      p="${MIG_PATH[$i]}"; [[ "$p" != - ]] || continue
      mig_n=$((mig_n + 1))
      if skipped "$p"; then mig_out+=("- not checked ${MIG_ID[$i]}: $(skipnote "$p")"); continue; fi
      inrepo "$p" || continue
      rc=0; l="$(env LC_ALL=C grep -anE -m1 -- "${MIG_ERE[$i]}" "$p")" || rc=$?
      case "$rc" in
        0) mig_out+=("- pending ${MIG_ID[$i]} (${MIG_CONV[$i]}): $p line ${l%%:*}; remedy: ${MIG_REMEDY[$i]}") ;;
        1) ;;
        *) mig_out+=("- not checked ${MIG_ID[$i]}: grep could not read $p") ;;
      esac
    done
    if [[ $mig_n -eq 0 ]]; then echo "None: the registry has no migration with a file to check."
    elif [[ ${#mig_out[@]} -eq 0 ]]; then echo "None: no file holds a line in a shape a convention change replaced."
    else printf '%s\n' "${mig_out[@]}"; fi
  fi
fi

# The dev-cycle skill also reads these; they are checked here so that a
# non-plain one is listed below like every other input.
skipped docs/dev-cycle.md || true
skipdir docs/working/briefs || true
skipdir docs/working/weekly || true

printf '\n%s\n\n' "## 7c. Git exec state"
# cc-exit-scan.sh's snapshot, values hashed, against --git-exec-baseline's baseline (lib/git-exec-state.sh's header).
if ! ges_ok; then echo "**Git exec state was NOT checked** — lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi

printf '\n%s\n\n' "## 8. Skipped inputs"
if [[ ${#SKIPPED[@]} -eq 0 ]]; then
  echo "None: no input was skipped."
else
  echo "Each is a symlink, or a file or directory of the wrong kind, so it was not read; nothing below a listed directory was read or probed:"
  printf '%s\n' "${SKIPPED[@]}" | sort -u | sed 's/^/- /'
fi
