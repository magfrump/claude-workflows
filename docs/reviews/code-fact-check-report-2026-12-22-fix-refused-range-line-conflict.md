Commit: dc0a1cb9

# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/refused-range-line-conflict)
**Scope:** `git diff main...HEAD` at dc0a1cb9, full branch; three replicates merged most severe first
**Checked:** 2026-12-22
**Commit:** dc0a1cb9
**Replication:** k=3
**Total claims checked:** 35
**Summary:** 21 verified, 10 mostly accurate, 1 stale, 1 incorrect, 2 unverifiable

Each section is carried from the replicate that gave the winning verdict; "claim N" inside a section is that replicate's own number, and its run letters are defined in its report (`code-fact-check-report-r1-…`, `-r2-…`, `-r3-…`). Pass 1's report (k=1, at a6df247a) is `code-fact-check-report-p1-2026-12-22-fix-refused-range-line-conflict.md`.

---

## Claim 1: Row 76's 2026-12-22 amendment (watch Q-393 answered 2026-12-15; routes by Host to Gradle's portal; three outside Hosts got 403 and 200 directly; limits as reworded at 34e17cbb, replacing the b0570f92 wording)

**Location:** `docs/decisions/log.md:99`
**Type:** Reference / Configuration
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 1): "Covers every sentence against the four named sources; does not establish today's behaviour of the Gradle front end." · r3 (claim 1): "Covers every sentence of the amendment against the files it cites; does not establish how the hosts behave today, since the probe was not re-run."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 2): "Covers the old gate landing a merge past a `[2]` range line with text under it; does not establish that this ever happened in a real repo." · r3 (claim 2): "Covers the symptom, the cause class and the ref path; does not list the other refusal kinds (width, order, date), which had the same fault."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 3): "Covers the behaviours and the figure's source; does not re-measure "about 60 ms a pair"." · r3 (claim 3): "Covers the behaviours stated, the rubric and critic references and "No such line exists"; does not endorse the dispositions, and the 60 ms figure is the performance critic's, not re-measured."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviour each row describes and "no such line exists"; does not establish the "about 60 ms a pair" cost (taken from the pass 1 performance report, not re-measured) or the "about a day" estimate.

- `Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]` and `Q-1..2: [1], except Q-1: [2]` each print `keep Q-1` on old and new code (E1, cases L). The `[4]` form is asserted in the new bats case.
- The late-filed entry keeping its answer is the new case's Q-5 step (E2).
- The only range line in the answers files is `Q-463..469: [1]` at `docs/human-author/answers-12-14-26.txt:9`.

**Evidence:** `D/p.out`, `D/tests.out`, `docs/human-author/answers-12-14-26.txt:9`

---

## Claim 4: override-log row 3, "Named in the known limits."

**Location:** `docs/reviews/override-log.md:1181`
**Type:** Reference
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (claim 3): "Covers the behaviour each row describes and "no such line exists"; does not establish the "about 60 ms a pair" cost (taken from the pass 1 performance report, not re-measured) or the "about a day" estimate." · r3 (claim 3): "Covers the behaviours stated, the rubric and critic references and "No such line exists"; does not endorse the dispositions, and the 60 ms figure is the performance critic's, not re-measured."
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the contract names the two cases; does not dispute the behaviour, which is correct.
**Legibility-target:** for-author

