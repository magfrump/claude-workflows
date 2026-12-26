#!/usr/bin/env bats
# @category fast
# `questions.sh check`'s warning about an open judgment entry with no options
# table, and the pointer to the rules that it and `next-id` print. Every test
# that expects no warning first changes one thing and expects one, so a check
# that never warns fails here too.

bats_require_minimum_version 1.5.0

setup() {
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    QS="$REPO_ROOT/scripts/questions.sh"
    unset QUESTIONS_WATCHING
    export QUESTIONS_LIVE="$BATS_TEST_TMPDIR/questions.md"
    export QUESTIONS_ARCHIVE="$BATS_TEST_TMPDIR/questions-archive.md"
    TABLE=$'| Option | What it means | Cost to you | If it\'s wrong |\n|---|---|---|---|\n| **[1] keep** | a | b | c |\n| **[2] drop** | a | b | c |'
    MISSING='has no options table'
    printf '# Running questions — archive\n\n## Index\n\n<!-- index:start -->\n<!-- index:end -->\n\n## Answered\n' > "$QUESTIONS_ARCHIVE"
}

# live BODY [ROUTE] [STATUS]: a live file whose one entry, Q-001, holds BODY.
live() {
    printf '# Running questions\n\n## Index\n\n<!-- index:start -->\n<!-- index:end -->\n\n## Open\n\n### Q-001 · a-question\n**Needs:** %s · **Opened:** 2026-12-01 · **Status:** %s\n\nWhich one?\n\n%s\n\n- **Interim:** nothing changes\n' \
        "${2:-you: judgment}" "${3:-OPEN}" "$1" > "$QUESTIONS_LIVE"
    bash "$QS" index > /dev/null
}

check() { run --separate-stderr bash "$QS" check; }
# shellcheck disable=SC2154  # stderr is set by run --separate-stderr
show() { echo "status $status"; echo "$output"; echo "$stderr"; }
# warned / quiet: check passed, with / without the warning about Q-001.
warned() { check; [ "$status" -eq 0 ] && [[ "$stderr" == *"⚠ Q-001 $MISSING"*"'you: terminal'"*"$REPO_ROOT/guides/owner-questions.md"* && "$output" == *"✓ questions"* ]] || { show; return 1; }; }
quiet() { check; [ "$status" -eq 0 ] && [[ "$stderr" != *"options table"* ]] || { show; return 1; }; }

@test "check warns, without refusing, about an open judgment entry with no options table, naming the entry and the guide" {
    live 'Prose: [1] keep it, or [2] drop it.'
    warned
    [[ "$stderr" == *"$REPO_ROOT/guides/owner-questions.md"* ]] || { show; return 1; }
    [ -f "$REPO_ROOT/guides/owner-questions.md" ]
    live "$TABLE"
    quiet
}

@test "a table whose rows are not numbered or lettered options is not an options table" {
    live $'| Repo | State |\n|---|---|\n| a | clean |\n| [docs](x.md) | clean |'
    warned
    live $'| Option | What it means |\n|---|---|\n| [1] keep | a |'
    quiet
    live $'| Option | What it means |\n|---|---|\n| **[A] keep** (recommended) | a |'
    quiet
}

@test "a table only inside a code fence does not count" {
    live $'```\n'"$TABLE"$'\n```'
    warned
    live $'```\ncode\n```\n\n'"$TABLE"
    quiet
}

@test "a table only inside a quoted block does not count" {
    live "$(sed 's/^/> /' <<< "$TABLE")"
    warned
    live "$(sed 's/^/> /' <<< "$TABLE")"$'\n\n'"$TABLE"
    quiet
}

@test "only an open entry is checked: an answered one, live or archived, draws no warning" {
    live 'Prose.'
    warned
    live 'Prose.' 'you: judgment' ANSWERED
    quiet
    bash "$QS" archive > /dev/null
    grep -q '^### Q-001 ' "$QUESTIONS_ARCHIVE"
    quiet
}

