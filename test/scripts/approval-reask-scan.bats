#!/usr/bin/env bats
# @category fast
# scripts/approval-reask-scan.sh on small fixture repositories: an approved
# merge entry (TIP T1), a send-back conflict with main, the loop's merge of
# main (T2), and a second merge entry for T2. Each class, a non-[1] answer, a
# missing tip, no merge entries, an unreadable questions file, --since, and
# that the scan writes nothing to the repository.
# shellcheck disable=SC2016  # gate-file lines and messages hold a literal $NAME

bats_require_minimum_version 1.5.0

STEM=2026-11-01-thing

setup() {
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    SCAN="$REPO_ROOT/scripts/approval-reask-scan.sh"
    # shellcheck disable=SC2046  # word splitting is wanted: one name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
    P="$BATS_TEST_TMPDIR/proj"
    git init -q -b main "$P"
    mkdir -p "$P/docs/working" "$P/docs/reviews" "$P/src"
    printf '# Running questions\n\n## Open\n\n' > "$P/docs/working/questions.md"
    printf '# Running questions archive\n\n## Answered\n\n' > "$P/docs/working/questions-archive.md"
    printf 'base\n' > "$P/src/b.txt"
}

g() { git -C "$P" "$@"; }

entry() {  # ID SLUG OPENED STATUS ANSWERLINE TIP
    printf '### %s · %s\n**Needs:** you: judgment · **Opened:** %s · **Status:** %s\n%s\n\nMerge it?\n\nTIP: %s\n\n' "$@"
}

# scenario FILE [EXTRA]: T1 appends a line to FILE on a branch, main appends
# another, T2 merges main keeping both (main's line first). EXTRA: code (a
# further code commit), fpline (the research doc gains a Failure-pattern
# line), doclines (the research doc gains a plain line). Sets T1, T2.
scenario() {
    local file="$1" extra="${2:-}"
    mkdir -p "$P/$(dirname "$file")"
    printf 'one\n' > "$P/$file"
    g add -A && g commit -q -m base
    g checkout -q -b feat
    printf 'one\nbranch\n' > "$P/$file"
    printf '# Research\n\nFailure-pattern grep: none\n' > "$P/docs/working/research-$STEM.md"
    g add -A && g commit -q -m work
    T1="$(g rev-parse HEAD)"
    g checkout -q main
    printf 'one\nmain\n' > "$P/$file"
    g add -A && g commit -q -m mainside
    g checkout -q feat
    run -1 git -C "$P" merge -q --no-edit main
    printf 'one\nmain\nbranch\n' > "$P/$file"
    g add -A && g commit -q --no-edit
    case "$extra" in
        code) printf 'changed\n' > "$P/src/b.txt"; g commit -q -am more ;;
        fpline) printf 'Failure-pattern skip: none apply\n' >> "$P/docs/working/research-$STEM.md"; g commit -q -am doc ;;
        doclines) printf '\nMerged main; kept both lines.\n' >> "$P/docs/working/research-$STEM.md"; g commit -q -am doc ;;
    esac
    T2="$(g rev-parse HEAD)"
    g checkout -q main
}

# file ANSWER1 [T1 T2]: the two merge entries on main.
file_entries() {
    local a="$1" t1="${2:-$T1}" t2="${3:-$T2}"
    entry Q-001 "merge-$STEM-${t1:0:12}" 2026-11-02 ANSWERED "Q-001: $a" "$t1" >> "$P/docs/working/questions-archive.md"
    entry Q-002 "merge-$STEM-${t2:0:12}" 2026-11-03 OPEN '' "$t2" >> "$P/docs/working/questions.md"
    g add -A && g commit -q -m entries
}

scan() { run bash "$SCAN" "$@" "$P"; }

@test "a resolved conflict in an ordinary file, research doc appended: would-carry" {
    scenario src/a.txt doclines
    file_entries '[1]'
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 would-carry" ]
    [ "${lines[1]}" = "counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=1 cannot-tell=0" ]
}

