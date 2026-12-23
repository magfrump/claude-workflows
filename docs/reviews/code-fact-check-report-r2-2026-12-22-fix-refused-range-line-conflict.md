Commit: 9e19b98e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-refused-range-line-conflict (branch fix/refused-range-line-conflict)
**Scope:** `git diff main...HEAD` at 9e19b98e (base 0826f604). Records under docs/reviews/ were read as context only, except the eight new override-log rows.
**Checked:** 2026-12-22 (probe timestamps are UTC, 2026-12-23T04:27Z to 04:40Z)
**Total claims checked:** 21
**Summary:** 20 verified, 0 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

**Result:** one finding, minor. An override-log row understates the cost of `entry_at` since 94db2729 (Claim 3). No case was found where the base prints a skip and HEAD prints anything else. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Executed-claim provenance.** All probes are in D = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/f3/h0aqe3`. S is its grandparent directory, the run's scratch directory.

| Log | Command | cwd | Exit | Time (UTC) |
|---|---|---|---|---|
| P1 `D/p1.out` | `timeout 560 bash D/p1.sh D` (direct `entry_at`, 22 line shapes old/new, failed blame, clearing, git process counts) | probe repo D/r | 0 | 04:27:04 to 04:27:30 |
| P2 `D/p2.out` | `timeout 580 bash D/p2.sh D` (`entry_at` with a gitlink; 90 random repos, old against new) | D/r | 0 | 04:27:51 to 04:29:07 |
| P3 `D/p3.out` | `timeout 60 bash D/p3.sh D` (`approval()` extracted, `check_answer` stubbed) | checkout, read only | exit code not captured separately; output complete | after 04:40:14 |
| P4 `D/p4.out` | `timeout 110 bash D/p4.sh D` (main, dc0a1cb9 and HEAD compared) | D/r | 0 | ends 04:40:05 |
| R `D/repro.out` | `timeout 170 bats -f PATTERN FILE` for the new `dev-cycle.bats` and `build-loop-merge.bats` cases | D/oldrun (old code, new bats files), then the checkout | 1 and 1 on old; 0 and 0 on HEAD | 04:29:09 to 04:29:31 |
| CO `D/corpus-old.out` | `timeout 280 bats -f 'accept rule is a filter' test/scripts/git-exec-state.bats`; then the contract-table case | D/oldrun; then the checkout | 1; 0 | 04:29:43 to 04:32:32 |
| CN `D/corpus-new.out` | the same corpus case, one tally line added to a copy | D/newrun (HEAD's two scripts) | 0 | 04:35:42 to 04:40:14 |
| I `D/ids.out` | `bash S/all.sh SCRIPT OUT` for old and new, `cmp`, then `bash S/time.sh S` | checkout, read only | `cmp` printed "identical"; no overall exit code captured | from 04:32:32 |

---

## Claim 1: "Amended 2026-12-22 (Q-393): the watch named above as open was answered on 2026-12-15 by a host probe with a direct comparison ..."

**Location:** `docs/decisions/log.md:99`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the watch, the answers file, the profile and merge 34e17cbb; does not establish the live host's behaviour today.

The watch reads "`plugins.gradle.org` (fronted=[200 Gradle - Plugins], direct=[200 Gradle - Plugins])" and "the three outside Hosts were refused" (`docs/working/watching.md:423`). The profile says "That name is listed below in its own right, so this adds no reach" and "each of which answered 200 directly" (`devcontainer-config/egress/android.txt:75-81`). `git diff 34e17cbb^1 34e17cbb` replaces the older paragraph (paraphrased — no quote available because it is a multi-line diff).

**Evidence:** `docs/working/watching.md:413-425`, `devcontainer-config/egress/android.txt:73-88`, `docs/human-author/answers-12-15-26.txt:21-22`

---

## Claim 2: FP-214, "... left-the-recorded-answer-standing-so-an-approved-merge-could-land-after-the-owner-took-it-back"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old code landing such a merge in the fixture, and FP-214 being unused on main; does not establish that it ever happened to a real merge.

On the old code R shows `status 0` and `merged docs/working/briefs/2026-10-01-x.md ...` after the owner's `Q-001..002: [2]`.

**Evidence:** R (`D/repro.out`), `docs/failure-patterns.md:356`

---

## Claim 3: "In a repo with no `questions-archive.md`, each entry a range line does not reach costs one more `git ls-tree`"

**Location:** `docs/reviews/override-log.md:1184`
**Type:** Performance
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the number of `git ls-tree` calls and the condition for them; does not establish a measurable time cost, nor question the Won't-Fix decision.

The statement was true of dc0a1cb9, the commit that review measured. Commit 94db2729, which added this row, also changed the code. `entry_at` now runs `main_entry` (one `ls-tree`) for every questions file that does not hold the entry, present or missing:

```bash
# scripts/lib/dev-cycle-read.sh:1561-1570 (loop body; whole function read)
    case "$rc $r" in "0 open"$'\n'*|...) return 0 ;; esac
    case "$(MAIN_SHA="$1"; main_entry "$f") $rc $r" in "absent "*|"blob 0 ") ;; *) no=2 ;; esac
