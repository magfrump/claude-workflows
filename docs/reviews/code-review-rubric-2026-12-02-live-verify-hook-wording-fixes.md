Commit: e0b1a01a

# Code Review Rubric: docs/live-verify-hook-wording-fixes

**Scope:** pass 1 97935398..bc2daee9 (full branch, `--loop-pass`); pass 2 bc2daee9..e0b1a01a (`--loop-pass` delta) | **Reviewed:** 2026-12-02 | **Status: 🟡 fixes pending re-review** — pass 2's amber fixed, final confirming pass next

Fact-check runs: 1, 1

Fact-check reports: pass 1 k=1 (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md`); pass 2 k=1 (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md`).

Iteration 2 of 3 (loop pass on the delta: fact-check k=1 and the security critic, dispatched together; the critic was told the fact-check was not in hand). Earlier: iteration 1 of 3 (fact-check k=1, then the security critic). Delivery mode: self-read (each agent ran its pass's `git diff`). Override log: no prior overrides matched this diff.

## 🔴 Must Fix

None. No fact-check Incorrect or Stale claim; no short-circuit.

## 🟡 Must Address

| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| A1 | New `-a`/`--all` parenthetical promised coverage the pattern does not give: `git commit -am"msg"`, `git commit -a;` and `--all&&` commit an unstaged gated change with no refusal (executed) | security-reviewer finding 1 (Medium) | `hooks/live-verify-gate.sh:53-56`, both guides, research doc | Fixed: wording says "stands as its own word"; the header's miss list names `-am"msg"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle |
| A2 | "carries `-a` or `--all`" omitted the `-am` cluster the pattern also matches | fact-check claims 14b, 15b, 16b (Mostly accurate) | hook :54, both guides | Fixed with A1 |
| A3 | Research doc cited the digest at line 296; computed on 295, pinned on 296 | fact-check claim (Mostly accurate) | research doc line 11 | Fixed: "lines 295-296" |
| A4 | A1's fix, "stands as its own word", reads as a shell word: a quoted `"-a"` (executed: not seen) and `-a;` are shell words the pattern misses, and the miss list implied the quoted form is caught | fact-check pass 2 claims 6b, 6c, 8b (Mostly accurate); security pass 2 finding 1 (Low) | hook :54-56, :72-75, both guides | Fixed: the wording states the delimiter ("a blank, or the start or end, on each side"); the miss list names `"-a"` and says "a quote or punctuation touches" |
| A5 | Research doc glossed Q-379 [1] as "write the trailer on every gated commit"; its text is "leave it, say so, watch"; and cited the repo rule for the pre-mortem, which covers gated files, not the hook | fact-check pass 2 claim (Verified, medium, with caveats) | research doc, For the dev cycle | Fixed |

## 🟢 Consider

None.

## ⏭️ Skipped Core Critics

- performance-reviewer: copy-only diff (comments and prose); no fact-check claim in its domain.
- api-consistency-reviewer: no public surface touched (no flag, signature, schema or export).

## 🧩 Composition check

Pass 2: one cluster (`hooks/live-verify-gate.sh:54-56`, fact-check 8b and security finding 1): one root, the ambiguous "own word"; both fragments state it with its fix (row A4).

Pass 1: one cluster qualified (`hooks/live-verify-gate.sh:53-56`, fact-check claim 16b and security finding 1): one root, the parenthetical's unqualified "carries `-a`", which both fragments state with its fix; recorded as distinct rows A1/A2 with one fix.
