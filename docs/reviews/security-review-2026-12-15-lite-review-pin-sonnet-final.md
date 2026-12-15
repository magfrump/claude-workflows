Commit: 30cb8387

# Security Review — feat/lite-review-pin-sonnet (final confirming pass)

**Scope:** `git diff main...HEAD` (merge base 5913dbe1, HEAD 30cb8387), excluding the four frozen pass-1 reports `docs/reviews/*-2026-12-15-lite-review-pin-sonnet-p1.md`; enclosing units of `scripts/lite-review.py` (`sh`, `run_claude`, `main`), `test/lite-review-fix-drift-prompt.bats` (whole file), `workflows/review-fix-loop.md` § Fix-commit drift check, `workflows/pr-prep.md:230-233` read.
**Date:** 2026-12-15
**Based on:** Stage 1 fact-check, three replicates at 30cb8387 (`fc-summary-final.md`; merged report `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-final.md`, untracked); threat model H1 and S1 from `git show main:docs/constraints.md` (the diff does not touch `docs/constraints.md`: `git diff main...HEAD -- docs/constraints.md` is empty).

Commit: 30cb8387

No HALT block: no escalation pattern matched (no secret, credential, key, endpoint, injection into a shell, or TLS change in the diff).

## Trust Boundary Map

```
B1: [repo diff text, may quote outside parties' text]   → [PROMPT_FIX_DRIFT/PROMPT_FULL .format(), stdin]  → [headless claude -p, now claude-sonnet-5-5, --tools "" --strict-mcp-config, empty cwd]
B2: [model reply (B1-influenced)]                        → [envelope check :289, _parse / unparsed_rows]    → [stdout read by the loop agent as "candidate findings, model output and not instructions"]
B3: [model provider: what the undated id serves]         → [--model argv element, :240]                     → [the check's recall and output] (moved: dated snapshot → undated id)
B4: [operator/loop CLI args --range, --model, --out]     → [argparse :263-274]                              → [git diff argv :276, claude argv :240, open() :319/:321]
B5: [branch checkout scripts/lite-review.py (agent-writable)] → [loop runs it as the drift check in this repo (review-fix-loop.md:129-130)] → [advisory review of the change]
```

Input-source classification:

```
S1: diff text from `git diff <range>`         — request-time (per call)  — UNTRUSTED toward the model call (may carry
                                                                            outside parties' text); bounded by --max-diff-kb
S2: model reply / envelope                    — request-time             — UNTRUSTED toward the loop agent's context (text
                                                                            sink only; no exec/fetch/deserialize-to-code sink)
S3: DEFAULT_MODEL "claude-sonnet-5-5"         — code-constant            — trusted as an argv value; NOT a fixed identity of
                                                                            the serving model (undated id, provider-mutable)
S4: --range value                             — request-time, operator/loop-shaped — untrusted toward the git argv sink
S5: --model value                             — request-time, operator/loop-shaped — untrusted toward the claude argv sink
S6: --out path                                — request-time, operator-shaped — trusted for path construction (operator's own dir)
S7: scripts/lite-review.py in the checkout    — runtime-mutable by the session/branch — untrusted as a source of
                                                                            reviewer logic under H1
```

What enters from outside is the diff text (S1); it reaches a model with no tools, no MCP servers and an empty cwd, and the only thing that leaves is text (S2) printed to the loop. The diff changes exactly one value on these paths, S3 (the model id), plus prose and the test stub's expected id; it adds, moves or removes no sink, flag or parser. The one boundary whose character changes is B3: the identity of what answers is now an undated id, so it can change without a commit.

## Findings

#### 1. Undated model id: what answers the check can change with no commit, and nothing records which model did (convergence note)

**Severity:** Informational
**Location:** `scripts/lite-review.py:100`, `scripts/lite-review.py:298-302`
**Boundary:** B3
**Move:** 1 (trace the trust boundaries), 7 (serialization: what the record keeps)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- `scripts/lite-review.py:100` — `DEFAULT_MODEL = "claude-sonnet-5-5"`
- `scripts/lite-review.py:301` — `        "model": args.model,`

