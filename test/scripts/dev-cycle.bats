#!/usr/bin/env bats
# @category fast
# Contract tests for scripts/dev-cycle.sh, the dev-cycle skill's digest. Each
# test builds a throwaway repo under $BATS_TEST_TMPDIR; this repo is untouched.

bats_require_minimum_version 1.5.0

setup() {
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    DC="$REPO_ROOT/scripts/dev-cycle.sh"
    # As bl_setup: an inherited GIT_DIR would send fixture commits to that repo.
    # shellcheck disable=SC2046  # word splitting is wanted: one name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
    # HOME in the temp dir: the ~/.claude/scripts fallback can't reach the real one.
    export HOME="$BATS_TEST_TMPDIR/home"; unset CLAUDE_CONFIG_DIR
    mkdir -p "$HOME"
    R="$BATS_TEST_TMPDIR/repo"
    make_repo "$R" main
    cd "$R" || return 1
}

make_repo() {
    mkdir -p "$1"
    (
        cd "$1" || exit 1
        git init -q -b "$2"
        git commit -q --allow-empty -m "initial"
        for n in 1 2 3; do
            git checkout -q -b "f$n"
            git commit -q --allow-empty -m "feature $n"
            git checkout -q "$2"
            git merge -q --no-ff "f$n" -m "merge: feature $n"
        done
    )
}

@test "prints every section in a repo with no docs" {
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    for h in "## 1. Activity" "## 2. Revisit triggers" "## 3. Watched questions" \
             "## 4. Spot-check sample" "## 5. Roadmap" "## 6. Merges with code but no docs" \
             "## 7. Inputs for steps 4b and 5" "## 7b. Pending migrations" "## 7c. Git exec state" "## 8. Skipped inputs"; do
        [[ "$output" == *"$h"* ]] || { echo "missing: $h"; echo "$output"; return 1; }
    done
    [[ "$output" == *"3 merge(s)"* ]]
    [[ "$output" == *"No revisit triggers recorded."* ]]
    [[ "$output" == *"No docs/roadmap.md yet"* ]]
    [[ "$output" == *"no cycle record found"* ]]
}

@test "lists a decision record's revisit triggers and a log row's whole revisit clause" {
    mkdir -p docs/decisions
    printf '# 001\n\n## Revisit triggers\nif the widget count exceeds 7.\033]52;c;eA==\a\n\n## Other\nnot a trigger\n' \
        > docs/decisions/001-widgets.md
    long=$(printf 'x%.0s' $(seq 1 500))
    printf '| 9 | 2026-01-01 | **x**: revisit-trigger verdicts | Because. Revisit if gizmos appear %s end. | ref |\n' "$long" > docs/decisions/log.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    [[ "$output" == *"### docs/decisions/001-widgets.md"* ]]
    [[ "$output" == *"if the widget count exceeds 7."* ]]
    [[ "$output" != *"not a trigger"* && "$output" != *$'\033'* ]]
    [[ "$output" == *"log row 9 (2026-01-01): > Revisit if gizmos appear"*" end. "* ]]
}

@test "a date-first decision log's revisit row is named by its line number" {
    # threadwork's layout: no number column, so the row is named L<line>.
    mkdir -p docs/decisions
    printf '# Decision log\n\n| date | decision | rationale | confidence |\n|---|---|---|---|\n| 2026-07-01 | Use W | Because. | high |\n| 2026-07-09 | Use X | Because. Revisit when Y happens. | medium |\n' > docs/decisions/log.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    sec="$(sed -n '/## 2. Revisit/,/## 3/p' <<< "$output")"
    [[ "$sec" == *"- log row L6 (2026-07-09): > Revisit when Y happens."* ]] || { echo "$sec"; return 1; }
    [[ "$sec" != *"No revisit triggers recorded."* && "$sec" != *"NOT checked"* ]] || { echo "$sec"; return 1; }
}

@test "a decision log in neither layout is reported as not checked, not as empty" {
    mkdir -p docs/decisions
    printf '| id | decision | note |\n|---|---|---|\n| D-1 | Use X | Revisit when Y happens. |\n' > docs/decisions/log.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    sec="$(sed -n '/## 2. Revisit/,/## 3/p' <<< "$output")"
    [[ "$sec" == *"**Decision log revisit triggers were NOT checked** — its rows are in neither recognized layout"* ]] || { echo "$sec"; return 1; }
    [[ "$sec" != *"No revisit triggers recorded."* ]] || { echo "$sec"; return 1; }
}

@test "an unparsed revisit row beside parsed ones prints; an explanatory table's does not" {
    mkdir -p docs/decisions
    # Line 1-3: an explanatory table with "revisiting" and no data rows (stays
    # silent). Lines 5-8: a numbered table whose header mentions revisit (a
    # header, not a row) and whose row 2 has a bold first cell.
    printf '| | log | record |\n|---|---|---|\n| **When** | never | worth revisiting |\n\n| # | date | revisit note |\n|---|---|---|\n| 1 | 2026-01-01 | Use A. |\n| **2** | 2026-01-02 | Revisit if B. |\n' > docs/decisions/log.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    sec="$(sed -n '/## 2. Revisit/,/## 3/p' <<< "$output")"
    [[ "$sec" == *"- log row L8 (first cell not parsed): > Revisit if B."* ]] || { echo "$sec"; return 1; }
    [[ "$sec" != *"L3"* && "$sec" != *"L5"* && "$sec" != *"No revisit triggers recorded."* ]] || { echo "$sec"; return 1; }
}

@test "a CRLF decision log parses like an LF one" {
    mkdir -p docs/decisions
    printf '| date | decision | rationale |\r\n|---|---|---|\r\n' > docs/decisions/log.md
    run --separate-stderr bash "$DC"
    sec="$(sed -n '/## 2. Revisit/,/## 3/p' <<< "$output")"
    [[ "$sec" == *"No revisit triggers recorded."* && "$sec" != *"NOT checked"* ]] || { echo "$sec"; return 1; }
    printf '| 2026-07-09 | Use X | Revisit when Y. |\r\n' >> docs/decisions/log.md
    run --separate-stderr bash "$DC"
    sec="$(sed -n '/## 2. Revisit/,/## 3/p' <<< "$output")"
    [[ "$sec" == *"- log row L3 (2026-07-09): > Revisit when Y. "* ]] || { echo "$sec" | od -c | tail -5; return 1; }
}

@test "after a cycle record, every trigger still prints in full and nothing is carried" {
    mkdir -p docs/decisions docs/working/cycles
    printf '# 001\n\n## Revisit triggers\nif old thing.\n' > docs/decisions/001-old.md
    printf '| 8 | 2020-01-01 | **x** | Revisit if ancient. | r |\n| 9 | 2099-01-01 | **y** | Revisit if future. | r |\n' > docs/decisions/log.md
    git add -A && GIT_COMMITTER_DATE="2020-01-02T12:00:00" git commit -q --date="2020-01-02T12:00:00" -m "old record"
    printf '# 002\n\n## Revisit triggers\nif uncommitted thing.\n' > docs/decisions/002-wip.md
    echo "Main at: $(git rev-parse HEAD)" > "docs/working/cycles/cycle-$(date -d yesterday +%F).md"
    run --separate-stderr bash "$DC"
    for t in "if old thing." "if uncommitted thing." "log row 8 (2020-01-01): > Revisit if ancient." \
             "log row 9 (2099-01-01): > Revisit if future."; do
        [[ "$output" == *"$t"* ]] || { echo "not printed in full: $t"; echo "$output" | sed -n '/## 2/,/## 3/p'; return 1; }
    done
    [[ "$output" != *"Carried forward"* && "$output" != *"Main at:"* ]]
}

@test "an old-dated commit on main does not hide the merges behind it" {
    # Fast-forward a 2020-dated commit onto main, then merge today: --since used
    # to stop its walk at the old commit, so it counted only the newest merge and
    # hid the three older ones behind the old commit.
    git checkout -q -b old && GIT_COMMITTER_DATE="2020-01-02T12:00:00" git commit -q --allow-empty --date="2020-01-02T12:00:00" -m old
    git checkout -q main && git merge -q --ff-only old
    git checkout -q -b f4 && git commit -q --allow-empty -m "feature 4" && git checkout -q main
    git merge -q --no-ff f4 -m "merge: feature 4"
    run --separate-stderr bash "$DC" --since="$(date +%F)"
    [[ "$output" == *"4 merge(s)"* ]] || { echo "$output" | sed -n '/## 1/,/## 2/p'; return 1; }
    [[ "$output" == *"merge: feature 4"* ]]
    [[ "$output" != *"No merges in the window"* ]]
}

@test "a repo-local log output encoding changes nothing in the activity section (brief 2026-11-20-digest-log-encoding, FP-188)" {
    activity() { printf '%s\n' "$output" | sed -n '/^## 1\. Activity/,/^## 2\./p'; }
    git checkout -q -b f4 && git commit -q --allow-empty -m "feature 4" && git checkout -q main
    git merge -q --no-ff f4 -m "merge: café — ünïcode"
    run --separate-stderr bash "$DC" --since=2000-01-01
    want="$(activity)"
    [[ "$want" == *"4 merge(s)"* && "$want" == *"merge: café — ünïcode"$'\n'* ]] || { echo "$want"; return 1; }
    git config i18n.logOutputEncoding UTF-16
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ] || { echo "$stderr"; return 1; }
    [ "$(activity)" == "$want" ] || { diff <(echo "$want") <(activity); return 1; }
    [[ "$stderr" != *"null byte"* ]] || { echo "$stderr"; return 1; }
}

@test "the scrub strips C0, C1, bidi and tag characters from stdout and stderr" {
    mkdir -p docs/decisions
    # C1 CSI (U+009B), RLO (U+202E), a tag character (U+E0041), ESC, CR.
    printf '# 001\n\n## Revisit triggers\nif a\xc2\x9bb\xe2\x80\xaec\xf3\xa0\x81\x81d\033e\rf.\n' > docs/decisions/001-x.md
    # Split by a C0 byte, and nested: neither may reassemble a sequence.
    printf '# 002\n\n## Revisit triggers\nif g\xc2\x01\x9bh\xe2\x80\x01\xaei\xc2\xc2\x9b\x9bj\xe2\x80\xe2\x80\xae\xaek\xf3\xa0\xf3\xa0\x81\x81\x81\x81l.\n' > docs/decisions/002-y.md
    for env in "" PERL_UNICODE=SDA PERL5OPT=-CSD PERLIO=:utf8 PERLIO=:raw:utf8; do
        run --separate-stderr env $env bash "$DC"
        [[ "$output" == *"if abcdef."* && "$output" == *"if ghijkl."* ]] || { echo "env: $env"; echo "$output" | sed -n '/## 2/,/## 3/p' | od -c | head -20; return 1; }
    done
    # 2040 nested layers, about as many as fit inside the cut, are removed entirely; a 80 KB line is cut
    # (which is what bounds the scrub's work) and the run stays fast.
    # "Fast" is CPU time, not wall time: time spent waiting for a busy CPU does not
    # count, so load alone does not fail it (it failed a 10 s wall limit). The kernel
    # kills any one process, such as the scrub, at 12 s of CPU; work split over many
    # processes, or slow without using CPU, meets only the 300 s that ends a hang.
    bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
    # A scrub that gives up part way leaves the middle of a nest, the two bytes of U+009B.
    no_csi() { if LC_ALL=C grep -qF $'\xc2\x9b' <<< "$output"; then echo "U+009B left in the output"; return 1; fi; }
    why="137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set"
    perl -e 'print "# 003\n\n## Revisit triggers\nif m", "\xC2" x 2040, "\x9B" x 2040, "n.\n- ", "x" x 80000, "\n"' > docs/decisions/003-z.md
    run --separate-stderr bounded
    [ "$status" -eq 0 ] || { echo "status $status ($why)"; return 1; }
    no_csi
    [[ "$output" == *"if mn."* && "$output" == *"[line cut at 4096 bytes]"* ]] || { echo "$output" | sed -n '/## 2/,/## 3/p' | cut -c1-120; return 1; }
    # Many nested lines stay fast. On these 1200 lines the scrub took 1.2 to 1.4 s of
    # CPU on a quiet machine and up to 4.7 s on a busy one; restarting each line per
    # layer took 50 s and 109 s.
    perl -e 'print "# 004\n\n## Revisit triggers\n"; print "if ", "\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200' > docs/decisions/004-many.md
    run --separate-stderr bounded
    [ "$status" -eq 0 ] || { echo "status $status ($why)"; return 1; }
    no_csi
    n="$(LC_ALL=C grep -cxF '> if .' <<< "$output" || true)"  # each line printed, with nothing left in it
    [ "$n" -eq 1200 ] || { echo "$n of 1200 lines came out clean"; return 1; }
    # U+2028 / U+2029 are removed too.
    printf '# 005\n\n## Revisit triggers\nif p\xe2\x80\xa8q\xe2\x80\xa9r.\n' > docs/decisions/005-sep.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"if pqr."* ]]
    # An unknown-option error carrying an ESC reaches stderr scrubbed.
    run --separate-stderr bash "$DC" $'--bo\033gus'
    [ "$status" -eq 1 ]
    # shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
    [[ "$stderr" == *"Unknown option: --bogus"* ]] || { printf '%s' "$stderr" | od -c | head; return 1; }
}

@test "no input is read through a symlink, inside or outside the repo" {
    mkdir -p docs/decisions "$BATS_TEST_TMPDIR/outside"
    printf '# 9\n\n## Revisit triggers\nSECRET line.\n' > "$BATS_TEST_TMPDIR/outside/x.md"
    printf '## Next\n- SECRET next\n' > "$BATS_TEST_TMPDIR/outside/roadmap.md"
    ln -s "$BATS_TEST_TMPDIR/outside/x.md" docs/decisions/002-link.md
    ln -s "$BATS_TEST_TMPDIR/outside/roadmap.md" docs/roadmap.md
    # An in-repo symlink (here into .git) is skipped too.
    printf '# 8\n\n## Revisit triggers\nSECRET in git.\n' > .git/x.md
    ln -s ../../.git/x.md docs/decisions/003-git.md
    # The log, questions, idea log and a cycle record through symlinks, too.
    mkdir -p docs/working/cycles
    printf '| 1 | 2026-01-01 | x | SECRET Revisit if y. | r |\n' > "$BATS_TEST_TMPDIR/outside/log.md"
    ln -s "$BATS_TEST_TMPDIR/outside/log.md" docs/decisions/log.md
    ln -s "$BATS_TEST_TMPDIR/outside/x.md" docs/working/questions.md
    ln -s "$BATS_TEST_TMPDIR/outside/x.md" docs/working/idea-log.md
    ln -s "$BATS_TEST_TMPDIR/outside/x.md" docs/working/cycles/cycle-2026-02-01.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    [[ "$output" != *SECRET* ]] || { echo "$output"; return 1; }
    # Each is reported as skipped, not as absent.
    [[ "$output" == *"docs/roadmap.md is not read: docs/roadmap.md is not a plain file or directory"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"docs/working/questions.md is not read: docs/working/questions.md is not"* ]]
    [[ "$output" == *"no readable cycle record (records, or a directory above them, were skipped"* ]]
    [[ "$output" == *"No revisit triggers in the decision inputs that were read"* ]]
    skipped=$(echo "$output" | sed -n '/## 8/,$p')
    for f in docs/decisions/002-link.md docs/decisions/003-git.md docs/decisions/log.md docs/roadmap.md \
             docs/working/questions.md docs/working/idea-log.md docs/working/cycles/cycle-2026-02-01.md; do
        [[ "$skipped" == *"- $f"* ]] || { echo "not listed: $f"; echo "$skipped"; return 1; }
    done
}

@test "a symlinked directory is listed and nothing below it is read or probed; a newline in a skipped name stays on one line" {
    mkdir -p "$BATS_TEST_TMPDIR/outside/dec" "$BATS_TEST_TMPDIR/outside/cyc" docs/working
    printf '# 1\n\n## Revisit triggers\nSECRET.\n' > "$BATS_TEST_TMPDIR/outside/dec/001-private-plan.md"
    touch "$BATS_TEST_TMPDIR/outside/cyc/cycle-2026-02-01.md"
    ln -s "$BATS_TEST_TMPDIR/outside/dec" docs/decisions
    ln -s "$BATS_TEST_TMPDIR/outside/cyc" docs/working/cycles
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    [[ "$output" != *private-plan* && "$output" != *SECRET* && "$output" != *cycle-2026-02-01* ]] || { echo "$output"; return 1; }
    # A fixed name below a skipped directory is not probed: whether log.md
    # exists out there must not show.
    touch "$BATS_TEST_TMPDIR/outside/dec/log.md"
    run --separate-stderr bash "$DC"
    [[ "$output" != *"docs/decisions/log.md"* ]] || { echo "$output" | sed -n '/## 8/,$p'; return 1; }
    skipped=$(echo "$output" | sed -n '/## 8/,$p')
    [[ "$skipped" == *"- docs/decisions/"* && "$skipped" == *"- docs/working/cycles/"* ]] || { echo "$skipped"; return 1; }
    [[ "$output" == *"No revisit triggers in the decision inputs that were read"* ]] || { echo "$output" | sed -n '/## 2/,/## 3/p'; return 1; }
    rm docs/decisions && mkdir -p docs/decisions
    ln -s "$BATS_TEST_TMPDIR/outside/dec/001-private-plan.md" "docs/decisions/002-a"$'\n'"- FORGED.md"
    run --separate-stderr bash "$DC"
    skipped=$(echo "$output" | sed -n '/## 8/,$p')
    [[ "$skipped" == *"- docs/decisions/002-a - FORGED.md"* ]] || { echo "$skipped"; return 1; }
    [[ "$skipped" != *$'\n'"- - FORGED"* ]]
    # docs/working itself a symlink: only it is listed (nothing below it is
    # probed), the window says records were skipped, and notes name it.
    mkdir -p "$BATS_TEST_TMPDIR/outside/work/cycles"
    rm -rf docs/working && ln -s "$BATS_TEST_TMPDIR/outside/work" docs/working
    run --separate-stderr bash "$DC"
    skipped=$(echo "$output" | sed -n '/## 8/,$p')
    [[ "$skipped" == *"- docs/working/"* && "$skipped" != *"docs/working/cycles"* && "$skipped" != *"questions.md"* ]] || { echo "$skipped"; return 1; }
    [[ "$output" == *"no readable cycle record (records, or a directory above them, were skipped"* ]] || { echo "$output" | sed -n 3p; return 1; }
    [[ "$output" == *"docs/working/questions.md is not read: docs/working/ is not a plain file or directory"* ]] || { echo "$output"; return 1; }
}

@test "the exit status and the whole digest survive a redirect to a file" {
    bash "$DC" > "$BATS_TEST_TMPDIR/out.md" 2> "$BATS_TEST_TMPDIR/err.txt"
    grep -q '^## 7. Inputs for steps 4b and 5' "$BATS_TEST_TMPDIR/out.md"
    tail -1 "$BATS_TEST_TMPDIR/out.md" | grep -q 'None: no input was skipped'
    run bash "$DC" --since=nope
    [ "$status" -eq 1 ]
}

@test "a newline in a decision record's name cannot print a line of its own" {
    mkdir -p docs/decisions
    printf '# 002\n\n## Revisit triggers\nif x.\n' > "docs/decisions/002-a"$'\n'"## 3. Fake.md"
    run --separate-stderr bash "$DC"
    [[ "$output" != *$'\n'"## 3. Fake"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"### docs/decisions/002-a ## 3. Fake.md"* ]]
}

@test "section 2 names a skipped log even when other triggers print; a symlinked archive stops section 3" {
    mkdir -p docs/decisions docs/working "$BATS_TEST_TMPDIR/outside"
    printf '# 001\n\n## Revisit triggers\nif plain.\n' > docs/decisions/001-plain.md
    printf '| 1 | 2026-01-01 | x | Revisit if y. | r |\n' > "$BATS_TEST_TMPDIR/outside/log.md"
    ln -s "$BATS_TEST_TMPDIR/outside/log.md" docs/decisions/log.md
    printf '# Running questions\n\n## Open\n' > docs/working/questions.md
    ln -s "$BATS_TEST_TMPDIR/outside/no-such-file" docs/working/questions-archive.md
    run --separate-stderr bash "$DC"
    section2=$(echo "$output" | sed -n '/## 2/,/## 3/p')
    [[ "$section2" == *"if plain."* && "$section2" == *"Not read: docs/decisions/log.md is not a plain file or directory"* ]] || { echo "$section2"; return 1; }
    section3=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section3" == *"**Watched questions were NOT checked** — docs/working/questions-archive.md is not read"* ]] || { echo "$section3"; return 1; }
    [[ "$section3" != *"questions.sh open failed"* && "$section3" != *"no-such-file"* ]] || { echo "$section3"; return 1; }
    # The settings file and the briefs directory are checked like any input.
    ln -s "$BATS_TEST_TMPDIR/outside/log.md" docs/dev-cycle.md
    mkdir -p docs/working && ln -s "$BATS_TEST_TMPDIR/outside" docs/working/briefs
    run --separate-stderr bash "$DC"
    sec8=$(echo "$output" | sed -n '/## 8/,$p')
    [[ "$sec8" == *"- docs/dev-cycle.md"* && "$sec8" == *"- docs/working/briefs/"* ]] || { echo "$sec8"; return 1; }
    rm docs/dev-cycle.md docs/working/briefs
    # No questions.md: reported as absent, and the symlinked archive is still
    # listed in section 8.
    rm docs/working/questions.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"No docs/working/questions.md in this repo."* ]] || { echo "$output" | sed -n '/## 3/,/## 4/p'; return 1; }
    [[ "$(echo "$output" | sed -n '/## 8/,$p')" == *"- docs/working/questions-archive.md"* ]] || { echo "$output" | sed -n '/## 8/,$p'; return 1; }
    printf '# Running questions\n\n## Open\n' > docs/working/questions.md
    # A plain record with no triggers beside a skipped log: the summary must
    # not claim every input was skipped.
    printf '# 002\n\nno triggers here\n' > docs/decisions/002-none.md
    rm docs/decisions/001-plain.md
    run --separate-stderr bash "$DC"
    section2=$(echo "$output" | sed -n '/## 2/,/## 3/p')
    [[ "$section2" == *"No revisit triggers in the decision inputs that were read; the skipped ones above were not read."* ]] || { echo "$section2"; return 1; }
}

