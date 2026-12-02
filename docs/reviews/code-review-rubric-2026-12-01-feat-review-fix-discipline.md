Commit: d9d796c5
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** `feat/review-fix-discipline`; pass 1 full branch `main...684c34b7`, pass 2 `684c34b7..eff35199` (both `--loop-pass`); pass 3, the final confirming pass, full branch `main...d9d796c5` (no `--loop-pass`, fact-check k=3); delivery mode self-read throughout | **Reviewed:** 2026-12-01 | **Status: 🟡 CONDITIONAL PASS** — 7 amber item(s) awaiting resolution or justification (raised by pass 3; all fixed in the iteration-3 fix commit, which no pass has read)

Pass 1: fact-check k=1 (`docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md`), security (`docs/reviews/security-review-2026-12-01-review-fix-discipline.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline.md`). Full scope (no earlier rubric for this branch). Pass 2: fact-check k=1 (`docs/reviews/code-fact-check-report-review-fix-discipline-pass2.md`), security (`docs/reviews/security-review-2026-12-01-review-fix-discipline-pass2.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-pass2.md`); A1-A6 and C1-C3 verified fixed at eff35199, the fixing commit. Pass 3 (final, full panel): fact-check k=3 merged (`docs/reviews/code-fact-check-report-review-fix-discipline-final.md`, replicates `-final-r1.md` to `-final-r3.md`, Stage 2.5 `docs/reviews/code-fact-check-submitted-claims-review-fix-discipline.md`), security (`docs/reviews/security-review-2026-12-01-review-fix-discipline-final.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-final.md`). Stuck-loop flag: A14 is the third firing of the A7 chain (A7, A8, A14); the deeper fix states the record tier's precedence over the immutable-history exception, re-tiers A7 as C9 and strikes its override-log row, instead of reformatting the row again. Stuck-loop flags (divergence detection): A9 re-fires A3's research-doc sentence and C4 re-fires C1; both fixes were rethought (state the residual as no in-pass replication; name the class of machine-read line) rather than narrowed. Delivery mode was self-read although pass 1's diff (about 28 KB) was inside the 25k-token budget (pass 2's range, about 105 KB, was not): each agent ran `git diff main...HEAD` at the same pinned commit instead of receiving it pasted.

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The counter's owner is "the loop instance" in the unchanged per-loop paragraph and "the branch" in the new one; "Only a split's new branch starts a fresh counter" also contradicts the reset for an unrelated branch (`workflows/review-fix-loop.md`, § Hard cap, the per-loop paragraph and the counter-carry paragraph) | API consistency | Inconsistent; Mostly accurate | api-consistency A1, fact-check claim 25 | for-author | — | Fixed in eff35199 | — |
| A2 | "0R+0A" in SKILL.md short-circuit mechanics 4 and 5 is a second, stricter exit statement beside the workflow's exit condition 2, against the brief's goal of one exit rule (`skills/code-review/SKILL.md`, First-red short-circuit) | API consistency | Inconsistent; Informational | api-consistency A2, security 3, fact-check escalation | for-author | — | Fixed in eff35199 | — |
| A3 | Stage 1 keeps decision 031's across-pass resampling argument for k=1 without its proviso (more than one clean pass) or its replacement; and the research doc says row 63's k=3 final pass supplies "a second, replicated draw", which holds for the fact-check only, not the critics (`skills/code-review/SKILL.md`, Stage 1 "Replication is loop-aware"; research doc, "For the dev cycle") | API consistency / Security | Inconsistent; Mostly accurate; Low | api-consistency A3, fact-check claim 15, security 1 | for-author | — | Fixed in eff35199 | — |
| A4 | The rubric's record-finding list (rubric, research doc, override-log rows) leaves out commit messages, which the workflow's fix-discipline list and the evidence's record class include (`skills/code-review/references/rubric.md`, "Findings about the loop's own records") | API consistency | Mostly accurate; Minor | fact-check claim 20, api-consistency A4 | for-author | — | Fixed in eff35199 | — |
| A5 | The research doc's `Failure-pattern grep:` line names a grep that returns other IDs and misses FP-199 to FP-201, and describes all five as narrowed first fixes; only FP-197 and FP-198 are (research doc, Gotchas) | Fact-check | Incorrect (high), doc only | fact-check claim 5 | for-author | — | Fixed in eff35199 | — |
| A6 | The research doc's size line says "outside tests" but the count also leaves out `docs/` (research doc, Design notes, the Size line) | Fact-check | Mostly accurate | fact-check claim 8 | for-author | — | Fixed in eff35199 | — |
| A7 | Commit 684c34b7's message says the new suite "pins all of the above"; the two riders are not pinned | Fact-check | Mostly accurate | fact-check claim 27 | for-author | — | Fixed in the iteration-3 fix commit: re-tiered 🟢 as C9 under the record tier's precedence; its override-log row is struck | — |
| A8 | The A7 override-log row lacks the `[auto: code-review]` prefix and uses an off-schema Original verdict, and A7's note cited a rule ("may not rewrite its branch") no file states (`docs/reviews/override-log.md`, last row; this rubric, A7) | Fact-check | Incorrect; Low; Minor | fact-check pass 2 claims 4, 2a, 24a; security pass 2 #2; api-consistency B1 | for-author | — | Fixed in d9d796c5 | — |
| A9 | The research doc's "For the dev cycle" says critics get "one draw" over code no fix touched; SKILL.md says the first and final passes both draw it (re-fire of A3's research-doc half) | Fact-check | Incorrect; Informational; Minor | fact-check pass 2 claim 8b; security pass 2 #3; api-consistency B6 | for-author | — | Fixed in d9d796c5 | — |
| A10 | rubric.md's subject-scoped red keeps "so it is still fixed", which states a stricter exit than exit condition 2 (`skills/code-review/references/rubric.md`, "Fact-check red is scoped by subject") | API consistency | Mostly accurate; Minor | fact-check pass 2 claim 13b; api-consistency B2 | for-author | — | Fixed in d9d796c5 (clause removed) | — |
| A11 | The early split trigger and the size re-check still say "this loop's counter" after the counter became the branch's (`workflows/review-fix-loop.md`) | API consistency | Mostly accurate; Minor | fact-check pass 2 claim 20; api-consistency B3 | for-author | — | Fixed in d9d796c5 | — |
| A12 | The carry rule says the per-iteration header says to reconcile against closed rubrics; the header does not (`workflows/review-fix-loop.md`, the counter-carry paragraph) | API consistency | Mostly accurate; Minor | fact-check pass 2 claim 21; api-consistency B4 | for-author | — | Fixed in d9d796c5 (attribution dropped) | — |
| A13 | The research doc's Review section says three research-doc lines were fixed; four were | Fact-check | Mostly accurate | fact-check pass 2 claim 7b | for-author | — | Fixed in d9d796c5 | — |
| A14 | The A7 override-log row writes `Fact-check Incorrect` for a Mostly-accurate finding, and the record tier states no order against the immutable-history exception or the Escalation Rule (A7 and C5 took different paths); a wrong parsed line could leave tiering as Accepted-immutable (re-fire of A8) | API consistency / Security | Incorrect; Inconsistent; Medium | fact-check final claim 1, 9; api-consistency final 3; security final 1 | for-author | — | Fixed in the iteration-3 fix commit (precedence clause in `skills/code-review/references/rubric.md`; row struck) | — |
| A15 | The rubric's status line said 6 amber awaited resolution when all six were fixed | Fact-check | Stale | fact-check final claim 2 | for-author | — | Fixed in the iteration-3 fix commit (status line rewritten) | — |
| A16 | The research doc's size line gave 684c34b7's counts as current | Fact-check | Stale | fact-check final claim 4 | for-author | — | Fixed in the iteration-3 fix commit | — |
| A17 | The research doc's design notes kept removed workflow wording ("Only a split's new branch starts fresh") and a tell without the parsed-line class | Fact-check | Stale | fact-check final claims 3, 5 | for-author | — | Fixed in the iteration-3 fix commit | — |
| A18 | The fix discipline's "not line number" rule named override-log rows, whose format and matchers need `path:line`, and repeated the rubric's record list (`workflows/review-fix-loop.md`, § Fix discipline) | API consistency | Inconsistent; Minor | api-consistency final 1, 4 | for-author | — | Fixed in the iteration-3 fix commit (the rule now covers a record's prose; the list is gone) | — |
| A19 | "Already past the cap" missed a branch at its cap after a clean exit, and said nothing of a recorded cap decision (`workflows/review-fix-loop.md`, the counter-carry paragraph) | API consistency / Security | Inconsistent; Low; Mostly accurate | api-consistency final 2; security final 2; fact-check final claim 12 | for-author | — | Fixed in the iteration-3 fix commit (reworded: used its iterations, no recorded decision for the next) | — |
| A20 | SKILL.md Step 1's "Every earlier pass in the loop takes the delta range" contradicted the full-scope fallbacks above it | API consistency | Minor; Mostly accurate | api-consistency final 5; fact-check final claim 11 | for-author | — | Fixed in the iteration-3 fix commit (sentence deleted) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The record-finding tier's tell names what a reader does, but records also hold lines a pass or gate reads (the `Commit:` stamp, marker lines, `Fact-check runs:`), which a "typo" reading could demote (`skills/code-review/references/rubric.md`, the same paragraph) | security 2 | Low | for-author | — | Fixed in eff35199 |
| C2 | The carried counter names no place to read it from; `Fact-check runs:` restarts after `Loop closed at` (`workflows/review-fix-loop.md`, the counter-carry paragraph) | api-consistency A5 | Minor | for-author | — | Fixed in eff35199 |
| C3 | Mechanic 6's consequence clause says "so the marker carries forward" after adding the `Fact-check runs:` line (`skills/code-review/SKILL.md`, First-red short-circuit mechanic 6) | api-consistency A6 | Informational | for-author | — | Fixed in eff35199 |
| C4 | The record tier's carve-out named lines "a pass reads" but not lines a gate reads (commit trailers, the research doc's `Failure-pattern` lines), while adding commit messages to the record list (re-fire of C1) | security pass 2 #1 | Low | for-author | — | Fixed in d9d796c5 (the class "a line a script or a later pass parses") |
| C5 | eff35199's message: "override-log row added" (not in the machine-row format) and "attributed history" (the clause after it was present tense); a record finding about an unmerged commit message | fact-check pass 2 claims 24a, 24b | Mostly accurate | for-author | — | 🟢 Open |
| C6 | Stage 1 stated the final pass's k=3 twice in one paragraph after the A3 fix (`skills/code-review/SKILL.md`, "Replication is loop-aware") | api-consistency B5 | Informational | for-author | — | Fixed in d9d796c5 |
| C7 | The pin's `0R+0A` ban missed the spaced spelling `0R + 0A` (`test/skills/review-fix-discipline.bats`, case 5) | api-consistency B7; security pass 2; fact-check pass 2 claim 16 | Informational | for-author | — | Fixed in d9d796c5 |
| C8 | eff35199's body has no `Size:` line, which the size re-check asks for after each iteration's fixes | fact-check pass 2 (observation) | Informational | for-author | — | Fixed: the pass-2 fix commit carries `Size:` lines for both iterations |
| C9 | Commit 684c34b7's message says the suite "pins all of the above"; the riders are not pinned (formerly A7; a record finding about a commit message) | fact-check pass 1 claim 27 | Mostly accurate | for-author | — | 🟢 Open |
| C10 | SKILL.md Step 1 said the cost "weakens" decision 031's argument while Stage 1 says its proviso is unmet | api-consistency final 6; fact-check final claim 10 | Informational | for-author | — | Fixed in the iteration-3 fix commit (clause cut) |
| C11 | This rubric's preamble put "about 28 KB" after pass 2's text, and its pass-2 Status cells named no commit | fact-check final claims 6, 7 | Mostly accurate | for-author | — | Fixed in the iteration-3 fix commit |
| C12 | The research doc's iteration-2 summary said all rows sat in fixes or records; A11 was older text a fix made inconsistent | fact-check final claim 8 | Mostly accurate | for-author | — | Fixed in the iteration-3 fix commit |
| C13 | d9d796c5's message: "machine-row form" left a wrong verdict cell; "a class instead of a list" (the class keeps examples) | fact-check final claim 13 | Mostly accurate | for-author | — | 🟢 Open |
| C14 | The pin's exit-rule ban misses paraphrases ("two successive clean passes", "0R/0A", "zero red and zero amber") | security final 3 | Informational | for-author | — | 🟢 Open |
| C15 | The fix discipline's re-fire bullet repeats part of divergence detection's action | api-consistency final 7 | Informational | for-author | — | 🟢 Open |
| C16 | Security's endorsement said no cap or counter exists in `scripts/build-loop.sh`; it has a per-brief dispatch cap of 4, though no review-fix iteration counter | Stage 2.5 claim 16a | Incorrect (endorsement wording) | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Every new link resolves | ✅ Confirmed | `#exit-conditions-iterations-13` → `### Exit conditions (iterations 1–3)`; `#fix-discipline` → `## Fix discipline`; `SKILL.md#step-1-determine-scope` → `### Step 1: Determine scope` (fact-check claims 14, 23, static, scope covers the slugs) | fact-check | for-orchestrator-synthesis |
| No instruction file states a clean-pass count after the branch | ✅ Confirmed | `rg` over `workflows/`, `skills/`, `guides/`, `global-instructions/`, `AGENTS.md`, `CLAUDE.md` finds none (fact-check claim 12, executed) | fact-check | for-orchestrator-synthesis |
| The new pin fails without the change | ✅ Confirmed | all 5 cases fail on the four files at 1ef81488; case 5 fails when a clean-pass count is appended (fact-check claim 9, executed) | fact-check | for-orchestrator-synthesis |
| No enforcement or host-tool file is in the diff | ✅ Confirmed | `hooks/live-verify-gate.sh`'s `enforcement` and `host_tools` regexes, copied from HEAD, match none of the 15 changed paths (Stage 2.5 claim 14, executed) | security (routed), fact-check | for-orchestrator-synthesis |
| The counter-carry rule is prose-only: no script counts, carries or resets the review-fix iteration | ✅ Confirmed | grep of `scripts/build-loop.sh` and `scripts/lib/rubric-check.sh` at HEAD (Stage 2.5 claim 16b, static; scope: those two scripts) | security (routed), fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No corroborating evidence in domain | fact-check made no performance claim; the diff is workflow and skill prose plus two bats files with fixed-string greps and no loops or queries |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md`, Stage 1 replication paragraph | fact-check 15, api-consistency A3, security 1 | distinct defects merged into one row (A3): each states its own mechanism and fix; no unstated root |
| 2 | `workflows/review-fix-loop.md`, § Hard cap counter paragraphs | fact-check 24, 25, api-consistency A1, A5 | distinct defects: A1 is the owner conflict, C2 the missing source |
| 3 | `skills/code-review/references/rubric.md`, record-finding paragraph | fact-check 20, api-consistency A4, security 2 | distinct defects: A4 is list membership, C1 is lines machinery reads |
| 4 | `skills/code-review/references/rubric.md`, record-tier and immutable-history paragraphs; `docs/reviews/override-log.md`, the branch's row | fact-check final 1, 9; api-consistency final 3; security final 1 | composed into A14: the record tier states no order against the immutable-history exception, so its first use wrote an off-contract row; fix the order, not the row |
| 5 | `workflows/review-fix-loop.md`, counter-carry paragraph | api-consistency final 2; security final 2; fact-check final 12 | distinct mechanisms, one sentence: merged into A19 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
