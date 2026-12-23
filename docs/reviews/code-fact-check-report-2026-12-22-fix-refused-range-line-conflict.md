Commit: 9e19b98e

# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/refused-range-line-conflict)
**Scope:** `git diff main...HEAD` at 9e19b98e, full branch; three replicates merged most severe first
**Checked:** 2026-12-22
**Commit:** 9e19b98e
**Replication:** k=3
**Total claims checked:** 27
**Summary:** 23 verified, 2 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Each section is carried from the replicate that gave the winning verdict; "claim N" inside a section is that replicate's own number, and its run letters are defined in its report (`code-fact-check-report-r1-…`, `-r2-…`, `-r3-…`). Pass 1's report (k=1, at a6df247a) is `code-fact-check-report-p1-2026-12-22-fix-refused-range-line-conflict.md`, pass 2's (k=3, at dc0a1cb9) `-p2-`. Claims 26 and 27 are the two that pass 2's security critic submitted.

---

## Claim 1: Decision-log row 76's 2026-12-22 amendment (Q-393 answered 2026-12-15; routes to Gradle's own portal; three outside Hosts got 403 and answered 200 directly; limits as reworded at 34e17cbb)

**Location:** `docs/decisions/log.md:99`
**Type:** Reference / Configuration
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 1): "Covers agreement with the watch, the answers file, the profile and merge 34e17cbb; does not establish the live host's behaviour today." · r3 (claim 1): "Covers the amendment against the pasted probe output, watch Q-393, the profile and the 34e17cbb diff; does not establish the network behaviour itself or any untried Host."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the recorded probe output, the watch entry, the profile and the 34e17cbb diff; does not establish how the hosts behave today.

- `docs/human-author/answers-12-15-26.txt:23-24` reads `plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]` and `registry.npmjs.org fronted=[403 <title>403 Forbidden] direct=[200 ]`. Line 25 and the watch entry show the same for the other two outside Hosts.
- `devcontainer-config/egress/android.txt` lists `plugins.gradle.org` and says "A Host nobody tried, such as another Gradle site, is not covered."
- `git diff 34e17cbb^1 34e17cbb` replaces the earlier paragraph with this one (paraphrased — no quote available because it is a multi-line diff).

**Evidence:** `docs/human-author/answers-12-15-26.txt:19-26`, `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt`

---

## Claim 2: FP-214 (a range line with another option and text under or after it left the recorded answer standing, "so an approved merge could land")

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 2): "Covers the old code landing such a merge in the fixture, and FP-214 being unused on main; does not establish that it ever happened to a real merge." · r3 (claim 2): "Covers the symptom on 0826f604 for text under the line (merge gate) and text after it (reader); does not establish that it ever happened in a real repository."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom on base 0826f604 and the ref path; does not establish that it ever happened in production.

On base code the new merge test fails with status 0 and `merged docs/working/briefs/2026-10-01-x.md ...` (E2).

**Evidence:** `P/bats1.log`

---

## Claim 3: Override-log row: "In a repo with no `questions-archive.md`, each entry a range line does not reach costs one more `git ls-tree`"

**Location:** `docs/reviews/override-log.md:1184`
**Type:** Performance
**Verdict:** Stale
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r2 (claim 3): "Covers the number of `git ls-tree` calls and the condition for them; does not establish a measurable time cost, nor question the Won't-Fix decision." · r3 (claim 3): "Covers the process count for unreached open entries beside one plain range line; does not establish a wall-time effect or challenge the Won't-Fix decision."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `git ls-tree` counts per `--check-answer` for answered entries under one plain range line; does not establish a wall-time effect that matters, and I measured none.

The row was true at dc0a1cb9, where `ls-tree` ran only after a failed read. HEAD calls `main_entry` for every questions file in which the entry is not found:

```bash
# LIB:1561-1569 (excerpt; the function ends at :1569 with `return "$no"` and `}` — read)
case "$rc $r" in "0 open"$'\n'*|... ) return 0 ;; esac
case "$(MAIN_SHA="$1"; main_entry "$f") $rc $r" in "absent "*|"blob 0 ") ;; *) no=2 ;; esac
```

`ls-tree` calls (E6):

| Case | base | dc0a1cb9 | HEAD |
|---|---|---|---|
| Both files present, entry not reached | 4 | 4 | 6 |
| Both files present, entry in the archive at K, reached | 4 | 4 | 5 |
| No archive file, entry not reached | 4 | 5 | 6 |

