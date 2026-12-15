Commit: 258c310c

# Performance Review: fix/critic-report-names, final confirming pass

**Scope:** full branch, `git diff main...HEAD -- . ':!docs/reviews'` (merge base e832cdb4, HEAD 258c310c); commits 4fc5f9ac, 40b5fa1d, 7a86f525 under review
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check (k=3), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (73 claims; summary in the shared review block); pass-1 report (`git show 435b9d65:docs/reviews/performance-review-2026-12-15-critic-report-names.md`); pass-2 report (this file at 258c310c); pass-2 rubric rows A1, C3, C11, C13, C14, C20

## Data Flow and Hot Paths

The branch changes no runtime code. It changes skill prose (`skills/code-review/SKILL.md`, `references/rubric.md`), a research doc, three test comments, one existing bats file and one new bats file (`test/skills/code-review-report-names.bats`). Commit 7a86f525, the one change since pass 2, adds a "no `--pr`" condition to the brief route, defines "in a build loop", adds the detached-HEAD worked example, and adds two `grep`s to bats case 8. The cost surfaces are the same three as in passes 1 and 2:

1. **Agent time per code-review run (hot for agent cost).** The key decides which rubric Step 1 reads (`SKILL.md:112-128`). Step 1 sets a loop pass's scope to `<sha>..HEAD` or to the whole branch. The once-per-loop short-circuit bound reads the same file (`SKILL.md:752-762`). Every critic and fact-check agent pays for the scope it is given.
2. **Gate reader (cold, once per merge decision or digest; not changed here).** `rubric_lines` groups dated rubrics by `^code-review-rubric-(DATE)-(.+)\.md$`. All key forms keep a `-` after the date (resolved in pass 2, rubric row A1).
3. **Test-suite wall time (cold per run, runs often).** The new bats file has 8 cases. Case 6 builds 572 names, using 440 `$(branch_key …)` substitutions. Case 7 runs 88 `bash -c 'source …dev-cycle-read.sh'` forks of the 1,486-line gate lib. Case 8 runs 5 keys plus three `grep`s.

Data sizes, counted on the worktree with `ls`/`wc -c`: `docs/reviews/` holds 2,187 files. `docs/working/briefs/` holds 7 open briefs, all with a `Branch:` line, plus `closed/`. `SKILL.md` is 107,957 bytes at e832cdb4 and 110,374 bytes at HEAD (+2,417, +2.2%, roughly 600 tokens). `references/rubric.md` is 44,005 bytes before and 44,255 after (+250).

Measurements were taken on a `git archive 258c310c` copy in this reviewer's scratch directory, on 2026-12-15, on a 16-core host, with wall time from `date +%s%N`. **The host was loaded: load average 11–13 throughout, against 0.5–1.2 in pass 2**, so these numbers are not comparable one-for-one with pass 2's:

| What | Pass 2 (40b5fa1d, load ~1) | Final (258c310c, load ~11-13) |
|---|---|---|
| Whole bats file | 1,681 / 1,703 ms (8 ok) | 2,650 / 2,687 / 2,842 / 2,868 ms (8 ok); two first runs during a load spike took 6,506 and 7,597 ms |
| `never collide` case alone | 873 / 982 ms | 1,104 ms |
| `own-file` case alone | 642 / 648 ms | 1,053 ms |
| `dated-rubric pattern` case alone | 93 / 100 ms | 147 ms |
| `code-review-factcheck-replication.bats` (19 ok) | — | 766 ms |

## Findings