Both cases are named, but in the sentence before the limits begin: "it stays prose, as does one with H's own option (an exception after it included: "[1], except Q-2") or none, a [4] too. Known limits of row 26: …" (`scripts/lib/dev-cycle-read.sh:1508-1511`). Precise version: "Named in the contract's Why text for row 26."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1508-1511`

---

## Claim 5: The dated notes in the three older research docs, including "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 5): "Covers the changed reading, the counts and the corpus case; does not re-check the older counts (114 and 116 cases)." · r3 (claim 4): "Covers the notes and the corpus counts "65 write and 17 refuse"; the 39 declines were not counted separately, so 17 is 121 less 65 less the doc's 39."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both notes in that doc and the one each in `research-2026-12-15-answers-file-range-line.md:70` and `research-2026-12-15-git-exec-state-answer-filter.md:117`; does not establish that the 2026-12-15 docs cover the plain-range change in Claim 7, which none of the notes mentions.

The instrumented corpus printed `COUNT NT=121 NW=65`, with 65 written, 39 declined and 17 refused (E5). This matches the note's 121 cases.

**Evidence:** `D/corpus.out`, `docs/working/research-2026-12-07-git-exec-state-c2.md:313`

---

## Claim 6: "a range line is a line for an entry only if the entry's heading was in a questions file at the commit that last changed that line (git blame); for any other entry it is no line at all"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:67`
**Type:** Behavioral
**Verdict:** Stale
**Replicate verdicts:** r1=— · r2=Stale · r3=— · single-replicate detection
**Replicate annotations:** none
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a plain range line, an answered entry and a questions file unreadable at that commit; the row still holds in every other case.
**Legibility-target:** for-author

The branch changed this for answered entries. The condition is now `entry_at "$k" "$a" || [[ $? == 2 && "$hit" != open ]] || {…continue; }` (`scripts/lib/dev-cycle-read.sh:1649`), so a line whose reach cannot be told counts. The note three lines below covers refused lines only.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1646-1649`, `S/fc2/9ET58w/probe.out` (case G), `S/fc2/zjdbhC/new1.out`

---

## Claim 7: "What exists", root cause and prior art (the option was thrown away in the awk, or in `answers_index` for an undated line; rows 18 and 19 are the existing rules; HINT is reused)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:8-10`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 8): "Covers the old and new awk, `answers_index` and `check_answer`; does not address other causes of a dropped answer." · r3 (claim 5): "Covers the mechanism and the three old-code failures; does not cover whether every copied document was needed for the old run."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where old code lost the option and which rows could still refuse; does not establish the design rationale.

The branch changes `hint[nrows + 1] = ""` to `hint[nrows + 1] = option(r)`. The undated loss is `|| { k=-; res=undated; }` in `answers_index`, which replaces a plain option. `note()` likewise overwrites RESULT with `noted`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1265-1297`, `scripts/lib/dev-cycle-read.sh:1345-1374`

---

## Claim 8: "the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (row 17's, on the refused line)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14`
**Type:** Invariant
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (claim 9): "Covers refused range lines; does not cover plain range lines, where the branch can also turn a skip into `keep` (Claim 11)." · r3 (claim 6): "Holds for refused range lines, apart from the reworded row it names; does not hold for the branch's other change, how a plain range line is read when `entry_at` returns 2."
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

## Claim 9: "A plain range line had the same hole against an answered entry; it now meets row 19", with "(row 24, unchanged)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2 (claim 11): "Covers plain range lines with reach unknown (`entry_at` 2); whether the new `keep` is acceptable is not judged here." · r3 (claim 7): "Covers each table row, the behaviour each option describes and the order against rows 17 and 20; does not judge which option is best."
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

## Claim 10: The refusal-kind table, both design tables' statements about code, the one-line choices and the Gotchas

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:37-77`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 10): "Covers the three failures on old code, the three passes on new code and each table row; "recorded answer stands" does not mean rows 17 and 20 can never fire." · r3 (claim 7): "Covers each table row, the behaviour each option describes and the order against rows 17 and 20; does not judge which option is best."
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

## Claim 11: "the rubric gate (`rubric-check.sh`: a row closed by a question ID) | the row counts as open, so a self-merge is refused"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:88`
**Type:** Behavioral / Architectural
**Verdict:** Incorrect
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2 (claim 13): "Covers the effect of an open rubric row on `--check` and `--merge`; the first half ("the row counts as open") is right." · r3 (claim 8): "Covers the consequence "a self-merge is refused", which is false; the first half (the row counts as open) is right."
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

