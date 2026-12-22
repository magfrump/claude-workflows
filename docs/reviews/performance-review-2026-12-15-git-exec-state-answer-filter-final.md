# Performance Review — feat/git-exec-state-answer-filter (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD `dffa3867` (14 files)
**Date:** 2026-12-15
**Based on:** the Stage 1 code-fact-check runs r1, r2 and r3 (`docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r{1,2,3}.md`), as summarised in the shared review context

## Data Flow and Hot Paths

- **Section 7c** (`scripts/dev-cycle.sh:810-815`) runs once per digest, so once per dev-cycle iteration. It runs `ges_recorded`, a glob over `docs/working/cycles/cycle-*.md` (40 files, 2.2 MB), and then `ges_section` in a subshell. `ges_section` runs the scan's `git_exec_snapshot` in tag mode over the main checkout: `scan_git_dirs`, the main and common git dirs, host config, the extra global config files, a `find -P /workspace -mindepth 2 -name .git` walk (70 entries here) and the remote and insteadOf pass. After that come the `GES_PERL` filter, `sort -u`, `sha256sum`, an awk split and `scan_diff`. Path temperature: **cold to warm**. It runs once per cycle, roughly hourly in a `/loop`, and is not latency-sensitive. Nothing waits on it beyond the digest. The digest is never on a per-item or per-request path.
- **`--git-exec-baseline Q-NNN`** (`scripts/lib/git-exec-state.sh:130-157`) runs one `check_answer` and returns early on every outcome except `keep` plus a matching heading. Only in that case does it run one scan, one hash and one file write. Path temperature: **cold** (an owner's answer, a few times a month).
- **Launcher exit scan** (untagged `git_exec_snapshot`, run by `git_exit_scan` at every sandbox exit). Here the branch only reorders the embedded-repo loop (`cc-exit-scan.sh:1047-1055`). Path temperature: **cold** (once per session exit).
- **Data sizes on this checkout (measured):** 741 tag-mode records (621 untagged), 585 kept after the filter, 70 `.git` entries in the working tree, 16 worktrees of `/workspace`, and 10 worktrees of the embedded repo `external/meta-formalism-copilot`.

### What I measured (all under `timeout`, warm cache, host load average 2.2 to 3.6 from other sessions)

| Measurement | Result |
|---|---|
| Whole digest, `bash scripts/dev-cycle.sh` on the worktree (shell `time`) | 7.34 s real. Section 7c printed "took 6 s" on 4 of 4 runs, about 82% of the digest |
| Tag-mode snapshot vs untagged snapshot of `/workspace`, same branch scan, 5 interleaved rounds | mean 5.33 s vs 4.51 s (+0.82 s, +18%) |
| Untagged snapshot, main's `cc-exit-scan.sh` vs this branch's, 4 interleaved rounds | mean 3.65 s vs 3.71 s (within noise); outputs byte-identical (`cmp`) |
| `GES_PERL` filter over 741 records / `ges_hash` / `scan_git_dirs` | 0.007 s / 0.001 s / 0.003 s |
| `ges_recorded`'s work: 40 greps when no file matches (the current state) | 0.13 s. `rawfile`'s `realpath` fork per file is not included, so the true cost is somewhat higher |
| `--git-exec-baseline Q-001` (declines before the scan) vs `--check-answer Q-001` | 0.31 s vs 0.34 s. No baseline file was written (checked) |
| `bats --timing test/scripts/git-exec-state.bats` | 12/12 ok, 57.3 s wall. The differential test (test 6) takes 29.6 s for 116 cases (about 255 ms per case) |

## Findings

#### Tag mode walks an embedded repo's common git dir again in every one of its linked-worktree contexts when the worktrees' `.git` files are found first

**Severity:** Low
**Location:** `devcontainer-config/cc-exit-scan.sh:202-203` (with `:1052-1055` and `:192`)
**Move:** Count the hidden multiplications
**Classification:** Macro (the walk repeats once per linked worktree of an embedded repo, O(W)) / Cold path (once per digest)
**Confidence:** High (measured on this checkout)
**Verified by:** execution. I ran the tag-mode and untagged snapshots of `/workspace` in 5 interleaved rounds. I counted the tag-mode records by their context field. I ran `find -P /workspace -mindepth 2 -name .git` to see the walk order.
**Baseline:** tag-mode snapshot of `/workspace` 5.33 s mean against 4.51 s untagged (5 interleaved rounds, this review, 2026-12-15)
**Evidence:**
```
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
```
```
      # Tag mode: a .git naming a linked worktree's private dir is in its context.
```
```
# only worktree contexts reach is walked once per context. Off, the records and
```
**Legibility-target:** for-author

`_snap_once` skips a resource only if the main context, or the current one, has *already* walked it. Its main-context guard therefore works only when the main context reaches the resource first. The embedded-repo loop visits `.git` entries in `find`'s readdir order. On this checkout, the ten `.git` files under `runs/review-arms/baseline-2026-08-06/wt-*/` (linked worktrees of `external/meta-formalism-copilot`) come at positions 15 to 25 of the `find` output. The embedded repo's own `.git` comes at position 70. Each of those ten contexts therefore walks the embedded repo's common git dir again: its `config` through `git config`, its hooks dir through `find`, and its hook files hashed. The main context then walks it an eleventh time. The tag-mode raw output holds that config's 9 entries once under `-` and once under each of the 10 worktree contexts. Of the 741 tag-mode records, 120 are such repeats: 741 stripped of context, 621 unique, which equals the untagged count. The cost was +0.82 s here (+18% of the snapshot, about 11% of the digest), and it grows linearly with the number of linked worktrees an embedded repo has whose `.git` files sort before it. That is unbounded in principle, because loop or review runs that create worktrees of a cloned repo under `runs/` add contexts. It does not change the hash: `GES_PERL` pops the context and the record set is de-duplicated. So the cost is walk time only. The comment at `:192` describes this as the intended behaviour ("walked once per context"), but it covers only resources that *only* worktree contexts reach. Here the main context reaches the resource too, just later in the walk.

**Recommendation:** Make the main-context walk of embedded repos order-independent. For example, in tag mode run the embedded-repo loop in two passes: first the `.git` entries whose target is not directly under a `worktrees/` dir (the main context), then the rest. The existing `"-|key"` guard in `_snap_once` would then skip the common dir in every worktree context. Re-check the hash on this checkout before and after: it should not change (see the routed claim below). Low priority: fold it into the roadmap's existing scan-cost item (the research doc's "Scan cost, for the roadmap" bullet) rather than another fix round.

