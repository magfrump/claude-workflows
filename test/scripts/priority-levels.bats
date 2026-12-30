#!/usr/bin/env bats
# @category fast
# The owner's priority list, docs/working/priorities.md: dev-cycle.sh
# --check-level reads it, build-loop.sh keeps level 1 the owner's
# (brief 2026-12-29-priority-levels).

bats_require_minimum_version 1.5.0
load ../lib/build-loop-fixtures

setup() {
    bl_setup; DC="$REPO_ROOT/scripts/dev-cycle.sh"; L=docs/working/priorities.md
    BX=docs/working/briefs/2026-10-01-x.md; BY=docs/working/briefs/2026-10-01-y.md
}
is() { [ "$status" -eq "$1" ] && [ "$output" = "$2" ] && [ -z "$stderr" ] || { echo "want $1: $2"; echo "got $status: $output"; echo "$stderr"; return 1; }; }
level_is() { local w="$1"; shift; run --separate-stderr bash "$DC" --check-level "$@"; is 0 "$w"; }
diff_is() { local w="$1" s=2; shift; [[ "$w" != ok ]] || s=0; git add -A; run --separate-stderr bash "$BL" --cycle-diff "$@"; is "$s" "$w"; }
list() {
    mkdir -p docs/working; printf '%s\n' '# Priorities' 'Move a line. ## 1, build is a go.' '' '## 1, build' '' \
        "- **Beta**: fewer reads. Size: small. Brief: $BX" '- **Alpha**: less waiting: a lot. Size: large.' \
        '## 2, next' '- gamma: typed by hand' '## 3, later' "- **Delta**: d. Size: small. Brief: \`$BY\`." \
        '## Dropped' '- **Eps**: e. Not worth it.' '## New, not sorted' '- **Zeta**: z. Size: small. Suggested: 2.' > "$L"
}
# landed: the list on main, and the cycle's branch checked out.
landed() { list; commit_all list; git checkout -q -b chore/dev-cycle-2026-10-12; }

@test "--check-level gives a brief's place, level 1 in the owner's order, and tells no list from an unlisted brief" {
    level_is "none $BX" "$BX"
    list; level_is "none $BX" "$BX"  # the default branch's copy counts, not the working tree's
    commit_all list; level_is "skip docs/working/briefs/2026-10-01-w.md: $L: it names $BX, which is not there, and not this brief" docs/working/briefs/2026-10-01-w.md
    brief x; brief y
    level_is "$(printf '%s\n' "go $BX 1" "no $BY 3" "unlisted docs/working/briefs/2026-10-01-w.md" "go docs/working/briefs/closed/2026-10-01-x.md 1" "skip README.md: not a build brief (docs/working/briefs/[closed/]YYYY-MM-DD-<slug>.md)")" \
        "$BX" "$BY" docs/working/briefs/2026-10-01-w.md docs/working/briefs/closed/2026-10-01-x.md README.md
    level_is "$(printf '%s\n' 'ok all 6' "1 1 $BX - **Beta**: fewer reads. Size: small." '1 2 - - **Alpha**: less waiting: a lot. Size: large.' \
        '2 1 - - gamma: typed by hand' "3 1 $BY - **Delta**: d. Size: small." 'dropped 1 - - **Eps**: e. Not worth it.' 'new 1 - - **Zeta**: z. Size: small. Suggested: 2.')" all
}

@test "a malformed list gives no go and names the line: a missing, repeated or unknown heading, a stray line, an item or brief listed twice, a bad brief path, a fence" {
    while IFS='|' read -r edit why; do
        list; sed -i "$edit" "$L"; commit_all bad
        level_is "skip $BX: $L: $why, so nothing in it is a go" "$BX" || { echo "edit: $edit"; return 1; }
    done <<'CASES'
/^## 3/d|it has no heading "## 3, later"
s/^## 3.*/## 2, next/|line 10 repeats the heading "## 2, next"
s/^## 3.*/## 3, someday/|line 10 is a heading this list does not have
s/^- gamma/gamma/|line 9 is not an item ("- TITLE: what it changes")
s/^- gamma.*/  more about it/|line 9 is not an item ("- TITLE: what it changes")
s/^- gamma/- **ALPHA.**/|line 9 lists "ALPHA." again (line 7)
s/2026-10-01-y/2026-10-01-x/|line 11 lists the brief 2026-10-01-x.md again (line 6)
s/ Brief: docs.*/ Brief: x.md/|line 6 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end
s/^- gamma.*/```\n- a: b\n```/|line 9 is in a code fence
s/`\(docs[^`]*\)`\./(\1)/|line 11 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end
s/Brief: `/brief: `/|line 11 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end
s/^- gamma/- /|line 9 has no title, or is struck or commented out: move it to another heading instead
s/^- gamma.*/- ~~gamma: typed~~/|line 9 has no title, or is struck or commented out: move it to another heading instead
s/^Move.*/* x: y Brief: docs\/working\/briefs\/2026-10-01-z.md/|line 2 names a brief above the first heading
s/Brief: `docs[^`]*`/See 2026-10-01-y/|line 11 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end
CASES
    list; sed -i 's/^- gamma.*/```/' "$L"; commit_all bad; level_is "skip $BX: the code fence opened at line 9 of $L is never closed, so the file is not read" "$BX"
}

