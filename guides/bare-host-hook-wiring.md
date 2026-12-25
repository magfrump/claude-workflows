# Wiring the hooks on a bare host

**Scope.** Inside the `cc-isolated` devcontainer none of this is needed: at every
container start `devcontainer-config/link-claude-home.sh` merges `hooks/wiring.json`
into `~/.claude/settings.json` (decision 023 and its amendments). This guide is the
procedure for a **bare host**: a plain checkout whose global files `install.sh` has
copied into `~/.claude`, per the README's Claude Code setup (decision 037). Since
Q-106 [2] (2026-10-15), `install.sh`'s `~/.claude` target runs the same merge, from
the same program (`hooks/lib/wiring-merge.jq`), and shows its result in that target's
review before the y (§2). The hardening in §3 is still a manual edit of a guarded file
that no repo artifact tracks.

It replaces the three `docs/working/wire-*.md` docs, archived 2026-08-06. Their JSON
snippets were superseded by `hooks/wiring.json`. The bare-host notes below were carried
over from them.

## 1. Install the hook scripts

`./devcontainer-config/install.sh` does this. Answer y to its `~/.claude` target after
reading the review. First close every Claude Code session and stop every
cc-isolated container. The installer checks for both at startup, again before the
`~/.claude` target stages, and after each y, and refuses while it finds either (Q-058; see
`install.sh --help` and decision 037, "Trust model"), since a running agent could
change what you review before it is installed. The checks are samples, not a lock,
so also stop any helper or loop an agent session left running. There is one convention: **every hook is a copy**. The installer
copies the whole `hooks/` directory (including `hooks/lib/`) and the whole `scripts/`
directory, so hooks that find their helpers by their own path (`log-usage.sh` →
`lib/usage-common.sh` and `../scripts/lib/`; `claude-config-audit.sh` →
`../scripts/claude_config_audit.py`) keep working.

This supersedes the old split, which used symlinks for the non-blocking hooks and copies
for the permission-path hooks, along with the open follow-up that `claude-config-audit.sh`
was still a symlink. The reason for copies is the one that used to apply to the security
hooks alone. `permissions.deny` and sandbox `denyWrite` protect `~/.claude`, but the
checkout is an ordinary writable directory. A link would let an unreviewed repo edit
change live behavior. A copy changes only when you rerun `install.sh` and answer y.
Rerun it after every pull.

Every hook `wiring.json` names must be installed before you wire it. A wired
`bash <missing path>` exits 127, which Claude Code shows as a non-blocking error on
every matching tool call.

## 2. Merge `hooks/wiring.json` into `~/.claude/settings.json`

`hooks/wiring.json` is the canonical wiring. It has two sections, `hooks` (event,
matcher, command) and `permissions.deny`.

**`install.sh` does this merge (Q-106 [2]).** The `~/.claude` review ends with a
`settings.json:` diff of your file (as `jq` prints it) against the merged result, and
the y applies both. For each event the wiring carries, groups whose commands all run
something under `~/.claude/hooks/` are replaced by the current wiring's (FP-161); a group
of ours under an event the wiring no longer has stays until you remove it. Each wiring
rule is added once (a rerun never duplicates one), its
legacy single-slash form under `~/.claude` dropped (Q-049), and the `Write(path)` twin of
each `Edit(path)` rule dropped (Claude Code never matches it); everything else is kept.
Above the diff, the review lists by name each hook the merge unwires or adds
(`UNWIRE hook:`, `ADD hook:`), each rule it removes (`REMOVE deny rule:`) and each
non-deny rule it adds (`ADD allow rule:`), or says `(none — …)`. A hook there is
named by event, matcher and command (`UNWIRE hook: "PreToolUse [Bash] python3 …"`),
so a hook moved to another matcher shows as an UNWIRE and an ADD, and a second copy of
a wired hook shows as an ADD. Read that list
first: the merge moves our groups to the end, so in the diff a group that stays wired
also shows as `-`/`+` when one of your own groups follows it. The old file
goes to `~/.claude/.claude-workflows-backup/<stamp>/settings.json`. Nothing is written
when the file is a symlink, unreadable or not one JSON object, `jq` is missing, `wiring.json`
is not one object whose every hook is a `command` hook running
`bash|python3 {{CLAUDE_DIR}}/hooks/<path>` (or has a group that is empty, carries a key
other than `matcher` and `hooks`, or has a non-string `matcher`), the payload lacks
the merge program, or the
merge fails: the review says why, and a `REMINDER` follows if `wiring.json` changed.
An edit to the file between the review and the y refuses the install.

