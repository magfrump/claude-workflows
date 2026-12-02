Commit: 81056794

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** branch diff `main...HEAD` (main = 747d6ddb, HEAD = 81056794), excluding `docs/reviews/` except the loop rubric's code claims; plus commit messages of 75662ca2 and 81056794. Iteration 4 of 4, replicate r1.
**Checked:** 2026-12-02
**Total claims checked:** 20
**Summary:** 16 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log: `docs/reviews/hallucination-patterns.md` read; no logged pattern concerns `git merge-tree`, `git status --porcelain`, `git commit --allow-empty` or bats helpers, so no claim below matches a prior pattern.

Execution provenance (all runs in this replicate; outputs saved outside the worktree because this review must write only its report file):
- E1: `timeout 300 bats test/skills/review-fix-discipline.bats`, cwd the worktree, exit 0, 2026-12-02T09:46:06Z, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/auto-send-back-iter4-r1-bats.txt` (1..7, all ok).
- E2: scenario script. The block was extracted from `workflows/review-fix-loop.md` with the bats file's own `sendback_block` awk into `.../factcheck-iter4-r1/block.sh`, then run against a scratch repo (`mktemp -d` under the scratch dir, `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1`, `GIT_DIR` unset). Exit 0, 2026-12-02T09:48:40Z, output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`.
- E3: mutant runs. Copies of the bats file, `test/hooks/hermetic-git.bash` and a sed-mutated `workflows/review-fix-loop.md` went into a scratch tree with the same layout, then `timeout 120 bats -f 'exits 0 only' test/skills/review-fix-discipline.bats` ran once per mutant (8 mutants, each bats exit 1). Output `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/mutants.txt`, started 2026-12-02 ~09:47Z.
- E4: `git diff --numstat main...HEAD -- ':(top)' ':(top,exclude)docs/'`, cwd the worktree, exit 0, 2026-12-02T09:49Z. Output inline below (90 and 18 added lines). Not saved to a file: it is two lines.

---

## Claim 1: "Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven named mutants (plus the `${RUBRIC:?}` line) against the run case at HEAD 81056794. It does not establish that other mutants fail the run case (for example, changing the `docs/` pathspec, or `tail -n +2` to `+1`).
**Legibility-target:** for-orchestrator-synthesis

E3 deleted each guard line of the block (`workflows/review-fix-loop.md:35-44` at HEAD, quoted in full under Claim 13) and, separately, swapped `"$(git merge-base HEAD refs/heads/main)"` for `refs/heads/main`. Every mutant failed the run case, each at the step written for it:
- MERGE_HEAD deleted: fails at `"a staged code resolution before the merge commit exited 0"`. The `--ours` resolution equals HEAD's `a.txt`, so `git status` is empty and MERGE_HEAD is the only guard that catches it.
- `git status --porcelain` deleted: fails at `"an uncommitted code edit exited 0"`.
- `case $REVIEWED` deleted: fails at `"a Loop closed at line naming HEAD exited 0"`.
- The `STAMP^{commit}` comparison deleted: fails at `"a Commit: line naming another commit than Loop closed at exited 0"`.
- `--is-ancestor` deleted: fails at `"a REVIEWED that is not an ancestor of HEAD exited 0"`.
- `tail -n +2` path filter deleted: fails at `"a modify/delete conflict kept by the loop exited 0"`.
- merge base replaced by `refs/heads/main`: fails at `"docs-only gap fix without a merge: exit $rc, want 0"`.
- `${RUBRIC:?}` deleted (an extra check): bats also exits 1.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `test/skills/review-fix-discipline.bats:131-217` (diff numbering; the run case), `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/mutants.txt`

---

## Claim 2: "one that runs the block (twelve outcomes, under the repo's `pin_hermetic_git` helper)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of asserted outcomes in the run case and its call to `pin_hermetic_git`. It does not establish what `pin_hermetic_git` isolates beyond what its name says (that file was not read in full).
**Legibility-target:** for-orchestrator-synthesis

