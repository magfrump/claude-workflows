Commit: a6df247a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (claude-workflows)
**Scope:** `git diff main...HEAD` at a6df247a (merge base 0826f604), full branch, k=1 loop pass
**Checked:** 2026-12-22
**Commit:** a6df247a
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 18 verified, 8 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No code comment, table row or doc sentence describes the new branch in a way the code refutes outright. Row 26 held in every combination I ran. The notable imprecisions are in the two user-facing summaries, the usage text (Claim 11) and the skill (Claim 18). Each leaves out a case where the reader does the opposite of what the sentence says.

No claim matches a logged entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

**Execution provenance.** FC = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/fc`. `FC/new` and `FC/oldt` are `git archive` extractions of HEAD and 0826f604. `FC/oldt` has HEAD's three changed bats files copied in, and its `scripts/` is identical to the supplied `old/scripts`.

| Run | Command | cwd | Exit | Time (2026-12-22, -08:00) | Output |
|---|---|---|---|---|---|
| E1 | `bash FC/ids.sh FC`: `--check-answer` on all 458 IDs, old and new code | the checkout (read only) | 0 / 0 | 19:41:19 | `FC/logs/ids.log`, `ids-oldt.txt`, `ids-new.txt` |
| E2 | `bash FC/probe.sh FC/{oldt,new}/scripts FC`: matrix in a throwaway repo | fresh temp repo under FC | 0 / 0 | ended 19:43:31 (old), 19:43:36 (new) | `FC/logs/probe-oldt.txt`, `probe-new.txt` |
| E3 | `bash FC/t.sh FC`: `bats -f` on the three changed cases plus the contract-table case | `FC/oldt`, then `FC/new` | old 1, 1, 1, 0; new 0, 0, 0, 0 | 19:43:36 to about 19:47 | `FC/logs/tests.txt` |
| E4 | `bats -f 'the accept rule is a filter' test/scripts/ges-count.bats`: copy with one line logging each outcome | `FC/new` | 0 | 19:47:10 | `FC/logs/corpus-count.txt` |

---

## Claim 1: decision-log row 76, "**Amended 2026-12-22 (Q-393):** the watch named above as open was answered on 2026-12-15 by a host probe with a direct comparison … These limits stand in … android.txt as reworded at 34e17cbb, which replaced the b0570f92 wording"

**Location:** `docs/decisions/log.md:99`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of every sentence with the four named sources; does not establish how the live host behaves today.

- **Probe output:** the five lines are in the answers file, for example `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`. The three outside Hosts read `fronted=[403 …] direct=[200 …]`. They are filed there under the heading `Q-458:`, not Q-393; the watch entry says so.
- **Watch:** Q-393 is `**Status:** ANSWERED`. Its correction says the name "does front, to Gradle's own plugin portal, a host already on the Android profile, so it adds no reach".
- **Profile:** it lists `plugins.gradle.org` and says "A Host nobody tried, such as another Gradle site, is not covered."
- **Rewording:** `git diff 34e17cbb^1 34e17cbb` shows the older wording replaced (paraphrased — no quote available because it is a 30-line diff). No other commit touched the file between the b0570f92 loop's commits and that one.

**Evidence:** `docs/human-author/answers-12-15-26.txt` (block under `Q-458:`), `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt` (DOMAIN FRONTING block)

---

## Claim 2: FP-214, "left-the-recorded-answer-standing-so-an-approved-merge-could-land-after-the-owner-took-it-back"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text under the option at the merge gate (E3) and text after it at `--check-answer` (E2); does not establish that it ever happened to a real merge.

On the old code the new `--approved` case printed `# merged docs/working/briefs/2026-10-01-x.md bd2b4c8d…` and moved main on top of the `answers` commit. The ID is unique, and the referenced research doc exists.

**Evidence:** `FC/logs/tests.txt`, `FC/logs/probe-oldt.txt`, `docs/failure-patterns.md:356`

---

## Claim 3: "(Changed 2026-12-22 …: the reader now prints a skip for such a line, `check_answer`'s row 26, so the mode refuses; a refused range line with no option at the start of its text is still prose.)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the noted form through `--git-exec-baseline` and both forms through `--check-answer`; does not restate the reach condition.

The corpus case expecting `r` passes on new code. On old code it fails with `want r, got: baseline written: 74acfe65…(--check-answer: keep Q-001)`. `Q-1..2: hold these` still reads `keep Q-1`.

**Evidence:** `FC/logs/tests.txt`, `scripts/lib/git-exec-state.sh:132-150`

