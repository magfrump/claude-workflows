Commit: 5f42828d

# Architecture Review: feat/test-run-resume

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-test-run-resume` (branch `feat/test-run-resume`, HEAD 5f42828d): new `scripts/lib/run-log.sh`, new `scripts/test-run-report.sh`, `scripts/run-tests.sh --resume` and the log fold, two test fixtures, and the Q-429 entry in `docs/working/questions.md`.
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report.md` (Stage-1 merged fact-check), and the bats 1.8.2 source at `/usr/libexec/bats-core/bats-exec-suite`, lines 204-279

Each finding has a **Legibility-target** line naming who has to act on it: *author* (a change to the branch) or *owner* (a decision or a policy record).

**Scope check:** the review applies. The diff adds a module (`scripts/lib/run-log.sh`), adds a CLI script and a runner flag (public surface), and changes a persisted contract: the runner now rewrites bats' run log in place, and `.bats/last-run` has a second reader. Out of scope here: `docs/working/questions.md` (prose) and the test bodies (implementation only).

**Trust-boundary cross-reference:** the newest security reviews (`docs/reviews/security-review-q092a-final-2026-10-15.md`, Commit `cebb32cd`; `docs/reviews/security-review-q092b-pass2-2026-10-15.md`, Commit `c9ff3e84`) map the auto-approve hook's boundaries (B1-B4). None of them falls on this diff's modules. Both reviews predate this diff, and no security review of this branch exists, so the cross-reference does nothing here.

## Dependency Map

```
scripts/health-check.sh ──runs──▶ scripts/run-tests.sh ──exec──▶ bats 1.8.2 (third party)
scripts/confine-tests.sh ─wraps─▶        │  sources: test/lib/hermetic-env.bash      (pre-existing)
                                         │           test/skills/runner-contract.bash (pre-existing)
                                         │           scripts/lib/run-log.sh           (NEW)
                                         │  writes:  .bats/last-run, .bats/lock (flock)
                                         │  REWRITES: .bats/.bats/run-logs/<newest>.log (NEW: fold, mv in place)
                                         ▼
scripts/test-run-report.sh (NEW) ── sources scripts/lib/run-log.sh
                                 ── reads .bats/last-run, newest run log, probes .bats/lock
                                 ── runs `bats --count` per file
```

- Dependencies point the right way. `run-log.sh` is a leaf library that defines functions only and calls no project code. Both scripts depend on it, and it depends on neither. It contains no cycle.
- One store has three parties. bats writes the run logs and is their main reader, through `--filter-status`, which picks the newest file by `ls -1r`. `run-tests.sh` now also writes them (the fold), and `test-run-report.sh` reads them. `.bats/last-run` has one writer (`run-tests.sh:513-523`) and now two readers.
- The runner was not self-contained before this branch: it already sourced two files from `test/`. `scripts/lib/` is an established convention with 13 sourced helpers, and other fixtures copy helpers out of it too (`test/scripts/board.bats:156`, `test/scripts/health-check-lock.bats:10`).

## Findings

#### F1. The run-record rules are written twice, and the shared library holds only the log-format half

**Severity:** Coupling
**Location:** `scripts/run-tests.sh:146-148, 295-297, 310-328`; `scripts/test-run-report.sh:30-32, 48-51, 60, 69-86`
**Move:** 2 (responsibility boundaries), 7 (coupling surface)
**Confidence:** High
**Legibility-target:** author

**Evidence:**
```bash
# scripts/run-tests.sh:315-317 (inside the --failed/--resume block, which ends at 344)
  recorded="$(sed -nE 's/^(passed|failed|status-filtered [a-z]+) //p' "$RUN_LOG_DIR/$last_log" |
    awk -F'\t' 'NR == FNR { want[$0] = 1; next } ($1 in want)' <(sed '1,2d' "$LAST_RUN") - |
    sort -u | wc -l)"
```
```bash
# scripts/test-run-report.sh:71-76, 79-80, 85-86
results="$(run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" |
  sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
  awk -F'\t' 'NR == FNR { want[$0] = 1; next }
              ($2 in want) { r[$2 "\t" $3] = $1 }
              END { for (k in r) print r[k] "\t" k }' <(printf '%s\n' "${files[@]}") - |
  sort -t$'\t' -k2,2 -k3,3)"
...
recorded=0
[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"
...
complete=false
[[ "$expected" =~ ^[0-9]+$ && "$recorded" -eq "$expected" ]] && complete=true
```

