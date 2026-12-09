Commit: f70d17e1

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-09-post-hoc-review-test-run-resume, branch review/post-hoc-test-run-resume, HEAD f70d17e1)
**Scope:** `git diff main...HEAD` (docs only): the research doc `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md`, the A11 change and correction line in `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`, the new rubric `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md`, and the bodies of 8289e352 and f70d17e1. Replicate r2 of 3 (k=3, final confirming pass). The `*-p1.md` agent reports are sources, not verdicted.
**Checked:** 2026-12-09
**Total claims checked:** 34
**Summary:** 32 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read first. Claim 28 resembles the logged count-copy patterns (e.g. "the fast suite (2481 ok, --jobs 8)" claimed in commit f4f3fe78, first seen 2026-12-08): a count repeated from a header without recounting. No claim is a fabricated symbol.

## Execution provenance

All commands ran in `/workspace/.worktrees/wt-2026-12-09-post-hoc-review-test-run-resume`; captured output in the scratch dir `S=/tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/final-r2` (the brief limits writes under /workspace to this report, so logs were not copied into `docs/reviews/execution-logs/`).

| ID | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| X1 | `timeout 60 bash -c 'source scripts/lib/rubric-check.sh && rubric_parse "$1"' _ docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` | 0 | 2026-12-09 09:35:57 | `$S/parse-code-review-rubric-2026-12-08-feat-test-run-resume.md.txt` |
| X2 | same on `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md` | 0 | 09:35:57 | `$S/parse-code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md.txt` |
| X3 | same on `git show main:docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` (pre-fix copy, `$S/old-rubric.md`) | 0 | 09:35:57 | `$S/parse-old.txt` |
| X4 | `timeout 900 scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` (second attempt; the first, 09:36:19, exited 1 with "another run-tests.sh run is in progress in this checkout": a sibling replicate held the worktree's lock; `$S/tests.out`) | 0 | 09:36:41-09:36:52 | `$S/tests2.out`, `$S/tests2.rc` |
| X5 | `git log --oneline f975ba97cb2c..main -- scripts/lib/run-log.sh scripts/run-tests.sh scripts/test-run-report.sh test/scripts/run-tests.bats guides/test-hermeticity.md` (main = b8e474a9) and the same range to 92e1dc6c | 0, empty | 09:35 | inline (empty output) |

No probe process remains (`ps` shows no `run-tests.sh` or `bats-exec` after X4).

---

## Claim 1: "row A11 ... escaped as `\|\| true`, so the row has the 9 cells of its header"

**Location:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the gate parser's cell count for row A11 after the edit; does not establish how other Markdown renderers split the row (see Claim 27).

The row now reads `... runs the command under \`run\` or \`\|\| true\`, is recorded as **passed** ...` (`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`). X1 lists `row	amber	A11	fixed	✅ Fixed (d4f0ae69)	-` with no `bad` line; X3 on the pre-fix copy prints `bad	37	row A11 has 11 cells where its header has 9`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`, `scripts/lib/rubric-check.sh:115`, X1, X3

---

## Claim 2: "No verdict or claim changed."

**Location:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:135`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole diff of this file on the branch; does not establish that the rubric's original verdicts were right.

`git diff main...HEAD` on the file changes exactly one row, replacing `` `|| true` `` with `` `\|\| true` `` and leaving every other character of A11 identical, plus appends the blank line and the `Correction 2026-12-09 ...` line (diff hunk `@@ -34,7 +34,7 @@` and `@@ -131,3 +131,5 @@`). The parsed status for A11 is unchanged (`✅ Fixed (d4f0ae69)`, X1).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37,134-135`

---

## Claim 3: "(the gate read 11)"

**Location:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rubric_parse` on the pre-fix file; does not establish which gate caller (digest) first surfaced it.

X3 on the main copy: `bad	37	row A11 has 11 cells where its header has 9`; A11 is absent from its `row` lines.

**Evidence:** `$S/parse-old.txt` (X3)

---

## Claim 4: A1 row — the `--resume` help says "only the tests of its files its log holds no result for"; an unresolved `status-filtered failed` line counts as a result (a pass) for runner and report, but bats' `missed` filter ignores other filters' lines (`bats-exec-suite:250`)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited help text, the runner's and report's counting, and the cited bats line; does not re-run the E6 end-to-end probe (relied on pass-1 report Claim 13a, which executed it).

Help: `#   --resume  Finish a stopped run: run only the tests of its files its log` / `#             holds no result for (bats --filter-status missed).` (`scripts/run-tests.sh:39-40`). Runner counts every results line: `[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"` (`scripts/run-tests.sh:317`). Report counts it as passed: `passed="$(count_state '^(passed|status-filtered failed)$')"` (`scripts/test-run-report.sh:69`). bats: `"status-filtered "*) # ignore other status-filtered lines` (`/usr/libexec/bats-core/bats-exec-suite:250`, bats 1.8.2).

**Evidence:** `scripts/run-tests.sh:39-40,314-318`, `scripts/test-run-report.sh:64-71`, `/usr/libexec/bats-core/bats-exec-suite:248-252`, `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:222-235`

---

## Claim 5: A2 row — "`GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) matches all of `^scripts/lib/` ... refused self-merge (`floor()`, `FLOOR_WHY=gate`) and the image check counts it as gate drift (... `docs/working/cycles/cycle-2026-12-09.md:9`). `log-format.sh`, `md-utils.sh` and `skill-paths.sh` already have the same mismatch."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the regex, the floor branch, the cycle record line and who sources the four libraries; does not trace the image-check code path itself (relies on the cycle record) and does not establish that `health-check.sh` is outside every gate.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1063`); `floor() {` at `:1090` with `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`:1095`). Cycle record: "gate code still differs from main f1def267 (`scripts/lib/run-log.sh` among the changes): Q-432 rewritten for M f1def267." (`docs/working/cycles/cycle-2026-12-09.md:9`). `run-log.sh` is sourced only by `scripts/run-tests.sh` and `scripts/test-run-report.sh`; `log-format.sh` and `md-utils.sh` only by `scripts/health-check.sh`, `skill-paths.sh` by `scripts/health-check.sh`, `scripts/skill-usage-report.sh`, `hooks/log-usage.sh` (paraphrased — no quote available because the claim is an absence across the tree, from `rg -l` over scripts/, skills/, hooks/); none of the GATE_CODE scripts appear.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063,1090-1095`, `docs/working/cycles/cycle-2026-12-09.md:9`

---

## Claim 6: C1 row — "`--failed`'s per-flag help (`scripts/run-tests.sh:35-38`) does not list its new exit 1 for an unresolved log; `--resume`'s does"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two help blocks and the runner's unresolved exit; does not establish other help omissions.

`--failed`: "Exits 1 when no run is recorded or the last run's log does not hold a result for every test it selected" (`scripts/run-tests.sh:35-37`); `--resume`: "a lost earlier result (see "Resumed logs")" (`:43`); both exit on `if [[ "$verdict" == unresolved ]]; then ... exit 1` (`:319-322`).

**Evidence:** `scripts/run-tests.sh:35-45,319-322`

---

## Claim 7: C3 row — "`--resume` prints two `===` banners (`scripts/run-tests.sh:352`, `:489-490`); other modes print one"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `===` echo sites; does not count the NOT RUN banner (`:454`), which any mode can add.

`echo "=== Resuming $last_log: ..."` (`:352`) and `echo "=== Running the rest of the last run ==="` (`:490`); `--failed` and plain runs reach only `:488` or `:492`.

**Evidence:** `scripts/run-tests.sh:352,454,488-492`

---

## Claim 8: C4 row — "The report's bad-argument message is only "Usage: $0" (`scripts/test-run-report.sh:31`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the report's message; does not establish the sibling-scripts comparison.

`*) echo "Usage: $0" >&2; exit 2 ;;` (`scripts/test-run-report.sh:31`).

**Evidence:** `scripts/test-run-report.sh:28-32`

---

## Claim 9: C5 row — "`.bats/last-run` reads its header by key but its file list by position (`sed '1,2d'`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two readers; does not establish the writer's line order beyond the comment.

`run_log_field() { sed -n "s/^$2=//p" "$1"; }` and `run_log_files() { sed '1,2d' "$1"; }` (`scripts/lib/run-log.sh:65-66`).

**Evidence:** `scripts/lib/run-log.sh:62-66`

---

## Claim 10: C9 row — fixtures copy sourced files at `test/scripts/run-tests.bats:19-20`, `test/skills/eval-helpers-gating.bats:13-15`

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited lines; does not establish "a missed copy fails loudly".

`cp "$REPO_ROOT/scripts/run-tests.sh" "$REPO_ROOT/scripts/test-run-report.sh" "$T/scripts/"` / `cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"` (`test/scripts/run-tests.bats:19-20`); `mkdir -p "$T/scripts/lib"` / `cp ... run-tests.sh` / `cp ... run-log.sh` (`test/skills/eval-helpers-gating.bats:13-15`).

**Evidence:** `test/scripts/run-tests.bats:17-22`, `test/skills/eval-helpers-gating.bats:11-16`

---

## Claim 11: C12 row — counts computed in three places (`run-log.sh:76-78`, `run-tests.sh:316-318`, `test-run-report.sh:67-71`)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three cited ranges; does not establish they disagree anywhere.

`[[ -n "$1" ]] && n="$(wc -l <<< "$1")"` / `grep -q $'^status-filtered missed\t'` (`scripts/lib/run-log.sh:77-78`); `recorded="$(wc -l <<< "$results")"` / `unresolved="$(grep -c $'^status-filtered missed\t' ...` (`scripts/run-tests.sh:317-318`); `recorded="$(wc -l <<< "$results")"` ... `unresolved="$(count_state '^status-filtered missed$')"` (`scripts/test-run-report.sh:68-71`).

**Evidence:** `scripts/lib/run-log.sh:75-81`, `scripts/run-tests.sh:314-318`, `scripts/test-run-report.sh:66-71`

---

## Claim 12: C13 row — "`scripts/run-tests.sh` grew from 453 to 538 lines, past the 500 at which constraint S8 lists files that must not grow; it is not on that list."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the line counts and S8's named list; does not address S8's separate "~400-line cap", which the file already exceeded at 453.

`git show f975ba97cb2c^1:scripts/run-tests.sh | wc -l` → `453`; at `f975ba97cb2c` → `538` (run 09:36, inline). S8: "under the ~400-line cap (log row 62), no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)" (`docs/constraints.md:22`).

**Evidence:** `docs/constraints.md:22`, `scripts/run-tests.sh` (538 lines)

---

## Claim 13: C16 row — report measured 4.87 s, not C17's 2.4 s; bounded near 6 s

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:46`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with the performance pass-1 record and C17's text; does not re-measure.

"| scripts/test-run-report.sh end to end | 4.87 s |" and "bounded at about 6 s" (`docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:23,63`); C17: "The report takes about 2.4 s." (`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:74`).

**Evidence:** `docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:23,40,57,63`

---

## Claim 14: Confirmed Good rows (patterns string-identical; encoder same on 8 names in 2 locales; `run_log_count` equals `bats --count` on all 138 files; `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` at `scripts/run-tests.sh:306`; stop advice Claims 25, 31)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:69-71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pass-1 fact-check record and the quoted code line; does not re-execute E2-E7.

Pass-1 report: "E2 sourced both and compared the expanded strings: `TEST_RE identical`, `COMMENT_RE identical`", "E7: for each of 138 files, `run_log_count` equalled `bats --count`: `files=138 mismatches=0`", "E2 ran both functions on 8 names in 2 locales: all `same`" (`docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:168,184,200` region); Claims 17, 25, 31 Verified. Code: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:306`).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:158-205,319-334,447-462,559-574`, `scripts/run-tests.sh:302-312`

---

## Claim 15: "Endorsements routed by security (3) and performance (4) are pending execution verification"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts; does not verdict the endorsements.

Security "## Endorsement Claims" holds three `- **Claim:**` bullets; performance "## Endorsements" holds four bullets (`docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:44-47`).

**Evidence:** `docs/reviews/security-review-2026-12-09-post-hoc-test-run-resume-p1.md:104-130`, `docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md:42-47`

---

## Claim 16: New rubric header and status — "Fact-check runs: 1", "0 red, 2 amber, both with a revisit trigger"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:2,6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser's reading of the rubric; does not judge whether the revisit triggers qualify.

X2: `row	amber	A1	closed	Acknowledged	-`, `row	amber	A2	closed	Acknowledged	-`, `runs	ok	1`; no red rows, no `bad` lines.

**Evidence:** `$S/parse-code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md.txt` (X2)

---

## Claim 17: "The three files reviewed are unchanged on main since the merge (`git log f975ba97cb2c..92e1dc6c -- ...` prints nothing)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:11`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five listed paths to 92e1dc6c and to current main b8e474a9; does not cover `scripts/lib/rubric-check.sh` or `dev-cycle-read.sh`.

