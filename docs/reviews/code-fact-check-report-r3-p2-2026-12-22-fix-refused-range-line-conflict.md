Commit: dc0a1cb9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (claude-workflows)
**Scope:** `git diff main...HEAD` at dc0a1cb9 (merge base 0826f604), full branch; one of three independent replicates. Pass 1's review artifacts under docs/reviews/ were read as context only, except the five new override-log rows.
**Checked:** 2026-12-22
**Total claims checked:** 24
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The contract table, `entry_at`'s comment, the usage text, the skill sentence and decision-log row 76 match the code and sources. One statement is wrong: the research doc says an open rubric row refuses a self-merge, but that check is advisory (Claim 8).

No claim matches a logged entry in `docs/reviews/hallucination-patterns.md`. Claim 8 could be a new entry, since it describes a refusal that does not exist. I wrote nothing to the repository, so that is the orchestrator's call.

**Execution provenance.** D = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/fc2/CxhE2H`. `D/new` is a `git archive` of dc0a1cb9. `D/oldt` is one of 0826f604 with HEAD's three changed bats files copied in; its `scripts/` is identical to the supplied `old/scripts`. In `D/new`'s copy of `git-exec-state.bats` I added one line that prints the case counters. Times are 2026-12-22, -08:00.

| Run | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| P | `bash probe.sh D` (fixture repo, about 35 readings) | D | 0 | 20:06:23 | `D/logs/probe2.txt` |
| S | `bash suites.sh D` (`bats -f PATTERN FILE`, 9 single tests) | D/{new,oldt}/test/scripts | new: 0 each; oldt: 1 each | from 20:02:58 | `D/logs/suites.txt` |
| B | `bash ba2.sh D` (all 458 IDs old and new, `cmp`, then timing) | the checkout, read only | 0 | 20:10:16 | `D/logs/ba2.txt` |
| R | `bats -f 'past an open red while the rubric check is advisory' build-loop-merge.bats` | D/new/test/scripts | 0 | 20:13:27 | `D/logs/rubric.txt` |

A first run of `probe.sh` was void: its fixture lost its directories after `git rm`. A first run of the ID comparison hit my timeout. Neither is used here.

---

## Claim 1: Decision-log row 76, "Amended 2026-12-22 (Q-393) ..."

**Location:** `docs/decisions/log.md:99`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every sentence of the amendment against the files it cites; does not establish how the hosts behave today, since the probe was not re-run.

- **Probe output:** `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]` (`docs/human-author/answers-12-15-26.txt`, under Q-458). The three outside Hosts each read `fronted=[403 <title>403 Forbidden]` and `direct=[200 ...]`.
- **Watch Q-393:** `**Status:** ANSWERED`. Its 2026-12-15 correction says the name "does front, to Gradle's own plugin portal, a host already on the Android profile, so it adds no reach" (`docs/working/watching.md:414`, `:423`).
- **Profile:** it lists `plugins.gradle.org` and says "A Host nobody tried, such as another Gradle site, is not covered" (`devcontainer-config/egress/android.txt`).
- **"replaced the b0570f92 wording":** the file at `34e17cbb^1` is identical to the file at b0570f92 (`diff` empty), and `git diff 34e17cbb^1 34e17cbb` rewrites that paragraph.

**Evidence:** `docs/human-author/answers-12-15-26.txt`, `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt`, commit 34e17cbb

---

## Claim 2: FP-214, "... left the recorded answer standing so an approved merge could land after the owner took it back"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom, the cause class and the ref path; does not list the other refusal kinds (width, order, date), which had the same fault.

On the old code, `--merge --approved Q-001` printed `merged docs/working/briefs/2026-10-01-x.md ...` with status 0, one commit after the owner's `Q-001..002: [2]` (run S). The ID is the next free one, and the ref exists.

**Evidence:** `D/logs/suites.txt`, `docs/failure-patterns.md:355-356`

---

## Claim 3: The five new override-log rows

**Location:** `docs/reviews/override-log.md:1179-1183`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviours stated, the rubric and critic references and "No such line exists"; does not endorse the dispositions, and the 60 ms figure is the performance critic's, not re-measured.

- **Near lines:** `Q-1...2: [2]`, `Q-1-2: [2]` and `Q-1..2 : [2]` each printed `keep Q-1` (run P, G cases).
- **Exceptions:** `[1], except Q-1: [2]` and `[4]` also printed `keep Q-1`.
- **References:** rubric rows A2, C5, C6, C7 and C8 match the critics' findings by number (paraphrased — no quote available because the match spans five documents).
- **"No such line exists":** the only range line in the owner's answers files is `Q-463..469: [1]`.
- **Placement nit:** row 3 says its cases are "Named in the known limits". The text sits just before the words "Known limits of row 26" (`scripts/lib/dev-cycle-read.sh:1508-1511`).

**Evidence:** `D/logs/probe2.txt`, `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md`

---

## Claim 4: The dated notes in the three older research docs

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `:313`; `docs/working/research-2026-12-15-answers-file-range-line.md:70`; `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Behavioral / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the notes and the corpus counts "65 write and 17 refuse"; the 39 declines were not counted separately, so 17 is 121 less 65 less the doc's 39.

