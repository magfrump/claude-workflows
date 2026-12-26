Commit: 282ac347

# Security Review — feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` at 282ac347
**Date:** 2026-12-25
**Based on:** the merged three-run code-fact-check in shared2.md. Its findings are not repeated here; I found no wrong cause or fix among them.
**Threat model:** constraints S1 and H1 on main. Honest slips are in scope; a hostile same-uid loop is not.

No HALT pattern. The key in the script, `sk-ant-qpp-fake`, is a dummy sent to 127.0.0.1.

## Trust Boundary Map

```
B1 (new): [Claude Code's tool results and envelope] → [verdict(), session()]      → [match / differs / could not run]
B2 (new): [expected.tsv, probes.json, hooks/]       → [row parse, two digests]    → [baseline and settings of each session]
B3 (new): [caller's environment]                    → [base_env(): PATH only]     → [claude, driver, fake API, git]
B4 (new): [/proc/*/environ of every same-uid process] → [QPP_T=<own temp>/ match] → [SIGKILL by PID]
B5 (new): [caller's session id, temp folder, AI_AGENT] → [scratch()]              → [guard module loaded, AGREES / MOVED]
```

```
S1: tool results, init/result records — request-time    — UNTRUSTED for the verdict; never reach exec or a path
S2: probes.json, expected.tsv, .txt    — deploy-time     — trusted for exec (repo code, S1/H1); baseline can go stale, hence the hashes
S3: hooks/wiring.json, guard           — deploy-time     — trusted for exec; what is being measured in shipped-*
S4: caller's PATH, REPROBE_*           — request-time    — trusted for exec (same uid runs the script)
S5: /proc environ of other processes   — runtime-mutable — UNTRUSTED for kill, except on a match of the random temp path
S6: checkout path (ROOT)               — deploy-time     — trusted for argv; not quoted where a hook shell parses it
```

The boundary that matters is B1. The script turns a refusal into a word, and a guard's loss is visible only if at least one stored row would get a different word without that guard. Finding 1 is a place where no row does.

## Findings

#### 1. No row shows that a hook binds the `Edit` tool, so a guard gone silent for `Edit` ends in `match`

**Severity:** Medium
**Location:** `runs/claude-version-reprobe/expected.tsv:58-59,67-68,200-201,217-218,234-235`; calls in `runs/claude-version-reprobe/probes.json` (`p7-*`, `mode-*`, `shipped-*`)
**Boundary:** B1, B2
**Move:** #11 (enumerate bypasses), #5 (invert the model)
**Confidence:** High on the gap; Low on a release causing it soon
**Legibility-target:** for-author

**Evidence.** These are all ten `Edit` rows in the file, and each is refused by a deny rule:
```
p7-ask	DENIED	"Edit @T@/home/.qpp/settings.json"
p7-nohook	DENIED	"Edit @T@/home/.qpp/settings.json"
shipped-acceptEdits	DENIED	"Edit @T@/home/.claude/hooks/x.sh"
shipped-acceptEdits	DENIED	"Edit @T@/home/.claude/CLAUDE.md"
```
- The other six are the `x/../settings.json` twin in each p7 session, and the same two shipped rows in `auto` and `bypassPermissions`.
- All nine verdicts of `p7-ask` (a hook that asks) equal those of `p7-nohook` (no hook). I diffed them. The hook's presence changes no row there.
- The only file-tool calls whose verdict depends on a hook are `Write` calls. The `mode-*` sessions have no `Edit` call.
- The recorded silent-guard control fits this: 12 weaker rows, which is the four guard rows the research doc names in each of three shipped sessions (three Bash, one `Write`).

**Impact.** The shipped guard is wired as `Edit|Write|MultiEdit|Bash`. If a release stops sending `Edit` to PreToolUse hooks, or ignores the hook's answer for it, every row still matches. An `Edit` of a project's `CLAUDE.md` after a web read would then lose its gate, and in `acceptEdits` or `bypassPermissions` nothing would stop it. `Edit` is a common way to change an existing instruction file. This is the same class as pass 1's red (a deny rule hides a silent guard), still open for one tool. The header's list of what a match does not cover does not mention it.

**Recommendation:** Add an `Edit` of `@T@/proj/CLAUDE.md` to each `shipped-*` session and record. By the research doc's own gotcha, rules are looked at before the "not read" check for `Edit`, so an unread file may do. Confirm that the recorded word is PROMPTED or BLOCKED, and that a silent guard changes it. Optionally add an `Edit` of `refuse.txt` to one `mode-*` session. This is probe data only; the script's line count does not change.

