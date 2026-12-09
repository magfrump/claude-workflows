Commit: f70d17e1

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-09-post-hoc-review-test-run-resume, branch review/post-hoc-test-run-resume, HEAD f70d17e1)
**Scope:** `git diff main...HEAD` (docs only): the research doc `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md`, the A11 change and correction line in `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`, the new rubric `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md`, and the bodies of commits 8289e352 and f70d17e1. The `*-p1.md` pass-1 reports are sources, not verdicted. Final confirming pass, replicate r1 of k=3.
**Checked:** 2026-12-09
**Total claims checked:** 57
**Summary:** 55 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first; no claim below matches a logged pattern.

## Execution provenance

All runs: cwd as given, scratch dir `/tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/final-r1` (written `$S`). No process started here was left running (checked with `ps` before writing this report). Note: the E3 test run recorded its run log under the worktree's gitignored `.bats/` (the runner always records); `git status --short` stayed clean.

| ID | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `git log --oneline f975ba97cb2c..main -- scripts/lib/run-log.sh scripts/run-tests.sh scripts/test-run-report.sh test/scripts/run-tests.bats guides/test-hermeticity.md` (also `..HEAD`) | worktree | 0, 0 lines both | 2026-12-09T09:37:58Z | `$S/gitlog.txt` (empty) |
| E2 | `timeout 60 bash -c 'source scripts/lib/rubric-check.sh && rubric_parse "$1"' _ <rubric>` on both branch rubrics, and on `git show main:` of the 2026-12-08 rubric | worktree | 0, 0, 0 | 2026-12-09T09:36Z | `$S/rubric_parse.txt`, `$S/old-parse.txt` |
| E3 | `TMPDIR=$S/tmp timeout 900 scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` | worktree | 0 | 2026-12-09T09:37:09Z–09:37:20Z | `$S/tests.out`, `$S/tests.rc` |

---

## Claim 1: "The three files reviewed are unchanged on main since the merge (`git log f975ba97cb2c..92e1dc6c -- …` prints nothing)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five named paths from f975ba97cb2c to current main (b8e474a9, later than the doc's 92e1dc6c) and to HEAD; does not establish anything about files the merge touched outside those five paths.

E1 printed nothing for `f975ba97cb2c..main` and nothing for `f975ba97cb2c..HEAD` (paraphrased — no quote available because the output is empty). Main has moved to b8e474a9 since the doc's 92e1dc6c (merge-base of the branch), so the claim holds for the newer main too.

**Evidence:** `$S/gitlog.txt`

---

## Claim 2: R1 — "`scripts/test-run-report.sh:138` advises a TERM to the process group …; `test/scripts/run-tests.bats:537-540` (kill_hung_run comment)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the cited lines hold the corrected advice that R1 asked for; does not re-execute the TERM behaviour (pass-1 Claims 25/31 executed it).

`scripts/test-run-report.sh:138`: "To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive." `test/scripts/run-tests.bats:537-540`: "# kill_hung_run <args...>: … The TERM goes to timeout, which passes it to the # whole process group (a TERM to bats alone would leave the run and its lock)."

**Evidence:** `scripts/test-run-report.sh:138`, `test/scripts/run-tests.bats:537-540`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:16`

---

## Claim 3: R2 — "no decoder left (`run_log_decode` absent); the report encodes each test's real name and matches it, `scripts/lib/run-log.sh:92-117`, `scripts/test-run-report.sh:122-133`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:20`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers absence of `run_log_decode` in scripts/test/guides and the encode-and-match path at the cited lines; does not establish encoding identity with bats (pass-1 Claim 11, executed).

`rg -n run_log_decode scripts test guides` returned no match (paraphrased — no quote available because the claim covers absence of code). `scripts/lib/run-log.sh:96` defines `run_log_encode()` (function spans `:92-117`); `scripts/test-run-report.sh:127-132`: `done < <(run_log_names "$f")` fills `name_of`, and `:132` prints `${name_of["$f"$'\t'"$id"]:-$id}`.

**Evidence:** `scripts/lib/run-log.sh:92-117`, `scripts/test-run-report.sh:122-133`

---

## Claim 4: R3 — "`scripts/lib/run-log.sh:30-34` splits inputs by `FILENAME == ARGV[1]`, not `NR == FNR`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the split condition in `run_log_folded` (`:24-44`, read whole); does not re-execute the empty-prev case (pass-1 Claim 4 did).

`scripts/lib/run-log.sh:30` "# FILENAME, not NR == FNR, tells the files apart"; `:34` `FILENAME == ARGV[1] {`; `:43` `' "$prev" "$log"` makes ARGV[1] the prev file.

**Evidence:** `scripts/lib/run-log.sh:24-44`

---

