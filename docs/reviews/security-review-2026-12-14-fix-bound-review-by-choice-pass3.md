Commit: 2ffecdd9

Orchestrator note, added after the report came back: its endorsement "No gate file changed" was refuted in Stage 2.5 (claim 23b of the merged fact-check report). `skills/dev-cycle/SKILL.md` is gate code by the gate's own pattern, as this report's next endorsement says; read the phrase as "no gate script changed". The report is otherwise as the critic returned it.

# Security Review: fix/bound-review-by-choice (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` in `/workspace/.worktrees/wt-2026-12-15-bound-review-by-choice`, read without `docs/reviews/` (records only). Changed files: `skills/dev-cycle/SKILL.md` (Rules bullet, step 6 rider, step 8 paragraph), `test/scripts/build-loop-orchestrator.bats` (one pin), `docs/failure-patterns.md` (FP-212, FP-213), `docs/working/research-2026-12-15-bound-review-by-choice.md`
**Date:** 2026-12-14
**Based on:** Stage 1 merged fact-check summary `fc-summary-final3.md` (k=3: 0 Incorrect, 0 Stale, 4 Mostly accurate, all in the research doc)

Commit: 2ffecdd9

## Trust Boundary Map

```
B1: [cycle's judgment in step 8: reason text]      → [brief's Policy:/Paths: lines]           → [build-loop.sh --merge from main's commit (floor, never globs, N rules, Paths allowlist)]
B2: [loop's finished branch]                       → [--merge self-merge, or merge entry]     → [default branch; host via install.sh at release]
B3: [owner answers / answers files on main]        → [quoted PATH:LINE in a by-choice reason] → [brief written Policy: review]
B4: [this branch's own SKILL.md text]              → [GATE_CODE ^skills/dev-cycle/]           → [merge-gate- entry, then installed root-owned copy at release]
```

```
S1: cycle-written reason text in a brief      — runtime-mutable (agent-written per brief) — UNTRUSTED for gate decisions (no script reads it, H4); trusted only as a record
S2: owner answer lines on the default branch  — runtime-mutable (owner-written)           — trusted for "settles"/"asks to see" only on main, never a loop branch or marker (Rules)
S3: Self-merge never: line in docs/dev-cycle.md — deploy-time-ish (owner, read via --settings from main) — trusted for merge-gate sinks
S4: GATE_CODE regex / floor() in scripts/lib/dev-cycle-read.sh — code-constant, unchanged by the diff — trusted
S5: SKILL.md path read by the new bats case   — code-constant (repo file)                — trusted (grep/awk read only)
```

The diff changes agent-read prose (B1, B3) and no executable gate (S4 unchanged). Its only security-relevant effect is that the cycle's discretionary "review by choice" layer, which sat in front of B2, is narrowed: briefs that previously went to the owner for "the kind of path" (host code, an enforcement file) now default to `Policy: self-merge`, with the code gate (floor, never line, N rules, `Paths:` allowlist) deciding as before.

## Findings

#### The narrowing removes the cycle's discretionary review for host-run paths (install.sh, hooks/); the residual is accepted and stated, and the merge-gate entry should carry it

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1111-1118` (step 8, "and the kind of path the work changes, or how many sessions run it ... is its own question" and "so a brief with no such reason is written `Policy: self-merge`"); residual stated at `docs/working/research-2026-12-15-bound-review-by-choice.md:298`
**Boundary:** B1, B2
**Move:** 5 (invert the access-control model), 11 (bypass enumeration)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Before this branch, two of the 2026-12-14 reasons and the two 2026-11 ones ("host code", "an enforcement file") routed units to the owner by choice; under the new text the kind of path is named as a non-reason, so such a unit is written `Policy: self-merge` unless the owner adds a never glob. The code floor does not hold these paths: `floor()` (`scripts/lib/dev-cycle-read.sh:1090-1108`) refuses truth/cycle records, GATE_CODE (`^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/`), others' working docs and reviews, instruction-file walks and dot paths; `devcontainer-config/install.sh` and `hooks/` are on none of these, and `docs/dev-cycle.md:11` reads `Self-merge never: workflows/`. So an honest-slip bug in a self-merged `install.sh` reaches the host at the next release before the owner sees its diff. This is the H1 interim exception (Q-149 [2]) and the cost `docs/dev-cycle.md:47-53` records as accepted; under S1 a relaxation that states its residual is valid, and the evidence (0 of 31 outcomes changed, then six entries all answered [1]) says the removed layer bought little. The research doc states the residual correctly (line 298; checked against `floor()` above). No finding against the text; the point is relay: the residual sits in the research doc's "For the dev cycle" section, not in the skill, so the owner sees it only if the merge-gate entry says it.

**Recommendation:** The orchestrator's merge-gate entry for this branch should carry, in one line, that host-run and enforcement paths (`devcontainer-config/install.sh`, `hooks/`) no longer go to review by choice and self-merge unless the owner adds a never glob (the research doc's bullets 3 and 5 already plan this). No change to the diff.

## Untested bypass candidates

The diff adds a prose guardrail (step 8's bound), not a gate. Candidates against it, split by direction:

Toward wrongful self-merge (the security direction), traced read-static through the unchanged gate:
- A cycle writes `Policy: self-merge` for a path the floor refuses: `--merge` prints the deny and falls through to a merge entry (`SKILL.md` step 7, "A refusal of the paths ... falls through to review"; `floor()` read). Traced, not executed.
- A cycle omits a needed path from `Paths:`: the gate refuses unlisted paths (step 7 "K of N changed paths refused"; `docs/dev-cycle.md:22-26`). Traced from text, `srules` not read.
- A cycle misreads the Rules' new clause as "an edit to what is theirs needs no ask once built": the clause names "an edit to what is theirs" as an act the test governs before it happens (`SKILL.md:134-136`); the gate still enforces floor and N rules on the merge. Traced.

Toward needless review (attention cost, not a security risk; untested, left to the watch in the research doc):
- A non-reason reworded as a choice ("whether it lands, given quota").
- A loose quote of an older owner answer as one that "asks to see the unit".
- Writing review without the sentence while claiming a floor refusal that `--merge` would not make.

Because these remain untested, the prose bound itself is not endorsed below.

## Endorsement Claims

- **Claim:** The diff changes no executable gate file: outside `docs/reviews/`, the changed paths are exactly `docs/failure-patterns.md`, the research doc, `skills/dev-cycle/SKILL.md` and `test/scripts/build-loop-orchestrator.bats`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff refs/heads/main...HEAD --name-only | grep -Ev '^docs/reviews/'` printed those four paths.
  **Not verified:** the content of the `docs/reviews/` files beyond their being review records (FC confirmed the five override-log rows).
  **route: code-fact-check**
