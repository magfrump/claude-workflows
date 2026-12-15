Commit: 553328f2

# API Consistency Review: feat/answers-file-range-line (review pass 1)

**Scope:** the whole branch, `git diff main...HEAD` at 553328f2. The surface is the text contract of `scripts/dev-cycle.sh --check-answer`, its documentation in three places (the check_answer comment table, the dev-cycle.sh header, which is also `--help`, and SKILL step 7), and the internal ANS_ROWS row shape.
**Date:** 2026-12-14
**Based on:** the pass-1 code-fact-check results in shared-p1-s2.md (34 Verified, 5 Mostly accurate, 1 Stale, 1 Incorrect), plus my own executed probes in /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p1-api.

## Baseline Conventions

- **Output line.** check_answer prints exactly one line, in one of three shapes:
  - `WORD ID`
  - `WORD ID from PATH:LINE`, only for an open entry that a file answers
  - `skip ID: REASON`
- **Skip reasons.** Existing reasons are English clauses that name a file line as `P:L`, usually as the subject, and end with a consequence (rows 12, 16, 17, 19, 20). Examples: "P:L is in a file added before the entry opened (D) and changed since (C), so it is not read"; "SRC reads R1 but P:L reads R".
- **Consumers match prefixes, never reasons.**
  - `approval()` and `file_cleared` in build-loop.sh match `"skip $1: "*` or exact words after `answer_word`.
  - board-collect.sh wraps a skip as `UNREADABLE ID (check_answer: …)`. answer-file passes such lines over by their `UNREADABLE` prefix (`board_line`).
  - board-answer.sh refuses with `${r#skip }`. Its post-check requires `^(keep|drop|done|unrecognized) QID$`.
  - rubric-check.sh closes a row only on an exact word.
  - approval-reask-scan.sh matches `keep *` and `skip *`, then strips `skip $pid: `.
  - On an in-flight branch, lib/git-exec-state.sh `ges_baseline` (feat/git-exec-state-answer-filter) uses the same pattern.
- **ANS_ROWS.** It is tab-separated, read with `IFS=$'\t' read`, and HINT stays last. On main and on the branch, only check_answer and answers_index read it. `rg ANS_ROWS` outside the lib finds only calls to `answers_index`.
- **Contract table.** Each row is `N | when | prints | tests`, and the last column "names the tests that pin the row". The legend is `tN FILE.bats PREFIX`. The labels form one namespace per lib comment.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `ans_names ROWID ID` | function (predicate) | `isanswers`, `realday`, `isweekly` | `scripts/lib/dev-cycle-read.sh` | Consistent enough: an internal predicate with a lowercase underscore name, like the `ans_`/`answers_` family. |
| `entry_at COMMIT ID` | function (predicate) | `main_entry PATH` (prints a kind), `main_file` | `scripts/lib/dev-cycle-read.sh` | Minor naming risk: it reads like a sibling of `main_entry`, but it returns a status and prints nothing. Internal, so not filed. |
| `plain()` (awk) | awk function | `option()`, `fence()`, `heading()` | `OPTION_AWK`, `ANSWER_AWK` in the lib | Consistent: a bare noun or adjective awk helper. |
| ANS_ROWS `COMMIT` field | data field | `DATE`, `CHANGED` | lib :1296 comment | Consistent: an uppercase field name, placed before HINT, never empty (`-` fallback). |
| RESULT values `order`, `wide` | row token | `keep`/`drop`/`done`/`unrecognized`; awk status words `odd`, `unbalanced`, `quoted`, `dup` | lib :1222-1226, :1279-1280 | Consistent: lowercase single words, never printed raw. |
| ID `LO..HI`, ID `~`, RESULT `near` | row token | ID field `Q-NNN` | lib :1263 | Consistent: none starts `odd ` or `unbalanced `, so `main_file`'s refusal test holds. |
| "range line", "near line", K | contract terms | F, W, H, O, P:L, SRC, R1, HINT | lib :1360-1367 | Consistent in the comment. "near line" is never shown to an owner; the skip says "looks like a range line". |
| t20, t21 | test labels | t1–t19 | lib :1408-1426 | **Collides** with feat/git-exec-state-answer-filter's t20 (Finding 1). |

