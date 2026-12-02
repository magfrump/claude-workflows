# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries)
**Commit:** 1f0a4929
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff c17bcbb8..1f0a4929 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (commit e8e1f655, the pass-2 fixes, plus its message)
**Checked:** 2026-12-01
**Total claims checked:** 15
**Summary:** 13 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Saved by the orchestrator from the agent's final message. The two claims needing attention are kept in full; the Verified claims are listed with their evidence pointers.

## Claim 3: "another option rewrites it as agent work applying that option, citing the answer's PATH:LINE instead of the ID so the digest no longer counts it held, for step 3 or step 8"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:54`; `skills/dev-cycle/SKILL.md:983-985`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the digest's hold test (`scripts/dev-cycle.sh:567-572`, `answered` from the live file's Status only, `:505-511`). It does not establish what step 6 does with the item when the answer was recorded in the questions file, or which filed date the rewritten item carries.
**Legibility-target:** for-author

Dropping the ID stops the hold only for an answers-file answer. An answer in the entry (Status ANSWERED) frees the item at once. Step 6 runs before step 7, and its "finished (... its hold was answered and nothing follows) → Done" can close the item before step 7 applies a different option. The rewritten item's filed date is unstated.

**Evidence:** `scripts/dev-cycle.sh:498-578`; `skills/dev-cycle/SKILL.md:265-266, 620-627, 784-793, 1011`

## Claim 10b: "the loop's pick moves the item to Done; another option rewrites it ..." (acted on from "answers, only through `--check-answer`")

**Location:** `skills/dev-cycle/SKILL.md:962`, `:983-985`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--check-answer` prints. It does not establish that the outcome can be acted on from that output alone.
**Legibility-target:** for-author

The output maps [1]/[2]/[3] to keep/drop/done and everything else to `unrecognized`. Which number is the loop's pick is in the entry, not in the output. `from PATH:LINE` is printed only for an answers-file answer to an open entry (`scripts/lib/dev-cycle-read.sh:1376`). An answer in the entry prints a bare `keep Q-385` (probe, 2026-12-02T00:28:23Z, exit 0).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1324-1376`, `skills/dev-cycle/SKILL.md:909-917, 962-985`

## Verified claims

- Claim 1, research `:27`: the `questions.sh index` summary wording (`scripts/questions.sh:246-248`).
- Claim 2: `check_answer` accepts any `Q-<digits>` ID and reads both questions files and the answers files (executed).
- Claim 4: step 6 has no outcome for a different pick; the digest never reads answers files.
- Claims 5, 6 and 8: the Rules' source clause, default placement, friction-Idea rule and `<!--` unit agree across the Rules, step 7 and the research doc.
- Claim 7: size 1250 → 1284, numstat `55 21`, bullet 22 lines (executed).
- Claims 9 and 10a: the item's grammar matches agent work, and `--check-answer` takes the IDs (executed).
- Claim 11: the merge-entry order is consistent with the Rules; the marker body's place relative to the TIP and `--check` lines is unstated.
- Claim 12: a Now item naming an open Q-NNN is held (`scripts/dev-cycle.sh:536-578`).
- Claim 13: the bats case passes (executed, exit 0).
- Claim 14: the e8e1f655 commit message matches the diff.

## Claims Requiring Attention

### Mostly Accurate
- Claim 3: step 6 can close an `apply Q-NNN` item answered in the entry before step 7 reads it, and the rewritten item's date is unstated.
- Claim 10b: the pick outcome needs the pick's number and a line for an in-entry answer, which `--check-answer` does not print.

## Escalations

- `skills/dev-cycle/SKILL.md:983-985`, Claim 3, addressee: orchestrator: step-6-first ordering.
- `skills/dev-cycle/SKILL.md:962, 983-985`, Claim 10b, addressee: orchestrator: the outcome needs text the reader does not give.

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report in the code-fact-check skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: commits before c17bcbb8 and the review files in 1f0a4929.
- Escalate: Claims 3 and 10b.
