# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate (branch fix/auto-send-back-skips-cap-gate)
**Scope:** Submitted claims only (code-review Stage 2.5), against `workflows/review-fix-loop.md` and `test/skills/review-fix-discipline.bats` at 81056794; main 747d6ddb
**Checked:** 2026-12-02
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Commit: 81056794

Execution logs (scratch, outside the repo; the brief allows writing only this report):
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/run.oAHM/bats.txt`
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/c2.TX9D/claim2.txt`
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc-sub/c2.TX9D/claim2-residue-claim3.txt`

No hallucination-pattern log entry applies (no claim is Incorrect).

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

## Claims Requiring Attention

None are Incorrect, Stale, Mostly accurate or Unverifiable. One limit on a Verified claim:

- **Claim 11** (`workflows/review-fix-loop.md:35-44`): the wrong-rubric refusal depends on this branch carrying code changes outside `docs/`. A docs-only branch given another merged branch's rubric exits 0.
