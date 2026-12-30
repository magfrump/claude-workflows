Commit: febb5ae9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-hidden-text (branch fix/memory-review-hidden-text)
**Scope:** `git diff main...HEAD`: comments, docs, tests, commit messages
**Checked:** 2026-12-30 (UTC, machine clock)
**Total claims checked:** 36
**Summary:** 28 verified, 5 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. There is no fabrication to log.

**Execution record.** Every `executed` claim below names one of these logs. All logs are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/f1/` (F1 below). git is 2.39.5, awk is mawk, and the machine was shared.

| Log | Command (cwd) | Exit | Start (UTC) |
|---|---|---|---|
| `bats.log` | `bats --timing test/cc-memory.bats` (worktree): 34 of 34 pass | 0 | 04:15:17 |
| `lint.log` | `scripts/hermeticity-lint --root .` (worktree); `scripts/confine-tests.sh --probe` run beside it exited 3 (its output was not saved to a file) | 0 | about 04:15 |
| `p1.log` | `bash F1/p1.sh` (worktree): environment, odd names, attributes, sizes, kept state too big, index removal | 0 | 04:17:37 |
| `mut.log`, `mut-*.log` | `python3 F1/mut.py` (worktree): the unchanged launcher plus 21 mutants, all in scratch copies | 0 | 04:17:37 |
| `p2.log`, `old-tests.log` | `bash F1/p2.sh` (worktree): tests on the 31dce173 launcher, old against new, rollback, two reviews at once, attribute lines, timings | 0 | 04:19:59 |
| `p3.log` | `bash F1/p3.sh` (worktree): long path, missing awk, tests of 43f93eb1, 1 TB file, a real terminal, slow cases | 0 | 04:23:13 |
| `p4.log` | inline loop, five variables on main's launcher (F1/p4) | 0 | 04:30:31 |

---

## Claim 1: "kept (committed as shown) or discarded (moved aside) before the next session loads them; with no terminal at launch they are discarded. Text written after that is caught only at the next review."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep, discard, no terminal, and a write after the diff; does not establish that every change is shown (text past 200,000 bytes is only counted, and names of empty folders are not shown) or the no-terminal case with `CC_MEMORY_ANSWER` set.
**Legibility-target:** for-orchestrator-synthesis

The keep uses the tree made before the diff: `tree=$(mgit "$r" commit-tree -p HEAD -m … "$tree")` (`cc-isolated.sh:927`, excerpt; function read to :934). Test 26 and the mutants `keep-restages` and `keep-commits-index` confirm it.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, F1/bats.log, F1/mut.log

---

## Claim 2: "or making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:841-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten attribute lines in the top folder and in a subfolder, and a macro in the top folder, on git 2.39.5; does not establish attributes that a later git may add.
**Legibility-target:** for-orchestrator-synthesis

With `* -ident -text -eol -working-tree-encoding -filter` (`cc-isolated.sh:880`), all 20 cases staged the bytes on disk. A top-folder macro `[attr]foo ident` still showed `+x $Id: hid $`. A macro in a subfolder makes git print a warning, so that tree is discarded.

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, F1/p2.log, F1/p1.log

---

## Claim 3: "a FIFO, device or unlistable folder, a path git cannot open, or more text or files than git compares in seconds: the tree is discarded, never kept."

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers symlink, `.git`, FIFO, unlistable folder, unreadable file, long path, 500,001 bytes and 5,001 files; does not establish shapes planted between the checks and `git add`, or a real device node.
**Legibility-target:** for-orchestrator-synthesis

Each shape ended in "changes discarded" with answer `k`. At the limit the slowest text I found took 4.9 s, and 5,000 replaced files took 0.7 to 1.0 s.

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`, F1/bats.log, F1/p1.log, F1/p2.log

---

## Claim 4: "with nothing inherited from the caller that could run code or change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 26 variables tried one at a time, plus `bash -x`; does not establish the full list of variables a newer git reads.
**Legibility-target:** for-author

No variable I tried ran code or hid a changed line. Two kinds of variable still get through `env -u …` (`cc-isolated.sh:857-859`):