So the cost at HEAD is up to two calls, and it also falls on repos that have an archive (this one does) and on reached entries that sit in the archive. The row was committed in 94db2729, the same commit that changed the code. The Won't-Fix reason still holds in kind, but its stated size and condition do not. Rubric row C10 carries the same text.

**Evidence:** `P/cnt.log`, `scripts/lib/dev-cycle-read.sh:1561-1569`

---

## Claim 4: The other seven new override-log rows

**Location:** `docs/reviews/override-log.md:1179-1186`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 4): "Covers the described behaviours and "same on main"; does not establish "about 60 ms a pair", the effort estimate, or an end-to-end run of the unlanded-worktree case (row 1182, checked by reading the reach test and the Q-5 bats case)." · r3 (claim 4): "Covers the behaviours stated and "same on main"; does not establish the "about 60 ms a pair" or "about a day" figures, nor the unlanded-worktree row beyond its rule (row 24's, read and covered by the Q-5 case in t23)."
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviors named; does not establish the "about 60 ms a pair" figure (it matches the pass 1 performance record; I did not re-time it) or the "about a day" estimate.

- On both base and HEAD, `Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]`, an indented range line, `drop it`, `2 please`, `[1], except Q-1: [2]` and `[4]` all print `keep Q-1` (E4).
- The unlanded-entry row follows from `entry_at` returning 1 for an entry absent at that commit; the new bats case tests it with Q-5 (E2).
- Row 26 runs its blame inside the per-entry walk, `elif ! k="$(line_commit "$p" "$l")"` (LIB, row 26 branch), so cost multiplies as stated.

**Evidence:** `P/probe.log`, `P/bats1.log`

---

## Claim 5: Dated notes in the three older research docs, including "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `docs/working/research-2026-12-07-git-exec-state-c2.md:313`, `docs/working/research-2026-12-15-answers-file-range-line.md:70`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 5): "Covers the text this branch added and the corpus totals; does not establish the older text around the notes." · r3 (claim 5): "Covers the 2026-12-22 notes and the changed corpus counts; does not establish the docs' older counts independently."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the added notes and the new corpus counts; does not establish the older undated text or the historical counts at earlier commits.

The tally over the corpus is 121 cases: 65 written, 39 declined, 17 refused (E7b). The unmodified test passes in the checkout (E7). The notes' behavior statements, including the plain line whose reach cannot be told, match E1, E2 and E4.

**Evidence:** `P/n.cnt`, `P/ges-co.log`, `P/probe.log`

---

## Claim 6: RD: root cause and reproduction, with the old code's outputs

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:8-30`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 7): "Covers the three named cases on both versions; does not establish that the full suites pass." · r3 (claim 6): "Covers the mechanism and all three before/after results; does not establish other suites."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `dev-cycle.bats` and `build-loop-merge.bats` failures on base and all three passes on HEAD; does not establish the base failure of the corpus case (my extracted copy failed earlier, for a fixture reason, on both versions).

Base fails at the first assertion with `got:  keep Q-1`, and the old gate printed `merged ...` (E2).

**Evidence:** `P/bats1.log`, `P/ges-co.log`

---

## Claim 7: RD invariants and refusal table: the new reading "only turns `keep`, `drop` or `done` into `skip`, or rewords a skip"; it never answers

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14-49`
**Type:** Invariant
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 6): "Covers "only turns `keep`, `drop` or `done` into `skip`, or rewords a skip", every table row, and the pass-1 regression history; does not establish the parenthetical "(one that row 17, 18 or 20 printed)" as a complete list." · r3 (claim 7): "Covers the invariant (never a skip into an answer); does not establish the parenthesis as a full list, because a row 19 skip is reworded too."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the invariant and each table row; does not endorse the parenthesis "(one that row 17, 18 or 20 printed)" as a complete list.

- Over 750 ID readings, every base-to-HEAD change was keep, drop or done to `skip` (62) or `skip` to a reworded `skip` (38). No base `skip` became anything else (E1).
- Residue: a row 19 skip can also be reworded. Base printed `its entry in ... reads keep but ...:2 reads drop`; HEAD printed row 26's text for a plain range line of unknown reach (E1). I found no reader who would act wrongly on this, so it is not a separate finding.

**Evidence:** `P/fuzz1.txt`, `P/probe.log`

---

