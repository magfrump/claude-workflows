Commit: f70d17e1

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-09-post-hoc-review-test-run-resume, branch review/post-hoc-test-run-resume, HEAD f70d17e1)
**Scope:** `git diff main...HEAD` (docs only): claims in `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md`, the A11 change and correction line in `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`, `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md`, and the bodies of 8289e352 and f70d17e1. The `*-p1.md` reports are used as sources only, not verdicted. Replicate r3 of k=3, final confirming pass, delivery mode self-read.
**Checked:** 2026-12-09
**Total claims checked:** 52
**Summary:** 50 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern. The f4f3fe78 "2481 ok" entry is the subject of row A12 (Claim 17). This report verifies that the entry was corrected. It does not repeat the pattern.

## Execution provenance

All commands ran with cwd `/workspace/.worktrees/wt-2026-12-09-post-hoc-review-test-run-resume`. Output was captured under `/tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/final-r3/` (written `$R` below). Only this report was written under /workspace. No process was left running: `ps` showed no `run-tests.sh` after the run.

| ID | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| X1 | `timeout 60 bash -c 'source scripts/lib/rubric-check.sh && rubric_parse "$1"' _ <rubric>` on both HEAD rubrics | 0, 0 | 2026-12-09T09:36:06Z | `$R/parse-head.txt` |
| X2 | same, on `git show main:docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` | 0 | 2026-12-09T09:36:06Z | `$R/parse-main.txt` |
| X3 | `timeout 900 scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` | 0 | 09:36:10Z to 09:36:21Z | `$R/tests.out` |
| X4 | `git log --oneline f975ba97cb2c..main -- <5 paths>`; `grep -n -i 'resume\|run-log\|run-tests' docs/failure-patterns.md`; `wc -l` of run-tests.sh at HEAD and at f975ba97cb2c^1 | 0 | 2026-12-09T09:37:39Z | `$R/gitchecks.txt` |

---

## Claim 1: "The cycle digest could not read row A11 of its rubric (11 cells against a 9-cell header)."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `rubric_parse` on main's copy of the 2026-12-08 rubric. It does not establish how the cycle digest itself surfaced the `bad` line.

X2 on main's file printed `bad	37	row A11 has 11 cells where its header has 9`, and no `row amber A11` line among the 27 row lines. The header line 25 has 9 cells (`| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:25,37`, `$R/parse-main.txt`

---

## Claim 2: "The three files reviewed are unchanged on main since the merge (`git log f975ba97cb2c..92e1dc6c -- …` prints nothing)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:11`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the five paths from f975ba97cb2c to 92e1dc6c and to current main b8e474a9, and the branch (merge-base 92e1dc6c). It does not cover other files the scripts source (`scripts/lib/dev-cycle-read.sh` and similar), which the claim does not name.

X4: `git log --oneline f975ba97cb2c..main -- scripts/lib/run-log.sh scripts/run-tests.sh scripts/test-run-report.sh test/scripts/run-tests.bats guides/test-hermeticity.md` printed nothing (exit 0). The same holds with `..92e1dc6c`. `git log main..HEAD -- scripts test guides` is also empty, so HEAD's copies are main's.

**Evidence:** `$R/gitchecks.txt`

---

## Claim 3: R1: "`scripts/test-run-report.sh:138` advises a TERM to the process group and says a TERM to bats alone leaves the run and lock alive; `test/scripts/run-tests.bats:537-540`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:19`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the advice text at the cited lines against R1's ask ("TERM on its bats process" does not stop the run). It does not establish the advice's runtime effect under `confine-tests.sh` (C16 of 2026-12-08, deferred).

`scripts/test-run-report.sh:138` reads: "To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive." (excerpt of a single echo inside the `if [[ "$state" == running ]]` branch :137-138, read). `test/scripts/run-tests.bats:539-540`: "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Evidence:** `scripts/test-run-report.sh:137-138`, `test/scripts/run-tests.bats:537-541`

---

## Claim 4: R2: "no decoder left (`run_log_decode` absent); the report encodes each test's real name and matches it, `scripts/lib/run-log.sh:92-117`, `scripts/test-run-report.sh:122-133`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:20`
**Type:** Staleness / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the absence of the decoder and the encode-and-match path at the cited lines. It does not re-establish that the encoding matches bats byte for byte (pass-1 Claim 11, executed).

`rg -n run_log_decode scripts test guides` returns nothing (paraphrased, no quote available because the claim is an absence of matches). `run_log_encode()` spans `scripts/lib/run-log.sh:92-117` (comment :92-95, body :96-117). The report builds `name_of["$f"$'\t'"$enc"]="$name"` from `run_log_names "$f"` and prints `${name_of["$f"$'\t'"$id"]:-$id}` (`scripts/test-run-report.sh:128,132`), inside the loop :122-133.

