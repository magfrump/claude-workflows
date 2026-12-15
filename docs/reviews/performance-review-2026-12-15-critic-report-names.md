Commit: 4fc5f9ac

# Performance Review — fix/critic-report-names

**Scope:** branch diff `main...fix/critic-report-names` at 4fc5f9ac (loop pass, full-branch scope)
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check (k=1), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (summary in the shared review block)

## Data Flow and Hot Paths

The diff changes no runtime code. It touches three kinds of cost:

1. **Agent time per code-review run.** `skills/code-review/SKILL.md` and `references/rubric.md` are read by every code-review orchestrator. The orchestrator then works out a per-review key from them: a build loop's brief stem, or `<date>.<branch with / as ..>`. Step 1's loop-pass lookup and Stage 1.5's once-per-loop short-circuit use that key to find the loop's rubric. Whether the lookup succeeds decides whether a loop pass reviews `<sha>..HEAD` or the whole branch, and that is the largest agent-time lever this diff touches. Path temperature: hot for agent cost. It runs once per review pass, several times per build loop.
2. **Test-suite wall time.** The new `test/skills/code-review-report-names.bats` (`@category fast`) has 7 cases. Two of them are loops: 528 generated names (11 kinds × 4 labels × 12 keys), and 88 `run bash -c 'source <1486-line lib> && ownfile …'` calls. The fast suite runs in `scripts/health-check.sh` and in build-loop verification. Path temperature: cold per run, though it runs often.
3. **Gate reader (not changed here).** `rubric_lines` in `scripts/lib/rubric-check.sh` reads rubrics that a merge adds or changes. Its grouping regex doesn't recognise the new non-loop name shape. Path temperature: cold, once per merge decision or digest.

Data sizes: `docs/reviews/` holds 2,178 files, 194 of them rubrics (counted on this branch). `SKILL.md` grew from 107,957 to 109,439 bytes. `rubric.md` grew from 44,005 to 44,131 bytes.

Measurements (this review, 2026-12-15, 16-core host, load average about 1.0, wall time from `date +%s%N`):

| What | Wall time |
|---|---|
| Whole new bats file (7 ok) | 1,633 / 1,662 ms |
| `own-file` case alone | 645 / 648 ms |
| `never collide` case alone | 907 / 923 ms |
| `Output Locations tree` case alone (bats floor) | 104 / 107 ms |
| 88 × `bash -c 'source lib && ownfile …'` outside bats | 250–267 ms |
| 1 source then 88 `ownfile` calls | 6–7 ms |
| 88 bare `bash -c :` forks | 68–73 ms |
| The collide test's 440-command-substitution loop outside bats | 139 ms |
| Comparable suites: `code-review-factcheck-replication.bats` (19 ok) | 515 ms |
| Comparable suites: `code-fact-check-format.bats` (25 ok) | 1,998 ms |

## Findings

#### F1. A mis-encoded key silently degrades loop passes to full-branch scope

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:111-122`, `skills/code-review/SKILL.md:1298-1309`
**Move:** Find the work that moved to the wrong place (cached delta lost, full recomputation)
**Classification:** Macro (review scope grows with branch size, not with call count) / Hot path for agent cost (every `--loop-pass` run). Severity was lowered from the matrix's High because the trigger is an agent error, not the default path.
**Confidence:** Low
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

Evidence (`SKILL.md:113-115`, `:120-122`):

```
`<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file
named after its brief's stem; otherwise the file with the latest date among those whose name is
exactly `code-review-rubric-<date>.<branch>.md` for this branch. Several dated files for one branch
…
differs from HEAD, the scope is `<sha>..HEAD`, and the partial-scope label below applies. If there
is no such file, or its stamp is missing, is not an ancestor (including a git error on the stamp),
or equals HEAD, use full-branch scope. If that file carries a `Loop closed at <sha>` line under
```

(excerpt; the paragraph continues to `:134`, which ends on the decision-log-63 and Q-076 rationale)

No script computes the key. Each orchestrator derives it from prose, by writing `/` as `..` outside a build loop. If one pass writes the rubric under a different spelling (`feat-x` or `feat.x` for `feat/x`, or a pass label after the stem), the next pass's exact-name lookup finds "no such file". It then quietly falls back to full-branch scope, and the short-circuit is refused ("rubrics for this branch exist but none has the canonical name", `:757-758`). This is the failure the research doc records for the old shape: "Step 1 finds nothing and every loop pass falls back to full-branch scope" (`docs/working/research-2026-12-15-critic-report-names.md:62`). The extra cost on each affected pass is a full-branch review in place of a delta. It grows with the branch, multiplied by the 3–5 critic agents and the fact-check agent. There is also a one-time transition cost: an in-flight non-loop review-fix loop whose rubric has the old `code-review-rubric-<date>-<slug>.md` name gets a full-branch pass on its next run after merge. Build loops are less exposed, because their key is the brief stem verbatim.

