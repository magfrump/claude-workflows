# Code Fact-Check Report

Commit: 9bcb7e1f

**Repository:** claude-workflows (worktree `wt-2026-12-15-no-workflow-baseline-arm`)
**Scope:** `git diff 3147a00a..19b702d5` (partial: 4 files, +12/-12) and that commit's body, read as the lines stand at HEAD 9bcb7e1f
**Checked:** 2026-12-23
**Total claims checked:** 14
**Summary:** 12 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Execution provenance.** `$S` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-15-no-workflow-baseline-arm/fc1`. Raw output stays there because this pass may write only its report in the checkout; the deciding lines are quoted below. cwd is the worktree root unless a script changes it.

| ID | Command | Exit | Time (2026-12-23, -08:00) | Output |
|---|---|---|---|---|
| E1 | `bash $S/suites.sh <worktree> $S` (three generator suites at HEAD, then the two older ones from a `git archive 3147a00a` copy) | 0 | 12:39:50 to 12:45:02 | `$S/suites.log`, `$S/{head,parent}-*.tap` |
| E2 | `bash $S/stub.sh <worktree> $S` (the stub extracted from the suite, driven with 17 argvs) | 0 | 12:42:57 | `$S/stub.log` |
| E3 | `W=<worktree> bats --tap $S/content.bats` (each KEY_CHECK check run on the baseline reports through eval-helpers.bash's own assert functions) | 0 | 12:42:55 | `$S/content.log` |
| E4 | `bash $S/failed.sh <worktree> $S` (generator copy, `claude` stub that exits 1, transcript on and off) | 0 | 12:42:59 | `$S/failed.log` |

---

## Claim 1: "Effect of (a) checked: every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`); only `skill_has_reports` globs `output/*.report.md`."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers readers of generated reports in `test/`, `scripts/` and `hooks/`; does not cover `.gitignore` or the pr-prep size gate, which match the directory by path but read no report, and `check_report_stamp` reads the `.stamp`, not the report.
**Legibility-target:** for-orchestrator-synthesis

The two line references hold: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"` (`test/skills/eval-helpers.bash:55`) and `local report="$sk/$skill/output/$fixture.report.md"` (`test/skills/helpers.bash:42`). The stamp check uses `local stamp="$sk/$skill/output/$fixture.stamp"` (`test/skills/runner-contract.bash:259`). The one glob is `for f in "$1/$2/output/"*.report.md; do` (`test/skills/runner-contract.bash:146`). `scripts/run-tests.sh:429` calls that function rather than globbing. No other glob exists (paraphrased — no quote available because the claim covers absence of matching `rg` results).

**Evidence:** `test/skills/eval-helpers.bash:52-82`, `test/skills/helpers.bash:30-57`, `test/skills/runner-contract.bash:144-151`, `test/skills/runner-contract.bash:257-282`, `scripts/run-tests.sh:429`

---

## Claim 2: "As first written it could have been made true by a baseline-only skill (none exists: DD has skill-arm reports); review pass 1 made it skip `*.no-workflow.report.md`, so no baseline report can make it true."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reports the generator writes in the no-workflow arm; does not cover a file renamed by hand.
**Legibility-target:** for-orchestrator-synthesis

At 0f0912f1 the loop body was only `[ -f "$f" ] && return 0`. It now has `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:147`), added in a4d677a8, "close review pass 1 on the no-workflow arm". The generator always names baseline output with that suffix: `no-workflow) ARM_SUFFIX=".no-workflow" ;;` (`test/skills/generate-reports.bash:139`) and `local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` (`:219`). The suite's test "skill_has_reports counts skill-arm reports, never no-workflow ones" passes in E1.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:219-220`, `$S/head-unset.tap`

---

## Claim 3: "("Arm" names an experimental condition elsewhere, in `runs/review-arms/` and in `scripts/cross-model-review.py` and `scripts/dd-cross-model-sweep.py`, which do not run skill fixtures.)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:11`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named places; does not establish that the list is exhaustive (the sentence no longer says "only").
**Legibility-target:** for-orchestrator-synthesis