- **`GIT_DIFF_OPTS=-u0`** removes the unchanged context lines (6 shown before, 0 after). This gap is also on main.
- **`GIT_TRACE_SETUP`, `GIT_TRACE_PERFORMANCE`, `GIT_TRACE2_PERF`, `GIT_TRACE2_EVENT`** (each `=1`), a broken `LD_PRELOAD`, and `bash -x` or an exported `SHELLOPTS=xtrace` put text into `odd=$(mgit … add … 2>&1)` (`:908`). The review then discards an ordinary memory even on `k`. Main's launcher kept it for the five I tried there (the four git variables and `SHELLOPTS`), so this is new on this branch.

Precise version: "nothing inherited that could run code or hide a changed line". `GIT_COMMON_DIR` also passes through, but it fails loudly (`fatal: not a git repository`).

**Evidence:** `devcontainer-config/cc-isolated.sh:855-866`, `devcontainer-config/cc-isolated.sh:908`, F1/p1.log, F1/p4.log

---

## Claim 5: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder."

**Location:** `devcontainer-config/cc-isolated.sh:853-854`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tree-to-tree diff the review now runs; does not establish `git add`, which does read the tree's `.gitattributes`.
**Legibility-target:** for-orchestrator-synthesis

A FIFO at `git/.gitattributes` hung the review (exit 124). A FIFO in `tree/` did not hang the diff through `mgit`, but it did hang the same diff run from `tree/`.

**Evidence:** `devcontainer-config/cc-isolated.sh:862`, F1/p1.log

---

## Claim 6: "Its index is this launcher's own: a second one cannot reset it midway."

**Location:** `devcontainer-config/cc-isolated.sh:854`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two launchers on one host; does not establish launchers in separate PID namespaces that share a store.
**Legibility-target:** for-orchestrator-synthesis

The code is `GIT_INDEX_FILE="$r/git/index.$$"` (`:861`). In 20 rounds of two reviews at once there were 0 git failures, against 12 rounds with one on the 2a260b36 launcher.

**Evidence:** `devcontainer-config/cc-isolated.sh:861`, F1/p2.log, F1/mut-shared-index.log

---

## Claim 7: "left by ended launchers; a review makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:881`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an index removed while its launcher waits at the question, then keep or discard; does not establish a single git step that runs for over an hour. The glob also matches a running launcher's index over an hour old.
**Legibility-target:** for-orchestrator-synthesis

I removed the index after each full diff. `k` still kept, because `commit-tree` needs no index. `d` still restored the kept state, because `memory_discard` runs `mgit "$r" read-tree HEAD` first (`:890`). Old `git/index` and `index.5.lock` files were removed too.

**Evidence:** `devcontainer-config/cc-isolated.sh:881-893`, F1/p1.log

---

## Claim 8: "the tree is over $limit bytes or $most files, too big to review, or its size could not be read." / "git reads files whole, sparse ones too"

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both exact limits, hard links, sparse files, a failed second `find`, a missing `awk` and very large sums; does not establish a file that grows after the check.
**Legibility-target:** for-orchestrator-synthesis

