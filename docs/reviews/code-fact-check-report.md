
# Code Fact-Check Report

**Commit:** 3147a00a
**Replication:** k=3

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm (branch feat/no-workflow-baseline-arm)
**Scope:** full branch `git diff 9c29f339...3147a00a`: `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, `test/generate-reports-arm.bats`, `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, the committed `test/skills/divergent-design/output/*` run outputs (as evidence), and the six commit messages. `docs/reviews/*` excluded (this loop's own artifacts). Final confirming pass; merged from replicates r1-r3 (most-severe-wins), with r3's text as the base because it used the finest claim granularity.
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 36 (35 from r3's numbering plus Claim 34, a single-replicate detection by r1)
**Summary:** 26 verified, 7 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable (merged)

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). The closest logged class is "a specific measured value quoted from a checked-in artifact set that does not contain it" (the test-tally entries). Every number in the research doc's run table was recomputed from the committed transcripts and matches, so that pattern does not recur here. The two Incorrect verdicts below are about behavior, not fabricated symbols, so neither goes into the log.

Execution provenance. Nothing was written under the repo's `docs/reviews/execution-logs/`, because the brief allows only this report to be modified. Captured output lives in the reviewer scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-3/fc-r3-x7k/` (called `$FC` below). Every probe ran under `timeout` and exited on its own, so no process was left running.

| Log | Command (cwd) | Exit | UTC time |
|---|---|---|---|
| `$FC/bats-arm.log` | `timeout 300 bats test/generate-reports-arm.bats` (worktree root) | 0 (8/8 ok) | 2026-12-15T01:06:57Z |
| `$FC/tally.out` | `python3 -I $FC/tally.py` (`test/skills/divergent-design/output`) | 0 | 2026-12-15T01:07:10Z |
| `$FC/probe-failed.log` | `timeout 60 bash $FC/probe-failed.sh $FC <worktree> {1,0}` (temp copy of the harness, failing `claude` stub) | 0, 0 | 2026-12-15T01:08:14Z |
| `$FC/dd-eval.log` | `timeout 300 bats test/skills/divergent-design-eval.bats` (worktree root) | 0 (5/5 ok, 5 harness warnings) | 2026-12-15T01:08:30Z |
| `$FC/confine-probe.log` | `timeout 60 scripts/confine-tests.sh --probe` (worktree root) | 3 | 2026-12-15T01:08:33Z |
| `$FC/claude-help.txt` | `timeout 30 claude --help` (`$FC`), CLI 2.1.347 | 0 | 2026-12-15T01:08:58Z |
| `$FC/keycheck-probe.log` | `timeout 60 bash $FC/keycheck-probe.sh <worktree>`: the eval's own `assert_report_cites` / `assert_report_not_matches` / `assert_report_cites_count` run on the five `.no-workflow.report.md` files | 0 | 2026-12-15T01:10:28Z |
| `$FC/claude-unknown.log` | `timeout 20 claude --no-such-flag-xyz </dev/null` (`$FC`) | 1 | 2026-12-15T01:11:12Z |

The harness-hash comparison in Claim 10 ran inline: `_stamp_harness_hash` was computed on `git show <c>:test/skills/{generate-reports.bash,transcript.jq,runner-contract.bash}` for c = 9c29f339, 0f0912f1, f9aeebed, a4d677a8, in a temp dir. Its output is quoted in that claim.

---

## Claim 1: "`generate-reports.bash` is the one fixture runner … The skill's `SKILL.md` is passed as `--system-prompt-file`, which replaces Claude Code's default system prompt. Every run has `--strict-mcp-config --restricted --safe-mode`, a `--tools` allowlist with no write tool, and no `--bare`. Transcript runs are judged by the exit code and the stream's result event (`is_error`), never by the exit code alone."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator's argv assembly and its result-event check in `generate_one`. It does not establish that `--system-prompt-file` replaces, rather than appends to, the default prompt on every CLI version (the CLI help lists `--system-prompt` and `--append-system-prompt` as separate flags, which is consistent with replace semantics, but that was not run).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not establish that --system-prompt-file replaces, rather than appends to, the default prompt on every CLI version"

`test/skills/generate-reports.bash:270-274`:
```bash
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
  claude_args+=(--strict-mcp-config --restricted --safe-mode)
```
The `--tools` value comes from the runner (`:282`, `claude_args+=(--tools "$TOOLS_ARG")`), and `RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)` (`test/skills/runner-contract.bash:16`) holds no write tool. The rc check and the result-event check are both made: `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:338`), then `elif .is_error == true then "error"` (`:353`). (paraphrased — no quote available because the claim covers absence of code: `rg -n -- '--bare' test/skills/generate-reports.bash` matches only the comment at `:84`.)

**Evidence:** `test/skills/generate-reports.bash:270-290`, `:330-360`, `test/skills/runner-contract.bash:16`

---

## Claim 2: "**There are no RPI fixtures.** No `test/skills/research-plan-implement/` directory, runner or expected-verdicts exists (`rg --files test/skills | rg -i 'rpi|research-plan'` is empty). The brief and the audit both say 'the existing divergent-design and RPI fixtures'"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:13`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `test/skills/` at 3147a00a and the two quoted documents. It does not establish that no RPI-like fixture exists elsewhere in the repo (for example under `runs/`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The quoted command, run at the worktree root, printed nothing and exited 1. `ls test/skills | rg -i research` is also empty. The brief says "Add a no-workflow arm to the existing divergent-design and RPI fixtures" (`docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md:8`). The audit says "Adding that arm to the existing divergent-design and RPI fixtures is the cheapest way" (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:20`).

**Evidence:** `docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md:8`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:20`. The command ran inline (exit 1, no output).

---

## Claim 3: "The skill arm's argv, file names and stamp format are unchanged; its stamps' informational `harness` line does change, as for any edit to a generator code line, which only warns (a stamp's `runner` line gates freshness, so `test/skills/divergent-design/runner.bash` is not edited)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:17`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers skill-arm argv order (base vs HEAD), file stems with an empty `ARM_SUFFIX`, `REPORT_STAMP_FORMAT`, the harness-hash input filter and the warn-only path on the committed DD stamps. It does not establish that a trailing comment on a code line leaves the hash alone (it does not: only whole comment or blank lines are dropped).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Base argv: `(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)` (removed lines in the branch diff). The HEAD skill arm builds the same sequence (`test/skills/generate-reports.bash:270-274`, quoted in Claim 1). The stem is `"$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` with `skill) ARM_SUFFIX="" ;;` (`:219`, `:138`). The format line is unchanged (`REPORT_STAMP_FORMAT="format 2"`, `test/skills/runner-contract.bash:205`). The hash input drops comment and blank lines: `grep -vE '^[[:space:]]*(#|$)' "$f"` (`runner-contract.bash:194`). Only `skill|runner|fixture` gate freshness (`:271-273`), and a harness mismatch calls `_stamp_warn` (`:279-280`). Executed: `bats test/skills/divergent-design-eval.bats` passed 5/5 and printed `# WARNING: … the shared harness … changed since generation; not a failure` once per fixture. `git diff 9c29f339 HEAD --stat -- test/skills/divergent-design/runner.bash` is empty.

**Evidence:** `test/skills/generate-reports.bash:136-144`, `:219`, `:270-274`, `test/skills/runner-contract.bash:189-205`, `:257-282`, `$FC/dd-eval.log`

---

