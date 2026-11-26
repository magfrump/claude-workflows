#!/bin/bash
# board-answer-file.sh: `board.sh answer-file FILE [--dry-run]`, the answers
# from one file shaped like the board's own listing (unit 2 of
# docs/working/design-2026-11-23-board-html-and-answers-file.md; record:
# docs/working/research-2026-11-24-board-answer-file.md). This file parses,
# reads a project's main to check the lines left unanswered against it
# (main_rows), refuses a project and ID answered on two lines (before answer,
# so with no run-log line of their own), counts the results and writes the
# run's own run-log line; every other answered line goes through
# lib/board-answer.sh's run_answer, with all of answer's checks, so the board
# keeps one write path (S3).
#
# Sourced, never run, by board.sh from its own directory, after
# lib/dev-cycle-read.sh (resolve_main, main_by_name), lib/board-answer.sh
# (run_answer, answer_line, project_line, log_run, nope) and
# lib/board-collect.sh (trim, read_main, open_rows). board.sh sets AFILE (the
# file's real path) and DRY (non-empty for --dry-run).
#
# The format: a line `== PATH` sets the project (PATH as answer's PROJECT) for
# the lines below it; an entry line `Q-NNN  ROUTE  SLUG: TEXT` answers Q-NNN
# with TEXT. Skipped: blank lines, an entry line left unanswered (its last
# column is a slug and nothing else, and when its ID is open on the project's
# main, its route and slug are main's), and every other line the listing
# prints. Anything else prints `IGNORED LINE N: ...`. Such a line also ends
# the project above it unless it starts `Q-` (a mangled entry line): it may
# have been a header (`==PATH`, `= PATH`, a header run onto the line before
# it), and an answer below it must not go to the project above. The guide has
# the rules in full (guides/cross-project-board.md, "Answering several at
# once"); the comments below give each branch's reason only.

# The slug class of questions.sh check's heading rule ("malformed entry
# heading"). A stated copy: that script is run, never sourced, and is not the
# board's to edit; test/scripts/board.bats compares the two.
SLUG='[a-z0-9-]+'

# Whether $1 (a trimmed line) is a line the listing prints that answers nothing.
board_line() {
  local l="$1"
  [[ -z "$l" || "$l" == "nothing open for you" ]] && return 0
  [[ "$l" =~ ^main\ [0123456789]{4}-[0123456789]{2}-[0123456789]{2}\ ·\ [0123456789]+\ open\ watch(es)?$ ]] && return 0
  [[ "$l" =~ ^(feedback|weekly)[\ :] ]] && return 0
  [[ "$l" == UNREADABLE* || "$l" == "no questions doc on main: "* || "$l" == "REGISTRY LINE "* ]] && return 0
  [[ "$l" =~ ^[0123456789]+\ projects?,\ [0123456789]+\ open\ for\ you,\ [0123456789]+\ unreadable\ or\ refused\;\ exit\ [0123456789]+$ ]] && return 0
  [[ "$l" == "board: wrote the page "* ]] && return 0  # board.sh html's own line
  [[ "$l" == "To answer: board.sh answer "* || "$l" =~ ^board:\ the\ registry\ .*\ lists\ no\ project$ ]]
}

