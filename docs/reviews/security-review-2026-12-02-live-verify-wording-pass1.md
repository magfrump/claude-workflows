# Security Review — docs/live-verify-hook-wording-fixes (pass 1)

**Scope:** `git diff 97935398..bc2daee9` (hooks/live-verify-gate.sh header and one code comment, guides/devcontainer-setup.md, guides/cc-isolated-usage.md, two research docs), plus hooks/live-verify-gate.sh read in full
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report-live-verify-wording-pass1.md (k=1; 19 Verified, 4 Mostly accurate)

Commit: bc2daee9

Threat model applied: the brief's paste of `docs/constraints.md` on main (S1: gates defend against honest slips by a same-uid loop, not a hostile one; H1: gating logic runs from a copy the change cannot edit). Confirmed against `git show main:docs/constraints.md` lines 3 and 15. The diff does not touch docs/constraints.md.

## Trust Boundary Map

```
B1: [agent's Bash command text]         → [hook regexes :95, :98, :105 (commit / amend / -a detection)] → [which file list the gate judges]
B2: [reader (agent or owner) of header/guides] → [prose claims about what the hook sees]            → [decision to rely on the hook vs write the trailer unprompted]
B3: [worktree index + worktree state]   → [git diff --cached / git diff (:103, :107)]                 → [gated-file match :122-123]
```

The diff changes no code (every changed hook line starts with `#`; the digest test passes per the research doc). It changes B2 only: what a reader is told about B1 and B3. The security question is therefore whether a reworded claim invites reliance the code does not support.

Input-source classification:

```
S1: tool_input.command (agent-written)  — request-time — UNTRUSTED for the hook's parsing (honest-slip spellings in scope per S1; hostile obfuscation out of scope)
S2: worktree index / working tree        — request-time — trusted as the commit's content only when it is the commit's own worktree (B3)
S3: header comments and guide prose      — code-constant — trusted by readers; this diff edits it
S4: enforcement= / host_tools= patterns  — code-constant — trusted (unchanged)
```

Summary: agent-written command text (S1) decides, through a regex, whether the hook adds unstaged changes to its view. The diff newly tells readers (S3, B2) that this happens "when the command carries `-a` or `--all`". The regex's under-matches are where that claim stops being true.

## Findings

#### The new `-a`/`--all` parenthetical promises coverage the regex does not give for attached-message and punctuation-adjacent spellings

**Severity:** Medium
**Location:** `hooks/live-verify-gate.sh:53-56` (header), mirrored in `guides/devcontainer-setup.md:266-268`, `guides/cc-isolated-usage.md:976-977` and `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:19`; mechanism at `hooks/live-verify-gate.sh:105`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses for a guardrail), 2 (implicit sanitization/format assumption)
**Confidence:** High (mechanism executed); Medium that a reader would rely on it, given the header's "treat this hook as a backstop" instruction
**Legibility-target:** the agent or owner reading the hook header's "WHICH COMMITS IT SEES" paragraph or either guide, deciding whether an `-a` commit of a gated file will be caught

Evidence (header, new lines):

```
# WHICH COMMITS IT SEES. It lists the commit's files from the index of the
# worktree it runs in (plus, when the command carries `-a` or `--all`, that
# worktree's unstaged changes to tracked files), never from the directory the
```

Evidence (code, unchanged):

```
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
```

Evidence (research doc, new line 19): "the code keys on the command text and accepts both spellings (and option clusters such as `-am`)".

The token must end in whitespace or end of string. An option cluster with an attached quoted message, which the shell turns into `-amx` and git runs as `commit -a -m x`, fails that test, and so does `-a`/`--all` followed directly by `;` or `&&`. In those cases `commit_all` stays 0 and the hook judges the index only. A gated file that is modified but not staged is then committed with no trailer and no refusal. The fact-check marked the parenthetical "Mostly accurate" for over-matching (more files gated, the safe direction). It did not cover this under-matching, which is the unsafe direction. Before this diff the header said only "the index", so a reader had no reason to expect `-a` to be covered. The new wording is unqualified, while the miss list that follows says "among others" and points to the bypass-family table. That table does not list this spelling. Family D lists "an edit followed by `commit -a`" in the same command, which is a different cause. `git commit -am"msg"` is an ordinary honest-slip spelling, so this is in scope under S1. The damage is bounded: Q-379 [1] already tells writers to add the trailer on every gated commit, and the trailer scan catches the miss on main afterwards.

Executed in a scratch repository with `devcontainer-config/egress/base.txt` modified and not staged, feeding the hook each command as `tool_input.command`:

| Command | Exit | Seen? |
|---|---|---|
| `git commit -am x` | 2 | yes |
| `git commit -a -m"x"` | 2 | yes |
| `git commit --all -m x` | 2 | yes |
| `git commit -qa -m x` | 2 | yes |
| `git commit -am"x"` | 0 | **no** |
| `git commit -am'x'` | 0 | **no** |
| `git commit -a;` | 0 | **no** |
| `git commit --all;` | 0 | **no** |
| `git commit -m x --all&&true` | 0 | **no** |

