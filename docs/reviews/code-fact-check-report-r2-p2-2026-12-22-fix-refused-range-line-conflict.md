Commit: dc0a1cb9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (branch fix/refused-range-line-conflict)
**Scope:** `git diff main...HEAD` at dc0a1cb9, full branch (pass-1 artifacts under docs/reviews/ read as context; the five new override-log rows checked)
**Checked:** 2026-12-22
**Total claims checked:** 32
**Summary:** 21 verified, 8 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

The total counts claim sections; 16a/16b and 26a/26b are separate sections. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

**Execution provenance.** All runs were on 2026-12-22 (PST), on a machine at load about 45. `S` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict`. "Old" is `S/old`; its `scripts/dev-cycle.sh` and `scripts/lib/dev-cycle-read.sh` are byte-identical to 0826f604 (`cmp`).

| Log | Command | cwd | Exit | Time |
|---|---|---|---|---|
| **P** `S/fc2/9ET58w/probe.out` | `timeout 300 bash probe.bash S/old` (old and new `--check-answer` on throwaway repos) | `S/fc2/9ET58w` | 0 | 20:02:33 |
| **E** `S/fc2/9ET58w/entry.out` | `timeout 100 bash entry.bash` (`entry_at` called directly) | same | 0 | 20:02:50 |
| **Y** `S/fc2/9ET58w/sym.out` | `timeout 60 bash sym.bash` | same | not captured (piped to `tee`) | 20:09:37 |
| **N1, N2, N4** `S/fc2/zjdbhC/new{1,2,4}.out` | `bats -f` on the new dev-cycle case, the new build-loop-merge case and the contract-table case | checkout `test/scripts` | 0, 0, 0 | 20:02:51 to 20:03:46 |
| **O1, O2** `S/fc2/zjdbhC/old{1,2}.out` | the same two new cases on old code | `S/fc2/zjdbhC/oldt/test/scripts` | 1, 1 | same |
| **N3, O3** `S/fc2/WyNj94/new3.out`, `old3.out`, tallies `tally.new`, `tally` | `bats -f 'accept rule is a filter' git-exec-state.bats`, a copy with one line added to tally outcomes, on new and old code | `S/fc2/WyNj94/{newt,oldt}/test/scripts` | 0, 1 | from 20:03:46 |
| **T** `S/fc2/ObA0KW/t.out`, `o.txt`, `n.txt` | `timeout 170 bash t.bash` (3 alternating timings; all 458 IDs, old and new, `cmp`) | the checkout | 0 | 20:07:27 to 20:09:25 |
| **A** `S/fc2/zjdbhC/adv.out` | `timeout 170 bats -f 'past an open red while the rubric check is advisory' build-loop-merge.bats` | checkout `test/scripts` | 0 | 20:10:24 |

---

## Claim 1: decision-log row 76, "**Amended 2026-12-22 (Q-393):** the watch named above as open was answered on 2026-12-15 … which replaced the b0570f92 wording cited above."

**Location:** `docs/decisions/log.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every sentence against the four named sources; does not establish today's behaviour of the Gradle front end.
**Legibility-target:** for-orchestrator-synthesis

- The probe output matches: `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`. The three outside Hosts each read `fronted=[403 …] direct=[200 …]` (`docs/human-author/answers-12-15-26.txt`, filed there under Q-458).
- Watch Q-393 is ANSWERED, and its correction says the name fronts "to Gradle's own plugin portal, a host already on the Android profile, so it adds no reach" (`docs/working/watching.md:423`).
- The profile at 34e17cbb states the same limits, including "A Host nobody tried, such as another Gradle site, is not covered."
- The file at `34e17cbb^1` is identical to the file at b0570f92, so "replaced the b0570f92 wording" is exact (paraphrased — no quote available because it is an empty `diff`).

**Evidence:** `docs/human-author/answers-12-15-26.txt`, `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt`

---

## Claim 2: FP-214, "…left-the-recorded-answer-standing-so-an-approved-merge-could-land-after-the-owner-took-it-back"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old gate landing a merge past a `[2]` range line with text under it; does not establish that this ever happened in a real repo.
**Legibility-target:** for-orchestrator-synthesis

Old code printed `merged docs/working/briefs/2026-10-01-x.md 99ec7fac…` with exit status 0, one commit after the `answers` commit (O2). The new code refuses (N2).