X5 printed nothing for both ranges. The branch's merge-base is `92e1dc6c`.

**Evidence:** X5 (inline, empty output)

---

## Claim 18: Table rows R1-R4 (test-run-report.sh:138; run_log_decode absent, run-log.sh:92-117, report:122-133; run-log.sh:30-34 FILENAME; run_log_verdict :75-81 used at report:74 and run-tests.sh:315; kill_hung_run 537-540)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:19-22`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each cited line holds the stated fix for the 2026-12-08 row text; does not re-execute the original defects.

R1: "To stop the run, TERM its process group: kill -TERM -- -<pgid> ...; a TERM to the bats process alone leaves the run and its lock alive" (`scripts/test-run-report.sh:138`); "(a TERM to bats alone would leave the run and its lock)" (`test/scripts/run-tests.bats:540`). R2: `rg run_log_decode` finds nothing in scripts/test/guides; `run_log_encode()` at `scripts/lib/run-log.sh:96-117`, used `done < <(run_log_names "$f")` (`scripts/test-run-report.sh:129`). R3: `FILENAME == ARGV[1] {` (`scripts/lib/run-log.sh:34`). R4: `run_log_verdict() {` (`scripts/lib/run-log.sh:75`), `next="$(run_log_verdict "$results" "$expected")"` (`scripts/test-run-report.sh:74`), `verdict="$(run_log_verdict "$results" "$expected")"` (`scripts/run-tests.sh:315`).

