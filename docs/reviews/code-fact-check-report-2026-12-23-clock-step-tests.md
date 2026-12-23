# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests (branch fix/clock-step-tests)
**Scope:** main...HEAD at d73da547: changed comments, the research doc, the commit messages
**Checked:** 2026-12-23 (16:24 to 16:35 UTC)
**Commit:** d73da547
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 25 (claim 22 is split in two)
**Summary:** 21 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim is wrong in a way that would mislead someone changing these tests. The four "mostly accurate" ones are wording. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none qualifies for a new entry.

**Provenance.**
- `S` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests`. My runs are under `S/fc1`, in scratch clones of HEAD (`S/fc1/nt`, `S/fc1/k/nt2`).
- "Author's run" means I read the author's script and its captured output and did not re-run it.
- Where I say "output not saved", my command printed to the terminal only, and the relevant part is quoted here.
- git is 2.39.5 and bats is 1.8.2.

---

## Claim 1: "bats times each test with `date` from `PATH`, so a `date` stub must not be on the test's own `PATH`" (also the `stub_date` comment: "bats times each test with `date` too")

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:109`, `test/install-host.bats:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats 1.8.2 as installed; does not establish other bats versions.
**Legibility-target:** for-author

`/usr/libexec/bats-core/bats-exec-test:284` reads `ms_since_epoch=$(date +%s%N)`. It is called at `:316` (`BATS_TEST_START_TIME=$(get_mills_since_epoch)`) and at `:135`. The stub refuses `+%s%N`, because its `case` allows only two argument lists (claim 18).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:135`, `/usr/libexec/bats-core/bats-exec-test:282-292`, `/usr/libexec/bats-core/bats-exec-test:316`

---

## Claim 2: "All five now pass when the clock steps back 2 s, and so do nine more tests that had the fifth one's fault... the second `cc-first-open` test, turned out to need a step of 3 s to fail, not 2."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count (ten failing old tests, the fifth among them, so nine more) and the steps as injected; does not establish that a real clock step was observed being survived.
**Legibility-target:** for-author

The `old-*.tap` files hold exactly ten `not ok` lines: check 4, merge 3, orchestrator 1, read 1, live-verify 1. Claims 4 to 8 give the rest.

- Author's run: `S/coarse.sh old ...`, cwd `S/oldtree`, about 16:08 UTC. bats exit codes were not recorded.
- "Only files under `test/` changed" leaves out the research doc itself. Line 107 of the doc states it correctly.

**Evidence:** `S/old-*.tap`, `S/sweep.out`, `S/ih20.out`, `S/orch.out`

---

## Claim 3: "the edits change the file's size, and `commit_all` makes git read every tracked file"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:17`; the same claim is in commit ceb1a6df ("the release-paste test's edits ... change the size") and at doc line 62 ("The fifth test has both")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which edits in the release-paste test change size; does not establish any failure from the one that does not.
**Legibility-target:** for-author

The two gate-code edits now change size: `echo bb > "${p}x"` (`test/scripts/build-loop-orchestrator.bats:724`) and `echo bb > scripts/lib/x` (`:769`).

A third edit in the same test is still equal in size. `echo d > docs/d.md; commit_all gate` is followed by `echo e > docs/d.md; commit_all land`. The author's log of the old version shows git missing it: `build-loop-orchestrator.bats | 33 | docs/d.md | commit -q --allow-empty -m land`. Only the `commit_all` change covers that edit.

It is harmless. The author's run "old fixture with only the new sizes, stepped" passed. The precise wording is "the two gate-code edits change the file's size".

- Author's run: `S/orch.sh`, about 16:11 UTC, output in `S/orch.out`. Exit codes were not recorded.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:717`, `test/scripts/build-loop-orchestrator.bats:724`, `test/scripts/build-loop-orchestrator.bats:769`, `S/miss-old.log`, `S/orch.out`

---

