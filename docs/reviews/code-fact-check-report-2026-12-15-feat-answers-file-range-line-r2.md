Commit: 1aa2088d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch `feat/answers-file-range-line`)
**Scope:** full branch `git diff main...HEAD` (merge base afaef4f2; local `main` has since moved to cd05da1f, merge base unchanged). In scope: code comments, the `check_answer` contract table and printed text in `scripts/lib/dev-cycle-read.sh`, the `--check-answer` header in `scripts/dev-cycle.sh`, `skills/dev-cycle/SKILL.md` step 7, the new bats cases, `docs/working/research-2026-12-15-answers-file-range-line.md`, the rubric's ✅ Fixed cells, and the bodies of commits 5af9ef61, c0a21abd and f9dab9e9.
**Checked:** 2026-12-15
**Total claims checked:** 47
**Summary:** 40 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`): I read it and compared each claim with its entries. One claim falls in a logged class: Claim 40 is a test tally in a commit message (the "All 85 tests", "mode1-equiv 33" and "2481 ok" entries). Its arithmetic is consistent with the files I could count, so nothing matched a logged fabrication. No new fabrication was found, so nothing would be appended, and the brief forbids repository writes in any case.

## Execution log

Each executed run was hermetic: throwaway repos under the scratch directory, or read-only git reads of the real repo. Captured output is in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/` (written there and not under `docs/reviews/execution-logs/`, because this run may not write to the repository). The probe helpers are in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/lib.sh` and mirror the bats `setup`, `af_entries` and `af_commit` helpers. No process is left running.

| ID | Command | cwd | Exit | Time (UTC) | Output file |
|---|---|---|---|---|---|
| E1 | `bats -f '[-]-check-answer' test/scripts/dev-cycle.bats` | worktree | 0 (1..15, all ok, t21 = ok 10, t22 = ok 11) | 2026-12-15T18:45:44Z | `.../fc-r2/logs/bats-dc-check-answer.txt` |
| E2 | `bats -f '[-]-cycle-diff' test/scripts/build-loop-orchestrator.bats` | worktree | 0 (1..17, all ok, the range case = ok 12) | 18:45:44Z to 18:46:30Z | `.../fc-r2/logs/bats-blo-cycle-diff.txt` |
| E3 | `bats -f "check_answer's contract table" test/scripts/dev-cycle.bats` | worktree | 0 (1..1) | 18:45:25Z | `.../fc-r2/logs/bats-contract.txt` |
| E4 | row 24 probe (another file sorting before and after the range's file; the remedy) | `.../fc-r2/p-row24` | 0 | 18:48:49Z | `.../fc-r2/logs/probe-row24.txt` |
| E5 | row 20 cause probes (a), (a2), (b), (c), (d) | `.../fc-r2/p-row20` | 0 | 18:49:06Z | `.../fc-r2/logs/probe-row20.txt` |
| E6 | awk shape probes (c2 row 20, CRLF, fence, bare, near after range, lists, 20/21 wide, digits, case) | `.../fc-r2/p-misc` | 0 | 18:49:28Z | `.../fc-r2/logs/probe-misc.txt` |
| E7 | `$((10#18446744073709551617))`; near window; entry_at refusals; K is a merge | `.../fc-r2/p-near`, `p-near2` | 0 | 18:49:40Z, 18:49:50Z | `.../fc-r2/logs/probe-near.txt`, `.../fc-r2/logs/probe-near2.txt` |
| E8 | 5af9ef61's t21 and t22 against c2a2d07c's lib (`git archive 5af9ef61`, lib swapped) | `.../fc-r2/tree5af` | 1 (both not ok) | 18:49:57Z | `.../fc-r2/logs/bats-5af-tests-c2a-lib.txt` |
| E9 | HEAD's t22 with `${#n} <= 6 &&` removed from `ans_names` | `.../fc-r2/treeHEADnocap` | 1 (not ok, on the 20-digit ID) | about 18:50Z (between E8 and E10) | `.../fc-r2/logs/bats-head-nocap-t22.txt` |
| E10 | `dev-cycle.sh --check-answer Q-001..Q-485` on the real repo (main cd05da1f) with afaef4f2's scripts, then HEAD's, then `diff` | worktree (git reads only) | 0 and 0, outputs identical (486 lines each) | 18:51:26Z | `.../fc-r2/logs/realrepo-base.txt`, `.../fc-r2/logs/realrepo-head.txt` |
| E11 | corpus counts over main's 28 `docs/human-author/answers-*` | `.../fc-r2/corpus/main` | 0 | 18:54:43Z, 18:54:55Z | `.../fc-r2/logs/corpus-counts.txt`, `.../fc-r2/logs/under-counts.txt` |
| E12 | real repo: `--check-answer Q-463..Q-469`, headings at 7b2d481c, lines 9-11 of answers-12-14-26.txt | worktree | 0 | 18:54:43Z | `.../fc-r2/logs/realrepo-463.txt` |
| E13 | `git diff --numstat $(git merge-base C afaef4f2) C`, outside docs/ | worktree | 0 | 18:54:44Z | `.../fc-r2/logs/size.txt` |
| E14 | `bats --count` per file in the 5af9ef61 tree | `.../fc-r2/tree5af` | 0 | 18:54:44Z | `.../fc-r2/logs/test-counts-5af.txt` |
| E15 | `bash scripts/confine-tests.sh --probe` | worktree | 3 | 18:53:19Z | `.../fc-r2/logs/confine-probe.txt` |
| E16 | single line vs range, with a correction in another shape under it | `.../fc-r2/p-dc4` | 0 | 18:53:31Z | `.../fc-r2/logs/probe-dc4.txt` |

(`...` = `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line`)

One brief correction: the brief's `bats -f -- '--check-answer'` form fails on Bats 1.8.2 ("Bad command line option"). E1 and E2 use `-f '[-]-check-answer'` instead.

---

## Claim 1: "✅ Fixed (COMMIT)" status cells (R1, A1, A2, A4–A9, A11–A16, A18, C1, C2, C4–C8, C13, C15)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:21-89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether each cited commit's diff adds the change its cell names. Does not establish that each fix is correct beyond that; the claims below do that for the current code.
**Legibility-target:** for-orchestrator-synthesis

Each fix text is in the cited commit's added lines. In 7339d4d4: `noted` (A1), `own=1` (A2), `rw=" (a range line that` (A5), the `uniq -d` legend check and `t21  dev-cycle.bats` (A4), "when the file is read for" and "no `Q-NNN:` line of its own" (A6, A7), "Over the 28 answers files" (A8), "Task status" and "What was built" (A9), `` `Q-7...9: [1]` `` and a 20-digit ID `Q-99999999999999999999` (C1, first half), "has the merge as K" (C4), "its own string" (C5), "t5 t8 t21" and Q-51 (C6), "per number" (C7). In 5af9ef61: `add $a: [N] to that answers file` and `take $a out of the range` (R1, C8), `cw=` (A11), "B not below A" and "on main when the file" in the header (A6, A12), "opened on or before the file" (A13), `\001DATE SHA` (A14), `no line of $a's own` (A15), the Rollback line (A18), "wraps to 1" (C1, second half), `(Q-?)?` (C13), "not counting the range line" (C15). In c0a21abd: rows R1 and A10–A18 added, and C1, C8 and A6 rewritten (A16, "this revision"). (paraphrased — no quote available because the evidence is 33 grep counts over `git show` added lines, one per pattern.)

**Evidence:** `git show 7339d4d4`, `git show 5af9ef61`, `git show c0a21abd` (added lines grepped per pattern)

---

## Claim 2: "`file_cleared` rebuilds the closing line … Neither parses an answers file, so a range answer reaches them as an ordinary `keep Q-NNN from PATH:LINE` [observed: `file_cleared`, build-loop.sh 3053-3062]"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `file_cleared` taking a range-sourced `check_answer` line and refusing a refused range's skip. Does not establish `QDIFF_AWK`'s other close shapes, which this branch did not change.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:3052-3062
file_cleared() {
  local raw r n
  check_answer "$1" > "$GATE_TMP/cy.fa"; raw="$(< "$GATE_TMP/cy.fa")"
  r="$(answer_word "$raw" "$1")"
  ...
  r="$1: [$n] (from ${raw#"$r from "})"
  [[ "$3" == "$r" ]] || { echo "refuse ...
```
(excerpt elides comment lines 3054 and 3057-3060 of the function, which ends at 3062 — read.) The function starts at 3052, one line before the doc's 3053. The doc's range covers the body. E2's ok 12 (`build-loop-orchestrator.bats:1268`) closes Q-001 and Q-002 citing `$A:2`, the range line, and refuses Q-007's refused range.

**Evidence:** `scripts/build-loop.sh:3047-3062`, `test/scripts/build-loop-orchestrator.bats:1268-1276`, E2

---

## Claim 3: "Order | B at or above A | `Q-469..463` and `Q-463..9` are refused for the entries between the two numbers"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order check coming before the width check and the stored span. Does not establish behaviour for entries outside the span, which never match.
**Legibility-target:** for-orchestrator-synthesis

`if (b < a) rows[++nrows] = b ".." a "\t" NR "\torder"` (`scripts/lib/dev-cycle-read.sh:1273`) runs before the width test, so `Q-463..9` becomes span `9..463` with `order`. Row 23 then prints its skip for every open entry in that span (`dev-cycle-read.sh:1576`). t22 pins `Q-6..5` for both Q-5 and Q-6.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1276`, `scripts/lib/dev-cycle-read.sh:1566-1577`, `test/scripts/dev-cycle.bats:1251-1262`

---

## Claim 4: "Digits | at most 6 per number, as written | … A longer number is treated as a line that only looks like a range"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 7-digit numbers, and 6 digits padded with a zero, on both ends. Does not establish anything for numbers of 6 or fewer digits beyond the span test.
**Legibility-target:** for-orchestrator-synthesis

`if (length(a) <= 6 && length(b) <= 6) {` (`dev-cycle-read.sh:1271`). When it fails, control falls through to the near test at :1278. t22 loops `'Q-7..1000000: [1]'` and `'Q-0000007..9: [1]'` and asserts row 25 for both (E1). In E6, `Q-000007..8: [1]` (6 characters) reads `keep Q-7` and `Q-7..999999: [1]` reads `wide`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1278`, `test/scripts/dev-cycle.bats:1272-1276`, E1, E6

---

## Claim 5: "70 of the 169 answer lines in the default branch's answers files have text directly under them, 2 more after a blank line (not counting the range line itself …)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts over main's 28 answers files (identical at 069c1fe3, 3f64b5a6, afaef4f2 and cd05da1f), fenced lines excluded. Does not establish the doc's own awk, which is not recorded.
**Legibility-target:** for-orchestrator-synthesis

E11 prints `answer lines 169 text directly under 70 text after blank line(s), range line not counted 2`.

**Evidence:** E11 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/under-counts.txt`)

---

## Claim 6: "An entry closed from a range line that is refused later (a note put under it, say) meets row 20's skip, which names the range line and the reason in place of 'deleted, changed, or the file gone'"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:70`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what row 20's parenthesis prints for an answered entry whose recorded close cites an answers file. Does not establish rows 17 and 19, which can fire first.
**Legibility-target:** for-author

The doc's own case is right: t21's note under the range prints `($F:3, a range line, is followed by a line of text …)` (E1). The code, though, keys on *any* refused range for the ID in the cited file, not on the cited line, and keeps the last one:

```bash
# scripts/lib/dev-cycle-read.sh:1578-1580
      elif [[ -n "$why" ]]; then
        res=unrecognized; rw=" (a range line that $why)"
        [[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"  # row 20's cause
```
(excerpt ends :1580; enclosing check_answer() continues to :1604 — read.) E5 and E6 show three cases where the printed line is not the cited one:
- (a2) The cited single line `Q-5: [1]` at :3 was deleted, and a refused range `Q-4..9: hold these` at :5 remains. Output: `… reads that option for Q-5 now (docs/human-author/answers-x.txt:5, a range line, answers with something other than …)`. The deletion goes unmentioned.
- (b) The cited range line :1 was deleted, and another refused range is at :5. The cause names :5.
- (c2) The cited range :1 is refused by a note (`noted`), and a later range at :4 is refused for prose. The cause names :4 and "answers with something other than one plain option", not :1 and "is followed by a line of text".

The table's own wording at `dev-cycle-read.sh:1404`, "with a refused range line for ID in that file", matches the code (Claim 26). A precise version of this sentence would say the skip names *a* refused range line for the ID in that file, the last one, which may not be the cited line. The skip still fails closed, and editing the named line also clears it, because row 20 keys on path and option.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1566-1600`, E5 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/probe-row20.txt`), E6 (`.../fc-r2/logs/probe-misc.txt`, case c2), E1

---

## Claim 7: "Over the 28 answers files on the default branch it matches no line (the one range line is the only line starting `Q-NNN` not followed by a colon)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the near regex at `dev-cycle-read.sh:1278` over main's 28 files, with the "- " and CR stripping. Does not establish fence handling, since a fenced match would not be read anyway.
**Legibility-target:** for-orchestrator-synthesis

E11 reports `files 28` and an empty "near-detector matches" list. A grep for `^(- )?Q-[0-9]+[^0-9:]` over the same files finds only `Q-463..469: [1]`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`, E11 (`.../fc-r2/logs/corpus-counts.txt`)

---

## Claim 8: "[observed: awk over the 28 … files …, 1,414 lines] one line names a question ID anywhere but at the start of its own answer line (`See Q-117; …`)" (repeated as "1 line in 1,414" in design choice 4, "Not done here" and 5af9ef61's body)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count and the count of lines naming an ID. Does not establish whether fenced lines matter for design choice 4; they are never read, so the conclusion stands.
**Legibility-target:** for-author

The total is right: `awk records 1414` (E11, 16 files lack a final newline, so `wc -l` gives 1,398). Four lines name an ID other than at the start of their own answer line: `answers-10-12-26.txt:11` (`See Q-117; …`), `answers-11-20-26.txt:188` (`… (Q-155, Q-121) …`), `answers-11-20-26.txt:227` (`… Split to Q-168 and Q-182 …`) and `answers-11-3-2026.txt:7` (`… Q-165 [1]). Run it on the`). The last three are inside code fences. The precise statement is "one line outside fences" (1 in 1,414 read lines). The decision's premise holds.

**Evidence:** E11 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/corpus-counts.txt`)

---

## Claim 9: "under a single line's answer the same shapes are equally unseen: `Q-466: [1]` followed by `* Q-466: [2]`, `Q-466 : [2]` or `Q-0466: [2]` prints `keep Q-466 from …:1`, and so does a note above it"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the single-line case. Does not establish the range case, where two of the three shapes directly under the range do refuse it (Claim 33).
**Legibility-target:** for-orchestrator-synthesis

E16 prints `single + * Q-466: [2] => keep Q-466 from …:1`, the same for `Q-466 : [2]` and `Q-0466: [2]`, and `note above single => keep Q-466 from …:2`.

**Evidence:** E16 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/probe-dc4.txt`)

---

## Claim 10: "Rollback: … an entry already closed from a range line turns into row 20's skip …, which the owner clears by adding a single line for it, with the same option, to the answers file the entry cites."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers row 20 on main's code: it keys on path and option, and the line number is free. Does not establish a revert run end to end; this was not executed.
**Legibility-target:** for-orchestrator-synthesis

Main's row 20 match is `if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x=…; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi`, the same line at `dev-cycle-read.sh:1585` on the branch. Any line of that file reading option N sets `cl`. After a revert, a range line yields no row (main's awk matches only `^Q-[0123456789]+:`), so `cl` stays empty and row 20 fires.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1583-1585`, `scripts/lib/dev-cycle-read.sh:1598-1601`, `git show afaef4f2:scripts/lib/dev-cycle-read.sh` (ANSWERS_FILE_AWK)

---

## Claim 11: Pre-mortem row 1: "Tests: the 7-digit range, and a 20-digit queried ID that wraps to 1 in shell arithmetic while a range spans Q-1 (the test fails without the cap). Covered."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:237`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the queried-ID cap in `ans_names` and the 7-digit range case. Does not establish a 30-digit ID, which the row's family names; the same cap covers it.
**Legibility-target:** for-orchestrator-synthesis

`$((10#18446744073709551617))` prints `1` (E7). With `${#n} <= 6 &&` removed, t22 fails with `skip Q-18446744073709551617: …answers-10-12-26.txt:1, a range line, …` where the test expects `open` (E9). Strictly, that ID has 20 digits and 2^64+1 wraps to 1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`, `test/scripts/dev-cycle.bats:1293-1303`, E7, E9 (`.../fc-r2/logs/bats-head-nocap-t22.txt`)

---

## Claim 12: Pre-mortem row 6: "A list that starts with a single ID (`Q-1, Q-5..7: [1]`) is not seen and reads as nothing (row 13)."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:242`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a list line yields and which table row prints the result. Does not establish anything about lists inside fences.
**Legibility-target:** for-author

The behaviour is right: E6 shows `Q-7, Q-8: [1] => open Q-7`. The row cited is wrong for a dated entry. Row 13 is `H open, O none, no file line …` (`dev-cycle-read.sh:1397`). A dated open entry with no file line falls to row 22, the final `echo "$hit $a"` (`dev-cycle-read.sh:1603`). The parenthesis should read "(rows 13 and 22)", or just "(prints `open`)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1396-1406`, `scripts/lib/dev-cycle-read.sh:1537-1543`, `scripts/lib/dev-cycle-read.sh:1602-1603`, E6

---

## Claim 13: Pre-mortem "Covered" cells for rows 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13 and 15 (each names a test)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:238-251`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named test assertion exists and passes at HEAD. Does not establish row 16 (marked not covered) or the stated limits in rows 7, 13 and 15, which are limits, not coverage.
**Legibility-target:** for-orchestrator-synthesis

Each cell points to a passing assertion (E1):
- 2: `- Q-007..Q-011: drop` against Q-007, Q-008, Q-011 (t21).
- 3: Q-021 `open` (t21).
- 4: Q-022 row 24 (t21).
- 5: `see Q-7...9: [1]`, the fenced copy and `` `Q-7...9: [1]` `` all give `open Q-9`, and so do `see Q-012..012`, a fenced range and `notes.txt` (t21, t22).
- 7: `Q-4..4: [1] but not Q-4` and `except Q-9, hold that one` (t22).
- 8: Q-1 and Q-2 skips (t22).
- 9: `notes.txt` (t21).
- 10: Q-5, Q-6, Q-30, Q-50 (t22).
- 11: Q-008 and Q-010 (t21).
- 12: the narrowed range and the prose range (t21).
- 13: `Q-7..Q9: [1]` (t22).
- 15: `Q-9.: [2]` under `Q-9..9: [1]` (t22).

(paraphrased — no quote available because the evidence is twelve assertions spread over two test bodies, `dev-cycle.bats:1173-1243` and `:1246-1309`.)

**Evidence:** `test/scripts/dev-cycle.bats:1173-1309`, E1

---

## Claim 14: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:265`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe in this sandbox now. Does not establish the build loop's own run, which happened at an earlier time.
**Legibility-target:** for-orchestrator-synthesis

E15 exits 3, and its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** E15 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/confine-probe.txt`)

---

## Claim 15: "For the dev cycle" bullets 1 to 5 (the option alone, nothing under it; refused when wide, backwards or reaching a later entry, the remedy in the same file; a looks-like line skips every waiting entry opened on or before the file's last change with no `Q-NNN:` line of its own, shown as `UNREADABLE Q-NNN (check_answer: ...)` on the board; a note after a close; exceptions seen only after the option or on the next non-blank line)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:294-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet's statement about reader behaviour. Does not establish the board's rendering beyond its documented `UNREADABLE ID (check_answer: ...)` form; board.sh was not run.
**Legibility-target:** for-orchestrator-synthesis

- Bullet 1: t22 and E6 (`Q-7..8: [1].` and `1.` are refused).
- Bullet 2: E4. A line in another answers file leaves the skip, whichever way the file names sort; the line in the same file reads.
- Bullet 3: E7 (a near line in a file with D before O and C on or after O names Q-9; one with both before O does not; an undated Q-51 stays `open`).
- Board form: `#                              UNREADABLE ID (check_answer: ...)` (`scripts/lib/board-collect.sh:30`).
- Bullet 4: t21's `thanks, merged` (E1).
- Bullet 5: E16, plus Claim 33's caveat on "a correction in another shape".

**Evidence:** `scripts/lib/board-collect.sh:30`, E1, E4, E6, E7, E16

---

## Claim 16: "The 2026-12-14 line (`docs/human-author/answers-12-14-26.txt:9`) will read as `keep` for whichever of Q-463 to Q-469 are still open: all seven were on the default branch at that file's commit (7b2d481c)."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:300`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line's position, its last-change commit, the presence of the seven headings at that commit, and that the next non-blank line is an answer line (so not `noted`). Does not establish an open-entry read on the real repo: all seven are now closed in session (`Q-463: [1]` recorded) and read `keep Q-463` and so on from their entries.
**Legibility-target:** for-orchestrator-synthesis

E12 output:
- Line 9 is `Q-463..469: [1]`, followed by a blank line and `Q-470: [1]`.
- `git log --first-parent main -- …answers-12-14-26.txt` returns only `7b2d481c 2026-12-14`.
- Each of Q-463 to Q-469 has one heading at 7b2d481c.
- `--check-answer Q-463..Q-469` prints `keep` for each (main cd05da1f).

**Evidence:** E12 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/realrepo-463.txt`)

---

## Claim 17: `--check-answer` header: "A range line there, "Q-A..B: [N]" (or "Q-A..Q-B: [N]"), is that line for each entry numbered A to B, read only within limits (one plain option and no text after or under it, B not below A, at most 20 entries, and only for an entry on main when the file last changed); a range line outside them, and a line that only looks like a range, is a skip naming it for an open entry (check_answer's rows 23 to 25 say when)."

**Location:** `scripts/dev-cycle.sh:89-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed limit and that refusals are open-entry skips. Rows 23 to 25 qualify the "when" (window, undated entries, own line). Does not establish the 6-digit limit, which the header leaves to "a line that only looks like a range". That reading is correct (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

The limits map to `plain(r)` and `noted` (`dev-cycle-read.sh:1259-1279`), `order` and `wide` (:1273-1274), and `entry_at "$k"` (:1577). Refusals print only under `if [[ "$hit" == open ]]` (:1575) and row 25's `[[ "$hit" == open && -z "$own" && -n "$near" ]]` (:1593). Each is pinned by E1.

**Evidence:** `scripts/dev-cycle.sh:89-95`, `scripts/lib/dev-cycle-read.sh:1258-1286`, `scripts/lib/dev-cycle-read.sh:1566-1595`, E1

---

## Claim 18: ANSWERS_FILE_AWK range row: "RESULT: order when B is below A; else wide when it spans more than 20 entries; else keep, drop or done when the text after the colon is one plain option and nothing more …; else unrecognized … A keep, drop or done becomes noted when the next line that is not blank is none of the three kinds of line here (text, a fence line too)."

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers precedence, the width bound (b−a ≥ 20 means more than 20 entries), plain(), `note()` order, fences and CRLF. Does not establish mid-line CRs, which FENCE_AWK refuses for the whole file (pre-existing).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1260-1262, 1273-1275, 1278-1279
function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }
{ sub(/\r$/, "") }
fence($0) { pend = 0; note(); next }
      if (b < a) rows[++nrows] = b ".." a "\t" NR "\torder"
      else rows[++nrows] = a ".." b "\t" NR "\t" (b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")
      rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0; next
  if (t ~ /^Q-…near…/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; rp = 0; next }
  if (t !~ /^[ \t]*$/) note()
```
(excerpt; the program runs :1258-1286 — read.) `fence()` returns 1 for fence lines and fenced content (`FENCE_AWK`, `dev-cycle-read.sh:305-319`), so a fence line after a range notes it. A `Q-NNN:` line, a range and a near line each reset `rp` without noting. E6 results:
- 20 entries (`Q-7..26`) read; 21 (`Q-7..27`) are `wide`.
- `Q-7..Q-8:  KEEP  ` reads.
- CRLF with a blank line then `Q-10: [2]` reads; CRLF with `except` under the range is `noted`.
- A fence under the range is `noted`.
- A bare `Q-10:` under the range keeps the range read (`keep Q-7`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1258-1286`, `scripts/lib/dev-cycle-read.sh:288-320`, E6, E1

---

## Claim 19: Looks-like line: "after the optional "- ", "Q-" and digits, optional blanks, then dots, hyphens, one en dash or one em dash, optional blanks, then a digit, "Q-" or "Q" and a digit, or a colon, when it is not a range line (a third dot, a dash, blanks, no colon right after B, "Q9" for "Q-9", a number over 6 digits)"

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and each listed shape. Does not establish other bullets (`* `, `1. `), which the comment does not claim.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1278
  if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-?)?[0123456789]|:)/) { … }