# The open entries of project $1 on its main, one a line as ID, route and
# slug, tab-separated (open_rows); nothing when $1 is not one registry line or
# its main cannot be read (answer says why, for each line that answers there).
# A subshell: it cds and sets MAIN_*.
# TODO: the third statement of "find a project's main and read its open rows"
# (answer in lib/board-answer.sh, collect_repo in lib/board-collect.sh), and
# the only one that says nothing when the read fails. One shared reader that
# sets WHY belongs in lib/board-collect.sh; this function would then say why
# a project's lines were not checked (rubric A40 of the 2026-11-26 loop).
main_rows() (
  PROJ="$1"; project_line
  [[ $M -eq 1 && "$P" == /* ]] && cd -- "$P" || exit 0
  resolve_main && main_by_name || exit 0
  d="$(mktemp -d "$TMP/rows.XXXXXX")" && read_main "$d" || exit 0
  open_rows
) 2>/dev/null

# One trimmed entry line $1 split on the listing's two-blank columns: sets
# E_ID, E_ROUTE, E_SLUG and E_TEXT and returns 0 for an answer (a colon after
# the slug, even with nothing after it, which answer then refuses as empty);
# returns 1 for a line shaped like an entry left unanswered (answer_file then
# checks it against main); returns 2 for a line that is neither.
entry_line() {
  local rest
  E_TEXT=""
  [[ "$1" =~ ^(Q-[0123456789]+)\ \ +([^ ].*)$ ]] || return 2
  E_ID="${BASH_REMATCH[1]}"; rest="${BASH_REMATCH[2]}"
  # The route column (it may hold one blank, `you: judgment`), then the slug.
  [[ "$rest" == *"  "* ]] || return 2
  E_ROUTE="${rest%%  *}"; rest="${rest#*  }"; rest="${rest#"${rest%%[! ]*}"}"
  if [[ "$rest" != *:* ]]; then
    # Unanswered only when the column is a slug and nothing else: a typo that
    # drops the colon (`run-the-paste[2]`, or `[2]` typed over the slug) is
    # not passed over (D2).
    E_SLUG="$rest"; [[ "$rest" =~ ^$SLUG$ ]] && return 1 || return 2
  fi
  E_SLUG="${rest%%:*}"; E_TEXT="${rest#*:}"; E_TEXT="${E_TEXT#"${E_TEXT%%[! $'\t']*}"}"
  [[ "$E_SLUG" =~ ^[^[:space:]]+$ ]] || return 2
}

answer_file() {
  local raw l n=0 i k r s proj="" badh="" badk="" base="$TMP" rc st=0 w=0 nw=0 ig=0 lines
  local -a lns=() projs=() ids=() slugs=() texts=() keys=()
  local -A seen=() rows=()
  while IFS= read -r raw || [[ -n "$raw" ]]; do
    n=$((n + 1)); l="$(trim "$raw")"
    if [[ "$l" == "=="* ]]; then
      # A header, or a line that set out to be one (`==PATH`, the blank lost):
      # that one ends the project above it, so the answers below it go to no
      # project until a good header, never to the one above (D3).
      if [[ "$l" =~ ^==\ +(.+)$ ]]; then proj="${BASH_REMATCH[1]}"; badh=""; badk=""
      else
        proj=""; badh="$n"; badk="the bad header on line $n"; ig=$((ig + 1))
        printf 'IGNORED LINE %d: not a == PATH header, so the lines below it answer nothing until the next header: %s\n' "$n" "$l"
      fi
      continue
    fi
    # A line the listing prints is passed over, unless it holds == : a header
    # run onto the end of one (a line break lost) must not be skipped with it.
    if board_line "$l" && [[ "$l" != *==* ]]; then continue; fi
    rc=0; entry_line "$l" || rc=$?
    if [[ $rc -eq 1 ]]; then
      # Shaped like an entry left unanswered, which a slug-shaped answer typed
      # over or onto the slug is too: checked against main's row for the ID,
      # when main_rows has one (R6).
      [[ -n "$proj" ]] || continue
      [[ -n "${rows["$proj"]+x}" ]] || rows["$proj"]="$(main_rows "$proj")" || :
      while IFS=$'\t' read -r i r s; do
        [[ "$i" == "$E_ID" ]] || continue
        [[ "$r" == "$E_ROUTE" && "$s" == "$E_SLUG" ]] || {
          printf 'IGNORED LINE %d: not the line the board prints for %s (route %s, slug %s), and no : TEXT after the slug: %s\n' "$n" "$i" "$r" "$s" "$l"
          ig=$((ig + 1)); }
        break
      done <<< "${rows["$proj"]}"
      continue
    fi
    if [[ $rc -eq 0 && -z "$proj" ]]; then
      k="before any == PATH header"; [[ -z "$badh" ]] || k="below $badk"
      printf 'IGNORED LINE %d: an answer %s: %s\n' "$n" "$k" "$l"
      ig=$((ig + 1)); continue
    fi
    if [[ $rc -ne 0 ]]; then
      ig=$((ig + 1))
      # Unless it starts as an entry line (Q-), it may be what is left of a
      # header, so it ends the project above it like a bad header does (R7).
      if [[ "$l" == Q-* ]]; then printf 'IGNORED LINE %d: %s\n' "$n" "$l"
      else
        proj=""; badh="$n"; badk="line $n, which the board could not read and may have been a header"
        printf 'IGNORED LINE %d: not a line the board prints, so the lines below it answer nothing until the next header: %s\n' "$n" "$l"
      fi
      continue
    fi
    # The same project (by its registry line, when exactly one matches) and ID.
    PROJ="$proj"; project_line
    k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"
    seen["$k"]="${seen["$k"]:+${seen["$k"]} and }$n"
    lns+=("$n"); projs+=("$proj"); ids+=("$E_ID"); slugs+=("$E_SLUG"); texts+=("$E_TEXT"); keys+=("$k")
  done < "$AFILE"
  for i in "${!lns[@]}"; do
    # shellcheck disable=SC2034  # read by run_answer and answer (lib/board-answer.sh)
    PROJ="${projs[i]}" QID="${ids[i]}" TEXT="${texts[i]}" WANT_SLUG="${slugs[i]}"
    lines="${seen["${keys[i]}"]}"
    if [[ "$lines" == *" and "* ]]; then
      answer_line
      printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\nPaste this into that repo'"'"'s session instead:\n%s\n' \
        "$PROJ" "$QID" "$lines" "$LINE"
      nw=$((nw + 1)); continue
    fi
    TMP="$base/f${lns[i]}"
    if ! mkdir -- "$TMP"; then  # under set -e a bare mkdir failing would end the run, the other lines unread
      l="$TMP"; TMP="$base"  # first, so the EXIT trap's rm has the run's directory whatever stops next
      answer_line; ( nope "the board cannot make its temp directory $l" ) || :
      nw=$((nw + 1)); continue
    fi
    # Not under if or ||, which would switch errexit off inside answer.
    set +e; run_answer; rc=$?; set -e
    TMP="$base"
    case "$rc" in
      0) w=$((w + 1)) ;;
      3) w=$((w + 1)); st=3 ;;
      *) nw=$((nw + 1)) ;;
    esac
  done
  # The most severe code wins: 3 (written, a checkout behind) > 1 > 0.
  [[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1
  [[ ${#lns[@]} -gt 0 ]] || echo "board: $AFILE holds no answered line (an entry line with : TEXT after its slug, below a == PATH header)"
  if [[ -n "$DRY" ]]; then
    printf '\n--dry-run, nothing written: %d would be written, %d would not, %d ignored line%s; exit %d\n' \
      "$w" "$nw" "$ig" "$([[ $ig -eq 1 ]] || echo s)" "$st"
  else
    log_run "answer-file written=$w not=$nw ignored=$ig exit=$st" || { echo "board: could not append to the run log" >&2 || :; }
    printf '\n%d written, %d not written, %d ignored line%s; exit %d\n' "$w" "$nw" "$ig" "$([[ $ig -eq 1 ]] || echo s)" "$st"
  fi
  exit "$st"
}