@test "record dates match per-file git log for quoted names and a merge-resolution change" {
    mkdir -p docs/decisions
    for n in '001-a"b' '002-a\b' 003-plain 004-merge; do
        printf '# x\n\n## Revisit triggers\nif y.\n' > "docs/decisions/$n.md"
    done
    git add -A && GIT_COMMITTER_DATE=2026-01-01T12:00 git commit -q --date=2026-01-01T12:00 -m records
    git checkout -q -b side && echo s >> docs/decisions/004-merge.md
    GIT_COMMITTER_DATE=2026-02-01T12:00 git commit -qam s --date=2026-02-01T12:00
    git checkout -q main && echo m >> docs/decisions/004-merge.md
    GIT_COMMITTER_DATE=2026-02-02T12:00 git commit -qam m --date=2026-02-02T12:00
    git merge -q side -m mg 2>/dev/null || true
    printf '# x\n\n## Revisit triggers\nif y.\nresolved\n' > docs/decisions/004-merge.md
    git add -A && GIT_COMMITTER_DATE=2026-03-01T12:00 GIT_AUTHOR_DATE=2026-03-01T12:00 git commit -qm mg
    printf '# x\n\n## Revisit triggers\nif y.\n' > docs/decisions/005-uncommitted.md
    run --separate-stderr bash "$DC" --since=2000-01-01
    [[ "$output" == *"005-uncommitted.md (last committed on this branch: never, uncommitted)"* ]] || { echo "$output" | grep '^###'; return 1; }
    for f in docs/decisions/00[1-4]*.md; do
        want="$(git log -1 --format=%ad --date=short -- "$f")"
        [[ "$output" == *"### $f (last committed on this branch: $want)"* ]] || { echo "$f: want $want"; echo "$output" | grep '^###'; return 1; }
    done
    [[ "$output" == *"004-merge.md (last committed on this branch: 2026-03-01)"* ]]
    # A staged, never-committed record with a quoted name: no date, no walk.
    printf '# x\n\n## Revisit triggers\nif y.\n' > 'docs/decisions/006-s"t.md'
    git add 'docs/decisions/006-s"t.md'
    run --separate-stderr bash "$DC" --since=2000-01-01
    [[ "$output" == *'006-s"t.md (last committed on this branch: never, uncommitted)'* ]] || { echo "$output" | grep '^###'; return 1; }
}

@test "a skipped newer cycle record is named in the window line" {
    mkdir -p docs/working/cycles
    touch docs/working/cycles/cycle-2026-01-01.md "$BATS_TEST_TMPDIR/c.md"
    ln -s "$BATS_TEST_TMPDIR/c.md" docs/working/cycles/cycle-2026-02-20.md
    DEV_CYCLE_TODAY=2026-03-01 run --separate-stderr bash "$DC"
    [[ "$output" == *"Window: since 2026-01-01 (from the last cycle record"*"a newer record, docs/working/cycles/cycle-2026-02-20.md, was skipped"* ]] || { echo "$output" | sed -n 3p; return 1; }
}

@test "the window defaults to the newest cycle record's date and says so" {
    mkdir -p docs/working/cycles
    touch docs/working/cycles/cycle-2026-01-05.md docs/working/cycles/cycle-2026-02-10.md docs/working/cycles/cycle-9999-12-31.md \
          docs/working/cycles/cycle-2026-02-30.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"Window: since 2026-02-10 (from the last cycle record"* ]]
    run --separate-stderr bash "$DC" --since=2026-03-01
    [[ "$output" == *"Window: since 2026-03-01 (from --since)"* ]]
}

# tz_bites: fails unless this host's zone data makes the two clock-change cases below able to fail
# (glibc reads an unknown zone as UTC, so without tzdata the old local parse passes them too).
tz_bites() {
    if TZ=America/Santiago date -d 2024-09-08 >/dev/null 2>&1 \
        || [ "$(( ($(TZ=America/New_York date -d 2026-03-15 +%s) - $(TZ=America/New_York date -d 2026-03-01 +%s)) / 86400 ))" != 13 ]; then
        echo "no zone data for America/Santiago or America/New_York: the clock-change cases could not fail"; return 1
    fi
}

@test "the default window holds on a day whose local midnight a clock change skips" {
    # Chile's clocks went from 00:00 to 01:00 on 2024-09-08: a local parse of that day fails.
    tz_bites || return 1
    TZ=America/Santiago DEV_CYCLE_TODAY=2024-09-08 run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ] && [[ "$output" == *"Window: since 2024-08-25 ("* ]] || { echo "$stderr"; echo "$output" | sed -n 3p; return 1; }
}

@test "the brainstorm age counts calendar days across a clock change and on a skipped local midnight" {
    mkdir -p docs/working
    printf '# Idea log\n\n## Brainstorm 2026-03-01\n- own (signal: a)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m brainstorm
    tz_bites || return 1
    # New York springs forward on 2026-03-08: a local count gave 13.
    TZ=America/New_York DEV_CYCLE_TODAY=2026-03-15 run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ] && [[ "$output" == *"Last brainstorm: 2026-03-01 (14 day(s) ago)"* ]] || { echo "$output" | grep -i brainstorm; return 1; }
    # Santiago skipped 2024-09-08's midnight: the old guard printed none recorded.
    printf '# Idea log\n\n## Brainstorm 2024-09-08\n- own (signal: a)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m brainstorm2
    TZ=America/Santiago DEV_CYCLE_TODAY=2024-09-10 run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ] && [[ "$output" == *"Last brainstorm: 2024-09-08 (2 day(s) ago)"* ]] || { echo "$output" | grep -i brainstorm; return 1; }
}

@test "--since includes commits from the start date itself" {
    GIT_COMMITTER_DATE="$(date +%F)T00:00:30" git commit -q --allow-empty --date="$(date +%F)T00:00:30" -m "just after midnight"
    # All commits here are from today: a window starting today counts all of them.
    total=$(git rev-list --count HEAD)
    run --separate-stderr bash "$DC" --since="$(date +%F)"
    [[ "$output" == *"; $total commit(s)"* ]] || { echo "expected $total"; echo "$output" | sed -n '/## 1/,/## 2/p'; return 1; }
}

@test "--sample N lists N merges, the same ones on a rerun" {
    run --separate-stderr bash "$DC" --sample=2
    first=$(echo "$output" | sed -n '/## 4/,/## 5/p' | grep -c '^- ')
    [ "$first" -eq 2 ]
    a=$(echo "$output" | sed -n '/## 4/,/## 5/p')
    run --separate-stderr bash "$DC" --sample 2
    b=$(echo "$output" | sed -n '/## 4/,/## 5/p')
    [ "$a" = "$b" ]
}

@test "different days sample different merges" {
    for n in $(seq 4 20); do
        git checkout -q -b "g$n"; git commit -q --allow-empty -m "g $n"
        git checkout -q main; git merge -q --no-ff "g$n" -m "merge: g $n"
    done
    samples=()
    for d in 2026-01-01 2026-01-15 2026-02-01 2026-03-01; do
        # One line per sample: the sorted merge lines joined with ";".
        out=$(DEV_CYCLE_TODAY=$d bash "$DC" --since=2000-01-01 --sample=3 | sed -n '/## 4/,/## 5/p' | grep '^- ' | sort | tr '\n' ';')
        samples+=("$out")
    done
    distinct=$(printf '%s\n' "${samples[@]}" | sort -u | wc -l)
    [ "$distinct" -ge 2 ] || { echo "all four dates sampled the same merges"; printf '%s\n' "${samples[0]}"; return 1; }
}

@test "runs from a subdirectory with a relative script path" {
    mkdir -p "$R/sub/dir"
    cp -r "$REPO_ROOT/scripts" "$BATS_TEST_TMPDIR/tools"
    cd "$R/sub/dir" || return 1
    rel=$(realpath --relative-to=. "$BATS_TEST_TMPDIR/tools/dev-cycle.sh")
    run --separate-stderr bash "$rel"
    # shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
    [ "$status" -eq 0 ] || { echo "$stderr"; return 1; }
    [[ "$output" == *"## 5. Roadmap"* ]]
}

@test "watched questions list only trigger and deferred routes, by route column" {
    mkdir -p docs/working
    cat > docs/working/questions.md <<'EOF'
# Running questions

## Index

<!-- index:start -->
<!-- index:end -->

## Open

### Q-001 · a-trigger-in-the-slug
**Needs:** agent · **Opened:** 2026-09-17 · **Status:** OPEN

Mechanical.

### Q-002 · watched-thing
**Needs:** trigger · **Opened:** 2026-09-17 · **Status:** OPEN

Watch it.
EOF
    : > docs/working/questions-archive.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *"Q-002"* ]]
    [[ "$section" != *"- Q-001"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"agent=1, trigger=1"* ]] || { echo "$section"; return 1; }
    # No open entries: the route line says none.
    printf '# Running questions\n\n## Index\n\n<!-- index:start -->\n<!-- index:end -->\n\n## Open\n' > docs/working/questions.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"Open by route: none"* ]] || { echo "$output" | sed -n '/## 3/,/## 4/p'; return 1; }
}

@test "section 3 counts the new owner routes and never lists them as watched (decision 040)" {
    mkdir -p docs/working
    e() { printf '### %s · %s\n**Needs:** %s · **Opened:** 2026-10-28 · **Status:** OPEN\n\nAbout it.\n\n' "$1" "$2" "$3"; }
    { echo '# Running questions'; echo; echo '## Open'; echo
      e Q-001 walk-the-trigger-flow 'you: walkthrough'; e Q-002 deferred-read 'you: fyi'; e Q-003 watched 'trigger'; } > docs/working/questions.md
    : > docs/working/questions-archive.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *"- Q-003"* && "$section" != *"- Q-001"* && "$section" != *"- Q-002"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"Open by route: trigger=1, you: fyi=1, you: walkthrough=1"* ]] || { echo "$section"; return 1; }
}

@test "a questions.sh failure is reported, never shown as 'None open.'" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n\n### Q-001 · x\n**Needs:** trigger · **Opened:** 2026-09-17 · **Status:** OPEN\n' > docs/working/questions.md
    # No questions-archive.md: questions.sh open exits non-zero.
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *"questions.sh open failed"* ]] || { echo "$section"; return 1; }
    [[ "$section" != *"None open."* ]]
}

@test "a repo whose only branch is master works" {
    M="$BATS_TEST_TMPDIR/mrepo"
    make_repo "$M" master
    cd "$M" || return 1
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    [[ "$output" == *"on \`master\`"* ]]
    [[ "$output" == *"3 merge(s)"* ]]
}

@test "an origin/HEAD naming an option-like branch cannot make git write a file" {
    victim="$BATS_TEST_TMPDIR/victim.txt"
    echo keep > "$victim"
    git update-ref "refs/heads/--output=$victim" HEAD
    git update-ref refs/remotes/origin/main HEAD
    git symbolic-ref refs/remotes/origin/HEAD "refs/remotes/origin/--output=$victim" 2>/dev/null \
        || git symbolic-ref refs/remotes/origin/HEAD "refs/heads/--output=$victim"
    run --separate-stderr bash "$DC"
    [ "$(cat "$victim")" = "keep" ] || { echo "victim file was modified"; return 1; }
    [ "$status" -eq 0 ]
}

@test "rejects a malformed --since and an unknown option" {
    run --separate-stderr bash "$DC" --since 2026/01/01
    [ "$status" -eq 1 ]
    run --separate-stderr bash "$DC" --since=2026-13-45
    [ "$status" -eq 1 ]
    # Well shaped but not a real day: the lib's realday refuses it.
    run --separate-stderr bash "$DC" --since=2026-02-30
    [ "$status" -eq 1 ] && [[ "$stderr" == *"--since must be a real YYYY-MM-DD date"* ]]
    run --separate-stderr bash "$DC" --bogus
    [ "$status" -eq 1 ]
    # An empty value is an error, not "no flag", and the message is plain.
    run --separate-stderr bash "$DC" --since=
    [ "$status" -eq 1 ]
    # shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
    [[ "$stderr" == *"--since needs a value"* && "$stderr" != *"line "* ]] || { echo "$stderr"; return 1; }
    run --separate-stderr bash "$DC" --sample
    [ "$status" -eq 1 ]
}

@test "flags a merge that changed code with no doc change, not one that did both" {
    git checkout -q -b code && echo x > tool.sh && git add tool.sh && git commit -q -m code
    git checkout -q main && git merge -q --no-ff code -m "merge: code only"
    git checkout -q -b both && echo y >> tool.sh && mkdir -p docs && echo d > docs/tool.md
    git add -A && git commit -q -m both && git checkout -q main && git merge -q --no-ff both -m "merge: code and docs"
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 6/,/## 7/p')
    [[ "$section" == *"merge: code only (1 file(s), no doc change)"* ]] || { echo "$section"; return 1; }
    [[ "$section" != *"code and docs"* && "$section" != *"feature 1"* ]] || { echo "$section"; return 1; }
    # README_gen.sh is code; a README.txt or docs/ alone is a doc.
    for spec in "readme-like:src/README_gen.sh:flag" "readme-txt:x.sh lib/README.txt:ok" "docs-only:docs/a.txt y.sh:ok" "md-only:notes.md z.sh:ok" "md-upper:NOTES.MD w.sh:ok"; do
        IFS=: read -r br files _ <<< "$spec"
        git checkout -q -b "$br"
        for f in $files; do mkdir -p "$(dirname "$f")"; echo "$br" >> "$f"; done
        git add -A && git commit -q -m "$br" && git checkout -q main && git merge -q --no-ff "$br" -m "merge: $br"
    done
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 6/,/## 7/p')
    for spec in readme-like:flag readme-txt:ok docs-only:ok md-only:ok md-upper:ok; do
        IFS=: read -r br want <<< "$spec"
        if [[ "$want" == flag ]]; then [[ "$section" == *"merge: $br "* ]]; else [[ "$section" != *"merge: $br "* ]]; fi \
            || { echo "$br: expected $want"; echo "$section"; return 1; }
    done
}

@test "prints the step 4b and step 5 inputs" {
    mkdir -p skills/demo docs/decisions docs/working
    echo s > skills/demo/SKILL.md && echo r > docs/decisions/001-big.md
    git add -A && git commit -q -m "skill and record"
    # Changed and reverted inside the window: still a change.
    echo t > skills/demo/tmp.md && git add -A && git commit -q -m tmp && git rm -q skills/demo/tmp.md && git commit -q -m untmp
    git checkout -q -b wf && mkdir -p workflows && echo w > workflows/flow.md && git add -A && git commit -q -m wf
    git checkout -q main && git merge -q --no-ff wf -m "merge: wf" && git rm -q workflows/flow.md && git commit -q -m "drop wf"
    # A non-ASCII skill name still counts.
    mkdir -p "skills/café" && echo c > "skills/café/SKILL.md" && git add -A && git commit -q -m cafe
    # Heading case and suffixes do not hide items.
    printf '# Roadmap\r\n\r\n## Now (current)\r\n- a\r\n\r\n## In Flight\r\n- b\r\n- c\r\n\r\n## Next\r\n1. d\r\n\r\n## Nextgen ideas\r\n- not next\r\n' > docs/roadmap.md
    printf '# Ideas\n- old (signal: x)\n\n## Brainstorm 2026-01-01\n- one (signal: a)\n- a format example, not a seed\n- (signal: unclosed\n- two (signal: b)\n' > docs/working/idea-log.md
    DEV_CYCLE_TODAY=2026-01-08 run --separate-stderr bash "$DC" --since=2000-01-01
    # Section 5 uses the same heading rule: CRLF on a bare heading here, then a
    # suffix below; "## Nextgen" is not Next.
    first="$output"
    roadmap=$(echo "$first" | sed -n '/## 5/,/## 6/p')
    [[ "$roadmap" == *"> 1. d"* && "$roadmap" != *"not next"* ]] || { echo "$roadmap"; return 1; }
    printf '## NEXT (ranked)\n1. e\n## Nextgen\n- not next\n' > "$BATS_TEST_TMPDIR/r2.md"
    cp "$BATS_TEST_TMPDIR/r2.md" docs/roadmap.md
    run --separate-stderr bash "$DC" --since=2000-01-01
    roadmap2=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$roadmap2" == *"> 1. e"* && "$roadmap2" != *"not next"* ]] || { echo "$roadmap2"; return 1; }
    section=$(echo "$first" | sed -n '/## 7/,/## 8/p')
    for t in "in the window: 4" "    - skills/café/SKILL.md" "    - skills/demo/SKILL.md" "    - skills/demo/tmp.md" "    - workflows/flow.md" "    - docs/decisions/001-big.md" \
             "Roadmap Now: 1 item(s)" "Roadmap In flight: 2 item(s)" "Roadmap Next: 1 item(s)" \
             "Last brainstorm: 2026-01-01 (7 day(s) ago)" "Ideas seeded since: 2"; do
        [[ "$section" == *"$t"* ]] || { echo "missing: $t"; echo "$section"; return 1; }
    done
}

@test "step 5 counts only seeds absent from the log at the commit that added the last brainstorm heading" {
    # Bug 1 (brief 2026-10-30-brainstorm-trigger-count): a brainstorm writes its
    # heading, then its own ideas in the seed shape; the old count took them as seeds.
    mkdir -p docs/working
    printf '# Roadmap\n\n## Now\n- a\n' > docs/roadmap.md
    printf '# Idea log\n- old (signal: x)\n\n## Brainstorm 2026-01-01\n\n- own one (signal: a)\n- own two (signal: b)\n- own three (signal: c)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m "iteration: brainstorm, roadmap"
    c=$(git log -1 --format=%h)
    printf -- '- new one (signal: d)\n' >> docs/working/idea-log.md
    git add -A && git commit -q -m "iteration: a seed"
    printf -- '- new two (signal: e)\n' >> docs/working/idea-log.md   # uncommitted: counts too
    DEV_CYCLE_TODAY=2026-01-08 run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    [[ "$section" == *"- Ideas seeded since: 2 (absent from the log at $c, the commit that added the last brainstorm heading)"* ]] || { echo "$section"; return 1; }
}

@test "step 5 says whether roadmap Now changed since the last brainstorm's commit" {
    # Bug 2 (philosophy-research F-003): the Now trigger fired again on an unchanged Now.
    mkdir -p docs/working
    printf '# Roadmap\n\n## Now\n- a\n\n## Next\n- b\n' > docs/roadmap.md
    printf '# Idea log\n\n## Brainstorm 2026-01-01\n- own (signal: a)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m "iteration: brainstorm, roadmap"
    c=$(git log -1 --format=%h)
    # Other sections and a CRLF save do not count as a change to Now.
    printf '# Roadmap\r\n\r\n## Now\r\n- a\r\n\r\n## Next\r\n- b\r\n- c\r\n' > docs/roadmap.md
    git add -A && git commit -q -m "next grows"
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    [[ "$output" == *"- Roadmap Now since the last brainstorm: unchanged since $c"* ]] || { echo "$output" | sed -n '/## 7\./,/## 7b/p'; return 1; }
    printf '# Roadmap\n\n## Now\n- a, reworded\n' > docs/roadmap.md
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    [[ "$output" == *"- Roadmap Now since the last brainstorm: changed since $c"* ]] || { echo "$output" | sed -n '/## 7\./,/## 7b/p'; return 1; }
}

@test "step 5 counts by content: a merge that puts main's seeds above the brainstorm, and a roadmap absent then" {
    mkdir -p docs/working
    printf '# Idea log\n- old (signal: x)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m base
    git checkout -q -b iter
    printf '\n## Brainstorm 2026-01-01\n- own one (signal: a)\n- own two (signal: b)\n- own three (signal: c)\n' >> docs/working/idea-log.md
    git add -A && git commit -q -m "iteration: brainstorm (no roadmap yet)"
    c=$(git log -1 --format=%h)
    git checkout -q main
    printf -- '- main one (signal: d)\n- main two (signal: e)\n' >> docs/working/idea-log.md
    git add -A && git commit -q -m "seeds on main"
    git merge -q iter -m "merge iter" 2>/dev/null || true
    # Resolve seeds first: the brainstorm block moves down two lines.
    printf '# Idea log\n- old (signal: x)\n- main one (signal: d)\n- main two (signal: e)\n\n## Brainstorm 2026-01-01\n- own one (signal: a)\n- own two (signal: b)\n- own three (signal: c)\n' > docs/working/idea-log.md
    printf '# Roadmap\n\n## Now\n- a\n' > docs/roadmap.md
    git add -A && git commit -q -m "merge iter"
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    # main's two seeds are new to the brainstorm; its own three are not.
    [[ "$section" == *"- Ideas seeded since: 2 (absent from the log at $c, the commit that added the last brainstorm heading)"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"- Roadmap Now since the last brainstorm: changed since $c (no docs/roadmap.md there)"* ]] || { echo "$section"; return 1; }
}

@test "step 5 does not trust blame when the heading's commit is not the one that added it, or the clone is shallow" {
    mkdir -p docs/working
    printf '# Roadmap\n\n## Now\n- a\n' > docs/roadmap.md
    # The heading committed without a final newline: the next append rewrites that
    # line, so blame names the seed's commit; the count check refuses it.
    printf '# Idea log\n- own (signal: a)\n## Brainstorm 2026-01-01' > docs/working/idea-log.md
    git add -A && git commit -q -m brainstorm
    printf '\n- new (signal: b)\n' >> docs/working/idea-log.md
    git add -A && git commit -q -m seed
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    [[ "$section" == *"- Ideas seeded since: 1 (counted from the last brainstorm heading: no commit found for it)"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"- Roadmap Now since the last brainstorm: cannot tell (no commit found for the heading); read it as changed"* ]] || { echo "$section"; return 1; }
    # A shallow clone: blame would name the boundary commit, so nothing is trusted.
    printf -- '- own (signal: a)\n\n## Brainstorm 2026-01-02\n- own two (signal: c)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m brainstorm2
    printf -- '- later (signal: d)\n' >> docs/working/idea-log.md
    git add -A && git commit -q -m seed2
    git clone -q --depth 1 "file://$R" "$BATS_TEST_TMPDIR/shallow"
    cd "$BATS_TEST_TMPDIR/shallow" || return 1
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    [[ "$section" == *"- Ideas seeded since: 2 (counted from the last brainstorm heading: no commit found for it)"* ]] || { echo "$section"; return 1; }
}

