#!/bin/bash
# live-verify-trailer-scan.sh: list the commits on the default branch, after a
# cursor, that change a file hooks/live-verify-gate.sh gates and whose message
# lacks that file's trailer. Read-only. Written as the check for a dev cycle
# watch on the hook's gap: the hook does not see a commit made from another
# directory (docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md).
#
# Usage: scripts/live-verify-trailer-scan.sh CURSOR
#        scripts/live-verify-trailer-scan.sh -h | --help
# Run it inside the repository to scan. CURSOR is a commit (any name git
# resolves that does not start with -). The scan covers every commit the
# default branch's tip has and CURSOR lacks, merged branches' commits included.
# Pass the next run the next-cursor this run printed.
#
# Output, on stdout, nothing until the scan has succeeded:
#   missing SHA KINDS PATH...        a commit with at most one parent
#   missing-merge SHA KINDS PATH...  a merge; PATHs are the gated files its
#                                    result holds unlike every parent
#   note: ...                        three fixed lines on how to read the list,
#                                    and a fourth when the patterns changed
#   scanned CURSOR..TIP commits=N missing=M next-cursor=TIP
# The scanned line is always the last, and M counts the missing and the
# missing-merge lines together. The commits come in git log's order, newest
# first. KINDS is Live-verified (enforcement files), Host-tool-tested (host
# tools) or both with a comma; the PATHs are those of the kinds named, each as
# printf %q writes it under LC_ALL=C (one shell word, printable ASCII).
#
# What it reads. The two patterns are the enforcement= and host_tools= lines
# of hooks/live-verify-gate.sh as the default branch's tip holds it and as the
# cursor's commit holds it, never the checkout's copy. A file that either
# end's pattern gates is judged, in every commit of the range, whatever the
# hook gated when that commit was made; a note says when the two ends differ.
# So a pattern narrowed between the two still covers what it gated at the
# cursor. A commit has a trailer when a line of its message below the subject
# paragraph starts with Live-verified: or Host-tool-tested: (that case,
# column 0). The line's place and its value are not judged: loops write it
# above the Co-Authored-By block, where git's own trailer reader (last
# paragraph only) does not find it.
#
# What it leaves out or over-reports:
#   - a change of comments or blank lines only is listed like any other (the
#     hook lets it through without a trailer);
#   - a merge is listed only for a gated file its result holds unlike every
#     parent: what it takes whole from one parent is left to that parent's
#     commits, and a clean merge of two sides' changes to one file is listed;
#   - commits the default branch's tip does not reach, and the cursor itself;
#   - a pattern that was widened and then narrowed again inside the range (only
#     the two ends are read);
#   - a line below the subject that starts with the trailer's name in a
#     sentence counts as the trailer;
#   - a trailer the hook accepted but that is not at column 0 below the
#     subject (in the subject, mid-line, indented) does not count, so that
#     commit is listed;
#   - a gated file whose name git would print quoted (a tab or a quote in
#     it, or a non-ASCII byte under git's default core.quotePath) is listed,
#     though the hook, which reads the quoted name, cannot match it and asks
#     no trailer for it;
#   - a change to what the hook gates that its two pattern lines and the two
#     lines applying them do not show is not seen: the scan judges by the two
#     patterns alone (see patterns below for what it refuses and what it
#     cannot see; the suite pins the hook's code against such a change).
#
# Git runs hardened (git_harden in lib/dev-cycle-read.sh: no user or system
# config, no replace refs, no transport), after an inherited GIT_DIR and the
# like are dropped. Names are read with -z, --no-renames and --no-relative, and
# log.showRoot is pinned, so core.quotePath, diff.renames, diff.relative and
# log.showRoot cannot change the list. A list of names reads no file content,
# so no diff driver or textconv runs (--no-ext-diff and --no-textconv say so).
#
# Exit: 0 the scan ran, whatever it found; 2 it could not scan (bad usage, no
# lib beside the script, no git, no repository, a shallow one, no default
# branch found by name, CURSOR not a commit or not an ancestor of the tip, the
# hook's patterns unreadable at the tip or at the cursor, git failing, or
# output the reader cannot parse), with the reason on stderr and nothing on
# stdout; any other failure also ends in 2 (a trap sees to it), a write to
# stdout that fails part-way among them, unless a signal kills the script,
# which ends in that signal's status. One status for every refusal, bad
# usage included, as board.sh has for the refusals it makes before it reads a
# repository. A refusal of the cursor's hook repeats on every run from that
# cursor.
set -euo pipefail
export LC_ALL=C
die() { echo "live-verify-trailer-scan: could not scan: $*" >&2 || :; exit 2; }
trap 'rc=$?; [[ $rc -eq 0 || $rc -eq 2 ]] || { echo "live-verify-trailer-scan: could not scan: an unexpected failure (status $rc)" >&2; exit 2; }' EXIT
case "${1-}" in -h|--help) sed -n '2,/^[^#]/{/^#/p}' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; esac
[[ $# -eq 1 && -n "$1" && "$1" != -* ]] || die "usage: live-verify-trailer-scan.sh CURSOR (or --help)"
LIB="$(cd -- "$(dirname -- "$0")" && pwd -P)/lib/dev-cycle-read.sh"
[[ -f "$LIB" ]] || die "$LIB is missing (the script needs its git_harden)"
# shellcheck source=lib/dev-cycle-read.sh
source "$LIB"
command -v git >/dev/null 2>&1 || die "git is not installed"
# shellcheck disable=SC2046  # one variable name per line
unset $(git rev-parse --local-env-vars)
git_harden
git rev-parse --git-dir >/dev/null || die "git finds no repository it can read here (its own message is above)"
[[ "$(git rev-parse --is-shallow-repository)" == false ]] || die "the repository is shallow, so commits in the range may be absent"
resolve_main && main_by_name || die "no default branch found by name (origin/HEAD's branch, main or master)"
TIP="$MAIN_SHA"  # fixed here: everything below reads this commit, whatever lands meanwhile
CUR="$(git rev-parse --verify --quiet --end-of-options "$1^{commit}" 2>/dev/null)" || die "the cursor $1 does not name a commit"
git merge-base --is-ancestor "$CUR" "$TIP" || die "the cursor $CUR is not an ancestor of $MAIN's tip $TIP"

# The hook's two patterns, from a commit, into PAT_E and PAT_H. The reader
# follows the hook's text only as far as it can check, and anything else
# stops the scan. Outside comment lines each name may appear on exactly two
# lines: the one that sets it, NAME='PATTERN' at column 0, and the one that
# applies it, written whole as the hook writes it today,
# VAR="$(printf '%s\n' "$files" | grep -E "$NAME" | sort -u)". Any other line
# that names it, and a missing or second line of either kind, refuses. What
# the reader cannot see: whether those two lines run (a set line in a branch
# never taken, an applying line in a function never called), which variable
# an applying line feeds (two of them swapped), and any change that names
# neither pattern variable (a name built at run time or reached through eval,
# a nameref or a sourced file, a new line that gates files some other way).
# The suite's last case pins a digest of the hook's code against all of these.
HOOK=hooks/live-verify-gate.sh
PAT_E=""; PAT_H=""
patterns() {  # $1 commit, $2 what to call it, $3 a hint for the refusal (called in this shell, so die ends the script)
  local hook line name word use n=0 rc
  local -A pat=() sets=([enforcement]=0 [host_tools]=0) uses=([enforcement]=0 [host_tools]=0)
  hook="$(git cat-file blob "$1:$HOOK" 2>/dev/null)" || die "$HOOK cannot be read from $2 $1$3"
  while IFS= read -r line; do
    n=$((n + 1))
    [[ ! "$line" =~ ^[[:space:]]*# ]] || continue
    for name in enforcement host_tools; do
      word="(^|[^A-Za-z0-9_])$name([^A-Za-z0-9_]|\$)"
      use="\"\$(printf '%s\\n' \"\$files\" | grep -E \"\$$name\" | sort -u)\""
      [[ "$line" =~ $word ]] || continue
      if [[ "$line" =~ ^$name=\'([^\']+)\'$ ]]; then
        pat[$name]="${BASH_REMATCH[1]}"; sets[$name]=$((sets[$name] + 1))
      elif [[ "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*= && "${line#*=}" == "$use" ]]; then
        uses[$name]=$((uses[$name] + 1))
      else
        die "line $n of $HOOK at $2 $1 names $name in a way the scan does not model (it reads one $name='PATTERN' line at column 0 and one line that applies it, VAR=$use)$3"
      fi
    done
  done <<<"$hook"
  for name in enforcement host_tools; do
    [[ "${sets[$name]}" -eq 1 ]] || die "$HOOK at $2 $1 has ${sets[$name]} lines of the form $name='PATTERN' at column 0, and the scan needs exactly one$3"
    [[ "${uses[$name]}" -eq 1 ]] || die "$HOOK at $2 $1 has ${uses[$name]} lines that apply $name as the scan models it (VAR=\"\$(printf '%s\\n' \"\$files\" | grep -E \"\$$name\" | sort -u)\"), and the scan needs exactly one$3"
    rc=0
    # shellcheck disable=SC2319  # the condition's own status is the point: 2 is a pattern that does not compile
    [[ "" =~ ${pat[$name]} ]] || rc=$?
    [[ "$rc" -le 1 ]] || die "the $name pattern in $HOOK at $2 $1 is not a regular expression bash can compile$3"
  done
  PAT_E="${pat[enforcement]}"; PAT_H="${pat[host_tools]}"
}
# The tip's patterns, and the cursor's where they differ (CHANGED). Each is
# matched as it was compiled above, never joined into one expression, so a
# file either end gates is judged by the same pattern text the hook applied
# (with bash's regex engine here, grep -E in the hook).
patterns "$TIP" "$MAIN's tip" " (fix the hook, or teach the scan its new form, before the scan can run again: keep the old cursor)"; RE_E="$PAT_E"; RE_H="$PAT_H"
patterns "$CUR" "the cursor" " (this refusal of the cursor's hook repeats on every run: start from a later commit whose hook the scan reads, and look at the commits between by hand)"
RE_E2=""; RE_H2=""; CHANGED=""
[[ "$PAT_E" == "$RE_E" ]] || { RE_E2="$PAT_E"; CHANGED=1; }
[[ "$PAT_H" == "$RE_H" ]] || { RE_H2="$PAT_H"; CHANGED=1; }

# One pass. -z: each commit is "\001SHA\002PARENTS\002BODY\003" then NUL, then
# its names, each ending in NUL; the first follows a newline (a merge's follows
# an empty token). A token that starts \001 and is not such a header (a path
# that starts with that byte, a message holding NUL) stops the scan, and so
# does a header count other than rev-list's.
COUNT="$(git rev-list --count "$CUR..$TIP")" || die "git could not count $CUR..$TIP"
toks=()
nul_list toks git -c log.showRoot=true log -z --diff-merges=combined --name-only --no-renames --no-relative --no-ext-diff --no-textconv \
    --format='%x01%H%x02%P%x02%b%x03' "$CUR..$TIP" || die "git could not list $CUR..$TIP"
HEADER=$'^\001([0-9a-f]+)\002([0-9a-f ]*)\002(.*)\003$'
out=(); n=0; sha=""; parents=""; body=""; e=(); h=()
flush() {  # the commit just read: one line in out if a trailer it needs is missing
  local kinds=() paths=() word=missing quoted IFS=,
  [[ -n "$sha" ]] || return 0
  if [[ ${#e[@]} -gt 0 && $'\n'"$body" != *$'\nLive-verified:'* ]]; then kinds+=(Live-verified); paths+=("${e[@]}"); fi
  if [[ ${#h[@]} -gt 0 && $'\n'"$body" != *$'\nHost-tool-tested:'* ]]; then kinds+=(Host-tool-tested); paths+=("${h[@]}"); fi
  [[ ${#kinds[@]} -gt 0 ]] || return 0
  [[ "$parents" != *" "* ]] || word=missing-merge
  printf -v quoted ' %q' "${paths[@]}"
  out+=("$word $sha ${kinds[*]}$quoted")
}
for t in "${toks[@]}"; do
  if [[ "$t" == $'\001'* ]]; then
    flush
    [[ "$t" =~ $HEADER ]] || die "git log printed a commit header the scan cannot read (a changed path starting with byte 001, or a message holding NUL)"
    sha="${BASH_REMATCH[1]}"; parents="${BASH_REMATCH[2]}"; body="${BASH_REMATCH[3]}"; e=(); h=(); n=$((n + 1))
    continue
  fi
  t="${t#$'\n'}"
  [[ -n "$t" ]] || continue
  [[ -n "$sha" ]] || die "git log printed a path before any commit"
  if [[ "$t" =~ $RE_E ]] || [[ -n "$RE_E2" && "$t" =~ $RE_E2 ]]; then e+=("$t"); fi
  if [[ "$t" =~ $RE_H ]] || [[ -n "$RE_H2" && "$t" =~ $RE_H2 ]]; then h+=("$t"); fi
done
flush
[[ "$n" -eq "$COUNT" ]] || die "git log printed $n commits where rev-list counts $COUNT in $CUR..$TIP"

[[ ${#out[@]} -eq 0 ]] || printf '%s\n' "${out[@]}"
echo "note: a commit that changes only comments or blank lines in a gated file is listed too; the hook asks those for no trailer"
echo "note: a merge is listed only for gated files its result holds unlike every parent; a clean merge of two sides' changes to one file is such a result"
echo "note: a trailer is a line below the subject that starts with its name and a colon; its place and its value are not judged"
[[ -z "$CHANGED" ]] || echo "note: the hook's patterns differ between the cursor and the tip; a file gated at either end is judged"
echo "scanned $CUR..$TIP commits=$n missing=${#out[@]} next-cursor=$TIP"
