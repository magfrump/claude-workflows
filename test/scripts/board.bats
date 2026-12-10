#!/usr/bin/env bats
# @category slow
# scripts/board.sh, the cross-project board's listing (unit 1) and answer
# commit (unit 2, docs/working/research-2026-11-12-host-board-answer-commit.md;
# unit 3, in place, docs/working/research-2026-11-12-host-board-answer-in-place.md): fixture repos
# under BATS_TEST_TMPDIR, HOME inside it, the registry from BOARD_REGISTRY, and
# a shim for each network tool that leaves a sentinel, which every case checks
# is absent (H3). Design: docs/working/research-2026-11-12-host-board-listing.md.
bats_require_minimum_version 1.5.0

setup() {
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    # shellcheck disable=SC2046  # one variable name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    export HOME="$BATS_TEST_TMPDIR/home" BOARD_REGISTRY="$BATS_TEST_TMPDIR/repos"
    mkdir -p "$HOME"
    export TMPDIR="$BATS_TEST_TMPDIR"
    SENTINEL="$BATS_TEST_TMPDIR/network-called"
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"
    for b in claude curl wget gh; do
        printf '#!/bin/sh\necho "%s $*" >> "%s"\nexit 97\n' "$b" "$SENTINEL" > "$S/$b"; chmod +x "$S/$b"
    done
    export PATH="$S:$PATH"
    BOARD="$REPO_ROOT/scripts/board.sh"
    QS="$REPO_ROOT/scripts/questions.sh"
}

board() {
    run bash "${1:-$BOARD}" "${@:2}"
    [ ! -e "$SENTINEL" ] || { echo "a network tool was called:"; cat "$SENTINEL"; return 1; }
}

commit() { git -C "$1" add -A && git -C "$1" -c user.name=t -c user.email=t@example.invalid commit -qm "${2:-c}"; }

# entry ID SLUG ROUTE STATUS
entry() { printf '\n### %s · %s\n**Needs:** %s · **Opened:** 2026-11-01 · **Status:** %s\n\nWhat now?\n' "$@"; }

# A repo on BRANCH (default main) with a questions doc: Q-001 and Q-002 open
# for the owner, Q-003 ANSWERED but not yet archived, one open watch.
mkrepo() {
    local r="$BATS_TEST_TMPDIR/$1"
    git init -q -b "${2:-main}" "$r"
    ( cd "$r" && bash "$QS" init >/dev/null
      { entry Q-001 pick-a-name 'you: judgment' OPEN; entry Q-002 run-the-paste 'you: terminal' OPEN
        entry Q-003 already-done 'you: judgment' ANSWERED; printf '\nQ-003: [1]\n'; } >> docs/working/questions.md
      w=docs/working/watching.md
      { sed '/^## Closed/,$d' "$w"; entry Q-004 wait-for-release trigger OPEN; printf '\n## Closed\n'; } > "$w.new" && mv "$w.new" "$w"
      bash "$QS" index >/dev/null && bash "$QS" check >/dev/null 2>&1 )
    commit "$r"
    echo "$r" >> "$BOARD_REGISTRY"
}

@test "lists main's open you: entries, the watch count and date, a footer and a run-log line" {
    mkrepo alpha
    board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *"== $BATS_TEST_TMPDIR/alpha"* ]]
    [[ "$output" =~ $'\n'"   main "[0-9]{4}-[0-9]{2}-[0-9]{2}" · 1 open watch"$'\n' ]]
    [[ "$output" == *"Q-001  you: judgment     pick-a-name"* ]]
    [[ "$output" == *"Q-002  you: terminal     run-the-paste"* ]]
    [[ "$output" != *Q-003* && "$output" != *Q-004* ]]
    [[ "$output" == *"1 project, 2 open for you, 0 unreadable or refused; exit 0"* ]]
    [[ "$output" == *"To answer: board.sh answer PROJECT Q-NNN TEXT"* ]]
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" =~ ^[0-9-]+T[0-9:]+Z\ projects=1\ open=2\ unreadable=0\ exit=0$ ]]
}

@test "reads main's commit, not the checked-out branch or the working tree" {
    mkrepo alpha
    r="$BATS_TEST_TMPDIR/alpha"
    git -C "$r" checkout -qb feat
    entry Q-005 branch-only 'you: judgment' OPEN >> "$r/docs/working/questions.md"
    ( cd "$r" && bash "$QS" index >/dev/null ); commit "$r"
    entry Q-006 tree-only 'you: judgment' OPEN >> "$r/docs/working/questions.md"
    board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *Q-001* && "$output" != *Q-005* && "$output" != *Q-006* ]]
}

@test "a repo with no questions doc on main is named, the others still list, and the exit is 1" {
    git init -q -b main "$BATS_TEST_TMPDIR/bare"; echo x > "$BATS_TEST_TMPDIR/bare/f"; commit "$BATS_TEST_TMPDIR/bare"
    # A doc only in the working tree is not on main.
    ( cd "$BATS_TEST_TMPDIR/bare" && bash "$QS" init >/dev/null )
    echo "$BATS_TEST_TMPDIR/bare" >> "$BOARD_REGISTRY"
    mkrepo alpha
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"== $BATS_TEST_TMPDIR/bare"$'\n'"   no questions doc on main: main has no docs/working/questions.md"* ]]
    [[ "$output" == *Q-001* && "$output" == *"2 projects, 2 open for you, 1 unreadable"* ]]
}

@test "questions.sh check failing makes the repo UNREADABLE with its first refusal line" {
    mkrepo alpha
    printf '\n### Q-9 · Bad Heading\n' >> "$BATS_TEST_TMPDIR/alpha/docs/working/questions.md"; commit "$BATS_TEST_TMPDIR/alpha"
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"UNREADABLE (questions.sh check: ✗ questions.md: malformed entry heading: ### Q-9 · Bad Heading)"* ]]
    [[ "$output" != *Q-001* ]]
}

@test "a refusal line followed by a long check output is reported once (FP-175)" {
    # 3000 refusals make about 220 KB of check output after the first one.
    # A pipe into grep -m1 under pipefail lost that match to SIGPIPE 141 and
    # ran the head -n1 fallback too, doubling the line.
    mkrepo alpha
    for i in $(seq 3000); do printf '\n### Q-9 · Bad Heading %d\n' "$i"; done \
        >> "$BATS_TEST_TMPDIR/alpha/docs/working/questions.md"; commit "$BATS_TEST_TMPDIR/alpha"
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"UNREADABLE (questions.sh check: ✗ questions.md: malformed entry heading: ### Q-9 · Bad Heading 1)"* ]]
    [[ "$output" != *"Bad Heading 1"$'\n'* ]]
}

@test "an unknown route is refused by name" {
    mkrepo alpha
    entry Q-007 odd-route 'you: someday' OPEN >> "$BATS_TEST_TMPDIR/alpha/docs/working/questions.md"
    ( cd "$BATS_TEST_TMPDIR/alpha" && bash "$QS" index >/dev/null ); commit "$BATS_TEST_TMPDIR/alpha"
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"UNREADABLE (questions.sh check: ✗ Q-007: invalid route 'you: someday'"* ]]
}

@test "a repo with no main or master by name is refused" {
    mkrepo alpha trunk
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"UNREADABLE: no branch named main or master"* && "$output" != *Q-001* ]]
}

@test "bad registry lines are named by line number; comments and blank lines are skipped" {
    mkdir "$BATS_TEST_TMPDIR/plain"
    printf '# my projects\n\nrelative/path\n%s\n%s\n' "$BATS_TEST_TMPDIR/missing" "$BATS_TEST_TMPDIR/plain" > "$BOARD_REGISTRY"
    board
    [ "$status" -eq 1 ]
    [[ "$output" == *"REGISTRY LINE 3: not an absolute path: relative/path"* ]]
    [[ "$output" == *"REGISTRY LINE 4: not a directory: $BATS_TEST_TMPDIR/missing"* ]]
    [[ "$output" == *"REGISTRY LINE 5: not a git repository (git: "*"): $BATS_TEST_TMPDIR/plain"* ]]
    [[ "$output" == *"the registry $BOARD_REGISTRY lists no project"* && "$output" != *"LINE 1"* ]]
}

@test "no registry, or questions.sh or the lib missing beside the script, refuses the run" {
    board
    [ "$status" -eq 2 ] || { echo "$output"; false; }
    [[ "$output" == *"no registry at $BOARD_REGISTRY"* ]]
    mkrepo alpha
    for a in answer "answer alpha Q-001" "list alpha Q-001 x"; do
        # shellcheck disable=SC2086  # one argument per word
        board "$BOARD" $a
        [ "$status" -eq 2 ] && [[ "$output" == *"usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, board.sh answer-file FILE [--dry-run], or board.sh html [OUT]"* ]] || { echo "$output"; false; }
    done
    board "$BOARD" answer alpha Q1 x
    [ "$status" -eq 2 ] && [[ "$output" == *"not a question ID (Q- and digits): Q1"* ]] || { echo "$output"; false; }
    for gone in questions.sh harness-feedback.py lib/dev-cycle-read.sh; do
        c="$BATS_TEST_TMPDIR/copy-${gone%%[/.]*}"; mkdir -p "$c/lib"
        cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$c/lib/"; rm "$c/$gone"
        board "$c/board.sh"
        [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: $c/$gone is missing"* ]] || { echo "$output"; false; }
    done
}

@test "a board library missing beside the script refuses the listing, the answer, an answers file and the page (exit 2), and writes nothing" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; before="$(git -C "$a" rev-parse main)"
    printf '== alpha\n   Q-001  you: judgment     pick-a-name: [1]\n' > "$BATS_TEST_TMPDIR/answers.txt"
    for gone in lib/board-collect.sh lib/board-answer.sh lib/board-answer-file.sh lib/board-html.py; do
        c="$BATS_TEST_TMPDIR/copy-${gone//[\/.]/-}"; mkdir -p "$c/lib"
        cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
        # The complete copy runs, so the refusal below is the missing file's.
        board "$c/board.sh"
        [ "$status" -eq 0 ] && [[ "$output" == *Q-001* ]] || { echo "$output"; false; }
        rm "$c/$gone"
        for mode in list answer file html; do
            case $mode in
                list) board "$c/board.sh" ;;
                answer) board "$c/board.sh" answer alpha Q-001 '[1]' ;;
                file) board "$c/board.sh" answer-file "$BATS_TEST_TMPDIR/answers.txt" ;;
                html) board "$c/board.sh" html ;;
            esac
            [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: $c/$gone is missing"* ]] || { echo "[$gone/$mode] $output"; false; }
        done
    done
    [ "$(git -C "$a" rev-parse main)" = "$before" ] && [ ! -e "$HOME/board.html" ]
}

@test "the listing's blocks, byte for byte: entries in order, one watch or several, nothing open" {
    mkrepo alpha; mkrepo quiet; q="$BATS_TEST_TMPDIR/quiet"
    # quiet: Q-001 and Q-002 answered, a second watch.
    ( cd "$q" && sed -i 's/^\(\*\*Needs:\*\* you: .* · \*\*Status:\*\*\) OPEN$/\1 ANSWERED/' docs/working/questions.md
      printf '\nQ-001: [1]\nQ-002: done\n' >> docs/working/questions.md
      w=docs/working/watching.md
      { sed '/^## Closed/,$d' "$w"; entry Q-005 wait-for-more deferred OPEN; printf '\n## Closed\n'; } > "$w.new" && mv "$w.new" "$w"
      bash "$QS" index >/dev/null && bash "$QS" check >/dev/null ); commit "$q"
    board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    da="$(git -C "$BATS_TEST_TMPDIR/alpha" log -1 --format=%cd --date=short main)"; dq="$(git -C "$q" log -1 --format=%cd --date=short main)"
    want="$(printf '\n== %s\n   main %s · 1 open watch\n   Q-001  you: judgment     pick-a-name\n   Q-002  you: terminal     run-the-paste\n\n== %s\n   main %s · 2 open watches\n   nothing open for you\n\n2 projects, 2 open for you, 0 unreadable or refused; exit 0' \
        "$BATS_TEST_TMPDIR/alpha" "$da" "$q" "$dq")"
    [[ "$output" == "$want"$'\n'"To answer: "* ]] || { echo "$output"; false; }
}

