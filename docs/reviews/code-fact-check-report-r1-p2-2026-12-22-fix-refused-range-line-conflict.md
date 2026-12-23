Commit: dc0a1cb9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (claude-workflows)
**Scope:** `git diff main...HEAD` at dc0a1cb9 (merge base 0826f604), full branch, one of three independent replicates
**Checked:** 2026-12-22
**Total claims checked:** 32
**Summary:** 23 verified, 7 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The contract table's new row 26, `entry_at`, the skill sentence and the usage text all match the code. The one Incorrect claim is in the research doc's Callers table: it says an open rubric row refuses a self-merge, but that check is advisory and refuses nothing.

One behaviour change is not recorded in any doc I checked. A plain range line whose reach cannot be told now also backs a cited close, so one case that was a `skip` on main prints `keep` (Claim 7).

**Hallucination log:** I read the header and the first entries of `docs/reviews/hallucination-patterns.md`, not all of it. No claim matched what I read.

**Execution log.** All runs were on 2026-12-22 (PST), with output under `D` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/fc2/CQeUSb`. `OLD` is the extracted base and `WT` the checkout.

| Run | Command (cwd) | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `bash p.sh` (D): fixture repos, old and new `dev-cycle.sh --check-answer` side by side | 0 | 20:02 | `D/p.out` |
| E2 | `bats -f PATTERN` for the three changed cases and the contract-table case (WT, then `D/oldt` = OLD plus the three changed bats files) | bats' own exit code not captured (the `rc=` lines are blank); verdicts rest on the `ok` / `not ok` lines | 20:03 to 20:10 | `D/tests.out` |
| E3 | `bash ba.sh WT S D` (WT): all IDs, old and new, `cmp` (S = D's grandparent directory) | both readers 0 | done 20:09 | `D/ba.out`, `D/ba.old`, `D/ba.new` |
| E4 | `bats -f 'lands a self-merge brief past an open red' test/scripts/build-loop-merge.bats`, then `-f 'a refused range line in a later'` (WT) | 0, 0 | 20:12 | `D/merge.out` |
| E5 | `bats -f 'the accept rule is a filter' test/scripts/git-exec-state.bats` (`D/newt`, a copy that also prints its case counts) | not captured; `ok 1` | 20:10 | `D/corpus.out` |
| E6 | `bash mut.sh` (D): the branch against a copy without `t=""` | not captured | 20:11 | `D/mut.out` |
| E7 | `bash time.sh S` (WT) | 0 | 20:11 | `D/time.out` |

---

## Claim 1: Row 76's 2026-12-22 amendment (watch Q-393 answered 2026-12-15; routes by Host to Gradle's portal; three outside Hosts got 403 and 200 directly; limits as reworded at 34e17cbb, replacing the b0570f92 wording)

**Location:** `docs/decisions/log.md:99`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pasted probe output, the watch entry, the profile and git history; does not establish how the live hosts behave today.

- The answers file reads `plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`. The three outside Hosts each read `fronted=[403 <title>403 Forbidden]` with `direct=[200 ...]`.
- Q-393 is `**Status:** ANSWERED`. Its correction says the name fronts "to Gradle's own plugin portal, a host already on the Android profile, so it adds no reach".
- `android.txt` lists `plugins.gradle.org` and says "A Host nobody tried, such as another Gradle site, is not covered."
- The profile did not change between b0570f92 and 34e17cbb^1 (paraphrased — no quote available because the evidence is an empty `git diff --stat`).

**Evidence:** `docs/human-author/answers-12-15-26.txt:19`, `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt:73-88`

---

## Claim 2: FP-214 (symptom, `cause:fail-open`, `fix:make-it-loud`, ref)

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the "text under or after" symptom and the landed merge on old code; does not establish that the entry names every refusal kind (it omits swapped ends, width and date).

On old code the new merge case printed `merged docs/working/briefs/2026-10-01-x.md ...` with `status 0` after the owner's `[2]` (E2). The number is the next in sequence, and the ref exists.

**Evidence:** `D/tests.out`, `docs/failure-patterns.md:356`

---

## Claim 3: The five new override-log rows

**Location:** `docs/reviews/override-log.md:1179-1183`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviour each row describes and "no such line exists"; does not establish the "about 60 ms a pair" cost (taken from the pass 1 performance report, not re-measured) or the "about a day" estimate.

- `Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]` and `Q-1..2: [1], except Q-1: [2]` each print `keep Q-1` on old and new code (E1, cases L). The `[4]` form is asserted in the new bats case.
- The late-filed entry keeping its answer is the new case's Q-5 step (E2).
- The only range line in the answers files is `Q-463..469: [1]` at `docs/human-author/answers-12-14-26.txt:9`.

**Evidence:** `D/p.out`, `D/tests.out`, `docs/human-author/answers-12-14-26.txt:9`

---

## Claim 4: The dated notes in the three older research docs, including "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both notes in that doc and the one each in `research-2026-12-15-answers-file-range-line.md:70` and `research-2026-12-15-git-exec-state-answer-filter.md:117`; does not establish that the 2026-12-15 docs cover the plain-range change in Claim 7, which none of the notes mentions.

The instrumented corpus printed `COUNT NT=121 NW=65`, with 65 written, 39 declined and 17 refused (E5). This matches the note's 121 cases.

**Evidence:** `D/corpus.out`, `docs/working/research-2026-12-07-git-exec-state-c2.md:313`

---

## Claim 5: "What exists", root cause and prior art (the option was thrown away in the awk, or in `answers_index` for an undated line; rows 18 and 19 are the existing rules; HINT is reused)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:8-10`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where old code lost the option and which rows could still refuse; does not establish the design rationale.

