Commit: 30aa4603

# Performance Review: chore/retire-self-improvement (final confirming pass)

**Scope:** branch diff `git diff d077d614...HEAD` (70 files, +1789 / -11015, most of the additions are review reports)
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check, final pass k=3 (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r{1,2,3}.md`); previous pass `docs/reviews/performance-review-2026-12-06-retire-si-removal.md` (at 053c9a62)

## Data Flow and Hot Paths

The branch is still mostly a deletion: the self-improvement loop, its libraries, 23 bats suites, and health check 10 (`check_feature_integration`). None of it is on a request path. Everything performance-relevant is developer or CI tooling, which is cold-path under the skill's gate.

Since the previous pass (053c9a62), two commits landed: `a3740e8f`, which adds review reports only, and `30aa4603`, which edits comments and docs. `git diff 053c9a62..HEAD -- scripts/ test/ hooks/ .shellcheckrc` shows only comment and docstring lines changed: `.shellcheckrc` comment, `health-check.sh:482-484` comment, `adapters/README.md`, the `_search_dirs_comment` key in `bash.json`, `lite-review.py` docstring, and two helper-header comments. The executable surface is identical to the one the previous pass measured. The only added runtime work is still the one `search_dirs` entry (`test/skills`) in the bash adapter. `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-600`) calls `is_file()` `len(search_dirs) × len(extensions)` times for each reference token, so the new dir adds 3 stats per token. It also adds `test/skills` files as closure members wherever a basename matches.

Re-measured on this host at HEAD 30aa4603, load average about 1.7–2.0 (lower than the previous pass's about 3.2):

| Run | Wall time | Exit |
|---|---|---|
| whole-tree `hermeticity-lint --root <tree> --lang bash`, ×3 | 8.13, 7.99, 8.02 s | 0 (138 test files, no unstubbed spawns) |
| `--closure test/generate-reports.bats` (anchor 1) | 0.09 s | 0 |
| `--closure test/lite-review-fix-drift-prompt.bats` (anchor 2) | 0.03 s | 0 |

These match the previous pass's HEAD figures (7.66–8.34 s) and stay below its base-tree figures (11.05–12.66 s, measured under heavier load).

## Findings

#### `test/skills` in `search_dirs` adds a small, linear closure cost (carried forward, now documented)

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Move:** Count the hidden multiplications
**Classification:** Micro (one extra file read per affected suite closure, plus 3 `is_file()` calls per reference token) / Cold path (test-time lint)
**Confidence:** High
**Baseline:** whole-tree bash lint 7.99–8.13 s at HEAD 30aa4603 (3 runs, this host, 2026-12-06, load avg about 1.7–2.0); previous pass measured 7.09–7.83 s with `test/skills` removed from `search_dirs` (noisy, load avg about 3.2)
**Legibility-target:** for-author
**Evidence:**
```
    "_search_dirs_comment": "test/skills is here so generate-reports.bats's GEN=\"$TEST_TMPDIR/test/skills/generate-reports.bash\" (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors. The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source), so a network call added there turns all of them red at once. It is a fallback, not the rule below: resolution relative to the referring file still comes first.",
    "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```

The previous pass counted 70 extra closure members (339 → 409 across 138 suites), 66 of them `runner-contract.bash`, and measured about +0.5 s on an approximately 8 s whole-tree lint. No executable line has changed since, so that cost stands. It grows linearly with suite count: each suite's closure is computed independently, with no quadratic term. The whole-tree lint runs about three times per full test run (`test/fixture-hermeticity.bats` twice, plus the third anchor in `test/hermeticity-lint.bats`). The total is about 1.5 s against the several seconds per run that the deletions saved. The previous pass recommended mentioning the `runner-contract.bash` fan-out in the comment, and `30aa4603` has done so. Nothing is left to act on.

**Recommendation:** None. The Stage-1 note that `search_dirs` is additive rather than "only the fallback" (`scripts/hermeticity-lint:584-600`) is a comment-accuracy issue owned by Stage 1. It does not change the cost above, because the cost is the same whichever wording the comment uses.

## Endorsements (evidence-gated)

- The two closure anchors that replaced the three `round-log-functions.bats` closure runs each lint one suite. They measured 0.09 s and 0.03 s, so they cost almost nothing next to the single whole-tree anchor run. [read: test/hermeticity-lint.bats:891-919]
- Removing `check_feature_integration` removes one `find scripts -exec cat` plus one grep per si-functions.sh function from every health-check run, and nothing replaced it. [read: d077d614:scripts/health-check.sh, the removed `check_feature_integration` hunk and the `main()` call-list hunk]
- Claim: the deleted 23 suites (338 `@test` cases) shorten a full bats run by the time those cases took. This pass measured no full-suite timing. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `test/skills` search dir: about +0.5 s per whole-tree lint and linear in suite count; fan-out now documented in the adapter comment | Informational | `scripts/hermeticity/adapters/bash.json:29-30` | High |

## Overall Assessment

The performance posture is unchanged since the previous pass and is neutral to positive. The only commits since then edit comments and docs, and the timings re-measured at HEAD match the earlier ones. The one added cost, one more `search_dirs` entry, is linear, runs only at test time, and is small next to what the deleted suites and the retired health check saved. The comment edit the previous pass suggested has landed. Nothing needs to change before merge, and no profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/performance-review-2026-12-06-retire-si-removal-final.md, structured per the performance-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: comment-accuracy findings from Stage 1 (the `search_dirs` "only the fallback" wording, `.shellcheckrc`, `CLAUDE.md:10`, decision-log row 93)
- Escalate: nothing
