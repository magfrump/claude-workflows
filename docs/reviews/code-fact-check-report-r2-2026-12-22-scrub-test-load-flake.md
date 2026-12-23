Commit: 421bc4b7
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake
**Scope:** branch diff main...HEAD (test/scripts/dev-cycle.bats, the research doc) and the branch's three commit messages; docs/reviews/ left out
**Checked:** 2026-12-22
**Total claims checked:** 39
**Summary:** 28 verified, 3 mostly accurate, 0 stale, 4 incorrect, 4 unverifiable

`docs/reviews/hallucination-patterns.md` was read first; no claim matches a logged pattern. Line numbers under the scratch directory's old test copies refer to those copies.

---

## Claim 1: "its CPU time is still about 1/30 of the old algorithm's"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:4`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the ratio of the scrub process's CPU on a busy machine; does not establish the same ratio on a quiet one, where it is about 1/38.
**Legibility-target:** for-orchestrator-synthesis

The recorded busy figures are 109 s against 3.37 to 3.83 s, about 1/28 to 1/32. The quiet readings in `quiet.out` give 50.33 s against 1.24 to 1.38 s, 1/36 to 1/41 (paraphrased — no quote available because these are quotients of several readings). The 109 s reading itself is not saved (Claim 10c).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output`

---

## Claim 2: "`scrub` … is one perl process … cuts a line at 4096 bytes, and after each deletion it resumes 3 bytes before … a killed scrub ends the run with the scrub's own status"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:10-11`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `scrub`, `scrub_reexec` and the options set in `dev-cycle.sh`; the exit status under a kill is checked by execution in Claim 7.
**Legibility-target:** for-orchestrator-synthesis

```perl
# scripts/lib/dev-cycle-read.sh, scrub()
$_ = substr($_, 0, 4096) . " [line cut at 4096 bytes]" if length($_) > 4096;
...
$i = $s > 3 ? $s - 3 : 0;
```
(excerpt; the whole of `scrub()` and `scrub_reexec()` was read). `scripts/dev-cycle.sh:124` is `set -euo pipefail` and `:136` is `scrub_reexec "${BASH_SOURCE[0]}" "$@"`, a plain command, so a failing pipeline exits there, before `exit "${PIPESTATUS[0]}"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:112-146`, `scripts/dev-cycle.sh:124-136`

---

## Claim 3: "The test … had two limited runs: `timeout 20` with one 80 KB line (fixture 003), and `timeout 10` with 1200 lines of 1300 nested layers added (fixture 004)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's version of the test; does not re-check the dev cycle's own failure log.
**Legibility-target:** for-orchestrator-synthesis

On main, line 176 is `run --separate-stderr timeout 10 bash "$DC"` and its check is line 177, the line every old-test failure names. The author's `old-fast` copy of the test is byte-identical to main's (paraphrased — no quote available because it is an empty `diff`).

**Evidence:** `test/scripts/dev-cycle.bats:175-184`

---

## Claim 4: "What the test asserts about stripped characters, and the fixtures, stay as they are … `scripts/dev-cycle.sh` and `scripts/lib/` do not change"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:16-17`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff main...HEAD; does not judge whether the assertions are sufficient.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD -- scripts` is empty. In the test the diff replaces the two `run … timeout` lines, their two status checks and comments, and adds `bounded` and `why`; every `perl -e` fixture line and every `[[ "$output" == … ]]` line is context (paraphrased — no quote available because the claim is about absence of changed lines).

**Evidence:** `test/scripts/dev-cycle.bats:157-194`

---

## Claim 5: "`ulimit -t` is already used … in the arithmetic-eval skill (`ulimit -t 5 … timeout 5`) … No test in `test/` bounded CPU before this"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ulimit`, `RLIMIT_CPU` and `prlimit` in main's test/; a text match of `ulimit -t 5` in fixtures and patterns there is not a bound on a test.
**Legibility-target:** for-orchestrator-synthesis

`skills/arithmetic-eval/SKILL.md:43`: `( ulimit -t 5 -v 1000000 2>/dev/null; timeout 5 python3 -c '`. In main's `test/`, the only `ulimit` that is executed is `ulimit -f 1` at `test/scripts/harness-feedback.bats:666`.

**Evidence:** `skills/arithmetic-eval/SKILL.md:43`, `test/scripts/harness-feedback.bats:666`

