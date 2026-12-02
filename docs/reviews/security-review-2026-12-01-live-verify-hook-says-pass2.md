Commit: 9e59f2cf

# Security Review — docs/live-verify-hook-says-what-it-sees (pass 2)

**Scope:** `git diff 127bf0c1..9e59f2cf` (fixes for pass 1: `hooks/live-verify-gate.sh` header and pattern comment, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, the branch's research doc); `a54d6b0e..127bf0c1` read as context.
**Date:** 2026-12-01
**Based on:** pass 1 security report (`docs/reviews/security-review-2026-12-01-live-verify-hook-says-pass1.md`); threat model S1/H1 from `git show main:docs/constraints.md`.

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and
> documentation have not been independently verified. For full verification, run the
> `code-fact-check` skill first or use the code-review orchestrator.
> (Mitigation here: the header's coverage claims were probed by execution, see Findings and Endorsement Claims.)

## Trust Boundary Map

```
B1: [agent's Bash command text (same-uid loop, honest slips)] → [hooks/live-verify-gate.sh: regex match + index read in hook cwd] → [commit lands with/without trailer]
B2: [hook header + guide prose (this diff)]                     → [agent / owner reading it]                                     → [belief about which commits the gate checks, i.e. whether to write the trailer unprompted]
B3: [commits on main]                                          → [scripts/live-verify-trailer-scan.sh via watch Q-387]            → [after-the-fact detection]
```

The diff touches B2 only: it rewrites what readers are told about B1's coverage. No executable line on B1 or B3 changes (executed check below).

```
S1: tool_input.command (Bash command text)   — request-time  — UNTRUSTED toward the gate's decision (the honest-slip input S1 defends against)
S2: hook cwd's git index                      — request-time  — trusted as "what this commit carries" only when cwd's worktree = the commit's worktree
S3: hook header / guide prose (this diff)     — code-constant — trusted as documentation; its accuracy is the property under review
```

Primitive sweep: no dangerous primitives in scope (the diff adds no executable lines).

### Pass 1 closure

- **Finding 1 (Medium) — closed.** "Seen:" is now "are checked (subject to the exceptions below)"; the exception list is open-ended ("among others") and names stage-and-commit, `git commit -m x PATH`, a trailer's name anywhere in the command, and `git -c KEY=VALUE commit`, with the pointer to section 5. Both guides now state the rule unconditionally ("write the trailer on every commit that changes a gated file") and say some commits from the right place are missed too.
- **Finding 3 (Informational) — closed.** `guides/cc-isolated-usage.md` now lists `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`, matching `host_tools=` at `hooks/live-verify-gate.sh:115`.
- The pattern comment (lines 86-88) is corrected: `-c KEY=VALUE` is not matched. Accurate against line 89's regex.

Probes (scratch repo, hook run from the outer repo root, gated file `devcontainer-config/egress/base.txt`, nested worktree at `.worktrees/wt` as in the build-loop layout):

| Command | State | Exit | Header says |
|---|---|---|---|
| `git -C .worktrees/wt commit -m x` | gated change staged in nested wt only | 0 | not checked — matches |
| `cd .worktrees/wt && git commit -m x` | same | 0 | not checked — matches |
| `git -C .worktrees/wt commit -m unrelated` | gated change staged in the **outer** index | 2 | see Finding 1 |
| `git commit -m x devcontainer-config/egress/base.txt` | file **staged** | 2 | listed as unchecked — see Finding 2 |
| `git commit -o -m x …base.txt` | file staged | 2 | — |
| `git commit -i -m x …base.txt` / `-o` | file **unstaged** | 0 / 0 | unchecked — matches |
| `git commit -qam x` | unstaged | 2 | checked — matches |

## Findings

#### 1. The false-refusal sentence is attached to "another repository", but the build-loop layout triggers it from another worktree of the same repository

**Severity:** Low
**Location:** `hooks/live-verify-gate.sh:58-63`
**Boundary:** B2 (about B1)
**Move:** 5 (invert the access-control model)
**Confidence:** High (executed)
**Legibility-target:** the header sentence "from a directory that is no repository … from another repository it judges that repository's index instead, which can also refuse an unrelated commit"

Evidence (verbatim): "A commit in any other checkout, `git -C DIR commit` or `cd DIR && git commit` with DIR in another repository or another worktree (even one nested below the hook's directory), is not checked: from a directory that is no repository the hook exits 0, and from another repository it judges that repository's index instead, which can also refuse an unrelated commit".

The sentence names two hook positions (no repository; another repository) and attaches the wrong-index refusal only to the second. The case the header itself calls out — the hook in the outer worktree, the commit in a nested worktree of the same repository — is neither: the hook reads the outer worktree's index. Executed: with a gated change staged in the outer index, `git -C .worktrees/wt commit -m unrelated` exits 2. The guides cover it ("or is judged by the wrong index"), so coverage is not under-claimed; the effect is that an honest loop refused for a commit that touches no gated file can't find its case in the header, and the likely workaround is a `Live-verified: no` trailer on an unrelated commit, which pollutes the `git log --grep 'Live-verified: no'` debt list. No security property is weakened (the refusal is fail-closed), hence Low.

**Recommendation:** Say "from another repository or worktree it judges that checkout's index instead, which can also refuse an unrelated commit".

#### 2. "paths named on the commit itself" lists a form that is checked when the path is staged

**Severity:** Informational
**Location:** `hooks/live-verify-gate.sh:65-66`
**Boundary:** B2
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** the parenthetical "(`git commit -m x PATH`)"

Evidence (verbatim): "Unchecked even in the right worktree, among others (probed, not tested): … paths named on the commit itself (`git commit -m x PATH`)". Executed: with PATH staged, `git commit -m x PATH` exits 2 (checked); with PATH unstaged, `-i`/`-o`/bare pathspec exit 0. The gap is the unstaged-path case (the hook reads only `git diff --cached`, line 97). Overstating a gap errs in the safe direction and the unconditional rule makes it harmless; noted only for precision.

**Recommendation:** Optional: "paths named on the commit itself and not staged (`git commit -m x PATH`)".

#### 3. Guides say the header lists what the hook misses; the header lists some and points to section 5

**Severity:** Informational
**Location:** `guides/devcontainer-setup.md:270`; `guides/cc-isolated-usage.md:977-979`
**Boundary:** B2
**Move:** 1
**Confidence:** Medium
**Legibility-target:** "lists what it checks and what it misses" / "lists them"

Evidence (verbatim): devcontainer-setup.md "The [hook's header](../hooks/live-verify-gate.sh) (\"WHICH COMMITS IT SEES\") lists what it checks and what it misses"; cc-isolated-usage.md "and so do some commits from the right place; the [hook's header](../hooks/live-verify-gate.sh) (\"WHICH COMMITS IT SEES\") lists them". The header's list is "among others" with the full list in the 2026-11-25 research doc's section 5. Since both guides now make the trailer unconditional, a reader who stops at the header loses nothing actionable; no fix needed.

**Recommendation:** None required; "lists the main ones" would be exact.

## Untested bypass candidates

- Hook cwd vs. a persisted `cd` in a main Claude Code session (carried from pass 1): whether "the worktree it runs in" follows the session's persisted directory. Needs a live session; not run.
- `git commit -o PATH` where the index holds an older gated change and the worktree a newer one: the hook would judge the staged diff (checked, exit 2 expected) while the commit carries worktree content; for the comment-only narrowing this could let a staged comment-only diff pass while the committed worktree diff is substantive. Traced from lines 97 and 135 only, not executed; covered by the header's "among others" and by section 5, and pre-existing.

## Endorsement Claims

- **Claim:** Across `a54d6b0e..9e59f2cf`, every added or removed line in `hooks/` begins with `#`, no file mode changes, and no changed path is under `devcontainer-config/`.
  **Location:** `hooks/live-verify-gate.sh:53-74,86-88`
  **Evidence:** executed
  **Verified:** `git diff -U0 a54d6b0e..9e59f2cf -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` printed nothing (exit 1); `--summary` shows only four new docs files; `git diff --name-only … | rg '^devcontainer-config/'` exit 1.
  **Not verified:** that the session's registered hook runs from this file rather than an installed copy.
  **route: code-fact-check**
- **Claim:** The header's statements that a commit in a nested worktree is not checked, and that unstaged pathspec commits pass from the right worktree, match the hook's behaviour in a scratch repo.
  **Location:** `hooks/live-verify-gate.sh:58-66`
  **Evidence:** executed
  **Verified:** the probe table above (exits 0 for nested-wt commits and unstaged `-i`/`-o`; 2 for `-qam` and staged commits).
  **Not verified:** `git -c` and stage-and-commit forms on this commit (executed in pass 1 and the 2026-11-25 research, not re-run here).
- **Claim:** Both guide edits make the trailer rule unconditional and recommend nothing that disables or routes around the hook; the rule over-asks relative to the hook's comment-only narrowing (Q-009), which is the safe direction.
  **Location:** `guides/devcontainer-setup.md:266-271`, `guides/cc-isolated-usage.md:974-980`
  **Evidence:** read-static
  **Verified:** the full diff hunks for both guides.
  **Not verified:** other guide paragraphs mentioning `CC_LIVE_VERIFY_GATE_DISABLE` (unchanged, not re-read).
- **Claim:** The guide's host-tool list now equals the four names in `host_tools=`.
  **Location:** `guides/cc-isolated-usage.md:974-975`, `hooks/live-verify-gate.sh:115`
  **Evidence:** read-static
  **Verified:** both lines read side by side.
  **Not verified:** `cc-isolated.sh`'s `host_tool_files()` (the bats test pinning both lists was not run here).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | False-refusal sentence names "another repository", not the nested-worktree layout that triggers it | Low | B2 | `hooks/live-verify-gate.sh:58-63` | High |
| 2 | `git commit -m x PATH` listed as unchecked; checked when PATH is staged | Informational | B2 | `hooks/live-verify-gate.sh:65-66` | High |
| 3 | Guides say the header lists what the hook misses; it lists the main ones | Informational | B2 | both guides | Medium |

## Overall Assessment

Pass 1's Medium finding and its host-tool finding are closed: the header no longer reads as a categorical "Seen" list, the exceptions are open-ended and name the pathspec and trailer-in-prose forms, and both guides now give the unconditional rule (write the trailer on every commit that changes a gated file; the hook is a backstop). Nothing in the range under-claims coverage or weakens the control, and the hook's code is unchanged (executed). What remains is wording precision: the header ties the wrong-index refusal to "another repository" when the build-loop case is another worktree (Low, one-phrase fix), plus two over-statements in the safe direction. Safe to merge on security grounds as is; Finding 1 is a cheap in-place fix if another pass happens. Endorsement claims marked `route: code-fact-check` are pending that skill's verdict.

## Goal-Alignment Note

- Success criterion (restated verbatim): "a markdown report saved to docs/reviews/security-review-2026-12-01-live-verify-hook-says-pass2.md in that worktree, structured per the security-reviewer skill, with `Commit: 9e59f2cf` on its first line."
- Answered: pass 1 findings 1 and 3 closed (checked against text and by execution); over/under-claim check (no under-claim; Finding 1 a legibility gap on the false-refusal case, Findings 2-3 safe-direction over-statements); advice weakening the control (none; the rule is now unconditional); code change (none, executed).
- Out of scope: fixing the hook's gaps (owner chose Q-379 [1]); deliberate-dodge use of the documented gaps (hostile loop, out of scope per constraints S1); the CLAUDE.md wording the research doc proposes for the owner.
- Escalate: nothing. No HALT pattern matched.
