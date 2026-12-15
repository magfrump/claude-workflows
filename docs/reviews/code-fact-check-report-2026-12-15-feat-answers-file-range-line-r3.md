Commit: 1aa2088d

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-15-answers-file-range-line` (branch `feat/answers-file-range-line`, HEAD 1aa2088d)
**Scope:** branch diff `main...HEAD` (main = afaef4f2). Files: `scripts/lib/dev-cycle-read.sh` (ANSWERS_FILE_AWK, answers_index, ans_names, entry_at, check_answer with its comment table and "Why"); the `--check-answer` header of `scripts/dev-cycle.sh`; step 7 of `skills/dev-cycle/SKILL.md`; the t21 and t22 comments in `test/scripts/dev-cycle.bats`; `docs/working/research-2026-12-15-answers-file-range-line.md`; the Fixed cells of the rubric `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md`; and the bodies of commits 5af9ef61, c0a21abd and f9dab9e9. This is replicate r3 of pass 3, the final confirming pass.
**Checked:** 2026-12-15
**Total claims checked:** 40
**Summary:** 33 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

I read the hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) first. Three of its entries are test tallies in commit messages ("All 85 tests", "mode1-equiv 33", "2481 ok"). I checked claim 36 (the "607 ok" tally) against that pattern by running the suites and quoting the `1..N` plan line; it does not match the pattern. No other claim resembles a logged pattern. I found no new fabrication, so nothing needs appending.

**How the probes ran.** FC below means `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r3`. Every executed claim ran in a throwaway git repo or a scratch clone under FC, never in `/workspace`.
- Probes `p1.sh` to `p9.sh` source `FC/harness.sh`. It reproduces the bats `setup()` environment (isolated git config and identity, `HOME` in scratch, and the `af_entries`/`af_commit` helpers copied from `test/scripts/dev-cycle.bats`). Each probe calls `bash $WT/scripts/dev-cycle.sh --check-answer ...`, where `WT` is the branch worktree.
- Each probe ran as `timeout 120 bash FC/pN.sh 2>&1 | tee FC/logs/pN.txt` with cwd FC, between 2026-12-15T18:49Z and 18:58Z, and each exited 0. A probe's skip lines are its output, not failures.
- Scratch clones and worktrees:
  - `FC/clone`, with main moved to afaef4f2 or 3f64b5a6 as each claim states.
  - `FC/c5af`: 5af9ef61.
  - `FC/c5af-oldlib`: 5af9ef61 with c2a2d07c's lib.
  - `FC/head-nocap`: 1aa2088d with the length cap removed.
  - `FC/mainlib`: afaef4f2.
- None of my processes is still running. The bats processes visible under the shared uid belong to another session's worktree (`wt-2026-12-15-git-exec-state-answer-filter`).

---

## Claim 1: Each ✅ Fixed status cell in the rubric names a commit that makes the stated change

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:19-71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each ✅ Fixed row (R1, A1, A2, A4 to A9, A11 to A16, A18, C1, C2, C4 to C8, C13, C15) cites a commit whose diff contains the change the row's note describes. It does not establish that every further assertion in the author notes is true: A11's "a single line's text is unchanged" is refuted in a corner case (claim 37). It does not re-verify the acknowledged rows A3, A10, A17, C3, C9 to C12, C14 and C16; I read their recorded reasoning and found nothing wrong.

Paraphrased — no quote available because the evidence is 25 separate `git show <sha> -- <path> | grep` results, summarised per row.

- **7339d4d4** makes these changes:
  - A1: adds `noted` to ANSWERS_FILE_AWK (5 added lines).
  - A2: adds the `own` flag.
  - A4: relabels the legend `t20`/`t21` → `t21`/`t22` and adds the `uniq -d` legend check.
  - A5: adds `a range line that` to row 17.
  - A6: rewrites the dev-cycle.sh header.
  - A7: adds "the window above" and "line of its own" to SKILL step 7.
  - A8: changes "31 answers files" to "28 answers files".
  - A9: rewrites the research doc's Task status.
  - C1: adds the code-span and 20-digit test lines.
  - C2: fixes the "For the dev cycle" window wording.
  - C4: adds "has the merge as K".
  - C5: adds "Q-7 is not Q-007".
  - C6: adds t21/t22 to the test columns of rows 12, 16, 17, 19 and 20.
  - C7: adds "per number".
- **5af9ef61** makes these changes:
  - R1 and C8: the new row 24 remedy, `take $a out of the range too`.
  - A11: the three `cw` lines.
  - A6 and A12: "B not below A ... last changed" in the dev-cycle.sh header.
  - A13: "opened on or before the file's last change" in SKILL.
  - A14: "DATE SHA".
  - A15: "no line of $a's own".
  - A18: the Rollback "same option" sentence.
  - C1: the test ID 18446744073709551617.
  - C13: `(Q-?)?` in the looks-like regex.
  - C15: "not counting the range line".
- **A16** ("this revision") is c0a21abd's own rubric diff, which rewrites the cells of C1, C8 and A6.

**Evidence:** `git show 7339d4d4`, `git show 5af9ef61`, `git show c0a21abd` (paths `scripts/lib/dev-cycle-read.sh`, `scripts/dev-cycle.sh`, `skills/dev-cycle/SKILL.md`, `test/scripts/dev-cycle.bats`, `docs/working/research-2026-12-15-answers-file-range-line.md`)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "70 of the 169 answer lines ... have text directly under them, 2 more after a blank line (not counting the range line itself ...) [observed: awk ... at 069c1fe3]"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts over the 28 `docs/human-author/answers-*` blobs at 069c1fe3, counting answer lines outside fences, treating fence lines as text and excluding the range line. It does not establish the counts at other commits; 3f64b5a6 and afaef4f2 hold the same 28 files.

I ran an awk over the 28 blobs: `FC/count.awk`, invoked as `awk -f ../count.awk *` in `FC/corpus`, exit 0, 2026-12-15T18:53Z. It printed `answer lines 169 text directly under 70 after blank 2 range directly 0 range after blank 1`. The one range line comes after a blank line under an answer line, and the parenthesis excludes it.

**Evidence:** `FC/count.awk`; `FC/corpus/` (blobs copied with `git cat-file blob 069c1fe3:...`); command output quoted above

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Over the 28 answers files on the default branch it matches no line (the one range line is the only line starting `Q-NNN` not followed by a colon)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the looks-like regex as of HEAD (`(Q-?)?` included) over the 28 blobs at 069c1fe3, fenced lines included. It does not establish the claim for answers files added later.

`git ls-tree` lists 28 `answers-*` files at each of 069c1fe3, 3f64b5a6 and afaef4f2. I ran the detector regex copied from `scripts/lib/dev-cycle-read.sh:1278`, excluding the range shape, and it printed nothing. `grep -nE '^(- )?Q-[0-9]+'` with lines starting `Q-NNN:` filtered out printed only `answers-12-14-26.txt:9:Q-463..469: [1]`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`; `FC/corpus/`; command run in `FC/corpus` at 2026-12-15T18:53Z, exit 0, output quoted above

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "[observed: awk over the 28 ... files ..., 1,414 lines] one line names a question ID anywhere but at the start of its own answer line (`See Q-117; ...`)"

