Commit: 89f26a42
# Security Review — docs/dead-text-sweep-duet (final confirming pass)

**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files, +84/−32, docs only)
**Date:** 2026-12-14
**Based on:** code-fact-check k=3 at af41a535 (`docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final-r{1,2,3}.md`, `...-final2-r{1,2,3}.md`); pass-1 security review `docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md`
**Threat model:** `git show main:docs/constraints.md` H1, S1 (the diff does not touch constraints.md)

## Trust Boundary Map

```
B1: [Claude Code 2.1.341 changelog, via drift audit item 7] → [guides/bare-host-hook-wiring.md §3 note] → [operator's sandbox settings on the bare host]
B2: [sandboxed Bash commands (same-uid agent)]              → [sandbox denyRead / Read deny rules]      → [~/.ssh private keys]
B3: [DD step-1.0 keywords (agent-chosen from the problem)]  → [rg example in DD step 1.1]               → [agent's shell]
B4: [workflow text (pr-prep 1c, 6b; DD Path C; branch-strategy)] → [agent following the workflow] → [review / landing gates]
```

Input-source classification:

```
S1: drift-audit claim about 2.1.341 — deploy-time doc text — trusted as guidance only; unverified upstream fact (note says so)
S2: operator's ~/.claude/settings.json sandbox block — deploy-time (host-only, outside this repo) — trusted for config; not changed by the diff
S3: DD step-1.0 keywords — request-time, agent-authored, may echo outside problem text — UNTRUSTED toward shell-exec sinks
S4: workflow prose in this repo — runtime-mutable by any same-uid loop (agent-writable checkout) — input to agents, not a gate source (H1)
```

The diff is docs-only: no script, hook, settings template or test changed. The one security-relevant addition is the SSH note (B1/B2), which steers how an operator responds to a sandbox default; the rest removes dead round-claim machinery and a historical HTML comment (B4) and swaps a full-file read for a targeted `rg` (B3). No gate's logic moves into agent-writable text, so H1 is untouched.

## Findings

#### SSH note's "nothing else would keep them out" covers the sandbox only; the file Read tool already reaches ~/.ssh

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md:127-134`
**Boundary:** B2
**Move:** 5 (invert the access control model)
**Confidence:** High
**Legibility-target:** operator reading §3 when SSH git fails

Evidence (verbatim, guide): "Prefer running that `git` outside the sandbox (your own terminal) over re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command, and the credential `denyRead` above does not list `~/.ssh`, so nothing else would keep them out."
Evidence (verbatim, `hooks/wiring.json:136-140`): `"Read(/{{CLAUDE_DIR}}/.credentials.json)", "Bash(*.credentials.json*)", "Read(~/.config/gcloud/**)", "Read(~/.npmrc)",` (no `~/.ssh` entry).

The note is accurate for sandboxed Bash, and the recommendation (keep the upstream default, run SSH git outside) is the right direction and states its residual risk as S1 asks. But there is no `Read(~/.ssh/**)` deny either, so Claude's file Read tool, which the sandbox does not confine, can already read the keys. A reader may take "nothing else would keep them out" to mean the keys are currently protected everywhere except via the sandbox. This is not a new exposure; the diff introduces no mechanism, only guidance whose scope is narrower than it may read. Per S1, adding a sandbox deny whose bypass (the Read tool) is already allowed would be disproportionate on its own, which is a reason to name the gap, not to add a restriction here.

**Recommendation:** Optional: scope the clause ("nothing else in the sandbox config would keep them out; the file tools are not denied `~/.ssh` either"), or file a dev-cycle item on whether `Read(~/.ssh/**)` belongs in the credential deny list alongside `~/.config/gcloud/**`. Not a merge blocker.

## Untested bypass candidates

The diff adds or modifies no guardrail, matcher or filter (move #11 not engaged). The one guard-adjacent text, pr-prep step 1c's fallback trigger, is unchanged; its removed HTML comment described the suppression rule but the code block that implements it is byte-identical. Pass 1's pre-existing note (any `docs/working/pre-mortem-*.md` suppresses the trigger, not a branch-scoped one) still stands and remains deferred to the dev cycle; it is a review-coverage gap for honest slips, not something this diff changes.

## Endorsement Claims

- **Claim:** The diff changes no executable file: every changed path is Markdown under `docs/`, `guides/` or `workflows/`.
  **Location:** diffstat of the scoped range
  **Evidence:** executed
  **Verified:** `git diff --stat ec055635...HEAD -- . ':!docs/reviews'` lists 6 `.md` files only.
  **Not verified:** whether any script parses the edited Markdown at run time (fact-check reported nothing live reads the removed round-claim section; not re-run here).
- **Claim:** pr-prep step 1c's trigger code block is unchanged; only the HTML comment above it was removed.
  **Location:** `workflows/pr-prep.md:107-127`
  **Evidence:** read-static
  **Verified:** the diff hunk at `@@ -106,28 +106,6 @@` deletes lines 109-130 (comment) and leaves the `bash` block as context.
  **Not verified:** how agents behave without the separability note during a future self-eval of this step.
- **Claim:** The new `rg` example in DD step 1.1 follows the existing step-1.0 quoting pattern and reads only `docs/decisions/`.
  **Location:** `workflows/divergent-design.md:77`
  **Evidence:** read-static
  **Verified:** step 1.0 (line 58) uses the same double-quoted alternation over `docs/decisions/*.md`.
  **Not verified:** keyword values an agent substitutes at run time (S3).
- **Claim:** The SSH note recommends against widening sandbox read access and states the residual risk of doing so.
  **Location:** `guides/bare-host-hook-wiring.md:127-134`
  **Evidence:** read-static
  **Verified:** note text and `hooks/wiring.json` deny list (no `~/.ssh`).
  **Not verified:** the operator's live `~/.claude/settings.json` sandbox block (host-only; not read) and the 2.1.341 changelog itself (no egress; the note flags this).

## Primitive sweep

Primitive: shell exec of agent-substituted text (documented commands)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/divergent-design.md:77` `rg -n -i "keyword1\|keyword2" docs/decisions/` | S3 | none (double quotes) | cleared: keywords are agent-chosen 2-4 words, same pattern as pre-existing step 1.0 (line 58); a planted `$(...)` would need outside text copied verbatim into a keyword, low likelihood. Single quotes would be the stricter form if the line is touched again |

No other dangerous primitive in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | SSH note's "nothing else would keep them out" is sandbox-scoped; file Read tool already reaches ~/.ssh | Informational | B2 | `guides/bare-host-hook-wiring.md:127-134` | High |

## Overall Assessment

Docs-only change with no executable or gate-logic edits; H1 and S1 are respected, and the pass-1 finding (SSH note lacked residual risk) is fixed and now accurately states that the credential `denyRead` lacks `~/.ssh`. The only remaining observation is Informational: the note's protection claim is sandbox-scoped while the Read tool already has access to `~/.ssh`, a pre-existing gap worth a dev-cycle item rather than a fix round. Safe to merge from a security standpoint within the code paths read; the read-static endorsement claims are scoped with their `Not verified` hops named.

## Goal-Alignment Note

**User goal:** Review branch docs/dead-text-sweep-duet before it merges.
**Served:** Yes. The security pass found no Medium-or-above issue; the branch's stated aim (removing dead loop residue, pointing PR batching at the size cap, a targeted decision-log search, an SSH note with residual risk) is met without weakening any gate.
**Gaps:** The operator's live host settings and the 2.1.341 changelog were not readable from here; the SSH note's accuracy rests on the drift audit, as the note itself says.
