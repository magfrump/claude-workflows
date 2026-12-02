# Security Review — docs/size-cap-excludes-generated-output (pass 1)

**Scope:** branch diff `git diff main...HEAD` (6 files: workflows/pr-prep.md, guides/completion-signals.md, guides/pr-prep-quick-ref.md, skills/code-review/references/chat-synthesis.md, test/pr-prep-size-gate.bats, docs/working/research-2026-12-01-size-cap-excludes-generated-output.md)
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass1.md (Stage 1, k=1)
Commit: a1d52f7ad40531cef4600f1df82aa0e9b4efd056

Threat model: `docs/constraints.md` as on main (H1, S1, as pasted in the brief). The diff does not touch `docs/constraints.md`.

## Trust Boundary Map

```
B1: [unit branch tree + .gitattributes in the agent-writable checkout] → [step 1a `git diff --numstat` pathspec count] → [size-gate decision: split / proceed / waive]
B2: [paths under runs/ and test/skills/*/output/ (new exclusion)]      → [step 1a exclude pathspecs (new)]                → [lines dropped from the cap count] (new)
B3: [workflows/pr-prep.md count line (repo file)]                      → [test/pr-prep-size-gate.bats grep + `bash -- count.sh`] → [process exec inside BATS_TEST_TMPDIR scratch repo] (new)
```

Input-source classification:

```
S1: unit's changed paths/contents      — request-time (per unit)  — UNTRUSTED for gate logic (H1: input, not logic);
                                                                     trusted as data for the size count itself
S2: .gitattributes in the checkout     — runtime-mutable (unit-writable) — UNTRUSTED toward gate logic (H1);
                                                                     planted-attribute abuse is out of scope (S1)
S3: step 1a pathspec list in pr-prep.md — deploy-time (doc on main; branch copy during the unit) — trusted as gate
                                                                     definition once merged; the branch copy is
                                                                     change-editable (Q-149 [2] interim class)
S4: COUNT_CMD read by the bats test     — repo file content (S3)  — trusted for exec under the Q-149 [2] interim
                                                                     exception (health check runs the change's test/)
S5: BATS_TEST_TMPDIR / scratch repo     — code-constant (bats-provided) — trusted (all sinks)
```

The diff adds no runtime code path; it changes the documented size-cap pathspec (B2) and adds a test that executes the documented line in a scratch repo (B3). The trust assumption it makes is that `runs/` and `test/skills/*/output/` contain only generated or run-record content, so their lines need not count toward the review-size cap. That cap controls review size, not what review covers (override-log row 2026-09-28, review/q085).

## Findings

#### 1. The `runs/` exclusion drops host-executed, credential-handling harness scripts from the count, which the doc calls "small"

**Severity:** Informational
**Location:** `workflows/pr-prep.md:86`, `workflows/pr-prep.md:91`
**Boundary:** B2
**Move:** #1 (trace trust boundaries), #11 (guardrail bypass enumeration)
**Confidence:** High
**Legibility-target:** the step 1a sentence a future reader uses to decide whether code under `runs/` is "just data"

**Evidence:** `` `runs/` (review-arm and cross-model run data, with the small harness scripts that produced it) `` and `':(top,exclude)runs/'`