---

## Claim 6: "Failure-pattern grep: FP-174, FP-175 … Failure-pattern skip: the entry is drafted below"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:26-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries' content, the line format and that both match a `flak` grep; does not establish which keywords the author grepped (none are stated).
**Legibility-target:** for-automated-gate

The entries read `symptom:find-over-shared-ancestor-dir-exits-nonzero-when-another-process-deletes-an-entry-mid-listing-gate-flakes-under-parallel-load` (FP-174) and `symptom:false-missing-field-flake-under-load-echo-pipe-grep-q-sigpipe-141-under-pipefail` (FP-175): a race and a signal, as the doc says. They are the only two entries matching `flak`; none matches `timeout`. Both lines start with the tokens `scripts/build-loop.sh:1846` and `:1885` look for, each with a value.

**Evidence:** `docs/failure-patterns.md:316-317`, `scripts/build-loop.sh:1846`, `scripts/build-loop.sh:1885`

---

## Claim 7: "the run then ends with status 137, also when the scrub is killed after the digest's body has ended"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:30`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stdout scrub killed while the body still writes and about 1 s after the body ended; the stderr scrub was only read (same pipefail path), and a body process killed inside a construct that ignores its status is not covered.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 110 bash p1.sh /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2`, exit 0, 2026-12-22T22:13:26-08:00. With the real `scrub_reexec`, the slow scrub, a stub body of 24 nested lines and `ulimit -t 1`, 3 of 3 runs gave `status=137`, about 1.0 s after the body's own `body ended` timestamp; the present scrub gave 0 in 3 of 3. The mid-body case is the slow copy's 1200-line run (Claim 13a), also 137.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`, `scripts/lib/dev-cycle-read.sh:140-146`

---

## Claim 8: "Other build loops kept the machine busy throughout: the load average was 35 to 45 before any load of mine"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the doc's own tables; does not establish the 35 to 45 figure, which no saved output holds.
**Legibility-target:** for-author

The doc's scrub table has readings with "2 to 3 runnable", and `quiet.out` shows `21:17:53 running=2/1304`. Precise version: busy for all measurements except one quiet moment at 21:17 to 21:19.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`

---

## Claim 9a: "80 KB line … 65, heavy: 2.41, 2.36, 2.39 s, CPU 0.77, 0.73, 0.83 s; 1200 nested lines … 64, heavy: 13.5, 26.1, 28.5 s, CPU 7.44, 7.01, 7.28 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:41-43`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two heavy rows; the third 1200-line run ended about 2 s after the 75 s busy loops had expired.
**Legibility-target:** for-orchestrator-synthesis

Saved lines: `A-fast load=65.55 st=0 2.405 wall 0.497 user 0.275 sys` and `B-fast load=63.11 st=0 28.508 wall 6.509 user 0.767 sys`; user + sys and the other four lines match the table.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 9b: "80 KB line … 36: 1.26, 1.19, 1.06 s; 1200 nested lines … 36 to 40: 7.63, 7.55, 6.48 s; old algorithm: 127 s, 110 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:40-44`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether these exact readings can be traced; does establish that readings of this size are plausible.
**Legibility-target:** for-author

None of these readings is in the saved outputs named in the brief. Executed: `bash t.sh A-fast fx/A …/dev-cycle.sh 3` and `bash t.sh B-fast fx/B …/dev-cycle.sh 2`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe`, exit 0, 2026-12-22T22:20:41-08:00, load 31 to 33: 0.87 to 0.96 s wall with 0.70 to 0.74 s CPU, and 5.8 and 8.8 s wall with 5.96 and 5.91 s CPU. That is in line with the table. Needed to verify: the author's original output.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/cmd.log`

---

## Claim 10a: "present | 35 to 53 (17 runs) | 3.37 to 3.83 s; present | heavy, up to 116 runnable (7 runs) | 3.84 to 4.72 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:51-52`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and ranges against the saved runs; the load averages 35 to 53 are not in that output, which prints the number of runnable processes (11 to 83).
**Legibility-target:** for-author

