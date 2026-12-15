Commit: 1163216d

# Security Review — fix/bound-review-by-choice (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` (worktree `/workspace/.worktrees/wt-2026-12-15-bound-review-by-choice`); security-relevant files: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`
**Date:** 2026-12-14
**Based on:** Stage 1 merged fact-check summary (`fc-summary-final.md`, M1-M7); threat model H1/S1 from `refs/heads/main:docs/constraints.md` (lines 3, 15; the diff does not touch it)

Commit: 1163216d

## Trust Boundary Map

```
B1: [cycle reads installed SKILL.md prose]   → [cycle's choice of Policy: line in a brief] → [brief on main, read by --status/--merge]
B2: [brief Policy:/Paths: on main + branch diff] → [build-loop.sh --merge: nrules/srules, floor(), NEVER_RES] → [self-merge onto main]
B3: [self-merged off-floor host-run file (install.sh, hooks/)] → [release paste / release entry] → [owner's host]
B4: [SKILL.md text in the checkout]          → [bats sect/grep/awk]                         → [test verdict]
```

```
S1: skills/dev-cycle/SKILL.md (installed copy)  — deploy-time (live after release) — trusted as instructions; agent-read judgment, enforces nothing
S2: brief Policy:/Paths: lines on main           — runtime-mutable (cycle writes them) — UNTRUSTED for the merge decision; code re-checks every path (srules/nrules)
S3: docs/dev-cycle.md Self-merge never: on main  — runtime-mutable (owner's file, on the floor) — trusted for the denylist; read from main, not a worktree
S4: repo checkout SKILL.md read by bats          — request-time (branch) — trusted for a text-pin verdict only; no exec/eval sink
```

The diff changes only S1, which is input to B1: it changes when a cycle writes `Policy: review` for a brief that could self-merge. It changes no code on B2: `--merge` still applies the floor, the never globs, the `Paths:` allowlist, path form and file mode to every path of a self-merge brief (`scripts/build-loop.sh:1630-1720`, `scripts/lib/dev-cycle-read.sh:1090-1107`), so a cycle's more frequent `Policy: self-merge` cannot land a path the code refuses.

## Findings

#### Step 8 routes a later host-run edit straight to "self-merges" without pointing at the Rules' ask-before-act for "their host"

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1112-1116`, read with `skills/dev-cycle/SKILL.md:128-134`
**Boundary:** B1, B3
**Move:** 5 (invert the access model), 2 (implicit assumption)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`skills/dev-cycle/SKILL.md:1112-1116`):
> `` instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`, so that ``
> `unit comes as a merge entry of its own, and a host-run file is the next case); and the kind`
> `of path the work changes, or how many sessions run it (the owner's `Self-merge never:` line`
> `says which kinds wait for them: a path off the floor and off that line self-merges, a`
> `host-run file included, and a glob to add there is its own question). A path the floor or a`

Evidence (`skills/dev-cycle/SKILL.md:129-130`):
> `` acting on it would change what is theirs (an instruction file, `docs/constraints.md`, ``
> `` `docs/decisions/`, `docs/dev-cycle.md`, their host), spend their time or quota, reorder ``

The quota non-reason explicitly re-routes to the ask-before-act path ("a spend that needs the owner is asked before the brief is written", line 1109); the "later change to what is theirs" non-reason does not, and ends by pointing at "a host-run file ... self-merges". The Rules' list counts "their host" as the owner's, and the text never says whether a repo file that runs on the host (`devcontainer-config/install.sh`, `hooks/`) is "their host" (fact-check caveat r1). A cycle can read the pair as: an install.sh edit needs no owner ask at all, only the merge policy, which self-merges it. That is an honest-slip reading, not a hostile one, so it is in scope. Impact is bounded: the owner already accepted self-merged `install.sh` and `hooks/` (`docs/dev-cycle.md` lines 49-56 on main; H1's interim exception), the release entry flags self-merged subjects, and the gate code is unchanged. So this is not a weakening of any coded gate, and the residual the step-8 text states ("a host-run file included") is the one the code and the owner's settings leave; the gap is only that the ask-before-act route for a host edit is not pointed at where the cycle now decides it. Rated Low rather than Medium because the mechanism ends in an outcome the owner has explicitly accepted (no security property the project claims is violated); Confidence Medium because whether a cycle applies "their host" to repo files was already ambiguous before this diff.

**Recommendation:** Either drop "and a host-run file is the next case" (it reads as if a host-run file, too, comes as a merge entry, and then the next clause says it self-merges), or add to the third non-reason that an edit to what the Rules count as the owner's is still asked before the brief, as the quota clause does. Optionally say in the Rules whether "their host" means the host machine only.

#### The step 8 and Rules text understate what the code refuses (fact-check M1, M2, M3), in the fail-closed direction

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1111-1116`, `skills/dev-cycle/SKILL.md:134-137`
**Boundary:** B2
**Move:** 5
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence (`skills/dev-cycle/SKILL.md:1115-1116`):
> `says which kinds wait for them: a path off the floor and off that line self-merges, a`
> `host-run file included, and a glob to add there is its own question). A path the floor or a`

Evidence (`skills/dev-cycle/SKILL.md:135-136`):
> `it, not the merge of work already done, which the brief's `Policy:` line (step 8) and, at`
> `the merge, the self-merge floor and the never globs (step 7) decide; a loop's pick is still`