The branch changes `hint[nrows + 1] = ""` to `hint[nrows + 1] = option(r)`. The undated loss is `|| { k=-; res=undated; }` in `answers_index`, which replaces a plain option. `note()` likewise overwrites RESULT with `noted`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1265-1297`, `scripts/lib/dev-cycle-read.sh:1345-1374`

---

## Claim 6: "the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (row 17's, on the refused line)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what a refused range line can do to an answered entry; does not cover plain range lines, where the branch also turns a skip into a `keep` (Claim 7).

The invariant holds for refused lines, but the parenthetical is too narrow. The branch also rewords two other rows' skips:

- **Row 20's skip:** a cited line changed to `[2]` with a note went from `records "Q-1: [1] (from ...)"` to `reads keep but ...:1 has drop` (E1, case C). The doc's own one-line choice on row 20 says so.
- **Row 18's skip:** a refused range placed before a bare line went from naming the bare line to naming the range (E1, case F3).

Precise version: "or rewords a skip that row 17, 18 or 20 printed".

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1652-1668`

---

## Claim 7: "A plain range line had the same hole against an answered entry; it now meets row 19", with "(row 24, unchanged)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a plain range line whose questions file cannot be read at the commit that last changed it; does not judge whether the new `keep` is wanted.

Row 19 does refuse when the option differs (new bats case, E2). But the line now counts as a file line for every later check on an answered entry, not only row 19. When the options agree and the entry cites that line, main's skip becomes a `keep` (E1, case A):

```
OLD: skip Q-1: its entry in docs/working/questions.md records "Q-1: [1] (from ...:1)", but no line of that answers file ... reads that option for Q-1 now (deleted, changed, or the file gone)
NEW: keep Q-1
```

