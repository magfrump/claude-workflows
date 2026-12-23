Commit: 041c6424

# Code Fact-Check Report

**Commit:** 041c6424
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows, checkout `/workspace/.worktrees/wt-2026-12-23-parallel-shellcheck`
**Scope:** `git diff main...HEAD` (041c6424): research doc, `scripts/health-check.sh`, `test/scripts/health-check.bats`, commit message
**Checked:** 2026-12-23
**Total claims checked:** 31
**Summary:** 22 verified, 6 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

The lint's result and fail-closed behaviour hold in every case I ran. Both Incorrect verdicts are sentences in the research doc: the Ctrl-C remark and the prior-pruning grep. The `wait -n` claim is true only under `bash -c`, which is how the timing harness and bats run the check, not how the real gate runs.

Conventions:
- `FC` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck/fc/r0`. `S` = its grandparent (the branch's raw logs). `DOC` = `docs/working/research-2026-12-23-parallel-shellcheck.md`.
- Executed claims ran in `FC` unless a cwd is given. Each log starts with its timestamp.
- bash 5.2.15, shellcheck 0.9.0, 16 cores.
- I read `check_shellcheck` whole (`scripts/health-check.sh:473-556`).

---

## Claim 1: "The median saving is 35.7 s" and both timing tables

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:8-32`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between both tables, the loads and the medians and the raw logs; does not establish that the timings would repeat (I did not re-time the lint).
**Legibility-target:** for-orchestrator-synthesis

Every cell matches `S/timing.txt` and `S/timing-gate.txt`. The savings are 36.0, 35.7 and 35.2 s, median 35.7. "43.8 to 44.4 s at a load near 2" matches the old rows of `S/timing-gate-waitn.txt` (`run 1 old: 43.8s … load 1.9->1.5`). Both harnesses use `time.monotonic()` and alternate the versions.

**Evidence:** `S/timing.txt:2-7`, `S/timing-gate.txt:1-6`, `S/timing-gate-waitn.txt:1-6`, `S/time-lint.py`, `S/time-gate.py`

---

## Claim 2: "`main` calls it once, after the suites … so a health run lints the repo twice"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers real-shellcheck lints of the whole repo; does not count small fixture-tree lints or stubbed whole-script runs.
**Legibility-target:** for-orchestrator-synthesis

`check_bats` then `check_shellcheck` (`scripts/health-check.sh:1125-1126`). `setup_file() { _run_and_cache }` runs `run bash "$SCRIPT"` once (`test/scripts/health-check.bats:29,34-36`). The other two whole-script runs go through `_run_linted_by_stub` (`:181,194`), and `health-check-lock.bats:10` copies the script into its own small tree.

**Evidence:** `scripts/health-check.sh:1116-1130`, `test/scripts/health-check.bats:27-36,161-194`, `test/scripts/health-check-lock.bats:10`

---

## Claim 3: "The files, the options, the lines printed, their order and the exit status stay as they were"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:40` (also `:3`, "reports exactly what it reported one file at a time")
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers clean files, findings, exits 1, 2 and 7, stderr-writing lints and output with no final newline, all through a pipe or file; does not cover shellcheck versions other than 0.9.0.
**Legibility-target:** for-author

- **Captured output:** identical to main's version. The only difference is the documented new message (`✗ a b/f2.sh` became `✗ a b/f2.sh: shellcheck could not start or did not finish (exit status: 7)`).
- **On a terminal:** the findings lose their colour. The lint now writes to a file (`>"$out/$i"`, `:539`), so shellcheck's automatic colour turns off. Under `script`, old printed `^[[33m^----^ SC2034 (warning)…`; new prints `^----^ SC2034 (warning)…`.
- **Precise version:** "the same when captured; on a terminal shellcheck's own colours are gone".
- **`set -e` / pipefail:** I found no path that changes a verdict. `wait -n || true` and `|| rc=$?` guard the failing commands.
- **Bare `wait`:** the function starts the only background jobs in the script's shell (paraphrased — no quote available because the claim is absence of other `&` jobs on main's path).

**Evidence:** `FC/behave.log` (`timeout 200 bash behave.sh`, exit 0, 2026-12-23T08:57:13-08:00), `scripts/health-check.sh:531-555`

---