The run case makes eleven `check; [ "$rc" ... ]` assertions: two want 0 (`"docs-only gap fix without a merge"`, `"docs-only conflict"`) and nine want non-zero (from `"an uncommitted code edit exited 0"` to `"a REVIEWED that is not an ancestor of HEAD exited 0"`). A twelfth outcome is the unset-RUBRIC step: `msg=$(env -u RUBRIC bash "$blk" 2>&1) && fail "the block ran with RUBRIC unset"`. That makes twelve. The helper call is `pin_hermetic_git` after `# An inherited GIT_DIR or global config would send the fixture's commits elsewhere.`, and the file has `load ../hooks/hermetic-git`.

**Evidence:** `test/skills/review-fix-discipline.bats:553`, `test/skills/review-fix-discipline.bats:631-695`

---

## Claim 3: "Size: the unit is 108 code lines (pr-prep step 1a)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:67`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the added-line count outside `docs/` at HEAD 81056794, which iteration 4 did not change (its fix is +3/-3). It does not establish how pr-prep step 1a counts deletions; this check summed added lines only, matching the stated figure.
**Legibility-target:** for-orchestrator-synthesis

E4 printed `90	0	test/skills/review-fix-discipline.bats` and `18	1	workflows/review-fix-loop.md`: 90 + 18 = 108.

**Evidence:** E4 (inline), `workflows/pr-prep.md:44`

---

## Claim 4: "Between the block's exit 0 and the empty `Cap-exempt:` commit, a hand edit outside `docs/` could still slip into that commit if the loop staged it in the gap; the block's pending-change guard covers everything up to its own run"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both halves: a code edit staged after an exit 0 lands in a `git commit --allow-empty` commit, and the guard catches uncommitted, committed and untracked code edits made before the run. It does not establish that anything later in the pipeline (the merge gate) re-checks that commit. The research doc says nothing does.
**Legibility-target:** for-orchestrator-synthesis

E2, `scenarios.txt`: `6 clean again: exit 0`, then `6b code staged after exit 0, --allow-empty commit files:` ` a.txt | 1 +`. A staged code edit rides into the "empty" record commit. Before the run, `2 uncommitted code fix after failed test: exit 1` and `4 untracked code file: exit 1`. The guard is `[ -z "$(git status --porcelain -- ':(top)' ':(top,exclude)docs/')" ] || exit 1` (`workflows/review-fix-loop.md:37`).

**Evidence:** `workflows/review-fix-loop.md:37`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`

---

## Claim 5: "A10: the loop now runs the block after its tests, so a code fix after a failed test, committed or not, makes it exit non-zero; the `Cap-exempt:` record goes in an empty commit made with nothing staged."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:81` (same claim in the 75662ca2 body; see Claim 18)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a code fix outside `docs/` that is left uncommitted (exit 1 via the status guard) or committed (exit 1 via the final `git diff --quiet`), with the block run after the fix. It does not establish what happens to a fix the loop makes after the block's exit 0 (Claim 4), or to a fix under `docs/`, which the block allows by design.
**Legibility-target:** for-orchestrator-synthesis

E2: `2 uncommitted code fix after failed test: exit 1`, `3 committed code fix: exit 1`. The committed case fails at the last line, `git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'` (`workflows/review-fix-loop.md:44`), because HEAD's code tree differs from the merge-tree reconstruction. The doc now orders the steps that way: "The loop commits the merge or the fix and runs its tests, then runs the block" (`workflows/review-fix-loop.md:47`). One edge (paraphrased, no quote available because it is an inference from the final diff line, not a run): a "fix" that leaves the code tree byte-identical to reviewed-plus-main still exits 0. That fix adds no unreviewed code.

