Commit: 33521bc3

# Security Review — docs/live-verify-hook-wording-fixes (final confirming pass, full branch)

**Scope:** `git diff 97935398..33521bc3` — comment lines of `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md` (records under `docs/reviews/` read as context)
**Date:** 2026-12-02
**Based on:** the orchestrator's merged k=3 fact-check summary (0 Incorrect, 0 Stale, five Mostly accurate) and the pass-1 / pass-2 security reports
**Threat model:** `git show main:docs/constraints.md` S1 (gates defend against honest slips by a same-uid loop, not a hostile one) and H1

## Trust Boundary Map

```
B1: [Bash tool command text (agent-written)] → [hook regexes: commit match :98, -a/--all match :106] → [file set the gate judges]
B2: [hook header / guide / research prose]   → [reader (agent or owner) deciding whether to write a trailer] → [commits on main without Live-verified:]
```

```
S1: tool_input.command        — request-time  — UNTRUSTED toward the gate's decision (honest-slip spellings in scope, hostile spellings out of scope per S1)
S2: index / worktree of cwd   — runtime-mutable — input to the check, not its logic (H1); not changed by this diff
S3: header and guide prose    — code-constant (changed here) — trusted by readers as a description of S1 handling; its accuracy is what this review judges
```

The diff changes no code: the comment-only check (`git diff -U0 97935398 -- hooks/ | rg '^[+-]' | ... | rg -v '^[+-]#'`) prints nothing, and the scan suite's digest of code lines is unchanged per the fact-check. The only security question is B2: whether a reworded sentence leads a reader to skip a trailer the hook will not demand.

## Findings

#### 1. The miss list names only the short `-a` form; `--all` touched by punctuation is also let through

**Severity:** Low
**Location:** `hooks/live-verify-gate.sh:73-75` (miss list); `:54-56` (positive clause); `guides/cc-isolated-usage.md:976-977`; `guides/devcontainer-setup.md:267-268`
**Boundary:** B2 (with B1 as the mechanism)
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High (mechanism, executed) / Low (that a reader relies on it)
**Legibility-target:** an agent writing `git commit --all;` or `git commit --all) ` in a chain, reading the header's miss list as the complete account of `-a`-family misses

Evidence (verbatim, header):

```
# match, such as `git -c KEY=VALUE commit`, and unstaged changes when a quote
# or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`,
# `git commit "-a"`, `git commit -a;`); more are in section 5 and the
```

Evidence (executed, scratch repo, gated `devcontainer-config/Dockerfile` modified and unstaged, no trailer):

```
rc=2 :: git commit -a -m x
rc=0 :: git commit --all;
rc=0 :: git commit --all)
rc=0 :: git commit --all="" -m x
rc=2 :: git commit -m x --all
```

The miss list says the unstaged-change gap applies when punctuation touches "the `-a` option or its cluster"; `--all;`, `--all)` and `--all=""` hit the same regex gap (`:106`, `([[:space:]]|$)` after `--all`) but are not named, so a reader who checks the miss list could take the long form as immune. The positive clause at `:54-56` ("`-a`, `--all` or a cluster such as `-am` ... with a blank, or the text's start or end, on each side") and both guides state the delimiter rule for `--all` too, so a careful reader derives the miss; the fact-check's probe list already records `--all&&` as let through. The mechanism is pre-existing, unchanged by this branch, and covered by the owner's standing Q-379 [1] (leave the gaps, write the trailer on every gated commit, backstop with the after-the-fact scan), which the header restates two lines below. Rated Low rather than Medium because the diff introduces no mechanism and its positive clause already states the rule that predicts this case; this is an understated example, not an overclaim.

**Recommendation:** optional prose fix: "touches the `-a` or `--all` option or a cluster (`git commit -am"msg"`, `git commit "-a"`, `git commit -a;`, `git commit --all;`)". Not a merge blocker.

#### 2. Research doc's "For the dev cycle" bullet states only the trailing delimiter

**Severity:** Informational
**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Boundary:** B2
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High
**Legibility-target:** whoever plans the code follow-up from this bullet (a dev-cycle brief writer)

Evidence (verbatim):

```
the hook's `-a` detection (`hooks/live-verify-gate.sh`, the `commit_all=1` branch) needs the option to be followed by a blank or the end of the command, so `git commit -am"msg"` and `git commit -a;` commit unstaged gated changes with no refusal
```

The regex also requires a blank or line start before the option (`(^|[[:space:]])`), which is why `git commit "-a"` is let through; a follow-up plan written from this bullet alone could widen only the trailing side and leave the quoted case. The doc's own line 17 states both sides, and the hook header names `"-a"`, so the full picture is one paragraph up. Same item as the fact-check's Mostly-accurate note on :44.

**Recommendation:** "needs a blank (or the start or end of a line) on each side of the option, so `-am"msg"`, `"-a"` and `-a;` ...". Optional.

## Untested bypass candidates

None for the wording under review. Candidates enumerated and tested this pass (all executed above or in the fact-check's replicates): `--all;`, `--all)`, `--all=""`, `-m x --all`, tab before `-a`, `-va`, trailing `# comment`, `git --no-pager commit`, `git --git-dir=.git commit`. The last two are let through entirely (rc=0 with the gated file staged); they are not named in the header's miss list but fall under its "spellings the pattern below does not match ... among others" and are listed in the cited doc (`research-2026-11-25-...:97`, bypass-family rows C and F), so the "more are in section 5 and the bypass-family table" pointer holds for them. Not tested: any of these from a linked worktree rather than a plain repository.

