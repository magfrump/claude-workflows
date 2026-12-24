Commit: 421bc4b7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake (branch fix/scrub-test-load-flake)
**Scope:** `git diff main...HEAD` without `docs/reviews/`: `test/scripts/dev-cycle.bats`, `docs/working/research-2026-12-22-scrub-test-load-flake.md`, and the three commit messages in `main..HEAD`
**Checked:** 2026-12-22
**Total claims checked:** 23
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Paths used below: `S` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`; `F1` = `S/f1` (this replicate's probes and logs); `TASKS` = `/tmp/claude-1000/-workspace/2d0ab6ea-1cc4-4594-b586-78b29ac24f37/tasks`. `RD` = `docs/working/research-2026-12-22-scrub-test-load-flake.md`. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "The kernel kills any one process, such as the scrub, at 12 s of CPU" (and the research doc's "A killed scrub cannot pass unseen: the run then ends with status 137, also when the scrub is killed after the digest's body has ended")

**Location:** `test/scripts/dev-cycle.bats:170-171`; `RD:30`, `RD:11`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the limit reaching both scrubs' perl through `bounded` → `dev-cycle.sh` → `scrub_reexec`, per-process counting, and status 137 for a stdout scrub killed after the body ended and for a killed stderr scrub; does not establish that 137 can only come from the CPU limit (any other SIGKILL gives it too).
**Legibility-target:** for-orchestrator-synthesis

The helper sets the limit, then execs the script, so every descendant inherits it: `bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }` (`test/scripts/dev-cycle.bats:173`). The scrubs are pipeline members, `{ DEV_CYCLE_SCRUBBED=1 bash "$self" "$@" 2>&1 1>&3 3>&- | scrub >&2; } 3>&1 | scrub` (`scripts/lib/dev-cycle-read.sh`, `scrub_reexec`; whole function read), under `set -euo pipefail` (`scripts/dev-cycle.sh:124`), so errexit ends the run with the pipeline's status before `exit "${PIPESTATUS[0]}"`.

Probe with the real `scrub_reexec`, the slow resume line and a 1 s limit: body ended about 1.0 s before the run did, status 137, 3 of 3. A slow scrub on stderr: 137. Three processes of 0.7 s CPU each (2.1 s in total) under the 1 s limit: status 0, so the count is per process. With the shipped 12 s limit and the slow scratch copy, the real test failed with 137.

Command `bash a.sh <worktree>`, cwd `F1`, exit 0, 2026-12-22T22:14:08-08:00; `bash many.sh`, cwd `F1`, exit 0, 22:16:45. (The three-process case inside `a.log` counted user time only and overran; `many.log` is the corrected run.)

**Evidence:** `test/scripts/dev-cycle.bats:173`, `scripts/dev-cycle.sh:124-136`, `scripts/lib/dev-cycle-read.sh:110-150`, `F1/a.log`, `F1/many.log`, `F1/slowtest.log`

---

## Claim 2: "work split over many processes, or slow without using CPU, meets only the 300 s that ends a hang" (and `RD:101`)

**Location:** `test/scripts/dev-cycle.bats:171-172`; `RD:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named gaps and the outer limit being the only other bound inside `bounded`; does not establish what an outer runner's own time limit would do.
**Legibility-target:** for-orchestrator-synthesis

A run whose processes used 2.1 s of CPU in total, and a run that slept 3 s, both returned status 0 under a 1 s limit. The only other limit in the helper is `timeout 300` (`test/scripts/dev-cycle.bats:173`).

Commands as in Claim 1, cwd `F1`, exit 0.

**Evidence:** `test/scripts/dev-cycle.bats:173`, `F1/a.log`, `F1/many.log`

---

## Claim 3: "137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set"

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named cause produces the named status; does not establish the converse (an out-of-memory kill also gives 137, and 99 also appears where a hard limit below 12 s is already in force).
**Legibility-target:** for-author

The probe gave 137 at the CPU limit, 124 at the outer timeout, and 99 where `ulimit -t 12` could not be set. The last comes from `ulimit -t 12 || exit 99` (`test/scripts/dev-cycle.bats:173`).

Command `bash a.sh <worktree>`, cwd `F1`, exit 0, 2026-12-22T22:14:08-08:00.

**Evidence:** `test/scripts/dev-cycle.bats:173-174`, `F1/a.log`

---

## Claim 4a: "On these 1200 lines the scrub took 1.2 s of CPU on a quiet machine"