## Findings

#### 1. Test label t20 collides with the in-flight feat/git-exec-state-answer-filter, which also defines t20 in the same legend

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1427-1428` (branch). The other side is in feat/git-exec-state-answer-filter's diff of the same comment.
**Move:** 3 (consumer contract), 6
**Confidence:** High
Precedent: one legend line per tN, each row citing labels from that one namespace, used in `scripts/lib/dev-cycle-read.sh:1406-1426`

Evidence (this branch):
```
#   t20  dev-cycle.bats  --check-answer reads a range line in an owner's answers file
#   t21  dev-cycle.bats  --check-answer refuses a range line it cannot take
```
Evidence (`git diff main...feat/git-exec-state-answer-filter -- scripts/lib/dev-cycle-read.sh`):
```
+# 21 | H open, SRC set | R1 ID from SRC | t5 t7 t20
+# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7 t20
+#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer
```
The research doc names that branch as in flight and likely to land first. Both branches add a t20 legend line right after t19.

- **What breaks:** whichever merges second gets a textual conflict there. A resolution that keeps both lines leaves two `t20` lines.
- **Why the test does not catch it:** the contract-table test (`dev-cycle.bats:1291-1294`) only checks that each row label has some legend line (`grep -qE "^#   $t  "`). It does not check that labels are unique.
- **Who misreads what:** a reader of rows 21, 22 and 24 cannot tell which suite pins the row.

**Recommendation:** Renumber this branch's labels to t21/t22, or whatever is free after the other branch lands. Optionally add a uniqueness assertion on legend labels to the contract-table test.

#### 2. A refused range against an answered entry prints a row-17 skip that calls the range line "unrecognized", hiding the real reason

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1559`, `:1565`
**Move:** 4 (error consistency), 7
**Confidence:** High

Evidence:
```
      elif [[ -n "$why" ]]; then res=unrecognized; fi
```
```
    elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"; return; fi
```
Executed probe (scratch `probe.bash`). Q-8 is marked ANSWERED `Q-8: [1]`, and the answers file holds `Q-1..30: [1]` and then `Q-8: [1]`. Output:
```
skip Q-8: docs/human-author/answers-a.txt:1 reads unrecognized but docs/human-author/answers-a.txt:2 reads keep
```
Same with `Q-11..11: [1] yes` followed by `Q-11: [1]`:
```
skip Q-11: docs/human-author/answers-a.txt:5 reads unrecognized but docs/human-author/answers-a.txt:6 reads keep
```

- **Who misreads what:** the owner sees "`:1` reads unrecognized" for a line that literally reads `[1]`. The actual reason (spans more than 20 entries, or text after the option) is only stated by row 23, which applies to open entries.
- **Behaviour is consistent; the message is not.** The research doc deliberately makes a refused range count as prose, and that matches the single-line prose rule. But the message is less informative than every other range refusal.
- **Asymmetry this exposes:** two single lines `Q-11: [1] yes` agree (option() reads keep for both), but the same text written as a one-entry range disagrees with the single line.
- **Impact on consumers:**
  - The board lists only open entries, so it never shows this skip.
  - build-loop.sh's `approval()` passes the reason into MERGE_WHY.
  - approval-reask-scan.sh reports `cannot-tell: … reads unrecognized …`.
  - These lines are reachable for an answered (closed) entry only when the owner also wrote a single line for it, which is narrow.
- **Documentation gap:** the table's preamble states the rule, but no numbered row or test pins it. t20 covers only refused-range against row 20 (Q-464) and against row 19 (Q-010, a valid range).

**Recommendation:** Carry the range's refusal into the reading used in row 17, for example `reads $fr` → `reads unrecognized (a range line that ends below its start / spans more than 20 entries / …)`. Alternatively, pass over a refused range for an answered entry, because it already never answers one. Add a case to t20 or t21 either way.