**Evidence:** `scripts/test-run-report.sh:74,122-138`, `scripts/lib/run-log.sh:30-44,75-117`, `scripts/run-tests.sh:315`, `test/scripts/run-tests.bats:537-540`

---

## Claim 19: Table rows A1-A2 (run-tests.sh:342 `test_file_path`; run_log_results at run-log.sh:52-60, run-tests.sh:314, report:64)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:23-24`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines and `test_file_path`'s under-`test/` check; does not cover the symlinked-directory case the security endorsement left unverified.

`path="$(test_file_path "$file")" || {` ... `exit 1` (`scripts/run-tests.sh:342-345`); `test_file_path` resolves with `realpath -e` and requires `"$path" != "$(realpath -e -- "$TEST_DIR")"/*` to fail (`:236-237`). `results="$(run_log_results ...)"` at `scripts/run-tests.sh:314` and `scripts/test-run-report.sh:64`; `run_log_results() {` at `scripts/lib/run-log.sh:52`.

**Evidence:** `scripts/run-tests.sh:225-242,314,336-347`, `scripts/lib/run-log.sh:46-60`, `scripts/test-run-report.sh:64`

---

## Claim 20: Table rows A3-A7 (run-tests.sh:84-90 "none is pruned"; unresolved at run-log.sh:78, run-tests.sh:319-322; A4/A5 sentences gone; run-log.sh:10-13; :5-8, :19-21)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:25-28`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines and the absence greps; does not judge the new wording's accuracy (pass-1 Claims 1-3, 14 did).

