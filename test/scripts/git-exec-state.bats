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
entry() {  # $1 status, $2 the state's hash, $3 a heading slug in place of the pinned one: Q-001 filed OPEN on main afresh (no answers file left), then for ANSWERED answered [1]
    git rm -rq --ignore-unmatch docs/working/questions.md docs/working/questions-archive.md docs/human-author; git commit -q --allow-empty -m unfile; mkdir -p docs/working
    printf '# Q\n\n### Q-001 · %s\n**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN\n\nGit exec state hash: %s\n' "${3:-git-exec-state-${2:0:16}}" "$2" > docs/working/questions.md
    git add docs/working/questions.md && git commit -q -m file
    [[ "$1" == OPEN ]] || ans 'Q-001: [1]'
}
ans() {  # each argument a line added to Q-001's entry, its Status set to ANSWERED, in one commit
    sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED/' docs/working/questions.md
    [[ $# -eq 0 ]] || printf '%s\n' "$@" >> docs/working/questions.md
    git add docs/working/questions.md && git commit -q -m answer
}
afile() { mkdir -p docs/human-author; printf '%s\n' "$2" > "docs/human-author/answers-$1.txt"; git add docs/human-author && git commit -q -m answers; }  # $1 name, $2 text
bmode() { run --separate-stderr bash "$DC" --git-exec-baseline Q-001; [ "$status" -eq 0 ] || { echo "$output"; return 1; }; }
accept() { entry ANSWERED "$(hashof)"; bmode; }
changed() { sec; [[ "$output" == *"changed: "* && "${output#*changed: }" == *"$1"* ]] || { echo "want $1 in: $output"; return 1; }; }  # $1 listed
# both LABEL WANT: the rule and --check-answer on the same commit, the heading pinned to the current state. The rule
# writes the baseline if and only if --check-answer prints "keep Q-001" (the accept rule's property is the "only if").
# WANT: w written, d declined (the line carries --check-answer's word, which the skill routes on), r refused, or -
# (whatever --check-answer reads). NW counts the writes, NT the cases.
both() {
    local ca rule; rm -f .git/cw-git-exec-state; NT=$((NT + 1))
    run --separate-stderr bash "$DC" --check-answer Q-001; ca="$output"
    bmode; rule="$output"
    if [[ "$rule" == "baseline written: $h" ]]; then
        NW=$((NW + 1)); [[ "$ca" == "keep Q-001" && -e .git/cw-git-exec-state ]] || { echo "$1: written, but --check-answer: $ca"; return 1; }
    else
        [[ "$ca" != "keep Q-001" && ! -e .git/cw-git-exec-state ]] || { echo "$1: --check-answer: $ca, but the rule: $rule"; return 1; }
    fi
    case "$2" in w) [[ "$rule" == "baseline written: $h" ]] ;; d) [[ "$rule" == "declined: Q-001's answer on the default branch reads ${ca% Q-001} to --check-answer, not keep"* ]] ;; r) [[ "$rule" == "refuse baseline: "* ]] ;; -) : ;; *) false ;; esac \
        || { echo "$1: want $2, got: $rule (--check-answer: $ca)"; return 1; }
}
@test "first run lists what git would act on, then a clean repo matches its baseline" {
    sec
    [[ "$output" == *"no baseline: the first run"* && "$output" == *"+ include.path #"* && "$output" == *"Git exec state hash: "* ]] || { echo "$output"; return 1; }
    [[ "$output" != *"core.filemode"* && "$output" != *"worktrees/lw"* && "$output" != *"worktrees/in"* ]] || { echo "$output"; return 1; }
    # The scan's attribute text GES_PERL parses: a link's target is hashed (the loop-worktrees test holds the layout formats).
    [[ "$output" == *"hooks/pre-push  link -> #"*" file "* && "$output" != *"hook.sh"* && "$output" == *$'\n'"Section 7c took "*" s."* ]] || { echo "$output"; return 1; }
    h="$(sed -n 's/^Git exec state hash: //p' <<<"$output")"
    [[ "$output" == *$'\n'"Entry heading: Q-NNN · git-exec-state-${h:0:16}"$'\n'* ]] || { echo "$output"; return 1; }  # what the cycle files the entry under
    accept
    [[ "$output" == "baseline written: $h" ]]
    sec
    [[ "$output" == *"unchanged: "* && "$output" != *"Entry heading"* ]] || { echo "$output"; return 1; }
    git config core.sshCommand ssh; sec
    [[ "$output" == *"changed: "*"Entry heading: Q-NNN · git-exec-state-"* && "$output" != *"git-exec-state-${h:0:16}"* ]] || { echo "$output"; return 1; }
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
@test "the accept rule is a filter on --check-answer: over one corpus of entries and histories it writes exactly when that prints keep" {
    h="$(hashof)"; NW=0; NT=0; local a q=docs/working/questions.md
    # Objection shapes: the A19 examples of brief 2026-12-09-git-exec-state-accept-rule first, then the carried tests' others.
    local shapes=('1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' $'Q\xe2\x80\x91001: [2]'
        'seen, but revert it' 'Q-001: seen, but revert it' 'no, find out who added this' '[2]' drop 'seenx' '- **Answer:** seen' 'Q-002: seen' '| Answer | [2] |'
        '- [ ] Answer: [2]' '**Answer** [2]' 'Answered on 12-9: [2]' '**Answers:** [2]' '**Owner answer:** [2]' '~~Answer: [2]~~'
        '- **Answering "x" (date):** [2]' 'Q-001: [2] (from docs/human-author/answers-12-9-26.txt:1)')
    for a in "${shapes[@]}"; do
        entry OPEN "$h"; ans 'Q-001: seen' "$a"; both "seen, then: $a" d   # as A19 gave them: seen is no option, so none accepts
        entry OPEN "$h"; ans 'Q-001: [1]' "$a"; both "[1], then: $a" -     # text beside an accept word: as --check-answer reads it
        entry OPEN "$h"; ans "$a" 'Q-001: [1]'; both "$a, then [1]" -
    done
    for a in 'Q-001: [1]' 'Q-001: keep' 'Q-001: 1' '- Q-001: Keep.' '**Answer:** [1]'; do entry OPEN "$h"; ans "$a"; both "$a" w; done
    for a in 'Q-001: seen' 'Q-001: [2]' 'Q-001: drop' 'Q-001: [3]' 'Q-001: no, revert this' '[1]' keep 'Seen' '- q-001: keep'; do
        entry OPEN "$h"; ans "$a"; both "$a" d  # another option, prose, or no answer line of the entry's own
    done
    for a in 'Q-001: [1], but revert it' 'Q-001: keep, but revert it'; do entry OPEN "$h"; ans "$a"; both "$a" -; done  # the leading token decides there
    entry OPEN "$h"; ans; both "marked ANSWERED with no answer line" d
    entry OPEN "$h"; echo 'Q-001: [1]' >> $q; git commit -q -am a; both "an answer line in an entry still OPEN" r
    # R2 (rubric docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md): Needs-shaped lines in the body say ANSWERED, the header OPEN.
    entry OPEN "$h"
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    printf '\n```\n**Needs:** you: fyi · **Status:** ANSWERED\n```\n**Needs:** you: fyi · **Status:** ANSWERED\nQ-001: [1]\n' >> $q
    git commit -q -am a; both "R2: a fenced and a later Needs line" r
    # R3 (rubric docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md): an objection, a move between the questions files in two commits, then the answer.
    r3() {  # $1 the objection, $2 the answer line, $3 WANT
        entry OPEN "$h"; echo "$1" >> $q; git commit -q -am objection
        cp $q "$BATS_TEST_TMPDIR/moved"; printf '# Q\n' > $q; git commit -q -am "move, 1 of 2"
        cp "$BATS_TEST_TMPDIR/moved" docs/working/questions-archive.md; git add docs/working && git commit -q -m "move, 2 of 2"
        sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED/' docs/working/questions-archive.md; echo "$2" >> docs/working/questions-archive.md
        git commit -q -am answer; both "R3: $1, a two-commit move, $2" "$3"
    }
    r3 'Q-001: [2]' 'Q-001: seen' d; r3 'No, revert this.' 'Q-001: seen' d; r3 'Q-001: [2]' 'Q-001: [1]' d; r3 'No, revert this.' 'Q-001: [1]' -
    entry OPEN "$h"; echo 'Hold on: [2]' >> $q; git commit -q -am obj; ans 'Q-001: seen'; both "an objection in an earlier commit, then seen" d
    entry OPEN "$h"; sed -i 's/you: judgment/you: fyi/' $q; ans 'Q-001: [1]'; both "a filed line rewritten" -
    entry OPEN "$h"; sed -i 's/\*\*Status:\*\* OPEN/**Status:** ANSWERED · no, revert this/' $q; ans 'Q-001: [1]'; both "text beside the Status field" -
    git rm -q $q; git commit -q -m unfile; mkdir -p docs/working  # filed already answered
    printf '# Q\n\n### Q-001 · git-exec-state-%s\n**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED\n\nQ-001: seen\n' "${h:0:16}" > $q
    git add docs && git commit -q -m q; both "filed already answered seen" d
    entry ANSWERED "$h"; git mv $q docs/working/questions-archive.md; printf '# Q\n' > $q; git add docs && git commit -q -m archive
    both "archived in one commit" w
    entry ANSWERED "$h"
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    printf '\n```\n### Q-002 · y\n```\n' >> $q
    git commit -q -am a; both "a question heading inside a fence: the file is not read" r
    entry ANSWERED "$h"; printf '\n### Q-001 · git-exec-state-%s\n**Needs:** you: judgment · **Status:** ANSWERED\nQ-001: [1]\n' "${h:0:16}" >> $q
    git commit -q -am a; both "two entries with the heading" r
    # The owner's answers files: read as --check-answer reads them (a Q-NNN: line by the option rule; a conflict is a skip).
    entry ANSWERED "$h"; afile 12-9-26 'Q-001: [1]'; both "a file line that agrees" w
    entry ANSWERED "$h"; afile 12-9-26 'Q-001: [2]'; both "a file line that reads another option" r
    entry ANSWERED "$h"; afile 12-9-26 $'Q-001:\n\n[2]'; both "a bare file line with another option below it" r
    entry ANSWERED "$h"; afile 12-8-26 'Q-001: [1]'; afile 12-9-26 'Q-001: [2]'; both "two files that disagree" r
    # shellcheck disable=SC2016  # backticks are a Markdown fence here
    entry ANSWERED "$h"; afile 12-9-26 $'```\nQ-001: [1]'; both "an answers file with a fence never closed" r
    for a in 'Q-001: seen' '**Q-001:** no, hold it' 'Q-002: [1], and see Q-001 first' 'q-001: [2]' $'Q\xe2\x80\x91001: [2]' $'Q\xc2\xad001: [2]' 'Q001: [2]' \
        'see q 001 first' $'Q-001: [1]\nbut revert it first' $'```\nQ-001: [2]\n```'; do
        entry ANSWERED "$h"; afile 12-9-26 "$a"; both "a file line --check-answer may not read: $a" -
    done
    # An open entry a file answers: --check-answer's line ends " from PATH:LINE" (its row 21, whose contract names these
    # cases), and the rule refuses each, saying what the file line reads.
    entry OPEN "$h"; afile 12-9-26 'Q-001: seen'; both "an open entry a file answers seen" r
    [[ "$output" == *"not marked ANSWERED"*"(unrecognized from docs/human-author/answers-12-9-26.txt:1) picks no option ("* ]] || { echo "$output"; return 1; }
    entry OPEN "$h"; afile 12-9-26 'Q-001: [2]'; both "an open entry a file answers [2]" r
    [[ "$output" == *"(drop from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry" ]] || { echo "$output"; return 1; }
    entry OPEN "$h"; afile 12-9-26 'Q-001: [1]'; both "an open entry a file answers" r
    [[ "$output" == *"not marked ANSWERED"*"(keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry" ]] || { echo "$output"; return 1; }
    ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'; both "the cycle's close of that file answer" w
    afile 12-9-26 'Q-001: [2]'; both "the file line changed after the close" r
    # A range line (check_answer's rows 20 and 23, from main's range-line reader): the same filter, no new printed shape.
    entry OPEN "$h"; afile 12-9-26 'Q-001..002: [1]'; both "an open entry a range line answers" r
    ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'; both "the cycle's close of that range line" w
    afile 12-9-26 'Q-001..002: [2]'; both "the range line changed after the close" r
    entry OPEN "$h"; afile 12-9-26 'Q-001..002: [1] but revert it'; both "an open entry a range line with text after its option answers" r
    # A refused range line that starts with another option is a conflict (check_answer's row 26), so the baseline is not written.
    entry ANSWERED "$h"; afile 12-9-26 $'Q-001..002: [2]\nThanks, both look wrong.'; both "a refused range line with another option beside a recorded [1]" r
    [ "$NW" -ge 30 ] || { echo "only $NW cases wrote a baseline: the corpus no longer tests the accept side"; return 1; }
    # The revisit trigger of this test's run time (docs/reviews/override-log.md, 2026-12-15): past 150 cases it moves to its own file.
    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }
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
@test "the baseline mode writes only under a heading that pins the current hash (another heading refuses, another hash is changed again) and writes only its own file; a missing baseline after a recorded hash is a change" {
    h="$(hashof)"
    mkdir -p docs/working/cycles; echo "Git exec state hash: $h" > docs/working/cycles/cycle-2026-12-01.md
    sec; [[ "$output" == *"changed: the baseline"*"missing"* ]] || { echo "$output"; return 1; }
    entry OPEN "$h"
    bmode
    [[ "$output" == "refuse baseline: "*"not marked ANSWERED"* ]]
    local s
    for s in x merge-x-0123456789ab "git-exec-state-${h:0:15}" "git-exec-state-${h:0:16}: no, revert this" "git-exec-state-$h" "Git-exec-state-${h:0:16}"; do
        entry ANSWERED "$h" "$s"; bmode  # answered keep, but not under a 7c heading (the hash line in the body is not read)
        [[ "$output" == "refuse baseline: Q-001 is not a git exec state entry: its heading must read \"Q-001 · git-exec-state-\" and 16 hex digits"* && ! -e .git/cw-git-exec-state ]] || { echo "$s: $output"; return 1; }
    done
    entry OPEN "$h" merge-x-0123456789ab; ans 'Q-001: [2]'; bmode  # another entry's [2] is no decline of this state
    [[ "$output" == "refuse baseline: Q-001 is not a git exec state entry"* ]] || { echo "$output"; return 1; }
    run --separate-stderr bash "$DC" --git-exec-baseline Q-002; [[ "$status" -eq 0 && "$output" == "refuse baseline: no such entry"* ]] || { echo "$output"; return 1; }  # a skip, in --check-answer's words
    run bash "$DC" --git-exec-baseline 'Q-001 x'; [[ "$status" -eq 1 && "$output" == *"needs one Q-NNN"* ]] || { echo "$output"; return 1; }
    entry ANSWERED "$h"
    git config core.sshCommand ssh
    bmode
    [[ "$output" == "changed again: "*"not the ${h:0:16} in Q-001's heading"* ]] || { echo "$output"; return 1; }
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
@test "the skill's 7c lines name each word the cycle routes on, and the lib's source holds each as the start of a printed line" {
    local top w para; top="$(dirname "$(dirname "$DC")")"
    para="$(sed -n '/^Section 7c (once/,/^Copy section 7c/p' "$top/skills/dev-cycle/SKILL.md")"; [ -n "$para" ]
    for w in 'Entry heading:' 'Git exec state hash:' 'declined:' 'changed again:' 'refuse baseline:'; do
        [[ "$para" == *"\`$w"* ]] || { echo "the skill's 7c lines do not name $w"; return 1; }
        grep -qF -e "\"$w" -e "'$w" "$top/scripts/lib/git-exec-state.sh" || { echo "the lib prints no line starting $w"; return 1; }
    done
}
@test "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" {
    local top f g g2 loop src n=0; top="$(dirname "$(dirname "$DC")")"
    # ges_load's own list is its loop line; the scan's place in it is "$GES_SCAN", which the line above the function names.
    loop="$(sed -n '/^ges_load()/,/^}/s/^ *for f in \(.*\); do$/\1/p' "$top/scripts/lib/git-exec-state.sh")"; [ -n "$loop" ]
    grep -q '^GES_SCAN=.*GES_SCAN="\$GES_SCAN/devcontainer-config/cc-exit-scan\.sh"' "$top/scripts/lib/git-exec-state.sh"
    g="$(sed -n "s/^GATE_CODE='\(.*\)'\$/\1/p" "$top/scripts/lib/dev-cycle-read.sh")"; [ -n "$g" ]
    # Every source line of the scan must name its file in the one shape read here (a quoted path ending /NAME").
    src="$(sed -n 's/^[[:space:]]*\(source\|\.\) .*\/\([^\/"]*\)".*$/\2/p' "$top/devcontainer-config/cc-exit-scan.sh")"
    [ "$(grep -cE '^[[:space:]]*(source|\.)[[:space:]]' "$top/devcontainer-config/cc-exit-scan.sh")" -eq "$(printf '%s\n' "$src" | grep -c .)" ] \
        || { echo "a source line of the scan names no file this test can read"; return 1; }
    for f in cc-exit-scan.sh $src; do
        n=$((n + 1))  # three lists that move together (the lib sources a launcher tool): add a new sourced file to each
        if [ "$f" = cc-exit-scan.sh ]; then g2='"$GES_SCAN"'; else g2="/$f\""; fi
        [[ " $loop " == *"$g2"* ]] || { echo "ges_load does not check $f"; return 1; }
        grep -q -- "extract_commit .*claude-home/devcontainer-config.* devcontainer-config/$f" "$top/devcontainer-config/install.sh" || { echo "install.sh does not stage $f"; return 1; }
        [[ "devcontainer-config/$f" =~ $g ]] || { echo "GATE_CODE does not match $f"; return 1; }
    done
    [ "$n" -ge 2 ]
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
    entry ANSWERED "$(hashof)"; rm -f "$M"  # the test's own commit runs the plants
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
