Commit: 047b7c28

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-22-scrub-test-load-flake)
**Scope:** `git diff main...HEAD` (test/scripts/dev-cycle.bats, docs/working/research-2026-12-22-scrub-test-load-flake.md) and the message of commit 047b7c28
**Checked:** 2026-12-22
**Total claims checked:** 22
**Summary:** 13 verified, 3 mostly accurate, 0 stale, 5 incorrect, 1 unverifiable
**Commit:** 047b7c28
**Replication:** k=1 (loop pass, decision 031)

Abbreviations: DOC is `docs/working/research-2026-12-22-scrub-test-load-flake.md`. S is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake`. Captured output is in `S/a-fc/`, not in `docs/reviews/execution-logs/`, because this pass may write only this report. All commands ran from the worktree root unless a script changes directory. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "`scrub` ... cuts a line at 4096 bytes, and after each deletion it resumes 3 bytes before the deletion. The old algorithm restarted the line instead"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:10`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cut, the resume point and the large cost gap at depth 1300; does not establish the exact exponent of the old cost.
**Legibility-target:** for-orchestrator-synthesis

The whole function was read. `$_ = substr($_, 0, 4096) . " [line cut at 4096 bytes]" if length($_) > 4096;` and `$i = $s > 3 ? $s - 3 : 0;` (`scripts/lib/dev-cycle-read.sh`, in `scrub()`, quoted from the unit read to its end). With `$i = 0;`, 1200 lines of 1300 layers took 74.4 s of CPU and 12000 lines of 130 layers took 9.2 s; with the resume, 2.0 to 2.7 s for both.

Command: `bash S/probe/scrub1.sh SCRIPTS INPUT N`; cwd `S/probe`; exit 0; 2026-12-22T21:46:20-08:00.

**Evidence:** `scripts/lib/dev-cycle-read.sh:114`, `S/a-fc/slow.log`

---

## Claim 2: "The exit status is the child's, not the scrub's."

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:11`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `scripts/dev-cycle.sh` when a scrub is killed or fails; the claim does hold when both scrubs succeed. Does not establish the status for another caller of `scrub_reexec` that does not set `-e`.
**Legibility-target:** for-author

`exit "${PIPESTATUS[0]}"` is the last line of `scrub_reexec`, but it is not reached when a scrub fails. The caller has `set -euo pipefail` (`scripts/dev-cycle.sh:124`) and calls the function bare: `scrub_reexec "${BASH_SOURCE[0]}" "$@"` (`scripts/dev-cycle.sh:136`). With pipefail, a failed scrub makes the pipeline fail, and `-e` ends the script with the scrub's status.

Measured with the real `dev-cycle.sh`, the slow scrub, a small fixture and `ulimit -t 1`: the body reached its end about 0.8 s before the scrub was killed, and the run's status was 137 in 3 of 3 runs. This also explains why every slow run in DOC ended 137.

Correct version: the status is the child's when both scrubs succeed; a killed or failed scrub gives the scrub's own status, because the caller runs under `set -e` and pipefail.

Command: `bash S/a-fc/late-real.sh S/a-fc`; cwd worktree; exit 0; 2026-12-22T21:48:16-08:00.

**Evidence:** `scripts/dev-cycle.sh:124`, `scripts/dev-cycle.sh:136`, `scripts/lib/dev-cycle-read.sh:142-146`, `S/a-fc/late-real.log`

---

## Claim 3: "What the test asserts about stripped characters, and the fixtures, stay as they are"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:16`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every removed and added line of the test diff, and that `scripts/` is unchanged; does not judge whether the assertions are sufficient.
**Legibility-target:** for-automated-gate

The only removed lines are the two `run --separate-stderr timeout N bash "$DC"` lines, their two status checks and one two-line comment (paraphrased — no quote available because the claim covers absence of other changes). `git diff --stat main...HEAD` names only the doc and the test file.

**Evidence:** `test/scripts/dev-cycle.bats:157-197`

---

## Claim 4: "`ulimit -t` is already used to bound CPU in the arithmetic-eval skill ... No test in `test/` bounded CPU before this."

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live `ulimit -t` in `skills/` and `test/`; does not cover other resource limits (`test/scripts/harness-feedback.bats:666` uses `ulimit -f`).
**Legibility-target:** for-orchestrator-synthesis

`( ulimit -t 5 -v 1000000 2>/dev/null; timeout 5 python3 -c '` (`skills/arithmetic-eval/SKILL.md:43`). In `test/`, other `ulimit -t` hits are patterns or text only (paraphrased — no quote available because claim covers absence of code).

