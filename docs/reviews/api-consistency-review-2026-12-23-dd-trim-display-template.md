Commit: 74eac093

# API Consistency Review: feat/dd-trim-display-template (last pass)

**Scope:** `git diff main...HEAD` (full branch), HEAD 74eac093. Closest reading on `git diff 768c3193..HEAD -- workflows`.
**Date:** 2026-12-24
**Based on:** `facts-3.md`. G1-G8 are not re-reported; G3 already covers the leftover at `workflows/divergent-design.md:380`.

Result: no Breaking or Inconsistent findings. There is one Minor and one Informational finding, both side effects of the new "close" definition. Both of the previous pass's API findings (A21, C6) are fixed.

The "API" is the step-4 decision block and its recommendation line. These read it:
- Path B's `AskUserQuestion`
- Path C's questions entry
- step 5's record
- step 4's closing checklist
- `patterns/requesting-user-input.md`
- the patterns in `test/skills/divergent-design/expected-verdicts.bash`

## Baseline Conventions

- **Recommendation line, on main:** `▶ recommend [<ID>] <approach> · confidence <conf>% · runner-up [<runner-up-ID>], axis = <axis>`. The runner-up part appeared only when two candidates scored "within ~1 cell".
- **Paths:** A is above 80% confidence, with no prompt. B is unclear with a human present. C is unclear with nobody present.
- **Hypothesis:** verbatim in the block, and verbatim again in Path B's description and preview.
- **Survivor count:** 3-5 is normal. Step 3 also lets 1 or 2 through.
- **Risk values:** `low` / `med` / `high`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `▶ recommend [ID] name · confidence N%` | output line | `▶ recommend [<ID>] <approach> · confidence <conf>%` | `workflows/divergent-design.md` on main | Consistent |
| ` · runner-up [ID], axis = what separates them` | output line part | `runner-up [<runner-up-ID>], axis = <axis>` | same file on main; `docs/decisions/035-install-sh-gating.md:45` | Consistent |
| `(mitigated: …)` | downside tag | `(mitig.)` | same file on main | Consistent in meaning; no check in `expected-verdicts.bash` reads it |
| "decision block" | term | "Decision presentation block", "static decision block" | same file on main; `patterns/requesting-user-input.md:93` | Consistent |
| "matrix calibration" | section name | "scorecard calibration" | same file on main | Consistent in heading and checklist |
| "close" | condition | "within ~1 cell" | same file on main | Used the same way at `:250`, `:305` and `:377`. It collides with an older plain use at `:178` (Finding 1) |

## Findings

#### 1. "Close" is now a defined term that can hold on Path A, but step 3 still sends every "close" pair to Path B or C

**Severity:** Minor
**Location:** `workflows/divergent-design.md:178` (definition at `:305`, Path A at `:280`)
**Move:** 3 (consumer contract)
**Confidence:** Medium. The text conflict is plain. How often a run would act on it is unknown.
**Legibility-target:** for-author

**Evidence:**

`:178`, unchanged by the branch (excerpt from the bullet):
> If one dominates, resolve down Path A. If two remain close, resolve down Path B or C with two options.

`:305`, new (first sentence):
> The choice is close when the recommended candidate is clearly better than another survivor on at most one of effort, risk and coverage, and always on Paths B and C.

`:280`:
> **Path A — one approach dominates (>80% confidence).**

- **What changed.** On main, the measured condition was called "within ~1 cell", so "close" at `:178` was only the plain opposite of "dominates". The branch gave that word a definition, and `:178` was not updated.
- **The conflict.** Take two survivors where the pick is clearly better on risk only, at 90% confidence. By `:280` this is Path A. By `:305` it is also close. `:178` then sends it to Path A in one sentence and to Path B or C in the next.
- **It also runs in a circle.** `:178` picks Path B or C because the choice is close, while `:305` calls the choice close because the path is B or C.
- **Impact.** With two survivors, a literal reader could prompt the user, or file a questions entry, for a decision that Path A says needs neither.

