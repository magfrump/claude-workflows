# Code Fact-Check Report

**Commit:** 81056794
**Replication:** k=3
**Repository:** claude-workflows (branch fix/auto-send-back-skips-cap-gate)
**Scope:** `git diff main...HEAD` (main 747d6ddb, HEAD 81056794), docs/reviews/ records left out; iteration 4 of 4, the final confirming pass
**Checked:** 2026-12-02
**Total claims checked:** 12 (9 merged clusters, plus 3 submitted claims; the replicates checked 20, 17 and 20 claims)
**Summary:** 2 Verified (plus 3 submitted, Verified), 6 Mostly accurate, 1 Stale, 0 Incorrect, 0 Unverifiable

Replicates: `docs/reviews/code-fact-check-report-auto-send-back-iter4-r1.md`, `-r2.md`, `-r3.md` (each `Commit: 81056794`). Merged most-severe-wins; annotations by union. Verified claims every replicate agreed on and that carry no annotation are collapsed into Claim 9.

---

## Claim 1: 75662ca2 body and rubric A10's status: the `Cap-exempt:` record "goes in an empty commit with nothing staged, so it carries no code the block did not see"

**Location:** commit 75662ca2 message; `workflows/review-fix-loop.md`, send-back paragraph's last sentences; rubric row A10
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order (tests, then block, then record) and the record commit's contents. Does not establish any check of "nothing staged"; none exists.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`git commit --allow-empty` commits whatever is staged; a file staged after the block's exit 0 went into the record commit in each probe." · r2+r3: "the block lets staged `docs/` changes through, and the text does not say what to do with them before the 'nothing staged' commit." · r1+r3: "A10 is narrowed, not closed: nothing re-runs the block on the record commit."

A code fix after a failed test, committed or not, now makes the block exit non-zero (all three replicates executed it). The guarantee about the record commit rests on the unchecked instruction "nothing staged".

**Evidence:** `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`; `.../fc-iter4-r2/probe.log`; `.../fc-r3/`

---

## Claim 2: the send-back paragraph's order: "commits the merge or the fix and runs its tests, then runs the block; on exit 0 it records `Cap-exempt:` ... and proceeds to Phase 2 of pr-prep"

**Location:** `workflows/review-fix-loop.md`, send-back paragraph's last sentences
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the block checks after the tests. Does not establish that the tests passed: the block does not read test results.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate · single-replicate detection of the residue below
**Replicate annotations:** r3: "Failed tests are not checked: if the tests fail and nothing is changed, the block still exits 0. 75662ca2 removed the only sentence about failed tests, so the text lets a pass with failing tests record `Cap-exempt:` and go on to Phase 2."

**Evidence:** commit 75662ca2 diff (removes "(a code fix after a failed test means the cap decision)")

---

## Claim 3: "On any other exit ... the merge or fix commit stays on the branch and the cap decision comes before the next pass"

**Location:** `workflows/review-fix-loop.md`, send-back paragraph; § Iteration 4: cap-exceeded decision gate
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the counter-carry paragraph and the cap gate's text. Does not establish how a refused send-back pass is counted; neither paragraph says.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r3: "The cap gate says 'No further fix work, re-review, or test run may proceed' until a decision; a refused send-back has already merged and run tests before any cap decision, and neither section allows that step." · r1: "how the failed send-back pass counts against the cap is unstated." · r2: "the cap-gate wording is for an iteration 3 that ended without an exit condition; no textual contradiction."

**Evidence:** `workflows/review-fix-loop.md:30`, `:47`, § Iteration 4 first paragraph

---

## Claim 4: "a failure-pattern gap that `scripts/build-loop.sh --check` named"

**Location:** `workflows/review-fix-loop.md`, send-back paragraph's first sentence
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which build-loop modes print the failure-pattern refusal.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "`--merge` also calls `check_line` and prints the same refusal; step 7 sends back self-merge refusals too, so on a self-merge repo `--merge` names the gap. Suggest '`--check` or `--merge`'."

**Evidence:** `scripts/build-loop.sh` (`check_line` callers); `skills/dev-cycle/SKILL.md` § 7 Collect, "Auto send-back"

---

## Claim 5: research doc "Tests" section: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass (after iteration 2)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, end of "Review iteration 4"
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at HEAD (7/7) and the doc's headings.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "81056794 replaced the `## Tests` heading instead of adding the new section above it; the Tests lines now sit under 'Review iteration 4' and still say '(after iteration 2)'."

**Evidence:** commit 81056794 diff (`-## Tests`)

---

