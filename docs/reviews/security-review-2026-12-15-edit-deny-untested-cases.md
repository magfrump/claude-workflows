# Security Review: research/edit-deny-untested-cases (final pass, iteration 3)

**Scope:** `git diff main...HEAD` on branch `research/edit-deny-untested-cases` (HEAD 47f4152d): the research doc, the probe harness under `runs/edit-deny-probe-2026-12-15/harness/*.txt` and the recorded `results/*.txt`. `docs/reviews/` files are this loop's records and were read, not reviewed.
**Date:** 2026-12-15
**Based on:** Stage-1 merged fact-check findings for this pass (k=3, pasted in the review brief); rubric `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md` (A1-A21, C1-C22)

Commit: 47f4152d

Threat model: `docs/constraints.md` on main. H1: code that gates a change runs from a copy that change cannot edit. H2 (cited by the doc itself): a gate fails closed and loudly. S1: gates defend against honest slips by a same-uid loop, not a deliberately hostile one. Nothing in `hooks/`, settings or wiring changes on this branch (`git diff --stat main...HEAD -- hooks/` is empty). `git diff --stat f19a5334 47f4152d -- runs/ hooks/` is empty, so the harness and results are byte for byte what pass 2 reviewed. The only change since pass 2 is the research doc (368b6af2) plus review records (47f4152d). This pass weighs three things: whether 368b6af2's fixes are sound, whether they introduced anything new, and whether the owner options table and the doc's security conclusions are now fair.

## Trust Boundary Map