My counter line printed `COUNTS NT=121 NW=65` in the corpus test, which passed. The one changed case moved from write to refuse, as the note says. A grep for "range line" and "refused range" over docs, guides, skills, workflows and scripts found no other undated sentence giving the old reading (paraphrased — no quote available because the claim is about absence).

**Evidence:** `D/logs/suites.txt`, `test/scripts/git-exec-state.bats:219-221`

---

## Claim 5: "This is the root cause: the option was thrown away (in the awk, or in `answers_index` for an undated line) before `check_answer` could compare it", and the Reproduction section

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:8-10`, `:24-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism and the three old-code failures; does not cover whether every copied document was needed for the old run.

- **Old awk:** it set `hint[nrows + 1] = ""` for a range line; the new one sets `option(r)`.
- **Undated lines:** `answers_index` overwrites the option with `res=undated` (`scripts/lib/dev-cycle-read.sh:1370`).
- **On old code**, all three tests failed as the doc quotes: `got:  keep Q-1` at the first assertion, `merged ...`, and `baseline written: ... (--check-answer: keep Q-001)`. All three pass on new code.

**Evidence:** `D/logs/suites.txt`, `scripts/lib/dev-cycle-read.sh:1277`, `:1370`

---

## Claim 6: "the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (row 17's, on the refused line)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Holds for refused range lines, apart from the reworded row it names; does not hold for the branch's other change, how a plain range line is read when `entry_at` returns 2.

Two gaps:

- **Row 20 is reworded too.** An entry closed from a file line that now reads `[2] or so` meets row 26 where it met row 20 before. The same doc says so at `:77`.
- **The plain-range change also moves readings in other directions.** With the questions file unreadable at the line's commit (run P, cases B and C):
  - An entry citing a plain `Q-1..3: [1]` went from row 20's `skip Q-1: ... (deleted, changed, or the file gone)` to `keep Q-1`.
  - An entry answered in prose went from `unrecognized Q-3` to `skip Q-3: ... reads unrecognized but ... reads drop`.

Precise version: limit the sentence to refused lines, add row 20, and state the plain-range effect separately.

**Evidence:** `D/logs/probe2.txt` cases B, C and F, `scripts/lib/dev-cycle-read.sh:1646-1649`

---

## Claim 7: The refusal-kind table, the reach paragraphs, design choices 1 and 2, and the one-line choices

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:32-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each table row, the behaviour each option describes and the order against rows 17 and 20; does not judge which option is best.

- **Each refusal kind** printed the stated result in the new bats case (run S).
- **No reach:** a refused range that does not reach still disagrees with another file line: `skip Q-5: ...:1 reads unrecognized (a range line that ...) but ...:1 reads keep` (run P, case H).
- **"it now meets row 19":** seen when the options differ (case B).
- **"still row 24's skip" for an open entry:** seen (case B). Claim 17 covers the wording of that skip.

**Evidence:** `D/logs/suites.txt`, `D/logs/probe2.txt`, `test/scripts/dev-cycle.bats:1330-1398`

---

## Claim 8: "the rubric gate (`rubric-check.sh`: a row closed by a question ID) | the row counts as open, so a self-merge is refused"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:88`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the consequence "a self-merge is refused", which is false; the first half (the row counts as open) is right.