@test "a read that stops part way shows the project's head and the stop, no partial entries, and counts it unreadable" {
    mkrepo alpha; c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    # check_answer failing in an unmodelled way on the second entry: errexit stops the read after Q-001 was taken.
    printf '%s\n' 'check_answer() { [ "$1" != Q-002 ] || return 7; echo "open $1"; }' >> "$c/lib/dev-cycle-read.sh"
    board "$c/board.sh"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == $'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: the board stopped reading this repo (exit 7)"$'\n\n'"1 project, 0 open for you, 1 unreadable or refused; exit 1"$'\n'* ]] || { echo "$output"; false; }
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" projects=1 open=0 unreadable=1 exit=1" ]]
    # A stop before anything is read still prints the head, and a stop is named whatever its status: 3 is what
    # collect_repo used to return after recording a reason, and a bare command failing with 3 has recorded none.
    for st in 5 3; do
        cp "$REPO_ROOT/scripts/lib/board-collect.sh" "$c/lib/"; printf 'collect_repo() { return %s; }\n' "$st" >> "$c/lib/board-collect.sh"
        board "$c/board.sh"
        [ "$status" -eq 1 ] || { echo "$output"; false; }
        [[ "$output" == $'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: the board stopped reading this repo (exit $st)"$'\n\n'"1 project, 0 open for you, 1 unreadable or refused; exit 1"$'\n'* ]] || { echo "[$st] $output"; false; }
    done
    # The status collect_repo keeps for "reason recorded", from something that recorded none: named too, and on the page.
    cp "$REPO_ROOT/scripts/lib/board-collect.sh" "$c/lib/"; printf '%s\n' 'collect_repo() { return "$RECORDED"; }' >> "$c/lib/board-collect.sh"
    board "$c/board.sh" html "$BATS_TEST_TMPDIR/p.html"
    [ "$status" -eq 1 ] && [[ "$output" == $'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: the board's read of this repo ended with no reason recorded (exit 87)"$'\n'*"1 project, 0 open for you, 1 unreadable or refused; exit 1"$'\n'* ]] || { echo "$output"; false; }
    grep -q '^<p class="alarm">UNREADABLE: the board&#x27;s read of this repo ended with no reason recorded' "$BATS_TEST_TMPDIR/p.html"
    # A reason recorded before the status collect_repo keeps for that is not followed by the stop line.
    cp "$REPO_ROOT/scripts/lib/board-collect.sh" "$c/lib/"; printf '%s\n' 'collect_repo() { rec unreadable "UNREADABLE: why"; return "$RECORDED"; }' >> "$c/lib/board-collect.sh"
    board "$c/board.sh"
    [ "$status" -eq 1 ] && [[ "$output" == $'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: why"$'\n\n'"1 project, "* ]] || { echo "$output"; false; }
}

@test "board.sh calls no LLM and no network tool (the no-LLM guard is armed)" {
    run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" "$REPO_ROOT"/scripts/lib/board-{collect,answer,answer-file}.sh
    [ "$status" -eq 1 ] && [ -z "$output" ] || { echo "$output"; false; }
    # The page's renderer is python: no module that opens a socket or runs a command.
    run grep -nE '^[^#]*\b(socket|urllib\.request|http\.client|subprocess|ftplib|smtplib|os\.system|os\.popen)\b' -- "$REPO_ROOT/scripts/lib/board-html.py"
    [ "$status" -eq 1 ] && [ -z "$output" ] || { echo "$output"; false; }
    printf 'x=1; curl https://example.invalid\n' > "$BATS_TEST_TMPDIR/armed"
    run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -- "$BATS_TEST_TMPDIR/armed"
    [ "$status" -eq 0 ]
    mkrepo alpha
    board
    [ "$status" -eq 0 ]
}

@test "an entry check_answer cannot read lists with the reason under it and makes the repo UNREADABLE, never empty" {
    mkrepo alpha
    printf '\n```\nnever closed\n' >> "$BATS_TEST_TMPDIR/alpha/docs/working/questions.md"; commit "$BATS_TEST_TMPDIR/alpha"
    board
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *$'\n'"   Q-001  you: judgment     pick-a-name"$'\n'"   UNREADABLE Q-001 (check_answer: skip Q-001: the code fence opened at line"* ]] || { echo "$output"; false; }
    [[ "$output" == *$'\n'"   Q-002  you: terminal     run-the-paste"$'\n'"   UNREADABLE Q-002 (check_answer: skip Q-002: the code fence opened at line"* ]] || { echo "$output"; false; }
    # Q-003's ANSWERED is unread too: a skip is never taken for an answer, so it lists.
    [[ "$output" == *$'\n'"   Q-003  you: judgment     already-done"$'\n'"   UNREADABLE Q-003 (check_answer: skip Q-003: "* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 project, 3 open for you, 1 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
}

@test "the run log failing makes the exit 1, and the footer says so" {
    mkrepo alpha
    mkdir -p "$HOME/.local/state"; : > "$HOME/.local/state/claude-board"
    board
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    # Two streams through two scrubs: their order in $output is not fixed.
    [[ "$output" == *"could not append to $HOME/.local/state/claude-board/runs.log"* ]]
    [[ "$output" == *"unreadable or refused; exit 1"* ]]
}

@test "repo config that runs commands never fires, and repo text is scrubbed (installed as executable)" {
    [ -x "$BOARD" ]
    mkrepo alpha
    hit="$BATS_TEST_TMPDIR/config-ran"; printf '#!/bin/sh\ntouch "%s"\n' "$hit" > "$BATS_TEST_TMPDIR/evil"; chmod +x "$BATS_TEST_TMPDIR/evil"
    for k in core.fsmonitor core.pager pager.log gpg.program core.hooksPath; do git -C "$BATS_TEST_TMPDIR/alpha" config "$k" "$BATS_TEST_TMPDIR/evil"; done
    git -C "$BATS_TEST_TMPDIR/alpha" config log.showSignature true
    # Main's tip carries a gpgsig header, so an unhardened `git log` runs gpg.program.
    a="$BATS_TEST_TMPDIR/alpha"; tree="$(git -C "$a" rev-parse 'HEAD^{tree}')"
    sig="$(printf 'tree %s\nparent %s\nauthor t <t@e> 1700000000 +0000\ncommitter t <t@e> 1700000000 +0000\ngpgsig -----BEGIN PGP SIGNATURE-----\n \n abc\n -----END PGP SIGNATURE-----\n\nsigned\n' "$tree" "$(git -C "$a" rev-parse HEAD)" | git -C "$a" hash-object -t commit -w --stdin)"
    git -C "$a" update-ref refs/heads/main "$sig"
    git -C "$a" log -1 --format=%cd >/dev/null 2>&1 || true
    [ -e "$hit" ]; rm -f "$hit"   # the positive control: the planted config does fire unhardened
    mkrepo beta
    printf '\n### Q-8 \033]0;owned\007x\n' >> "$BATS_TEST_TMPDIR/beta/docs/working/questions.md"; commit "$BATS_TEST_TMPDIR/beta"
    run "$BOARD"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *Q-001* && "$output" == *"malformed entry heading: ### Q-8 ]0;ownedx"* ]]
    [[ "$output" != *$'\e'* && "$output" != *$'\a'* ]]
    [ ! -e "$hit" ] && [ ! -e "$SENTINEL" ]
}

# ---- unit 2: board.sh answer, main not checked out (case c1) ----

# offmain NAME: repo NAME (mkrepo) with main checked out nowhere, and the
# owner's identity in a global config the board reads before it hardens.
offmain() { mkrepo "$1"; git -C "$BATS_TEST_TMPDIR/$1" checkout -q -b work; ident; }
ident() {
    unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL EMAIL
    export GIT_CONFIG_GLOBAL="$BATS_TEST_TMPDIR/gitconfig"
    printf '[user]\n\tname = Owner\n\temail = owner@example.invalid\n' > "$GIT_CONFIG_GLOBAL"
}
# ans REPO ARGS...: board.sh answer REPO ARGS..., main's commit kept in BEFORE.
ans() { BEFORE="$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main)"; board "$BOARD" answer "$@"; }
# refused REPO WHY: not written, the reason and the line printed, main unchanged (H2).
refused() {
    [ "$status" -eq 1 ] && [[ "$output" == *"NOT WRITTEN to $1: $2"*"Paste this into that repo's session instead:"$'\n'"Q-0"* ]] \
        && [ "$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main)" = "$BEFORE" ] || { echo "want: $2"; echo "$output"; false; }
}

@test "answer writes one answers-class commit on main that the cycle's readers read" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    ans alpha Q-001 '[1] — keep it'
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    day="$(date +%Y-%m-%d)"
    [[ "$output" == *"WRITTEN to $a: Q-001 · pick-a-name on main at "*$'\n'"Q-001: [1] — keep it (owner, board $day)"$'\n'"The cycle's reader reads it as keep."* ]]
    [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ]
    [ "$(git -C "$a" log -1 --format='%an <%ae>|%cn|%s' main)" = "Owner <owner@example.invalid>|Owner|docs(questions): answer Q-001 from the board" ]
    # Exactly the two lines; the checked-out branch and working tree untouched.
    run git -C "$a" diff -U0 "$BEFORE" main
    [[ "$output" == *$'\n''-**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN'$'\n''+**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** ANSWERED'$'\n'"+Q-001: [1] — keep it (owner, board $day)" ]] || { echo "$output"; false; }
    [ "$(git -C "$a" diff --numstat "$BEFORE" main)" = "2	1	docs/working/questions.md" ]
    [ "$(git -C "$a" symbolic-ref HEAD)" = refs/heads/work ] && [ -z "$(git -C "$a" status --porcelain)" ]
    # The cycle's view: check_answer on main, and --main-log's answers class.
    run bash -c 'cd "$1" && source "$2/scripts/lib/dev-cycle-read.sh" && resolve_main && check_answer Q-001' _ "$a" "$REPO_ROOT"
    [ "$output" = "keep Q-001" ] || { echo "$output"; false; }
    run bash -c 'cd "$1" && bash "$2/scripts/build-loop.sh" --main-log "$3"' _ "$a" "$REPO_ROOT" "$BEFORE"
    [[ "$output" == *"answers $(git -C "$a" rev-parse main) docs(questions): answer Q-001 from the board"* ]] || { echo "$output"; false; }
    # The listing no longer shows it; a second answer is refused.
    board
    [[ "$output" != *Q-001* && "$output" == *Q-002* ]] || { echo "$output"; false; }
    ans alpha Q-001 '[2]'; refused alpha "Q-001 is already ANSWERED on main"
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" answer Q-001 written"*" answer Q-001 printed"* ]]
}

@test "an entry the owner's answers file answers is off the listing, and answer names the file (brief 2026-11-20-answers-file-route)" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    git -C "$a" checkout -q main && mkdir -p "$a/docs/human-author" && printf 'Q-001: [1]\n' > "$a/docs/human-author/answers-x.txt"
    commit "$a"; git -C "$a" checkout -q work
    board
    [[ "$output" != *Q-001* && "$output" == *Q-002* ]] || { echo "$output"; false; }
    ans alpha Q-001 '[2]'; refused alpha "Q-001 is already answered by the owner's answers file docs/human-author/answers-x.txt:1 on main"
    # A prose line there is no option: the board records one, and the recorded option is what the cycle reads.
    git -C "$a" checkout -q main && printf 'Q-002: let me think about it\n' >> "$a/docs/human-author/answers-x.txt"; commit "$a"; git -C "$a" checkout -q work
    ans alpha Q-002 '[1]'
    [ "$status" -eq 0 ] && [[ "$output" == *"The cycle's reader reads it as keep."* ]] || { echo "$output"; false; }
}

# Brief 2026-12-02-check-answer-callers (unit B of docs/working/research-2026-12-02-check-answer-follow-ups.md).
@test "an entry whose answers files disagree lists with the reason under it; the project's other entries still list and the run's alarm stays" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"; f="$BATS_TEST_TMPDIR/answers.txt"
    git -C "$a" checkout -q main && mkdir -p "$a/docs/human-author"
    printf 'Q-001: [1]\n' > "$a/docs/human-author/answers-a.txt"; printf 'Q-001: [2]\n' > "$a/docs/human-author/answers-b.txt"
    commit "$a"; git -C "$a" checkout -q work
    why="Q-001: docs/human-author/answers-a.txt:1 reads keep but docs/human-author/answers-b.txt:1 reads drop"
    board "$BOARD" html "$BATS_TEST_TMPDIR/p.html"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *$'\n'"   Q-001  you: judgment     pick-a-name"$'\n'"   UNREADABLE Q-001 (check_answer: skip $why)"$'\n'"   Q-002  you: terminal     run-the-paste"$'\n'* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 project, 2 open for you, 1 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
    grep -q '^<p class="alarm">UNREADABLE Q-001 (check_answer: skip Q-001: ' "$BATS_TEST_TMPDIR/p.html"
    grep -q '<code>Q-001</code>' "$BATS_TEST_TMPDIR/p.html" && grep -q '<code>Q-002</code>' "$BATS_TEST_TMPDIR/p.html"
    # The row shown can only be refused (FP-199), with the same reason, by answer and by answer-file reading the saved listing.
    printf '%s\n' "$output" | sed 's/pick-a-name$/pick-a-name: [1]/' > "$f"
    ans alpha Q-001 '[1]'; refused alpha "$why"
    af "$f"
    [ "$status" -eq 1 ] && [[ "$output" == *"NOT WRITTEN to $a: $why"* && "$output" != *IGNORED* ]] && still alpha || { echo "$output"; false; }
}

@test "a skip reason holding a run of = does not end answer-file's reading of the project: the entries below it are still answered" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"; f="$BATS_TEST_TMPDIR/answers.txt"
    git -C "$a" checkout -q main && mkdir -p "$a/docs/human-author" && printf 'Q-009: x\n' > "$a/docs/human-author/answers-a===b.txt"
    # Q-002 opened after the file's date, so it alone reads no unreadable file; Q-001 and Q-003 list with the reason.
    sed -i '/### Q-002/,/Opened/ s/2026-11-01/2099-01-01/' "$a/docs/working/questions.md"; commit "$a"; git -C "$a" checkout -q work
    board
    [[ "$output" == *$'\n'"   UNREADABLE Q-003 (check_answer: skip Q-003: "*"answers-a= = =b.txt is not an allowed path form)"$'\n'"   Q-002  you: terminal     run-the-paste"$'\n'* ]] || { echo "$output"; false; }
    [[ "$output" == *"UNREADABLE Q-001 (check_answer: skip Q-001: "*"answers-a= = =b.txt is not"* ]] || { echo "$output"; false; }
    ! grep -q '^   UNREADABLE.*==' <<< "$output" || { echo "$output"; false; }
    printf '%s\n' "$output" | sed 's/run-the-paste$/run-the-paste: [1]/' > "$f"
    af "$f"
    [[ "$output" == *"WRITTEN to $a: Q-002 · run-the-paste on main"* && "$output" != *IGNORED* ]] || { echo "$output"; false; }
}

@test "answer reads an answers-file result through answer_word: a skip whose text holds ' Q-NNN from ' keeps the skip's reason" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    git -C "$a" checkout -q main && mkdir -p "$a/docs/human-author"
    printf 'Q-001: [2]\n' > "$a/docs/human-author/answers- Q-001 from z.txt"
    commit "$a"; git -C "$a" checkout -q work
    # A file name the reader refuses is a skip naming it; a glob on " Q-001 from " took that skip for an
    # answers file's answer, and printed "already answered by the owner's answers file z.txt is not ...".
    ans alpha Q-001 '[1]'; refused alpha "Q-001: an answers file on or after its Opened: date cannot be read: docs/human-author/answers- Q-001 from z.txt is not an allowed path form"
}

@test "answer refuses after making its commit, main unmoved, when a bare answers-file line's next line is another option" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    git -C "$a" checkout -q main && mkdir -p "$a/docs/human-author" && printf 'Q-001:\n[2]\n' > "$a/docs/human-author/answers-x.txt"
    commit "$a"; git -C "$a" checkout -q work
    # The pre-check reads the bare line as prose (unrecognized ... from), so only the check on the new commit can refuse.
    ans alpha Q-001 '[1]'
    refused alpha "the cycle's reader does not read the new commit as this answer (skip Q-001: its entry in docs/working/questions.md reads keep but docs/human-author/answers-x.txt:1, a bare Q-001: line, has drop on its next line)"
    # The option on the next line is written.
    ans alpha Q-001 '[2]'
    [ "$status" -eq 0 ] && [[ "$output" == *"The cycle's reader reads it as drop."* ]] || { echo "$output"; false; }
}

@test "answer prints the line instead, and moves nothing, for each case it cannot write safely" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    ans alpha Q-001 $'two\nlines'; refused alpha "the answer is more than one line"
    ans alpha Q-001 $'bell\a'; refused alpha "the answer is not plain UTF-8 text"
    ans alpha Q-001 '   '; refused alpha "the answer is empty"
    ans alpha Q-099 x; refused alpha "Q-099: no such entry"
    ans alpha Q-003 x; refused alpha "Q-003 is already ANSWERED on main"
    ans alpha Q-004 x; refused alpha "Q-004 is a watch in watching.md"
    board "$BOARD" answer nowhere Q-001 x
    [ "$status" -eq 1 ] && [[ "$output" == *"NOT WRITTEN to nowhere: no registry line is nowhere"* ]] || { echo "$output"; false; }
    GIT_CONFIG_GLOBAL=/dev/null ans alpha Q-001 x; refused alpha "git knows no identity for you"
    # A worktree rebasing main, or bisecting from it.
    git -C "$a" worktree add -q --detach "$BATS_TEST_TMPDIR/wt2"
    g="$(git -C "$BATS_TEST_TMPDIR/wt2" rev-parse --absolute-git-dir)"
    mkdir "$g/rebase-merge"; echo refs/heads/main > "$g/rebase-merge/head-name"
    ans alpha Q-001 x; refused alpha "a worktree is rebasing main"
    rm -r "$g/rebase-merge"; echo main > "$g/BISECT_START"
    ans alpha Q-001 x; refused alpha "a worktree is bisecting from main"
    rm "$g/BISECT_START"
    # Duplicated and fenced entries, and a CR, each committed to main.
    for k in dup fence cr; do
        git -C "$a" checkout -q main
        case $k in
            dup) entry Q-001 again 'you: judgment' OPEN >> "$a/docs/working/questions.md"; want="UNREADABLE (questions.sh check: ✗ duplicate id: Q-001)" ;;
            fence) printf '\n```\n### Q-005 · fenced\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n```\n' >> "$a/docs/working/questions.md"; want="Q-005: line 53 of docs/working/questions.md is a question heading inside a code fence" ;;
            cr) printf 'tail\r\n' >> "$a/docs/working/questions.md"; want="docs/working/questions.md holds a carriage return" ;;
        esac
        ( cd "$a" && bash "$QS" index >/dev/null 2>&1 || true ); commit "$a"; git -C "$a" checkout -q work
        ans alpha "$([[ $k == fence ]] && echo Q-005 || echo Q-001)" x; refused alpha "$want"
        git -C "$a" update-ref refs/heads/main main~1
    done
}

@test "a symlink in the git directory refuses the write, and nothing lands through it" {
    for k in reflog heads fanout packed; do
        rm -rf "$BATS_TEST_TMPDIR/alpha" "$BATS_TEST_TMPDIR/out"; : > "$BOARD_REGISTRY"; mkdir "$BATS_TEST_TMPDIR/out"
        offmain alpha; c="$BATS_TEST_TMPDIR/alpha/.git"
        case $k in
            reflog) mv "$c/logs/refs/heads/main" "$BATS_TEST_TMPDIR/out/log"; ln -s "$BATS_TEST_TMPDIR/out/log" "$c/logs/refs/heads/main"; want="logs/refs/heads/main" ;;
            heads) mv "$c/refs/heads" "$BATS_TEST_TMPDIR/out/heads"; ln -s "$BATS_TEST_TMPDIR/out/heads" "$c/refs/heads"; want="refs/heads" ;;
            # The fixture may already hold objects/ab (an object hash starting ab
            # varies with commit times), and ln into a directory links inside it,
            # so always move the directory out, as reflog and heads do.
            fanout) mkdir -p "$c/objects/ab"; mv "$c/objects/ab" "$BATS_TEST_TMPDIR/out/ab"; ln -s "$BATS_TEST_TMPDIR/out/ab" "$c/objects/ab"; want="objects/ab" ;;
            packed) git -C "$c/.." pack-refs --all; mv "$c/packed-refs" "$BATS_TEST_TMPDIR/out/p"; ln -s "$BATS_TEST_TMPDIR/out/p" "$c/packed-refs"; want="packed-refs" ;;
        esac
        [ -L "$c/$want" ] || { echo "$k: setup did not plant a symlink at $want"; false; }
        # Epoch times, not ls's default: that prints a time of day only for an
        # mtime in the last six months and not in the future, so a clock that
        # steps back (seen under WSL2) turned an unchanged entry's "13:17" into
        # "2026"; and it hides a write within the minute. The three listing
        # pairs in this file share this style.
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" > "$BATS_TEST_TMPDIR/out.before"
        ans alpha Q-001 x; refused alpha "$want in the git directory is a symlink or leaves it"
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" | cmp -s - "$BATS_TEST_TMPDIR/out.before" || { echo "$k: a write landed outside"; false; }
    done
}

