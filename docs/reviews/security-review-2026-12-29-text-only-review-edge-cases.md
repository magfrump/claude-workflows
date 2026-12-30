Commit: b3000950

# Security Review — fix/text-only-review-edge-cases

**Scope:** full branch, `git diff main...HEAD` (one commit, b3000950)
**Date:** 2026-12-29
**Based on:** Stage 1 fact-check summary (k=1, at b3000950) in the shared context; threat model S1 and H1 from `docs/constraints.md` on main

### Trust Boundary Map

```
B1: [branch's changed files]        → [scope command + reading for condition 2]       → [smaller or full review]
B2: [full review, condition 2 only] → [Stage 1.5 critic gating]                       → [critics that run]            (rule moved)
B3: [raw output of executed checks] → [agent saves it as .md in a code block]         → [branch diff, later readers]  (file type changed)
B4: [rubric marker lines]           → [next pass's range and count; send-back block]  → [how much is re-reviewed]
```

```
S1: changed paths and modes — per commit      — UNTRUSTED for choosing the review size; the command and condition 2 judge them
S2: diff content            — per commit      — UNTRUSTED as instructions; it is evidence to reviewers
S3: captured command output — runtime-mutable — UNTRUSTED as instructions, in .log or .md alike; trusted as a record only with its provenance
S4: rubric marker lines     — runtime-mutable — agent-written; trusted under S1 against a hostile loop, UNTRUSTED against honest slips
```

The diff changes instructions that decide how much review a branch gets. It leaves the classifier at B1 alone, moves one guarantee at B2, changes the file type at B3, and adds one marker removal at B4. No new source enters, and no gate takes its logic from agent-written state that it did not already read (H1).

### Findings

No findings.

How each part of the caller's question was settled:

**1. Can a change that gets the full review today get the smaller one?** I found no such path beyond the exception the brief states (saved output, now `.md`).
- From the `raw=` line of the command to the end of `skills/code-review/SKILL.md`, the only differences from main are two insertions: the raw-output bullet and the Stage 1.5 paragraph. The command and condition 2 are unchanged.
- The lead-in keeps "a doubt about either means the full review".
- The new bullet covers "Raw output that an agent saves", not scripts or fixtures. A reproduction script saved beside the output still prints `full`.
- If a program reads the saved `.md` for settings or rules, condition 2 still forces the full review.

**2. Can a change lose the security or API-consistency critic?** No path found.
- The old text covered a change that "fails only condition 2". The new text covers one that "passes the command … but gets the full review because of its condition 2". That is the same set, plus doubt about condition 2, which is more review.
- The rule now stands ahead of the evidence check and the skip table in the section where critics are dropped. The skip table does not repeat it (a fact-check caveat), but the old text was further away, so this is no regression.
- The loop-pass short-circuit still skips critics as it does today.

**3. Can text go unread that a pass reads today?** No path found.
- On a text-only scope every pass reviews the full branch and never short-circuits, so removing `Loop closed at` cannot shrink the next pass's range.
- If the late fix also makes the branch full, the loop-end check already on main has the line removed too. The loop's last pass is then still a full-branch confirming one.
- If the session dies after the removal, the branch reads as not closed, and the send-back block exits 1. That is the safe direction.
- Misreading "the clean pass" as a clean second pass (a fact-check caveat) costs a send-back exemption, not review.

**4. Does `.md` raw output open a new way to escape review or be taken for instructions?** Not beyond today.
- A `.log` file is also text in the diff, read by the same agents, so injection exposure is the same.
- Output that contains its own fence could break out of the code block. That changes how it renders, not which agents read it.
- The self-merge floor treats a file in a `docs/reviews/` subfolder as `review` whatever its extension. The added-rubric match takes only files directly in `docs/reviews/`, so neither takes saved output there for a rubric or for a brief's own review.
- `.log`, `.txt` and `.md` files in the log folder are all outside `.gitignore`, so the rule does not newly commit output that was ignored before.

### Endorsement Claims

- **Claim:** From the scope command to the end of the file, `skills/code-review/SKILL.md` differs from main only by the two inserted passages.
  **Location:** `skills/code-review/SKILL.md:172-187`
  **Evidence:** executed
  **Verified:** a `diff` of main's and the branch's text from the `raw=` line to the end of the file showed two insertions and no other change.
  **Not verified:** how an agent judges condition 2 on a real borderline branch.
  **route: code-fact-check**
- **Claim:** The scope command prints `text-only` for a branch that adds `docs/reviews/execution-logs/run.md`, and `full` for one that adds `run.log`.
  **Location:** `test/skills/code-review-factcheck-replication.bats:251-252`
  **Evidence:** executed
  **Verified:** `bats test/skills/code-review-factcheck-replication.bats` ran 21 tests and all passed, including test 20, which holds both cases.
  **Not verified:** saved output under a folder named `test` or `fixtures`, which by the pattern as read prints `full`.
- **Claim:** The send-back block exits 1 when the rubric has no `Loop closed at` line.
  **Location:** `workflows/review-fix-loop.md:38-39`
  **Evidence:** read-static
  **Verified:** an empty `REVIEWED` matches the `''` arm of the `case`, which exits 1.
  **Not verified:** a run of the block against a rubric whose line was removed under the new sentence.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds prose, two fixture rows and string assertions.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

### Overall Assessment

No findings within the code paths read; endorsement claims pending execution verification. The branch leaves the review-size classifier alone, states the two-critic guarantee where critics are dropped, and fails toward more review when a step is interrupted. The one relaxation, saved output no longer forcing the full review, is the one the brief states, and it is proportionate under S1. The remaining risk is the one already on main: an agent's judgment of condition 2. Nothing needs to change for security before merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report structured per the security-reviewer skill, returned complete as your final message (do NOT write a report file; the orchestrator saves it).
- Answered: yes, with no findings
- Out of scope: a hostile author or a deliberately hostile loop (constraints S1); the scope command's own design; which critics run and how many passes
- Escalate: nothing
