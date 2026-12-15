Commit: 553328f2

# Performance Review: feat/answers-file-range-line

**Scope:** whole branch, `git diff main...HEAD` at 553328f2. Code under review: `scripts/lib/dev-cycle-read.sh` (ANSWERS_FILE_AWK, answers_index, ans_names, entry_at, check_answer). Docs, skill and test changes carry no runtime cost.
**Date:** 2026-12-14
**Based on:** the shared context file shared-p1-s2.md, including this pass's code-fact-check results (41 claims, no behavioural defect). I also ran my own timing probes.

**How I measured.** I copied `scripts/` at main (069c1fe3) and at 553328f2 with `git archive | tar -x` into my scratch directory. Both copies ran against a `git clone --shared` of /workspace in that directory. The repository checkout was not modified (`git status` is clean). The machine is 16 cores at load average 7 to 9, shared with other sessions, so repeat runs spread by about ±15%. A difference smaller than that is reported as "not distinguishable".

Real data on main:
- 28 answers files.
- `answers_index` builds about 170 ANS_ROWS rows from them.
- `questions.md` is 17 KB with 4 open entries.
- `questions-archive.md` is 1.73 MB with 437 entries.
- 30 first-parent commits touch `docs/human-author/`.

For the range cases I added commits to the scratch clone's `main`:
- **perf-range:** 20 open entries Q-480..499 plus `answers-perf.txt` holding `Q-480..499: [1]`, which takes the keep path through entry_at.
- **perf-range-absent:** the same answers file committed before the entries, which takes the row-24 path. entry_at finds the entry in neither file.
- **perf-single:** the same 20 entries, each with its own single line.

## Data Flow and Hot Paths

`check_answer ID` does three things for every call, before and after this branch:
1. Reads `questions.md` and `questions-archive.md` from main with `git cat-file | awk`.
2. Builds `answers_index` once per MAIN_SHA per shell, or reuses it.
3. Walks every ANS_ROWS row with `IFS=$'\t' read <<<"$row"`.

Who calls it:
- **`dev-cycle.sh --check-answer`** loops over its arguments in one process. It calls `check_answer` directly, with no `$(...)`, so one index serves all IDs. Separate invocations rebuild the index.
- **The board** (`board-collect.sh:212`), `rubric-check.sh:333` and `approval-reask-scan.sh:297` warm the index in the parent shell, then call `$(check_answer)` once per entry. Each call runs in a subshell, so anything cached inside the call is lost when it returns.
- **`build-loop.sh`** `approval()` and `file_cleared` call it once per gated entry.

None of these is a request path. The board and the cycle run on a person's or a loop's cadence, so call frequency is tens per run. The path is warm, not hot.

What the branch adds:
- **ANSWERS_FILE_AWK:** two more regex tests per unfenced line that is not a single answer line.
- **answers_index:** one more field per row, and the `%H` in the log format with two more parameter expansions per commit header.
- **check_answer's row walk:** a `[[ "$id" == "~" ]]` test and an `ans_names` call per row, in two loops.
- **entry_at:** one or two `git cat-file blob | awk` reads at commit K, for each range row that reaches an *open* entry with R keep, drop or done.

### Measured costs per operation

| Operation (real data) | main | 553328f2 |
|---|---|---|
| `dev-cycle.sh --check-answer Q-458`, one process, ×10 | 3.47 s and 4.06 s | 3.59 s and 4.68 s (not distinguishable) |
| `answers_index` rebuild, ×5 (two runs) | 1277 and 1411 ms | 1410 and 1602 ms (about 255 to 320 ms each, not distinguishable) |
| warm `$(check_answer)` on 4 real open entries, ×20 | 1104 and 1189 ms | 1210 and 1287 ms |
| same, ×40, three alternating runs | 2266, 2168, 3078 ms | 3189, 2462, 2696 ms (about 55 to 80 ms per call either way, not distinguishable) |
| archive blob read plus ANSWER_AWK parse | 12 to 13 ms each | same |
| `questions.md` blob read plus parse | 2 to 4 ms each | same |

### Measured entry_at and 20-entry runs

