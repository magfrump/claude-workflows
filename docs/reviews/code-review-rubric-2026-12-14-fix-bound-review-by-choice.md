Commit: 83802212
Fact-check runs: 1

# Code Review Rubric

**Scope:** `fix/bound-review-by-choice`, full branch `refs/heads/main...HEAD` (pass 1, `--loop-pass`, at 83802212: fact-check k=1 and the security, performance and api-consistency critics, all on the full branch; no canonical rubric existed, so the loop-pass range fell back to full scope) | **Reviewed:** 2026-12-14 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification after pass 1's fixes (14555a93); the fixes are not yet re-reviewed

Delivery mode: self-read. Every agent read the same saved patch of `git diff refs/heads/main...HEAD` (44 KB) and one shared context file; the diff was within the 25k-token inline budget, and was not inlined because repeating it in four prompts would have spent the orchestrating loop's own context. Stage 2.5 (submitted claims) did not run: this was a loop pass. Reports: `docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md`.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note**. A qualifying note
does not just explain the finding — it records where the deferred work will be found
again, so a yellow finding cannot get lost in the codebase: either (a) a **discoverable
TODO** — a `TODO` comment in code at the finding's site, or a tracked follow-up entry
(issue, `docs/working/questions.md` entry, or similar) the note links to — or (b) a
**concrete revisit trigger** — a named, observable condition under which the finding must
be reopened (e.g. "if this handler starts accepting user uploads", "if p99 > 200ms"). A
note with neither ("known, acceptable for now") is not qualifying; the row stays open for
[next-action derivation](chat-synthesis.md#next-action-derivation).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Step 8's second non-reason says "a change in an owner file (the later unit that makes that change is stopped by the self-merge floor on its own, and gets its own entry)". "Owner file" is defined nowhere in the skill; the Rules' own list of what is the owner's includes "their host", and the floor (`scripts/lib/dev-cycle-read.sh:1090-1107`) does not refuse host-run files (`install.sh`, `hooks/`), which `docs/dev-cycle.md:49-55` says self-merge. A cycle that believes the sentence expects a later unit to be held that will in fact self-merge, or reads a host-run file as an owner file and concludes review by choice is justified. `skills/dev-cycle/SKILL.md:1108-1110` | API consistency / Security / Fact-check | Inconsistent (api-consistency); Low (security); Mostly accurate (fact-check claim 21) | api-consistency F1 + security F1 + Fact-check. Convergence: api-consistency + security + fact-check | for-author | — | ✅ Fixed (14555a93) | 14555a93 names the files the floor refuses and says a host-run file off the floor and off the never line self-merges; "owner file" is gone from the skill. |
| A2 | The Rules clause says the merge of finished work is decided by "the brief's policy lines and the self-merge floor … (step 8)" and that "a loop's pick inside that work is still put to it (step 7)". It leaves out the never globs, which step 8 always pairs with the floor; the floor is applied at step 7's `--merge`, not in step 8; and step 7 puts a pick to the test only in a merge entry (`:942-944`), while a self-merged brief's pick is named under its `merged` line, not tested (`:945-946`). With more briefs written self-merge, the sentence tells the cycle a pick is tested where it is only named. `skills/dev-cycle/SKILL.md:134-137` | API consistency / Security / Fact-check | Minor (api-consistency); Low (security); Mostly accurate (fact-check claim 14) | api-consistency F2 + security F2 + Fact-check. Convergence: api-consistency + security + fact-check | for-author | — | ✅ Fixed (14555a93) | 14555a93: the `Policy:` line, the floor and the never globs decide the merge; a pick is tested where a merge entry names it and named under a self-merged brief's `merged` line. |
| A3 | Step 6's rider says a brief step 7 merges "is moved only after main has been merged into WT (step 9)". Step 9 commits (`:1339-1341`) before it merges main, so in the documented order a staged move is already committed when that merge runs, and no step after the merge stages a move; step 6 runs before step 7, so its own check never sees a same-iteration merge as `done`. The sentence invites a move point no step has; only its last clause ("the next iteration's check moves it") describes what can happen. `skills/dev-cycle/SKILL.md:784-787` | API consistency / Fact-check | Minor (api-consistency); Mostly accurate (fact-check claim 17) | api-consistency F3 + Fact-check. Convergence: api-consistency + fact-check | for-author | — | ✅ Fixed (14555a93) | 14555a93: the brief is not moved in the iteration that merges it; the next iteration's check moves it. |
| A4 | The record form `(review by choice: REASON)` does not say it needs a parenthesis of its own, and the watch's count command in the research doc (`rg -n '^8\. briefs: .*\(review by choice' …`) finds only 3 of the 8 by-choice briefs in `docs/working/cycles/cycle-2026-12-14.md`: the other five are written as the last clause of a longer parenthesis ("(…; review by choice)"). A cycle that drifts from the prescribed form, the case the watch's Reverse trigger exists for, would not be counted. `skills/dev-cycle/SKILL.md:1115-1117`, `docs/working/research-2026-12-15-bound-review-by-choice.md:276` | API consistency / Fact-check | Minor (api-consistency); Incorrect, high confidence, on a doc a later cycle acts on (fact-check claim 12b) | api-consistency F4 + Fact-check. Convergence: api-consistency + fact-check | for-author | — | ✅ Fixed (14555a93) | 14555a93: the form sits in a parenthesis of its own, and the watch's count reads every `8.` line holding the words (the form's REASON may still hold `;`: nothing parses the line, and the watch reads each line whole). |
| A5 | FP-212's symptom reads as if all six by-choice merge entries reached the owner because of the label. The cited source's own table (`docs/working/dd-question-entry-beliefs.md:20-25`) shows Q-470 was review by the gate and three more reached the owner through a floor refusal anyway; only two (Q-465, Q-467) existed for no other cause. `docs/failure-patterns.md:354` (the research doc repeats it at `:21`) | Fact-check | Mostly accurate (fact-check claims 1 and 5) | Fact-check | for-author | — | ✅ Fixed (14555a93) | 14555a93 rewords FP-212 and the research doc: of the six entries, five held no decision and two existed for no other cause. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc says candidate 10 would have the cycle rewrite a brief's `Policy:` line, "which `--cycle-diff` refuses"; `cycle_rules` (`scripts/build-loop.sh:2926-3034`) has no rule on that line. Only one pruning reason of a rejected candidate, which constraint C3 also prunes. `docs/working/research-2026-12-15-bound-review-by-choice.md:109` (the loop's own record) | Fact-check (claim 8) | Incorrect (medium confidence) | for-author | — | ✅ Fixed (14555a93) |
| C2 | The research doc's docs-sweep sentence says the `rg -n 'by choice' …` command finds only the two new lines and that `docs/working/plan-build-loop-handoff.md` "does not hold the words"; it prints a third, unrelated line at that file's `:73`. `docs/working/research-2026-12-15-bound-review-by-choice.md:233` (the loop's own record) | Fact-check (claim 10) | Incorrect (high confidence) | for-author | — | ✅ Fixed (14555a93) |
| C3 | Commit e808eecc's message says step 6 "gains one sentence"; it gained two. (the loop's own record; the commit is unmerged) | Fact-check (claim 30) | Mostly accurate | for-author | — | Won't-Fix: a build loop never rewrites its branch's history; 14555a93 replaces both sentences and its message says so (override-log row, 2026-12-14) |
| C4 | "plain review" is a new term with no record form in the skill; the records already write `(review: REASON)`, and the skill now prescribes only the by-choice form. `skills/dev-cycle/SKILL.md:1112-1113` | api-consistency F5 | Informational | for-author | — | ✅ Fixed (14555a93): the record form `(review: REASON)` is named beside the by-choice form |
| C5 | FP-212's `cause:overbroad-guard` is a loose fit; `instruction-drift` ("one was read as permission for less") is arguably closer. `docs/failure-patterns.md:354` | api-consistency F6 | Informational | for-author | — | Won't-Fix: review held back work that could have merged, which is the category's "rejected legitimate input as well"; the critic calls the pair defensible (override-log row, 2026-12-14) |
| C6 | The skill text grows 2,039 bytes (about 510 tokens, 1.75%) on every dev-cycle iteration's read. The critic recommends no change: one avoided merge entry repays it. `skills/dev-cycle/SKILL.md:1101-1117` | performance F1 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the critic's own recommendation is no change (override-log row, 2026-12-14) |
| C7 | The research doc's "What exists" list of the never-line paragraph's accepted costs omits `patterns/`, which `docs/dev-cycle.md:49-55` names. `docs/working/research-2026-12-15-bound-review-by-choice.md:14` (the loop's own record) | Fact-check (annotation on verified claim 3) | Verified, with a caveat | for-author | — | ✅ Fixed (14555a93) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-one-decision-entries` / 2026-12-01 | `review by choice:` reads like a brief key line, nothing reads it, and it sits after the `brief` convention's fingerprinted block, `skills/dev-cycle/SKILL.md` step 8 (api-consistency) | 🟢 Consider → Won't-Fix | "The brief asks for a sentence holding those words; inside the block it would need a migration line in gate code. Revisit trigger: a reader that greps briefs for it." | Inherited — not re-flagged. This diff keeps the token and its place; the new reader it adds greps cycle records, not briefs, so the revisit trigger has not fired. |
| `feat/dev-cycle-one-decision-entries` / 2026-12-01 | The Rules bullet is named "One decision per entry" while the global rule is "One judgment per entry", `skills/dev-cycle/SKILL.md` Rules (api-consistency) | 🟢 Consider → Won't-Fix | "The bullet names the global rule it applies." | Inherited — not re-flagged. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With a `git mv` of a brief staged and uncommitted, merging a main that changes that brief refuses; with the rename committed first the merge succeeds and the moved file reads `Status: done` | ✅ Confirmed | `skills/dev-cycle/SKILL.md:786` — "a `git mv` staged when that merge runs makes it refuse"; scratch-repo probe on git 2.39.5 with step 9's merge flags: exit 2 with the rename staged, exit 0 with it committed. FC claim 16 (executed) | Fact-check | for-orchestrator-synthesis |
| The `brief` and `record` convention fingerprints are the same on the branch as on main | ✅ Confirmed | `bash scripts/lib/migrations.sh check` → exit 0; `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70` from both trees. FC claim 6 (executed) | Fact-check | for-orchestrator-synthesis |
| No script or test parses the content of a cycle record's `8.` line, so the prescribed `(review by choice: REASON)` text cannot be refused or misread by a check | ✅ Confirmed | `rg` for `briefs:` and `review by choice` in `scripts/` → no parser of `8.` content; tests read only `8. briefs: none` fixtures and the template line (`test/scripts/build-loop-orchestrator.bats:799,1031,1641`). FC claim 26 (executed) | Fact-check | for-orchestrator-synthesis |
| The new bats case passes, and each of the three passages has its own failing assertion if removed | ✅ Confirmed | `test/scripts/build-loop-orchestrator.bats:542` — `@test "SKILL.md bounds review by choice …`; `bats --filter 'bounds review by choice'` → `ok 1`. FC claim 27 (executed; the removal cases reasoned from the assertions, not mutation-run) | Fact-check | for-orchestrator-synthesis |
| The option labels the step 8 paragraph names match the merge entry step 7 defines | ✅ Confirmed | `skills/dev-cycle/SKILL.md:928-929` — "Options **[1] merge**, **[2] drop**, **[3] changes needed**". FC claim 25 (static; scope covers the row) | Fact-check | for-orchestrator-synthesis |
| A merged brief not yet moved to `closed/` holds no build-loop slot and is not counted in step 8's queue | ✅ Confirmed | `skills/dev-cycle/SKILL.md:222-224` — "unless it is under `closed/` or `--check-brief` prints `done` or `dropped` for it". FC claim 18 (static; scope covers the next iteration's check), read also by the performance critic | Fact-check + performance | for-orchestrator-synthesis |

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
| 1 | `skills/dev-cycle/SKILL.md:1108-1112` | FC claim 21, security F1, api-consistency F1 | distinct defects: all three state the same defect and the same fix (name the floor's own set); merged into A1 |
| 2 | `skills/dev-cycle/SKILL.md:134-137` | FC claim 14, security F2, api-consistency F2 | distinct defects: each fragment states its mechanism in full; merged into A2. The joint consequence with cluster 1 (a self-merged brief's pick that touches a host-run file lands with a record line only) is stated by security F2 itself and predates this diff |
| 3 | `skills/dev-cycle/SKILL.md:784-787` | FC claims 15-18, api-consistency F3 | distinct defects: one defect, stated in full by both; merged into A3 |
| 4 | `skills/dev-cycle/SKILL.md:1114-1117` | FC claim 26, api-consistency F4, performance F1 | distinct defects: F4 is about the form's wording, the performance note about its size |
| 5 | `docs/working/research-2026-12-15-bound-review-by-choice.md:276` | FC claim 12b, api-consistency F4 | distinct defects: one defect, stated by both; merged into A4 |
| 6 | `docs/failure-patterns.md:354` | FC claim 1, api-consistency F6 | distinct defects: the count wording (A5) and the category (C5) are independent |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
