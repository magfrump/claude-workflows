# Performance Review — docs/write-guard-write-detection

Commit: bc0b1a20

**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-23-write-guard-write-detection.md` (called "the document" below), its timing claims and the search it recommends, plus the author's corrected scratch shape `v2.py`
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md` (its known findings are not repeated here)

## Data Flow and Hot Paths

The guard is a PreToolUse hook: one Python process for each Bash, Edit or Write call. `bash_targets` runs `WRITE_PRIMITIVE` on the whole command. Only if that matches does it run `HARD_FRAG`, `CLAUDE_MD`, `HOME_INDICATOR`, `SETTINGS_OR_HOOKS`, `CFG_INDICATOR` and `SOFT_FRAG`. The path is hot (every shell call), but its inputs are small: over the 57,467 distinct recorded commands the longest line has 3,381 characters and the longest command 40,389.

All my figures are CPU time (`time.process_time`) unless marked as wall time. They come from Python 3.11.2 on 16 cores at load 58 to 68, one run per point unless stated. "First shape" is the search in the patched scratch copy; "v2" is `v2.py`.

## Findings

#### The time criterion passes on the unfixed guard if the test uses the suite's own helper

**Legibility-target:** for-author
**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:218`
**Evidence:** "128 KiB on one line of repeated `sed`, `python` or `dd` takes under one second in a test."
**Move:** Price the deployment environment
**Classification:** Test validity for a macro (quadratic) bound / hot path (hook on every shell call)
**Confidence:** High
**Baseline:** 77 ms wall for the unpatched guard on the "128 KiB" case built the way the suite builds it (own probe, 2026-12-23)

`bash_payload` in `test/hooks/guard-trusted-writes.bats:58` passes the command to `jq` as one argument (`--arg c "$1"`). Linux refuses a single argument of 131,072 bytes or more. At exactly 128 KiB `jq` exits 126 and the payload is empty. The guard then defers on the empty input: exit 0, no output, 77 ms.

That is also the expected answer for repeated `sed` with no flag, so a test that checks only "no opinion, under a second" goes green on the old code. At 131,071 characters the payload is built normally.

**Recommendation:** Have the criterion ask for three things:
- The payload is built through standard input or a file, or the line stays below 128 KiB (64 KiB is enough).
- The case has an answer that proves the text arrived. End with a second line that must be stopped by the same search, such as `sed -i x ~/CLAUDE.md`. Do not end with a `>`, `cp` or `tee`: the word search would answer first and skip the line search.
- The test is shown to fail on the unpatched guard.

#### The recommended interpreter lookahead is itself quadratic on `python3.3.3.../`

**Legibility-target:** for-author
**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:180` (same expression in `v2.py`)
**Evidence:** `r"\b(python[0-9.]*|node|perl|ruby)\b(?![0-9.]*/)"  # then \s-[ce]\b`
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Macro (quadratic) / hot path; lowered from High because no realistic command has this shape
**Confidence:** High
**Baseline:** 21.6 s CPU for v2 on 128 KiB of `python` + `3.` repeated + `/` (own probe, 2026-12-23)

When the lookahead finds the `/`, the pattern gives back one version segment and tries again, and each try reads the digits and dots to the end once more. v2 took 0.27, 1.30, 5.7 and 21.6 s at 16, 32, 64 and 128 KiB. The first shape behaves the same (29.7 s at 128 KiB).

This is not a regression: today's whole pattern takes 8.3 s on the same text at 32 KiB, against about 1.5 s for the new lookahead. At 4 KiB it costs 23 ms. But the document presents the pick as the bound on time, and criterion 2's three words would not catch this case.

**Recommendation:** Put the lookahead before the version digits, so it runs once per name:

```python
r"\b(?:python(?![0-9.]*/)[0-9.]*|(?:node|perl|ruby)(?![0-9.]*/))\b"
```

In a line-by-line search with v2's anchored flag match, this gave the same answer on all 57,467 recorded commands and on 400,000 random strings, and took 6 ms at 128 KiB. Add this shape to the timed cases.

#### `SETTINGS_OR_HOOKS` is quadratic too, and the document does not say so

