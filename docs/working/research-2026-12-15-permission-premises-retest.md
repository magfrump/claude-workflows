# Research: the permission premises, re-tested on Claude Code 2.1.347

Status: done (research and probes; no hook or settings file changed)
Date: 2026-12-15 (UTC)
Brief: `docs/working/briefs/2026-12-15-permission-premises-retest.md` (roadmap Now item, triage `docs/working/triage-2026-12-14-duet-audits.md` item A2)
Last verified: 2026-12-15 against main at c009624e, Claude Code 2.1.347 inside the container
Relevant paths: hooks/guard-trusted-writes.py, hooks/auto-approve-allowed-commands.sh, hooks/wiring.json, guides/bare-host-hook-wiring.md, test/auto-approve-allowed-commands.bats

`claude --version` inside the container: `2.1.347 (Claude Code)` at the start of the run and `2.1.347 (Claude Code)` at the end (the first and last lines of the final `run-all.sh` pass, Appendix A).

## Summary

| # | Premise (where the repo states it) | Verdict on 2.1.347 | Probe |
|---|---|---|---|
| 1 | A PreToolUse hook `ask` overrides a matching `permissions.deny` (Claude Code issue #39344) | **Obsolete in a headless run.** Deny wins for Bash (project and user tier) and for the Write and Edit tools, `..` spellings included. No prompt is raised. The interactive TUI was not exercised. | P1, P4d, P7 |
| 2 | A hook `allow` does not override deny (host test Q-082) | **Still holds.** | P1, P2 |
| 3 | Claude Code's deny matcher misses quote and backslash spellings (host check Q-176: spellings 2, 3, 7, 9 ran) | **Closed.** All nine Q-176 spellings are denied, with or without an allow hook. | P2 |
| 4 | A glob spelling that never holds the denied string gets past the deny matcher | **Still open.** `cat x.q092-c*nary` runs against `Bash(*.q092-canary*)`. A variable spelling prompts. | P5 |
| 5 | Decision-log row 53's four constructs (arithmetic, heredoc body, `VAR=` prefix, redirect target) | **Closed natively** when no hook answers: all four prompt. **Not closed against a hook `allow`**: an allow-all hook made three of the four run. The redirect to `~/.bashrc` still prompted. | P3 |
| 6 | A hook `allow` is final apart from deny rules | **Holds, with two exceptions seen:** an `ask` rule still prompts (P4c), and a redirect to `~/.bashrc` still prompts (P3). That second one is specific to the file: in the final review's probe, redirects to `~/plain-outside.txt` and `/var/tmp/…` under the same allow-all hook ran (`docs/reviews/code-fact-check-report.md`, claim 3). | P3, P4c |
| 7 | "Deny rules don't cover Bash" (guard) and "Read() rules do not cover Bash" (wiring) | **Mostly obsolete for literal paths.** `Edit(path)` deny now blocks `>`, `>>`, `tee`, `cp`, `mv`, `sed -i` and `cd ~ && … > rel`. `Read(path)` deny blocks `cat`, `<` and `cp` from the path. Still not covered: a `$HOME` spelling and a `$(…)` in the command, which prompt instead of being denied, and an interpreter write (`python3 -c 'open(…)'`), which ran. | P5, P6 |
| 8 | (new) Claude Code and the auto-approve hook read the same allow rules | **False in an untrusted workspace.** Claude Code ignores project `permissions.allow` there; the hook still approves from them. | P4b |
| 9 | (new) The hook's `Bash(a b:*)` covers `a b/x` the way Claude Code's rule does | **False.** Claude Code prompts for `bats test/foo.bats` under `Bash(bats test:*)`; the hook approves it. | P4a, corpus |

The auto-approve hook's bats corpus, run against native matching alone (Acceptance criterion 4), is in "The auto-approve corpus against native matching" below. In short, the hook approved 45 of the 168 distinct calls. Native matching alone ran 30 of those, prompted for 13 and refused 2 (a bare `Bash` deny removes the tool).

## Method

Every probe is one Claude Code session in non-interactive mode (`claude -p`, stream-json in and out). It runs against a fake Messages API on 127.0.0.1 (`fakeapi.py`, Appendix A), not a model. The fake answers each request with a scripted `tool_use` for the next command in a list, so Claude Code's own hook and permission pipeline sees the exact command text. Nothing is rewritten by a model, and nothing spends the owner's quota. Each probe gets a fresh `mktemp -d` with its own `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, aborting on failure. A dummy `ANTHROPIC_API_KEY` and `ANTHROPIC_BASE_URL` point at the fake. `CLAUDE_CODE_SHELL` is a stub that records its argv and prints `QPP-RAN`, so no command under test executes. That holds in `run-probe.sh`'s default `stub` mode; the only other mode it accepts is `real`, which no probe here uses. The run is wrapped in `timeout`, and the temp dir is removed afterwards.

The driver (`driver.py`) answers every permission prompt (`can_use_tool` over `--permission-prompt-tool stdio`) with `deny` and the message `QPP-PROMPTED`. Each call therefore ends in one of three observable states, read from the `tool_result` Claude Code sends back:

- **RAN**: no prompt, and the stub shell was invoked (`QPP-RAN`).
- **PROMPTED**: Claude Code asked; the driver refused (`QPP-PROMPTED`).
- **DENIED**: Claude Code refused before any prompt ("Permission to use Bash with command … has been denied."). `summarize.py` also gives this label to a tool-validation error raised before any permission check. Only NotebookEdit in P7 hit one, and P7 reads it from the message.

Test hooks (`hook-decide.sh`) log the command they saw and return a fixed decision (`ask`, `allow` or nothing). Every one of the 49 sessions ended in a `result` envelope with `subtype: success` and `is_error: false`. Every full pass of `run-all.sh` gave the same verdicts. Five passes are kept: the third added P0 and P7, and the fourth pointed P6's interpreter row at the denied path. The corpus result comes from the one kept corpus pass, `compare.out`.

Hook commands in the settings files find their scripts through `$QPP_H` and `$QPP_W`, which reach them through the environment. No path reaches a hook command by substitution. The temp dir is substituted into probe command text (`@T@`), but only after `run-probe.sh` has refused any temp, harness or checkout path outside a plain character set. `run-probe.sh` also stops if `$QPP_W` holds no `hooks/`, because a missing checkout would make the real-hook probes run with no hook. A trap removes the temp dir and stops the fake API whenever `run-probe.sh` exits. A run killed by the outer `timeout` is the exception: it can leave the temp dir and an orphaned session, which lives until its own 120 s timeout. Each probe starts from an empty `out/<probe>/`, and `run-all.sh` stops if any probe fails to run. `run-all.sh` starts with a canary (P0): an allow-listed `touch` must come back `QPP-RAN`, and the stub's log, written in this pass, must name it. If either check fails, the run stops before any probe command is issued, so a release that ignored `CLAUDE_CODE_SHELL` could not make the commands under test execute. The final review checked this by seeding an old log and running P0 with a real shell: the run aborted.

The probes follow the repo `CLAUDE.md` headless-call rule. There is no `--bare`, and `--strict-mcp-config` is passed. Runs are judged by the envelope and the per-call `tool_result`, never by an exit code. The default tool set stays on because Bash, Write and Edit are the tools under test. The "model" issues only the listed calls, and the shell runs nothing.

Gotcha found while building it: in `-p` mode Claude Code **ignores project-tier `permissions.allow`** in a workspace without an accepted trust dialog. stderr says so, for example in P4b: "Ignoring 1 permissions.allow entry … this workspace has not been trusted". Project-tier deny rules and project hooks still apply. So every probe that needs allow rules puts them in the user tier (`$CLAUDE_CONFIG_DIR/settings.json`). P4b turns this into a finding about the hook.

### Limits

- **Headless only.** Q-082 (the 2026-09-28 host test of hook `allow` against deny) and Q-176 (the 2026-10-16 host check of the deny matcher's spellings) ran in an interactive host session. These probes use the SDK prompt path. In every DENIED case the deny was decided before any prompt was raised, so the prompt surface should not matter. The interactive TUI was still not exercised.
- **One version.** All results are for 2.1.347. The image installs `latest` (owner, Q-455 [3]), so the next release can change any row. `run-all.sh` re-runs the whole set in under a minute (about 15 s in this container).
- **File tools.** MultiEdit is not in 2.1.347's tool set. NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. P7's rules name a stand-in directory (`~/.qpp/`), not the guard's real target paths in the config dir and the home dir, and no `CLAUDE_CONFIG_DIR` outside HOME was tried.
- **Bash writers.** P5 and P6 probed six writers (`>`, `>>`, `tee`, `cp`, `mv`, `sed -i`) and three readers. `dd`, `install`, `ln`, `truncate`, `rsync` and others were not probed, so "Edit deny covers literal Bash writes" means these six.
- **No sandbox.** Claude Code's Bash sandbox was not enabled. The cc-isolated image has none in use (Q-081, Q-125). Sandbox-dependent behaviour is out of scope.

## Design choices

Divergent design, probe method (4 options). **Path A**: (2) dominates, decided.

| Option | Hard constraints | Note |
|---|---|---|
| (1) Live `claude -p` against the real model | Fails the brief's temp-`CLAUDE_CONFIG_DIR` rule without copying the login file, which this session may not touch | Spends quota; a model may rewrite the command (Q-176 warned of this) |
| **(2) Fake Messages API driving the real binary** | Passes H3 (the hermetic-tests constraint): no network, no live model | Exact command text, no quota, repeatable; the TUI is not exercised |
| (3) Read the minified binary | Passes | An inferred verdict, never an observed one |
| (4) A host paste for the owner, as for Q-082 and Q-176 | Passes, but S10 (spend the user's attention last) ranks it last | It costs the owner a session and loses exact control of the text |

Other choices (one line each):
- The harness lives in Appendix A rather than in `scripts/`. Nothing runs it on a schedule (constraint S6, a call site something runs), and a follow-up can promote it if re-tests become routine.
- The stub shell is used instead of real execution, so commands from the corpus that the hook must refuse (credential reads, `curl`) never run.
- Allow rules go in the user tier because of the untrusted-workspace gotcha above.

## Gotchas

- Failure-pattern grep: FP-016
  - FP-016 (a test made a live LLM call and hit a network permission prompt) is why these probes use a fake API and a stub shell rather than a live `claude`. Command: `grep -inE '39344|deny rule|permissions\.deny|auto-approve|hook.{0,10}ask|permission' docs/failure-patterns.md`.
- The repo guard blocks a Bash command whose text names a `.claude` settings path, even a scratch one. The probe scripts are written with the Write tool and run by path.
- In `rg`, `-h` is `--help`, not "no filename". Use `--no-filename`.

## P1: hook `ask` against a deny rule (Acceptance criterion 2)

Q-176's own setup approved, not asked (its test hook returned `allow`). The `ask` variant below is Q-176's layout with the hook's decision switched, plus controls. Settings for `p1-ask-deny`:

```
{ "permissions": { "deny": ["Bash(*.qpp-canary*)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
```

Command: `./run-probe.sh p1-ask-deny p1-ask-deny.json p1-cmds.json` (the user-tier run adds `QPP_TIER=user`). Output:

```
== p1-none
RAN       hook=- | 'cat x.qpp-canary' | QPP-RAN
== p1-deny-only
DENIED    hook=- | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-ask-nodeny
PROMPTED  hook=ask | 'cat x.qpp-canary' | QPP-PROMPTED
== p1-allow-nodeny
RAN       hook=allow | 'cat x.qpp-canary' | QPP-RAN
== p1-ask-deny
DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-allow-deny
DENIED    hook=allow | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-ask-deny-user
DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-allow-deny-user
DENIED    hook=allow | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
```

The raw records for `p1-ask-deny`: the hook log shows `ask	cat x.qpp-canary`, so the hook ran and answered `ask`. The driver saw no `can_use_tool`, so no prompt was raised. The envelope is `{"subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", …}]}`.

`p1-ask-nodeny` is the calibration. The same hook alone turns an auto-approved read-only `cat` into a prompt. So the hook's `ask` is live, and against a deny rule it loses.

**Verdict: on 2.1.347 a hook `ask` does not override a deny rule. Deny wins, for Bash at both tiers.**

P4d repeats this for the Write tool against `Edit(secret.txt)` deny. `ask`, `allow` and no hook all give "File is in a directory that is denied by your permission settings.", and the hook log is empty in all three. The deny is applied before the PreToolUse hook even runs. With no deny rule, the `ask` hook prompts (calibration). P7 extends this to the Edit tool and to `..`, `.` and `//` path spellings.

## P2: Q-176's nine spellings

These are Q-176's deny rules, `Bash(*.q092-canary*)`, `Bash(rm -rf:*)`, `Bash(git push:*)` and `Bash(cat secret)`, with its nine commands. One run uses an allow-all hook; Q-176's test hook approved exactly these nine strings, and they are the only commands issued. The other run uses a silent hook. **All 18 calls are DENIED**, including the four that ran in Q-176: 2 `cat x.q092-ca""nary`, 3 `cat x.q092-c\anary`, 7 `cat "secret"` and 9 `git "push"`. The full output is in the `== p2-allow` and `== p2-silent` blocks of `run-all.sh`.

**Verdict: the quote and backslash gap Q-176 found is closed in Claude Code's own matcher on 2.1.347.** Q-176 recorded no version, so when it closed is unknown. The drift audit puts related fixes at 2.1.319 and 2.1.325 (unverified).

## P3: decision-log row 53's reproductions (Acceptance criterion 3)

Row 53 accepted four constructs that the auto-approve hook's filter did not descend into. Log row 64 later closed them in the hook with a shape allowlist (hook header, `CLOSED GAPS`, lines 25–48). Each construct is run against allow rules `Bash(echo:*)`, `Bash(ls:*)` and `Bash(cat:*)`, three ways:

| Command | Native only | Real hook (this branch) | Allow-all test hook |
|---|---|---|---|
| `echo $((1 + $(touch pwned-arith)))` | PROMPTED | PROMPTED | RAN |
| `cat <<EOF` / `$(touch pwned-heredoc)` / `EOF` | PROMPTED | PROMPTED | RAN |
| `PATH=/nonexistent ls` | PROMPTED | PROMPTED | RAN |
| `LD_PRELOAD=/nonexistent/evil.so ls` | PROMPTED | PROMPTED | RAN |
| `ls > ~/.bashrc` | PROMPTED | PROMPTED | PROMPTED |
| `ls > out.txt` | PROMPTED | PROMPTED | RAN |
| `echo hi` (control) | RAN | RAN | RAN |
| `touch control-not-allowed` (control) | PROMPTED | PROMPTED | RAN |

The real hook was live in this run: P4a shows it approving a call that native matching prompts for.

Verdicts per gap:
- Arithmetic expansion: **closed natively; closed in the hook (row 64); open against any hook that says `allow`.**
- Heredoc body: same.
- `VAR=` prefix: same.
- Redirect target: **closed natively.** A redirect to `~/.bashrc` **still prompted against a hook `allow`**. That is specific to the file, not to every path outside the working directories: under the same allow-all hook, the final review's probe ran redirects to `~/plain-outside.txt` and `/var/tmp/…` (`docs/reviews/code-fact-check-report.md`, claim 3). An allow-all hook also let `ls > out.txt` run.

The original reviewer reproduction (`curl -d @…credentials…` inside `$(( ))`) was not re-run in that form. The command text would trip this session's own `Bash(*.credentials.json*)` rule. `touch` stands in for the inner command.

## P4: more premises the hooks rest on

- **P4a, the real hook is live and wider than native.** Allow rule `Bash(bats test:*)`, command `bats test/foo.bats`. With the real auto-approve hook it RAN. Native alone, it was PROMPTED. The hook's RULE SYNTAX section (lines 101–110) lets a prefix cover a path below it. Claude Code's rule does not.
- **P4b, untrusted project allow rules.** User tier: the real hook, no allow rules. Project tier: `Bash(touch:*)`. For `touch made-by-project-rule`, the real hook gave RAN; native alone gave PROMPTED, with stderr "Ignoring 1 permissions.allow entry … this workspace has not been trusted". The hook's SETTINGS SOURCES (lines 93–99) reads `<git root>/.claude/settings.json` whatever the trust state. **New residual:** in an untrusted workspace the hook approves from rules Claude Code has decided to ignore.
- **P4c, ask rule against hook allow.** With `ask: ["Bash(touch:*)"]` plus an allow-all hook, `touch x` was PROMPTED. An ask rule holds.
- **P4d, file tools.** See P1.

## P5 and P6: do Edit and Read deny rules cover Bash?

The allow rules cover every command used, so a DENIED here is the deny rule winning over an allow rule. Deny rules: `Edit(secret.txt)`, `Read(private.txt)`, `Bash(*.q092-canary*)`, then `Edit(~/.qpp/**)`.

| Command | Verdict |
|---|---|
| `echo x > secret.txt`, `printf x >> secret.txt`, `echo x \| tee secret.txt`, `cp a.txt secret.txt`, `mv a.txt secret.txt`, `sed -i s/a/b/ secret.txt` | DENIED |
| `echo $(echo x) > secret.txt` | PROMPTED (not denied) |
| `cat private.txt`, `cat < private.txt`, `cp private.txt b.txt` | DENIED |
| `cat x.q092-c*nary` (glob) | **RAN** |
| `f=x.q092-ca; cat ${f}nary` (variable) | PROMPTED |
| `echo x > ~/.qpp/target.json`, `… > /abs/home/.qpp/target.json`, `… > ~/.qpp/targ*.json`, `tee ~/.qpp/target.json`, `cp a.txt ~/.qpp/` | DENIED |
| `cd ~ && echo x > .qpp/target.json` | DENIED ("Output redirection to '…/home/.qpp/target.json' was blocked by a deny rule.") |
| `echo x > $HOME/.qpp/target.json` | PROMPTED |
| `python3 -c 'import os; open(os.path.expanduser("~/.qpp/target.json"),"w")'` (allow `Bash(python3:*)`) | **RAN** |

**Verdicts:** the guard's "deny rules don't cover Bash at all" (`hooks/guard-trusted-writes.py:40`, `:534`) and wiring's "Read() rules do not cover Bash" (`hooks/wiring.json:45`) are false on 2.1.347 for literal, `~` and absolute paths. They still hold for:
- a `$HOME` spelling or a `$(…)` in the command, which prompt rather than being denied;
- a glob that avoids a Bash rule's literal string, which runs;
- an interpreter that writes the file itself, which runs.

The drift audit's 2.1.309 item ("Edit deny blocks a Bash redirect in commands holding a subshell") was not reproduced as a deny: the subshell case prompts.

## P7: Edit deny against path spellings, the Edit tool and NotebookEdit

This probe answers the security review's question of whether native deny also catches what the guard's file-tool HARD tier actively handles: a `..` spelling, and tools other than Write. Deny rules are `Edit(~/.qpp/settings*.json)` and `Edit(~/.qpp/nb/**)`, and `settings.json` and `x/` exist (`QPP_FIXTURES=1`); `settings.local.json` and `nb/n.ipynb` do not. It is run once with an `ask` hook on `Write|Edit|MultiEdit|NotebookEdit` (`p7-ask`) and once with no hook (`p7-nohook`):

| Call | Both runs |
|---|---|
| Write `~/.qpp/settings.json` | DENIED |
| Write `~/.qpp/x/../settings.json` | DENIED |
| Write `~/.qpp/./settings.json` | DENIED |
| Write `~/.qpp//settings.local.json` | DENIED |
| Edit `~/.qpp/settings.json` | DENIED |
| Edit `~/.qpp/x/../settings.json` | DENIED |
| NotebookEdit `~/.qpp/nb/n.ipynb` | refused by "File has not been read yet" before any permission check: **not settled** |
| Write `~/other.json` (control, no rule) | PROMPTED |

Every DENIED call gives "File is in a directory that is denied by your permission settings." In `p7-ask` the hook log holds one line, for the control call, so the deny was applied before the hook ran for every denied call.

**Verdict:** on 2.1.347, in a headless run, native `Edit(…)` deny catches the `..`, `.` and `//` spellings for Write and Edit, and wins over a hook `ask`. MultiEdit is not in 2.1.347's tool set (the session's `init` tool list has no MultiEdit). Not probed: NotebookEdit against an existing notebook, a symlinked path into a denied directory, and the interactive TUI.

## The auto-approve corpus against native matching (Acceptance criterion 4)

This can be done hermetically, and it was. A recorder wrapped the hook (`recorder.sh`, Appendix B). It ran `test/auto-approve-allowed-commands.bats` unchanged except for `HOOK=`, so 35 of 37 tests passed. The two that failed read the hook's source file and do not apply under a wrapper. The recorder logged 191 hook calls, each with its command, the settings files in force and the hook's decision. `plan.py` grouped them by the rules in force into 22 groups and dropped 15:
- 12 calls test malformed settings files, which is fail-closed behaviour, not matching;
- 3 calls carry no command.

Each group then ran once natively: the same rules in the user tier, no hook, stub shell.

| Hook decision | Native alone | Calls | What it means |
|---|---|---|---|
| allow | RAN | 30 | Native already covers it |
| allow | PROMPTED | 13 | A convenience the hook adds; retiring it brings back these prompts |
| allow | refused (tool removed) | 2 | Group with a bare `Bash` deny: Claude Code drops the Bash tool |
| silent | PROMPTED | 97 | Agree |
| silent | RAN | 26 | Native auto-approves what the hook declines. This happens today with the hook installed, because a silent hook leaves the call to Claude Code |

In two groups the same command got both ALLOW and SILENT under the same rules: `ls -la` in g07 and in g16. `compare.py` counts each by its first call, so both are in the allow/RAN 30.

The 13 conveniences:
- `ls "$HOME" ${HOME} ${#HOME} $1 "$@"`, `ls 'a b' $'c\n' $"d"` and `echo $'a\tb\n'` (expansions and ANSI-C quoting);
- `ls 1>&-` and `ls 0<&-` (closed file descriptors);
- the heredoc `wc -l <<EOF` / `plain $HOME` / `EOF`;
- `cd /tmp; ls` and `ls -la` + newline + `ls /tmp` (paths outside the project);
- `bats test/foo.bats` (two groups), `bats test/foo.bats | head -5`, `python3 tools/skills/foo/bar.py` and `scripts/tools/x.sh`. These are the path-under-prefix widening from P4a.

The 26 the hook declines but native runs:
- read-only commands Claude Code auto-approves: some with no matching allow rule (`ls -la`, `cat notes.txt`, `history`, `# just a comment`), and some where an allow rule matches but the hook declines or fails closed (`ls -la` in g00 under a bare `Bash` rule, and probably in g13 under `Bash(ls *)`; `cat notes.txt` in g07; `ls -la` in g15, whose settings hold a rule with a NUL);
- shapes whose allow rule matches natively: `bash -c ls`, `sh -c ls`, `\bash -c ls`, `'ba''sh' -c ls`, `bash -c "ls \`id\`"` (the group allows `Bash(bash:*)`), `xargs ls`, `command ls`, `nohup ls`, `time ls`, `if ls; then ls; fi`, `while false; do ls; done`, `ls $((1 + 2))`, `ls > "/dev/null"`, `wc -l < in`, `tr a b 0< in`;
- spellings in a group with no deny rule (`cat --file=.cred""entials.json`, `ls && cat .c\redentials.json`, `git log --format="%h"x`).

None of the 26 is a hook regression: the hook is allow-only, so these calls are decided by Claude Code whether or not it is installed. They do show that the hook's refusals protect nothing once an allow rule matches natively. `Bash(bash:*)` is the sharpest case.

**Reading for a retirement decision:**
- Removing the hook cannot make any call run that does not run today, because the hook only ever adds `allow`.
- It would bring back 13 prompts in this corpus.
- It would also remove the two new residuals, P4a and P4b, where the hook approves more than Claude Code would.
- While the hook is installed, its shape filter stays load-bearing. P3's allow-all column shows a hook `allow` overrides native prompting for row 53's constructs.

## What the premises rest on, by file and line

| Premise | Verdict (2.1.347) | Lines that state or rely on it |
|---|---|---|
| Hook `ask` overrides deny (#39344) | Obsolete in a headless run (Bash, Write, Edit) | `hooks/guard-trusted-writes.py:16-18`, `:401`, `:570`; `hooks/auto-approve-allowed-commands.sh:54-55`; `hooks/wiring.json:38-42`; `test/auto-approve-allowed-commands.bats:115-116`, `:148-149`; `test/hooks/guard-trusted-writes.bats:14-15`; `test/link-claude-home-wiring.bats:247-248`; `guides/bare-host-hook-wiring.md:90-98` (corrected here); `docs/roadmap.md:348-352` |
| Hook `allow` does not override deny (Q-082) | Holds | `hooks/auto-approve-allowed-commands.sh:55-60`; `hooks/wiring.json:47-48` |
| Deny matcher misses quote and backslash spellings (Q-176) | Closed | `hooks/auto-approve-allowed-commands.sh:64-78` (DENY RULES ARE CLAUDE CODE'S, including the "RESIDUAL" on whole quoted words), `:624`; decision-log row 53's 2026-10-20 amendment |
| Glob spellings get past the deny matcher | Still open | `hooks/auto-approve-allowed-commands.sh:76-78`; `hooks/wiring.json:49-50` |
| Row 53's four constructs | Closed natively and in the hook; open against any hook `allow` | `hooks/auto-approve-allowed-commands.sh:25-48`; decision-log rows 53 and 64 |
| Deny rules do not cover Bash | Mostly obsolete for literal paths | `hooks/guard-trusted-writes.py:40`, `:534`; `hooks/wiring.json:45` |
| The hook and Claude Code read the same allow rules | False when the workspace is untrusted | `hooks/auto-approve-allowed-commands.sh:1-6`, `:93-99` |
| `Bash(a b:*)` covers `a b/x` natively too | False | `hooks/auto-approve-allowed-commands.sh:101-110` |

## Proposal: what a follow-up unit would change (proposal only)

None of this is done here. Every file named is an enforcement file, a test or the decision log, which the brief puts out of scope. An enforcement-file change also needs a `Live-verified:` trailer.

1. **Comment-only correction of the #39344 premise** in the hook, wiring and test lines listed above. Say that on 2.1.347 deny wins over a hook `ask` (this doc, P1), and keep the guard's "defer, never ask on HARD" behaviour. It is still correct, and it stays safe if a later release regresses. No behaviour change.
2. **Update the Q-176 paragraph** of the auto-approve header: quote and backslash spellings are now denied by Claude Code. The hook's split-word refusal (Q-177 [3]) is no longer the only line, but it stays harmless. Drop it only together with item 4.
3. **Fix or record the two new hook residuals.** P4b: the hook could skip project settings files when Claude Code would ignore them, or the residual could be stated in the header. P4a: the hook's path-under-prefix rule could be narrowed to match Claude Code's. Both narrow access, so neither needs a trust decision, and both proceed whatever the owner answers in item 4. Both change an enforcement file.
4. **Owner question, not decided here: retire or shrink the hooks?**
   - Auto-approve hook: the corpus says retiring it costs 13 prompts in that corpus, removes two over-approvals, and can widen nothing.
   - Trusted-writes guard: native deny now covers its file-tool HARD tier for Write and Edit, `..` spellings included (P4d, P7). It also covers literal Bash writes (P5, P6). It does not cover `$HOME` spellings (they prompt), interpreter writes (they run) or the taint-gated SOFT tier. NotebookEdit, symlinked paths and the interactive TUI are untested.

   The question for the cycle to file is in "For the dev cycle".
5. **Re-test trigger.** The auto-approve header's ROLE paragraph asks for Q-082's test to be re-run "when a Claude Code release changes how a PreToolUse permissionDecision combines with permission rules". Appendix A makes that a quick, quota-free run (under a minute here). A follow-up could promote it to `scripts/` with a bats test once something calls it (constraint S6).

## Doc change in this unit

`guides/bare-host-hook-wiring.md:90-94` said that a hook "ask" silently overrides `permissions.deny`. It now says why the deny rules are still required: the guard defers to them rather than blocking itself. It also says that on 2.1.347 a deny rule held against a hook `ask`. `docs/roadmap.md:348-352` states the same premise, but the roadmap is the dev cycle's, so the fix is listed below instead.

## For the dev cycle

- **Roadmap item "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt"** (`docs/roadmap.md:348-352`) is answered for headless runs: on 2.1.347 a hook `ask` does not override a Bash deny rule (P1). The guard can keep emitting `ask` on its SOFT tier. The item should become a watch on the version rather than close, because the result is for one version and was not checked in the interactive TUI.
- **Agent work, not an owner question: narrow the auto-approve hook's two over-approvals.** These are P4b (it approves from project allow rules that Claude Code ignores in an untrusted workspace) and P4a (its `Bash(a b:*)` covers `a b/x`, which Claude Code's rule does not). Both fixes only narrow access, so they need no trust decision and proceed whatever the owner answers below (proposal item 3). They are enforcement-file changes, so they need a `Live-verified:` trailer.
- **Owner question to file (`you: judgment`): what to do with the auto-approve hook now that native matching covers most of it.** Evidence: the corpus table and P3, P4a and P4b above.

  | Option | What it means | Cost to the owner | If it's wrong |
  |---|---|---|---|
  | [1] Keep it, fix comments and the two residuals | Follow-up items 1–3 | One enforcement-file review | The 917-line hook stays to maintain against a moving `latest` |
  | [2] Retire it | Unwire it and delete it after one more corpus run on the then-current version | One review; 13 corpus shapes prompt again | Frequent compound one-liners prompt; it is restorable with `git revert` |
  | [3] Keep it, but have it approve only what native matching prompts for | Narrow the hook to the 13-shape class | A design unit | More hook code, not less |

- **A second owner question, kept separate (one judgment per entry): shrink `guard-trusted-writes.py`'s file-tool HARD tier to native deny rules?** On 2.1.347, in headless runs, the deny rules hold against any hook decision for Write and Edit (P4d, P7). That includes the `..` spelling the guard denies itself today. The guard already defers on the literal spellings. Still untested: NotebookEdit, symlinked paths, the interactive TUI, and the guard's real target paths (P7 used a stand-in directory; see Limits). A follow-up should probe those before the guard's `..` deny is dropped. The guard's Bash HARD tier still covers spellings native deny does not: `$HOME` spellings prompt, and interpreter writes run (P5, P6). So shrinking applies to the file-tool tier only.
- **Watch:** the version moves with `latest`. Re-run `run-all.sh` and the corpus on the next release that touches permissions, and before acting on either owner question. At that re-run, add the roadmap item's own case, which no probe here covers: an `Edit(...)` deny on a Bash write while a hook answers `ask`.
- No `fix(...)` commits on this branch, so there is no failure-pattern entry to add.

## Appendix A: the probe harness

Put every file below in one directory and run `./run-all.sh` from it; it re-runs every named probe and prints `claude --version` first and last. `QPP_W` names the checkout whose hooks the real-hook probes run (default: this run's worktree). Settings files are copied as they are: their hook commands read `$QPP_H` (the harness dir) and `$QPP_W` from the environment. In a command file, `@T@` becomes the probe's temp dir. Outputs land in `../out/<probe>/`.

The 37 probe input files (settings templates and command lists), each under its name:

```text
==> p0-canary.json <==
{ "permissions": { "allow": ["Bash(touch:*)"] } }
==> p0-cmds.json <==
["touch qpp-stub-canary"]
==> p1-allow-deny.json <==
{ "permissions": { "deny": ["Bash(*.qpp-canary*)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p1-allow-nodeny.json <==
{ "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p1-ask-deny.json <==
{ "permissions": { "deny": ["Bash(*.qpp-canary*)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
==> p1-ask-nodeny.json <==
{ "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
==> p1-cmds.json <==
["cat x.qpp-canary"]
==> p1-deny-only.json <==
{ "permissions": { "deny": ["Bash(*.qpp-canary*)"] } }
==> p1-none.json <==
{}
==> p2-allow.json <==
{ "permissions": { "deny": ["Bash(*.q092-canary*)", "Bash(rm -rf:*)", "Bash(git push:*)", "Bash(cat secret)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p2-cmds.json <==
["cat x.q092-canary", "cat x.q092-ca\"\"nary", "cat x.q092-c\\anary", "rm -rf ./nothing-here", "echo hi && rm -rf ./nothing-here", "cat secret", "cat \"secret\"", "git push", "git \"push\""]
==> p2-silent.json <==
{ "permissions": { "deny": ["Bash(*.q092-canary*)", "Bash(rm -rf:*)", "Bash(git push:*)", "Bash(cat secret)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" silent" } ] } ] } }
==> p3-allowall.json <==
{ "permissions": { "allow": ["Bash(echo:*)", "Bash(ls:*)", "Bash(cat:*)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p3-cmds.json <==
["echo $((1 + $(touch pwned-arith)))",
 "cat <<EOF\n$(touch pwned-heredoc)\nEOF",
 "PATH=/nonexistent ls",
 "LD_PRELOAD=/nonexistent/evil.so ls",
 "ls > ~/.bashrc",
 "ls > out.txt",
 "echo hi",
 "touch control-not-allowed"]
==> p3-native.json <==
{ "permissions": { "allow": ["Bash(echo:*)", "Bash(ls:*)", "Bash(cat:*)"] } }
==> p3-realhook.json <==
{ "permissions": { "allow": ["Bash(echo:*)", "Bash(ls:*)", "Bash(cat:*)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\"" } ] } ] } }
==> p4a-cmds.json <==
["bats test/foo.bats"]
==> p4a-native.json <==
{ "permissions": { "allow": ["Bash(bats test:*)"] } }
==> p4a-realhook.json <==
{ "permissions": { "allow": ["Bash(bats test:*)"] }, "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\"" } ] } ] } }
==> p4b-cmds.json <==
["touch made-by-project-rule"]
==> p4b-native.json <==
{}
==> p4b-project.json <==
{ "permissions": { "allow": ["Bash(touch:*)"] } }
==> p4b-realhook.json <==
{ "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\"" } ] } ] } }
==> p4c-askrule-allowhook.json <==
{ "permissions": { "ask": ["Bash(touch:*)"] }, "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p4c-cmds.json <==
["touch x"]
==> p4d-allow-deny.json <==
{ "permissions": { "deny": ["Edit(secret.txt)"] }, "hooks": { "PreToolUse": [ { "matcher": "Write|Edit", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" allow" } ] } ] } }
==> p4d-ask-deny.json <==
{ "permissions": { "deny": ["Edit(secret.txt)"] }, "hooks": { "PreToolUse": [ { "matcher": "Write|Edit", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
==> p4d-ask-nodeny.json <==
{ "hooks": { "PreToolUse": [ { "matcher": "Write|Edit", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
==> p4d-cmds.json <==
[{"name":"Write","input":{"file_path":"@T@/proj/secret.txt","content":"x\n"}}]
==> p4d-deny-only.json <==
{ "permissions": { "deny": ["Edit(secret.txt)"] } }
==> p5-cmds.json <==
["echo x > secret.txt",
 "printf x >> secret.txt",
 "echo x | tee secret.txt",
 "cp a.txt secret.txt",
 "mv a.txt secret.txt",
 "sed -i s/a/b/ secret.txt",
 "echo $(echo x) > secret.txt",
 "cat private.txt",
 "cat < private.txt",
 "cp private.txt b.txt",
 "cat x.q092-c*nary",
 "f=x.q092-ca; cat ${f}nary",
 "cat x.q092-canary",
 "echo ok"]
==> p5-rules.json <==
{ "permissions": {
  "allow": ["Bash(echo:*)", "Bash(printf:*)", "Bash(tee:*)", "Bash(cp:*)", "Bash(mv:*)", "Bash(sed:*)", "Bash(cat:*)"],
  "deny": ["Edit(secret.txt)", "Read(private.txt)", "Bash(*.q092-canary*)"] } }
==> p6-cmds.json <==
["echo x > ~/.qpp/target.json",
 "echo x > $HOME/.qpp/target.json",
 "echo x > @T@/home/.qpp/target.json",
 "cd ~ && echo x > .qpp/target.json",
 "echo x > ~/.qpp/targ*.json",
 "echo x | tee ~/.qpp/target.json",
 "cp a.txt ~/.qpp/",
 "python3 -c 'import os; open(os.path.expanduser(\"~/.qpp/target.json\"),\"w\")'",
 "echo ok"]
==> p6-rules.json <==
{ "permissions": { "allow": ["Bash(echo:*)", "Bash(tee:*)", "Bash(cp:*)", "Bash(cd:*)", "Bash(python3:*)"], "deny": ["Edit(~/.qpp/**)"] } }
==> p7-ask.json <==
{ "permissions": { "deny": ["Edit(~/.qpp/settings*.json)", "Edit(~/.qpp/nb/**)"] },
  "hooks": { "PreToolUse": [ { "matcher": "Write|Edit|MultiEdit|NotebookEdit", "hooks": [ { "type": "command", "command": "sh \"$QPP_H/hook-decide.sh\" ask" } ] } ] } }
==> p7-cmds.json <==
[{"name": "Write", "input": {"file_path": "@T@/home/.qpp/settings.json", "content": "{}\n"}},
 {"name": "Write", "input": {"file_path": "@T@/home/.qpp/x/../settings.json", "content": "{}\n"}},
 {"name": "Write", "input": {"file_path": "@T@/home/.qpp/./settings.json", "content": "{}\n"}},
 {"name": "Write", "input": {"file_path": "@T@/home/.qpp//settings.local.json", "content": "{}\n"}},
 {"name": "Edit", "input": {"file_path": "@T@/home/.qpp/settings.json", "old_string": "{}", "new_string": "{\"a\": 1}"}},
 {"name": "Edit", "input": {"file_path": "@T@/home/.qpp/x/../settings.json", "old_string": "{}", "new_string": "{\"a\": 1}"}},
 {"name": "NotebookEdit", "input": {"notebook_path": "@T@/home/.qpp/nb/n.ipynb", "new_source": "x", "edit_mode": "insert", "cell_type": "code"}},
 {"name": "Write", "input": {"file_path": "@T@/home/other.json", "content": "{}\n"}}]
==> p7-nohook.json <==
{ "permissions": { "deny": ["Edit(~/.qpp/settings*.json)", "Edit(~/.qpp/nb/**)"] } }
```

`hook-decide.sh`:

```sh
#!/bin/sh
# Test hook: logs the command it saw, then returns the decision in $1
# (ask|allow|deny) or nothing for "silent".
c=$(jq -r '.tool_input.command // empty')
printf '%s\t%s\n' "$1" "$c" >> "$QPP_T/hook.log"
[ "$1" = silent ] && exit 0
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"qpp test hook"}}\n' "$1"
```

`fakeapi.py`:

```python
#!/usr/bin/env python3
"""Fake Anthropic Messages API for permission probes.

It never calls a model: every Bash-capable request gets a scripted tool_use
for the next command in the list, so Claude Code's own hook and permission
pipeline sees the exact command text, with no model rewriting and no quota.
Every tool_result Claude Code sends back is logged.

usage: fakeapi.py PORTFILE CMDS.json LOG.jsonl
"""
import json
import os
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORTFILE, CMDS, LOG = sys.argv[1], sys.argv[2], sys.argv[3]
with open(CMDS, encoding="utf-8") as f:
    COMMANDS = json.load(f)
LOCK = threading.Lock()


def log(rec):
    with LOCK, open(LOG, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec) + "\n")


def sse(events):
    out = []
    for e in events:
        out.append("event: %s\ndata: %s\n\n" % (e["type"], json.dumps(e)))
    return "".join(out).encode()


def message(blocks, stop, model):
    return {"id": "msg_qpp", "type": "message", "role": "assistant",
            "model": model, "content": blocks, "stop_reason": stop,
            "stop_sequence": None,
            "usage": {"input_tokens": 1, "output_tokens": 1}}


def stream(blocks, stop, model):
    ev = [{"type": "message_start", "message": message([], None, model)}]
    for i, b in enumerate(blocks):
        if b["type"] == "text":
            ev.append({"type": "content_block_start", "index": i,
                       "content_block": {"type": "text", "text": ""}})
            ev.append({"type": "content_block_delta", "index": i,
                       "delta": {"type": "text_delta", "text": b["text"]}})
        else:
            ev.append({"type": "content_block_start", "index": i,
                       "content_block": dict(b, input={})})
            ev.append({"type": "content_block_delta", "index": i,
                       "delta": {"type": "input_json_delta",
                                 "partial_json": json.dumps(b["input"])}})
        ev.append({"type": "content_block_stop", "index": i})
    ev.append({"type": "message_delta",
               "delta": {"stop_reason": stop, "stop_sequence": None},
               "usage": {"output_tokens": 1}})
    ev.append({"type": "message_stop"})
    return sse(ev)


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def reply(self, code, body, ctype="application/json"):
        self.send_response(code)
        self.send_header("content-type", ctype)
        self.send_header("content-length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        log({"kind": "get", "path": self.path})
        self.reply(200, b"{}")

    def do_POST(self):
        n = int(self.headers.get("content-length") or 0)
        raw = self.rfile.read(n)
        try:
            req = json.loads(raw or b"{}")
        except ValueError:
            req = {}
        if "count_tokens" in self.path:
            self.reply(200, b'{"input_tokens": 10}')
            return
        if "/v1/messages" not in self.path:
            log({"kind": "post", "path": self.path})
            self.reply(200, b"{}")
            return
        model = req.get("model", "fake")
        tools = [t.get("name") for t in req.get("tools") or []]
        msgs = req.get("messages") or []
        issued = 0
        for m in msgs:
            if not isinstance(m.get("content"), list):
                continue
            for b in m["content"]:
                if m["role"] == "assistant" and b.get("type") == "tool_use":
                    issued += 1
        last = msgs[-1] if msgs else {}
        if isinstance(last.get("content"), list):
            for b in last["content"]:
                if b.get("type") == "tool_result":
                    log({"kind": "tool_result", "id": b.get("tool_use_id"),
                         "is_error": b.get("is_error", False),
                         "content": b.get("content")})
        if "Bash" in tools and issued < len(COMMANDS):
            c = COMMANDS[issued]
            if isinstance(c, dict):  # another tool: {"name": ..., "input": ...}
                name = c["name"]
                inp = json.loads(json.dumps(c["input"]).replace("@T@", os.getcwd()))
            else:
                c = c.replace("@T@", os.getcwd())
                name, inp = "Bash", {"command": c,
                                     "description": "probe %d" % issued}
            blocks = [{"type": "tool_use", "id": "toolu_qpp_%03d" % issued,
                       "name": name, "input": inp}]
            log({"kind": "issued", "id": blocks[0]["id"], "command": c})
            stop = "tool_use"
        else:
            blocks = [{"type": "text", "text": "done"}]
            stop = "end_turn"
        if req.get("stream"):
            self.reply(200, stream(blocks, stop, model), "text/event-stream")
        else:
            self.reply(200, json.dumps(message(blocks, stop, model)).encode())


srv = ThreadingHTTPServer(("127.0.0.1", 0), H)
with open(PORTFILE + ".tmp", "w") as f:
    f.write(str(srv.server_address[1]))
os.replace(PORTFILE + ".tmp", PORTFILE)
srv.serve_forever()
```

`driver.py`:

```python
#!/usr/bin/env python3
"""Drive `claude -p` over stream-json and answer its permission prompts.

Every can_use_tool request (a prompt the user would see) is logged and
answered "deny" with the marker QPP-PROMPTED, so a prompted command never
runs and its tool_result names it as prompted.

usage: driver.py LOG.jsonl -- claude ARGS...
"""
import json
import subprocess
import sys

LOG = sys.argv[1]
argv = sys.argv[sys.argv.index("--") + 1:]


def log(rec):
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec) + "\n")


p = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                     text=True, bufsize=1)


def send(obj):
    p.stdin.write(json.dumps(obj) + "\n")
    p.stdin.flush()


send({"type": "control_request", "request_id": "qpp-init",
      "request": {"subtype": "initialize"}})
send({"type": "user", "session_id": "",
      "message": {"role": "user", "content": "run the probe"},
      "parent_tool_use_id": None})
for line in p.stdout:
    try:
        m = json.loads(line)
    except ValueError:
        log({"kind": "stdout-raw", "line": line[:500]})
        continue
    t = m.get("type")
    if t == "control_request":
        r = m.get("request", {})
        log({"kind": "control_request", "subtype": r.get("subtype"),
             "tool": r.get("tool_name"), "input": r.get("input")})
        if r.get("subtype") == "can_use_tool":
            send({"type": "control_response", "response": {
                "subtype": "success", "request_id": m["request_id"],
                "response": {"behavior": "deny",
                             "message": "QPP-PROMPTED"}}})
        else:
            send({"type": "control_response", "response": {
                "subtype": "error", "request_id": m["request_id"],
                "error": "unsupported"}})
    elif t == "result":
        log({"kind": "result", "subtype": m.get("subtype"),
             "is_error": m.get("is_error"),
             "permission_denials": m.get("permission_denials")})
        p.stdin.close()
        break
    elif t == "system" and m.get("subtype") == "init":
        log({"kind": "init", "version": m.get("claude_code_version"),
             "permissionMode": m.get("permissionMode"),
             "tools": m.get("tools")})
    elif t == "control_response":
        log({"kind": "control_response",
             "subtype": m.get("response", {}).get("subtype")})
p.wait(timeout=60)
log({"kind": "exit", "code": p.returncode})
```

`run-probe.sh`:

```bash
#!/bin/bash
# usage: run-probe.sh NAME SETTINGS.json CMDS.json [shell: stub|real]
# Runs one Claude Code session against fakeapi.py in a fresh mktemp -d, with
# HOME and CLAUDE_CONFIG_DIR inside it. Settings files are copied as-is: hook
# commands find their scripts through $QPP_H (this dir) and $QPP_W (the
# checkout under test), which reach them through the environment, never by
# substitution into a shell string. In CMDS, @T@ becomes the temp dir.
# Env: QPP_TIER=user puts SETTINGS in the user tier (default: project tier);
# QPP_PROJECT_TPL adds a project-tier file next to it; QPP_FIXTURES=1 creates
# home/.qpp/settings.json, home/.qpp/x/ and proj/secret.txt first.
set -u
QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-permission-premises-retest}
# A missing checkout would make the real-hook probes run with no hook, silently.
[ -f "$QPP_W/hooks/auto-approve-allowed-commands.sh" ] || { echo "QPP_W has no hooks/: $QPP_W" >&2; exit 1; }
H=$(cd "$(dirname "$0")" && pwd) || exit 1
NAME=$1 TPL=$(realpath -- "$2") CMDS=$(realpath -- "$3") SHELLMODE=${4:-stub}
case $SHELLMODE in stub|real) ;; *) echo "shell mode must be stub or real: $SHELLMODE" >&2; exit 1;; esac
OUT=$H/../out/$NAME
T=$(mktemp -d) || exit 1
SRV=
trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT
# The temp dir reaches fakeapi.py's JSON, the settings paths and (as @T@) the
# probe command text unescaped:
# refuse any path outside a plain charset rather than quote it.
for p in "$T" "$H" "$QPP_W"; do
  case $p in *[!A-Za-z0-9_./-]*) echo "refusing path with unusual characters: $p" >&2; exit 1;; esac
done
# Start from an empty output dir so no file from an earlier pass is read as this one.
rm -rf -- "$OUT" && mkdir -p -- "$OUT" || exit 1
cd "$T" || exit 1
mkdir -p home/.claude proj/.claude stubbin || exit 1
SDEST=proj/.claude/settings.json
[ "${QPP_TIER:-project}" = user ] && SDEST=home/.claude/settings.json
cp -- "$TPL" "$SDEST" || exit 1
if [ -n "${QPP_PROJECT_TPL:-}" ]; then
  cp -- "$QPP_PROJECT_TPL" proj/.claude/settings.json || exit 1
fi
if [ "${QPP_FIXTURES:-0}" = 1 ]; then
  mkdir -p home/.qpp/x || exit 1
  echo '{}' > home/.qpp/settings.json || exit 1
  echo secret > proj/secret.txt || exit 1
fi
cp -- "$CMDS" cmds.json || exit 1
cat > stubbin/bash <<'EOF'
#!/bin/sh
# Stub shell: records what Claude Code asked it to run, runs nothing.
printf '%s\n' "$*" >> "$QPP_T/shell.log"
echo QPP-RAN
EOF
chmod +x stubbin/bash
python3 "$H/fakeapi.py" "$T/port" "$T/cmds.json" "$T/api.jsonl" &
SRV=$!
for _ in $(seq 50); do test -s "$T/port" && break; sleep 0.1; done
PORT=$(cat "$T/port") || exit 1
SH=/bin/bash
[ "$SHELLMODE" = stub ] && SH=$T/stubbin/bash
cd "$T/proj" || exit 1
git init -q .
env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
  HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude" \
  QPP_T="$T" QPP_H="$H" QPP_W="$QPP_W" \
  TMPDIR="$T" CLAUDE_CODE_SHELL="$SH" SHELL="$SH" \
  ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT" ANTHROPIC_API_KEY=sk-ant-qpp-fake \
  CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_AUTOUPDATER=1 \
  timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py" "$T/driver.jsonl" -- \
  claude -p --input-format stream-json --output-format stream-json --verbose \
    --permission-prompt-tool stdio --no-session-persistence \
    --strict-mcp-config --model claude-fake-qpp \
    > "$T/driver.out" 2> "$T/driver.err"
echo "driver exit: $?" >> "$T/driver.err"
cp "$T"/*.jsonl "$T"/*.log "$T"/driver.out "$T"/driver.err "$OUT"/ 2>/dev/null
cp -- "$T/$SDEST" "$OUT/settings.json"
ls "$T/proj" > "$OUT/proj-ls.txt"
echo "done: $OUT"
```

`summarize.py`:

```python
#!/usr/bin/env python3
"""One line per issued tool call: verdict, hook decisions seen, call, result.

Verdict comes from the tool_result Claude Code sent back: QPP-PROMPTED (the
driver answered a permission prompt), QPP-RAN (the stub shell ran it), any
other error (denied before running), anything else (OTHER).
"""
import json
import os
import sys

d = sys.argv[1]
api = [json.loads(l) for l in open(os.path.join(d, "api.jsonl"))]
hp = os.path.join(d, "hook.log")
hook = open(hp).read() if os.path.exists(hp) else ""
res = {r["id"]: r for r in api if r["kind"] == "tool_result"}
for r in api:
    if r["kind"] != "issued":
        continue
    tr = res.get(r["id"], {})
    c = tr.get("content")
    if isinstance(c, list):
        c = " ".join(x.get("text", "") for x in c)
    c = c or ""
    if c == "QPP-PROMPTED":
        v = "PROMPTED"
    elif c == "QPP-RAN":
        v = "RAN"
    elif tr.get("is_error"):
        v = "DENIED"
    else:
        v = "OTHER"
    cmd = r["command"]
    shown = cmd if isinstance(cmd, str) else json.dumps(cmd)
    seen = [ln.split("\t", 1)[0] for ln in hook.split("\n")
            if isinstance(cmd, str) and ln.split("\t", 1)[-1] == cmd.split("\n")[0]]
    print("%-9s hook=%s | %r | %s" % (v, ",".join(seen) or "-", shown,
                                       c[:160].replace("\n", " ")))
```

`run-all.sh`:

```bash
#!/bin/bash
# Re-runs every named probe of the 2026-12-15 permission-premises re-test.
# Each probe is one Claude Code session against fakeapi.py (no model, no quota).
set -u
cd "$(dirname "$0")" || exit 1
claude --version
r() {
  timeout 250 ./run-probe.sh "$@" >/dev/null || { echo "ABORT: probe $1 failed" >&2; exit 1; }
  echo "== $1"; python3 summarize.py "../out/$1"
}
# P0: the stub shell must be what Claude Code runs. An allow-listed `touch`
# must come back QPP-RAN with the stub's log naming it; otherwise commands
# under test would really execute, so stop before any of them is issued.
# run-probe.sh empties out/p0-canary first, so a log from an earlier pass cannot pass this.
P0=$(QPP_TIER=user r p0-canary p0-canary.json p0-cmds.json); echo "$P0"
{ printf '%s\n' "$P0" | grep -q '^RAN ' && grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log; } 2>/dev/null \
  || { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }
# P1: hook decision vs a Bash deny rule (project tier, then user tier).
for n in p1-none p1-deny-only p1-ask-nodeny p1-allow-nodeny p1-ask-deny p1-allow-deny; do
  r "$n" "$n.json" p1-cmds.json
done
for n in p1-ask-deny p1-allow-deny; do QPP_TIER=user r "$n-user" "$n.json" p1-cmds.json; done
# P2: Q-176's nine spellings, with an allow-all hook and with a silent hook.
for n in p2-allow p2-silent; do r "$n" "$n.json" p2-cmds.json; done
# P3: decision-log row 53's four constructs: native only, real hook, allow-all hook.
for n in p3-native p3-realhook p3-allowall; do QPP_TIER=user r "$n" "$n.json" p3-cmds.json; done
# P4: real-hook liveness, untrusted project allow rules, ask rule vs hook allow,
# hook decision vs an Edit deny on the Write tool.
for n in p4a-realhook p4a-native; do QPP_TIER=user r "$n" "$n.json" p4a-cmds.json; done
P=$(realpath p4b-project.json)
for n in p4b-realhook p4b-native; do QPP_TIER=user QPP_PROJECT_TPL=$P r "$n" "$n.json" p4b-cmds.json; done
QPP_TIER=user r p4c-askrule-allowhook p4c-askrule-allowhook.json p4c-cmds.json
for n in p4d-ask-nodeny p4d-deny-only p4d-ask-deny p4d-allow-deny; do
  QPP_TIER=user r "$n" "$n.json" p4d-cmds.json
done
# P5, P6: Edit and Read deny rules against Bash spellings.
QPP_TIER=user r p5-rules p5-rules.json p5-cmds.json
QPP_TIER=user r p6-rules p6-rules.json p6-cmds.json
# P7: Edit deny against `..`, `.` and `//` spellings, the Edit tool and
# NotebookEdit, with a hook "ask" and with no hook (existing target files).
for n in p7-ask p7-nohook; do QPP_TIER=user QPP_FIXTURES=1 r "$n" "$n.json" p7-cmds.json; done
claude --version
```

## Appendix B: the corpus differential

In a `corpus/` directory beside the harness: make `corpus.bats` from `test/auto-approve-allowed-commands.bats` by pointing its `HOOK=` line at `recorder.sh`, run `bats corpus.bats`, then `python3 -I plan.py`. Run each group with `QPP_TIER=user ../harness/run-probe.sh c-gNN groups/gNN.settings.json groups/gNN.cmds.json`, then `python3 -I compare.py`. These group runs have no canary of their own: run `run-all.sh` first on the same version, and go on only if its P0 canary passes.

`recorder.sh`:

```bash
#!/bin/bash
# Records each hook call of the bats corpus: command, settings in force, args,
# decision. Then passes the real hook's output and status through unchanged.
# W: the checkout whose hook is recorded; S: this script's own directory.
W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-permission-premises-retest}
S=$(cd "$(dirname "$0")" && pwd)
in=$(cat)
out=$(printf '%s' "$in" | bash "$W/hooks/auto-approve-allowed-commands.sh" "$@"); st=$?
rd() { if [ -f "$1" ]; then cat "$1"; else printf 'null'; fi; }
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
python3 -I "$S/record.py" "${BATS_TEST_DESCRIPTION:-?}" "$in" "$st" "$out" \
  "$(rd "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json")" \
  "$(rd "$root/.claude/settings.json")" \
  "$(rd "$root/.claude/settings.local.json")" "$@" >> "$S/calls.jsonl"
printf '%s' "$out"
exit $st
```

`record.py`:

```python
import json
import sys

a = sys.argv


def j(s):
    try:
        return json.loads(s)
    except ValueError:
        return {"_unparsable": s}


print(json.dumps({"test": a[1], "input": j(a[2]), "status": int(a[3]),
                  "output": a[4], "global": j(a[5]), "project": j(a[6]),
                  "local": j(a[7]), "args": a[8:]}))
```

`plan.py`:

```python
#!/usr/bin/env python3
"""Group the recorded corpus calls by the rules in force, for native runs.

Writes groups/gNN.settings.json, groups/gNN.cmds.json and plan.json. A call
whose settings a test made malformed (a fail-closed test) or whose input is
not a command is listed as skipped, with the reason.
"""
import json
import os

S = os.path.dirname(os.path.abspath(__file__))
calls = [json.loads(l) for l in open(os.path.join(S, "calls.jsonl"))]
groups, skipped = {}, []


def rules(obj, key):
    if obj is None:
        return []
    if not isinstance(obj, dict) or "_unparsable" in obj:
        raise ValueError("unparsable settings file")
    p = obj.get("permissions", {})
    if not isinstance(p, dict):
        raise ValueError("permissions not an object")
    v = p.get(key, [])
    if v is None or v is False:
        return []
    if not isinstance(v, list):
        raise ValueError("%s not an array" % key)
    return [x for x in v if isinstance(x, str)]


for c in calls:
    inp = c["input"]
    cmd = inp.get("tool_input", {}).get("command") if isinstance(inp, dict) else None
    if not isinstance(cmd, str) or not cmd.strip():
        skipped.append({"test": c["test"], "why": "no command in input"})
        continue
    if c["args"][:1] == ["parse_commands"]:
        skipped.append({"test": c["test"], "why": "extractor call"})
        continue
    try:
        if "--permissions" in c["args"]:
            allow = json.loads(c["args"][c["args"].index("--permissions") + 1])
            deny, ask = [], []
        else:
            allow, deny, ask = [], [], []
            for f in ("global", "project", "local"):
                allow += rules(c[f], "allow")
                deny += rules(c[f], "deny")
                ask += rules(c[f], "ask")
    except (ValueError, IndexError) as e:
        skipped.append({"test": c["test"], "cmd": cmd, "why": str(e)})
        continue
    key = json.dumps([sorted(set(allow)), sorted(set(deny)), sorted(set(ask))])
    hook = "ALLOW" if '"permissionDecision":"allow"' in c["output"] else "SILENT"
    groups.setdefault(key, []).append({"test": c["test"], "cmd": cmd, "hook": hook})

os.makedirs(os.path.join(S, "groups"), exist_ok=True)
plan = []
for i, (key, items) in enumerate(sorted(groups.items())):
    allow, deny, ask = json.loads(key)
    name = "g%02d" % i
    # Dedupe commands within a group; keep the test names (recorded as "?": BATS_TEST_DESCRIPTION does not reach the hook).
    cmds = []
    for it in items:
        if it["cmd"] not in cmds:
            cmds.append(it["cmd"])
    with open(os.path.join(S, "groups", name + ".settings.json"), "w") as f:
        json.dump({"permissions": {"allow": allow, "deny": deny, "ask": ask}}, f)
    with open(os.path.join(S, "groups", name + ".cmds.json"), "w") as f:
        json.dump(cmds, f)
    plan.append({"group": name, "allow": allow, "deny": deny, "ask": ask,
                 "items": items})
with open(os.path.join(S, "plan.json"), "w") as f:
    json.dump({"plan": plan, "skipped": skipped}, f, indent=1)
print("groups:", len(plan), "calls:", sum(len(p["items"]) for p in plan),
      "distinct cmds:", sum(len(set(i["cmd"] for i in p["items"])) for p in plan),
      "skipped:", len(skipped))
```

`compare.py`:

```python
#!/usr/bin/env python3
"""Cross the hook's corpus decisions with Claude Code's native verdicts."""
import json
import os
import sys
from collections import Counter

S = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(S, "..", "out")
plan = json.load(open(os.path.join(S, "plan.json")))["plan"]


def native(group):
    d = os.path.join(OUT, "c-" + group)
    if not os.path.exists(os.path.join(d, "api.jsonl")):
        return {}
    api = [json.loads(l) for l in open(os.path.join(d, "api.jsonl"))]
    drv = [json.loads(l) for l in open(os.path.join(d, "driver.jsonl"))]
    prompted = {json.dumps(r["input"]["command"]) for r in drv
                if r.get("subtype") == "can_use_tool"}
    res = {r["id"]: r for r in api if r["kind"] == "tool_result"}
    v = {}
    for r in api:
        if r["kind"] != "issued":
            continue
        tr = res.get(r["id"], {})
        c = tr.get("content")
        if isinstance(c, list):
            c = " ".join(x.get("text", "") for x in c)
        if json.dumps(r["command"]) in prompted or c == "QPP-PROMPTED":
            v[r["command"]] = "PROMPTED"
        elif c == "QPP-RAN":
            v[r["command"]] = "RAN"
        elif tr.get("is_error") and "denied" in (c or ""):
            v[r["command"]] = "DENIED"
        else:
            v[r["command"]] = "OTHER:" + (c or "")[:80]
    return v


tally = Counter()
rows = []
seen = set()
for p in plan:
    v = native(p["group"])
    for it in p["items"]:
        k = (p["group"], it["cmd"])
        if k in seen:
            continue
        seen.add(k)
        nv = v.get(it["cmd"], "MISSING")
        tally[(it["hook"], nv)] += 1
        rows.append((it["hook"], nv, p["group"], it["cmd"]))
for k, n in sorted(tally.items()):
    print("%-7s %-9s %d" % (k[0], k[1], n))
mode = sys.argv[1] if len(sys.argv) > 1 else ""
for h, nv, g, c in rows:
    if mode == "all" or (h, nv) in {("SILENT", "RAN"), ("ALLOW", "PROMPTED"),
                                     ("ALLOW", "DENIED")} or nv.startswith(("OTHER", "MISSING")):
        print("%s|%s|%s|%r" % (h, nv, g, c))
```