**Evidence:** `workflows/review-fix-loop.md:37`, `workflows/review-fix-loop.md:44`, `workflows/review-fix-loop.md:47`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`

---

## Claim 6: "this loop's cap decision: `escalate`, with one more iteration granted (recorded in the fix commit's body as `Iteration 4 of 4`)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the header and of the `escalate` line in the 75662ca2 body. It does not establish that a question entry was filed for the escalation as the gate's `escalate` bullet requires; Q-400 itself serves as that entry.
**Legibility-target:** for-orchestrator-synthesis

The 75662ca2 body (`git log -1 --format=%B 75662ca2`) reads `Iteration 4 of 4.` and `Cap decision: escalate. The owner granted one more review/fix round`.

**Evidence:** commit 75662ca2 message

---

## Claim 7: "A11 stays open: the owner's answer did not pick between the entry's [1] and [4]"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-400's option labels and its answer. It does not establish whether the owner intended "[3]" to defer the A11 choice.
**Legibility-target:** for-orchestrator-synthesis

The archived Q-400 lists `**[1] merge**` (`docs/working/questions-archive.md:11958`) and `**[4] merge with the rubric's `Commit:` stamp also counted**` (`:11961`). Its answer line is `Q-400: [3]. Owner, verbatim: "run another review/fix round, if issues seem likely to remain, include them in the question."` (`:11950`). The research doc's own table numbers the options [1] and [2], but the bullet refers to the entry's numbering, which is [1] and [4].

**Evidence:** `docs/working/questions-archive.md:11950`, `docs/working/questions-archive.md:11958-11961`

---

## Claim 8: "The branch merged the default branch (747d6ddb) before the pass; the merge was clean."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers merge 7dc186a5's parents and the absence of conflicts. "Before the pass" means before this iteration-4 review pass. The merge comes after the fix commit 75662ca2, not before the fix.
**Legibility-target:** for-orchestrator-synthesis

`git log --first-parent` shows `7dc186a5 75662ca2 747d6ddb ... Merge branch 'refs/heads/main' into fix/auto-send-back-skips-cap-gate`. `git show --remerge-diff --format= 7dc186a5` printed nothing, so no conflict was resolved by hand.

**Evidence:** commit 7dc186a5 (`git show --remerge-diff`, run 2026-12-02 ~09:49Z in the worktree, empty output)

---

## Claim 9: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass (after iteration 2)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:87`
**Type:** Behavioral / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite's result at HEAD 81056794 (7/7) and the section structure of the research doc. It does not establish the hermeticity-lint result mentioned in the next bullet.
**Legibility-target:** for-author

The count still holds: E1 printed `1..7` with all seven `ok`. But 81056794 replaced the `## Tests` heading with `## Review iteration 4 (owner-granted, Q-400 [3])` and did not re-add it. Its diff shows `-## Tests` / `+## Review iteration 4 ...`. So this bullet and the confine-tests bullet now sit under the iteration-4 section, after two blank lines, with no heading. A reader sees "7/7 pass (after iteration 2)" as an iteration-4 result carrying an iteration-2 stamp. The precise version restores `## Tests` above the two bullets and updates the stamp to "at 81056794 (iteration 4)".

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-88`, commit 81056794 diff, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/auto-send-back-iter4-r1-bats.txt`

---

## Claim 10: "The dev-cycle skill's step 7 'Auto send-back' could gain one sentence ... Not edited here"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:92`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the absence of any exemption sentence in `skills/dev-cycle/SKILL.md` at HEAD. It does not establish that the one-decision-entries branch owns the skill.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased, no quote available because the claim is about absent text: `grep -n -i 'cap-exempt\|send-back exemption\|unchanged code diff' skills/dev-cycle/SKILL.md` returns no match. The branch diff (`git diff main...HEAD`) does not touch `skills/dev-cycle/SKILL.md`.

**Evidence:** `skills/dev-cycle/SKILL.md:831-849`

---

## Claim 11: test case 5's pins match the doc's text after `flat`

**Location:** `test/skills/review-fix-discipline.bats:609-620`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `grep -qF` pins against `flat "$LOOP"` at HEAD. It does not establish that the pins would fail on every meaningful rewording (they are fixed strings).
**Legibility-target:** for-orchestrator-synthesis

