Commit: e0b1a01a

# Security Review — docs/live-verify-hook-wording-fixes (pass 2)
<!-- The brief required the report to open with the Commit line; the skill's title-first rule yields to it. -->


**Scope:** `git diff bc2daee9..e0b1a01a` (hooks/live-verify-gate.sh header lines 53-75, guides/cc-isolated-usage.md:976-977, guides/devcontainer-setup.md:266-268, docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md); the two new docs/reviews/ files are pass 1's own artifacts and are context only. hooks/live-verify-gate.sh lines 1-200 read in full as context; branch base 97935398..bc2daee9 is context, not under review.
**Date:** 2026-12-02
**Based on:** docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md (pass 1); this pass's fact-check runs in parallel and was not in hand.

**User goal:** review a comment-and-prose-only branch before merge.

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and
> documentation have not been independently verified. For full verification, run the
> `code-fact-check` skill first or use the code-review orchestrator.

Threat model applied: the brief's paste of `docs/constraints.md` on main, confirmed against `git show main:docs/constraints.md` lines 3 (H1) and 15 (S1). Honest-slip command spellings by a same-uid loop are in scope; deliberately obfuscated commands are out (S1). The diff does not touch docs/constraints.md.

## Trust Boundary Map

```
B1: [agent's Bash command text]                 → [hook regex :106 (-a/--all detection)]           → [whether unstaged changes join the judged file list]
B2: [reader (agent or owner) of header/guides]  → [prose: "stands as its own word", miss list]      → [decision to rely on the hook vs write the trailer unprompted]
```

The delta changes no executable line (every changed hook line starts with `#`). It changes only B2: what a reader is told about B1. The question is whether the new qualifier "stands as its own word" now matches what the B1 regex `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)` actually requires.

Input-source classification:

```
S1: tool_input.command (agent-written)  — request-time  — UNTRUSTED for the hook's parsing (honest-slip spellings in scope per S1; hostile obfuscation out of scope)
S2: header comments and guide prose     — code-constant — trusted by readers as a description of S1 handling; this diff edits it
S3: the -a detection regex (:106)       — code-constant — trusted (unchanged by the diff)
```

Summary: the delta replaces pass 1's overclaim ("when the command carries `-a` or `--all`") with a qualifier ("stands as its own word") plus two named misses. The header's examples make the intended meaning (blank-delimited) recoverable; the guides carry the qualifier without the examples.

## Findings

#### "Stands as its own word" reads naturally as a shell word, which the regex does not track; the guides carry it without the header's disambiguating examples

**Severity:** Low
**Location:** `guides/cc-isolated-usage.md:976-977`, `guides/devcontainer-setup.md:267-268`; also `hooks/live-verify-gate.sh:55` and `:72-73`; mechanism at `hooks/live-verify-gate.sh:106`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses for a guardrail)
**Confidence:** High on the mechanism (executed, below); Low that a reader relies on it, since both guides and the header say to write the trailer on every gated commit and treat the hook as a backstop
**Legibility-target:** an agent or owner reading either guide who wants to know whether a commit spelled `git commit -m x -a&& git push` or `(cd sub && git commit -m x -a)` has its unstaged gated changes seen

**Evidence (verbatim):**

```
guides/cc-isolated-usage.md:976-977:
changes a gated file: it reads only the index of the worktree it runs in (plus, when `-a`,
`--all` or a cluster such as `-am` stands as its own word in the command, that worktree's unstaged changes to tracked files), so a commit made in

hooks/live-verify-gate.sh:72-73:
# match, such as `git -c KEY=VALUE commit`, and unstaged changes when `-a` is
# not its own word (`git commit -am"msg"`, `git commit -a;`); more are in

hooks/live-verify-gate.sh:106:
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
```

In shell terms `-a` in `git commit -m x -a;`, `-a&& git push`, `-a)`, `--all|tee log` and `"-a"` *is* its own word: the shell splits at `;`, `&`, `)`, `|` and strips the quotes, and git receives `-a` as a separate argument. The regex instead needs a blank (or the start/end of the command) on both sides. The header resolves the ambiguity by example: it lists `git commit -a;` as a case where `-a` is "not its own word", which tells the careful reader that "word" means blank-delimited text. The guides carry only the qualifier and point to the header for the misses, so a guide reader using the shell meaning would expect `-a&&` and `(… -a)` to be seen. Probe (scratch repo, tracked `devcontainer-config/Dockerfile` modified and unstaged, no trailer, hook run under `timeout 10`): `git commit -a -m x` rc=2, `git commit -am x` rc=2, `git commit -m x -ma` rc=2, but `git commit -am"x"`, `git commit -m x -a;`, `git commit -m x -a&& git push`, `(cd . && git commit -m x -a)`, `git commit "-a" -m x`, `git commit '-a' -m x`, `git commit -m x --all|tee log` all rc=0 (let through).