The same figure appears as "1 line in 1,414" in 5af9ef61's body, in rubric row A10 and in "Not done here".

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154` (also `:306`, the 5af9ef61 body and rubric row A10)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count, and the count of lines that name a Q-ID anywhere other than at the start of their own answer line, over the 28 blobs at 069c1fe3. It does not establish which denominator the author meant beyond what the numbers show.

1,414 is awk's record count: `awk 'END{print NR}' *` prints `awk NR total 1414`. `wc -l` gives 1,398 because 16 files lack a final newline.

Four lines name a Q-ID other than at the start of their own answer line (`grep -n 'Q-[0-9]' * | grep -vE ':[0-9]+:(- )?Q-[0-9]+:'`):
- `answers-10-12-26.txt:11` (`See Q-117; ...`)
- `answers-11-20-26.txt:188` (`... (Q-155, Q-121) ...`)
- `answers-11-20-26.txt:227` (`... Split to Q-168 and Q-182 ...`)
- `answers-11-3-2026.txt:7` (`... Q-165 [1]). Run it on the`)

The last three sit inside code fences (fence lines at 125 and 236 in the first file, at 4 and 25 in the second), and the reader never reads fenced lines. So the claim holds for the lines the reader reads. But its numerator counts only unfenced lines while its denominator counts every line, fenced ones included.

Precise version: "one unfenced line in 1,414 (four counting fenced pastes) names another entry". The conclusion drawn from it (design choice 4, path b) is not affected.

**Evidence:** `FC/corpus/` (blobs at 069c1fe3); commands run in `FC/corpus` at 2026-12-15T18:53Z, exit 0, output quoted above

**Legibility-target:** for-author

---

## Claim 5: "[observed: a throwaway repo] under a single line's answer the same shapes are equally unseen: `Q-466: [1]` followed by `* Q-466: [2]`, `Q-466 : [2]` or `Q-0466: [2]` prints `keep Q-466 from …:1`, and so does a note above it"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes and a note above the line, for an open entry with an Opened: date. It does not establish behaviour for an answered entry.

`FC/p6.sh` (P6a) printed `keep Q-466 from docs/human-author/answers-s.txt:1` for each of the three shapes. With `hold Q-466` written above the line it printed `keep Q-466 from docs/human-author/answers-s.txt:2`.

**Evidence:** `FC/logs/p6.txt` (run 2026-12-15T18:56Z, exit 0); `scripts/lib/dev-cycle-read.sh:1265-1268`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: Rollback: after a revert "an entry already closed from a range line turns into row 20's skip ..., which the owner clears by adding a single line for it, with the same option, to the answers file the entry cites"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's reader (afaef4f2, the pre-branch lib) on an entry closed citing a range line, before and after a same-option single line is added to the cited file. It does not establish the image-release timing the paragraph also mentions.

`FC/p8.sh` with `DC=FC/mainlib/scripts/dev-cycle.sh` first printed `skip Q-3: its entry in docs/working/questions.md records "Q-3: [1] (from docs/human-author/answers-r.txt:1)", but no line of that answers file on the default branch reads that option for Q-3 now (deleted, changed, or the file gone)`. After `Q-3: [1]` was added to that file it printed `keep Q-3`. On the first state, the branch's lib prints `keep Q-3`.

**Evidence:** `FC/logs/p8.txt` (run 2026-12-15T18:58Z, exit 0)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: The pre-mortem's "Covered" cells and the test-specification table name tests that pin each family

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:216-227,237-252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pre-mortem rows 1 to 5 and 7 to 15 and the ten rows of the test-specification table, checked against t21, t22 and the orchestrator case, all of which pass. It does not cover row 6's row citation (claim 8) or row 12's "unchanged" (claim 9). Row 16 says "Not covered", which is accurate.

Paraphrased — no quote available because the mapping spans about 30 assertions in two test files. Each family maps to a test assertion:

| Pre-mortem row | Test assertion |
|---|---|
| 1 | `'Q-7..1000000: [1]'` (near) and `Q-18446744073709551617` (open) |
| 2 | `'- Q-007..Q-011: drop'` with entries Q-007 to Q-011 |
| 3 and 4 | Q-021 (`open`, then row 16's skip after the touch) and Q-022 (row 24) |
| 5 | `'see Q-012..012: [1] above'`, the fenced copy and the code span |
| 7 | `'Q-4..4: [1] but not Q-4'` and `'except Q-9, hold that one'` |
| 8 | the t22 skips for prose and `[4]` |
| 9 | the range in `notes.txt` |
| 10 | `'Q-6..5: [1]'` and `'Q-30..50: [1]'` |
| 11 | Q-008 (row 17) and Q-010 (row 19) |
| 12 | the narrowed range and the range made prose after the close |
| 13 | the eleven-shape near loop, `Q-7..Q9` included |
| 15 | `'Q-9.: [2]'` |

The test-spec table's "an entry with its own line still reads it" is pinned by `keep Q-9 from $G:1`, asserted after `Q-9: [1]` is appended under `Q-9.: [2]`. Pre-mortem row 1's "the test fails without the cap" was executed (claim 33).

Test runs at HEAD:
- `bats test/scripts/dev-cycle.bats` (cwd the worktree, started 2026-12-15T18:45:21Z, exit 0): `1..116`, 116 `ok`, 0 `not ok`. t21 is `ok 60` and t22 is `ok 61`.
- `bats --filter 'cycle-diff' test/scripts/build-loop-orchestrator.bats` (2026-12-15T18:48:47Z, exit 0): `1..17`, 17 `ok`. The range case is `ok 12`.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1309`; `test/scripts/build-loop-orchestrator.bats:1268-1275`; `FC/logs/bats-dev-cycle.txt`; `FC/logs/bats-orch-cycle-diff.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: Pre-mortem row 6: "A list that starts with a single ID (`Q-1, Q-5..7: [1]`) is not seen and reads as nothing (row 13)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:242`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line `Q-1, Q-5..7: [1]` for open entries dated 2026-10-12. It does not establish behaviour for undated entries, which do reach row 13.

The line is not seen: `FC/p4.sh` (P4c) printed `open Q-1`, `open Q-5` and `open Q-6`.

But row 13 is "H open, O none, no file line" (`scripts/lib/dev-cycle-read.sh:1397`), the undated case. For a dated open entry with no file line the deciding row is 22, "otherwise: ... | H ID" (`:1406`). Row 22 is reached at the last line of `check_answer`:

```bash
# scripts/lib/dev-cycle-read.sh:1603 (excerpt ends :1603; enclosing check_answer() continues to :1604 — read)
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

Precise version: "reads as nothing (row 13 for an undated entry, row 22 for a dated one)". The output is `open ID` either way.

**Evidence:** `FC/logs/p4.txt` (run 2026-12-15T18:50Z, exit 0); `scripts/lib/dev-cycle-read.sh:1397,1406,1603`

**Legibility-target:** for-author

---

## Claim 9: Pre-mortem row 12: "A closed entry whose range line is later edited | Row 20, unchanged, keyed on path and ID. Test. Covered."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:248`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 20's condition and its test. It does not establish that row 20's printed text is unchanged; it is not.

Row 20's condition is unchanged. It keys on the path, the option and the digits, not on the line number (`scripts/lib/dev-cycle-read.sh:1585`: `if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi`). t21 covers it.

But 5af9ef61 changed row 20's printed cause to `(${cw:-deleted, changed, or the file gone})` (`:1600`), with `cw` set from a refused range line (`:1580`). The research doc itself says so at `:70`.

Precise version: "Row 20, its condition unchanged; its cause names a refused range line".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1580,1585,1599-1600`; `test/scripts/dev-cycle.bats:1220-1243`

**Legibility-target:** for-author

---

## Claim 10: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:265`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox on 2026-12-15. It does not establish the result on another host, since it depends on the environment.

