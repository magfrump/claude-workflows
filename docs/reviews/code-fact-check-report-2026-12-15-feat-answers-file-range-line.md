Commit: 553328f2

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** whole branch, `git diff main...HEAD` (merge base 3f64b5a6), reviewed at HEAD 553328f2. Files: docs/working/research-2026-12-15-answers-file-range-line.md, scripts/dev-cycle.sh, scripts/lib/dev-cycle-read.sh, skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, test/scripts/dev-cycle.bats, plus the three commit messages.
**Checked:** 2026-12-15
**Total claims checked:** 41
**Summary:** 34 verified, 5 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable
**Commit:** 553328f2
**Replication:** k=1 (loop pass, decision 031)

I found no behavioral defect: the code does what the lib's own comments say. The two problems are in prose. The research doc gives a wrong corpus count (31; the real count is 28) and still has unfilled placeholders and an "in-progress" status. Several summaries (the skill's step 7, dev-cycle.sh's header, the research doc's "For the dev cycle", the 553328f2 body) leave out the `Opened:` window and the undated-entry exception when they say "each open entry ... prints a skip".

Hallucination-pattern log (docs/reviews/hallucination-patterns.md) read. Claim 7a looks like the logged miscount patterns (for example "All 85 tests ... but the suites hold 97"): a stated corpus count that is not the real count. It is a miscount, not an invented symbol.

Execution logs. All are under /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p1-fc/ and are cited below as `$S/<file>`:
- E1: `timeout 600 bats -f 'range line|contract table' test/scripts/dev-cycle.bats`. cwd: the worktree. Exit 0. Run at 2026-12-15T07:42:35Z. Output: `$S/bats-dc.txt` (4/4 ok, including both new cases and the contract-table test).
- E2: `timeout 600 bats -f 'range line' test/scripts/build-loop-orchestrator.bats`. Same cwd and time. Exit 0. Output: `$S/bats-blo.txt` (2/2 ok).
- E3: the tree of 3ff17d51 extracted with `git archive 3ff17d51 | tar -x -C $S/red`, then `bats -f 'brief 2026-12-15-answers-file-range-line'` run on both suites. cwd `$S/red`. Exit 1 and 1. Run at 2026-12-15T07:42:48Z. Output: `$S/red-dc.txt` and `$S/red-blo.txt` (all 3 cases fail on assertions, for example `open Q-463` and `--check-answer reads "open Q-001"`).
- E4: `bash $S/probe-awk.sh`, which sources the lib and pipes 36 lines through `awk "$FENCE_AWK$OPTION_AWK$ANSWERS_FILE_AWK"` (mawk 1.3.4). cwd `$S`. Exit 0. Run at 07:43:03Z. Output: `$S/probe-awk.out`.
- E5: `bash $S/probe-ans.sh` (ans_names over 15 ROWID/ID pairs). cwd `$S`. Exit 0. Run at 07:46:25Z. Output: `$S/probe-ans.out`.
- E6: `bash $S/probe-ca.sh`, a throwaway repo at `$S/repo` run through `scripts/dev-cycle.sh --check-answer` (P1 to P4), plus an appended P5 re-run. Exit 0. Run at 07:43:32Z. Output: `$S/probe-ca.out`.
- E7: `--check-answer Q-463..Q-469` with the branch's dev-cycle.sh in a no-checkout clone at `$S/clone`, main set to 3f64b5a6 and also to 069c1fe3. Exit 0. Run at about 07:45Z. Output: `$S/main-check.txt`.
- E8: a corpus scan of every `docs/human-author/answers-*` on 3f64b5a6 through ANSWERS_FILE_AWK, printing the non-`Q-` rows and the file count. cwd: the worktree. Exit 0. Run at 07:46:25Z. Output: `$S/corpus.out`.
- E9: `bats -f 'answer|answers' test/scripts/dev-cycle.bats`. Exit 0, 24/24 ok. Run at 07:44:42Z. Output: `$S/bats-dc-answer.txt`.
- E10: bash `time` of `--check-answer` for the 7 IDs, branch script against the 3f64b5a6 script, in `$S/clone`. Exit 0. Output: `$S/timing.txt`.

---

## Claim 1: "Task status: in-progress (research and plan written; tests next)" / "## What was built (filled in after implementation)" / "Actual context cost (post-implementation): __"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:6`, `:139`, `:183-185`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's status line and its two placeholders at HEAD; does not establish whether the build loop's process fills these in at a later step (the plan's step 4 says "then the brief's status line").
**Legibility-target:** for-author

The branch holds the tests (3ff17d51) and the implementation (553328f2), yet the doc still says `- **Task status**: in-progress (research and plan written; tests next)` (`:6`), `(filled in after implementation)` (`:185`) and `Actual context cost (post-implementation): __` (`:139`). Each of these describes the state before 3ff17d51. The "What exists" section describes main's code before the change (for example `:16` "rows 1 to 22"), which is correct as a record of the starting state.