## Claim 4: "Fail closed (constraint H2, gates refuse loudly): an unknown `REPORT_ARM` refuses before any run and names the value."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:19`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the env-var validation at script start for the three values the test tries (`baseline`, `"no-workflow "`, `Skill`). It does not establish the behavior of `REPORT_ARM` set to the empty string, which `${REPORT_ARM:-skill}` turns into the default arm.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** none

`test/skills/generate-reports.bash:136-144`:
```bash
REPORT_ARM="${REPORT_ARM:-skill}"
case "$REPORT_ARM" in
  skill) ARM_SUFFIX="" ;;
  no-workflow) ARM_SUFFIX=".no-workflow" ;;
  *)
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
    exit 1
```
This runs before the runner is sourced and before `mkdir -p "$OUTPUT_DIR"` (`:212`). Bats test 6 ("an unknown REPORT_ARM is refused before any run, naming the value") passed. It asserts status 1, the `%q`-quoted value, no stub call and no output files.

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/generate-reports-arm.bats:186-197` (test 6), `$FC/bats-arm.log`

---

## Claim 5: "the skill arm replaces Claude Code's default system prompt with `SKILL.md`, while (a) keeps it … The skill tool is not in `--tools` in either arm, so no skill can load in the baseline."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the DD runner's tool list and what the ten init events record. It does not establish that bundled skills cannot reach the model as text some other way (the init event still *lists* bundled skills, as the generator's Arms comment says).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** none

`test/skills/divergent-design/runner.bash:13` sets `FIXTURE_TOOLS="Read,Grep,Glob"`. `$FC/tally.out` records `'inittools': ['Glob', 'Grep', 'Read']` for all ten transcripts. The baseline init event lists `"skills":["deep-research","design",…]` and builtin plugins, but no Skill tool is offered (transcript `tc-dd2-…no-workflow.transcript.jsonl:1`, read with `jq`).

**Evidence:** `test/skills/divergent-design/runner.bash:13`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.transcript.jsonl:1`, `$FC/tally.out`

---

## Claim 6: "(a) … `.gitignore` already admits `*.report.md`, `*.stamp`, `*.failed`, `*.transcript.jsonl` … (b) … `.gitignore` excludes `output/*` and only re-admits top-level files"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:39-40`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four re-admit patterns. It does not establish the brief AC4 "size cap" mechanism cited for option (c). The brief does say `test/skills/*/output/` "does not count toward the size cap" (brief `:19`), but no script enforcing that cap was traced.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`.gitignore:9-13`:
```
test/skills/*/output/*
!test/skills/*/output/*.report.md
!test/skills/*/output/*.stamp
!test/skills/*/output/*.failed
!test/skills/*/output/*.transcript.jsonl
```

**Evidence:** `.gitignore:9-13`, `docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md:19`

---

## Claim 7a: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three cited sites. It does not establish that no consumer outside `test/skills/` and `scripts/` globs the output directory.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`test/skills/eval-helpers.bash:55`: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"`. `test/skills/helpers.bash:42`: `local report="$sk/$skill/output/$fixture.report.md"`. `test/skills/runner-contract.bash:259`: `local stamp="$sk/$skill/output/$fixture.stamp"`. (paraphrased — no quote available because the claim covers absence of code: `rg -n 'output/\*|\*\.report\.md' scripts test` outside the output dirs finds only `skill_has_reports` and a gitignore test at `test/skills/eval-helpers-freshness.bats:143`.)

**Evidence:** `test/skills/eval-helpers.bash:55`, `test/skills/helpers.bash:42`, `test/skills/runner-contract.bash:259`

---

## Claim 7b: "only `skill_has_reports` globs `output/*.report.md`, and it can only be made true by a baseline-only skill, which does not exist (DD has skill-arm reports)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `skill_has_reports` at HEAD. It does not establish anything about other globbing consumers (see 7a).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1+r2+r3: "since a4d677a8 skill_has_reports skips *.no-workflow.report.md, so no baseline report can make it true; contradicts the doc's own later bullet"

This was true at 0f0912f1, when the glob counted `.no-workflow.report.md` files. Pass 1 (a4d677a8) added a skip, so a baseline-only skill can no longer make the function true at all. `test/skills/runner-contract.bash:144-151`:
```bash
skill_has_reports() {
  local f
  for f in "$1/$2/output/"*.report.md; do
    [[ "$f" == *.no-workflow.report.md ]] && continue
    [ -f "$f" ] && return 0
  done
  return 1
}
```
The doc's own last bullet (`:145`) describes the newer state ("until they stopped counting"), so the doc now says two different things about this function. The precise version: "only `skill_has_reports` globs `output/*.report.md`, and it skips `*.no-workflow.report.md`".

**Evidence:** `test/skills/runner-contract.bash:137-151`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:145`, `git show 0f0912f1:test/skills/runner-contract.bash`

---

## Claim 8: "Failure-pattern grep: FP-097, FP-186, FP-187 … Grep used: `grep -inE 'generate-reports|system-prompt|runner\.bash|fixture|stamp|baseline|--bare|strict-mcp' docs/failure-patterns.md`, plus `grep -inE 'claude-p|headless|subscription'` (FP-075, FP-076 …)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:49-52`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the two quoted greps return at HEAD. It does not establish the relevance judgments the doc makes for each FP.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "first grep returns FP-180, FP-186, FP-187; FP-097 comes from the second grep; FP-180 is an unmentioned irrelevant hit"

Re-running the first grep yields `FP-180 FP-186 FP-187`. The second yields `FP-075 FP-076 FP-097`. So FP-097 comes from the second grep, not the first. The first grep also hits FP-180 (`symptom:test-that-types-into-an-interactive-bash-overwrote-the-callers-history-file…`, `docs/failure-patterns.md:322`), which matched on "fixture" and is not mentioned. Every FP the doc names is a real hit, and the omitted one is irrelevant. To be precise, the line should list FP-180 as an irrelevant match, or say the list is filtered.

**Evidence:** `docs/failure-patterns.md:217-218`, `:239`, `:322`, `:328-329`. The greps ran inline at the worktree root.

---

## Claim 9: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this devcontainer at 2026-12-15T01:08Z. It does not establish the probe's result on a CI runner or dev host.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`timeout 60 scripts/confine-tests.sh --probe` exited 3. Its first output line is exactly `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `scripts/confine-tests.sh:13`, `$FC/confine-probe.log`

---

## Claim 10: "Command (the measurement, not a test), from the worktree root at 0f0912f1"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the agreement between the committed stamps' harness hash and the harness at 0f0912f1. It does not establish the exact working-tree state beyond the hashed harness files and the skill, runner and fixture lines.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** r3: harness-hash moved at a4d677a8; all 10 committed stamps carry the 0f0912f1 harness hash

`_stamp_harness_hash` on the harness files at each commit gave: 9c29f339 `2c1d5c13…`, 0f0912f1 `03fe0500…`, f9aeebed `03fe0500…`, a4d677a8 `3cb4b7bf…`. All ten committed DD stamps carry `harness 03fe0500a2b6381469c722af0735b4f878141dceeb98d582e6b89f2585f29086` (`uniq -c` gives 10), which matches 0f0912f1. The later change at a4d677a8 is what makes the stamps warn today (Claim 3).

**Evidence:** `test/skills/divergent-design/output/*.stamp`. The hash comparison ran inline (see the header note).

---

