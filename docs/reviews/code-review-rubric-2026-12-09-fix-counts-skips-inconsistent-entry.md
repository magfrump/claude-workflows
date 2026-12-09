Commit: 92476c21
Fact-check runs: 1
# Code Review Rubric

**Scope:** `fix/counts-skips-inconsistent-entry`, full branch `main...HEAD` (loop pass 1) | **Reviewed:** 2026-12-09 | **Status: 🟡 CONDITIONAL PASS** — 2 amber item(s) awaiting resolution or justification

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The cause of Q-416 is stated backwards: "an Opened written as a local date after UTC midnight" (`scripts/questions.sh:976-978`, `test/scripts/questions-counts.bats:114-115`, research doc :7 and :33). Q-416 was filed at 2026-12-02 16:47 -0800; its Opened 2026-12-03 is the UTC date, while `%as` gives the answer's local (-0800) date 2026-12-02 | Documentation | Incorrect (high), comment/doc only | Fact-check claims 1, 9, 10; api-consistency F2 (Minor) | for-author | — | 🟡 Open | — |
| A2 | The skipped wait is named on stderr only, while every other "counted with a caveat" or "left out" kind in `counts` is a labelled stdout line ending in ` none` (`scripts/questions.sh:1044-1046`). A class's Median/Max now covers fewer entries than its Answered column, and nothing on stdout says so; the digest step says only "paste the output" (`skills/dev-cycle/SKILL.md:1122`) | API consistency | Inconsistent | api-consistency F1; security 1 (Informational, same concern) | for-author | — | 🟡 Open | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc :21 says the digest records "the command's terminal output, which carries both streams"; the skill says only "paste the output", so stderr arrives only through a merged capture (a loop record) | Fact-check claim 3 | Mostly accurate | for-author | — | 🟢 Open |
| C2 | Any skew size is now tolerated, not just one day; the only reachable cause of a negative wait is a real Opened-after-answer skew, since both dates are validated first (`scripts/questions.sh:957-958`, `:898`) | security 1 | Informational | for-author | — | 🟢 Open |
| C3 | Removing the early exit lets the existing per-entry full-archive `awk` (`scripts/questions.sh:985`) run for the whole window; 2.7 s for a 5-week window today; pre-existing, roadmap material if the archive grows about 10x | performance 1 | Informational | for-author | — | 🟢 Open |
| C4 | The new `⚠ questions.sh:` prefix mixes the `die` style with the file's other `⚠` lines, which carry no script name (`scripts/questions.sh:456`) | api-consistency F3 | Informational | for-author | — | 🟢 Open |
| C5 | Exit status for this case moves from 1 to 0; no script consumes it. Opened and answered are windowed by their own dates, so such an entry can count as answered in the week before the one it counts as opened | api-consistency F4; fact-check escalation | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | The real archive has three such entries (Q-416, Q-417, Q-418, each answered 2026-12-02 with Opened 2026-12-03); the research doc names only Q-416 | performance escalation | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 (log row at line 1048) | `scripts/questions.sh` far over ~400 lines and growing | 🟢 → Won't-Fix | split is its own unit | Inherited: this branch adds about 15 lines; not re-flagged. |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 (log row at line 1020) | another party's heading echoed to stderr with control bytes | 🟢 → Won't-Fix | informational | Not applicable: the new stderr line prints only a regex-checked ID and two checked dates. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Only the negative-wait `die` was removed; the entry still reaches the opened, answered, sittings, answer-date and first-option counts | ✅ Confirmed | `git diff main...HEAD -- scripts/questions.sh \| grep -c '^-.*die'` → 1; probe run: `\| real choice \| 2 \| 2 \| 1 \| 2 \| 2 \|`, exit 0 (executed) | Fact-check claims 2, 6, 7 | for-orchestrator-synthesis |
| The new case fails on main's script and passes at HEAD | ✅ Confirmed | old script: status 1, `Q-020: answered 2026-11-12, before its Opened 2026-11-13; nothing counted` (executed) | Fact-check claim 4 | for-orchestrator-synthesis |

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
| 1 | `scripts/questions.sh:976-983` | A1, A2, C2, C4, C3 | distinct defects: A1 is comment text, A2 is where the name is printed, C2-C4 are separate informational notes |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
