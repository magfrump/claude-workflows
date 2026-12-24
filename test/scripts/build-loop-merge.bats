#!/usr/bin/env bats
# @category fast
# Contract tests for build-loop.sh --merge (U3a2) and --merge --approved (U3a3), each in a throwaway repo
# under $BATS_TEST_TMPDIR (test/lib/build-loop-fixtures.bash).

bats_require_minimum_version 1.5.0
load ../lib/build-loop-fixtures

setup() { bl_setup; }

# mrg ARG...: run build-loop.sh --merge. show: what a failed test prints, the history included.
mrg() { run --separate-stderr bash "$BL" --merge "$@"; unrubric; }
show() { echo "status $status"; echo "$output"; echo "$stderr"; git -c log.date=default log --oneline --graph --all; }
# sm [PATHS]: self-merge on, brief x (self-merge, feat/x, Paths: PATHS or feat/x's file) and feat/x
# with one commit; B is the brief's path, T the tip, M main's commit, TR the merged tree.
sm() {
    settings "Build-loop policy: self-merge" "Self-merge never: none"
    brief x "Status: open" "Branch: feat/x" "Policy: self-merge" "Paths: ${1:-work-feat-x.txt}"; work feat/x
    T="$(git rev-parse feat/x)"; M="$(git rev-parse main)"; TR="$(git merge-tree --write-tree main feat/x)"
}
# orch: a worktree detached at main, as the orchestrator's own; the test moves into it.
orch() { git worktree add -q --detach "$BATS_TEST_TMPDIR/o" main && cd "$BATS_TEST_TMPDIR/o" || return 1; }
# shim WHEN ACTION: a git (used as PATH="$SHIM:$PATH" mrg ...) that runs ACTION (shell; REAL is
# the real git) once, before the first call whose arguments hold WHEN.
SHIM_REAL="$(command -v git)"
shim() {
    SHIM="$BATS_TEST_TMPDIR/bin"; mkdir -p "$SHIM"; rm -f "$SHIM/fired"
    { echo '#!/usr/bin/env bash'; echo "REAL='$SHIM_REAL'; D='$SHIM'"
      echo "if [[ \"\$*\" == *'$1'* && ! -e \"\$D/fired\" ]]; then : > \"\$D/fired\"; $2; fi"
      echo 'exec "$REAL" "$@"'; } > "$SHIM/git"
    chmod +x "$SHIM/git"
}
FNOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
# refused WHY: --merge refused brief x with WHY, listed feat/x's path, and left main at M.
refused() {
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $1" ] && [ "${lines[1]}" = "path $B A work-feat-x.txt" ] \
        && [ "$(git rev-parse main)" = "$M" ] || { echo "want: $1"; show; return 1; }
}

@test "--merge lands a self-merge brief by compare-and-swap when no worktree has main checked out: parents, tree, message, trailer; a second run refuses (T22, G13, U3a2)" {
    sm; git checkout -q --detach main
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "$output" = "merged $B $T $TR $n
path $B A work-feat-x.txt" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(git rev-parse "$n^1") $(git rev-parse "$n^2") $(git rev-parse "$n^{tree}")" = "$M $T $TR" ]
    [ "$(git log -1 --format=%B "$n")" = "Merge branch 'feat/x' (build-loop self-merge)

Build-loop-gate: 2026-10-01-x" ]
    [ "$(git log -1 --format='%an %ae %cn %ce' "$n")" = "t t@example.invalid t t@example.invalid" ]
    [ "$(git rev-parse HEAD)" = "$M" ] && [ "$(git reflog -1 --format=%gs main)" = "build-loop: self-merge of 2026-10-01-x" ]
    mrg "$B" --expect "$T"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: its branch feat/x has no commit the default branch lacks" ] && [ "$(git rev-parse main)" = "$n" ] || { show; return 1; }
}

@test "--merge lands under the owner's ordinary git setup: lfs filter config, merge and diff settings, an include, a husky hooksPath, SSH signing, autocrlf, a sparse checkout, duplicate objects; no hook runs (brief 2026-11-01-relax-gate-git-state)" {
    sm; echo top > top.txt && echo '*.bin filter=lfs' > .gitattributes && echo data > a.bin && commit_all top
    M="$(git rev-parse main)"; TR="$(git merge-tree --write-tree main feat/x)"
    # cat stands in for git-lfs; the clean filter leaves a mark, so the setup is shown in effect.
    git config filter.lfs.clean "touch '$BATS_TEST_TMPDIR/clean-ran'; cat"; git config filter.lfs.smudge cat; git config filter.lfs.required true
    git config merge.conflictStyle diff3; git config diff.algorithm histogram
    printf '[user]\n\tname = t\n' > "$BATS_TEST_TMPDIR/inc"; git config include.path "$BATS_TEST_TMPDIR/inc"
    mkdir -p .husky; for h in post-merge reference-transaction; do printf '#!/bin/sh\ntouch "%s/hook-ran"\n' "$BATS_TEST_TMPDIR" > ".husky/$h"; chmod +x ".husky/$h"; done
    echo '.husky/' >> .git/info/exclude; git config core.hooksPath .husky
    git config gpg.format ssh; git config gpg.ssh.program "$BATS_TEST_TMPDIR/nowhere"; git config commit.gpgSign true
    git config core.autocrlf true; git sparse-checkout set --no-cone /docs/ /work-feat-x.txt /a.bin /.gitattributes
    git repack -adq; git rev-parse "main:$B" | git pack-objects -q .git/objects/pack/pack >/dev/null
    touch -d '2000-01-01' a.bin; rm -f "$BATS_TEST_TMPDIR/clean-ran"
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $TR $n" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(git rev-parse HEAD)" = "$n" ] && [ ! -e "$BATS_TEST_TMPDIR/hook-ran" ] || { echo "HEAD or a hook"; return 1; }
    [ -e "$BATS_TEST_TMPDIR/clean-ran" ] || { echo "the clean filter never ran, so the setup was not in effect"; return 1; }
}