**Recommendation:** Make the fallback visible rather than silent. In Step 1's plan-summary line ("State the scope used and where it came from"), have the orchestrator name the key and rubric path it looked up. When rubrics for this branch exist but none matches the computed name, emit a one-line note. Both are prose changes inside the one paragraph the rule already owns.

#### F2. The collide test spends about 0.8 s in bats's per-command trap

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:109-129`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per iteration) / Cold path (test suite)
**Confidence:** High
**Baseline:** `never collide` case 907–923 ms wall, measured by this review on 2026-12-15 (bats floor for a trivial case in this file: 104–107 ms)
**Legibility-target:** for-author

Evidence (`:112-125`):

```
  names=$(
    while read -r k; do
      for l in '' r1 r2 r3; do
        # The brief's pairs, a branch named like a brief slug, and git's dot rules
        # (a part may end with . but never start with one).
        for b in feat/x feat-x fix/foo fix/foo-r1 fix-foo-r1 a./b a.-b a/b.c \
          critic-report-names main; do
          review_name "$k" "$l" "$(branch_key 2026-12-15 "$b")"; echo
        done
        review_name "$k" "$l" "2026-12-15..a1b2c3d"; echo
        review_name "$k" "$l" "2026-12-15-critic-report-names"; echo
      done
    done <<< "$kinds"
  )
```

The loop builds 528 names and runs 440 `$(branch_key …)` command substitutions. Outside bats the same loop takes 139 ms. Inside a test body it takes about 800 ms, because bats's debug trap runs on every simple command. The cost scales as kinds × 4 × branch count. It is bounded (11 kinds, 12 keys) and the whole file is at the low end for its tag (1.6 s; `code-fact-check-format.bats` takes 2.0 s), so this is not worth churn on its own.

**Recommendation:** Optional. If the file is touched again, compute the keys once outside the kind loop (10 substitutions instead of 440), or generate the list in one `bash -c` helper so it runs outside the trap.

#### F3. The own-file test re-forks bash and re-parses the 1,486-line gate lib 88 times

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:131-146`
**Move:** Count the hidden multiplications
**Classification:** Micro (one fork plus a source per call) / Cold path (test suite)
**Confidence:** High
**Baseline:** `own-file` case 645–648 ms wall, measured by this review on 2026-12-15. 88 fork+source calls take 250–267 ms of that; 1 source plus 88 calls takes 6–7 ms.
**Legibility-target:** for-author

Evidence (`:135-145`):

```
  while read -r k; do
    for l in '' r1 r2 r3; do
      run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \
        "docs/reviews/$(review_name "$k" "$l" "$stem")" "$stem"
      [ "$status" -eq 0 ] || fail "ownfile refuses $(review_name "$k" "$l" "$stem")"
      # Armed: the same report under a non-loop key is not this brief's own.
      run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \
        "docs/reviews/$(review_name "$k" "$l" "$(branch_key 2026-12-15 fix/critic-report-names)")" "$stem"
      [ "$status" -ne 0 ] || fail "ownfile accepts a non-loop name as the brief's own"
    done
  done <<< "$kinds"
```

`ownfile` is pure string matching (`scripts/lib/dev-cycle-read.sh:1049-1054`, read whole). Sourcing the lib only makes assignments: no top-level command forks. Nearly all of the case's cost is therefore 88 fresh `bash` processes, each parsing the lib, plus bats's `run` wrapper. Per-call `run bash -c 'source …'` is the repo's prior art (`test/scripts/dev-cycle.bats:1116`, `test/scripts/board.bats:319`), and it isolates each call from the test shell, so the pattern is defensible. The cost stays fixed while the kind list stays at 11.

**Recommendation:** Optional. Source the lib once in a single `bash -c` that loops over all 88 names and prints the failures, which would save about 0.5 s per run. Or keep the current form for isolation and parity with prior art.

#### F4. The gate's rubric reader no longer supersedes dated non-loop rubrics

