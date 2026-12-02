Commit: d9d796c5

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`, branch `feat/review-fix-discipline`)
**Scope:** Submitted claims only (Stage 2.5 of the final confirming /code-review run), against the committed state `git diff main...HEAD` (base 1ef81488, HEAD d9d796c5). No claims harvested.
**Checked:** 2026-12-01
**Total claims checked:** 4 (3 submitted; claim 16 split into 16a and 16b on verdict divergence)
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read. Claim 15 resembles the logged test-count patterns (":28" "All 85 tests ... but the suites hold 97", ":30" "mode1-equiv 33 ... holds 25"); here the count was executed and matches, so it is not a recurrence.

---

## Submitted Claims

## Claim 14: "No enforcement or host-tool file is in the diff"

**Submitted by:** security-reviewer
**Location:** `hooks/live-verify-gate.sh:83-93`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path in `git diff --name-only main...HEAD` at d9d796c5 tested against the gate's `enforcement` and `host_tools` regexes as written at HEAD and against any `install.sh` path; does not establish that those regexes are complete relative to `cc-isolated.sh`'s `enforcement_files()`/`host_tool_files()`, nor anything about the working tree's untracked files.

The two regexes at HEAD:

```bash
# hooks/live-verify-gate.sh:83
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
# hooks/live-verify-gate.sh:91-93
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
boundary_touched="$(printf '%s\n' "$files" | grep -E "$enforcement" | sort -u)"
host_touched="$(printf '%s\n' "$files" | grep -E "$host_tools" | sort -u)"
```

The 15 changed paths are all under `docs/`, `skills/code-review/`, `test/skills/` and `workflows/` (paraphrased — no quote available because the claim covers absence of matches; the full list is in the captured log). Piping that list through `grep -E` with each regex, and through `grep -E '(^|/)install\.sh$'`, returned no lines and rc=1 for all three.

- Command: `files="$(git diff --name-only main...HEAD)"; printf '%s\n' "$files" | grep -E "$enforcement"; printf '%s\n' "$files" | grep -E "$host_tools"; printf '%s\n' "$files" | grep -E '(^|/)install\.sh$'` (regexes copied verbatim from HEAD)
- cwd: `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`
- Exit code: 0 for the wrapper; each grep rc=1 (no match)
- Timestamp: 2026-12-02T02:31:38Z

**Evidence:** `hooks/live-verify-gate.sh:80-93`, `docs/reviews/execution-logs/review-fix-discipline-submitted-14.txt`

---

## Claim 15: "Both touched bats files pass"

**Submitted by:** security-reviewer
**Location:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run of the two named suites at d9d796c5 in this worktree (23 tests, all ok); does not establish that the tests assert the properties the review relies on, that other suites pass, or that the run is stable under `scripts/confine-tests.sh` confinement.

The captured output begins `1..23` and ends `ok 23 unrouted escalations are force-surfaced by the dead-letter rule` followed by `exit=0`. Counting lines: 23 start with `ok`, 0 start with `not ok`.

- Command: `timeout 300 bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`
- cwd: `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`
- Exit code: 0
- Timestamp: 2026-12-02T02:31:40Z (finished 02:31:42Z); no bats process from this run remained afterwards (the bats processes then running belong to `wt-dev-cycle-health-2026-12-02-0218`, another session's worktree, and were not touched).

**Evidence:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`, `docs/reviews/execution-logs/review-fix-discipline-submitted-15.txt`

---

## Claim 16a: "no cap or iteration counter exists in scripts/build-loop.sh or scripts/lib/rubric-check.sh" (literal reading: no cap or counter of any kind)

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:1898`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of cap/counter code in the two named scripts at HEAD; does not establish whether the dispatch cap below interacts with the review-fix iteration count (it does not reset or enforce it, see 16b).

`scripts/build-loop.sh` does hold a cap and a counter: a per-brief dispatch cap and the brief's dispatch count.

```bash
# scripts/build-loop.sh:1898
DISPATCH_CAP=4; STEAL_AGE=7200
# scripts/build-loop.sh:1956 (inside dispatch(), :1947 onward — read)
  elif [[ "${STATUS[dispatched]}" -ge "$DISPATCH_CAP" ]]; then x="it was dispatched ${STATUS[dispatched]} times, and the cap is $DISPATCH_CAP"
