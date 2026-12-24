Commit: 74eac093
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-24 | **Status: 🟡 CONDITIONAL PASS** — no red in any pass; every amber is fixed, except two commit messages that cannot be edited (A4, A28); the last pass's fixes were read by no further pass

Iteration 1 of 3 (`--loop-pass`, at 064f4614): one fact-check run, api-consistency, a self-eval.
Iteration 2 of 3 (full branch, at 768c3193): three fact-check runs, api-consistency, tech-debt-triage. It found new ambers (A12-A21), fixed in 9aa228a7. Iteration 3 of 3 (full branch, at 74eac093): the same agents, plus one run for three submitted claims. It found A22-A28 and C10-C13. The loop ends on exit condition 3, last pass's findings fixed. Agents read the diff themselves, because it is over the inline budget with the transcripts in it.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said each fixture has one surviving option; the old skill-arm reports keep four each | Docs | Incorrect (doc only) | Fact-check 6 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A2 | The doc said glyphs repeated the words beside them; true of the risk column only | Docs | Incorrect (doc only) | Fact-check 10 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A3 | The doc said the fixtures cannot test the runner-up part; the old dd1 and dd3 reports show it | Docs | Incorrect (doc only) | Fact-check 12 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A4 | Commit 064f4614's note says "one surviving option per fixture" | Docs | Incorrect (doc only) | Fact-check 25b | for-author | — | Accepted-immutable | [auto: code-review] The loop may only add commits; the research doc has the exact account |
| A5 | The doc misdescribed record 036's "scorecard" and what the structure gate checked, and did not list the dropped soft-constraint count | Docs | Mostly accurate | Fact-check 5, 11 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A6 | `patterns/requesting-user-input.md:93` gave the comparison one home per path; the block carries it on all of them | Docs | Mostly accurate | Fact-check 17 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A7 | Two example hypotheses drifted from the form step 4 requires | Workflow text | Mostly accurate | Fact-check 20b | for-author | — | ✅ Fixed | In the commit that adds this row |
| A8 | The workflow said step 5 reuses the hypothesis; only Path B does | Workflow text | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A9 | Path B took its question from "the block's first line", which no rule asked for | Workflow text | Mostly accurate | Fact-check 24, self-eval 3 | for-author | — | ✅ Fixed | In the commit that adds this row: what is being decided is on the list |
| A10 | The block no longer named the stress-test move, which step 5's record requires | API | Inconsistent | api-consistency 1, self-eval 2 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A11 | The runner-up part had no stated form; with a name in it, the dd1 check passes a wrong pick and the dd3 check fails a right one. "Close" and "within ~1 cell" were two wordings, and the second had lost its scale | API | Inconsistent | api-consistency 2, fact-check 10, self-eval 1 and 6 | for-author | — | ✅ Fixed | In the commit that adds this row: ID-only form given, "close" defined once |
| A12 | The self-eval said nothing committed shows the calibration section in use, and asked the owner about dropping it; three docs record a use | Docs | Incorrect (doc only) | Fact-check F1 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A13 | The six-run table said old run 1 gave only the recommended hypothesis; its working doc gives the rest | Docs | Incorrect (doc only) | Fact-check F2 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A14 | The old reports were said to be made on the text of 716971cc; they were made on f9aeebed's | Docs | Incorrect (doc only) | Fact-check F3 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A15 | The self-eval's old-text failure count lacked "under the same CLI version" | Docs | Mostly accurate | Fact-check F5 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A16 | The research doc overstated what the old reports lacked and what dispatch 1's dd1 answer lacked | Docs | Mostly accurate | Fact-check F6, F7 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A17 | The lines asking for the step trail were called unchanged; the instructions are, the wording around them is not | Docs | Mostly accurate | Fact-check F8 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A18 | Two scratch copies were claimed; there were six | Docs | Mostly accurate | Fact-check F9 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A19 | "New run 1" is first by label only; new run 2 started first | Docs | Mostly accurate | Fact-check F10 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A20 | `workflows/divergent-design.md:218` and `:380` sent all calibration ratings to the matrix, `:215` only the risk rating | Workflow text | Mostly accurate | Fact-check F11 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A21 | "Close" (`workflows/divergent-design.md:305`) left out an option that is cheaper but riskier than the pick, so Paths B and C could lack the axis they need | API | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A22 | The research doc's status line said the confirming review was next | Docs | Stale | Fact-check G1 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A23 | "Edited after the runs" put a checklist item in the calibration section, and denied that run output played a part | Docs | Mostly accurate | Fact-check G2 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A24 | `workflows/divergent-design.md:380` said sub-agents produced all three cells, against `:215` (left over from A20) | Workflow text | Mostly accurate | Fact-check G3 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A25 | `eval-criteria.md` said a named runner-up always misleads the checks; it can, depending on length (A11 uses the same words) | Docs | Mostly accurate | Fact-check G4 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A26 | The pre-run section did not say one of its figures was corrected after the runs | Docs | Mostly accurate | Fact-check G5 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A27 | Two overstatements: the trim had no part in a missing step trail; about eleven deferred places are named in the doc (four are) | Docs | Mostly accurate | Fact-check G6, G7 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A28 | Commit 89259c63 says the new block shows for every option what the stress test changed; two dd2 options name only the move | Docs | Mostly accurate | Fact-check G8 | for-author | — | Accepted-immutable | [auto: code-review] The loop may only add commits; the research doc has the exact account |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Order after the first option was undefined, and Path B's four-option cap depends on it | api-consistency 3, self-eval 4 | Minor | for-author | — | ✅ Fixed |
| C2 | `coverage` was not defined at the block | api-consistency 4, self-eval 7 | Minor | for-author | — | ✅ Fixed; dropping the soft count is recorded as a choice |
| C3 | The closing checklist restated part of the list and left out confidence and the three axes | api-consistency 5 | Minor | for-author | — | ✅ Fixed: it points to the list |
| C4 | `med` against `medium`, and calibrated ratings that could reach the block | api-consistency 6, self-eval 5 | Informational | for-orchestrator-synthesis | — | ✅ Fixed |
| C5 | About eleven places in step 4 that were already unclear on main, such as Path B or C when the session is interactive but the user is away | self-eval 8-18 | Not rated | for-author | — | Deferred: outside the brief; the four main ones are named in the research doc for the dev cycle |
| C6 | The list no longer asked for the hypothesis "verbatim" though Path B copies it verbatim (`workflows/divergent-design.md:249`) | api-consistency 2, tech-debt-triage D1 | Minor | for-author | — | ✅ Fixed |
| C7 | The effort and coverage ratings of the optional calibration had no stated use | tech-debt-triage D2 | Low | for-author | — | ✅ Fixed: they help decide whether the choice is close |
| C8 | Two ties between step 4 and the fixture checks were recorded only in the research doc | tech-debt-triage D3 | Low | for-author | — | ✅ Fixed: a note in `eval-criteria.md` |
| C9 | Path B's option contents are written out twice | tech-debt-triage D4 | Low | for-orchestrator-synthesis | — | Deferred: older than the branch; override-log row |
| C10 | Step 3 used "close" in an older, looser sense, which could send a Path A decision to Path B or C (`workflows/divergent-design.md:178`) | api-consistency 1 | Minor | for-author | — | ✅ Fixed |
| C11 | "Always on Paths B and C" asked for a runner-up when only one option survives | api-consistency 2 | Informational | for-author | — | ✅ Fixed |
| C12 | "Close" counts axes, not how large the gap is, so a clear Path A pick may print a runner-up | tech-debt-triage D1 | Low | for-author | — | Deferred: carried on purpose; the sign to watch for is in the research doc; override-log row |
| C13 | One generic "the scorecard row" is left in `patterns/requesting-user-input.md:84` | Submitted claim S3 | Mostly accurate | for-orchestrator-synthesis | — | Won't-Fix: it is general advice and does not point at divergent design; override-log row |

