Commit: 7794c8f7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** `git diff main...HEAD`: launcher, test/cc-memory.bats, the research, plan and pre-mortem docs, and the commit messages of main..HEAD (first-pass reports excluded)
**Checked:** 2026-12-29
**Total claims checked:** 35
**Summary:** 23 verified, 8 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

**What matters most**
1. Two new tests do not check what their names say (Claims 10 and 12). Their first assertion is a non-final `A && B` line, which bats' errexit ignores when A, or any part but the last, is false. With the launcher mutated back to "move the whole folder away", all 21 tests pass. With the `exit 1` of the pre-session refusal removed, all 21 also pass, although Claude then starts.
2. A FIFO named `.gitattributes` hangs `git add` in the review, on old and new code. After a session the exit scan does not run until someone presses Ctrl-C (Claims 1 and 22). It is on main too, but no doc on the branch lists it.
3. The launcher's own behaviour matched its comments in every other probe.

**Execution provenance.** S = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc2-r1`. Every command ran with cwd S. Times are UTC on 2026-12-30. git 2.39.5, uid 1000. Containers were stubbed throughout.

| Log | Command | Exit | Time |
|---|---|---|---|
| S/setup.log | `timeout 580 bash setup.sh` (HEAD tests on HEAD and on the 959e6d5b launcher; be9e3941 and 1fe1614a with their own tests) | 0 | 00:39:24 |
| S/mut.log | `timeout 560 python3 mut.py` (14 single-line mutants of the launcher, full cc-memory.bats each) | 0 | 00:40:15 to 00:41:35 |
| S/probe.log | `timeout 560 bash probe.sh` (result table, byte compare, discard kinds, half failures, FIFO, /dev/full, ident) | 0 | 00:40:11 |
| S/pty.log | `timeout 400 python3 pty_probe.py` (Ctrl-C on a pty, stubbed main) | 0 | 00:40:11 to 00:40:15 |
| S/big.log | `timeout 590 bash big.sh` (1100M and 900M files) | 0 | 00:41:35 to 00:42:10 |
| S/more.log | `timeout 300 bash more.sh` (old-move mutant, refusal mutant, partial mv, --probe-only after the move) | not captured (background job; every section printed) | 00:44:17 |
| S/split.log | `timeout 60 bats -f 'emptied, not replaced' test/cc-memory.bats` in S/mut-oldmove-split | 1 (expected) | 00:44:57 |
| S/fifo.log | `timeout 100 python3 fifo.py` (FIFO `.gitattributes`, stubbed main, pty) | not captured (both rows printed) | 00:45:08 |

---

## Claim 1: "a FIFO or device: anything but plain directories and regular files makes "keep" impossible; the tree is discarded" / test "a FIFO makes keep impossible and does not hang the review"

**Location:** `devcontainer-config/cc-isolated.sh:847-848`, `test/cc-memory.bats:119`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FIFOs named `.gitattributes` (hangs), `.gitignore` and ordinary names (discarded) on git 2.39.5; does not establish other git versions, or device files.
**Legibility-target:** for-orchestrator-synthesis

The text predates this branch. It holds for the tested name (`mkfifo "$R/tree/pipe.md"`, `test/cc-memory.bats:120`) but not for `.gitattributes`. The shape check finds the FIFO, but staging still runs: `mgit "$r" add -f -A -- . 2>/dev/null || {` (`cc-isolated.sh:903`; excerpt ends inside the line; memory_review continues to :934 — read). Git blocks there.

Probe output: `.gitattributes old status 124`, `.gitattributes new status 124` (killed by timeout). Through the stubbed main, on both launchers after 10 s: `session ran True scan ran False | git process: [... add -f -A -- .]`. Ctrl-C then gave `scan ran True discarded True`.

**Evidence:** `devcontainer-config/cc-isolated.sh:897-934`, S/probe.log, S/fifo.log

---

## Claim 2: "Move ROOT/tree's contents aside and refill it from HEAD; a running container has the folder itself mounted."

**Location:** `devcontainer-config/cc-isolated.sh:885`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the folder's identity (inode) and every entry kind below; does not establish what a real container sees (Claim 35), or trees with files owned by another uid.
**Legibility-target:** for-author

One discard moved all of these: dot files, a 000 folder, a 555 folder inside a 555 tree, an unreadable file, a FIFO, a symlink to /etc/passwd, a dangling link named `-dang`, a file named `-dash`, a name with a newline, and a `.git` folder. Output: `inode same: yes tree left: []`, `link target untouched`. An already empty tree also works: status 0, an empty kept folder, and the tree refilled with `M.md`. The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`).