The first half holds. `rubric_lines` marks an ID answered only for `"keep $x"|"drop $x"|"done $x"|"unrecognized $x"`, so a skip leaves the row open (`scripts/lib/rubric-check.sh:334`).

The second half is refuted by the code, the skill and a test:

- **The lib's header:** `Advisory: its "rubric BRIEF: ..." lines never change a verdict or an exit code.` (`scripts/lib/rubric-check.sh:4-5`)
- **`build-loop.sh`:** `# The rubric check, advisory (brief 2026-11-14-merge-rubric-gate): its lines` / `# come last and change no verdict.` (`:1962-1963`, after the verdict has printed)
- **The skill:** "they change no verdict, so a `merged` line still lands past an `open` red" (`skills/dev-cycle/SKILL.md:915-916`)
- **Run R:** the existing test `--merge lands a self-merge brief past an open red while the rubric check is advisory` passes.

Correct text: "the row prints as `open` in the advisory `rubric` lines (`--check`, `--merge` and the digest's section 6b); no verdict changes". A reader relying on the current row would count a safeguard that is not there.

**Evidence:** `D/logs/rubric.txt`, `scripts/lib/rubric-check.sh:4-5`, `:322-339`, `scripts/build-loop.sh:1962-1964`, `test/scripts/build-loop-merge.bats:425-437`

---

## Claim 9: The other seven rows of the Callers table

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:83-87`, `:89-90`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers completeness by grep and each row's effect; `--approved`, the baseline and `--check-answer` were executed, while the board, the re-ask scan and `--file-answered` were only read.

- **Completeness:** a grep over scripts, hooks and skills finds calls in `dev-cycle.sh`, `build-loop.sh` (`approval`, `file_cleared`), `git-exec-state.sh`, `board-collect.sh`, `board-answer.sh`, `rubric-check.sh` and `approval-reask-scan.sh`. All are in the table. `landings.sh` (digest section 6b) reaches the reader only through `rubric_lines`.
- **`file_cleared`:** it refuses when `"$raw" == "$r"`, that is, when the line has no ` from ` suffix (`scripts/build-loop.sh:3059`).
- **Board listing:** `r="UNREADABLE $id (check_answer: $r)"` (`scripts/lib/board-collect.sh:219`).
- **`board.sh answer`:** `*) nope "${r#skip }"` (`scripts/lib/board-answer.sh`).
- **Re-ask scan:** `cls="cannot-tell: $pid's answer cannot be read (...)"` (`scripts/approval-reask-scan.sh`).

**Evidence:** the files above, `D/logs/suites.txt`

---

## Claim 10: "Only the first and third have a new or changed test; the others already branch on `skip` and were checked by reading"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:92`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which table rows have a changed test; does not assess whether more tests are needed.

The first row (`--approved`) and the third (`--git-exec-baseline`) do have one. So does the last row, `dev-cycle.sh --check-answer`: the branch's largest new test runs `bash "$DC" --check-answer "$@"` (`test/scripts/dev-cycle.bats:1336`). Precise version: "Only the first, third and last". The skill's own handling of that skip is prose and has no test.

**Evidence:** `test/scripts/dev-cycle.bats:1330-1398`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:219-220`

---

## Claim 11: "Every ID in both questions files (458) ... the outputs are byte-identical"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 458 IDs at main 11493706; true as of that commit only.

Run B printed `458 ids`, both versions exited 0 with empty stderr, and `cmp exit 0`. The only range line is `Q-463..469: [1]`. The branch changes no file under `docs/human-author/`.

**Evidence:** `D/logs/ba2.txt`, `D/logs/new.ids`, `D/logs/oldt.ids`

---

## Claim 12: The timing figures ("before 1.41 to 1.66 s wall ... after 1.40 to 1.52 s ... No measurable difference")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the recorded figures, a past measurement on a shared, loaded machine; does not dispute the mechanism, which adds no git process for an open entry.

My five alternating runs over the same 7 entries, load about 26 to 40:

| | User time | Wall time |
|---|---|---|
| Old | 0.87 to 1.01 s (mean 0.92) | 1.45 to 1.65 s |
| New | 0.94 to 1.02 s (mean 0.97) | 1.46 to 1.89 s, plus one outlier at 4.27 s |

New user time was higher in all five pairs, by about 0.05 s on average. Old always ran first and the load was moving, so I do not read that as a real cost. Settling it would need a quiet machine and a randomised order.

By reading, the only added git calls sit behind the test that the entry is answered and the options differ (`scripts/lib/dev-cycle-read.sh:1653-1658`). The doc's sentence on process counts matches the performance critic's table.

**Evidence:** `D/logs/ba2.txt`, `docs/reviews/performance-review-2026-12-22-fix-refused-range-line-conflict.md:23-35`

---

## Claim 13: Prior art, the row 76 check, Gotchas, the line counts and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:15-20`, `:94`, `:104-127`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviours, the pattern grep and the counts; "takes effect at the next image release" rests on the repo's release model and was not tested.