- **Cause:** the call site now falls through to row 20's match when `[[ $? == 2 && "$hit" != open ]]` holds.
- **"Unchanged" at line 16:** this holds only for a range known to miss the entry. What counts as not reaching did change for answered entries.
- **Coverage:** the doc does not state this skip-to-keep case, and I saw no bats case for it.

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1645-1650`, `docs/working/research-2026-12-22-refused-range-line-conflict.md:16`

---

## Claim 8: The refusal-kind table, both design tables' statements about code, the one-line choices and the Gotchas

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:37-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each refusal kind, reach, order against rows 17 and 20, and the HINT clearing; does not establish that every wording of an option is readable (`Q-1..2: drop it` is prose under `option()` and stays silent).

- Each kind, the row 17 order in both directions, and both row 20 cases are asserted in the new case, which passes (E2).
- A refused line that misses the entry still meets row 17 (E1, case G).
- Without `t=""`, a range that misses the entry prints row 18's text, `a bare Q-1: line, has drop on its next line`. The branch prints `keep Q-1` (E6).
- The failure-pattern grep returns the four listed IDs plus FP-214 itself.

**Evidence:** `D/tests.out`, `D/p.out`, `D/mut.out`, `scripts/lib/dev-cycle-read.sh:1626-1684`

---

## Claim 9: "the rubric gate (`rubric-check.sh`: a row closed by a question ID) | the row counts as open, so a self-merge is refused"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:88`
**Type:** Behavioral / Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what an open rubric row does to `--check` and `--merge`; does not dispute the first half (a skip does leave the row open).

An open rubric row refuses nothing. The library's header says:

> Advisory: its "rubric BRIEF: ..." lines never change a verdict or an exit code.

`check_line` in `build-loop.sh` prints the verdict first, then calls `rubric_lines` under the comment `its lines come last and change no verdict`. The existing test "--merge lands a self-merge brief past an open red while the rubric check is advisory" passes at this commit (E4, exit 0).

Correct effect: the row prints as `open`, in `--check`'s and `--merge`'s advisory lines. It also prints in the digest's out-of-loop landings section, a second consumer the table does not name (`dev-cycle.sh` sources `lib/rubric-check.sh` for `landings_section`).

**Evidence:** `scripts/lib/rubric-check.sh:2-5`, `scripts/build-loop.sh:1960-1964`, `scripts/build-loop.sh:602-605`, `scripts/dev-cycle.sh:677-692`, `test/scripts/build-loop-merge.bats:425`, `D/merge.out`

---

## Claim 10: The other seven rows of the Callers table, and that no caller is missing

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:81-90`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every call of `check_answer` under `scripts/`; does not cover the rubric row (Claim 9), and only the `--approved` and baseline effects were executed.

- The calls are in `approval()`, `file_cleared`, `ges_baseline`, `collect_repo`, the board's answer path (twice), `rubric_lines`, `approval-reask-scan.sh` and `dev-cycle.sh` (paraphrased — no quote available because this is a grep over many files).
- `approval()` has `"skip $1: "*) MERGE_WHY=...; return 1`.
- `file_cleared` refuses when `"$raw" == "$r"`, so a skip never passes.
- The board prints `UNREADABLE $id (check_answer: $r)`, and the re-ask scan prints `cannot-tell: $pid's answer cannot be read`.

**Evidence:** `scripts/build-loop.sh:1991-2010`, `scripts/build-loop.sh:3053-3064`, `scripts/lib/git-exec-state.sh:130-151`, `scripts/lib/board-collect.sh:211-220`, `scripts/lib/board-answer.sh:233-247`, `scripts/lib/board-answer.sh:281-283`, `scripts/approval-reask-scan.sh:297-302`, `scripts/dev-cycle.sh:260`

---

## Claim 11: "Only the first and third have a new or changed test; the others already branch on `skip` and were checked by reading"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:92`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which table rows have a changed test; does not assess whether the untested rows need one.

The last row, `dev-cycle.sh --check-answer`, also has a new test. The new `dev-cycle.bats` case runs exactly that mode: `run --separate-stderr bash "$DC" --check-answer "$@"`. Precise version: the first, third and last rows do.

**Evidence:** `test/scripts/dev-cycle.bats:1330-1398`

---

