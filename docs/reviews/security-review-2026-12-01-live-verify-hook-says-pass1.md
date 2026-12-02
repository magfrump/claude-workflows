Commit: 127bf0c1

# Security Review — docs/live-verify-hook-says-what-it-sees (pass 1)

**Scope:** `git diff a54d6b0e..127bf0c1` (hooks/live-verify-gate.sh header, guides/devcontainer-setup.md, guides/cc-isolated-usage.md, docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md)
**Date:** 2026-12-01
**Based on:** code-fact-check pass 1 (k=1) findings as pasted in the brief; threat model S1/H1 from `docs/constraints.md` on main as pasted in the brief.

**User goal:** review a documentation-only branch before it merges; question: does the new text describe the gate's coverage accurately and safely (no over-claim, no advice weakening the control), and does the diff change any code?

## Trust Boundary Map

```
B1: [agent's Bash command text (same-uid loop, honest slips)] → [hooks/live-verify-gate.sh: regex match + index read in hook cwd] → [commit lands with/without trailer]
B2: [hook header + guide prose]                                → [agent / owner reading it]                                     → [belief about which commits are gated, i.e. whether to write a trailer unprompted]
B3: [commits on main]                                          → [scripts/live-verify-trailer-scan.sh via watch Q-387]            → [after-the-fact detection]
```

The diff touches B2 only: it changes what readers believe about B1's coverage. No code on B1 or B3 changes.

```
S1: tool_input.command (Bash command text)       — request-time  — UNTRUSTED toward the gate's decision (the honest-slip input S1 defends against)
S2: hook cwd's git index                          — request-time  — trusted as "what this commit carries" only when cwd = the commit's worktree
S3: hook header / guide prose (this diff)         — code-constant — trusted as documentation; its accuracy is the security property under review
```

Primitive sweep: no dangerous primitives in scope (the diff adds no executable lines; see Endorsement Claims).

## Findings

#### 1. "Seen" list reads as categorical, but several `git commit` forms from the right directory pass unchecked and are not named; the guides name only the directory gap

**Severity:** Medium
**Location:** `hooks/live-verify-gate.sh:54-63`; `guides/devcontainer-setup.md:266-270`; `guides/cc-isolated-usage.md:974-977`
**Boundary:** B2 (about B1)
**Move:** 5 (invert the access-control model), 11 (enumerate bypasses)
**Confidence:** High (executed, see below)
**Legibility-target:** the hook header's "Seen:" sentence and the guides' gap sentence

Evidence (verbatim): header line 54-56 "Seen: `git commit`, `git -C SUBDIR commit` and `cd SUBDIR && git commit`, with SUBDIR in the repository the hook runs in." and line 60-62 "Also unseen, even from the right directory (probed, not tested): files the same command stages (`git add F && git commit`) and spellings the pattern below does not match, such as `git -c KEY=VALUE commit`". cc-isolated-usage.md: "a `git -C DIR commit` or `cd DIR && git commit` from outside DIR goes unchecked, so write the trailer yourself".

The two "also unseen" categories do not cover forms that *do* match the pattern and still pass. Executed in a scratch repo with a changed `devcontainer-config/egress/base.txt`, hook run from the repo root:

- `git commit -m x devcontainer-config/egress/base.txt` (file not staged; pathspec commit) → exit 0. It is a plain `git commit` from the right directory, which the "Seen" sentence says is checked; the hook reads only `git diff --cached` (line 89), and a pathspec commit takes worktree content.
- `git commit -m "note the Live-verified: rule"` (file staged) → exit 0: the trailer's name anywhere in the command satisfies `has_trailer` (line 192). Seen, but the control is satisfied by prose.
- Control: `git commit -m x` (staged) → 2; `git commit -am x` → 2; `git -C . -c commit.gpgSign=false commit -m x` → 0 (already in the header).

Research doc 2026-11-25 section 5 lists both forms plus quoted non-ASCII filenames, `--no-pager`/`--git-dir=`, `/usr/bin/git`, `bash -c`, subshells; the header's pointer to section 5 is there, but only for "spellings the pattern does not match", so a reader has no cue that pathspec commits or trailer-in-prose are in it. An honest loop reading "Seen: `git commit`" can conclude a commit it makes from the right directory will be refused if it forgets the trailer, which is the reliance the PR set out to remove. In the guides, cc-isolated-usage.md ties "write the trailer yourself" to the outside-DIR case only; devcontainer-setup.md's "either way" is better but still names only the directory gap, while section 5 calls stage-and-commit-in-one-call "the usual way an agent commits". Mechanism is pre-existing; what this diff adds is a narrower-than-true statement of the gap, at the place readers will now consult.

**Recommendation:** Reword "Seen:" as "Checked, subject to the exceptions below:" and make the exception sentence open-ended ("among others: `git add F && git commit`, `git commit PATH` with PATH unstaged, a trailer name anywhere in the command text, spellings the pattern does not match such as `git -c K=V commit`; section 5 has the full list"). In both guides, state the rule unconditionally ("write the trailer on every commit that changes a gated file; the hook is a backstop with known gaps, listed in its header") rather than tying it to one form.

#### 2. Documenting the bypass families in the hook header

**Severity:** Informational
**Location:** `hooks/live-verify-gate.sh:53-67`
**Boundary:** B2
**Move:** 11
**Confidence:** Medium
**Legibility-target:** none needed

