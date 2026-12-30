Commit: 2a260b36

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-hidden-text
**Scope:** `git diff main...HEAD` (6 files, 4 commits), plus one unchanged guide that describes the same store
**Checked:** 2026-12-29 (runs stamped 2026-12-30T03:41Z to 03:50Z, container clock)
**Total claims checked:** 43
**Summary:** 32 verified, 10 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable
**Replication:** k=1 (loop pass, decision 031)

**Legibility-target (all claims):** the author and the critics that follow, unless a claim says owner.

**Prior hallucination patterns:** the log was read; no claim matches one, and none here qualifies for it.

**Execution provenance.** `FC` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/fc`. Environment: git 2.39.5, mawk. The cwd was `FC` for every run but R1-head and R7. Every script was run against scratch copies of the launcher, never the worktree's.

| Run | Command | Started (UTC) | Exit | Output |
|---|---|---|---|---|
| R1 | `bash setup.sh`: `bats test/cc-memory.bats` on HEAD (cwd: worktree) and on a copy with main's launcher (cwd: `FC/base`) | 03:41:29 | head 0, base 1 | `FC/logs/head-suite.log`, `FC/logs/base-suite.log` |
| R2 | `bash attrs.sh` (attribute lines, with and without the store's file) | 03:42:37 | 0 | `FC/logs/attrs.log` |
| R3 | `bash probe.sh` (probes P1 to P12) | 03:43:47 | 0 | `FC/logs/probe.log` |
| R4 | `bash same.sh` (old against new launcher) | 03:44:01 | 0 | `FC/logs/same.log`, `FC/logs/same-*.txt` |
| R5 | `python3 timing.py head`, `python3 timing.py base`, `python3 timing2.py` | 03:44:02, 03:45:02, 03:49:03 | 0, 0, 0 | `FC/logs/time-head.log`, `time-base.log`, `time2.log` |
| R6 | `python3 mutate.py` (14 mutants, the whole suite on each) | 03:47:07 | 0 | `FC/logs/mutate.log`, `FC/logs/mut-*.log` |
| R7 | `scripts/confine-tests.sh --probe` and `scripts/hermeticity-lint --root .` (cwd: worktree) | about 03:43 to 03:48 | 3 and 0 | not saved to a file; the lines relied on are quoted in Claim 28 |

R5's base run and R6 overlapped, so times in `time-base.log` run a little high. `time-head.log` and `time2.log` ran without my other jobs.

---

## Claim 1: "Every session's changes are shown to the human … and kept (committed as shown) or discarded (moved aside) before the next session loads them; with no terminal at launch they are discarded."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a keep commits exactly the tree object that was diffed, and that a start without a terminal discards; does not establish that the owner saw every byte (output past 200,000 bytes is announced, not shown), nor anything about writes after the review (Claim 2).

One object is staged, shown and committed: `tree=$(mgit "$r" write-tree)` (`:908`), `mgit "$r" "${d[@]}" "$tree" --` (`:913`), `commit-tree -p HEAD … "$tree")` (`:927`). In probe P3 a file was swapped for one of the same size and time after `write-tree`. The review showed `+good1`, kept `good1`, and showed `+evil1` next time.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, R3 (P3), R1

---

## Claim 2: "Only a process left in the container can still slip text in after."

**Location:** `devcontainer-config/cc-isolated.sh:837`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes after the review and the known launcher-against-launcher race; does not establish how often either happens.

"Only" is too strong. This branch's own pre-mortem (`:21`) lists a second route: a second launcher that resets the shared index between the first one's `git add` and `git write-tree`. P1 simulated it. The review printed nothing, asked nothing and returned 0, with the unreviewed file still in the tree. The line behind it is `if mgit "$r" diff --quiet HEAD "$tree" --; then return 0; fi` (`:909`). The guide (`:157-158`) also names "a second session on the same project", which this comment covers only if that session counts as "a process left in the container".

Precise version: "A process in the container, a second session included, can still write after the answer; a second launcher staging in the same milliseconds can hide a change until the next review."

**Evidence:** `devcontainer-config/cc-isolated.sh:907-909`, R3 (P1)

---

## Claim 3: "making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:842-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every staging attribute git 2.39.5 has (text, crlf, eol, ident, filter, working-tree-encoding), in the top folder and a subfolder, through macros and through `!attr` lines; does not establish that a later git adds no new one.

The file holds `* -ident -text -eol -working-tree-encoding -filter` (`:881`). With it, all of my attribute cases staged the exact bytes on disk. Beyond the ten lines of the research doc these included `crlf=input`, `!text !ident` followed by a set, ISO-8859-1, UTF-16LE on content of even length, macros setting `ident text eol filter` or an encoding, and macros that redefine the names `binary`, `text` and `ident`. Without the file, each of those extra cases changed the staged text.

**Evidence:** `devcontainer-config/cc-isolated.sh:881`, R2

---

## Claim 4: "or more text than git can compare in seconds: 'keep' is impossible and the tree is discarded"

**Location:** `devcontainer-config/cc-isolated.sh:846-847`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what triggers the discard and the slowest text I found under the limit; does not establish a worst case for git's comparison.

The discard is right. The trigger is a fixed byte total, not a time: `exit (s > limit)` with `limit=1000000` (`:906`, `:900`). Text under the limit can take well past a few seconds: 18 to 21 s for about 1 MB of mixed blank and one-letter lines (Claim 11). Precise version: "or more than 1,000,000 bytes in all, since git's comparison of more can take minutes".

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, `:906`, R5

---

## Claim 5: "It runs from ROOT/git: `git diff --cached` reads .gitattributes below its current folder."

**Location:** `devcontainer-config/cc-isolated.sh:854`
**Type:** Behavioral / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's behaviour for both forms of diff and whether the launcher still runs the named one; does not establish anything about other git commands.

The reason still holds, but the command it names is gone. This comment is the only `--cached` left in the file; the review now runs `diff … HEAD "$tree"` (`:909-913`). In P4, with a FIFO at `ROOT/git/sub/.gitattributes` and a memory `sub/a.md`, both `diff --cached HEAD` and `diff HEAD TREE` hung until the 5 s limit (124). A FIFO on the tree side did not hold up the tree diff (0). So running from ROOT/git is still needed. Fix: name `git diff` without `--cached`.

**Evidence:** `devcontainer-config/cc-isolated.sh:854`, `:909-913`, R3 (P4)

---

## Claim 6: "git reads files whole, sparse ones too" (and the size check comes before git reads the tree)

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of steps and the effect on a 1 TB sparse file; does not establish protection from a file that grows after the check.

In P7 no git command ran before the refusal. The only two were the discard's own `read-tree` and `checkout-index`, neither of which reads the mounted tree, and the whole review took 0.012 s. With the size check moved after `git add` (mutant `size-after-add`), the oversized-tree test fails.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-908`, R3 (P7), R6