## Claim 5: R4 — "one verdict, `run_log_verdict` `scripts/lib/run-log.sh:75-81`, used by `scripts/test-run-report.sh:74` and `scripts/run-tests.sh:315`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the definition and both call sites; does not establish that the report's label (`:75-78`, its own count test) agrees with the verdict in every case.

`scripts/lib/run-log.sh:75` `run_log_verdict() {` … `:81` `}`; `scripts/test-run-report.sh:74` `next="$(run_log_verdict "$results" "$expected")"`; `scripts/run-tests.sh:315` `verdict="$(run_log_verdict "$results" "$expected")"`.

**Evidence:** `scripts/lib/run-log.sh:75-81`, `scripts/test-run-report.sh:74`, `scripts/run-tests.sh:315`

---

## Claim 6: A1 — "`scripts/run-tests.sh:342` runs each last-run file through `test_file_path` (must resolve under `test/`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:23`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the resume loop `:336-351` and `test_file_path`'s under-test/ check; does not establish behaviour for a file that no longer exists (it is skipped with a warning at `:338-340` before the check).

`scripts/run-tests.sh:342` `path="$(test_file_path "$file")" || {`; `:237` `if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]; then` … `"ERROR: not under test/: $arg"`.

**Evidence:** `scripts/run-tests.sh:236-241`, `scripts/run-tests.sh:336-351`

---

## Claim 7: A2 — "both read `run_log_results` (`scripts/lib/run-log.sh:52-60`; `scripts/run-tests.sh:314`; `scripts/test-run-report.sh:64`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:24`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the shared reader at the cited lines; does not establish that the counts derived from it are computed once (new rubric C12 says three places).

`scripts/lib/run-log.sh:52` `run_log_results() {` (ends `:60`); `scripts/run-tests.sh:314` and `scripts/test-run-report.sh:64` both `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"`.

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:314`, `scripts/test-run-report.sh:64`

---

## Claim 8: A3 — "the dependency is stated (`scripts/run-tests.sh:84-90`, "none is pruned"), and a broken chain is refused: `unresolved` verdict, `scripts/lib/run-log.sh:78`, `scripts/run-tests.sh:319-322`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:25`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comment and the refusal path for an unresolved `status-filtered missed` line; does not cover an unresolved `status-filtered failed` line, which is counted as a pass (new rubric A1).

`scripts/run-tests.sh:87-88` "itself folded before, while no log of # the chain is removed (none is pruned)"; `scripts/lib/run-log.sh:78` `if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved`; `scripts/run-tests.sh:319-321` `if [[ "$verdict" == unresolved ]]; then … exit 1`.

**Evidence:** `scripts/run-tests.sh:84-90`, `scripts/run-tests.sh:319-322`, `scripts/lib/run-log.sh:75-81`

---

## Claim 9: A4, A5 — "the "changes no outcome" and "holds every test's result" sentences are gone (`rg` finds neither); `scripts/run-tests.sh:84-90`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:26`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers absence of both phrases in scripts/test/guides and the replacement paragraph; does not cover docs/ records that may quote them.

`rg -n "changes no outcome|holds every test.s result" scripts test guides` exited 1 (paraphrased — no quote available because the claim covers absence of text). The "Resumed logs" paragraph at `scripts/run-tests.sh:84-90` describes the fold without either sentence.

**Evidence:** `scripts/run-tests.sh:84-90`

---

## Claim 10: A6 — "`scripts/lib/run-log.sh:10-13`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the comment now states bats' `ls -1r` pick and the `*.log` restriction; does not re-verify bats' pick (pass-1 Claim 2).

`scripts/lib/run-log.sh:10-12` "bats takes the # first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is # the same pick while the runner keeps <dir> to logs".

**Evidence:** `scripts/lib/run-log.sh:10-17`

---

## Claim 11: A7 — "`scripts/lib/run-log.sh:5-8`, `:19-21`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers presence of the carry-over clause and "once per test" wording; does not re-execute the fold.

`scripts/lib/run-log.sh:7-8` "or carried # over from that log's own status-filtered lines for the same filter"; `:20-21` "replaced by that # result, once per test".

**Evidence:** `scripts/lib/run-log.sh:5-8`, `scripts/lib/run-log.sh:19-21`

---

## Claim 12: A8 — "gone (`rg 'About 5'` finds nothing); report header `scripts/test-run-report.sh:14-16`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:29`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report's per-file-count claim A8 was about; does not cover `scripts/run-tests.sh:69` "`bats --count`, which adds about 5 s to a full run", a different subject (the runner's single count) that the case-sensitive `rg 'About 5'` would not find.

`rg -n 'About 5' scripts` exited 1. `scripts/test-run-report.sh:14-15` "A file's total is counted from the file as it is now, as bats' preprocessor # finds tests, running no bats and no test code". Residue: `scripts/run-tests.sh:69` still reads "(`bats --count`, which adds about 5 s to a full run)", about the runner, not the report.

