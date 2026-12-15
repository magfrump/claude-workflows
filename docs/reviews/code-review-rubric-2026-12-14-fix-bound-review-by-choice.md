Commit: 1163216d
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `fix/bound-review-by-choice`, full branch `refs/heads/main...HEAD` (pass 1, `--loop-pass`, at 83802212: fact-check k=1 and the security, performance and api-consistency critics, all on the full branch; no canonical rubric existed, so the loop-pass range fell back to full scope. Pass 2, a confirming pass with no `--loop-pass`, at 1163216d: fact-check k=3 and the same three critics on the full branch; it was not clean, so the loop stays open) | **Reviewed:** 2026-12-14 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification after pass 2's fixes (bc05643f); the fixes are not yet re-reviewed

Delivery mode: self-read. Every agent read the same saved patch of `git diff refs/heads/main...HEAD` (44 KB) and one shared context file; the diff was within the 25k-token inline budget, and was not inlined because repeating it in four prompts would have spent the orchestrating loop's own context. Stage 2.5 (submitted claims) did not run on pass 1 (a loop pass), nor on pass 2: that pass found amber items, so another confirming pass follows, and the two claims its critics routed (security: `srules` checks every path of a self-merge brief; performance: each avoided merge entry saves an owner read) are not promoted to Confirmed Good here. Pass 2 reports: `docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final.md` (merged) with `-final-r1.md`, `-final-r2.md`, `-final-r3.md`, and `docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-final.md`, `docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-final.md`, `docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-final.md`. Pass 1 reports: `docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-p1.md`, `docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md`.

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
| A6 | (pass 2) Step 8 says the floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`, "so that unit comes as a merge entry of its own". For `docs/constraints.md` and `docs/dev-cycle.md` the rules every merge applies refuse the path under either policy and under `--approved` (`scripts/build-loop.sh:1644-1648`), so step 7 files that unit as `stopped` (`skills/dev-cycle/SKILL.md:931-932`; `docs/dev-cycle.md:30-34`), never as a merge entry. Pass 1's fix for A1 introduced the clause. `skills/dev-cycle/SKILL.md:1111-1113` | API consistency / Fact-check | Inconsistent (api-consistency); Incorrect, high confidence, prose only (fact-check claim 4, two of three replicates) | api-consistency F1 + Fact-check. Convergence: api-consistency + fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f takes the route out: the clause now says only that the later unit has its own policy line, from the rules above. The test pin changed with it. |
| A7 | (pass 2) Step 8 says "a host-run file is the next case" and then that such a file self-merges, while the Rules count "their host" as the owner's and the new Rules clause says an edit to what is theirs is asked before the act. Nothing says whether "their host" covers repo files that run on the host, so the two passages can be read as opposite treatments, and step 8 never points at the ask-before-act route for a later change to what is theirs. `skills/dev-cycle/SKILL.md:1113-1116` against `:129-136` | API consistency / Security | Inconsistent (api-consistency); Low (security) | api-consistency F2 + security F1 (and a caveat on fact-check claim 9). Convergence: api-consistency + security | for-author | — | ✅ Fixed (bc05643f) | bc05643f takes both "host-run file" clauses out of step 8. What remains says a glob for a file that runs on their host is its own question, and makes no statement about what self-merges. The Rules' older term "their host" is not this unit's to define. |
| A8 | (pass 2) Step 8's "a path off the floor and off that line self-merges" leaves out that `--merge` also refuses a path not on the brief's `Paths:` line (`scripts/build-loop.sh:1706-1720`). `skills/dev-cycle/SKILL.md:1114-1116` | Fact-check | Mostly accurate (fact-check claim 5, all three replicates) | Fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f removes the sentence; step 8 no longer says which paths self-merge. |
| A9 | (pass 2) The Rules clause says the merge is decided by "the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7)". It leaves out the `Paths:` allowlist, the rules every merge applies and, for a review brief, the owner's answer; and step 7's text never names the never globs. `skills/dev-cycle/SKILL.md:134-137` | API consistency / Fact-check | Minor (api-consistency); Mostly accurate (fact-check claim 9, all three replicates) | api-consistency F4 + Fact-check. Convergence: api-consistency + fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f: the clause now reads "the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them", with no list of checks. |
| A10 | (pass 2) Step 8's "the entry is filed after the spend and authorizes nothing" holds for the run already spent, but a [3] answer re-dispatches the loop, a new spend (`:1038-1040`). `skills/dev-cycle/SKILL.md:1108-1109` | Fact-check | Mostly accurate (fact-check claim 1, one replicate of three) | Fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f: "it is spent before the entry is filed, so no answer to the entry can stop it". |
| A11 | (pass 2) FP-212 says the eight briefs were marked "for quota their loops would spend or a later change to the owner's files"; two of the eight cite only what the change reaches. `docs/failure-patterns.md:354` | Fact-check | Mostly accurate (fact-check claim 15, two replicates of three) | Fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f adds "or what the change reaches" to the symptom. |
| A12 | (pass 2) FP-213's "the moved copy still read status open" is true of the staged copy only: the cycle moved the brief in a second commit after merging main. `docs/failure-patterns.md:355` | Fact-check | Mostly accurate (fact-check claim 16, one replicate of three) | Fact-check | for-author | — | ✅ Fixed (bc05643f) | bc05643f: "while the staged copy still read status open". |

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
| C8 | (pass 2) Step 8 says the record's `8.` line "names the path, as `(review: REASON)`": the prose asks for a path, the placeholder and the records hold a reason. `skills/dev-cycle/SKILL.md:1117-1118` | api-consistency F3 | Minor | for-author | — | ✅ Fixed (bc05643f): "gives the path or the rule that refuses it" |
| C9 | (pass 2) The two record forms cover review by choice and review for a refused path, not review set by the repo's policy (`Build-loop policy: review`). `skills/dev-cycle/SKILL.md:1116-1123` | api-consistency F5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the paragraph is about a brief the policy rules would let self-merge, which a brief under a review policy is not (override-log row, 2026-12-14) |
| C10 | (pass 2) Where the by-choice parenthesis sits beside a rider note or a provenance note on the same brief is not stated; two parentheses satisfy both rules. `skills/dev-cycle/SKILL.md:1120-1123`, `:1135-1137` | api-consistency F6 (and a caveat on fact-check claim 8) | Informational | for-orchestrator-synthesis | — | Won't-Fix: nothing parses the line, and two parentheses satisfy both rules (override-log row, 2026-12-14) |
| C11 | (pass 2) The watch's count command scans every cycle record, so each check re-prints the nine lines of `cycle-2026-12-14.md`, which predate the window and read "(review by choice)" with no reason; read without their date, one of them would fire the watch falsely. `docs/working/research-2026-12-15-bound-review-by-choice.md:277` (the loop's own record, which a later cycle acts on) | performance F1 | Informational | for-author | — | ✅ Fixed (bc05643f): the watch text says lines from records outside the window are not counted and cannot fire it |
| C12 | (pass 2) The skill's growth is now 2,530 bytes (about 630 tokens) a read, not the 510 tokens the declined row C6 names; the critic says the settled call stands and only the figure is stale. `docs/reviews/override-log.md` (this branch's third row) | performance F2 | Informational | for-orchestrator-synthesis | `fix/bound-review-by-choice` / 2026-12-14 Won't-Fix (inherited) | ✅ Fixed (bc05643f): the override-log row now gives the measured figure, 2,372 bytes (about 590 tokens) after the pass 2 fixes |
| C13 | (pass 2) The research doc's "What exists" policy summary and its note that merging work that edits the owner's files "is the floor's" case leave out the rules every merge applies. `docs/working/research-2026-12-15-bound-review-by-choice.md:14,183` (the loop's own record) | Fact-check (claim 18) | Mostly accurate | for-author | — | ✅ Fixed (bc05643f): "What exists" names the rules every merge applies; the design note no longer says the case is the floor's |
| C14 | (pass 2) The research doc ticks constraint C3's success line (the diff lists only the skill, the test, the library, the brief and this unit's own docs and reviews), but the diff also appends three rows to the shared `docs/reviews/override-log.md`. `docs/working/research-2026-12-15-bound-review-by-choice.md:73,90` (the loop's own record) | Fact-check (claim 19, one replicate) | Mostly accurate | for-author | — | ✅ Fixed (bc05643f): the success line names the override-log rows |
| C15 | (pass 2) This rubric's Confirmed Good rows cited 83802212's line numbers, and one quoted the rider wording 14555a93 replaced. (the loop's own record) | Fact-check (claim 21) | Mostly accurate | for-author | — | ✅ Fixed: the rows below are rewritten against 1163216d by this pass |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-one-decision-entries` / 2026-12-01 | `review by choice:` reads like a brief key line, nothing reads it, and it sits after the `brief` convention's fingerprinted block, `skills/dev-cycle/SKILL.md` step 8 (api-consistency) | 🟢 Consider → Won't-Fix | "The brief asks for a sentence holding those words; inside the block it would need a migration line in gate code. Revisit trigger: a reader that greps briefs for it." | Inherited — not re-flagged. This diff keeps the token and its place; the new reader it adds greps cycle records, not briefs, so the revisit trigger has not fired. |
| `feat/dev-cycle-one-decision-entries` / 2026-12-01 | The Rules bullet is named "One decision per entry" while the global rule is "One judgment per entry", `skills/dev-cycle/SKILL.md` Rules (api-consistency) | 🟢 Consider → Won't-Fix | "The bullet names the global rule it applies." | Inherited — not re-flagged. |
| `fix/bound-review-by-choice` / 2026-12-14 | This loop's own three rows from pass 1 (rubric C3, C5, C6: commit e808eecc's "one sentence"; FP-212's cause category; the paragraph's size) | 🟢 Consider → Won't-Fix | as each row says | Inherited on pass 2 — not re-flagged; the performance critic re-measured C6's size and kept the call (row C12). |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With a `git mv` of a brief staged and uncommitted, merging a main that changes that brief refuses; with the rename committed first the merge succeeds and the moved file reads `Status: done` | ✅ Confirmed | `skills/dev-cycle/SKILL.md:788` — "a `git mv` still staged when main is merged into WT makes that merge"; scratch-repo probes on git 2.39.5 with step 9's merge flags, by each of the three replicates: exit 2 with the rename staged, exit 0 with it committed. Final FC claim 11 (executed) | Fact-check | for-orchestrator-synthesis |
| The `brief` and `record` convention fingerprints are the same on the branch as on main | ✅ Confirmed | `bash scripts/lib/migrations.sh check` → exit 0; `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70` from both trees. Final FC claim 17 (executed) | Fact-check | for-orchestrator-synthesis |
| No script or test parses the content of a cycle record's `8.` line | ✅ Confirmed | `rg` over `scripts/`, `hooks/` and `test/` → only the template pin and `8. briefs: none` fixtures (`test/scripts/build-loop-orchestrator.bats:800,1032,1642`). Final FC claim 6 (executed) | Fact-check | for-orchestrator-synthesis |
| The bats case passes, and each of the three passages has its own failing assertion if removed | ✅ Confirmed | `test/scripts/build-loop-orchestrator.bats:542` — `@test "SKILL.md bounds review by choice …`; `bats --filter 'bounds review by choice'` → `ok 1`; two replicates removed each passage in turn on a scratch copy and got `missing: <passage>` each time. Final FC claim 13 (executed) | Fact-check | for-orchestrator-synthesis |
| The option labels the step 8 paragraph names match the merge entry step 7 defines | ✅ Confirmed | `skills/dev-cycle/SKILL.md:930-931` — "Options **[1] merge**, **[2] drop**, **[3] changes"; Final FC claim 7 (static; scope covers the row) | Fact-check | for-orchestrator-synthesis |
| A merged brief not yet moved to `closed/` holds no build-loop slot | ✅ Confirmed | `skills/dev-cycle/SKILL.md:225-226` — "unless it is under `closed/` or `--check-brief` prints `done` or `dropped` for it". Final FC claim 11 (static; its scope covers the next iteration's check), read also by the performance critic | Fact-check + performance | for-orchestrator-synthesis |
| The self-merge floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md` | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh:1012-1017` — `elif isstart "$1"; then TRUTH_WHY="instr"` … `docs/dev-cycle.md ]]; then TRUTH_WHY="settings"` … `docs/constraints.md ]]; then TRUTH_WHY="user"` … `^docs/(decisions|human-author)/`. Final FC claim 3 (static; scope covers the row) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

Pass 1 (at 83802212):

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:1108-1112` | FC claim 21, security F1, api-consistency F1 | distinct defects: all three state the same defect and the same fix (name the floor's own set); merged into A1 |
| 2 | `skills/dev-cycle/SKILL.md:134-137` | FC claim 14, security F2, api-consistency F2 | distinct defects: each fragment states its mechanism in full; merged into A2. The joint consequence with cluster 1 (a self-merged brief's pick that touches a host-run file lands with a record line only) is stated by security F2 itself and predates this diff |
| 3 | `skills/dev-cycle/SKILL.md:784-787` | FC claims 15-18, api-consistency F3 | distinct defects: one defect, stated in full by both; merged into A3 |
| 4 | `skills/dev-cycle/SKILL.md:1114-1117` | FC claim 26, api-consistency F4, performance F1 | distinct defects: F4 is about the form's wording, the performance note about its size |
| 5 | `docs/working/research-2026-12-15-bound-review-by-choice.md:276` | FC claim 12b, api-consistency F4 | distinct defects: one defect, stated by both; merged into A4 |
| 6 | `docs/failure-patterns.md:354` | FC claim 1, api-consistency F6 | distinct defects: the count wording (A5) and the category (C5) are independent |

Pass 2 (at 1163216d):

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 7 | `skills/dev-cycle/SKILL.md:1108-1118` | final FC claims 1, 4, 5; security F1, F2; api-consistency F1, F2, F3 | distinct defects: the wrong route (A6), the host-run wording (A7), the missing `Paths:` condition (A8), the spend wording (A10) and the path-or-reason wording (C8) each state their own mechanism and fix. They share a cause no fragment needed to state: the pass-1 fix added specific claims about the gate to a sentence that needed none |
| 8 | `skills/dev-cycle/SKILL.md:134-139` | final FC claims 9, 10; api-consistency F4; security F2 | distinct defects: one defect (A9), stated in full by the fact-check and the api critic |
| 9 | `docs/failure-patterns.md:354-355` | final FC claims 15, 16 | not qualifying: one source |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