**Recommendation:** This is a wording fix that keeps the branch comment-only. Narrow the parenthetical to "when `-a` or `--all` (or a cluster such as `-am`) stands as its own word" in the header, both guides and research line 19, and add the attached-message form (`git commit -am"msg"`) to the header's "Unchecked even in the right worktree" list. A regex fix that also accepts a quote or `;&|` after the cluster would be a code change. It belongs to a separate unit with the pre-mortem the repo rules require, so it should not go on this branch.

## Untested bypass candidates

- `-a` inside a multi-commit chain (`git -C A commit -a … && git commit …`): `commit_all` is global to the command. This was read from the code but not run, and it over-gates the second commit rather than under-gating it.
- A `-a`-bearing alias or `commit.*` config that implies `-a`: these need planted config, so they are out of scope under S1 and family N.

## Endorsement Claims

- **Claim:** Every added or removed line in `hooks/live-verify-gate.sh` between 97935398 and bc2daee9 is a comment line, so hook behaviour is unchanged.
  **Location:** `hooks/live-verify-gate.sh:53-79, 91-94`
  **Evidence:** read-static
  **Verified:** I read the diff hunks. All `+`/`-` lines start with `#`, and line 95's regex is unchanged.
  **Not verified:** I did not re-run the digest case in `test/scripts/live-verify-trailer-scan.bats:288`. The research doc reports it passing.
  **route: code-fact-check**
- **Claim:** The removed `-cKEY=VALUE` example was a spelling git rejects. Dropping it removes a misleading example and narrows no claim about real commits.
  **Location:** `hooks/live-verify-gate.sh:91-94`
  **Evidence:** read-static
  **Verified:** I read the research doc's probe result (`unknown option: -cuser.name=x`). The `-c KEY=VALUE` two-word miss is still stated at :93 and in family F.
  **Not verified:** I did not run git's own option parsing for other `-c` attached forms.
- **Claim:** The A9 rewording (other-worktree case "probed, not tested") matches the suite. No bats case in `test/hooks/live-verify-gate.bats` uses a linked worktree.
  **Location:** `hooks/live-verify-gate.sh:65-67`
  **Evidence:** read-static
  **Verified:** I grepped the suite. The KNOWN GAP cases are at :580, :588, :596, :604 and :649, and each uses a non-repository or a second repository. Section 3 of the 2026-11-25 research doc records the linked-worktree probe.
  **Not verified:** I did not check whether another suite (outside `test/hooks/`) exercises a linked worktree.
- **Claim:** The A11 Gotchas line lists what the digest ignores: comment lines, blank lines, and the `enforcement=` and `host_tools=` values.
  **Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
  **Evidence:** read-static
  **Verified:** I read `test/scripts/live-verify-trailer-scan.bats:288-296` (`grep -vE '^[[:space:]]*(#|$)'` and the `sed` over the two pattern lines).
  **Not verified:** I did not run the case with a trailing comment on a code line. The test's own comment says such an edit does move the digest.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes no executable line. The hook's `cat "$f"` at :202 (S1-derived path) is unchanged and outside this diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `-a`/`--all` parenthetical overclaims; `-am"msg"`, `-a;`, `--all&&` unseen | Medium | B1, B2 | `hooks/live-verify-gate.sh:53-56` (+ both guides, research doc :19) | High |

## Overall Assessment

The branch changes comments and prose only, and four of the five rewordings narrow or sharpen claims without inviting new reliance. One does invite it. The new `-a`/`--all` parenthetical tells readers the hook adds unstaged changes whenever the command carries `-a` or `--all`, but the regex at :105 misses the ordinary `git commit -am"msg"` spelling and `-a` or `--all` placed directly before `;`/`&&`. The probe confirmed that a gated, unstaged change is committed with no refusal in those cases. The fix stays in prose: qualify the parenthetical and add the spelling to the header's miss list. A regex fix is a separate code unit. Apart from that: no findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to /workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes/docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md, structured per the security-reviewer skill."
- **Answered:** Whether any reworded sentence leads a reader to rely on the hook for a commit it does not see. Yes, one: Finding 1, the `-a`/`--all` parenthetical, which appears in four files.
- **Out of scope:** Changing the `-a` regex (a code change needing a pre-mortem under the repo rules). Hostile spellings (aliases, planted config) under S1. The trailer reader and `-C`/`cd` gaps already listed in the bypass-family table.
- **Escalate:** none (no HALT pattern).
- **Decisions:** Rated Medium under the floor rule (a concrete, executed, honest-slip mechanism). Severity is not lowered for the backstop framing. That framing is reflected in the Confidence line instead.
