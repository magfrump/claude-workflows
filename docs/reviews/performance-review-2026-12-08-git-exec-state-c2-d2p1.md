Commit: 09aa2e88

# Performance Review — feat/git-exec-state-c2, dispatch 2, loop pass 1

**Scope:** `git diff 88bd68ab..HEAD` (438d1444, 09aa2e88), review artifacts excluded; focus on tag mode in `devcontainer-config/cc-exit-scan.sh` and `GES_PERL` in `scripts/lib/git-exec-state.sh`
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md` (0 Incorrect)

## Data Flow and Hot Paths

`git_exec_snapshot` walks the main checkout's git dirs, every embedded `.git` in the working tree, and the remote and insteadOf queues. It runs twice per launcher session (launch and exit, launcher mode) and once per dev-cycle iteration digest (section 7c, tag mode). With the third argument set, every record gets a context field: `-`, or the linked worktree whose walk reached it. The seen sets are keyed per context, and the main context wins (`_snap_once`, `cc-exit-scan.sh:197-200`). `GES_PERL` then reads all records once, groups them by context, drops standard-layout worktree contexts, hashes the values and builds one entry-order record per (context, config file). Both paths are **cold**: once per iteration, or twice per session, and not latency-sensitive. The digest's measured cost on this checkout is already 4 to 14 s (research doc, Residuals). The data sizes are N linked worktrees (9 on `/workspace` today), the git dirs reached and the records (597 launcher / 717 tag on `/workspace`).

Measurements (probes under `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/perf/`, each `timeout`-bounded in its own temp dir and finished, none left running):

| Probe | Launcher mode | Tag mode |
|---|---|---|
| `/workspace` itself (`probe3.sh`, two runs each) | 4075 / 3330 ms, 597 records | 4080 / 3840 ms, 717 records |
| Temp repo with 40 worktrees, a bare `./up.git` remote, hooksPath, insteadOf, an includeIf matching only worktrees (`probe.sh`) | 2291 ms; `_snap_gitdir` calls 124, `find` 50, URL queue 123, pairs 123 | 2467 ms; `_snap_gitdir` 124, `find` 50, URL queue 123, pairs 123; the include file read 40 times (80 C records) instead of once |
| Temp repo with 40 worktrees and remote `../../up.git` (a bare repo with 8000 loose objects, reached only from the worktrees) (`probe2.sh`, two runs each) | 1555 / 1672 ms; `find` 49; `up.git/config` F record 1 | 2552 / 2721 ms; `find` 166; `up.git/config` F record 40 |
| `GES_PERL` on synthetic tag-mode input over 51 contexts (`probe4.sh`) | — | 10 000 records: 36 ms; 100 000 records: 544 ms |

## Findings

#### A git dir or config reached only from worktree contexts is walked once per worktree

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh:197-200` (`_snap_once`), with its callers `_snap_gitdir` `:896`, `_snap_config` `:506`, `_snap_hooks` `:359`, `_snap_url` `:441`
**Move:** Count the hidden multiplications
**Classification:** Macro (walk cost grows as N worktrees × size of the shared resource) / Cold path (once per dev-cycle digest)
**Confidence:** High (measured)
**Baseline:** 1555–1672 ms launcher mode vs 2552–2721 ms tag mode, 49 vs 166 `find` calls, for 40 worktrees whose `../../up.git` remote names an 8000-object bare repo in the checkout (`perf/probe2.sh`, 2026-12-08)
**Legibility-target:** the scan's tag-mode header (`cc-exit-scan.sh:178-188`), which says what main-wins guarantees but not what it costs, and the research doc's Residuals "Cost:" line, which the owner reads when the digest gets slow

Evidence (verbatim):