- 500,000 bytes and 5,000 files are reviewed; 500,001 and 5,001 are discarded.
- Three sparse files of 15 TB took 56 ms, and a sum past 2^64 is still refused.
- The check stands before `read-tree` and `add` (`:907-908`).
- Main's launcher was still running on a 1 TB sparse file after 15 s; this one took 26 ms.

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`, F1/p1.log, F1/p3.log

---

## Claim 9: "git only warns about a path too long to open"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's exit status and output, and 25 ordinary shapes that stay silent; does not establish that only real faults make git print (claims 4 and 28).
**Legibility-target:** for-orchestrator-synthesis

`git add` exited 0, printed `warning: could not open directory …` and staged 0 files. One keep held 25 files: CRLF and mixed line endings, a zero byte, a BOM, an executable, conflict markers, and names with a newline, a bad byte, a quote, a backslash or `:(top)`. git printed nothing, and all 25 were in the commit.

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, F1/p3.log, F1/p1.log

---

## Claim 10: Commit messages and trailers: "The file keeps its 1,187 lines", "Fails on the launcher as it is", "Anything git add prints is now a refusal", "Size: 243 code lines against main", "Live-verified: no — …"

**Location:** commits 9fe42ca4, 43f93eb1, 69919456, 2a260b36, a328eddc, d23f16e2, febb5ae9
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named statements; does not establish the live host run, which the trailers say was not done.
**Legibility-target:** for-orchestrator-synthesis

- The launcher has 1,187 lines at every commit.
- 43f93eb1's new tests fail on its own launcher; the sparse case ends with status 124.
- `--numstat` outside `docs/` gives 26+26+56+2+129+4 = 243.
- Both launcher commits carry the trailer.
- The 1,000,000-byte limit in 69919456 and 9fe42ca4 was true then; a328eddc records the change.

**Evidence:** F1/p3.log; paraphrased — no quote available because the claim spans seven commit messages and a line count

---

## Claim 11: Rubric, the "Fixed in …" cells of R1, A2, A3, A5, A7, A8, A9 and C1 to C5, and the notes on A4, A6, C6 and C7

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md` (tables "Must Fix", "Must Address", "Consider")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each cell is true of the code and docs at HEAD; does not establish the pass-1 timings, "120 of 1205 rows", or A6's "ready marker", which I did not look for.
**Legibility-target:** for-orchestrator-synthesis

The mutants `add-warning-ignored`, `no-file-limit` and `no-size-limit` each fail a named test. C7 holds: dropping ` -eol` leaves all tests green. Both "Confirmed Good" rows also held when I ran them (claims 1 and 23).

**Evidence:** F1/mut.log, `guides/cc-isolated-usage.md:119-168`, `devcontainer-config/cc-isolated.sh:899-934`

---

## Claim 12: "in 30 rounds of two reviews at once half kept nothing" (rubric A1); "Two reviews at once also met git's lock, and half of them kept nothing" (research)

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:63`, and rubric row A1
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the lock collision before a328eddc and its absence now; does not establish the exact share, which depends on timing.
**Legibility-target:** for-author

The lock fault is real: 12 of my 20 rounds on the 2a260b36 launcher had a git failure. In every round at least one of the two reviews kept, so "half of the rounds kept nothing" would be wrong. Precise version: "in about half of the rounds one of the two reviews failed on git's lock".

**Evidence:** F1/p2.log

---

## Claim 13: Pre-mortem, the "Covered?" column (all rows but the one in claim 14)

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:15-29`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "Yes" row by a test or a probe, and the three "Not covered" rows as honest; does not establish the "window of milliseconds" by measurement.
**Legibility-target:** for-orchestrator-synthesis

The macro row has no test, and the table does not claim one; my probe confirms it. "About 7 s" at the limit is the right order (I got 4.9 s). Narrative 4's growth with the square of the length holds: 4.9 s at 500,000 bytes and 17 s at 1,000,000.

**Evidence:** F1/p1.log, F1/p2.log, F1/mut.log

---

## Claim 14: "Yes: the tree object does not depend on the shared index; test for the staging"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words "the shared index"; the protection itself is Verified (claim 6). Does not cover narrative 2 (`:34`), which tells the pre-fix story.
**Legibility-target:** for-author

Since a328eddc no index is shared: `GIT_INDEX_FILE="$r/git/index.$$"` (`devcontainer-config/cc-isolated.sh:861`). The next row (`:21`) says so itself. Correction: "Yes: each launcher has its own index, and the tree object cannot change".

**Evidence:** `devcontainer-config/cc-isolated.sh:861`

---

## Claim 15: Plan, the test specification table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md` ("Test specification")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row has a passing test that does what the row says; does not establish a test at exactly 5,000 files, which the row does not claim.
**Legibility-target:** for-orchestrator-synthesis

The mutant `NR >= most` passes all tests. The behaviour at exactly 5,000 files is right (claim 8), but no test pins it.

**Evidence:** `test/cc-memory.bats:272-390`, F1/bats.log, F1/mut.log

---