Evidence (verbatim): "Not seen: `git -C DIR commit` and `cd DIR && git commit` when the hook runs outside DIR". A loop deliberately choosing a spelling to dodge the gate is a hostile-loop scenario: out of scope (constraints S1). For an honest loop the block message (lines 202-214) still says only "add a trailer" and does not point to the header, so the listing is not on the path a blocked loop reads. No change needed.

#### 3. Pre-existing: cc-isolated-usage.md names three host tools; the hook gates four

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:973-974` (context line inside the edited paragraph); `hooks/live-verify-gate.sh:107`
**Boundary:** B2
**Move:** 1
**Confidence:** High
**Legibility-target:** guide sentence

Evidence (verbatim): "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`) carry `Host-tool-tested:` instead." vs `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`. Combined with this PR's message ("write the trailer yourself" on unseen commits), a reader following the guide for an unseen `cc-verify.sh` change writes `Live-verified:` instead of `Host-tool-tested:`; the scan (Q-387) would list it, so the loss is detection latency, not silent loss. The research doc already records this as seen-not-acted-on; since the paragraph is being edited and now tells readers to self-apply the trailer, it is cheap to fix here.

**Recommendation:** Add `cc-verify.sh` to the list in the same edit, or point at the hook's `host_tools=` line instead of enumerating.

## Untested bypass candidates

- Hook cwd vs. a persisted `cd` in a main Claude Code session: if the hook's cwd follows the session's persisted directory, a standalone `cd DIR` in an earlier Bash call would make a later `git commit` seen. Not tested: needs a live Claude Code session; it affects only whether "the directory it runs in" is the session dir or the project dir, not the accuracy of the header's wording.
- `git commit --include PATH` / `-o PATH` with unstaged PATH: expected to behave like the pathspec case (index-only read). Not executed; traced only via line 89.

## Endorsement Claims

- **Claim:** The diff adds no executable line to `hooks/live-verify-gate.sh`; all 16 added lines begin with `#`, none are removed, and the file mode stays 100755.
  **Location:** `hooks/live-verify-gate.sh:52-67`
  **Evidence:** executed
  **Verified:** `git diff -U0 a54d6b0e..127bf0c1 -- hooks/` filtered for `^[+-]` minus headers minus `^[+-]#` prints nothing (grep exit 1); `--summary` shows no mode change.
  **Not verified:** that the hook as registered in the session's settings runs from this file rather than an installed copy.
  **route: code-fact-check**
- **Claim:** The two guide edits are prose only and add advice ("write the trailer yourself") that strengthens rather than weakens the control; neither guide recommends disabling or routing around the hook.
  **Location:** `guides/devcontainer-setup.md:266-270`, `guides/cc-isolated-usage.md:974-977`
  **Evidence:** read-static
  **Verified:** the full diff hunks for both guides.
  **Not verified:** other guide paragraphs that mention `CC_LIVE_VERIFY_GATE_DISABLE` (unchanged, not re-read).
- **Claim:** The header's named after-the-fact check exists as described: watch Q-387 is OPEN in `docs/working/watching.md` and runs `scripts/live-verify-trailer-scan.sh`, which scans commits reachable from main after a cursor.
  **Location:** `docs/working/watching.md:187-199`, `scripts/live-verify-trailer-scan.sh:1-60`
  **Evidence:** read-static
  **Verified:** the watch entry and the script header.
  **Not verified:** the script body's handling of merges (described in its header only).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "Seen" list categorical; pathspec commit and trailer-in-prose unnamed; guides name only the directory gap | Medium | B2 | `hooks/live-verify-gate.sh:54-63`, both guides | High |
| 2 | Bypass families documented in header — out of scope (constraints S1) | Informational | B2 | `hooks/live-verify-gate.sh:53-67` | Medium |
| 3 | Guide lists three host tools, hook gates four (pre-existing, in edited paragraph) | Informational | B2 | `guides/cc-isolated-usage.md:973-974` | High |

## Overall Assessment

No code changes: the hook diff is comment lines only (executed check), so the gate's behaviour is untouched. The new text does not weaken the control and its practical advice (write the trailer yourself) is the right one. The one real issue is that the header's "Seen:" sentence and the guides' single named gap still understate what passes unchecked from the right directory, most notably `git commit PATH` with PATH unstaged and a trailer name anywhere in the command (both executed here, exit 0), so a reader can still over-rely on the hook for ordinary commits. Fixable in place by rewording; no architectural concern beyond the gaps Q-379 already accepted. No findings within the code paths read beyond the above; the endorsement claim marked `route: code-fact-check` is pending execution verification by that skill, though its check was executed here.

## Goal-Alignment Note

- Success criterion (restated verbatim): "a markdown report saved to docs/reviews/security-review-2026-12-01-live-verify-hook-says-pass1.md in that worktree, structured per the security-reviewer skill, with `Commit: 127bf0c1` on its first line."
- Answered: coverage accuracy (Finding 1: understated gaps, beyond the fact-check's nested-worktree and false-refusal points); safety of advice (no weakening; Finding 2 out of scope per S1); code change (none, executed).
- Out of scope: fixing the hook's gaps themselves (owner chose Q-379 [1]); the fact-check's four findings, not re-reported; hostile-loop bypass use (S1).
- Escalate: nothing. No HALT pattern matched.