@test "planted hooks and a local core.hooksPath do not fire on the write" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"; hit="$BATS_TEST_TMPDIR/hook-ran"; hd="$a/.git/hooks"
    mkdir "$BATS_TEST_TMPDIR/hk"
    for h in reference-transaction post-index-change; do
        printf '#!/bin/sh\necho %s >> "%s"\n' "$h" "$hit" > "$hd/$h"; cp "$hd/$h" "$BATS_TEST_TMPDIR/hk/$h"
        chmod +x "$hd/$h" "$BATS_TEST_TMPDIR/hk/$h"
    done
    # The positive controls: unhardened, the board's own plumbing (a ref update,
    # an index write) fires each planted hook, from .git and from core.hooksPath.
    ctl() {
        git -C "$a" update-ref refs/heads/probe main && git -C "$a" update-ref -d refs/heads/probe
        GIT_INDEX_FILE="$BATS_TEST_TMPDIR/ctl-index" git -C "$a" read-tree main
        grep -qx reference-transaction "$hit" && grep -qx post-index-change "$hit" && rm "$hit"
    }
    ctl
    git -C "$a" config core.hooksPath "$BATS_TEST_TMPDIR/hk"; rm "$hd/reference-transaction" "$hd/post-index-change"
    ctl
    ans alpha Q-002 '[1]'
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ] && [ ! -e "$hit" ]
}

@test "a compare-and-swap lost to a racing commit on main refuses and leaves main where the race put it" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    # A git shim that moves main just before the board's own update-ref.
    real="$(command -v git)"; g="$BATS_TEST_TMPDIR/gitshim"; mkdir "$g"
    printf '#!/bin/sh\ncase "$*" in *"update-ref -m board: answer"*) "%s" -C "%s" -c user.name=r -c user.email=r@e commit-tree -p main -m race "main^{tree}" | xargs "%s" -C "%s" update-ref refs/heads/main ;; esac\nexec "%s" "$@"\n' \
        "$real" "$a" "$real" "$a" "$real" > "$g/git"; chmod +x "$g/git"
    BEFORE="$(git -C "$a" rev-parse main)"
    PATH="$g:$PATH" board "$BOARD" answer alpha Q-001 '[1]'
    [ "$status" -eq 1 ] && [[ "$output" == *"NOT WRITTEN to alpha: main moved while the board wrote (compare-and-swap lost)"* ]] || { echo "$output"; false; }
    [ "$(git -C "$a" log -1 --format=%s main)" = race ] && [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ]
}

@test "repository shapes the checks do not model refuse: a bare HEAD on main, a slash in the branch, a reftable, config hooks" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    git -C "$a" config hook.x.command "touch $BATS_TEST_TMPDIR/ran"
    ans alpha Q-001 x; refused alpha "the repository's git config defines hooks (hook.*)"
    git -C "$a" config --unset hook.x.command
    # A git that knows the reftable extension (2.45 on) refuses a format-0
    # repository that names it, so where this repository's refs can migrate
    # (git 2.48 on, as it has reflogs) they move to a reftable for real; a git
    # older than 2.45 takes the extension in config as it is. Any git between
    # fails here, loudly.
    if git -C "$a" refs migrate --ref-format=reftable --dry-run > /dev/null 2>&1; then
        git -C "$a" refs migrate --ref-format=reftable
        ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
        git -C "$a" refs migrate --ref-format=files
    else
        git -C "$a" config extensions.refStorage reftable
        ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
        git -C "$a" config --unset extensions.refStorage
    fi
    mkdir -p "$a/.git/reftable"
    ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
    rm -r "$a/.git/reftable"
    # origin/HEAD naming dev/main makes that the default branch.
    git -C "$a" branch -q dev/main main; git -C "$a" update-ref refs/remotes/origin/dev/main main
    git -C "$a" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/dev/main
    ans alpha Q-001 x; refused alpha "the branch name dev/main holds a slash"
    : > "$BOARD_REGISTRY"; git clone -q --bare "$a" "$BATS_TEST_TMPDIR/bare.git"; echo "$BATS_TEST_TMPDIR/bare.git" >> "$BOARD_REGISTRY"
    git -C "$BATS_TEST_TMPDIR/bare.git" symbolic-ref HEAD refs/heads/main
    BEFORE="$(git -C "$BATS_TEST_TMPDIR/bare.git" rev-parse main)"; board "$BOARD" answer bare.git Q-001 x; refused bare.git "the bare repository's HEAD names main"
    [ ! -e "$BATS_TEST_TMPDIR/ran" ]
}

@test "an answer with backslashes and quotes is written byte for byte" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"
    ans alpha Q-001 '[2] use C:\temp\n "as is" & $HOME'
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    run git -C "$a" show main:docs/working/questions.md
    [[ "$output" == *$'\n''Q-001: [2] use C:\temp\n "as is" & $HOME (owner, board '* ]] || { echo "$output"; false; }
}

# ---- unit 3: board.sh answer, main checked out in worktree W (case c2) ----

# onmain NAME [wt]: repo NAME with main checked out in it, or (wt) in a linked
# worktree $BATS_TEST_TMPDIR/wt while NAME has another branch; sets W, R (W
# resolved, as the board prints it) and F (W's questions.md).
onmain() {
    if [ "${2:-}" = wt ]; then offmain "$1"; git -C "$BATS_TEST_TMPDIR/$1" worktree add -q "$BATS_TEST_TMPDIR/wt" main; W="$BATS_TEST_TMPDIR/wt"
    else mkrepo "$1"; ident; W="$BATS_TEST_TMPDIR/$1"; fi
    R="$(realpath "$W")"; F="$W/docs/working/questions.md"
}
# inplace: main, W's index entry and W's file all hold main's new questions.md.
inplace() {
    local b; b="$(git -C "$W" rev-parse main:docs/working/questions.md)"
    [ "$(git -C "$W" rev-parse main~1)" = "$BEFORE" ] && git -C "$W" show main:docs/working/questions.md | cmp -s - "$F" \
        && [ "$(git -C "$W" ls-files -s docs/working/questions.md)" = "100644 $b 0	docs/working/questions.md" ] || { echo "not in place"; false; }
}
# notemp DIR: no temp file of the board's is left in DIR.
notemp() { local x; for x in "$1"/.questions.*; do [ ! -e "$x" ] || return 1; done; }

@test "answer writes in place when main is checked out and its questions.md is clean" {
    for shape in main wt; do
        rm -rf "$BATS_TEST_TMPDIR/alpha" "$BATS_TEST_TMPDIR/wt" "$BATS_TEST_TMPDIR/hook-ran"; : > "$BOARD_REGISTRY"
        onmain alpha "$shape"; a="$BATS_TEST_TMPDIR/alpha"
        # An index hook planted in the repo never fires (hardened update-index).
        h="$a/.git/hooks/post-index-change"; printf '#!/bin/sh\ntouch "%s"\n' "$BATS_TEST_TMPDIR/hook-ran" > "$h"; chmod +x "$h"
        # Another file's edit in W is left as it is.
        [ "$shape" = main ] || echo edit >> "$W/docs/working/questions-archive.md"
        ans alpha Q-001 '[1] yes'
        [ "$status" -eq 0 ] || { echo "$shape: $output"; false; }
        [[ "$output" == *"WRITTEN to $a: Q-001 · pick-a-name on main at "*"Its checkout $R has it too: that one index entry and file were replaced, nothing else there."* ]] || { echo "$output"; false; }
        inplace
        if [ "$shape" = main ]; then [ -z "$(git -C "$W" status --porcelain)" ]
        else [ "$(git -C "$W" status --porcelain)" = " M docs/working/questions-archive.md" ] && [ -z "$(git -C "$a" status --porcelain)" ]; fi
        [ ! -e "$BATS_TEST_TMPDIR/hook-ran" ] && notemp "$W/docs/working"
        run bash -c 'cd "$1" && source "$2/scripts/lib/dev-cycle-read.sh" && resolve_main && check_answer Q-001' _ "$a" "$REPO_ROOT"
        [ "$output" = "keep Q-001" ] || { echo "$output"; false; }
        run bash -c 'cd "$1" && bash "$2/scripts/build-loop.sh" --main-log "$3"' _ "$a" "$REPO_ROOT" "$BEFORE"
        [[ "$output" == *"answers $(git -C "$a" rev-parse main) docs(questions): answer Q-001 from the board"* ]] || { echo "$output"; false; }
    done
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" answer Q-001 written in place"* ]]
}

@test "in place, a modified questions.md, a staged change or index flag, a merge under way or a symlinked docs/ or file refuses and changes nothing" {
    onmain alpha; a="$BATS_TEST_TMPDIR/alpha"; cp "$F" "$BATS_TEST_TMPDIR/orig"
    echo "a session's edit" >> "$F"; cp "$F" "$BATS_TEST_TMPDIR/dirty"
    ans alpha Q-001 x; refused alpha "docs/working/questions.md in main's checkout $R is modified"
    cmp -s "$F" "$BATS_TEST_TMPDIR/dirty"
    git -C "$a" add docs/working/questions.md; cp "$BATS_TEST_TMPDIR/orig" "$F"
    ans alpha Q-001 x; refused alpha "docs/working/questions.md in main's checkout $R has a staged change"
    git -C "$a" reset -q
    git -C "$a" rev-parse main > "$a/.git/MERGE_HEAD"
    ans alpha Q-001 x; refused alpha "main's checkout $R is in the middle of a merge, cherry-pick, revert, rebase or bisect (MERGE_HEAD)"
    rm "$a/.git/MERGE_HEAD"
    for fl in skip-worktree assume-unchanged; do
        git -C "$a" update-index "--$fl" docs/working/questions.md
        ans alpha Q-001 x; refused alpha "docs/working/questions.md in main's checkout $R has a staged change or an index flag"
        git -C "$a" update-index "--no-$fl" docs/working/questions.md
    done
    mv "$F" "$BATS_TEST_TMPDIR/qlink"; ln -s "$BATS_TEST_TMPDIR/qlink" "$F"
    ans alpha Q-001 x; refused alpha "docs/working/questions.md in main's checkout $R is a symlink"
    cmp -s "$BATS_TEST_TMPDIR/qlink" "$BATS_TEST_TMPDIR/orig"; rm "$F"; mv "$BATS_TEST_TMPDIR/qlink" "$F"
    for l in docs docs/working; do
        rm -rf "$BATS_TEST_TMPDIR/out"; mkdir "$BATS_TEST_TMPDIR/out"; mv "$a/$l" "$BATS_TEST_TMPDIR/out/d"; ln -s "$BATS_TEST_TMPDIR/out/d" "$a/$l"
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" > "$BATS_TEST_TMPDIR/out.before"
        ans alpha Q-001 x; refused alpha "$l in main's checkout $R is a symlink"
        q="$BATS_TEST_TMPDIR/out/d/questions.md"; [ "$l" = docs/working ] || q="$BATS_TEST_TMPDIR/out/d/working/questions.md"
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" | cmp -s - "$BATS_TEST_TMPDIR/out.before" && cmp -s "$q" "$BATS_TEST_TMPDIR/orig" || { echo "$l: a write landed outside"; false; }
        rm "$a/$l"; mv "$BATS_TEST_TMPDIR/out/d" "$a/$l"
    done
    # The control: with each cause undone, the same answer writes.
    ans alpha Q-001 x; [ "$status" -eq 0 ] || { echo "the clean control: $output"; false; }
}

@test "in place, a symlink at W's .git, git dir, index or HEAD reflog refuses, and nothing lands through it" {
    # link PATH: PATH moved outside and replaced by a symlink to it.
    link() { mv "$1" "$BATS_TEST_TMPDIR/out/x"; ln -s "$BATS_TEST_TMPDIR/out/x" "$1"; }
    for k in gitfile wtdir wtindex wtlog index log; do
        rm -rf "$BATS_TEST_TMPDIR/alpha" "$BATS_TEST_TMPDIR/wt" "$BATS_TEST_TMPDIR/out"; : > "$BOARD_REGISTRY"; mkdir "$BATS_TEST_TMPDIR/out"
        case $k in gitfile|wt*) onmain alpha wt ;; *) onmain alpha ;; esac
        c="$BATS_TEST_TMPDIR/alpha/.git"
        case $k in
            gitfile) link "$W/.git"; want=".git in main's checkout $R is a symlink" ;;
            wtdir) link "$c/worktrees/wt"; want="a worktree's git directory or rebase state cannot be read" ;;
            wtindex) link "$c/worktrees/wt/index"; want="worktrees/wt/index in the git directory is a symlink" ;;
            wtlog) link "$c/worktrees/wt/logs/HEAD"; want="worktrees/wt/logs/HEAD in the git directory is a symlink" ;;
            index) link "$c/index"; want="index in the git directory is a symlink" ;;
            log) link "$c/logs/HEAD"; want="logs/HEAD in the git directory is a symlink" ;;
        esac
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" > "$BATS_TEST_TMPDIR/out.before"
        ans alpha Q-001 x; refused alpha "$want"
        ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" | cmp -s - "$BATS_TEST_TMPDIR/out.before" || { echo "$k: a write landed outside"; false; }
    done
}

@test "in place, a file write that fails after main moved says main has the answer and names the repair (exit 3)" {
    onmain alpha; a="$BATS_TEST_TMPDIR/alpha"; cp "$F" "$BATS_TEST_TMPDIR/orig"
    # An mv that fails for the questions file only; any other mv runs as usual.
    m="$BATS_TEST_TMPDIR/mvshim"; mkdir "$m"
    printf '#!/bin/sh\ncase "$*" in *docs/working/questions.md) exit 1 ;; esac\nexec "%s" "$@"\n' "$(command -v mv)" > "$m/mv"; chmod +x "$m/mv"
    BEFORE="$(git -C "$a" rev-parse main)"
    PATH="$m:$PATH" board "$BOARD" answer alpha Q-001 '[1]'
    [ "$status" -eq 3 ] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $a on main, but its checkout $R is behind: its file could not be replaced"* ]] || { echo "$output"; false; }
    [[ "$output" == *"  git -C $R checkout HEAD -- docs/working/questions.md"* && "$output" != *"NOT WRITTEN"* ]] || { echo "$output"; false; }
    [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ] && cmp -s "$F" "$BATS_TEST_TMPDIR/orig" && notemp "$a/docs/working"
    # The printed repair brings the checkout level: in place, and clean.
    git -C "$R" checkout HEAD -- docs/working/questions.md
    inplace && [ -z "$(git -C "$a" status --porcelain)" ]
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" answer Q-001 written, checkout behind"* ]]
    # An index update that fails (a session holds index.lock): the same report,
    # and the same repair brings index and file level.
    : > "$a/.git/index.lock"; BEFORE="$(git -C "$a" rev-parse main)"
    board "$BOARD" answer alpha Q-002 '[1]'
    [ "$status" -eq 3 ] && [[ "$output" == *"WRITTEN to $a on main, but its checkout $R is behind: its index entry could not be updated"* ]] || { echo "$output"; false; }
    rm "$a/.git/index.lock"; git -C "$R" checkout HEAD -- docs/working/questions.md
    inplace && [ -z "$(git -C "$a" status --porcelain)" ]
}

@test "in place, a clean filter in the repo never runs, though writing W's index re-checks racily clean entries" {
    onmain alpha; a="$BATS_TEST_TMPDIR/alpha"; hit="$BATS_TEST_TMPDIR/filter-ran"
    # Main checked out in the registry line itself, so the board's cwd is W; every
    # other entry racily clean for good (its file's mtime ahead of any index write).
    touch -d '+1 hour' "$a/docs/working/questions-archive.md" "$a/docs/working/watching.md"
    git -C "$a" update-index --refresh >/dev/null
    printf '#!/bin/sh\ntouch "%s"\ncat\n' "$hit" > "$BATS_TEST_TMPDIR/flt"; chmod +x "$BATS_TEST_TMPDIR/flt"
    git -C "$a" config filter.x.clean "$BATS_TEST_TMPDIR/flt"; echo '* filter=x' > "$a/.git/info/attributes"
    ans alpha Q-001 '[1]'
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    inplace && [ ! -e "$hit" ]
    # The positive control: an index write in W, unhardened, runs the filter.
    git -C "$a" update-index --cacheinfo "100644,$(git -C "$a" rev-parse main:docs/working/questions.md),docs/working/questions.md"
    [ -e "$hit" ]
}

