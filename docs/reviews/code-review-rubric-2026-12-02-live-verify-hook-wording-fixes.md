Commit: bc2daee9

# Code Review Rubric: docs/live-verify-hook-wording-fixes

**Scope:** pass 1 97935398..bc2daee9 (full branch, `--loop-pass`) | **Reviewed:** 2026-12-02 | **Status: 🟡 fixes pending re-review** — 1 amber, 2 Mostly accurate items fixed after pass 1

Fact-check runs: 1

Fact-check reports: pass 1 k=1 (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md`).

Iteration 1 of 3 (loop pass: fact-check k=1, then the security critic). Delivery mode: self-read (each agent ran `git diff 97935398..bc2daee9`). Override log: no prior overrides matched this diff.

## 🔴 Must Fix

None. No fact-check Incorrect or Stale claim; no short-circuit.

## 🟡 Must Address

| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| A1 | New `-a`/`--all` parenthetical promised coverage the pattern does not give: `git commit -am"msg"`, `git commit -a;` and `--all&&` commit an unstaged gated change with no refusal (executed) | security-reviewer finding 1 (Medium) | `hooks/live-verify-gate.sh:53-56`, both guides, research doc | Fixed: wording says "stands as its own word"; the header's miss list names `-am"msg"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle |
| A2 | "carries `-a` or `--all`" omitted the `-am` cluster the pattern also matches | fact-check claims 14b, 15b, 16b (Mostly accurate) | hook :54, both guides | Fixed with A1 |
| A3 | Research doc cited the digest at line 296; computed on 295, pinned on 296 | fact-check claim (Mostly accurate) | research doc line 11 | Fixed: "lines 295-296" |

## 🟢 Consider

None.

## ⏭️ Skipped Core Critics

- performance-reviewer: copy-only diff (comments and prose); no fact-check claim in its domain.
- api-consistency-reviewer: no public surface touched (no flag, signature, schema or export).

## 🧩 Composition check

One cluster qualified (`hooks/live-verify-gate.sh:53-56`, fact-check claim 16b and security finding 1): one root, the parenthetical's unqualified "carries `-a`", which both fragments state with its fix; recorded as distinct rows A1/A2 with one fix.
