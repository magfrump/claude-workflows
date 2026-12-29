Commit: a34ad03a

# Security Review: feat/text-only-review (pass 3, the last)

**Scope:** `git diff main...HEAD`, whole branch at a34ad03a (`docs/reviews/` read as context only)
**Date:** 2026-12-28
**Based on:** the pass 3 fact-check summary (k=3, items G1 to G4 and its escalations) and the rubric of passes 1 and 2 (A1 to A20, C1 to C17)

## Trust Boundary Map

```
B1 (new): [branch's paths, modes, diff content]  → [scope command + condition 2]     → [one fact-check run, two critics, short loop]
B2 (new): [one pass's findings and their tiers]  → [last-pass rule, closing re-check] → [loop ends, branch goes to merge]
B3:       [the loop's own account of its review] → [rubric Scope line, merge entry]   → [orchestrator or owner merges]
B4 (moved): [fact-check verdict on instruction text] → [rubric.md red rule]           → [first-red short-circuit in full loops]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: changed paths, modes, diff content | per commit | UNTRUSTED for choosing review depth (honest slips) |
| S2: checkout git config, working directory | runtime-mutable | UNTRUSTED for choosing review depth; the command pins the options that matter |
| S3: one fact-check run's verdict and its tier | per pass | UNTRUSTED as the sole trigger for more or less review |
| S4: installed skill, workflow and `rubric.md` | deploy-time | trusted as the source of rules (H1); they must agree with each other |
| S5: the rubric's `**Scope:**` line | per pass, loop-written | UNTRUSTED as proof of which review was made |

The loop puts its own branch in the smaller review, and the ratings then decide how much more is read. The path test leans well toward `full`. B4 is the new crossing: a pass 2 fix changed a rule that every review uses, not only text-only ones.

## Findings

#### 1. The new red rule makes full-review loops skip their critics more often, security included

**Severity:** Medium
**Location:** `skills/code-review/references/rubric.md:437-439`; `skills/code-review/SKILL.md`, "First-red short-circuit", mechanics 1, 2 and 7
**Boundary:** B4
**Move:** #5 (invert the control), #3
**Confidence:** High on the text; Medium on how often it fires
**Legibility-target:** for-author
**Evidence:**
> An instruction that an agent follows (a skill, a workflow, a prompt) is behavior, not a doc: a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴.

> If Stage 1 already yields a behavioral 🔴, skip the Stage-1.5/Stage-2 critic panel for this pass (all of it, except the security critic when mechanic 7 applies).

> most fact-check Incorrects are comment/doc (→🟡, no fire)

The fact-check escalation says that the rule reaches every review. The consequence it does not state is the short-circuit. Take an ordinary branch that changes a script and a skill. A wrong sentence in the skill used to be amber, and the critics ran. It is now a behavioral red, so on a `--loop-pass` the security, performance and API critics are all skipped. Security still runs only if the diff touches an enforcement file. A text fault thus postpones the first security read of the script.

Two bounds limit this: it can happen once per loop, and the final pass runs the full panel. But in a three-pass loop it costs one of the two critic reads that come before the last pass, whose own fixes nobody reads. Row 60 was written after exactly this deferral. The short-circuit's "≈ 0.3%" trigger estimate also assumed that such faults were amber.

This came in with the fix for A14 (pass 2). Text-only scopes are unaffected, because they never short-circuit.

**Recommendation:** In mechanic 1, say that a red about instruction text alone does not trigger the short-circuit. That keeps the merge-blocking tier and restores the old critic coverage. Also say in row 100 that the red rule applies to every review.

#### 2. A failed closing re-check can leave `text-only at <tip>` on the rubric

**Severity:** Low (a full pass or a cap decision still follows; the record is what is wrong)
**Location:** `workflows/review-fix-loop.md:84`; `skills/code-review/SKILL.md:206-207`; `skills/dev-cycle/SKILL.md:1043-1045`
**Boundary:** B3
**Move:** #3 (error path)
**Confidence:** High on the text; Medium that a loop follows it in this order
**Legibility-target:** for-author
**Evidence:**
> judge both conditions of the text-only scope again on the tip, and put that commit on the rubric's `**Scope:**` line. If one no longer holds, […] the pass just made was not the last

The instruction to write the commit comes before the outcome and does not depend on it. No sentence says to take the `text-only at` words off when a condition fails. A loop that reads this literally records `text-only at <tip>` for a tip that is not text-only.

The words can then survive into a rubric with `Fact-check runs: 1, 1, 3`, or into a cap decision. The merge entry keys on `text-only at` and tells the owner "a text-only review" of a loop that left that scope. This came in with the fixes for A9, A15 and C8 together.

The dev-cycle clause also says to read the line "from the rubric itself" without naming the branch's copy. Read from the default branch before a merge, the file is absent and the label is silently dropped.

**Recommendation:** Write "if both hold, put that commit on the `**Scope:**` line; if one does not, take `text-only at` off it". In dev-cycle, name `TIP:PATH`, as "Open points" does.

#### 3. Condition 2 catches a gate's commands but not a gate's rules in prose

**Severity:** Low (the security critic still reads the change on every pass; what is lost is two fact-check replicates, the performance critic and possibly a pass)
**Location:** `skills/code-review/SKILL.md:178-184`
**Boundary:** B1
**Move:** #11
**Confidence:** High (executed) on the command; Medium on the effect
**Legibility-target:** for-author
**Evidence:**
> a changed command block that decides a gate or a merge and that no test runs

A change to `skills/code-review/references/rubric.md` and `workflows/review-fix-loop.md` prints `text-only`, and prose there matches nothing in condition 2. So an edit that loosens a severity tier, an exit condition or the text-only rule itself gets the smaller review. Finding 1 is such an edit: three sentences of prose that changed what every review runs.

The repo already treats some of this text as code: `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` includes `^skills/dev-cycle/`. The choice may be deliberate, since three of the four covered replay branches changed such files. But no text states it as an accepted risk.

**Recommendation:** Either state in row 100 that gate and review rules in prose get the smaller review on purpose, or add them to condition 2. The second choice would take the review-rule and dev-cycle branches out of the replay's covered set, so the figures would need recounting. I recommend the first.

#### 4. The clause on script-read Markdown can be read too narrowly or too widely

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:181-183`
**Boundary:** B1
**Move:** #1, #11
**Confidence:** High on the paths; Medium on the reading
**Legibility-target:** for-author
**Evidence:**
> a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`; a build loop's own brief does not count)

The parenthesis reads as the complete list. Scripts here also read these files:
- `docs/reviews/override-log.md`, through `scripts/override-log-prefilter.py`. Its Won't-Fix rows suppress findings.
- The questions files, whose answers the gate reads.
- Three sections of `skills/dev-cycle/SKILL.md`, through `scripts/lib/migrations.sh`.

Read narrowly, a change to an override row's verdict counts as text. Read widely, the dev-cycle skill is excluded too. That would remove two of the four covered replay branches, including the one with the only red (the same branch as G1). For the dev-cycle sections the exposure is small, because a changed convention also needs a line in `migrations.sh`, which prints `full`.

In other projects, a prompt that product code loads (`src/prompts/system.md`) prints `text-only`, and "settings or rules" does not clearly name it.

**Recommendation:** Say "such as" before the two names, and add "or a prompt that a program loads". Say outright whether `skills/dev-cycle/SKILL.md` counts.

#### 5. "Full review" can run fewer critics than the text-only review on the documents it is meant to protect

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:164`, 194 and "Stage 1.5: Critic gating"
**Boundary:** B1
**Move:** #5
**Confidence:** Medium (by reading; it depends on how a loop applies the skip table)
**Legibility-target:** for-author
**Evidence:**
> a doubt about either means the full review