**Evidence:** `skills/arithmetic-eval/SKILL.md:43`, `test/skills/arithmetic-eval/mode1-equiv.py:50`

---

## Claim 5: "A scrub killed near its end can leave status 0, because the status is the child's and the child may already have finished."

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:30`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a scrub killed after the body ended, for `dev-cycle.sh` as it stands; does not establish that no other fault could give status 0 with a cut digest.
**Legibility-target:** for-author

The case was constructed and the status was 137, not 0, in 3 of 3 runs (Claim 2's command and log). A small script that calls `scrub_reexec` gave 137 with `set -euo pipefail` and 0 with `set -u` only, so the claim would hold only if the caller dropped `-e`. The doc labels it "inferred ... not seen in a run"; running it refutes it.

Command: `bash S/a-fc/status.sh WORKTREE S/a-fc`; exit 0; 2026-12-22T21:44:28-08:00.

**Evidence:** `scripts/dev-cycle.sh:124`, `S/a-fc/late-real.log`, `S/a-fc/status.log`

---

## Claim 6: "**No idle figures.** The machine never went idle while this was built: a watcher that waited for three samples in a row with at most 4 runnable processes found none." (also DOC:76 "On an idle machine: not run ... inferred" and the commit's "No idle machine was available, so the slow scrub's idle result is inferred")

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:46`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the author's own watcher output against the text; does not establish a run of the bats test itself at a quiet moment (the watcher timed the scrub alone).
**Legibility-target:** for-author

The watcher did find a quiet moment, 23 minutes before the commit (21:41:34). `S/probe/quiet.sh` prints `QUIET` only after three samples in a row at 4 or fewer runnable, and `S/probe/quiet.out` (written 21:18:47) holds:

```
QUIET
21:17:53 running=2/1304 wall/user/sys=1.199 1.307 0.000
21:17:55 running=3/1300 wall/user/sys=1.136 1.230 0.009
21:17:56 running=3/1303 wall/user/sys=1.262 1.376 0.000
21:18:47 running=3/1303 wall/user/sys=51.558 50.274 0.053
```

The first three rows are the present scrub, the last is the slow one. Correct version: at a quiet moment the present scrub took 1.2 to 1.4 s of CPU and the slow one 50.3 s, which is 4.2 times the 12 s limit. The conclusion (the slow scrub fails when idle) is therefore measured for the scrub process, and stronger than the inference.

**Evidence:** `S/probe/quiet.sh`, `S/probe/quiet.out`

---

## Claim 7: the tables of wall and CPU time, and "The same work took from 6.5 s to 28.5 s of wall time, and 6.2 s to 7.4 s of CPU"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:38-56`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the figures as readings taken at the stated loads; the summary sentence does match the table's own extremes. Does not cast doubt on the pattern, which reproduces.
**Legibility-target:** for-orchestrator-synthesis

No log of these readings was kept in `S`, and the load they were taken under has passed. At load 20 this pass measured lower values: the 80 KB line 0.44 to 0.72 s wall and 0.55 to 0.70 s CPU; the 1200 lines 3.4 to 3.8 s wall and 3.9 to 4.3 s CPU; the scrub alone 2.1 to 2.6 s CPU. The slow scrub took 74.4 s of CPU, against 109 s in DOC and 50.3 s when quiet. So CPU time moves with load more than the "6.2 to 7.4 s" range suggests. Needed to verify: the original output.

Command: `bash S/probe/t.sh LABEL REPO DC 3` and `scrub1.sh`; cwd `S/probe`; exit 0; 2026-12-22T21:45:32-08:00.

**Evidence:** `S/a-fc/timing.log`, `S/a-fc/slow.log`

---

## Claim 8: "new | 12 | 0 ... old | 0 | 12, all at the `timeout 10` run" (also in the commit message)

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:62-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the outcome under 32 busy loops (3 of 3 new pass, 3 of 3 old fail at line 177 with 124, rerun here); the count of 12 rests on the author's word, since the kept logs show one round (3 new, 3 old).
**Legibility-target:** for-orchestrator-synthesis

Rerun with the test at HEAD and main's test at once: new exit 0 in 61, 63 and 64 s; old exit 1, `status 124`, line 177, in 30 to 33 s. No busy loop was left. The loops ended at 55 s, so the new runs' last seconds were less loaded.

Command: `bash S/a-fc/loadrun.sh WORKTREE S S/a-fc`; exit 0; 2026-12-22T21:48:21-08:00.

**Evidence:** `S/a-fc/loadrun.log`, `S/log.3` to `S/log.8`

---