## Claim 4: "No script here runs its own pool: `rg 'wait -n|xargs.*-P' scripts hooks` found none"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:46`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's `scripts/` and `hooks/` for that pattern; does not cover pools written another way.
**Legibility-target:** for-orchestrator-synthesis

`git grep` with the pattern on `main` returns nothing; on the branch it hits only this change. The `run-tests.sh` half also holds: `WARNING: --jobs … needs GNU parallel … running serially` (`scripts/run-tests.sh:519`).

**Evidence:** `scripts/run-tests.sh:516-519`; `git grep -nE 'wait -n|xargs.*-P' main -- scripts hooks`, cwd the checkout, about 08:54, no matches (output not saved to a file)

---

## Claim 5: "A comment line that starts with `# shellcheck` is read as a directive, and the lint then fails"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour in 0.9.0; does not establish "it happened twice while writing this change".
**Legibility-target:** for-orchestrator-synthesis

`# shellcheck lints this` gives `SC1073 (error): Couldn't parse this shellcheck directive`, rc 1.

**Evidence:** `FC/dir.sh`; `shellcheck -x -e SC1091 -s bash -S warning dir.sh`, exit 1, 2026-12-23 about 08:54 (output not saved to a file)

---

## Claim 6: "`wait -n` can miss a process that has already ended … it took 40.0, 15.5 and 21.2 s … which fits slots lost one by one … Counting the running lints before each start fixed the spread"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:52`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normally exiting and SIGKILLed jobs in bash 5.2.15, run as a script file and under `bash -c`; does not cover other bash versions or a re-timing of the first pool on the real files.
**Legibility-target:** for-author

The numbers match `S/timing-gate-waitn.txt`, and the inferred cause is real, but it depends on how bash was started:

| How it runs | Ended job, then `wait -n` | One start per `wait -n`, jobs running over time |
|---|---|---|
| `bash -c 'source …'` (`S/time-gate.py`, bats `_run_gate`) | missed, waits about 1 s for the next | decays: `7 7 4 4 4 3 3 3 2 1 1 1 1`, 10.6 s; other runs 3.0 to 4.4 s |
| `bash scriptfile` (the real gate) | returned at once | stays at 7 to 8, 2.6 to 2.8 s |

- In script-file mode I saw misses only for a job killed by a signal, or after a `jobs` call in the parent shell.
- So the 40.0 / 15.5 / 21.2 s spread is best explained by the timing harness. The real gate would probably not have lost those slots.
- The count loop is correct and harmless in both modes (about 3.0 to 3.3 s in each).
- **Precise version:** "under `bash -c`, or when a lint is killed, `wait -n` can miss …".
- "No test covers this" is true: a mutant with the first pool's loop passed every case.

**Evidence:** `FC/waitn-modes.log` (`bash one.sh`, `bash -c 'source ./one.sh …'`, exit 0, 2026-12-23T09:08:28-08:00), `FC/mutants.log` (`no-count-just-waitn | failed: []`), `S/timing-gate-waitn.txt`. The `7 7 4 4 …` run and the killed-job probe (`FC/miss2.sh`) are from 08:56:22, output not saved.

---

## Claim 7: "Started one directory up, both versions fail two clean files"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named files with the gate's options from two directories; does not re-check that no other file fails there.
**Legibility-target:** for-orchestrator-synthesis

Both files give rc 0 from the root and rc 1 from `.worktrees/`. The command and options are the same in both versions, and `S/compare2.txt` shows `✓ 398 ✗ 2` for each.

**Evidence:** `FC/startdir.log` (2026-12-23T09:09:32-08:00), `S/compare2.txt:1-3`

---

## Claim 8: Prior-failure summaries FP-147, FP-174, FP-190

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:55-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three entries' text and the quoted grep; does not establish that no other entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

- FP-147: `exit-status-read-through-process-substitution-is-lost`
- FP-174: `find-over-shared-ancestor-dir-exits-nonzero-when-another-process-deletes-an-entry-mid-listing`
- FP-190: `helper-called-inside-command-substitution-swallowed-its-awk-failure … value-went-silently-empty`

The quoted grep returns 27 lines, including all three.

**Evidence:** `docs/failure-patterns.md:289,316,332` (grep run in the checkout about 09:01, output not saved to a file)

---