## Claim 8: RD "Callers" table

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:79-92`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 8): "Covers each caller's branch on a skip line; does not establish the board, rubric and re-ask callers by execution (the `--approved` and baseline callers are executed in Claims 7 and 21)." · r3 (claim 8): "Covers each caller's branch on `skip`; does not establish "where such a line had already refused" (`board.sh answer`) for one edge case, below."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each caller's `skip` arm and the completeness of the list by grep over `scripts`, `hooks` and `workflows`; does not establish board, rubric or re-ask-scan output by execution.

- Every non-comment `check_answer` call is in the table (paraphrased — no quote available because it is a grep result over many files).
- `scripts/lib/board-collect.sh:219` builds `r="UNREADABLE $id (check_answer: $r)"`.
- `scripts/lib/git-exec-state.sh:143` reads `"skip $1: "*) ... ges_refuse`.
- `scripts/approval-reask-scan.sh` has `cls="cannot-tell: $pid's answer cannot be read (...)"`.
- `scripts/build-loop.sh:3059` refuses when `-z "$n" || "$raw" == "$r"`, so a skip is refused there as before.

**Evidence:** `scripts/build-loop.sh:1990-2009`, `scripts/build-loop.sh:3053-3064`, `scripts/lib/board-answer.sh:233-284`, `scripts/lib/board-collect.sh:203-220`, `scripts/lib/rubric-check.sh:322-338`, `scripts/approval-reask-scan.sh:297-302`

---

## Claim 9: RD "Before and after": 458 IDs, byte-identical; the only range line is `Q-463..469: [1]`

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:96-98`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 9): "Covers 458 IDs with byte-identical output, one range line in the answers files, no measurable time difference, the grep hits and 125 added / 17 removed; does not establish the exact wall-clock figures, which depend on load." · r3 (claim 9): "Covers the repository's current data and the refused-line count; does not establish equal counts for entries a plain range line does not reach (two more `ls-tree` each, Claim 3)."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main at 31cd488e; does not establish the result for later states of main.

`cmp` reported the two 458-line outputs identical, with empty stderr (E5). A grep finds the one range line at `docs/human-author/answers-12-14-26.txt:9`.

**Evidence:** `P/all.old`, `P/all.new`

---

## Claim 10: RD timing: "before 1.41 to 1.66 s wall ... after 1.40 to 1.52 s"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Unverifiable
**Replicate annotations:** r2 (claim 9): "Covers 458 IDs with byte-identical output, one range line in the answers files, no measurable time difference, the grep hits and 125 added / 17 removed; does not establish the exact wall-clock figures, which depend on load." · r3 (claim 10): "Covers the wall and user times only; does not challenge the process counts of Claim 9."
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond the figures being a dated observation; does not establish that they were taken at HEAD rather than before `entry_at` gained its `main_entry` call.

The load average was about 40 when I started, so I did not repeat the timing. An idle machine and a repeat at 9e19b98e would be needed.

**Evidence:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`

---

## Claim 11: RD: git processes "identical on old and new code for 10 open entries, with and without refused range lines"; a blame is added only for a contradicted answered entry

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 9): "Covers 458 IDs with byte-identical output, one range line in the answers files, no measurable time difference, the grep hits and 125 added / 17 removed; does not establish the exact wall-clock figures, which depend on load." · r3 (claim 9): "Covers the repository's current data and the refused-line count; does not establish equal counts for entries a plain range line does not reach (two more `ls-tree` each, Claim 3)."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 10 open entries with no archive file, with no range line and with one refused one; does not establish equality for plain range lines, where HEAD adds up to two `ls-tree` calls (Claim 3).

Both versions ran 11 `cat-file`, 22 `ls-tree` and 2 `log` calls in both cases. Command `bash open10.sh`, cwd P, about 04:37:30Z, exit 0. Its counts went to the terminal only and were not saved to a file; the script can be re-run. The added blame sits inside `if [[ "$hit" =~ ^(keep|drop|done)$ && "$t" =~ ^(keep|drop|done)$ && "$t" != "$hit" ]]` (LIB, row 26 branch).

**Evidence:** `P/open10.sh`, `scripts/lib/dev-cycle-read.sh:1657-1666`

---

## Claim 12: Size figures: "About 125 lines added and 17 removed ... about 75 more"; commit 02dfe2c7's "217 code lines"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:119`
**Type:** Configuration
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 9): "Covers 458 IDs with byte-identical output, one range line in the answers files, no measurable time difference, the grep hits and 125 added / 17 removed; does not establish the exact wall-clock figures, which depend on load." · r3 (claim 11): "Covers each row's outcome, the line counts and the FP grep; does not establish the design rationale."
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers added plus removed lines outside `docs/`; does not establish the review limit the commit refers to.

