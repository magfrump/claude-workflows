Commit: dc231859

# Security Review — fix/q429-host-test-fixes

**Scope:** branch diff `main...HEAD` (`test/scripts/board.bats`, `test/scripts/build-loop-check.bats`), with the checks under test read in `scripts/lib/board-answer.sh`
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (0 Incorrect claims)
**Threat model:** `git show main:docs/constraints.md`. S1 says gates defend against honest slips by a same-uid loop, not a hostile one, so a hostile author is out of scope. H2 says a gate fails closed and loudly.

The diff changes only tests and adds no production code. The question here is whether it weakens any test of a security refusal. Probes ran in `/home/node/.claude/jobs/34c110b8/tmp/q429sec/` on a `git archive HEAD` copy, with git 2.39.5. No probe is still running.

## Trust Boundary Map

```
B1: [fixture repo state built by the test (config, refs, loose objects)] → [board-answer.sh reftable/hook checks; build-loop gate's partial-clone, walk and merge checks] → [refusal verdict the test asserts]
B2: [host git binary capability (`git refs migrate --dry-run` result)]   → [board.bats branch selection at :495]                                      → [which reftable fixture shape is exercised]
B3: [terminal on stdin (tty vs not)]                                     → [rm of a read-only object file]                                            → [test progress: completes, or hangs]
```

```
S1: fixture repo contents, object ids from `git rev-parse` — code-constant (test-built) — trusted for path construction under .git/objects (the test writes them)
S2: host git version / capability                         — deploy-time            — trusted for selecting a fixture; a mis-selection should fail the test, never skip it
S3: stdin / controlling terminal                          — deploy-time (runner)   — untrusted for availability: it decides whether a plain rm prompts
```

Nothing from outside the test crosses into a production sink. The diff changes how the test builds the fixture for two B1 refusals: the reftable refusal (H2) in board.bats, and four object deletions that set up the gate's missing-object refusals. It also adds one environment-dependent switch (B2). The question for each change is whether the refusal it asserts still fails loudly when it regresses.

## Findings

#### `rm -f` lets the partial-clone test pass without its missing-object precondition

**Severity:** Low
**Location:** `test/scripts/build-loop-check.bats:636` (test "--check refuses a partial clone before any object is read…", lines 627-647)
**Boundary:** B1
**Move:** 3 (error path), checking whether a refusal test can go inert
**Confidence:** High (mechanism executed). The trigger is unlikely: fixtures write loose objects today.

This test claims that the gate refuses a partial clone *before* `resolve_main` reads main's tip commit (R1: no lazy fetch runs the promisor's upload-pack). That ordering is tested only if main's commit object is missing. On main, a plain `rm` of an object that is not loose failed the test loudly. With `rm -f`, a no-op deletion goes unnoticed. The refusal output comes from config alone, and the `fetched` sentinel stays absent because nothing is missing. The test then passes, but it no longer covers the ordering in its title. Executed in `q429sec/mask-probe.txt` by running `git repack -adq; git prune-packed` just before the deletion. With HEAD's `rm -f`, the result is `ok 1`: a silent pass with main's commit present. With main's plain `rm`, the result is `not ok 1` with `rm: cannot remove '.git/objects/6d/241c…': No such file or directory`. A later fixture change that packs objects (an honest slip: a `gc`, a `repack`, a clone-based fixture) would quietly stop this test from detecting a regression that moves `resolve_main` ahead of the partial-clone gate. That regression would reintroduce the lazy fetch that R1 forbids. This is in scope under S1 as an honest slip. It is rated Low, not Medium, because it weakens a test's ability to detect a regression and does not violate the gate's property in a reachable environment.

The other three sites check themselves. Executed in `q429sec/selfcheck-probe.txt`: with the deletion made a no-op, `:319` fails at `want … $WALKFAIL` (line 322) and `:841` fails at its refusal assertion (line 844). `:324` has the same `want` shape as `:319`. That is a static read only; it was not executed.

**Recommendation:** Keep `rm -f` at `:636` (it fixes the tty hang) and assert the precondition right after it, for example `! git cat-file -e "$o" 2>/dev/null || { echo "main's commit still present"; return 1; }`. That assertion fails loudly however the object is stored.

