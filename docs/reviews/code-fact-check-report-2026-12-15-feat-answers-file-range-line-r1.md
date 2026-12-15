Commit: c2a2d07c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** whole branch `git diff main...HEAD` at c2a2d07c. The 33 checklist items of fc-brief-p2.md come first, then one further claim (Claim 34).
**Checked:** 2026-12-15
**Total claims checked:** 34
**Summary:** 24 verified, 4 mostly accurate, 2 stale, 2 incorrect, 2 unverifiable

The finding that matters most is Claim 11. Row 24's skip text prints a remedy, "a line of its own, ID: [N], answers it". I ran it, and the remedy does not hold in the case owners actually use: a new dated answers file. The same defect makes rubric row C8's "Fixed" status (Claim 33) wrong.

Where the execution logs are: everything is under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p2-fc-r1/`. The files are:
- `bats-dc.txt` and `bats-blo.txt`: the bats runs, at 2026-12-15T08:09:36Z.
- `awk-probe.txt` and `probe.sh`: mawk run directly on ANSWERS_FILE_AWK, at 08:14:37Z.
- `probe-row24.txt` and `probe-row24.sh`: the row 24 remedy probe, at 08:12:31Z.
- `ca-main.txt` and `ca-3f64.txt`: --check-answer on the real repo, at 08:11:59Z.
- `confine.txt` (08:12:57Z) and `lint.txt` (08:13:51Z).

The hallucination-pattern log was not updated. Neither Incorrect verdict is a fabricated symbol, and the brief forbids writing to the repository.

---

## Claim 1: ANSWERS_FILE_AWK comment: the range-line grammar and its row "LO..HI<TAB>LINE<TAB>RESULT<TAB>" (no leading zeros, lower first)

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex `match(t, /^Q-[0123456789]+\.\.(Q-)?[0123456789]+:/)`, the 6-digit cap and the row shape under mawk. It does not establish how check_answer uses the row (see Claims 8 to 12).
**Legibility-target:** for-orchestrator-synthesis

Probe results: `- Q-007..Q-011: drop` gives `7..11	1	drop	`, `Q-0..3: [1]` gives `0..3`, `Q-3..1` gives `1..3 … order`, and a 7-digit number gives `~ … near`. Command: `timeout 60 bash probe.sh` in p2-fc-r1, exit 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1275`; awk-probe.txt

---

## Claim 2: how RESULT is decided, and "a range's next line is never a HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1244-1248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order, then wide (`b - a >= 20`), then `plain(r) ? option(r) : "unrecognized"`, and `hint[nrows + 1] = ""`. It does not establish what check_answer prints (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

Probe results:
- `Q-10..29` reads keep and `Q-10..30` reads wide.
- `KEEP `, `2` and ` [3]\t` read keep, drop and done.
- `[1].` and `**[1]**` read unrecognized.
- A bare `Q-1..3:` followed by `[1]` on the next line reads `unrecognized` with an empty HINT.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1259,1272-1274`; awk-probe.txt

---

## Claim 3: "A keep, drop or done becomes noted when the next line that is not blank is none of the three kinds of line here (text, a fence line too)"

**Location:** `scripts/lib/dev-cycle-read.sh:1249-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the brief lists, under mawk. It does not establish a CRLF file other than the one-line case.
**Legibility-target:** for-orchestrator-synthesis

What follows the range, and what the range reads:

| Next line | Result |
|---|---|
| a blank, then text | noted |
| a `Q-2: [2]` line | keep |
| another range | keep (the second range, followed by text, is noted) |
| a looks-like line | keep, plus a `~` row |
| a fence | noted (`fence($0) { pend = 0; note(); next }`) |
| end of file, or trailing blanks | keep |
| an indented range | noted (it counts as text) |
| text, when RESULT is already order, wide or unrecognized | unchanged (`rp` is 0) |