```

`ls-tree` calls for 10 entries beside one plain range line (P1, P4):

| Case | main | dc0a1cb9 | HEAD |
|---|---|---|---|
| Not reached, no archive file, `questions.md` present at K | 22 | 32 | 42 |
| Not reached, archive file present | 22 | 22 | 42 |
| Reached, entries held in the archive | 22 | not run | 32 |
| Reached, entries open in `questions.md` | 22 | not run | 22 |

The precise version: each entry a plain range line does not reach costs two more `ls-tree` calls in any repo, and each reached entry held in the archive costs one. A reader of the row would conclude that a repo with an archive, such as this one, pays nothing.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1561-1570`, `scripts/lib/dev-cycle-read.sh:393-410`, P1 (`D/p1.out`), P4 (`D/p4.out`)

---

## Claim 4: The other seven new override-log rows

**Location:** `docs/reviews/override-log.md:1179-1183`, `docs/reviews/override-log.md:1185-1186`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described behaviours and "same on main"; does not establish "about 60 ms a pair", the effort estimate, or an end-to-end run of the unlanded-worktree case (row 1182, checked by reading the reach test and the Q-5 bats case).

P1 prints `keep Q-1` on both old and new code for `Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]`, `[1], except Q-1: [2]`, `[4] x`, `drop it`, `2 please` and an indented range line. Row 26's repeated dating is `elif ! k="$(line_commit "$p" "$l")"` inside the per-entry walk (`scripts/lib/dev-cycle-read.sh:1663`; enclosing `check_answer` read to its end).

**Evidence:** P1 (`D/p1.out`), `scripts/lib/dev-cycle-read.sh:1572-1705`

---

## Claim 5: Dated notes in the three older research docs, including "65 write and 17 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `docs/working/research-2026-12-07-git-exec-state-c2.md:313`, `docs/working/research-2026-12-15-answers-file-range-line.md:70`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text this branch added and the corpus totals; does not establish the older text around the notes.

CN tallies 121 cases: 65 `baseline written`, 39 `declined`, 17 `refuse baseline`. The refused-range and unreadable-file notes match P1 and R.

**Evidence:** CN (`D/corpus-new.out`), P1 (`D/p1.out`), R (`D/repro.out`)

---

## Claim 6: Research doc root cause, invariants, refusal table and design choices ("an unknown reach only ever refuses")

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:6-77`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers "only turns `keep`, `drop` or `done` into `skip`, or rewords a skip", every table row, and the pass-1 regression history; does not establish the parenthetical "(one that row 17, 18 or 20 printed)" as a complete list.

- **Refusals only:** in P2, 90 random repositories gave 85 changed lines, and every changed line is a skip on HEAD (`nonskip-after-change=0`).
- **History:** in P4, for a cited close whose line was deleted, main and HEAD print row 20's skip, and dc0a1cb9 prints `keep Q-1`, as the doc says.
- **Residue, no action needed:** a row 19 skip can be reworded too. With `Q-1: [2]` above a plain `Q-1..2: [2]` whose commit has an unreadable questions file, the base prints row 19 and HEAD prints row 26 (P1). A row 24 skip is reworded as well, which the doc says elsewhere.

**Evidence:** P1 (`D/p1.out`), P2 (`D/p2.out`), P4 (`D/p4.out`), `scripts/lib/dev-cycle-read.sh:1572-1705`

---

## Claim 7: Research doc "Reproduction" (three cases fail on the old code as described and pass on the new)

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three named cases on both versions; does not establish that the full suites pass.

- The `dev-cycle.bats` case fails at its first assertion with `got:  keep Q-1`.
- The `build-loop-merge.bats` case fails with `merged ...`.
- The corpus case fails with `want r, got: baseline written: ... (--check-answer: keep Q-001)`.
- All three pass on HEAD's code.

**Evidence:** R (`D/repro.out`), CO (`D/corpus-old.out`), CN (`D/corpus-new.out`)

---

## Claim 8: Research doc "Callers" table

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:79-94`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each caller's branch on a skip line; does not establish the board, rubric and re-ask callers by execution (the `--approved` and baseline callers are executed in Claims 7 and 21).