#### F1. A mis-derived key still drops the loop-pass range, and it also lifts the short-circuit bound (residual of pass-1 F1 / rubric C20)

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:112-128`, `skills/code-review/SKILL.md:756-760`, `docs/working/research-2026-12-15-critic-report-names.md:176`
**Move:** Find the work that moved to the wrong place (the incremental range is lost and the whole branch is reviewed again)
**Classification:** Macro (review scope grows with branch size) / Hot path for agent cost (every `--loop-pass` run). Set below the matrix default because it needs an agent error, and 40b5fa1d already removed the most likely one.
**Confidence:** Low
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Evidence (`SKILL.md:756-760`):

```
   The run still implies `--no-gate` and k=1. If no canonical rubric exists yet, or the newest one is closed (`Loop closed at`; the first
   pass of a loop), there is no marker, so the short-circuit is allowed. If rubrics for this
   branch exist but none has the canonical name, or HEAD is detached, the loop's history cannot
   be read, so do not short-circuit. When the loop's rubric is a new day's file (outside a build loop), the pass that
```

(excerpt: step 6 runs `:752-762` and ends with the carry-forward rule for a new day's file)

and (`research-2026-12-15-critic-report-names.md:176`):

```
- **Agents derive the key from prose** (performance F1): a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall. If it shows up in loop records (a loop pass whose plan summary says full scope while a rubric with the key exists), a small key helper with a call site in Step 1 would be the fix (S4).
```

The mechanism is the one passes 1 and 2 described, and it was acknowledged as C20. The final fact-check adds one thing (claim 36, Mostly accurate). A pass that misspells the key sees "no canonical rubric exists yet". That pass loses its `<sha>..HEAD` range, which costs agent time in proportion to the branch, as recorded. It also passes the once-per-loop short-circuit check, because the marker lives in a file it did not find. So the cost does not only rise. A loop that keeps misspelling the key can also skip Stage 2 on more than one pass, which saves critic time and loses recall. That is the opposite of what line 176 says ("loses no recall"). The recall effect belongs to the fact-check and architecture lanes. For this lane, the point is that the direction of the cost depends on the error, so a full-scope signal in loop records alone does not show the residual. 7a86f525 changed neither of these lines.

**Recommendation:** No code change for this branch. Optionally, reword research doc :176 to "…falls back to full-branch scope and is not bound by the once-per-loop short-circuit". Then the revisit trigger also watches for a second short-circuit in one loop.

#### F2. Test time: 7a86f525 adds two sub-millisecond `grep`s; the C13 trims are still optional and untaken

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:112-133`, `:138-153`, `:162-176`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per iteration) / Cold path (test suite)
**Confidence:** Medium (the measurements were taken under load ~11–13, see Data Flow)
**Baseline:** whole bats file 1,681–1,703 ms at 40b5fa1d (pass-2 report, load ~1); 2,650–2,868 ms at 258c310c under load ~11–13, measured by this reviewer on 2026-12-15
**Legibility-target:** for-orchestrator-synthesis

Evidence (`:166-169`):

```
  output_locations | grep -qF -- '(`2026-12-15-_.pr42`)' \
    || fail "Output Locations' --pr example is not 2026-12-15-_.pr42"
  output_locations | grep -qF -- '`.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`)' \
    || fail "Output Locations' detached-HEAD example is not 2026-12-15-_.a1b2c3d"
```

(excerpt: case 8 runs `:162-176`)

and (`:144-145`):

```
      run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \
        "docs/reviews/$(review_name "$k" "$l" "$stem")" "$stem"
```

(excerpt: case 7 runs `:138-153`, two such `run` calls per kind and label)

Since pass 2, the only test-side change is case 8's second `output_locations | grep`. Each call pipes the 110 KB skill through one `sed` and one `grep`. Case 8 as a whole measured 147 ms under load, close to the bats floor for one case. The file's overall rise from about 1.7 s to about 2.7 s matches the host load, which was ten times pass 2's, and not the diff. The case-level ratios (collide 1.1 s, own-file 1.05 s) rose by about the same factor as the bats floor. A quiet-host rerun would confirm this. The two slow cases are still pass-1 F2 and F3 (rubric C13): 440 substitutions under bats's trap, and 88 fork+source calls of the gate lib. Together they are about 90% of the file's time. Sourcing `LIB` once in the test shell and calling `ownfile` directly would bring case 7 to a few ms. Pass 1 measured 88 calls after one source at 6–7 ms.

