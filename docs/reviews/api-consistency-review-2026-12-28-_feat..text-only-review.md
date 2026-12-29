Commit: ea65edaf

# API Consistency Review — feat/text-only-review (pass 2, confirming)

**Scope:** `git diff main...HEAD`, whole branch; `docs/reviews/` read as context only
**Date:** 2026-12-28
**Based on:** shared-p2b.md (fact-check summary F1–F8, k=3), pass 1's rubric and API-consistency report
**Method:** by reading and grep. No test suite was run, and nothing in the worktree was changed.

### Baseline Conventions

- **One owner per rule, others link.** `review-fix-loop.md` says "Each rule is stated in one place; the others link to it."
  - Pass counts and exits belong to `review-fix-loop.md`.
  - Step order belongs to `pr-prep.md`.
  - Tiers and rubric lines belong to `references/rubric.md`.
  - Flags and agent selection belong to `SKILL.md`.
- **Severity is read from `rubric.md`.** The build-loop prompt tells each loop to take "the rules that judge your work (severity, the words that close a row)" from that file.
- **The rubric template has a mirror.** Changes to it are copied to `test/skills/code-review/rubric-current-format.md` in the same commit (`rubric.md:69-72`).
- **An exception to an old rule is written where the old rule stands**, as a short clause with a link.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `#### Text-only scope` / "text-only scope" | section, term | "full-branch scope", "Partial-scope reviews", `#### Large diff triage` | `skills/code-review/SKILL.md` Step 1 | Consistent |
| `### Text-only branches` | section | `### Early split trigger`, `### Size re-check` | `workflows/review-fix-loop.md` | Consistent |
| `text-only at <sha>` (Scope line) | rubric marker | `Loop closed at <sha>`, `Loop-pass short-circuit: used at <sha>` | `skills/code-review/references/rubric.md`, `SKILL.md` | Name consistent; missing from the template (finding 5) |
| `k=1 (text-only scope, decision log 100)` | header value | `k=1 (loop pass, decision 031)`, `k=2 (one replicate failed)` | `SKILL.md` Stage 1 | Consistent |
| `text-only scope` (skip reason) | rubric cell value | `loop-pass short-circuit (behavioral red confirmed)` | `SKILL.md`, First-red short-circuit | Consistent |
| `text-only` / `full` (command output) | output token | `--full` (scope flag), `lite-review.py --mode full` | `SKILL.md:129`, `scripts/lite-review.py` | `full` collides with `--full` (finding 8) |

### Findings

#### 1. The instruction-is-behavior red rule is missing from the file loops must take severity from

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:194-195` against `skills/code-review/references/rubric.md`, "Unified Severity Mapping" and "Fact-check red is scoped by subject"; `scripts/build-loop.sh:2485`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md:194` "An Incorrect about what an instruction has an agent do, or about a command it quotes, is about behavior: 🔴, not the 🟡 of a doc-only Incorrect."
- `rubric.md` mapping: 🟡 for "**Incorrect (high) on a comment/doc only**". `rubric.md` never mentions text-only scopes in its severity rules.
- `build-loop.sh:2485` "Take the rules that judge your work (severity, the words that close a row) from that installed file", where the file is `rubric.md`.

This builds on fact-check F4. The consequence F4 does not state is that tier now sets the loop's length:
- A Must Fix in pass 2 is one of the triggers for a third pass.
- A Must Fix also blocks the "first or second pass is also the last" rule.

A loop that follows its prompt literally rates the fault amber and can stop at pass 2. One that follows `SKILL.md` rates it red and runs pass 3. That is the rating dependence pass 1's A1 fix was meant to remove. The count of three only covers the case where other faults are present.

**Recommendation:** Move the rule to `rubric.md`'s "Fact-check red is scoped by subject" paragraph, with "high confidence". Leave a link in `SKILL.md`.