`runs/` holds 24 tracked code files (`.sh/.py/.mjs/.js/.ts/.tsx/.bash`), about 1,590 lines per the fact-check (Claim 5b), including scripts the owner runs on the host, e.g. `runs/review-arms/e7-fable-3x/run-host.sh` ("RUN FROM THE HOST (WSL terminal)") and `runs/review-arms/e7-fable-3x/debug-auth-host.sh`. Under the new pathspec, a unit that adds or grows such a script counts 0 for those lines. This does not remove review: the review-fix loop still reads the whole diff, and the cap is a review-size control, not a security boundary (the q085 Won't-Fix row reasons the same way about `docs/`). Its revisit trigger was "code that runs is added under docs/", and `runs/` already holds code that runs, on the host. The doc's word "small" (and the research doc's "under 900 lines", refuted by fact-check Claim 5b) understates this. A reader could then treat `runs/` as inert data when deciding where host-run code may live. No concrete mechanism breaks a security property, and a hostile placement is out of scope (constraints S1), so the severity is Informational.

**Recommendation:** Reword the step 1a sentence to say plainly that `runs/` includes host-run harness scripts and corpus fixtures that the cap does not count but review still covers, and drop "small". Optionally, add a revisit line like q085's: "revisit if shipped or installed code is placed under `runs/`".

#### 2. Pre-existing: a `.gitattributes` `-diff`/`binary` marking zeroes a path's count (out of scope (constraints S1))

**Severity:** Informational
**Location:** `workflows/pr-prep.md:91` (unchanged mechanism, pre-dates this diff)
**Boundary:** B1
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** step 1a's "binary files count 0" sentence

**Evidence:** `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ...` together with step 1a's own sentence `binary files count 0`

Probe: in a scratch repo, a unit that adds `scripts/** -diff` to `.gitattributes` plus a 50-line `scripts/y.sh` printed `1`, so only the attributes line counted. The old command behaves the same way, so this diff does not introduce it. The diff also explicitly rejected the `attr:`-pathspec design (research option C) on H1 grounds, which avoids making attributes a deliberate source of gate logic. Reaching this needs planted attributes on code, so it is out of scope (constraints S1). It is recorded once, for completeness.

**Recommendation:** None required for this branch. If the cap ever becomes a mechanical gate (a script or hook), run the count with `--text`, or with attributes ignored, from a copy the unit cannot edit (H1).

## Untested bypass candidates

None. Every candidate below was executed against the doc's own count line (extracted with the test's `grep -F`) in a scratch repo under the sec scratch dir, which was removed afterwards:

| Candidate | Result |
|---|---|
| Move 100 lines of code from `scripts/` into `runs/` (rename) | counted 100: the deletion side still counts |
| `test/skills/a/b/output/n.sh` (two levels, should count) | counted: `glob` keeps `*` to one level |
| `sub/runs/r.sh` (non-root `runs/`) | counted: `:(top)` anchoring holds |
| `test/skills/a/output/deep/z.sh` (deeper under an excluded output/) | excluded, by design (`**`) |
| `.gitattributes` `-diff` on code paths | zeroes the count: Finding 2 (pre-existing, out of scope) |

## Endorsement Claims

- **Claim:** The new exclusions are anchored at the repository root, so a `runs/` or `output/` directory elsewhere in the tree still counts.
  **Location:** `workflows/pr-prep.md:91`
  **Evidence:** executed
  **Verified:** I ran the doc's count line against a scratch repo: `sub/runs/r.sh` (5 lines) and `test/skills/a/b/output/n.sh` (3 lines) counted, total 8. `bats test/pr-prep-size-gate.bats` passed 3/3 under `timeout`.
  **Not verified:** case-variant paths (`Runs/`) on a case-insensitive filesystem (core.ignorecase=true) checkout.
  **route: code-fact-check**

- **Claim:** Moving code into an excluded directory does not erase its count, because the deletion side at the old path is counted.
  **Location:** `workflows/pr-prep.md:91`
  **Evidence:** executed
  **Verified:** `git mv scripts/x.sh runs/x.sh` (100 lines) printed 100.
  **Not verified:** the review-fix loop's size re-check (`workflows/review-fix-loop.md`) running the same line after an iteration that only grows code inside `runs/`.

- **Claim:** The bats test runs the extracted doc line as a script file argument, with the working directory set to the per-test scratch repo, and does not splice it into a `bash -c` string.
  **Location:** `test/pr-prep-size-gate.bats:28-33`
  **Evidence:** read-static
  **Verified:** I read `run_count`, which uses `printf '%s\n' "$COUNT_CMD" > "$BATS_TEST_TMPDIR/count.sh"` and then `(cd "$REPO" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")`. Setup requires exactly one matching line.
  **Not verified:** whether `scripts/hermeticity-lint` and `scripts/confine-tests.sh` accept this test (it calls only `git`, `seq`, `grep` and `bash`).

## Primitive sweep

Primitive: process exec (shell execution of repo-sourced text)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/pr-prep-size-gate.bats:32` `bash -- count.sh` | S4 COUNT_CMD (from S3) | exactly-one-line check; cwd = S5 scratch repo; argv form, no `-c` | cleared: same trust as the test file itself (Q-149 [2] interim; S1 puts hostile doc edits out of scope) |
| `workflows/pr-prep.md:91` count line (run by the agent from prose) | S1/S2 unit tree | none needed; read-only `git diff` | cleared: read-only, and its attribute sensitivity is Finding 2 |

Primitive: path pathspec filtering (exclusion guard)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/pr-prep.md:91` `':(top,exclude)runs/'` | S1 | top-anchored | Finding 1 (scope of what is excluded) |
| `workflows/pr-prep.md:91` `':(top,exclude,glob)test/skills/*/output/**'` | S1 | `glob` magic, single-level `*` | cleared: executed. The single-level property is unpinned by the test (fact-check escalation), which is a test gap, not a security issue |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `runs/` exclusion drops host-run, credential-handling harness scripts from the cap count; doc calls them "small" | Informational | B2 | `workflows/pr-prep.md:86,91` | High |
| 2 | Pre-existing: `.gitattributes` `-diff` zeroes a path's count, out of scope (constraints S1) | Informational | B1 | `workflows/pr-prep.md:91` | High |

## Overall Assessment

This is a documentation change to a review-size control plus a hermetic test. It adds no new runtime trust boundary, and it deliberately avoids the H1-violating design, an attributes-driven exclusion. The executed endorsement claims hold. The bats test's exec of the doc line uses argv form inside the bats scratch dir. The one thing worth addressing is legibility: step 1a should say plainly that `runs/` contains host-executed harness scripts that the cap no longer counts, so nobody reads that directory as inert data. No findings within the code paths read rise above Informational; the one read-static endorsement claim (the test's exec shape) is scoped with its Not-verified hop named.

## Goal-Alignment Note

**User goal:** review branch docs/size-cap-excludes-generated-output before it merges.
**Alignment:** The diff matches its stated intent (Q-376 line B1): generated output and run data no longer count toward the cap, and real code units such as the board split still count in full. Nothing here weakens a security boundary. Finding 1 is a wording fix that keeps the exclusion's scope honest, and it lines up with fact-check Claims 5b and 20. Finding 2 is pre-existing and out of scope.
**Scope drift:** none.
