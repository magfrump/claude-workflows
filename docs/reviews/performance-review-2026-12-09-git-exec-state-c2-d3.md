Commit: 1681d9e4

# Performance Review — feat/git-exec-state-c2 (dispatch 3, final confirming pass)

**Scope:** `git diff e9e38cce...HEAD` (full branch, docs/reviews/ excluded); focus on what 1681d9e4 added (`ges_objection`, `GES_FILE_AWK`, `GES_ENTRY_AWK`)
**Date:** 2026-12-09
**Based on:** Stage 1 merged fact-check summary (reports `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d3-r{1,2,3}.md`), via the review's shared.md

Prior performance rows C1, C16 and C18 (docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md) are known and not re-raised. Nothing in the fact-check summary verifies or refutes a performance claim. The Stage 1 incorrect verdict (the `**Answer:1:**` shape) is about correctness, not cost, and does not bear on this review.

## Data Flow and Hot Paths

Dispatch 3 changes only the baseline-writing path: `dev-cycle.sh --git-exec-baseline Q-NNN` → `ges_run ges_baseline` (scripts/dev-cycle.sh:238). The owner or the cycle runs this once per answered git-exec-state entry. It is the only caller of `ges_objection` (grep of scripts/). The digest's section 7c (`ges_section`) does not touch the new code. **Path temperature: cold.** It is an owner-triggered, one-shot CLI mode, not per-iteration digest work. It also does not block a latency-sensitive operation.

Data size: main's `docs/human-author/` holds 36 entries (245,836 bytes), 27 of them `answers-*`. They are added at about 2–11 per month (first-parent adds: 11 in 2026-09, 5 in 2026-10, 2 in 2026-11, 3 in 2026-12 so far). Growth is linear and unbounded, with no cap and no archive.

What dispatch 3 changed in cost: the previous `ges_seen_files` read the answers rows from `ANS_ROWS`, which `answers_index` had already built in memory. The new `ges_objection` keeps that index call (for `ANS_BAD`), then lists `docs/human-author/` again and re-reads every answers file through `main_file`: a `main_entry` `git ls-tree`, a `git cat-file`, and one awk pass with `GES_FILE_AWK`.