**Evidence:** `docs/working/research-2026-12-15-answers-file-range-line.md:6`, `:139`, `:183-185`; `git log --oneline main..HEAD` (b472f351, 3ff17d51, 553328f2)

---

## Claim 2: "What exists" (answer_word / file_cleared "build-loop.sh 3053-3062"; callers; "None reads ANS_ROWS itself [observed: rg ANS_ROWS finds only the lib]")

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:14-19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the main-state descriptions, the callers (approval() `scripts/build-loop.sh:1994`, `scripts/lib/rubric-check.sh:333`, `scripts/lib/board-collect.sh:212`, `scripts/lib/board-answer.sh:233`, `scripts/approval-reask-scan.sh:297`) and file_cleared's span (`scripts/build-loop.sh:3052-3063`). It does not establish that the literal `rg ANS_ROWS` over the whole repo finds only the lib: it also hits six docs/reviews/*.md files. No code outside the lib reads ANS_ROWS.
**Legibility-target:** for-orchestrator-synthesis

Evidence: `check_answer "$1" > "$GATE_TMP/cy.fa"` (`scripts/build-loop.sh:3055`); board-collect turns a skip into `r="UNREADABLE $id (check_answer: $r)"` (`scripts/lib/board-collect.sh:221`); board-answer runs `*) nope "${r#skip }" ;;` (`scripts/lib/board-answer.sh:243`).

**Evidence:** `scripts/build-loop.sh:1994`, `scripts/build-loop.sh:3052-3063`, `scripts/lib/board-collect.sh:212-221`, `scripts/lib/board-answer.sh:233-243`, `scripts/approval-reask-scan.sh:297`

---

## Claim 3: Invariants (ANS_ROWS: "only the last field may be empty", "The new field ... is never empty"; main_file's `odd `/`unbalanced ` refusal; "Range rows start with a digit, the looks-like row with `~`"; mawk)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:23-28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row shapes ANSWERS_FILE_AWK emits and main_file's two refusal prefixes; does not establish anything about callers outside the lib.
**Legibility-target:** for-orchestrator-synthesis

E4 printed rows such as `463..469^I1^Ikeep^I$` and `~^I16^Inear^I$`. COMMIT is written as `"${csha[$p]:--}"` (`scripts/lib/dev-cycle-read.sh:1344`). main_file matches `odd\ *)` and `unbalanced\ *)`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1344`, `$S/probe-awk.out`

---

## Claim 4: "IDs are written `Q-%03d` (`questions.sh` next-id)"; "The queried ID's digits are stripped of zeros and capped at 6 before `10#` arithmetic; the range's own numbers are capped at 6 digits as written, in awk"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:40-41`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the next-id format and the two caps; does not establish anything about IDs written by hand.
**Legibility-target:** for-orchestrator-synthesis

`printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))` (`scripts/questions.sh:622`). For the caps, see Claims 21 and 33.

**Evidence:** `scripts/questions.sh:622`, `scripts/lib/dev-cycle-read.sh:1268`, `:1471-1473`

---

## Claim 5: "The entries Q-463 to Q-469 were opened 2026-12-14 and the answers file was committed 2026-12-14 [observed: ... commit 7b2d481c]"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Opened: fields on 3f64b5a6 and the file's first-parent history; does not establish when the owner actually typed the line.
**Legibility-target:** for-orchestrator-synthesis

`git log --first-parent ... -- docs/human-author/answers-12-14-26.txt` gives only `7b2d481c 2026-12-14 answers`. All seven headings on 3f64b5a6 carry `Opened:** 2026-12-14`.

**Evidence:** `docs/working/questions.md` @3f64b5a6, `docs/human-author/answers-12-14-26.txt:9` @3f64b5a6

---

## Claim 6: Limits table and "Against an entry that is already answered, a refused range line counts as a prose line does today (`unrecognized`)... (row 17)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:60-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plain-option set, the order rule (including `Q-463..9` read as span 9..463, order), the width of at most 20, more than 6 digits becoming a looks-like line, the presence rule, and the answered-entry case. It does not establish the table's "Why" rationale.
**Legibility-target:** for-orchestrator-synthesis

E4 output: `Q-463..9` gives `9..463 order`; `Q-1..20` gives keep, `Q-1..21` gives wide; `Q-1..1234567` gives `~ near`. E6 P1: answered Q-3 with `Q-2..3: [1] but`, then `Q-3: [1]`, printed `skip Q-3: ...answers-new.txt:1 reads unrecognized but ...:2 reads keep`.

**Evidence:** `$S/probe-awk.out`, `$S/probe-ca.out`

---

## Claim 7a: "Over the 31 answers files on the default branch"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:76`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of `docs/human-author/answers-*` entries on 3f64b5a6 (the doc's stated base) and on main 069c1fe3; does not establish what set the author counted.
**Legibility-target:** for-author