E1: `ok 5 an auto send-back with an unchanged code diff skips the cap decision`. A static read agrees. The pin `'then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit'` matches `workflows/review-fix-loop.md:47` (`... and runs its tests, then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged)`). The pin `'On any other exit, a missing `Loop closed at` line'"'"'s included, the merge or fix commit stays on the branch and the cap decision comes before the next pass.'` matches the paragraph's last sentence verbatim.

**Evidence:** `test/skills/review-fix-discipline.bats:609-620`, `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:32`, `workflows/review-fix-loop.md:47`, E1 output file

---

## Claim 12: the run case's comments describe what each step does ("A gap fix under docs/, without merging main, after main moved code: exempt."; "A clean merge of main, then a conflict that lies only under docs/: exempt."; "Each of these leads to the cap decision."; "An empty commit with HEAD's tree that no branch holds: same code, not an ancestor."; and `sendback_block`'s "The bash block under the send-back paragraph (up to the next heading)")

**Location:** `test/skills/review-fix-discipline.bats:622-695`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against the commands that follow it, read to the end of the test (`:695`). It does not establish that the clean merge before the docs conflict is checked on its own; no `check` runs between `git merge -q --no-edit main` and the docs conflict.
**Legibility-target:** for-orchestrator-synthesis

- Gap-fix step: main gets `printf 'm2\n' >> m.txt` (code), then feat commits only `docs/x.md`. The check wants 0. This matches the comment.
- Docs-conflict step: `git merge -q --no-edit main` (clean), then main edits `docs/x.md`, the merge conflicts, and `git checkout -q --ours docs/x.md` resolves it. The check wants 0. This matches.
- "Each of these leads to the cap decision": all nine later checks assert `[ "$rc" -ne 0 ]`.
- Side-commit step: `side=$(git commit-tree -p HEAD -m side "$(git rev-parse 'HEAD^{tree}')")` makes a commit whose parent is HEAD and whose tree is HEAD's tree. No ref points at it, and it is not an ancestor of HEAD. The comment is accurate.
- `sendback_block`'s awk turns on at the paragraph's first sentence, exits at a line starting `#` or at the closing fence, and prints only fenced lines. That matches "up to the next heading".

E3's per-mutant failures (Claim 1) confirm that each labelled step tests the guard its message names.

**Evidence:** `test/skills/review-fix-discipline.bats:622-695`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/mutants.txt`

---

## Claim 13: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`."

**Location:** `workflows/review-fix-loop.md:47` (HEAD file line; diff-hunk position `:248` in the shared diff)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "exit 0 ⇒ property" direction: the last line compares HEAD's tree outside `docs/` with the merge-tree of `REVIEWED` and the main HEAD holds, and the path filter refuses any conflicted path outside `docs/`. It does not establish the converse. The block also refuses runs where the property holds: a pending merge, an untracked or uncommitted file outside `docs/`, a `Commit:` stamp that names another commit, a doubled `Loop closed at` line (all fail closed; the research doc's Residual risk names them). It also does not establish behavior for rename or directory/file conflicts that cross the `docs/` boundary.
**Legibility-target:** for-orchestrator-synthesis

The block, in full:

```bash
# workflows/review-fix-loop.md:35-44
: "${RUBRIC:?set RUBRIC to the loop rubric path}"
git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1   # the committed tip only:
[ -z "$(git status --porcelain -- ':(top)' ':(top,exclude)docs/')" ] || exit 1   # no merge or code edit pending
REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4); STAMP=$(grep '^Commit: ' "$RUBRIC" | cut -d' ' -f2)
case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac   # a sha, never a ref such as HEAD
[ "$(git rev-parse -q --verify "$REVIEWED^{commit}")" = "$(git rev-parse -q --verify "$STAMP^{commit}")" ] || exit 1
git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1
out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")
printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1
git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'
```

