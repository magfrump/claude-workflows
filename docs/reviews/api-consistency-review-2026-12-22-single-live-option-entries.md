Commit: aeeb02ee

# API Consistency Review — research/single-live-option-entries, full branch at aeeb02ee (last confirming pass)

**Scope:** `git diff 48f27327...HEAD`. One file is under review: `docs/working/research-2026-12-22-single-live-option-entries.md` ("doc"). The contract is the merge-entry grammar.
**Date:** 2026-12-22
**Based on:** fcsum3.md (G1-G6 and its caveats are not re-reported), shared3.md, and the rubric at b16bad91.

**Result:** no Breaking finding. There are 2 Inconsistent and 1 Minor, all in draft wording for the later, owner-reviewed unit. The pick is not affected. The six API rows are fixed, though A23 leaves a remainder (finding 2). The six acceptance criteria are met. Findings 1 and 2 would change what a cycle writes or does, so fix them here or name them for the build unit.

## Baseline Conventions

- **Entry order** (`skills/dev-cycle/SKILL.md:141-146`): question, `**If you say no:**`, the lines needed to decide, the options table, the grammar's closing lines, then verbatim text.
- **Labels:** bold, sentence case, colon at the end (`**How it was reviewed:**`, `**What an attacker would want here:**`).
- **Failed read:** it has its own wording and never reads as "none" (`SKILL.md:951-970`).
- **Rubric status words:** a closed vocabulary in `skills/code-review/references/rubric.md:213-230`.
- **Answers:** a bare option number is a complete instruction (global grammar). `[3]` maps to `done` and re-dispatches the brief (`SKILL.md:1047`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Open points:**` | entry line | `**If you say no:**`, `**How it was reviewed:**`, `**Why it's yours:**` | `skills/dev-cycle/SKILL.md:115,952`; global grammar | Consistent |
| `You are asked because REASON.` | fixed clause | `**Why it's yours:**` | global grammar | Consistent; replaces that line on merge entries only, and says so |
| `none that the record shows` | value | "none open", "docs only: no rubric expected" | `SKILL.md:954,967` | Consistent, hedged |
| `not checked: WHY` | value | "the gate could not check PATH: REASON" | `SKILL.md:956` | Consistent |
| `none open; settled by you: ...` | value | "one line quoting it with its PATH:LINE" | `SKILL.md:134` | Consistent |
| `Deferred or Won't-Fix row` | status words used as a filter | `Acknowledged`, `Won't-Fix`, `Deferred`, `Waived` | `skills/code-review/references/rubric.md:220-230` | Incomplete: finding 1 |
| `STAMP`, `PATHS`, `WHAT`, `REASON` | placeholders | `WHAT`, `REASON`, `TIP`, `SHA12` | `SKILL.md:919,952,988` | Consistent |

## Findings

#### 1. The limits bullet reads "Deferred or Won't-Fix" rows and leaves out `Acknowledged`, the usual status for a standing amber

**Severity:** Inconsistent
**Location:** doc:222-224 (draft), doc:95 (test table)
**Move:** 3 (consumer contract), 8 (what counts as present)
**Confidence:** High on the vocabulary and counts; Medium on how often it changes a line
**Legibility-target:** for-author

Precedent: the closed status vocabulary, used in `skills/code-review/references/rubric.md:220-230`

Evidence:
- doc:222-223: `a departure from the brief, or a defect or a limit in how the merged result behaves, that the marker ("the loop says ..."), a Deferred or Won't-Fix row of the rubric or the entry's own text names ([3])`
- `rubric.md:224`: `| `Acknowledged` | 🟡, 🟢 | stands with a [qualifying author note](#qualifying-author-note) | the note |`
- Q-488's rubric at 8386920a, row A20: `| Acknowledged | Documented in the research doc's For the dev cycle (two transition bullets) with the remedy`

`Acknowledged` means the defect ships unfixed with a note. The gate reads such a row as closed, so its line says "clean".

I scanned the status cells of the rubrics that the 26 entries cite:
- Q-465, Q-467, Q-485 and Q-488 have standing rows that are all `Acknowledged`, with no Deferred or Won't-Fix row.
- Q-488's A20 is the limit shown in the doc's own worked example. Read literally, the rubric source misses it, and it appears only because the marker or the entry's text also names it.
- Q-487's A32, the "new residual" the doc's table counts as a limit, is `Acknowledged` too.

A21 added the rubric as a source precisely for limits the marker omits. With this word missing, that safeguard fails for the largest class of standing ambers, and the line could read "none that the record shows".

**Recommendation:** Write "an Acknowledged, Deferred or Won't-Fix row" at doc:223 and doc:95. Then re-check Q-465, the "none" entry with Acknowledged rows. Its C2 and C3 are small faults in a probe script (it fails with a relative OUTDIR and leaves its temp dir behind). Say whether they count, as G1 requires for Q-486.

#### 2. The `[3]` row may promise what a bare `[3]` does, but step 10 forwards only answers that carry a note or offered [4]

**Severity:** Inconsistent
**Location:** doc:237-239 (draft), doc:249-253 (the clauses that go elsewhere), doc:271 (Q-488 example)
**Move:** 3 (consumer contract), 7 (asymmetry between what is written and what is acted on)
**Confidence:** Medium-High
**Legibility-target:** for-author

Evidence:
- doc:237: `When a point names [3], the [3] row says what a bare [3] asks for (every point marked [3], if it says nothing else)`
- doc:271: `A bare [3] asks for both.`
- `SKILL.md:1440-1443`: `"Answered for you: Q-NNN, ..., read from the default branch's questions files." ... the `Applied:` IDs for TIP, its merge entry's included, whose answer carries a note for the loop or that offered [4], given as "Q-NNN (its first `Q-NNN:` line, or PATH:LINE, decides: [4] applies that row's option; no line keeps the pick)"`