## Claim 12: the rest of the Callers table, and "Only the first and third have a new or changed test"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:92`
**Type:** Architectural
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (claim 10): "Covers every call of `check_answer` under `scripts/`; does not cover the rubric row (Claim 9), and only the `--approved` and baseline effects were executed." · r3 (claim 9): "Covers completeness by grep and each row's effect; `--approved`, the baseline and `--check-answer` were executed, while the board, the re-ask scan and `--file-answered` were only read."
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `check_answer` call found by grep in scripts/, hooks/ and skills/; board, re-ask-scan and `--file-answered` effects were read, not run.
**Legibility-target:** for-author

The other seven rows match their callers. Two gaps:

- **A route is missing.** The digest's section 6b also reaches `check_answer`: `l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")" || l=""` (`scripts/lib/landings.sh:91`, run by `scripts/dev-cycle.sh`). It is advisory as well.
- **The test sentence undercounts.** The eighth row's caller, `dev-cycle.sh --check-answer`, is what the new 70-line dev-cycle.bats case runs: `run --separate-stderr bash "$DC" --check-answer "$@"`.

**Evidence:** `scripts/build-loop.sh:1995`, `:3056`; `scripts/lib/board-collect.sh:212-219`; `scripts/lib/board-answer.sh:233-243`, `:281`; `scripts/approval-reask-scan.sh:297-303`; `scripts/lib/git-exec-state.sh:133-143`; `scripts/lib/rubric-check.sh:333`; `scripts/lib/landings.sh:91`

---

## Claim 13: "Only the first and third have a new or changed test; the others already branch on `skip` and were checked by reading"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:92`
**Type:** Reference
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (claim 14): "Covers every `check_answer` call found by grep in scripts/, hooks/ and skills/; board, re-ask-scan and `--file-answered` effects were read, not run." · r3 (claim 10): "Covers which table rows have a changed test; does not assess whether more tests are needed."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which table rows have a changed test; does not assess whether the untested rows need one.

The last row, `dev-cycle.sh --check-answer`, also has a new test. The new `dev-cycle.bats` case runs exactly that mode: `run --separate-stderr bash "$DC" --check-answer "$@"`. Precise version: the first, third and last rows do.

**Evidence:** `test/scripts/dev-cycle.bats:1330-1398`

---

## Claim 14: Reproduction on old code, before and after on this repository, and the line counts

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 15): "Covers today's main (11493706) and the diff's line counts; the unchanged output says nothing about future answers files." · r3 (claim 11): "Covers all 458 IDs at main 11493706; true as of that commit only."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three failures on old code, their passes on new code, the 458 IDs on main 11493706, and "about 125 added and 17 removed ... about 40"; does not establish readings on later commits of main.

- All three cases fail on old code with the described output, and pass on the branch (E2).
- `458 ids`, both outputs 458 lines, `identical` (E3).
- Outside `docs/`, a6df247a has 125 added and 17 removed. The whole branch has 164 added, so the review's fixes add 39 net.

**Evidence:** `D/tests.out`, `D/ba.out`, `docs/working/research-2026-12-22-refused-range-line-conflict.md:98`, `docs/working/research-2026-12-22-refused-range-line-conflict.md:119`

---

## Claim 15: The timing figures ("before 1.41 to 1.66 s wall ... after 1.40 to 1.52 s ... No measurable difference")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Unverifiable
**Replicate annotations:** r1 (claim 13a): "Covers the 7 live entries on today's data, plus the sentence that a blame is added only for a contradicted answered entry; does not cover answers files that hold refused range lines." · r2 (claim 16b): "Covers the 7 live entries over 3 alternating pairs; the process counts are the pass-1 performance review's, not re-run, and answered entries contradicted by a refused range do cost more."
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