```
t22 loops over `Q-7...9`, `Q-7-9`, `Q-7..:`, an en dash, an em dash with blanks, `Q-7..9 [1]`, `Q-7..9, Q-11..12`, `Q-7..1000000`, `Q-0000007..9`, `- Q-7 .. 9` and `Q-7..Q9`. Each gives row 25. `Q-7 is fine`, `Q-7 - hold on` and `Q-7. Done` do not (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`, `test/scripts/dev-cycle.bats:1270-1287`, E1

---

## Claim 20: "Neither line is a bare "Q-NNN:" line's HINT."

**Location:** `scripts/lib/dev-cycle-read.sh:1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that a range or near line after a bare line leaves HINT empty. Does not establish a range line refused for >6 digits; it takes the near branch, which also sets `pend = 0`.
**Legibility-target:** for-orchestrator-synthesis

The range branch sets `a += 0; b += 0; pend = 0;` before `next` (`dev-cycle-read.sh:1272`). The near branch sets `pend = 0; rp = 0; next` (:1278). Both run before the HINT assignment at :1280.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1280`

---

## Claim 21: answers_index: ANS_ROWS is "ID<TAB>PATH<TAB>LINE<TAB>RESULT<TAB>DATE<TAB>CHANGED<TAB>COMMIT<TAB>HINT" … "COMMIT that commit's full id ("-" if there is none)"; log token "\001DATE SHA"; changed is "the newest commit of any status but a delete"

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305`, `scripts/lib/dev-cycle-read.sh:1321-1324`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the field order, the `-` fallback (so HINT stays the only possibly empty field), the `%x01%cs %H` token split, and first-wins newest ordering under `--diff-filter=d`. Does not establish rename handling, which is pre-existing (`--no-renames`).
**Legibility-target:** for-orchestrator-synthesis

The token is `--format='%x01%cs %H'` (:1327) and is split by `d="${t#$'\001'}"; k="${d#* }"; d="${d%% *}"` (:1330). The commit is stored first-wins: `{ changed["$c"]="$d"; csha["$c"]="$k"; }` (:1334). Rows are built with `"${csha[$p]:--}"$'\t'"$t"` (:1348). Row 24's printed `(commit ${k:0:7})` equals `git rev-parse --short=7 HEAD~1` in t21 (E1) and was printed in E4.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1313-1352`, `test/scripts/dev-cycle.bats:1201-1206`, E1, E4