---

## Claim 4: "(since 2026-12-22 the last of those five refuses, by row 26: 65 write and 17 refuse)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the corpus totals at HEAD; does not re-check the older totals quoted before it.

The instrumented run counted `65 baseline`, `39 declined:`, `17 refuse`, which is 121 in all.

**Evidence:** `FC/logs/corpus-count.txt`, `test/scripts/git-exec-state.bats:221`

---

## Claim 5: "a refused range line whose text starts with an option other than the recorded one is now a skip, `check_answer`'s row 26. The next paragraph holds for every other refused range line."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the split between this note and the paragraph after it; does not establish anything about the rest of that doc.

The note omits the reach condition. A refused line with another option that was last changed before the entry reached main is not a skip:

```bash
# scripts/lib/dev-cycle-read.sh, check_answer's row 26 branch
if [[ -z "$k" ]] || entry_at "$k" "$a"; then
```
(excerpt ends inside the branch; enclosing check_answer() continues to its closing brace — read)

The new bats case pins this: `keep Q-5` for `Q-1..5: [2]` with a note, when Q-5 came to main later. Precise version: add "and that reaches the entry (or cannot be dated)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1641-1650`, `test/scripts/dev-cycle.bats:1330-1386`, `FC/logs/tests.txt`

---

## Claim 6: "Since main's range-line reader, the second also covers a later range line `Q-A..B: [2]` … the reader takes a range line it refuses as prose, so beside a recorded `[1]` it reads `keep` and the baseline is written … a corpus case holds it"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Staleness
**Verdict:** Stale
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one bullet, in a file the branch does not change; does not establish whether that loop's doc is meant to be kept current or left as a record.

True at 6977b1a4, false at HEAD. `check_answer` now prints a `skip`, the mode refuses, and the corpus case expects `r`. The bullet's last sentence, "a refused range line whose leading option differs from the recorded one would be a conflict skip", is what this branch built.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`, `test/scripts/git-exec-state.bats:220-221`, `FC/logs/tests.txt`

---

## Claim 7a: root cause, "For an answered one it was set to `unrecognized` with no option kept, so only … (row 17) or … (row 20) could make it loud. … the option was thrown away in the awk before the bash could compare it"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the option was lost for each refusal kind in the old code; does not affect the fix, which handles all five.

True for `order`, `wide`, `noted` and `unrecognized`. For `undated` the awk passed the option on, and the bash dropped it:

```bash
# scripts/lib/dev-cycle-read.sh, answers_index (unchanged by the branch)
k="$(line_commit "$p" "$l")" || { k=-; res=undated; }
```
(excerpt ends inside the row loop; enclosing answers_index() continues to its closing brace — read)

Precise version: "in the awk (for an undated line, in `answers_index`)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1259-1291`, `scripts/lib/dev-cycle-read.sh` (`answers_index`)

---

## Claim 7b: "the new reading only turns `keep`, `drop` or `done` into `skip`" and "no printed shape was added"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14-15`
**Type:** Invariant
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which outputs changed between old and new code over the E2 matrix; does not prove it for all inputs.

The safety property holds. No old skip became a non-skip, and no open-entry line changed. The new branch also changes the text of some existing skips. With `Q-1: [2]` then `Q-1..2: [2] x` against `[1]`, the old code printed row 17's skip and the new code prints row 26's. The doc's own "Order against row 17" bullet describes this. Precise version: "only turns `keep`, `drop` or `done` into `skip`, or rewords a skip".

**Evidence:** `FC/logs/probe-oldt.txt`, `FC/logs/probe-new.txt`

---

## Claim 7c: the Reproduction section (three cases, how each fails on 0826f604, "All three pass on the new code")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three named cases on both versions; does not cover the full suites.

I reproduced it independently by the described method. Each old-code failure matches the description: `keep Q-1` at the first assertion, `merged …`, and `baseline written: …`. All three pass on HEAD.

**Evidence:** `FC/logs/tests.txt`

---

## Claim 7d: the "Which refusals conflict" table and the paragraphs under it

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:32-49`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every table row, the blame-failure sentence, the no-reach sentence and the prose-answered entry; "recorded answer stands" holds when no other file line disagrees and the entry was not closed from that line (rows 17 and 20, which the doc states elsewhere).

E2 ran each refusal kind with `[1]`, `[2]` and `[3]` against recorded keep, drop and done. A skip appeared exactly when the options differed. `Q-4: seen` stayed `unrecognized Q-4` for a noted line with each of the three options. With blame failing, a plain range skipped with the undated reason. A noted or inverted one skipped with `, and has no commit git blame can name as its last change` added.

**Evidence:** `FC/logs/probe-new.txt`, `FC/logs/tests.txt`

---

## Claim 7e: factual claims in both divergent-design sections and the one-line choices

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:51-79`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the tables say the reader does; does not judge the choices or the "common case" and "few/some" estimates.

