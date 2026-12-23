Commit: 8f3bd826

## Submitted Claims

**Repository:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests at 8f3bd826
**Scope:** claims 31 to 38 of submitted.txt; no others checked
**Checked:** 2026-12-23
**Total claims checked:** 10 (36 and 38 are each split in two)
**Summary:** 8 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable
**Main finding:** the research doc's "fail in most runs" for the old second test (claim 38b) did not reproduce: it failed 16 of 63 repeat runs.

**Provenance for every executed claim.**
- Working directory: `$SUB` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests/sub`. Everything ran in copies of 8f3bd826 there.
- Each script takes `$SUB` as its argument, and its log is under `$SUB/log/`. Per-run bats output is in the `.tap` files beside the logs.
- Exit codes are the scripts' own. They ran `bats -f` and logged each test's ok / not ok; they did not log bats' own exit code, except in `pin.out`.
- "Old" means the test file on main. "New" means the one at 8f3bd826. "T1" and "T2" are the first and second deadline tests.
- No matches with `docs/reviews/hallucination-patterns.md`.

---

## Claim 31: "The movement check in the first deadline test fails when the script's clock is stopped at source time, in fo_launch, or for the whole process."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/cc-first-open.bats:220-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `unset SECONDS; SECONDS=0` at the top of the sourced file and in `fo_launch`, `local SECONDS=0` in `fo_launch`, and a preload that freezes the wall clock for the whole bats process; does not establish detection of a clock stopped inside a function the test replaces (see 36b).

All four cases fail at `launch; [ -e "$TEST_TMPDIR/moved" ]` (`test/cc-first-open.bats:226`). The three script mutants took about 4.2 s each. T2 passes in all four, so T1 is the only cover.

**Evidence:** `test/cc-first-open.bats:215-232`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z to 17:29:01Z, `log/cfo.out`; `bash steps.sh $SUB`, exit 0, 17:29:59Z to 17:30:39Z, `log/freeze.tap`

---

## Claim 32: "A single step back of 1 to 3 s does not fail the first deadline test, and a 2 s step back during the wait ends the wait at the next poll."

**Submitted by:** security-reviewer, performance-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/cc-first-open.bats:220-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one step of 1, 2 or 3 s at 12 offsets from 0 to 1.3 s after the first launch, three runs each; does not establish repeated or forward steps, nor "at the next poll" for a 1 s step.

- 108 of 108 runs passed.
- Every 2 s step that landed after the wait had read its start value ended the wait at the next poll.
- A 1 s step that coincides with a tick can leave `SECONDS` unchanged, so the wait runs about 1 s longer and still passes. One run (`log/steps/1-.8-2.log`) needed 11 more polls. The test comment's "or at once on a step" (`test/cc-first-open.bats:219`) is therefore not exact for 1 s.

**Evidence:** `test/cc-first-open.bats:219-226`; `bash steps.sh $SUB`, exit 0, 17:29:59Z, `log/steps.out`, `log/steps/`; poll analysis: `bash seq.sh $SUB`, exit 0, 17:37:11Z, `log/seq.out`, and `bash last.sh $SUB`, exit 0, 17:40:19Z, `log/last.out`

---

## Claim 33: "The commit_all change does not hide the loss of the merge gate's filter-driver pin (fgit): with the pin removed, the filter tests fail under the new fixture."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/lib/build-loop-fixtures.bash:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removing the whole pin, over the tests matching "filter" in the check, dispatch, free and merge suites; does not establish that dropping one pinned key alone (say `process`) is caught.

The mutant replaced `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (last line of `fgit`, `scripts/build-loop.sh`) with `git "$@"`.

| | check | dispatch | free | merge |
|---|---|---|---|---|
| Pin intact, new fixture | 4 ok | 2 ok | 1 ok | 4 ok |
| Pin removed, new fixture | 3 fail | 1 fails | 1 fails | 1 fails |
| Pin removed, old fixture | same 3 | same 1 | same 1 | same 1 |

The tests that still pass without the pin are the same number under both fixtures.

**Evidence:** `scripts/build-loop.sh:1082-1112`, `test/lib/build-loop-fixtures.bash:27-34`; `bash pin.sh $SUB`, exit 0, 17:27:30Z to 17:27:45Z, `log/pin.out`

