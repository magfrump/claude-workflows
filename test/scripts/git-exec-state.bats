#!/usr/bin/env bats
# @category fast
# Section 7c of scripts/dev-cycle.sh and --git-exec-baseline (lib/git-exec-state.sh), run as the digest runs; C1's cases kept.
bats_require_minimum_version 1.5.0
setup() {
    DC="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)/scripts/dev-cycle.sh"
    # shellcheck disable=SC2046  # one name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 XDG_CONFIG_HOME=
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
    export HOME="$BATS_TEST_TMPDIR/home"; unset CLAUDE_CONFIG_DIR
    mkdir -p "$HOME"; printf '[include]\n\tpath = g.inc\n' > "$HOME/.gitconfig"; printf '[user]\n\tname = g\n' > "$HOME/g.inc"
    printf '[core]\n\tattributesFile = ~/ga\n' >> "$HOME/.gitconfig"
    R="$BATS_TEST_TMPDIR/repo"; mkdir -p "$R"; cd "$R" || return 1
    git init -q -b main && git commit -q --allow-empty -m initial
    git worktree add -q "$BATS_TEST_TMPDIR/lw"  # a linked worktree outside the checkout
    git worktree add -q .worktrees/in          # and one inside it, as build loops make
    printf '#!/bin/sh\n' > .git/hooks/post-merge; chmod +x .git/hooks/post-merge
    printf '#!/bin/sh\n' > hook.sh; ln -s ../../hook.sh .git/hooks/pre-push
    printf '[user]\n\tname = a\n' > .git/inc.cfg
    git config include.path inc.cfg; git config 'includeIf.gitdir:/nowhere/.path' if.cfg
}
sec() {  # the digest's section 7c into $output
    run --separate-stderr bash "$DC"
    # shellcheck disable=SC2154  # bats run --separate-stderr sets $stderr
    [ "$status" -eq 0 ] || { echo "$output $stderr"; return 1; }
    output="$(sed -n '/^## 7c/,/^## 8/p' <<<"$output")"
}
hashof() { sec >/dev/null; sed -n 's/^Git exec state hash: //p' <<<"$output"; }
entry() {  # $1 status, $2 hash line text: Q-001 filed OPEN on main afresh, then for ANSWERED answered seen
    git rm -q --ignore-unmatch docs/working/questions.md docs/working/questions-archive.md; git commit -q --allow-empty -m unfile; mkdir -p docs/working
    printf '# Q\n\n### Q-001 · x\n**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN\n\n%s\n' "$2" > docs/working/questions.md
    git add docs/working/questions.md && git commit -q -m file
    [[ "$1" == OPEN ]] || ans 'Q-001: seen'
}
ans() {  # each argument a line added to Q-001's entry, its Status set to ANSWERED, in one commit
    sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED/' docs/working/questions.md
    [[ $# -eq 0 ]] || printf '%s\n' "$@" >> docs/working/questions.md
    git add docs/working/questions.md && git commit -q -m answer
}
bmode() { run --separate-stderr bash "$DC" --git-exec-baseline Q-001; [ "$status" -eq 0 ] || { echo "$output"; return 1; }; }
accept() { entry ANSWERED "Git exec state hash: $(hashof)"; bmode; }
changed() { sec; [[ "$output" == *"changed: "* && "${output#*changed: }" == *"$1"* ]] || { echo "want $1 in: $output"; return 1; }; }  # $1 listed
@test "first run lists what git would act on, then a clean repo matches its baseline" {
    sec
    [[ "$output" == *"no baseline: the first run"* && "$output" == *"+ include.path #"* && "$output" == *"Git exec state hash: "* ]] || { echo "$output"; return 1; }
    [[ "$output" != *"core.filemode"* && "$output" != *"worktrees/lw"* && "$output" != *"worktrees/in"* ]] || { echo "$output"; return 1; }
    accept
    [[ "$output" == "baseline written: "* ]]
    sec
    [[ "$output" == *"unchanged: "* ]] || { echo "$output"; return 1; }
}
@test "each write git would act on is a change" {
    accept
    cp -a "$R" "$BATS_TEST_TMPDIR/base"; cp -a "$HOME" "$BATS_TEST_TMPDIR/basehome"
    # shellcheck disable=SC2016  # TEXT|COMMAND: the command runs in bash -c
    local cases=(
        '.git/hooks/pre-commit|printf x > .git/hooks/pre-commit'
        '.githooks/pre-commit|mv .git/hooks .githooks && ln -s ../.githooks .git/hooks && printf x > .githooks/pre-commit'
        '~ hook '"$R"'/.git/hooks/post-merge|echo y >> .git/hooks/post-merge'
        'post-merge  file 644|chmod -x .git/hooks/post-merge'
        '~ hook '"$R"'/.git/hooks/pre-push|echo y >> hook.sh'
        'hp/pre-push|mkdir hp && printf x > hp/pre-push && git config core.hooksPath hp'
        '+ include.path #|git config --add include.path more.cfg'
        '+ alias.x #|git config --file .git/inc.cfg alias.x "!true"'
        '+ alias.y #|git config --file .git/if.cfg alias.y "!true"'
        '+ filter.x.clean #|git config filter.x.clean cat'
        '+ core.sshcommand #|git config core.sshCommand ssh'
        '+ diff.x.textconv #|git config diff.x.textconv cat'
        '+ core.filemode #|git config core.filemode false'
        '+ a.b #|git config --file .git/worktrees/lw/config.worktree a.b c'
        'info/attributes|echo "* filter=x" > .git/info/attributes'
        'git-rebase-todo|mkdir .git/rebase-merge && echo "exec true" > .git/rebase-merge/git-rebase-todo'
        'worktrees/lw/commondir|echo ../../x > .git/worktrees/lw/commondir'
        '+ hook '"$R"'/.git/worktrees/in/hooks/x|mkdir .git/worktrees/in/hooks && printf x > .git/worktrees/in/hooks/x'
        '+ core.pager #|git config --file "$HOME/.gitconfig" core.pager less'
        '+ alias.z #|git config --file "$HOME/g.inc" alias.z "!true"'
        "$HOME/ga|echo '* filter=x' > \"\$HOME/ga\""
        '.config/git/attributes|mkdir -p "$HOME/.config/git" && echo "* diff=x" > "$HOME/.config/git/attributes"'
        'sub/e/.git/hooks/pre-commit|git init -q sub/e && printf x > sub/e/.git/hooks/pre-commit'
        'in/sub/.git/hooks/pre-commit|git config core.hooksPath sub && git init -q .worktrees/in/sub && printf x > .worktrees/in/sub/.git/hooks/pre-commit'
        'up.git/hooks/pre-receive|git init -q --bare up.git && git remote add up ./up.git && printf x > up.git/hooks/pre-receive'
        'in/h/pre-commit|git config --file "$HOME/.gitconfig" core.hooksPath h && mkdir .worktrees/in/h && git config include.path hp.cfg && git config --file .git/hp.cfg core.hooksPath "$PWD/.worktrees/in/h" && printf x > .worktrees/in/h/pre-commit'
        'in/u.git/hooks|git init -q --bare .worktrees/in/u.git && git remote add u ./.worktrees/in/u.git'
        'x/.git  file|mkdir x && cp .worktrees/in/.git x/.git'
        'worktrees/in/lnk|ln -s x .git/worktrees/in/lnk'
    )
    local i=0 c
    for c in "${cases[@]}"; do
        i=$((i + 1)); cd /; rm -rf "$R" "$HOME"; cp -a "$BATS_TEST_TMPDIR/base" "$R"; cp -a "$BATS_TEST_TMPDIR/basehome" "$HOME"; cd "$R"
        bash -c "${c#*|}" || { echo "case $i did not apply"; return 1; }
        changed "${c%%|*}" || { echo "case $i: ${c#*|}"; return 1; }
    done
}
@test "samples, loop worktrees and their relative-hooksPath hooks, and data-only keys are not changes" {
    mkdir .githooks; printf '#!/bin/sh\n' > .githooks/pre-commit; git add .githooks; git commit -q -m hooks; git config core.hooksPath ./.githooks/; git remote add up ./up.git
    git config remote.pushDefault ../pd.git; git config branch.main.pushRemote sub/pr.git  # remote names that are paths
    accept
    touch .git/hooks/x.sample
    git worktree add -q .worktrees/w2; git worktree add -q "$BATS_TEST_TMPDIR/w3"
    git worktree remove "$BATS_TEST_TMPDIR/lw"; git worktree remove .worktrees/in
    git config branch.main.vscode-merge-base origin/main
    sec
    [[ "$output" == *"unchanged: "* && "$output" == *"Data-only keys changed (no entry):"*"+ branch.main.vscode-merge-base #"* ]] || { echo "$output"; return 1; }
    [[ "$output" != *w2* && "$output" != *w3* && "$output" != *sample* ]] || { echo "$output"; return 1; }
}
@test "values, URL userinfo, tokens in made-local remote paths and URL key names never reach the output or the baseline" {
    git config remote.origin.url 'https://u:SECRET1 x@h/r'
    git config 'url.https://x-access-token:SECRET2@h/.insteadOf' 'https://h/'; git config url.x/.insteadOf 'https://'; git init -q --bare 'x/u:SECRET1 x@h/r'; git config remote.b.url https://g/SECRET4/r  # a relative base: a local path, a repo
    sec
    [[ "$output" == *"+ url.#"* && "$output" == *"+ remote.origin.url #"* && "$output" != *SECRET* ]] || { echo "$output"; return 1; }
    accept
    run ! grep -q SECRET .git/cw-git-exec-state
    git config remote.origin.url 'https://u:SECRET3@h/r'
    changed "remote.origin.url #"
    [[ "$output" != *SECRET* ]]
}
@test "a repeated entry, which makes an overridden value effective again, is a change" {
    git config core.sshCommand a; git config --add core.sshCommand b
    accept
    git config --add core.sshCommand a  # the same entries as a set
    changed "~ entry-order $R/.git/config"
}
@test "only lines added after filing that read seen, [1] or keep accept the state (the added-lines rule)" {
    h="$(hashof)"; local a
    # The A19 shapes (rubric docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md), F2's "seen, but", and others.
    for a in '1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' $'Q\xe2\x80\x91001: [2]' 'seen, but revert it' \
        'Q-001: seen, but revert it' 'no, find out who added this' '[2]' drop 'seenx' '- **Answer:** seen' 'Q-002: seen' '| Answer | [2] |' \
        '- [ ] Answer: [2]' '**Answer** [2]' 'Answered on 12-9: [2]' '**Answers:** [2]' '**Owner answer:** [2]' '~~Answer: [2]~~' \
        '- **Answering "x" (date):** [2]' 'Q-001: [2] (from docs/human-author/answers-12-9-26.txt:1)'; do
        entry OPEN "Git exec state hash: $h"; ans 'Q-001: seen' "$a"; bmode
        [[ "$output" == "declined: Q-001's answer at docs/working/questions.md:8, a line added after filing that is not seen, [1] or keep"* ]] || { echo "$a: $output"; return 1; }
    done
    for a in '[1]' 'Seen' keep 'Q-001: [1]' '- q-001: keep' '  seen  '; do
        entry OPEN "Git exec state hash: $h"; ans "$a" '' 'Q-001: seen'; bmode
        [[ "$output" == "baseline written: $h" ]] || { echo "$a: $output"; return 1; }
        rm -f .git/cw-git-exec-state
    done
    entry OPEN "Git exec state hash: $h"; ans; bmode  # marked ANSWERED with no answer line
    [[ "$output" == "declined: no line added to Q-001's entry after it was filed reads seen, [1] or keep"* ]] || { echo "$output"; return 1; }
    git rm -q docs/working/questions.md; git commit -q -m unfile; mkdir -p docs/working  # filed already answered: nothing was added
    printf '# Q\n\n### Q-001 · x\n**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** ANSWERED\n\nGit exec state hash: %s\nQ-001: seen\n' "$h" > docs/working/questions.md
    git add docs && git commit -q -m q; bmode
    [[ "$output" == "declined: no line added"* ]] || { echo "$output"; return 1; }
    entry OPEN "Git exec state hash: $h"; echo 'Hold on: [2]' >> docs/working/questions.md; git commit -q -am obj  # by any route: an earlier commit
    ans 'Q-001: seen'; bmode
    [[ "$output" == "declined: "*"questions.md:7, "* ]] || { echo "$output"; return 1; }
    entry OPEN "Git exec state hash: $h"; sed -i 's/fyi/judgment/' docs/working/questions.md; ans 'Q-001: seen'; bmode  # a filed line rewritten
    [[ "$output" == "declined: "*"questions.md:4, "* ]] || { echo "$output"; return 1; }
    entry OPEN "Git exec state hash: $h"; sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED · no, revert this/' docs/working/questions.md; ans 'Q-001: seen'; bmode
    [[ "$output" == "declined: "*"questions.md:4, "* ]] || { echo "$output"; return 1; }  # text beside the Status field
    entry OPEN "Git exec state hash: $h"; sed -i 's/^### Q-001 · x$/### Q-001 · x: no, revert this/' docs/working/questions.md; ans 'Q-001: seen'; bmode
    [[ "$output" == "declined: "*"questions.md:3, "* ]] || { echo "$output"; return 1; }  # the heading too
    git rm -q docs/working/questions.md; git commit -q -m unfile; mkdir -p docs/working  # filed with a question heading quoted in a fence (ANSWER_AWK's quoted): the filed copy is refused
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    printf '# Q\n\n### Q-001 · x\n**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN\n\nGit exec state hash: %s\n\n```\n### Q-002 · y\n```\n' "$h" > docs/working/questions.md
    git add docs && git commit -q -m q
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    sed -i '/^```$/,/^```$/d' docs/working/questions.md; ans 'Q-001: seen'; bmode  # gone from main's copy
    [[ "$output" == "refuse baseline: the entry as filed could not be read: "*"(quoted)" ]] || { echo "$output"; return 1; }
    entry OPEN "Git exec state hash: $h"; ans 'Q-001: seen'  # archived in one commit: the filing commit is still the one that filed it
    git mv docs/working/questions.md docs/working/questions-archive.md; printf '# Q\n' > docs/working/questions.md; git add docs && git commit -q -m archive; bmode
    [[ "$output" == "baseline written: $h" ]] || { echo "$output"; return 1; }
}
@test "an answers-file line naming the ID, or continuing one, declines unless it reads seen, [1] or keep; a fault refuses" {
    h="$(hashof)"; mkdir -p docs/human-author
    obj() {  # $1 the answers file's text: the entry reads seen, the file objects
        entry ANSWERED "Git exec state hash: $h"; printf '%s\n' "$1" > docs/human-author/answers-12-9-26.txt
        git add docs && git commit -q --allow-empty -m a; bmode
        [[ "$output" == "declined: Q-001 is named in the owner's answers files at docs/human-author/answers-12-9-26.txt:$2, not as seen"* && ! -e .git/cw-git-exec-state ]] || { echo "$1: $output"; return 1; }
    }
    obj 'Q-001: [2]' 1                     # an option against the entry's seen declines, not refuses
    obj '**Q-001:** no, hold it' 1         # outside the Q-NNN: grammar
    obj $'Q-001:\n\n[2]' 1                 # a bare ID line reads nothing, which is not seen
    obj 'Q-002: [1], and see Q-001 first' 1  # named on another question's line
    obj 'q-001: [2]' 1                     # lower case
    obj $'Q\xe2\x80\x91001: [2]' 1         # a non-ASCII hyphen (A19)
    obj $'Q\xc2\xad001: [2]' 1             # a soft hyphen
    obj 'Q001: [2]' 1                      # no hyphen (A18)
    obj 'see q 001 first' 1                # blanks for the hyphen
    obj $'Q-001: seen\nbut revert it first' 2  # a line continuing it (A19)
    obj $'```\nQ-001: [2]\n```' 2          # a fenced line is read too
    entry ANSWERED "Git exec state hash: $h"; printf 'Q-001: seen\nQ-002: [2]\n\nNo to Q-003.\n' > docs/human-author/answers-12-9-26.txt
    git add docs && git commit -q -m a; bmode  # another question's answer below it ends the continuation
    [[ "$output" == "baseline written: $h" ]] || { echo "$output"; return 1; }
    rm -f .git/cw-git-exec-state; echo 'Q-001: [1]' > docs/human-author/answers-12-9-26.txt; git add docs && git commit -q -m a
    entry OPEN "Git exec state hash: $h"; ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'; bmode  # the cycle's close of a file answer
    [[ "$output" == "baseline written: $h" ]] || { echo "$output"; return 1; }
    rm -f .git/cw-git-exec-state; printf 'Q-001: [1]\n' > docs/human-author/answers-12-8-26.txt; echo 'Q-001: seen' > docs/human-author/answers-12-9-26.txt
    git add docs && git commit -q -m a; entry ANSWERED "Git exec state hash: $h"  # two files read differently (check_answer's row 17) go on to the rule
    run bash "$DC" --check-answer Q-001; [[ "$output" == "skip Q-001: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"* ]] || { echo "$output"; return 1; }
    bmode; [[ "$output" == "baseline written: $h" ]] || { echo "$output"; return 1; }
    rm -f .git/cw-git-exec-state; entry OPEN "Git exec state hash: $h"; echo 'Q-001: seen' >> docs/working/questions.md; git commit -q -am a
    bmode  # the same row 17 with the entry still OPEN: refused (final pass 1, R1)
    [[ "$output" == "refuse baseline: Q-001 is not marked ANSWERED"* && ! -e .git/cw-git-exec-state ]] || { echo "$output"; return 1; }
    # The same, with a fenced and a later Needs line filed OPEN, then edited to ANSWERED: only the header counts (R2).
    git rm -q docs/working/questions.md; git commit -q -m unfile; mkdir -p docs/working
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    printf '# Q\n\n### Q-001 · x\n**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN\n\nGit exec state hash: %s\n\n```\n**Needs:** you: fyi · **Status:** OPEN\n```\n**Needs:** you: fyi · **Status:** OPEN\n' "$h" > docs/working/questions.md
    git add docs && git commit -q -m q; sed -i '5,$ s/OPEN/ANSWERED/' docs/working/questions.md; echo 'Q-001: seen' >> docs/working/questions.md; git commit -q -am a
    run bash "$DC" --check-answer Q-001; [[ "$output" == "skip Q-001: docs/human-author/answers-"*" reads "* ]] || { echo "$output"; return 1; }
    bmode; [[ "$output" == "refuse baseline: Q-001 is not marked ANSWERED"* && ! -e .git/cw-git-exec-state ]] || { echo "$output"; return 1; }
    rm -f .git/cw-git-exec-state; printf '```\nQ-001: seen\n' > docs/human-author/answers-12-9-26.txt  # a fence never closed
    git add docs && git commit -q --allow-empty -m a; bmode
    [[ "$output" == "refuse baseline: "* && ! -e .git/cw-git-exec-state ]] || { echo "$output"; return 1; }
}
@test "tag mode only adds fields: untagged, its records are the launcher's" {
    source "$(dirname "$DC")/../devcontainer-config/cc-exit-scan.sh"
    git remote add up ./up.git; git config core.hooksPath h
    local plain tagged
    plain="$(git_exec_snapshot "$R" "$R")"; tagged="$(git_exec_snapshot "$R" "$R" tags)"
    [[ "$plain" != "$tagged" && "$tagged" == *"	$R/.git/worktrees/in"* && "$tagged" == *"	-"* ]] || { echo "$tagged"; return 1; }
    run diff <(printf '%s\n' "$plain") <(printf '%s\n' "$tagged" | awk -F'\t' -v OFS='\t' '{ NF--; if ($1 == "C") NF--; print }' | LC_ALL=C sort -u)
    [ "$status" -eq 0 ] || { echo "$output"; return 1; }
    run git_exec_snapshot "$R" "$R" tag config "$HOME/.gitconfig"  # a misspelt mode is refused, never read as launcher mode
    [[ "$status" -eq 1 && "$output" == *"unknown snapshot mode tag"* ]] || { echo "$output"; return 1; }
}
@test "the baseline mode refuses unless the entry is ANSWERED with the current hash; a missing baseline after a recorded hash is a change" {
    h="$(hashof)"
    mkdir -p docs/working/cycles; echo "Git exec state hash: $h" > docs/working/cycles/cycle-2026-12-01.md
    sec; [[ "$output" == *"changed: the baseline"*"missing"* ]] || { echo "$output"; return 1; }
    entry OPEN "Git exec state hash: $h"
    bmode
    [[ "$output" == "refuse baseline: "*"not marked ANSWERED"* ]]
    entry ANSWERED "no hash here"
    bmode
    [[ "$output" == "refuse baseline: "*"carries no"* ]]
    entry ANSWERED "Git exec state hash: $h"
    git config core.sshCommand ssh
    bmode
    [[ "$output" == "changed again: "* ]]
    [ ! -e .git/cw-git-exec-state ]
    git config --unset core.sshCommand
    git config branch.main.github-pr-base-branch main  # data-only: the acknowledged hash still holds
    git worktree add -q .worktrees/w4  # so does a build loop's worktree starting
    snapshot() { find .git "$HOME" -type f -print0 | sort -z | xargs -0 sha256sum | grep -v cw-git-exec-state; }
    before="$(snapshot)"
    bmode
    [[ "$output" == "baseline written: $h" ]]
    [ "$(snapshot)" == "$before" ]  # it writes only its own file
}
@test "a scan beside a link to scripts/ is never sourced; an unparseable config, an unreadable dir or a missing scan prints NOT checked" {
    L="$BATS_TEST_TMPDIR/claude"; mkdir -p "$L/devcontainer-config"; ln -s "$(dirname "$DC")" "$L/scripts"
    printf 'touch "%s"\n' "$BATS_TEST_TMPDIR/decoy" > "$L/devcontainer-config/cc-exit-scan.sh"; : > "$L/devcontainer-config/cc-gitdir.sh"
    run --separate-stderr bash "$L/scripts/dev-cycle.sh"
    [ "$status" -eq 0 ] && [ ! -e "$BATS_TEST_TMPDIR/decoy" ] && [[ "$output" == *"no baseline: the first run"* ]] || { echo "$output"; return 1; }
    printf '[x\n' > "$HOME/g.inc"  # a global include: git itself skips global files here
    sec
    [[ "$output" == *"**Git exec state was NOT checked** — could not read config $HOME/g.inc"* ]] || { echo "$output"; return 1; }
    printf '[user]\n' > "$HOME/g.inc"
    [ "$(id -u)" -ne 0 ] || skip "root reads any directory"
    chmod 000 .git/hooks
    sec; chmod 755 .git/hooks
    [[ "$output" == *"**Git exec state was NOT checked** — cannot enter $R/.git/hooks"* ]] || { echo "$output"; return 1; }
    chmod 000 .git/worktrees/lw  # an unsearchable directory is a failed read, not an absence
    sec; chmod 755 .git/worktrees/lw
    [[ "$output" == *"**Git exec state was NOT checked** — cannot list everything under $R/.git"*"Permission denied"* ]] || { echo "$output"; return 1; }
    mkdir -p "$BATS_TEST_TMPDIR/img"; cp -a "$(dirname "$DC")" "$BATS_TEST_TMPDIR/img/scripts"  # no scan beside: a partial image
    run --separate-stderr bash "$BATS_TEST_TMPDIR/img/scripts/dev-cycle.sh"
    [[ "$output" == *"NOT checked** — devcontainer-config/cc-exit-scan.sh is missing beside scripts/"* ]] || { echo "$output"; return 1; }
    cp -a "$(dirname "$DC")/../devcontainer-config" "$BATS_TEST_TMPDIR/img/"; sed -i 's/local _snap_bytes=0/local _snap_nb=0/' "$BATS_TEST_TMPDIR/img/devcontainer-config/cc-exit-scan.sh"
    run bash "$BATS_TEST_TMPDIR/img/scripts/dev-cycle.sh"  # a local's declaration renamed: the scan dies under set -u
    [[ "$output" == *"NOT checked** — the check stopped before it finished"* ]] || { echo "$output"; return 1; }
}
@test "the reads run nothing: a planted hook, fsmonitor or filter leaves no marker" {
    M="$BATS_TEST_TMPDIR/marker"; P="$BATS_TEST_TMPDIR/plant"
    printf '#!/bin/sh\ntouch "%s"\n' "$M" > "$P"; printf '#!/bin/sh\ncat\ntouch "%s"\n' "$M" > "$P.f"; chmod +x "$P" "$P.f"
    for h in pre-commit post-checkout reference-transaction post-index-change pre-auto-gc; do cp "$P" ".git/hooks/$h"; done
    echo x > f; echo 'f filter=p' > .gitattributes; git add f .gitattributes; git commit -q --no-verify -m f; rm -f "$M"
    git config core.fsmonitor "$P"; git config filter.p.clean "$P.f"; git config filter.p.smudge "$P.f"
    echo y >> f
    entry ANSWERED "Git exec state hash: $(hashof)"; rm -f "$M"  # the test's own commit runs the plants
    bmode; sec
    [ ! -e "$M" ] || { echo "a plant ran"; return 1; }
    git status >/dev/null 2>&1 || true  # control: unhardened git runs it
    [ -e "$M" ]
}
@test "a comparison that fails is NOT checked, never unchanged" {
    accept
    printf x > .git/hooks/pre-commit
    mkdir -p "$BATS_TEST_TMPDIR/bin"; real="$(command -v awk)"
    # awk fails on the split program alone; every other awk call runs the real one.
    printf '#!/bin/sh\ncase "$*" in *"FILENAME == ARGV"*) exit 2 ;; esac\nexec %s "$@"\n' "$real" > "$BATS_TEST_TMPDIR/bin/awk"
    chmod +x "$BATS_TEST_TMPDIR/bin/awk"; PATH="$BATS_TEST_TMPDIR/bin:$PATH" sec
    [[ "$output" == *"NOT checked** — the records could not be compared"* && "$output" != *unchanged* ]] || { echo "$output"; return 1; }
}