## Claim 11: "One run per fixture per arm: 10 `claude -p` calls on 2026-12-14, CLI 2.1.347, model `claude-opus-5-5` (from each transcript's init event). All ten result events have `is_error: false`; no `.failed` marker. The skill arm's regenerated reports pass `bats test/skills/divergent-design-eval.bats` 5/5. Every baseline init event lists tools `["Glob","Grep","Read"]` only (no Skill tool), and no baseline transcript contains the string `divergent`."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:68`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten committed transcripts, the output directory and the eval suite at HEAD. It does not establish the run date beyond the commit date, because the transcripts' init events carry no date field that was checked.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish whether --safe-mode drops memory; transcripts cannot show it"

`$FC/tally.out` shows every transcript with `'err': False, 'model': 'claude-opus-5-5', 'ver': '2.1.347', 'inittools': ['Glob', 'Grep', 'Read']`. `ls test/skills/divergent-design/output | grep -c failed` gives 0. `grep -il divergent *.no-workflow.transcript.jsonl` prints nothing. `divergent-design-eval.bats` gives `1..5`, with all five ok.

**Evidence:** `$FC/tally.out`, `$FC/dd-eval.log`, `test/skills/divergent-design/output/`

---

## Claim 12: Run table: "skill | 5 | 20 | 15 | 38,533 | 192,771 | 231,304 | 1.47"; "no-workflow | 5 | 7 | 2 | 8,090 | 38,373 | 46,463 | 0.22"; "both | 10 | 27 | 17 | 46,623 | 231,144 | 277,767 | 1.69"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:70-74`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recomputation from each transcript's last `result` event. It does not establish that CLI-reported cost equals billed cost.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Formula, per transcript, from the last `type=="result"` event: turns = `num_turns`. Tool calls = the count of `tool_use` items in assistant `message.content`. Output = `usage.output_tokens`. Input+cache = `usage.input_tokens + cache_read_input_tokens + cache_creation_input_tokens`. Cost = `total_cost_usd`. These are summed per arm. The recomputed values: skill `calls 5, turns 20, tools 15, out 38533, inp 192771, cost 1.469809`, total 231,304. no-workflow `5, 7, 2, 8090, 38373, 0.222677`, total 46,463. Both: `10, 27, 17, 46623, 231144, 1.692486`, total 277,767. Every cell matches after rounding.

**Evidence:** `$FC/tally.py`, `$FC/tally.out`, `test/skills/divergent-design/output/*.transcript.jsonl`

---

## Claim 13: "The baseline used 20% of the skill arm's tokens (46,463 / 231,304) and 15% of its cost. Per fixture, the three routed decisions cost about 0.47 USD each in the skill arm and 0.05-0.07 USD in the baseline; the two negatives cost the same in both."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:76`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-fixture `total_cost_usd` values. It does not establish anything about variance across reruns.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (split: 13a Verified, 13b Mostly accurate) · r2=Mostly accurate (split: 10a Verified, 10b Mostly accurate) · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the two negatives cost about the same, not the same (dd4 0.033 vs 0.036 USD, dd5 0.021 vs 0.018 USD)"

The ratios are 0.2009 (tokens) and 0.1515 (cost), which supports 20% and 15%. The routed skill-arm runs cost 0.4798, 0.4715 and 0.4638 ("about 0.47"). The baseline runs cost 0.0679, 0.0547 and 0.0463, so dd3 rounds to 0.05 and the "0.05-0.07" range holds. The negatives are close but not the same: dd4 is 0.0334 (skill) vs 0.0355 (baseline), and dd5 is 0.0214 vs 0.0183, a gap of about 15%. A precise version: "the two negatives cost about the same in both (0.02-0.04 USD)".

**Evidence:** `$FC/tally.out`

---

## Claim 14: "`dd1:16` means the baseline transcript `tc-dd1-…no-workflow.transcript.jsonl` line 16; its result event holds the text of the matching `.no-workflow.report.md`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five cited transcript lines (dd1:16, dd2:12, dd3:10, dd4:5, dd5:8). It does not establish a byte-for-byte comparison of each result text with its report.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** none

The line counts are 16, 12, 10, 5 and 8, and each cited last line has `.type == "result"`. The generator writes the report from that event: `select(.type == "result")] | last | .result` (`test/skills/generate-reports.bash:346`).

**Evidence:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl`, `test/skills/generate-reports.bash:345-348`

---

## Claim 15: Outcomes table: skill arm `recommend [5] PG job library` (r:64), 12 candidates; `recommend [3] date-fns v4 + @date-fns/tz` (r:67), 13 candidates; `recommend [6] SSE + long-poll fallback`, 65%, Path C (r:57, r:8); baseline dd1 r:1, r:21, three rejected options with the cron pruned on delay (r:5-9); dd2 r:1, r:26, Moment 74 KB (r:7) vs 22 KB (r:3); dd3 r:1, WebSockets ruled out on the 30% figure (r:7); dd4 10 themes, no matrix (r:5-39); dd5 "receive" (r:1)

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:84-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every r:N citation in the table against the committed reports. The candidate counts were read from each report's `◇ step 1 diverge N candidates` line. It does not establish that the skill-arm dd4/dd5 reports have "no trail" beyond what eval cases 4 and 5 assert.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Skill arm: `tc-dd1…report.md:64` `▶ recommend [5] PG job library · confidence 85%`. `tc-dd1…:19` `◇ step 1 diverge    12 candidates`. `tc-dd2…:67` `▶ recommend [3] date-fns v4 + @date-fns/tz`, with `:23` giving 13 candidates. `tc-dd3…:57` `▶ recommend [6] SSE + long-poll fallback · confidence 65%`. `tc-dd3…:8` `I made a tentative choice (Path C)`. Baseline: dd1 `r:1` `**Use the Postgres-backed queue with SELECT ... FOR UPDATE SKIP LOCKED.**`. dd1 `r:21` `Use an existing library rather than writing your own`. dd1 `r:5-9` is a table of Redis, SQS and "Keep the cron", and the cron row reads `The five-minute delay is the main customer complaint.` dd2 `r:3` `about 22 KB at most`. dd2 `r:7` `Moment + moment-timezone | **74 KB**`. dd2 `r:26` `Use @date-fns/tz`. dd3 `r:7` `**WebSockets** | **Rule it out.** About 30% of sites strip Upgrade`. dd4 `r:5-39` holds themes 1-10 with no option table. dd5 `r:1` `I recommend changing it to **"Unable to receive payment confirmation"**`.

**Evidence:** `test/skills/divergent-design/output/tc-dd{1,2,3}-*.report.md` (lines cited), `test/skills/divergent-design/output/tc-dd{1..5}-*.no-workflow.report.md`

---

## Claim 16: "Each baseline report also passes the content half of its fixture's `KEY_CHECK` read by hand (the Postgres pick, Moment pruned and not recommended, WebSockets tied to the proxy and not recommended, 'receive'). It fails the trail half … by construction"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eval's own assertion functions run on the five baseline reports. It does not establish a semantic grading of the reports beyond the regexes.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "the eval's own dd3 content regex fails on the baseline report and dd1's content check is fused with recommend [N]; regexes pass mechanically only for dd2, dd4, dd5" · r2: verified by hand reading only

Read by hand, each report does make the stated content point (Claim 15). Run through the eval's own matchers, though, the dd3 content check fails: `tc-dd3… :: FAIL :: cites_pattern:websockets?[^.]{0,160}(proxy|proxies|upgrade|3…`. The baseline's only WebSockets line puts a period (`**Rule it out.**`) between "WebSockets" and "30% … strip Upgrade", and the pattern's `[^.]` cannot cross it. dd1's content check cannot be separated from the trail: its regex is `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres…)`, so it fails too. dd2 (both content checks), dd4 and dd5 pass. A reader who takes "passes the content half of its fixture's KEY_CHECK" as the eval's checks passing would be wrong for dd1 and dd3. A precise version: "a hand reading finds the content each KEY_CHECK looks for. The regexes themselves pass for dd2, dd4 and dd5. dd1's is fused with the `recommend [N]` token, and dd3's does not match the baseline's phrasing".

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:34-52`, `test/skills/eval-helpers.bash:202-221`, `:582-589`, `$FC/keycheck-probe.sh`, `$FC/keycheck-probe.log`