To merge by hand, print the wiring with the `{{CLAUDE_DIR}}` token resolved and the
comment dropped:

```sh
jq --arg dir "$HOME/.claude" \
  'del(._comment) | walk(if type == "string" then gsub("\\{\\{CLAUDE_DIR\\}\\}"; $dir) else . end)' \
  ~/claude-workflows/hooks/wiring.json
```

Merge the output into `~/.claude/settings.json` by hand:
- For each event key under `hooks`, remove any older copy of these groups (every
  command under `~/.claude/hooks/`), then add these beside your own; an old copy left
  in place fires its hooks twice (FP-161).
- Add the `permissions.deny` rules to your existing list.

Then check that the file still parses: `jq . ~/.claude/settings.json >/dev/null && echo OK`.

The deny rules are not optional. On its HARD tier (`~/.claude/settings*.json`,
`~/.claude/hooks/**`, `~/.claude/CLAUDE.md`, `~/CLAUDE.md`), `guard-trusted-writes.py`
defers for the file tools and leaves the blocking to these rules. It was built that way
because Claude Code issue #39344 reported that a hook "ask" overrode `permissions.deny`.
In headless runs on Claude Code 2.1.347 to 2.1.358, a deny rule held against a hook "ask" for
Bash, Write and Edit
(`docs/working/research-2026-12-15-permission-premises-retest.md`,
`docs/working/research-2026-12-24-guard-ask-by-mode.md` section 5), but the guard still
defers. Wire the hook without these rules and that tier does nothing for Edit/Write
(decision 023 amendment B). One spelling
is not left to the rules: a path that reads as one of that tier and has a `..` segment in
it is denied by the guard itself, with a reason that says to respell it without `..` if the
real file is not one of that tier, and to make the change outside Claude if it is. The guard's
matcher must include `Bash`, or its Bash write-detection branch never runs.