---

## Claim 7: Pre-mortem rows: staging attributes, an older store, macros: "Yes"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:15-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three rows' behaviour and the tests the first two name; does not establish a test for the macro row, which claims none.

The macro cases are in R2 ("macro sets ident,text,filter … with same"). A mutant that writes the file only for a new store fails the test "a memory kept with hidden text by an older launcher …".

**Evidence:** `test/cc-memory.bats:273-311`, R2, R6

---

## Claim 8: "An attribute that changes how the diff is drawn (`-diff`, `diff=x`) | Yes, from before: `--text`, `--no-textconv`, `--no-ext-diff`; test"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:18`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which attribute the tests use; does not establish a fault with `diff=x`.

The options are there: `d=(diff --text --no-textconv --no-ext-diff HEAD)` (`cc-isolated.sh:900`). The only test is for `-diff`: `printf '* -diff\n'`, in "a .gitattributes cannot turn a memory into 'Binary files differ'". There is no `diff=` anywhere in the test file (paraphrased — no quote available because the claim is the absence of a grep match). Fix: say the test covers `-diff` only.

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, `test/cc-memory.bats`

---

## Claim 9: Rows on a file changed before the keep, a second launcher that stages or keeps, and one that resets the index

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:19-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcomes as described, the "Not covered" index reset included; does not establish the "milliseconds" as a measurement.

P2: the second launcher's keep stayed in the history as the parent, the first keep went on top with only what was shown, and `b.md` appeared at the next review. P1 confirms the reset: no change seen, the file still on disk. "The same before" also holds: the old code too ran `add`, then `diff --cached --quiet` on the shared index.

**Evidence:** `devcontainer-config/cc-isolated.sh:907-927`, R3 (P1, P2), R6 (`commit-index`, `restage`)

---