With git 2.39.5, `merge-tree --name-only --no-messages` prints the tree id first. E2's last line is `3b7210501092c7fbc1a8ae564b51f70594162692$`, a tree id with nothing after it on a clean merge. On a conflict, the conflicted paths follow on later lines, so `tail -n +2` reads exactly those paths and `head -n 1` the tree. E2 run 1 (`merge committed (want 0): exit 0`) and the run case's two exit-0 outcomes confirm that the property gives exit 0. The bats code-conflict and modify/delete cases confirm that a code conflict gives non-zero.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`, E1 output file

---

## Claim 14: "The loop commits the merge or the fix and runs its tests, then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged)"

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim that the record commit carries no code the block did not see, provided "nothing staged" holds. `--allow-empty` with an empty index produces a commit whose tree is HEAD's tree, and HEAD is what the block checked. It does not establish that `--allow-empty` guarantees this by itself: it commits whatever is staged (Claim 4). Staged `docs/` changes are allowed by the guard and would ride into the record commit; they are docs, not code.
**Legibility-target:** for-orchestrator-synthesis

E2: `6c nothing staged, --allow-empty commit files:` followed by no files, so the record commit adds nothing. `5 staged docs-only change: exit 0` and `5b record commit files: docs/x.md | 1 +` show that the guard's `':(top,exclude)docs/'` pathspec lets staged docs edits through to the record commit. `6b` shows a code edit staged after the run lands too. The doc's "nothing staged" parenthetical is therefore the load-bearing condition, and `--allow-empty` is not.

**Evidence:** `workflows/review-fix-loop.md:37`, `workflows/review-fix-loop.md:47`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`

---

## Claim 15a: "On any other exit, a missing `Loop closed at` line's included, the merge or fix commit stays on the branch and the cap decision comes before the next pass." (consistency with the counter-carry paragraph)

**Location:** `workflows/review-fix-loop.md:47`, `workflows/review-fix-loop.md:30`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sentence's agreement with the counter-carry rule's "before any further pass, unless the send-back exemption below applies". It does not establish how a loop counts the failed send-back pass against the cap, because neither paragraph says.
**Legibility-target:** for-author

The outcome agrees: the cap decision precedes the next pass. The ordering leaves a gap, though. The counter-carry rule says a past-cap loop `writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass, unless the send-back exemption below applies` (`:30`). The exemption paragraph calls the merge/fix step itself `the pass that merges the default branch in or fixes the gap` (`:32`). Whether the exemption applies is known only after that pass has merged or fixed, committed and run tests (`:47`). So on a non-zero exit, a "further pass" has already run without a cap decision. Read literally, that contradicts `:30`. The `:47` sentence then rules only on the *next* pass. A reader following the rule gets the right outcome, but the counter-carry sentence would be precise if it read along the lines of "before any further pass other than a send-back pass the exemption below may cover".

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:32`, `workflows/review-fix-loop.md:47`

---

## Claim 15b: the same sentence's consistency with § Iteration 4: cap-exceeded decision gate

**Location:** `workflows/review-fix-loop.md:47`, `workflows/review-fix-loop.md:86-106`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the gate's trigger and options against a refused send-back. It does not establish that the gate's "No further fix work, re-review, or test run may proceed" bar is meant to bind a branch that already exited ready. Literally it binds only a loop whose iteration 3 ended without an exit condition, so the send-back's pre-block merge, fix and test run fall outside it.
**Legibility-target:** for-orchestrator-synthesis

The gate opens `When iteration 3 ends without an exit condition met, the loop is paused at the cap. **No further fix work, re-review, or test run may proceed** until a written decision is recorded selecting one of:` (`:88`, read to `:106`). A ready branch sent back has met an exit condition, so the counter-carry rule (`:30`), not this trigger, sends it to the cap decision. The gate's link anchor is the decision's form. `escalate`, `split` and `abandon` each work with a merge or fix commit that "stays on the branch": `abandon` reverts or shelves the change, and `split` repurposes the branch. Nothing in `:86-106` requires removing the commit.

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:86-106`