## Claim 9: "Prior pruning grep: no matches found for `parallel`, `xargs`, `jobs`, `lint` in the records' 'Pruned candidates' sections"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:65`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word `lint`; does not claim the match bears on this decision (it concerns the hermeticity lint).
**Legibility-target:** for-author

Record 017's section `## Pruned candidates and why` contains `lint` twice:
- `docs/decisions/017-polyglot-test-hermeticity.md:125`: "a bats test in *this* repo cannot lint another repo"
- `:127`: "Prior pruning grep: matches found for [lint, hermetic, test, network, stub]"

Fix: "`lint` matches only record 017, about the hermeticity lint; not relevant here".

**Evidence:** `docs/decisions/017-polyglot-test-hermeticity.md:120-127`

---

## Claim 10: Option 3, "23.9, 24.3 and 24.0 s … it gives up about half the time a pool reaches"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:73`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the numbers and the ratio; does not establish the stated cause ("starts stall behind a slow file") by measurement.
**Legibility-target:** for-author

The three times match `S/timing-gate-window.txt`. "About half the time a pool reaches" is unclear: the logs give median 24.0 s against 15.1 s, so the window takes about 60% longer. The two were measured at different loads (4.3 to 6.7 against 6.9 to 11.6). Give the two medians instead.

**Evidence:** `S/timing-gate-window.txt:1-6`, `S/timing-gate.txt:1-6`

---

## Claim 11: Option 4 (`xargs -n2` with a static `sh -c` body), "Works, same speed"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:74`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the absence of evidence; does not say the claim is wrong.
**Legibility-target:** for-author

No kept log times this form. `S/timing.txt` timed plain `xargs -n1 shellcheck` with no `sh -c` and no status files (`"-n1","shellcheck"` in `S/time-lint.py`). Needed: a kept run, or the wording "expected to be the same speed".

**Evidence:** `S/time-lint.py`, `S/timing.txt`

---

## Claim 12: Options 1, 5, 6, 7, 8

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:71,75-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers "about 36 s", option 5's miss, the GNU parallel fallback, and option 8's serial run and stub refusal; does not cover option 7's load balance, which I did not measure.
**Legibility-target:** for-orchestrator-synthesis

One `shellcheck` call over every `scripts/*.sh` file took real 11.8 s, user 11.0 s, so it is serial. The stub requires `[ $# -eq 8 ]`, so it refuses more than one file. Claim 6 shows the miss option 5 worries about.

**Evidence:** `test/scripts/health-check.bats:166`, `scripts/run-tests.sh:516-519`, `FC/waitn-modes.log` (the option 8 timing, about 09:03, was not saved to a file)

---

## Claim 13: "One new message … Before, such a file printed the bare `✗ path`"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 7, 137, 126/127 and none; does not cover a crash that itself exits 1 to 4, which still prints the bare line (and still fails).
**Legibility-target:** for-orchestrator-synthesis

Old against new output is quoted in Claim 3. `${rc:-none}` prints `none` (`scripts/health-check.sh:552`).

**Evidence:** `FC/behave.log`, `FC/bats.log`

---

## Claim 14: "Same output" table and `cmp` result

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:105-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kept outputs and the counts; does not cover terminal output (Claim 3).
**Legibility-target:** for-orchestrator-synthesis

I re-ran `cmp` on the kept clean and planted outputs: no difference. The counts match `S/compare4.txt` (403/400/0/0 and 424/397/3/1). `old-health-check.sh` equals `e2eca848:scripts/health-check.sh`.
Small imprecision: "places 3, 200 and 398" are 0-based indexes. The faults are the 4th, 201st and 399th verdicts.

**Evidence:** `S/compare4.txt:1-10`, `S/run-compare.sh`, `S/planted.new.out`

---

