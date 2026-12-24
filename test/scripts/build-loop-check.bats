#!/usr/bin/env bats
# @category fast
# Contract tests for the build-loop gate: the reader lib's import walks
# (scripts/lib/dev-cycle-read.sh isimported, import_targets, main_imports,
# imported_names: plain @path imports since brief 2026-11-03-import-walk-plain)
# and, from U2a4 and U2b, the self-merge floor and build-loop.sh --check.
# Each test builds a throwaway repo under $BATS_TEST_TMPDIR
# (test/lib/build-loop-fixtures.bash); this repo is untouched.

bats_require_minimum_version 1.5.0
load ../lib/build-loop-fixtures

setup() { bl_setup; LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"; }

# imps WALK PATH...: in the fixture repo with main resolved and ROOT_REAL set,
# "walk: ok" or "walk: failed" (main_imports' or imported_names' return) and
# "why: WORD" (the walk's IMPORTED_MAIN_WHY or IMPORTED_WHY), then
# "PATH: imported" or "PATH: -" from isimported WALK for each path.
imps() {
    # timeout: a walk that never ends (an import cycle it does not stop) fails the test.
    run --separate-stderr timeout 60 env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; shift
        resolve_main || true; ROOT_REAL="$(pwd -P)"; w="$1"; shift
        if { [[ "$w" == main ]] && main_imports; } || { [[ "$w" == tree ]] && imported_names; }; then echo "walk: ok"; else echo "walk: failed"; fi
        if [[ "$w" == main ]]; then echo "why: $IMPORTED_MAIN_WHY"; else echo "why: $IMPORTED_WHY"; fi
        for p in "$@"; do if isimported "$w" "$p"; then echo "$p: imported"; else echo "$p: -"; fi; done' _ "$LIB" "$@"
}
# want PATH WORD: the imps output holds exactly "PATH: WORD" (want walk ok|failed, want why WORD).
want() { printf '%s\n' "$output" | grep -qxF "$1: $2" || { echo "want: $1: $2"; echo "$output $stderr"; return 1; }; }
# floors STEM STATUS PATH...: the lib's floor for each path, as imps runs the
# walks; one "PATH: WHY" or "PATH: -" line each, read with want.
floors() {
    run --separate-stderr timeout 60 env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; shift
        resolve_main || true; ROOT_REAL="$(pwd -P)"; s="$1"; st="$2"; shift 2
        for p in "$@"; do if floor "$p" "$s" "$st"; then echo "$p: $(floor_why "$FLOOR_WHY")"; else echo "$p: -"; fi; done' _ "$LIB" "$@"
}
INSTR="an instruction or prompt file, which sessions load from the checkout"
DOT="a dotfile or a path under a dot-directory"
GATE="the gate's own code, which lands only through a merge-gate- review entry"
IMP="an instruction or prompt file (on the default branch, or only in the checkout) imports it with @ (directly or through another import)"
WALKFAIL="the default branch's instruction files could not be walked for @ imports"
OWN="one of the dev cycle's own files"
USER="the user's constraints doc, which every loop prompt carries"
REC="a record later runs read as truth"
WORK="a working file that is not this brief's own (they carry its full stem)"
REV="a review record (only an added review named STEM.md or NAME-STEM.md lands)"
READWHY="could not be read, is larger than 4 MiB or not valid UTF-8, or names ~/ while HOME is not an absolute path"
LINKWHY="is a symlink or lies below one, which the walk does not follow"


# drop_loose SHA: delete the loose object SHA from the current repository.
# The file is read-only, so -f: a plain rm asks when stdin is a terminal and
# waits there. The object must be loose and no pack may exist, or the
# deletion would be a no-op the test could not see. (No git lookup checks it:
# in a partial clone that lookup would itself fetch.)
drop_loose() {
    local f=".git/objects/${1:0:2}/${1:2}" packs=(.git/objects/pack/*.pack)
    [ -e "$f" ] || { echo "drop_loose: $1 is not a loose object"; return 1; }
    rm -f -- "$f"
    [ ! -e "${packs[0]}" ] || { echo "drop_loose: a pack may still hold $1"; return 1; }
}
@test "both walks read plain @path imports, direct and transitive: a token ends at a blank, trailing punctuation is also stripped, and .. or absolute names that land in the repo count; a name outside it is dropped (brief 2026-11-03-import-walk-plain)" {
    mkdir -p docs/sub
    printf 'Rules: @docs/a.md, and (see @docs/sub/b.md).\nmail t@example.invalid\n' > CLAUDE.md
    printf 'Next:\t@c.md\r\n' > docs/a.md
    printf 'Up: @../../docs/d.md and @%s/docs/e.md and @/etc/passwd and @../../../outside.md\n' "$(pwd -P)" > docs/sub/b.md
    for f in c d e other; do printf 'leaf\n' > "docs/$f.md"; done
    commit_all imports
    for w in main tree; do
        imps "$w" docs/a.md docs/sub/b.md docs/c.md docs/d.md docs/e.md example.invalid DOCS/A.MD docs/other.md CLAUDE.md outside.md
        want walk ok; want why ""
        for p in docs/a.md docs/sub/b.md docs/c.md docs/d.md docs/e.md example.invalid DOCS/A.MD; do want "$p" imported; done
        # A start answers imported only when an import reaches it; ../../../outside.md lands outside the repo.
        want docs/other.md -; want CLAUDE.md -; want outside.md -
    done
}

@test "main walk: main's start files decide, untracked and ignored start files at any depth add imports, and the checkout is read only where main lacks a path (brief 2026-11-03-import-walk-plain; G55, G56)" {
    mkdir -p docs sub
    printf '@docs/a.md @docs/new.md\n' > CLAUDE.md
    printf '@b.md\n' > docs/a.md
    printf 'CLAUDE.local.md\n' > .gitignore
    commit_all base
    # Working-tree edits of files main stores do not count; untracked files do.
    printf '@docs/wt.md\n' > CLAUDE.md; printf '@wt2.md\n' > docs/a.md
    printf '@docs/local.md\n' > CLAUDE.local.md; printf '@deep.md\n' > sub/AGENTS.md
    printf '@more.md\n' > docs/new.md
    imps main docs/a.md docs/b.md docs/new.md docs/more.md docs/local.md sub/deep.md docs/wt.md docs/wt2.md
    want walk ok
    for p in docs/a.md docs/b.md docs/new.md docs/more.md docs/local.md sub/deep.md; do want "$p" imported; done
    want docs/wt.md -; want docs/wt2.md -
    # The tree walk reads the checkout as it is.
    imps tree docs/wt.md docs/wt2.md docs/a.md docs/local.md sub/deep.md
    want walk ok
    for p in docs/wt.md docs/local.md sub/deep.md; do want "$p" imported; done
    want docs/wt2.md -; want docs/a.md -
}

@test "both walks fail closed, so every path reads as imported, on an imported file that is not valid UTF-8, holds a NUL, is larger than 4 MiB or cannot be read; a file of exactly 4 MiB is read (brief 2026-11-03-import-walk-plain; G59, G60; H2)" {
    mkdir -p docs
    printf '@docs/a.md\n' > CLAUDE.md; printf 'ok\n' > docs/a.md; commit_all base
    for c in latin nul big; do
        case "$c" in
            latin) printf 'caf\xe9 @docs/z.md\n' > docs/a.md ;;
            nul) printf 'a\0b\n' > docs/a.md ;;
            big) yes aaaaaaaaa | head -c 4194305 > docs/a.md ;;
        esac
        commit_all "$c"
        for w in main tree; do imps "$w" docs/other.md; want walk failed; want why "read docs/a.md"; want docs/other.md imported; done
    done
    yes aaaaaaaaa | head -c 4194304 > docs/a.md; commit_all exact
    for w in main tree; do imps "$w" docs/other.md; want walk ok; want docs/other.md -; done
    # Well-formed UTF-8 beyond ASCII is read.
    printf 'caf\xc3\xa9 @z.md\n' > docs/a.md; commit_all utf8
    for w in main tree; do imps "$w" docs/z.md; want walk ok; want docs/z.md imported; done
    if [ "$(id -u)" -ne 0 ]; then
        # A file the walk reads from the checkout but cannot open: the tree walk's import, the main walk's untracked one.
        chmod 000 docs/a.md; imps tree docs/other.md; chmod 644 docs/a.md
        want walk failed; want why "read docs/a.md"; want docs/other.md imported
        printf '@docs/u.md\n' > CLAUDE.local.md; printf 'x\n' > docs/u.md; chmod 000 docs/u.md
        imps main docs/other.md; chmod 644 docs/u.md
        want walk failed; want why "read docs/u.md"; want docs/other.md imported
        rm CLAUDE.local.md docs/u.md
        # A name below a directory the walk cannot search (review i1 finding 1): a file there may load.
        printf '@docs/a.md @docs/locked/x.md\n' > CLAUDE.md; mkdir docs/locked; printf '@../y.md\n' > docs/locked/x.md; commit_all locked
        chmod 000 docs/locked; imps tree docs/other.md; chmod 755 docs/locked
        want walk failed; want why "read docs/locked/x.md"; want docs/other.md imported
        git rm -q --cached docs/locked/x.md && git commit -qm untrack && chmod 000 docs/locked
        imps main docs/other.md; chmod 755 docs/locked
        want walk failed; want why "read docs/locked/x.md"; want docs/other.md imported
    fi
    # A name below a plain file, or below nothing, is skipped: nothing there loads.
    printf '@docs/a.md/x.md @none/x.md\n' > CLAUDE.md; commit_all below-file
    for w in main tree; do imps "$w" docs/other.md; want walk ok; want docs/other.md -; done
}

@test "the gate's own worktree reads an absolute import spelled under the main worktree as a repo path (review i1 finding 2; brief 2026-11-03-import-walk-plain)" {
    mkdir -p docs && printf '@%s/docs/a.md and @%s/docs/b.md\n' "$(pwd -P)" "$(cd .. && pwd -P)/wt" > CLAUDE.md && echo x > docs/a.md && commit_all abs
    git worktree add -q ../wt main 2>/dev/null || git worktree add -q --detach ../wt main
    cd ../wt
    for w in main tree; do imps "$w" docs/a.md docs/b.md docs/x.md; want walk ok; want docs/a.md imported; want docs/b.md imported; want docs/x.md -; done
}

@test "no symlink is followed: a start or an import main stores as a symlink, a checkout link at a name main lacks and a name below a linked directory fail the walk; an untracked start that is a link is skipped (brief 2026-11-03-import-walk-plain; G61; H2)" {
    mkdir -p docs real
    printf 'x\n' > docs/t.md; printf '@docs/a.md\n' > CLAUDE.md; ln -s t.md docs/a.md; commit_all link-target
    for w in main tree; do imps "$w" docs/x.md; want walk failed; want why "link docs/a.md"; want docs/x.md imported; done
    rm docs/a.md && printf 'ok\n' > docs/a.md && ln -s docs/t.md AGENTS.md && commit_all link-start
    for w in main tree; do imps "$w" docs/x.md; want walk failed; want why "link AGENTS.md"; want docs/x.md imported; done
    git rm -q AGENTS.md && printf '@docs/a.md @docs/n.md @lnk/f.md\n' > CLAUDE.md && commit_all names
    imps main docs/x.md; want walk ok; want docs/x.md -
    ln -s t.md docs/n.md
    imps main docs/x.md; want walk failed; want why "link docs/n.md"; want docs/x.md imported
    rm docs/n.md && ln -s real lnk && printf 'y\n' > real/f.md
    imps main docs/x.md; want walk failed; want why "link lnk/f.md"; want docs/x.md imported
    rm lnk
    # An untracked start that is a link is skipped, not refused (G56: other shapes skipped).
    ln -s docs/t.md CLAUDE.local.md
    for w in main tree; do imps "$w" docs/x.md; want walk ok; want docs/x.md -; done
}

@test "both walks start at instruction files (SKILL.md, GEMINI.md, an upper-case .MD) and at .md files under .claude/rules/, commands/, agents/, output-styles/ and skills/ at any depth, tracked or not; a prompt's names also resolve against the repo root, and its imports' only against their own directory (U2a4; brief 2026-11-03-import-walk-plain; G62)" {
    mkdir -p a/.claude/commands docs/.claude/rules/deep x/y .claude/skills/s .claude/agents .claude/output-styles docs
    printf '@p.md @docs/p2.md\n' > a/.claude/commands/c.md
    printf '@q.md\n' > p.md; printf '@q2.md\n' > docs/p2.md
    printf '@r.md\n' > docs/.claude/rules/deep/m.md
    printf '@g.md\n' > x/y/GEMINI.md; printf '@k.md\n' > x/SKILL.MD
    printf '@s2.md\n' > .claude/skills/s/SKILL.md; printf '@o.md\n' > .claude/output-styles/o1.md
    commit_all prompts
    printf '@u2.md\n' > .claude/agents/u.md
    for w in main tree; do
        imps "$w" a/.claude/commands/p.md p.md q.md docs/p2.md docs/q2.md q2.md docs/.claude/rules/deep/r.md r.md \
            x/y/g.md x/k.md s2.md .claude/skills/s/s2.md o.md u2.md .claude/agents/u2.md
        want walk ok
        for p in a/.claude/commands/p.md p.md q.md docs/p2.md docs/q2.md docs/.claude/rules/deep/r.md x/y/g.md x/k.md \
                 s2.md .claude/skills/s/s2.md o.md u2.md .claude/agents/u2.md; do want "$p" imported; done
        want q2.md -; want r.md -
    done
}

@test "both walks skip a gitlink, a directory or nothing at a name, and end on an import cycle and a self-import (brief 2026-11-03-import-walk-plain)" {
    mkdir -p docs/dir
    printf '@docs/a.md @docs/dir @docs/none.md @CLAUDE.md @docs/gl.md\n' > CLAUDE.md
    printf '@../CLAUDE.md @a.md\n' > docs/a.md; printf 'x\n' > docs/dir/f.txt
    git add -A && git update-index --add --cacheinfo "160000,$(git rev-parse HEAD),docs/gl.md" && git commit -qm gitlink
    for w in main tree; do
        imps "$w" docs/a.md docs/dir docs/none.md CLAUDE.md docs/gl.md docs/dir/f.txt
        want walk ok
        for p in docs/a.md docs/dir docs/none.md CLAUDE.md docs/gl.md; do want "$p" imported; done
        want docs/dir/f.txt -
    done
}

@test "a failed walk answers imported for every path and says where: main not found by name, main's tree unreadable, a ~/ name while HOME is not absolute; a ~/ name into the repo is read; an unknown walk name answers imported (brief 2026-11-03-import-walk-plain; H2)" {
    mkdir -p docs
    printf '@~/repo/docs/n.md\n' > CLAUDE.md && commit_all home
    for w in main tree; do
        HOME="$BATS_TEST_TMPDIR" imps "$w" docs/n.md docs/x.md; want walk ok; want docs/n.md imported; want docs/x.md -
        HOME=rel imps "$w" docs/x.md; want walk failed; want why "read CLAUDE.md"; want docs/x.md imported
        HOME="" imps "$w" docs/x.md; want walk failed; want why "read CLAUDE.md"
    done
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        if isimported other docs/x.md; then echo imported; else echo -; fi' _ "$LIB"
    [ "$output" = imported ] || { echo "$output $stderr"; return 1; }
    t="$(git rev-parse 'main^{tree}')"; mv ".git/objects/${t:0:2}/${t:2}" "$BATS_TEST_TMPDIR/tree"
    imps main docs/x.md; want walk failed; want why tree; want docs/x.md imported
    mv "$BATS_TEST_TMPDIR/tree" ".git/objects/${t:0:2}/${t:2}"
    git checkout -q -b trunk && git branch -q -D main
    imps main docs/x.md; want walk failed; want why main; want docs/x.md imported
}

@test "the walks read no instruction file outside the checkout, and skip the untracked start files of a directory git cannot read: the user's ~/.claude, an ancestor's CLAUDE.md and another worktree's start files import nothing (restriction audit G57, G58; S1)" {
    mkdir -p docs "$HOME/.claude/rules"
    printf '@%s/docs/a.md\n' "$(pwd -P)" > "$HOME/.claude/CLAUDE.md"; cp "$HOME/.claude/CLAUDE.md" "$HOME/.claude/rules/r.md"
    printf '@repo/docs/b.md\n' > ../CLAUDE.md
    printf 'x\n' > docs/x.md && commit_all base
    git worktree add -q ../wt -b other && printf '@docs/c.md\n' > ../wt/CLAUDE.md && mkdir ../wt/locked && chmod 000 ../wt/locked
    mkdir locked && printf '@docs/d.md\n' > locked/CLAUDE.md && chmod 000 locked
    for w in main tree; do
        imps "$w" docs/a.md docs/b.md docs/c.md docs/d.md
        want walk ok
        for p in docs/a.md docs/b.md docs/c.md; do want "$p" -; done
        # As root, a mode-000 directory is still read; elsewhere its untracked start is skipped.
        [ "$(id -u)" -eq 0 ] || want docs/d.md -
    done
    chmod 755 locked ../wt/locked
}

@test "each walk caches its result, a failure included, until import_reset or a new main commit (contract item 4; brief 2026-11-03-import-walk-plain)" {
    mkdir -p docs
    printf '@docs/a.md\n' > CLAUDE.md && commit_all base
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        for w in main tree; do
            import_reset; rm -f GEMINI.md
            isimported "$w" docs/a.md && echo "$w a: imported"
            printf "@docs/b.md\n" > GEMINI.md
            isimported "$w" docs/b.md || echo "$w b cached: -"
            import_reset; isimported "$w" docs/b.md && echo "$w b: imported"
            ln -sf x.md docs/b.md; import_reset; if [[ $w == main ]]; then main_imports || echo "main failed"; else imported_names || echo "tree failed"; fi
            rm docs/b.md; if [[ $w == main ]]; then main_imports || echo "main still failed"; else imported_names || echo "tree still failed"; fi
        done' _ "$LIB"
    [ "$output" = "main a: imported
main b cached: -
main b: imported
main failed
main still failed
tree a: imported
tree b cached: -
tree b: imported
tree failed
tree still failed" ] || { echo "$output $stderr"; return 1; }
    # A new main commit walks again without import_reset.
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        isimported main docs/c.md || echo "c: -"
        printf "See @docs/c.md\n" > CLAUDE.md; git add CLAUDE.md; git commit -qm c; resolve_main
        isimported main docs/c.md && echo "c: imported"' _ "$LIB"
    [ "$output" = $'c: -\nc: imported' ] || { echo "$output $stderr"; return 1; }
}

@test "floor: instruction and prompt files, dotfiles, gate code, imports, cycle files, records and other briefs' files refuse; the rest pass (T10, U2a4)" {
    mkdir -p docs skills/x
    printf 'Rules: @docs/imported.md and @docs/new.md\n' > CLAUDE.md
    printf 'More: @deep.md.\n' > docs/imported.md
    printf 'deep\n' > docs/deep.md
    printf 'See **@ref.md**\n' > skills/x/SKILL.md
    commit_all imports
    # An untracked local instruction file adds imports; a working-tree edit of a
    # tracked one does not (main's copy decides).
    printf 'Mine: @docs/private.md\n' > CLAUDE.local.md
    printf 'Rules: @docs/wt-only.md\n' > CLAUDE.md
    s=2026-10-01-x
    refuse=(CLAUDE.md "$INSTR" docs/sub/SKILL.md "$INSTR" Agents.MD "$INSTR" docs/working/CLAUDE.md "$INSTR"
        .claude/rules/x.md "$INSTR" .claude/commands/c.md "$INSTR" scripts/lib/CLAUDE.md "$INSTR"
        .claude/settings.json "$DOT" .envrc "$DOT" .gitattributes "$DOT" docs/x/.y "$DOT" .github/x.yml "$DOT"
        scripts/build-loop.sh "$GATE" scripts/cc-mod-check.sh "$GATE" scripts/d6.sh "$GATE" scripts/dev-cycle.sh "$GATE" scripts/questions.sh "$GATE"
        scripts/lib/dev-cycle-read.sh "$GATE" scripts/lib/new.sh "$GATE" Scripts/Build-Loop.sh "$GATE"
        skills/dev-cycle/references/x.md "$GATE" Skills/Dev-Cycle/x.sh "$GATE" skills/dev-cycle/SKILL.md "$INSTR"
        docs/imported.md "$IMP" Docs/Imported.md "$IMP" docs/deep.md "$IMP" skills/x/ref.md "$IMP" docs/new.md "$IMP" docs/private.md "$IMP"
        docs/constraints.md "$USER" docs/dev-cycle.md "$OWN" docs/roadmap.md "$OWN" Docs/Roadmap.md "$OWN"
        docs/working/questions.md "$OWN" docs/working/briefs/2026-10-02-y.md "$OWN" docs/working/briefs/closed/2026-10-01-x.md "$OWN"
        docs/decisions/001-x.md "$REC" docs/failure-patterns.md "$REC" Docs/Failure-Patterns.md "$REC" docs/thoughts/failure-patterns.md "$REC" docs/human-author/x.md "$REC"
        docs/working/checkpoint-2026-10-02-y.md "$WORK" docs/working/plan-x.md "$WORK" docs/working/notes.md "$WORK"
        docs/working/plan-2026-10-01-xy.md "$WORK" docs/working/scratch/plan-2026-10-01-x.md "$WORK"
        docs/reviews/r-2026-10-01-x.md "$REV")
    pass=(scripts/other.sh scripts/cc-mod-check.sh.orig test/scripts/cc-mod-check.bats skills/x/helper.md skills/dev-cycle-x/a.md hooks/x.sh install.sh test/x.bats docs/guide.md docs/wt-only.md docs/thoughts/x.md
        workflows/x.md docs/working/plan-2026-10-01-x.md docs/working/Research-2026-10-01-x.md docs/working/test-strategy-2026-10-01-x.md)
    paths=(); for ((i = 0; i < ${#refuse[@]}; i += 2)); do paths+=("${refuse[i]}"); done
    floors "$s" M "${paths[@]}" "${pass[@]}"
    [ "$status" -eq 0 ] && [ -z "$stderr" ] || { echo "$output $stderr"; return 1; }
    for ((i = 0; i < ${#refuse[@]}; i += 2)); do want "${refuse[i]}" "${refuse[i+1]}"; done
    for p in "${pass[@]}"; do want "$p" -; done
    [ "${#lines[@]}" -eq $(( ${#paths[@]} + ${#pass[@]} )) ] || { echo "$output"; return 1; }
}

@test "floor: only an added review whose name ends with the full stem is the brief's own (T10, F23, F27, U2a4)" {
    s=2026-10-01-x
    floors "$s" A docs/reviews/code-review-2026-10-01-x.md docs/reviews/2026-10-01-x.md docs/reviews/r-2026-10-02-y.md \
        docs/reviews/r-2026-10-01-xy.md docs/reviews/2026-10-01-x-notes.md docs/reviews/sub/r-2026-10-01-x.md docs/reviews/x.md
    want docs/reviews/code-review-2026-10-01-x.md -
    want docs/reviews/2026-10-01-x.md -
    for p in docs/reviews/r-2026-10-02-y.md docs/reviews/r-2026-10-01-xy.md docs/reviews/2026-10-01-x-notes.md \
             docs/reviews/sub/r-2026-10-01-x.md docs/reviews/x.md; do want "$p" "$REV"; done
    # Modified or deleted, even its own name is a record; an empty stem owns nothing.
    floors "$s" D docs/reviews/code-review-2026-10-01-x.md
    want docs/reviews/code-review-2026-10-01-x.md "$REV"
    floors "" A docs/reviews/-.md docs/working/plan-.md
    want docs/reviews/-.md "$REV"
    want docs/working/plan-.md "$WORK"
}

@test "floor fails closed when main's walk fails, saying where, when main is not found by name, or a path cannot be lower-cased (U2a4; override rows 376, 424, 467)" {
    printf 'Rules: @docs/a.md\n' > CLAUDE.md && commit_all claude
    floors 2026-10-01-x M scripts/other.sh
    want scripts/other.sh -
    # IMPORTED_MAIN_WHY, worded: a checkout link at a name main lacks; a checkout file it cannot read.
    mkdir docs && ln -s ../CLAUDE.md docs/a.md; floors 2026-10-01-x M scripts/other.sh; rm docs/a.md
    want scripts/other.sh "$WALKFAIL: docs/a.md $LINKWHY"
    if [ "$(id -u)" -ne 0 ]; then
        echo x > docs/a.md && chmod 000 docs/a.md; floors 2026-10-01-x M scripts/other.sh; chmod 644 docs/a.md
        want scripts/other.sh "$WALKFAIL: docs/a.md $READWHY"
    fi
    rm -r docs
    # A failing tr: floor and --check-fix each refuse, and say why.
    mkdir -p "$BATS_TEST_TMPDIR/bin" docs && printf '#!/bin/sh\nexit 1\n' > "$BATS_TEST_TMPDIR/bin/tr" && chmod +x "$BATS_TEST_TMPDIR/bin/tr"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" floors 2026-10-01-x M scripts/other.sh
    want scripts/other.sh "the path could not be lower-cased"
    printf 'x\n' > docs/b.md && commit_all doc
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" run --separate-stderr bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-fix docs/b.md
    [ "$output" = "skip docs/b.md: the path could not be lower-cased; file it instead" ] || { echo "$output $stderr"; return 1; }
    # The instruction file's blob is missing from the object store.
    o="$(git rev-parse main:CLAUDE.md)"
    drop_loose "$o"
    floors 2026-10-01-x M scripts/other.sh docs/b.md
    for p in scripts/other.sh docs/b.md; do want "$p" "$WALKFAIL: CLAUDE.md $READWHY"; done
    # A name outside pathform's characters prints as ? (i1 security 1): a start whose blob is missing.
    git hash-object -w CLAUDE.md > /dev/null; mkdir 'a b' && printf 'y\n' > 'a b/CLAUDE.md' && commit_all crafted
    o="$(git rev-parse 'main:a b/CLAUDE.md')"; drop_loose "$o"
    floors 2026-10-01-x M scripts/other.sh
    want scripts/other.sh "$WALKFAIL: ? $READWHY"
    # No default branch found by name: nothing is read, everything refuses.
    git checkout -q -b trunk && git branch -q -D main
    floors 2026-10-01-x M scripts/other.sh
    want scripts/other.sh "$WALKFAIL: the default branch was not found by name"
    # An unset ROOT_REAL exits 1 before any read (i1 A1).
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; floor docs/x.md x M docs/x.md; echo reached' _ "$LIB"
    [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"ROOT_REAL is not set"* ]] || { echo "$status $output $stderr"; return 1; }
}

@test "floor refuses a path below a start file's name or an imported .md name, as a directory there keeps the file from being created (U2c1 i1 security 1, U2c2 i1 security 3)" {
    printf 'see @docs/new.md\n' > AGENTS.md && commit_all imp
    floors 2026-10-01-x A src/CLAUDE.md/n.txt docs/Agents.local.md/a/b skills/x/skill.md/y src/claude.mdx/n.txt docs/new.md/n.txt docs/x.txt docs/ne/x.txt
    for p in src/CLAUDE.md/n.txt docs/Agents.local.md/a/b skills/x/skill.md/y docs/new.md/n.txt; do want "$p" "a path below the name of an instruction or prompt file, or of a .md file one imports with @"; done
    # A path below an imported name that is no .md name is not refused (docs/x.txt, docs/ne/x.txt).
    for p in src/claude.mdx/n.txt docs/x.txt docs/ne/x.txt; do want "$p" -; done
}

@test "floor given the lowered path forks no lower, and a cached walk no root check (U2c1 final performance 1)" {
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"
    for b in tr pwd; do printf '#!/bin/sh\necho %s >> "%s/calls"\nexit 1\n' "$b" "$BATS_TEST_TMPDIR" > "$S/$b"; chmod +x "$S/$b"; done
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        floor docs/a.md x M docs/a.md || echo "a: -"; PATH="$2:$PATH"; enable -n pwd
        floor docs/b.md x M docs/b.md || echo "b: -"; floor Docs/C.md x M Docs/C.md && echo "C: $(floor_why "$FLOOR_WHY")"' _ "$LIB" "$S"
    [ "$output" = "a: -
b: -
C: the path could not be lower-cased" ] && [ ! -e "$BATS_TEST_TMPDIR/calls" ] || { echo "$output $stderr"; cat "$BATS_TEST_TMPDIR/calls"; return 1; }
}

@test "check_fix, floor and --cycle-diff share one read-as-truth rule: all refuse docs/failure-patterns.md and its old path, and pass other docs/thoughts/ notes (U2a4; override rows 204, 322, 348; brief 2026-10-31-failure-patterns-out-of-thoughts)" {
    run --separate-stderr env LC_ALL=C bash -c 'source "$1"; shift
        for p in "$@"; do if truthrule "$p"; then echo "$p: $TRUTH_WHY"; else echo "$p: -"; fi; done' _ "$LIB" \
        claude.md docs/x/skill.md .claude/commands/c.md .envrc docs/x/.y docs/roadmap.md docs/dev-cycle.md docs/constraints.md \
        docs/decisions/1.md docs/human-author/a.md docs/failure-patterns.md docs/thoughts/failure-patterns.md docs/thoughts/t.md docs/guide.md Docs/Constraints.md \
        docs/working/weekly/2026-11-13.md docs/working/weekly/notes.md
    [ "$output" = "claude.md: instr
docs/x/skill.md: instr
.claude/commands/c.md: instr
.envrc: dot
docs/x/.y: dot
docs/roadmap.md: cycle
docs/dev-cycle.md: settings
docs/constraints.md: user
docs/decisions/1.md: record
docs/human-author/a.md: record
docs/failure-patterns.md: record
docs/thoughts/failure-patterns.md: record
docs/thoughts/t.md: -
docs/guide.md: -
Docs/Constraints.md: case
docs/working/weekly/2026-11-13.md: cycle
docs/working/weekly/notes.md: -" ] || { echo "$output $stderr"; return 1; }
    mkdir -p docs/thoughts && printf 'x\n' > docs/thoughts/t.md && commit_all thoughts
    run --separate-stderr bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-fix docs/thoughts/t.md
    [ "$output" = "ok docs/thoughts/t.md" ] || { echo "$output $stderr"; return 1; }
    printf 'x\n' > docs/failure-patterns.md && commit_all library
    run --separate-stderr bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-fix docs/failure-patterns.md
    [[ "$output" == "skip docs/failure-patterns.md: in-cycle fixes edit only"*"failure-patterns.md"* ]] || { echo "$output $stderr"; return 1; }
    floors 2026-10-01-x M docs/thoughts/t.md docs/failure-patterns.md
    want docs/thoughts/t.md -; want docs/failure-patterns.md "$REC"
}


@test "floor sets a word, which floor_why words; a failed walk's TRUTH_WHERE says where, for both walks (rows 472, 630, 634, U3a3)" {
    ln -s missing.md AGENTS.md && commit_all link-start
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        floor scripts/build-loop.sh x M && echo "[$FLOOR_WHY] $(floor_why "$FLOOR_WHY")"
        floor docs/a.md x M && echo "[$FLOOR_WHY] $(floor_why "$FLOOR_WHY")"
        truthwalk tree docs/a.md && echo "tree [$TRUTH_WHY] $TRUTH_WHERE"' _ "$LIB"
    R="AGENTS.md $LINKWHY"
    [ "$output" = "[gate] $GATE
[walk] $WALKFAIL: $R
tree [walk] $R" ] || { echo "$output $stderr"; return 1; }
}

@test "truthwalk empties TRUTH_WHY when it does not refuse; import_reset makes the next floor walk again (U2a4 i1 api-consistency 1, architecture F1)" {
    printf 'see @docs/a.md\n' > CLAUDE.md && commit_all claude
    run --separate-stderr env LC_ALL=C bash -c 'set -euo pipefail; source "$1"; resolve_main; ROOT_REAL="$(pwd -P)"
        truthwalk main docs/b.md || echo "b: [$TRUTH_WHY]"
        truthwalk main docs/a.md && echo "a: [$TRUTH_WHY]"
        printf "see @docs/c.md\n" > CLAUDE.local.md
        floor docs/c.md x M || echo "c cached: -"
        import_reset; floor docs/c.md x M && echo "c: $(floor_why "$FLOOR_WHY")"' _ "$LIB"
    [ "$output" = "b: []
a: [imported]
c cached: -
c: $IMP" ] || { echo "$output $stderr"; return 1; }
}

# chk ARG...: run build-loop.sh --check. show: what a failed --check test prints,
# the history included (the plan's test spec; row 223).
chk() { run --separate-stderr bash "$BL" --check "$@"; unrubric; }
show() { echo "status $status"; echo "$output"; echo "$stderr"; git -c log.date=default log --oneline --graph --all; }
# gated BRANCH: brief x, open and naming BRANCH (B is its path), and BRANCH with one commit.
gated() { brief x "Status: open" "Branch: $1"; work "$1"; }

@test "--check: a clean merge is ok with the tip and the merged tree; main's later commits are merged, not judged; a conflict refuses (T16, U2b1a)" {
    gated feat/x; t="$(git rev-parse feat/x)"
    echo m > main.txt && commit_all "main moves on"
    chk "$B"
    [ "$status" -eq 0 ] && [ "$output" = "ok $B $t $(git merge-tree --write-tree main feat/x)
path $B A work-feat-x.txt" ] && [ -z "$stderr" ] || { show; return 1; }
    echo clash > work-feat-x.txt && commit_all clash
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch" ] || { show; return 1; }
}

@test "--check's merge reads no checkout attributes: an untracked .gitattributes, or one planted in .git, cannot turn a conflict into a union merge (U2b1a)" {
    gated feat/x
    echo clash > work-feat-x.txt && commit_all clash
    printf '* merge=union\n' > .gitattributes
    printf '* merge=union\n' > .git/.gitattributes
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch" ] || { show; return 1; }
}

# The gate's union merge of the override log (brief 2026-12-01-gate-merge-union-override-log).
# OL: the log's path. olog BRANCH TEXT: BRANCH commits OL holding TEXT (printf %b); back on main.
# ubase: main holds OL as "# log | a | | b |", then gated feat/x. ok_log WANT: --check is ok
# and its merged tree holds OL (or PATH, ok_log WANT PATH) as WANT. union_refused WHY: refused as a conflict naming WHY.
OL=docs/reviews/override-log.md
olog() { git checkout -q "$1" && mkdir -p docs/reviews && printf '%b' "$2" > "$OL" && commit_all "log on $1" && git checkout -q main; }
ubase() { olog main '# log\n| a |\n| b |\n'; gated feat/x; }
ok_log() {
    chk "$B"; local t="${lines[0]##* }"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "ok $B $(git rev-parse feat/x) $t" ] && [ -z "$stderr" ] \
        && [ "$(git cat-file -p "$t:${2:-$OL}")" = "$(printf '%b' "$1")" ] || { echo "want: $1"; show; return 1; }
}
union_refused() { chk "$B"; [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch${1:+ ($1)}" ] || { echo "want: $1"; show; return 1; }; }
NOTINS="$OL: a side removes or changes a line; only inserted lines union-merge"

@test "--check union-merges the override log when both sides append rows at its end: main's rows first; a plain merge conflicts there (union 1)" {
    ubase; olog feat/x '# log\n| a |\n| b |\n| B1 |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    run git merge-tree --write-tree main feat/x; [ "$status" -eq 1 ] || { echo "the plain merge does not conflict"; show; return 1; }
    ok_log '# log\n| a |\n| b |\n| A1 |\n| B1 |'
}

@test "--check's merge is unchanged where the plain merge is clean: a row at the top and one at the end (union 2)" {
    ubase; olog feat/x '# log\n| B1 |\n| a |\n| b |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    ok_log '# log\n| B1 |\n| a |\n| b |\n| A1 |'
    [ "${lines[0]##* }" = "$(git merge-tree --write-tree main feat/x)" ] || { show; return 1; }
}

@test "--check union-merges rows both sides insert at the top of the override log, main's first (union 3)" {
    ubase; olog feat/x '# log\n| B1 |\n| B2 |\n| a |\n| b |\n'; olog main '# log\n| A1 |\n| a |\n| b |\n'
    ok_log '# log\n| A1 |\n| B1 |\n| B2 |\n| a |\n| b |'
}

@test "--check refuses a union of the override log where a side edits or removes a row, deletes the file, or where a caller's merge.union.driver drops a line, naming the path (union 4)" {
    ubase; olog feat/x '# log\n| a-E |\n| b |\n'; olog main '# log\n| a-C |\n| b |\n'
    union_refused "$NOTINS"
    # One side deletes row a and appends, the other appends (plain merge conflicts at the end).
    olog feat/x '# log\n| b |\n| B1 |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    union_refused "$NOTINS"
    # The branch deletes the file while main appends: a modify/delete conflict.
    git checkout -q feat/x && git rm -q "$OL" && commit_all "rm log" && git checkout -q main
    union_refused "$OL: a side adds, deletes or retypes it; only a regular file both sides edit union-merges"
    # Insertions only on both sides, but a driver from the caller's git config writes the merged file.
    git checkout -q feat/x && olog feat/x '# log\n| a |\n| b |\n| B1 |\n'
    run --separate-stderr env GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=merge.union.driver GIT_CONFIG_VALUE_0='printf X > %A' bash "$BL" --check "$B"; unrubric
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch ($OL: its union merge drops or changes a line of a side)" ] || { show; return 1; }
}

@test "--check union-merges only the gate's own list: a branch's .gitattributes naming another file merge=union leaves that file's conflict (union 5)" {
    ubase; git checkout -q feat/x && printf 'x\n' > other.txt && printf 'other.txt merge=union\n%s merge=union\n' "$OL" > .gitattributes && commit_all attrs && git checkout -q main
    printf 'x\n' > other.txt && commit_all other
    git checkout -q feat/x && printf 'x\nB\n' > other.txt && commit_all b && git checkout -q main && printf 'x\nA\n' > other.txt && commit_all a
    union_refused ""
}

@test "--check refuses a union of the override log where an unlisted path also conflicts, with today's line (union 6)" {
    ubase; olog feat/x '# log\n| a |\n| b |\n| B1 |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    git checkout -q feat/x && echo clashB > work-feat-x.txt && commit_all clashB && git checkout -q main && echo clashA > work-feat-x.txt && commit_all clashA
    union_refused ""
}

@test "--check refuses with today's line where a conflict merge-tree lists no path for sits beside the override log's: a split directory rename (union 6)" {
    olog main '# log\n| a |\n| b |\n'; mkdir a && echo x > a/x && echo y > a/y && commit_all dirs; gated feat/x
    git checkout -q feat/x && mkdir b c && git mv a/x b/x && git mv a/y c/y && commit_all split && git checkout -q main && echo z > a/z && commit_all az
    olog feat/x '# log\n| a |\n| b |\n| B1 |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    run git merge-tree --write-tree --name-only --no-messages main feat/x
    [ "$status" -eq 1 ] && [ "$(printf '%s\n' "$output" | tail -n +2 | grep -v '^$' | sort -u)" = "$OL" ] || { echo "the split is not a conflict that lists no path"; show; return 1; }
    union_refused ""
}

@test "--check refuses a union of the override log where the two have more than one merge base (union 6)" {
    # Criss-cross: main and feat/x each merge the other's commit, then both append.
    ubase; echo m > m.txt && commit_all m1; m1="$(git rev-parse main)"; s1="$(git rev-parse feat/x)"
    tr="$(git merge-tree --write-tree "$m1" "$s1")"
    tip main m2 "$tr" "$m1" "$s1"; tip feat/x s2 "$tr" "$s1" "$m1"; git checkout -q -f main
    [ "$(git merge-base --all main feat/x | wc -l)" -eq 2 ] || { echo "not criss-cross"; show; return 1; }
    olog feat/x '# log\n| a |\n| b |\n| B1 |\n'; olog main '# log\n| a |\n| b |\n| A1 |\n'
    union_refused "$OL: the merge has more than one merge base; only a single-base merge union-merges"
}

# The failure-pattern library joins the union (brief 2026-12-02-gate-union-failure-patterns).
# flog BRANCH TEXT: BRANCH commits the library holding TEXT; back on main. fbase: main holds
# two entries, then gated feat/x. FPL is set with the library's gap cases below.
flog() { git checkout -q "$1" && mkdir -p docs && printf '%b' "$2" > "$FPL" && commit_all "lib on $1" && git checkout -q main; }
fbase() { flog main '# lib\n- **FP-001** a\n- **FP-002** b\n'; gated feat/x; }

@test "--check union-merges failure-pattern entries both sides append at the library's end, main's first (union 8)" {
    fbase; flog feat/x '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-004** x\n'; flog main '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n'
    run git merge-tree --write-tree main feat/x; [ "$status" -eq 1 ] || { echo "the plain merge does not conflict"; show; return 1; }
    ok_log '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n- **FP-004** x' "$FPL"
}

@test "--check refuses a union of the library where a side changes an entry, naming the path (union 9)" {
    fbase; flog feat/x '# lib\n- **FP-001** a\n- **FP-003** b\n- **FP-004** x\n'; flog main '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n'
    union_refused "$FPL: a side removes or changes a line; only inserted lines union-merge"
}

@test "--check union-merges two sides taking one entry number, then refuses it as a duplicate the merge adds (union 10)" {
    fbase; flog feat/x '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** x\n'; flog main '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n'
    fpref 1 "the merge of feat/x holds FP-003 2 times in $FPL (renumber the branch's entry)"
}

@test "--check refuses a union where the branch inserts a line naming FP-NNN that is no library entry fp_nums counts, as not in the entry form (union 11, F7)" {
    fbase; flog main '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n'
    for l in '- **FP-003:** x' '  - **FP-003** x' '* **FP-003** x' 'see FP-003 x'; do
        flog feat/x "# lib\n- **FP-001** a\n- **FP-002** b\n$l\n"
        union_refused "$FPL: the branch inserts a line naming FP-NNN that is not in the library's entry form, a line starting \"- **FP-NNN**\"; only entry lines union-merge" || { echo "line: $l"; return 1; }
    done
    # An entry beside such a line in the same insertion refuses too; the entry form alone, CR included, passes.
    flog feat/x '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-004** x\n- **FP-005:** y\n'
    union_refused "$FPL: the branch inserts a line naming FP-NNN that is not in the library's entry form, a line starting \"- **FP-NNN**\"; only entry lines union-merge"
    flog feat/x '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-004** x see FP-001\r\n'
    ok_log '# lib\n- **FP-001** a\n- **FP-002** b\n- **FP-003** m\n- **FP-004** x see FP-001\r' "$FPL"
}

@test "--check --expect: the tip's full id passes in either order; a stale id refuses; a short id, a name, HEAD, upper case, no value, a second --expect or two briefs are usage errors (T17, U2b1a)" {
    gated feat/x; t="$(git rev-parse feat/x)"; m="$(git rev-parse main)"
    for args in "$B --expect $t" "--expect $t $B"; do
        # shellcheck disable=SC2086  # split on purpose: two argument orders
        chk $args
        [ "$status" -eq 0 ] && [[ "$output" == "ok $B $t "* ]] || { show; return 1; }
    done
    chk "$B" --expect "$m"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the tip of feat/x is $t, not the expected $m" ] || { show; return 1; }
    for e in "${t:0:12}" feat/x HEAD "$(printf '%s' "$t" | tr abcdef ABCDEF)"; do
        chk "$B" --expect "$e"
        [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"full 40- or 64-hex commit id"* ]] || { show; return 1; }
    done
    for args in "$B --expect" "$B --expect $t --expect $t" "$B $B --expect $t" "--expect $t"; do
        # shellcheck disable=SC2086
        chk $args
        [ "$status" -eq 1 ] && [ -z "$output" ] && [[ "$stderr" == *"usage:"* ]] || { echo "args: $args"; show; return 1; }
    done
}

@test "--check refuses a brief done, dropped or new on main, a branch absent or not ahead; skips what --status skips; answers each brief and exits 2 on any refusal (T18, F31, U2b1a)" {
    for st in 'done' dropped; do
        brief "$st" "Status: $st" "Branch: feat/$st"; work "feat/$st"
        chk "$B"
        [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the brief is $st on the default branch; only an open brief merges" ] || { show; return 1; }
    done
    chk docs/working/briefs/2026-10-01-new.md
    [ "$status" -eq 2 ] && [ "$output" = "refuse docs/working/briefs/2026-10-01-new.md: the brief is new on the default branch; only an open brief merges" ] || { show; return 1; }
    brief gone "Status: open" "Branch: feat/gone"; gone="$B"
    brief level "Status: open" "Branch: feat/level"; level="$B"; git branch feat/level main
    gated feat/x; x="$B"
    chk "$gone" "$level" "$x"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $gone: its branch feat/gone does not exist
refuse $level: its branch feat/level has no commit the default branch lacks
ok $x $(git rev-parse feat/x) $(git merge-tree --write-tree main feat/x)
path $x A work-feat-x.txt" ] || { show; return 1; }
    brief twin "Status: open" "Branch: Feat/X"
    chk "$x"
    [ "$status" -eq 2 ] && [ "$output" = "skip $x: another open brief on the default branch names the same branch (compared ignoring case)" ] || { show; return 1; }
}

@test "--check's state gate refuses a shallow clone, before reading any brief; other planted-looking state passes (T26, U2b1a; brief 2026-11-01-relax-gate-git-state)" {
    gated feat/x
    printf '* merge=union\n' > .git/info/attributes
    git rev-parse main > .git/info/grafts
    echo "$BATS_TEST_TMPDIR/elsewhere" > .git/objects/info/alternates; mkdir -p "$BATS_TEST_TMPDIR/elsewhere"
    git replace "$(git rev-parse main)" "$(git rev-parse feat/x)"
    git config merge.x.driver true; git config diff.x.textconv cat; git config hook.x.command true
    chk "$B"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] || { show; return 1; }
    git rev-parse main > .git/shallow
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state shallow: a shallow clone, whose history the gate cannot read whole" ] || { show; return 1; }
    # A shallow file that is empty is no shallow clone.
    : > .git/shallow; chk "$B"; [ "$status" -eq 0 ] || { show; return 1; }
}

@test "under a broken log.* config the brief and branch reads skip instead of reading LOOP or DATE wrong (row 307, U2b1a1)" {
    gated feat/x; tip feat/x "handoff: ready"
    # Not log.date: git_harden's log.date pair overrides it (row 505); a bad boolean still stops git log.
    git config log.abbrevCommit bogus
    run --separate-stderr bash "$BL" --status "$B"
    [ "$status" -eq 0 ] && [ "$output" = "skip $B: Branch: its commit count or date could not be read" ] || { show; return 1; }
    run --separate-stderr bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-branch feat/x
    [ "$status" -eq 0 ] && [ "$output" = "skip feat/x: its commit count or date could not be read" ] || { show; return 1; }
}

@test "build-loop.sh and the reader lib never push (T20, U2b1a)" {
    run grep -nwi push "$BL" "$LIB"
    [ "$status" -eq 1 ] || { echo "$output"; return 1; }
}

@test "--check refuses a partial clone before any object is read: a promisor remote's upload-pack never runs for a missing object (R1, U2b1a i1)" {
    gated feat/x
    # A lazy fetch of a missing blob would run the promisor remote's upload-pack, so it leaves a mark.
    git config remote.origin.url "$BATS_TEST_TMPDIR/nowhere"
    git config remote.origin.uploadpack "touch $BATS_TEST_TMPDIR/fetched; git-upload-pack"
    git config remote.origin.promisor true
    git config extensions.partialClone origin
    # main's tip commit: resolve_main reads it, so the gate must run before resolve_main.
    o="$(git rev-parse main)"; drop_loose "$o"
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state remote.origin.promisor: set in config, a partial clone, whose missing objects the gate cannot read
refuse state extensions.partialclone: set in config, a partial clone, whose missing objects the gate cannot read" ] || { echo "$status $output $stderr"; return 1; }
    [ ! -e "$BATS_TEST_TMPDIR/fetched" ] || { echo "upload-pack ran"; return 1; }
    # A promisor key in this worktree's config.worktree refuses too.
    git config --unset remote.origin.promisor; git config --unset extensions.partialClone
    git config extensions.worktreeConfig true && git config --worktree remote.origin.promisor true
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state remote.origin.promisor: set in config.worktree, a partial clone, whose missing objects the gate cannot read" ] || { echo "$status $output $stderr"; return 1; }
}

@test "every git call --check makes carries git_harden's config pairs (core.hooksPath=/dev/null among them), no global or system config and no transport (T26, A4, U2b1a i1, i2, A17)" {
    gated feat/x
    # A shim ahead of git logs each call's config pairs, then runs the real git.
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"; real="$(command -v git)"
    printf '#!/bin/bash\nl=""; for ((i = 0; i < ${GIT_CONFIG_COUNT:-0}; i++)); do k="GIT_CONFIG_KEY_$i"; v="GIT_CONFIG_VALUE_$i"; l+=" ${!k}=${!v}"; done\necho "$l G=$GIT_CONFIG_GLOBAL P=$GIT_ALLOW_PROTOCOL S=$GIT_CONFIG_NOSYSTEM" >> "%s/calls"\nexec "%s" "$@"\n' "$BATS_TEST_TMPDIR" "$real" > "$S/git"
    chmod +x "$S/git"
    # The fixture sets GIT_CONFIG_NOSYSTEM; unset, so the script's own setting is what the log shows (A17).
    unset GIT_CONFIG_NOSYSTEM
    PATH="$S:$PATH" chk "$B"
    [ "$status" -eq 0 ] && [[ "$output" == "ok $B "* ]] || { show; return 1; }
    n="$(wc -l < "$BATS_TEST_TMPDIR/calls")"; [ "$n" -gt 10 ] || { echo "only $n calls logged"; return 1; }
    # HARDEN from the lib itself, so a key added there is checked here too.
    for kv in $(bash -c 'source "$1"; echo "${HARDEN[*]}"' _ "$REPO_ROOT/scripts/lib/dev-cycle-read.sh") G=/dev/null P=none S=1; do
        ! grep -v -- " $kv" "$BATS_TEST_TMPDIR/calls" || { echo "a call without $kv"; return 1; }
    done
}

@test "--status runs no repo-local textconv driver while it finds a brief's Status commit (C3, U2b1a i1)" {
    gated feat/x
    git config diff.x.textconv "touch $BATS_TEST_TMPDIR/textconv-ran; cat"
    printf '*.md diff=x\n' > .gitattributes
    run --separate-stderr bash "$BL" --status "$B"
    [ "$status" -eq 0 ] && [[ "$output" == "ok $B open "* ]] || { show; return 1; }
    [ ! -e "$BATS_TEST_TMPDIR/textconv-ran" ] || { echo "textconv ran"; return 1; }
}

@test "--check's merge opens no submodule repository: a promisor one under .git/modules never fetches, and the moved gitlink is a conflict (U2b1a i2)" {
    gated feat/x
    s1="$(printf '%040d' 0 | tr 0 a)"; s2="${s1//a/b}"; s3="${s1//a/c}"
    printf '[submodule "sm"]\n\tpath = sub\n\turl = ./nowhere\n' > .gitmodules
    # Not commit_all: add -A would drop the gitlink, which has no directory (R9).
    git add .gitmodules; git update-index --add --cacheinfo "160000,$s1,sub"; git commit -q -m sub1
    git checkout -q feat/x; git merge -q main -m m1; git update-index --add --cacheinfo "160000,$s2,sub"; git commit -q -m sub2; git checkout -q main
    git update-index --add --cacheinfo "160000,$s3,sub"; git commit -q -m sub3
    git init -q --bare .git/modules/sm
    git -C .git/modules/sm config remote.origin.url "$BATS_TEST_TMPDIR/nowhere"
    git -C .git/modules/sm config remote.origin.uploadpack "touch $BATS_TEST_TMPDIR/fetched; git-upload-pack"
    git -C .git/modules/sm config remote.origin.promisor true
    git -C .git/modules/sm config extensions.partialClone origin
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch" ] || { show; return 1; }
    [ ! -e "$BATS_TEST_TMPDIR/fetched" ] || { echo "upload-pack ran"; return 1; }
}

@test "--check merges in a SHA-256 repository: TIP and TREE are 64-hex (U2b1a i2)" {
    rm -rf .git && git init -q -b main --object-format=sha256 && git commit -q --allow-empty -m initial
    gated feat/x; t="$(git rev-parse feat/x)"
    chk "$B" --expect "$t"
    [ "$status" -eq 0 ] && [ "$output" = "ok $B $t $(git merge-tree --write-tree main feat/x)
path $B A work-feat-x.txt" ] && [ "${#t}" -eq 64 ] || { show; return 1; }
    git repack -adq; chk "$B"; [ "$status" -eq 0 ] || { show; return 1; }
}

@test "--status runs no gpg.program for a signed brief commit and prints only a full commit id (U2b1a1 final security F1)" {
    brief x "Status: open" "Branch: feat/x"
    # main's tip, re-signed: a gpgsig header makes log.showSignature call gpg.program. The header goes after
    # committer, where git writes it: git 2.55's hash-object fscks the object and refuses one placed before author.
    c="$(git cat-file commit main | awk '/^committer / { print; print "gpgsig -----BEGIN PGP SIGNATURE-----"; print " x"; print " -----END PGP SIGNATURE-----"; next } { print }' | git hash-object -t commit -w --stdin)"
    git update-ref refs/heads/main "$c"
    printf '#!/bin/sh\ntouch "%s/gpg-ran"; echo INJECTED\n' "$BATS_TEST_TMPDIR" > "$BATS_TEST_TMPDIR/gpg"; chmod +x "$BATS_TEST_TMPDIR/gpg"
    git config log.showSignature true; git config gpg.program "$BATS_TEST_TMPDIR/gpg"
    run --separate-stderr bash "$BL" --status "$B"
    [ "$status" -eq 0 ] && [ "$output" = "ok $B open review feat/x absent - - 0" ] || { show; return 1; }
    run --separate-stderr bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-brief "$B"
    [ "$output" = "ok $B open $c" ] || { show; return 1; }
    [ ! -e "$BATS_TEST_TMPDIR/gpg-ran" ] || { echo "gpg.program ran"; return 1; }
}

# onx SNIPPET: feat/x rebuilt from main with one commit holding what SNIPPET
# (shell code, run on feat/x) changes.
onx() { git checkout -q -B feat/x main && eval "$1" && commit_all onx && git checkout -q main; }
# has LINE: the --check output holds exactly LINE.
has() { printf '%s\n' "$output" | grep -qxF -- "$1" || { echo "want: $1"; show; return 1; }; }
NOWN="one of the dev cycle's own files"
NUSER="the user's constraints doc, which every loop prompt carries"
NFORM="not an allowed path form for a self-merge (letters, digits and . _ - / only; no leading - or /; no empty, . or .. part; no part starting .git)"
NMODE="a symlink, gitlink or other non-file entry on one side (a self-merge lands only modes 100644 and 100755)"
NANY="not a path a checkout can hold (a control character, an empty, . or .. part, or a .git part)"
# nref K N: the verdict line refusing K of N changed paths in the merge of feat/x into main.
nref() { echo "refuse $B: $1 of $2 changed paths refused in the merge of $(git rev-parse feat/x) (tree $(git merge-tree --write-tree main feat/x))"; }
NBRIEF="this brief: only its first Status: line outside a fence may change, from open to done"

@test "--check lists every changed path and refuses the dev cycle's own files, other briefs and the constraints doc in any case; other paths pass (T14, F2, F12, F54, U2b1b)" {
    brief other "Status: open" "Branch: feat/o"; o="$B"
    mkdir -p docs/working && echo r > docs/roadmap.md && commit_all roadmap
    gated feat/x
    fs=(docs/roadmap.md docs/working/questions.md docs/working/questions-archive.md docs/working/idea-log.md
        docs/working/cycles/cycle-2026-10-01.md docs/working/cycles/notes.md docs/dev-cycle.md "$o"
        docs/working/briefs/2026-10-02-new.md docs/working/briefs/closed/x Docs/Roadmap.md docs/Dev-Cycle.md docs/working/Questions.md
        docs/working/watching.md docs/working/roadmap-from-questions.md docs/working/weekly/2026-10-02.md)
    onx 'mkdir -p docs/working/briefs/closed docs/working/cycles docs/working/weekly Docs; for f in "${fs[@]}" docs/constraints.md docs/CONSTRAINTS.md docs/ok.md; do echo x > "$f"; done'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 18 19)" ] && [ "${#lines[@]}" -eq 20 ] || { show; return 1; }
    has "deny $B M docs/roadmap.md: $NOWN"
    for f in "${fs[@]:1}"; do [[ "$f" == "$o" ]] && m=M || m=A; has "deny $B $m $f: $NOWN"; done
    has "deny $B A docs/constraints.md: $NUSER"; has "deny $B A docs/CONSTRAINTS.md: $NUSER"
    has "path $B A docs/ok.md"
    # The paths come in diff-tree order, after the verdict.
    [ "${lines[1]}" = "deny $B A Docs/Roadmap.md: $NOWN" ] && [ "${lines[18]}" = "deny $B A docs/working/watching.md: $NOWN" ] || { show; return 1; }
    # A branch whose changes main already holds merges to main's own tree: ok, no path line.
    onx 'echo x > docs/ok.md'; git checkout -q -B main feat/x; git checkout -q -B feat/x main; git commit -q --allow-empty -m e; git checkout -q main
    chk "$B"
    [ "$status" -eq 0 ] && [ "${#lines[@]}" -eq 1 ] && [[ "${lines[0]}" == "ok $B "* ]] || { show; return 1; }
}

@test "--check: the brief's own file may change only its first Status: line outside a fence, open to done (T15, F13, U2b1b)" {
    brief x '```' 'Status: open' '```' 'Status: open' 'Branch: feat/x'
    printf 'Status: open\r\nBranch: feat/c\n' > docs/working/briefs/2026-10-01-crlf.md && cp "$RD" docs/working/research-2026-10-01-crlf.md && commit_all crlf
    # Lines: 1 title, 2 blank, 3-5 a fence holding a Status line, 6 the Status line, 7 Branch.
    onx 'sed -i "6s/open/done/" "$B"'
    chk "$B"
    [ "$status" -eq 0 ] && [ "${lines[1]}" = "path $B M $B" ] && [ "${#lines[@]}" -eq 2 ] || { show; return 1; }
    for s in 'sed -i "4s/open/done/" "$B"' 'sed -i "6s/open/dropped/" "$B"' 'sed -i "6s/open/done/" "$B"; echo "Paths: docs/" >> "$B"' \
             'sed -i "6s/open/done/" "$B"; chmod +x "$B"' 'sed -i "6s/open/done/" "$B"; echo "" >> "$B"'; do
        onx "$s"
        chk "$B"
        [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 1 1)" ] && has "deny $B M $B: $NBRIEF" || { echo "snippet: $s"; return 1; }
    done
    onx 'mkdir -p docs/working/briefs/closed; git mv "$B" docs/working/briefs/closed/'
    chk "$B"
    [ "$status" -eq 2 ] && has "deny $B D $B: $NBRIEF" && has "deny $B A docs/working/briefs/closed/2026-10-01-x.md: $NOWN" || return 1
    # A CRLF brief keeps its CR: only "Status: done\r" matches.
    c=docs/working/briefs/2026-10-01-crlf.md
    git checkout -q -B feat/c main; printf 'Status: done\r\nBranch: feat/c\n' > "$c"; commit_all c; git checkout -q main
    chk "$c"
    [ "$status" -eq 0 ] && [ "${lines[1]}" = "path $c M $c" ] || { show; return 1; }
}

@test "--check: a rename is its two sides, so moving a cycle file out refuses its old path (T11, F6, U2b1b)" {
    mkdir -p docs && echo r > docs/roadmap.md && commit_all roadmap
    gated feat/x
    onx 'git mv docs/roadmap.md docs/x.md'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 1 2)" ] || { show; return 1; }
    has "deny $B D docs/roadmap.md: $NOWN"; has "path $B A docs/x.md"
}

@test "--check refuses a self-merge's symlink or gitlink on either side, though submodule ignore=all is set, and passes an exec bit; a review brief's pass (T12, F7, A16, U2b1b; brief 2026-11-02-relax-grammar-and-loop-prompt G40)" {
    mkdir -p scripts && echo a > f.txt && echo b > g.txt && echo s > scripts/x.sh
    # ignore = all in .gitmodules and the repo config: diff-tree in the real repository without
    # --ignore-submodules=none would hide gl (A16). The gate repository and the flag each suffice, so this pins them together.
    printf '[submodule "gl"]\n\tpath = gl\n\turl = ./x\n\tignore = all\n[submodule "og"]\n\tpath = og\n\turl = ./x\n\tignore = all\n' > .gitmodules
    commit_all files; git config submodule.gl.ignore all; git config submodule.og.ignore all
    ln -s f.txt was-link && commit_all link
    gated feat/x
    git update-index --add --cacheinfo "160000,$(git rev-parse main),og"; git commit -q -m old-gitlink
    onx 'git rm -q --cached og; rmdir og 2>/dev/null || true; echo f > og; ln -s f.txt link; rm g.txt; ln -s f.txt g.txt; rm was-link; echo w > was-link; chmod +x scripts/x.sh; echo n > scripts/n.sh; chmod +x scripts/n.sh'
    git checkout -q feat/x; git update-index --add --cacheinfo "160000,$(git rev-parse main),gl"; git commit -q -m gitlink; git checkout -q main
    # Review: the owner reviews the branch, so the mode rule is off.
    chk "$B"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ "${#lines[@]}" -eq 8 ] || { show; return 1; }
    for p in "T g.txt (symlink)" "A gl (gitlink)" "A link (symlink)" "T og" "T was-link" "A scripts/n.sh" "M scripts/x.sh"; do has "path $B $p"; done
    # Self-merge: the mode rule holds (the two plain files fall to the allowlist).
    smb "Paths: scripts/"
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 5 7)" ] || { show; return 1; }
    for p in "T g.txt (symlink)" "A gl (gitlink)" "A link (symlink)" "T og" "T was-link"; do has "deny $B $p: $NMODE"; done
    has "path $B A scripts/n.sh"; has "path $B M scripts/x.sh"
}

@test "--check refuses a self-merge's changed path pathform refuses; a review brief's only a control character; it prints only a name in pathform's set (T13, F17, U2b1b; brief 2026-11-02-relax-grammar-and-loop-prompt G39)" {
    gated feat/x
    onx 'mkdir -p .github; echo x > .github/w.yml; echo x > .gitignore; echo x > "a b.md"; echo x > "$(printf "caf\xc3\xa9.md")"; echo x > "$(printf "n\nl.md")"; echo x > "$(printf "t\tb.md")"; echo x > "$(printf "d\177l.md")"; echo x > ./-x.md'
    # Review: .git* parts and other characters pass; a newline, tab or DEL is refused.
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 3 8)" ] && [ "${#lines[@]}" -eq 9 ] || { show; return 1; }
    has "path $B A -x.md"; has "path $B A .github/w.yml"; has "path $B A .gitignore"
    [ "$(printf '%s\n' "$output" | grep -cxF "path $B A ?")" -eq 2 ] && [ "$(printf '%s\n' "$output" | grep -cxF "deny $B A ?: $NANY")" -eq 3 ] || { show; return 1; }
    # Self-merge: pathform's rule holds.
    smb "Paths: none"
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 8 8)" ] && [ "${#lines[@]}" -eq 9 ] || { show; return 1; }
    has "deny $B A -x.md: $NFORM"; has "deny $B A .github/w.yml: $NFORM"; has "deny $B A .gitignore: $NFORM"
    [ "$(printf '%s\n' "$output" | grep -cxF "deny $B A ?: $NFORM")" -eq 5 ] || { show; return 1; }
    # A .git part in any case, at any depth, refuses under review too (built as a tree: git's index refuses one).
    brief x "Status: open" "Branch: feat/x"
    b="$(printf 'x\n' | git hash-object -w --stdin)"; t="$(printf '100644 blob %s\tx\n' "$b" | git mktree)"
    t="$(printf '040000 tree %s\t.GIT\n' "$t" | git mktree)"; t="$(printf '040000 tree %s\tsub\n' "$t" | git mktree)"
    t="$(git ls-tree main | cat - <(printf '040000 tree %s\tdeep\n' "$t") | git mktree)"
    git update-ref refs/heads/feat/x "$(git commit-tree "$t" -p main -m dotgit)"
    chk "$B"
    [ "$status" -eq 2 ] && has "deny $B A deep/sub/.GIT/x: $NANY" || { show; return 1; }
}

@test "--check refuses a merge git warned about or that names a missing object: a missing tip or merge-base tree is not read as empty, a missing blob does not land (R6, U2b1b)" {
    echo base > f.txt && commit_all f
    gated feat/x
    o="$(git rev-parse "feat/x^{tree}")"; mv ".git/objects/${o:0:2}/${o:2}" "$BATS_TEST_TMPDIR/tree"
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the merge of feat/x could not be computed" ] || { show; return 1; }
    mv "$BATS_TEST_TMPDIR/tree" ".git/objects/${o:0:2}/${o:2}"
    # merge-tree reads a missing top-level tree as empty and warns, exiting 0 when that merge is otherwise
    # clean (a missing subtree or blob it must read is fatal; one it passes by id is silent: the case below).
    onx 'echo b > b.txt'; echo m > m.txt && commit_all m
    o="$(git rev-parse "main~1^{tree}")"; drop_loose "$o"
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the merge of feat/x could not be computed" ] || { show; return 1; }
    # A blob the store lacks, which merge-tree passes by id without reading (security F2).
    rm -rf .git && git init -q -b main && git commit -q --allow-empty -m initial && gated feat/x
    b="$(echo absent | git hash-object --stdin)"
    tip feat/x "add" "$( (git ls-tree main; printf '100644 blob %s\tnew.txt\n' "$b") | git mktree --missing)" "$(git rev-parse main)"
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the merge of feat/x names a blob the object store lacks" ] || { show; return 1; }
    # A symlink's blob too (blobs_present; brief 2026-11-01-relax-gate-git-state review i1).
    git update-ref refs/heads/feat/x "$(git rev-parse feat/x~1)"
    tip feat/x "link" "$( (git ls-tree main; printf '120000 blob %s\tlink\n' "$b") | git mktree --missing)" "$(git rev-parse main)"
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the merge of feat/x names a blob the object store lacks" ] || { show; return 1; }
}

# loose ID: a loose copy of packed blob ID, beside the packed one (git itself writes none for an object it has).
loose() {
    mkdir -p ".git/objects/${1:0:2}" && git cat-file blob "$1" | perl -MCompress::Zlib -0777 -ne 'print compress("blob " . length($_) . "\0" . $_)' > ".git/objects/${1:0:2}/${1:2}"
}
@test "--check refuses an ambiguous default branch: both main and master, or origin/HEAD naming a branch the gate did not take (R7, U2b1b)" {
    gated feat/x
    git branch master feat/x; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/master
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: both main and master exist" ] || { show; return 1; }
    git symbolic-ref --delete refs/remotes/origin/HEAD
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: both main and master exist" ] || { show; return 1; }
    # Both findings at once: a master ref that names no commit is not taken, so origin/HEAD disagrees too.
    git rev-parse "main^{tree}" > .git/refs/heads/master; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/master  # git refuses to write it
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: both main and master exist
refuse state default-branch: origin/HEAD names origin/master, but the default branch taken is main" ] || { show; return 1; }
    rm .git/refs/heads/master
    git branch -m main master; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: origin/HEAD names origin/main, but the default branch taken is master" ] || { show; return 1; }
    # origin/HEAD naming a branch that exists here: resolve_main takes it, and the gate names it (research D2).
    git branch -q develop master; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/develop
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: the default branch taken is develop, not main or master" ] || { show; return 1; }
    # An origin/HEAD git cannot read (symbolic-ref exits 128) refuses, though resolve_main takes master without it (H2).
    git branch -q -D develop; echo garbage > .git/refs/remotes/origin/HEAD
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: origin/HEAD could not be read" ] || { show; return 1; }
}

@test "--check's merge reads no submodule repository: a gitlink fast-forward the real repository would merge is a conflict (R9, U2b1b)" {
    git init -q --bare .git/modules/sm; e="$(git -C .git/modules/sm hash-object -t tree -w --stdin < /dev/null)"
    w="$(git -C .git/modules/sm commit-tree "$e" -m w)"; x="$(git -C .git/modules/sm commit-tree "$e" -p "$w" -m x)"; y="$(git -C .git/modules/sm commit-tree "$e" -p "$x" -m y)"
    # The brief first: commit_all's add -A would drop a gitlink that has no directory.
    brief x "Status: open" "Branch: feat/x"
    printf '[submodule "sm"]\n\tpath = sub\n\turl = ./nowhere\n' > .gitmodules
    git add .gitmodules; git update-index --add --cacheinfo "160000,$w,sub"; git commit -q -m base
    git branch feat/x main
    git update-index --cacheinfo "160000,$x,sub"; git commit -q -m main-x
    git checkout -q feat/x; git update-index --cacheinfo "160000,$y,sub"; git commit -q -m branch-y; git checkout -q main
    # The real repository opens .git/modules/sm and fast-forwards x to y: the case gate_repo must not reach.
    git merge-tree --write-tree main feat/x > /dev/null || { echo "fixture: the real repository did not merge"; return 1; }
    chk "$B"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: feat/x conflicts with the default branch" ] || { show; return 1; }
}

@test "--check runs its state gate before resolve_main reads an object: every commit read follows the gate's last call (A15, U2b1b)" {
    gated feat/x
    # A shim logs each git call in order; resolve_main's first object read is a rev-parse of SHA^{commit}.
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"; real="$(command -v git)"
    printf '#!/bin/bash\necho "$*" >> "%s/calls"\nexec "%s" "$@"\n' "$BATS_TEST_TMPDIR" "$real" > "$S/git"; chmod +x "$S/git"
    PATH="$S:$PATH" chk "$B"
    [ "$status" -eq 0 ] || { show; return 1; }
    g="$(grep -n -m1 -F -- '--git-path shallow' "$BATS_TEST_TMPDIR/calls" | cut -d: -f1)"
    r="$(grep -n -m1 -F '^{commit}' "$BATS_TEST_TMPDIR/calls" | cut -d: -f1)"
    [ -n "$g" ] && [ -n "$r" ] && [ "$g" -lt "$r" ] || { echo "gate call at line $g, first commit read at line $r"; cat "$BATS_TEST_TMPDIR/calls"; return 1; }
}

# sm: self-merge on, brief x (self-merge, naming feat/x) and feat/x with one commit; B is its path.
sm() { settings "Build-loop policy: self-merge" "Self-merge never: none"; brief x "Status: open" "Branch: feat/x" "Policy: self-merge" "Paths: work-feat-x.txt"; work feat/x; }
CO="a self-merge brief needs --check run from a clean checkout of the default branch's commit"
# coref WHY: --check refused brief x for its checkout, with WHY, and still listed
# feat/x's one changed path. cook: --check passed it.
coref() {
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $CO; $1" ] && [ "${lines[1]}" = "path $B A work-feat-x.txt" ] && [ "${#lines[@]}" -eq 2 ] \
        && [ -z "$stderr" ] || { echo "want: $1"; show; return 1; }
}
cook() { chk "$B"; [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ -z "$stderr" ] || { show; return 1; }; }
STAT="the checkout's index or tracked files differ from that commit (git status)"
ENVS="is set, so git can read another repository, work tree, index or object store"

@test "--check refuses a self-merge brief unless it runs from a clean checkout of main: HEAD, env, status, an unmerged path (contract item 2, U2b2)" {
    sm; echo a > docs/a.md && commit_all a
    # Untracked and ignored files are allowed: the walk reads them as they are.
    echo '*.local.md' > .git/info/exclude; echo x > CLAUDE.local.md; echo y > untracked.md
    cook
    git checkout -q --detach HEAD~1
    coref "the checkout's HEAD is $(git rev-parse HEAD), not the default branch's commit $(git rev-parse main)"; git checkout -q main
    echo b >> docs/a.md; coref "$STAT"; git checkout -q -- docs/a.md
    echo n > new.md; git add new.md; coref "$STAT"; git rm -q --cached new.md
    # An unmerged path (a conflicted merge, aborted by hand) shows in git status.
    git checkout -q -b side main~1 && echo s > docs/a.md && git add docs/a.md && git commit -q -m side && git checkout -q main
    git merge -q side >/dev/null 2>&1 || true; [ -n "$(git ls-files -u)" ]; rm -f .git/MERGE_HEAD .git/MERGE_MSG .git/MERGE_MODE .git/AUTO_MERGE
    coref "$STAT"; git reset -q --hard main
    cook
    # A variable that points git elsewhere refuses; the caller's config pairs and the rest of git's do not.
    GIT_INDEX_FILE="$PWD/.git/index" coref "GIT_INDEX_FILE $ENVS"
    GIT_WORK_TREE="$PWD" coref "GIT_WORK_TREE $ENVS"
    GIT_DIR="$PWD/.git" coref "GIT_DIR $ENVS"
    GIT_OBJECT_DIRECTORY="$PWD/.git/objects" coref "GIT_OBJECT_DIRECTORY $ENVS"
    GIT_COMMON_DIR="$PWD/.git" coref "GIT_COMMON_DIR $ENVS"
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.name GIT_CONFIG_VALUE_0=x cook
    GIT_REPLACE_REF_BASE=refs/x/ cook
}

@test "--check judges a review brief without its checkout, and a self-merge brief's checkout after its paths, so a loop's advisory run from its branch still lists them (U2b2 i1 api F1, architecture F2)" {
    sm; settings "Build-loop policy: review"
    echo d > dirty.txt; git add dirty.txt; git checkout -q --detach HEAD~1
    cook
    git checkout -q main; git rm -q --cached dirty.txt; rm dirty.txt
    settings "Build-loop policy: self-merge" "Self-merge never: none"
    cook
    # On feat/x itself, as a loop runs it: the refusal, then every path line, a deny among them.
    git checkout -q feat/x; mkdir -p docs; echo r > docs/roadmap.md; commit_all roadmap
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $CO; the checkout's HEAD is $(git rev-parse feat/x), not the default branch's commit $(git rev-parse main)" ] \
        && [ "${#lines[@]}" -eq 3 ] || { show; return 1; }
    has "deny $B A docs/roadmap.md: $NOWN"; has "path $B A work-feat-x.txt"
}

# lfs_filter: filter.lfs as git lfs install --local writes it (required true; its
# process key left out, which fgit pins all the same), sed
# standing in for git-lfs (main stores "pointer", the checkout "content"); each
# command marks a *-ran file. FNOTE: the way forward a status refusal then adds.
lfs_filter() {
    git config filter.lfs.clean "touch '$BATS_TEST_TMPDIR/clean-ran'; sed s/^content/pointer/"
    git config filter.lfs.smudge "touch '$BATS_TEST_TMPDIR/smudge-ran'; sed s/^pointer/content/"
    git config filter.lfs.required true
}
FNOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
# honest: --state prints ok, and --check passes self-merge brief x (sm) from
# this checkout, its checkout rule included. Each setup below is an ordinary
# one the gate refused before brief 2026-11-01-relax-gate-git-state.
honest() {
    run --separate-stderr bash "$BL" --state
    [ "$status" -eq 0 ] && [ "$output" = ok ] && [ -z "$stderr" ] || { echo "--state"; show; return 1; }
    cook
}

@test "an honest setup passes --state and --check: git-lfs's local filter config, filter.lfs.required true among it, whose filter the gate does not run (briefs 2026-11-01-relax-gate-git-state, 2026-12-03-gate-pin-filter-drivers)" {
    # lfs-shaped: main stores a pointer, the checkout holds the content (sed stands in for git-lfs).
    sm; echo '*.bin filter=lfs' > .gitattributes; echo content > a.bin
    lfs_filter; commit_all lfs; rm a.bin; git checkout -q -- a.bin
    # Not racily clean (an entry as new as the index git hashes again, raw under the pin): an older file, refreshed by the owner's git.
    touch -d '2000-01-01' a.bin; git update-index -q --refresh
    [ "$(cat a.bin)" = content ] && [ "$(git cat-file blob main:a.bin)" = pointer ] || { echo "the lfs shape was not set up"; return 1; }
    rm -f "$BATS_TEST_TMPDIR"/*-ran
    honest
    ! ls "$BATS_TEST_TMPDIR"/*-ran 2>/dev/null || { echo "the gate ran a filter"; return 1; }
    # Its timestamps changed: read raw, the content is not main's pointer, a refusal that names the way forward.
    touch -d '2001-01-01' a.bin; coref "$STAT$FNOTE"
    git update-index -q --refresh; rm -f "$BATS_TEST_TMPDIR"/*-ran; honest
    ! ls "$BATS_TEST_TMPDIR"/*-ran 2>/dev/null || { echo "the gate ran a filter"; return 1; }
}

@test "--check runs no filter driver planted in the repository's config, a submodule's or an include, by info/attributes or a .gitattributes, whatever its name (brief 2026-12-03-gate-pin-filter-drivers)" {
    sm
    git init -q -b main "$BATS_TEST_TMPDIR/s" && (cd "$BATS_TEST_TMPDIR/s" && echo y > f.y && echo '*.y filter=sub' > .gitattributes && commit_all s)
    git -c protocol.file.allow=always submodule add -q "$BATS_TEST_TMPDIR/s" sub > /dev/null 2>&1 && commit_all sub
    echo x > a.txt; commit_all a
    # Each writes a mark, then passes its input through (a process command, which git
    # would run in place of clean, breaks git's protocol once it has marked): three
    # names, one with "=" and "." in it.
    for k in clean smudge; do git config "filter.plant.$k" "touch '$BATS_TEST_TMPDIR/plant-$k-ran'; cat"; done
    printf '[filter "a=b.c"]\n\tprocess = touch %s/inc-process-ran; cat\n' "$BATS_TEST_TMPDIR" > "$BATS_TEST_TMPDIR/inc"
    git -C sub config filter.sub.clean "touch '$BATS_TEST_TMPDIR/sub-clean-ran'; cat"
    git config filter.plant.required true; git config include.path "$BATS_TEST_TMPDIR/inc"
    echo '*.txt filter=plant' > .git/info/attributes; echo '*.md filter=a=b.c' >> .git/info/attributes
    touch -d '2000-01-01' a.txt "$B" sub/f.y
    git status --porcelain > /dev/null 2>&1 || true; git -C sub status --porcelain > /dev/null
    ls "$BATS_TEST_TMPDIR"/plant-clean-ran "$BATS_TEST_TMPDIR"/inc-process-ran "$BATS_TEST_TMPDIR"/sub-clean-ran > /dev/null \
        || { echo "the owner's git status ran no filter, so the setup was not in effect"; return 1; }
    rm -f "$BATS_TEST_TMPDIR"/*-ran; touch -d '2000-01-01' a.txt "$B" sub/f.y
    cook
    ! ls "$BATS_TEST_TMPDIR"/*-ran 2>/dev/null || { echo "the gate ran a filter"; return 1; }
}

@test "--check pins a planted filter driver with GIT_CONFIG set in the caller's environment, which git config alone reads in place of the repository's config (brief 2026-12-03-gate-pin-filter-drivers, security pass 1 F1)" {
    sm; echo x > a.txt; commit_all a
    git config filter.plant.clean "touch '$BATS_TEST_TMPDIR/plant-clean-ran'; cat"; echo '*.txt filter=plant' > .git/info/attributes
    : > "$BATS_TEST_TMPDIR/empty.cfg"; touch -d '2000-01-01' a.txt
    GIT_CONFIG="$BATS_TEST_TMPDIR/empty.cfg" cook
    [ ! -e "$BATS_TEST_TMPDIR/plant-clean-ran" ] || { echo "the gate ran a filter"; return 1; }
    GIT_CONFIG="$BATS_TEST_TMPDIR/missing.cfg" cook
    [ ! -e "$BATS_TEST_TMPDIR/plant-clean-ran" ] || { echo "the gate ran a filter"; return 1; }
}

@test "--check refuses, naming the gap, when it cannot read the filter drivers it pins or list the submodules (brief 2026-12-03-gate-pin-filter-drivers, H2)" {
    sm; cook
    # A git that fails only the one read, so the refusal is fgit's own.
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"; real="$(command -v git)"
    printf '#!/bin/bash\n[[ " $* " != *" --get-regexp ^filter\\. "* ]] || exit 3\nexec "%s" "$@"\n' "$real" > "$S/git"; chmod +x "$S/git"
    PATH="$S:$PATH" coref "the filter drivers configured in . could not be read (git config exit 3)"
    printf '#!/bin/bash\n[[ " $* " != *" ls-files -z --stage "* ]] || exit 128\nexec "%s" "$@"\n' "$real" > "$S/git"
    PATH="$S:$PATH" coref "the submodules in . could not be listed"
}
@test "an honest setup passes every gated mode: merge.conflictStyle and a diff setting (brief 2026-11-01-relax-gate-git-state)" {
    sm; git config merge.conflictStyle diff3; git config diff.algorithm histogram; honest
}

@test "an honest setup passes every gated mode: include.path (brief 2026-11-01-relax-gate-git-state)" {
    sm; printf '[user]\n\tname = t\n' > "$BATS_TEST_TMPDIR/inc"; git config include.path "$BATS_TEST_TMPDIR/inc"; honest
}

@test "an honest setup passes every gated mode: core.fsmonitor on (brief 2026-11-01-relax-gate-git-state)" {
    sm; git config core.fsmonitor true; honest
}

@test "an honest setup passes every gated mode: SSH commit signing (brief 2026-11-01-relax-gate-git-state)" {
    sm; git config gpg.format ssh; git config gpg.ssh.program "$BATS_TEST_TMPDIR/nowhere"; git config user.signingkey "$BATS_TEST_TMPDIR/key.pub"
    git config commit.gpgSign true; git config log.showSignature true; honest
}

@test "an honest setup passes every gated mode: a husky core.hooksPath, whose hooks the gate does not run (brief 2026-11-01-relax-gate-git-state)" {
    # Whether a hook runs is the --merge test's to check (these modes write no ref).
    sm; mkdir -p .husky; printf '#!/bin/sh\nexit 0\n' > .husky/pre-commit; chmod +x .husky/pre-commit
    echo '.husky/' >> .git/info/exclude; git config core.hooksPath .husky
    honest
}

@test "an honest setup passes every gated mode: an object both packed and loose, and in two packs (brief 2026-11-01-relax-gate-git-state)" {
    sm; git repack -adq; o="$(git rev-parse "main:$B")"
    loose "$o"; honest
    echo "$o" | git pack-objects -q .git/objects/pack/pack >/dev/null; honest
}

@test "an honest setup passes every gated mode: core.autocrlf, so checked-out bytes differ from main's blobs (brief 2026-11-01-relax-gate-git-state)" {
    sm; git config core.autocrlf true; rm "$B"; git checkout -q -- "$B"
    grep -q $'\r$' "$B" && [ -z "$(git status --porcelain --untracked-files=no)" ] || { cat -A "$B"; git status; return 1; }
    honest
}

@test "an honest setup passes every gated mode: a sparse checkout (brief 2026-11-01-relax-gate-git-state)" {
    sm; echo top > top.txt && commit_all top
    git sparse-checkout set --no-cone /docs/
    [ ! -e top.txt ] && [ "$(git ls-files -t | grep -c '^S ')" -gt 0 ] && [ -z "$(git status --porcelain --untracked-files=no)" ] || { git ls-files -t; git status; return 1; }
    honest
}

@test "an honest setup passes every gated mode: a case-insensitive checkout, and an untracked nested repository (brief 2026-11-01-relax-gate-git-state)" {
    sm; git config core.ignoreCase true; honest
    git init -q nested; honest
}

# U2c1, the S rules (plan D5): a self-merge brief lands only what its Paths:
# lists or its own files, never what the floor or a Self-merge never: glob refuses.

# smb LINE...: self-merge on (never line $NEV, default none) and brief x, self-merge on feat/x, with these lines.
smb() { settings "Build-loop policy: self-merge" "${NEV:-Self-merge never: none}"; brief x "Status: open" "Branch: feat/x" "Policy: self-merge" "$@"; }
NLIST="neither listed in the brief's Paths: line nor one of its own files"

@test "--check self-merges listed paths (exec bit, a directory entry), the brief's own working docs and added reviews, and its Status line (T9, U2c1)" {
    smb "Paths: scripts/other.sh skills/x/ hooks/x.sh install.sh test/"
    fs=(scripts/other.sh skills/x/helper.md skills/x/y/z.md hooks/x.sh install.sh test/x.bats
        docs/working/plan-2026-10-01-x.md docs/working/checkpoint-2026-10-01-x.md docs/reviews/2026-10-01-x.md docs/reviews/code-review-2026-10-01-x.md)
    # The research doc is on main (the fixture's); the branch changes it, keeping its grep line.
    onx 'mkdir -p scripts skills/x/y hooks test docs/reviews; for f in "${fs[@]}"; do echo x > "$f"; done; echo x >> "$RD"; chmod +x scripts/other.sh; sed -i "s/^Status: open/Status: done/" "$B"'
    chk "$B"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ "${#lines[@]}" -eq 13 ] && [ -z "$stderr" ] || { show; return 1; }
    has "path $B M $B"; has "path $B M $RD"; for f in "${fs[@]}"; do has "path $B A $f"; done
}

@test "--check refuses a self-merge path the floor names though Paths: lists it, a symlink at a listed path, and a path Paths: does not list exactly (T10, rows 349, 474, U2c1)" {
    mkdir -p docs/reviews && printf 'see @docs/imp.md\n' > CLAUDE.md && echo r > docs/reviews/old.md && commit_all floor
    fl=(CLAUDE.md skills/x/SKILL.md docs/imp.md .claude/settings.json .envrc docs/x/.y scripts/build-loop.sh scripts/lib/dev-cycle-read.sh
        docs/decisions/001-x.md docs/failure-patterns.md docs/working/checkpoint-2026-10-02-y.md docs/reviews/r-2026-10-02-y.md docs/reviews/old.md)
    smb "Paths: ${fl[*]:0:11} docs/reviews/ docs/a scripts/link.sh hooks/x.sh"
    onx 'mkdir -p skills/x .claude docs/x scripts/lib docs/decisions docs/working Hooks
        for f in "${fl[@]}" docs/a docs/ab.md Hooks/x.sh scripts/x.sh; do echo x > "$f"; done; ln -s x.sh scripts/link.sh'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 17 18)" ] && [ -z "$stderr" ] || { show; return 1; }
    has "deny $B M CLAUDE.md: $INSTR"; has "deny $B A skills/x/SKILL.md: $INSTR"; has "deny $B A docs/imp.md: $IMP"
    for f in .claude/settings.json .envrc docs/x/.y; do has "deny $B A $f: $DOT"; done
    has "deny $B A scripts/build-loop.sh: $GATE"; has "deny $B A scripts/lib/dev-cycle-read.sh: $GATE"
    has "deny $B A docs/decisions/001-x.md: $REC"; has "deny $B A docs/failure-patterns.md: $REC"
    has "deny $B A docs/working/checkpoint-2026-10-02-y.md: $WORK"
    has "deny $B A docs/reviews/r-2026-10-02-y.md: $REV"; has "deny $B M docs/reviews/old.md: $REV"
    has "path $B A docs/a"; has "deny $B A scripts/link.sh (symlink): $NMODE"
    for f in docs/ab.md Hooks/x.sh scripts/x.sh; do has "deny $B A $f: $NLIST"; done
}

@test "--check: a malformed Paths: line lands only the brief's own files, spelled in lower case; Paths: none or no line lists nothing (T10, U2c1 i1)" {
    for l in "Paths: docs/a docs/a/|lists entry 2 twice" "Paths:  docs/a|is not exactly \"Paths: PATH ...\" with single spaces" \
             "Paths: docs/../x|lists entry 1, which is not an allowed path form" "Paths: /docs/a|lists entry 1, which is not an allowed path form" \
             "Paths:|is not exactly \"Paths: PATH ...\" with single spaces" "Paths: none|" "-|"; do
        if [[ "${l%|*}" == - ]]; then smb; else smb "${l%|*}"; fi
        onx 'mkdir -p docs/working Docs/Working; echo x > docs/a; echo x > docs/working/plan-2026-10-01-x.md; echo x > Docs/Working/Plan-2026-10-01-x.md; mkdir -p docs/reviews; echo x > docs/reviews/Code-Review-2026-10-01-x.md'
        chk "$B"
        w="${l#*|}"; [[ -n "$w" ]] && w="the brief's Paths: line $w, so only its own files land" || w="$NLIST"
        [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 3 4)" ] && has "deny $B A docs/a: $w" && has "deny $B A Docs/Working/Plan-2026-10-01-x.md: $w" \
            && has "deny $B A docs/reviews/Code-Review-2026-10-01-x.md: $w" \
            && has "path $B A docs/working/plan-2026-10-01-x.md" || { echo "line: $l"; return 1; }
    done
}

@test "--check: a Self-merge never: glob refuses a listed path under self-merge, by part and in any case; review ignores it (T45, U2c1)" {
    NEV="Self-merge never: workflows/ docs/*.txt" smb "Paths: workflows/ Workflows/ docs/ workflowsx.md"
    onx 'mkdir -p workflows/sub Workflows docs/sub; for f in workflows/x.md workflows/sub/y.md Workflows/Z.md docs/n.txt docs/sub/n.txt workflowsx.md; do echo x > "$f"; done'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 4 6)" ] || { show; return 1; }
    for f in workflows/x.md workflows/sub/y.md Workflows/Z.md; do has "deny $B A $f: matched by workflows/ in the Self-merge never: line of docs/dev-cycle.md"; done
    has "deny $B A docs/n.txt: matched by docs/*.txt in the Self-merge never: line of docs/dev-cycle.md"
    has "path $B A docs/sub/n.txt"; has "path $B A workflowsx.md"
    settings "Build-loop policy: review" "Self-merge never: workflows/ docs/*.txt"
    chk "$B"
    [ "$status" -eq 0 ] && [ "${#lines[@]}" -eq 7 ] || { show; return 1; }
}

@test "--check refuses a path below a cycle file's or the constraints doc's name, and cycles/ as a file (an N rule; row 523, U2c1)" {
    gated feat/x
    onx 'mkdir -p docs/roadmap.md docs/constraints.md Docs/Dev-Cycle.md docs/working/questions.md/a; for f in docs/roadmap.md/f docs/constraints.md/f Docs/Dev-Cycle.md/x docs/working/questions.md/a/b docs/working/cycles; do echo x > "$f"; done'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 5 5)" ] || { show; return 1; }
    for f in docs/roadmap.md/f docs/constraints.md/f Docs/Dev-Cycle.md/x docs/working/questions.md/a/b; do
        has "deny $B A $f: a path below the name of one of the dev cycle's own files or the constraints doc"
    done
    has "deny $B A docs/working/cycles: $NOWN"
}

@test "--check walks once per self-merge decision (check_line's import_reset, in the parent shell) and under the C locale (contract items 1, 4; row 532, U2c1)" {
    smb "Paths: work-feat-x.txt"; work feat/x; x="$B"
    brief y "Status: open" "Branch: feat/y" "Policy: self-merge" "Paths: work-feat-y.txt"; work feat/y
    S="$BATS_TEST_TMPDIR/shim"; mkdir -p "$S"; real="$(command -v git)"
    printf '#!/bin/bash\necho "$*" >> "%s/calls"\nexec "%s" "$@"\n' "$BATS_TEST_TMPDIR" "$real" > "$S/git"; chmod +x "$S/git"
    PATH="$S:$PATH" chk "$x" "$B"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $x "* && "${lines[2]}" == "ok $B "* ]] || { show; return 1; }
    [ "$(grep -c '^ls-tree -r -z --full-tree' "$BATS_TEST_TMPDIR/calls")" -eq 2 ] || { cat "$BATS_TEST_TMPDIR/calls"; return 1; }
    # A name that is not UTF-8 on main fails a walk run under a UTF-8 locale; the gate walks under C.
    printf 'x\n' > $'docs/\xff.md'; commit_all latin
    LC_ALL=C.utf8 chk "$x"
    [ "$status" -eq 0 ] && [ "${lines[1]}" = "path $x A work-feat-x.txt" ] && [ -z "$stderr" ] || { show; return 1; }
}
# The failure-pattern steps (Q-226 [5]). fpref K WHY...: --check refused brief x
# for K gaps, then printed exactly the gap lines WHY..., then no other gap line.
# fpok: --check passed it with no gap line. onb SHELL: SHELL run on feat/x as it
# is (onx starts from main each time), then committed.
GREPGAP="has no line starting \"Failure-pattern grep:\" with a value after the colon (research-plan-implement's failure-pattern lookup)"
FPL=docs/failure-patterns.md
fixgap() { echo "$1 fix(...) commits on feat/x add no new FP-NNN entry to $FPL, and its research doc has no line starting \"Failure-pattern skip:\" with a reason (pr-prep's failure-pattern advisory)"; }
fpref() {
    local k="$1" i g; shift
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $k failure-pattern gaps on feat/x (gap lines follow)" ] && [ -z "$stderr" ] || { show; return 1; }
    i=1
    for g in "$@"; do [ "${lines[$i]}" = "gap $B: $g" ] || { echo "want line $i: gap $B: $g"; show; return 1; }; i=$((i + 1)); done
    [[ "${lines[$i]:-}" != gap* ]] || { echo "an extra gap line"; show; return 1; }
}
fpok() { chk "$B"; [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && ! printf '%s\n' "$output" | grep -q '^gap ' && [ -z "$stderr" ] || { show; return 1; }; }
onb() { git checkout -q feat/x && eval "$1" && commit_all onb && git checkout -q main; }
# entry N: a library entry line for number N (as written, so 0002 keeps its zeros).
entry() { echo "- **FP-$1** 2026-10-01 symptom:s$1 cause:c fix:f ref:r"; }

@test "--check refuses a branch whose research doc is absent, not a file or lacks a valued Failure-pattern grep: line; a bullet, a star, an indent or a CR passes (Q-226 [5])" {
    gated feat/x
    fpok   # the fixture's research doc, committed on main with the brief, carries the line
    onx 'git rm -q "$RD"'; fpref 1 "its research doc $RD is not in the tip of feat/x"
    onx 'git rm -q "$RD"; mkdir -p "$RD" && echo x > "$RD/f"'; fpref 1 "its research doc $RD is not a regular file in the tip of feat/x"
    # A symbolic link (mode 120000) to a file holding the line is no research doc either.
    onx 'mv "$RD" docs/working/real.md && ln -s real.md "$RD"'; fpref 1 "its research doc $RD is not a regular file in the tip of feat/x"
    for body in 'Failure-pattern grep:' 'Failure-pattern grep:   ' '- Failure-pattern grep:' 'Failure-pattern greps: FP-001' 'x Failure-pattern grep: FP-001' '- - Failure-pattern grep: FP-001' '**Failure-pattern grep:** FP-001'; do
        onx 'printf "# R\n\n%s\n" "$body" > "$RD"'; fpref 1 "its research doc $RD $GREPGAP" || { echo "body: $body"; return 1; }
    done
    for body in 'Failure-pattern grep: no matches found' '- Failure-pattern grep: FP-001' '* Failure-pattern grep: x' '   - Failure-pattern grep: x' $'Failure-pattern grep: x\r'; do
        onx 'printf "# R\n\n%s\n" "$body" > "$RD"'; fpok || { echo "body: $body"; return 1; }
    done
}

@test "--check: a fix(...) commit the branch adds needs a new library entry or a Failure-pattern skip: line; other subjects and fixes merged in from main need neither (Q-226 [5])" {
    mkdir -p docs && entry 001 > "$FPL" && commit_all library
    gated feat/x
    # FP-024: the pass beside the refusal, in one fixture. Subjects that are not fixes.
    onb 'git commit -q --allow-empty -m "fixture: data"; git commit -q --allow-empty -m "feat: fix it"; git commit -q --allow-empty -m "docs: x" -m "fix: in the body"'; fpok
    # A fix on main, merged into the branch, is main's.
    git commit -q --allow-empty -m "fix(main): on main"; git checkout -q feat/x && git merge -q --no-edit main && git checkout -q main; fpok
    for s in "fix(x): y" "fix: y" "fix!: y" "Fix(X): y" "FIX: y"; do
        git checkout -q feat/x && git commit -q --allow-empty -m "$s" && git checkout -q main
        fpref 1 "$(fixgap 1)" || { echo "subject: $s"; return 1; }
        git branch -q -f feat/x feat/x~1
    done
    git checkout -q feat/x && git commit -q --allow-empty -m "fix(a): one" && git commit -q --allow-empty -m "fix(b): two" && git checkout -q main
    fpref 1 "$(fixgap 2)"; fixes="$(git rev-parse feat/x)"
    # The skip line, valued, clears it; empty, it does not.
    onb 'echo "Failure-pattern skip:" >> "$RD"'; fpref 1 "$(fixgap 2)"
    onb 'echo "- Failure-pattern skip: review-iteration fixes to code first written here" >> "$RD"'; fpok
    # Or a new entry, without the skip line.
    git branch -q -f feat/x "$fixes"; onb 'entry 002 >> "$FPL"'; fpok
    # An indented or code-quoted entry is no entry.
    git branch -q -f feat/x "$fixes"; onb 'printf "    - **FP-002** x\n\`- **FP-003**\`\n" >> "$FPL"'; fpref 1 "$(fixgap 2)"
}

@test "--check refuses a duplicate entry number the merge adds, compared as a number, but not one main already holds; the library unreadable is a gap (Q-226 [5])" {
    mkdir -p docs && { entry 001; echo; entry 002; } > "$FPL" && commit_all library
    gated feat/x
    onx 'entry 001 >> "$FPL"'; fpref 1 "the merge of feat/x holds FP-001 2 times in $FPL (renumber the branch's entry)"
    onx 'entry 0002 >> "$FPL"'; fpref 1 "the merge of feat/x holds FP-002 2 times in $FPL (renumber the branch's entry)"
    # Two branches that picked one number at different places merge clean; the merge holds it twice.
    onx 'entry 003 >> "$FPL"'
    { entry 003; cat "$FPL"; } > "$FPL.n" && mv "$FPL.n" "$FPL" && commit_all "main's FP-003"
    fpref 1 "the merge of feat/x holds FP-003 2 times in $FPL (renumber the branch's entry)"
    # A duplicate main already holds is main's: a new entry beside it passes.
    entry 002 >> "$FPL" && commit_all "main's own duplicate"
    onx 'entry 004 >> "$FPL"'; fpok
    # Not a regular file in the merge, or on main (then in the merge too, as feat/x keeps it).
    onx 'git rm -q "$FPL" && mkdir -p "$FPL" && echo x > "$FPL/f"'
    fpref 1 "$FPL in the merge of feat/x is not a regular file"
    git rm -q "$FPL" && mkdir -p "$FPL" && echo x > "$FPL/f" && commit_all "main's library a directory"
    onx 'echo y > other.txt'
    fpref 2 "$FPL in the merge of feat/x is not a regular file" "$FPL on the default branch is not a regular file"
}

# The library's path before the move; MIGGAP: the gap while main still holds it.
FPO=docs/thoughts/failure-patterns.md
miggap() { echo "$1 fix(...) commits on feat/x need a failure-pattern entry, but the default branch still keeps the library at $FPO, which the gate no longer reads: the owner runs migration failure-patterns-out-of-thoughts from the repo root and commits (git mv $FPO $FPL; if $FPL exists too, merge the two and remove the old one), or its research doc gets a line starting \"Failure-pattern skip:\" with a reason"; }

@test "--check in a repo that has not migrated the library: a fix(...) branch gets a gap naming the remedy, whatever entry it adds; a skip line or no fix passes; after the move the new path counts (brief 2026-10-31-failure-patterns-out-of-thoughts)" {
    mkdir -p docs/thoughts && entry 001 > "$FPO" && commit_all "old library"
    gated feat/x
    onb 'git commit -q --allow-empty -m "fix(a): one"'; fixes="$(git rev-parse feat/x)"
    fpref 1 "$(miggap 1)"
    # An entry at the old path is one the gate no longer reads; one at the new path would split the library.
    onb 'entry 002 >> "$FPO"'; fpref 1 "$(miggap 1)"
    git branch -q -f feat/x "$fixes"; onb 'entry 002 > "$FPL"'; fpref 1 "$(miggap 1)"
    # A skip line clears it; a branch with no fix(...) commit never reads the library.
    git branch -q -f feat/x "$fixes"; onb 'echo "Failure-pattern skip: a reason" >> "$RD"'; fpok
    git branch -q -f feat/x main; onb 'echo y > other.txt'; fpok
    # The remedy, run on main: the old path is gone and an entry at the new path counts.
    git mv "$FPO" "$FPL" && commit_all migrate
    git branch -q -f feat/x main; onb 'git commit -q --allow-empty -m "fix(a): one"'; fpref 1 "$(fixgap 1)"
    onb 'entry 002 >> "$FPL"'; fpok
}

@test "the gate's remedy for an unmigrated library is the registry's (scripts/lib/migrations.sh), and the registry's old path is the gate's FP_OLD" {
    run --separate-stderr bash -c 'source "$1"; for i in "${!MIG_ID[@]}"; do [[ "${MIG_ID[$i]}" != failure-patterns-out-of-thoughts ]] || printf "%s\n%s\n" "${MIG_PATH[$i]}" "${MIG_REMEDY[$i]}"; done' _ "$REPO_ROOT/scripts/lib/migrations.sh"
    [ "${lines[0]}" = "$FPO" ] && [ "${lines[1]}" = "git mv $FPO $FPL" ] || { echo "$output $stderr"; return 1; }
    grep -qxF "FP_OLD=$FPO" "$REPO_ROOT/scripts/build-loop.sh" || { echo "FP_OLD is not $FPO"; return 1; }
    grep -qxF "FP_LIB=$FPL" "$REPO_ROOT/scripts/build-loop.sh" || { echo "FP_LIB is not $FPL"; return 1; }
    grep -qxF 'FP_REMEDY="git mv $FP_OLD $FP_LIB"' "$REPO_ROOT/scripts/build-loop.sh"
}

@test "--check self-merges a docs/thoughts/ note its Paths: line lists, but never docs/failure-patterns.md or its old path (brief 2026-10-31-failure-patterns-out-of-thoughts)" {
    smb "Paths: docs/thoughts/ docs/failure-patterns.md"
    onx 'mkdir -p docs/thoughts && echo x > docs/thoughts/x.md'
    chk "$B"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ -z "$stderr" ] || { show; return 1; }
    has "path $B A docs/thoughts/x.md"
    onx 'entry 001 > "$FPL"'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 1 1)" ] || { show; return 1; }
    has "deny $B A docs/failure-patterns.md: $REC"
    # In a repo not yet migrated, the old path stays on the floor: no self-merge edits or deletes it.
    mkdir -p docs/thoughts && entry 001 > "$FPO" && commit_all "old library"
    onx 'entry 002 >> "$FPO"'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 1 1)" ] || { show; return 1; }
    has "deny $B M $FPO: $REC"
    onx 'git rm -q "$FPO"'
    chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "$(nref 1 1)" ] || { show; return 1; }
    has "deny $B D $FPO: $REC"
}

@test "--check over two briefs: one's failure-pattern gaps and files do not carry into the next (Q-226 [5])" {
    mkdir -p docs && entry 001 > "$FPL" && commit_all library
    brief y "Status: open" "Branch: feat/y"; y="$B"; work feat/y
    git checkout -q feat/y && git rm -q docs/working/research-2026-10-01-y.md && git commit -q -m "fix: y" && git checkout -q main
    gated feat/x; x="$B"
    chk "$y" "$x"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $y: 2 failure-pattern gaps on feat/y (gap lines follow)" ] || { show; return 1; }
    has "ok $x $(git rev-parse feat/x) $(git merge-tree --write-tree main feat/x)"
    [ "$(printf '%s\n' "$output" | grep -c "^gap $x")" -eq 0 ] || { show; return 1; }
}

@test "--check's failure-pattern gaps: one line each, after the checkout refusal and before denied paths in precedence, printed under either; a failed commit listing is a gap, not zero fixes (Q-226 [5])" {
    gated feat/x
    onb 'git rm -q "$RD"; git commit -q -m "fix: y"; mkdir -p docs && echo x > docs/roadmap.md'
    fpref 2 "its research doc $RD is not in the tip of feat/x" "$(fixgap 1)"
    has "deny $B A docs/roadmap.md: $NOWN"; has "path $B A work-feat-x.txt"
    # A git that fails the listing: the gate names it, never reads it as no fix commits.
    S="$BATS_TEST_TMPDIR/bin"; mkdir -p "$S"
    printf '#!/usr/bin/env bash\n[[ "$1" == rev-list && "$*" == *--no-commit-header* ]] && { echo boom >&2; exit 1; }\nexec %q "$@"\n' "$(command -v git)" > "$S/git"; chmod +x "$S/git"
    git branch -q -f feat/x main; onb 'git commit -q --allow-empty -m "fix: y"; echo "Failure-pattern skip: a reason" >> "$RD"'
    PATH="$S:$PATH" chk "$B"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: 1 failure-pattern gaps on feat/x (gap lines follow)" ] \
        && [ "${lines[1]}" = "gap $B: the commits on feat/x could not be listed, so its fix(...) commits are unknown" ] || { show; return 1; }
    fpok
    # A research doc that cannot be read: one read gap (the environment's), and no fix gap
    # on top, though the branch has a fix commit (the skip line it holds is unseen).
    printf '#!/usr/bin/env bash\n[[ "$1" == ls-tree && "$*" == *research-* ]] && { echo boom >&2; exit 1; }\nexec %q "$@"\n' "$(command -v git)" > "$S/git"
    PATH="$S:$PATH" fpref 1 "its research doc $RD in the tip of feat/x could not be read"
}

@test "--check from a self-merge loop's own branch: the checkout refusal stays the verdict and the gap lines still print (Q-226 [5])" {
    sm; git checkout -q feat/x && git rm -q "$RD" && commit_all "drop the research doc"
    chk "$B"
    [ "$status" -eq 2 ] && [[ "${lines[0]}" == "refuse $B: $CO; "* ]] && [ "${lines[1]}" = "gap $B: its research doc $RD is not in the tip of feat/x" ] || { show; return 1; }
}

# The advisory rubric check (brief 2026-11-14-merge-rubric-gate). chk moves its
# "rubric ..." lines into $rubric (unrubric, test/lib/build-loop-fixtures.bash).
# rub PATH LINE...: PATH on feat/x holding LINE..., committed there ("review"
# unless RUBMSG names the subject). rubis WANT: --check passed brief x (the
# rubric check never changes the verdict) and printed exactly WANT as its lines.
rub() { local p="$1"; shift; git checkout -q feat/x && mkdir -p "$(dirname "$p")" && printf '%s\n' "$@" > "$p" && git add -A && git commit -q -m "${RUBMSG:-review}" && git checkout -q main; }
# shellcheck disable=SC2154  # rubric is set by unrubric (test/lib/build-loop-fixtures.bash)
rubis() { chk "$B"; [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ "$rubric" = "$1" ] && [ -z "$stderr" ] || { echo "want: $1"; echo "got: $rubric"; show; return 1; }; }
RB=docs/reviews/code-review-rubric-2026-10-01-feat-x.md
# qentry ID STATUS: one questions entry on main, with an answer line when ANSWERED.
qentry() {
    mkdir -p docs/working && printf '### %s \302\267 waive-%s\n**Needs:** you: judgment \302\267 **Opened:** 2026-10-01 \302\267 **Status:** %s\n\nWaive it?\n\n%s\n\n' \
        "$1" "$1" "$2" "$([[ "$2" == ANSWERED ]] && echo "$1: [1]")" >> docs/working/questions.md
}

@test "rubric: each status word read by column and whole word; a red closed but by a fix, a split and a carry included, needs an answered Q-ID (an override-log row or trigger does not do), an amber a qualifying note; the verdict stays ok (brief 2026-11-14-merge-rubric-gate, Q-294 [1])" {
    qentry Q-002 ANSWERED; qentry Q-003 OPEN; commit_all questions
    gated feat/x
    rub "$RB" '# Code Review Rubric' '' '**Status: 🔴 DOES NOT PASS** — 4 red item(s) unresolved' '' '## 🔴 Must Fix' '' \
        '| # | Finding | Domain | Status |' '|---|---|---|---|' \
        '| R1 | a | Security | 🔴 Unresolved |' '| R2 | b | Docs | ✅ Fixed in abc123 |' '| R3 | c | Docs | Partly fixed |' \
        '| R4 | d | Docs | ⏸️ Deferred (Q-002) |' '| R5 | e | Docs | Waived (Q-003) |' '| R6 | f | Docs | Won'"'"'t-Fix (override-log row 7) |' \
        '| R7 | g | Docs | Deferred: revisit if p99 > 200ms |' '| R8 | h | Docs | Resolved |' '| R9 | i \| j | Docs | **Fixed** (2nd pass) |' \
        '| R10 | k | Docs | Split to the roadmap item rubric-gate-2 |' '| R11 | l | Docs | Split out; known route |' \
        '| R12 | m | Docs | Carried to code-review-rubric-2026-10-02-feat-y.md R3 |' '| R13 | n | Docs | Accepted-immutable (TODO) |' '' \
        '## 🟡 Must Address' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' \
        '| A1 | a | 🟡 Open | — |' '| A2 | b | Stands | revisit if the handler takes uploads |' '| A3 | c | Noted | known, acceptable for now |' \
        '| A4 | d | Carried | Q-003 |' '| A5 | e | 🟡 Resolved | — |' '| A6 | f | Unresolved | — |' '| A7 | g | Partly fixed in abc | TODO at x.sh:3 |' \
        '| A8 | h | Deferred | — |' '| A9 | i | Fixed, pending confirmation | — |' '| A10 | j | Corrected in abc | — |' \
        '| A11 | k | Won'"'"'t-Fix | override-log row 9 |' '' \
        '## 🟢 Consider' '' '| # | Finding | Status |' '|---|---|---|' '| C1 | a | 🟢 Open |'
    rubis "rubric $B: open $RB R1 red: 🔴 Unresolved
rubric $B: open $RB R3 red: Partly fixed
rubric $B: open $RB R5 red: Waived (Q-003)
rubric $B: open $RB R6 red: Won't-Fix (override-log row 7)
rubric $B: open $RB R7 red: Deferred: revisit if p99 > 200ms
rubric $B: open $RB R10 red: Split to the roadmap item rubric-gate-2
rubric $B: open $RB R11 red: Split out; known route
rubric $B: open $RB R12 red: Carried to code-review-rubric-2026-10-02-feat-y.md R3
rubric $B: open $RB R13 red: Accepted-immutable (TODO)
rubric $B: open $RB A1 amber: 🟡 Open
rubric $B: open $RB A3 amber: Noted
rubric $B: open $RB A6 amber: Unresolved
rubric $B: open $RB A8 amber: Deferred
rubric $B: open $RB A9 amber: Fixed, pending confirmation
rubric $B: open $RB A10 amber: Corrected in abc"
    # Answering Q-003 on main closes R5; an answer only in the working tree does not count.
    sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED/' docs/working/questions.md; printf 'Q-003: [1]\n' >> docs/working/questions.md
    chk "$B"; [[ "$rubric" == *"R5 red"* ]] || { show; return 1; }
    commit_all "answer Q-003"; chk "$B"; [[ "$rubric" != *"R5 red"* && "$rubric" == *"R7 red"* ]] || { echo "$rubric"; show; return 1; }
}

@test "rubric: a Q-ID answered only in the owner's answers file closes the row citing it, read as a prose answer (review-fix loop 2026-12-02)" {
    qentry Q-003 OPEN; commit_all questions
    gated feat/x
    rub "$RB" '# Code Review Rubric' '' '## 🔴 Must Fix' '' '| # | Finding | Domain | Status |' '|---|---|---|---|' '| R5 | e | Docs | Waived (Q-003) |'
    chk "$B"; [[ "$rubric" == *"open $RB R5 red: Waived (Q-003)"* ]] || { echo "$rubric"; show; return 1; }
    # check_answer prints "unrecognized Q-003 from docs/human-author/answers-a.txt:1": rubric-check reads it as answered.
    mkdir -p docs/human-author; printf 'Q-003: it shipped, see the thread\n' > docs/human-author/answers-a.txt; commit_all answers
    chk "$B"; [ "$status" -eq 0 ] && [[ -n "$rubric" && "$rubric" != *"R5 red"* ]] || { echo "$rubric"; show; return 1; }
}

@test "rubric: a Tier-column table, a pass appended under its own tier headings (the last row of an ID wins), a successor row named by superseded by (still open as A3 stays open by its own words), and the 🟢 tier left out (brief 2026-11-14-merge-rubric-gate)" {
    gated feat/x
    rub "$RB" '# Code review rubric: feat/x' '' '## Findings' '' '| ID | Source | Tier | Finding | Status |' '|---|---|---|---|---|' \
        '| R1 | suite | red | a | fixed: in abc |' '| A1 | security | amber | b | superseded by C1 |' '| A2 | security | amber | c | still open as A3 |' \
        '| A3 | api | 🟡 | d | 🟡 Open |' '| B1 | p2 | green | e | open |' '| C1 | p3 | amber | f | fixed |' '' \
        '## Pass 2' '' '### 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R9 | x | 🔴 Unresolved |' '' \
        '### Notes' '' '| # | Finding | Status |' '|---|---|---|' '| R10 | not a tier row | open |' '' \
        '## Pass 3' '' '### 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R9 | x | ✅ Fixed |'
    rubis "rubric $B: open $RB A2 amber: still open as A3
rubric $B: open $RB A3 amber: 🟡 Open"
}

@test "rubric: no rubric on a branch with code says so, a docs-only branch passes with a note, a fix after the rubric's last change is stale, a clean rubric says what it read, an older dated rubric of the loop is superseded (brief 2026-11-14-merge-rubric-gate)" {
    gated feat/x
    rubis "rubric $B: none: feat/x changes 1 paths outside docs/ and adds or changes no code-review rubric under docs/reviews/"
    git branch -q -f feat/x main; rub docs/notes.md n
    rubis "rubric $B: none: feat/x changes only docs/, so no rubric is needed"
    git branch -q -f feat/x main; rub w.txt w
    rub "$RB" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | ✅ Fixed |' '' '## 🟡 Must Address' '' '| # | Finding | Status |' '|---|---|---|' '| — | None | — |'
    rubis "rubric $B: clean $RB: 1 red and 0 amber rows, none open"
    # The fix commit also carries the research doc's skip line, so the failure-pattern step passes.
    RUBMSG="fix(x): after the pass" rub "$RD" '# Research' '- Failure-pattern grep: no matches found' 'Failure-pattern skip: a test fixture'; RUBMSG="docs: a note" rub w3.txt w
    s="$(git rev-list -1 feat/x -- "$RB")"
    rubis "rubric $B: stale $RB: 1 fix(...) commits on feat/x follow its last change in ${s:0:12}"
    # A newer dated file of the same loop is the one read; a non-canonical name is read on its own.
    N=docs/reviews/code-review-rubric-2026-10-02-feat-x.md Q=docs/reviews/q001-code-review-rubric-2026-10-01.md
    rub "$N" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |'
    rub "$Q" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Open |'
    rubis "rubric $B: superseded $RB by $N (not read)
rubric $B: clean $N: 1 red and 0 amber rows, none open
rubric $B: open $Q R1 red: Open"
}

@test "rubric: a malformed table, a table with no Status column and a rubric with no red or amber table are named, never passed silently (brief 2026-11-14-merge-rubric-gate)" {
    gated feat/x
    rub "$RB" '# Rubric' '' '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | b | Fixed |' '| R2 | a | Open |' '' \
        '## 🟡 Must Address' '' '| # | Finding |' '|---|---|' '| A1 | a |'
    rubis "rubric $B: open $RB R2 red: Open
rubric $B: unread $RB line 7: row R1 has 4 cells where its header has 3
rubric $B: unread $RB line 12: a amber table has no Status column"
    rub "$RB" '# Rubric' '' 'Nothing found.'
    rubis "rubric $B: unread $RB: no red or amber table (a heading naming 🔴 Must Fix or 🟡 Must Address, or a Tier column)"
    git checkout -q feat/x && ln -sf ../../work-feat-x.txt "$RB" && commit_all link && git checkout -q main
    rubis "rubric $B: unread $RB: not a regular file in the tip of feat/x"
}

@test "rubric: build-loop.sh refuses to start without lib/rubric-check.sh beside it (H2) (brief 2026-11-14-merge-rubric-gate)" {
    O="$BATS_TEST_TMPDIR/opt"; mkdir -p "$O/scripts/lib"; cp "$REPO_ROOT/scripts/build-loop.sh" "$O/scripts/"; cp "$REPO_ROOT/scripts/lib/dev-cycle-read.sh" "$O/scripts/lib/"
    run --separate-stderr bash "$O/scripts/build-loop.sh" --settings
    [ "$status" -eq 1 ] && [ -z "$output" ] && [ "$stderr" = "build-loop.sh needs $O/scripts/lib/rubric-check.sh" ] || { show; return 1; }
}

@test "rubric_parse reads real rubrics of three generations in docs/reviews/: the multi-pass digest, the in-place iteration tables of U1c and the Tier-column table of 2026-11-10 (brief 2026-11-14-merge-rubric-gate)" {
    cd "$REPO_ROOT"
    # count FILE CLASS: the rows rubric_parse gives CLASS, and its bad lines (CLASS bad).
    count() { bash -c 'source "$1"; rubric_parse "$2"' _ scripts/lib/rubric-check.sh "$1" | awk -F'\t' -v c="$2" '($1 == "row" && $4 == c) || ($1 == c) { n++ } END { print n + 0 }'; }
    D=docs/reviews/code-review-rubric-2026-09-29-feat-dev-cycle-digest.md U=docs/reviews/code-review-rubric-2026-10-05-feat-build-loop-u1c.md T=docs/reviews/code-review-rubric-2026-11-10-dev-cycle-skill-held-fixes.md
    [ "$(count "$D" open) $(count "$D" fixed) $(count "$D" bad)" = "12 0 0" ]
    [ "$(count "$U" open) $(count "$U" fixed) $(count "$U" closed) $(count "$U" bad)" = "1 2 2 1" ]
    [ "$(count "$T" open) $(count "$T" fixed) $(count "$T" bad)" = "0 13 0" ]
}

@test "rubric: a red never borrows an amber successor's closure; prose like same as is no successor; negation anywhere in the cell (not, open and still in the first clause only), an unchecked Split Q-ID and a Carried row away from its file stay open; an empty Status cell keeps its fields (brief 2026-11-14-merge-rubric-gate, review 1)" {
    qentry Q-002 ANSWERED; commit_all questions
    gated feat/x
    rub "$RB" '## 🔴 Must Fix' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' \
        '| R1 | a | Waived → A1 | — |' '| R2 | b | Fixed: no, not yet | — |' '| R3 | c | Resolved — mostly; partly open | — |' \
        '| R4 | d | Split; not yet on a branch | — |' '| R5 | e | Split (Q-999) | — |' '| R6 | f | Carried; see H2 in code-review-rubric-2026-10-02-feat-y.md | — |' \
        '| R7 | g |  | Q-002 |' '| R8 | h | superseded by R9 | — |' '| R9 | i | ✅ Fixed | — |' '' \
        '## 🟡 Must Address' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' \
        '| A1 | a | Stands | TODO at x.sh:1 |' '| A2 | b | Open, same as A1 |  |' '| A3 | c |  |  |'
    rubis "rubric $B: open $RB R1 red: Waived → A1
rubric $B: open $RB R2 red: Fixed: no, not yet
rubric $B: open $RB R3 red: Resolved — mostly; partly open
rubric $B: open $RB R4 red: Split; not yet on a branch
rubric $B: open $RB R5 red: Split (Q-999)
rubric $B: open $RB R6 red: Carried; see H2 in code-review-rubric-2026-10-02-feat-y.md
rubric $B: open $RB A2 amber: Open, same as A1
rubric $B: open $RB A3 amber: (empty)"
}

@test "rubric: a code fence hides its lines and an unclosed one is named; a Tier cell reading Must Fix is red, one read as no tier is named; three dated files name the one read; a path outside pathform prints as ? (brief 2026-11-14-merge-rubric-gate, review 1)" {
    gated feat/x
    rub "$RB" '## 🔴 Must Fix' '' '```' '# not a heading' '| R0 | not a row | Open |' '```' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Open |' '' \
        '## Findings' '' '| ID | Tier | Status |' '|---|---|---|' '| R2 | Must Fix | Open |' '| R3 | blue | Open |' '| C1 | 🟢 | Open |' '' '~~~' '| R4 | x | Open |'
    rubis "rubric $B: open $RB R1 red: Open
rubric $B: open $RB R2 red: Open
rubric $B: unread $RB line 17: row R3 has a Tier cell read as no tier
rubric $B: unread $RB line 20: a code fence opened here is never closed, so the lines after it are not read"
    T1=docs/reviews/code-review-rubric-2026-10-02-feat-x.md T2=docs/reviews/code-review-rubric-2026-10-03-feat-x.md
    for f in "$T2" "$T1"; do rub "$f" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |'; done
    rub "docs/reviews/code-review-rubric odd.md" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Open |'
    chk "$B"
    [ "$status" -eq 0 ] && [ "$rubric" = "rubric $B: superseded $RB by $T2 (not read)
rubric $B: superseded $T1 by $T2 (not read)
rubric $B: open ? R1 red: Open
rubric $B: clean $T2: 1 red and 0 amber rows, none open" ] || { echo "$rubric"; show; return 1; }
}

@test "rubric: a Split or Carried red stays open whatever it names, and closes once a Q-ID it cites is answered; a red superseded by an answered red closes; a slug holding a space is superseded cleanly (brief 2026-11-14-merge-rubric-gate, review 2, Q-294 [1])" {
    qentry Q-002 ANSWERED; commit_all questions
    gated feat/x
    rub "$RB" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' \
        '| R1 | a | Split; no branch yet |' '| R2 | b | Split — no roadmap item |' '| R3 | c | Carried to code-review-rubric-2020-01-01-old.md R4 |' \
        '| R4 | d | Split to feat/rubric-gate-2 |' '| R5 | e | Split: docs/working/briefs/2026-10-02-y.md |' '| R6 | f | Carried to code-review-rubric-2026-10-01-feat-x.md R1 |' \
        '| R7 | g | superseded by R8 |' '| R8 | h | Waived (Q-002) |' '| R9 | i | Fixed; follow-up still needed |' \
        '| R10 | j | Split to feat/y (Q-002) |' '| R11 | k | Carried to code-review-rubric-2026-10-02-feat-x.md R1 (Q-002) |' '| R12 | l | superseded by R13 |' '| R13 | m | Waived (Q-003) |'
    # R12 takes R13's class and Q-IDs: Q-003 is unanswered, so both stay open.
    rubis "rubric $B: open $RB R1 red: Split; no branch yet
rubric $B: open $RB R2 red: Split — no roadmap item
rubric $B: open $RB R3 red: Carried to code-review-rubric-2020-01-01-old.md R4
rubric $B: open $RB R4 red: Split to feat/rubric-gate-2
rubric $B: open $RB R5 red: Split: docs/working/briefs/2026-10-02-y.md
rubric $B: open $RB R6 red: Carried to code-review-rubric-2026-10-01-feat-x.md R1
rubric $B: open $RB R12 red: superseded by R13
rubric $B: open $RB R13 red: Waived (Q-003)"
    git branch -q -f feat/x main; rub w.txt w
    O="docs/reviews/code-review-rubric-2026-10-01-a b.md" N="docs/reviews/code-review-rubric-2026-10-02-a b.md"
    for f in "$O" "$N"; do rub "$f" '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |'; done
    rubis "rubric $B: superseded ? by ? (not read)
rubric $B: clean ?: 1 red and 0 amber rows, none open"
}

@test "rubric: each word of rubric.md's Status words table, on the tiers it lists, reads as the lib's header says (brief 2026-11-14-merge-rubric-gate, review 3 A25)" {
    # The table (skills/code-review/references/rubric.md, "Status words") is the
    # vocabulary; the lib's header comment owns how it is read. Q-002 is answered.
    qentry Q-002 ANSWERED; commit_all questions
    gated feat/x
    rub "$RB" '## 🔴 Must Fix' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' \
        '| R1 | a | 🔴 Unresolved | — |' '| R2 | b | ✅ Fixed in abc | — |' '| R3 | c | Waived | Q-002 |' '| R4 | d | Waived | override-log row 3 |' \
        '| R5 | e | Won'"'"'t-Fix | override-log row 4; Q-002 |' '| R6 | f | Deferred | override-log row 5 |' '| R7 | g | Split | roadmap item gate-2 |' \
        '| R8 | h | Carried | code-review-rubric-2026-10-02-feat-x.md R1 |' '| R9 | i | Resolved | — |' '| R10 | j | Defer | Q-002 |' '' \
        '## 🟡 Must Address' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' \
        '| A1 | a | 🟡 Open | — |' '| A2 | b | Fixed | — |' '| A3 | c | Acknowledged | revisit if uploads land |' '| A4 | d | Acknowledged | — |' \
        '| A5 | e | Won'"'"'t-Fix | override-log row 6 |' '| A6 | f | Deferred | — |' '| A7 | g | Split | roadmap item gate-2 |' '| A8 | h | Split | Q-777 |' \
        '| A9 | i | Carried | code-review-rubric-2026-10-02-feat-x.md A1 |' '| A10 | j | Accepted-immutable | the bb0030a1 Notes line |'
    rubis "rubric $B: open $RB R1 red: 🔴 Unresolved
rubric $B: open $RB R4 red: Waived
rubric $B: open $RB R6 red: Deferred
rubric $B: open $RB R7 red: Split
rubric $B: open $RB R8 red: Carried
rubric $B: open $RB A1 amber: 🟡 Open
rubric $B: open $RB A4 amber: Acknowledged
rubric $B: open $RB A6 amber: Deferred
rubric $B: open $RB A9 amber: Carried"
}

@test "rubric: a fence line with an info string never closes a fence, a longer fence holds a shorter one, and the red table after both is read; a fix that is partial, has an exception or leaves a remainder is open (brief 2026-11-14-merge-rubric-gate, review 3 A21 A22 A27)" {
    gated feat/x
    rub "$RB" '## 🔴 Must Fix' '' '```' '```bash' '| R0 | hidden | Open |' '```' '' '````' '```' '| R8 | hidden | Open |' '```' '````' '' \
        '| # | Finding | Status | Author note |' '|---|---|---|---|' '| R1 | a | Fixed | — |' '| R2 | b | Open | — |' \
        '| R3 | c | Fixed (partial) | — |' '| R4 | d | Fixed except the merge path | — |' '| R5 | e | Fixed in abc; merge path remains | — |' '| R6 | f | Fixed | not yet on main |'
    # R6: the Author note is not read for a fix (the lib's header says why).
    rubis "rubric $B: open $RB R2 red: Open
rubric $B: open $RB R3 red: Fixed (partial)
rubric $B: open $RB R4 red: Fixed except the merge path
rubric $B: open $RB R5 red: Fixed in abc; merge path remains"
}

@test "rubric: a Carried forward table (rubric.md's template) reads its Now column: a row ID of this file is left to that row, one naming no row is named, a status word is read as the row's status (brief 2026-11-14-merge-rubric-gate, review 3 A24)" {
    gated feat/x
    rub "$RB" '# Code Review Rubric' '' '## ⤴️ Carried forward' '' 'From `docs/reviews/code-review-rubric-2026-09-30-feat-x.md`:' '' \
        '| Prior ID | Tier | Now | Reason |' '|---|---|---|---|' '| A9 | 🟡 | A3 | still open |' '| A13 | 🟡 | Fixed | 1a2b3c4 removed the field |' \
        '| R4 | 🔴 | Waived | no answer yet |' '| A14 | 🟡 | A99 | lost |' '| A15 | 🟡 | Acknowledged | revisit if the field returns |' '' \
        '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |' '' \
        '## 🟡 Must Address' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' '| A3 | c | Open | — |' '| A9 | z | Fixed | — |'
    rubis "rubric $B: open $RB carried:R4 red: Waived
rubric $B: open $RB A3 amber: Open
rubric $B: unread $RB line 12: carried row A14 names A99, which is no red or amber row of this file"
}

@test "rubric: a carried row is left only to a row of its own tier, so a carried red naming an amber stays open as a red; partial fix wordings are open and near-misses stay fixes; an info-string opener is a fence and a closer must be its own character (brief 2026-11-14-merge-rubric-gate, review 4 R3 A28 A30)" {
    gated feat/x
    rub "$RB" '# Code Review Rubric' '' '## ⤴️ Carried forward' '' \
        '| Prior ID | Tier | Now | Reason |' '|---|---|---|---|' '| R4 | 🔴 | A3 | still open |' '| R5 | 🔴 | R1 | fixed there |' \
        '| R6 | 🔴 | R2 | open there |' '| A7 | 🟡 | A3 | closed there |' '| A8 | 🟡 | R1 | TODO at y.sh:2 |' '| A9 | 🟡 | R2 | moved |' '' \
        '## 🔴 Must Fix' '' '```bash' '| # | Finding | Status |' '|---|---|---|' '| R90 | hidden | Open |' '```' '' \
        '```' '~~~' '| # | Finding | Status |' '|---|---|---|' '| R91 | hidden | Open |' '~~~' '```' '' \
        '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |' '| R2 | b | Open |' \
        '| R10 | c | Fixed in part |' '| R11 | d | Fixed mostly |' '| R12 | e | Fixed: no |' '| R13 | f | Fixed in next PR |' \
        '| R14 | g | Fixed (WIP) |' '| R15 | h | Fixed (TBD) |' '| R16 | i | Fixed for bash only |' \
        '| R17 | j | Fixed: no early return |' '| R18 | k | Fixed (next commit: the guard) |' '| R19 | l | Fixed in abc (constants only) |' \
        '| R20 | m | Fixed: no (see R2) |' '| R21 | n | Fixed — no |' '| R22 | o | Resolved: no |' '| R23 | p | Fixed? No |' \
        '| R24 | q | Fixed in the next pass |' '| R25 | r | Fixed in next release |' '| R26 | s | Fixed in next pull request |' '| R27 | t | Fixed in a follow-up PR |' \
        '| R28 | u | Fixed, but only for bash |' '| R29 | v | Fixed (work in progress) |' '| R30 | w | Fixed for the most part |' \
        '| R31 | x | Fixed for bash; only once |' '| R32 | y | Fixed in abc; resolved: no regression |' '| R33 | z | Fixed: applies on the first review only |' '' \
        '## 🟡 Must Address' '' '| # | Finding | Status | Author note |' '|---|---|---|---|' '| A3 | c | Acknowledged | TODO later |'
    # R4 and A9 name a row of the other tier only, so each is read on its own:
    # the red stays open (no answered Q-ID), the amber has no qualifying note.
    # A8 names a red row too, and closes on its own TODO. R6 and A7 are left
    # to R2 and A3; R5 to R1.
    rubis "rubric $B: open $RB R2 red: Open
rubric $B: open $RB R10 red: Fixed in part
rubric $B: open $RB R11 red: Fixed mostly
rubric $B: open $RB R12 red: Fixed: no
rubric $B: open $RB R13 red: Fixed in next PR
rubric $B: open $RB R14 red: Fixed (WIP)
rubric $B: open $RB R15 red: Fixed (TBD)
rubric $B: open $RB R16 red: Fixed for bash only
rubric $B: open $RB R20 red: Fixed: no (see R2)
rubric $B: open $RB R21 red: Fixed — no
rubric $B: open $RB R22 red: Resolved: no
rubric $B: open $RB R23 red: Fixed? No
rubric $B: open $RB R24 red: Fixed in the next pass
rubric $B: open $RB R25 red: Fixed in next release
rubric $B: open $RB R26 red: Fixed in next pull request
rubric $B: open $RB R27 red: Fixed in a follow-up PR
rubric $B: open $RB R28 red: Fixed, but only for bash
rubric $B: open $RB R29 red: Fixed (work in progress)
rubric $B: open $RB R30 red: Fixed for the most part
rubric $B: open $RB carried:R4 red: A3
rubric $B: open $RB carried:A9 amber: R2"
}

# The rubric's "Fact-check runs:" line (brief 2026-11-26-code-review-every-pass;
# its grammar is stated in skills/code-review/references/rubric.md). unrubric
# moves the check's "fact-check-runs" lines into $fcruns. fcris WANT: --check
# passed brief x (the line changes no verdict) and printed exactly WANT as
# those lines, each without its "rubric BRIEF: fact-check-runs " start.
# fcp LINE...: rubric_parse's "runs" record for a file of LINE... ("-" when it
# prints none), its fields after the name joined by " | ". T: a clean rubric's
# table. FCOK: what the check adds after a count it read.
# shellcheck disable=SC2154  # fcruns is set by unrubric (test/lib/build-loop-fixtures.bash)
fcris() {
    chk "$B"; local got; got="$(sed "s|^rubric $B: fact-check-runs ||" <<<"$fcruns")"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "ok $B "* ]] && [ "$got" = "$1" ] && [ -z "$stderr" ] || { echo "want: $1"; echo "got: $got"; show; return 1; }
}
fcp() {
    printf '%s\n' "$@" > "$BATS_TEST_TMPDIR/fcp.md"
    bash -c 'source "$1"; rubric_parse "$2"' _ "$REPO_ROOT/scripts/lib/rubric-check.sh" "$BATS_TEST_TMPDIR/fcp.md" > "$BATS_TEST_TMPDIR/fcp.out" || { echo "rubric_parse failed"; return 1; }
    awk -F'\t' '$1 == "runs" { s = $2; for (i = 3; i <= NF; i++) s = s " | " $i; print s; n++ } END { if (!n) print "-" }' "$BATS_TEST_TMPDIR/fcp.out"
}
T=('## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Fixed |')
FCOK=" (the loop's own count, not checked)"
FCMISS='missing (the rubric has no "Fact-check runs:" line)'
FCBAD='not "Fact-check runs: N, N, ..." (whole numbers from 0 to 99, a comma and one space between them)'

@test "rubric: the Fact-check runs line is printed as written and marked as the loop's own count, last for its rubric; a rubric without it reads missing and still clean; a file with no table, a superseded rubric and one that is no regular file get no such line; the verdict stays ok (brief 2026-11-26-code-review-every-pass)" {
    gated feat/x
    rub "$RB" 'Commit: abc1234' 'Fact-check runs: 1, 1, 3' '' '# Code Review Rubric' '' "${T[@]}"
    fcris "$RB: 1, 1, 3$FCOK"
    [ "$rubric" = "rubric $B: clean $RB: 1 red and 0 amber rows, none open" ] || { echo "$rubric"; return 1; }
    # As printed, with no helper between: the rubric's other lines, then this one, last.
    [ "$(tail -n 2 <<<"$RAWOUT")" = "rubric $B: clean $RB: 1 red and 0 amber rows, none open
rubric $B: fact-check-runs $RB: 1, 1, 3$FCOK" ] || { echo "$RAWOUT"; return 1; }
    # A rubric written before the line existed: missing, not an error, and still clean.
    rub "$RB" 'Commit: abc1234' '' '# Code Review Rubric' '' "${T[@]}"
    fcris "$RB: $FCMISS"
    [ "$rubric" = "rubric $B: clean $RB: 1 red and 0 amber rows, none open" ] || { echo "$rubric"; return 1; }
    # Beside an open row: after that rubric's lines. A file with no red or amber table gets no such
    # line, whatever it holds: its unread line stands alone, as the dev-cycle skill's wording for it expects.
    Q=docs/reviews/q001-code-review-rubric-2026-10-01.md
    rub "$RB" 'Commit: abc1234' 'Loop-pass short-circuit: used at abc1234' 'Fact-check runs: 1' '' '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | Open |'
    rub "$Q" 'Fact-check runs: 3' '' 'Nothing found.'
    fcris "$RB: 1$FCOK"
    [ "$(tail -n 3 <<<"$RAWOUT")" = "rubric $B: open $RB R1 red: Open
rubric $B: fact-check-runs $RB: 1$FCOK
rubric $B: unread $Q: no red or amber table (a heading naming 🔴 Must Fix or 🟡 Must Address, or a Tier column)" ] || { echo "$RAWOUT"; return 1; }
    # A newer dated file supersedes $RB, and $Q becomes a link: neither is read, so neither gets a line.
    N=docs/reviews/code-review-rubric-2026-10-02-feat-x.md
    rub "$N" 'Commit: abc1234' 'Fact-check runs: 1, 3' '' "${T[@]}"
    git checkout -q feat/x && ln -sf ../../work-feat-x.txt "$Q" && commit_all link && git checkout -q main
    fcris "$N: 1, 3$FCOK"
    [ "$rubric" = "rubric $B: superseded $RB by $N (not read)
rubric $B: clean $N: 1 red and 0 amber rows, none open
rubric $B: unread $Q: not a regular file in the tip of feat/x" ] || { echo "$rubric"; return 1; }
}

@test "rubric: a near-miss the reader takes for an attempt at the Fact-check runs line is named malformed with its line number, never read as numbers; one in a code fence, in a table, mid-sentence, behind a numbered list mark or a plus sign, or with markup after a blank before the colon, is no attempt and gives no runs record; 0, 99, one number, blanks at the line's end and a CRLF end are read (brief 2026-11-26-code-review-every-pass)" {
    while IFS= read -r l; do
        [ "$(fcp 'Commit: abc1234' "$l" '' "${T[@]}")" = "malformed | 2" ] || { echo "not malformed: [$l]: $(fcp 'Commit: abc1234' "$l" '' "${T[@]}")"; return 1; }
    done <<'LINES'
**Fact-check runs:** 1, 3
**Fact-check runs**: 1, 3
- Fact-check runs: 1, 3
> Fact-check runs: 1, 3
## Fact-check runs: 1, 3
 Fact-check runs: 1, 3
fact-check runs: 1, 3
Fact-Check Runs: 1, 3
Fact-check runs : 1, 3
Fact-check runs: 1,3
Fact-check runs: 1 , 3
Fact-check runs:  1, 3
Fact-check runs:1, 3
Fact-check runs: 1, 3,
Fact-check runs: 1; 3
Fact-check runs: one, three
Fact-check runs: 01, 3
Fact-check runs: 100
Fact-check runs: -1
Fact-check runs: 1, 3 (the final pass at k=3)
Fact-check runs: 1, 3.
Fact-check runs:
LINES
    # Written out, since an editor may strip them from a list: a colon and one blank with no number, and a
    # line led by a no-break space or a zero-width space (a paste; review pass 1, C6 and C9).
    [ "$(fcp 'Commit: abc1234' 'Fact-check runs: ' '' "${T[@]}")" = "malformed | 2" ]
    [ "$(fcp 'Commit: abc1234' $'\xC2\xA0Fact-check runs: 1, 3' '' "${T[@]}")" = "malformed | 2" ]
    [ "$(fcp 'Fact-check runs: 1, 3' $'\xE2\x80\x8BFact-check runs: 3' '' "${T[@]}")" = "repeated | 1, 2 | 2" ]
    # No attempt at the line: these read as missing (no "runs" record).
    for l in '| Fact-check runs: | 3 |' 'The Fact-check runs: 1, 3' 'Fact-check run: 1' 'Fact-check runs 1, 3' 'Fact-check reruns: 1' '1. Fact-check runs: 1, 3' '+ Fact-check runs: 1, 3' 'Fact-check runs *: 1, 3'; do
        [ "$(fcp "$l" '' "${T[@]}")" = "-" ] || { echo "read as an attempt: [$l]"; return 1; }
    done
    [ "$(fcp 'Commit: abc1234' '' '```' 'Fact-check runs: 1, 3' '```' '' '~~~text' '**Fact-check runs:** 9' '~~~' '' "${T[@]}")" = "-" ]
    # Read: the boundary numbers, one number, blanks at the end, a CRLF end, and a line below the tables.
    [ "$(fcp 'Fact-check runs: 0' '' "${T[@]}")" = "ok | 0" ]
    [ "$(fcp 'Fact-check runs: 99, 0, 10' '' "${T[@]}")" = "ok | 99, 0, 10" ]
    [ "$(fcp 'Fact-check runs: 3' '' "${T[@]}")" = "ok | 3" ]
    [ "$(fcp $'Fact-check runs: 1, 1, 3 \t ' '' "${T[@]}")" = "ok | 1, 1, 3" ]
    [ "$(fcp $'Fact-check runs: 1, 3\r' '' "${T[@]}")" = "ok | 1, 3" ]
    [ "$(fcp "${T[@]}" '' 'Fact-check runs: 1, 3')" = "ok | 1, 3" ]
    # Through --check: the malformed line is named, its text is not printed, and the rubric still reads clean.
    gated feat/x
    rub "$RB" 'Commit: abc1234' '**Fact-check runs:** 1, 3' '' "${T[@]}"
    fcris "$RB: malformed line 2: $FCBAD"
    [ "$rubric" = "rubric $B: clean $RB: 1 red and 0 amber rows, none open" ] || { echo "$rubric"; return 1; }
}

@test "rubric: a Fact-check runs line present twice or more is named repeated with its line numbers, well formed or not, and neither is picked (brief 2026-11-26-code-review-every-pass)" {
    [ "$(fcp 'Commit: abc1234' 'Fact-check runs: 1, 3' '' "${T[@]}" '' 'Fact-check runs: 1, 3')" = "repeated | 2, 10 | 2" ]
    [ "$(fcp 'Fact-check runs: 1' '**Fact-check runs:** 3' 'Fact-check runs: 1, 3')" = "repeated | 1, 2, 3 | 3" ]
    [ "$(fcp 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1')" = "repeated | 1, 2, 3, 4, 5 | 5" ]
    [ "$(fcp 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 1' 'Fact-check runs: 3')" = "repeated | 1, 2, 3, 4, 5, ... | 7" ]
    gated feat/x
    rub "$RB" 'Commit: abc1234' 'Fact-check runs: 1' 'Fact-check runs: 1, 3' '' "${T[@]}"
    fcris "$RB: repeated on lines 2, 3 (2 lines, where one is expected)"
    [ "$rubric" = "rubric $B: clean $RB: 1 red and 0 amber rows, none open" ] || { echo "$rubric"; return 1; }
}

@test "rubric_parse reads the Fact-check runs line of the rubric format's worked example, test/skills/code-review/rubric-current-format.md (brief 2026-11-26-code-review-every-pass)" {
    run bash -c 'source "$1"; rubric_parse "$2"' _ "$REPO_ROOT/scripts/lib/rubric-check.sh" "$REPO_ROOT/test/skills/code-review/rubric-current-format.md"
    [ "$status" -eq 0 ] && grep -qxF $'runs\tok\t1, 3' <<<"$output" || { echo "$output"; return 1; }
}