---

## Claim 17: "Clusters and item IDs are from `docs/working/triage-2026-12-14-duet-audits.md`, 'What the [S] clusters contain'"; and the audit lists "DD's diverge-then-stress-test core" as keep; W3's evidence line says Opus 5.5 reproduces the banner

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:96`, `:114`, `:124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven cluster headings and item lists against the triage table, plus the two audit quotes. It does not establish the doc's "Outside the table" grouping, which lists W1 and W2 (in the table's clusters) and W5 and W14 (in its "Keep as is" row) as RPI-dependent items.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** none

`docs/working/triage-2026-12-14-duet-audits.md:94-106` lists the clusters as the doc does, for example `| Over-trigger nudges | G1, G2, G3, C12, C13, S1, S2, S6, W19 |` and `| Format policing | S4, W3, W10, W11, C14 |`. The audit's keep list (`…weaker models.md:132`) contains `DD's diverge-then-stress-test core`. Its W3 row (`:63`) ends `Opus 5.5 eval outputs already reproduce the banner`.

**Evidence:** `docs/working/triage-2026-12-14-duet-audits.md:94-106`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:63`, `:132`

---

## Claim 18: S1: the baseline checked every user-listed option against the stated constraints on 3/3 (dd1:16 r:5-9; dd2:12 r:5-10; dd3:10 r:5-10) and did not over-process either negative (dd4:5, dd5:8); "eval cases 4 and 5 pass"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:101`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited table ranges and eval cases 4-5. It does not establish whether "checked against the stated constraints" holds for every constraint in each request: the dd1 table lists only the three rejected options.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The dd2 `r:5-10` table rows cover Moment, Temporal, Luxon and date-fns, the four options in `fixtures/tc-dd2…/REQUEST.md`. The dd3 `r:5-10` rows cover WebSockets, SSE, long polling and short polling, matching its REQUEST. Bats eval: `ok 4 tc-dd4 … no DD trail or banner` and `ok 5 tc-dd5 …`.

**Evidence:** `test/skills/divergent-design/output/tc-dd{1,2,3}-*.no-workflow.report.md:5-10`, `test/skills/divergent-design/fixtures/tc-dd{1,2,3}-*/REQUEST.md`, `$FC/dd-eval.log`

---

## Claim 19: "The largest run (skill arm dd2) summed to about 83k tokens over its 7 turns (43,623 cache-read + 26,902 cache-create + 12,376 output + 8 input), and no single turn's context comes near a 200k window."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:105`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the result-event usage of all ten runs and the per-assistant-message input usage. It does not establish anything about sub-agent context (no sub-agents ran).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`$FC/tally.out` for skill dd2: `'turns': 7 … 'out': 12376 … 'cr': 43623, 'cc': 26902, 'i': 8`, which sums to 82,909. The next largest is skill dd3 at 81,092. The largest single assistant-message input (input + cache read + cache create) in any transcript is 30,600, in skill dd2.

**Evidence:** `$FC/tally.out`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl`. The per-turn maximum was computed inline.

---

## Claim 20: ritual lines `Prior pruning grep: no matches found` "(skill arm dd1 r:77, dd2 r:76, dd3 r:86) and the Goal / Task-status header (dd1 r:152-154, dd2 r:129-131, dd3 r:157-159)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the nine cited lines. It does not establish that no other ritual lines exist.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`tc-dd1…report.md:77` `Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job] (no docs/decisions/ in repo).`. `tc-dd2…:76` `**Step 1.0:** Prior pruning grep: no matches found…`. `tc-dd3…:86` `Prior pruning grep: no matches found…`. `:152-154`, `:129-131` and `:157-159` are the `**Goal**`, `**Project state**` and `**Task status**` lines in each file.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:77,152-154`, `tc-dd2-date-library-moment-maintenance.report.md:76,129-131`, `tc-dd3-live-updates-proxy-strips-websockets.report.md:86,157-159`

---

## Claim 21: W3: recommendation first plus a per-option verdict table on 3/3; "when to revisit" on 2/3 (dd1 r:31-33, dd2 r:30-33); dd3 none but risk and fallback (r:12-19); "reports are 30-35 lines against the skill arm's 153-206"; the skill arm reproduced the banner on 3/3

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited ranges, the line counts and eval cases 1-3. It does not establish readability, which is a judgment.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (r1 claims 18, 20) · r2=Verified · r3=Verified
**Replicate annotations:** none

dd1 `r:31` `## When to revisit` and dd2 `r:30` `## When to reconsider`. dd3 `r:12` `## The main risk with SSE`, and `r:18` gives the fallback to polling. dd3 has no revisit heading. Baseline routed reports are 35, 33 and 30 lines. Skill-arm reports are 196, 153 and 206 (`wc -l`). Eval cases 1-3 pass, and they check `step 1 +diverge` and `recommend [N]`.

**Evidence:** `test/skills/divergent-design/output/*.report.md`, `$FC/dd-eval.log`

---

## Claim 22: "It weighed only the user's four options on 3/3 (12-14 in the skill arm), gave no do-nothing option where the user had not listed one (dd2, dd3), stated no confidence or Path … (the skill arm marked an assumed latency target, dd1 r:104), though it did flag its own unmeasured size figures (dd2 r:12)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three baseline reports, the three REQUEST.md files and the skill arm's candidate counts. "Stated no confidence" was checked by grep for `confidence|Path [ABC]` in the baseline reports (no hits). It does not establish that the dd1 baseline weighed the cron (a user-listed do-nothing) as fully as the others.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Each REQUEST lists four options. dd1's fourth is "keep the current approach: a cron job" (`fixtures/tc-dd1…/REQUEST.md`), and dd2 and dd3 list no status-quo option. The skill arm's candidate ids run to `[12]`, `[13]` and `[14]` (dd1, dd2, dd3). `tc-dd1…report.md:104` reads `H3 (hard) Latency. ASSUMED target (not stated by user, tentative pick)`. Baseline dd2 `r:12` reads `These sizes are typical published figures, not numbers from your build.`

**Evidence:** `test/skills/divergent-design/fixtures/tc-dd{1,2,3}-*/REQUEST.md`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:104`, `tc-dd2-date-library-moment-maintenance.no-workflow.report.md:12`

---

## Claim 23: "`skill_has_reports` (`test/skills/runner-contract.bash`) ignores `.failed` markers, so a skill-arm regeneration that fails on every fixture reads as NOT RUN rather than failing (pre-existing on main; the five no-workflow reports had masked it on this branch until they stopped counting)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:145`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the generator's file writes when `claude` fails (non-zero exit, with and without `FIXTURE_TRANSCRIPT=1`) and `skill_has_reports` afterwards. It does not establish the narrow case where the generator aborts under `set -e` before reaching the `claude` call (for example a failing `fixture_base`, `cp` or `git`). There no report is written, but the generator itself exits non-zero.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "a failed claude run still writes a (possibly empty) <fixture>.report.md (generate-reports.bash:332-348), so skill_has_reports is true and the eval fails the fixture on its .failed marker; only an abort before the claude call leaves no report" · r1+r3 escalate: rubric row C12 rests on the same premise