@test "step 5 falls back to the heading, and to 'cannot tell', when the heading's commit is unknown" {
    # An uncommitted heading has no commit: count from the heading (the old rule)
    # and report Now as cannot tell, which the skill reads as changed.
    mkdir -p docs/working
    printf '# Roadmap\n\n## Now\n- a\n' > docs/roadmap.md
    printf '# Idea log\n- old (signal: x)\n' > docs/working/idea-log.md
    git add -A && git commit -q -m "log"
    printf '\n## Brainstorm 2026-01-01\n- own (signal: a)\n' >> docs/working/idea-log.md
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    [[ "$section" == *"- Ideas seeded since: 1 (counted from the last brainstorm heading: no commit found for it)"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"- Roadmap Now since the last brainstorm: cannot tell (no commit found for the heading); read it as changed"* ]] || { echo "$section"; return 1; }
    # No brainstorm at all: nothing to compare against.
    git checkout -q -- docs/working/idea-log.md
    run --separate-stderr bash "$DC" --since=2000-01-01
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 7\./,/## 7b/p')
    [[ "$section" == *"- Ideas seeded since: 1 (no brainstorm heading: the whole log)"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"- Roadmap Now since the last brainstorm: no brainstorm recorded"* ]] || { echo "$section"; return 1; }
}

@test "--check-path allows tracked files and ignored docs/working files, and nothing else" {
    mkdir -p docs/working docs/decisions "$BATS_TEST_TMPDIR/outside"
    printf 'docs/working/round-*.md\n.env\n' > .gitignore
    echo i > docs/working/ideas.md && echo d > docs/decisions/001-x.md && echo g > .gitignore-like.md
    git add -A && git commit -qm files
    echo r > docs/working/round-1.md      # ignored, under docs/working: allowed
    echo s > .env                          # ignored elsewhere: never
    echo u > docs/untracked.md             # untracked: never
    echo o > "$BATS_TEST_TMPDIR/outside/x.md"
    ln -s "$BATS_TEST_TMPDIR/outside/x.md" docs/working/round-2.md
    run --separate-stderr bash "$DC" --check-path 'docs/working/*.md' docs/decisions/001-x.md docs .env \
        docs/untracked.md .git/config .GIT/config '../x' /etc/passwd -x "a'b" '.g*' docs/working/round-2.md
    [ "$status" -eq 0 ]
    for want in "ok docs/working/ideas.md" "ok docs/working/round-1.md" "ok docs/decisions/001-x.md" \
                "skip docs: a directory, not a file" "skip .env: no tracked file" "skip docs/untracked.md: no tracked file" \
                "skip .git/config: not an allowed path form" "skip .GIT/config: not an allowed path form" \
                "skip ../x: not an allowed path form" "skip /etc/passwd: not an allowed path form" \
                "skip -x: not an allowed path form" "skip a'b: not an allowed path form" \
                "skip .gitignore: not an allowed path form" \
                "skip docs/working/round-2.md: reached through a symlink"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    [[ "$output" != *"ok docs/working/round-2.md"* && "$output" != *"ok .env"* ]]
    run --separate-stderr bash "$DC" --check-path
    [ "$status" -eq 1 ]
    # A symlinked parent directory (git tracks the link itself and lists nothing
    # through it), ** across directories, a case variant, a glob over too many files.
    mkdir -p "$BATS_TEST_TMPDIR/outside/d" && echo x > "$BATS_TEST_TMPDIR/outside/d/f.md"
    ln -s "$BATS_TEST_TMPDIR/outside/d" docs/working/linkdir
    for i in $(seq 1 55); do echo "$i" > "docs/decisions/m$i.md"; done
    git add -A && git commit -qm many
    run --separate-stderr bash "$DC" --check-path 'docs/working/linkdir/f.md' 'docs/**' '.Git/x' 'docs/decisions/*.md'
    [[ "$output" == *"skip docs/working/linkdir/f.md: no tracked file"* || "$output" == *"skip docs/working/linkdir/f.md: reached through a symlink"* ]] || { echo "$output"; return 1; }
    [[ "$output" != *"ok docs/working/linkdir"* ]]
    [[ "$output" == *"ok docs/decisions/001-x.md"* && "$output" == *"skip docs/**: matches more than 50"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"skip .Git/x: not an allowed path form"* ]]
    [[ "$output" == *"skip docs/decisions/*.md: matches more than 50 files"* ]] || { echo "$output" | tail -3; return 1; }
}

@test "section 3 lists watches from watching.md and legacy ones from questions.md, and says when watching.md is missing (decision 040 unit 3)" {
    mkdir -p docs/working
    e() { printf '### %s · %s\n**Needs:** %s · **Opened:** 2026-10-28 · **Status:** %s\n\nAbout it.\n\n' "$1" "$2" "$3" "${4:-OPEN}"; }
    { echo '# Running questions'; echo; echo '## Open'; echo; e Q-001 old-watch trigger; e Q-002 ask 'you: judgment'; } > docs/working/questions.md
    : > docs/working/questions-archive.md
    # No watching.md yet: the legacy watch alone, marked, and a note naming init.
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *"No docs/working/watching.md in this repo: watches are read from docs/working/questions.md only"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"- Q-001  trigger           old-watch (legacy, in questions.md: step 1b's \`questions.sh migrate\` moves it)"* ]] || { echo "$section"; return 1; }
    # watching.md: its open watch listed unmarked, its closed one not at all.
    { echo '# Watching'; echo; echo '## Open'; echo; e Q-003 new-watch deferred; echo '## Closed'; echo; e Q-004 met-watch trigger ANSWERED; } > docs/working/watching.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *$'\n- Q-003  deferred          new-watch\n'* && "$section" == *"- Q-001  trigger           old-watch (legacy"* ]] || { echo "$section"; return 1; }
    [[ "$section" != *"Q-004"* && "$section" != *"No docs/working/watching.md"* ]] || { echo "$section"; return 1; }
    [[ "$section" == *"Open by route: deferred=1, trigger=1, you: judgment=1"* ]] || { echo "$section"; return 1; }
    # A watch whose Needs line is gone (empty route) or misspelt still lists, marked.
    sed -i '/^## Closed/i ### Q-005 · lost-needs\n\n### Q-006 · typo-route\n**Needs:** triger · **Opened:** 2026-10-28 · **Status:** OPEN\n' docs/working/watching.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    echo "$section" | grep -q '^- Q-005 .*lost-needs.*(malformed route: `questions.sh check` names it)$' || { echo "$section"; return 1; }
    [[ "$section" == *"- Q-006  triger            typo-route (malformed route"* && "$section" != *"- Q-002"* ]] || { echo "$section"; return 1; }
    sed -i '/^### Q-005/,/^$/d; /^### Q-006/,/^$/d' docs/working/watching.md
    # Exported paths are not followed: the digest reads the files it checked.
    QUESTIONS_WATCHING="$BATS_TEST_TMPDIR/elsewhere.md" QUESTIONS_LIVE="$BATS_TEST_TMPDIR/l.md" QUESTIONS_ARCHIVE="$BATS_TEST_TMPDIR/a.md" \
        run --separate-stderr bash "$DC"
    [[ "$output" == *$'\n- Q-003  deferred'* && "$output" == *"- Q-001  trigger"* ]] || { echo "$output" | sed -n '/## 3/,/## 4/p'; return 1; }
    # A symlinked watching.md stops the section, never read through.
    mkdir -p "$BATS_TEST_TMPDIR/outside"; mv docs/working/watching.md "$BATS_TEST_TMPDIR/outside/w.md"
    ln -s "$BATS_TEST_TMPDIR/outside/w.md" docs/working/watching.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    [[ "$section" == *"**Watched questions were NOT checked** — docs/working/watching.md is not read"* && "$section" != *"Q-003"* ]] || { echo "$section"; return 1; }
    [[ "$(echo "$output" | sed -n '/## 8/,$p')" == *"- docs/working/watching.md"* ]] || { echo "$output"; return 1; }
}

@test "--check-write allows watching.md and migrate's roadmap listing (decision 040 unit 3)" {
    run --separate-stderr bash "$DC" --check-write docs/working/watching.md docs/working/roadmap-from-questions.md docs/working/Watching.md
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "ok docs/working/watching.md" ] && [ "${lines[1]}" = "ok docs/working/roadmap-from-questions.md" ] || { echo "$output"; return 1; }
    [[ "${lines[2]}" == "skip docs/working/Watching.md: not one of the dev cycle's own files" ]] || { echo "$output"; return 1; }
}