## Claim 15: "Ten altered copies … all failed at least one of these cases … The unaltered copy passed" (and "the removed-`wait` copy below fails two cases")

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:123` (and the guard table above it)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten listed mutants plus three of mine; does not establish that every possible fault is caught.
**Legibility-target:** for-author

- Nine mutants failed at least one new case. The unaltered copy passed.
- **The removed-`wait` mutant is caught by timing only.** In 1 of 6 runs no new case failed, only the older `gate 6: a shellcheck warning …`. In 4 runs both failed; in 1 run only the new one failed. Every run was caught by some case.
- **Precise version:** "the removed-`wait` copy fails one or both of two cases, depending on timing, one of them an existing case".
- Reversing the verdict order was also caught.

**Evidence:** `FC/mutants.log` (`python3 mutants.py`, exit 0, 2026-12-23T08:57:14-08:00), `FC/nowait.log` (09:00:31-08:00)

---

## Claim 16a: "the verdict lines now appear together once all files are linted"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when verdicts print; nothing further.
**Legibility-target:** for-orchestrator-synthesis

The verdict loop (`scripts/health-check.sh:545`) starts after the bare `wait` (`:543`).

**Evidence:** `scripts/health-check.sh:531-554`

---

## Claim 16b: "Ctrl-C leaves up to 8 lints to finish by themselves, since bash starts background jobs with that signal ignored; each ends within seconds"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:125`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SIGINT sent to the check's process group during the real lint; does not cover SIGINT sent to the parent PID alone.
**Legibility-target:** for-author

- Bash does start the jobs with SIGINT ignored, but shellcheck installs its own handler. `/proc/<pid>/status` of a running lint shows `SigIgn: 0000000000000000` and `SigCgt: 0000000002081006` (bit 2, SIGINT, is caught).
- With 8 lints running, nothing was left 0.2 s after the signal. Two later completed runs were also clear within 0.1 to 0.2 s.
- **What Ctrl-C does leave** is the `mktemp -d` directory, because `rm -rf "$out"` (`scripts/health-check.sh:555`) is never reached. Each of my 4 interrupted runs left one. The doc does not mention this.

**Evidence:** `FC/int.log` (`timeout 60 python3 int.py <checkout>`, 2026-12-23T09:01:26-08:00; one of its three runs died on a `/proc` race in my probe). The run with 8 lints was at 08:55:36, output not saved.

---

## Claim 17: "Check 6 is about 30 to 65 s shorter, more on a busy machine"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:131`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the range against the logs; the low end is inferred across logs (about 44 s old at load 2, less about 15 s new), not measured as a pair.
**Legibility-target:** for-orchestrator-synthesis

The paired differences in `S/timing-gate.txt` are 66.4, 67.1 and 47.9 s, so the top is nearer 67.

**Evidence:** `S/timing-gate.txt`, `S/timing-gate-waitn.txt`

---

## Claim 18: "No doc outside this brief's paths needs an edit … The roadmap item … can be closed"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:132`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `docs/` (except `docs/reviews/`), `guides/`, `workflows/`, `skills/` and README, searched for serial-lint wording and the old timings; does not cover unusual phrasings.
**Legibility-target:** for-orchestrator-synthesis

The hits are dated records, the brief, the idea log and the roadmap item itself (`docs/roadmap.md:58`). `workflows/pr-prep.md:315` describes only the suites' `--jobs`.
The nearby claim "not an enforcement file by `hooks/live-verify-gate.sh`'s patterns" also holds: both patterns start `^devcontainer-config/` (`hooks/live-verify-gate.sh:116,124`).

**Evidence:** `docs/roadmap.md:58`, `docs/working/research-2026-12-22-health-run-cost.md:220`, `workflows/pr-prep.md:315`, `hooks/live-verify-gate.sh:116,124`

---

## Claim 19: `check_bats` comment, "so the gate gains less than that" (171 s / 154 s removed)

**Location:** `scripts/health-check.sh:393-401`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removal and the remaining sentence's sense; does not re-measure the suites.
**Legibility-target:** for-orchestrator-synthesis

Neither figure remains in the script (`rg '171 s|154 s'`), and the sentence reads whole: "so the gate gains less than that."

**Evidence:** `scripts/health-check.sh:393-401`

---

## Claim 20: "Lint 8 files at a time. Each lint leaves its exit status in a file of its own, and the verdicts below read those files, in list order"

**Location:** `scripts/health-check.sh:521-522`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cap, the per-file status and the order; the cap counts recorder jobs in this shell, so a lint orphaned by a killed recorder is not counted.
**Legibility-target:** for-orchestrator-synthesis

`while (( $(jobs -rp | wc -l) >= workers ))` (`:532`) guards each start, and only the parent starts jobs. The 9-worker, 1-worker and reversed-order mutants all fail.

**Evidence:** `scripts/health-check.sh:531-554`, `FC/mutants.log`

