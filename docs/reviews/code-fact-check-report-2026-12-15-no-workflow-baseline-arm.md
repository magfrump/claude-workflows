# Code Fact-Check Report

**Commit:** 9bcb7e1f
**Replication:** k=3
**Repository:** claude-workflows (worktree `wt-2026-12-15-no-workflow-baseline-arm`)
**Scope:** `git diff 3147a00a..19b702d5` (one commit, 4 files, +12/-12) and its commit body, as the lines stand at HEAD 9bcb7e1f; pass 4, limited by the owner (Q-479) to the lines no earlier pass had reviewed
**Checked:** 2026-12-23
**Total claims checked:** 20
**Summary:** 14 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Merged most-severe-wins from this pass's three replicates (`code-fact-check-report-r1-`, `-r2-` and `-r3-2026-12-15-no-workflow-baseline-arm.md`). `$S`, `$W` and the E-numbers in a claim are defined in the header of the replicate its text comes from: Claims 2, 3, 8, 11 and 16 from r3, the rest from r1. The three older replicate files ending `-arm-r1.md` to `-arm-r3.md`, and this file's earlier content (git history), belong to pass 3.

---

## Claim 1: "("Arm" names an experimental condition elsewhere, in `runs/review-arms/` and in `scripts/cross-model-review.py` and `scripts/dd-cross-model-sweep.py`, which do not run skill fixtures.)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:11`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named places; does not establish that the list is exhaustive (the sentence no longer says "only").
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "does not establish that the list is exhaustive"; r2: "`scripts/lite-review.py:90` also mentions an "E2/E3 lite-arm artifact""; r3: "archived scripts such as `archive/benchmark/scripts/review-arms.py` also use the word"

`session experiments' headless arm (opus 5 vs 4.8), not the agentic arm` (`scripts/cross-model-review.py:13`); `guard: archival one-shot, max_tokens 48000 x 3 models. (The fourth arm,` (`scripts/dd-cross-model-sweep.py:7`) and `# A sweep with a missing arm is not a successful sweep` (`:81`). Neither script, nor any `.sh`, `.py` or `.bash` file under `runs/review-arms/`, names `generate-reports` or `test/skills/` (paraphrased — no quote available because the claim covers absence of matching `rg` results).

**Evidence:** `scripts/cross-model-review.py:13`, `scripts/dd-cross-model-sweep.py:7`, `scripts/dd-cross-model-sweep.py:81`


---

## Claim 2: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named consumers and the two line references at both 19b702d5 and HEAD; does not cover suites whose REPORT_PATH an operator sets by hand.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "`check_report_stamp` reads the `.stamp`, not the report"; r1+r2: "does not cover `.gitignore` or the pr-prep size gate, which match the directory by path but read no report"

The access is by exact fixture name in all three, but `check_report_stamp` reads the stamp, not the report: `local stamp="$sk/$skill/output/$fixture.stamp" now old changed=""` (`test/skills/runner-contract.bash:259`, in `check_report_stamp`; excerpt ends inside the function; the remainder compares stamp lines and never opens a report — read). The other two match: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"` (`test/skills/eval-helpers.bash:55`) and `local report="$sk/$skill/output/$fixture.report.md"` (`test/skills/helpers.bash:42`). Precise version: "reads `output/<fixture>.report.md` (or, for `check_report_stamp`, `.stamp`) by exact fixture name". The conclusion is unaffected. This wording predates 19b702d5; the commit rewrote the line's second half.

**Evidence:** `test/skills/eval-helpers.bash:55`, `test/skills/helpers.bash:42`, `test/skills/runner-contract.bash:259`


---

## Claim 3: "only `skill_has_reports` globs `output/*.report.md`. As first written it could have been made true by a baseline-only skill ...; review pass 1 made it skip `*.no-workflow.report.md`, so no baseline report can make it true."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every glob over the output directory outside `docs/`, `archive/` and `runs/`, the function's history, and its result with baseline-only output; does not cover files placed in `output/` by hand under other names.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "does not cover a baseline report renamed by hand"

