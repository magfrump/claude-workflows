Commit: 9e19b98e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (fix/refused-range-line-conflict)
**Scope:** `git diff main...HEAD` at 9e19b98e (merge base 0826f604), full branch. Under docs/reviews/, only the eight new override-log rows were checked.
**Checked:** 2026-12-22
**Total claims checked:** 24
**Summary:** 20 verified, 2 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No Incorrect claim and no code/contract contradiction that changes a verdict. The three text findings are Claims 3, 15 and 19.

**Execution provenance.** Logs are under `S/f3/`, with S = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict`. All times are 2026-12-22, -08:00. "Old" is `S/old` unless stated.

| Log | Command (cwd) | Time | Exit |
|---|---|---|---|
| E1 `S/f3/iFiW7y/z1.txt`, `z2.txt` | `python3 fz.py 1 110`, `python3 fz.py 2 110` (`S/f3/iFiW7y`): random differential, old vs HEAD `--check-answer`, 220 fixtures, 1,320 readings | 20:26:44 to 20:29:26 | 0, 0 |
| E2 `S/f3/TfEQI2/dc.txt`, `blm.txt` | `bats -f 'a refused range line with another option\|contract table names only' test/scripts/dev-cycle.bats`; `bats -f 'refuses an entry answered \[1\] that a refused range line' test/scripts/build-loop-merge.bats` (checkout) | 20:29:26 | 0, 0 |
| E3 `S/f3/deXt5W/out.txt` | `bash p.sh` (`S/f3/deXt5W`): `entry_at` called directly, clearing cases, submitted shapes | 20:30:13 | 0 |
| E4 `S/f3/t7NWdx/corpus.txt` | `bats -f 'the accept rule is a filter'` on a `git archive HEAD` copy with one added line printing the counts (`S/f3/t7NWdx`) | 20:31:01 | 0 |
| E5 `S/f3/t7NWdx/oldnew.txt` | the three changed bats files over code extracted from 0826f604, the three named cases (`S/f3/t7NWdx`) | 20:31:01 | 1, 1, 1 (expected failures) |
| E6 `S/f3/t7NWdx/all.old`, `all.new` | `--check-answer` over all 458 IDs, old and new, then `cmp` (checkout) | ended 20:36:55 | 0 |
| E7 `S/f3/gEtPjo/out.txt` | `bash g.sh` (`S/f3/gEtPjo`): git processes counted by a PATH shim | 20:34:18 | 0 |
| E8 `S/f3/VQYKbk/out.txt` | `bash p.sh` (`S/f3/VQYKbk`): shapes that stay silent | 20:34:40 | 0 |

---

## Claim 1: Row 76: "the watch named above as open was answered on 2026-12-15 by a host probe with a direct comparison ... The three outside Hosts tried ... got 403 Forbidden, and each answered 200 directly"

**Location:** `docs/decisions/log.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the amendment against the pasted probe output, watch Q-393, the profile and the 34e17cbb diff; does not establish the network behaviour itself or any untried Host.

- The output reads `registry.npmjs.org fronted=[403 <title>403 Forbidden] direct=[200 ]`, with the same 403/200 pattern for the other two outside Hosts.
- It also reads `plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`.
- `android.txt:87` lists `plugins.gradle.org`.
- The 34e17cbb diff replaces the earlier "Refused for the four Hosts tried" wording (paraphrased — no quote available because the replaced comment block is 13 lines).

**Evidence:** `docs/human-author/answers-12-15-26.txt`, `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt:73-88`

---

## Claim 2: FP-214: "...left-the-recorded-answer-standing-so-an-approved-merge-could-land-after-the-owner-took-it-back"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom on 0826f604 for text under the line (merge gate) and text after it (reader); does not establish that it ever happened in a real repository.

On old code the merge case printed `merged docs/working/briefs/2026-10-01-x.md ...`, one commit after the owner's `Q-001..002: [2]` (E5). `Q-1..2: [2], but` read `keep Q-1` on old code (E3).

**Evidence:** `S/f3/t7NWdx/oldnew.txt`, `S/f3/deXt5W/out.txt`

---

## Claim 3: "In a repo with no `questions-archive.md`, each entry a range line does not reach costs one more `git ls-tree`"

**Location:** `docs/reviews/override-log.md:1184`
**Type:** Performance
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the process count for unreached open entries beside one plain range line; does not establish a wall-time effect or challenge the Won't-Fix decision.

The row describes dc0a1cb9, where `ls-tree` ran only when a blob read failed. 94db2729, the commit that added the row, made it run for every questions file that does not hold the entry:

```bash
# scripts/lib/dev-cycle-read.sh:1566
case "$(MAIN_SHA="$1"; main_entry "$f") $rc $r" in "absent "*|"blob 0 ") ;; *) no=2 ;; esac
```
(excerpt ends :1566; enclosing entry_at() continues to :1569 — read)

E7 measured, old to new:

| | No archive file | Archive present |
|---|---|---|
| 1 unreached entry | 4 to 6 `ls-tree` | 4 to 6 |
| 10 unreached entries | 22 to 42 | 22 to 42 |

So the cost is two more per unreached entry, whether or not the archive exists. An entry found only in the archive costs one more, by reading. A reader would take repos with an archive, this one included, as unaffected.

**Precise version:** "each entry a range line does not reach costs two more `git ls-tree`, one per questions file". The performance finding behind it (pass 2 #2, rubric C10) was measured on the older code too.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1560-1569`, `S/f3/gEtPjo/out.txt`

---

## Claim 4: The other seven new override-log rows (look-alike lines, repeated blame, `[1], except` and `[4]`, unlanded entry, helper, older docs, `drop it` / `2 please` / indented)

**Location:** `docs/reviews/override-log.md:1179-1186`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviours stated and "same on main"; does not establish the "about 60 ms a pair" or "about a day" figures, nor the unlanded-worktree row beyond its rule (row 24's, read and covered by the Q-5 case in t23).

`Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]`, `Q-1..2: [1], except Q-1: [2]`, `Q-1..2: [4]`, `drop it`, `2 please` and an indented range line all print `keep Q-1` on both versions (E8).

**Evidence:** `S/f3/VQYKbk/out.txt`, `scripts/lib/dev-cycle-read.sh:1636-1674`

---

## Claim 5: Dated notes in the three older research docs, including "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `:313`; `docs/working/research-2026-12-15-answers-file-range-line.md:70`; `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 2026-12-22 notes and the changed corpus counts; does not establish the docs' older counts independently.

The corpus printed `COUNTS NW=65 NT=121` and passed (E4). That leaves 56 cases, which is 39 declined plus 17 refused if the 39 is unchanged. The one changed case failed on old code with `want r, got: baseline written` (E5). The Presence note matches the plain-line branch quoted in Claim 14.

**Evidence:** `S/f3/t7NWdx/corpus.txt`, `S/f3/t7NWdx/oldnew.txt`

---

## Claim 6: Root cause and Reproduction ("the option was thrown away ... before `check_answer` could compare it"; three cases fail on old code, pass on new)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:9`, `:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism and all three before/after results; does not establish other suites.

- Old code set the range row's hint to `""` (diff at `scripts/lib/dev-cycle-read.sh:1277`).
- All three failures match the doc's quoted output (E5).
- All three pass on HEAD (E2, E4).

**Evidence:** `S/f3/t7NWdx/oldnew.txt`, `S/f3/TfEQI2/dc.txt`, `S/f3/TfEQI2/blm.txt`, `S/f3/t7NWdx/corpus.txt`

---

## Claim 7: "the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (one that row 17, 18 or 20 printed)"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:14`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the invariant (never a skip into an answer); does not establish the parenthesis as a full list, because a row 19 skip is reworded too.

0 of 1,320 readings went from a skip to anything else (E1). In the row 19 case, a plain range of unknown reach sits before the entry's own `Q-4: **[2]**`. Old code printed `...reads keep but ...:2 reads drop`; HEAD prints row 26 for line 1. Both are skips, so nothing acts differently.

**Evidence:** `S/f3/iFiW7y/z1.txt`, `S/f3/iFiW7y/z2.txt`

---

## Claim 8: The Callers table and the sentence on which callers have tests

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:79-92`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each caller's branch on `skip`; does not establish "where such a line had already refused" (`board.sh answer`) for one edge case, below.

A grep over scripts/ and hooks/ finds no caller missing from the table (paraphrased — no quote available because the claim covers absence of code). The branches:

- Gate: `"skip $1: "*) MERGE_WHY=...` (`scripts/build-loop.sh:2002`)
- Baseline: `"skip $1: "*) ... ges_refuse` (`scripts/lib/git-exec-state.sh:143`)
- Listing: `r="UNREADABLE $id (check_answer: $r)"` (`scripts/lib/board-collect.sh:219`)
- Rubric: a comment says "change no verdict" (`scripts/build-loop.sh:1962-1963`)

**Edge:** an open entry with its own prose line, plus a plain range line of unknown reach, reads `unrecognized Q-1 from ...`, which the board accepts. Once answered `[1]` it reads row 26's skip (E3, reader half only). By reading, the board then stops before the ref moves, so it fails closed.

**Evidence:** `scripts/build-loop.sh:1990-2009`, `:3054-3064`, `scripts/lib/board-answer.sh:233-284`, `scripts/lib/rubric-check.sh:323-339`, `scripts/approval-reask-scan.sh:297-301`, `S/f3/deXt5W/out.txt`

---

## Claim 9: "Every ID in both questions files (458) ... the outputs are byte-identical"; the only range line is `Q-463..469: [1]`; git process counts identical for 10 open entries

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:98`, `:102`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repository's current data and the refused-line count; does not establish equal counts for entries a plain range line does not reach (two more `ls-tree` each, Claim 3).