`session experiments' headless arm (opus 5 vs 4.8), not the agentic arm` (`scripts/cross-model-review.py:13`); `guard: archival one-shot, max_tokens 48000 x 3 models. (The fourth arm,` (`scripts/dd-cross-model-sweep.py:7`) and `# A sweep with a missing arm is not a successful sweep` (`:81`). Neither script, nor any `.sh`, `.py` or `.bash` file under `runs/review-arms/`, names `generate-reports` or `test/skills/` (paraphrased — no quote available because the claim covers absence of matching `rg` results).

**Evidence:** `scripts/cross-model-review.py:13`, `scripts/dd-cross-model-sweep.py:7`, `scripts/dd-cross-model-sweep.py:81`

---

## Claim 4: "Grep used: ... (hits FP-180, FP-186, FP-187; FP-180 is an unrelated hit on "fixture", a test that overwrote a history file), plus `grep -inE 'claude-p|headless|subscription'` (hits FP-075, FP-076, FP-097; FP-075 and FP-076 are headless write and read confinement ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP entries each grep returns on `git show 19b702d5:docs/failure-patterns.md`; the first grep also returns two vocabulary lines (42, 122) that are not FP entries.
**Legibility-target:** for-orchestrator-synthesis

Both greps were run on that file. First: lines 42 and 122 (the `stale-fixture` and `rebuild-fixture` glossary entries), then FP-180 (:322), FP-186 (:328), FP-187 (:329). Second: FP-075 (:217), FP-076 (:218), FP-097 (:239). The glosses fit: `test-that-types-into-an-interactive-bash-overwrote-the-callers-history-file-fixture-...` (FP-180), `headless-session-denied-write-...` (FP-075), `headless-read-confined-to-cwd-...` (FP-076).

Provenance: `grep -inE -- '<pattern>' $S/../fp19.md`, cwd the worktree root, exit 0, 2026-12-23 before 12:39 -08:00.

**Evidence:** `docs/failure-patterns.md:217-218`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:322`, `docs/failure-patterns.md:328-329` (at 19b702d5), `$S/../fp19.md`

---

## Claim 5: "the two negatives cost about the same in both (dd4 0.033 vs 0.036 USD, dd5 0.021 vs 0.018 USD, skill arm first)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `total_cost_usd` in the four result events committed at 19b702d5; does not establish that one run per cell is a stable cost.
**Legibility-target:** for-author

Three of the four figures are right. The dd4 baseline is 0.0354664 USD, which rounds to **0.035**, not 0.036.

| Fixture | Arm | `total_cost_usd` | Doc |
|---|---|---|---|
| dd4 | skill | 0.0333632 | 0.033 |
| dd4 | no-workflow | 0.0354664 | 0.036 (should be 0.035) |
| dd5 | skill | 0.0213838 | 0.021 |
| dd5 | no-workflow | 0.01831 | 0.018 |

"About the same" and the order (skill arm first) hold. Precise version: "dd4 0.033 vs 0.035 USD".

Provenance: `git show 19b702d5:<transcript> | jq -c 'select(.type=="result")|{total_cost_usd,...}'`, cwd the worktree root, exit 0, 2026-12-23 before 12:39 -08:00; the values are tabled above in full.

**Evidence:** `test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl`

---

## Claim 6: "Read by hand, each baseline report also meets the content half of its fixture's `KEY_CHECK` (the Postgres pick, Moment pruned and not recommended, WebSockets tied to the proxy and not recommended, "receive")."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a reading of the committed baseline reports for the named content; it is not a mechanical pass (Claim 7).
**Legibility-target:** for-orchestrator-synthesis

dd1 `**Use the Postgres-backed queue with` (r:1); dd2 `Out. It alone is more than 3× the whole budget` for Moment (r:7), with `**Recommended.**` on date-fns (r:10); dd3 `**Rule it out.** About 30% of sites strip `Upgrade`` for WebSockets (r:7), with SSE recommended (r:1); dd5 `"Unable to receive payment confirmation"` (r:1).

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:1`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:7-10`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:1-7`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.report.md:1`

---

## Claim 7: "Run mechanically, the eval's own content assertions pass only for dd2, dd4 and dd5: dd3's regex stops at the period in "**Rule it out.**", and dd1's content check is fused with the `recommend [N]` token."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each content check run singly on the committed baseline reports; does not say `eval_fixture` passes for any routed one (dd2 still fails its two trail checks), and dd3's separate `no_pattern` check passes.
**Legibility-target:** for-orchestrator-synthesis

E3, content checks only: dd1 `recommend +\[?[0-9]+...(postgres|...)` FAIL; dd2 `moment...` PASS and its `no_pattern` PASS; dd3 `websockets?...` FAIL and its `no_pattern` PASS; dd4 all three PASS; dd5 all three PASS.

Both mechanisms hold. dd3's pattern is `websockets?[^.]{0,160}(proxy|proxies|upgrade|30 ?%|strip|...)` (`test/skills/divergent-design/expected-verdicts.bash:42`), and `[^.]` cannot cross the period: the report has 0 matching lines as committed and 1 with that period removed. dd1's only content check is `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)` (`:34`); its report has 8 lines naming Postgres or SKIP LOCKED and none with `recommend` followed by a number.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`, `test/skills/eval-helpers.bash:439-465`, `$S/content.log`

