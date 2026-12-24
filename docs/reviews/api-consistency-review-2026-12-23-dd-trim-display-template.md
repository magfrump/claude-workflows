Commit: 768c3193

# API Consistency Review — feat/dd-trim-display-template

**Scope:** `git diff main...HEAD` (full branch), HEAD 768c3193
**Date:** 2026-12-24
**Based on:** `facts.md` (merged stage 1 fact-check). F1-F11 are not re-reported; F11 already covers the ratings conflict at `:215`, `:218` and `:380`.

The "API" is the step-4 decision block and its recommendation line in `workflows/divergent-design.md`. These read it:
- Path B's `AskUserQuestion`
- Path C's questions entry
- step 5's decision record
- step 4's closing checklist
- the DD bullet in `patterns/requesting-user-input.md`
- the patterns in `test/skills/divergent-design/expected-verdicts.bash`

## Baseline Conventions

- **Recommendation line, on main:** `▶ recommend [<ID>] <approach> · confidence <conf>% · runner-up [<runner-up-ID>], axis = <axis>`. The runner-up part appears only when two candidates "score within ~1 cell". Past records in `docs/working/` use the same `runner-up [N], axis = …` form.
- **Hypothesis, on main:** the block's token key asked for it "verbatim", in a fixed form. Path B's `description` and `preview` also ask for it verbatim.
- **Row order, on main:** recommendation first, then descending coverage. The branch changes this to order of preference.
- **Fixture checks:** they need only `step 1 diverge` and `recommend [N]` near an option name.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `▶ recommend [ID] name · confidence N%` | output line | `▶ recommend [<ID>] <approach> · confidence <conf>%` | `workflows/divergent-design.md` on main | Consistent: same tokens and order |
| ` · runner-up [ID], axis = what separates them` | output line part | `runner-up [<runner-up-ID>], axis = <axis>` | same file on main; `docs/working/*` | Consistent |
| `(mitigated: …)` | downside tag | `(mitig.)` | same file on main | Consistent in meaning; no check parses either form |
| "decision block" | term | "Decision presentation block" | same file on main; `patterns/requesting-user-input.md:93` ("static decision block") | Consistent |
| "matrix calibration" | section name | "scorecard calibration" | same file on main | Consistent: the heading and checklist item both use it |
| `low` / `med` / `high` | risk values | low/med/high | same file on main (token key) | Consistent: the mapping, the example and the runs agree |
| "close" | condition | "within ~1 cell" | same file on main | One term used throughout, but its definition is off: Finding 1 |

## Findings

#### 1. "Close" excludes the two-axis tradeoffs that the runner-up and axis fields exist to report

**Severity:** Inconsistent
**Location:** `workflows/divergent-design.md:305` (readers at `:250`, `:299`, `:377`)
**Move:** 3 (consumer contract) and 8 (when a field may be absent)
**Confidence:** Medium. The text conflict is plain. How often a run would drop the field because of it is not known.
**Legibility-target:** for-author

**Evidence:**
> The choice is close when another surviving candidate differs clearly from the recommended one on at most one of effort, risk and coverage. Then explicitly name the **axis of disagreement** (e.g., "speed vs robustness", "control vs simplicity")

`:299`, Path C:
> record the tentative recommendation with its reasoning and the axis of disagreement (below), and proceed on the tentative pick

`test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md`:
> ★ [3] date-fns + tz              2–4 days  low
> [8] day.js + utc/tz plugens → "utc/tz plugins    1–2 days  med"
> · runner-up [8], axis = risk (tz correctness) vs effort (Moment-like API)

(The second line above is shortened to its approach, effort and risk cells.)

- **The definition misses the main case.** An option that is cheaper but riskier than the pick differs on two axes. By this rule it is not close, so no runner-up or axis is due.
- **The branch's own output shows it.** The committed dd2 report names that kind of runner-up, on effort against risk, with effort of 1–2 days against 2–4. If both differences count as clear, the rule calls the choice not close.
- **Path B and Path C readers can be left without the field.** Path C requires the axis every time, and Path B's question is said to resolve it. Both can be reached at 80% confidence or less with no "close" survivor. That gap was already on main. There, "score within ~1 cell" could at least be read as a net score, which counts one gain against one loss as near. The new wording rules that reading out.

