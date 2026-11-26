#!/usr/bin/env bats
# @category fast
# Contract tests for scripts/live-verify-trailer-scan.sh, each in a throwaway
# repository under $BATS_TEST_TMPDIR (test/lib/build-loop-fixtures.bash) whose
# main holds this repo's real hooks/live-verify-gate.sh, so the suite also pins
# that the script can read the hook's two pattern lines as they are written.
# Brief 2026-11-26-live-verify-trailer-scan.

bats_require_minimum_version 1.5.0
load ../lib/build-loop-fixtures

E=devcontainer-config/egress/base.txt   # an enforcement file: Live-verified
T=devcontainer-config/cc-push.sh        # a host tool: Host-tool-tested

setup() {
    bl_setup
    SCAN="$REPO_ROOT/scripts/live-verify-trailer-scan.sh"
    mkdir -p hooks devcontainer-config/egress src
    cp "$REPO_ROOT/hooks/live-verify-gate.sh" hooks/
    echo base > "$E"; echo tool > "$T"; echo code > src/a.txt
    commit_all "fixture: the real hook and one file of each kind"
    C0="$(git rev-parse HEAD)"
}

# change MESSAGE PATH...: a new line in each PATH, committed; sets SHA.
change() {
    local m="$1" p; shift
    for p in "$@"; do mkdir -p "$(dirname "$p")" && echo "line $RANDOM" >> "$p"; done
    git add -A && git commit -q -m "$m" && SHA="$(git rev-parse HEAD)"
}
# scan [CURSOR]: run the script from CURSOR (the fixture's first commit).
scan() { run --separate-stderr bash "$SCAN" "${1-$C0}"; }
# shellcheck disable=SC2154  # bats' run sets $status, $output, $stderr and $lines
show() { echo "status $status"; echo "$output"; echo "$stderr"; git log --oneline --graph --all || :; }
# found LINE...: exit 0, and the lines above the notes are exactly these, in
# this order (with ANY_ORDER set, in any: commits on two branches made in the
# same second have no fixed order in git log).
found() {
    local got want
    got="$(printf '%s\n' "$output" | grep -v -e '^note: ' -e '^scanned ' || :)"; want="$(printf '%s\n' "$@")"
    [ -z "${ANY_ORDER-}" ] || { got="$(sort <<< "$got")"; want="$(sort <<< "$want")"; }
    [ "$status" -eq 0 ] && [ "$got" = "$want" ] || { echo "want: $*"; show; return 1; }
}
# summary N M [TIP]: the last line reports N commits scanned and M listed, from C0 to TIP (main's tip).
summary() {
    local tip="${3:-$(git rev-parse refs/heads/main)}"
    [ "${lines[-1]}" = "scanned $C0..$tip commits=$1 missing=$2 next-cursor=$tip" ] || { echo "want: $*"; show; return 1; }
}
# refused TEXT: exit 2, nothing on stdout, and the reason line on stderr holds TEXT.
refused() {
    [ "$status" -eq 2 ] && [ -z "$output" ] && [[ $'\n'"$stderr" == *$'\nlive-verify-trailer-scan: could not scan: '*"$1"* ]] \
        || { echo "want: $1"; show; return 1; }
}

@test "a gated commit that carries its trailer is not listed, wherever the line sits below the subject" {
    change $'feat: the usual shape\n\nLive-verified: no — fixture\nConfidence: high\n\nCo-Authored-By: A <a@example.invalid>' "$E"
    change $'feat: git\'s own trailer block\n\nBody.\n\nLive-verified: 3f2a9c0e' "$E"
    change $'fix: after a wrapped line\n\nNotes: wrapped\nwith no indent.\nHost-tool-tested: no (fixture)\n\nCo-Authored-By: A <a@example.invalid>' "$T"
    change "feat: not gated, no trailer" src/a.txt
    scan; found; summary 4 0
    [ "${#lines[@]}" -eq 4 ] && [[ "${lines[0]}" == "note: "*comments* && "${lines[1]}" == "note: "*merge* && "${lines[2]}" == "note: "*trailer* ]] || { show; return 1; }
}