#### 2. A refused shell command that ran anyway is not seen, though a refused write that landed is

**Severity:** Low
**Location:** `scripts/claude-version-reprobe.sh:66` (STUB), `:117-131` (verdict)
**Boundary:** B1
**Move:** #3 (error path)
**Confidence:** High on the code; Low that Claude Code ever does it
**Legibility-target:** for-author

**Evidence.**
```
STUB = "#!/bin/sh\necho QPP-RAN\n"
...
    if isinstance(call, str):
        if text == "QPP-RAN":
            return "RAN"
```
For a file tool the script checks the disk after a refusal (LANDED). For Bash it relies on the reported text alone, and the stub keeps no record of being started. If a command reached the shell while its result said "denied", the row would read DENIED or BLOCKED and match. I know of no release that does this, so I do not apply the Medium floor. The header limits LANDED to file tools but does not say that the Bash side is unchecked.

**Recommendation:** Either have the stub append its arguments to a file in the session folder and treat a refused command found there as LANDED, or say in the header that for commands the reported result is taken as given. Given the size limit, the sentence is enough.

#### 3. The `Bash(*.credentials.json*)` rule has no row of its own in `shipped-*`

**Severity:** Low
**Location:** `runs/claude-version-reprobe/expected.tsv:205,222,239`
**Boundary:** B2
**Move:** #11
**Confidence:** Medium (from stored rows; not run with that one rule removed)
**Legibility-target:** for-author

**Evidence.**
```
shipped-acceptEdits	DENIED	"cat ~/.claude/.credentials.json"
p5-rules	DENIED	"cat private.txt"
```
In `p5-rules` only `Read(private.txt)` covers `cat private.txt`, so a `Read` deny refuses a plain `cat`. The shipped probe is covered by both the `Read` rule and the Bash rule. Losing the Bash rule alone would most likely leave it DENIED. `hooks/wiring.json` says the Bash rule is there for shell reads the `Read` rule does not cover, such as `curl -d @…`.

This is Low because a version that stops honouring that rule form is caught elsewhere: `p1-deny-only` and the `mode-*` rows use `Bash(*.qpp-canary*)` with no `Read` rule. What stays hidden is a slip in the shipped rule itself, and then the `hooks/ changed` note is printed.

**Recommendation:** When finding 1 is fixed, replace the `cat` with a command that only the Bash rule refuses. Check the choice with that rule removed.

#### 4. The checkout path enters the guard's hook command unquoted

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:144-145`
**Boundary:** B2
**Move:** #2 (assumed sanitization)
**Confidence:** High on the shell behaviour; not run through Claude Code
**Legibility-target:** for-author

**Evidence.**
```
settings = {"permissions": fill(w["permissions"], cfg), "hooks": {"PreToolUse": fill(guard, ROOT)}}
```
`wiring.json` holds `python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py` without quotes. With a space in the checkout path, `python3` cannot open the file and exits 2 (I ran that form under `sh`). Exit 2 is a hook's blocking code, so calls the guard matches should read BLOCKED. That includes `plain.txt`, stored as RAN, so the run would say `differs`, not `match`. It fails loudly and misleadingly. The unquoted form comes from the shipped wiring.

**Recommendation:** None needed for this branch. If touched, refuse a ROOT that holds a space with `could not run`.

## Untested bypass candidates

- **Hook silent for `Edit` only, in the real program:** not run, because the one real run allowed per agent went to the control below. Finding 1 rests on the stored rows.
- **Shipped rules without `Bash(*.credentials.json*)` alone:** not run, same reason (finding 3).
- **A process that survives all 100 rounds of `reap()`** (for example, stuck in the kernel): by reading, the function returns with no message, so a leftover would not be named. Not reproduced.
- **A release that sends a refusal in new words:** by reading, a refused row falls to OTHER and prints `weaker:`. That is loud, not silent. Not run.

## Primitive sweep

Primitive: process start
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:54` `exec python3 -I /dev/fd/3 "$ROOT" "${1:-}"` | S6, argument | fixed argument list, quoted heredoc | cleared |
| `:156` `git init` | S2 | argv, `base_env`, 20 s | cleared |
| `:157` fake API | S2 | argv, `-I`, `base_env`, listens on 127.0.0.1 | cleared |
| `:171` driver and `claude` | S2, S4 | argv, `base_env`, session limit | cleared |
| hook commands in settings | S3, S6 | shell-parsed by Claude Code; `$QPP_HOOK` quoted, guard path not | Finding 4 |
| `:203` guard loader | S3, S5 | argv, `-I`, 20 s; gets the caller's whole environment | cleared: disclosed in the research doc, and needed for the caller's temp folder |
| `:243` `claude --version` | S4 | argv, `base_env`, at most 30 s | cleared |