A range line with more than 6 digits always matches the near pattern, so the "three kinds" are exhaustive.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1260,1262,1267,1275,1278-1279`; awk-probe.txt

---

## Claim 4: the shape of a looks-like line, and "Neither line is a bare Q-NNN: line's HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at :1278 and the `pend = 0` in both branches. It does not establish completeness against shapes the comment does not name (lists and worded ranges are stated as unseen).
**Legibility-target:** for-orchestrator-synthesis

Probe results:
- One en dash before `Q-9` reads near. Two en dashes print nothing, which matches "one en dash".
- `Q-7. Done` prints nothing.
- `Q-7 -:` reads near.
- A bare `Q-1:` followed by a range, or by a near line, keeps HINT empty (`Q-1 1 unrecognized ` with the empty fourth field).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1272,1278`; awk-probe.txt

---

## Claim 5: the answers_index comment on ANS_ROWS fields, range and looks-like rows, COMMIT and HINT

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row assembly at :1348 (`"${csha[$p]:--}"` sits before `$t`) and csha being filled from the `--diff-filter=d` loop, which includes adds. It does not cover the stale inner comment at :1321 (Claim 34).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1327-1334,1347-1349`

---

## Claim 6: ans_names comment (leading zeros, 6 digits, no wrap or octal, "a longer one is in no span")

**Location:** `scripts/lib/dev-cycle-read.sh:1474-1478`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `while [[ "$n" == 0?* ]]` and `(( ${#n} <= 6 && 10#$n >= … ))`. Test t22 pins `open Q-99999999999999999999`, and t21 pins Q-007 matching span 7..11. It does not establish an all-zero ID other than `Q-0`.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1479-1485`; bats-dc.txt (ok 2, ok 3)

---

## Claim 7: entry_at: a missing, unreadable or refused file "holds no entry"

**Location:** `scripts/lib/dev-cycle-read.sh:1486-1488`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git cat-file … | awk … || continue` under pipefail, and the `case` that accepts only `open|keep|drop|done|unrecognized` followed by a newline, so `dup`, `odd`, `unbalanced`, `quoted` and empty output all fall through. It does not establish behaviour when K is "-" beyond the cat-file failing, which also falls through.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1489-1496`

---

## Claim 8: check_answer terms paragraph (a single line's own string; range span; refused range against an answered entry; near line)

**Location:** `scripts/lib/dev-cycle-read.sh:1367,1372-1378`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence:
- `[[ "$1" != "$2" ]] || return 0` with no range means Q-7 is not Q-007.
- `elif [[ -n "$why" ]]; then res=unrecognized; rw=" (a range line that $why)"`, and range rows carry an empty HINT, so row 18 cannot fire.
- A `~` row is never passed to ans_names in the main loop, and ans_names returns 1 for "~" in the undated loop.
- t22 asserts the Q-8 text `reads unrecognized (a range line that …) but $G:5 reads keep`.

It does not establish the case of an answered entry with two refused ranges.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1532,1547-1552,1571,1576-1577`; bats-dc.txt

---

## Claim 9: ordering sentence (four qualifiers; rows 23 and 24 between 16 and 17; row 25 after the last line, then 19 and 20)

**Location:** `scripts/lib/dev-cycle-read.sh:1379-1383`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the checks:
- Inside the loop: row 16 (:1557), then rows 23 and 24 (:1569-1570), then row 17 (:1577), then row 18 (:1579).
- After the loop: row 25 (:1583), then row 19 (:1587), then row 20 (:1589).

It does not establish anything about rows 1 to 15 beyond the existing text.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1545-1591`

---

## Claim 10: row 23: condition, printed text, four WHY texts

**Location:** `scripts/lib/dev-cycle-read.sh:1406`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `case "$res"` WHY strings and the echo at :1569. All four WHYs are asserted in t22 (order, wide, noted, unrecognized). It does not establish a RESULT other than the five the awk emits (the `*)` branch would map any of them to unrecognized).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1561-1569`; bats-dc.txt ok 3

---

## Claim 11: row 24: condition and text, including the remedy "(a line of its own, ID: [N], answers it)"

**Location:** `scripts/lib/dev-cycle-read.sh:1407` (the table row) and `:1570` (the printed text)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The condition (no entry for ID at K, through entry_at) is verified. The printed remedy is what is refuted, in three of the four ways an owner can follow it. This does not establish whether the fix belongs in the text or in the code.
**Legibility-target:** for-author

The condition and the main text match the code:

```bash
# scripts/lib/dev-cycle-read.sh:1570
entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a (a line of its own, $a: [N], answers it)"; return; }
```

(The excerpt ends at :1570. The enclosing check_answer() continues to :1594, and I read it.)

The row 24 check runs for every range row that reaches an open entry, whatever src is. It returns before row 17. Only a change to K, the commit that last changed the range's file, clears it.

I set up a throwaway repo. `answers-b.txt` holds `Q-1..3: [1]`, and Q-2 is filed the same day after that file. Then I applied each remedy in turn (`probe-row24.sh`, cwd p2-fc-r1, exit 0, 2026-12-15T08:12:31Z):

| What the owner adds | What --check-answer Q-2 prints |
|---|---|
| `Q-2: [1]` in a new file that sorts later, `answers-c.txt` | the same row 24 skip |
| `Q-2: [1]` in a new file that sorts earlier, `answers-a.txt` | the same row 24 skip |
| `Q-2: [2]` in the same file | `skip Q-2: …answers-b.txt:1 reads keep but …answers-b.txt:2 reads drop` |
| `Q-2: [1]` in the same file | `keep Q-2 from …answers-b.txt:1` |

In the last case the answer comes from the range line, not from the entry's own line. Any edit of that file does the same: adding `Q-3: [1]` gave `keep Q-2 from …:2`.

So a line of its own answers the entry only when it sits in the range's own file and agrees with the range. Even then, what clears row 24 is that K moved. The owner writes a new dated answers file each day, so the natural remedy leaves the entry stuck at this skip.

The research doc's "For the dev cycle" and rubric row C8 inherit this (Claim 33). The text should say what actually clears the skip: a change to that answers file with the entry on main, or removing the range from the entry's span. Alternatively, the code should let an own line be read. This is a defect in the printed output, not only in a comment.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1407,1559-1577`; probe-row24.txt

---

## Claim 12: row 25's condition and printed text

**Location:** `scripts/lib/dev-cycle-read.sh:1408`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these parts of the code:
- `own` is set only by a single line that is not passed over.
- near is kept only for the first `~` row whose file has `$d` or `$c` on or after `$opened`.
- The undated open path returns earlier.

t22 pins ten near shapes, the range-answered Q-10, and the correction followed by an own line. It does not establish an own line inside a passed-over file (by the code it does not count as own).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1547-1551,1572,1583-1585`; bats-dc.txt ok 3

---

## Claim 13: test columns of rows 12, 16, 17, 19, 20, 23, 24, 25, and legend lines t21 and t22

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1408,1432-1433`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Each named test asserts that row for a range line:

| Row | Where it is asserted |
|---|---|
| 12 | t22, Q-51 at `$G:6` |
| 16 | t21, Q-021 at `$G:2` |
| 17 | t21 (Q-008, Q-465) and t22 (Q-8, with the reason) |
| 19 | t21, Q-010 |
| 20 | t21, Q-463 and Q-464 |
| 23 | t21 (Q-466) and t22 |
| 24 | t21, Q-022 |
| 25 | t22 |

The legend prefixes each start exactly one @test, and the contract case passes. This does not establish that the older labels (t5, t8 and so on) cover range lines, and they are not claimed to.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1297`; bats-dc.txt ok 2-4

---

## Claim 14: rows 12 and 16 to 22 still describe what is printed for a range line, row 17 included

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1405`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The only text change is row 17's possible ` (a range line that WHY)`, which the terms paragraph states. Rows 18 and 19 exclude ranges, through the empty HINT and through `"$fr" != unrecognized`. This does not cover rows 1 to 11.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1576-1593`

---

## Claim 15: the "Why" paragraph's range sentences (known limits, single line has no rule, row 25 sentence, list, worded, "all but")

**Location:** `scripts/lib/dev-cycle-read.sh:1451-1467`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these points:
- Editing the file again moves K and lets the range reach the entry (probe "any edit of the same file"; t21's touch).
- K is a merge commit when the file arrives in a merge (the log is `--first-parent --diff-merges=first-parent`; checked statically).
- A wrong number in a well-formed range: the window and presence checks pass older entries.
- `Q-1, Q-2: [1]`, `Q-1 to 3: [1]` and `all but Q-2: [1]` print no row (awk probe).

This does not establish a merge-K case that I ran.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1326-1334,1553-1570`; awk-probe.txt; probe-row24.txt

---

## Claim 16: `scripts/dev-cycle.sh` --check-answer header on a range line

**Location:** `scripts/dev-cycle.sh:89-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text against rows 23 to 25. It does not establish anything about the rest of the header.
**Legibility-target:** for-author

The header says `read only within limits (one plain option and no text after or under it, at most 20 entries)`. That list of limits leaves out two that the code enforces:
- B not below A (the `order` result, `scripts/lib/dev-cycle-read.sh:1273`).
- The presence rule (row 24, `:1570`).

It does point to rows 23 to 25, which hold all the limits. A precise version would list "B not below A, and the entry on main when the file last changed" as well.

**Evidence:** `scripts/dev-cycle.sh:89-94`; `scripts/lib/dev-cycle-read.sh:1273,1570`

---

## Claim 17: `skills/dev-cycle/SKILL.md` step 7, range and looks-like clauses

**Location:** `skills/dev-cycle/SKILL.md:1018-1026`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each clause:
- The output `OPTION Q-NNN from PATH:LINE`.
- Closing an entry and citing the range's line (orchestrator test).
- The five limits.
- "never `unrecognized`": open entries get skips, answered ones print H.
- The looks-like skip for entries with no own line, range-answered ones included.

It does not establish how "the file is read for that entry" applies to an undated entry. That entry gets row 12's skip for a range, and `open` for a near line. Step 7's earlier sentence about undated entries covers this only implicitly.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `skills/dev-cycle/SKILL.md:1000-1026`; bats-dc.txt; bats-blo.txt

---

## Claim 18: t21 "--check-answer reads a range line…": title and in-test comments

**Location:** `test/scripts/dev-cycle.bats:1173-1229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Each comment matches the assertion under it:
- The seven keeps, the `- ` prefix, leading zeros and the long `Q-` end.
- notes.txt is not read, and the mid-line and fenced copies are not read (Q-012 open).
- Q-021 is passed over and Q-022 gets row 24. Q-022 is "same day" by its Opened: date of 2026-10-12, although it was committed on 2026-10-13.
- The touch, row 20, the narrowing, and the change to prose.

This does not establish anything about single-line string matching (`Q-7` only tests the questions lookup).
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 600 bats -f 'range line|contract table' test/scripts/dev-cycle.bats`, cwd worktree, exit 0, 2026-12-15T08:09:36Z.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1229`; bats-dc.txt (ok 2)

---

## Claim 19: t22 "--check-answer refuses a range line it cannot take…": title and every comment, the last block included

**Location:** `test/scripts/dev-cycle.bats:1231-1294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each block:
- Prose, `[4]`, bare, trailing text, backwards, 21 wide, and the 20-entry `done`.
- The ten near shapes.
- An entry only a range answers (Q-10).
- Six shapes that are not near.
- The old passed-over file. Q-9 is Opened 2026-10-12 and the file was added 2026-10-11 (af_entries at :1019).
- The note under a range. Q-10's `done … from $F:8` proves G:4 was not noted, because a noted G:4 would give row 23.
- Q-8's reason, Q-51's row 12, the 20-digit ID, and the correction followed by an own line.

This does not establish an own line that disagrees after a correction (that would be row 17).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `test/scripts/dev-cycle.bats:1014-1026,1231-1294`; bats-dc.txt (ok 3)

---

## Claim 20: the contract-table duplicate-label line; the build-loop-orchestrator range case (title against assertions)

**Location:** `test/scripts/dev-cycle.bats:1309`; `test/scripts/build-loop-orchestrator.bats:1242-1249`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these results:
- The `awk '{ print $2 }' | sort | uniq -d` snippet refuses a synthetic legend with two `t20` lines and passes a clean one.
- The orchestrator case closes Q-001 and Q-002 from the range, refuses the wrong option, and refuses closing Q-007 from the `or so` range.

This does not establish the case of a duplicate label whose legend line fails the grep pattern at :1301.
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 600 bats -f 'range line answers' test/scripts/build-loop-orchestrator.bats`, exit 0.

**Evidence:** `test/scripts/dev-cycle.bats:1301,1309`; bats-blo.txt; bats-dc.txt ok 4

---

## Claim 21: research doc header lines, What exists, Invariants, Gotchas, Failure-pattern lines

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:3-50`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these checks:
- On main: the row format `"ID<TAB>LINE<TAB>RESULT<TAB>HINT"` and table rows 1 to 22.
- `file_cleared` at build-loop.sh:3052-3062 calls `answer_word`.
- The callers: `rg ANS_ROWS` finds no file outside the lib. landings.sh and questions.sh only mention check_answer in comments.
- main_file's `odd\ *` and `unbalanced\ *` refusals.
- `/usr/bin/mawk`, and questions.sh `printf 'Q-%03d'`.
- Q-463 to Q-469 Opened 2026-12-14, and commit 7b2d481c dated 2026-12-14.
- FP-131, FP-197, FP-207 and FP-208 match their descriptions.
- Task status reflects HEAD.

This does not establish the "different images" gotcha, which is rationale.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/build-loop.sh:3048-3062`; `scripts/lib/dev-cycle-read.sh:614-615`; `docs/failure-patterns.md:273,339,349,350`

---

## Claim 22: Limits table, including "70 of the 169 answer lines … text directly under them, 2 more after a blank line" and "A fence line counts as text"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:62-69`
**Type:** Configuration / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every Limits row:
- Plain option, order (`Q-463..9` is order, checked before width), width 20, 6 digits, presence, text under.
- The fence (awk probe).
- The 28 files at 069c1fe3.

It does not establish counts at any other commit.
**Legibility-target:** for-author

The counts:
- 169 answer lines: confirmed.
- 70 with text directly under them: confirmed.
- The "after a blank line" count is 3 under the brief's definition ("text" is any line not itself a `Q-NNN:` line):
  - `answers-10-28-26.txt:27`
  - `answers-9-18-26.txt:3`
  - `answers-12-14-26.txt:9`, which is the range line `Q-463..469: [1]` itself.

The doc's "2" is right only if a range line is not counted as text. That is the natural reading after this change, but the doc does not say so. A precise version: "2 more after a blank line, besides the one range line".

The awk count ran over files extracted from `git show 069c1fe3:docs/human-author/answers-*` in p2-fc-r1/ha, exit 0. The output is reproduced in this transcript; no separate log was saved.

**Evidence:** p2-fc-r1/ha/answers-*; awk-probe.txt (fence case)

---

## Claim 23: Design choice 1: detector, "matches no line" over 28 files, decision, and "Amended in review pass 1"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:76-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these checks:
- The 28 files exist at 069c1fe3, 3f64b5a6 and main.
- Running ANSWERS_FILE_AWK over all 28 gives no `~` row. The only non-`Q-` row is `463..469 9 keep`.
- Undated entries stay `open`.
- The amended cost (a near line holds range-answered entries) matches `-z "$own"`.
- `Q-463 - 2 of these are wrong` reads near, which is the stated false positive.

This does not establish the pre-fix `keep Q-466` result, which I did not re-run at 553328f2.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1583`; p2-fc-r1/probe2.sh output in this transcript; awk-probe.txt

---

## Claim 24: Design choice 2 (window, presence rule, its known limit)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:115-124`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these checks:
- csha is kept from the same log walk.
- entry_at uses ANSWER_AWK.
- The stricter rule (Opened before the file's date) would refuse the 12-14 line: both dates are 2026-12-14.
- The known limit was reproduced (any edit of the file moves K).

This does not establish the "one or two cat-file calls" cost, beyond reading the code: up to two per range row that reaches the entry.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1334,1489-1496`; probe-row24.txt

---

## Claim 25: Design choice 3 (older entries pass the checks; Q-463 is `blocked-`; the batch rule; the final message names answers; S1 wording)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:126-150`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these checks:
- `### Q-463 · blocked-2026-12-14-override-log-prefilter-1` on main.
- SKILL step 9 at :1338-1339: "only merge entries that block listed, never a later one or one a range reaches past it, nor answers a [4]".
- Step 7 at :1004: "the final message names each such answer with its file and line".
- S1 matches `git show main:docs/constraints.md:15` word for word.

This does not establish anything about the Final message section at :1438 beyond step 7's own sentence.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `skills/dev-cycle/SKILL.md:1004,1336-1339`; main:docs/constraints.md:15

---

## Claim 26: plan, test specification table, Rollback paragraph

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:159-188`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** The plan and the test-spec rows hold. Each spec row maps to an assertion in t21, t22 or the orchestrator case. The size is under 400 lines (308). This does not establish a revert that I ran.
**Legibility-target:** for-author

The Rollback paragraph says an entry closed from a range "turns into row 20's skip …, which the owner clears by adding a single line for it". Row 20 clears only on a line in the cited file, P, that reads option N: `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]` at `scripts/lib/dev-cycle-read.sh:1575`. A single line in another answers file leaves the skip in place. A precise version: "adding a single line for it, with the same option, to that answers file".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575,1589-1590`

---

## Claim 27: pre-mortem rows 1 to 16

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:190-213`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Each named test exists and covers its family:
- Rows 1 and 2: the 7-digit range, the 20-digit ID, leading zeros.
- Rows 3 and 4: Q-021 and Q-022.
- Row 5: mid-line, fence, code span.
- Rows 7 to 12.
- Row 15's uncovered shapes: `Q-466 - [2]` prints nothing, as stated.
- Row 16 is correctly marked not covered.

This does not establish row 14 (out of scope by S1).
**Legibility-target:** for-author

Row 6, "A second range or a list on one line (`Q-1..3, Q-5..7: [1]`) … the detector sees it (row 25)", is true only when the line starts with a range:
- The awk probe gives `Q-1..3, Q-5..7: [1]` as near.
- `Q-1, Q-5..7: [1]` and `Q-1, Q-2: [1]` print no row.

That agrees with row 13 and "Not done here", which call lists unseen. Row 6 should say "a second range after a first one" rather than "a list".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`; awk-probe.txt ("list singles", "list single then range", "list starting range")

---

## Claim 28: "What was built" (build-loop.sh unchanged, three behaviours, the t20 reason, confine-tests first line)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:215-221`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these checks:
- `git diff --name-only main...HEAD -- scripts/build-loop.sh` is empty.
- The noted refusal, the own-line rule for row 25, and row 17's reason.
- `feat/git-exec-state-answer-filter` has `#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer` at its lib:1393.
- `timeout 60 bash scripts/confine-tests.sh --probe` exited 3, and its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (2026-12-15T08:12:57Z).
- `scripts/hermeticity-lint --root .` exited 0, "140 test file(s) checked, no unstubbed network spawns".

This does not establish the full suites.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** confine.txt; lint.txt

---

## Claim 29: "For the dev cycle" bullets and "Not done here"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:246-261`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these checks:
- On main, `--check-answer Q-463…Q-469` prints `keep Q-NNN` for all seven, which are answered.
- In a clone with main at 3f64b5a6 it prints `keep Q-NNN from docs/human-author/answers-12-14-26.txt:9` for all seven (exit 0).
- 7b2d481c is the file's only first-parent commit.
- board-collect.sh:30 has `UNREADABLE ID (check_answer: ...)`.
- The three "Not done here" items: the list, worded and "all but" forms print no row, a single line matches its own string, and the t20 legend is on that branch.

This does not establish the row 24 remedy, which no bullet states (see Claim 11).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** ca-main.txt; ca-3f64.txt; `scripts/lib/board-collect.sh:30`

---

## Claim 30: "Actual context cost" line (the four subagent token figures)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:170`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The arithmetic holds: 179+143+130+158 = 610. The figures themselves are the orchestrator's own record, and nothing in the repo contradicts them. This does not establish the per-agent token counts.
**Legibility-target:** for-orchestrator-synthesis

Checking the figures would need the orchestrator's session usage records.

**Evidence:** `docs/working/research-2026-12-15-answers-file-range-line.md:170`

---

## Claim 31: bodies of b472f351, 3ff17d51 and 553328f2

**Location:** commits b472f351, 553328f2 (3ff17d51 holds)
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** 3ff17d51's "Three cases" holds. 553328f2's "Size: 256" holds (numstat 3f64b5a6..553328f2, excluding docs: 240+16). "build-loop.sh is unchanged" holds. This does not cover the later commits (Claim 32).
**Legibility-target:** for-author

Two statements are superseded by 7339d4d4:
- b472f351 says "A line that only looks like a range is a skip on each queried open entry with no other answer".
- 553328f2 says "A line that only looks like a range is a skip on each open entry with no other answer (row 25)".

Since 7339d4d4 (A2), row 25 also holds for an entry that a range line answers. It now requires no `Q-NNN:` line of its own: `if [[ "$hit" == open && -z "$own" && -n "$near" ]]` (`scripts/lib/dev-cycle-read.sh:1583`).

553328f2's read limits also leave out the `noted` refusal that 7339d4d4 added. The commit bodies cannot change without a rebase. The fix commit and the table carry the current rule.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1572,1583`

---

## Claim 32: bodies of ca93239b and 7339d4d4 (counts, size, bullets)

**Location:** commits ca93239b, 7339d4d4
**Type:** Reference / Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Everything checkable holds:
- ca93239b: "41 claims: 34 Verified, 5 Mostly accurate, 1 Stale, 1 Incorrect" matches the report header at :8-9. Nine amber rows split 3 security, 2 API and 4 docs; twelve green rows; 21 `Open` statuses in the rubric at ca93239b.
- 7339d4d4: "Size: 308 code lines" matches numstat 3f64b5a6..7339d4d4 excluding docs and runs (282 added, 26 deleted). The A1, A2, A4 and A5 bullets and the test list match the code and t21/t22.

Only "521 ok, 0 not ok (scripts/run-tests.sh, eleven files)" was not re-run. The targeted bats runs in this pass are consistent with it. The bullet "C4 to C8: … row 24's remedy" describes the change truthfully, but the remedy it added is wrong (Claim 11).
**Legibility-target:** for-orchestrator-synthesis

Checking the 521 count needs a full `scripts/run-tests.sh` over the eleven files.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-feat-answers-file-range-line.md:8-9`; bats-dc.txt; bats-blo.txt

---

## Claim 33: rubric `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md` (Fixed rows, overrides, header counts)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:6,49` (row C8)
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Everything except C8 holds:
- The Fixed rows A1, A2, A4, A5, A6, A7, A8, A9, C1, C2, C4, C5, C6 and C7 match HEAD.
- Both Considered Overrides rows match `docs/reviews/override-log.md:748,989` in substance.
- The header's "8 fixed and 1 acknowledged" matches A1 to A9.
- "6 files and 478 lines" matches numstat 3f64b5a6..553328f2.

This does not establish anything about the four pass-1 report files.
**Legibility-target:** for-author

C8's status reads "Fixed (… row 24's text ends with the remedy, a line of the entry's own)". The text does end that way, but the remedy is false in the common case (Claim 11). An own line in another answers file leaves row 24's skip in place, and one in the same file with a different option gives row 17. C8's finding ("names the cause but no remedy") is therefore not fixed. The skip now names a remedy that misleads.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1570`; probe-row24.txt

---

## Claim 34: answers_index inner comment: "each commit is "\001DATE" then NUL"

**Location:** `scripts/lib/dev-cycle-read.sh:1321`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the token shape that the comment describes. It does not establish anything about the names part, which is unchanged.
**Legibility-target:** for-author

This branch changed the format to `--format='%x01%cs %H'` (:1327), and the parser now splits the token: `d="${t#$'\001'}"; k="${d#* }"; d="${d%% *}"` (:1330). Each commit's token is therefore `"\001DATE SHA"`, but the comment still says `"\001DATE"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1321,1327,1330`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`scripts/lib/dev-cycle-read.sh:1407,1570`): row 24's printed remedy "a line of its own, ID: [N], answers it" is false. An own line in another answers file leaves the skip, and a differing one in the same file gives row 17. Only a change to the range's own file, which moves K, clears it. This is the printed output, so a behavioural defect: fix the text or the code.
- **Claim 33** (rubric row C8): marked Fixed, but the remedy it added is the wrong one from Claim 11.

### Stale
- **Claim 31** (b472f351, 553328f2 bodies): "a skip on each open entry with no other answer" was superseded by A2, which now uses "no line of its own"; the `noted` refusal is also missing.
- **Claim 34** (`scripts/lib/dev-cycle-read.sh:1321`): the log token is now `"\001DATE SHA"`, not `"\001DATE"`.

### Mostly Accurate
- **Claim 16** (`scripts/dev-cycle.sh:89-94`): the limits in parentheses leave out "B not below A" and the presence rule.
- **Claim 22** (research :68): "2 more after a blank line" is 3 under the brief's definition, because the range line itself is the third.
- **Claim 26** (research Rollback): the "single line" must go in the cited answers file and read the same option.
- **Claim 27** (pre-mortem row 6): only a list starting with a range is detected; `Q-1, Q-2: [1]` and `Q-1, Q-5..7: [1]` are not.

### Unverifiable
- **Claim 30** (research :170): the token figures need the orchestrator's usage records.
- **Claim 32** (7339d4d4): "521 ok … eleven files" needs a full run-tests.sh pass.

All probes ran under `timeout` in the foreground and have exited; none was left running. The temporary repos are inside p2-fc-r1 (`clone`, `r`, `ha`). Nothing in the repository checkout was modified.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, structured per the code-fact-check skill, returned in full as your final message, with one verdict for each of the 33 checklist items of the brief and for any further checkable claim the branch adds or changes.
- Answered: yes (33 items plus Claim 34)
- Out of scope: the four pass-1 report files under docs/reviews/ (not under review); the full 11-file suite run (Claim 32, Unverifiable)
- Escalate: Claim 11 / C8. Row 24's printed remedy sends the owner to a fix that does not work when they write a new answers file. It needs a fix round: correct the text, or let an own line in any file answer the entry. The rubric's C8 status should change to match.