---

## Claim 21a: "`wait -n` only paces the starts, so a status it reports or misses decides nothing"

**Location:** `scripts/health-check.sh:522-523`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the verdict path; pacing (time) is Claim 21b.
**Legibility-target:** for-orchestrator-synthesis

`wait -n || true` discards the status (`:532`). The verdict comes only from `rc="$(cat "$out/$i.status" 2>/dev/null)" || rc=""` (`:547`).

**Evidence:** `scripts/health-check.sh:532,543-553`

---

## Claim 21b: "It can miss a lint that has already ended … one start per `wait -n` would lose a slot at each miss"

**Location:** `scripts/health-check.sh:523-525`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 in the two start modes; does not cover other versions.
**Legibility-target:** for-author

Same evidence as Claim 6. The miss, and the slot lost at each miss, are real under `bash -c`. When the script runs as a file, which is how the gate runs, I saw misses only for signal-killed jobs or after a parent-shell `jobs` call. Suggested wording: "Under `bash -c` (as the tests run it), or when a lint is killed, it can miss …".

**Evidence:** `FC/waitn-modes.log`

---

## Claim 22: "no temporary directory for shellcheck's output, so nothing was linted"

**Location:** `scripts/health-check.sh:527-530`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `mktemp -d` failing at the start; later loss of the directory is Claim 24.
**Legibility-target:** for-orchestrator-synthesis

The `fail` and `return` come before the lint loop. The bats case passes, and the mutant that swaps `fail` for `pass` is caught.

**Evidence:** `FC/bats.log` (ok 12), `FC/mutants.log`

---

## Claim 23: "[1-4] … the codes shellcheck itself exits with"

**Location:** `scripts/health-check.sh:551`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 0.9.0's documented non-zero codes; does not establish that a crash can never exit with one of them.
**Legibility-target:** for-orchestrator-synthesis

The man page lists 0 to 4. I produced 1 (finding), 2 (missing file), 3 (bad option) and 4 (bad format). A lint that cannot write its findings (`>/dev/full`) exits 1, so it still fails.

**Evidence:** `man shellcheck`, RETURN VALUES; runs in `FC` about 08:54 and 09:00 (output not saved to a file)

---

## Claim 24: Fail-closed: a killed lint, an unstartable shellcheck, a killed recorder, a vanished or full temp dir

**Location:** `scripts/health-check.sh:547-552`; `docs/working/research-2026-12-23-parallel-shellcheck.md:41`; commit message
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five cases failing the check and saying so; the full disk was emulated with `/dev/full`, not a real full filesystem (`unshare` is refused here).
**Legibility-target:** for-orchestrator-synthesis

- **Killed lint / unstartable / killed recorder:** 137, 126 or 127, and `none`. The bats cases pass.
- **Directory removed mid-run:** all 4 files print `✗ … (exit status: none)`, `FAIL=1`.
- **Status write fails:** the recorder's `echo` errors and `set -e` ends that subshell, leaving an empty or absent status, which falls to `*) fail`.
- **Directory made unwritable mid-run:** the affected file fails with `none`. Then `rm -rf "$out"` (`:555`) fails as the function's last command, and `set -e` ends the whole script with exit 1. Still closed, but later checks and the summary line do not run.

**Evidence:** `FC/behave.log`, `FC/bats.log` (ok 9 to 12)

---

## Claim 25: "The real one lints every shell file each time, and the gate 6 tests cover it"

**Location:** `test/scripts/health-check.bats:155-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the edited comment and that the stub's code is unchanged; nothing further.
**Legibility-target:** for-orchestrator-synthesis

The diff touches only comment lines there. Both stub-using tests and the older gate 6 cases pass.

**Evidence:** `FC/bats.log` (ok 2 to 7)

---

## Claim 26: "20 files, more than it lints at once … File names and the root have a space in them"

**Location:** `test/scripts/health-check.bats:479-483`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the spaces; does not cover names with newlines or globs.
**Legibility-target:** for-orchestrator-synthesis

`for i in {01..20}`, `"$root/f $i.sh"`, `root="$BATS_TEST_TMPDIR/a repo"`, against `workers=8`. The unquoted-path mutant fails three cases.

**Evidence:** `test/scripts/health-check.bats:484-496`, `FC/mutants.log`

---

## Claim 27: "The stub takes only the gate's own call on one existing file (as _run_linted_by_stub's does, but a refusal exits 99, which the gate reports)"

**Location:** `test/scripts/health-check.bats:480-482`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equal argument strictness and the refusal reaching a test failure; the "cannot start" case replaces the stub, and the no-temp-dir case never calls it.
**Legibility-target:** for-orchestrator-synthesis

Both stubs test `$# -eq 8`, the same seven-word string and `[ -f "$8" ]`. 99 falls to the `*)` branch, and the dropped-option mutant fails three cases.