@test "a gated commit without its trailer is listed, newest first, with the kind and the gated paths" {
    change "feat: widen" "$E"; local a="$SHA"
    change "feat: three files" "$T" devcontainer-config/install.sh src/a.txt
    scan; found "missing $SHA Live-verified,Host-tool-tested devcontainer-config/install.sh $T" "missing $a Live-verified $E"; summary 2 2
}

@test "each kind needs its own trailer: the other kind's does not count" {
    change $'x\n\nHost-tool-tested: no' "$E"; local a="$SHA" b c d
    change $'x\n\nLive-verified: no' "$T"; b="$SHA"
    change $'x\n\nLive-verified: no' "$E" "$T"; c="$SHA"
    change $'x\n\nHost-tool-tested: no' "$E" "$T"; d="$SHA"
    change $'x\n\nHost-tool-tested: no\nLive-verified: no' "$E" "$T"
    scan; found "missing $d Live-verified $E" "missing $c Host-tool-tested $T" "missing $b Host-tool-tested $T" "missing $a Live-verified $E"; summary 5 4
}

@test "the trailer's name in the subject, mid-line, indented, in another case or with no colon is not a trailer" {
    change "docs: explain the Live-verified: rule" "$E"; local a="$SHA" b
    change $'Live-verified: opens the subject\nLive-verified: second line of the subject paragraph' "$E"; b="$SHA"
    change $'x\n\nThe trailer Live-verified: no sits mid-line.\n  Live-verified: indented\nlive-verified: no\nLive-verified no' "$E"
    scan; found "missing $SHA Live-verified $E" "missing $b Live-verified $E" "missing $a Live-verified $E"
}

@test "a comment-only change with no trailer is listed, and a note says so" {
    echo '# only a comment' >> "$E"; commit_all "docs: a comment"
    scan; found "missing $(git rev-parse HEAD) Live-verified $E"
    [[ "$output" == *"note: a commit that changes only comments or blank lines in a gated file is listed too"* ]] || { show; return 1; }
}

@test "a file name git would quote is still matched, and printed as one shell word" {
    change "feat: two new lists" "devcontainer-config/egress/extra-ü.txt" "devcontainer-config/egress/two words.txt"
    # Control: git's default output quotes the first name, which defeats a pattern anchored at ^.
    [[ "$(git log -1 --name-only --format=)" == *'"devcontainer-config/egress/extra-\303\274.txt"'* ]]
    scan; found "missing $SHA Live-verified \$'devcontainer-config/egress/extra-\\303\\274.txt' devcontainer-config/egress/two\\ words.txt"
}

@test "merges: a side branch's commits are scanned, and a merge of them is not listed" {
    git checkout -q -b side
    change $'x\n\nLive-verified: no' "$E"; change "feat: on the side, no trailer" devcontainer-config/install.sh; local s="$SHA"
    git checkout -q main; change "main work" src/a.txt
    git merge -q --no-ff -m "Merge side" side
    scan; found "missing $s Live-verified devcontainer-config/install.sh"; summary 4 1
}

@test "merges: a merge is listed for a gated file its result holds unlike every parent, unless it carries the trailer" {
    local m k tr=$'x\n\nLive-verified: no'
    for k in 1 2; do
        git checkout -q -b "side$k"; change "side $k" src/b.txt; git checkout -q main; change "main $k" src/a.txt
        git merge -q --no-ff --no-commit "side$k"; echo "added by merge $k" >> "$E"; git add -A
        if [ "$k" = 1 ]; then git commit -q -m "Merge side1"; m="$(git rev-parse HEAD)"; else git commit -q -m $'Merge side2\n\nLive-verified: no'; fi
    done
    scan; found "missing-merge $m Live-verified $E"; summary 6 1
    # A clean merge of two sides' trailered changes to one gated file is such a result too (the second note).
    C0="$(git rev-parse HEAD)"; printf '%s\n' 1 2 3 4 5 6 7 8 9 > "$E"; commit_all "$tr"
    git checkout -q -b side3; sed -i '1s/.*/one/' "$E"; commit_all "$tr"
    git checkout -q main; sed -i '9s/.*/nine/' "$E"; commit_all "$tr"; git merge -q --no-ff -m "Merge side3" side3
    scan "$C0"; found "missing-merge $(git rev-parse HEAD) Live-verified $E"; summary 4 1
}