The range 3.37 to 3.83 s is right, but the output holds 19 readings before the busy loops started (20:32:02 to 20:37:13), not 17, and two more afterwards inside the same rounded range (3.70 and 3.84). For the heavy row, six readings fall within the loops, 3.90 to 4.72 s. The seventh, 3.84 s (`20:44:09 running=91/1931 … 3.720 0.118`), came about 2 s after the 75 s loops expired: 2 s of sleep plus 75.3 s of earlier commands. The 4.72 s maximum the limit rests on is correct: `20:37:43 running=81/2073 wall/user/sys=15.116 4.364 0.351`. Precise version: "19 runs"; the heavy row may stay with a note.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/heavy.sh`

---

## Claim 10b: "present | quiet, 2 to 3 runnable (3 runs) | 1.24 to 1.38 s; old algorithm | quiet, 3 runnable | 50.3 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:54-55`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scrub process alone; does not cover the whole test on a quiet machine.
**Legibility-target:** for-orchestrator-synthesis

`21:17:55 running=3/1300 wall/user/sys=1.136 1.230 0.009` (1.24), `21:17:56 … 1.376 0.000` (1.38), `21:18:47 running=3/1303 wall/user/sys=51.558 50.274 0.053` (50.3).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`

---

## Claim 10c: "old algorithm | 39 | 109 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:53`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers traceability of the exact reading; a scaled run supports the size.
**Legibility-target:** for-author

Executed: `timeout 110 bash p1.sh /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2`, exit 0, 2026-12-22T22:13:26-08:00. The reading is not in the saved outputs. A tenth of the input (120 lines of 1300 layers) cost the slow scrub 10.07 and 11.21 s of CPU at load about 31, so 101 to 112 s for 1200 lines. Needed to verify: the original output.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`

---

## Claim 11: "Load therefore costs the scrub up to 3.8 times the CPU … The same work took from 6.5 s to 28.5 s of wall time, and 6.2 s to 7.4 s of CPU"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:57`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the arithmetic; does not isolate shared cores as the mechanism, and the 6.5 and 6.2 s ends are unsaved (Claim 9b).
**Legibility-target:** for-orchestrator-synthesis

4.715 / 1.239 = 3.81. The scrub's own wall time grew from 1.14 to 21.6 s, 19 times (paraphrased — no quote available because these are quotients of saved readings).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p2.log`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output`

---

## Claim 12a: "new 16 passed, 0 failed; old 0 passed, 14 failed, all at the `timeout 10` run; 32 busy loops for 75 s; three with 4 … and 4 … (load average 50 to 86) … 80 to 92 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:61-66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all pass and fail counts, and the durations and loads of rounds 1 to 3; round 4's loads and durations are Claim 12b.
**Legibility-target:** for-orchestrator-synthesis

Rounds 1 to 3 (`load.sh 32 75`) show 12 `new-fast exit=0` lines, 80 to 92 s, and 12 `old-fast exit=1 … line 177` lines, with loads from `load 50.45` to `load after 85.77`. Round 4: `log.1` to `log.4` are `ok 1`, `log.5` and `log.6` are `line 177` with `status 124`. A copy of the slow scrub ran too (`log.7`), which the sentence does not mention but the next table counts.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bj3zmx1y7.output`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.1`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.5`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.6`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.7`

---

## Claim 12b: "one after the review's fixes … (35 to 58) … The new runs took 80 to 92 s [round 4]"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:61`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers round 4's load average, loop length and durations only.
**Legibility-target:** for-author

Round 4's summary lines are not saved; the logs hold only bats output. File times fit: the old runs ended 22:01:08 and the new ones 22:01:54 to 22:01:57 (paraphrased — no quote available because the evidence is file times). Needed to verify: that round's `load.sh` output.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.1`

---

## Claim 13a: "A scratch copy with the resume line changed to `$i = 0;` … fails each time at the same line, status 137"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:70-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failure with 137 at the 1200-line run with other loops' load and under 32 busy loops; does not cover a quiet machine.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 350 bats -f "the scrub strips C0" /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/new-slow/test/scripts/dev-cycle.bats`, cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`, exit 1, 2026-12-22T22:18:31-08:00, 21 s at load about 29: `# status 137 (137 = a process used 12 s of CPU, …)` at line 184, the check after the 1200-line run. The copy's scripts differ from the branch in one line, `$i = 0;`. Saved heavy runs: `new-slow exit=1 62s status 137 line 187` and `65s` (187 was the same check before the review's fixes), and `log.7`.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/slow.log`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.7`

---

