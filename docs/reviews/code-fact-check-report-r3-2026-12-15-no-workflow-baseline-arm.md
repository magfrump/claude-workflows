Commit: 9bcb7e1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm
**Scope:** partial: `git diff 3147a00a..19b702d5` (4 files, +12/-12) and that commit's message, as the lines stand at HEAD 9bcb7e1f
**Checked:** 2026-12-23
**Total claims checked:** 15
**Summary:** 10 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

`docs/reviews/hallucination-patterns.md` was read first. The nearest logged class is "a specific measured value quoted from an artifact set that does not contain it"; every number in scope was recomputed; one differs by rounding (Claim 4), which is not a fabrication. No new pattern to log.

Execution provenance. The brief allows only this report to be written in the checkout, so captured output is in `$S` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-15-no-workflow-baseline-arm/fc3/`, not `docs/reviews/execution-logs/`. `$W` is the worktree root.

| Log | Command (cwd) | Exit | UTC |
|---|---|---|---|
| `$S/suite-old-unset.log`, `$S/suite-old-no-workflow.log` | `timeout 280 bats --tap test/generate-reports.bats test/generate-reports-web-grant.bats`, REPORT_ARM unset / exported `no-workflow` (`$S/old`, a `git archive` of 3147a00a) | 0 / 1 | 2026-12-23T20:39-20:44Z |
| `$S/suite-head-unset.log`, `$S/suite-head-no-workflow.log` | same command, same two settings (`$W`) | 0 / 0 | same run |
| `$S/suite-arm2.log` | `timeout 100 bats --tap test/generate-reports-arm.bats`, REPORT_ARM=no-workflow exported (`$W`) | 0 | 2026-12-23T20:44Z |
| `$S/content.log` | `bash $S/content.sh $W $S` (scratch copy; baseline reports graded by the real eval) | 0 (inner bats runs fail as quoted) | 2026-12-23T20:43Z |
| `$S/stub.log` | `bash $S/stub.sh $W $S` (stub extracted from the suite, fed 15 argvs) | 0 | 2026-12-23T20:43Z |
| `$S/failed.log` | `bash $S/failed.sh $W $S` (scratch copy, `claude` stub that exits 1) | 0 (inner evals fail as quoted) | 2026-12-23T20:43Z |

The greps, the `jq` cost query and `claude --version` / `--help` ran inline between 20:38Z and 20:44Z; their output is quoted in the claims.

---

## Claim 1: "There was no notion of an 'arm' in the runner ... ('Arm' names an experimental condition elsewhere, in `runs/review-arms/` and in `scripts/cross-model-review.py` and `scripts/dd-cross-model-sweep.py`, which do not run skill fixtures.)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:11`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the three named places use "arm" for an experimental condition and none runs skill fixtures; does not establish that the list is complete (archived scripts such as `archive/benchmark/scripts/review-arms.py` also use the word).
**Legibility-target:** for-orchestrator-synthesis