@test "a code commit after the merge: code-changed" {
    scenario src/a.txt code
    file_entries '[1]'
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 code-changed: the change against main differs" ]
}

@test "a Failure-pattern line appended to the research doc: code-changed" {
    scenario src/a.txt fpline
    file_entries '[1]'
    scan
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 code-changed: the research doc gained a Failure-pattern line" ]
}

@test "the only conflict is in a log the gate unions: union-log" {
    scenario docs/reviews/override-log.md
    file_entries '[1]'
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-log" ]
}

# harness LINE...: a copy of the scan and its lib beside a build-loop.sh made of
# LINE..., so the list's shapes can be tested; hscan runs that copy.
harness() {
    H="$BATS_TEST_TMPDIR/harness"
    mkdir -p "$H/lib"
    cp -- "$SCAN" "$H/approval-reask-scan.sh"
    cp -- "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$H/lib/"
    printf '%s\n' '#!/bin/bash' "$@" > "$H/build-loop.sh"
}
hscan() { run bash "$H/approval-reask-scan.sh" "$P"; }

@test "the failure-pattern list, which the real gate's list holds: union-log" {
    # Runs against the real scripts/build-loop.sh: a rewrite of its list into a
    # shape the scan cannot read fails here, not only in the health check.
    scenario docs/failure-patterns.md
    file_entries '[1]'
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-log" ]
}

@test "the real gate's list lines, copied into a harness, read the failure-pattern log through \$FP_LIB" {
    fp="$(grep -E '^FP_LIB=' "$REPO_ROOT/scripts/build-loop.sh")"
    ul="$(grep -E '^UNION_LOGS=' "$REPO_ROOT/scripts/build-loop.sh")"
    [ "$ul" = 'UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")' ]
    harness "$fp" "$ul"
    scenario docs/failure-patterns.md
    file_entries '[1]'
    hscan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-log" ]
}

@test "a list without the failure-pattern file: union-able; \${NAME} reads too" {
    harness 'X=docs/reviews/override-log.md' 'UNION_LOGS=("${X}")'
    scenario docs/failure-patterns.md
    file_entries '[1]'
    hscan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-able" ]
}

@test "a gate file the reader cannot read through: exit 1, named" {
    g add -A && g commit -q -m init
    harness 'UNION_LOGS=(a)'
    # A perl shim that fails only the UNION_LOGS reader (its body opens the file
    # named in its argv); the lib's output scrub still runs the real perl.
    real="$(command -v perl)"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '%s\n' '#!/bin/bash' 'case "${2-}" in *"my (\$n, \$f) = @ARGV"*) exit 2 ;; esac' "exec \"$real\" \"\$@\"" > "$BATS_TEST_TMPDIR/bin/perl"
    chmod +x "$BATS_TEST_TMPDIR/bin/perl"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" hscan
    [ "$status" -eq 1 ]
    [[ "$output" == *"cannot read $H/build-loop.sh (the gate's UNION_LOGS list)"* ]]
}

@test "plain reads of the list names elsewhere in the gate file are allowed" {
    harness 'F=docs/reviews/override-log.md' 'UNION_LOGS=("$F")' \
        'f() { for u in "${UNION_LOGS[@]}"; do echo "$u" "${#UNION_LOGS[*]}" "${F}" $F "${#F}"; done; }' \
        '# a comment: UNION_LOGS=(other) F=other'
    scenario docs/reviews/override-log.md
    file_entries '[1]'
    hscan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-log" ]
}

