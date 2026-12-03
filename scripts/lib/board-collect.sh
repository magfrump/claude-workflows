#!/bin/bash
# board-collect.sh: the cross-project board's reading half. It reads each
# registered repo's main into records, which a renderer turns into output
# (board.sh's render_text for the listing, lib/board-html.py for the page), so
# every view of the board renders from one read (S3). Split out of board.sh (brief 2026-11-23-board-split,
# docs/working/research-2026-11-23-board-split.md); the design and trust notes
# are board.sh's header.
#
# Sourced, never run, by board.sh from its own directory, after
# lib/dev-cycle-read.sh (resolve_main, main_by_name, main_entry, entry_why,
# answers_index, check_answer, realday, isweekly, FENCE_AWK and ANSWER_AWK). Reads board.sh's
# QS, HF, TODAY, REG, TMP and REC.
#
# Records: $TMP/N.rec for registry line N, each record NUL-ended, its fields
# tab-joined, type first (only the last field may hold a tab), in the order
# the listing shows them. No record holds a line break (rec). Both renderers
# refuse the same records (render_text in board.sh, records() in
# lib/board-html.py; a case in test/scripts/board.bats feeds both the same
# files): one with no field, a type not listed here, a main record whose day
# is empty or whose count is not digits, an entry record with fewer than four
# fields, an end record that is not a count, and a last record cut short. A
# project with neither an end record nor an unreadable one is named by
# board.sh's loop (the read ended with no reason recorded):
#   head PATH                  the project's registry line; always first, and
#                              written by board.sh's loop before the read starts
#   unreadable TEXT            an alarm: why the project, or one line of it
#                              (feedback, weekly), could not be read or shown;
#                              an entry's check_answer skip is written right
#                              after that entry's record, as
#                              UNREADABLE ID (check_answer: ...)
#   main DAY WATCHES           main's last-commit date and the open watch count
#   feedback TEXT / weekly TEXT  that line, as the listing shows it (never an
#                              alarm: a failed one is an unreadable record)
#   entry ID ROUTE OPENED SLUG one open entry shown; OPENED is its Opened:
#                              date (YYYY-MM-DD), empty when it has none
#   end SHOWN                  the read finished, with SHOWN entries shown
# Everything a view needs about a project is in its records: it counts as
# unreadable when it has an unreadable record or one a renderer refuses, and
# its shown entries are the end record's SHOWN. One file crosses the per-repo
# subshell beside them: $TMP/fb-uncompared (feedback() found no harness repo;
# the footer's note).

# One record onto $REC (see above). A record is one line of the listing, so
# one holding a line break is not written: text a repo sets (a file name, a
# path) would print after the break as a line of its own, which answer-file
# would read back as an entry line (D4). An unreadable record goes in its
# place (it names the feedback or weekly line when it was one), which also
# counts the project as unreadable. collect_repo catches the one known source, the checkout's path,
# before it gets here.
rec() {
  local IFS=$'\t'
  if [[ "$*" == *$'\n'* ]]; then
    local what="a line"; [[ "$1" != feedback && "$1" != weekly ]] || what="the $1 line"
    set -- unreadable "UNREADABLE: $what of this project held a line break and is not shown (look for the break in a path, a file name or a git setting of this repo or of the harness repo)"
  fi
  printf '%s\0' "$*" >> "$REC"
}

# First line of $1 holding a refusal (✗), else its first line; temp paths read
# as the repo's own.
first_refusal() {
  local l
  # Here-strings, not pipes: under pipefail a SIGPIPE 141 ran the fallback too (FP-175).
  l="$(grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1")"
  l="${l#"${l%%[! ]*}"}"
  printf '%s' "${l//"$2/"/docs/working/}"
}