`scripts/cross-model-review.py:13`: `session experiments' headless arm (opus 5 vs 4.8), not the agentic arm, so`. `scripts/dd-cross-model-sweep.py:81`: `# A sweep with a missing arm is not a successful sweep: exit non-zero so a`. No match for `generate-reports` or `test/skills` in either script, nor for `generate-reports` or `test/skills/<skill>/fixtures` under `runs/review-arms/` (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `scripts/cross-model-review.py:11-15`, `scripts/dd-cross-model-sweep.py:7`, `scripts/dd-cross-model-sweep.py:81`

---

## Claim 2a: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named consumers and the two line references at both 19b702d5 and HEAD; does not cover suites whose REPORT_PATH an operator sets by hand.
**Legibility-target:** for-author

The access is by exact fixture name in all three, but `check_report_stamp` reads the stamp, not the report: `local stamp="$sk/$skill/output/$fixture.stamp" now old changed=""` (`test/skills/runner-contract.bash:259`, in `check_report_stamp`; excerpt ends inside the function; the remainder compares stamp lines and never opens a report — read). The other two match: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"` (`test/skills/eval-helpers.bash:55`) and `local report="$sk/$skill/output/$fixture.report.md"` (`test/skills/helpers.bash:42`). Precise version: "reads `output/<fixture>.report.md` (or, for `check_report_stamp`, `.stamp`) by exact fixture name". The conclusion is unaffected. This wording predates 19b702d5; the commit rewrote the line's second half.

**Evidence:** `test/skills/eval-helpers.bash:55`, `test/skills/helpers.bash:42`, `test/skills/runner-contract.bash:259`

---

## Claim 2b: "only `skill_has_reports` globs `output/*.report.md`. As first written it could have been made true by a baseline-only skill ...; review pass 1 made it skip `*.no-workflow.report.md`, so no baseline report can make it true."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every glob over the output directory outside `docs/`, `archive/` and `runs/`, the function's history, and its result with baseline-only output; does not cover files placed in `output/` by hand under other names.
**Legibility-target:** for-orchestrator-synthesis

The only code glob found is `for f in "$1/$2/output/"*.report.md; do` followed by `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:146-147`; excerpt ends :147; enclosing `skill_has_reports()` continues to :151 — read). At 0f0912f1 the function had no `continue` line; `git log -S` puts it in a4d677a8, "close review pass 1 on the no-workflow arm". Test 8, "skill_has_reports counts skill-arm reports, never no-workflow ones", passes. A fixture whose own name ends in `.no-workflow` is refused before a run (test 7 passes), so a baseline report always carries the skipped suffix.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:209-219`, `$S/suite-arm2.log`

---

## Claim 3: "Grep used: `grep -inE 'generate-reports|...|strict-mcp' docs/failure-patterns.md` (hits FP-180, FP-186, FP-187; FP-180 is an unrelated hit on 'fixture', a test that overwrote a history file), plus `grep -inE 'claude-p|headless|subscription'` (hits FP-075, FP-076, FP-097; FP-075 and FP-076 are headless write and read confinement ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP entries each grep returns at 19b702d5 and at HEAD; does not count two non-entry vocabulary lines the first grep also returns.
**Legibility-target:** for-orchestrator-synthesis

On `git show 19b702d5:docs/failure-patterns.md`, the first grep returned lines 322, 328, 329 (`**FP-180**`, `**FP-186**`, `**FP-187**`) plus the tag definitions at :42 (`stale-fixture`) and :122 (`rebuild-fixture`), which are not FP entries. The second returned :217, :218, :239 (`**FP-075**`, `**FP-076**`, `**FP-097**`). FP-180 reads `test-that-types-into-an-interactive-bash-overwrote-the-callers-history-file-fixture-redirected-home-...`; FP-075 `headless-session-denied-write-...`; FP-076 `headless-read-confined-to-cwd-...`. HEAD returns the same lines.

**Evidence:** `docs/failure-patterns.md:217-218`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:322`, `docs/failure-patterns.md:328-329`

---

## Claim 4: "the two negatives cost about the same in both (dd4 0.033 vs 0.036 USD, dd5 0.021 vs 0.018 USD, skill arm first)" (with "20% ... 15%", "about 0.47 USD each", "0.05-0.07 USD")

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `total_cost_usd` in the ten committed result events at 19b702d5 and the ratios on the line; does not establish variance (one run per cell).
**Legibility-target:** for-author

`total_cost_usd`, skill vs baseline: dd4 0.0333632 vs 0.0354664; dd5 0.0213838 vs 0.01831; dd1 0.4797578 vs 0.0679438; dd2 0.4714926 vs 0.0546704; dd3 0.4638116 vs 0.0462864. The sums give 0.2227 / 1.4698 = 15%, and 46,463 / 231,304 = 20.1%. One figure is off in the last digit: dd4's baseline, 0.0354664, rounds to 0.035, not 0.036. The other three figures, the ratios and "about the same" hold. Precise version: "dd4 0.033 vs 0.035 USD". The commit's purpose for this line was to state these figures, so the slip is new in 19b702d5.

**Evidence:** `test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl`

---

## Claim 5a: "Read by hand, each baseline report also meets the content half of its fixture's `KEY_CHECK` ... Run mechanically, the eval's own content assertions pass only for dd2, dd4 and dd5: dd3's regex stops at the period in '**Rule it out.**', and dd1's content check is fused with the `recommend [N]` token."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real `eval_fixture` on the five baseline reports with only the trail checks removed; does not cover the trail checks (Claim 5b).
**Legibility-target:** for-orchestrator-synthesis

With the trail checks removed: `not ok 1`, `ok 2`, `not ok 3`, `ok 4`, `ok 5`. dd3's report line 7 is `| **WebSockets** | **Rule it out.** About 30% of sites strip ...`, and the check is `websockets?[^.]{0,160}(proxy|...|30 ?%|strip|...)` (`expected-verdicts.bash:42`): 0 matches as written, 1 with that period deleted. dd1's check is `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)` (`expected-verdicts.bash:34`), which needs the numbered banner. By hand: dd1 r:1 picks Postgres, dd2 r:7 marks Moment "Out", dd3 r:7 rules WebSockets out on the 30% figure, dd5 r:1 says "receive".

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34`, `test/skills/divergent-design/expected-verdicts.bash:42`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:7`, `$S/content.log`

---

## Claim 5b: "It fails the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow) by construction: it never saw them."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full, unmodified `KEY_CHECK` on the five baseline reports; does not affect Claim 5a or the doc's per-cluster conclusions.
**Legibility-target:** for-author