**Location:** `test/scripts/dev-cycle.bats:179-180`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three saved quiet readings of the present scrub alone; does not establish idle figures for the whole digest run.
**Legibility-target:** for-author

The saved readings are `1.307 0.000`, `1.230 0.009` and `1.376 0.000` user/sys (`S/probe/quiet.out:2-4`): 1.24 to 1.38 s. 1.2 s is the lowest of the three; the precise text is "1.2 to 1.4 s", as commit a3b038c1 and `RD:54` have it.

**Evidence:** `S/probe/quiet.out:2-4`, `RD:54`

---

## Claim 4b: "and up to 4.7 s on a busy one; restarting each line per layer took 50 s"

**Location:** `test/scripts/dev-cycle.bats:180-181`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 4.7 s and 50 s figures against the saved outputs; does not establish an upper bound for heavier load.
**Legibility-target:** for-orchestrator-synthesis

Highest busy reading: `4.364 0.351`, that is 4.715 s (`TASKS/bichcykyu.output`, 20:37:43). Slow scrub, quiet: `50.274 0.053` (`S/probe/quiet.out:5`).

**Evidence:** `TASKS/bichcykyu.output`, `S/probe/quiet.out:5`

---

## Claim 4c: "and 109 s" (with the 127 s wall / 110 s CPU row, and "110 s of CPU" in the design table)

**Location:** `test/scripts/dev-cycle.bats:181`; `RD:44`, `RD:53`, `RD:90`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the plausibility of about 100 s on a busy machine; does not establish the exact figures, whose output is not among the saved files.
**Legibility-target:** for-author

None of the outputs named in the brief holds these readings. A tenth of the input (120 of the 1200 lines) through the slow scrub took 9.19 s of CPU at load 27 to 34, which scales to about 92 s, so the figures are plausible. Needed to verify: the saved output, or one full slow run on a busy machine. No conclusion depends on it: the 4.2-times margin uses the 50.3 s reading.

Command `bash r.sh <fast lib> <slow lib>`, cwd `F1`, exit 0, 2026-12-22T22:14:18-08:00.

**Evidence:** `F1/r.log`, `S/probe/quiet.out:5`

---

## Claim 5: "Nothing asserted about stripped characters changed" / "`scripts/dev-cycle.sh` and `scripts/lib/` do not change" / "the diff touches only the two limited runs, their status checks and comments"

**Location:** `RD:16-17`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test and script diff against main; does not cover the branch's review records under `docs/reviews/`, which are outside the brief's Paths list.
**Legibility-target:** for-automated-gate

The only removed non-comment lines are the two `run --separate-stderr timeout … bash "$DC"` lines and their two `[ "$status" -eq 0 ] || …` lines; the replacements keep `[ "$status" -eq 0 ]` (`test/scripts/dev-cycle.bats:177`, `:184`). The other additions are the helper and the message variable (`:173-174`), which serve those runs. The diff for `scripts/` is empty (paraphrased — no quote available because the claim covers absence of change).

**Evidence:** `test/scripts/dev-cycle.bats:157-194`, `git diff --stat main...HEAD -- scripts`

---

## Claim 6: How `scrub` works and what the test had before (one perl process, 4096-byte cut, resume 3 bytes back, old cost quadratic in depth; two runs, `timeout 20` and `timeout 10`)

**Location:** `RD:10`, `RD:12`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scrub body and the main-branch test; does not establish the history of when the resume line was introduced.
**Legibility-target:** for-orchestrator-synthesis

`$_ = substr($_, 0, 4096) . " [line cut at 4096 bytes]" if length($_) > 4096;` and `$i = $s > 3 ? $s - 3 : 0;` (`scripts/lib/dev-cycle-read.sh:119-129`, whole function read). `env … perl` execs, so it is one process. With equal bytes, ten times the depth cost the slow scrub 6.8 times the CPU, consistent with a quadratic term. Main's test has `timeout 20` after fixture 003 and `timeout 10` after fixture 004.

Command as in Claim 4c.

**Evidence:** `scripts/lib/dev-cycle-read.sh:114-131`, `F1/r.log`, `git show main:test/scripts/dev-cycle.bats` lines 167-177

---

## Claim 7: "`ulimit -t` is already used … in the arithmetic-eval skill (`ulimit -t 5 … timeout 5`) … No test in `test/` bounded CPU before this"

