Commit: 9e19b98e

# API Consistency Review — fix/refused-range-line-conflict (pass 3, confirming)

**Scope:** `git diff main...HEAD` at 9e19b98e: `check_answer`'s printed lines and contract table, `entry_at`'s return codes, the `--check-answer` usage text, the skill's step 7 sentence, and the callers in `scripts/` that branch on those lines
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary in shared7.md (three replicates at 9e19b98e)

Result: no Breaking or Inconsistent findings. Two are open, one Minor and one Informational. Both are documentation text, and in both the code refuses safely.

### Baseline Conventions

- **Output grammar:** one line per ID, exit 0. The line is `WORD ID`, `WORD ID from PATH:LINE` (open entries only) or `skip ID: REASON`. Callers match the first two whole and treat every `skip ID: ` as a refusal that quotes REASON.
- **Conflict skips (rows 18, 19):** `skip ID: its entry in W reads H but P:L ...`, naming both sources and both options.
- **Range-line skips (rows 23, 24):** `P:L, a range line, WHY, so it is not read for ID`. Commits are cut to 12 characters.
- **Predicates:** `ans_names`, `line_commit` and `isanswers` use exit status. A third outcome is stated in the header comment.
- **Contract:** each table row lists its condition, its printed text and the tests that pin it. The usage text and the skill summarise the table and point to it.

### Name-Pattern Audit

No new function, flag, mode, output word or environment variable. The new consumer-visible items are:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| row 26, `its entry in W reads H but P:L has HINT (a range line that WHY)` | skip text | row 18 `... but P:L, a bare ID: line, has HINT on its next line`; row 19 `... but SRC reads R1`; row 17 `(a range line that WHY)` | `scripts/lib/dev-cycle-read.sh` (`check_answer`) | Consistent: row 18's "has" for an option that is only a hint, and row 17's parenthetical |
| row 26, plain line: `has R (a range line last changed at commit K, where a questions file cannot be read, so it may be for ID)` | skip text | rows 19, 24 | same | Consistent: same frame, and it names the cause |
| row 24, second reason: `a questions file cannot be read at the commit that last changed that line (K)` | skip text | row 24's first reason | same | Consistent: same prefix and same remedy suffix |
| `entry_at` result 2 | return code | `entry_at` 0 and 1; `main_entry`'s `error` word | same | Consistent: documented in the header, and both call sites capture and test it |
| HINT on a range row | row field | HINT on a bare line's row | same (`ANSWERS_FILE_AWK`) | Consistent: same position, same reader (`option()`), and "can only refuse" still holds |

### Findings