Both 3f64b5a6 and main hold 28 `answers-*` entries. E8 printed `answers files on 3f64b5a6: 28`, and `git ls-tree --name-only main docs/human-author/ | grep -c '^docs/human-author/answers-'` gives `28`. docs/human-author/ holds 37 files in all. Fix: say 28. This resembles the logged miscount patterns.

**Evidence:** `$S/corpus.out`

---

## Claim 7b: "...it matches no line (the one range line is the only line starting `Q-NNN` not followed by a colon)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every answers file on 3f64b5a6 run through the branch's ANSWERS_FILE_AWK; does not establish anything about future files.
**Legibility-target:** for-orchestrator-synthesis

E8's only non-`Q-` row was `docs/human-author/answers-12-14-26.txt 463..469	9	keep`, with no `~ near` row. A grep for `^(- )?Q-[0-9]+` not followed by `:` found only `answers-12-14-26.txt:9:Q-463..469: [1]`.

**Evidence:** `$S/corpus.out`

---

## Claim 8: "Both mean 'wait' to the cycle (`skip`: the record and the final message; `open`: the final message)... `board.sh answer` refuses to write an answer for an entry that reads `skip`"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's handling and board-answer; does not establish the board's listing behavior.
**Legibility-target:** for-orchestrator-synthesis

`- \`open\`: wait; the final message lists it with its brief. A \`skip\`: the record and the final message.` (`skills/dev-cycle/SKILL.md:1027-1028`). Re-dispatch is only for "anything but `open` and `skip`" (`:1029`). board-answer runs `*) nope "${r#skip }" ;;` (`scripts/lib/board-answer.sh:243`).

**Evidence:** `skills/dev-cycle/SKILL.md:1027-1030`, `scripts/lib/board-answer.sh:243`

---

## Claim 9: "Cost: one or two `git cat-file` calls per open entry a range reaches" / "a slower `--check-answer` (... measured negligible against the index build)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:114`, `:179`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers entry_at's loop over two files and a re-measurement on the real repo; does not establish that the author took a measurement (none is recorded).
**Legibility-target:** for-orchestrator-synthesis

`for f in docs/working/questions.md docs/working/questions-archive.md; do` (`scripts/lib/dev-cycle-read.sh:1480`), with a return 0 on the first hit. E10 timed 7 IDs: branch 1.34 s and 1.68 s, base 1.34 s and 2.08 s, a difference inside the noise.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1478-1485`, `$S/timing.txt`

---

## Claim 10: "`hooks/live-verify-gate.sh` lists none of the changed files (its `enforcement` and `host_tools` patterns are under `devcontainer-config/`)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:124` (also the 553328f2 Notes)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two regexes; does not establish what any other hook gates.
**Legibility-target:** for-orchestrator-synthesis

`enforcement='^devcontainer-config/(...)'` (`hooks/live-verify-gate.sh:116`) and `host_tools='^devcontainer-config/(...)'` (`:124`). No changed path is under devcontainer-config/.

**Evidence:** `hooks/live-verify-gate.sh:116`, `:124`

---

## Claim 11: Pre-mortem "Covered by" cells naming tests

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:164-177`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's named test against t20, t21 and the build-loop case (all pass, E1/E2). It does not establish coverage of the two halves named below, which no test pins.
**Legibility-target:** for-author

Rows 2 to 4 and 6 to 13 each match an assertion. Examples: `'- Q-007..Q-011: drop'`, Q-021/Q-022, `'Q-7..9, Q-11..12: [1]'`, `'Q-4..4: [1] but not Q-4'`, `notes.txt`, `Q-6..5`, `Q-30..50`, Q-008/Q-010, row 20, and the near loop. Two rows overstate:
- Row 1 names "a queried ID of 30 digits" but says only "Test: the 7-digit case". That test covers the range's digits. No test queries a long ID against a range. I ran it myself instead (E5: `1..999999 Q-99999999999999999999999999999 -> 1`, no error).
- Row 5 names "a code span". The tests cover mid-line prose (`'see Q-012..012: [1] above'`, `'see Q-7...9: [1]'`) and a fence. No test has a code span. A probe (E4 follow-up, the `` `Q-1..3: [1]` `` line) gave no row.

Precise version: "Test: the 7-digit range case (the long queried ID is untested)" and "Test: mid-line and fence".

**Evidence:** `test/scripts/dev-cycle.bats:1173-1277`, `$S/probe-ans.out`, `$S/bats-dc.txt`

---

## Claim 12: Test specification table (each case → expected → level)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:143-154`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed case being asserted in the three new cases; does not establish the "Level" labels beyond their running through `--check-answer` / `--cycle-diff`.
**Legibility-target:** for-orchestrator-synthesis

Each row maps to an assertion. One example: "an entry with its own line still reads it" maps to `done Q-10 from $F:8` while the near line stands (`test/scripts/dev-cycle.bats:1262-1266`). E1 and E2 pass.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1277`, `test/scripts/build-loop-orchestrator.bats:1242-1250`

---

## Claim 13a: "...while it stands every waiting entry with no other answer prints a `skip` naming it"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:216`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 25's conditions; does not establish board behavior.
**Legibility-target:** for-author

