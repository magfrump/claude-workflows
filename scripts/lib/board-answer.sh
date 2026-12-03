#!/bin/bash
# board-answer.sh: the cross-project board's write half, `board.sh answer
# PROJECT Q-NNN TEXT`. Split out of board.sh (brief 2026-11-23-board-split,
# docs/working/research-2026-11-23-board-split.md); the design and trust notes
# are board.sh's header; run_answer below runs answer in a subshell and maps
# its exit, for board.sh and for lib/board-answer-file.sh.
#
# Sourced, never run, by board.sh from its own directory, after
# lib/dev-cycle-read.sh and lib/board-collect.sh (read_main, open_rows, trim).
# Reads board.sh's REG, IDENT, TMP, PROJ, QID and TEXT, and DRY and WANT_SLUG
# (set only for lib/board-answer-file.sh's lines).

# One run-log line, $1 after the time; none on a dry run (DRY, answer-file).
log_run() {
  local d="$HOME/.local/state/claude-board"
  [[ -z "${DRY:-}" ]] || return 0
  mkdir -p -- "$d" && printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" >> "$d/runs.log"
}

# ---- board.sh answer PROJECT Q-NNN TEXT (unit 2: main not checked out, c1;
# unit 3: main checked out in one worktree W with questions.md unmodified, c2) ----
# The awk programs read the line as ENVIRON["LINE"] (LINE is exported): -v
# would expand its backslashes.
# Not written: the reason and the line to paste, nothing changed. It exits
# NOPE, which run_answer maps to 1: a bare command that fails under set -e can
# exit 1 too, having printed no such lines, and run_answer has to tell the two
# stops apart. No command in answer's path is known to exit 86 (bash, git, awk,
# grep and cmp do not; the list is in
# docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md): check a
# new one against it, since a stop with this status would print nothing.
# Here and below a message to stderr ends in || : wherever errexit would
# otherwise turn a failed write (stderr full or closed) into an exit of 1: a
# message that cannot be written changes no verdict (board.sh's die and
# lib/board-answer-file.sh's run-log message do the same).
# TODO: that holds for this script's own status only. board.sh runs behind
# scrub_reexec (lib/dev-cycle-read.sh), whose stderr filter failing still sets
# the exit under pipefail; its fix is a unit of its own (the research doc
# named above, "Left").
NOPE=86
nope() {
  printf 'NOT WRITTEN to %s: %s\nPaste this into that repo'"'"'s session instead:\n%s\n' "$PROJ" "$1" "$LINE"
  log_run "answer $QID printed" || echo "board: could not append to the run log" >&2 || :
  exit "$NOPE"
}
# Main's ref, reflog and object store, and the git dirs, are each absent or a
# real file or directory reached with no symlink (pre-mortem item 6): git
# follows a link planted in .git, so a write (a reflog line, an object) could
# land outside the repository. Prints the first one that is not.
gitdir_link() {
  local c u q r g e x
  local -a qs=() wg=()
  g="$(git rev-parse --absolute-git-dir)" && u="$(git rev-parse --path-format=absolute --git-common-dir)" || { echo "the git directory"; return; }
  [[ ! -L "$g" && ! -L "$u" ]] && c="$(realpath -e -- "$u")" || { echo "the git directory"; return; }
  # With main checked out (c2), also W's own git dir with its index and HEAD's
  # reflog, by their paths under the resolved common dir, so a link in
  # worktrees/ or below shows. git appends to HEAD's reflog only when it runs
  # in W (the registry line is W), but the check costs nothing either way.
  if [[ -n "$W" ]]; then
    x="${WGD#"$u/worktrees/"}"
    [[ "$WGD" == "$u" || ( "$WGD" == "$u/worktrees/$x" && "$x" != */* ) ]] || { echo "the checkout's git directory"; return; }
    if [[ "$WGD" == "$u" ]]; then wg=(index logs/HEAD); else wg=(worktrees "worktrees/$x" "worktrees/$x/index" "worktrees/$x/logs" "worktrees/$x/logs/HEAD"); fi
  fi
  for e in objects refs refs/heads "refs/heads/$MAIN" packed-refs logs logs/refs logs/refs/heads "logs/refs/heads/$MAIN" 'objects/??'; do
    # shellcheck disable=SC2206  # the glob in objects/?? is meant; no name here holds a blank
    qs+=("$c"/$e)
  done
  for e in "${wg[@]}"; do qs+=("$c/$e"); done
  for q in "${qs[@]}"; do
    [[ -e "$q" || -L "$q" ]] || continue
    r="$(realpath -e -- "$q" 2>/dev/null)" && [[ ! -L "$q" && "$r" == "$q" ]] || { echo "${q#"$c"/}"; return; }
  done
}
# Whether main is checked out or being moved in any worktree: a stated copy of
# the worktree scan in land (scripts/build-loop.sh), which this unit may not
# edit or extract (brief 2026-11-12-host-board-answer-commit); keep the two
# alike. Sets WHY and returns 1 for a refusal; when main is checked out, sets
# W to that worktree and WGD to its git directory (unit 3's case, case c2).
wt_scan() {
  local x w="" p q d common n=0 bare="" hd=""
  W=""; WGD=""
  git worktree list --porcelain -z > "$TMP/wts" || { WHY="the worktrees could not be listed"; return 1; }
  while IFS= read -r -d '' x; do
    case "$x" in
      "worktree "*) p="${x#worktree }" ;;
      bare) bare=1 ;;
      "branch refs/heads/$MAIN") [[ -z "$w" ]] || { WHY="$MAIN is checked out in two worktrees"; return 1; }; w="$p" ;;
    esac
  done < "$TMP/wts"
  common="$(git rev-parse --path-format=absolute --git-common-dir)" || { WHY="the git directory could not be found"; return 1; }
  [[ -z "$bare" || ( ! -e "$common/index" && ! -L "$common/index" ) ]] || { WHY="the repository lists as bare but has an index"; return 1; }
  for d in "$common" "$common"/worktrees "$common"/worktrees/* "$common"/worktrees/.[!.]* "$common"/worktrees/..?*; do
    for q in "" /rebase-merge /rebase-apply; do
      [[ ! -e "$d$q" && ! -L "$d$q" ]] || [[ -d "$d$q" && ! -L "$d$q" && -r "$d$q" && -x "$d$q" ]] || { WHY="a worktree's git directory or rebase state cannot be read"; return 1; }
    done
    [[ -d "$d" && "$d" != "$common/worktrees" ]] || continue
    for q in HEAD rebase-merge/head-name rebase-apply/head-name rebase-merge/update-refs BISECT_START; do
      [[ "$q" != HEAD && ! -e "$d/$q" && ! -L "$d/$q" ]] && continue
      [[ -f "$d/$q" && ! -L "$d/$q" && -r "$d/$q" ]] || { WHY="a worktree's git state ($q) cannot be read"; return 1; }
    done
    x=0; q="$(git --git-dir="$d" symbolic-ref -q HEAD 2>/dev/null)" || x=$?
    [[ "$x" -le 1 ]] || { WHY="a worktree's git state (HEAD) cannot be read"; return 1; }
    # land passes a bare HEAD naming main; here its reflog would be written too.
    [[ "$q" != "refs/heads/$MAIN" || -z "$bare" || "$d" != "$common" ]] \
      || { WHY="the bare repository's HEAD names $MAIN, so the write would also touch HEAD's reflog (not built)"; return 1; }
    [[ "$q" != "refs/heads/$MAIN" ]] || { n=$((n + 1)); hd="$d"; }
    for q in rebase-merge/head-name rebase-apply/head-name rebase-merge/update-refs; do
      [[ ! -f "$d/$q" ]] || ! state_is "$d/$q" "refs/heads/$MAIN" || { WHY="a worktree is rebasing $MAIN"; return 1; }
    done
    [[ ! -f "$d/BISECT_START" ]] || ! state_is "$d/BISECT_START" "$MAIN" || { WHY="a worktree is bisecting from $MAIN"; return 1; }
  done
  [[ "$n" -eq "$([[ -n "$w" ]] && echo 1 || echo 0)" ]] || { WHY="a worktree has $MAIN checked out that git worktree list does not show"; return 1; }
  W="$w"; WGD="$hd"
}
# Case c2, main checked out in W: W is what land requires of it (its own top
# level, the worktree whose git dir names main, on main at MAIN_SHA, no merge or
# other operation under way); no symlink from W's resolved top level down to
# the file, nor at W's .git (pre-mortem item 2; W's git dir is gitdir_link's);
# and the file is byte for byte main's blob ($1) and W's index entry (item 3),
# read from objects and raw bytes, never with git status, so no filter runs.
# Sets R (W resolved), or WHY and returns 1.
w_check() {
  local q x f=docs/working/questions.md
  R="$(realpath -e -- "$W" 2>/dev/null)" && [[ -d "$R" ]] || { WHY="$MAIN's checkout at $W is missing"; return 1; }
  for q in .git docs docs/working "$f"; do
    [[ ! -L "$R/$q" ]] || { WHY="$q in $MAIN's checkout $R is a symlink, so the write could land outside it"; return 1; }
  done
  [[ "$(git -C "$R" rev-parse --show-toplevel)" -ef "$R" && "$(git -C "$R" rev-parse --absolute-git-dir)" -ef "$WGD" \
    && "$(git -C "$R" symbolic-ref -q HEAD)" == "refs/heads/$MAIN" && "$(git -C "$R" rev-parse --verify -q 'HEAD^{commit}')" == "$MAIN_SHA" ]] \
    || { WHY="$MAIN's checkout $R is not its own top level, not the one whose git directory names $MAIN, or not on it at $MAIN_SHA"; return 1; }
  for q in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_START rebase-merge rebase-apply sequencer; do
    x="$(git -C "$R" rev-parse --path-format=absolute --git-path "$q")" && [[ ! -e "$x" && ! -L "$x" ]] \
      || { WHY="$MAIN's checkout $R is in the middle of a merge, cherry-pick, revert, rebase or bisect ($q)"; return 1; }
  done
  [[ "$(git -C "$R" ls-files -s -v -- "$f")" == "H 100644 $(git rev-parse "$MAIN_SHA:$f") 0"$'\t'"$f" ]] \
    || { WHY="$f in $MAIN's checkout $R has a staged change or an index flag (its index entry is not $MAIN's blob)"; return 1; }
  [[ -f "$R/$f" ]] && cmp -s -- "$R/$f" "$1" || { WHY="$f in $MAIN's checkout $R is modified (its bytes are not $MAIN's)"; return 1; }
  [[ -w "$R/docs/working" ]] || { WHY="$R/docs/working is not writable"; return 1; }
}
# After the ref moved (c2): main has the answer, W's index entry or file does
# not. Says so, and names the repair; exit 3, never "not written".
behind() {
  printf 'WRITTEN to %s on %s, but its checkout %s is behind: %s.
%s
If %s there holds no edit of yours, bring it level with main:
  git -C %q checkout HEAD -- %s
' \
    "$p" "$MAIN" "$R" "$1" "$LINE" "$f" "$R" "$f"
  log_run "answer $QID written, checkout behind" || echo "board: the run log could not be appended to" >&2 || :
  exit 3
}
state_is() { awk -v w="$2" '{ sub(/^[ \t\r]+/, ""); sub(/[ \t\r]+$/, "") } $0 == w { f = 1 } END { exit !f }' "$1"; }
# The entry's Needs line with Status OPEN made ANSWERED and LINE after it; the
# heading rule is ANSWER_AWK's (the lib), and check_answer re-reads the result.
# shellcheck disable=SC2016  # awk code, not shell
EDIT_AWK='
function heading(l,   h) { if (substr(l, 1, 4) != "### ") return 0; h = substr(l, 5); return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1 }
fence($0) { print; next }
!st && heading($0) { st = 1; print; next }
st == 1 && /^(#|##|###) / { exit 3 }
st == 1 && /^\*\*Needs:\*\*/ { if (!sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED")) exit 3; print; print ENVIRON["LINE"]; st = 2; next }
{ print }
END { if (st != 2) exit 3 }'
# The allow-list: NEW differs from OLD in exactly those two lines, byte for byte.
# shellcheck disable=SC2016
ALLOW_AWK='
NR == FNR { o[++no] = $0; next } { n[++nn] = $0 }
END { if (nn != no + 1) exit 1; k = 1; while (k <= no && o[k] == n[k]) k++
  e = o[k]; if (k > no || substr(e, 1, 10) != "**Needs:**" || !sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED", e)) exit 1
  if (n[k] != e || n[k + 1] != ENVIRON["LINE"]) exit 1
  for (i = k + 1; i <= no; i++) if (o[i] != n[i + 1]) exit 1 }'

# The registry line PROJ names (the line itself, or its last part): sets P to
# it and M to the number of lines that match. board.sh has checked that REG can
# be read (under set -e the loop's failed redirection would end the run).
project_line() {
  local l x
  P=""; M=0
  while IFS= read -r l || [[ -n "$l" ]]; do
    l="$(trim "$l")"; [[ -z "$l" || "$l" == \#* ]] && continue
    x="${l%/}"; [[ "$l" == "$PROJ" || "${x##*/}" == "$PROJ" ]] && { P="$l"; M=$((M + 1)); }
  done < "$REG"
  return 0  # the loop's status is its last test's, which a caller under set -e must not see
}

# The line an answer writes, and the one a refusal prints to paste: LINE.
answer_line() { LINE="$QID: $TEXT (owner, board $(date +%Y-%m-%d))"; export LINE; }

# One answer (PROJ, QID, TEXT; WANT_SLUG and DRY from answer-file) in a
# subshell, its exit mapped: 0 written (or, on a dry run, would be), 1 not
# written, 3 written with the checkout behind. Never under if or ||, which
# would switch errexit off inside answer's subshell; the caller runs it under
# set +e (local - gives the options back on return). errexit is on again
# here, so a status here that is not the return goes under || (nope exits).
# Every return of 1 has printed NOT WRITTEN and the line to paste (when stdout
# can be written): answer's own nope (NOPE), or the one here for a stop nothing
# in answer modelled, whatever its status (a bare command failing under set -e
# stops answer with that command's status, often 1).
run_answer() {
  local - rc
  answer_line
  set +e; ( set -e; answer ); rc=$?; set -e
  if [[ -e "$TMP/moved" && $rc -ne 0 && $rc -ne 3 ]]; then
    echo "board: $PROJ's main has the answer, but the board stopped after writing it (exit $rc)" >&2 || :; return 0
  fi
  [[ $rc -ne $NOPE ]] || return 1
  if [[ $rc -ne 0 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ) || :; return 1
  fi
  return "$rc"
}

answer() {
  local p="" m=0 x route="" r slug oslug blob tree new f=docs/working/questions.md d="$TMP/a"
  [[ "$TEXT" != *[$'\n\r']* ]] || nope "the answer is more than one line; a session records multi-line answers"
  [[ "$TEXT" =~ [^[:space:]] ]] || nope "the answer is empty"
  # shellcheck disable=SC2016  # perl code, not shell
  printf '%s' "$TEXT" | env -u PERL_UNICODE -u PERL5OPT -u PERLIO perl -MEncode -e 'local $/; my $s = <STDIN>;
    my $t = eval { Encode::decode("UTF-8", $s, Encode::FB_CROAK) };
    exit(defined $t && $t !~ /[\x00-\x1f\x7f-\x9f\x{200e}\x{200f}\x{2028}-\x{202e}\x{2066}-\x{2069}]/ ? 0 : 1)' \
    || nope "the answer is not plain UTF-8 text (it holds a control character or invalid bytes)"
  [[ -n "$IDENT" ]] || nope "git knows no identity for you (user.name and user.email in your global git config, or GIT_AUTHOR_NAME and the like)"
  project_line; p="$P"; m="$M"
  [[ $m -eq 1 ]] || nope "$([[ $m -eq 0 ]] && echo "no registry line is" || echo "$m registry lines are") $PROJ or ends in it"
  [[ "$p" == /* && -d "$p" ]] || nope "the registry line $p is not an absolute path to a directory"
  cd -- "$p" || nope "the directory $p cannot be entered"
  x="$(git rev-parse --git-dir 2>&1)" || nope "not a git repository here (git: ${x%%$'\n'*})"
  resolve_main && main_by_name || nope "no branch named main or master (nor origin/HEAD's)"
  mkdir "$d" || nope "the board cannot make its temp directory $d"
  read_main "$d" || nope "$WHY"
  while IFS=$'\t' read -r x route slug; do [[ "$x" == "$QID" ]] && break; route=""; done < <(open_rows)
  oslug="$slug"
  case "$route" in deferred|trigger) nope "$QID is a watch in watching.md, not an owner question" ;; esac
  check_answer "$QID" > "$TMP/r"; r="$(cat -- "$TMP/r")"; slug="$ANSWER_HEADING"
  # answer_word drops an answers file's " from PATH:LINE" and so decides whether the line is an answers-file answer: a changed line is one.
  x="$(answer_word "$r" "$QID")"
  if [[ "$x" != "$r" ]]; then
    # A prose line in an answers file is no option: the board records one.
    [[ "$x" == "unrecognized $QID" ]] || nope "$QID is already answered by the owner's answers file ${r#* from } on $MAIN"
  else
    case "$r" in
      "open $QID") ;;
      keep\ *|drop\ *|done\ *|unrecognized\ *) nope "$QID is already ANSWERED on $MAIN" ;;
      *) nope "${r#skip }" ;;
    esac
  fi
  [[ -n "$route" ]] || nope "$QID is not an open entry of $f (questions-archive.md holds it)"
  [[ "$route" == you:* ]] || nope "$QID's route is $route, not an owner (you:) route"
  # answer-file's stale-file guard: the line's slug is the entry's on main.
  [[ -z "${WANT_SLUG:-}" || "$WANT_SLUG" == "$oslug" ]] \
    || nope "slug differs: the line says $WANT_SLUG, $QID on $MAIN is $oslug (a listing older than main?)"
  [[ "$(git ls-tree "$MAIN_SHA" -- "$f")" == "100644 blob "* ]] || nope "$f is not a plain 100644 file on $MAIN"
  ! grep -q $'\r' -- "$d/questions.md" || nope "$f holds a carriage return, which the board does not rewrite"
  wt_scan || nope "$WHY"
  # gitdir_link's list holds every part of the ref's two paths only for a name with no slash.
  [[ "$MAIN" != */* ]] || nope "the branch name $MAIN holds a slash, and the board checks only a ref path without one"
  # Refs in a reftable, or hooks defined in config, are writes and commands the
  # checks here do not model (H2): refuse rather than trust core.hooksPath for them.
  x="$(git config --get extensions.refStorage || true)"
  [[ -z "$x" || "$x" == files ]] && [[ ! -e "$(git rev-parse --path-format=absolute --git-common-dir)/reftable" ]] \
    || nope "the repository keeps its refs in a reftable, which the board does not write"
  [[ -z "$(git config --get-regexp '^hook\.' || true)" ]] || nope "the repository's git config defines hooks (hook.*), which the board does not write beside"
  x="$(gitdir_link)"; [[ -z "$x" ]] || nope "$x in the git directory is a symlink or leaves it, so a write could land outside the repository"
  [[ -z "$W" ]] || w_check "$d/questions.md" || nope "$WHY"
  awk -v id="$QID" "$FENCE_AWK$EDIT_AWK" "$d/questions.md" > "$d/new" \
    || nope "the entry's header line does not end in **Status:** OPEN"
  [[ $(wc -c < "$d/new") -eq $(($(wc -c < "$d/questions.md") + ${#LINE} + 5)) ]] \
    && awk "$ALLOW_AWK" "$d/questions.md" "$d/new" || nope "the rewritten file changes more than the answer line and Status"
  if [[ -n "${DRY:-}" ]]; then  # every check before the first write passed; the checks on the new commit and the compare-and-swap are not run
    printf 'WOULD WRITE to %s: %s on %s%s\n%s\n' "$p" "$slug" "$MAIN" "${W:+, in place in $R}" "$LINE"; exit 0
  fi
  # Plumbing only: no checkout, status or filter; a temporary index outside the repo.
  blob="$(git hash-object -w --no-filters --stdin < "$d/new")"
  tree="$(GIT_INDEX_FILE="$TMP/index" git read-tree "$MAIN_SHA" && GIT_INDEX_FILE="$TMP/index" git update-index --cacheinfo "100644,$blob,$f" \
    && GIT_INDEX_FILE="$TMP/index" git write-tree)"
  printf 'docs(questions): answer %s from the board\n\nThe answer line and Status only, written on the host by board.sh answer.\n' "$QID" > "$TMP/msg"
  new="$(git commit-tree --no-gpg-sign -p "$MAIN_SHA" -F "$TMP/msg" "$tree")"
  # Post-conditions on NEW before the ref moves: one file changed, and the
  # cycle's own reader reads the entry as answered under the same heading.
  [[ "$(git diff-tree -r --no-renames --raw "$MAIN_SHA" "$new")" == ":100644 100644 $(git rev-parse "$MAIN_SHA:$f") $blob M"$'\t'"$f" ]] \
    || nope "the new commit changes more than $f"
  x="$MAIN_SHA"; MAIN_SHA="$new"; check_answer "$QID" > "$TMP/r"; MAIN_SHA="$x"; r="$(cat -- "$TMP/r")"
  [[ "$r" =~ ^(keep|drop|done|unrecognized)\ $QID$ && "$ANSWER_HEADING" == "$slug" ]] \
    || nope "the cycle's reader does not read the new commit as this answer ($r)"
  git update-ref -m "board: answer $QID" "refs/heads/$MAIN" "$new" "$MAIN_SHA" 2>/dev/null \
    || nope "$MAIN moved while the board wrote (compare-and-swap lost); $MAIN is unchanged"
  # From here on the answer is written, whatever fails next. Without the marker
  # run_answer would read a later stop as one before the move, so a marker that
  # cannot be made ends the run here, as written (|| :, so that a stderr that
  # cannot be written either does not turn this subshell's exit into 1).
  : > "$TMP/moved" || { echo "board: $PROJ's main has the answer, but the board stopped after writing it (no file could be made in $TMP)" >&2 || :; exit 0; }
  # c2: W's index entry, then its file (a temp file beside it, renamed over it
  # once the bytes are still main's old ones), so W never runs ahead of main.
  if [[ -n "$W" ]]; then
    # From an empty work tree, as cwd too: writing an index re-hashes its racily
    # clean entries through their clean filter (git's ce_compare_data), by
    # paths lstat reads relative to cwd; with no files there, nothing is read.
    mkdir -- "$TMP/empty" && ( cd -- "$TMP/empty" && git --git-dir="$WGD" --work-tree=. update-index --cacheinfo "100644,$blob,$f" ) \
      || behind "its index entry could not be updated"
    x=""
    [[ ! -L "$R/docs" && ! -L "$R/docs/working" && ! -L "$R/$f" ]] && x="$(mktemp -- "$R/docs/working/.questions.XXXXXX")" \
      && cat -- "$d/new" > "$x" && chmod --reference="$R/$f" -- "$x" && cmp -s -- "$R/$f" "$d/questions.md" && mv -fT -- "$x" "$R/$f" \
      || { [[ -z "$x" ]] || rm -f -- "$x" 2>/dev/null; behind "its file could not be replaced, or changed while the board wrote"; }
  fi
  printf 'WRITTEN to %s: %s on %s at %s\n%s\n' "$p" "$slug" "$MAIN" "${new:0:12}" "$LINE"
  printf "The cycle's reader reads it as %s%s. The repo's dev cycle reads it at its next iteration.\n" "${r%% *}" \
    "$([[ "${r%% *}" != unrecognized ]] || echo ' (no leading option: an entry that takes [1], [2] or [3] does not act on it)')"
  [[ -z "$W" ]] || printf 'Its checkout %s has it too: that one index entry and file were replaced, nothing else there.\n' "$R"
  log_run "answer $QID written${W:+ in place}" || echo "board: the answer is written, but the run log could not be appended to" >&2 || :
  exit 0
}