@test "--merge reads W's tracked files without its filter drivers, so a planted clean filter cannot hide an edit the fast-forward would overwrite; the way forward is named (brief 2026-12-03-gate-pin-filter-drivers)" {
    echo base > shared.txt && commit_all shared; sm "work-feat-x.txt shared.txt"
    git checkout -q feat/x && echo landed > shared.txt && commit_all landed && git checkout -q main
    T="$(git rev-parse feat/x)"; orch
    # A clean filter that prints main's bytes whatever the file holds: the owner's own git status sees no
    # edit of the same size (a size change alone shows as one).
    git config filter.lie.clean "touch '$BATS_TEST_TMPDIR/clean-ran'; echo base"; echo 'shared.txt filter=lie' > "$R/.git/info/attributes"
    echo edit > "$R/shared.txt"; touch -d '2000-01-01' "$R/shared.txt"
    [ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] && [ -e "$BATS_TEST_TMPDIR/clean-ran" ] || { echo "the setup was not in effect"; return 1; }
    rm -f "$BATS_TEST_TMPDIR/clean-ran"; touch -d '2001-01-01' "$R/shared.txt"
    mrg "$B" --expect "$T"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: the worktree with the default branch checked out has tracked edits the land can neither carry nor restore: shared.txt$FNOTE" ] \
        && [ "$(git rev-parse main)" = "$M" ] && [ "$(cat "$R/shared.txt")" = edit ] && [ ! -e "$BATS_TEST_TMPDIR/clean-ran" ] || { show; return 1; }
}

@test "--merge into W refuses with GIT_DIR set in the caller's environment, before reading W's filter drivers from it (a submodule's status would drop it and run its own filter unpinned; brief 2026-12-03-gate-pin-filter-drivers, final security F1)" {
    rv; git checkout -q main && orch; M="$(git rev-parse main)"
    GIT_DIR="$R/.git" mrg "$B" --expect "$T" --approved Q-001
    [ "$status" -eq 2 ] && [[ "${lines[0]}" == "refuse $B: "*"GIT_DIR is set in the caller's environment, so git can read another repository, work tree, index or object store" ]] \
        && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
}

@test "--merge into W in a git-lfs-shaped repository (filter.lfs.required true): no refusal, and the fast-forward writes W's new files through the smudge filter, as the owner's git would (brief 2026-12-03-gate-pin-filter-drivers)" {
    echo '*.bin filter=lfs' > .gitattributes
    git config filter.lfs.clean "sed s/^content/pointer/"; git config filter.lfs.smudge "touch '$BATS_TEST_TMPDIR/smudge-ran'; sed s/^pointer/content/"
    git config filter.lfs.required true; commit_all attrs; sm "work-feat-x.txt b.bin"
    git checkout -q feat/x && echo content > b.bin && commit_all bin && git checkout -q main
    T="$(git rev-parse feat/x)"; M="$(git rev-parse main)"; TR="$(git merge-tree --write-tree main feat/x)"; orch
    [ "$(git cat-file blob feat/x:b.bin)" = pointer ] || { echo "the lfs shape was not set up"; return 1; }
    rm -f "$BATS_TEST_TMPDIR/smudge-ran"
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $TR $n" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(cat "$R/b.bin")" = content ] && [ -e "$BATS_TEST_TMPDIR/smudge-ran" ] || { echo "W holds $(cat "$R/b.bin")"; return 1; }
}

@test "--merge leaves main where another writer moved it between the check and the swap, and refuses git state planted after the check (T22, G17, row 494, U3a2)" {
    sm; git checkout -q --detach main
    o="$(git commit-tree "$(git rev-parse 'main^{tree}')" -p main -m other)"
    shim update-ref "\"\$REAL\" update-ref refs/heads/main $o"
    PATH="$SHIM:$PATH" mrg "$B" --expect "$T"; M="$o" refused "the default branch moved after the check, or could not be updated; it was left as it is"
    git update-ref refs/heads/main "$M"
    # Moved before land's default_gate re-run: still the compare-and-swap's refusal, not a non-commit (U3b1 B4).
    shim commit-tree "\"\$REAL\" --git-dir='$R/.git' update-ref refs/heads/main $o"
    PATH="$SHIM:$PATH" mrg "$B" --expect "$T"; M="$o" refused "the default branch moved after the check, or could not be updated; it was left as it is"
    git update-ref refs/heads/main "$M"
    # A concurrent session that leaves a shallow clone (commit-tree runs in the gate repository).
    shim commit-tree "echo $M > '$R/.git/shallow'"
    PATH="$SHIM:$PATH" mrg "$B" --expect "$T"; refused "the git state changed after the check (refuse state shallow: a shallow clone, whose history the gate cannot read whole)"
    # A symbolic default branch refuses before any brief (final security F3).
    rm "$R/.git/shallow"; git update-ref refs/heads/trunk "$M" && git symbolic-ref refs/heads/main refs/heads/trunk
    mrg "$B" --expect "$T"; [ "$status" -eq 2 ] && [ "$output" = "refuse state default-branch: refs/heads/main is a symbolic ref" ] && [ "$(git rev-parse trunk)" = "$M" ] || { show; return 1; }
}

