#!/usr/bin/env bats
# @category fast
# shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
# scripts/override-log-prefilter.py (code-review Step 3.5): the golden case pins each rule's
# kept and dropped rows; the refusals exit 2. Nothing networked runs.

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
    # A changed line starting "++ " is content, not a file header; \f and \r do not end it.
    printf '++ The\f design reads\r `hooks/guard.py` and calls `do_thing`.\n' > "$R/docs/working/research.md"
    printf 'Rubric cites `far/away.sh:3`.\n' > "$R/docs/reviews/rubric.md"
    git -C "$R" add -A && git -C "$R" commit -q -m change
    SHA7=$(git -C "$R" rev-parse --short=7 HEAD)
    write_log "$R/docs/reviews/override-log.md"
}

# One row per rule, then rows each rule must drop; SHA7 becomes the branch commit.
write_log() {
    cat > "$1" <<'EOF'
# Code Review Override Log

Prose that names `scripts/tool.sh` outside the table is never a row.

## Entries

<!-- Add new entries at the top. -->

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

@test "golden: each rule keeps its row and drops the rest; the log is unchanged" {
    cd "$R" || exit 1
    before=$(git hash-object docs/reviews/override-log.md)
    # Checkout diff config (noprefix, a -diff attribute) must not change what is read.
    printf '*.sh -diff\n' > .git/info/attributes
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true \
        run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "exit $status: $stderr"
    [ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]
    log_bytes=$(wc -c < docs/reviews/override-log.md)
    rows_bytes=$(printf '%s\n' "${lines[@]:1}" | wc -c)
    [[ "${lines[0]}" == "# override-log-prefilter: 8 of 12 rows (log $log_bytes bytes, rows below $rows_bytes bytes); range main...HEAD, 3 changed paths, 1 commits, branch feat/x" ]] \
        || fail "summary line: ${lines[0]}"
    expected="$(cat <<EOF
| Date | PR ref | Finding | Original verdict | Override verdict | Reason |
|---|---|---|---|---|---|
L11 path | 2026-01-01 | \`a\` | full path \`scripts/tool.sh:3\` (security) | 🟢 Consider | Won't-Fix | r1 |
L12 path | 2026-01-02 | \`b\` | bare name tool.sh:9 | 🟢 Consider | Won't-Fix | r2 |
L13 subsystem | 2026-01-03 | \`c\` | sibling \`scripts/other.sh:1\` | 🟢 Consider | Defer | r3 |
L14 ident | 2026-01-04 | \`d\` | \`do_thing\` moved from \`lib/far.sh\` | 🟢 Consider | Won't-Fix | r4 |
L15 mention | 2026-01-05 | \`e\` | design names \`hooks/guard.py:10\` | 🟡 Must-Address | Defer | r5 |
L16 branch | 2026-01-06 | \`feat/x\` | earlier pass on \`elsewhere/z.sh\` | 🟢 Consider | Won't-Fix | r6 |
L17 commit | 2026-01-07 | \`f\` | commit $SHA7 message is wrong, \`elsewhere/q.sh\` | Fact-check Incorrect | Accepted-immutable | [auto: code-review] r7 |
L18 nopath | 2026-01-08 | \`g\` | a claim that names no file at all | 🟢 Consider | Won't-Fix | r8 |
EOF
)"
    [ "$(printf '%s\n' "${lines[@]:1}")" = "$expected" ] \
        || fail "rows differ: $(printf '%s\n' "${lines[@]:1}")"
}

@test "--branch, --log and a two-dot range" {
    cp "$R/docs/reviews/override-log.md" "$BATS_TEST_TMPDIR/copy.md"
    cd "$R" || exit 1
    run --separate-stderr python3 "$PF" --range main..HEAD --branch other --log "$BATS_TEST_TMPDIR/copy.md"
    [ "$status" -eq 0 ]
    [[ "${lines[0]}" == *"7 of 12 rows"*", 1 commits, branch other" ]] || fail "${lines[0]}"
    [[ "$output" != *"L16 branch"* && "$output" == *"L17 commit"* ]] || fail "$output"
}

@test "a diff no row names leaves only the row that names no file" {
    cd "$R" || exit 1
    git switch -q -c feat/y main
    printf 'x\n' > lone.txt
    git add lone.txt && git commit -q -m lone
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "$stderr"
    [[ "${lines[0]}" == "# override-log-prefilter: 1 of 12 rows"* && "${lines[3]}" == "L18 nopath "* ]] || fail "$output"
}

@test "binary files and both sides of a rename count as changed paths" {
    cd "$R" || exit 1
    git switch -q -c feat/z main
    git mv scripts/other.sh scripts/moved.sh
    printf '\000\001' > blob.bin
    git add scripts blob.bin && git commit -q -m "rename and binary"
    run --separate-stderr python3 "$PF" --range main...HEAD
    [[ "${lines[0]}" == *", 3 changed paths,"* && "$output" == *"L13 path "* ]] || fail "$output"
}

# Each refusal exits 2 with nothing on stdout and a stderr line naming the gap:
# the fall-through Step 3.5 turns into a full read.
refuses() {
    local want="$1"; shift
    run --separate-stderr python3 "$PF" "$@"
    [ "$status" -eq 2 ] || fail "exit $status, want 2: $output"
    [ -z "$output" ] || fail "stdout not empty: $output"
    [[ "$stderr" == *"override-log-prefilter: "*"$want"* ]] || fail "stderr: $stderr"
}

@test "refuses: an empty diff, a bad, option-like or one-revision range, no arguments" {
    cd "$R" || exit 1
    refuses "names no changed file; read the log in full" --range HEAD..HEAD
    refuses "exited" --range nosuchref...HEAD
    refuses "is not A..B or A...B" --range=--output=x
    [ ! -e x ]
    refuses "is not A..B or A...B" --range HEAD~1
    refuses "bad arguments; read the log in full"
}

@test "refuses: a missing, headless, tableless, misplaced-row, undated or non-UTF-8 log" {
    cd "$R" || exit 1
    T="$BATS_TEST_TMPDIR"
    refuses "cannot read the log" --range main...HEAD --log "$T/none.md"
    printf '# Log\n\n| Date | PR ref |\n' > "$T/a.md"
    refuses "no '## Entries' heading" --range main...HEAD --log "$T/a.md"
    printf '## Entries\n\nnothing yet\n' > "$T/b.md"
    refuses "no entries table header" --range main...HEAD --log "$T/b.md"
    printf '## Entries\n\xff\n' > "$T/c.md"
    refuses "cannot read the log" --range main...HEAD --log "$T/c.md"
    printf '## Entries\n |2026-1-1| `z` | x |\n| Date | PR ref |\n' > "$T/d.md"
    refuses "d.md:2 may hold a row above the table header" --range main...HEAD --log "$T/d.md"
    printf '| undated | `z` | `scripts/tool.sh` | x | y | z |\n' >> docs/reviews/override-log.md
    refuses "override-log.md:23 is not a dated table row; read the log in full" --range main...HEAD
}

# A separator other than a newline does not end a row: the row prints whole,
# its tail included, though the tail starts like the header's |--- line.
prints_whole() {
    local row="| 2026-02-01 | \`m\` | a claim$1|--- then \`scripts/tool.sh:3\` | 🟢 Consider | Won't-Fix | r13 |"
    cd "$R" || exit 1
    printf '%s\n' "$row" >> docs/reviews/override-log.md
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "exit $status: $stderr"
    [[ "${lines[0]}" == "# override-log-prefilter: 9 of 13 rows"* ]] || fail "${lines[0]}"
    [ "${lines[-1]}" = "L23 path $row" ] || fail "last row: $(printf '%q' "${lines[-1]}")"
}

@test "a row holding U+2028 before |--- text prints whole" { prints_whole $'\xe2\x80\xa8'; }
@test "a row holding a form feed before |--- text prints whole" { prints_whole $'\f'; }
@test "a row holding a lone carriage return before |--- text prints whole" { prints_whole $'\r'; }

@test "a row after one holding an in-row separator prints the line number sed counts" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    printf "| 2026-02-01 | \`m\` | a claim\f|--- tail | x | y | r13 |\n| 2026-02-02 | \`n\` | bare tool.sh | x | y | r14 |\n" >> "$log"
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "exit $status: $stderr"
    n="${lines[-1]%% *}"
    [ "${lines[-1]#* path }" = "$(sed -n "${n#L}p" "$log")" ] || fail "$n is not that row: ${lines[-1]}"
}

@test "refuses: a |--- line anywhere but under the header, or one holding more, or none there" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    cp "$log" "$BATS_TEST_TMPDIR/good.md"
    sed -i "11a |---| hidden \`scripts/tool.sh\` |" "$log"
    refuses "override-log.md:12 is not a dated table row; read the log in full" --range main...HEAD
    sed '10s/$/\f| 2026-02-01 | `m` | `scripts\/tool.sh` |/' "$BATS_TEST_TMPDIR/good.md" > "$log"
    refuses "override-log.md:10 is not the |---| line" --range main...HEAD
    sed 10d "$BATS_TEST_TMPDIR/good.md" > "$log"
    refuses "override-log.md:10 is not the |---| line" --range main...HEAD
}

@test "refuses: a row behind an in-line separator above the header or on the header line" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    cp "$log" "$BATS_TEST_TMPDIR/good.md"
    for sep in $'\f' $'\r' $'\xe2\x80\xa8'; do
        sed "7s/\$/$sep| 2026-02-01 | \`m\` | tool.sh |/" "$BATS_TEST_TMPDIR/good.md" > "$log"
        refuses "override-log.md:7 may hold a row above the table header" --range main...HEAD
        sed "9s/\$/$sep| 2026-02-01 | \`m\` | tool.sh |/" "$BATS_TEST_TMPDIR/good.md" > "$log"
        refuses "override-log.md:9 may hold a row above the table header" --range main...HEAD
    done
}

@test "refuses: a line holding two rows, joined by an in-line separator or by a missing newline" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    cp "$log" "$BATS_TEST_TMPDIR/good.md"
    for sep in $'\f' $'\r' $'\xe2\x80\xa8' ''; do
        # Only the branch rule reaches the second row, and it reads the first row's PR ref.
        sed "19s/\$/$sep| 2026-02-01 | \`feat\/x\` | \`elsewhere\/v.sh\` | x | y | r13 |/" "$BATS_TEST_TMPDIR/good.md" > "$log"
        refuses "override-log.md:19 may hold two rows; read the log in full" --range main...HEAD
    done
}

@test "a CR LF log prints the same rows as an LF one" {
    cd "$R" || exit 1
    log=docs/reviews/override-log.md
    run --separate-stderr python3 "$PF" --range main...HEAD
    lf="$(printf '%s\n' "${lines[@]:1}")"
    sed -i 's/$/\r/' "$log"
    run --separate-stderr python3 "$PF" --range main...HEAD
    [ "$status" -eq 0 ] || fail "exit $status: $stderr"
    [ "$(printf '%s\n' "${lines[@]:1}")" = "$lf" ] || fail "rows differ: $output"
}