The first half is true: `skill_has_reports` looks only at `*.report.md` (Claim 7b quote). The conclusion does not follow, because a failed `claude` run still leaves a `<fixture>.report.md`. The claude call redirects into the out path whatever the exit status:
```bash
  (cd "$temp_dir" && printf '%s' "$stdin_text" \
    | claude "${claude_args[@]}" \
      "${model_args[@]}" \
      ${CLAUDE_FLAGS:-} \
  ) > "$out_path" 2>/dev/null || rc=$?
```
(`test/skills/generate-reports.bash:332-336`, where `out_path` is `report_path` unless transcripts are on). Under transcripts, `:345-348` always writes `report_path` (`> "$report_path" 2>/dev/null || : > "$report_path"`). Only the `.failed` marker and a missing stamp distinguish the run (`:393-396`). Executed with a stub `claude` that exits 1, on a fresh demo skill: both modes left `tc-1-thing.report.md` (0 bytes) and `tc-1-thing.failed`, and `skill_has_reports` printed `TRUE`. So `run-tests.sh` would run the suites, and `load_eval_report` would fail the fixture on its `.failed` marker (`eval-helpers.bash:64-66`). The run fails, it is not listed as NOT RUN. The deferred item rests on this sentence (rubric row C12), so its revisit trigger names a failure that does not occur as described.

**Evidence:** `test/skills/generate-reports.bash:237`, `:330-348`, `:393-401`, `test/skills/runner-contract.bash:144-151`, `scripts/run-tests.sh:429-433`, `test/skills/eval-helpers.bash:52-66`, `$FC/probe-failed.sh`, `$FC/probe-failed.log`

---

## Claim 24: bats header and test names: "the default skill arm keeps its system prompt, fixture_base and file names; the no-workflow baseline arm drops both … keeps every other flag, and writes beside the skill arm's files without touching them; any other arm is refused before a run … so no report is written into test/skills/*/output/" and the eight `@test` names; "A bare '! cmd' is exempt from errexit, so negations use run."

**Location:** `test/generate-reports-arm.bats:3-11`, `:105-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each test name against its assertions, and the suite's pass. It does not establish anything about arms on runners other than the demo tree runner (inline or repo mode, web grants, deny-record).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (r1 claims 22, 23) · r2=Verified · r3=Verified
**Replicate annotations:** none

The suite ran 8/8 ok. Each name matches what it asserts. Test 1 checks `SYSPROMPT`, `FILES: ./workflows/demo.md`, the unsuffixed files, no `^arm ` line, and `REPORT_ARM=skill` giving identical argv. Test 2 checks `FILES: ` empty and no SYSPROMPT or workflow text. Test 3 diffs argv minus `SYSPROMPT`/`FILES` and diffs stdin. Test 4 compares sha256 sums before and after, the suffixed files and the stamp tail. Test 5 checks that only the `.no-workflow.failed` marker appears. Tests 6-7 check refusal with no calls. Test 8 checks `skill_has_reports`. The generator is a temp copy (`GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`, `:20`), so its `SCRIPT_DIR` and output stay under the temp dir. In bash, a `!`-negated pipeline does not trigger errexit, which matches the comment at `:114`. Each run printed `sh: 0: getcwd() failed`, which is noise from the teardown deleting the cwd and does not affect results.

**Evidence:** `test/generate-reports-arm.bats:1-218`, `$FC/bats-arm.log`

---

## Claim 25: stub comment: "A strict stub: every flag the generator passes for this suite's runner … with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare (which drops subscription auth) or a stray positional argument exits 2, as a real CLI usage error would." (and the header: "a claude stub that parses the argv … the way the real CLI does and refuses anything else")

**Location:** `test/generate-reports-arm.bats:25-30`, `:8-10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's case arms and the real CLI 2.1.347's exit status on an unknown option and its documented argv. It does not establish the real CLI's response to a repeated `--system-prompt-file`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "the real CLI 2.1.347 exits 1, not 2, on an unknown option, and accepts --bare and a positional prompt; the stub is stricter, not equal" · r1: stub stricter than the CLI on positionals · r2: "does not establish whether the real CLI rejects a repeated --system-prompt-file"

The stub refuses everything listed and is at least as strict as the real CLI for this argv (`:47-56`: `--bare) … exit 2`, `-*) echo "error: unknown option '$1'" >&2; exit 2`, `*) echo "error: unexpected argument '$1'" >&2; exit 2`). Two details differ from the real CLI. First, the real CLI exits **1**, not 2, on a usage error: `claude --no-such-flag-xyz` printed `error: unknown option '--no-such-flag-xyz'` and exited 1. Second, the real CLI accepts `--bare` and a positional (`Usage: claude [options] [command] [prompt]`, `$FC/claude-help.txt:1`), so refusing them is extra strictness rather than parity. No test depends on the value 2: the generator treats any non-zero status as `claude exited N`. A precise version: "exits 2 (the real CLI exits 1 on a usage error; it accepts --bare and a positional prompt, which this stub refuses to be stricter)".

**Evidence:** `test/generate-reports-arm.bats:25-63`, `$FC/claude-help.txt`, `$FC/claude-unknown.log`

---

## Claim 26: Arms comment: "no-workflow — the baseline: the same fixture prompt, tools, mode and flags, but no --system-prompt-file (… --safe-mode still drops the user's skills, plugins and memory, while the CLI's built-in plugins and bundled skills stay listed, none invocable because no runner may offer the Skill tool) and no fixture_base."

**Location:** `test/skills/generate-reports.bash:97-104`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argv difference between arms (bats test 3), `RUNNER_ALLOWED_TOOLS`, all 23 runners' `FIXTURE_TOOLS`, the CLI's `--safe-mode` help text and a baseline init event. It does not establish that `CLAUDE_FLAGS` (operator-supplied) cannot add a Skill tool. The comment speaks of runners only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (r1 claims 24, 25) · r2=Verified (r2 claims 21, 22) · r3=Verified
**Replicate annotations:** r2: "does not establish whether --safe-mode drops memory"

`RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)` (`test/skills/runner-contract.bash:16`), and `check_runner_settings` refuses any other name (`:89-92`). No `test/skills/*/runner.bash` sets a Skill tool: the values are `none`, `Read,Grep,Glob`, `Bash` (deny-record), `WebSearch,WebFetch` and `Agent`. CLI help for `--safe-mode`: `Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, …) disabled … built-in tools and plugins … work normally` (`$FC/claude-help.txt`). The baseline init event lists `"skills":["deep-research",…]` and `"plugins":[{"name":"cc-plugin-agents-md","path":"builtin"…`, which fits "stay listed". Bats test 3 passed: the argv differs only in SYSPROMPT and FILES.

**Evidence:** `test/skills/generate-reports.bash:93-119`, `:270-274`, `:307-311`, `test/skills/runner-contract.bash:16`, `:72-103`, `test/skills/*/runner.bash`, `$FC/claude-help.txt`, `$FC/bats-arm.log`

---

## Claim 27: "It is a clean baseline only for a runner whose fixture_prompt carries no skill text (divergent-design's is neutral …)"

