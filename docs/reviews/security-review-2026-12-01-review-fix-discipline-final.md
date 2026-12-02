# Security Review — feat/review-fix-discipline (final confirming pass, iteration 3 of 3)

**Scope:** `git diff main...HEAD` (base main 1ef81488, full branch, 15 files)
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-review-fix-discipline-final.md (Stage 1, k=3 merged); threat model from `main:docs/constraints.md` (S1, H1, H4, S10)
Commit: d9d796c5

## Trust Boundary Map

```
B1: [critic / fact-check finding text (LLM)]       → [orchestrator tiering: rubric.md record tier + immutable-history exception] → [merge-gating tier or override-log row]
B2: [branch commit messages and trailers (agent)]  → [hooks/live-verify-gate.sh (presence only) + review as detector]          → [merged enforcement change]
B3: [branch review artifacts: rubrics, log rows]   → [cap counter reconciliation, review-fix-loop.md § Hard cap]               → [cap decision / further pass / merge] (new)
B4: [instruction files on the branch]              → [test/skills/review-fix-discipline.bats pins]                             → [health-check verdict] (new)
```

```
S1: critic / fact-check finding text   — request-time (per pass)   — detector only (H4); UNTRUSTED as an enforcement input; trusted as triage input
S2: commit messages and trailers       — runtime-mutable until merged (agent-written, rewritable before merge)
                                                                    — UNTRUSTED toward gate decisions (H1); presence is parsed by live-verify-gate, content is not
S3: rubric files, override-log rows    — runtime-mutable (agent-written)
                                                                    — UNTRUSTED toward merge decisions; read by scripts/lib/rubric-check.sh by keyword
S4: branch slug                        — runtime (agent-chosen)     — keys rubric discovery and so the counter; trusted for naming only
S5: instruction files under review     — runtime-mutable (the change itself)
                                                                    — read by the change's own bats (H1 interim exception Q-149 [2])
```

