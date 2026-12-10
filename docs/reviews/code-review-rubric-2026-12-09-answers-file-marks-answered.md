Commit: 584e9156
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** `docs/answers-file-marks-answered`, f359c453..584e9156 (iteration 1: loop pass, full branch; iteration 2: loop pass bd7871e6..34afdab6; iteration 3: final confirming pass, full branch, k=3) | **Reviewed:** 2026-12-09 | **Status: ✅ PASSES** — 0 red items; 18 amber items, all fixed. The final confirming pass (iteration 3 of 3) was not clean: its 8 amber items were fixed in iteration 3's fix step, with no fourth pass, because of the 3-iteration cap. So no `Loop closed at` line. Single-sample review; absence of findings is not an attestation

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
| A7 | Pass 2: the bare `--since=2026-11-20` misses 7df4654d only when run after 14:42 local time | Docs | Mostly Accurate | Fact-check pass 2 claim 5 | for-author | — | Fixed | Wording tightened |
| A8 | Pass 2: "changed to prose is silent" omitted contract row 18 (a bare `Q-NNN:` line whose next line names another option is a skip) | Docs | Mostly Accurate | Fact-check pass 2 claim 6 | for-author | — | Fixed | "How it works today" says same-line prose and names row 18 |
| A9 | Pass 2: bypass family 5 had the same row-18 omission | Docs | Mostly Accurate | Fact-check pass 2 claim 9 | for-author | — | Fixed | Family 5 names row 18 |
| A10 | Pass 2: the F1 post-condition checked the option, not the line; a same-option earlier answer line would leave the new row inert, and the test list asked for the stricter rule | Security | Medium | security-reviewer pass 2 F1 | for-author | — | Fixed | Design and brief criterion (1) now refuse a close when main's entry already holds any answer-labelled line; family 8 |
| A11 | Final pass: D2's note "board.sh is a host tool: needs a Host-tool-tested: trailer" is wrong (`hooks/live-verify-gate.sh:124` covers only `devcontainer-config/cc-*.sh`) | Docs | Incorrect (high, doc-only note) | Fact-check k=3 claim 1 (r3) | for-author | — | Fixed | D2's note now reads "an owner-run host command per batch, outside the gate" |
| A12 | Final pass: FP-200 is about the board's page writer, not its answer writer | Docs | Mostly Accurate | Fact-check k=3 claim 2 (r1) | for-author | — | Fixed | Gotchas bullet split by FP |
| A13 | Final pass: the contract-table range (1330-1404) was a loose superset | Docs | Mostly Accurate | Fact-check k=3 claim 3 (r3) | for-author | — | Fixed | 1320-1396 (table 1339-1363) |
| A14 | Final pass: the `--cycle-diff`/`--land-cycle` header ranges and the refusal range were loose | Docs | Mostly Accurate | Fact-check k=3 claim 4 (r1, r2, r3) | for-author | — | Fixed | 212-305 (questions rule 219-243), 306-344, 3028-3033 |
| A15 | Final pass: the new row's reader list omitted the board (`board-collect.sh:212`, `board-answer.sh:233`, `:281`) | Docs | Mostly Accurate | Fact-check k=3 claim 5 (r1, r2, r3) | for-author | — | Fixed | Board readers listed, with the rarity note |
| A16 | Final pass: F-006 suggested candidate B's mechanism, so "asks for exactly this close" overstated | Docs | Mostly Accurate | Fact-check k=3 claim 6 (r3) | for-author | — | Fixed | Owner-call paragraph says the outcome matches and the mechanism narrows |
| A17 | Final pass: the new row's matching rule contradicted itself (row match by L vs key on PATH and ID); "no match" undefined | Security | Medium | security-reviewer final F1 | for-author | — | Fixed | Match by path: prefix `Q-NNN: [N] (from P:` plus digits and `)`; no match is a skip; brief criterion (2) names match, reflow and deletion cases |
| A18 | Stage 2.5: the security critic's endorsement "the later compare-and-swap uses MAIN_SHA" is wrong on the main-checked-out path (fast-forward checked after, `build-loop.sh:2145-2155`); the doc said `--land-cycle` "pins" M | Docs | Incorrect (high, endorsement; doc-level consequence) | security-reviewer endorsement, refuted by fact-check (8b) | for-author | — | Fixed | Bypass family 9 states the fast-forward window as an inherited property; the landed merge still contains the answers file read |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Parsing `(from PATH:LINE)` in awk would be a second suffix parser (FP-208); compare whole strings built from `check_answer`'s output instead | security-reviewer F4 | Low | for-author | — | Fixed |
| C2 | The forged-answer residual rests on detectors that do not identify the author; state it in the decision-log row | security-reviewer F5 | Informational | for-orchestrator-synthesis | — | Fixed |
| C3 | Pass 2: the new `check_answer` row keyed on LINE, so a reflow of an answers file would skip every closed entry citing it (in `approval()`, `rubric-check.sh`, `approval-reask-scan.sh`, step 7) | security-reviewer pass 2 F2 | Low | for-orchestrator-synthesis | — | Fixed |
| C4 | Pass 2: the new row would need a second parser of the suffix, and its trigger was unanchored | security-reviewer pass 2 F3 | Low | for-author | — | Fixed |
| C5 | Final pass: owner notes under a file line (e.g. `answers-12-7-26.txt:4`) would be archived unseen | security-reviewer final F2 | Low | for-author | — | Fixed |
| C6 | Final pass: the forged/injected-file residual (family 1) is stated and recorded in the brief's decision-log criterion | security-reviewer final F3 | Informational | for-orchestrator-synthesis | — | Won't-Fix (stated residual, S1) |
| C7 | Final pass: doc accuracy (duplicates A11 and A15) | security-reviewer final F4 | Informational | for-orchestrator-synthesis | — | Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `--land-cycle` refuses unless `--main` equals `MAIN_SHA`, before any cycle rule runs | ✅ Confirmed | `scripts/build-loop.sh:3049`; executed: a scratch repo with main one commit ahead printed "refuse HEAD: the default branch is at …, not --main's …" and exited 2 (submitted claim 8a, executed) | security-reviewer, verified by fact-check Stage 2.5 | for-orchestrator-synthesis |

The other two endorsements (the `QDIFF_AWK` branch order and the `OPTION_AWK` inversion) were not routed, so they stay pending execution verification.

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
| 2 | `docs/working/research-2026-12-09-answers-file-marks-answered.md:240-256` (final pass) | FC k=3 claim 5, security final F1, F4 | distinct defects: the reader list (claim 5, F4) and the matching rule (F1) are separate gaps in one paragraph |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