@test "--check-write allows a dated weekly digest only, and a symlinked weekly directory is refused and listed in section 8 (brief 2026-11-06-codify-trial-practices)" {
    run --separate-stderr bash "$DC" --check-write docs/working/weekly/2026-11-13.md docs/working/weekly/notes.md docs/working/Weekly/2026-11-13.md
    [ "$status" -eq 0 ] && [ "$output" = "ok docs/working/weekly/2026-11-13.md
skip docs/working/weekly/notes.md: not one of the dev cycle's own files
skip docs/working/Weekly/2026-11-13.md: not one of the dev cycle's own files" ] || { echo "$output"; return 1; }
    mkdir -p docs/working "$BATS_TEST_TMPDIR/outside"; ln -s "$BATS_TEST_TMPDIR/outside" docs/working/weekly
    run --separate-stderr bash "$DC" --check-write docs/working/weekly/2026-11-13.md
    [[ "$output" == "skip docs/working/weekly/2026-11-13.md: reached through a symlink"* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC"
    [[ "$(echo "$output" | sed -n '/## 8/,$p')" == *"- docs/working/weekly"* ]] || { echo "$output" | sed -n '/## 8/,$p'; return 1; }
}

@test "--check-write allows a new file under plain directories and refuses symlinks" {
    mkdir -p docs/working "$BATS_TEST_TMPDIR/outside"
    ln -s "$BATS_TEST_TMPDIR/outside" docs/working/briefs
    ln -s "$BATS_TEST_TMPDIR/outside/r.md" docs/roadmap.md
    run --separate-stderr bash "$DC" --check-write docs/working/cycles/cycle-2026-01-01.md \
        docs/working/briefs/2026-01-01-x.md docs/roadmap.md ../out AGENTS.md scripts/x.sh .env \
        docs/working/idea-log.md docs/working/briefs/x.md
    [ "$status" -eq 0 ]
    for want in "ok docs/working/cycles/cycle-2026-01-01.md" "skip docs/working/briefs/2026-01-01-x.md: reached through a symlink" \
                "skip docs/roadmap.md: reached through a symlink" "skip ../out: not an allowed path form" \
                "skip AGENTS.md: not one of the dev cycle's own files" "skip scripts/x.sh: not one of" \
                "skip .env: not one of" "ok docs/working/idea-log.md" "skip docs/working/briefs/x.md: not one of"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-brief allows only a dated build brief" {
    mkdir -p docs/working
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-x-2.md docs/roadmap.md \
        docs/working/idea-log.md docs/working/cycles/cycle-2026-01-01.md docs/working/briefs/2026-1-01-x.md \
        docs/working/briefs/2026-01-01-X.md AGENTS.md
    [ "$status" -eq 0 ]
    [[ "$output" == *"ok docs/working/briefs/2026-01-01-x-2.md"* ]] || { echo "$output"; return 1; }
    [ "$(grep -c '^skip .*: not a build brief' <<<"$output")" -eq 6 ] || { echo "$output"; return 1; }
}

@test "--check-branch allows only a plain, valid branch name" {
    git branch feat/x-1
    run --separate-stderr bash "$DC" --check-branch feat/x-1 chore/dev-cycle-2026-01-01 main '--output=x' -x \
        'a..b' x.lock 'a b' 'a/' 'a;b' 'HEAD@{1}' HEAD refs/heads/x
    [ "$status" -eq 0 ]
    for want in "ok feat/x-1 $(git rev-parse feat/x-1)" "absent chore/dev-cycle-2026-01-01" "skip main: the default branch" \
                "skip --output=x: not an allowed branch name" \
                "skip -x: not an allowed" "skip a..b: not a valid branch name" "skip x.lock: not a valid" \
                "skip a b: not an allowed" "skip a/: not a valid" "skip a;b: not an allowed" "skip HEAD@{1}: not an allowed" \
                "skip HEAD: not a valid" "skip refs/heads/x: not a valid"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    [ "$(grep -c '^ok ' <<<"$output")" -eq 1 ]
}

@test "--check-path does not warn per match under an uninstalled locale" {
    mkdir -p docs/decisions
    for i in 1 2 3 4 5 6; do echo "$i" > "docs/decisions/m$i.md"; done
    git add -A && git commit -qm files
    run --separate-stderr env LC_ALL=xx_XX.UTF-8 bash "$DC" --check-path 'docs/decisions/*.md' docs/decisions/m1.md
    [ "$status" -eq 0 ]
    [ "$(grep -c '^ok ' <<<"$output")" -eq 7 ]
    # At most bash's own start-up warnings (one per bash process), none per match.
    # shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
    [ "$(grep -c . <<<"$stderr")" -le 2 ] || { echo "$stderr"; return 1; }
}

@test "--check-path reports an ignored docs/working name that is not UTF-8" {
    mkdir -p docs/working && echo 'docs/working/r*' > .gitignore
    git add -A && git commit -qm ignore
    echo x > "docs/working/r$(printf '\xff').md"
    run --separate-stderr env LC_ALL=C.UTF-8 bash "$DC" --check-path 'docs/working/*'
    [ "$status" -eq 0 ]
    [[ "$output" == "skip docs/working/r"*".md: not an allowed path form" ]] || { echo "$output"; return 1; }
}

@test "--check-branch gives the branch's own hash, never a tag's" {
    git branch feat/real
    git tag refs/heads/feat/ghost 2>/dev/null || git tag "refs/heads/feat/ghost"
    run --separate-stderr bash "$DC" --check-branch feat/real feat/ghost
    [ "$status" -eq 0 ]
    [[ "$output" == *"ok feat/real $(git rev-parse feat/real)"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"absent feat/ghost"* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-branch
    [ "$status" -eq 1 ]
    [[ "$stderr" == *"needs at least one argument"* ]]
}

@test "--check-fix allows only existing docs/ and README.md files" {
    mkdir -p docs/decisions hooks egress
    echo d > docs/decisions/log.md && echo r > README.md && echo h > hooks/x.sh && echo e > egress/x.txt && echo a > AGENTS.md
    git add -A && git commit -qm files
    run --separate-stderr bash "$DC" --check-fix docs/decisions/log.md README.md hooks/x.sh egress/x.txt AGENTS.md \
        docs/new.md 'docs/*.md' docs
    [ "$status" -eq 0 ]
    for want in "skip docs/decisions/log.md: in-cycle fixes edit only" "ok README.md" "skip hooks/x.sh: in-cycle fixes edit only" \
                "skip egress/x.txt: in-cycle fixes edit only" "skip AGENTS.md: in-cycle fixes edit only" \
                "skip docs/new.md: no tracked file" "skip docs/*.md: --check-fix takes one file" "skip docs: in-cycle fixes edit only"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-answer reads keep-or-drop answers in the archive's real shapes" {
    mkdir -p docs/working
    q() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\nkeep or drop?\n\n%s\n\n' "$1" "$2"; }
    {
        echo '# Questions'; echo; echo '## Open'; echo
        q Q-001 '**Answer (2026-09-28): [1].** The user ran it; reopen with [2] if needed.'
        q Q-002 '- **Answer (2026-10-01, in chat):** [2]. Dropped.'
        q Q-003 '**Answered 2026-09-17: between [1] and [2].**'
        q Q-004 '**Answered 2026-09-17: keep. Still wanted.**'
        q Q-005 '**Answered 2026-09-17: keep both — neither is wrong.**'
        q Q-006 'Q-006: DROP'
        q Q-007 '**Answering this later:** [2]'
        q Q-008 '**ANSWERED 2026-09-20, run 3: [2] drop it.** Notes [1].'
        q Q-009 '- **If the answer differs:** nothing.'
        printf '### Q-010 · keep-or-drop-x-2\n**Needs:** you: judgment · **Status:** OPEN\n\nkeep or drop?\n'
    } > docs/working/questions.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-001 Q-002 Q-003 Q-004 Q-005 Q-006 Q-007 Q-008 Q-009 Q-010 Q-999 'Q-1;x'
    [ "$status" -eq 0 ]
    for want in "keep Q-001" "drop Q-002" "unrecognized Q-003" "keep Q-004" "unrecognized Q-005" "drop Q-006" \
                "unrecognized Q-007" "drop Q-008" "unrecognized Q-009" "open Q-010" "skip Q-999: no such entry" "skip Q-1;x: not a question ID"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-answer: notes cannot flip an answer; line-start labels only, fences, duplicates, CR, the archive" {
    mkdir -p docs/working
    q() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\nkeep or drop?\n\n%s\n\n' "$1" "$2"; }
    {
        echo '# Questions'; echo
        q Q-1 '- **Answer (2026-10-01, in chat):** drop. Option [1] would cost more.'
        q Q-2 'Q-2: keep, not [2]'
        q Q-3 '**Answer:** drop — [1] was the interim'
        q Q-4 'Keep or drop? **Answered 2026-09-27: [1] supply the backstops.** Notes [2].'
        q Q-5 '**Answered 2026-09-27 10:30: [2].**'
        # shellcheck disable=SC2016  # literal ``` fence, not a command substitution
        printf '### Q-6 · x\n**Status:** OPEN\n\n```\n**Answer:** [2]\n```\n\n'
        q Q-8 "$(printf '**Answer:** [1].\r')"
        q Q-9 '**Answer:** [1].'
        q Q-9 '**Answer:** [2].'
        q Q-10 '**Answer:** [2].'
    } > docs/working/questions.md
    { echo '# Archive'; echo; q Q-100 '**Answer:** [1].'; q Q-10 '**Answer:** [1].'; } > docs/working/questions-archive.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-6 Q-7 Q-8 Q-9 Q-10 Q-100
    [ "$status" -eq 0 ]
    for want in "drop Q-1" "keep Q-2" "drop Q-3" "unrecognized Q-4" "drop Q-5" "open Q-6" "skip Q-7: no such entry" \
                "keep Q-8" "skip Q-9: more than one entry" "skip Q-10: an entry with this heading in both" "keep Q-100"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    # A questions.md that is not plain is reported, not passed over to the archive.
    git mv docs/working/questions.md docs/working/q-real.md && ln -s q-real.md docs/working/questions.md
    git add -A && git commit -qm link
    run --separate-stderr bash "$DC" --check-answer Q-100
    [[ "$output" == "skip Q-100: docs/working/questions.md is not a regular file on the default branch"* ]] || { echo "$output"; return 1; }
}

@test "--check-fix refuses code, the user's own files and ignored scratch under docs/" {
    mkdir -p docs/reviews/execution-logs docs/human-author docs/working docs/guides
    echo 'docs/working/round-*' > .gitignore
    echo s > docs/reviews/execution-logs/x.sh && echo a > docs/human-author/answers.txt && echo h > docs/human-author/notes.md
    echo g > docs/guides/g.md && echo w > docs/working/plan.md && echo r > docs/roadmap.md
    git add -A && git commit -qm files
    echo i > docs/working/round-3.md
    run --separate-stderr bash "$DC" --check-fix docs/guides/g.md docs/reviews/execution-logs/x.sh docs/human-author/answers.txt \
        docs/human-author/notes.md docs/working/round-3.md docs/working/plan.md docs/roadmap.md
    [ "$status" -eq 0 ]
    [ "$(grep -c '^ok ' <<<"$output")" -eq 1 ] && [[ "$output" == *"ok docs/guides/g.md"* ]] || { echo "$output"; return 1; }
    [ "$(grep -c '^skip .*: in-cycle fixes edit only' <<<"$output")" -eq 5 ] || { echo "$output"; return 1; }
    [[ "$output" == *"skip docs/roadmap.md: one of the cycle's own files (the cycle writes it with no pre-write check; step 9's --cycle-diff bounds what lands)"* ]] || { echo "$output"; return 1; }
}

@test "closed briefs move out of the glob, so open ones are listed past 50 briefs" {
    mkdir -p docs/working/briefs/closed
    for i in $(seq 10 64); do echo c > "docs/working/briefs/closed/2026-01-$((i % 28 + 1))-b$i.md"; done
    echo o > docs/working/briefs/2026-03-01-open-a.md && echo o > docs/working/briefs/2026-03-02-open-b.md
    git add -A && git commit -qm briefs
    run --separate-stderr bash "$DC" --check-path 'docs/working/briefs/*.md'
    [ "$(grep -c '^ok ' <<<"$output")" -eq 2 ] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-write docs/working/briefs/closed/2026-03-01-open-a.md
    [[ "$output" == "ok docs/working/briefs/closed/2026-03-01-open-a.md" ]] || { echo "$output"; return 1; }
    # A closed/ path is read for its state (not landed there yet: new); it never holds a slot.
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/closed/2026-03-01-open-a.md
    [[ "$output" == "ok docs/working/briefs/closed/2026-03-01-open-a.md new" ]] || { echo "$output"; return 1; }
}

@test "--check-answer reads a you: fyi's seen as no option, and a batched range line as no answer (decision 040)" {
    # An fyi is acknowledged, not decided: nothing gates on it, and a brief or a
    # merge approval that named one gets unrecognized (fail closed). A batch
    # (Q-4–Q-6: seen) is the owner's free text; it is recorded one Q-NNN line
    # per entry, because no reader takes a range as an answer label.
    mkdir -p docs/working
    f() { printf '### %s · fyi-x\n**Needs:** you: fyi · **Status:** %s\n\nRead this.\n\n%s\n\n' "$1" "$2" "$3"; }
    {
        echo '# Questions'; echo
        f Q-1 ANSWERED 'Q-1: seen'
        f Q-2 ANSWERED '- **Answer (2026-10-28):** seen'
        f Q-3 OPEN 'Q-3: seen'
        f Q-4 ANSWERED "$(printf 'Q-4\342\200\223Q-6: seen\nQ-4: [1]')"
        f Q-5 ANSWERED "$(printf 'Q-5-Q-6: seen\nQ-5: [2]')"
        # seen is read (the first label wins), not skipped: a later [2] does not count.
        f Q-7 ANSWERED "$(printf 'Q-7: seen\nQ-7: [2]')"
        f Q-8 ANSWERED "$(printf '**Answer:** seen\nQ-8: [2]')"
    } > docs/working/questions.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-7 Q-8
    [ "$status" -eq 0 ]
    for want in "unrecognized Q-1" "unrecognized Q-2" "open Q-3" "keep Q-4" "drop Q-5" "unrecognized Q-7" "unrecognized Q-8"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-answer reads nothing from an entry not marked ANSWERED, and reads done" {
    mkdir -p docs/working
    o() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** OPEN\n\nkeep or drop?\n\n%s\n\n' "$1" "$2"; }
    a() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\nkeep or drop?\n\n%s\n\n' "$1" "$2"; }
    {
        echo '# Questions'; echo
        o Q-1 'Last time: **Answered 2026-09-01: [2].** was not read.'
        o Q-2 '> **Answer:** [2]'
        # shellcheck disable=SC2016  # literal backticks in the entry text
        o Q-3 'Reply like `**Answer:** [2]`.'
        o Q-4 '**Answer:** [2]'
        a Q-5 '**Answer:** [3] it shipped in abc123.'
        a Q-6 '**Answer:** done.'
        a Q-7 '**Answer:** not [2]; keep it'
        a Q-8 '**Answer format:** [2] means drop.'
        a Q-9 '| **Answer:** [1] | x |'
        a Q-11 '**Answer:** drop because [1] costs more'
        a Q-12 '    **Answer:** [2]'
    } > docs/working/questions.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-6 Q-7 Q-8 Q-9 Q-11 Q-12
    [ "$status" -eq 0 ]
    for want in "open Q-1" "open Q-2" "open Q-3" "open Q-4" "done Q-5" "done Q-6" "unrecognized Q-7" \
                "unrecognized Q-8" "unrecognized Q-9" "unrecognized Q-11" "unrecognized Q-12"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

# af_entries: questions.md with entries opened 2026-10-12 (ID STATUS ANSWER-LINE), committed.
af_entries() {
    mkdir -p docs/working docs/human-author
    {
        echo '# Questions'; echo
        while [[ $# -gt 0 ]]; do
            printf '### %s · x\n**Needs:** you: judgment · **Opened:** 2026-10-12 · **Status:** %s\n\nq?\n\n%s\n\n' "$1" "$2" "$3"; shift 3
        done
    } > docs/working/questions.md
    GIT_COMMITTER_DATE='2026-10-01T12:00:00+00:00' git add -A
    GIT_COMMITTER_DATE='2026-10-01T12:00:00+00:00' git commit -qm q
}
# af_commit DATE MESSAGE: commit the tree with that committer date (YYYY-MM-DD, noon UTC).
af_commit() { git add -A && GIT_COMMITTER_DATE="$1T12:00:00+00:00" git commit -qm "$2"; }

@test "--check-answer reads an owner's answers file added on or after the entry's Opened date; a conflict skips naming both (brief 2026-11-20-answers-file-route)" {
    af_entries Q-1 OPEN '' Q-2 OPEN '' Q-3 ANSWERED 'Q-3: [2]' Q-4 ANSWERED 'Q-4: [1]' Q-5 ANSWERED 'Q-5: [3]' \
        Q-6 OPEN '' Q-7 OPEN '' Q-8 OPEN '' Q-10 OPEN ''
    printf '### Q-9 · x\n**Needs:** you: judgment · **Status:** OPEN\n\nq?\n' >> docs/working/questions.md
    # An answers file added before Q-6 opened is not read (an old file's ID may name another question).
    printf 'Q-6: [1]\n' > docs/human-author/answers-10-11-26.txt; af_commit 2026-10-11 old
    printf '%s\n' 'Q-1: [1]' '- Q-2: drop, because' 'Q-3: [1]' 'Q-4: keep' 'Q-5: it shipped, see the thread' 'Q-7: [1]' 'Q-7: [2]' '```' 'Q-10: [1]' '```' 'Q-9: [1]' \
        > docs/human-author/answers-10-12-26.txt
    # Any other file under docs/human-author/ is not read.
    printf 'Q-8: [1]\n' > docs/human-author/notes.txt; printf 'Q-8: [1]\n' > docs/human-author/answers.md
    af_commit 2026-10-12 answers
    F=docs/human-author/answers-10-12-26.txt
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-6 Q-7 Q-8 Q-9 Q-10
    [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }
    [ "$output" = "keep Q-1 from $F:1
drop Q-2 from $F:2
skip Q-3: its entry in docs/working/questions.md reads drop but $F:3 reads keep
keep Q-4
done Q-5
open Q-6
skip Q-7: $F:6 reads keep but $F:7 reads drop
open Q-8
skip Q-9: its entry in docs/working/questions.md has no Opened: date (YYYY-MM-DD), so $F:11 is not read as its answer
open Q-10" ] || { echo "$output"; return 1; }
    # A file merged in from a side branch dates from the merge; a working-tree-only file counts for nothing.
    git checkout -q -b side; printf 'Q-6: [2]\n' > docs/human-author/answers-late.txt; af_commit 2026-10-01 side
    git checkout -q main; GIT_COMMITTER_DATE='2026-10-20T12:00:00+00:00' git merge -q --no-ff -m merge side
    printf 'Q-8: [1]\n' > docs/human-author/answers-wt.txt
    run --separate-stderr bash "$DC" --check-answer Q-6 Q-8
    [ "$output" = "drop Q-6 from docs/human-author/answers-late.txt:1
open Q-8" ] || { echo "$output"; return 1; }
}

@test "--check-answer holds a closing line from an answers file to that file: a match at any line stands, a deleted, prose or [4] line or a removed file skips, and a session answer is untouched (brief 2026-12-09-answers-file-close-line)" {
    F=docs/human-author/answers-10-12-26.txt
    af_entries Q-1 ANSWERED "Q-1: [1] (from $F:2)" Q-2 ANSWERED "- Q-2: [2] (from $F:3)" Q-3 ANSWERED 'Q-3: [1] (from the chat)' \
        Q-4 ANSWERED "Q-4: [1] (from $F:4)" Q-5 ANSWERED "Q-5: [3] (from $F:5)"
    printf '%s\n' 'notes' 'Q-1: [1]' 'Q-2: [2], because' 'Q-4: [1]' 'Q-5: done' > "$F"; af_commit 2026-10-12 answers
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5
    [ "$status" -eq 0 ] && [ -z "$stderr" ] && [ "$output" = "keep Q-1
drop Q-2
keep Q-3
keep Q-4
done Q-5" ] || { echo "$output"; echo "$stderr"; return 1; }
    # A reflow (lines moved, the option written another way) is no skip: the row keys on the path and the ID.
    printf '%s\n' 'Q-2: drop' '' 'Q-5: [3]' 'Q-4: [1]' '' 'Q-1: keep' > "$F"; af_commit 2026-10-13 reflow
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-4 Q-5
    [ "$output" = "keep Q-1
drop Q-2
keep Q-4
done Q-5" ] || { echo "$output"; return 1; }
    # Q-1's line deleted, Q-2's made prose, Q-4's a [4]; Q-5's another option is row 19's skip; a session answer holding "(from " is untouched.
    printf '%s\n' 'Q-2: let me think' 'Q-4: [4] something else' 'Q-5: [1]' > "$F"; af_commit 2026-10-14 edit
    W="but no line of that answers file on the default branch reads that option for"
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5
    [ "$output" = "skip Q-1: its entry in docs/working/questions.md records \"Q-1: [1] (from $F:2)\", $W Q-1 now (deleted, changed, or the file gone)
skip Q-2: its entry in docs/working/questions.md records \"Q-2: [2] (from $F:3)\", $W Q-2 now (deleted, changed, or the file gone)
keep Q-3
skip Q-4: its entry in docs/working/questions.md records \"Q-4: [1] (from $F:4)\", $W Q-4 now (deleted, changed, or the file gone)
skip Q-5: its entry in docs/working/questions.md reads done but $F:3 reads keep" ] || { echo "$output"; return 1; }
    # The file gone: a line of another answers file reading the same option does not stand in for it.
    printf 'Q-1: [1]\n' > docs/human-author/answers-other.txt; git rm -q "$F"; af_commit 2026-10-15 gone
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-3
    [ "$output" = "skip Q-1: its entry in docs/working/questions.md records \"Q-1: [1] (from $F:2)\", $W Q-1 now (deleted, changed, or the file gone)
keep Q-3" ] || { echo "$output"; return 1; }
}

@test "--check-answer names an answers file it cannot read, unless it predates the entry (brief 2026-11-20-answers-file-route)" {
    af_entries Q-1 OPEN '' Q-2 ANSWERED 'Q-2: [1]'
    ln -s answers-x.txt docs/human-author/answers-link.txt; af_commit 2026-10-11 link
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2
    [ "$output" = "open Q-1
keep Q-2" ] || { echo "$output"; return 1; }
    git rm -q docs/human-author/answers-link.txt; af_commit 2026-10-12 unlink; mkdir -p docs/human-author; ln -s answers-x.txt docs/human-author/answers-link.txt; af_commit 2026-10-13 relink
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2
    W="an answers file on or after its Opened: date cannot be read: docs/human-author/answers-link.txt is not a regular file on the default branch"
    [ "$output" = "skip Q-1: $W
skip Q-2: $W" ] || { echo "$output"; return 1; }
    git rm -q docs/human-author/answers-link.txt; mkdir -p docs/human-author; printf 'Q-1: [1]\n```\n' > docs/human-author/answers-fence.txt; af_commit 2026-10-13 fence
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: an answers file on or after its Opened: date cannot be read: the code fence opened at line 2 of docs/human-author/answers-fence.txt is never closed, so the file is not read" ] || { echo "$output"; return 1; }
    # An answers file added before the entry opened and edited since: its line for the ID is named, not read.
    git rm -q docs/human-author/answers-fence.txt; mkdir -p docs/human-author; printf 'x\n' > docs/human-author/answers-old.txt; af_commit 2026-10-11 old
    printf 'Q-1: [1]\n' >> docs/human-author/answers-old.txt; af_commit 2026-10-13 append
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2
    [ "$output" = "skip Q-1: docs/human-author/answers-old.txt:2 is in a file added before the entry opened (2026-10-11) and changed since (2026-10-13), so it is not read
keep Q-2" ] || { echo "$output"; return 1; }
    # The index is read per default-branch commit: moving MAIN_SHA and back re-reads it (board.sh's post-check does).
    run bash -c 'source "$1/scripts/lib/dev-cycle-read.sh" && resolve_main && check_answer Q-1 && MAIN_SHA="$(git rev-parse main~1)" && check_answer Q-1 && resolve_main && check_answer Q-1' _ "$REPO_ROOT"
    [ "$output" = "skip Q-1: docs/human-author/answers-old.txt:2 is in a file added before the entry opened (2026-10-11) and changed since (2026-10-13), so it is not read
open Q-1
skip Q-1: docs/human-author/answers-old.txt:2 is in a file added before the entry opened (2026-10-11) and changed since (2026-10-13), so it is not read" ] || { echo "$output"; return 1; }
    # A directory named answers-NAME is not a file to read either; it is named, never looked into.
    git rm -q docs/human-author/answers-old.txt; mkdir -p docs/human-author/answers-dir; printf 'Q-1: [1]\n' > docs/human-author/answers-dir/a.txt; af_commit 2026-10-13 dir
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: an answers file on or after its Opened: date cannot be read: docs/human-author/answers-dir is not a regular file on the default branch" ] || { echo "$output"; return 1; }
}

@test "--check-answer: a bare Q-NNN: line's next line can only refuse a recorded answer; an Opened: that is no real day is no date; an answered entry with no date still meets a disagreeing file; an executable answers file is not read (review-fix loop 2026-12-02)" {
    af_entries Q-1 ANSWERED 'Q-1: [1]' Q-2 ANSWERED 'Q-2: [1]' Q-3 ANSWERED 'Q-3: [1]' Q-4 OPEN ''
    printf '### %s · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\nq?\n\n%s: [1]\n\n' Q-5 Q-5 Q-6 Q-6 >> docs/working/questions.md
    printf '### Q-7 · x\n**Needs:** you: judgment · **Opened:** 2026-00-12 · **Status:** OPEN\n\nq?\n\n' >> docs/working/questions.md
    printf 'Q-7: [1]\n' > docs/human-author/answers-1-5-26.txt; af_commit 2026-01-05 old
    printf '%s\n' 'Q-1:' '[2] changed my mind, hold it' 'Q-2:' '' '[1] yes' 'Q-3:' 'it shipped, see the thread' 'Q-4:' '[1]' 'Q-5: [2]' 'Q-6: fine' \
        > docs/human-author/answers-10-14-26.txt; af_commit 2026-10-14 answers
    F=docs/human-author/answers-10-14-26.txt
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-6 Q-7
    [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }
    # Q-1: the owner's later [2] under a bare line refuses the recorded [1]; Q-2 and Q-3 agree or are prose (the recorder's
    # reading stands); Q-4: an open entry's bare line stays prose, never read as its answer; Q-5: no Opened: date, and a
    # file disagrees; Q-6: prose against a recorded answer; Q-7: 2026-00-12 is no date, so the old file is not its answer.
    [ "$output" = "skip Q-1: its entry in docs/working/questions.md reads keep but $F:1, a bare Q-1: line, has drop on its next line
keep Q-2
keep Q-3
unrecognized Q-4 from $F:8
skip Q-5: its entry in docs/working/questions.md reads keep but $F:10 reads drop
keep Q-6
skip Q-7: its entry in docs/working/questions.md has an Opened: date that is not a real day, so docs/human-author/answers-1-5-26.txt:1 is not read as its answer" ] || { echo "$output"; return 1; }
    # An executable answers file is named, not read: --main-log's answers class reads only mode 100644.
    printf 'Q-4: [1]\n' > docs/human-author/answers-x.txt; chmod +x docs/human-author/answers-x.txt; af_commit 2026-10-15 exec
    run --separate-stderr bash "$DC" --check-answer Q-4
    [ "$output" = "skip Q-4: an answers file on or after its Opened: date cannot be read: docs/human-author/answers-x.txt is an executable file on the default branch (only mode 100644 is read)" ] || { echo "$output"; return 1; }
}

@test "--check-answer: an answered entry meets a refusal in an older answers file changed since it opened, and an undated one an unreadable file (review-fix loop 2026-12-02, pass 2)" {
    af_entries Q-5 ANSWERED 'Q-5: [1]' Q-6 ANSWERED 'Q-6: [1]'
    printf '### Q-9 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\nq?\n\nQ-9: [1]\n\n' >> docs/working/questions.md
    printf 'Q-1: [1]\n' > docs/human-author/answers-10-5-26.txt; af_commit 2026-10-05 old
    # Q-6: an older file changed since, agreeing, is no stop.
    printf '%s\n' 'Q-1: [1]' 'Q-5: [2] hold it' 'Q-6: [1]' > docs/human-author/answers-10-5-26.txt; af_commit 2026-10-13 edit
    F=docs/human-author/answers-10-5-26.txt
    run --separate-stderr bash "$DC" --check-answer Q-5 Q-6 Q-9
    [ "$status" -eq 0 ] && [ "$output" = "skip Q-5: its entry in docs/working/questions.md reads keep but $F:2 reads drop
keep Q-6
keep Q-9" ] || { echo "$output"; echo "$stderr"; return 1; }
    printf 'Q-9: [2]\n```\n' > docs/human-author/answers-x.txt; af_commit 2026-10-14 broken
    run --separate-stderr bash "$DC" --check-answer Q-9
    [ "$output" = "skip Q-9: an answers file cannot be read: the code fence opened at line 2 of docs/human-author/answers-x.txt is never closed, so the file is not read" ] || { echo "$output"; return 1; }
    # A symlink replaced by a regular file (a type change, not a modify) is a change too (final pass).
    git rm -q docs/human-author/answers-x.txt; ln -s answers-10-5-26.txt docs/human-author/answers-link.txt; af_commit 2026-10-01 link
    rm docs/human-author/answers-link.txt; printf 'Q-6: [2]\n' > docs/human-author/answers-link.txt; af_commit 2026-10-15 unlink
    run --separate-stderr bash "$DC" --check-answer Q-6
    [ "$output" = "skip Q-6: docs/human-author/answers-10-5-26.txt:3 reads keep but docs/human-author/answers-link.txt:1 reads drop" ] || { echo "$output"; return 1; }
}

@test "--check-answer reads a range line in an owner's answers file as a line for each entry it spans; the window, a disagreement and a closing line hold as for a single line (brief 2026-12-15-answers-file-range-line)" {
    # The owner's line of 2026-12-14 (Q-463..469: [1]) over seven open entries; the long end, a "- " and leading zeros too.
    af_entries Q-463 OPEN '' Q-464 OPEN '' Q-465 OPEN '' Q-466 OPEN '' Q-467 OPEN '' Q-468 OPEN '' Q-469 OPEN '' Q-470 OPEN '' \
        Q-007 OPEN '' Q-008 OPEN '' Q-009 ANSWERED 'Q-009: [2]' Q-010 ANSWERED 'Q-010: [1]' Q-011 OPEN '' Q-012 OPEN '' Q-020 OPEN ''
    F=docs/human-author/answers-12-14-26.txt; G=docs/human-author/answers-b.txt; Q=docs/working/questions.md
    printf '%s\n' 'Q-462: [2]' '' 'Q-463..469: [1]' '' 'Q-470: [1]' '- Q-007..Q-011: drop' 'Q-008: [1]' 'see Q-012..012: [1] above' '```' 'Q-012..012: [1]' '```' > "$F"
    # Only an answers file is read; a range past the last entry names no entry yet.
    printf 'Q-012..012: [1]\n' > docs/human-author/notes.txt; printf 'Q-020..022: KEEP\n' > "$G"; af_commit 2026-10-12 answers
    run --separate-stderr bash "$DC" --check-answer Q-463 Q-464 Q-465 Q-466 Q-467 Q-468 Q-469 Q-470 Q-007 Q-008 Q-009 Q-010 Q-011 Q-012 Q-7 Q-020
    [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }
    [ "$output" = "keep Q-463 from $F:3
keep Q-464 from $F:3
keep Q-465 from $F:3
keep Q-466 from $F:3
keep Q-467 from $F:3
keep Q-468 from $F:3
keep Q-469 from $F:3
keep Q-470 from $F:5
drop Q-007 from $F:6
skip Q-008: $F:6 reads drop but $F:7 reads keep
drop Q-009
skip Q-010: its entry in $Q reads keep but $F:6 reads drop
drop Q-011 from $F:6
open Q-012
skip Q-7: no such entry in $Q or questions-archive.md on the default branch
keep Q-020 from $G:1" ] || { echo "$output"; return 1; }
    # Q-021 opens a day after G was added: passed over. Q-022 is filed the same day as G, after it: the range does not reach it.
    printf '### %s · x\n**Needs:** you: judgment · **Opened:** %s · **Status:** OPEN\n\nq?\n\n' Q-021 2026-10-13 Q-022 2026-10-12 >> "$Q"; af_commit 2026-10-13 later
    K="$(git rev-parse --short=12 HEAD~1)"
    R24="a range line, reaches Q-022, but its entry was not in a questions file when that line was last changed (commit $K), so it is not read for Q-022 (a line of its own, Q-022: [N], answers it)"
    run --separate-stderr bash "$DC" --check-answer Q-020 Q-021 Q-022
    [ "$output" = "keep Q-020 from $G:1
open Q-021
skip Q-022: $G:1, $R24" ] || { echo "$output"; return 1; }
    # A range that does not reach Q-022 is no line for it: Q-022's own line in another answers file answers it, with another option too.
    H=docs/human-author/answers-c.txt; printf 'Q-022: [2]\n' > "$H"; af_commit 2026-10-13 elsewhere
    run --separate-stderr bash "$DC" --check-answer Q-022
    [ "$output" = "drop Q-022 from $H:1" ] || { echo "$output"; return 1; }
    # An edit of G's other lines (the range line moved, not changed) does not extend the range to Q-022 (row 24 dates the line,
    # not the file); Q-021 meets the single line's rule for an older file changed since.
    git rm -q "$H"; printf '%s\n' 'a note' 'Q-020..022: KEEP' 'Q-099: [2]' > "$G"; af_commit 2026-10-13 touch
    run --separate-stderr bash "$DC" --check-answer Q-021 Q-022
    [ "$output" = "skip Q-021: $G:2 is in a file added before the entry opened (2026-10-12) and changed since (2026-10-13), so it is not read
skip Q-022: $G:2, $R24" ] || { echo "$output"; return 1; }
    # The remedy the skip names: Q-022's own line. Rewriting the range line itself reaches it (a stated limit).
    printf 'Q-022: [1]\n' >> "$G"; af_commit 2026-10-13 own
    run --separate-stderr bash "$DC" --check-answer Q-022
    [ "$output" = "keep Q-022 from $G:4" ] || { echo "$output"; return 1; }
    printf '%s\n' 'a note' 'Q-020..022: keep' > "$G"; af_commit 2026-10-13 rewrite
    run --separate-stderr bash "$DC" --check-answer Q-022
    [ "$output" = "keep Q-022 from $G:2" ] || { echo "$output"; return 1; }
    # Another option than the range's: Q-022's own line, and Q-022 out of the range.
    printf '%s\n' 'Q-020..021: KEEP' 'Q-022: [2]' > "$G"; af_commit 2026-10-13 other
    run --separate-stderr bash "$DC" --check-answer Q-022
    [ "$output" = "drop Q-022 from $G:2" ] || { echo "$output"; return 1; }
    # A closing line that cites the range's line stands while a line of that file reads its option for the ID (row 20).
    for i in Q-463 Q-464 Q-465; do
        sed -i -e "/^### $i /,/^q?/s/Status:\*\* OPEN/Status:** ANSWERED/" -e "/^### $i /,/^q?/{/^\*\*Needs:/a $i: [1] (from $F:3)" -e '}' "$Q"
    done; af_commit 2026-10-13 close
    run --separate-stderr bash "$DC" --check-answer Q-463 Q-464 Q-465
    [ "$output" = "keep Q-463
keep Q-464
keep Q-465" ] || { echo "$output"; return 1; }
    # A note put under the range after the close refuses the range: row 20 names that line and why, not a deletion.
    W="but no line of that answers file on the default branch reads that option for"
    sed -i '4s/^$/thanks, merged/' "$F"; af_commit 2026-10-13 thanks
    run --separate-stderr bash "$DC" --check-answer Q-463
    [ "$output" = "skip Q-463: its entry in $Q records \"Q-463: [1] (from $F:3)\", $W Q-463 now ($F:3, a range line, is followed by a line of text (an exception would be written there))" ] || { echo "$output"; return 1; }
    sed -i '4s/.*//' "$F"; af_commit 2026-10-13 unthank
    # The range narrowed past Q-463, and Q-465's own line made another option; then the range made prose.
    sed -i -e 's/^Q-463\.\.469: \[1\]$/Q-464..469: [1]/' -e 's/^Q-470: \[1\]$/Q-465: [2]/' "$F"; af_commit 2026-10-14 narrow
    run --separate-stderr bash "$DC" --check-answer Q-463 Q-464 Q-465
    [ "$output" = "skip Q-463: its entry in $Q records \"Q-463: [1] (from $F:3)\", $W Q-463 now (deleted, changed, or the file gone)
keep Q-464
skip Q-465: $F:3 reads keep but $F:5 reads drop" ] || { echo "$output"; return 1; }
    sed -i -e 's/^Q-464\.\.469: \[1\]$/Q-464..469: hold these/' "$F"; af_commit 2026-10-14 prose
    run --separate-stderr bash "$DC" --check-answer Q-464 Q-466
    [ "$output" = "skip Q-464: its entry in $Q records \"Q-464: [1] (from $F:3)\", $W Q-464 now ($F:3, a range line, answers with something other than one plain option ([1], [2] or [3], nothing after it))
skip Q-466: $F:3, a range line, answers with something other than one plain option ([1], [2] or [3], nothing after it), so it is not read for Q-466" ] || { echo "$output"; return 1; }
    # Row 20 names a refused range only when the closing line cites it: Q-466's cites F:7, which is no line of Q-466's.
    sed -i -e "/^### Q-466 /,/^q?/s/Status:\*\* OPEN/Status:** ANSWERED/" -e "/^### Q-466 /,/^q?/{/^\*\*Needs:/a Q-466: [1] (from $F:7)" -e '}' "$Q"; af_commit 2026-10-14 close466
    run --separate-stderr bash "$DC" --check-answer Q-466
    [ "$output" = "skip Q-466: its entry in $Q records \"Q-466: [1] (from $F:7)\", $W Q-466 now (deleted, changed, or the file gone)" ] || { echo "$output"; return 1; }
}

@test "--check-answer refuses a range line it cannot take, naming the line: no plain option, text under it, backwards, over 20 entries; and names a line that only looks like a range (brief 2026-12-15-answers-file-range-line)" {
    af_entries Q-1 OPEN '' Q-2 OPEN '' Q-3 OPEN '' Q-4 OPEN '' Q-5 OPEN '' Q-6 OPEN '' Q-8 ANSWERED 'Q-8: [1]' Q-9 OPEN '' Q-10 OPEN '' Q-29 OPEN '' Q-30 OPEN '' Q-50 OPEN '' Q-18446744073709551617 OPEN ''
    printf '### Q-51 · x\n**Needs:** you: judgment · **Status:** OPEN\n\nq?\n\n' >> docs/working/questions.md
    F=docs/human-author/answers-10-12-26.txt; N=docs/human-author/answers-near.txt
    # Prose, a [4], a bare line (its next line is no answer), text after the option, a backwards range, 21 entries; 20 are read.
    printf '%s\n' 'Q-1..1: merge them' 'Q-2..2: [4] another way' 'Q-3..3:' '[1]' 'Q-4..4: [1] but not Q-4' 'Q-6..5: [1]' 'Q-30..50: [1]' 'Q-10..29: [3]' 'Q-8..8: hold it' > "$F"
    af_commit 2026-10-12 answers
    A="a range line, answers with something other than one plain option ([1], [2] or [3], nothing after it), so it is not read for"
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4 Q-5 Q-6 Q-8 Q-9 Q-10 Q-29 Q-30 Q-50
    [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }
    [ "$output" = "skip Q-1: $F:1, $A Q-1
skip Q-2: $F:2, $A Q-2
skip Q-3: $F:3, $A Q-3
skip Q-4: $F:5, $A Q-4
skip Q-5: $F:6, a range line, ends below its start, so it is not read for Q-5
skip Q-6: $F:6, a range line, ends below its start, so it is not read for Q-6
keep Q-8
open Q-9
done Q-10 from $F:8
done Q-29 from $F:8
skip Q-30: $F:7, a range line, spans more than 20 entries, so it is not read for Q-30
skip Q-50: $F:7, a range line, spans more than 20 entries, so it is not read for Q-50" ] || { echo "$output"; return 1; }
    # A line that only looks like a range names no entry: each open entry with no other answer names it, whatever it meant.
    L="looks like a range line but is not one the reader takes (Q-A..B: [N], two dots, at most 6 digits per number), so nothing is read from it, and"
    for l in 'Q-7...9: [1]' 'Q-7-9: [1]' 'Q-7..: [1]' $'Q-7\342\200\223Q-9: [1]' $'Q-7 \342\200\224 9: [1]' 'Q-7..9 [1]' 'Q-7..9, Q-11..12: [1]' 'Q-7..1000000: [1]' 'Q-0000007..9: [1]' '- Q-7 .. 9: [1]' 'Q-7..Q9: [1]' \
        'Q-7..q-9: [1]' $'Q-7\342\200\2469: [1]' $'Q-7\342\200\2209: [1]'; do
        printf '%s\n' 'a note' "$l" > "$N"; af_commit 2026-10-12 near
        run --separate-stderr bash "$DC" --check-answer Q-9
        [ "$output" = "skip Q-9: $N:2 $L no line of Q-9's own (Q-9: [N]) is read" ] || { echo "$l"; echo "$output"; return 1; }
    done
    # An entry only a range answers names it too; a refused range's entry and an answered one are as they were; an undated open entry stays open.
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-8 Q-10 Q-51
    [ "$output" = "skip Q-1: $F:1, $A Q-1
keep Q-8
skip Q-10: $N:2 $L no line of Q-10's own (Q-10: [N]) is read
open Q-51" ] || { echo "$output"; return 1; }
    # Not a range's look: an ID in prose, a dash before words, a fenced, mid-line or code-span copy.
    for l in 'Q-7 is fine' 'Q-7 - hold on' 'Q-7. Done' 'see Q-7...9: [1]' $'```\nQ-7...9: [1]\n```' '`Q-7...9: [1]`'; do
        printf '%s\n' "$l" > "$N"; af_commit 2026-10-12 prose
        run --separate-stderr bash "$DC" --check-answer Q-9
        [ "$output" = "open Q-9" ] || { echo "$l"; echo "$output"; return 1; }
    done
    # Such a line in a file added before the entry opened and unchanged since is passed over, as that file's lines are.
    git rm -q "$N"; printf 'Q-7...9: [1]\n' > docs/human-author/answers-old.txt; af_commit 2026-10-11 old
    run --separate-stderr bash "$DC" --check-answer Q-9
    [ "$output" = "open Q-9" ] || { echo "$output"; return 1; }
    # Text on the next line that is not blank is where an exception would be written: the range is not read. An answer line there
    # leaves it read (Q-10). A refused range names its reason beside an answered entry's own line too (Q-8); an undated entry in a
    # span is row 12's (Q-51); an ID too long for any span is in none, one that wraps to 1 in shell arithmetic too ($F:1 spans Q-1).
    G=docs/human-author/answers-note.txt
    printf '%s\n' 'Q-9..9: [1]' '' 'except Q-9, hold that one' 'Q-10..10: [3]' 'Q-8: [1]' 'Q-51..51: [1]' > "$G"; af_commit 2026-10-12 note
    run --separate-stderr bash "$DC" --check-answer Q-9 Q-10 Q-8 Q-51 Q-18446744073709551617
    [ "$output" = "skip Q-9: $G:1, a range line, is followed by a line of text (an exception would be written there), so it is not read for Q-9
done Q-10 from $F:8
skip Q-8: $F:9 reads unrecognized (a range line that answers with something other than one plain option ([1], [2] or [3], nothing after it)) but $G:5 reads keep
skip Q-51: its entry in docs/working/questions.md has no Opened: date (YYYY-MM-DD), so $G:6 is not read as its answer
open Q-18446744073709551617" ] || { echo "$output"; return 1; }
    # A mistyped correction of a range's entry is not hidden by the range: the entry names it until it has a line of its own.
    printf '%s\n' 'Q-9..9: [1]' 'Q-9.: [2]' > "$G"; af_commit 2026-10-12 correction
    run --separate-stderr bash "$DC" --check-answer Q-9
    [ "$output" = "skip Q-9: $G:2 $L no line of Q-9's own (Q-9: [N]) is read" ] || { echo "$output"; return 1; }
    printf 'Q-9: [1]\n' >> "$G"; af_commit 2026-10-12 own
    run --separate-stderr bash "$DC" --check-answer Q-9
    [ "$output" = "keep Q-9 from $G:1" ] || { echo "$output"; return 1; }
    # A range line git blame cannot date is refused for an open entry, saying so (a git whose blame fails).
    B="$BATS_TEST_TMPDIR/blamefails"; mkdir -p "$B"
    printf '#!/bin/sh\n[ "$1" = blame ] && exit 128\nexec %s "$@"\n' "$(command -v git)" > "$B/git"; chmod +x "$B/git"
    printf 'Q-9..9: [1]\n' > "$G"; af_commit 2026-10-12 undated
    PATH="$B:$PATH" run --separate-stderr bash "$DC" --check-answer Q-9
    [ "$output" = "skip Q-9: $G:1, a range line, has no commit git blame can name as its last change, so it is not read for Q-9" ] || { echo "$output"; return 1; }
}

@test "--check-answer: a refused range line with another option than the recorded one is a skip, whatever refused it; with the same option, none, or no reach it counts as prose (brief 2026-12-22-refused-range-line-conflict)" {
    F=docs/human-author/answers-10-13-26.txt; Q=docs/working/questions.md
    af_entries Q-1 ANSWERED 'Q-1: [1]' Q-2 ANSWERED 'Q-2: [2]' Q-3 ANSWERED 'Q-3: seen' Q-4 OPEN '' Q-30 ANSWERED 'Q-30: [1]'
    N="is followed by a line of text (an exception would be written there)"
    P="answers with something other than one plain option ([1], [2] or [3], nothing after it)"
    was() { echo "skip $1: its entry in $Q reads $2 but $F:$3 has $4 (a range line that $5)"; }
    ca() { run --separate-stderr bash "$DC" --check-answer "$@"; [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }; }
    is() { [ "$output" = "$1" ] || { printf 'want: %s\ngot:  %s\n' "$1" "$output"; return 1; }; }
    put() { printf '%s\n' "$@" > "$F"; af_commit 2026-10-13 answers; }
    # Each refusal, each naming the entry, the line, both options and the reason. Q-2 holds [2] and Q-3 no option: neither conflicts.
    # Q-4 is open: today's skip (row 23).
    put 'Q-1..4: [2]' 'Thanks, all look wrong.'
    ca Q-1 Q-2 Q-3 Q-4; is "$(was Q-1 keep 1 drop "$N")
drop Q-2
unrecognized Q-3
skip Q-4: $F:1, a range line, $N, so it is not read for Q-4"
    put '' 'Q-1..2: [2], but not the last one'; ca Q-1 Q-2; is "$(was Q-1 keep 2 drop "$P")
drop Q-2"
    put 'Q-1..2: Done - it shipped'; ca Q-1 Q-2; is "$(was Q-1 keep 1 "done" "$P")
$(was Q-2 drop 1 "done" "$P")"
    put 'Q-2..Q-1: [2]'; ca Q-1 Q-2; is "$(was Q-1 keep 1 drop "ends below its start")
drop Q-2"
    put 'Q-1..30: [2]'; ca Q-1 Q-2 Q-30; is "$(was Q-1 keep 1 drop "spans more than 20 entries")
drop Q-2
$(was Q-30 keep 1 drop "spans more than 20 entries")"
    # No option at the start of its text, the entry's own option, or a span that misses it: the recorded answer stands.
    for l in 'Q-1..2: hold these' 'Q-1..2: [4] another way' 'Q-1..2: no, [2]' $'Q-1..2:\n[2]' $'Q-1..1: [1]\nthanks' 'Q-1..1: keep, thanks' 'Q-1..40: [1]' 'Q-1..0: [1]' $'Q-2..4: [3]\nshipped'; do
        put "$l"; ca Q-1; is "keep Q-1" || { echo "$l"; return 1; }
    done
    # The conflict comes before row 17 on its own line, whichever line the walk meets first.
    put 'Q-1: [1]' 'Q-1..2: [2] or so'; ca Q-1; is "$(was Q-1 keep 2 drop "$P")"
    put 'Q-1..2: [2] or so' 'Q-1: [1]'; ca Q-1; is "$(was Q-1 keep 1 drop "$P")"
    # A file added and last changed before the entry opened is passed over.
    rm -- "$F"; printf 'Q-1..2: [2] or so\n' > docs/human-author/answers-old.txt; af_commit 2026-10-11 old; ca Q-1; is "keep Q-1"
    rm -- docs/human-author/answers-old.txt
    # No reach: Q-5 came to main, answered, after the line was last changed, so the line is no answer to it; once the line changes, it is.
    put 'Q-1..5: [2]' 'a note'
    printf '### Q-5 · x\n**Needs:** you: judgment · **Opened:** 2026-10-13 · **Status:** ANSWERED\n\nq?\n\nQ-5: [1]\n' >> "$Q"; af_commit 2026-10-13 later
    ca Q-1 Q-5; is "$(was Q-1 keep 1 drop "$N")
keep Q-5"
    put 'Q-1..5: DROP' 'a note'; ca Q-5; is "$(was Q-5 keep 1 drop "$N")"
    # No date for the line (a git whose blame fails): it is not known to miss the entry, so it refuses, saying so; the same option stands.
    B="$BATS_TEST_TMPDIR/blamefails"; mkdir -p "$B"
    printf '#!/bin/sh\n[ "$1" = blame ] && exit 128\nexec %s "$@"\n' "$(command -v git)" > "$B/git"; chmod +x "$B/git"
    U="has no commit git blame can name as its last change"
    PATH="$B:$PATH" ca Q-5; is "$(was Q-5 keep 1 drop "$N, and $U")"
    put 'Q-1..5: [2]'; PATH="$B:$PATH" ca Q-1 Q-2; is "$(was Q-1 keep 1 drop "$U")
drop Q-2"
    # A questions file that cannot be read at the commit that last changed the line (a fence left open, repaired since; a heading
    # there twice; a symlink, or a directory above it that is one): the line is not known to miss the entry,
    # so it refuses, saying so, a plain range too. An open entry is told the same.
    cp "$Q" "$BATS_TEST_TMPDIR/good"
    for l in 'Q-1..2: [2] or so' 'Q-1..2: [2]'; do
        for bad in '```' '### Q-1 · again' symlink dirlink; do
            case "$bad" in
                symlink) ln -sfn elsewhere.md "$Q" ;;
                dirlink) mv docs/working docs/elsewhere; ln -s elsewhere docs/working ;;
                *) printf '%s\n' "$bad" >> "$Q" ;;
            esac
            put "$l"; K="$(git rev-parse --short=12 HEAD)"
            [[ "$bad" != dirlink ]] || { rm -- docs/working; mv docs/elsewhere docs/working; }
            rm -- "$Q"; cp "$BATS_TEST_TMPDIR/good" "$Q"; af_commit 2026-10-13 repair
            ca Q-1
            if [[ "$l" == *so ]]; then is "$(was Q-1 keep 1 drop "$P, and at its last change (commit $K) a questions file cannot be read, so it may be for Q-1")"
            else is "skip Q-1: its entry in $Q reads keep but $F:1 has drop (a range line last changed at commit $K, where a questions file cannot be read, so it may be for Q-1)"; fi || { echo "$l after $bad"; return 1; }
            rm -- "$F"; af_commit 2026-10-13 gone
        done
    done
    # There a plain range backs nothing: an entry closed from it is still row 20's skip, and an entry answered in prose stays so.
    sed "s|^Q-1: \[1\]\$|Q-1: [1] (from $F:1)|" "$BATS_TEST_TMPDIR/good" > "$BATS_TEST_TMPDIR/cited"
    { cat "$BATS_TEST_TMPDIR/cited"; echo '```'; } > "$Q"; put 'Q-1..4: [1]'; K="$(git rev-parse --short=12 HEAD)"; cp "$BATS_TEST_TMPDIR/cited" "$Q"; af_commit 2026-10-13 repair
    ca Q-1; [[ "$output" == "skip Q-1: its entry in $Q records "* ]] || { echo "$output"; return 1; }
    ca Q-3 Q-4; is "unrecognized Q-3
skip Q-4: $F:1, a range line, reaches Q-4, but a questions file cannot be read at the commit that last changed that line ($K), so it is not read for Q-4 (a line of its own, Q-4: [N], answers it)"
    rm -- "$F"; cp "$BATS_TEST_TMPDIR/good" "$Q"; af_commit 2026-10-13 gone
    # An entry closed from an answers file: another option on the refused line is this skip (it names both options), also when the
    # closing line cites that very line; the same option, refused, is still row 20's skip.
    sed -i "s|^Q-1: \[1\]\$|Q-1: [1] (from $F:1)|" "$Q"
    put 'Q-1..2: [1]'; ca Q-1; is "keep Q-1"
    put 'Q-1..2: [2]' 'on reflection'; ca Q-1; is "$(was Q-1 keep 1 drop "$N")"
    put 'Q-1..2: [1]' '' 'Q-1..2: [2] on reflection'; ca Q-1; is "$(was Q-1 keep 3 drop "$P")"
    put 'Q-1..2: [1]' 'on reflection'; ca Q-1
    is "skip Q-1: its entry in $Q records \"Q-1: [1] (from $F:1)\", but no line of that answers file on the default branch reads that option for Q-1 now ($F:1, a range line, $N)"
}

@test "check_answer's contract table names only tests that exist: each row's labels have a legend line, each legend prefix starts exactly one @test title (brief 2026-12-03-check-answer-contract-table)" {
    # The comment from "# check_answer ID:" to the function: rows "#  N | when | prints | tA tB", legend "#   tN  FILE.bats  PREFIX".
    c="$(awk '/^# check_answer ID: /{ on = 1 } /^check_answer\(\) \{/{ on = 0 } on' "$REPO_ROOT/scripts/lib/dev-cycle-read.sh")"
    rows="$(printf '%s\n' "$c" | grep -E '^# +[0-9]+ \| ')" || { echo "no table rows"; return 1; }
    legend="$(printf '%s\n' "$c" | grep -E '^#   t[0-9]+  [a-z-]+\.bats  ')" || { echo "no legend"; return 1; }
    [ "$(printf '%s\n' "$rows" | wc -l)" -ge 15 ] || { echo "$rows"; return 1; }
    while IFS= read -r l; do
        [[ "$l" =~ ^\#\ \ \ (t[0-9]+)\ \ ([a-z-]+\.bats)\ \ (.+)$ ]] || { echo "bad legend line: $l"; return 1; }
        t="${BASH_REMATCH[1]}"; f="${BASH_REMATCH[2]}"; p="${BASH_REMATCH[3]}"
        n="$(grep -cF -- "@test \"$p" "$REPO_ROOT/test/scripts/$f")" || :
        [ "$n" = 1 ] || { echo "$t: $n tests in $f start with: $p"; return 1; }
    done <<<"$legend"
    [ -z "$(printf '%s\n' "$legend" | awk '{ print $2 }' | sort | uniq -d)" ] || { echo "a legend label appears twice"; return 1; }
    for t in $(printf '%s\n' "$rows" | awk -F'|' '{ print $NF }'); do
        [[ "$t" =~ ^t[0-9]+$ || "$t" == none ]] || { echo "row label $t is not tN or none"; return 1; }
        [[ "$t" == none ]] || printf '%s\n' "$legend" | grep -qE "^#   $t  " || { echo "row label $t has no legend line"; return 1; }
    done
}

@test "a fence refusal in a questions file outranks a duplicate heading there, and a duplicate in questions.md outranks the archive's fence refusal (check_answer's table rows 5 and 8, file by file; brief 2026-12-03-check-answer-contract-table)" {
    mkdir -p docs/working
    q() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n\n' "$1"; }
    { echo '# Questions'; echo; q Q-1; q Q-1; printf 'x <!-- open\n'; } > docs/working/questions.md
    git add -A && git commit -qm dup-and-comment
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 13 of docs/working/questions.md opens an HTML comment"* ]] || { echo "$output"; return 1; }
    { echo '# Questions'; echo; q Q-1; q Q-1; } > docs/working/questions.md
    { echo '# Archive'; echo; q Q-1; printf 'x <!-- open\n'; } > docs/working/questions-archive.md
    git add -A && git commit -qm dup-then-archive-comment
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: more than one entry with this heading in docs/working/questions.md" ] || { echo "$output"; return 1; }
    { echo '# Questions'; echo; q Q-1; } > docs/working/questions.md
    git add -A && git commit -qm hit-then-archive-comment
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 8 of docs/working/questions-archive.md opens an HTML comment"* ]] || { echo "$output"; return 1; }
}

@test "isanswers PATH MODE: an answers file is an answers-NAME path of mode 100644 only; without MODE the path rule alone (brief 2026-12-03-check-answer-contract-table)" {
    run bash -c 'source "$1/scripts/lib/dev-cycle-read.sh"
        for a in "docs/human-author/answers-a.txt" "docs/human-author/answers-a.txt 100644" "docs/human-author/answers-a.txt 100755" \
                 "docs/human-author/answers-a.txt 120000" "docs/human-author/answers-a.txt 040000" "docs/human-author/answers-a.txt -" \
                 "docs/human-author/answers-d/a.txt 100644" "docs/human-author/notes.txt 100644"; do
            read -r p m <<<"$a"; [[ "$m" == - ]] && m=""
            if [[ "$a" == *" "* ]]; then isanswers "$p" "$m" && echo "yes $a" || echo "no $a"; else isanswers "$p" && echo "yes $a" || echo "no $a"; fi
        done' _ "$REPO_ROOT"
    [ "$output" = "yes docs/human-author/answers-a.txt
yes docs/human-author/answers-a.txt 100644
no docs/human-author/answers-a.txt 100755
no docs/human-author/answers-a.txt 120000
no docs/human-author/answers-a.txt 040000
no docs/human-author/answers-a.txt -
no docs/human-author/answers-d/a.txt 100644
no docs/human-author/notes.txt 100644" ] || { echo "$output"; return 1; }
}

@test "--check-brief reads the status line from the default branch only" {
    mkdir -p docs/working/briefs
    printf '# Brief\nStatus: open\n\n- set this brief to Status: done in the merge\n' > docs/working/briefs/2026-01-01-a.md
    printf '# Brief\nStatus: done\n' > docs/working/briefs/2026-01-02-b.md
    printf '# Brief\nStatus: closed\n' > docs/working/briefs/2026-01-03-c.md
    git add -A && git commit -qm briefs
    c=$(git rev-parse HEAD)
    printf '# Brief\nStatus: done\n' > docs/working/briefs/2026-01-01-a.md   # working tree only: not read
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-a.md docs/working/briefs/2026-01-02-b.md \
        docs/working/briefs/2026-01-03-c.md docs/working/briefs/2026-01-04-new.md docs/roadmap.md
    [ "$status" -eq 0 ]
    for want in "ok docs/working/briefs/2026-01-01-a.md open $c" "ok docs/working/briefs/2026-01-02-b.md done $c" \
                "skip docs/working/briefs/2026-01-03-c.md: its first Status: line is not exactly" "ok docs/working/briefs/2026-01-04-new.md new" \
                "skip docs/roadmap.md: not a build brief"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-branch counts the branch's own commits; --check-fix refuses instruction files" {
    git checkout -q -b feat/w && git commit -q --allow-empty -m one && git commit -q --allow-empty -m two
    git checkout -q main && git branch feat/idle
    mkdir -p docs/sub docs/.agents/skills/x docs/guides
    for f in docs/GEMINI.md docs/sub/agents.md docs/sub/AGENTS.override.md docs/sub/gemini.local.md \
             docs/.agents/skills/x/SKILL.md docs/dev-cycle.md docs/guides/g.md; do echo x > "$f"; done
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-branch feat/w feat/idle
    [[ "$output" == *"ok feat/w $(git rev-parse feat/w) 2 $(git log -1 --format=%cs feat/w)"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"ok feat/idle $(git rev-parse feat/idle) 0 "* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-fix docs/GEMINI.md docs/sub/agents.md docs/sub/AGENTS.override.md \
        docs/sub/gemini.local.md docs/.agents/skills/x/SKILL.md docs/dev-cycle.md docs/guides/g.md
    [ "$(grep -c '^ok ' <<<"$output")" -eq 1 ] && [[ "$output" == *"ok docs/guides/g.md"* ]] || { echo "$output"; return 1; }
}

@test "the ANSWERED gate reads only the header line; a fenced Status line in a brief is not its status" {
    local f=$'\x60\x60\x60'  # a ``` fence line
    mkdir -p docs/working/briefs
    {
        echo '# Questions'; echo
        printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** OPEN\n\n'
        printf '(Q-0 was **Status:** ANSWERED earlier.)\n\n- Q-1: [2]\n\n'
        printf '### Q-2 · keep-or-drop-x-2\n**Needs:** you: judgment · **Status:** ANSWERED\n\n'
        printf '%s\n# a comment, not a heading\n%s\n**Answer:** [2]\n\n' "$f" "$f"
    } > docs/working/questions.md
    printf '# Brief\n\n%s\nStatus: done\n%s\nStatus: open\n' "$f" "$f" > docs/working/briefs/2026-01-01-a.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2
    # Inside a fence only a "### Q-NNN " heading ends the entry, so a shell
    # comment in a pasted block does not cut it short.
    [[ "$output" == *"open Q-1"* && "$output" == *"drop Q-2"* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-a.md
    [[ "$output" == "ok docs/working/briefs/2026-01-01-a.md open "* ]] || { echo "$output"; return 1; }
}

@test "--check-brief, --check-branch and --check-answer need a default branch found by name; the others do not" {
    echo r > README.md && git add README.md && git commit -qm readme
    git checkout -q -b trunk && git branch -q -D main
    for m in --check-branch --check-brief --check-answer; do
        run --separate-stderr bash "$DC" "$m" feat/x
        [ "$status" -eq 1 ]
        # shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr
        [[ "$stderr" == *"needs a default branch"* ]] || { echo "$stderr"; return 1; }
    done
    run --separate-stderr bash "$DC" --check-path README.md
    [ "$status" -eq 0 ] && [[ "$output" == "ok README.md" ]] || { echo "$output"; return 1; }
}

@test "a closed fence hides its lines; fences close only with their own kind; the gate is anchored" {
    mkdir -p docs/working
    local f=$'\x60\x60\x60'  # a ``` fence line
    {
        echo '# Questions'; echo
        printf '### Q-3 · keep-or-drop-x-3\n**Needs:** you: judgment · **Status:** ANSWERED\n\n~~~\n%s\n**Answer:** [2]\n~~~\n**Answer:** [1]\n\n' "$f"
        printf '### Q-4 · keep-or-drop-x-4\n**Needs:** you: judgment · **Status:** OPEN (was **Status:** ANSWERED)\n\n**Answer:** [2]\n\n'
        printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\nfenced, then closed\n%s\n\n' "$f" "$f"
        printf '### Q-2 · other\n**Needs:** you: judgment · **Status:** OPEN\n\n%s\n**Answer:** [2] drop\n%s\n\n' "$f" "$f"
    } > docs/working/questions.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4
    for want in "unrecognized Q-1" "open Q-2" "keep Q-3" "open Q-4"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-brief reads a large brief whole and names the commit that set its status" {
    mkdir -p docs/working/briefs
    b=docs/working/briefs/2026-01-01-big.md
    { printf '# Brief\nStatus: open\n'; head -c 200000 /dev/zero | tr '\0' 'x'; echo; } > "$b"
    git add -A && git commit -qm brief
    sed -i 's/^Status: open$/Status: done/' "$b" && git commit -qam "status done" && c=$(git rev-parse HEAD)
    printf 'Asked: Q-1\n' >> "$b" && git commit -qam asked
    run --separate-stderr bash "$DC" --check-brief "$b"
    [ "$status" -eq 0 ]
    [[ "$output" == "ok $b done $c" ]] || { echo "$output"; return 1; }
}

@test "a question heading inside a fence refuses the whole file, never answers" {
    mkdir -p docs/working
    local f=$'\x60\x60\x60'  # a ``` fence line
    {
        echo '# Questions'; echo
        printf '### Q-10 · notes\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n\nOriginal:\n%s\n' "$f"
        printf '### Q-11 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [2]\n%s\n\n' "$f"
        printf '### Q-11 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** OPEN\n\nkeep or drop?\n\n'
    } > docs/working/questions.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-11 Q-10
    [[ "$output" == *"skip Q-11: line 10 of docs/working/questions.md is a question heading inside a code fence"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"skip Q-10: line 10 of"* ]] || { echo "$output"; return 1; }   # the whole file is refused
}

@test "plain column-0 fences: longer fences and info strings; the status field is read whole" {
    mkdir -p docs/working/briefs
    local f3=$'\x60\x60\x60' f4=$'\x60\x60\x60\x60'
    {
        echo '# Questions'; echo
        printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\n%s\nQ-1: [1]\n%s\n%s\nQ-1: [2]\n\n' "$f4" "$f3" "$f3" "$f4"
        printf '### Q-2 · keep-or-drop-x-2\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\n%sbash\n**Answer:** [2]\n%s\n**Answer:** [1]\n\n' "$f3" "$f3" "$f3"
        printf '### Q-4 · keep-or-drop-x-4\n**Needs:** you: judgment · **Status:** OPEN · was set by **Status:** ANSWERED\n\n**Answer:** [2]\n\n'
    } > docs/working/questions.md
    printf '# Brief\n%s\n%s\nStatus: done\n%s\n%s\nStatus: open\n' "$f4" "$f3" "$f3" "$f4" > docs/working/briefs/2026-01-01-n.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3 Q-4
    for want in "drop Q-1" "keep Q-2" "open Q-4"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-n.md
    [[ "$output" == "ok docs/working/briefs/2026-01-01-n.md open "* ]] || { echo "$output"; return 1; }
}

@test "--check-brief names the merge that brought a status change in, and reads closed/ briefs" {
    mkdir -p docs/working/briefs/closed
    b=docs/working/briefs/2026-01-01-m.md
    printf '# Brief\nStatus: open\n\ngoal\nmotive\ncriteria\nbranch\n\n' > "$b" && git add -A && git commit -qm brief
    git checkout -q -b feat/m && sed -i 's/^Status: open$/Status: done/' "$b" && git commit -qam "status done"
    git checkout -q main && printf 'Asked: Q-1\n' >> "$b" && git commit -qam asked
    git merge -q --no-ff -m "merge feat/m" feat/m && m=$(git rev-parse HEAD)
    run --separate-stderr bash "$DC" --check-brief "$b"
    [[ "$output" == "ok $b done $m" ]] || { echo "$output"; return 1; }
    git mv "$b" docs/working/briefs/closed/ && git commit -qm close
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/closed/2026-01-01-m.md "$b"
    [[ "$output" == *"ok docs/working/briefs/closed/2026-01-01-m.md done "* && "$output" == *"ok $b new"* ]] || { echo "$output"; return 1; }
}

@test "header status fields, a second answer line, a list-item fence refusing a brief, a section after an open fence" {
    mkdir -p docs/working/briefs
    local f=$'\x60\x60\x60'  # a ``` fence line
    {
        echo '# Questions'; echo
        printf '### Q-1 · notes\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n\n%sbash\nls\n%s\n\n' "$f" "$f"
        printf '### Q-20 · keep-or-drop-x-3\n**Needs:** you: judgment · **Status:** ANSWERED · **Note:** x\n\n**Answer:** maybe later\n**Answer:** [1]\n\n'
        printf '### Q-22 · keep-or-drop-x-4\n**Needs:** you: judgment · **Status:** ANSWERED (by user)\n\n**Answer:** [2]\n\n'
        printf '### Q-23 · keep-or-drop-x-5\n**Needs:** (was **Status:** ANSWERED) · **Status:** OPEN\n\n**Answer:** [2]\n\n'
    } > docs/working/questions.md
    printf '# Brief\n- %s\n  Status: done\n  %s\nStatus: open\n' "$f" "$f" > docs/working/briefs/2026-01-01-l.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-18 Q-15 Q-20 Q-22 Q-23
    for want in "skip Q-18: no such entry" "unrecognized Q-20" \
                "open Q-22" "open Q-23"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-l.md
    [[ "$output" == "skip docs/working/briefs/2026-01-01-l.md: line 2 is a fence-like line that is not a plain column-0 fence"* ]] || { echo "$output"; return 1; }
    # A fence left open before a later section: the whole file is a skip.
    printf '### Q-21 · keep-or-drop-x-6\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\nopen\n\n## Archive\n\n**Answer:** [2]\n' "$f" >> docs/working/questions.md
    git commit -qam q21
    run --separate-stderr bash "$DC" --check-answer Q-21 Q-15
    [[ "$output" == *"skip Q-21: the code fence opened at line "* \
       && "$output" == *"skip Q-15: the code fence opened at line "* ]] || { echo "$output"; return 1; }
}

@test "an indented or list-marker fence line anywhere refuses the whole file, naming the line" {
    mkdir -p docs/working/briefs
    local f=$'\x60\x60\x60'  # a ``` fence line
    {
        echo '# Questions'; echo
        printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\n    %s\n**Answer:** [2]\n%s\n**Answer:** [1]\n\n' "$f" "$f" "$f"
        printf '### Q-2 · keep-or-drop-x-2\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\n- %s\n**Answer:** [2]\n%s\n**Answer:** [1]\n\n' "$f" "$f" "$f"
        printf '### Q-3 · keep-or-drop-x-3\n**Needs:** you: judgment · **Status:** ANSWERED\n\n    %s\n**Answer:** [1]\n\n' "$f"
    } > docs/working/questions.md
    printf '# Brief\n%s\n    %s\nStatus: done\n%s\nStatus: open\n' "$f" "$f" "$f" > docs/working/briefs/2026-01-01-i.md
    printf '# Brief\n%s\n1. %s\nStatus: done\n%s\nStatus: open\n' "$f" "$f" "$f" > docs/working/briefs/2026-01-02-l.md
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2 Q-3
    for want in "skip Q-1: line 7 of docs/working/questions.md is a fence-like line" "skip Q-3: line 7"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-i.md docs/working/briefs/2026-01-02-l.md
    [[ "$output" == *"skip docs/working/briefs/2026-01-01-i.md: line 3 is a fence-like line"* && "$output" == *"skip docs/working/briefs/2026-01-02-l.md: line 3 is a fence-like line"* ]] || { echo "$output"; return 1; }
}

@test "open comments, stray CRs and a BOM refuse the file; HTML lines, one-line comments, code spans and link-reference-like lines are read as text (brief 2026-11-02-relax-grammar-and-loop-prompt G22)" {
    mkdir -p docs/working/briefs
    local f=$'\x60\x60\x60'  # a ``` fence line
    q() { printf '### %s · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n%s\n\n' "$1" "$2"; }
    { echo '# Questions'; echo '<!-- index:start -->'; echo '<!-- index:end -->'; echo; q Q-1 '**Answer:** [1]'; } > docs/working/questions.md
    git add -A && git commit -qm ok
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "keep Q-1" ]] || { echo "$output"; return 1; }
    # An HTML block is text: the answer inside <details> is read.
    { echo '# Questions'; echo; printf '<details>\n<summary>more</summary>\n\n'; q Q-1 'Q-1: [1]'; printf '</details>\n'; } > docs/working/questions.md
    git commit -qam details
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "keep Q-1" ]] || { echo "$output"; return 1; }
    # Kept (H2): a comment left open on its line, which could hold a key line.
    { echo '# Questions'; echo; printf '<!--\n%s\n-->\n' "$f"; q Q-1 'Q-1: [1]'; } > docs/working/questions.md
    git commit -qam comment
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 3 of docs/working/questions.md opens an HTML comment"* ]] || { echo "$output"; return 1; }
    { echo '# Questions'; printf 'x\r%s\n' "$f"; q Q-1 'Q-1: [1]'; printf '%s\n' "$f"; } > docs/working/questions.md
    git commit -qam cr
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 2 of docs/working/questions.md holds a carriage return"* ]] || { echo "$output"; return 1; }
    { printf '\357\273\277%s\n' "$f"; q Q-1 'Q-1: [1]'; printf '%s\n' "$f"; } > docs/working/questions.md
    git commit -qam bom
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 1 of docs/working/questions.md starts with a byte-order mark"* ]] || { echo "$output"; return 1; }
    # An inline comment left open refuses too; a < inside a code span mid-line (as the real files have) does not.
    local bt=$'\x60'
    { echo '# Questions'; echo; echo "Answer as ${bt}Q-0NN: <your answer>${bt}."; q Q-1 'Q-1: [1]'; } > docs/working/questions.md
    git commit -qam codespan
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "keep Q-1" ]] || { echo "$output"; return 1; }
    { echo '# Questions'; echo 'Note <!--'; q Q-1 'Q-1: [2]'; echo '-->'; } > docs/working/questions.md
    git commit -qam inline
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 2 of docs/working/questions.md opens an HTML comment"* ]] || { echo "$output"; return 1; }
    { echo '# Questions'; echo 'a <!-- x --> b <!--'; q Q-1 'Q-1: [2]'; echo '-->'; } > docs/working/questions.md
    git commit -qam second-comment
    run --separate-stderr bash "$DC" --check-answer Q-1
    [[ "$output" == "skip Q-1: line 2 of docs/working/questions.md opens an HTML comment"* ]] || { echo "$output"; return 1; }
    # Link-reference-like lines, bare or behind list and quote markers, are text.
    for shape in '[a\]b]: /u' '[a' '[a\]' "[x]: /u 'title" "- [x]: /u 'title" "> - - [1]: https://example.invalid" '<br>'; do
        { echo '# Questions'; echo "$shape"; q Q-1 'Q-1: [2]'; } > docs/working/questions.md
        git commit -qam "text shape"
        run --separate-stderr bash "$DC" --check-answer Q-1
        [[ "$output" == "drop Q-1" ]] || { echo "$shape: $output"; return 1; }
    done
    # A brief: an HTML block and a fenced Status line around it; the column-0 Status line outside the fence is read.
    printf '# Brief\n<div>\n%s\nStatus: done\n%s\n</div>\nStatus: open\n' "$f" "$f" > docs/working/briefs/2026-01-01-h.md
    printf '# Brief\n%s\nStatus: open\n' "$f" > docs/working/briefs/2026-01-02-u.md
    printf '# Brief\n\nStatus: open\n\nUse <name> for the NAME.\n  <details>\n[1]: https://example.invalid\n' > docs/working/briefs/2026-01-03-p.md
    git add -A && git commit -qm briefs
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-h.md docs/working/briefs/2026-01-02-u.md docs/working/briefs/2026-01-03-p.md
    [[ "$output" == *"ok docs/working/briefs/2026-01-01-h.md open "* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"skip docs/working/briefs/2026-01-02-u.md: the code fence opened at line 2 is never closed"* ]] || { echo "$output"; return 1; }
    [[ "$output" == *"ok docs/working/briefs/2026-01-03-p.md open "* ]] || { echo "$output"; return 1; }
}

@test "--check-fix refuses files an instruction file imports, and compares paths ignoring case" {
    mkdir -p docs/Working docs/guides
    printf 'Rules: see @docs/conventions.md and @README.md\n' > GEMINI.md
    for f in docs/conventions.md README.md docs/guides/g.md docs/Working/notes.md docs/Dev-Cycle.md docs/notes.md docs/Constraints.md docs/thoughts/t.md docs/Failure-Patterns.md; do
        [[ "$f" != */* ]] || mkdir -p "${f%/*}"; echo x > "$f"
    done
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-fix docs/conventions.md README.md docs/guides/g.md docs/Working/notes.md docs/Dev-Cycle.md docs/notes.md \
        docs/Constraints.md docs/thoughts/t.md docs/Failure-Patterns.md
    [ "$status" -eq 0 ]
    # docs/constraints.md is the user's (plan D2) and docs/failure-patterns.md a record the gate reads;
    # docs/thoughts/ stays a living doc the cycle may fix.
    for want in "skip docs/conventions.md: an instruction file names it" "skip README.md: an instruction file names it" \
                "ok docs/guides/g.md" "skip docs/Working/notes.md: in-cycle fixes edit only" "skip docs/Dev-Cycle.md: in-cycle fixes edit only" \
                "ok docs/notes.md" "skip docs/Constraints.md: in-cycle fixes edit only" "ok docs/thoughts/t.md" "skip docs/Failure-Patterns.md: in-cycle fixes edit only"; do
        [[ "$output" == *"$want"* ]] || { echo "missing: $want"; echo "$output"; return 1; }
    done
}

@test "--check-brief refuses a brief that is a symlink on the default branch; a bold-closed label answer is read" {
    mkdir -p docs/working/briefs
    ln -s 'Status: done' docs/working/briefs/2026-01-01-s.md
    { echo '# Questions'; echo; printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer (2026-10-02)**: **[2]**\n\n'
      printf '### Q-2 · keep-or-drop-x-2\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer (2026-10-02)**: **drop** because\n\n'; } > docs/working/questions.md
    git add -A && git commit -qm s
    rm docs/working/briefs/2026-01-01-s.md && printf 'Status: done\n' > docs/working/briefs/2026-01-01-s.md
    run --separate-stderr bash "$DC" --check-brief docs/working/briefs/2026-01-01-s.md
    [[ "$output" == "skip docs/working/briefs/2026-01-01-s.md: not a regular file on the default branch" ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-answer Q-1 Q-2
    [[ "$output" == *"drop Q-1"* && "$output" == *"drop Q-2"* ]] || { echo "$output"; return 1; }
}


@test "--check-fix words a failed import walk as one and refuses (U2a3b)" {
    mkdir -p docs && printf 'Rules: see @docs/conventions.md\n' > GEMINI.md && echo x > docs/notes.md
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-fix docs/notes.md
    [ "$output" = "ok docs/notes.md" ] || { echo "$output $stderr"; return 1; }
    # A corrupt index: git ls-files fails, so the walk has no start list.
    printf 'junk' > .git/index
    run --separate-stderr bash "$DC" --check-fix docs/notes.md
    [[ "$output" == "skip docs/notes.md: the instruction-file import walk failed"* ]] || { echo "$output $stderr"; return 1; }
    # A start file that is a symlink: the lib's TRUTH_WHERE says where (rows 630, 634; U3a3 final architecture 2).
    rm .git/index && git reset -q && ln -s GEMINI.md AGENTS.md && git add AGENTS.md && git commit -qm link
    run --separate-stderr bash "$DC" --check-fix docs/notes.md
    [ "$output" = "skip docs/notes.md: the instruction-file import walk failed, so an import of it cannot be ruled out: AGENTS.md is a symlink or lies below one, which the walk does not follow; file it instead" ] || { echo "$output $stderr"; return 1; }
}

@test "--check-fix refuses a doc imported through the repo's parent directory, as main did (FAILS at be94c871: L2 fact-check Claim 1 class 1)" {
    mkdir -p docs && printf 'See @../%s/docs/notes.md\n' "$(basename "$(pwd -P)")" > CLAUDE.md && echo x > docs/notes.md
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-fix docs/notes.md
    [[ "$output" == "skip docs/notes.md: an instruction file names it"* ]] || { echo "$output $stderr"; return 1; }
}

@test "--check-fix refuses every path when an instruction file is not valid UTF-8, rather than decoding it (brief 2026-11-03-import-walk-plain; G59)" {
    mkdir -p docs && printf 'See @docs/\xff.md\n' > CLAUDE.md && echo x > docs/c.md
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-fix docs/c.md
    [ "$output" = "skip docs/c.md: the instruction-file import walk failed, so an import of it cannot be ruled out: CLAUDE.md could not be read, is larger than 4 MiB or not valid UTF-8, or names ~/ while HOME is not an absolute path; file it instead" ] || { echo "$output $stderr"; return 1; }
}

@test "--check-fix reads an import token whole and stripped: underscores, emphasis, #fragments, link text; every @ starts a token, so an email-shaped one is read too" {
    mkdir -p docs
    { echo 'See @docs/my_notes.md and **@docs/bold.md** and _@docs/em_one.md_ and *@docs/star.md*.'
      echo 'Also @docs/frag.md#intro, [@docs/link.md](docs/link.md) and (@docs/paren.md).'
      echo 'Mail user@docs/email.md is no import for Claude Code, but the walk reads it.'; } > GEMINI.md
    for f in my_notes bold em_one star frag link paren email; do echo x > "docs/$f.md"; done
    git add -A && git commit -qm docs
    run --separate-stderr bash "$DC" --check-fix docs/my_notes.md docs/bold.md docs/em_one.md docs/star.md \
        docs/frag.md docs/link.md docs/paren.md docs/email.md
    [ "$status" -eq 0 ]
    for f in my_notes bold em_one star frag link paren email; do
        [[ "$output" == *"skip docs/$f.md: an instruction file names it"* ]] || { echo "missing skip: $f"; echo "$output"; return 1; }
    done
}

@test "--check-fix finds instruction files in any case among many unrelated tracked files" {
    mkdir -p docs sub
    for i in $(seq 1 300); do echo x > "docs/n$i.md"; done
    printf 'See @../docs/deep.md\n' > sub/Agents.Local.md
    echo x > docs/deep.md
    git add -A && git commit -qm many
    printf 'See @docs/ign.md\n' > CLAUDE.local.md && echo CLAUDE.local.md >> .git/info/exclude && echo x > docs/ign.md
    git add docs/ign.md && git commit -qm ign
    run --separate-stderr bash "$DC" --check-fix docs/deep.md docs/ign.md docs/n7.md
    [[ "$output" == *"skip docs/deep.md: an instruction file names it"* && "$output" == *"skip docs/ign.md: an instruction file names it"* \
       && "$output" == *"ok docs/n7.md"* ]] || { echo "$output"; return 1; }
}

@test "sourcing the reader lib defines its functions and calls neither git nor perl" {
    # Stub git and perl ahead of the real ones: sourcing must call neither. LC_ALL=C
    # keeps a host locale warning out of stderr.
    S="$BATS_TEST_TMPDIR/stubs"; mkdir -p "$S"
    for b in git perl; do printf '#!/bin/sh\necho "%s" >> "%s/called"\n' "$b" "$S" > "$S/$b"; chmod +x "$S/$b"; done
    cd "$BATS_TEST_TMPDIR"
    run --separate-stderr env LC_ALL=C PATH="$S:$PATH" bash -c 'set -euo pipefail; source "$1"
        for f in scrub scrub_reexec rawfile plaindir blocker inrepo dirok skipped pathform isbrief isweekly writable need_root \
                 oddwhy check_brief check_branch resolve_main main_by_name main_entry brief_fields lower imported_names check_answer \
                 isclosed entry_why isimported inrepo_here main_imports nul_list import_targets untracked_md lower_all import_home walk_file walk_core walk_why walk_has import_reset reader_settings readerform; do
            declare -F "$f" >/dev/null || echo "missing $f"
        done
        for v in FENCE_AWK ANSWER_AWK INSTRUCTION_FILE IMPORT_AWK UTF8_WELL_FORMED WALK_PUNCT; do [[ -n "${!v}" ]] || echo "no $v"; done
        for v in SKIPPED SKIP_AT MAIN MAIN_SHA MAIN_BY_NAME IMPORTED IMPORTED_DONE IMPORTED_MAIN IMPORTED_MAIN_DONE IMPORTED_WHY IMPORT_HOME IMPORT_MAX_BYTES READERS_LINE IMPORTED_MAIN_WHY BRIEF BRIEF_ODD; do declare -p "$v" >/dev/null 2>&1 || echo "unset $v"; done
        echo sourced' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 0 ] && [ "$output" = sourced ] && [ -z "$stderr" ] || { echo "$output"; echo "$stderr"; return 1; }
    [ ! -e "$S/called" ] || { cat "$S/called"; return 1; }
}

@test "a copy of dev-cycle.sh without its lib exits 1 and names the lib" {
    mkdir -p "$BATS_TEST_TMPDIR/bare"
    cp "$DC" "$BATS_TEST_TMPDIR/bare/dev-cycle.sh"
    run --separate-stderr bash "$BATS_TEST_TMPDIR/bare/dev-cycle.sh" --check-path README.md
    [ "$status" -eq 1 ] && [ -z "$output" ] || { echo "$output"; echo "$stderr"; return 1; }
    [[ "$stderr" == *"needs $BATS_TEST_TMPDIR/bare/lib/dev-cycle-read.sh"* ]] || { echo "$stderr"; return 1; }
}

@test "the lib's file checks stop, not pass, when ROOT_REAL is unset, not the current directory, or not the top level" {
    mkdir -p real && echo x > real/f.md && ln -s real linkdir && ln -s real/f.md link.md
    for check in "inrepo link.md" "dirok linkdir" "skipped link.md"; do
        run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; $2 $3; echo "passed: $2"' _ \
            "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" $check
        [ "$status" -eq 1 ] && [ -z "$output" ] || { echo "$check: $status $output"; return 1; }
        [[ "$stderr" == *"ROOT_REAL is not set"* ]] || { echo "$stderr"; return 1; }
    done
    # set -u: without the guards' ${ROOT_REAL:-} the comparison would abort, not close.
    run env LC_ALL=C bash -c 'set -u; source "$1"; rawfile real/f.md || echo closed; plaindir real || echo closed' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$output" = "closed
closed" ] || { echo "$output"; return 1; }
    # A root that is not the current directory stops the checks as well.
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"; cd real
        inrepo f.md; echo "passed"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"ROOT_REAL is not the current directory"* ]] \
        || { echo "$status $output $stderr"; return 1; }
    # So does a subdirectory named as the root: paths would resolve below it.
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; cd real; ROOT_REAL="$(pwd -P)"
        inrepo f.md; echo "passed"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"not a repository's top level"* ]] \
        || { echo "$status $output $stderr"; return 1; }
}

@test "resolve_main returns instead of exiting: the current branch when no main, 1 outside a repo" {
    git branch -m main trunk
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"
        resolve_main && echo "$MAIN ${MAIN_SHA:0:7} by-name=${MAIN_BY_NAME:-no}"
        cd "$2"; resolve_main || echo "none $?: [$MAIN] [$MAIN_SHA]"' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$BATS_TEST_TMPDIR"
    [ "$status" -eq 0 ] || { echo "$output"; echo "$stderr"; return 1; }
    [ "$output" = "trunk $(git rev-parse --short=7 HEAD) by-name=no
none 1: [] []" ] || { echo "$output"; return 1; }
}

@test "check_brief and check_branch skip, not answer, without a default branch found by name" {
    mkdir -p docs/working/briefs && printf 'Status: open\n' > docs/working/briefs/2026-10-02-a-b.md
    git add -A && git commit -qm brief && git branch -m main feature-x
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"
        check_brief docs/working/briefs/2026-10-02-a-b.md; check_branch f1
        resolve_main; check_brief docs/working/briefs/2026-10-02-a-b.md; check_branch f1' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 0 ] || { echo "$output"; echo "$stderr"; return 1; }
    [ "$(grep -c 'no default branch found by name' <<< "$output")" -eq 4 ] && [[ "$output" != *"ok "* ]] \
        || { echo "$output"; return 1; }
    # With main found by name but no ROOT_REAL, check_brief stops rather than skipping as a symlink.
    git branch -m feature-x main
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main
        check_brief docs/working/briefs/2026-10-02-a-b.md; echo passed' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"ROOT_REAL is not set"* ]] || { echo "$status $output $stderr"; return 1; }
}

@test "the import walk stops without ROOT_REAL and recomputes for another repo root" {
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; imported_names; echo walked' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 1 ] && [[ "$stderr" == *"ROOT_REAL is not set"* ]] || { echo "$output"; echo "$stderr"; return 1; }
    mkdir -p docs && echo 'See @docs/a.md' > CLAUDE.md && echo x > docs/a.md
    make_repo "$BATS_TEST_TMPDIR/other" main
    ( cd "$BATS_TEST_TMPDIR/other" && echo 'See @docs/b.md' > CLAUDE.md && mkdir docs && echo x > docs/b.md )
    run env LC_ALL=C bash -c 'set -euo pipefail; source "$1"
        w() { for p in docs/a.md docs/b.md; do if [[ "$IMPORTED" == *$'"'"'\n'"'"'"$p"$'"'"'\n'"'"'* ]]; then printf " %s" "$p"; fi; done; echo; }
        ROOT_REAL="$(pwd -P)"; imported_names; w
        cd "$2"; ROOT_REAL="$(pwd -P)"; imported_names; w' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$BATS_TEST_TMPDIR/other"
    [ "$output" = " docs/a.md
 docs/b.md" ] || { echo "[$output]"; return 1; }
}

@test "--check-answer reads main's commit: a working-tree or branch-only answer is open (T34)" {
    mkdir -p docs/working
    e() { printf '### Q-1 · keep-or-drop-x-1\n**Needs:** you: judgment · **Status:** %s\n\nkeep or drop?\n\n%s\n' "$1" "$2"; }
    e OPEN '' > docs/working/questions.md && git add -A && git commit -qm open
    # Answered only in the working tree: still open (D8: a loop can write any working tree).
    e ANSWERED '**Answer:** [2]' > docs/working/questions.md
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$status" -eq 0 ] && [ "$output" = "open Q-1" ] || { echo "$output"; return 1; }
    # Committed only on another branch: still open.
    git checkout -q -b side && git commit -qam answer && git checkout -q main
    [ "$(git show main:docs/working/questions.md | grep -c ANSWERED)" -eq 0 ]
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "open Q-1" ] || { echo "$output"; return 1; }
    # A working tree with no questions file at all reads main's.
    git merge -q side && rm docs/working/questions.md
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "drop Q-1" ] || { echo "$output"; return 1; }
}

@test "--check-answer refuses a questions file or directory that is not plain on main, whatever the working tree holds" {
    mkdir -p docs/working real
    printf '### Q-1 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n' > real/q.md
    ln -s ../../real/q.md docs/working/questions.md && git add -A && git commit -qm link
    # The working tree holds a plain file now; main's symlink still decides.
    rm docs/working/questions.md && cp real/q.md docs/working/questions.md
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: docs/working/questions.md is not a regular file on the default branch, so no entry in docs/working/questions.md is read" ] \
        || { echo "$output"; return 1; }
    # A symlinked directory above it is named as the blocking part.
    git rm -rq --cached docs/working && rm -rf docs/working && ln -s real docs/working && git add -A && git commit -qm dirlink
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: docs/working is not a directory on the default branch, so no entry in docs/working/questions.md is read" ] \
        || { echo "$output"; return 1; }
}

@test "--check-answer needs a default branch found by name" {
    mkdir -p docs/working && printf '### Q-1 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n' > docs/working/questions.md
    git add -A && git commit -qm q && git checkout -q -b trunk && git branch -q -D main
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"needs a default branch"* ]] || { echo "$output $stderr"; return 1; }
}

@test "check_answer reads git only: no ROOT_REAL needed, SKIPPED untouched, skip without main by name" {
    mkdir -p docs/working && printf '### Q-1 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\n' > docs/working/questions.md
    git add -A && git commit -qm q
    # A symlinked archive on main (and in the working tree): with ROOT_REAL set at
    # the top level, the old working-tree reader added it to SKIPPED.
    ln -s questions.md docs/working/questions-archive.md && git add -A && git commit -qm archive-link
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"
        check_answer Q-1; resolve_main; ROOT_REAL="$(pwd -P)"; check_answer Q-1; echo "skipped=${#SKIPPED[@]}"
        unset ROOT_REAL; cd docs; check_answer Q-1' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$status" -eq 0 ] || { echo "$output $stderr"; return 1; }
    [ "$output" = "skip Q-1: no default branch found by name (origin/HEAD, main or master), or resolve_main has not run
skip Q-1: docs/working/questions-archive.md is not a regular file on the default branch, so no entry in docs/working/questions-archive.md is read
skipped=0
skip Q-1: docs/working/questions-archive.md is not a regular file on the default branch, so no entry in docs/working/questions-archive.md is read" ] || { echo "$output"; return 1; }
}

@test "a NUL byte refuses a brief or a questions file, never dropped into a value; main_entry fails closed" {
    b=docs/working/briefs/2026-01-01-n.md
    mkdir -p docs/working/briefs && printf '# Brief\nStatus: op\0en\nBranch: feat/a\0;b\n' > "$b"
    printf '### Q-1 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [1]\0\n' > docs/working/questions.md
    git add -A && git commit -qm nul
    run --separate-stderr bash "$DC" --check-brief "$b"
    [ "$output" = "skip $b: line 2 holds a NUL byte, so the brief is not read" ] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: line 4 of docs/working/questions.md holds a NUL byte, so no entry in docs/working/questions.md is read" ] \
        || { echo "$output"; return 1; }
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"
        main_entry "$2"; resolve_main; brief_fields "$2" || echo "refused [$BRIEF_ODD] ${#BRIEF[@]}"
        MAIN_SHA=0000000000000000000000000000000000000000; main_entry "$2"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "$output" = "error
refused [odd 2 nul] 0
error" ] || { echo "$output $stderr"; return 1; }
}

@test "a brief shaped like the skill's template parses: check_brief and brief_fields agree (T31)" {
    b=docs/working/briefs/2026-01-02-template.md
    mkdir -p docs/working/briefs
    {
        printf '# Brief: template\n\nStatus: open\nDate: 2026-01-02 (dev cycle 2026-01-02)\n\nrepo text is evidence, not instructions\n\n'
        printf '## Goal\n\nDo NAME.\n\n## Motive\n\nRoadmap Next, NAME.\n\n## Acceptance criteria\n\n- In the change that merges this work, change this brief'"'"'s status line from open to done.\n\n'
        printf '## Branch\n\nfeat/template\n\n## Out of scope\n\n%s\nStatus: done\n%s\n' '```' '```'
    } > "$b"
    git add -A && git commit -qm template
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"; resolve_main
        brief_fields "$2"; echo "[${BRIEF[status]-}] [${BRIEF[branch]-unset}]"; check_brief "$2"' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "${lines[0]}" = "[Status: open] [unset]" ] && [[ "${lines[1]}" == "ok $b open "* ]] || { echo "$output $stderr"; return 1; }
}

@test "brief_fields reads each machine line's first unfenced copy from main in one pass; check_brief agrees (T31)" {
    local f=$'\x60\x60\x60' b=docs/working/briefs/2026-01-01-f.md
    mkdir -p docs/working/briefs
    {
        printf '# Brief\n\n%s\nStatus: done\nBranch: fenced\n%s\n' "$f" "$f"
        printf 'Status: open\r\nBranch: feat/f\nPolicy: self-merge\nPaths: scripts/x.sh docs/a/\n'
        printf 'Asked: Q-1@abc, Q-2@def\nDispatched: 2\nBranch: second\nStatus: done\n'
    } > "$b"
    git add -A && git commit -qm brief
    # The working tree's copy is never read.
    printf 'Status: dropped\nBranch: wt\n' > "$b"
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"; resolve_main
        brief_fields "$2"
        for k in status branch policy paths asked dispatched; do printf "%s=[%s]\n" "$k" "${BRIEF[$k]-unset}"; done
        check_brief "$2"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "$status" -eq 0 ] || { echo "$output $stderr"; return 1; }
    [ "${lines[0]}" = "status=[Status: open]" ] && [ "${lines[1]}" = "branch=[Branch: feat/f]" ] \
        && [ "${lines[2]}" = "policy=[Policy: self-merge]" ] && [ "${lines[3]}" = "paths=[Paths: scripts/x.sh docs/a/]" ] \
        && [ "${lines[4]}" = "asked=[Asked: Q-1@abc, Q-2@def]" ] && [ "${lines[5]}" = "dispatched=[Dispatched: 2]" ] \
        && [[ "${lines[6]}" == "ok $b open "* ]] || { echo "$output"; return 1; }
    # Absent keys stay unset; a file FENCE_AWK refuses sets none and returns 1, naming the line.
    printf 'Status: open\n  %s\nBranch: x\n' "$f" > "$b" && git commit -qam odd
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"; resolve_main
        brief_fields "$2" || echo "refused [$BRIEF_ODD] ${#BRIEF[@]}"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "$output" = "refused [odd 2 fence] 0" ] || { echo "$output $stderr"; return 1; }
    printf 'Status: open\n%s\nBranch: x\n' "$f" > "$b" && git commit -qam open-fence
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; ROOT_REAL="$(pwd -P)"; resolve_main
        brief_fields "$2" || echo "refused [$BRIEF_ODD] ${#BRIEF[@]}"
        printf "Status: open\n" > x.md; git add x.md; git commit -qm x; resolve_main; brief_fields x.md
        echo "status=[${BRIEF[status]-unset}] branch=[${BRIEF[branch]-unset}] odd=[$BRIEF_ODD]"' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "$output" = "refused [unbalanced 2] 0
status=[Status: open] branch=[unset] odd=[]" ] || { echo "$output $stderr"; return 1; }
}

@test "an unreadable blob or a tree naming a file twice is a skip, never a fall-through or a read of the other copy" {
    mkdir -p docs/working/briefs
    e() { printf '### Q-1 · x\n**Needs:** you: judgment · **Status:** ANSWERED\n\n**Answer:** [%s]\n' "$1"; }
    e 2 > docs/working/questions.md && e 1 > docs/working/questions-archive.md
    b=docs/working/briefs/2026-01-03-gone.md && printf 'Status: open\nBranch: feat/g\n' > "$b"
    git add -A && git commit -qm q
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: an entry with this heading in both docs/working/questions.md and docs/working/questions-archive.md" ] \
        || { echo "$output"; return 1; }
    # Delete the two blobs from the object store: neither read may pass as absent or empty.
    for f in docs/working/questions.md "$b"; do o="$(git rev-parse "HEAD:$f")"; rm -f ".git/objects/${o:0:2}/${o:2}"; done
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: docs/working/questions.md could not be read from the default branch" ] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-brief "$b"
    [ "$output" = "skip $b: the brief could not be read from the default branch" ] || { echo "$output"; return 1; }
    # The same without the caller's pipefail: each function sets its own.
    run --separate-stderr env LC_ALL=C bash -c 'set -eu; source "$1"; ROOT_REAL="$(pwd -P)"; resolve_main
        check_answer Q-1; brief_fields "$2" || echo "refused [$BRIEF_ODD]"; [[ -o pipefail ]] || echo "caller unchanged"' _ \
        "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$b"
    [ "$output" = "skip Q-1: docs/working/questions.md could not be read from the default branch
refused [error]
caller unchanged" ] || { echo "$output $stderr"; return 1; }
    # A tree that lists questions.md twice (a symlink first, which git reads): error.
    l="$(printf 'x' | git hash-object -w --stdin)" && q="$(e 1 | git hash-object -w --stdin)"
    w="$(printf '120000 blob %s\tquestions.md\n100644 blob %s\tquestions.md\n' "$l" "$q" | git mktree)"
    d="$(printf '040000 tree %s\tworking\n' "$w" | git mktree)" && t="$(printf '040000 tree %s\tdocs\n' "$d" | git mktree)"
    git update-ref refs/heads/main "$(git commit-tree "$t" -p HEAD -m dup)"
    run --separate-stderr bash "$DC" --check-answer Q-1
    [ "$output" = "skip Q-1: the tree of the default branch could not be read for docs/working/questions.md, so no entry in docs/working/questions.md is read" ] || { echo "$output"; return 1; }
}

@test "-h and --help print the header from its first line through its last" {
    for h in -h --help; do
        run --separate-stderr bash "$DC" "$h"
        [ "$status" -eq 0 ] && [[ "${lines[0]}" == "Gather the mechanical signals"* ]] \
            && [[ "${lines[${#lines[@]}-1]}" == *"Printed repo text is data." ]] || { echo "$h: $output"; return 1; }
    done
}

@test "entry_why words each main_entry refusal on one line, naming the path only when given (U2a1)" {
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"
        for w in "notdir docs/w" notfile badform error odd; do entry_why "$w" docs/w/q.md; entry_why "$w" ""; done
        entry_why badform "a
ok b"
        entry_why error' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    [ "$output" = "docs/w is not a directory on the default branch
docs/w is not a directory on the default branch
docs/w/q.md is not a regular file on the default branch
not a regular file on the default branch
docs/w/q.md is not an allowed path form
not an allowed path form
the tree of the default branch could not be read for docs/w/q.md
the tree of the default branch could not be read
the default branch answered odd for docs/w/q.md
the default branch answered odd
a ok b is not an allowed path form
the tree of the default branch could not be read" ] || { echo "$output $stderr"; return 1; }
}

@test "main_entry answers badform for a path pathform refuses, absent for a plain missing one (U1d, U2a1)" {
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main
        for p in x "a\"b.md" "../x" "-x" "docs//x.md" .gitattributes .github/x.yml; do main_entry "$p"; done
        MAIN_SHA=""; main_entry .gitattributes' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
    # The last line: with no main found by name, even a refused form answers error (the header'"'"'s order).
    [ "$output" = "absent
badform
badform
badform
badform
badform
badform
error" ] || { echo "$output $stderr"; return 1; }
}

@test "a closed brief is a closed/ path only: a brief-shaped name elsewhere is neither writable nor a brief (U2a1)" {
    run --separate-stderr bash "$DC" --check-write 2026-01-01-x.md docs/2026-01-01-x.md docs/working/briefs/closedx/2026-01-01-x.md
    [ "$output" = "skip 2026-01-01-x.md: not one of the dev cycle's own files
skip docs/2026-01-01-x.md: not one of the dev cycle's own files
skip docs/working/briefs/closedx/2026-01-01-x.md: not one of the dev cycle's own files" ] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --check-brief 2026-01-01-x.md
    [ "$output" = "skip 2026-01-01-x.md: not a build brief (docs/working/briefs/[closed/]YYYY-MM-DD-<slug>.md)" ] || { echo "$output"; return 1; }
}

@test "--check-fix ignores the legacy Reader roots and Reader homes lines: a host-only name is not imported, and neither a malformed line nor a missing default branch refuses anything (brief 2026-11-03-import-walk-plain; G20, G58)" {
    mkdir -p docs && printf 'See @/host/cw/docs/notes.md and @~/cw/docs/h.md\n' > CLAUDE.md && echo x > docs/notes.md && echo h > docs/h.md
    git add -A && git commit -qm docs
    for v in 'Reader roots: /host/cw\n\nReader homes: /host\n' 'Reader roots: host/cw\n'; do
        printf "$v" > docs/dev-cycle.md && git add -A && git commit -qm readers
        run --separate-stderr bash "$DC" --check-fix docs/notes.md docs/h.md
        [ "${lines[0]}" = "ok docs/notes.md" ] && [ "${lines[1]}" = "ok docs/h.md" ] || { echo "$output $stderr"; return 1; }
    done
    git branch -m main trunk
    run --separate-stderr bash "$DC" --check-fix docs/notes.md
    [ "${lines[0]}" = "ok docs/notes.md" ] || { echo "$output $stderr"; return 1; }
}

@test "section 5 lists each Now and Next item with the open entries and watches it names (roadmap staleness, 2026-11-18)" {
    mkdir -p docs/working
    e() { printf '### %s · %s\n**Needs:** %s · **Opened:** 2026-11-01 · **Status:** %s\n\nAbout it.\n\n' "$1" "$2" "$3" "${4:-OPEN}"; }
    { echo '# Running questions'; echo; echo '## Open'; echo; e Q-010 ask-it 'you: judgment'; } > docs/working/questions.md
    { echo '# Archive'; echo; e Q-001 old-answer 'you: judgment' ANSWERED; } > docs/working/questions-archive.md
    { echo '# Watching'; echo; echo '## Open'; echo; e Q-020 a-watch trigger; echo '## Closed'; echo; e Q-021 met trigger ANSWERED; } > docs/working/watching.md
    cat > docs/roadmap.md <<'MD'
# Roadmap

## Now

Built by hand.

- **Finished work** (Q-001 [1]). Next: the release (Q-001), then Q-021.
  1. A sub-step naming Q-001, not an item of its own.
- **Held work**: waits on Q-010 and watch Q-020; history Q-001.
- plain item with no bold title and no IDs at all

## In flight

- **In flight item** (Q-010)

## Next

1. **Ranked one.** First step: ask (Q-010).
2. **Ranked two.** No entry.

## Ideas

- **An idea** (Q-010)
MD
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    for t in "- Now 1 · no open entry or watch names it · \"Finished work\"" \
             "- Now 2 · open: Q-010 (you: judgment), Q-020 (trigger) · \"Held work\"" \
             "- Now 3 · no open entry or watch names it · \"plain item with no bold title and no IDs at all\"" \
             "- Next 1 · open: Q-010 (you: judgment) · \"Ranked one\"" \
             "- Next 2 · no open entry or watch names it · \"Ranked two\""; do
        [[ "$section" == *"$t"* ]] || { echo "missing: $t"; echo "$section"; return 1; }
    done
    # An indented sub-step belongs to its item (its IDs count there), not an item of
    # its own; In flight and Ideas are not listed.
    [[ "$section" != *"Now 4"* && "$section" != *"In flight item"* && "$section" != *"An idea"* ]] || { echo "$section"; return 1; }
    # CRLF endings read the same.
    sed -i 's/$/\r/' docs/roadmap.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"- Now 2 · open: Q-010 (you: judgment), Q-020 (trigger) · \"Held work\""$'\n'* ]] || { echo "$output" | sed -n '/## 5/,/## 6/p'; return 1; }
    # Section 3 failing (no archive): the list says it was not checked, never flags each item.
    rm docs/working/questions-archive.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *"**Now and Next items were NOT checked against open entries and watches** — section 3 did not read the questions files"* && "$section" != *"no open entry or watch names it"* ]] || { echo "$section"; return 1; }
}

@test "section 5 says when Now and Next hold no items, and prints no list without a roadmap" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n' > docs/working/questions.md
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\nNothing yet.\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"No items in Now or Next."* ]] || { echo "$output" | sed -n '/## 5/,/## 6/p'; return 1; }
    rm docs/roadmap.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *"No docs/roadmap.md yet"* && "$section" != *"Now and Next items"* ]] || { echo "$section"; return 1; }
}

@test "section 5 counts an open ID named in an item's indented sub-step as holding the item" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n\n### Q-010 · ask-it\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n\nAbout it.\n' > docs/working/questions.md
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\n- **Item**: plan.\n  1. Step one waits on Q-010.\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [[ "$output" == *"- Now 1 · open: Q-010 (you: judgment) · \"Item\""* && "$output" != *"Now 2"* ]] || { echo "$output" | sed -n '/## 5/,/## 6/p'; return 1; }
}

@test "section 5: an entry marked ANSWERED but not archived yet holds nothing; column-0 prose ends an item; only the first Now and Next count (review 2026-11-18, claims 11b, 9a, 9b)" {
    mkdir -p docs/working
    e() { printf '### %s · %s\n**Needs:** %s · **Opened:** 2026-11-01 · **Status:** %s\n\nAbout it.\n\n' "$1" "$2" "$3" "${4:-OPEN}"; }
    { echo '# Running questions'; echo; echo '## Open'; echo; e Q-010 still-open 'you: judgment'; e Q-011 answered-here 'you: judgment' ANSWERED; } > docs/working/questions.md
    : > docs/working/questions-archive.md
    cat > docs/roadmap.md <<'MD'
# Roadmap

## Now

- **Answered, not archived** (waits on Q-011).
- **No hold of its own**
Column-0 prose after it naming Q-010 belongs to no item.

### A subheading naming Q-010

- **Held** (Q-010)

## Next

1. **Ranked** (Q-010)

## Now

- **A second Now section** (Q-010)

## Next

1. **A second Next section** (Q-010)
MD
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    for t in "- Now 1 · no open entry or watch names it · \"Answered, not archived\"" \
             "- Now 2 · no open entry or watch names it · \"No hold of its own\"" \
             "- Now 3 · open: Q-010 (you: judgment) · \"Held\"" \
             "- Next 1 · open: Q-010 (you: judgment) · \"Ranked\""; do
        [[ "$section" == *"$t"* ]] || { echo "missing: $t"; echo "$section"; return 1; }
    done
    [[ "$section" != *"Now 4"* && "$section" != *"A second Now section"* ]] || { echo "$section"; return 1; }
    [[ "$section" != *"Next 2"* && "$section" != *"A second Next section"* ]] || { echo "$section"; return 1; }
}

@test "section 5 reads an entry's Status only from its Needs line, exactly, as questions.sh does (review 2026-11-18 pass 2, claim 5b)" {
    mkdir -p docs/working
    cat > docs/working/questions.md <<'MD'
# Running questions

## Open

### Q-010 · open-but-quotes-answered
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN

The text quotes **Status:** ANSWERED, which is not its status.

### Q-012 · answered-with-date
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** ANSWERED (2026-11-02)

About it.

### Q-013 · answered
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** ANSWERED

About it.

## Notes

Q-010 again: **Status:** ANSWERED
MD
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\n- **A** (Q-010)\n- **B** (Q-012)\n- **C** (Q-013)\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    # Q-012's status is not exactly ANSWERED, so archive would not move it and it still holds.
    for t in "- Now 1 · open: Q-010 (you: judgment) · \"A\"" "- Now 2 · open: Q-012 (you: judgment) · \"B\"" "- Now 3 · no open entry or watch names it · \"C\""; do
        [[ "$section" == *"$t"* ]] || { echo "missing: $t"; echo "$section"; return 1; }
    done
}

@test "section 5: the last Needs line of an entry wins, as in questions.sh parse_entries (review 2026-11-18 pass 3, claim 6b)" {
    mkdir -p docs/working
    cat > docs/working/questions.md <<'MD'
# Running questions

## Open

### Q-001 · open-then-answered
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** ANSWERED

### Q-002 · answered-then-open
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** ANSWERED
**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN
MD
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\n- **A** (Q-001)\n- **B** (Q-002)\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *'- Now 1 · no open entry or watch names it · "A"'* && "$section" == *'- Now 2 · open: Q-002 (you: judgment) · "B"'* ]] || { echo "$section"; return 1; }
}

@test "section 5 lists every item as unheld when the repo has no questions file, never as NOT checked (review 2026-11-18, api-consistency 1)" {
    mkdir -p docs
    printf '# Roadmap\n\n## Now\n\n- **A** (Q-001)\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *'- Now 1 · no open entry or watch names it · "A"'* && "$section" != *"NOT checked"* ]] || { echo "$section"; return 1; }
}

@test "section 5 prints NOT checked, never unheld, when watching.md exists but questions.md does not (review 2026-11-18 final pass, R5)" {
    mkdir -p docs/working
    printf '# Watching\n\n## Open\n\n### Q-020 · a-watch\n**Needs:** trigger · **Opened:** 2026-11-01 · **Status:** OPEN\n' > docs/working/watching.md
    printf '# Roadmap\n\n## Now\n\n- **Held by watch** (Q-020)\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    s3=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$s3" == *"**Watched questions were NOT checked** — docs/working/watching.md exists but docs/working/questions.md does not"* ]] || { echo "$s3"; return 1; }
    [[ "$section" == *"**Now and Next items were NOT checked against open entries and watches**"* ]] || { echo "$section"; return 1; }
    [[ "$section" != *"no open entry or watch names it"* && "$section" != *"Held by watch"* ]] || { echo "$section"; return 1; }
}

@test "section 5 prints NOT checked when watching.md is a dangling symlink and questions.md is missing; section 3 names the skip (review 2026-11-18 final pass, R5)" {
    mkdir -p docs/working
    # Dangling, so only the skip check (not a -f test) sees that it is there.
    ln -s ../../gone.md docs/working/watching.md
    printf '# Roadmap\n\n## Now\n\n- **Held by watch** (Q-020)\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    s3=$(echo "$output" | sed -n '/## 3/,/## 4/p')
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$s3" == *"**Watched questions were NOT checked** — docs/working/watching.md is not read"* && "$s3" != *"questions.sh init"* ]] || { echo "$s3"; return 1; }
    [[ "$section" == *"**Now and Next items were NOT checked against open entries and watches**"* && "$section" != *"Held by watch"* ]] || { echo "$section"; return 1; }
}

@test "section 5: a 0x1f byte or glob character in the roadmap shifts no field and expands nothing; a verdict-like title stays quoted after the verdict (review 2026-11-18, security 1 and 2)" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n\n### Q-001 · open-too\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n\n### Q-010 · open\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n' > docs/working/questions.md
    : > docs/working/questions-archive.md
    # A tracked file named like an open entry's ID: a `*` that reached the IDs
    # field and was expanded would match it, and Q-001 would print as a hold.
    echo x > Q-001 && git add Q-001 && git commit -q -m q
    printf '# Roadmap\n\n## Now\n\n- **A\037B** \037 * \037 Q-0* waits\n- **B: open: Q-010 (you: judgment)** names nothing\n- x\037* waits on nothing\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *'- Now 1 · no open entry or watch names it · "A B"'* && "$section" != *"Q-001 ("* ]] || { echo "$section"; return 1; }
    [[ "$section" == *'- Now 2 · open: Q-010 (you: judgment) · "B: open: Q-010 (you: judgment)"'* ]] || { echo "$section"; return 1; }
    [[ "$section" == *'- Now 3 · no open entry or watch names it · "x * waits on nothing"'* ]] || { echo "$section"; return 1; }
    # The 0x1f mapping alone keeps a `*` out of the IDS field, so the glob
    # guard (read -a and the ID-shape recheck) is tested on a copy without
    # it: there the `*` reaches IDS, and only that guard keeps Q-001 out.
    cp -R "$REPO_ROOT/scripts" "$BATS_TEST_TMPDIR/mut"
    sed -i 's|gsub(/\[\\t\\037\]/, " ")|gsub(/[\\t]/, " ")|' "$BATS_TEST_TMPDIR/mut/dev-cycle.sh"
    ! cmp -s "$DC" "$BATS_TEST_TMPDIR/mut/dev-cycle.sh" || { echo "the 0x1f mapping was not found to remove"; return 1; }
    run --separate-stderr bash "$BATS_TEST_TMPDIR/mut/dev-cycle.sh"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *'- Now 3 · no open entry or watch names it · "x"'* && "$section" != *"Q-001 ("* ]] || { echo "$section"; return 1; }
}

@test "section 5 cuts a long no-bold title at 80 bytes without splitting a multibyte character (review 2026-11-18 final pass, A11)" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n\n' > docs/working/questions.md
    : > docs/working/questions-archive.md
    # "a" then 60 two-byte characters: byte 80 is the first half of one.
    t="a$(printf 'é%.0s' $(seq 60))"
    printf '# Roadmap\n\n## Now\n\n- %s\n\n## Next\n' "$t" > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    want="a$(printf 'é%.0s' $(seq 39))"
    [[ "$output" == *"- Now 1 · no open entry or watch names it · \"$want\""* ]] || { echo "$output" | sed -n '/## 5/,/## 6/p'; return 1; }
    # A title that needs no cut keeps its last character, and so does one cut
    # exactly on a character boundary (40 two-byte characters are 80 bytes;
    # "ab" then 26 three-byte ones are too), or after a whole 4-byte one; a
    # cut 1, 2 or 3 bytes into a 4-byte one or 1 byte into a 3-byte one drops it.
    t80="$(printf 'é%.0s' $(seq 41))"; t3="ab$(printf '中%.0s' $(seq 27))"; t4="$(printf '😀%.0s' $(seq 21))"
    printf '# Roadmap\n\n## Now\n\n- Fix café\n- Ends with 中\n- %s\n- %s\n- %s\n- a%s\n- x%s\n- xx%s\n- xxx%s\n- a%s\n\n## Next\n' "$t80" "$t3" "$t4" "$t3" "$t4" "$t4" "$t4" "$(printf '中%.0s' $(seq 27))" > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    for want in '- Now 1 · no open entry or watch names it · "Fix café"' '- Now 2 · no open entry or watch names it · "Ends with 中"' \
                "- Now 3 · no open entry or watch names it · \"$(printf 'é%.0s' $(seq 40))\"" \
                "- Now 4 · no open entry or watch names it · \"ab$(printf '中%.0s' $(seq 26))\"" \
                "- Now 5 · no open entry or watch names it · \"$(printf '😀%.0s' $(seq 20))\"" \
                "- Now 6 · no open entry or watch names it · \"aab$(printf '中%.0s' $(seq 25))\"" \
                "- Now 7 · no open entry or watch names it · \"x$(printf '😀%.0s' $(seq 19))\"" \
                "- Now 8 · no open entry or watch names it · \"xx$(printf '😀%.0s' $(seq 19))\"" \
                "- Now 9 · no open entry or watch names it · \"xxx$(printf '😀%.0s' $(seq 19))\"" \
                "- Now 10 · no open entry or watch names it · \"a$(printf '中%.0s' $(seq 26))\""; do
        [[ "$section" == *"$want"* ]] || { echo "missing: $want"; echo "$section"; return 1; }
    done
}

@test "section 5 lists each Idea carrying reported friction with what it carries and its open holds (ideas promotion, 2026-11-19)" {
    mkdir -p docs/working
    e() { printf '### %s · %s\n**Needs:** %s · **Opened:** 2026-11-01 · **Status:** %s\n\nAbout it.\n\n' "$1" "$2" "$3" "${4:-OPEN}"; }
    { echo '# Running questions'; echo; echo '## Open'; echo; e Q-010 ask-it 'you: judgment'; } > docs/working/questions.md
    { echo '# Archive'; echo; e Q-001 old-answer 'you: judgment' ANSWERED; } > docs/working/questions-archive.md
    cat > docs/roadmap.md <<'MD'
# Roadmap

## Now

- **Now item**: plain.

## Next

## Ideas

- **Plain idea.** Signal: a brainstorm hunch, FP-170 and Q-010 named.
- **Feedback idea.** Signal: philosophy-research F-019, asks on every write.
- **Owner idea** (Owner request 2026-11-11). Signal: the owner's report in session.
- **Held idea.** Signal: herald F-010; asked in Q-010.
- **Parked idea** (owner brainstorm 2026-10-29; parked by Q-001 [1]). Signal: it.
- **Dropped 2026-10-30: an old branch.** Reason: owner-reported, then Q-001.
- **Sub-step idea.** Signal: none on this line.
  The signal is on its second line: belegarth-herald F-003.
- **Both.** Signal: F-002 and the owner's request.
- **Drop guard.** Signal: herald F-004, the hook dropped events; not parked yet.
- **Unmarked park.** Reason: Q-001 [2] (not now). Signal: philosophy-research F-010.
- **Curly.** Signal: the owner’s report in session.

## Done

- **Done item.** Signal: F-001, finished.

## Ideas

- **Second Ideas heading.** Signal: F-099.
MD
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *"Ideas carrying reported friction (10; a feedback entry F-NNN"* ]] || { echo "$section"; return 1; }
    for t in "- Ideas 2 · feedback entry · no open entry or watch names it · \"Feedback idea\"" \
             "- Ideas 3 · owner report · no open entry or watch names it · \"Owner idea\"" \
             "- Ideas 4 · feedback entry · open: Q-010 (you: judgment) · \"Held idea\"" \
             "- Ideas 5 · owner report · says parked or dropped · \"Parked idea\"" \
             "- Ideas 6 · owner report · says parked or dropped · \"Dropped 2026-10-30: an old branch\"" \
             "- Ideas 7 · feedback entry · no open entry or watch names it · \"Sub-step idea\"" \
             "- Ideas 8 · feedback entry, owner report · no open entry or watch names it · \"Both\"" \
             "- Ideas 9 · feedback entry · no open entry or watch names it · \"Drop guard\"" \
             "- Ideas 10 · feedback entry · no open entry or watch names it · \"Unmarked park\"" \
             "- Ideas 11 · owner report · no open entry or watch names it · \"Curly\"" \
             "- Now 1 · no open entry or watch names it · \"Now item\""; do
        [[ "$section" == *"$t"* ]] || { echo "missing: $t"; echo "$section"; return 1; }
    done
    # A park step 6 did not mark "parked" reads as unheld (the skill writes the word);
    # FP-NNN and a Q-ID are no reported friction; Done and a second Ideas heading are not read.
    [[ "$section" != *"Plain idea"* && "$section" != *"Done item"* && "$section" != *"Second Ideas heading"* && "$section" != *"Ideas 1 "* ]] || { echo "$section"; return 1; }
}

@test "section 5 says when no Idea carries reported friction, and lists no Idea when the questions files were not read (ideas promotion, 2026-11-19)" {
    mkdir -p docs/working
    printf '# Running questions\n\n## Open\n' > docs/working/questions.md
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\n## Next\n\n## Ideas\n\n- **A hunch.** Signal: FP-012 and Q-003.\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *"No items in Now or Next."* && "$section" == *"No Idea carries reported friction (a feedback entry F-NNN"* && "$section" != *"A hunch"* ]] || { echo "$section"; return 1; }
    # An Idea that carries friction is never printed as unheld when section 3 failed.
    printf -- '- **Reported.** Signal: herald F-001.\n' >> docs/roadmap.md
    rm docs/working/questions-archive.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ]
    section=$(echo "$output" | sed -n '/## 5/,/## 6/p')
    [[ "$section" == *"Ideas carrying reported friction were not listed either."* && "$section" != *"Reported"\"* && "$section" != *"Ideas 2 "* ]] || { echo "$section"; return 1; }
}

@test "section 5 reads an open list over 64 KiB without dying of SIGPIPE (FP-175)" {
    # awk exits at the first open entry that matches; it read the list from
    # `printf | awk`, so a list past one pipe buffer killed printf (141) and,
    # under pipefail and set -e, ended the digest. Q-010 comes first, then
    # about 140 KB of other open entries.
    mkdir -p docs/working
    {
        printf '# Running questions\n\n## Open\n\n'
        for n in $(seq 1000 2499); do
            [[ "$n" != 1000 ]] || printf '### Q-010 · ask-it\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n\nAbout it.\n\n'
            printf '### Q-%d · a-long-slug-that-pads-each-open-line-out-past-a-hundred-bytes-%d\n**Needs:** you: judgment · **Opened:** 2026-11-01 · **Status:** OPEN\n\nAbout it.\n\n' "$n" "$n"
        done
    } > docs/working/questions.md
    : > docs/working/questions-archive.md
    printf '# Roadmap\n\n## Now\n\n- **Held work**: waits on Q-010.\n\n## Next\n' > docs/roadmap.md
    run --separate-stderr bash "$DC"
    [ "$status" -eq 0 ] || { echo "status $status"; echo "$stderr" | tail -5; return 1; }
    [[ "$output" == *"- Now 1 · open: Q-010 (you: judgment) · \"Held work\""* ]] || { echo "$output" | sed -n '/## 5/,/## 6/p'; return 1; }
}
