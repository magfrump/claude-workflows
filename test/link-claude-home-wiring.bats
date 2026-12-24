#!/usr/bin/env bats
# @category slow
# Tests for the settings-wiring merge in devcontainer-config/link-claude-home.sh
# (decision 023, and amendment B which added the permissions block).
#
# The merge runs unattended at every container start against a settings.json the
# agent can also edit, so the properties that matter are the destructive ones:
#
#   1. A fresh (or absent) settings.json gets every wired hook and deny rule
#   2. Re-running never duplicates entries — the merge is exactly idempotent
#   3. Unrelated settings keys, foreign hook entries, and the user's own
#      permission rules survive untouched
#   4. {{CLAUDE_DIR}} resolves to the actual config dir, and _comment never lands
#      in settings.json
#   5. An unparseable settings.json is refused, not overwritten (it may hold real
#      user settings a crash left mangled)
#   6. CC_SKIP_HOOK_WIRING=1 leaves the file completely alone
#   7. Every command in wiring.json points at a hook that actually exists
#   8. The deny rules the guard hook's HARD tier depends on are actually wired —
#      without them that tier is a no-op for Edit/Write (amendment B)
#   9. Every declared command arrives in settings.json BY NAME, not merely in
#      matching quantity — a hook can be declared and still not be installed
#  10. A settings.json holding an older version of one of our groups is replaced,
#      not duplicated (finding A7, 2026-09-12 review)
#
# Exercises the repo's copies, not the installed ones, so the suite is hermetic.

LINKER="${LINK_CLAUDE_HOME:-$BATS_TEST_DIRNAME/../devcontainer-config/link-claude-home.sh}"
WIRING="${WIRING_JSON:-$BATS_TEST_DIRNAME/../hooks/wiring.json}"
REPO_ROOT="$BATS_TEST_DIRNAME/.."

setup() {
  TMP=$(mktemp -d)
  SRC="$TMP/src"
  DEST="$TMP/dest"
  mkdir -p "$SRC/hooks/lib" "$DEST"
  cp "$WIRING" "$SRC/hooks/wiring.json"
  # The merge program the linker runs (shared with install.sh, Q-106 [2]).
  cp "$REPO_ROOT/hooks/lib/wiring-merge.jq" "$SRC/hooks/lib/"
  # The linker only symlinks entries that exist; stubs keep its output quiet
  # without pulling the real payload into the test.
  for d in skills workflows guides patterns scripts; do mkdir -p "$SRC/$d"; done
  touch "$SRC/CLAUDE.md"
  export CC_WORKFLOWS_DIR="$SRC" CLAUDE_CONFIG_DIR="$DEST"
  unset CC_SKIP_HOOK_WIRING
}

teardown() {
  rm -rf "$TMP"
}

# Total hook commands declared in wiring.json, for count assertions.
wired_count() {
  jq '[.hooks[][].hooks[]] | length' "$WIRING"
}

settings_count() {
  jq '[.hooks[][]?.hooks[]?] | length' "$DEST/settings.json"
}

# Total permission rules declared in wiring.json, across every mode.
wired_perm_count() {
  jq '[.permissions[][]] | length' "$WIRING"
}

settings_perm_count() {
  jq '[.permissions[]?[]?] | length' "$DEST/settings.json"
}

@test "fresh volume with no settings.json gets every wired hook and deny rule" {
  run bash "$LINKER"
  [ "$status" -eq 0 ]
  [ -f "$DEST/settings.json" ]
  [ "$(settings_count)" -eq "$(wired_count)" ]
  [ "$(settings_perm_count)" -eq "$(wired_perm_count)" ]
}

@test "merge is idempotent across repeated container starts" {
  bash "$LINKER"
  local first
  first=$(cat "$DEST/settings.json")
  bash "$LINKER"
  bash "$LINKER"
  [ "$(cat "$DEST/settings.json")" = "$first" ]
  [ "$(settings_count)" -eq "$(wired_count)" ]
  [ "$(settings_perm_count)" -eq "$(wired_perm_count)" ]
}