**Recommendation (smallest fix):** At `:178`, change "If two remain close, resolve down Path B or C with two options" to "If neither does, resolve down Path B or C with two options". `:305` needs no change.

#### 2. "Always on Paths B and C" asks for a runner-up that a one-survivor decision does not have

**Severity:** Informational
**Location:** `workflows/divergent-design.md:305` (reader at `:250`; one survivor allowed at `:178`)
**Move:** 8 (nullability)
**Confidence:** High that the text requires it. Low that it matters often.
**Legibility-target:** for-author

**Evidence:**

`:178` (start of the bullet):
> **1-2 survivors, each ✓ or ~ on every hard constraint**: proceed to step 4 with them.

`:250` (last sentence):
> When the choice is close (defined under `#### Decision` below), add ` · runner-up [ID], axis = what separates them`.

- **The gap.** A lone survivor at 80% confidence or less falls to Path B or C. The choice is then always "close", so the line must name a runner-up that does not exist. The closest thing to fill in is a pruned candidate's ID.
- **What is new.** The research doc already lists "one survivor under 80% confidence" as undefined before this branch, and that part is out of scope. Only the unconditional "always" is new. Main tied the runner-up to "two candidates".

**Recommendation (smallest fix):** At `:305`, write "and, with two or more survivors, always on Paths B and C". Leaving it for the dev cycle with the related gap is also reasonable.

## What Looks Good

- **The new definition covers the case the last pass raised.** A cheaper but riskier alternative on Path B or C now always gets a runner-up and an axis, so `:299` and `:305` no longer ask for an axis the line leaves out.
- **The filled example obeys the definition.** [2] beats [7] on effort and risk, and beats [4] on risk and coverage. At 85% it is Path A and not close, so having no runner-up part is correct.
- **"Verbatim" is back at `:249`.** It matches Path B's description and preview (`:292`, `:293`) and the checklist (`:376`). The preview can again repeat the block without holding anything the block lacks (`:294`).
- **The calibration text at `:215` and `:218` now agrees.** Only the risk rating enters the matrix, and the effort and coverage ratings have a stated use. The leftover at `:380` is G3.
- **The fixture checks still match the line's form.** The runner-up is given by ID only, and all three committed routed reports (dd1 to dd3) carry a line in the prescribed form.
- **No dangling reference to a removed part** turned up in `skills/`, `guides/`, `patterns/`, `workflows/`, `hooks/`, `scripts/` or `global-instructions/`. I searched for "scorecard", "structure gate", "Region 1-3" and "~1 cell". The one "scorecard row" left, at `patterns/requesting-user-input.md:84`, is a generic example.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Close" can now hold on Path A, but step 3 sends every close pair to Path B or C | Minor | `workflows/divergent-design.md:178` | Medium |
| 2 | "Always on Paths B and C" requires a runner-up even with one survivor | Informational | `workflows/divergent-design.md:305` | High on the text, Low on impact |

## Overall Assessment

The block and its recommendation line stay consistent with the format on main, and every field a later step reads is on the list of what the reader must find. Nothing breaks an existing reader or check. Both findings come from turning "close" into a defined term. Each is a one-clause fix in place, and neither needs to hold the landing. I did not run the fixtures or the bats checks.

## Goal-Alignment Note

- **Success criterion:** "an api-consistency critique structured per the skill, returned in full in your final message."
- **Answered:** yes
- **Out of scope:** G1-G8; whether the trim is a good idea; gaps already on main (one survivor under 80% confidence, more than five survivors, an "Other" answer), except where Finding 2 touches one
- **Escalate:** none. If either fix is made, the research doc's "changed five phrases of step 4" paragraph needs updating. Fix 1 edits step 3 and fix 2 edits step 4; neither changes whether the block is shown, which is what the six runs measured.
