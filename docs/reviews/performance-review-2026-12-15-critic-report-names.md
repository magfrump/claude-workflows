Commit: 40b5fa1d

# Performance Review — fix/critic-report-names, pass 2

**Scope:** partial, commit 40b5fa1d only (`git diff 4fc5f9ac..40b5fa1d -- . ':!docs/reviews'`), the pass-1 fixes; 4fc5f9ac and 435b9d65 are context only
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check (k=1), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (summary in the shared review block); pass-1 performance report (`git show 435b9d65:docs/reviews/performance-review-2026-12-15-critic-report-names.md`); pass-1 rubric rows A1, C3, C13, C14

## Data Flow and Hot Paths

40b5fa1d changes no runtime code. It changes skill prose (`skills/code-review/SKILL.md`, `references/rubric.md`), the research doc, two test comments and the bats file `test/skills/code-review-report-names.bats`. The cost surfaces are the ones pass 1 named:

1. **Agent time per code-review run (hot for agent cost).** The non-loop key changes from `<date>.<branch>` to `<date>-_<branch>`, `--pr` reviews key on `.pr<N>`, and a review can now be recognised as a build loop's by its brief's `Branch:` line as well as by the run's instructions (`SKILL.md:1299-1300`). Step 1's loop-pass lookup now spells out the encoded name (`SKILL.md:115-116`). This lookup decides whether a loop pass reviews `<sha>..HEAD` or the whole branch.
2. **Gate reader (cold, once per merge decision or digest; not changed here).** `rubric_lines` in `scripts/lib/rubric-check.sh:281` groups dated rubrics by `^code-review-rubric-(DATE)-(.+)\.md$` (`:291`). Pass-1 F4 (rubric row A1) was that the old non-loop key missed this pattern. The new key's `-` after the date matches it.
3. **Test-suite wall time (cold per run, runs often).** The bats file grows from 7 to 8 cases. The collision loop gains one literal key per kind and label (11 kinds × 4 labels × 13 keys = 572 names, up from 528). The number of `$(branch_key …)` command substitutions stays at 440. The new case runs 5 keys, 10 command substitutions and one `grep -F` over `rubric-check.sh`.

Data sizes: `docs/reviews/` holds 2,183 files, 204 of them rubrics. `docs/working/briefs/` holds 8 open briefs, 7 of them with a `Branch:` line, and `briefs/closed/` holds 216. `SKILL.md` is 109,439 bytes at 4fc5f9ac and 110,201 at 40b5fa1d (+762). `references/rubric.md` is 44,131 bytes at 4fc5f9ac and 44,255 at 40b5fa1d (+124). All counted with `ls`/`wc -c` on the worktree, whose test, skill and research files equal 40b5fa1d.

Measurements (this review, 2026-12-15, 16-core host, load average 0.5–1.2, wall time from `date +%s%N`; pass-1 figures are from the pass-1 report):

| What | Pass 1 (4fc5f9ac) | Pass 2 (40b5fa1d) |
|---|---|---|
| Whole bats file | 1,633 / 1,662 ms (7 ok) | 1,681 / 1,703 ms (8 ok); a first cold run took 2,450 ms |
| `never collide` case alone | 907 / 923 ms | 873 / 982 ms |
| `own-file` case alone | 645 / 648 ms | 642 / 648 ms |
| `Output Locations tree` case (bats floor) | 104 / 107 ms | 107 / 116 ms |
| New `dated-rubric pattern` case alone | — | 93 / 100 ms |

## Findings

#### F1. A mis-derived key still falls back to full-branch scope silently (residual of pass-1 F1)

**Severity:** Informational (pass 1: Low)
**Location:** `skills/code-review/SKILL.md:113-128`, `skills/code-review/SKILL.md:1299-1300`
**Move:** Find the work that moved to the wrong place (incremental range lost, full recomputation)
**Classification:** Macro (review scope grows with branch size) / Hot path for agent cost (every `--loop-pass` run). Lowered below the matrix default because it needs an agent error, and 40b5fa1d removed the most likely error.
**Confidence:** Low
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Evidence (`SKILL.md:113-116`):

```
`<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file
named after its brief's stem; otherwise the file with the latest date among those whose name is
exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key
writes it (each `/` as `..`). Several dated files for one branch
```

(excerpt; the paragraph runs to `:134`, and `:127-128` keeps "State the scope used and where it came from in the plan summary (Step 7)")

and (`SKILL.md:1299-1300`):

```
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review), the
```

(excerpt; the bullet continues to `:1305`)

Pass-1 F1's main trigger was Step 1 naming the rubric with a bare `<branch>` while Output Locations encoded it. Step 1 now names the encoded form (rubric row C3), and a loop whose instructions omit the brief can still be recognised by its `Branch:` line. Both changes lower the chance that a loop pass computes a key its earlier pass did not use. What remains is the mechanism: no script computes the key, and a pass that spells it differently still finds "no such file" and runs a full-branch review without flagging that a rubric for this branch exists under another name. The extra cost per affected pass grows with the branch and is paid by every critic and fact-check agent. The research doc now records this residual with an observable revisit trigger (`research-2026-12-15-critic-report-names.md:175`). The one-time transition cost from pass 1 also stands: a non-loop review-fix loop in flight at merge with an old-shape `code-review-rubric-<date>-<slug>.md` gets one full-branch pass.

**Recommendation:** No change needed for this branch. The research doc's trigger depends on the plan summary saying where the scope came from. Having the plan summary also name the rubric path it looked up would make that trigger checkable from loop records. That is a one-clause prose change, optional.

#### F2. The pass-1 fixes add no measurable test time; the optional trims (rubric row C13) remain untaken

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:112-133`, `:160-170`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per iteration) / Cold path (test suite)
**Confidence:** High
**Baseline:** whole bats file 1,633–1,662 ms at 4fc5f9ac (pass-1 report) against 1,681–1,703 ms at 40b5fa1d, both measured by this reviewer on 2026-12-15 on the same host
**Legibility-target:** for-orchestrator-synthesis

