Commit: 0db1227d

# Performance Review — feat/git-exec-state-c2, final confirming pass 3

**Scope:** `git diff main...HEAD` (merge base e9e38cce), review reports excluded (`final3.diff`, read whole). Focus: what section 7c costs per iteration and in baseline mode, whether launcher-mode cost is unchanged, and what changed since 014fab74 (commit 721552cc).
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r{1,2,3}.md` (no performance-relevant defect; r3 Claim 7 notes that the "once" comments on `_snap_url`/`_snap_walk_hits` mean "once per context" in tag mode); rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` (C1, C16); prior pass `docs/reviews/performance-review-2026-12-08-git-exec-state-c2-final.md`

## Data Flow and Hot Paths

Section 7c runs once per dev-cycle iteration, in this order:

1. `ges_ok` and `ges_recorded`.
2. Inside a `ges_run` subshell, `ges_load`.
3. `ges_snapshot`, which runs `git_exec_snapshot` in tag mode with three extra global files, then one `perl` pass and `sort -u`.
4. `ges_hash`, `ges_split`, and at most three `scan_diff` calls.

`--git-exec-baseline` runs only when the owner answers an entry. The launcher calls `git_exec_snapshot` twice per session without `tags`. Every path is **cold**: it runs once per iteration, once per answer or once per session, and none is latency-sensitive. The snapshot is nearly all the cost.

The only code changes since 014fab74 are two cheap checks:
- `realday "$o" || o=""` in `ges_baseline`. It runs one `date -u -d` per baseline run, measured at 2 ms for two calls.
- C11's mode check in `git_exec_snapshot` (`[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || ...`). It runs before any walk, and a misspelt mode returned rc=1 in 3 ms.

Neither adds work in launcher mode. The launcher passes two arguments, so the check short-circuits on `[ "$#" -le 2 ]`.

Measurements on 2026-12-08 against `/workspace` (9 linked worktrees of the main repo; the embedded repo `external/meta-formalism-copilot` has 10 linked worktrees under `runs/review-arms/baseline-2026-08-06/`):
- **Environment:** the digest's `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`.
- **Probes:** `gperf/probe.sh.txt`, `probe2.sh.txt` and `probe3.sh.txt` in the scratch dir, each run under `timeout` in its own temp dir. All have finished and nothing is left running.

| Step | Time (3 runs) | Size |
|---|---|---|
| `git_exec_snapshot` launcher mode | 3214 / 3442 / 3451 ms | 597 records |
| `git_exec_snapshot` tag mode + `_snap_extra` (3 files, absent here) | 4000 / 4102 / 4148 ms | 717 records |
| tag-mode records with the two tag fields removed, `sort -u`, vs launcher records | — | 0 differing lines |
| `GES_PERL` + `sort -u` | 8 ms | 585 kept |
| `git_exec_snapshot … tag` (misspelt mode, C11) | 3 ms, rc=1 | — |

Launcher mode is unchanged: 597 records, as in passes 1 and 2, and tag mode with the tag fields removed matches it exactly. Tag mode costs a steady extra 0.65–0.79 s (about 20%) on this checkout. Finding 1 explains where that time goes.

## Findings

