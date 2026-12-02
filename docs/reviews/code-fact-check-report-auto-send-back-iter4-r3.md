Commit: 81056794

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate (claude-workflows)
**Scope:** branch diff `main...HEAD` (main 747d6ddb, HEAD 81056794), full branch: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, the loop's rubric `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`, commit messages 75662ca2 and 81056794 (replicate 3 of 3, iteration 4 of 4)
**Checked:** 2026-12-02
**Total claims checked:** 20
**Summary:** 13 verified, 6 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern (no symbol, flag or API is claimed that does not exist).

Execution provenance shared by the executed claims (all runs at git 2.39.5; captured output under the session scratchpad, not committed, since this replicate writes only its report file):
- E1: `timeout 300 bats test/skills/review-fix-discipline.bats`, cwd the worktree, exit 0, 2026-12-02T09:46:10Z, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/bats.txt` (1..7, all ok).
- E2: `timeout 60 bash probe.sh <scratch> <worktree>` (extracts the block with the test's own awk, runs it in a mktemp repo under hermetic git config), cwd a fresh mktemp dir under the scratchpad, exit 0, 2026-12-02T09:46:2xZ, script `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/probe.sh`, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/probe-out.txt`. Results: clean merge 0; untracked file outside docs/ 1; staged docs-only change 0; committed `.gitignore` 1; "tests failed, no code edit" (no edit made) 0; block passes, then `git add a.txt; git commit --allow-empty` records a commit whose files are `a.txt`; block on that commit 1.
- E3: `timeout 900 bash mut.sh <scratch> <worktree>` (copies the bats file, `test/hooks/hermetic-git.bash` and a mutated `workflows/review-fix-loop.md` into a mktemp tree; runs `bats -f 'exits 0 only'`), exit 0, 2026-12-02T09:46:47Z, script `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/mut.sh`, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/mut-out.txt`. Each of block lines 2–7 and 9 deleted: rc=1; `merge-base HEAD refs/heads/main` replaced by `rev-parse refs/heads/main`: rc=1; unmutated: rc=0.
- E4: `RUBRIC= timeout 10 bash block.sh`, cwd the scratchpad's fc-r3 dir, exit 1, 2026-12-02 ~09:48Z, stderr `block.sh: line 1: RUBRIC: set RUBRIC to the loop rubric path` (shown in the run transcript; one line).
- E5: `git merge-tree --write-tree --name-only --no-messages 75662ca2 747d6ddb` → `ee5f554c…`, exit 0, equal to `git rev-parse 7dc186a5^{tree}`.

---

## Claim 1: "Fixed in the iteration-4 fix commit (75662ca2)" (row A10)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether 75662ca2 removes A10's stated defect (a code fix bundled into the `Cap-exempt:` carrier commit skipping the cap decision); does not establish any gate-side recheck, which the brief put out of scope.
**Legibility-target:** for-author

A10's finding text is "The `Cap-exempt:` commit comes after the check and nothing re-runs the block on it". 75662ca2 changed the prose so the carrier is "an empty commit (`git commit --allow-empty`, nothing staged)" (`workflows/review-fix-loop.md:47`), and moved the test run before the block. The block is still not re-run on the carrier commit, and `--allow-empty` does not refuse staged content: in E2, after the block exited 0, `git add a.txt; git commit --allow-empty` produced a commit whose only file is `a.txt`. So A10 is narrowed to "the loop stages something between the block and the record", which the research doc names as residual (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`: "a hand edit outside `docs/` could still slip into that commit if the loop staged it in the gap"). Precise version: "Narrowed in 75662ca2 (tests before the block, carrier commit made with nothing staged); the gap between the block and the carrier commit stays, see Residual risk."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30`, `workflows/review-fix-loop.md:47`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/probe-out.txt`

---

## Claim 2: "Fixed in the iteration-4 fix commit (75662ca2)" (row A13)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that 75662ca2's text answers both halves of A13 (does the commit stand; which commit carries `Cap-exempt:`); does not establish that the answer is consistent with the Iteration-4 gate (see Claim 18).
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:47` now says "on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit" and "On any other exit … the merge or fix commit stays on the branch and the cap decision comes before the next pass." Both halves of A13 are answered; `git show 75662ca2 --word-diff` shows the replaced text ("writes … in the body of its next commit", "Any other exit … means the cap decision comes first").

**Evidence:** `workflows/review-fix-loop.md:47`, commit 75662ca2

---

## Claim 3: "exits non-zero for … an empty or unset `RUBRIC` … (twelve outcomes; removing any of the six guards or the merge base fails it)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:83`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's behavior for empty/unset `RUBRIC`, the run case's outcome count and the six-guard mutants; does not establish the run case's coverage of an empty `RUBRIC`.
**Legibility-target:** for-author