The only code glob found is `for f in "$1/$2/output/"*.report.md; do` followed by `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:146-147`; excerpt ends :147; enclosing `skill_has_reports()` continues to :151 — read). At 0f0912f1 the function had no `continue` line; `git log -S` puts it in a4d677a8, "close review pass 1 on the no-workflow arm". Test 8, "skill_has_reports counts skill-arm reports, never no-workflow ones", passes. A fixture whose own name ends in `.no-workflow` is refused before a run (test 7 passes), so a baseline report always carries the skipped suffix.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:209-219`, `$S/suite-arm2.log`


---

## Claim 4: "Grep used: ... (hits FP-180, FP-186, FP-187; FP-180 is an unrelated hit on "fixture", a test that overwrote a history file), plus `grep -inE 'claude-p|headless|subscription'` (hits FP-075, FP-076, FP-097; FP-075 and FP-076 are headless write and read confinement ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP entries each grep returns on `git show 19b702d5:docs/failure-patterns.md`; the first grep also returns two vocabulary lines (42, 122) that are not FP entries.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "does not count two vocabulary lines the first grep also matches (:42, :122), which are not FP entries"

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
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "one run per cell; does not establish a stable cost"; r2: "dd5 0.021 vs 0.018" separately Verified (its Claim 9b); r2: rubric row C13 repeats the 0.036 figure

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish the reports' technical correctness"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "does not mean the whole KEY_CHECK passes for dd2 (its trail checks fail)"; r1+r2: "dd3's separate `no_pattern` check passes"

E3, content checks only: dd1 `recommend +\[?[0-9]+...(postgres|...)` FAIL; dd2 `moment...` PASS and its `no_pattern` PASS; dd3 `websockets?...` FAIL and its `no_pattern` PASS; dd4 all three PASS; dd5 all three PASS.

Both mechanisms hold. dd3's pattern is `websockets?[^.]{0,160}(proxy|proxies|upgrade|30 ?%|strip|...)` (`test/skills/divergent-design/expected-verdicts.bash:42`), and `[^.]` cannot cross the period: the report has 0 matching lines as committed and 1 with that period removed. dd1's only content check is `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)` (`:34`); its report has 8 lines naming Postgres or SKIP LOCKED and none with `recommend` followed by a number.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`, `test/skills/eval-helpers.bash:439-465`, `$S/content.log`


---

## Claim 8: "It fails the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow) by construction: it never saw them."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full, unmodified `KEY_CHECK` on the five baseline reports; does not affect Claim 5a or the doc's per-cluster conclusions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=— · r3=Mostly accurate
**Replicate annotations:** r1 (Verified, scoped to dd1-dd3): "the two negatives have no trail half, only checks that the trail is absent, and those pass"

"It" is each baseline report. That is right for the three routed fixtures and wrong for the two negatives, whose trail half checks for absence: `no_pattern:step 1 +diverge;;no_pattern:recommend +\[[0-9]+\]` (`expected-verdicts.bash:48` and `:52`). Not having seen the workflow makes them pass it. Graded by the unmodified eval, the baseline reports give `not ok 1`, `not ok 2`, `not ok 3`, `ok 4`, `ok 5`. Precise version: "The three routed reports fail the trail half by construction; dd4 and dd5 pass the whole eval, because their trail checks require the trail to be absent." The sentence predates 19b702d5, but it is on the line that commit rewrote, and the inserted sentence now separates "It" from its subject.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`, `$S/content.log`


---

## Claim 9: "against a claude stub that parses the argv the generator passes for this suite's runner and refuses anything else" / "every flag the generator passes for this suite's runner (no web grant, no deny-record flags), with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:8-10`, `test/generate-reports-arm.bats:26-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's accepted and refused argvs listed here; it does not check flag order, a missing `-p`, a repeat of a flag other than `--system-prompt-file` (`--model a --model b` exits 0), or a flag swallowed as another flag's value.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "does not check a repeat of a flag other than `--system-prompt-file`, or a flag swallowed as another flag's value"; r1: "does not check flag order, a missing `-p`"; r3: "does not cover the failure test's own one-line stub"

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
**Replicate verdicts:** r1=Unverifiable (compound) · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: "the installed CLI is 2.1.357, not 2.1.347"; all available evidence agrees with the comment; r3: "does not affect the stub or any test, since the generator treats every non-zero status alike"

Blocker: 2.1.347 is no longer installed (`claude --version` prints `2.1.357 (Claude Code)`), and this pass may not start a `claude` run beyond `--help` and `--version`, so the top-level unknown-flag case was not run. Everything available agrees with the claim:

- 2.1.357's help shows `Usage: claude [options] [command] [prompt]` and lists `--bare   Minimal mode: ...`.
- On 2.1.357 a subcommand usage error, `claude mcp --bogus-flag`, printed `error: unknown option '--bogus-flag'` and exited 1.
- The previous pass's fact-check ran `claude --no-such-flag-xyz` on 2.1.347 and recorded exit 1 (its Claim 25).

To verify: run that command on a 2.1.347 install. The comment names its version, so the upgrade does not make it stale.

Provenance: `timeout 20 claude mcp --bogus-flag </dev/null`, exit 1, and `claude --help`, both with cwd the worktree root, 2026-12-23 before 12:39 -08:00; the deciding output is quoted above, not saved to a file.

**Evidence:** `test/generate-reports-arm.bats:29-30`, `docs/reviews/code-fact-check-report-2026-12-15-no-workflow-baseline-arm.md:526-540`


---

## Claim 11: "[the real CLI] accepts --bare and a positional prompt"; the stub "is stricter than the real CLI"

**Location:** `test/generate-reports-arm.bats:29-31`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the documented interface of the installed CLI 2.1.357; does not establish it on 2.1.347 beyond the previous pass's record, nor that a `--bare` run succeeds under subscription auth.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "covers the documented interface of the installed CLI 2.1.357"; r3: "nor that a `--bare` run succeeds under subscription auth". Winning verdict by rule: Unverifiable

`claude --help` (cwd `$W`, exit 0, 2026-12-23T20:38Z) prints `Usage: claude [options] [command] [prompt]`, lists `prompt    Your prompt` under Arguments, and lists `--bare    Minimal mode: skip hooks ...`. The stub refuses both (Claim 7a), so it is stricter on those two points. Confidence is medium because the version differs and the help text, not a run, is the evidence.

**Evidence:** `test/generate-reports-arm.bats:59-61`, `$S/stub.log`


---

## Claim 12: "It records each flag, the files in its working directory and its stdin, then prints a stream-json run when asked for one."

**Location:** `test/generate-reports-arm.bats:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main stub's record and output; does not cover the replacement stub in the failed-run test.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "does not cover the replacement stub in the failed-run test"; r2: "does not establish the record of a refused call, which stops at the refused argument"