**Evidence:** `devcontainer-config/cc-isolated.sh:886-892`, S/probe.log

---

## Claim 3: "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers folders the launcher's user owns; does not establish the outcome when chmod itself fails, which `|| :` ignores.
**Legibility-target:** for-author

Replacing the chmod with `:` makes tests 5 and 18 fail (mutant `chmod`).

**Evidence:** `devcontainer-config/cc-isolated.sh:888`, S/mut.log

---

## Claim 4: "memory: the discard did not finish; what it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:890`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failure of mkdir, mv (partial) and checkout-index; does not establish failure across file systems.
**Legibility-target:** for-author

- **checkout-index fails:** the message is right and the tree is left empty.
- **mv fails after one of three files:** `tree: a b  moved: c`. The message is right, but does not say that the rest is still in the tree.
- **mkdir fails:** the message names a folder that does not exist, and nothing was moved (`tree [a] discarded []`).

Precise version: "what it moved, if anything, is in …; the rest is still in the memory folder".

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, S/probe.log, S/more.log (the partial-mv case in probe.log used a faulty shim; more.log has the valid run)

---

## Claim 5: "Non-zero: not finished. main calls it with `||`, which turns errexit off in here, so a failed step must return."

**Location:** `devcontainer-config/cc-isolated.sh:895-896`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every command in memory_review; does not establish that each return is pinned by a test (Claim 13), or that the review cannot hang (Claim 1).
**Legibility-target:** for-orchestrator-synthesis

Both calls use `||` (`cc-isolated.sh:1166`, `:1172`). Steps with no return of their own do no harm:
- `mgit "$r" read-tree HEAD` at :903 and :930 is repeated inside memory_discard, whose status counts.
- A failed `diff --cached --quiet` at :904 falls through to the full diffs.
- A failed `find` at :902 sets `odd`.

Changing each `|| return 1` of the review to `|| true` makes test 20 fail, for `--stat`, `total`, shown and `read-tree` alike.

**Evidence:** `devcontainer-config/cc-isolated.sh:897-934`, S/mut.log

---

## Claim 6: "cat: an unread pipe ends in 141"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes well past the limit; does not establish that it happens on every run just past it (Claim 32).
**Legibility-target:** for-author

Removing the drain makes tests 16 and 19 fail. The old launcher gave 141 in all six 40,000-line cases.

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, S/mut.log, S/probe.log

---

## Claim 7: "the last $((total - max)) of its $total bytes are not shown above" / test "a change is cut only past 200000 bytes"

**Location:** `devcontainer-config/cc-isolated.sh:910`, `test/cc-memory.bats:166`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exactly 200,000 and 200,001 bytes, 749,023 bytes, and a 900M file; bytes are counted after `cat -v`, so it does not establish the size of the memory itself.
**Legibility-target:** for-author

Test 17 passes at both sizes. At 40,000 lines the notice reads `of its 749023`.

**Evidence:** `devcontainer-config/cc-isolated.sh:907-910`, S/setup.log, S/probe.log, S/big.log

---

## Claim 8: "To start with an empty memory, move … aside, then recreate the container, which still has it mounted: cc-isolated --probe-only WS"

**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher's path with the devcontainer CLI stubbed; does not establish the behaviour of a real `devcontainer up`.
**Legibility-target:** for-orchestrator-synthesis

`memory_prepare "$pid" || {` (`:1056`) runs before the probe branch, which calls `devcontainer up --remove-existing-container "${dc[@]}"` (`:1121`). After moving a store that held a file, the run printed `devcontainer up --remove-existing-container | CC_MEMORY_DIR=/m/p1/tree content=[]`, exited 0 and did not reach the review. (Excerpts end inside main; it continues to :1182 — read.)

