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
# The three notes every successful scan prints, and the fourth when the patterns changed.
NOTES=("note: a commit that changes only comments or blank lines in a gated file is listed too; the hook asks those for no trailer"
    "note: a merge is listed only for gated files its result holds unlike every parent; a clean merge of two sides' changes to one file is such a result"
    "note: a trailer is a line below the subject that starts with its name and a colon; its place and its value are not judged")
NOTE4="note: the hook's patterns differ between the cursor and the tip; a file gated at either end is judged"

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
# scan [CURSOR]: run the script from CURSOR (by default C0, the commit setup made).
scan() { run --separate-stderr bash "$SCAN" "${1-$C0}"; }
# shellcheck disable=SC2154  # bats' run sets $status, $output, $stderr and $lines
show() { echo "status $status"; echo "$output"; echo "$stderr"; git log --oneline --graph --all || :; }
# found LINE...: exit 0, and the lines above the notes are exactly these, in
# this order (with ANY_ORDER set, in any: how git log orders commits on two
# branches depends on whether they were made in the same second).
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
# refused TEXT: exit 2, nothing on stdout, and on stderr a reason line with TEXT after its prefix.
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
    [ "${#lines[@]}" -eq 4 ] && [ "${lines[0]}" = "${NOTES[0]}" ] && [ "${lines[1]}" = "${NOTES[1]}" ] && [ "${lines[2]}" = "${NOTES[2]}" ] || { show; return 1; }
}

@test "a gated commit without its trailer is listed, newest first, with the kind and the gated paths" {
    change "feat: widen" "$E"; local a="$SHA"
    change "feat: three files" "$T" devcontainer-config/install.sh src/a.txt
    scan; found "missing $SHA Live-verified,Host-tool-tested devcontainer-config/install.sh $T" "missing $a Live-verified $E"; summary 2 2
}