`timeout 60 scripts/confine-tests.sh --probe` (cwd the worktree, 2026-12-15T18:55Z) exited 3. Its first line was `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `FC/logs/confine.txt`, `FC/logs/confine.ts`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: The research doc's "What exists" and Invariants statements about the close path and the reader

The statements checked:
- `file_cleared` and `QDIFF_AWK`'s `fileclosed` parse no answers file, so a range answer reaches them as an ordinary `keep Q-NNN from PATH:LINE`.
- No other file reads `ANS_ROWS`.
- The awk is mawk.
- `main_file` treats a leading `odd ` or `unbalanced ` as a refusal.
- The new ANS_ROWS field goes before HINT and is never empty.

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:23-24,31-33`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named functions and the close of an entry citing a range line, which the orchestrator case pins. It does not establish the cited line range "3053-3062": that is file_cleared's body at both 3f64b5a6 and HEAD, where `file_cleared() {` itself is line 3052.

- `file_cleared` rebuilds the closing line from check_answer's output (`scripts/build-loop.sh:3057-3062`, `r="$1: [$n] (from ${raw#"$r from "})"`).
- `fileclosed` checks only the shape `id ": [" N "] (from " ... ")"` (`:2714`).
- The orchestrator case "--cycle-diff takes a --file-answered close of an entry a range line answers" passes (`ok 12`).
- `rg -n ANS_ROWS scripts` finds no hit outside the lib.
- `readlink -f $(command -v awk)` prints `/usr/bin/mawk`.
- `main_file` has `case "$FILE_OUT" in odd\ *) ... unbalanced\ *)` (`scripts/lib/dev-cycle-read.sh:614-617`).
- The row is built with `"${csha[$p]:--}"` before `"$t"` (`:1348`).

**Evidence:** `scripts/build-loop.sh:2708-2718,3047-3063`; `scripts/lib/dev-cycle-read.sh:602-618,1348`; `FC/logs/bats-orch-cycle-diff.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "`hooks/live-verify-gate.sh` lists none of the changed files (its `enforcement` and `host_tools` patterns are under `devcontainer-config/`)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:197`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two patterns at HEAD. It does not establish the gate's other branches.

The patterns are `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` (`hooks/live-verify-gate.sh:116`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...)'` (`:124`). The branch changes only `scripts/`, `skills/`, `test/` and `docs/`.

**Evidence:** `hooks/live-verify-gate.sh:113-124`; `git diff --stat main...HEAD`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "For the dev cycle": a range is refused when it reaches an entry not yet filed, and "the skip says what to do: add the entry's own line to that same answers file (a line in another answers file does not lift it)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 24's skip; the remedy in the range's own file, with the range's option and with another option; and a line in another file that sorts before or after the range's file. It does not establish behaviour when the range's file was added before the entry's Opened: date: row 16 decides there, and row 24 is never reached.

`FC/p1.sh` results:
- P1a prints the row 24 skip for Q-022.
- P1b puts `Q-022: [1]` in `answers-a.txt`, which sorts before the range's file `answers-b.txt`. It prints the same skip.
- P1c adds `Q-022: [1]` to the range's own file. It prints `keep Q-022 from docs/human-author/answers-b.txt:1`.
- P1d adds `Q-022: [2]` while Q-022 stays in the range. It prints `skip Q-022: docs/human-author/answers-b.txt:1 reads keep but docs/human-author/answers-b.txt:2 reads drop`. This is why the remedy's second half (take the ID out of the range) is needed.

t21 pins the line in a file sorting after the range's file, and the out-of-range case.

**Evidence:** `FC/logs/p1.txt` (run 2026-12-15T18:49Z, exit 0); `test/scripts/dev-cycle.bats:1201-1219`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Row 20 names "the range line" when a range is refused after its entries were closed