- **HINT clearing:** with `t=""` removed, an entry the range does not reach printed row 18's text, `a bare Q-5: line, has drop on its next line` (run P, mutant). This is what the doc predicts.
- **Pattern grep:** on main it returns exactly FP-197, 200, 207 and 208.
- **Counts:** the first commit adds 125 and removes 17 lines outside docs/. The branch total is 164 added, 39 more, which matches "about 40".
- **Follow-ups:** `Q-1..2:` then `[2]` prints `keep`, and a bare `Q-1:` then `[2]` prints a skip.

**Evidence:** `D/logs/probe2.txt`, `git diff --numstat a6df247a^ a6df247a`, `git diff --numstat main...HEAD -- . ':!docs'`

---

## Claim 14: Usage text, "A range line refused for its text, order, width or date can be a skip for an answered entry too ... (row 26)"

**Location:** `scripts/dev-cycle.sh:96-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four causes and the option condition; "can be" leaves the reach condition to row 26, which the text cites.

All four causes gave the skip in the new bats case. The older "rows 23 to 25 say when" still describes open entries.

**Evidence:** `D/logs/suites.txt`, `scripts/dev-cycle.sh:86-100`

---

## Claim 15: The `ANSWERS_FILE_AWK` and `answers_index` comments (HINT, row format, COMMIT)

**Location:** `scripts/lib/dev-cycle-read.sh:1234-1252`, `:1305-1313`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what HINT and COMMIT hold for each row kind; does not re-verify the untouched option rule.

`hint[nrows + 1] = option(r)` runs before RESULT is chosen, so HINT is set "whatever RESULT is" (`:1277`). A range line sets `pend = 0`, so its next line is never a HINT. "Never read as an answer" holds: `check_answer` uses the field only in row 26's test and row 18's, and both print a skip.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1290`, `:1366-1373`, `:1638-1679`

---

## Claim 16: The Terms (HINT, K, "does not reach") and the "five qualifiers" sentence

**Location:** `scripts/lib/dev-cycle-read.sh:1389-1415`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the definitions and the evaluation order; the Terms say "another than H" without saying H must be an option, a limit only row 26 states.

- **"where that cannot be told, it reaches an answered entry and no open one":** case B gave a conflict skip for the answered entry and row 24's skip for the open one.
- **Order:** there are five qualifiers. Row 26 comes before rows 17, 19 and 20 for its own line, tested in both file orders. An earlier pair of lines can still trigger row 17 first, which "for its line" allows.

**Evidence:** `D/logs/probe2.txt`, `scripts/lib/dev-cycle-read.sh:1617-1695`, `test/scripts/dev-cycle.bats:1359-1361`

---

## Claim 17: Row 24, "no entry for ID in a questions file of K ... its entry was not in a questions file when that line was last changed"