## Claim 16: The timing figures (before 1.41 to 1.66 s, after 1.40 to 1.52 s; user 0.97 to 1.05 and 0.93 to 1.05 s)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (claim 16a): "Covers the author's past figures only; the conclusion is Claim 16b." · r3 (claim 12): "Covers the recorded figures, a past measurement on a shared, loaded machine; does not dispute the mechanism, which adds no git process for an open entry."
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the exact recorded numbers; does not affect the conclusion in 13a.

The figures are of the same size as mine but depend on the machine's load at that moment. The author's raw output would be needed to confirm them.

**Evidence:** `D/time.out`

---

## Claim 17: "Decision-log row 76 (criterion 9)" and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:106`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 17): "Covers the cited entries, the stated grep and the two "seen, not changed" shapes; does not verify the roadmap's future state." · r3 (claim 13): "Covers the behaviours, the pattern grep and the counts; "takes effect at the next image release" rests on the repo's release model and was not tested."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the checks named for row 76 and the silent shapes listed; does not establish the release-timing statement.

- Row 76's sources are as in Claim 1.
- `Q-1..2:` then `[2]` prints `keep Q-1`, while a bare `Q-1:` then `[2]` is a skip (E1, cases L2 and L3).
- The three look-alike forms print `keep Q-1` on old and new code.

**Evidence:** `D/p.out`, `docs/working/watching.md:413-425`

---

## Claim 18: Usage text: "A range line refused for its text, order, width or date can be a skip for an answered entry too, when it starts with an option other than the recorded keep, drop or done (row 26)."

**Location:** `scripts/dev-cycle.sh:96-99`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 18): "Covers the four causes and the surrounding range text; "can be" leaves the reach condition to row 26." · r3 (claim 14): "Covers the four causes and the option condition; "can be" leaves the reach condition to row 26, which the text cites."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four causes and the condition; "can be" leaves the reach condition to row 26, as the pointer says.

All four causes are asserted in the passing new case (E2).

**Evidence:** `D/tests.out`, `scripts/lib/dev-cycle-read.sh:1628-1660`

---

## Claim 19: `ANSWERS_FILE_AWK`'s and `answers_index`'s header comments (HINT for a range line; COMMIT `-` for a refused one, dated only when row 26 needs it)

**Location:** `scripts/lib/dev-cycle-read.sh:1236-1252`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 19): "Covers the awk and `answers_index` in full; does not re-verify `answers_index`'s date rules, which are unchanged." · r3 (claim 15): "Covers what HINT and COMMIT hold for each row kind; does not re-verify the untouched option rule."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the row format, HINT and COMMIT fields; does not re-verify the unchanged list of look-alike shapes.

`hint[nrows + 1] = option(r)` is set before RESULT is chosen, so it holds whatever RESULT is. `pend = 0` on a range line keeps its next line from becoming a HINT. `answers_index` dates a row only when `"$res" =~ ^(keep|drop|done)$`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1263-1303`, `scripts/lib/dev-cycle-read.sh:1308-1312`, `scripts/lib/dev-cycle-read.sh:1366-1371`

---

## Claim 20: Terms: HINT, K and "does not reach ID" (where it cannot be told, "it reaches an answered entry and no open one")

**Location:** `scripts/lib/dev-cycle-read.sh:1392-1402`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 20): "Covers this sentence for an entry answered in prose; the other changed Terms sentences (HINT, K, "does not reach") match the code." · r3 (claim 16): "Covers the definitions and the evaluation order; the Terms say "another than H" without saying H must be an option, a limit only row 26 states."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three definitions; does not cover the next sentence, on row 26 (Claim 18).

With a fence left open at K and repaired later, an answered entry meets the plain line, while an open entry still prints row 24's skip (E1, cases A and B).

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1645-1650`

---

## Claim 21: Terms: "Against an answered entry (H not open) a range line whose R is order, wide, noted, undated or unrecognized is row 26's when its HINT ... is another than H and it may reach ID"

