Commit: 428b7668
Fact-check runs: 3

# Code Review Rubric

**Scope:** `main...HEAD` on feat/loop-spend-count at 428b7668 | **Reviewed:** 2026-12-28 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Fix-commit drift check: 428b7668..d8219e35, 1 finding (Low, an unsourced ratio in step 7), fixed in the commit that adds this file.

One full pass, as the owner asked. The fix commit d8219e35 had the drift check, the tests, a full health check and a separate recount, not a second review pass. Agents read the shared material from one file (self-read), and Stage 2.5 was not run: the critics' routed claims were about code this fix changes, so none backs a row below.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A context compaction's request is logged with its usage in `subagents/model-calls/calls.jsonl.record`, which the script did not read. Four real loops printed a total 1.4% to 2.0% low with no `+`, against the owner's rule "never a low number" | Correctness | Incorrect (high) | Fact-check 2, 9, 12; api-consistency 1 | `scripts/loop-spend.py:94` | for-author | — | ✅ Fixed d8219e35: the requests are added, and `+` marks only one with no usage logged |
| R2 | Unknown shapes gave a low total with exit 0: a row of an unknown type that carries usage, a new usage count not ending in `_tokens`, an agent whose parent has no files, a nested agent in a subfolder. None is in today's logs | Correctness | Incorrect (high); Low (security) | Fact-check 12; security 1 | `scripts/loop-spend.py:59`, `:96`, `:119-128` | for-author | — | ✅ Fixed d8219e35: each prints `?`, with a test. A new count inside `output_tokens_details` is still not looked at: it splits `output_tokens` |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The docstring and `docs/roadmap.md:104` say a compaction's usage is not logged | Docs | Incorrect, Mostly accurate | Fact-check 2, 8, 9 | for-author | — | ✅ Fixed d8219e35 | — |
| A2 | `skills/dev-cycle/SKILL.md:887`: "every token" leaves out a headless `claude -p` a loop runs | Docs | Mostly accurate | Fact-check 20 | for-author | — | ✅ Fixed d8219e35: said in step 7 and the docstring | — |
| A3 | `skills/dev-cycle/SKILL.md:892`: "several times too low" understates it (median 33 times for agents with three or more children) | Docs | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed: "a small part of what was used" | — |
| A4 | `test/scripts/loop-spend.bats:3`: "every log shape" is too broad, and five refusals had no test | Tests | Mostly accurate | Fact-check 26 | for-author | — | ✅ Fixed d8219e35: reworded, and the five are tested | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Step 7 fell back only on a missing script or `?`, not on a crash or exit 2; a list as `parentAgentId` crashed it (`scripts/loop-spend.py:126`) | api-consistency 2 | Minor | for-author | — | Fixed d8219e35 |
| C2 | "One reads `?`" did not say which value, so a missing tool count could discard a good total | api-consistency 3 | Minor | for-author | — | Fixed d8219e35 |
| C3 | "Weighted" counts one-hour cache writes at 2, the research doc all writes at 1.25 | api-consistency 4 | Informational | for-author | — | Acknowledged: the docstring says so |
| C4 | A deeply nested line or a huge count ended in a traceback, not a `?` line | security 2 | Informational | for-author | — | Fixed d8219e35 |
| C5 | An `OSError` reason put an absolute path and session ID in the committed record | security 3 | Informational | for-author | — | Fixed d8219e35: file name only |
| C6 | An agent of the same uid could falsify the logs | security 4 | Informational | for-author | — | Acknowledged: out of scope (constraint S1) |
| C7 | A nested agent still writing its log can turn the one reading into `?` | performance 1 | Informational | for-author | — | Acknowledged: never seen, and it fails to `?`; revisit if a record shows `? a line of agent-` |
| C8 | Two comments could not be checked here: which `iterations` kinds the top-level counts leave out, and that a forked agent's log repeats its parent's lines | Fact-check 14, 16 | Unverifiable | for-author | — | Fixed d8219e35: reworded to what was seen |
| C9 | The list-price ratios need a price list to check; the research doc marks them assumed | Fact-check 11 | Unverifiable | for-author | — | Acknowledged: the text calls it a comparison, not a bill |
| C10 | 428b7668's message gives 9.09M where the script printed `9.09M+` | Fact-check 27 | Mostly accurate | for-author | — | Acknowledged: a commit message; with compactions counted the loop is 9.24M |
| C11 | An agent with logs in two sessions prints `?` (10 of 154 trees here) | Recount after the fix | Low | for-author | — | Acknowledged: never a low number; revisit if a build loop's record reads `? 2 logs` |

---

## ↩️ Considered Overrides

Scan: pre-filter, 349 of 1205 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/loop-spend-approval` / 2026-12-28 | The record template's 7. line does not name the spend figures (api-consistency 6; rubric C2) | 🟢 → Won't-Fix | A template edit needs a migration registry line in gate code | Inherited, not re-flagged |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| At 428b7668 the commit's totals equal a recount that shares no code: 26.48M raw for the 15-agent loop, 24.05M for the 16-agent unit, compactions left out | ✅ Confirmed | commit 428b7668: "a real loop of 15 agents (9.09M weighted, 26.48M raw)"; FC claims 27 and 28 (executed) | Fact-check | for-orchestrator-synthesis |
| Every nested agent in this project's logs named a parent when checked | ✅ Confirmed | `docs/roadmap.md:104`: "names its parent (`parentAgentId`) in all 1,828 cases on this machine"; FC claim 1 (executed) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `scripts/loop-spend.py:17-26` | FC-8, FC-9, FC-12, api-1 | distinct defects: R1 states the mechanism and the fix |
| 2 | `scripts/loop-spend.py:91-128` | FC-12, security 1, api-2, performance 1 | distinct defects: each names its own shape and guard |
| 3 | `skills/dev-cycle/SKILL.md:886-893` | FC-20, FC-21, api-2, api-3, security 3 | distinct defects: separate wordings |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
