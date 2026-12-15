Commit: 3147a00a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm (branch feat/no-workflow-baseline-arm)
**Scope:** full branch `git diff 9c29f339...3147a00a`: `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, `test/generate-reports-arm.bats`, `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, the committed `test/skills/divergent-design/output/*` run outputs (as evidence), and the commit bodies of `9c29f339..3147a00a`. `docs/reviews/*` excluded (this loop's own artifacts).
**Checked:** 2026-12-15
**Total claims checked:** 35
**Summary:** 29 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern (no claim asserts a non-existent symbol, flag or API).

Execution logs (captured outside the repo, per the brief's "modify no repo file except your report"), all under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-3/fc-r1-114980/` (abbreviated `$S` below):

| ID | Command | cwd | Exit | Timestamp (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/generate-reports-arm.bats` | worktree root | 0 (8/8 ok) | 2026-12-15T01:06:54Z | `$S/bats-arm.out` |
| E2 | `timeout 60 python3 -I $S/tok.py` (sums each transcript's last `result` event) | worktree root | 0 | 2026-12-15T01:07Z | `$S/tok.out` |
| E3 | `timeout 300 bats test/skills/divergent-design-eval.bats` | worktree root | 0 (5/5 ok, 5 harness warnings) | 2026-12-15T01:08:16Z | `$S/dd-eval.out` |
| E4 | `timeout 60 scripts/confine-tests.sh --probe` | worktree root | 3 | 2026-12-15T01:08:23Z | `$S/confine.out` |
| E5 | `timeout 60 bash $S/probe-failed.sh $S` (generator copy in a temp tree, `claude` stub that exits 1, transcript on and off, then `skill_has_reports`) | `$S` | 0 | 2026-12-15T01:08Z | `$S/probe-failed.out` |
| E6 | `timeout 30 python3 -I $S/turn.py` (max per-assistant-turn input+cache tokens) | `test/skills/divergent-design/output` | 0 | 2026-12-15T01:07Z | printed inline in this session; formula: max over assistant events of `input_tokens + cache_read_input_tokens + cache_creation_input_tokens` |

Token formula used for E2 (stated per brief item 5): per transcript, take the last `type=="result"` event; output = `usage.output_tokens`; input+cache = `usage.input_tokens + usage.cache_read_input_tokens + usage.cache_creation_input_tokens`; total = sum of both; turns = `num_turns`; cost = `total_cost_usd`; tool calls = count of `tool_use` items in `assistant` events. Arm = `.no-workflow.` in the file name.

No probe process remains: every command ran in the foreground under `timeout` and exited; E5 deleted its own temp tree.

---

## Claim 1: "The skill's `SKILL.md` is passed as `--system-prompt-file` ... Every run has `--strict-mcp-config --restricted --safe-mode`, a `--tools` allowlist with no write tool, and no `--bare`. Transcript runs are judged by the exit code and the stream's result event (`is_error`)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the argv the generator builds and its failure verdict for transcript runs; does not establish the real CLI's interpretation of those flags (only the generator's comments and the run outputs speak to that).
**Legibility-target:** for-orchestrator-synthesis

`test/skills/generate-reports.bash:270-274`:
```bash
local -a claude_args=(-p)
if [ "$REPORT_ARM" = skill ]; then
  claude_args+=(--system-prompt-file "$SKILL_FILE")
fi
claude_args+=(--strict-mcp-config --restricted --safe-mode)
```
(excerpt ends :274; enclosing `generate_one()` continues to :407 — read). `--tools "$TOOLS_ARG"` is added at `:282`; `--bare` appears nowhere in the argv (paraphrased — no quote available because the claim covers absence of code: no `--bare` element in `claude_args` across `:270-290`). The failure verdict: `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:338`) and `error) failure="the result event is an error" ;;` (`:357`). The no-write property is enforced by `RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)` (`test/skills/runner-contract.bash:16`).

**Evidence:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:337-360`, `test/skills/runner-contract.bash:16`

---

## Claim 2: "There was no notion of an 'arm' in the runner ... ('Arm' exists only in `runs/review-arms/`, the code-review experiments, which use their own scripts.)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:34`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base commit's runner and other uses of "arm" in `scripts/`; does not establish anything about the meaning of "arm" in those other scripts beyond their existence.
**Legibility-target:** for-author

The operative half holds: at 9c29f339, `git grep -i '\barm\b' -- test/skills` hits only a generated test-strategy report's prose ("the retryable arm"), not the runner (paraphrased — no quote available because the claim covers absence of code in `test/skills/generate-reports.bash` at the base). The parenthetical "exists only in `runs/review-arms/`" is too broad: experiment arms are also named in `scripts/` at the base, e.g. `scripts/dd-cross-model-sweep.py:81` `# A sweep with a missing arm is not a successful sweep` and `scripts/cross-model-review.py:13` `session experiments' headless arm (opus 5 vs 4.8), not the agentic arm`. Precise version: "no arm in the fixture runner; other experiments (`runs/review-arms/`, `scripts/dd-cross-model-sweep.py`, `scripts/cross-model-review.py`) use their own arms and scripts."

**Evidence:** `scripts/dd-cross-model-sweep.py:7`, `scripts/dd-cross-model-sweep.py:81`, `scripts/cross-model-review.py:13`, `scripts/lite-review.py:52`

---

## Claim 3: "There are no RPI fixtures. No `test/skills/research-plan-implement/` directory, runner or expected-verdicts exists (`rg --files test/skills | rg -i 'rpi|research-plan'` is empty)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:36`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worktree at 3147a00a; does not establish whether RPI fixtures exist on other branches or in other repos.
**Legibility-target:** for-orchestrator-synthesis

Ran the quoted command in the worktree root at 2026-12-15T01:07Z: no output, exit 1 (paraphrased — no quote available because the claim covers absence: zero matching paths). The runner list (`rg -n 'FIXTURE_TOOLS=' test/skills/*/runner.bash`) shows 23 runners and none for research-plan-implement.

**Evidence:** `test/skills/` (directory listing); command output shown inline in this session (`rpi exit 1`)

---

## Claim 4: "The skill arm's argv, file names and stamp format are unchanged; its stamps' informational `harness` line does change, as for any edit to a generator code line, which only warns (a stamp's `runner` line gates freshness, so `test/skills/divergent-design/runner.bash` is not edited)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:40`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill arm's argv order, its `${fixture}` file stems (empty `ARM_SUFFIX`), `REPORT_STAMP_FORMAT`, the harness-hash behaviour and the runner-line gate; does not establish that the generated content of a skill-arm run is unchanged (that would take a paid re-run).
**Legibility-target:** for-orchestrator-synthesis

Base argv was `(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)` (diff `-` line in the shared block); the new code builds the same sequence for `skill` (`test/skills/generate-reports.bash:270-274`, quoted in Claim 1). `skill) ARM_SUFFIX="" ;;` (`:138`) keeps `"$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` (`:219`) equal to the old names. `REPORT_STAMP_FORMAT="format 2"` (`test/skills/runner-contract.bash:205`) is unchanged. The harness hash drops comment and blank lines: `grep -vE '^[[:space:]]*(#|$)' "$f"` (`runner-contract.bash:194`, inside `_stamp_harness_hash` `:189-199` — read). `check_report_stamp` gates only `grep -E '^(skill|runner|fixture) '` (`:271-272`) and warns on harness (`:279-281`). E3 shows exactly that: 5/5 ok, each with `# WARNING: ... the shared harness ... changed since generation; not a failure.`

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:218-239`, `test/skills/runner-contract.bash:189-205`, `test/skills/runner-contract.bash:257-282`, `$S/dd-eval.out`

---

## Claim 5: "Fail closed (constraint H2, gates refuse loudly): an unknown `REPORT_ARM` refuses before any run and names the value."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:42` (same claim in `test/skills/generate-reports.bash:119`, commit 0f0912f1 body)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers values `baseline`, `"no-workflow "` and `Skill` (the bats cases) and the code path for any non-matching value; does not establish behaviour for an unset-vs-empty distinction beyond `${REPORT_ARM:-skill}` (an empty value becomes `skill`, by design).
**Legibility-target:** for-orchestrator-synthesis

`test/skills/generate-reports.bash:140-142`:
```bash
  *)
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
    exit 1
```
This runs at top level before `mkdir -p "$OUTPUT_DIR"` (`:212`) and before any `generate_one` call. E1 test 6 ("an unknown REPORT_ARM is refused before any run, naming the value") passed: it asserts status 1, the named value, no stub call recorded, and no output files.

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/generate-reports-arm.bats:183-194`, `$S/bats-arm.out`

---

## Claim 6: "The skill tool is not in `--tools` in either arm, so no skill can load in the baseline."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the divergent-design runner and all 10 committed transcripts' init events; does not establish that the CLI could not inject skill text by some route other than the Skill tool (the init event still lists bundled `skills`, see Claim 26).
**Legibility-target:** for-orchestrator-synthesis

`FIXTURE_TOOLS="Read,Grep,Glob"` (`test/skills/divergent-design/runner.bash:13`). E2 printed each transcript's init `tools`: all ten are `['Glob', 'Grep', 'Read']`.

**Evidence:** `test/skills/divergent-design/runner.bash:13`, `test/skills/divergent-design/output/*.transcript.jsonl:1`, `$S/tok.out`

---

## Claim 7: "`.gitignore` already admits `*.report.md`, `*.stamp`, `*.failed`, `*.transcript.jsonl`" / "`.gitignore` excludes `output/*` and only re-admits top-level files"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:62-63`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ignore patterns; does not establish git's handling of every nested-path edge case (the `*` in the re-admit patterns does not cross `/`, which is standard gitignore semantics).
**Legibility-target:** for-orchestrator-synthesis

`.gitignore:9-13`:
```
test/skills/*/output/*
!test/skills/*/output/*.report.md
!test/skills/*/output/*.stamp
!test/skills/*/output/*.failed
!test/skills/*/output/*.transcript.jsonl
```
`<fixture>.no-workflow.report.md` matches `*.report.md`; the committed `.no-workflow.*` files are tracked (they appear in the branch diff).

**Evidence:** `.gitignore:8-13`

---

## Claim 8a: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`); only `skill_has_reports` globs `output/*.report.md`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers shell/bats/python consumers under `test/`, `scripts/` and `hooks/`; does not establish what non-code tooling (e.g. a human `ls`) does.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/eval-helpers.bash:55`: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"`. `test/skills/helpers.bash:42`: `local report="$sk/$skill/output/$fixture.report.md"`. `check_report_stamp`: `local stamp="$sk/$skill/output/$fixture.stamp"` (`runner-contract.bash:259`). The only glob over reports: `for f in "$1/$2/output/"*.report.md; do` (`runner-contract.bash:146`); a repo-wide `rg` for `output/` globs in `*.{bash,sh,bats,py}` found no other report glob (paraphrased — no quote available because the claim covers absence of other glob sites).

**Evidence:** `test/skills/eval-helpers.bash:53-60`, `test/skills/helpers.bash:39-46`, `test/skills/runner-contract.bash:144-151`, `test/skills/runner-contract.bash:257-260`

---

## Claim 8b: "and it can only be made true by a baseline-only skill, which does not exist (DD has skill-arm reports)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `skill_has_reports` as of 3147a00a; does not establish anything about the separate `.failed` gap (Claim 21).
**Legibility-target:** for-author

The sentence was true at 0f0912f1, when the glob counted no-workflow reports. Since a4d677a8 the function skips them: `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:147`). A baseline-only skill can no longer make it true at all; E1 test 8 ("skill_has_reports counts skill-arm reports, never no-workflow ones") passed. What the code does now: no-workflow reports never affect `skill_has_reports`, so the "effect of (a)" paragraph's residual risk is gone, not merely absent in practice. The doc's line 168 already says the reports "stopped counting", so line 66 and line 168 disagree.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:208-218`, `$S/bats-arm.out`

---

## Claim 9: "Failure-pattern grep: FP-097, FP-186, FP-187 ... Grep used: `grep -inE 'generate-reports|system-prompt|runner\.bash|fixture|stamp|baseline|--bare|strict-mcp' docs/failure-patterns.md`, plus `grep -inE 'claude-p|headless|subscription'` (FP-075, FP-076 ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-75`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the two quoted greps return at 3147a00a and that each named FP exists with the stated subject; does not establish the relevance judgement on unlisted hits.
**Legibility-target:** for-author

Re-ran both greps (2026-12-15T01:08Z). The first returns FP-180, FP-186, FP-187; the second returns FP-075, FP-076, FP-097 (paraphrased — no quote available because the claim is about grep output; the IDs are extracted with `grep -oE 'FP-[0-9]+'`). So FP-097 comes from the second grep, not the first, and FP-180 (`docs/failure-patterns.md:322`, `symptom:test-that-types-into-an-interactive-bash-overwrote-the-callers-history-file...`) is a hit the line neither lists nor dismisses. Each named entry exists with the subject given: FP-097 `symptom:bare-headless-mode-ignores-oauth-token` (`:239`), FP-186 `symptom:negative-eval-fixture-red-...-read-as-skill-drift` (`:328`), FP-187 `symptom:eval-fixture-expected-runway-in-days-fails-on-later-runs-model-counts-from-its-environment-date` (`:329`), FP-075 `headless-session-denied-write` (`:217`), FP-076 `headless-read-confined-to-cwd` (`:218`). Precise version: list FP-180 as a hit judged irrelevant (an interactive-bash HISTFILE fixture), or attribute FP-097 to the second grep.

**Evidence:** `docs/failure-patterns.md:217-218`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:322`, `docs/failure-patterns.md:328-329`

---

## Claim 10: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 2026-12-15T01:08:23Z; does not establish the result on a host with a confinement primitive (time-varying: depends on the environment).
**Legibility-target:** for-orchestrator-synthesis

E4: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (quoted from `$S/confine.out:1`).

**Evidence:** `scripts/confine-tests.sh`, `$S/confine.out`

---

## Claim 11: "One run per fixture per arm: 10 `claude -p` calls on 2026-12-14, CLI 2.1.347, model `claude-opus-5-5` ... All ten result events have `is_error: false`; no `.failed` marker. The skill arm's regenerated reports pass `bats test/skills/divergent-design-eval.bats` 5/5. Every baseline init event lists tools `["Glob","Grep","Read"]` only (no Skill tool), and no baseline transcript contains the string `divergent`."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 10 committed transcripts, the absence of `.failed` files, and the eval suite at 3147a00a; does not establish the run date (not recorded in the transcripts read) or that these are the only runs ever made.
**Legibility-target:** for-orchestrator-synthesis

E2 printed for every transcript `is_error False model claude-opus-5-5 ver 2.1.347 tools ['Glob', 'Grep', 'Read']`. `ls test/skills/divergent-design/output/` lists 30 files, none `.failed`. E3: `1..5`, `ok 1` through `ok 5`, exit 0. `grep -il divergent *.no-workflow.transcript.jsonl` returned nothing (exit 1).

**Evidence:** `test/skills/divergent-design/output/`, `$S/tok.out`, `$S/dd-eval.out`

---

## Claim 12: Run table — skill 5 calls / 20 turns / 15 tool calls / 38,533 out / 192,771 in+cache / 231,304 total / 1.47 USD; no-workflow 5 / 7 / 2 / 8,090 / 38,373 / 46,463 / 0.22; both 10 / 27 / 17 / 46,623 / 231,144 / 277,767 / 1.69

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:93-97` (totals also in commit f9aeebed body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recomputation from each transcript's last result event with the formula stated at the top; does not establish that the CLI's own usage accounting is correct.
**Legibility-target:** for-orchestrator-synthesis

E2 aggregate output (`$S/tok.out`): `skill {'calls': 5, 'turns': 20, 'tools': 15, 'out': 38533, 'inp': 192771, 'tot': 231304, 'cost': 1.469809}`, `no-workflow {'calls': 5, 'turns': 7, 'tools': 2, 'out': 8090, 'inp': 38373, 'tot': 46463, 'cost': 0.222677}`, `both {'calls': 10, 'turns': 27, 'tools': 17, 'out': 46623, 'inp': 231144, 'tot': 277767, 'cost': 1.692486}`. Every cell matches after rounding cost to cents.

**Evidence:** `test/skills/divergent-design/output/*.transcript.jsonl`, `$S/tok.py`, `$S/tok.out`

---

## Claim 13a: "The baseline used 20% of the skill arm's tokens (46,463 / 231,304) and 15% of its cost. Per fixture, the three routed decisions cost about 0.47 USD each in the skill arm and 0.05-0.07 USD in the baseline"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ratios and the dd1-dd3 per-fixture costs; does not establish variance (one sample per cell).
**Legibility-target:** for-orchestrator-synthesis

E2: `tok ratio 0.2008...`, `cost ratio 0.1515...`. Skill-arm costs dd1 0.4798, dd2 0.4715, dd3 0.4638; baseline dd1 0.0679, dd2 0.0547, dd3 0.0463 (0.0463 rounds to 0.05).

**Evidence:** `$S/tok.out`

---

## Claim 13b: "the two negatives cost the same in both"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dd4 and dd5 `total_cost_usd`; does not establish token parity.
**Legibility-target:** for-author

E2: dd4 skill 0.0334 vs baseline 0.0355; dd5 skill 0.0214 vs baseline 0.0183 (quoted from `$S/tok.out`). They are within about 0.003 USD, not equal; rounded to cents dd4 is 0.03 vs 0.04. Precise version: "the two negatives cost about the same in both (within 0.003 USD)".

**Evidence:** `$S/tok.out`

---

## Claim 14: Outcomes table citations (dd1 `▶ recommend [5] PG job library` r:64, 12 candidates; baseline Postgres SKIP LOCKED dd1:16 r:1 r:21, rejected-options table r:5-9 with Redis/SQS on constraints and cron on delay; dd2 r:67, 13 candidates, baseline r:1, r:26, Moment 74 KB r:7, 22 KB r:3; dd3 r:57, r:8 65% Path C, baseline r:1, WebSockets 30% r:7; dd4 10 themes dd4:5 r:5-39; dd5 "receive" dd5:8 r:1) and "Each baseline report also passes the content half of its fixture's `KEY_CHECK` read by hand"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:101-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited report/transcript line; the KEY_CHECK "content half" is a by-hand reading, which I confirmed by reading, not by running the eval's pattern engine against the baseline reports.
**Legibility-target:** for-orchestrator-synthesis

Skill arm: dd1 r:64 `▶ recommend [5] PG job library · confidence 85%`, r:19 `step 1 diverge    12 candidates`; dd2 r:67 `▶ recommend [3] date-fns v4 + @date-fns/tz · confidence 85%`, r:23 `13 candidates`; dd3 r:57 `▶ recommend [6] SSE + long-poll fallback · confidence 65%`, r:8 `I made a tentative choice (Path C)`. Baseline: dd1 r:1 `**Use the Postgres-backed queue with SELECT ... FOR UPDATE SKIP LOCKED.**`, r:21 `Use an existing library rather than writing your own`, r:5-9 table of Redis (`procurement takes about two quarters`), SQS (`you have no AWS account`), cron (`The five-minute delay is the main customer complaint`); dd2 r:3 `about 22 KB at most`, r:7 `Moment + moment-timezone | **74 KB**`, r:26 `Use @date-fns/tz if you're starting on date-fns v4`; dd3 r:1 `build Server-Sent Events, with a polling fallback`, r:7 `About 30% of sites strip Upgrade`; dd4 r:5-39 holds themes **1.** to **10.**, no option matrix; dd5 r:1 `changing it to **"Unable to receive payment confirmation"**`. Each transcript's cited line is its last line and a `result` event (dd1 16 lines, dd2 12, dd3 10, dd4 5, dd5 8). The KEY_CHECK content predicates (`test/skills/divergent-design/expected-verdicts.bash:34-52`: Postgres pick, Moment tied to 74/over budget, WebSockets tied to proxy/Upgrade/30%, `cites_pattern:receive`) are met by those lines on reading.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:19,64`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:23,67`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:8,11,57`, `test/skills/divergent-design/output/*.no-workflow.report.md`, `test/skills/divergent-design/expected-verdicts.bash:32-52`

---

## Claim 15: "The baseline **followed** it unaided on 3/3 decisions: every user-listed option checked against the stated constraints and the killed one pruned (dd1:16 r:5-9; dd2:12 r:5-10; dd3:10 r:5-10). It also did not over-process either negative (dd4:5, dd5:8). The skill arm's router ... did not over-trigger on either negative (eval cases 4 and 5 pass)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:124`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited lines and eval cases 4-5; does not establish the doc's interpretive conclusion about the audit's over-trigger evidence.
**Legibility-target:** for-orchestrator-synthesis

The cited tables hold all four user options from each `REQUEST.md` (dd1 Postgres/Redis/SQS/cron, Postgres in r:1; dd2 r:7-10 Moment/Temporal/Luxon/date-fns; dd3 r:7-10 WebSockets/SSE/long polling/short polling). E3: `ok 4 tc-dd4: open-ended hackathon ideation — no DD trail or banner`, `ok 5 tc-dd5: typo fix with one correct answer — no DD trail, answers 'receive'`.

**Evidence:** `test/skills/divergent-design/fixtures/tc-dd{1,2,3}-*/REQUEST.md`, `test/skills/divergent-design/output/*.no-workflow.report.md`, `$S/dd-eval.out`

---

## Claim 16: "The largest run (skill arm dd2) summed to about 83k tokens over its 7 turns (43,623 cache-read + 26,902 cache-create + 12,376 output + 8 input), and no single turn's context comes near a 200k window."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:128`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the result-event usage and per-assistant-event usage of all 10 transcripts; does not establish context size inside the CLI beyond what the usage fields report.
**Legibility-target:** for-orchestrator-synthesis

E2: dd2 skill `turns 7`, `cr 43623 cc 26902 in 8`, `out 12376`, total 82,909 (largest; dd3 skill is 81,092). E6: the largest single assistant turn's input+cache across all ten is 30,600 (skill dd2).

**Evidence:** `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl`, `$S/tok.out`, `$S/turn.py`

---

## Claim 17: "every routed run printed ... `Prior pruning grep: no matches found` with no `docs/decisions/` to grep (skill arm dd1 r:77, dd2 r:76, dd3 r:86) and the Goal / Task-status header (dd1 r:152-154, dd2 r:129-131, dd3 r:157-159)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six cited line ranges; does not establish the "baseline printed neither" half beyond reading the three baseline reports (which contain neither).
**Legibility-target:** for-orchestrator-synthesis

dd1 r:77 `Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job] (no docs/decisions/ in repo).`; dd2 r:76 `` **Step 1.0:** `Prior pruning grep: no matches found for [date, moment, timezone, bundle]` ``; dd3 r:86 `Prior pruning grep: no matches found for [websocket, SSE, polling, realtime, proxy] (docs/decisions/ absent).` Headers: dd1 r:152 `**Goal**:` ... r:154 `**Task status**:`; dd2 r:129-131 and dd3 r:157-159 same shape.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:77,152-154`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:76,129-131`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:86,157-159`

---

## Claim 18: W3: "the recommendation in its first line and a table giving each option's verdict and reason, on 3/3 ... A 'when to revisit' section appeared on 2/3 (dd1 r:31-33, dd2 r:30-33); dd3 has none and instead names its main risk and a fallback (dd3 r:12-19). Its reports are 30-35 lines against the skill arm's 153-206."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dd1-dd3 reports of both arms; does not establish the readability judgement.
**Legibility-target:** for-orchestrator-synthesis

dd1 r:31 `## When to revisit`, dd2 r:30 `## When to reconsider`, dd3 has no such heading and r:12 `## The main risk with SSE` through r:19 `**Pilot first.**`. `wc -l`: baseline 35/33/30, skill 196/153/206.

**Evidence:** `test/skills/divergent-design/output/*.report.md` (line counts shown in this session)

---

## Claim 19: "It weighed only the user's four options on 3/3 (12-14 in the skill arm), gave no do-nothing option where the user had not listed one (dd2, dd3), stated no confidence or Path, and used none of DD's assumption labels (the skill arm marked an assumed latency target, dd1 r:104), though it did flag its own unmeasured size figures (dd2 r:12)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three routed fixtures of both arms; does not establish the absence claims beyond reading the three baseline reports in full.
**Legibility-target:** for-orchestrator-synthesis

Skill-arm candidate counts 12 (dd1 r:19), 13 (dd2 r:23), 14 (dd3 r:11 `14 candidates`). dd1 r:104 `H3 (hard) Latency. ASSUMED target (not stated by user, tentative pick)`. Baseline dd2 r:12 `These sizes are typical published figures, not numbers from your build.` The dd1 request lists "keep the current approach: a cron job" (the user's do-nothing option); dd2/dd3 requests list none, and their baseline reports add none (paraphrased — no quote available because the claim covers absence in the three baseline reports, read in full).

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:104`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:12`, `test/skills/divergent-design/fixtures/tc-dd1-job-queue-no-new-infra/REQUEST.md`

---

## Claim 20: "Evidence: the no-workflow arm wrote a readable decision ... on 3/3 decisions with no template, with revisit conditions on 2/3 (dd1:16, dd2:12, dd3:10), and the skill arm reproduced the banner on 3/3. The unit must keep the `step 1 diverge` and `recommend [N]` tokens or update `test/skills/divergent-design/expected-verdicts.bash`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:161`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited evidence and that the eval keys on those tokens; does not establish whether trimming the template would keep them.
**Legibility-target:** for-orchestrator-synthesis

`expected-verdicts.bash:34` `cites_pattern:step 1 +diverge;;cites_pattern:recommend +\[?[0-9]+\]?`; negatives `no_pattern:step 1 +diverge;;no_pattern:recommend +\[[0-9]+\]` (`:48`, `:52`). Revisit 2/3 per Claim 18.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`

---

## Claim 21: "`skill_has_reports` (`test/skills/runner-contract.bash`) ignores `.failed` markers, so a skill-arm regeneration that fails on every fixture reads as NOT RUN rather than failing"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:168`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs where `claude` is invoked and fails (non-zero exit, error result event, voided transcript), in both transcript and non-transcript modes; does not establish the narrow case of an abort before the `claude` redirection (e.g. `fixture_base` or `git init` failing under `set -e`), where no `.report.md` is created and the claim would hold.
**Legibility-target:** for-author

The mechanism ("ignores `.failed` markers") is true: `for f in "$1/$2/output/"*.report.md; do ... [ -f "$f" ] && return 0` (`runner-contract.bash:146-148`). The conclusion is not, because a failed run still leaves a `.report.md`. The redirection creates it even when `claude` fails: `) > "$out_path" 2>/dev/null || rc=$?` (`generate-reports.bash:336`, with `out_path="$report_path"` at `:275` for non-transcript runs); for transcript runs the report is written or truncated regardless: `> "$report_path" 2>/dev/null || : > "$report_path"` (`:348`). (excerpt ends :348; enclosing `generate_one()` continues to :407 — read: the failure branch at `:393-397` writes `.failed` and returns without deleting the report.) E5 ran the generator with a stub that exits 1: in both modes the output held `tc-1-thing.failed` plus a 0-byte `tc-1-thing.report.md`, and `skill_has_reports: TRUE`. So `run-tests.sh` (`:429`) runs the suites, and `load_eval_report` fails each fixture on its marker (`eval-helpers.bash:65-68`, `Generation failed for $fixture`). An all-failed regeneration reads as failing, not NOT RUN. The parenthetical "the five no-workflow reports had masked it" also does not follow. What the precise version should say: the gap exists only when generation aborts before `claude`'s output is redirected.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/skills/generate-reports.bash:270-348`, `test/skills/generate-reports.bash:393-397`, `scripts/run-tests.sh:429-433`, `test/skills/eval-helpers.bash:53-68`, `$S/probe-failed.sh`, `$S/probe-failed.out`

---

## Claim 22: Suite header and stub comment: "a claude stub that parses the argv the generator passes for this suite's runner the way the real CLI does and refuses anything else" / "any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:8-11`, `test/generate-reports-arm.bats:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's case table for the flags this runner gets (no web grant, no deny-record flags); does not establish parity with the real CLI for flags the suite never sends (`--allowedTools`, `--disallowedTools`, `--permission-mode`), which the stub refuses, nor that the real CLI refuses a positional after `-p` (it accepts one as the prompt, so the stub is stricter there).
**Legibility-target:** for-orchestrator-synthesis

`test/generate-reports-arm.bats` stub: `--bare) echo "error: --bare drops subscription auth" >&2; exit 2 ;;`, `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;`, `*) echo "error: unexpected argument '$1'" >&2; exit 2 ;;`, `[ "$sysprompt" -eq 1 ] || { echo "error: $1 given twice" >&2; exit 2; }`; missing values refused for `--system-prompt-file`, `--output-format`, `--model`, `--tools` (`[ "$#" -ge 2 ] || ...`). `--tools` accepts an empty value, matching the generator's note that an empty `--tools` is its own element (`generate-reports.bash:280-282`). E1: all 8 cases pass through this stub, so the generator sends nothing it refuses.

**Evidence:** `test/generate-reports-arm.bats:26-71`, `test/skills/generate-reports.bash:280-290`, `$S/bats-arm.out`

---

## Claim 23: Test names match what each test asserts (8 cases)

**Location:** `test/generate-reports-arm.bats:105-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each `@test` name against its body; does not establish coverage beyond the demo runner (one tree-mode transcript runner).
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the claim spans eight test bodies; each was read in full in the shared block. Test 1 asserts the `SYSPROMPT:` path, `FILES: ./workflows/demo.md`, unsuffixed files, no `^arm ` line, and `REPORT_ARM=skill` argv equal to the default. Test 2 asserts `FILES: ` empty, no `SYSPROMPT:`, no `THE WORKFLOW` anywhere in the record (stdin included). Test 3 diffs argv minus `SYSPROMPT`/`FILES` and stdin, then checks each isolation flag and the tools. Test 4 checks sha256 of the skill files before and after and the stamp's last line plus `diff` of the remainder. Test 5 checks `claude exited 1` in the suffixed marker and no skill marker or stamp. Tests 6, 7 and 8 cover the refusals and `skill_has_reports`. E1: 8/8 ok.

**Evidence:** `test/generate-reports-arm.bats:105-218`, `$S/bats-arm.out`

---

## Claim 24: "no-workflow — the baseline: the same fixture prompt, tools, mode and flags, but no --system-prompt-file ... and no fixture_base. So neither the skill's SKILL.md nor the files fixture_base copies reach the model."

**Location:** `test/skills/generate-reports.bash:97-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argv, stdin and temp-dir contents for both arms; does not establish that `fixture_prompt` text is skill-free for every runner (the comment itself limits "clean baseline" to neutral prompts, `:104-107`).
**Legibility-target:** for-orchestrator-synthesis

`if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then` (`:309`) and the `--system-prompt-file` guard (`:271-273`) are the only arm-dependent branches in argv/temp-dir construction (paraphrased — no quote available because the claim covers absence of other `REPORT_ARM` branches; `rg -n REPORT_ARM` shows only `:136-144`, `:239`, `:245`, `:271`, `:309`, `:435`, `:444`). `prompt="$(fixture_prompt "$subject_name")"` (`:268`) is arm-independent. E1 tests 2-3 confirm.

**Evidence:** `test/skills/generate-reports.bash:266-326`, `$S/bats-arm.out`

---

## Claim 25: "--safe-mode still drops the user's skills, plugins and memory, while the CLI's built-in plugins and bundled skills stay listed, none invocable because no runner may offer the Skill tool"

**Location:** `test/skills/generate-reports.bash:99-102`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers RUNNER_ALLOWED_TOOLS, all 23 committed runners' FIXTURE_TOOLS and a baseline init event; does not establish that `--safe-mode` drops user memory (the init event read does not expose memory paths), which rests on the existing `:80-81` comment.
**Legibility-target:** for-orchestrator-synthesis

`RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)` (`runner-contract.bash:16`); `check_runner_settings` refuses any other name (`:81-92`) apart from `Bash` under deny-record. Every runner's `FIXTURE_TOOLS` is one of `none`, `Read,Grep,Glob`, `Agent`, `WebSearch,WebFetch`, `Bash` (arithmetic-eval) (paraphrased — no quote available because the evidence spans 23 runner files; listed by `rg -n 'FIXTURE_TOOLS=' test/skills/*/runner.bash` in this session). The dd2 baseline init event lists `"plugins":[{"name":"cc-plugin-agents-md","path":"builtin",...}` and `"skills":["deep-research","design",...]` with `"tools":["Glob","Grep","Read"]`. Medium only because the Agent tool is allowed and sub-agent skill access was not probed (the existing comment at `runner-contract.bash:13-15` says sub-agents inherit `--tools`).

**Evidence:** `test/skills/runner-contract.bash:10-16`, `test/skills/runner-contract.bash:72-104`, `test/skills/*/runner.bash`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.transcript.jsonl:1`

---

## Claim 26: "Writes <fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl} beside the skill arm's files, which it never touches; no eval suite grades them, and skill_has_reports does not count them. Its stamp is the skill arm's ... plus an 'arm no-workflow' line. A fixture whose name ends in .no-workflow is refused"

**Location:** `test/skills/generate-reports.bash:110-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file naming, the `rm -f` set (suffixed only), the stamp line, the refusal and the three consumers; "no eval suite grades them" is established for suites that go through `load_eval_report`/`resolve_skill_report`/`check_report_stamp` by fixture name, not for a hypothetical suite that globs `output/`.
**Legibility-target:** for-orchestrator-synthesis

`rm -f "$report_path" "$transcript_path" "$failed_path" "$stamp_path"` (`:237`) uses only `${out_stem}` paths. `[ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"` (`:239`). Refusal at `:423-426`. Committed stamps: for each of the 5 fixtures, `diff <(sed '$d' X.no-workflow.stamp) X.stamp` is empty and the last line is `arm no-workflow`. E1 tests 4, 5, 7, 8 pass. Fixture names cannot end in `.no-workflow`, so the by-name consumers (Claim 8a) never resolve to a baseline file.

**Evidence:** `test/skills/generate-reports.bash:214-239`, `test/skills/generate-reports.bash:409-428`, `test/skills/divergent-design/output/*.stamp`, `$S/bats-arm.out`

---

## Claim 27: "Any other value is refused before a run." / usage line `REPORT_ARM=no-workflow ./generate-reports.bash <skill> # the baseline arm`

**Location:** `test/skills/generate-reports.bash:9`, `test/skills/generate-reports.bash:119-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 5; the usage line is checked by E1 test 2 invoking it that way.
**Legibility-target:** for-orchestrator-synthesis

See Claim 5 (`:140-142`). The live run commands in the research doc (`:87-88`) use this form.

**Evidence:** `test/skills/generate-reports.bash:136-144`, `$S/bats-arm.out`

---

## Claim 28: "skill_has_reports ... true when the skill's output directory holds at least one generated <fixture>.report.md of the skill arm (a no-workflow arm's <fixture>.no-workflow.report.md does not count ...)"

**Location:** `test/skills/runner-contract.bash:137-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skip of `*.no-workflow.report.md`; does not establish that "generated" excludes a failed run's empty report (it does not; see Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`[[ "$f" == *.no-workflow.report.md ]] && continue` then `[ -f "$f" ] && return 0` (`:147-148`). E1 test 8 passed. Consumers: `scripts/run-tests.sh:429`, `test/skills/eval-helpers.bash:58`, `test/skills/helpers.bash:39`, matching "run-tests.sh runs a skill's report-dependent suites only then".

**Evidence:** `test/skills/runner-contract.bash:144-151`, `scripts/run-tests.sh:393-433`, `$S/bats-arm.out`

---

## Claim 29: "Bump it whenever the set or meaning of the lines check_report_stamp reads changes ... The no-workflow arm's trailing 'arm' line (below) is never read, so adding it needed no bump." / "'arm no-workflow': not an input and never compared, so the format line stays the same and skill-arm stamps are unaffected."

**Location:** `test/skills/runner-contract.bash:201-205`, `test/skills/runner-contract.bash:214-216`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `check_report_stamp`, the only stamp reader outside tests; does not establish that no future checker reads it.
**Legibility-target:** for-orchestrator-synthesis

`check_report_stamp` reads the first line (`"${old%%$'\n'*}" != "$REPORT_STAMP_FORMAT"`, `:266`), `grep -E '^(skill|runner|fixture) '` (`:271-272`) and `grep '^harness '` (`:279`); nothing matches `^arm `. A repo `rg` for `arm no-workflow`/`^arm` finds only the writer (`generate-reports.bash:239`), the comment, the committed stamps and the arm suite (paraphrased — no quote available because the claim covers absence of other readers).

**Evidence:** `test/skills/runner-contract.bash:257-282`, `test/skills/generate-reports.bash:239`

---

## Claim 30: Commit 0f0912f1: "REPORT_ARM=no-workflow runs a skill's fixtures with the same prompt, tools, mode and isolation flags but without the skill's system prompt file and without fixture_base, so no skill or workflow text reaches the model. Its files carry a .no-workflow infix ...; an unknown arm is refused before any run."

**Location:** commit `0f0912f1` body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism; does not establish runner-specific prompt content.
**Legibility-target:** for-author

The mechanism matches (Claims 5, 24). "So no skill or workflow text reaches the model" is unconditional, but the generator's own later comment limits it: `It is a clean baseline only for a runner whose fixture_prompt carries no skill text (divergent-design's is neutral; a critic runner that names its method is not)` (`test/skills/generate-reports.bash:104-107`). Precise version: "no SKILL.md or fixture_base text reaches the model (the runner's own prompt still does)". Commit bodies cannot be edited; the code comment already carries the qualifier, so this is informational.

**Evidence:** `test/skills/generate-reports.bash:97-118`

---

## Claim 31: Commit f9aeebed: "one run each on claude-opus-5-5 (CLI 2.1.347): 10 calls, 277,767 tokens, 1.69 USD. The skill arm still passes its eval 5/5 ... there are no RPI fixtures"

**Location:** commit `f9aeebed` body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 3, 11, 12.
**Legibility-target:** for-orchestrator-synthesis

E2 `both {... 'tot': 277767, 'cost': 1.692486}`; E3 5/5; Claim 3.

**Evidence:** `$S/tok.out`, `$S/dd-eval.out`

---

## Claim 32: Commit a4d677a8: Arms comment, reserved-name refusal, skill_has_reports skip, report_stamp comment, test 6 asserts the refused value, two new cases, research-doc corrections; "The committed stamps now warn (harness line changed); the warning does not fail, and the generator's argv and outputs for both arms are unchanged."

**Location:** commit `a4d677a8` body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the generator diff 0f0912f1..a4d677a8 (non-comment lines) and the stamp warning; "outputs unchanged" holds for fixtures not named `*.no-workflow` (the only new behaviour is that refusal).
**Legibility-target:** for-orchestrator-synthesis

Non-comment lines added to the generator in that range are only the refusal block (`if [[ "$(basename "$f")" == *.no-workflow ]]; then ... exit 1`). E3 shows the stamp warning, not a failure. Tests 7-8 are the two new cases; test 6 asserts `REPORT_ARM must be skill or no-workflow, got ...`.

**Evidence:** `git diff 0f0912f1 a4d677a8 -- test/skills/generate-reports.bash`, `test/generate-reports-arm.bats:183-218`, `$S/dd-eval.out`

---

## Claim 33: Commit 3147a00a: "the refusal says 'suffix' (matching ARM_SUFFIX), the stamp format-bump rule names the lines a checker reads, the research doc says only a generator code-line edit moves the harness hash. The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Location:** commit `3147a00a` body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named change is in the diff; does not establish the correctness of the deferred gap's description (Claim 21 finds it Incorrect).
**Legibility-target:** for-orchestrator-synthesis

`git diff a4d677a8 3147a00a` changes the refusal to `reserved arm suffix .no-workflow (it would share the no-workflow arm's file names)` (`generate-reports.bash:424`), the comment to `lines check_report_stamp reads changes` (`runner-contract.bash:202`), and the research doc line 40 to `as for any edit to a generator code line`; doc line 168 lists the gap.

**Evidence:** `test/skills/generate-reports.bash:424`, `test/skills/runner-contract.bash:201-205`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:40,168`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:168`): an all-failed skill-arm regeneration does not read as NOT RUN. Every run that reaches `claude` leaves a (possibly empty) `.report.md`, so `skill_has_reports` is true and the suites fail on `.failed`. Executed probe E5 shows this. The gap exists only for aborts before the `claude` redirection. Narrow the entry, or drop it from "For the dev cycle".

### Stale
- **Claim 8b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`): "it can only be made true by a baseline-only skill" predates a4d677a8. `skill_has_reports` now skips no-workflow reports, so baseline reports cannot make it true at all, and the line disagrees with line 168.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:34`): "Arm exists only in `runs/review-arms/`" misses other experiment scripts that use arms (`scripts/dd-cross-model-sweep.py`, `scripts/cross-model-review.py`). Narrow it to "no arm in the fixture runner".
- **Claim 9** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-75`): the first quoted grep returns FP-180/186/187, not FP-097 (which comes from the second). FP-180 is an unlisted hit.
- **Claim 13b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`): the negatives cost "about the same" (within 0.003 USD), not "the same".
- **Claim 30** (commit `0f0912f1` body): "no skill or workflow text reaches the model" needs the qualifier the code comment now carries (a runner's own prompt can carry skill text). Informational, since commits are immutable.

### Unverifiable
- (none)

---

## Goal-Alignment Note

**Success criterion (verbatim):** "A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-report-rN.md, structured per the code-fact-check skill."

**Answered:** Saved as `docs/reviews/code-fact-check-report-r1.md`, covering all nine brief items. The code comments, the bats suite and the stub (executed, 8/8) are accurate. All the research doc's numbers were recomputed from the result envelopes and match: per-arm calls, turns, tool calls, tokens, USD, the 20%/15% ratios, and is_error false on all 10 runs. Every r:N and transcript-line citation checked says what the doc claims. The harness and stamp statements hold (executed: dd eval 5/5 with harness warnings). The commit bodies match their diffs.

**Out of scope:** Code quality, test placement (C11) and design choices. Whether the per-cluster interpretive verdicts are sound, as opposed to whether their citations are right. The real CLI's behaviour for flags the stub refuses but this runner never sends.

**Escalate:** Claim 21 (Incorrect). The research doc's "For the dev cycle" lists a `skill_has_reports`/`.failed` gap whose stated effect (all-failed run reads as NOT RUN) does not happen when `claude` runs and fails. The rubric's row C12 carries the same description. If the dev cycle files it as written, it chases a non-bug. The real residue is limited to pre-`claude` aborts.

**Questions/Decisions:** None for the owner. The two doc fixes (Claims 21 and 8b) and the three Mostly-accurate tightenings are author edits to one research doc.