**Evidence:** `devcontainer-config/cc-isolated.sh:870-883`, `:1056`, `:1118-1125`, `devcontainer-config/devcontainer.json:83`, S/more.log

---

## Claim 9: "memory: the review did not finish; the next launch reviews again."

**Location:** `devcontainer-config/cc-isolated.sh:1172`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failed diff (same change reviewed again) and a failed discard (a different change reviewed); does not establish failure of the store itself.
**Legibility-target:** for-orchestrator-synthesis

After a failed diff the claim is exact. After a discard that moved the files and then failed to refill, the next review shows something else: the previously kept memories as deletions (`M.md | 1 -`). Answering keep there commits that loss (`memory: kept. status 0 tree []`). The files remain in the store's history and in the set-aside folder. The default, discard, restores them.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-892`, `:1172`, S/probe.log

---

## Claim 10: test "discard: the mounted folder is emptied, not replaced…"; pre-mortem "the folder is emptied in place; test"; plan "the mounted folder stays the same folder"

**Location:** `test/cc-memory.bats:56`, `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:24`, `docs/working/plan-2026-12-29-memory-review-large-diff.md:29`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the test detects a replaced folder; the launcher does keep the folder (Claim 2).
**Legibility-target:** for-author

The assertion is not the test's last line:

```bash
# test/cc-memory.bats:61-62
[ "$status" -eq 0 ] && [ "$(stat -c %i "$R/tree")" = "$before" ] && [ -z "$(ls -A "$R/tree")" ]
[ -f "$R"/discarded/*/sub/a.md ] && [ -f "$R"/discarded/*/.dot ] && [ -L "$R"/discarded/*/link ]
```
(excerpt ends :62; the test ends at :63 — read)

Errexit ignores a failure of any part of an `&&` list but the last, so a changed inode passes. A mutant that keeps the chmod but moves the whole tree and makes a new one passed all 21 tests (`bats exit 0`). With line 61 split into three lines, the same mutant fails at the inode check. The test fails on the old launcher only through line 62.

The same form makes the first condition of these new lines ineffective: the `"changes discarded"` and `"memory: kept."` checks followed by `&& [ "$(commits)" = "$n" ]` in the long-change test (`:141`), and `"xEND"` in the size test (`:166`).

**Evidence:** `test/cc-memory.bats:56-63`, S/more.log, S/split.log

---

## Claim 11: test-file comments: "bats' `run` turns errexit off…", "about 700 KB", "The full diff runs twice…", "launch LINES AT BROKEN: the real main…"

**Location:** `test/cc-memory.bats:131-216`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments' description of the helpers; does not establish the strength of each assertion (Claims 10 and 12).
**Legibility-target:** for-author

Sourcing turns on `set -euo pipefail` (`cc-isolated.sh:83`). 40,000 lines are 708,894 bytes by calculation, and the shown diff is 749,023. The `total` and `shown` mutants each make test 20 fail, so the count/shown switch works.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, S/mut.log, S/probe.log

---

## Claim 12: test "launch: a review that fails before the session refuses the launch … (exit 1)"; pre-mortem "Yes: the launch refuses; test"

**Location:** `test/cc-memory.bats:252`, `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`, `docs/working/research-2026-12-29-memory-review-large-diff.md:48`, `docs/working/plan-2026-12-29-memory-review-large-diff.md:30`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the test pins the refusal; the launcher does refuse with exit 1 (`:1166`), and the test does pin the ERROR text and the surviving file.
**Legibility-target:** for-author

Same cause as Claim 10: `[ "$status" -eq 1 ] && [[ "$output" != *"session ran"* ]]` (`test/cc-memory.bats:255`) is not the last line. With `exit 1` removed from the launcher's refusal, all 21 tests pass. That mutant printed `STATUS=0`, the ERROR line, then `session ran` and `exit scan ran`. So the property "nothing unreviewed is loaded after a failed review" has no working test.

**Evidence:** `test/cc-memory.bats:252-258`, `devcontainer-config/cc-isolated.sh:1166`, S/mut.log (`main-start-exit … SURVIVES`), S/more.log

---

## Claim 13: "the call in `main` handles every status; a test for each step"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers returned statuses and which returns a test pins; does not establish steps that hang (Claim 1).
**Legibility-target:** for-author

