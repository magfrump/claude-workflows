Commit: 3b713f7e

# API Consistency Review: post-hoc review report, pass 2

**Scope:** `git diff main...HEAD`: the report's proposed words, its three follow-up units, and the rubric rows that point to them
**Date:** 2026-12-29
**Based on:** reading, plus two small probes (scratch `api2/`; output quoted below)

> ⚠️ **No code fact-check report provided.** API documentation claims have not been independently verified against implementation.

I left out the points the security critic already raised. "Report" is `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`. "The orchestrator suite" is `test/scripts/build-loop-orchestrator.bats`.

### Baseline Conventions

- **Settings page.** The build-loop gate refuses `docs/dev-cycle.md` from any loop's branch, under both merge policies.
- **Instruction files.** Any `SKILL.md` is on the self-merge floor. `skills/dev-cycle/` is also gate code.
- **Skill wording.** Tests pin it as exact phrases, so a reworded phrase needs its test in the same unit.
- **Spend figures.** `+` means "at least" and `?` means unknown. A total is never low without a mark.
- **Record lines.** They name a run by its dispatch number.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `STEM run N spent:` | record line | `STEM dispatched N, task ID`, `Dispatched: N` | `skills/dev-cycle/SKILL.md:1648` | Run number is consistent, but `N` is already used in the `?` form (Finding 5) |
| SIZE `?` | field value | TOOLS and MINUTES `?` | `skills/dev-cycle/SKILL.md:890` | Consistent |
| `reapprove-N-STEM`, N one more than the highest | slug rule | `blocked-STEM-N`, `stopped-STEM-N` | `skills/dev-cycle/SKILL.md:1118` | Same counting rule. The security critic has this row |

### Findings

#### 1. Units 1 and 3 list a file that no build loop can land

**Severity:** Breaking (the units cannot be briefed as written)
**Location:** report, "For the dev cycle", items 1 and 3; `scripts/build-loop.sh:1632-1658` (`nrules`)
**Move:** Trace the consumer contract (3)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Report, item 1: "Files: `skills/dev-cycle/SKILL.md`, `docs/dev-cycle.md` and the test that pins their sentences."
- Gate: `cycle|settings) DENY="one of the dev cycle's own files" ;;`
- `docs/dev-cycle.md`: "Under both policies the N rules refuse a change to `docs/constraints.md`, this file, the cycle's own files"

My probe of `truthrule docs/dev-cycle.md` returned `settings`, which is the word that rule denies. An owner's `[1] merge` does not help, because the same rule runs then. The finished branch would end as `stopped`. An in-cycle fix is refused too (`skills/dev-cycle/SKILL.md:223`). Both units also edit the same paragraph of that page (`:41-47`).

**Recommendation:**
- Take `docs/dev-cycle.md` out of units 1 and 3.
- Add: "**By hand, in a session with the owner:** the two edits to `docs/dev-cycle.md` (F2's 'in session' at `:43-44`, and F9's second-ask sentence at `:41-47`). The build-loop gate refuses that file from every loop, under either policy. Do them once unit 1 has landed."

#### 2. Unit 2 leaves out the test file its edits break

**Severity:** Breaking
**Location:** report, item 2; `test/scripts/build-loop-orchestrator.bats:890`, `:1910`, `:1915`
**Move:** Trace the consumer contract (3), test drift
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** report: "Files: `skills/dev-cycle/SKILL.md`, `scripts/loop-spend.py`, `test/scripts/loop-spend.bats`."

F4 changes three phrases that the orchestrator suite pins:
- `:1915`: "STEM spent: W weighted (R raw), AGENTS agents, TOOLS tools, MINUTES min, SIZE"
- `:1910`: "leaving out one whose W is `?`), or that none is logged yet, never a guessed number"
- `:890`: "only for what steps 0.1 (the last pass and any later result), 0.5, 1,"

A loop held to the listed paths would either fail that suite or go outside its brief. Unit 1 has a milder form of this: it says "the test that pins their sentences" with no path. F2's new opening for `:1624` breaks the pin at `:1917`.

**Recommendation:**
- Add `test/scripts/build-loop-orchestrator.bats` to unit 2, with "update the pins at `:890`, `:1910` and `:1915`".
- Name the same file in unit 1, with "update the pin at `:1917`".

#### 3. All three units need the owner's merge, but the report says so only for `workflows/`

**Severity:** Inconsistent
**Location:** report, item 3
**Move:** Trace the consumer contract (3)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Report: "`workflows/` is on the list of paths that always need the owner's approval to merge."
- `INSTRUCTION_FILE='^(claude|agents?|gemini)(\.[abcdefghijklmnopqrstuvwxyz0123456789_-]+)?\.md$|^skill\.md$'` (`scripts/lib/dev-cycle-read.sh`)
- `GATE_CODE='...|^skills/dev-cycle/|...'` (`scripts/lib/dev-cycle-read.sh:1065`; excerpt)

