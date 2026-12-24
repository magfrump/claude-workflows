Commit: dd2a8ba3
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/one-clean-pass-ends-loop, main...HEAD | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber; no pass read the fixes to rows A18, A19 and C13 to C16. Single-sample review; absence of findings is not an attestation

- **Pass 1** (iteration 1 of 3, `--loop-pass`, full branch at fbbb2a3d): one fact-check run, then security and API consistency in parallel, self-read delivery from one shared block. Rows A1 to A10 and C1 to C7.
- **Pass 2** (iteration 2 of 3, a confirming pass: full branch at 290fac81, no `--loop-pass`): three fact-check runs, then security and API consistency in parallel, self-read delivery from one shared block. No red. Rows A11 to A17 and C8 to C12. Its fixes send the loop to a third pass, which is the last. Security's four claims marked for a fact-check are checked in that pass, against the changed text.
- **Pass 3** (iteration 3 of 3, the last, a confirming pass: full branch at dd2a8ba3): three fact-check runs, security and API consistency in parallel, then one fact-check of security's routed claims, self-read delivery. No red. Rows A18, A19 and C13 to C16, all fixed. The loop ends on exit 3 of the text under review: last pass's findings fixed.
- **Re-fire:** A18 is part of A2 come back. 05659553 fixed the overlap by naming the tier in exit 2, and dd2a8ba3 lost it again when it widened exit 2 to waived and split findings. The deeper cause: each exit carried its own tier wording. The tier is now stated once, above the three exits, with a pin.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