**Location:** `scripts/lib/dev-cycle-read.sh:1402-1405`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2 (claim 20): "Covers this sentence for an entry answered in prose; the other changed Terms sentences (HINT, K, "does not reach") match the code." · r3 (claim 16): "Covers the definitions and the evaluation order; the Terms say "another than H" without saying H must be an option, a limit only row 26 states."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the Terms sentence only; row 26's own condition is right (Claim 22).

"H not open" includes an entry answered in prose, H `unrecognized`, and there an option in HINT is "another than H". The code excludes that case with `"$hit" =~ ^(keep|drop|done)$`, as row 26 does with "H keep, drop or done". An entry holding `Q-1: seen` beside `Q-1..2: [2], but wait` prints `unrecognized Q-1` (E1, case E).

A HINT that is itself `unrecognized` also differs from H without being an option. The parenthetical "the option its own text starts with" half covers that.

Precise version: "is row 26's when H is keep, drop or done, its HINT is an option other than H, and it may reach ID".

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1653`

---

## Claim 22: "The first row that matches decides, with five qualifiers", with row 26 checked beside row 23 and before rows 17, 19 and 20 for its line

**Location:** `scripts/lib/dev-cycle-read.sh:1409-1415`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 21): "Covers order and conditions as traced through `check_answer`; the tests column of rows 19 and 20 does not list t23, which also pins both, and row 24 is Claim 22." · r3 (claim 16): "Covers the definitions and the evaluation order; the Terms say "another than H" without saying H must be an option, a limit only row 26 states."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order within one line; an earlier line can still end the walk first through row 17 or 18, which "for its line" allows.

- An earlier disagreeing pair prints row 17, and an earlier bare line prints row 18 (E1, cases F and F2).
- The refused line first prints row 26 (case F3).

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1614-1699`

---

## Claim 23: Rows 16 to 23 and 25 are still true

**Location:** `scripts/lib/dev-cycle-read.sh:1430-1439`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 21): "Covers order and conditions as traced through `check_answer`; the tests column of rows 19 and 20 does not list t23, which also pins both, and row 24 is Claim 22." · r3 (claim 18): "Covers conditions, printed texts and test labels; rows 16, 21 and 25 are untouched and were checked by reading and by their existing tests."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers conditions and printed text on the paths the branch touches; does not establish that each label list is complete (row 19's list omits t23, which now also pins row 19 for a plain range with an unreadable questions file).

- Row 17's `(a range line that WHY)`, row 18's text, row 20's two CAUSE forms and row 22's silence printed as written (E1, cases C2, C3, D2, F, F2 and L).
- Row 23 is asserted in the new case. The contract-table case passes (E2).
- Row 25's condition is unchanged code: `"$hit" == open && -z "$own" && -n "$near"`.

**Evidence:** `D/p.out`, `D/tests.out`, `scripts/lib/dev-cycle-read.sh:1670-1699`

---

## Claim 24: Row 24: "(R keep, drop or done, no entry for ID in a questions file of K)", printing "its entry was not in a questions file when that line was last changed"

**Location:** `scripts/lib/dev-cycle-read.sh:1438`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (claim 22): "Covers an open entry whose questions file is unreadable at K; the row and its text are right when that file is readable. The printed text is unchanged from main." · r3 (claim 17): "Covers row 24 when `entry_at` returns 2 for an open entry; the row is exact when the entry was really absent."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers an open entry whose questions file cannot be read at K; the row is exact when the file could be read. The printed text is the same on main.

The row also fires for an open entry when `entry_at` returns 2, "cannot be told". In my fixture the entry was in the file at K and only a fence was open. The reader still printed `its entry was not in a questions file when that line was last changed` (E1, case B). The skip is safe, but the reason it states is not known, and there it is false.

Precise version of the condition: "no entry for ID in a questions file of K, or that cannot be told". The printed text has no form for the second case, unlike row 26's.

**Evidence:** `D/p.out`, `scripts/lib/dev-cycle-read.sh:1649`

---

## Claim 25: Row 26: condition, printed text and the two added reasons

**Location:** `scripts/lib/dev-cycle-read.sh:1440`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 23): "Covers all five refusal kinds, both suffixes and the legend; "a questions file of K that cannot be read" does not include a symlink there (Claim 26b)." · r3 (claim 18): "Covers conditions, printed texts and test labels; rows 16, 21 and 25 are untouched and were checked by reading and by their existing tests."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all five R values, no K, and a questions file at K that is refused or is a directory; does not cover a questions file that was a symlink at K, whose blob reads without error, so the line counts as missing the entry and `keep` stands (E1, case H).