# Main's three questions files into $1, then questions.sh check and open over
# them: sets QOPEN (open's output), or WHY and returns 3. Runs in the repo,
# after resolve_main.
QOPEN=""; WHY=""
read_main() {
  local d="$1" f e out
  for f in questions questions-archive watching; do
    e="$(main_entry "docs/working/$f.md")"
    case "$e" in
      blob) git cat-file blob "$MAIN_SHA:docs/working/$f.md" > "$d/$f.md" \
              || { WHY="UNREADABLE: docs/working/$f.md could not be read from $MAIN"; return 3; } ;;
      absent) [[ "$f" == watching ]] || { WHY="no questions doc on main: $MAIN has no docs/working/$f.md"; return 3; } ;;
      *) WHY="UNREADABLE: $(entry_why "$e" "docs/working/$f.md")"; return 3 ;;
    esac
  done
  qs() { ( cd -- "$d" && QUESTIONS_LIVE="$d/questions.md" QUESTIONS_ARCHIVE="$d/questions-archive.md" \
           QUESTIONS_WATCHING="$d/watching.md" bash "$QS" "$@" ); }
  if ! out="$(qs check 2>&1)"; then
    WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
  fi
  if ! QOPEN="$(qs open 2>"$d/err")"; then
    WHY="UNREADABLE (questions.sh open: $(first_refusal "$(cat -- "$d/err")" "$d"))"; return 3
  fi
}

# open's lines as ID, route and slug, tab-separated.
open_rows() { printf '%s\n' "$QOPEN" | awk -F'  +' 'NF { print $1 "\t" $2 "\t" $3 }'; }

# The Opened: date of entry $1 in questions file $2 (main's copy), read by the
# dev cycle's own entry parser (ANSWER_AWK's third line), so the grammar is
# read in one place (S3); empty for an entry not in that file or with no
# YYYY-MM-DD date (a watch never gets here: collect_repo counts it and moves on). An awk failure returns 1, which fails the caller's
# rows+= assignment and so stops the read (errexit), never a silent "".
opened_of() {
  local r
  r="$(env LC_ALL=C awk -v id="$1" "$FENCE_AWK$ANSWER_AWK" "$2")" || return 1
  [[ "$r" == *$'\n'*$'\n'* ]] || return 0
  r="${r#*$'\n'*$'\n'}"
  [[ "$r" =~ ^[0123456789]{4}-[0123456789]{2}-[0123456789]{2}$ ]] && printf '%s' "$r" || :
}

# Directory $1 on main: main_entry's checks for it and its parents, then its
# mode; prints "absent", or "dir" with the names directly under it in file $2
# (NUL-ended), or why it cannot be listed.
main_dir() {
  local e; e="$(main_entry "$1")"
  case "$e" in
    absent) echo absent; return ;;
    blob|notfile) [[ "$(git ls-tree --full-tree "$MAIN_SHA" -- "$1")" == "040000 tree "* ]] || { echo "$1 is not a directory on the default branch"; return; } ;;
    *) entry_why "$e" "$1"; return ;;
  esac
  git ls-tree -z --full-tree --name-only "$MAIN_SHA" -- "$1/" > "$2" && echo dir || echo "$1 could not be listed on the default branch"
}