| Run | Result |
|---|---|
| `entry_at`, entry found in `questions.md` at K | 2.5 to 4.6 ms per call |
| `entry_at`, entry found in the archive at K | 14 to 19 ms per call |
| `entry_at`, entry in neither file (row 24) | 22 to 48 ms per call |
| 20-entry board-style run, 60 warm `$(check_answer)` calls, perf-single | main 3588 / 3504 ms; branch 4410 / 4039 ms; a later rerun of 40 calls ×3: main 2531, 2455, 2651 ms; branch 2392, 2692, 2618 ms (not distinguishable) |
| same, perf-range | main 3511 / 3984 ms (prints `open`); branch 3945 / 3882 ms (prints `keep`), about +0 to 7 ms per call |
| same, perf-range-absent | main 3190 / 3358 ms (prints `open`); branch 5242 / 4977 ms (prints the row-24 skip), about +27 to 34 ms per call |

## Findings

#### F1. The row-24 path of entry_at re-reads the 1.7 MB archive at K for each entry and adds about 30 ms per entry it refuses

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1478-1485` (entry_at) and `:1558` (its call in check_answer)
**Move:** Count the hidden multiplications; question the cache
**Classification:** Micro (a fixed extra blob read per entry) / warm path (once per open owner entry per board or cycle run, not a request path)
**Confidence:** High (measured)
**Baseline:** 3190 ms for 60 warm `$(check_answer)` calls over 20 open entries on main (scratch clone, perf-range-absent, 2026-12-14). The same calls took 5242 ms on 553328f2.
**Measured or reasoned:** measured
**Evidence:**
```
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
    case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac
```
```
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a"; return; }
```
(excerpt ends at :1558; the enclosing check_answer() continues to :1580, read in full)

**What gets slow.** The cost depends on where entry_at finds the entry at K:
- **In `questions.md` (the common case: an entry filed and then answered):** entry_at returns after the 17 KB file. That adds 2.5 to 4.6 ms per entry, which is not distinguishable from noise end to end.
- **In the archive, or in neither file:** it also parses the 1.73 MB archive. The row-24 skip costs 22 to 48 ms per entry. Across 20 entries a range reaches, that is about +0.5 to 0.6 s per board or cycle run. Measured: 60 calls took 3190 → 5242 ms and 3358 → 4977 ms. The archive grows with every archived entry, and this cost grows linearly with it, at about 7 ms per MB.

**Is a per-(K, file) cache worth its lines?** No.
- The board, rubric-check and approval-reask-scan call `$(check_answer)` in a subshell, so a cache filled inside check_answer is gone when the call returns. The lib already works around the same loss for answers_index by warming it in the parent.
- Inside one call, entry_at runs only for range rows that reach this one ID. A single range per entry, the real case, gives one entry_at call, so there is nothing to reuse.
- The gain would land only on the rare row-24 path, about 30 ms per entry. The per-call baseline of 55 to 80 ms is dominated by reading main's archive in the entry lookup, which already happens on every call.

**Recommendation:** Leave it as is. If the archive passes about 10 MB, the cheaper fix is a parent-warmed memo keyed on the blob id of K's two questions files. It would serve every entry at once. Do not add a per-call cache: it would never be hit.
**Legibility-target:** for-orchestrator-synthesis (no change asked)

#### F2. ans_names per row costs about 5 µs per row; the pre-existing here-string `read` (about 28 µs per row) dominates the walk

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1468-1474` (ans_names), `:1521`, `:1535-1541`
**Move:** Ask "what's the size of N?"; count the hidden multiplications
**Classification:** Micro (constant per row) / warm path (per row × per entry queried)
**Confidence:** High (measured)
**Baseline:** 138, 147 and 142 ms to walk 5000 synthetic ANS_ROWS rows once with the base loop (`read` plus string compare), micro.sh in the scratch directory, three runs on 2026-12-14
**Measured or reasoned:** measured
**Evidence:**
```
    IFS=$'\t' read -r id p l res d c k t <<<"$row"
```
```
    ans_names "$id" "$a" || continue
```
```
  [[ "$1" != "$2" ]] || return 0
  [[ "$1" == *..* ]] || return 1
```
(excerpt ends at :1470; the enclosing ans_names() continues to :1474, read in full)

