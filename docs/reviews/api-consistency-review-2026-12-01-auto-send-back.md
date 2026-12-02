# API Consistency Review — fix/auto-send-back-skips-cap-gate (loop pass 1)

**Scope:** `git diff main...HEAD` at 91cea010 (3 files: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`)
**Date:** 2026-12-01
**Based on:** Stage-1 code fact-check (`docs/reviews/code-fact-check-report.md`, k=1) and its escalation on Claims 10a/3a
**Public surface:** the review-fix loop's hard-cap contract as read by pr-prep, the code-review skill (rubric `Commit:` / `Loop closed at` lines), and the dev cycle's step 7 Auto send-back.

## Baseline Conventions

Read in full: `workflows/review-fix-loop.md` § Hard cap (3 iterations), including Per-iteration header, Exit conditions, Size re-check and Iteration 4: cap-exceeded decision gate; `skills/code-review/SKILL.md` Step 1 loop-pass default range; `skills/code-review/references/rubric.md` Deliverable 2; `skills/dev-cycle/SKILL.md` step 7 Auto send-back; `workflows/pr-prep.md` steps 1a and 3c–3d; the whole of `test/skills/review-fix-discipline.bats`.

- **Terms.** An *iteration* is a numbered review→fix→re-review cycle, opened by an `Iteration N of 3` header. Its absence "is itself an error". A *pass* is one review run. "The gate" in this file means the cap-exceeded decision gate (`proceed to the gate below`, `hit the iteration-4 gate`, `does not itself force a gate`). The *cap decision* is `escalate | split | abandon`, written so "an audit can grep for it".
- **Records.** Loop records the file asks for have a fixed, greppable shape: `Size: <count> code lines against <BASE>` in the commit body, and the cap decision's option name. The counter is "reconciled against the branch's review artifacts (closed rubrics included)".
- **Commands.** Runnable commands in the workflows use shell variables (`"$BASE"`, pr-prep step 1a) or angle-bracket placeholders (`<sha>..HEAD`, pr-prep 3d; `<last-review-commit>..HEAD`, drift check). Code means outside `docs/` (`':(top)' ':(top,exclude)docs/'`, step 1a).
- **Rubric markers.** `Loop closed at <reviewed HEAD sha>` is added by a clean final confirming pass under `Commit:`. A later loop pass that finds it starts a new loop and removes it (SKILL.md Step 1; rubric.md). The loop's rubric is "the file with the latest date in its name among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`".
- **Exits.** The exit conditions end with "Proceed to Phase 2 of pr-prep".
- **Bats style.** Each case reads a file with `flat` (or `section`), makes phrase-level `grep -qF` checks, and calls `|| fail "<file> does not …"`. Test names are lowercase sentences.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "A send-back with an unchanged code diff needs no cap decision." | rule heading (bold lead) | "The counter carries across dispatches on one branch.", "A superseding loop closes the old one." | `workflows/review-fix-loop.md` § Hard cap | Consistent: matches the bold-lead declarative style |
| "send-back" | term | "Auto send-back" (dev cycle), "re-dispatched loop" | `skills/dev-cycle/SKILL.md` step 7; `workflows/review-fix-loop.md:30` | Inconsistent: the term is defined only in the dev-cycle skill and is not linked (F3) |
| "the gate" (= build-loop merge gate) | term | "the gate below", "iteration-4 gate" (= cap decision gate) | `workflows/review-fix-loop.md` lines 53, 99, 191 | Inconsistent: the same word means the other gate in this file (F2) |
| "not a counted iteration" | term / status | "Iteration N of 3", "iterations 1–3" | `workflows/review-fix-loop.md` § Per-iteration header | New category: a pass outside the count, with no header or record line (F4) |
| `REVIEWED` | command placeholder | `"$BASE"`, `<sha>`, `<last-review-commit>` | `workflows/pr-prep.md` step 1a, 3d; `workflows/review-fix-loop.md` § Fix-commit drift check | Inconsistent: a bare word inside a runnable command (F5) |
| `refs/heads/main` | command ref | `main` / `"$BASE"` | `workflows/pr-prep.md` step 1a, `workflows/review-fix-loop.md` § Size re-check | Consistent with the literal `main` in Size re-check; see F6 |
| "finishes" | exit verb | "Proceed to Phase 2 of pr-prep", "Exit the loop" | `workflows/review-fix-loop.md` § Exit conditions | Inconsistent: not one of the file's exit terms (F7) |
| bats case "an auto send-back with an unchanged code diff skips the cap decision" | test name | "the cap's counter carries across dispatches and past-cap loops decide first" | `test/skills/review-fix-discipline.bats` | Consistent |

## Findings

#### F1. The conflict send-back, one of the two dev-cycle send-back kinds, can never pass when its conflict is in reviewed code

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:32` (bold-lead paragraph "A send-back with an unchanged code diff…")
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** the dev cycle (step 7 Auto send-back) and the loop agent it dispatches

Evidence: "A pass after merging the default branch in, or after fixing a failure-pattern gap the gate named, is not a counted iteration when … `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- …` exits 0". The dev cycle's consumer side reads: "A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`) … goes straight back to its loop" (`skills/dev-cycle/SKILL.md`, Auto send-back).