`cmp` was silent over 458 lines (E6). Ten open entries beside a refused line cost 49 git processes on both versions, and a contradicted entry adds one blame (E7). A grep found one range-like line, `answers-12-14-26.txt:9`.

**Evidence:** `S/f3/t7NWdx/all.old`, `S/f3/t7NWdx/all.new`, `S/f3/gEtPjo/out.txt`

---

## Claim 10: "before 1.41 to 1.66 s wall ... after 1.40 to 1.52 s ... No measurable difference"

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the wall and user times only; does not challenge the process counts of Claim 9.

I did not re-time it: load was about 40 and the brief asked for light load, so execution is required and was withheld. The text does not name the commit timed, and `entry_at` changed in both later fix commits.

**Evidence:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:102`

---

## Claim 11: Refusal table, design choices, size counts and the roadmap notes in the research doc

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:32-75`, `:104-129`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's outcome, the line counts and the FP grep; does not establish the design rationale.

- Every "skip" row of the table was reproduced (E3), as was "recorded answer stands" (E8).
- `git diff --numstat` outside docs/ gives 125 added and 17 removed at a6df247a, and 187 plus 30 (217) at HEAD. "About 75 more" is right as added plus removed (142 to 217).
- The FP grep returns the four listed IDs plus FP-214 itself.

**Evidence:** `S/f3/deXt5W/out.txt`, `S/f3/VQYKbk/out.txt`, `docs/failure-patterns.md:339-356`

---

## Claim 12: Usage: "A range line refused for its text, order, width or date can be a skip for an answered entry too, when it starts with an option other than the recorded keep, drop or done (row 26)"

**Location:** `scripts/dev-cycle.sh:96-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four causes; does not mention the plain line of unknown reach, which the text leaves to row 26.

All four causes print the skip (E3).

**Evidence:** `S/f3/deXt5W/out.txt`, `scripts/lib/dev-cycle-read.sh:1665-1674`

---

## Claim 13: `entry_at` header: returns 0, 1, 2

**Location:** `scripts/lib/dev-cycle-read.sh:1555-1561`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 17 shapes below and state leakage; does not establish a missing object (partial clone) or a tree naming a file twice, which were read only.

| Result | Shapes run directly (E3) |
|---|---|
| 0 | held in either file; held while the other is missing, symlinked, unclosed-fenced or duplicated; held in an executable file |
| 1 | in neither file; archive missing; both missing; empty file |
| 2 | symlinked file; symlinked `docs/working`; gitlink; directory at the path; unclosed fence; duplicate heading |

`MAIN_SHA` was unchanged, `pipefail` stayed off and stderr was empty after every call. The assignment sits inside `$(MAIN_SHA="$1"; main_entry "$f")` (`:1566`), a subshell. Both call sites use `x=0; entry_at ... || x=$?` and handle all three results.

**Evidence:** `scripts/lib/dev-cycle-read.sh:393-413`, `:1560-1569`, `:1651-1682`, `S/f3/deXt5W/out.txt`

---

## Claim 14: Contract rows 24 and 26, their printed texts, and Terms (HINT, K, "does not reach")

**Location:** `scripts/lib/dev-cycle-read.sh:1387-1416`, `:1441`, `:1443`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers conditions, order and texts. In Terms, a line of unknown reach "is row 26's or row 24's"; a plain one holding the recorded option, or beside an entry answered in prose, is neither and is passed over, which the code comment and research doc say.

t23 asserts the exact strings, unreadable-file and no-blame variants included, and passes (E2). The plain-line branch:

```bash
# scripts/lib/dev-cycle-read.sh:1652-1653
if [[ "$x" == 2 && "$hit" =~ ^(keep|drop|done)$ && "$res" != "$hit" ]]; then
  echo "skip $a: its entry in $where reads $hit but $p:$l has $res (a range line last changed at commit ${k:0:12}, where a questions file cannot be read, so it may be for $a)"; return