## Claim 12: Reproduction on old code, before and after on this repository, and the line counts

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three failures on old code, their passes on new code, the 458 IDs on main 11493706, and "about 125 added and 17 removed ... about 40"; does not establish readings on later commits of main.

- All three cases fail on old code with the described output, and pass on the branch (E2).
- `458 ids`, both outputs 458 lines, `identical` (E3).
- Outside `docs/`, a6df247a has 125 added and 17 removed. The whole branch has 164 added, so the review's fixes add 39 net.

**Evidence:** `D/tests.out`, `D/ba.out`, `docs/working/research-2026-12-22-refused-range-line-conflict.md:98`, `docs/working/research-2026-12-22-refused-range-line-conflict.md:119`

---

## Claim 13a: "No measurable difference"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 7 live entries on today's data, plus the sentence that a blame is added only for a contradicted answered entry; does not cover answers files that hold refused range lines.

My five alternating runs overlap: old 1.39 to 1.80 s wall, new 1.33 to 1.94 s, at load 25 to 37 (E7). `line_commit` is called in `check_answer` only inside the test `"$t" != "$hit"`. The pass 1 performance report records the identical process counts the doc cites.

**Evidence:** `D/time.out`, `scripts/lib/dev-cycle-read.sh:1653-1657`

---

## Claim 13b: The timing figures (before 1.41 to 1.66 s, after 1.40 to 1.52 s; user 0.97 to 1.05 and 0.93 to 1.05 s)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the exact recorded numbers; does not affect the conclusion in 13a.

The figures are of the same size as mine but depend on the machine's load at that moment. The author's raw output would be needed to confirm them.

**Evidence:** `D/time.out`

---

## Claim 14: "Decision-log row 76 (criterion 9)" and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:106`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the checks named for row 76 and the silent shapes listed; does not establish the release-timing statement.

- Row 76's sources are as in Claim 1.
- `Q-1..2:` then `[2]` prints `keep Q-1`, while a bare `Q-1:` then `[2]` is a skip (E1, cases L2 and L3).
- The three look-alike forms print `keep Q-1` on old and new code.

**Evidence:** `D/p.out`, `docs/working/watching.md:413-425`

---

## Claim 15: Usage text: "A range line refused for its text, order, width or date can be a skip for an answered entry too, when it starts with an option other than the recorded keep, drop or done (row 26)."

**Location:** `scripts/dev-cycle.sh:96-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four causes and the condition; "can be" leaves the reach condition to row 26, as the pointer says.

All four causes are asserted in the passing new case (E2).

**Evidence:** `D/tests.out`, `scripts/lib/dev-cycle-read.sh:1628-1660`

---

## Claim 16: `ANSWERS_FILE_AWK`'s and `answers_index`'s header comments (HINT for a range line; COMMIT `-` for a refused one, dated only when row 26 needs it)

**Location:** `scripts/lib/dev-cycle-read.sh:1236-1252`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the row format, HINT and COMMIT fields; does not re-verify the unchanged list of look-alike shapes.

`hint[nrows + 1] = option(r)` is set before RESULT is chosen, so it holds whatever RESULT is. `pend = 0` on a range line keeps its next line from becoming a HINT. `answers_index` dates a row only when `"$res" =~ ^(keep|drop|done)$`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1263-1303`, `scripts/lib/dev-cycle-read.sh:1308-1312`, `scripts/lib/dev-cycle-read.sh:1366-1371`

---

## Claim 17: Terms: HINT, K and "does not reach ID" (where it cannot be told, "it reaches an answered entry and no open one")

**Location:** `scripts/lib/dev-cycle-read.sh:1392-1402`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three definitions; does not cover the next sentence, on row 26 (Claim 18).

