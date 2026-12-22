Commit: c74f03ff

# Performance Review — feat/git-exec-state-answer-filter (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files), worktree `/workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter`
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report.md` (Stage 1, 54 claims), plus measurements taken for this review (listed under each finding; scripts in the scratch dir `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p1-perf/`)

## Data Flow and Hot Paths

- **Section 7c** (`scripts/dev-cycle.sh:809-812`) runs once per dev-cycle digest: `ges_run ges_section` → `ges_load` (sources the scan) → `ges_snapshot` (cc-exit-scan.sh `git_exec_snapshot` in tag mode over the main checkout: walks the git dir, every linked worktree's private dir, and every `.git` under the working tree found by one `find -P $ws -mindepth 2 -name .git`) → `GES_PERL` filter → `sort -u` → `ges_hash` / `ges_split` / `scan_diff` / `cmp`. Path temperature: **warm/cold** — a few times an hour at most, but an agent waits on it synchronously, and its input is the whole working tree (large data).
- **`--git-exec-baseline`**: one `check_answer`, then (only when it prints `keep` and the heading pins) one snapshot and one write. Cold: once per accepted change.
- **Launcher exit scan** (untagged `git_exec_snapshot`): changed only by the tag-mode plumbing (`_snap_add`, `_snap_once`).
- **Data sizes on the real checkout, measured 2026-12-14** (`/workspace`): 77 `.git` entries under the working tree (43 in `external/`, 21 in `.worktrees/`, 10 in `runs/`, 3 in `.claude/`); the tag-mode snapshot is 762 raw records in 39 contexts, 585 after `GES_PERL`; 40 cycle records for `ges_recorded`.

## Findings

#### 1. Section 7c is ~85–90% of the digest's wall time, and grows with every embedded repo and worktree in the checkout

**Severity:** Medium
**Location:** `scripts/dev-cycle.sh:812`; `scripts/lib/git-exec-state.sh:64-67`; `devcontainer-config/cc-exit-scan.sh:1044`
**Evidence:**
```
else rec=0; ges_recorded && rec=1; ges_run ges_section "$rec" || true; fi
```
```
  git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" config "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" \
```
```
    _snap_find "$list" "$_snap_ws" -mindepth 2 -name .git
```
**Move:** Find the work that moved to the wrong place (the launcher's once-per-session scan now runs per digest); what's the size of N
**Classification:** Macro (cost linear in `.git` entries and records under the checkout) / Cold-warm path over large data (per digest, whole working tree)
**Confidence:** High (measured)
**Baseline:** full digest of `/workspace` with this branch's `dev-cycle.sh`, 2026-12-14, 16-core WSL2 host: sections 1–7b finished at 1.41 s, section 7c ended at 13.86 s (one run, per-heading timestamps); `ges_run ges_section 0` alone 9.0 / 7.6 / 7.2 s on three warm runs; the first, cold-cache `ges_snapshot` took 19.75 s.

Before this branch the digest of `/workspace` takes about 1.4 s; section 7c adds 7–20 s, roughly 6–14× the rest of the digest. Almost all of it is the scan's walk: `find` alone over the tree is 0.71 s, `GES_PERL` 0.017 s, hash/split/`scan_diff` under 0.02 s each. An instrumented run put about 5.7 s of the 7.9 s total in the embedded-repo pass (`_snap_dotgit`, 78 calls, about 70–90 ms per `.git` entry, mostly forked `cd`/`pwd`/`printf %q`/`sha256sum`/`find` per repo). So the cost scales with the number of `.git` entries in the checkout: every build-loop worktree, every repo cloned under `external/` or `runs/`, adds about 0.1 s per digest. The standard loop worktrees (21 of the 77) are walked in full and then dropped by `GES_PERL` (`git-exec-state.sh:39-47`), so their walk cost buys nothing in the output. The cost is not a correctness problem and at a few digests an hour it is tolerable, but nothing in the digest makes it visible.

**Recommendation:** Keep the walk (the embedded repos are the threat surface), but (a) print the section's elapsed seconds on its last line, or note it in the header next to "reads the main checkout's whole working tree", so growth shows up in the digest rather than as an unexplained slow cycle; (b) if it needs cutting, the cheapest target is the 21 standard-layout loop worktrees that are walked and then discarded — but that moves the layout decision out of `GES_PERL` into the scan, which is a security-relevant change, so do it only with that review. Speculative saving for (b): about a quarter of the walk (21/77 entries), unmeasured.

#### 2. The differential corpus makes this test file a ~90–126 s serial floor for the suite

**Severity:** Low
**Location:** `test/scripts/git-exec-state.bats:144-207` (test 6), `:2`
**Evidence:**
```
# @category fast
```
```
    for a in "${shapes[@]}"; do
```
**Move:** Count the hidden multiplications (114 cases × 2 `dev-cycle.sh` processes × a fresh commit history each)
**Classification:** Macro (linear in corpus size) / Cold path (test suite)
**Confidence:** High (measured)
**Baseline:** `bats --timing test/scripts/git-exec-state.bats` on 2026-12-14: 11/11 pass, total ≈ 90 s; test 6 = 52.5 s (58%), test 2 = 18.8 s, the other nine 1.4–3.7 s each.

Per-case components measured in a scratch repo built like `setup()`: `--check-answer Q-001` 51–64 ms; `--git-exec-baseline` on a writing case 294–389 ms (it takes a snapshot), on a declining case 55–62 ms; a `git commit` ≈ 5 ms. So the 64 writing cases spend about 21 s in snapshots alone, roughly 40% of test 6; the rest is per-case process startup, the 3–4 commits `entry`/`ans` make, and bats `run`. `scripts/run-tests.sh` runs tests inside one file serially even under `--jobs` (`--no-parallelize-within-files`), and its own header says the slowest file bounds the speedup, so this file sets a ~1.5–2 min wall-time floor for a parallel run. The `@category fast` tag ("pure function tests, <1s each" in `scripts/run-tests.sh:26`) also misdescribes it, though `dev-cycle.bats` and others carry the same tag on script-level tests, so that is a repo-wide convention rather than this branch's slip. The cost is proportionate to what the differential property needs; only its placement is not.

**Recommendation:** Cheapest change that keeps every case on its own commit: move the corpus (test 6) into its own `.bats` file (or two — the shapes loop of 66 cases, and the rest), sourcing a shared helper for `entry`/`ans`/`afile`/`both`, so `run-tests.sh --jobs` runs it beside test 2 and the rest instead of after them. That cuts this file's floor from ~90 s to ~53 s (or ~30 s with two corpus files) without changing a case. Optionally tag the corpus file `slow`.

#### 3. `ges_recorded` scans every pre-7c cycle record, oldest first, on every digest

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:112`
**Evidence:**
```
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```
**Move:** What's the size of N
**Classification:** Micro (two forks per record: `realpath`, `grep`) / Cold path
**Confidence:** High
**Baseline:** 0.131 s for 40 cycle records in `/workspace`, measured 2026-12-14 (returns 1: no record holds a hash line yet).

The glob sorts oldest first and every record written before 7c landed lacks the hash line, so even after the first record carries one, each digest forks through all older records before finding it; the count grows by one per cycle. Negligible today.

**Recommendation:** Iterate newest first (for example over a reversed array of the glob), so a digest after the first recorded hash stops on its first file. Not needed before merge.

#### 4. A digest interrupted during 7c leaves its temp dir behind

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:151`
**Evidence:**
```
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
```
**Move:** Trace the memory lifecycle
**Classification:** Micro / Cold path
**Confidence:** Medium
**Baseline:** no baseline available — flagged as speculative

`ges_run`'s directory is removed only on the normal path; `dev-cycle.sh`'s EXIT traps (`:467`, `:677`) do not name it. 7c is now the digest's longest section (finding 1), so a Ctrl-C or `timeout` kill is most likely to land inside it, leaving the snapshot files (tens of KB) under `$TMPDIR`. On normal runs cleanup was verified: three `ges_run ges_section` runs and one full digest under a private `TMPDIR` left nothing behind.

**Recommendation:** Optional: register the dir in the existing EXIT trap, or accept the leak (small, under `$TMPDIR`).

## Coverage note (for orchestrator synthesis)

- **Legibility-target:** for-orchestrator-synthesis. Not reviewed for performance: the research docs, `SKILL.md`, `install.sh` (+3 lines, image build time, not run), and `check_answer`'s own cost (unchanged code, called once per `--git-exec-baseline`; measured 51–64 ms in a small repo).
- The `GES_PERL` pass is linear in records (`%by` grouping, one pass per context; 0.017 s for 762 records). `ges_split`, `ges_hash` and `scan_diff` are linear awk/sha passes (≤0.013 s each). No finding there.

## Endorsements

- The tag-mode plumbing adds no measurable cost to the untagged launcher scan: on `/workspace`, untagged `git_exec_snapshot` took 7.71 / 7.32 s on this branch against 7.46 s with main's `cc-exit-scan.sh`, and the two outputs (642 records) were byte-identical. Tag mode itself took 8.86 / 7.39 s (≤ +15%, 762 records). [unverified — submitted as claim]
- `ges_baseline` takes the expensive snapshot only after `check_answer` prints `keep` and the heading matches; declines and refusals cost one `check_answer` (55–62 ms in the scratch repo, against 294–389 ms for a write). [read: scripts/lib/git-exec-state.sh:124-147]
- `ges_run` and the scan's `_snap_tmp` leave no temp files on normal runs: three `ges_run ges_section` runs and one full digest under a private `TMPDIR` left nothing behind. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Section 7c is ~85–90% of digest wall time (7–20 s on `/workspace`), linear in `.git` entries | Medium | `scripts/dev-cycle.sh:812` | High |
| 2 | Differential corpus makes the test file a ~90 s serial floor; split it into its own file | Low | `test/scripts/git-exec-state.bats:144-207` | High |
| 3 | `ges_recorded` scans all old cycle records oldest first | Informational | `scripts/lib/git-exec-state.sh:112` | High |
| 4 | Interrupted digest leaks `ges_run`'s temp dir | Informational | `scripts/lib/git-exec-state.sh:151` | Medium |

Legibility-target for findings 1–4: for-author.

## Overall Assessment

The new code is not where the time goes: the perl filter, split, hash and diff are linear and finish in tens of milliseconds. The cost is structural and inherited. Running the launcher's whole-checkout scan on every digest makes it the digest's dominant step: on the real checkout it adds 7–20 s against a 1.4 s baseline, and it grows by about 0.1 s for each worktree or cloned repo. At the stated cadence that is acceptable and nothing blocks merge. The one change worth making in the fix round is cheap and test-only: move the 114-case corpus into its own file so the suite's parallel runner is not held up behind it. The 7c cost should also be made visible in the digest so its growth gets noticed. All timings come from one WSL2 host on 2026-12-14 with a few runs each; a cold cache roughly doubled the first snapshot.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p1.md, structured per the performance-reviewer skill.
- Answered: yes
- Out of scope: the accept rule's correctness and residuals (security/API critics); install.sh image staging was not run.
- Escalate: nothing
- Decisions I made: measured against the live `/workspace` checkout read-only (snapshot and digest only, no `--git-exec-baseline` there; confirmed no `cw-git-exec-state` was written); ran the full digest of `/workspace` with this branch's script to get section timings.