#### F1. The usage text and the skill still leave out the plain range line that row 26 now refuses

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:96-99`; `skills/dev-cycle/SKILL.md:1036-1038`
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Row 26 covers two kinds of line. One is a refused range line. The other is a plain `Q-A..B: [N]` with another option, where `entry_at` returns 2 because a questions file at the commit that last changed the line cannot be read. Both summaries describe only the first ("refused for its text, order, width or date").

Evidence, executed in a throwaway repo. The entry records `[1]`, the range line is a plain `Q-1..4: [2]`, and `questions.md` had an unclosed fence at that commit that was repaired later:

- Base prints `keep Q-1`.
- HEAD prints `skip Q-1: its entry in docs/working/questions.md reads keep but docs/human-author/answers-10-13-26.txt:1 has drop (a range line last changed at commit 0377b6517baf, where a questions file cannot be read, so it may be for Q-1)`.

A dev cycle following the skill meets a skip its text does not describe. The skip explains itself and the skill already routes every skip to the record and the final message, so the cost is only a lookup.

This is the text half of pass 2's F2. Rubric row A9 cites that finding, but its fix changed the behaviour and not these two sentences.

**Recommendation:** Add one clause to each. Usage text: "..., or a plain one when a questions file at the commit that last changed it cannot be read". Skill: the same clause before "is a `skip`". If the skill sentence is edited for the fact-check's finding on how the owner clears the skip, do both in one edit.

#### F2. The board guide and the research doc's Callers table miss one way the board's post-write check now refuses

**Severity:** Informational
**Location:** `guides/cross-project-board.md:103`; `docs/working/research-2026-12-22-refused-range-line-conflict.md:87` (the `board.sh answer` row)
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High on the reader's output; Medium on the board's end-to-end result, which I read and did not run
**Legibility-target:** for-author

The guide says a prose line in an answers file does not stop `board.sh answer`, with one exception: a bare `Q-NNN:` line whose next line holds a different option. The research doc says the check after writing cannot meet the new skip, because "such a line had already refused" while the entry was open. That holds for a refused range line (row 23). It does not hold for a plain range line of unknown reach, because row 24 is skipped when the entry also has a file line of its own.

Evidence, executed on the reader. The answers file holds a plain `Q-1..2: [2]` whose commit has an unreadable questions file, plus `Q-1: looks fine to me`:

| State of Q-1 | Base | HEAD |
|---|---|---|
| Open | `unrecognized Q-1 from ...:2` (the board goes on) | the same |
| After recording `[1]` | `keep Q-1` | `skip Q-1: ...` (row 26) |

By reading `scripts/lib/board-answer.sh`, that second result fails the check on the new commit. The board then prints `NOT WRITTEN` with the skip quoted, and main does not move. That is the safe result, and it needs a rare combination.

**Recommendation:** Optional. In the guide, widen the exception to "or a range line gives a different option and it cannot be told whether it covers the entry". In the research doc, limit the claim to refused range lines. Neither needs to block landing.

### What Looks Good

- **No new output shape.** Row 26 is another `skip ID: ` line. Every caller I read (`approval`, `file_cleared`, `ges_baseline`, `board-collect.sh`, `board-answer.sh`, `rubric-check.sh`, `approval-reask-scan.sh`) matches on the prefix or a whole word, and none parses the reason.
- **Neighbouring rows did not move.** Rows 18, 19 and 23 printed byte-identical lines on base and HEAD in my probe.
- **`entry_at`'s third result breaks no caller.** Its only two call sites capture the status with `|| x=$?`. A caller that tested only for success would still read 2 as "not there".
- **Pass 2's F1 is fixed.** An unreadable questions file is now named as the cause for both open and answered entries, and row 24 no longer gives a false reason.
- **The contract table was kept whole.** Row 26, the qualifier count (five), Terms, the test legend (t23, t24) and the known limits were updated together.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Usage text and skill omit the plain range line of unknown reach | Minor | `scripts/dev-cycle.sh:96-99`; `skills/dev-cycle/SKILL.md:1036-1038` | High |
| F2 | Board guide and Callers table miss one post-write refusal | Informational | `guides/cross-project-board.md:103`; `docs/working/research-2026-12-22-refused-range-line-conflict.md:87` | High / Medium |

### Overall Assessment

The change is consistent with the reader's conventions and breaks no caller. It narrows results only by turning some recorded answers into a `skip`, a result every consumer already handles, and that is the brief's intent. Both findings are fixable in place with a clause each, and neither suggests the author missed the existing conventions. From the API-consistency side, nothing blocks landing.

### Endorsement claims

I rest conclusions on these without having executed them:

- The seven callers above handle the new skip as described. I read them and ran none. The fact-check reports `approval()` as executed.
- `board.sh answer` prints `NOT WRITTEN` in F2's case (read only).
- `entry_at`'s results for symlinks, gitlinks and duplicate headings, and no leak of `MAIN_SHA`: taken from the fact-check. I executed only the open-fence case.
- No base skip becomes an answer on HEAD, and the repo's 458 IDs read byte-identical: taken from the fact-check.
- The contract-table test and the new bats cases pass: I ran no bats test.

### Goal-Alignment Note

- **Success criterion:** an API-consistency review in the skill's format, returned whole, with `Commit: 9e19b98e` as its first line and every finding carrying severity, file:line, evidence and a fix.
- **Answered:** yes. Two findings, none Breaking or Inconsistent.
- **Out of scope:** the 2026-12-22 override-log rows for this branch and the three fact-check text findings, not raised again; new range shapes and prose lines, excluded by the brief.
- **Escalate:** nothing needs the owner. The loop should decide whether F1 joins the fact-check's skill-sentence fix or is recorded as accepted. No probe is left running, and the checkout was not written to.