#### 3. A range matches an entry by number but a single line matches by exact string, so `Q-7..7: [1]` answers Q-007 and `Q-7: [1]` does not; the table does not say so for single lines

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1362-1363`, `:1368-1369`, `:1468-1473`
**Move:** 7 (asymmetry)
**Confidence:** High

Evidence:
```
# none. A file line: a "Q-NNN:" line for ID in an answers file, in tree order of
```
```
# A range line (ANSWERS_FILE_AWK: "Q-A..B:") is a file line for every ID whose
# number, leading zeros dropped, is in its span (ans_names), R its RESULT and K
```
```
  [[ "$1" != "$2" ]] || return 0
  [[ "$1" == *..* ]] || return 1
```
Probe: with entry Q-007 open, a file holding only `Q-7: [1]` prints `open Q-007`. A file holding `Q-7..7: [1]` prints `keep Q-007 from …:2`.

- **Where this sits in the API:** the single-line rule is unchanged (criterion 6), and the fact-check notes it.
- **The inconsistency:** the contract now has two matching rules for one ID, and the silent one is the older, more common form.
- **Other single/range asymmetries:**
  - A range requires a plain option. A single line accepts `[1] yes`, `**[1]**` and `keep.`.
  - A range is subject to the presence rule (row 24). A single line is not.
  - All of these are documented (rows 23 and 24, and the "A single line has no such rule" note). The exact-string rule is the only one left implicit.

**Recommendation:** In the Terms paragraph, say "a `Q-NNN:` line whose ID is ID's own string (Q-7 is not Q-007; a range compares numbers)". Consider listing single-line numeric matching under "For the dev cycle" as a follow-up.

#### 4. The rows a range also pins carry t20 in prose, not in their test column

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1378`, `:1394-1398`, `:1455`
**Move:** 2/7 (convention of the table)
**Confidence:** High
Precedent: rows list every pinning test in the last column (`#  5 | … | t11 t15 t18`, `# 22 | … | t1 t2 t3 t4 t7`), used in `scripts/lib/dev-cycle-read.sh:1379-1400`

Evidence:
```
# after the last line, then rows 19 and 20. The last column names the tests that pin the row (the legend below).
```
```
# (t20 also pins rows 16, 17, 19 and 20 for a range line). A list ("Q-1, Q-2:")
```

- **What the table says:** rows 16, 17, 19 and 20 still cite only their single-line tests.
- **What else pins them:** row 23's refusal is also exercised by t20 (Q-466) and by build-loop-orchestrator.bats' new case, which has no legend line. Row 12 for a range (an undated open entry inside a span) has no test.
- **Who misreads what:** a maintainer who changes a row and greps for its labels misses t20.

**Recommendation:** Append t20 to rows 16, 17, 19 and 20, and t20 to row 23, after the renumbering in Finding 1. Drop the parenthetical. Optionally add an undated-entry-in-range case for row 12.

#### 5. Row 25's skip text is ungrammatical, and rows 23 and 25 describe the accepted option set more narrowly than the code reads it

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1554`, `:1572`, `:1401`, `:1403`
**Move:** 4 (error message consistency and tone)
**Confidence:** High
Precedent: skip reasons are full clauses (rows 12, 16, 20), used in `scripts/lib/dev-cycle-read.sh:1390-1398`

Evidence:
```
        *) why="answers with something other than one plain option ([1], [2] or [3], nothing after it)" ;;
```
```
    echo "skip $a: $near looks like a range line but is not one the reader takes (Q-A..B: [N], two dots, at most 6 digits a number), so nothing is read from it, and $a has no other answer"; return
