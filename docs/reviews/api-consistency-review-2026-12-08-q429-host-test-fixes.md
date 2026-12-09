Commit: dc231859

# API Consistency Review — fix/q429-host-test-fixes

**Scope:** `git diff main...HEAD` at dc231859: `test/scripts/board.bats` (reftable sub-case of the "repository shapes" test), `test/scripts/build-loop-check.bats` (four object deletions)
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (0 Incorrect; the git 2.45+ behaviour is Unverifiable here)

The diff is test-only. It changes no public interface: no script, flag, exit code, message or exported helper. So this review applies the skill's moves to the tests' own conventions: how the suites delete git objects, how they handle a test that depends on the environment, and how a sub-case restores its fixture.

## Baseline Conventions

- **Deleting a git loose object in a fixture.** Two earlier sites already use `rm -f` on `.git/objects/<xx>/<rest>`: `test/scripts/dev-cycle.bats:1764` and `test/scripts/dev-cycle-landings.bats:130`. Where an object is set aside and put back, the suites use `mv` (`build-loop-check.bats:192/194`, `:834/837`). `mv` does not prompt on a read-only source when the destination is absent. I probed this under a pty (`script`): the tree object is `-r--r--r--`, it moves out and back with no prompt, exit 0 (`/home/node/.claude/jobs/34c110b8/tmp/q429api/probe.sh`). The remaining plain `rm` calls on `.git/` paths in `test/` all hit files git writes with write permission or files the test made itself (`HEAD`, `MERGE_HEAD`, `index.lock`, `shallow`, `http-alternates`, the empty `reftable/` from `mkdir`). After this diff, no test in `test/` removes a git loose object with a plain `rm`.
- **Environment-dependent behaviour inside a test.** No test in `test/` branches on the git version. A search for `git --version`, `refs migrate`, `ref-format`, version strings and `if git … >/dev/null 2>&1; then` in `test/` finds only this diff. The nearest precedents are:
  - `build-loop-check.bats:305-308`: `if [ "$(id -u)" -ne 0 ]` runs a sub-assertion only where it can hold, inside the test, with no `skip`.
  - `test/sandbox-tool-map-drift.bats:37` (`command -v jq`) and `test/skills/runner-contract.bash:152` (`command -v sha256sum`): they detect a capability by asking for it, not by parsing a version.
  - The one git-version parser, `git_version_ok`, belongs to the script under test (`test/cc-push.bats:681-702`). It is not a test helper.
  - `CLAUDE.md` (Tests) forbids skipping on the presence of a file in the repo, and the suites never `skip` on a tool's ability. The `skip` calls in `test/skills/*.bash` only fire when no generated report exists.
- **Sub-case fixture restore.** Within one `@test`, each sub-case puts back exactly what it set before the next one runs. Examples: `config --unset hook.x.command` (`board.bats:491`), `rm -r "$a/.git/reftable"` (`:506`), `chmod 644` after `chmod 000` (`build-loop-check.bats:306`), and the `mv` back above.
- **Comments citing git versions.** They name the version the behaviour was observed on, for example "(git 2.39)" at `test/cc-push.bats:54` and "git 2.39's" at `:467`.

## Name-Pattern Audit

The diff introduces no new public names. It adds no function, helper, variable, flag, message or test name. It reuses `ans`, `refused`, `floors`, `want` and `chk` unchanged, and the refusal string `"the repository keeps its refs in a reftable"` is unchanged on both arms. The table covers the two new idioms instead, because they are what later tests will copy.

| New idiom | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `rm -f ".git/objects/${o:0:2}/${o:2}"` (4 sites) | fixture object deletion | `rm -f ".git/objects/…"` ×2; `mv` out/back | `test/scripts/dev-cycle.bats:1764`, `test/scripts/dev-cycle-landings.bats:130`, `test/scripts/build-loop-check.bats:192,834` | Consistent: brings `build-loop-check.bats` in line with the two existing `rm -f` sites |
| `if git … refs migrate … --dry-run >/dev/null 2>&1; then … else … fi` | in-test environment branch | `if [ "$(id -u)" -ne 0 ]`; `command -v jq` / `sha256sum` probes | `test/scripts/build-loop-check.bats:305`, `test/sandbox-tool-map-drift.bats:37`, `test/skills/runner-contract.bash:152` | Consistent in shape (a capability probe, no skip, an assertion on both arms). It is the first git-capability branch in `test/`, which Finding 2 notes. |

## Findings

#### 1. The two arms of the reftable branch leave the fixture in different states

**Severity:** Informational
**Location:** `test/scripts/board.bats:495-504`
**Move:** 7 (asymmetry)
**Confidence:** Low

The else arm restores exactly what it set: `config extensions.refStorage reftable` is followed by `config --unset`. That matches every other sub-case in this test (see Baseline: sub-case fixture restore). The migrate arm does not get back to the same state:

- After `refs migrate --ref-format=reftable` and then `--ref-format=files`, the repository is format version 1, and `extensions.refStorage` is presumably `files` or unset.
- The `--dry-run` probe may leave a `.git/ref_migration.*` scratch directory, and its name is discarded by `>/dev/null`.
- Whether migrating back removes `.git/reftable` decides whether `mkdir "$a/.git/reftable"` at `:504` succeeds.

All three points are host-only facts that the fact-checks flagged and could not run (r1 lines 268-270, r2 line 287, r3 line 79). None changes what the board checks: `board-answer.sh:279-281` accepts `files`, and `gitdir_link` reads named entries only. The later sub-cases (`dev/main`, bare clone) therefore see a slightly different repository on a new git than on the container's git. A failure caused by that difference would show up on the host only.

**Recommendation:** None required for merge. When the host's run of board.bats passes through this arm, confirm that `:504` succeeded and see whether a `ref_migration.*` directory is left. If one is, removing it (or giving the dry run an explicit scratch target, if git allows) would match the suite's habit of exact restore.

#### 2. First git-capability branch in the test suites; its comment states a version range the branch does not test

**Severity:** Informational
**Location:** `test/scripts/board.bats:492-495`
**Move:** 1 (baseline), 2 (sets a convention)
**Confidence:** Medium

Searching `test/` for `git --version`, `refs migrate`, `ref-format`, version-string comments and `if git … >/dev/null 2>&1; then` found no other test that branches on what the installed git can do. This sub-case sets the pattern.

The pattern itself fits the suites' style. It probes the capability rather than parsing a version, like `command -v jq`. It keeps an assertion on both arms with no `skip`, like the `id -u` branch. The commit's promise that "a git that can do neither still fails the test" holds the CLAUDE.md line against silent skips.

The comment differs from how the suites usually cite git versions. Elsewhere a comment names the version the behaviour was observed on ("(git 2.39)", `test/cc-push.bats:54`). This one gives a range, "(2.46+)", that no run has observed, and that r3 Claim 1 rates Mostly accurate: on 2.46-2.47 this fixture has reflogs, so the dry run fails there and the else arm runs. A later author copying the idiom will copy the range too.

**Recommendation:** Optional. After the host run, reword the parenthetical to the observed fact, for example "(seen on git 2.55)". Alternatively, drop the version and keep "a git whose `refs migrate` can move this repository", which is what the probe tests.

## What Looks Good

- **`rm -f` at all four sites** matches the two existing `rm -f` object deletions in `dev-cycle.bats` and `dev-cycle-landings.bats`. After this diff, every loose-object deletion in `test/` is uniform. The change is limited to the four sites that delete a git-written read-only object. Plain `rm` on writable git files (`HEAD`, `MERGE_HEAD`, `index.lock`) is correctly left alone.
- **No `skip`.** Both arms assert the same refusal with the same message through the same `ans`/`refused` helpers. The test's name and its assertion vocabulary are unchanged, so the TAP output on the host and in the container reads the same.
- **The directory-only clause is still isolated on every git.** `mkdir "$a/.git/reftable"` and its `refused` run after the branch on both arms (`:504-506`), so `board-answer.sh:280`'s `-e …/reftable` clause is checked alone everywhere.
- **The probe follows the repo's shell rules.** `"$a"` is quoted and its own argv element (`CLAUDE.md` Code rule), and the probe writes nothing outside the fixture's git dir.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The migrate arm does not restore the fixture as exactly as the else arm (format version, possible `ref_migration.*` dir) | Informational | `test/scripts/board.bats:495-504` | Low |
| 2 | First git-capability branch in `test/`; its "(2.46+)" comment states a range not observed | Informational | `test/scripts/board.bats:492-495` | Medium |

## Overall Assessment

The diff follows the suites' conventions and exposes no consumer-facing surface. The `rm -f` change brings `build-loop-check.bats` into line with the two existing `rm -f` object deletions, and nothing that removes a git-written read-only object is left behind. The reftable branch is the first git-capability branch in `test/`. It is built the way the suites already handle environment differences: it probes the capability instead of parsing a version, asserts on both arms, and never skips. Both findings are Informational. They concern what the unexecuted migrate arm leaves in the fixture and the wording of the version comment, and the host's next board.bats run settles both. Neither blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q429-fixes/docs/reviews/api-consistency-review-2026-12-08-q429-host-test-fixes.md, structured per the api-consistency-reviewer skill, first line `Commit: dc231859`.
- Answered: yes. The test changes were checked against the suites' conventions for deleting git objects, environment branches, fixture restore and version comments.
- Out of scope: whether the migrate arm passes on git 2.45 to 2.55. That needs the host and is covered by fact-check r1-r3. No public API exists in the diff.
- Escalate: on the host's board.bats run, confirm the migrate arm runs, `mkdir .git/reftable` at `:504` succeeds, and whether a `.git/ref_migration.*` directory is left (Finding 1).
- Decisions I made: I treated "API surface" for a test-only diff as the test idioms later tests will copy, and audited those in place of public names. I kept both findings Informational because neither changes what the board's check sees.