## Claim 9: "fails at the 1200-line run, status 137" with the resume line changed to `$i = 0;`

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:69-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failing line and status; the 29, 62 and 65 s durations depend on load (19 s here).
**Legibility-target:** for-automated-gate

`diff` of the scratch copy's library shows only `$i = 0;` against `$i = $s > 3 ? $s - 3 : 0;`. Its test differs from HEAD in comments only. The rerun failed at line 187 (`finished`) with status 137 after 19 s.

Command: `bats -f "the scrub strips C0" S/new-slow/test/scripts/dev-cycle.bats`; exit 1; 2026-12-22T21:49:34-08:00.

**Evidence:** `S/a-fc/slowtest.log`, `S/log.1`, `S/log.2`

---

## Claim 10: "9 times the work seen here (109 s down to 12 s) ... about 0.4 s of CPU ... 3 times the limit"; "2.5 times under the limit"; "about 1/30"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic from the doc's own readings (also DOC:4 and DOC:98); that the idle case was "not run" is Claim 6.
**Legibility-target:** for-orchestrator-synthesis

109/12 = 9.1; 3.4 to 3.8 s over 9.1 = 0.37 to 0.42 s; 35/12 = 2.9; 12/4.72 = 2.5; 3.6/109 = 1/30 (paraphrased — no quote available because these are calculations, not code).

**Evidence:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:50-54`

---

## Claim 11: "present algorithm: 1.1 times ... old: 7.6 times" (candidate 5)

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:90`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the approximate ratios on inputs of the two shapes; does not establish that a threshold between them is stable.
**Legibility-target:** for-orchestrator-synthesis

This pass got about 1.2 times (2.6 against 2.1 s) and 8.1 times (74.4 against 9.2 s). Command as in Claim 1.

**Evidence:** `S/a-fc/slow.log`

---

## Claim 12: "passes, 143 files checked"; "exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"; "116 of 116 pass"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:114-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three results in this container; the 116 tests were rerun with `bats` directly, unconfined, not through `scripts/run-tests.sh`.
**Legibility-target:** for-automated-gate

Lint: `143 test file(s) checked, no unstubbed network spawns.`, exit 0. Probe: the quoted first line, exit 3. Tests: `1..116`, 116 ok, exit 0.

Commands: `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe`, `bats test/scripts/dev-cycle.bats`; 2026-12-22T21:45 to 21:49:53-08:00.

**Evidence:** `S/a-fc/lint.log`, `S/a-fc/full.log`, `S/a-fc/full.tap`

---

## Claim 13: the survey's rows of limits and polling loops, except the rows in Claims 14 to 16

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:120-149`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each listed limit's value and purpose, and seven of the quoted durations in order of magnitude; "could load fail it" is a judgment from those durations, not a load test.
**Legibility-target:** for-orchestrator-synthesis

Every listed limit was found at the stated value (paraphrased — no quote available because the rows span nine files). At load 18 the timed tests took 0.05 to 0.6 s, below the doc's figures at load 45. One small slip: the "SIGTERM mid-resolution" loop waits for the `dig` stub (`grep -q '^dig ' "$CMD_LOG"`, `test/init-firewall-rules.bats:912`), which comes after the stubbed `curl` fetch, so it is not the script's first stubbed call.

Command: `bats -T -f NAME FILE` for each; exit 0; 2026-12-22T21:46:14-08:00.

**Evidence:** `test/lite-review-grammar.bats:160`, `test/hermeticity-lint.bats:391`, `test/cross-model-review-parse.bats:32`, `test/cc-first-open.bats:284`, `test/cc-push.bats:530`, `test/cc-isolated-functions.bats:2002`, `test/cc-isolated-functions.bats:2935`, `test/cc-isolated-functions.bats:2969`, `test/cc-isolated-functions.bats:3212`, `test/guides-paste-check.bats:145`, `test/test_cc_sni_proxy.py:166-191`, `test/install-host.bats:579`, `test/scripts/build-loop-dispatch.bats:152`, `S/a-fc/survey-times.log`

---

## Claim 14: "`mode1-equiv.py`, `timeout=10`, and the skill's own `timeout 5 python3` that it runs | 10 s, 5 s"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:134`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 5 s half; the `timeout=10` half is right, and so is "Unlikely".
**Legibility-target:** for-author

The script does not run the skill's wrapper. `split_mode1` strips it and returns the inner program, and `evaluate` runs that program directly:

```python
# test/skills/arithmetic-eval/mode1-equiv.py:137-138
r = subprocess.run(["python3", "-c", program], input=expr + "\n",
                   capture_output=True, text=True, timeout=10)
```