With a fence left open at K and repaired later, an answered entry meets the plain line, while an open entry still prints row 24's skip (E1, cases A and B).

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1645-1650`

---

## Claim 18: Terms: "Against an answered entry (H not open) a range line whose R is order, wide, noted, undated or unrecognized is row 26's when its HINT ... is another than H and it may reach ID"

**Location:** `scripts/lib/dev-cycle-read.sh:1402-1405`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the Terms sentence only; row 26's own condition is right (Claim 22).

"H not open" includes an entry answered in prose, H `unrecognized`, and there an option in HINT is "another than H". The code excludes that case with `"$hit" =~ ^(keep|drop|done)$`, as row 26 does with "H keep, drop or done". An entry holding `Q-1: seen` beside `Q-1..2: [2], but wait` prints `unrecognized Q-1` (E1, case E).

A HINT that is itself `unrecognized` also differs from H without being an option. The parenthetical "the option its own text starts with" half covers that.

Precise version: "is row 26's when H is keep, drop or done, its HINT is an option other than H, and it may reach ID".

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1653`

---

## Claim 19: "The first row that matches decides, with five qualifiers", with row 26 checked beside row 23 and before rows 17, 19 and 20 for its line

**Location:** `scripts/lib/dev-cycle-read.sh:1409-1415`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order within one line; an earlier line can still end the walk first through row 17 or 18, which "for its line" allows.

- An earlier disagreeing pair prints row 17, and an earlier bare line prints row 18 (E1, cases F and F2).
- The refused line first prints row 26 (case F3).

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1614-1699`

---

## Claim 20: Rows 16 to 23 and 25 are still true

**Location:** `scripts/lib/dev-cycle-read.sh:1430-1439`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers conditions and printed text on the paths the branch touches; does not establish that each label list is complete (row 19's list omits t23, which now also pins row 19 for a plain range with an unreadable questions file).

- Row 17's `(a range line that WHY)`, row 18's text, row 20's two CAUSE forms and row 22's silence printed as written (E1, cases C2, C3, D2, F, F2 and L).
- Row 23 is asserted in the new case. The contract-table case passes (E2).
- Row 25's condition is unchanged code: `"$hit" == open && -z "$own" && -n "$near"`.

**Evidence:** `D/p.out`, `D/tests.out`, `scripts/lib/dev-cycle-read.sh:1670-1699`

---

## Claim 21: Row 24: "(R keep, drop or done, no entry for ID in a questions file of K)", printing "its entry was not in a questions file when that line was last changed"

**Location:** `scripts/lib/dev-cycle-read.sh:1438`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers an open entry whose questions file cannot be read at K; the row is exact when the file could be read. The printed text is the same on main.

The row also fires for an open entry when `entry_at` returns 2, "cannot be told". In my fixture the entry was in the file at K and only a fence was open. The reader still printed `its entry was not in a questions file when that line was last changed` (E1, case B). The skip is safe, but the reason it states is not known, and there it is false.

Precise version of the condition: "no entry for ID in a questions file of K, or that cannot be told". The printed text has no form for the second case, unlike row 26's.

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1649`

---

## Claim 22: Row 26: condition, printed text and the two added reasons

**Location:** `scripts/lib/dev-cycle-read.sh:1440`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all five R values, no K, and a questions file at K that is refused or is a directory; does not cover a questions file that was a symlink at K, whose blob reads without error, so the line counts as missing the entry and `keep` stands (E1, case H).

- The passing new case asserts every refusal kind and both added reasons.
- E1's K and I cases add a stray carriage return, an indented fence, an open HTML comment and a directory. Each printed `and at its last change (commit ...) a questions file cannot be read, so it may be for Q-1`.
- For an undated line the date reason is not doubled, because `res == undated` only sets `k=""`.

**Evidence:** `D/tests.out`, `D/p.out`, `scripts/lib/dev-cycle-read.sh:1652-1664`

---

## Claim 23: "A bare "keep ID", "drop ID", "done ID" or "unrecognized ID" is an entry marked ANSWERED (row 22)"

**Location:** `scripts/lib/dev-cycle-read.sh:1443-1447`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `check_answer`'s printed forms and `ges_baseline`'s reliance on them; does not cover other readers' use of the forms.

