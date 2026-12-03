#!/bin/bash
# approval-reask-scan.sh: list the merge entries that asked the owner again for
# a branch they had already approved, each sorted by what an approval carry
# (D6, section 3 of docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md)
# would have done with it. Read-only (bash, git, perl for the output scrub and
# the UNION_LOGS reader).
#
# Usage: approval-reask-scan.sh [--since YYYY-MM-DD] [REPO]
#   REPO     a checkout that runs the dev cycle (default: the current
#            directory). Nothing is installed there: run this file from this
#            harness's scripts/ (its lib/ beside it), for example, inside the
#            other checkout, /path/to/claude-workflows/scripts/approval-reask-scan.sh
#            (or ~/.claude/scripts/approval-reask-scan.sh once a release has it).
#   --since  only re-asks whose later entry was Opened on or after
#            YYYY-MM-DD (also --since=YYYY-MM-DD); a later entry with no
#            Opened: date, or one not a real day, is kept and reads
#            cannot-tell. An unread heading is kept or left out by its own
#            Opened: date the same way.
#
# It reads docs/working/questions.md and questions-archive.md on REPO's default
# branch (never the working tree). A merge entry is "### Q-NNN · merge-STEM-SHA"
# or "merge-gate-STEM-SHA" (dev-cycle skill, step 7), its tip the "TIP:" line
# when that is a full id starting with SHA, else SHA itself. Taken in Q-number
# order per STEM, an entry whose previous one reads [1] (the gate's own rule,
# the lib's check_answer) is a re-ask, printed as
#   Q-EARLIER Q-LATER T1 T2 CLASS[: WHY]
# (T1, T2 full commit ids; an unresolved tip as the id looked up). A merge-
# heading it cannot read prints "Q-NNN - - - cannot-tell: ..." and ends the
# chains it could belong to. A last line counts each class. T1 is the approved
# tip, T2 the new one, M the second parent of T2's newest first-parent merge
# after T1 (it must be on today's default branch). cannot-tell comes first when
# T1 is not T2's ancestor or there is no M or single merge base; then, first
# match wins:
#   code-changed  the carry's D6 rule fails: the -U0 diff from merge-base(T, M)
#                 to T, outside docs/working/research-STEM.md, with index lines
#                 dropped and each whole hunk header reduced to @@, differs
#                 between T1 and T2; or that research doc lost lines, changed
#                 mode or gained a "Failure-pattern grep:/skip:" line.
#   union-log     every path conflicted in merge(M, T1) is in UNION_LOGS
#                 (build-loop.sh beside this file); the gate's further union
#                 checks (inserted lines only, mode 100644) are not run.
#   union-able    as union-log, with docs/failure-patterns.md among them while
#                 the list lacks it. The gate's list holds that file now, so
#                 only a test fixture reaches this class; it stays so the
#                 counts line keeps its six columns.
#   floor-path    a conflicted path the self-merge floor refuses (the lib's
#                 floor, on today's default branch and the checkout's files
#                 it lacks; a union log conflicted beside another path is
#                 refused there too).
#   would-carry   none of the above: a carry would have saved this ask.
#   cannot-tell   WHY names what was missing or unreadable, for example a
#                 heading, a tip, ancestry, a merge, a single merge base, the
#                 earlier answer, a git read, the research doc's type, the
#                 conflicted-path handoff, the floor's walk.
# Exit 0 when the scan ran; 1 on bad usage, a missing lib or perl, a
# GIT_CONFIG_COUNT that is not plain decimal, no repository, default branch,
# object store or object format, a questions file that cannot be read from the
# default branch (named; a missing one too), or a UNION_LOGS list it cannot
# read. The list is read as text from build-loop.sh beside this file, never
# run. Exactly one line of it (whole-line comments aside) names UNION_LOGS,
# and it is UNION_LOGS=(ITEM ...) on that line, each ITEM a plain path
# ([A-Za-z0-9._/-]+) or "$NAME" / "${NAME}", where NAME is likewise named on
# exactly one line, above the list, a plain NAME=path. A line names NAME when
# NAME stands in it as a whole word, or ends a word made of one leading - then
# letters (-vNAME), anywhere but in a plain read ($NAME, ${NAME}, ${NAME[@]},
# ${NAME[*]}, ${#NAME}, ${#NAME[@]}, ${#NAME[*]}): an assignment of any form,
# a declare, read, mapfile, printf -v, wait -p, for, unset, a {NAME}>
# redirection, an expansion with an operator, or a string or trailing comment
# holding it (other than as plain-read text, such as $NAME) all count. Any
# other shape exits 1 naming the file and what it could not read (and the
# line, when there is one). Not seen: a name never spelled out on one
# line (split by a backslash-newline, quotes or escapes such as NA''ME or
# $'\x4e', built from other text by eval, a nameref or any builtin handed the
# name in a variable, as in declare/read/printf -v "$x", or set in a file it
# sources); one on a line that starts with # but continues the line before
# it (after a backslash-newline or inside an open quote); or an unindented
# NAME= or UNION_LOGS= line that never runs at top level (inside an if, a
# function or a heredoc body), which is read as if it did (an indented one
# refuses): lines are read one at a time, not parsed as bash. No object, ref,
# index or config is written to REPO (git may refresh the mtime of a REPO
# object or pack that merge-tree re-creates): git runs hardened (git_harden: no
# hooks, user or system config, or transport) with no pager, diffs with no
# textconv or external diff, and diffs and merge-tree run in a temp git dir
# with no config file but the object format (the environment's config pairs
# still apply) and REPO's object store as an alternate. Method and its limits:
# docs/working/research-2026-12-02-approval-reask-scan.md.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READ_LIB="$SCRIPT_DIR/lib/dev-cycle-read.sh"
die() { echo "approval-reask-scan.sh: $1" >&2; exit 1; }
[[ -f "$READ_LIB" ]] || die "needs $READ_LIB"
command -v perl >/dev/null || die "needs perl (for the output scrub and the UNION_LOGS reader)"
# shellcheck source=lib/dev-cycle-read.sh
source "$READ_LIB"
scrub_reexec "${BASH_SOURCE[0]}" "$@"

