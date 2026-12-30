Commit: b3000950

# API Consistency Review: fix/text-only-review-edge-cases

**Scope:** `git diff main...HEAD` (one commit, b3000950). The "API" is the contract between instruction files.
**Date:** 2026-12-29
**Based on:** the Stage 1 fact-check summary in the shared context (k=1, at b3000950)

### Baseline Conventions

- **One owner per rule, pointers elsewhere.** The skill owns what counts as text-only and what each pass runs. `workflows/review-fix-loop.md` ("Text-only branches") owns the pass count and loop end. `workflows/pr-prep.md`, `guides/pr-prep-quick-ref.md` and the `scripts/build-loop.sh` prompt only point there.
- **Loop state lives in the rubric.** Step 1 of the skill owns `Loop closed at`. `rubric.md` owns the grammar and lifetime of `Fact-check runs:` ("The line counts one loop, as the marker lines mark one").
- **Exceptions to critic gating** are absolute sentences next to the gate, such as mechanic 7's "whatever Stage 1.5 would decide".
- **Tests** pin a short verbatim phrase per rule, taken from the extracted section.

### Name-Pattern Audit

The diff adds no command, flag, field, record line or heading. It reuses these existing terms:

| Term in new text | Category | Closest existing use | Precedent path | Verdict |
|---|---|---|---|---|
| "Raw output" | term | "Raw output must be captured to a file" | `skills/code-fact-check/SKILL.md:236` | Consistent |
| "condition 2" | term | numbered list items 1 and 2; "both conditions of the text-only scope" | `skills/code-review/SKILL.md` (Text-only scope), `workflows/review-fix-loop.md:84` | Consistent; the link leads to the numbered list |
| "Consider item" | term | "a Consider item never holds the loop" | `workflows/review-fix-loop.md:65` | Consistent |
| "clean pass" | term | "One such pass is enough" (Clean convergence); "when it is clean, it adds" | `workflows/review-fix-loop.md:67`, `skills/code-review/SKILL.md:149` | Consistent |
| "send-back", "the exemption above" | term | "the send-back exemption below" | `workflows/review-fix-loop.md:30-32` | Consistent |
| "remove the `Loop closed at` line" | record action | "remove any `Loop closed at` line this pass wrote" | `workflows/review-fix-loop.md:84` | Consistent, same verb and object |

### Findings

#### 1. The test for the saved-output rule does not pin the part that delivers it to agents

**Severity:** Minor
**Location:** `test/skills/code-review-factcheck-replication.bats:329`; the rule is at `skills/code-review/SKILL.md:200-202`
**Move:** 3 (consumer contract, test drift)
**Confidence:** High on the gap, Medium that it matters
**Legibility-target:** for-author

**Evidence:**
- Test: `'Raw output that an agent saves for the branch to commit goes in a `.md` file, in a code block' \`
- Rule: "whatever file type its own skill names: a `.log` or `.txt` file makes the scope `full`. Say so in / each agent's brief."

The agent that saves the output reads its own skill, not this section. The brief is therefore the only way the rule reaches it. The research doc gives that as its reason for placing the rule here. An edit that dropped "Say so in each agent's brief" would leave the test green and the rule without effect. No other test pins the phrase.

**Recommendation:** Add `'Say so in each agent'"'"'s brief'` to the same list. The section text is already flattened, so the line break does not matter. The other new phrases need no more pinning.

#### 2. Stage 1.5 now names one of the two cases that keep both critics

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:871-872`; the other case is in the Stage 2 item of "Text-only scope", same file
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Stage 1.5: "**Skip neither the security nor the API-consistency critic** on a change that passes the command of / the [text-only scope](#text-only-scope) but gets the full review because of its condition 2."
- Text-only scope: "Stage 2 runs the security and API-consistency critics, both always: Stage 1.5 skips neither."

The two sentences cover different cases and do not conflict. The second reaches its reader, because an orchestrator on a text-only scope works from that list. But someone reading only Stage 1.5 sees the near-miss case and not the text-only case itself. The skip table's "Skip ONLY when" rows and "How to apply" also do not repeat the exception; the fact-check noted the table. The bold sentence comes before both and is absolute, so I do not expect a wrong skip.

**Recommendation:** Optional, and no fix is needed to merge. If the sentence is touched again, "on a text-only scope, or on a change that passes its command but gets the full review because of condition 2" covers both cases in one place.

### What Looks Good

**The three sentences against the other places that state or use the rule:**

| Place | Agrees? |
|---|---|
| `workflows/pr-prep.md` 3a, 3d, 3e | Yes. It points to the workflow and says nothing about the marker line, saved output or the condition 2 case |
| `guides/pr-prep-quick-ref.md:23,53` | Yes. Pointers only |
| `skills/code-review/references/rubric.md:33-44` | Yes. "A text-only branch's two passes read `Fact-check runs: 1, 1`" is now also true after a late Consider fix. A send-back still starts the line afresh |
| `rubric.md:629` (executable-defect channel) | Yes. It names the folder and no file type |
| `skills/code-fact-check/SKILL.md:236-239` | Yes. "captured to a file (e.g., under `docs/reviews/execution-logs/`)" allows `.md`, and a code block can still be opened as it requires |
| `skills/dependency-upgrade/SKILL.md:60` | It names a `.txt` file. "whatever file type its own skill names" settles that case |
| `scripts/build-loop.sh:2485` | Yes. "Each pass adds its count" is what the new workflow sentence protects |
| `skills/dev-cycle/SKILL.md:1035-1045` | Yes. It quotes the count and reads `text-only at`; the diff changes neither format |
| Decision log row 100 | Yes. It does not mention the condition 2 case, so moving the sentence leaves nothing stale |

- **No rule is stated twice in different words.** The old parenthesis on condition 2 is gone from the scope section, and no copy of it remains in the skills, workflows, guides or decision records.
- **Skill and workflow fit together on the marker line.** The skill says a pass that finds `Loop closed at` starts a new loop. The workflow removes the line when the loop has not in fact ended. The send-back block needs the line, and the new text keeps it there.
- **Placement is right.**
  - The saved-output rule is where the orchestrator builds briefs.
  - The marker rule directly follows the case that triggers it.
  - The critic rule is in the stage that picks critics.
- **"Because of its condition 2"** also covers a doubt about that condition, which the old "fails only condition 2" left open.
- **Tests.** The two fixture rows pin the behaviour the saved-output rule rests on. The Stage 1.5 assertion quotes the full sentence, which is stricter than its neighbours, but every clause carries meaning, so I do not count it as over-pinning. I ran the file: 21 of 21 pass.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Say so in each agent's brief" is not pinned | Minor | `test/skills/code-review-factcheck-replication.bats:329` | High / Medium |
| 2 | Stage 1.5 names one of the two cases that keep both critics | Informational | `skills/code-review/SKILL.md:871-872` | Medium |

### Overall Assessment

The change is consistent with the contracts around it. It breaks no consumer, changes no record format, and uses the established terms. Each of the three rules has one owner and stands where its reader acts. Finding 1 is a one-line test addition; finding 2 is optional. Neither holds the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report structured per the api-consistency-reviewer skill, returned complete as your final message (do NOT write a report file; the orchestrator saves it).
- Answered: yes, complete report with two findings, neither blocking
- Out of scope: the scope command, the choice of critics and number of passes, `scripts/build-loop.sh` and the dev-cycle skill (read for agreement only); security review; the fact-check's own items (commit message size count, `.png` screenshots, a Consider fix after a clean second pass), which are not repeated as findings
- Escalate: nothing
