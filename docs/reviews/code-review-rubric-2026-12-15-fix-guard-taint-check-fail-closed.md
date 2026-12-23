Commit: f86c1569
Loop-pass short-circuit: used at 2f46b863
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** `fix/guard-taint-check-fail-closed`: pass 1 (`--loop-pass`, full branch `main...2f46b863`), pass 2 (`--loop-pass`, `2f46b863..7a0d3425`), final confirming pass (no `--loop-pass`, full branch `main...f86c1569`, k=3, all three core critics, submitted-claims check); review records excluded | **Reviewed:** 2026-12-15 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation. (The final confirming pass found no red and 7 amber rows, A7-A13, all fixed in the commit after f86c1569 (with C13-C17 and C21) and not re-reviewed: iteration 3 of the 3-iteration cap.)

The final confirming pass ran fact-check k=3 (merged report plus `-r1`/`-r2`/`-r3`), the three core critics and the Stage 2.5 submitted-claims check (`docs/reviews/code-fact-check-submitted-claims-2026-12-15-fix-guard-taint-check-fail-closed.md`); it found no red. Pass 2 ran fact-check (k=1) and all three core critics (the loop's one short-circuit was used in pass 1); reports updated in place, plus `docs/reviews/performance-review-2026-12-15-guard-taint-check-fail-closed.md` and `docs/reviews/api-consistency-review-2026-12-15-guard-taint-check-fail-closed.md`. Pass 1 short-circuited at fact-check on R1 (behavioral Incorrect); the security critic still ran because the diff touches an enforcement file (`hooks/guard-trusted-writes.py`). Reports: `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (k=1), `docs/reviews/security-review-2026-12-15-guard-taint-check-fail-closed.md`.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The excepthook's deny reason reports the innermost traceback frame's line (`traceback.extract_tb(tb)[-1].lineno`), usually a stdlib file, as "guard-trusted-writes.py hit an error at line N"; with the suite's own trigger it says line 401 (`posixpath.py`), not `:274` (`CONFIG_DIR = config_dir()`) | Correctness | Incorrect (high), behavioral | Fact-check (claim 12b) | `hooks/guard-trusted-writes.py:139` | for-author | — | ✅ Fixed (7a0d3425) |
| R2 | Pass 1's new excepthook reason says every Bash, Edit and Write call will be refused until the cause is fixed outside the session; false for an error inside `main()` (one deeply nested payload, a closed stdin), which the same commit's A1 fix routes there | Correctness | Incorrect (high), behavioral; api Inconsistent | Fact-check (pass 2, claim 13b) + api-consistency-reviewer (finding 1) | `hooks/guard-trusted-writes.py:151-157` at 7a0d3425 | for-author | — | ✅ Fixed (f86c1569) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `json.load` raising `RecursionError` (or `MemoryError`) on deeply nested, well-formed stdin is caught by `except Exception: defer()`, so a HARD-tier Bash write with a 100 000-deep extra key defers (`hooks/guard-trusted-writes.py:599-602`); pre-existing, but criterion 3's error class | Security | Medium | security-reviewer (finding 1) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A2 | Research doc error-class row says a failed print in `emit()` reaches the excepthook and `os._exit(2)`; measured: closed stdout exits 0 with no output, broken pipe exits 120 (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:112`) | Docs (claim about code) | Incorrect (high), doc | Fact-check (claim 5) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A3 | Research doc says "Malformed stdin defers … Unchanged"; when module-level setup raises, the excepthook denies every call, malformed stdin included (`…fail-closed.md:37`) | Docs (claim about code) | Mostly Accurate | Fact-check (claim 3) | for-author | — | ✅ Fixed (7a0d3425) | — |
| A4 | Guide says only `bypassPermissions` lets a write to a linked hook's checkout path through without the guard; an `allow` hook does too, and NotebookEdit has no gate there (`guides/bare-host-hook-wiring.md:109-112`) | Docs | Mostly Accurate | Fact-check (claim 7a) | for-author | Row 2026-11-26 (NotebookEdit, Defer) — inherited | ✅ Fixed (7a0d3425) | — |
| A6 | `json.load(sys.stdin)` decodes with the locale's codec: under `PYTHONIOENCODING=ascii` a valid HARD Bash payload with one non-ASCII character raises `UnicodeDecodeError` (a `ValueError`) and defers (`hooks/guard-trusted-writes.py:607-614` at 7a0d3425); pre-existing | Security | Medium | security-reviewer (pass 2, finding 1) | for-author | — | ✅ Fixed (f86c1569) | — |
| A7 | Research doc said the Bash hooks write was refused by Claude Code itself "base and fixed alike"; `results/live.txt` shows HOOKDENY in the fixed runs, native refusal only in base runs (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:162`) | Docs (claim about live behaviour) | Incorrect (high), doc | Fact-check final (claim 1, r2) | for-author | — | ✅ Fixed (commit after f86c1569) | — |
| A8 | Hook header lists the link-resolution mechanism under "Measured on 2.1.347"; the mechanism is inferred, and "only gate" was measured for Write only (`hooks/guard-trusted-writes.py:42-48`) | Docs (code comment) | Mostly Accurate | Fact-check final (claim 2, r1+r2+r3) | for-author | — | ✅ Fixed (commit after f86c1569) | — |
| A9 | Guide states the inferred mechanism for the linked `CLAUDE.md` as fact, and the guard's second deny is itself inferred (`guides/bare-host-hook-wiring.md:114-117`) | Docs | Mostly Accurate | Fact-check final (claim 3, r1+r2+r3) | for-author | — | ✅ Fixed (commit after f86c1569) | — |
| A10 | `taint_state` docstring omits the empty-session-id branch, which also reads untainted (`:239-248`) | Docs (code comment) | Mostly Accurate | Fact-check final (claim 4, r2) | for-author | — | ✅ Fixed (commit after f86c1569) | — |
| A11 | SOFT ask on an unreadable taint state tells the user to make the taint dir readable, which cannot help a too-long session id or a file in the dir's place (`:263-266`) | Correctness (user-facing text) | Mostly Accurate; security Informational; api Minor | Fact-check final (claim 5, r2) + security-reviewer (final 2) + api-consistency-reviewer (final 1) | for-author | — | ✅ Fixed (commit after f86c1569) | — |
| A12 | Research doc R2 note "Fails on 7a0d3425" and f86c1569's "The two changed assertions fail on 7a0d3425": only the deep-nesting check and the new ASCII case fail there | Docs (test counts) | Mostly Accurate | Fact-check final (claim 7, r2+r3) | for-author | — | ✅ Fixed (commit after f86c1569) | Corrected in the research doc's Review-fix loop section; f86c1569's message is not rewritten (only-add-commits rule) |
| A13 | Commit 2f46b863's "naming the error and line" named a stdlib frame's line at that commit; 7a0d3425 fixed the code but its message corrects only the layouts sentence | Docs (commit message) | Mostly Accurate | Fact-check final (claim 8, r1+r2+r3) | for-author | — | ✅ Fixed (commit after f86c1569) | Recorded in the research doc (pass 1, R1) and the final fix commit's message; 2f46b863 is not rewritten |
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
| C13 | Research doc gave the guard as "about 700" lines; it was 722 at f86c1569 | Fact-check final (claim 6, r1+r3) | Mostly Accurate (loop record, number) | for-author | — | Fixed |
| C14 | `live-pass2.txt` is byte-identical to `live-pass1.txt` and names no guard revision, so it cannot show the f86c1569 tree ran; f86c1569's Live-verified trailer rests on it | Fact-check final (claim 9, r1+r2; r3 Verified) | Unverifiable | for-orchestrator-synthesis | — | Fixed — `results/live-final.txt` names the committed guard's git blob |
| C15 | `import traceback` at module level costs ~2.3 ms per gated call and, being imported before the excepthook exists, a shadowing `traceback.py` beside the hook made a HARD call exit 1 | performance-reviewer (final 1, Low) + security-reviewer (final 1, Informational; planting is out of scope under S1) | Low | for-author | — | Fixed — imported inside `_deny_uncaught` |
| C16 | The exit-2 fallback wrote nothing to stderr; the repo's other exit-2 hooks give a reason | api-consistency-reviewer (final 2) | Minor | for-author | — | Fixed |
| C17 | Suite use case 3 said SOFT asks only when tainted; the docstring also lists an unreadable taint state | api-consistency-reviewer (final 3) | Minor | for-author | — | Fixed |
| C18 | A raw non-UTF-8 byte or a UTF-8 BOM before the document raises `ValueError` and defers a HARD payload (with C10, one family) | security-reviewer (final 3) | Informational | for-author | — | Won't-Fix — Claude Code writes `JSON.stringify` output as UTF-8, which holds none of them; the `main()` comment now names all three. Revisit if hook input ever comes from another producer |
| C19 | The new reasons name the guard ("The trusted-policy write guard …"), a convention no earlier reason had | api-consistency-reviewer (final 4) | Informational | for-orchestrator-synthesis | — | Won't-Fix — reasons about the guard's own failure name it so the user knows which hook to fix; policy verdicts do not |
| C20 | The guide does not mention that a setup error (HOME, `CLAUDE_CONFIG_DIR`) now refuses every gated call | api-consistency-reviewer (final 5) | Informational | for-author | — | Deferred — the deny reason itself names the cause and the fix; revisit if a user reports the lockout without reading the reason |
| C21 | The per-call remedy ("a call with ordinary input is judged as usual") is chosen for any error with a `main` frame, so a bug in `main()` itself would get it falsely | Stage 2.5 submitted-claims check (claim 13) | Mostly Accurate | for-author | — | Fixed — the remedy now says that if every call is refused this way, the guard needs fixing outside Claude |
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

Backed by the Stage 2.5 submitted-claims check (`docs/reviews/code-fact-check-submitted-claims-2026-12-15-fix-guard-taint-check-fail-closed.md`, executed at f86c1569) and the final fact-check replicates.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| No taint read happens before any HARD branch decides | ✅ Confirmed | `soft_gate` is the only caller of `taint_state` and is called only at `:665` and `:715`, after every HARD emit/defer; with the taint dir unsearchable, HARD Bash writes to the hooks dir and `~/CLAUDE.md` deny, a `settings.json` Write defers to the deny rule, the `..` and relative spellings deny (executed; submitted claim 12; final fact-check r1-r3) | security-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |
| The SOFT ask on an unreadable taint state is reached on both SOFT branches and names the error | ✅ Confirmed | Bash (`:665`) and Write to a skill and a project `CLAUDE.md` (`:715`) ask on exit 0 naming PermissionError, ENAMETOOLONG and NotADirectoryError (executed; submitted claim 11). Scope: Edit/MultiEdit share the Write branch, not run separately; ELOOP not run | security-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |
| A deeply nested payload is denied with no depth-proportional cost | ✅ Confirmed | 100000-deep payload denied in 25.4 ms median vs 29.5 ms for an ordinary HARD call; the C parser stops at ~1000 levels (executed; submitted claim 15) | performance-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |
| Reading stdin as bytes costs the same as the base parse | ✅ Confirmed | parse line alone, ~10 MB payloads: medians within 1 ms and equal peak memory, old vs new (executed, medium confidence on a loaded host; submitted claim 14) | performance-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |

Narrowed: submitted claim 13 ("a `main()` error denies naming line 627") is Mostly accurate: the deny names the line where the error was raised (627 for the stdin parse; an injected fault at `:636` named 636). The per-call remedy was chosen for any `main` frame, which a bug in `main()` itself would make untrue; the remedy now says so (C21).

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
| 4 | `hooks/guard-trusted-writes.py:255-266` (f86c1569) | A10 (fact-check), A11 (fact-check + security + api) | distinct defects: docstring scope (A10) and ask remedy (A11); A11's three sources describe one defect, already one row |
| 5 | `hooks/guard-trusted-writes.py:122-173` (f86c1569) | C15 (performance + security), C16 (api) | distinct defects: import placement (C15) and the silent exit-2 fallback (C16) |
| 3 | `hooks/guard-trusted-writes.py:606-614` (7a0d3425) | A6, C10, C8 | distinct defects: codec (A6), int-digit limit (C10), contract text (C8) are separate exits from the same `except ValueError` |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