---

## Claim 16: the exemption paragraph's links and its account of dev-cycle step 7 ("[auto send-back](../skills/dev-cycle/SKILL.md#7-collect) for a conflict with the default branch or a failure-pattern gap that `scripts/build-loop.sh --check` named"; "[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)")

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both targets exist, the GitHub-style slugs of their headings, and the two refusal kinds step 7 names at HEAD (after merge 7dc186a5). It does not establish step 7's further conditions (every gap loop-fixable, DISPATCHED under 3), which the paragraph leaves to the link.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:814` is `### 7. Collect`, slug `7-collect`. `skills/code-review/SKILL.md:95` is `### Step 1: Determine scope`, slug `step-1-determine-scope`. Step 7 at HEAD reads `A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps (its `refuse` line reads `failure-pattern gaps` ...) every one of which the loop can fix, goes straight back to its loop` (`skills/dev-cycle/SKILL.md:831-834`). Those refusal lines come from `check_line()` in `scripts/build-loop.sh`: `echo "refuse $a: $br conflicts with the default branch${tree:+ ($tree)}"` (`:1767`) and `fv="refuse $a: ${#FP_GAPS[@]} failure-pattern gaps on $br (gap lines follow)"` (`:1793`). `--check` is "the gate (D7)" (`scripts/build-loop.sh:341`), and it calls `check_line "$a"` (`:2996`). The paragraph's singular "a failure-pattern gap" is looser than step 7's "every one of which the loop can fix", but it describes the trigger by link (S3, one source per rule).

**Evidence:** `skills/dev-cycle/SKILL.md:814`, `skills/dev-cycle/SKILL.md:831-849`, `skills/code-review/SKILL.md:95`, `scripts/build-loop.sh:341`, `scripts/build-loop.sh:1750-1793`, `scripts/build-loop.sh:2996`

---

## Claim 17: rubric rows A10 and A13, Status "Fixed in the iteration-4 fix commit (75662ca2)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30`, `:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether 75662ca2's text and order remove each row's stated mechanism. It does not establish that a gate-side recheck exists; none does.
**Legibility-target:** for-author

A13 (`The text does not say whether a send-back's merge or fix commit stands when the block then fails, or which commit carries `Cap-exempt:``): fixed. `:47` now says the commit "stays on the branch", and the record goes in "an empty commit".