"It" is each baseline report. That is right for the three routed fixtures and wrong for the two negatives, whose trail half checks for absence: `no_pattern:step 1 +diverge;;no_pattern:recommend +\[[0-9]+\]` (`expected-verdicts.bash:48` and `:52`). Not having seen the workflow makes them pass it. Graded by the unmodified eval, the baseline reports give `not ok 1`, `not ok 2`, `not ok 3`, `ok 4`, `ok 5`. Precise version: "The three routed reports fail the trail half by construction; dd4 and dd5 pass the whole eval, because their trail checks require the trail to be absent." The sentence predates 19b702d5, but it is on the line that commit rewrote, and the inserted sentence now separates "It" from its subject.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`, `$S/content.log`

---

## Claim 6: header: "against a claude stub that parses the argv the generator passes for this suite's runner and refuses anything else, so no report is written into test/skills/*/output/."

**Location:** `test/generate-reports-arm.bats:8-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main stub written in `setup()` and the checkout staying clean; does not cover the failure test's own one-line stub, which reads stdin and exits 1 on any argv.
**Legibility-target:** for-orchestrator-synthesis

The suite copies the generator to a temp dir (`GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`, `:20`), and the generator writes to `OUTPUT_DIR="$SCRIPT_DIR/${SKILL}/output"` (`test/skills/generate-reports.bash:148`), so output stays in the temp dir. 8 of 8 tests pass with REPORT_ARM exported, and `git status --short` was empty afterwards.

**Evidence:** `test/generate-reports-arm.bats:15-95`, `test/skills/generate-reports.bash:148`, `$S/suite-arm2.log`

---

## Claim 7a: "every flag the generator passes for this suite's runner (no web grant, no deny-record flags), with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2. ... It records each flag, the files in its working directory and its stdin, then prints a stream-json run when asked for one."

**Location:** `test/generate-reports-arm.bats:26-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one accepted full argv, one with an empty `--tools`, and 13 refused argvs; does not establish refusal when a value-taking flag is followed by another flag (the stub takes that flag as the value) or of repeats other than --system-prompt-file.
**Legibility-target:** for-orchestrator-synthesis

The full generator argv and `-p --tools ''` returned 0. These returned 2: `--nonsense`, `--bare`, a positional, a bare `--model`, `--tools`, `--output-format` or `--system-prompt-file`, a missing prompt file, a repeated `--system-prompt-file`, `--allowedTools`, `--disallowedTools`, `--permission-mode`, `--permission-prompts`. The closing arms are `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;` and `*) echo "error: unexpected argument '$1'" >&2; exit 2 ;;` (`:60-61`). The record held every flag, a `FILES:` line and the stdin.

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/stub.log`

---

## Claim 7b: "the real CLI (2.1.347 exits 1 on an unknown flag ...)"

**Location:** `test/generate-reports-arm.bats:29-30`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the exit status of the real CLI on an unknown flag; does not affect the stub or any test, since the generator treats every non-zero status alike.
**Legibility-target:** for-orchestrator-synthesis

Execution required, and blocked: the installed CLI is 2.1.357, not 2.1.347, and this pass may run only `claude --help` or `--version`. Those short-circuit the check (`claude --nonsense-flag --version` and `--nonsense-flag --help` both exit 0). The claim agrees with the previous pass's record on 2.1.347: "`claude --no-such-flag-xyz` printed `error: unknown option '--no-such-flag-xyz'` and exited 1" (`docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm-r3.md`, Claim 25), whose raw log no longer exists. Nothing found contradicts it. To verify: run `claude --no-such-flag </dev/null` on 2.1.347.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm-r3.md:474-484`

---

## Claim 7c: "[the real CLI] accepts --bare and a positional prompt"; the stub "is stricter than the real CLI"

**Location:** `test/generate-reports-arm.bats:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the documented interface of the installed CLI 2.1.357; does not establish it on 2.1.347 beyond the previous pass's record, nor that a `--bare` run succeeds under subscription auth.
**Legibility-target:** for-orchestrator-synthesis

`claude --help` (cwd `$W`, exit 0, 2026-12-23T20:38Z) prints `Usage: claude [options] [command] [prompt]`, lists `prompt    Your prompt` under Arguments, and lists `--bare    Minimal mode: skip hooks ...`. The stub refuses both (Claim 7a), so it is stricter on those two points. Confidence is medium because the version differs and the help text, not a run, is the evidence.

**Evidence:** `test/generate-reports-arm.bats:59-61`, `$S/stub.log`

---

## Claim 8: the two `unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM` lines, and the commit's "The two older generator suites now unset REPORT_ARM ...: exported, it failed 29 of their 54 tests."

**Location:** `test/generate-reports-web-grant.bats:18`, `test/generate-reports.bats:18`, commit 19b702d5 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers REPORT_ARM=no-workflow exported, before (3147a00a) and at HEAD beside the teardown lines main added; does not cover other values of REPORT_ARM.
**Legibility-target:** for-orchestrator-synthesis

| Tree | REPORT_ARM | Plan | ok | not ok |
|---|---|---|---|---|
| 3147a00a | unset | 1..54 | 54 | 0 |
| 3147a00a | no-workflow | 1..54 | 25 | 29 |
| 9bcb7e1f | unset | 1..54 | 54 | 0 |
| 9bcb7e1f | no-workflow | 1..54 | 54 | 0 |

The comment above the line in generate-reports.bats, `# The caller's environment must not reach the argv under test` (`:15`), therefore also holds for REPORT_ARM.

