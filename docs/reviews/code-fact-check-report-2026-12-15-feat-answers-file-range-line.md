Commit: 1aa2088d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** whole branch `git diff main...HEAD` at 1aa2088d (review pass 3, the loop's final confirming pass): the code comments, contract table and printed text of `scripts/lib/dev-cycle-read.sh`, the `--check-answer` header of `scripts/dev-cycle.sh`, step 7 of `skills/dev-cycle/SKILL.md`, the comments of the new bats cases, `docs/working/research-2026-12-15-answers-file-range-line.md`, the rubric's Fixed cells and the bodies of 5af9ef61, c0a21abd and f9dab9e9.
**Checked:** 2026-12-15
**Total claims checked:** 18
**Summary:** 9 verified, 5 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable
**Commit:** 1aa2088d
**Replication:** k=3

Merged from the replicate reports beside this file (`-r1.md` 39 claims, `-r2.md` 47, `-r3.md` 40, all `Commit: 1aa2088d`), most severe verdict wins, annotations by union. Each claim that needs attention has its own section; the verified claims are merged here into nine clusters by the code they cover, and each replicate's own numbering is in its report. This replaces the pass-2 report (k=3, at c2a2d07c), which is in commit 3ac5bd13. The probe logs are in the replicates' scratch directories named in their reports.

---

## Claim 1: Row 20's cause names the range line and its reason when a refused range line for the ID is in the cited file

**Location:** `scripts/lib/dev-cycle-read.sh:1404`, `:1377-1378`, `:1580`, `:1600`; `docs/working/research-2026-12-15-answers-file-range-line.md:70`; commit 5af9ef61 message ("A single line's row 20 text is unchanged")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the condition under which `cw` replaces the default cause, for an entry closed from a range line and from a single line. Does not establish any wrong reading: every case still prints a skip.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`cw` is keyed on the cited file, not the cited line" · r1+r3: "a closing line citing a single line F:5 that was deleted, with an unrelated refused range F:1 spanning the ID, prints the range's reason, not 'deleted, changed, or the file gone'; so a single line's row-20 text changes in that case (brief criterion 6)" · r1+r3: "with two refused ranges in the cited file, the last one is named, not the one REC cites" · r3: "Escalate to the orchestrator: same class as A11; the text is owner-facing and the board, rubric check and re-ask scan carry it"

The code is `[[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"`, run for every refused range row that spans the ID in the cited file, so the last such row wins. Precise version: restrict `cw` to the range line REC cites, or say "any refused range line in that file".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1578-1581`, `:1599-1600`; r1 probe p2 (`fc-r1/logs/p2-row20.txt`); r3 probes P2a, P2b

---

## Claim 2: "(the range's row is met first)": why a line in another answers file does not lift row 24

**Location:** `scripts/lib/dev-cycle-read.sh:1458-1460`; `test/scripts/dev-cycle.bats:1207`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stated mechanism only. The conclusion (a line in another answers file does not lift row 24) is verified by all three replicates, for files sorting before and after the range's file. Comment-only: no printed text or behaviour is wrong.
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "ANS_ROWS is in tree order of paths; a file sorting before the range's file puts the entry's own row first, and row 24 still fires because rows 23 and 24 return for every range row reached" · r2: "a next-year file (`answers-1-5-27.txt`) sorts before `answers-12-14-26.txt`" · r2: "the test comment is accurate for its own files (answers-c.txt sorts after answers-b.txt)"

Precise version: "(row 24 is checked for every range line that reaches the entry, whatever another line reads)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1577`, `:1586-1587`; r2 probe E4 (`fc-r2/logs/probe-row24.txt`); r1 probe p1 (`fc-r1/logs/p1-row24.txt`)

---

## Claim 3: "1 line in 1,414 of the owner's answers files names another entry"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`, `:170`, `:306`; commit 5af9ef61 message; rubric row A10
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The 28 files and 1,414 lines are verified by all three. The count of lines naming another ID depends on the rule used.
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "four lines, not one, name a question ID other than at the start of their own answer line (Q-117; Q-155 and Q-121; Q-168 and Q-182; Q-165), three of them in table, bullet or wrapped prose" · r2+r3: "the one quoted line is right for sentence-start mentions; other mentions exist inside tables or lists" · r1: "a premise of design choice 4's S1 weighing; the verdict does not establish whether 4 would change the choice"

Most-severe-wins: r1's executed count (four lines) decides. r2 and r3 read the claim as counting notes under answer lines, where the one quoted line is the only mention; their reading is kept as an annotation. Precise version: "4 lines in 1,414 name another entry, none of them a note under an answer line".

**Evidence:** r1 `fc-r1/logs/p5-mentions.txt` (grep over the `docs/human-author/answers-*` blobs at main); `docs/working/research-2026-12-15-answers-file-range-line.md:154`

---

## Claim 4: "An exception or a correction is seen only there ... a correction in another shape ... not seen under a range"

**Location:** `scripts/lib/dev-cycle-read.sh:1467-1474`; `docs/working/research-2026-12-15-answers-file-range-line.md:251` (pre-mortem row 15)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Notes placed elsewhere and lists are verified as not seen. The sentence is too strong in both directions; each error fails toward a skip.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "a correctly shaped `Q-466: [2]` anywhere in a read file is seen (row 17)" · r1+r3: "`* Q-466: [2]`, `Q-466 : [2]`, `Q-466 - [2]` and `**Q-466: [2]**` on the range's next non-blank line refuse the range (noted); only `Q-0466: [2]` is unseen there" · r1: "'For the dev cycle' (:298) states the correction rule correctly"

Precise version: "an exception is seen only after the option or on the next non-blank line; a correction is seen as the entry's own `Q-NNN:` line or a looks-like line anywhere read; other shapes are not seen unless they sit on that next line, where they refuse the range".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1281`, `:1587`; r1 `fc-r1/logs/p9-corrections.txt`

---

## Claim 5: Pre-mortem row 6: a list starting with a single ID "is not seen and reads as nothing (row 13)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:242`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The line is read as nothing (prints open). The row cited is wrong for a dated entry.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "row 13 is the undated case; a dated open entry prints open by row 22"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1397`, `:1406`

---

## Claim 6: Research doc test-specification row: row 25 fires "on open entries with no other answer"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:225`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The Expected cell's condition only.
**Replicate verdicts:** r1=Stale · r2=— · r3=—  · single-replicate detection
**Replicate annotations:** r1: "since 7339d4d4 the condition is `-z "$own"`: an entry a range answers gets the skip too (t22's Q-10)"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1593-1595`; `test/scripts/dev-cycle.bats:1246-1301`

---

## Claim 7: Pre-mortem row 12: "Row 20, unchanged, keyed on path and ID"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:248`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Row 20's condition is unchanged and t21 covers it; its printed cause changed in 5af9ef61.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "precise version: 'Row 20, its condition unchanged; its cause names a refused range line'"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1580`, `:1585`, `:1599-1600`

---

## Claim 8: The research doc's single-line invariant: "What the reader prints for a single `Q-NNN:` line does not change"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:23`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Every pre-existing `--check-answer` (18) and `--cycle-diff` (17) case passes, and the single-line path through `own`, `rw`, `fw` and the `~` branch is unchanged. The one exception is Claim 1's row-20 cause.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "single-line output is unchanged unless the cited answers file also holds a refused range line spanning the ID (Claim 1)" · r2+r3: "the pre-existing cases pass unchanged"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`; r1 `fc-r1/logs/dev-cycle-check-answer.txt`, `fc-r1/logs/orch-cycle-diff.txt`

---

## Claim 9: The range and looks-like grammar in ANSWERS_FILE_AWK's comment and the Limits table

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1256`; `docs/working/research-2026-12-15-answers-file-range-line.md:61-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The range regex, the 6-digit cap, order before wide before option, noted on the next non-blank line (fence lines included, CR endings stripped), the looks-like shapes (dots, hyphens, en/em dash, `Q9`, over 6 digits, no colon after B).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/lib/dev-cycle-read.sh:1258-1282`

---

## Claim 10: answers_index's ANS_ROWS format, its COMMIT field and the "\001DATE SHA" token

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1340`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** COMMIT is the newest first-parent commit of any status but a delete for the file, `-` when none.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/lib/dev-cycle-read.sh:1320-1350`

---

## Claim 11: ans_names: leading zeros dropped, compared only at 6 digits or fewer, no wrap or octal

**Location:** `scripts/lib/dev-cycle-read.sh:1481-1492`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Includes the test's claim that `Q-18446744073709551617` wraps to 1 in shell arithmetic (the t22 assertion fails with the cap removed).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`; `test/scripts/dev-cycle.bats:1286-1294`

---

## Claim 12: entry_at: a missing, unreadable or refused questions file holds no entry

**Location:** `scripts/lib/dev-cycle-read.sh:1493-1505`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** ANSWER_AWK's refusal lines (`odd `, `unbalanced `, duplicate heading) do not match the `case` patterns.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "a renumbered ID could pass (rubric C14, acknowledged)"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1496-1505`

---

## Claim 13: The contract table's terms, placement sentence and rows 12, 16, 17, 19, 23, 24, 25 (conditions, printed text, test columns)

**Location:** `scripts/lib/dev-cycle-read.sh:1364-1410`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each echo matches its row verbatim; t21 and t22 pin each row they are cited for.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`; `test/scripts/dev-cycle.bats:1173-1311`

---

## Claim 14: Row 24's printed remedy (both halves) and the stated known limits (a later edit of the file, a merge as K, a wrong number in a well-formed range)

**Location:** `scripts/lib/dev-cycle-read.sh:1408`, `:1449-1466`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The entry's line in the range's file lifts the skip with the range's option, and with another option once the entry is out of the range; a line in another file does not.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1577`; `test/scripts/dev-cycle.bats:1201-1219`

---

## Claim 15: The `--check-answer` header of scripts/dev-cycle.sh and SKILL step 7's range paragraph

**Location:** `scripts/dev-cycle.sh:89-95`; `skills/dev-cycle/SKILL.md:1026-1034`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each listed limit, "never unrecognized", and the close of a range-answered entry through `--cycle-diff --file-answered` (build-loop.sh's `file_cleared` and QDIFF_AWK's `fileclosed` accept a close citing a range line).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/build-loop.sh:3053-3062`; `test/scripts/build-loop-orchestrator.bats:1268-1275`

---

## Claim 16: Research doc premises and records other than Claims 3 to 8 (counts of answer lines with text under them, 28 files, Rollback, "What was built", "For the dev cycle", the pre-mortem's other Covered cells)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`, `:229`, `:236-253`, `:258-265`, `:290-300`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** 70 of 169 answer lines with text under them; `confine-tests.sh --probe` exits 3 here; the 2026-12-14 line reads keep for all seven entries.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Rollback's re-close needs a cited file the window does not pass over"

**Evidence:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`

---

## Claim 17: The commit bodies of 5af9ef61, c0a21abd and f9dab9e9 (tests "607 ok", "the two changed cases fail against the lib as reviewed", "Size: 337")

**Location:** commit 5af9ef61 message; commit c0a21abd message; commit f9dab9e9 message
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** r1 and r3 reconstructed the 607 tally from the sixteen named suites; r2 could not identify pass 1's eleven files.
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified
**Replicate annotations:** r1+r3: "607 reproduced over the sixteen named suites" · r2: "the eleven files of pass 1 are not listed in any body"

Most-severe-wins gives Unverifiable (r2 could not name pass 1's eleven files); r1 and r3 executed the count over the sixteen suites the body names and reproduced 607, kept as annotations.

**Evidence:** r3 `fc-r3/logs/` bats plan lines; `scripts/lib/dev-cycle-read.sh:1486-1492`

---

## Claim 18: The rubric's ✅ Fixed cells each name a commit that makes the stated change

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:22-79`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each Fixed cell's commit was diffed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:22`

---

## Claims Requiring Attention

### Incorrect
- Claim 2: "the range's row is met first" (`scripts/lib/dev-cycle-read.sh:1458-1460`, `test/scripts/dev-cycle.bats:1207`): comment-only; row 24 fires for every range row reached, whatever another file holds.
- Claim 3: "1 line in 1,414" (`docs/working/research-2026-12-15-answers-file-range-line.md:154`): r1 counts 4 lines in 1,414 naming another ID (r2 and r3: Mostly accurate).

### Stale
- Claim 6: the research doc's test-specification row still says "with no other answer" for row 25.

### Mostly Accurate
- Claim 1: row 20's cause is keyed on the cited file, not the cited line (a deleted single line can be reported as a refused range; two ranges name the last).
- Claim 4: the "seen only there" sentence in the Why comment and pre-mortem row 15.
- Claim 5: pre-mortem row 6 cites row 13 for a dated entry (row 22).
- Claim 7: pre-mortem row 12 says "Row 20, unchanged".
- Claim 8: the single-line invariant holds except for Claim 1's case.

### Unverifiable
- Claim 17: 5af9ef61's "607 ok" (r2 could not name pass 1's eleven suites; r1 and r3 reproduced the tally).

## Escalations

- `scripts/lib/dev-cycle-read.sh:1580` (Claim 1), raised by r3 to the orchestrator, with the same evidence in r1 and r2: row 20's cause keyed on the cited file. Addressee: orchestrator; actioned in the rubric (row A19).

## Verdict stability

18 clusters. All reporting replicates agreed on 12. Disagreed on 6: Claim 2 (r1=Mostly accurate (compound), r2=Incorrect, r3=Incorrect), Claim 3 (r1=Incorrect, r2=Mostly accurate, r3=Mostly accurate), Claim 6 (r1 only), Claim 7 (r3 only), Claim 8 (r1=Mostly accurate, r2=Verified, r3=Verified), Claim 17 (r1=Verified, r2=Unverifiable, r3=Verified). Agreement rate: 12 of 18 (67%), with two clusters single-replicate detections. Pass 2's rate was 27 of 35.