The paragraph's first clause names the pass that follows a merge of the default branch, which is the remedy for the dev cycle's conflict refusal. But when that conflict lies in lines REVIEWED changed, `merge-tree(main, REVIEWED)` conflicts again. The quoted `$(...)` is then not a revision and `git diff` exits 128. I reproduced this with git 2.39.5 in a scratch repo: a conflict in a reviewed file, resolved on the branch, gives `conflict-case-exit=128`. It fails closed, which satisfies H2. But the contract the heading promises ("a send-back … needs no cap decision") does not hold for one of its two named consumers. A past-cap conflict send-back still files the owner question the brief set out to remove. This confirms the fact-check's Claim 10a/3a escalation as a contract finding. The research doc's "Both remedies change no reviewed code" is the premise that fails.

**Recommendation:** Either narrow the heading and first clause to what the command delivers (a gap fix, or a clean merge of main, and say outright that a conflict in reviewed code goes to the cap decision), or pick a check that compares the resolved tree. That second option is a design change and needs its own fail-closed argument. Either way, the research doc's "For the dev cycle" sentence should state the narrowed scope before the dev-cycle skill copies it.

#### F2. "the gate" here means the merge gate, while the rest of the file uses it for the cap decision gate

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:32`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** the loop agent reading § Hard cap

Precedent: "gate" = the cap-exceeded decision gate, used in `workflows/review-fix-loop.md` lines 53 ("proceed to the gate below"), 99 ("hit the iteration-4 gate"), 191 ("force a gate"), heading `### Iteration 4: cap-exceeded decision gate`

Evidence: "or after fixing a failure-pattern gap the gate named". In a paragraph whose subject is the cap decision gate, "the gate" reads as that gate on a first pass. The intended referent is the dev cycle's merge gate (`scripts/build-loop.sh`, whose `refuse` line names the gaps). That gate is introduced nowhere in this file. A loop agent has to infer which gate is meant before it can tell whether its pass qualifies.

**Recommendation:** Name it: "a failure-pattern gap the dev cycle's merge gate named (`scripts/build-loop.sh` `refuse` line)", or link step 7.