Measured (probe at `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-07-git-exec-state-c2/perf/probe-d3.txt`, this host, 2026-12-09, main's tree, ID Q-434):

| Step | Wall time |
|---|---|
| `answers_index`, cold | 1.008 s |
| `answers_index`, warm (cache hit) | 0.000 s |
| `$(check_answer Q-434)` (subshell; `ANS_FOR` empty afterwards) | 1.430 s |
| `ges_objection`, index cold | 2.292 s |
| `ges_objection`, index warm | 1.312 s (5 runs: 5.102 s, about 1.0 s each) |

So baseline mode now spends about 1.4 s + 2.3 s ≈ 3.7 s reading answers, against about 2.4 s before dispatch 3. `GES_FILE_AWK` is linear per line: one `match` loop over the `Q-` tokens on each line. It has no super-linear shape.

## Findings

#### F1 — Baseline mode builds the answers index twice because both readers run in command-substitution subshells

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:171`, `:189` (with `:148`)
**Move:** Hidden multiplication / question the cache
**Classification:** Macro (whole index rebuilt; cost grows with the number of answers files and the commit history under docs/human-author/) / Cold path (owner-run `--git-exec-baseline`)
**Confidence:** High
**Baseline:** `answers_index` cold build 1.008 s, measured by the probe above on main's tree, 2026-12-09
**Legibility-target:** for-author

Evidence:
```
  out="$(check_answer "$1")"
```
```
  l="$(ges_objection "$1")" && rc=0 || rc=$?
```
```
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
```
`answers_index` caches per `MAIN_SHA` in `ANS_FOR`. Both `check_answer` (which calls `answers_index` at dev-cycle-read.sh:1435) and `ges_objection` run inside `$(...)`, so each builds the index in a child shell and throws it away. The probe shows `ANS_FOR` is empty after `$(check_answer …)`. The cost is about 1.0 s of duplicated work: two `git log` walks over docs/human-author/ history, plus one read of every answers file. It grows with that history. Before dispatch 3 the index was also built twice, so this is not new. Dispatch 3 keeps the second build and adds F2 on top of it. The repo already has the fix: `scripts/lib/board-collect.sh:211` and `scripts/lib/rubric-check.sh:332` warm the cache in the parent shell before their `$(check_answer …)` calls ("so each $(check_answer) reuses it (about 4-5x per call, measured)").

**Recommendation:** In `ges_baseline`, call `answers_index || :` once before `out="$(check_answer "$1")"`, as board-collect.sh does. Both subshells then inherit the built index. A failure still surfaces through `check_answer`'s own skip and through `ges_objection`'s exit 2. Optional; the path is cold.

#### F2 — `ges_objection` re-reads every answers file the index has just read

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:150-157`
**Move:** Work that moved to the wrong place (an in-memory row read became a per-file git read)
**Classification:** Micro per file (one `ls-tree` + `cat-file` + awk ≈ 37–48 ms each, from 1.0–1.3 s over 27 files) / Cold path (owner-run `--git-exec-baseline`)
**Confidence:** High
**Baseline:** `ges_objection` with a warm index 1.312 s (5-run mean about 1.0 s), measured by the probe above, 2026-12-09
**Legibility-target:** for-author

Evidence:
```
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
    main_file "$p" "$GES_SEEN_OPT$(printf 'BEGIN { id = "%s" }' "$1")$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
```
`answers_index` has already listed `docs/human-author/` and run `main_file` on each answers file with `ANSWERS_FILE_AWK`. `ges_objection` lists the directory again and runs `main_file` on each file a second time with a different awk program. The program differs because it must see lines `ANSWERS_FILE_AWK` does not emit, such as `**Q-NNN:** no` and lines that only mention the ID. This adds about 1 s today, and it grows linearly as answers files accumulate (about 5 per month on recent months). The cost is a second git object read per file, not an algorithmic change. The probe gives about 1.0–1.3 s for 27 files, roughly 37–48 ms each. At that rate, 200 files would take roughly 7–10 s for a run the owner starts by hand. That is acceptable for a one-shot command. Fusing the two passes would mean changing the shared reader lib's `ANSWERS_FILE_AWK` contract, which other callers use. That costs more than it saves.

**Recommendation:** No change now. If `--git-exec-baseline` ever exceeds about 10 s, or answers files pass about 150, emit "mentioned" rows from the index pass so that one read serves both.

## Endorsements

- `GES_FILE_AWK` and `GES_ENTRY_AWK` are single forward passes per file. The only inner loop is `while (match(s, /Q-[0123456789]+/))`, which advances past each token and is linear in line length. `[read: scripts/lib/git-exec-state.sh:114-142]`
- `ges_objection` returns at the first objecting line (`return 0` inside the read loop), so a declining run does not read the files after the first objection. `[read: scripts/lib/git-exec-state.sh:154-156]`
- The dispatch-3 change does not touch the digest's per-iteration section 7c (`ges_section`). `ges_objection` has one caller, `ges_baseline`, and its one caller is `dev-cycle.sh:238`. `[read: scripts/lib/git-exec-state.sh:147-201; grep of scripts/ for ges_objection|ges_baseline]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Answers index built twice in baseline mode (subshells drop the `ANS_FOR` cache); about 1.0 s duplicate | Low | `scripts/lib/git-exec-state.sh:171,189` | High |
| F2 | `ges_objection` re-reads every answers file the index just read; about 1.0–1.3 s, linear in file count | Informational | `scripts/lib/git-exec-state.sh:150-157` | High |

## Overall Assessment

Dispatch 3 adds no performance risk to the digest. All of its new work is in the cold, owner-run `--git-exec-baseline` mode. The answers-reading cost there grows from about 2.4 s to about 3.7 s on main's 27 answers files, and it scales linearly with them. Both findings can be fixed in place. F1 is a one-line warm-up with repo prior art and recovers about 1.0 s. F2 is the price of reading lines the shared index does not keep, and it is reasonable to leave for now. No profiling beyond the probe is needed. C18 (the 0.7 s per-iteration re-walk in section 7c) is still the only performance item on a per-iteration path, and this commit leaves it unchanged.

## Goal-Alignment Note

The branch's goal is a section-7c digest of git exec state, and a baseline written only once the owner accepts it (Q-434 [2]). Dispatch 3's goal is to read every objection, so that the baseline is never written over one (A12/A14). The new per-file re-read (F2) is the direct cost of that goal: an objection outside `ANSWERS_FILE_AWK`'s grammar can be seen only by reading the file again. This cost serves the stated aim and is not drift. Neither finding should hold the merge. F1 is a cheap optional fix, and F2 is a deliberate trade.