**Evidence:** `scripts/lib/run-log.sh:92-137`, `scripts/test-run-report.sh:119-134`

---

## Claim 5: R3: "`scripts/lib/run-log.sh:30-34` splits inputs by `FILENAME == ARGV[1]`, not `NR == FNR`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the input split in `run_log_folded` (whole function :24-44 read). It does not re-run the empty-prev case (pass-1 Claim 4 executed it).

`scripts/lib/run-log.sh:30` is the comment "FILENAME, not NR == FNR, tells the files apart", and :34 holds `FILENAME == ARGV[1] {`, applied to `' "$prev" "$log"` (:43).

**Evidence:** `scripts/lib/run-log.sh:24-44`

---

## Claim 6: R4: "one verdict, `run_log_verdict` `scripts/lib/run-log.sh:75-81`, used by `scripts/test-run-report.sh:74` and `scripts/run-tests.sh:315`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the definition and the two call sites. It does not establish that every downstream branch in both scripts acts on the verdict (the report's label at :75-77 repeats the count check, C21 of 2026-12-08).

`run_log_verdict() {` … `fi; }` spans `scripts/lib/run-log.sh:75-81`. `next="$(run_log_verdict "$results" "$expected")"` is at `scripts/test-run-report.sh:74`, and `verdict="$(run_log_verdict "$results" "$expected")"` at `scripts/run-tests.sh:315`.

**Evidence:** `scripts/lib/run-log.sh:68-81`, `scripts/test-run-report.sh:74`, `scripts/run-tests.sh:313-353`

---

## Claim 7: A1: "`scripts/run-tests.sh:342` runs each last-run file through `test_file_path` (must resolve under `test/`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the call and `test_file_path`'s under-`test/` check (:225-242 read). It does not cover files that no longer exist, which are skipped with a warning at :338-341 before the check.

`path="$(test_file_path "$file")" || {` (`scripts/run-tests.sh:342`), in the loop `done < <(run_log_files "$LAST_RUN")` (:347). `test_file_path` rejects `if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]` with "ERROR: not under test/" (`scripts/run-tests.sh:237-239`).

**Evidence:** `scripts/run-tests.sh:225-242`, `scripts/run-tests.sh:334-351`

---

## Claim 8: A2: "both read `run_log_results` (`scripts/lib/run-log.sh:52-60`; `scripts/run-tests.sh:314`; `scripts/test-run-report.sh:64`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:24`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the shared reader at the cited lines. It does not establish that no other parse of the log survives (see Claim 20 for last-run).

`run_log_results() {` spans `scripts/lib/run-log.sh:52-60`. `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` appears at both `scripts/run-tests.sh:314` and `scripts/test-run-report.sh:64`.

**Evidence:** `scripts/lib/run-log.sh:46-60`, `scripts/run-tests.sh:314`, `scripts/test-run-report.sh:64`

---

## Claim 9: A3: "the dependency is stated (`scripts/run-tests.sh:84-90`, "none is pruned"), and a broken chain is refused: `unresolved` verdict, `scripts/lib/run-log.sh:78`, `scripts/run-tests.sh:319-322`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stated dependency and the refusal path for `--failed` and `--resume`. It does not cover the report's advice for the same log (it says "run the full selection again", `scripts/test-run-report.sh:141-142`, consistent).

`scripts/run-tests.sh:87-88`: "while no log of the chain is removed (none is pruned)". `scripts/lib/run-log.sh:78`: `if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved`. `scripts/run-tests.sh:319-321`: `if [[ "$verdict" == unresolved ]]; then … exit 1`.

**Evidence:** `scripts/run-tests.sh:84-90,319-322`, `scripts/lib/run-log.sh:78`

---

## Claim 10: A4, A5: "the "changes no outcome" and "holds every test's result" sentences are gone (`rg` finds neither); `scripts/run-tests.sh:84-90`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:26`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `scripts/` and `guides/`. It does not search records under `docs/reviews/`, which quote the old text.

`rg -n "changes no outcome|holds every test's result" scripts guides` prints nothing (paraphrased, no quote available because the claim is an absence of matches). The replacement "Resumed logs" paragraph is at `scripts/run-tests.sh:84-90`.

**Evidence:** `scripts/run-tests.sh:84-90`

---

## Claim 11: A6, A7: "`scripts/lib/run-log.sh:10-13`"; "`scripts/lib/run-log.sh:5-8`, `:19-21`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:27-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment text against rows A6 and A7. It does not establish runtime behavior.

A6: `:11-12` "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs". A7: `:7-8` "or carried over from that log's own status-filtered lines for the same filter", and `:20-21` "replaced by that result, once per test". This answers A7's "printed once holds only for resolved tests" by limiting the replacement to lines "whose test has a result in <prev>" (:19-20).