"while no log of the chain is removed (none is pruned)" (`scripts/run-tests.sh:88`); `then echo unresolved` (`scripts/lib/run-log.sh:78`); runner exit at `scripts/run-tests.sh:319-322`. `rg 'changes no outcome|holds every test.s result' scripts` finds nothing (paraphrased — no quote available because the claim is an absence). "bats takes the first name of `ls -1r` in <dir>, whatever its suffix" (`scripts/lib/run-log.sh:10-11`); "or carried over from that log's own status-filtered lines" (`:7-8`); "replaced by that result, once per test" (`:20-21`).

**Evidence:** `scripts/run-tests.sh:84-90,319-322`, `scripts/lib/run-log.sh:5-21,78`

---

## Claim 21: Table rows A8-A10 ("About 5" gone, report header :14-16; exit 2 at :18-19; kill_hung_run "with <args>" at 537-540)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:29-31`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report's per-file-count claim A8 named; does not cover the runner's own header "(`bats --count`, which adds about 5 s to a full run)" (`scripts/run-tests.sh:69`), a separate single-count sentence that survives and that `rg 'About 5'` (case-sensitive) does not match.

`rg 'About 5' scripts guides` finds nothing. Report: "A file's total is counted from the file as it is now, as bats' preprocessor / finds tests, running no bats and no test code" (`scripts/test-run-report.sh:14-15`); "Exit status: 0 when ... 1 when / .bats/last-run is missing, 2 for a bad argument." (`:18-19`); "# kill_hung_run <args...>: ... start the runner in the background / # with <args>" (`test/scripts/run-tests.bats:537-538`).