- The passing new case asserts every refusal kind and both added reasons.
- E1's K and I cases add a stray carriage return, an indented fence, an open HTML comment and a directory. Each printed `and at its last change (commit ...) a questions file cannot be read, so it may be for Q-1`.
- For an undated line the date reason is not doubled, because `res == undated` only sets `k=""`.

**Evidence:** `D/tests.out`, `D/p.out`, `scripts/lib/dev-cycle-read.sh:1652-1664`

---

## Claim 26: "A bare "keep ID", "drop ID", "done ID" or "unrecognized ID" is an entry marked ANSWERED (row 22)"

**Location:** `scripts/lib/dev-cycle-read.sh:1443-1447`
**Type:** Invariant
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 21): "Covers order and conditions as traced through `check_answer`; the tests column of rows 19 and 20 does not list t23, which also pins both, and row 24 is Claim 22." · r3 (claim 20): "Covers every sentence the branch added or changed, plus a read of the older ones for staleness; older limits on other shapes were read, not run."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `check_answer`'s printed forms and `ges_baseline`'s reliance on them; does not cover other readers' use of the forms.

The last line prints `"$fr $a from $src"` only when `"$hit" == open` with a source, and otherwise `"$hit $a"`. An open entry with no source therefore prints `open`. `ges_baseline`'s first case arm takes exactly the four bare forms.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1713`, `scripts/lib/git-exec-state.sh:135-141`

---

## Claim 27: "Why" and "Known limits" for row 26, except the clearing clause

**Location:** `scripts/lib/dev-cycle-read.sh:1499-1521`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 24): "Covers the row 26 rationale, the near-line, bare-range and mid-text limits, and older range sentences re-read for staleness; the single-line limits are unchanged and were not re-run." · r3 (claim 20): "Covers every sentence the branch added or changed, plus a read of the older ones for staleness; older limits on other shapes were read, not run."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what is a conflict, what stays prose, what stays silent, and that a line of the entry's own does not clear the skip; does not cover what does clear it (Claim 25).

- A refused `[2]` range still refuses with a later `Q-1: [1]` in another file (E1, case D).
- `Q-1...2: [2]` and an empty `Q-1..2:` leave `keep` (cases L and L2). `Q-1..2: no, [2]` and a `[4]` are asserted as `keep` in the new case.
- I found no older sentence in this comment block that the branch made false, beyond Claims 18 and 21.

**Evidence:** `D/p.out`, `D/tests.out`

---

## Claim 28: "stands against an answer recorded after it until the owner removes that line or edits it to the recorded option (alone, when the entry's closing line cites that line: row 20)"

**Location:** `scripts/lib/dev-cycle-read.sh:1511-1516`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (claim 25): "Covers which edits end the skip; "a line of the entry's own does not clear it" is right (P, case C)." · r3 (claim 19): "Covers which edits return the entry to its recorded answer; the last clause (an own line does not clear it) is exact."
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

## Claim 29: "1 when it is known not to be (each file read and without it, or missing from COMMIT)"

**Location:** `scripts/lib/dev-cycle-read.sh:1557`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (claim 26): "Covers a file missing at the commit, a path that is a directory, three `FENCE_AWK` refusals, an unclosed fence and a duplicate heading; a NUL byte, a byte-order mark and a corrupt object were read, not run. A symlink at K returns 1, since its blob is read and holds no entry (E1, case H)." · r3 (claim 21): "Covers result 0, a file missing at K, a failed read, each kind of `FENCE_AWK` refusal tried and a duplicate heading; a symlink at K counts as "read and without it" (result 1), and a NUL byte and a corrupt object store were not run."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a questions file that is a symlink at COMMIT; right for the missing and plain-file cases. How likely this is was not assessed.
**Legibility-target:** for-author