The rule applies only to an open entry with a real `Opened:` date, and only when the line's file is not passed over for that entry: `[[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"` (`scripts/lib/dev-cycle-read.sh:1538`). An entry with no `Opened:` date returns earlier (`:1519-1525`). E6 P2: with a near line in a file added 2026-10-12, Q-6 (Opened 2026-10-20) printed `open Q-6`. t21 pins an undated entry as `open Q-51`. The doc's own design section states both conditions (`:107`), but this owner-facing bullet drops them. Precise version: "every waiting entry opened on or before the file's last change, with no other answer".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1519-1525`, `:1536-1540`, `$S/probe-ca.out`

---

## Claim 13b: "The 2026-12-14 line (`docs/human-author/answers-12-14-26.txt:9`) will read as `keep` for whichever of Q-463 to Q-469 are still open: all seven were on the default branch at that file's commit (7b2d481c)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 3f64b5a6 (all open) and main 069c1fe3 (all now recorded keep, and printed `keep Q-46n`); does not establish later main states.
**Legibility-target:** for-orchestrator-synthesis

E7 at 3f64b5a6 printed `keep Q-463 from docs/human-author/answers-12-14-26.txt:9` through Q-469. 7b2d481c is the file's only first-parent change, so it is K. Each `### Q-46n` heading is present at 7b2d481c (count 1 each).

**Evidence:** `$S/main-check.txt`

---

## Claim 14: Rollback: "...an entry already closed from a range line turns into row 20's skip"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers row 20's code on main (unchanged by this branch); does not establish a revert was run.
**Legibility-target:** for-orchestrator-synthesis