- Board listing: `r="UNREADABLE $id (check_answer: $r)"` (`scripts/lib/board-collect.sh:219`).
- Board answer: `*) nope "${r#skip }" ;;` (`scripts/lib/board-answer.sh:243`).
- Re-ask scan: `cls="cannot-tell: $pid's answer cannot be read (...)"` (`scripts/approval-reask-scan.sh:303`).
- Rubric gate: only `"keep $x"|"drop $x"|"done $x"|"unrecognized $x"` closes a row (`scripts/lib/rubric-check.sh:334`).
- `file_cleared` refuses when `-z "$n" || "$raw" == "$r"` (`scripts/build-loop.sh:3059`).

(Each excerpt sits inside a longer unit. I read `check_answer`, `approval`, `file_cleared` and `ges_baseline` whole. I read the four board, re-ask and rubric units around the branch only.)

**Evidence:** `scripts/lib/board-collect.sh:196-226`, `scripts/lib/board-answer.sh:233-284`, `scripts/approval-reask-scan.sh:297-303`, `scripts/lib/rubric-check.sh:320-338`, `scripts/build-loop.sh:3054-3064`, `scripts/lib/git-exec-state.sh:130-160`

---

## Claim 9: Research doc before/after on this repository, timing, row 76 check, pattern grep and line counts

**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:96-119`
**Type:** Behavioral / Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 458 IDs with byte-identical output, one range line in the answers files, no measurable time difference, the grep hits and 125 added / 17 removed; does not establish the exact wall-clock figures, which depend on load.

- I ran all 458 IDs on both versions: `identical`.
- Five alternating timing runs gave 1.03 to 1.11 s user on the old code and 0.97 to 1.11 s on the new.
- The process-count sentence holds for the case it names (open entries, with and without refused range lines). For plain range lines see Claim 3.
- `git diff --numstat 0826f604..a6df247a` outside docs gives 125 added and 17 removed. The later "about 75 more" matches changed lines (62 added, 13 removed), not added lines alone.

**Evidence:** I (`D/ids.out`), `docs/human-author/answers-12-14-26.txt:9`, `docs/failure-patterns.md:339-350`

---

## Claim 10: Usage text, "A range line refused for its text, order, width or date can be a skip for an answered entry too ..."

**Location:** `scripts/dev-cycle.sh:96-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four refusal causes; does not state the plain range line whose commit has an unreadable questions file, which row 26 also refuses and the text leaves to the lib's comment.

P1 prints the row 26 skip for text after or under the option, swapped ends, over 20 entries and a failed blame.

**Evidence:** P1 (`D/p1.out`), `scripts/lib/dev-cycle-read.sh:1657-1675`

---

## Claim 11: HINT and COMMIT comments on `ANSWERS_FILE_AWK` and `answers_index`

**Location:** `scripts/lib/dev-cycle-read.sh:1236-1300`, `scripts/lib/dev-cycle-read.sh:1304-1318`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a range row's HINT for every RESULT and which rows get a COMMIT; does not establish other readers of `ANS_ROWS` (a grep of `scripts/` found none outside the lib).

`pend = 0; hint[nrows + 1] = option(r)` is set before RESULT is chosen. `rp` can later rewrite only RESULT to `noted`. In `answers_index`, `line_commit` runs only when `"$res" =~ ^(keep|drop|done)$`. (Excerpts from inside both units; both read whole.)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1300`, `scripts/lib/dev-cycle-read.sh:1333-1376`

---

## Claim 12: Contract Terms, the five qualifiers, rows 16 to 23 and 25, and the note after the table

**Location:** `scripts/lib/dev-cycle-read.sh:1387-1445`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the rows, "does not reach", the clearing of HINT and the bare `unrecognized ID` note; rows 1 to 15 are unchanged and were read, not run.

- Row 26 is tested before the row 17 comparison for its own line, and `res=unrecognized; t=""` stops row 18 from reading a range's HINT.
- The final line prints `from $src` only for an open entry (`if [[ -n "$src" && "$hit" == open ]]`), so a bare `unrecognized ID` is an answered entry.
- P1 shows rows 18 and 19 unchanged for a bare line and for a plain readable range.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1572-1705`, P1 (`D/p1.out`), CO (`D/corpus-old.out`, contract-table case passes)