**Severity:** Informational
**Location:** `scripts/lib/rubric-check.sh:289-296` (not changed by this diff; outside the brief's Paths)
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (one extra blob read and perl parse per extra file) / Cold path (once per merge decision or digest)
**Confidence:** Medium
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Evidence (`:289-296`):

```
    [[ "${rl_ss[$i]}" == [AM] && "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue
    b="${p##*/}"
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
    else files+=("$p"); fi
```

A non-loop rubric under the new rule is `code-review-rubric-<date>.<branch>.md`. The `.` after the date fails the canonical regex, so the file goes to `files` and is read in full by `fp_blob` and `rubric_parse` (perl, `:310`, `:316`). If a merge adds K dated rubrics for one non-loop branch, the reader now parses all K and reports their rows, instead of reading the newest and marking the rest superseded. The candidate set is still only the merge's changed paths (`:286-289`), so K is the number of days the review ran, and the extra cost is small. The more visible effect is advisory noise: older files' open rows get reported. That is a correctness concern rather than a performance one. The research doc already files it for the dev cycle (`research-2026-12-15-critic-report-names.md:200`). Loop rubrics (`code-review-rubric-<stem>.md`) still match the regex.

**Recommendation:** None for this branch (the brief forbids changes under `scripts/`). A later gate unit could change the regex's `-` after the date to `[-.]`, as the research doc suggests.

#### F5. The skill text grew by 1.4%, read on every code-review run

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1267-1323` (Output Locations)
**Move:** Price the deployment environment (agent context cost)
**Classification:** Micro (fixed bytes per run) / Hot path for agent cost (every code-review invocation)
**Confidence:** High
**Baseline:** `SKILL.md` 107,957 bytes on main, 109,439 bytes at 4fc5f9ac (+1,482 bytes); `references/rubric.md` 44,005 to 44,131 bytes (+126), measured with `wc -c` by this review on 2026-12-15
**Legibility-target:** for-orchestrator-synthesis

Evidence (`SKILL.md:1298-1301`):

```
- **In a build loop** (the review serves a brief, `docs/working/briefs/<stem>.md`, as the
  loop's instructions say): `<stem>`, the brief's file name without `.md`, e.g.
  `security-review-2026-12-15-critic-report-names.md`. Every name then ends in `-<stem>.md`,
```

(excerpt; the bullet continues to `:1303`, and the section runs on through the no-collision argument and the in-loop rewrite rule to `:1323`)

The new rule adds about 370 tokens to the orchestrator's context on every run. The text replaces one rule and folds the fact-check-names paragraph into one statement, so it is proportionate. This is a coverage note: no change recommended.

**Recommendation:** None.

## Endorsements

- Under the new rule, a build loop's rubric is `docs/reviews/code-review-rubric-<stem>.md`, one file for the loop's life. Step 1's lookup and the once-per-loop short-circuit (`SKILL.md:752-760`) can therefore find it, so build-loop passes after the first should run at `<sha>..HEAD` scope and may short-circuit once. Before this change, according to `research-2026-12-15-critic-report-names.md:62`, every loop pass fell back to full-branch scope. If that holds, this is the largest agent-time saving in the diff. `[unverified — submitted as claim]`
- `rubric_lines` builds its candidate rubric set only from the merge's changed paths: the loop at `scripts/lib/rubric-check.sh:286-297` iterates `rl_ps` and filters on `docs/reviews/…code-review-rubric…\.md`. Its per-merge cost therefore scales with the merge, not with the 2,178 files in `docs/reviews/`. `[read: scripts/lib/rubric-check.sh:281-298]`
- `ownfile` is bash pattern matching with no subprocess (`[[ … =~ … ]]` and `[[ … == … ]]` only). 88 calls after one source took 6–7 ms (measured by this review). `[read: scripts/lib/dev-cycle-read.sh:1049-1054]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | A mis-encoded key silently degrades loop passes to full-branch scope (agent time) | Low | `skills/code-review/SKILL.md:111-122` | Low |
| F2 | Collide test: 440 command substitutions under bats's trap, about 0.8 s | Informational | `test/skills/code-review-report-names.bats:109-129` | High |
| F3 | Own-file test: 88 fork+source of the 1,486-line lib, about 0.6 s | Informational | `test/skills/code-review-report-names.bats:131-146` | High |
| F4 | Gate rubric reader no longer supersedes dated non-loop rubrics (not changed here) | Informational | `scripts/lib/rubric-check.sh:289-296` | Medium |
| F5 | SKILL.md +1,482 bytes read on every code-review run | Informational | `skills/code-review/SKILL.md:1267-1323` | High |

## Overall Assessment

The performance posture is sound. The diff is documentation, skill prose and tests, and none of it is on a runtime hot path. The new bats file adds about 1.6 s of wall time to the fast suite (measured). That is in line with its neighbours, and F2 and F3 describe optional trims of about 1.3 s in total. The change most likely to matter for agent time is positive: build loops' rubrics now get a name that Step 1 can find, which should restore incremental `<sha>..HEAD` scope for loop passes. That is submitted as a claim, not verified. Its weak point is F1: the key is computed from prose, and a mis-spelt key falls back to a full-branch review without saying so. Making the looked-up key visible in the plan summary would let a loop notice the fallback. No profiling is needed to merge. Whether loop passes actually narrow after merge could be confirmed by checking the scope line of the next build loop's second-pass plan summary.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/performance-review-2026-12-15-critic-report-names.md, structured per the performance-reviewer skill.
- Answered: yes
- Out of scope: F4 concerns `scripts/lib/rubric-check.sh`, which the brief forbids changing. It is recorded for the dev cycle, as the research doc already notes.
- Escalate: nothing
