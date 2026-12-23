Commit: a6df247a

# API Consistency Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at a6df247a: `--check-answer`'s printed lines, the `ANSWERS_FILE_AWK` and `answers_index` rows, `check_answer`'s contract table, usage text, skill text
**Date:** 2026-12-22
**Based on:** fact-check report `fc1.md` (k=1). Its open items are not re-filed.
**Method:** by reading. I read `ANSWERS_FILE_AWK`, `line_commit`, `answers_index`, `answer_word`, `ans_names`, `entry_at`, `check_answer`, `approval()` and `ges_baseline` whole, and the parts of `board-answer.sh` around its two `check_answer` calls. I ran no probes. Execution evidence is the fact-check's.

### Baseline Conventions

- **Printed line:** `WORD Q-NNN`, or `WORD Q-NNN from PATH:LINE` for an open entry only. A refusal is `skip Q-NNN: REASON`. Callers match the first form whole and the skip by its prefix.
- **Conflict skips:** row 18 prints `its entry in W reads H but P:L, a bare ID: line, has HINT on its next line`. Row 19 prints `its entry in W reads H but SRC reads R1`. Row 17 adds ` (a range line that WHY)` after a refused range's reading.
- **WHY:** one shared set of phrases, defined in row 23 and reused by rows 17 and 20.
- **Row format:** tab-separated, with HINT last because it is the only field that can be empty. HINT can refuse but never answer.
- **Contract table:** rows are numbered in the order they were added. Evaluation order is in the "qualifiers" paragraph. Every row cites `tN` labels, which the legend defines.
- **Docs:** usage text and skill summarise, then point to the lib comment for every case.

### Name-Pattern Audit

The diff adds no function, flag, option word, field or status word. These are the new contract labels and shapes.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| Row `26` | contract-table row | rows 23, 24, 25 | `scripts/lib/dev-cycle-read.sh:1436-1438` | Consistent: appended, no renumbering, so cited row numbers stay valid |
| `t23`, `t24` | test legend labels | `t20`, `t21`, `t22` | same file, legend above line 1470 | Consistent: file plus title prefix |
| `skip ID: its entry in W reads H but P:L has HINT (a range line that WHY)` | message shape | rows 17, 18, 19 | same file, `:1430-1432` | Consistent: row 18/19's opening and "has", row 17's parenthetical |
| `, and has no commit git blame can name as its last change` | WHY suffix | row 23's undated WHY | same file, `:1436` | Consistent: same phrase, joined with "and" |
| HINT on a `LO..HI` row | field (existing name, wider meaning) | HINT on a bare `Q-NNN:` row | same file, `ANSWERS_FILE_AWK` comment | Consistent in role (only refuses). One definition was not widened: Finding 1 |

### Findings

#### 1. The contract's Terms paragraph still defines HINT for a bare line only

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1392`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
# HINT a bare line's next line read the same way (ANSWERS_FILE_AWK), D the
```
against the awk comment this branch changed (`:1250`):
```
# a [4], text after the option, or nothing). HINT is the option rule's reading of
# the text after the colon, whatever RESULT is (its leading option, or
```

Terms is where the table's letters are defined, and row 26 uses HINT in both its condition and its printed text. By the Terms definition, row 26 would compare the text on the *next* line. That is the opposite of the rule "a range's next line is never a HINT". A parenthetical ten lines later (`:1402`) gives the right meaning, so a careful reader recovers. The definition itself should hold for every row that uses it.

This is separate from the fact-check's Claim 13, which concerns K in the same paragraph. One edit can fix both.

**Recommendation:** "HINT a bare line's next line, or the start of a range line's own text, read the same way (ANSWERS_FILE_AWK)".