## Endorsement Claims

- **Claim:** Every added or removed line of `hooks/live-verify-gate.sh` in the branch is a comment line.
  **Location:** `hooks/live-verify-gate.sh:53-80`, `:94-97`
  **Evidence:** read-static
  **Verified:** read the full hook diff 97935398..33521bc3; every `+`/`-` line begins with `#`.
  **Not verified:** the digest case in `test/scripts/live-verify-trailer-scan.bats` was not run by this pass (the fact-check reports it passing).
  **route: code-fact-check**

- **Claim:** The header's positive `-a` clause states the regex's delimiter on both sides and over-matches only in the refusing direction (per-line `^`/`$` make a line start inside a multi-line command count).
  **Location:** `hooks/live-verify-gate.sh:54-56`, `:106`
  **Evidence:** executed
  **Verified:** scratch probes: `-a -m x`, `-m x --all`, tab-`-a`, `-va` refused (rc=2); `--all;`, `--all)` let through, consistent with "a blank, or the text's start or end, on each side"; the fact-check's multi-line probe refused.
  **Not verified:** a heredoc-carried message whose body line begins with `-a ` (expected to refuse, same per-line mechanism; not run).

- **Claim:** The removed "`-cKEY=VALUE`" example is gone from the pattern comment, which now names only `-p`; the comment says "single-dash", which excludes the let-through double-dash options.
  **Location:** `hooks/live-verify-gate.sh:94-97`
  **Evidence:** executed
  **Verified:** `git --no-pager commit -m x` and `git --git-dir=.git commit -m x` rc=0 with a gated file staged; both listed in the cited research doc (:97, :186, :189).
  **Not verified:** whether a reader of the pattern comment alone, without the header, reads "single-dash" as a limit.

- **Claim:** No reworded sentence widens a promise: the guides' new parenthetical only adds coverage the code gives (`commit_all=1` branch) under the stated delimiter, and the "pin the first two" fix narrows a test claim to what the bats suite runs.
  **Location:** `guides/cc-isolated-usage.md:976-977`, `guides/devcontainer-setup.md:267-268`, `hooks/live-verify-gate.sh:67-68`
  **Evidence:** read-static
  **Verified:** read each changed sentence against `:106` and against the fact-check's record of bats lines 580-649 (no linked-worktree case).
  **Not verified:** the bats file itself was not re-read in this pass.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The branch changes comment and prose only; the two regexes it describes (`hooks/live-verify-gate.sh:98`, `:106`, source S1) were exercised by probe, not changed.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Miss list names only `-a`; `--all;`, `--all)`, `--all=""` also let through | Low | B2 (B1) | `hooks/live-verify-gate.sh:73-75` | High mechanism / Low reliance |
| 2 | "For the dev cycle" bullet states only the trailing delimiter | Informational | B2 | `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44` | High |

## Overall Assessment

The branch is comment and prose only and changes no gate behaviour. Passes 1 and 2's issues are fixed: the header and guides now state the `-a`/`--all` delimiter rule itself rather than "its own word", the miss list names `-am"msg"`, `"-a"` and `-a;`, and "the full list" became "more are in". No changed sentence overclaims coverage; the per-line over-match the fact-check noted errs toward refusing. Two residual understatements remain: the miss list's examples omit the `--all` long form (Low, derivable from the positive clause, mechanism pre-existing and covered by Q-379 [1]), and the research doc's follow-up bullet names only the trailing delimiter (Informational). Both are optional prose touches, neither blocks merge. No findings above Low within the code paths read; two endorsement claims are executed, the routed one is pending execution verification.

## Goal-Alignment Note

The goal is a merge decision on a comment-and-prose-only branch, and this pass judged only whether the reworded text invites reliance the code does not support or understates a miss. It recommends no code change: the `-a`/`--all` regex gap and the double-dash git-option gap are pre-existing, out of this brief's scope, and under the owner's standing answer Q-379 [1]. Hostile spellings are out of scope under S1; every probe used here is an honest-slip spelling. Nothing found should hold the merge; taking finding 1's or 2's wording is the author's call.