Units 1 and 2 edit the dev-cycle skill, and unit 3 edits the code-review skill. None of them can merge itself. A reader would take units 1 and 2 to be self-merging.

**Recommendation:** Replace the sentence with: "All three need the owner's approval to merge, so brief them `Policy: review`: each changes a `SKILL.md`, units 1 and 2 change the gate's own folder, and unit 3 also changes `workflows/`."

#### 4. F8's trigger would log every old build at once and add it to today's total

**Severity:** Inconsistent
**Location:** report, F8; `skills/dev-cycle/SKILL.md:892-893`
**Move:** Trace the consumer contract (3)
**Confidence:** High on the text; Medium that a cycle would follow it literally
**Legibility-target:** for-author

**Evidence:**
- Report: "For each task ID on a `10.` line whose run has ended and that no `spent:` line covers yet, whichever session ran it"
- Skill: "the sum of W over the `7.` lines in this record"

No record holds a `spent:` line yet, so every past dispatch qualifies. The cycle records hold 215 `dispatched N, task` strings, and the report says about 60 past builds can be counted. The first iteration after the fix would put them all in one day's `Spent today`.

**Recommendation:** Change the words to: "For each task ID on a `10.` line of this record or the one before it, dispatched after this rule landed, whose run has ended and that no `spent:` line covers yet, whichever session ran it". Backfilling older builds should be a separate choice and stay out of `Spent today`.

#### 5. F4's words leave the `?` form ambiguous, drop the `?` rule and cite the wrong lines

**Severity:** Inconsistent
**Location:** report, F4; `skills/dev-cycle/SKILL.md:888`, `:891-892`, `:1301-1302`
**Move:** Naming (2); nullability (8)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `STEM dispatched N` used in `skills/dev-cycle/SKILL.md:1648`

**Evidence:**
- Skill: "write `STEM spent: ? (REASON; last context N tokens), TOOLS tools, MINUTES min, SIZE`, N the" / "notification's token figure"
- Report: "**`:889` and `:892`:** write "`STEM run N spent: ...`", N the dispatch number on the `10.` line."

Three faults:
- **Two meanings of N.** In the `?` form, N would be both the run number and the token figure.
- **Wrong lines.** The two forms are at `:888` and `:891`.
- **Lost `?` rule.** The new `:1301-1302` words sum a brief's runs but do not say what to do when one run reads `?` or `+`. It is also unclear whether "leaving out one whose W is `?`" stays.

**Recommendation:**
- Cite `:888` and `:891`. Write the second form as `STEM run N spent: ? (REASON; last context C tokens), ...`, "C the notification's token figure".
- End the new step 8 text with: "leaving out a brief with a run that reads `?` or has no line, and keeping a `+`), or that none is logged yet, never a guessed number".

#### 6. F4's replacement for `:1485` removes the limit instead of adding step 8

**Severity:** Minor
**Location:** report, F4; `skills/dev-cycle/SKILL.md:1485-1490`
**Move:** Trace the consumer contract (3)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** report: "replace the list of step numbers, which has gone stale, with "reading them only where a step says to, and only for what it names"."

The list runs straight into the lines a step may take ("take from the last ones, and step 10 (a failed check's fix brief): `0.` (a refused result), `1.`, `4.`, `7.` and `10.` lines"). Replacing only the numbers leaves a broken sentence. Replacing everything drops the bound on reading long records.

**Recommendation:** Keep the list and add: "and step 8 (the `spent:` lines, by the search it gives)".

#### 7. Reading two session folders can add a false `+`

**Severity:** Minor
**Location:** report, F7, first item; `scripts/loop-spend.py`, `read_log` and `read_compactions`
**Move:** Idempotency (9)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- Report: "The script already counts each message ID once."
- Script: `if row.get("type") == "system" and row.get("subtype") == "compact_boundary":` / `compactions += 1`

This holds for messages but not for compactions, which are counted per row. I read one log twice with the script's own function and got `messages 1 boundary count summed 2`. If only one folder holds the compaction record, a complete total would print "at least". The existing assertion `unknown "2 logs for agent root"` in `test/scripts/loop-spend.bats` must also change.

**Recommendation:**
- Add to F7: "Count each compaction mark and request once too, by its row `uuid`." I did not check that real marks carry one.
- Add to unit 2's test line: "replace the `2 logs for agent root` assertion; include a compaction in the copied log".