A10's mechanism is narrowed, not removed: `nothing re-runs the block on it, so a code fix bundled into it ... skips the cap decision unless the loop follows the paragraph's parenthetical`. The scenario it names, a fix after a failed test, is now caught (E2 runs 2 and 3, exit 1). A code edit staged after the block's exit 0 still rides into the `--allow-empty` commit (E2 `6b`), guarded only by the "nothing staged" parenthetical. The research doc's Residual risk (`:63`) records that remainder. The precise status is "Fixed for edits before the block's run; the post-run gap is in Residual risk".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30`, `:33`, `workflows/review-fix-loop.md:47`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`

---

## Claim 18: 75662ca2 body: "A10: the block now runs after the tests, so a code fix after a failed test (committed or not) makes it exit non-zero; the Cap-exempt record goes in an empty commit with nothing staged, so it carries no code the block did not see."

**Location:** commit 75662ca2 message
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order and the record-commit claim. The first half is Verified, as in Claim 5. It does not establish an enforcement of "nothing staged"; nothing checks it.
**Legibility-target:** for-author

The first half holds (E2 runs 2 and 3, exit 1). The conclusion "so it carries no code the block did not see" holds only while nothing is staged between the block's run and the commit. `git commit --allow-empty` commits whatever is staged: E2 `6b` committed ` a.txt | 1 +`. The message presents "with nothing staged" as the mechanism that guarantees the property, but it is a step the loop must follow, not something the command enforces. The research doc's Residual risk bullet (`:63`) says so, and the commit message does not. The precise version is "...in an empty commit made with nothing staged; a code edit staged after the block's run would still ride in (Residual risk)".

**Evidence:** commit 75662ca2 message, `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/factcheck-iter4-r1/scenarios.txt`

---

## Claim 19: 75662ca2 body: "Iteration 4 of 4. Cap decision: escalate. The owner granted one more review/fix round (Q-400 [3], verbatim: \"run another review/fix round, if issues seem likely to remain, include them in the question.\")" and "Notes: the pins in test/skills/review-fix-discipline.bats follow the new wording." and "A13: a merge or fix commit the block refuses stays on the branch, and the cap decision comes before the next pass."

**Location:** commit 75662ca2 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the verbatim quote against the archive, the pins passing at HEAD, and the doc text for A13. It does not establish the ordering gap in Claim 15a, which this message does not address.
**Legibility-target:** for-orchestrator-synthesis

The quote matches `docs/working/questions-archive.md:11950`: `Q-400: [3]. Owner, verbatim: "run another review/fix round, if issues seem likely to remain, include them in the question."` 75662ca2 touches `test/skills/review-fix-discipline.bats | 4 ++--` and `workflows/review-fix-loop.md | 2 +-`, and E1's case 5 passes. The A13 sentence matches `workflows/review-fix-loop.md:47`.

**Evidence:** commit 75662ca2 (`git show --stat`), `docs/working/questions-archive.md:11950`, E1 output file

---

## Claim 20: 81056794 subject: "docs: iteration-4 records for A10 and A13 (research doc, rubric rows)"

**Location:** commit 81056794 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files touched and the A10 and A13 content. It does not cover the unannounced removal of the `## Tests` heading in the same commit (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 81056794` lists `...ew-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md | 4 ++--` and `.../research-2026-12-01-auto-send-back-skips-cap-gate.md | 12 +++++++++---`. The research-doc hunks rewrite the A10 Residual-risk bullet, add the iteration-4 section and drop the follow-up-brief bullet.

**Evidence:** commit 81056794 (`git show 81056794`)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:87`): 7/7 still holds at HEAD, but 81056794 removed the `## Tests` heading. The test bullets now sit headless under "Review iteration 4" with an "(after iteration 2)" stamp. Restore the heading and restamp.
- **Claim 15a** (`workflows/review-fix-loop.md:30`, `:47`): the counter-carry rule says the cap decision comes "before any further pass, unless the exemption applies". A send-back pass that the block then refuses has already merged, fixed and tested before any decision. Say the send-back pass itself is the exception.
- **Claim 17** (rubric A10 row): "Fixed" covers edits before the block's run. A code edit staged after exit 0 still rides into the `--allow-empty` record commit, as the research doc's Residual risk says. The status could name that remainder.
- **Claim 18** (75662ca2 body): "with nothing staged, so it carries no code the block did not see" presents an unenforced step as a guarantee. `--allow-empty` commits whatever is staged.

### Unverifiable
(none)

---

## Goal-Alignment Note

The branch's goal is to let a send-back at the cap skip the cap decision only when the code outside `docs/` is the reviewed tip plus main, decided by a tested block. That goal holds at HEAD 81056794:
- The block refuses every code-changing scenario tried: uncommitted, committed and untracked code edits, a staged resolution during a merge, code and modify/delete conflicts, and ref-named, mismatched or non-ancestor shas.
- It admits the two exempt shapes.
- All 8 guard mutants fail the run case.
- The suite is 7/7.

Iteration 4's reorder (tests, then block, then an empty record commit) closes A10's named scenario and A13's ambiguity. What remains is wording and record precision, not a correctness gap:
- The post-run staging gap (Claims 4, 17, 18) is acknowledged in Residual risk but is stated as a guarantee in the 75662ca2 message.
- The counter-carry sentence doesn't name the send-back pass as running before the decision (Claim 15a).
- A lost `## Tests` heading in the research doc (Claim 9).

None of these would mislead a loop into exempting unreviewed code. All are for-author, minor.
