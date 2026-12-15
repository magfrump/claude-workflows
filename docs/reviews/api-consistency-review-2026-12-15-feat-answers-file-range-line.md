Commit: c2a2d07c

# API Consistency Review: feat/answers-file-range-line (confirming pass)

**Scope:** `git diff main...HEAD` at c2a2d07c. The surface is the one-line text contract of `scripts/dev-cycle.sh --check-answer`: the table above `check_answer`, the `--check-answer` header (printed by `--help`), and SKILL step 7.
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary in shared-p2-s2.md (k=3, at c2a2d07c)

I read the whole of `check_answer` (`scripts/lib/dev-cycle-read.sh:1499-1594`), its comment table (:1353-1467), and `ANSWERS_FILE_AWK`, `answers_index`, `answer_word`, `ans_names` and `entry_at`. I also read each consumer's parse of the output: `build-loop.sh` `approval()` :1990-2010 and `file_cleared` :3047-3063, `board-collect.sh` :205-221, `board-answer.sh` :233-245 and :281-283, `rubric-check.sh` :323-336, and `approval-reask-scan.sh` :297-302.

## Baseline conventions

- **Output shape.** Each result is one line: `open ID`, `OPTION ID`, `OPTION ID from PATH:LINE`, or `skip ID: REASON`.
- **How consumers parse it.** They match on the prefix only (`"skip $1: "*`, `keep\ *`, `"open $id"`). Only `answer_word` reads the ` from PATH:LINE` suffix (`${1%% from *}`), and only on keep, drop, done and unrecognized lines.
- **Skip reasons.** The skip text is prose that consumers carry through unread:
  - `approval()` puts it into MERGE_WHY.
  - The board wraps it as `UNREADABLE ID (check_answer: REASON)`.
  - The re-ask scan wraps it as `cannot-tell: ... (REASON)`.
- **Contract table.** Each row of the table is the contract, and its last column names the tests that pin it.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| RESULT `order`, `wide`, `noted` (ANSWERS_FILE_AWK, internal to ANS_ROWS) | row field value | `keep`, `drop`, `done`, `unrecognized` | `scripts/lib/dev-cycle-read.sh:1234-1239` | Consistent. These are internal: `check_answer` maps all three to a skip (open entry) or to `unrecognized` (answered entry), so none reaches a consumer. |
| ID field `LO..HI`, `~` | row field value | `Q-NNN` | `dev-cycle-read.sh:1300-1305` | Consistent. Internal only. `rg ANS_ROWS` finds no reader outside the lib (research doc; not re-run). |
| COMMIT field in ANS_ROWS | row field | DATE, CHANGED | `dev-cycle-read.sh:1300` | Consistent. It is added before HINT, which stays last. |
| `ans_names`, `entry_at` | lib function | `answer_word`, `entry_why`, `main_entry`, `main_file` | `scripts/lib/dev-cycle-read.sh` | Consistent with the lib's lowercase `noun_noun` helpers. |
| Labels `t21`, `t22` | legend label | `t1`-`t19` | `dev-cycle-read.sh:1413-1433` | Consistent. See the label coverage note. |

## Findings

#### 1. Row 20 gives false causes when a note is added under a range after the cycle closed its entries

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1571`, :1589-1590
**Move:** 3 (consumer contract) and 4 (error consistency)
**Confidence:** High
**Executed:** yes. Probe repo under p2-api/; probe script `p2-api/probe1.sh`.
**Legibility-target:** for-author

**Evidence (verbatim):**
- :1571: `elif [[ -n "$why" ]]; then res=unrecognized; rw=" (a range line that $why)"; fi`
- :1590: `echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file on the default branch reads that option for $a now (deleted, changed, or the file gone)"; return`

**Steps and output:**
1. Q-1 and Q-2 are ANSWERED, each with the closing line `Q-N: [1] (from docs/human-author/answers-a.txt:1)`. The file holds `Q-1..2: [1]`. Output: `keep Q-1`, `keep Q-2`.
2. The owner then adds `thanks, merged both` under the range and commits. Output for each entry:

`skip Q-1: its entry in docs/working/questions.md records "Q-1: [1] (from docs/human-author/answers-a.txt:1)", but no line of that answers file on the default branch reads that option for Q-1 now (deleted, changed, or the file gone)`

**What goes wrong:**
- Line 1 was not deleted or changed, and the file is still there. None of the three causes the text lists is true.
- The real cause is the `noted` refusal, which this branch adds. Its reason sits in `rw` but is printed only by row 17.
- A5's fix (row 17 names a refused range's reason) does not reach row 20, which is the row this case lands on when there is no second file line.

**Consumer impact:**
- `board-collect.sh:219` lists each closed but not yet archived entry in the span as `UNREADABLE Q-N (check_answer: …)`.
- `rubric-check.sh` keeps qref rows that cite these entries open.
- `approval-reask-scan.sh` reports `cannot-tell`.

All of these fail closed, so nothing is wrongly approved. But the owner is told to look for a deletion that never happened. A thank-you or "merged" note under an answer line after the fact is a likely honest edit: the research doc counts 70 of 169 answer lines with text directly under them.