**Evidence:** `scripts/lib/run-log.sh:5-13,19-21`

---

## Claim 12: A8: "gone (`rg 'About 5'` finds nothing); report header `scripts/test-run-report.sh:14-16`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:29`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the report's per-file count claim that A8 named (`git show 5f42828d:scripts/test-run-report.sh:21` "`bats --count` per file (about 5 s …"). It does not cover the runner's own older "`bats --count`, which adds about 5 s to a full run" at `scripts/run-tests.sh:69`. That line predates the merge (`f975ba97cb2c^1:scripts/run-tests.sh:60`) and is outside A8.

The case-sensitive `rg 'About 5'` matches nothing in `scripts/`. The header now reads: "A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code" (`scripts/test-run-report.sh:14-15`).

**Evidence:** `scripts/test-run-report.sh:14-16`, `scripts/run-tests.sh:69`

---

## Claim 13: A9: "`scripts/test-run-report.sh:18-19`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:30`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header line and the code's exit 2. It does not cover an exit status from `set -e` failures.

`:18-19`: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument." The code agrees: `*) echo "Usage: $0" >&2; exit 2 ;;` (:31).

**Evidence:** `scripts/test-run-report.sh:18-19,28-32`

---

## Claim 14: A10: "`test/scripts/run-tests.bats:537-540` ("with <args>")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment wording. It does not re-run the helper.

`:537-538`: "kill_hung_run <args...>: create $T/hang, start the runner in the background with <args>". The helper passes `"$@"` (`runner_bg "$BATS_TEST_TMPDIR/killed.out" "$@"`, :543).

**Evidence:** `test/scripts/run-tests.bats:537-545`

---

## Claim 15: A11: "`scripts/test-run-report.sh:138` "recording it as the test returns (usually failed)"; same in the Q-429 entry"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers both texts against A11's ask ("records it failed" was wrong). It does not re-execute the leaf kill (pass-1 Claim 25, E3).

`scripts/test-run-report.sh:138`: "bats ends the test and goes on, recording it as the test returns (usually failed)". `docs/working/questions.md:187` (Q-429): "bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report)".

**Evidence:** `scripts/test-run-report.sh:138`, `docs/working/questions.md:187`

---

## Claim 16: A13: "`scripts/lib/run-log.sh:86-87` (both patterns, `(.*)$` tail)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two patterns and their use in `run_log_names` (:123-137 read). It does not re-check that the patterns are identical to bats-preprocess (pass-1 Claim 9 executed that).

`:86` `RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'`. `:87` `RUN_LOG_TEST_RE_COMMENT=…#[[:blank:]]*@test[[:blank:]]*$'`. Both are tested at :127, and `run_log_count` calls `run_log_names "$1" --count` (:90).

**Evidence:** `scripts/lib/run-log.sh:83-137`

---

## Claim 17: A12: "a record, not code: corrected in d4f0ae69's body ("The fast suite is 1..2435")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the correction text in d4f0ae69's body. It does not recount the fast suite.

`git show -s --format=%B d4f0ae69` lines 17-19: "A12: f4f3fe78's "fast suite (2481 ok)" was the ^ok count of a gate file … The fast suite is 1..2435."

**Evidence:** commit d4f0ae69 body

---

## Claim 18: A14: "`--failed`'s file pick reads `run_log_results`, `scripts/run-tests.sh:466-467`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file pick (block :465-480 read). It does not cover bats' own `--filter-status failed` reading of the log on disk.

`:466` "# run_log_results lines are …", `:467` `failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"`, where `$results` was set at :314.

**Evidence:** `scripts/run-tests.sh:314,465-480`

---

## Claim 19: A15: "`run_log_field` / `run_log_files`, `scripts/lib/run-log.sh:65-66`; no other `sed '1,2d'` or `s/^expected=` in `scripts/`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:36`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `scripts/`. It does not cover `test/`, which the claim does not name.

`:65` `run_log_field() { sed -n "s/^$2=//p" "$1"; }` and `:66` `run_log_files() { sed '1,2d' "$1"; }`. `rg -n "sed '1,2d'|s/\^expected=" scripts/` matches only `scripts/lib/run-log.sh:66`.

**Evidence:** `scripts/lib/run-log.sh:62-66`

---

## Claim 20: A16, A21: "guide `guides/test-hermeticity.md:144` (pipe into `tail` only; report and `--resume` named)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the guide line. It does not cover the other A16 and A21 items (encoder example, exit lists, the report's no-log message), which the row does not cite and which pass-1 Claims 11, 13b and 24 read.