@test "unrelated settings keys, foreign hooks, and user permissions survive the merge" {
  cat > "$DEST/settings.json" <<'EOF'
{
  "theme": "dark",
  "effortLevel": "medium",
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash /user/own.sh" } ] }
    ],
    "Stop": [ { "hooks": [ { "type": "command", "command": "echo done" } ] } ]
  },
  "permissions": {
    "allow": [ "Bash(shellcheck:*)" ],
    "deny": [ "Read(~/.ssh/**)" ]
  }
}
EOF
  run bash "$LINKER"
  [ "$status" -eq 0 ]

  [ "$(jq -r .theme "$DEST/settings.json")" = "dark" ]
  [ "$(jq -r .effortLevel "$DEST/settings.json")" = "medium" ]
  # The user's own Bash hook and their Stop event are both still there.
  [ "$(jq '[.hooks.PreToolUse[].hooks[] | select(.command == "bash /user/own.sh")] | length' "$DEST/settings.json")" -eq 1 ]
  [ "$(jq '.hooks.Stop | length' "$DEST/settings.json")" -eq 1 ]
  # ...alongside ours.
  [ "$(settings_count)" -eq "$(( $(wired_count) + 2 ))" ]

  # We merge only the modes we declare: the user's allow list is untouched, and
  # their own deny entry survives alongside ours.
  [ "$(jq -r '.permissions.allow | join(",")' "$DEST/settings.json")" = "Bash(shellcheck:*)" ]
  [ "$(jq '[.permissions.deny[] | select(. == "Read(~/.ssh/**)")] | length' "$DEST/settings.json")" -eq 1 ]
  [ "$(settings_perm_count)" -eq "$(( $(wired_perm_count) + 2 ))" ]
}

@test "{{CLAUDE_DIR}} is substituted and _comment is stripped" {
  bash "$LINKER"
  run grep -c 'CLAUDE_DIR' "$DEST/settings.json"
  [ "$status" -ne 0 ]          # grep -c exits 1 when there are no matches
  run grep -c '_comment' "$DEST/settings.json"
  [ "$status" -ne 0 ]
  # Every wired command resolves under the real config dir.
  [ "$(jq --arg d "$DEST" '[.hooks[][]?.hooks[]? | select(.command | contains($d))] | length' "$DEST/settings.json")" -eq "$(wired_count)" ]
  # ...and so do the deny rules that name the config dir.
  [ "$(jq --arg d "$DEST" '[.permissions.deny[] | select(contains($d))] | length' "$DEST/settings.json")" \
    -eq "$(jq '[.permissions.deny[] | select(contains("{{CLAUDE_DIR}}"))] | length' "$WIRING")" ]
}

@test "an unparseable settings.json is refused, not overwritten" {
  printf '{not json' > "$DEST/settings.json"
  run bash "$LINKER"
  [ "$status" -eq 0 ]                                  # never aborts the start
  [ "$(cat "$DEST/settings.json")" = '{not json' ]     # left byte-identical
  [[ "$output" == *"not valid JSON"* ]]
}

@test "CC_SKIP_HOOK_WIRING=1 leaves settings.json untouched" {
  printf '{"theme":"light"}\n' > "$DEST/settings.json"
  CC_SKIP_HOOK_WIRING=1 run bash "$LINKER"
  [ "$status" -eq 0 ]
  [ "$(cat "$DEST/settings.json")" = '{"theme":"light"}' ]
}

@test "every command in wiring.json points at a hook that exists" {
  # Guards the failure mode decision 023 was written about: a wiring entry whose
  # target is missing is inert, and nothing else in the suite would notice.
  local missing=0 n=0 script
  while IFS= read -r script; do
    n=$((n + 1))
    [ -e "$REPO_ROOT/hooks/$script" ] || { echo "missing hook: $script"; missing=1; }
  done < <(jq -r '[.hooks[][].hooks[].command] | .[]' "$WIRING" \
            | sed -E 's#.*/hooks/##')
  # A jq failure inside the process substitution is invisible; zero iterations
  # would pass vacuously.
  [ "$n" -gt 0 ]
  [ "$missing" -eq 0 ]
}

@test "every declared hook command arrives in settings.json by name" {
  # The count assertions above would pass if a declared hook were dropped and an
  # unrelated one duplicated. This is finding A7's gap stated as a property:
  # declared ⇒ installed, per command, not per total. It is also the only shape
  # of A7 a hermetic suite can hold — whether the RUNNING container has the hook
  # depends on the image it was built from, which no bats test can reach.
  bash "$LINKER"
  local missing=0 n=0 cmd
  while IFS= read -r cmd; do
    n=$((n + 1))
    [ "$(jq --arg c "$cmd" '[.hooks[][]?.hooks[]? | select(.command == $c)] | length' \
         "$DEST/settings.json")" -eq 1 ] || { echo "not installed: $cmd"; missing=1; }
  done < <(jq -r --arg dir "$DEST" \
            '[.hooks[][].hooks[].command] | .[] | gsub("\\{\\{CLAUDE_DIR\\}\\}"; $dir)' "$WIRING")
  [ "$n" -gt 0 ]                       # zero iterations would pass vacuously
  [ "$missing" -eq 0 ]
}

@test "a stale version of one of our groups is replaced, not duplicated" {
  # Finding A7's second half (2026-09-12): a container start wrote a group, a
  # later wiring.json added a hook to it, and under deep-equality subtraction the
  # old group did not match the new one, so the merge left BOTH and the shared
  # hook fired twice. The fixture is the UserPromptSubmit group with one of its
  # two hooks missing.
  cat > "$DEST/settings.json" <<EOF
{
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [ { "type": "command", "command": "bash $DEST/hooks/batch-feedback-routing-reminder.sh" } ] }
    ]
  }
}
EOF
  # Not vacuous: the wiring's group must hold that hook and at least one more.
  [ "$(jq '[.hooks.UserPromptSubmit[] | select((.hooks | length) > 1)
            | .hooks[] | select(.command | endswith("/batch-feedback-routing-reminder.sh"))] | length' "$WIRING")" -eq 1 ]
  run bash "$LINKER"
  [ "$status" -eq 0 ]
  # Exactly the declared set, with nothing left over from the older group.
  [ "$(settings_count)" -eq "$(wired_count)" ]
  [ "$(jq '.hooks.UserPromptSubmit | length' "$DEST/settings.json")" -eq 1 ]
  [ "$(jq --arg d "$DEST" \
       '[.hooks.UserPromptSubmit[].hooks[] | select(.command == "bash \($d)/hooks/batch-feedback-routing-reminder.sh")] | length' \
       "$DEST/settings.json")" -eq 1 ]
}

