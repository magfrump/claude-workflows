Commit: 64a7c304

# API Consistency Review: fix/review-loop-exit-texts (confirming pass)

**Scope:** `git diff main...HEAD` at 64a7c304, `docs/reviews/` left out except as evidence. The "public surface" is the instruction text that review loops and build loops follow.
**Date:** 2026-12-23
**Based on:** the merged k=3 fact-check summary in the shared block, and pass 1's rubric and API-consistency report.

**Result: nothing Breaking, Inconsistent or Minor. One Informational finding, which does not hold the branch.**

### Baseline Conventions

- **One owner per rule.** `workflows/review-fix-loop.md` says: "Each rule is stated in one place; the others link to it." Exits are stated only under "Exit conditions (iterations 1–3)".
- **Link form.** Markdown texts use `[exit conditions](<relative path>review-fix-loop.md#exit-conditions-iterations-13)`. Examples are pr-prep step 3e and its checklist, `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md`, `guides/pr-review-doc-inclusion.md` and `skills/code-review/SKILL.md`.
- **Path form in the loop prompt.** The prompt is plain text and names files by bare repo path, such as `skills/code-review/references/rubric.md`.
- **Cap gate.** pr-prep's checklist and two guides name it beside the exit conditions. The quick reference gives it its own line.
- **Notes shared by ladder rules.** These sit after the ladder as bold-led paragraphs, such as `**Qualifying author note.**`.
- **Tests.** Prose pins read the file with hard wraps collapsed. Prompt pins read the emitted prompt on `--start` and `--prompt`.

### Name-Pattern Audit

The diff adds no command, flag, marker, field or heading that others link to. It adds one paragraph label and settles one phrase.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Inside a review-fix loop.**` | paragraph label | `**Qualifying author note.**`, `**Worked examples:**` | `skills/code-review/references/chat-synthesis.md`, "Next-action derivation" | Consistent |
| "loop has ended (on one of the exit conditions)" | phrase | "The loop ended on one of the [exit conditions]", "Did the loop end on one of its [exit conditions]", "as soon as its loop has ended" | `workflows/pr-prep.md`, `guides/completion-signals.md`, `workflows/parallel-worktrees.md` step 4 | Consistent |

### Findings

#### 1. The batch workflow's merge line names the exit conditions but not the cap gate

**Severity:** Informational
**Location:** `workflows/parallel-worktrees.md:59`
**Move:** #3 consumer contract
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Changed line: `An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target without waiting for the others.`
- pr-prep checklist: `The loop ended on one of the [exit conditions](review-fix-loop.md#exit-conditions-iterations-13), or on the cap gate's written decision (`escalate`: only once the owner has answered)`

This is the same omission as rubric row A1, in a second file. The override-log row for A1 covers only `scripts/build-loop.sh`, so I report it once and do not re-argue A1. The practical risk is low for three reasons:
- Step 4 opens by saying each item "runs its own `pr-prep` — review-fix loop, iteration cap and all", so pr-prep's fuller checklist governs.
- The linked section itself sends a loop that meets no exit to the gate.
- A strict reading delays a merge and never permits an early one. The link also rules out reading "ended" as `abandon`.

**Recommendation:** No change on this branch. If the wording in the research doc's "For the dev cycle" item 3 is ever adopted, apply it to this line too.

### Checked, with nothing to find

- **Exit conditions against the ladder note.** The note keeps the required line ("The line is still printed as derived"), which matches SKILL.md's "do not skip the line". It hands only rules 4 and 5 to the loop.
  - An early `--loop-pass` pass that derives "merge" now meets "Only a confirming pass … can end the loop".
  - A last pass that derives "re-review" now meets exit 3 or the cap gate.
- **Verdicts outside a loop.** Rule predicates, the five values and the worked examples are unchanged. The note is limited to loops by its label.
- **pr-prep 3e and checklist, guides, code-review SKILL.md.** All agree with the new texts. The only cap-gate differences are A1 (settled) and finding 1.
- **The rest of `loop_prompt` and the marker rules.** The ready line fits the review line above it (the final confirming pass runs without `--loop-pass`). The marker subject `handoff: ready` is unchanged and still matches the parser. Only heredoc text changed.
- **Pass 1's findings from this critic.**
  - Placement of the rule 4 caveat: fixed.
  - Whether the line is still printed: fixed.
  - Missing link in the batch workflow: fixed.
  - Cap gate in the prompt, and the global instructions: settled in the override log, with no new evidence here.
- **Link targets.** Both new links use the same anchor as the existing ones, and their relative depth is right for each file.

### Test pins

The pins are at the right level.
- **Prompt pin:** it checks the emitted text on both commands and anchors the start of the marker line, so the old "is clean" wording cannot pass.
- **Ladder pin:** it reads only the paragraph directly under rule 5, so it holds placement as well as wording.
- **Batch pin:** it holds the sentence with its link.

None of them copies an exit condition. I ran `review-fix-discipline.bats` and `code-review-assurance-contract.bats` (32 of 32 pass) and the new test in `build-loop-dispatch.bats` (passes). I did not put the old wording back to see them fail. Pass 1's rubric records that as executed for the wording of that time.

### What Looks Good

- All three texts point to the owner section and restate none of it.
- Pass 1's fixes added no new disagreement.
- The research doc lists the known gaps with suggested wording: the global instructions, `Loop closed at` for exits 2 and 3, and the cap gate.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Batch merge line omits the cap gate, as A1 does | Informational | `workflows/parallel-worktrees.md:59` | Medium |

### Overall Assessment

The branch is consistent with the repo's conventions for these texts. It removes three contradictions with the exit rule and adds none. The one finding is a second instance of a deferred item and needs no edit here. From this critic's side, the pass raises no new Must Fix or Must Address finding.

## Goal-Alignment Note

- **Success criterion:** a critique structured per the api-consistency-reviewer skill, returned as the final message.
- **Answered:** agreement with the exit conditions, cap gate, pr-prep 3e and checklist, guides, code-review skill and references, the rest of `loop_prompt` and the marker rules. Also naming, link form, placement and test level.
- **Out of scope:** the merits of the exit conditions, the settled override-log rows, the full test gate, and re-running the pins against the old wording.
- **Escalate:** nothing needs the owner. The orchestrator may add `workflows/parallel-worktrees.md` step 4 item 2 to the research doc's "For the dev cycle" item 3, so both lines are fixed together if that item is taken up.