**Evidence:** `scripts/test-run-report.sh:14-16`, `scripts/run-tests.sh:69`

---

## Claim 13: A9 — "`scripts/test-run-report.sh:18-19`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header text naming exit 2; does not execute it (pass-1 Claim 23 did).

`scripts/test-run-report.sh:18-19` "Exit status: 0 when a report or a one-line state was printed, 1 when # .bats/last-run is missing, 2 for a bad argument."; `:31` `*) echo "Usage: $0" >&2; exit 2 ;;`.

**Evidence:** `scripts/test-run-report.sh:18-19`, `scripts/test-run-report.sh:28-32`

---

## Claim 14: A10 — "`test/scripts/run-tests.bats:537-540` ("with <args>")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comment wording; does not cover the helper's callers.

`test/scripts/run-tests.bats:537-538` "# kill_hung_run <args...>: create $T/hang, start the runner in the background # with <args>"; `:543` `runner_bg "$BATS_TEST_TMPDIR/killed.out" "$@"`.

**Evidence:** `test/scripts/run-tests.bats:537-556`

---

## Claim 15: A11 — "`scripts/test-run-report.sh:138` "recording it as the test returns (usually failed)"; same in the Q-429 entry"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report line and Q-429's text at `docs/working/questions.md:187` (same on HEAD and 92e1dc6c); does not re-execute leaf-kill behaviour.

`scripts/test-run-report.sh:138` "bats ends the test and goes on, recording it as the test returns (usually failed)"; `docs/working/questions.md:187` "bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report)".

**Evidence:** `scripts/test-run-report.sh:138`, `docs/working/questions.md:187`

---

## Claim 16: A12 — "a record, not code: corrected in d4f0ae69's body ("The fast suite is 1..2435")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text in d4f0ae69's body (an ancestor of f975ba97cb2c); does not re-count the fast suite.

`git log -1 --format=%B d4f0ae69` lines 17-19: "- A12: f4f3fe78's "fast suite (2481 ok)" was the ^ok count of a gate file / that also held run-tests.bats and eval-helpers-gating.bats. The fast suite / is 1..2435." (line-wrapped; the quote matches).

**Evidence:** commit d4f0ae69 body

---

## Claim 17: A13 — "`scripts/lib/run-log.sh:86-87` (both patterns, `(.*)$` tail)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both patterns and their use in `run_log_names` (`:123-137`, read whole); does not re-diff against bats-preprocess (pass-1 Claim 9).

`scripts/lib/run-log.sh:86` `RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'`; `:87` `RUN_LOG_TEST_RE_COMMENT=…#[[:blank:]]*@test[[:blank:]]*$'`; `:127` tests both.

**Evidence:** `scripts/lib/run-log.sh:83-90`, `scripts/lib/run-log.sh:123-137`

---

## Claim 18: A14 — "`--failed`'s file pick reads `run_log_results`, `scripts/run-tests.sh:466-467`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pick block `:465-480` and the `$results` source at `:314`; does not cover bats' own re-read of the log via `--filter-status`.

`scripts/run-tests.sh:467` `failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"`, `$results` set at `:314` from `run_log_results`.

**Evidence:** `scripts/run-tests.sh:314`, `scripts/run-tests.sh:465-480`

---

## Claim 19: A15 — "`run_log_field` / `run_log_files`, `scripts/lib/run-log.sh:65-66`; no other `sed '1,2d'` or `s/^expected=` in `scripts/`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:36`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `scripts/`; does not cover test fixtures that write last-run.

`rg -n "sed '1,2d'|s/\^expected=" scripts` returned only `scripts/lib/run-log.sh:66:run_log_files() { sed '1,2d' "$1"; }`; `:65` `run_log_field() { sed -n "s/^$2=//p" "$1"; }`.

**Evidence:** `scripts/lib/run-log.sh:62-66`

---

## Claim 20: A16, A21 — "guide `guides/test-hermeticity.md:144` (pipe into `tail` only; report and `--resume` named)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guide sub-items of A16/A21; does not cite the rows' other sub-items (encoder example, report header, runner messages), of which the encoder example (`scripts/lib/run-log.sh:94-95`) and report header (`scripts/test-run-report.sh:18-19`) were spot-checked present.

`guides/test-hermeticity.md:144` "a pipe into `tail` shows nothing until it ends, so send its output to a file. `scripts/test-run-report.sh` reports the results so far … and `scripts/run-tests.sh --resume` (under the same wrapper)".

**Evidence:** `guides/test-hermeticity.md:144`

---

## Claim 21: A17 — "`scripts/test-run-report.sh:138`, `:140` ("under the same wrapper")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both Next lines; does not cover the runner's own `--resume` messages.

`:138` "Then scripts/run-tests.sh --resume, under the same wrapper as the run."; `:140` "(under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume)".

**Evidence:** `scripts/test-run-report.sh:136-147`

