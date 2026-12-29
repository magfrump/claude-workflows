---
value-justification: "Replaces manual pre-review cleanup with structured self-review, catching issues before async reviewers spend time on them."
---

# PR Preparation Workflow

*The self-review and cleanup steps follow the [orchestrated review pattern](../patterns/orchestrated-review.md), with commits/files as the units of review.*

## When to use
Before a branch lands — merged locally in a solo project, or through a pull request when someone else reviews it (especially a reviewer in a different timezone or unfamiliar with the libraries used). The review runs before landing, never after; a review of code already on `main` is a different case with its own rule ([rubric.md § Review of code already on main](../skills/code-review/references/rubric.md#review-of-code-already-on-main)).

## Process

The process has two phases: **content** (is the code right?) and **packaging** (is the change presentable?). Complete Phase 1 before starting Phase 2 — packaging work gets thrown away if content issues force a split or architectural rethink.

See [decision 007](../docs/decisions/007-two-phase-pr-prep.md) for why this ordering was chosen.

### Delivery path: local merge or GitHub PR

Pick the path before Step 0. The question is **does anyone other than you review or merge this branch, or does the project rely on CI that only runs on push?**

- **No → local merge (the default for solo, non-collaborative projects).** Nothing is pushed and no PR is opened. The review still runs in full. Only the delivery changes:
  - **Skip Step 2** (draft PR). Run CI-equivalent checks locally in Step 5a.
  - **Read "PR description" as "merge commit message"** everywhere in this doc. Step 6's template becomes the body of the `--no-ff` merge commit, and "Areas of uncertainty", convergence summaries and similar notes go there. Anything that would have been a PR comment (Step 5b) goes into the review artifact instead.
  - **Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging, so they land with the change.
  - **Merge locally**: `git checkout main && git merge --no-ff <branch> -F <message-file>`. Merging into `main` follows the Operating Modes in the global instructions: in /active mode, ask first. This covers integration branches too (a branch carrying other reviewed branches, such as an `answers-*` batch): `main` is never fast-forwarded, and the merge message lists the known issues of every unit the branch carries. [Step 7](#step-7-post-merge-follow-up-optional) opens with the check that the landing was such a merge.
  - Step 4 rebases onto local `main` rather than `origin/main`. In Step 7, "CI on main" means re-running the checks on `main` after the merge.
- **Yes → GitHub PR (the collaborative path).** Follow every step as written: push, open a draft PR, and publish the description on the PR. Pushes and PRs follow the Operating Modes in the global instructions: in /active mode, ask first; in /away mode, only a draft PR, and ordinary pushes to it while it stays one, go without asking.

Everything else, including the review-fix loop, is identical on both paths.

### Step 0: Environment scan (automated)

Before starting either phase, run these commands to establish the state of the branch. These are mechanical — no judgment needed.

```bash
# Check for uncommitted work — stop and commit or stash before proceeding
git status

# Show what this branch changes vs main (file-level summary)
git diff --stat main...HEAD

# Show total lines changed, all files (step 1a's size gate runs its own count)
git diff --stat main...HEAD | tail -1
```

**If `git status` shows uncommitted changes**, commit or stash them before proceeding. PR prep operates on committed code — uncommitted changes will be invisible to reviewers and CI.

**If the diff stat shows 0 files changed**, verify you're on the correct branch and that main is up to date (`git fetch origin main`).

**Advisory: failure-pattern coverage.** If this branch has `fix(...)` commits, check whether each one produced a corresponding entry in `docs/failure-patterns.md`. The check is mechanical but its output is advisory — not every `fix:` commit should yield a library entry (typos, dep bumps, one-line obvious fixes don't). The point is to surface the question, not to coerce an answer.

```bash
# Count fix(...) commits on this branch
FIX_COMMITS=$(git log --oneline main..HEAD --grep='^fix' | wc -l)

# Count new FP-NNN entries added to the library
PATTERN_ADDITIONS=$(git diff main...HEAD -- docs/failure-patterns.md \
  | grep -cE '^\+- \*\*FP-[0-9]+\*\*' || true)

if [[ "$FIX_COMMITS" -gt 0 && "$PATTERN_ADDITIONS" -eq 0 ]]; then
  echo "Advisory: $FIX_COMMITS fix(...) commit(s) on branch, 0 new failure-pattern entries."
  echo "  If any fix had a non-trivial {symptom, cause, fix} signature, append a new"
  echo "  FP-NNN entry to docs/failure-patterns.md describing the root cause"
  echo "  and the symptom that led you to it. Use the existing entries as the format"
  echo "  reference. Do not skip this step — the library's value compounds only if"
  echo "  it's appended to."
  echo "  Legitimate skip cases: typo, dep bump, one-line obvious fix, environmental/upstream."
fi
```

**Interpret the result:** A warning here is a prompt, not a block — except on a build-loop branch, where `scripts/build-loop.sh --check` refuses fix(...) commits with neither a new FP-NNN entry (a number no other entry has) nor a `Failure-pattern skip: <reason>` line in the research doc. For each `fix(...)` commit, ask: did the diagnosis surface a reusable cause-and-fix shape a future grep would want to find? If yes for any of them, append a new FP-NNN entry to `docs/failure-patterns.md` describing the root cause and the symptom that led you to it. Use the existing entries as the format reference. Do not skip this step — the library's value compounds only if it's appended to. If no for all of them, proceed — the legitimate-skip vocabulary in the warning covers the case (on a build-loop branch, write that reason as the `Failure-pattern skip:` line; the gate counts fix(...) subjects in any case, which this snippet does not). Do not invent FP entries to silence the warning; a misleading entry pollutes the library and degrades the prior signal for the next diagnosis.

**Completion criteria:**
- [ ] No uncommitted changes (clean working tree)
- [ ] Branch diff summary reviewed — total files and lines changed are known
- [ ] Failure-pattern advisory has been run; if it warned, each `fix(...)` commit was reviewed against the skip vocabulary and either an FP entry was appended or the skip rationale is recorded (commit message, PR description, or diagnosis log)
- [ ] If issues found, resolved before proceeding to Phase 1

### Phase 1: Content

#### 1. Gate checks

Run these concurrently — both are fast, and either failing changes the plan:

**a. Size gate (hard cap: ~400 code lines per review unit).** Before the review-fix loop starts, count the unit's changed code lines, leaving out `docs/` (review artifacts, working docs, decision records, thoughts). Generated report output and review-run data do not count either (Q-376 line B1): a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships, which here is `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, with the run scripts, probes and corpus fixtures of those runs, which review still reads but the count leaves out). The command's pathspec leaves out all three:

```bash
BASE=main   # a stacked unit whose lower unit has not merged yet: that unit's branch, the one directly below
# ':(top)' anchors every pathspec at the repository root, so the count is the same from any directory.
git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'
```

The count checks nothing about `BASE`: set it to the branch directly below this unit (or `main`). A wrong `BASE`, such as one above this unit in the stack, can print a small or zero count and pass the gate, so check it before trusting a low number (Q-085 review R1; the user chose the plain command over a guarded one).

Added and removed lines both count, deletions included (a pure dead-code deletion counts in full; user decision 2026-09-28, since deletions still need review); binary files count 0. The gate fires above 400: the "~" marks a round number, not a tolerance band. Over it, the unit **must split** into stacked units that merge in order: each lower unit runs its own review-fix loop and merges once green, so the units above it review against a settled base. The cap applies to every unit, not only to enforcement files (decision log 62, Q-085 [3]). Only the user can waive it. This gate checks the unit once, at entry; the review-fix loop re-runs the same count after each iteration and before merge, and tolerates growth to ~800 lines, or the limit a waiver sets ([size re-check](review-fix-loop.md#size-re-check-after-any-iteration-and-before-merge), Q-104 [2]). In /away mode, split without asking and record the split as an interim in `docs/working/questions.md` and in the commit body's `Notes:` line, as the [early split trigger](review-fix-loop.md#early-split-trigger-after-any-iteration) does; a split is cheap to undo, a blocked loop is not. If you believe the unit can't be split, ask for the waiver there instead of starting the loop on the oversized unit. Look for split points such as:
- A preparatory refactor that can land independently
- Infrastructure/model changes separate from UI changes
- A minimal first PR that adds the feature behind a flag, with polish in a follow-up

If the user waives the cap, note the waiver in the PR description (step 6), citing by ID the answered `Q-NNN` entry where the user granted it (in `docs/working/questions.md`, or `questions-archive.md` once archived), with the user's answer quoted verbatim; a waiver with no such entry is not a waiver. The **Reviewer's path — start here** section (step 6) is always required and already names the read-order entry point; for an oversized PR, expand that section from the default 1–3 files to walk the reviewer through the larger diff in dependency order, so a 1000-line change still has a named place to start rather than forcing the reviewer to reverse-engineer it.

**b. Dependent PR check.** If this branch builds on other unmerged PRs, verify they've been merged or that this PR's base is set correctly. If dependencies haven't landed, decide whether to wait, rebase onto a dev integration branch, or open as a stacked PR with a clear note (a stacked unit runs step 1a's count with `BASE` set to the branch below it). Skip this check for standalone branches.

When 2+ PRs are open or stacked together and you need to test them as a unit before review, don't improvise an ad-hoc dev merge — the standardized way to pull the whole in-flight set into one testable branch and resolve conflicts reviewably is the [Integration branch refresh](branch-strategy.md#integration-branch-refresh) in `branch-strategy.md`. It enumerates every open PR except earlier refreshes' own (not your local branch list), rebuilds a fresh `dev-refresh-<date>` off main, merges each PR head with conflict rationale recorded, and promotes only through the approval gate.

**c. Pre-mortem fallback check.** This step is a **fallback** for the plan-time pre-mortem wiring in `research-plan-implement.md` step 3 (the high-stakes escalation under "Failure modes considered") and `spike.md`. The primary path is plan-time — context is fullest then, and that's when `/pre-mortem` should run. This step exists only to catch the cases where the primary path did not run: RPI was skipped, the spike workflow was not used, or scope grew past the high-stakes threshold during implementation. The default action here is **skip**; the trigger fires only when both conditions below hold.

Run the check before opening the draft PR (step 2):

```bash
# (a) Does a branch-scoped pre-mortem artifact already exist?
PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)

# (b) Is the diff high-risk? Sum insertions + deletions; flag auth/crypto/migration paths.
LOC_TOTAL=$(git diff --numstat main...HEAD | awk '{ i+=$1; d+=$2 } END { print i+d+0 }')
HIGH_RISK_PATHS=$(git diff --name-only main...HEAD | grep -iE '(^|/)(auth|crypto|migration|migrate)' || true)

if [[ -z "$PREMORTEM_EXISTS" ]] && { [[ "${LOC_TOTAL:-0}" -gt 500 ]] || [[ -n "$HIGH_RISK_PATHS" ]]; }; then
  echo "Fallback pre-mortem trigger fires:"
  echo "  - No docs/working/pre-mortem-*.md artifact found for this branch"
  echo "  - Diff is high-risk (LOC=$LOC_TOTAL; high-risk paths: ${HIGH_RISK_PATHS:-none})"
  echo "Run /pre-mortem on the diff and save the output to"
  echo "  docs/working/pre-mortem-<branch-slug>.md"
fi
```

**If the trigger fires**, run `/pre-mortem` against the diff and save the artifact to `docs/working/pre-mortem-<branch-slug>.md`. Cite the artifact in the PR description's "Areas of uncertainty" section so reviewers see the failure narratives the author considered. **If it does not fire**, record the reason briefly (artifact already exists at `<path>`, or diff is low-risk) — either in a commit message or as a one-line note in the PR description — so the audit trail shows the check was evaluated, not skipped.

**This is a backstop, not the primary path.** If the trigger fires, treat that as a signal that the plan-time wiring failed for this branch and consider whether the workflow that produced this branch (RPI, spike, ad-hoc) needs to be adjusted — not just this single PR patched.

**Completion criteria:**
- [ ] The unit is at most 400 changed code lines (counted with step 1a's command against its base, which leaves out the paths step 1a names), OR it was split into stacked units, OR the user waived the cap and the PR description records the waiver with its `Q-NNN` entry and an expanded "Reviewer's path — start here" section (step 6) that walks the larger diff in read-order
- [ ] No unmerged dependency PRs block this branch, OR base is set correctly for stacking
- [ ] Fallback pre-mortem trigger was evaluated; if it fired, `docs/working/pre-mortem-<branch-slug>.md` exists and is cited in the PR description; if it did not fire, the reason is recorded

#### 2. Open draft PR

*GitHub-PR path only; skipped on the local-merge path (see Delivery path above).*

Push the branch and open a draft PR. This serves two purposes:
- CI starts running in parallel with your review-fix work (saves waiting at step 5a)
- Reviewers in other timezones get async visibility into in-progress work

Skip if the project doesn't use CI or if you're the sole contributor and prefer to push later.

**Done when...**
- [ ] Branch is pushed to remote
- [ ] Draft PR is open on the correct base branch
- [ ] CI is running (or this step was explicitly skipped with a documented reason)

#### 3. Review-fix loop

Run review skills and iterate until the loop ends (step e). This is required, not optional.

**Before running the review-fix loop, verify the change end-to-end: run the affected flow and observe the behavior (the `/verify` skill covers this), not just tests or typecheck.** Analytical critique from the loop's critic ensemble is not a substitute for executed evidence. Verification must run first; if it fails (tests don't pass, claims can't be backed by output), do not proceed to the critic ensemble — fix the underlying issue first.

**a. Generate reviews.** Run skills in parallel; perform manual checks while waiting for results:
- **Code review** (`/code-review --loop-pass`) — multi-critic structural review of the range [the skill's Step 1](../skills/code-review/SKILL.md#step-1-determine-scope) gives a loop pass (the rule and its cases are that step's, and are not restated here). Every review pass of this loop is a run of the code-review skill, this first one included and for a small unit too, never one hand-briefed reviewer in its place. The first pass carries `--loop-pass` like every pass but the confirming one (step 3d), so it makes one fact-check run and the confirming pass three: "`--loop-pass` passes stay k=1. The final pass is the one run without `--loop-pass`; the flag alone sets k" ([decision log](../docs/decisions/log.md), row 63). A [text-only branch](review-fix-loop.md#text-only-branches) is the exception: fewer passes, each with `--no-gate` instead of `--loop-pass`, one fact-check run each. Each pass adds its count to the rubric's `Fact-check runs:` line ([rubric format](../skills/code-review/references/rubric.md#deliverable-2-code-review-rubric)).
- **Self-eval** (`/self-eval <target>`) — rubric assessment of any new or modified skills/workflows
- **Documentation check** (manual) — if the PR changes public APIs, config options, or user-facing behavior, verify corresponding docs are updated (README, inline docs, decision records). Skip for internal refactors with no external surface.
- **Dependency audit** (manual) — if the PR introduces or upgrades dependencies, check license compatibility, package size, and maintenance status. Flag unmaintained or unfamiliar packages. Skip if no dependency changes.
- **Plan-drift check** (manual) — if a plan doc exists in `docs/working/` for this task, compare the diff against it and note: (1) planned items not yet implemented, (2) unplanned changes that appeared in the diff, and (3) plan assumptions that turned out wrong. Record any deviations found in the PR description's "Areas of uncertainty" section or as a comment on the PR. Skip if no plan doc exists for this work.

  **Carried-from line (RPI→pr-prep handoff).** A plan doc existing in `docs/working/` *is* the signal that this PR arrived through an RPI loop — so this same check is the RPI→pr-prep seam. While you have the plan doc open, also restate, in one line, the state the loop forwarded *into* the PR, recorded in the PR description's existing **Workflow provenance** field (step 6):

  ```
  ← carried from RPI: <state forwarded>
  ```

  `<state forwarded>` tersely names the load-bearing approach and the surviving constraints/invariants/decisions the diff must honor (and, if the RPI loop was itself entered from an upstream workflow, the originating decision record or spike/findings doc) — not a generic "see the plan." This is the *continuity* counterpart to the drift notes above: drift records what **diverged** from the plan; the carried-from line records what **crossed the seam intact**, so the reviewer sees the originating decisions without re-deriving them and can confirm the diff still honors them. The literal `← carried from` token is the grep audit handle (consistent with the `Failure-pattern grep:` and header `(cite: ...)` self-auditing conventions). The line is **conditional, never a placeholder**: standalone work has no plan doc and omits the line entirely — do not write `← carried from: none` (same rule as the Problem-framing line in `research-plan-implement.md`).

**b. Triage and fix.** Read each review artifact. First apply the two re-fire checks owned by [review-fix-loop.md](review-fix-loop.md): a finding that re-fires after a fix attempt goes to [Divergence detection](review-fix-loop.md#divergence-detection-stuck-loop-signal); a finding that matches a settled override-log row goes under **Re-flagged settled decisions** and skips triage ([match rules and precedence](review-fix-loop.md#re-flagged-settled-decisions-override-log-filter)). Work through the remaining findings in tier order. The tier definitions are owned by the [code-review rubric](../skills/code-review/references/rubric.md); this table only says what to do with each tier in the fix pass:

| Tier | Meaning | Action | If you do NOT fix it |
|------|---------|--------|----------------------|
| Must Fix | Correctness bugs, false passes, wrong behavior | Fix before proceeding | **Override-log row required** |
| Must Address | Fragility, inconsistency, misleading tests | Fix, or acknowledge with a discoverable TODO or a concrete revisit trigger ([qualifying author note](../skills/code-review/references/rubric.md#qualifying-author-note)) | **Override-log row required** |
| Consider | Style, duplication, future-proofing | Fix if cheap, otherwise note for later | **Override-log row required** |

For each finding: confirm it's real by reading the code, then fix it by the [fix discipline](review-fix-loop.md#fix-discipline). Commit in coherent batches referencing finding IDs (e.g., `fix: Address code review findings A2-A5`). The same commit sets each row it fixes to `Fixed` in the rubric's Status cell; a fix made without that edit is marked by the next pass in step 3d.2, by ID. In another repo using these workflows (2026-11-14 audit), 26 rows were fixed by commits but left open in their rubric, so a red read "Unresolved" on `main` for two months.

#### Capturing overrides — do it here, not later

**Every finding you decline to fix is an override, and the row gets written in this step**,
before the fix commit lands. Append to `docs/reviews/override-log.md` using the format in
[`skills/code-review/references/override-log.md`](../skills/code-review/references/override-log.md#capture-format) — Date, PR
ref, Finding (with `path:line` and the surfacing critic), Original verdict, Override
verdict, Reason.

This covers all three not-fixing outcomes the table above already sanctions: an
acknowledged Must Address (whose row's `Reason` carries the TODO location or the revisit
trigger), "note for later" (Consider), and the scope-drift deferral below. It also covers
a Must Fix you waive, which should be rare enough to feel wrong and needs the owner's answer:
its override row and its rubric Status cell cite the `Q-NNN` entry that waived it, and an
agent's own call never closes a red (in the review-gap audit, U2a2's D1 was closed by an
agent-written `Defer` row). The only rows a
code-review run writes on its own are `Accepted-immutable` ones; the format reference
covers them, and you do not add rows for them.

**Why the capture instruction lives here rather than in the code-review skill.** It used
to live only in `code-review`, scheduled for "inside the same skill run" — but the skill's
job ends when it publishes the rubric, and the decision to *not fix something* is made
later, right here, in the fix pass. The write had no owner at the moment it became
possible. Result: 1 row against ~32 override-shaped verdicts since the log was created,
with the verdicts landing in commit-message `Notes:` fields, PR "Areas of uncertainty"
sections, and rubric `Author note` cells instead — three sinks closer to hand than the
log. Diagnosis: `archive/docs/2026-08-06-handoff-diagnosis-override-log-not-written.md`.

Two practical notes:

- **The commit body is not a substitute.** `CLAUDE.md`'s autonomous-commit format asks for
  a `Notes:` line, and in /away mode that is where waivers naturally go. Write the row
  *and* the note — the row is what the next run reads at Step 3.5; a commit body is not
  indexed by location and cannot suppress a re-fire.
- **A `Won't-Fix` here should match the 🟢 `Status` cell** in the rubric, so the two
  artifacts agree about what happened.

**Completion check for this step:** the count of findings you declined to fix equals the
count of new rows in `docs/reviews/override-log.md` (not counting `[auto: code-review]` rows). If those numbers differ, you have
either fixed something silently or waived something silently.

**c. Run tests.** After fixing findings, re-run the tests the fixes affect. Fixes often surface latent bugs — a tightened assertion may expose a helper bug, a scoping fix may reveal a silent false pass. Fix test breakage as separate commits. Inside the loop, run the affected suites and re-check earlier failures, not the full gate. In claude-workflows that is `scripts/run-tests.sh <files>` and `scripts/run-tests.sh --failed`. The full gate belongs to [step 5a](#5-verify-and-annotate-parallelizable), which owns how to run it and how to triage a red result.

**Size re-check.** After the tests, before the drift check below and the re-review, re-run step 1a's count. Past ~800 lines (or the limit a waiver set), split the unit, and ask the user for a waiver only when it cannot be split ([review-fix-loop.md § Size re-check](review-fix-loop.md#size-re-check-after-any-iteration-and-before-merge) owns the rule).

**Fix-commit drift check (decision 031, L=fix-drift).** After fixes and tests, before the re-review pass, run the lite reviewer over just the fix commits:

```bash
~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift
```

In claude-workflows too, run this installed script, not the checkout's; testing a change to it, a host without it and a run that fails are covered in the section linked below. Besides comment/doc drift, the check fact-checks prose the fix commits add or change, in the same lite call. Fix any finding immediately as part of the fix batch, including an `unverified claim` (check it, then correct the prose if it is wrong); do not triage it through the tier table. What the check reports, why it is this narrow, and how the call is made are in [review-fix-loop.md § Fix-commit drift check](review-fix-loop.md#fix-commit-drift-check-lite).

**d. Re-review.** On the first iteration, run full review skills against the complete diff vs main (a loop that a later session continues takes the range the skill's Step 1 gives). On iterations 2+, scope the re-review to reduce redundant work (on a [text-only branch](review-fix-loop.md#text-only-branches), item 1 and the short-circuit paragraph below the list do not apply: run every review skill on the full branch, with `--no-gate` instead of `--loop-pass`):

1. **Diff only the fixes.** Run `/code-review --loop-pass --range <sha>..HEAD`, where `<sha>` is the `Commit:` stamp at the top of this unit's previous rubric (`docs/reviews/code-review-rubric-*.md`). Unchanged code has already been reviewed. Brief any other review skill (and any hand-written fact-check brief) on the same range, not on "every claim in the diff". `--loop-pass` also sets the fact-check replicate count and the short-circuit; code-review's SKILL.md owns both (decisions 031, 032 #4).
2. **Verify prior Must Fix findings.** Walk the prior review's Must Fix and Must Address items and confirm each is resolved in the new diff. Mark each, by ID, in its rubric Status cell: `Fixed` with the fixing commit, or left open. This is a targeted check, not a full re-read of surrounding code.
3. **Spot-check for regressions.** Scan fix commits for unintended side effects (broken imports, changed signatures, shifted scoping). The narrower diff makes these easier to catch.

If a fix touched code broadly enough that the narrower diff covers most of the PR, fall back to a full re-review — the incremental approach only helps when fixes are localized.

**First-red short-circuit on intermediate passes (decision 032 #4).** Pass `--loop-pass` to
`/code-review` on any pass you expect to be followed by a fix — i.e., every pass except the one
you run to *confirm* the branch is clean, which the loop's last allowed pass always is — and run that final confirmation pass **without** it
and without `--range`, so the full panel runs over the whole diff and the amber inventory is complete. In a run with no user, a pass started without the flag does not become a loop pass when its fact-check finds errors; the skill's Fact-Check Gate says what runs next. The mechanics, the measured savings
and why recall is not at risk are owned by code-review's SKILL.md ("First-red short-circuit").

**Scope drift.** If a re-review finding would expand the PR beyond the scope set in step 1 (size, files touched, stated intent), the default is to file a follow-up issue and decline the change in this PR. Comply only when the finding is a hard blocker for merge (correctness bug or unsafe state). When triggered, log a `follow-up issue filed: <id/title>` line in the review artifact so the deferral is visible to the reviewer.

**Optional contrastive prompt (iteration N≥2):** What new findings appeared in iteration N that weren't in N-1, and are any of them critic noise (regressions vs real)?

**Tracking iteration scope:** Note in the review artifact whether each iteration used full or incremental scope, and how many prior findings were verified as resolved vs. still-open. This supports evaluating whether incremental re-review reduces review output length and duplicate findings over time.

**e. Exit or repeat (hard cap: 3 iterations; [usually 2](review-fix-loop.md#text-only-branches) on a text-only branch).** Exit when one of the [exit conditions](review-fix-loop.md#exit-conditions-iterations-13) holds. Otherwise repeat; each loop should be strictly smaller than the last. The exit conditions, the per-iteration header, the [early split trigger](review-fix-loop.md#early-split-trigger-after-any-iteration) and the [size re-check](review-fix-loop.md#size-re-check-after-any-iteration-and-before-merge) (both checked after every iteration; the size re-check again before merge), the iteration-4 `escalate | split | abandon` gate and the escalation template are owned by [review-fix-loop.md § Hard cap](review-fix-loop.md#hard-cap-3-iterations). Do not begin a fourth iteration without that gate's written decision.

**Tracking:** Record the loop's outcome in the PR description (the merge commit message on the local-merge path):

- **Converged cleanly:** `Review converged in N iterations; M Must Fix resolved, K Must Address acknowledged.`
- **Last pass's findings fixed:** `Review ended on its last allowed pass, iteration N.`
- **Known issues or the cap gate:** the iteration count, with the known issues or the escalation summary, per review-fix-loop.md.
- **Beside any of these, when changes followed the pass that ended the loop:** `No pass read the fixes to M Must Fix, K Must Address and C Consider findings.` (name a split's cut too)

**Completion criteria:**
- [ ] Every declined finding has a matching row in `docs/reviews/override-log.md` (counts equal)
- [ ] Review artifacts exist in `docs/reviews/` for each review skill run
- [ ] Every Must Fix or Must Address finding that ships unfixed is listed in the PR description, with the TODO, revisit trigger or reference its rubric status word calls for
- [ ] The loop ended on one of the [exit conditions](review-fix-loop.md#exit-conditions-iterations-13), or on the cap gate's written decision (`escalate`: only once the owner has answered)
- [ ] The size re-check ran after each iteration (the before-merge run is step 6c's): the unit is at most 800 changed code lines (step 1a's command, `BASE` as in step 1a), OR the user waived it, the unit is within the waiver's limit, and the PR description records the waiver with its `Q-NNN` entry, as step 1a describes
- [ ] Diff's files-touched match the plan's declared scope; if not, drift is flagged to the human for explicit acknowledgment
- [ ] Loop outcome noted in PR description, in the form **Tracking** above gives for how the loop ended
- [ ] If ceiling hit: remaining findings documented in PR description, or escalated to human review
- [ ] If a plan doc exists (work arrived via RPI), the Plan-drift check restated the forwarded state as a `← carried from RPI: <state forwarded>` line in the PR's Workflow provenance field; if the work is standalone (no plan doc), the line is correctly omitted (no `← carried from: none` placeholder)
- [ ] Review artifacts committed to the branch (see [PR Review Doc Inclusion guide](../guides/pr-review-doc-inclusion.md)); on the local-merge path this is what carries them into `main`

### Phase 2: Packaging

#### 4. Clean up commit history

```bash
git rebase -i origin/main
```

Squash WIP commits into logical chunks. Each commit in the final history should represent one coherent change that could be reviewed independently. Good commit sequence for a feature:

1. `feat: add data model for X` (reviewable alone)
2. `feat: add API endpoint for X` (builds on 1, reviewable with context)
3. `feat: add UI for X` (builds on 1-2)
4. `test: add tests for X` (or interleaved with the above)

**Completion criteria:**
- [ ] No WIP, fixup, or squash commits remain in the branch
- [ ] Each commit message follows conventional format (`feat:`, `fix:`, `refactor:`, etc.)
- [ ] Each commit represents one coherent, independently reviewable change

#### 5. Verify and annotate (parallelizable)

These two steps have no dependency on each other and can run concurrently.

**a. Verify CI passes (automated).** Run the project's checks on the rebased, reviewed code — the final form the reviewer will see. Auto-detect and run available test suites:

```bash
# Auto-detect and run available checks (run whichever apply):
[[ -f package.json ]] && npm test
[[ -f Makefile ]] && make test
[[ -f pytest.ini || -f setup.py || -f pyproject.toml ]] && pytest
[[ -f Cargo.toml ]] && cargo test
[[ -d test/ && -f test/*.bats ]] && bats test/

# If the project has a CI config, check what it runs and mirror locally:
# .github/workflows/*.yml, Makefile, package.json scripts, etc.
```

If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely. If the rebase rewrote commits you had already pushed, that is a force-push, which needs the user's approval in either mode; until you have it, rely on the local checks above.

In claude-workflows the gate is `scripts/health-check.sh`, which runs the fast suite and then the slow one, each with `--jobs 8`, or nproc when lower (Q-102 [1]; one full-suite run took 140 s at `--jobs 8` against 451 s serial). `HEALTH_CHECK_JOBS=N` picks another N, and `HEALTH_CHECK_JOBS=1` runs serially; without GNU parallel the runner warns and runs serially. Do not run a standalone fast suite just before it.

**Quiesce before the gate.** Wait until no subagent this task started is still running; other sessions' agents and build loops share the uid and keep running (dev-cycle D14). Then reap leftover probe processes this task's agents started: find them with `pgrep -u "$(id -u)" -a` (`sleep`, `cat` on a FIFO, probe scripts) and stop each by its PID once its command line shows it is yours, never by a name or pattern (`pkill -f` can stop another session's run). Do not edit tracked files (such as `docs/working/questions.md`) while the gate runs. Stray processes are a real hazard here, because install.sh's no-agent guard (Q-058/Q-062) reads the real process table. In the Q-076 run, leftover probes made install-host T33, T83 and T6 fail in full runs while each passed alone.

**Write the gate's full output to a file** and read failures from that file. Never pipe the output through `grep`: Q-076 lost a real failure that way.

**Triage failures by class** — not every red check is a regression caused by this branch. Resist the reflex to "fix anything broken" without first identifying which class the failure belongs to:

| Class | Cause | Action |
|-------|-------|--------|
| Caused by this branch | Failure traces to code changed on this branch (new test failure, lint error in changed files, build break, type error in modified module) | Fix before merging |
| Pre-existing on main | Same failure reproduces on `main` at the merge base, or on an untouched file | File a separate issue or follow-up PR; do **not** block this PR. Note in PR description's "Areas of uncertainty" so the reviewer isn't surprised by the red check. |
| Flaky / infra / environmental | Network timeout, runner OOM, intermittent third-party dependency, known race condition; locally, stray processes or a missing locale | Re-run the job once. If it fails again on re-run, first check it is not a stray process or locale problem that persists across runs (re-run it alone, below); only then treat it as recurrent — file a flake issue and do not block this PR on it. If it passes on re-run, note in PR description. |

**Re-run only the failures before any full re-run** (in claude-workflows, `scripts/run-tests.sh --failed`, which runs serially). A test that passes alone and failed in the full run is environmental: look for stray processes or locale before touching code. A test that also fails alone is real. **To decide between caused-by-branch and pre-existing**, run the failing check on `main` (or a fresh checkout of the merge base) before assuming the failure is yours. If the same failure appears on untouched code, it's pre-existing.

**b. Annotate the diff.** If the PR includes code in languages or libraries the reviewer may not know well, add **PR comments on your own PR** explaining non-obvious sections. This is cheaper than back-and-forth across timezones.

**Completion criteria:**
- [ ] All CI failures triaged into one of the three classes (caused-by-branch / pre-existing / flaky)
- [ ] Class (a) caused-by-branch failures: all fixed; checks now green
- [ ] Class (b) pre-existing failures: filed separately and noted in PR description (do not block PR)
- [ ] Class (c) flaky/infra failures: re-run once; recurrent flakes filed as issues and noted in PR description
- [ ] No new warnings introduced (for projects that treat warnings as errors)
- [ ] If PR uses unfamiliar libraries or patterns, at least one explanatory PR comment exists
- [ ] If no unfamiliar code, annotation step is explicitly skipped (not forgotten)

#### 6. Write the PR description

**a. Generate skeleton (automated).** Run these commands to produce a draft PR description from commit history and review artifacts. The output is a starting point — human editing is required.

```bash
# List commits grouped by conventional prefix
echo "## What this does"
echo ""
git log --oneline main..HEAD | head -20
echo ""

# Show files changed for the "How it works" section
echo "## Files changed"
git diff --name-only main...HEAD
echo ""

# Scan docs/reviews/ for artifacts on this branch
echo "## Review evidence"
BRANCH=$(git branch --show-current)
# Extract keywords from branch name (split on / and -)
KEYWORDS=$(echo "$BRANCH" | tr '/-' '\n' | grep -v '^feat$\|^fix$\|^refactor$\|^r[0-9]*$' | grep -v '^$')
for kw in $KEYWORDS; do
  # Case-insensitive match on review artifact filenames
  find docs/reviews/ -iname "*${kw}*" -type f 2>/dev/null
done | sort -u

# Scan for decision records added on this branch
echo ""
echo "## Decisions made"
git diff --name-only main...HEAD -- docs/decisions/
```

**b. Edit the skeleton (manual).** Review the generated output and reshape it into the PR description template below. The skeleton gives you raw material; your job is to add context, explain *why*, and flag uncertainty. Do not submit the skeleton as-is.

The template requires a `Decisions referenced:` line — a manual, conscious check the author fills in. An earlier, rejected attempt tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`. The value here is the 5-second conscious check before opening review, not the regex — auto-detection added machinery without changing the author's behavior, so the regex was dropped and the prompt kept.

Structure:

```markdown
## What this does
[1-3 sentences: what changed and why — use the commit list as a starting point. If this PR closes an issue, you can optionally annotate the close-line with a failure-mode bracket-tag, e.g., `Closes #123 [prevents: race-condition-on-double-submit]`.]

**Workflow provenance** (optional): [e.g., "RPI → DD → RPI" or "Spike → RPI → PR-prep"]

**Failures prevented** (optional): [one-line list of the specific failure modes this change addresses, if any]

## Reviewer's path — start here
[REQUIRED. Name the 1–3 files a reviewer should open *first*, in the order they should read
them, so they understand why this change exists in under 5 minutes without reverse-engineering
the diff. Rules that make a lazy fill visibly empty rather than plausible boilerplate:
 - **Name actual files.** Each entry is a real path in backticks (`src/auth/session.ts`), not a
   category ("the auth code") or a vague gesture ("the main changes"). If you can't name a path,
   you haven't filled this in.
 - **Read-order, not import-order.** The file that frames *why* the change exists comes first;
   the files it enables come after. Lead with intent, not with the dependency graph.
 - **One sentence of intent each.** Say what the reviewer should take from the file and why it
   matters to the change — not what the file is.
 - **1–3 entries.** If no single file is the center of gravity, the PR likely needs splitting
   (see Phase 1, step 1a) — that's a signal, not a reason to leave this blank.]

## Status (optional)
[Three-field block surfacing task status without forcing reviewers to read the diff.
 Useful for stacked PRs, multi-step work, or branches that close some items but not others.
 Omit the section entirely if all planned work is done and nothing is blocked.]
- **Done:** [items completed in this PR]
- **In progress:** [items partially done or still in flight in follow-up work]
- **Blocked-on:** [items blocked, with what's blocking them — issue link, dependency, decision needed]

## How it works
[Brief technical summary. Not a line-by-line walkthrough — describe the approach.]

## How to test
[Concrete steps the reviewer can follow to verify the change works]

## Areas of uncertainty
[Flag anything you're not confident about:
 - Libraries or patterns you haven't used before
 - Performance implications you haven't measured
 - Edge cases you thought of but didn't handle]

## Decisions made
[Link to any docs/decisions/ files created, or briefly note non-obvious choices]

Decisions referenced: [list of NNN decision IDs whose invariants this PR touches, or `none — change is independent of recorded decisions`]

## Review evidence
[List review artifacts from docs/reviews/ that were generated for this PR.
 These are committed to the branch — reviewers can expand them for details.
 Example:]
- `docs/reviews/code-review-feature-name.md` — code review, all findings resolved
- `docs/reviews/self-eval-feature-name.md` — self-eval, meets criteria
```

**Commit-message footer convention** (optional): The same three-field block (`Done:` / `In progress:` / `Blocked-on:`) can be used as a commit-message footer to surface per-commit status without forcing readers to open the diff. Useful for autonomous-mode commits and stacked work where each commit lands an incremental slice.

For UI changes, capture before/after screenshots or a short recording and include them in the description. The reviewer may not be able to run the UI locally — visual evidence eliminates a round-trip.

**c. Description gate (micro-check).** Before publishing the description (marking the draft PR ready for review, opening the PR if no draft was made, or, on the local-merge path, running the merge), answer these three questions about the description as written. First, run the [size re-check](review-fix-loop.md#size-re-check-after-any-iteration-and-before-merge) one last time: past ~800 lines, or past the limit a waiver set, do not publish or merge.

1. **Why, not just what.** Does the description explain *why* this change exists — the problem it solves or the motivation behind it — and not only enumerate what files/lines changed?
2. **Specific tests.** Does the description list the specific tests added or run (by name, file, or scenario), rather than vague phrases like "tested locally" or "all tests pass"?
3. **Uncertainty flagged.** Does the description flag decisions made under uncertainty (in the "Areas of uncertainty" section) — judgment calls, untested assumptions, or trade-offs the reviewer may want to revisit?

If any answer is **no**, revise the description before opening the PR. This gate is fast (under a minute) and catches the most common reviewer complaints: "I can't tell why this exists," "I don't know what was actually verified," and "what did you decide that I should double-check?"

**Completion criteria:**
- [ ] The final size re-check ran before publishing (or merging): at most 800 code lines, or within a cited waiver's limit
- [ ] Skeleton was generated from commits and review artifacts (not written from scratch)
- [ ] All six sections are present (What this does, How it works, How to test, Areas of uncertainty, Decisions made, Review evidence)
- [ ] Reviewer's path — start here is filled with 1–3 actual file paths in read-order, each with a one-sentence intent (not a category or placeholder)
- [ ] Each section contains at least one substantive sentence (not a placeholder)
- [ ] Each "Major change" line under "What this does" cites `file:test_name` evidence or carries a one-sentence `(no test: <reason>)` parenthetical (e.g., `feat: add CSV export — exports/csv.test.ts:exports_complete_rows`)
- [ ] `Decisions referenced:` line is filled in — either a list of decision IDs or the explicit `none — change is independent of recorded decisions` (the conscious check is the point; do not leave the placeholder)
- [ ] Review evidence section lists all `docs/reviews/` artifacts for this PR, or states "No review artifacts" if none exist
- [ ] Description gate (6c) passed: why is stated, specific tests listed, uncertainty flagged — or description was revised until all three are yes
- [ ] (Optional) If this PR involved multiple workflow compositions (e.g., RPI → DD → RPI), a workflow provenance line is included in "What this does"
- [ ] (Optional) If this change addresses specific failure modes surfaced by RPI/code-review failure-driven thinking, a "Failures prevented" line is included in "What this does"
- [ ] (Optional) If the branch leaves work in flight or has dependencies, a Status block (Done / In progress / Blocked-on) is included

## Retrospective

After the PR is opened, take 2 minutes to close the loop on the workflow that produced it. Save as `docs/thoughts/retro-{branch-or-feature}.md` so retros are discoverable across PRs. Commit message is acceptable for one-off observations that do not warrant a standalone file. These compound over time.

1. **Plan vs. reality** — How closely did the implementation follow the plan? Where did it deviate, and was the deviation an improvement or a sign the plan missed something?
2. **Skipped steps** — Were any workflow steps skipped or abbreviated? Why, and was that the right call in hindsight?
3. **Surprises** — What was unexpected — in the codebase, the tooling, the requirements, or the review feedback? What would have helped you anticipate it?
4. **Next time** — Knowing what you know now, what would you do differently in the plan, the process, or the code?
5. **Harness** — Did a harness skill, workflow or script fail, cause friction, or catch something real here? Outside claude-workflows, file it in `docs/harness-feedback.md` (grammar: `guides/harness-feedback.md`).

**Completion criteria:**
- [ ] At least one of questions 1–4 answered with more than one sentence
- [ ] Answer saved as `docs/thoughts/retro-{branch-or-feature}.md` so retros are discoverable across PRs (commit message is acceptable for one-off observations that do not warrant a standalone file)

## Step 7: Post-merge follow-up (optional)

**Landing check (required on the local-merge path).** Right after a merge you ran by the local-merge bullet above (a build-loop merge writes its own commit and is not covered here), and in the same worktree (`ORIG_HEAD` is per-worktree, and a later reset, rebase or pull overwrites it), check that `main`'s tip is a `--no-ff` merge of the branch onto the old `main` (`ORIG_HEAD`, which `git merge` sets) and that its message carries the description. Comparing parents catches a fast-forward even when the branch's own tip is a merge:

```bash
B=<branch>   # edit this line only
[ "$(git rev-parse -q --verify 'main^1')" = "$(git rev-parse -q --verify ORIG_HEAD)" ] &&
  [ "$(git rev-parse -q --verify 'main^2')" = "$(git rev-parse -q --verify "$B")" ] ||
  echo "main's tip is not a --no-ff merge of $B"
git log -1 --format=%B main | grep -q '^## Areas of uncertainty' || echo "merge message lacks Areas of uncertainty"
```

If either line prints, the known issues have no record on `main`. Do not move `main` back; add the missing record as an empty commit on `main` (`git commit --allow-empty -F <message-file>`) that names the landed range and holds the Step 6 description. That commit is the record, and the check counts as passed once it lands. At 3a98f9e5 an integration branch was fast-forwarded, and eight known-issue rows landed with no message (review-gap audit, landing 3).

*The items below are not required for every PR. Review the list after merge and act on whichever apply. Skip items that don't fit the change.*

After the PR merges, there are follow-up tasks that are easy to forget in the moment of completion. Scanning this checklist takes under a minute and can prevent silent regressions or stale artifacts.

**Checklist — act on what applies, skip the rest:**

- [ ] **Verify CI passes on main.** Check that the merge commit's CI run is green (local-merge path: re-run the project's checks on `main`). Rebased PRs can still break main if another PR landed between your last push and merge (semantic conflicts, flaky tests exposed by new code paths). A quick check catches these before they compound.
- [ ] **Monitor for regressions in the first hour.** If the project has observability (error tracking, latency dashboards, log alerts), glance at them within an hour of merge. Not all bugs show up in tests — some only appear under real traffic or data patterns. Scale monitoring effort to the risk: a config change needs less watching than a new auth flow.
- [ ] **Update affected documentation.** If the PR changed user-facing behavior, CLI flags, config options, or API contracts, verify that READMEs, onboarding docs, decision records, and `docs/thoughts/` entries still reflect reality. Documentation that contradicts the code is worse than no documentation.
- [ ] **Remove feature flags if the feature shipped fully.** If the feature was gated behind a flag during development and is now fully rolled out, remove the flag and its branching logic. Leftover flags accumulate as dead code and confuse future readers.
- [ ] **Consolidate remaining open PRs if 2+ are still in flight.** If this merge leaves 2+ PRs open or stacked, the standard way to pull them into one testable branch — and resolve the conflicts the just-landed merge may have introduced — is the [Integration branch refresh](branch-strategy.md#integration-branch-refresh) in `branch-strategy.md`. Rebuild the integration branch from the canonical open-PR set rather than re-merging local branches ad-hoc; this keeps the integration branch honest after main has moved.

**This step is intentionally lightweight.** If you find yourself spending more than 5 minutes here, the items have likely surfaced real follow-up work — track that work separately rather than blocking PR completion on it.

**Post-merge actions taken** (append to `docs/thoughts/retro-{branch-or-feature}.md` so retros are discoverable across PRs; commit message is acceptable for one-off observations that do not warrant a standalone file):
- _e.g., "CI green on main after merge", "Removed `ENABLE_NEW_EXPORT` flag in follow-up commit", "No docs affected"_