**Cost of the walk, 5000 rows, one pass, three runs:**

| Loop variant | Time |
|---|---|
| base loop (`read` plus string compare) | 138 / 147 / 142 ms |
| `read` plus ans_names (the branch) | 169 / 178 / 162 ms |
| exact-ID test inlined before ans_names | 155 / 165 / 142 ms |
| all-range rows with real arithmetic | 133 to 147 ms |
| prefix filter on the raw row before `read` | 30 / 36 / 31 ms |

**Size of N.**
- **Today:** about 170 rows, built over three months (2026-09-17 to 2026-12-14). The function call adds about 1 ms to a 55 to 80 ms call, which cannot be seen end to end (see the 40-call runs above).
- **5000 rows, 40 entries:** the branch adds about +1 s to a pre-existing walk of about 5.7 s.
- **Growth:** at the current rate, thousands of rows are years away.

**Is the call overhead itself measurable?** Yes, at about 5 µs per row: 20 to 35 ms per 5000 rows. It is not worth fixing on its own, because inlining the exact-ID test recovers only part of it. The real per-row cost is the `<<<` here-string `read`, which predates this branch.

**Recommendation:** No change now. If ANS_ROWS ever reaches thousands of rows, filter the raw row before `read`:
```
[[ "$row" == "$a"$'\t'* || "$row" == *..*$'\t'* || "$row" == "~"$'\t'* ]] || continue
```
It is about 4.5× faster than the base loop and also removes most ans_names calls. It is safe as a pre-filter: a row it lets through only because the path holds "..", for example a file `answers-..`, is still rejected by ans_names.
**Legibility-target:** for-orchestrator-synthesis

#### F3. Coverage note: the range and near-line regexes scale linearly under mawk, with no pathological input found

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1266`, `:1275`
**Move:** Serialization tax (parsing input with a parser that may be slow on adversarial input)
**Classification:** Micro / cold (once per answers file per MAIN_SHA, in answers_index)
**Confidence:** High (measured)
**Baseline:** 39 ms for main's ANSWERS_FILE_AWK over a single 1 MB line `Q-<digits>x`, the slowest base case (patho.sh in the scratch directory, 2026-12-14)
**Measured or reasoned:** measured
**Evidence:**
```
  if (match(t, /^Q-[0123456789]+\.\.(Q-)?[0123456789]+:/)) {
```
```
  if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-)?[0123456789]|:)/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; next }
```
(excerpt ends at :1275; the enclosing awk program continues to :1282, read in full)

**Inputs tried, each a single long line:** `Q-` plus digits, `Q-1` plus dots, `Q-1` plus blanks then `.`, `Q-1..` plus digits then `:`, `Q-1` plus hyphens, and dots broken by blanks. A file of 1000 lines of 1000 dots was also tried.

| Line size | main | 553328f2 |
|---|---|---|
| 1 MB | 4 to 39 ms | 6 to 88 ms |
| 4 MB | not run | 30 to 352 ms |
| 100 KB | not run | 2 to 25 ms |

Four times the input takes about four times the time, so the cost is linear with no backtracking blow-up. Each regex has one alternation and no nested quantifiers. Real answers files are small: all 37 files under `docs/human-author/` total 246 KB.
**Recommendation:** None.
**Legibility-target:** for-orchestrator-synthesis

#### F4. Coverage note: answers_index and a single check_answer show no cost difference on real data

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1323`, `:1327`, `:1346`
**Move:** Find the work that moved to the wrong place
**Classification:** Micro / cold (once per MAIN_SHA per shell)
**Confidence:** Medium. The difference is below the noise on a loaded machine; a quiet machine might resolve a few ms.
**Baseline:** 1277 ms for 5 answers_index rebuilds on main's real data (harness.sh, 2026-12-14)
**Measured or reasoned:** measured
**Evidence:**
```
        --no-textconv --no-ext-diff --name-only -z --format='%x01%cs %H' "$MAIN_SHA" -- docs/human-author/ \
```
```
      if [[ "$t" == $'\001'* ]]; then d="${t#$'\001'}"; k="${d#* }"; d="${d%% *}"; continue; fi
```