```
(excerpt ends :1653; enclosing check_answer() continues to its closing brace — read)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1572-1715`, `test/scripts/dev-cycle.bats:1330-1411`, `S/f3/TfEQI2/dc.txt`

---

## Claim 15: "stands ... until the owner removes that line or edits it so that it no longer starts with another option (rows 17 and 20 can then still refuse, unless it is the recorded option alone)"

**Location:** `scripts/lib/dev-cycle-read.sh:1510-1514`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what clears row 26; the "unless" clause holds for row 20 and fails for row 17.

With a recorded `[1]`, a prose line `Q-1: thanks`, and the range line edited to exactly `Q-1..2: [1]`, HEAD still prints `skip Q-1: ...:1 reads unrecognized but ...:2 reads keep`, which is row 17 (E3). In the cited-close case the same edit does clear, giving `keep Q-1`. Someone told to write the recorded option alone would still be left with a skip when another file line is prose.

**Precise version:** move the exception to row 20 only: "row 20 can then still refuse unless it is the recorded option alone; row 17 can whenever another file line reads differently".

**Evidence:** `S/f3/deXt5W/out.txt`, `scripts/lib/dev-cycle-read.sh:1687-1688`

---

## Claim 16: "a range line whose reach cannot be told can only refuse" (code comment "the same one backs nothing"; 94db2729)

**Location:** `scripts/lib/dev-cycle-read.sh:1648-1650`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers old against HEAD over 1,320 readings (unclosed fence in either file, duplicate, symlink, symlinked directory, gitlink, missing file, late entry; cited closes included); does not re-run dc0a1cb9's regression.

- No case where the base prints a skip and HEAD prints keep, drop, done or an answer (`bad 0`, both seeds).
- By reading, `entry_at` returns 0 for the same inputs as before.
- Every non-zero result on a plain line either prints a skip or reaches `continue`, as the base did.

**Evidence:** `S/f3/iFiW7y/z1.txt`, `S/f3/iFiW7y/z2.txt`, `scripts/lib/dev-cycle-read.sh:1646-1661`

---

## Claim 17: Rows 16 to 23 and 25, the qualifiers, "Why", the other known limits, the `ANSWERS_FILE_AWK` and `answers_index` comments, and the "change them together" comment

**Location:** `scripts/lib/dev-cycle-read.sh:1238-1257`, `:1310-1313`, `:1409-1449`, `:1474-1541`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers text the branch changed or could have made false; does not re-verify unchanged limits (merge dating, local calendar dates). The clearing clause is Claim 15.

- Row 26 fires before rows 17, 19 and 20 for its own line, in either file order (E2, E3).
- A same-option refusal, prose, `[4]`, an empty range and look-alike lines stay silent (E8).
- `ges_baseline` matches a bare `"unrecognized $1"` (`scripts/lib/git-exec-state.sh:135`), as the amended comment says.

**Evidence:** `S/f3/TfEQI2/dc.txt`, `S/f3/deXt5W/out.txt`, `S/f3/VQYKbk/out.txt`

---

## Claim 18: Skill step 7: "a range line refused for its text, order, width or date is a `skip` when its text starts with another option and it may reach that entry ..., and counts as prose otherwise"

**Location:** `skills/dev-cycle/SKILL.md:1036-1038`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers refused lines against an answered entry; does not mention the plain line of unknown reach, which it leaves to the lib's comment.

Same runs as Claims 12 and 14.

**Evidence:** `S/f3/deXt5W/out.txt`, `S/f3/TfEQI2/dc.txt`

---

## Claim 19: Skill step 7: "the owner clears it by correcting or removing that line"

**Location:** `skills/dev-cycle/SKILL.md:1038`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers both remedies; right for an entry answered in the questions file with no other file line, and incomplete for an entry closed from the refused line.

With `Q-1: [1] (from ...:1)` recorded and line 1 now `Q-1..2: [2] or so`, removing the line only swaps the skip for row 20's: `records "Q-1: [1] (from ...)", but no line of that answers file ... reads that option` (E3). The contract says a cited file's deletion leaves that skip "for good" (`scripts/lib/dev-cycle-read.sh:1491-1493`). Correcting it to plain `[1]` clears it. A cycle that relays "remove the line" sends the owner to an edit that leaves the entry stuck.

**Precise version:** add "removing it does not clear an entry closed from that line (row 20)".

**Evidence:** `S/f3/deXt5W/out.txt`, `scripts/lib/dev-cycle-read.sh:1707-1711`