- **Row 23's span:** it names every entry between swapped ends, because the awk writes the lower number first: `if (b < a) rows[++nrows] = b ".." a "\t" NR "\torder"`.
- **Standing cost:** a range refused while an entry was open still made it a skip after `[1]` was recorded later (E2).
- **Order:** row 26 fired on its own line whichever of the two lines came first, and it won over row 20.
- **Dating:** the line is dated only when the options differ, because the `line_commit` call sits inside `"$t" != "$hit"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1277`, `scripts/lib/dev-cycle-read.sh:1641-1650`, `FC/logs/probe-new.txt`, `FC/logs/tests.txt`

---

## Claim 7f: the "Callers" table, and "Only the first and third have a new or changed test; the others already branch on `skip`"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:81-91`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call site of `check_answer` in `scripts/`; only `--approved` and `--git-exec-baseline` were executed. "Its existing tests pass" for `--file-answered` was not re-run.

| Caller | What the code does on the new skip |
|---|---|
| `approval()` | `"skip $1: "*) MERGE_WHY="$1 does not approve this merge: ${r#"skip $1: "}"; return 1` |
| `file_cleared` | needs an answers-file suffix: `if [[ -z "$n" \|\| "$raw" == "$r" ]]` refuses. An answered entry never prints that suffix, before or after |
| `ges_baseline` | `"skip $1: "*) … ges_refuse` |
| `board-collect.sh` | `keep\ *\|drop\ *\|done\ *\|unrecognized\ *) continue`; anything else but `open` gives `UNREADABLE $id (check_answer: $r)` |
| `board-answer.sh` | `*) nope "${r#skip }"`, where an answered entry gave `already ANSWERED`. Its check after writing concerns an open entry, which a refused range already stopped by row 23 |
| `rubric-check.sh` | only `keep`, `drop`, `done` and `unrecognized` set `qdone=y`, so a skip leaves the row open |
| `approval-reask-scan.sh` | `cannot-tell: $pid's answer cannot be read (…)` |

No script that calls the function is missing. The table leaves out one consumer: `scripts/dev-cycle.sh:259`'s own `--check-answer`, read by the skill's step 7. There a `skip` goes to "the record and the final message", so an answered blocked, stopped or merge entry hit by row 26 is no longer acted on.

**Evidence:** `scripts/build-loop.sh:1990-2008`, `scripts/build-loop.sh:3053-3064`, `scripts/lib/git-exec-state.sh:130-150`, `scripts/lib/board-collect.sh:211-220`, `scripts/lib/board-answer.sh:233-246`, `scripts/lib/board-answer.sh:281-283`, `scripts/lib/rubric-check.sh:323-338`, `scripts/approval-reask-scan.sh:297-304`

---

## Claim 7g: "Docs that recorded the old reading as right, changed: [c2 doc] (two places) and [range-line doc] (one note). Rubric row A32 and its override-log row are records … and stay as they are."

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness of the list, by grep for "range line" and "refused range" over docs, skills, scripts, guides, workflows, tests and hooks; `docs/reviews/` files other than A32 and the override log were taken as records and not each read.

The three edits are as described. The list misses `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`, which still states the old reading in the present tense (Claim 6). Either note it there or name it here as a record left alone.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`, `docs/reviews/override-log.md:1177`

---

## Claim 7h: "Every ID in both questions files (458) … old code and new … byte-identical (`cmp`). The only range line in the answers files is `Q-463..469: [1]` … No answers file was edited."

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main at 11493706; does not cover answers files added later.

My rerun gave 458 IDs, 458 lines each, and `cmp` identical. My output also equals the author's `after.txt`. The single range line is `docs/human-author/answers-12-14-26.txt:9`. The diff touches no answers file.

**Evidence:** `FC/logs/ids.log`, `docs/human-author/answers-12-14-26.txt:9`

---

## Claim 7i: the timing figures ("before 1.41 to 1.66 s wall … after 1.40 to 1.52 s")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:101`
**Type:** Performance
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the numbers only; the mechanism beside them ("A git blame is added only for an answered entry that such a line contradicts") is confirmed by code.