#### 2. After a clean first pass, the loop's cap can be read as one or two

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:82`, `:83` and `:86`, against the counter and send-back rules in "Hard cap (3 iterations)"
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `:82` "The last pass is the second."
- `:83` "A first or second pass is also the last when its fixes touch only the branch's own records … and it raised no Must Fix finding."
- `:86` "The last pass is this loop's cap: where this document counts three iterations, for the cap decision or a send-back, count to it instead."

Pass 1's A4 fix covers a loop that ends at pass 2. It is ambiguous when the loop ends at pass 1, on a clean pass or a records-only one. If "the last pass" means the pass that ended the loop, the cap is one. A branch the dev cycle then sends back (a non-exempt conflict, say) has used its cap, and must write a cap decision before any more work. With no separable parts that defaults to `escalate`, which stops for the owner after one pass. If the cap is two, the loop simply runs pass 2. An ordinary loop that closes on its first pass still has two iterations in hand.

**Recommendation:** Make the cap a number, separate from the pass that ended the loop. For example: "The cap is two, or three when the third pass is due; a loop that ended earlier has not used it."

#### 3. The rubric template changed but its required mirror did not

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md:175-176` against `test/skills/code-review/rubric-current-format.md:84-85`
**Move:** 3 (test drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `rubric.md:69-72` "changes to the template here must be mirrored there in the same commit."
- Template at HEAD: "corroborating fact-check evidence) or left out on a text-only scope."
- Worked example at HEAD: "corroborating fact-check evidence). This section makes coverage limits auditable across runs."

The two sentences are identical on `main`; pass 1's C3 fix changed only one. The worked example is described as "kept in sync", so its reader sees the old definition.

**Recommendation:** Copy the changed sentence into `rubric-current-format.md`.

#### 4. Three-iteration wording remains at the places a text-only loop acts on

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md`, "Per-iteration header"; `workflows/pr-prep.md:255`; `guides/pr-prep-quick-ref.md:53`
**Move:** 3 (documentation drift)
**Confidence:** High on the text, Medium on the effect
**Legibility-target:** for-author

**Evidence:**
- The header rule requires the literal `Iteration N of 3` and says "Skipping the header is itself an error".
- `review-fix-loop.md:86` limits its substitution to "the cap decision or a send-back", so the header is not covered.
- `pr-prep.md:255` "**e. Exit or repeat (hard cap: 3 iterations).**"
- `pr-prep-quick-ref.md:53` "If none holds after 3 loops, stop and record the cap decision".

A text-only loop must announce a bound of 3 while its cap is normally 2, although the header exists to show the live cap. The quick reference is a checklist; its only text-only pointer is at step 3a, so an agent working through 3e gets the wrong stopping point. Pr-prep's 3a and 3d both carry the exception, but 3e does not.

**Recommendation:** Add the header to `:86`'s list (for example `Iteration N of 2`, and `of 3` once a third pass is due). Add the link at pr-prep 3e and quick-ref line 53.

#### 5. `text-only at <sha>` is described in prose but absent from the template that sets the Scope line

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md`, template line `**Scope:** [branch/range] | …`, against its `Fact-check runs:` paragraph and `skills/code-review/SKILL.md:202-203`
**Move:** 2 (naming), 3
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: conditional header lines are described at the template's Scope line, used in `skills/code-review/references/rubric.md` ("goes directly under the template's `**Scope:**` line" for `Skill file:`, `Fix-commit drift check:` and `Workflow file:`)

The rubric says "Use this exact format", and its Scope placeholder is only `[branch/range]`. The new marker appears in the middle of the paragraph on another line's grammar. It is the only rubric header text that separates a valid `1, 1` from a loop that skipped its three-run pass (pass 1's A8, and the reason given for deferring A9). An agent filling in the template can miss it, and nothing would report the omission.

**Recommendation:** Extend the placeholder to `[branch/range][, text-only at <sha>]` and mirror it, in the same edit as finding 3.