`git diff --numstat` gives 125 added and 17 removed at a6df247a (142 lines), and 187 and 30 at HEAD (217 lines), a difference of 75 (paraphrased — no quote available because the figures are sums of command output).

**Evidence:** `git diff --numstat main...a6df247a`, `git diff --numstat main...HEAD`

---

## Claim 13: `dev-cycle.sh` usage text on refused range lines and row 26

**Location:** `scripts/dev-cycle.sh:91-99`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 10): "Covers all four refusal causes; does not state the plain range line whose commit has an unreadable questions file, which row 26 also refuses and the text leaves to the lib's comment." · r3 (claim 12): "Covers the four causes; does not mention the plain line of unknown reach, which the text leaves to row 26."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four causes (text, order, width, date); does not say that a plain line of unknown reach can also be row 26's skip, which the text leaves to the lib.

Each cause printed a skip in E4 when the option differed. The same option, or none, printed `keep Q-1` in E2.

**Evidence:** `P/probe.log`, `P/bats1.log`

---

## Claim 14: `ANSWERS_FILE_AWK` and `answers_index` comments on HINT, COMMIT and dating

**Location:** `scripts/lib/dev-cycle-read.sh:1236-1300`, `scripts/lib/dev-cycle-read.sh:1304-1318`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 11): "Covers a range row's HINT for every RESULT and which rows get a COMMIT; does not establish other readers of `ANS_ROWS` (a grep of `scripts/` found none outside the lib)." · r3 (claim 17): "Covers text the branch changed or could have made false; does not re-verify unchanged limits (merge dating, local calendar dates). The clearing clause is Claim 15."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the range row's HINT and which rows get a commit; does not establish the unchanged near-line grammar.

The awk sets `hint[nrows + 1] = option(r)` before RESULT is chosen. `answers_index` dates a range row only when `"$res" =~ ^(keep|drop|done)$`. A range with nothing after its colon and `[2]` on the next line prints `keep Q-1` (E4), so its next line is not a HINT.

**Evidence:** `P/probe.log`, `scripts/lib/dev-cycle-read.sh:1236-1382`

---

## Claim 15: Contract table: Terms, the five qualifiers, rows 24 and 26 with their printed texts, the bare-result comment, legend t23 and t24

**Location:** `scripts/lib/dev-cycle-read.sh:1386-1472`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 13): "Covers every text variant the two rows list (known reach, no blame date alone, no blame date after another cause, unreadable file for a refused and for a plain line, row 24's two reasons); does not establish wording for lines the reader does not take as ranges." · r3 (claim 14): "Covers conditions, order and texts. In Terms, a line of unknown reach "is row 26's or row 24's"; a plain one holding the recorded option, or beside an entry answered in prose, is neither and is passed over, which the code comment and research doc say."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows 16 to 26 as they bear on range lines, and every text form of rows 24 and 26; does not re-verify rows 1 to 15.

- All of row 26's texts were printed: WHY alone, WHY with the missing date, WHY with the unreadable file, `undated`, and the plain-line form `(a range line last changed at commit K, where a questions file cannot be read, so it may be for Q-1)` (E1, E2, E4).
- Both forms of row 24 were printed (E1, E2).
- Row 26 comes before rows 17, 19 and 20 for its own line (E1).
- The contract-table test passes (E2).

**Evidence:** `P/fuzz1.txt`, `P/bats1.log`, `P/probe.log`

---

## Claim 16: Contract table: Terms, the five qualifiers, rows 24 and 26 with their printed texts, the bare-result comment, legend t23 and t24

**Location:** `scripts/lib/dev-cycle-read.sh:1386-1472`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 12): "Covers the order of the rows, "does not reach", the clearing of HINT and the bare `unrecognized ID` note; rows 1 to 15 are unchanged and were read, not run." · r3 (claim 17): "Covers text the branch changed or could have made false; does not re-verify unchanged limits (merge dating, local calendar dates). The clearing clause is Claim 15."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows 16 to 26 as they bear on range lines, and every text form of rows 24 and 26; does not re-verify rows 1 to 15.