The doc says at `:70` that an entry closed from a range line that is refused later "meets row 20's skip, which names the range line and the reason". At `:297` it says "A note put under a range after its entries were closed makes each of them print a skip naming the range line (they list as `UNREADABLE` on the board)".

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:70` (also `:297`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 20's cause with one refused range line and with two in the cited file, and board-collect's handling of a skip. It does not establish what the board shows for an archived entry (`questions.sh open` does not list one).

With one range line in the cited file, the cause names it (t21: `$F:3, a range line, is followed by a line of text ...`). But `cw` is reassigned for every refused range line spanning the ID in the cited file, so the last one in the file wins:

```bash
# scripts/lib/dev-cycle-read.sh:1578-1581 (excerpt ends :1581; enclosing check_answer() continues to :1604 — read)
      elif [[ -n "$why" ]]; then
        res=unrecognized; rw=" (a range line that $why)"
        [[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"  # row 20's cause
      fi
```

`FC/p2.sh` (P2b) shows the effect. The entry is closed citing `answers-x.txt:3`, a range that is now `noted` because `thanks` was written under it. A second refused range, `Q-6..6: [4]`, sits at :6. The probe prints `... reads that option for Q-6 now (docs/human-author/answers-x.txt:6, a range line, answers with something other than one plain option ...)`. That is the wrong line and the wrong reason, and the note the owner just wrote goes unnamed.

The board half holds for live entries. `board-collect.sh:219` turns any result that is neither `open` nor an answer into `UNREADABLE $id (check_answer: $r)`, and the comment at `:201-202` says ANSWERED live entries stay listed until archived.

Precise version: "names a refused range line for the entry in the cited file (the last one, when there are several)".

**Evidence:** `FC/logs/p2.txt` (run 2026-12-15T18:50Z, exit 0); `scripts/lib/dev-cycle-read.sh:1578-1581,1599-1600`; `scripts/lib/board-collect.sh:201-219`

**Legibility-target:** for-author

---

## Claim 15: "An exception is seen only after the range's option or on the next line that is not blank, and a correction only as the entry's own `Q-NNN:` line or a line that looks like a range. A note anywhere else, or a correction under another bullet (`* Q-466: [2]`), is not seen"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an open dated entry and a file inside its window. It does not establish behaviour for a correction in a file the window passes over; such a file is not read at all, as for any line.

- P1e writes `Q-022: [2]` above `Q-020..022: [1]` and prints `skip Q-022: ...answers-b.txt:1 reads drop but ...answers-b.txt:3 reads keep`. The entry's own line is seen wherever it sits.
- t22's `'Q-9.: [2]'`, a looks-like correction, names the line.
- P6a shows `* Q-466: [2]` is not seen.

**Evidence:** `FC/logs/p1.txt`, `FC/logs/p6.txt`; `test/scripts/dev-cycle.bats:1302-1308`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "The 2026-12-14 line (`docs/human-author/answers-12-14-26.txt:9`) will read as `keep` for whichever of Q-463 to Q-469 are still open: all seven were on the default branch at that file's commit (7b2d481c)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:300`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch's reader run over main at 3f64b5a6 (when all seven were open) and at afaef4f2. It does not establish the image rollout.

At 7b2d481c, `git show 7b2d481c:docs/working/questions.md | grep -c "^### Q-46N "` is 1 for each of 463 to 469. 7b2d481c is the only first-parent commit on afaef4f2 that touches the file.

In `FC/clone` with `refs/heads/main` at 3f64b5a6, I ran `bash $WT/scripts/dev-cycle.sh --check-answer Q-463 ... Q-470` (2026-12-15T18:50:46Z, exit 0). It printed `keep Q-463 from docs/human-author/answers-12-14-26.txt:9` through `keep Q-469 from docs/human-author/answers-12-14-26.txt:9`, then `keep Q-470`.

At afaef4f2 all seven are already closed (`Q-46N: [1]` recorded) and print `keep Q-46N`, with no conflict.

**Evidence:** `FC/logs/p5-main-3f64b5a6.txt`, `FC/logs/p5-real-main.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: The `--check-answer` header's range sentence

The header says: "A range line there, `Q-A..B: [N]` (or `Q-A..Q-B: [N]`), is that line for each entry numbered A to B, read only within limits (one plain option and no text after or under it, B not below A, at most 20 entries, and only for an entry on main when the file last changed); a range line outside them, and a line that only looks like a range, is a skip naming it for an open entry (check_answer's rows 23 to 25 say when)."

**Location:** `scripts/dev-cycle.sh:89-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed limit, and that a refusal is a skip naming the line, as qualified by the pointer to rows 23 to 25 (the window and dated-entry conditions). It does not by itself establish those conditions; claims 24 and 25 cover them.

Each limit maps to a RESULT and a skip: `order`, `wide`, `noted` or `unrecognized` (`scripts/lib/dev-cycle-read.sh:1273-1275`, `:1568-1576`), and `entry_at` (`:1577`). t22 executes rows 23 and 25, and t21 row 24. P4h checks the width: `Q-1..20: [1]` reads, while `Q-1..21: [1]` prints `spans more than 20 entries`.

**Evidence:** `scripts/dev-cycle.sh:89-95`; `FC/logs/p4.txt`; `FC/logs/bats-dev-cycle.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: ANSWERS_FILE_AWK's comment on the range row

The comment says:
- The shape is two dots, digits only, the colon right after B, and at most 6 digits per number as written.
- The row is "LO..HI", without leading zeros, the lower number first.
- RESULT is checked as order, then wide, then the option; `plain()` decides the option; anything else is unrecognized.
- "a range's next line is never a HINT".
- The result becomes `noted` when the next non-blank line is none of the three kinds of line (a fence line counts as text).

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the range branch, `plain()`, `note()`, the fence rule, the reset of `rp` in the `Q-NNN:` and looks-like branches, and CRLF line endings. It does not establish behaviour once FENCE_AWK has refused the file; the file is then not read at all.

```awk
# scripts/lib/dev-cycle-read.sh:1259-1262
function plain(r) { r = tolower(r); gsub(/^[ \t]+|[ \t]+$/, "", r); return r ~ /^(\[[123]\]|[123]|keep|drop|done)$/ }
function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }
{ sub(/\r$/, "") }
fence($0) { pend = 0; note(); next }
```

```awk
# scripts/lib/dev-cycle-read.sh:1269-1276 (excerpt ends :1276; enclosing main action continues to :1281 — read)
  if (match(t, /^Q-[0123456789]+\.\.(Q-)?[0123456789]+:/)) {
    r = substr(t, RLENGTH + 1); a = substr(t, 3, RLENGTH - 3); b = a; sub(/\.\..*/, "", a); sub(/^.*\.\.(Q-)?/, "", b)
    if (length(a) <= 6 && length(b) <= 6) {
      a += 0; b += 0; pend = 0; hint[nrows + 1] = ""
      if (b < a) rows[++nrows] = b ".." a "\t" NR "\torder"
      else rows[++nrows] = a ".." b "\t" NR "\t" (b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")
      rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0; next
    }
```

The `Q-NNN:` branch (`:1267`) and the looks-like branch (`:1278`) both set `rp = 0`, and any other non-blank line calls `note()` (`:1279`). The CR is stripped before `fence()` runs, so a CRLF file is read.

Executed in `FC/p4.sh`:
- P4a: a CRLF range, a blank line and an answer line read keep, keep and drop.
- P4b: a CRLF note under the range gives `noted`.
- P4d: a fence line under the range gives `noted`.
- P4e: a looks-like line under the range does not note it.
- P4f: a bare `Q-5:` followed by a range prints `unrecognized Q-5 from ...:1` and `keep Q-1 from ...:2`, so no HINT is taken from the range.
- P4h: confirms the 20/21-entry boundary.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1258-1286`; `FC/logs/p4.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: ANSWERS_FILE_AWK's comment on a looks-like line

The comment says:
- The row is "~<TAB>LINE<TAB>near<TAB>".
- The shape is `Q-` and digits, then dots, hyphens, one en dash or one em dash, then a digit, "Q-" or "Q" and a digit, or a colon.
- It applies "when it is not a range line (a third dot, a dash, blanks, no colon right after B, "Q9" for "Q-9", a number over 6 digits)".
- "Neither line is a bare "Q-NNN:" line's HINT".

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `:1278`, the eleven shapes t22 loops over, and P4g. It does not establish detection of shapes the comment does not list; lists and bullets are stated limits elsewhere.

The branch is `if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-?)?[0123456789]|:)/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; rp = 0; next }` (`scripts/lib/dev-cycle-read.sh:1278`). It runs only after the `Q-NNN:` branch and the in-limit range branch have returned, so it sees only lines that are not ranges. `pend = 0` means no HINT is taken from it.

t22's loop covers eleven shapes and passes: three dots, a hyphen, `..:`, an en dash, an em dash, `..9 [1]`, a second range, a 7-digit B, a 7-digit A, `- Q-7 .. 9`, and `Q-7..Q9`. P4g (`Q-1..1000000: [1]`) prints row 25's skip.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`; `test/scripts/dev-cycle.bats:1268-1274`; `FC/logs/p4.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: answers_index's comments on ANS_ROWS and the log token

The comments say:
- ANS_ROWS is "ID<TAB>PATH<TAB>LINE<TAB>RESULT<TAB>DATE<TAB>CHANGED<TAB>COMMIT<TAB>HINT".
- A range row's ID is its span, and a looks-like row's ID is "~".
- COMMIT is the full id of the newest add or change, or "-" if there is none.
- HINT is the only field that can be empty.
- The log token is "\001DATE SHA".
- `changed` is "the newest commit of any status but a delete".

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305,1321-1324`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row assembly, the log format and its parse, and the first-parent merge case. It does not establish when the "-" fallback would apply. That needs a file with an add but no non-delete change, which cannot happen because an add is itself a non-delete status.

- The log call uses `--format='%x01%cs %H'` with `--diff-filter="$flt"` over `A d` (`:1325-1327`).
- The token is parsed by `d="${t#$'\001'}"; k="${d#* }"; d="${d%% *}"` (`:1330`).
- `[[ -n "${changed[$c]+set}" ]] || { changed["$c"]="$d"; csha["$c"]="$k"; }` (`:1334`) keeps the first sighting. The log is newest first, so that is the newest change.
- The row is assembled at `:1348`.