@test "a list shape the scan cannot read: exit 1, naming the file (and the line, when there is one)" {
    g add -A && g commit -q -m init
    check() { harness "$@"; hscan; [ "$status" -eq 1 ]; [[ "$output" == *"$H/build-loop.sh"* ]]; }
    check 'UNION_LOGS=(a "$NOPE")'
    [[ "$output" == *"expected one line that names NOPE (any mention but a plain read; see --help), found 0 (lines: none)"* ]]
    check 'F=a' 'F=b' 'UNION_LOGS=("$F")'
    [[ "$output" == *"expected one line that names F (any mention but a plain read; see --help), found 2 (lines: 2,3)"* ]]
    check 'F="$G"' 'UNION_LOGS=("$F")'
    [[ "$output" == *"build-loop.sh:2: F is not a plain F=path line"* ]]
    check 'UNION_LOGS=("$F")' 'F=a'
    [[ "$output" == *"F is set after the UNION_LOGS line (2)"* ]]
    check 'UNION_LOGS=(a $F)'
    [[ "$output" == *'UNION_LOGS item $F is neither a plain path nor "$NAME" / "${NAME}"'* ]]
    check 'UNION_LOGS=(a "$(cat x)")'
    [[ "$output" == *"is neither a plain path"* ]]
    check 'UNION_LOGS=(a' '  b)'
    [[ "$output" == *"build-loop.sh:2: not a one-line UNION_LOGS=(...) list"* ]]
    check 'UNION_LOGS=(a)' 'UNION_LOGS+=(b)'
    [[ "$output" == *"expected one line that names UNION_LOGS (any mention but a plain read; see --help), found 2 (lines: 2,3)"* ]]
    check '# UNION_LOGS=(a)'
    [[ "$output" == *"expected one line that names UNION_LOGS (any mention but a plain read; see --help), found 0 (lines: none)"* ]]
    check 'F=a' 'f() { local F=b; }' 'UNION_LOGS=("$F")'
    [[ "$output" == *"expected one line that names F (any mention but a plain read; see --help), found 2"* ]]
    # Forms that set a name, or expand it with an operator, beyond plain NAME= assignments are seen too.
    for set in 'read -r F <<<b' ': "${F:=b}"' ': "${F=b}"' ': "${F[0]=b}"' ': "${F[a[1]]=b}"' 'exec {F}>/dev/null' 'x=${F:-y}' 'printf -v F b' 'printf -vF b' 'read -aF <<<b' 'wait -pF' 'for F in b; do :; done' 'unset F'; do
        check 'F=a' "$set" 'UNION_LOGS=("$F")'
        [[ "$output" == *"expected one line that names F (any mention but a plain read; see --help), found 2"* ]]
    done
    for set in 'mapfile -t UNION_LOGS < x' 'read -ra UNION_LOGS <<<b' ': "${UNION_LOGS[1]:=b}"' 'unset UNION_LOGS' 'exec {UNION_LOGS}>/dev/null'; do
        check 'UNION_LOGS=(a)' "$set"
        [[ "$output" == *"expected one line that names UNION_LOGS (any mention but a plain read; see --help), found 2 (lines: 2,3)"* ]]
    done
}

@test "a conflict in an instruction file: floor-path" {
    scenario CLAUDE.md
    file_entries '[1]'
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 floor-path" ]
}

@test "a conflict in the gate's own code: floor-path" {
    scenario scripts/build-loop.sh
    file_entries '[1]'
    scan
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 floor-path" ]
}

@test "an earlier entry answered other than [1] is not a re-ask" {
    scenario src/a.txt
    file_entries '[3] add a test'
    scan
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq 1 ]
    [ "${lines[0]}" = "counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0" ]
}