---

## ↩️ Considered Overrides

Scan: pre-filter, 150 of 1165 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `skill-fixtures` / 2026-09-24 | Fixtures depend on live repo files with no provenance hash (`test/skills/divergent-design/runner.bash:19`) | 🟢 Consider → Deferred | Live coupling is intended; record file hashes when reports are compared across time | Inherited. This unit does compare reports across time, so the research doc records the workflow's commit for each side |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The fixture checks still read the recommendation line in its written form, and an ID-only runner-up keeps the other option's name out of what they search | ✅ Confirmed | `workflows/divergent-design.md:250`, submitted claim S1 (executed): covers the four `recommend` patterns and the three committed routed reports, not whether a model always writes the form | api-consistency, fact-check | for-orchestrator-synthesis |
| Each per-option field that Path B's prompt and Path C's options table read is on the list of what the reader must find | ✅ Confirmed | `workflows/divergent-design.md:245-250`, submitted claim S2 (static): the option's name is there only by implication | api-consistency, fact-check | for-orchestrator-synthesis |
| The measurement rule was committed before the first of the six runs | ✅ Confirmed | 67c6e696 at 21:10:47Z, first transcript event 21:10:52Z; all three replicates | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Prose only, with no shell, path, auth or input-handling text changed | the diff holds Markdown and generated reports only; Path C's "never prompts" rule is unchanged (fact-check 23) |
| performance-reviewer | Prose only | the same |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `workflows/divergent-design.md:247-272` | A7, A8, A9, A10, A11, C1, C2 | distinct defects: each states its own missing field and fix; the critic already names the shared cause (the token key also defined fields later steps read) |
| 2 | `workflows/divergent-design.md:209-220` | A20, C7 | distinct defects: a contradiction and an unused output, each with its own fix; tech-debt-triage already states the shared cause |
| 3 | `workflows/divergent-design.md:247-305` | A21, C6 | distinct defects: a definition and a missing word |
| 4 | `workflows/divergent-design.md:305` | C11, C12 | distinct defects: a missing case and a counting rule |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