---

## Claim 22: "A file line: a "Q-NNN:" line for ID (its own string: Q-7 is not Q-007)"

**Location:** `scripts/lib/dev-cycle-read.sh:1367`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers single-line matching by string in `ans_names`. Does not establish range matching, which is by number (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

`[[ "$1" != "$2" ]] || return 0; [[ "$1" == *..* ]] || return 1` (`dev-cycle-read.sh:1487-1488`). In E6, `Q-007: [1] => open Q-7`, and t21's `Q-7` query has no entry (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`, E6

---

## Claim 23: Range-line terms: "Against an answered entry (H not open) a range line whose R is order, wide, noted or unrecognized has R unrecognized and no HINT, as a prose line has, and row 17 prints " (a range line that WHY)" after that R …; row 20 prints "P:L, a range line, WHY" as its cause when REC cites that line's file. A near line … is a file line for no ID."

**Location:** `scripts/lib/dev-cycle-read.sh:1372-1379`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the answered-entry branch, row 17's suffix, row 20's `cw` condition as written ("that line's file") and near rows matching no ID. Does not establish that the row 20 cause names the cited line; Claim 6 covers that.
**Legibility-target:** for-orchestrator-synthesis

`res=unrecognized; rw=" (a range line that $why)"` (:1579). Row 17 prints `"$src reads $fr$fw but $p:$l reads $res$rw"` (:1587). Range rows carry an empty HINT (:1272). `ans_names "~" ID` returns 1 (:1488). t22's Q-8 output is `… $F:9 reads unrecognized (a range line that answers with …) but $G:5 reads keep` (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1592`, E1, E5

---

## Claim 24: "rows 23 and 24 are checked with them, for each line after row 16 and before row 17; row 25 after the last line, then rows 19 and 20."

**Location:** `scripts/lib/dev-cycle-read.sh:1380-1384`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers statement order in `check_answer`'s row loop and after it. Does not establish row 18's position relative to 23 and 24; row 18 comes after 17 and cannot match a range row, since range HINT is empty.
**Legibility-target:** for-orchestrator-synthesis

Within the loop (`check_answer`, :1552-1592), row 16's return is at :1564, the range block with rows 23 and 24 at :1566-1582, and row 17 at :1586-1587. After the loop come row 25 (:1593-1595), row 19 (:1597) and row 20 (:1599-1601). (paraphrased — no quote available because the claim is about the relative order of five statements spread over 50 lines.)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`

---

## Claim 25: Rows 12, 16, 17 and 19: conditions, printed text, and test columns `t22` (12), `t21` (16), `t21 t22` (17), `t21` (19)

**Location:** `scripts/lib/dev-cycle-read.sh:1396-1403`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the added test labels pin each row *for a range line*. Does not establish the pre-existing single-line labels, which are unchanged.
**Legibility-target:** for-orchestrator-synthesis

Each label points to a range-line assertion that passes in E1:
- Row 12 (t22): `skip Q-51: … no Opened: date (YYYY-MM-DD), so $G:6 is not read` (G:6 is `Q-51..51: [1]`). The code uses `ans_names` at :1539.
- Row 16 (t21): `skip Q-021: $G:2 is in a file added before …` (G:2 is `Q-020..022: KEEP`).
- Row 17 (t21): `skip Q-008: $F:6 reads drop but $F:7 reads keep`. Row 17 (t22): Q-8.
- Row 19 (t21): `skip Q-010: its entry in $Q reads keep but $F:6 reads drop`.

E3 confirms each label has a legend line and that no label appears twice.

**Evidence:** `test/scripts/dev-cycle.bats:1192-1199`, `test/scripts/dev-cycle.bats:1214-1217`, `test/scripts/dev-cycle.bats:1296-1303`, E1, E3

---

## Claim 26: Row 20: "… no line of that answers file on the default branch reads that option for ID now (CAUSE) (CAUSE: deleted, changed, or the file gone; with a refused range line for ID in that file, P:L, a range line, WHY) | t19 t21"

**Location:** `scripts/lib/dev-cycle-read.sh:1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table's condition as the code implements it ("a refused range line for ID in that file") and the single-line text. Does not establish that the named line is the cited one (Claim 6: it is the last refused range in that file).
**Legibility-target:** for-orchestrator-synthesis

`echo "… reads that option for $a now (${cw:-deleted, changed, or the file gone})"` (:1600). `cw` is set only for a refused range whose path the record cites (:1580). t21 pins both forms: the note gives the range cause, and the narrowed range gives "deleted, changed, or the file gone" (E1). E5 (d) shows a cited range changed to another option meets row 17 first.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1578-1601`, `test/scripts/dev-cycle.bats:1222-1243`, E1, E5

---

## Claim 27: Row 23: "H open, a range line (not passed over) with R order, wide, noted or unrecognized | skip ID: P:L, a range line, WHY, so it is not read for ID (WHY: ends below its start; spans more than 20 entries; is followed by a line of text (an exception would be written there); answers with something other than one plain option ([1], [2] or [3], nothing after it)) | t21 t22"

**Location:** `scripts/lib/dev-cycle-read.sh:1407`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition, the four WHY strings (verbatim against :1570-1573) and the echo at :1576. Does not establish that the bracket list is plain()'s full set: the skip names three bracket forms, and plain() also takes the digits and the words. This was acknowledged as C7.
**Legibility-target:** for-orchestrator-synthesis

`[[ -z "$why" ]] || { echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return; }` (:1576). E1 shows all four reasons (t22 Q-1 to Q-6, Q-30, Q-50, Q-9 noted; t21 Q-466).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1566-1577`, E1

---

## Claim 28: Row 24: "H open, a range line (not passed over) with R keep, drop or done, and no entry for ID in a questions file of K (entry_at) | skip ID: … (commit K, its first 7 characters), so it is not read for ID (add ID: [N] to that answers file to answer it; if N is not the range's option, take ID out of the range too) | t21"

**Location:** `scripts/lib/dev-cycle-read.sh:1408`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text (verbatim against :1577) and both halves of the remedy, including a remedy line placed above the range. Does not establish entries whose file has D before O; those meet row 16 before row 24 (t21's Q-021).
**Legibility-target:** for-orchestrator-synthesis

E4 results:
- With `Q-022: [1]` in another file, the skip remains, whether that file sorts before (`answers-a.txt`) or after the range's file.
- With `Q-022: [2]` in another file, the skip still remains.
- With `Q-022: [1]` put in the range's own file, above the range, the output is `keep Q-020 from …:2` and `keep Q-022 from …:1`.

t21 pins the other-option half (`drop Q-022 from $G:2`), and E1 passes it. The remedy works because the edit moves K to a commit where the entry exists. Row 16 cannot intervene, since row 24 is reached only when D ≥ O.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1560-1577`, `test/scripts/dev-cycle.bats:1200-1221`, E1, E4 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/probe-row24.txt`)

---

## Claim 29: Row 25: "H open, O set, no file line read but range lines (or none), and a near line P:L, the first in a file not passed over (its D or C on or after O) | skip ID: P:L looks like a range line but is not one the reader takes (Q-A..B: [N], two dots, at most 6 digits per number), so nothing is read from it, and no line of ID's own (ID: [N]) is read | t22"

**Location:** `scripts/lib/dev-cycle-read.sh:1409`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window test on `near`, `own` set only by a single line, the O-set qualifier (undated entries return earlier) and the text. Does not establish which near line is named when several are in the window; it is the first in ANS_ROWS order, as stated.
**Legibility-target:** for-orchestrator-synthesis

The window test is `[[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"` (:1556), and the echo is at :1594. E7 results:
- A near line in a file with D and C before O gives `open Q-9`. After the file is touched (C ≥ O), the output is a skip.
- An undated Q-51 stays `open`.
- An own line in a passed-over file does not set `own`, so the skip still prints. This matches "no line … is read".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1595`, E1, E7 (`.../fc-r2/logs/probe-near.txt`, `.../fc-r2/logs/probe-near2.txt`)

---

## Claim 30a: "A single line has no such rule, but one in another file does not lift row 24 … the remedy is in the range's file."

**Location:** `scripts/lib/dev-cycle-read.sh:1458-1460`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the conclusion: a line of the entry's own in another answers file, with either option and either sort order, leaves row 24. Does not establish the parenthetical mechanism (Claim 30b).
**Legibility-target:** for-orchestrator-synthesis

See Claim 28. E4 shows the skip with `answers-a.txt` (sorting before) holding `Q-022: [1]` and `Q-022: [2]`, and t21 shows it with `answers-c.txt` (sorting after).

**Evidence:** E4, E1

## Claim 30b: "(the range's row is met first)"

**Location:** `scripts/lib/dev-cycle-read.sh:1459-1460` (the same words in the test comment at `test/scripts/dev-cycle.bats:1207`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated reason why another file's line does not lift row 24. It is true of the test's own files (answers-c.txt sorts after answers-b.txt, so the test comment is accurate for that test) and false in general. Does not affect the conclusion (Claim 30a), which holds by another mechanism.
**Legibility-target:** for-author

ANS_ROWS is in tree order of paths. An answers file that sorts before the range's file (for example a next-year `answers-1-5-27.txt` before `answers-12-14-26.txt`) puts the entry's own row first. The skip still prints, because rows 23 and 24 return for *every* range row reached, whatever came before:

```bash
# scripts/lib/dev-cycle-read.sh:1575-1577
      if [[ "$hit" == open ]]; then
        [[ -z "$why" ]] || { echo "skip $a: …"; return; }
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, …"; return; }
```
(excerpt ends :1577; enclosing check_answer() continues to :1604 — read.) In E4, `answers-a.txt` holds `Q-022: [1]` and sorts first, and the output is still `skip Q-022: docs/human-author/answers-b.txt:1, a range line, reaches Q-022 …`. A precise version: "(row 24 is checked for every range line that reaches the entry, before any agreement with another line counts)". The impact is small: the reader is told to edit the range's file either way, and the gate fails closed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1582`, `test/scripts/dev-cycle.bats:1207-1210`, E4 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/probe-row24.txt`)

---

## Claim 31: "Known limits: any later change of that file, to another line too, lets the range reach an entry filed before that change, and a file that reaches the default branch in a merge has the merge as K"

**Location:** `scripts/lib/dev-cycle-read.sh:1460-1462`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both limits. Does not establish rename-carried files (renames are off; this is a pre-existing limit).
**Legibility-target:** for-orchestrator-synthesis

In E7, an answers file was added on a side branch, Q-10 was then filed on main, and the branch was merged with `--no-ff`. The output was `keep Q-10 from …answers-s.txt:1` (K is the merge, `git log --first-parent` shows `merge`). The first limit follows from `csha` being the newest non-delete first-parent commit (:1334). t21's "touch" step shows it: after editing G, the output is `keep Q-022 from $G:2`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1325-1336`, E7 (`.../fc-r2/logs/probe-near2.txt`), E1

---

## Claim 32: "a wrong number in a well-formed range ("Q-453..469:" meant as "Q-463..469:") answers every open entry it then spans, up to the 20, as a single line's wrong digit answers one"

**Location:** `scripts/lib/dev-cycle-read.sh:1462-1465`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no bound but width applies to older open entries in the window. Does not establish entries filed after K (row 24) or outside the window (rows 16, 17).
**Legibility-target:** for-orchestrator-synthesis

The only range-specific bounds are `b - a >= 20 ? "wide"` (:1274) and `entry_at` (:1577). An older entry present at K passes both. `Q-453..469` spans 17 numbers, so it is not `wide`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1276`, `scripts/lib/dev-cycle-read.sh:1566-1582`

---

## Claim 33: "An exception or a correction is seen only there, after the range's option and on the next line that is not blank: a note anywhere else (…) and a correction in another shape ("* Q-466: [2]", "Q-466 : [2]", "Q-0466: [2]") are not seen under a range, as they are not under a single line's answer."

**Location:** `scripts/lib/dev-cycle-read.sh:1467-1472`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three listed correction shapes, placed directly under the range and elsewhere. Does not establish the note cases, which match the comment.
**Legibility-target:** for-author

Under the broad reading (anywhere, including the next non-blank line), two of the three examples are wrong. `* Q-466: [2]` and `Q-466 : [2]` are text to ANSWERS_FILE_AWK, so directly under the range they make it `noted`, and Q-466 is refused. Only `Q-0466: [2]`, a `Q-NNN:` line, leaves the range's option standing. E16 output: `range + * Q-466: [2] => skip Q-466: …:1, a range line, is followed by a line of text …`, the same for `Q-466 : [2]`, and `range + Q-0466: [2] => keep Q-466 from …:1`. The comment's own first sentence ("seen only there … on the next line that is not blank") implies this, so a precise version would say "a correction in another shape *elsewhere* (…), or `Q-0466: [2]` anywhere, is not seen". The single-line comparison is correct (Claim 9).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1263-1280`, E16 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/probe-dc4.txt`)

---

## Claim 34: "A list ("Q-1, Q-2:") or a worded range ("Q-1 to 3:", "all but Q-2:") is not seen and reads as nothing, as before."

**Location:** `scripts/lib/dev-cycle-read.sh:1472-1474`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes (one ID each tested) yielding no row. Does not establish other list punctuation.
**Legibility-target:** for-orchestrator-synthesis

In E6, `Q-7, Q-8: [1]`, `Q-7 to 8: [1]` and `all but Q-9: [1]` each give `open Q-7`. None matches `^Q-[0-9]+:`, the range regex or the near regex (:1265, :1269, :1278).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1265-1278`, E6

---

## Claim 35: ans_names: "ID's digits lose their leading zeros (Q-007 is 7) and are compared only when 6 or fewer are left, so no value wraps or reads as octal; a longer one is in no span." (and the test's "one that wraps to 1 in shell arithmetic too")

**Location:** `scripts/lib/dev-cycle-read.sh:1481-1485`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers zero-stripping (`Q-0` and `Q-000` give 0), the length cap with `&&` short-circuit, and base-10 forcing. Does not establish the span bounds' own form; they come from awk as at most 6-digit integers without leading zeros.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1489-1491
  local n="${2#Q-}"
  while [[ "$n" == 0?* ]]; do n="${n#0}"; done
  (( ${#n} <= 6 && 10#$n >= ${1%%..*} && 10#$n <= ${1##*..} ))
```
`$((10#18446744073709551617))` gives `1` (E7). With the cap removed, t22 fails on that ID (E9). t21's Q-007, Q-008 and Q-011 inside `Q-007..Q-011` pass (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`, E1, E7, E9

---

## Claim 36: entry_at: "A file missing there, one that cannot be read or one ANSWER_AWK refuses (a fence, a duplicate heading) holds no entry."

**Location:** `scripts/lib/dev-cycle-read.sh:1493-1495`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `case` excluding `dup`, `odd …`, `unbalanced …` and `quoted …`, and a missing blob failing the pipeline. Does not compare the heading found at K with the current one (acknowledged as C14).
**Legibility-target:** for-orchestrator-synthesis

`case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac` (:1500). ANSWER_AWK's END prints `odd`, `unbalanced`, `quoted` or `dup` alone on a refusal (:1222-1225). A found entry always prints a second line, the heading, so the newline is present. E7 raw ANSWER_AWK output at K was `dup` and `unbalanced 17`, and `--check-answer Q-8` printed row 24 in both cases.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1221-1227`, `scripts/lib/dev-cycle-read.sh:1496-1503`, E7 (`.../fc-r2/logs/probe-near2.txt`)

---

## Claim 37: Brief criterion 6: what the reader prints for a single line does not change

**Location:** `scripts/lib/dev-cycle-read.sh:1552-1603`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every pre-existing `--check-answer` and `--cycle-diff` case, and 485 real IDs on main cd05da1f (including Q-463 to Q-469, whose file holds the range). Does not establish open entries in a near line's window with no line at all: those now print row 25, which is intended new output and not single-line output.
**Legibility-target:** for-orchestrator-synthesis

Results:
- E1: 15 of 15 pass (13 pre-existing). E2: 17 of 17 pass (16 pre-existing).
- E10: afaef4f2's scripts and HEAD's print byte-identical output for Q-001..Q-485 on the real main.
- Statically, a single line sets `own=1` and leaves `rw`, `fw` and `cw` empty, so the row 17 and row 20 texts are unchanged.
- The new `pend = 0` on range and near lines removes a HINT that `option()` would have read as `unrecognized`. The check at :1589 ignores that value, so it changes nothing.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`, E1, E2, E10 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/realrepo-base.txt`, `.../realrepo-head.txt`)

---

## Claim 38: SKILL step 7: "prints the same `OPTION Q-NNN from PATH:LINE` for each (close and land each as above, citing the range's PATH:LINE) … otherwise each open entry it spans, when the file is read for that entry (the window above), prints a `skip` naming the line and the reason, never `unrecognized`, so a range re-dispatches nothing. A line that only looks like a range … is a `skip` naming it for each open entry opened on or before the file's last change for which no `Q-NNN:` line of its own is read, one a range answers included."

**Location:** `skills/dev-cycle/SKILL.md:1026-1034`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement for dated open entries and the `--file-answered` close. It holds with three qualifiers already stated nearby:
- An undated open entry in a span gets row 12's skip (also a skip, never `unrecognized`).
- A file with D before O and C after O gets row 16's skip (it names the line and that reason).
- The looks-like rule needs a dated entry ("opened on or before").

Does not establish board or digest rendering.
**Legibility-target:** for-orchestrator-synthesis

E1 (t21's seven `keep Q-46n from $F:3`, plus t22) and E2 (ok 12: `cd_is ok --file-answered Q-001 --file-answered Q-002` closing with `$A:2`) cover this. No open-entry path yields `unrecognized` from a range (:1575-1577). An accepted range always reads an option, and one that disagrees with a prose line meets row 17.

**Evidence:** `skills/dev-cycle/SKILL.md:1026-1034`, `scripts/lib/dev-cycle-read.sh:1537-1543`, `scripts/lib/dev-cycle-read.sh:1566-1595`, E1, E2

---

## Claim 39: "an ID too long for any span is in none, one that wraps to 1 in shell arithmetic too ($F:1 spans Q-1)"

**Location:** `test/scripts/dev-cycle.bats:1293`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wrap value and that `$F:1` (`Q-1..1: merge them`) spans Q-1. Does not establish anything beyond Claim 35.
**Legibility-target:** for-orchestrator-synthesis

`printf '%s\n' 'Q-1..1: merge them' …> "$F"` (`dev-cycle.bats:1251`). The wrap is from E7, and the failure without the cap is from E9.

**Evidence:** `test/scripts/dev-cycle.bats:1251`, `test/scripts/dev-cycle.bats:1293-1303`, E7, E9

---

## Claim 40: 5af9ef61: "Tests: 607 ok, 0 not ok (scripts/run-tests.sh over sixteen files: the eleven of pass 1 plus build-loop-health-prep, convention-migrations, live-verify-trailer-scan, questions-counts and code-fact-check-format)."

**Location:** commit 5af9ef61 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/shared/commits.txt:181-184`)
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic against the named five files. Does not establish the 607 pass count: neither this body nor 7339d4d4's names the eleven files, so the run cannot be reproduced.
**Legibility-target:** for-orchestrator-synthesis

At 5af9ef61 (E14) the five named files hold 9 + 15 + 21 + 16 + 25 = 86 tests, and 607 − 86 = 521, which matches 7339d4d4's "521 ok … eleven files". The eight files that `rg -l 'check-answer|check_answer|human-author/answers' test/` finds hold 458, so three more unnamed files must make up the other 63. To verify, the eleven paths are needed, then `scripts/run-tests.sh` over the sixteen. Same class as logged patterns ("All 85 tests", "mode1-equiv 33", "2481 ok"), but no mismatch was found.

**Evidence:** E14 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/test-counts-5af.txt`)

---

## Claim 41: 5af9ef61: "The two changed cases fail against the lib as reviewed."

**Location:** commit 5af9ef61 (`.../shared/commits.txt:184`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers t21 and t22 at 5af9ef61 run against c2a2d07c's lib (the commit pass 2 reviewed). Does not establish which assertion fails first in t21 beyond the one shown.
**Legibility-target:** for-orchestrator-synthesis

E8 output is `not ok 1` (t21, on row 24's old text `(a line of its own, Q-022: [N], answers it)`) and `not ok 2` (t22, on row 25's old `Q-9 has no line of its own`), with exit 1.

**Evidence:** E8 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/bats-5af-tests-c2a-lib.txt`)

---

## Claim 42: 5af9ef61: "Size: 337 code lines against main."

**Location:** commit 5af9ef61 (`.../shared/commits.txt:185`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers insertions plus deletions outside `docs/` against the merge base at that commit (105ee6ed). The same measure reproduces 553328f2's 256 and 7339d4d4's 308. Does not establish pr-prep's exact command, which is not quoted.
**Legibility-target:** for-orchestrator-synthesis

E13 output: `5af9ef61 base 105ee6ed… +309 -28 = 337`, `553328f2 … = 256`, `7339d4d4 … = 308`.

**Evidence:** E13 (`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r2/logs/size.txt`)

---

## Claim 43: 5af9ef61, Row 20 bullet: "An entry closed from a range that is refused later, by a note put under it, printed "deleted, changed, or the file gone", none of which had happened. It now prints the range line and its reason there. A single line's row 20 text is unchanged."

**Location:** commit 5af9ef61 (`.../shared/commits.txt:152-155`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fix for the single-refused-range case and the single-line text. Does not establish that the printed line is the cited one when the file holds more than one refused range, or when the cited line was really deleted (Claim 6).
**Legibility-target:** for-author

The described case is right (t21, E1), and a single line's text is unchanged (E10). In E5 (a2), (b) and E6 (c2), "the range line" printed is the *last* refused range for the ID in the cited file. It can be a line other than the one cited, and it can sit beside a genuine deletion. Precise version: "it now prints a refused range line for the ID in that file (the last), and its reason".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1578-1600`, E1, E5, E6, E10

---

## Claim 44: 5af9ef61's other bullets: row 24's three assertions; row 25's "no line of the entry's own is read" since a passed-over file's line does not count; "Q9" for "Q-9" is a looks-like line; "Other bullets ("* ", "1. ") are not read for single lines either"; the documents (header limits, SKILL step 7, "\001DATE SHA"); the corrections to b472f351, 553328f2 and 7339d4d4's "2 more after a blank line"

**Location:** commit 5af9ef61 (`.../shared/commits.txt:144-179`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed statement. Does not establish "1 line in 1,414" (Claim 8) or the row 20 bullet (Claim 43).
**Legibility-target:** for-orchestrator-synthesis

Evidence for each bullet:
- Row 24's three assertions are at `dev-cycle.bats:1207-1221` and pass in E1.
- Row 25's passed-over own line was executed in E7.
- `Q-7..Q9` is in t22's loop.
- `* Q-7: [1] => open Q-7` in E6. `1. ` is not fence-like without a fence marker (`fenceish`, :295), so it reads as nothing (static).
- The document changes are in the diff (Claim 1).
- "2 more after a blank line" not counting the range line: E11 gives `… range line not counted 2`.

**Evidence:** `test/scripts/dev-cycle.bats:1200-1221`, `scripts/lib/dev-cycle-read.sh:288-296`, E1, E6, E7, E11

---

## Claim 45: c0a21abd: "The rubric's stamp moves to c2a2d07c, … its fact-check count line reads "1, 3". New rows: R1 …, A10 to A18 and C13 to C16. … Pass 1's rows C1, C8 and A6 now say what pass 2 found about their fixes."

**Location:** commit c0a21abd (`.../shared/commits.txt:195-205`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric diff of that commit. Does not establish the rows' own contents beyond Claim 1.
**Legibility-target:** for-orchestrator-synthesis

`git show c0a21abd` changes `-Commit: 553328f2` to `+Commit: c2a2d07c` and `-Fact-check runs: 1` to `+Fact-check runs: 1, 3`. It adds rows R1, A10–A18 and C13–C16, and rewrites rows A6, C1 and C8 (one `-` and one `+` each).

**Evidence:** `git show c0a21abd -- docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md`

---

## Claim 46: f9dab9e9: "The branch check reads a Fixed cell that says "half" as not fixed; the description of the fix moves to the Finding cell."

**Location:** commit f9dab9e9 (`.../shared/commits.txt:213-216`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the negation regex in the rubric check and R1's resulting cell. Does not run the check itself.
**Legibility-target:** for-orchestrator-synthesis

`my $NEG = qr/\b(unresolved|partly|partially|partial|half|except|…)\b…/;` (`scripts/lib/rubric-check.sh:108`). After f9dab9e9, R1's status cell is `✅ Fixed (5af9ef61)`.

**Evidence:** `scripts/lib/rubric-check.sh:67`, `scripts/lib/rubric-check.sh:108`, `git show f9dab9e9`

---

## Claims Requiring Attention

### Incorrect
- **Claim 30b** (`scripts/lib/dev-cycle-read.sh:1459-1460`): "(the range's row is met first)" is not why another file's line leaves row 24. A file that sorts before the range's file puts the own line first, and the skip still prints because rows 23 and 24 return for every range row reached. Reword the reason. The conclusion and the gate are right, and it fails closed.

### Stale
- (none)

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-15-answers-file-range-line.md:70`) and **Claim 43** (commit 5af9ef61): row 20's cause names the *last* refused range for the ID in the cited file. That can be a line other than the cited one, and it prints even when the cited line was really deleted. Say "a refused range line in that file". The table at `dev-cycle-read.sh:1404` already says this.
- **Claim 8** (`docs/working/research-2026-12-15-answers-file-range-line.md:154`, repeated in "Not done here" and 5af9ef61): "1 line in 1,414" holds only outside fences. Four lines name an ID, three of them fenced.
- **Claim 12** (`docs/working/research-2026-12-15-answers-file-range-line.md:242`): pre-mortem row 6 cites row 13 for a list line. For a dated entry, `open` comes from row 22.
- **Claim 33** (`scripts/lib/dev-cycle-read.sh:1467-1472`): `* Q-466: [2]` and `Q-466 : [2]` directly under a range *are* seen (the range becomes `noted` and is refused). Only `Q-0466: [2]` is unseen there. Scope the list to "elsewhere".

### Unverifiable
- **Claim 40** (commit 5af9ef61): "607 ok … sixteen files". The eleven pass-1 files are not named anywhere. The arithmetic is consistent (521 + 86 = 607 from the five named files). Verifying it needs the file list and a `scripts/run-tests.sh` run.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "a code-fact-check report saved at the path your per-agent part names, in the code-fact-check skill's format, every claim carrying a verdict, a Verification mode, a Scope line and a Legibility-target, ending with a Goal-Alignment Note."

**Answered:**
- All 15 "claims that particularly need checking" were verdicted: the table rows and their test columns (25–29), the placement sentence (24), row 24's remedy and the other-file interplay (28, 30a, 30b), row 20's cause (6, 26, 43), row 25 and the near detector (19, 29, SKILL 38), the awk RESULT, `note()`, fences and CR (18), `ans_names` and the wrap (35, 39), `entry_at` (36), `answers_index` (21), the header (17), SKILL step 7 (38), the "Why" known limits (30–34), criterion 6 (37), the research doc (2–16), the commit bodies (40–46) and the rubric cells (1).
- Row 24's remedy was executed and works, in both halves and with the line above the range. A line in another file leaves the skip whatever the sort order.
- Row 20 prints a misattributed cause in three executed cases (Claims 6 and 43). This is a wording-level mismatch. The gate still fails closed.
- Criterion 6 is held by test runs and by a byte-identical real-repo comparison over 485 IDs.
- The report is returned as this message, not written to the repository, as instructed.

**Out of scope:**
- Code quality and design choices 1–5 on their merits.
- The pass 1 and pass 2 report files except where a rubric cell cites them.
- The full-suite run behind Claim 40.
- Appending to `docs/reviews/hallucination-patterns.md`: no fabrication was found, and the brief forbids repository writes.

**Escalate:**
- Claim 30b is an Incorrect stated mechanism in the "Why" comment, low-stakes and fail-closed. It is a one-phrase fix if the loop wants this final pass clean.
- Claims 6 and 43: the orchestrator should decide whether row 20's "last refused range in the file" behaviour is acceptable wording-only drift, or whether the cause should name the cited line. Neither changes what is read as an answer.

**Questions I would have asked:**
- Which eleven files made up pass 1's "521 ok"? That would settle Claim 40.

**Decisions I made:**
- I verdicted the "met first" parenthetical as Incorrect (split from its true conclusion, per the skill's compound-claims rule) rather than Mostly accurate. The code refutes the stated mechanism, even though the reader is not misled into an unsafe action.
- I ran the bats filters as `-f '[-]-check-answer'`, because the brief's `-f -- '--check-answer'` is rejected by Bats 1.8.2.
- Execution logs are in the scratch directory, not `docs/reviews/execution-logs/`.
- I ran the real-repo comparison (E10) against current local main cd05da1f, not afaef4f2, because that is what `--check-answer` resolves. The merge base is unchanged.