**Evidence:** `S/fc2/zjdbhC/old2.out`, `S/fc2/zjdbhC/new2.out`

---

## Claim 3: override-log rows 1, 2, 4 and 5 of 2026-12-22

**Location:** `docs/reviews/override-log.md:1179`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviours and the figure's source; does not re-measure "about 60 ms a pair".
**Legibility-target:** for-orchestrator-synthesis

- Row 1: `Q-1...3: [2]` leaves `keep Q-1` on both old and new code (P, case E).
- Row 2: line 1657 calls `line_commit` per entry inside `check_answer`'s walk. The 60 ms figure is the pass-1 performance review's own.
- Row 4: the new bats case asserts `keep Q-5` for an entry that reached main after the line (N1).
- Row 5: rows 23, 24 and 26 are the range branch of `check_answer` (paraphrased — no quote available because it describes the shape of one long branch).

**Evidence:** `docs/reviews/override-log.md:1179-1183`, `S/fc2/9ET58w/probe.out`, `S/fc2/zjdbhC/new1.out`

---

## Claim 4: override-log row 3, "Named in the known limits."

**Location:** `docs/reviews/override-log.md:1181`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the contract names the two cases; does not dispute the behaviour, which is correct.
**Legibility-target:** for-author

Both cases are named, but in the sentence before the limits begin: "it stays prose, as does one with H's own option (an exception after it included: "[1], except Q-2") or none, a [4] too. Known limits of row 26: …" (`scripts/lib/dev-cycle-read.sh:1508-1511`). Precise version: "Named in the contract's Why text for row 26."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1508-1511`

---

## Claim 5: the dated notes in the c2 doc and the answer-filter doc, with "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `:313`; `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed reading, the counts and the corpus case; does not re-check the older counts (114 and 116 cases).
**Legibility-target:** for-orchestrator-synthesis

- New code: 65 written, 39 declined, 17 refused (121 cases). Old code: 66, 39 and 16.
- "A refused range line with no option at the start of its text is still prose" holds (P, cases B and E2).

**Evidence:** `S/fc2/WyNj94/tally.new`, `S/fc2/WyNj94/tally`, `S/fc2/WyNj94/old3.out`, `S/fc2/9ET58w/probe.out`

---

## Claim 6: the dated note in the range-line doc, "(Changed 2026-12-22 … The next paragraph holds for every other refused range line.)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers refused range lines against an answered entry; does not cover plain range lines (Claim 7).
**Legibility-target:** for-orchestrator-synthesis

A refused line with the recorded option still meets row 17 beside another file line (P, case D) and row 20 when the entry's closing line cites it (P, case F3), as the next paragraph says.

**Evidence:** `S/fc2/9ET58w/probe.out`

---

## Claim 7: "a range line is a line for an entry only if the entry's heading was in a questions file at the commit that last changed that line (git blame); for any other entry it is no line at all"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:67`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a plain range line, an answered entry and a questions file unreadable at that commit; the row still holds in every other case.
**Legibility-target:** for-author

The branch changed this for answered entries. The condition is now `entry_at "$k" "$a" || [[ $? == 2 && "$hit" != open ]] || {…continue; }` (`scripts/lib/dev-cycle-read.sh:1649`), so a line whose reach cannot be told counts. The note three lines below covers refused lines only.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1646-1649`, `S/fc2/9ET58w/probe.out` (case G), `S/fc2/zjdbhC/new1.out`

---

## Claim 8: research doc "What exists" and root cause ("the option was thrown away (in the awk, or in `answers_index` for an undated line)")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new awk, `answers_index` and `check_answer`; does not address other causes of a dropped answer.
**Legibility-target:** for-orchestrator-synthesis

The old awk set `hint[nrows + 1] = ""` for every range row. `answers_index` replaces an undatable option (`k=-; res=undated`), and the old refused branch set only `res=unrecognized` (both from the diff). Rows 17 and 20 were the only loud paths left (paraphrased — no quote available because it is inferred from the whole walk).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1264-1298`, `:1370`, `:1640-1690`

---

## Claim 9: "the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (row 17's, on the refused line)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers refused range lines; does not cover plain range lines, where the branch can also turn a skip into `keep` (Claim 11).
**Legibility-target:** for-author

