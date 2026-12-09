Commit: bee9faa8

# Performance Review — feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at bee9faa8 (the tool `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, research docs, one failure-pattern row)
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check, three replicates merged (shared block `critic-final2-brief.md`); this unit's earlier performance reports (`performance-review-2026-12-09-first-open-host-tool-p1.md`, `-p2.md`) and override-log rows dated 2026-12-07 and 2026-12-09

## Data Flow and Hot Paths

The tool is not wired on main (fact-check: verified by execution). When the second unit wires it, `fo_launch` runs once per `cc-isolated` launch and `fo_trust` once per acknowledgement, both on the host before the container starts. So every path here is **cold** (once per launch), but it **blocks a latency-sensitive operation** (the owner waits at the launch), which is the hot-path gate's escalation case.

Cost shape:

1. **The walk** (`fo_scan`, `:229-235`): one `find` over the whole checkout, `.git` pruned outside `.claude/`, plus a depth-check `find` with no prune. Measured on the owner's checkout (`/workspace`, 444,792 visited paths): main walk 3.0-3.75 s, depth walk 0.33 s.
2. **The per-file loop** (`:248-285`): for each matched path, `[ -e ]`/`stat`, and for every counted file `fo_rec` (`readlink -f`, `stat`, `sha256sum | cut`) plus, in the generic arm, `awk` (front matter) and `grep`. Measured at about 6.7 ms per counted file (probe below). The FO_TIMEOUT deadline (`fo_due`, `:221`) is checked before each file, each settings record (`:166`) and each named script (`:287`).
3. **Settings parsing** (`fo_jq`): `wc`, two `jq` runs per file, and per record a `fo_cmd` or a jq argv parse.
4. **The screen** (`fo_screen`): one `jq .` per settings file, after the deadline (C-class, declined in pass 1).

Whole check on the owner's checkout at bee9faa8 (probe, record dir in scratch): `fo_check` 5.61 s, 34 counted, 22 settings files, none refused; `fo_screen` 0.51 s, 454 lines. The research doc's 12-04 figure was 4.4 s.

What changed since the last performance critic ran: pass 3 short-circuited after its fact-check, so no performance critic read ce4da075's walk change (`-ipath '*/.claude/*[! -~]*'` and `.mcp.j*on`), and none has read bee9faa8's extglob test. Both findings below come from those two changes.

## Findings

#### 1. The walk counts, hashes and digests every file below a non-ASCII name at any depth under `.claude/`, so a worktree there with non-ASCII file names slows the launch, fills FO_MAX_FILES, and changes the digest when a worktree document is edited

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:233` (walk clause), `:265-266` (generic arm counts and hashes), `:267` (refusal applies only to the segment after `.claude/`)
**Move:** Ask "what's the size of N?" / find the work that moved to the wrong place
**Classification:** Macro (cost grows with the number of non-ASCII-named files in any worktree under `.claude/`) / Cold path that blocks the launch
**Confidence:** High (mechanism, measured) / Medium (how often such worktrees occur)
**Baseline:** 6.70 s for `fo_check` on a fixture with 1,000 non-ASCII-named files in `.claude/worktrees/w/docs/日本語/` (1.40 s at 200, 0.05 s with none), measured by this critic's probe on this host, 2026-12-09, at bee9faa8, `LANG=C.UTF-8`

Pass 2's R2 fix added `-ipath '*/.claude/*[! -~]*'` to the walk. The `*` before the non-ASCII byte crosses `/`, so the clause takes every file below any non-ASCII path component under any `.claude/`, at any depth. That includes a whole Claude Code worktree under `.claude/worktrees/<name>/`. Pass 3 narrowed only the refusal (`:267`) to the segment right after `.claude/`. The walk was left as it was, so those deeper files still go through the generic arm (`:265-266`): each one adds to FO_NCONF, gets a `fo_rec` (readlink, stat, sha256sum) and a front-matter `awk`, and becomes a digest record. It is never refused, and nothing on the screen names it. Probe results:

| Non-ASCII files in the worktree | FO_NCONF | `fo_check` | Result |
|---|---|---|---|
| 0 | 1 | 0.05 s | normal |
| 200 | 201 | 1.40 s | acknowledgeable |
| 1,000 | 1,001 | 6.70 s | acknowledgeable |
| 6,000 | — | 0.04 s | `more than FO_MAX_FILES (5000) matching files`: off at every launch, with no way to acknowledge |

At 200 files, appending a line to one non-ASCII worktree document changed the digest, so settings turn off and the owner must acknowledge again. The same edit to an ASCII-named file in the same worktree did not change it. The cost is asymmetric: an internationalised repo (CJK or accented doc names, locale files such as `locales/français.json`) checked out as a worktree under `.claude/` adds about 6.7 ms per file to every launch. Any edit to one of those files also re-arms the acknowledgement. Above 5,000 files the checkout is off permanently. This is the same class as rubric A9 (links in a worktree's `node_modules`, deferred), but it is a new population that ce4da075 added. A9's row does not cover it, and neither A9's revisit trigger nor its evidence reaches it. It fails closed throughout. The cost falls on the owner's attention and launch latency, not on safety.

**Recommendation:** Narrow the walk clause to the shape the refusal already uses, a non-ASCII byte in the segment right after a `.claude/`, by replacing `-ipath '*/.claude/*[! -~]*'` in place with `-regex '.*/\.[cC][lL][aA][uU][dD][eE]/[^/]*[^ -~].*'`. Line cost: **0 lines** (line 233 grows by about 25 characters; tool stays at 397, unit at 800). Probed under `LC_ALL=C` and `LC_ALL=C.UTF-8`: it still matches `.claude/ſkills/s/SKILL.md`, `.claude/w/.claude/ſkills/s/SKILL.md`, `.Claude/ágents/a.md` and `.claude/plaín.json`, and no longer matches `.claude/worktrees/w/docs/café.md`. Do **not** use `-iregex`: under C.UTF-8 its case folding maps `ſ` to `s`, so `[^ -~]` no longer matches and `.claude/ſkills/…` drops out of the walk (probed; this would reopen R2). The existing bats case's `run ! grep -Eq '(…|docs/caf.*)\.md \(another'` still passes. A case asserting FO_NCONF is unchanged by a non-ASCII worktree file would pin the fix (+1 test line, unit to 801). Security should confirm before the change that no Claude Code loader reads a non-ASCII-named file deeper than the first segment below `.claude/` outside the skills, agents, commands and workflows clauses. Those clauses still walk such files regardless of spelling.

