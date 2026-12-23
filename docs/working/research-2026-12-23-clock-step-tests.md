# Research: steadying the five tests a clock step back can fail

**All five now pass when the clock steps back 2 s, and so do nine more tests that had the fifth one's fault.** Outside `docs/`, only files under `test/` changed. One of the five, the second `cc-first-open` test, turned out to need a step of 3 s to fail, not 2.

- **Goal**: Make the five tests the brief names pass when the wall clock steps back about 2 s, without loosening what they check.
- **Problem framing**: the tests compare two readings of a clock that can go back. Considered and discarded: "the scripts under test should tolerate a clock that goes back"; on a real launch or install the effect is harmless, and the brief rules script changes out.
- **Project state**: this branch delivers the five fixes and the same-shape sweep · follows the health-run-cost work · not blocked (cite: docs/working/research-2026-12-23-health-suite-cost-and-clock.md)
- **Task status**: complete

## 1. What changed

| Test | What moved under it | Now |
|---|---|---|
| `install-host.bats` T8 | the stamp's file time against the home directory's | both get fixed times (2001 and 2002), so any write by the install is newer than the stamp |
| `install-host.bats` T38 | the time each of four installs writes | a strict `date` stub, on the installer's `PATH` only, gives each install a time 100 s after the last |
| `cc-first-open.bats`, two deadline tests | bash's `SECONDS`, across a real 2 s sleep | `SECONDS` is made a plain variable that only the slow stand-in moves, by 2 s |
| `build-loop-orchestrator.bats`, the release paste | the time git compares to spot an edit | the two edits to gate code change the file's size, and `commit_all` makes git read every tracked file |

T38 also gained a check that each backup's stamp holds the stub's time.

## 2. Old and new under the same step

[observed] for every row.

| Test | The step | Old | New |
|---|---|---|---|
| T8 | the stamp's file time set 2 s back | fails: `[ -z "$(find "$HOME" ... -newer "$S/stamp" -print)" ]' failed` | passes |
| T38 | from install 2 on, every program reads the clock 2 s behind | fails 5 of 20: `[ -z "$(find ... -type l)" ]' failed` | passes 20 of 20 |
| "reading the matched files past FO_TIMEOUT..." | the clock 2 s behind at the second deadline check only | fails: `grep -q 'check incomplete: ...' failed` | passes |
| "the deadline holds inside one file's records..." | 2 s behind, at any one of checks 1 to 5, or from it on | **passes** | passes |
| the same | 3 s behind from the first check on | fails: the same `grep` | passes |
| the release paste | git shown the stepped state throughout (below) | fails at line 725; with that loop taken out, fails at the later edit: `gate code after M: installed when folded at 232 columns and typed` | passes |

T38's old version fails only by chance because its installs are about 2 s apart: a 2 s step reorders them only when they are closer than that.

The second `cc-first-open` test cannot fail on one 2 s step. When a check misses the overrun, the test goes on to its second slow call, so 4 s have passed by the last check, and 4 less 2 is still over the 1 s limit. The earlier research said it fails "when the step is put in by hand"; a 3 s step does that. It is changed all the same: it had the same shape, and it no longer sleeps.

## 3. The fifth test: what git misses

**The cycle's explanation holds.** `git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds. It re-reads a file only when the file's time is not older than the index's own. Shown with real file times and no preload, with the index's time set 2 s ahead, as a write made before the step leaves it: [observed]

```
a -> b: git add -A staged: nothing
   then --renormalize staged: x
a -> bb: git add -A staged: x
```

The failure in the health run itself was not caught in the act, so that it was this one is still an inference, now with the mechanism shown and the same wrong install produced by it.

**The sweep.** A `git` first on `PATH` loaded a library that gave every file in the work tree one fixed time and the index a later one, unless a test had set the file's time to before 2010. That holds the stepped state for the whole run. A second script logged each file whose content differed from the index though size and inode matched. Over the eight suites that use the fixture (279 tests), ten of the old versions failed; of the new ones, none did.

| Suite | Tests that failed (number in the file) | In the brief's Paths? |
|---|---|---|
| `build-loop-check.bats` | 10, 44, 45, 69 | yes |
| `build-loop-merge.bats` | 16, 17, 23 | yes |
| `build-loop-orchestrator.bats` | 33, the fifth test | yes |
| `build-loop-read.bats` | 6 | no |
| `live-verify-trailer-scan.bats` | 9 | no |

The last two needed no edit of their own: they commit through `commit_all`. `build-loop-dispatch.bats` 12 also overwrites a file with text of equal size after a direct `git add`; git misses it, but the test passes either way. No test outside the paths is left failing. One edit in `build-loop-check.bats` 10 stages with its own `git add`, so its text got longer.

**Choice.** Two ways were viable, so divergent design was not run: change the size at each edit, or make `commit_all` read every file. The second was taken for the shared case because it also covers suites this branch may not edit and tests not written yet. The fifth test's two edits to gate code have both, as the brief asks. Its edit to `docs/d.md` is still equal in size and relies on `commit_all`; the test passed when git missed it.

## 4. Each new version still fails when the behaviour is broken

In scratch copies, old and new versions side by side: [observed]

