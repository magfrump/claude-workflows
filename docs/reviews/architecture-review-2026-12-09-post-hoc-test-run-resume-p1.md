# Architecture Review — post-hoc review of merge f975ba97cb2c (test-run resume), pass 1

**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md`. Focus: the new `scripts/lib/run-log.sh`, its interface to `scripts/run-tests.sh` and `scripts/test-run-report.sh`, and the `.bats/last-run` data format. These files are unchanged on HEAD since the merge.
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md` (33 claims: 30 Verified, 1 Mostly accurate (13a), 2 Unverifiable)
**Trust-boundary source:** `docs/reviews/security-review-2026-12-08-test-run-resume-final.md` (Commit: `d6fb1187`). That security review predates this diff's final state, so its boundaries may be stale. The newest security review by mtime, `security-review-2026-12-03-gate-pin-filter-final.md`, covers an unrelated change, so this review uses the 2026-12-08 one.

Scope check: in scope. The merge adds a module (`scripts/lib/run-log.sh`, which is module structure), a new shared function interface that two scripts call (a public API), and a persisted contract (`.bats/last-run`, plus the meaning of each run-log line, which is a data model). The test files, the guide and the questions.md hunk are context only.

Decided overrides that this review does not re-file: C11, C12 and C21 (C21 covers the report's repeated count check and keeping the last-run writer in run-tests.sh), and the decision that run logs are never pruned. Where a finding below touches one of these, it says so.

## Dependency Map

- `scripts/run-tests.sh` (CLI, the composition root) depends on `scripts/lib/run-log.sh` (`source` at :262), plus `test/lib/hermetic-env.bash` (:210) and `test/skills/runner-contract.bash` (:408), which were there before this merge. It writes `.bats/last-run` (:523-533). On `--failed`/`--resume` it rewrites the newest bats run log in place with the folded log (:304-311).
- `scripts/test-run-report.sh` (new CLI, read-only) depends only on `scripts/lib/run-log.sh` (`source` at :35). It reads `.bats/last-run`, the run logs and the lock.
- `scripts/lib/run-log.sh` (new library) depends on nothing in the repo. It is coupled by content to bats 1.8.2's internals: the log name pick, the status-filtered lines, `bats_encode_test_name` and the preprocessor's test regexes.
- Nothing else in the repo sources `run-log.sh`. `rg 'run-log\.sh|run_log_'` outside `docs/reviews/` finds only the two scripts and the two test fixtures that copy it (`test/scripts/run-tests.bats:20`, `test/skills/eval-helpers-gating.bats:15`).
- Direction: both CLIs point at the library, and the library points at nothing. There is no cycle. Where the library sits, though, gives it a second, policy-level dependent: the gate's `GATE_CODE` regex (F1).

## Findings

#### F1. `run-log.sh` sits under `scripts/lib/`, so the dev-cycle gate treats the test runner's log reader as gate code

**Severity:** Coupling
**Location:** `scripts/lib/dev-cycle-read.sh:1063`; `scripts/lib/run-log.sh:1-4`
**Move:** 2 (responsibility boundaries) / 4 (layer violations)
**Confidence:** High
**Legibility-target:** the owner, and whoever writes the next `run-log.sh` change

Evidence:

```
# scripts/lib/dev-cycle-read.sh:1055-1063
# The gate's own files: a change to them lands only through a merge-gate-
# review entry, never a self-merge. The scripts because the image copy, built
# from the host checkout's HEAD, runs every merge after the next release (plan D6, D5
...
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'
```
```
# scripts/lib/dev-cycle-read.sh:1095 (in floor(), which starts at :1090 and ends before floor_why at :1111)
  elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate
```
```
# skills/dev-cycle/SKILL.md:300-301
   `git -C MAIN_WT diff --quiet C M -- PATHS`, PATHS being GATE_CODE's (a test pins the line):
   `scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/`
```
```
# docs/working/cycles/cycle-2026-12-09.md:9
0. digest: done. ... Image check: C 59eca0ed on main; gate code still differs from main f1def267 (`scripts/lib/run-log.sh` among the changes): Q-432 rewritten for M f1def267.
```

`run-log.sh` belongs to the test runner. Nothing in the gate sources it, and its own header says it is "sourced by it [run-tests.sh] and by scripts/test-run-report.sh". `GATE_CODE` matches any file under the `^scripts/lib/` prefix, so the gate classes it as its own code anyway. Two consequences follow:

1. Any later change to the log reader is refused by the self-merge floor (`FLOOR_WHY=gate`). It needs a merge-gate-review entry, so the owner has to review it.
2. The image-lag check counts the file as gate drift. It already did once: cycle 2026-12-09 rewrote Q-432 (the owner's terminal ask to install a new release) with `run-log.sh` among the changes.

Both costs land on the owner's attention budget, for a file the gate never runs. The placement follows existing practice: `log-format.sh`, `md-utils.sh` and `skill-paths.sh` (sourced by `health-check.sh`) already sit under the same prefix. So this merge extends a pre-existing mismatch between the directory name and the gate's prefix rule rather than creating one. It is still the first runner library added since the prefix rule existed, and Q-432 shows the cost.

**Recommendation:** Move the runner's library out of the `scripts/lib/` prefix, for example to `scripts/run-tests/run-log.sh` or another non-gate directory. The move touches 2 `source` lines and the 2 fixture `cp` lines. The other option is to narrow `GATE_CODE` to an explicit list of gate libraries. That is a change to an enforcement file: it needs a pre-mortem and a `Live-verified:` trailer, and the test that pins the SKILL.md copy must change too. The move is the cheaper path. Whichever is chosen, record which `scripts/lib/` files are gate code, because the directory name does not say.

#### F2. `.bats/last-run` mixes keyed and positional fields, and the positional reader assumes exactly two header lines

**Severity:** Minor
**Location:** `scripts/lib/run-log.sh:62-66`; writer `scripts/run-tests.sh:523-533`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** the author of the next last-run format change

Evidence:

```
# scripts/lib/run-log.sh:62-66
# .bats/last-run, written before each recorded run: "expected=<bats --count>",
# "prev-log=<newest log then>", then one selected file per line. <key> is a
# literal (it is put in a sed script).
run_log_field() { sed -n "s/^$2=//p" "$1"; }
run_log_files() { sed '1,2d' "$1"; }
```
```
# scripts/run-tests.sh:528-532
  {
    echo "expected=$expected"
    echo "prev-log=$(newest_log)"
    printf '%s\n' "${files[@]}"
  } > "$LAST_RUN"
```

The header fields are found by key, but the file list is "everything after line 2". If a third header key is added, `run_log_files` silently returns `key=value` as a selected file. The writer and the readers sit in different files, and no format version guards the pair.

- `--resume` fails closed on such a line: `test_file_path` rejects it with "names a file this checkout does not run" (run-tests.sh:342-345).
- The report fails open: it lists the line under "Not started" and counts it in "N selected".

This is part of B1 (the last-run file list feeding `--resume`) in the 2026-12-08 security review (Commit `d6fb1187`, which predates this diff, so the boundary may be stale). The recommendation below does not move that boundary.

**Recommendation:** Defer this with C21. When the last-run format next changes, move the writer into the library next to the readers, and select files by shape (for example, lines without `=`, or a `file=` key) instead of by line number.

#### F3. The library returns bats' raw states, so the meaning of an unresolved `status-filtered failed` line is decided by the caller

**Severity:** Minor
**Location:** `scripts/lib/run-log.sh:46-60`; `scripts/test-run-report.sh:69`; `scripts/run-tests.sh:89-90`
**Move:** 3 (module boundary) / 7 (coupling)
**Confidence:** Medium
**Legibility-target:** the next editor of the partial/unresolved rules

Evidence:

```
# scripts/lib/run-log.sh:49-51
# run's results through it. <state> is passed, failed, or "status-filtered
# <filter>" for a line the fold could not resolve.
```
```
# scripts/test-run-report.sh:69
passed="$(count_state '^(passed|status-filtered failed)$')"
```
```
# scripts/run-tests.sh:89-90
# a failure, so --failed and --resume refuse that log (run_log_verdict); an
# unresolved "failed" line was a pass.
```

A2 and R4 moved the counting and the verdict into the library. One piece of the classification stayed outside it: "an unresolved `status-filtered failed` line counts as a pass" is written into the report's regex and stated only in the runner's header comment. The library hands back bats' own vocabulary, so every consumer has to know bats' filter semantics to read the results. Fact-check claim 13a (Mostly accurate) is the observable edge of this seam. Such a line counts as a result for the verdict, yet bats' missed filter re-runs that test. Today only the report needs the mapping, so the cost is small. The next consumer, or a change to the 13a behaviour, would have to edit the rule in two files again.

**Recommendation:** Have `run_log_results` (or a small `run_log_state` helper) return normalized states (`passed` / `failed` / `unresolved`) and keep bats' vocabulary inside the library. Then the 13a rule lives in one place.

#### F4. The `.bats/` path layout is defined separately in the runner and the report

**Severity:** Minor
**Location:** `scripts/run-tests.sh:140-143`; `scripts/test-run-report.sh:24-26`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** whoever moves the run-log anchor or the lock

Evidence:

```
# scripts/run-tests.sh:140-143
RUN_LOG_ANCHOR="$REPO_ROOT/.bats/run-log-anchor"
RUN_LOG_DIR="$REPO_ROOT/.bats/.bats/run-logs"
RUN_LOCK="$REPO_ROOT/.bats/lock"
LAST_RUN="$REPO_ROOT/.bats/last-run"
```
```
# scripts/test-run-report.sh:24-26
RUN_LOG_DIR="$REPO_ROOT/.bats/.bats/run-logs"
RUN_LOCK="$REPO_ROOT/.bats/lock"
LAST_RUN="$REPO_ROOT/.bats/last-run"
```

`.bats/.bats/run-logs` comes from where the runner puts the anchor file (bats writes its log next to the first file it is given; run-tests.sh header :60-66). The report hard-codes the result of that choice. The library takes every path as an argument, so it cannot keep the two copies in step. If the anchor moves in the runner, the report keeps reading the old directory. It then prints its "left no log of its own" line instead of an error.

**Recommendation:** Define the layout once in `run-log.sh`, for example `run_log_paths <repo-root>` setting the four variables, and source it from both scripts. This fits the C21 move of the writer into the library.

#### F5. The library is coupled by content to bats 1.8.2 internals

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh:10-17, 83-117`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** whoever upgrades bats

Evidence:

```
# scripts/lib/run-log.sh:83-87
# The two test lines bats 1.8.2's preprocessor recognises, copied from
# bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test`
# (BATS_TEST_PATTERN_COMMENT, unanchored as there).
RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'
```

bats has no API for its run logs, so copying its log pick (`ls -1r`), its status-filtered line format, its name encoding and its preprocessor regexes is the only option. Keeping them all in one file is the right containment. The prior final review filed this as F3 (Informational), so this pass only confirms that the merge kept the copies in one module. A bats upgrade means re-checking this file against `bats-preprocess` and `bats-exec-suite`.

**Recommendation:** No change. Optionally, name the files to re-check on a bats bump in the header.

#### F6. Test fixtures copy each file the runner sources, one by one

**Severity:** Informational
**Location:** `test/scripts/run-tests.bats:18-22`; `test/skills/eval-helpers-gating.bats:12-17`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** the next author adding a `source` to run-tests.sh

Evidence:

```
# test/skills/eval-helpers-gating.bats:13-15
  mkdir -p "$T/scripts/lib"
  cp "$REPO_ROOT/scripts/run-tests.sh" "$T/scripts/"
  cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"
```

Adding `run-log.sh` meant editing a second, unrelated suite (`eval-helpers-gating.bats`) only so that its copied runner could start. Each new file the runner sources adds one more `cp` to every suite that copies the runner. The suite fails loudly when one is missing, so this costs a little each time and is never silent. It also matters for F1: moving the library changes both fixtures.

**Recommendation:** No change now. If a third copier appears, add a shared `copy_runner <dest>` helper in `test/lib/`.

## What Looks Good

- **One verdict and one results function.** `run_log_verdict` and `run_log_results` are the only places the partial/unresolved/complete rule and the fold-then-dedupe live. The runner (:314-315) and the report (:64, :74) both call them. This settles R4 and A2 structurally rather than by keeping two copies equal.
- **The dependency direction is clean.** The library depends on no repo code and takes all paths as arguments. Both CLIs point at it, and there is no cycle.
- **The report is read-only.** It writes nothing and tries the lock only with a non-blocking probe. All mutation (the folded log, last-run) stays in the runner, which holds the lock.
- **The last-run layout is parsed in two helpers** (`run_log_field` and `run_log_files`) instead of at six sites (A15).
- **Pure functions.** `run_log_encode` returns its result through a named variable instead of a subshell. Encoding a known name and matching it, rather than decoding, keeps the ambiguous direction out of the interface.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | `run-log.sh` under `scripts/lib/` is matched by GATE_CODE: no self-merge, counts as image drift (Q-432) | Coupling | `scripts/lib/dev-cycle-read.sh:1063` | High |
| F2 | last-run: keyed header plus positional `sed '1,2d'` file list, writer in another file | Minor | `scripts/lib/run-log.sh:62-66` | High |
| F3 | Raw bats states returned; the `status-filtered failed` = pass rule lives in the caller (fact-check 13a seam) | Minor | `scripts/test-run-report.sh:69` | Medium |
| F4 | The `.bats/` path layout is defined in both runner and report | Minor | `scripts/test-run-report.sh:24-26` | High |
| F5 | Content coupling to bats 1.8.2 internals, contained in one file | Informational | `scripts/lib/run-log.sh:83-117` | High |
| F6 | Fixtures copy each of the runner's sourced files by hand | Informational | `test/skills/eval-helpers-gating.bats:13-15` | High |

## Overall Assessment

The merge improves the runner's structure. A shared, dependency-free library now owns the run-log semantics, and both CLIs use one verdict. The issues can all be fixed in place. The most important concern is F1, which comes from where the module sits, not from its code. Because it is under `scripts/lib/`, the gate's prefix rule makes every future change to a test-runner helper an owner-reviewed gate change and an image-lag ask, and Q-432 has already been rewritten once because of it. F2 and F4 are small and fit the already-deferred C21 move (last-run writer and layout into the library). F3 is the one rule that the R4/A2 consolidation left outside the library.

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved to docs/reviews/architecture-review-2026-12-09-post-hoc-test-run-resume-p1.md, structured per the architecture-review skill (Structural / Coupling / Minor / Informational), every finding with verbatim Evidence and file:line.
- Answered: The report is saved at that path. It has 6 findings (0 Structural, 1 Coupling, 3 Minor, 2 Informational), each with Severity, Location (file:line), verbatim Evidence, Confidence and Legibility-target. It also checks whether anything else sources `run-log.sh` (nothing does) and whether the file belongs in the gate-code list (GATE_CODE matches it by prefix, though it is not gate code: F1).
- Out of scope: correctness of the fold and verdict (fact-check 13a is cited only as a structural seam), security, performance, and the docs/reviews/* records of the merge. C11, C12 and C21 are not re-filed; F2 and F4 are marked as riding with C21. This pass ran no probes and started no processes.
- Escalate: F1. The choice between moving `run-log.sh` out of `scripts/lib/` (cheap, no enforcement-file change) and narrowing GATE_CODE (an enforcement-file change that needs a pre-mortem and a Live-verified trailer) decides whether future runner fixes can self-merge. Also note that `log-format.sh`, `md-utils.sh` and `skill-paths.sh` already have the same mismatch.