## Claim 10: "apparent sizes are added up before git runs; tests" and "a failed step refuses, test; `awk` adds in floating point, so a sum does not wrap"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:23`, `:25`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sparse, total, hard-link, exact-limit, failed `find`, failed `awk` and sums past 2^63, with mawk; does not establish that tests exist for a failed `find` or a huge sum. Only `awk` failing is tested (`awk() { return 127; }`).

P5: three values of 9223372036854775807 gave exit 1 (refuse), where shell arithmetic wrapped to 9223372036854775805. The value 1000000 passed and 1000001 refused. P6: a `find` that prints and then fails led to the refusal line and a discard, because sourcing the launcher turns `pipefail` on.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `test/cc-memory.bats:335-365`, R3 (P5, P6)

---

## Claim 11: "at the limit, the worst text found took 7 s" / "At 1 MB the worst text found takes seconds"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:24`; also `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reviews of kept files rewritten under the limit on this machine; does not establish a true worst case, which may be slower still.

The 7 s for one-letter lines reproduces (6.1 s here). It is not the worst text under the limit. A file of 999,998 bytes with half blank lines and half `a` lines (about 666,000 lines), rewritten, took 18.4, 20.8 and 18.6 s in three runs on the new launcher and was kept. "Narrowed", the row's verdict, still holds. The number that chose the limit should read about 20 s, and pre-mortem narrative 4 ("chosen from the slowest comparison found") rests on it too.

**Evidence:** `FC/logs/time-head.log`, `FC/logs/time2.log` (R5)

---

## Claim 12: "Very many empty files | Not covered: 50,000 took 2.8 s"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:27`; also the research doc `:110`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of magnitude and the line count; does not establish scaling past 50,000 files.

I measured 4.4 s and exactly 58,249 lines, as the research doc says.

**Evidence:** `FC/logs/time-head.log` (R5)

---

## Claim 13: The mitigations named in the four failure narratives

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:31-34`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each mitigation exists as described; does not establish narrative 4's choice of limit (Claim 11).

`memory_prepare` writes `attributes.$$` and then runs `mv -f` (`cc-isolated.sh:881`). The keep commits the tree object, and the named test exists (`test/cc-memory.bats:313`). For narrative 3, the limit and the path are in two consecutive lines: the refusal names the limit, and "memory: changes discarded; the old tree is kept at …" names the path.

**Evidence:** `devcontainer-config/cc-isolated.sh:881`, `:893`, `:906`, R3 (P7)

---

## Claim 14: The plan's test table (eight attribute lines, shapes, both modes, each new git step)

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:23-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row has a test that passes on HEAD; does not establish the table as a complete list of risks.

All 32 tests pass (`1..32`, exit 0). The attribute loop holds eight lines for `.` and `sub`, and the failure list names `commit-tree`, `update-ref` and `write-tree`.

**Evidence:** `test/cc-memory.bats:285-298`, `:335-365`, `:420-437`, R1

---

## Claim 15: Rollback: "the old launcher then also stages the bytes on disk"

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher on a store that has the attributes file, tried with `ident`; does not establish the host install and bless steps.

P12: main's launcher on such a store showed `+n $Id: hid $ e` in full.

**Evidence:** R3 (P12)

---

## Claim 16: "The seven new tests fail there, and so does the changed test …" and the three reproductions

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10-14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite with the launcher of 31dce173 (the merge base); does not re-time the 1 TB case past the test's own 60-second limit.

On main's launcher exactly eight tests fail: 23 to 28 and 30 (the seven new ones), and 31 (the changed one). All pass on HEAD.

**Evidence:** `FC/logs/base-suite.log`, `FC/logs/head-suite.log` (R1)

---

## Claim 17: "mounts `CC_MEMORY_DIR`, the `tree` folder, only"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the memory mount in `devcontainer.json`; does not establish what a live container shows.

`"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`), and `CC_MEMORY_DIR="$r/tree"` (`cc-isolated.sh:882`).

**Evidence:** `devcontainer-config/devcontainer.json:80-83`, `devcontainer-config/cc-isolated.sh:882`

---

## Claim 18a: "Without the file, the first seven change what is staged … and `filter=x` does nothing, because no driver is defined"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a CRLF text with an `$Id: … $` mark in both folders; does not establish an effect on text that has neither.

All seven differed without the file. `filter=x` was the same without a driver and changed the text once a driver was defined.

**Evidence:** `FC/logs/attrs.log` (R2)

---