@test "a merge heading with no SHA is named, and ends its stem's chain" {
    scenario src/a.txt
    entry Q-001 "merge-$STEM-${T1:0:12}" 2026-11-02 ANSWERED 'Q-001: [1]' "$T1" >> "$P/docs/working/questions-archive.md"
    entry Q-002 "merge-$STEM-oops" 2026-11-03 ANSWERED 'Q-002: [2]' none >> "$P/docs/working/questions-archive.md"
    entry Q-003 "merge-$STEM-${T2:0:12}" 2026-11-04 OPEN '' "$T2" >> "$P/docs/working/questions.md"
    g add -A && g commit -q -m entries
    scan
    [ "$status" -eq 0 ]
    [ "$output" = "Q-002 - - - cannot-tell: heading not read as merge-STEM-SHA
counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1" ]
}

@test "a tip no longer in the repository: cannot-tell" {
    scenario src/a.txt
    gone=0123456789abcdef0123456789abcdef01234567
    file_entries '[1]' "$gone" "$T2"
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $gone $T2 cannot-tell: tip $gone does not resolve to one commit here" ]
    [ "${lines[1]}" = "counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=1" ]
}

@test "a TIP: line that does not extend the heading's SHA: the heading's SHA is looked up and named" {
    scenario src/a.txt
    entry Q-001 "merge-$STEM-abcdef012345" 2026-11-02 ANSWERED "Q-001: [1]" "$T1" >> "$P/docs/working/questions-archive.md"
    entry Q-002 "merge-$STEM-${T2:0:12}" 2026-11-03 OPEN '' "$T2" >> "$P/docs/working/questions.md"
    g add -A && g commit -q -m entries
    scan
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 abcdef012345 $T2 cannot-tell: tip abcdef012345 does not resolve to one commit here" ]
}

@test "no merge entries: zero counts, exit 0" {
    entry Q-001 some-other-question 2026-11-02 ANSWERED 'Q-001: [1]' none >> "$P/docs/working/questions-archive.md"
    g add -A && g commit -q -m init
    scan
    [ "$status" -eq 0 ]
    [ "$output" = "counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0" ]
}

@test "a questions file missing on the default branch: non-zero, named" {
    g add -A && g commit -q -m init
    g rm -q docs/working/questions-archive.md && g commit -q -m gone
    scan
    [ "$status" -ne 0 ]
    [[ "$output" == *"cannot read docs/working/questions-archive.md: not on the default branch"* ]]
}

@test "a questions file the fence reader refuses: non-zero, named" {
    printf '```\nnever closed\n' >> "$P/docs/working/questions.md"
    g add -A && g commit -q -m init
    scan
    [ "$status" -ne 0 ]
    [[ "$output" == *"cannot read docs/working/questions.md"* ]]
}

@test "--since leaves out a re-ask opened before the date" {
    scenario src/a.txt
    file_entries '[1]'
    scan --since 2026-11-04
    [ "$output" = "counts: code-changed=0 union-log=0 union-able=0 floor-path=0 would-carry=0 cannot-tell=0" ]
    scan --since=2026-11-03
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 would-carry" ]
}

@test "--since names a later entry whose Opened: date is not a real day" {
    scenario src/a.txt
    file_entries '[1]'
    printf '%s\n' "$(sed 's/2026-11-03/2026-11-3/' "$P/docs/working/questions.md")" > "$P/docs/working/questions.md"
    g add -A && g commit -q -m baddate
    scan --since 2026-11-04
    [ "$status" -eq 0 ]
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 cannot-tell: Q-002 has no Opened: date that is a real day (YYYY-MM-DD)" ]
    scan
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 would-carry" ]
}

@test "the scan writes nothing to the repository (objects, refs, index, config)" {
    scenario src/a.txt
    file_entries '[1]'
    snap() { (cd "$P" && find .git -print0 | LC_ALL=C sort -z | xargs -0 ls -ld --time-style=+%s.%N -- && find .git -type f -print0 | LC_ALL=C sort -z | xargs -0 cksum); }
    before="$(snap)"
    scan
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 would-carry" ]
    [ "$(snap)" = "$before" ]
}

@test "bad usage exits 1; --help runs the file directly" {
    run "$SCAN" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage: approval-reask-scan.sh"* ]]
    run bash "$SCAN" --since 2026-13-01 "$P"
    [ "$status" -eq 1 ]
    run bash "$SCAN" --bogus
    [ "$status" -eq 1 ]
}