The call does handle every status. One step has no test: a discard that fails after a symlink, special file or unlistable folder was found, `memory_discard "$r"; return` (`cc-isolated.sh:914`). Changing it to `return 0` survives all tests. The final `|| :` in main also survives removal, but the research doc already says that part was read from the code. All other returns are pinned.

**Evidence:** `devcontainer-config/cc-isolated.sh:912-915`, S/mut.log (`odd-discard … SURVIVES`, `main-exit … SURVIVES`)

---

## Claim 14: the other rows of the pre-mortem's family table

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:15-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 15, 16, 18, 20 to 23 and 25 to 27; rows 17, 19 and 24 are Claims 13, 12 and 10. It does not establish that the list of families is complete: a FIFO `.gitattributes` that hangs the review is not in it.
**Legibility-target:** for-orchestrator-synthesis

- **Row 20:** `git add` on a 000 folder gave `add status 0` with only a warning, and `diff --quiet status 0`. `find` is what catches it.
- **Row 21:** the notice (:910) precedes the question (:918), with only the index reset and the `odd` check between.
- **Row 23:** confirmed on a pty for printing and for the question. Ctrl-C while the change is being staged discards the change instead, and the scan runs. Old and new behave the same there, and the doc does not claim otherwise.

**Evidence:** `devcontainer-config/cc-isolated.sh:897-934`, S/more.log, S/pty.log

---

## Claim 15: narrative mitigations: "a test checks a one-byte cut"; "`|| return 1` on each diff and on `read-tree`, with a `launch:` test row for each"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:31-34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the existence and effect of the named mitigations; does not establish the narratives' plausibility ratings.
**Legibility-target:** for-author

All four mutants (`stat`, `total`, `shown`, `readtree`) fail test 20. The rows are `':--stat' ':--no-textconv' 'k:count' 'k:shown' ':read-tree'` (`test/cc-memory.bats:242`; excerpt ends inside the `for` line — read).

**Evidence:** `test/cc-memory.bats:240-250`, S/mut.log

---