# ---- the feedback and weekly lines (docs/working/research-2026-11-20-board-pending-feedback.md) ----

# hfile PATH PROJECT ID...: a feedback file that passes check, one entry per ID.
hfile() {
    local f="$1" p="$2" id; shift 2
    mkdir -p "${f%/*}"; printf '# Harness feedback\n\nProject: %s\n' "$p" > "$f"
    for id in "$@"; do
        printf '\n### %s · slug-%s\n**Feature:** pr-prep · **Date:** 2026-11-01 · **Verdict:** fails\n\n- **Context:** c\n- **Expected:** e\n- **Observed:** o\n- **Evidence:** v\n' "$id" "${id#F-}" >> "$f"
    done
}
# mkcw: the harness repo (ingest's marker and the script on main) as "cw".
mkcw() {
    mkrepo cw; CW="$BATS_TEST_TMPDIR/cw"
    mkdir -p "$CW/guides" "$CW/scripts"; echo g > "$CW/guides/harness-feedback.md"; echo s > "$CW/scripts/harness-feedback.py"
    commit "$CW"
}
# fbline REPO: the line under REPO's block that starts "feedback" ("" for none).
fbline() { printf '%s\n' "$output" | awk -v h="== $BATS_TEST_TMPDIR/$1" '$0 == h { f = 1; next } /^== / { f = 0 } f && /^   feedback/ { sub(/^   /, ""); print }'; }

@test "feedback: entries not on the harness repo's main are counted with the ingest command; then all copied; none without a file" {
    mkcw; mkrepo beta; mkrepo gamma
    hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001 F-002 F-003; commit "$BATS_TEST_TMPDIR/beta"
    hfile "$CW/docs/working/feedback/beta.md" beta F-001; commit "$CW"
    board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    l="$(fbline beta)"
    [[ "$l" == "feedback: 2 not copied (F-002 to F-003): cd $CW && ~/.claude/scripts/harness-feedback.py ingest "*"/beta/docs/harness-feedback.md" ]] || { echo "$output"; false; }
    # Right after the main line; no line for a repo with no file or for the harness repo itself.
    [[ "$output" == *"open watch"$'\n'"   $l"$'\n'* ]]
    [ -z "$(fbline gamma)" ] && [ -z "$(fbline cw)" ]
    # The harness's own file, through a symlinked registry line, is never compared with itself.
    hfile "$CW/docs/harness-feedback.md" cw F-001; commit "$CW"; ln -s cw "$BATS_TEST_TMPDIR/cw-link"; echo "$BATS_TEST_TMPDIR/cw-link" >> "$BOARD_REGISTRY"
    board; [ -z "$(fbline cw)" ] && [ -z "$(fbline cw-link)" ] && [[ "$(fbline beta)" == "feedback: 2 not copied"* ]] || { echo "$output"; false; }
    # A copy only in the harness repo's working tree is not on main yet.
    cp "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" "$CW/docs/working/feedback/beta.md"
    board; [[ "$(fbline beta)" == "feedback: 2 not copied"* ]]
    commit "$CW"; board
    [ "$status" -eq 0 ] && [ "$(fbline beta)" = "feedback: 3 entries, all copied" ] || { echo "$output"; false; }
    # An edited bullet keeps the signature: counted as changed, command kept.
    sed -i 's/^- \*\*Observed:\*\* o$/- **Observed:** o, rechecked/' "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"; commit "$BATS_TEST_TMPDIR/beta"
    board; [[ "$(fbline beta)" == "feedback: 3 changed (F-001 to F-003): cd $CW && "* ]] || { echo "$output"; false; }
}

@test "feedback: a project file failing check is UNREADABLE with its first problem, the questions still list, exit 1" {
    mkcw; mkrepo beta
    hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001
    sed -i '/^Project:/d' "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"; commit "$BATS_TEST_TMPDIR/beta"
    board
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [ "$(fbline beta)" = "feedback UNREADABLE: docs/harness-feedback.md: preamble: no 'Project: NAME' line before the first entry" ] || { echo "$output"; false; }
    [[ "$output" == *"Q-001"*"2 projects, 4 open for you, 1 unreadable or refused; exit 1"* ]]
    # A symlink there is refused by main_entry, never read.
    rm "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"; ln -s /etc/passwd "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"; commit "$BATS_TEST_TMPDIR/beta"
    board
    [ "$status" -eq 1 ] && [ "$(fbline beta)" = "feedback UNREADABLE: docs/harness-feedback.md is not a regular file on the default branch" ] || { echo "$output"; false; }
}

@test "feedback: a changed signature or a stored copy under another file name withholds the command (the other states: harness-feedback.bats)" {
    mkcw; mkrepo beta; b="$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"
    hfile "$b" beta F-001 F-002; commit "$BATS_TEST_TMPDIR/beta"
    hfile "$CW/docs/working/feedback/beta.md" beta F-001; sed -i 's/slug-001/renamed-slug/' "$CW/docs/working/feedback/beta.md"; commit "$CW"
    board
    [ "$status" -eq 0 ] && [ "$(fbline beta)" = "feedback: F-001 differs from the stored copy docs/working/feedback/beta.md; no command: ingest would refuse it" ] || { echo "$output"; false; }
    # The renamed project: stored with this Project line, but under the old file name.
    git -C "$CW" mv docs/working/feedback/beta.md docs/working/feedback/old-name.md; hfile "$CW/docs/working/feedback/old-name.md" beta F-001; commit "$CW"
    board
    [ "$(fbline beta)" = "feedback: 1 not copied (F-002); no command: its stored copy is docs/working/feedback/old-name.md, not docs/working/feedback/beta.md, so ingest refuses until it is renamed" ] || { echo "$output"; false; }
}

@test "feedback: a stored copy failing check, or two with one Project, or a non-file there, is NOT COMPARED on every project, exit 1" {
    mkcw; mkrepo beta; mkrepo delta
    hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001; commit "$BATS_TEST_TMPDIR/beta"
    hfile "$BATS_TEST_TMPDIR/delta/docs/harness-feedback.md" delta F-001; commit "$BATS_TEST_TMPDIR/delta"
    hfile "$CW/docs/working/feedback/x.md" x F-001; sed -i '/^### /s/·/-/' "$CW/docs/working/feedback/x.md"; commit "$CW"
    board
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    for r in beta delta; do [[ "$(fbline "$r")" == "feedback NOT COMPARED: the stored copy docs/working/feedback/x.md: line 5: an entry heading must be"* ]] || { echo "$output"; false; }; done
    [[ "$output" == *"3 projects, 6 open for you, 2 unreadable or refused; exit 1"* ]]
    hfile "$CW/docs/working/feedback/x.md" delta F-001; hfile "$CW/docs/working/feedback/y.md" delta F-001; commit "$CW"
    board
    [ "$status" -eq 1 ] && [ "$(fbline beta)" = "feedback NOT COMPARED: docs/working/feedback/x.md and docs/working/feedback/y.md both hold Project delta" ] || { echo "$output"; false; }
    git -C "$CW" rm -q docs/working/feedback/y.md; ln -s x.md "$CW/docs/working/feedback/z.md"; commit "$CW"
    board
    [ "$status" -eq 1 ] && [ "$(fbline delta)" = "feedback NOT COMPARED: in $CW, docs/working/feedback/z.md is not a regular file on the default branch" ] || { echo "$output"; false; }
}

@test "feedback: with no harness repo registered, one footer line and the exit unchanged; with two, NOT COMPARED" {
    mkrepo beta; hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001; commit "$BATS_TEST_TMPDIR/beta"
    board
    [ "$status" -eq 0 ] && [ -z "$(fbline beta)" ] || { echo "$output"; false; }
    [[ "$output" == *$'\n'"feedback not compared: no registered repo holds the harness"* ]]
    mkcw; git clone -q "$CW" "$BATS_TEST_TMPDIR/cw2"; echo "$BATS_TEST_TMPDIR/cw2" >> "$BOARD_REGISTRY"
    hfile "$BATS_TEST_TMPDIR/cw2/docs/harness-feedback.md" cw2 F-001; commit "$BATS_TEST_TMPDIR/cw2"
    board
    [ "$status" -eq 1 ] && [[ "$(fbline beta)" == "feedback NOT COMPARED: 2 registered repos hold the harness"* ]] || { echo "$output"; false; }
    [[ "$(fbline cw2)" == "feedback NOT COMPARED: 2 registered repos"* ]] || { echo "$output"; false; }
}

@test "a block's lines in order, byte for byte: main, feedback, weekly, then the entries" {
    mkcw; mkrepo beta; b="$BATS_TEST_TMPDIR/beta"
    hfile "$b/docs/harness-feedback.md" beta F-001; mkdir -p "$b/docs/working/weekly"; echo w > "$b/docs/working/weekly/2026-11-13.md"; commit "$b"
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    f="$(fbline beta)"; [[ "$f" == "feedback: 1 not copied (F-001)"* ]] || { echo "$output"; false; }
    d="$(git -C "$b" log -1 --format=%cd --date=short main)"
    want="$(printf '\n== %s\n   main %s · 1 open watch\n   %s\n   weekly: %s/docs/working/weekly/2026-11-13.md (2026-11-13)\n   Q-001  you: judgment     pick-a-name\n   Q-002  you: terminal     run-the-paste\n' "$b" "$d" "$f" "$b")"
    [[ "$output" == *"$want"$'\n'* ]] || { echo "$output"; false; }
}

@test "weekly: the latest edition on main with its date; none without the directory; none yet when empty" {
    mkrepo alpha; mkrepo beta; a="$BATS_TEST_TMPDIR/alpha"
    mkdir -p "$a/docs/working/weekly"; for d in 2026-11-06 2026-11-13; do echo w > "$a/docs/working/weekly/$d.md"; done
    echo x > "$a/docs/working/weekly/notes.md"; commit "$a"
    echo w > "$a/docs/working/weekly/2026-11-20.md"   # not on main
    board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *"== $a"$'\n'*"open watch"$'\n'"   weekly: "*"/alpha/docs/working/weekly/2026-11-13.md (2026-11-13)"$'\n'* ]] || { echo "$output"; false; }
    [[ "$(printf '%s\n' "$output" | grep -c 'weekly')" -eq 1 ]]
    git -C "$a" rm -q docs/working/weekly/2026-11-06.md docs/working/weekly/2026-11-13.md; rm "$a/docs/working/weekly/2026-11-20.md"; commit "$a"
    board
    [ "$status" -eq 0 ] && [[ "$output" == *"   weekly: none yet"* ]] || { echo "$output"; false; }
}

@test "weekly: a symlinked directory, a non-directory parent or a latest edition that is not a file is UNREADABLE, never an older one" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"
    mkdir -p "$a/docs/working/weekly" "$a/elsewhere"; echo w > "$a/docs/working/weekly/2026-11-06.md"
    ln -s ../../elsewhere/x "$a/docs/working/weekly/2026-11-13.md"; commit "$a"
    board
    [ "$status" -eq 1 ] && [[ "$output" == *"   weekly UNREADABLE: docs/working/weekly/2026-11-13.md is not a regular file on the default branch"* ]] || { echo "$output"; false; }
    [[ "$output" != *2026-11-06* ]]
    git -C "$a" rm -rq docs/working/weekly; ln -s ../../elsewhere "$a/docs/working/weekly"; commit "$a"
    board
    [ "$status" -eq 1 ] && [[ "$output" == *"   weekly UNREADABLE: docs/working/weekly is not a directory on the default branch"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 project, 2 open for you, 1 unreadable or refused; exit 1"* ]]
}

# The weekly line skips a future-dated edition (docs/working/research-2026-11-20-board-weekly-future-date.md).
wk() { local a="$1"; shift; mkdir -p "$a/docs/working/weekly"; for d in "$@"; do echo w > "$a/docs/working/weekly/$d.md"; done; commit "$a"; }

@test "weekly: a future-dated edition is skipped and named, and the latest on or before today is shown" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; wk "$a" 2026-11-19 2027-11-19
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *$'\n'"   weekly: $a/docs/working/weekly/2026-11-19.md (2026-11-19); skipped future-dated $a/docs/working/weekly/2027-11-19.md"$'\n'* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 project, 2 open for you, 0 unreadable or refused; exit 0"* ]]
    # Today's own edition is not future-dated; with two after today, the newest and a count.
    wk "$a" 2026-11-20 2028-01-01
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] && [[ "$output" == *"   weekly: $a/docs/working/weekly/2026-11-20.md (2026-11-20); skipped 2 future-dated, the newest $a/docs/working/weekly/2028-01-01.md"$'\n'* ]] || { echo "$output"; false; }
}

@test "weekly: only a future-dated edition is none yet plus the skip; a skipped one is named even when the shown one is UNREADABLE" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; wk "$a" 2027-11-19
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] && [[ "$output" == *$'\n'"   weekly: none yet; skipped future-dated $a/docs/working/weekly/2027-11-19.md"$'\n'* ]] || { echo "$output"; false; }
    mkdir -p "$a/elsewhere"; ln -s ../../elsewhere/x "$a/docs/working/weekly/2026-11-13.md"; commit "$a"
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 1 ] && [[ "$output" == *"   weekly UNREADABLE: docs/working/weekly/2026-11-13.md is not a regular file on the default branch; skipped future-dated $a/docs/working/weekly/2027-11-19.md"* ]] || { echo "$output"; false; }
}

@test "weekly: an impossible date is not an edition, neither shown nor skipped" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; wk "$a" 2026-11-06 2026-13-40 2026-02-30
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] && [[ "$output" == *$'\n'"   weekly: $a/docs/working/weekly/2026-11-06.md (2026-11-06)"$'\n'* ]] || { echo "$output"; false; }
    [[ "$output" != *2026-13-40* && "$output" != *2026-02-30* && "$output" != *skipped* ]]
    git -C "$a" rm -q docs/working/weekly/2026-11-06.md; commit "$a"
    BOARD_TODAY=2026-11-20 board
    [ "$status" -eq 0 ] && [[ "$output" == *$'\n'"   weekly: none yet"$'\n'* ]] || { echo "$output"; false; }
}

@test "weekly: a day whose local midnight a clock change skips is still a real date" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; wk "$a" 2024-09-08
    # Chile's clocks went from 00:00 to 01:00 on 2024-09-08, so local midnight did not exist.
    TZ=America/Santiago BOARD_TODAY=2024-09-08 board
    [ "$status" -eq 0 ] && [[ "$output" == *"   weekly: $a/docs/working/weekly/2024-09-08.md (2024-09-08)"$'\n'* ]] || { echo "$output"; false; }
}

@test "weekly: unpinned, today is the local date; a BOARD_TODAY that is not a real date refuses the run" {
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"; wk "$a" 2000-01-03 9999-12-31
    unset BOARD_TODAY; board
    [ "$status" -eq 0 ] && [[ "$output" == *"   weekly: $a/docs/working/weekly/2000-01-03.md (2000-01-03); skipped future-dated $a/docs/working/weekly/9999-12-31.md"* ]] || { echo "$output"; false; }
    # Local, not UTC: in one of these two zones (14 hours ahead of UTC, 12
    # behind) the date differs from UTC's at any moment, and with an edition
    # for each date the line shows which one the board took as today. Tried
    # again when a date rolled over during the run.
    done=""
    for _ in 1 2 3; do
        u="$(date -u +%F)"; z=XXX-14; l="$(TZ=$z date +%F)"
        [ "$l" != "$u" ] || { z=XXX12; l="$(TZ=$z date +%F)"; }
        git -C "$a" rm -rq docs/working/weekly; wk "$a" "$u" "$l"
        want="   weekly: $a/docs/working/weekly/$l.md ($l)"; [[ "$l" > "$u" ]] || want+="; skipped future-dated $a/docs/working/weekly/$u.md"
        TZ=$z board
        [ "$(date -u +%F)" = "$u" ] && [ "$(TZ=$z date +%F)" = "$l" ] || continue
        [ "$l" != "$u" ] && [ "$status" -eq 0 ] && [[ "$output" == *"$want"$'\n'* ]] || { echo "[$z, local $l, UTC $u] $output"; false; }
        done=1; break
    done
    [ -n "$done" ] || { echo "the date rolled over on every try"; false; }
    for t in 2026-13-01 2026-11-2 tomorrow; do
        BOARD_TODAY="$t" board
        [ "$status" -eq 2 ] && [[ "$output" == "board: refusing to run: today's date ($t) is not a real YYYY-MM-DD date" ]] || { echo "[$t] $output"; false; }
    done
}