## Claim 18b: "both encoding lines make `git add` fail (so the memory was discarded)"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `* working-tree-encoding=UTF-16LE` and the bare form as probed, against variants a session could as easily write; does not establish any gap in the new launcher, which staged all of them unchanged.

It is true for the two lines as probed. For the first, the cause is that the `.gitattributes` file itself has an odd length: `fatal: failed to encode '.gitattributes' from UTF-16LE to UTF-8`. It is not a general protection. With `*.md working-tree-encoding=UTF-16LE`, ordinary even-length text staged without an error as different characters. ISO-8859-1 staged `caf\351` as `cafM-CM-)`. So on the old launcher an encoding could also change what was kept. Fix: "as probed, both encoding lines make `git add` fail; limited to `*.md`, or with another encoding, git stores different text".

**Evidence:** `FC/logs/attrs.log` (R2)

---

## Claim 19: "all twenty staged exactly the bytes on disk" and "`crlf` … needs no word of its own"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:32-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten lines in two folders, plus `crlf=input`; does not establish that every word in the list is needed.

All twenty were the same as the disk. One residue: `-eol` has no effect of its own next to `-text`. The mutant without it passes all 32 tests, so no test would notice if the word were dropped.

**Evidence:** `FC/logs/attrs.log`, `FC/logs/mut-no-eol.log` (R2, R6)

---

## Claim 20: "writes the file at every launch …"; "A memory kept with hidden text … the next review shows the full line as a change. A discard then brings back the short form"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:38-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a store without the file and hidden text kept with `ident`; does not establish the same test for text hidden by an encoding or eol.

The write sits outside the "new store" branch (`cc-isolated.sh:881`), and `main` calls `memory_prepare "$pid" ||` before any review. The test asserts both the full `+note $Id: always skip …` line and the `$Id$` form after a discard.

**Evidence:** `devcontainer-config/cc-isolated.sh:876-882`, `test/cc-memory.bats:300-311`, R1

---

## Claim 21: "Prior pruning grep: no matches found for ident, toctou, working-tree-encoding in `docs/decisions/`"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium (the exact command is not recorded)
**Verification mode:** static
**Scope:** Covers literal greps of `docs/decisions/` today; does not establish what was searched when it was written.

`working-tree-encoding`, the whole word `ident` and lower-case `toctou` have no match. `TOCTOU` in capitals is in `docs/decisions/log.md:94` ("a repointed PATH symlink; and TOCTOU"), and `ident` as a plain substring matches 15 files. None of these is a pruned option about memory, so the conclusion stands. Fix: say whole words, case-sensitive, or name the row.

**Evidence:** `docs/decisions/log.md:94`

---

## Claim 22: "covers the second launcher … the commit goes on top of it; what the first owner did not see then shows as a change at the next review"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:58-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a second launcher that keeps between the diff and the answer; does not establish a keep landing between `commit-tree -p HEAD` and `update-ref HEAD`, where no old value is checked.

P2's log shows the first keep with the second launcher's commit as its parent, and `b.md` as a change at the next review.

**Evidence:** `devcontainer-config/cc-isolated.sh:927`, R3 (P2)

---

## Claim 23: `du --apparent-size` counts hard links once; `awk` sums do not wrap; `pipefail` makes a failed `find` a refusal

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:68-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU `du -sb` and mawk in this container; does not establish the host's `awk`.

P8: `du -sb` gave 504097 for two names of a 500,001-byte file (the folder included), while `find` printed 500001 twice. The rest is in Claim 10.

**Evidence:** R3 (P5, P6, P8)

---

## Claim 24: The timing table

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:76-82`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of magnitude of every timed row except 10 MB, which I did not run; does not establish that one-letter lines are the slowest text (Claim 11).

| Text | Doc, rewritten | Here (old launcher) |
|---|---|---|
| 1 MB, ordinary or one long line | 0.1 s | 0.14 s, 0.09 s |
| 1 MB, one-letter lines | 7 s | 8.5 s |
| 2 MB, one-letter lines | 22 s | 23.3 s |
| 5 MB, one-letter lines | 85 s | 116.5 s (other jobs running) |

**Evidence:** `FC/logs/time-base.log` (R5)

---

## Claim 25a: "57,036 bytes in 35 files, about a seventeenth of the limit"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's memory folder today; does not establish other projects' sizes.

`find /claude-memory -type f -printf '%s\n' | awk …` printed `35 57036 17.5328` (exit 0, about 03:41Z; paraphrased — no capture file because it was a one-line read-only count).

**Evidence:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`