## Claim 4: T8 and T38 rows: old T8 fails and new passes; old T38 "fails 5 of 20", new "passes 20 of 20"; "T38 also gained a check that each backup's stamp holds the stub's time"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:19`, `docs/working/research-2026-12-23-clock-step-tests.md:27-28`, `docs/working/research-2026-12-23-clock-step-tests.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two injected steps; does not establish the failure rate on another machine or load.
**Legibility-target:** for-author

`S/ih20.out` has 5 `not ok` and 15 `ok` for old T38, 20 `ok` for new, one `not ok` for old T8 and one `ok` for new. The assertions quoted in the doc match. The explanation about 2 s spacing fits the integer epoch in `installed_epoch=%s` and its numeric sort.

- Author's run: `S/ih20.sh`, about 16:11 to 16:15 UTC. Exit codes were not recorded.
- I also ran the new T38 on the true clock at about 16:28 UTC, cwd `S/fc1/k/nt2`: `ok 1 T38` (output not saved).

**Evidence:** `S/ih20.out`, `S/ih20.sh`, `test/install-host.bats:797-802`, `devcontainer-config/install.sh:1234`, `devcontainer-config/install.sh:1249`

---

## Claim 5: `cc-first-open` rows, and "cannot fail on one 2 s step... 4 s have passed by the last check, and 4 less 2 is still over the 1 s limit... a 3 s step does that"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:29-31`, `docs/working/research-2026-12-23-clock-step-tests.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one step back of 2 s or 3 s at checks 1 to 5; does not establish behaviour under several steps in one launch.
**Legibility-target:** for-author

`S/sweep.out`:
- First test, old: fails for "check 2, 2 s back, once".
- Second test, old: `ok` for every 2 s case, and `not ok` for "check 1, 3 s back, stay".
- Both tests, new: `ok` in all 20 lines.

I traced the second test with every check forced to miss. The first launch makes 4 checks and the second makes 6, and 4 s have passed at the last check of each. The sweep stops at check 5, so it does not try the second launch's sixth check. The arithmetic covers that one, since 4 − 2 = 2 is over 1.

A 3 s step fails the second test only if it lasts. The "once" cases at 3 s pass. The doc's row says "from the first check on", which is right.

- My run: `bats -f 'deadline holds' test/cc-first-open.bats` with a tracing `fo_due`, cwd `S/fc1/nt`, about 16:31 UTC, bats reported `ok 1`. Trace in `S/fc1/trc2.txt`. Its "over by" label really means seconds elapsed.
- Author's run: `S/sweep.sh`, about 15:53 UTC.

**Evidence:** `S/sweep.out`, `S/fc1/trc2.txt`, `devcontainer-config/cc-first-open.sh:215`, `devcontainer-config/cc-first-open.sh:274`

---

## Claim 6: release-paste row: old "fails at line 725; with that loop taken out, fails at the later edit: `gate code after M: installed when folded at 232 columns and typed`"; new passes

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:32`, `docs/working/research-2026-12-23-clock-step-tests.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the held stepped state shown to git; does not establish that this caused the original health-run failure, which the doc itself calls an inference.
**Legibility-target:** for-author

`S/orch.out` holds both failures with that line number and that message, and "new, stepped: ok 1".

- I re-ran the new version under the final shim at 16:29 UTC, cwd `S/fc1/k/nt2`: `PATH=S/shim:$PATH bats -f "step 0.1's release paste" test/scripts/build-loop-orchestrator.bats` gave `ok 1` (output not saved).

**Evidence:** `S/orch.out`, `S/orch.sh`, `S/coarse.c`

---

## Claim 7: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds. It re-reads a file only when the file's time is not older than the index's own." and the printed proof

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:40-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 as installed, with default `core.checkStat` and `core.trustctime`; does not establish builds that compare nanoseconds.
**Legibility-target:** for-author

I reproduced it with real file times. The index recorded `mtime: 1798043051:22840491`. The rewritten file's time was `08:24:11.037300695`, the same second with different nanoseconds. The old `commit_all` then gave `old: committed x = a (empty commit)`, and the new one gave `all: committed x = b`.