```bash
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

Main wins, and the common dir is never walked again from a worktree context: in both probes, `_snap_gitdir` ran as often in tag mode as in launcher mode, because main marks `-|g:<common>` before `_snap_nested "$real/worktrees" tag` runs. A resource that main never reaches before the worktree contexts do is a different case. Each of the N contexts walks it once more, where launcher mode walks it once. For a git dir this includes `_snap_gitdir`'s `find "$real" -type l` over the whole dir, objects included. Two triggers were measured:
- A relative remote or hooksPath that resolves to the same in-checkout repo from every `.worktrees/<n>` but somewhere else from the root, such as `../../up.git`: about 25 ms more per worktree for 8000 loose objects.
- A host `includeIf "gitdir:…/.worktrees/**"` file inside the checkout: one extra `git config` subprocess per worktree, +7% at N=40.

If main reaches the resource later (the names queue, the embedded pass), it walks it once more. The bound is N+1 walks per resource, and it is linear, not quadratic. Neither trigger exists on `/workspace` today (only an https `origin`, no includeIf), where tag mode cost about the same as launcher mode. The extra walks add nothing to the output: records outside a worktree's private dir P and working tree W are never dropped (`GES_PERL`'s drop is limited to P and W). Once the tag is stripped they dedupe into the records of the first walk.

**Recommendation:** Let `_snap_once` treat a key as walked in any context when its path lies outside the current context's P and W. Those records are kept whatever their tag, so one walk gives the same output. Otherwise, state the N+1 bound in the tag-mode header and the Residuals cost line. Not a merge blocker.

#### Re-walks count against the 1 GiB hash cap, so tag mode can fail closed where launcher mode passes

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh:231-245` (`_snap_size_ok`), reached through the re-walks above
**Move:** Count the hidden multiplications / Price the deployment environment (caps as budget)
**Classification:** Macro (cap headroom shrinks by a factor of up to N+1 for shared resources) / Cold path
**Confidence:** Medium (the mechanism follows from the code; the cap was not driven to failure)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** the `NOT checked` line the digest prints (it names the cap, but not that tag mode multiplies the bytes), and the scan's header

Evidence (verbatim):

```bash
  _snap_bytes=$((_snap_bytes + s))
  if [ "$_snap_bytes" -gt "$GIT_EXIT_SCAN_MAX_TOTAL_BYTES" ]; then
```

Every `_snap_file` on a regular file adds its size to `_snap_bytes`, and the counter does not know about contexts. A hooks dir or git dir that each worktree context walks again (finding 1) is hashed and charged N+1 times. With 40 worktrees, 25 MiB of shared hooks would cost about 1 GiB. Tag mode then prints `NOT checked — … too much to hash` while the launcher passes on the same tree. This fails closed (H2 holds), but the owner gets a spurious NOT checked work item every cycle.

**Recommendation:** The fix for finding 1 removes this too. Failing that, charge bytes once per real path, not once per context walk.

## Endorsements

- Main wins: a worktree context never re-walks what the main context already reached, the common dir included. Measured: `_snap_gitdir` 124/124 and `find` 50/50 calls in launcher and tag mode (`probe.sh`, N=40). [fact-check: claim 4 — Verified]
- Launcher mode's records and walk are unchanged with the flag off. The same probe also showed equal `_snap_gitdir`, `find` and `_snap_remote` call counts. [fact-check: claim 6 — Verified (executed)]
- `GES_PERL` reads each record once, the per-context drop test scans only that context's records, and the entry-order sort is per file, so the whole pass is O(R log R) with no tags × records product. Measured 36 ms for 10k and 544 ms for 100k records. [read: scripts/lib/git-exec-state.sh:44-70]
- Claim: tag mode does not grow the insteadOf URL queue or the pair count on a repo with per-worktree remotes (URL queue 123 and pairs 123 in both modes at N=40 in `probe.sh`), so `GIT_EXIT_SCAN_MAX_REWRITE_PAIRS` headroom is unchanged for that layout. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A resource reached only from worktree contexts is walked N+1 times | Low | `devcontainer-config/cc-exit-scan.sh:197-200` | High |
| 2 | Re-walks count against the 1 GiB hash cap (a spurious NOT checked) | Low | `devcontainer-config/cc-exit-scan.sh:231-245` | Medium |

## Overall Assessment

The redesign has a sound performance posture. Main wins keeps the expensive shared walks (the common dir, main's hooks and remotes) to one each, launcher mode is unchanged, and `GES_PERL` went from several passes with nested `grep`s over candidate worktrees to a single linear grouping pass. On `/workspace`, tag mode cost about the same as launcher mode (3.3 to 4.1 s). The one structural cost is that a resource first reached from a worktree context is walked again in every other context. That is bounded at N+1 and linear, needs an uncommon layout (a relative remote or hooksPath that converges from the worktrees, or an includeIf matching only worktrees), and adds no output, because those records are outside any drop. It is fixable in place in `_snap_once`, and the same fix removes the hash-cap interaction. Neither finding blocks the merge. No further profiling is needed unless the digest's measured time grows with the number of loop worktrees.

## Goal-Alignment Note

The PR's goal is to let the digest drop a standard loop worktree's records by the scan's own tags, with launcher mode unchanged. From a performance view it meets that goal: the tags cost one field per record and a few context lookups, the wrapper got cheaper, and the launcher's walk is unchanged (fact-check claim 6, and equal call counts here). The findings are about the cost side of the main-wins rule, which the research doc's section 5 and pre-mortem item 3 present as a correctness guarantee without its price. Adding the N+1 bound to the Residuals cost line would keep the doc's cost statement accurate. The open choice is whether to narrow `_snap_once` to drop the multiplier.