#### 2. The generic arm's new extglob test is superlinear in path length

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:267`
**Move:** Check the asymptotic behaviour, not just the constant
**Classification:** Micro (per-path constant that grows with path length) / Cold path (once per counted file per launch)
**Confidence:** High
**Baseline:** 45 ms per call for a 4,361-character path with 40 `.claude/` segments; 0.54 ms for a 255-character segment; 0.06 ms for a 50-character path. Measured by this critic's probe (bash 5.2.15, 20 calls each), 2026-12-09

bee9faa8 replaced the linear `[[ "$p" == *[!\ -~]* ]]` with `[[ "/$p" == */.claude/*([!/])[!\ -~]* ]]`. The leading `*`, the `*([!/])` extglob and the trailing `*` backtrack: cost roughly doubles with segment length and grows about 4× when the number of `.claude/` segments doubles (11 ms at 20 segments, 45 ms at 40). A longer path never reaches this test, because `fo_rec`'s `readlink -f` fails first with ENAMETOOLONG and the path is refused at `:266`. Realistic paths (under 200 characters) cost under 0.4 ms, much less than the ~6.7 ms of forks around them. The worst case (5,000 files at about 45 ms) adds about 225 s of CPU, but the per-file `fo_due` check at `:250` cuts it off at FO_TIMEOUT and the launch fails closed. Recorded so the shape is known if the arm is reused somewhere hotter.

**Recommendation:** None needed at this scale. If the test is ever moved into a hot path, a linear equivalent is to strip through the last `/.claude/` with `${p##*/.claude/}`, take the first segment with `${s%%/*}`, and test it with `== *[!\ -~]*`. That tests only the rightmost `.claude/`, though, a semantic change that needs its own review (about +1 line).

## Endorsements (evidence-gated)

- The pass-3 fixes keep the FO_TIMEOUT deadline at three granularities: before each matched file (`:250`), before each settings record (`:166`) and before each named-script hash (`:287`), with a final `fo_due` after the loops. The A2/C1 gaps from earlier passes stay closed [read: devcontainer-config/cc-first-open.sh:166, :221, :248-292].
- The new walk clauses (`.mcp.j*on`, the non-ASCII `-ipath`) add only noise-level cost to the walk itself: 3.05-3.75 s with the clause against 3.49-3.57 s without, over 444,792 visited paths on the owner's checkout, three runs each. Their cost is in what they admit to the per-file loop (finding 1), not in matching [unverified — submitted as claim: a three-run probe on one checkout, not a controlled benchmark].
- The owner's own checkout is unaffected by finding 1 today: 34 counted, none refused, at bee9faa8 [fact-check: Stage 1 "owner's checkout scans as 34 counted, none refused" — verified by execution].

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Non-ASCII names at any depth under `.claude/` are walked, counted, hashed and digested: 6.7 s per 1,000 files, FO_MAX_FILES cliff at 5,000, digest churn on edits to a worktree's non-ASCII files | Medium | `devcontainer-config/cc-first-open.sh:233`, `:265-267` | High (mechanism) / Medium (frequency) |
| 2 | Generic arm's extglob is superlinear in path length (45 ms at 4,361 characters; under 0.4 ms realistic) | Informational | `devcontainer-config/cc-first-open.sh:267` | High |

## Overall Assessment

The tool's performance posture is unchanged from the earlier passes. It is a once-per-launch check, bounded by FO_TIMEOUT, FO_MAX_FILES, FO_MAX_READ and per-match caps, and it fails closed on every overrun. The owner's checkout takes about 5.6 s, mostly the `find` walk. The one finding worth acting on is finding 1. The pass-2 R2 fix widened the walk to every file below a non-ASCII name anywhere under `.claude/`. Pass 3 narrowed the refusal but not the walk, and no performance critic read either change. Narrowing the walk to the same segment costs 0 lines. The `-regex` form must be used rather than `-iregex`, which would silently reopen R2 under a UTF-8 locale. Security should confirm the narrower walk drops nothing a loader reads. No further profiling is needed. Both findings carry measured baselines from this critic's probes.