The table is consistent with this behaviour. Row 20 requires "R option N", and the terms paragraph makes a refused range R unrecognized for an answered entry. So the defect is only in the printed text.

**Recommendation:** When the line row 20 cites is a refused range, name its reason. For example, keep the `rw` of a row whose `$p` matches the path in `rec`, and print it in place of, or after, "(deleted, changed, or the file gone)". At minimum, add "or a range line there that is no longer read whole" to that parenthesis. Pin it with a t21 or t22 case.

## Coverage notes (one line each)

- **Texts changed since pass 1, and their consumers:**
  - No consumer matches past the `skip ID: ` prefix. `answer_word` touches only the keep, drop, done and unrecognized lines.
  - Row 17's ` (a range line that WHY)` is printed only inside a skip, so `approval()`, `file_cleared`, `board-answer.sh` and the rubric do not compare it. `board-collect.sh` wraps it in a second pair of parentheses, which earlier skip texts already did (row 2).
  - No new text can carry a newline: P is pathform-checked, K is hex, and WHY is a constant.
  - Outside the tests, the lib and the pass-1 review records, no doc or guide quotes the old or new texts. Searched with `rg` for "has no line of its own", "a range line", "an exception would be" and "answers it)". Reasoned.
- **Row 24's remedy (fact-check claim 11):** the planned text-only fix is the right one. By reading, K moves on any commit to the range's own file, so "change that answers file (a line of its own there, or narrowing the range)" is the true remedy. A line in another file cannot help, because the range row returns first. Reasoned, not executed.
- **Agreement between code, table, header and SKILL:**
  - Width: the code's `b - a >= 20` refusal matches "at most 20 entries" in the table, header and step 7. t22 reads Q-10..29 and refuses Q-30..50 (executed: t21 and t22 pass at HEAD).
  - The 6-digit cap applies to the numbers as written, in the awk, and the row 25 text says "per number". Consistent.
  - The text-under-it rule is consistent across all four.
  - The plain-option set: the WHY lists only the bracket forms, which is the acknowledged C7.
  - The header leaves out "B not below A" and the presence rule (claim 16, known).
  - Step 7's "the file is read for" understates when row 25 fires (claim 17, known).
  - Step 7's looks-like examples leave out the 7-digit case. It defers to the lib's comment, so this is not filed.
- **SKILL step 7 as an instruction to an agent:**
  - Executed: an open entry with a single line of its own plus a refused range prints row 23's skip, so the agent waits. That is safe, and the table agrees (row 23 is checked before row 21).
  - Reasoned: `keep … from PATH:LINE` for a range closes and lands through `file_cleared`, which the build-loop-orchestrator test pins.
  - Reasoned: no path gives `unrecognized … from` for a range, so the instruction never re-dispatches a loop from a range.
  - I found no case where acting on the printed word does wrong. Finding 1 only makes the agent wait with a misleading reason.
- **Label scheme:** the gap at t20 is harmless.
  - The contract-table test checks that each row label has a legend line, that each prefix starts exactly one test, and (new) that no label appears twice. It does not require labels to be contiguous (executed: it passes at HEAD).
  - When `feat/git-exec-state-answer-filter` lands its t20, the legend lines are adjacent: a textual merge conflict at most, and the new duplicate check catches a clash.
- **A5's fix:** executed. A refused range is SRC with `fw`, and `rw` is reset on each row, so no stale reason can be printed. With two refused ranges and an own line, the output is `skip Q-1: …:1 reads unrecognized (a range line that answers with something other than one plain option …) but …:3 reads drop`.

## Confirmed-good claims (`[unverified — submitted as claim]`)

- `answer_word` (`dev-cycle-read.sh:1471-1473`) is still the only parser of the ` from PATH:LINE` suffix. A range answer prints that suffix in the shape single-line answers already use, so `approval()` and `file_cleared` need no change. Verified by reading both callers. Not verified: other repos' copies of the image.

## Overall assessment

The output contract is backward-compatible:
- Single lines print exactly as before.
- Every new result is a `skip ID: …` line, or an existing `OPTION ID from PATH:LINE` shape.
- Every consumer parses by prefix and is unaffected.

The docs agree with the code except for the known, already-filed gaps (claims 11, 16 and 17). One new inconsistency: row 20's text names false causes when a range that closed entries is later refused by a note under it (Finding 1). It fails closed but misdirects the owner. The fix is a message change, in place.

## Goal-Alignment Note

- **Success criterion (verbatim):** "an API consistency review, structured per the api-consistency-reviewer skill, returned in full as your final message, that covers every item of the brief's "API consistency critic" section with a finding or a one-line coverage note, each finding with verbatim evidence and whether it was executed or reasoned."
- **Answered:** all four brief items: changed texts against consumers and docs, agreement between table, header, SKILL and code, SKILL as an instruction, and the label scheme. Each is covered by Finding 1 or a coverage note, with executed or reasoned stated.
- **Out of scope:** whether the `noted` refusal should apply to already-answered entries at all, which is a behaviour question for security. Exploitability. Performance.
- **Escalate:** Finding 1 to the author. The message fix is small; deciding whether a note under a range should un-close entries is a design call. Claim 11's wording fix (fact-check escalation) stands; the coverage note above supports a text-only fix.