#### 6. The loop rule forbids the only flag that this section says skips the gate's pause

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:81`, `workflows/pr-prep.md:159` and `:235`, `scripts/build-loop.sh:2485`, against `skills/code-review/SKILL.md:196` and "Fact-Check Gate"
**Move:** 3 (subtle behavior change)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md:196` "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else".
- `review-fix-loop.md:81` "run it without `--loop-pass`".
- The gate pauses on any high-confidence Incorrect and offers "Fix first" and "Skip critics".

With a user present, the first pass of a text-only loop used to go through without a pause, because `--loop-pass` implies `--no-gate`. Now every pass can pause. Two of the three choices end the pass without critics, though each pass is now meant to be a confirming one. Runs with no user are unaffected, since the gate takes Continue.

**Recommendation:** Have `review-fix-loop.md:81` say `--no-gate` without `--loop-pass`, or say that the pause is intended.

#### 7. "Selects no contextual critic" does not clearly cover `architecture-review`

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:192-193` against the skill's opening list and Step 4
**Move:** 2 (terms), 3
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `architecture-review` classed as "**Structural critic**", separate from "**Contextual critics**", used in `skills/code-review/SKILL.md` (opening list and Step 4)

Step 4 says it is "unlike the advisory contextual critics" and can raise a 🔴. Step 5's heading does call all of its rows contextual. An orchestrator reading a text-only change that moves or renames skills could therefore go either way. Row 100 fixes the panel at the fact-check and two critics, so the intent is that it does not run.

**Recommendation:** Write "Step 5 selects no critic, `architecture-review` included".

#### 8. The command prints `full`, which is also the name of a scope flag

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:174` against `:129`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `--full` meaning full-branch scope used in `skills/code-review/SKILL.md:129`

In this skill `--full` sets the diff range; here `full` means the full set of agents. A user who passes `--full` to get the whole review on a text-only branch still gets the small one. The flag that restores it is `--all-critics`, which Step 6 does say.

**Recommendation:** No change is required. If the command is edited for F2, print `not text-only` instead and update the test.

#### 9. Two remaining statements omit the exception

**Severity:** Informational
**Location:** `docs/decisions/log.md`, row 63; `skills/code-review/references/rubric.md`, the `Loop closed at` paragraph
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

- **Row 63.** Row 100 says it narrows rows 90 and 63. Row 90 gained "(Narrowed by row 100 for text-only changes.)", but row 63 did not. Row 63 is the one that pr-prep 3a and the loop prompt cite, and it says "the flag alone sets k".
- **`rubric.md`.** It says "a later loop pass that finds it starts a new loop". Text-only passes run without the flag and do the same (`SKILL.md:197-198`), so "loop pass" is too narrow there. The rubric names `SKILL.md` as the owner, so the risk is low.

**Recommendation:** Add the same note to row 63. Change "a later loop pass" to "a later pass of a loop".