The two scripts must agree on one question: is the last run complete? The report's "Next:" line sends the user to `--resume` or to `--failed`, and the runner then accepts or refuses that command by its own count. Each script answers the question with its own code: the path constants, the parsing of `.bats/last-run` (`expected=`, `prev-log=`, `sed '1,2d'`), the "no log of its own" check (`last_log == prev_log`), the recorded count (`sort -u | wc -l` in one, a last-wins map in the other) and the completeness check. My reading is that the two counts agree today (medium confidence; I did not run a probe for it). The risk is in future edits. A change to one side, such as a new log state, a new line in `last-run`, or excluding unresolved `status-filtered` lines from the count, makes the report advise a command the runner then refuses (`--failed: ... recorded N of M`) or declares finished (`--resume: ... nothing to resume`). `run-log.sh` says it holds the "Shared readers for the bats run logs". It shares the format readers (newest, fold, decode) but not the rules about the run record, and those rules are what a third consumer would need, for example a health-check gate or the dev cycle reading a host run's result.

**Recommendation:** Move the rest of the record rules into `scripts/lib/run-log.sh` as named functions: a `.bats/last-run` reader (expected, prev-log, files), `run_log_recorded <log> <files...>`, and one completeness check. Call them from both scripts. The paths can stay per script, or the library can take the `.bats` root as an argument. Add one test that puts the report's verdict and the runner's accept/refuse side by side on the same partial log.

#### F2. The fold's "one level suffices" invariant now depends on two unwritten rules: logs are never pruned, and only the runner writes filtered logs

**Severity:** Coupling
**Location:** `scripts/run-tests.sh:88-95` (header "Resumed logs"), `scripts/run-tests.sh:301-309`, `scripts/run-tests.sh:455-470`; `scripts/lib/run-log.sh:19-45`
**Move:** 3 (module boundary), 7 (coupling surface)
**Confidence:** Medium
**Legibility-target:** owner (policy) and author (a guard or a note)

**Evidence:**
```bash
# scripts/run-tests.sh:91-94 (header comment)
# it: each such line becomes the test's result line in the log that run read
# its filter from (prev-log in .bats/last-run). That log was folded in turn
# before its own successor started, so one level always suffices, and a chain
# of resumes ends in a log that holds every test's result.
```
```bash
# scripts/run-tests.sh:304-309
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
  fi
```

The invariant holds by construction, and only while two conditions hold:
- (a) Every log that carries `status-filtered` lines was produced by a runner run that first folded its predecessor.
- (b) Each predecessor is still on disk when its successor is folded.