@test "--merge refuses a review brief and a caller git knows no identity for, takes the identity from the caller's global config, and needs one brief and --expect (U3a2)" {
    sm; git checkout -q --detach main
    noid=(env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL)
    run --separate-stderr "${noid[@]}" bash "$BL" --merge "$B" --expect "$T"; refused "git knows no author or committer identity (GIT_AUTHOR_NAME and the like, or user.name and user.email in git config)"
    # Names set but the email only in EMAIL: git would take it (and on other hosts guess from the domain); user.useConfigOnly refuses.
    run --separate-stderr "${noid[@]}" GIT_AUTHOR_NAME=n GIT_COMMITTER_NAME=n EMAIL=e@example.invalid bash "$BL" --merge "$B" --expect "$T"; refused "git knows no author or committer identity (GIT_AUTHOR_NAME and the like, or user.name and user.email in git config)"
    printf '[user]\n\tname = g\n\temail = g@example.invalid\n' > "$BATS_TEST_TMPDIR/gc"
    run --separate-stderr "${noid[@]}" GIT_CONFIG_GLOBAL="$BATS_TEST_TMPDIR/gc" bash "$BL" --merge "$B" --expect "$T"
    [ "$status" -eq 0 ] && [ "$(git log -1 --format='%an %ae %cn %ce' main)" = "g g@example.invalid g g@example.invalid" ] || { show; return 1; }
    git update-ref refs/heads/main "$M"
    # A name with only committer.email set: the author's email would be empty (final fact-check 5).
    printf '[user]\n\tname = g\n[committer]\n\temail = c@example.invalid\n' > "$BATS_TEST_TMPDIR/gc2"
    run --separate-stderr "${noid[@]}" GIT_CONFIG_GLOBAL="$BATS_TEST_TMPDIR/gc2" bash "$BL" --merge "$B" --expect "$T"; refused "git knows no author or committer identity (GIT_AUTHOR_NAME and the like, or user.name and user.email in git config)"
    git checkout -q main && settings "Build-loop policy: review" "Self-merge never: none" && git checkout -q --detach main
    M="$(git rev-parse main)"
    mrg "$B" --expect "$T"; refused "the brief's policy is review; --merge lands it only with --approved Q-NNN"
    for args in "$B" "--expect $T" "$B $B --expect $T"; do
        read -ra av <<<"$args"; mrg "${av[@]}"
        [ "$status" -eq 1 ] && [[ "$stderr" == "--merge takes one brief path and --expect SHA "* ]] || { show; return 1; }
    done
}

@test "--merge fast-forwards the worktree that has main checked out, from it or from another, keeping an unrelated untracked file; a worktree on another branch is left alone (T23, F50, U3a2)" {
    sm; echo u > unrelated.txt
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $TR $n" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(git rev-parse HEAD)" = "$n" ] && [ "$(cat work-feat-x.txt)" = feat/x ] && [ -f unrelated.txt ] && [ -z "$(git status --porcelain --untracked-files=no)" ]
    git reset -q --hard "$M"; orch
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [ "$(git -C "$R" rev-parse HEAD)" = "$(git rev-parse main)" ] && [ "$(cat "$R/work-feat-x.txt")" = feat/x ] || { show; return 1; }
    [ "$(git reflog -1 --format=%gs main)" = "build-loop: self-merge of 2026-10-01-x: Fast-forward" ]
    # No maintenance repack started by the gate (i2 performance F1); then a --squash mergeOptions is cleared (i1 security F1).
    git -C "$R" reset -q --hard "$M" && git config maintenance.auto true && git config maintenance.loose-objects.enabled true && git config maintenance.loose-objects.auto 1
    np="$(find "$R/.git/objects/pack" -type f | wc -l)"
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [ "$(find "$R/.git/objects/pack" -type f | wc -l)" = "$np" ] || { show; return 1; }
    git -C "$R" reset -q --hard "$M" && git config branch.main.mergeOptions --squash
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [ "$(git -C "$R" rev-parse HEAD)" = "$(git rev-parse main)" ] && [ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] || { show; return 1; }
    git -C "$R" reset -q --hard "$M" && git -C "$R" checkout -q -b feat/y
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [ "$(git -C "$R" symbolic-ref HEAD)" = refs/heads/feat/y ] && [ "$(git -C "$R" rev-parse HEAD)" = "$M" ] || { show; return 1; }
}