The last line prints `"$fr $a from $src"` only when `"$hit" == open` with a source, and otherwise `"$hit $a"`. An open entry with no source therefore prints `open`. `ges_baseline`'s first case arm takes exactly the four bare forms.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1713`, `scripts/lib/git-exec-state.sh:135-141`

---

## Claim 24: "Why" and "Known limits" for row 26, except the clearing clause

**Location:** `scripts/lib/dev-cycle-read.sh:1499-1521`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what is a conflict, what stays prose, what stays silent, and that a line of the entry's own does not clear the skip; does not cover what does clear it (Claim 25).

- A refused `[2]` range still refuses with a later `Q-1: [1]` in another file (E1, case D).
- `Q-1...2: [2]` and an empty `Q-1..2:` leave `keep` (cases L and L2). `Q-1..2: no, [2]` and a `[4]` are asserted as `keep` in the new case.
- I found no older sentence in this comment block that the branch made false, beyond Claims 18 and 21.

**Evidence:** `D/p.out`, `D/tests.out`

---

## Claim 25: "stands against an answer recorded after it until the owner removes that line or edits it to the recorded option (alone, when the entry's closing line cites that line: row 20)"

**Location:** `scripts/lib/dev-cycle-read.sh:1511-1516`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which owner edits end the skip; does not dispute that the skip persists until some edit.

Both remedies work in the plain case. Three cases differ (E1):

- **Cited line removed (C2):** the entry stays a skip, now row 20's: `(deleted, changed, or the file gone)`. For a cited line, only the edit to the option alone clears it (C4).
- **Edited to the recorded option with text, while a plain `Q-1: [1]` line exists elsewhere (D2):** row 17 refuses. "Alone" is needed there too, not only for a cited line.
- **Other edits also clear it:** text with no option (D4), or a span that no longer holds the ID (D5).

Precise version: "until the owner edits it to the recorded option alone, or, when no closing line cites it, removes it or edits it so it no longer gives another option for ID".

**Evidence:** `D/p.out`

---

## Claim 26: `entry_at`'s header (results 0, 1 and 2) and the comments at both call sites

**Location:** `scripts/lib/dev-cycle-read.sh:1556-1572`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a file missing at the commit, a path that is a directory, three `FENCE_AWK` refusals, an unclosed fence and a duplicate heading; a NUL byte, a byte-order mark and a corrupt object were read, not run. A symlink at K returns 1, since its blob is read and holds no entry (E1, case H).

- **Missing file:** the `ls-tree` output is empty and `no` stays 1. With no archive at K, the entry in the other file is still found (case J).
- **Failed read or failed listing:** `&& [[ -z "$r" ]] || no=2`.
- **Refusals and duplicates:** any other output takes `*) no=2`. A later file holding the entry still returns 0.
- **Row 24 call site:** `$?` is `entry_at`'s own status, so 2 falls through only when `"$hit" != open`.
- **Row 26 call site:** `|| x=$?` keeps the status, and only 1 lets the recorded answer stand.

**Evidence:** `D/p.out`, `D/tests.out`, `scripts/lib/dev-cycle-read.sh:1561-1572`, `scripts/lib/dev-cycle-read.sh:1649`, `scripts/lib/dev-cycle-read.sh:1658-1662`

---

## Claim 27: Skill step 7: a refused range line "is a `skip` when its text starts with another option and it may reach that entry (row 26 of the lib's table), and counts as prose otherwise"

**Location:** `skills/dev-cycle/SKILL.md:1036-1037`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers entries holding keep, drop or done; "counts as prose" does not mean silent (rows 17 and 20 can still refuse).

Same evidence as Claims 22 and 24. The same-option case beside another file line is a row 17 skip that calls the range `unrecognized` (E1, case D2).

**Evidence:** `D/tests.out`, `D/p.out`

---