@test "--cycle-diff lets the cycle add under New, send a line back there, add a brief's path and take out a line that has a brief" {
    list; sed -i '/^- /d' "$L"; git add -A; git checkout -q -b chore/dev-cycle-2026-10-12; diff_is ok; git reset -q --hard
    git checkout -q main; git branch -q -D chore/dev-cycle-2026-10-12; landed
    echo '- **Eta**: h. Size: small. Suggested: 1.' >> "$L"
    sed -i '/Beta/d; /^- gamma/d; s/^\(- \*\*Alpha.*\)/\1 Brief: docs\/working\/briefs\/2026-10-01-a.md/' "$L"
    echo '- gamma: larger than it said' >> "$L"; diff_is ok
}

@test "--cycle-diff refuses the cycle's own sort: into level 1, between levels, a new order, another text or brief, a line lost, the list deleted or malformed" {
    landed; r="refuse $L:"; own='the owner alone puts an item there (--sorted LEVEL:TITLE for one they named in session)'
    try() { local w="$1"; shift; sed -i "$@" "$L"; diff_is "$w" || { echo "edit: $*"; return 1; }; git reset -q --hard; }
    try "$r \"zeta\" moved from new to 1; $own" -e '/Zeta/d' -e '/Alpha/a - **Zeta**: z. Size: small. Suggested: 2.'
    try "$r \"eta\" is new under 1; $own" '/Alpha/a - **Eta**: h.'
    try "$r \"gamma\" moved from 2 to 3; $own" -e '/^- gamma/d' -e '/^## 3/a - gamma: typed by hand'
    try "$r \"alpha\" changed its text under 1, which the owner read as a go; move it to New, not sorted, instead" 's/less waiting/more waiting/'
    try "$r \"beta\" no longer names its brief, 2026-10-01-x.md; a brief stays on its line" "s/2026-10-01-x/2026-10-01-w/"
    try "$r \"delta\" no longer names its brief, 2026-10-01-y.md; a brief stays on its line" 's/ Brief: `.*//'
    git checkout -q main; brief y 'Status: open'; git checkout -q -B chore/dev-cycle-2026-10-12
    try "$r \"delta\" is gone from 3, and names no closed brief; its line stays, under New at most" '/Delta/d'
    try "$r \"delta\" no longer names its brief, 2026-10-01-y.md; a brief stays on its line" -e '/Delta/d' -e '$a - **Delta**: d.'
    sed -i 's/^Status: open/Status: done/' "$BY"; try ok '/Delta/d'
    git checkout -q main; sed -i '/Delta/d' "$L"; commit_all gone; git checkout -q -B chore/dev-cycle-2026-10-12
    try "$r \"alpha\" gets a brief that was already there: give that brief its own line under New, not sorted" "s|^- \*\*Alpha.*|& Brief: $BY|"
    git checkout -q main; list; commit_all back; git checkout -q -B chore/dev-cycle-2026-10-12
    try "$r \"beta\" is out of the owner's order under 1" -e '/Beta/{h;d}' -e '/Alpha/G'
    try "$r \"gamma\" is gone from 2, and names no brief; move it to New, not sorted, instead" '/^- gamma/d'
    try "$r its index copy: line 9 is not an item (\"- TITLE: what it changes\")" 's/^- gamma/gamma/'
    git rm -q "$L"; diff_is "$r it is deleted"; git reset -q --hard
    # A first list the cycle writes puts nothing in a level.
    git checkout -q main; git rm -q "$L"; git commit -q -m none; git checkout -q -b chore/dev-cycle-2026-10-13; list; git add -A
    run bash "$BL" --cycle-diff; [ "$status" -eq 2 ] && [ "$(grep -c "is new under" <<< "$output")" -eq 5 ] || { echo "$output"; return 1; }
}

