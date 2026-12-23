Commit: 0b5479ec
Fact-check runs: 1, 3, 3, 3, 3

# Code Review Rubric

**Scope:** `feat/git-exec-state-c2`, dispatch 4, after the owner's answer Q-448 [1]: fix ambers A15-A18 of dispatch 3's pass as that rubric proposed, then one final confirming review. That fix is 0b5479ec. This is the granted final confirming pass (no `--loop-pass`, k=3), full branch `e9e38cce...0b5479ec` with `docs/reviews/` left out. Dispatch 3's version of this file is in its history at a4824f33. Delivery mode: self-read (the diff is about 27k tokens, over the 25k budget): a shared context file and the saved diff, read whole by every agent. | **Reviewed:** 2026-12-09 | **Status: 🟡 not clean, at the granted bound and the brief's last dispatch: escalate (below)**

Reports (all in `docs/reviews/`): `code-fact-check-report-2026-12-09-git-exec-state-c2-d4-r{1,2,3}.md`, `security-review-2026-12-09-git-exec-state-c2-d4.md`, `performance-review-2026-12-09-git-exec-state-c2-d4.md`, `api-consistency-review-2026-12-09-git-exec-state-c2-d4.md`, `architecture-review-2026-12-09-git-exec-state-c2-d4.md`. The replicates were merged most-severe-wins into this rubric and the shared context; no separate merged report was written (as in dispatches 2 and 3).

## Carried forward from dispatch 3 (a4824f33)