```

- **Grammar:** "at most 6 digits a number" reads as a typo for "at most 6 digits per number".
- **Option set:**
  - The row 23 reason lists `[1], [2] or [3]`.
  - `plain()` (:1257) and the awk comment (:1246-1247) also accept `1, 2, 3, keep, drop, done`, in any case.
  - As owner guidance the narrower list is harmless, because it names the canonical form. But it disagrees with the lib's own comment and with SKILL step 7's "one plain option".
- **Separator safety:** these are the first skip reasons that contain `[N]`, `Q-A..B:` and nested parentheses. I checked every consumer, and none cuts the reason at a colon, comma or parenthesis:
  - `approval()` strips only `skip $1: `.
  - approval-reask-scan.sh strips only `skip $pid: `.
  - board-answer.sh strips `skip `.
  - board-collect.sh only rewrites `==`.
  - answer-file skips the line as `UNREADABLE*` before it could read the embedded `Q-A..B: [N]` as an entry line. `entry_line` also needs a line that starts with `Q-`.
  - So nothing misparses.

**Recommendation:** Change the text to "(Q-A..B: [N], two dots, at most 6 digits per number)". Optionally say "one plain option ([1], [2] or [3], or 1, 2, 3, keep, drop, done; nothing after it)", or keep the short list and note in the table that it is the canonical form.

#### 6. Row 24's skip names the cause but not the fix, and no owner-facing text gives the fix

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1558`; `skills/dev-cycle/SKILL.md:1021-1022`, `:1027-1028`
**Move:** 4, 3 (documentation for the consumer)
**Confidence:** Medium

Evidence:
```
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a"; return; }
```
```
- `open`: wait; the final message lists it with its brief. A `skip`: the record and the
  final message.
```

- **The fix the owner needs:** edit the answers file (any change) after the entry is on main, or write a single line. Only the research doc's "For the dev cycle" says this. SKILL step 7 just relays the skip.
- **What the owner sees instead:** a commit hash and "was not in a questions file". From that they must infer that touching the file helps, which the table's "Known limit" frames as a weakness, not a remedy.
- **Rows 23 and 25 are fine:** their texts say what is wrong with the line, and row 25 shows the accepted form.

**Recommendation:** End row 24's text with the remedy, for example "…so it is not read for ID (write `ID: [N]`, or change that file now that the entry is on main)". Alternatively, add one clause to SKILL step 7 telling the cycle to say so in the final message.

#### 7. The dev-cycle.sh header and SKILL step 7 leave out the window and undated-entry exceptions, and differ from each other on which limits they list

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:89-94`; `skills/dev-cycle/SKILL.md:1018-1025`
**Move:** 3 (documentation drift)
**Confidence:** High

Evidence (dev-cycle.sh):
```
#             and nothing more, over at most 20 entries, for an entry that was on
#             the default branch when the file was last changed; any other
#             range line an open entry is in, and a line that only looks like a
#             range while an open entry has no other answer, is a skip naming it.
```
Evidence (SKILL):
```
on main when the file was last changed; otherwise each open entry it reaches prints a `skip`
naming the line, never `unrecognized`, so a range re-dispatches nothing. While a file holds a
line that only looks like a range (three dots, a dash for the dots, no colon after B), each
open entry with no other answer prints a `skip` naming that line. The lib's `check_answer` comment lists every case.
```

- **What both texts leave out** (this confirms fact-check Claims 15 and 31):
  - An open entry whose window excludes the file prints `open`. That is an entry opened after the file was added and the file not changed since.
  - An undated open entry reached by a range prints row 12's skip, not row 23's.
  - An undated open entry with only a near line prints `open`.
- **Is it an instruction an agent acts on wrongly? No.** Step 7 makes the agent act on the printed word (`open`: wait; `skip`: record and final message). No branch of either text has the agent predict the result. In every omitted case the real output is `open` or a different skip, and both mean "wait". So the agent does nothing wrong. The text is loose, not misleading.
- **Small agreement gaps:**
  - The header does not list "B not below A" (it folds it into "any other").
  - SKILL's near list omits "blanks around the dots" and "a number over 6 digits", which the awk comment includes.
  - Both say "on the default branch" or "on main" where the table says "in a questions file of K". These are equivalent.
  - The numeric limits (20 entries, 6 digits) and the plain-option set agree across the code, the table, the header and SKILL.
- **`--help`:** it prints this header, so it now carries the range form. No other usage text mentions answers-file forms.

**Recommendation:** Optional. Add "(an entry whose window holds the file; an undated one as row 12)" to both, so the documents match the table.

#### 8. SKILL's final-message template still offers `all but Q-236: [1]`, which an answers file reads in silence; ranges in session and in a file have different limits

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1437-1438`, `:1336-1338`
**Move:** 7 (asymmetry), 3
**Confidence:** Medium