#### 2. The skip can stand indefinitely but names no way to clear it, and the documented remedy fails in one case

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1647`; limit text at `:1508-1510`
**Move:** 4 (error consistency)
**Confidence:** Medium. The behaviour follows from the code; how much the message matters is a judgment.
**Legibility-target:** for-author

**Evidence:** the new message:
```
echo "skip $a: its entry in $where reads $hit but $p:$l has $t (a range line that $why)"; return
```
The nearest range-line skip that needs an owner edit names the edit:
```
echo "skip $a: $unr, so it is not read for $a (a line of its own, $a: [N], answers it)"; return
```
The new limit text:
```
# about which came first, so a refused range line stands against an answer
# recorded after it until the owner edits or removes that line; a range line
```

- **Precedent is mixed.** Row 24 names the remedy, and row 25 says what form a line must take. Conflict rows 17 to 19 name none, so the new row follows its closest siblings.
- **Row 26 has a wrong fix that looks right.** For a refused range, an owner may add `Q-NNN: [1]` on a line of its own, which is the remedy row 24 teaches. That does not clear row 26, because the check runs on the range line itself whichever line comes first.
- **"Edits or removes" is incomplete.** If the entry was closed from that line (`Q-1: [1] (from P:L)`), removing it gives row 20's skip, unless another line of that file still reads the option. Editing it to a plain `[2]` gives row 19's skip. The same comment block already says a cited file must stay.

**Recommendation:** extend the limit sentence: "edits that line to the recorded option or to prose, or removes it (not when the entry's closing line cites it: row 20)". For a cited line, only a plain recorded option clears it, since prose also meets row 20. Changing the printed text is optional. If you do, append it after the closing parenthesis so row 26's opening stays aligned with rows 18 and 19, and update row 26 and the `was()` helper in `dev-cycle.bats`.

### What Looks Good

- **No new output shape.** An entry that read `keep`, `drop` or `done` can now read `skip`. That is an intended semantic change inside an existing result class. `approval()` and `ges_baseline` have a `"skip $1: "*` arm, and `board-answer.sh` sends it to its catch-all refusal. All three relay the reason.
- **Row format is compatible.** Field count and order are unchanged, and HINT stays last. I found no reader of `ANS_ROWS` outside `scripts/lib/dev-cycle-read.sh`.
- **HINT's contract holds.** It still only refuses. The branch clears `t` after its test, so row 18 cannot print its "a bare ID: line" text for a range line.
- **One WHY vocabulary.** Rows 17, 20, 23 and 26 take their reason from the same `case`, so the owner sees the same words for the same fault whether the entry is open or answered.
- **Symmetry with row 23.** Swapped ends and spans over 20 cover the same entries for open and answered entries.
- **Table upkeep.** The qualifier count, the row order, the legend and the inline "rows 23, 24, 26" comment were all updated.
- **Texts that needed no change.** `guides/cross-project-board.md:36` ("or two answers for it disagree") and `:103` ("or its answer cannot be read"), and the skill's 7c sentence on a `refuse baseline:` line that disagrees with the recorded answer, all already cover the new skip.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Terms defines HINT for a bare line only | Minor | `scripts/lib/dev-cycle-read.sh:1392` | High |
| 2 | Standing skip names no remedy; documented remedy fails for a cited line | Minor | `scripts/lib/dev-cycle-read.sh:1647`, `:1508-1510` | Medium |

### Overall Assessment

The change is consistent with the reader's existing contract. It reuses the skip prefix, the conflict wording, the shared reasons and the HINT field, and it adds its table row without renumbering. I found nothing Breaking or Inconsistent. Both findings are comment edits that can be made in place, best together with the fact-check's fixes to the K sentence, the usage text and the skill sentence. Neither blocks landing.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, returned whole in your final message, with a line `Commit: a6df247a` at the top."
- **Answered:** the printed `skip` lines, the row format of `ANSWERS_FILE_AWK` and `answers_index`, the contract table, the usage text and the skill text. For the last two I found nothing beyond the fact-check's open items (Claims 11 and 18).
- **Out of scope:** the design choices the brief settles, security, performance, full test runs, and the fact-check's items already being fixed.
- **Escalate:** nothing new. The fact-check's escalation (step 7 no longer acts on an answered entry that row 26 hits) is the consumer-visible effect of this contract change, and belongs in the Callers table as it says.