## Claim 16: "Task status: in-progress (built and tested, review next)"

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:5`; the same words in the research doc's header
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only.
**Legibility-target:** for-author

The first pass has run and its fixes are in. The rubric says "fixes made, confirming pass next". Correction: use that wording, or update the line at the merge.

**Evidence:** rubric header; commit febb5ae9

---

## Claim 17: "Kept and discarded memory stays valid. The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk."

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md` ("Rollback")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher on a store the new one made; does not establish `install.sh` or the bless step.
**Legibility-target:** for-orchestrator-synthesis

The old launcher was silent on the kept state, then showed and kept `y $Id: hid2 $` in full, with `* ident` in the tree.

**Evidence:** F1/p2.log

---

## Claim 18: "The new tests fail there, and so does the changed test 'launch: the exit scan runs … when any step of the review fails' … All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 34 tests on the 31dce173 launcher and at HEAD; does not establish that each fails there for the reason in its name.
**Legibility-target:** for-author

All nine new tests fail there, and so does the launch test. Two details are missing:

- A second changed test fails there too: "discard: kept memory comes back whole …". It copies `index.$2` (`test/cc-memory.bats:100`), a file the old launcher does not make.
- The test "a second launcher that starts its review halfway …" fails there only at its last line, the index clean-up. The old launcher never runs `write-tree`, so the simulated reset does not fire. On the `shared-index` mutant it fails for the named reason.

**Evidence:** F1/old-tests.log, F1/mut-shared-index.log, `test/cc-memory.bats:100`

---

## Claim 19: Attributes section: "the first seven change what is staged, both encoding lines make `git add` fail as probed …, and `filter=x` does nothing"; "all twenty staged exactly the bytes on disk"; "`crlf` … needs no word of its own"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:33-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5; does not establish other versions, such as the host's.
**Legibility-target:** for-orchestrator-synthesis

My run gave the same result for all 40 cases, and `-text` alone was enough against `crlf`. An encoding set for `*.md` only did store different text, as the parenthesis says.

**Evidence:** F1/p2.log

---

## Claim 20: "`GIT_TRACE` and `GIT_TRACE2` are unset for git, since their output would count as a warning."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:64`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reason and the two variables named; does not establish that trace output in general is handled, which is false.
**Legibility-target:** for-author

Both are unset, and with either one set an ordinary note was kept. Four others have the same effect and are not unset: `GIT_TRACE_SETUP`, `GIT_TRACE_PERFORMANCE`, `GIT_TRACE2_PERF` and `GIT_TRACE2_EVENT`. With any of them at `1`, the notes are thrown aside on `k`. Correction: unset those too, or name them as a known gap.

**Evidence:** `devcontainer-config/cc-isolated.sh:857`, F1/p1.log, F1/p4.log

---

## Claim 21: The limit's numbers: both timing tables, "100,000 kept empty files … took 236 s, 5,000 took 1.3 s", "57,036 bytes in 35 files", "nearly nine times"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:80-88`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers order of magnitude only; does not establish that no slower text exists.
**Legibility-target:** for-orchestrator-synthesis

| Case | Doc | Mine |
|---|---|---|
| ordinary, 500,000 / 1,000,000 bytes | under 0.1 s / 0.1 s | 0.05 s / 0.09 s |
| blank and one-letter lines | 7 s / 30 s | 4.9 s / 17.7 s |
| one letter, 1,000,000 / 5,000,000 bytes | 7 s / 85 s | 6.5 s / 131 s |
| 5,000 / 100,000 files replaced | 1.3 s / 236 s | 0.7 s / about 280 s |

The memory folder is 57,036 bytes in 35 files, and 500,000 / 57,036 = 8.8.

**Evidence:** F1/p2.log, F1/p3.log

---

## Claim 22: Store, path and host-check facts: "The store's `git` folder is on the host and not mounted"; the quoted host-check lines; the quoted `confine-tests.sh --probe` line

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md` ("What exists", "For the dev cycle", "Process notes")
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mount line, the message text and the probe's exit 3; does not establish the host run itself.
**Legibility-target:** for-orchestrator-synthesis

The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`), and `CC_MEMORY_DIR="$r/tree"` (`cc-isolated.sh:882`). A 1 TB file printed the exact line quoted. FP-034, FP-221 and S8 exist and say what is cited.

