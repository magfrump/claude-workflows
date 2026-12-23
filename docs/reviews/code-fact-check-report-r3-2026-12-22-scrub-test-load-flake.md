Commit: 421bc4b7
# Code Fact-Check Report

**Repository:** claude-workflows (/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake)
**Scope:** branch diff main...HEAD outside docs/reviews/, and the messages of its three commits
**Checked:** 2026-12-22
**Total claims checked:** 27
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Replicate 3. No claim matches an entry in `docs/reviews/hallucination-patterns.md`. Some of the author's readings are not in the saved files the brief names; they were taken from the author's own session transcript and each such claim says so. Split claims (9, 10, 15, 23) are counted by part.

---

## Claim 1: "its CPU time is still about 1/30 of the old algorithm's"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:4`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ratio at the recorded loads; does not establish the neighbouring statement that no code changed since the last green run.
**Legibility-target:** for-orchestrator-synthesis

The saved readings give 108.7 s against about 3.6 s on the busy machine (30 times) and 50.3 s against 1.24 to 1.38 s on the quiet one (about 39 times) (paraphrased — no quote available because the ratio is computed from several log rows). "About 1/30" fits the busy pair and understates the quiet one.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out:2-5`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output:2-20`

---

## Claim 2: "one perl process ... cuts a line at 4096 bytes ... resumes 3 bytes before the deletion ... `dev-cycle.sh` sets `-e` and `pipefail`, so a killed scrub ends the run with the scrub's own status"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:10-11`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one process per scrub call, the cut, the resume point, the quadratic old cost and the exit status; does not establish what happens to a process killed inside the body where the script tolerates the failure.
**Legibility-target:** for-orchestrator-synthesis

```perl
# scripts/lib/dev-cycle-read.sh:128
$i = $s > 3 ? $s - 3 : 0;
```
(excerpt; enclosing `scrub()` runs :114-131 — read)

`scripts/dev-cycle.sh:124` is `set -euo pipefail` and :136 is `scrub_reexec "${BASH_SOURCE[0]}" "$@"`. Two scrub processes run, one per stream, as the doc says. Killing only the stdout scrub, and only the stderr scrub, each gave status 137. Ten times the depth over a tenth of the lines cost the old algorithm 7.6 times the CPU, which fits growth with the square of the depth.

Command: `PATH=<shim>:$PATH timeout 60 bash -c 'ulimit -t 2 || exit 99; exec bash "$1"' _ scripts/dev-cycle.sh, with a perl shim that burns CPU after end of input`; cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/fx/A`; exit 137 (both cases); 2026-12-22T22:17:17-08:00.

**Evidence:** `scripts/lib/dev-cycle-read.sh:114-147`, `scripts/dev-cycle.sh:124-136`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/late2.log`

---

## Claim 3: "What the test asserts about stripped characters, and the fixtures, stay as they are ... `scripts/dev-cycle.sh` and `scripts/lib/` do not change"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:16-18`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole diff outside docs/reviews/; does not establish that the old limits and the new one reject the same set of slow scrubs (the doc says they do not).
**Legibility-target:** for-automated-gate

`git diff main...HEAD --stat -- scripts` is empty, and the test diff is 13 added and 6 removed lines: comments, `bounded`, `why`, and the two run/status pairs (paraphrased — no quote available because the claim covers absence of change). The content assertions at `test/scripts/dev-cycle.bats:165`, `:178`, `:188` and `:193` and every `printf`/`perl -e` fixture line are untouched. The outer limit is `timeout 300` at `test/scripts/dev-cycle.bats:173`.

**Evidence:** `test/scripts/dev-cycle.bats:157-194`

---

## Claim 4: "`ulimit -t` is already used to bound CPU in the arithmetic-eval skill ... No test in `test/` bounded CPU before this"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:22`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers executable uses in test/; does not count fixture text that contains the wrapper.
**Legibility-target:** for-orchestrator-synthesis