| Row there | Disposition here |
|---|---|
| A15 (entry reader skipped or misread objection shapes) | ✅ Fixed in 0b5479ec for the twelve named shapes, each tested (r1, r2, r3 executed); the class is not closed: A19 |
| A16 (lowercase ID in an answers file) | ✅ Fixed in 0b5479ec, tested (r1, r2, r3 executed) |
| A17 (`ANS_WHY` missing from the header list) | ✅ Fixed (r1, r2, r3: the list is complete) |
| A18 (stale size tally) | ✅ Fixed (699, exact per r1, r2, r3); a second stale count in the same section: A20 |
| A7, A8, A10 (acknowledged) | Carried unchanged, with their revisit triggers |
| C22-C30 | Carried unchanged; dispatch 4 touched none of their code (performance, api, architecture). C29 now also has security F2 (below) |

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A19 | The accept rule is default-allow over text it does not parse. A line that neither starts `ID:`, nor matches the answer-label regexes, nor holds the ASCII token of the ID prints nothing, so it cannot decline. Executed end to end under an entry reading `seen` with the current hash, each of these wrote the baseline: `1. **Answer:** [2]`, `- [ ] Answer: [2]`, `#### Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]`, `**Answers:** [2]`, `**Owner answer:** [2]`, `**Reply:** [2]`, a table row whose cells are `Answer` and `[2]`, `~~Answer: [2]~~`, `- **Answering "x" (date):** [2]` (a shape main's archive has used, :768), a bare `No, revert this.`; in an answers file, `Q‑001: [2]` (non-ASCII hyphen) and a second line under `Q-001: seen`. `scripts/lib/git-exec-state.sh:117-128, 140-148, 175-207` | Security (approval) | Medium | fact-check r1, r2, r3 (escalation, executed); security F1 (executed); architecture 1 (Coupling); api 2 | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | Not fixed: the granted bound is spent and this was the brief's fourth and last dispatch. The reviewers agree another shape fix will not converge, because the reader lists what an objection looks like. Two converging designs are named: (a) an allowlist, accepting only when every non-blank line added to the entry after the commit that filed it reads seen, [1] or keep (architecture's option C diffs the entry against its as-filed blob, with prior art in `build-loop.sh`'s `cleared()`), plus the same rule for continuation lines in answers files and Unicode hyphens folded; or (b) merge as is, with the class named accurately in the residuals (A20). Weighing (security): the section only reports and enforces nothing, the owner saw the change in the entry they answered, and deleting the baseline re-flags it. |
| A20 | Docs understate or misstate the rule: the research doc's residual (`docs/working/research-2026-12-07-git-exec-state-c2.md:129`) gives only a bare-prose example of an unread objection, so a reader takes the gap to be smaller than A19; `:39` and the lib comment (`git-exec-state.sh:111-115`) say "a parenthesis allowed before" the colon where the regex allows any non-letter text, and "per line that answers or names ID" holds only under the reader's own rule; `:43` and `skills/dev-cycle/SKILL.md:447` say a label-shaped line "always declines" (not when it reads seen, [1] or keep); `:47`'s unit B "about 450 now" is about 556. | Docs | Mostly accurate; one Stale | fact-check r1, r2, r3; api 4 | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | Wording fixes, not made (bound spent). Under option (b) of A19 they are the merge's precondition. |
| A7 | Value hashes are 64 unsalted bits. | Security (secrets) | Medium | dispatch 1 security 3b | for-author | — | 🟡 Acknowledged | Carried. Revisit trigger: a repo the dev cycle runs in has a remote URL with a password rather than a token, or a 7c entry is posted outside the owner's repos. |
| A8 | No decision-log row records the scan's two roles (host tool and image gate code). | Architecture | Coupling | dispatch 1 architecture 2 | for-author | — | 🟡 Acknowledged | Carried. `docs/decisions/` belongs to the cycle; the research doc's "For the dev cycle" asks for the row on landing. Revisit trigger: this branch's merge entry. |
| A10 | Hooks in an embedded repo under a relative global `core.hooksPath` (or `core.attributesFile`) are not recorded. | Security (detection) | Medium | dispatch 2 security 2 | for-author | — | 🟡 Acknowledged | Carried. Revisit trigger: any accepted baseline whose global config holds a relative `core.hooksPath` or `core.attributesFile`, or a 7c entry listing a change to one. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C31 | The answer-label regex is now restated a third time (`git-exec-state.sh:126`); the pin test (`build-loop-orchestrator.bats:1207-1209`) and the "change all of them together" list (`dev-cycle-read.sh:1158`) do not name the lib, so a label added to `ANSWER_AWK` would go unread here (fails open). Add the lib to both, or move the label test into `LABEL_AWK`. | architecture 2 | Minor | for-author | — | 🟢 Open |
| C32 | The entry reader calls `label_text("**" k)` on lowercased, possibly non-bold text, beyond the function's documented contract; every traced case fails closed. | architecture 3 | Info | for-author | — | 🟢 Open |
| C33 | A `declined:` caused by the agent's own entry text (a body line naming the ID) is worded and routed as the owner's objection (SKILL.md:447 sends it to revert or a new entry). Name the reading in the message, and a skill clause to remove an agent-written line and rerun. | api 1 | Minor | for-author | — | 🟢 Open |
| C34 | The `ID:` test strips only `- ` and is case-sensitive while the label test strips `-*+>_` and folds case, so `* Q-001: seen` or `q-001: seen` reads mentioned and declines a real acceptance (fails closed, as `ANSWER_AWK` and `GES_FILE_AWK` do). | api 3 | Info | for-author | — | 🟢 Open |
| C35 | In bats case 7's A15 loop the answers file still holds `q-001: [2]`, so only the exact-line message assertion tests the entry reader; clear the file first. | fact-check r2 | Info | for-author | — | 🟢 Open |
| C29 | An answer starting `seen` accepts even when the rest objects (`seen, but revert the alias`, executed in the entry and an answers file). | security F2; dispatch 3 security 3 | Info | for-author | — | Acknowledged (Q-434 [2]'s chosen rule); security asks that it be its own one-judgment question if A19 goes to the owner |

---

## Cap decision: escalate

Q-448 [1] granted one iteration past dispatch 3's escalation: the fix as the rubric proposed, then one final confirming review. That review is this pass. It is not clean: A19 and A20 are open with no qualifying note, and A19 is in the property the loop exists for (no baseline over an objection), so an acknowledgement would not qualify. Split does not apply. This was the brief's fourth and last dispatch, so the decision left is the owner's: merge with A19 and A20 as known issues, or keep the brief open for a redesign (A19's option (a)) outside this dispatch budget. Decision: **escalate**. No fix follows this decision.

## Iterations (dispatch 4)

1. The fix (0b5479ec): A15's rule (the answers-file rule applied to the entry, with `ANSWER_AWK`'s bold-label extraction factored into `LABEL_AWK` and shared), A16's case-insensitive scans, A17, A18, each tested (bats case 7 fails against the dispatch-3 lib).
2. The granted final confirming pass (k=3, 0b5479ec): 0 red, 2 open amber (A19, A20), 5 new green.