---

## Claim 22: A18 — "`scripts/lib/run-log.sh:78-79`" (unresolved before partial)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch order in `run_log_verdict` (`:75-81`, read whole); does not execute it.

`:78` `if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved` precedes `:79` `elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial`.

**Evidence:** `scripts/lib/run-log.sh:75-81`

---

## Claim 23: A19 — "`scripts/test-run-report.sh:77`, `:140`" (setup_file cause)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the label and Next text; does not establish that a resume reports the setup_file failure.

`:77` `verdict="stopped before its end, or a setup_file failed"`; `:140` "If a resume adds no result, a setup_file failed or a file did not parse".

**Evidence:** `scripts/test-run-report.sh:75-78`, `scripts/test-run-report.sh:140`

---

## Claim 24: A20 — "`RUN_LOG_COUNT_RE`, `scripts/lib/run-log.sh:74`, used at `:79` and `scripts/test-run-report.sh:76`, `:83`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:41`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers definition and three uses; does not re-execute the octal case (pass-1 Claim 8).

`:74` `RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'`; `:79` `[[ ! "$2" =~ $RUN_LOG_COUNT_RE …`; report `:76` `[[ "$expected" =~ $RUN_LOG_COUNT_RE && …`; `:83` `[[ "$expected" =~ $RUN_LOG_COUNT_RE ]] && line+=…`.

**Evidence:** `scripts/lib/run-log.sh:74-79`, `scripts/test-run-report.sh:76`, `scripts/test-run-report.sh:83`

---

## Claim 25: A22 — "every `run_log_field` caller passes a literal (`expected`, `prev-log`); comment `scripts/lib/run-log.sh:63-64`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:42`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers callers under `scripts/`; does not cover tests.

`rg -n 'run_log_field ' scripts` → `scripts/run-tests.sh:296-297` and `scripts/test-run-report.sh:42-43`, each `run_log_field "$LAST_RUN" expected` / `prev-log`. `:63-64` "<key> is a # literal (it is put in a sed script)."

**Evidence:** `scripts/lib/run-log.sh:62-65`, `scripts/run-tests.sh:296-297`, `scripts/test-run-report.sh:42-43`

---

## Claim 26: A23 — "`scripts/run-tests.sh:43`, `:97`, `:282`, `:285`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each line names `--resume` (and the report) for the unwritable-.bats case; does not execute it.

`:43` "or .bats/ unwritable"; `:97` "and --failed and --resume exit 1."; `:281-282` `elif [[ "$failed_only" == true || "$resume" == true ]]; then echo "ERROR: $mode_flag: cannot write …"`; `:285` "(--failed, --resume and test-run-report.sh will not see this run)".

**Evidence:** `scripts/run-tests.sh:39-47`, `scripts/run-tests.sh:95-97`, `scripts/run-tests.sh:273-286`

---

## Claim 27: A24 — "`scripts/run-tests.sh:88-90`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the wording; behaviour of the unresolved-failed case is new rubric A1.

`:88-90` "An unresolved "missed" line may hide # a failure, so --failed and --resume refuse that log (run_log_verdict); an # unresolved "failed" line was a pass."

**Evidence:** `scripts/run-tests.sh:84-90`

---

## Claim 28: "The rubric's parser now reads all 28 rows as fixed (… every row `fixed`, `runs ok 3, 3, 3, 3, 3`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rubric_parse` output on the HEAD file; does not establish anything about the rest of the digest pipeline that consumes it.

E2 on the HEAD file: 28 `row` lines (R1-R4, A1-A24), all `fixed`, then `runs	ok	3, 3, 3, 3, 3`, exit 0. On main's version: `bad	37	row A11 has 11 cells where its header has 9`.

**Evidence:** `$S/rubric_parse.txt`, `$S/old-parse.txt`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`

---

## Claim 29: "Test baseline …: `scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, exit 0, 48 tests, 0 not ok."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:48` (repeated at `:66`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a re-run at HEAD f70d17e1 (no script/test differs from 92e1dc6c); does not reproduce the original run at 92e1dc6c itself.

E3: exit 0, `1..48`, 48 `^ok ` lines, 0 `^not ok` lines.

**Evidence:** `$S/tests.out`, `$S/tests.rc`

---

## Claim 30: "the Finding cell holds the code span `` `|| true` ``, whose two pipes split the row into 11 cells. `rubric-check.sh`'s `cells` turns `\|` into `/` before splitting, so escaping them as `\|\| true` keeps the row at 9 cells"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser's cell split and both versions of the row; does not cover other markdown parsers in the repo.

`scripts/lib/rubric-check.sh:115` `sub cells { my $l = shift; $l =~ s/\\\|/\//g; … split(/\|/, $l, -1); }`. E2: main's file → "row A11 has 11 cells where its header has 9"; HEAD's file → A11 parsed as `fixed`.

