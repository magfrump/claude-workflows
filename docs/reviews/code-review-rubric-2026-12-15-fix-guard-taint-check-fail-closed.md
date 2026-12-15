Commit: 7a0d3425
Loop-pass short-circuit: used at 2f46b863
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** `fix/guard-taint-check-fail-closed`, pass 1 (`--loop-pass`, full branch `main...2f46b863`) and pass 2 (`--loop-pass`, range `2f46b863..7a0d3425`, review records excluded) | **Reviewed:** 2026-12-15 | **Status: 🔴 DOES NOT PASS** — at pass 2's review, 1 red item (R2) unresolved; fixed since, re-checked by the final confirming pass

Pass 2 ran fact-check (k=1) and all three core critics (the loop's one short-circuit was used in pass 1); reports updated in place, plus `docs/reviews/performance-review-2026-12-15-guard-taint-check-fail-closed.md` and `docs/reviews/api-consistency-review-2026-12-15-guard-taint-check-fail-closed.md`. Pass 1 short-circuited at fact-check on R1 (behavioral Incorrect); the security critic still ran because the diff touches an enforcement file (`hooks/guard-trusted-writes.py`). Reports: `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (k=1), `docs/reviews/security-review-2026-12-15-guard-taint-check-fail-closed.md`.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The excepthook's deny reason reports the innermost traceback frame's line (`traceback.extract_tb(tb)[-1].lineno`), usually a stdlib file, as "guard-trusted-writes.py hit an error at line N"; with the suite's own trigger it says line 401 (`posixpath.py`), not `:274` (`CONFIG_DIR = config_dir()`) | Correctness | Incorrect (high), behavioral | Fact-check (claim 12b) | `hooks/guard-trusted-writes.py:139` | for-author | — | ✅ Fixed (7a0d3425) |
| R2 | Pass 1's new excepthook reason says every Bash, Edit and Write call will be refused until the cause is fixed outside the session; false for an error inside `main()` (one deeply nested payload, a closed stdin), which the same commit's A1 fix routes there | Correctness | Incorrect (high), behavioral; api Inconsistent | Fact-check (pass 2, claim 13b) + api-consistency-reviewer (finding 1) | `hooks/guard-trusted-writes.py:151-157` at 7a0d3425 | for-author | — | ✅ Fixed (pass-2 fix commit) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `json.load` raising `RecursionError` (or `MemoryError`) on deeply nested, well-formed stdin is caught by `except Exception: defer()`, so a HARD-tier Bash write with a 100 000-deep extra key defers (`hooks/guard-trusted-writes.py:599-602`); pre-existing, but criterion 3's error class | Security | Medium | security-reviewer (finding 1) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A2 | Research doc error-class row says a failed print in `emit()` reaches the excepthook and `os._exit(2)`; measured: closed stdout exits 0 with no output, broken pipe exits 120 (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:112`) | Docs (claim about code) | Incorrect (high), doc | Fact-check (claim 5) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A3 | Research doc says "Malformed stdin defers … Unchanged"; when module-level setup raises, the excepthook denies every call, malformed stdin included (`…fail-closed.md:37`) | Docs (claim about code) | Mostly Accurate | Fact-check (claim 3) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A4 | Guide says only `bypassPermissions` lets a write to a linked hook's checkout path through without the guard; an `allow` hook does too, and NotebookEdit has no gate there (`guides/bare-host-hook-wiring.md:109-112`) | Docs | Mostly Accurate | Fact-check (claim 7a) | for-author | Row 2026-11-26 (NotebookEdit, Defer) — inherited | ✅ Fixed (7a0d3425) | — |
| A6 | `json.load(sys.stdin)` decodes with the locale's codec: under `PYTHONIOENCODING=ascii` a valid HARD Bash payload with one non-ASCII character raises `UnicodeDecodeError` (a `ValueError`) and defers (`hooks/guard-trusted-writes.py:607-614` at 7a0d3425); pre-existing | Security | Medium | security-reviewer (pass 2, finding 1) | for-author | — | ✅ Fixed (pass-2 fix commit) | — |
| A5 | Commit 2f46b863's message says "only per-file hook links are guard-only"; three linked layouts (whole config dir linked, linked `settings*.json`, linked `~/CLAUDE.md`) were never probed; the hook header's "most of these" keeps the hedge | Docs (commit message) | Mostly Accurate | Fact-check (claim 18) | for-author | — | ✅ Fixed (7a0d3425) | Corrected in the pass-1 fix commit's message and the research doc's Review-fix loop section; 2f46b863 is not rewritten (only-add-commits rule) |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc error-class table line numbers are 3 low (`:597`→`:600`, `:229`→`:232`, …) | Fact-check (claim 4) | Mostly Accurate (loop record, stale line numbers) | for-author | — | Fixed |
| C2 | Excepthook reason keeps control/bidi characters from the exception text (`:140`); JSON is safe (json.dumps), but ESC/RLO reach the UI; `_clean()` strips these elsewhere | security-reviewer (finding 2) | Informational | for-author | — | Fixed |
| C3 | Taint states the guard cannot know still read as untainted: relative `CC_WEB_TAINT_DIR` with a deleted cwd, empty `CC_WEB_TAINT_DIR`, empty `session_id` (`:229-235`); pre-existing | security-reviewer (finding 3) | Informational | for-author | — | Deferred — revisit if a shipped script sets `CC_WEB_TAINT_DIR` or the marker moves (research doc, Review-fix loop) |
| C4 | Excepthook reason says "and retry"; every named cause is fixed outside the session, so it invites a retry loop | security-reviewer (finding 4) | Informational | for-author | Row 2026-11-26 C6 (uncaught exception → design call, Defer) — this branch makes that call | Fixed |
| C6 | The setup remedy's tool list leaves out MultiEdit (`:154`) | api-consistency-reviewer (pass 2, finding 2) | Minor | for-author | — | Fixed |
| C7 | `taint_state`'s error text keeps format characters; not run through `_clean()` (`:244-245`) | api-consistency-reviewer (pass 2, finding 3) | Minor | for-author | — | Fixed |
| C8 | Suite use case 5 and the research doc's invariant line do not say unreadable stdin now denies | api-consistency-reviewer (pass 2, finding 4) | Informational | for-author | — | Fixed |
| C9 | Remedy says "outside this session"; the other deny reasons say "outside Claude, in your own editor or shell" | api-consistency-reviewer (pass 2, finding 5) | Informational | for-author | — | Fixed |
| C10 | An integer literal past Python's 4300-digit limit raises `ValueError` and still defers a HARD payload | security-reviewer (pass 2, finding 2) | Informational | for-author | — | Won't-Fix — Claude Code's `JSON.stringify` cannot emit such a literal; recorded in the code comment at `main()` and the research doc's invariant line. Revisit if a hook input ever arrives from a source other than Claude Code |
| C11 | The excepthook filters the whole error text before cutting it to 300 characters (173 ms on a 1 MB message; cold path) | performance-reviewer (pass 2, finding 1) | Informational | for-author | — | Fixed |
| C12 | The deep-nesting case assumed the running Python raises `RecursionError` at depth 100000 (unchecked on 3.14) | performance-reviewer (pass 2, note) | Informational | for-author | — | Fixed |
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
| performance-reviewer | pass 1 only: loop-pass short-circuit (behavioral red confirmed) | fact-check claim 12b Incorrect, behavioral; ran in pass 2 |
| api-consistency-reviewer | pass 1 only: loop-pass short-circuit (behavioral red confirmed) | fact-check claim 12b Incorrect, behavioral; ran in pass 2 |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py:137-153` | R1, C2, C4 | distinct defects: line attribution, character stripping and wording are three independent fixes in the same function |
| 2 | `hooks/guard-trusted-writes.py:141-157` (7a0d3425) | R2 (fact-check 13b + api 1), C6, C9, C11 | distinct defects: R2 is the remedy's scope, C6/C9 its wording, C11 the filter's cost; one rewrite of the reason closes R2, C6 and C9 |
| 3 | `hooks/guard-trusted-writes.py:606-614` (7a0d3425) | A6, C10, C8 | distinct defects: codec (A6), int-digit limit (C10), contract text (C8) are separate exits from the same `except ValueError` |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
