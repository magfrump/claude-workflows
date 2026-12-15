Commit: f9aeebed

# Performance Review — feat/no-workflow-baseline-arm

**Scope:** branch diff `9c29f339...f9aeebed` in `/workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm` (code: `test/skills/generate-reports.bash`, `test/generate-reports-arm.bats`; doc: `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`; run data under `test/skills/divergent-design/output/` treated as data)
**Date:** 2026-12-15
**Based on:** shared review block (pass 1) and the k=1 code-fact-check summary plus matching override-log rows (`stage2-extra.md`)

## Data Flow and Hot Paths

`generate-reports.bash` is an operator-run CLI (cold path): one invocation per skill per arm, one paid `claude -p` call per fixture, run in sequence. The diff adds a `REPORT_ARM` switch that (a) validates the value once at startup, (b) appends one stamp line per fixture, (c) omits `--system-prompt-file` and `fixture_base` for the `no-workflow` arm, and (d) suffixes output names. N is the fixture count per skill (5 for divergent-design; 23 runners exist). The only expensive resources are model quota for the live run and bats suite time.

Measured costs, used as baselines below:
- Live run, from each transcript's result event (`total_cost_usd`), summed: skill arm 1.469 USD (dd1 0.480, dd2 0.471, dd3 0.464, dd4 0.033, dd5 0.021); no-workflow arm 0.223 USD (dd1 0.068, dd2 0.055, dd3 0.046, dd4 0.035, dd5 0.018). These match the research doc's table (1.47 / 0.22 / 1.69).
- New bats suite: `timeout 300 bats test/generate-reports-arm.bats` at f9aeebed, 6/6 ok, 3.41 s wall (2.17 s user), output in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-1/perf/bats-arm.txt`.

## Findings

#### The follow-up cut unit re-runs the baseline arm on inputs the cut cannot change

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:187` (diff line `+...and re-run this measurement on both arms after it.`)
**Move:** Find the work that moved to the wrong place / price the deployment environment (quota)
**Classification:** Micro (fixed per-run spend) / Cold path (manual, once per cut)
**Confidence:** High
**Legibility-target:** doc (research note, "For the dev cycle")
**Baseline:** 0.223 USD for one no-workflow pass over the 5 DD fixtures, from the `total_cost_usd` fields of the five `*.no-workflow.transcript.jsonl` result events at f9aeebed

Evidence (verbatim):
```
+The unit must keep the `step 1 diverge` and `recommend [N]` tokens or update `test/skills/divergent-design/expected-verdicts.bash` in the same change, and re-run this measurement on both arms after it.
```
```
+      # The no-workflow arm skips it: what it copies is skill or workflow text.
+      if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then
```
The W3 cut edits `workflows/divergent-design.md`, which reaches the model only through `fixture_base` (skill arm) and, for the skill text, `--system-prompt-file` (skill arm). The no-workflow arm receives neither, so its inputs are identical before and after the cut; re-running it buys a second sample of the same cell (variance), not a measurement of the change. Cost is small (about 0.22 USD and five calls), so this is a scoping note, not a defect. If the intent is a variance sample, say so; otherwise only the skill arm (about 1.47 USD) needs re-running.

**Recommendation:** Reword to "re-run the skill arm after it (the baseline's inputs do not change)", or keep both and state the second baseline run is for run-to-run variance, which the doc already names as a gap ("One sample per cell; no variance").

#### The no-workflow arm spends quota on any skill, including runners whose prompt still carries skill text

**Severity:** Informational
**Location:** `test/skills/generate-reports.bash:125-133` and `:259-263`
**Move:** Price the deployment environment (paid calls that measure nothing)
**Classification:** Micro / Cold path (operator CLI)
**Confidence:** Medium (relies on fact-check claim 27; I did not re-verify each of the 23 runners)
**Legibility-target:** code comment (`Arms` block, lines 97-107)
**Baseline:** no baseline available — flagged as speculative

Evidence (verbatim):
```
REPORT_ARM="${REPORT_ARM:-skill}"
case "$REPORT_ARM" in
  skill) ARM_SUFFIX="" ;;
  no-workflow) ARM_SUFFIX=".no-workflow" ;;
```
```
#                     flags, but no --system-prompt-file (Claude Code's own
...
#                     no skill or workflow text reaches the model.
```
The fact-check report (claim 27, Mostly Accurate) says other runners' prompts carry skill text, so "no skill text reaches the model" holds for DD, not every skill. The arm accepts any skill and runs every fixture with no warning, so a no-workflow pass over such a skill pays for N calls whose output is a contaminated baseline. Cost scales with fixture count per skill; nothing in the diff runs this automatically, so exposure is limited to an operator choosing the wrong skill.

**Recommendation:** Narrow the `Arms` comment to "for runners whose prompt carries no skill text (divergent-design today)", which the fact-check already asks for; an allowlist of baseline-clean skills is optional and only worth it if more arms get run.

## Endorsements

- The arm adds no per-fixture work beyond one string append and a conditional on argv construction; validation of `REPORT_ARM` happens once, before `mkdir -p` and before any fixture runs, so a bad value costs zero paid calls. [read: test/skills/generate-reports.bash:125-133,228,259-263,298]
- An unknown arm exits at line 131, before `mkdir -p "$OUTPUT_DIR"` (line 201) and the fixture loop (line 422), so it cannot reach the `claude` call. The stub-backed bats test 6 exercises this and passed at f9aeebed. [read: test/skills/generate-reports.bash:125-133,201,422-424]
- The no-workflow arm's per-fixture cost on the three routed DD fixtures is roughly a tenth of the skill arm's (0.046-0.068 vs 0.464-0.480 USD), so adding it to a measurement roughly adds 15% to the run's cost. [read: test/skills/divergent-design/output/*.transcript.jsonl result events, total_cost_usd]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Follow-up cut re-runs baseline on unchanged inputs | Informational | `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:187` | High |
| 2 | No-workflow arm pays for contaminated baselines on non-DD runners | Informational | `test/skills/generate-reports.bash:125-133,259-263` | Medium |

## Overall Assessment

Performance posture is fine. The change is a cold-path operator CLI switch that adds constant work per fixture; the new bats suite runs in 3.4 s with `claude` stubbed; and the paid measurement cost 1.69 USD across 10 calls, of which the new arm is 0.22 USD. Neither finding blocks merge. Both are wording fixes that keep future paid runs from buying nothing: one in the research doc's follow-up instruction, one in the `Arms` comment, which the fact-check already flagged for accuracy. No profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/performance-review-2026-12-15.md, structured per the performance-reviewer skill."
- **Answered:** Yes. The report is saved at that path and follows the skill's structure: header, data flow, findings with baseline, classification, endorsements, summary table and overall assessment. Every finding carries Severity, Location, verbatim Evidence, Confidence and a Legibility-target tag.
- **Out of scope:**
  - Pre-existing and not in the diff: the skill-arm stamp hashes `skills/<skill>/`, the runner and the fixture, but not the live `workflows/divergent-design.md` that `fixture_base` copies. A workflow edit therefore leaves skill-arm stamps "fresh". This concerns correctness and regeneration triggers, not performance.
  - Cosmetic, not performance: the `sh: 0: getcwd() failed` lines in the bats output. Teardown removes `TEST_TMPDIR` while it is still the cwd.
  - The fact-check's Incorrect claims (18a, 20, 24b) are accuracy and test-strength issues for other critics.
- **Escalate:** None.
- **Questions/Decisions:** None. The override-log rows (CLAUDE_FLAGS word-splitting, the RETURN-trap temp-dir leftover, `--tools` variadic) are settled decisions and were not refiled.
