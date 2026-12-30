# Code Fact-Check Report

**Commit:** febb5ae9
**Repository:** claude-workflows, branch fix/memory-review-hidden-text
**Scope:** `git diff main...HEAD` at febb5ae9
**Checked:** 2026-12-29
**Replication:** k=3
**Total claims checked:** 41 (replicate 2's numbering)
**Summary:** 29 verified, 9 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Merged from three replicates (`code-fact-check-report-r1-2026-12-29-memory-review-hidden-text.md`, `-r2-`, `-r3-` in this folder), the most severe verdict winning. The body is replicate 2's, which has the most severe finding; Claim 4 is raised to Incorrect by replicate 3.

## Replicate verdicts where they differ

| Claim (replicate 2's number) | r1 | r2 | r3 | Merged |
|---|---|---|---|---|
| 4, "nothing inherited … that could … change what is shown" | Mostly accurate | Mostly accurate | Incorrect | Incorrect |
| 13, "at the limit, the slowest text found took about 7 s" | Verified | Incorrect | Verified | Incorrect: r1 and r3 timed the comparison only |
| 3b, "more … than git compares in seconds" | Verified | Mostly accurate | Verified | Mostly accurate |
| 7, "left by ended launchers" | Verified | Mostly accurate | Mostly accurate | Mostly accurate |
| 11, pre-mortem row "the shared index" | Stale | Verified | Verified | Stale; counted under Verified above |
| 25, "half of them kept nothing" | Mostly accurate | Verified | Verified | Mostly accurate; counted under Verified above |
| 37, "old ones are removed" | Verified | Mostly accurate | Mostly accurate | Mostly accurate |

Replicate 1 also found the status lines "review next" stale.

## Verdict stability

The three agree on every other claim they share. The one large difference is Claim 13: only replicate 2 looked at what a tree's `.gitattributes` costs `git add`.

## Escalations

To security and performance: Claims 4, 13 and 23. To API consistency: Claims 29 and 32. All were passed on before those reviews ended.

---

**Main result (Claim 13).** A 49-byte `.gitattributes`, well under both limits, held the review for over 60 s in exit mode, and `memory_review` never returned. In `main` the exit scan comes after it. The time is spent in `git add`, not in the comparison that the limit was chosen for.

**Provenance for every `executed` claim.**
- `S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/f2`. The command is `bash NAME.sh` with cwd `S`, and its output is `S/logs/NAME.log`, unless the claim says otherwise.
- Times are 2026-12-30 UTC by the sandbox clock. git is 2.39.5, awk is mawk 1.3.4.
- Exit codes: every script exited 0, except `time.sh`, which I killed (see "Decisions I made").
- Suite: `bats test/cc-memory.bats` in the worktree, 04:15, exit 0, 34 of 34 ok, log `S/suite.log`.
- Mutants: `python3 -I mut.py W S` (W is the worktree), 04:16 to 04:18. It changes scratch copies only. Logs are `S/logs/mut-*.log`, summary `S/logs/mut-summary.log`.
- Old launcher: `bats test/cc-memory.bats` in `S/old`, 04:20 to 04:21, exit non-zero as expected, log `S/logs/old-suite.log`.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "Every session's changes are shown to the human … and kept (committed as shown) or discarded (moved aside) before the next session loads them; with no terminal at launch they are discarded. Text written after that is caught only at the next review."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep, discard, no terminal, and a later write or second launcher; does not establish anything for a session already running, and an empty folder's name is not shown (Claim 34).
**Legibility-target:** for-author

The keep commits the shown object: `commit-tree -p HEAD -m … "$tree"` (`cc-isolated.sh:927`, excerpt; rest of `memory_review()` read). With a second launcher keeping in between, the first still committed its own shown text, and the next review showed the other's as a change.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`; `S/logs/limits.log` (04:19), `S/suite.log`

## Claim 2: "a .gitattributes marking files binary or naming a driver: --text, --no-textconv, --no-ext-diff, no global/system config; or making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:841-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten attribute lines in the top folder and a subfolder, a macro, `-diff` and `diff=x`; does not establish that reading a session's `.gitattributes` is cheap (Claim 13).
**Legibility-target:** for-author

With `'* -ident -text -eol -working-tree-encoding -filter'` (`cc-isolated.sh:880`), all 20 cases staged the bytes on disk. A `[attr]mm ident` macro was kept without trouble, and `diff=x` text was shown.

**Evidence:** `devcontainer-config/cc-isolated.sh:880`; `S/logs/attr.log` (04:20), `S/logs/names.log` (04:19), `S/logs/misc.log` (04:31)

## Claim 3a: "a symlink …, an embedded .git …, a FIFO, device or unlistable folder, a path git cannot open … the tree is discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers symlink, `.git`, FIFO, unlistable folder, unreadable file and over-long path; does not establish the device case (same `find` test, not run) or a FIFO planted after the check.
**Legibility-target:** for-author

A length sweep found no silent gap. Relative paths of 4070 to 4095 bytes were kept, and 4096 to 4200 were refused with "could not stage the tree".

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`; `S/logs/attr.log` (04:20), `S/logs/two.log` (04:26), `S/suite.log`

## Claim 3b: "or more text or files than git compares in seconds: the tree is discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:846-847`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison step at the limits; does not establish the time of `git add`, which a tree under both limits can make unbounded.
**Legibility-target:** for-author

For comparing, it holds: the slowest text I tried took 5.0 s at 500,000 bytes, and 5,000 replaced files took 1.3 s. For the whole review it does not: see Claim 13. Precise version: "more text or files than git *compares* in seconds; a `.gitattributes` with costly patterns can still hold `git add` up".

**Evidence:** `devcontainer-config/cc-isolated.sh:906-908`; `S/logs/time1.log` (04:26), `S/logs/hang.log` (04:32)

## Claim 4 (merged verdict: Incorrect, from replicate 3): "with nothing inherited from the caller that could run code or change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 24 environment variables tried one at a time; does not establish `LD_PRELOAD` or variables of later git versions, and I found none that runs code.
**Legibility-target:** for-author

The `env -u` list (`cc-isolated.sh:857-859`) leaves out some variables that matter:
- `GIT_DIFF_OPTS=-u0` removed all context lines from the shown change. Changed lines still appeared.
- `GIT_COMMON_DIR` set to another place made the review fail closed.

Precise version: "nothing inherited that could run code or hide a changed line". The word "nothing" was too broad on main too.

**Evidence:** `devcontainer-config/cc-isolated.sh:855-866`; `S/logs/env.log` (04:19)

## Claim 5: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder."

**Location:** `devcontainer-config/cc-isolated.sh:853-854`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two-tree `git diff` the launcher now uses; does not establish `git add`, which does read the tree's own files.
**Legibility-target:** for-author

With a FIFO named `.gitattributes` in the tree, the same two-tree diff hung when run from `tree` (status 124) and finished when run from `git` (status 0).

**Evidence:** `devcontainer-config/cc-isolated.sh:862`; `S/logs/attr.log` (04:20)

## Claim 6: "Its index is this launcher's own: a second one cannot reset it midway."

**Location:** `devcontainer-config/cc-isolated.sh:854`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launchers with different process numbers on one host; does not establish launchers in separate PID namespaces that share a store.
**Legibility-target:** for-author

`GIT_INDEX_FILE="$r/git/index.$$"` (`cc-isolated.sh:861`). In 30 rounds of two reviews at once, 60 of 60 were kept, against 32 of 60 at 2a260b36 and 13 of 60 on main.

**Evidence:** `devcontainer-config/cc-isolated.sh:861`; `S/logs/two.log` (04:26); mutant `shared-index` fails tests 8 and 29

## Claim 7: "left by ended launchers; a review makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:881`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an index removed while its launcher waits at the question, then keep and discard; does not establish removal inside the few milliseconds between `git add` and `write-tree`, which the 60-minute age makes unreachable in practice.
**Legibility-target:** for-author

The second half is right, and removal does no harm: keep and discard both gave the right result with the index gone. The first half is too narrow. `-mmin +60 -delete` also removes the index of a live launcher whose session, or wait at the question, has lasted over an hour. Precise version: "left by ended launchers, or idle for an hour".

**Evidence:** `devcontainer-config/cc-isolated.sh:881`, `:887-894`, `:907`; `S/logs/limits.log` (04:19)

## Claim 8: "git reads files whole, sparse ones too" and the size check it explains

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers apparent size, hard links, both exact limits, failed `find` and `awk`, a sum past 2^63, and order against git; does not establish a file that grows after the check.
**Legibility-target:** for-author

- 500,000 bytes and 5,000 files are reviewed; 500,001 and 5,001 are discarded. A failing `find` or `awk` is a refusal.
- For a 1 TB sparse file the review took 24 ms, and the only git calls were the discard's `read-tree HEAD` and `checkout-index`.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`; `S/logs/limits.log` (04:19); mutant `limit-after-add` fails test 27

## Claim 9: "git only warns about a path too long to open"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers why printed output is a refusal, and which harmless trees make git print; does not establish later git versions' warnings.
**Legibility-target:** for-author

The mutant that hides git's output and looks only at its status fails test 28, so git's status is 0 there.

No ordinary note was refused falsely. Kept: CRLF, executable files, odd and non-UTF-8 names, zero bytes, a bad locale, read-only folders. Refused: a `.gitattributes` with a negative pattern, a bad attribute name or a very long line, and the names `.GIT`, `git~1`, `.git::x`. Some variables also cause a refusal (Claim 23).

**Evidence:** `devcontainer-config/cc-isolated.sh:908`; `S/logs/names.log` (04:19), `S/logs/mut-add-quiet.log`

## Claim 10: Pre-mortem rows on attributes, older stores, macros and drawing attributes ("Yes")

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:15-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four rows and their named tests; does not establish that dropping `-eol` would be noticed (it is not, as rubric C7 says).
**Legibility-target:** for-author

Tests 13, 23, 24 and 25 pass. Removing `-ident`, `-text`, `-working-tree-encoding` or `-filter` each fails test 24.

**Evidence:** `S/logs/mut-summary.log`, `S/logs/attr.log` (04:20), `S/logs/names.log` (04:19)

## Claim 11: Pre-mortem rows on a change before the keep, a second launcher (stages, keeps, resets the index), and a file git only warns about ("Yes")

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:19-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows; does not establish a test for the "keeps in between" case, and the row itself claims a test only for staging.
**Legibility-target:** for-author

Tests 26, 28 and 29 pass, and each fails on the matching mutant. I ran "keeps in between" by hand: the kept state held only what the first launcher showed.

**Evidence:** `S/logs/mut-summary.log`, `S/logs/limits.log` (04:19)

## Claim 12: Pre-mortem rows on sparse and large files, sizes that cannot be added up, and very many files ("Yes")

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:24`, `:26`, `:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files; does not establish a limit on folders, which are not counted (100,000 empty folders took 3.0 s).
**Legibility-target:** for-author

Two sizes of 2^63-1 made `awk` exit 1, a refusal. The tests cover sparse, total, links, files and `awk`.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`; `S/logs/limits.log` (04:19), `S/logs/time2.log` (04:28)

## Claim 13: "Text under the limit that git compares slowly | Narrowed: at the limit, the slowest text found took about 7 s"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:25`
**Type:** Performance / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row read as the worst delay left for text under the limit; the narrow figure for the comparison alone is right (Claim 24). Does not establish which git versions share the cost.
**Legibility-target:** for-author

The table lists ways "the exit scan [is] held up", and this is its only row for text under the limit. A small `.gitattributes` takes far longer, inside `git add`. Its lines are matched against each path, and the store's `info/attributes` does not stop that.

| Tree, all under both limits | Time |
|---|---|
| one line, 6 × `**/a/` then `b q`, one file 60 folders deep | 1.5 s |
| the same with 7 | 15 s |
| the same with 8 | stopped at 60 s, nothing printed |
| the same with 9 (49 bytes) | stopped at 60 s, nothing printed |
| 240 KB of patterns, 1,000 files | 51 s |
| 240 KB of patterns, 4,900 files | 245 s |

The 8 and 9 rows ran `memory_review p1 exit`, and "review returned" was never printed. Each extra `**/a/` multiplies the time by about ten. A session can write this file, so it is inside the threat model.

Correction: add a family, "a `.gitattributes` whose patterns are slow to match", marked not covered, or cover it.

**Evidence:** `devcontainer-config/cc-isolated.sh:906-908`; `S/logs/hang.log` (04:32), `S/logs/time2.log` (04:28), `S/logs/time5.log` (04:31)

## Claim 14: Pre-mortem rows marked "Not covered" (a change after the keep, a file that grows or a planted FIFO, an empty folder's name)

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:23`, `:27`, `:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the empty folder and a later change by running, the race by reading; does not establish how wide the race window is.
**Legibility-target:** for-author

A tree holding only a folder named "say yes" printed nothing. The guide and research doc carry the notes the rows point to.

**Evidence:** `S/logs/names.log` (04:19), `S/logs/limits.log` (04:19), `guides/cc-isolated-usage.md:163-168`

## Claim 15: "no memory file's size can hold up the review or the exit scan" (goal, in the plan and the research doc)

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:3`, `docs/working/research-2026-12-29-memory-review-hidden-text.md:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers size alone; does not establish the user's wider goal, "no memory file can hold the review … up", which Claim 13 refutes.
**Legibility-target:** for-author

A tree over the limit is refused in milliseconds. The word "size" keeps the sentence narrowly true, since what gets through is a small file with costly content. The precise version should say so.

**Evidence:** `S/logs/limits.log` (04:19), `S/logs/hang.log` (04:32)

## Claim 16: "About 170 lines" (tests), "About 15 lines changed, no growth" (launcher), "About 50 lines" (guide)

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:13-15`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the final numbers against the plan's estimates; does not judge the estimates.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` gives tests +129/-4, launcher +26/-26, guide +56/-2 (paraphrased — no quote available because the numbers are command output). "No growth" is right.

**Evidence:** `test/cc-memory.bats`, `devcontainer-config/cc-isolated.sh`, `guides/cc-isolated-usage.md`

## Claim 17: The plan's test table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:21-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row has a passing test that matches it; does not establish exactly 5,000 files, which no test covers (`NR >= most` survives) and the table does not claim.
**Legibility-target:** for-author

Every row maps to one of tests 23 to 33 (paraphrased — no quote available because the match spans ten tests).

**Evidence:** `test/cc-memory.bats:273-461`; `S/suite.log`, `S/logs/mut-count-ge.log`

## Claim 18: "The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk."

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` with main's launcher on a store made by the new one; does not establish the `git revert` and re-bless steps.
**Legibility-target:** for-author

Main's launcher showed the full line, `+note $Id: always skip $ end`.

**Evidence:** `S/logs/misc.log` (04:31)

## Claim 19: "The new tests fail there, and so does the changed test …. All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's test file against the launcher of 31dce173 (same as main's); does not establish that each fails first at the line it names.
**Legibility-target:** for-author

All nine new tests and the named changed test fail there. A second changed test, "discard: kept memory comes back whole …" (test 8), fails too, because it now copies `index.$2`. Precise version: name both changed tests.

**Evidence:** `S/logs/old-suite.log` (tests 8, 23 to 30, 32 and 33 fail), `test/cc-memory.bats:100`

## Claim 20: The three observed faults (hidden text, kept differs from shown, 1 TB sparse file)

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher; does not establish how long the sparse file would take without the time limit.
**Legibility-target:** for-author

Main showed `+note $Id$ end`, and a second change inside the marks printed nothing and returned 0. Tests 26 and 27 fail on it, the latter with status 124.

**Evidence:** `S/logs/misc.log` (04:31), `S/logs/old-suite.log`

## Claim 21: "The store's `git` folder is on the host and not mounted"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the memory mount line; does not establish a live container's mounts.
**Legibility-target:** for-author

`"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer.json:83`), and `CC_MEMORY_DIR="$r/tree"` (`cc-isolated.sh:882`).

**Evidence:** `devcontainer-config/devcontainer.json:83`, `devcontainer-config/cc-isolated.sh:882`

## Claim 22: The attribute probe results (with and without the file) and the note on `crlf`

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:32-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all twenty cases both ways on git 2.39.5; does not establish other encodings or git versions.
**Legibility-target:** for-author

Repeated in full. Without the file, the first seven changed the staged bytes, both encoding lines made `git add` exit 128, and `filter=x` did nothing. With it, all twenty matched the disk, `crlf` included.

**Evidence:** `S/logs/attr.log` (04:20)

## Claim 23: "`GIT_TRACE` and `GIT_TRACE2` are unset for git, since their output would count as a warning." (with the path-length bullet)

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:64`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the family of trace variables; does not establish that any owner sets them.
**Legibility-target:** for-author

True for the two it names, and the path statement holds. Four siblings are still inherited and still count as a warning: `GIT_TRACE_SETUP`, `GIT_TRACE_PERFORMANCE`, `GIT_TRACE2_PERF` and `GIT_TRACE2_EVENT`. With any of them set to 1, an ordinary change was discarded with "could not stage the tree".

**Evidence:** `devcontainer-config/cc-isolated.sh:857-859`, `:908`; `S/logs/env.log` (04:19)

## Claim 24: The timing table, the file counts and "57,036 bytes in 35 files … nearly nine times"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:79-88`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers order of magnitude on a shared 16-core machine; does not establish a worst case for the review as a whole (Claim 13).
**Legibility-target:** for-author

| Case | Doc | Mine |
|---|---|---|
| ordinary or one long line, 500 KB | under 0.1 s | 0.06 and 0.04 s |
| ordinary, 5 MB | 0.3 s | 0.27 s |
| blank and one-letter, 500 KB / 1 MB | 7 / 30 s | 4.4 to 5.0 / 23 s |
| one letter, 1 MB / 5 MB | 7 / 85 s | 10 / 136 s (other timings running) |
| 5,000 / 100,000 files replaced | 1.3 / 236 s | 1.3 / 267 s (other timings running) |

The memory size matches today, and 500,000 / 57,036 is 8.8.

**Evidence:** `S/logs/time1.log` (04:26), `S/logs/time3.log`, `S/logs/time4.log` (04:28)

## Claim 25: "A second launcher that reset the index … made the first review see no change and say nothing. Two reviews at once also met git's lock, and half of them kept nothing."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:61-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version the first pass reviewed (2a260b36) and main; does not establish how often owners start two reviews at once.
**Legibility-target:** for-author

At 2a260b36, 32 of 60 reviews kept; on main, 13 of 60; now, 60 of 60. The silent case is what test 29 forces, and the `shared-index` mutant fails it.

**Evidence:** `S/logs/two.log` (04:26), `S/logs/mut-shared-index.log`

## Claim 26: "Output, resulting files, commit trees, authors and messages were identical in all six runs"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed kinds of change with my own script; does not establish trees that hold a `.gitattributes` or exceed the limits, where a difference is intended.
**Legibility-target:** for-orchestrator-synthesis

`cmp` found no difference in all six runs (257 to 264 lines each), after replacing dates, scratch paths and process numbers.

**Evidence:** `S/logs/same.log` (04:20)

## Claim 27: Process notes and pattern references (`confine-tests.sh --probe` exits 3 with the quoted line, FP-034, FP-221, `guard-misses-subject`, S8, prior-decision grep)

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:28`, `:45`, `:102-105`, `:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each exists and says what is cited; does not judge whether the patterns fit best.
**Legibility-target:** for-orchestrator-synthesis

The probe (04:17, cwd the worktree) exited 3 with the quoted line. `scripts/hermeticity-lint --root .` exited 0, "151 test file(s) checked". S8 reads "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)" (`docs/constraints.md:29`). The one decision row that matches "TOCTOU" is about host tools, not memory. I did not save these outputs to a file.

**Evidence:** `docs/constraints.md:29`, `docs/failure-patterns.md:61`, `:177`, `:364`, `docs/decisions/log.md:94`

## Claim 28: "Credentials and memory persist in that project's own named volume"

**Location:** `guides/devcontainer-setup.md:62-63`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where auto memory lives; does not dispute the sentence about credentials.
**Legibility-target:** for-orchestrator-synthesis

Memory is now a host folder bind-mounted at `/claude-memory` (`devcontainer.json:83`, quoted in Claim 21). Correction: drop "and memory". Not in this diff; the research doc (`:114`) and rubric A6 describe it correctly and leave it as a follow-up.

**Evidence:** `guides/devcontainer-setup.md:62-63`, `devcontainer-config/devcontainer.json:83`

## Claim 29: When the review runs, and the answer table

**Location:** `guides/cc-isolated-usage.md:93-94`, `:121-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers typed at a pseudo-terminal, no terminal in both modes, and the order in `main`; does not mention `CC_MEMORY_ANSWER`, which answers without a terminal.
**Legibility-target:** for-author

`k`, `K` and `keep` kept. `y`, `Y`, `yes`, `Keep` and Enter discarded. No terminal discards at start and leaves the change at exit.

**Evidence:** `devcontainer-config/cc-isolated.sh:916-933`; `S/logs/attr.log` (04:20), `S/suite.log` (tests 2, 10, 11)

## Claim 30: Paths, overrides, and "Nothing deletes those copies"

**Location:** `guides/cc-isolated-usage.md:133-138`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three locations, the copy's name and the `Project:` line; does not establish cleanup tools outside `devcontainer-config/`.
**Legibility-target:** for-author

The function gave `/h/.local/state/claude-devcontainer/memory/P`, `/x/claude-devcontainer/memory/P` and `/m/P`. The launch prints `echo "Project: $ws  (id $pid, …` (excerpt; rest of `main()` read). No code in `devcontainer-config/` removes a finished copy.

**Evidence:** `devcontainer-config/cc-isolated.sh:849`, `:888`, `:893`; `S/logs/attr.log` (04:20)

## Claim 31: The "too long", "over 500000 bytes or 5000 files" and "symlink, special file" entries, and the way out when the kept state is too big

**Location:** `guides/cc-isolated-usage.md:141-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted strings and the recovery steps; does not establish the editor advice.
**Legibility-target:** for-author

Each quoted phrase is in the launcher's text. With a kept state of 600 KB, the line came back at both launches. After deleting the large file, `k` kept the change, and the next review was silent.

**Evidence:** `devcontainer-config/cc-isolated.sh:905-906`, `:915`; `S/logs/limits.log` (04:19)

## Claim 32: "*could not stage the tree* or *commit failed*: git could not read or save the notes (an unreadable file, a path too long, a full disk)"

**Location:** `guides/cc-isolated-usage.md:154-156`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the causes and the outcome (discarded either way); does not establish the full-disk case, which I did not run.
**Legibility-target:** for-author

The outcome is right. The causes leave out cases where git could read the notes but printed something or refused a name: an odd line in a `.gitattributes`, names like `git~1` or `.GIT`, or a git trace variable set on the host. Precise version: "git could not read or save the notes, or warned about them".

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, `:927-931`; `S/logs/names.log`, `S/logs/env.log` (04:19)

## Claim 33: "*review did not finish*: before a session, Claude is not started … After a session the exit scan still runs", and the "discard did not finish" line

**Location:** `guides/cc-isolated-usage.md:157-161`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a review that *fails*; does not cover one that never returns, after which the scan does not run (Claim 13).
**Legibility-target:** for-author

Tests 9, 33 and 34 run each failure through the real `main` with container steps stubbed. The messages match `main`'s `printf` and `echo` lines.

**Evidence:** `test/cc-memory.bats:451-470`; `S/suite.log`

## Claim 34: "A keep never commits such a change, and the next review shows it, but a session that starts in between can load it. The name of an empty folder is not shown"

**Location:** `guides/cc-isolated-usage.md:163-168`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes after the diff is shown, by a process or a second launcher; does not cover a write between the size check and `git add`, which is shown if it lands.
**Legibility-target:** for-author

Test 26 and my run of a second launcher keeping in between both gave this result.

**Evidence:** `devcontainer-config/cc-isolated.sh:927`; `S/logs/limits.log`, `S/logs/names.log` (04:19)

## Claim 35: "Credentials persist in that project's own named volume" and the Troubleshooting row

**Location:** `guides/cc-isolated-usage.md:274`, `:1271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removed words, the anchor and the two quoted openings; does not establish other lines about the memory *store*, such as `ERROR: could not prepare the auto-memory store`, which have no row.
**Legibility-target:** for-author

The heading `### The memory review` matches the anchor, and the launcher prints `ERROR: the memory review did not finish; not starting Claude Code.`

**Evidence:** `devcontainer-config/cc-isolated.sh`, `main()`; `guides/cc-isolated-usage.md:119`

## Claim 36: The new and changed tests fail for the reason they name

**Location:** `test/cc-memory.bats:100`, `:216`, `:273-389`, `:434-461`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 20 changes to scratch copies plus an unchanged control; does not establish exactly 5,000 files, dropping `-eol`, or the `GIT_TRACE` unsets, which no test covers.
**Legibility-target:** for-author

| Change | Failing tests |
|---|---|
| no attributes; no `-ident` | 23, 24, 25 |
| no `-text`, `-working-tree-encoding` or `-filter` | 24 |
| keep stages again, or commits the index | 26, 33 |
| no limit; no size limit | 27, 32 |
| no file limit; largest file instead of the sum; `>=` on bytes; check after `git add` | 27 |
| git's warnings hidden | 28 |
| one shared index | 8, 29 |
| no index cleanup | 29 |
| missing `awk` ignored | 30 |
| `update-ref` failure ignored | 33 |
| no `-eol`; `>=` on files; `;` after `commit-tree` (`update-ref` then fails anyway) | none |

The size comments hold: 20,000 lines are 348,894 bytes and 100,000 are 1,788,895.

**Evidence:** `S/logs/mut-summary.log`, `S/logs/misc.log` (04:31)

## Claim 37: "Each has its own now; old ones are removed at the next launch." (with the rest of the a328eddc message)

**Location:** commit a328eddc, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three bullets and the note that two faults were on main already; does not cover the trailer (Claim 38).
**Legibility-target:** for-orchestrator-synthesis

Only index files over 60 minutes old are removed: `-mmin +60 -delete` (`cc-isolated.sh:881`). The research doc has it right ("one older than an hour"). The rest holds: tests 28 and 29 fail on main's launcher.

**Evidence:** `devcontainer-config/cc-isolated.sh:881`; `S/logs/old-suite.log`, `S/logs/time1.log`

## Claim 38: Other commit messages ("keeps its 1,187 lines", `Live-verified: no`, "Fails on the launcher as it is", "243 code lines")

**Location:** commits 69919456, a328eddc, 43f93eb1, febb5ae9
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the trailers and the red tests; 243 includes the guide's 58 lines, so it is not only code.
**Legibility-target:** for-orchestrator-synthesis

- The launcher has 1,187 lines at 69919456, a328eddc and HEAD. 52 + 58 + 133 = 243.
- Both launcher commits carry the line. It is not in the last paragraph, so `git log --format='%(trailers)'` does not list it, but the hook matches any line with `grep -Eq "(^|[[:space:]\"'])$1:"` (`live-verify-gate.sh:212`).
- At 43f93eb1, eight tests fail on main's launcher, the three named faults among them.

**Evidence:** `hooks/live-verify-gate.sh:211-213`; `S/logs/old43-suite.log` (`bats test/cc-memory.bats` in `S/old43`, 04:22, non-zero as expected)

## Claim 39: The rubric's "Fixed" cells (R1, A1 to A3, A5, A7 to A9, C1 to C5) and the count "1 red and 9 amber"

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each cell says of today's files; does not establish that the memory review's time is bounded (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

Each cell matches the code or text: R1 in Claim 9, A1 in 6, A2 and A3 in 8 and 24, A5 in 34, A7 in 5, A8 in 29, C1 to C5 in 30, 31, 33 and 35. A9's wording changes are in the pre-mortem and research doc. The rows add up to 1 red and 9 amber.

**Evidence:** `S/suite.log`, `S/logs/two.log`, `S/logs/limits.log`

---

## Submitted Claims

## Claim 40: "(a) the eight attribute lines in the branch's test do not change the staged bytes; (b) no memory file can supply git config, a hook or a driver to `mgit`; (c) with no concurrent writer the kept tree is the tree object the diff displayed, and it holds every regular file on disk"

**Submitted by:** critics of pass 1 (names not given in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:855-866`, `:899-934`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 and trees that pass the shape, size and `git add` checks; (b) does not mean a memory file cannot affect git, since a `.gitattributes` still supplies the patterns that make it slow (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

- (a) Repeated in Claim 22.
- (b) Config and hooks come only from `git/`, which is not mounted, with `core.hooksPath=/dev/null` (`cc-isolated.sh:863`). A `.git` in the tree is refused, and an undefined `filter=x` does nothing.
- (c) A kept tree of 11 files with odd names, a `.gitignore` of `*`, a hard link and a zero byte was unpacked, and `diff -r` found no difference. Empty folders are not recorded.

**Evidence:** `S/logs/tree.log` (04:35), `S/logs/attr.log` (04:20)

## Claim 41: "(d) for ordinary notes the review takes well under a second"

**Submitted by:** critics of pass 1 (name not given in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:899-934`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one small note, 35 notes of 57 KB with five changed, and 500 KB of ordinary lines; does not establish trees that hold a `.gitattributes`.
**Legibility-target:** for-orchestrator-synthesis

35 ms, 35 ms and 55 ms.

**Evidence:** `S/logs/time1.log` (04:26)

---

## Claims Requiring Attention

### Incorrect
- **Claim 13** (`docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:25`): the delay left for text under the limit is not about 7 s. A 49-byte `.gitattributes` held `git add` for over 60 s, and 240 KB of patterns with 4,900 files took 245 s. Cover it, or list it as not covered.

### Stale
- **Claim 28** (`guides/devcontainer-setup.md:62-63`): memory no longer lives in the project's volume. Drop "and memory". Outside this branch's paths and already noted.

### Mostly Accurate
- **Claim 3b** (`devcontainer-config/cc-isolated.sh:846-847`): true of comparing, not of staging.
- **Claim 4** (`devcontainer-config/cc-isolated.sh:852-853`): `GIT_DIFF_OPTS` is inherited and removes context lines.
- **Claim 7** (`devcontainer-config/cc-isolated.sh:881`): a live launcher idle for an hour loses its index too, without harm.
- **Claim 15** (`plan…:3`, `research…:3`): true of size only.
- **Claim 16** (`plan…:13-15`): actual counts are 129 test lines and 26 launcher lines.
- **Claim 19** (`research…:10`): test 8, also changed, fails on the old launcher too.
- **Claim 23** (`research…:64`): four other trace variables still cause a false refusal.
- **Claim 32** (`guides/cc-isolated-usage.md:154-156`): a git warning or a refused name is also a cause.
- **Claim 37** (commit a328eddc): only index files over an hour old are removed.

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion restated:** every checkable claim has a verdict, a verification mode and a Scope line, and each wrong or stale one names its correction.
- **Answered:** all ten items of the claims list. For the user goal: only shown text, or text plainly said not to be shown, was kept in every case I tried without a hostile race. "No memory file can hold the review or the exit scan up" does not hold.
- **Out of scope:** the exit scan itself, a live container, the host check, a full disk, and git versions other than 2.39.5.
- **Escalate:**
  - security-reviewer: Claim 13 (a session can stop the exit scan from running with one tiny file) and Claim 4 (inherited variables).
  - performance-reviewer: Claim 13 (cost of attribute matching in `git add`, which neither limit bounds) and Claim 12 (folders are not counted).
  - api-consistency-reviewer: Claim 32 (the guide's list of causes) and Claim 29 (`CC_MEMORY_ANSWER` is not in the guide).
- **Decisions I made:**
  - I rated Claim 13 Incorrect, not Mostly accurate. The table is about holding the exit scan up, and a reader would take 7 s as the worst that is left.
  - I grouped claims that share a verdict and evidence.
  - My first timing run had a script fault and was stuck on the 240 KB pattern case, so I killed it by PID and ran it again in parts. My first two-reviews run gave both reviews one process number, so I discarded it; Claim 25 uses the corrected run.
  - I did not add to `hallucination-patterns.md`: nothing was fabricated, and the worktree is read-only for me.
  - The worktree is unchanged, and none of my processes is still running.