- My run: `bash g.sh $PWD`, cwd `S/fc1`, 16:24 UTC. The pipeline's exit code was not recorded separately.

**Evidence:** `S/fc1/g.out`, `S/fc1/g.sh`, `S/real.sh`

---

## Claim 8: "Over the eight suites that use the fixture (279 tests), ten of the old versions failed; of the new ones, none did", with the suite table

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:50-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all eight suites under the held state; does not establish the 69 other orchestrator tests under the final build of the probe, only under an earlier one.
**Legibility-target:** for-orchestrator-synthesis

- The plan lines sum to 100+15+19+9+24+70+21+21 = 279. The failing numbers match the table exactly.
- The new versions' clean result comes from two rounds. `c3-*` (check, dispatch, free, merge) used the final `coarse.so`, built at 08:05. `c2-*` covers the other four and ran before that rebuild.
- In `c2`, five filter-driver tests failed: check 55 and 56, free 2, merge 2 and 3. All five pass in `c3`, after `coarse.c` was changed. The doc does not mention this.
- I closed most of the gap by running the final shim on HEAD: read 21/21, health-prep 9/9, live-verify 21/21, and the fifth test (claim 6).
- The probe's description (one fixed time, a later index, files set before 2010 exempt) matches `coarse.c`: `if(s->st_mtim.tv_sec<1262304000L)` is 2010-01-01.
- `build-loop-dispatch.bats` 12 passes in old and new. It does `git add -f .worktrees/t; echo u > ...` at `test/scripts/build-loop-dispatch.bats:295`, and the log shows git missing it.
- My run: `PATH=S/shim:$PATH bats test/scripts/<suite>.bats`, cwd `S/fc1/k/nt2`, about 16:28 UTC. Exit codes were not recorded.

**Evidence:** `S/old-*.tap`, `S/c2-*.tap`, `S/c3-*.tap`, `S/miss-old.log`, `S/fc1/k/build-loop-read.tap`, `S/fc1/k/build-loop-health-prep.tap`, `S/fc1/k/live-verify-trailer-scan.tap`

---

## Claim 9: the mutation table

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:68-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed mutants, old and new; does not establish detection of any unlisted fault.
**Legibility-target:** for-author

Every `install-host` and `cc-first-open` row matches `S/mut2.out`. The release-paste row matches the "MUTANT" lines in `S/orch.out`.

- "MUTANT NOT APPLIED T38 prune newest" in that file is a dead entry. The next line, "T38 newest pruned", is the real one.
- I found no saved output for the `build-loop-check.bats` 10 row, so I reproduced it. I made the main-walk cache ignore its key (`-n "$IMPORTED_MAIN_DONE"` in place of the comparison at `scripts/lib/dev-cycle-read.sh:963`). Old and new text both gave `not ok 1`, printing `c: -` only.
- My run: `bats -f 'each walk caches'`, cwd `S/fc1/nt`, about 16:27 UTC, output not saved.

**Evidence:** `S/mut2.out`, `S/mut.sh`, `S/orch.out`, `scripts/lib/dev-cycle-read.sh:961-968`

---

## Claim 10: "A first draft... moved the clock 100 s instead of 2. It passed with the limit fixed at 60 s, which the old test caught"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the draft's result; does not establish the 100 s figure, since the draft's text was not kept.
**Legibility-target:** for-author

`S/mut.out` and `S/mut2.out` differ in one line: `fo limit ignored | ncfo` was `ok 1 ... ok 2` in the draft and is `not ok` for both now.

- Author's run: `S/mut.sh`, about 15:50 UTC.

**Evidence:** `S/mut.out`, `S/mut2.out`

---

## Claim 11: "Neither version catches the removal of one of the three deadline checks inside the loops, because the final check reports the overrun anyway"; also "have no test that fails when one is removed"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:80`, `docs/working/research-2026-12-23-clock-step-tests.md:146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removing each check singly, against all 27 tests of `cc-first-open.bats`; does not establish removing two or three together, or tests in other files.
**Legibility-target:** for-orchestrator-synthesis