# In the harness repo: main's docs/working/feedback/*.md into $TMP/stored,
# printing nothing, or why they cannot be compared (a non-file there is not skipped).
read_stored() {
  local d x e f=docs/working/feedback
  resolve_main && main_by_name || { echo "$CW has no default branch by name"; return; }
  d="$(main_dir "$f" "$TMP/fb")"
  case "$d" in absent) return ;; dir) ;; *) echo "in $CW, $d"; return ;; esac
  while IFS= read -r -d '' x; do
    [[ "$x" == *.md ]] || continue
    e="$(main_entry "$x")"; [[ "$e" == blob ]] || { echo "in $CW, $(entry_why "$e" "$x")"; return; }
    git cat-file blob "$MAIN_SHA:$x" > "$TMP/stored/${x##*/}" || { echo "in $CW, $x could not be read"; return; }
  done < "$TMP/fb"
}
# The feedback line: none for the harness repo itself, a repo with no file, or
# with no harness repo registered. Returns 1 after UNREADABLE or NOT COMPARED.
feedback() {
  local e k out rc=0 f=docs/harness-feedback.md
  k="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || { echo "   feedback UNREADABLE: the git directory could not be read"; return 1; }
  [[ -z "$CWKEY" || "$k" != "$CWKEY" ]] || return 0
  e="$(main_entry "$f")"
  case "$e" in
    absent) return 0 ;;
    blob) git cat-file blob "$MAIN_SHA:$f" > "$TMP/$1/hf.md" || { echo "   feedback UNREADABLE: $f could not be read from $MAIN"; return 1; } ;;
    *) echo "   feedback UNREADABLE: $(entry_why "$e" "$f")"; return 1 ;;
  esac
  [[ -n "$CW$CWWHY" ]] || { : > "$TMP/fb-uncompared"; return 0; }
  [[ -z "$CWWHY" ]] || { echo "   feedback NOT COMPARED: $CWWHY"; return 1; }
  # -I: no PYTHON* variables, current directory or script directory on sys.path.
  out="$(python3 -I "$HF" pending "$TMP/$1/hf.md" "$CW" "$TOP/$f" "${STORED[@]}" 2>&1)" || rc=$?
  [[ ( $rc -eq 0 || $rc -eq 3 ) && -n "$out" ]] || { out="feedback UNREADABLE: harness-feedback.py pending stopped (exit $rc): ${out##*$'\n'}"; rc=1; }
  echo "   ${out%%$'\n'*}"; [[ $rc -eq 0 ]]
}
# The weekly line: main's latest docs/working/weekly/YYYY-MM-DD.md that is a
# real date on or before TODAY, never an older one when it is not a file; any
# dated after TODAY are skipped and named (the newest, and a count). Returns 1
# after UNREADABLE.
weekly() {
  local d e x i l="" f="" s="" k=0 w=docs/working/weekly
  local -a ws=()
  d="$(main_dir "$w" "$TMP/$1/wk")"
  case "$d" in absent) return 0 ;; dir) ;; *) echo "   weekly UNREADABLE: $d"; return 1 ;; esac
  while IFS= read -r -d '' x; do ! isweekly "$x" || ws+=("$x"); done < "$TMP/$1/wk"
  # Names come sorted: walk back from the newest, so realday forks date only
  # for the names newer than the one shown, and that one.
  for ((i = ${#ws[@]} - 1; i >= 0; i--)); do
    x="${ws[i]##*/}"; x="${x%.md}"
    realday "$x" || continue
    if [[ "$x" > "$TODAY" ]]; then k=$((k + 1)); [[ -n "$f" ]] || f="${ws[i]}"; else l="${ws[i]}"; break; fi
  done
  case $k in 0) ;; 1) s="; skipped future-dated $TOP/$f" ;; *) s="; skipped $k future-dated, the newest $TOP/$f" ;; esac
  [[ -n "$l" ]] || { echo "   weekly: none yet$s"; return 0; }
  e="$(main_entry "$l")"; [[ "$e" == blob ]] || { echo "   weekly UNREADABLE: $(entry_why "$e" "$l")$s"; return 1; }
  x="${l##*/}"; echo "   weekly: $TOP/$l (${x%.md})$s"
}