#### 8. F7's new docstring is wrong for two known fields

**Severity:** Minor
**Location:** report, F7, second item; `scripts/loop-spend.py:26-29`
**Move:** Error consistency (4)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Report: "a new count inside a known field does not"
- Probe: `in server_tool_use passes`; `in cache_creation raises cache writes not split into 5-minute and 1-hour ones`; `iterations type raises a request made of several model calls`

**Recommendation:** End the sentence with: "a new count inside a known field may pass unseen (one in `cache_creation`, or a new kind of `iterations` step, does not)".

#### 9. The missing-test finding is assigned to unit 1, but unit 1 does not ask for the tests

**Severity:** Minor
**Location:** report, F10 and item 1; rubric row A12
**Move:** Look for the asymmetry (7)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Rubric A12: "no changed test covers "its branch does not merge" or "no later run starts"" with status "Split: follow-up unit 1"
- Report, item 1: "Test: pin the new sentence in step 7's merge bullet and the one in step 10."

The size definitions, which F10 also calls untested, are in no unit. F10's text-only check and its tech-debt items have no unit either. The rubric says so (C6 and C8), but the report's closing section does not.

**Recommendation:**
- Add to unit 1's test line: "and the existing 'no later run starts and its branch does not merge'".
- Add to unit 2's: "pin the size definitions".
- End the section with: "F10's other items have no unit: they are optional or not urgent."

#### 10. After F2, a changed answer would be logged as `awaiting go`

**Severity:** Minor
**Location:** report, F2; `skills/dev-cycle/SKILL.md:1627-1628`
**Move:** Trace the consumer contract (3)
**Confidence:** Medium
**Legibility-target:** for-author

No existing precedent in `skills/dev-cycle/SKILL.md` for a `10.` label for a refused later run.

**Evidence:** "otherwise it is not started, and the `10.` line reads" / "`awaiting go: STEM`, or `held: STEM`."

F2 extends this rule to later runs and leaves the rest of the text unchanged. A brief that had its go and now reads `skip` would be logged as awaiting one, which hides the conflict from the owner.

**Recommendation:** Add to F2: "and at `:1628` add 'or, on a `skip`, `answers disagree: STEM`'".

### What Looks Good

- Each of F1 to F9 is in a unit exactly once, and F9's five rows are divided without overlap.
- The search `rg -n ' spent: '` matches the new line in both forms and does not match `Spent today:`. It has no false hits in today's records.
- F5's wording fits the existing hold rule, and the orchestrator suite already lands a hold and its `Applied:` item together.
- F2's "in session, and change the file line" agrees with step 7's existing rule at `:1199-1202`.
- F9's Stage 1.5 sentence breaks no pinned phrase and only keeps critics, so it respects "never promotes".

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Units 1 and 3 list `docs/dev-cycle.md`, which the gate always refuses | Breaking | report, items 1 and 3 | High |
| 2 | Unit 2 omits the orchestrator suite | Breaking | report, item 2 | High |
| 3 | All three units need the owner's merge | Inconsistent | report, item 3 | High |
| 4 | F8 would log every old build into today's total | Inconsistent | report, F8 | High/Medium |
| 5 | F4: N used twice, `?` rule lost, wrong lines | Inconsistent | report, F4 | High |
| 6 | F4 removes the limit on reading records | Minor | report, F4 | Medium |
| 7 | F7: compactions are counted twice across folders | Minor | report, F7 | Medium |
| 8 | F7's docstring is too broad | Minor | report, F7 | High |
| 9 | Test gap assigned but not asked for | Minor | report, item 1; rubric A12 | High |
| 10 | `awaiting go` label is wrong after F2 | Minor | report, F2 | Medium |

### Overall Assessment

The findings are sound, and most of the proposed words fit the formats around them. The follow-up units are the weak part: as written, none of the three can be briefed and landed without a correction. All ten fixes are edits to the report's text. Findings 1 to 5 should be made before the dev cycle writes a brief from it.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a short report in the api-consistency-reviewer format, returned as your final message, each finding saying what words to change. No findings is a fine result."
- **Answered:** whether each proposal agrees with the other readers and writers of its format; whether the units cover each finding once, name every file, and can be briefed.
- **Out of scope:** the points the security critic raised; the prose of pass 1's five other records; whether the four merges should have been made.
- **Escalate:** Finding 1. The two edits to `docs/dev-cycle.md` need the owner or a session with them, because no build loop can land them.
- **Decisions I made:** I rated Findings 1 and 2 Breaking because a brief copied from the unit would fail at the gate or in its tests. I did not run `--check` on a made-up branch; Finding 1 rests on the gate's code, its own documentation and the `truthrule` probe.