## Remaining Must Fix

None.

## Remaining Must Address

A19 (the accept rule reads only listed objection shapes), A20 (doc wording). A7, A8 and A10 are acknowledged with revisit triggers.

## Convergence diagnosis

Every amber since dispatch 2 (A4, A12, A15, A16, A19) is one more row of the same table: owner text in a shape the readers do not list. The answers-file side and the entry side now share one rule, but the rule is a denylist of objection shapes over free prose, which has no closed grammar, so each pass finds more. Three reviewers (security, architecture, and the fact-check's goal note) say so independently. Only a change of rule converges: accept only lines that read seen, [1] or keep among those added after filing.

## Recommended action

The owner's choice: [1] merge with known issues, the doc wording of A20 fixed in the merge and A19 to the roadmap as a redesign follow-up; or [2] keep open and build A19's allowlist rule as a new, reviewed unit.

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q076` / 2026-09-27 | The exit scan does not walk a bare-layout repo in a working-tree dir not named `.git` | 🟢 Consider → Defer (documented limit) | Per-repo cost; the scan is a tripwire | Inherited by section 7c; not re-flagged. |
| `integrate/q076` / 2026-09-27 | Scan cost grows with embedded repos | 🟢 Consider → Defer | Fail-closed by design | Inherited; C1 carries it. |

---

## ✅ Confirmed Good

Each rests on at least one fact-check replicate's executed verdict:
- `LABEL_AWK` leaves `ANSWER_AWK`'s output unchanged: 0 differences on r1's 9093 generated entries, r2's 22 shapes and all 400 real IDs on main, and r3's 616-line set, including the no-colon case (it skips and reads on). Each consumer (`check_answer`, `board-collect.sh:104`, `questions.sh:975`, `build-loop.sh:3007`) builds one `label_text` (r1, r2, r3 executed).
- The twelve A15 shapes and `q-001: [2]` decline; case 7 fails against the dispatch-3 libs (r1, r2, r3 executed).
- The five reader-lib suites pass, 362 cases (r1, r2, r3 executed; one concurrent-run flake in r1, `board.bats` #200, passes alone).

---

## ⚠️ Unverified Findings

All findings' evidence resolved. Stage 2.5 did not run: the pass already escalates on A19, so the security and performance critics' routed endorsements (the refactor's effect on gate code, reads running nothing, no timing regression) stay *pending execution verification* and back no row above.

---

## ⏭️ Skipped Core Critics

None skipped. Architecture ran because dispatch 4 moves a shared function into the reader lib. Test-strategy did not run: the tests changed with the source.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh:117-128` | fact-check escalation (r1, r2, r3); security F1; architecture 1; api 2 | composed into A19 already: security F1 and architecture 1 each state the one root (a denylist over unparsed text); no new row |
| 2 | `scripts/lib/git-exec-state.sh:110-128` comments, research doc :39-:47, :129 | fact-check 5b, 7a, 7b, 3, 4b; api 4 | distinct defects (wording), grouped as A20 |
| 3 | `scripts/lib/git-exec-state.sh:124-127` | architecture 2, 3; api 3 | distinct defects: a pin gap (C31), a contract note (C32), a prefix asymmetry (C34) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note.
