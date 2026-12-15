Commit: a905603c

# Security Review — docs/dead-text-sweep-duet (iteration 1)

**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD` (HEAD a905603c): `workflows/pr-prep.md`, `workflows/divergent-design.md`, `workflows/branch-strategy.md`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-14-dead-text-sweep.md`
**Date:** 2026-12-14
**Based on:** code-fact-check pass k=1 (summary in the review brief); threat model H1/S1 from `git show main:docs/constraints.md`, quoted in the brief

## Trust Boundary Map

```
B1: [upstream changelog text, via drift audit item 7] → [guides/bare-host-hook-wiring.md §3 note] → [operator's ~/.claude/settings.json sandbox block]
B2: [sandboxed Bash command, possibly steered by outside text] → [bwrap sandbox denyRead / new 2.1.341 default] → [SSH keys / cloud logins on the bare host]
B3: [docs/working/pre-mortem-*.md files in the checkout] → [pr-prep step 1c fallback check] → [decision to skip the pre-mortem on a high-risk diff] (unchanged; comment removed around it)
B4: [unresolved Path C DD decision in a non-interactive run] → [docs/working/questions.md entry] → [owner] (machine-copy branch removed)
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | Drift-audit claim about CC 2.1.341 (unverified from inside the sandbox) | deploy-time doc text | Trusted as a pointer for the operator; not trusted as a fact (research doc line 33 says so) |
| S2 | Operator-chosen sandbox settings (`allowRead`/`denyRead`, excluded commands) | host config, operator-mutable | Trusted (operator); a relaxation here widens what B2 exposes |
| S3 | Files under `docs/working/` matching `pre-mortem-*.md` | agent-writable checkout content | Input to a skip decision, not a source of gate logic (H1) |
| S4 | Workflow prose read by agents | code-constant | Trusted |

What enters from outside is one upstream changelog claim (S1), which the new note turns into operator guidance about the sandbox (B1 → B2). The remaining hunks remove prose; the pre-mortem check's executable block (B3) and the Path C questions.md routing (B4) are left intact, so no control was removed. The diff adds no code, hooks or gates.

## Findings

#### 1. SSH sandbox note says to allow SSH and gives no residual risk or narrower option

**Severity:** Low
**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Boundary:** B1, B2
**Move:** 1 (trust boundaries), 5 (invert the access model)
**Confidence:** Medium
**Legibility-target:** operator setting up the bare-host sandbox

Evidence (verbatim, complete bullet read at lines 122-131):
```
- **`sandbox`:** enable it. Set `denyRead` to mirror the credential deny list, and
  ...
  Note (not verified from inside the container): the upstream-drift audit of
  2026-12-14 (item 7, `docs/working/feedback/claude-workflows upstream-drift audit.md`)
  reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer
  read SSH or cloud logins by default. Expect `git` over SSH to fail inside the
  bare-host sandbox until you allow it.
```

The new upstream default works in the same direction as the bullet's own instruction ("Set `denyRead` to mirror the credential deny list"). It is also the bare-host counterpart of the container path's H1 credential-denial property (`guides/devcontainer-setup.md:206`: "`~/.ssh/canary` and the host home are invisible inside"). The note's only guidance is "until you allow it". An operator who reads that as "re-allow SSH key reads for the sandbox" makes private keys readable to every sandboxed command, including commands that outside text has steered (prompt injection is in scope under S1). Nothing tells them that this undoes a credential denial the guide asks for two lines earlier, or that narrower options exist (run `git push` outside the sandbox, from the operator's own terminal, or through an excluded command). S1 accepts a relaxation only when it states its residual risk. This one does not. Severity stays Low because the text is guidance, not a mechanism: it changes nothing until the operator acts, and it does not say how to allow SSH. The unverified status of S1 is stated properly.

**Recommendation:** End the note with something like: "Prefer running `git` over SSH outside the sandbox (your own terminal, or an excluded command) over re-allowing `~/.ssh` reads. Re-allowing them makes your keys readable to every sandboxed command and reverses the credential `denyRead` above."

#### 2. Pre-mortem fallback suppression is repo-wide, not branch-scoped, and the removed note was the only text claiming otherwise (pre-existing)

**Severity:** Informational
**Location:** `workflows/pr-prep.md:111-114` (unchanged block); removed comment formerly at about lines 109-129 on the base
**Boundary:** B3
**Move:** 3 (error path), 5 (invert the access model)
**Confidence:** High

Evidence (unchanged code, complete fenced block read):
```
PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)
...
if [[ -z "$PREMORTEM_EXISTS" ]] && { [[ "${LOC_TOTAL:-0}" -gt 500 ]] || [[ -n "$HIGH_RISK_PATHS" ]]; }; then
```
Removed comment (diff, excerpt): `R2 (this step) — skipped-by-default; the trigger fires only when no \`docs/working/pre-mortem-*.md\` artifact exists for the branch` … `Separability test: if the existence of a branch-scoped pre-mortem artifact no longer suppresses this step, R2 has regressed toward R1`.