The block does reject both: line 1 is `: "${RUBRIC:?set RUBRIC to the loop rubric path}"` (`workflows/review-fix-loop.md:35`), and E4 shows `RUBRIC=` exits 1 with that message. The run case has 11 `check;` calls plus `msg=$(env -u RUBRIC bash "$blk" 2>&1)` (`test/skills/review-fix-discipline.bats:215`), so twelve outcomes holds. But since d0965aff the run case only exercises the unset case, not the empty one (the research doc says so: "runs it with `RUBRIC` unset", line 69), so the cited test does not evidence "empty". E3: deleting each guard line, or using `refs/heads/main` for the merge base, fails the run case. Precise version: "…an unset `RUBRIC` (the run case); an empty one fails the same `:?` guard."

**Evidence:** `workflows/review-fix-loop.md:35-44`, `test/skills/review-fix-discipline.bats:172-216`, E3, E4

---

## Claim 4: "Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named guard deletions and the merge-base substitution against HEAD's block and run case; does not establish detection of other mutants (e.g. changing `^docs/` to `docs/` in the path filter).
**Legibility-target:** for-orchestrator-synthesis

E3 deleted each of block lines 2 (`git rev-parse -q --verify MERGE_HEAD …`), 3 (`git status --porcelain …`), 5 (`case $REVIEWED in …`), 6 (`rev-parse … = … STAMP`), 7 (`merge-base --is-ancestor`) and 9 (`grep -qv -e '^docs/' …`): bats rc=1 for each; the `rev-parse refs/heads/main` substitution: rc=1; unmutated: rc=0. Still holds at the iteration-4 HEAD.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/mut-out.txt`

---

## Claim 5: "The block errs strict: an untracked file outside `docs/` … send[s] the pass to the cap decision."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untracked-file case; does not re-run the doubled-line and 4-of-53 rubric counts.
**Legibility-target:** for-orchestrator-synthesis

Block line 3 is `[ -z "$(git status --porcelain -- ':(top)' ':(top,exclude)docs/')" ] || exit 1` (`workflows/review-fix-loop.md:37`); porcelain lists untracked files as `??`. E2: "untracked file outside docs: exit 1".

**Evidence:** `workflows/review-fix-loop.md:37`, E2

---

## Claim 6: "Between the block's exit 0 and the empty `Cap-exempt:` commit, a hand edit outside `docs/` could still slip into that commit if the loop staged it in the gap; the block's pending-change guard covers everything up to its own run"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gap and the guard's reach at run time; does not establish that ignored files (not shown by `git status --porcelain`) are guarded, nor that staged `docs/` changes are refused (they are not, see Claim 16).
**Legibility-target:** for-orchestrator-synthesis

E2: block exits 0, a code file is then staged, `git commit --allow-empty` carries `a.txt`, and the block run on that commit exits 1, so only a re-run would catch it, which the text does not ask for (research line 81: "Option not taken: re-running the block on the record commit").

**Evidence:** `workflows/review-fix-loop.md:37,47`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63,81`, E2

---

## Claim 7: "A10, A11 and A13 ship open with author notes under exit condition 2 … they are in Residual risk above and in \"For the dev cycle\"."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:67`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cross-references in the iteration-3 paragraph at HEAD; does not judge whether the iteration-3 history itself is right (it was, at 4a15098f).
**Legibility-target:** for-author