| Behaviour broken | Old | New |
|---|---|---|
| T8: the install writes a file in the home directory; or a directory under `.config` | fail; fail | fail; fail |
| T38: keeps 4; keeps 2; prunes the newest; never prunes | fail, all four | fail, all four |
| T38: the stamp's time runs backwards; no stamp written; message gone | fail, all three | fail, all three |
| Both `cc-first-open` tests: the deadline never due; limit fixed at 60 s; message changed | fail, all three | fail, all three |
| First `cc-first-open` test: the final check removed; the script's clock made to stand still (three ways) | fail; fail | fail; fail |
| Second `cc-first-open` test: the clock unset, or set back to 0, inside the function that reads a settings file | fail; fail in 16 of 63 runs | fail; fail |
| Release paste: a changed gate file is not refused | fail | fail |
| `build-loop-check.bats` 10: the walk's cache outlives a new main commit | fail | fail |

A first draft of the `cc-first-open` fix moved the clock 100 s instead of 2. It passed with the limit fixed at 60 s, which the old test caught, so it was dropped.

The review found that a script whose own `SECONDS` stands still passed both new deadline tests, since they supply the clock. The first test now also waits, before it takes the clock over, until a read inside the script sees `SECONDS` move. A step back counts as a move, so a step cannot fail it. A stopped clock fails it after about 4 s. The second old test caught that fault too; the second new one does not, and the first covers it in the three ways tried. The review then found one more place: a script that resets `SECONDS` inside a function the first test replaces. The held clock now starts at 100 instead of 0, so a reset to 0 misses the overrun and the second test fails every time; the old one failed only when the reset fell at the right moment in a second.

One fault the old second test caught still passes: a read function that unsets `SECONDS` and then writes the same value back, which stops the clock without moving it. A test that supplies the clock cannot see that. It is a contrived form, and it is left.

**Neither version catches** the removal of one of the three deadline checks inside the loops, because the final check reports the overrun anyway. That gap was there before.

## 5. T93

`install-host.bats` T93 did not fail in 20 runs with the clock alternating 2 s back every 1.5 s, with its output kept. The load was read off the screen, between about 5 and 15, and not logged. It is left as it is, still unexplained. [observed]

## 6. Time

The two whole-file rows are by `CLOCK_MONOTONIC_RAW`, which no step moves. The single tests are bats' own figures, by the wall clock. [observed]

| | Before, at load 9 | Before, again at load 2 | After, at load 3 |
|---|---|---|---|
| `cc-first-open.bats` | 25.6 s | 25.1 s | 16.6 s |
| `install-host.bats` | 186.7 s | 142.2 s | 142.4 s |
| T8 alone, as bats timed it | 2.0 s | 1.6 s | 0.8 s |
| T38 alone, as bats timed it | 7.6 s | 6.5 s | 2.4 s |

Load is the 1-minute average at the start of each file. T8 and T38 are about 5 s faster together, but the whole of `install-host.bats` is not: other tests in it varied by as much between the two runs. No test got a fixed sleep, but the first deadline test now waits up to about 1 s for the clock to move (section 4). That was added after the "after" run; timed again with it, `cc-first-open.bats` took 16.8 s at load 3.02.

## What exists

- `devcontainer-config/install.sh` calls `date` twice: for the backup's name and for `installed_epoch` in its stamp. It prunes by that epoch and never prunes its own backup.
- `fo_due` in `devcontainer-config/cc-first-open.sh` compares `SECONDS` with `FO_END`, in each of three loops and once at the end.
- `commit_all` in `test/lib/build-loop-fixtures.bash` stages and commits with `--allow-empty`, so a missed edit gives an empty commit and no error.

## Invariants

- No file outside `test/` and `docs/` changes. [observed]
- `commit_all` still makes an empty commit when a file is rewritten as it was. [observed]
- bats times each test with `date` from `PATH`, so a `date` stub must not be on the test's own `PATH`. [observed]

## Prior art

- `stub_pgrep` and `stub_docker` in `install-host.bats`; the stub `date` in the earlier research's proof.
- T41 in the same file already writes backup stamps with fixed times.

## Plan

Two commits: the clock tests, then the same-size edits. Failures to prevent: a stub that accepts any call (it refuses all but two), a fix that hides a broken deadline (section 4), a rehash that breaks the filter-driver tests (all eight suites pass).

## Gotchas

- Failure-pattern grep: FP-174, FP-175 (`grep -niE 'clock|flake|mtime|racy|same-size|timing' docs/failure-patterns.md`)
  - Both are flakes under load, fixed in the code that raced. Neither is about a clock.
- Failure-pattern skip: the entry for this pattern is owed under another roadmap item, which the brief puts out of scope here.
- `unset SECONDS` for good ends its special meaning in that shell, which is what the tests want.

## Files read

Last verified: 2026-12-23

- docs/working/research-2026-12-23-health-suite-cost-and-clock.md
- devcontainer-config/install.sh
- devcontainer-config/cc-first-open.sh
- scripts/lib/dev-cycle-read.sh
- skills/dev-cycle/SKILL.md
- test/install-host.bats
- test/cc-first-open.bats
- test/lib/build-loop-fixtures.bash
- test/scripts/
- docs/failure-patterns.md

## For the dev cycle

1. **The clock-step roadmap item can close** for the four tests and the release paste. The two tests that fail only at local midnight are untouched.
2. **For the owed failure-pattern entry**: the same-size edit is a second shape beside "a time from now, read again after a step". Symptom: a commit is empty and the test then sees the old content. Fix: change the size, or `git add --renormalize`.
3. **Candidate, small: the three deadline checks inside the loops of `cc-first-open.sh` have no test that fails when one is removed** (section 4). Counting the slow calls would do it.
4. **T93 stays a watch**: one unexplained failure, then 44 clean runs across the two loops.