## Claim 28: Skill section 7c's text is still true

**Location:** `skills/dev-cycle/SKILL.md:451-452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the filter rule and the `refuse baseline:` routing for the new skip; does not re-verify the entry-filing and record steps.

- The mode still writes only on `keep Q-NNN` (E5, all 121 cases).
- The new skip arrives as `refuse baseline:` with a file and line. 7c's clause for a line "that disagrees with the entry's recorded answer, such as a later `Q-NNN: [2]`" covers it, since that is an example and not a limit.

**Evidence:** `D/corpus.out`, `scripts/lib/git-exec-state.sh:143`

---

## Claim 29: Test titles and comments

**Location:** `test/scripts/dev-cycle.bats:1330`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two new cases and the changed corpus case; does not establish coverage of the skip-to-keep case in Claim 7.

All three pass on the branch, and each comment matches the assertion below it. "Counts as prose" fits the last block, where the same refused option still gives row 20's skip.

**Evidence:** `D/tests.out`, `D/merge.out`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:220-221`

---

## Claim 30: Commit messages a6df247a and dc0a1cb9

**Location:** commits a6df247a, dc0a1cb9
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described behaviour, "the old --merge --approved landed the merge", and the corrected tally; does not establish who found the miscount.

The old merge landed (E2). The pass 1 report holds 16 Verified, 9 Mostly accurate, 1 Stale and 1 Unverifiable verdict lines, 27 in all, matching its corrected header.

**Evidence:** `D/tests.out`, `docs/reviews/code-fact-check-report-2026-12-22-fix-refused-range-line-conflict.md:12-13`

---

## Claim 31: Commit f9f80d5f: "both a refused and a plain range line then refuse against an answered entry"

**Location:** commit f9f80d5f
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that sentence; the rest of the message matches the diff.

They refuse only when the line gives another option than the recorded one. With the same option a plain range prints `keep Q-1` (E1, case M), and where the entry cites the line this replaced a skip (case A).

**Evidence:** `D/p.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:88`): an open rubric row does not refuse a self-merge. Say the row prints as open in the advisory rubric lines and in the digest's landings section.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:14`): the skip-rewording note names row 17 only; rows 18 and 20 are reworded too.
- **Claim 7** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:45`, also `:16`): say that a plain range whose reach cannot be told also counts for rows 17 and 20, so one cited close goes from `skip` to `keep`.
- **Claim 11** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:92`): the `--check-answer` row has a new test as well.
- **Claim 18** (`scripts/lib/dev-cycle-read.sh:1402`): add "H keep, drop or done" and "an option" to the Terms sentence.
- **Claim 21** (`scripts/lib/dev-cycle-read.sh:1438`): row 24 also fires when reach cannot be told, and its printed reason is then not known to be true.
- **Claim 25** (`scripts/lib/dev-cycle-read.sh:1511`): removing a cited line does not clear the skip, "alone" is also needed beside another file line, and other edits clear it too.
- **Claim 31** (commit f9f80d5f): add "when it gives another option".

### Unverifiable
- **Claim 13b** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`): the exact timings need the author's raw output.

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check skill's format, returned whole, with `Commit: dc0a1cb9` at the top.
- **Answered:** all six listed areas, by execution where the claim could be run.
- **Out of scope:** whether the design is right, the pass 1 review artifacts beyond their tally and override rows, and the full test suites (I ran single cases only).
- **Escalate:**
  - Claim 9 needs a fix in the research doc.
  - Claim 7's skip-to-keep change should be seen by the security critic. It looks consistent with the recorded answer, but it is undocumented and I saw no test for it.
  - The symlink case under Claims 22 and 26 is a silent `keep` that I did not verdict against any sentence.
  - I wrote nothing to `docs/reviews/hallucination-patterns.md`. Claim 9 asserts a refusal that does not exist, so whoever merges the replicates should decide whether it belongs there.
  - No probe process is left running, and I made no edits in the checkout.