`skills/arithmetic-eval/SKILL.md:43` reads `( ulimit -t 5 -v 1000000 2>/dev/null; timeout 5 python3 -c '`. In `test/`, the only other executed `ulimit` is `ulimit -f 1` at `test/scripts/harness-feedback.bats:666`, a file-size limit; the remaining hits are pattern or fixture text (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `skills/arithmetic-eval/SKILL.md:43`, `test/scripts/harness-feedback.bats:666`, `test/skills/arithmetic-eval/mode1-equiv.py:50`

---

## Claim 5: "Failure-pattern grep: FP-174, FP-175 ... Failure-pattern skip: ..."

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:26-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two line formats the merge gate reads, and the summaries of both entries; does not establish that no other entry is relevant.
**Legibility-target:** for-automated-gate

FP-174 is `find-over-shared-ancestor-dir-exits-nonzero-when-another-process-deletes-an-entry-mid-listing-gate-flakes-under-parallel-load` (`docs/failure-patterns.md:316`) and FP-175 is `false-missing-field-flake-under-load-echo-pipe-grep-q-sigpipe-141-under-pipefail` (`:317`): a race and a signal, as summarised. The gate's reader strips a leading `- ` and needs text after the key (`fp_has`, `scripts/build-loop.sh:1814`); both lines satisfy it.

**Evidence:** `docs/failure-patterns.md:316-317`, `scripts/build-loop.sh:1814`, `workflows/research-plan-implement.md:136-141`

---

## Claim 6: "the run then ends with status 137, also when the scrub is killed after the digest's body has ended (3 of 3 in the review's fact-check)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:30`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a late kill of both scrubs, of stdout's only and of stderr's only; does not check the earlier review's own 3 of 3, which this pass was told not to read.
**Legibility-target:** for-orchestrator-synthesis

A shim passed the input through, logged end of input (so the body had ended), then used CPU until the kernel killed it. Status was 137 in 3 of 3 runs, although the output already held the last section (`last-section 1`). The status therefore carries the failure when the output looks complete.

Command: `PATH=<shim>:$PATH timeout 60 bash -c 'ulimit -t 2 || exit 99; exec bash "$1"' _ scripts/dev-cycle.sh`; cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/fx/A`; exit 137, 137, 137; 2026-12-22T22:15:20-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/late.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/late2.log`, `scripts/lib/dev-cycle-read.sh:142-147`

---

## Claim 7: "16 CPUs (i7-13620H, WSL2) ... the load average was 35 to 45 before any load of mine ... none left afterwards"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the CPU model and the recorded load averages; does not establish the load between the recorded moments.
**Legibility-target:** for-orchestrator-synthesis

`lscpu` reports 16 CPUs and a 13th Gen i7-13620H. The author's first timings carry load averages of 35.79 to 39.90, and later uptime lines show 37.56 to 44.64 before the first load round (paraphrased — no quote available because the figures are spread over several tool results in the author's session transcript (agent-a1ef7b4c9dc9aeeb6.jsonl)). The process list after the last heavy run shows no busy loop.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 8: "table 'What the two limits measured', and 'The same work took from 6.5 s to 28.5 s of wall time, and 6.2 s to 7.4 s of CPU'"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:38-44`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell against the recorded output; does not re-measure them.
**Legibility-target:** for-orchestrator-synthesis

Heavy rows: `B-fast load=63.11 st=0 28.508 wall 6.509 user 0.767 sys` and its siblings give 7.44, 7.01 and 7.28 s of CPU, and the 80 KB line 0.77, 0.73 and 0.83 s. The rows without heavy load and the old algorithm (`B-slow load=39.83 st=0 127.187 wall 107.674 user 1.886 sys`, 109.6 s of CPU) are not in the three saved files the brief names; I found them in the author's session transcript (agent-a1ef7b4c9dc9aeeb6.jsonl), and they match.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 9a: "present | 35 to 53 (17 runs) | 3.37 to 3.83 s; present | heavy, up to 116 runnable (7 runs) | 3.84 to 4.72 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:51-52`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the run counts and ranges; the maxima, which the 12 s argument uses, are right.
**Legibility-target:** for-author

The ranges' outer ends match (3.372, 3.825 and 4.715 s). The counts do not. `bichcykyu.output` holds 19 runs before the first load round (`load.sh` was written at 20:37:19), all within 3.37 to 3.83 s, not 17. Under the busy loops it holds six, 3.90 to 4.72 s. The seventh, 3.838 s at 20:44:09, came from `heavy.sh`, whose loops are limited to 75 s and had already ended: its three limited runs before that took about 77 s, and its `kill` reported `No such process` for every loop. The two runs after it (3.703 and 3.835 s) are left out of both rows. Precise version: 19 runs, 3.37 to 3.83 s; heavy, 6 runs, 3.90 to 4.72 s (paraphrased — no quote available because the counts come from comparing timestamps over many log rows).

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output:2-26`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/heavy.sh:3-5`

