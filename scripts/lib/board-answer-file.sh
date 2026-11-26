#!/bin/bash
# board-answer-file.sh: `board.sh answer-file FILE [--dry-run]`, the answers
# from one file shaped like the board's own listing (unit 2 of
# docs/working/design-2026-11-23-board-html-and-answers-file.md; record:
# docs/working/research-2026-11-24-board-answer-file.md). This file parses,
# refuses a project and ID answered on two lines (before answer, so with no
# run-log line of their own), counts the results and writes the run's own
# run-log line; every other answered line goes through lib/board-answer.sh's
# run_answer, with all of answer's checks, so the board keeps one write path
# (S3).
#
# Sourced, never run, by board.sh from its own directory, after
# lib/board-answer.sh (run_answer, answer_line, project_line, log_run, nope) and
# lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and
# DRY (non-empty for --dry-run).
#
# The format: a line `== PATH` sets the project (PATH as answer's PROJECT) for
# the lines below it; an entry line `Q-NNN  ROUTE  SLUG: TEXT` answers Q-NNN
# with TEXT. Skipped: blank lines, an entry line that ends at its slug (an
# entry left unanswered), and every other line the listing prints. Anything
# else prints `IGNORED LINE N: ...`, and a line starting `==` that is no
# header also ends the project above it.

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

# One trimmed entry line $1 split on the listing's two-blank columns: sets
# E_ID, E_SLUG and E_TEXT and returns 0 for an answer (a colon after the slug,
# even with nothing after it, which answer then refuses as empty); returns 1
# for an entry left unanswered (skipped); returns 2 for a line that is neither.
entry_line() {
  local rest
  [[ "$1" =~ ^(Q-[0123456789]+)\ \ +([^ ].*)$ ]] || return 2
  E_ID="${BASH_REMATCH[1]}"; rest="${BASH_REMATCH[2]}"
  # The route column (it may hold one blank, `you: judgment`), then the slug.
  [[ "$rest" == *"  "* ]] || return 2
  rest="${rest#*  }"; rest="${rest#"${rest%%[! ]*}"}"
  if [[ "$rest" != *:* ]]; then
    # Unanswered only when the column is a slug and nothing else: a typo that
    # drops the colon (`run-the-paste[2]`, or `[2]` typed over the slug) is
    # not passed over (D2).
    [[ "$rest" =~ ^$SLUG$ ]] && return 1 || return 2
  fi
  E_SLUG="${rest%%:*}"; E_TEXT="${rest#*:}"; E_TEXT="${E_TEXT#"${E_TEXT%%[! $'\t']*}"}"
  [[ "$E_SLUG" =~ ^[^[:space:]]+$ ]] || return 2
}

answer_file() {
  local raw l n=0 i k proj="" badh="" base="$TMP" rc st=0 w=0 nw=0 ig=0 lines
  local -a lns=() projs=() ids=() slugs=() texts=() keys=()
  local -A seen=()
  while IFS= read -r raw || [[ -n "$raw" ]]; do
    n=$((n + 1)); l="$(trim "$raw")"
    if [[ "$l" == "=="* ]]; then
      # A header, or a line that set out to be one (`==PATH`, the blank lost):
      # that one ends the project above it, so the answers below it go to no
      # project until a good header, never to the one above (D3).
      if [[ "$l" =~ ^==\ +(.+)$ ]]; then proj="${BASH_REMATCH[1]}"; badh=""
      else
        proj=""; badh="$n"; ig=$((ig + 1))
        printf 'IGNORED LINE %d: not a == PATH header, so the lines below it answer nothing until the next header: %s\n' "$n" "$l"
      fi
      continue
    fi
    board_line "$l" && continue
    rc=0; entry_line "$l" || rc=$?
    [[ $rc -ne 1 ]] || continue
    if [[ $rc -eq 0 && -z "$proj" ]]; then
      k="before any == PATH header"; [[ -z "$badh" ]] || k="below the bad header on line $badh"
      printf 'IGNORED LINE %d: an answer %s: %s\n' "$n" "$k" "$l"
      ig=$((ig + 1)); continue
    fi
    [[ $rc -eq 0 ]] || { printf 'IGNORED LINE %d: %s\n' "$n" "$l"; ig=$((ig + 1)); continue; }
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
