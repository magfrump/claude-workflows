Commit: 053c9a62

# Performance Review: chore/retire-self-improvement

**Scope:** branch diff `git diff d077d614...HEAD` (61 files, +259 / -11010)
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check summary (k=1, 36 claims), `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md`

## Data Flow and Hot Paths

Almost all of this change is deletion: the self-improvement loop, its libraries, 23 bats suites (338 `@test` cases), health check 10 (`check_feature_integration`) and some doc rewording. None of it is a request path. Everything performance-relevant is developer or CI tooling, which makes it cold-path by the skill's gate.

The only new work is one entry in the bash adapter's closure `search_dirs` (`test/skills`). `scripts/hermeticity-lint` computes a closure for each suite, with no cache shared between suites. For each referenced token in each closure member, `_resolve_basename_in_dirs` makes `len(search_dirs) × len(extensions)` `is_file()` calls. The new dir therefore adds 3 stats per reference, and it pulls in any `test/skills` file whose basename matches a reference that could not be resolved before. Whole-tree lint runs about three times per full test run: `test/fixture-hermeticity.bats:22` and `:33`, and the third anchor at `test/hermeticity-lint.bats:912`. The two closure anchors run `--closure` on a single suite each, and their cost is negligible.

Measurements were taken on this host while other work kept the load average at about 3.2, so treat them as noisy. Each figure is wall time across 3 runs of `hermeticity-lint --root <tree> --lang bash`:

| Tree / adapter | Runs (s) |
|---|---|
| base `d077d614` | 11.05, 12.66, 12.39 |
| HEAD with `test/skills` removed from `search_dirs` | 10.58 (outlier), 7.83, 7.09 |
| HEAD as shipped | 8.34, 8.30, 7.66 |

Closure sizes, summed over all suites:

| Tree | Suites | Closure members (total) |
|---|---|---|
| base | 161 | 476 |
| HEAD without `test/skills` | 138 | 339 |
| HEAD | 138 | 409 |

## Findings

#### Closure fan-out from `test/skills`: `runner-contract.bash` now joins 66 suites' reach

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:30`, `test/skills/eval-helpers.bash:11`
**Move:** Count the hidden multiplications
**Classification:** Micro (one extra 275-line file read and comment-stripped per affected suite) / Cold path (test-time lint)
**Confidence:** High (counted with the lint's own `closure()`, scratch harness `diffc.py`)
**Baseline:** whole-tree bash lint 7.66–8.34 s at HEAD vs 7.09–7.83 s without `test/skills` (3 runs each, this host, 2026-12-06, load avg ~3.2; noisy)
**Legibility-target:** for-author
**Evidence:**
```
    "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```
```
source "$EVAL_HELPERS_DIR/runner-contract.bash"
```

The new dir adds 70 closure members across the tree, a 21% increase (339 → 409). Of those, 66 come from `test/skills/runner-contract.bash`. Every eval suite loads `eval-helpers.bash`, whose variable-built `source "$EVAL_HELPERS_DIR/runner-contract.bash"` now resolves by basename. Before this change it resolved to nothing. The other 4 members are `generate-reports.bash` and `malformed-transcripts.bash`, 2 suites each, which is the intended anchor reach. The cost is real but small: roughly +0.5 s on an approximately 8 s whole-tree lint, three times per full test run. It is also linear in suite count. Each suite's closure is recomputed independently, so it costs O(suites × closure size) with no blow-up.

This is also a coverage change that the `_search_dirs_comment` does not mention. The comment justifies the dir only by the `generate-reports.bats` anchor. In fact the lint now follows a real `source` edge in 66 eval suites that it did not see before. That is correct behaviour, because `runner-contract.bash` spawns nothing and the tree stays green. But if a network call is ever added to `runner-contract.bash`, all 66 suites go red together.

**Recommendation:** No performance action needed. Optionally, extend `_search_dirs_comment` to say that the dir also brings `eval-helpers.bash`'s `runner-contract.bash` source into every eval suite's reach, so a future reader knows why 66 suites share one closure member.

## Endorsements (evidence-gated)

- The two remaining closure anchors at `test/hermeticity-lint.bats:891-910` each run `--closure` on one suite rather than a whole-tree lint. The anchor set now has one whole-tree run (`:912`), the same as base, and one closure run fewer. [read: test/hermeticity-lint.bats:891-919]
- Removing health check 10 removes a `find … -exec cat` over `scripts/` plus one grep per si-functions.sh function from every health-check run. [read: d077d614:scripts/health-check.sh check_feature_integration, the removed hunk]
- Claim: deleting 23 suites (338 `@test` cases, 161 → 138 lint-discovered suites, closure members 476 → 339 before the new dir) is why the whole-tree lint fell from about 11–12.7 s to about 7.7–8.3 s on this host. The net effect of the branch on lint time is therefore negative even with `test/skills` added. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `test/skills` adds 70 closure members (66 × `runner-contract.bash`), about +0.5 s per whole-tree lint; the comment does not mention the coverage widening | Informational | `scripts/hermeticity/adapters/bash.json:30` | High |

## Overall Assessment

The performance posture is neutral to positive. This is a deletion that also makes the test suite cheaper. The single added cost, one more search dir in the closure resolver, is linear and bounded by the repo's file count. It runs only at test time and costs roughly half a second per whole-tree lint, while the deletions saved about 3–4 s per lint and removed 338 test cases. Nothing needs fixing before merge. The one point worth a comment edit is that the new dir quietly widens the lint's reach into 66 eval suites through `eval-helpers.bash`. The extra reach is correct, but the adapter comment does not mention it. The host was under load during these measurements, so the timing deltas are indicative only.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/performance-review-2026-12-06-retire-si-removal.md, structured per the performance-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: the fact-check's comment inaccuracies (health-check.sh:482-484 and others) are owned by Stage 1.
- Escalate: nothing