---

## Claim 9b: "old algorithm 109 s; quiet 1.24 to 1.38 s and 50.3 s; 'up to 3.8 times the CPU'"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:53-57`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded readings and the ratio of the extreme pair; does not establish a bound for heavier load than was tried.
**Legibility-target:** for-orchestrator-synthesis

`quiet.out` reads `1.136 1.230 0.009` (1.239 s), `1.262 1.376 0.000` and `51.558 50.274 0.053` (50.33 s). 4.715 / 1.239 = 3.8. The 109 s reading is `scrub: 138.525 wall 107.036 user 1.707 sys` in the author's session transcript (agent-a1ef7b4c9dc9aeeb6.jsonl).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out:2-5`

---

## Claim 10a: "new 16 passed, 0 failed; old 0 passed, 14 failed, all at the `timeout 10` run; load average 50 to 86; 80 to 92 s a run"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:61-66`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four rounds; 12 of the 16 passes were of the first version of the new test, before the review's fixes, as the doc's wording implies.
**Legibility-target:** for-orchestrator-synthesis

Rounds 1 to 3 show 12 `new-fast exit=0` (80 to 92 s) and 12 `old-fast exit=1 ... line 177`; line 177 of the old file is the status check after `timeout 10`. `log.1` to `log.4` are `ok 1`, and `log.5` and `log.6` say `status 124 (124 = timed out)`. Round 4's times (83 to 86 s) and load (34.97 to 58.14) were printed only to the terminal and match in the author's session transcript (agent-a1ef7b4c9dc9aeeb6.jsonl). `load.sh` starts its runs 3 s after the 75 s loops, so the last 8 s or more of each new run had none.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bj3zmx1y7.output:1-33`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.1`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.5:3-5`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/load.sh:4-7`

---

## Claim 10b: "one after the review's fixes with 4 new and 2 old"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:61`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what ran in round 4; the results in the table are not affected.
**Legibility-target:** for-author

Round 4 also ran the slow copy: `log.7` is `not ok 1 ... (in test file new-slow/test/scripts/dev-cycle.bats, line 184)`, status 137. Precise version: 4 new, 2 old and 1 copy with the slow scrub. That seventh run is the third heavy run in the "purpose holds" table.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.7:2-5`

---

## Claim 11: "The purpose holds: slow copy fails at the 1200-line run, status 137; quiet, 50.3 s is 4.2 times the limit"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:70-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the slow copy at a load average of about 43 and the author's heavy runs; does not establish the whole test's result on a quiet machine, which the doc says was not run.
**Legibility-target:** for-orchestrator-synthesis

The slow copy differs from the branch's `scripts/` in one line (`$i = 0;`), and its test file equals the branch's. My run failed at line 184 with status 137 after 21 s. The author's runs: 28.9 s at a load average of 44.6 to 52.9, and 62, 65 and 85 s under heavy load. 50.33 / 12 = 4.19.

Command: `timeout 300 bats -f "the scrub strips C0" new-slow/test/scripts/dev-cycle.bats`; cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`; exit 1; 2026-12-22T22:16:04-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/slow.log`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/log.7`

---

## Claim 12: "design table and its reasons: 1.1 times, 7.6 times, 110 s, 0 of 14; 'Prior pruning grep: no matches found'"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:81-93`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures and the empty grep; does not verdict the scores that are judgments.
**Legibility-target:** for-orchestrator-synthesis

Candidate 5: I measured 14.20 s for the old algorithm on 12000 lines of 130 layers; the recorded 108.7 s over that is 7.7, and over the author's own two readings (14.36 and 14.21 s) 7.6. For the present algorithm my pair was 3.40 and 3.52 s (1.0 times); the author's three pairs were 1.11, 1.09 and 0.94. No `Pruned candidates` section in `docs/decisions/*.md` matches the keywords (paraphrased — no quote available because the claim covers absence of matches).

Command: `time timeout 100 bash -c 'source "$1"; scrub <"$2" >/dev/null' _ <lib> shallow.txt`; cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3`; exit 0; 2026-12-22T22:14:50-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/cpu.log`