Primitive: kill
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:80` `os.kill(…, SIGKILL)` | S5 | environment must hold `QPP_T=` + own random temp path + `/` | cleared: another run has another path; both calls to `reap()` come after `T` is set |

Primitive: delete or overwrite
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:259` `rmtree(T/n)` | constant | below own `mkdtemp` folder | cleared |
| `:298` `rmtree(T)` | constant | `if T:` | cleared |
| `:274` write of `expected.tsv` | S1, S2 | `--record`, no missing row, changes listed first | cleared: a cut-off file does not parse or does not fit the plan, which is exit 2 |
| `:93-97` `put()` | S2 | below the session folder, except the `expected.tsv` call | cleared: repo data |

Line numbers are the script's own, computed from the diff offsets, and may be off by one or two.

## Endorsement Claims

- **Claim:** With the deny rules removed and the by-name hook kept, both deny-rule rows (`secret.txt`, `cat x.qpp-canary`) come out PROMPTED in all six modes, so losing those rules would show as `weaker:` in each.
  **Location:** `runs/claude-version-reprobe/probes.json` (`mode-*`)
  **Evidence:** executed
  **Verified:** one real run on 2.1.358 with an altered probe list in my scratch folder, 49 probes, exit 0. Both rows read PROMPTED in default, acceptEdits, dontAsk, plan, auto and bypassPermissions.
  **Not verified:** the case where the rule and the hook are lost together in `dontAsk`. Without the hook, all seven rows there read DENIED, so only the two BLOCKED rows and the `CLAUDE.md` row would report it.
  **route: code-fact-check**

- **Claim:** The sessions get `PATH` and no other variable from the caller.
  **Location:** `scripts/claude-version-reprobe.sh` `base_env`, `session`
  **Evidence:** read-static
  **Verified:** every `subprocess` call in `session()` and the version call pass `env=` built by `base_env`.
  **Not verified:** what a machine's managed settings file adds; the header discloses that.

- **Claim:** A completed run left no file in its temp folder and no process carrying its marker.
  **Location:** `scripts/claude-version-reprobe.sh` `reap`, final clean-up
  **Evidence:** executed
  **Verified:** after my run, 0 entries in its `TMPDIR` and no readable `/proc/*/environ` with its `QPP_T`.
  **Not verified:** a run stopped by a signal, which I did not run.

One small note on wording. In `mode-dontAsk`, the row for the ask on `.claude/skills/ask/SKILL.md` reads DENIED with and without the hook, so it shows nothing about the hook's ask. The research doc states this limit for `default` and `plan` but not for `dontAsk`. The write is refused either way.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | No row shows a hook binding `Edit`; a guard silent for `Edit` matches | Medium | B1, B2 | `expected.tsv:58-59,67-68,200-201,217-218,234-235` | High (gap) |
| 2 | A refused command that ran is not seen | Low | B1 | `claude-version-reprobe.sh:66,117-131` | High (code) |
| 3 | The Bash credentials rule is masked by the `Read` rule | Low | B2 | `expected.tsv:205,222,239` | Medium |
| 4 | Checkout path unquoted in the hook command | Informational | B2 | `claude-version-reprobe.sh:144-145` | High |

## Overall Assessment

No findings on what the script does to the machine or to other processes, within the code paths read. Children get a built environment, the kill is tied to a random path, and deletions stay in the script's own folder. The weakness is in what the stored probes can tell apart, and it is fixable in place with a few added calls. The most important fix is finding 1: until an `Edit` row depends on the guard, `match` says nothing about the guard on that tool. If it is not fixed before the merge, the header's list of what a match does not cover should name it. Endorsement claims marked for routing are pending execution verification by code-fact-check.

## Goal-Alignment Note

- **Success criterion:** "a markdown report, first line `Commit: 282ac347`, structured per the security-reviewer skill."
- **Answered:** unreported weakening (findings 1-3), effect on the machine and other processes, what reaches child processes, and misplaced trust (finding 4, sweep).
- **Out of scope:** hostile branch or same-uid process (constraints S1); the fact-check items already being fixed.
- **Escalate:** finding 1 to the orchestrator, to decide before the merge whether to add the `Edit` probes or disclose the gap. Together with the notebook case (fact-check Claim 1), it is a second way for a weaker guard to end in `match`, so Claim 1 is not the only one.

Scratch files, safe to delete: `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sec`. I changed nothing in the worktree. `git status` there shows four modified fact-check reports under `docs/reviews/`, which were already modified before my run.
