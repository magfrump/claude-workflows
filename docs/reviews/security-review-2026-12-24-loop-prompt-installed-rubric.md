Commit: a6be1214

# Security Review — fix/loop-prompt-installed-rubric (final confirming pass)

**Scope:** `git diff 4e7d61e5..a6be1214`, whole branch, in /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric
**Date:** 2026-12-24
**Based on:** the fact-check results in shared3.md (three replicates at a6be1214: 0 Incorrect, 0 Stale)

## Trust Boundary Map

```
B1: [branch worktree copy of rubric.md]     → [loop prompt: installed file, or a "Skill file:" line] → [severity and closing words the loop applies] (moved)
B2: [branch worktree copy of lite-review.py] → [workflow rule: installed run is the check]            → [drift check on the loop's own fixes] (moved)
B3: [fix-commit diff + model reply]          → [lite-review.py parser and exit status]                → [loop triage, or a "not done" line and the full pass]
B4: [branch's workflows/*.md]                → [router text: "this repo's own file"]                  → [exit conditions the loop follows] (unchanged; rubric row A4)
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: installed `~/.claude/skills`, `~/.claude/scripts` (links to `/opt/claude-workflows`) | deploy-time | Trusted for review rules and exec: the target files are root-owned and read-only (`-r--r--r-- root` on `rubric.md`, `-r-xr-xr-x root` on `lite-review.py`) |
| S2: worktree files, including `scripts/`, `skills/`, `workflows/` | runtime-mutable by the loop | UNTRUSTED as a source of review logic (H1). Trusted as the thing reviewed |
| S3: `--range` value and the diff text | request-time | UNTRUSTED as instructions. Reaches git as one argv element, and `claude` on stdin with no tools |
| S4: the model's reply | request-time | UNTRUSTED as instructions. Usable as candidate findings |
| S5: the new prompt sentences | code-constant | Trusted. The added text holds no `$`, backtick or other expansion in the unquoted heredoc |

The branch narrows B1 and B2: review logic that came from S2 now comes from S1. When S1 is missing, both routes require a written line. No boundary is widened. The brief puts B4 out of scope.

## Findings

No findings.

Commit 3ff3624f, the change since pass 2, opens no new gap in B3. Its new cases (empty diff, one line per unchecked range, a reply printed after `PARSE FAILURE`) match what the script does.

## Coverage notes

These are not findings. They have no severity above Informational and need no author action.

**N1. The reasoning for amber A4 holds.**
- **Severity:** Informational
- **Location:** `skills/pr-prep/SKILL.md`, "Hand off to the workflow"; `scripts/build-loop.sh:2479`
- **Boundary:** B4
- **Move:** 5
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis
- **Evidence:**
  - Router: "`~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside"
  - Prompt, `scripts/build-loop.sh:2479`: "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change."
- The gap is older than this branch, and criterion 5 leaves it alone. The new prompt sentence also shrinks it: the rubric's closing words now come from S1 even when the loop reads the branch's workflow. What is left is the exit conditions and the review steps, as A4 says.

**N2. The missing-skill case does not depend on a text the loop cannot find.**
- **Severity:** Informational
- **Location:** `scripts/build-loop.sh:2479`
- **Boundary:** B1
- **Move:** 3
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis
- **Evidence:** "If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric; never use another copy without that line."
- The named rule lives in the skill that would be missing. The last clause states the essential requirement on its own, so a silent fallback still breaks the prompt. This agrees with rubric row C6.

## Bypass enumeration (move 11)

