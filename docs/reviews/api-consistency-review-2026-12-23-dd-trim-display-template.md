Commit: 064f4614

# API Consistency Review: feat/dd-trim-display-template

**Scope:** `git diff main...HEAD` | **Date:** 2026-12-23 | Pass 1. Condensed by the orchestrator from the critic's returned report; every finding is kept.

The "API" is the step-4 decision block. What reads it: Path B's prompt, Path C's questions entry, step 5's record, the `matrix-analysis` ratings, the pattern doc, and the patterns in `test/skills/divergent-design/expected-verdicts.bash`.

## Baseline Conventions

On main the recommendation line is `▶ recommend [<ID>] <approach> · confidence <conf>% · runner-up [<runner-up-ID>], axis = <axis>`, the last part optional. Of 27 such lines with a runner-up in `docs/working/` and the fixture reports, at least 25 use exactly `runner-up [ID], axis = …`. A stress-test result is `<move> → <what-it-changed>`. Rows run recommendation first, then by descending coverage.

## Findings

#### 1. The block no longer carries the stress-test move name that step 5 requires

**Severity:** Inconsistent
**Location:** `workflows/divergent-design.md:249` (consumer at `:396`)
**Evidence:** > what the stress test changed**, or that it changed nothing. Step 5 and the Path B question reuse both.
**Confidence:** High
**Legibility-target:** for-author

Step 5 asks for a line per mitigation "naming the stress-test move that produced it". The example named no move either.

#### 2. The runner-up part lost its format, and a fixture check can judge wrongly

**Severity:** Inconsistent
**Location:** `workflows/divergent-design.md:247`
**Evidence:** > When the runner-up is close, that line also names it and the axis of disagreement
**Confidence:** High on the format, Low that a run hits it
**Legibility-target:** for-author

Run on made-up lines, the dd1 pattern accepts `▶ recommend [6] Redis with Sidekiq · confidence 60% · runner-up [3] Postgres queue, …` (a wrong pick), and the dd3 pattern rejects `▶ recommend [6] SSE · confidence 65% · runner-up [4] WebSockets with fallback, …` (a right one). With the ID alone both judge correctly. "Close" here and "within ~1 cell" at `:303` and `:375` were two wordings for one test.

#### 3. Order after the first option is undefined, but Path B depends on it

**Severity:** Minor
**Location:** `workflows/divergent-design.md:247` (consumers at `:288`, `:295`)
**Evidence:** > the recommended option first and marked
**Confidence:** High
**Legibility-target:** for-author

#### 4. `coverage` is not defined where the block is specified

**Severity:** Minor
**Location:** `workflows/divergent-design.md:248`
**Evidence:** > compared on effort, risk and coverage, with its key downside.
**Confidence:** Medium
**Legibility-target:** for-author

#### 5. The closing checklist checks less than the list it stands for

**Severity:** Minor
**Location:** `workflows/divergent-design.md:373`
**Evidence:** > with the recommended option marked, a `▶ recommend [ID]` line, and every surviving option's key downside
**Confidence:** High
**Legibility-target:** for-author

#### 6. `med` in the example, `medium` in the `matrix-analysis` mapping

**Severity:** Informational
**Location:** `workflows/divergent-design.md:215`
**Evidence:** > **Adequate → medium**
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

## What Looks Good

The parsed tokens keep their form and place. Path B's label, description, preview and cap draw only on data the block must show. Path C's options table still has its cells. No text elsewhere names a removed part.

## Overall Assessment

Nothing breaks an existing reader of the block. The gaps share one cause: the token key was mostly layout, but it also defined a few fields later steps read. Findings 1 and 2 should be fixed before the fixture runs.

## Goal-Alignment Note

- Success criterion: "an api-consistency critique structured per the skill, returned in full in your final message."
- Answered: yes
- Out of scope: whether the trim is a good idea; the fixture runs
- Escalate: settle findings 1 and 2 before the fixture runs (done)