---

## Claim 34: "T8 still detects a write outside the destination."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/install-host.bats:296-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers new files and directories under `$HOME` outside `$CLAUDE_HOME_DIR`, including one given an old file time; does not establish detection of writes outside `$HOME`, or of an in-place overwrite that restores an old file time.

Old and new both fail on a file in `$HOME`, a directory under `.config`, a file under `.local/share`, and a new file back-dated to 2000 (its directory's time gives it away). Both pass on a file left in `$TMPDIR`, which sits outside `$HOME`; that limit is not new.

**Evidence:** `test/install-host.bats:296-309`; `bash ih.sh $SUB`, exit 0, 17:31:56Z to 17:34:45Z, `log/ih.out`

---

## Claim 35: "T38 is stricter about the installer's stamp than before: a constant stamp passes the old test and fails the new one."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/install-host.bats:794-809`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two constant stamps (1700000000 and 12345), one run each; does not establish that every wrong stamp is caught.

Both constants pass the old test. Both fail the new one at `grep -qx "installed_epoch=$((1700000000 + i * 100))"` (`test/install-host.bats:802`).

**Evidence:** `test/install-host.bats:794-809`, `devcontainer-config/install.sh:1234-1249`; `bash ih.sh $SUB`, exit 0, 17:31:56Z, `log/ih.out`

---

## Claim 36a: "It starts at 100, so that a script that sets it back to 0 misses the overrun and fails the test." (reset in fo_jq or fo_cmd)

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `unset SECONDS; SECONDS=0` and `SECONDS=0` at the top of the real `fo_jq` and of the real `fo_cmd`; does not establish resets elsewhere (36b).

All four mutants fail T2 and pass T1. The two plain resets failed T2 in 5 of 5 repeat runs each. With the 078a0b9a test file, which started the clock at 0, the `fo_jq` reset passes both tests, so starting at 100 is what catches it.

**Evidence:** `test/cc-first-open.bats:52-56`, `test/cc-first-open.bats:234-248`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; `bash rep.sh $SUB`, exit 0, 17:30:39Z, `log/rep.out`; `bash last.sh $SUB`, exit 0, 17:40:19Z, `log/last.out`

---

## Claim 36b: the same comment, read for any script that resets the clock (fo_tree included)

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resets in `fo_tree`, in `fo_rec` and at the end of the file loop, and a clock frozen at its current value in `fo_jq`; does not establish other places or forms.

The comment needs a qualifier: the reset must sit in code these two tests run, after the deadline is set.

- **`fo_tree`: not caught.** Both reset forms pass both new tests. A trace shows neither deadline test calls `fo_tree` (0 calls; a control test made 6). The old tests pass too, so nothing was lost.
- **`fo_rec` and end of the file loop: caught** by at least one of the two tests.
- **A nearby form the old test caught and the new ones do not:** `local z=$SECONDS; unset SECONDS; SECONDS=$z` in `fo_jq`, which stops the clock without setting it to 0. It failed old T2 and passes both new tests (one run each). The comment does not claim to cover it.

**Evidence:** `test/cc-first-open.bats:52-56`, `test/cc-first-open.bats:215-248`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; inline trace of `fo_tree` (`bats -f 'FO_TIMEOUT|deadline' tr/test/n.bats`, all tests ok), 17:40:29Z, `log/tree.out`

---

## Claim 37: "seen in the first file: no second wait", and the early return cannot let a stopped clock pass

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers clocks already stopped when the first file is read; does not establish detection of a clock that runs for the first file and stops later.

The return needs the marker: `[ ! -e "$TEST_TMPDIR/moved" ] || return 0` (`:221`). Only `: > "$TEST_TMPDIR/moved"` (`:224`) makes it, after the loop has seen `SECONDS` change, and `TEST_TMPDIR` is new for each test (`TEST_TMPDIR=$(mktemp -d)`, `:13`). With a stopped clock the first file's read returns 1 after 40 polls and no marker exists. All seven stopped clocks tried (claims 31 and 38a) fail with the early return in place.

**Evidence:** `test/cc-first-open.bats:13`, `test/cc-first-open.bats:215-232`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; `log/freeze.tap`

---

## Claim 38a: the research doc's section 4 table, its two paragraphs on the review's findings, and the last paragraph of section 6, except the phrase in 38b

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:64-83`, `docs/working/research-2026-12-23-clock-step-tests.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every table row, re-run old against new, and the times as the author's logs record them; does not establish the times by a new measurement, and the table results rest on one run each.

- **Table:** every other cell reproduced, including the release paste and the `build-loop-check.bats` 10 cache mutant.
- **Dropped draft:** moving the clock 100 s passes with the limit fixed at 60 s, as the doc says.
- **Review paragraphs:** the first new tests (df81cc6a) pass with a still clock. At HEAD, T1 catches it in all three ways after about 4.2 s, old T2 caught it, and new T2 does not.
- **"Neither version catches"** the removal of one loop check: confirmed for all three.
- **Section 6:** `times-after4.txt` records "16.8s load before (3.02490234375". T8 and T38 together went from 8.1 s to 3.2 s at like load, which is "about 5 s". Intact T1 took 0.5 to 1.3 s in full, which fits a wait of up to about 1 s.
- **"A step back counts as a move"** has the 1 s exception in claim 32; "a step cannot fail it" held in all 108 runs.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:64-100`; `log/cfo.out`, `log/ih.out`, `log/rep.out`, `log/last.out` (commands above); `bash orch2.sh $SUB`, exit 0, 17:31:56Z, `log/orch2.out`; `bash c10.sh $SUB`, 17:39:56Z, exit code not recorded, `log/c10.out`; author's `times-after4.txt` and `mut3.out` in the scratch parent

---

## Claim 38b: "the clock unset, or set back to 0, inside the function that reads a settings file | fail; fail in most runs" (the old test's "in most runs")

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:75`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how often old T2 fails with `SECONDS=0` at the top of `fo_jq`, on this machine at loads from about 2 to 28; does not affect the row's other cells, which reproduced (old fails when unset; new fails both).

Old T2 failed in a minority of runs:

| Batch | Failed | Load |
|---|---|---|
| Five at a time | 5 of 24 | not logged |
| One at a time | 3 of 15 | 7 to 25 |
| One at a time | 8 of 24 | 2 to 7 |
| **Total** | **16 of 63** | |

- A 16th run in the second batch printed no result and is not counted.
- The author's `mut3.out` holds one run of this case, a failure. I found no log of repeated runs.
- The outcome depends on where the test starts within a clock second, so another machine may give another rate.
- Supported wording: "fail; fail in some runs (about 1 in 4)".
- The end of line 81, "the second test fails, as the old one did", has the same problem for a plain reset: the old one did so only sometimes. The new test failed every time, so the branch's result is stronger than the doc says.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:75`, `docs/working/research-2026-12-23-clock-step-tests.md:81`; `bash rep.sh $SUB`, exit 0, 17:30:39Z, `log/rep.out`; inline loop of the same test, `log/rep-seq.res` (no timestamp or exit code recorded); `bash seq.sh $SUB`, exit 0, 17:37:11Z to 17:39:56Z, `log/seq.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 38b** (`docs/working/research-2026-12-23-clock-step-tests.md:75`): the old test failed 16 of 63 runs, not most. Change to "in some runs", and soften "as the old one did" on line 81.

### Mostly Accurate
- **Claim 36b** (`test/cc-first-open.bats:54`): add that the reset must be in code these tests run after the deadline is set. A reset in `fo_tree` passes, as it did before.

## Goal-Alignment Note
- **Success criterion:** "a "## Submitted Claims" section in the code-fact-check format, one verdict per listed claim with its verification mode, scope and submitter, returned as your final message."
- **Answered:** all of 31 to 38.
- **Out of scope:** any other claim, and whether the 36b gaps are worth closing.
- **Escalate:** nothing blocking. For the author: 38b is a doc wording fix. The frozen-in-place clock in `fo_jq` (36b) is the one fault I found that the old tests caught and the new ones miss.
- **Cleanup:** I did not change the worktree. The modified and untracked `docs/reviews/` files in it were there before I started. None of my probes is still running.