The author tested only the two deadline tests. I ran the whole file with each check removed in turn, and got 27 of 27 passing for the file loop, the record loop and the named loop.

The mechanism holds. `fo_due || true` at `devcontainer-config/cc-first-open.sh:317` sets `FO_ERR` whenever `SECONDS` is past `FO_END`.

- My run: `bats test/cc-first-open.bats` per mutant, cwd `S/fc1/nt`, about 16:25 UTC. Exit codes were not recorded.

**Evidence:** `S/fc1/loop-0.tap`, `S/fc1/loop-1.tap`, `S/fc1/loop-2.tap`, `S/fc1/loop-3.tap`, `S/mut2.out`, `devcontainer-config/cc-first-open.sh:160`, `devcontainer-config/cc-first-open.sh:277`, `devcontainer-config/cc-first-open.sh:312`, `devcontainer-config/cc-first-open.sh:317`

---

## Claim 12: "By `CLOCK_MONOTONIC_RAW`, which no step moves", and the times table

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:88-97`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures against the saved timings; does not establish that they would repeat.
**Legibility-target:** for-author

Every figure matches the saved files. The heading sentence covers only the two whole-file rows. The T8 and T38 rows are, as labelled, "as bats timed it", and bats uses `date`, which a step does move (claim 1). The precise version says the first two rows are by `CLOCK_MONOTONIC_RAW` and the last two by bats' wall clock.

- "about 5 s faster together" holds against the load-2 run: 8.1 s to 3.2 s. Against the load-9 run it is 6.4 s.
- "other tests in it varied by as much" holds. Without T8 and T38, the rest took a net 4.7 s longer in the after run.
- Author's run: `S/before.sh`, `S/before2.sh`, `steady.py`, all rc 0.

**Evidence:** `S/times-before.txt`, `S/times-before2.txt`, `S/times-after.txt`, `S/ih-before.tap`, `S/ih-before2.tap`, `S/ih-after.tap`, `S/steady.py`

---

## Claim 13: "What exists": `install.sh` calls `date` twice, prunes by that epoch and never prunes its own backup; `fo_due` is in each of three loops and once at the end; `commit_all` uses `--allow-empty`

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:101-103`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers calls in `install.sh`'s own text; does not establish calls inside programs it starts, though claim 18's log showed none in T38.
**Legibility-target:** for-author

The two calls are `stamp="$(date -u +%Y%m%dT%H%M%SZ)"` (`devcontainer-config/install.sh:1155`) and `"$(date -u +%s)" > "$backup/.install-stamp"` (`:1234`). The run's own backup is skipped by `if [ "$d" = "$backup" ] || ...; then continue; fi` (`:1244`). The `fo_due` calls are at lines 160, 277, 312 and 317 of `cc-first-open.sh`.

**Evidence:** `devcontainer-config/install.sh:1155`, `devcontainer-config/install.sh:1234-1249`, `devcontainer-config/cc-first-open.sh:160`, `devcontainer-config/cc-first-open.sh:317`, `test/lib/build-loop-fixtures.bash:32`

---

## Claim 14: "No file outside `test/` and this branch's own two documents changes"; "No test got a sleep"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:97`, `docs/working/research-2026-12-23-clock-step-tests.md:107`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff at d73da547; does not establish the merge commit, which should also close the brief.
**Legibility-target:** for-automated-gate