#### Section 7c is most of the digest's run time (confirms the recorded cost; no new action)

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:813`
**Move:** Find the work that moved to the wrong place
**Classification:** Macro (scales with the working tree's `.git` entries and worktrees) / Cold path (once per digest)
**Confidence:** High
**Verified by:** execution. I ran `bash scripts/dev-cycle.sh` 4 times on the worktree, once under shell `time`.
**Baseline:** whole digest 7.34 s real, section 7c "took 6 s" (this review, 2026-12-15, warm cache)
**Evidence:**
```
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
```
**Legibility-target:** for-orchestrator-synthesis

This agrees with the author's record (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md`, "Scan cost, for the roadmap": 7 to 9 s warm on 77 `.git` entries). The checkout now has 70 entries and measured 6 s. The digest without 7c takes about 1.3 s. The section prints its elapsed seconds, so the 2026-09-27 override-log trigger ("revisit if a real checkout exceeds ~10 s per snapshot") can be read off any digest. The first finding above accounts for about 0.8 s of this. The rest is the walk the roadmap item already names. The cost is cold-path and has an owner, so this is not a fix-round item.

**Recommendation:** None beyond the roadmap entry the author recorded. If the first finding is fixed, update that bullet's per-checkout figure.

#### `ges_recorded` reads every cycle record oldest first, each digest

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:112`
**Move:** What's the size of N?
**Classification:** Micro (one `realpath` fork and one `grep` per cycle record) / Cold path (once per digest)
**Confidence:** Medium
**Verified by:** execution for the grep part: a loop of the same `grep -qE` over the 40 files took 0.13 s. I did not time `rawfile`'s `realpath` fork separately. The ordering comes from reading the code.
**Baseline:** 0.13 s for 40 cycle records (this review, 2026-12-15), excluding the `realpath` forks
**Evidence:**
```
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```
**Legibility-target:** for-author

The glob expands in name order, which is date order, oldest first. Every cycle record written before 7c shipped holds no hash line, so even after the first recorded hash the loop forks twice for each of those older files before it reaches a match. N is the number of cycle records, which grows by one per iteration. At the current rate it stays well under a second for a long time. (The task hint said this reads the questions files' history. It does not: it reads the cycle records in the working tree.)

**Recommendation:** Optional: iterate newest first (for example, read the glob into an array and walk it backwards), so that once a record holds a hash line the check costs one file. No action is needed for this merge.

#### The differential test is about half of the test file's run time; the 150-case cap bounds it

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:216-217`
**Move:** What's the size of N?
**Classification:** Micro (two `dev-cycle.sh` processes per case, plus a scan on each write case) / Cold path (test suite)
**Confidence:** High
**Verified by:** execution: `timeout 600 bats --timing test/scripts/git-exec-state.bats`, 12/12 ok.
**Baseline:** test 6 took 29.6 s for 116 cases, out of 57.3 s for the file (this review, 2026-12-15)
**Evidence:**
```
    # The revisit trigger of this test's run time (docs/reviews/override-log.md, 2026-12-15): past 150 cases it moves to its own file.
    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }
```
**Legibility-target:** for-orchestrator-synthesis

The cost is linear at about 255 ms per case. At the cap of 150 cases it would be about 38 s, so the detector bounds growth. This is my reading of the fact-check summary's "Unverifiable" item: the override-log row says "47 to 52 s of about 90 s", while I measured 29.6 s of 57.3 s, in line with r2 and r3's "about 30 s of 70 s". The row overstates the figure for this host and load. That is a loop-record wording issue only.

**Recommendation:** If the override-log row is touched again, quote a measured figure with its date. No code change.

## Fact-check caveats in this domain