@test "the mod check, gated outside devcontainer-config/, is judged as an enforcement file" {
    change $'x\n\nLive-verified: no' scripts/cc-mod-check.sh
    change $'x\n\nHost-tool-tested: no' scripts/cc-mod-check.sh
    scan; found "missing $SHA Live-verified scripts/cc-mod-check.sh"; summary 2 1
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
    [ "${lines[1]}" = "${NOTES[0]}" ] || { show; return 1; }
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

@test "merges: a conflict resolved by taking one parent's file whole is not listed" {
    local tr=$'x\n\nLive-verified: no'
    git checkout -q -b side; echo side > "$E"; commit_all "$tr"; git checkout -q main; echo main > "$E"; commit_all "$tr"
    git merge -q side > /dev/null 2>&1 || :
    [ -n "$(git ls-files -u)" ]   # control: the merge conflicted
    git checkout -q --theirs "$E"; git add -A; git commit -q -m "Merge side, taking its file"
    [ "$(git diff --name-only 'HEAD^1' HEAD)" = "$E" ]   # control: the merge undoes main's change
    scan; found; summary 3 0
}

@test "a cursor that is not an ancestor, not a commit, without a readable hook or not given refuses, with nothing on stdout" {
    git checkout -q -b other; change "elsewhere" src/b.txt; local o="$SHA"; git checkout -q main; change "x" "$E"
    scan "$o"; refused "the cursor $o is not an ancestor of main's tip $SHA"
    scan nope; refused "the cursor nope does not name a commit"
    scan "$(git rev-list --max-parents=0 HEAD)"; refused "hooks/live-verify-gate.sh cannot be read from the cursor"
    refused "(this refusal of the cursor's hook repeats on every run: start from a later commit"
    scan "$(git rev-parse 'HEAD^{tree}')"; refused "does not name a commit"
    scan --output=x; refused "usage: "; [ ! -e x ]
    run --separate-stderr bash "$SCAN"; refused "usage: "
    run --separate-stderr bash "$SCAN" "$C0" extra; refused "usage: "
}

@test "a hook the scan cannot follow on main refuses and names what is wrong; one it can follow is read" {
    change "x" "$E"; local x="$SHA"; git rm -q hooks/live-verify-gate.sh; commit_all "drop the hook"
    scan; refused "hooks/live-verify-gate.sh cannot be read from main's tip $(git rev-parse HEAD)"
    # Each variant is a whole hook: the two lines that set the patterns (e, h), the two that apply them
    # as the real hook does (ue, uh), with something wrong or missing. Its refusal names the count, the line or the pattern.
    local n e="enforcement='^a'" h="host_tools='^x'" nl=$'\n' hooks=() whys=()   # not i: bats' run sets it
    local ue='b="$(printf '\''%s\n'\'' "$files" | grep -E "$enforcement" | sort -u)"' uh='t="$(printf '\''%s\n'\'' "$files" | grep -E "$host_tools" | sort -u)"'
    local rest="$nl$h$nl$ue$nl$uh" at="of hooks/live-verify-gate.sh at main's tip" odd="names enforcement in a way the scan does not model"
    hooks+=("$h$nl$ue$nl$uh"); whys+=("has 0 lines of the form enforcement='PATTERN' at column 0")
    hooks+=("$e${nl}enforcement='^b'$rest"); whys+=("has 2 lines of the form enforcement='PATTERN' at column 0")
    hooks+=("$e${nl}enforcement+='|^b'$rest"); whys+=("line 2 $at")
    hooks+=("$e$nl  enforcement=\"\$enforcement|^b\"$rest"); whys+=("line 2 $at")
    hooks+=("$e${nl}printf -v enforcement '%s' '^b'$rest"); whys+=("line 2 $at")
    hooks+=("$e${nl}read -r enforcement < f$rest"); whys+=("line 2 $at")
    hooks+=("$e${nl}enforcement[0]='^b'$rest"); whys+=("line 2 $at")
    hooks+=("export $e$rest"); whys+=("line 1 $at")
    hooks+=("$e  # the gated set$rest"); whys+=("line 1 $at")
    hooks+=("enforcement=\"^a\"$rest"); whys+=("$odd (it reads one enforcement='PATTERN' line at column 0 and one line that applies it, VAR=")
    hooks+=("enforcement=''$rest"); whys+=("$odd")
    # The line that applies a pattern: anything inside or beside the grep, a second such line, or none.
    hooks+=("$e$nl$h${nl}b=\"\$(printf '%s\\n' \"\$files\" | grep -E \"\$enforcement|^b\" | sort -u)\"$nl$uh"); whys+=("line 3 $at")
    hooks+=("$e$nl$h${nl}b=\"\$(printf '%s\\n' \"\$files\" | grep -E \"\$enforcement\" -v | sort -u)\"$nl$uh"); whys+=("line 3 $at")
    hooks+=("$e$nl$h${nl}b=\"\$(printf '%s\\n' \"\$files\" | grep -E \"\$enforcement\"'|^b' | sort -u)\"$nl$uh"); whys+=("line 3 $at")
    hooks+=("$e$nl$h${nl}b=\"\$(grep -E \"\$enforcement\" f)\"$nl$uh"); whys+=("line 3 $at")
    hooks+=("$e$nl$h$nl$ue; true$nl$uh"); whys+=("line 3 $at")
    hooks+=("$e$rest${nl}c${ue#b}"); whys+=("has 2 lines that apply enforcement as the scan models it")
    hooks+=("$e$nl$h$nl$uh"); whys+=("has 0 lines that apply enforcement as the scan models it")
    hooks+=("enforcement='^a('$rest"); whys+=("the enforcement pattern in hooks/live-verify-gate.sh at main's tip")
    hooks+=("$e$nl$ue"); whys+=("has 0 lines of the form host_tools='PATTERN' at column 0")
    mkdir -p hooks
    for n in "${!hooks[@]}"; do
        printf '%s\n' "${hooks[$n]}" > hooks/live-verify-gate.sh; commit_all "hook $n"
        scan; refused "${whys[$n]}"
        refused "(fix the hook, or teach the scan its new form, before the scan can run again: keep the old cursor)"
    done
    # What the reader follows: the four lines, with the names in comment lines too.
    printf '%s\n' "# enforcement='^old' was the pattern" "$e" "  # host_tools= is next" "$h" "$ue" "$uh" > hooks/live-verify-gate.sh
    commit_all "a hook the reader follows"
    # Its patterns gate nothing here; the cursor's (the real hook) gate the first commit's file.
    scan; found "missing $x Live-verified $E"; [ "${lines[4]}" = "$NOTE4" ] || { show; return 1; }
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

@test "patterns changed inside the range: a file gated at either end is judged, and a note says so" {
    change "feat: widen, no trailer" "$E"; local a="$SHA"
    sed -i 's#|egress/)#)#' hooks/live-verify-gate.sh; commit_all "the hook stops gating the egress lists"
    [ "$(grep -c 'egress/)' hooks/live-verify-gate.sh)" = 0 ]   # control: the pattern narrowed
    scan; found "missing $a Live-verified $E"; summary 2 1
    [ "${#lines[@]}" -eq 6 ] && [ "${lines[4]}" = "$NOTE4" ] || { show; return 1; }
    # From the narrowed hook on, an egress change is not gated at either end, and no fourth note prints.
    local narrowed; narrowed="$(git rev-parse HEAD)"; C0="$narrowed"; change "an egress list, ungated now" "$E"
    scan; found; summary 1 0; [ "${#lines[@]}" -eq 4 ] || { show; return 1; }
    # Widened again: the tip's pattern gates what the cursor's does not.
    cp "$REPO_ROOT/hooks/live-verify-gate.sh" hooks/; commit_all "the hook gates the egress lists again"
    scan "$narrowed"; found "missing $SHA Live-verified $E"; [ "${lines[4]}" = "$NOTE4" ] || { show; return 1; }
}

@test "the tip is fixed before the scan: a commit that lands meanwhile waits for the next run" {
    change "x" "$E"; local tip="$SHA" real; real="$(command -v git)"
    # The real git, but the script's one rev-list call, made after it has fixed the tip, lands a commit first.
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
    # Controls, each with only its own setting changed. git's own rename detection names only a rename's new path.
    [ "$(git log -1 --name-only --format= "$r")" = src/tool.sh ]
    git config diff.external "$BATS_TEST_TMPDIR/driver"
    git log -1 -p --ext-diff "$r" > /dev/null && rm "$BATS_TEST_TMPDIR/ran"   # the driver runs when git is asked to use it
    git config --unset diff.external; git config log.showRoot false
    [ -z "$(git log -1 --name-only --format= "$SHA")" ]   # a root's files are hidden
    git config --unset log.showRoot; git config diff.relative true; cd src
    [ -z "$(git log -1 --name-only --format= "$a")" ]   # from src/, names outside it are dropped
    # All three at once for the scan.
    git config log.showRoot false; git config diff.external "$BATS_TEST_TMPDIR/driver"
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

@test "the hook's code is the code the scan was written against" {
    # The scan judges by the hook's two patterns alone, so this pins everything else the hook does: its
    # text without comment lines and blank lines and with the two pattern values blanked (a comment at the
    # end of a code line is part of that line, so editing one moves the digest too). If it fails, the hook's
    # code changed. Check that the hook still gates by those two patterns and nothing else (the script's
    # header, "What it leaves out"), teach the script's reader any new form, then put the new digest here.
    local now
    now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
    [ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
}
