# Plan: the memory review finishes on a long change

- **Goal**: However much Claude's saved memory changed, the launcher finishes its memory review, says when it showed only part of the change, and after a session reaches the exit scan.
- **Project state**: This branch fixes `memory_review` and its two calls in `main` · follow-up to the build of 2026-12-29 that found it · not blocked (cite: docs/working/briefs/2026-12-29-memory-review-large-diff.md)
- **Task status**: complete (built, tested and reviewed in three passes)

Research: [research-2026-12-29-memory-review-large-diff.md](research-2026-12-29-memory-review-large-diff.md)

**Approach**: Count the shown text first, show the first 200,000 bytes, and read the rest to nowhere so the pipe ends normally. Each step of the review that fails returns non-zero, and `main` handles that status at both calls.

**Steps** (order: `1 → 2`)

1. Tests in `test/cc-memory.bats` that fail on the old code. ~230 lines.
2. The fix in `devcontainer-config/cc-isolated.sh`: about 20 lines changed, 2 lines of growth. The review passes added the changes to `memory_discard` and the earlier check for special files. The file is over 500 lines already; constraint S8 (no growth of the largest files, `docs/constraints.md`) is why the growth is capped.

**Estimated context cost**: Research ~60k, Implementation ~20k, Review ~100k.

**Actual context cost (post-implementation)**: Research and implementation not measured. Review went past its estimate: about 450k in the first pass's four agents, about 850k in the second pass's six and about 980k in the third's seven.

**Test specification**

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| Long change, both modes, three answers | ends as for a short one, status 0 | unit, own shell with errexit on | status and the end of the output |
| Exactly 200,000 bytes, then one more | no notice; then "the last 1 of its 200001 bytes" | unit | the failing match |
| Folder that cannot be listed | discarded even on keep, status 0 | unit | status and the end of the output |
| `main`, long change, three answers | the scan runs last | integration, container steps stubbed | the answer and status |
| `main`, each failing step | the launcher says so, the scan runs, the memory stays | integration | the broken step, status, output |
| Discard | the mounted folder stays the same folder, is emptied and gets the kept memory back; git does not write in it; a failure names where the files went | unit | status and folder contents |
| A FIFO, also as `.gitattributes` | discarded, no hang | unit, under `timeout` | status and output |
| `main`, failure before the session | no session, an ERROR line with the store's path | integration | the failing match |

**Failure modes considered**: `/pre-mortem` fired because the plan changes an enforcement file: [pre-mortem-2026-12-29-memory-review-large-diff.md](../reviews/pre-mortem-2026-12-29-memory-review-large-diff.md). `/architecture-review`: not triggered; one module.

**Risks**: errexit is off inside the review from now on, so a step added later without its own return would be ignored. A single file over about 1 GB is past what git can diff, so its review still does not finish.

## Rollback

`git revert -m 1` the merge commit on `main`, then re-run `devcontainer-config/install.sh` on the host and bless the config. Kept and discarded memory stays valid: the store's layout does not change.
