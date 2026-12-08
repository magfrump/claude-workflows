Commit: a3acdbcc
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** pass 1 `main...HEAD` (full branch, no prior rubric), pass 2 `4b3512c0..a3acdbcc` (the fixes), both `--loop-pass`, k=1; files named by the brief stem, so the ranges are given by `--range` | **Reviewed:** 2026-12-07 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 red; 2 amber open

Delivery mode: self-read (the diff is one new 208-line file each agent read whole). Critics: security-reviewer, api-consistency-reviewer (opus). No contextual critic matched (docs only). Stage 2.5 skipped (loop pass; no routed claims).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The drift-findings tally says "Six are label only and two false alarms" for eight records, and the table gives five label only, two false alarms and one unwritten rule; "the same split" as the 2026-11-11 audit is the same shape, not the same counts; the skill note says "eight of eight" (`docs/working/research-2026-12-07-constraints-amend-pass.md:82`, `:201`) | Accuracy | Incorrect (doc) | Fact-check claim 19 + api-consistency #2 | for-author | — | Fixed | — |
| A2 | The drafted owner question's option [1] says "Append the sentence in this doc's 'Proposed diff'", which does not stand alone once the cycle files it; `:108`'s reason for no separate ratify entry ("each carry their exact line") is false for [1] (`:179`, `:108`) | Consistency | Inconsistent | api-consistency #1 | for-author | — | Fixed | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Word counts: the S3 sentence is 39 words, not "about 45"; option [2]'s is 10, not "about 12" (`:13`, `:179-180`) | Fact-check claim 4 + api-consistency #4 | Mostly accurate | for-author | — | Fixed |
| C2 | Trailer-scan option (9) is git's block plus a looser second class of 26 lines, not "pick (4) plus 26 lines" (`:76`) | Fact-check claim 16 | Mostly accurate | for-author | — | Fixed |
| C3 | e4977f85's option 4 and option 5 come from two design choices of that doc (`:77`) | Fact-check claim 17 | Mostly accurate | for-author | — | Fixed |
| C4 | The Q-278 rewrite is done (fyi Q-300 answered `seen`, watch Q-301 open); the H2 exception waits on watch Q-301 (`:132`, `:190`) | Fact-check claim 28 + security #3 | Mostly accurate / Informational | for-author | — | Fixed |
| C5 | 999a9f3e pinned filter drivers for the gate's read calls only; its research doc states residuals (three write calls, relocated submodule work trees) (`:167`) | Fact-check claim 37 + security #2 | Mostly accurate / Low | for-author | — | Fixed |
| C6 | Option [1]'s "If it's wrong" cell leaves out the security cost the S3 wording discounts: an image-build change reaches the host through a self-merged `install.sh` (H1's interim exception) (`:179`) | security #1 | Low | for-author | — | Fixed |
| C7 | "Verdicts use that audit's words" but "changed the pick" is new; that audit's term was "acted as hard" (`:66`) | api-consistency #3 | Minor | for-author | — | Fixed |
| C8 | Drafted entry drifts from the questions grammar: "If the answer differs from [1]", evidence path in prose rather than a `Read:` bullet, "C2" unglossed in the Interim (`:175`, `:184-185`) | api-consistency #5 | Minor | for-author | — | Fixed |
| C10 | The filter-driver parenthetical names two of eight residuals as the whole list (`:167`) | Fact-check pass 2 claim 10 + security pass 2 #2 + api-consistency pass 2 #1 | Mostly accurate / Minor | for-author | — | Fixed |
| C11 | "Such a change still needs its `Live-verified:` trailer and live check" overstates the safeguard: the gate accepts `no` with a reason, and a host tool such as `cc-exit-scan.sh` needs `Host-tool-tested:` (`:181`) | security pass 2 #1 | Low | for-author | — | Fixed |
| C9 | The brief's Status line flips to done in the change that merges this work; not yet in the diff | api-consistency #6 | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The copy-ready block equals `docs/constraints.md` at main except the S3 line, and the diff fence holds exactly that change | ✅ Confirmed | executed diff of block lines 20-43 against `git show e9e38cce:docs/constraints.md` (fact-check claim 2, executed) | Fact-check | for-orchestrator-synthesis |
| The whole doc parses | ✅ Confirmed | `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md` → `constraints ok 4-hard 10-soft: ... (draft)`, exit 0 (fact-check claim 3, executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes, and no fact-check claim in its domain | `git diff --stat main...HEAD`: one `docs/working/*.md` file, 208 insertions |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `research-2026-12-07-constraints-amend-pass.md:82` | FC-19, api #2 | distinct defects: same miscount stated by both; one fix |
| 2 | `:179` | api #1, api #4, security #1 | distinct defects: each names its own cell text and fix |
| 3 | `:132`, `:167` | FC-28, FC-37, security #2, #3 | distinct defects: two separate stale pointers |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

Single-sample review; absence of findings is not an attestation.