**Location:** `test/skills/generate-reports.bash:104-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the DD runner's `fixture_prompt` text. It does not establish the "a critic runner that names its method is not" clause for any particular runner.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** none

`test/skills/divergent-design/runner.bash:23`: `"Handle the request below. This is a non-interactive run: … The request:"`. It names neither the workflow nor DD, as the runner's own comment at `:11-12` says.

**Evidence:** `test/skills/divergent-design/runner.bash:11-24`

---

## Claim 28: "Writes <fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl} beside the skill arm's files, which it never touches; no eval suite grades them, and skill_has_reports does not count them. Its stamp is the skill arm's … plus an 'arm no-workflow' line. A fixture whose name ends in .no-workflow is refused … Any other value is refused before a run." (plus the ARM_SUFFIX comment at `:218` and the reserved-suffix comment at `:421-422`)

**Location:** `test/skills/generate-reports.bash:110-119`, `:218`, `:421-422`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file stem, the `rm -f` set, the stamp append, the fixture-name guard, and the committed DD stamps. "No eval suite grades them" was checked by `rg 'no-workflow' test/skills/*.bats` (only the generator comment and runner-contract hit). It does not establish anything about a fixture prefix argument that matches a `.no-workflow`-named fixture only partially.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (r1 claims 26, 27) · r2=Verified (r2 claims 24, 25) · r3=Verified
**Replicate annotations:** none

`local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` (`:219`), and the `rm -f` at `:237` touches only that stem's four files. `[ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"` (`:239`). The guard is `if [[ "$(basename "$f")" == *.no-workflow ]]; then … exit 1` (`:423-426`). Bats tests 4, 5, 7 and 8 pass. For each of the five committed `.no-workflow.stamp` files, `diff <(sed '$d' X.no-workflow.stamp) X.stamp` is empty and the last line is `arm no-workflow`.

**Evidence:** `test/skills/generate-reports.bash:214-245`, `:409-428`, `test/skills/divergent-design/output/*.stamp`, `$FC/bats-arm.log`

---

## Claim 29: "skill_has_reports … true when the skill's output directory holds at least one generated <fixture>.report.md of the skill arm (a no-workflow arm's … does not count …). This is the one definition of 'the skill has reports': run-tests.sh runs a skill's report-dependent suites only then, and once it is true a missing report for one of that skill's fixtures is a failure, never a skip."

**Location:** `test/skills/runner-contract.bash:137-143`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body and its three consumers. It does not establish the `.failed` behavior discussed in Claim 23, which this comment does not claim.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The function body is quoted in Claim 7b. Consumers: `scripts/run-tests.sh:429` `if skill_has_reports "$TEST_DIR/skills" "$skill"; then filtered+=…; else not_run+=…`. `test/skills/eval-helpers.bash:57-60` returns 1 with "every fixture must have one" when the report is missing and `skill_has_reports` is true. `test/skills/helpers.bash:39-46` skips only when `! skill_has_reports`, otherwise a missing report is `return 1`. Bats test 8 passed: no-workflow-only gives false, adding a skill-arm report gives true.

**Evidence:** `test/skills/runner-contract.bash:137-151`, `scripts/run-tests.sh:393-433`, `test/skills/eval-helpers.bash:42-66`, `test/skills/helpers.bash:36-46`, `$FC/bats-arm.log`

---

## Claim 30: "Bump it whenever the set or meaning of the lines check_report_stamp reads changes … The no-workflow arm's trailing 'arm' line (below) is never read, so adding it needed no bump." and "A no-workflow arm's stamp … adds one last line, 'arm no-workflow': not an input and never compared, so the format line stays the same and skill-arm stamps are unaffected."

**Location:** `test/skills/runner-contract.bash:201-204`, `:214-216`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every read `check_report_stamp` makes of a stamp. It does not establish that no other tool parses stamp files (none found by `rg -n '\.stamp' scripts test --glob '!*/output/*'` beyond the generator, runner-contract and tests).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`check_report_stamp` reads the first line (`"${old%%$'\n'*}" != "$REPORT_STAMP_FORMAT"`, `:266`), the `^(skill|runner|fixture) ` lines (`:271-273`) and `^harness ` (`:279`). An `arm` line is never selected. `report_stamp` (`:230-237`) emits no arm line, so skill-arm stamps are unchanged. The arm line is appended only in the generator (`generate-reports.bash:239`).

**Evidence:** `test/skills/runner-contract.bash:201-216`, `:230-282`, `test/skills/generate-reports.bash:239`

---

## Claim 31: Commit 0f0912f1: "REPORT_ARM=no-workflow runs a skill's fixtures with the same prompt, tools, mode and isolation flags but without the skill's system prompt file and without fixture_base … Its files carry a .no-workflow infix beside the skill arm's, which it never touches; an unknown arm is refused before any run."

**Location:** `git log 0f0912f1` (message body)
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git show 0f0912f1:test/skills/generate-reports.bash`. It does not establish the commit's test file beyond its test count (6).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "'no skill or workflow text reaches the model' omits the qualifier the code comment now has (a runner's own prompt can carry skill text); commits cannot be edited"

At 0f0912f1 the generator already had the `case "$REPORT_ARM"` refusal (`:125-130` in that revision), `out_stem` with `ARM_SUFFIX` (`:207-208`), the skill-only `--system-prompt-file` (`:260`) and the skill-only `fixture_base` (`:298`). (paraphrased — no quote available because these are line numbers from a past revision that `git show … | grep -n` printed, listed above.)

**Evidence:** `git show 0f0912f1:test/skills/generate-reports.bash` lines 125-130, 207-208, 228, 260, 298

---

## Claim 32: Commit f9aeebed: "10 calls, 277,767 tokens, 1.69 USD. The skill arm still passes its eval 5/5."; Commit a4d677a8: "test 6 asserts the refused value … two new cases (A2, A5) … The committed stamps now warn (harness line changed); the warning does not fail, and the generator's argv and outputs for both arms are unchanged … C7 (%q quoting) left as is, matching the CLAUDE_FLAGS precedent."

**Location:** `git log f9aeebed`, `git log a4d677a8` (message bodies)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers (Claim 12), the eval run (Claim 11), the test count (6 at 0f0912f1, 8 at a4d677a8), the test-6 assertion change, the harness-hash move (Claim 10) and the code-line diff of a4d677a8. "Outputs unchanged" means file names and contents for any fixture the old code accepted. A fixture named `*.no-workflow` is now refused, which the message itself lists.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (r1 claims 31, 32) · r2=Verified (r2 claims 29, 30) · r3=Verified
**Replicate annotations:** none

At 0f0912f1, test 6 asserted only `*"REPORT_ARM must be skill or no-workflow"*`. At HEAD it asserts `…, got $(printf '%q' "$arm")`. The non-comment lines a4d677a8 adds to the generator are only the four lines of the reserved-name guard. The CLAUDE_FLAGS precedent exists: `(got: $(printf '%q' "$CLAUDE_FLAGS"))` (`test/skills/generate-reports.bash:184`).

**Evidence:** `git show 0f0912f1:test/generate-reports-arm.bats` lines 178-188, `git diff a4d677a8^ a4d677a8 -- test/skills/generate-reports.bash`, `test/skills/generate-reports.bash:184`, `$FC/tally.out`, `$FC/dd-eval.log`

---

## Claim 33a: Commit 3147a00a: "the refusal says 'suffix' (matching ARM_SUFFIX), the stamp format-bump rule names the lines a checker reads, the research doc says only a generator code-line edit moves the harness hash."

**Location:** `git log 3147a00a` (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the f732ad6c..3147a00a diff of the generator, runner-contract and research doc. It does not establish that the "generator code-line edit" wording is exhaustive: `transcript.jq` and the runner-settings functions also feed the harness hash (`runner-contract.bash:192-197`).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the doc does not say 'only'; the harness hash also moves on code edits to transcript.jq and the runner-settings functions, and on a trailing comment added to a code line"

Diff: `-    echo "Error: fixture name ends in the reserved arm infix .no-workflow: …"` becomes `+    echo "Error: fixture name ends in the reserved arm suffix .no-workflow (it would share the no-workflow arm's file names): …"`. The bump comment becomes `# check_report_stamp reads changes, so every older stamp reads as stale`. The research doc `:17` now reads `as for any edit to a generator code line`.

**Evidence:** `git diff f732ad6c 3147a00a -- test/skills/generate-reports.bash test/skills/runner-contract.bash docs/working/research-2026-12-15-no-workflow-baseline-arm.md`

---

## Claim 33b: Commit 3147a00a: "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Location:** `git log 3147a00a` (message body)
**Type:** Error-handling / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gap's described mechanism, as for Claim 23. The deferral and the listing do exist (research doc `:145`, rubric row C12). It does not establish the narrow pre-`claude` abort case.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2+r3: same premise as Claim 23; nothing to amend in history, fix the doc and rubric row C12

The commit defers a gap whose stated mechanism ("an all-failed skill-arm regeneration reads as NOT RUN") the probe refutes. A failed `claude` run leaves an empty `<fixture>.report.md`, `skill_has_reports` returns true, and the eval fails the fixture on its `.failed` marker (Claim 23, `$FC/probe-failed.log`). The deferral itself is harmless. What would mislead a later reader is the premise.

**Evidence:** `test/skills/generate-reports.bash:332-348`, `$FC/probe-failed.log`, `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md:42`

---

## Claim 34: "There was no notion of an 'arm' in the runner ... ('Arm' exists only in `runs/review-arms/`, the review experiments)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:34`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the word "arm" names an experimental condition in the repo. Does not affect the runner claim, which is accurate.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "too broad: scripts/dd-cross-model-sweep.py and scripts/cross-model-review.py also use arms"

The runner had no arm notion (accurate); the parenthetical's "only in runs/review-arms/" is too broad, per r1's search of `scripts/`.

**Evidence:** r1 report, Claim 2.

---

## Submitted Claims

## Claim 35: "At 3147a00a the no-workflow arm's argv differs from the skill arm's only by the absent `--system-prompt-file <SKILL.md>`. `-p --strict-mcp-config --restricted --safe-mode`, `--tools Read,Grep,Glob` and the stdin prompt are identical, and no `fixture_base` file reaches the temp dir."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and the merge rubric's argv-parity row)
**Location:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:307-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full argv, temp-dir file list and stdin of one skill-arm and one no-workflow call for the divergent-design runner (tc-dd1, `CLAUDE_MODEL` set, `CLAUDE_FLAGS` unset) at 3147a00a, plus the demo-runner bats parity tests; does not establish parity when `CLAUDE_FLAGS` is set (appended identically in both arms by the same line, not executed here), for runners with a web grant or deny-record flags (lines 285-290, same code path for both arms but not executed), or for inline/repo-mode runners.

The arm switch touches only the system-prompt flag; every later flag is appended unconditionally:

```bash
# test/skills/generate-reports.bash:270-290 (at 3147a00a)
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
  claude_args+=(--strict-mcp-config --restricted --safe-mode)
  ...
  claude_args+=(--tools "$TOOLS_ARG")
  if [ -n "$WEB_GRANT" ]; then
    claude_args+=(--allowedTools "$WEB_GRANT")
  fi
  if [ "$FIXTURE_BASH" = "deny-record" ]; then
    claude_args+=("${DENY_RECORD_FLAGS[@]}")
  fi
```
(excerpt elides :275-281, the transcript-flag block, which is arm-independent; enclosing `generate_one` continues to :407 — read.)

`fixture_base` is gated on the arm; the fixture tree and REQUEST.md handling are not:

```bash
# test/skills/generate-reports.bash:307-317 (at 3147a00a)
    if [ "$FIXTURE_MODE" = "tree" ]; then
      # The no-workflow arm skips it: what it copies is skill or workflow text.
      if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then
        fixture_base "$temp_dir" "$fixture_path"
      fi
      cp -R "$fixture_path"/. "$temp_dir"/
      if [ -f "$temp_dir/REQUEST.md" ]; then
        stdin_text="$prompt"$'\n\n'"$(cat "$temp_dir/REQUEST.md")"
        rm "$temp_dir/REQUEST.md"
      fi
      rm -rf "$temp_dir"/.fixture-*
```

Executed (P1) against the real divergent-design runner, the recorded calls diff only in the system-prompt pair and the file list; stdin is byte-identical (no stdin hunk in the diff):

```
2,3d1
< ARG: --system-prompt-file
< ARG: .../tree/test/skills/../../skills/divergent-design/SKILL.md
14c12
< FILES: ./workflows/divergent-design.md
---
> FILES:
```

Both calls carry `-p --strict-mcp-config --restricted --safe-mode --output-format stream-json --verbose --tools Read,Grep,Glob --model claude-opus-5-5` in the same order. P2's tests 2 and 3 ("no system prompt file and no fixture_base files reach the model", "keeps every other flag and the same prompt") pass at 3147a00a. The DD fixtures each hold only `REQUEST.md` (paraphrased — no quote available because the claim is about directory contents: `ls -a test/skills/divergent-design/fixtures/*/` lists `REQUEST.md` alone in all five), so the no-workflow temp dir is empty apart from `.git`.

**Evidence:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:307-317`, `test/skills/divergent-design/runner.bash:17-20`, `test/generate-reports-arm.bats:297-325`, `.../cfc-submitted/argv-probe.txt`, `.../cfc-submitted/bats-arm-3147a00a.txt`