(excerpt ends :138; enclosing evaluate() continues to its last return — read). Correct version: the only limit there is 10 s; `timeout 5` is text matched by `HEAD_RE` (`:50`), and belongs in the doc's "Not limits" paragraph.

**Evidence:** `test/skills/arithmetic-eval/mode1-equiv.py:49-53`, `test/skills/arithmetic-eval/mode1-equiv.py:134-149`

---

## Claim 15: "`test/scripts/health-check-lock.bats` ... sleeps 0.5 s for `flock` to start and holds the lock 4 s, so a start slower than either could fail it (possible)"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:153`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which of the file's tests a slow start can fail, by reading; no load run was made on this file.
**Legibility-target:** for-author

It holds for the `HEALTH_CHECK_LOCK_WAIT` test (`:43-46`), which needs the lock held to get exit 75. It does not hold for the nested-run test (`:28-31`), which has the same two waits but asserts that the run does not wait (`[[ "$output" != *waiting* ]]`), so a late `flock` cannot fail it. The file's first test has a separate window the doc omits: the second run must reach the lock while the first still holds it, and the stub holds it for about `sleep 1` (`:12`).

**Evidence:** `test/scripts/health-check-lock.bats:12-50`

---

## Claim 16: the survey is the list of "Other wall-clock limits of 20 s or less in test/", including "Limits a test wants to be reached"

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:118-155`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers completeness against this pass's own search (`timeout`, `SECONDS`, `seq` loops, `sleep`, `_WAIT=`); does not prove that nothing else is missing.
**Legibility-target:** for-author

No missing `timeout N` or polling loop was found. Missing, all of other forms:

- Wanted limits: `CC_FIREWALL_LOCK_WAIT=1` in `test/init-firewall-rules.bats:1179`, `:1232` and `:1548`. The lock is held throughout, so load cannot fail them.
- Fixed windows of 20 s: `PARK` in `test/scripts/run-tests.bats:107` (`exec sleep 20`) and `SLOW_DIG` in `test/init-firewall-rules.bats:142` (`sleep 20`). The test must act before the sleep ends. Unlikely.
- Fixed windows of 1.5 to 2 s in `test/install-host.bats:174`, `:554-558`, `:661` and `:1171`: a review must be produced, or a swap undone, within the sleep. Possible under load.

**Evidence:** `test/init-firewall-rules.bats:142`, `test/init-firewall-rules.bats:1179`, `test/scripts/run-tests.bats:107`, `test/install-host.bats:174`, `test/install-host.bats:554-558`

---

## Claim 17: "FP-174: a gate flaked under parallel load because another process deleted a listed file. FP-175: a pipe into `grep -q` flaked under load", and the drafted entry's `cause:` and `fix:` tags

**Location:** `docs/working/research-2026-12-22-scrub-test-load-flake.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' content and that both tags exist in the vocabulary; does not judge the tag choice.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:316-317` match. `resource-cap-wrong` is "a limit bounded the wrong quantity, or was missing entirely" (`:74`) and `adjust-the-cap` is "bound the quantity that actually grows" (`:101`).

**Evidence:** `docs/failure-patterns.md:74`, `docs/failure-patterns.md:101`, `docs/failure-patterns.md:316-317`

---

## Claim 18: "\"Fast\" is CPU time per process, not wall time ... The kernel kills a process, the scrub included, at 12 s of CPU; the 300 s of wall time only ends a hang."

**Location:** `test/scripts/dev-cycle.bats:169-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-process counting, inheritance by the scrub's perl, waiting not counted, and SIGKILL; "load alone does not fail it" is supported by the runs in Claim 8, not proved for any load. The 300 s limit was not waited out.
**Legibility-target:** for-orchestrator-synthesis

`ulimit -t 12` sets the soft and hard limits together, so the process gets SIGKILL. A perl loop at 1 s ended 137; `sleep 3` at 1 s ended 0. A slow scrub under `bounded` was reported `Killed` in the `env ... perl` stage.

Command: `bash S/a-fc/status.sh WORKTREE S/a-fc`; exit 0; 2026-12-22T21:44:28-08:00.

**Evidence:** `test/scripts/dev-cycle.bats:173`, `S/a-fc/status.log`

---

## Claim 19: "A scrub killed late can leave status 0, so the digest's last section must be there too."

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated reason only. That section 8 is the digest's last section is right, and the check does catch a cut digest.
**Legibility-target:** for-author

A scrub killed after the body ended gives 137 (3 of 3, Claim 2), because `dev-cycle.sh` runs under `set -euo pipefail`. `## 8. Skipped inputs` is the last heading the script prints (`scripts/dev-cycle.sh:824`), and only its body follows; the killed runs had no such line. Correct version: a killed scrub already gives a non-zero status; the section check is a second guard, needed only if the script stopped passing on a scrub's failure.