@test "--merge refuses when the worktree with main checked out is mid an operation, or holds a file at a path the merge adds; or a worktree rebases or bisects main (T23, F29, F50, U3a2)" {
    sm; orch
    in="the worktree with the default branch checked out"
    echo u > "$R/work-feat-x.txt"; mrg "$B" --expect "$T"; refused "$in holds an untracked or ignored work-feat-x.txt, a path the merge adds"
    echo work-feat-x.txt > "$R/.git/info/exclude"; mrg "$B" --expect "$T"; refused "$in holds an untracked or ignored work-feat-x.txt, a path the merge adds"
    rm "$R/work-feat-x.txt"; for f in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_START; do
        echo "$M" > "$R/.git/$f"; mrg "$B" --expect "$T"; refused "$in is in the middle of a merge, cherry-pick, revert, rebase or bisect ($f)"; rm "$R/.git/$f"
    done
    for f in rebase-merge rebase-apply sequencer; do
        mkdir "$R/.git/$f"; mrg "$B" --expect "$T"; refused "$in is in the middle of a merge, cherry-pick, revert, rebase or bisect ($f)"; rmdir "$R/.git/$f"
    done
    a="$R/.git/worktrees/o"
    mkdir "$a/rebase-merge" && echo refs/heads/main > "$a/rebase-merge/head-name"
    mrg "$B" --expect "$T"; refused "a worktree is rebasing the default branch"
    # A CR git's rebase --abort strips (final security F2).
    printf 'refs/heads/main\r\n' > "$a/rebase-merge/head-name"; mrg "$B" --expect "$T"; refused "a worktree is rebasing the default branch"
    # A paused rebase --update-refs of another branch that will move main (i2 security F2).
    printf 'refs/heads/feat/z\n' > "$a/rebase-merge/head-name"; printf 'refs/heads/main\n%s\n%s\n' "$M" "$M" > "$a/rebase-merge/update-refs"
    mrg "$B" --expect "$T"; refused "a worktree is rebasing the default branch"
    # State that exists but cannot be read as a plain file refuses (final fact-check 8, 9; security F2).
    hn="a worktree's git state (rebase-merge/head-name) cannot be read"; rm "$a/rebase-merge/update-refs"
    chmod 000 "$a/rebase-merge/head-name"; mrg "$B" --expect "$T"; refused "$hn"; rm -f "$a/rebase-merge/head-name"
    mkdir "$a/rebase-merge/head-name"; mrg "$B" --expect "$T"; refused "$hn"
    chmod 000 "$a/rebase-merge"; mrg "$B" --expect "$T"; refused "a worktree's git directory or rebase state cannot be read"; chmod 755 "$a/rebase-merge"; rm -r "$a/rebase-merge"
    echo x > "$a/BISECT_START"; chmod 000 "$a/BISECT_START"; mrg "$B" --expect "$T"; refused "a worktree's git state (BISECT_START) cannot be read"; rm -f "$a/BISECT_START"
    x="$R/.git/worktrees/.x"; mkdir -p "$x/rebase-merge" && echo refs/heads/main > "$x/rebase-merge/head-name" && echo "$M" > "$x/HEAD" && echo ../.. > "$x/commondir"
    mrg "$B" --expect "$T"; refused "a worktree is rebasing the default branch"
    chmod 000 "$x/rebase-merge"; mrg "$B" --expect "$T"; refused "a worktree's git directory or rebase state cannot be read"; chmod 755 "$x/rebase-merge"; rm -r "$x"
    echo main > "$a/BISECT_START"; mrg "$B" --expect "$T"; refused "a worktree is bisecting from the default branch"
    echo feat/x > "$a/BISECT_START"; mrg "$B" --expect "$T"; [ "$status" -eq 0 ] || { show; return 1; }
}