Why Low despite the floor rule: the violation mechanism (unstaged gated changes committed unseen through a regex that needs trailing whitespace) is pass 1's Medium, which this branch now documents in the header and routes to the dev cycle; this finding adds no new mechanism, only a residual definitional gap in how the qualifier is worded, mitigated in every location by the adjacent "write the trailer on every commit ... treat it as a backstop" instruction. The forms the guides' wording leaves ambiguous (`-a` immediately before `;`, `&&`, `|`, `)`, or quoted) are less common than the `-am"msg"` form the header names, since `-a` usually sits mid-command before `-m`.

**Recommendation:** Say what the regex needs rather than "its own word": e.g. "when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side", in the header and both guides; or add "(blank-delimited; `-a;` and `-am\"msg\"` are missed)" to each guide. Comment and prose only, within this branch's scope.

## Untested bypass candidates

None left untested for the `-a` detection this delta describes: the seven punctuation, quote and attached-argument spellings above were executed. Not re-examined in this pass (outside the delta, covered by pass 1 and the 2026-11-25 research doc): commit-pattern spellings at `:96`, trailer-name-in-text acceptance, and other-worktree cases.

## Endorsement Claims

- **Claim:** The delta changes no executable line of `hooks/live-verify-gate.sh`; every changed hook line in `bc2daee9..e0b1a01a` begins with `#`.
  **Location:** `hooks/live-verify-gate.sh:53-75`
  **Evidence:** read-static
  **Verified:** read the full `git diff bc2daee9..e0b1a01a -- hooks/live-verify-gate.sh`; all `+`/`-` lines fall inside the header comment block (lines 53-80).
  **Not verified:** the digest test `test/scripts/live-verify-trailer-scan.bats` (lines 295-296) was not run in this pass.
  **route: code-fact-check**

- **Claim:** The header's two named misses (`git commit -am"msg"`, `git commit -a;`) are let through by the hook with an unstaged gated change and no trailer, as stated.
  **Location:** `hooks/live-verify-gate.sh:72-73`, `:106`
  **Evidence:** executed
  **Verified:** scratch repo probe, rc=0 for both; control spellings `-a -m x` and `-am x` rc=2.
  **Not verified:** the same probe from a linked worktree rather than a plain repository.

- **Claim:** Changing "the full list is" to "more are in" removes the completeness overclaim pass 1 noted; the research doc records that the cited table does not list the `-a` spellings.
  **Location:** `hooks/live-verify-gate.sh:73-75`; `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
  **Evidence:** read-static
  **Verified:** read both changed passages.
  **Not verified:** the contents of section 5 and the bypass-family table of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md were not re-read in this pass.

- **Claim:** The "For the dev cycle" bullet states the code fix as not done and names the pre-mortem requirement and Q-379 [1]; it does not claim the gap is closed.
  **Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:43`
  **Evidence:** read-static
  **Verified:** read the bullet.
  **Not verified:** whether the dev cycle's harvesting actually picks up a research doc's "For the dev cycle" section (no grep hit for that heading under skills/dev-cycle or workflows in this worktree); the follow-up may need a roadmap or watching entry to be seen.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The delta is comment and prose only; the one regex it describes (`hooks/live-verify-gate.sh:106`, source S1) was exercised above, not changed.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "Stands as its own word" reads as a shell word; regex needs blanks; guides lack the header's examples | Low | B1, B2 | `guides/cc-isolated-usage.md:976-977`, `guides/devcontainer-setup.md:267-268`, `hooks/live-verify-gate.sh:55,72-73` | High (mechanism) / Low (reliance) |

## Overall Assessment

The delta fixes pass 1's Medium: the header no longer promises `-a` coverage unconditionally, names the attached-message and `-a;` misses, and drops the "full list" completeness claim; no reworded sentence now overstates what the hook checks under the blank-delimited reading the header's examples establish. One residual Low: "its own word" carries a shell meaning under which `-a;`, `-a&&`, `-a)` and `"-a"` would count as covered, and the guides state the qualifier without the header's examples. It is fixable in place with a few words of prose and does not indicate an architectural problem; the underlying regex gap is already routed to the dev cycle, though whether a research doc's "For the dev cycle" section is harvested is worth confirming. No findings above Low within the code paths read; the one `route: code-fact-check` endorsement is pending execution verification.

## Goal-Alignment Note

The goal is a merge decision on a comment-and-prose-only branch; this review stayed inside that frame, judging only whether the reworded text invites reliance the code does not support, and recommends a prose-only fix. It does not recommend the code change to the `-a` regex, which the brief places out of scope and which is already recorded as a follow-up. The one finding is Low and does not by itself block merge under the review-fix loop's usual bar; whether to take the wording fix in this pass is the author's call.
