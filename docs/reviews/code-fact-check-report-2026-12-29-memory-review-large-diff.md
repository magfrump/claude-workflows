**Commit:** 7794c8f7
**Replication:** k=3 (three identical runs; most severe verdict wins)

# Code Fact-Check Report (merged, pass 2)

**Scope:** `git diff main...HEAD` at 7794c8f7, and the branch's commit messages
**Checked:** 2026-12-29
**Merged summary:** 3 incorrect, 1 stale, 11 mostly accurate, 2 unverifiable; every other claim verified in each run that checked it. The evidence for each claim is in the three reports: `code-fact-check-report-r1-2026-12-29-memory-review-large-diff.md`, `-r2-` and `-r3-`.

## Claims Requiring Attention

### Run r1 (35 claims)

#### Incorrect
- **Claim 10** (`test/cc-memory.bats:61`): the "emptied, not replaced" test passes when the folder is replaced. Put each condition on its own line.
- **Claim 12** (`test/cc-memory.bats:255`): the "refuses the launch (exit 1)" test passes when Claude starts anyway. Same correction.
- **Claim 1** (`devcontainer-config/cc-isolated.sh:847-848`, `test/cc-memory.bats:119`): a FIFO named `.gitattributes` hangs the review instead of being discarded. On main too.

#### Stale
- None.

#### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-isolated.sh:890`): names a folder that may not exist, and does not say the rest is still in the tree.
- **Claim 9** (`devcontainer-config/cc-isolated.sh:1172`): after a half-finished discard, the next review shows kept memories as deletions.
- **Claim 13** (pre-mortem `:17`): no test for a failed discard after a symlink or special file (`cc-isolated.sh:914`).
- **Claim 21** (research `:61`): a signal, such as SIGPIPE on a closed stdout, can still end the launcher.
- **Claim 22** (research `:63-74`): add the FIFO hang and the closed-stdout path.
- **Claim 26** (research `:116`): read and folder-search permissions are added too.
- **Claim 32** (commit 1fe1614a): 141 is not certain just past the limit; the doc corrects it.
- **Claim 33** (commit 1fe1614a): the install probe never reaches the review; the later commit corrects it.

#### Unverifiable
- **Claim 35** (commit 1fe6d8e3): needs the filed host check in a real container.

**First pass's open rows.** The facts behind A9 (`ident`), A11 (change after showing), C4 and C5 still hold as described. A10 still holds too: keep commits the whole change after the notice. C1 still holds: the message names the whole tree. I did not re-measure C6, or re-check C7's claims about `awk` and shell variables.

**Not done.** `docs/reviews/hallucination-patterns.md` was not updated, because the worktree is read-only for this pass. No Incorrect verdict is an invented symbol or option, so none needs an entry, and none matches a logged pattern. No probe process is left running, and the worktree is clean.

### Run r2 (38 claims)

#### Incorrect
None.

#### Stale
None.

#### Mostly Accurate
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-large-diff.md:61-74`): "no step in it can end the launcher" misses one path. If stdout is a pipe whose reader has gone after the session, the review's `echo` ends the launcher in 141 before the scan, in old and new alike. Add it to the table and say "through errexit".
- **Claim 25** (`docs/working/research-2026-12-29-memory-review-large-diff.md:111`): the index is safe, but a `.gitattributes` written into the tree between the two diffs changes the text, so the notice's count can be off.
- **Claim 13** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): "a test for each step" is loose. No test fails the move itself, or `read-tree` inside the discard.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`): Ctrl-C during `find` or `add` discards the memory without asking; the row names only printing and the question.
- **Claim 8** (`devcontainer-config/cc-isolated.sh:913`): the message also appears when `find` was only interrupted, and it names the whole tree.
- **Claim 3** (`devcontainer-config/cc-isolated.sh:890`): when `mkdir` fails, the named folder does not exist; "anything it moved" would be exact.
- **Claim 10** (`devcontainer-config/cc-isolated.sh:1172`): after a half-finished discard, only what is left is reviewed again.
- **Claim 11** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:9`): a failed add or commit followed by a good discard returns 0.
- **Claim 27** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): owner read and folder-search permission are added too, not only write.
- **Claims 35 and 36** (commit 1fe1614a): "past that size" is too simple, and the install probe does not reach the review. Later text on the branch corrects both; no rewrite is needed.

#### Unverifiable
- **Claim 26** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): what a running container sees after a discard, before and after the fix. It needs the owed host check: change a memory, launch, answer discard, list `/claude-memory`.

**Acknowledged rubric rows.** A9 (ident) and C5 (1 GB) reproduce as described. A11 and C1 still hold by reading. C2 and C3 are fixed as stated, and C4 is still true. A10 rests on the notice giving the exact amount, which holds except in Claim 25's case. C6's timings and C7's two tool claims were not re-checked.

**Cleanup.** No probe process was left running, and the worktree has no changes. Scratch files stay in the fc2-r2 directory.

### Run r3 (33 claims)

#### Incorrect
None.

#### Stale
- **Claim 9** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:38`): "the fix commit" is now two commits. Name both, or the merge commit.

#### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-isolated.sh:890`): if `mkdir` fails, the message names a folder that does not exist. "Anything it moved is in" would hold.
- **Claim 6** (`devcontainer-config/cc-isolated.sh:1172`): after a discard that failed partway, the next launch reviews what is left. That can be nothing, or the kept memory shown as deleted.
- **Claim 10b** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`): Ctrl-C while git stages the tree discards the change; it is not left for the next launch.
- **Claim 17b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:61-63`): a stdout pipe whose reader has gone still kills the launcher before the scan, as on main. Add it to the table.
- **Claim 20** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): the kept copy gains read and folder-search permission too, not only write.
- **Claim 24** (`docs/working/research-2026-12-29-memory-review-large-diff.md:141`): no earlier keep is needed; `ident` hides text in the same change that adds it.
- **Claim 30** (commit 1fe1614a): the install probe runs the launcher but not the changed code. Commit 1fe6d8e3 already says so.

#### Unverifiable
- **Claim 8** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:18`): needs the orchestrator's token log.

## Escalations

Claims where the runs differ, taken at the most severe verdict:

| Claim | r1 | r2 | r3 | Merged |
|---|---|---|---|---|
| The test "discard: the mounted folder is emptied, not replaced" checks what its name says | Incorrect (mutant survives) | Verified | Verified | Incorrect |
| The test "a review that fails before the session refuses the launch (exit 1)" checks what its name says | Incorrect (mutant survives) | Verified | Verified | Incorrect |
| Special files make keep impossible and do not hang the review | Incorrect (FIFO named `.gitattributes`) | not checked with that name | not checked with that name | Incorrect |
| "`git revert` the fix commit" (plan) | not checked | not checked | Stale | Stale |
| "a test for each step" (pre-mortem) | Mostly accurate | Mostly accurate | Verified | Mostly accurate |
| `ident`: "the owner first has to keep" a line | Verified | Verified | Mostly accurate | Mostly accurate |

## Verdict stability

r1 found the three Incorrect claims by running the launcher with a line changed and seeing the tests still pass, and by trying a second file name. r2 and r3 read those tests against their names. No run contradicted another's evidence. All other claims have the same verdict in each run that checked them, or differ only in how the text was split into claims.