`:144`: "a pipe into `tail` shows nothing until it ends … `scripts/test-run-report.sh` reports the results so far … and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result."

**Evidence:** `guides/test-hermeticity.md:144`

---

## Claim 21: A17: "`scripts/test-run-report.sh:138`, `:140` ("under the same wrapper")"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two Next lines that name `--resume`. It does not cover the runner's own messages.

`:138` ends "Then scripts/run-tests.sh --resume, under the same wrapper as the run." `:140`: "(under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume)".

**Evidence:** `scripts/test-run-report.sh:136-147`

---

## Claim 22: A18: "`scripts/lib/run-log.sh:78-79`" (unresolved before partial)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the order of the two tests in `run_log_verdict` (:75-81 read). It does not cover callers' order of acting.

The `unresolved` test is at :78 and the `partial` test (`elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial`) at :79, so an unresolved and short log yields `unresolved`.

**Evidence:** `scripts/lib/run-log.sh:75-81`

---

## Claim 23: A19: "`scripts/test-run-report.sh:77`, `:140`" (setup_file cause)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the label and Next text. It does not establish that a resume never fills a failed setup_file's tests (pass-1 Claim 13c, executed).

`:77` `verdict="stopped before its end, or a setup_file failed"`. `:140`: "If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it."

**Evidence:** `scripts/test-run-report.sh:75-78,140`

---

## Claim 24: A20: "`RUN_LOG_COUNT_RE`, `scripts/lib/run-log.sh:74`, used at `:79` and `scripts/test-run-report.sh:76`, `:83`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers definition and the three uses. It does not establish that no other arithmetic on `expected` exists (the security p1 endorsement claims that; not verdicted here).

`:74` `RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'`, used at :79. The report uses it as `[[ "$expected" =~ $RUN_LOG_COUNT_RE && "$recorded" -eq "$expected" ]]` (:76) and `[[ "$expected" =~ $RUN_LOG_COUNT_RE ]] && line+=", $((expected - recorded))…"` (:83).

**Evidence:** `scripts/lib/run-log.sh:74,79`, `scripts/test-run-report.sh:76,83`

---

## Claim 25: A22: "every `run_log_field` caller passes a literal (`expected`, `prev-log`); comment `scripts/lib/run-log.sh:63-64`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:42`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers all callers in `scripts/` and `test/`. It does not cover callers in other repos.

`rg 'run_log_field ' scripts test` finds four callers: `scripts/run-tests.sh:296-297` and `scripts/test-run-report.sh:42-43`, each `run_log_field "$LAST_RUN" expected` or `… prev-log`. The comment at `:63-64` says "<key> is a literal (it is put in a sed script)."

**Evidence:** `scripts/run-tests.sh:296-297`, `scripts/test-run-report.sh:42-43`, `scripts/lib/run-log.sh:62-65`

---

## Claim 26: A23: "`scripts/run-tests.sh:43`, `:97`, `:282`, `:285`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four texts against A23 (`--resume` and the report also affected by unwritable `.bats/`). It does not cover runtime behavior.

`:43` "or .bats/ unwritable" in `--resume`'s exit-1 list. `:96-97` "and --failed and --resume exit 1". `:282` `echo "ERROR: $mode_flag: cannot write the run log …"` (under `elif [[ "$failed_only" == true || "$resume" == true ]]`, :281). `:285` "(--failed, --resume and test-run-report.sh will not see this run)".

**Evidence:** `scripts/run-tests.sh:39-47,92-97,273-286`

---

## Claim 27: A24: "`scripts/run-tests.sh:88-90`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment wording against A24. It does not establish the runner's handling of an unresolved `failed` line (see Claim 37, the new A1).

`:88-90`: "An unresolved "missed" line may hide a failure, so --failed and --resume refuse that log (run_log_verdict); an unresolved "failed" line was a pass."

**Evidence:** `scripts/run-tests.sh:84-90`

---

## Claim 28: "The rubric's parser now reads all 28 rows as fixed (… every row `fixed`, `runs ok 3, 3, 3, 3, 3`)."

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `rubric_parse` output on HEAD's file. It does not establish the cycle digest's downstream handling.

X1: 28 `row` lines (R1-R4, A1-A24), all `fixed`, then `runs	ok	3, 3, 3, 3, 3`, with no `bad` line.

**Evidence:** `$R/parse-head.txt`

---

## Claim 29: "Test baseline … `scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, exit 0, 48 tests, 0 not ok." (also :66 "exit 0, 48 ok")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a rerun at HEAD f70d17e1, whose scripts and tests equal 92e1dc6c's. It does not reproduce the author's own run.

X3: exit 0. `tests.out` holds `1..48`, 48 `^ok` lines and 0 `^not ok` lines, the last being `ok 48 the real tree: every report-reading suite is tagged …`.