Every accepting case arm appends to `$rec`, then `printf 'FILES: %s\n' ...` and `{ echo 'STDIN:'; cat; } >> "$rec"` run, and `if [ -n "$stream" ]; then` prints an init and a result event (`test/generate-reports-arm.bats:64-71`). The suite's tests read all three back and pass 8/8 in E1.

**Evidence:** `test/generate-reports-arm.bats:33-72`, `$S/head-unset.tap`


---

## Claim 13: "The two older generator suites now unset REPORT_ARM, as they unset CLAUDE_MODEL and CLAUDE_FLAGS: exported, it failed 29 of their 54 tests."

**Location:** commit 19b702d5 body; `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `REPORT_ARM=no-workflow` before and after the fix, and an invalid value after it; does not count failures for an invalid value before the fix.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not count failures for an invalid value before the fix"; r2+r3: "does not cover other values of REPORT_ARM"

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

## Claim 14: "a failed claude run still writes <fixture>.report.md (generate-reports.bash:332-348), so skill_has_reports stays true and the eval fails the fixture on its .failed marker."

**Location:** commit 19b702d5 body
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a skill-arm run in which `claude` itself fails, with transcripts on and off; does not cover a generator abort before `claude` starts (for example a failing `fixture_base`), which leaves a `.failed` marker and no report.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "does not cover a generator abort before `claude` starts (e.g. a failing `fixture_base`), which leaves `.failed` and no report"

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

## Claim 15: "This corrects the body of 3147a00a, which called that gap deferred."

**Location:** commit 19b702d5 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of 3147a00a's body; does not check that commit's other statements.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r3: "does not cover other documents that may repeat the old premise"

3147a00a's body says: "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Evidence:** `git show -s 3147a00a`


---

## Claim 16: "Final confirming pass (k=3, full branch at 3147a00a): no red; these fix its amber and green rows."

**Location:** commit 19b702d5 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's pass-3 rows and their status; does not re-judge the findings themselves.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

k=3, the 3147a00a scope and "no red" match the rubric (`Fact-check runs: 1, 1, 3`; Must Fix `None.`). Not every row was fixed: pass-3 amber A7 is `Acknowledged`, and pass-3 greens C16, C17 and C18 are `Won't-Fix`. Precise version: "these fix its amber and green rows except A7 (acknowledged) and C16-C18 (won't fix)". The rubric already records this, so there is nothing to act on beyond the commit wording, and the loop does not rewrite history.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md`