#### F3. "send-back" is a dev-cycle term used unlinked in the workflow

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:32`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** a loop run from pr-prep outside the dev cycle

Precedent: "Auto send-back" defined in `skills/dev-cycle/SKILL.md` step 7 (grep `Auto send-back`). No file under `workflows/*.md` uses "send-back" anywhere else.

Evidence: "**A send-back with an unchanged code diff needs no cap decision.**" The body then defines the qualifying passes by their remedy, so the rule can be applied without the term. But the heading is what the bats pin and future cross-references will quote. Elsewhere this file names the dev-cycle machinery it qualifies ("A re-dispatched loop") or links its owner ("in a build loop, in its marker body").

**Recommendation:** Link the heading's term to the dev-cycle step 7 paragraph, or say "A pass sent back by the dev cycle (step 7 Auto send-back)…".

#### F4. A pass that is not counted leaves no header and no greppable record, though the counter is reconciled from artifacts

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:32` against § Per-iteration header and `:30`
**Move:** 3 (consumer contract) and 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** a later re-dispatched loop reconciling the counter, and an auditor

Precedent: fixed record lines `Size: <count> code lines against <BASE>` (`workflows/review-fix-loop.md` § Size re-check). The cap decision "must name the option … so an audit can grep for it" (§ Iteration 4).

Evidence: "the loop runs its tests, puts that command and its exit in the commit body, and finishes". The header rule reads: "On entry to each iteration, emit a single header line … Skipping the header is itself an error — if you cannot produce the header (e.g., because you are uncertain which iteration you are in), stop and reconcile". The counter rule reads: "reconciled against the branch's review artifacts (closed rubrics included)".

The exempt pass writes no rubric. Its only record is free-form commit-body text, and nothing in the counter rule says to read commit bodies when reconciling. A past-cap loop that runs the exemption has no header to emit ("Iteration 4 of 3" would be wrong), so on its own rule it is "uncertain which iteration" it is in. A later re-dispatch, or an audit of "did this loop go past the cap?", can tell a legitimate exempt pass from an unrecorded fourth iteration only by reading prose. Every other loop event in this section has a fixed line for that job.

**Recommendation:** Give the pass one fixed line and use it both as the transcript header and in the commit body, e.g. `Send-back pass (not counted): exit 0 against REVIEWED <sha>`. Add "and send-back lines in commit bodies" to what the counter is reconciled against. Pin the line's prefix in the bats case.

#### F5. `REVIEWED` is a bare word inside a runnable command

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:32`; pinned at `test/skills/review-fix-discipline.bats` (new case, second grep)
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** the loop agent copying the command

Precedent: shell variable `"$BASE"` in the step 1a command (`workflows/pr-prep.md:91`). Placeholders `<sha>..HEAD` (`workflows/pr-prep.md` 3d) and `<last-review-commit>..HEAD` (`workflows/review-fix-loop.md` § Fix-commit drift check).

Evidence: "`git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'`". Pasted as written, this prints `merge-tree: REVIEWED - not something we can merge` and exits 128 (reproduced). That fails closed, so a pass that should be exempt silently goes to the cap decision. The research doc's "fails closed" argument then also covers operator error, which makes a real mismatch harder to tell apart from a paste mistake.

**Recommendation:** Write `"$REVIEWED"` and say how it is set, as § Size re-check does for `BASE` ("`BASE` is set as in step 1a"). Or use `<reviewed-sha>`. Update the pin to match.

#### F6. `refs/heads/main` is hardcoded in a rule worded for "the default branch"

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:32`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** loops in other repos that load this workflow from `~/.claude/workflows/`

Precedent: literal `main` in § Size re-check ("or `main` once that branch has merged") and in pr-prep step 1a. The hardcode follows an existing convention.

Evidence: "merged with the default branch, which is when `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)"…". In a repo whose default branch is not `main`, the command exits 128, which fails closed. The local `main` ref is the right one for the local-merge dev cycle, but the prose and the command name the branch differently.

**Recommendation:** None required. If F5 introduces variables, a `DEFAULT` set alongside `REVIEWED` would align the prose and the command.

#### F7. "finishes" is not one of the file's exit terms, so whether pr-prep Phase 2 still runs is left unstated

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:32` against § Exit conditions
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** pr-prep and the dev cycle's merge step

Precedent: "Exit the loop … Proceed to Phase 2 of pr-prep" (`workflows/review-fix-loop.md` § Exit conditions, items 1–2).

Evidence: "the loop runs its tests, puts that command and its exit in the commit body, and finishes." Phase 2 holds the 6c size re-check, the merge message and the "Tracking convergence" note. "Finishes" can be read as ending the loop (go to Phase 2) or ending the dispatch. The second reading skips the before-merge size re-check that § Size re-check makes mandatory "once more at pr-prep 6c".

**Recommendation:** Use the existing exit wording: "…and exits the loop as at a clean convergence (pr-prep Phase 2)".

#### F8. Two smaller wording drifts from the code-review contract and the counter rule

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:30,32`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** the loop agent

Evidence: (a) "`REVIEWED`, the newest rubric's `Loop closed at` sha". SKILL.md Step 1 defines the loop's rubric precisely ("the file with the latest date in its name among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`"). "Newest" is looser and could be read as mtime or as an ad-hoc `-final` file. The semantics otherwise match: `Loop closed at <reviewed HEAD sha>` is the last tip a clean final pass reviewed. If a later loop pass removed the line, the rule's "no `Loop closed at` line" fallback fails closed. (b) The counter rule still says a past-cap loop "writes the cap decision before any further pass". The new paragraph creates an exception for one pass, and line 30 does not point to it. The paragraphs are adjacent, so this is a reading-order issue rather than an S3 breach.

**Recommendation:** (a) "the `Loop closed at` sha of the loop's rubric (code-review Step 1)". (b) Optionally add "(except a send-back pass, below)" after "before any further pass".

## What Looks Good

- The pathspec copies pr-prep step 1a's `':(top)' ':(top,exclude)docs/'`, so "code" means exactly what the size gate counts.
- `REVIEWED` is taken from the existing `Loop closed at` marker rather than a new record, which reuses the code-review contract unchanged.
- The rule sits directly after the counter rule it qualifies, with a bold lead in the section's own style.
- Every failure path (conflict, bad rev, missing marker) routes to the existing cap decision. No new decision kind or owner route is added.
- The bats case follows the file's conventions: `flat "$LOOP"`, phrase-level `grep -qF`, `|| fail "review-fix-loop.md does not …"`, and a lowercase sentence name next to the counter case it extends. It pins whole-file text, as its neighbour does. Note that it also pins the `REVIEWED` and `refs/heads/main` spellings, so F5/F6 fixes need a pin update. The file's header comment still cites only the earlier brief.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Conflict send-back in reviewed code can never pass (contract promises it) | Inconsistent | `workflows/review-fix-loop.md:32` | High |
| F2 | "the gate" collides with the cap decision gate | Inconsistent | `workflows/review-fix-loop.md:32` | High |
| F4 | Non-counted pass has no header or greppable record; counter reconciliation can't see it | Inconsistent | `workflows/review-fix-loop.md:30,32` | Medium |
| F5 | `REVIEWED` bare word in a runnable command | Minor | `workflows/review-fix-loop.md:32`, bats pin | High |
| F3 | "send-back" unlinked dev-cycle term | Minor | `workflows/review-fix-loop.md:32` | Medium |
| F7 | "finishes" vs the file's exit wording (Phase 2 / 6c) | Minor | `workflows/review-fix-loop.md:32` | Medium |
| F6 | `refs/heads/main` hardcoded vs "default branch" | Informational | `workflows/review-fix-loop.md:32` | Medium |
| F8 | "newest rubric" looser than Step 1; counter rule doesn't point at the exception | Informational | `workflows/review-fix-loop.md:30,32` | Medium |

## Overall Assessment

The paragraph reuses the existing contract well: the step 1a pathspec, the `Loop closed at` marker, and the cap decision as the fail-closed fallback. It adds no new decision kind. The main consistency problem is a contract gap. The heading promises the exemption to both dev-cycle send-back kinds, but the command can never pass for a conflict in reviewed code (F1, confirming the fact-check escalation). The other problems are vocabulary and record-keeping. "The gate" means another gate (F2). The new status "not a counted iteration" has no header and no fixed record line, though the rest of the section depends on greppable lines and artifact reconciliation (F4). All of these can be fixed in place with a sentence or a line each. F1 needs either a narrowed claim or a design choice, and that choice is for the orchestrator. Consumer impact today is safe: every mismatch fails closed into the existing cap decision.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/api-consistency-review-2026-12-01-auto-send-back.md in the worktree, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. Saved at that path, with the skill's sections. Each finding carries Severity, Location, verbatim Evidence, Confidence and Legibility-target. The brief's checks are covered: terms (F2, F3, F4, F7), recording and audit of a pass that is not counted (F4), the per-iteration header rule (F4), Loop closed at semantics (F8a, What Looks Good), and the bats pin's style (What Looks Good, F5).
- **Out of scope:** findings that assume a hostile branch or loop author (S1). Exploitability belongs to the security critic and file structure to the architecture critic. The research doc's accuracy is left to the fact-check, except where it bears on the contract (F1).
- **Escalate:** F1 resolves the fact-check's Claims 10a/3a escalation. It is a design-level contract finding. The orchestrator should choose between narrowing the claim and changing the check.
- **Questions/Decisions:** none for the owner. Probes ran under `timeout` in a mktemp dir under the scratch directory `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/api1/` and left no process running.