#### On git 2.48+ the reftable test no longer covers the `extensions.refStorage` conjunct alone

**Severity:** Informational
**Location:** `test/scripts/board.bats:495-506`; check under test `scripts/lib/board-answer.sh:258-260`
**Boundary:** B2 → B1
**Move:** 5 (invert the check: what case does the test no longer cover)
**Confidence:** Medium (static; the migrate path cannot run on git 2.39)

The check refuses if `extensions.refStorage` is set and not `files`, **or** if `<common-dir>/reftable` exists. A real migration makes both true. The `mkdir` step at `:504` covers the directory conjunct on its own. On a git whose `refs migrate --dry-run` succeeds, nothing covers the config conjunct on its own any more. On such a git, a regression that dropped the config clause would still pass. The config-only state may not be reachable through git ≥2.45 anyway, since such a git refuses a format-0 repository that names the extension. But a format-1 repository with the key and no directory is a shape this test no longer builds there. Fact-check r1 (Claim 10) and r2/r3 already noted this. It is listed here because the brief asks about H2 on both branches. On git 2.39 (the else branch), both conjuncts are covered separately: executed, `q429sec/board-probe.txt`, `ok 1`.

**Recommendation:** Optional. On the migrate branch, after migrating back to files, add `git -C "$a" config core.repositoryformatversion 1; git -C "$a" config extensions.refStorage reftable` without the directory, if that git accepts it. That would exercise the config conjunct again on new git. If it does not accept it, a comment saying the config-only shape is unreachable there would record the gap.

#### On the migrate branch the H2 assertion is unexecuted until the host run

**Severity:** Informational
**Location:** `test/scripts/board.bats:495-498`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** Medium

