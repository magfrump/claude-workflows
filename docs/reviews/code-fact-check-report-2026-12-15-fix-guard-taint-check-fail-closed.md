Commit: f86c1569

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed (branch fix/guard-taint-check-fail-closed)
**Scope:** `git diff main...HEAD` (merge-base cc4e280f, HEAD f86c1569), excluding `docs/reviews/`, plus the commit messages of 2f46b863, 7a0d3425 and f86c1569. Final confirming pass of the review-fix loop.
**Checked:** 2026-12-15
**Total claims checked:** 10 merged clusters below that carry a non-Verified verdict in at least one replicate; every other claim (r1 24, r2 22, r3 28 Verified) clustered to Verified in all replicates that surfaced it
**Summary:** merged: 1 incorrect (doc), 8 mostly accurate, 1 unverifiable; all execution-backed code claims verified
**Commit:** f86c1569
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed-r1.md`, `-r2.md` and `-r3.md` (all `Commit: f86c1569`). Evidence and full Scope lines are in the replicates; this report collates verdicts and annotations only.

## Claim 1: Research doc `:168` — "The Bash write was refused by Claude Code itself in every run (… base and fixed alike)"
**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:168`
**Verdict:** Incorrect
**Confidence:** high
**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt:31,42` show HOOKDENY for the Bash hooks write in the fixed runs; Claude Code's own refusal appears only in the base runs (`:6,17`).
**Verification mode:** static
**Scope:** covers the stored rows; does not establish whether native deny would still refuse once the guard stops denying first.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** none

## Claim 2: Hook header `:42-48` — the link-resolution mechanism is listed under "Measured on 2.1.347"
**Location:** `hooks/guard-trusted-writes.py:42-48`
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** the Edit-deny research doc (`:156`) says the mechanism ("resolves links … in the path a rule names") is inferred from outcomes, not read from the binary; "the only gate" was observed for Write only, Edit on that path was not probed.
**Verification mode:** static
**Scope:** the refused / not-refused outcomes are verified; the mechanism and the Edit case are not.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2: "does not cover Edit on the checkout path or the three linked layouts that were never probed"

## Claim 3: Guide `:114-117` — the linked `CLAUDE.md` is "covered twice", mechanism stated as fact
**Location:** `guides/bare-host-hook-wiring.md:114-117`
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** row 17's native refusal was measured; the mechanism is inferred (`:156` of the Edit-deny doc) and the guard's second deny is listed there as "(would deny)" (`:154`).
**Verification mode:** static
**Scope:** the native refusal outcome only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 4: `taint_state` docstring — "Only a marker that is not there … is untainted"
**Location:** `hooks/guard-trusted-writes.py:239-242`
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** the empty-session-id branch (`:247-248`, `if not sid: return False, None`) also returns untainted (the deferred rubric row C3).
**Verification mode:** static
**Scope:** docstring vs the function body.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

## Claim 5: SOFT ask remedy — "make the web-taint directory … readable to you"
**Location:** `hooks/guard-trusted-writes.py:265-266`
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** the probe printed this remedy next to "File name too long" (a 300-character session id), where no change to the directory helps; same for a taint-dir path that is a regular file.
**Verification mode:** executed
**Scope:** the three unreadable-taint triggers in the suite.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** r2: escalated as user-facing wording, a one-line fix

## Claim 6: Research doc `:62` — the guard is "now about 700" lines
**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:62`
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** 722 lines at f86c1569 (695 at 2f46b863).
**Verification mode:** executed
**Scope:** line count only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** none

## Claim 7: Research doc `:190` (R2) and f86c1569's message — "both suite triggers check their wording. Fails on 7a0d3425" / "The two changed assertions fail on 7a0d3425"
**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:190`; commit f86c1569
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** on 7a0d3425's guard only the deep-nesting wording check and the new ASCII-codec case fail; the setup-error case's new assertion passes, since 7a0d3425's text already held "until the cause is fixed".
**Verification mode:** executed
**Scope:** f86c1569's tests run against 7a0d3425's guard.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: "the ASCII-codec case is a new case rather than a changed assertion"

## Claim 8: Commit 2f46b863's message — "naming the error and line"; "only per-file hook links are guard-only"
**Location:** commit 2f46b863
**Verdict:** Mostly accurate
**Confidence:** high
**Evidence:** at that commit the line named was a stdlib frame's (fixed in 7a0d3425); the layouts claim holds for probed layouts only (corrected in 7a0d3425's message, which does not flag the first sentence).
**Verification mode:** executed
**Scope:** commit message vs code at that commit.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 9: f86c1569's `Live-verified:` trailer and research doc `:199` — `live-pass2.txt` shows stdin read as bytes works live
**Location:** `runs/guard-taint-check-2026-12-15/results/live-pass2.txt`; commit f86c1569
**Verdict:** Unverifiable
**Confidence:** medium
**Evidence:** `live-pass2.txt` is byte-identical to `live-pass1.txt` (blob e2a8b9e1) and records no guard revision; the rows match the claim but cannot show which tree ran.
**Verification mode:** static
**Scope:** the stored artifact; a live re-run is outside the review sandbox.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified
**Replicate annotations:** r1+r3: "fits a deterministic fake API, but the files cannot show pass 2 was a separate run"; r1: escalated (enforcement file's trailer)

## Claim 10: Excepthook coverage of import-time errors
**Location:** `hooks/guard-trusted-writes.py:122-173`
**Verdict:** Verified
**Confidence:** high
**Evidence:** installed at `:173`, before the first module-level setup that can raise (`:272`, `:286`); only stdlib imports precede it.
**Verification mode:** executed
**Scope:** does not cover errors in the imports before `:173`, or a stdin that is a directory (the interpreter aborts in `init_sys_streams` with exit 1; Claude Code pipes stdin, so not reachable).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: stdin-as-directory and pre-`:173` import residue; r2: "every error inside main() comes from the call's input" backed by a full read, not exhaustively

## Escalations
- `runs/guard-taint-check-2026-12-15/results/live-pass2.txt` — provenance of the f86c1569 live check (r1, r3) — addressee: orchestrator.
- `hooks/guard-trusted-writes.py:265-266` — SOFT ask remedy wording (r2) — addressee: orchestrator.

## Verdict stability
- Clusters listed: 10. All reporting replicates agreed on 9 (6 of them single- or two-replicate detections); disagreed on 1: Claim 9 (r1=Unverifiable · r2=Unverifiable · r3=Verified).
- Verified claims outside these clusters: agreed in every replicate that surfaced them.
- Agreement rate on listed clusters: 9/10.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes (merged from three replicates by the orchestrator, collation only)
- Out of scope: live `claude` runs (forbidden in the review sandbox)
- Escalate: Claim 9 provenance; Claim 5 wording