`git ls-files docs/working` on this branch lists `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (last touched in 0857d3d8). Because the glob is not branch-scoped, `PREMORTEM_EXISTS` is non-empty for every branch in this repo. The fallback therefore never fires here, even on a diff under `auth|crypto|migration` paths, and the step's echo text ("for this branch") overstates what is checked. The diff did not cause this. Removing the comment loses no control: the executable check is byte-identical, and the comment's own "branch-scoped" premise was already false. I report it because the brief asked whether the removed text carried a security-relevant control. It did not, but the control it described is weaker than the prose says. No security impact from the diff, so this finding is not counted toward any gate.

**Recommendation:** Out of scope for this docs sweep. File a follow-up to scope the check to artifacts the branch adds (`git diff --name-only main...HEAD -- 'docs/working/pre-mortem-*.md'`), or to `pre-mortem-<branch-slug>.md` as step 1c already names it.

## Untested bypass candidates

None. The diff adds and modifies no guardrail, matcher or filter (the pre-mortem check is unchanged; Finding 2 traces it).

## Endorsement Claims

- **Claim:** The only text removed from the pr-prep step 1c hunk is an HTML comment. The fenced check, the "If the trigger fires" paragraph and the completion criterion for the fallback are unchanged.
  **Location:** `workflows/pr-prep.md:106-133`
  **Evidence:** read-static
  **Verified:** the pr-prep hunk in the diff is 22 lines, all inside `<!-- … -->`; lines 106-133 read in full on HEAD.
  **Not verified:** whether any self-eval or script consumed the comment's "Separability test" (the fact-check reports no script/test/skill reads the removed DD section; the comment was not separately grepped by a consumer run).
- **Claim:** The Path C route that puts an unresolved decision in front of the owner (`docs/working/questions.md` entry, `you: judgment`, Interim line) is kept word for word. Only the "machine copy" bullet and its checklist clauses were removed.
  **Location:** `workflows/divergent-design.md:341-345, 418`
  **Evidence:** read-static
  **Verified:** diff hunk at @@ -338: the questions.md bullet text is unchanged apart from its lead-in label. The step-4 checklist clause (C) still requires the questions.md entry.
  **Not verified:** `docs/decisions/012-…` still describes the round-claim producer. Whether that record now needs a note is a doc-consistency question, not a security one.
- **Claim:** The branch-strategy edit points large-PR batching at pr-prep's size cap instead of a fixed "3-4 larger PRs", so it does not invite PRs over the cap.
  **Location:** `workflows/branch-strategy.md:150`
  **Evidence:** read-static
  **Verified:** new text "each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)"; the fact-check reports that the anchor resolves.
  **Not verified:** rendering of the anchor in the GitHub markdown view.
- **Claim:** The DD prior-decision search change adds a read-only `rg` over `docs/decisions/` and no write or exec sink.
  **Location:** `workflows/divergent-design.md:77`
  **Evidence:** read-static
  **Verified:** the added line's only command is `rg -n -i "keyword1|keyword2" docs/decisions/`. Keywords come from the agent's own step 1.0, which per the CLAUDE.md rule are passed as one argv element.
  **Not verified:** how an agent quotes keywords containing shell metacharacters when it builds the command. That is general agent behaviour, not something this diff introduces.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds prose and one example `rg` invocation, and the shell block in pr-prep step 1c is unchanged.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | SSH sandbox note says to allow SSH and gives no residual risk or narrower option | Low | B1, B2 | `guides/bare-host-hook-wiring.md:127-131` | Medium |
| 2 | Pre-mortem fallback suppression is repo-wide; removed note claimed branch-scoped (pre-existing) | Informational | B3 | `workflows/pr-prep.md:111-114` | High |

## Overall Assessment

This docs-only diff removes no security control. The pre-mortem fallback logic and the Path C owner-routing are intact, and the removed text was rationale and an unconsumed machine-copy format. The one item to fix before merge is small. The new bare-host SSH note says to "allow" SSH under the sandbox without naming the residual risk or the narrower option. That runs against S1's requirement that a relaxation state its residual risk, and against the credential `denyRead` the same bullet asks for. Adding one sentence fixes it. Finding 2 is a pre-existing weakness worth a follow-up, not a blocker. No findings beyond these in the paths read. The endorsement claims are read-static and their `Not verified` hops are named.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-2026-12-14-dead-text-sweep/docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md (first line `Commit: a905603c`), structured per the security-reviewer skill.
- **Answered:** Whether removed text carried a security-relevant control: no. The pre-mortem comment was rationale only (the check is unchanged, see Finding 2), and the Path C questions.md routing is kept. Whether the SSH note is safe guidance: mostly. It is correctly labelled unverified, but it nudges toward re-allowing SSH reads without stating the residual risk (Finding 1, Low).
- **Out of scope:** Fixing either finding (critic role). Verifying the 2.1.341 changelog itself (no egress). The stale "Round 1 rejection (commit `3dbcd78`)" line at pr-prep.md:376 that the fact-check flagged is a doc-accuracy issue with no security bearing.
- **Escalate:** Nothing. No HALT pattern matched.