---

## Claim 8: "It fails the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow) by construction: it never saw them."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three routed fixtures dd1-dd3; the two negatives have no trail half, only checks that the trail is absent, and those pass.
**Legibility-target:** for-orchestrator-synthesis

E3: `tool_called:Read=workflows/divergent-design\.md` and `cites_pattern:step 1 +diverge` both FAIL on dd1, dd2 and dd3. The arm drops both sources: `if [ "$REPORT_ARM" = skill ]; then` guards `--system-prompt-file` (`test/skills/generate-reports.bash:271-273`) and `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base` guards the workflow copy (`:309`).

**Evidence:** `test/skills/generate-reports.bash:271-273`, `test/skills/generate-reports.bash:309-311`, `$S/content.log`

---

## Claim 9: "against a claude stub that parses the argv the generator passes for this suite's runner and refuses anything else" / "every flag the generator passes for this suite's runner (no web grant, no deny-record flags), with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:8-10`, `test/generate-reports-arm.bats:26-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's accepted and refused argvs listed here; it does not check flag order, a missing `-p`, a repeat of a flag other than `--system-prompt-file` (`--model a --model b` exits 0), or a flag swallowed as another flag's value.
**Legibility-target:** for-orchestrator-synthesis

E2: the generator's full skill-arm argv exits 0. These exit 2: `--bogus`, `--bare`, a positional prompt, `--model` with no or an empty value, `--tools` and `--output-format` with no value, `--system-prompt-file` with no value, a missing file or given twice, and `--allowedTools`, `--disallowedTools`, `--permission-mode`, `--permission-prompts`. `--tools ""` exits 0, which is a present, empty value. The catch-alls are `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;` and `*) echo "error: unexpected argument '$1'" >&2; exit 2 ;;` (`test/generate-reports-arm.bats:60-61`).

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/stub.log`

---

## Claim 10: "That is stricter than the real CLI (2.1.347 exits 1 on an unknown flag and accepts --bare and a positional prompt)"

**Location:** `test/generate-reports-arm.bats:29-30`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what can be checked with the installed CLI, 2.1.357; does not establish 2.1.347's behaviour first-hand, nor the top-level unknown-flag exit status on 2.1.357.
**Legibility-target:** for-orchestrator-synthesis

Blocker: 2.1.347 is no longer installed (`claude --version` prints `2.1.357 (Claude Code)`), and this pass may not start a `claude` run beyond `--help` and `--version`, so the top-level unknown-flag case was not run. Everything available agrees with the claim:

- 2.1.357's help shows `Usage: claude [options] [command] [prompt]` and lists `--bare   Minimal mode: ...`.
- On 2.1.357 a subcommand usage error, `claude mcp --bogus-flag`, printed `error: unknown option '--bogus-flag'` and exited 1.
- The previous pass's fact-check ran `claude --no-such-flag-xyz` on 2.1.347 and recorded exit 1 (its Claim 25).

To verify: run that command on a 2.1.347 install. The comment names its version, so the upgrade does not make it stale.

Provenance: `timeout 20 claude mcp --bogus-flag </dev/null`, exit 1, and `claude --help`, both with cwd the worktree root, 2026-12-23 before 12:39 -08:00; the deciding output is quoted above, not saved to a file.

**Evidence:** `test/generate-reports-arm.bats:29-30`, `docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm.md:526-540`

---

## Claim 11: "It records each flag, the files in its working directory and its stdin, then prints a stream-json run when asked for one."

**Location:** `test/generate-reports-arm.bats:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main stub's record and output; does not cover the replacement stub in the failed-run test.
**Legibility-target:** for-orchestrator-synthesis