@test "feedback: pending failing in an unmodelled way (an uncaught error) is UNREADABLE with its last line, never a count" {
    mkcw; mkrepo beta; hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001; commit "$BATS_TEST_TMPDIR/beta"
    c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"; cp "$BOARD" "$QS" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"; printf 'import sys\nprint("Traceback (most recent call last):")\nsys.exit("KeyError: x")\n' > "$c/harness-feedback.py"
    board "$c/board.sh"
    [ "$status" -eq 1 ] && [ "$(fbline beta)" = "feedback UNREADABLE: harness-feedback.py pending stopped (exit 1): KeyError: x" ] || { echo "$output"; false; }
    # A run that prints nothing is no result either, even when it exits 0: the line is an alarm and the project counts.
    : > "$c/harness-feedback.py"
    board "$c/board.sh" html "$BATS_TEST_TMPDIR/p.html"
    [ "$status" -eq 1 ] && [ "$(fbline beta)" = "feedback UNREADABLE: harness-feedback.py pending stopped (exit 0): " ] || { echo "$output"; false; }
    [[ "$output" == *"2 projects, 4 open for you, 1 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
    grep -q '^<p class="alarm">feedback UNREADABLE: harness-feedback.py pending stopped (exit 0)' "$BATS_TEST_TMPDIR/p.html"
}

@test "feedback: the harness half-readable on main is NOT COMPARED, not 'no harness'; a subdirectory line of it counts once; new and changed share a line" {
    mkcw; mkrepo beta; b="$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md"
    hfile "$b" beta F-001 F-002; commit "$BATS_TEST_TMPDIR/beta"
    hfile "$CW/docs/working/feedback/beta.md" beta F-001; sed -i 's/^- \*\*Context:\*\* c$/- **Context:** older/' "$CW/docs/working/feedback/beta.md"; commit "$CW"
    mkdir -p "$CW/sub"; echo x > "$CW/sub/f"; commit "$CW"; echo "$CW/sub/" >> "$BOARD_REGISTRY"
    board
    [ "$status" -eq 0 ] && [[ "$(fbline beta)" == "feedback: 1 not copied (F-002), 1 changed (F-001): cd $CW && "* ]] || { echo "$output"; false; }
    rm "$CW/guides/harness-feedback.md"; ln -s ../README "$CW/guides/harness-feedback.md"; commit "$CW"
    board
    [ "$status" -eq 1 ] && [[ "$(fbline beta)" == "feedback NOT COMPARED: $CW"*" holds part of the harness, but its main reads guides/harness-feedback.md and scripts/harness-feedback.py as: notfile blob" ]] || { echo "$output"; false; }
    [[ "$output" != *"no registered repo holds the harness"* ]]
    # The stored directory itself a file on the harness repo's main.
    rm "$CW/guides/harness-feedback.md"; echo g > "$CW/guides/harness-feedback.md"; git -C "$CW" rm -rq docs/working/feedback; echo x > "$CW/docs/working/feedback"; commit "$CW"
    board
    [ "$status" -eq 1 ] && [ "$(fbline beta)" = "feedback NOT COMPARED: in $CW, docs/working/feedback is not a directory on the default branch" ] || { echo "$output"; false; }
}

@test "feedback: a bare or worktree registration of the harness is found and counts once, with no git noise; a symlinked scripts/ is no harness" {
    mkcw; mkrepo beta; hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001; commit "$BATS_TEST_TMPDIR/beta"
    git -C "$CW" worktree add -q -b wt "$BATS_TEST_TMPDIR/cw-wt"; echo "$BATS_TEST_TMPDIR/cw-wt" >> "$BOARD_REGISTRY"
    board
    [ "$status" -eq 0 ] && [[ "$(fbline beta)" == "feedback: 1 not copied (F-001): cd $CW && "* ]] || { echo "$output"; false; }
    [ -z "$(fbline cw-wt)" ]
    git clone -q --bare "$CW" "$BATS_TEST_TMPDIR/cwbare.git"; printf '%s\n' "$BATS_TEST_TMPDIR/cwbare.git" "$BATS_TEST_TMPDIR/beta" > "$BOARD_REGISTRY"
    board
    [ "$status" -eq 0 ] && [[ "$(fbline beta)" == "feedback: 1 not copied (F-001): cd $BATS_TEST_TMPDIR/cwbare.git && "* ]] || { echo "$output"; false; }
    [[ "$output" != *fatal* ]]
    # A project with the guide vendored and scripts/ a symlink is not the harness, and refuses nothing.
    mkrepo del; d="$BATS_TEST_TMPDIR/del"; mkdir -p "$d/guides" "$d/tools"; echo g > "$d/guides/harness-feedback.md"; ln -s tools "$d/scripts"; commit "$d"
    board
    [ "$status" -eq 0 ] && [[ "$(fbline beta)" == "feedback: 1 not copied"* ]] || { echo "$output"; false; }
}

# ---- board.sh answer-file FILE [--dry-run] (docs/working/research-2026-11-24-board-answer-file.md) ----

# af ARGS...: board.sh answer-file ARGS..., with alpha's and beta's mains kept in A0 and B0.
af() {
    A0="$(git -C "$BATS_TEST_TMPDIR/alpha" rev-parse main)"; B0="$(git -C "$BATS_TEST_TMPDIR/beta" rev-parse main 2>/dev/null || true)"
    board "$BOARD" answer-file "$@"
}
# moved REPO: REPO's main is one answer past where af found it; still REPO: it has not moved.
moved() { local w; [ "$1" = alpha ] && w="$A0" || w="$B0"; [ "$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main~1)" = "$w" ]; }
still() { local w; [ "$1" = alpha ] && w="$A0" || w="$B0"; [ "$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main)" = "$w" ]; }

@test "answer-file: the saved listing, answered after two slugs, writes both through answer across projects; every other line is skipped" {
    offmain alpha; offmain beta; f="$BATS_TEST_TMPDIR/answers.txt"
    board; [ "$status" -eq 0 ] || { echo "$output"; false; }
    # The owner's edits: alpha's Q-001 and beta's Q-002; the other entries stay as listed.
    printf '%s\n' "$output" | awk -v a="== $BATS_TEST_TMPDIR/alpha" -v b="== $BATS_TEST_TMPDIR/beta" '
        $0 == a || $0 == b { h = $0 } h == a && /pick-a-name$/ { $0 = $0 ": [1] keep it" }
        h == b && /run-the-paste$/ { $0 = $0 ":   [2]" } { print }' > "$f"
    # Other lines the listing can print, each skipped.
    printf '%s\n' '   feedback: 2 entries, all copied' '   weekly: none yet' '   nothing open for you' \
        'REGISTRY LINE 3: not a directory: /x' 'feedback not compared: no registered repo holds the harness' \
        "board: wrote the page $HOME/board.html" >> "$f"
    af "$f"
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-001 · pick-a-name on main at "*"Q-001: [1] keep it (owner, board "* ]] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/beta: Q-002 · run-the-paste on main at "*"Q-002: [2] (owner, board "* ]] || { echo "$output"; false; }
    [[ "$output" != *IGNORED* && "$output" != *"NOT WRITTEN"* && "$output" == *$'\n'"2 written, 0 not written, 0 ignored lines; exit 0" ]] || { echo "$output"; false; }
    moved alpha && moved beta
    [ "$(git -C "$BATS_TEST_TMPDIR/alpha" diff --numstat "$A0" main)" = "2	1	docs/working/questions.md" ]
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" answer Q-001 written"*" answer Q-002 written"*" answer-file written=2 not=0 ignored=0 exit=0" ]] || { echo "$output"; false; }
}

@test "answer-file: a typo or an answer before any header is an IGNORED LINE (exit 1); the good line is still written" {
    offmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"
    printf '%s\n' '   Q-002  you: terminal     run-the-paste: done' "== alpha" '   Q-002  you: terminal     run-the-paste [1]' \
        'Q-002 you: terminal run-the-paste: x' '   Q-001  you: judgment     pick-a-name: [1]' 'stray words' '   Q-002  you: terminal     run-the-paste: late' > "$f"
    af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 1: an answer before any == PATH header: Q-002  you: terminal     run-the-paste: done"* ]] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 3: Q-002  you: terminal     run-the-paste [1]"*"IGNORED LINE 4: Q-002 you: terminal run-the-paste: x"*"IGNORED LINE 6: not a line the board prints, so the lines below it answer nothing until the next header: stray words"* ]] || { echo "$output"; false; }
    # A mangled entry line (it starts Q-) leaves the project in force; any other line the board cannot read ends it,
    # since it may have been a header, so the answer below the stray words goes nowhere.
    [[ "$output" == *"IGNORED LINE 7: an answer below line 6, which the board could not read and may have been a header: Q-002  you: terminal     run-the-paste: late"* ]] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-001 · pick-a-name"* && "$output" != *"Q-002: late"* && "$output" == *"1 written, 0 not written, 5 ignored lines; exit 1" ]] || { echo "$output"; false; }
    moved alpha
    # A file with no answered line at all says so, exit 1.
    printf '== alpha\n   Q-002  you: terminal     run-the-paste\n' > "$f"; af "$f"
    [ "$status" -eq 1 ] && [[ "$output" == *"holds no answered line"* && "$output" == *"0 written, 0 not written, 0 ignored lines; exit 1" ]] || { echo "$output"; false; }
    still alpha
}

@test "answer-file: a slug that differs from main's (an older listing) is refused with the paste line; nothing moves" {
    offmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"
    printf '== alpha\n   Q-001  you: judgment     old-name: [1]\n' > "$f"
    af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: slug differs: the line says old-name, Q-001 on main is pick-a-name"*"Paste this into that repo's session instead:"$'\n'"Q-001: [1] (owner, board "* ]] || { echo "$output"; false; }
    [[ "$output" == *"0 written, 1 not written, 0 ignored lines; exit 1" ]]
    still alpha
}

@test "answer-file: one project and ID answered twice (by name and by path) refuses both; another answer still lands" {
    offmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' "== $BATS_TEST_TMPDIR/alpha" \
        '   Q-001  you: judgment     pick-a-name: [2]' '   Q-002  you: terminal     run-the-paste: done' > "$f"
    af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: Q-001 is answered more than once in this file (lines 2 and 4), so none of them is written"$'\n'"Paste this into that repo's session instead:"$'\n'"Q-001: [1] (owner, board "* ]] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-001 is answered more than once"* ]] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-002 · run-the-paste"* && "$output" == *"1 written, 2 not written, 0 ignored lines; exit 1" ]] || { echo "$output"; false; }
    moved alpha
    run bash -c 'cd "$1" && source "$2/scripts/lib/dev-cycle-read.sh" && resolve_main && check_answer Q-001' _ "$BATS_TEST_TMPDIR/alpha" "$REPO_ROOT"
    [ "$output" = "open Q-001" ] || { echo "$output"; false; }
}

@test "answer-file --dry-run runs every check before the first write and writes nothing: no commit, no object, no run-log line" {
    offmain alpha; offmain beta; f="$BATS_TEST_TMPDIR/answers.txt"
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' "== beta" '   Q-001  you: judgment     old-name: [1]' > "$f"
    objs="$(git -C "$BATS_TEST_TMPDIR/alpha" count-objects -v)"
    af "$f" --dry-run
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"WOULD WRITE to $BATS_TEST_TMPDIR/alpha: Q-001 · pick-a-name on main"$'\n'"Q-001: [1] (owner, board "* ]] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to beta: slug differs"* && "$output" == *"--dry-run, nothing written: 1 would be written, 1 would not, 0 ignored lines; exit 1" ]] || { echo "$output"; false; }
    still alpha && still beta && [ "$(git -C "$BATS_TEST_TMPDIR/alpha" count-objects -v)" = "$objs" ]
    [ ! -e "$HOME/.local/state/claude-board/runs.log" ]
    # Clean, it exits 0; then the real run writes it.
    printf '== alpha\n   Q-001  you: judgment     pick-a-name: [1]\n' > "$f"
    af "$f" --dry-run; [ "$status" -eq 0 ] && still alpha || { echo "$output"; false; }
    af "$f"; [ "$status" -eq 0 ] && moved alpha || { echo "$output"; false; }
}

@test "answer-file: exit 3 (written, checkout behind) outranks 1 (a line not written); bad arguments or no file refuse (exit 2)" {
    onmain alpha; mkrepo beta; f="$BATS_TEST_TMPDIR/answers.txt"
    m="$BATS_TEST_TMPDIR/mvshim"; mkdir "$m"
    printf '#!/bin/sh\ncase "$*" in *docs/working/questions.md) exit 1 ;; esac\nexec "%s" "$@"\n' "$(command -v mv)" > "$m/mv"; chmod +x "$m/mv"
    printf '%s\n' "== beta" '   Q-001  you: judgment     old-name: [1]' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' > "$f"
    PATH="$m:$PATH" af "$f"
    [ "$status" -eq 3 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to beta: slug differs"* && "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha on main, but its checkout $R is behind"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 written, 1 not written, 0 ignored lines; exit 3" ]] && moved alpha && still beta || { echo "$output"; false; }
    for a in "" "$f --wet" "$f --dry-run x"; do
        # shellcheck disable=SC2086  # one argument per word
        board "$BOARD" answer-file $a
        [ "$status" -eq 2 ] && [[ "$output" == *"usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, board.sh answer-file FILE [--dry-run], or board.sh html [OUT]"* ]] || { echo "[$a] $output"; false; }
    done
    board "$BOARD" answer-file "$BATS_TEST_TMPDIR/none.txt"
    [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: $BATS_TEST_TMPDIR/none.txt is not a readable file"* ]] || { echo "$output"; false; }
}

