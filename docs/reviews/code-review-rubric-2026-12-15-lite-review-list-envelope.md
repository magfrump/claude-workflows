Commit: e5b2be82
Loop closed at e5b2be82
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** fix/lite-review-list-envelope, full branch 1be1ed7c..e5b2be82 (pass 1 loop pass at 8d8a2b70; final confirming pass: fact-check k=3 at 37006643, critics and Stage 2.5 at e5b2be82, whose only delta is two research-doc phrases the fact-check asked for) | **Reviewed:** 2026-12-15 | **Status: ✅ PASSES** — 0 red, 0 open amber (single-sample review; absence of findings is not an attestation)

Name note: the slug is the brief's stem (`lite-review-list-envelope`), not the branch name with `/` replaced, so the build loop's gate reads these files as the brief's own.

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The module docstring (the `--help` text) said the host envelope came back "as a list of the run's messages"; only "a list" was observed (`scripts/lite-review.py:67-69` at 8d8a2b70) | Docs | Mostly Accurate (fact-check); Minor (api-consistency) | Fact-check + api-consistency (pass 1) | for-author | — | ✅ Fixed | 37006643: "a JSON list (its contents unrecorded; modelled as the run's messages, …research doc)" |
| A2 | Research doc cited `answers-12-15-26.txt:1` (the Q-472 header) for the traceback (`docs/working/research-2026-12-15-lite-review-list-envelope.md:17`) | Docs | Mostly Accurate | Fact-check (final, r1) | for-author | — | ✅ Fixed | e5b2be82: cites `:1-16`, traceback at 10-15 |
| A3 | Research doc said the stub refuses any argv but `run_claude()`'s; it accepts any non-empty system prompt (`docs/working/research-2026-12-15-lite-review-list-envelope.md:21`) | Docs | Mostly Accurate | Fact-check (final, r2) | for-author | — | ✅ Fixed | e5b2be82: adds "with any non-empty system prompt" |
| A4 | Commit 8d8a2b70's body says raw-envelope.json "keeps what the call printed"; it is the decoded value re-serialized | Docs (commit message) | Mostly Accurate | Fact-check (final, r1+r2+r3) | for-author | — | Acknowledged | The branch may only gain commits (the build loop's dispatch forbids moving it), so the message stays; 37006643's body, the docstring (`scripts/lite-review.py:75`) and the research doc carry the corrected wording. Revisit trigger: if this branch is ever squashed or its history rewritten, use 37006643's wording for that sentence. |
| A5 | Commit 37006643's body says both accepted notes carry a revisit trigger; only the init-metadata one does | Docs (commit message) | Mostly Accurate | Fact-check (final, r2+r3) | for-author | — | Acknowledged | Same constraint as A4; the research doc (`:35`) states the runs/ reader note without a trigger, and the rubric marks that item C1 Fixed (help and docstring). Revisit trigger: as A4. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | raw-envelope.json can now be a list; the finished one-off reader `runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:18,23` calls `.get` on it | api-consistency (pass 1) | Minor | for-author | — | ✅ Fixed — `--out` help and docstring say the file can be a list (37006643); the runs/ script is left as is |
| C2 | A list's init element may carry host metadata into a raw-envelope.json that gets committed (`scripts/lite-review.py:349-350`); neither loop call passes `--out` | security-reviewer (pass 1, final) | Informational | for-author | — | Acknowledged — revisit trigger in the research doc: a captured host list shows a credential-like or private field in a non-result element |
| C3 | New error label `lite-review: call verdict unread:` beside `call failed:` (`scripts/lite-review.py:279-283`) | api-consistency (pass 1) | Informational | for-author | — | Acknowledged — distinct condition; critic recommends no change |
| C4 | raw-envelope.json is larger in list form (`scripts/lite-review.py:349-350`) | performance-reviewer (pass 1, final) | Informational | for-author | — | Acknowledged — cold path, written once |
| C5 | Error-path diagnostics build the full string before slicing (`scripts/lite-review.py:278-283`) | performance-reviewer (pass 1, final) | Informational | for-author | — | Acknowledged — bounded, failure path only |
| C6 | Docstring and a test comment said raw-envelope.json keeps the envelope "as printed" | performance-reviewer (pass 1 note) | Informational | for-author | — | ✅ Fixed — 37006643 |
| C7 | The verdict ignores non-result list elements; a failure carried only in a non-result element would not be seen (`scripts/lite-review.py:275-277`) | security-reviewer (final) | Informational | for-author | — | Acknowledged — no fail-open path seen; revisit trigger: the first captured host list envelope (with C2's) is checked for a failure carried only in a non-result element |
| C8 | A "verdict unread" exit leaves no raw envelope even under `--out` (`scripts/lite-review.py:279-283,345-350`), as the existing `call failed` path does | api-consistency (final); fact-check residue (r1+r2+r3) | Informational | for-author | — | Acknowledged — not a regression; the exit message names the element types |
| C9 | `--out` help's "an object or a list" sits next to "directory" (`scripts/lite-review.py:295-296`) | api-consistency (final) | Informational | for-author | — | Acknowledged — critic: fine as is |
| C10 | H2's "a cost-saving pre-step instead falls through to the full step": `workflows/review-fix-loop.md` does not say what a loop does when lite-review exits non-zero (pre-existing; `workflows/` is outside this brief) | fact-check escalation (r1) → security-reviewer (final) | Informational | for-orchestrator-synthesis | — | Split — routed to the dev cycle in this branch's handoff marker |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A list envelope reaches the verdict check only with exactly one dict whose `type` is `result`; every other list and every JSON scalar exits 1 with "call verdict unread" before any FINDINGS line | ✅ Confirmed | `scripts/lite-review.py:275-277` — "results = [e for e in env if isinstance(e, dict) and e.get(\"type\") == \"result\"]" — FC submitted claim 21 (executed; every top-level JSON shape, in-process and via a stub subprocess) | security-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |
| An object envelope goes through the same is_error/subtype check as before; no `type` is required of a dict | ✅ Confirmed | `scripts/lite-review.py:272-273` — "if isinstance(env, dict): return env" — FC submitted claim 22 (executed; head `:317` byte-identical to `1be1ed7c:289`) | security-reviewer endorsement, verified by fact-check | for-orchestrator-synthesis |

Pending execution verification: the host list stays a handful of elements (performance-reviewer, FC submitted claim 23, Unverifiable without a captured host envelope).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lite-review.py:67-77` | FC pass 1 claim 12b, api pass 1 #2, perf pass 1 note (A1, C6) | distinct defects: observed-vs-modelled and decoded-vs-printed are separate wordings, each stated whole |
| 2 | commit messages 8d8a2b70, 37006643 | FC final claims 19, 20 (A4, A5) | distinct defects: two separate sentences in two commits |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