Every accepting case arm appends to `$rec`, then `printf 'FILES: %s\n' ...` and `{ echo 'STDIN:'; cat; } >> "$rec"` run, and `if [ -n "$stream" ]; then` prints an init and a result event (`test/generate-reports-arm.bats:64-71`). The suite's tests read all three back and pass 8/8 in E1.

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/head-unset.tap`

---

## Claim 12: "The two older generator suites now unset REPORT_ARM, as they unset CLAUDE_MODEL and CLAUDE_FLAGS: exported, it failed 29 of their 54 tests."

**Location:** commit 19b702d5 body; `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `REPORT_ARM=no-workflow` before and after the fix, and an invalid value after it; does not count failures for an invalid value before the fix.
**Legibility-target:** for-orchestrator-synthesis

Both lines read `unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM`. E1:

```
HEAD REPORT_ARM=no-workflow rc=0 ok=62 notok=0
HEAD REPORT_ARM=bogus rc=0 ok=62 notok=0
HEAD REPORT_ARM=unset rc=0 ok=62 notok=0
3147a00a REPORT_ARM=no-workflow rc=1 ok=25 notok=29
3147a00a REPORT_ARM=unset rc=0 ok=54 notok=0
```

62 is the 54 tests of the two suites plus the arm suite's 8. The `cd /` teardown lines that the later merges added sit beside the reviewed lines without affecting them.

**Evidence:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`, `$S/suites.log`, `$S/parent-no-workflow.tap`, `$S/head-no-workflow.tap`

---

## Claim 13: "a failed claude run still writes <fixture>.report.md (generate-reports.bash:332-348), so skill_has_reports stays true and the eval fails the fixture on its .failed marker."

**Location:** commit 19b702d5 body
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a skill-arm run in which `claude` itself fails, with transcripts on and off; does not cover a generator abort before `claude` starts (for example a failing `fixture_base`), which leaves a `.failed` marker and no report.
**Legibility-target:** for-orchestrator-synthesis

With transcripts off, `) > "$out_path" 2>/dev/null || rc=$?` creates the report (`test/skills/generate-reports.bash:336`; `out_path` is `report_path`, `:275`). With transcripts on, `> "$report_path" 2>/dev/null || : > "$report_path"` does (`:348`). The observer is `load_eval_report`: `if [ -f "$failed_marker" ]; then echo "Generation failed for ..."; return 1` (`test/skills/eval-helpers.bash:65-68`), reached before the stamp and empty-report checks. E4, where the failing skill has no other report:

```
transcript=1 skill_has_reports: true
Generation failed for tc-1: claude exited 1; no init event in the stream (the run did not start?)
load_eval_report rc=1
transcript=0 skill_has_reports: true
Generation failed for tc-1: claude exited 1
load_eval_report rc=1
```

So removing the research doc's ".failed gap" bullet was right.

**Evidence:** `test/skills/generate-reports.bash:275-279`, `test/skills/generate-reports.bash:328-348`, `test/skills/generate-reports.bash:393-397`, `test/skills/eval-helpers.bash:52-69`, `$S/failed.log`

---

## Claim 14: "This corrects the body of 3147a00a, which called that gap deferred."

**Location:** commit 19b702d5 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of 3147a00a's body; does not check that commit's other statements.
**Legibility-target:** for-orchestrator-synthesis

3147a00a's body says: "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Evidence:** `git show -s 3147a00a`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`): the dd4 baseline cost is 0.0354664 USD, so "0.036" should be "0.035".

### Unverifiable
- **Claim 10** (`test/generate-reports-arm.bats:29-30`): needs a 2.1.347 install to re-run; the installed CLI is 2.1.357, and all available evidence agrees with the comment.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes, 14 claims checked and none incorrect or stale
- Out of scope: `test/generate-reports-web-grant.bats:7-8` and `:23-25` (unchanged lines) still say its stub parses argv "the way the real CLI does" and exits 2 "as a real CLI usage error would", the wording this commit corrected in the arm suite
- Escalate: nothing