SINCE=""; REPO=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --since) [[ -n "${2:-}" ]] || die "--since needs a date"; SINCE="$2"; shift 2 ;;
    --since=*) SINCE="${1#--since=}"; [[ -n "$SINCE" ]] || die "--since needs a date"; shift ;;
    -h|--help) sed -n '2,/^[^#]/{/^#/p}' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option: $1" ;;
    *) [[ -z "$REPO" ]] || die "one REPO only"; REPO="$1"; shift ;;
  esac
done
[[ -z "$SINCE" ]] || realday "$SINCE" || die "--since needs a real date, YYYY-MM-DD"
# The gate's union list, from build-loop.sh beside this file (one source), read
# as text, never run: see the header for the shapes it reads.
GATE="$SCRIPT_DIR/build-loop.sh"
[[ -f "$GATE" && -r "$GATE" ]] || die "cannot read $GATE (the gate's UNION_LOGS list)"
# names NAME: the gate file's lines, "N:text", that name NAME as the header
# says, whole-line comments aside. The perl body is static; NAME and the file
# arrive as arguments, and \Q...\E quotes NAME inside each pattern.
names() {
  # shellcheck disable=SC2016  # perl code, not shell expansions
  env LC_ALL=C perl -e '
    my ($n, $f) = @ARGV;
    open(my $h, "<", $f) or exit 2;
    while (<$h>) {
      next if /^\s*#/;
      (my $t = $_) =~ s/\$\{#?\Q$n\E(?:\[[\@*]\])?\}//g;
      $t =~ s/\$\Q$n\E(?![A-Za-z0-9_])//g;
      print "$.:$_" if $t =~ /(?:(?<![A-Za-z0-9_])|(?<![A-Za-z0-9_-])-[A-Za-z]*)\Q$n\E(?![A-Za-z0-9_])/;
    }
    close($h) or exit 2;
  ' -- "$1" "$GATE" || printf '\nunread:\n'  # own line even after a cut-off one
}
# got NAME: asg = the lines that name NAME; an unread file stops the scan.
got() {
  mapfile -t asg < <(names "$1")
  [[ "${asg[*]: -1}" != unread: ]] || die "cannot read $GATE (the gate's UNION_LOGS list)"
}
# at: the line numbers of the lines in asg, for a refusal.
at() { local a o=""; for a in "${asg[@]}"; do o+="${o:+,}${a%%:*}"; done; printf '%s' "${o:-none}"; }
got UNION_LOGS
[[ ${#asg[@]} -eq 1 ]] || die "$GATE: expected one line that names UNION_LOGS (any mention but a plain read; see --help), found ${#asg[@]} (lines: $(at))"
ln="${asg[0]%%:*}"; l="${asg[0]#*:}"
[[ "$l" =~ ^UNION_LOGS=\((.*)\)$ ]] || die "$GATE:$ln: not a one-line UNION_LOGS=(...) list: $l"
read -r -a items <<<"${BASH_REMATCH[1]}"
UNION_LOGS=()
for it in "${items[@]}"; do
  if [[ "$it" =~ ^[A-Za-z0-9._/-]+$ ]]; then UNION_LOGS+=("$it"); continue; fi
  [[ "$it" =~ ^\"\$([A-Za-z_][A-Za-z0-9_]*)\"$ || "$it" =~ ^\"\$\{([A-Za-z_][A-Za-z0-9_]*)\}\"$ ]] \
    || die "$GATE:$ln: UNION_LOGS item $it is neither a plain path nor \"\$NAME\" / \"\${NAME}\""
  nm="${BASH_REMATCH[1]}"
  got "$nm"
  [[ ${#asg[@]} -eq 1 ]] || die "$GATE:$ln: UNION_LOGS item $it: expected one line that names $nm (any mention but a plain read; see --help), found ${#asg[@]} (lines: $(at))"
  [[ "${asg[0]#*:}" =~ ^$nm=([A-Za-z0-9._/-]+)$ ]] || die "$GATE:${asg[0]%%:*}: $nm is not a plain $nm=path line: ${asg[0]#*:}"
  [[ "${asg[0]%%:*}" -lt "$ln" ]] || die "$GATE:${asg[0]%%:*}: $nm is set after the UNION_LOGS line ($ln)"
  UNION_LOGS+=("${BASH_REMATCH[1]}")
done

export GIT_PAGER=cat PAGER=cat
git_harden
cd -- "${REPO:-.}" 2>/dev/null || die "cannot enter ${REPO:-.}"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || die "${REPO:-.} is not inside a git repository"
cd -- "$ROOT"
# shellcheck disable=SC2034  # read by the lib's floor and import walk
ROOT_REAL="$(pwd -P)"
if ! resolve_main || ! main_by_name; then die "no default branch found by name (origin/HEAD, main or master)"; fi

# The private git dir, as build-loop.sh's gate_repo: no config but the object
# format, no attributes, an empty directory to run in. Unlike gate_repo (which
# writes into REPO's store) its object store is its own, with REPO's as an
# alternate, so merge-tree's new objects land here and are removed at exit
# (one REPO already has is only freshened there: its mtime).
TMP="$(mktemp -d)"; trap 'rm -rf -- "$TMP"' EXIT
OBJ="$(git rev-parse --path-format=absolute --git-path objects)" || die "cannot find the object store"
FMT="$(git rev-parse --show-object-format)" || die "cannot read the object format"
mkdir -p "$TMP/git/refs" "$TMP/git/objects/info" "$TMP/work"
printf 'ref: refs/heads/none\n' > "$TMP/git/HEAD"
printf '[core]\n\trepositoryformatversion = 1\n[extensions]\n\tobjectformat = %s\n' "$FMT" > "$TMP/git/config"
printf '%s\n' "$OBJ" > "$TMP/git/objects/info/alternates"
SENV=(env)
for v in $(git rev-parse --local-env-vars); do  # keep the config pairs (the caller's, git_harden's) and replace switch, as callervar
  [[ "$v" == GIT_CONFIG_PARAMETERS || "$v" == GIT_CONFIG_COUNT || "$v" == GIT_NO_REPLACE_OBJECTS ]] || SENV+=(-u "$v")
done
SENV+=(GIT_DIR="$TMP/git")
sgit() { (cd "$TMP/work" && "${SENV[@]}" git "$@"); }

# Merge entries from both files on main, "ID<TAB>SLUG<TAB>OPENED<TAB>TIP".
# shellcheck disable=SC2016  # awk code
ENTRY_AWK='
function flush() { if (id != "" && slug ~ /^merge-/) print id "\t" slug "\t" opened "\t" tip; id = "" }
fence($0) { next }
/^### Q-[0123456789]+ / { flush(); id = $2; slug = $0; sub(/^### Q-[0123456789]+ [^ ]+ /, "", slug); opened = ""; tip = ""; next }
/^(#|##|###) / { flush(); next }
id != "" && opened == "" && /^\*\*Needs:\*\*/ && match($0, /\*\*Opened:\*\* [0123456789-]+/) { opened = substr($0, RSTART + 12, RLENGTH - 12) }
id != "" && tip == "" && /^TIP: [0123456789abcdef]+[ \t]*$/ { tip = $2 }
END { flush(); if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline }'
ENTRIES=""
for f in docs/working/questions.md docs/working/questions-archive.md; do
  e="$(main_entry "$f")"
  [[ "$e" != absent ]] || die "cannot read $f: not on the default branch"
  [[ "$e" == blob ]] || die "cannot read $f: $(entry_why "$e" "")"
  out="$(git cat-file blob "$MAIN_SHA:$f" | env LC_ALL=C awk "$FENCE_AWK$ENTRY_AWK")" || die "cannot read $f from the default branch"
  case "${out##*$'\n'}" in odd\ *|unbalanced\ *) die "cannot read $f: the fence reader refuses it (${out##*$'\n'})" ;; esac
  [[ -z "$out" ]] || ENTRIES+="$out"$'\n'
done

# tipid SHA FULL: the id an entry names for its tip (FULL, its TIP: line, when
# a full id starting with SHA, else SHA). tip ID: that id as a full commit id.
tipid() {
  local c="$2"
  [[ "$c" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ && "$c" == "$1"* ]] || c="$1"
  printf '%s' "$c"
}
tip() { sgit rev-parse --verify --quiet "$1^{commit}" 2>/dev/null; }
# delta BASE T STEM FILE: D6's normalised change (index lines dropped, each
# whole hunk header reduced to @@), to FILE. Pathspec magic for the exclusion:
# git_harden exports GIT_LITERAL_PATHSPECS=1.
delta() {
  GIT_LITERAL_PATHSPECS=0 sgit diff -U0 --no-renames --binary --no-color --no-ext-diff --no-textconv \
    --ignore-submodules=none --src-prefix=a/ --dst-prefix=b/ "$1" "$2" -- . ":(exclude,literal)docs/working/research-$3.md" > "$4.raw" \
    && env LC_ALL=C sed -E -e '/^index /d' -e 's/^@@ .*/@@/' "$4.raw" > "$4"
}
# classify T1 T2 STEM: prints the class.
classify() {
  local t1="$1" t2="$2" stem="$3" m b1 b2 d1 d2 n p u x rc=0 out doc="docs/working/research-$3.md" tab=$'\t'
  local -a ps=(); local -A seen=()
  rm -f -- "$TMP/mt" "$TMP/mterr" "$TMP/ps" "$TMP/doc"  # nothing carries over from the last pair
  sgit merge-base --is-ancestor "$t1" "$t2" || { rc=$?; [[ "$rc" -eq 1 ]] && echo "cannot-tell: T1 is not an ancestor of T2" || echo "cannot-tell: git merge-base failed"; return; }
  m="$(sgit rev-list --first-parent --merges -n 1 "$t1..$t2")" || { echo "cannot-tell: git rev-list failed"; return; }
  [[ -n "$m" ]] || { echo "cannot-tell: no merge between the tips"; return; }
  m="$(sgit rev-parse --verify --quiet "$m^2")" || { echo "cannot-tell: the merge has no second parent"; return; }
  git merge-base --is-ancestor "$m" "$MAIN_SHA" || { rc=$?; [[ "$rc" -eq 1 ]] && echo "cannot-tell: the commit merged in last (${m:0:12}) is not on the default branch" || echo "cannot-tell: git merge-base failed"; return; }
  b1="$(sgit merge-base --all "$t1" "$m")" || { echo "cannot-tell: no merge base"; return; }
  b2="$(sgit merge-base --all "$t2" "$m")" || { echo "cannot-tell: no merge base"; return; }
  [[ "$b1$b2" != *$'\n'* ]] || { echo "cannot-tell: more than one merge base"; return; }
  delta "$b1" "$t1" "$stem" "$TMP/d1" || { echo "cannot-tell: git diff failed"; return; }
  delta "$b2" "$t2" "$stem" "$TMP/d2" || { echo "cannot-tell: git diff failed"; return; }
  cmp -s -- "$TMP/d1" "$TMP/d2" || { echo "code-changed: the change against main differs"; return; }
  d1="$(sgit ls-tree "$t1" -- "$doc")" || { echo "cannot-tell: git ls-tree failed"; return; }
  d2="$(sgit ls-tree "$t2" -- "$doc")" || { echo "cannot-tell: git ls-tree failed"; return; }
  if [[ "$d1" != "$d2" ]]; then
    [[ -n "$d2" ]] || { echo "code-changed: the research doc was removed"; return; }
    [[ "$d2" == *" blob "* ]] || { echo "cannot-tell: the research doc is not a file"; return; }
    [[ -z "$d1" || "${d1%% *}" == "${d2%% *}" ]] || { echo "code-changed: the research doc changed mode or type"; return; }
    n="$(sgit diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text "$t1" "$t2" -- "$doc")" || { echo "cannot-tell: git diff failed"; return; }
    [[ "$n" =~ ^[0-9]+${tab}0${tab} ]] || { echo "code-changed: the research doc lost lines"; return; }
    sgit diff -U0 --no-ext-diff --no-textconv --text "$t1" "$t2" -- "$doc" > "$TMP/doc" || { echo "cannot-tell: git diff failed"; return; }
    ! env LC_ALL=C grep -qE '^\+Failure-pattern (grep|skip):' "$TMP/doc" || { echo "code-changed: the research doc gained a Failure-pattern line"; return; }
  fi
  sgit merge-tree --write-tree --name-only -z --no-messages "$m" "$t1" > "$TMP/mt" 2> "$TMP/mterr" || rc=$?
  # Any stderr refuses, as build-loop.sh's gate_git does (a missing object can warn and exit 0: R6).
  [[ "$rc" -le 1 && ! -s "$TMP/mterr" ]] || { echo "cannot-tell: git merge-tree failed or warned"; return; }
  [[ "$rc" -eq 1 ]] || { echo would-carry; return; }
  # NUL records: the tree id, then each conflicted path once (an empty one is skipped).
  { IFS= read -r -d '' p || true
    while IFS= read -r -d '' p; do [[ -z "$p" || -n "${seen[$p]-}" ]] || { seen[$p]=1; ps+=("$p"); }; done; } < "$TMP/mt"
  [[ ${#ps[@]} -gt 0 ]] || { echo "cannot-tell: merge-tree reports a conflict but names no path"; return; }
  out=union-log
  for p in "${ps[@]}"; do
    x=""; for u in "${UNION_LOGS[@]}"; do [[ "$p" != "$u" ]] || x=1; done
    if [[ -n "$x" ]]; then continue
    elif [[ "$p" == docs/failure-patterns.md ]]; then out=union-able
    else out=""; break; fi
  done
  [[ -z "$out" ]] || { echo "$out"; return; }
  # floorclass runs the floor in the caller's shell; the count lets it refuse a short file.
  printf '%s\0' "${ps[@]}" > "$TMP/ps" || { echo "cannot-tell: could not write the conflicted paths"; return; }
  echo "floor? ${#ps[@]}"
}
# floorclass STEM N: the floor over the N paths in $TMP/ps, run outside $(...)
# so the lib's import-walk cache (keyed on MAIN_SHA) lasts the whole scan.
floorclass() {
  local p k=0
  while IFS= read -r -d '' p; do
    k=$(( k + 1 ))
    floor "$p" "$1" M "$(lower "$p")" || continue
    [[ "$FLOOR_WHY" != walk ]] || { CLS="cannot-tell: the self-merge floor could not walk the default branch's imports"; return; }
    CLS=floor-path; return
  done < "$TMP/ps"
  if [[ "$k" == "$2" ]]; then CLS=would-carry; else CLS="cannot-tell: the conflicted paths were not all read back"; fi
}

# Built once here: inside check_answer's $(...) the lib's cache would be lost per pair.
answers_index || true
CLS=""
declare -A LAST=() COUNT=([code-changed]=0 [union-log]=0 [union-able]=0 [floor-path]=0 [would-carry]=0 [cannot-tell]=0)
re='^merge-(gate-)?(.+)-([0-9a-f]{7,64})$'
# An Opened: date that is not a real day is kept under --since and named (H2).
insince() { [[ -z "$SINCE" ]] || ! realday "$opened" || [[ ! "$opened" < "$SINCE" ]]; }
while IFS=$'\t' read -r id slug opened full; do
  if [[ ! "$slug" =~ $re ]]; then
    # Named, not dropped (H2); it also ends every chain whose stem it could belong to.
    for k in "${!LAST[@]}"; do [[ "$slug" != merge-"$k"* && "$slug" != merge-gate-"$k"* ]] || unset 'LAST[$k]'; done
    insince || continue
    echo "$id - - - cannot-tell: heading not read as merge-STEM-SHA"; COUNT[cannot-tell]=$(( COUNT[cannot-tell] + 1 )); continue
  fi
  stem="${BASH_REMATCH[2]}"; sha="${BASH_REMATCH[3]}"
  prev="${LAST[$stem]-}"; LAST[$stem]="$id"$'\t'"$sha"$'\t'"$full"
  if [[ -z "$prev" ]] || ! insince; then continue; fi
  IFS=$'\t' read -r pid psha pfull <<<"$prev"
  ans="$(check_answer "$pid")"
  case "$ans" in keep\ *|skip\ *) ;; *) continue ;; esac
  # An unresolved tip prints as the id looked up (tipid), in its column and its reason.
  i1="$(tipid "$psha" "$pfull")"; i2="$(tipid "$sha" "$full")"
  t1="$(tip "$i1")" || t1=""; t2="$(tip "$i2")" || t2=""
  if [[ "$ans" == skip\ * ]]; then cls="cannot-tell: $pid's answer cannot be read (${ans#skip "$pid": })"
  elif [[ -n "$SINCE" ]] && ! realday "$opened"; then cls="cannot-tell: $id has no Opened: date that is a real day (YYYY-MM-DD)"
  elif [[ -z "$t1" ]]; then cls="cannot-tell: tip $i1 does not resolve to one commit here"
  elif [[ -z "$t2" ]]; then cls="cannot-tell: tip $i2 does not resolve to one commit here"
  else
    cls="$(classify "$t1" "$t2" "$stem")" || true  # an exit inside leaves it empty
    [[ -n "$cls" ]] || cls="cannot-tell: the classification stopped (see the error above)"
    if [[ "$cls" == "floor? "* ]]; then floorclass "$stem" "${cls#floor? }"; cls="$CLS"; fi
  fi
  echo "$pid $id ${t1:-$i1} ${t2:-$i2} $cls"
  COUNT[${cls%%:*}]=$(( COUNT[${cls%%:*}] + 1 ))
done < <(printf '%s' "$ENTRIES" | env LC_ALL=C sort -t- -k2,2n)
echo "counts: code-changed=${COUNT[code-changed]} union-log=${COUNT[union-log]} union-able=${COUNT[union-able]} floor-path=${COUNT[floor-path]} would-carry=${COUNT[would-carry]} cannot-tell=${COUNT[cannot-tell]}"