- **`cc-exit-scan.sh:192-193`, untagged scan "as before" (Mostly accurate, r1 and r3).** The reorder at `:1047-1055` does not add a read. On main, the loop called `_snap_dotgit "$f"`, which calls `_snap_dotgit_target` internally, and then `_snap_dotgit_target "$f"` again. At HEAD it calls `_snap_dotgit_target` and then `_snap_dotgit`. The calls are the same, in a different order. Measured: the untagged snapshot takes 3.71 s with this branch's scan against 3.65 s with main's (4 interleaved rounds, within noise), and the outputs are byte-identical. The changed oversized-`.git` message is a diagnostic-wording matter for the launcher's reviewer, not a performance finding.
- **"Unverifiable: 47 to 52 s of about 90 s"**: measured. See the fourth finding.
- **Scan-cost cold-cache figure (r2: unverifiable).** I did not drop caches, because that is a host-wide action on a shared machine. My warm numbers (6 s for section 7c) are consistent with the recorded 7 to 9 s on 77 entries.

## Endorsements

- The baseline mode reads `check_answer` first and returns on every outcome other than `keep` plus a matching heading, before `ges_load` or the scan. A declined or refused run therefore costs about one `--check-answer` (0.31 s measured against 0.34 s). [read: scripts/lib/git-exec-state.sh:130-153]
- The untagged (launcher) scan's records are byte-identical to the default branch's. [fact-check: cc-exit-scan.sh:192-193 — Mostly accurate (untagged records byte-identical, executed)]
- On this checkout's 741 records, the post-scan pipeline (`GES_PERL`, `sort -u`, `sha256sum`, `ges_split`'s single awk pass) runs in milliseconds and is linear in the record count. All of section 7c's cost is the scan's walk. [unverified — submitted as claim: `scripts/lib/git-exec-state.sh:57-58,67-70,72-78`; measured here at 0.007 s for the perl filter and 0.001 s for the hash]
- The differential test's run time has an enforced ceiling: the test fails past 150 cases. [read: test/scripts/git-exec-state.bats:216-217]

## Routed claims

- [unverified — submitted as claim] `devcontainer-config/cc-exit-scan.sh:1047-1055` with `scripts/lib/git-exec-state.sh:32-58`: the repeated worktree-context walks in the first finding never change section 7c's hash. `GES_PERL` drops the context field, and the duplicated records (common-dir config, hooks, hook files) are not under the worktree's private dir, so they are neither dropped by the worktree rule nor split into distinct output lines. It follows that the 7c hash on this checkout does not depend on `find`'s readdir order. A fact-check run could test this by snapshotting a repo where an embedded repo's `.git` sorts before and after its worktrees' `.git` files, and comparing hashes.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Tag mode re-walks an embedded repo's common git dir once per linked-worktree context when those `.git` files sort first (+0.82 s, +18% of the snapshot here; O(W)) | Low | `devcontainer-config/cc-exit-scan.sh:202-203` | High |
| 2 | Section 7c is about 82% of the digest (6 s of 7.3 s); already handed to the roadmap | Informational | `scripts/dev-cycle.sh:813` | High |
| 3 | `ges_recorded` scans cycle records oldest first, two forks per file each digest | Informational | `scripts/lib/git-exec-state.sh:112` | Medium |
| 4 | The differential test is 29.6 s of 57.3 s; the 150-case cap bounds it; the override-log figure overstates it | Informational | `test/scripts/git-exec-state.bats:216-217` | High |

## Overall Assessment

The change is cold-path throughout. Its one real cost is the tag-mode scan the digest now runs every cycle. That is a deliberate, measured choice the author handed to the roadmap with a visible per-digest timer, and I agree with not cutting it in this unit. The branch does not slow the launcher's exit scan: it does the same reads and produces identical output, with timing within noise. The baseline mode reaches the scan only on an accepting answer. The one new structural inefficiency is that tag mode re-walks an embedded repo's shared git dir once per linked worktree when the walk order puts those worktrees first (measured +18% of the snapshot on this checkout, growing linearly with such worktrees). It is fixable in place with a two-pass ordering of the embedded-repo loop and belongs with the existing scan-cost roadmap item. None of the findings blocks the handoff for merge. Nothing here needs further profiling, except a cold-cache figure if the roadmap item wants one.

No process I started is still running. Every probe ran in the foreground under `timeout`, and a `ps` check after the last one showed none. No file in the worktree was changed except this report. Probe files are under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/perf`.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-final.md, structured per the performance-reviewer skill.
- Answered: yes
- Out of scope: the correctness and security meaning of worktree contexts in tag mode (only their walk cost is judged here); the oversized-`.git` message wording (the launcher's reviewer); a cold-cache measurement (dropping caches is a host-wide action on a shared machine).
- Escalate: the routed claim that the hash does not depend on `find`'s readdir order (to code-fact-check); finding 1, for the roadmap's scan-cost item.
- Questions I would have asked: none
- Decisions I made: treated the digest as a cold path (once per cycle, not latency-sensitive), which caps finding 1 at Low; measured by interleaved A/B runs because other sessions loaded the host.