- All of row 26's texts were printed: WHY alone, WHY with the missing date, WHY with the unreadable file, `undated`, and the plain-line form `(a range line last changed at commit K, where a questions file cannot be read, so it may be for Q-1)` (E1, E2, E4).
- Both forms of row 24 were printed (E1, E2).
- Row 26 comes before rows 17, 19 and 20 for its own line (E1).
- The contract-table test passes (E2).

**Evidence:** `P/fuzz1.txt`, `P/bats1.log`, `P/probe.log`

---

## Claim 17: "Why" and "Known limits of row 26", except the parenthesis in 15b

**Location:** `scripts/lib/dev-cycle-read.sh:1473-1518`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 14): "Covers the text this branch changed; does not establish the older limits (date windows, renamed files, worded ranges)." · r3 (claim 17): "Covers text the branch changed or could have made false; does not re-verify unchanged limits (merge dating, local calendar dates). The clearing clause is Claim 15."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what conflicts, what stays prose, and that a line of the entry's own does not clear the skip; does not establish limits the text leaves out.

An own `Q-1: [1]` added in a later file still gives row 26's skip. Rewriting the range as prose, or removing it, gives `keep Q-1` (E4).

**Evidence:** `P/probe.log`

---

## Claim 18: "(rows 17 and 20 can then still refuse, unless it is the recorded option alone)"

**Location:** `scripts/lib/dev-cycle-read.sh:1513-1514`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2 (claim 14): "Covers the text this branch changed; does not establish the older limits (date windows, renamed files, worded ranges)." · r3 (claim 15): "Covers what clears row 26; the "unless" clause holds for row 20 and fails for row 17."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "unless" exception when the entry has another file line; does not dispute it when the range line is the entry's only file line and the entry cites no other.

With an own prose line `Q-1: fine` and the range edited to `Q-1..2: [1]`, the recorded option alone, HEAD prints `skip Q-1: ...:1 reads unrecognized but ...:2 reads keep`. That is row 17. Editing the same line to prose clears it (`keep Q-1`) (E4). So in this case the edit the text presents as safe is the one that still refuses.

A reader telling the owner how to clear the skip would recommend the wrong edit. The new skip is loud and names both lines, so the cost is one more round.

Precise version: row 17 can still refuse the recorded option alone when another of the entry's file lines is prose. By reading, row 20 can too, when the entry cites a different file whose line is gone.

**Evidence:** `P/probe.log` (cases "recorded option alone + an own prose line" and "prose instead"), `scripts/lib/dev-cycle-read.sh:1572-1710`

---

## Claim 19: `entry_at` header: returns 0, 1 and 2

**Location:** `scripts/lib/dev-cycle-read.sh:1555-1569`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 15): "Covers the cases below and that `MAIN_SHA` does not leak; does not establish cost (Claim 3) or a corrupt object store." · r3 (claim 13): "Covers the 17 shapes below and state leakage; does not establish a missing object (partial clone) or a tree naming a file twice, which were read only."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit shapes listed; does not establish behavior in a partial clone.

E3 results, with Q-1 in `questions.md` and Q-2 in the archive:

| State at the commit | Q-1 | Q-2 | Q-9 (nowhere) |
|---|---|---|---|
| Both files good, or `questions.md` executable | 0 | 0 | 1 |
| Archive missing | 0 | 1 | 1 |
| Both files or the directory missing | 1 | 1 | 1 |
| `questions.md` a symlink, a gitlink, or with an open fence | 2 | 0 | 2 |
| `docs/working` or `docs` a symlink | 2 | 2 | 2 |
| Archive with an open fence | 0 | 2 | 2 |
| Q-1's heading twice | 2 | 0 | 1 |
| Unresolvable commit | 2 | 2 | 2 |

`MAIN_SHA="$1"; main_entry "$f"` runs inside `$(...)`. The probe confirmed `MAIN_SHA` was unchanged afterwards. `main_entry` reads only `MAIN_SHA` and the by-name flag, so pointing it at another commit works.

**Evidence:** `P/ea.log`, `scripts/lib/dev-cycle-read.sh:393-410`

---

## Claim 20: Call-site comments, and "a range line whose reach cannot be told can only refuse"

