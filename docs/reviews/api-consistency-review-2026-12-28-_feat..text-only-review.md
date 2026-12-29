Commit: a34ad03a

# API Consistency Review — feat/text-only-review (pass 3, last)

**Scope:** `git diff main...HEAD`, whole branch; `docs/reviews/` read as context only
**Date:** 2026-12-28
**Based on:** shared-p3b.md (fact-check summary G1–G4 and escalations, k=3), and the rubric and API-consistency report of pass 2
**Method:** reading and grep. I ran no test suite and changed nothing in the worktree.

### Baseline Conventions

- **One owner per rule; others link.** Pass counts and exits belong to `workflows/review-fix-loop.md`. Step order belongs to `workflows/pr-prep.md`. Tiers and rubric header lines belong to `skills/code-review/references/rubric.md`. Flags and agent selection belong to `skills/code-review/SKILL.md`.
- **An exception is written where the old rule stands**, as a short clause with a link. This branch does so in SKILL.md's opening list, Step 4, Step 6, Step 7, Stage 1, Stage 2.5 and the reminders.
- **User-facing flags are listed in SKILL.md Step 1 (scope) or Step 6 (critics and loop).**
- **A narrowed decision-log row gets a short note in the older row**, as rows 63 and 90 now have.
- **Build loops read severity from `rubric.md`** (`scripts/build-loop.sh:2485`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `#### Text-only scope` | section, term | "full-branch scope", `#### Large diff triage` | `skills/code-review/SKILL.md` Step 1 | Consistent |
| `### Text-only branches` | section | `### Early split trigger`, `### Size re-check` | `workflows/review-fix-loop.md` | Consistent |
| `text-only at <sha>` | rubric marker | `Loop closed at <sha>`, `used at <sha>` | `skills/code-review/references/rubric.md`, `skills/code-review/SKILL.md` | Consistent, and now in the template. No rule removes it (finding 3) |
| `k=1 (text-only scope, decision log 100)` | header value | `k=1 (loop pass, decision 031)`, `k=2 (one replicate failed)` | `skills/code-review/SKILL.md` Stage 1 | Consistent |
| `text-only scope` | skip reason | `loop-pass short-circuit (behavioral red confirmed)` | `skills/code-review/SKILL.md`, First-red short-circuit | Consistent |
| `text-only` / `full` | command output | `--full` | `skills/code-review/SKILL.md:129` | Settled as C15; not raised again |
| `Iteration N of 2` | header line | `Iteration N of 3`, `Iteration 4 of N` | `workflows/review-fix-loop.md` | Consistent |
| ", a text-only review" | merge-entry clause | "docs only: no rubric expected" | `skills/dev-cycle/SKILL.md` step 7 | Consistent |

### Findings

#### 1. The new red rule changes ordinary loops through the first-red short-circuit, whose own definition was not updated

**Severity:** Inconsistent
**Location:** `skills/code-review/references/rubric.md`, "Fact-check red is scoped by subject" and the Unified Severity Mapping table (`:397-398`), against `skills/code-review/SKILL.md:782-796` (short-circuit mechanics 1 and 2)
**Move:** 3 (consumer contract, subtle semantic change)
**Confidence:** High on the text, Medium on the effect
**Legibility-target:** for-author

**Evidence:**
- `rubric.md`: "An instruction that an agent follows (a skill, a workflow, a prompt) is behavior, not a doc: a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴."
- `SKILL.md` mechanic 1: "A fact-check high-confidence Incorrect on **behavioral/contract** code is a red; a comment/doc-only Incorrect is 🟡 under T and does **not** trigger the short-circuit."
- Mechanic 2: "most fact-check Incorrects are comment/doc (→🟡, no fire)", with an expected value from a "~1-in-225 trigger rate".

The fact-check escalation already says that the rule reaches every review and that row 100 omits this. The consequence it does not state is in ordinary loops:
- Take a mixed branch (a script plus skill text) on a `--loop-pass`. By `rubric.md`, a wrong instruction is now a behavioral red, so the pass skips the critic panel. By mechanic 1's "code", it does not. Two agents reading the installed files can run different critics.
- In a repo whose product is instructions, the trigger will fire more often than mechanic 2's figure says.
- The mapping table still reads "**Incorrect (high) on a comment/doc only**" with no pointer. An agent that uses only the table can rate a wrong skill instruction amber.

Pass 2's A14 fix holds for text-only branches. This is what moving the rule to the shared file brought with it. Ordinary loops are bounded: the short-circuit fires once per loop, never skips security on an enforcement file, and the confirming pass still runs the full panel.

**Recommendation:** Say in mechanic 1 that a wrong instruction counts as behavioral, or that it does not trigger the short-circuit. Add "(an instruction an agent follows is behavioral; see below)" to the table's red cell. Add a clause to row 100 saying that this rule applies to every review.

#### 2. Four old `--loop-pass` and gating statements still stand without the exception

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:132-150` (Loop-pass default range), `:315-320` (Step 6), `:768-770` (First-red short-circuit), `:853-866` (Stage 1.5)
**Move:** 3 (documentation drift)
**Confidence:** High on the text, Low on the effect
**Legibility-target:** for-author

**Evidence:**
- `:148` "Only the final confirming pass (the one run to declare the branch clean) runs without `--loop-pass`". On a text-only branch every pass does.
- `:315` `--loop-pass` is "set by `pr-prep`'s loop for every pass except the terminal clean check". Pr-prep no longer does that on a text-only branch. The clause added at the end of this entry covers what the flag does, not when it is set.
- `:768` "Applies **only** when `--loop-pass` was passed". The text-only section says such a pass "never short-circuits".
- Stage 1.5 may downgrade security and API consistency. The text-only section says it "skips neither".

The text-only section does override all four, so an agent that keeps it in mind acts correctly. However, the short-circuit and Stage 1.5 sections sit about 600 lines later and are read at the moment of action. Stage 1 and Stage 2.5, in the same position, both carry the exception. The skip at `:768` matters only if someone passes the flag on a text-only branch, which the loop says not to do.

**Recommendation:** Add "(not on a [text-only scope](#text-only-scope))" at `:148`, `:315`, `:768` and the opening of Stage 1.5.

#### 3. Nothing removes `text-only at <sha>` when a branch stops being text-only

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:84`, `skills/code-review/references/rubric.md` (Scope line), `skills/dev-cycle/SKILL.md:1040-1045`
**Move:** 7 (asymmetry), 8 (when the field is absent)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `review-fix-loop.md:84` says to put the commit on the Scope line. For the case where a condition no longer holds, it says only that "the next pass and the rest of the loop run under the full rules".
- Step 7 of the dev cycle adds ", a text-only review" whenever the Scope line "says `text-only at`".
- For the other marker lines, `rubric.md` states both how to add and how to remove them ("removes both marker lines").

The rubric is updated in place. A loop that turns into a full review at pass 3 can keep the marker from pass 2. The merge entry would then call `1, 1, 3` "a text-only review", although the last pass was a full one. The opposite case is unclear too: the marker has no wording for a loop whose earlier passes were not text-only.

A related edge has the same cause. A clean pass writes `Loop closed at`. If a Consider fix then breaks the scope, the next pass finds that line and starts a "new loop" (Step 1). That restarts the `Fact-check runs:` line, while `:84` says the loop continues "with the same counter". The iteration counter is safe, since "Hard cap" says that line does not reset it. Only the record of the earlier pass's runs is lost.

**Recommendation:** In `:84`, add: "take `text-only at` off the Scope line, and any `Loop closed at` line the pass wrote".

#### 4. The loop now depends on `--no-gate`, which the skill's flag list does not define and pr-prep does not mention

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:81` against `skills/code-review/SKILL.md` Step 6 (`:301-321`), `workflows/pr-prep.md:159` and `:235`
**Move:** 3 (consumer contract)
**Confidence:** High on the text, Medium on the effect
**Legibility-target:** for-author

**Evidence:**
- `review-fix-loop.md:81` "run it without `--loop-pass`, and with `--no-gate`".
- In SKILL.md, `--no-gate` appears only as something `--loop-pass` "implies" (`:318`), in the gate's own section (`:762`) and in mechanic 6 (`:830`). It has no entry in Step 6.
- `pr-prep.md:159` "fewer passes, none with `--loop-pass`, one fact-check run each"; `:235` "run every review skill on the full branch, without `--loop-pass`". Neither mentions `--no-gate`.

Pass 2's C13 fix holds in the workflow that owns the rule. Pr-prep is where the command is composed, and its first line shows a literal `/code-review --loop-pass`. An agent with a user present that drops the flag as pr-prep says, without following the link, gets the pause back. The build-loop prompt has the same omission, but runs with no user never pause.

**Recommendation:** Add a `--no-gate` entry to Step 6. In pr-prep 3a and 3d, write "with `--no-gate` instead of `--loop-pass`".

#### 5. The skill's one-line version of the red rule is wider than the rule it links to

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:198-199` against `skills/code-review/references/rubric.md`, "Fact-check red is scoped by subject"
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md`: "A wrong instruction or quoted command is about behavior, not doc-only".
- `rubric.md`: "a high-confidence Incorrect about what **it** has the agent do, or about a command **it** quotes", where "it" is an instruction that an agent follows.

By the first, a wrong command in a README or a research doc is behavioral. By the second, it is not. The text-only scope covers both kinds of file, so this is where the difference matters: a red in pass 2 makes a third pass due, and any red in pass 1 rules out stopping there. The skill's version also omits "high-confidence". Loops take severity from `rubric.md`, which limits the effect.

**Recommendation:** Reduce the bullet to the link: "How a wrong instruction is rated is in rubric.md, 'Fact-check red is scoped by subject'."

#### 6. Decision-log rows 61 and 91 also state the narrowed rules, with no note

**Severity:** Informational
**Location:** `docs/decisions/log.md`, rows 61 and 91, against row 100
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Row 91: k=1 "stays, paired with the three fact-check runs of a loop's final confirming pass (row 63)".
- Row 91's accepted risk: "a defect one fact-check run misses on a middle pass is caught only if the final pass's three runs see it".
- Row 61 (2): "Iterations 2+ run `/code-review --loop-pass --range <sha>..HEAD`".
- Row 100 says it narrows rows 90 and 63 only.

Pass 2's C16 fix added the note to row 63, and row 90 already had it. Row 91 matters more than row 61: it is the owner's answer that accepted k=1 because the final pass runs three, and a text-only loop has no such pass. The owner asked for the lighter review, so this concerns the record, not permission.

**Recommendation:** Add row 91 to row 100's "Narrows" sentence, and the same short note to row 91. Row 61 can have it too.

### Do the fixes of passes 1 and 2 hold?

| Row | Holds? |
|---|---|
| A4, A16 (the cap) | Yes. The cap is a number, and a loop that ended sooner "has not used it up" |
| A5 (`--loop-pass` wording) | Yes in Step 6 and Stage 2.5; other sites remain (finding 2) |
| A6 (pr-prep 3d) | Yes. The lead-in cancels item 1 and the short-circuit paragraph |
| A7, C16 (`Loop closed at`) | Yes. `SKILL.md` and `rubric.md` agree; row 91 remains (finding 6) |
| A8, C11 (Scope line and mirror) | Yes. The template has the marker and the mirrored skip text matches; removal is not covered (finding 3) |
| A9 (merge entry) | Yes, on the marker's presence (finding 3) |
| A14 (red rule in `rubric.md`) | Yes for text-only loops; side effect on ordinary ones (finding 1), paraphrase too wide (finding 5) |
| A15 (closing re-check) | Yes. Both conditions, on the committed tip, with a way on after a third pass |
| C3, C4, C14 (skip signal, `--all-critics`, `architecture-review`) | Yes |
| C5 (old rule in lists) | Yes for the places it named. `guides/skill-trigger-guide.md`, the skill's description and `AGENTS.md:30` are summaries, as settled |
| C12 (the number 3) | Yes in the header rule, pr-prep 3e and the quick reference |
| C13 (`--no-gate`) | Yes in the workflow; not in pr-prep or the flag list (finding 4) |
| C17 (escalations) | Yes. The brief names the critics that will run |

### What Looks Good

- The third-pass trigger has the same three conditions in the workflow, row 100 and the roadmap.
- The k=1 exception appears at every place that sets or reports the fact-check count.
- `Fact-check runs: 1, 1` fits the existing grammar, so the gate's parser needs no change.
- The build-loop prompt puts its exception right after the rule it replaces, names the installed workflow, and has a test that pins it.
- Condition 1 fails toward the full review. A stacked branch with code below it therefore gets the full review, which matches the skill's `main...HEAD` default.
- Pr-prep 3e, the quick reference and the exit conditions all say the text-only cap is lower without restating the rule.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | New red rule reaches the short-circuit in ordinary loops, whose definition was not updated | Inconsistent | `skills/code-review/references/rubric.md:397`, `skills/code-review/SKILL.md:782` | High / Medium |
| 2 | Four `--loop-pass` and gating statements lack the exception | Minor | `skills/code-review/SKILL.md:148`, `:315`, `:768`, `:853` | High / Low |
| 3 | Nothing removes `text-only at <sha>` | Minor | `workflows/review-fix-loop.md:84` | Medium |
| 4 | `--no-gate` missing from the flag list and pr-prep | Minor | `workflows/review-fix-loop.md:81` | High / Medium |
| 5 | Skill's version of the red rule is wider than `rubric.md`'s | Minor | `skills/code-review/SKILL.md:198` | Medium |
| 6 | Rows 61 and 91 lack the note | Informational | `docs/decisions/log.md` | High |

### Overall Assessment

The change is consistent with the repo's one-owner pattern, and I found nothing Breaking. The pass counts, the cap and the fact-check count now read the same wherever a loop looks for them. Finding 1 is the one to fix before landing: it is the only place where a rule written for text-only changes alters how ordinary reviews run, and two installed files disagree on the result. The rest are clauses of a line or less. No pass reads the fixes, so prefer the smallest edits: deleting the paraphrase in finding 5 is safer than rewording it.

### Goal-Alignment Note

- **Success criterion restated:** a critique structured per the api-consistency-reviewer skill, with a complete inventory for the loop's last pass, returned in full.
- **Answered:** yes. I compared the skill's flags and sections, the rubric's header lines and severity rules, the loop's pass and exit rules, pr-prep's steps, the quick reference, the dev cycle's merge entry and the build-loop prompt with one another. I also re-checked the API-related fixes of passes 1 and 2.
- **Out of scope:** the replay figures (G1), the research doc's wording (G2), test coverage, and what the scope command lets through. G3, G4 and the waived-red escalation are the fact-check's; I add no consequence to them. I ran no tests.
- **Escalate:** to the orchestrator:
  - Finding 1 is where the fact-check's escalation about the red rule's reach lands; merge the two rows.
  - Finding 3 and G4 touch the same bullets in `workflows/review-fix-loop.md`, so fix them in one edit.
  - `test/skills/code-review-factcheck-replication.bats` pins phrases that the fixes for findings 3, 4 and 5 may touch: the re-check bullet, pr-prep's "item 1 and the short-circuit paragraph" clause, and "A wrong instruction or quoted command is about behavior, not doc-only". Finding 5's fix needs that pin changed.
