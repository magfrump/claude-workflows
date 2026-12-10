# Research: Q-429's flaky board.bats symlink case and the two C4 git-config gaps

Brief: `docs/working/briefs/2026-12-10-q429-flake-and-git-config-gaps.md` (at f54fe7db). Branch `test/q429-flake-git-config-gaps`.

## Gotchas

- Failure-pattern grep: FP-174, FP-175
  - Grep: `grep -inE 'flak|under-load|ls-l|mtime|clock|wall-time|hookspath|global-config|gitconfig|board\.bats' docs/failure-patterns.md`.
  - FP-174 (a `find` over a shared directory flakes when another process deletes an entry) and FP-175 (a `echo | grep -q` SIGPIPE under pipefail) are both "flakes under load" with a different cause. Neither is this one, and the cause here is not load at all (see below).
- Failure-pattern skip: no fix(...) commit on this branch; the board change is `test(board)`. The clock-step shape is a candidate entry for the cycle (see For the dev cycle).

## (d) The board.bats symlink case

### Reproduction

`bats -f 'a symlink in the git directory refuses the write' test/scripts/board.bats` in a loop, each run under `timeout 120`. A probe copy (in the scratchpad, `scripts/` linked to this worktree's) kept the same comparison and on failure also printed `date +%T.%N` before and after each listing, `ls -lR --full-time` before and after, and the filesystem type.

### Result before the fix

| Run set | Runs | Failures |
|---|---|---|
| Alone, the case as it was (probe copy, diagnostics only) | 60 | 1 (run 6, case `heads`) |
| Alone, diagnostic probe, stop at first failure | 16 | 1 (case `heads`) |
| Alone, diagnostic probe with the full-time diff, stop at first failure | 74 | 1 (case `heads`) |
| Under `scripts/run-tests.sh --all --jobs 8` (unfixed probe copy, interleaved with the fixed runs; load average 30 on 16 CPUs) | 60 | 0 |

So about 2% alone (3 of 150), and 0 of 60 under heavy parallel load: load does not drive it, which fits the cause below.

The failing output (third set, run 74; `/tmp/bats-run-*/test/1/out`, on overlayfs):

```
# 13:22:00.383572323      date before the reflog case's listing
# 13:22:00.757303913      date after it
# 13:22:01.002557038      date before the heads case's listing
# 13:22:00.773451351      date after it: the clock stepped back 0.23 s
# heads: a write landed outside
# MINUTE
# < drwxr-xr-x 2 node node 4096 Dec 10 13:22 heads
# > drwxr-xr-x 2 node node 4096 Dec 10  2026 heads
# < -rw-r--r-- 1 node node 41 Dec 10 13:22 main
# > -rw-r--r-- 1 node node 41 Dec 10  2026 main
# FULL
# FULL-IDENTICAL
# ... heads 13:22:00.993750431, main 13:22:00.984437145, work 13:22:00.993750431
```

### Cause

The cause is in the test, not in `scripts/board.sh`. The check compares two `ls -lR` listings in ls's default time style. GNU ls prints `Mon DD HH:MM` only for a time in the past six months that is not in the future. Otherwise it prints `Mon DD  YYYY`. The clock in this container steps back now and then (the `date` lines above go from 01.002 to 00.773). The `heads` entries were written at 00.99, so after the step they were in the future. The second listing then printed the year where the first had printed `13:22`. The full-time listings were byte-identical, so nothing was written. The board refused, as it should.

The idea log's lead (2026-12-03: a lock file git makes and removes, seen only when the minute turns) shares the comparison, but it is not what failed here. No mtime changed at all. The minute-resolution format could hide such a write, though, so the fix closes that too.

Every failure was in `heads`, the case whose out/ entries are newest at listing time (`git checkout -b work` writes them just before the `mv`). That fits: only an entry written within the step's size before the listing can land in the future.

### Fix

All three `ls -lR` comparisons in `test/scripts/board.bats` (lines 447/449, 591/594, 616/618 before the fix: this case, the in-place docs/ case and the in-place W case; the W case is the one the 2026-12-06 and 2026-12-09 health checks recorded failing with "a write landed outside") now use `ls -lR --time-style=+%s.%N`. That prints the epoch time with nanoseconds whatever the clock says now, so a clock step cannot change it, and a write within the same minute now shows. The case asserts the same things. Prior art: `test/scripts/approval-reask-scan.bats:312` already lists with `--time-style=+%s.%N`. GNU ls is already assumed there and by the board suite's host runs.

### Result after the fix

| Run set | Runs | Failures |
|---|---|---|
| Alone | 60 | 0 |
| Under `scripts/run-tests.sh --all --jobs 8` (load average 30; that full run itself exited 0) | 60 | 0 |

Pattern for other suites: any test that compares `ls -l` output taken at two times should pass `--time-style=+%s.%N` (or `--full-time`). Today the three board.bats listing pairs were the only `ls -lR` comparisons under `test/` (`rg -n "ls -lR" test/`); the other two-time `ls` comparisons (`test/scripts/approval-reask-scan.bats:312`, `test/scripts/live-verify-trailer-scan.bats:283-285`) already use a full time style.

## C4: the two git-config gaps

Source: row C4 of `docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md`, from findings 1 and 2 of `docs/reviews/security-review-2026-12-08-q439-hermetic-git.md`.

### First gap: a global core.hooksPath outside the checkout

The brief asks for a hermetic-git.bats case. The security finding behind it asked for a scan case. They pin different things, so both were added:

- `test/hooks/hermetic-git.bats`, "a caller's global core.hooksPath outside the checkout runs no hook in a pinned fixture (C4)". An owner config holds an absolute `core.hooksPath` to `$T/owner/hooks`, whose `post-commit` exits 0 and writes a marker. The control commits with that config and wants the marker. The case then exports the config, calls `pin_hermetic_git` (as a suite's setup() does), commits, and wants no marker. The existing hostile-caller cases use a refusing hook, which shows as a failed inner case and in a log that `caller_untouched` checks; this one has a hook that does not fail, so only the marker shows that it ran.
  - Shown to fail without the isolation: with `GIT_CONFIG_GLOBAL=/dev/null` dropped from `hermetic-git.bash`'s export line (local edit, restored with `git checkout --`), it fails: "the owner's global hooksPath hook ran 1 time(s) under the pin".
- `test/cc-isolated-functions.bats`, "exit scan C4: YOUR absolute global core.hooksPath outside the checkout does not hide a hook planted in .git/hooks". This is the owner's host shape. Git skips `.git/hooks` while that setting is in place, but a hook planted there would run again once the setting goes, so the scan must still name it.
  - A mutant scan that skips `.git/hooks` when a global hooksPath is set (`cc-exit-scan.sh:880`, local edit, restored) fails this case. The existing "a hook planted in .git/hooks is named" case still passes against that mutant, which confirms the gap.

### Second gap: GIT_CONFIG_SYSTEM

What the code does: `devcontainer-config/cc-exit-scan.sh:612` reads config with `(cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list)`, which has no scope flag at the top level (it passes `--file` only when it follows an include). So it reads system config whenever git does, and the comment at `:599` ("your own global and system config") is accurate. The test helper's `GIT_CONFIG_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:42`) keeps a runner's system file away from the scan in the suite.

The case, "exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) is read once the pin lets git read it; pinned, it is kept out", checks both:

- Pinned: a test-owned `GIT_CONFIG_SYSTEM` file sets a relative `core.hooksPath = .githooks`. git sees no hooksPath, and a hook planted in `.githooks` leaves the scan at exit 0.
- With `GIT_CONFIG_NOSYSTEM` unset: `git config --show-scope core.hooksPath` says `system	.githooks`, and the scan names `+ hook $SCAN_WS/.githooks/pre-push`.
- Shown to bind: a mutant that reads `--global` only at `:612` (local edit, restored) fails the unpinned half.

### Guide

`guides/test-hermeticity.md` does not describe the git-config pin. The pin is described in `test/hooks/hermetic-git.bash`'s header (the "A global or system config can name a hooks path" bullet). No guide edit was needed.

## Checks

Run at 38555170 (only docs changed after it).

- `bats --jobs 4 test/scripts/board.bats test/hooks/hermetic-git.bats test/cc-isolated-functions.bats`: last lines `ok 292 exit scan A14 caps: many agent worktrees do not multiply absolute remotes into the insteadOf caps`, exit 0, `1..292`, no `not ok`.
- `scripts/hermeticity-lint --root .`: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0.
- `scripts/health-check.sh` (output to a file): last lines `✓ questions: structure valid, indexes current` and `All checks passed.`, exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So nothing ran confined; the evidence is `scripts/run-tests.sh` plus the hermeticity lint.
- `scripts/run-tests.sh --all --jobs 8` at d60148b1 (the board fix), run as the load for the loop above: exit 0, 2856 `ok`, no `not ok`.
- The other two listing cases (in-place docs/ and in-place W), now at nanosecond resolution: 30 of 30 runs passed, so the stricter comparison sees no real write there.

## For the dev cycle

- A failure-pattern candidate, not added (docs/failure-patterns.md is on the self-merge floor): `symptom:ls-l-listing-differs-with-no-write-mtime-in-future-after-clock-step cause:environment-dependent fix:fix-the-format ref:this doc`. Add it if the cycle agrees it is reusable.
- The clock in this container steps back by a few hundred milliseconds now and then. Any other check that compares a time against "now" can flake the same way.
- No comment in `cc-exit-scan.sh` turned out wrong.
- Review follow-ups outside this brief's Paths (rubric `docs/reviews/code-review-rubric-2026-12-10-q429-flake-and-git-config-gaps.md`): C2, the pin's second copy in `test/lib/build-loop-fixtures.bash:15-16` is not run under the owner's global-hooksPath shape; C6, board.bats repeats the listing command six times, and a local helper would stop a seventh copy from dropping the flag.
- Final-pass API-consistency items, deferred (rubric C10, C11): hermetic-git.bats's control comment "The three cases after this one" (`:93`) was already off by one and now sits beside the new C4 case, which it does not cover; the two C4 scan cases split the `(e)` group in cc-isolated-functions.bats. Both are comment or order edits for the next touch of those suites.
- The network-shim block is deliberately written twice (rubric C4, Won't-Fix): `test/hooks/hermetic-git.bash` pins git settings, and a network shim is a different concern. A shared shim helper in `test/lib/` would serve every suite, if the cycle wants one.

## Design notes

- No choice here had 3 or more viable options. Time style: `+%s.%N` over `--full-time` to match the repo's prior art, and over a python lister to keep it one flag (S8). C4 placement: the brief names the files, and the extra scan case is what security finding 1 recommended.