"Loop doc" is `workflows/review-fix-loop.md`, section "Exit conditions" unless another is named. "Research doc" is `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md`. "This commit" is the one that adds the row.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Loop doc: exits 2 and 3 can end a loop on a pass that is not the confirming one, so critics may never have read the branch; a clean third loop pass meets no exit | API consistency | Inconsistent, Medium | api-consistency F1, security 1, fact-check claim 5 | for-author | — | Fixed in 05659553 | — |
| A2 | Loop doc: a loop can end on exit 2 with fixes no pass read and nothing saying so; exits overlap when a Consider item is left | API consistency | Inconsistent, Medium | api-consistency F2, security 2, fact-check claim 16 | for-author | — | Fixed in 05659553 | — |
| A3 | Loop doc: a pass whose Must Address findings are all acknowledged, none fixed, has no clear exit | API consistency | Inconsistent | api-consistency F3 | for-author | — | Fixed in 05659553 | — |
| A4 | `scripts/build-loop.sh`, `loop_prompt`: the ready marker is allowed "once the review-fix loop is clean", which exits 2 and 3 are not | API consistency | Inconsistent | api-consistency F4 | for-orchestrator-synthesis | — | Acknowledged | Gate code outside the brief. Tracked in the research doc, "For the dev cycle" item 2, with the replacement wording. Revisit trigger: the next edit of `loop_prompt` |
| A5 | Loop doc, "Flag only": "Accept and document … exit the loop" is an exit outside the exit conditions; `guides/completion-signals.md` leaves out the cap gate's decision | Docs | Mostly accurate | fact-check claim 1, security 3, api-consistency F7 | for-author | — | Fixed in 05659553 | — |
| A6 | Research doc: the probes are said to test the installer's manifest; it is the launcher's, and only one reads the firewall listing | Docs | Incorrect | fact-check claim 14 | for-author | — | Fixed in 05659553 | — |
| A7 | Research doc: the failure-pattern line lists 2 of the 16 entries its keywords return without saying so | Docs | Mostly accurate | fact-check claim 7 | for-author | — | Fixed in 05659553 | — |
| A8 | Research doc and commit fbbb2a3d: "exit 2 no longer covers a pass whose findings were fixed" is true only before the third pass | Docs | Mostly accurate | fact-check claim 10 | for-author | — | Fixed in 05659553 (the doc; the message cannot be edited) | — |
| A9 | `workflows/pr-prep.md`, step 3 checklist: two lines still restate the old rule | Docs | Mostly accurate | fact-check claim 12 | for-author | — | Fixed in 05659553 | — |
| A10 | Research doc: "each would now run one more" is true of ten of the 11 loops, which are those that stopped at pass 2 | Docs | Mostly accurate | fact-check claim 21 | for-author | — | Fixed in 05659553 | — |
| A11 | Loop doc: a Must Fix closed by the owner's waiver or by a split meets no exit, so the loop reaches the cap gate, which main's text did not do | API consistency | Inconsistent | api-consistency F1, security 4, fact-check claim 11 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A12 | Loop doc: a finding that comes back on the last pass meets exits 1 and 3 | Docs | Mostly accurate | fact-check claim 12, api-consistency F2 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A13 | Loop doc: exit 2 calls itself a conditional pass, which the rubric says only while an amber is open | Docs | Mostly accurate | fact-check claim 13, api-consistency F3 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A14 | `test/skills/review-fix-discipline.bats`: a test name says the quick reference does not restate the rule, but only pr-prep is checked | Docs | Mostly accurate | fact-check claim 7 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A15 | `workflows/pr-prep.md`, step 3b: a fix after the final pass is left for a next pass that does not exist | Docs | Mostly accurate | fact-check claim 9, api-consistency F4 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A16 | `guides/README.md`: the quick reference is described as "exit when clean" | Docs | Mostly accurate | fact-check claim 1, api-consistency F5 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A17 | `guides/pr-review-doc-inclusion.md`: leaves out the cap gate's decision | Docs | Mostly accurate | fact-check claim 5, api-consistency F5 (pass 2) | for-author | — | Fixed in dd2a8ba3 | — |
| A18 | Loop doc, exit 2: "a finding ships unfixed" names no tier, so a declined Consider item makes two exits hold (re-fire of A2) | API consistency | Inconsistent | api-consistency F1, fact-check claims 4 and 21 (pass 3) | for-author | — | Fixed in this commit | — |
| A19 | `workflows/parallel-worktrees.md`: an item "merges as soon as it is clean", which exits 2 and 3 are not | Docs | Mostly accurate | fact-check claim 6, api-consistency F4 (pass 3) | for-author | — | Fixed in this commit | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Loop doc: "new" is defined further down as excluding a finding a fix introduced | api-consistency F5 | Minor | for-author | — | Fixed in 05659553 |
| C2 | Loop doc: only exit 3 allows for a granted bound | api-consistency F6, security 2 | Minor | for-author | — | Fixed in 05659553 |
| C3 | Loop doc: after exit 3 no later pass marks a fixed row the fixing commit missed | api-consistency F8 | Minor | for-author | — | Fixed in 05659553 |
| C4 | Loop doc: exit 3 asks that tests and drift check have run, not that they passed | security 4 | Low | for-author | — | Fixed in 05659553 |
| C5 | `workflows/pr-prep.md`, "Tracking": no fixed outcome line for a loop that ends on unread fixes | api-consistency F10 | Informational | for-orchestrator-synthesis | — | Fixed in 05659553 |
| C6 | `skills/code-review/references/chat-synthesis.md`, next-action rule 5, can print "merge" where exit 1 asks for another pass | api-consistency F9 | Minor | for-orchestrator-synthesis | — | Deferred: `skills/` is outside the brief; research doc, "For the dev cycle" item 1 |
| C7 | Before the last pass, acknowledging every amber ends the loop, while fixing one costs another pass | security 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: it follows from the owner's choice; research doc, "For the dev cycle" item 4 |
| C8 | `workflows/pr-prep.md` checklist and `guides/completion-signals.md`: a bare `escalate` ticks the line that replaced "no Must Fix open" | security 1 (pass 2) | Low | for-author | — | Fixed in dd2a8ba3 |
| C9 | Loop doc and pr-prep checklist: an amber can ship open with a note that names no TODO or trigger | security 2 (pass 2) | Low | for-author | — | Fixed in dd2a8ba3 for closed rows, which name what their status word calls for. An open amber with only a reason ships as it did on main, listed for the person who merges |
| C10 | Loop doc: a Consider item fixed after a clean pass goes unread and unsaid | security 3 (pass 2) | Low | for-author | — | Fixed in dd2a8ba3 |
| C11 | Research doc: the count of seven places is low, and the summary of exit 2 leaves out a case | fact-check claims 15, 19 (pass 2) | Mostly accurate, own records | for-author | — | Fixed in dd2a8ba3 |
| C12 | Commit messages fbbb2a3d and 05659553 overstate three points (exit 2's reach, "each end state once", "every loop already did it") | fact-check claims 28, 27 (pass 2) | Mostly accurate, own records | for-author | — | Won't-Fix: no commit can edit a message; the files say it correctly |
| C13 | `workflows/pr-prep.md` checklist: a Must Fix the owner waived on an earlier pass need not be named where the merge is decided | security 2, api-consistency F2 (pass 3) | Low | for-author | — | Fixed in this commit |
| C14 | `workflows/pr-prep.md`, "Tracking": the known-issues line gives no iteration count | api-consistency F3 (pass 3) | Minor | for-author | — | Fixed in this commit |
| C15 | Loop doc: code cut out by a split after the ending pass goes unread and unsaid | security 1 (pass 3) | Low | for-author | — | Fixed in this commit |
| C16 | No pin covers exit 3's own condition or "Within those limits" | security's pinned-wording claim, submitted claim 6 (pass 3) | Informational | for-author | — | Fixed in this commit |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/code-review-every-pass` / 2026-11-26 | `workflows/pr-prep.md` step 3d's first sentence does not mention a loop that a later session continues (rubric C16) | 🟢 Consider → Defer | "Revisit trigger: the next edit of step 3d" | The trigger fired: fixed in 05659553. |

---

## ✅ Confirmed Good

Checked at dd2a8ba3; reports in `docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop.md` ("report") and `docs/reviews/code-fact-check-submitted-claims-2026-12-23-one-clean-pass-ends-loop.md` ("submitted").

| Claim | Checked by |
|---|---|
| No exit accepts a loop that fixed a Must Fix or Must Address finding after a pass that was not its last | report claim 25, submitted claim 1 |
| A red closes only by a fix, a tracked split, a carry to a newer rubric, or the owner's answer | submitted claim 2 (its wording on carried rows was too narrow; no fifth way exists) |
| For Must Fix and Must Address rows, each end state of passes 1, 2 and 3 has one outcome | report claims 3 to 5 |
| After exit 3, a later loop pass's range includes the unread fixes | submitted claim 3 |
| Nothing outside `docs/` names either deleted probe script | report claim 28, submitted claim 5 |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No logic, query, loop or dependency changes | `git diff --stat`: two workflow texts, three guides, one working doc, text greps in one `.bats` file, two deleted scripts |

---

## 🧩 Composition check

| File | Fragments | Disposition |
|---|---|---|
| `workflows/review-fix-loop.md`, "Exit conditions" | A1, A2, A3, C1 to C4 | distinct defects: api-consistency already states their shared cause (exit 1 was made exact, exits 2 and 3 were not) |
| the same section, pass 2 | A11, A12, A13, C10 | one cause: the exits listed ways to close a finding that the rubric already defines. They now point to that list |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