| Guard | Candidate | Outcome |
|---|---|---|
| Drift-check fall-through (B3) | Empty range | Executed on the installed script: prints `lite-review: empty diff, nothing to review`, exit 0. The new text covers it by name |
| | Bad range | Executed: `git diff` fails, exit 1. Covered by "exits non-zero" |
| | Diff over the size cap | Traced: `sys.exit(...)` with a message, so non-zero. Covered |
| | Timeout, or no `claude` binary | Traced: neither exception is caught, so non-zero. Covered |
| | Reply that does not parse | Traced: `return 2` after printing the reply. Covered by the new last sentence |
| | Refusal that contains the word "FINDINGS" | Known gap: exit 0 and `FINDINGS: NONE`. Rubric row C13, older than this branch |
| Prompt test's path pattern (B1) | `./skills/x/`, `$DIR/skills/x/` | Refused, per rubric row A2 and the fact-check |
| | `skills/NAME` with no slash after it, `skills//NAME` | Not seen. The test's comment says so |
| | Skill names with capitals or underscores | Not seen. None exist, per the fact-check |

The last two rows are known limits of a regression test, not of the runtime rule. I make no endorsement of that pattern.

## Endorsement Claims

- **Claim:** the installed drift script exits 0 on an empty range and non-zero on an unresolvable one, and the new workflow text names both outcomes.
  **Location:** `workflows/review-fix-loop.md:177-184`
  **Evidence:** executed
  **Verified:** ran `~/.claude/scripts/lite-review.py` with `HEAD..HEAD` (exit 0) and `nosuch..HEAD` (exit 1). The text reads "it exits non-zero or reports an empty diff" (split over two lines in the file).
  **Not verified:** a live `claude` call that times out.
- **Claim:** the new prompt and drift-check tests pass at a6be1214.
  **Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** all of `review-fix-discipline.bats` passes (exit 0). The one new case in `build-loop-dispatch.bats` passes.
  **Not verified:** the other cases in `build-loop-dispatch.bats`, and `subagent-context-delivery.bats`.
- **Claim:** in `workflows/`, `skills/`, `guides/` and `global-instructions/`, the one remaining instruction to run the checkout's `lite-review.py` is the test route.
  **Location:** `workflows/review-fix-loop.md:178-180`
  **Evidence:** executed
  **Verified:** a grep for lines naming the script without `~/.claude/scripts` left that line and `guides/cc-isolated-usage.md:237`, which describes how the script calls `claude`.
  **Not verified:** `docs/` texts a loop may read, such as older briefs.

The fact-check results already cover the claims that could support a Confirmed Good row, so nothing is marked `route: code-fact-check`.

## Primitive sweep

Primitive: process exec of the drift script, and the processes it starts

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/pr-prep.md`, step 3c command | S1, S3 | installed path | cleared: root-owned copy |
| `workflows/review-fix-loop.md`, "Decision 031" command | S1, S3 | installed path | cleared: same |
| `workflows/review-fix-loop.md:178-180`, checkout's script | S2 | text: "it never replaces the installed run" | cleared: a recorded test of the branch's own code, with no authority over the check |
| `scripts/lite-review.py`, `sh(["git", "diff", args.rev_range], ...)` (unchanged) | S3 | argv list, no shell | cleared for injection. The git attributes point is rubric row C4 |
| `scripts/lite-review.py`, `claude -p` call (unchanged) | S3 on stdin | `--tools ""`, `--strict-mcp-config`, empty cwd | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| — | No findings | — | — | — | — |

## Overall Assessment

The change moves two pieces of review logic from a copy the branch can edit to the root-owned installed copy, which is what H1 asks for. Its failure path follows H2: a drift check that did not run leaves a line, and the full pass runs anyway. There are no findings within the code paths read, and each endorsement is executed with its unread hop named. From the security side, nothing blocks handing the branch back. The most important follow-up is the one already recorded as A4: exit conditions still come from the branch's own workflow files, and that needs its own brief.

## Goal-Alignment Note

- **Success criterion:** a critique in the security-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. There are no findings. The two coverage notes quote their evidence; the router quote in N1 is located by section heading, not line number.
- **Out of scope:** hostile-author scenarios (S1), the router skills (criterion 5), and the known rows A9, C4, C6 and C13. I did not re-verify the research doc's counts or the review records of passes 1 and 2.
- **Escalate:** nothing new. A4, C4 and C13 go to the cycle as already recorded.
