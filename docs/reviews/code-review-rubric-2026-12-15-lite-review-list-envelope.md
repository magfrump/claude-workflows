Commit: 8d8a2b70
Fact-check runs: 1
# Code Review Rubric

**Scope:** fix/lite-review-list-envelope, 1be1ed7c..8d8a2b70 (loop pass 1, full branch) | **Reviewed:** 2026-12-15 | **Status: 🟡 PASSES WITH OPEN ITEMS** — 0 red, 1 amber (fixed in the next commit, to be confirmed by the final pass)

Name note: the slug is the brief's stem (`lite-review-list-envelope`), not the branch name with `/` replaced, so the build loop's gate reads these files as the brief's own.

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The module docstring (also the `--help` text) says the host envelope came back "as a list of the run's messages"; only "a list" was observed, the contents are modelled (`scripts/lite-review.py:67-69`) | Docs | Mostly Accurate (fact-check); Minor (api-consistency) | Fact-check + api-consistency | for-author | — | ✅ Fixed | Reworded: "a JSON list (its contents unrecorded; modelled as the run's messages, …research doc)"; fix commit follows 8d8a2b70 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | raw-envelope.json can now be a list; the one in-repo reader (`runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:18,23`, a finished one-off) calls `.get` on it (`scripts/lite-review.py:345-346`) | api-consistency | Minor | for-author | — | ✅ Fixed — `--out` help and docstring now say the file can be a list and readers must pick the result element; the runs/ script is left as is |
| C2 | A list's init element may carry host metadata (cwd, tool/MCP server names) into a committed raw-envelope.json (`scripts/lite-review.py:345-346`) | security-reviewer | Informational | for-author | — | Acknowledged — revisit trigger in the research doc: a captured host list shows a credential-like or private field in a non-result element |
| C3 | New error label `lite-review: call verdict unread:` beside `call failed:` (`scripts/lite-review.py:276-280`) | api-consistency | Informational | for-author | — | Acknowledged — distinct condition, critic recommends no change |
| C4 | raw-envelope.json roughly doubles in size in list form (`scripts/lite-review.py:345-346`) | performance-reviewer | Informational | for-author | — | Acknowledged — cold path, written once |
| C5 | Error-path diagnostics build the full string before slicing (`scripts/lite-review.py:274-280`) | performance-reviewer | Informational | for-orchestrator-synthesis | — | Acknowledged — bounded, failure path only |
| C6 | Docstring and a test comment said raw-envelope.json keeps the envelope "as printed"; it is re-serialized (`scripts/lite-review.py:73-74`, `test/lite-review-fix-drift-prompt.bats:226`) | performance-reviewer (out-of-scope note); fact-check claim 15 scope | Informational | for-author | — | ✅ Fixed — now "the whole decoded envelope" |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Not issued on a loop pass (Stage 2.5 deferred to the final confirming pass).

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
| 1 | `scripts/lite-review.py:67-74` | FC 12b, api #2, perf note (C6) | distinct defects: two separate wording points (observed vs modelled; decoded vs printed), each stated whole |
| 2 | `scripts/lite-review.py:345-346` | api #1 (C1), sec #1 (C2), perf #1 (C4) | distinct defects: reader contract, metadata exposure and size are separate consequences of keeping the raw list; no fragment is amber or red |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