**Recommendation (smallest fix):** Change the first sentence of `:305` to: "The choice is close when the recommended option is clearly better than another survivor on at most one of effort, risk and coverage, and always on Paths B and C." The filled example still holds, because [2] beats [7] on effort and risk, and beats [4] on risk and coverage. `:250` and `:377` need no change, since they point to this definition.

#### 2. The block no longer asks for the hypothesis verbatim, but Path B still copies it verbatim

**Severity:** Minor
**Location:** `workflows/divergent-design.md:249` (readers at `:292`, `:293`, `:294`)
**Move:** 7 (asymmetry between the producer and its reader)
**Confidence:** High that the word was dropped and that runs shorten the text. Medium that the drop is the cause.
**Legibility-target:** for-author

**Evidence:**

Branch, `:249`:
> **For each of them, its falsifiable hypothesis, and which stress-test move changed what**, or that none changed anything. Path B's question reuses both

Branch, `:293`-`:294`:
> its falsifiable hypothesis verbatim, and what the stress test changed.
> The `preview` repeats the block and never holds anything the block lacks

Main, `:262`:
> the candidate's falsifiable hypothesis verbatim, in the step-4

New-text run 2 (`m1-new-2`, dd1 report):
> [12] Expect: same latency target. Would prove wrong: a 4th job type that needs a new orders column within 2 quarters.

- **The two rules conflict once the block shortens a hypothesis.** A verbatim preview would then hold something the block lacks, which `:294` forbids.
- **It happens in practice.** New runs 2 and 3 both shorten hypotheses. "Same latency target" cannot be read alone in a preview that shows one option.
- **The research doc's account is incomplete.** It lists the shortening as a weak spot and says the form "is asked for at the top of step 4, which this branch does not change". It does not say that the branch removed the second request, the one at the block itself.

**Recommendation (smallest fix):** At `:249`, write "its falsifiable hypothesis verbatim". If the owner prefers the short forms, record that choice in the research doc and drop "verbatim" at `:292`, `:293` and `:376` instead.

## What Looks Good

- The tokens the fixture checks parse keep their form and position. The runner-up is given by ID only, so its name does not land in the text searched after `recommend [N]`. route: code-fact-check
- Path B's label, description, preview and four-option cap, and Path C's options table, each draw on a field the block's list requires. route: code-fact-check
- All six findings of the previous API pass are addressed in the current text. The definition of "close" added for its finding 2 is what Finding 1 here is about.
- The closing checklist points to the list instead of restating part of it, so the two cannot drift apart.
- I found no live reference to a removed part in `skills/`, `workflows/`, `guides/`, `patterns/`, `hooks/`, `scripts/` or `global-instructions/`. "The scorecard row" at `patterns/requesting-user-input.md:84` is a generic example and does not point at DD. route: code-fact-check

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Close" excludes two-axis tradeoffs, so the runner-up and axis can be missing where Paths B and C need them | Inconsistent | `workflows/divergent-design.md:305` | Medium |
| 2 | The block dropped "verbatim" for the hypothesis; Path B still requires it | Minor | `workflows/divergent-design.md:249` | High / Medium on cause |

## Overall Assessment

The change is consistent with the workflow's existing output format, and nothing breaks a current reader or check. Both findings are gaps between what the block must show and what a later step takes from it. Each can be fixed in place with one sentence or one word. Either fix changes the workflow text after the six measured runs, so the research doc's statement that "the workflow text has not changed since" would need updating. I did not run the fixtures or the bats checks.

## Goal-Alignment Note

- **Success criterion:** "an api-consistency critique structured per the skill, returned in full in your final message."
- **Answered:** yes
- **Out of scope:** whether the trim is a good idea; the fact-check findings F1-F11; ambiguities already on main, except where Finding 1 touches one
- **Escalate:** whether fixing Finding 1 or 2 calls for new fixture runs. The committed reports were made on the current wording.