On a git that can migrate, the test now asserts the reftable refusal against a real reftable repository. That is a stronger fixture than config-only. Nothing here can execute it (git 2.39.5). Every failure mode reachable from the diff fails the test instead of skipping it, which matches H2 and record 023:
- a git that rejects the dry run falls to the else branch, where git ≥2.45 refuses the config (exit 128 at `ans`'s `rev-parse`);
- an earlier check in `answer()` that refuses with a different reason fails `refused`, which matches the exact reason string;
- if `refs migrate` itself fails, the test fails, because bats runs its body under `set -e`.

The dry run's `.git/ref_migration.*` leftover is not at `<common-dir>/reftable`, and `gitdir_link` (`board-answer.sh:49-72`) does not enumerate it, so it cannot satisfy the refusal by accident (static). Fact-check r1 (Claims 1b and 9) noted from memory that git 2.46-2.47 refuse to migrate a repo with reflogs, so the else branch runs there and the test fails loudly. That is acceptable, and it is not a weakening.

**Recommendation:** None for the code. Confirm `ok` for this test on the host's next git 2.55 run, as the commit already says.

## Primitive sweep

Primitive: file deletion by a constructed path (`rm` under `.git/objects`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/build-loop-check.bats:319` | S1 blob id of `main:CLAUDE.md` | assertion `want … $WALKFAIL` | cleared: a no-op deletion fails the test (executed) |
| `test/scripts/build-loop-check.bats:324` | S1 blob id of `main:a b/CLAUDE.md` | assertion `want … $WALKFAIL: ?` | cleared: same shape as `:319` (static) |
| `test/scripts/build-loop-check.bats:636` | S1 commit id of `main` | none for the precondition | Finding 1 |
| `test/scripts/build-loop-check.bats:841` | S1 tree id of `main~1` | refusal assertion | cleared: a no-op deletion fails the test (executed) |
| `test/scripts/board.bats:506` `rm -r "$a/.git/reftable"` (unchanged) | S1 test-made directory | none needed | cleared: test-created path in `$BATS_TEST_TMPDIR` |

Paths are built from `git rev-parse` output inside a `$BATS_TEST_TMPDIR` fixture repository. They do not cross a trust boundary.

## Untested bypass candidates

The diff does not add or modify a guardrail (`board-answer.sh:258-260` is unchanged), so move 11 does not formally apply. These candidates against the guard under test were not tested, and the guard is not endorsed below:
- a format-1 repository with `extensions.refStorage=reftable` and no `reftable/` directory, on git ≥2.48 (not built on the migrate branch; see Finding 2);
- `extensions.refStorage` with a case variant such as `Files` (static read: `== files` is case-sensitive, so a variant refuses, which fails closed; not executed);
- the migrate branch on git 2.55 as a whole (needs the host).

## Endorsement Claims

- **Claim:** On git 2.39.5 the board's reftable refusal is still asserted through both the config conjunct and the directory conjunct, each with the exact reason string.
  **Location:** `test/scripts/board.bats:499-506`
  **Evidence:** executed
  **Verified:** `bats -f 'repository shapes the checks do not model' test/scripts/board.bats` on a `git archive HEAD` copy → `ok 1` (`q429sec/board-probe.txt`); the else branch is byte-identical to main's fixture.
  **Not verified:** the migrate branch at `:495-498` on git ≥2.46 (host run).
  **route: code-fact-check**

- **Claim:** At `build-loop-check.bats:319` and `:841`, a deletion that removes nothing fails the test, so `rm -f` does not hide a missing precondition there.
  **Location:** `test/scripts/build-loop-check.bats:318-322`, `:840-844`
  **Evidence:** executed
  **Verified:** variants with `git repack -adq; git prune-packed` inserted before each deletion both gave `not ok 1` (`q429sec/selfcheck-probe.txt`).
  **Not verified:** site `:324` under the same mutation.
  **route: code-fact-check**

- **Claim:** The diff adds no `skip` and no version-conditional early return. Every non-migrate outcome still reaches a `refused` assertion.
  **Location:** `test/scripts/board.bats:495-506`
  **Evidence:** read-static
  **Verified:** read the full test body (`:487-515`) and the `refused`/`ans` helpers (`:298-303`).
  **Not verified:** what git 2.46-2.47 print for the dry run on this fixture.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `rm -f` lets the partial-clone test pass without its missing-object precondition | Low | B1 | `test/scripts/build-loop-check.bats:636` | High |
| 2 | Config-only reftable conjunct uncovered on git ≥2.48 | Informational | B2 → B1 | `test/scripts/board.bats:495-506` | Medium |
| 3 | Migrate-branch H2 assertion unexecuted until host run; fails loudly, never skips | Informational | B2 | `test/scripts/board.bats:495-498` | Medium |

## Overall Assessment

The change is test-only and adds no attack surface. It does not weaken the board's reftable refusal test on git 2.39: the else branch is the old fixture and passes, executed. On git ≥2.46 it tests a real reftable repository, which is stronger, though it is unexecuted here and no longer isolates the config conjunct. Every path that can go wrong fails the test rather than skipping it, which matches H2. The one real weakening is at `build-loop-check.bats:636`. There `rm -f` removed the only loud check that the partial-clone test's missing-object precondition holds, so the test's "before any object is read" ordering could go silently untested if fixtures ever pack objects. One added `git cat-file -e` assertion fixes this in place, and it is not an architectural issue. No findings within the code paths read; endorsement claims pending execution verification, and the migrate path awaits the host's git 2.55 run.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q429-fixes/docs/reviews/security-review-2026-12-08-q429-host-test-fixes.md, structured per the security-reviewer skill, first line `Commit: dc231859`.
- Answered: yes. The H2 reftable refusal was checked on both branches (old-git branch executed, migrate branch static), and all four `rm -f` sites were checked for masking (three executed).
- Out of scope: hostile-author mechanisms (S1); the production guard's own bypasses, since `board-answer.sh` is unchanged.
- Escalate: Finding 1, a one-line precondition assertion at `build-loop-check.bats:636`. Confirm board.bats test "repository shapes…" passes on the host's git 2.55.
- Decisions I made: I put `Commit:` above the title because the brief requires it as the first line, which overrides the skill's title-first rule. I rated Finding 1 Low, not Medium, because it weakens a test's ability to detect a regression and does not violate the gate's property in a reachable environment.