**Location:** `scripts/lib/dev-cycle-read.sh:1640-1670`
**Type:** Invariant
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 16): "Covers old against new over 90 fixtures and the blame condition; does not establish that no extra git process of another kind is started (Claim 3)." · r3 (claim 16): "Covers old against HEAD over 1,320 readings (unclosed fence in either file, duplicate, symlink, symlinked directory, gitlink, missing file, late entry; cited closes included); does not re-run dc0a1cb9's regression."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both `entry_at` call sites and the comparison with base; does not amount to proof beyond the fuzz grammar plus reading.

- No case had a base `skip` become keep, drop, done or an answer at HEAD (E1: 750 readings, with open fences, duplicate headings, missing files, file and directory symlinks, and failing blame).
- By reading, the plain-line branch still does `continue` for any nonzero result, as base did. The refused-line branch clears HINT with `res=unrecognized; t=""`.
- A cited close whose line is gone, beside a plain same-option line of unknown reach, prints `skip` on base and at HEAD. It printed `keep Q-1` at f9f80d5f and dc0a1cb9 (E6).

**Evidence:** `P/fuzz1.txt`, `P/cnt.log`

---

## Claim 21: Skill step 7: a range line refused for its text, order, width or date is a `skip` when its text starts with another option and it may reach the entry, "and counts as prose otherwise"

**Location:** `skills/dev-cycle/SKILL.md:1036-1038`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 17): "Covers the new sentence, how the skip is cleared, and 7c's handling of a `refuse baseline:` line naming an answers file line; does not state the plain-line, unreadable-file case." · r3 (claim 18): "Covers refused lines against an answered entry; does not mention the plain line of unknown reach, which it leaves to the lib's comment."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rule for refused lines, and that section 7c's text on `refuse baseline:` lines still holds; does not mention plain lines of unknown reach.

Shown by E2 and E4. Section 7c's "one that disagrees with the entry's recorded answer" covers the new refusal, which names the file and line (E7).

**Evidence:** `P/bats1.log`, `P/probe.log`, `P/ges-co.log`, `skills/dev-cycle/SKILL.md:451-452`

---

## Claim 22: Skill step 7: "the owner clears it by correcting or removing that line"

**Location:** `skills/dev-cycle/SKILL.md:1038`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2 (claim 17): "Covers the new sentence, how the skip is cleared, and 7c's handling of a `refuse baseline:` line naming an answers file line; does not state the plain-line, unreadable-file case." · r3 (claim 19): "Covers both remedies; right for an entry answered in the questions file with no other file line, and incomplete for an entry closed from the refused line."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `--check-answer` prints after each kind of edit; does not dispute that removing the line clears row 26.

The printed reason faults the line's form ("answers with something other than one plain option"). The natural correction for an owner who means `[2]` is therefore a plain `Q-1..2: [2]`. That still prints a skip, `its entry in ... reads keep but ...:1 reads drop` (row 19) (E4). Row 26's wording goes away, but the entry stays blocked.

A cycle relaying this sentence would send the owner to an edit that does not unblock anything. The lib's own text is right: the line must "no longer start with another option". Precise version: the owner clears it by removing the line, or by editing it so it no longer starts with another option; if the new option is what they mean, the entry's recorded answer has to change.

**Evidence:** `P/probe.log` (case "corrected to plain [2]"), `scripts/lib/dev-cycle-read.sh:1509-1514`

---

## Claim 23: Skill section 7c: the baseline mode "writes only when `--check-answer` prints `keep Q-NNN`"; a `refuse baseline:` line may name an answers file line that disagrees

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (claim 18a): "Covers the rule for refused lines, and that section 7c's text on `refuse baseline:` lines still holds; does not mention plain lines of unknown reach." · r2 (claim 17): "Covers the new sentence, how the skip is cleared, and 7c's handling of a `refuse baseline:` line naming an answers file line; does not state the plain-line, unreadable-file case."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the unchanged section against the new skip; does not re-verify the rest of 7c.

The corpus passes with the refused range line as a refusal (E4). "one that disagrees with the entry's recorded answer, such as a later `Q-NNN: [2]`" covers row 26's text.

**Evidence:** `S/f3/t7NWdx/corpus.txt`, `scripts/lib/git-exec-state.sh:130-158`

---

## Claim 24: Titles and comments of the new and changed tests