@test "only a judgment entry is checked: every other route draws no warning, and keeps its exit status" {
    local r
    live 'Prose.'
    warned
    for r in 'you: walkthrough' 'you: terminal' 'you: fyi'; do
        live 'Prose.' "$r"
        quiet || { echo "$r"; return 1; }
    done
    for r in agent deferred trigger; do   # refused in this file, for their route alone
        live 'Prose.' "$r"
        check
        [ "$status" -eq 1 ] && [[ "$stderr" == *"route '$r' is refused"* && "$stderr" != *"options table"* ]] || { echo "$r"; show; return 1; }
    done
}

@test "each entry is judged on its own table, up to the next entry or section" {
    live 'Prose.'
    printf '\n### Q-002 · another\n**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN\n\nWhich?\n\n%s\n' "$TABLE" >> "$QUESTIONS_LIVE"
    bash "$QS" index > /dev/null
    warned
    [[ "$stderr" != *"Q-002"* ]] || { show; return 1; }
    live 'Prose.'
    printf '\n## Notes\n\n%s\n' "$TABLE" >> "$QUESTIONS_LIVE"
    warned
}

@test "an entry the fence reader stops in is called unchecked, not table-less" {
    live $'  ```\n  x\n  ```\n\n'"$TABLE"
    check
    [ "$status" -eq 0 ] && [[ "$stderr" == *"⚠ Q-001: whether it has an options table is unchecked: line "*" is a fence-like line"*"$REPO_ROOT/guides/owner-questions.md"* && "$stderr" != *"$MISSING"* ]] || { show; return 1; }
    live $'```\nnever closed\n\n'"$TABLE"
    check
    [ "$status" -eq 0 ] && [[ "$stderr" == *"⚠ Q-001: whether it has an options table is unchecked: the code fence opened at line "*" is never closed"* && "$stderr" != *"$MISSING"* ]] || { show; return 1; }
    # The table comes before the line the reader stops at: seen, so no warning.
    live "$TABLE"$'\n\n  ```\n  x\n  ```'
    quiet
}

@test "a warning that cannot be written does not fail the check" {
    live 'Prose.'
    run bash -c 'bash "$1" check 2>/dev/full' _ "$QS"
    [ "$status" -eq 0 ] && [[ "$output" == *"✓ questions"* ]] || { show; return 1; }
    warned
}

@test "the warning does not hide or change a refusal" {
    live 'Prose.'
    sed -i 's/2026-12-01/yesterday/' "$QUESTIONS_LIVE"
    check
    [ "$status" -eq 1 ] && [[ "$stderr" == *"invalid Opened date"* && "$stderr" == *"⚠ Q-001 $MISSING"* ]] || { show; return 1; }
}

@test "next-id prints only the ID on stdout and names the guide on stderr" {
    live "$TABLE"
    run --separate-stderr bash "$QS" next-id
    [ "$status" -eq 0 ] && [ "$output" = Q-002 ] && [[ "$stderr" == *"$REPO_ROOT/guides/owner-questions.md"* ]] || { show; return 1; }
    run bash -c 'bash "$1" next-id 2>&-' _ "$QS"
    [ "$status" -eq 0 ] && [ "$output" = Q-002 ] || { show; return 1; }
}

@test "the guide's path is right for an installed copy too: scripts/ and guides/ linked into one directory" {
    mkdir -p "$BATS_TEST_TMPDIR/home/.claude"
    ln -s "$REPO_ROOT/scripts" "$BATS_TEST_TMPDIR/home/.claude/scripts"
    ln -s "$REPO_ROOT/guides" "$BATS_TEST_TMPDIR/home/.claude/guides"
    live 'Prose.'
    local sub p
    for sub in next-id check; do
        run --separate-stderr bash "$BATS_TEST_TMPDIR/home/.claude/scripts/questions.sh" "$sub"
        [ "$status" -eq 0 ] || { show; return 1; }
        p="$(grep -ao '/[^ ]*/owner-questions\.md' <<< "$stderr")" || { show; return 1; }
        [ -f "$p" ] && [ "$p" -ef "$REPO_ROOT/guides/owner-questions.md" ] || { echo "$sub: $p"; return 1; }
    done
}