**Recommendation:** None for this branch. C13 can stay at its rubric disposition (optional, green). If the suite's wall time matters later, take the case-7 trim first, because it is the larger and simpler one.

## Endorsements

- For build loops, this branch turns on the loop-pass range and the once-per-loop bound. A loop's rubric is now `code-review-rubric-<stem>.md`, one file for the loop's whole life. Step 1 (`SKILL.md:112-116`) and short-circuit step 6 (`:752-756`) therefore find it, so loop passes after the first should run at `<sha>..HEAD`. Per research doc :32, every loop pass before this branch fell back to full-branch scope. Decision log 63's full k=3 final pass bounds the recall cost (rubric C11). This is the largest agent-time saving in the diff. `[unverified — submitted as claim]`
- 7a86f525's "and the run has no `--pr`" condition (`SKILL.md:1300-1301`) keeps a `--pr` review of a brief's branch on its own `.pr<N>` key. That review therefore never reads or rewrites the loop's rubric stamp, and cannot hand the loop a range it did not record. Fact-check escalation E2 notes that no test pins this condition. `[unverified — submitted as claim]`
- In-flight build loops pay no transition cost for the rubric. Per research doc :23, loops already named their rubric `code-review-rubric-<STEM>.md`, which is the new loop key, so Step 1 keeps finding an in-flight loop's rubric after merge. The one-time full-branch pass applies only to non-loop review-fix loops that started before the merge on an old `<date>-<slug>` rubric. `[unverified — submitted as claim]`
- `rubric_lines` builds its candidate set only from a merge's changed paths, so its cost scales with the merge and not with the 2,187 files in `docs/reviews/`. `ownfile` is bash pattern matching with no subprocess. Neither is changed by this branch (pass-1 endorsements, re-checked by path only). `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Residual C20: a misspelt key drops the `<sha>..HEAD` range and also lifts the once-per-loop short-circuit bound (fact-check claim 36), so research doc :176's "loses no recall" understates it | Informational | `skills/code-review/SKILL.md:756-760`, research doc `:176` | Low |
| F2 | 7a86f525 adds two cheap `grep`s (case 8 at 147 ms under load); C13 trims are still optional, and case 7's single source is the cheaper one | Informational | `test/skills/code-review-report-names.bats:138-176` | Medium |

## Overall Assessment

The branch is performance-positive for the review pipeline and neutral for runtime code. Its main effect is to give build-loop passes a rubric that Step 1 and the short-circuit can find, so loop passes stop re-reviewing the whole branch. It also keeps the gate's dated-rubric grouping intact (A1, fixed in 40b5fa1d). 7a86f525 adds no measurable cost: one sentence of skill text and two `grep`s in a test. Both findings are Informational residuals of items the rubric already holds (C13, C20). Neither blocks merge. The one new observation, from fact-check claim 36, is that a misspelt key also lifts the short-circuit bound. That makes the research doc's revisit trigger incomplete, a one-clause wording fix. The test timings in this report were taken on a heavily loaded host. A rerun at low load would confirm that the file still runs in about 1.7 s, but no profiling is needed to merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/performance-review-2026-12-15-critic-report-names.md (overwrite the pass-2 file there), structured per the performance-reviewer skill, with Commit: 258c310c as its first line.
- Answered: yes. The full-branch review found 2 Informational findings (both residuals of rubric C13 and C20) and 4 endorsements submitted as claims. Test timings were measured on a `git archive` copy.
- Out of scope: the recall side of F1 (fact-check claim 36, belongs to the fact-check and architecture lanes); `scripts/lib/rubric-check.sh` and `ownfile` (gate code the brief forbids changing, read only by path); the critic skills' standalone defaults (left unchanged on purpose).
- Escalate: the timings were taken at load average 11–13, so if the orchestrator wants a clean test-time baseline for C13, rerun `bats test/skills/code-review-report-names.bats` on a quiet host. Nothing blocks merge.