@test "--sorted lands what the owner said in session, by title, with the text they read; --land-cycle judges the merge, so an item they moved out meanwhile stays out" {
    landed; sed -i -e '/Zeta/d' -e '/^## 1/a - **Zeta**: z. Size: small. Suggested: 2.' "$L"; diff_is ok --sorted 1:Zeta
    diff_is "refuse $L: \"zeta\" moved from new to 1; the owner alone puts an item there (--sorted LEVEL:TITLE for one they named in session)" --sorted 1:Alpha --sorted 3:Zeta
    sed -i 's/: z\. Size/: zz. Size/' "$L"
    diff_is "refuse $L: \"zeta\" changed its text under 1, which the owner read as a go; move it to New, not sorted, instead" --sorted 1:zeta
    for o in "" Zeta 4:Zeta new:Zeta 1:; do run bash "$BL" --cycle-diff --sorted "$o"; [ "$status" -eq 1 ] || { echo "took: $o"; return 1; }; done
    git reset -q --hard; sed -i '/^- gamma/d' "$L"; diff_is "refuse $L: \"gamma\" is gone from 2, and names no brief; move it to New, not sorted, instead" --sorted 2:gamma
    git reset -q --hard; echo '- **Eta**: h.' >> "$L"; mkdir -p docs/working/cycles; echo 'Branch: chore/dev-cycle-2026-10-12' > docs/working/cycles/cycle-2026-10-12.md; commit_all cycle
    git checkout -q main; sed -i -e '/Alpha/d' -e '/^## 3/a - **Alpha**: less waiting: a lot. Size: large.' "$L"; commit_all owner; git checkout -q chore/dev-cycle-2026-10-12
    run --separate-stderr bash "$BL" --land-cycle --main "$(git rev-parse main)"; [[ "$status" -eq 0 && "$output" == landed* ]] || { echo "$output$stderr"; return 1; }
    [ "$(git show "main:$L" | grep -A1 '^## 3' | tail -n 1)" = '- **Alpha**: less waiting: a lot. Size: large.' ]
}

@test "a build branch that changes the list is refused as for the questions files, and --start refuses a brief outside level 1 or a malformed list" {
    constraints '# Constraints' '' 'H1: Keep it.' 'success: kept'; list; commit_all list
    brief x "Status: open" "Branch: feat/x" "Policy: review"; brief y "Status: open" "Branch: feat/y" "Policy: review"
    git branch -q feat/x; git checkout -q feat/x; echo '- **Eta**: h.' >> "$L"; commit_all sneak; tip feat/x 'handoff: ready'; git checkout -q main
    run --separate-stderr bash "$BL" --check "$BX"; [ "$status" -eq 2 ] && [[ "$output" == *"deny $BX M $L: one of the dev cycle's own files"* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$BL" --start "$BY"; is 2 "refuse $BY: the owner's priority list ($L) holds it under 3, not under 1"
    sed -i 's/^## 3.*/## three/' "$L"; commit_all bad
    run --separate-stderr bash "$BL" --start "$BY"; is 2 "refuse $BY: $L: line 10 is a heading this list does not have, so nothing in it is a go"
    list; sed -i '/Delta/d' "$L"; commit_all unlisted
    run --separate-stderr bash "$BL" --start "$BY"; is 2 "refuse $BY: the owner's priority list ($L) does not hold it, and its Applied: line holds no go"
    brief w "Status: open" "Branch: feat/w" "Policy: review" "Applied: Q-7=go, Q-8=merged"
    run --separate-stderr bash "$BL" --start "$B"; [ "$status" -eq 0 ] || { echo "$output$stderr"; return 1; }
    for x in "Applied: Q-7=go, Q-7=hold" $'```\nApplied: Q-7=go\n```' $'Applied: Q-7=hold\n\n```\nApplied: Q-7=go\n```'; do
        brief v "Status: open" "Branch: feat/v" "Policy: review" "$x"
        run --separate-stderr bash "$BL" --start "$B"; [ "$status" -eq 2 ] && [[ "$output" == *"holds no go" ]] || { echo "$x: $output$stderr"; return 1; }
    done
    list; sed -i -e '/Delta/d' -e "/^## 1/a - **Delta**: d. Brief: $BY" "$L"; commit_all go
    run --separate-stderr bash "$BL" --start "$BY"; [ "$status" -eq 0 ] || { echo "$output$stderr"; return 1; }
}

@test "SKILL.md takes the go from the list once there is one, in every step that reads it, and the guide says so" {
    K="$(tr '\n' ' ' < "$REPO_ROOT/skills/dev-cycle/SKILL.md" | tr -s ' ')"; q=$'\x60'; miss=0
    for f in "**The priority list.**" "no ${q}approve-STEM$q or ${q}reapprove-$q entry is filed" "Level 1 is a go to build, never to merge" \
        "the queue counts only level 1 briefs" "A ${q}no$q from ${q}--check-level BRIEF$q is a no" "its answer keeps its meaning" \
        "${q}--sorted LEVEL:TITLE$q for each item the owner placed in session" "${q}taken back: STEM$q" "level 1 in order, each line saying running" \
        "then the lines under New, not sorted, in full" "and only a count of the rest" "the list holds the order and the go, the roadmap the motive"; do
        [[ "$K" == *"$f"* ]] || { echo "missing: $f"; miss=1; }
    done
    [ "$miss" -eq 0 ] && grep -q 'docs/working/priorities.md' "$REPO_ROOT/guides/owner-questions.md"
}
