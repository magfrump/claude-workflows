Commit: aeeb02ee

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries
**Scope:** two critic-submitted claims about `docs/working/research-2026-12-22-single-live-option-entries.md` at aeeb02ee, lines 212-220
**Checked:** 2026-12-21 (system clock, UTC-8)
**Total claims checked:** 2
**Summary:** 0 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Both commands work on every real case you asked about.
- **Claim 1** needs a qualifier: two conflict types are missed.
- **Claim 2** needs a correction: the six hashes given as the critic's stamps are the late commits themselves, not the rubric stamps.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Submitted Claims

## Claim 1: "with `--sparse`, the drafted merges command lists a file whose conflict was settled by keeping the branch's own side"

**Submitted by:** critic (name not given in the task)
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:215-217`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5, the drafted PATHS, six conflict shapes resolved to the branch's own side in scratch repos, and the real merge d6395450; does not establish rename or submodule conflicts, other git versions, or that a listed file went unreviewed.

The claim holds for d6395450 and for text conflicts. It fails for two shapes where git's automatic re-merge already leaves the branch's own content in the file, so there is no content difference for `--name-only` to print:
- a binary conflict
- a file the branch modified and main deleted

**The drafted text (doc :215-217):**
```
gives each one's changed lines, and `log --first-parent --merges --sparse --remerge-diff
--name-only --format= STAMP..TIP -- PATHS` lists files a merge resolved by hand; all three
with the Rules' `log.showSignature` pin.
```
(excerpt ends :217; the paragraph continues to :246, read)

**Real merge.** Command, with M=d63954508460d19dcf56bf94f77e174cae3d0c3d:

`git -c log.showSignature=false log --first-parent --merges --sparse --remerge-diff --name-only --format= $M^1..$M -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`

Output (`real.log`):
```
+ with --sparse
test/auto-approve-allowed-commands.bats
[exit 0]
+ without --sparse
[exit 0]
```
`git diff --name-only M^1 M` lists only `docs/reviews/` and `docs/working/` files. So the test file does equal the branch's own side, and doc line 304's "d6395450 is a real case" is right.

**Scratch repos.** The same command on STAMP..HEAD. Condensed from `claim1.log`; every run exited 0:

| Conflict, resolved to own side | With `--sparse` | Without |
|---|---|---|
| content | `f` | nothing |
| add/add | `f` | nothing |
| content, and the merge also brings in another file | `f` | `f` |
| branch deleted, main modified; deletion kept | `f` | nothing |
| **branch modified, main deleted; file kept** | **nothing** | nothing |
| **binary** | **nothing** | nothing |

A seventh control case, a merge with no conflict, listed nothing either way.

Verbatim for the two misses:
```
== ourmod_theirdel: CONFLICT (modify/delete): f deleted in main and modified in HEAD.  Version HEAD of f left in tree.
changed vs own side: []
with --sparse:
[exit 0]
...
== binary: CONFLICT (content): Merge conflict in f
changed vs own side: []
with --sparse:
[exit 0]
```
The patch form, `git show --remerge-diff` without `--name-only`, does report both (`extra.log`):
```
remerge CONFLICT (content): Merge conflict in f
remerge CONFLICT (modify/delete): f deleted in cb56884 (theirs) and modified in 42fb0dd (ours).  Version 42fb0dd (ours) of f left in tree.
```

**Precise version:** with `--sparse`, the command lists a file whose conflict was settled by keeping the branch's own side, except a binary conflict or a file the branch modified and main deleted.