**Evidence:** `scripts/test-run-report.sh:14-19`, `test/scripts/run-tests.bats:537-540`, `scripts/run-tests.sh:69`

---

## Claim 22: Table rows A11-A15 (report:138 "recording it as the test returns (usually failed)", same in Q-429; d4f0ae69 body "The fast suite is 1..2435"; run-log.sh:86-87; run-tests.sh:466-467; run-log.sh:65-66 and no other `sed '1,2d'` or `s/^expected=`)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:32-36`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines and greps; the d4f0ae69 quote spans a line break ("The fast suite / is 1..2435."), which is the same text.

"recording it as the test returns (usually failed)" (`scripts/test-run-report.sh:138`) and in Q-429 "recording it as the test returns (usually failed; check it in the report)" (`docs/working/questions.md:187`). `git log -1 --format=%B d4f0ae69`: "The fast suite / is 1..2435." RUN_LOG_TEST_RE ends `\{(.*)$'` and RUN_LOG_TEST_RE_COMMENT is defined (`scripts/lib/run-log.sh:86-87`). `failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` (`scripts/run-tests.sh:467`). `rg "sed '1,2d'|s/\^expected=" scripts` finds only `scripts/lib/run-log.sh:66`.

**Evidence:** `scripts/test-run-report.sh:138`, `docs/working/questions.md:187`, `scripts/lib/run-log.sh:65-66,86-87`, `scripts/run-tests.sh:465-467`

---

## Claim 23: Table rows A16-A24 (guide:144; report :138, :140; run-log.sh:78-79; report :77, :140; RUN_LOG_COUNT_RE :74 used :79, report :76, :83; run_log_field literal callers, comment :63-64; run-tests.sh :43, :97, :282, :285; :88-90)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:37-44`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each cited line; does not re-check every sub-item A16/A21 listed (encoder example, empty-log wording) beyond the cited guide line.

Guide: "a pipe into `tail` shows nothing until it ends ... `scripts/test-run-report.sh` reports ... `scripts/run-tests.sh --resume` (under the same wrapper)" (`guides/test-hermeticity.md:144`). "Then scripts/run-tests.sh --resume, under the same wrapper as the run." (`scripts/test-run-report.sh:138`), "(under the same wrapper as the run, ...)" (`:140`). Order: unresolved at `scripts/lib/run-log.sh:78` before partial at `:79`. `verdict="stopped before its end, or a setup_file failed"` (`scripts/test-run-report.sh:77`). `RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'` (`scripts/lib/run-log.sh:74`), used at `:79`, `scripts/test-run-report.sh:76,83`. Callers pass `expected` / `prev-log` only (`scripts/run-tests.sh:296-297`, `scripts/test-run-report.sh:42-43`); "<key> is a / literal (it is put in a sed script)" (`scripts/lib/run-log.sh:63-64`). "or .bats/ unwritable" (`scripts/run-tests.sh:43`), "and --failed and --resume exit 1" (`:97`), `ERROR: $mode_flag: cannot write the run log` (`:282`), "(--failed, --resume and test-run-report.sh will not see this run)" (`:285`), "An unresolved "missed" line may hide / a failure ... an / unresolved "failed" line was a pass" (`:88-90`).

**Evidence:** `guides/test-hermeticity.md:144`, `scripts/test-run-report.sh:42-43,76-83,138-140`, `scripts/lib/run-log.sh:63-79`, `scripts/run-tests.sh:43,88-97,282-285,296-297`

---

## Claim 24: "The rubric's parser now reads all 28 rows as fixed (... every row `fixed`, `runs ok 3, 3, 3, 3, 3`)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parser output on the branch's file; does not establish the fixes are correct beyond Claims 18-23.

