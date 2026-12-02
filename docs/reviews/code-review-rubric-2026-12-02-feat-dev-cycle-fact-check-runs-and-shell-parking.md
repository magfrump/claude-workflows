Commit: 894e2717
Fact-check runs: 1
# Code Review Rubric

**Scope:** `feat/dev-cycle-fact-check-runs-and-shell-parking`; pass 1 full branch `main...894e2717` (`--loop-pass`, no earlier rubric for this branch); delivery mode inline (the diff of `skills/` and `test/`, about 15 KB, handed to each agent as one file) | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 4 amber item(s), each fixed or acknowledged below; single-sample review; absence of findings is not an attestation

Pass 1: fact-check k=1 (18 claims: 15 Verified, 2 Mostly accurate, 1 Stale, 0 Incorrect), security-reviewer, api-consistency-reviewer. Reports were returned to the loop as messages, not committed; their findings are recorded in full below.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Parking the shell in WTB (`.worktrees`, inside MAIN_WT) for the whole iteration means a loop or subagent Bash call that slips its `cd DIR &&` runs git against MAIN_WT on `main`, not on the cycle's chore branch; the exposure existed after each removal and is now constant (`skills/dev-cycle/SKILL.md`, the D13 bullet) | Security | Medium | security-reviewer F1 | for-author | — | Acknowledged | No park spot avoids it: every directory inside the Bash tool's working directories is under MAIN_WT. Recorded as a residual in the research doc's "Shell parking" choice and its "For the dev cycle". Detected, not prevented: step 2's main-log anchor and step 4's out-of-loop landings. Revisit trigger: a main-log `other` line or an out-of-loop landing traced to a loop's slipped command; then option 2 of `docs/working/research-2026-11-20-loop-start-dir-research.md` replaces parking. |
| A2 | `scripts/d6.sh`'s header still quotes the skill's call as the unwrapped `cd CHECKOUT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG...`, which the new D13 rule forbids | Docs | Stale | Fact-check claim 4; api-consistency F2 | for-author | — | Acknowledged | Nothing parses the comment. The brief puts any change to `scripts/` out of scope, and `d6.sh` is gate code. Rider in the research doc's "For the dev cycle" and the ready marker. Revisit trigger: the next unit that changes `scripts/d6.sh` fixes the line. |
| A3 | Step 9's pointer "(the full list: `--land-cycle` in `scripts/build-loop.sh`'s header)" lands one hop short: the tracked-edit refusal list is in `--merge`'s header entry, which `--land-cycle`'s refers to | Docs | Mostly accurate | Fact-check claim 16b; api-consistency F4 | for-author | — | ✅ Fixed | The pointer now reads "`--merge`'s refusals in `scripts/build-loop.sh`'s header, which `--land-cycle` applies"; the step 9 pin follows. Fixed in the commit that records pass 1's fixes here. |
| A4 | The orchestrator test's comment "No command outside a subshell cds into WT" claims more than its grep, which caught only a code span opening with `cd WT &&` | Tests | Mostly accurate | Fact-check claim 17; api-consistency F6 | for-author | — | ✅ Fixed | The grep now refuses a code span opening with `cd` into WT, HC, GT, MAIN_WT or WTB followed by `&&`, and the comment says exactly that. Fixed in the commit that records pass 1's fixes here. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new `fact-check-runs` clause in "How it was reviewed" named no rubric, though every sibling clause names its PATH and a branch with two rubric slugs prints two such lines | api-consistency F1 | Minor | for-author | — | Fixed: now "fact-check runs per pass in PATH: WORDS", pin updated (the commit that records pass 1's fixes here) |
| C2 | "every command that needs a checkout names it in a subshell" literally covered the skill's own `git -C WT` commands, which never move the shell | api-consistency F3 | Minor | for-author | — | Fixed: "every command that `cd`s into a checkout does it in a subshell … (`git -C` needs none)", pin updated (the commit that records pass 1's fixes here) |
| C3 | Step 7's `--merge` prints the same `restored PATH` lines as the land, and the skill does not say to quote them; the new step 9 sentence makes the asymmetry visible | api-consistency F5 | Informational | for-author | — | Deferred: the brief limits item 3 to step 9; rider in the research doc's "For the dev cycle" for the next unit that changes step 7 |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new pins are not vacuous: the `SKILL.md` filter of `test/scripts/build-loop-orchestrator.bats` fails on the skill at 2493f38d (tests 1, 16, 17, 18) and passes at HEAD | ✅ Confirmed | executed: bats filter at HEAD exit 0; on an archive with 2493f38d's skill, `not ok 1`, `not ok 16`, `not ok 17`, `not ok 18`, exit 1 | Fact-check claim 6 | for-orchestrator-synthesis |
| The `fact-check-runs` clause covers every form `rubric_lines` prints for the kind (count, missing, malformed, repeated, the unread arm), and none is printed for a rubric with no red or amber table | ✅ Confirmed | `scripts/lib/rubric-check.sh` `rubric_lines`: `[[ -n "$notab" ]] \|\| echo "rubric $a: fact-check-runs $p: $fcr"` and the `ok`, `malformed`, `repeated` and default arms | Fact-check claims 1, 15 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only: skill prose, a research doc and test pin strings, with no loop, query or data-structure change | `git diff --stat main...HEAD`: 3 files, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, the research doc; no fact-check claim in the domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md`, step 9 land pointer | FC 16b, api F4 | distinct defects: one finding stated twice, each in full |
| 2 | `test/scripts/build-loop-orchestrator.bats`, the no-bare-cd pin | FC 17, api F6 | distinct defects: one finding stated twice, each in full |
| 3 | `skills/dev-cycle/SKILL.md`, the D13 bullet | security F1, api F3 | distinct defects: where slipped calls land, and which commands the rule covers |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
