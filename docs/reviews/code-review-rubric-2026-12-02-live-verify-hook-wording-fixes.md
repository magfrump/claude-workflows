Commit: 33521bc3
Loop closed at 33521bc3

# Code Review Rubric: docs/live-verify-hook-wording-fixes

**Scope:** pass 1 97935398..bc2daee9 (full branch, `--loop-pass`); pass 2 bc2daee9..e0b1a01a (`--loop-pass` delta); final 97935398..33521bc3 (full branch, no `--loop-pass`) | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 0 red; 2 amber items open, each Acknowledged with an author note (wording only, iteration 3 of 3 reached); single-sample review; absence of findings is not an attestation

Fact-check runs: 1, 1, 3

Fact-check reports: pass 1 k=1 (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md`); pass 2 k=1 (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md`); final k=3 (`docs/reviews/code-fact-check-report-live-verify-wording-final.md`, replicates `-final-r1/-r2/-r3.md`).

Iteration 3 of 3 (final confirming pass, full panel: fact-check k=3 then the security critic; 0 Incorrect, 0 Stale). Earlier: iteration 2 of 3 (loop pass on the delta; fact-check and security dispatched together), iteration 1 of 3 (loop pass, full branch). Delivery mode: self-read (each agent ran its pass's `git diff`). Override log: no prior overrides matched this diff.

## 🔴 Must Fix

None. No fact-check Incorrect or Stale claim in any pass; no short-circuit.

## 🟡 Must Address

| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| A1 | New `-a`/`--all` parenthetical promised coverage the pattern does not give: `git commit -am"msg"`, `git commit -a;` and `--all&&` commit an unstaged gated change with no refusal (executed) | security pass 1 finding 1 (Medium) | `hooks/live-verify-gate.sh:53-56`, both guides, research doc | Fixed: the wording states the delimiter (see A4); the header's miss list names `-am"msg"`, `"-a"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle |
| A2 | "carries `-a` or `--all`" omitted the `-am` cluster the pattern also matches | fact-check pass 1 claims 14b, 15b, 16b (Mostly accurate) | hook :54, both guides | Fixed with A1 |
| A3 | Research doc cited the digest at line 296; computed on 295, pinned on 296 | fact-check pass 1 (Mostly accurate) | research doc line 11 | Fixed: "lines 295-296" |
| A4 | A1's first fix, "stands as its own word", read as a shell word: a quoted `"-a"` (executed: not seen) and `-a;` are shell words the pattern misses | fact-check pass 2 claims 6b, 7b, 8b (Mostly accurate); security pass 2 finding 1 (Low) | hook :54-56, :72-75, both guides | Fixed: "a blank, or the start or end, on each side"; the miss list names `"-a"` |
| A5 | Research doc glossed Q-379 [1] as "write the trailer on every gated commit" (its text: leave it, say so, watch) and cited the wrong rule for the pre-mortem | fact-check pass 2 (Verified with caveats) | research doc, For the dev cycle | Fixed |
| A6 | "the start or end" of the command text: grep matches per line, so the start or end of any line of a multi-line command also counts | final fact-check claim 1 (Mostly accurate, r2; r1/r3 Verified with the same note) | hook :54-56, both guides | Acknowledged. Author note: over-match only, so the hook refuses more than the text says, never less; no reader relies on it wrongly. Revisit when the `-a` pattern is next changed (research doc, For the dev cycle) |
| A7 | Research doc: line 649's second repository is not clean; the follow-up bullet named only the trailing side of the delimiter | final fact-check claims 2, 3 (Mostly accurate); security final finding 2 (Informational) | research doc :10, :44 | Fixed in the research doc after the pass (record only; the bullet now says "on each side" and names `"-a"` and `--all;`) |
| A8 | This rubric's A4 cited pass-2 claim "6c"; it is 7b | final fact-check claim 4 (Mostly accurate) | this rubric, row A4 | Fixed in this record |
| A9 | Commit e0b1a01a's message keeps the superseded "its own word" wording | final fact-check claim 5 (Mostly accurate) | commit e0b1a01a | Acknowledged. Author note: immutable history; the files and 33521bc3's message carry the fixed wording |

## 🟢 Consider

| # | Finding | Source | Status |
|---|---|---|---|
| C1 | The header's miss list names only the `-a` option or cluster; `git commit --all;`, `--all)` and `--all=""` are also let through (executed) | security final finding 1 (Low) | Acknowledged. Author note: the delimiter rule the header states at :54-56 covers it, and the research doc's For the dev cycle bullet now names `--all;`; revisit with the pattern fix |

## ⏭️ Skipped Core Critics

- performance-reviewer: copy-only diff (comments and prose); no fact-check claim in its domain.
- api-consistency-reviewer: no public surface touched (no flag, signature, schema or export).

## 🧩 Composition check

Final: one cluster (`hooks/live-verify-gate.sh:54-56,72-75`, final fact-check claim 1 and security final finding 1): distinct defects (one is a safe-direction over-match on multi-line text, the other an unnamed `--all` miss; each states its own fix).

Pass 2: one cluster (`hooks/live-verify-gate.sh:54-56`, fact-check 8b and security finding 1): one root, the ambiguous "own word"; both fragments state it with its fix (row A4).

Pass 1: one cluster (`hooks/live-verify-gate.sh:53-56`, fact-check claim 16b and security finding 1): one root, the parenthetical's unqualified "carries `-a`"; recorded as rows A1/A2 with one fix.