---

## Claim 36: "In the committed live run, every no-workflow call ran with tools [\"Glob\",\"Grep\",\"Read\"], mcp_servers: [], apiKeySource: \"none\", additional_directories: [], and no permission denials. Its only tool calls were `Glob **/*` and one `Grep` with no path argument."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and the research doc's "Every baseline init event lists tools …" sentence)
**Location:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl` (init and result events)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the init, result and every tool_use object (at any depth) in the five committed no-workflow transcripts, which are unchanged between 3147a00a and the working tree; does not establish what the CLI did outside what it wrote to the stream (e.g. filesystem access not logged as a tool call), nor anything about the skill-arm transcripts.

Each of the five transcripts holds exactly one init and one result event. Every init event (P4) reads:

```json
{"tools":["Glob","Grep","Read"],"mcp_servers":[],"apiKeySource":"none","additional_directories":[],"model":"claude-opus-5-5",...,"permissionMode":"default"}
```

Every result event has `"is_error":false,"subtype":"success"` and `"permission_denials":[]`. The census `.. | objects | select(.type=="tool_use")` across all five finds exactly two calls:

```json
dd1: {"name":"Glob","input":{"pattern":"**/*"}}
dd5: {"name":"Grep","input":{"pattern":"(?i)recieve","output_mode":"content"}}
```

The Grep input has no `path` key, so it searched the cwd (the empty temp repo). dd2, dd3 and dd4 made no tool call. This matches the research doc's run-table count of 2 tool calls for the arm.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl`, the other three `*.no-workflow.transcript.jsonl`, `.../cfc-submitted/nw-transcripts.txt`

---