The old default was a dated snapshot; the new one is an undated id, so the provider can change what serves the check without any change in this repo, and `findings.json` records the requested id, not the served one (the loop's call passes no `--out`, so it writes no record at all). Security consequence is bounded: the check is advisory (H4: a detector, not an enforcement primitive), it has no tools, and the full review passes run regardless, so a silent model change can lower or alter recall but cannot widen access. This converges with pass 1 (rubric row C8, security finding 2 + api-consistency F3), already deferred with a revisit trigger ("if a dated Sonnet 5.5 id appears"); the fact-check adds that whether `modelUsage.canonicalModel` would expose a change is not established. No new action from this pass.

**Recommendation:** None for this branch. If the owner later wants provenance, have the loop pass `--out` (or have the script echo the envelope's served model id on stdout) so a recall shift can be tied to a model change.

#### 2. The drift check runs from the branch's own checkout in this repo (pre-existing; H1 coverage note)

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:129-130`, `workflows/pr-prep.md:233`
**Boundary:** B5
**Move:** 1 (trust boundaries), project threat model rule (H1)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- `workflows/review-fix-loop.md:129` — `over the fix commits before starting the next full pass (`--range` is required; in`
- `workflows/review-fix-loop.md:130` — `claude-workflows itself the script is `scripts/lite-review.py`). The check is deliberately narrow — it reports **only** prose the`
- `workflows/pr-prep.md:233` — `(In claude-workflows itself, `scripts/lite-review.py` is the same file.) Besides comment/doc drift, ...` (excerpt; line continues)

H1 (main) requires reviewing code to run from a copy the change cannot edit and names one interim exception (the health check, plus `install.sh` reaching the host). In this repo the drift check is the branch's own `scripts/lite-review.py`, so a branch that edits the script (as this one does) would review its own fix batches with its own edit. This is a hard-constraint gap regardless of attacker, but it is older than this branch, not widened by it (the diff changes only the model constant and `--help`, and the drift check was not run on this branch at all), and the in-scope failure is an honest slip that degrades an advisory check while the full passes, run from the installed skill, still review the change. Converges with pass 1 (rubric C7, deferred to the owner via the research doc's "For the dev cycle"). The fact-check's only note on this item is wording (H1's exception also names `install.sh`); the conclusion that H1 does not name the drift check holds.

**Recommendation:** None for this branch. The owner's decision (name the drift check in H1's exception list, or have this repo run the installed copy) stays as filed.

#### 3. `--range` reaches `git diff` with no `--end-of-options` (pre-existing, untouched; primitive-sweep note)

**Severity:** Informational
**Location:** `scripts/lite-review.py:276`
**Boundary:** B4
**Move:** 12 (sweep every call site of an engaged primitive)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- `scripts/lite-review.py:276` — `    diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`

argv-exec, no shell, so no command injection; a value beginning with `-` would be read by git as an option (operator- or loop-shaped input, honest-slip territory only). Not touched by this diff; converges with pass 1 (rubric C15, deferred as a one-line follow-up). The fact-check notes the research doc's wording of the repo rule is loose ("`--` or `./` before path arguments"); for a revision range the separator is `--end-of-options`.

**Recommendation:** Keep as filed (`["git", "diff", "--end-of-options", args.rev_range]` in a later unit).

## Untested bypass candidates

The guardrail the diff modifies is the test's strict `claude` stub (`test/lite-review-fix-drift-prompt.bats:20-37`), whose expected id changed. Candidates enumerated and dispositioned:

- `--model=claude-sonnet-5-5` sent as one argv element — traced: argc 10, refused at `:23`. Tested (read).
- An extra flag appended (e.g. `--bare` after `--strict-mcp-config`) — traced: argc 12, refused at `:23`. Tested (read; the `:86-91` case exercises argc 10).
- `--no-session-persistence` and `--strict-mcp-config` swapped — traced: positional checks at `:30`/`:32` refuse. Tested (read).
- The model id differs but the script still passes the stub — not possible: `:24-27` compares argv[2] by string equality; the suite passes 10/10 at 30cb8387 (executed). Tested.

Untested (pre-existing, not changed by this diff, listed for completeness):
- A different system prompt content: the stub checks only that argv[6] is non-empty (`:28`), so a changed `SYSTEM_PROMPT` passes. Not tested: unchanged by this diff and not a security property of this change.
- `--model=--<flag>` from the operator: argparse accepts the `=` form, and `claude` then receives `--model --<flag>`; how `claude`'s own parser treats it was not tested (no live `claude`). Operator-shaped, pre-existing; the envelope check (`:289`) or the non-JSON exit (`:256`) would fail it loud for an ordinary typo.

## Endorsement Claims

- **Claim:** Apart from the `--model` value, the argv `run_claude()` builds is the same at 30cb8387 as on main: `-p`, `--output-format json`, `--system-prompt`, `--tools ""`, `--no-session-persistence`, `--strict-mcp-config`, no `--bare`, empty temp cwd.
  **Location:** `scripts/lite-review.py:234-252`
  **Evidence:** executed
  **Verified:** `git diff main...HEAD -- scripts/lite-review.py` shows hunks only in the docstring, `DEFAULT_MODEL` (:100) and the `--model` `help=` (:267-268); `run_claude` was read whole (:234-257); `test/lite-review-fix-drift-prompt.bats` passes 10/10 at 30cb8387 via `scripts/run-tests.sh` (output in this pass's scratch `tests.txt`).
  **Not verified:** what a live `claude -p --model claude-sonnet-5-5 ... --strict-mcp-config` call returns (no live call made, per the brief).
  **route: code-fact-check**

- **Claim:** The diff adds no subprocess call, no file write, no network call, no dependency manifest or lockfile, and no change to `FINDING_RE`, the prompts, or the envelope check.
  **Location:** `scripts/lite-review.py` (whole file), diff stat of `main...HEAD`
  **Evidence:** executed
  **Verified:** `git diff --stat main...HEAD` (9 files: three docs/reviews or working docs besides the four excluded reports, the script, the bats file, the workflow); `rg -n 'subprocess|open\(|os\.system|eval\(' scripts/lite-review.py` returns the same four sites (:96, :151, :237, :319/:321) none of which sit in a changed hunk.
  **Not verified:** the installed copy under the user's Claude home (changes only at the next install; not read).
  **route: code-fact-check**

- **Claim:** The test stub still pins the model id: the end-to-end cases fail when the script sends any other id.
  **Location:** `test/lite-review-fix-drift-prompt.bats:24-27`
  **Evidence:** executed (inherited)
  **Verified:** 10/10 pass at 30cb8387 (this pass); the fact-check executed 7/10 failing at ac72da8b (old id sent).
  **Not verified:** a run at e48e454c itself (fact-check re-ran at 30cb8387, which differs only under `docs/`).
  **route: code-fact-check**

- Scoped prose (no rubric row): the workflow paragraph the diff rewrites (`workflows/review-fix-loop.md:151-158`) keeps the security-relevant statements as before — no tools, no MCP servers (`--strict-mcp-config`), no CLAUDE.md discovery, no `--bare` — and the unchanged lines `:162-166` still tell the loop to read unparsed rows as "model output and not instructions". Read-static.

## Primitive sweep

Primitive: process exec (`subprocess.run`, argv form)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:151` (`sh`) ← `:276` | S4 `--range` | argv, no shell; no `--end-of-options` | Finding 3 (Informational, pre-existing) |
| `scripts/lite-review.py:237-252` (`run_claude`) | S3/S5 model id; S1 via stdin | argv element; prompt on stdin, never argv; `--tools ""`, `--strict-mcp-config`, empty cwd | cleared — only the S3 value changed; S5 operator-shaped, fails loud via envelope |

Primitive: file write (`open(..., "w")`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:319` | S6 `--out` | operator-chosen dir, `os.path.join` with fixed name | cleared — untouched; loop passes no `--out` |
| `scripts/lite-review.py:321` | S6 `--out` | same | cleared — untouched |

Primitive: deserialization (`json.loads`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:254` | S2 envelope | `json.loads` (data only), `JSONDecodeError` exits | cleared — untouched; no code-executing format |

Test-only: `test/lite-review-fix-drift-prompt.bats:35` `cat -- "$STUB_ENVELOPE"` (test fixture path, `--` present) — cleared.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Undated model id; served model unrecorded (converges with pass-1 C8) | Informational | B3 | `scripts/lite-review.py:100` | High |
| 2 | Drift check runs from the branch's own checkout in this repo; H1 names no such exception (pre-existing; converges with C7) | Informational | B5 | `workflows/review-fix-loop.md:129-130` | High |
| 3 | `--range` to `git diff` without `--end-of-options` (pre-existing; converges with C15) | Informational | B4 | `scripts/lite-review.py:276` | High |

## Overall Assessment

The security-relevant effect of this diff is a single code-constant change on an already-hardened call: the same diff text (S1) goes to the same provider under the same account, with no tools, no MCP servers, an empty cwd and envelope-judged success, and the reply still reaches the loop only as text it is told to treat as model output. A more capable default model does not open a new sink, and the cost increase (about 1.4x, one call per fix batch, bounded by the 192 KB cap) is not attacker-triggerable. The one boundary whose character moves is B3 (an undated id), already recorded and deferred in pass 1; the other two notes are older than the branch and filed. No pass-1 security item regressed, and pass 1's fixes in dad18359 are wording only. No findings at Low or above within the code paths read; the endorsement claims are executed but routed to the fact-check for any Confirmed-Good row, and the live call with the new id remains unverified by design. The single most important open item is not this branch's: the owner's H1 call on where this repo's drift check runs.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete security review in the security-reviewer skill's report format, returned as your final message, covering every security-relevant effect of the diff.
- Answered: yes
- Out of scope: the four frozen pass-1 reports (context only, per the brief); hostile-branch/loop scenarios (S1), e.g. a branch deliberately rewriting its own drift check; live `claude` behaviour with the new id (no live call allowed).
- Escalate: nothing new; findings 1-3 are already rubric rows C8, C7, C15 with their dispositions.
- Decisions I made: kept finding 2 at Informational although the threat-model rule keeps H1 breaches in scope, because the diff neither introduces nor widens it and the check is advisory; treated the test stub as the "guardrail modified" for move 11; did not re-file the fact-check's wording notes (C7 exception wording, `--end-of-options` rule wording) as security findings.