After a revert, no row names the ID, so `cl` stays empty and `skip $a: its entry in $where records "$rec", but no line of that answers file ...` fires (`scripts/lib/dev-cycle-read.sh:1577-1578`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1561-1563`, `:1576-1579`

---

## Claim 15: dev-cycle.sh header: "...read with one plain option and nothing more, over at most 20 entries, for an entry that was on the default branch when the file was last changed; any other range line an open entry is in, and a line that only looks like a range while an open entry has no other answer, is a skip naming it."

**Location:** `scripts/dev-cycle.sh:89-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence against check_answer; does not establish the rest of the header.
**Legibility-target:** for-author

The read rules match (E1, E6 P3). "Any other range line an open entry is in ... is a skip" misses the window. A refused range in a file added before the entry opened and unchanged since is passed over: E6 P1 printed `open Q-4` for `Q-4..6: [4] hmm` in a 2026-10-11 file, with Q-4 opened 2026-10-20. The near-line clause misses the same window plus the undated-entry case (see Claim 13a). The sentence before it (`:86-88`) gives the window for single lines, so a reader can infer it. Precise version: "...any other range line an open entry is in, in a file its window reads, ...".

A side note on "for an entry that was on the default branch": the code tests for the entry's heading in a questions file at K by ANSWER_AWK. An entry present at K in a questions file that ANSWER_AWK refuses (a duplicate heading) is treated as absent (E6 P4).

**Evidence:** `scripts/dev-cycle.sh:86-94`, `scripts/lib/dev-cycle-read.sh:1538`, `:1542-1545`, `$S/probe-ca.out`

---

## Claim 16: ANSWERS_FILE_AWK comment: range grammar ("two dots, digits only, the colon right after B, each number at most 6 digits as written"), row "LO..HI<TAB>LINE<TAB>RESULT<TAB>", the lower first, RESULT order → wide → plain option → unrecognized, and what plain() accepts

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 36 probe lines under mawk 1.3.4 and the code at `:1257`, `:1266-1274`. It does not establish that plain() accepts `*`-wrapped options: it does not (`Q-1..3: *[1]*` gives unrecognized), which the comment does not claim.
**Legibility-target:** for-orchestrator-synthesis

E4 output: `Q-469..463` gives `463..469 order`; `Q-1..21` wide; `Q-1..20: [4]` unrecognized; `Q-1..3:  KEEP  ` keep; `Q-1..3: 2` drop; `Q-1..3: [1] x`, `Q-1..3: 1.` and `Q-1..3:` unrecognized; `Q-000001..2` (6 digits) gives `1..2 keep`; `Q-0000001..2` (7 digits) gives near. Order is tested before width: `if (b < a) ... else ... (b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")` (`:1270-1271`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1257`, `:1266-1274`, `$S/probe-awk.out`

---

## Claim 17: "a range's next line is never a HINT" / "Neither line is a bare 'Q-NNN:' line's HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1248`, `:1254`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pend being reset on range and near lines; does not establish the HINT rule for single lines (unchanged).
**Legibility-target:** for-orchestrator-synthesis

E4: bare `Q-5:` followed by a range line gives `Q-5 ... unrecognized^I$` (empty HINT). Bare `Q-6:` followed by a near line and then `[2]` gives an empty HINT, and `Q-1..3:` followed by `[2]` gives no hint. The code sets `pend = 0` in both branches (`:1269`, `:1275`).

**Evidence:** `$S/probe-awk.out`

---

## Claim 18: looks-like line: "~<TAB>LINE<TAB>near<TAB>": "Q-" and digits, optional blanks, then dots, hyphens, one en dash or one em dash, optional blanks, then a digit, "Q-" and a digit, or a colon, when it is not a range line (a third dot, a dash, blanks, no colon right after B, a number over 6 digits)

**Location:** `scripts/lib/dev-cycle-read.sh:1249-1253`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `:1275` and every example in t21. It does not establish the false-positive rate on non-answer prose. For example `Q-12.5 is the version` reads as near (E4 line 28), as the doc's stress test anticipates.
**Legibility-target:** for-orchestrator-synthesis

E4: `Q-1--3` and `Q-1 – 3` give near; two en dashes give nothing ("one en dash"); `Q-1..3 : [1]` and `Q-1.. 3: [1]` give near. `Q-1, Q-2: [1]` and `Q-1 to 3: [1]` give nothing (consistent with "A list ... is not seen", `:1455-1456`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1275`, `$S/probe-awk.out`

---

## Claim 19: ANS_ROWS comment: "ID<TAB>PATH<TAB>LINE<TAB>RESULT<TAB>DATE<TAB>CHANGED<TAB>COMMIT<TAB>HINT"; a range row "ID then its span", a looks-like row "~"; "COMMIT that commit's full id ('-' if there is none)"; "HINT is the only field that can be empty"

**Location:** `scripts/lib/dev-cycle-read.sh:1296-1301`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field order and value sources. It does not establish when "-" is reachable: csha is set whenever changed is (`--diff-filter=d` includes adds), so "-" looks unreachable in practice, and the claim is only conditional.
**Legibility-target:** for-orchestrator-synthesis

`ANS_ROWS+=("$id"$'\t'"$p"$'\t'"$l"$'\t'"$res"$'\t'"$d"$'\t'"${changed[$p]-$d}"$'\t'"${csha[$p]:--}"$'\t'"$t")` (`:1344`). The format is `--format='%x01%cs %H'` (`:1323`), split by `k="${d#* }"; d="${d%% *}"` (`:1326`). check_answer reads the fields in the same order (`:1535`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1321-1345`, `:1535`

---

## Claim 20: check_answer terms: "A range line ... is a file line for every ID whose number, leading zeros dropped, is in its span (ans_names), R its RESULT and K the commit...", "Against an answered entry (H not open) a range line whose R is order, wide or unrecognized has R unrecognized and no HINT, as a prose line has", "A near line ... is a file line for no ID"

**Location:** `scripts/lib/dev-cycle-read.sh:1368-1373`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main loop (`:1534-1570`) and the undated loop (`:1520-1523`); does not establish behavior in callers.
**Legibility-target:** for-orchestrator-synthesis

The code has `elif [[ -n "$why" ]]; then res=unrecognized; fi` (`:1559`). E6 P1 printed Q-3 `reads unrecognized but ... reads keep` and Q-2 `keep Q-2` (row 22). Near rows `continue` before ans_names (`:1536-1540`), and ans_names on `~` returns 1 (E5), so an undated open entry with only a near line stays open (t21 `open Q-51`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1519-1559`, `$S/probe-ca.out`, `$S/probe-ans.out`

---

## Claim 21: ordering sentence: "with four qualifiers ... rows 23 and 24 are checked with them, for each line after row 16 and before row 17; row 25 after the last line, then rows 19 and 20"

**Location:** `scripts/lib/dev-cycle-read.sh:1374-1378`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order inside check_answer from `:1534` to `:1581` (read whole); does not establish anything about rows 1 to 15.
**Legibility-target:** for-orchestrator-synthesis

In each loop pass the code checks row 16 (`:1542-1547`), then the range block (`:1548-1560`), then row 17 (`:1564-1565`) and row 18 (`:1567-1569`). After the loop come row 25 (`:1571-1573`), row 19 (`:1575`) and row 20 (`:1577-1579`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1534-1581`

---

## Claim 22: Row 23: condition and printed text "skip ID: P:L, a range line, WHY, so it is not read for ID" with the three WHYs; label t21

**Location:** `scripts/lib/dev-cycle-read.sh:1401`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers open entries in a window-read file; does not establish behavior for an entry passed over by the window (no skip there, by design).
**Legibility-target:** for-orchestrator-synthesis

`[[ -z "$why" ]] || { echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return; }` (`:1557`). The WHY strings at `:1552-1554` match the row text. t21 asserts all three (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1550-1557`, `$S/bats-dc.txt`

---

## Claim 23: Row 24: "...(commit K, its first 7 characters)..."; label t20

**Location:** `scripts/lib/dev-cycle-read.sh:1402`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep/drop/done ranges on open entries, an entry in the archive at K, and a duplicate heading at K. It does not establish the output when K is "-" (prints `commit -`; looks unreachable).
**Legibility-target:** for-orchestrator-synthesis

The code prints `(commit ${k:0:7})` (`:1558`). t20 asserts `commit $K` with `K="$(git rev-parse --short=7 HEAD~1)"`. E6: P3 (present at K) gave keep. P4 (duplicate Q-7 heading at K) gave `skip Q-7: ... (commit 91c2dec)`. P5 (entry only in questions-archive.md at K) gave `keep Q-7 from ...answers-r.txt:1`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1558`, `$S/probe-ca.out`

---

## Claim 24: Row 25: "H open, O set, no file line read (SRC unset), and a near line P:L, the first in a file not passed over (its D or C on or after O)" and its text; label t21

**Location:** `scripts/lib/dev-cycle-read.sh:1403`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the near-selection test and the post-loop print; does not establish board rendering.
**Legibility-target:** for-orchestrator-synthesis

`[[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"` (`:1538`), then `if [[ "$hit" == open && -z "$src" && -n "$near" ]]` (`:1571`). "O set" holds because undated open entries return at `:1519-1525`. In E6 P2 the dated Q-1 and Q-7 printed skip and Q-6 (opened after the file) printed open. t21's old-file case gives `open Q-9`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1519-1525`, `:1536-1540`, `:1571-1573`, `$S/probe-ca.out`

---

## Claim 25: Rows 12, 17, 18, 19, 20 and 22 as written still hold when the file line is a range line

**Location:** `scripts/lib/dev-cycle-read.sh:1390`, `:1395-1398`, `:1400`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row via the terms paragraph (a range is a file line, R as modified). It does not establish row 18 being reachable for a range: it is not, because a range has no HINT.
**Legibility-target:** for-orchestrator-synthesis

Results by row:
- Row 12: E6 P1 Q-5 printed `has no Opened: date ..., so ...answers-old.txt:1 is not read as its answer`.
- Row 17: t20 Q-008 and Q-465; P1 Q-3, where R is printed as `unrecognized`, as the terms say.
- Row 19: t20 Q-010.
- Row 20: t20 Q-463 and Q-464. A refused range gives `n=""` (`:1562`), so no closing match.
- Row 22: P1 Q-2 and t21 Q-8.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1559-1581`, `$S/probe-ca.out`, `$S/bats-dc.txt`

---

## Claim 26: Legend lines "t20 dev-cycle.bats --check-answer reads a range line in an owner's answers file" and "t21 ... --check-answer refuses a range line it cannot take"

**Location:** `scripts/lib/dev-cycle-read.sh:1427-1428`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each prefix starting exactly one @test title (the contract-table test); does not establish that labels list every test that touches a row.
**Legibility-target:** for-orchestrator-synthesis

The contract-table case passed in E1 (`ok 4 check_answer's contract table names only tests that exist`). The titles are at `test/scripts/dev-cycle.bats:1173` and `:1232`.

**Evidence:** `$S/bats-dc.txt`

---

## Claim 27: "Why" paragraph: the row 23/24/25 rationale, "Known limit: any later change of that file, to another line too, lets the range reach an entry filed before that change. A single line has no such rule.", "(t20 also pins rows 16, 17, 19 and 20 for a range line)", "A list ... or a worded range ... is not seen and reads as nothing, as before"

**Location:** `scripts/lib/dev-cycle-read.sh:1446-1456`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the known limit (t20's `a note` edit makes Q-022 read), single lines having no entry_at call, t20's row coverage (Q-021 row 16; Q-008 and Q-465 row 17; Q-010 row 19; Q-463 and Q-464 row 20), and list/worded lines (E4). It does not establish the design rationale.
**Legibility-target:** for-orchestrator-synthesis

entry_at is called only inside `if [[ "$id" == *..* ]]` (`:1548-1558`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1548-1558`, `test/scripts/dev-cycle.bats:1173-1230`, `$S/probe-awk.out`

---

## Claim 28: ans_names: "ID's digits lose their leading zeros (Q-007 is 7) and are compared only when 6 or fewer are left, so no value wraps or reads as octal; a longer one is in no span"

**Location:** `scripts/lib/dev-cycle-read.sh:1463-1467`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ROWID forms LO..HI, an exact ID and `~`. It does not establish that exact-ID rows match across zero padding: `Q-7` against `Q-007` returns 1, which is single-line behavior left unchanged.
**Legibility-target:** for-orchestrator-synthesis

E5 printed `7..11 Q-0000000000000000000009 -> 0`, `1..999999 Q-99999999999999999999999999999 -> 1` (no bash error; `&&` in `(( ))` short-circuits), `8..10 Q-008 -> 0`, `8..10 Q-09 -> 0` and `0..5 Q-000 -> 0`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1468-1474`, `$S/probe-ans.out`

---

## Claim 29: entry_at: "A file missing there, one that cannot be read or one ANSWER_AWK refuses (a fence, a duplicate heading) holds no entry"

**Location:** `scripts/lib/dev-cycle-read.sh:1475-1477`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the duplicate-heading case (executed) and the missing or unreadable file case (static: pipefail plus `|| continue`). It does not establish the fence case by execution, which is static: ANSWER_AWK prints `odd`, `unbalanced` or `quoted`, and none of these match the case at `:1482`.
**Legibility-target:** for-orchestrator-synthesis

The code is `r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk ...)" || continue` (`:1481`) followed by `case "$r" in open$'\n'*|keep$'\n'*|...) return 0` (`:1482`). E6 P4 printed a row-24 skip for the duplicate heading at K.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1478-1485`, `:1221-1226`, `$S/probe-ca.out`

---

## Claim 30: SKILL step 7: "prints the same `OPTION Q-NNN from PATH:LINE` for each (close and land each as above, citing the range's PATH:LINE). It is read only with one plain option and nothing after it, over at most 20 entries, B not below A, and for an entry that was on main when the file was last changed; ... never `unrecognized`, so a range re-dispatches nothing."

**Location:** `skills/dev-cycle/SKILL.md:1018-1022`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed form, the limits, `--file-answered` closing through file_cleared, and no `unrecognized ... from` for a range. It does not establish "on main" beyond "heading present in a questions file at K by ANSWER_AWK" (see the Claim 15 note).
**Legibility-target:** for-orchestrator-synthesis

The range sets src only when res is keep, drop or done for an open entry (`:1556-1558`), so `$fr $a from $src` with fr=unrecognized cannot come from a range. E2 shows the build-loop close citing `$A:2`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1548-1581`, `$S/bats-blo.txt`

---

## Claim 31: SKILL step 7: "otherwise each open entry it reaches prints a `skip` naming the line" / "While a file holds a line that only looks like a range ..., each open entry with no other answer prints a `skip` naming that line"

**Location:** `skills/dev-cycle/SKILL.md:1021-1024`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two "each open entry" quantifiers; does not establish the rest of the paragraph.
**Legibility-target:** for-author

Both quantifiers are wider than the code. A refused range in a file passed over for the entry (added and last changed before its `Opened:`) gives `open` (E6 P1 `open Q-4`). A near line gives a skip only for dated entries whose window holds its file: E6 P2 `open Q-6`, and t21 `open Q-51` for an undated entry. The code is `scripts/lib/dev-cycle-read.sh:1538` and `:1542-1545`. If "reaches" is read as "in its window", the first quantifier holds. The second has no such qualifier. Precise version: "each open entry with an `Opened:` date on or before the file's last change and no other answer".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1519-1545`, `$S/probe-ca.out`

---

## Claim 32: build-loop-orchestrator.bats case "--cycle-diff takes a --file-answered close of an entry a range line answers, citing the range's line; a refused range closes nothing"

**Location:** `test/scripts/build-loop-orchestrator.bats:1242-1250`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the title against the assertions: ok for Q-001 and Q-002 citing `:2`, a refuse for the wrong option, a refuse for the refused `Q-007..7: [1] or so`. It does not establish Q-007's entry state beyond what `fa` sets up.
**Legibility-target:** for-orchestrator-synthesis

E2 passes; E3 shows it red before 553328f2.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1242-1250`, `$S/bats-blo.txt`, `$S/red-blo.txt`

---

## Claim 33: t20's in-test comments ("the long end, a '- ' and leading zeros too", "a range past the last entry names no entry yet", "Q-021 opens a day after G was added: passed over. Q-022 ... the range does not reach it", "Q-021 meets the single line's rule", "(row 20)", "The range narrowed past Q-463, and Q-465's own line made another option; then the range made prose") and its title

**Location:** `test/scripts/dev-cycle.bats:1173-1230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against the assertion beneath it; does not establish untested shapes.
**Legibility-target:** for-orchestrator-synthesis

Each comment matches the expected output it precedes. E1 passes and E3 is red.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1230`, `$S/bats-dc.txt`

---

## Claim 34: t21's in-test comments ("21 entries; 20 are read", "each open entry with no other answer names it, whatever it meant", "an undated open entry stays open", "a dash before words, a fenced or mid-line copy", "passed over, as that file's lines are") and its title

**Location:** `test/scripts/dev-cycle.bats:1232-1277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against its assertions. It does not establish "each open entry" across several entries: the near loop queries only Q-9.
**Legibility-target:** for-orchestrator-synthesis

`Q-30..50` is 21 entries and wide; `Q-10..29` is 20 entries and done. The other comments match their assertions. E1 passes.

**Evidence:** `test/scripts/dev-cycle.bats:1232-1277`, `$S/bats-dc.txt`

---

## Claim 35: commit 3ff17d51: "Three cases, red until step 2"

**Location:** commit 3ff17d51 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases at 3ff17d51 failing on assertions (not setup); does not establish the rest of the suite at that commit.
**Legibility-target:** for-orchestrator-synthesis

E3 gave `not ok` for all three. The failures are output mismatches such as `open Q-463` and `--check-answer reads "open Q-001"`.

**Evidence:** `$S/red-dc.txt`, `$S/red-blo.txt`

---

## Claim 36: commit 553328f2: "Size: 256 code lines against main"

**Location:** commit 553328f2 (message body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers added plus deleted lines outside docs/ from `git diff --numstat 3f64b5a6 HEAD` (240 + 16 = 256). It does not establish the counting rule the cap uses: the figure includes SKILL.md and test lines.
**Legibility-target:** for-orchestrator-synthesis

numstat: dev-cycle.sh 6/0, dev-cycle-read.sh 111/15, SKILL.md 8/1, build-loop-orchestrator.bats 9/0, dev-cycle.bats 106/0.

**Evidence:** `git diff --numstat main...HEAD`

---

## Claim 37: commit 553328f2: "build-loop.sh is unchanged, since the --file-answered close goes through check_answer"; "No enforcement file is touched"

**Location:** commit 553328f2 (message body and Notes)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff's file list and file_cleared; does not establish other build-loop paths.
**Legibility-target:** for-orchestrator-synthesis

build-loop.sh is not in the diff. `file_cleared` runs `check_answer "$1" > "$GATE_TMP/cy.fa"` (`scripts/build-loop.sh:3055`). For enforcement files, see Claim 10.

**Evidence:** `scripts/build-loop.sh:3052-3063`

---

## Claim 38: commit b472f351 Notes: "the brief names the Opened: window alone, which cannot separate same-day cases"

**Location:** commit b472f351 (message Notes)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's criterion 2 on main; does not establish the brief's other criteria.
**Legibility-target:** for-orchestrator-synthesis

Brief criterion 2: "Everything a single answers-file line is subject to applies to each n unchanged: ... the entry's `Opened:` window...". The brief has no presence rule.

**Evidence:** `docs/working/briefs/2026-12-15-answers-file-range-line.md:17` @main

---

## Claim 39: commit 553328f2: "...for an entry that was in a questions file at the commit that last changed the answers file; each other case is a skip naming the line (rows 23 and 24 ...). A line that only looks like a range is a skip on each open entry with no other answer (row 25)."

**Location:** commit 553328f2 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the summary sentence; does not establish the rest of the message.
**Legibility-target:** for-author

"Each other case is a skip" holds only for open entries whose window reads the file. An answered entry meets a refused range as `unrecognized` (E6 P1 `keep Q-2`), and an entry passed over by the window prints `open` (E6 P1 `open Q-4`). Row 25 has the same window and undated-entry exceptions as Claim 31.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1519-1559`, `$S/probe-ca.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7a** (`docs/working/research-2026-12-15-answers-file-range-line.md:76`): says "31 answers files on the default branch"; there are 28 (3f64b5a6 and main). Change to 28.

### Stale
- **Claim 1** (`docs/working/research-2026-12-15-answers-file-range-line.md:6`, `:139`, `:183-185`): Task status still reads "in-progress (research and plan written; tests next)", and "What was built" and "Actual context cost" are still placeholders, although the tests and implementation are committed.

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-15-answers-file-range-line.md:164`, `:168`): pre-mortem rows 1 and 5 name families that no test covers (a long queried ID; a code span). Narrow the "Test:" text or add the cases.
- **Claim 13a** (`docs/working/research-2026-12-15-answers-file-range-line.md:216`): "every waiting entry with no other answer" should be qualified to dated entries whose window holds the file.
- **Claim 15** (`scripts/dev-cycle.sh:89-94`): "any other range line an open entry is in" and the near clause leave out the window and undated-entry exceptions.
- **Claim 31** (`skills/dev-cycle/SKILL.md:1021-1024`): same as Claim 15. An undated open entry, or one opened after the file's last change, prints `open`, not `skip`.
- **Claim 39** (commit 553328f2): "each other case is a skip" holds for open, window-read entries only.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, structured per the code-fact-check skill, returned in full as your final message, with a verdict for every checkable claim the branch adds or changes.
- Answered: yes
- Out of scope: I did not append to docs/reviews/hallucination-patterns.md: the brief forbids writes outside scratch, and the one Incorrect is a miscount, not a fabrication. Plan size estimates ("~110 lines", "~60 lines") and design rationale were skipped as estimates or opinion. The full bats suites were not run; only the answer-related dev-cycle cases (24/24) and the new and contract cases were.
- Escalate: the research doc's stale status and placeholders (Claim 1) and the wrong count (Claim 7a) need an author fix before merge. Also the window and undated-entry wording in the skill's step 7, dev-cycle.sh's header and the 553328f2 body (Claims 15, 31, 39).
