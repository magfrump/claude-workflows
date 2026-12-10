Commit: d60148b1

# API Consistency Review — test/q429-flake-git-config-gaps (pass 1)

**Scope:** `git diff f54fe7db..d60148b1 -- test/` (test/scripts/board.bats, test/hooks/hermetic-git.bats, test/cc-isolated-functions.bats)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-pass1-2026-12-10-q429-flake-and-git-config-gaps.md (21 claims, 0 Incorrect/Stale)

This diff changes tests only. Its "public surface" is the conventions other suites share: helper names and shapes, the network-shim idiom, test-name labels, and the listing format used to show nothing was written. No product interface, shared helper (`test/hooks/hermetic-git.bash`, `test/lib/*`) or setup() changes, so no consumer can break.

## Baseline Conventions

- **Network shims.** Every existing shim of `claude curl gh wget` writes a `/bin/sh` script that appends `"<bin> $*"` to a record file and exits 97, then puts the directory first on PATH. All of them do this in `setup()`: `test/scripts/board.bats:19-24` (directory `shim`, record in `$SENTINEL`, failure text `a network tool was called:` at :30) and `test/cc-first-open.bats:15-21` (directory `bin`, record `called`). The repo's CLAUDE.md asks for a shim "in `setup()`", and `scripts/hermeticity-lint` accepts a shim anywhere in the suite text that runs (`lint_file`, around :913). Before this diff, no suite had a shared helper for it.
- **Exit-scan case names** in `test/cc-isolated-functions.bats` read `exit scan <label>: <claim>`. The label is `(e)` or `(f)`, or a bare probe label like `N5` or `P*` whose meaning is given in a block comment (:2263-2264). Cases about the runner's own config say `YOUR`, as in :2152.
- **hermetic-git.bats case names** are sentences with an optional ID in parentheses at the end: `(Q-439)` at :184.
- **Exit-scan marker checks** are written inline as `[ -z "$(ls -A "$TEST_TMPDIR/ran")" ]`, 10 times between :1676 and :2149. The `no_ran` helper is only used after its definition at :2267.
- **Listing comparisons that must not change** use an absolute time style: `--time-style=+%s.%N` (`test/scripts/approval-reask-scan.bats:312`) or `full-iso` (`test/scripts/live-verify-trailer-scan.bats:283`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `net_shims` | helper function | `smart_devcontainer_stub`, `session_stub`, `stub_pgrep`; board.bats's inline shim block in setup() | `test/cc-isolated-functions.bats:1339,2712`, `test/install-host.bats:47`, `test/scripts/board.bats:19-24` | Consistent enough: the file mixes `*_stub` and `stub_*`. It is the first named helper for the four network tools, which sets a precedent nobody else uses (Finding 2) |
| `no_net` | helper function | `no_ran` (same file), `notemp` (board.bats) | `test/cc-isolated-functions.bats:2267`, `test/scripts/board.bats:592` | Consistent: matches the `no_<thing>` shape of a nothing-happened check |
| `$TEST_TMPDIR/netshim`, `$T/netshim` | fixture directory | `$BATS_TEST_TMPDIR/shim`, `$TEST_TMPDIR/bin` | `test/scripts/board.bats:20`, `test/cc-first-open.bats:15` | Minor drift (Finding 1) |
| `network-called` record file | fixture file | `$BATS_TEST_TMPDIR/network-called` (`SENTINEL`), `$TEST_TMPDIR/called` | `test/scripts/board.bats:19`, `test/cc-first-open.bats:18` | Consistent with board.bats |
| `a network tool ran:` | failure message | `a network tool was called:` | `test/scripts/board.bats:30` | Minor drift (Finding 1) |
| `exit scan C4: YOUR absolute global core.hooksPath …` | test name | `exit scan (e): a relative core.hooksPath in YOUR global config …`, `exit scan N5: …` | `test/cc-isolated-functions.bats:2152,2271` | Consistent: bare label like N5, and `YOUR` like (e). The label is explained at :2163 |
| `exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) …` | test name | same as above | same | Consistent |
| `… runs no hook in a pinned fixture (C4)` | test name | `… inherited GIT_DIR alone (Q-439)` | `test/hooks/hermetic-git.bats:184` | Shape is consistent. The label is not explained in this file (Finding 4) |
| `owner/hooks`, `owner-hook-ran`, `ctl`, `fixture` | fixture paths in a case | `victim`, `elsewhere`, `inner-tmp` | `test/hooks/hermetic-git.bats:38-130` | Consistent: short nouns under `$T` |
| `--time-style=+%s.%N` (board.bats, 6 calls) | listing format | `ls -ld --time-style=+%s.%N`, `ls -lAR --time-style=full-iso` | `test/scripts/approval-reask-scan.bats:312`, `test/scripts/live-verify-trailer-scan.bats:283` | Consistent: same format as the prior art the PR cites |

## Findings

#### 1. The new network shims drift from board.bats in directory name and failure message

**Severity:** Minor
**Location:** `test/cc-isolated-functions.bats:2166-2175`, `test/hooks/hermetic-git.bats:138-143,160`
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: shim directory `shim`, record in `network-called`, failure text `a network tool was called:` used in `test/scripts/board.bats:19-24,30`

Evidence: `mkdir -p "$TEST_TMPDIR/netshim"` … `no_net() { … echo "a network tool ran:"; …` (cc-isolated-functions.bats). Compare `S="$BATS_TEST_TMPDIR/shim"` and `echo "a network tool was called:"` (board.bats:20,30).

The shim mechanism is the same: the same printf body, exit 97 and record file. Only the directory name and the failure text differ. Someone grepping a failed run for board.bats's message, or for the `shim` directory, will miss these two suites. The cost is small, since the precedents themselves differ (cc-first-open.bats uses `bin` and `called`).

**Recommendation:** Optional. Use board.bats's message `a network tool was called:` so a single grep finds every suite's network-shim failure. The directory name can stay.

#### 2. The same shim block is written twice in this diff, though both suites already load one helper

**Severity:** Minor
**Location:** `test/cc-isolated-functions.bats:2166-2175`, `test/hooks/hermetic-git.bats:137-143,160`
**Move:** 1 / 3 (baseline, shared contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$TEST_TMPDIR" > "$TEST_TMPDIR/netshim/$b"` (cc-isolated-functions.bats:2170) and `printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$T" > "$T/netshim/$b"` (hermetic-git.bats:140).

cc-isolated-functions.bats factors the shim into `net_shims` and `no_net`. hermetic-git.bats inlines the same lines and the same check in its case body. Both suites already load `test/hooks/hermetic-git.bash` (cc-isolated-functions.bats:19, hermetic-git.bats:18), and the brief's Paths line allows edits to it. A helper there taking the directory as an argument would serve both with no new `load`. Adding a function that nobody calls does not change the five other suites that load that helper. That differs from the 2026-12-08 Won't-Fix, which was about changing what the helper does. Against it: hermetic-git.bash exists to pin git, and a network shim is a different concern. With two copies in one diff, the next suite that copies one will pick one of two shapes.

**Recommendation:** Either move `net_shims DIR` / `no_net DIR` into `test/hooks/hermetic-git.bash` and call them from both suites, or leave it and note in the research doc that the copy is deliberate. Accept either one without another fix round.

#### 3. The shims are in the case bodies, not setup(), and the comments explaining why don't quite match CLAUDE.md

**Severity:** Minor
**Location:** `test/hooks/hermetic-git.bats:135-136`, `test/cc-isolated-functions.bats:2163-2165`
**Move:** 3 (consumer contract: the repo rule is the contract)
**Confidence:** High
**Legibility-target:** for-author

Evidence: `# shimmed to record and fail, as CLAUDE.md asks.` (hermetic-git.bats:135-136). `# shim the network tools themselves, so neither depends on setup() doing it:` (cc-isolated-functions.bats:2164). CLAUDE.md says: "Stub `claude`, `curl`, `gh` and `wget` in `setup()` with a PATH shim, or carry `# @network: allowed`".

Every existing shim of the four tools is in `setup()` (board.bats:19-24, cc-first-open.bats:15-21). These two suites shim inside the cases, so only the new cases change, which is a reasonable choice under the brief's "every new or changed test". The fact-check rated the "as CLAUDE.md asks" claim Mostly accurate for this reason. The cc-isolated comment gives a different reason ("so neither depends on setup() doing it"). Read literally, that is not what separates the two options, because a shim in setup() wouldn't depend on anything either. The real reason is that it scopes the change to the new cases. I ran `scripts/hermeticity-lint --root <worktree>`: "140 test file(s) checked, no unstubbed network spawns." The lint accepts the placement, so this finding is about wording.

**Recommendation:** Change both comments to say what is true: CLAUDE.md asks for setup(), and these cases shim in their own body so the rest of the suite is unchanged. For hermetic-git.bats, for example: "shimmed in the case body, not setup(), so only this case changes".

#### 4. The `(C4)` label in hermetic-git.bats is not explained in that file

**Severity:** Informational
**Location:** `test/hooks/hermetic-git.bats:132`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: a label in a test name is explained by a nearby comment that gives the doc it comes from, used in `test/cc-isolated-functions.bats:2163` (C4 → `docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md`) and `test/cc-isolated-functions.bats:2263-2264` (N*/P* → `docs/reviews/code-fact-check-report-r{1,2,3}.md`)

Evidence: `@test "a caller's global core.hooksPath outside the checkout runs no hook in a pinned fixture (C4)" {`. The case's comment names Q-439 but not C4.

The neighbouring `(Q-439)` suffix uses a repo-wide ID. `C4` is a row label from one review rubric. A reader of hermetic-git.bats alone can't tell what it refers to, while the sister case in cc-isolated-functions.bats gives the rubric path.

**Recommendation:** Add the rubric path to the case's first comment line, e.g. "C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md".

#### 5. board.bats repeats the listing command six times; its comment says they match but nothing enforces it

**Severity:** Informational
**Location:** `test/scripts/board.bats:447-453,595-598,620-622`
**Move:** 1 (baseline)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence: `# … The three listings in this file share this style.` followed by six copies of `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"`.

Today the comment is true: all six calls are identical. The flake came from the listing's format, and a seventh copy written later without the flag would bring it back. A small local helper would keep the copies the same, the way `refused` and `notemp` already work in this file. This is outside the brief's minimal fix, so it is not a fix-round item.

**Recommendation:** None required for this PR. Note it for a later cleanup of board.bats if one happens.

## What Looks Good

- `--time-style=+%s.%N` matches the prior art the PR cites (`test/scripts/approval-reask-scan.bats:312`), and it is applied to every listing comparison in board.bats. No call was missed.
- The test names follow each file's own labels: `exit scan C4:` matches `exit scan N5:`, `YOUR` matches the `(e)` case at :2152, and the `(C4)` suffix has the same shape as `(Q-439)`.
- `no_net` follows the `no_<thing>` shape of `no_ran`. The inline `[ -z "$(ls -A "$TEST_TMPDIR/ran")" ]` checks match the ten above them. Inline is right there, because `no_ran` is defined later in the file.
- The shim bodies have the same behaviour as board.bats's (record `"<bin> $*"`, exit 97), so a network call fails the case and is visible.
- No shared helper or setup() changed, so the five other suites that load `hermetic-git.bash` see no difference. This respects the 2026-12-08 Won't-Fix.
- The hermeticity lint is clean on the whole repo at d60148b1.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Shim directory name and failure message drift from board.bats | Minor | `test/cc-isolated-functions.bats:2166-2175`, `test/hooks/hermetic-git.bats:138-160` | Medium |
| 2 | Shim block written twice; a shared helper in `hermetic-git.bash` would serve both | Minor | `test/cc-isolated-functions.bats:2166-2175`, `test/hooks/hermetic-git.bats:137-160` | Medium |
| 3 | Shims are in the case bodies, not setup(); comments don't quite match CLAUDE.md | Minor | `test/hooks/hermetic-git.bats:135-136`, `test/cc-isolated-functions.bats:2163-2165` | High |
| 4 | `(C4)` label not explained in hermetic-git.bats | Informational | `test/hooks/hermetic-git.bats:132` | Medium |
| 5 | Six copies of the listing command; the "share this style" comment is not enforced | Informational | `test/scripts/board.bats:447-622` | Medium |

## Overall Assessment

The diff follows the conventions of the suites around it. The time-style fix copies the cited prior art exactly, the new case names use each file's own labels, and the new helpers follow the `no_<thing>` shape. Nothing breaks, because no shared helper or setup() changed. All five findings can be fixed in place in a few lines and none blocks a merge. The most useful is Finding 3: two comments give a slightly wrong reason for shimming in the case body, which the fact-check also flagged. Findings 1 and 2 are about whether this diff becomes the second, divergent template for network shims in the repo.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/api-consistency-review-pass1-2026-12-10-q429-flake-and-git-config-gaps.md (first line `Commit: d60148b1`), structured per the api-consistency-reviewer skill.
- Answered: yes. All changed test surface reviewed against sibling suites, with a name audit and 5 findings (3 Minor, 2 Informational).
- Out of scope: whether the C4 cases are correct (fact-check and other critics), and the enforcement file `devcontainer-config/cc-exit-scan.sh`. I did not run bats; the only command I ran was the hermeticity lint.
- Escalate: nothing
- Decisions I made: treated the shared test conventions (shim idiom, test-name labels, CLAUDE.md's setup() rule) as the "public surface" because the diff has no product API; graded Finding 2 Minor rather than Inconsistent because there was no shared shim helper before.