The direction is right, but the parenthesis is incomplete: row 20's skip is reworded too. For a cited closing line edited to `[2] or so`, old code printed row 20's `records "Q-1: [1] (from …)", but no line…`. New code prints row 26's `reads keep but …:1 has drop` (P, case F). The doc says so itself under "An entry closed from an answers file". Precise version: "row 17's or row 20's".

**Evidence:** `S/fc2/9ET58w/probe.out`

---

## Claim 10: the Reproduction section and the "Which refusals conflict" table

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three failures on old code, the three passes on new code and each table row; "recorded answer stands" does not mean rows 17 and 20 can never fire.
**Legibility-target:** for-orchestrator-synthesis

- On old code the first case fails at its first assertion with `got:  keep Q-1`. The merge case prints `merged …`. The corpus case prints `baseline written: …(--check-answer: keep Q-001)`.
- All three pass on new code. N1 asserts every refusal kind.
- An open entry with an unreadable file at that commit is still row 24's skip (P, case G, Q-2).

**Evidence:** `S/fc2/zjdbhC/old1.out`, `S/fc2/zjdbhC/old2.out`, `S/fc2/WyNj94/old3.out`, `S/fc2/zjdbhC/new1.out`, `S/fc2/9ET58w/probe.out`

---

## Claim 11: "A plain range line had the same hole against an answered entry; it now meets row 19." Also commit f9f80d5f: "both a refused and a plain range line then refuse against an answered entry"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:45`; commit f9f80d5f
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers plain range lines with reach unknown (`entry_at` 2); whether the new `keep` is acceptable is not judged here.
**Legibility-target:** for-author

True when the option differs (N1). When the option is the same, the line does not refuse: it now counts as a file line, and it can end row 20's skip.

The case run: an entry closed `Q-1: [1] (from F:1)`, F:1 a plain `Q-1..3: [1]` last changed in a commit whose questions file had an unclosed fence, repaired since.

- Old code: `skip Q-1: … no line of that answers file … reads that option for Q-1 now (deleted, changed, or the file gone)`
- New code: `keep Q-1`

So the branch turns one existing skip into `keep`. Neither the research doc nor the commit says so, and no test in the diff covers it. The contract's Terms and row 20 do agree with the new output. Precise version: "it now counts as a line for the entry: another option meets row 19, and the same option can satisfy row 20."

**Evidence:** `S/fc2/9ET58w/probe.out` (case G), `scripts/lib/dev-cycle-read.sh:1646-1649`

---

## Claim 12: both design-choice sections and the one-line choices

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements about code; does not judge the choices. "Whichever line comes first" is about the refused line and one other; an earlier pair that disagrees still prints row 17.
**Legibility-target:** for-orchestrator-synthesis