**Location:** `test/scripts/dev-cycle.bats:1330-1413`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:220-221`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 18): "Covers that each case asserts what its title and comments say and passes on HEAD's code; does not establish coverage of a gitlink at that commit, which no test holds (P2 ran it)." · r3 (claim 21): "Covers the three new or changed cases and the contract-table case; does not cover the full suites."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what these three tests assert and that they pass at HEAD; does not establish the full suites.

All three pass at HEAD, and the first two fail on base (E2, E7).

**Evidence:** `P/bats1.log`, `P/ges-co.log`

---

## Claim 25: Commit messages of the six branch commits

**Location:** commits a6df247a, f9f80d5f, dc0a1cb9, 94db2729, 02dfe2c7, 9e19b98e
**Type:** Behavioral / Reference
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 19): "Covers the behaviour statements and "217 code lines against main"; does not establish process statements (which checks ran, or that the fix-drift check was over its size limit)." · r3 (claim 22): "Covers claims about the code and "Size: 217 code lines"; does not establish process notes (which reviews ran, why fix-drift did not) or re-run the dc0a1cb9 regression. f9f80d5f's "both a refused and a plain range line then refuse" is too broad on its own; 94db2729 corrects it by name."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers their behavior statements, reading f9f80d5f together with 94db2729's correction; does not establish process statements (which reviews ran, that the fix-drift check was skipped) or dc0a1cb9's recount.

- f9f80d5f says a plain range line of unknown reach refuses against an answered entry. 94db2729 corrects this to "only when it gives another option". E6 confirms the correction: at f9f80d5f the same option printed `keep Q-1` and another option printed a skip.
- 94db2729's "read keep where main printed a skip" also reproduces (E6).

**Evidence:** `P/cnt.log`

---

## Claim 26: "(a) With the entry on main at K, a refused range line starting with [2] or [3] turns a recorded [1] into a skip" for text after the option, text under it (CRLF included), swapped ends, a bold option, a "- " prefix with Q-A..Q-B, over 20 entries, and no blame date

**Submitted by:** security-reviewer (pass 2)
**Location:** `scripts/lib/dev-cycle-read.sh:1656-1670`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 20): "Covers all seven forms with [2], and [3] for text after the option and over 20 entries (the same `option()` path serves the rest); does not cover text that does not start with an option, such as `drop it`, `2 please`, `[4]` or `[1], except ...`, nor an indented or look-alike range line, all of which keep the recorded [1]." · r3 (claim 23): "Covers every listed shape with both `[2]` and `[3]`, except no blame date, run with `[2]` only; does not cover `drop it`, `2 please`, indented or look-alike lines, which stay `keep` (Claim 4)."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed shape against a recorded `[1]`, with `[3]` run for text after the option only; does not cover look-alike ranges, indented lines, or an option not at the start of the text, which stay `keep`.

Every listed shape printed `keep Q-1` on base and row 26's skip at HEAD, including CRLF with a blank line between and `**[2]**` alone (E4).

**Evidence:** `P/probe.log`

---

## Claim 27: "(b) approval() maps any `skip ID: ...` line to a refusal that quotes it, through --merge --approved"

**Submitted by:** security-reviewer (pass 2)
**Location:** `scripts/build-loop.sh:1990-2009`
**Type:** Error-handling
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (claim 21): "Covers the mapping for any one-line skip and one row 26 skip end to end; does not establish the refusals `--merge` makes before it asks for approval." · r3 (claim 24): "Covers the mapping for every skip by reading, and end to end for the text-under-it refusal; the other refusal kinds were not run through `--merge`."
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mapping by reading, and one row 26 skip end to end; does not establish every other skip text by execution.

`"skip $1: "*) MERGE_WHY="$1 does not approve this merge: ${r#"skip $1: "}"; return 1 ;;` (`scripts/build-loop.sh:2002`). `answer_word` leaves a skip line unchanged, since it rewrites only lines starting keep, drop, done or unrecognized. The merge test shows the refusal quoting the skip, and shows that the same option merges (E2).

**Evidence:** `P/bats1.log`, `scripts/build-loop.sh:1990-2009`

---

## Claims Requiring Attention

### Stale
- **Claim 3** (`docs/reviews/override-log.md:1184`)

### Mostly accurate
- **Claim 18** (`scripts/lib/dev-cycle-read.sh:1513-1514`)
- **Claim 22** (`skills/dev-cycle/SKILL.md:1038`)

### Unverifiable
- **Claim 10** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`)

## Escalations

None.

## Verdict stability

27 clusters; 24 agreed among the replicates that reported them, 3 disagreed (89% agreement):

- Claim 10: r1=Unverifiable · r2=Verified · r3=Unverifiable
- Claim 18: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 22: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