81056794 removed the "For the dev cycle" bullet "Follow-up brief (rubric A10 and A13 …)" and replaced the Residual-risk bullet that named A13 ("Nor does the text say whether a failed send-back's merge commit stands (rubric A13)") with the gap bullet at line 63 (`git show 81056794`). At HEAD, A13 appears in neither section, and A10 is no longer in "For the dev cycle" (lines 90-92 hold only the step-7 sentence and A11). The paragraph reads as a present-tense pointer that no longer resolves; precise version: "…ship open … (iteration 4 then fixed A10 and A13; see below)".

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:54-63,67,90-92`, commit 81056794

---

## Claim 8: "A10: the loop now runs the block after its tests, so a code fix after a failed test, committed or not, makes it exit non-zero; the `Cap-exempt:` record goes in an empty commit made with nothing staged."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:81` (same claim in commit 75662ca2's body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a code fix outside `docs/`, committed (diff check) or uncommitted/untracked (status guard); does not establish that a failed test without any code fix stops the exemption — it does not: the block reads no test result, and E2's no-edit case exits 0, while the workflow (line 48) no longer mentions failed tests at all (the pre-75662ca2 parenthetical "a code fix after a failed test means the cap decision" was removed).
**Legibility-target:** for-orchestrator-synthesis

Committed fix: the block's last line `git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'` (`workflows/review-fix-loop.md:44`) fails; E1's run case asserts this ("a code edit after review exited 0", bats:188). Uncommitted fix: line 38's status guard fails ("an uncommitted code edit exited 0", bats:186). Both pass in E1.

**Evidence:** `workflows/review-fix-loop.md:37,44,47`, `test/skills/review-fix-discipline.bats:185-188`, E1, E2

---

## Claim 9: "A13: a merge or fix commit the block refuses stays on the branch, and the cap decision comes before the next pass."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow sentence; consistency with the gate is Claim 18.
**Legibility-target:** for-orchestrator-synthesis

Matches `workflows/review-fix-loop.md:47`: "the merge or fix commit stays on the branch and the cap decision comes before the next pass."

**Evidence:** `workflows/review-fix-loop.md:47`

---

## Claim 10: "A11 stays open: the owner's answer did not pick between the entry's [1] and [4]"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-400's options and answer in the archive; does not cover the research doc's own A11 table, which numbers its options [1]/[2] (lines 73-76), so "the entry" must be read as Q-400.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:11950`: "Q-400: [3]. Owner, verbatim: \"run another review/fix round…\""; the options table has "**[1] merge**" and "**[4] merge with the rubric's `Commit:` stamp also counted**".

**Evidence:** `docs/working/questions-archive.md:11948-11963`

---

## Claim 11: "The branch merged the default branch (747d6ddb) before the pass; the merge was clean."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers merge 7dc186a5's parents and conflict-free tree; "before the pass" holds for the iteration-4 review pass, not for the fix commit 75662ca2, which precedes the merge.
**Legibility-target:** for-orchestrator-synthesis

`git log` shows `7dc186a5 75662ca2 747d6ddb … Merge branch 'refs/heads/main'`; E5's merge-tree of the two parents exits 0 with tree `ee5f554c…`, equal to `7dc186a5^{tree}`, so the recorded merge is exactly the clean automatic merge.

**Evidence:** commit 7dc186a5, E5

---

## Claim 12: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass (after iteration 2)." (the Tests section)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:87`
**Type:** Behavioral / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at HEAD 81056794; does not cover the confine-tests probe line (not re-run).
**Legibility-target:** for-author

E1: `1..7`, all `ok`, so 7/7 still holds at HEAD. But 81056794 deleted the `## Tests` heading (diff: `-## Tests` / `+## Review iteration 4 (owner-granted, Q-400 [3])`), so at HEAD these two bullets sit under "Review iteration 4" after a blank double line (`rg -n Tests` on the doc finds no heading), and "(after iteration 2)" now reads as an iteration-4 result that was not stated. Precise version: restore `## Tests` above line 87 and date the count to iteration 4 (7/7 at 81056794).

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-88`, commit 81056794, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-r3/bats.txt`

---

## Claim 13: test case 5's four pins match the workflow text after hard-wrap collapsing

**Location:** `test/skills/review-fix-discipline.bats:609-620`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `grep -qF` strings against `flat "$LOOP"`; does not establish that the pins fail on any rewording that keeps these substrings.
**Legibility-target:** for-orchestrator-synthesis

The pins quote `workflows/review-fix-loop.md:30,32,47` verbatim (e.g. `'then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit'`), and the `'"'"'` splice yields `line's included`. E1 test 5: ok.

**Evidence:** `test/skills/review-fix-discipline.bats:558-561,609-620`, `workflows/review-fix-loop.md:30,32,47`, E1

---

## Claim 14: test case 6's step comments ("A gap fix under docs/, without merging main, after main moved code: exempt."; "A clean merge of main, then a conflict that lies only under docs/: exempt."; "Each of these leads to the cap decision."; "An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.")

**Location:** `test/skills/review-fix-discipline.bats:652-691`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each comment describes the git steps and assertion that follow it; does not establish that the docs-only conflict case also exercises a check right after the clean merge (the first `check` after `git merge -q --no-edit main` runs only after the docs conflict is resolved).
**Legibility-target:** for-orchestrator-synthesis

Line 653-655: main gets `m2` in m.txt, feat commits a `docs/x.md` edit, `check` wants 0. Lines 657-661: clean merge, then main edits `docs/x.md`, merge conflicts there, resolved `--ours`, `check` wants 0. Lines 663-684: uncommitted edit, committed edit, `stamp HEAD HEAD`, mismatched `Commit:`, staged code resolution with `MERGE_HEAD`, committed code resolution, modify/delete (main `git rm k.txt` after feat appended `k2`) kept — each wants non-zero. Line 689: `side=$(git commit-tree -p HEAD -m side …)` makes a child of HEAD, so it is not an ancestor of HEAD, as the comment says. E1 test 6: ok.

**Evidence:** `test/skills/review-fix-discipline.bats:631-695`, E1

---

## Claim 15: "[auto send-back](../skills/dev-cycle/SKILL.md#7-collect) … for a conflict with the default branch or a failure-pattern gap that `scripts/build-loop.sh --check` named"

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchor and the two refusal kinds at HEAD (after merge 7dc186a5); does not establish that the dev cycle's DISPATCHED limit and the review-iteration cap coincide.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:814` is `### 7. Collect` (slug `7-collect`). Lines 831-834: "**Auto send-back** (no owner entry). A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps (its `refuse` line reads `failure-pattern gaps` …) every one of which the loop can fix, goes straight back to its loop". The skill limits these to loop-fixable gaps; the workflow's "a gap that `--check` named" is the broader set but the exemption's block decides either way.

**Evidence:** `skills/dev-cycle/SKILL.md:814,831-841`

---

## Claim 16: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`."

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence as a necessary condition (block lines 7-10: ancestor check, merge-tree of `merge-base HEAD refs/heads/main` with `REVIEWED`, conflict path filter, tree diff outside `docs/`); does not establish sufficiency — exit 0 also needs no `MERGE_HEAD`, no pending change outside `docs/` (untracked included), and a hex `Loop closed at` sha equal to the `Commit:` stamp; staged or uncommitted `docs/` changes do not stop it (E2: "staged docs-only change: exit 0").
**Legibility-target:** for-orchestrator-synthesis

```bash
# workflows/review-fix-loop.md:41-44
git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1
out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")
printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1
git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'
```

"What the default branch brought in" is main as HEAD holds it (the merge base), matching research A2. E1 (two exempt shapes exit 0, nine refusals non-zero) and E2 confirm.

**Evidence:** `workflows/review-fix-loop.md:35-44,47`, E1, E2

---

## Claim 17: "on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged)" together with 75662ca2's "so it carries no code the block did not see"

**Location:** `workflows/review-fix-loop.md:47`; commit 75662ca2 body
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--allow-empty` guarantees; does not establish any check that "nothing staged" was true when the commit was made.
**Legibility-target:** for-author

The invariant holds only through the "nothing staged" condition, which git does not enforce: `--allow-empty` permits an empty commit but commits whatever the index holds (E2: the carrier commit's files are `a.txt`). Also, staged `docs/` changes pass the block (Claim 16), so a loop that obeys "nothing staged" must commit or unstage them first; the text does not say which. The commit body's "so it carries no code the block did not see" is right only conditionally; precise version: "…carries no code the block did not see, provided nothing is staged; nothing re-checks that." The research doc's Residual risk (line 63) does say this.

**Evidence:** `workflows/review-fix-loop.md:47`, commit 75662ca2, E2

---

## Claim 18: "On any other exit, a missing `Loop closed at` line's included, the merge or fix commit stays on the branch and the cap decision comes before the next pass." (consistency with the counter-carry paragraph and the Iteration-4 gate)

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers textual consistency within `workflows/review-fix-loop.md` at HEAD; does not establish how a loop actually sequences a failed send-back.
**Legibility-target:** for-author

Consistent with the counter-carry paragraph, which says a past-cap loop "writes the [cap decision] … before any further pass, unless the send-back exemption below applies" (`:30`). Tension with the gate: "When iteration 3 ends without an exit condition met, the loop is paused at the cap. **No further fix work, re-review, or test run may proceed** until a written decision is recorded" (`:88`, excerpt ends inside the gate section, which continues to `:114` — read). Under the new order the send-back pass commits the merge or fix and runs its tests before the block decides whether the exemption applies, so a refused send-back has already done a test run (and possibly fix work) with no decision recorded; the text keeps that commit but neither section says the pre-block merge/test step is itself allowed past the cap. Precise version: state that the merge or gap fix and its test run are allowed before the block, whatever its exit.

**Evidence:** `workflows/review-fix-loop.md:30,32,47,88-114`

---

## Claim 19: link "[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)" and "[cap decision](#iteration-4-cap-exceeded-decision-gate)"

**Location:** `workflows/review-fix-loop.md:30,32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the anchors resolve at HEAD; does not cover what Step 1 says about `Loop closed at` (research line 15 claims it writes the line; not re-read here).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:95` is `### Step 1: Determine scope` (slug `step-1-determine-scope`); `workflows/review-fix-loop.md` has `### Iteration 4: cap-exceeded decision gate` (slug `iteration-4-cap-exceeded-decision-gate`).

**Evidence:** `skills/code-review/SKILL.md:95`, `workflows/review-fix-loop.md:86`

---

## Claim 20: 81056794 "docs: iteration-4 records for A10 and A13 (research doc, rubric rows)"; 75662ca2 "Notes: the pins in test/skills/review-fix-discipline.bats follow the new wording."

**Location:** commits 81056794, 75662ca2
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files each commit touches and the pin update; does not cover side effects beyond the stated records (81056794 also deleted the `## Tests` heading, Claim 12).
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 81056794`: the rubric (A10, A13 rows) and the research doc only. 75662ca2 changes `workflows/review-fix-loop.md` (1 line) and two pins in the bats file to the new sentence; E1 test 5 passes.

**Evidence:** commits 75662ca2, 81056794, E1

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 7** (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:67`): iteration-3 paragraph points to A10/A13 in Residual risk and "For the dev cycle"; 81056794 removed them from both.