A bare `Q-488: [3]` carries no note, and Q-488 offers no [4]. By step 10's wording its ID is left off the loop's prompt. Even when the ID is named, that sentence points the loop at the answer line, which holds only `[3]`, not at the option's row.

The owner is told that one character sends two jobs back, and the loop may be re-dispatched with neither. That spends a dispatch under the cap. Step 7 does say `done` re-dispatches "naming the ID" (`SKILL.md:1047`), so a careful cycle could recover. Q-380 is a past bare [3] with such text.

A23's fix covers the entry side but not this reader.

**Recommendation:**
- Add a fourth clause to the "go elsewhere" list, for step 10's send-back line. The ID is also named when the entry's `[3]` row says what a bare [3] asks for, given as "a bare [3] asks for what that row says".
- Name `test/scripts/build-loop-orchestrator.bats:535` under "What would have to change". It pins the adjoining "or that offered [4], given as ..." text.

#### 3. REASON quotes the brief or the `8.` line, whose usual content is the floor claim the next sentence bans

**Severity:** Minor
**Location:** doc:243-245
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- doc:243-245: `the brief's stated reason ("its brief says ..."); the reason in the record's `8.` line ("the cycle record says ..."); ... In this line, never state that the floor or a gate rule holds a path unless a gate line for this TIP shows it.`
- `docs/working/briefs/2026-12-15-critic-report-names.md`: ``skills/code-review/SKILL.md` and the other `SKILL.md` files are instruction files, which the self-merge floor always refuses.`
- `SKILL.md:1124-1126`: `the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`.`

Step 8 tells the cycle to put the refusing path or rule in the source REASON reads from. For a review brief, `--check` prints no floor verdict (doc:84). So one cycle may quote the claim as "its brief says", and another may drop it as banned.

The first form could repeat a false floor claim under attribution. The second could lose the only true reason. The Q-488 example settles it well by naming only the kind of file ("the change edits a skill's prompt file"), but no rule says to do that.

**Recommendation:** Add one clause: "where that reason claims the floor or a never glob, give only the kind of file it names".

## Earlier API rows

| Row | Check at aeeb02ee | Verdict |
|---|---|---|
| A20 | doc:253 reads "with their open points and anything not checked, if any"; doc:196 agrees | Fixed |
| A22 | The `merge-gate-` case and the `8.` line case come before the fallback (doc:241-244). The Q-462 example now says it edits gate code (doc:278) | Fixed; wording edge in finding 3 |
| A23 | The [3] row rule and the dispatch-cap sentence are at doc:237-239 | Fixed in the entry; step 10 remainder is finding 2 |
| C7 | A `none` rubric line skips the point (doc:219-220), and "no usable STAMP beside a rubric" is narrowed (doc:230) | Fixed; its docs-only wording is G3 |
| C8 | One form for a settled point, with its own WHAT when only settled ones remain (doc:231-235) | Fixed |
| C10 | Specimens of the three missing forms are assigned to the build unit's test case (doc:255) | Fixed as a hand-over; the forms are still not shown |

## The brief's six acceptance criteria

1. **Motive, list, counts and the rule behind each: met** (doc:28-84, appendix A-B).
2. **Test, wrong cases, cost of a wrong label: met** (doc:86-115). Finding 1 and G1 are edges of one point, not gaps in the criterion.
3. **Divergent design over the six named candidates, against constraints and the gate: met** (doc:117-196).
4. **Exact text, three real entries, scripts and tests to change, falsifier: met.** The change list grows by one clause and one pin if finding 2 is taken.
5. **No question the record answers: met.** None is asked.
6. **Doc with a "For the dev cycle" section naming unit, paths and policy: met** (doc:307-312).

Still owed at landing: the brief reads `Status: open`, and its last bullet asks for `done` in the change that merges this work.

## What Looks Good

- The line changes nothing the gate parses: heading, option numbers and `--check-answer` stay as they are.
- It sits among "the lines needed to decide", so the Rules' order holds without an edit.
- One line on every merge entry avoids an ambiguous absence, as `How it was reviewed` does.
- The pinned phrase the step 7 clause breaks is correctly named (`build-loop-orchestrator.bats:1595`). I found no pin on the step 10 "merge entries marked" phrase.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | `Acknowledged` rows are not read as limits | Inconsistent | doc:222-224, 95 | High / Medium |
| 2 | Step 10 does not forward a bare [3] | Inconsistent | doc:237-239, 249-253 | Medium-High |
| 3 | REASON's sources carry the floor claim it bans | Minor | doc:243-245 | Medium |

## Overall Assessment

The line fits the merge-entry grammar in name, place and shape, and the earlier fixes hold. The remaining gaps are where the draft meets two neighbours it does not quote: the rubric's status vocabulary and step 10's send-back line. Each takes a word or a clause, in place. None blocks merging a research doc, but the build unit will copy this text.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation."
- **Answered:** the draft against the entry grammar, steps 7-10, the Rules, owner.md, the rubric vocabulary and the bats pins; the six named API rows; the six acceptance criteria.
- **Out of scope:** fact-check rows G1-G6 and caveats (cited only where they touch a finding), re-running the draft's git commands, security and performance.
- **Escalate:** nothing needs the owner. The orchestrator chooses between fixing findings 1 and 2 now and handing them to the build unit.
- **Decisions I made:** I rated findings 1 and 2 Inconsistent, not Breaking, because nothing consumes the draft yet. The status scan was a regex over rubric rows, spot-read for Q-460, 465, 480, 486, 487 and 488. I wrote no files, and started no agents or background processes.