- An unreached refused line stays prose and can still meet row 17 (paraphrased — no quote available because it follows from the fall-through after the reach test).
- Row 26 precedes row 17 in both line orders, and wins over row 20 (N1's last block).
- Row 19 precedes row 20 in the code. The dating is only in row 26's branch.
- The residue: `Q-1: [1]`, `Q-1: seen`, then a refused `[2]` prints row 17 (P, case E3).

**Evidence:** `S/fc2/zjdbhC/new1.out`, `S/fc2/9ET58w/probe.out`, `scripts/lib/dev-cycle-read.sh:1653-1690`

---

## Claim 13: Callers table, "the rubric gate … the row counts as open, so a self-merge is refused"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:88`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the effect of an open rubric row on `--check` and `--merge`; the first half ("the row counts as open") is right.
**Legibility-target:** for-author

The rubric check refuses nothing:

- "Advisory: its "rubric BRIEF: ..." lines never change a verdict or an exit code" (`scripts/lib/rubric-check.sh:4-5`).
- `check_line` calls `rubric_lines` after the verdict, under "its lines come last and change no verdict" (`scripts/build-loop.sh`, end of `check_line`).
- The skill says "a `merged` line still lands past an `open` red" (`skills/dev-cycle/SKILL.md:916`).
- The existing case "--merge lands a self-merge brief past an open red while the rubric check is advisory" passes (A).

Correct effect: the row prints as `open`, and the self-merge still lands.

**Evidence:** `scripts/lib/rubric-check.sh:1-11`, `test/scripts/build-loop-merge.bats:425`, `S/fc2/zjdbhC/adv.out`

---

## Claim 14: the rest of the Callers table, and "Only the first and third have a new or changed test"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:92`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `check_answer` call found by grep in scripts/, hooks/ and skills/; board, re-ask-scan and `--file-answered` effects were read, not run.
**Legibility-target:** for-author

The other seven rows match their callers. Two gaps:

- **A route is missing.** The digest's section 6b also reaches `check_answer`: `l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")" || l=""` (`scripts/lib/landings.sh:91`, run by `scripts/dev-cycle.sh`). It is advisory as well.
- **The test sentence undercounts.** The eighth row's caller, `dev-cycle.sh --check-answer`, is what the new 70-line dev-cycle.bats case runs: `run --separate-stderr bash "$DC" --check-answer "$@"`.

**Evidence:** `scripts/build-loop.sh:1995`, `:3056`; `scripts/lib/board-collect.sh:212-219`; `scripts/lib/board-answer.sh:233-243`, `:281`; `scripts/approval-reask-scan.sh:297-303`; `scripts/lib/git-exec-state.sh:133-143`; `scripts/lib/rubric-check.sh:333`; `scripts/lib/landings.sh:91`

---

## Claim 15: "Every ID in both questions files (458) … byte-identical"; the only range line; "About 125 lines added and 17 removed … the review's fixes add about 40"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's main (11493706) and the diff's line counts; the unchanged output says nothing about future answers files.
**Legibility-target:** for-orchestrator-synthesis

- Re-run: 458 lines each, `cmp` clean.
- Grep over docs/human-author/ finds only `answers-12-14-26.txt:9:Q-463..469: [1]`.
- Outside docs/, a6df247a adds 125 and removes 17; dc0a1cb9 adds 164, so the fixes add 39. No answers file is in the diff.

**Evidence:** `S/fc2/ObA0KW/t.out`, `S/fc2/ObA0KW/o.txt`, `S/fc2/ObA0KW/n.txt`

---

## Claim 16a: "before 1.41 to 1.66 s wall (0.97 to 1.05 s user), after 1.40 to 1.52 s (0.93 to 1.05 s user)", "load average about 36"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:100`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the author's past figures only; the conclusion is Claim 16b.
**Legibility-target:** for-orchestrator-synthesis

No saved output of that run was found. My runs gave 2.40 to 2.72 s wall at load about 45, with 0.97 to 1.07 s user, which is close to the stated user times. Verifying needs the original output.

**Evidence:** `S/fc2/ObA0KW/t.out`

---

## Claim 16b: "No measurable difference." and "identical on old and new code for 10 open entries"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 7 live entries over 3 alternating pairs; the process counts are the pass-1 performance review's, not re-run, and answered entries contradicted by a refused range do cost more.
**Legibility-target:** for-orchestrator-synthesis

Old: 2.444, 2.455 and 2.525 s. New: 2.402, 2.504 and 2.722 s. The ranges overlap. The performance review's table reads "11 cat-file, 2 log, 22 ls-tree | identical" for 10 open entries.

**Evidence:** `S/fc2/ObA0KW/t.out`, `docs/reviews/performance-review-2026-12-22-fix-refused-range-line-conflict.md`

---

## Claim 17: row 76 check, Gotchas, and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:104`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited entries, the stated grep and the two "seen, not changed" shapes; does not verify the roadmap's future state.
**Legibility-target:** for-orchestrator-synthesis

- The grep returns FP-197, FP-200, FP-207 and FP-208, plus the new FP-214.
- `Q-1..3:` with `[2]` on the next line, and `Q-1...3: [2]`, both leave `keep Q-1` (P, cases E2 and E).
- The refused branch clears HINT: `res=unrecognized; t=""` (`scripts/lib/dev-cycle-read.sh`, after the row 26 block).

**Evidence:** `docs/failure-patterns.md:339-356`, `S/fc2/9ET58w/probe.out`

---

## Claim 18: usage text, "A range line refused for its text, order, width or date can be a skip for an answered entry too … (row 26)."

**Location:** `scripts/dev-cycle.sh:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four causes and the surrounding range text; "can be" leaves the reach condition to row 26.
**Legibility-target:** for-orchestrator-synthesis

N1 asserts a skip for each of text (`noted` and trailing), order, width and date.

**Evidence:** `scripts/dev-cycle.sh:90-100`, `S/fc2/zjdbhC/new1.out`

---

## Claim 19: header comments of `ANSWERS_FILE_AWK` and `answers_index` (HINT's two meanings, the row format, who dates a refused line)

**Location:** `scripts/lib/dev-cycle-read.sh:1236`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the awk and `answers_index` in full; does not re-verify `answers_index`'s date rules, which are unchanged.
**Legibility-target:** for-orchestrator-synthesis

`hint[nrows + 1] = option(r)` runs before RESULT is chosen, so HINT holds "whatever RESULT is". `pend = 0` keeps a range's next line out of it. The blame in `answers_index` runs only for `"$res" =~ ^(keep|drop|done)$` (`:1370`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1298`, `:1367-1372`

---

## Claim 20: Terms, "Against an answered entry (H not open) a range line whose R is order, wide, noted, undated or unrecognized is row 26's when its HINT … is another than H and it may reach ID"

**Location:** `scripts/lib/dev-cycle-read.sh:1401`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sentence for an entry answered in prose; the other changed Terms sentences (HINT, K, "does not reach") match the code.
**Legibility-target:** for-author

"H not open" includes H `unrecognized`, and any option is "another than" that, but row 26 does not apply there. The code requires `"$hit" =~ ^(keep|drop|done)$` (`:1653`), and an entry answered `seen` printed `unrecognized Q-3` beside a refused `[2]` (P, case A). Row 26 itself says "H keep, drop or done". Precise version: "is row 26's when H is keep, drop or done, its HINT is another option than H, and it may reach ID".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1401-1408`, `:1653`, `S/fc2/9ET58w/probe.out`

---

## Claim 21: "with five qualifiers …", and rows 16 to 23 and 25

**Location:** `scripts/lib/dev-cycle-read.sh:1409`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers order and conditions as traced through `check_answer`; the tests column of rows 19 and 20 does not list t23, which also pins both, and row 24 is Claim 22.
**Legibility-target:** for-orchestrator-synthesis

The walk's order is row 16, then rows 23/26 by line, then 17, then 18. After the loop come 24, 25, 19, 20 and 21/22 (paraphrased — no quote available because it spans the whole function). Rows 17 and 18 stay true for range lines because the branch sets `res=unrecognized; t=""`. The "bare … unrecognized ID" sentence matches the last line, where `$hit $a` prints without ` from ` only when the entry is not answered from a file while open.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1615-1695`

---

## Claim 22: row 24, "does not reach ID (R keep, drop or done, no entry for ID in a questions file of K)" → "its entry was not in a questions file when that line was last changed"

**Location:** `scripts/lib/dev-cycle-read.sh:1438`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an open entry whose questions file is unreadable at K; the row and its text are right when that file is readable. The printed text is unchanged from main.
**Legibility-target:** for-author

The row also fires when the file at K cannot be read, which the Terms now say but the row does not. The printed reason is then false: with `Q-2`'s entry present at K below an unclosed fence, the output was `its entry was not in a questions file when that line was last changed (commit f5ef51c77ef0)` (P, case G). Refusing is still correct. Precise version of the condition: add "or that cannot be told".

**Evidence:** `S/fc2/9ET58w/probe.out`, `scripts/lib/dev-cycle-read.sh:1646-1649`

---

## Claim 23: row 26 (conditions, printed text, both suffixes, tests) and legend t23, t24

**Location:** `scripts/lib/dev-cycle-read.sh:1440`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five refusal kinds, both suffixes and the legend; "a questions file of K that cannot be read" does not include a symlink there (Claim 26b).
**Legibility-target:** for-orchestrator-synthesis

N1 compares the full printed line for each case, including `, and has no commit git blame can name…` and `, and at its last change (commit $K) a questions file cannot be read, so it may be for Q-1`. The contract-table case passes (N4). t20 is the corpus case that fails on old code (O3).

**Evidence:** `S/fc2/zjdbhC/new1.out`, `S/fc2/zjdbhC/new4.out`, `S/fc2/WyNj94/old3.out`

---

## Claim 24: "Why" and "Known limits" text other than the clearing sentence

**Location:** `scripts/lib/dev-cycle-read.sh:1474`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row 26 rationale, the near-line, bare-range and mid-text limits, and older range sentences re-read for staleness; the single-line limits are unchanged and were not re-run.
**Legibility-target:** for-orchestrator-synthesis

- Near line, bare range, and own option with an exception: each printed `keep` (P, cases E, E2 and D2).
- `Q-1..2: no, [2]` and `[4]` are asserted in N1.
- No older sentence in this block was found stale.

**Evidence:** `S/fc2/9ET58w/probe.out`, `S/fc2/zjdbhC/new1.out`

---

## Claim 25: "a refused range line stands against an answer recorded after it until the owner removes that line or edits it to the recorded option (alone, when the entry's closing line cites that line: row 20), and a line of the entry's own does not clear it"

**Location:** `scripts/lib/dev-cycle-read.sh:1511`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which edits end the skip; "a line of the entry's own does not clear it" is right (P, case C).
**Legibility-target:** for-author

The two named edits are neither the only ones that work nor always enough:

- **Another edit also clears it.** Rewording the line to prose or to `[4]` printed `keep Q-1` (cases B and B2).
- **"Alone" is needed in a second case.** With an own line `Q-1: [1]` present, editing the range to `[1], thanks` still skips, by row 17: `:1 reads keep but :2 reads unrecognized` (case D).
- **Removal is not enough when the closing line cites that line.** Row 20's skip follows (case F2).

Precise version: "until the owner removes it or edits it so its text no longer starts with another option; a skip by row 17 (another file line reads an option) or row 20 (the closing line cites it) can then remain unless the line holds the recorded option alone".

**Evidence:** `S/fc2/9ET58w/probe.out`

---

## Claim 26a: `entry_at`'s results 0 and 2

**Location:** `scripts/lib/dev-cycle-read.sh:1556`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 18 direct calls; result 1 for a non-regular file is Claim 26b.
**Legibility-target:** for-orchestrator-synthesis

- Returned 2: unclosed fence, odd fence, open comment, stray CR, NUL, BOM, a heading inside a fence, a duplicate heading, a directory at the path, a missing blob, a missing commit.
- Returned 0: the entry in either file, including when the other file is refused, which matches "no file read holds it" as the condition for 2.
- Returned 1: a file missing at the commit, or read without the entry.

**Evidence:** `S/fc2/9ET58w/entry.out`

---

## Claim 26b: "1 when it is known not to be (each file read and without it, or missing from COMMIT)"

**Location:** `scripts/lib/dev-cycle-read.sh:1557`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a questions file that is a symlink at COMMIT; right for the missing and plain-file cases. How likely this is was not assessed.
**Legibility-target:** for-author

`git cat-file blob` succeeds on a symlink and returns its target path as text, so `entry_at` returns 1 though no questions file was read. `check_answer` itself refuses that shape on main (row 3). End to end, a refused `[2]` whose commit had questions.md as a symlink, repaired since, printed `keep Q-1`, the silent reading the third result was added to stop. Precise version: name the exception, or say the test is of blobs and not of regular files.

**Evidence:** `S/fc2/9ET58w/entry.out`, `S/fc2/9ET58w/sym.out`, `scripts/lib/dev-cycle-read.sh:1561-1571`

---

## Claim 27: inline comments at both `entry_at` call sites and at the HINT-clearing line

**Location:** `scripts/lib/dev-cycle-read.sh:1646`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comments against the branch; "so a conflict refuses (row 19)" says nothing of the same-option effect in Claim 11.
**Legibility-target:** for-orchestrator-synthesis

- First site: `[[ $? == 2 && "$hit" != open ]]` lets result 2 through for an answered entry only.
- Second site: `x=0; [[ -z "$k" ]] || entry_at "$k" "$a" || x=$?`, then `if [[ "$x" != 1 ]]` refuses on 0, on 2 and on no date (`:1658-1659`).
- `undated` skips a second blame through `k=""` (`:1656`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1629-1668`

---

## Claim 28: the skill's step 7 sentence, and section 7c's text

**Location:** `skills/dev-cycle/SKILL.md:1036`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new sentence and 7c's statements about the reader; "counts as prose otherwise" still allows rows 17 and 20 to print a skip.
**Legibility-target:** for-orchestrator-synthesis

7c still holds. A `refuse baseline:` line "that names an answers file line (… or one that disagrees with the entry's recorded answer …)" covers row 26's text, and the mode now refuses there (N3). Its `keep Q-NNN from PATH:LINE` sentence is about `Q-NNN:` lines, which did not change.

**Evidence:** `skills/dev-cycle/SKILL.md:451-452`, `:1023-1039`, `S/fc2/WyNj94/new3.out`

---

## Claim 29: test titles and comments in the three bats files

**Location:** `test/scripts/dev-cycle.bats:1330`, `test/scripts/build-loop-merge.bats:359`, `test/scripts/git-exec-state.bats:220`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title and comment against its assertions; does not establish coverage of Claims 11 and 26b, which no case holds.
**Legibility-target:** for-orchestrator-synthesis

All three cases pass on the branch and fail on old code. Each comment matches the block under it (paraphrased — no quote available because it covers about a dozen comments).

**Evidence:** `S/fc2/zjdbhC/new1.out`, `S/fc2/zjdbhC/new2.out`, `S/fc2/WyNj94/new3.out`

---

## Claim 30: commit messages a6df247a and dc0a1cb9, and the rest of f9f80d5f

**Location:** commits a6df247a, f9f80d5f, dc0a1cb9
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all but f9f80d5f's "both … then refuse" sentence (Claim 11); the usage and skill sentences still give a short form of the rule beside the pointer to row 26.
**Legibility-target:** for-orchestrator-synthesis

"The old --merge --approved landed the merge in the new test's case" is O2. dc0a1cb9's recount is right: the pass-1 report has 27 claim sections (16 Verified, 9 Mostly accurate, 1 Stale, 1 Unverifiable).

**Evidence:** `S/fc2/zjdbhC/old2.out`, `docs/reviews/code-fact-check-report-2026-12-22-fix-refused-range-line-conflict.md:10-11`

---

## Claims Requiring Attention

### Incorrect
- **Claim 13** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:88`): the rubric check is advisory. An open row prints as open and the self-merge still lands.

### Stale
- **Claim 7** (`docs/working/research-2026-12-15-answers-file-range-line.md:67`): a plain range line now also counts for an answered entry when its reach cannot be told.

### Mostly Accurate
- **Claim 4** (`docs/reviews/override-log.md:1181`): the two cases are named in the Why text, just before "Known limits of row 26".
- **Claim 9** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:14`): row 20's skip is reworded too.
- **Claim 11** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:45`; commit f9f80d5f): a plain range with the same option does not refuse, and can turn row 20's skip into `keep`.
- **Claim 14** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:92`): add the digest's section 6b as a caller; the `--check-answer` row has a new test too.
- **Claim 20** (`scripts/lib/dev-cycle-read.sh:1401`): say H is keep, drop or done, not only "not open".
- **Claim 22** (`scripts/lib/dev-cycle-read.sh:1438`): row 24 also fires when the file at K cannot be read, and its printed reason is then false.
- **Claim 25** (`scripts/lib/dev-cycle-read.sh:1511`): rewording to prose or `[4]` also clears the skip; "alone" is also needed beside another file line; removal leaves row 20's skip when the line is cited.
- **Claim 26b** (`scripts/lib/dev-cycle-read.sh:1557`): a questions file that is a symlink at the commit reads as "known not to be", and the retraction stays silent.

### Unverifiable
- **Claim 16a** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:100`): needs the original timing output; the conclusion (16b) holds on a re-run.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's format, returned whole in your final message, with a line `Commit: dc0a1cb9` at the top."
- **Answered:** Yes. All six listed areas were checked, by execution where the claim could be run.
- **Out of scope:** code quality and design choices; the pass-1 review artifacts, apart from the tally and the override-log rows; full suite runs (single cases only); the board, re-ask-scan and `--file-answered` effects, which I read and did not run.
- **Escalate:** two behaviours for the reviewers, beyond wording.
  1. **Claim 11:** the branch turns one case that refused on main into `keep`, with no test and no mention in the research doc.
  2. **Claim 26b:** the "cannot be told" fix does not cover a questions file that was a symlink at the line's commit. This is a rare shape.
- **State left behind:** the checkout was only read and its status is clean. My probe processes have exited. Other replicates' processes were still running and I left them alone.
