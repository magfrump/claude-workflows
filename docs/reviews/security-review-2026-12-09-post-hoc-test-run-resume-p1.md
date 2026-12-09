# Security Review — post-hoc review of merge f975ba97cb2c (test-run --resume and run report), pass 1

**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md` (scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, the Q-429 hunk of docs/working/questions.md), read in full at HEAD 8289e3526414 (the in-scope files are byte-identical to the merge: `git diff --stat f975ba97cb2c HEAD -- <files>` is empty)
**Date:** 2026-12-09
**Based on:** docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md (k=1; 30 Verified, 1 Mostly accurate, 2 Unverifiable, 0 Incorrect)
**Threat model:** docs/constraints.md on main, S1 and H1, as pasted in the brief.

Commit: 8289e3526414 (review target: merge f975ba97cb2c)

No HALT block: no escalation pattern matched (no secrets, no endpoints, no TLS, no keys; the one shell-exec sink takes argv elements, not re-parsed strings).

## Trust Boundary Map

```
B1: [.bats/last-run: expected=, prev-log=, file list]   → [run_log_field / run_log_files; RUN_LOG_COUNT_RE; test_file_path] → [bats argv, arithmetic, log paths]
B2: [run logs .bats/.bats/run-logs/*.log (bats-written)] → [run_log_newest (basename) / run_log_folded / run_log_results]  → [verdict, fold rewrite via mv, report text]
B3: [.bats test files named in last-run]                 → [run_log_names regex parse (report) / test_file_path (resume)] → [terminal output / bats execution]
B4: [operator instructions: report "Next:" text, Q-429 command, guide paragraph] → [human at a host terminal] → [kill -TERM to a process group, output file in .bats/]
```

| Label | Source | Mutability | Trust classification (per sink class) |
|---|---|---|---|
| S1 | `.bats/last-run` | runtime-mutable (written by the runner each recorded run; any same-uid process or hand edit can change it) | UNTRUSTED for exec (which files bats runs) and arithmetic sinks; trusted for availability only (a bad value may make a mode refuse) |
| S2 | run-log file names (`find -printf '%f'`) | runtime-mutable, bats-chosen (`<UTC time>[-n].log`) | basename by construction, so trusted for path construction under RUN_LOG_DIR; untrusted for nothing else it reaches |
| S3 | run-log lines (bats-written `<state> <file>\t<encoded name>`) | runtime-mutable | UNTRUSTED for verdict decisions (fold resolves them, verdict counts them); never reaches exec or arithmetic without a numeric source (`wc -l`, awk counts) |
| S4 | `.bats` test-file contents | repo content (agent- or owner-authored) | trusted for exec (they are the test suite, run on purpose); text decoded from them reaches the terminal |
| S5 | `RUN_LOG_DIR`, `RUN_LOCK`, `LAST_RUN`, `REPO_ROOT` | code-constant / derived from `$0` | trusted |
| S6 | literal call-site arguments (`run_log_field ... expected`, `run_log_encode ... encoded`, `count_state '^failed$'`) | code-constant | trusted |

What enters from outside the code is a set of files in the checkout's gitignored `.bats/` (S1–S3) and the test files themselves (S4). The diff's new boundary is B1's resume path: `--resume` now takes its file selection from S1 rather than from `find` or argv, and runs it through the existing FILE check (`test_file_path`) before exec. The diff assumes S2 names are basenames (they are, by `-printf '%f'`) and that S1's `expected` may be anything (it is regex-guarded before every arithmetic use).

## Findings

#### F1. `prev-log` from `.bats/last-run` is joined to the log directory without a basename check

**Severity:** Informational
**Location:** `scripts/run-tests.sh:297`, `scripts/run-tests.sh:304-308`, `scripts/run-tests.sh:314`; `scripts/test-run-report.sh:43`, `scripts/test-run-report.sh:64`
**Boundary:** B1
**Move:** #2 (implicit sanitization assumption), #12 (path construction sweep)
**Confidence:** High (on mechanism); the reachability is out of scope
**Legibility-target:** code reader of run-tests.sh

Evidence (verbatim):

```
scripts/run-tests.sh:297    prev_log="$(run_log_field "$LAST_RUN" prev-log)"
scripts/run-tests.sh:304    if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
scripts/run-tests.sh:308        run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
scripts/test-run-report.sh:64  results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"
```

`prev_log` is whatever follows `prev-log=` in S1. The runner writes it from `newest_log` (`find ... -printf '%f\n'`, a basename, `scripts/run-tests.sh:530`), so on every honest path it names a file in RUN_LOG_DIR. A hand-edited or otherwise rewritten `last-run` holding `prev-log=../../last-run` (or an absolute-looking `../` chain) makes the fold and the report read an arbitrary readable file as the "previous log". The sink is read-only and filtered: only lines matching `^(passed|failed) ` are taken from it (`scripts/lib/run-log.sh:35`), and the write target of the fold is `$RUN_LOG_DIR/$last_log`, where `last_log` is the S2 basename, never `prev_log`. The worst outcome is a wrong verdict (a status-filtered line resolved from a foreign file), not a write or exec. Reaching it needs a deliberately altered `last-run`, which is out of scope (constraints S1): an honest slip does not produce a `../` in a field the runner writes.

**Recommendation:** None required. If ever touched, `[[ "$prev_log" == */* ]] && prev_log=""` is a one-line guard that costs nothing.

#### F2. `--resume` exit status covers only the resumed tests, and its "nothing to resume" path exits 0 even when the log holds failures

**Severity:** Informational
**Location:** `scripts/run-tests.sh:330-333`, `scripts/run-tests.sh:502`, `scripts/run-tests.sh:538`
**Boundary:** B2
**Move:** #3 (error path / what a caller reads as success), #5 (invert: what does exit 0 prevent?)
**Confidence:** High (read-static); no current gate is affected
**Legibility-target:** any future caller (health check, build loop) that scripts `run-tests.sh --resume`

Evidence (verbatim):

```
scripts/run-tests.sh:330    if [[ "$verdict" == complete ]]; then
scripts/run-tests.sh:331      echo "--resume: the last run ($last_log) recorded all $expected tests; nothing to resume (scripts/test-run-report.sh reports it; --failed re-runs its failures)"
scripts/run-tests.sh:332      exit 0
scripts/run-tests.sh:502  [[ "$resume" == true ]] && bats_args+=(--filter-status missed)
scripts/run-tests.sh:538  exec bats "${bats_args[@]}" "${files[@]}"
```

`complete` (`scripts/lib/run-log.sh:75-81`) is a count verdict; it says nothing about failures, so a completed run with failures makes `--resume` exit 0. After a real resume, the exit status is bats' for the missed tests only; failures recorded earlier in the chain do not reach it. The help text says this ("0 when nothing is left", `scripts/run-tests.sh:43`), and the only documented consumer, the Q-429 command, ends in `scripts/test-run-report.sh`, which reads the whole folded record. `rg -- '--resume'` over scripts/, hooks/ and skills/ finds no gate that reads `--resume`'s exit status. So this is not a gate bypass today; it is a semantics trap for an honest slip later (a loop that writes `run-tests.sh --resume && merge`).

**Recommendation:** No change needed now. If a gate ever adopts `--resume`, have it read `test-run-report.sh`'s verdict (or add an exit code for "complete with failures") rather than the runner's status.

No finding at Low or above. The earlier security ambers were re-checked: A1 (resume path check) holds under execution (see Untested bypass candidates for the probe set); A20 (count guard) holds under execution; A22 (`run_log_field` key in a sed script) has only literal callers (`expected`, `prev-log` at `scripts/run-tests.sh:296-297`, `scripts/test-run-report.sh:42-43`).

Fact-check Claim 13a (a lone unresolved `status-filtered failed` line is counted as a pass, while bats' missed filter re-runs that test) has no security consequence: the effect is one extra execution of a test the suite already runs, and the count stays consistent because the folded record keeps the line. Reachable only after a log of the chain is deleted by hand.

## Untested bypass candidates

Guard: `test_file_path` applied to `--resume`'s last-run files (`scripts/run-tests.sh:225-242`, `scripts/run-tests.sh:342`). Tested by extracting the function and running it against a fixture tree under the scratch dir (`timeout 5 bash tfp.sh <root> <path>`):

| Candidate | Result |
|---|---|
| `test/sub/link.bats` symlink to a file outside test/ | rejected, "not under test/" |
| `test/dirlink/x.bats` through a symlinked directory leading outside | rejected, "not under test/" |
| `test/../../outside/x.bats` (`..` traversal) | rejected, "not under test/" |
| a path with an embedded newline (two paths as one argument) | rejected, "no such test file" (and `run_log_files` splits on newlines, so each line is checked alone) |
| an outside path that symlinks back into test/ | accepted, printed as the resolved in-test path (intended: the resolved file is under test/) |
| relative `test/a.bats` | resolved against REPO_ROOT, accepted |

Guard: `RUN_LOG_COUNT_RE` before arithmetic (`scripts/lib/run-log.sh:74-81`). Tested by sourcing the library and calling `run_log_verdict` with two results: `2` → complete; `08`, `02`, empty, `?`, `9999999999999999999`, `a[$(touch pwned)]`, ` 2`, `2 `, `2\n3`, `0x2` → partial; no `pwned` file was created.

Listed, not tested:

- **Directory component swapped between `realpath -e` and `exec bats`** (`scripts/run-tests.sh:236` vs `:538`): needs a concurrent writer deliberately racing the runner inside test/; out of scope (constraints S1), and the lock does not cover test/.
- **Terminal control sequences in a test name** printed by the report (`scripts/test-run-report.sh:132`, names from `run_log_names` on S4): needs a test file authored with raw escape bytes in an `@test` name; repo-authored, out of scope (constraints S1). Not executed.
- **Non-regular files named in last-run** for the report's `run_log_count` (`scripts/test-run-report.sh:99`): the `[[ -f "$f" ]]` check excludes FIFOs and devices by reading; not executed.

## Endorsement Claims

- **Claim:** `--resume` hands bats only last-run files whose fully resolved path is under the checkout's test/ directory; any other entry makes the runner exit 1 before bats starts.
  **Location:** `scripts/run-tests.sh:336-347`, `scripts/run-tests.sh:225-242`
  **Evidence:** executed
  **Verified:** `test_file_path` run on the six candidates above; the in-repo test "--resume refuses a .bats/last-run that names a file outside test/" (`test/scripts/run-tests.bats`) read.
  **Not verified:** the full runner end-to-end with a symlinked-directory entry in last-run (only the extracted function was executed).
  **route: code-fact-check**

- **Claim:** every arithmetic or `-eq`/`-ne` use of last-run's `expected` value is preceded by an anchored `RUN_LOG_COUNT_RE` match, so the value never reaches bash arithmetic evaluation unvalidated.
  **Location:** `scripts/lib/run-log.sh:79`, `scripts/test-run-report.sh:76`, `scripts/test-run-report.sh:83`
  **Evidence:** executed (for `run_log_verdict`); read-static for the two report lines
  **Verified:** the probe set above against `run_log_verdict`; the report's two uses read with their `[[ "$expected" =~ $RUN_LOG_COUNT_RE` guards on the same line.
  **Not verified:** the report run end-to-end with a hostile `expected=` value.
  **route: code-fact-check**

- **Claim:** the fold writes only to `$RUN_LOG_DIR/$last_log`, where `last_log` comes from `find -printf '%f'` (a basename), through a `mktemp` file in `.bats/` moved over it.
  **Location:** `scripts/run-tests.sh:291`, `scripts/run-tests.sh:304-311`, `scripts/lib/run-log.sh:14-17`
  **Evidence:** read-static
  **Verified:** the assignment of `last_log` and the three write operations (`>`, `chmod --reference`, `mv -f`) read; the fact-check executed the temp-file placement and cleanup.
  **Not verified:** behaviour when `$RUN_LOG_DIR/$last_log` is itself a symlink (bats does not create one; not exercised).
  **route: code-fact-check**

- The new test helpers stop what they start by PID (`kill -TERM "$pid"` on the `timeout` they launched; teardown kills `$(cat "$T/sleep.pid")`), wrap background runs in `timeout -s TERM 60`, and invoke no network-capable binary (read-static, `test/scripts/run-tests.bats:38-100`, `:520-560`). Not verified: a run of the suite under `scripts/hermeticity-lint`.

## Primitive sweep

Primitive: process exec / argv construction

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:538` `exec bats "${bats_args[@]}" "${files[@]}"` | S1 (resume), S5/find (other modes) | `test_file_path` for resume; argv elements, no re-parse | cleared, executed probe |
| `scripts/run-tests.sh:527` `bats --count "${files[@]}"` | same files | same | cleared |
| `scripts/run-tests.sh:516` `parallel --plain --version` | S5 | none needed | cleared, no input |
| `scripts/lib/run-log.sh:65` `sed -n "s/^$2=//p"` (key in a sed script) | S6 literal keys | callers literal | cleared (A22) |
| `scripts/test-run-report.sh:66` `awk -v s="$1"` | S6 literal regexes | callers literal | cleared |
| `scripts/lib/run-log.sh:116` `printf -v "$2"` (dynamic variable name) | S6 literal `encoded` | callers literal | cleared |
| `scripts/run-tests.sh:307` `trap 'rm -f -- "$fold_tmp"' EXIT` | `mktemp` output | single-quoted, expanded at trap time | cleared |
| `scripts/test-run-report.sh:50` `flock -n "$RUN_LOCK" true` | S5 | none needed | cleared |

Primitive: path construction / file read

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:304-308`, `:314` `$RUN_LOG_DIR/$prev_log` | S1 prev-log | `-f` only | F1 (Informational, out of scope) |
| `scripts/test-run-report.sh:64` `$RUN_LOG_DIR/$prev_log` | S1 prev-log | `-f` inside `run_log_folded` | F1 |
| `scripts/run-tests.sh:305-314`, `scripts/test-run-report.sh:64` `$RUN_LOG_DIR/$last_log` | S2 | basename by `-printf '%f'` | cleared |
| `scripts/test-run-report.sh:99`, `:129` `run_log_count "$f"`, `run_log_names "$f"` | S1 file list | `[[ -f "$f" ]]` | cleared: read-only regex parse, no exec |
| `scripts/run-tests.sh:338` `[[ ! -e "$file" ]]` | S1 file list | followed by `test_file_path` | cleared |

Primitive: file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:306-310` mktemp, `>`, `chmod --reference`, `mv -f` | S2, S5 | under the flock | cleared (endorsement 3) |
| `scripts/run-tests.sh:528-532` `> "$LAST_RUN"` | S5 | under the flock | cleared, unchanged pattern from the base |
| `scripts/run-tests.sh:275` `exec 9> "$RUN_LOCK"` | S5 | none | cleared, unchanged from the base |
| Q-429 command `>> .bats/q429-run.out` (`docs/working/questions.md` hunk) | operator shell | gitignored path (`.gitignore:43 .bats/`) | cleared: no secret reaches it; the missing-`.bats/` failure is the fact-check's availability residue, not a security one |

Primitive: signals (operator instructions, B4)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/test-run-report.sh:138` `kill -TERM -- -<pgid>` advice | human operator | considered override (interactive shell, own process group) | cleared per the brief's considered overrides |
| `test/scripts/run-tests.bats` `kill -TERM "$pid"`, teardown `kill "$(cat "$T/sleep.pid")"` | test-owned PIDs | by PID, never by pattern | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| F1 | `prev-log` joined to the log dir without a basename check (read-only sink; out of scope, constraints S1) | Informational | B1 | `scripts/run-tests.sh:297,304-308,314`; `scripts/test-run-report.sh:43,64` | High |
| F2 | `--resume` exit status covers only the resumed tests; "nothing to resume" exits 0 with failures in the log | Informational | B2 | `scripts/run-tests.sh:330-333,502,538` | High |

## Overall Assessment

The change's security surface is small: it reads gitignored, runner-written state files and decides which existing test files bats runs. The one new trust transition, `--resume` taking its file list from `.bats/last-run`, goes through the same resolved-path check as FILE arguments, and that check held against every bypass candidate executed. Numeric state from `last-run` is regex-guarded before arithmetic, the fold writes only to a basename-derived path under the lock, and the new tests stop their processes by PID under `timeout` with no network binary. The two Informational notes are hardening and caller-semantics remarks, neither reachable by an honest slip as a security breach today. No findings at Low or above within the code paths read; the endorsement claims for the path check and the count guard are execution-backed for the extracted functions, and all three are routed to code-fact-check for end-to-end verdicts.

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved to docs/reviews/security-review-2026-12-09-post-hoc-test-run-resume-p1.md, structured per the security-reviewer skill, every finding with verbatim Evidence and file:line.
- Answered: the report is saved at that path with title, header, Trust Boundary Map (B1–B4, S1–S6), two findings (both Informational) each with severity, file:line location, verbatim evidence, confidence and legibility target, untested bypass candidates, endorsement claims routed to code-fact-check, a primitive sweep, summary table and overall assessment. Prior ambers A1, A20 and A22 re-checked and holding.
- Out of scope: hostile-author mechanisms (constraints S1): a deliberately rewritten `last-run`, a race swapping a test/ directory component, escape bytes planted in test names. The brief's considered overrides were not re-filed. docs/reviews/* files from the merge were context only.
- Escalate: none. No red, no HALT pattern.