**Evidence:** `scripts/dev-cycle.sh:124`, `scripts/dev-cycle.sh:824-830`, `S/a-fc/late-real.log`

---

## Claim 20: "status $status (137 = a process passed 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set), or the digest was cut short"

**Location:** `test/scripts/dev-cycle.bats:177`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 137 and 99 by execution and 124 from `timeout`'s documented status; 137 can also come from any other SIGKILL, such as the out-of-memory killer. `finished` fails on every non-zero status, 141 and 1 included.
**Legibility-target:** for-orchestrator-synthesis

With the hard limit at 5 s, `ulimit -t 12` failed and the run ended 99. Killed scrubs ended 137 at limits of 1, 2 and 12 s; 141, 0 and 1 did not appear. `run --separate-stderr bounded` works with the function, and `finished` called bare fails the test (Claim 9: "`finished' failed", line 187).

**Evidence:** `S/a-fc/status.log`, `S/a-fc/slowtest.log`

---

## Claim 21: "On these 1200 lines, on a busy 16-CPU machine, the scrub took 3.4 to 4.7 s of CPU; restarting each line per layer took 109 s."

**Location:** `test/scripts/dev-cycle.bats:183-184`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the figures as one machine's readings at a load average of 35 or more; the raw readings were not kept.
**Legibility-target:** for-author

`nproc` is 16. Both figures depend on how busy the machine is: at a load average near 20 this pass measured 2.1 to 2.6 s and 74 s, and the author's quiet run gave 1.2 to 1.4 s and 50 s. Precise version: 1.2 s (quiet) to 4.7 s (every CPU busy), against 50 s (quiet) to 109 s (busy). The gap around 12 s holds throughout.

**Evidence:** `S/a-fc/timing.log`, `S/a-fc/slow.log`, `S/probe/quiet.out`

---

## Claim 22: "The test told a fast scrub from a slow one with `timeout 10`, which also counts waiting for a busy CPU ... with the slow scrub put back in a scratch copy, the new one fails (status 137)."

**Location:** commit 047b7c28 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two sentences; the 12-of-12 counts are Claim 8 and the "No idle machine was available" note is Claim 6 (Incorrect).
**Legibility-target:** for-orchestrator-synthesis

Main's test has `run --separate-stderr timeout 10 bash "$DC"` (`test/scripts/dev-cycle.bats:176` on main). The slow-scrub result is Claim 9's run.

**Evidence:** `S/a-fc/slowtest.log`, `S/a-fc/loadrun.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:11`): a killed scrub's own status is returned, because the caller has `set -euo pipefail`; the child's status is returned only when both scrubs succeed.
- **Claim 5** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:30`): a scrub killed after the body ended gives 137, not 0 (3 of 3).
- **Claim 6** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:46`, `:76`, and the commit message): the watcher did find a quiet moment at 21:17; use its figures (1.2 to 1.4 s and 50.3 s of CPU).
- **Claim 14** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:134`): `mode1-equiv.py` does not run the skill's `timeout 5`; only its own 10 s limit applies.
- **Claim 19** (`test/scripts/dev-cycle.bats:174`): the same false reason as Claim 5, in the test's comment.

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:153`): true of one of the two tests with those waits; the file's first test has a further window of about 1 s.
- **Claim 16** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:118-155`): add `CC_FIREWALL_LOCK_WAIT=1`, the two 20 s sleeps and the 1.5 to 2 s windows in `test/install-host.bats`.
- **Claim 21** (`test/scripts/dev-cycle.bats:183-184`): give the quiet figures too, or say the range is for a load average of 35 or more.

### Unverifiable
- **Claim 7** (`docs/working/research-2026-12-22-scrub-test-load-flake.md:38-56`): the original timing output was not kept; the pattern reproduces with lower values at lower load.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/code-fact-check-report-2026-12-22-scrub-test-load-flake.md in the worktree, in the skill's format, with every load-bearing claim verdicted.
- **Answered:** all eight points in the task. The fix does what it says: it passed under load where the old test failed, and it fails on the slow scrub.
- **Out of scope:** code quality, the choice of 12 s, and the unchanged comment in `scripts/lib/dev-cycle-read.sh` ("Exit status: the body's (pipefail; scrub itself does not fail)"), whose premise does not hold for a killed scrub.
- **Escalate:** the commit message repeats Claim 6; correcting it means amending the commit or stating the correction in a later one.