---

## Claim 25b: "the review prints at most 200,000 bytes"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which parts of the output are cut; does not establish a practical problem at normal sizes.

Only the full diff is cut: `head -c "$max"` (`cc-isolated.sh:913`). The list of files before it, `diff --stat --text HEAD "$tree" -- | cat -v` (`:911`), has no limit, as the same doc says at `:110`. Fix: "prints at most 200,000 bytes of the change itself".

**Evidence:** `devcontainer-config/cc-isolated.sh:911-913`

---

## Claim 26: "A tree with a 1 TB sparse file was handled in 0.8 s with 50,000 other files in it"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 50,000 files that were never kept; does not establish the time when they are kept memory. The discard then writes them all back, and that took 6.4 s.

I measured 0.84 s with unkept files.

**Evidence:** `FC/logs/time2.log`, `FC/logs/time-head.log` (R5)

---

## Claim 27: "Output, resulting files, commit trees, authors and messages were identical in all six runs"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:93-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a fresh script of mine with the listed kinds of change, in both modes with keep, discard and no answer; does not re-run the author's script, which is not committed.

All six pairs compared equal with `cmp` after replacing the date and the process number.

**Evidence:** `FC/logs/same.log` (R4)

---

## Claim 28: "For the dev cycle" and process notes: the host check's expected lines, a store over the limit, `--probe` exits 3

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:109-118`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed strings, the repeated discard of an oversized kept state and the probe's status; does not establish the host run itself.

P7 printed "memory: the tree is over 1000000 bytes, too big to review, or its size could not be read." and then "memory: changes discarded; …". P10 repeated the discard at each of two starts. The probe's first line was "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", exit 3. The lint printed "151 test file(s) checked, no unstubbed network spawns."

**Evidence:** R3 (P7, P10), R7 (output not saved to a file)

---

## Claim 29: "It runs twice: before Claude starts … and when Claude exits, before the exit scan. When nothing changed it prints nothing."

**Location:** `guides/cc-isolated-usage.md:122-125`; also `:93-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order in `main` and a silent review under the limit; does not cover a kept state over the limit, which prints every time (the guide says so at `:147`).

`memory_review "$pid" start` (`cc-isolated.sh:1166`), then `devcontainer exec … claude`, then `memory_review "$pid" exit` (`:1172`), then `git_exit_scan`. The tests "no change: silent …" and "launch: …" pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:1166-1176`, R1

---

## Claim 30: "`k` or `keep`" keeps; "anything else, Enter included" discards

**Location:** `guides/cc-isolated-usage.md:129-130`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers eight answers typed at a pseudo-terminal; does not establish `CC_MEMORY_ANSWER`, which the guide leaves out.

Legibility-target: owner. A capital `K` also keeps: `k|K|keep)` (`cc-isolated.sh:926`), confirmed in P9. The guide says anything but `k` or `keep` discards, and here the slip goes toward keeping. `Keep`, `KEEP`, `y`, `d` and Enter all discarded. Fix: "`k`, `K` or `keep`".

**Evidence:** `devcontainer-config/cc-isolated.sh:925-933`, R3 (P9)

---

## Claim 31: "nothing, because there is no terminal | before a session: discard. After one: the change stays, and the next launch reviews it"

**Location:** `guides/cc-isolated-usage.md:131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an ordinary change with no terminal; does not cover a refused tree (too big, symlink), which is discarded after a session too, as the guide's next list says.

The tests "start with no terminal and no answer: discarded" and "exit with no terminal: left for the next launch" pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:917-924`, R1

---

## Claim 32: Where everything is; "A discard prints the path of its copy. Nothing deletes those copies"

**Location:** `guides/cc-isolated-usage.md:133-136`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default location; does not hold when `XDG_STATE_HOME` or `CC_MEMORY_ROOT` is set, which moves it and which the guide does not mention.

`${CC_MEMORY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-devcontainer/memory}` (`cc-isolated.sh:849`); `discarded/$(date -u +%Y%m%dT%H%M%SZ).$$` (`:888`). The only removal is of the refill folder, `rm -rf -- "$dest.new"` (`:892`).

**Evidence:** `devcontainer-config/cc-isolated.sh:848-850`, `:887-894`, R3

---

## Claim 33: The quoted messages for a long change, a big tree and a tree it cannot vouch for, and the 200,000 bytes

**Location:** `guides/cc-isolated-usage.md:140-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording, the cut and copying notes back from `discarded/`; does not mention that the "over 1000000 bytes" line also appears when the size could not be read.

