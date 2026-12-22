Commit: 014fab74

# Performance Review — feat/git-exec-state-c2, final confirming pass

**Scope:** `git diff main...HEAD` (merge base e9e38cce), review reports excluded (`final.diff`, read whole); focus: section 7c's per-iteration cost, launcher mode unchanged, and changes since pass 1 (7468d58b)
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r{1,2,3}.md` (one Incorrect, on the answer rule's Opened: date, not performance); prior pass `docs/reviews/performance-review-2026-12-08-git-exec-state-c2-d2p1.md`

## Data Flow and Hot Paths

Section 7c runs once per dev-cycle iteration. The sequence is: `ges_ok` (`bash -n` and source of the lib), `ges_recorded` (scans `docs/working/cycles/cycle-*.md` for a hash line), then inside `ges_run` (a subshell) `ges_load` (`bash -n` on the scan and on cc-gitdir.sh, then source), `ges_snapshot` (`git_exec_snapshot` in tag mode with three extra global files, then one `perl` pass and `sort -u`), `ges_hash`, `ges_split` (one awk pass) and at most three `scan_diff` calls. `--git-exec-baseline` (`ges_baseline`, `ges_seen_files`, `answers_index`) runs only after the owner answers an fyi entry. It runs once per answer, not once per iteration. The launcher runs `git_exec_snapshot` twice per session without the `tags` argument. Every path is **cold**: once per iteration or once per session, and none is latency-sensitive.

Measurements on 2026-12-08, against `/workspace` (9 worktrees, 36 cycle records, no `~/.gitconfig` or XDG git files in this container). The probe was `fperf/probe.sh.txt` in the scratch dir, run under `timeout` in its own temp dir, under the digest's `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`. It has finished and nothing is left running.

| Step | Time | Size |
|---|---|---|
| `git_exec_snapshot` launcher mode | 2832 / 3149 ms | 597 records |
| `git_exec_snapshot` tag mode + `_snap_extra` (3 files) | 6024 (first, likely cache noise) / 3726 ms | 717 records |
| `GES_PERL` + `sort -u` | 8 ms | 585 kept |
| `ges_hash` | 1 ms | — |
| `ges_recorded` (no record holds a hash line yet, so it reads all 36) | 82 ms | 36 files |

The snapshot accounts for essentially all of section 7c's cost (>97%). Everything this branch adds around it costs under 100 ms.

## Findings

#### A resource reached only from worktree contexts is walked N+1 times (carried from pass 1; now a recorded residual)

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh` `_snap_once` (diff lines 47-52), callers `_snap_hooks`, `_snap_url`, `_snap_config`, `_snap_nested`, `_snap_gitdir`, `_snap_walk_hits`
**Move:** Count the hidden multiplications
**Classification:** Macro (walks scale with N worktrees × the shared resource's size) / Cold path (once per digest)
**Confidence:** High (measured in pass 1; the code is unchanged since)
**Baseline:** 1555–1672 ms launcher vs 2552–2721 ms tag mode for 40 worktrees whose `../../up.git` remote names an 8000-object bare repo (pass 1, `perf/probe2.sh`, 2026-12-08)
**Legibility-target:** the scan's tag-mode header and the research doc's Residuals "Cost:" line. Both now state it (see below), so the target is met.

Evidence (verbatim):

```bash
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}
```

Since 7468d58b the header says "A resource only worktree contexts reach is walked once per context." The Residuals say "Cost: a resource only worktree contexts reach is walked once per context (at most N+1 walks for N worktrees, and its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed); neither trigger exists on this checkout". On `/workspace` today, tag mode costs within the run-to-run noise of launcher mode (3.7 s vs 2.8–3.1 s; the 120 extra records are the tag-mode-only F/C records, not re-walks). The pass-1 recommendation (treat a key outside the context's P and W as walked in every context) still applies if the trigger layouts ever appear. Not a merge blocker.

**Recommendation:** None for this merge. Revisit if the digest's measured time grows with the number of loop worktrees.

#### Re-walks count against the 1 GiB hash cap (carried from pass 1; recorded residual)

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh` `_snap_size_ok` (unchanged by this branch), reached through the re-walks above
**Move:** Count the hidden multiplications
**Classification:** Macro / Cold path
**Confidence:** Medium (follows from the code; not driven to failure)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** the Residuals "Cost:" line, which now names it ("its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed")

Evidence (verbatim, from the research doc's Residuals in the diff):

```
its bytes count N+1 times against the scan's 1 GiB hash cap, which fails closed
```

Nothing new since pass 1. It fails closed (H2), so the worst case is a spurious NOT checked work item, and it is documented.

**Recommendation:** None for this merge. The same `_snap_once` narrowing would remove it.

#### `ges_recorded` re-reads every cycle record from before the first hash line, every iteration

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh` `ges_recorded` (diff line 733)
**Move:** Ask "what's the size of N?"
**Classification:** Micro (one `realpath` and one `grep -q` per file) / Cold path (once per iteration)
**Confidence:** High
**Baseline:** 82 ms for 36 records with no hash line (`fperf/probe.sh.txt`, 2026-12-08)

Evidence (verbatim):

```bash
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```

The glob sorts oldest first, so after the merge the loop still reads every pre-merge record (36 today) before it reaches the first record with a hash line. Each read costs one `realpath` subprocess (`rawfile`) and one `grep`. The cost grows by about 2 ms per new record and stays far below the snapshot's ~3 s. Iterating newest first would make it O(1) in steady state. That is not worth a change at this size.

**Recommendation:** None needed. If the record count reaches the thousands, iterate newest first.

#### The baseline mode reads each questions file three times, the 1.4 MB archive included

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh` `ges_baseline` (diff lines 773-778), plus `check_answer` (`scripts/lib/dev-cycle-read.sh:1412-1433`)
**Move:** Count the hidden multiplications
**Classification:** Micro (repeated blob read and awk pass) / Cold path (once per owner answer)
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative

Evidence (verbatim):

```bash
    a="$(git cat-file blob "$MAIN_SHA:$f" | env LC_ALL=C awk -v id="$1" "$FENCE_AWK$GES_ENTRY_AWK")" \
      && t="$(git cat-file blob "$MAIN_SHA:$f" | env LC_ALL=C awk -v id="$1" "$FENCE_AWK$GES_SEEN_AWK")" || { ges_refuse "$f could not be read from the default branch"; return; }
```

`check_answer` has already read each file once with `FENCE_AWK$ANSWER_AWK`, and these lines read it twice more. `questions-archive.md` is 1,474,562 bytes on `/workspace`. That makes three `cat-file` and three awk passes over about 1.5 MB, once per accepted answer: tens of milliseconds at most, against a snapshot of seconds in the same call. `ges_seen_files` adds one `git cat-file` per answers-file row for this ID only, and it reuses `answers_index`'s cache (see Endorsements). Not worth merging the awk programs.

**Recommendation:** None.

## Endorsements

- With no arguments after `tags` (the launcher passes none), `_snap_extra` exits its `while` loop at once and the trailing `[ "$#" -eq 0 ]` holds. Launcher mode therefore pays one function call for the extras and nothing else. [read: devcontainer-config/cc-exit-scan.sh diff lines 212-224, 275]
- In the digest, `_snap_extra` is the only reader of the global config, so it is not read twice. `git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`), so `_snap_host_config`'s `git config --list` (`cc-exit-scan.sh:638`) lists no global file there. Replacing `ges_global` with `_snap_extra` also put the extras under the snapshot's single `_snap_seen`, so an include shared with the checkout's config is walked once. [read: scripts/lib/dev-cycle-read.sh:362-371, devcontainer-config/cc-exit-scan.sh:632-676]
- `ges_seen_files` calls `answers_index`, which returns early when `ANS_FOR` equals `MAIN_SHA`. `check_answer`, earlier in the same `ges_run` subshell, has already built it, so the baseline mode lists the answers files once. [read: scripts/lib/dev-cycle-read.sh:1282-1321, 1435; scripts/lib/git-exec-state.sh diff lines 751-759, 767, 779]
- `GES_PERL` stays a single grouping pass with no tags × records product. Measured at 8 ms for 717 records on `/workspace` (pass 1: 544 ms for 100k synthetic records). [read: scripts/lib/git-exec-state.sh diff lines 656-682]
- Claim: launcher mode's walk is unchanged by 7468d58b. The only launcher-visible edits are `_snap_tagon` set by an exact `tags` match, `_snap_tag=-` after the embedded pass, and the no-op `_snap_extra`. Measured here at 2.8–3.1 s and 597 records, matching pass 1's 597. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Worktree-only resource walked N+1 times (recorded residual) | Low | `devcontainer-config/cc-exit-scan.sh` `_snap_once` | High |
| 2 | Re-walks count against the 1 GiB hash cap (recorded residual) | Low | `devcontainer-config/cc-exit-scan.sh` `_snap_size_ok` | Medium |
| 3 | `ges_recorded` reads every pre-hash cycle record each iteration | Informational | `scripts/lib/git-exec-state.sh` `ges_recorded` | High |
| 4 | Baseline mode reads each questions file three times | Informational | `scripts/lib/git-exec-state.sh` `ges_baseline` | High |

## Overall Assessment

The branch's performance posture is sound, and nothing blocks the merge. Section 7c costs one snapshot per iteration, about 3–4 s on `/workspace`, which is within noise of launcher mode. The wrapper, the hash, the split and the recorded-hash scan add under 100 ms together. 7468d58b did not raise the cost. Replacing `ges_global` with `_snap_extra` removed a second set of scan state, adds nothing in launcher mode, and does not double-read global config under the digest's hardened env. The two Low findings are pass 1's N+1 re-walk and its hash-cap side effect. Both are now stated in the scan header and the Residuals, and neither trigger exists on this checkout. The two Informational items are linear micro-costs on cold paths. No profiling is needed unless digest time grows with the number of loop worktrees.

## Goal-Alignment Note

The goal is a per-iteration digest section that drops standard loop worktrees by the scan's own tags, reads the container's global config through the scan, and leaves launcher mode unchanged. From a performance view it meets all three: tag mode plus extras costs about what launcher mode costs on the real checkout, launcher mode's extra work is a no-op call, and the global files are read once. The one structural cost, N+1 walks of worktree-only resources, was the open item from pass 1. It is now documented where the owner reads cost (Residuals) and where a maintainer reads the walk (the scan header), which was the pass-1 fallback recommendation. The code fix remains optional.