**Evidence:** `test/generate-reports-web-grant.bats:18`, `test/generate-reports.bats:15-19`, `$S/suite-old-no-workflow.log`, `$S/suite-head-no-workflow.log`

---

## Claim 9: "a failed claude run still writes <fixture>.report.md (generate-reports.bash:332-348), so skill_has_reports stays true and the eval fails the fixture on its .failed marker."

**Location:** commit 19b702d5 body
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `claude` exiting 1 on every fixture, in transcript mode (divergent-design) and plain mode (fact-check), from an empty output directory; does not cover a run that aborts before `claude` starts (a failing fixture_base), which leaves a `.failed` marker and no report.
**Legibility-target:** for-orchestrator-synthesis

Plain mode creates the report by redirection: `) > "$out_path" 2>/dev/null || rc=$?` (`:336`). Transcript mode creates it from the transcript: `> "$report_path" 2>/dev/null || : > "$report_path"` (`:348`; excerpt ends :348; enclosing `generate_one()` continues to :407 — read; the failure branch at :393-397 writes the marker and returns without deleting the report). With every run failing, both skills gave `has_reports=true`, and the evals printed `not ok 1` with `# Generation failed for tc-dd1-job-queue-no-new-infra: claude exited 1; ...` and `# Generation failed for tc-1.1-specific-numbers.md: claude exited 1`. The generator is unchanged between 19b702d5 and HEAD, so the line range still holds.

**Evidence:** `test/skills/generate-reports.bash:330-407`, `test/skills/eval-helpers.bash:64-68`, `$S/failed.log`

---

## Claim 10: "the deferred '.failed gap' bullet is removed. ... This corrects the body of 3147a00a, which called that gap deferred."

**Location:** commit 19b702d5 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bullet's absence at HEAD and 3147a00a's wording; does not cover other documents that may repeat the old premise.
**Legibility-target:** for-orchestrator-synthesis

3147a00a's body says: "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle." The diff deletes the "Found in review, not part of this measurement" bullet, and the string "Found in review" no longer occurs in the research doc at HEAD (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:144-154`

---

## Claim 11: "Final confirming pass (k=3, full branch at 3147a00a): no red; these fix its amber and green rows."

**Location:** commit 19b702d5 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's pass-3 rows and their status; does not re-judge the findings themselves.
**Legibility-target:** for-author

k=3, the 3147a00a scope and "no red" match the rubric (`Fact-check runs: 1, 1, 3`; Must Fix `None.`). Not every row was fixed: pass-3 amber A7 is `Acknowledged`, and pass-3 greens C16, C17 and C18 are `Won't-Fix`. Precise version: "these fix its amber and green rows except A7 (acknowledged) and C16-C18 (won't fix)". The rubric already records this, so there is nothing to act on beyond the commit wording, and the loop does not rewrite history.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`): only the three routed baseline reports fail the trail half; dd4 and dd5 pass the whole eval, because their trail checks require absence.
- **Claim 4** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`): dd4's baseline cost 0.0354664 USD, which is 0.035, not 0.036.
- **Claim 2a** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`): `check_report_stamp` reads `<fixture>.stamp`, not `<fixture>.report.md`.
- **Claim 11** (commit 19b702d5 body): A7 was acknowledged and C16-C18 were won't-fix, so not every amber and green row was fixed.

### Unverifiable
- **Claim 7b** (`test/generate-reports-arm.bats:29-30`): needs `claude --no-such-flag` run on CLI 2.1.347; 2.1.357 is installed and this pass may not start `claude` beyond `--help`/`--version`.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes, all eight listed claims checked
- Out of scope: (1) the stub comment in `test/generate-reports-web-grant.bats` still says "exits 2, as a real CLI usage error would", the wording 19b702d5 corrected in the arm suite; (2) `test/generate-reports-arm.bats` teardown lacks the `cd /` main added to its two siblings, so it prints 8 `getcwd() failed` lines a run in a Claude Code shell
- Escalate: nothing
- Decisions I made: kept execution logs in the scratch directory, because the brief allows only the report in the checkout
