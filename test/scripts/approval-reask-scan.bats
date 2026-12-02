#!/usr/bin/env bats
# @category fast
# scripts/approval-reask-scan.sh on small fixture repositories: an approved
# merge entry (TIP T1), a send-back conflict with main, the loop's merge of
# main (T2), and a second merge entry for T2. Each class, a non-[1] answer, a
# missing tip, no merge entries, an unreadable questions file, --since, and
# that the scan writes nothing to the repository.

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

@test "the only conflict is in the failure-pattern list: union-able" {
    scenario docs/failure-patterns.md
    file_entries '[1]'
    scan
    [ "${lines[0]}" = "Q-001 Q-002 $T1 $T2 union-able" ]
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