## Claim 6: research doc, iteration-3 paragraph: "A10, A11 and A13 ship open ... they are in Residual risk above and in 'For the dev cycle'"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, "Review iteration 3"
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph against the doc at HEAD.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Stale · single-replicate detection
**Replicate annotations:** r3: "81056794 removed A10 and A13 from Residual risk and For the dev cycle."

**Evidence:** commit 81056794 diff

---

## Claim 7: rubric Confirmed Good row 1: the block exits non-zero for "an empty or unset `RUBRIC`", established by the run case

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`, ✅ Confirmed Good
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's behaviour (it rejects both) and the run case's coverage (unset only).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "the block rejects an empty `RUBRIC` when run, but the run case tests only the unset case."

**Evidence:** `test/skills/review-fix-discipline.bats`, the run case's last step

---

## Claim 8: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`"

**Location:** `workflows/review-fix-loop.md`, the sentence after the block
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's comparison lines. Does not establish sufficiency: exit 0 also needs no merge in progress, no pending change outside `docs/`, and a hex `Loop closed at` sha matching the `Commit:` stamp.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "necessary, not sufficient (the other guards)." · r2: "the next sentence's 'any other exit' covers the other preconditions."

**Evidence:** scratch-repo runs in each replicate

---

## Claim 9: the remaining claims (collapsed)

**Location:** `test/skills/review-fix-discipline.bats` cases 5 and 6; the paragraph's links; dev-cycle step 7 description; research doc design and iteration 1-4 bullets; commits 75662ca2 (Q-400 quote, A13) and 81056794; merge 7dc186a5
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers: case 5's pins match the flattened text; case 6's comments and its twelve outcomes; all seven named mutants fail the run case (r2, r3 executed); anchors `#7-collect`, `#step-1-determine-scope`, `#iteration-4-cap-exceeded-decision-gate` resolve; step 7's description matches after the merge; 7dc186a5's tree equals the automatic merge of its parents; the Q-400 quote matches the archive; A13's fix.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** the three replicate reports

---

## Escalations

None. No replicate named a critic or an orchestrator item in its Goal-Alignment `Escalate:` line.

## Verdict stability

9 clusters; all reporting replicates agreed on 5 (Claims 1, 5, 6 single-replicate, 8, 9); disagreed on 4: Claim 2 (r1=V, r2=V, r3=MA), Claim 3 (r1=MA, r2=V, r3=MA), Claim 4 (r1=V, r2=MA, r3=V), Claim 7 (r1=V, r2=V, r3=MA). Agreement rate 5/9.

---

## Submitted Claims

## Claim 10: "The block, as extracted by the bats file from `workflows/review-fix-loop.md` at 81056794, exits non-zero on each of the run case's ten refusal fixtures and zero on its two exempt fixtures."

**Submitted by:** security-reviewer
**Location:** `test/skills/review-fix-discipline.bats:88-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten refusal fixtures and two exempt fixtures of the test "the send-back block exits 0 only for an unchanged code diff" passing against the block as the test's awk extracts it at 81056794; does not establish which line of the block causes each refusal (the test asserts only `rc -ne 0`), behavior on a failed-test fixture (none exists, as the critic noted), or the block's behavior on inputs outside these twelve fixtures.

The test extracts the block with `sendback_block()`:

```bash
# test/skills/review-fix-discipline.bats:87-93
sendback_block() {
  awk '/A send-back with an unchanged code diff needs no cap decision/ { on = 1 }
       on && /^#/ { exit }
       on && /^```bash$/ { inb = 1; next }
       inb && /^```$/ { exit }
       inb' "$LOOP"
}
```

Running the same awk against `workflows/review-fix-loop.md` at 81056794 printed exactly the ten-line block at `workflows/review-fix-loop.md:35-44` (captured in `claim2.txt`). The worktree has no uncommitted change to that file, so the extracted block is the one at 81056794.

The two exempt checks assert `rc -eq 0`:

```bash
# test/skills/review-fix-discipline.bats:120,126
check; [ "$rc" -eq 0 ] || fail "docs-only gap fix without a merge: exit $rc, want 0"
check; [ "$rc" -eq 0 ] || fail "docs-only conflict: exit $rc, want 0"
```

I counted ten refusal assertions in the test body (`test/skills/review-fix-discipline.bats:128-159`): uncommitted code edit, code edit after review, `Loop closed at` naming HEAD, `Commit:` naming another commit, staged code resolution before the merge commit, code conflict resolved by the loop, modify/delete conflict kept, rubric with no `Loop closed at` line, a REVIEWED that is not an ancestor of HEAD, and `RUBRIC` unset. The first nine use `check; [ "$rc" -ne 0 ]`. The last uses `msg=$(env -u RUBRIC bash "$blk" 2>&1) && fail` plus a `*"set RUBRIC"*` message match (paraphrased — no quote available because the ten assertions span 32 lines, and the list above names each one's `fail` message).

Execution: command `timeout 120 bats test/skills/review-fix-discipline.bats`, cwd `/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`, 2026-12-02T09:55:37Z, exit 0. Output: `ok 6 the send-back block exits 0 only for an unchanged code diff` (7/7 tests ok).

**Evidence:** `test/skills/review-fix-discipline.bats:87-159`, `workflows/review-fix-loop.md:35-44`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/run.oAHM/bats.txt`