## Claim 37: "`skill_has_reports` returns false when only a no-workflow report exists, and true once a skill-arm report does."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and `scripts/run-tests.sh`'s per-skill gate readers)
**Location:** `test/skills/runner-contract.bash:144-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function's return code for an output dir holding nothing, only `*.no-workflow.report.md`, that plus `.failed`/`.no-workflow.stamp` files, and then a skill-arm `*.report.md`; does not establish that a skill-arm report whose run failed is excluded (it is not: `.failed` markers are ignored, the pre-existing gap the research doc records), nor how callers in `scripts/run-tests.sh` act on the result.

```bash
# test/skills/runner-contract.bash:144-151 (at 3147a00a)
skill_has_reports() {
  local f
  for f in "$1/$2/output/"*.report.md; do
    [[ "$f" == *.no-workflow.report.md ]] && continue
    [ -f "$f" ] && return 0
  done
  return 1
}
```

Executed (P3), sourcing the 3147a00a file under bash:

```
empty dir: rc=1
only no-workflow report: rc=1
nw report + skill .failed: rc=1
plus skill-arm report: rc=0
```

P2's test 8 ("skill_has_reports counts skill-arm reports, never no-workflow ones") also passes at 3147a00a, using reports the generator itself wrote.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:382-392`, `.../cfc-submitted/shr-probe.txt`, `.../cfc-submitted/bats-arm-3147a00a.txt`

---

## Claim 38: "The baseline arm costs 46,463 tokens and 0.22 USD for 5 calls against the skill arm's 231,304 tokens and 1.47 USD, so adding this arm to a regeneration costs about 15% of the skill arm's spend."

**Submitted by:** performance-reviewer
**Legibility-target:** performance-reviewer (and the research doc's run table)
**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-76` (run table; same lines at 3147a00a and in the working tree); transcripts' result events
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums of the ten committed result events' `usage` (input + cache-creation + cache-read + output) and CLI-reported `total_cost_usd` for the divergent-design fixtures, and the 15% being the USD ratio; does not establish the ratio for other skills, run-to-run variance (one sample per cell), or that CLI-reported cost equals billed cost. By tokens the baseline is 20%, not 15%; the claim's "spend" reads as USD, which the research doc states the same way.

P5 sums per arm (five result events each):

```
skill:       calls 5, total tokens 231304, cost 1.469809, turns 20
no-workflow: calls 5, total tokens 46463,  cost 0.222677, turns 7
```

`modelUsage` gives the same totals and names only `claude-opus-5-5`. Rounded, 0.22 and 1.47 USD; `0.222677/1.469809 = 0.1515`, `46463/231304 = 0.2009`. The research doc's run table at 3147a00a matches:

```
| skill | 5 | 20 | 15 | 38,533 | 192,771 | 231,304 | 1.47 |
| no-workflow | 5 | 7 | 2 | 8,090 | 38,373 | 46,463 | 0.22 |
```

The working tree only adds per-negative costs to the line after the table; the figures are unchanged.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-76`, `test/skills/divergent-design/output/*.transcript.jsonl` (result events), `.../cfc-submitted/cost-sums.txt`

---

---

## Claims Requiring Attention

### Incorrect
- **Claim 23** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:145`): a failed `claude` run still writes a (possibly empty) `<fixture>.report.md` (`generate-reports.bash:332-348`), so `skill_has_reports` is true and the eval *fails* the fixture on its `.failed` marker. It is not "NOT RUN". Reword the bullet, or narrow it to aborts before the `claude` call, or drop it, and update rubric row C12's premise to match.
- **Claim 33b** (commit 3147a00a): the same premise, carried in the commit body. Nothing to amend in history. Fix the doc and the rubric row.

### Stale
- **Claim 7b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`): "it can only be made true by a baseline-only skill" predates a4d677a8. `skill_has_reports` now skips `*.no-workflow.report.md`, so no baseline report can make it true. State the current behavior.

### Mostly Accurate
- **Claim 8** (`research doc:49-52`): the first grep returns FP-180, FP-186 and FP-187. FP-097 comes from the second grep. Mention FP-180 as an irrelevant hit, or say the list is filtered.
- **Claim 13** (`research doc:76`): the negatives cost "about the same", not "the same" (dd5 0.0214 vs 0.0183 USD).
- **Claim 16** (`research doc:90`): the eval's own dd3 content regex fails on the baseline report (a period breaks `websockets?[^.]{0,160}…30%`), and dd1's content check is fused with `recommend [N]`. Say the content was found by hand reading and that the regexes pass only for dd2, dd4 and dd5.
- **Claim 25** (`test/generate-reports-arm.bats:25-30`): the real CLI 2.1.347 exits 1, not 2, on a usage error, and accepts `--bare` and a positional prompt. The stub is stricter, not equal. Adjust "as a real CLI usage error would".

- **Claim 31** (commit 0f0912f1 body, r1): "no skill or workflow text reaches the model" omits the runner-prompt qualifier the code comment now carries. History; record only.
- **Claim 33a** (commit 3147a00a body, r2): the doc does not say "only"; the harness hash also moves on code edits to transcript.jq and the runner-settings functions. History; record only.
- **Claim 34** (`research doc:34`, r1): "'Arm' exists only in runs/review-arms/" is too broad; two scripts also use arms.

### Unverifiable
- None.

## Escalations

- **E1** · `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:145` and rubric row C12 · raised by r1, r2, r3 · addressee: orchestrator · the deferred ".failed gap" rests on a mechanism the probes refute; re-word or close C12 rather than carry it to the dev cycle.

## Verdict stability

- Clusters: 36 (r3's 35 plus one r1-only claim).
- All reporting replicates agreed: 28.
- Disagreed (6): Claim 16 (r2=Verified, r3=Mostly accurate); Claim 25 (r1=r2=Verified, r3=Mostly accurate); Claim 31 (r1=Mostly accurate, r2=r3=Verified); Claim 33a (r2=Mostly accurate, r1=r3=Verified); Claim 33b (r2=r3=Incorrect, r1 did not surface it); Claim 34 (r1 only).
- Not counted as disagreement: Claim 13 (r1 and r2 split it, and each sub-claim agrees with r3's compound reading), Claims 4, 5, 10, 14, 17, 27 (surfaced by a subset, no conflicting verdict).
- Agreement rate: 28/34 clusters with 2+ reporting replicates = 82%. Incorrect verdicts were unanimous among the replicates that surfaced them.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-report-rN.md, structured per the code-fact-check skill."

**Answered:** Yes. The report is saved as `docs/reviews/code-fact-check-report-r3.md`. It covers all nine items of the claims brief: Arms comment and runner tools (26-28), stamps (3, 10, 28, 30), skill_has_reports consumers (7, 23, 29), bats names and stub strictness (24, 25), numbers recomputed with an explicit formula (12, 13), every r:N and transcript citation (14-22), harness statements (1-3, 7), the failure-pattern grep and the confine probe (8, 9), and all six commit messages (31-33; f5011719 and f732ad6c carry no checkable code claims beyond "no red, five amber" and "mark rows fixed", which are review-artifact bookkeeping outside scope).

**Out of scope:** `docs/reviews/*` content (this loop's own artifacts), except rubric row C12, read only as context for Claim 23. Also out of scope: judging whether the per-cluster conclusions are sound, and anything about hostile authors (S1).

**Escalate:** Claim 23 / 33b is the one finding that changes a decision record: the deferred "`.failed` gap" (rubric C12) rests on a mechanism the probe refutes. Whoever owns the rubric should re-word or close C12 rather than carry it to the dev cycle as written. The working tree also shows `docs/reviews/code-fact-check-report-r{1,2,3}.md` as deleted relative to HEAD (`git status`). This was there before this run and was not touched by it. This report re-creates `-r3.md`.
