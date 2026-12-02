Commit: 9e59f2cf

# Code Review Rubric: docs/live-verify-hook-says-what-it-sees

**Scope:** pass 1 a54d6b0e..127bf0c1 (full branch); pass 2 127bf0c1..9e59f2cf (`--loop-pass` delta) | **Reviewed:** 2026-12-01 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) open after the pass-2 fixes; the final confirming pass decides

Fact-check runs: pass 1 k=1 (`docs/reviews/code-fact-check-report-live-verify-hook-says-pass1.md`); pass 2 k=1 (`docs/reviews/code-fact-check-report-live-verify-hook-says-pass2.md`)

Iteration 2 of 3. Pass 2 dispatched the security critic alongside the fact-check rather than after it (both small, comment-only; the critic was told the fact-check was not yet in hand).

Delivery mode: self-read (each agent ran `git diff a54d6b0e..HEAD`). Override log: no prior overrides matched this diff.

## 🔴 Must Fix

None. Every fact-check Incorrect is comment or doc text (🟡 under tier policy T); no short-circuit.

## 🟡 Must Address

| # | Finding | Source | Location | Status |
|---|---|---|---|---|
| A1 | Header "Seen" list read as categorical: pathspec commits (`git commit -m x PATH`) and a trailer's name in prose pass unchecked from the right directory, unnamed; guides tied "write the trailer" to the directory gap only | security-reviewer (Medium) | `hooks/live-verify-gate.sh:54-63`, both guides | Fixed: header says "checked, subject to the exceptions below" with an open-ended list; guides state the rule unconditionally |
| A2 | Header's condition used "repository"; the unit is the worktree (a linked worktree nested below the hook's directory is not seen), and "outside DIR" overlapped the seen SUBDIR case | fact-check claim 18 (Mostly accurate) | `hooks/live-verify-gate.sh:54-57` | Fixed: stated per worktree, nested worktree named |
| A3 | Guides' "from outside DIR goes unchecked" overlapped the subdirectory case and omitted the wrong-index outcome | fact-check claims 12, 14 (Mostly accurate) | `guides/cc-isolated-usage.md:975`, `guides/devcontainer-setup.md:266` | Fixed: "a commit made in another checkout … goes unchecked (or is judged by the wrong index)" |
| A4 | Research doc and commit message gave the wrong reason for needing no trailer (the hook is not a gated file; the Q-009 narrowing never runs for it); research doc pointed at a nonexistent section | fact-check claims 5b, 26b, 8 (Incorrect, doc) | research doc lines 31, 35; commit 127bf0c1 | Fixed in the research doc; the commit message is already written and stays (immutable history; the research doc carries the corrected reason) |
| A5 | Header explained the other-checkout outcome only for "no repository" and "another repository"; another worktree of the same repository (the build-loop layout) also judges the wrong index and can refuse an unrelated commit | fact-check pass 2 claim 16b; security pass 2 finding 1 (Low) | `hooks/live-verify-gate.sh:60-63` | Fixed: "from any other checkout (another repository, or another worktree of this one)"; the tests pin the first two |
| A6 | Research doc pointed at a "Final test gate" section that did not exist | fact-check pass 2 claim 5 (Incorrect, doc) | research doc line 35 | Fixed: section added with the gate results |

## 🟢 Consider

| # | Finding | Source | Status |
|---|---|---|---|
| C1 | Pre-existing comment above the commit pattern said it accepts `-c` options; `-c KEY=VALUE` is not matched (contradicted the new paragraph) | fact-check claim 25 | Fixed (comment line only) |
| C2 | `cc-isolated-usage.md` named three host tools; the hook gates four (`cc-verify.sh`) | security-reviewer finding 3 | Fixed |
| C4 | Comment above the pattern said "valueless single-dash options"; any one-word single-dash option matches (`-cKEY=VALUE`) | fact-check pass 2 claim 21b | Fixed |
| C5 | `git commit -m x PATH` is unchecked only when PATH is not staged | security pass 2 finding 2 | Fixed: "and not staged" |
| C6 | Guides said the header "lists" the misses; it names the main ones and points to section 5 | security pass 2 finding 3 | Fixed |
| C7 | Research doc's digest sentence read as cause and misdescribed the digest | fact-check pass 2 claim 4 | Fixed |
| C3 | The block message does not point at the header | security-reviewer finding 2 (Informational) | Not acted on: a message change is a code change, out of this brief's scope |

## ⏭️ Skipped Core Critics

- performance-reviewer: copy-only diff (comments and prose); no fact-check claim in its domain.
- api-consistency-reviewer: no public surface touched (no flag, signature, schema or export).

## 🧩 Composition check

One cluster qualified (`hooks/live-verify-gate.sh:54-63`, fact-check claim 18 and security finding 1): distinct defects (one is the worktree condition, the other the missing right-directory exceptions; each states its own fix).