**Still on the old symlink install? Its checkout copies can't be edited with Claude's file tools.**
While a global file is symlinked into `~/.claude` (the README's install before the
copy-based `install.sh`), the guard **denies** Claude's file tools on its checkout copy,
tainted session or not: `global-instructions/CLAUDE.md` behind a linked
`~/.claude/CLAUDE.md`, and every `hooks/<name>` linked one file at a time into
`~/.claude/hooks/`. For the linked hooks the guard is the only gate: no deny rule names
a hook's checkout path, and Claude Code (2.1.347) does not follow the links inside a real
`hooks/` directory, so without the guard the write would only prompt (or run under
`bypassPermissions`, or under another hook's `allow`). NotebookEdit on that path is not
gated at all: the guard's matcher leaves it out, so it prompts or runs as above
(`docs/working/research-2026-12-15-edit-deny-untested-cases.md`, rows 15-16). The linked `CLAUDE.md` is covered twice: Claude Code 2.1.347
refuses its checkout path too (`docs/working/research-2026-12-15-edit-deny-untested-cases.md`,
row 17), inferred from that outcome to resolve the link the `~/.claude/CLAUDE.md` deny
rule names; the guard would deny it as well. A hook deny has no approve option, so make these edits outside
Claude (Q-050). Bash writes naming the checkout `global-instructions/CLAUDE.md` are
denied too; Bash writes to a linked hook's checkout path are NOT gated by this hook, a
pre-existing gap alongside N2/A8. Running `install.sh` replaces the links with copies,
after which no checkout file is a live global file and this restriction no longer applies.

When `wiring.json` changes, the next `install.sh` run merges it again (above). After
a hand merge, rerun `install.sh`: its review shows anything your merge left out.

## 3. Hardening that `wiring.json` does not carry (still manual)

These were applied on 2026-07-09 and are recorded here because `settings.json` has
no history:

- **`permissions.allow`:** remove prefixes that allow arbitrary execution: `find:*`,
  `fd:*`, `wsl:*`, `hyperfine:*`, `sed -n:*`, `terraform plan:*`. The allowed
  substitutes are in `guides/sandbox-tool-map.md`.
- **`sandbox`:** enable it. Set `denyRead` to mirror the credential deny list, and
  `denyWrite` to `~/.claude`, `~/CLAUDE.md` and the auditor script. The sandbox is
  deliberately broader than the Edit/Write deny rules: memories stay writable with the
  file tools, while Bash sees `~/.claude` as read-only.
  Note (not verified from inside the container): the upstream-drift audit of
  2026-12-14 (item 7, `docs/working/feedback/claude-workflows upstream-drift audit.md`)
  reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer
  read SSH or cloud logins by default. Expect `git` over SSH to fail inside the
  bare-host sandbox. Prefer running that `git` outside the sandbox (your own
  terminal) over re-allowing `~/.ssh` reads: that would make the keys readable to
  every sandboxed command, and the credential `denyRead` above does not list
  `~/.ssh`, so nothing else would keep them out.
- **WSL2 prerequisite:** bwrap needs
  `C:\Program Files\ClaudeCode\managed-settings.json` (containing `{}`) and
  `managed-settings.d\` to exist. Create both as a Windows admin, or **every** Bash call
  fails at sandbox setup.
- **Config auditor location:** `claude-config-audit.sh` looks for the auditor at
  `CLAUDE_CONFIG_AUDIT_SCRIPT`, then `<hook dir>/../scripts/`, then `~/private_reviews/`.
  If it finds none, the hook does nothing. With the `install.sh` copy, the second of those
  is `~/.claude/scripts/claude_config_audit.py`, which the sandbox `denyWrite ~/.claude`
  (above) already covers. A policy-file attacker who can edit the scanner can blind it,
  so if you use the `~/private_reviews/` fallback, add that path to `denyWrite` too. See
  `guides/claude-config-security-checkup.md`.

## 4. Verify

Guard: inside a session, this must be denied before it runs (no file created):
`echo canary > ~/.claude/hooks/CANARY-delete-me.txt`

Taint marking (simulated payload, outside a session):

```sh
printf '{"session_id":"testsid","tool_name":"WebFetch"}' \
  | python3 ~/.claude/hooks/web-taint-mark.py && ls /tmp/cc-web-taint/testsid
```

Tainted session + write to a soft policy path -> permissionDecision "ask" (after the
block above, which taints the session `testsid`):

```sh
printf '{"session_id":"testsid","permission_mode":"default","tool_name":"Write","tool_input":{"file_path":"%s/.claude/skills/x/SKILL.md"}}' "$HOME" \
  | python3 ~/.claude/hooks/guard-trusted-writes.py
```

Without `permission_mode`, or with `bypassPermissions` there, the same call gives "deny"
(see the gaps below). Then clear the mark, after which the guard says nothing:

```sh
rm -f /tmp/cc-web-taint/testsid
```

Config audit: a HIGH directive prints a SECURITY AUDIT block and exits 2. (The payload
is split across two printf arguments so this guide doesn't flag itself.)

```sh
T="${TMPDIR:-/tmp}"
printf '%s%s' '{"permissionMode": "bypass' 'Permissions"}' > "$T/settings.json"
printf '{"tool_name":"Edit","tool_input":{"file_path":"%s/settings.json"}}' "$T" \
  | bash ~/.claude/hooks/claude-config-audit.sh; echo "exit=$?"
rm "$T/settings.json"
```

The hook test suites cover the same ground offline: `bats test/hooks/`.

## Known accepted gaps

- Taint marking covers only `WebSearch|WebFetch`. MCP web tools have to be added to the
  matcher by name.
- Taint is keyed on the session id. Workflow subagents report their parent's id, so
  one subagent's fetch taints the parent and all its siblings (observed 2026-11-19).
  Agent-tool subagents do too (Claude Code 2.1.357).
- In a tainted session a subagent's Bash command that would ask is denied, with the way
  round in the message, because a background agent's prompt can wait unseen. Its `Edit`
  or `Write` to a soft policy file still asks, and can still wait.
- The guard asks only in the permission modes `default`, `acceptEdits`, `dontAsk`, `plan`
  and `auto`. In any other mode, or when the hook's input names none, it refuses what it
  would ask about, from the main conversation and from subagents: in `bypassPermissions`
  Claude Code 2.1.358 writes some files although the hook asked. Whether the question
  reaches you in `auto` and `plan` is not proven (the guard's header, "Modes").
- `Edit` and `Write` in the session's own scratchpad, or in a background session's own
  `~/.claude/jobs/<id>/tmp/`, do not ask, whatever the file's name, unless it is in a git
  worktree checked out there. A link that leaves the folder, or a file the guard cannot
  check, is not passed. A full clone there is not told apart from other scratch files, and
  a whole folder copied out of scratch by a command that names no policy file is not seen. The
  guard works both folders out from the session id and `CLAUDE_JOB_DIR`; if a Claude Code
  release moves them, the asks come back (the guard's header, "Scratch").
- The guard's Bash write detection is regex heuristics, not a shell parse, so an
  obfuscated write can get past it, and so can some ordinary ones (`patch`, a Python
  heredoc; the guard's `TODO(A8)` lists them). The backstop is sandbox `denyWrite ~/.claude`, and
  only where a sandbox is actually configured. The PostToolUse config audit is wired
  for `Edit|Write|MultiEdit` only and exits early for Bash, so it does not cover this
  path. It also reports to the model, not to you.
- **False positive:** the guard scans prose inside a command as if it were shell. A
  heredoc commit message that names a hard policy path is denied, because the
  `Co-Authored-By: ... <noreply@anthropic.com>` trailer's closing `>` matches the
  redirect regex. Write the message to a file and use `git commit -F <file>`.
- Where no sandbox runs (cc-isolated has none), the shell backstop for the credentials
  file is the `Bash(*.credentials.json*)` deny rule. The `Read(...)` rule stops only some
  shell reads (`cat`, not `curl -d @FILE`). Claude Code applies the deny even after a hook
  `allow` (host test Q-082). It is a string match, so a spelling without the literal name
  (a glob such as `~/.claude/.c*`) gets past it.
- An `Edit(...)` deny does not stop every shell write: where an allow rule covers `ln`,
  `ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it.
- **No hook here approves a command.** `auto-approve-allowed-commands.sh` did, and was
  removed on 2026-12-24 (decision log row 97): Claude Code now matches piped and compound
  commands against your allow rules itself. In `auto` mode, all 8 commands it approved in
  30 days run without it. In other modes some commands it approved ask again although
  your rules allow every part, such as `cd DIR && git log`, or `ls /tmp` and
  `cd /tmp; ls` (a path outside the project).
  `install.sh` unwires it (its review shows an `UNWIRE hook:` line). An old entry can
  stay if the merge did not run, if it shares a group with a hook of your own, or if it
  names another config dir or spells the path differently. Delete it by hand: with the
  file gone it shows a non-blocking error on each shell command, and with an old copy of
  the file still there it goes on approving.