---

## Claim 11: "A wrong rubric on its own (another merged branch's rubric) fails the block in the branch's checkout."

**Submitted by:** security-reviewer
**Location:** `workflows/review-fix-loop.md:35-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this branch's checkout (81056794, with main at 747d6ddb, and after a clean merge of current main d1e69205) given two other merged branches' closed rubrics. Does not establish the property for a branch whose changes are all under `docs/`: there, the same wrong rubric passes (exit 0, shown below). It also does not cover a wrong rubric whose REVIEWED commit carries code that this branch also carries.

What refuses the wrong rubric is not a check on the rubric's identity. It is the final diff: the other branch's REVIEWED is an ancestor of HEAD through main, so the merge-tree of main's merge-base and REVIEWED yields main's tree, and that tree differs from HEAD outside `docs/` by this branch's own code changes:

```bash
# workflows/review-fix-loop.md:41-44
git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1
out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")
printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1
git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'
```

Execution in a scratch clone (cwd `.../fc-sub/c2.TX9D/repo`, 2026-12-02T09:56:10Z, `GIT_CONFIG_GLOBAL=/dev/null`), with `RUBRIC=<file> timeout 30 bash -x block.sh`:
- Branch at 81056794, `refs/heads/main` = 747d6ddb, rubric `code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md` (`Commit: fad2cf2f` / `Loop closed at fad2cf2f`, an ancestor of main): exit 1, last traced line the `git diff --quiet` above.
- Same with `code-review-rubric-2026-11-24-feat-board-html.md` (d95c351a): exit 1, at the same line.
- After `git merge main` with main = d1e69205 (clean, no MERGE_HEAD), both rubrics: exit 1, at the same line.

Residue check, 2026-12-02T09:56:22Z: a branch from 747d6ddb with only a `docs/constraints.md` commit, given the feat-land rubric, gave `docs-only wrong-rubric exit=0`. So the claim holds for this branch only because the branch changes code outside `docs/`.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/c2.TX9D/claim2.txt`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/c2.TX9D/claim2-residue-claim3.txt`

---

## Claim 12: "The `Cap-exempt:` record is one `git commit --allow-empty` with nothing staged; it writes one commit object that reuses HEAD's tree and builds no new tree from the working copy."

**Submitted by:** performance-reviewer
**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the object-store effect of `git commit --allow-empty` with a clean index in a repo with no commit hooks, including when an unstaged `docs/` edit is present. Does not establish the cost of any repo or user commit hooks (the shared `/workspace/.git/hooks` holds only samples and `core.hooksPath` is unset in the worktree). It also does not cover the index refresh `git commit` does, which stats tracked files but writes no objects.

The doc text:

```markdown
<!-- workflows/review-fix-loop.md:47 (excerpt; paragraph continues to line end — read) -->
on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged) and proceeds to Phase 2 of pr-prep.
```

Execution in the scratch clone (cwd `.../fc-sub/c2.TX9D/repo`, 2026-12-02T09:56:22Z), on the merged branch, with an unstaged edit to `docs/constraints.md`: `timeout 30 git commit -q --allow-empty -m "fc probe" -m "Cap-exempt: deadbeef"` gave exit 0. Results:
- `HEAD^{tree}` was `518720b4…` before and after, so the tree was reused.
- `git count-objects -v` went from 1607 to 1608 loose objects, one new object.
- `git status --porcelain` still showed ` M docs/constraints.md` afterwards, so the working-copy edit was not committed.

**Evidence:** `workflows/review-fix-loop.md:47`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/c2.TX9D/claim2-residue-claim3.txt`

---

## Claims Requiring Attention (submitted claims)

None are Incorrect, Stale, Mostly accurate or Unverifiable. One limit on a Verified claim:

- **Claim 11** (`workflows/review-fix-loop.md:35-44`): the wrong-rubric refusal depends on this branch carrying code changes outside `docs/`. A docs-only branch given another merged branch's rubric exits 0.