```

The loop prompt also states it: `You are the build loop for $a (dispatch $4 of at most $DISPATCH_CAP).` (`scripts/build-loop.sh:2158`). A marker-size cap also exists (`scripts/build-loop.sh:1239`, "over the $MARKER_MAX-byte cap"). So the broad sentence is false; a reader concluding "no code bounds re-dispatching a branch" would be misled, since re-dispatch is bounded at 4 per brief. `scripts/lib/rubric-check.sh` holds neither (its only "iteration" hit is a word inside a negation regex at `:108`).

**Evidence:** `scripts/build-loop.sh:1898`, `scripts/build-loop.sh:1947-1962`, `scripts/build-loop.sh:2158`, `scripts/lib/rubric-check.sh:108`, `docs/reviews/execution-logs/review-fix-discipline-submitted-16.txt`

---

## Claim 16b: "no script implements a cap counter" for the review-fix loop's 3-iteration Hard cap, so the counter-carry rule is prose-only

**Submitted by:** security-reviewer
**Location:** `workflows/review-fix-loop.md:24-30`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `scripts/build-loop.sh` and `scripts/lib/rubric-check.sh` at HEAD (both unchanged by the branch) having no code that counts, carries, resets or enforces the review-fix iteration number; does not establish the absence of such code in other scripts (e.g. `scripts/dev-cycle.sh`, hooks), which were not searched.

The rule under test:

```markdown
<!-- workflows/review-fix-loop.md:24, :28, :30 -->
## Hard cap (3 iterations)
The cap is **per-branch, not per-session**: the counter belongs to the branch, ...
**The counter carries across dispatches on one branch.** A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count, ...
```

A case-insensitive grep of both scripts at HEAD for `iteration|\bcap\b|hard.?cap|counter|of 3|max_iter|ITER` finds only the dev-cycle record's `## Iteration` block handling (`scripts/build-loop.sh:2427-2472`), the dispatch and marker caps of 16a, and comments; no hit tracks an `Iteration N of 3` value or reads review rubrics to count passes (paraphrased — no quote available because the claim covers absence of code; full grep output is in the captured log). The loop prompt delegates the loop to prose: `Run research-plan-implement with no plan-approval gate, then pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop.` (`scripts/build-loop.sh:2161`). `git diff --stat main...HEAD -- scripts/` is empty, so the branch adds no such code.

**Evidence:** `workflows/review-fix-loop.md:24-42`, `scripts/build-loop.sh:2161`, `scripts/build-loop.sh:2427-2472`, `scripts/lib/rubric-check.sh:1-22`, `docs/reviews/execution-logs/review-fix-discipline-submitted-16.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16a** (`scripts/build-loop.sh:1898`): the endorsement's wording "no cap or iteration counter exists" is false: `DISPATCH_CAP=4` and the brief's dispatch count bound re-dispatch. Restate it as "no review-fix iteration counter exists"; the narrow claim (16b) is Verified.

## Goal-Alignment Note

The goal was to verdict exactly the three security-reviewer endorsements submitted for the final confirming /code-review of `feat/review-fix-discipline` at d9d796c5. All three were verdicted, no new claims were harvested, and the two executable guarantees (14, 15) were run. The one mismatch (16a) is in the endorsement's wording, not the branch: it does not show a defect in the diff, and the substantive point the reviewer relied on (16b, the counter-carry rule has no code path) holds. Files created besides this report: three captured-output logs under `docs/reviews/execution-logs/`, which the skill's provenance rule requires.