Evidence:
```
entries marked; several open ones also as one block, offered as `Q-235..237: [1]` or `all but
Q-236: [1]`, the entries staying separate because the gate finds each by its heading), each default the Rules' "One decision per entry" took and each owner answer it applied, by where it is written, with the words "one line from you, in session, overrules any of them", each answer still `open`, skipped or `unrecognized` (with its brief; an
```
```
   or one a range reaches past it, nor answers a [4], and `### Answers committed` names each. Write each as `Q-NNN: [N]`, N the number of that option in the entry's table (a
```

- **The silent form:** the motivating failure was the owner copying an offered block form into an answers file. This branch fixes `Q-A..B: [N]`. The other offered form, `all but Q-236: [1]`, written in a file, is still read as nothing and is not caught by the near detector, because it does not start with `Q-`. The research doc lists lists and worded ranges as out of scope but does not name this form.
- **Different limits:**
  - The in-session batch answers only entries the block listed, and never a [4].
  - A file range answers any entry in its span that was on main at K, and only with a plain option.
  - Both are deliberate (research doc "Prior art"), but neither text tells the owner which limits apply where.

**Recommendation:** Add `all but …` to the research doc's "For the dev cycle" follow-ups, or say in the final-message template that the block is for in-session answers only.

#### 9. A near line turns every waiting entry in the project into a board alarm and gives the board exit 1 (coverage note)

**Severity:** Informational
**Location:** `scripts/lib/board-collect.sh:212-219`; `scripts/lib/dev-cycle-read.sh:1571-1572`
**Move:** 3
**Confidence:** High

Evidence:
```
        r="$(check_answer "$id")"
```
```
          *) while [[ "$r" == *==* ]]; do r="${r//==/= =}"; done; r="UNREADABLE $id (check_answer: $r)" ;;