**Evidence:** `$R/tests.out`, `$R/test-ts.txt`

---

## Claim 30: "`rubric-check.sh`'s `cells` turns `\|` into `/` before splitting" (`scripts/lib/rubric-check.sh:115`), so the escaped row keeps 9 cells

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52,77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `cells` and its effect on row A11. It does not cover other Markdown consumers.

`scripts/lib/rubric-check.sh:115`: `sub cells { my $l = shift; $l =~ s/\\\|/\//g; $l =~ s/^\s*\|//; $l =~ s/\|\s*$//; return map { … } split(/\|/, $l, -1); }`. X1 on HEAD's file lists `row amber A11 fixed ✅ Fixed (d4f0ae69)` and no `bad` line, where X2 on main gave `bad 37 … 11 cells`.

**Evidence:** `scripts/lib/rubric-check.sh:115`, `$R/parse-head.txt`, `$R/parse-main.txt`

---

## Claim 31: "… and renders the same in GitHub Markdown"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers GFM's table rule that an escaped pipe, including one inside a code span in a cell, is a literal `|`. It does not establish a live GitHub render (no network). Medium confidence because the claim rests on the GFM spec, not a render.

Paraphrased, no quote available because the source is the GFM spec's tables extension, not a repo file. Under that rule `` `\|\| true` `` in a cell renders as the code span `|| true`. Unescaped, it would split the cell, which is the defect being fixed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`

---

## Claim 32: "No verdict or claim changed; a dated correction line sits under the rubric." (and 8289e352: "Escaped as `\|\| true`; no verdict or claim changed. Correction noted under the rubric.")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`; `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37,135`; commit 8289e352
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the whole diff of that rubric on the branch. It does not cover other files.

`git diff main...HEAD -- <rubric>` has 4 changed lines: the A11 row (`-`/`+`), a blank line and the correction. With `\|` mapped back to `|`, main's and HEAD's line 37 are byte-identical (`diff` exit 0). Line 135 reads: "Correction 2026-12-09 (post-hoc review, branch `review/post-hoc-test-run-resume`): row A11's `|| true` escaped as `\|\| true`, so the row has the 9 cells of its header (the gate read 11). No verdict or claim changed."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37,134-135`

---

## Claim 33: "Fact-check k=1 (33 claims: 30 Verified, …; 1 Mostly accurate; 2 Unverifiable, both host results)" (and f70d17e1: "k=1 fact-check (33 claims, 0 Incorrect)")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Incorrect-class:** n/a (Mostly accurate; record only, no behavioural code)
**Scope:** Covers the counts against the pass-1 report's header and its verdict blocks. "0 Incorrect", "1 Mostly accurate (13a)" and "2 Unverifiable, both host results" (27a confined-run duration, 29 Q-429 host tallies) hold. Only the totals are off.

The numbers copy the pass-1 header (`**Total claims checked:** 33`, `**Summary:** 30 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable`, `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:8-9`). That report's body has 35 `**Verdict:**` blocks: Claims 1-32, with 13 split into 13a/13b/13c and 27 into 27a/27b. Of those, 32 are Verified, 1 Mostly accurate and 2 Unverifiable. The precise version is "35 verdicted claims (32 numbered): 32 Verified, 1 Mostly accurate, 2 Unverifiable, 0 Incorrect", or "33" with a note that it does not count split sub-claims consistently.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:8-9,30-579`

---

## Claim 34: "all five critics (security, performance, api-consistency, architecture, tech-debt-triage)" (f70d17e1: "five critics")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the presence of five critic reports on the branch. It does not assess their contents.

Paraphrased, no quote available because the claim is about which files exist. `git diff --name-only main...HEAD` lists `api-consistency-review-…-p1.md`, `architecture-review-…-p1.md`, `performance-review-…-p1.md`, `security-review-…-p1.md` and `tech-debt-triage-review-…-p1.md`, besides the fact-check report.

**Evidence:** `docs/reviews/*-2026-12-09-post-hoc-test-run-resume-p1.md`

---

## Claim 35: "Red: none. Nothing to fix, so no code or test changed on this branch." (f70d17e1: "no code changed"; :66 "No test or script changed")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:58,66,70`; commit f70d17e1 body
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the branch diff. It does not establish that the review found everything.