@test "the retired auto-approve hook leaves already-merged settings; the user's own Bash hook stays (Q-475)" {
  # The Bash group as the last wiring that carried the hook merged it, the
  # guard's group, and a Bash hook of the user's own. The hook's file is gone.
  [ ! -e "$REPO_ROOT/hooks/auto-approve-allowed-commands.sh" ]
  cat > "$DEST/settings.json" <<EOF
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash /user/own.sh" } ] },
      { "matcher": "Edit|Write|MultiEdit|Bash",
        "hooks": [ { "type": "command", "command": "python3 $DEST/hooks/guard-trusted-writes.py" } ] },
      { "matcher": "Bash",
        "hooks": [ { "type": "command", "command": "bash $DEST/hooks/auto-approve-allowed-commands.sh" },
                   { "type": "command", "command": "bash $DEST/hooks/live-verify-gate.sh" } ] }
    ]
  }
}
EOF
  run bash "$LINKER"
  [ "$status" -eq 0 ]
  run grep -c 'auto-approve-allowed-commands' "$DEST/settings.json"
  [ "$status" -eq 1 ]
  [ "$output" -eq 0 ]
  local name
  for name in "bash /user/own.sh" "bash $DEST/hooks/live-verify-gate.sh" "python3 $DEST/hooks/guard-trusted-writes.py"; do
    [ "$(jq --arg c "$name" '[.hooks.PreToolUse[].hooks[] | select(.command == $c)] | length' \
         "$DEST/settings.json")" -eq 1 ] || { echo "not wired exactly once: $name"; return 1; }
  done
  # The wiring's set plus the user's one, and nothing else.
  [ "$(settings_count)" -eq "$(( $(wired_count) + 1 ))" ]
}

@test "a foreign group is kept even when it shares an event with ours" {
  # The guard on the fix above: provenance subtraction must remove only groups
  # whose every command runs out of our payload. A group that runs the user's
  # own script is theirs, whatever matcher it carries.
  cat > "$DEST/settings.json" <<'EOF'
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash /user/own.sh" } ] }
    ]
  }
}
EOF
  bash "$LINKER"
  [ "$(jq '[.hooks.PreToolUse[].hooks[] | select(.command == "bash /user/own.sh")] | length' \
       "$DEST/settings.json")" -eq 1 ]
  bash "$LINKER"
  [ "$(jq '[.hooks.PreToolUse[].hooks[] | select(.command == "bash /user/own.sh")] | length' \
       "$DEST/settings.json")" -eq 1 ]
}