```

- **Effect:** while one looks-like line stands in a file inside their windows, every dated open entry with no other answer lists `UNREADABLE …`. The project counts as unreadable (exit 1), and `board.sh answer` refuses those entries.
- **Already accepted:** this is the cost the research doc accepts in design choice 1, path b. Nothing misparses.
- **Undocumented:** the board guide (guides/cross-project-board.md) does not say that one mistyped line produces this.

**Recommendation:** None required. The orchestrator may want a guide sentence later.

## Other consumers checked (no findings)

- **ANS_ROWS positional reads.** Every reader on the branch was updated: `read -r id p l res d c k t` (:1535) and `read -r id p l _` (:1521, where only the first three fields matter). No reader outside the lib, on main or on the branch.
- **Other branches.** Several unmerged branches carry the old `read -r id p l res d c t` in their copy of check_answer: chore/remove-out-of-loop-check, feat/first-open-check, feat/git-exec-state-*. None of their diffs against main edits those lines, so a 3-way merge keeps this branch's version. A branch that does edit them would read COMMIT into `t` (HINT) and break row 18 in silence. Watch for that when merging.
- **Non-`Q-NNN` ID fields.** Nothing outside check_answer iterates ANS_ROWS or ANS_BAD, so `LO..HI` and `~` reach no other code.
- **Single-line output.** The printed forms for single lines are unchanged.
  - The new outputs are `OPTION ID from PATH:LINE` for an open entry, `WORD ID` for an answered one, and `skip ID: …`.
  - So answer_word, file_cleared's rebuild and approval()'s `from` handling all work unchanged. The orchestrator test pins the file_cleared rebuild.
  - Board-answer's post-check regex still holds, because a range never prints `unrecognized ID from …`.
  - ges_baseline's stated reliance holds too ("a bare keep ID is an entry marked ANSWERED; from PATH:LINE only when open"; feat/git-exec-state-answer-filter).
- **Overlapping or duplicate lines.** Two ranges, or a range and a single line, that agree cite the first line in tree order. When they disagree, row 17 prints, the same as two single lines. A refused range anywhere in an open entry's lines is row 23 regardless of order, which is consistent with "rows 23 and 24 are checked with them, for each line".

## What Looks Good

- The new skip texts keep the `skip ID: REASON` envelope and name `P:L` the way rows 16 and 17 do.
- No new output word was added, so every consumer's case arms still cover the space.
- Contract rows 23 to 25 were appended without renumbering rows that tests and comments cite.
- The COMMIT field was inserted before HINT, so the "only the last field may be empty" invariant holds.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | t20 label collides with feat/git-exec-state-answer-filter's t20 | Inconsistent | `scripts/lib/dev-cycle-read.sh:1427-1428` | High |
| 2 | Refused range against an answered entry prints row 17 "reads unrecognized", hiding the reason | Inconsistent | `scripts/lib/dev-cycle-read.sh:1559,1565` | High |
| 3 | Range matches by number, single line by string (Q-7..7 vs Q-7 for Q-007); single-line rule implicit | Minor | `scripts/lib/dev-cycle-read.sh:1362-1369,1468-1473` | High |
| 4 | t20 cited in prose for rows 16/17/19/20, not in their columns; row 12 range case untested | Minor | `scripts/lib/dev-cycle-read.sh:1378,1455` | High |
| 5 | Row 25 text "at most 6 digits a number"; rows 23/25 option list narrower than plain() | Minor | `scripts/lib/dev-cycle-read.sh:1554,1572` | High |
| 6 | Row 24 skip gives no remedy; SKILL step 7 does not tell the owner | Minor | `scripts/lib/dev-cycle-read.sh:1558` | Medium |
| 7 | Header and SKILL omit window and undated exceptions; loose, not misleading for an agent | Informational | `scripts/dev-cycle.sh:89-94`, `skills/dev-cycle/SKILL.md:1018-1025` | High |
| 8 | Final message still offers `all but Q-236: [1]`, silent in a file; session and file range limits differ | Informational | `skills/dev-cycle/SKILL.md:1437-1438` | Medium |
| 9 | Near line makes every waiting entry a board UNREADABLE alarm (accepted, undocumented in the guide) | Informational | `scripts/lib/board-collect.sh:212-219` | High |

Legibility-target:
- Findings 1–6: for-author.
- Findings 7 and 8: for-author (optional).
- Finding 9 and "Other consumers checked": for-orchestrator-synthesis.

## Overall Assessment

The new range-line output fits check_answer's existing contract, and no consumer breaks or misreads the new lines.

- **Output envelope:** unchanged. Every consumer of the printed line matches only on the `skip ID: ` prefix or on exact words, so the new texts are safe despite their commas, brackets and `Q-A..B: [N]`.
- **ANS_ROWS:** the shape change is confined to its only two readers.
- **The two Inconsistent findings:**
  - A t20 label collision with an in-flight branch, which needs coordination at merge.
  - A misleading "reads unrecognized" row-17 message when a refused range meets an answered entry's own line.
- **The rest** are small wording and documentation gaps, fixable in place.
- **Fact-check Claims 15 and 31 (SKILL step 7 and the header):** loose, but they would not lead an agent to act wrongly, because the agent acts on the printed word.

## Goal-Alignment Note
- Success criterion (restated verbatim): An API consistency review, structured per the api-consistency-reviewer skill, returned in full as your final message, saying whether the new range-line output, wording and contract rows are consistent with check_answer's existing contract and whether any consumer of its output breaks or misreads the new lines.
- Answered: yes. The output is consistent and no consumer breaks. Two Inconsistent findings (label collision; row-17 wording for refused ranges) and four Minor ones.
- Out of scope: security and performance of entry_at's blob reads (other critics); the research doc's stale status and its 31→28 count (fact-check already flagged); a hostile-author forged answers file (S1).
- Escalate: coordinate the t20 legend label with feat/git-exec-state-answer-filter before either merges (Finding 1). When merging any unmerged branch that edits check_answer's ANS_ROWS read lines, re-check the field count (COMMIT before HINT).

Probe note: every probe ran under `timeout` in the foreground and had exited before this report. No background process was started.