### Mostly Accurate
- **Claim 1** (`docs/reviews/code-review-rubric-…:30`): A10 is narrowed, not fixed; nothing re-runs the block on the carrier commit, and the gap is in Residual risk.
- **Claim 3** (`docs/reviews/code-review-rubric-…:83`): run case covers unset `RUBRIC` only, not empty.
- **Claim 12** (`docs/working/research-…:87`): 7/7 still holds, but the `## Tests` heading was deleted; restore it and date the count.
- **Claim 17** (`workflows/review-fix-loop.md:47`, 75662ca2 body): "no code the block did not see" rests on an unenforced "nothing staged"; staged `docs/` changes pass the block and the text does not say what to do with them.
- **Claim 18** (`workflows/review-fix-loop.md:47` vs `:88`): the pre-block merge/fix and test run on a refused send-back are not reconciled with the gate's "no further fix work … or test run".

### Unverifiable
(none)

## Goal-Alignment Note

The branch's goal is that a cap-hit branch sent back only to merge main or fix a failure-pattern gap skips the cap decision when its code is unchanged, and fails closed otherwise. The block and its run case meet that: every guard is load-bearing (E3), and the two exempt shapes pass while code edits, code conflicts, bad stamps and pending changes are refused (E1, E2). Iteration 4's reordering closes A13 in prose and narrows A10. Three things a reader acting on the text could still trip on, none a red: (1) a failed test with no code fix does not stop the exemption — the block reads no test result, and 75662ca2 removed the only sentence that mentioned failed tests, so the text now lets a pass with red tests record `Cap-exempt:` and proceed to Phase 2 (Claim 8 scope); (2) the carrier commit's "nothing staged" is unenforced (Claims 1, 17); (3) the pre-block merge and test run are not reconciled with the Iteration-4 gate's wording (Claim 18). The research doc has two record defects from 81056794 (lost `## Tests` heading, stale iteration-3 pointer; Claims 7, 12), which are 🟢-tier records under the rubric's record-finding rule unless they misstate a fact acted on.