**Location:** `scripts/lib/dev-cycle-read.sh:1438` (printed at `:1649`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers row 24 when `entry_at` returns 2 for an open entry; the row is exact when the entry was really absent.

The branch separates "known absent" from "cannot be told", but row 24 and its printed text still use the first for both. In case B, Q-2's heading was in the questions file at K, with a fence left open after it. The reader printed `skip Q-2: ... its entry was not in a questions file when that line was last changed`. The skip and its remedy are right; the stated reason is not. The behaviour is the same on main. The Terms do say such a line reaches no open entry.

Precise version: add "or a questions file of K cannot be read" to the row's condition, and to the printed reason if wanted.

**Evidence:** `D/logs/probe2.txt` case B, `scripts/lib/dev-cycle-read.sh:1646-1649`

---

## Claim 18: Rows 16 to 23, 25 and 26

**Location:** `scripts/lib/dev-cycle-read.sh:1430-1437`, `:1439-1440`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers conditions, printed texts and test labels; rows 16, 21 and 25 are untouched and were checked by reading and by their existing tests.

- **Row 26 text and suffixes:** both suffixes matched exactly (blame missing; questions file unreadable).
- **Row 26 without a suffix:** if the live file at K is bad but the archive there holds the entry, the skip prints with no suffix, since the entry is known to be there (case D4).
- **Row 20's cause** still prints for a cited refused line with the same option.
- **Labels:** the contract-table test passes, so t20, t23 and t24 name real tests.

**Evidence:** `D/logs/suites.txt`, `D/logs/probe2.txt`, `scripts/lib/dev-cycle-read.sh:1650-1695`

---

## Claim 19: "a refused range line stands against an answer recorded after it until the owner removes that line or edits it to the recorded option (alone, when the entry's closing line cites that line: row 20), and a line of the entry's own does not clear it"

**Location:** `scripts/lib/dev-cycle-read.sh:1511-1515`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which edits return the entry to its recorded answer; the last clause (an own line does not clear it) is exact.

Seen in run P, cases E and F:

| Edit to the refused line | Closing line does not cite it | Closing line cites it |
|---|---|---|
| Removed | `keep` | row 20's `skip` (deleted, changed, or the file gone) |
| `[1]` plus text | `keep` | row 20's `skip` |
| `[1]` alone | `keep` | `keep` |
| Changed to prose | `keep` | not run |

Two gaps. Removing the line does not restore the answer when the closing line cites it, and the parenthesis reads as limiting only the edit. An edit to prose also clears it, which the sentence leaves out. Precise version: "until the owner removes that line or edits it so it no longer starts with another option; when the closing line cites that line, only the recorded option alone clears it (row 20)".

**Evidence:** `D/logs/probe2.txt` cases E and F

---

## Claim 20: The rest of the "Why" and "Known limits" text, and the bare-line sentence after the table

**Location:** `scripts/lib/dev-cycle-read.sh:1443-1446`, `:1473-1511`, `:1515-1539`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every sentence the branch added or changed, plus a read of the older ones for staleness; older limits on other shapes were read, not run.

- **Silent cases:** each printed `keep Q-1` as described: `Q-1...2: [2]`, `Q-1..2:` then `[2]`, `Q-1..2: no, [2]`, `[4]`, and `[1], except Q-2`.
- **"unrecognized ID" added to the bare-line sentence:** correct. An open entry prints `open ID` or a line ending ` from PATH:LINE`, and `ges_baseline` matches all four bare forms (`scripts/lib/git-exec-state.sh:135`).
- **Staleness:** I found no older sentence here that the branch made false.

**Evidence:** `D/logs/probe2.txt` G cases, `scripts/lib/dev-cycle-read.sh:1680-1698`

---

## Claim 21: `entry_at`'s header (results 0, 1 and 2) and the comments at its two call sites

**Location:** `scripts/lib/dev-cycle-read.sh:1556-1571`, `:1646-1649`, `:1654-1660`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers result 0, a file missing at K, a failed read, each kind of `FENCE_AWK` refusal tried and a duplicate heading; a symlink at K counts as "read and without it" (result 1), and a NUL byte and a corrupt object store were not run.

| State of the questions file at K | Result | Reading of an entry holding `[1]` |
|---|---|---|
| Missing | 1 | `keep` |
| A directory at that path (the read fails) | 2 | skip, "cannot be read" |
| Open fence, indented fence, open comment, stray CR, BOM, heading inside a fence | 2 | skip, "cannot be read" |
| ID's heading twice | 2 | skip, "cannot be read" |
| Live file bad, archive holds the entry | 0 | skip, no suffix |
| Symlink | 1 | `keep` (the link's target text is read as the file) |

- **Parenthesis:** "(a fence, a duplicate heading)" gives examples. Comments, CR and BOM also give 2.
- **First call site:** `entry_at ... || [[ $? == 2 && "$hit" != open ]] || {...; continue; }` reads `entry_at`'s own status, so 2 passes only for an answered entry.
- **Second call site:** it treats 0, 2 and a missing K as "may reach", and only 1 as prose.

**Evidence:** `D/logs/probe2.txt` cases A, B and D, `scripts/lib/dev-cycle-read.sh:1560-1571`

---

## Claim 22: The new sentence in step 7, and section 7c's text

**Location:** `skills/dev-cycle/SKILL.md:1036-1037`, `:451-452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sentence for the lib's five refusal results and section 7c's account of the baseline mode; read loosely, "such a refused range line" could include a plain line that does not reach the entry, which is no line at all (row 24), not prose.

- **Step 7:** the skip and the "counts as prose otherwise" half both match runs S and P.
- **Section 7c is still true.** It says a `refuse baseline:` line can name an answers file line "that disagrees with the entry's recorded answer, such as a later `Q-NNN: [2]`". Row 26's skip is one more such line. The corpus test confirms the baseline is written only on `keep Q-NNN`.

**Evidence:** `D/logs/suites.txt`, `skills/dev-cycle/SKILL.md:451-452`, `:1029-1039`

---

## Claim 23: Test titles and comments in the three bats files

**Location:** `test/scripts/dev-cycle.bats:1330-1398`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:219-220`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the titles and comments the branch adds against what the tests assert; does not cover whole-suite results, which I did not run.

The title's "with the same option, none, or no reach it counts as prose" fits the last assertion, where the same option on a cited line gives row 20's skip. The two existing range-line tests and the contract-table test also pass.

**Evidence:** `D/logs/suites.txt`

---

## Claim 24: The three commit messages

**Location:** commits a6df247a, f9f80d5f, dc0a1cb9
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the messages say about code and counts; "the fix-drift check found it" is process history I could not check.

- **a6df247a:** "The old --merge --approved landed the merge in the new test's case" was reproduced (run S).
- **f9f80d5f:** "both a refused and a plain range line then refuse" holds when the option differs, as its title ("is a conflict") implies. A plain line with the same option does not refuse (Claim 6).
- **dc0a1cb9:** pass 1's report has 27 claim sections with 16, 9, 1, 0 and 1 verdicts, which matches the corrected header.

**Evidence:** `git log main..HEAD`, `D/logs/suites.txt`, `docs/reviews/code-fact-check-report-2026-12-22-fix-refused-range-line-conflict.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:88`): "so a self-merge is refused" is false. The rubric check is advisory; an open row prints and the merge still lands. Reword the row.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:14`): limit the invariant to refused lines, add row 20 to the reworded skips, and note that a plain range over an unreadable file can now turn a skip into `keep`, or `unrecognized` into a skip.
- **Claim 10** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:92`): the last Callers row (`--check-answer`) also has a new test.
- **Claim 17** (`scripts/lib/dev-cycle-read.sh:1438`, printed at `:1649`): for an open entry, "was not in a questions file" is also printed when the file only could not be read.
- **Claim 19** (`scripts/lib/dev-cycle-read.sh:1511-1515`): removing a cited line leads to row 20's skip, not to a cleared entry; an edit to prose also clears an uncited one.

### Unverifiable
- **Claim 12** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`): the exact timings need a quiet machine and a randomised order. My re-run shows no clear difference.

---

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check skill's format, returned whole in the final message, with `Commit: dc0a1cb9` at the top.
- **Answered:** all six listed areas. No caller is missing from the Callers table; one is misdescribed (Claim 8). Inside the lib comment, the only loose sentences are row 24's reason and the "what clears it" limit.
- **Out of scope:** code quality, the design choices, whole-suite and hermeticity runs, and pass 1's review reports as such. The checkout was only read, and no probe process is left running.
- **Escalate:**
  - Claim 8 should be fixed before landing, because the owner may read that table as evidence of a safeguard.
  - The orchestrator decides whether Claim 8 goes into `docs/reviews/hallucination-patterns.md`.