**Legibility-target:** for-author
**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:79-91`; the pattern is in `hooks/guard-trusted-writes.py` (branch `fix/guard-redirect-no-space`), `SETTINGS_OR_HOOKS`
**Evidence:** "So this is a cheap bound to take with another change, not a reason for one."
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Macro (quadratic) / hot path; lowered from High because the input is unrealistic and the pattern runs only after a write has matched
**Confidence:** High
**Baseline:** 6.8 s CPU for `SETTINGS_OR_HOOKS` on 128 KiB of `settings` repeated without a separator (own probe, 2026-12-23)

In `settings[\w.-]*\.json`, each `settings` in an unbroken run of word characters, dots and hyphens reads to the end of the run and back. It took 0.16, 0.40, 1.8 and 6.8 s at 16, 32, 64 and 128 KiB (`settings.` repeated: 8.1 s at 128 KiB). With a space or `/` between the words it is fast.

The author's `perf.py` already times this pattern, but the document leaves the result out, so a reader will take items 3 and 5 as bounding the guard's time. They bound the write search only. The longest such run on record is 61 characters, so nothing is urgent.

`SOFT_FRAG`, `HARD_FRAG`, `HOME_INDICATOR`, `CFG_INDICATOR` and `CLAUDE_MD` each stayed under 0.03 s at 64 KiB on the 15 repeated shapes I tried, including one `>` followed by a long run of `|`.

**Recommendation:** Add one sentence to the time section: the settings pattern has the same growth on an unbroken run, and this build leaves it. If the builder wants to close it, search each `[\w.-]+` run once for `settings` and then for a later `.json`. Fold case the way `re.I` does, since `.lower()` alone misses the long s (`ſ`).

#### Timings are single wall-clock runs on a loaded machine; the conclusion holds, the exact figures do not

**Legibility-target:** for-orchestrator-synthesis
**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14` and `:81-87`
**Evidence:** "The slowest recorded command took 21 milliseconds."
**Move:** Ask "what's the size of N?"
**Classification:** Micro / hot path
**Confidence:** Medium
**Baseline:** 5.9 ms CPU for today's pattern on its slowest recorded command (own replay of 57,467 commands, 2026-12-23)

`perf.py` uses `time.perf_counter` once per point, so waiting for a processor is counted. That probably explains 21 ms against my 5.9 ms, and why the `node/` fix looks slower than today on two rows and faster on the third. The gap that matters, 20 to 43 s against 0.01 s, is far larger than the noise, so the ranking is fair.

The same noise bears on "under one second" in criterion 2. I ran the whole patched guard process 30 times on each of the three 128 KiB lines. The worst wall time was 0.21 s at load 60 to 68, so one second leaves about five times headroom here. The old code needs 20 s or more, so a looser limit loses nothing.

**Recommendation:** Say in the table's caption that these are single wall-clock runs. Set the test's limit at 5 s, enforced with `timeout`, so the old code fails quickly and a busy machine does not.

## Endorsements

- v2 roughly doubles in time for each doubling of length, 16 to 128 KiB, on 28 of the 29 long shapes I timed: many lines, many `;` or `|` parts, continued lines, `sed -aaaa...`, runs of spaces, repeated `>` and `>=`, and `python/`, `node/x` and `python3.12/` repeated. The exception is the second finding. The slowest of the 28 took 0.044 s at 128 KiB. `[unverified — submitted as claim]`
- The line-by-line search costs ordinary commands almost nothing: over all 57,467 recorded commands today's pattern took 2.36 s CPU in total, v2 2.54 s and the first shape 3.10 s, against a median of about 50 ms CPU to run the hook process once. `[unverified — submitted as claim]`
- Today's pattern grows faster than linearly, as the document says: 0.61 s at 16 KiB and 3.87 s at 32 KiB for repeated `sed`. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Time criterion passes on the unfixed guard with the suite's helper | Medium | document `:218` | High |
| 2 | Interpreter lookahead is quadratic on `python3.3.3.../` | Low | document `:180`, `v2.py` | High |
| 3 | `SETTINGS_OR_HOOKS` is quadratic and not named | Low | document `:79-91` | High |
| 4 | Single wall-clock timings; loosen the test's limit | Informational | document `:14`, `:81-87` | Medium |

## Overall Assessment

The performance case is sound: today's pattern is quadratic, real commands are far too short for that to matter, and the line-by-line search fixes the three measured shapes at almost no cost. All four findings can be fixed in the document, and none changes its decisions. Fix the acceptance criterion first, because a builder who follows it with the suite's existing helper gets a green test that proves nothing. The lookahead is a one-line change to the recommended shape. The settings pattern needs only a sentence. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/performance-review-2026-12-23-write-guard-write-detection.md, structured per the performance-reviewer skill.
- **Answered:** Whether the recommended search and v2 stay linear (yes, except one version-number chain). Whether the guard's other patterns have a quadratic case (one, `SETTINGS_OR_HOOKS`). Whether the measurements are fair (the ranking yes, the exact figures no). Whether the time criterion can be tested without flaking (yes, but as written it can pass without testing anything).
- **Out of scope:** The counts and the design decisions; the known fact-check findings; other hooks that run on the same call; what Claude Code does when a hook times out, which the document already says was not checked.
- **Escalate:** Nothing needs the owner.