**Location:** `RD:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers uses of `ulimit` in `skills/` and `test/`; does not cover limits set by outside tools.
**Legibility-target:** for-author

`( ulimit -t 5 -v 1000000 2>/dev/null; timeout 5 python3 -c '` (`skills/arithmetic-eval/SKILL.md:43`). In `test/`, the other `ulimit` uses are a file-size limit (`ulimit -f 1`, `test/scripts/harness-feedback.bats:666`) and text to match.

**Evidence:** `skills/arithmetic-eval/SKILL.md:43`, `test/scripts/harness-feedback.bats:666`, `test/skills/mode1-equiv.bats:127`

---

## Claim 8: The "Failure-pattern grep", "Failure-pattern skip" and "Prior pruning grep" lines

**Location:** `RD:26-28`, `RD:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers format, the two entries' content and the empty pruning grep; does not establish that no other pattern entry is relevant.
**Legibility-target:** for-automated-gate

The forms match `Failure-pattern grep: <matches or 'no matches found'>` (`workflows/research-plan-implement.md:136`), `Failure-pattern skip: <reason>` (`workflows/pr-prep.md:72`) and `Prior pruning grep: no matches found for [keywords]` (`workflows/divergent-design.md:65`). FP-174 reads "another-process-deletes-an-entry-mid-listing" and FP-175 "echo-pipe-grep-q-sigpipe-141" (`docs/failure-patterns.md:316-317`), as summarized; the vanished entry in FP-174 was a directory rather than a plain file. The workflow's pruning grep with the four keywords returned nothing.

Command: `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "timeout|flak|\bCPU\b|test speed"`, cwd the worktree, no matches (rg exit 1), about 2026-12-22T22:17-08:00, output in `F1/prune.log`.

**Evidence:** `docs/failure-patterns.md:316-317`, `workflows/divergent-design.md:65`, `F1/prune.log`

---

## Claim 9: "What the two limits measured" table and "from 6.5 s to 28.5 s of wall time, and 6.2 s to 7.4 s of CPU"

**Location:** `RD:38-43`, `RD:57`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the heavy rows exactly and the other rows by re-measurement; does not establish the exact figures or load averages of the "36 to 40" rows, whose output is not saved.
**Legibility-target:** for-orchestrator-synthesis

Heavy rows: `A-fast load=65.55 st=0 2.405 wall 0.497 user 0.275 sys` and `B-fast load=63.11 st=0 28.508 wall 6.509 user 0.767 sys` (`TASKS/bl7cby9u9.output`), with the other four readings also matching after rounding. Re-measured at load 27 to 30: the 80 KB line 0.70 and 0.75 s of CPU, the 1200 lines 6.67 s wall and 6.52 s CPU, in line with the unsaved rows.

Command `bash S/probe/t.sh …` on a copy of the fixtures, cwd `F1`, status 0, 2026-12-22 about 22:14:45-08:00.

**Evidence:** `TASKS/bl7cby9u9.output`, `F1/t.log`

---

## Claim 10: "The scrub process alone" table: "present, 35 to 53 (17 runs), 3.37 to 3.83 s"; "heavy … (7 runs), 3.84 to 4.72 s"

**Location:** `RD:49-55`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers run counts and ranges against the saved output; does not establish the load averages (the output records runnable counts), nor the 109 s row (Claim 4c).
**Legibility-target:** for-author

Both ranges hold. The count of 17 does not: `TASKS/bichcykyu.output` has 19 readings before the busy loops began (20:32:02 to 20:37:13), and two more taken as they ended are in `TASKS/bl7cby9u9.output` (20:44:12 and 20:44:17: 3.70 and 3.84 s). The precise text is 19 runs with the same range, or 21 with a top of 3.84 s. The seven heavy readings are six in the first file and `20:44:09 running=91 … 3.720 0.118` in the second.

**Evidence:** `TASKS/bichcykyu.output`, `TASKS/bl7cby9u9.output`, `S/probe/quiet.out`

---

## Claim 11: Ratios: "about 1/30", "up to 3.8 times", "2.5 times under", "4.2 times over", "1.1 times" and "7.6 times"

**Location:** `RD:4`, `RD:57`, `RD:77`, `RD:91`, `RD:99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic from the readings and the direction and size of candidate 5's two ratios; does not establish 1.1 and 7.6 to the digit, whose readings are not saved.
**Legibility-target:** for-orchestrator-synthesis

4.715 / 1.239 = 3.8; 12 / 4.715 = 2.5; 50.327 / 12 = 4.2; busy 109 / 3.5 = 31, quiet 50.3 / 1.3 = 38, so "about 1/30" is right for the busy machine. Candidate 5 re-measured: present scrub 1.11 and 1.30 times; slow scrub 6.8 times, on a tenth of the lines.

Command as in Claim 4c.

**Evidence:** `F1/r.log`, `S/probe/quiet.out`, `TASKS/bichcykyu.output`

---

## Claim 12: "Four rounds, each with 32 busy loops for 75 s … new 16 passed, 0 failed; old 0 passed, 14 failed, all at the `timeout 10` run"; "80 to 92 s"; commit 047b7c28's "12 of 12"; commit 421bc4b7's durations

**Location:** `RD:61-66`; commits 047b7c28, 421bc4b7
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four rounds' pass and fail results, and the loads and durations of rounds 1 to 3; does not establish round 4's load (35 to 58), loop count or durations, for which only `log.1` to `log.7` are saved.
**Legibility-target:** for-orchestrator-synthesis

Rounds 1 to 3 ran `bash load.sh 32 75 new-fast old-fast …` and show 12 `new-fast exit=0` lines at 80 to 92 s and 12 `old-fast exit=1 … line 177` lines, load 50.45 to 85.77 (`TASKS/bj3zmx1y7.output`). Line 177 of the old test is the status check of its `timeout 10` run. `S/log.1` to `log.4` are `ok 1`; `log.5` and `log.6` are `status 124` at line 177. Round 4 also ran one slow copy (`log.7`), which the paragraph does not mention. Rounds 1 to 3 tested the first version of the change (047b7c28), as "one after the review's fixes" implies.

**Evidence:** `TASKS/bj3zmx1y7.output`, `S/load.sh`, `S/log.1`, `S/log.5`, `S/log.6`, `S/log.7`

---

## Claim 13: "fails at the 1200-line run, status 137" at both loads (29 s; 62 to 85 s)

**Location:** `RD:70-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the current test fails on the slow scrub at the 1200-line run on a busy machine; does not establish the 29 s and 85 s durations (not saved), nor a whole-test run on a quiet machine, which the doc says was not done.
**Legibility-target:** for-orchestrator-synthesis

The slow copy differs from the branch's scripts only in `$i = 0;` for the resume line (`diff -r`, whole tree). Re-run at load 36: `status 137 (137 = a process used 12 s of CPU, …)` at line 184, after 24 s. Saved heavy runs: `new-slow exit=1 62s status 137` and `65s` (`TASKS/bl7cby9u9.output`), and `S/log.7`.

Command `timeout 300 bats -f "the scrub strips C0" S/new-slow/test/scripts/dev-cycle.bats`, cwd the worktree, exit 1, 2026-12-22T22:15:17-08:00.

**Evidence:** `F1/slowtest.log`, `TASKS/bl7cby9u9.output`, `S/log.7`

---

## Claim 14: Design table reasons for candidates 1, 2, 3 and 4, and "The slowest single run timed took 28.5 s"

**Location:** `RD:85-100`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the measured reasons in the table; does not judge the choice, or candidates 6 to 9's qualitative reasons.
**Legibility-target:** for-author

Old test 0 of 14 (Claim 12). Fast run loaded 28.508 s wall (`TASKS/bl7cby9u9.output`), against the old comment's "restarting each line per layer took ~35 s on the authoring host" (`git show main:test/scripts/dev-cycle.bats`), so there is no gap for a wall limit. The per-process limit ends a slow scrub without waiting for it to finish (Claim 13).

**Evidence:** `TASKS/bl7cby9u9.output`, `git show main:test/scripts/dev-cycle.bats` lines 173-174

---

## Claim 15: "hermeticity-lint … 143 files"; "confine-tests --probe: exit 3" and its first line; "116 of 116 pass"

**Location:** `RD:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint, the probe and the scrub test at HEAD by running them, and the whole-file count by the saved log; does not establish the "load average about 50" of the whole-file run.
**Legibility-target:** for-automated-gate

Lint: `hermeticity-lint: 143 test file(s) checked, no unstubbed network spawns.`, exit 0. Probe: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, exit 3. Scrub test: `ok 1`, exit 0. `S/full2.log` has the plan `1..116` and 116 `ok` lines.

Commands `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe`, `bats -f "the scrub strips C0" test/scripts/dev-cycle.bats`, cwd the worktree, 2026-12-22T22:14:53 to 22:15:45-08:00.

**Evidence:** `F1/lint.log`, `F1/scrubtest.log`, `S/full2.log`

---

## Claim 16a: "Limits on how long a command may take" table: places, limits and reasons

**Location:** `RD:124-137`
**Type:** Configuration / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's place and limit, and six rows' times by re-running; does not re-time the FIFO back-pointer, `--timeout 3`, mode1-equiv and proxy rows.
**Legibility-target:** for-author

All ten rows exist with the stated limits, for example `run timeout 5 bash -c` (`test/cross-model-review-parse.bats:32`) and `[ $((SECONDS - t0)) -lt 20 ]` (`test/cc-isolated-functions.bats:2002`, `:2935`). No missing limit was found in this group. Times at load about 40: 0.07 and 0.29, 0.10, 0.16, 0.65, 0.27, 1.04 and 0.85 s, all within or under the table's.

One phrase is off: the cross-model row is called "the closest of these" at about 18 times, but the table's own "1.0 to 1.4 s" against 20 s for the exit-scan cases is about 14 times. The precise text is "the closest of the three regex guards".

Command `bats --timing -f <name> <file>` for each, cwd the worktree, all ok, 2026-12-22T22:16:54-08:00.

**Evidence:** `test/cross-model-review-parse.bats:32`, `test/cc-isolated-functions.bats:2002`, `test/cc-isolated-functions.bats:2935`, `test/cc-isolated-functions.bats:3212`, `test/cc-push.bats:530`, `test/lite-review-grammar.bats:160`, `test/hermeticity-lint.bats:391`, `test/cc-first-open.bats:284`, `test/guides-paste-check.bats:145`, `test/skills/arithmetic-eval/mode1-equiv.py:138`, `test/test_cc_sni_proxy.py:166-191`, `F1/survey.log`

---

## Claim 16b: "Polling loops that give up after 20 s or less" table: places, limits, counts and reasons

**Location:** `RD:139-153`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's place, limit and count of places; does not measure how likely each is to fail under load.
**Legibility-target:** for-author

The six `seq 200` feeds are `test/install-host.bats:173`, `:660`, `:1017`, `:1170`, `:1238` and `:1240`; the last sleeps 0.05 s a turn, hence "one 10 s" (paraphrased — no quote available because the claim is a count over six lines). The four fixed waits are `:174`, `:554`, `:661` and `:1171`. `:1018` also has a 1 s wait, but its test holds if the agent marker appears early, so load cannot fail it. `end=$((SECONDS + 20))` (`:579`) is `tmpdir_writer`. The dispatch row matches `timeout 20 flock "$f" sleep 20` and `for _ in $(seq 50); do … sleep 0.1` (`test/scripts/build-loop-dispatch.bats:152-153`).

**Evidence:** `test/install-host.bats:173-174`, `test/install-host.bats:546-558`, `test/install-host.bats:579`, `test/install-host.bats:660-661`, `test/install-host.bats:1017-1018`, `test/install-host.bats:1170-1171`, `test/install-host.bats:1238-1240`, `test/scripts/run-tests.bats:88-107`, `test/cc-isolated-functions.bats:2969`, `test/init-firewall-rules.bats:142`, `test/init-firewall-rules.bats:911`, `test/guides-paste-check.bats:219`, `test/scripts/build-loop-dispatch.bats:152-153`

---

## Claim 17a: "Load only makes these fire sooner, so it cannot fail them: `FO_TIMEOUT=1` in `test/cc-first-open.bats`"

**Location:** `RD:157`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests that set `FO_TIMEOUT=1`, demonstrated on the first; does not establish how likely load is to delay a `find` over a tiny tree by a full second.
**Legibility-target:** for-author

`FO_TIMEOUT` bounds the directory walks as well as the reads: `timeout "$FO_TIMEOUT" find .` (`devcontainer-config/cc-first-open.sh:253`, and again at `:263`). A walk over 1 s sets a different message, `FO_ERR="the walk took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"` (`:261`), and the scan returns before any read. The tests require the read message: `grep -q 'check incomplete: reading the matched files took longer than FO_TIMEOUT (1s)' "$OUT"` (`test/cc-first-open.bats:216`; the second test has the same check). So the wrong limit can fire first, and the test then fails.

Shown in a scratch copy whose `find` starts 1.5 s late: `not ok 1 reading the matched files past FO_TIMEOUT …`, output "the walk took longer than FO_TIMEOUT (1s)". The unchanged test passes. Correct text: load could fail these (unlikely: a `find` over a few files must take more than 1 s), and they belong in the first table as a 1 s limit. That also makes `--timeout 3` not "The shortest limit found" (`RD:135`).

Command `bats -f 'past FO_TIMEOUT' fo/test/cc-first-open.bats`, cwd `F1`, exit 1, 2026-12-22T22:16:47-08:00; the unchanged test exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:246-274`, `test/cc-first-open.bats:211-235`, `F1/fo.log`

---

## Claim 17b: The 0.2 s socket timeouts, `CC_FIREWALL_LOCK_WAIT=1` (3 places), the `health-check-lock.bats` paragraph and the "Not limits" paragraph

**Location:** `RD:157-161`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named places and why load does or does not fail them; does not cover `FO_TIMEOUT` (Claim 17a).
**Legibility-target:** for-author

The accept loop does `except socket.timeout: continue` (`test/test_cc_sni_proxy.py:147-148`) and the connect loop retries until its deadline (`:166-172`). `CC_FIREWALL_LOCK_WAIT=1` is at `test/init-firewall-rules.bats:1179`, `:1232` and `:1548`, each with the test itself holding the lock until the run returns. The lock case is `flock .git/health-check.lock sleep 4 &` then `sleep 0.5` (`test/scripts/health-check-lock.bats:43-44`). The second test there has the same pair (`:28-29`), but asserts that no waiting happens, so a late lock cannot fail it. The first case greps for "waiting for another health check" (`:22`), as described.

**Evidence:** `test/test_cc_sni_proxy.py:143-172`, `test/init-firewall-rules.bats:1169-1184`, `test/init-firewall-rules.bats:1228-1241`, `test/init-firewall-rules.bats:1546-1557`, `test/scripts/health-check-lock.bats:17-52`, `test/skills/arithmetic-eval/mode1-equiv.py:50`

---

## Claim 18: The drafted failure-pattern entry

**Location:** `RD:166-167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers format and vocabulary; does not cover whether the entry is worth adding.
**Legibility-target:** for-author

The four fields, the hyphenated symptom and the two categories fit: `resource-cap-wrong` "a limit bounded the wrong quantity" (`docs/failure-patterns.md:74`) and `adjust-the-cap` (`:101`). The schema's exact form is `- **FP-NNN** YYYY-MM-DD symptom:…` (`docs/failure-patterns.md:19`). The draft leaves out the number, which the text says, and also the date and the list marker, which it does not. The precise text would start `- **FP-NNN** 2026-12-22 symptom:…`.

**Evidence:** `docs/failure-patterns.md:19`, `docs/failure-patterns.md:74`, `docs/failure-patterns.md:101`

---

## Claim 19: Commit messages a3b038c1 and 421bc4b7: a killed scrub ends the run with its own status; 1.2 to 1.4 s and 50.3 s on a quiet machine; "19 code lines against main"

**Location:** commits a3b038c1, 421bc4b7
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these figures and the exit status (executed under Claim 1); does not cover statements about the rubric and earlier review findings, which this replicate was told not to read.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` gives `13 6 test/scripts/dev-cycle.bats`, 19 changed lines outside `docs/`, comments included. The quiet readings are those of Claims 4a and 4b. a3b038c1 also corrects 047b7c28's "No idle machine was available", and the saved quiet run supports the correction.

**Evidence:** `git diff --numstat main...HEAD -- test`, `S/probe/quiet.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17a** (`RD:157`): load can fail the `FO_TIMEOUT=1` tests, because the same limit bounds the `find` walks and gives a different message. Move them to the first table as "1 s, unlikely", and drop "The shortest limit found" at `RD:135`.

### Mostly Accurate
- **Claim 4a** (`test/scripts/dev-cycle.bats:179-180`): "1.2 s" is the lowest of three quiet readings; write "1.2 to 1.4 s".
- **Claim 10** (`RD:51`): 19 runs, not 17, in the saved output; the range is right.
- **Claim 16a** (`RD:130`): "the closest of these" holds only among the regex guards; the exit-scan cases are at about 14 times.
- **Claim 18** (`RD:167`): the drafted entry also lacks the date and the list marker.

### Unverifiable
- **Claim 4c** (`test/scripts/dev-cycle.bats:181`; `RD:44`, `RD:53`): the 109 s, 110 s and 127 s readings are in no saved output; a scaled re-run gives about 92 s. Needed: the output, or one full slow run on a busy machine.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved at the path given in your prompt, in the skill's format, with every load-bearing claim verdicted.
- **Answered:** all eight points of the brief. The mechanism, the load results and the purpose hold. The one Incorrect claim is in the survey and does not touch the test change.
- **Out of scope:** the files under `docs/reviews/`, code quality, and the merit of the chosen limit.
- **Escalate:** nothing.
