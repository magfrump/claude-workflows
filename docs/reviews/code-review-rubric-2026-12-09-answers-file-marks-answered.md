Commit: bd7871e6
Fact-check runs: 1

# Code Review Rubric

**Scope:** `docs/answers-file-marks-answered`, f359c453..bd7871e6 (full branch, loop pass 1) | **Reviewed:** 2026-12-09 | **Status: ✅ PASSES** — 0 red items; 6 amber items fixed

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Several line ranges in "Sources read" were off by a few lines (`answer_word`, the AWK pair, `image_cleared`, step 9's land steps, step 7's start) | Docs | Mostly Accurate | Fact-check claim 1 | for-author | — | Fixed | Ranges corrected in the research doc |
| A2 | "If the recorded line and the file ever disagree, the next read shows it, loudly" overstates: a file line changed to prose or `[4]`, or deleted, is silent (row 21) | Docs | Mostly Accurate | Fact-check claim 7 | for-author | — | Fixed | "How it works today" and bypass family 5 now say which edits are loud and which are silent |
| A3 | The answers-file commit list omitted 7df4654d; `--since=2026-11-20` starts at the current time of day | Docs | Mostly Accurate | Fact-check claim 9 | for-author | — | Fixed | 7df4654d added (before the read route); the command uses `--since='2026-11-20 00:00'` |
| A4 | The proposed re-check verifies the added line, not the answer later readers take: `ANSWER_AWK` reads the first answer-labelled line, so an earlier line in the OPEN entry would win | Security | Medium | security-reviewer F1 | for-author | — | Fixed | Recommendation and brief criterion (1) add a post-condition read of the result with `ANSWER_AWK`, plus a bats case; bypass family 8 |
| A5 | Closing makes a file answer sticky against the owner's retraction (deletion or prose edit becomes silent); family 5 overstated | Security | Medium | security-reviewer F2 | for-orchestrator-synthesis | — | Fixed | The brief adds a `check_answer` row that keeps those edits loud (criterion 2); family 5 rewritten |
| A6 | `--answered` short-circuits every check in `QDIFF_AWK`, so a file-acted ID passed there by slip, or in both lists, skips the re-check | Security | Medium | security-reviewer F3 | for-author | — | Fixed | Brief criterion (1) refuses an ID in both lists; step 9 passes file IDs only to `--file-answered`; bypass family 7 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Parsing `(from PATH:LINE)` in awk would be a second suffix parser (FP-208); compare whole strings built from `check_answer`'s output instead | security-reviewer F4 | Low | for-author | — | Fixed |
| C2 | The forged-answer residual rests on detectors that do not identify the author; state it in the decision-log row | security-reviewer F5 | Informational | for-orchestrator-synthesis | — | Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None asserted on this loop pass: Stage 2.5 (endorsement-claim verification) is skipped on a `--loop-pass`, so the security critic's three endorsement claims stay pending execution verification.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat f359c453..HEAD`: one new `docs/working/*.md` file; no fact-check claim in the performance domain |
| api-consistency-reviewer | No public API surface touched | Research doc only; the proposed `--file-answered` flag is a design for a later brief, reviewed there |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-69, 251` | FC claim 7, security F2 | distinct defects: both state the same mechanism completely; nothing only their conjunction implies |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
