Commit: 36f4deee

# Performance Review: chore/retire-self-improvement (pass 3, final confirming pass)

**Scope:** branch diff `git diff d077d614...HEAD` at HEAD 36f4deee; delta since pass 2 is `git diff 30aa4603..36f4deee`
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check pass 3, k=3 (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3.md`); previous passes `performance-review-2026-12-06-retire-si-removal.md` (at 053c9a62) and `...-final.md` (at 30aa4603); rubric `code-review-rubric-2026-12-06-chore-retire-self-improvement.md`

## Data Flow and Hot Paths

**Legibility-target:** for-orchestrator-synthesis

The branch is still mostly deletion: the self-improvement loop, its libraries, 23 bats suites and health check 10. None of it is on a request path. Everything performance-relevant is developer or CI tooling, so it is all cold-path under the skill's hot-path gate.

Two commits landed since pass 2. `dd782693` adds review reports only. `36f4deee` edits `.shellcheckrc` (comment lines only), `CLAUDE.md`, `docs/decisions/log.md`, `guides/cross-project-setup.md`, the research doc, `scripts/hermeticity/adapters/README.md` (prose) and one line of `scripts/hermeticity/adapters/bash.json`. That one line is the value of the `_search_dirs_comment` key. The lint reads only `search_dirs` from that object (`scripts/hermeticity-lint:597`, `:622`, both `cfg.get("search_dirs", [])`), and the file still parses as JSON (checked with `json.load`). So the executable surface is the same as in passes 1 and 2. The one added runtime cost is still the `test/skills` entry in `search_dirs`.

The new comment wording now describes the cost model that passes 1 and 2 measured: the basename lookup runs for every reference, on top of resolution relative to the referring file (`scripts/hermeticity-lint:584-600`), so each dir added widens every suite's closure. Stage 1's Claim 1 notes that the older "fallback" wording at `README.md:50-53`, `bash.json:24` and the lint docstring at `:569` now contradicts it. That is a comment-accuracy issue owned by Stage 1, and the cost does not depend on it.

Re-measured on this host at HEAD 36f4deee (load average about 2.3–2.4):

| Run | Wall time | Exit |
|---|---|---|
| whole-tree `hermeticity-lint --root <tree> --lang bash`, ×3 | 10.84 (first run, cold cache), 8.08, 7.93 s | 0 (138 test files, no unstubbed network spawns) |
| `--closure test/generate-reports.bats` (anchor 1) | 0.09 s | 0, reports `test/skills/generate-reports.bash  spawns: claude` |
| `--closure test/lite-review-fix-drift-prompt.bats` (anchor 2) | 0.03 s | 0 |
| `bats -f anchor test/hermeticity-lint.bats` (3 anchors) | 8 s total | 0, 3/3 ok |

The warm runs match pass 2 (7.99–8.13 s) and pass 1 (7.66–8.34 s). The first run was a cache warm-up outlier.

## Findings

#### `test/skills` in `search_dirs` adds a small, linear closure cost (carried forward; no change since pass 2)

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Move:** Count the hidden multiplications
**Classification:** Micro (3 extra `is_file()` calls per reference token, plus one extra closure member read per affected suite) / Cold path (test-time lint)
**Confidence:** High
**Baseline:** whole-tree bash lint 7.93–8.08 s (warm) at HEAD 36f4deee (this host, 2026-12-06, load avg about 2.3); pass 1 measured 7.09–7.83 s with `test/skills` removed from `search_dirs`
**Legibility-target:** for-author
**Evidence:**
```
    "_search_dirs_comment": "test/skills is here so generate-reports.bats's GEN=\"$TEST_TMPDIR/test/skills/generate-reports.bash\" (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors. The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source), so a network call added there turns all of them red at once. The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included) on top of the resolution relative to the referring file, so each dir added widens every suite's closure.",
    "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```

Pass 1 counted 70 extra closure members (339 → 409 across 138 suites, 66 of them `runner-contract.bash`) and about +0.5 s on an approximately 8 s whole-tree lint. No executable line has changed since, and the warm timings match, so that cost stands. It is linear in suite count, since each suite's closure is computed on its own. The whole-tree lint runs about three times per full test run, about 1.5 s in total, against the several seconds per run the deletions saved. The comment edit pass 1 recommended (mention the `runner-contract.bash` fan-out) landed in 30aa4603. 36f4deee goes further and now states that each added dir widens every suite's closure, which is exactly the cost model behind this finding.

**Recommendation:** None.

## Earlier findings: status at 36f4deee

**Legibility-target:** for-orchestrator-synthesis

- Pass 1, finding 1 (comment does not mention the 66-suite `runner-contract.bash` fan-out): **fixed** in 30aa4603, still present at 36f4deee (bash.json:29, quoted above).
- Pass 2, finding 1 (same cost, carried forward as Informational with no action): **unchanged**. It is restated above and needs no action.

## Endorsements (evidence-gated)

- Of the two closure anchors that replaced the three `round-log-functions.bats` closure runs, each lints one suite. They measured 0.09 s and 0.03 s, so they cost almost nothing next to the single whole-tree anchor run. [read: test/hermeticity-lint.bats:891-919]
- The 36f4deee edit to `bash.json` changes only the `_search_dirs_comment` string, and the lint reads only `search_dirs` from that object, so the edit has no runtime effect. [read: scripts/hermeticity-lint:584-600, :622]
- Claim: the deleted 23 suites (338 `@test` cases) shorten a full bats run by the time those cases took. No full-suite timing was measured in this pass. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `test/skills` search dir: about +0.5 s per whole-tree lint, linear in suite count; the cost model is now documented in the adapter comment | Informational | `scripts/hermeticity/adapters/bash.json:29-30` | High |

## Overall Assessment

**Legibility-target:** for-orchestrator-synthesis

The performance posture is unchanged across all three passes and is neutral to positive. Since pass 2, only comments, docs and review reports have changed. The executable surface is the same, and the re-measured timings at HEAD match the earlier ones. The one added cost, one more `search_dirs` entry, is linear and test-time only, and it is small next to what the deleted suites and the retired health check saved. The adapter comment now documents it accurately. Nothing needs to change before merge, and no profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): A performance review saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/performance-review-2026-12-06-retire-si-removal-p3.md, structured per the performance-reviewer skill, first line `Commit: 36f4deee`.
- Answered: yes
- Out of scope: Stage-1 comment-accuracy clusters (the "fallback" wording at README.md:50-53, bash.json:24 and hermeticity-lint:569; FP-023 vs FP-168; "two live `claude -p`"; the `si-morning-summary.sh` "consumes" line)
- Escalate: nothing