**Results.**
- `answers_index`: main 1277 and 1411 ms per 5 rebuilds; branch 1410 and 1602 ms. The work added is 30 first-parent commits × 2 passes × two expansions, plus one field on about 170 rows.
- `dev-cycle.sh --check-answer`, one process per ID: about 350 to 470 ms per process both ways.
- warm `$(check_answer)`: about 55 to 80 ms per call both ways.
- In every case, run-to-run spread exceeds the main-to-branch difference.

**Recommendation:** None.
**Legibility-target:** for-orchestrator-synthesis

## Endorsements

- entry_at reads `questions.md` before the archive and returns at the first file where it finds the entry. In the common case (entry still live at K) it costs 2.5 to 4.6 ms and never touches the 1.73 MB archive. [read: scripts/lib/dev-cycle-read.sh:1478-1485, ANSWER_AWK at :1184-1227]
- entry_at runs only for an open entry, only after the window and refusal checks, and only for R keep, drop or done. Answered entries and refused ranges never pay the blob reads: perf-range-absent's extra cost appeared only on the open entries it refused. [read: scripts/lib/dev-cycle-read.sh:1541-1559]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Row-24 entry_at re-reads the 1.7 MB archive at K: about +30 ms per refused entry; a cache would not survive `$(check_answer)` | Low | `scripts/lib/dev-cycle-read.sh:1478-1485, :1558` | High |
| 2 | ans_names costs about 5 µs per row; the pre-existing `read <<<` at about 28 µs per row dominates; prefix filter is the lever if N grows | Informational | `scripts/lib/dev-cycle-read.sh:1468-1474, :1535-1541` | High |
| 3 | Range and near regexes linear under mawk (1 MB line ≤ 88 ms); no pathology | Informational | `scripts/lib/dev-cycle-read.sh:1266, :1275` | High |
| 4 | answers_index and per-call cost not distinguishable on real data | Informational | `scripts/lib/dev-cycle-read.sh:1323, :1327` | Medium |

## Overall Assessment

The range reader adds no measurable cost to `check_answer` or its callers on this repository's real data:
- A single call costs about 55 to 80 ms per warm call either way.
- A process costs about 350 to 470 ms either way.
- The index build costs about 255 to 320 ms either way.

The only cost that can be seen is entry_at on the row-24 path: about +30 ms per open entry a range reaches but that was not in a questions file at K, because it re-parses the 1.73 MB archive at K. In the common case, where the entry is still in `questions.md` at K, it costs 2.5 to 4.6 ms. A per-(K, file) cache is not worth its lines: the board's `$(check_answer)` subshells would discard it. ans_names' function-call overhead is real but small (about 5 µs per row). The lever that matters if ANS_ROWS ever reaches thousands of rows is filtering raw rows before the pre-existing here-string `read`, not inlining ans_names. Nothing here blocks merge. No further profiling is needed unless the archive grows past about 10 MB.

Probe cleanup: every probe ran under `timeout`, nothing ran in the background, and `ps` shows none of my processes still running. Scratch files are in /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p1-perf: the scripts bench1.sh, harness.sh, harness2.sh, micro.sh, patho.sh, run20.sh and runs.sh, the base/ and head/ copies, and clone/.

## Goal-Alignment Note
- Success criterion (restated verbatim): A performance review, structured per the performance-reviewer skill, returned in full as your final message, saying with measurements where possible what the range-line reading adds to the cost of check_answer and of its callers.
- Answered: yes, with measurements for each of the four questions asked (per-call before and after, ans_names at scale, entry_at and caching, mawk regex pathology)
- Out of scope: build-loop.sh approval() and file_cleared, rubric-check and approval-reask-scan were not timed separately. They call the same check_answer once per entry, so the per-call numbers above apply to them. Correctness and security are left to the sibling reviewers.
- Escalate: nothing