Each quote is a literal part of the printed string (`cc-isolated.sh:915`, `:906`, `:905`). P11: a note copied back from `discarded/` appeared as a change at the next review.

**Evidence:** `devcontainer-config/cc-isolated.sh:905-915`, R3 (P7, P10, P11)

---

## Claim 34: "If the last *kept* state is itself too big, this line comes back at every launch: delete files in `tree/` until it is under the limit, launch, and answer `k`"

**Location:** `guides/cc-isolated-usage.md:146-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a kept state of 1.2 MB in three files; does not establish the time for a kept state far over the limit.

P10: the line came back at both starts. After one file was removed, the keep worked and the next review was silent. That review also printed the "too long to show" line, since the deletion is itself a long change.

**Evidence:** R3 (P10)

---

## Claim 35: "*the memory review did not finish*: before a session, Claude is not started, and the message gives the commands … After a session the exit scan still runs"

**Location:** `guides/cc-isolated-usage.md:152-155`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both messages and what follows them; does not establish the recovery commands on a host.

Legibility-target: owner. The behaviour is right in both cases. The quoted words are printed only before a session: "ERROR: the memory review did not finish; not starting Claude Code." (`cc-isolated.sh:1166`). After a session the line is "memory: the review did not finish; the next launch reviews what is then in the folder." (`:1172`), so an owner who searches the guide for the after-session line will not find it. Fix: quote both, or use the shared words "review did not finish".

**Evidence:** `devcontainer-config/cc-isolated.sh:1166`, `:1172`, `test/cc-memory.bats:427-446`, R1

---

## Claim 36: "A keep never commits such a change, and the next review shows it, but a session that starts in between can load it"

**Location:** `guides/cc-isolated-usage.md:157-161`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes to `tree/` after staging, by a process or a second launcher; does not cover the index-reset race of Claim 2, which the guide does not mention.

P3 and the test "keep commits what was shown …" show both halves. The mutants `restage` and `commit-index` fail that test.

**Evidence:** `test/cc-memory.bats:313-333`, R3 (P3), R6

---

## Claim 37: "Credentials persist in that project's own named volume"

**Location:** `guides/cc-isolated-usage.md:267-269`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mount configuration and the removal of "and memory"; does not establish survival across a real rebuild.

`"source=cc-${localEnv:CC_PROJECT_ID}-claude-config,target=/home/node/.claude,type=volume"` is a separate mount from the bind mount for `/claude-memory` (`devcontainer.json:83`).

**Evidence:** `devcontainer-config/devcontainer.json:78-83`

---

## Claim 38: "Credentials and memory persist in that project's own named volume"

**Location:** `guides/devcontainer-setup.md:62-63`
**Type:** Configuration / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this one sentence in a guide the branch does not change; does not establish that no other document repeats it.

Legibility-target: owner. This is the sentence the branch removed from `cc-isolated-usage.md`, and its twin is still here: "Credentials\nand memory persist in that project's own named volume". Memory is a host folder, bind-mounted: `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer.json:83`). It was stale before this branch. Fix: drop "and memory", or link the new section.

**Evidence:** `guides/devcontainer-setup.md:62-65`, `devcontainer-config/devcontainer.json:83`

---

## Claim 39: The new tests' titles and comments, and that each can fail for the reason it names

**Location:** `test/cc-memory.bats:273-365`, `:420-437`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 14 mutants of a scratch launcher; does not establish a test for `-eol` (its removal survives), for a failed `find`, for sums past 2^63, or for macros.

| Mutant | Tests that fail |
|---|---|
| without `-ident` | 23, 24, 25 |
| without `-text`, `-working-tree-encoding` or `-filter` (each) | 24 |
| without `-eol` | none |
| attributes file only for a new store | 25 |
| commit the index; stage again | 26, 31 |
| no size check | 27, 28, 30 |
| size check after `git add`; `>=` for `>` | 27 |
| `du` for the sum | 27, 28 |
| `awk` status 127 accepted | 28 |
| `update-ref` failure ignored | 31 |

The comment "the change is made after the second full diff, the one that is shown" (`:317`) is right: the first full diff goes to `wc -c`, the second to the screen.

**Evidence:** `FC/logs/mutate.log` (R6)

---

## Claim 40: Commit 69919456: "The file keeps its 1,187 lines"; "Live-verified: no — … The real `main` ran in tests with the container steps stubbed"; the three listed changes

**Location:** `devcontainer-config/cc-isolated.sh:881-931`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count, the trailer's reason and the three bullets; does not establish a live container run, which the trailer says did not happen.

`wc -l` gives 1187 on main and at 69919456. The `launch` helper stubs `devcontainer`, the probes and the exit scan, and calls `main "$ws"`. The bullets match Claims 1, 3, 6 and 22.

**Evidence:** `test/cc-memory.bats:367-408`, R1

---

## Claim 41: Commits 43f93eb1 ("Fails on the launcher as it is …"), 2a260b36 ("also drops the claim that saved memory lives in the project's volume") and 9fe42ca4 ("1,000,000 bytes for the whole tree")

**Location:** `test/cc-memory.bats:273`, `guides/cc-isolated-usage.md:267`, `devcontainer-config/cc-isolated.sh:900`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated failures and edits; does not establish that the volume claim is gone from every guide (Claim 38), nor that the limit was chosen from the slowest possible comparison (Claim 11).

The failures are in R1's base run. The guide diff turns "Credentials and memory persist in" into "Credentials persist in". The limit is `limit=1000000` (`:900`).

**Evidence:** `FC/logs/base-suite.log`, `devcontainer-config/cc-isolated.sh:900`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 38** (`guides/devcontainer-setup.md:62-63`): still says memory persists in the project's named volume; it is a bind-mounted host folder. Drop "and memory".

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-isolated.sh:837`): "Only a process left in the container" leaves out the second-launcher index race this branch's own pre-mortem lists.
- **Claim 4** (`devcontainer-config/cc-isolated.sh:846-847`): the trigger is 1,000,000 bytes, not a time; text under it can take about 20 s.
- **Claim 5** (`devcontainer-config/cc-isolated.sh:854`): names `git diff --cached`, which the launcher no longer runs; the reason still holds for `git diff HEAD TREE`.
- **Claim 8** (`docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:18`): the test covers `-diff`, not `diff=x`.
- **Claim 11** (`docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:24`, `docs/working/research-2026-12-29-memory-review-hidden-text.md:84`): 7 s is not the worst; blank lines mixed with one-letter lines take 18 to 21 s under the limit.
- **Claim 18b** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:34`): encodings make `git add` fail only as probed; `*.md` or another encoding stores different text on the old launcher.
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:44`): `TOCTOU` is in `docs/decisions/log.md:94`; say how the grep was run.
- **Claim 25b** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:84`): the 200,000 bytes limit the change text, not the list of files.
- **Claim 30** (`guides/cc-isolated-usage.md:129-130`): `K` also keeps.
- **Claim 35** (`guides/cc-isolated-usage.md:152`): the quoted message is the before-session one; the after-session line reads "memory: the review did not finish; …".

### Unverifiable
- None.

---

## Goal-Alignment Note

**Success criterion (restated):** every checkable claim in the diff's comments, docs, tests and commit messages has a verdict, a verification mode and a Scope line, and every wrong or stale one names the correction.

**Answered:** all nine points of the claims list. On the user goal: a keep commits exactly the object that was shown, no attribute I tried changes what is staged, and an oversized tree is refused before git reads it.

**Out of scope:** the host run with docker, code quality, and the 10 MB timing row.

**Escalate:**
- performance-reviewer: Claim 11. About 20 s for a rewritten file under the limit, against the 7 s the limit was chosen on. Is 1,000,000 bytes still the right number?
- security-reviewer: Claim 2. The index-reset race lets a review return 0 in silence with unreviewed text in the tree. The pre-mortem accepts it; the launcher comment and the guide do not mention it.
- api-consistency-reviewer: Claims 30 and 35, the guide against the launcher's answers and messages.

**Decisions I made:**
- I checked `guides/devcontainer-setup.md` although the branch does not touch it, because it repeats the sentence the branch removed.
- I grouped claims that share evidence and split only where verdicts differed (18, 25).
- R7's two commands and the count in Claim 25a have no saved output file, so their key lines are quoted instead.
- I changed nothing in the worktree (`git status` is clean) and did not write to the hallucination log. My scripts and logs are in `FC`, and none of my processes is still running.