The diff touches the research doc and five files under `test/`. The brief is not changed yet. The diff only removes sleeps (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `git diff --stat main...HEAD`

---

## Claim 15: "T41 in the same file already writes backup stamps with fixed times"; FP-174 and FP-175 "are flakes under load, fixed in the code that raced. Neither is about a clock"; the plan's "all eight suites pass"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:114`, `docs/working/research-2026-12-23-clock-step-tests.md:118`, `docs/working/research-2026-12-23-clock-step-tests.md:122-123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the references and the author's true-clock suite runs; does not establish a full `scripts/health-check.sh` run, for which I saw no output.
**Legibility-target:** for-orchestrator-synthesis

- T41 writes `installed_epoch=4102444900` and two more (`test/install-host.bats:829-831`).
- The quoted grep returns exactly FP-174 and FP-175, "gate-flakes-under-parallel-load" and "flake-under-load".
- `r1-*` and `r2-*` show all 279 tests `ok` on the true clock. They ran at 08:00 and 08:10, after the fixture's last edit at 07:59:54.

**Evidence:** `test/install-host.bats:822-840`, `docs/failure-patterns.md:316-317`, `S/r1-*.tap`, `S/r2-*.tap`

---

## Claim 16: "SECONDS as a plain variable that moves only when slow adds the 2 s... The real one follows the wall clock, so 2 s of sleep reads as none when that clock steps back 2 s" (also "`unset SECONDS` for good ends its special meaning in that shell")

**Location:** `test/cc-first-open.bats:52-53`, `docs/working/research-2026-12-23-clock-step-tests.md:125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tests and all four launches; does not establish other tests in the file, which keep the real `SECONDS`.
**Legibility-target:** for-author

- My trace shows `declare -- SECONDS="0"` at the first launch, a plain variable without bash's integer attribute.
- `slow` runs in the test's own shell (`pid 2444208/2444208`, that is `$BASHPID/$$`), not in a subshell.
- The sourced `fo_due` saw the change: `slow -> 2`, then `due SECONDS=2 END=1 r=0`, that is, due. I saw that line in an earlier traced run, whose trace was then overwritten.
- `launch` is `fo_launch "$WS" pid123 > "$OUT"`, which starts no subshell. Re-sourcing the script mid-test does not reset the variable: the next launch reads `SECONDS="2"`.
- The wall-clock half is shown by the old test failing with a 2 s step at check 2 (claim 5). Because `SECONDS` counts whole seconds, such a sleep can also read as 1, which is still within the limit.
- My run: `bats -f 'past FO_TIMEOUT|deadline holds' test/cc-first-open.bats`, cwd `S/fc1/nt`, about 16:27 UTC, both `ok`.

**Evidence:** `S/fc1/trc.txt`, `S/sweep.out`, `devcontainer-config/cc-first-open.sh:215`, `devcontainer-config/cc-first-open.sh:274`

---

## Claim 17: "All that exists outside the destination is older than the stamp, and anything the install writes there is newer."

**Location:** `test/install-host.bats:298-300`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers paths under `$HOME`, by modification time; does not establish writes outside `$HOME` (`$S/tmp`, the repo), permission-only changes, or a write that sets a time before 2002.
**Legibility-target:** for-author

`find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -exec touch -h -d 2001-01-01 {} +` dates everything under `$HOME`, itself included. The final check searches the same tree. The old version had the same limits, so nothing was loosened. A file moved out of the destination with its time kept is now caught, where the old stamp would have been newer than it. Both leak mutants fail (claim 9).

- Author's run: `S/mut.sh`, about 15:57 UTC.

**Evidence:** `test/install-host.bats:296-309`, `S/mut2.out`

---

## Claim 18: "It answers the two calls install.sh makes and refuses any other"

**Location:** `test/install-host.bats:56-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub and every `date` call reaching it in T38; does not establish installs that take other paths.
**Legibility-target:** for-author

- With the stub logging, T38 made 4 calls of `-u +%Y%m%dT%H%M%SZ`, 4 of `-u +%s` and no other.
- Called directly, the stub printed `1700000100` and `20231114T221500Z`. It exited 2 with "date stub: unexpected call" for no arguments, `+%s`, `-u` and `-u +%s x`.
- The `PATH` prefix reaches only the installer. `run_pty` passes its arguments as one string to `script -c`, so `env 'PATH="$HOME/../clock:$PATH"'` is expanded there.
- My run: `bats -f '^T38 '` and a scratch test, cwd `S/fc1/k/nt2`, about 16:28 UTC, both `ok`, output not saved.

**Evidence:** `test/install-host.bats:60-65`, `test/install-host.bats:162-166`, `devcontainer-config/install.sh:1155`, `devcontainer-config/install.sh:1234`

---

## Claim 19: "each install 100 s after the last"; "The installer took its time from the stub: the prune orders by it."

**Location:** `test/install-host.bats:798`, `test/install-host.bats:801`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that some backup holds this install's epoch after each run; does not establish which directory holds it.
**Legibility-target:** for-author

`e="$(sed -n 's/^installed_epoch=...` feeds `sort ... -k1,1nr -k2,2r | tail -n +3` (`devcontainer-config/install.sh:1246-1249`). The epoch is the first sort key and the directory name only breaks ties. Each expected epoch is unique, so the `grep -qx` cannot match an earlier install's stamp.

- The mutants "epoch runs backwards" and "no stamp written" both fail at this new line in the author's run.

**Evidence:** `test/install-host.bats:795-808`, `devcontainer-config/install.sh:1234-1249`, `S/mut2.out`

---

## Claim 20: "--renormalize reads every tracked file again: add -A alone trusts the size and the time, in whole seconds, so when the clock steps back it can miss a file overwritten with text of the same size, and the commit would lack the edit."

**Location:** `test/lib/build-loop-fixtures.bash:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers regular files and symlinks, from the root or a subdirectory; does not establish gitlinks or files a sparse checkout leaves out, which I take `--renormalize` to skip (from knowledge of git, not tested).
**Legibility-target:** for-orchestrator-synthesis

The missed edit and its recovery are shown in claim 7. `--renormalize` changes no fixture's outcome that I could find:

- **Fixture commits compared:** I made `commit_all` record the staged tree before and after `--renormalize`. All 462 calls gave the same tree and none failed. That covers dispatch, free, health-prep, read and live-verify whole, plus 18 check tests and 5 merge tests picked for filters, links, submodules, CRLF, sparse checkouts and attributes. I did not compare the orchestrator suite or the other check and merge tests; the author's true-clock runs of them pass.
- **Same result, tested directly:** an empty tree, a symlink, a moved gitlink, a deleted file, a sparse checkout, and a run from a subdirectory (`:/` reaches the root).
- **Unreadable file:** both versions fail with rc 128 after a `chmod 000`, because the mode change alone makes `add -A` read the file.
- **Where the two do differ:** a file already committed with CRLF, then `* text=auto` added, is stored as LF only with `--renormalize`. A clean filter configured after the commit is applied to unchanged files only with `--renormalize`. No fixture I compared depends on either. A future test that sets up such a state and then calls `commit_all` would see it.
- My runs: `bash g.sh $PWD`, cwd `S/fc1`, 16:24 UTC. `bats` with the comparing fixture, cwd `S/fc1/nt`, about 16:32 UTC, rc 0 for the check and merge selections.

**Evidence:** `S/fc1/g.out`, `S/fc1/cmp.log`, `S/fc1/cmp2.log`, `S/fc1/cmp-check.tap`, `S/fc1/cmp-merge.tap`

---

## Claim 21: "an empty commit when nothing changed, so rewriting a file as it was still works" (also the doc's Invariants, line 108)

**Location:** `test/lib/build-loop-fixtures.bash:27-28`, `docs/working/research-2026-12-23-clock-step-tests.md:108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an identical rewrite and an empty tree; does not establish the CRLF and filter states named in claim 20.
**Legibility-target:** for-author

"rewrite as was" and "empty tree" both gave `rc 0` and `(empty commit)`.

- My run: as in claim 20, 16:24 UTC.

**Evidence:** `S/fc1/g.out`

---

## Claim 22a: "T93 did not fail in 20 runs with the clock alternating 2 s back every 1.5 s... with its output kept"; "one unexplained failure, then 44 clean runs across the two loops"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:84`, `docs/working/research-2026-12-23-clock-step-tests.md:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of clean runs; does not establish that all 44 ran under the stepping clock (8 of the earlier 24 used the true clock).
**Legibility-target:** for-author

There are 20 saved runs, each `ok 1 T93`. The earlier research says "It then passed 24 of 24 alone (8 each at the true clock, 1.5 s and 0.7 s)", and 24 + 20 = 44.

- Author's run: `S/t93.sh`, about 16:09 UTC.

**Evidence:** `S/t93/run1.tap` to `S/t93/run20.tap`, `S/t93.sh`, `S/step.c`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`

---

## Claim 22b: "at a load of 5 to 15"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:84`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the load figure; does not affect the 20 clean runs.
**Legibility-target:** for-author

`t93.sh` records no load average, and I found none in the saved output (paraphrased — no quote available because the claim covers absence of a record). The line is tagged [observed].

**Evidence:** `S/t93.sh`, `S/t93/run1.tap`

---

## Claim 23: commit df81cc6a: subject "hold the clock in four tests a 2 s step back can fail"; note "the second cc-first-open test cannot fail on a 2 s step, only on 3 s"

**Location:** commit df81cc6a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against claims 4, 5, 16 and 18; does not establish anything beyond them.
**Legibility-target:** for-author

The body and the note are right. The subject contradicts the note: a 2 s step can fail three of the four tests, and the fourth needs 3 s. "four tests a clock step back can fail" would be exact.

- Author's run: `S/sweep.sh`, as in claim 5.

**Evidence:** `S/sweep.out`

---

## Claim 24: commit ceb1a6df: "commit_all now rehashes every tracked file, which covers all eight suites that use it; the release-paste test's edits, and one direct git add, change the size"; "ten tests could fail this way...; two are in suites outside the brief's Paths"

**Location:** commit ceb1a6df
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against claims 3, 8 and 20; does not establish anything beyond them.
**Legibility-target:** for-author

Eight suites load the fixture, ten old tests failed, and read 6 and live-verify 9 are outside the brief's Paths. The one loose part is "the release-paste test's edits", which leaves out the equal-size `docs/d.md` edit (claim 3).

- Author's runs: as in claims 3 and 8.

**Evidence:** `S/old-*.tap`, `S/miss-old.log`, `test/scripts/build-loop-orchestrator.bats:717`

---

## Claim 25: "The earlier research said it fails 'when the step is put in by hand'"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation; does not establish what step size the earlier work used.
**Legibility-target:** for-author

The earlier doc's row reads "**Yes, rarely**. Fails when the step is put in by hand".

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md` (section 3, second row)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-23-clock-step-tests.md:17`): say "the two gate-code edits"; the `docs/d.md` edit in the same test is still equal in size and is covered only by `commit_all`.
- **Claim 12** (`docs/working/research-2026-12-23-clock-step-tests.md:88`): the T8 and T38 rows are bats' wall-clock times, not `CLOCK_MONOTONIC_RAW`.
- **Claim 23** (commit df81cc6a): the subject says a 2 s step can fail all four tests; its own note says one needs 3 s.
- **Claim 24** (commit ceb1a6df): the same loose wording as claim 3.

### Unverifiable
- **Claim 22b** (`docs/working/research-2026-12-23-clock-step-tests.md:84`): "a load of 5 to 15" has no saved record; drop it or mark it as read off the screen.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** all six listed items. (1) claims 7, 20, 21. (2) claim 16. (3) claims 1, 17, 18, 19. (4) claims 2 to 12, 22a, 22b. (5) claim 11, extended to the whole test file. (6) claims 23, 24.
- **Out of scope:** code quality, and whether the fixes are the right ones. I ran no whole check, merge or orchestrator suite, as instructed, and saw no output for the brief's `scripts/health-check.sh` and hermeticity-lint runs.
- **Escalate:** nothing blocks. For the orchestrator: the two commit-message points need a history rewrite to fix, so they may be better left as they are. The three doc points (claims 3, 12 and 22b) are one-line edits.
- **Cleanup:** none of my processes is running and the worktree is unchanged. One of my tracing probes looped, and I stopped it by PID.