P3 adds a file on a side branch and merges it with `--no-ff` after Q-030 was filed on main. It reads `keep Q-030 from docs/human-author/answers-m.txt:1`, so K is the merge commit.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1313-1352`; `FC/logs/p3.txt` (run 2026-12-15T18:50Z, exit 0)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: check_answer's terms paragraph on file lines

The paragraph says:
- A single file line matches "its own string: Q-7 is not Q-007".
- "A range line ... is a file line for every ID whose number, leading zeros dropped, is in its span (ans_names), R its RESULT and K the commit that last changed its file".
- Against an answered entry, a refused range has "R unrecognized and no HINT ... and row 17 prints " (a range line that WHY)"".
- "A near line ... is a file line for no ID".

**Location:** `scripts/lib/dev-cycle-read.sh:1367-1379`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching, the conversion for answered entries, row 17's suffix, and the near row's exclusion from both row loops, row 12's included. The row 20 sentence in this paragraph is claim 14's subject. As worded here ("when REC cites that line's file") it is accurate to the code; the residue is which line it names.

- `ans_names` compares by string first, then by span (`:1487-1491`).
- The answered branch sets `res=unrecognized; rw=" (a range line that $why)"` (`:1579`), and row 17 prints `$fr$fw ... $res$rw` (`:1587`).
- A `~` row hits `continue` before `ans_names` in the main loop (`:1554-1558`), and `ans_names "~" "$a"` returns 1 in row 12's loop (`:1539`).

Executed in t21 (`drop Q-007 from $F:6`; `skip Q-7: no such entry`) and in t22 (`skip Q-8: $F:9 reads unrecognized (a range line that ...) but $G:5 reads keep`; `open Q-51` with a near line present).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492,1537-1592`; `FC/logs/bats-dev-cycle.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: The placement sentence: "rows 16-18 are checked line by line, each line against all three in order; rows 23 and 24 are checked with them, for each line after row 16 and before row 17; row 25 after the last line, then rows 19 and 20"

**Location:** `scripts/lib/dev-cycle-read.sh:1380-1384`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the checks inside check_answer's row loop and after it. It does not establish anything about rows 1 to 15, which are unchanged.

Paraphrased — no quote available because the order spans 40 lines already quoted piecemeal in claims 14 and 21. In the loop:
1. Row 16 (`:1564`).
2. The range block with rows 23 and 24 (`:1566-1581`).
3. Row 20's match bookkeeping (`:1584-1585`).
4. Row 17 (`:1586-1587`).
5. Row 18 (`:1589-1591`).

After the loop: row 25 (`:1593-1595`), row 19 (`:1597`), row 20 (`:1599-1601`), then rows 21 and 22 (`:1603`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1604`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: Table rows 12, 16, 17, 19 and 20: their test columns gain t21/t22 for a range line, and row 20's text is "(CAUSE) (CAUSE: deleted, changed, or the file gone; with a refused range line for ID in that file, P:L, a range line, WHY)"

**Location:** `scripts/lib/dev-cycle-read.sh:1396,1400,1401,1403,1404`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named test asserts that row's text for a range line, and that row 20's text matches its echo. It does not cover which refused range line row 20 names when there are several (claim 14), or row 20 naming a range for an entry closed from a deleted single line (claim 37).

| Row | Asserted by |
|---|---|
| 12 | t22: `skip Q-51: its entry ... has no Opened: date (YYYY-MM-DD), so $G:6 is not read as its answer` |
| 16 | t21: `skip Q-021: $G:2 is in a file added before ...` |
| 17 | t21: `skip Q-008: $F:6 reads drop but $F:7 reads keep`; t22: Q-8's text |
| 19 | t21: `skip Q-010: its entry in $Q reads keep but $F:6 reads drop` |
| 20 | t21: Q-463 (the note) and Q-464 (prose) |

Row 20's tests match `echo "skip $a: ... reads that option for $a now (${cw:-deleted, changed, or the file gone})"` (`:1600`). All of these pass in the HEAD run.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1396-1404,1600`; `test/scripts/dev-cycle.bats:1173-1309`; `FC/logs/bats-dev-cycle.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Rows 23 and 24: conditions, printed text, and test columns (t21 t22 for row 23, t21 for row 24)

**Location:** `scripts/lib/dev-cycle-read.sh:1407-1408`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each WHY text against the `case` and echo lines, row 24's commit abbreviation and remedy, the "not passed over" qualifier, and the tests. It does not establish row 24 for an entry whose heading at K differs from today's (C14, acknowledged).

- The four WHY strings in the table match `:1570-1573` verbatim.
- Row 23's echo is `"skip $a: $p:$l, a range line, $why, so it is not read for $a"` (`:1576`).
- Row 24's echo (`:1577`) matches the table text, with `${k:0:7}` giving K's first 7 characters.
- A range row in a passed-over file hits the `continue` at `:1563` first.

t22 pins all four WHYs. t21 pins row 24, computing K as `git rev-parse --short=7 HEAD~1`. The remedy is executed in claim 13.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1566-1581`; `FC/logs/bats-dev-cycle.txt`; `FC/logs/p1.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: Row 25: "H open, O set, no file line read but range lines (or none), and a near line P:L, the first in a file not passed over (its D or C on or after O)", its text, and test t22

**Location:** `scripts/lib/dev-cycle-read.sh:1409`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window condition, the choice of the first near line, the `own` flag (set only by a non-range line not passed over) and the text. It does not establish that only entries the line "could have meant" are named. It names every dated open entry in the window with no own line, related or not, which design choice 1 accepts.

- The near line is chosen by `[[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"` (`:1556`).
- `else own=1; fi` (`:1582`) is reached only past the passed-over `continue` and row 16's return.
- The row fires on `[[ "$hit" == open && -z "$own" && -n "$near" ]]` (`:1593`).
- An Opened: date is implied, because an undated open entry returns earlier, at `:1537-1543`.

Executed:
- P6b: a near line in a file added before O and changed on O gives the skip.
- P6c: Q-9's own line sits only in a passed-over file, with a near line in a window file. It gives the skip ("no line of Q-9's own ... is read").
- t22: a near line in a file added before O and unchanged since gives `open Q-9`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1554-1595`; `FC/logs/p6.txt`; `FC/logs/bats-dev-cycle.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "Why": "A range line answers an open entry only whole and plain (row 23) ...; Row 24: Opened: and %cs cannot tell ..., so a range answers only an entry that was on the default branch when its file was last changed. A single line has no such rule"

**Location:** `scripts/lib/dev-cycle-read.sh:1452-1459`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule statements. The parenthetical mechanism that follows them is claim 27b.

Row 23's refusal and row 24's `entry_at "$k" "$a"` apply only inside `if [[ "$id" == *..* ]]` (`:1566-1582`), so a single line has no presence rule. Executed by t21 (Q-022) and t22.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1566-1582`; `FC/logs/bats-dev-cycle.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27a: "... but one in another file does not lift row 24 ...: the remedy is in the range's file" (the conclusion)

**Location:** `scripts/lib/dev-cycle-read.sh:1459-1460`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a same-option line of the entry's own in another answers file, sorting before the range's file (P1b) and after it (t21). It does not establish the other-option case in another file; that also meets row 24, since row 24 returns before any comparison.

P1b and t21 both print row 24's skip. P1c, with the line in the range's own file, reads keep.

**Evidence:** `FC/logs/p1.txt`; `test/scripts/dev-cycle.bats:1207-1210`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27b: "(the range's row is met first)" (the mechanism)

The t21 comment says the same: "A line of Q-022's own in another answers file does not lift it: the range's row is met first."

**Location:** `scripts/lib/dev-cycle-read.sh:1460`; `test/scripts/dev-cycle.bats:1207`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order in which ANS_ROWS presents the two rows, and why row 24 still fires. It does not establish any change in the reading: the skip prints in both orders.

ANS_ROWS is in tree order of the paths (the terms paragraph, `:1367-1368`). A line in a file whose path sorts before the range's file is therefore met first, not the range's row.

P1b put `Q-022: [1]` in `docs/human-author/answers-a.txt` and the range in `answers-b.txt`; `git ls-tree` lists `answers-a.txt` first. It still printed `skip Q-022: docs/human-author/answers-b.txt:1, a range line, reaches Q-022, but its entry was not in a questions file when that answers file was last changed (commit 58c217b), ...`.

The real reason is that row 24 returns whenever the range row is met, whatever was read before it:

```bash
# scripts/lib/dev-cycle-read.sh:1575-1577 (excerpt ends :1577; enclosing check_answer() continues to :1604 — read)
      if [[ "$hit" == open ]]; then
        [[ -z "$why" ]] || { echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return; }
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, ... (add $a: [N] to that answers file ...)"; return; }
```

