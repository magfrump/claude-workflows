Commit: fbbb2a3d
Fact-check runs: 1

# Code Review Rubric

**Scope:** docs/one-clean-pass-ends-loop, main...HEAD | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber; pass 1's fixes await pass 2

- **Pass 1** (iteration 1 of 3, `--loop-pass`, full branch at fbbb2a3d): one fact-check run, then security and API consistency in parallel, self-read delivery from one shared block. Rows A1 to A10 and C1 to C7.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

"Loop doc" is `workflows/review-fix-loop.md`, section "Exit conditions" unless another is named. "Research doc" is `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md`. "This commit" is the one that adds the row.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Loop doc: exits 2 and 3 can end a loop on a pass that is not the confirming one, so critics may never have read the branch; a clean third loop pass meets no exit | API consistency | Inconsistent, Medium | api-consistency F1, security 1, fact-check claim 5 | for-author | — | Fixed in this commit | — |
| A2 | Loop doc: a loop can end on exit 2 with fixes no pass read and nothing saying so; exits overlap when a Consider item is left | API consistency | Inconsistent, Medium | api-consistency F2, security 2, fact-check claim 16 | for-author | — | Fixed in this commit | — |
| A3 | Loop doc: a pass whose Must Address findings are all acknowledged, none fixed, has no clear exit | API consistency | Inconsistent | api-consistency F3 | for-author | — | Fixed in this commit | — |
| A4 | `scripts/build-loop.sh`, `loop_prompt`: the ready marker is allowed "once the review-fix loop is clean", which exits 2 and 3 are not | API consistency | Inconsistent | api-consistency F4 | for-orchestrator-synthesis | — | Acknowledged | Gate code outside the brief. Tracked in the research doc, "For the dev cycle" item 2, with the replacement wording |
| A5 | Loop doc, "Flag only": "Accept and document … exit the loop" is an exit outside the exit conditions; `guides/completion-signals.md` leaves out the cap gate's decision | Docs | Mostly accurate | fact-check claim 1, security 3, api-consistency F7 | for-author | — | Fixed in this commit | — |
| A6 | Research doc: the probes are said to test the installer's manifest; it is the launcher's, and only one reads the firewall listing | Docs | Incorrect | fact-check claim 14 | for-author | — | Fixed in this commit | — |
| A7 | Research doc: the failure-pattern line lists 2 of the 16 entries its keywords return without saying so | Docs | Mostly accurate | fact-check claim 7 | for-author | — | Fixed in this commit | — |
| A8 | Research doc and commit fbbb2a3d: "exit 2 no longer covers a pass whose findings were fixed" is true only before the third pass | Docs | Mostly accurate | fact-check claim 10 | for-author | — | Fixed in this commit (the doc; the message cannot be edited) | — |
| A9 | `workflows/pr-prep.md`, step 3 checklist: two lines still restate the old rule | Docs | Mostly accurate | fact-check claim 12 | for-author | — | Fixed in this commit | — |
| A10 | Research doc: "each would now run one more" is true of ten of the 11 loops, which are those that stopped at pass 2 | Docs | Mostly accurate | fact-check claim 21 | for-author | — | Fixed in this commit | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Loop doc: "new" is defined further down as excluding a finding a fix introduced | api-consistency F5 | Minor | for-author | — | Fixed in this commit |
| C2 | Loop doc: only exit 3 allows for a granted bound | api-consistency F6, security 2 | Minor | for-author | — | Fixed in this commit |
| C3 | Loop doc: after exit 3 no later pass marks a fixed row the fixing commit missed | api-consistency F8 | Minor | for-author | — | Fixed in this commit |
| C4 | Loop doc: exit 3 asks that tests and drift check have run, not that they passed | security 4 | Low | for-author | — | Fixed in this commit |
| C5 | `workflows/pr-prep.md`, "Tracking": no fixed outcome line for a loop that ends on unread fixes | api-consistency F10 | Informational | for-orchestrator-synthesis | — | Fixed in this commit |
| C6 | `skills/code-review/references/chat-synthesis.md`, next-action rule 5, can print "merge" where exit 1 asks for another pass | api-consistency F9 | Minor | for-orchestrator-synthesis | — | Deferred: `skills/` is outside the brief; research doc, "For the dev cycle" item 1 |
| C7 | Before the last pass, acknowledging every amber ends the loop, while fixing one costs another pass | security 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: it follows from the owner's choice; research doc, "For the dev cycle" item 4 |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/code-review-every-pass` / 2026-11-26 | `workflows/pr-prep.md` step 3d's first sentence does not mention a loop that a later session continues (rubric C16) | 🟢 Consider → Defer | "Revisit trigger: the next edit of step 3d" | The trigger fired: fixed in this commit. |

---

## ✅ Confirmed Good

None listed: this is a loop pass, and the final pass checks the critics' endorsement claims.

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

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
