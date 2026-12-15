#!/usr/bin/env bats
# @category fast
# Contract tests for scripts/override-log-prefilter.py, the pre-filter the
# code-review skill's Step 3.5 runs in place of reading
# docs/reviews/override-log.md whole. The golden case pins which fixture rows
# each rule keeps and drops; each refusal case asserts exit 2 and the named
# gap, the fall-through the skill turns into a full read. The fixture is a
# local git repo; the script runs python3 and git only.

bats_require_minimum_version 1.5.0

load ../lib/hermetic-env

fail() { printf '%s\n' "$*" >&2; return 1; }

setup() {
    pin_hermetic_locale
    # shellcheck disable=SC2046  # word splitting is wanted: one name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    PF="$REPO_ROOT/scripts/override-log-prefilter.py"
    R="$BATS_TEST_TMPDIR/repo"
    git init -q -b main "$R"
    mkdir -p "$R/scripts" "$R/docs/working" "$R/docs/reviews"
    printf '#!/bin/bash\ndo_thing() {\n  a\n  b\n  c\n  d\n  echo one\n}\n' > "$R/scripts/tool.sh"
    printf 'echo other\n' > "$R/scripts/other.sh"
    printf 'notes\n' > "$R/docs/working/other.md"
    git -C "$R" add -A && git -C "$R" commit -q -m base
    git -C "$R" switch -q -c feat/x
    # do_thing's body changes below its own line, so only the hunk header
    # names it; check() is new, a plain word the ident rule must not use.
    printf '#!/bin/bash\ndo_thing() {\n  a\n  b\n  c\n  d\n  echo two\n}\ncheck() {\n  :\n}\n' > "$R/scripts/tool.sh"
    printf 'The design reads `hooks/guard.py` and calls `do_thing`.\n' > "$R/docs/working/research.md"
    printf 'Rubric cites `far/away.sh:3`.\n' > "$R/docs/reviews/rubric.md"
    git -C "$R" add -A && git -C "$R" commit -q -m change
    SHA7=$(git -C "$R" rev-parse --short=7 HEAD)
    write_log "$R/docs/reviews/override-log.md"
}

# The log's prose, the header and one row per rule, plus rows each rule must
# drop. SHA7 is replaced with the branch commit's short hash.
write_log() {
    cat > "$1" <<'EOF'
# Code Review Override Log

Prose that names `scripts/tool.sh` outside the table is never a row.

## Entries

<!--
Add new entries at the top.
-->

| Date | PR ref | Finding | Original verdict | Override verdict | Reason |
|---|---|---|---|---|---|
| 2026-01-01 | `a` | full path `scripts/tool.sh:3` (security) | 🟢 Consider | Won't-Fix | r1 |
| 2026-01-02 | `b` | bare name tool.sh:9 | 🟢 Consider | Won't-Fix | r2 |
| 2026-01-03 | `c` | sibling `scripts/other.sh:1` | 🟢 Consider | Defer | r3 |
| 2026-01-04 | `d` | `do_thing` moved from `lib/far.sh` | 🟢 Consider | Won't-Fix | r4 |
| 2026-01-05 | `e` | design names `hooks/guard.py:10` | 🟡 Must-Address | Defer | r5 |
| 2026-01-06 | `feat/x` | earlier pass on `elsewhere/z.sh` | 🟢 Consider | Won't-Fix | r6 |
| 2026-01-07 | `f` | commit SHA7 message is wrong, `elsewhere/q.sh` | Fact-check Incorrect | Accepted-immutable | [auto: code-review] r7 |
| 2026-01-08 | `g` | a claim that names no file at all | 🟢 Consider | Won't-Fix | r8 |
| 2026-01-09 | `h` | unrelated `elsewhere/y.sh:4` | 🔴 Must-Fix | Won't-Fix | r9 |
| 2026-01-10 | `i` | another unit's record `docs/working/other.md:2` | 🟢 Consider | Won't-Fix | r10 |
| 2026-01-11 | `j` | a rubric's path `far/away.sh:3` | 🟢 Consider | Won't-Fix | r11 |
| 2026-01-12 | `k` | the check word in `elsewhere/w.sh` | 🟢 Consider | Won't-Fix | r12 |
EOF
    sed -i "s/SHA7/$SHA7/" "$1"
}

@test "golden: each rule keeps its row and drops the rest" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "exit $status: $stderr"
    [[ "${lines[0]}" == "# override-log-prefilter: 8 of 12 rows (log "*" bytes, rows below "*" bytes); range main...HEAD, 3 changed paths, 1 commits, branch feat/x" ]] \
        || fail "summary line: ${lines[0]}"
    expected="$(cat <<EOF