The quoted echo is shortened in the middle; the full text is at `:1577`.

The stated mechanism is true only of t21's fixture, where `answers-b.txt` sorts before `answers-c.txt`. Read literally, it suggests a line in a file that sorts earlier would lift the skip, which is false.

Precise version: "(row 24 returns when the range's row is met, whatever line of the entry's own was read before it)". This is wording in a comment and a test comment, not a behaviour defect, since the conclusion (claim 27a) holds in both orders.

**Evidence:** `FC/logs/p1.txt` (P1b, run 2026-12-15T18:49Z, exit 0); `scripts/lib/dev-cycle-read.sh:1367-1368,1575-1577`; `test/scripts/dev-cycle.bats:1207`

**Legibility-target:** for-author

---

## Claim 28: The "Why" known limits: "any later change of that file, to another line too, lets the range reach an entry filed before that change, and a file that reaches the default branch in a merge has the merge as K; a wrong number in a well-formed range ... answers every open entry it then spans, up to the 20"

**Location:** `scripts/lib/dev-cycle-read.sh:1460-1465`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers K moving on any change (P1c and t21's touch), the merge case (P3) and the span. It does not establish how often merges carry answers files (C4 records 1 of 166).

- P1c and t21's `a note` touch each move K and let the range reach Q-022.
- In P3 the merge commit is K.
- The span check is purely numeric (`ans_names`, `:1491`), and `wide` is the only bound (`:1274`).

**Evidence:** `FC/logs/p1.txt`, `FC/logs/p3.txt`; `scripts/lib/dev-cycle-read.sh:1274,1491`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "Why": "An exception or a correction is seen only there, after the range's option and on the next line that is not blank: a note anywhere else ... and a correction in another shape (`* Q-466: [2]`, `Q-466 : [2]`, `Q-0466: [2]`) are not seen under a range, as they are not under a single line's answer."

**Location:** `scripts/lib/dev-cycle-read.sh:1467-1472`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where an exception and a correction are seen, for an open dated entry and a file inside its window. It does not establish behaviour for answered entries.

For an exception (free text) the claim holds. Only `[1] except ...` on the line itself, or text on the next non-blank line, refuses the range (P4b, t22).

For a correction it is too narrow:
- The entry's own `Q-NNN:` line is seen anywhere in the window through row 17. P1e (`Q-022: [2]` above the range) prints `skip Q-022: ...:1 reads drop but ...:3 reads keep`, and a line in another window file is seen the same way.
- A looks-like correction is seen anywhere in a window file through row 25 (P6c).

The sentence's own list of what is not seen is right: notes elsewhere, and the three other shapes (P6a, claim 5). The research doc at line 298 states the precise version: "a correction only as the entry's own `Q-NNN:` line or a line that looks like a range". A reader misled here would only put a correction under the range, which also works, so nothing is wrongly read.

**Evidence:** `FC/logs/p1.txt`, `FC/logs/p4.txt`, `FC/logs/p6.txt`; `scripts/lib/dev-cycle-read.sh:1582,1586-1587,1593`

**Legibility-target:** for-author

---

## Claim 30: "Why": "A list ("Q-1, Q-2:") or a worded range ("Q-1 to 3:", "all but Q-2:") is not seen and reads as nothing, as before."

**Location:** `scripts/lib/dev-cycle-read.sh:1472-1474`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shapes named, on lines that are not directly under a bare `Q-NNN:` (where any text is a HINT, as before). It does not establish other list shapes.

None of the three shapes matches `^Q-[0-9]+:`, the range shape or the looks-like regex (`:1265,1269,1278`):
- `Q-1,` has a comma after the digits.
- `Q-1 to` has a letter there.
- `all but` does not start with `Q-`.

P4c (`Q-1, Q-5..7: [1]`) prints `open` for Q-1, Q-5 and Q-6.

**Evidence:** `FC/logs/p4.txt`; `scripts/lib/dev-cycle-read.sh:1265-1280`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: ans_names: "ID's digits lose their leading zeros (Q-007 is 7) and are compared only when 6 or fewer are left, so no value wraps or reads as octal; a longer one is in no span"

**Location:** `scripts/lib/dev-cycle-read.sh:1481-1485`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the zero-stripping loop, the short-circuit of the length guard and the `10#` base. It does not establish anything about the awk side, whose 6-digit cap as written is claim 18.

```bash
# scripts/lib/dev-cycle-read.sh:1486-1492
ans_names() {
  [[ "$1" != "$2" ]] || return 0
  [[ "$1" == *..* ]] || return 1
  local n="${2#Q-}"
  while [[ "$n" == 0?* ]]; do n="${n#0}"; done
  (( ${#n} <= 6 && 10#$n >= ${1%%..*} && 10#$n <= ${1##*..} ))
}
```

Bash's `&&` inside `(( ))` short-circuits: `bash -c 'x=0; (( 0 && (x=5) )); echo "short-circuit x=$x"'` printed `short-circuit x=0`. So `10#$n` is never evaluated for a longer ID. `"0"` stays `"0"`, because the `0?*` pattern needs a following character. Claim 33 covers the long-ID test.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`; the short-circuit command, run 2026-12-15T18:58Z, exit 0. Its output is quoted in full above; no file was kept for a one-line command.

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: entry_at: "ID's entry is in a questions file of COMMIT, by ANSWER_AWK's heading rule. A file missing there, one that cannot be read or one ANSWER_AWK refuses (a fence, a duplicate heading) holds no entry."

**Location:** `scripts/lib/dev-cycle-read.sh:1493-1495`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing blob, a failed read, ANSWER_AWK's refusal lines (`odd`, `unbalanced`, `quoted`, `dup`), and a duplicate heading at K end to end. It does not establish that the heading found is the same question (C14, acknowledged).

```bash
# scripts/lib/dev-cycle-read.sh:1496-1503
entry_at() {
  local - f r; set -o pipefail
  for f in docs/working/questions.md docs/working/questions-archive.md; do
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
    case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac
  done
  return 1
}
```

On a refusal, ANSWER_AWK's END block prints `odd N WHY`, `unbalanced N`, `quoted N` or `dup`. Otherwise it prints the result word, then the heading and Opened lines (`:1221-1226`). So only a found entry matches the `case`.

P9 sets questions.md at K to hold Q-2's heading twice, then removes the duplicate on main without touching the answers file. `--check-answer Q-2` prints row 24's skip naming K, while Q-1 reads keep.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1221-1226,1496-1503`; `FC/logs/p9.txt` (run 2026-12-15T18:58Z, exit 0)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: The long-ID test wraps to 1 and depends on the length cap

Three texts make this claim:
- t22's comment: "an ID too long for any span is in none, one that wraps to 1 in shell arithmetic too ($F:1 spans Q-1)".
- 5af9ef61's body: "the assertion fails without ans_names' length cap (claim 27; checked by removing the cap)".
- Pre-mortem row 1: "(the test fails without the cap)".

**Location:** `test/scripts/dev-cycle.bats:1291-1301` (also the 5af9ef61 body and research doc `:237`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wrap value and the test's dependence on the cap. It does not establish the result on a bash whose arithmetic is wider than 64 bits.

`echo $((10#18446744073709551617))` printed `1`: 2^64 + 1 wraps to 1.

In `FC/head-nocap` (1aa2088d with the line edited to `(( 10#$n >= ${1%%..*} && 10#$n <= ${1##*..} ))`), I ran `timeout 600 bats --filter 'refuses a range line it cannot take' test/scripts/dev-cycle.bats` at 2026-12-15T18:53Z. It exited 1 with `not ok 1 ...`, failing at `open Q-18446744073709551617`. The output held `skip Q-18446744073709551617: docs/human-author/answers-10-12-26.txt:1, a range line, answers with something other than one plain option ...`.

**Evidence:** `FC/logs/nocap.txt`, `FC/logs/nocap.ts`, `FC/logs/p4.txt` (the wrap lines)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 34: SKILL step 7's range paragraph

The paragraph says:
- A range prints "the same `OPTION Q-NNN from PATH:LINE` for each (close and land each as above, citing the range's PATH:LINE)".
- It is read only with one plain option, no text after or under it, at most 20 entries, B not below A, and for an entry on main at the file's last change.
- "otherwise each open entry it spans, when the file is read for that entry (the window above), prints a `skip` naming the line and the reason, never `unrecognized`, so a range re-dispatches nothing".
- A looks-like line is "a `skip` naming it for each open entry opened on or before the file's last change for which no `Q-NNN:` line of its own is read, one a range answers included".

**Location:** `skills/dev-cycle/SKILL.md:1026-1034`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output form; the `--file-answered` close citing a range (file_cleared and fileclosed); each limit; "never unrecognized" for open entries; and the looks-like window. The skill's "O ≤ C" is equivalent to the code's "D or C on or after O", since C is never older than D. It does not establish behaviour for an undated open entry, which prints row 12's skip for a range (naming the line, though its reason is the missing date) and `open` for a looks-like line. The paragraph's "each open entry opened on or before ..." implies a dated entry, so this residue is consistent with it.

For an open entry, `fr` is set from a range row only when `why` is empty, that is for keep, drop or done (`:1576-1577`). So an open entry never prints `unrecognized ... from` a range. The output form is `echo "$fr $a from $src"` (`:1603`).

`file_cleared` rebuilds `ID: [N] (from SRC)` from that output. The orchestrator range case passes, including its refusal of a close that cites a refused range. P6b exercises the looks-like window.

**Evidence:** `skills/dev-cycle/SKILL.md:1026-1034`; `scripts/lib/dev-cycle-read.sh:1554-1603`; `scripts/build-loop.sh:3052-3063`; `FC/logs/bats-orch-cycle-diff.txt`; `FC/logs/p6.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: Criterion 6 of the brief: what the reader prints for a single line does not change ("Every existing case passes unchanged")

**Location:** `scripts/lib/dev-cycle-read.sh:1537-1603` (the changed lines a single-line row passes through)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers files holding no line of the new kinds (no range line and nothing the looks-like regex matches). For those, the pre-existing `--check-answer` cases and the `--cycle-diff` cases pass unedited, and every changed line a single-line row passes through is inert. It does not establish unchanged output for a file that newly holds such a line. Two cases change:
- A prose line that happens to match the looks-like shape. In P7, `Q-12 - 3 of these look wrong` beside `Q-13: [1]` gives an open dated entry with no own line row 25's skip, where it printed `open` before. This is design choice 1's accepted false positive.
- A refused range in the file a single-line close cites changes row 20's cause (claim 37).

The test files only gain lines: `git diff main...HEAD --numstat -- test` gives `9 0` and `139 0`. The 139 include the one-line legend check inside the existing contract-table case.

HEAD runs: dev-cycle.bats `1..116`, 0 `not ok`; the build-loop-orchestrator `--cycle-diff` cases `1..17`, 0 `not ok`.

Paraphrased — no quote available because the reasoning spans ten changed lines already quoted in claims 14, 21 and 25. For a single-line row:
- `ans_names` returns 0 on exact string equality first (`:1487`).
- `rw` stays empty, so `fw` is empty and row 17's text is as before (`:1587`).
- `cw` is set only in the range block, so row 20 prints the old cause (`:1600`).
- `own=1` feeds only row 25.
- The `~` branch skips only `~` rows.
- In ANSWERS_FILE_AWK, the new `rp` and `note()` lines touch range rows only.
- A looks-like line now ends a bare line's `pend`, where before it was read as the HINT. Such a line starts with `Q-`, so `option()` gave it `unrecognized`, which refuses nothing, the same effect as the empty HINT now.

**Evidence:** `FC/logs/bats-dev-cycle.txt`, `FC/logs/bats-orch-cycle-diff.txt`, `FC/logs/p7.txt`; `scripts/lib/dev-cycle-read.sh:1168-1173,1265-1280,1537-1603`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: 5af9ef61: "Tests: 607 ok, 0 not ok (scripts/run-tests.sh over sixteen files: the eleven of pass 1 plus build-loop-health-prep, convention-migrations, live-verify-trailer-scan, questions-counts and code-fact-check-format)." and "Size: 337 code lines against main."

**Location:** commit 5af9ef61 body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the tally and plan line over a 16-file set reconstructed at 5af9ef61, and the size figure. It does not establish that this is exactly the author's eleven-file set, which the body does not list. The set I used is the eight files the brief's criterion-1 `rg` finds, plus approval-reask-scan, build-loop-read and build-loop-free; that is the only combination of the candidate suites whose counts sum to 521, pass 1's figure. The run used plain `bats`, not `scripts/run-tests.sh`.

In `FC/c5af`, a scratch worktree at 5af9ef61, I ran `timeout 1500 xargs -a ../logs/sixteen-5af.files -d '\n' bats` (started 2026-12-15T18:53Z). It exited 0. The plan line is `1..607`, with 607 `ok` and 0 `not ok`.

| Group | Files (test count) | Sum |
|---|---|---|
| The criterion-1 eight | `test/questions-doc.bats` (60), `board.bats` (74), `build-loop-check.bats` (100), `build-loop-merge.bats` (24), `build-loop-orchestrator.bats` (69), `dev-cycle-landings.bats` (13), `dev-cycle.bats` (116), `fixture-git-env.bats` (2) | 458 |
| Three more, making the eleven | `approval-reask-scan.bats` (23), `build-loop-read.bats` (21), `build-loop-free.bats` (19) | 63 (eleven: 521) |
| The five named | 9 + 15 + 21 + 16 + 25 | 86 |

Size: `git diff --shortstat 105ee6ed 5af9ef61 -- . ':!docs'` (105ee6ed is the merge-base with main) gives `5 files changed, 309 insertions(+), 28 deletions(-)`, which is 337 lines. In passing, 553328f2's "256" (240 + 16) and 7339d4d4's "308" (282 + 26) also match.

**Evidence:** `FC/logs/sixteen-5af.files`, `FC/logs/sixteen-5af.txt`, `FC/logs/sixteen-5af.ts`, `FC/logs/suites-5af.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: 5af9ef61: "It now prints the range line and its reason there. A single line's row 20 text is unchanged."

Rubric A11's author note says the same: "a single line's text is unchanged".

**Location:** commit 5af9ef61 body; `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:41`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 20's cause for an entry closed from a single line, with and without a refused range line for the ID in the cited file. It does not establish how often an owner's file mixes the two.

`cw` keys on the cited file, not the cited line (`:1580`: `[[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw=...`).

P2a closes an entry citing the single line `answers-x.txt:1`, then deletes that line; the file also holds the refused range `Q-4..5: hold these` at :3. It prints `... reads that option for Q-5 now (docs/human-author/answers-x.txt:3, a range line, answers with something other than one plain option ...)`. The real cause is the deletion. The control, without the range, prints `(deleted, changed, or the file gone)`.

So a single line's row 20 text is unchanged except when the cited file also holds a refused range line spanning the ID; then the cause names that range. The same mechanism names the last of several refused ranges (claim 14). It fails closed either way.

**Evidence:** `FC/logs/p2.txt` (run 2026-12-15T18:50Z, exit 0); `scripts/lib/dev-cycle-read.sh:1578-1581,1599-1600`

**Legibility-target:** for-author

---

## Claim 38: 5af9ef61: "The two changed cases fail against the lib as reviewed", and its other bullets

The other bullets checked: the three row 24 assertions; `Q9` for `Q-9` now being a looks-like line; "Other bullets ("* ", "1. ") are not read for single lines either"; answers_index's "DATE SHA"; and the corrections to b472f351, 553328f2 and 7339d4d4.

**Location:** commit 5af9ef61 body
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers t21 and t22 at 5af9ef61 run against c2a2d07c's lib, and each bullet against 5af9ef61's diff. It does not establish the note "the lite fix-drift check was not run", which is an absence the repo cannot show.

In `FC/c5af-oldlib` (5af9ef61 with `scripts/lib/dev-cycle-read.sh` taken from `git show c2a2d07c:...`), I ran `timeout 600 bats --filter 'range line' test/scripts/dev-cycle.bats` at 2026-12-15T18:52Z. It exited 1:
- `ok 1`: the pre-existing decision-040 case.
- `not ok 2`: t21, failing at the new row 24 text.
- `not ok 3`: t22.

The bullets:
- The 5af9ef61 diff adds `(Q-?)?` to the regex and `'Q-7..Q9: [1]'` to t22.
- A `* Q-7: [1]` line does not match `^Q-[0-9]+:` after the `- ` strip (`:1264-1265`).
- "DATE SHA" is at `:1321`.
- The phrases quoted from b472f351 and 553328f2 appear in their bodies (commits.txt lines 9-10 and 35-36).

**Evidence:** `FC/logs/oldlib.txt`, `FC/logs/oldlib.ts`; `git show 5af9ef61`; `shared/commits.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 39: The bodies of c0a21abd and f9dab9e9

c0a21abd says: the stamp moves to c2a2d07c; the count line reads "1, 3"; rows R1, A10 to A18 and C13 to C16 are new; A10 and A17 are acknowledged; C1, C8 and A6 are updated. f9dab9e9 says: R1's status cell holds the fixing commit alone, and the description moves to the Finding cell.

**Location:** commit c0a21abd body; commit f9dab9e9 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated change against the two diffs. It does not establish how the branch check reads "half", which f9dab9e9 mentions but its diff does not show.

c0a21abd's diff:
- changes `Commit: 553328f2` to `Commit: c2a2d07c`;
- changes `Fact-check runs: 1` to `1, 3`;
- adds R1, A10 to A18 and C13 to C16;
- rewrites C1, C8 and A6.

f9dab9e9's word diff moves "The fix: ... (research doc, design choice 5)." into the Finding cell and leaves the Status cell as `✅ Fixed (5af9ef61)`.

**Evidence:** `git show c0a21abd`, `git show f9dab9e9 --word-diff=plain`; `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:1-2,19`

**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 27b** (`scripts/lib/dev-cycle-read.sh:1460`, `test/scripts/dev-cycle.bats:1207`): "(the range's row is met first)" is not why a line in another file leaves row 24 standing. When that line's file sorts before the range's file, the line is met first and the skip still prints (P1b). Say instead that row 24 returns when the range row is met, whatever was read before it.

### Mostly Accurate
- **Claim 4** (research doc `:154`; also the 5af9ef61 body, rubric A10 and research `:306`): "one line in 1,414" counts only unfenced lines in its numerator; counting fenced pastes, four lines name another ID. 1,414 is awk's record count; `wc -l` gives 1,398.
- **Claim 8** (research doc `:242`): a list "reads as nothing (row 13)". For a dated entry it is row 22; row 13 is the undated case.
- **Claim 9** (research doc `:248`): pre-mortem row 12 says "Row 20, unchanged". Row 20's condition is unchanged, but its printed cause changed in 5af9ef61.
- **Claim 14** (research doc `:70`, `:297`): row 20 names "the range line". It actually names the last refused range line for the ID in the cited file; with two refused ranges, that is not the one the note refused (P2b).
- **Claim 29** (`scripts/lib/dev-cycle-read.sh:1467-1472`): "a correction is seen only there" (under the range) is too narrow. The entry's own `Q-NNN:` line is seen anywhere in the window (row 17), and a looks-like line anywhere in a window file (row 25). Research `:298` has the precise version.
- **Claim 37** (5af9ef61 body; rubric A11 note): "A single line's row 20 text is unchanged" fails when the cited file also holds a refused range spanning the ID. The cause then names that range even if the cited single line was deleted (P2a).

---

## Goal-Alignment Note

**Success criterion (restated verbatim):** "a code-fact-check report saved at the path your per-agent part names, in the code-fact-check skill's format, every claim carrying a verdict, a Verification mode, a Scope line and a Legibility-target, ending with a Goal-Alignment Note."

**Answered:** Yes, with one adjustment. The per-agent part forbids writing the report into the repository, so it is returned as this message, starting `Commit: 1aa2088d`, for the orchestrator to save as `docs/reviews/code-fact-check-report-2026-12-15-feat-answers-file-range-line-r3.md`.

All 15 numbered items of the fact-check brief are covered:

| Brief item | Claims |
|---|---|
| 1 | 21 to 25 |
| 2 | 13, 27a, 27b |
| 3 | 14, 37 |
| 4 | 19, 25, 34 |
| 5 | 18 |
| 6 | 31, 33 |
| 7 | 32 |
| 8 | 20 |
| 9 | 17 |
| 10 | 34, 11 |
| 11 | 26 to 30 |
| 12 | 35 |
| 13 | 2 to 12, 15, 16 |
| 14 | 33, 36 to 39 |
| 15 | 1 |

No finding changes what the reader reads as an answer. The one Incorrect and the six Mostly accurate are about wording in comments, a test comment, the research doc and a commit body. The one behaviour residue is row 20's printed cause naming the wrong line in two corner cases (claims 14 and 37); it fails closed.

**Out of scope:** code quality, and design choices 1 to 5 themselves. I read the recorded reasoning of the acknowledged rubric rows A3, A10, A17, C3, C9 to C12, C14 and C16 and found nothing wrong. The hostile-author family is out of scope under S1.

**Escalate:** to the orchestrator, claims 14 and 37 together. Row 20's cause (`cw`) is keyed on the cited file, not the cited line. With a refused range in the cited file, it names that range even when the cited single line was deleted (P2a). With two refused ranges, it names the last one (P2b). The skip still stands, so nothing is wrongly read. But the text is owner-facing, and the board, the rubric check and the re-ask scan all carry it. This is the same class as A11, which pass 2 fixed for the single-range case. Whether it needs a fix round or a recorded limit is the orchestrator's call. Claim 27b is author-facing wording only.

**Questions I would have asked:** Which eleven suites made up pass 1's "eleven files"? The commit bodies do not list them. Claim 36 reconstructs a 16-file set whose `bats --count` sum is exactly 607 and which is the only subset of the candidate suites giving 521, but the author's set may differ.

**Decisions I made:**
1. I split the "Why" sentence on row 24 into a Verified conclusion (27a) and an Incorrect mechanism (27b), following the skill's compound-claim rule, though the practical effect is nil.
2. I graded claim 29 Mostly accurate rather than Incorrect, because misreading it only steers a correction under the range, which also works.
3. All executed probes ran the branch's `dev-cycle.sh` against throwaway repos and scratch clones only. The captured outputs are under `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r3/logs/`, not under `docs/reviews/execution-logs/`, since nothing may be written to the repository.