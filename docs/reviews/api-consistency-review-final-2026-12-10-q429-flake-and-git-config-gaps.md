Commit: 38555170

# API Consistency Review — test/q429-flake-git-config-gaps (final confirming pass)

**Scope:** `git diff f54fe7db..38555170 -- test/ docs/working/` (test/scripts/board.bats, test/hooks/hermetic-git.bats, test/cc-isolated-functions.bats, docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-final-2026-12-10-q429-flake-and-git-config-gaps.md (k=3 merged); advisory: docs/reviews/api-consistency-review-pass1-2026-12-10-q429-flake-and-git-config-gaps.md

The diff has no product API. As in pass 1, the "public surface" here is the shared test conventions other suites and readers depend on: test-name shapes and labels, helper names, the network-shim idiom, case ordering and the suite prose that describes it, and the listing format.

## Baseline Conventions

- **Network shims** (CLAUDE.md "Tests"): `test/scripts/board.bats:19-24,30` is the closest precedent: `for b in claude curl wget gh`, a `/bin/sh` shim appending `"<tool> $*"` to `network-called`, `exit 97`, and the failure text `a network tool was called:`. `test/cc-first-open.bats:15-21` uses the same shape with `bin`/`called`; `test/cc-verify.bats:13` uses `exit 99` and stderr. All existing shims sit in `setup()`.
- **Test names in cc-isolated-functions.bats:** `exit scan[ <label>]: <claim>`, with labels `(a)`–`(f)`, `N5`, `P1`, `Q-096`; a comment above each labelled group names the doc the label comes from (`:2263-2264`). The owner's settings are written `YOUR` (`:2152`, `:2484`).
- **Exit-scan helpers:** `scan_repo`, `plant_hook` (`:1632-1643`); `no_ran` (`:2269`) is used only after its definition; every earlier case inlines `[ -z "$(ls -A "$TEST_TMPDIR/ran")" ]` (`:1676` … `:2149`). A host global config is faked with `export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"` (`:2154`).
- **Test names in hermetic-git.bats:** `control: …`, `<suite>.bats: … under the same settings …`, a trailing `(Q-439)` label; fixtures are short nouns under `$T`; identity via a local `id=(-c user.name=… -c user.email=…@example.invalid)` array (`:97`).
- **hermetic-git.bats suite prose:** the header (`:3-13`) says the cases "run a few cases of another suite under a caller environment made to break them"; the control case's comment (`:93`) refers to the cases *positionally*: "The three cases after this one prove something only while these settings still bite."
- **Two-time `ls` comparisons:** `test/scripts/approval-reask-scan.bats:312` (`--time-style=+%s.%N`), `test/scripts/live-verify-trailer-scan.bats:283-285` (`--time-style=full-iso`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `exit scan C4: YOUR absolute global core.hooksPath …` | test name | `exit scan (e): a relative core.hooksPath in YOUR global config …`, `exit scan N5: …`, `exit scan Q-096: YOUR global rule …` | `test/cc-isolated-functions.bats:2152,2273,2484` | Consistent: `exit scan <label>:` shape, `YOUR` for the owner's config; the label's source doc is named in the comment above (`:2163`) |
| `exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) …` | test name | same as above | same | Consistent |
| `a caller's global core.hooksPath … in a pinned fixture (C4)` | test name | `… inherited GIT_DIR alone (Q-439)`, `control: each hostile setting …` | `test/hooks/hermetic-git.bats:187,92` | Consistent shape and "a caller's" vocabulary; C4 now explained in the case's first comment line (pass-1 F4 fixed). Placement is Finding 1 |
| `net_shims` | helper function | `plant_hook`, `scan_repo`, `session_stub`, `smart_devcontainer_stub` | `test/cc-isolated-functions.bats:1632-1643,2714,1339` | Consistent: lower_snake verb/noun helper; "shim" matches CLAUDE.md's and board.bats's vocabulary |
| `no_net` | helper function | `no_ran`, `notemp` | `test/cc-isolated-functions.bats:2269`, `test/scripts/board.bats:593` | Consistent: `no_<thing>` predicate returning 1 with a listing, exactly as `no_ran` |
| `netshim/`, `network-called` | fixture paths | `shim/`, `network-called` (board); `bin/`, `called` (cc-first-open) | `test/scripts/board.bats:19-20`, `test/cc-first-open.bats:18` | Consistent: record file and message match board.bats (pass-1 F1 fixed); a separate dir avoids `$TEST_TMPDIR/bin`, which is `CLAUDE_DEVC_BIN_DIR` in cc-isolated's setup (`:40`) |
| `owner/hooks`, `owner-hook-ran`, `ctl`, `fixture`, `owner-hooks`, `system.gitconfig` | fixture paths | `victim`, `elsewhere`, `inner-tmp`; `host.gitconfig` | `test/hooks/hermetic-git.bats:62-130`, `test/cc-isolated-functions.bats:2154` | Consistent |
| `--time-style=+%s.%N` (board.bats, 6 calls) | listing format | `ls -ld --time-style=+%s.%N`, `ls -lAR --time-style=full-iso` | `test/scripts/approval-reask-scan.bats:312`, `test/scripts/live-verify-trailer-scan.bats:283` | Consistent with the cited prior art |

## Findings

#### 1. The new hermetic-git.bats case sits between the control and the cases the control vouches for, so the suite's positional prose now points at the wrong cases

**Severity:** Minor
**Location:** `test/hooks/hermetic-git.bats:92-93` (unchanged comment), `test/hooks/hermetic-git.bats:132` (insertion), `test/hooks/hermetic-git.bats:3-13` (header)
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence: control case, `:93`: `# The three cases after this one prove something only while these settings`. At HEAD the case directly after it is `@test "a caller's global core.hooksPath outside the checkout runs no hook in a pinned fixture (C4)" {` (`:132`), which does not call `hostile_git` or `inner` and carries its own control. Header, `:7-9`: `So the cases here run a few cases of another suite under a caller environment made to break them, and want them to pass`.

The control's comment identifies its dependents by position. Before this branch "the three cases after this one" was already one short (four `hostile_git` cases followed it at f54fe7db: live-verify-gate, guard-trusted-writes, log-usage, cc-isolated-functions; the cc-isolated one was added later without updating the count). Inserting C4 right after the control makes it worse: the first "case after this one" is now one the control says nothing about, and the header's description of what the suite's cases do no longer covers every case. A reader who trusts the comment to tell which cases lose their meaning if the control fails will pick the wrong set. No test outcome changes.

**Recommendation:** Either move the C4 case below the `hostile_git` cases (after `:196`), or keep it and change `:93` to "The hostile_git cases below prove something …" (dropping the count) and add one header sentence for the direct-helper case. Either is a comment/order edit inside the brief's Paths; accept without another review round.

#### 2. The two C4 cases split the `(e)` group in cc-isolated-functions.bats

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:2163-2221`
**Move:** 2 (naming/grouping against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: labelled cases sit in contiguous runs per label (`(a)` `:1962`, `(b)` `:1986-2001`, `(c)` `:2012-2041`, `(d)` `:2055-2097`, `N*`/`P*` after their group comment at `:2263`) used in `test/cc-isolated-functions.bats:1962-2340`

Evidence: `(e)` cases at `:2109`, `:2135`, `:2152`, then `@test "exit scan C4: …"` at `:2178` and `:2196`, then `@test "exit scan (e): even an inert config change (user.name) is reported, not allowlisted"` at `:2223`.

The placement next to the `(e)` relative-hooksPath case is defensible (C4 is its absolute/system sibling), and the group comment names C4's source. But `bats -f 'exit scan \(e\)'` output and a reader scanning by label now see `(e)` interrupted, and the `net_shims`/`no_net` helpers sit mid-group. Cost is small.

**Recommendation:** Optional. Move the C4 block (comment, helpers, two cases) to after the last `(e)` case (`:2230`), before `(f)`. No re-review needed.

#### 3. Pass-1 fixes confirmed; remaining pass-1 items are recorded decisions

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:2163-2176`, `test/hooks/hermetic-git.bats:133-138,163`, `test/scripts/board.bats:447-453`
**Move:** 1 / 3
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `no_net() { … echo "a network tool was called:"; …` (cc-isolated `:2176`) and `echo "a network tool was called:"` (hermetic-git `:163`) match board.bats `:30` (F1 fixed). `# shim the network tools in their own body, not in setup() as CLAUDE.md asks, # so the rest of this suite is unchanged` (cc-isolated `:2164-2165`) and `are shimmed to record and fail in this case's body, not in setup() as CLAUDE.md asks` (hermetic-git `:136-137`) (F3 fixed). `# C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:` (hermetic-git `:133`) (F4 fixed).

F2 (shim block written twice) is Won't-Fix with its reason recorded in the research doc ("For the dev cycle", last bullet) and the rubric; F5 (six listing copies) is deferred, recorded as rubric C6 in the research doc. Neither is re-raised. `scripts/hermeticity-lint --root .` at HEAD: "140 test file(s) checked, no unstubbed network spawns."

**Recommendation:** None.

## What Looks Good

- The shim body, record file, exit code and failure message are byte-for-byte board.bats's idiom, so one grep finds every suite's network-shim failure.
- `no_net` mirrors `no_ran` in name and behaviour; the C4 cases inline the `ls -A …/ran` check exactly as every case above `no_ran`'s definition does.
- `export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"` and `YOUR` wording reuse the `(e)` case's conventions; `unset GIT_CONFIG_NOSYSTEM` follows setup()'s own `unset GIT_TEMPLATE_DIR` pattern of undoing one pin locally.
- The hermetic-git case reuses the suite's `id=(…)` identity array and `$T`-relative short-noun fixtures, and its failure messages follow `caller_untouched`'s "ran N time(s)" phrasing.
- board.bats's six listing calls are identical and match the cited prior art; the comment states the shared style once.
- No helper in `test/hooks/hermetic-git.bash` changed, so the five other suites that load it see no contract change (respects the 2026-12-08 Won't-Fix).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | C4 case inserted between the control and its dependents; positional comment and header drift | Minor | `test/hooks/hermetic-git.bats:93,132,7-9` | High |
| 2 | C4 cases split the `(e)` label group | Informational | `test/cc-isolated-functions.bats:2163-2221` | Medium |
| 3 | Pass-1 F1/F3/F4 fixed; F2/F5 recorded decisions | Informational | multiple | High |

## Overall Assessment

The branch is consistent with the repo's test conventions: names, labels, helper shapes, the network-shim idiom and the listing format all match their nearest neighbours, and every pass-1 fix landed. The one new item is a documentation-drift side effect of where the hermetic-git case was inserted: the control case's positional "three cases after this one" (already stale by one before this branch) now starts at a case it does not cover. It is a comment/order fix inside the brief's Paths with no test or consumer impact, and does not need another review round. Separately, outside API scope and already escalated by the fact-check: the research doc's `## Checks` section still reads `PLACEHOLDER_CHECKS` (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:97`) and should be filled before merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/api-consistency-review-final-2026-12-10-q429-flake-and-git-config-gaps.md (first line `Commit: 38555170`), structured per the api-consistency-reviewer skill.
- Answered: yes. Full branch diff reviewed against sibling suites; name audit plus 3 findings (1 Minor, 2 Informational).
- Out of scope: correctness of the C4 cases and the board fix (fact-check and other critics); `devcontainer-config/cc-exit-scan.sh`. I did not run bats; the only command run was the hermeticity lint (read-only, under `timeout`, exited).
- Escalate: `PLACEHOLDER_CHECKS` in the research doc's Checks section (already flagged by the fact-check).
- Decisions I made: treated suite prose that identifies cases by position as part of the test surface's documented contract (Finding 1); graded it Minor, not Inconsistent, because the count was already stale before this branch and nothing executes against it.