@test "wiring.json declares only known hook event names" {
  run jq -r '[.hooks | keys[]]
             - ["PreToolUse","PostToolUse","UserPromptSubmit","Stop","SubagentStop","Notification","SessionStart","SessionEnd","PreCompact"]
             | join(",")' "$WIRING"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "wiring.json declares only known permission modes" {
  run jq -r '[.permissions | keys[]] - ["allow","ask","deny"] | join(",")' "$WIRING"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "the deny rules the guard hook's HARD tier depends on are wired" {
  # guard-trusted-writes.py DEFERS on HARD paths for Edit/Write (a hook "ask"
  # would override permissions.deny — Claude Code issue #39344), so if these
  # rules go missing the guard silently stops protecting those paths via the
  # file tools and nothing else in the suite notices. Decision 023 amendment B.
  # Absolute paths need a DOUBLE leading slash: in a permission rule /path is
  # relative to the settings file, so Edit(/abs) matched nothing (host test,
  # Q-049). $DEST is absolute, so /$DEST gives //abs.
  bash "$LINKER"
  local rule
  # Edit(path) covers Write too; there are no Write(path) rules (they never
  # match, and Claude Code warns about each at startup).
  for rule in "Edit(/$DEST/settings*.json)" \
              "Edit(/$DEST/hooks/**)" \
              "Edit(/$DEST/CLAUDE.md)" \
              "Read(/$DEST/.credentials.json)" \
              "Edit(~/CLAUDE.md)"; do
    [ "$(jq --arg r "$rule" '[.permissions.deny[] | select(. == $r)] | length' "$DEST/settings.json")" -eq 1 ] || {
      echo "missing deny rule: $rule"
      return 1
    }
  done
}

@test "the merged settings carry the Bash deny rule for the credentials file (Q-077)" {
  # cc-isolated has no sandbox, so Read(.credentials.json) is the only other
  # rule on that file and it is not made to cover every shell read. Claude Code
  # applies this one even after a hook says allow (host test Q-082).
  bash "$LINKER"
  [ "$(jq '[.permissions.deny[] | select(. == "Bash(*.credentials.json*)")] | length' "$DEST/settings.json")" -eq 1 ]
  # Idempotent like every other rule.
  bash "$LINKER"
  [ "$(jq '[.permissions.deny[] | select(. == "Bash(*.credentials.json*)")] | length' "$DEST/settings.json")" -eq 1 ]
}

@test "legacy single-slash deny rules are pruned; the user's own rules survive" {
  # Settings merged before the Q-049 fix hold Edit(/abs) rules that match
  # nothing. The merge must drop them, not leave them beside the // form.
  mkdir -p "$DEST"
  jq -n --arg d "$DEST" '{permissions: {deny: [
      "Edit(\($d)/settings*.json)", "Read(\($d)/.credentials.json)",
      "Edit(/user/own/rule)", "Bash(rm -rf /)"]}}' > "$DEST/settings.json"
  bash "$LINKER"
  local deny
  deny=$(jq -c '.permissions.deny' "$DEST/settings.json")
  [ "$(jq --arg r "Edit($DEST/settings*.json)" '[.[] | select(. == $r)] | length' <<<"$deny")" -eq 0 ]
  [ "$(jq --arg r "Read($DEST/.credentials.json)" '[.[] | select(. == $r)] | length' <<<"$deny")" -eq 0 ]
  [ "$(jq --arg r "Edit(/$DEST/settings*.json)" '[.[] | select(. == $r)] | length' <<<"$deny")" -eq 1 ]
  [ "$(jq '[.[] | select(. == "Edit(/user/own/rule)" or . == "Bash(rm -rf /)")] | length' <<<"$deny")" -eq 2 ]
}

@test "legacy Write(path) deny rules are pruned; the user's other Write rules survive" {
  # Settings merged before this fix hold a Write twin of every Edit rule.
  # Claude Code matches paths only through Edit() and warns at startup that
  # each Write(path) deny rule never matches, so the merge must drop them.
  mkdir -p "$DEST"
  jq -n --arg d "$DEST" '{permissions: {deny: [
      "Write(/\($d)/settings*.json)", "Write(\($d)/hooks/**)",
      "Write(~/CLAUDE.md)", "Write(/user/own/rule)"]}}' > "$DEST/settings.json"
  bash "$LINKER"
  local deny
  deny=$(jq -c '.permissions.deny' "$DEST/settings.json")
  [ "$(jq '[.[] | select(startswith("Write("))] | length' <<<"$deny")" -eq 1 ]
  [ "$(jq '[.[] | select(. == "Write(/user/own/rule)")] | length' <<<"$deny")" -eq 1 ]
  [ "$(jq --arg r "Edit(/$DEST/settings*.json)" '[.[] | select(. == $r)] | length' <<<"$deny")" -eq 1 ]
}

# Q-025: workflows and the global instructions call helpers by their installed
# path. Both install routes must make those paths resolve: the devcontainer
# linker (exercised here against the real scripts/ dir) and the bare-host
# install, which since decision 037 is install.sh copying CLAUDE_HOME_SRC into
# ~/.claude (behavior covered by test/install-host.bats). Mutation: dropping
# `scripts` from ENTRIES or from CLAUDE_HOME_SRC, or the README no longer
# pointing bare-host users at install.sh, fails this test.
@test "installed ~/.claude/scripts/{lite-review.py,questions.sh} resolve after install" {
  rmdir "$SRC/scripts"
  ln -s "$(cd "$REPO_ROOT/scripts" && pwd)" "$SRC/scripts"
  run bash "$LINKER"
  [ "$status" -eq 0 ]
  [ -f "$DEST/scripts/lite-review.py" ]
  [ -f "$DEST/scripts/questions.sh" ]
  grep -qE '^CLAUDE_HOME_SRC=\(.* scripts( |\))' "$REPO_ROOT/devcontainer-config/install.sh"
  grep -qE '^\./devcontainer-config/install\.sh' "$REPO_ROOT/README.md"
}