**Evidence:** `test/scripts/health-check.bats:166,491`, `scripts/health-check.sh:552`, `FC/mutants.log`

---

## Claim 28: Comments inside the new cases ("in the order the gate lists them", "logs how many run beside it", "Kills the process that would have recorded the status")

**Location:** `test/scripts/health-check.bats:498-552`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments and that each guard's removal is caught (Claim 15's timing caveat applies to the final `wait`); order assumes two `find` runs over an unchanged tree agree.
**Legibility-target:** for-orchestrator-synthesis

The stub's `$PPID` is the `{ …; } &` subshell that would run `echo "$rc" >"$out/$i.status"`, and the case yields `none`. All five new cases pass.

**Evidence:** `FC/bats.log` (`timeout 500 bats -f 'gate 6:|detects skill file with|health-check exits 0' test/scripts/health-check.bats`, cwd the checkout, exit 0, 2026-12-23T09:01:40-08:00: 12 of 12 ok), `FC/hermet.log` (`scripts/hermeticity-lint --root .`, exit 0)

---

## Claim 29: Commit message

**Location:** commit `041c6424`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the medians, size, output and fail-closed statements; "The first pool lost slots" carries the verdict.
**Legibility-target:** for-author

- Medians 81.4 s and 15.1 s match `S/timing-gate.txt`.
- "About 130 code lines": the numstat is 35+15 and 86+2, so 138 changed or 121 added. Fair.
- "Output and exit status match the old loop" holds for captured output (Claim 3).
- "The first pool lost slots to `wait -n`" is true of the timing runs under `bash -c`, not shown for the gate as it runs (Claim 6).

**Evidence:** `git diff main...HEAD --numstat`, `S/timing-gate.txt`, `FC/waitn-modes.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16b** (`DOC:125`): Ctrl-C does not leave lints running. shellcheck catches SIGINT and all are gone within about 0.2 s. What stays behind is the temp directory.
- **Claim 9** (`DOC:65`): `lint` does match a "Pruned candidates" section, record 017 lines 125 and 127.

### Stale
- None.

### Mostly Accurate
- **Claim 21b** (`scripts/health-check.sh:523-525`) and **Claim 6** (`DOC:52`): the `wait -n` miss happens under `bash -c` or for killed jobs, not for normal exits when the script runs as a file. The 40.0 / 15.5 / 21.2 s spread is best explained by the harness.
- **Claim 29** (commit message): the same qualifier for "lost slots".
- **Claim 3** (`DOC:3,40`): on a terminal, shellcheck's colours are lost.
- **Claim 15** (`DOC:123`): the removed-`wait` copy is caught by timing; in 1 of 6 runs only an existing case caught it.
- **Claim 10** (`DOC:73`): replace "about half the time a pool reaches" with 24.0 s against 15.1 s, at different loads.

### Unverifiable
- **Claim 11** (`DOC:74`): no kept log for `xargs -n2` with `sh -c` being the "same speed".

Hallucination log: neither Incorrect claim invents a symbol or option, so no entry is due. I wrote nothing in the checkout, and my probes have ended.

## Goal-Alignment Note
- Success criterion (restated verbatim): "A code fact-check report in your final message, structured per the code-fact-check skill, with a verdict on every checkable claim in the diff."
- Answered: all six requested areas, with execution for the shell behaviour, fail-closed cases, mutants and tests.
- Out of scope: re-timing the full lint, a full health-check run, code-quality judgement. Not checkable: "happened twice while writing", and "memory, most likely" as the cause of a killed lint.
- Escalate: nothing blocks on correctness. For the critics: the temp directory left after Ctrl-C (Claim 16b), and `rm -rf "$out"` ending the whole script under `set -e` if it fails (Claim 24).