Each inaccuracy says more self-merges (or a different route) than the code allows: `--merge` also refuses a path off the `Paths:` line, a bad path form, a non-file mode, and (under every policy) `docs/constraints.md` and `docs/dev-cycle.md` (`scripts/build-loop.sh:1644-1648`, `1706-1720`). None makes the cycle believe a gate holds that does not. Security-neutral; M1's text fix is already escalated by Stage 1 and needs the matching pin change at `test/scripts/build-loop-orchestrator.bats:551`. Listed only so the synthesis does not count it twice as a security item.

**Recommendation:** None beyond Stage 1's M1 escalation.

## Untested bypass candidates

The diff adds no coded guardrail; the "guardrail" is agent-read prose (S1). Candidates against the prose bound, all traced by reading (none executable, the effect shows only in later cycle records):
1. Cycle argues quota into "a real choice of theirs" — traced: the text names quota as a non-reason with the reason why; residual is the research doc's watch (Reverse branch). Not testable hermetically.
2. Cycle writes review with no by-choice sentence for a self-mergeable brief (skips the bound entirely) — traced: the text makes self-merge the default without a reason (line 1119-1120); nothing in code counts it. Effect is only extra owner attention, not a security loss.
3. Cycle uses the Rules clause to merge a review brief without the owner — traced: the clause says the brief's `Policy:` line decides; a review brief's merge is code-held (`scripts/build-loop.sh:1336` requires `Policy: self-merge` on the brief and `policy self-merge set`). Not reachable without editing the brief on main, which is a hostile act (out of scope, S1).

## Endorsement Claims

- **Claim:** The diff changes no gate code, settings line, floor, never line or constraints line; every changed path is prose, a text pin, a record or a working doc.
  **Location:** diff `--stat`
  **Evidence:** executed
  **Verified:** `git diff --stat refs/heads/main...HEAD` and the no-reviews patch: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/failure-patterns.md`, `docs/working/research-...md`, `docs/reviews/*`.
  **Not verified:** the `docs/reviews/` files' contents beyond their paths.
- **Claim:** A cycle writing `Policy: self-merge` more often cannot by itself land a path the floor, the never globs or the `Paths:` allowlist refuses: `srules` runs those checks per path for every self-merge brief.
  **Location:** `scripts/build-loop.sh:1700-1720`, `scripts/lib/dev-cycle-read.sh:1090-1107`
  **Evidence:** read-static
  **Verified:** read `srules`, `nrules`, `floor`, `truthrule`, `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`), and the policy check at `scripts/build-loop.sh:1336`.
  **Not verified:** `check_line`'s call order into `srules` for every changed path (the caller one hop up).
  **route: code-fact-check**
- **Claim:** The Rules clause removes no hold the test previously had at merge: before the diff, step 7 already let a self-merge brief's pick go ahead, named under its `merged` line ("A skip is recorded, and the merge goes ahead").
  **Location:** `skills/dev-cycle/SKILL.md:938-950`
  **Evidence:** read-static
  **Verified:** read step 7's `ready` bullet whole; the diff deletes no line of it (3 removed lines in the skill, all replaced in the three edited passages).
  **Not verified:** other skills or workflows that cite the Rules' test (docs sweep in the research doc reports none).
- **Claim:** The step 6 rider leaves a merged brief in `briefs/` for one iteration without it holding a slot or being re-dispatched, since a brief's state comes from main via `--check-brief` and a `done` brief holds no slot.
  **Location:** `skills/dev-cycle/SKILL.md:786-789`, `224-227`
  **Evidence:** read-static (Stage 1 executed the merge mechanics)
  **Verified:** read the slot rule and the rider; Stage 1's probe shows the committed-then-merge order yields `Status: done`.
  **Not verified:** step 10's dispatch filter text beyond "on the default branch before step 10 dispatches".
- **Claim:** The new bats case has no exec, eval or network sink: it reads the skill file with `grep`, `awk`, `cut` and bash pattern matching, every value quoted; a duplicated block-end line would make `[ "$c" -gt "$e" ]` error and the test fail, not pass.
  **Location:** `test/scripts/build-loop-orchestrator.bats:369-393`
  **Evidence:** read-static
  **Verified:** read the case whole; `grep -n "line a loop's merge changes\."` matches exactly one line (1100) today.
  **Not verified:** the `sect` helper's body.

Primitive sweep: no dangerous primitives in scope (the only shell in the diff is the bats case's text reads; no eval, `sh -c`, fetch or deserialization).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Step 8 routes a later host-run edit to "self-merges" without pointing at the Rules' ask-before-act for "their host" | Low | B1, B3 | `skills/dev-cycle/SKILL.md:1112-1116` | Medium |
| 2 | Text understates code refusals (M1-M3), fail-closed direction | Informational | B2 | `skills/dev-cycle/SKILL.md:1111-1116, 134-137` | High |

## Overall Assessment

A text-only change on the agent-judgment side of the merge path. It narrows when a cycle chooses review for a brief the code would let self-merge, and every merge-time check (floor, never globs, `Paths:` allowlist, path form, mode, the rules every merge applies) stays in code that the diff does not touch. It removes no owner review the code enforces. The owner can still force review through an answer quoted with its PATH:LINE or a new never glob. The residual it states (an off-floor host-run file self-merges) is the one H1's interim exception and `docs/dev-cycle.md` record as accepted. The rider and the Rules clause change no security property. The one actionable point is legibility: finding 1, a Low reading hazard around "their host". No findings above Low within the code paths read; endorsement claims pending execution verification.