X1 prints 28 `row` lines (R1-R4, A1-A24), each `fixed`, and `runs	ok	3, 3, 3, 3, 3`; no `bad` line.

**Evidence:** `$S/parse-code-review-rubric-2026-12-08-feat-test-run-resume.md.txt` (X1)

---

## Claim 25: "Test baseline ...: `scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, exit 0, 48 tests, 0 not ok." (repeated at :66)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the run at HEAD f70d17e1 (same code as main; docs-only diff); does not establish the original run's result before the branch's commits, and does not cover the full suite.

X4: `rc=0`, plan `1..48`, 48 `^ok`, 0 `^not ok`; last line `ok 48 the real tree: every report-reading suite is tagged, ...`. (The first attempt exited 1 only on the worktree lock held by a concurrent replicate.)

**Evidence:** `$S/tests2.out`, `$S/tests2.rc` (X4)

---

## Claim 26: "the code span `|| true`, whose two pipes split the row into 11 cells. `rubric-check.sh`'s `cells` turns `\|` into `/` before splitting, so escaping them ... keeps the row at 9 cells" (and `cells` at `scripts/lib/rubric-check.sh:115`, :77)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52,77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the gate parser; GitHub rendering is Claim 27.

`sub cells { my $l = shift; $l =~ s/\\\|/\//g; $l =~ s/^\s*\|//; $l =~ s/\|\s*$//; return map { ... } split(/\|/, $l, -1); }` (`scripts/lib/rubric-check.sh:115`): `\|` becomes `/` before the split on `|`. X3 (11 cells) vs X1 (row parsed).

**Evidence:** `scripts/lib/rubric-check.sh:115`, X1, X3

---

## Claim 27: "... and renders the same in GitHub Markdown"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what GFM does with `\|` inside a code span in a table cell; does not establish rendering by GitHub itself (no network) and does not hold for "the same as before the edit".

Paraphrased — no quote available because the source is the GFM spec's tables extension, not repo code: GFM processes `\|` in a table row before inline parsing, including inside code spans, so `` `\|\| true` `` displays as `|| true`. So the cell shows the intended text. But the unescaped row was also split by GFM (its code span's pipes are cell delimiters there too), so the escaped row does not render "the same" as before; it renders as intended. Precise version: "and renders as `|| true` in GitHub Markdown".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37`

---

## Claim 28: "Fact-check k=1 (33 claims: 30 Verified, ...; 1 Mostly accurate; 2 Unverifiable, both host results)" and f70d17e1's "k=1 fact-check (33 claims, 0 Incorrect)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts against the pass-1 report's verdict blocks; the 0 Incorrect, 1 Mostly accurate, 2 Unverifiable parts hold; does not re-verdict any pass-1 claim. Record only, not behavioural code.

The numbers copy the pass-1 report's header ("**Total claims checked:** 33", "**Summary:** 30 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable", `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:9-10`). Its body holds 35 verdict blocks (Claims 1-12, 13a, 13b, 13c, 14-26, 27a, 27b, 28-32): 32 `**Verdict:** Verified`, 1 Mostly accurate (13a), 2 Unverifiable (27a, 29) (paraphrased — no quote available because this is a count over 35 headings, from `grep -n '^## Claim\|^\*\*Verdict'`). So Verified is 32 (or 29 of 32 numbered claims, not 30), and the total is 35 atoms or 32 numbers, never 33. The conclusion (no red, 0 Incorrect, one MA, two host-only Unverifiable: 27a "A full confined run takes hours", 29 Q-429's host attempts) holds. Resembles the logged count-copy patterns.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:9-10,222-579`

---

## Claim 29: "all five critics (security, performance, api-consistency, architecture, tech-debt-triage)" / commit "five critics"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that one report per named critic exists on the branch; does not judge their content.

Branch adds `security-review-`, `performance-review-`, `api-consistency-review-`, `architecture-review-`, `tech-debt-triage-review-2026-12-09-post-hoc-test-run-resume-p1.md` (paraphrased — no quote available because the claim is about file presence, from `ls docs/reviews/*-p1.md`).

**Evidence:** `docs/reviews/` (five `*-review-2026-12-09-post-hoc-test-run-resume-p1.md` files)

---

