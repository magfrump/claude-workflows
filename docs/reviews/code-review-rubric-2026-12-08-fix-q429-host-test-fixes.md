Commit: dc231859
Loop closed at dc231859
Fact-check runs: 3

# Code Review Rubric: fix/q429-host-test-fixes

**Scope:** `git diff main...HEAD` (test-only: test/scripts/build-loop-check.bats, test/scripts/board.bats)
**Reviewed:** 2026-12-08 · **Stages:** code-fact-check k=3 (r1–r3), security, performance, API-consistency (architecture not triggered: test-only)
**Status: 🟢 PASSES** — 0 red; 1 Low and the fact-check's Mostly-accurate wording fixed after the close (see below)

## 🔴 Must Fix
None.

## 🟡 Must Address
| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| A1 | `rm -f` could silently do nothing: if a fixture ever packs its objects, the partial-clone test (`:636`) would stop testing that the gate refuses before reading main's tip. A plain `rm` failed loudly in that case. | security F1 (Low, executed) | `test/scripts/build-loop-check.bats:636` | ✅ Fixed after the close: `drop_loose` asserts the object was loose and no pack exists; probed loose / not-loose / packed |

## 🟢 Consider
| # | Finding | Source | Status |
|---|---|---|---|
| C1 | The board.bats comment's "(2.46+)" is loose. The extension is refused from 2.45, and this fixture migrates (it has reflogs) from 2.48. Gits 2.45–2.47 fail the test loudly. | fact-check r1–r3 (Mostly accurate) | Fixed after the close (comment) |
| C2 | Migrating back may leave `.git/reftable`, which the plain `mkdir` at :504 would trip on. | fact-check r1, r3; API F1 | Fixed after the close (`mkdir -p`) |
| C3 | On git 2.48+ the config clause of the reftable check is no longer tested on its own: a real migration sets config and directory together. A config-only state cannot exist on such a git. | fact-check r2; security F2 | Won't-Fix (no such state to test there) |
| C4 | Three migrations (dry run plus two), about tens of ms on the host. | performance F1 | Won't-Fix (the dry run keeps "can do neither → fails") |
| C5 | The migrate branch has not run anywhere yet. | all | Deferred: the host's next board.bats run (git 2.55) |
| C6 | board.bats test 24 (a symlink case, outside this diff) failed once in five runs here, beside other gates. | fact-check r1 | Deferred: flaky-test item, not this diff |

No prior overrides matched this diff.