#### 1. The trigger for C1's N+1 re-walk exists on this checkout, but the Residuals say it does not

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh` `_snap_once` (diff lines 47-52) and the embedded-repo loop in `git_exec_snapshot` (diff lines 282-297); `docs/working/research-2026-12-07-git-exec-state-c2.md` Residuals, "Cost:" sentence (diff line 460)
**Move:** Count the hidden multiplications
**Classification:** Macro (walks scale with K linked worktrees of an embedded repo) / Cold path (once per digest)
**Confidence:** High (measured; record counts by tag below)
**Baseline:** launcher 3214–3451 ms vs tag mode 4000–4148 ms for the same snapshot of `/workspace`, three runs each (`gperf/probe.sh.txt`, 2026-12-08)
**Legibility-target:** the research doc's Residuals "Cost:" sentence and rubric C1's note. Both should say that the trigger exists on `/workspace`, what it costs there, and that the walk count depends on directory order.

Evidence (verbatim). The Residuals in the diff say:

```
Cost: a resource only worktree contexts reach is walked once per context (at most N+1 walks for N worktrees, and its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed); neither trigger exists on this checkout (performance pass 1).
```

Measured (`probe2.sh.txt`, `probe3.sh.txt`):

```
main-context records for /workspace/external/meta-formalism-copilot/.git/config: 9
worktree-context records for it: 90
```

Ten tags of the form `/workspace/external/meta-formalism-copilot/.git/worktrees/wt-*` carry 15 records each. Those records include `F commondir-file`, `F hooksdir`, `F hook` and the common `config`'s 9 C records. Those 120 records are the whole difference between 717 and 597.

The mechanism:
- The embedded-repo pass reads `_snap_find`'s unsorted `find -P` output, which follows directory order.
- On this checkout, the `.git` files of the ten `runs/review-arms/.../wt-*` worktrees come before `external/meta-formalism-copilot/.git`.
- Each worktree's context therefore reaches the embedded repo's common dir before the main context does. `_snap_once` keys it once per context, so the common dir is walked 11 times.

Three consequences:
- The prior pass was wrong to call the 120 extra records "tag-mode-only F/C records, not re-walks" (`performance-review-…-final.md`, finding 1).
- The Residuals sentence "neither trigger exists on this checkout" is contradicted. Rubric C1 cites that sentence.
- How often a common dir is walked depends on directory order, not only on layout. The same tree can cost 1 walk or K+1 walks.

Output is not affected. `GES_PERL` removes the tag before it fills `%out`, and the per-context `entry-order` records hash the same entries, so they collapse into one line (585 kept, as before). The cost is about 0.7 s per iteration, and C1's revisit trigger (60 s) is far off. This is a documentation correction with a measured price, not a blocker.

**Recommendation:** Before merging, change the Residuals sentence to name the trigger and its cost. For example: "on /workspace an embedded repo's 10 linked worktrees re-walk its common dir 10 extra times, about 0.7 s (20%) per digest, depending on directory order". Update rubric C1's note to match. The code fix stays optional. Pass 1 proposed one: treat a key outside the context's P and W as walked in every context. A cheaper alternative is to run the embedded-repo loop's non-worktree `.git` entries before the ones that name a `worktrees/` dir, so that main always wins.

## Endorsements

- Launcher mode's records are unchanged at HEAD. There are 597, as in passes 1 and 2, and tag-mode output with the context field (and the C position) removed, `sort -u`, differs from them in 0 lines. [unverified — submitted as claim] (measured by `gperf/probe.sh.txt` on one checkout; not an execution-verified fact-check verdict)
- C11's refusal (721552cc) runs before `mktemp`, `scan_git_dirs` or any walk, so a misspelt mode costs nothing beyond the argument test. Launcher mode (`$# = 2`) short-circuits on the first test. [read: devcontainer-config/cc-exit-scan.sh diff lines 240-243]
- A9's fix (721552cc) adds one `realday` call to the baseline mode. That is a regex test plus one `date -u -d` (`scripts/lib/dev-cycle-read.sh:251`), once per owner answer. [read: scripts/lib/git-exec-state.sh diff line 783; scripts/lib/dev-cycle-read.sh:251]
- `GES_PERL` stays one grouping pass: 8 ms for 717 records at HEAD. [read: scripts/lib/git-exec-state.sh diff lines 659-685]

Rubric items not re-filed: C1 (the N+1 re-walk and the hash cap) is covered above only where the measurement contradicts its documentation. C16 (`ges_recorded` reading oldest-first, and the baseline mode reading each questions file three times) is unchanged since 014fab74. Its note still matches the code.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The trigger for C1's N+1 re-walk exists on `/workspace` (one embedded repo's common dir walked 11 times, about 0.7 s or 20% per digest, depending on directory order), but the Residuals say it does not | Low | `cc-exit-scan.sh` `_snap_once` and the embedded-repo loop; research doc Residuals "Cost:" | High |

## Overall Assessment

The branch's performance posture is sound, and nothing in the code blocks the merge.
- **Since 014fab74:** the code changes are two constant-cost checks on cold paths. Neither adds work in launcher mode.
- **Launcher mode:** records are unchanged.
- **Section 7c:** it costs one snapshot per iteration, about 4.0–4.1 s on `/workspace`, and the wrapper adds 8 ms.

The one new finding comes from measuring, not from new code. Tag mode's steady extra 0.7 s on this checkout is C1's documented per-context re-walk, which happens here: an embedded repo's 10 linked worktrees are found before its own `.git`. So the Residuals' "neither trigger exists on this checkout", and the prior pass's reading of the 120 extra records, are wrong. Correct that sentence (and C1's note). No profiling is needed beyond the measurements above. If digest time matters later, run the embedded-repo loop with non-worktree `.git` entries first, which makes the walk count independent of directory order.

## Goal-Alignment Note

The goal is a section 7c that tags records in the scan, drops standard loop worktrees by tag, reads the container's global config through the scan, and leaves launcher mode unchanged. On performance, the branch meets it:
- Launcher mode's records are unchanged, and its extra work is two argument tests and a no-op `_snap_extra`.
- Tag mode adds about 20% on the real checkout, a cold cost of about 0.7 s, and output is unaffected.
- The fixes since 014fab74 (A9, C11) are constant-cost.

The one gap is legibility, not code. The repo's own cost record (Residuals, rubric C1) says the re-walk trigger is absent here, but it is present and measurable. An owner deciding whether C1 needs its code fix would be working from a wrong premise.