## Claim 30: "Green: 16 rows (help wording, banners, a path join with no basename check ..., unpinned bats version, `run-tests.sh` past 500 lines, the report at 4.87 s against C17's 2.4 s)"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the row count and topics against the new rubric; does not verdict each green row beyond Claims 6-13.

The Consider table runs `| C1 |` through `| C16 |`, including C3 banners, C8 unpinned bats, C10 basename check, C13 line count, C16 4.87 s (`docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31-46`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:31-46`

---

## Claim 31: "No test or script changed" / "Nothing to fix, so no code or test changed on this branch" / f70d17e1 "no code changed"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:58,66`; commit f70d17e1 body
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch diff; does not cover uncommitted state.

`git diff --stat main...HEAD` lists nine files, all under `docs/reviews/` or `docs/working/` (paraphrased — no quote available because the claim is about the diff's file list).

**Evidence:** `git diff --stat main...HEAD`

---

## Claim 32: "Failure-pattern grep: FP-102 ... matched only on the word "resume"; it is unrelated to the test runner's `--resume`"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:82-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rg -i 'resume|run-log|run-tests' docs/failure-patterns.md`; does not establish the brief's exact grep terms.

The only hit: "- **FP-102** 2026-08-18 symptom:resume-predicate-banks-errored-cell-or-repays-successful-one cause:guard-misses-subject fix:rekey-the-guard ref:a04ef57" (`docs/failure-patterns.md:244`): a resume predicate in another harness, nothing on run logs or run-tests.

**Evidence:** `docs/failure-patterns.md:244`

---

## Claim 33: 8289e352 body — "The gate read row A11 as 11 cells against a 9-cell header: the code span `|| true` split it. Escaped as `\|\| true`; no verdict or claim changed. Correction noted under the rubric."

**Location:** commit 8289e352 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's one-file diff and parser output; same residue as Claim 27 for rendering (the body does not claim rendering).

`git show --stat 8289e352`: one file, `3 insertions(+), 1 deletion(-)`; X3 shows the 11-cell finding, X1 its absence; the correction line is at `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:135`.

**Evidence:** X1, X3, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:37,135`

---

## Claim 34: f70d17e1 body — "No red; two ambers recorded with revisit triggers (A1 --resume help wording, A2 run-log.sh counted as gate code by the scripts/lib/ prefix). Research doc records the check of every red and amber row of the 2026-12-08 rubric."

**Location:** commit f70d17e1 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the rubric and research doc; counts are Claim 28.

Rubric: red table holds `| — | None |` (`:14`); ambers A1, A2 each carry "Revisit trigger:" in the Author note (`:22-23`). The research table has a row for R1-R4 and A1-A24 (A4/A5 and A16/A21 share rows) (`docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:19-44`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:14,22-23`, `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:19-44`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 27** (`docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`): "renders the same in GitHub Markdown" — the escaped span renders as `|| true` (intended), but not "the same" as the pre-fix row, which GFM also split. Doc only.
- **Claim 28** (`docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`, commit f70d17e1): "33 claims: 30 Verified" copies the pass-1 header; the pass-1 body holds 35 verdict blocks, 32 Verified (1 MA, 2 U, 0 Incorrect hold). Record only.

### Unverifiable
None.

Scope note (not a finding against the branch): `scripts/run-tests.sh:69` still says `bats --count` "adds about 5 s to a full run"; A8 concerned the report's per-file count, so Claim 21 stands, but the research's "gone (`rg 'About 5'` finds nothing)" relies on a case-sensitive grep that misses this sentence.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the branch's research doc, rubric changes and commit bodies is verdicted with evidence, in the code-fact-check schema, saved to the report path above.
- Answered: 34 claims verdicted (32 Verified, 2 Mostly accurate, 0 Incorrect/Stale/Unverifiable), including every file:line of the research table (grouped by row block), the unchanged-since-merge check, the A11 parser fix (executed on both rubrics and the pre-fix copy), the 48-test run (re-executed, exit 0, 0 not ok), the new rubric's locations, FP-102 and both commit bodies.
- Out of scope: the pass-1 reports' own contents (used as sources only); GitHub's actual rendering (no network); the 2026-12-08 rubric's original verdicts.
- Escalate: none. Both Mostly-accurate items are record/doc wording; no behavioural code is wrong.