> `security-reviewer` | Diff is copy-only AND no string-literal change touches an HTML, SQL, shell, regex, auth, error-message, or URL/path context.

A text-only scope always runs security and API consistency. The full review lets Stage 1.5 skip both on a copy-only diff. A branch that rewords only `docs/constraints.md` is sent to the full review because it matters more. It can then get three fact-check runs and no critic. Stage 1.5's "when in doubt, run the critic" makes this unlikely, but nothing forbids it.

**Recommendation:** Add one clause to the section: a change that fails only condition 2 runs both critics, whatever Stage 1.5 would decide.

### Fixes of passes 1 and 2 checked

| Rows | Holds? |
|---|---|
| A1, A3, A4, A13, A16 (last-pass rule, figures, cap) | Yes. G1 and G4 are the remaining edges |
| A2, A15 (re-check before the end) | Yes for the decision; its record is finding 2 |
| A5, A6, A7 (`--loop-pass`, pr-prep 3d, `Loop closed at`) | Yes, by reading |
| A8, A9, C8, C11 (which review was made) | Yes for a normal exit; not when the re-check fails: finding 2 |
| A14 (wrong instruction is red) | Yes for text-only scopes; it opened finding 1 for the others |
| A17, C1 (modes, test-like names) | Yes: re-run cases gave no wrong `text-only` on condition 1's own terms |
| A18, C2, C9 (condition 2's names) | Yes for the files named; findings 3 and 4 are what is left |
| A10, A11, A12, A19, A20, C3 to C7, C10, C12 to C17 | No security consequence found |

G4 matters only on the reading at line 87: delivered text edited for a Consider item after a clean first pass would ship after one fact-check run. Line 83 is the safe reading, and G4's fix should follow it.

## Untested bypass candidates

- `a.md` with `Tests/x.md` or `spec/x.md`: run, prints `text-only`. The folder names are case-sensitive and `spec` is not listed. The text says "the names in the command", so this matches the rule. A fixture there is left to condition 2, which does not name fixtures.
- A command file whose body runs shell when invoked: not tested. Condition 2 names frontmatter only. No such line was found under `skills/` or `workflows/`.
- Cases for paths that a write-guard hook protects: not run, because the hook refused the script that named them. They were dropped, and the remaining cases ran without them.

## Endorsement Claims

- **Claim:** The bats file that covers the scope command passes at a34ad03a.
  **Location:** `test/skills/code-review-factcheck-replication.bats`
  **Evidence:** executed
  **Verified:** 21 of 21 tests passed.
  **Not verified:** the wordings with no failing test that the fact-check escalated.
- **Claim:** The build-loop prompt tests that match "review" or "prompt" pass.
  **Location:** `test/scripts/build-loop-dispatch.bats`
  **Evidence:** executed
  **Verified:** 12 of 12 selected tests passed, the review-line one included.
  **Not verified:** the rest of that file.
- **Claim:** The command prints `full` for this branch, for an empty diff, and when local `main` lacks a commit that adds a script.
  **Location:** `skills/code-review/SKILL.md`, "Text-only scope", condition 1
  **Evidence:** executed
  **Verified:** the extracted block, run in the worktree and in a scratch repository. This also closes pass 2's untested stale-`main` case.
  **Not verified:** a repository whose default branch is not `main`.
- **Claim:** The added prompt sentence interpolates no variable and names the installed workflow, in line with H1.
  **Location:** `scripts/build-loop.sh:2485`
  **Evidence:** read-static
  **Verified:** the sentence in the script's diff.
  **Not verified:** a real dispatch.

The scope rule as a whole gets no endorsement, because it has open candidates and findings 3 and 4.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The shell block passes paths to awk as data.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Red rule triggers the short-circuit in full loops | Medium | B4 | `references/rubric.md:437`; SKILL.md short-circuit | High / Medium |
| 2 | Failed re-check can leave `text-only at <tip>` | Low | B3 | `workflows/review-fix-loop.md:84` | High / Medium |
| 3 | Gate rules in prose count as text | Low | B1 | `skills/code-review/SKILL.md:178` | High / Medium |
| 4 | Script-read Markdown clause is ambiguous | Low | B1 | `skills/code-review/SKILL.md:181` | High / Medium |
| 5 | Full review may run fewer critics | Low | B1 | `skills/code-review/SKILL.md:164` | Medium |

## Overall Assessment

There are no Critical or High findings and no HALT pattern. The earlier fixes hold for text-only branches. All five findings can be fixed in place with a sentence each, and none needs a redesign. **Finding 1 matters most**, because it is the one place where this branch reduces review of ordinary code: a pass 2 fix changed a shared rule, and the short-circuit depends on that rule. Since no pass reads what follows, keep the fixes to those sentences. Beyond these, there are no findings within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a critique structured per the security-reviewer skill, returned in full, with a complete inventory of findings.
- **Answered:** yes. A change that should get the full review but does not: findings 3 and 4. Review lost elsewhere because of this branch: findings 1 and 5. A record that hides which review was made: finding 2. A loop that ends with something unread: nothing new beyond G4.
- **Out of scope:** a deliberately hostile author (S1); the replay's figures, beyond their bearing on findings 3 and 4; the full test suite.
- **Escalate:** to the orchestrator, finding 1 and the fact-check's first escalation are one defect and need one fix. If finding 3 or 4 is fixed by widening condition 2, the 19 of 21 and 46% figures no longer describe the rule. To the API-consistency critic, finding 2's missing `TIP:PATH`.