I did not re-run the timing: the brief asked for light load, and the load average was about 26. No captured output from the author's run was found; the script `time.sh` exists and matches the description. The live-entry count of 7 is right. To verify, run `time.sh` on a quiet machine and keep its output.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1641-1645`

---

## Claim 7j: the row 76 check, the Gotchas and the "For the dev cycle" items

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:103-125`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP grep result, the four FP glosses, the HINT-clearing note, the `Q-1..2:` then `[2]` limit and `entry_at`'s unreadable-file rule; does not establish when the next image release happens.

- The grep finds FP-197, 200, 207 and 208, plus the new 214.
- `Q-1..2:` followed by `[2]` reads `keep Q-1` in the new bats case, which passes.
- Clearing matters because row 18's test reads `$t`, and the code does `res=unrecognized; t=""`.
- `entry_at` skips an unreadable file with `|| continue`.
- Row 76: see Claim 1.

**Evidence:** `docs/failure-patterns.md:339-356`, `scripts/lib/dev-cycle-read.sh:1549-1561`, `scripts/lib/dev-cycle-read.sh:1651`, `FC/logs/tests.txt`

---

## Claim 7k: "About 120 changed lines outside `docs/`."

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:118`
**Type:** Configuration
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count at a6df247a; has no behavioural consequence.

`git diff --numstat main...HEAD -- . ':!docs'` sums to 125 added and 17 removed, 142 changed (paraphrased — no quote available because the figures are a sum over six numstat rows). "About 125 added, 17 removed" is precise.

**Evidence:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:118`

---

## Claim 11: "against a recorded keep, drop or done, a range line outside them is a skip when its text starts with another option (row 26), else as a prose line."

**Location:** `scripts/dev-cycle.sh:96-98`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence against all four limits that "them" refers to; does not affect the open-entry half of the paragraph.

"Them" is the list just above, and it includes "only for an entry on main when that line last changed" (`scripts/dev-cycle.sh:92-94`). The sentence holds for the other limits and is reversed for that one:

- With `Q-1..9: [2]` on main and Q-8 filed later as `[1]`, HEAD prints `keep Q-8`, not a skip.
- That plain line is also no line at all for Q-8, not "a prose line" (row 24's rule).
- A refused line that does not reach the entry also prints `keep` (new bats case).

The pointer to row 26 leads to the right rule. Precise version: "a range line outside the first three limits is a skip when its text starts with another option and the entry was on main when it last changed, or it cannot be dated (row 26)".

**Evidence:** `scripts/dev-cycle.sh:89-99`, `FC/logs/probe-new.txt` ("plain range, entry filed later"), `scripts/lib/dev-cycle-read.sh:1624-1655`

---

## Claim 12: ANSWERS_FILE_AWK's and answers_index's comments (range row format, HINT's meaning, "a range's next line is never a HINT", "check_answer dates a refused range line itself, only when row 26 needs it")

**Location:** `scripts/lib/dev-cycle-read.sh:1238-1252`, `scripts/lib/dev-cycle-read.sh:1305-1312`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed sentences and the older ones around them; found none stale.

`hint[nrows + 1] = option(r)` runs for every range row whatever its RESULT, and nothing later writes a range row's hint. HINT on a plain range row has no effect, since row 18 needs `res == unrecognized`. `line_commit` is called in `answers_index` only for a plain option, and in `check_answer` only inside the row 26 test.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1292`, `scripts/lib/dev-cycle-read.sh:1637-1652`, `FC/logs/probe-new.txt`

---

## Claim 13: Terms, "R its RESULT and K the commit that last changed that line (answers_index's COMMIT)"

**Location:** `scripts/lib/dev-cycle-read.sh:1396-1397`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthetical naming K's source; K's meaning is right everywhere it is used.

This older sentence was complete when only row 24 used K. Row 26 now also uses K, and for a refused range `answers_index`'s COMMIT is `-` ("and "-" for any other row"). `check_answer` finds K itself: `elif ! k="$(line_commit "$p" "$l")"`. Precise version: "(answers_index's COMMIT; for a refused range line, line_commit's, row 26)". The next clause defines "does not reach" only for R keep, drop or done, but row 26 states its own test in full, so nothing is contradicted.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1396-1403`, `scripts/lib/dev-cycle-read.sh:1439`, `scripts/lib/dev-cycle-read.sh:1642-1645`

---