---

## Claim 13: "The scrub is the costliest process ... 2.5 times under the limit ... 4.2 times over it ... slowness that uses little CPU in any one process: only the 300 s limit does"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:99-101`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic, the cost ranking and what escapes a per-process limit; does not establish the ranking on a quiet machine.
**Legibility-target:** for-orchestrator-synthesis

12 / 4.715 = 2.5. The whole body, all its processes together, used 2.63 s of CPU against 3.40 s for the scrub alone. Under a 1 s limit, four processes of about 0.5 s each all ended with status 0 (2.06 s in total), and a 3 s sleep did too; an outer `timeout` then gave 124.

Command: `timeout 60 bash -c 'ulimit -t 1; for i in 1 2 3 4; do perl -e ...; done'; timeout 3 bash -c 'ulimit -t 12 || exit 99; exec sleep 20'`; cwd `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3`; exit 0; 124; 2026-12-22T22:14:50-08:00 and 22:14:12-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/cpu.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/limit.log`

---

## Claim 14: "hermeticity-lint passes, 143 files; `confine-tests.sh --probe` exit 3; 116 of 116 pass"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three commands on this commit; the test runs are unconfined, as the doc says.
**Legibility-target:** for-automated-gate

The lint printed `hermeticity-lint: 143 test file(s) checked, no unstubbed network spawns.` (exit 0). The probe printed the quoted first line (exit 3). The full file gave 116 `ok` lines and no `not ok`, in 155 s.

Command: `scripts/hermeticity-lint --root .; scripts/confine-tests.sh --probe; scripts/run-tests.sh test/scripts/dev-cycle.bats`; cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`; exit 0; 3; 0; 2026-12-22T22:13:40-08:00 (first two), after 22:19:03-08:00 (third).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/lint-probe.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/full.log`

---

## Claim 15a: "Limits on how long a command may take: places, limits and reasons"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:122-136`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed site's limit and the whole-test times; my own search found no missing limit of this kind; does not prove how each behaves at a given load.
**Legibility-target:** for-orchestrator-synthesis

Each limit is in the code as listed, for example `timeout 20 python3 -` (`test/lite-review-grammar.bats:160`), `run timeout 10 "$LINT"` (`test/hermeticity-lint.bats:391`), `run timeout 5 bash -c` (`test/cross-model-review-parse.bats:32`), `--timeout 3` (`test/guides-paste-check.bats:145`) and `deadline = time.time() + 5` (`test/test_cc_sni_proxy.py:166`). Times: 0.08 and 0.27 s, 0.13 s, 0.20 s, 0.70 s, 0.34 s, and 0.85 to 1.44 s for the two size-cap cases in five of six readings. One reading of the second size-cap case was 3.5 s, still 5 times under its limit.

Command: `timeout 100 bats -T -f <name> <file>, for seven names`; cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`; exit 0 each; 2026-12-22T22:16:25-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/survey.log`, `test/cc-first-open.bats:284`, `test/cc-push.bats:530`, `test/cc-isolated-functions.bats:2002`, `test/cc-isolated-functions.bats:2935`, `test/cc-isolated-functions.bats:3212`, `test/skills/arithmetic-eval/mode1-equiv.py:138`

---

## Claim 15b: "Unlikely but the closest of these: 0.3 s, about 18 times ... The shortest limit found"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:130-135`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two superlatives against the doc's own figures; the listed limits and times are not disputed.
**Legibility-target:** for-author