**Provenance** (S = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/sub3`):

| Command | Ran in | Exit | Time (-08:00) |
|---|---|---|---|
| `timeout 60 bash claim1.sh` | S, with repos under S/r | 0 | 2026-12-21T17:19:31 |
| `timeout 60 bash real.sh` | the worktree | 0 | 2026-12-21T17:19:32 |
| `timeout 60 bash extra.sh` | S/r, then the worktree | 0 | 2026-12-21T17:19:49 |

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:215-217`, `docs/working/research-2026-12-22-single-live-option-entries.md:304`; captured output in S: `claim1.log`, `real.log`, `extra.log` (scripts beside them)

---

## Claim 2: "the drafted no-merges command lists the late commits the doc names for Q-450, Q-453, Q-462, Q-485, Q-488 and Q-490, run from each branch's rubric STAMP to its tip"

**Submitted by:** critic (name not given in the task)
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:213-214`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-merges command from each rubric's real `Commit:` stamp to the entry's tip for the six branches, plus the document-path run for Q-442, Q-466, Q-467 and Q-470; does not establish the other 16 entries in the doc's table, or that no review happened outside the rubrics.

Run from the real stamps, the command lists exactly the one expected late commit on all six branches. Two details of the submission are wrong:

1. **The hashes given as stamps are the late commits.** The drafted text says "STAMP is the `Commit:` line of the newest rubric the gate read" (doc :212-213). The rubrics carry different values, shown below. Run from the submitted hashes, the command prints nothing for all six. I can't tell whether the critic ran it from the wrong commits or the hashes were mislabelled when passed on.
2. **The doc itself names only two of the six commits.** They are 43d30b21 (:278, :280) and 6cfd5a3d (:271). The other four hashes appear in the entries, in `docs/working/questions.md` or `docs/working/questions-archive.md`. For those four the doc's table says only "last fix unreviewed" (Q-450, Q-485, Q-490) or "security fix unreviewed" (Q-453).

**Command:** `git -c log.showSignature=false log --first-parent --no-merges --format=%h STAMP..TIP -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`

Condensed from `claim2.log`; every run exited 0, and every stamp is an ancestor of its tip:

| Entry | Rubric `Commit:` | Tip | Output from the real stamp | Output from the submitted hash |
|---|---|---|---|---|
| Q-450 | fc38bad5 | 6b6eb518 | adc3f68e | nothing |
| Q-453 | 63b878a1 | 02428ccb | 0e48fbcd | nothing |
| Q-462 | 0f07c52a | 2461f5f8 | 43d30b21 | nothing |
| Q-485 | 1aa2088d | e6db2690 | aa7838c0 | nothing |
| Q-488 | 258c310c | 8386920a | 6cfd5a3d | nothing |
| Q-490 | f86c1569 | 86c22052 | 333e29d8 | nothing |

Verbatim for one branch; the other five have the same shape:
```
=== Q-488 rubric Commit: 258c310c (ancestor) tip 8386920a brief-given: 6cfd5a3d
+ no-merges 258c310c..8386920a -- PATHS
6cfd5a3d
[exit 0]
+ no-merges 6cfd5a3d..8386920a -- PATHS
[exit 0]
+ 6cfd5a3d: 6cfd5a3d fix(code-review): keep every --pr run off a brief's key; Step 1 cites the key
 2 files changed, 27 insertions(+), 15 deletions(-)
```
The drafted examples' line counts also match: 42 for 6cfd5a3d (27+15, doc :271) and 10 for 43d30b21 (5+5, doc :278).

**Document-rule runs, which the critic did not do.** With PATHS, the command lists nothing for all four. With the branch's research doc as the pathspec, it lists one commit each, which matches the table's "unreviewed (document)". Verbatim, `+ no-merges` header lines, bare hashes and exit lines omitted:
```
=== Q-442 rubric Commit: f70d17e1 (ancestor) tip 48baf40f brief-given: -
0f0ec889 docs(reviews): close the post-hoc review loop; brief done | 1 file changed, 8 insertions(+), 4 deletions(-)
=== Q-466 rubric Commit: 009ad132 (ancestor) tip 375a8177 brief-given: -
0851751c docs(research): final review pass fixes; re-runnable harness made safe | 1 file changed, 36 insertions(+), 24 deletions(-)
=== Q-467 rubric Commit: 293e1702 (ancestor) tip d4f9c9a9 brief-given: -
ca8b060c docs(research): address the final review pass of the mod-gap probe | 1 file changed, 21 insertions(+), 14 deletions(-)
=== Q-470 rubric Commit: 679c64bd (ancestor) tip 02b0d490 brief-given: -
f15383b2 docs(research): fix the third review pass's findings on the fix-drift replay | 1 file changed, 7 insertions(+), 7 deletions(-)
```
- Q-466's 36+24 matches the doc's "60 changed lines" (:102).
- Each of the four briefs asks for that research doc.
- Q-442's tip has two rubrics. I used the 2026-12-09 one, the newer.
- The merges command, run with PATHS on all ten ranges and with the research doc on these four, lists nothing.

**Precise version:** run from each rubric's `Commit:` stamp (fc38bad5, 63b878a1, 0f07c52a, 1aa2088d, 258c310c, f86c1569) to its tip, the command lists adc3f68e, 0e48fbcd, 43d30b21, aa7838c0, 6cfd5a3d and 333e29d8, the late commits named in the entries.

**Provenance:** `timeout 100 bash claim2.sh`, run in the worktree, exit 0, 2026-12-21T17:19:32-08:00. The document-path merges runs are in `extra.sh`, listed under Claim 1.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:212-220`, `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`, `docs/working/research-2026-12-22-single-live-option-entries.md:102`, `docs/working/research-2026-12-22-single-live-option-entries.md:271-280`; line 1 of each branch's rubric at its tip; captured output `claim2.log` and `extra.log` in S

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-22-single-live-option-entries.md:215-217`): the drafted text says the command "lists files a merge resolved by hand". It misses a binary conflict, and a file the branch modified and main deleted, when the branch's side is kept. A line reading "none" could hide either one.
- **Claim 2** (`docs/working/research-2026-12-22-single-live-option-entries.md:213-214`): the command and the doc text hold. Correct the critic's record: the six hashes are the output, not the stamps, and the doc names only two of them.

### Unverifiable
None.

---

I wrote nothing in any repo, and no process is left running. The logs are in the scratch dir, not under `docs/reviews/execution-logs/`; copy them if the review record should keep them.