@test "answer-file: a line the board stops on unexpectedly is not written, the lines after it still run, and an earlier 3 still wins" {
    onmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"; c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    # check_answer failing in an unmodelled way for Q-002 only: answer stops (exit 7) before moving main.
    printf '%s\n' 'eval "orig_$(declare -f check_answer)"; check_answer() { [ "$1" != Q-002 ] || return 7; orig_check_answer "$@"; }' >> "$c/lib/dev-cycle-read.sh"
    m="$BATS_TEST_TMPDIR/mvshim"; mkdir "$m"
    printf '#!/bin/sh\ncase "$*" in *docs/working/questions.md) exit 1 ;; esac\nexec "%s" "$@"\n' "$(command -v mv)" > "$m/mv"; chmod +x "$m/mv"
    # Q-001 first (written, checkout behind: 3), then the stop on Q-002; in the other order the stop comes first.
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' '   Q-002  you: terminal     run-the-paste: done' > "$f"
    A0="$(git -C "$BATS_TEST_TMPDIR/alpha" rev-parse main)"; PATH="$m:$PATH" board "$c/board.sh" answer-file "$f"
    [ "$status" -eq 3 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: the board stopped (exit 7) before moving alpha's main"* && "$output" == *"1 written, 1 not written, 0 ignored lines; exit 3" ]] || { echo "$output"; false; }
    moved alpha; git -C "$R" checkout HEAD -- docs/working/questions.md
    printf '%s\n' "== alpha" '   Q-002  you: terminal     run-the-paste: done' '   Q-005  you: judgment     later: x' > "$f"
    entry Q-005 later 'you: judgment' OPEN >> "$R/docs/working/questions.md"; ( cd "$R" && bash "$QS" index >/dev/null ); commit "$R"
    A0="$(git -C "$BATS_TEST_TMPDIR/alpha" rev-parse main)"; board "$c/board.sh" answer-file "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"the board stopped (exit 7)"*"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-005 · later"* && "$output" == *"1 written, 1 not written, 0 ignored lines; exit 1" ]] || { echo "$output"; false; }
    moved alpha
}

@test "answer-file: every line the listing and the page's run print is skipped when read back, none IGNORED; a failed weekly line is an alarm on the page" {
    mkcw; mkrepo beta; mkrepo quiet; b="$BATS_TEST_TMPDIR/beta"; q="$BATS_TEST_TMPDIR/quiet"; f="$BATS_TEST_TMPDIR/listing.txt"
    # beta: a feedback line and a weekly line with its skip note. quiet: nothing open, and a weekly directory that is a file.
    # cw: a weekly directory with no edition. gamma: a feedback file that fails its check. bare: no questions doc.
    hfile "$b/docs/harness-feedback.md" beta F-001; wk "$b" 2026-11-13 2027-01-01
    mkdir -p "$CW/docs/working/weekly"; echo x > "$CW/docs/working/weekly/notes.md"; commit "$CW"
    mkrepo gamma; echo junk > "$BATS_TEST_TMPDIR/gamma/docs/harness-feedback.md"; commit "$BATS_TEST_TMPDIR/gamma"
    git init -q -b main "$BATS_TEST_TMPDIR/bare"; echo x > "$BATS_TEST_TMPDIR/bare/x"; commit "$BATS_TEST_TMPDIR/bare"; echo "$BATS_TEST_TMPDIR/bare" >> "$BOARD_REGISTRY"
    ( cd "$q" && sed -i 's/^\(\*\*Needs:\*\* you: .* · \*\*Status:\*\*\) OPEN$/\1 ANSWERED/' docs/working/questions.md
      printf '\nQ-001: [1]\nQ-002: done\n' >> docs/working/questions.md; echo x > docs/working/weekly
      bash "$QS" index >/dev/null && bash "$QS" check >/dev/null ); commit "$q"
    echo "$BATS_TEST_TMPDIR/nowhere" >> "$BOARD_REGISTRY"
    BOARD_TODAY=2026-11-20 board "$BOARD" html "$BATS_TEST_TMPDIR/p.html"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    for want in '   main 20' '   feedback: 1 not copied' '   weekly: /' '; skipped future-dated ' '   weekly UNREADABLE: ' '   weekly: none yet' \
        '   feedback UNREADABLE: ' '   no questions doc on main: ' '   nothing open for you' \
        '   Q-001  you: judgment     pick-a-name' 'REGISTRY LINE 6: not a directory: ' 'board: wrote the page ' ' unreadable or refused; exit 1' 'To answer: board.sh answer '; do
        [[ "$output" == *"$want"* ]] || { echo "the run printed no line with [$want]:"; echo "$output"; false; }
    done
    # The failed line is an alarm by its record's type; the lines that did not fail are not.
    grep -q '^<p class="alarm">weekly UNREADABLE: ' "$BATS_TEST_TMPDIR/p.html" && grep -q '^<p class="line">feedback: 1 not copied' "$BATS_TEST_TMPDIR/p.html"
    grep -q '^<p class="alarm">feedback UNREADABLE: ' "$BATS_TEST_TMPDIR/p.html" && grep -q '^<p class="alarm">no questions doc on main: ' "$BATS_TEST_TMPDIR/p.html"
    # A column with no project says so (Playable here; every project sits in Waiting or Active or Parked).
    awk '/^<section class="col" id="col-playable">$/ { f = 1; next } f && /^<\/section>$/ { exit } f' "$BATS_TEST_TMPDIR/p.html" | grep -qx '<p class="quiet">none</p>'
    [ "$(grep -c '^<p class="quiet">none</p>$' "$BATS_TEST_TMPDIR/p.html")" -ge 1 ] && [ "$(grep -c '^<p class="quiet">none</p>$' "$BATS_TEST_TMPDIR/p.html")" -le 3 ]
    [ "$(grep -c 'class="alarm"' "$BATS_TEST_TMPDIR/p.html")" -eq 4 ] || { grep 'class="alarm"' "$BATS_TEST_TMPDIR/p.html"; false; }
    printf '%s\n' "$output" > "$f"
    board "$BOARD" answer-file "$f" --dry-run
    [ "$status" -eq 1 ] && [[ "$output" != *IGNORED* && "$output" == *"holds no answered line"* && "$output" == *"0 would be written, 0 would not, 0 ignored lines; exit 1" ]] || { echo "$output"; false; }
}

@test "the page drops the characters the listing's scrub drops: the two sets, kept in two languages, agree on every code point of each range and its neighbours" {
    d="$BATS_TEST_TMPDIR/sets"; mkdir "$d"
    # One line per code point, a<char>b: every C0, DEL and C1 control, the bidi and separator ranges and their
    # neighbours, the whole tag block and its neighbours, and three the scrub's comment says it keeps. Not NUL
    # (no record holds one) and not the rest of Unicode, which neither set names.
    run python3 -I - "$REPO_ROOT/scripts/lib/board-html.py" "$d" <<'PY'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("bh", sys.argv[1]); bh = importlib.util.module_from_spec(spec); spec.loader.exec_module(bh)
cps = [c for c in range(0x00, 0xA1) if c != 0x0A] + list(range(0x200B, 0x2011)) + list(range(0x2026, 0x2030)) \
    + list(range(0x2064, 0x206B)) + [0x061C, 0x00AD, 0xFFF9] + list(range(0xDFFFF, 0xE0082))
lines = ["a" + chr(c) + "b" for c in cps if c]
open(sys.argv[2] + "/in", "w", encoding="utf-8").write("\n".join(lines) + "\n")
open(sys.argv[2] + "/page", "w", encoding="utf-8").write("\n".join(bh.DROP.sub("", bh.cut(l)) for l in lines) + "\n")
print(len(lines))
PY
    [ "$status" -eq 0 ] && [ "$output" -eq 316 ] || { echo "$output"; false; }
    # shellcheck source=/dev/null
    ( source "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" && scrub < "$d/in" > "$d/listing" )
    cmp "$d/listing" "$d/page" || { diff <(od -c "$d/listing") <(od -c "$d/page") | head -20; false; }
    # Both changed something, and kept the tab.
    if cmp -s "$d/in" "$d/page"; then echo "nothing was dropped"; false; fi
    grep -q "$(printf 'a\tb')" "$d/page"
    # The line cut: the same marker at the same byte for a line of 4,097 ASCII bytes.
    head -c 4097 /dev/zero | tr '\0' x > "$d/long"; echo >> "$d/long"
    run python3 -I - "$REPO_ROOT/scripts/lib/board-html.py" "$d/long" <<'PY'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("bh", sys.argv[1]); bh = importlib.util.module_from_spec(spec); spec.loader.exec_module(bh)
print(bh.cut(open(sys.argv[2]).read().rstrip("\n")))
PY
    # shellcheck source=/dev/null
    [ "$output" = "$( source "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" && scrub < "$d/long" )" ] && [[ "$output" == *"x [line cut at 4096 bytes]" ]]
}

@test "an Opened: date that cannot be read stops the project's read (UNREADABLE), never an entry shown with no date" {
    mkrepo alpha; real="$(command -v awk)"; m="$BATS_TEST_TMPDIR/awkshim"; mkdir "$m"
    # awk failing for opened_of's read of Q-002 only: the one awk call that names an ID and reads the temp copy of questions.md.
    printf '#!/bin/sh\nfor last; do :; done\ncase "$1 $2 $last" in "-v id=Q-002 "*/questions.md) exit 2 ;; esac\nexec "%s" "$@"\n' "$real" > "$m/awk"; chmod +x "$m/awk"
    PATH="$m:$PATH" board
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == $'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: the board stopped reading this repo (exit 1)"$'\n\n'"1 project, 0 open for you, 1 unreadable or refused; exit 1"$'\n'* ]] || { echo "$output"; false; }
}

@test "answer-file: an exit while one line's answer runs still removes the whole run's temp directory" {
    offmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"; c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    # The run itself ends (exit 9) inside run_answer for Q-002, where TMP names that line's own directory.
    printf '%s\n' 'eval "orig_$(declare -f answer_line)"; answer_line() { orig_answer_line; [ "$QID" != Q-002 ] || exit 9; }' >> "$c/lib/board-answer.sh"
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' '   Q-002  you: terminal     run-the-paste: done' > "$f"
    board "$c/board.sh" answer-file "$f"
    [ "$status" -eq 9 ] && [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-001"* ]] || { echo "$output"; false; }
    run bash -c 'shopt -s nullglob; x=("$1"/claude-board.*); echo "${#x[@]} ${x[*]}"' _ "$BATS_TEST_TMPDIR"
    [ "$output" = "0 " ] || { echo "left behind: $output"; false; }
}

@test "answer-file: DRY or WANT_SLUG in the environment never reaches a single answer" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"; BEFORE="$(git -C "$a" rev-parse main)"
    DRY=1 WANT_SLUG=other board "$BOARD" answer alpha Q-001 '[1]'
    [ "$status" -eq 0 ] && [[ "$output" == *"WRITTEN to $a: Q-001"* ]] && [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ] || { echo "$output"; false; }
}

# ---- lines answer-file must not pass over or misplace (docs/working/research-2026-11-26-board-review-fix-loop.md: D2, D3, D4) ----

@test "answer-file: an entry line whose last column is no slug and has no colon is an IGNORED LINE, never skipped (D2)" {
    offmain alpha; f="$BATS_TEST_TMPDIR/answers.txt"
    # The colon left out, beside one good line.
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' '   Q-002  you: terminal     run-the-paste[2]' > "$f"
    af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 3: Q-002  you: terminal     run-the-paste[2]"* ]] || { echo "$output"; false; }
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/alpha: Q-001 · pick-a-name"* && "$output" == *"1 written, 0 not written, 1 ignored line; exit 1" ]] || { echo "$output"; false; }
    moved alpha
    # The answer typed over the slug, the route left out, and a capital in the slug: none is an unanswered entry.
    printf '%s\n' "== alpha" '   Q-002  you: terminal     [2]' '   Q-002  run-the-paste:  [2]' '   Q-002  you: terminal     Run-the-paste' > "$f"
    af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 2: Q-002  you: terminal     [2]"*"IGNORED LINE 3: Q-002  run-the-paste:  [2]"*"IGNORED LINE 4: Q-002  you: terminal     Run-the-paste"* ]] || { echo "$output"; false; }
    [[ "$output" == *"0 written, 0 not written, 3 ignored lines; exit 1" ]] || { echo "$output"; false; }
    still alpha
    # Slug-shaped text is no answer either when main has the entry open under another route or slug: an answer typed
    # over the slug, text typed onto it, and a lost route whose answer lands in the slug column.
    printf '%s\n' "== alpha" '   Q-002  you: terminal     done' '   Q-002  you: terminal     run-the-paste2' '   Q-002  run-the-paste:  done' \
        '   Q-001  you: judgment     pick-a-name: [2]' > "$f"
    af "$f" --dry-run
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 2: not the line the board prints for Q-002 (route you: terminal, slug run-the-paste), and no : TEXT after the slug: Q-002  you: terminal     done"* ]] || { echo "$output"; false; }
    [[ "$output" == *"IGNORED LINE 3: not the line the board prints for Q-002 "*"IGNORED LINE 4: not the line the board prints for Q-002 "*"1 would not, 3 ignored lines; exit 1" ]] || { echo "$output"; false; }
    # Passed over, as before: the line as the board prints it, an entry main no longer lists (an older listing), and
    # entry lines under a header that names no registered project.
    printf '%s\n' "== alpha" '   Q-002  you: terminal     run-the-paste' '   Q-009  you: judgment     long-gone' "== nowhere" '   Q-002  you: terminal     done' > "$f"
    af "$f" --dry-run
    [ "$status" -eq 1 ] && [[ "$output" != *IGNORED* && "$output" == *"holds no answered line"* ]] || { echo "$output"; false; }
    still alpha
    # The slug class is questions.sh check's heading rule: a stated copy (that script is not the board's), so compare them.
    c="$(sed -n "s/^SLUG='\([^']*\)'.*/\1/p" "$REPO_ROOT/scripts/lib/board-answer-file.sh")"
    [ -n "$c" ] && grep -qF -- "\\ ·\\ $c\$ ]]" "$QS" || { echo "the slug class [$c] is not the one in questions.sh check's heading rule"; false; }
}

@test "answer-file: a line starting == that is no header is an IGNORED LINE and ends the project above it; the answers below go nowhere until a good header (D3)" {
    offmain alpha; offmain beta; f="$BATS_TEST_TMPDIR/answers.txt"
    printf '%s\n' "== $BATS_TEST_TMPDIR/alpha" '   Q-001  you: judgment     pick-a-name' "==$BATS_TEST_TMPDIR/beta" \
        '   Q-002  you: terminal     run-the-paste: for-beta' "== beta" '   Q-001  you: judgment     pick-a-name: [1]' > "$f"
    for dry in --dry-run ""; do
        # shellcheck disable=SC2086  # no argument when empty
        af "$f" $dry
        [ "$status" -eq 1 ] || { echo "$output"; false; }
        [[ "$output" == *"IGNORED LINE 3: not a == PATH header, so the lines below it answer nothing until the next header: ==$BATS_TEST_TMPDIR/beta"* ]] || { echo "$output"; false; }
        [[ "$output" == *"IGNORED LINE 4: an answer below the bad header on line 3: Q-002  you: terminal     run-the-paste: for-beta"* ]] || { echo "$output"; false; }
        [[ "$output" != *"to $BATS_TEST_TMPDIR/alpha"* && "$output" != *"to alpha"* ]] || { echo "$output"; false; }
        still alpha
    done
    [[ "$output" == *"WRITTEN to $BATS_TEST_TMPDIR/beta: Q-001 · pick-a-name"* && "$output" == *"1 written, 0 not written, 2 ignored lines; exit 1" ]] || { echo "$output"; false; }
    moved beta
    # A header that lost one of its = signs, or was commented out, does not start with == at all: it is an unreadable
    # line like any other, and ends the project above it too. alpha and beta hold the same ID and slug, so nothing
    # else would stop the answer meant for beta from landing on alpha.
    # So does a header run onto the end of a line the listing prints (the line break lost): such a line is skipped
    # only while it holds no ==.
    for h in "= $BATS_TEST_TMPDIR/beta" "# == $BATS_TEST_TMPDIR/beta" "-- beta" "weekly: none yet== beta" \
        "UNREADABLE: no branch named main or master== $BATS_TEST_TMPDIR/beta" "feedback: 2 entries, all copied == beta"; do
        printf '%s\n' "== alpha" "$h" '   Q-002  you: terminal     run-the-paste: meant-for-beta' > "$f"; af "$f"
        [ "$status" -eq 1 ] && [[ "$output" == *"IGNORED LINE 2: not a line the board prints, so the lines below it answer nothing until the next header: $h"*"IGNORED LINE 3: an answer below line 2, which the board could not read and may have been a header: "* ]] || { echo "[$h] $output"; false; }
        [[ "$output" != *WRITTEN* ]] || { echo "[$h] $output"; false; }
        still alpha
    done
    # == alone is no header either, and with no good header after it nothing is answered.
    printf '%s\n' "== alpha" "==" '   Q-002  you: terminal     run-the-paste: done' > "$f"; af "$f"
    [ "$status" -eq 1 ] && [[ "$output" == *"IGNORED LINE 2: not a == PATH header"*"IGNORED LINE 3: an answer below the bad header on line 2: "* ]] || { echo "$output"; false; }
    [[ "$output" == *"holds no answered line"* && "$output" == *"0 written, 0 not written, 2 ignored lines; exit 1" ]] || { echo "$output"; false; }
    still alpha
}

