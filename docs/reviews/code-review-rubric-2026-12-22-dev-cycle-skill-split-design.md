Commit: 130192be
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (research/dev-cycle-skill-split) | **Reviewed:** 2026-12-23 | **Status: 🟡 PASSES WITH NOTES** — 0 red; every amber fixed, awaiting the next pass. Single-sample review; absence of findings is not an attestation

Pass 1 (130192be, a loop pass over the whole branch: one new design doc) ran one fact-check (34 claims) and the security, performance and tech-debt critics. The agents returned their reports as messages, so this rubric is the record. "Doc" below is `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Unit 1 read back "from the first missing heading", which skips the rest of the section the cut landed in | Accuracy | Incorrect (high), doc only | Fact-check claim 3 | for-author | — | ✅ Fixed | Reads from the last heading present |
| A2 | The reader test was needed in 21 of 121 iterations, not 10, and "the patterns lean towards needed" was false | Accuracy | Incorrect (high), doc only | Fact-check claims 4, 16 | for-author | — | ✅ Fixed | Script corrected, every figure that used it recomputed |
| A3 | A moved range held a core line ("Write the record"), and others split sentences | Accuracy | Incorrect (high), doc only | Fact-check claim 14 | for-author | — | ✅ Fixed | Range is 1183-1297; both picked blocks start and end at a paragraph edge; the split edges are listed |
| A4 | The step 10 setup pointer dropped "Only after step 9's land is verified" | Accuracy | Incorrect (high), doc only | Fact-check claim 20 | for-author | — | ✅ Fixed | That block stays in the core |
| A5 | Appendix B's median load mixed session starts with reloads, so it could not test unit 3 | Accuracy | Incorrect (high), doc only | Fact-check claims 7, 28 | for-author | — | ✅ Fixed | Session starts left out; the test is replaced |
| A6 | What the cut removes, the 25 of 33, payback, a Window pointer, the core's size, the unnamed test filter, and missing rows in the list of what names the file | Accuracy | Mostly accurate | Fact-check claims 1b, 1c, 5, 21, 23b, 24, 27 | for-author | — | ✅ Fixed | Reworded, recounted or added |
| A7 | A compaction after the last check leaves the later steps on a cut copy; 9 iterations were cut on the way and none read back | Security | Medium | Security 1; Performance 6 | for-author | — | ✅ Fixed | The rule is keyed to any summary, with check points before step 9's land and step 10; B2 and the count cover it |
| A8 | The wholeness check could be satisfied by the rule's own words, a worktree copy or a partial read | Security | Medium | Security 2 | for-author | — | ✅ Fixed | Looks for the truncation note, described and not quoted; only the image's file counts |
| A9 | The fallback, waking with `/dev-cycle`, does not reach iterations started by a finished loop, and costs more | Security | Medium | Security 3; Performance 5 | for-author | — | ✅ Fixed | The fallback is the hook |
| A10 | Pointers for safety blocks had no safe default, and a test on blocks used 0 times cannot fail | Security | Medium | Security 4; Performance 3 | for-author | — | ✅ Fixed | Two of the three blocks stay in the core; the git-state sentence carries its default; the lack of live evidence is stated |
| A11 | The cost model left out the model response each read causes, which reverses option 5's ranking | Performance | Medium | Performance 1 | for-author | — | ✅ Fixed | Added to the replay, with real response counts and the text put back |
| A12 | Unit 1's test counted dependent starts: 93 iterations, not 34, and it could fail a working rule | Performance | Medium | Performance 2 | for-author | — | ✅ Fixed | Counts compactions: six, about 56 iterations |
| A13 | The later units' tests had too few chances and no stated duration | Performance | Medium | Performance 3; Tech debt 2 | for-author | — | ✅ Fixed | Counted in pointer uses, with duration and power |
| A14 | The 110,000-character limit would trip within days, on unrelated work | Performance | Medium | Performance 4; Tech debt 3 | for-author | — | ✅ Fixed | A warning with an instruction |
| A15 | The put-back helper would print a file with two pointers twice | Tech debt | Medium | Tech debt 1 | for-author | — | ✅ Fixed | One pointer and one block per file, checked |
| A16 | The unit tests had no lasting instrument and no owner | Tech debt | Medium | Tech debt 2 | for-author | — | ✅ Fixed | Appendix B takes a checkout and a start day and lists reference reads; the watch to file is written out |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The interim advice began at step 7 and was optional | Security 5 | Low | for-author | — | 🟢 Fixed |
| C2 | "Cannot come from different versions" holds on disk only | Security 6 | Informational | for-author | — | 🟢 Fixed |
| C3 | One-hour writes were priced as five-minute ones | Performance 7 | Informational | for-author | — | 🟢 Fixed: a list-scale column, with the 0.05 read price of the model in use |
| C4 | Cache expiry was not mentioned | Performance 8 | Informational | for-orchestrator-synthesis | — | 🟢 Fixed |
| C5 | Units were defined by line numbers that will go stale | Tech debt 4 | Low | for-author | — | 🟢 Fixed: first and last words given |
| C6 | Two references were too small to earn a file | Tech debt 5 | Low | for-author | — | 🟢 Fixed: they stay in the core |
| C7 | The unreadable-reference rule was in no unit | Tech debt 6 | Low | for-author | — | 🟢 Fixed: in unit 2 |
| C8 | The new record field was kept out of the template | Tech debt 7 | Low | for-author | — | 🟢 Fixed: in unit 1, with its registry line |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The transcript counts reproduce | ✅ Confirmed | Appendix scripts run from the doc's own text: 121 iterations, 112 matched, 33 cut, 61 of 61 loop wakeups with no copy | Fact-check claims 1a, 2, 11 | for-orchestrator-synthesis |
| References ship root-owned | ✅ Confirmed | `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:525-528` | Fact-check claim 25 | for-orchestrator-synthesis |

---

## ⏭️ Skipped Core Critics

| Critic | Reason |
|---|---|
| api-consistency-reviewer | The diff is one research doc: no endpoint, flag, schema or exported name changes. Appendix scripts are one-off |
