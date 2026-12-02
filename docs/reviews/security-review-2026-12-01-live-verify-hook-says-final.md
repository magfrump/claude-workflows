Commit: 72bc6a96

# Security Review — docs/live-verify-hook-says-what-it-sees (final confirming pass)

**Scope:** `git diff a54d6b0e..72bc6a96`, excluding `docs/reviews/` — `hooks/live-verify-gate.sh` (comments), `guides/devcontainer-setup.md`, `guides/cc-isolated-usage.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`
**Date:** 2026-12-01
**Based on:** code-fact-check final pass, k=3 (`docs/reviews/code-fact-check-report-live-verify-hook-says-final-r1.md`, `-r2.md`, `-r3.md`); earlier passes `security-review-2026-12-01-live-verify-hook-says-pass1.md`, `-pass2.md`
**Threat model:** `git show main:docs/constraints.md` S1 (honest slips by a same-uid loop; hostile author out of scope) and H1.

## Trust Boundary Map

```
B1: [agent Bash command text (git commit …)] → [hook regex + `git diff --cached` in the hook's cwd] → [allow (exit 0) / refuse (exit 2)]
B2: [header + guide prose about coverage]     → [reader: build loop / orchestrator / owner]        → [whether the trailer is written by hand]
```

No boundary is added, moved or removed: the diff changes no executable line (see Endorsement Claims). B2 is the only boundary the diff touches; B1 is the control the prose describes.

```
S1: Bash tool command text            — request-time   — UNTRUSTED toward the gate decision (B1); honest-slip model per S1
S2: index of the hook's cwd worktree  — runtime-mutable — input to the gate, not its logic (H1)
S3: header/guide prose                — code-constant at merge — trusted as documentation; correctness is the review subject
```

The diff makes one trust assumption explicit rather than new: readers are told the hook judges S2 (its own worktree's index), not the directory S1 names, and that the trailer must therefore be written by hand on every gated commit.

## Findings

#### 1. The pattern comment gives `-cKEY=VALUE` as a matched one-word spelling; git rejects that spelling

**Severity:** Informational
**Location:** `hooks/live-verify-gate.sh:87-90`
**Boundary:** B2 (about B1)
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** the comment "single-dash options written as one word, such as `-p` or `-cKEY=VALUE`"

Evidence (verbatim): "Only `git commit` (possibly after other commands in a chain, possibly with -C DIR or single-dash options written as one word, such as `-p` or `-cKEY=VALUE`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched, see WHICH COMMITS IT SEES above)." Executed in a scratch repo with a gated change staged: the hook returns 2 for `git -cuser.name=z commit -m x`, so the comment is true of the regex; but `git -cuser.name=z var GIT_COMMITTER_IDENT` fails with `unknown option: -cuser.name=z`, so no real commit uses that spelling. A reader could take `-cKEY=VALUE` as a working, gated alternative to the unmatched `-c KEY=VALUE`. No control is weakened (the spelling makes git fail, so nothing is committed), and the header's unconditional "write the trailer" rule covers the gap. Same run: `git --no-pager commit -m x` exits 0 (double-dash global options are not matched); the comment's "single-dash" wording and the header's "spellings the pattern below does not match" already cover it.

**Recommendation:** Optional: drop `-cKEY=VALUE` from the example, or say it is matched but git does not accept it.

## Untested bypass candidates

- Hook cwd vs. a persisted `cd` in a main Claude Code session (carried from passes 1 and 2): whether "the worktree it runs in" follows the session's persisted directory. Needs a live session; not run.
- `git commit -o PATH` with an older gated change staged and a newer one in the worktree (carried from pass 2): the hook would judge the staged diff while the commit carries worktree content. Traced from lines 99 and 137 only; pre-existing and covered by the header's "among others".

## Endorsement Claims

- **Claim:** Every added or removed line in `hooks/live-verify-gate.sh` between a54d6b0e and 72bc6a96 starts with `#`.
  **Location:** `hooks/live-verify-gate.sh:52-75, 87-90`
  **Evidence:** executed
  **Verified:** `git diff -U0 a54d6b0e..72bc6a96 -- hooks/ | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) ' | grep -vE '^[+-]#'` printed nothing (grep exit 1). No other code file is in the diff.
  **Not verified:** the scan suite's digest test was not re-run in this pass (the research doc and fact-check report it passing).
  **route: code-fact-check**
- **Claim:** Both guides and the header state the trailer rule unconditionally ("write the trailer on every commit that changes a gated file"), so no changed sentence tells a reader they may rely on the hook for any commit form.
  **Location:** `guides/devcontainer-setup.md:266-271`; `guides/cc-isolated-usage.md:974-979`; `hooks/live-verify-gate.sh:71-72`
  **Evidence:** read-static
  **Verified:** read the full changed paragraphs and the whole hook; no changed text mentions `CC_LIVE_VERIFY_GATE_DISABLE`, `--no-verify`, or any spelling as a way to avoid the trailer.
  **Not verified:** `CLAUDE.md`'s "refuses the commit otherwise", which the research doc flags for the owner and is outside the diff.
- **Claim:** Pass 2's three findings are addressed in the text at 72bc6a96: the wrong-index refusal now names "any other checkout (another repository, or another worktree of this one)"; the pathspec case reads "and not staged"; the guides say the header "names the main misses"/"names the main ones".
  **Location:** `hooks/live-verify-gate.sh:60-67`; `guides/devcontainer-setup.md:270`; `guides/cc-isolated-usage.md:978`
  **Evidence:** read-static
  **Verified:** read the quoted lines against pass 2's recommendations.
  **Not verified:** the nested-worktree false refusal was not re-executed in this pass (pass 2 and fact-check r3 executed it: exit 2).

Primitive sweep: no dangerous primitives in scope (no executable line changed).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Pattern comment's `-cKEY=VALUE` example is a spelling git rejects | Informational | B2 | `hooks/live-verify-gate.sh:87-90` | High |

## Overall Assessment

The branch changes no code: every hook line it touches is a comment, and the rest is guide and research prose. The text no longer over-claims coverage (it names the other-checkout gap that covers build-loop and dev-cycle commits, the wrong-index refusal, and the right-worktree misses as "among others" with a pointer), and it does not under-claim in any way that weakens the control, since every changed passage tells readers to write the trailer on every gated commit and treats the hook as a backstop. The one new item is an Informational precision note; the three items the fact-check already knows about (section 5 not being the full list, "reads only the index" under `-a`, the digest claim) are not re-reported. No findings within the code paths read that block merge; the code-unchanged endorsement is execution-backed.

## Goal-Alignment Note

- Success criterion (restated verbatim): "a markdown report saved to docs/reviews/security-review-2026-12-01-live-verify-hook-says-final.md in that worktree, structured per the security-reviewer skill, with `Commit: 72bc6a96` on its first line."
- Answered: the diff changes no code (executed check); the text neither over- nor under-claims coverage in a way that matters, beyond one Informational comment-precision note; no advice weakens the control; pass 2's findings are addressed.
- Out of scope: hostile-author bypasses (S1); the `CLAUDE.md` sentence the research doc flags (outside the diff); the three fact-check items already known.
- Escalate: none.