---

## Submitted Claims

## Claim 17: "with REPORT_ARM exported as an invalid value (`bogus`), the three generator suites pass at HEAD."

**Submitted by:** security-reviewer, api-consistency-reviewer
**Legibility-target:** security-reviewer, api-consistency-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-arm.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one serial run of the three suites at 9bcb7e1f with `REPORT_ARM=bogus` exported; does not establish the result for other invalid values, for exported CLAUDE_MODEL or CLAUDE_FLAGS, for `--jobs` runs, or for other suites that call the generator.

P1 printed the plan line `1..62`, with 62 `ok` lines, 0 `not ok` lines and exit 0. All three suites drop the variable in `setup()` with the same line:

```bash
# test/generate-reports.bats:18, test/generate-reports-web-grant.bats:18, test/generate-reports-arm.bats:21
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```
(one line of each `setup()`; the rest of all three was read.)

The control shows the line is what makes them pass. With the 3147a00a versions of the two older suites, which lack `REPORT_ARM` on that line, P2 printed `1..54`, 2 `ok` and 52 `not ok`, exit 1. The generator refuses the value when it does arrive:

```bash
# test/skills/generate-reports.bash:140-143
  *)
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
    exit 1
    ;;
```
(excerpt is the last arm of the `case` at :137-144, read.)

**Evidence:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-arm.bats:21`, `test/skills/generate-reports.bash:136-144`, `SUB/bogus-bats.txt`, `SUB/bogus-control-3147a00a.txt`

---

## Claim 18: "CLAUDE_MODEL, CLAUDE_FLAGS and REPORT_ARM are the only CLAUDE_* or REPORT_ARM variables test/skills/generate-reports.bash reads from the caller's environment."

**Submitted by:** api-consistency-reviewer
**Legibility-target:** api-consistency-reviewer
**Location:** `test/skills/generate-reports.bash:122-125`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator and everything it loads (`runner-contract.bash`, `transcript.jq`, every committed `runner.bash`); does not establish which CLAUDE_* variables the `claude` child process reads from the environment it inherits, nor that no variable outside the CLAUDE_*/REPORT_ARM names affects a run (PATH and TMPDIR do).

The generator's reads of the three variables:

```bash
# test/skills/generate-reports.bash:136
REPORT_ARM="${REPORT_ARM:-skill}"
# test/skills/generate-reports.bash:183
if [ "$FIXTURE_BASH" = "deny-record" ] && [ -n "${CLAUDE_FLAGS:+${CLAUDE_FLAGS//[[:space:]]/}}" ]; then
# test/skills/generate-reports.bash:250-251
  if [ -n "${CLAUDE_MODEL:-}" ]; then
    model_args=(--model "$CLAUDE_MODEL")
# test/skills/generate-reports.bash:335
      ${CLAUDE_FLAGS:-} \