| Date | PR ref | Finding | Original verdict | Override verdict | Reason |
|---|---|---|---|---|---|
L13 path | 2026-01-01 | \`a\` | full path \`scripts/tool.sh:3\` (security) | 🟢 Consider | Won't-Fix | r1 |
L14 path | 2026-01-02 | \`b\` | bare name tool.sh:9 | 🟢 Consider | Won't-Fix | r2 |
L15 subsystem | 2026-01-03 | \`c\` | sibling \`scripts/other.sh:1\` | 🟢 Consider | Defer | r3 |
L16 ident | 2026-01-04 | \`d\` | \`do_thing\` moved from \`lib/far.sh\` | 🟢 Consider | Won't-Fix | r4 |
L17 mention | 2026-01-05 | \`e\` | design names \`hooks/guard.py:10\` | 🟡 Must-Address | Defer | r5 |
L18 branch | 2026-01-06 | \`feat/x\` | earlier pass on \`elsewhere/z.sh\` | 🟢 Consider | Won't-Fix | r6 |
L19 commit | 2026-01-07 | \`f\` | commit $SHA7 message is wrong, \`elsewhere/q.sh\` | Fact-check Incorrect | Accepted-immutable | [auto: code-review] r7 |
L20 nopath | 2026-01-08 | \`g\` | a claim that names no file at all | 🟢 Consider | Won't-Fix | r8 |
EOF
)"
    [ "$(printf '%s\n' "${lines[@]:1}")" = "$expected" ] \
        || fail "rows differ: $(printf '%s\n' "${lines[@]:1}")"
}

@test "the summary's byte counts are the log's and the printed rows'" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ]
    log_bytes=$(wc -c < docs/reviews/override-log.md)
    rows_bytes=$(printf '%s\n' "${lines[@]:1}" | wc -c)
    [[ "${lines[0]}" == *"(log $log_bytes bytes, rows below $rows_bytes bytes)"* ]] \
        || fail "want log $log_bytes, rows $rows_bytes: ${lines[0]}"
}

@test "the log is read, never written" {
    cd "$R" || exit 1
    before=$(git hash-object docs/reviews/override-log.md)
    run python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ]
    [ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]
}

@test "--branch and --log override the defaults" {
    cp "$R/docs/reviews/override-log.md" "$BATS_TEST_TMPDIR/copy.md"
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main...HEAD --branch other --log "$BATS_TEST_TMPDIR/copy.md"
    [ "$status" -eq 0 ]
    [[ "${lines[0]}" == *"7 of 12 rows"*"branch other" ]] || fail "${lines[0]}"
    [[ "$output" != *"L18 branch"* ]] || fail "feat/x row kept under --branch other"
}

@test "a two-dot range lists that range's commits" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main..HEAD
    [ "$status" -eq 0 ]
    [[ "${lines[0]}" == *"1 commits"* ]] || fail "${lines[0]}"
    [[ "$output" == *"L19 commit"* ]] || fail "$output"
}

@test "no matching row is a stated zero, exit 0" {
    cd "$R" || exit 1
    git switch -q -c feat/y main
    printf 'x\n' > lone.txt
    git add lone.txt && git commit -q -m lone
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "$stderr"
    [[ "${lines[0]}" == "# override-log-prefilter: 1 of 12 rows"* ]] || fail "${lines[0]}"
    # Only the row that names no file is left: no path rule could drop it.
    [[ "$output" == *"L20 nopath"* ]] || fail "$output"
}

@test "refuses an empty diff: no changed path is not no match" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range HEAD..HEAD
    [ "$status" -eq 2 ]
    [ -z "$output" ]
    [[ "$stderr" == *"names no changed file; read the log in full"* ]] || fail "$stderr"
}

@test "refuses a range git cannot read and names it" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range nosuchref...HEAD
    [ "$status" -eq 2 ]
    [[ "$stderr" == "override-log-prefilter: git diff"*"exited"* ]] || fail "$stderr"
}

@test "refuses a range that looks like an option" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range=--output=x
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"looks like an option"* ]] || fail "$stderr"
    [ ! -e x ]
}

@test "refuses missing arguments with a full-read message" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF"
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"bad arguments; read the log in full"* ]] || fail "$stderr"
}

@test "refuses a missing log" {
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main...HEAD --log "$BATS_TEST_TMPDIR/none.md"
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"cannot read the log"* ]] || fail "$stderr"
}

@test "refuses a log with no Entries heading" {
    cd "$R" || exit 1
    printf '# Log\n\n| Date | PR ref |\n' > "$BATS_TEST_TMPDIR/bad.md"
    run --separate-stderr python3 "$PF" --range main...HEAD --log "$BATS_TEST_TMPDIR/bad.md"
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"no '## Entries' heading"* ]] || fail "$stderr"
}

@test "refuses an Entries section with no table header" {
    cd "$R" || exit 1
    printf '## Entries\n\nnothing yet\n' > "$BATS_TEST_TMPDIR/bad.md"
    run --separate-stderr python3 "$PF" --range main...HEAD --log "$BATS_TEST_TMPDIR/bad.md"
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"no entries table header"* ]] || fail "$stderr"
}

@test "refuses a line in the table it cannot date, naming the line" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    printf '| undated | `z` | `scripts/tool.sh` | x | y | z |\n' >> "$log"
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"override-log.md:25 is not a dated table row; read the log in full"* ]] || fail "$stderr"
}

@test "refuses a log that is not UTF-8" {
    cd "$R" || exit 1
    printf '## Entries\n\xff\n' > "$BATS_TEST_TMPDIR/bin.md"
    run --separate-stderr python3 "$PF" --range main...HEAD --log "$BATS_TEST_TMPDIR/bin.md"
    [ "$status" -eq 2 ]
    [[ "$stderr" == *"cannot read the log"* ]] || fail "$stderr"
}