@test "a cursor that is not an ancestor, not a commit or not given refuses, with nothing on stdout" {
    git checkout -q -b other; change "elsewhere" src/b.txt; local o="$SHA"; git checkout -q main; change "x" "$E"
    scan "$o"; refused "the cursor $o is not an ancestor of main's tip $SHA"
    scan nope; refused "the cursor nope does not name a commit"
    scan "$(git rev-parse 'HEAD^{tree}')"; refused "does not name a commit"
    scan --output=x; refused "usage: "; [ ! -e x ]
    run --separate-stderr bash "$SCAN"; refused "usage: "
    run --separate-stderr bash "$SCAN" "$C0" extra; refused "usage: "
}

@test "a hook the scan cannot read on main refuses and names what is wrong" {
    change "x" "$E"; git rm -q hooks/live-verify-gate.sh; commit_all "drop the hook"
    scan; refused "hooks/live-verify-gate.sh cannot be read from main's tip $(git rev-parse HEAD)"
    local n ok="host_tools='^x'" hooks=() whys=()   # not i: bats' run sets it
    hooks+=("$ok"); whys+=("has 0 lines starting enforcement=")
    hooks+=("enforcement='^a'"$'\n'"enforcement='^b'"$'\n'"$ok"); whys+=("has 2 lines starting enforcement=")
    hooks+=("enforcement=\"^a\""$'\n'"$ok"); whys+=("exactly one, a single-quoted pattern")
    hooks+=("enforcement=''"$'\n'"$ok"); whys+=("exactly one, a single-quoted pattern")
    hooks+=("enforcement='^a('"$'\n'"$ok"); whys+=("the enforcement pattern in hooks/live-verify-gate.sh")
    hooks+=("enforcement='^a'"); whys+=("has 0 lines starting host_tools=")
    mkdir -p hooks
    for n in "${!hooks[@]}"; do
        printf '%s\n' "${hooks[$n]}" > hooks/live-verify-gate.sh; commit_all "hook $n"
        scan; refused "${whys[$n]}"
    done
}

@test "an empty range scans nothing and hands the cursor back" {
    scan; found; summary 0 0
}

@test "the patterns come from main's commit, not from the checkout's copy of the hook" {
    change "x" "$E"; local a="$SHA"; change "y" src/a.txt
    git checkout -q -b work; printf '%s\n' "enforcement='^src/'" "host_tools='^src/'" > hooks/live-verify-gate.sh; commit_all "another hook, on a branch"
    echo "enforcement='^nothing'" > hooks/live-verify-gate.sh   # and an uncommitted third
    scan; found "missing $a Live-verified $E"; summary 2 1
}

@test "the tip is fixed before the scan: a commit that lands meanwhile waits for the next run" {
    change "x" "$E"; local tip="$SHA" real; real="$(command -v git)"
    # The real git, but the first rev-list call (the script's first after it fixes the tip) lands a commit first.
    mkdir "$BATS_TEST_TMPDIR/bin"
    cat > "$BATS_TEST_TMPDIR/bin/git" <<EOF
#!/bin/bash
if [[ " \$* " == *" rev-list "* && ! -e "$BATS_TEST_TMPDIR/landed" ]]; then
  : > "$BATS_TEST_TMPDIR/landed"
  echo late >> "$R/$E" && "$real" -C "$R" commit -q -am "late, no trailer" || exit 97
fi
exec "$real" "\$@"
EOF
    chmod +x "$BATS_TEST_TMPDIR/bin/git"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" scan
    [ -e "$BATS_TEST_TMPDIR/landed" ] && [ "$(git rev-parse main)" != "$tip" ] || { show; return 1; }
    found "missing $tip Live-verified $E"; summary 1 1 "$tip"
    scan "$tip"; found "missing $(git rev-parse main) Live-verified $E"
}