**Evidence:** `devcontainer-config/devcontainer.json:80-83`, `docs/constraints.md:29`, `docs/failure-patterns.md:177`, F1/p3.log

---

## Claim 23: "Output, resulting files, commit trees, authors and messages were identical in all six runs, after replacing the date and the process number."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a small change with none of the shapes now refused, and no unusual environment; does not establish identity under the trace variables in claim 20.
**Legibility-target:** for-orchestrator-synthesis

My own script, with the same kinds of change, found all six runs the same by `cmp` (230 to 241 lines each).

**Evidence:** F1/p2.log

---

## Claim 24: The answer table, and "It runs twice … When nothing changed it prints nothing."

**Location:** `guides/cc-isolated-usage.md:119-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `K`, `y` and Enter on a real terminal, `k` and `d`, and no terminal in both modes; does not establish the undocumented `CC_MEMORY_ANSWER`, which answers in place of the terminal (`cc-isolated.sh:916`).
**Legibility-target:** for-orchestrator-synthesis

`K` printed "memory: kept."; `y` and Enter printed "memory: changes discarded". The code is `k|K|keep)` with `*) memory_discard "$r" ;;` (`cc-isolated.sh:926`, `:932`).

**Evidence:** `devcontainer-config/cc-isolated.sh:916-933`, F1/p3.log, F1/bats.log

---

## Claim 25: Paths and overrides; "A discard prints the path of its copy. Nothing deletes those copies"

**Location:** `guides/cc-isolated-usage.md:133-137`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path formula, the `Project:` line, and a search of `devcontainer-config`, `scripts` and `guides` for code that removes copies; does not cover tools outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The formula is `"${CC_MEMORY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-devcontainer/memory}" "$1"` (`cc-isolated.sh:849`). The copy is `$r/discarded/$(date -u +%Y%m%dT%H%M%SZ).$$` (`:888`). The id is in `echo "Project: $ws  (id $pid, …` (in `main`).

**Evidence:** `devcontainer-config/cc-isolated.sh:849`, `devcontainer-config/cc-isolated.sh:887-894`

---

## Claim 26: The "too long to show" and "too big" entries, with the way out when the kept state is itself too big