```
(single lines from a file read in full, :1-449; `generate_one` runs :214-407.)

There is no other read (paraphrased — no quote available because the claim covers absence of code): `grep -nE 'CLAUDE_|REPORT_ARM'` over the generator, `runner-contract.bash`, `transcript.jq` and all `test/skills/*/runner.bash` finds only these three names, all in the generator. A grep of the shell files for indirect reads (`${!`, `printenv`, `env`, `compgen`, `declare -n`, `eval`) finds only prose and `echo` text, and `transcript.jq` uses neither `$ENV` nor `env`. The header's "Environment:" list (:121-125) names the same three.

**Evidence:** `test/skills/generate-reports.bash:121-125`, `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:161-164`, `test/skills/generate-reports.bash:183-184`, `test/skills/generate-reports.bash:250-251`, `test/skills/generate-reports.bash:335`, `test/skills/runner-contract.bash:27-33`

---

## Claim 19: "the merges of main added only a comment and `cd /` to the two older suites' teardown(); the unset in setup() runs before any generator call."

**Submitted by:** api-consistency-reviewer
**Legibility-target:** api-consistency-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports.bats:44-50`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-web-grant.bats:71-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole 19b702d5..HEAD diff of the two suite files and the order of `unset` and generator calls within them; does not establish what the merges changed elsewhere (six files under `test/skills/` differ, none of them the generator, its contract or `transcript.jq`), nor whether the added comment's account of the getcwd warning is right.

P3 shows one hunk per file, identical in content, four lines added and none removed:

```diff
 teardown() {
+  # Leave the dir before removing it: bats runs rm after teardown, and an rm
+  # that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd()
+  # failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning).
+  cd /
   rm -rf "$TEST_TMPDIR"
 }
```

They came in with 49977f32 through the merge 9bcb7e1f. `teardown()` runs after each test body, so `cd /` cannot affect the `unset`.

In both files the `unset` is at line 18, inside `setup()`, which bats runs before each test. `setup()` only assigns the generator's path before it:

```bash
# test/generate-reports.bats:14-18 (web-grant:17-18 has the same GEN and unset lines)
  GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"
  # The caller's environment must not reach the argv under test, and the stub
  # lists its working directory, which must not be the repo root (395k files
  # there made this suite take 10-14 s).
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```
(excerpt ends :18; enclosing `setup()` continues to :42, and to :69 in the web-grant suite — read; neither remainder calls the generator.)

Every `bash "$GEN"` call is in a test body, and neither file has a `setup_file` or top-level generator call (paraphrased — no quote available because the claim covers absence of code; both files were read in full). Some tests then set CLAUDE_MODEL or CLAUDE_FLAGS for a single call on purpose, for example `CLAUDE_MODEL="m" CLAUDE_FLAGS="--verbose" run bash "$GEN" demo` in the web-grant suite.

**Evidence:** `test/generate-reports.bats:9-50`, `test/generate-reports-web-grant.bats:12-77`, `SUB/merge-diff.txt`

---

## Claim 20: "adding REPORT_ARM to the existing `unset` line starts no process and adds no measurable time to either suite's setup()."

**Submitted by:** performance-reviewer
**Legibility-target:** performance-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cost of the extra name on the `unset` line, measured in an isolated loop; does not establish the total time of either `setup()` or suite, which was not compared before and after.

`unset` runs inside the shell: `type unset` prints `unset is a shell builtin`, and the changed line has no substitution or pipe that could fork:

```bash
# line 18 of both suites
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```

P4 timed 200,000 iterations of each form, two rounds, each iteration also exporting REPORT_ARM:

| Form | Round 1 | Round 2 |
|---|---|---|
| two names | 7,836 ns | 8,350 ns |
| three names | 8,954 ns | 8,682 ns |

The added name costs about 0.3 to 1.1 microseconds, no larger than about twice the 0.5 microsecond spread between the two-name rounds. It runs once per test. The same `setup()` starts several processes, among them `mktemp`, `mkdir`, `cp` and `chmod` (`test/generate-reports.bats:10-13`, `:40`), so the addition cannot be seen in its time.

"Starts no process" rests on the builtin and the line's text; `strace` is not installed, so no system-call trace was taken.

**Evidence:** `test/generate-reports.bats:9-42`, `test/generate-reports-web-grant.bats:12-69`, `SUB/unset-bench.bash`, `SUB/unset-bench.txt`

(`SUB/` and P1-P4 are defined in `code-fact-check-submitted-claims-2026-12-15-no-workflow-baseline-arm.md`.)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (research doc:86): dd4's baseline cost, 0.0354664 USD, rounds to 0.035, not 0.036.
- **Claim 8** (research doc:100): only the three routed baseline reports fail the trail half; dd4 and dd5 pass the whole eval, because their trail checks require the trail to be absent.
- **Claim 2** (research doc:43): `check_report_stamp` reads `<fixture>.stamp`, not `<fixture>.report.md`.
- **Claim 16** (commit 19b702d5 body): A7 was acknowledged and C16-C18 were won't-fix, so not every row was fixed.

### Unverifiable
- **Claims 10 and 11** (`test/generate-reports-arm.bats:29-30`): the comment names CLI 2.1.347; 2.1.357 is installed. All available evidence agrees with the comment.

## Escalations

- `test/generate-reports-web-grant.bats:7-8`, `:23-25` (r1, r2, r3; addressee: orchestrator): unchanged lines outside the scope still say that suite's stub exits 2 "as a real CLI usage error would", the wording 19b702d5 corrected in the arm suite.
- `test/generate-reports-arm.bats` teardown (r3; addressee: orchestrator): it lacks the `cd /` that main added to its two siblings (49977f32), so it prints 8 `getcwd() failed` lines a run in a Claude Code shell.

## Verdict stability

16 clusters. Surfaced by two or more replicates: 15; all agreed: 12; disagreed: 3 (Claim 2: V/V/MA; Claim 8: V/-/MA; Claim 11: U/V/V). Agreement 12/15 = 80%. Claim 16 is a single-replicate detection.