Neither condition appears anywhere else in the code. The override row C7 ("run logs ... are never pruned", Won't-Fix, "revisit if log count breaks or slows `--failed`") was a disk-space decision. This branch makes it load-bearing. A future pruner that deletes old logs, or a hand-run `bats --filter-status` in the same directory, leaves `status-filtered missed` lines unresolved, and the cost then shows up somewhere else. The runner's `--failed` file selection (`:455-470`) keeps only files that have a `failed` line, so a file whose earlier failure now exists only as an unresolved `status-filtered missed` line drops out of `--failed`, with no error. bats itself ignores status-filtered lines from a different filter (`bats-exec-suite:250`) and would re-run that test, but only if the runner had passed bats the file. The report does show unresolved lines ("skipped by --failed/--resume with no earlier result"), so the failure is visible to whoever reads the report, but it is not enforced.

**Recommendation:** Record the dependency where the next editor will see it. Add a line to the C7 override row, or a decisions-log row: "pruning must keep any log that is the `prev-log` of an unfolded log". Alternatively, fold eagerly: fold a log when the run that wrote it finishes, so that no log on disk ever depends on another. Optionally, have `--failed` refuse (exit 1, pointing at a full run) when the folded log still contains unresolved `status-filtered` lines for the selected files. That turns a silent narrowing into a fail-closed refusal.

#### F3. `.bats/last-run` keeps no per-file counts, so the report recounts from the current tree

**Severity:** Minor
**Location:** `scripts/run-tests.sh:517-522` (writer); `scripts/test-run-report.sh:101-114` (reader)
**Move:** 3 (module boundary / data contract)
**Confidence:** Medium
**Legibility-target:** author

**Evidence:**
```bash
# scripts/run-tests.sh:517-522
  expected="$(bats --count "${files[@]}" 2>/dev/null)" || expected="?"
  {
    echo "expected=$expected"
    echo "prev-log=$(newest_log)"
    printf '%s\n' "${files[@]}"
  } > "$LAST_RUN"
```
```bash
# scripts/test-run-report.sh:105, 109 (inside the per-file loop 101-114)
  total="$(bats --count "$f" 2>/dev/null)" || total="?"
...
  elif [[ "$total" =~ ^[0-9]+$ && "$have" -ge "$total" ]]; then
```

The run record keeps only the total test count. So the report's per-file "complete / partway (N of M)" figures come from the files as they are now, not as they were when the run ran. That costs about 5 s of `bats --count` on every report call. It can also contradict the run-level total that sits two lines above it, if a suite was edited between the run and the report. Editing a suite between a crash and the report is exactly the Q-429 recovery situation. This is a small gap in the data contract, not a boundary breach.

**Recommendation:** If F1 is taken up, extend `last-run` to `<count>\t<file>` lines (or add a `counts=` section), and parse it through the shared library reader so both consumers change in one place. Otherwise, add a note in the report header that per-file totals reflect the current files.

#### F4. Run modes are two booleans checked at eight sites

**Severity:** Minor
**Location:** `scripts/run-tests.sh:194-211, 251, 279, 289, 318, 455, 477-480, 491-492`
**Move:** 8 (extension points)
**Confidence:** High
**Legibility-target:** author

**Evidence:**
```bash
# scripts/run-tests.sh:210-211
mode_flag=--failed
[[ "$resume" == true ]] && mode_flag=--resume
```
```bash
# scripts/run-tests.sh:491-492
[[ "$failed_only" == true ]] && bats_args+=(--filter-status failed)
[[ "$resume" == true ]] && bats_args+=(--filter-status missed)
```

The runner has three exclusive modes: plain, failed and resume. They are encoded as two booleans plus a derived `mode_flag`, with a mutual-exclusion check (`:194`), and both booleans are re-tested at each later branch. A fourth filtered mode would need another boolean, a widened exclusion check and edits at every site. Two cases do not yet justify a structural change.

**Recommendation:** Optionally collapse the booleans into one variable, `mode=plain|failed|resume`, set in the argument loop, with the bats filter value derived from it. That makes the exclusion check implicit and puts the per-mode differences in one `case`.

#### F5. Folding in place is the right boundary, because bats itself reads the log

**Severity:** Informational
**Location:** `scripts/run-tests.sh:301-309`; `/usr/libexec/bats-core/bats-exec-suite:227-251`
**Move:** 1 (dependency direction), 3 (module boundary)
**Confidence:** High
**Legibility-target:** owner

**Evidence:**
```bash
# bats-exec-suite:246-251 (inside the previous-log read loop, 238-258)
      "status-filtered $filter_status"*) # pick up tests that were filtered in the last round for the same status
        last_filtered_tests+=("${line#status-filtered "$filter_status" }")
        ;;
      "status-filtered "*) # ignore other status-filtered lines
        ;;
      ...
      *)
        printf "Error: %s:%d: Invalid format: %s\n" "$BATS_PREVIOUS_RUNLOG_FILE" "$i" "$line" >&2
        exit 1
```

The PR asks whether to leave bats' logs untouched and resolve them at read time instead. That cannot work for `--failed`, because the reader that matters is bats, not this repo's code. bats takes the newest log by `ls -1r` and ignores `status-filtered` lines from a different filter. So after a `--resume`, a plain `bats --filter-status failed` would re-run every test the resume skipped. The runner could avoid that only by not using `--filter-status` (and building its own `--filter` regex from names, which is fragile) or by writing a synthetic log that ranks newer than bats' own. The second option is also a write into bats' directory, and it adds an "authoritative file" ambiguity besides. Folding in place is the least coupled option on offer. The new cost is that the runner now writes a third-party format: bats aborts with `Invalid format` on any line it does not recognise. That fails closed and is covered by the fixtures, but upgrading bats past 1.8.2 now also means re-checking the fold. `test-run-report.sh` folds at read time and never writes, which is the right split for a read-only tool.

**Recommendation:** Keep the design. Add one line to the "Resumed logs" header, or to the bats-version note, saying that the fold writes bats' own log grammar and must be re-checked on a bats upgrade.

#### F6. The runner's new library dependency follows the existing convention

**Severity:** Informational
**Location:** `scripts/run-tests.sh:215, 260, 398`; `test/scripts/run-tests.bats:18-20`; `test/skills/eval-helpers-gating.bats:13-16`
**Move:** 1 (dependency direction)
**Confidence:** High
**Legibility-target:** owner

**Evidence:**
```bash
# scripts/run-tests.sh (source lines)
215:source "$TEST_DIR/lib/hermetic-env.bash"
260:source "$REPO_ROOT/scripts/lib/run-log.sh"
398:source "$TEST_DIR/skills/runner-contract.bash"
```

The runner already sourced two helpers before this branch, and every fixture that copies it already had to copy them. Adding a third under `scripts/lib/` matches 13 existing helpers and the copy pattern in `board.bats` and `health-check-lock.bats`. Its direction is cleaner than the two pre-existing ones, which reach from `scripts/` into `test/`. The source is unconditional and runs before any mode branch, so a fixture that forgets the copy fails loudly on every run, not only under `--resume`. Only the two fixtures that copy `run-tests.sh` exist (`rg 'cp .*run-tests\.sh'`), and both were updated. Nothing installs the runner outside the checkout: `health-check.sh:416` runs it in place.

**Recommendation:** None required. If a third fixture ever copies the runner, give the copied set a name: a helper in `test/lib/` that copies the runner together with its sources.

## What Looks Good

- **Leaf library, correct direction.** `run-log.sh` defines functions only, has no top-level effects and no project imports, and owns the bats-format knowledge: newest-log choice, fold, name decoding. That knowledge was previously inlined in the runner (`newest_log`'s body moved there).
- **Read/write split.** The report never takes the lock to block, never folds in place and writes nothing. The runner folds only while it holds `.bats/lock` (`:272-278` come before `:301`), and the temp file sits outside the log directory, so bats' `ls -1r` never sees it. `mv` within `.bats/` is atomic for a concurrent report reader.
- **Fold by construction.** Each filtered run folds its predecessor before bats reads it, so the chain needs only one level. This is a clean inductive invariant (F2 asks only that its preconditions be written down).
- **`--resume` reuses the existing pipeline.** The candidate list comes from `last-run`, then flows through the same category, tag and report-gating and `--jobs` handling as every other mode. No second execution path was added.
- **Prior overrides are not made worse.** The teardown_file limit, the lock-holding semantics (K6) and the anchor placement (K8) are unchanged. C7 becomes load-bearing (F2) but is not violated.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | The run-record rules (last-run parse, recorded count, completeness) are written separately in the runner and the report | Coupling | `scripts/run-tests.sh:295-328`, `scripts/test-run-report.sh:48-86` | High |
| F2 | The fold's one-level invariant depends on unwritten rules: no pruning (C7) and runner-only filtered logs; a broken chain narrows `--failed` silently | Coupling | `scripts/run-tests.sh:88-95, 301-309, 455-470` | Medium |
| F3 | `last-run` keeps no per-file counts, so the report recounts from the current tree | Minor | `scripts/run-tests.sh:517-522`, `scripts/test-run-report.sh:101-114` | Medium |
| F4 | Three exclusive modes are encoded as two booleans re-tested at eight sites | Minor | `scripts/run-tests.sh:194-211, 491-492` | High |
| F5 | Folding in place is the right boundary; it adds a bats-grammar write dependency | Informational | `scripts/run-tests.sh:301-309` | High |
| F6 | The new lib dependency follows the existing `scripts/lib/` convention; the fixture copies are the existing cost | Informational | `scripts/run-tests.sh:215, 260, 398` | High |

## Overall Assessment

The change keeps the structure sound and slightly improves it. It creates a leaf library in the established `scripts/lib/` location, keeps the report read-only, and builds `--resume` on the existing selection pipeline. On the three questions asked:
1. **Folding in place versus resolving at read time.** Folding in place is the right boundary, because bats itself reads the log through `--filter-status` (F5). Its invariant, though, rests on log retention that nobody has written down (F2).
2. **The split between the runner, the report and the library.** The library holds the format readers but not the run-record rules, and the report re-derives the recorded count and completeness in its own way (F1).
3. **The runner's new library dependency.** It is not a regression: the runner already depended on two sourced helpers, and the fixture-copy cost is the repo's existing convention (F6).

Both Coupling findings can be fixed in place: move the record rules into the library, and write the retention rule down or make `--failed` refuse an unresolved log. No restructuring is needed. The most important structural concern is F1, because the report's "Next:" advice and the runner's accept/refuse decision are the user-facing contract of this feature, and today each side computes it separately. Correctness issues the fact-check found (the `kill -TERM` advice leaves the lock held; wide code points come out garbled in the decoded names) are outside this lens and are not re-filed here.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/architecture-review-2026-12-08.md (first line `Commit: 5f42828d`), structured per the architecture-review skill.
- **Answered:** Yes. All three questions are answered: fold boundary (F5 and F2), the runner/report/library split (F1, F3), and the runner's library dependency (F6). One extra finding, F4 (how the modes are encoded), is included.
- **Out of scope:** correctness of the TERM advice and of name decoding (fact-check Claims 1 and 2), security, performance (the cost of `bats --count` appears only as a data-contract consequence in F3), and API naming of `--resume`.
- **Escalate:** F2's retention dependency is an owner policy point. Should the C7 override row ("logs never pruned") record that the fold now depends on it? Addressee: orchestrator, to route to the owner or to fold into the author's fix round.
- **Questions/Decisions:** none beyond the F2 escalation.