**Location:** `guides/cc-isolated-usage.md:141-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages, the repeat at every launch, and trimming then `k`; does not state that the line then also comes at every exit, where that session's notes are moved aside too.
**Legibility-target:** for-orchestrator-synthesis

With a kept state over the limit, the line came at two launches in a row. After I deleted the large file and answered `k`, the next launch was silent. Both quoted strings match `cc-isolated.sh:906` and `:915`.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `devcontainer-config/cc-isolated.sh:915`, F1/p1.log

---

## Claim 27: "the tree holds a symlink, special file, .git or unlistable folder"; "review did not finish"; "the discard did not finish"; and the Troubleshooting row

**Location:** `guides/cc-isolated-usage.md:152-161`, `guides/cc-isolated-usage.md:1271`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted strings and what follows each; does not cover `ERROR: could not prepare the auto-memory store`, which comes from `memory_prepare`, not the review.
**Legibility-target:** for-orchestrator-synthesis

Tests 9, 15 to 17, 22, 33 and 34 exercise these paths. The start message holds "the memory review did not finish; not starting Claude Code" and the `--probe-only` command, as the guide says.

**Evidence:** `devcontainer-config/cc-isolated.sh:892`, `devcontainer-config/cc-isolated.sh:905`, `devcontainer-config/cc-isolated.sh:1166`, `devcontainer-config/cc-isolated.sh:1172`, F1/bats.log

---

## Claim 28: "*could not stage the tree* or *commit failed*: git could not read or save the notes (an unreadable file, a path too long, a full disk)"

**Location:** `guides/cc-isolated-usage.md:154-156`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what leads to "could not stage"; does not establish the full-disk case, which I did not run.
**Legibility-target:** for-author

The outcome is right. The cause is not always that git could not read or save the notes. The same line also comes when:

- the notes hold a `.gitattributes` with a line git warns about (an invalid name, a `!` pattern, a line of 3,000 characters);
- a file is named `.GIT`, `.git ` or `git~1`;
- a trace variable is set, or the launcher runs under `bash -x` (claim 4).

Precise version: "git could not read or save the notes, or printed a warning about them".

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, F1/p1.log

---

## Claim 29: "A keep never commits such a change, and the next review shows it, but a session that starts in between can load it. The name of an empty folder is not shown, since git keeps only files."

**Location:** `guides/cc-isolated-usage.md:163-168`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a write by a process, a restage and a full keep by a second launcher; does not establish that a second keep's commit stays in the history (`update-ref` has no old-value check, rubric C6).
**Legibility-target:** for-orchestrator-synthesis

When a second launcher kept `b.md` between the answer and `commit-tree`, the first keep committed only `a.md`, and the next review showed `b.md`. A tree of empty folders only was silent.

**Evidence:** `devcontainer-config/cc-isolated.sh:927`, F1/p2.log, F1/p1.log

---

## Claim 30: "Credentials and memory persist in that project's own named volume"

**Location:** `guides/devcontainer-setup.md:62-63`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words "and memory"; the credentials half was not checked.
**Legibility-target:** for-orchestrator-synthesis

This is known (rubric A6) and outside the branch's paths. Auto memory is a host folder (`devcontainer-config/devcontainer.json:83`). Correction: drop "and memory". The matching fix in `guides/cc-isolated-usage.md` is right.

**Evidence:** `devcontainer-config/devcontainer.json:80-83`

---

## Claim 31: Each new or changed test can fail for the reason it names

**Location:** `test/cc-memory.bats:85-108`, `test/cc-memory.bats:272-390`, and the launch tests
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 21 mutants plus one for a missing `awk`; does not establish `-eol` or the exact 5,000-file edge, which no test pins.
**Legibility-target:** for-orchestrator-synthesis

Nineteen of the 22 mutants fail the test that names the fault. The three that pass:

- `no-eol`: known, rubric C7.
- `most-ge`: see claim 15.
- `size-fail-open`: it wrapped `awk` in a way that probably let `find`'s own failure still refuse. The simpler mutant (`|| [ $? != 1 ] || {`) fails test 30 as it should.

**Evidence:** F1/mut.log, F1/p3.log

---

## Claim 32: Test comments: "about 350 KB", "about 1.8 MB", "the change is made after the second full diff, the one that is shown", "the store as an older launcher left it"

**Location:** `test/cc-memory.bats` (`long_change`, the launch test with 100,000 lines, the "keep commits what was shown" and "older launcher" tests)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sizes by arithmetic (348,894 and 1,788,895 bytes) and the order of the two `--no-textconv` calls; does not cover other test comments.
**Legibility-target:** for-orchestrator-synthesis

The full diff runs at `cc-isolated.sh:912` (count) and `:913` (show), and the stub acts on the second. The "older launcher" test removes `git/info`, which only the new launcher writes to.

**Evidence:** `devcontainer-config/cc-isolated.sh:912-913`, `test/cc-memory.bats:216`

---

## Submitted Claims

The claims file names "critics of pass 1", not one critic for each claim.

## Claim 33: "the eight attribute lines in the branch's test do not change the staged bytes"

**Submitted by:** a critic of pass 1 (not named)
**Location:** `test/cc-memory.bats` ("no attribute in the tree changes what is kept …")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight lines in both folders with a `filter.x.clean` driver defined; does not establish lines outside the ten in claim 19.
**Legibility-target:** for-orchestrator-synthesis

The test compares the kept blob with the disk by `cmp`. It fails when `-ident`, `-text`, `-working-tree-encoding` or `-filter` is dropped.

**Evidence:** F1/bats.log, F1/mut.log

---

## Claim 34: "no memory file can supply git config, a hook or a driver to `mgit`"

**Submitted by:** a critic of pass 1 (not named)
**Location:** `devcontainer-config/cc-isolated.sh:855-866`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `config`, `.gitconfig`, `hooks/`, bare-repo shapes and `filter=x diff=x` in the tree; does not cover the caller's environment (claim 4), or the fact that a tree's `.gitattributes` is still parsed by `git add` and can force a discard (claim 28).
**Legibility-target:** for-orchestrator-synthesis

A tree full of these was kept, and no planted command ran. Config comes only from `$r/git`, and `core.hooksPath=/dev/null` is set (`:863`).

**Evidence:** `devcontainer-config/cc-isolated.sh:860-865`, F1/p1.log

---

## Claim 35: "with no concurrent writer the kept tree is the tree object the diff displayed, and it holds every regular file on disk"

**Submitted by:** a critic of pass 1 (not named)
**Location:** `devcontainer-config/cc-isolated.sh:908-927`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 25 odd but legal files, and refusal of every file git would not stage among those I tried; "displayed" means up to 200,000 bytes, and the rest is only counted.
**Legibility-target:** for-orchestrator-synthesis

The kept commit had 25 entries for 25 files. git's refusals (`.GIT`, `git~1`, a long path, an unreadable file) all ended in a discard, never in a silent skip.

**Evidence:** `devcontainer-config/cc-isolated.sh:908-913`, `devcontainer-config/cc-isolated.sh:927`, F1/p1.log

---

## Claim 36: "for ordinary notes the review takes well under a second"

**Submitted by:** a critic of pass 1 (not named)
**Location:** `devcontainer-config/cc-isolated.sh:899-934`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers up to 500,000 bytes of ordinary lines and 35 files; does not cover one-letter lines or a store on a slow disk.
**Legibility-target:** for-orchestrator-synthesis

57 KB rewritten took 35 ms, 35 new notes 40 ms, one line added 31 ms, and 500,000 bytes rewritten 49 ms.

**Evidence:** F1/p2.log

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 14** (`docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:20`): "the shared index" no longer exists; each launcher has its own.
- **Claim 16** (`docs/working/plan-2026-12-29-memory-review-hidden-text.md:5`, and the research header): "review next"; the first pass is done.
- **Claim 30** (`guides/devcontainer-setup.md:62-63`): "and memory" is wrong. Known, and outside this branch's paths.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-isolated.sh:852-853`): `GIT_DIFF_OPTS` still changes the context shown, and four trace variables or `bash -x` make the review discard ordinary notes.
- **Claim 12** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:63`, rubric A1): say that one of the two reviews failed in about half of the rounds.
- **Claim 18** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:10`): a second changed test fails on the old launcher too, and one new test fails there only at its clean-up line.
- **Claim 20** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:64`): the reason applies to four more variables that are not unset.
- **Claim 28** (`guides/cc-isolated-usage.md:154-156`): the list of causes leaves out a warning from git, such as one about a malformed `.gitattributes`.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format in which every checkable claim has a verdict, a mode and a Scope line, and every wrong or stale one names its correction.
- **Answered:** all ten points of claims2.md. Everything runnable in the sandbox was run. No memory file I tried was kept unseen or held the review up past about 5 s at the limit.
- **Out of scope:** the real host launch with docker, git versions other than 2.39.5, and code quality.
- **Escalate:**
  - **security-reviewer:** claims 4, 20 and 28. "Anything `git add` prints is a refusal" also fires on the owner's own trace variables or `bash -x`, where main's launcher kept the notes. Nothing is lost, since the notes are moved aside, but the line does not say why.
  - **api-consistency-reviewer:** the guide's wording in claim 28, and `CC_MEMORY_ANSWER`, which outside `docs/reviews/` and the tests appears only in the launcher (claim 24).
  - **performance-reviewer:** nothing new. The timings confirm the limit.
- **Decisions I made:**
  - I grouped claims that share a verdict.
  - I read no other replicate's folder and no fact-check report.
  - The execution logs are in my scratch folder, not `docs/reviews/`, because the worktree is read-only for this pass.
  - One probe command was refused by a safety check because it held an `rm`. I reran the probe without any deletion, so `F1/p4` and `F1/mut` remain in scratch.
  - The worktree is unchanged, and none of my processes is still running.