Evidence (`:120-126`):

```
        for b in feat/x feat-x fix/foo fix/foo-r1 fix-foo-r1 a./b a.-b a/b.c \
          critic-report-names main; do
          review_name "$k" "$l" "$(branch_key 2026-12-15 "$b")"; echo
        done
        review_name "$k" "$l" "2026-12-15-_.a1b2c3d"; echo   # detached HEAD
        review_name "$k" "$l" "2026-12-15-_.pr42"; echo      # --pr 42
        review_name "$k" "$l" "2026-12-15-critic-report-names"; echo
```

(excerpt; the case runs `:112-133`)

The collision loop gains 44 `review_name` and `echo` calls (one literal key per kind and label), but no command substitutions. The case's wall time is unchanged within run-to-run noise (873–982 ms against 907–923 ms). The new case at `:160-170` is a fixed 5-key loop and runs at the file's bats floor (93–100 ms). The file as a whole grew by about 50 ms, the cost of one more case. Pass-1 F2 and F3 (rubric row C13: 440 substitutions under bats's trap, 88 fork+source calls of the gate lib) still describe the two slow cases. 40b5fa1d edited the collision loop without taking the optional trim, which is consistent with the rubric marking it optional.

**Recommendation:** None for this branch. C13 can stay at its rubric disposition (optional, green).

## Endorsements

- Pass-1 F4 (rubric row A1, gate side) is resolved by the key change. Every key form in 40b5fa1d (`<stem>`, `<date>-_<branch>`, `<date>-_.pr<N>`, `<date>-_.<sha>`) has `-` right after the date, so `scripts/lib/rubric-check.sh:291`'s pattern matches. `rubric_lines` (`:289-297`) then keeps only the newest dated rubric per key and lists the rest as superseded, rather than parsing every dated file of a non-loop review. A non-loop key's group (`_<branch>`) cannot share a slug with a stem's group, because no stem holds `_`. The new bats case passed in this review's runs (8 ok). Per fact-check claim 36, it pins this property only for its hard-coded `.pr42` and `.a1b2c3d` literals. `[unverified — submitted as claim]`
- Step 1's lookup now names the encoded rubric name (`SKILL.md:115-116`: "`<branch>` this branch written as the key writes it (each `/` as `..`)"). That removes pass-1 F1's main way of computing a key that differs from the one Output Locations writes, so a non-loop loop pass is more likely to get its `<sha>..HEAD` range. `[unverified — submitted as claim]`
- Build-loop recognition by the brief's `Branch:` line costs one search over `docs/working/briefs/*.md` (8 files, 7 with a `Branch:` line), and `briefs/closed/` is outside the rule's path. A brief moves to `closed/` only when dev-cycle marks it done or dropped (`skills/dev-cycle/SKILL.md:782`). The loop's key therefore holds for the loop's life, and the lookup does not grow with the 216 closed briefs. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Residual of pass-1 F1: a mis-derived key still falls back to full-branch scope silently; 40b5fa1d removes the main trigger and the research doc records a revisit trigger | Informational | `skills/code-review/SKILL.md:113-128` | Low |
| F2 | Pass-1 fixes add no measurable test time (file +~50 ms for one case); C13 trims still optional | Informational | `test/skills/code-review-report-names.bats:112-133` | High |

## Overall Assessment

40b5fa1d is performance-neutral to slightly positive. It fixes the one pass-1 item with a performance side, pass-1 F4: under the `-_` key the gate's rubric reader again reads only the newest dated non-loop rubric. It also narrows pass-1 F1 by naming the encoded key in Step 1. The test changes add about 50 ms to a 1.7 s file (measured), and none of the changed text sits on a runtime path. No new performance finding. One thing the orchestrator should carry: the F4 resolution is pinned by a test only for the literal `.pr42` and `.a1b2c3d` forms (fact-check claim 36, mutations M2 and M3). A later change to the skill's `--pr` or detached spelling that dropped the `-` after the date would quietly bring back the read-every-dated-file behaviour. That gap belongs to test coverage, not this lane. No profiling is needed to merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/performance-review-2026-12-15-critic-report-names.md, structured per the performance-reviewer skill.
- Answered: yes
- Out of scope: commit 4fc5f9ac's original change and `scripts/lib/rubric-check.sh` (gate code the brief forbids changing; read only to check the F4 resolution)
- Escalate: nothing