## Claim 14: "The first row that matches decides, with five qualifiers …", and rows 16 to 20, 22, 23 and 24 as they now read

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1413`, contract-table rows 16-24
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the evaluation order and these rows' text; rows 1 to 15 were not re-run, their code being unchanged.

The five are rows 3-9, rows 16-18, row 23, row 26, and rows 24/25 then 19/20 after the walk. The code follows that order: row 16's test, then the range branch (24's note, 23 or 26), then 17, then 18, then after the loop 24, 25, 19 and 20.

| Row | Still true after the change |
|---|---|
| 16, 23, 24 | yes; they need H open and row 26 needs H answered, so they cannot compete with it |
| 17 | yes; a refused range with H's option or none, or no reach, still disagrees with another file line as `unrecognized (a range line that WHY)` (E2). A pair of earlier lines that disagree still stops first |
| 18 | yes; a range line never reaches it with a HINT, because `t=""` |
| 19, 20 | yes; both run after the walk, so row 26 wins for its line. Row 20 still answers a refused line with the same option |
| 22 | yes; "every file line agreeing" no longer includes a refused range with another option that reaches ID |

**Evidence:** `scripts/lib/dev-cycle-read.sh:1604-1682`, `FC/logs/probe-new.txt`, `FC/logs/tests.txt`

---

## Claim 15: contract-table row 26 (conditions, printed text, tests) and legend t23, t24

**Location:** `scripts/lib/dev-cycle-read.sh:1439`, `scripts/lib/dev-cycle-read.sh:1470-1471`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers H keep, drop and done against every other HINT for R order, wide, noted and unrecognized, R undated with H drop, plus reach, no reach and no date; other undated combinations were read, not run by me (the new bats case runs undated with H keep).

The printed text matches the table exactly, for example `skip Q-3: its entry in docs/working/questions.md reads done but docs/human-author/answers-10-13-26.txt:1 has keep (a range line that ends below its start)`. It also fires for an answered entry with no `Opened:` date, consistent with "not passed over". The contract-table bats case passes, and t20, t23 and t24 each exercise the row.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1637-1653`, `FC/logs/probe-new.txt`, `FC/logs/tests.txt`

---

## Claim 16: the "Why" and "Known limits of row 26" text, including "one git blame cannot date is not known to miss ID", and the inline comments in the branch

**Location:** `scripts/lib/dev-cycle-read.sh:1474-1476`, `scripts/lib/dev-cycle-read.sh:1501-1514`, `scripts/lib/dev-cycle-read.sh:1624-1625`, `scripts/lib/dev-cycle-read.sh:1642-1643`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated behaviour and limit; "stays prose" for H's own option includes prose's rows 17 and 20, so it is not a promise that the recorded answer always stands.

