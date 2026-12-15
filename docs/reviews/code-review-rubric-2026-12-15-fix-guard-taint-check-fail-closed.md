Commit: 2f46b863
Loop-pass short-circuit: used at 2f46b863
Fact-check runs: 1
# Code Review Rubric

**Scope:** `fix/guard-taint-check-fail-closed`, pass 1 (`--loop-pass`), full branch `main...2f46b863` (no canonical rubric existed) | **Reviewed:** 2026-12-15 | **Status: 🔴 DOES NOT PASS** — 1 red item(s) unresolved at review; fixed since (pass 2 re-checks)

Pass 1 short-circuited at fact-check on R1 (behavioral Incorrect); the security critic still ran because the diff touches an enforcement file (`hooks/guard-trusted-writes.py`). Reports: `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (k=1), `docs/reviews/security-review-2026-12-15-guard-taint-check-fail-closed.md`.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The excepthook's deny reason reports the innermost traceback frame's line (`traceback.extract_tb(tb)[-1].lineno`), usually a stdlib file, as "guard-trusted-writes.py hit an error at line N"; with the suite's own trigger it says line 401 (`posixpath.py`), not `:274` (`CONFIG_DIR = config_dir()`) | Correctness | Incorrect (high), behavioral | Fact-check (claim 12b) | `hooks/guard-trusted-writes.py:139` | for-author | — | ✅ Fixed (pass-1 fix commit) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `json.load` raising `RecursionError` (or `MemoryError`) on deeply nested, well-formed stdin is caught by `except Exception: defer()`, so a HARD-tier Bash write with a 100 000-deep extra key defers (`hooks/guard-trusted-writes.py:599-602`); pre-existing, but criterion 3's error class | Security | Medium | security-reviewer (finding 1) | for-author | — | ✅ Fixed (pass-1 fix commit) | — |
| A2 | Research doc error-class row says a failed print in `emit()` reaches the excepthook and `os._exit(2)`; measured: closed stdout exits 0 with no output, broken pipe exits 120 (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:112`) | Docs (claim about code) | Incorrect (high), doc | Fact-check (claim 5) | for-author | — | ✅ Fixed (pass-1 fix commit) | — |
| A3 | Research doc says "Malformed stdin defers … Unchanged"; when module-level setup raises, the excepthook denies every call, malformed stdin included (`…fail-closed.md:37`) | Docs (claim about code) | Mostly Accurate | Fact-check (claim 3) | for-author | — | ✅ Fixed (pass-1 fix commit) | — |
| A4 | Guide says only `bypassPermissions` lets a write to a linked hook's checkout path through without the guard; an `allow` hook does too, and NotebookEdit has no gate there (`guides/bare-host-hook-wiring.md:109-112`) | Docs | Mostly Accurate | Fact-check (claim 7a) | for-author | Row 2026-11-26 (NotebookEdit, Defer) — inherited | ✅ Fixed (pass-1 fix commit) | — |
| A5 | Commit 2f46b863's message says "only per-file hook links are guard-only"; three linked layouts (whole config dir linked, linked `settings*.json`, linked `~/CLAUDE.md`) were never probed; the hook header's "most of these" keeps the hedge | Docs (commit message) | Mostly Accurate | Fact-check (claim 18) | for-author | — | ✅ Fixed (pass-1 fix commit) | Corrected in the pass-1 fix commit's message and the research doc's Review-fix loop section; 2f46b863 is not rewritten (only-add-commits rule) |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc error-class table line numbers are 3 low (`:597`→`:600`, `:229`→`:232`, …) | Fact-check (claim 4) | Mostly Accurate (loop record, stale line numbers) | for-author | — | Fixed |
| C2 | Excepthook reason keeps control/bidi characters from the exception text (`:140`); JSON is safe (json.dumps), but ESC/RLO reach the UI; `_clean()` strips these elsewhere | security-reviewer (finding 2) | Informational | for-author | — | Fixed |
| C3 | Taint states the guard cannot know still read as untainted: relative `CC_WEB_TAINT_DIR` with a deleted cwd, empty `CC_WEB_TAINT_DIR`, empty `session_id` (`:229-235`); pre-existing | security-reviewer (finding 3) | Informational | for-author | — | Deferred — revisit if a shipped script sets `CC_WEB_TAINT_DIR` or the marker moves (research doc, Review-fix loop) |
| C4 | Excepthook reason says "and retry"; every named cause is fixed outside the session, so it invites a retry loop | security-reviewer (finding 4) | Informational | for-author | Row 2026-11-26 C6 (uncaught exception → design call, Defer) — this branch makes that call | Fixed |
| C5 | Live-verified trailer cannot be re-checked in the review sandbox (needs the live `claude`); it matches `runs/guard-taint-check-2026-12-15/results/live.txt` on every point | Fact-check (claim 19) | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | Any uncaught exception in the guard exits 1 (`:505` at f79dcd92), C6 | 🟢 Consider → Defer | "a design call" | Departed from: this branch makes the call (excepthook denies), as the brief's H2 criterion asks; see C4 |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | NotebookEdit not in the hook's matcher | 🟢 Consider → Defer | outside the hook file | Inherited; brief keeps it out of scope; noted in A4 |
| `answers-2026-09-20` / 2026-09-21 | N2 / A8: Bash write shapes and WRITE_PRIMITIVE commands not recognised | 🟡 → Defer | pre-existing | Inherited — not re-flagged |

---

## ✅ Confirmed Good

Terminal-pass output; none recorded on this loop pass (Stage 2.5 skipped on `--loop-pass`; the security critic's routed endorsements stay pending execution verification).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 12b Incorrect, behavioral |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 12b Incorrect, behavioral |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py:137-153` | R1, C2, C4 | distinct defects: line attribution, character stripping and wording are three independent fixes in the same function |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