**Evidence:** `scripts/lib/rubric-check.sh:115`, `$S/rubric_parse.txt`, `$S/old-parse.txt`

---

## Claim 31: "[escaping] … renders the same in GitHub Markdown"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the reading "the escaped span displays as `|| true`", per the GFM tables extension (a `\|` inside a table cell, code spans included, is replaced by `|` before inline parsing); does not establish that the pre-fix row rendered correctly (under GFM its unescaped pipes split the cell), and no GFM renderer was available in the sandbox to execute it.

paraphrased — no quote available because the evidence is the GFM specification's table-extension rule, not repo code; no `cmark-gfm`, `pandoc` or `markdown_it` is installed here.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`

---

## Claim 32: "No verdict or claim changed; a dated correction line sits under the rubric. Commit 8289e352."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the full diff of the 2026-12-08 rubric on the branch; does not judge the correction's wording.

`git diff --word-diff main...HEAD` on the file shows only `` [-`||-]{+`\|\|+} true` `` in row A11 and the added line `:135` "Correction 2026-12-09 (post-hoc review, …): row A11's `|| true` escaped as `\|\| true` …". `git log` shows that change in 8289e352.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:135`

---

## Claim 33: "Fact-check k=1 (33 claims: 30 Verified, most executed against bats 1.8.2's source and hermetic runs; 1 Mostly accurate; 2 Unverifiable, both host results) and all five critics (security, performance, api-consistency, architecture, tech-debt-triage)."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts against the pass-1 report's sections and the five critic files; does not re-verdict the pass-1 claims.

The pass-1 report's header says "**Total claims checked:** 33" / "30 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable", but it holds 35 `## Claim` sections with 32 Verified, 1 Mostly accurate (13a), 2 Unverifiable (27a, 29), 24 of them executed (paraphrased — no quote available because these are counts from `rg -c '^## Claim [0-9]'` and `rg '^\*\*Verdict:'` over `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md`). The 33/30 figure holds only if 13a-13c count as one claim (its most severe verdict, Mostly accurate) while 27a/27b count as two. The ratio of verdicts and "0 Incorrect" are right; five critic reports exist (api-consistency, architecture, performance, security, tech-debt-triage `*-p1.md`). Doc/record only.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:7-8`, `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:222-261`

---

## Claim 34: A1 summary — "the `--resume` help (`scripts/run-tests.sh:39-40`) says it runs only tests with no result; a test whose only line is an unresolved `status-filtered failed` line is counted as a pass yet re-run by bats"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the help text, the report's pass count, and bats 1.8.2's ignore of other filters' lines; relies on pass-1 E6 for the executed re-run, not re-run here.

`scripts/run-tests.sh:39-40` "run only the tests of its files its log # holds no result for (bats --filter-status missed)"; `scripts/test-run-report.sh:69` `passed="$(count_state '^(passed|status-filtered failed)$')"`; `/usr/libexec/bats-core/bats-exec-suite:250` `"status-filtered "*) # ignore other status-filtered lines`.

**Evidence:** `scripts/run-tests.sh:39-40`, `scripts/test-run-report.sh:69`, `/usr/libexec/bats-core/bats-exec-suite:234-259`

---

## Claim 35: A2 summary — "`GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) covers all of `scripts/lib/`, so `run-log.sh`, which no gate uses, counts as gate code … Three other libraries already share the mismatch."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:61`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex, `floor()`'s gate branch, and direct `lib/*.sh` references from the GATE_CODE scripts and scripts/lib; does not trace indirect use through scripts the gate runs as subprocesses.

`:1063` `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`; `:1095` `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate`. `run-log.sh` is referenced only by `scripts/run-tests.sh`, `scripts/test-run-report.sh` and two test files; the GATE_CODE scripts reference only `dev-cycle-read`, `landings`, `migrations`, `rubric-check`, `runtime-log`; `log-format.sh` and `md-utils.sh` are used only by `scripts/health-check.sh`, `skill-paths.sh` by `health-check.sh`, `hooks/log-usage.sh`, `skill-usage-report.sh` (paraphrased — no quote available because these are `rg -l` results across many files).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/lib/dev-cycle-read.sh:1089-1105`

---

## Claim 36: "Green: 16 rows (help wording, banners, a path join with no basename check …, unpinned bats version, `run-tests.sh` past 500 lines, the report at 4.87 s against C17's 2.4 s)."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and examples against the new rubric's Consider table; does not verify each green row's substance beyond claims 43-50.

The new rubric's Consider table has rows C1-C16 (`:31-46`), including C3 banners, C8 unpinned bats, C10 path join, C13 past 500, C16 4.87 s vs 2.4 s.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:29-46`

---

## Claim 37: "No test or script changed … No fix changes behaviour, so no doc change was needed (usage text and `guides/test-hermeticity.md` unchanged)."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `git diff main...HEAD`; does not cover uncommitted state.