#### 10. An escalation to a critic that text-only never runs becomes an amber

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:190-193` against its "Dead-letter rule"
**Move:** 3
**Confidence:** Low; from reading, not observed in a run
**Legibility-target:** for-orchestrator-synthesis

The dead-letter rule turns a fact-check escalation whose named critic never ran into a 🟡 row. On a text-only scope, `performance-reviewer`, `test-strategy` and the rest never run by default. An escalation to one of them therefore lands as a Must Address row that needs a fix or a note. If it concerns the delivered text, it also counts toward the three-finding trigger. The rule works as written, but its effect on a two-pass loop is not mentioned.

**Recommendation:** Tell the single fact-check agent which critics will run, so it addresses escalations to those or to the orchestrator.

### Pass 1 fixes: do they hold?

| Pass 1 row | Holds? |
|---|---|
| A4 (last pass is the cap) | For loops ending at pass 2 or 3. Ambiguous for pass 1 (finding 2); header and 3e left over (finding 4) |
| A5 (`--loop-pass` wording) | Yes; Step 6, Stage 2.5 and the section agree. Finding 6 is a new consequence |
| A6 (pr-prep 3d) | Yes |
| A7 (`Loop closed at`) | Yes in `SKILL.md`; `rubric.md` wording is narrower (finding 9) |
| A8 (rubric shows text-only) | Partly; the template lacks it (finding 5) |
| A9 (merge entry) | Still deferred. See the note below |
| C3 (skip signal) | Yes, but the edit broke the template mirror (finding 3) |
| C4 (`--all-critics`) | Yes; both definitions agree |
| C5 (old rule in lists) | Yes for the places it named |

**A9 record note, for the orchestrator:** the row's Status is `Deferred`. `rubric.md`'s status words require an override-log row for that word, and this branch does not change `docs/reviews/override-log.md`. Add the row. Alternatively use `Acknowledged`, which fits a note with a revisit trigger, but pr-prep 3b still asks for a log row for any finding left unfixed.

### What Looks Good

- The scope test and the pass count each have one owner. Pr-prep, the quick reference and the loop prompt link or point to them.
- The k=1 exception appears at each place that sets or reports k: the opening list, Step 7, Stage 1, the reminders, and `rubric.md`'s `Fact-check runs:` rule.
- `Fact-check runs: 1, 1` fits the existing grammar, so `scripts/lib/rubric-check.sh` needs no change.
- The third-pass trigger is worded the same in the workflow, row 100 and the roadmap.
- The loop prompt overrides `--loop-pass` in the sentence right after the one that requires it, and a test pins that.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Red rule for instructions missing from `rubric.md` | Inconsistent | `skills/code-review/SKILL.md:194` | High |
| 2 | Cap is one or two after a clean first pass | Inconsistent | `workflows/review-fix-loop.md:82-86` | Medium |
| 3 | Template mirror not updated | Minor | `skills/code-review/references/rubric.md:176` | High |
| 4 | "3" remains in the header rule, pr-prep 3e and quick-ref | Minor | `workflows/pr-prep.md:255` | High / Medium |
| 5 | `text-only at <sha>` not in the template | Minor | `skills/code-review/references/rubric.md` | Medium |
| 6 | Attended text-only passes can now pause | Minor | `workflows/review-fix-loop.md:81` | Medium |
| 7 | `architecture-review` not clearly excluded | Minor | `skills/code-review/SKILL.md:192` | Medium |
| 8 | `full` output against `--full` flag | Informational | `skills/code-review/SKILL.md:174` | Medium |
| 9 | Row 63 and `Loop closed at` wording | Informational | `docs/decisions/log.md` row 63 | High |
| 10 | Escalations to critics that never run | Informational | `skills/code-review/SKILL.md:190` | Low |

### Overall Assessment

The change follows the repo's one-owner pattern, and nothing here breaks an existing consumer: ordinary reviews and loops behave as before. Findings 1 and 2 matter most, because two agents reading the installed files could run a different number of passes or stop for the owner at different points. Both can be fixed in a sentence or two. The minor findings are one-line edits, and 3 and 5 can share one edit to the template and its mirror.

### Goal-Alignment Note

- **Success criterion restated:** a critique structured per the api-consistency-reviewer skill, complete as the confirming pass's inventory, returned in full.
- **Answered:** yes. I compared the skill's flags and sections, the rubric's header lines, the loop's pass and exit rules, pr-prep's steps, the quick reference and the build-loop prompt with each other and with `main`. Pass 1's API-related fixes were re-checked.
- **Out of scope:** the replay figures (F1), what the scope command lets through (F2, F3, F6) and test strength (F7), except where a finding above adds a consequence. The branch's tests were not run.
- **Escalate:** to the orchestrator:
  - Finding 1 is where the fact-check's F4 escalation lands; merge the two rows.
  - Finding 2 and F5 concern the same bullets (`review-fix-loop.md:82-86`), so fix them in one edit.
  - A9's missing override-log row needs writing before the loop closes.