By the same table, the size-cap cases have the smaller margin: 20 s over 1.4 s is 14 times. "Closest" holds only among the three tests that guard against a slow regex. "The shortest limit found" holds only within this table: the next sections list fixed waits of 2 s and 0.5 s, for example `sleep 0.5` at `test/scripts/health-check-lock.bats:44` (first sentence paraphrased — no quote available because it is arithmetic on the doc's own cells). Precise version: "the closest of the slow-regex guards" and "the shortest limit in this table".

**Evidence:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:127-135`, `test/scripts/health-check-lock.bats:44`

---

## Claim 16: "Polling loops that give up after 20 s or less: places, counts, limits and reasons"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:139-153`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sites, counts and limits; does not establish that each site marked possible would fail, since some (T29, T67) assert an outcome that may hold even when the wait is too short.
**Legibility-target:** for-orchestrator-synthesis

`seq 200` feeds: `test/install-host.bats:173`, `:660`, `:1017`, `:1170`, `:1238` (0.1 s steps, 20 s) and `:1240` (0.05 s, 10 s), so 6 places, one of 10 s. Fixed waits of 1.5 to 2 s: `:174`, `:554`, `:661`, `:1171`, so 4. The 1 s wait at `:1018` is not listed; load cannot fail that test through it, because the file it waits for exists only after the start-up check (comment at `:1236`). `wait_for` and `wait_unlocked` loop `seq 100` by 0.1 s (`test/scripts/run-tests.bats:90`, `:96`). The dispatch lock is `timeout 20 flock "$f" sleep 20 &` with `seq 50` (`test/scripts/build-loop-dispatch.bats:152-153`). Loops of 30 s or more (`test/cc-push.bats:739`, `test/install-host.bats:546`, `:1618`) are rightly out.

**Evidence:** `test/install-host.bats:172-174`, `test/install-host.bats:576-590`, `test/init-firewall-rules.bats:142`, `test/init-firewall-rules.bats:911`, `test/guides-paste-check.bats:219-222`, `test/cc-isolated-functions.bats:2969`

---

## Claim 17: "Limits a test wants to be reached ... `health-check-lock.bats` is different ... Not limits"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:155-161`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named places and the two health-check-lock cases; does not cover that file's second case, whose 0.5 s and 4 s waits the doc does not mention and which load cannot fail.
**Legibility-target:** for-orchestrator-synthesis

`CC_FIREWALL_LOCK_WAIT=1` is at `test/init-firewall-rules.bats:1179`, `:1232` and `:1548`, each with the lock held by the test itself. The `HEALTH_CHECK_LOCK_WAIT` case runs `flock .git/health-check.lock sleep 4 &` then `sleep 0.5` (`test/scripts/health-check-lock.bats:43-44`) and expects exit 75. The first case expects the text `waiting for another health check in this repository` (`:25`), which needs the two runs to overlap. The proxy's 0.2 s timeouts are caught and retried (`test/test_cc_sni_proxy.py:146-149`, `:167-172`).

**Evidence:** `test/scripts/health-check-lock.bats:18-51`, `test/cc-first-open.bats:211-235`, `test/guides-paste-check.bats:288`, `test/skills/arithmetic-eval/mode1-equiv.py:49-53`

---

## Claim 18: "Drafted failure-pattern entry, ... with the next free number: symptom:... cause:resource-cap-wrong fix:adjust-the-cap ref:..."

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:166-167`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field format and both vocabulary terms; the line still needs a date as well as the number, which the doc does not say.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:74` defines `resource-cap-wrong` as `a limit bounded the wrong quantity, or was missing entirely`, and `:101` defines `adjust-the-cap` as `bound the quantity that actually grows`. Values are hyphenated and hold no spaces. The schema is `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>`; the last entry today is FP-213.

**Evidence:** `docs/failure-patterns.md:18-34`, `docs/failure-patterns.md:74`, `docs/failure-patterns.md:101`

---

## Claim 19: "'Fast' is CPU time, not wall time ... The kernel kills any one process, such as the scrub, at 12 s of CPU; work split over many processes, or slow without using CPU, meets only the 300 s that ends a hang"

**Location:** `test/scripts/dev-cycle.bats:169-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the limit's reach, its per-process count and what escapes it; "load alone does not fail it" is established for the loads tried (at most 4.7 s of CPU against 12 s), not for any load.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/dev-cycle.bats:173
bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
```
(excerpt; enclosing test runs :157-194 — read)

`ulimit -t` sets both the soft and the hard limit, children inherit it, and the kernel sends SIGKILL, so the status is 137. The slow copy's scrub was killed this way through `bounded` itself (claim 11), four processes under the limit each were not (claim 13), and the present scrub passed at a load average of about 40.

Command: `timeout 200 bats -f "the scrub strips C0" test/scripts/dev-cycle.bats`; cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`; exit 0; 2026-12-22T22:15:39-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/new.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/slow.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/cpu.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/limit.log`

---

## Claim 20: "137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set"

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cause each number stands for in this command; does not exclude another SIGKILL, such as the out-of-memory killer, which also gives 137.
**Legibility-target:** for-orchestrator-synthesis

137 was seen in the slow copy. 124 came from the same form with a 3 s outer limit. With a lower hard limit already set, `ulimit -t 12` failed with `cannot modify limit` and the status was 99.

Command: `bash -c 'ulimit -t 5; timeout 300 bash -c "ulimit -t 12 || exit 99; echo reached"; echo "status $?"'`; cwd `/workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake`; exit 99 (inner); 2026-12-22T22:19:03-08:00.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/l99.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/limit.log`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f3/slow.log`

---

## Claim 21: "On these 1200 lines the scrub took 1.2 s of CPU on a quiet machine and up to 4.7 s on a busy one; restarting each line per layer took 50 s and 109 s"

**Location:** `test/scripts/dev-cycle.bats:179-181`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this machine's recorded readings; does not establish figures for other machines.
**Legibility-target:** for-orchestrator-synthesis

Quiet: 1.24, 1.31 and 1.38 s, so 1.2 s is the best of the three. Busy maximum: `running=81/2073 wall/user/sys=15.116 4.364 0.351`, 4.715 s. Old algorithm: 50.33 and 108.7 s (claim 9b).

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/probe/quiet.out:2-5`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bichcykyu.output:21`

---

## Claim 22: "commit 047b7c28: old test failed 12 of 12 under 32 busy loops, new passed 12 of 12, slow copy fails with 137"

**Location:** commit `047b7c28`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts at that commit; its note that no idle machine was available is corrected by a3b038c1.
**Legibility-target:** for-orchestrator-synthesis

Rounds 1 to 3 hold exactly 12 `old-fast exit=1` and 12 `new-fast exit=0` lines, and both `new-slow` runs show `exit=1 62s status 137` and `65s status 137`.

**Evidence:** `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bj3zmx1y7.output:1-33`, `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks/bl7cby9u9.output`

---

## Claim 23a: "commits a3b038c1 and 421bc4b7: a killed scrub ends the run with its own status; quiet 1.2 to 1.4 s and 50.3 s; 'should read 19 code lines'; 75 s and 80 to 92 s"

**Location:** commits `a3b038c1`, `421bc4b7`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the corrected figures; a3b038c1's "Size: 21" is wrong as written and 421bc4b7 corrects it.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD -- test` gives 13 added and 6 removed, so 19. The status, quiet readings and durations are claims 6, 9b and 10a (paraphrased — no quote available because these restate claims evidenced above).

**Evidence:** `test/scripts/dev-cycle.bats:169-184`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/load.sh:4`

---

## Claim 23b: "'Review pass 1 found no red'; 'C2 to C6 declined, reasons in the rubric'; 'The fix-commit drift check asked for the source of the durations'"

**Location:** commits `a3b038c1`, `421bc4b7`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers statements about the review process only; nothing about the code rests on them.
**Legibility-target:** for-orchestrator-synthesis

The record is the rubric in docs/reviews/, which this pass was told not to read (paraphrased — no quote available because the source is out of bounds for this replicate). Reading that rubric would settle it.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-scrub-test-load-flake.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9a** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:51-52`): run counts. Should be 19 runs at 3.37 to 3.83 s, and 6 heavy runs at 3.90 to 4.72 s; the seventh heavy run started after the busy loops had ended.
- **Claim 10b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:61`): round 4 also ran one copy with the slow scrub.
- **Claim 15b** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:130`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:135`): "closest of these" is true only of the slow-regex guards (the size-cap cases have 14 times), and "shortest limit found" only of that table (later sections list 2 s and 0.5 s).

### Unverifiable
- **Claim 23b** (commits `a3b038c1`, `421bc4b7`): statements about the review process; needs the rubric, which this pass may not read.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved at the path given in your prompt, in the skill's format, with every load-bearing claim verdicted.
- **Answered:** all eight listed checks. The limit's reach and status (claims 2, 6, 11, 19, 20), what it misses (13, 19), the figures and tables (8 to 12, 21), the load rounds (10a, 10b), the survey (15a to 17), the design arithmetic (1, 12, 13), the failure-pattern lines (5, 18), and the unchanged assertions and scripts (3).
- **Out of scope:** code quality, whether 12 s is the best limit, and files under docs/reviews/.
- **Escalate:** nothing. No finding changes the test's behavior or the case for the 12 s limit.