```
B1: [operator argv/env: NAME, QPP_W, QPP_MODE, QPP_CFG, QPP_FIXTURES, TMPDIR] → [run-probe.sh charset/case checks]      → [host paths: rm -rf, mkdir, cp]
B2: [T / CFG strings + committed templates and cmds]                          → [python3 str.replace (argv, no shell)]   → [settings.json, cmds.json, fake-API tool_use input]
B3: [fake-API tool_use input]                                                 → [Claude Code 2.1.347 permission pipeline] → [writes inside T]
B4: [tool_input JSON on hook stdin, already folded by Claude Code]            → [hook command (env-passed paths)]         → [test-hook / real guard decision]
B5: [host state outside T: /tmp/cc-web-taint, PATH binaries]                  → [env -i allowlist; guard main() :528]     → [session and guard behaviour]
B6: [recorded probe evidence]                                                 → [research doc + owner options table]      → [future change to hooks/guard-trusted-writes.py (enforcement file)]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | `run-probe.sh` argv (`NAME`, `TPL`, `CMDS`, shell mode) | request-time (operator) | UNTRUSTED toward path/rm sinks; shell mode case-validated, `NAME` not (pass-1 Finding 5, out of scope under S1) |
| S2 | env `QPP_W`, `QPP_MODE`, `QPP_CFG`, `QPP_FIXTURES`, `QPP_TTY`, `QPP_TIMEOUT`, `TMPDIR`, `TERM` | request-time (operator) | UNTRUSTED toward JSON/settings/hook-command sinks; `QPP_W` charset-checked, `QPP_MODE` case-validated |
| S3 | `T` from `mktemp -d`, `CFG` derived from it | runtime | trusted for substitution after the charset check (`run-probe.sh.txt:37-39`) |
| S4 | committed templates, `*-cmds.json`, `QPP_W/hooks/wiring.json` | checkout file | trusted as probe input; not a source for a gate's expectations (H1; the doc's precondition line now says so) |
| S5 | `os.getcwd()` in `fakeapi.py` | runtime | not charset-checked; JSON-safe only via `json.dumps` before the replace |
| S6 | host taint dir (`CC_WEB_TAINT_DIR`, default `/tmp/cc-web-taint`) | runtime-mutable, shared across sessions (and across uids on a multi-user host) | UNTRUSTED toward the guard's SOFT ask; also reaches the guard's **availability** for every tier, because `main()` stats it before classifying (Finding 1) |
| S7 | Claude Code `tool_result` and hook stdin text | third-party output | display only; masked after truncation into results |
| S8 | recorded results (`results/*.txt`) | code-constant once committed | evidence for B6, trusted only as far as the doc states it accurately |

Operator argv and env (B1, B2) and Claude Code's own behaviour (B3, B4) enter from outside. The harness keeps all of them inside `T`, unchanged since pass 1. The risk sits at B6, the statements an owner uses to decide whether to remove guard code. Pass 2's S6 classification ("cannot reach a HARD decision") was wrong at the availability grain: the taint dir is read before the HARD decision, and an error reading it removes that decision. 368b6af2 turned pass 2's wording into a doc sentence (Finding 1).

## Pass-2 findings, re-checked against 368b6af2

| Pass-2 # | Status at 47f4152d | Checked against |
|---|---|---|
| 1 ([2]/[3] "native deny alone") | Fixed: `:190` "leaves those spellings with no deny at all: native deny matches them only because of that folding. They then prompt, or run under `allow` or `bypassPermissions`"; `:191` "the same no-deny gap as [2]" | doc text |
| 2 (three linked layouts unprobed) | Fixed: Limits `:69` names all three; `:183` "every probed pattern"; `:190` cost names them; `:193` "without opening a gap the probes found, but three linked layouts it would stop covering were not probed". Residual in the S1 bullet `:194` (Finding 3) | doc text; pass-2 scratch result quoted accurately at `:69` |
| 3 ("(would deny)" for `..`/relative) | Fixed: `:147-148` "(would defer: the hook gets the folded path, which is plain `hard`)", plus the legend at `:140` | doc text; `results/hook-logs.txt` |
| 4 (detector call site, H1, [3] cost) | Fixed: `:197` names the call site (S6) and the H1 copy; `:191` [3] cost names the trailer | doc text |
| 5 (Summary residuals) | Fixed: `:12` names both changed files and the symlink-write exception | `results/check.txt` |
| Endorsement 2 (taint dir cannot reach HARD) | **Wrong, and carried into the doc**: see Finding 1 | executed |

## Findings

#### 1. The new Limits sentence inverts the guard's order: an unreadable taint dir makes the guard exit 1 before any HARD decision, on the file-tool and the Bash tier

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`, `:14`, `:195`; `hooks/guard-trusted-writes.py:528`, `:568`, `:531-533`
**Boundary:** B5, B6
**Move:** 3 (error path), 1 (per-consequence trust)
**Confidence:** High that the mechanism exists (executed); Medium that it is reached (see body)
**Legibility-target:** the owner weighing H2 against [2]/[3]; the follow-up unit's pre-mortem author

Evidence, verbatim:
- doc `:68` (introduced in 368b6af2): "the guard settles a HARD path before it reads taint state, so no HARD-tier result depends on it."
- guard `:528`: `tainted = bool(sid) and (TAINT_DIR / sid).exists()`, then `:568` `tier = classify_path(fp)`. In the Bash branch, `:532` `tier = bash_targets(cmd)` also comes after `:528`.
- guard `:566`, on a different input: "Path(5) raises, and a hook that exits 1 blocks nothing."
- doc `:195`: "H2 (a gate fails closed and loudly) favours keeping the one check native deny lacks."
- `hooks/web-taint-mark.py:56-57`: `TAINT_DIR.mkdir(parents=True, exist_ok=True)` then `os.chmod(TAINT_DIR, 0o700)`.

Executed in this pass's scratch (`probe.sh`: `HOME`, the config dir and the taint dir inside a fresh `mktemp -d`, removed by trap; bare layout with `home/.claude/hooks/x.sh` linked to a checkout copy). With a searchable taint dir, both calls are denied. With the taint dir's parent made unsearchable:

```
write-bare-checkout rc=1 decision=[] stderr_last=[PermissionError: [Errno 13] Permission denied: '…/locked/taint/s1']
bash-hooks rc=1 decision=[] stderr_last=[PermissionError: [Errno 13] Permission denied: '…/locked/taint/s1']
write-nosid rc=0 decision=["permissionDecision": "deny"]
```

Python here is 3.11.2, whose `Path.exists()` re-raises EACCES. I did not check other versions. The fact-check (r2, Claim 14a/14b) found the file-tool half. This pass adds the Bash half, `echo y > ~/.claude/hooks/x.sh`. Deny rules do not cover Bash (guard `:534`: "deny rules don't cover Bash-mediated writes"), so the guard is that write's only gate in every layout, and it fails open the same way. The guard's own comment at `:566` treats "a hook that exits 1 blocks nothing" as a known failure class, and this is a second input that reaches it. On a hook error Claude Code falls back to its normal permission flow, so the call prompts or, in `bypassPermissions`, runs.

Reach, all honest under S1: (a) a host shared by two users of these hooks. The first user's `web-taint-mark.py` creates `/tmp/cc-web-taint` with mode 0700, and from then on the second user's guard cannot stat its marker on any call. This is inferred from POSIX semantics plus the executed analogue; I have one uid and could not run it. (b) `CC_WEB_TAINT_DIR` pointed under a directory the session cannot search. (c) A permissions slip on the taint dir. The container is single-uid, so (a) does not apply there. On a single-user host, (b) and (c) are slips that seem unlikely. That is why reach is rated Medium.

Why this matters for this branch, which changes no guard code: `:68` tells the owner the opposite of what the code does. The doc then leans on the guard for the one gap it found. `:14` says "The guard denies that Write itself", and `:195` cites H2 for keeping that check. That check fails open under the condition above, and it shares this failure with the Bash tier that every option keeps. It also contradicts H2 ("a degraded primitive refuses and names what went unenforced"). Rubric C15 repeats the inverted claim, and its source is pass 2's security Endorsement 2. I withdraw that endorsement here.

**Recommendation:** Reword `:68` as the fact-check suggests: "the guard stats the taint marker on every call but uses it only in the SOFT branches, so no HARD-tier result in these runs depends on its contents; if that stat raises, the guard exits 1 with no decision (Python 3.11)". Add one clause to `:195` saying the check that H2 favours keeping currently fails open on that error. Separately from the owner question, file a roadmap item (any option needs it, as for the comment fixes at `:199`): move the taint stat below the HARD branches, or catch `OSError` there and treat the session as tainted. Live-verify the change as an enforcement-file edit.

#### 2. The bare-host gap's framing omits that Bash already writes the same checkout file with no gate

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`, `:160`, `:183`, `:195`
**Boundary:** B6
**Move:** 5 (invert the access-control model)
**Confidence:** High (executed)
**Legibility-target:** the owner weighing S1 against H2 for [2]/[3]

Evidence, verbatim:
- doc `:160`: "the guard's resolved tier is the only gate for Write (and, by inference from every other row, Edit, which was not probed on that path), and there is none for NotebookEdit."
- doc `:195`: "H2 … favours keeping the one check native deny lacks."
- `guides/bare-host-hook-wiring.md:112-113`: "Bash writes to a linked hook's checkout path are NOT gated by this hook, a pre-existing gap alongside N2/A8."
- guard `:493`: `HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)`. A checkout path has no `.claude/hooks` in it.

Executed (`probe2.sh`, scratch, bare layout): Bash `echo y > T/src/cw/hooks/x.sh` gives `rc=0 decision=[]` (defer), and so does `cd T/src/cw && echo y > hooks/x.sh`. Write on the same path gives `deny`. On an old-symlink-install host, the live hook that the N12 check protects from Write is therefore already writable by Bash, gated only by Claude Code's ordinary Bash permission flow, and by NotebookEdit for a `.ipynb`. The doc lists the NotebookEdit hole but not the Bash one, so the N12 check reads as closing the layout when it closes one of three routes. That bears directly on the S1 and H2 bullets the owner is asked to weigh, and it cuts toward [2]/[3]. This is rated Low rather than Medium because it reports no new mechanism: the guide already records the gap. The finding is that the decision doc leaves it out.

**Recommendation:** Add to `:160` or the `:183` bullet: "Bash writes to the same checkout path are not gated by the guard either (`guides/bare-host-hook-wiring.md:112-113`), so in that layout the N12 check closes the Write/Edit route only."

#### 3. The S1 bullet still says the guard's remaining bypass "exists only in a legacy layout"

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:194`
**Boundary:** B6
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** the owner reading the constraint bullets

Evidence, verbatim:
- `:194`: "S1 … favours [2] or [3]: the bypass the guard still blocks exists only in a legacy layout."
- `:69`: "The review's security pass ran the real guard on a symlinked config dir in scratch and it denied Writes to the real paths; whether native deny also covers them is unknown."
- `:193`: "three linked layouts it would stop covering were not probed (Limits)".

368b6af2 qualified `:183` and `:193` but not `:194`. A symlinked config dir (a dotfiles layout) is not legacy. The guard blocks its real-path spelling, and whether native deny does is unknown. "Only in a legacy layout" holds for the bypasses the probes found, not for every bypass the guard blocks. The bullet also leaves out the later-release case in which the guard's `..` and resolved denies are the only thing left (`:190`).

**Recommendation:** Change it to "the only bypass the probes found that the guard still blocks is in a legacy layout (three linked layouts unprobed; Limits)".

## Untested bypass candidates

These are candidates against native `Edit(…)` deny and the guard, on which the "shrink the tier" conclusion rests (move 11). The probes tested `..` spellings, `//`, relative paths, file, directory, relative and dangling symlinks, the project-side link to the config dir, the image layout's real path, NotebookEdit, a config dir outside HOME, and three extra modes in the bare layout. This pass also executed the guard on an unsearchable taint dir and on a Bash write to the bare checkout path. Untested:

- **The config dir itself a symlink; a linked `settings*.json` (glob rule); a linked `~/CLAUDE.md`**: native deny not probed. Now disclosed in Limits `:69`.
- **Cross-uid `/tmp/cc-web-taint`** (Finding 1, case a): inferred from an executed same-uid analogue; one uid here.
- **`Path.exists()` on other Python versions** for an EACCES stat: only 3.11.2 was run.
- **Edit on the bare-host checkout path**: disclosed as inferred (`:152`, `:160`).
- **MultiEdit**: in the guard's matcher and tool list, and in no cmds file. Not checked whether 2.1.347 still exposes it.
- **`/proc/self/root/…` and `/proc/self/cwd/…` magic-link spellings**: probably DENIED-B by call-path resolution; no run tried them.
- **Auto mode with a live classifier** on the bare-host gap: out of reach for a fake API (`:67`).
- **TUI ordering** of a hook `ask` against DENIED-B calls: left to the manual steps (`:165`).
- **A later Claude Code release**: every result is 2.1.347. The doc now states the no-deny consequence (`:190`).

Because of these, neither native deny's sufficiency nor the guard's HARD tier appears as an Endorsement Claim.

## Endorsement Claims

- **Claim:** The harness, results and guard are byte-identical to what pass 2 reviewed, so pass 1's containment endorsements and Stage 2.5's executed confirmations still apply: sessions run under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` in `T`, substitution is argv-only, fixtures and symlink targets stay under `T`, and the trap removes only `T`.
  **Location:** `runs/edit-deny-probe-2026-12-15/`, `hooks/`
  **Evidence:** executed
  **Verified:** `git diff --stat f19a5334 47f4152d -- runs/ hooks/` and `git diff --stat main...HEAD -- hooks/` both print nothing.
  **Not verified:** whether Claude Code 2.1.347 reads a path neither variable sets (system managed settings under `/etc`), carried from pass 1.

- **Claim:** 368b6af2's rewrites of the `[2]`/`[3]` "If it's wrong" cells and of the E3 guard column for the `..` and relative rows match the guard's behaviour on the folded path the hook receives.
  **Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140`, `:147-148`, `:190-191`
  **Evidence:** read-static (doc against guard `classify_path` `:385-422` and pass 2's executed raw/folded runs)
  **Verified:** each cell's text against `classify_path`'s `hard` return for a `..`-free path under `CONFIG_DIR`, and `results/hook-logs.txt`'s folded paths.
  **Not verified:** a re-run on the current HEAD; pass 2's execution was at f19a5334, and the guard is unchanged since.

- **Claim:** The Limits sentence on the symlinked config dir (`:69`) quotes pass 2's scratch execution accurately: the guard denied Writes to the real paths, and native deny's behaviour there is stated as unknown.
  **Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
  **Evidence:** read-static (against pass 2's report text)
  **Verified:** the wording of both sentences against pass 2's Finding 2 body.
  **Not verified:** pass 2's `guard-probe.sh` re-run; the scratch file is not in the repo.

- **Withdrawn:** pass 2's Endorsement 2 ("the unpinned host taint dir … can change a SOFT-tier ask … but not any HARD-tier row"). That holds for the marker's contents but not for an error reading it (Finding 1).

## Primitive sweep

The harness is unchanged since pass 2 (empty diff), so the dispositions carry over. The table is repeated so the sweep can be audited at this commit. This pass's own probes ran only in its scratch dir and are not in scope.

Primitive: recursive delete (`rm -rf`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:33` (trap) | S3 `T` | `mktemp -d` success, `cd /`, `--` | cleared |
| `run-probe.sh.txt:41` | S1 `NAME` | none | pass-1 Finding 5, out of scope (constraints S1), Won't-Fix (rubric C2) |
| doc `:170` step 1 (`mktemp -d`, `cd … \|\| exit 1`) | S3 | abort on failure | cleared (creates, deletes nothing) |

Primitive: symlink creation
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `fixtures.py.txt:36-38` `link()` and its callers `:49-55`, `:69-71`, `:77-78`, `:81`, `:85`, `:87-88` | S3 | `CFG inside T` check `:21` | cleared: every target derives from `T` |

Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:66` `python3 fakeapi.py` (binds `127.0.0.1`, `fakeapi.py.txt:132`) | S3 | argv, charset | cleared |
| `run-probe.sh.txt:79-85` TTY `claude` | S2/S3 | `env -i`, argv, `MODEARGS` case-validated | cleared |
| `run-probe.sh.txt:89-99` `-p` `claude` via `driver.py` | S2/S3 | `env -i`, argv | cleared |
| `driver.py.txt:23` `subprocess.Popen(argv)` | S4 | list form, no shell | cleared |
| hook commands `mksettings.py.txt:28`, `:38` | S2 via env | quoted env expansion, charset-checked | cleared |
| stub `stubbin/bash` `run-probe.sh.txt:59-64` | S4 | quoted heredoc; P0 canary | cleared |
| `run-probe.sh.txt:73` `git init -q .` | S3 | `cd … \|\| exit 1` | cleared |
| `run-all.sh.txt:14`, `:45` `claude --version` | S2 (operator env) | none needed (prints a version, reads no `T`) | cleared |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:48-49`, `:56-57` | S3/S4 | relative to `T` after `cd "$T"` | cleared |
| `run-probe.sh.txt:51` `cp QPP_PROJECT_TPL` | S2 | `--`; destination in `T` | cleared |
| `run-probe.sh.txt:58`, `:102-105` (`OUT`) | S1 `NAME` | none on `NAME` | pass-1 Finding 5 |
| `mksettings.py.txt:45` | S4 | operator's own dir | cleared |
| `fixtures.py.txt:30-33` `put()` | S3 | `:21` | cleared |
| `hook-decide.sh.txt:6`, stub `:62` | S3 via env | inside `T` | cleared |
| `fakeapi.py.txt:24`, `:133-135`; `driver.py.txt:19` | S3 | inside `T` | cleared |
| `run-all.sh.txt:12` `mkdir -p ../tmp` | operator cwd | relative to the harness copy | cleared (doc `:61` says to run from a copy) |

Primitive: filesystem stat of a shared host path (engaged by Finding 1; outside the diff, listed for the reader)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:528` `(TAINT_DIR / sid).exists()` | S6 | `sid` charset-stripped; no `try` | Finding 1 (raises before HARD decision) |
| `hooks/guard-trusted-writes.py:557`, `:608` `fetch_summary(TAINT_DIR / sid)` | S6 | reached only on SOFT + tainted | cleared for HARD (after the tier decision); not analysed further |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `:68` inverts the guard's order; an unreadable taint dir makes the guard exit 1 before its HARD deny (file tools and Bash), which `:14`/`:195` rely on | Medium | B5, B6 | `research-…md:68,14,195`; guard `:528` | High (mechanism) / Medium (reach) |
| 2 | Bare-host gap framing omits that Bash writes the same checkout file ungated | Low | B6 | `research-…md:160,183,195` | High |
| 3 | S1 bullet "exists only in a legacy layout" not qualified like `:183`/`:193` | Low | B6 | `research-…md:194` | Medium |

## Overall Assessment

The harness is unchanged and stays contained. Every write lands in a fresh `mktemp -d`, the real binary runs under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, and the fake API binds loopback. 368b6af2 fixed all five pass-2 findings soundly. The `[2]`/`[3]` cells now say "no deny at all" and what follows from it. The E3 guard column marks the inferred cells and shows the `..` and relative rows deferring. The three unprobed linked layouts are named in Limits and in [2]'s cost. The detector precondition names its call site and the H1 copy. The options table is now a fair statement of the residual risk of each pick, apart from two omissions (Findings 2 and 3). 368b6af2 introduced one new inaccuracy, and it is the most important item. The Limits sentence on taint state (Finding 1) reverses the guard's order. It came from pass 2's own endorsement, which I withdraw. Behind it is a real fail-open in the guard: an unreadable taint dir makes it exit 1 before any HARD decision, on the file-tool tier the doc relies on for the bare-host gap and on the Bash tier that is the only gate for Bash writes in every layout. That is a pre-existing guard defect, not a change on this branch, so it does not block a research-only merge. The owner should still see it before answering the question, and it deserves its own roadmap item whatever they pick. The fix is to move the stat below the HARD branches or fail closed on its error. Within the code paths read, no finding rises above Medium. All endorsement claims are scoped, with their `Not verified` hops named.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md (overwrite), structured per the security-reviewer skill.
- Answered: yes. I re-checked pass 2's five findings against 368b6af2 (all fixed) and re-assessed the options table and the doc's security conclusions. I checked 368b6af2 for new inaccuracies and found one: Finding 1, with the Stage-1 fact-check. I ran the real guard hermetically in scratch to settle the taint-ordering claim, extended it to the Bash tier, and checked the Bash route to the bare checkout path. Harness containment is unchanged (empty diff).
- Out of scope: hostile-input harness paths (`NAME`, out of scope under constraints S1); a hostile second user pre-creating the taint dir (out of scope under constraints S1; the honest shared-host case stays in scope); the review records under `docs/reviews/`.
- Escalate: Finding 1 should travel with the owner question, and its guard fix should be filed as its own roadmap item (an enforcement-file change needing `Live-verified:`). Rubric C15's "Fixed" note repeats the inverted claim and should be reopened.
- Decisions I made: rated Finding 1 Medium under the floor rule. The mechanism is executed and reachable through honest conditions (a shared host, or a misconfigured taint dir), and how likely it is belongs in Confidence. Rated Finding 2 Low, not Medium, because it reports a gap the guide already records and adds no new mechanism; the finding is the decision doc leaving it out. Withdrew pass 2's Endorsement 2 instead of leaving it standing in the record.