`git cat-file blob` succeeds on a symlink and returns its target path as text, so `entry_at` returns 1 though no questions file was read. `check_answer` itself refuses that shape on main (row 3). End to end, a refused `[2]` whose commit had questions.md as a symlink, repaired since, printed `keep Q-1`, the silent reading the third result was added to stop. Precise version: name the exception, or say the test is of blobs and not of regular files.

**Evidence:** `S/fc2/9ET58w/entry.out`, `S/fc2/9ET58w/sym.out`, `scripts/lib/dev-cycle-read.sh:1561-1571`

---

## Claim 30: `entry_at`'s results 0 and 2

**Location:** `scripts/lib/dev-cycle-read.sh:1556`
**Type:** Error-handling
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (claim 26): "Covers a file missing at the commit, a path that is a directory, three `FENCE_AWK` refusals, an unclosed fence and a duplicate heading; a NUL byte, a byte-order mark and a corrupt object were read, not run. A symlink at K returns 1, since its blob is read and holds no entry (E1, case H)." · r3 (claim 21): "Covers result 0, a file missing at K, a failed read, each kind of `FENCE_AWK` refusal tried and a duplicate heading; a symlink at K counts as "read and without it" (result 1), and a NUL byte and a corrupt object store were not run."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 18 direct calls; result 1 for a non-regular file is Claim 26b.
**Legibility-target:** for-orchestrator-synthesis

- Returned 2: unclosed fence, odd fence, open comment, stray CR, NUL, BOM, a heading inside a fence, a duplicate heading, a directory at the path, a missing blob, a missing commit.
- Returned 0: the entry in either file, including when the other file is refused, which matches "no file read holds it" as the condition for 2.
- Returned 1: a file missing at the commit, or read without the entry.

**Evidence:** `S/fc2/9ET58w/entry.out`

---

## Claim 31: Skill step 7: a refused range line "is a `skip` when its text starts with another option and it may reach that entry (row 26 of the lib's table), and counts as prose otherwise"

**Location:** `skills/dev-cycle/SKILL.md:1036-1037`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 28): "Covers the new sentence and 7c's statements about the reader; "counts as prose otherwise" still allows rows 17 and 20 to print a skip." · r3 (claim 22): "Covers the sentence for the lib's five refusal results and section 7c's account of the baseline mode; read loosely, "such a refused range line" could include a plain line that does not reach the entry, which is no line at all (row 24), not prose."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers entries holding keep, drop or done; "counts as prose" does not mean silent (rows 17 and 20 can still refuse).

Same evidence as Claims 22 and 24. The same-option case beside another file line is a row 17 skip that calls the range `unrecognized` (E1, case D2).

**Evidence:** `D/tests.out`, `D/p.out`

---

## Claim 32: Skill section 7c's text is still true

**Location:** `skills/dev-cycle/SKILL.md:451-452`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 28): "Covers the new sentence and 7c's statements about the reader; "counts as prose otherwise" still allows rows 17 and 20 to print a skip." · r3 (claim 22): "Covers the sentence for the lib's five refusal results and section 7c's account of the baseline mode; read loosely, "such a refused range line" could include a plain line that does not reach the entry, which is no line at all (row 24), not prose."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the filter rule and the `refuse baseline:` routing for the new skip; does not re-verify the entry-filing and record steps.

- The mode still writes only on `keep Q-NNN` (E5, all 121 cases).
- The new skip arrives as `refuse baseline:` with a file and line. 7c's clause for a line "that disagrees with the entry's recorded answer, such as a later `Q-NNN: [2]`" covers it, since that is an example and not a limit.