@test "repository config and an inherited GIT_DIR do not change the list" {
    change "x" "$E"; local a="$SHA" r
    git mv "$T" src/tool.sh; commit_all "a gated file renamed out of the gated set"; r="$(git rev-parse HEAD)"
    git checkout -q --orphan island; git rm -rqf .; change "a second root" devcontainer-config/install.sh
    git checkout -q main; git merge -q --allow-unrelated-histories -m "Merge island" island
    git init -q -b main "$BATS_TEST_TMPDIR/elsewhere"
    printf '#!/bin/sh\n: > "%s"\n' "$BATS_TEST_TMPDIR/ran" > "$BATS_TEST_TMPDIR/driver"; chmod +x "$BATS_TEST_TMPDIR/driver"
    git config diff.relative true; git config diff.renames true; git config log.showRoot false
    git config diff.external "$BATS_TEST_TMPDIR/driver"
    cd src
    # Controls: each setting changes what a plain git prints here, and the driver runs.
    [ -z "$(git log -1 --name-only --format= "$a")" ] && [ -z "$(git log -1 --name-only --format= "$SHA")" ]
    [ "$(git log -1 --name-only --format= "$r")" = tool.sh ] && git log -1 -p --ext-diff "$r" > /dev/null && rm "$BATS_TEST_TMPDIR/ran"
    GIT_DIR="$BATS_TEST_TMPDIR/elsewhere/.git" scan
    ANY_ORDER=1 found "missing $SHA Live-verified devcontainer-config/install.sh" "missing $r Host-tool-tested $T" "missing $a Live-verified $E"
    summary 4 3
    [ ! -e "$BATS_TEST_TMPDIR/ran" ]
}

@test "a shallow repository, no default branch by name, no repository and a missing lib each refuse" {
    change "x" "$E"
    git rev-parse HEAD > .git/shallow; scan; refused "the repository is shallow"; rm .git/shallow
    git branch -q -m main trunk; scan; refused "no default branch found by name"
    mkdir "$BATS_TEST_TMPDIR/plain"; cd "$BATS_TEST_TMPDIR/plain"
    GIT_CEILING_DIRECTORIES="$BATS_TEST_TMPDIR" scan; refused "git finds no repository"
    cp "$SCAN" "$BATS_TEST_TMPDIR/alone.sh"; cd "$R"
    run --separate-stderr bash "$BATS_TEST_TMPDIR/alone.sh" "$C0"; refused "lib/dev-cycle-read.sh is missing"
}

@test "a changed path the one-pass reader would take for a commit header refuses" {
    # The gated file sorts after the false header, so a line was already found when the count stops the scan.
    change "a full header's shape, counted against rev-list" $'\001\001' $'\001'"$C0"$'\002\002\003' "$E"
    scan; refused "git log printed 2 commits where rev-list counts 1"
    change "not a header's shape" $'\001a' $'\001b'
    scan; refused "a commit header the scan cannot read"
}

@test "--help prints the usage from the script's header and exits 0" {
    run --separate-stderr bash "$SCAN" --help
    [ "$status" -eq 0 ] && [[ "${lines[0]}" == "live-verify-trailer-scan.sh: "* && "$output" != *"set -euo"* \
        && "$output" == *"Usage: scripts/live-verify-trailer-scan.sh CURSOR"*"What it leaves out"*"Exit: 0 the scan ran"* ]] || { show; return 1; }
}

@test "a scan writes nothing in the repository" {
    change "x" "$E"; local before; before="$(ls -lAR --time-style=full-iso "$R")"
    scan; found "missing $SHA Live-verified $E"
    [ "$(ls -lAR --time-style=full-iso "$R")" = "$before" ] && [ -z "$(git status --porcelain)" ]
}