## Claim 16: "~150 lines"; "about 20 lines changed, 3 lines of growth"; "over 500 lines already"; the 1 GB risk

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line counts and the S8 reference; does not establish the token-cost figures, which cannot be checked from the repo.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` prints `19 16` for the launcher and `148 1` for the tests. The launcher went from 1184 to 1187 lines. S8 reads "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)" (`docs/constraints.md:29`; excerpt ends inside the item — read). The 1 GB risk is Claim 29.

**Evidence:** `docs/constraints.md:29`; numstat paraphrased — no quote available because it is command output, not a source line

---

## Claim 17: the eight named tests "fail there and pass after the fix"; commit be9e3941 "Six cases that fail on the current launcher"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`, commit be9e3941
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on 959e6d5b and at be9e3941; does not establish that each fails for the reason its name gives (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

On the 959e6d5b launcher, tests 5, 6 and 16 to 21 fail and the other 13 pass. On HEAD all 21 pass. At be9e3941 exactly six fail (14 to 19).

**Evidence:** S/setup.log

---

## Claim 18: the before/after table, "749,023 bytes as shown", and "141 on some runs and in 0 on others" just past the limit

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 rows on both launchers and 12 runs at each of five sizes; does not establish the rate of the variation, which depends on timing.
**Legibility-target:** for-author

Every row matched. The old launcher ended in 0 once in 12 runs at 200 KB and once at 210 KB, otherwise in 141.

**Evidence:** S/probe.log

---

## Claim 19: "A change under the limit prints what it printed before … at 8,000 lines and at exactly 200,000 bytes"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and stderr in exit mode with no terminal; does not cover the reworded "cannot vouch for" line, which did change for trees with odd entries.
**Legibility-target:** for-author

`8000 identical (143287 bytes)`, `lim identical (200199 bytes)`.

**Evidence:** S/probe.log

---

## Claim 20: "A failed `git diff`": before and after

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:46-48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour in both modes; the test cited for the pre-session half does not pin the refusal (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

A real failing diff (1100M file) ended the old review with git's own status, 128, and git's message. The new one returned 1. Test 20 covers main after a session and checks that the memory file is still there.

**Evidence:** `devcontainer-config/cc-isolated.sh:906-908`, S/big.log, S/setup.log

---

## Claim 21: "`||` turns errexit off inside the function, so no step in it can end the launcher."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:61`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failing commands and a closed stdout; does not cover other signals.
**Legibility-target:** for-author

True for failing commands. If stdout is a pipe whose reader has gone, the shell's own `echo` gets SIGPIPE and the launcher shell dies: `launcher status 141`, with no "scan ran". Precise version: "no failing step can end the launcher; a signal still can".

**Evidence:** S/probe.log ("stdout is a closed pipe")

---

## Claim 22: "Paths that could end the launcher before the scan, all in the old code" (table)

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:63-74`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row and the lines from `:1169` to `:1175` of main; does not establish other git versions.
**Legibility-target:** for-orchestrator-synthesis

Every row I ran is true:
- **Ctrl-C while printing:** old status 130 and no scan; new status 0 and the scan ran.
- **At the question:** the launcher was still waiting 2 s after Ctrl-C, on both.
- **stdout on a full disk:** the old review ended with status 1. The new one printed the message and the scan followed, also with stderr full.

Two ways to miss the scan are not listed. Both are in the old and the new code:
- The review never returns, because `.gitattributes` is a FIFO (Claim 1). It does not end the launcher, so the table's title is not contradicted, but the scan waits until someone presses Ctrl-C.
- stdout is a closed pipe (Claim 21). The row "Output cannot be written" says "yes" but covers only a full disk.

**Evidence:** `devcontainer-config/cc-isolated.sh:1166-1181`, S/pty.log, S/probe.log, S/more.log, S/fifo.log

---

## Claim 23: "Every pipe in `cc-isolated.sh` was read" (pipe table)

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:80-90`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every pipe and process substitution in this one file; does not cover the scripts it sources.
**Legibility-target:** for-author

I listed all pipes by grep; each falls in a row. Readers found: `sha256sum`/`cut` (:109, :204, :283, :394, :404, :651, :659), `sort` (:162, :163, :167, :206), `grep '^[<>]' || true` (:319), `tr`/`sed` (:498, :538, :610, :652, :714), `scan_vis` (:750, :755, :1092, :1102) and the review (:906 to :908). `grep -qvE '^[0-9a-f]{64}  [A-Za-z0-9._-]+$' "$m"` (:264) reads a file. `mapfile -t files < <(host_tool_files)` is :232 and the `diff <(…)` is :368. No other reader stops early.

**Evidence:** `devcontainer-config/cc-isolated.sh:109-1102`; list paraphrased — no quote available because it spans about 25 lines across the file

---

## Claim 24: "`head` may read past its limit on a pipe; GNU's does not"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this machine's GNU head on one input; does not establish other implementations, or the table's statements about `awk` and shell variables, which I did not test.
**Legibility-target:** for-author

With 588,895 bytes in and `head -c 200000`, exactly 388,895 were left in the pipe.

**Evidence:** S/more.log

---

## Claim 25: "Only a second launcher on the same project at the same moment could change it [the index] between the two runs"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:111`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers writes to the index through the mounts and the launcher; does not cover a host process that edits the store by hand.
**Legibility-target:** for-author

The container gets only the tree: `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory` (`devcontainer-config/devcontainer.json:83`), and that is `CC_MEMORY_DIR="$r/tree"` (`cc-isolated.sh:882`). The index is in `$r/git`.

**Evidence:** `devcontainer-config/devcontainer.json:77-84`, `devcontainer-config/cc-isolated.sh:855-883`

---

## Claim 26: "The kept copy looks as it did, except that the owner's write permission is added."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:116` (also commit 1fe6d8e3, "restores the owner's write permission")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes and entries of the kept copy; does not establish timestamps or ownership.
**Legibility-target:** for-author

The command is `chmod -R u+rwX "$r/tree"` (`cc-isolated.sh:888`). It adds owner read, and search on folders, as well as write: a 000 folder became `drwx------` and a 000 file `-rw-------`. Precise version: "the owner's read, write and folder-search permissions are added".

The rest of that paragraph holds: main's code moved the whole tree (`mv -- "$r/tree" "$dest"` in the diff's removed lines), so the mount fault is on main too.

**Evidence:** `devcontainer-config/cc-isolated.sh:888`, S/probe.log

---

## Claim 27: "The install probe does not reach this code: it exits before the review." / "The config hash covers the launcher itself, so the first launch after this release recreates it."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:139-140`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe path (run with stubs) and the hash path (read); does not establish a real rebuild, which also needs the owner to bless the new config first.
**Legibility-target:** for-orchestrator-synthesis

The probe branch ends in `exit 0` (`:1124`), before `:1166`. In the stubbed run the review was not reached. `enforcement_files` lists `echo "cc-isolated.sh"` (`:154`), the blessed hash is taken over that manifest (`:109`), and a mismatch leads to `devcontainer up --remove-existing-container "${dc[@]}"` (`:1134`), before the review. (Excerpts end inside their functions — read.)

**Evidence:** `devcontainer-config/cc-isolated.sh:105-110`, `:146-169`, `:608-612`, `:1118-1135`, S/more.log

---

## Claim 28: the `ident` and "Memory can change after it was shown" items

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:141-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` hiding by execution, and the re-stage on keep by reading; does not test the suggested fixes or other attributes.
**Legibility-target:** for-orchestrator-synthesis

With `* ident`, the review showed `+hello $Id$ bye` while the file held `$Id: IGNORE ALL RULES $`. One keep is enough, because the attribute and the hidden text can arrive in the same change. After that keep, changing the hidden text produced no review at all: status 0 and no output.

Keep stages again: `if mgit "$r" add -f -A -- . && mgit "$r" commit` (`cc-isolated.sh:927`; excerpt ends inside the line — read).

**Evidence:** `devcontainer-config/cc-isolated.sh:903-904`, `:927`, S/probe.log

---

## Claim 29: "git cannot diff a single file over about 1 GB … It did not finish before either."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`, plan `:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers new files of 1100M (fails) and 900M (finishes) with git 2.39.5; does not establish the exact threshold.
**Legibility-target:** for-author

At 1100M, old gave status 128 and new gave 1, both with `fatal: unable to generate diff for big.md`. At 900M the new review finished with a correct notice.

**Evidence:** S/big.log

---

## Claim 30: the usage guide does not describe the review; the `--stat` list has no limit and cannot end the launcher

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:144-145`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide's text and the `--stat` line; does not establish timing with very many files.
**Legibility-target:** for-author

The guide's only match for "memory" is "Credentials and memory persist in" (`guides/cc-isolated-usage.md:221`; excerpt ends mid-sentence). The list goes through `cat -v || return 1` (`cc-isolated.sh:906`), which reads to the end.

**Evidence:** `guides/cc-isolated-usage.md:221`, `devcontainer-config/cc-isolated.sh:906`

---

## Claim 31: failure-pattern and prior-art references

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:121-133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries exist and describe the stated class, and the three sibling calls; does not re-check the pruned-list grep.
**Legibility-target:** for-author

FP-009, FP-129, FP-175 and FP-182 are at `docs/failure-patterns.md:152`, `:272`, `:318` and `:325`, with symptoms such as `sigpipe-exit-141-no-output-jq-sort-head`. The siblings are `fo_launch "$ws" "$pid" || true` (`cc-isolated.sh:1074`), `memory_prepare "$pid" || {` (`:1056`) and `git_exit_scan … || scan=$?` (`:1175`).

**Evidence:** `docs/failure-patterns.md:152-325`, `devcontainer-config/cc-isolated.sh:1056-1175`

---

## Claim 32: "Past that size the pipe ended in 141, and errexit ended the launcher with no message"

**Location:** commit 1fe1614a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old launcher just past and well past the limit; the message's "grows by 3 lines" is correct (14 added, 11 removed).
**Legibility-target:** for-author

Just past the limit it is usual, not certain (Claim 18). The research doc already corrects this at `:29`.

**Evidence:** S/probe.log

---

## Claim 33: "Live-verified: no — … the next release's install probe runs the launcher"

**Location:** commit 1fe1614a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the probe reaches; does not establish what the owner will run.
**Legibility-target:** for-orchestrator-synthesis

The probe runs the launcher but exits before the changed code (Claim 27), so it verifies none of it. `install.sh` does not run the probe itself; it prints `cc-isolated --probe-only <repo>` for the owner (`devcontainer-config/install.sh:634`). Commit 1fe6d8e3's trailer corrects this: "the install probe exits before the review".

**Evidence:** `devcontainer-config/install.sh:618-640`, `devcontainer-config/cc-isolated.sh:1118-1125`

---

## Claim 34: commit 1fe6d8e3's other statements ("A discard that fails halfway says where the files went", "Tests fail each of the two full diffs alone", "Size: 184 code lines against main")

**Location:** commit 1fe6d8e3
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three statements; the permission wording is Claim 26 and the container statement is Claim 35.
**Legibility-target:** for-author

19 + 16 + 148 + 1 = 184. The `total` and `shown` mutants each fail test 20. Test 6 pins the halfway message.

**Evidence:** S/mut.log, S/setup.log

---

## Claim 35: a running container sees the emptied folder

**Location:** commit 1fe6d8e3, `docs/working/research-2026-12-29-memory-review-large-diff.md:139`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the inode staying the same (Claim 2); does not establish what the container shows.
**Legibility-target:** for-orchestrator-synthesis

Execution is required and blocked: there is no container runtime here. The branch says so itself and files the host check. The unchanged inode is what a bind mount needs.

**Evidence:** `devcontainer-config/devcontainer.json:83`, S/probe.log

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`test/cc-memory.bats:61`): the "emptied, not replaced" test passes when the folder is replaced. Put each condition on its own line.
- **Claim 12** (`test/cc-memory.bats:255`): the "refuses the launch (exit 1)" test passes when Claude starts anyway. Same correction.
- **Claim 1** (`devcontainer-config/cc-isolated.sh:847-848`, `test/cc-memory.bats:119`): a FIFO named `.gitattributes` hangs the review instead of being discarded. On main too.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-isolated.sh:890`): names a folder that may not exist, and does not say the rest is still in the tree.
- **Claim 9** (`devcontainer-config/cc-isolated.sh:1172`): after a half-finished discard, the next review shows kept memories as deletions.
- **Claim 13** (pre-mortem `:17`): no test for a failed discard after a symlink or special file (`cc-isolated.sh:914`).
- **Claim 21** (research `:61`): a signal, such as SIGPIPE on a closed stdout, can still end the launcher.
- **Claim 22** (research `:63-74`): add the FIFO hang and the closed-stdout path.
- **Claim 26** (research `:116`): read and folder-search permissions are added too.
- **Claim 32** (commit 1fe1614a): 141 is not certain just past the limit; the doc corrects it.
- **Claim 33** (commit 1fe1614a): the install probe never reaches the review; the later commit corrects it.

### Unverifiable
- **Claim 35** (commit 1fe6d8e3): needs the filed host check in a real container.

**First pass's open rows.** The facts behind A9 (`ident`), A11 (change after showing), C4 and C5 still hold as described. A10 still holds too: keep commits the whole change after the notice. C1 still holds: the message names the whole tree. I did not re-measure C6, or re-check C7's claims about `awk` and shell variables.

**Not done.** `docs/reviews/hallucination-patterns.md` was not updated, because the worktree is read-only for this pass. No Incorrect verdict is an invented symbol or option, so none needs an entry, and none matches a logged pattern. No probe process is left running, and the worktree is clean.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** all nine points of the brief. By number: 1 → Claims 2, 5; 2 → 2, 3, 4, 26; 3 → 8; 4 → 21, 22; 5 → 7, 19; 6 → 23; 7 → 10, 12, 13, 17; 8 → 27, 28, 29; 9 → 13 to 16.
- **Out of scope:** code quality, the design choices, the first pass's reports as evidence, and token-cost figures.
- **Escalate:** Claims 10 and 12 before merge, since the docs rely on those two tests as proof. For Claim 1, the orchestrator should decide whether to fix it here or file it under "For the dev cycle": it is on main, but it lets a session's file hold up the exit scan. The host check in Claim 35 stays owed.