@test "--merge carries tracked edits at paths the merge leaves alone, restores an unstaged edit holding the landed bytes, and refuses a staged or other edit at a path the merge changes, naming it (brief 2026-12-01-land-carries-safe-edits)" {
    echo base > shared.txt && commit_all shared; sm "work-feat-x.txt shared.txt"
    git checkout -q feat/x && echo landed > shared.txt && commit_all landed && git checkout -q main
    T="$(git rev-parse feat/x)"; TR="$(git merge-tree --write-tree main feat/x)"; orch
    W="the worktree with the default branch checked out has tracked edits the land can neither carry nor restore:"
    nref() { [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $W $1" ] && [ "$(git rev-parse main)" = "$M" ] || { echo "want: $1"; show; return 1; }; }
    echo other > "$R/shared.txt"; echo d >> "$R/docs/dev-cycle.md"; mrg "$B" --expect "$T"; nref shared.txt
    [ "$(cat "$R/shared.txt")" = other ] || return 1
    # The landed bytes, but staged: the index differs from HEAD there.
    echo landed > "$R/shared.txt"; git -C "$R" add shared.txt; mrg "$B" --expect "$T"; nref shared.txt
    git -C "$R" reset -q -- shared.txt
    # An unmerged path the merge leaves alone refuses too: the fast-forward could not carry it.
    b="$(git rev-parse HEAD:docs/dev-cycle.md)"; printf '0 %s 0\tdocs/dev-cycle.md\n100644 %s 1\tdocs/dev-cycle.md\n100644 %s 2\tdocs/dev-cycle.md\n' "$(git rev-parse HEAD:shared.txt | tr 0-9a-f 0)" "$b" "$b" | git -C "$R" update-index --index-info
    mrg "$B" --expect "$T"; nref docs/dev-cycle.md; git -C "$R" add docs/dev-cycle.md
    # Bytes that change after the check are left as they are (the shim writes them just before the merge commit).
    shim commit-tree "echo late > '$R/shared.txt'"; PATH="$SHIM:$PATH" mrg "$B" --expect "$T"
    [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: shared.txt changed after the check, or could not be restored, in the worktree with the default branch checked out" ] && [ "$(cat "$R/shared.txt")" = late ] || { show; return 1; }
    echo landed > "$R/shared.txt"
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $TR $n" ] && [ "${lines[1]}" = "restored shared.txt" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(git -C "$R" rev-parse HEAD)" = "$n" ] && [ "$(cat "$R/shared.txt")" = landed ] && [ "$(git -C "$R" status --porcelain --untracked-files=no)" = "M  docs/dev-cycle.md" ] || { show; return 1; }
}

@test "--merge refuses a file or link where the merge adds a directory, and a worktree registered on main that is missing or has its work tree elsewhere (T23, U3a2; i1 security)" {
    sm "work-feat-x.txt sub/"; git checkout -q feat/x && mkdir sub && echo f > sub/f.txt && commit_all sub && git checkout -q main
    T="$(git rev-parse feat/x)"; TR="$(git merge-tree --write-tree main feat/x)"; orch
    in="the worktree with the default branch checked out"
    nref() { [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: $1" ] && [ "$(git rev-parse main)" = "$M" ] || { echo "want: $1"; show; return 1; }; }
    echo f > "$R/sub"; mrg "$B" --expect "$T"; nref "$in holds sub, where the merge adds a directory"; rm "$R/sub"
    ln -s "$BATS_TEST_TMPDIR" "$R/sub"; mrg "$B" --expect "$T"; nref "$in holds sub, where the merge adds a directory"; rm "$R/sub"
    mkdir "$BATS_TEST_TMPDIR/elsewhere" && git -C "$R" config core.worktree "$BATS_TEST_TMPDIR/elsewhere"
    mrg "$B" --expect "$T"; nref "$in is missing, not its own top level, not the one whose git directory names the branch, or not on it at $M"; git -C "$R" config --unset core.worktree
    git -C "$R" checkout -q --detach && git worktree add -q "$BATS_TEST_TMPDIR/w2" main
    # w2's .git names a copy of its admin dir outside worktrees/: on main at M, but not the git dir that counted (rubric G6).
    cp -r "$R/.git/worktrees/w2" "$BATS_TEST_TMPDIR/rogue" && echo "$R/.git" > "$BATS_TEST_TMPDIR/rogue/commondir" && echo "gitdir: $BATS_TEST_TMPDIR/rogue" > "$BATS_TEST_TMPDIR/w2/.git"; mrg "$B" --expect "$T"; nref "$in is missing, not its own top level, not the one whose git directory names the branch, or not on it at $M"; echo "gitdir: $R/.git/worktrees/w2" > "$BATS_TEST_TMPDIR/w2/.git"
    # Its gitdir file gone, git worktree list drops w2, which still has main checked out (final security F1).
    mv "$R/.git/worktrees/w2/gitdir" "$BATS_TEST_TMPDIR/gd"; mrg "$B" --expect "$T"; nref "a worktree has the default branch checked out that git worktree list does not show"
    # Its HEAD as git reads it (confirming security 1, 2): "ref:" then a newline; on a symbolic alias of main.
    printf 'ref:\nrefs/heads/main\n' > "$R/.git/worktrees/w2/HEAD"; mrg "$B" --expect "$T"; nref "a worktree has the default branch checked out that git worktree list does not show"
    git symbolic-ref refs/heads/alias refs/heads/main && echo 'ref: refs/heads/alias' > "$R/.git/worktrees/w2/HEAD"; mrg "$B" --expect "$T"; nref "a worktree has the default branch checked out that git worktree list does not show"
    echo 'ref: refs/heads/main' > "$R/.git/worktrees/w2/HEAD"; git update-ref -d --no-deref refs/heads/alias; mv "$BATS_TEST_TMPDIR/gd" "$R/.git/worktrees/w2/gitdir"; rm -rf "$BATS_TEST_TMPDIR/w2"
    mrg "$B" --expect "$T"; nref "$in is missing"
}

@test "--merge lands in a bare repository whose worktree is detached or on main, and refuses one listed bare with an index (U3a2 confirming security 4)" {
    sm; git clone -q --bare "$R" "$BATS_TEST_TMPDIR/b.git" && cd "$BATS_TEST_TMPDIR/b.git" && git worktree add -q --detach ../bo main && cd ../bo || return 1
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [[ "${lines[0]}" == "merged $B "* ]] || { show; return 1; }
    git -C ../b.git update-ref refs/heads/main "$M"; git -C ../b.git worktree add -q ../bw main
    mrg "$B" --expect "$T"; [ "$status" -eq 0 ] && [ "$(git -C ../bw rev-parse HEAD)" = "$(git rev-parse main)" ] || { show; return 1; }
    git -C ../b.git update-ref refs/heads/main "$M"; git -C ../bw reset -q --hard "$M"; : > ../b.git/index
    mrg "$B" --expect "$T"; [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: the repository lists as bare but has an index" ] || { show; return 1; }
}

# approve ID SLUG [STATUS [ANSWER]]: docs/working/questions.md holding one entry "### ID · SLUG" with
# that Status (ANSWERED) and answer line ("ID: [1]"), committed on main; the checkout is left
# detached at main, and M is main's commit.
approve() {
    git checkout -q main && mkdir -p docs/working \
        && printf '### %s \302\267 %s\n**Needs:** you: judgment \302\267 **Opened:** 2026-10-01 \302\267 **Status:** %s\n\nMerge it?\n\n%s\n' \
            "$1" "$2" "${3:-ANSWERED}" "${4:-$1: [1]}" > docs/working/questions.md \
        && commit_all "answer $1" && git checkout -q --detach main && M="$(git rev-parse main)"
}
# rv [FILE]: review policy, brief x (no Policy: line, so review) and feat/x with one commit (and a
# second adding FILE, when given), then Q-001 answered [1] as merge-2026-10-01-x-SHA12 (S); T the tip,
# TR the merged tree.
rv() {
    settings "Build-loop policy: review"; brief x "Status: open" "Branch: feat/x"; work feat/x
    [[ -z "${1:-}" ]] || { git checkout -q feat/x && mkdir -p "$(dirname "$1")" && echo g > "$1" && commit_all gate && git checkout -q main; }
    T="$(git rev-parse feat/x)"; S="merge-2026-10-01-x-${T:0:12}"; approve Q-001 "$S"
    TR="$(git merge-tree --write-tree main feat/x)"
}

@test "--merge --approved lands a review brief on Q-NNN answered [1] under merge-STEM-SHA12: message, trailers, reflog (T35, U3a3)" {
    rv
    mrg "$B" --expect "$T" --approved Q-001; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "$output" = "merged $B $T $TR $n
path $B A work-feat-x.txt" ] && [ -z "$stderr" ] || { show; return 1; }
    [ "$(git rev-parse "$n^1") $(git rev-parse "$n^2") $(git rev-parse "$n^{tree}")" = "$M $T $TR" ]
    [ "$(git log -1 --format=%B "$n")" = "Merge branch 'feat/x' (build-loop approved merge)

Build-loop-gate: 2026-10-01-x
Build-loop-approved: Q-001" ]
    [ "$(git reflog -1 --format=%gs main)" = "build-loop: approved merge of 2026-10-01-x" ]
}

@test "--merge --approved lands what the owner reviewed: a .github/ file, a .gitignore and a symlink; a path with a newline still refuses (brief 2026-11-02-relax-grammar-and-loop-prompt G39/G40)" {
    settings "Build-loop policy: review"; brief x "Status: open" "Branch: feat/x"; work feat/x
    git checkout -q feat/x && mkdir -p .github/workflows && echo ci > .github/workflows/ci.yml && echo '*.tmp' > .gitignore \
        && ln -s work-feat-x.txt link && commit_all owner-reviewed && git checkout -q main
    T="$(git rev-parse feat/x)"; approve Q-001 "merge-2026-10-01-x-${T:0:12}"; M="$(git rev-parse main)"
    mrg "$B" --expect "$T" --approved Q-001; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $(git merge-tree --write-tree "$M" "$T") $n" ] \
        && [ "$(git ls-tree "$n" link | cut -c1-6)" = 120000 ] && [ "$(git show "$n:.gitignore")" = '*.tmp' ] \
        && printf '%s\n' "$output" | grep -qxF "path $B A .github/workflows/ci.yml" \
        && printf '%s\n' "$output" | grep -qxF "path $B A link (symlink)" || { show; return 1; }
    # A name no checkout can hold safely still refuses.
    git update-ref refs/heads/main "$M"; git checkout -q -f main
    git checkout -q feat/x && echo x > "$(printf 'n\nl.md')" && commit_all newline && git checkout -q main
    T="$(git rev-parse feat/x)"; approve Q-001 "merge-2026-10-01-x-${T:0:12}"
    mrg "$B" --expect "$T" --approved Q-001
    [ "$status" -eq 2 ] && printf '%s\n' "$output" | grep -qxF "deny $B A ?: not a path a checkout can hold (a control character, an empty, . or .. part, or a .git part)" \
        && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
}

@test "--merge --approved runs the N rules only: a self-merge brief lands past its never glob, its Paths: line and the checkout rule; a cycle file still refuses (T35, row 653, U3a3)" {
    settings "Build-loop policy: self-merge" "Self-merge never: work-*"
    brief x "Status: open" "Branch: feat/x" "Policy: self-merge" "Paths: none"; work feat/x
    T="$(git rev-parse feat/x)"; approve Q-001 "merge-2026-10-01-x-${T:0:12}"
    git checkout -q feat/x  # the checkout is not at main's commit: a self-merge --check refuses it
    mrg "$B" --expect "$T"
    [ "$status" -eq 2 ] && [[ "${lines[0]}" == "refuse $B: a self-merge brief needs --check run from a clean checkout"* ]] && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
    mrg "$B" --expect "$T" --approved Q-001
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $(git merge-tree --write-tree "$M" "$T") $(git rev-parse main)" ] \
        && [ "${lines[1]}" = "path $B A work-feat-x.txt" ] || { show; return 1; }
    # A cycle file still refuses: the roadmap, and the questions file an approval is read from (i1 security).
    git update-ref refs/heads/main "$M"; git checkout -q feat/x && mkdir -p docs/working && echo r > docs/roadmap.md && echo q > docs/working/questions-archive.md && commit_all cycle
    T="$(git rev-parse feat/x)"; approve Q-001 "merge-2026-10-01-x-${T:0:12}"
    mrg "$B" --expect "$T" --approved Q-001
    [ "$status" -eq 2 ] && [[ "${lines[0]}" == "refuse $B: 2 of 3 changed paths refused in the merge of $T "* ]] \
        && printf '%s\n' "$output" | grep -qxF "deny $B A docs/roadmap.md: one of the dev cycle's own files" \
        && printf '%s\n' "$output" | grep -qxF "deny $B A docs/working/questions-archive.md: one of the dev cycle's own files" \
        && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
}

@test "--merge --approved takes an answer from the owner's answers file on the default branch, as --check-answer reads it, and a refusal names the file and line (briefs 2026-11-20-answers-file-route, 2026-12-03-check-answer-contract-table)" {
    rv; no="Q-001 does not approve this merge"; from=" (from docs/human-author/answers-a.txt:1)"
    approve Q-001 "$S" OPEN; git checkout -q main; mkdir -p docs/human-author
    printf 'Q-001: [2]\n' > docs/human-author/answers-a.txt; commit_all answers; git checkout -q --detach main; M="$(git rev-parse main)"
    mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is option 2$from"
    git checkout -q main; printf 'Q-001: [3]\n' > docs/human-author/answers-a.txt; commit_all answers; git checkout -q --detach main; M="$(git rev-parse main)"
    mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is option 3$from"
    # A prose line in the file (unrecognized Q-001 from PATH:LINE) approves nothing.
    git checkout -q main; printf 'Q-001: merge it once the docs are fixed\n' > docs/human-author/answers-a.txt; commit_all answers; git checkout -q --detach main; M="$(git rev-parse main)"
    mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is not read as an option ([1], 1 or keep approve)$from"
    # A [1] in the file under another entry's heading names the file too (an answer in the questions file names none: the next test).
    approve Q-001 "merge-2026-10-01-x-000000000000" OPEN; git checkout -q main; printf 'Q-001: [1]\n' > docs/human-author/answers-a.txt; commit_all answers; git checkout -q --detach main; M="$(git rev-parse main)"
    mrg "$B" --expect "$T" --approved Q-001; refused "Q-001 approves no merge of this tip: its heading must read \"Q-001 · $S\"$from"
    approve Q-001 "$S" OPEN
    mrg "$B" --expect "$T" --approved Q-001; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "$output" = "merged $B $T $(git rev-parse "$n^{tree}") $n
path $B A work-feat-x.txt" ] && [ "$(git rev-parse "$n^1")" = "$M" ] || { show; return 1; }
}

@test "--merge --approved refuses an answer other than [1], an open entry, an answer only in the working tree, no entry, and a slug naming another brief, an older tip or the gate (T35, U3a3)" {
    rv; no="Q-001 does not approve this merge"
    approve Q-001 "$S" ANSWERED "Q-001: [2]"; mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is option 2"
    approve Q-001 "$S" ANSWERED "Q-001: [3]"; mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is option 3"
    approve Q-001 "$S" ANSWERED "Q-001: merge"; mrg "$B" --expect "$T" --approved Q-001; refused "$no: its answer on the default branch is not read as an option ([1], 1 or keep approve)"
    approve Q-001 "$S" OPEN; mrg "$B" --expect "$T" --approved Q-001; refused "$no: it is not answered on the default branch"
    sed -i 's/OPEN/ANSWERED/' docs/working/questions.md; mrg "$B" --expect "$T" --approved Q-001; refused "$no: it is not answered on the default branch"
    git checkout -q -- docs/working/questions.md
    # The approval binds the heading's prefix; --expect still binds the full tip (i2 security 3).
    mrg "$B" --expect "$M" --approved Q-001
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: the tip of feat/x is $T, not the expected $M" ] && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
    mrg "$B" --expect "$T" --approved Q-002; refused "Q-002 does not approve this merge: no such entry in docs/working/questions.md or questions-archive.md on the default branch"
    for s in "merge-2026-10-01-y-${T:0:12}" "merge-2026-10-01-x-${M:0:12}" "merge-gate-2026-10-01-x-${T:0:12}" "merge-2026-10-01-x-${T:0:12} " "$S-x"; do
        approve Q-001 "$s"; mrg "$B" --expect "$T" --approved Q-001; refused "Q-001 approves no merge of this tip: its heading must read \"Q-001 · $S\""
    done
}

@test "--merge --approved refuses an entry answered [1] that a refused range line in a later answers file gives another option, and merges beside one with the same option (check_answer row 26)" {
    rv; A=docs/human-author/answers-10-2-26.txt; W="a range line that is followed by a line of text (an exception would be written there)"
    later() { git checkout -q main && mkdir -p docs/human-author && printf '%s\n' "$@" > "$A" && commit_all answers && git checkout -q --detach main && M="$(git rev-parse main)"; }
    later 'Q-001..002: [2]' 'Hold this one, please.'
    mrg "$B" --expect "$T" --approved Q-001; refused "Q-001 does not approve this merge: its entry in docs/working/questions.md reads keep but $A:1 has drop ($W)"
    # The same line with the recorded option takes nothing back: the approval stands.
    later 'Q-001..002: [1]' 'Thanks.'
    mrg "$B" --expect "$T" --approved Q-001
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "merged $B $T "* ]] || { show; return 1; }
}

@test "--merge --approved needs merge-gate-STEM-SHA12 when a changed path is the gate's own code, the dev-cycle skill included, compared lower-cased (T35, F52, U3a3)" {
    for g in scripts/build-loop.sh scripts/cc-mod-check.sh Scripts/Lib/x.sh skills/dev-cycle/references/x.md; do
        rv "$g"; G="merge-gate-2026-10-01-x-${T:0:12}"
        mrg "$B" --expect "$T" --approved Q-001
        [ "$status" -eq 2 ] && [ "${lines[0]}" = "refuse $B: Q-001 approves no merge of this tip: its heading must read \"Q-001 · $G\" (the merge changes the gate's own code)" ] \
            && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
        approve Q-001 "$G"; mrg "$B" --expect "$T" --approved Q-001
        [ "$status" -eq 0 ] && [[ "${lines[0]}" == "merged $B $T "* ]] || { show; return 1; }
        cd "$BATS_TEST_TMPDIR" && rm -rf "$R" && mkdir "$R" && cd "$R" && git init -q -b main && git commit -q --allow-empty -m initial
    done
}

@test "--approved goes with --merge only and takes one question ID (U3a3)" {
    rv
    for args in "--check $B --approved Q-001" "--merge $B --expect $T --approved q-1" "--merge $B --expect $T --approved Q-001 --approved Q-001" "--merge $B --expect $T --approved"; do
        read -ra av <<<"$args"; run --separate-stderr bash "$BL" "${av[@]}"
        [ "$status" -eq 1 ] && [[ "$stderr" == "--approved "* ]] && [ "$(git rev-parse main)" = "$M" ] || { echo "$args"; show; return 1; }
    done
}

@test "--merge refuses a failure-pattern gap as --check does, and leaves main where it was (Q-226 [5])" {
    sm; git checkout -q feat/x && git commit -q --allow-empty -m "fix(x): y" && git checkout -q --detach main
    T="$(git rev-parse feat/x)"
    mrg "$B" --expect "$T"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: 1 failure-pattern gaps on feat/x (gap lines follow)
gap $B: 1 fix(...) commits on feat/x add no new FP-NNN entry to docs/failure-patterns.md, and its research doc has no line starting \"Failure-pattern skip:\" with a reason (pr-prep's failure-pattern advisory)
path $B A work-feat-x.txt" ] && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
    # The skip line, on the research doc main already holds, lets it land.
    git checkout -q feat/x && echo "Failure-pattern skip: a one-line reason" >> "$RD" && commit_all skip && git checkout -q --detach main
    T="$(git rev-parse feat/x)"
    mrg "$B" --expect "$T"
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "merged $B $T "* ]] || { show; return 1; }
}

@test "a merge entry answered in session lands through --land-cycle --answered, and --merge --approved then merges; without --answered the land refuses (brief 2026-10-29-session-answers-for-merge-entries)" {
    rv; approve Q-001 "$S" OPEN "| **[1] merge** | lands it |"
    mrg "$B" --expect "$T" --approved Q-001; refused "Q-001 does not approve this merge: it is not answered on the default branch"
    # The orchestrator's chore branch writes the user's in-session answer, with its cycle record.
    C=chore/dev-cycle-2026-10-01; git checkout -q -b "$C" main
    sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED/' docs/working/questions.md && echo 'Q-001: [1]' >> docs/working/questions.md
    mkdir -p docs/working/cycles && echo "Branch: $C" > docs/working/cycles/cycle-2026-10-01.md && commit_all "cycle land"
    # Kept refusal: an answer the orchestrator did not list as the user's (T38), and none on main yet (D8).
    run --separate-stderr bash "$BL" --land-cycle --main "$M"
    [ "$status" -eq 2 ] && [ "$output" = "refuse docs/working/questions.md: Q-001's heading, Needs or answer lines changed or are gone, and Q-001 is not in --answered" ] \
        && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
    mrg "$B" --expect "$T" --approved Q-001; refused "Q-001 does not approve this merge: it is not answered on the default branch"
    run --separate-stderr bash "$BL" --land-cycle --main "$M" --answered Q-001
    [ "$status" -eq 0 ] && [[ "$output" == "landed $C "* ]] || { show; return 1; }
    git checkout -q --detach main; M="$(git rev-parse main)"; TR="$(git merge-tree --write-tree main feat/x)"
    mrg "$B" --expect "$T" --approved Q-001; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "$output" = "merged $B $T $TR $n
path $B A work-feat-x.txt" ] && [ "$(git rev-parse "$n^1")" = "$M" ] \
        && git log -1 --format=%B "$n" | grep -qxF "Build-loop-approved: Q-001" || { show; return 1; }
}

@test "--merge lands a self-merge brief past an open red while the rubric check is advisory, and prints its lines last (brief 2026-11-14-merge-rubric-gate)" {
    # The rubric is one of the brief's own files (NAME-STEM.md), so it self-merges.
    sm; R=docs/reviews/code-review-rubric-2026-10-01-x.md
    git checkout -q feat/x && mkdir -p docs/reviews && printf '%s\n' '## 🔴 Must Fix' '' '| # | Finding | Status |' '|---|---|---|' '| R1 | a | 🔴 Unresolved |' > "$R" \
        && commit_all review && git checkout -q --detach main
    T="$(git rev-parse feat/x)"; TR="$(git merge-tree --write-tree main feat/x)"
    mrg "$B" --expect "$T"; n="$(git rev-parse main)"
    # shellcheck disable=SC2154  # rubric is set by unrubric (test/lib/build-loop-fixtures.bash)
    [ "$status" -eq 0 ] && [ "$output" = "merged $B $T $TR $n
path $B A $R
path $B A work-feat-x.txt" ] && [ "$rubric" = "rubric $B: open $R R1 red: 🔴 Unresolved" ] || { show; echo "$rubric"; return 1; }
}

@test "--merge --approved lands a union of override-log rows both sides appended, and --main-log reads that merge as gate (brief 2026-12-01-gate-merge-union-override-log, union 7)" {
    L=docs/reviews/override-log.md; mkdir -p docs/reviews && printf '# log\n| a |\n' > "$L" && commit_all log
    rv; git checkout -q feat/x && printf '| B1 |\n' >> "$L" && commit_all b1
    git checkout -q main && printf '| A1 |\n' >> "$L" && commit_all a1
    T="$(git rev-parse feat/x)"; approve Q-001 "merge-2026-10-01-x-${T:0:12}";
    run git merge-tree --write-tree main feat/x; [ "$status" -eq 1 ] || { echo "the plain merge does not conflict"; show; return 1; }
    mrg "$B" --expect "$T" --approved Q-001; n="$(git rev-parse main)"
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "merged $B $T $(git rev-parse "$n^{tree}") $n" ] && [ "$(git rev-parse "$n^1")" = "$M" ] || { show; return 1; }
    [ "$(git cat-file -p "$n:$L")" = "$(printf '# log\n| a |\n| A1 |\n| B1 |')" ] || { show; return 1; }
    run --separate-stderr bash "$BL" --main-log "$M"
    [ "$status" -eq 0 ] && [ "$output" = "main $n 1
gate $n Merge branch 'feat/x' (build-loop approved merge)" ] || { show; return 1; }
}

@test "--land-cycle refuses a chore branch whose failure-pattern entry conflicts with main's: the union merges it, and the cycle's rules refuse the library, the coupling that keeps the union's duplicate check true without fp_gaps (brief 2026-12-02-gate-union-failure-patterns, F6)" {
    L=docs/failure-patterns.md; mkdir -p docs && printf '# lib\n- **FP-001** a\n' > "$L" && commit_all lib
    C=chore/dev-cycle-2026-10-01; git checkout -q -b "$C" main
    printf -- '- **FP-002** c\n' >> "$L"; mkdir -p docs/working/cycles && echo "Branch: $C" > docs/working/cycles/cycle-2026-10-01.md && commit_all "cycle land"
    git checkout -q main && printf -- '- **FP-002** m\n' >> "$L" && commit_all "main's FP-002"; M="$(git rev-parse main)"; git checkout -q "$C"
    run git merge-tree --write-tree main "$C"; [ "$status" -eq 1 ] || { echo "the plain merge does not conflict"; show; return 1; }
    run --separate-stderr bash "$BL" --land-cycle --main "$M"
    [ "$status" -eq 2 ] && [ "$output" = "refuse $L: a record later runs read as truth; an in-cycle fix never edits it (--check-fix refuses it too)" ] \
        && [ "$(git rev-parse main)" = "$M" ] || { show; return 1; }
}