# What collect_repo returns after recording why the project is unreadable. Not
# 3, nor any status a failing command gives: a bare command that fails under
# errexit stops the read with its own status and no reason recorded, and
# board.sh's loop names that stop itself. No command in the read's path is
# known to exit 87 (the same reasoning as NOPE in lib/board-answer.sh).
RECORDED=87
# One project's records into $REC, after the head board.sh's loop wrote. Runs
# in its own subshell (it cds and sets MAIN_*); returns RECORDED after
# recording why the project is unreadable.
collect_repo() {
  local n="$1" p="$2" d="$TMP/$1" id route slug r day x t i warm="" watches=0 shown=0
  local -a rows=() whys=()
  mkdir "$d"
  cd -- "$p"
  if ! resolve_main || ! main_by_name; then
    rec unreadable "UNREADABLE: no branch named main or master (nor origin/HEAD's), so no default branch to read"; return "$RECORDED"
  fi
  read_main "$d" || { rec unreadable "$WHY"; return "$RECORDED"; }
  while IFS=$'\t' read -r id route slug; do
    [[ -n "$slug" ]] || { rec unreadable "UNREADABLE (questions.sh open: a line that is not ID, route and slug: $id)"; return "$RECORDED"; }
    case "$route" in
      deferred|trigger) watches=$((watches + 1)); continue ;;
      you:*)
        # open lists an ANSWERED live entry until its repo archives it: drop
        # those, but never drop one silently on a skip (an unread file, two
        # answers that disagree): it is shown, its reason as an alarm under
        # it, and the rest of the project still lists. board.sh answer refuses
        # it for the same skip (its own check_answer; its text has no "skip "
        # and keeps any "==" the listing breaks up).
        # The answers index, built once (at the first owner entry) so each
        # $(check_answer) reuses it (about 4-5x per call, measured). || :
        # because this runs under errexit: a failure leaves no index, and each
        # check_answer tries again, printing its own skip if that fails too.
        [[ -n "$warm" ]] || { warm=1; answers_index || :; }
        r="$(check_answer "$id")"
        case "$r" in
          "open $id") r="" ;;
          keep\ *|drop\ *|done\ *|unrecognized\ *) continue ;;
          # No "==" left (a file name can hold a run of "="): answer-file reads
          # a line holding one as a possible header and ignores the answers
          # below it. One pass leaves "= ==" from "===", so repeat.
          *) while [[ "$r" == *==* ]]; do r="${r//==/= =}"; done; r="UNREADABLE $id (check_answer: $r)" ;;
        esac ;;
      *) r="" ;;
    esac
    # Any other route (agent, say) is shown as printed rather than hidden.
    rows+=("$id"$'\t'"$route"$'\t'"$(opened_of "$id" "$d/questions.md")"$'\t'"$slug"); whys+=("$r")
    shown=$((shown + 1))
  done < <(open_rows)
  if ! day="$(git log -1 --format=%cd --date=short "$MAIN_SHA")" || [[ -z "$day" ]]; then
    rec unreadable "UNREADABLE: the date of $MAIN's last commit could not be read"; return "$RECORDED"
  fi
  rec main "$day" "$watches"
  TOP="$(git rev-parse --show-toplevel 2>/dev/null)" || TOP="$p"
  # feedback and weekly print their line indented, as the listing shows it.
  if [[ "$TOP" == *$'\n'* ]]; then
    # The checkout's path goes into both lines below, and feedback() keeps only
    # the first line of what pending prints, so rec's guard would never see
    # that one: it would show an ingest command cut at the break (D4).
    rec unreadable "UNREADABLE: the checkout's path, as git gives it, holds a line break (core.worktree in the repo's git config?), so the feedback and weekly lines are not shown"
  else
    # A line that failed (its function returned 1) is recorded as unreadable, so
    # a renderer knows an alarm by the record's type, never by its wording.
    for t in feedback weekly; do
      x="$("$t" "$n")" || t=unreadable
      [[ -z "$x" ]] || rec "$t" "${x#   }"
    done
  fi
  for i in "${!rows[@]}"; do rec entry "${rows[i]}"; [[ -z "${whys[i]}" ]] || rec unreadable "${whys[i]}"; done
  rec end "$shown"
}

# A registry line with a trailing CR and surrounding blanks dropped.
trim() { local l="${1%$'\r'}"; l="${l#"${l%%[! $'\t']*}"}"; printf '%s' "${l%"${l##*[! $'\t']}"}"; }

# The harness repo (choice 3 of the 2026-11-20 board-feedback research): one by git common dir with
# ingest's marker and the script on main; one a file and the other there but not a
# regular file (a symlink, a directory, a submodule) refuses. A path under a
# symlinked guides/ or scripts/ reads as not there at all, so such a repo is
# passed over (the guide says so).
# Sets CW, CWKEY, CWWHY and STORED (main's stored feedback copies).
find_harness() {
  local line r k hn=0
  local -A KEYS=()
  CW=""; CWKEY=""; CWWHY=""; mkdir "$TMP/stored"
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="$(trim "$line")"; [[ "$line" == /* && -d "$line" ]] || continue
    r="$( { cd -- "$line" && resolve_main && main_by_name && echo "$(main_entry guides/harness-feedback.md) $(main_entry scripts/harness-feedback.py)" && git rev-parse --path-format=absolute --git-common-dir; } 2>/dev/null )" || continue
    k="${r#*$'\n'}"
    case "${r%%$'\n'*}" in
      "blob blob") [[ -n "${KEYS[$k]+set}" ]] || { KEYS[$k]=1; CW="$line"; CWKEY="$k"; hn=$((hn + 1)); } ;;
      "blob notfile"|"blob error"|"blob badform"|"notfile blob"|"error blob"|"badform blob")
        CWWHY="$line holds part of the harness, but its main reads guides/harness-feedback.md and scripts/harness-feedback.py as: ${r%%$'\n'*}" ;;
    esac
  done < "$REG"
  [[ $hn -le 1 ]] || { CW=""; CWKEY=""; CWWHY="$hn registered repos hold the harness (guides/harness-feedback.md and scripts/harness-feedback.py on main)"; }
  [[ -z "$CW" || -n "$CWWHY" ]] || CWWHY="$( set -e; cd -- "$CW" && read_stored )" || CWWHY="the stored copies in $CW could not be read"
  shopt -s nullglob dotglob; STORED=("$TMP"/stored/*); shopt -u nullglob dotglob
}