Paraphrased, no quote available because the claim is about the diff's file list. All nine changed paths are under `docs/` (`git diff --stat main...HEAD`), and `git log main..HEAD -- scripts test guides` is empty. The new rubric's red table holds only `| — | None | … |` (`docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:14`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:10-14`

---

## Claim 36: Green: "16 rows (help wording, banners, a path join with no basename check that only a hand edit reaches, unpinned bats version, `run-tests.sh` past 500 lines, the report at 4.87 s against C17's 2.4 s)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count and the named examples against the rubric. It does not cover each row's own accuracy (Claims 40-46).

The rubric's Consider table has rows C1-C16 (`docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31-46`). The named examples are C1/C2 (help), C3 (banners), C10 (path join), C8 (bats unpinned), C13 (500 lines) and C16 (4.87 s).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31-46`

---

## Claim 37: A1 amber: "the `--resume` help (`scripts/run-tests.sh:39-40`) says it runs only tests with no result; a test whose only line is an unresolved `status-filtered failed` line is counted as a pass yet re-run by bats" (rubric: "bats' `missed` filter ignores other filters' lines (`bats-exec-suite:250`)")

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:60`; `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the help text, bats' filter code and the runner's count. The re-run itself was executed by pass-1 (E6) and is not re-run here. It does not establish reachability beyond "a log of the chain deleted by hand".

`scripts/run-tests.sh:39-40`: "run only the tests of its files its log holds no result for (bats --filter-status missed)". `/usr/libexec/bats-core/bats-exec-suite:250`: `"status-filtered "*) # ignore other status-filtered lines`. The `missed` filter is `! bats_binary_search "$1" "failed_tests" && ! bats_binary_search "$1" "passed_tests"` (:216-218). So a test whose only line is a `status-filtered failed` line is in neither list and runs. The report counts that state as passed: `passed="$(count_state '^(passed|status-filtered failed)$')"` (`scripts/test-run-report.sh:69`). The runner counts it as recorded (`scripts/run-tests.sh:316-317`).

**Evidence:** `scripts/run-tests.sh:39-40,316-317`, `scripts/test-run-report.sh:69`, `/usr/libexec/bats-core/bats-exec-suite:205-251`

---

## Claim 38: A2 amber locations: "`GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) matches all of `^scripts/lib/` … refused self-merge (`floor()`, `FLOOR_WHY=gate`) … (Q-432's text was rewritten for it, `docs/working/cycles/cycle-2026-12-09.md:9`)"; "`run-log.sh`, which no gate uses"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`; `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:61`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the regex, the floor branch, the cycle note and `run-log.sh`'s sourcers. It does not establish the image check's internals beyond the cycle note. The "three other libraries" count is Claim 39.

`scripts/lib/dev-cycle-read.sh:1063`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`. Inside `floor() {` (:1090): `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (:1095). `docs/working/cycles/cycle-2026-12-09.md:9`: "gate code still differs from main f1def267 (`scripts/lib/run-log.sh` among the changes): Q-432 rewritten for M f1def267." `rg run-log.sh` over `scripts/*.sh scripts/lib skills/dev-cycle hooks` finds only `scripts/test-run-report.sh` and `scripts/run-tests.sh`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1063,1090-1095`, `docs/working/cycles/cycle-2026-12-09.md:9`

---

## Claim 39: "`log-format.sh`, `md-utils.sh` and `skill-paths.sh` already have the same mismatch." (research: "Three other libraries already share the mismatch.")

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`; `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:61`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Incorrect-class:** n/a (Mostly accurate; doc/record only, no behavioural code)
**Scope:** Covers which `scripts/lib/` files are sourced by a GATE_CODE script (`build-loop`, `d6`, `dev-cycle`, `questions`, or another lib they use). It does not decide whether `scripts/board.sh` counts as gate code, which affects how many more libraries share the mismatch.

The three named libraries are each sourced only by non-gate scripts: `log-format.sh` and `md-utils.sh` by `scripts/health-check.sh`, and `skill-paths.sh` by `scripts/skill-usage-report.sh`, `scripts/health-check.sh` and `hooks/log-usage.sh`. The conclusion holds (`run-log.sh` is not the only one). The count of three is low, though. `scripts/lib/preflight.sh` is sourced only by `scripts/skill-usage-report.sh:17` (`source "$SCRIPT_DIR/lib/preflight.sh"`), so it has the same mismatch. The four `board-*` libraries are reached only from `scripts/board.sh`, which GATE_CODE's script list does not name. That makes four by the narrow count (eight if board.sh is not gate code). Search paraphrased, no quote available because it is a grep over `scripts/*.sh scripts/lib skills/dev-cycle hooks` per library and lists absences. The architecture p1 report names the same three (`architecture-review-…-p1.md:59`).

**Evidence:** `scripts/skill-usage-report.sh:16-17`, `scripts/health-check.sh`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 40: C1: "`--failed`'s per-flag help (`scripts/run-tests.sh:35-38`) does not list its new exit 1 for an unresolved log; `--resume`'s does, and "Resumed logs" states the rule."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the help text. It does not cover the runtime message (:320).

`:35-36`: "Exits 1 when no run is recorded or the last run's log does not hold a result for every test it selected", which does not mention unresolved. `:42-43` (`--resume`): "a lost earlier result (see "Resumed logs")". `:88-89`: "--failed and --resume refuse that log".

**Evidence:** `scripts/run-tests.sh:29-47,84-90`

---

## Claim 41: C3: "`--resume` prints two `===` banners (`scripts/run-tests.sh:352`, `:489-490`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two echo sites on the resume path. It does not cover the NOT RUN banner (:454), which prints only when suites are gated.

`:352` `echo "=== Resuming $last_log: $recorded of ${expected:-?} tests recorded; running the rest ==="`. `:489-490` `elif [[ "$resume" == true ]]; then echo "=== Running the rest of the last run ==="`. Other modes reach only :488 or :492.

**Evidence:** `scripts/run-tests.sh:352,482-493`

---

## Claim 42: C4: "The report's bad-argument message is only "Usage: $0" (`scripts/test-run-report.sh:31`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the report. It does not check the sibling scripts' messages.

`:31` `*) echo "Usage: $0" >&2; exit 2 ;;`

**Evidence:** `scripts/test-run-report.sh:28-32`

---

## Claim 43: C9: fixture copies at "`test/scripts/run-tests.bats:19-20`, `test/skills/eval-helpers-gating.bats:13-15`"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited lines. It does not re-check "a missed copy fails loudly".

`test/scripts/run-tests.bats:19-20`: `cp "$REPO_ROOT/scripts/run-tests.sh" "$REPO_ROOT/scripts/test-run-report.sh" "$T/scripts/"` and `cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"`. `test/skills/eval-helpers-gating.bats:13-15`: `mkdir -p "$T/scripts/lib"`, `cp … run-tests.sh`, `cp … run-log.sh`.

**Evidence:** `test/scripts/run-tests.bats:16-22`, `test/skills/eval-helpers-gating.bats:10-16`

---

## Claim 44: C10: "`prev-log=` from `.bats/last-run` is joined to the log dir with no basename check"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the joins in both scripts. It does not establish the claimed worst case (security p1 F1).

`prev_log="$(run_log_field "$LAST_RUN" prev-log)"` (`scripts/run-tests.sh:297`) is used as `"$RUN_LOG_DIR/$prev_log"` (:304, :308, :314) with no check that it is a basename. The report does the same (`scripts/test-run-report.sh:43,64`).

**Evidence:** `scripts/run-tests.sh:296-314`, `scripts/test-run-report.sh:43,64`

---

## Claim 45: C12: "Recorded and unresolved counts are computed in three places (`run-log.sh:76-78`, `run-tests.sh:316-318`, `test-run-report.sh:67-71`)."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three sites. It does not assess whether they agree in every case.

`run-log.sh:77` `n="$(wc -l <<< "$1")"` and :78 `grep -q $'^status-filtered missed\t'`. `run-tests.sh:317` `recorded="$(wc -l <<< "$results")"` and :318 `unresolved="$(grep -c $'^status-filtered missed\t' …)"`. `test-run-report.sh:68` `recorded="$(wc -l <<< "$results")"` and :71 `unresolved="$(count_state '^status-filtered missed$')"`.

**Evidence:** `scripts/lib/run-log.sh:76-78`, `scripts/run-tests.sh:316-318`, `scripts/test-run-report.sh:66-71`

---

## Claim 46: C13: "`scripts/run-tests.sh` grew from 453 to 538 lines, past the 500 at which constraint S8 lists files that must not grow; it is not on that list."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers line counts at f975ba97cb2c^1 and HEAD and S8's list. It does not cover the ~400-line cap S8 also names.

X4: `538 scripts/run-tests.sh` at HEAD and `453` at `f975ba97cb2c^1`. `docs/constraints.md:22`: "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)", which does not include run-tests.sh.

**Evidence:** `$R/gitchecks.txt`, `docs/constraints.md:22`

---

## Claim 47: C16: "The report measured 4.87 s … not C17's 2.4 s; bounded near 6 s by the file count."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with the performance p1 report and C17 of 2026-12-08. It does not re-measure the timing.

Performance p1: "| scripts/test-run-report.sh end to end | 4.87 s |" (:23), and "the report measured 4.87 s here, not 2.4 s, and is bounded at about 6 s" (:63). The 2026-12-08 rubric's C17 says "The report takes about 2.4 s" (`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:74`).

**Evidence:** `docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:23,40,63`

---

## Claim 48: Confirmed Good 1: "Fact-check Claims 9, 11 (executed): … string-identical to `bats-preprocess`; encoder output identical on 8 names in 2 locales; Claim 10: `run_log_count` equals `bats --count` on all 138 repo files"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers faithful citation of the pass-1 report. It does not re-execute E2 or E7.

Pass-1 report: "`TEST_RE identical`, `COMMENT_RE identical`" (:168). "E2 ran both functions on 8 names in 2 locales: all `same`" (:200). "E7: for each of 138 files, `run_log_count` equalled `bats --count`: `files=138 mismatches=0`" (:184).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:158-200`

---

## Claim 49: Confirmed Good 2: "`fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:306`)", E5

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:70`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted line and the trap/chmod path (:302-312 read). It does not re-execute E5.

`scripts/run-tests.sh:306` is exactly that line. It is followed by `trap 'rm -f -- "$fold_tmp"' EXIT` (:307) and `chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"` (:309). The pass-1 E5 row is "fold failure and fold success, temp file and mode" (p1 :24).

**Evidence:** `scripts/run-tests.sh:302-312`, `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:24`

---

## Claim 50: Confirmed Good 3 and note: "Fact-check Claims 25, 31 (executed, E3, E4) …"; "Endorsements routed by security (3) and performance (4)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:71,73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers citation and counts. It does not verify the endorsements themselves.

Pass-1 E3 ran "leaf kill, report while running, TERM to bats alone, TERM to the group", and E4 ran "SIGINT to the run's group" (p1 :22-23). Claim 25's evidence cites probe2 and probe3 (p1 :459). The security p1 "## Endorsement Claims" section (:104) holds three `**Claim:**` entries. The performance p1 "## Endorsements" section (:42-47) holds four bullets.

**Evidence:** `docs/reviews/security-review-2026-12-09-post-hoc-test-run-resume-p1.md:104-125`, `docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:42-47`

---

## Claim 51: Rubric header: "Commit: 8289e352", "Fact-check runs: 1", "0 red, 2 amber, both with a revisit trigger"; f70d17e1: "No red; two ambers recorded with revisit triggers (A1 --resume help wording, A2 run-log.sh counted as gate code by the scripts/lib/ prefix)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:1-6`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers header fields, the parser's reading and the author notes. It does not judge whether the triggers qualify under rubric.md.

X1 on the new rubric: `row amber A1 closed Acknowledged`, `row amber A2 closed Acknowledged`, `runs ok 1`, exit 0. Both author notes contain "Revisit trigger:" (:22, :23). The red table is "None" (:14). 8289e352 is the A11 commit, the reviewed state the research doc names (:56).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:1-23`, `$R/parse-head.txt`

---

## Claim 52: "Failure-pattern grep: FP-102 — … matched only on the word "resume"; it is unrelated to the test runner's `--resume`." Also "Failure-pattern skip: no fix(...) commit on this branch"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:72,82-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a grep of `docs/failure-patterns.md` for resume/run-log/run-tests and the branch's commit subjects. It does not compare FP-102's cause class against this merge beyond its subject.

X4: the grep returns only `244:- **FP-102** 2026-08-18 symptom:resume-predicate-banks-errored-cell-or-repays-successful-one … ref:a04ef57`. a04ef57 touches `runs/review-arms/crb-pipeline/run-host.sh` and `scripts/crb-*.py` ("Resume predicate, rewritten against evidence …"), a different harness. The branch's subjects are `docs(reviews): …` (f70d17e1, 8289e352), with no `fix(`.

**Evidence:** `docs/failure-patterns.md:244`, `$R/gitchecks.txt`, commit a04ef57

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 33** (`docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`, commit f70d17e1 body): "33 claims: 30 Verified" copies the pass-1 header, but that report has 35 verdict blocks (13a/b/c, 27a/b), 32 of them Verified. 0 Incorrect, 1 MA and 2 U hold. Record only.
- **Claim 39** (`docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`, research `:61`): "three other libraries" leaves out `scripts/lib/preflight.sh`, which only `scripts/skill-usage-report.sh` sources, and the `board-*` libraries reached only via `scripts/board.sh`. That makes at least four. Doc only.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the branch's research doc, rubric changes and commit bodies is verdicted with evidence, in the code-fact-check schema, saved to the report path above.
- Answered: 52 claims verdicted: 50 Verified, 2 Mostly accurate, 0 Incorrect, 0 Stale, 0 Unverifiable. Every research-table file:line points at the fix its 2026-12-08 row asked for, with no line off by more than one. The five files are unchanged since the merge. The A11 escape takes the row from 11 cells to 9 and changes no text. The touched-suite run passes (exit 0, 1..48, 0 not ok). FP-102 is unrelated.
- Out of scope: the contents of the `*-p1.md` reports (used as sources only); a live GitHub render of the escaped cell (no network); re-executing pass-1 probes E2-E7.
- Escalate: none. Both Mostly accurate items are doc/record wording, with no behavioural code involved.