## Claim 13b: "45 to 53 (other loops only) … after 29 s; 35 to 80 … 85 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:74-75`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the 29 s and 85 s durations and the 45 to 53 load only.
**Legibility-target:** for-author

Not in the saved outputs (paraphrased — no quote available because the claim covers absent records). My run at load 29 took 21 s, which fits. Needed to verify: the original output.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 14: "On a quiet machine the slow scrub alone used 50.3 s of CPU, 4.2 times the limit … The whole test was not run at such a moment"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:77`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figure, the ratio and the statement of what was not run; the whole test's quiet result stays an inference, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

50.327 / 12 = 4.19, and `quiet2.out`, the output of the script that waited for a second quiet moment, is empty (paraphrased — no quote available because the file has no content).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/quiet2.out`

---

## Claim 15: "Prior pruning grep: no matches found for timeout, flak, CPU, test speed"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers lines about pruned candidates in docs/decisions/; the word `timeout` does occur once elsewhere there.
**Legibility-target:** for-automated-gate

No `Pruned` section in `docs/decisions/` matches. The only hit in the directory is log row 60, about running probes under `timeout` (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `docs/decisions/log.md:83`

---

## Claim 16: "present algorithm: 1.1 times … old: 7.6 times"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:91`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the CPU ratio of the two inputs; the old ratio was measured on a tenth of the lines.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 110 bash p1.sh /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2`, exit 0, 2026-12-22T22:13:26-08:00. Present scrub: mean 3.48 s on 1200 lines of 1300 layers, 3.30 s on 12000 of 130, ratio 1.05. Slow scrub at a tenth of the lines: 10.07 and 11.21 s against 1.40 and 1.28 s, ratios 7.2 and 8.8, around the stated 7.6.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`

---

## Claim 17: "0 of 14 passed … 28.5 s loaded … about 35 s … Its worst reading was 4.7 s … 2.5 times under the limit … 50.3 s … 4.2 times over it"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:87-100`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design table's and decision's remaining figures; row 4's 110 s is unsaved (Claim 9b), and design preferences are not verdicted.
**Legibility-target:** for-orchestrator-synthesis

12 / 4.715 = 2.55 and 50.327 / 12 = 4.19. The 35 s is main's old comment: "restarting each line per layer took ~35 s on the authoring host". The scrub is the costliest process: 3.4 to 4.7 s of the run's 6.2 to 7.4 s.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p2.log`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 18: "Slowness that uses little CPU in any one process: waiting, or work split over many processes … now only the 300 s limit does"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named gaps and per-process counting; does not run the 300 s limit to its end.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 60 bash p2.sh`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2`, exit 0, 2026-12-22T22:18:02-08:00. Under `ulimit -t 1`, four 0.6 s burners in a row and four at once all passed (4.86 s of CPU in total). In `p1.log`, `sleep 30` under `ulimit -t 1` was ended only by its outer `timeout 2`: `outer status 124`.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p2.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`

---

## Claim 19: "hermeticity-lint … passes, 143 files checked … `--probe`: exit 3 … 116 of 116 pass"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run of each at HEAD; runs were unconfined, as the doc says.
**Legibility-target:** for-automated-gate

Executed in `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`: `scripts/run-tests.sh test/scripts/dev-cycle.bats`, exit 0, 2026-12-22T22:14:50-08:00, 116 `ok` lines and no `not ok`; `scripts/hermeticity-lint --root .`, exit 0, 22:18:05, `143 test file(s) checked, no unstubbed network spawns`; `scripts/confine-tests.sh --probe`, exit 3, `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/full.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/gates.log`

---

## Claim 20: "Limits on how long a command may take (table of ten)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:126-137`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every listed limit, its place and that my own search found no missing entry; timings were re-measured for six rows only, and "unlikely" is a judgment.
**Legibility-target:** for-orchestrator-synthesis

All ten limits are in the code, for example `run timeout 5 bash -c` (`test/cross-model-review-parse.bats:32`) and `--timeout 3` (`test/guides-paste-check.bats:145`). Executed: `timeout 100 bats -T -f …` on six rows, cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`, 2026-12-22T22:20:31-08:00, all passing (each run's exit code was not recorded separately): 118 and 350 ms, 164 ms, 212 ms, 801 ms, 384 ms, 1232 and 1125 ms, near the doc's figures. Longer limits (30 s and 60 s in `cc-push.bats` and others) are rightly left out.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/survey.log`, `test/lite-review-grammar.bats:160`, `test/hermeticity-lint.bats:391`, `test/cc-first-open.bats:284`, `test/cc-push.bats:530`, `test/cc-isolated-functions.bats:2002`, `test/cc-isolated-functions.bats:2935`, `test/cc-isolated-functions.bats:3212`, `test/skills/arithmetic-eval/mode1-equiv.py:138`, `test/test_cc_sni_proxy.py:166-191`

---

## Claim 21a: "Polling loops that give up after 20 s or less (all rows but `tmpdir_writer`)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:145-153`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers limits, places counted and the stated dependency; does not establish how likely each failure is.
**Legibility-target:** for-orchestrator-synthesis

The six `seq 200` places are `test/install-host.bats:173, 660, 1017, 1170, 1238, 1240`; the last sleeps 0.05 s, hence "one 10 s". The four fixed waits are `:174`, `:554`, `:661`, `:1171`. `test/scripts/run-tests.bats:90` and `:96` are `for _ in $(seq 100)` with `sleep 0.1`. The dispatch lock is `timeout 20 flock "$f" sleep 20` with a `seq 50` wait (`test/scripts/build-loop-dispatch.bats:152-153`).

**Evidence:** `test/install-host.bats:172-174`, `test/scripts/run-tests.bats:88-107`, `test/cc-isolated-functions.bats:2969`, `test/init-firewall-rules.bats:911-915`, `test/guides-paste-check.bats:219-223`

---

## Claim 21b: "`tmpdir_writer` | 20 s | Possible: the writer stops after 20 s, so a slower install goes on untampered"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:150`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the column's question, whether load alone can fail the test through this limit; the mechanism (the writer stops at 20 s) is right.
**Legibility-target:** for-author

The two tests that use it assert that the writer achieved nothing:
```bash
# test/install-host.bats:604-605 (T80), and the same at :619-620 (T81)
[ ! -s "$S/helper.saw" ]                            # no host stage in $TMPDIR
[ ! -s "$S/helper.hits" ]
```
(excerpt; both tests and `tmpdir_writer` were read whole). A writer that stops early leaves both files empty, so these checks still pass. Load through this limit cannot fail the tests; it can make them pass without testing anything. Correct cell: "No: a slower install goes on untampered and the test passes without testing it". The tests' other waits, in `FEED_TAMPER`, are in the rows above and below.

**Evidence:** `test/install-host.bats:577-624`

---

## Claim 22a: "Load only makes these fire sooner, so it cannot fail them: `FO_TIMEOUT=1` in `test/cc-first-open.bats`"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:157`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests that set `FO_TIMEOUT=1`; does not say how heavy a real load must be.
**Legibility-target:** for-author

`FO_TIMEOUT` also limits two directory walks that must finish first:
```bash
# devcontainer-config/cc-first-open.sh:253, :261
( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth ...
if [ "$rc" = 124 ]; then FO_ERR="the walk took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"
```
(excerpt from `fo_scan`, whose relevant path to `:274` and `fo_due` were read). The tests require the other message, `reading the matched files took longer than FO_TIMEOUT (1s)` (`test/cc-first-open.bats:216`). So a `find` that takes over 1 s fails them. Executed: `PATH="/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/slowbin:$PATH" timeout 60 bats -f 'past FO_TIMEOUT|deadline holds' test/cc-first-open.bats` with a `find` that first sleeps 1.5 s, cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`, exit 1, 2026-12-22T22:20:15-08:00: both tests `not ok`, at lines 216 and 228. The control without the shim: exit 0. Correct version: possible under extreme load, since each walk must finish within 1 s; list it with the 1 s limit, the shortest found.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/fo.log`, `devcontainer-config/cc-first-open.sh:246-274`, `test/cc-first-open.bats:211-235`

---

## Claim 22b: "the 0.2 s socket timeouts that are retried … `CC_FIREWALL_LOCK_WAIT=1` in `test/init-firewall-rules.bats` (3 places)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these two limits; the 5 s start deadline around one retry is listed separately in the doc.
**Legibility-target:** for-orchestrator-synthesis

The sockets: `except socket.timeout: continue` and `except OSError: time.sleep(0.05)`. The lock is held by the test itself in all three places (`flock -n 8`, `flock 8`), so the 1 s wait always runs out; a fourth assignment, `=soon`, is a bad-value case.

**Evidence:** `test/test_cc_sni_proxy.py:143-172`, `test/init-firewall-rules.bats:1179`, `test/init-firewall-rules.bats:1232`, `test/init-firewall-rules.bats:1548`

---

## Claim 23: "`HEALTH_CHECK_LOCK_WAIT` case sleeps 0.5 s … holds the lock 4 s … In its first case the second run must reach the lock while the first holds it … Not limits: …"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:159-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited waits and that the `timeout 5` strings are text; the likelihood is not established.
**Legibility-target:** for-orchestrator-synthesis

`flock .git/health-check.lock sleep 4 &` then `sleep 0.5` (`test/scripts/health-check-lock.bats:43-44`), followed by an assertion of status 75. The first case requires the text `waiting for another health check in this repository` (`:22`). `timeout 5` sits in a fixture `printf` (`test/hermeticity-lint.bats:294`) and in a regex, `HEAD_RE`, whose captured program is run without it.

**Evidence:** `test/scripts/health-check-lock.bats:16-52`, `test/skills/mode1-equiv.bats:45`, `test/skills/arithmetic-eval-gate.bats:22-23`, `test/skills/arithmetic-eval/mode1-equiv.py:49-53`, `test/guides-paste-check.bats:288`

---

## Claim 24: "Drafted failure-pattern entry … `cause:resource-cap-wrong fix:adjust-the-cap`"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:166-167`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four key:value fields and vocabulary; the leading `- **FP-NNN** YYYY-MM-DD` must still be added, and the doc mentions only the number.
**Legibility-target:** for-automated-gate

The vocabulary has `resource-cap-wrong` ("a limit bounded the wrong quantity, or was missing entirely") and `adjust-the-cap` ("bound the quantity that actually grows"). The fields are hyphenated and in schema order. The last entry is FP-213.

**Evidence:** `docs/failure-patterns.md:74`, `docs/failure-patterns.md:101`

---

## Claim 25: "time spent waiting for a busy CPU does not count … The kernel kills any one process, such as the scrub, at 12 s of CPU; work split over many processes, or slow without using CPU, meets only the 300 s"

**Location:** `test/scripts/dev-cycle.bats:169-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers inheritance of the limit, per-process counting, the kill and the stated gaps; load can still raise CPU use itself (Claim 11), and the 300 s limit was not run to its end.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 110 bash p1.sh /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`, cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2`, exit 0, 2026-12-22T22:13:26-08:00. Inside `ulimit -t 12; exec bash`, a perl in a pipeline reports soft and hard limits of 12 and 12, so the kernel sends SIGKILL. The scrub's perl is reported `Killed` in the slow runs. Per-process counting and the waiting case: Claim 18.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p2.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/slow.log`

---

## Claim 26: "137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set"

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 137 and the code path for 99; any other SIGKILL also gives 137, and 124 was seen only with a shorter outer limit.
**Legibility-target:** for-orchestrator-synthesis

137 is what the slow copy printed (command and provenance in Claim 13a; exit 1, 2026-12-22T22:18:31-08:00). 99 is `ulimit -t 12 || exit 99` (`test/scripts/dev-cycle.bats:173`). 124 is GNU `timeout`'s own status, seen in `p1.log` with a 2 s outer limit.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/slow.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/p1.log`, `test/scripts/dev-cycle.bats:173`

---

## Claim 27: "On these 1200 lines the scrub took 1.2 s of CPU on a quiet machine and up to 4.7 s on a busy one; restarting each line per layer took 50 s and 109 s"

**Location:** `test/scripts/dev-cycle.bats:179-181`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four figures; the 109 s reading is unsaved but supported by a scaled run (Claim 10c).
**Legibility-target:** for-author

1.2 s is the lowest of three quiet readings: 1.24, 1.31 and 1.38 s. The other figures match: 4.715 s and 50.3 s. Precise version: "1.2 to 1.4 s", as the commit message of a3b038c1 already says.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output`

---

## Claim 28: "Under 32 busy loops the old test failed 12 of 12 runs and the new one passed 12 of 12; with the slow scrub put back in a scratch copy, the new one fails (status 137)"

**Location:** `commit 047b7c28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first three load rounds and the slow copy.
**Legibility-target:** for-orchestrator-synthesis

Counts as in Claim 12a: 12 `old-fast exit=1` and 12 `new-fast exit=0` lines; `new-slow exit=1 62s status 137`.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bj3zmx1y7.output`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 29: "No idle machine was available, so the slow scrub's idle result is inferred"

**Location:** `commit 047b7c28`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message as written; already corrected on the branch, so no action is needed.
**Legibility-target:** for-orchestrator-synthesis

`quiet.out` holds `21:18:47 running=3/1303 wall/user/sys=51.558 50.274 0.053`, before the commit at 21:41. Commit a3b038c1 corrects it: "a quiet moment was found".

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`

---

## Claim 30: "This corrects 047b7c28's message … 1.2 to 1.4 s of CPU there, the old algorithm 50.3 s; A killed scrub already ends the run with its own status, so the extra last-section check … go"

**Location:** `commit a3b038c1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures and the removal; statements about the review pass and rubric were not checked, because the brief bars reading docs/reviews/.
**Legibility-target:** for-orchestrator-synthesis

Readings as in Claim 10b; exit status as in Claim 7. 047b7c28 had a `finished` line after the 1200-line run where HEAD has `[ "$status" -eq 0 ] || { echo "status $status ($why)"; return 1; }`.

**Evidence:** `test/scripts/dev-cycle.bats:184`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out`

---

## Claim 31: "Size: 21 code lines against main"

**Location:** `commit a3b038c1`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count; already corrected by 421bc4b7.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat main...HEAD -- scripts test` says `19 +++++++++++++------`, 13 insertions and 6 deletions, comments included.

**Evidence:** `test/scripts/dev-cycle.bats:169-184`

---

## Claim 32: "the rounds' own output shows 75 s of busy loops and 80 to 92 s a run … 'Size: 21' should read 19"

**Location:** `commit 421bc4b7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rounds 1 to 3 and the size; round 4 is Claim 12b.
**Legibility-target:** for-orchestrator-synthesis

The saved command is `bash load.sh 32 75 new-fast old-fast …`; the new runs' lines read from `80s` to `92s`. 13 + 6 = 19.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bj3zmx1y7.output`

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:150`): load cannot fail these tests through `tmpdir_writer`; a slow install makes them pass without testing anything
- **Claim 22a** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:157`): load can fail the two `FO_TIMEOUT=1` tests, because each directory walk must finish within that 1 s
- **Claim 29** (`commit 047b7c28`): a quiet reading existed; already corrected by a3b038c1
- **Claim 31** (`commit a3b038c1`): 19 lines, not 21; already corrected by 421bc4b7