- **Claim:** No path in the diff matches `hooks/live-verify-gate.sh`'s enforcement or host-tool regexes, so no `Live-verified:` trailer is owed.
  **Location:** `hooks/live-verify-gate.sh:116,124`
  **Evidence:** read-static
  **Verified:** both regexes are anchored at `^devcontainer-config/`; no changed path starts there.
  **Not verified:** the hook's handling of the `docs/reviews/` paths (not run).
- **Claim:** This branch itself cannot self-merge: `skills/dev-cycle/SKILL.md` matches GATE_CODE, so it lands only through a `merge-gate-` entry, and cycles read the root-owned installed copy, keeping H1 for the new text.
  **Location:** `scripts/lib/dev-cycle-read.sh:1063`
  **Evidence:** read-static
  **Verified:** the GATE_CODE regex text and its use in `floor()` (FLOOR_WHY=gate).
  **Not verified:** `--approved`'s separate GATE_CODE test in `scripts/build-loop.sh`.
  **route: code-fact-check**
- **Claim:** The research doc's residual statement, that neither the floor nor today's never line holds `install.sh` or `hooks/`, matches the code.
  **Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:298`
  **Evidence:** read-static
  **Verified:** `floor()` branches and `docs/dev-cycle.md:11` (`Self-merge never: workflows/`).
  **Not verified:** `truthrule`, `truthwalk` and `isstart` bodies (whether an @-import from an instruction file could pull in a `hooks/` path).
- **Claim:** The step 8 "an answer of theirs that asks to see the unit" clause errs toward review: a misattributed quote yields more owner contact, not less.
  **Location:** `skills/dev-cycle/SKILL.md:1106-1107`
  **Evidence:** read-static
  **Verified:** the clause only adds a reason for `Policy: review`; the Rules limit settling answers to main, never a loop's branch or marker (`SKILL.md:131-134`).
  **Not verified:** how a cycle handles a quoted answer that a later answer reverses.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The new bats case runs `grep`, `awk`, `cut`, `tr` and `sect` on the repo constant `$REPO_ROOT/skills/dev-cycle/SKILL.md` (S5); it does not exec, fetch, deserialize or interpolate untrusted text into a shell.

## Out of scope (constraints S1)

- A deliberately hostile cycle or loop that writes a non-reason as a by-choice reason, or a false `Policy: self-merge`, to steer what the owner sees: needs a hostile loop; the code gate still bounds what lands. Informational, out of scope (constraints S1).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Host-run paths lose the discretionary by-choice review; residual accepted and stated; the merge-gate entry should carry it | Informational | B1, B2 | `skills/dev-cycle/SKILL.md:1111-1118` | High |

## Overall Assessment

The change is prose only and weakens no gate: every check that decides whether work lands without the owner (floor, never globs, N rules, `Paths:` allowlist, GATE_CODE routing) is code, unchanged, and run from main's commit. The narrowing moves some units from an agent-discretionary review to self-merge, and the only security-relevant ones (host-run `install.sh`, `hooks/`) fall in the cost the owner accepted under Q-149 [2] and the H1 interim exception; the research doc states that residual correctly, and the step 8 text does not claim the later unit waits for the owner. The new Rules clause keeps the needs-the-owner test in force before an edit to what is theirs, so it cannot be read as waiving asks for owner files. Step 6's rider and FP-212/FP-213 have no security consequence. The one thing to do is relay: the merge-gate entry should name the host-run residual in a line. No findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** Every design-level security consequence of the diff (above all: does the new skill text let work that should wait for the owner merge without them, weaken a gate, or state a residual risk wrongly) is either reported as a finding with verbatim evidence and a severity under the project's threat model, or explicitly cleared with the scope that was checked.
- **Answered:** Wait-for-owner bypass: cleared, gates unchanged, and what newly self-merges is within the accepted never-line costs (Finding 1, Informational). Gate weakening: cleared, no gate file changed and no enforcement-regex match. Residual stated wrongly: cleared, the research doc's line 298 matches `floor()` and the never line, and the step 8 text makes no "waits for the owner" claim (FC caveat agrees). Rules clause: cleared, it keeps asking before edits to the owner's files. Rider, FP entries, bats pin: no security consequence.
- **Out of scope:** hostile-cycle misuse of the reason text (S1); `docs/reviews/` record content; the research doc's Mostly-accurate items N1-N4, none of which misstates a risk in the less-safe direction (N1 understates owner contact).
- **Escalate:** nothing.
- **Decisions I made:** I read `truthrule`, `truthwalk` and `srules` only as far as `floor()` calls them, and recorded that hop as not verified rather than reading the 3,000-line gate.