Everything entering is same-uid agent output or LLM judgment; nothing from outside parties crosses in this diff. The diff adds two judgment rules on B1 (record-tier demotion) and B3 (counter carry, past-cap decision) and one test on B4; it touches no enforcement or host-tool file (B2's gate is unchanged). Hostile-author paths are out of scope under S1; honest slips are in scope.

## Findings

#### 1. A wrong parsed commit trailer can still leave tiering through the immutable-history exception, so the record tier's "a commit trailer keeps its mapped tier" carve-out does not hold

**Severity:** Medium
**Location:** `skills/code-review/references/rubric.md`, "Findings about the loop's own records are 🟢." paragraph and the preceding "Immutable-history exception" paragraph (§ Unified severity mapping); `skills/code-review/references/override-log.md`, "`Accepted-immutable` rows (machine-written)" paragraph; `docs/reviews/override-log.md`, the branch's 2026-12-01 `feat/review-fix-discipline` row
**Boundary:** B1, B2
**Move:** 2 (implicit sanitization assumption), 11 (bypass enumeration)
**Confidence:** Medium
**Legibility-target:** the loop agent triaging a fact-check finding on a commit message; the owner reading the override log

Evidence (verbatim, rubric.md, both paragraphs read whole):
> **Immutable-history exception:** a fact-check Incorrect about a claim in an *already-merged commit message* (or any artifact no new commit can edit) is not a tier at all — the orchestrator appends an `Accepted-immutable` row to `docs/reviews/override-log.md` ... and does not raise it as 🔴/🟡

> **Findings about the loop's own records are 🟢.** A finding whose only subject is the review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages) is tiered 🟢 Consider, whatever its mapped tier, unless it misstates a verdict or a fact a reader acts on. ... a wrong tier, Status cell, count, line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line) or claim about what the code or a fix does keeps its mapped tier

Evidence (override-log.md): "Treat an `Accepted-immutable` row like a settled `Won't-Fix` in Step 3.5 matching (do not re-raise the same immutable claim)".

Evidence (this branch's own row, `docs/reviews/override-log.md`): `| 2026-12-01 | \`feat/review-fix-discipline\` | Commit 684c34b7's message says ... | Fact-check Incorrect | Accepted-immutable | [auto: code-review] commit 684c34b7's message, which no new commit can edit (the verdict was Mostly accurate); ...`

The diff brings commit messages into the record class and says a commit trailer keeps its mapped tier, but states no precedence against the immutable-history exception, whose "(or any artifact no new commit can edit)" clause reads on every commit message, merged or not, and this branch's own row applies it to an unmerged commit (684c34b7). So it sets the precedent. Honest-slip path: a loop commits an enforcement-file change with a `Live-verified:` trailer that names the wrong probe or hash. `hooks/live-verify-gate.sh` checks only that the trailer is present ("The value is free text on purpose"), so the review is the only detector (H4). A fact-check flags the trailer Incorrect. The orchestrator takes the immutable path, writes an `Accepted-immutable` row mid-run without a human decision, and later passes treat the row as a settled Won't-Fix and do not re-raise it. The carve-out meant to keep a parsed line merge-blocking is bypassed, and the false verification claim merges. The root is the pre-existing exception's breadth. The diff's part is a carve-out that reads as protective but has no precedence. Stage 1 escalated the same precedence gap for A7/C5, which shows the two rules already took different paths on this branch. This needs no hostile author: one honest wrong trailer plus the cheaper reading of two adjacent rules is enough.

**Recommendation:** Add one clause that states precedence, for example to the record-tier paragraph: "On an unmerged branch commit, a wrong parsed line (a commit trailer) is fixed by rewording the commit before merge, and is not Accepted-immutable." Or narrow the exception's parenthetical to artifacts that are already merged. Either way, a future edit can pin it with one `grep -qF` in `test/skills/review-fix-discipline.bats`.

#### 2. The counter-carry rule lets an honest event put one branch past the cap and park its merge on the owner

**Severity:** Low
**Location:** `workflows/review-fix-loop.md`, § Hard cap (3 iterations), "The counter carries across dispatches on one branch." paragraph; § Iteration 4: cap-exceeded decision gate (`escalate` and `split` bullets); `skills/code-review/SKILL.md` § Step 1, "Loop-pass default range" (rubric discovery by `<branch-slug>`)
**Boundary:** B3
**Move:** 5 (invert the control model), 3 (error path)
**Confidence:** Medium
**Legibility-target:** a re-dispatched loop on a branch with earlier rubrics; the owner who receives the escalation

Evidence (verbatim): "A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count, reconciled against the branch's review artifacts (closed rubrics included), and never starts again at 1 (a `Loop closed at` line resets the review range, not this counter). A loop that finds its branch already past the cap writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass." In the gate: "otherwise (no separable parts), the default is `escalate`", and "Recording `escalate` does not close the loop. ... the branch merges only after the answer."

Three honest inputs reach this path. (a) A branch that closed clean on its third iteration (this branch is on iteration 3 of 3) needs one more review pass after merging a moved `main`, for example after resolving a conflict. That pass is iteration 4, so a cap decision comes first. (b) A branch slug reused later for unrelated work: rubrics are found by `<branch-slug>` and closed rubrics count, so the new work inherits the old count. (c) A branch whose cap decision is already recorded (an escalate the owner granted, or a split's repurposed integration branch): as the Stage 1 escalation notes, the past-cap sentence is silent on that case and can be read as requiring a second decision. In each case, with no separable parts, the /away default is `escalate`, and that branch's merge waits on the owner. The restriction is per-branch. It does not stop all self-merges (S1's last clause holds), and it is not a reset or bypass of the cap. It is an S10-shaped attention cost that an honest event triggers, which is why it is Low and not Informational. The reverse direction, an honest reset, exists only through a new branch name, and the diff makes that explicit and intended ("another branch, a split's included, starts at zero").

**Recommendation:** One sentence in the counter paragraph would cover all three cases: an escalate grant already recorded for the branch sets its bound, and a re-gate after merging the default branch with no new fix is not an iteration. Alternatively, accept the cost and record it as the residual in the research doc.

#### 3. The bats negative pin for "no restated exit rule" misses common paraphrases

**Severity:** Informational
**Location:** `test/skills/review-fix-discipline.bats`, test "code-review SKILL.md points to the workflow's exit rule and restates no clean-pass count or 0R+0A" (whole test read)
**Boundary:** B4
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** a future editor of SKILL.md who relies on the test as the guard

Evidence: `if echo "$s" | grep -qiE '(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A'; then`. Probed with `grep -qiE` and the same pattern: caught "two clean passes", "2 consecutive clean passes", "0R + 0A", "2-clean". Missed "two successive clean passes", "0R/0A", "zero red and zero amber", "no red and no amber rows". The test is a detector for wording drift, not a security gate (H4), and quoting and anchoring are sound: `section()` matches headings exactly with `$0 == h`, a missing file fails the read, and the link-target heading is checked with `grep -qxF`. This is a coverage note only.

**Recommendation:** None required. If the test is touched again, `0R ?[+/] ?0A|zero red` is a cheap widening.

## Untested bypass candidates

Guardrails the diff adds: the record-tier carve-out (B1), the counter carry (B3), and the bats pins (B4).

- Record tier, B1: a wrong `Commit:` stamp in a rubric file that is already superseded by a new dated file. Is the old file still a "line a later pass parses"? Not traced. Step 1 reads only the latest canonical file, so an old file's stamp is probably unparsed and correctly 🟢.
- Record tier, B1: a wrong `Status` cell in a closed (`Loop closed at`) rubric that `scripts/lib/rubric-check.sh` still reads at merge time. Not traced to the merge-gate caller.
- Counter, B3: a pass recorded only in a rubric with an ad-hoc suffix (`-final`, `-iter2`). Step 1 says such files "never count" for range, while the counter says "the branch's review artifacts". Whether the counter counts them is unstated, so an honest under-count is possible. Not tested.
- Counter, B3: a rubric with no iteration number recorded. Reconciliation would then count passes, not iterations. Not traced through the rubric format.

## Endorsement Claims

- **Claim:** The diff touches no file matched by the `enforcement` or `host_tools` regex in `hooks/live-verify-gate.sh`, so no `Live-verified:` / `Host-tool-tested:` trailer obligation arises from it and security-on-enforcement-files (SKILL.md short-circuit mechanic 7) does not apply.
  **Location:** `hooks/live-verify-gate.sh` (`enforcement=`, `host_tools=` assignments); `git diff --name-only main...HEAD`
  **Evidence:** executed
  **Verified:** grep of the 15 changed paths against both regexes, extracted verbatim from the gate at d9d796c5; no match.
  **Not verified:** the gate's `comment_only_diff` path and any regex copy held in the image payload (the H1 copy), which may differ from the worktree's.
  **route: code-fact-check**
- **Claim:** The two changed and new bats files pass at d9d796c5 (plan `1..23` across both files, the 5 new pins included; 0 `not ok`, exit 0).
  **Location:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`
  **Evidence:** executed
  **Verified:** `timeout 120 bats` over both files, exit 0, output in the session scratchpad.
  **Not verified:** the full gate (`scripts/run-tests.sh`) and `scripts/hermeticity-lint`; the new file calls no network-capable binary on the lines read.
  **route: code-fact-check**
- **Claim:** The counter text ties the cap to "the branch" and names the cap decision as the step before a further pass on that branch; read here, it states no rule that applies across branches.
  **Location:** `workflows/review-fix-loop.md`, § Hard cap (3 iterations)
  **Evidence:** read-static
  **Verified:** the § Hard cap section and § Iteration 4 gate read whole.
  **Not verified:** `scripts/build-loop.sh`'s dispatch and floor logic, which may implement a counter of its own (grep found no cap counter in it or in `scripts/lib/rubric-check.sh`).
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The only executable change is bats test code, which reads repo files with `tr`, `awk -v h=<constant heading>` and `grep -F/-E` on fixed patterns. No exec of variable text, no fetch, no deserialization, no path built from untrusted input.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A wrong parsed trailer can still take the immutable exception; the record-tier carve-out has no precedence | Medium | B1, B2 | `skills/code-review/references/rubric.md` § Unified severity mapping (record-tier + immutable-history paragraphs) | Medium |
| 2 | Counter carry lets an honest event put one branch past the cap and park its merge on the owner | Low | B3 | `workflows/review-fix-loop.md` § Hard cap, counter paragraph | Medium |
| 3 | Bats negative pin misses common paraphrases | Informational | B4 | `test/skills/review-fix-discipline.bats`, exit-rule test | High |

## Overall Assessment

This is an instruction-only change with no enforcement-file, credential or exec surface. Its risk is in triage judgment: whether a real defect can be routed out of merge-blocking. The one material gap is Finding 1. The new record tier correctly says a parsed line such as a commit trailer keeps its tier, but the older immutable-history exception, which this branch applies to its own unmerged commit, offers a no-human `Accepted-immutable` exit for any commit message, and later passes then suppress the finding. One precedence clause fixes it in place; it is not an architectural problem. Finding 2 is a per-branch attention cost, not a path that stops all merges or resets the counter. No findings within the code paths read rise above Medium; the endorsement claims are pending execution verification (two are executed here, one is read-static).

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/security-review-2026-12-01-review-fix-discipline-final.md in the worktree, structured per the security-reviewer skill."
- **Answered:** (1) Can the record tier demote a real defect? Partly. The carve-out protects parsed lines on paper, but the immutable exception gives a wrong trailer a no-human exit (Finding 1). A wrong verdict line keeps its tier under the carve-out's own terms. (2) Does the counter carry or past-cap rule stop all merges or allow a reset? Neither. It can park one branch on the owner through honest events (Finding 2), and the only reset is a new branch name, as designed. (3) Bats regexes and quoting are sound; the negative pattern has paraphrase gaps (Finding 3, executed).
- **Out of scope:** a deliberately rewritten trailer, rubric or slug (S1 hostile author); the H1 interim exception for running the change's own tests.
- **Escalate:** Finding 1's precedence question overlaps Stage 1's escalated item (rubric.md's record tier states no precedence against the immutable-history exception; A7 vs C5). The orchestrator should tier them together, not twice.