### Stale
None.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:34`): "busy throughout" leaves out the quiet moment at 21:17 that the doc's own table uses
- **Claim 10a** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:51-52`): 19 runs, not 17; the seventh heavy reading came just after the loops expired
- **Claim 27** (`test/scripts/dev-cycle.bats:179-181`): "1.2 s" should be "1.2 to 1.4 s"

### Unverifiable
- **Claim 9b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:40-44`): needs the author's output for the unloaded rows and the old algorithm's 127 s / 110 s; my rerun fits
- **Claim 10c** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:53`): 109 s is not in the saved outputs; a scaled run gives 101 to 112 s
- **Claim 12b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:61`): round 4's load, loop length and durations are not saved
- **Claim 13b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:74-75`): the 29 s and 85 s durations and the 45 to 53 load are not saved

## Goal-Alignment Note

- **Success criterion:** a markdown report saved at the path given in your prompt, in the skill's format, with every load-bearing claim verdicted.
- **Answered:** all eight points of the brief. The mechanism, the pass and fail counts, the limit's margins and the unchanged assertions hold. Two survey cells are wrong.
- **Out of scope:** the rubric and other reports in docs/reviews/, code quality, and the other limits' real failure rates. The hallucination log was not edited: no Incorrect claim is a fabrication, and the brief allows one file.
- **Escalate:** nothing blocks the merge on the test itself. The two research-doc cells (`FO_TIMEOUT=1` and `tmpdir_writer`) should be corrected, since the dev cycle will use that list.
- **Note:** execution logs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f2/`, not docs/reviews/execution-logs/, because this review may write only the report. No process was left running.
