Commit: c8e396a6

# API Consistency Review — fix/review-loop-exit-texts (confirming pass)

**Scope:** `git diff main...HEAD` at c8e396a6; the instruction texts that review loops and build loops follow. `docs/reviews/` was used as evidence only.
**Date:** 2026-12-23
**Based on:** the merged k=3 fact-check summary in the shared review block

### Baseline Conventions

- **One owner per rule.** `workflows/review-fix-loop.md` says "Each rule is stated in one place; the others link to it." It owns the exit conditions and the cap gate.
- **Link form in Markdown.** `[exit conditions](<relative path>review-fix-loop.md#exit-conditions-iterations-13)`. Used in `workflows/pr-prep.md` (step 3e and checklist), `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md`, `guides/pr-review-doc-inclusion.md` and `skills/code-review/SKILL.md`.
- **Reference form in the loop prompt.** Plain text with bare repo paths and no Markdown links, e.g. `skills/code-review/references/rubric.md` on the review-pass line.
- **Cap gate.** It is reached only when no exit condition holds after iteration 3. The exit-conditions section itself ends by sending the reader there: "If none of these conditions holds at the end of iteration 3, you have hit the cap."
- **Test pins.** Whitespace-collapsed literal pins on Markdown texts go in `test/skills/review-fix-discipline.bats`. Pins on emitted prompt text go in `test/scripts/build-loop-dispatch.bats`, over both `--start` and `--prompt`.

### Name-Pattern Audit

The diff adds no new command, flag, marker, status word or heading. Its one new label is a bold lead-in.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Inside a review-fix loop.**` | bold paragraph lead-in | `**Qualifying author note.**`, `**Worked examples:**` | `skills/code-review/references/chat-synthesis.md`, Next-action derivation | Consistent |
| "has ended" / "exit conditions" | term for a loop's end | "The loop ended on one of the [exit conditions]" | `workflows/pr-prep.md` checklist; `guides/completion-signals.md` | Consistent |

### Findings

No findings.

Two omissions I looked at are already settled in the override log. I found no new evidence on either, so I do not re-raise them:
- **Rubric A1:** the ready line in `loop_prompt` does not name the cap gate's written decision.
- **Rubric C7:** `workflows/parallel-worktrees.md` step 4 item 2 leaves out the same thing.

### What Looks Good

- **`skills/code-review/references/chat-synthesis.md`, the paragraph under rule 5.**
  - It does not conflict with "The line is required even when the rubric is clean" or with the mechanical derivation, because it says "The line is still printed as derived".
  - It hands over only rules 4 and 5. Rule 2 keeps its own statement about later loop passes, and rules 1 and 3 are unaffected.
  - Verdicts outside a loop and the worked examples are unchanged.
  - It needs no separate mention of the cap gate, since the linked section leads there.
  - The `../../../workflows/` depth matches the existing link in `skills/code-review/references/rubric.md`.
- **`scripts/build-loop.sh`, the ready line.**
  - It names the workflow by bare repo path, as the prompt already does for the rubric file, and restates no condition.
  - The marker subject `handoff: ready` and the other two marker forms are unchanged. The marker reader's exact-subject match (`"handoff: ready") echo ready`) is therefore unaffected.
  - The only script change is this line of heredoc text.
- **`workflows/parallel-worktrees.md`, step 4 item 2.** The new wording agrees with its own lead-in, "merges as soon as its loop has ended". The same-directory link has the form `pr-prep.md` uses.
- **Tests are at the right level.**
  - The prompt pin reads the emitted prompt on both entry points, not the script source.
  - The ladder pin is tied to the paragraph directly under rule 5, so moving the note elsewhere fails it.
  - I ran both suites at HEAD through `scripts/run-tests.sh`: 27 ok (11 + 16), 0 not ok, exit 0. I did not re-run the check that each pin fails on its old wording; the rubric records that as executed in pass 2.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

### Overall Assessment

The three changed texts agree with the exit conditions, the cap gate, pr-prep step 3e and its checklist, the guides, the code-review skill and the marker rules. They use the established term and link form, and they point to the rule without restating it. A build loop or orchestrator that followed the old text still emits and reads the same marker, so nothing breaks for consumers. Nothing on this surface holds the branch.

## Goal-Alignment Note

- **Success criterion:** a critique structured per the api-consistency-reviewer skill, returned as the final message.
- **Answered:** yes. The changed texts were checked against every named contract text for naming, link form, placement and test level, with no findings.
- **Out of scope:**
  - The global instructions' three old-rule phrases (rubric C4, deferred).
  - The `Loop closed at` line's meaning on exits 2 and 3 (research doc, "For the dev cycle" item 2).
  - The accuracy of the research doc's prose, which the fact-check covers.
- **Escalate:** nothing.
