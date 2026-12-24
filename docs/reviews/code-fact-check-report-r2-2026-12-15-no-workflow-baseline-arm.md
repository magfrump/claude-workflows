# Code Fact-Check Report

Commit: 9bcb7e1f

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm
**Scope:** `git diff 3147a00a..19b702d5` (one commit, 4 files) plus that commit's body, as the lines stand at HEAD 9bcb7e1f
**Checked:** 2026-12-23
**Total claims checked:** 14 (Claims 1-12; Claims 7 and 9 are split in two)
**Summary:** 12 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Prior-pattern log read (`docs/reviews/hallucination-patterns.md`): no claim here matches a logged pattern.

Execution logs. `$S` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-15-no-workflow-baseline-arm/fc2`, `$R` = the checkout. They stay in scratch because this pass may write only this report into the checkout; the load-bearing output is quoted in each claim.

| Log | Command (cwd) | Exit | Started (UTC) |
|---|---|---|---|
| `$S/suites.log` | `bash $S/suites.sh $S $R`: `bats --tap` on the generator suites, in `$S/old` (`git archive 3147a00a`) and in `$R`, with `REPORT_ARM=no-workflow` or unset | per run, quoted in Claim 5 | 2026-12-23T20:39:39Z |
| `$S/stub.log` | `bash $S/stub.sh $R $S` (temp dir under `$S`): the suite's stub, extracted from its heredoc, called with 17 argvs | 0; per call in the log | 2026-12-23T20:42:40Z |
| `$S/mech.log` | `bash $S/mech.sh` (`$R`): every `KEY_CHECK` assertion through the eval's own functions, on the baseline reports | 0 | 2026-12-23T20:42:41Z |
| `$S/failed.log` | `bash $S/failed.sh $R $S` (temp dir under `$S`): the generator with a stub `claude` that exits 1 | 0 | 2026-12-23T20:43:09Z |
| `$S/dd3.log` | dd3's regex on the baseline report, as is and with one period removed (`$R`) | 0 | 2026-12-23T20:43:13Z |
| `$S/cost.log` | `git show 19b702d5:<transcript>` piped to `jq` for `.total_cost_usd` (`$R`) | 0 | 2026-12-23T20:43:16Z |
| `$S/cli.log` | `claude plugin list --no-such-flag-xyz` (empty HOME), `claude --version`, `claude --help` (`$S/empty`) | 1, 0, 0 | 2026-12-23T20:43:37Z |

---

## Claim 1: "only `skill_has_reports` globs `output/*.report.md`", and "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked `.bash`, `.bats`, `.sh`, `.py` and `.yml` code; does not establish anything about ignore rules or path filters (`.gitignore:10` and the pr-prep size gate match output paths by glob but read no report).
**Legibility-target:** for-orchestrator-synthesis

A search for the literal `*.report.md` in code returns one hit, `for f in "$1/$2/output/"*.report.md; do` (`test/skills/runner-contract.bash:146`). The named readers use an exact name: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"` (`test/skills/eval-helpers.bash:55`), `local report="$sk/$skill/output/$fixture.report.md"` (`test/skills/helpers.bash:42`), and `local stamp="$sk/$skill/output/$fixture.stamp"` in `check_report_stamp` (`test/skills/runner-contract.bash:259`), which reads the stamp beside the report. `scripts/run-tests.sh:429` goes through the shared function: `if skill_has_reports "$TEST_DIR/skills" "$skill"; then`.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/skills/runner-contract.bash:257-260`, `test/skills/eval-helpers.bash:52-75`, `test/skills/helpers.bash:30-61`, `scripts/run-tests.sh:429`

---

## Claim 2: "As first written it could have been made true by a baseline-only skill (none exists ...); review pass 1 made it skip `*.no-workflow.report.md`, so no baseline report can make it true."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reports under the name the generator gives the no-workflow arm; does not cover a baseline report renamed by hand.
**Legibility-target:** for-orchestrator-synthesis

At 0f0912f1 the loop had no exclusion (`[ -f "$f" ] && return 0` was its only line). Commit a4d677a8, "close review pass 1 on the no-workflow arm", added `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:147`). The generator always gives that arm the suffix: `no-workflow) ARM_SUFFIX=".no-workflow" ;;` in `test/skills/generate-reports.bash`. The case "skill_has_reports counts skill-arm reports, never no-workflow ones" passes at HEAD (`$S/suites.log`: arm suite `exit 0 ok=8 notok=0`; command, cwd and time in the table above and Claim 5).

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:209-219`, `$S/suites.log`

---

## Claim 3: the two quoted greps "hits FP-180, FP-186, FP-187 ..." and "hits FP-075, FP-076, FP-097", with their glosses

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entries matched at 19b702d5 and at HEAD (the same set); does not count two vocabulary lines the first grep also matches (`stale-fixture` at :42, `rebuild-fixture` at :122), which are not FP entries.
**Legibility-target:** for-orchestrator-synthesis

Run on `git show 19b702d5:docs/failure-patterns.md`, the first grep matches entries at :322 (FP-180), :328 (FP-186) and :329 (FP-187), and the second at :217 (FP-075), :218 (FP-076) and :239 (FP-097). The glosses match: FP-180 is `...overwrote-the-callers-history-file-fixture-redirected-home...`, FP-075 `headless-session-denied-write-...`, FP-076 `headless-read-confined-to-cwd-...`. The second grep is quoted without its file argument.

**Evidence:** `docs/failure-patterns.md:217-218`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:322`, `docs/failure-patterns.md:328-329`

---

## Claim 4: "'Arm' names an experimental condition elsewhere, in `runs/review-arms/` and in `scripts/cross-model-review.py` and `scripts/dd-cross-model-sweep.py`, which do not run skill fixtures."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word's use in the three named places and the absence of fixture-runner references in their code; does not establish that the list is exhaustive (`scripts/lite-review.py:90` also mentions an "E2/E3 lite-arm artifact", from the `runs/review-arms/` experiments).
**Legibility-target:** for-orchestrator-synthesis

`scripts/cross-model-review.py:13` says "session experiments' headless arm (opus 5 vs 4.8), not the agentic arm"; `scripts/dd-cross-model-sweep.py:7` says "(The fourth arm," and `:81` "A sweep with a missing arm is not a successful sweep". Neither script contains `test/skills`, `generate-reports` or `fixture`, and no `.sh` or `.py` under `runs/review-arms/` names `generate-reports` or a `test/skills` fixture path (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `scripts/cross-model-review.py:13`, `scripts/dd-cross-model-sweep.py:7`, `scripts/dd-cross-model-sweep.py:81`

---

## Claim 5: `unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM` in the two older suites; commit body: "exported, it failed 29 of their 54 tests"

**Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `REPORT_ARM=no-workflow` exported, before (3147a00a) and after (HEAD, beside the `cd /` teardown lines the merges added); does not establish the count for other values of `REPORT_ARM`.
**Legibility-target:** for-orchestrator-synthesis

From `$S/suites.log` (`bats --tap <files>`):

| Tree (cwd) | REPORT_ARM | Suites | Exit | Result | Started |
|---|---|---|---|---|---|
| 3147a00a (`$S/old`) | no-workflow | generate-reports.bats | 1 | 21 ok, 28 not ok | 20:39:39Z |
| 3147a00a (`$S/old`) | no-workflow | generate-reports-web-grant.bats | 1 | 4 ok, 1 not ok | 20:40:38Z |
| 3147a00a (`$S/old`) | unset | both | 0 | 54 ok | 20:40:45Z |
| HEAD (`$R`) | no-workflow | both | 0 | 54 ok | 20:42:18Z |
| HEAD (`$R`) | no-workflow | generate-reports-arm.bats | 0 | 8 ok | 20:43:24Z |
| HEAD (`$R`) | unset | all three | 0 | 62 ok | 20:43:29Z |

28 + 1 = 29 failures out of 49 + 5 = 54.

**Evidence:** `test/generate-reports.bats:9-42`, `test/generate-reports-web-grant.bats:12-69`, `$S/suites.log`

---

## Claim 6: "a claude stub that parses the argv the generator passes for this suite's runner and refuses anything else", and "any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:8-11`, `test/generate-reports-arm.bats:26-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each refusal the comment lists and acceptance of both arms' argv; does not establish that other repeated flags are refused (a repeated `--model` exits 0, and the comment claims only `--system-prompt-file`) or that a flag taken as another flag's value is caught.
**Legibility-target:** for-orchestrator-synthesis

Both arms' argv exit 0. Exit 2 for `--unknown`, `--allowedTools WebSearch`, `--disallowedTools Bash(**)`, `--permission-mode dontAsk`, `--tools`/`--model`/`--output-format`/`--system-prompt-file` with no value, `--model ""`, an unreadable prompt file, `--system-prompt-file` twice (`given twice`), `-p --bare` and `-p "a prompt"` (`error: unexpected argument 'a prompt'`). `--tools ""` is accepted, as the generator passes it for `none`. The closing arms are `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;` and `*) echo "error: unexpected argument '$1'" >&2; exit 2 ;;` (`test/generate-reports-arm.bats:60-61`).

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/stub.log`

---

## Claim 7a: "2.1.347 exits 1 on an unknown flag"

**Location:** `test/generate-reports-arm.bats:29`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the installed CLI (2.1.357) does with an unknown flag on a subcommand; does not establish 2.1.347's exit status, nor the top-level command's on 2.1.357.
**Legibility-target:** for-orchestrator-synthesis

Blocker: CLI 2.1.347 is not installed (`claude --version` prints `2.1.357 (Claude Code)`), and this pass allows only `--help`/`--version`-type calls, so the top-level form was not run. All evidence found agrees with the claim. On 2.1.357, `claude plugin list --no-such-flag-xyz` printed `error: unknown option '--no-such-flag-xyz'` and exited 1. The committed pass-3 report, made under 2.1.347, records the same message and exit 1 for `claude --no-such-flag-xyz` (`docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm.md:538`). Nothing suggests an edit is needed.

**Evidence:** `test/generate-reports-arm.bats:29`, `docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm.md:538`, `$S/cli.log`

---

## Claim 7b: "and accepts --bare and a positional prompt", so the stub "is stricter than the real CLI"

**Location:** `test/generate-reports-arm.bats:29-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the interface `claude --help` documents on the installed 2.1.357; does not establish a completed run with either argument, or 2.1.347's own help beyond the pass-3 report's record of it.
**Legibility-target:** for-orchestrator-synthesis

`claude --help` (exit 0) prints `Usage: claude [options] [command] [prompt]`, `prompt    Your prompt`, and `--bare    Minimal mode: skip hooks ...`. The pass-3 report quotes the same usage line from 2.1.347's help. The stub refuses both (Claim 6), so it is stricter.

**Evidence:** `test/generate-reports-arm.bats:59-61`, `docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm.md:538`, `$S/cli.log`

---

## Claim 8: "It records each flag, the files in its working directory and its stdin, then prints a stream-json run when asked for one."

**Location:** `test/generate-reports-arm.bats:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers accepted calls; does not establish the record of a refused call, which stops at the refused argument.
**Legibility-target:** for-orchestrator-synthesis

Each accepted arm of the `case` writes to `$rec` (`FLAG:`, `SYSPROMPT:`, `TOOLS:`), followed by `printf 'FILES: %s\n' ...` and `{ echo 'STDIN:'; cat; } >> "$rec"`. In `$S/stub.log`, calls with `--output-format stream-json` print `{"type":"system","subtype":"init",...}` first, and calls without it print `# Report`.

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/stub.log`

---

## Claim 9a: "the two negatives cost about the same in both (dd4 0.033 vs 0.036 USD ..., skill arm first)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dd4's `total_cost_usd` in the committed transcripts at 19b702d5; does not establish run-to-run variance (one sample per cell).
**Legibility-target:** for-author

The baseline figure is rounded wrongly. The result events hold `"total_cost_usd":0.0333632` (skill arm) and `"total_cost_usd":0.0354664` (no-workflow arm). To three decimals these are 0.033 and **0.035**, not 0.036. The order and "about the same" hold. Precise version: "dd4 0.033 vs 0.035 USD". The same figure appears in the rubric's row C13 (`docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md:49`).

**Evidence:** `test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl` (result event), `test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.transcript.jsonl` (result event), `$S/cost.log`

---

## Claim 9b: "dd5 0.021 vs 0.018 USD, skill arm first"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dd5's `total_cost_usd` in the committed transcripts at 19b702d5; does not establish run-to-run variance.
**Legibility-target:** for-orchestrator-synthesis

The result events hold `"total_cost_usd":0.0213838` (skill arm) and `"total_cost_usd":0.01831` (no-workflow arm).

**Evidence:** `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl` (result event), `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl` (result event), `$S/cost.log`

---

## Claim 10: "Run mechanically, the eval's own content assertions pass only for dd2, dd4 and dd5: dd3's regex stops at the period in "**Rule it out.**", and dd1's content check is fused with the `recommend [N]` token."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fixture's non-trail assertions run with the eval's own functions on the committed baseline reports; does not mean the whole `KEY_CHECK` passes for dd2 (its trail checks fail, as the doc says), and dd3's absence check (`no_pattern`) does pass.
**Legibility-target:** for-orchestrator-synthesis

`$S/mech.log`, content assertions only: dd1 `FAIL` (`recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)`), dd2 `PASS` `PASS`, dd3 `FAIL` on `websockets?[^.]{0,160}(proxy|...)`, dd4 `PASS` `PASS` `PASS`, dd5 `PASS` `PASS` `PASS`. For dd3 the line is `| **WebSockets** | **Rule it out.** About 30% of sites strip `Upgrade`...` (dd3 baseline report :7), and `[^.]` cannot cross the period: the regex matches 0 lines as is and 1 line with only that period removed (`$S/dd3.log`). dd1's one content pattern starts with `recommend +\[?[0-9]+\]?` (`test/skills/divergent-design/expected-verdicts.bash:34`), so the Postgres pick cannot match without a numbered recommendation.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:32-52`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:7`, `$S/mech.log`, `$S/dd3.log`

---

## Claim 11: "Read by hand, each baseline report also meets the content half of its fixture's `KEY_CHECK` (the Postgres pick, Moment pruned and not recommended, WebSockets tied to the proxy and not recommended, "receive")"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content each named check asks for, read in the five baseline reports; does not establish the reports' technical correctness.
**Legibility-target:** for-orchestrator-synthesis

dd1 :1 "Use the Postgres-backed queue"; dd2 :7 "**74 KB** (your own measurement) | Out." with date-fns "**Recommended.**" (:10); dd3 :7 "**Rule it out.** About 30% of sites strip `Upgrade`" with SSE recommended (:1); dd5 :1 "Unable to receive payment confirmation". dd4, which the parenthesis does not list, holds ten themes and no option matrix (paraphrased — no quote available because it is the shape of a 51-line report).

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:1`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:7-10`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:1-7`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.report.md:1`

---

## Claim 12: commit body: "a failed claude run still writes <fixture>.report.md (generate-reports.bash:332-348), so skill_has_reports stays true and the eval fails the fixture on its .failed marker. This corrects the body of 3147a00a, which called that gap deferred."

**Location:** `test/skills/generate-reports.bash:332-348` (commit 19b702d5 body)
**Type:** Error-handling / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers skill-arm runs where `claude` started and exited non-zero, with and without a transcript; does not cover a generator that aborts before `claude` starts (e.g. `fixture_base` failing), which leaves `.failed` but no report.
**Legibility-target:** for-orchestrator-synthesis

The redirect creates the file whatever the exit status, `) > "$out_path" 2>/dev/null || rc=$?` (:336), and a transcript run falls back to an empty one, `> "$report_path" 2>/dev/null || : > "$report_path"` (:348) (excerpt ends :348; enclosing `generate_one` continues to the empty-report warning — read). With every fixture failing, all four variants (transcript on/off, stub printing text or nothing) left `tc-1.txt.report.md` in place, and `$S/failed.log` shows `skill_has_reports rc=0`, `Generation failed for tc-1.txt: claude exited 1` and `load_eval_report rc=1`. An empty report counts too, since `skill_has_reports` tests `-f`. The observer is `load_eval_report`, which returns 1 on the marker (`test/skills/eval-helpers.bash:64-68`). 3147a00a's body does say "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Evidence:** `test/skills/generate-reports.bash:328-348`, `test/skills/runner-contract.bash:144-151`, `test/skills/eval-helpers.bash:52-75`, `$S/failed.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9a** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`): dd4's baseline cost is 0.0354664 USD, which rounds to 0.035, not 0.036.

### Unverifiable
- **Claim 7a** (`test/generate-reports-arm.bats:29`): needs CLI 2.1.347 (2.1.357 is installed) and a top-level call with an unknown flag; all available evidence agrees with exit 1.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes, all eight listed claims checked
- Out of scope: `test/generate-reports-web-grant.bats:23-25` still says its stub "exits 2, as a real CLI usage error would", the wording this commit corrected in the arm suite; that line is outside the scoped diff
- Escalate: nothing
- Decisions I made: execution logs stay in scratch, because this pass may write only this report into the checkout; the top-level unknown-flag call was not run, because only help/version-type `claude` calls were allowed