- **Undated:** `if [[ "$res" == undated ]]; then k=""` leads to a skip through `[[ -z "$k" ]]`. With no commit, `entry_at` has nothing to test, so "not known to miss" is exact.
- **Answer recorded later:** still a skip until the line changes (E2).
- **Nothing after the colon, and `no, [2]`:** both `keep` (new bats case).
- **`2 of these are wrong`:** `keep`; `2 - hold` is a skip. Both follow the option rule.
- **"no other entry pays for a git blame":** the call is inside the test that H and HINT are different options.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1637-1653`, `FC/logs/probe-new.txt`, `FC/logs/tests.txt`

---

## Claim 17: section 7c's text is still true ("A `refuse baseline:` line that names an answers file line (… or one that disagrees with the entry's recorded answer …) goes in the record and the final message")

**Location:** `skills/dev-cycle/SKILL.md:451-453`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 7c's sentences that touch the reader or a refusal; does not cover its instructions on filing entries.

The new refusal names the answers file and line and a disagreement with the recorded answer, so it falls under that sentence and not "one agent work item". 7c's example, `such as a later Q-NNN: [2]`, is an example only. The filter statement ("writes only when `--check-answer` prints `keep Q-NNN`") held over the 121-case corpus.

**Evidence:** `skills/dev-cycle/SKILL.md:452`, `scripts/lib/git-exec-state.sh:130-150`, `FC/logs/corpus-count.txt`

---

## Claim 18: "Such a refused range line is also a `skip` for an entry it spans that already holds `keep`, `drop` or `done`, when its text starts with another option and the entry was on main when the line was last changed; with the same option or none it leaves the recorded answer standing."

**Location:** `skills/dev-cycle/SKILL.md:1036-1038`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both halves of the sentence for answered entries; does not establish how often the exceptions arise.

The first half is right, but it omits that a line git cannot date is also a skip. The second half has an exception on the path this same step creates, an entry the cycle closed from that range line:

- Close Q-1 as `Q-1: [1] (from …:1)` from `Q-1..2: [1]`.
- The owner then adds `thanks` under the line. Same option, now refused.
- HEAD prints `skip Q-1: … records "Q-1: [1] (from …)", but no line of that answers file … reads that option for Q-1 now (…)`. This is row 20, not a standing answer.

It is also a skip when another file line reads that option (row 17). Earlier text in step 7 does cover the first case: "so does an entry closed from a file (above) whose cited file no longer has a line for it reading that option". The two sentences read together are therefore right, and this one alone is not. Precise version: "with the same option or none it counts as prose (so an entry closed from that line is a `skip`, as above)".

**Evidence:** `FC/logs/probe-new.txt` ("closed from range, note added under same option"), `scripts/lib/dev-cycle-read.sh:1651-1652`, `test/scripts/dev-cycle.bats:1384-1385`

---

## Claim 19: test titles and comments in the three bats files

**Location:** `test/scripts/dev-cycle.bats:1330`, `test/scripts/build-loop-merge.bats:359`, `test/scripts/git-exec-state.bats:220`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers titles and inline comments; the `dev-cycle.bats` title alone carries the verdict, and the other two files' text is accurate.

The `dev-cycle.bats` title says "with the same option, none, or no reach it changes nothing". That test's own last assertion has a refused line with the same option producing row 20's skip, and its comment says so: "the same option, refused, is still row 20's skip". The title holds when read as "row 26 changes nothing". All inline comments match what the assertions run.

**Evidence:** `test/scripts/dev-cycle.bats:1330`, `test/scripts/dev-cycle.bats:1377-1386`, `FC/logs/tests.txt`

---

## Claim 20: commit message of a6df247a

**Location:** commit a6df247a
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every factual sentence; the "no date" case is not separately described as conditional on reach being unknown, which is not a contradiction.

"The old --merge --approved landed the merge in the new test's case" was reproduced (E3). Both design notes match the code: an inverted range covers the entries between its ends, and nothing asks which came first.

**Evidence:** `FC/logs/tests.txt`, `FC/logs/probe-new.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 6** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`): still says a refused range line beside `[1]` reads `keep` and writes the baseline; the branch changed that.

### Mostly Accurate
- **Claim 18** (`skills/dev-cycle/SKILL.md:1038`): "with the same option or none it leaves the recorded answer standing" is false for an entry closed from that line (row 20) or beside another file line (row 17). The undated case is also omitted.
- **Claim 11** (`scripts/dev-cycle.sh:96-98`): "outside them" includes the on-main limit, where the recorded answer stands instead of a skip.
- **Claim 13** (`scripts/lib/dev-cycle-read.sh:1397`): K is not `answers_index`'s COMMIT for a refused range line; `check_answer` finds it.
- **Claim 5** (`docs/working/research-2026-12-15-answers-file-range-line.md:70`): omits the reach condition.
- **Claim 7g** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:93`): the list of docs holding the old reading misses the one in Claim 6.
- **Claim 7a** (same file, `:9`): for `undated` the option was dropped in bash (`answers_index`), not the awk.
- **Claim 7b** (same file, `:14`): the new reading also rewords some existing skips.
- **Claim 7k** (same file, `:118`): 125 added and 17 removed, not "about 120 changed".
- **Claim 19** (`test/scripts/dev-cycle.bats:1330`): the title's "changes nothing" for the same option conflicts with the test's own last case.

### Unverifiable
- **Claim 7i** (same research doc, `:101`): the timing figures were not re-run, because of machine load; a quiet run of `time.sh` with saved output would settle it.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format, returned whole in the final message, with `Commit: a6df247a` at the top.
- **Answered:** all six listed groups. I executed row 26, the row order, the before/after comparison over 458 IDs, the old-code failures and the 65/17 counts. `check_answer`'s callers were checked by reading, and no calling script is missing from the table.
- **Out of scope:** whether the design choices are right; full suite runs; the live behaviour of the Gradle host; `docs/reviews/` records other than A32 and the override log. Numbering skips 8 to 10 because the research doc's claims are grouped as 7a to 7k. I wrote nothing in the checkout.
- **Escalate:**
  - The Callers table omits step 7's own use of `--check-answer`: an answered merge, blocked or stopped entry hit by row 26 is no longer acted on. That is the intended effect, but it is not written there.
  - The brief's status line still says `open` at a6df247a, and its criteria ask the merging change to set it to `done`.