---

## Claim 20: Skill section 7c: the baseline mode "writes only when `--check-answer` prints `keep Q-NNN`"; a `refuse baseline:` line may name an answers file line that disagrees

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the unchanged section against the new skip; does not re-verify the rest of 7c.

The corpus passes with the refused range line as a refusal (E4). "one that disagrees with the entry's recorded answer, such as a later `Q-NNN: [2]`" covers row 26's text.

**Evidence:** `S/f3/t7NWdx/corpus.txt`, `scripts/lib/git-exec-state.sh:130-158`

---

## Claim 21: New and changed test titles and comments

**Location:** `test/scripts/dev-cycle.bats:1330-1411`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:220-221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three new or changed cases and the contract-table case; does not cover the full suites.

All four pass on HEAD (E2, E4). Titles and comments match the assertions (paraphrased — no quote available because the main case is about 80 lines).

**Evidence:** `S/f3/TfEQI2/dc.txt`, `S/f3/TfEQI2/blm.txt`, `S/f3/t7NWdx/corpus.txt`

---

## Claim 22: The six commit messages

**Location:** commits a6df247a, f9f80d5f, dc0a1cb9, 94db2729, 02dfe2c7, 9e19b98e
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers claims about the code and "Size: 217 code lines"; does not establish process notes (which reviews ran, why fix-drift did not) or re-run the dc0a1cb9 regression. f9f80d5f's "both a refused and a plain range line then refuse" is too broad on its own; 94db2729 corrects it by name.

217 matches `git diff --numstat` (187 + 30). The behaviours are those of Claims 6, 13, 14 and 16.

**Evidence:** `git log main..HEAD`, `scripts/lib/dev-cycle-read.sh:1560-1569`

---

## Submitted Claims

## Claim 23: "with the entry on main at K, a refused range line starting with [2] or [3] turns a recorded [1] into a skip for text after the option, text under it (CRLF included), swapped ends, a bold option, a '- ' prefix with Q-A..Q-B, over 20 entries, and no blame date"

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1665-1674`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed shape with both `[2]` and `[3]`, except no blame date, run with `[2]` only; does not cover `drop it`, `2 please`, indented or look-alike lines, which stay `keep` (Claim 4).

Each shape read `keep Q-1` on old code and `skip Q-1: ... has drop` or `has done` on HEAD (E3). In the "- " case the line also had text after its option.

**Evidence:** `S/f3/deXt5W/out.txt`

---

## Claim 24: "approval() in scripts/build-loop.sh maps any 'skip ID: ...' line to a refusal that quotes it, through --merge --approved"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2002`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mapping for every skip by reading, and end to end for the text-under-it refusal; the other refusal kinds were not run through `--merge`.

```bash
# scripts/build-loop.sh:2002
"skip $1: "*) MERGE_WHY="$1 does not approve this merge: ${r#"skip $1: "}"; return 1 ;;
```
(excerpt ends :2002; enclosing approval() continues to :2009 — read)

`answer_word` changes only keep, drop, done and unrecognized lines, so a skip arrives whole. The bats case checks exit 2, the full quoted text and that main did not move (E2).

**Evidence:** `scripts/build-loop.sh:1990-2009`, `test/scripts/build-loop-merge.bats:35-38`, `:359-368`, `S/f3/TfEQI2/blm.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 3** (`docs/reviews/override-log.md:1184`): the cost is now two `git ls-tree` per unreached entry, with or without an archive file; the row says one, and only without it.

### Mostly Accurate
- **Claim 15** (`scripts/lib/dev-cycle-read.sh:1513-1514`): "unless it is the recorded option alone" holds for row 20, not row 17.
- **Claim 19** (`skills/dev-cycle/SKILL.md:1038`): removing the line does not clear an entry closed from it; row 20 then refuses.

### Unverifiable
- **Claim 10** (`docs/working/research-2026-12-22-refused-range-line-conflict.md:102`): needs a timed re-run at HEAD on a quieter machine.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned whole, with `Commit: 9e19b98e` at the top.
- **Answered:** all six areas of the shared context's "Claims that particularly need checking" and both submitted claims. No base-skip to HEAD-answer case was found.
- **Out of scope:** code quality, full test suites, and the pass 1 and 2 review records other than the override-log rows. No file in the checkout was edited, no report file was written, the hallucination log needed no entry, and none of my probes is still running.
- **Escalate:** nothing blocking. Claims 3, 15 and 19 are text-only fixes; Claim 19 matters most, since the cycle may relay it to the owner.