---

## Claim 13: Rows 24 and 26, conditions and printed texts

**Location:** `scripts/lib/dev-cycle-read.sh:1437`, `scripts/lib/dev-cycle-read.sh:1439`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every text variant the two rows list (known reach, no blame date alone, no blame date after another cause, unreadable file for a refused and for a plain line, row 24's two reasons); does not establish wording for lines the reader does not take as ranges.

Observed: `has drop (a range line that has no commit git blame can name as its last change)`, the form with `, and has no commit git blame can name ...` after another cause, and `(a range line last changed at commit 5f792c5e5e38, where a questions file cannot be read, so it may be for Q-1)`. The new bats case pins the remaining variants and passes on HEAD.

**Evidence:** P1 (`D/p1.out`), P2 (`D/p2.out`), R (`D/repro.out`)

---

## Claim 14: "Why" and "Known limits" text, including what clears the row 26 skip

**Location:** `scripts/lib/dev-cycle-read.sh:1472-1538`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text this branch changed; does not establish the older limits (date windows, renamed files, worded ranges).

P1, clearing sequence:
- Adding `Q-1: [1]` as the entry's own line leaves the skip.
- Editing the range to `[1] x` beside that own line gives row 17's skip.
- `[1]` alone gives `keep`.
- Removing the file gives `keep`.
- `Q-1...2: [2]`, `[1], except ...`, `[4]`, and an option on the line after an empty range all leave `keep`.

**Evidence:** P1 (`D/p1.out`), `scripts/lib/dev-cycle-read.sh:1498-1518`

---

## Claim 15: `entry_at` header, "Returns 0 when it is, 1 when it is known not to be ..., and 2 when that cannot be told"

**Location:** `scripts/lib/dev-cycle-read.sh:1555-1560`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cases below and that `MAIN_SHA` does not leak; does not establish cost (Claim 3) or a corrupt object store.

| Questions files at the commit | Result |
|---|---|
| Both missing | 1 |
| One missing, the other holds the entry | 0 |
| One missing, the other without it | 1 |
| Fence left open, entry in neither readable file | 2 |
| Fence left open, other file holds the entry | 0 |
| Duplicate heading of this ID | 2 (another ID: 0 or 1) |
| Symlinked file | 2 |
| Symlinked parent directory | 2 |
| Gitlink | 2 |
| Commit does not exist | 2 |

`MAIN_SHA="$1"` is set inside `$(...)`, and `main_entry` reads only `MAIN_SHA` and `MAIN_BY_NAME`. After the calls `MAIN_SHA` was unchanged and `f`, `no` and `rc` were unset in the caller.

**Evidence:** P1 (`D/p1.out`), P2 (`D/p2.out`, gitlink and archive-fence cases), `scripts/lib/dev-cycle-read.sh:393-410`, `scripts/lib/dev-cycle-read.sh:1561-1570`

---

## Claim 16: Comments at both call sites ("the line can only refuse: another option ... is row 26's skip, and the same one backs nothing"; "no other entry pays for a git blame")

**Location:** `scripts/lib/dev-cycle-read.sh:1632-1675`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers old against new over 90 fixtures and the blame condition; does not establish that no extra git process of another kind is started (Claim 3).

P2 mixes recorded [1], [2], prose, open and file-cited entries with fenced, missing, symlinked and duplicate-heading questions files: no base skip became `keep`, `drop`, `done` or an answer. The code agrees. The changed plain-range branch either returns a skip or reaches `continue`, as the base did for the same lines, and the changed refused branch only adds a return with a skip.

**Evidence:** P2 (`D/p2.out`), P4 (`D/p4.out`), `scripts/lib/dev-cycle-read.sh:1644-1675`

---

## Claim 17: Skill step 7 sentence, and section 7c still true

**Location:** `skills/dev-cycle/SKILL.md:1036-1038`, `skills/dev-cycle/SKILL.md:451-452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new sentence, how the skip is cleared, and 7c's handling of a `refuse baseline:` line naming an answers file line; does not state the plain-line, unreadable-file case.

"The owner clears it by correcting or removing that line" matches P1, with the row 17 caveat the lib states. Section 7c's sentence about a line "that disagrees with the entry's recorded answer" covers the new refusal, which CN shows as `refuse baseline`.

**Evidence:** P1 (`D/p1.out`), CN (`D/corpus-new.out`)

---

## Claim 18: New and changed test titles and comments

**Location:** `test/scripts/dev-cycle.bats:1330-1411`, `test/scripts/build-loop-merge.bats:359-368`, `test/scripts/git-exec-state.bats:220-221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each case asserts what its title and comments say and passes on HEAD's code; does not establish coverage of a gitlink at that commit, which no test holds (P2 ran it).

The contract-table case also passes, so t23 and t24 each name exactly one title.

**Evidence:** R (`D/repro.out`), CO (`D/corpus-old.out`), CN (`D/corpus-new.out`)

---

## Claim 19: Behavioural and size claims in the six commit messages

**Location:** commits a6df247a, f9f80d5f, dc0a1cb9, 94db2729, 02dfe2c7, 9e19b98e
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the behaviour statements and "217 code lines against main"; does not establish process statements (which checks ran, or that the fix-drift check was over its size limit).

- 187 added plus 30 removed outside docs is 217.
- f9f80d5f's overstatement about plain lines is corrected in 94db2729's own message.
- 94db2729's account of the deleted cited line matches P4.

**Evidence:** P4 (`D/p4.out`), R (`D/repro.out`); numstat paraphrased — no quote available because it is command output over six files

---

## Submitted Claims

## Claim 20: "With the entry on main at K, a refused range line starting with [2] or [3] turns a recorded [1] into a skip for text after the option, text under it (CRLF included), swapped ends, a bold option, a '- ' prefix with Q-A..Q-B, over 20 entries, and no blame date"

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1657-1675`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all seven forms with [2], and [3] for text after the option and over 20 entries (the same `option()` path serves the rest); does not cover text that does not start with an option, such as `drop it`, `2 please`, `[4]` or `[1], except ...`, nor an indented or look-alike range line, all of which keep the recorded [1].

Every listed form prints `skip Q-1: ...` on HEAD. The base prints `keep Q-1` for each one run on both versions; the failed-blame cases were run on HEAD only.

**Evidence:** P1 (`D/p1.out`)

---

## Claim 21: "approval() maps any 'skip ID: ...' line to a refusal that quotes it, through --merge --approved"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:1990-2009`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mapping for any one-line skip and one row 26 skip end to end; does not establish the refusals `--merge` makes before it asks for approval.

`"skip $1: "*) MERGE_WHY="$1 does not approve this merge: ${r#"skip $1: "}"; return 1 ;;` (`scripts/build-loop.sh:2002`; excerpt from `approval()`, read to its end). The caller prints `refuse $a: $MERGE_WHY` (`scripts/build-loop.sh:3231`). `answer_word` leaves a skip whole even when its text holds " from PATH:LINE" (P3). The `--approved` bats case passes on HEAD, and its `refused` helper pins the quoted text.

**Evidence:** P3 (`D/p3.out`), R (`D/repro.out`), `scripts/build-loop.sh:1990-2009`, `scripts/build-loop.sh:3231`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 3** (`docs/reviews/override-log.md:1184`): the row gives dc0a1cb9's cost. Since 94db2729 an entry a plain range line does not reach costs two more `git ls-tree` calls in any repo, with or without an archive file, and a reached entry held in the archive costs one. Correct the count and drop the "no `questions-archive.md`" condition.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format, returned whole, with `Commit: 9e19b98e` at the top.
- **Answered:** yes. All six groups of claims in the shared context were checked, by execution where the claim could be run. For group 3, no base skip became an answer in 90 randomized fixtures, and reading the code agrees.
- **Out of scope:** the full test suites and `hermeticity-lint` were not run. Process statements in commit messages and the exact wall-clock figures were not verified. Code quality was not assessed.
- **Escalate:** nothing blocks landing on factual grounds. Claim 3 is a one-row correction to a record. No hallucination-pattern entry is due, because there is no Incorrect verdict.