@test "a line break in a path the repo sets (core.worktree) never prints as a line of its own: that line is UNREADABLE (exit 1), the page shows the alarm, and answer-file on the saved listing writes nothing (D4)" {
    mkcw; offmain alpha; r="$BATS_TEST_TMPDIR/alpha"
    git -C "$r" checkout -q main; mkdir -p "$r/docs/working/weekly"; echo w > "$r/docs/working/weekly/2026-11-13.md"
    hfile "$r/docs/harness-feedback.md" alpha F-001; commit "$r"; git -C "$r" checkout -q work
    evil="$r/x"$'\n''   Q-001  you: judgment     pick-a-name: [1] forged'
    mkdir -- "$evil"; git -C "$r" config core.worktree "$evil"
    BOARD_TODAY=2026-11-20 board "$BOARD" html "$BATS_TEST_TMPDIR/page.html"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" != *forged* ]] || { echo "$output"; false; }
    [[ "$output" == *"== $r"$'\n'"   main "*$'\n'"   UNREADABLE: the checkout's path, as git gives it, holds a line break (core.worktree in the repo's git config?), so the feedback and weekly lines are not shown"$'\n'"   Q-001  you: judgment     pick-a-name"$'\n'* ]] || { echo "$output"; false; }
    # Neither line is shown in part: no ingest command cut at the break, no weekly path.
    [[ "$output" != *"not copied"* && "$output" != *"weekly: "* ]] || { echo "$output"; false; }
    # The questions still list, and the project counts as unreadable.
    [[ "$output" == *$'\n'"   Q-001  you: judgment     pick-a-name"$'\n'"   Q-002  you: terminal     run-the-paste"$'\n'* ]] || { echo "$output"; false; }
    [[ "$output" == *"2 projects, 4 open for you, 1 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
    if grep -q forged "$BATS_TEST_TMPDIR/page.html"; then echo "the page holds the forged text"; false; fi
    grep -q '<p class="alarm">UNREADABLE: the checkout&#x27;s path, as git gives it, holds a line break' "$BATS_TEST_TMPDIR/page.html"
    printf '%s\n' "$output" > "$BATS_TEST_TMPDIR/listing.txt"
    af "$BATS_TEST_TMPDIR/listing.txt"
    [ "$status" -eq 1 ] && [[ "$output" == *"holds no answered line"* && "$output" != *WRITTEN* ]] || { echo "$output"; false; }
    still alpha
    # Any other record that held a line break is not written either: the writer itself refuses it, whatever its type.
    c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    printf '%s\n' 'collect_repo() { rec weekly "weekly: a"$'"'"'\n'"'"'"   Q-001  you: judgment     pick-a-name: [1] forged"; rec end 0; }' >> "$c/lib/board-collect.sh"
    board "$c/board.sh"
    [ "$status" -eq 1 ] && [[ "$output" != *forged* && "$output" == *"   UNREADABLE: the weekly line of this project held a line break and is not shown (look for the break in "* ]] || { echo "$output"; false; }
    [[ "$output" == *"2 projects, 0 open for you, 2 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
}

# ---- a stop before the write that is no refusal (docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md) ----

@test "answer: a stop with status 1 that is no refusal is NOT WRITTEN with the line to paste, once; answer-file prints it for that line and goes on" {
    offmain alpha; a="$BATS_TEST_TMPDIR/alpha"; f="$BATS_TEST_TMPDIR/answers.txt"; c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    # check_answer failing with status 1 for Q-002 only: under set -e answer stops with 1, the status board.sh exits with for a refusal.
    printf '%s\n' 'eval "orig_$(declare -f check_answer)"; check_answer() { [ "$1" != Q-002 ] || return 1; orig_check_answer "$@"; }' >> "$c/lib/dev-cycle-read.sh"
    BEFORE="$(git -C "$a" rev-parse main)"; board "$c/board.sh" answer alpha Q-002 'done'
    refused alpha "the board stopped (exit 1) before moving alpha's main"
    [[ "$output" == *"Paste this into that repo's session instead:"$'\n'"Q-002: done (owner, board "* ]] || { echo "$output"; false; }
    [ "$(grep -c 'NOT WRITTEN' <<< "$output")" -eq 1 ] || { echo "$output"; false; }
    # A refusal is still printed once, not a second time by the catch-all.
    BEFORE="$(git -C "$a" rev-parse main)"; board "$c/board.sh" answer alpha Q-099 x; refused alpha "Q-099: no such entry"
    [ "$(grep -c 'NOT WRITTEN' <<< "$output")" -eq 1 ] || { echo "$output"; false; }
    printf '%s\n' "== alpha" '   Q-002  you: terminal     run-the-paste: done' '   Q-001  you: judgment     pick-a-name: [1]' > "$f"
    A0="$(git -C "$a" rev-parse main)"; board "$c/board.sh" answer-file "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: the board stopped (exit 1) before moving alpha's main"$'\n'"Paste this into that repo's session instead:"$'\n'"Q-002: done (owner, board "*"WRITTEN to $a: Q-001 · pick-a-name"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 written, 1 not written, 0 ignored lines; exit 1"* ]] && moved alpha || { echo "$output"; false; }
    run cat "$HOME/.local/state/claude-board/runs.log"
    [[ "$output" == *" answer Q-002 printed"*" answer Q-099 printed"*" answer Q-002 printed"*" answer Q-001 written"* ]] || { echo "$output"; false; }
}

@test "answer: a temp directory that cannot be made is NOT WRITTEN with the line to paste; answer-file goes on to the next line; none at all refuses the run (exit 2)" {
    offmain alpha; offmain beta; a="$BATS_TEST_TMPDIR/alpha"; f="$BATS_TEST_TMPDIR/answers.txt"
    # A mkdir that fails for the paths MKFAIL (a case pattern) names; any other mkdir runs as usual.
    m="$BATS_TEST_TMPDIR/mkshim"; mkdir "$m"
    # shellcheck disable=SC2016  # the shim expands $* and $MKFAIL when it runs
    printf '#!/bin/sh\ncase "$*" in $MKFAIL) echo "mkdir: cannot create directory" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$(command -v mkdir)" > "$m/mkdir"; chmod +x "$m/mkdir"
    # answer's own directory, $TMP/a.
    BEFORE="$(git -C "$a" rev-parse main)"; MKFAIL='*/claude-board.*/a' PATH="$m:$PATH" board "$BOARD" answer alpha Q-001 '[1]'
    refused alpha "the board cannot make its temp directory $BATS_TEST_TMPDIR/claude-board."
    [ "$(grep -c 'NOT WRITTEN' <<< "$output")" -eq 1 ] || { echo "$output"; false; }
    # The same for one line of a file (line 2's directory is f2); the next line is written.
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' "== beta" '   Q-001  you: judgment     pick-a-name: [2]' > "$f"
    MKFAIL='*/f2/a' PATH="$m:$PATH" af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: the board cannot make its temp directory "*"Paste this into that repo's session instead:"$'\n'"Q-001: [1] (owner, board "*"WRITTEN to $BATS_TEST_TMPDIR/beta: Q-001 · pick-a-name"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 written, 1 not written, 0 ignored lines; exit 1"* ]] && still alpha && moved beta || { echo "$output"; false; }
    # The line's own directory, which answer-file makes before answer runs.
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' "== beta" '   Q-002  you: terminal     run-the-paste: done' > "$f"
    MKFAIL='*/f2' PATH="$m:$PATH" af "$f"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: the board cannot make its temp directory "*"Paste this into that repo's session instead:"$'\n'"Q-001: [1] (owner, board "*"WRITTEN to $BATS_TEST_TMPDIR/beta: Q-002 · run-the-paste"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 written, 1 not written, 0 ignored lines; exit 1"* ]] && still alpha && moved beta || { echo "$output"; false; }
    # No temp directory at all: the run refuses before reading any repo, for the answer and the listing alike.
    BEFORE="$(git -C "$a" rev-parse main)"
    TMPDIR="$BATS_TEST_TMPDIR/none" board "$BOARD" answer alpha Q-001 '[1]'
    [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: no temp directory could be made under $BATS_TEST_TMPDIR/none"* ]] || { echo "$output"; false; }
    TMPDIR="$BATS_TEST_TMPDIR/none" board
    [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: no temp directory could be made under $BATS_TEST_TMPDIR/none"* ]] || { echo "$output"; false; }
    [ "$(git -C "$a" rev-parse main)" = "$BEFORE" ]
}

@test "answer: a write the board cannot note in its temp directory is reported as written, never NOT WRITTEN; a message that cannot be written changes no verdict" {
    offmain alpha; offmain beta; a="$BATS_TEST_TMPDIR/alpha"
    # A git shim that, once the board's update-ref has moved main, puts a dangling
    # symlink where the board's "moved" marker goes, so the marker cannot be made.
    real="$(command -v git)"; g="$BATS_TEST_TMPDIR/gitshim"; mkdir "$g"
    # shellcheck disable=SC2016  # the shim expands $*, $@ and $TMPDIR when it runs
    printf '#!/bin/sh\ncase "$*" in *"update-ref -m board: answer"*) "%s" "$@" || exit; for d in "$TMPDIR"/claude-board.*; do ln -s "$d/none/x" "$d/moved"; done; exit 0 ;; esac\nexec "%s" "$@"\n' "$real" "$real" > "$g/git"; chmod +x "$g/git"
    BEFORE="$(git -C "$a" rev-parse main)"
    PATH="$g:$PATH" board "$BOARD" answer alpha Q-001 '[1]'
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    [[ "$output" == *"alpha's main has the answer, but the board stopped after writing it (no file could be made in $BATS_TEST_TMPDIR/claude-board."* && "$output" != *"NOT WRITTEN"* ]] || { echo "$output"; false; }
    [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ]
    # The same with a stderr that cannot be written (/dev/full): that message is lost, and
    # the board's own exit is still 0, with no NOT WRITTEN. DEV_CYCLE_SCRUBBED puts the
    # board's stderr straight on /dev/full; in the owner's run a scrub pipe sits between
    # (scrub_reexec, lib/dev-cycle-read.sh), where the echo succeeds and the pipe's own
    # failure can still make the exit 1 (the research doc's "Left" list), so these
    # sub-cases cover the board's part only.
    BEFORE="$(git -C "$a" rev-parse main)"
    DEV_CYCLE_SCRUBBED=1 PATH="$g:$PATH" run bash -c 'exec bash "$@" 2>/dev/full' _ "$BOARD" answer alpha Q-002 'done'
    [ ! -e "$SENTINEL" ] && [ "$status" -eq 0 ] && [[ "$output" != *"NOT WRITTEN"* ]] || { echo "$status: $output"; false; }
    [ "$(git -C "$a" rev-parse main~1)" = "$BEFORE" ]
    # A stop after main moved with the marker made (stdout cannot be written, so the
    # WRITTEN line fails) and stderr unwritable too: still exit 0, the answer is on main.
    b="$BATS_TEST_TMPDIR/beta"; BEFORE="$(git -C "$b" rev-parse main)"
    DEV_CYCLE_SCRUBBED=1 run bash -c 'exec bash "$@" > /dev/full 2>&1' _ "$BOARD" answer beta Q-001 '[1]'
    [ ! -e "$SENTINEL" ] && [ "$status" -eq 0 ] || { echo "$status: $output"; false; }
    [ "$(git -C "$b" rev-parse main~1)" = "$BEFORE" ]
    # A refusal whose run-log line and stderr message both fail is still printed once
    # (the run log's directory is a file here), exit 1.
    mkdir -p "$HOME/.local/state"; rm -rf "$HOME/.local/state/claude-board"; : > "$HOME/.local/state/claude-board"
    BEFORE="$(git -C "$b" rev-parse main)"
    DEV_CYCLE_SCRUBBED=1 run bash -c 'exec bash "$@" 2>/dev/full' _ "$BOARD" answer beta Q-099 x
    [ ! -e "$SENTINEL" ] && refused beta "Q-099: no such entry"
    [ "$(grep -c 'NOT WRITTEN' <<< "$output")" -eq 1 ] || { echo "$output"; false; }
    # A refusal before any repo is read keeps its exit 2 when its message cannot be written.
    DEV_CYCLE_SCRUBBED=1 BOARD_REGISTRY="$BATS_TEST_TMPDIR/no-registry" run bash -c 'exec bash "$@" 2>/dev/full' _ "$BOARD" answer beta Q-002 x
    [ ! -e "$SENTINEL" ] && [ "$status" -eq 2 ] || { echo "$status: $output"; false; }
}

@test "answer: a directory that cannot be entered is NOT WRITTEN with the line to paste, and answer-file goes on to the next line; a registry that cannot be read refuses the run (exit 2)" {
    [ "$(id -u)" -ne 0 ] || skip "root ignores the permissions this relies on"
    offmain alpha; offmain beta; a="$BATS_TEST_TMPDIR/alpha"; f="$BATS_TEST_TMPDIR/answers.txt"
    # The registry line is a directory, but cd into it fails (the mode goes back before anything is asserted).
    BEFORE="$(git -C "$a" rev-parse main)"
    chmod 000 "$a"; board "$BOARD" answer alpha Q-001 '[1]'; chmod 755 "$a"
    refused alpha "the directory $a cannot be entered"
    [ "$(grep -c 'NOT WRITTEN' <<< "$output")" -eq 1 ] || { echo "$output"; false; }
    printf '%s\n' "== alpha" '   Q-001  you: judgment     pick-a-name: [1]' "== beta" '   Q-001  you: judgment     pick-a-name: [2]' > "$f"
    A0="$BEFORE"; B0="$(git -C "$BATS_TEST_TMPDIR/beta" rev-parse main)"
    chmod 000 "$a"; board "$BOARD" answer-file "$f"; chmod 755 "$a"
    [ "$status" -eq 1 ] || { echo "$output"; false; }
    [[ "$output" == *"NOT WRITTEN to alpha: the directory $a cannot be entered"*"Paste this into that repo's session instead:"$'\n'"Q-001: [1] (owner, board "*"WRITTEN to $BATS_TEST_TMPDIR/beta: Q-001 · pick-a-name"* ]] || { echo "$output"; false; }
    [[ "$output" == *"1 written, 1 not written, 0 ignored lines; exit 1"* ]] && still alpha && moved beta || { echo "$output"; false; }
    # The registry is a file the board cannot read: the run refuses before reading any repo, in every mode.
    BEFORE="$(git -C "$a" rev-parse main)"
    for mode in list answer file; do
        chmod 000 "$BOARD_REGISTRY"
        case $mode in
            list) board ;;
            answer) board "$BOARD" answer alpha Q-001 '[1]' ;;
            file) board "$BOARD" answer-file "$f" ;;
        esac
        chmod 644 "$BOARD_REGISTRY"
        [ "$status" -eq 2 ] && [[ "$output" == *"refusing to run: the registry $BOARD_REGISTRY cannot be read"* && "$output" != *"NOT WRITTEN"* ]] || { echo "[$mode] $output"; false; }
    done
    [ "$(git -C "$a" rev-parse main)" = "$BEFORE" ]
}

# ---- the HTML page, board.sh html (docs/working/research-2026-11-24-board-html.md) ----

# static PAGE: no script, no external resource or embed, no link but file:// ones.
STATIC_BAD=(-e '<script' -e 'src=' -e 'url(' -e '@import' -e '<link' -e '<iframe' -e '<img' -e '<object' -e '<embed'
    -e '<form' -e '<base' -e 'http-equiv' -e 'https\?://' -e 'javascript:' -e 'data:' -e ' on[a-z]*=')
static() {
    ! grep -qi "${STATIC_BAD[@]}" -- "$1" || { echo "not static:"; grep -ni "${STATIC_BAD[@]}" -- "$1"; return 1; }
    ! grep -o 'href="[^"]*"' -- "$1" | grep -qv '^href="file:///' || { echo "a link that is not file://:"; grep -o 'href="[^"]*"' -- "$1"; return 1; }
}
# colof NAME PAGE: the column id holding NAME's card ("" for none).
colof() { awk -v h="<h3>$1</h3>" '/^<section class="col" id="/ { c = $0; sub(/^<section class="col" id="col-/, "", c); sub(/">$/, "", c) } $0 == h { print c }' "$2"; }
# quiet NAME: answer NAME's two open entries, so nothing is open for the owner.
quiet() {
    ( cd "$BATS_TEST_TMPDIR/$1" && sed -i 's/^\(\*\*Needs:\*\* you: .* · \*\*Status:\*\*\) OPEN$/\1 ANSWERED/' docs/working/questions.md
      printf '\nQ-001: [1]\nQ-002: done\n' >> docs/working/questions.md && bash "$QS" index >/dev/null && bash "$QS" check >/dev/null 2>&1 )
}
# addentry NAME ID SLUG ROUTE OPENED: one more open entry on NAME's main.
addentry() {
    printf '\n### %s · %s\n**Needs:** %s · **Opened:** %s · **Status:** OPEN\n\nWhat now?\n' "${@:2}" >> "$BATS_TEST_TMPDIR/$1/docs/working/questions.md"
    ( cd "$BATS_TEST_TMPDIR/$1" && bash "$QS" index >/dev/null && bash "$QS" check >/dev/null )
}

@test "html: each project in the first column it matches, the rule in the footer, exit 0" {
    export BOARD_TODAY=2026-11-24
    mkrepo wait; addentry wait Q-005 try-the-game 'you: walkthrough' 2026-11-02; commit "$BATS_TEST_TMPDIR/wait"
    mkrepo play; quiet play; addentry play Q-005 try-the-game 'you: walkthrough' 2026-11-02
    GIT_COMMITTER_DATE='2026-11-24T12:00:00' commit "$BATS_TEST_TMPDIR/play"
    mkrepo act; quiet act; GIT_COMMITTER_DATE='2026-11-17T12:00:00' commit "$BATS_TEST_TMPDIR/act"
    mkrepo park; quiet park; GIT_COMMITTER_DATE='2026-11-16T12:00:00' commit "$BATS_TEST_TMPDIR/park"
    board "$BOARD" html
    p="$HOME/board.html"
    [ "$status" -eq 0 ] && [[ "$output" == *"board: wrote the page $p"* ]] || { echo "$output"; false; }
    # The listing prints as without html.
    [[ "$output" == *"== $BATS_TEST_TMPDIR/wait"$'\n'"   main "* && "$output" == *"4 projects, 4 open for you, 0 unreadable or refused; exit 0"* ]] || { echo "$output"; false; }
    [ "$(colof wait "$p")" = waiting ] && [ "$(colof play "$p")" = playable ] || { cat "$p"; false; }
    [ "$(colof act "$p")" = active ] && [ "$(colof park "$p")" = parked ] || { cat "$p"; false; }
    grep -q '<footer><p>Each project sits in the first column it matches: Waiting on you, any open you: judgment or you: terminal entry' "$p"
    static "$p"
    # The listing html prints is the plain listing, plus the one line naming the page.
    html_out="$(printf '%s\n' "$output" | grep -vxF "board: wrote the page $p")"; board
    [ "$html_out" = "$output" ] || { diff <(echo "$html_out") <(echo "$output"); false; }
    # The page is mode 0600; a symlink at OUT is replaced, never written through.
    [ "$(stat -c %a "$p")" = 600 ]
    echo keep > "$BATS_TEST_TMPDIR/target"; ln -s "$BATS_TEST_TMPDIR/target" "$BATS_TEST_TMPDIR/link.html"
    board "$BOARD" html "$BATS_TEST_TMPDIR/link.html"
    [ "$status" -eq 0 ] && [ ! -L "$BATS_TEST_TMPDIR/link.html" ] && [ "$(cat "$BATS_TEST_TMPDIR/target")" = keep ] || { echo "$output"; false; }
    # A symlink to a directory is a directory: refused.
    ln -s "$BATS_TEST_TMPDIR" "$BATS_TEST_TMPDIR/dirlink"; board "$BOARD" html "$BATS_TEST_TMPDIR/dirlink"
    [ "$status" -eq 2 ] || { echo "$output"; false; }
}

@test "html: a card's entries oldest first within each route, with ages, the watch count and a file:// weekly link; the template is the listing's lines" {
    export BOARD_TODAY=2026-11-24
    mkrepo alpha; a="$BATS_TEST_TMPDIR/alpha"
    addentry alpha Q-006 older-one 'you: judgment' 2026-10-30
    mkdir -p "$a/docs/working/weekly"; echo w > "$a/docs/working/weekly/2026-11-20.md"; commit "$a"
    board "$BOARD" html "$BATS_TEST_TMPDIR/out.html"
    p="$BATS_TEST_TMPDIR/out.html"
    [ "$status" -eq 0 ] || { echo "$output"; false; }
    got="$(grep -o '<code>Q-[0-9]*</code>' "$p" | paste -sd' ')"
    [ "$got" = "<code>Q-006</code> <code>Q-001</code> <code>Q-002</code>" ] || { echo "$got"; false; }
    grep -qF '<span class="age">25 days ago, opened 2026-10-30</span>' "$p"
    grep -qF '· 1 open watch</p>' "$p"
    grep -qF "weekly: <a href=\"file://$a/docs/working/weekly/2026-11-20.md\">$a/docs/working/weekly/2026-11-20.md</a> (2026-11-20)</p>" "$p" || { grep weekly "$p"; false; }
    # The template: the listing's head and entry lines, in its order.
    tpl="$(awk '/^<pre>/ { f = 1; sub(/^<pre>/, "") } f { e = sub(/<\/pre>$/, ""); print; if (e) exit }' "$p")"
    want="$(printf '%s\n' "$output" | grep -e '^== ' -e '^   Q-')"
    [ "$tpl" = "$want" ] || { echo "[$tpl] vs [$want]"; false; }
    static "$p"
}

@test "html: repo text holding <, & and quotes is escaped; UNREADABLE, a stopped read and NOT COMPARED show as alarms; exit 1 and still written" {
    mkrepo 'odd<b&"c'"'"; o="$BATS_TEST_TMPDIR/odd<b&\"c'"
    printf '\n### Q-9 · <script>alert("x")</script> & co\n' >> "$o/docs/working/questions.md"; commit "$o"
    mkrepo beta; hfile "$BATS_TEST_TMPDIR/beta/docs/harness-feedback.md" beta F-001; commit "$BATS_TEST_TMPDIR/beta"
    mkcw; git clone -q "$CW" "$BATS_TEST_TMPDIR/cw2"; echo "$BATS_TEST_TMPDIR/cw2" >> "$BOARD_REGISTRY"
    board "$BOARD" html
    p="$HOME/board.html"
    [ "$status" -eq 1 ] && [[ "$output" == *"board: wrote the page"* ]] || { echo "$output"; false; }
    grep -qF '<h3>odd&lt;b&amp;&quot;c&#x27;</h3>' "$p"
    grep -qF '<p class="alarm">UNREADABLE (questions.sh check: ✗ questions.md: malformed entry heading: ### Q-9 · &lt;script&gt;alert(&quot;x&quot;)&lt;/script&gt; &amp; co)</p>' "$p" || { cat "$p"; false; }
    grep -qF '<p class="alarm">feedback NOT COMPARED: 2 registered repos hold the harness' "$p"
    # A project whose questions could not be read goes where the owner looks first.
    [ "$(colof 'odd&lt;b&amp;&quot;c&#x27;' "$p")" = waiting ]
    static "$p"
    # A read that stops part way: its entries are unknown, so Waiting on you, with the stop shown.
    : > "$BOARD_REGISTRY"; mkrepo alpha; c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    printf '%s\n' 'check_answer() { [ "$1" != Q-002 ] || return 7; echo "open $1"; }' >> "$c/lib/dev-cycle-read.sh"
    board "$c/board.sh" html
    [ "$status" -eq 1 ] && [ "$(colof alpha "$p")" = waiting ] || { echo "$output"; cat "$p"; false; }
    grep -qF '<p class="alarm">UNREADABLE: the board stopped reading this repo (exit 7)</p>' "$p"
    ! grep -q 'Q-001' "$p"
}

@test "html: a bad registry line is on the page; the page path from the argument, BOARD_HTML, or ~/board.html; refusals exit 2" {
    mkrepo alpha; echo relative/path >> "$BOARD_REGISTRY"
    mkdir "$BATS_TEST_TMPDIR/here"; cd "$BATS_TEST_TMPDIR/here"
    board "$BOARD" html rel.html
    [ "$status" -eq 1 ] && [ -f "$BATS_TEST_TMPDIR/here/rel.html" ] || { echo "$output"; false; }
    grep -qF '<p class="alarm">REGISTRY LINE 2: not an absolute path: relative/path</p>' rel.html
    BOARD_HTML="$BATS_TEST_TMPDIR/env.html" board "$BOARD" html
    [ -f "$BATS_TEST_TMPDIR/env.html" ] && [ ! -e "$HOME/board.html" ]
    BOARD_HTML="$BATS_TEST_TMPDIR/env.html" board "$BOARD" html "$BATS_TEST_TMPDIR/arg.html"
    [ -f "$BATS_TEST_TMPDIR/arg.html" ]
    for a in "html a b" "html $BATS_TEST_TMPDIR/here" "html $BATS_TEST_TMPDIR/nodir/x.html"; do
        # shellcheck disable=SC2086  # one argument per word
        board "$BOARD" $a
        [ "$status" -eq 2 ] || { echo "[$a] $output"; false; }
    done
    board "$BOARD" html "$BATS_TEST_TMPDIR/here"; [[ "$output" == *"refusing to run: the page's path $BATS_TEST_TMPDIR/here is a directory"* ]]
    board "$BOARD" html "$BATS_TEST_TMPDIR/nodir/x.html"; [[ "$output" == *"the page's directory $BATS_TEST_TMPDIR/nodir/ does not exist"* ]]
    [ ! -e "$BATS_TEST_TMPDIR/nodir" ]
}

@test "html: a file at OUT that is no page of the board's is left as it is, refused before any repo is read (exit 2); a symlink there is replaced; an OUT shaped like a flag is refused" {
    mkrepo alpha; mkdir "$BATS_TEST_TMPDIR/here"; cd "$BATS_TEST_TMPDIR/here"
    # html for answer-file, one word's slip: the owner's answers file is not turned into a page.
    printf '== alpha\n   Q-001  you: judgment     pick-a-name: [1]\n' > answers.txt; cp answers.txt keep.txt; : > empty.html
    for f in answers.txt empty.html; do
        board "$BOARD" html "$f"
        [ "$status" -eq 2 ] && [[ "$output" == "board: refusing to run: $BATS_TEST_TMPDIR/here/$f exists and is not a page board.sh html wrote, so it is left as it is (move it away, or give another path)" ]] || { echo "$output"; false; }
    done
    cmp -s answers.txt keep.txt && [ ! -s empty.html ] && [ "$(ls -A | sort | tr '\n' ' ')" = "answers.txt empty.html keep.txt " ]
    # Nor a file that only holds the page's mark (the renderer's own source does), notes that quote a whole page
    # below a line of their own, a file that cannot be read, or a FIFO, which is refused without waiting on it
    # (a plain open of one waits for a writer: the run would hang).
    board "$BOARD" html page.html; [ "$status" -eq 0 ] || { echo "$output"; false; }
    cp "$REPO_ROOT/scripts/lib/board-html.py" renderer.py; cp renderer.py renderer.keep; echo secret > locked.html; chmod 000 locked.html; mkfifo pipe.html
    { echo "notes on the page:"; cat page.html; } > notes.html; cp notes.html notes.keep
    for f in renderer.py pipe.html notes.html; do
        run timeout 30 bash "$BOARD" html "$f"
        [ "$status" -eq 2 ] && [[ "$output" == "board: refusing to run: $BATS_TEST_TMPDIR/here/$f exists and is not a page board.sh html wrote, so it is left as it is"* ]] || { echo "[$f: $status] $output"; false; }
    done
    board "$BOARD" html locked.html
    [ "$status" -eq 2 ] && [[ "$output" == "board: refusing to run: $BATS_TEST_TMPDIR/here/locked.html exists and cannot be read (Permission denied), so it is left as it is"* ]] || { echo "$output"; false; }
    chmod 600 locked.html
    cmp -s renderer.py renderer.keep && cmp -s notes.html notes.keep && [ -p pipe.html ] && [ "$(cat locked.html)" = secret ] && [ ! -e "$SENTINEL" ]
    rm renderer.py renderer.keep pipe.html locked.html notes.html notes.keep
    # A page the board wrote is replaced, and so is a symlink (the link, never the file it names).
    board "$BOARD" html page.html; [ "$status" -eq 0 ] || { echo "$output"; false; }
    board "$BOARD" html page.html; [ "$status" -eq 0 ] || { echo "$output"; false; }
    ln -s answers.txt link.html; board "$BOARD" html link.html
    [ "$status" -eq 0 ] && [ ! -L link.html ] && head -1 link.html | grep -qx '<!doctype html>' && cmp -s answers.txt keep.txt || { echo "$output"; false; }
    # A page from before pages carried the generator line (the same first lines without it) is the board's too.
    grep -vF '<meta name="generator"' page.html > old.html; [ "$(wc -l < old.html)" -eq "$(( $(wc -l < page.html) - 1 ))" ]
    board "$BOARD" html old.html
    [ "$status" -eq 0 ] && grep -qF '<meta name="generator"' old.html || { echo "$output"; false; }
    # The renderer's own check wants an absolute path, as its write does.
    run python3 -I "$REPO_ROOT/scripts/lib/board-html.py" --may-replace answers.txt
    [ "$status" -eq 1 ] && [[ "$output" == "board-html: usage: "* ]] || { echo "$output"; false; }
    # html takes no flag.
    for a in --help --dry-run -; do
        board "$BOARD" html "$a"
        [ "$status" -eq 2 ] && [[ "$output" == "board: html takes no flag: $a (./$a names a file of that name)" ]] && [ ! -e "./$a" ] || { echo "[$a] $output"; false; }
    done
    board "$BOARD" html ./-x.html; [ "$status" -eq 0 ] && [ -f ./-x.html ] || { echo "$output"; false; }
    # A relative BOARD_REGISTRY or TMPDIR names a file or directory in the caller's directory, as a relative OUT does.
    cp "$BOARD_REGISTRY" reg; mkdir tmp; BOARD_REGISTRY=reg TMPDIR=tmp board
    [ "$status" -eq 0 ] && [[ "$output" == *"== $BATS_TEST_TMPDIR/alpha"* ]] && [ -z "$(ls -A tmp)" ] || { echo "$output"; false; }
    # The write asks again: a file that turns up at OUT after the first check is still not replaced (exit 1).
    run python3 -I "$REPO_ROOT/scripts/lib/board-html.py" "$PWD/answers.txt" 2026-11-20 counts /dev/null
    [ "$status" -eq 1 ] && [[ "$output" == "board-html: $BATS_TEST_TMPDIR/here/answers.txt exists and is not a page board.sh html wrote"* ]] && cmp -s answers.txt keep.txt || { echo "$output"; false; }
}

@test "html: a render or write that fails leaves the old page as it was and no temp file, and exits 1" {
    mkrepo alpha; d="$BATS_TEST_TMPDIR/pages"; mkdir "$d"
    # The old page: one the board wrote (it starts as every page does), or the board would not replace it at all.
    BOARD_TODAY=2026-11-01 board "$BOARD" html "$d/board.html"; [ "$status" -eq 0 ] || { echo "$output"; false; }
    old="$(cat "$d/board.html")"; [[ "$old" == *"Project board, 2026-11-01"* ]]
    c="$BATS_TEST_TMPDIR/copy"; mkdir -p "$c/lib"
    cp "$BOARD" "$QS" "$REPO_ROOT/scripts/harness-feedback.py" "$c/"; cp "$REPO_ROOT"/scripts/lib/{dev-cycle-read.sh,board-collect.sh,board-answer.sh,board-answer-file.sh,board-html.py} "$c/lib/"
    # A record the page does not know: the render refuses before any file exists.
    printf '%s\n' 'collect_repo() { rec bogus x; rec end 0; }' >> "$c/lib/board-collect.sh"
    board "$c/board.sh" html "$d/board.html"
    [ "$status" -eq 1 ] && [[ "$output" == *"board: the page was not written to $d/board.html: board-html: "*"unknown type 'bogus'"* ]] || { echo "$output"; false; }
    # The listing names it in the project's block, and counts the project.
    [[ "$output" == *$'\n'"== $BATS_TEST_TMPDIR/alpha"$'\n'"   UNREADABLE: the board could not read its own record of this project (a record of a type it does not know)"$'\n'*"1 project, 0 open for you, 1 unreadable or refused; exit 1"* ]] || { echo "$output"; false; }
    [ "$(cat "$d/board.html")" = "$old" ] && [ "$(ls -A "$d")" = board.html ]
    # A main or entry record of the wrong shape, and a last record cut short: the listing refuses them as the page does.
    for fake in 'rec main 2026-11-01' 'rec main 2026-11-01 many' 'rec main "" 3' 'rec entry Q-001 "you: judgment" slug' 'rec end many' 'printf "end\0" >> "$REC"' 'printf "end\t0" >> "$REC"'; do
        cp "$REPO_ROOT/scripts/lib/board-collect.sh" "$c/lib/"; printf 'collect_repo() { %s; }\n' "$fake" >> "$c/lib/board-collect.sh"
        board "$c/board.sh" html "$d/board.html"
        [ "$status" -eq 1 ] && [[ "$output" == *"   UNREADABLE: the board could not read its own record of this project ("*"board: the page was not written to $d/board.html: board-html: "* ]] || { echo "[$fake] $output"; false; }
        [[ "$output" != *"open watch"* && "$output" != *"   Q-001"* ]] || { echo "[$fake] $output"; false; }
        [ "$(cat "$d/board.html")" = "$old" ]
    done
    # A directory the page cannot be written in.
    chmod 555 "$d"
    board "$BOARD" html "$d/board.html"
    chmod 755 "$d"
    [ "$status" -eq 1 ] && [[ "$output" == *"board: the page was not written to $d/board.html: board-html: "* ]] || { echo "$output"; false; }
    [ "$(cat "$d/board.html")" = "$old" ] && [ "$(ls -A "$d")" = board.html ]
    # A write that fails part way (the temp file filled): renamed never, removed.
    run python3 -I - "$REPO_ROOT/scripts/lib/board-html.py" "$d" <<'PY'
import importlib.util, os, sys
spec = importlib.util.spec_from_file_location("bh", sys.argv[1]); bh = importlib.util.module_from_spec(spec); spec.loader.exec_module(bh)
real = os.fdopen
class Full:
    def __init__(self, f): self.f = f
    def __enter__(self): return self
    def __exit__(self, *a): self.f.close()
    def write(self, s): self.f.write(s[:10]); raise OSError(28, "No space left on device")
bh.os.fdopen = lambda fd, *a, **k: Full(real(fd, *a, **k))
try:
    bh.write(os.path.join(sys.argv[2], "board.html"), "<!doctype html>new page")
except OSError as e:
    print("refused:", e)
PY
    [[ "$output" == "refused: [Errno 28] No space left on device" ]] || { echo "$output"; false; }
    [ "$(cat "$d/board.html")" = "$old" ] && [ "$(ls -A "$d")" = board.html ]
    # And a good run replaces it whole.
    BOARD_TODAY=2026-11-02 board "$BOARD" html "$d/board.html"
    [ "$status" -eq 0 ] && head -1 "$d/board.html" | grep -qx '<!doctype html>' && grep -q 'Project board, 2026-11-02' "$d/board.html" && [ "$(ls -A "$d")" = board.html ]
}