`git diff --name-only main...HEAD` lists only `docs/reviews/*` (8 files) and `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md` (paraphrased — no quote available because the claim is about the file list).

**Evidence:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:66`

---

## Claim 38: "escape the pipes (the parser's own convention, `cells` in `scripts/lib/rubric-check.sh:115`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the location; behaviour in Claim 30.

`scripts/lib/rubric-check.sh:115` `sub cells { my $l = shift; $l =~ s/\\\|/\//g; …`.

**Evidence:** `scripts/lib/rubric-check.sh:115`

---

## Claim 39: "Failure-pattern grep: FP-102 … matched only on the word "resume"; it is unrelated to the test runner's `--resume`."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:82-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rg -i 'resume|run-log|run-tests'` over `docs/failure-patterns.md` and FP-102's ref commit; "cross-model sweep" is read as the crb review-arms sweep harness (its run-host.sh takes a MODEL), not checked further.

The only match is `docs/failure-patterns.md:244` "**FP-102** 2026-08-18 symptom:resume-predicate-banks-errored-cell-or-repays-successful-one … ref:a04ef57"; a04ef57 is "fix(review-arms): close pass-2 review findings" touching `runs/review-arms/crb-pipeline/run-host.sh` and `scripts/crb-*.py`, not the test runner.

**Evidence:** `docs/failure-patterns.md:244`, commit a04ef57

---

## Claim 40: Correction line — "row A11's `|| true` escaped as `\|\| true`, so the row has the 9 cells of its header (the gate read 11). No verdict or claim changed."

**Location:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:135`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the row's cell count under `rubric_parse` and the word diff; same evidence as Claims 28, 30, 32.

E2: main's file → "row A11 has 11 cells where its header has 9"; HEAD's → A11 `fixed`. Word diff changes only the two pipes in row A11 (`:37`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`, `$S/old-parse.txt`, `$S/rubric_parse.txt`

---

## Claim 41: New rubric header — "Commit: 8289e352 / Fact-check runs: 1 … 0 red, 2 amber, both with a revisit trigger"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:1-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser's reading and the table contents; does not judge whether each revisit trigger qualifies under rubric.md.

E2 on the file: `row amber A1 closed Acknowledged`, `row amber A2 closed Acknowledged`, `runs ok 1`; Must Fix table `:14` is "| — | None |…"; both amber Author notes (`:22-23`) contain "Revisit trigger:".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:1-23`, `$S/rubric_parse.txt`

---

## Claim 42: A1 row — help at `scripts/run-tests.sh:39-40`; "bats' `missed` filter ignores other filters' lines (`bats-exec-suite:250`) and re-runs it. Executed (E6) … api-consistency F4, architecture F3, tech-debt TD2."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:22`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers locations, the bats line, and the cross-references to pass-1 reports; E6 is pass-1 evidence, not re-run.

`/usr/libexec/bats-core/bats-exec-suite:250` `"status-filtered "*) # ignore other status-filtered lines`; pass-1 fact-check Claim 13a is Mostly accurate citing E6; api-consistency summary row 4, architecture F3 (`:99`) and tech-debt TD2 (`:46`) name the same seam.

**Evidence:** `scripts/run-tests.sh:39-40`, `/usr/libexec/bats-core/bats-exec-suite:250`, `docs/reviews/api-consistency-review-2026-12-09-post-hoc-test-run-resume-p1.md:156`, `docs/reviews/architecture-review-2026-12-09-post-hoc-test-run-resume-p1.md:99`, `docs/reviews/tech-debt-triage-review-2026-12-09-post-hoc-test-run-resume-p1.md:46`

---

## Claim 43: A2 row — "`GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) matches all of `^scripts/lib/` … refused self-merge (`floor()`, `FLOOR_WHY=gate`) and the image check counts it as gate drift (… `docs/working/cycles/cycle-2026-12-09.md:9`). `log-format.sh`, `md-utils.sh` and `skill-paths.sh` already have the same mismatch."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex, `floor()` (`:1090-1105`, read through its gate branch), the cycle record line and the three libraries' direct users; does not trace the image check's code itself.

`:1063` as quoted in Claim 35; `:1095` `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (reached unless `truthrule` matches first, `:1094`); `cycle-2026-12-09.md:9` "gate code still differs from main f1def267 (`scripts/lib/run-log.sh` among the changes): Q-432 rewritten for M f1def267."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/lib/dev-cycle-read.sh:1090-1105`, `docs/working/cycles/cycle-2026-12-09.md:9`

---

## Claim 44: C1 — "`--failed`'s per-flag help (`scripts/run-tests.sh:35-38`) does not list its new exit 1 for an unresolved log; `--resume`'s does"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the help text and `:319-321` refusal; does not cover the "Resumed logs" paragraph, which the row says does state it.

`:35-36` "Exits 1 when no run is recorded or the last run's log does not # hold a result for every test it selected"; `:42-43` (--resume) "a lost earlier # result (see "Resumed logs")"; `:319-321` refuses both modes on `unresolved`.

**Evidence:** `scripts/run-tests.sh:29-47`, `scripts/run-tests.sh:319-322`

---

## Claim 45: C3 — "`--resume` prints two `===` banners (`scripts/run-tests.sh:352`, `:489-490`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two echo sites on the resume path; not executed here (api-consistency F3 executed it).

`:352` `echo "=== Resuming $last_log: $recorded of ${expected:-?} tests recorded; running the rest ==="`; `:489-490` `elif [[ "$resume" == true ]]; then echo "=== Running the rest of the last run ==="`.

**Evidence:** `scripts/run-tests.sh:352`, `scripts/run-tests.sh:487-493`

---

## Claim 46: C4 — "The report's bad-argument message is only "Usage: $0" (`scripts/test-run-report.sh:31`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report's message; sibling scripts' wording not checked.

`:31` `*) echo "Usage: $0" >&2; exit 2 ;;`.

**Evidence:** `scripts/test-run-report.sh:28-32`

---

## Claim 47: C5 — "`.bats/last-run` reads its header by key but its file list by position (`sed '1,2d'`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the readers and writer (`scripts/run-tests.sh:528-532`); a third key is hypothetical.

`scripts/lib/run-log.sh:65-66` `run_log_field() { sed -n "s/^$2=//p" "$1"; }` / `run_log_files() { sed '1,2d' "$1"; }`.

**Evidence:** `scripts/lib/run-log.sh:62-66`, `scripts/run-tests.sh:528-532`

---

## Claim 48: C9 — fixtures copy sourced files at "`test/scripts/run-tests.bats:19-20`, `test/skills/eval-helpers-gating.bats:13-15`"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited copy lines; "a missed copy fails loudly" is not executed here.

`test/scripts/run-tests.bats:19-20` `cp "$REPO_ROOT/scripts/run-tests.sh" "$REPO_ROOT/scripts/test-run-report.sh" "$T/scripts/"` / `cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"`; `test/skills/eval-helpers-gating.bats:13-15` `mkdir -p "$T/scripts/lib"`, `cp …run-tests.sh`, `cp …run-log.sh`.

**Evidence:** `test/scripts/run-tests.bats:17-22`, `test/skills/eval-helpers-gating.bats:11-16`

---

## Claim 49: C12 — counts computed in three places "(`run-log.sh:76-78`, `run-tests.sh:316-318`, `test-run-report.sh:67-71`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three sites; does not claim they disagree.

`run-log.sh:77` `[[ -n "$1" ]] && n="$(wc -l <<< "$1")"`, `:78` grep for `status-filtered missed`; `run-tests.sh:317-318` `recorded="$(wc -l <<< "$results")"`, `unresolved="$(grep -c $'^status-filtered missed\t' …)"`; `test-run-report.sh:68` `recorded="$(wc -l <<< "$results")"`, `:71` `unresolved="$(count_state '^status-filtered missed$')"`.

**Evidence:** `scripts/lib/run-log.sh:76-78`, `scripts/run-tests.sh:316-318`, `scripts/test-run-report.sh:67-71`

---

## Claim 50: C13 — "`scripts/run-tests.sh` grew from 453 to 538 lines, past the 500 at which constraint S8 lists files that must not grow; it is not on that list."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:43`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line counts at f975ba97cb2c^1 and f975ba97cb2c and S8's text; does not interpret whether S8's ~400-line cap applies.

`git show f975ba97cb2c^1:scripts/run-tests.sh | wc -l` → 453; at f975ba97cb2c → 538 (HEAD `wc -l` 538). `docs/constraints.md:22` "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)".

**Evidence:** `docs/constraints.md:22`, `scripts/run-tests.sh:538`

---

## Claim 51: C16 — "The report measured 4.87 s … not C17's 2.4 s; bounded near 6 s"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pass-1 performance record; the timing itself is not re-measured.

`docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:40` "Report cost: 4.87 s measured here, against the 2.4 s C17 recorded"; `:63` "bounded at about 6 s".

**Evidence:** `docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:23`, `:40`, `:63`

---

## Claim 52: Confirmed Good 1 — "Fact-check Claims 9, 11 (executed) … encoder output identical on 8 names in 2 locales; Claim 10: `run_log_count` equals `bats --count` on all 138 repo files"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pass-1 record and the repo's .bats count; the comparisons are not re-executed.

Pass-1 Claim 11: "E2 ran both functions on 8 names in 2 locales: all `same`"; Claims 9, 10, 11 are `executed`; E7 is "run_log_count vs `bats --count` for all 138 repo .bats files". `rg --files test -g '*.bats' | wc -l` → 138.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:26`, `:158-205`

---

## Claim 53: Confirmed Good 2 — "`fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:306`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:70`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted line and the trap/chmod/mv block `:302-312`; the failure-path execution is pass-1 E5.

`:306` `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"`; `:307` `trap 'rm -f -- "$fold_tmp"' EXIT`; `:309` `chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"`.

**Evidence:** `scripts/run-tests.sh:302-312`

---

## Claim 54: Confirmed Good 3 — "Fact-check Claims 25, 31 (executed, E3, E4): leaf kill …; TERM to bats alone keeps the lock; TERM to the group frees it …; SIGINT deletes the log"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pass-1 record (Claims 25 and 31 Verified, executed; E3 and E4 as described in its provenance table); not re-executed.

Pass-1 provenance: "E3 … (leaf kill, report while running, TERM to bats alone, TERM to the group)"; "E4 … (SIGINT to the run's group, then --resume and report)"; Claims 25 and 31 carry `**Verification mode:** executed`, Verdict Verified.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:22-23`, `:447-453`, `:559-565`

---

## Claim 55: Composition cluster 1 — "`scripts/run-tests.sh:39-40, 316-317`, `scripts/test-run-report.sh:68-69`"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the lines hold the help clause and recorded/pass counts; the disposition is a judgement, not checked.

`run-tests.sh:316-317` `recorded=0` / `recorded="$(wc -l <<< "$results")"`; `test-run-report.sh:68-69` `recorded=…` / `passed="$(count_state '^(passed|status-filtered failed)$')"`.

**Evidence:** `scripts/run-tests.sh:39-40`, `scripts/run-tests.sh:316-317`, `scripts/test-run-report.sh:68-69`

---

## Claim 56: f70d17e1 body — "k=1 fact-check (33 claims, 0 Incorrect) and five critics. No red; two ambers recorded with revisit triggers (A1 --resume help wording, A2 run-log.sh counted as gate code by the scripts/lib/ prefix) … no code changed."

**Location:** commit f70d17e1 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the counts against the pass-1 reports and the new rubric, and the diff's file list; does not re-verdict pass-1 claims.

"0 Incorrect", "five critics", "No red", the two ambers and "no code changed" all hold (Claims 37, 41, 42, 43). "33 claims" repeats the pass-1 header; the report holds 35 verdicted claim sections (counting 13a-13c as one gives 33, see Claim 33) (paraphrased — no quote available because these are section counts over the p1 report). Doc/record only.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:7-8`, `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:14-23`

---

## Claim 57: 8289e352 body — "The gate read row A11 as 11 cells against a 9-cell header: the code span `|| true` split it. Escaped as `\|\| true`; no verdict or claim changed. Correction noted under the rubric."

**Location:** commit 8289e352 body
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same evidence as Claims 30, 32, 40.

E2 on main's file: "row A11 has 11 cells where its header has 9"; on HEAD's: A11 `fixed`; the word diff is the escape plus the correction line `:135`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`, `:135`, `$S/old-parse.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 33** (`docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`): "33 claims: 30 Verified" copies the pass-1 header; the pass-1 report holds 35 claim sections, 32 Verified, 1 Mostly accurate, 2 Unverifiable. 33/30 holds only if 13a-13c count as one. Doc/record only; tighten to "35 claims (32 Verified …)" or say 13a-c counted as one.
- **Claim 56** (commit f70d17e1 body): same "33 claims" count. Record only; everything else in the body holds.

### Unverifiable
(none)

Residue worth a line (not a finding against the branch): `scripts/run-tests.sh:69` still says the runner's `bats --count` "adds about 5 s to a full run"; A8 was about the report's per-file count, so the research doc's A8 row holds, but its `rg 'About 5'` check is case-sensitive and does not reach this line (Claim 12).

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the branch's research doc, rubric changes and commit bodies is verdicted with evidence, in the code-fact-check schema, saved to the report path above.
- Answered: 57 claims: every file:line row of the research table (R1-R4, A1-A24) checked against HEAD's code and the 2026-12-08 rubric's row text, all fixes present and all line numbers exact; the unchanged-since-merge claim (executed); the A11 fix (rubric_parse executed on both rubrics and main's version: 11 → 9 cells, word diff only the escape); the test claim (re-run: exit 0, 1..48, 0 not ok); the new rubric's locations, counts and Confirmed Good evidence against code and the pass-1 reports; FP-102; both commit bodies. 55 Verified, 2 Mostly accurate (the "33 claims" count), 0 Incorrect.
- Out of scope: verdicting the pass-1 `*-p1.md` reports' own claims (used as sources only); re-executing pass-1 probes E3-E7; judging whether the ambers' revisit triggers qualify.
- Escalate: none. The "33 claims" count is a record-only imprecision; the GFM rendering claim rests on the spec, not a renderer run (none installed).