**Evidence:** `D/corpus.out`, `scripts/lib/git-exec-state.sh:143`

---

## Claim 33: Test titles and comments

**Location:** `test/scripts/dev-cycle.bats:1330`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 29): "Covers each title and comment against its assertions; does not establish coverage of Claims 11 and 26b, which no case holds." · r3 (claim 23): "Covers the titles and comments the branch adds against what the tests assert; does not cover whole-suite results, which I did not run."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two new cases and the changed corpus case; does not establish coverage of the skip-to-keep case in Claim 7.

All three pass on the branch, and each comment matches the assertion below it. "Counts as prose" fits the last block, where the same refused option still gives row 20's skip.

**Evidence:** `D/tests.out`, `D/merge.out`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:220-221`

---

## Claim 34: Commit messages a6df247a and dc0a1cb9

**Location:** commits a6df247a, dc0a1cb9
**Type:** Reference / Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 30): "Covers all but f9f80d5f's "both … then refuse" sentence (Claim 11); the usage and skill sentences still give a short form of the rule beside the pointer to row 26." · r3 (claim 24): "Covers what the messages say about code and counts; "the fix-drift check found it" is process history I could not check."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described behaviour, "the old --merge --approved landed the merge", and the corrected tally; does not establish who found the miscount.

The old merge landed (E2). The pass 1 report holds 16 Verified, 9 Mostly accurate, 1 Stale and 1 Unverifiable verdict lines, 27 in all, matching its corrected header.

**Evidence:** `D/tests.out`, `docs/reviews/code-fact-check-report-2026-12-22-fix-refused-range-line-conflict.md:12-13`

---

## Claim 35: Commit f9f80d5f: "both a refused and a plain range line then refuse against an answered entry"

**Location:** commit f9f80d5f
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2 (claim 11): "Covers plain range lines with reach unknown (`entry_at` 2); whether the new `keep` is acceptable is not judged here." · r3 (claim 24): "Covers what the messages say about code and counts; "the fix-drift check found it" is process history I could not check."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that sentence; the rest of the message matches the diff.

They refuse only when the line gives another option than the recorded one. With the same option a plain range prints `keep Q-1` (E1, case M), and where the entry cites the line this replaced a skip (case A).

**Evidence:** `D/p.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:88`)

### Stale
- **Claim 6** (`docs/working/research-2026-12-15-answers-file-range-line.md:67`)

### Mostly accurate
- **Claim 4** (`docs/reviews/override-log.md:1181`)
- **Claim 8** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:14`)
- **Claim 9** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:45`)
- **Claim 12** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:92`)
- **Claim 13** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:92`)
- **Claim 21** (`scripts/lib/dev-cycle-read.sh:1402-1405`)
- **Claim 24** (`scripts/lib/dev-cycle-read.sh:1438`)
- **Claim 28** (`scripts/lib/dev-cycle-read.sh:1511-1516`)
- **Claim 29** (`scripts/lib/dev-cycle-read.sh:1557`)
- **Claim 35** (commit f9f80d5f)

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`)
- **Claim 16** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`)

## Escalations

- To security-reviewer (r1, r2): the plain-range change that turns a row 20 `skip` into `keep`, `scripts/lib/dev-cycle-read.sh:1649`. Answered: its finding 1.
- To security-reviewer (r1, r2): a questions file that was a symlink at the line's commit, `scripts/lib/dev-cycle-read.sh:1561`. Answered: its finding 2.
- To the orchestrator (r1, r3): whether claim 11 belongs in `docs/reviews/hallucination-patterns.md`. Answered: no; it is a wrong sentence about an existing check, not a made-up reference.

## Verdict stability

35 clusters; 28 agreed among the replicates that reported them, 7 disagreed (80% agreement; one cluster is a single-replicate detection):

- Claim 4: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 9: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 12: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 15: r1=Verified · r2=Verified · r3=Unverifiable
- Claim 21: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 29: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 35: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
