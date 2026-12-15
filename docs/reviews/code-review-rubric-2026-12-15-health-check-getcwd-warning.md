Commit: e0a384c2
Loop closed at e0a384c2
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** full branch `09be70c8..49977f32` (branch `test/health-check-getcwd-warning`; final pass: full branch `09be70c8..e0a384c2`, seven bats teardowns, one cc-isolated setup line, the research doc) | **Reviewed:** 2026-12-15, pass 1 (`--loop-pass`, k=1, at 49977f32) and the final confirming pass (k=3 fact-check at 40aa0f2c, security and performance critics and the Stage 2.5 submitted-claims check at e0a384c2) | **Status: 🟢 PASSES** — 0 red, 0 amber open; single-sample review; absence of findings is not an attestation

File named after the brief's stem, not the branch slug, so the build-loop gate counts it as this brief's own review file.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc's Project state line cites the brief for 110 lines at 09be70c8; the brief gives 110 only at cd05da1f (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:5`). | Docs | Mostly Accurate | Fact-check claim 1 | for-author | — | ✅ Fixed in 0a6fc9a9 | Now cites cd05da1f and says 09be70c8 changes no test file and the seven suites sum to 110. |
| A2 | cc-isolated-functions test 117 should be 118 (`research…:39`; the `cd "$SCAN_WS"` at `test/cc-isolated-functions.bats:1743` is in test 118). | Docs | Mostly Accurate | Fact-check claim 7 | for-author | — | ✅ Fixed in 0a6fc9a9 | 117 changed to 118. |
| A3 | "reads an absolute path, before and after the `cd`" is loose: the path is read before the `cd`, the result compared after (`research…:62`). | Docs | Mostly Accurate | Fact-check claim 12a | for-author | — | ✅ Fixed in 0a6fc9a9 | Reworded as the fact-check proposed. |
| A4 | "the changed lines are a `cd /` and comments" omits that cc-verify's one-line teardown was split across lines (`research…:74`). | Docs | Mostly Accurate | Fact-check claim 14b | for-author | — | ✅ Fixed in 0a6fc9a9 | The split is now named. |
| A5 | Pre-existing: cc-isolated-functions' `setup()` runs `pin_hermetic_git` and `source cc-isolated.sh` before `TEST_TMPDIR=$(mktemp -d)`; bats runs teardown after a failed setup, so teardown could `chmod -R` and `rm -rf` a `TEST_TMPDIR` the caller's shell exported (`test/cc-isolated-functions.bats:21-32`, `:68-76`). | Security | Medium (Low confidence) | security-reviewer F1 | for-author | — | ✅ Fixed in 9756087e | `TEST_TMPDIR=` is now setup's first line; suite alone 213 ok, 0 not ok. Final fact-check r1-r3 and Stage 2.5 claim 3 (executed): a caller's canary survives a failed setup. |
| A6 | The research doc's changed-lines list (`research…:76`) predates 9756087e and omits cc-isolated's `TEST_TMPDIR=`. | Docs | Stale | Fact-check final r1+r2+r3 | for-author | — | ✅ Fixed in e0a384c2 | The list now names the line and says the lint result predates it (lint re-run at e0a384c2: exit 0, 140 files). |
| A7 | The proposed guide line (`research…:92`) says the warning is "in every health-check log"; only in runs from a Claude Code shell. | Docs | Mostly Accurate | Fact-check final r3 | for-author | — | ✅ Fixed in e0a384c2 | Reworded as r3 proposed. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | With a relative TMPDIR, `cd /` makes teardown's `rm -rf` and bats' `rm -f "$BATS_OUT"` resolve against `/`: cleanup misses (leaks a temp dir), never widens; bats already fails a cd-ing test under a relative TMPDIR. Final pass adds: a failing test's output is lost, its verdict kept. | security-reviewer F2 (pass 1), F1 (final) | Informational | for-orchestrator-synthesis | — | Won't-Fix (fails closed; the health check uses an absolute TMPDIR; any fix belongs in the runner) |
| C2 | Performance endorsement "the rm guard's per-call work is unchanged by `cd /`" is Mostly Accurate: true of the script's own lines, but `cd /` also removes dash's failing startup getcwd call, which is the point of the change. | performance-reviewer (final), refuted in part by Stage 2.5 claim 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix (review-report wording, no branch change) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The seven suites print 110 getcwd lines at 09be70c8 and 0 at 49977f32, with unchanged ok/not-ok counts | ✅ Confirmed | Fact-check claims 3 and 13, Verified (executed): per-suite counts 37, 10, 2, 2, 5, 49, 5 at 09be70c8; 0 each at 49977f32; 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0 | code-fact-check p1 | for-orchestrator-synthesis |
| bats 1.8.2 runs `rm -f "$BATS_OUT"` after teardown in the test's process, and the rm guard is a `#!/bin/sh` script that prints the line from a deleted cwd | ✅ Confirmed | Fact-check claim 11, Verified (executed): `bats-exec-test:99`, `:108`, `:199`; probe with and without the guard on PATH | code-fact-check p1 | for-orchestrator-synthesis |

| `TEST_TMPDIR=` first in cc-isolated's setup leaves teardown an empty operand when setup fails before `mktemp`, and the six other suites assign their operand from `mktemp -d` before any fallible statement | ✅ Confirmed (narrowed: literal assignments only; computed-name assignments not ruled out) | Stage 2.5 claims 3 and 4, Verified (executed): canary exported by the caller survived a forced failure before `mktemp` in all seven suites; `test/cc-isolated-functions.bats:24` `  TEST_TMPDIR=` | code-fact-check submitted claims (security-reviewer endorsements) | for-orchestrator-synthesis |

Pass 1's routed endorsements were not verdicted (Stage 2.5 skips on `--loop-pass`); the final pass's three were (`docs/reviews/code-fact-check-submitted-claims-final-2026-12-15-health-check-getcwd-warning.md`).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public API surface touched (pass 1 and final pass) | `git diff --stat 09be70c8..e0a384c2 -- test docs/working`: seven `test/**/*.bats` files and one `docs/working/` file; no exported function, CLI flag, schema or config key |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/cc-isolated-functions.bats:68-76` | fact-check claim 12a (via its Evidence list), security F1 (A5) | distinct defects: 12a is research-doc wording; F1 is setup ordering, stated in full by itself |
| 2 (final) | `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76-92` | fact-check final claims 1 (A6) and 2 (A7) | distinct defects: one fact-check source only, two separate sentences; does not qualify (one source), logged for completeness |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
