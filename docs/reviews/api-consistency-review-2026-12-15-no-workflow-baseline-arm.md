Commit: 3147a00a

# API Consistency Review: feat/no-workflow-baseline-arm, final confirming pass (9c29f339...3147a00a)

**Scope:** the full branch, `git diff 9c29f339...HEAD`. Surfaces: the `REPORT_ARM` env var and its values, output file naming (`<fixture>.no-workflow.*`), the stamp grammar, `skill_has_reports`' contract and its consumers (`scripts/run-tests.sh`, `test/skills/eval-helpers.bash`, `test/skills/helpers.bash`), the error messages, and the usage text. Live outputs and `docs/reviews/*` are context only.
**Date:** 2026-12-15
**Based on:** the merged stage-1 code-fact-check (k=3, `docs/reviews/code-fact-check-report.md`, Commit 3147a00a), its escalation E1, and the settled-overrides table, all from review-3 `stage2-extra.md`. Settled rows and C12/E1 (the `.failed`-gap premise) are not re-raised.

## Baseline Conventions

- **Generator operator inputs.** Positional `<skill> [fixture-prefix]` (`test/skills/generate-reports.bash:133-134`). Everything else is an `UPPER_SNAKE` env var listed under the header's "Environment:" (`:121-125`): `CLAUDE_MODEL`, `CLAUDE_FLAGS`. The `${1:?Usage: …}` string names only the positionals. Env vars are documented in the header, not in the usage string.
- **Enumerated setting values.** Lowercase, hyphenated, validated by `case`, with the refusal phrased `<NAME> must be <a>, <b> or <c>, got <value>` (`runner-contract.bash:48` FIXTURE_MODE, `:67` FIXTURE_BASH `deny-record`). Operator env values are `%q`-quoted in errors (`generate-reports.bash:184`, CLAUDE_FLAGS). Runner values use `'<v>'`.
- **Generator errors.** `Error: <what>: <value>` on stderr, then `exit 1`, before any run (`:152`, `:156`, `:184`).
- **Output sidecars.** `test/skills/<skill>/output/<fixture>.<kind>`, kind ∈ {`report.md`, `stamp`, `failed`, `transcript.jsonl`}, admitted by `.gitignore:9-13`. Consumers build paths from the fixture name: `eval-helpers.bash:55`, `helpers.bash:42`, and the `.failed` path via `${…%.report.md}.failed` (`eval-helpers.bash:64`, `helpers.bash:47`). The only glob over `output/*.report.md` is `skill_has_reports` (`runner-contract.bash:146`). I searched `scripts/`, `hooks/`, `test/` and `.gitignore`.
- **Shared definitions.** "has reports" and "fresh" are each defined once, in `runner-contract.bash` (`:127-131`). Consumers: `scripts/run-tests.sh:429`, `eval-helpers.bash:58`, `helpers.bash:39`. `scripts/health-check.sh:452` only reads the gate's NOT RUN count.
- **Stamp grammar.** A format line, then one `<key> <sha256>` line per input (`skill`, `runner`, `fixture`, `harness`) (`runner-contract.bash:207-237`). `check_report_stamp` reads only `^(skill|runner|fixture) ` and `^harness ` (`:271-280`).
- **Generator test isolation.** The suites that drive the generator clear its env inputs in `setup()`, so "the caller's environment must not reach the argv under test" (`test/generate-reports.bats:15-18`; `test/generate-reports-web-grant.bats:18`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `REPORT_ARM` | env var | `CLAUDE_MODEL`, `CLAUDE_FLAGS` (generator env); `FIXTURE_MODE`, `FIXTURE_BASH` (runner settings) | `test/skills/generate-reports.bash:121-125`; `test/skills/runner-contract.bash:27-32` | Consistent in shape: `UPPER_SNAKE`, listed under "Environment:" with its default, and kept out of runner settings on purpose because those are a gating stamp input (research doc). Its `REPORT_` prefix is shared with the internal globals `REPORT_PATH` and `REPORT_STAMP_FORMAT`, neither of which is an env input, so nothing collides. Not cleared by the sibling suites' env isolation (Finding 1) |
| `skill`, `no-workflow` | enum values | `inline`/`repo`/`tree`; `deny-record` | `test/skills/runner-contract.bash:45-70` | Consistent: lowercase and hyphenated, validated by `case`, default `skill` |
| `Error: REPORT_ARM must be skill or no-workflow, got <%q>` | error message | `FIXTURE_MODE must be inline, repo or tree, got '…'`; `… refuses CLAUDE_FLAGS (got: <%q>)` | `runner-contract.bash:48`; `generate-reports.bash:184` | Consistent: `must be … got`, `%q` for operator env, stderr, `exit 1` before any run |
| `Error: fixture name ends in the reserved arm suffix .no-workflow (…): <name>` | error message | `Error: skill file not found: $SKILL_FILE`; `Error: no runner for $SKILL: $RUNNER_FILE` | `generate-reports.bash:152, 156` | Consistent. Pass-2 finding 1 ("infix" against `ARM_SUFFIX`) is closed: it now says "suffix" |
| `<fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl}` | file names | `<fixture>.report.md`, `.stamp`, `.failed`, `.transcript.jsonl` | `generate-reports.bash:11-18, 218-234`; `.gitignore:9-13` | Consistent: same kinds and same directory, so `.gitignore` admits them with no new rule. The infix keeps the `<kind>` extension last, which `${…%.report.md}` path-building relies on |
| `ARM_SUFFIX`, `out_stem` | internal globals/locals | `OUTPUT_DIR`, `FIXTURE_DIR`, `report_path`, `failed_path` | `generate-reports.bash:146-149, 220-234` | Consistent (`UPPER_SNAKE` globals, `snake_case` locals) |
| stamp line `arm no-workflow` | stamp key | `skill <h>`, `runner <h>`, `fixture <h>`, `harness <h>` | `runner-contract.bash:230-237` | Consistent: `<key> <value>`, lowercase key, last line. The value is a word, not a hash, and the line is documented as never read |
| `skill_has_reports` (narrowed contract) | shared function | `check_report_stamp`, `report_stamp` | `runner-contract.bash:137-151, 257-282` | Consistent. The docstring names which arm counts and points to "Arms" |
| `test/generate-reports-arm.bats` | test file | `test/generate-reports.bats`, `test/generate-reports-web-grant.bats` | `test/generate-reports*.bats` | Consistent: `generate-reports-<facet>.bats`, the same setup shape and the same strict stub pattern |

## Findings

#### 1. `REPORT_ARM` reaches the generator's existing test suites: an exported value turns 29 of their 54 tests red

**Severity:** Inconsistent
**Location:** `test/generate-reports.bats:15-18`, `test/generate-reports-web-grant.bats:18` (the new var is added only at `test/generate-reports-arm.bats:21`)
**Move:** 3 (trace the consumer contract), 1 (baseline: generator test isolation)
**Confidence:** High (probed)
**Legibility-target:** an operator who ran `export REPORT_ARM=no-workflow` for a measurement and later runs `scripts/run-tests.sh` or the health check in the same shell

Evidence (verbatim):
```
# test/generate-reports.bats:15-18
  # The caller's environment must not reach the argv under test, and the stub
  # lists its working directory, which must not be the repo root (395k files
  # there made this suite take 10-14 s).
  unset CLAUDE_MODEL CLAUDE_FLAGS
# test/generate-reports-web-grant.bats:18
  unset CLAUDE_MODEL CLAUDE_FLAGS
# test/generate-reports-arm.bats:21
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```

The branch adds a third generator env input, and its own suite clears it. The two older suites drive the same generator, and their setups state the rule ("The caller's environment must not reach the argv under test"), but they still clear only the original two. `scripts/run-tests.sh` passes the environment through: its header lists only `RUN_TESTS_NOT_RUN_FILE` as unset before bats (`:18-23`). Probe: `REPORT_ARM=no-workflow bats test/generate-reports.bats test/generate-reports-web-grant.bats` gave 29 `not ok` out of 54. The first failure was `generate-reports.bats` line 68, where `--system-prompt-file …/SKILL.md` is missing from the argv. Output is in the review-3 scratch `api/leak-probe.txt`. Without the variable, both suites pass. The red tests point at the generator's argv and file names, not at a stray env var. That is the misattribution these `unset` lines exist to prevent. The research doc's own run uses an inline `REPORT_ARM=… bash …`, which does not leak. An `export` does.

**Recommendation:** Add `REPORT_ARM` to the `unset` in both setups (`test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`). That is a two-line change with no behaviour change when the variable is unset.

#### 2. The `skill_has_reports` "not a report" case for no-workflow files still sits apart from its sibling gating cases (carried from pass 2, finding 3)

**Severity:** Informational
**Location:** `test/generate-reports-arm.bats:209-218`; siblings at `test/skills/eval-helpers-gating.bats:90`
**Move:** 3 (trace the consumer contract)
**Confidence:** Medium
**Legibility-target:** a maintainer looking for where the "what is not a report" cases of the run-tests gate are pinned

Evidence (verbatim):
```
# test/generate-reports-arm.bats:209
@test "skill_has_reports counts skill-arm reports, never no-workflow ones" {
# test/skills/eval-helpers-gating.bats:90
@test "a stamp or .failed marker alone is not a report" {
```

All three consumers call the one function, so the function-level test covers them. The gate's other exclusions are tested through `run-tests.sh` in `eval-helpers-gating.bats`, which has no no-workflow case (`rg no-workflow test/skills/eval-helpers-gating.bats` finds nothing). This is a placement point, not a coverage hole. It is unchanged since pass 2, where it was optional.

**Recommendation:** Optional. Add a one-line case in `eval-helpers-gating.bats` (a `tc-1.md.no-workflow.report.md` alone runs no `alpha` suite), or a pointer comment there.

## What Looks Good

- **Pass-2 findings 1 and 2 are closed.** The refusal and its comment now say "reserved arm suffix", matching `ARM_SUFFIX` (`generate-reports.bash:421-425`; test `generate-reports-arm.bats:197-207`). The format-bump rule now scopes itself to "the lines check_report_stamp reads", and the exception sits in the same sentence (`runner-contract.bash:201-204`).
- **The skill arm's contract is unchanged.** It keeps the same argv (the `--system-prompt-file` position moves inside the array, and the order the stub records is unchanged; `generate-reports-arm.bats:106-122` diffs explicit `REPORT_ARM=skill` against the default), the same file names (`ARM_SUFFIX` is empty), and the same stamp lines. Only stdout gains `(arm: <arm>)`. No script or test parses the `--- Generating:`, `Generating reports for` or `Done. Run eval` lines (searched `scripts/`, `test/`, `hooks/`, `skills/`, `workflows/`).
- **The `skill_has_reports` narrowing is backward-compatible.** It drops only `*.no-workflow.report.md`, which no consumer reads. On the real tree, divergent-design still counts through its skill-arm reports. The no-workflow `.failed` marker (`<fixture>.no-workflow.failed`) cannot be mistaken for a skill-arm one, because consumers derive `.failed` from `<fixture>.report.md`.
- **The stamp grammar holds.** The committed `tc-dd5-….no-workflow.stamp` is byte-for-byte the skill-arm stamp's five lines plus `arm no-workflow`, as documented at `runner-contract.bash:214-216` and pinned at `generate-reports-arm.bats:165-167`.
- **Fail closed (H2).** An unknown arm is refused before `SKILL_FILE` or the runner is even read, and the error names the `%q`-quoted value, pinned for `baseline`, `"no-workflow "` and `Skill` (`:184-195`). A reserved-suffix fixture is refused in both arms before any run.
- **The documentation agrees with the code.** The usage block gains a `REPORT_ARM=no-workflow` example line (`:9`), "Environment:" lists it with its default (`:122`), and "Arms" states the file names, what is skipped, and the limit on a clean baseline (a neutral `fixture_prompt`).
- `bats test/generate-reports-arm.bats`: 8/8 ok (review-3 scratch `api/arm-bats.txt`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `REPORT_ARM` not cleared in the older generator suites' `setup()`; exported, it fails 29/54 of their tests | Inconsistent | `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18` | High |
| 2 | No-workflow "not a report" case lives apart from the gating suite's sibling cases (carried, optional) | Informational | `test/generate-reports-arm.bats:209-218` | Medium |

## Overall Assessment

The branch's public surface follows the generator's conventions. The env var name and its values, the error messages, the sidecar naming, the stamp line and the narrowed `skill_has_reports` contract all match their neighbours, and no existing consumer's behaviour changes. The pass-2 wording and rule findings are closed. One real gap remains: the new env input was not added to the env isolation that the two older generator suites already apply to `CLAUDE_MODEL` and `CLAUDE_FLAGS`. An exported `REPORT_ARM` therefore shows up as 29 unrelated-looking generator failures. It is a two-line fix in place, it does not affect the measurement or the committed outputs, and it does not reflect a missed survey of conventions. The new suite applies the rule itself. Clean to merge on API-consistency grounds once Finding 1 is fixed or deliberately waived.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/api-consistency-review-2026-12-15.md, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. This report overwrites pass 2's. I reviewed the full branch against every listed surface: `REPORT_ARM` and its values, the `.no-workflow` file naming, the stamp grammar, `skill_has_reports` and its three consumers, the error messages and the usage text. I ran one env-leak probe and the arm suite. Both finished under `timeout`. A concurrent `bats` run visible in `ps` (PIDs 242419 and up, running all three generator suites) belongs to another session, and I did not touch it.
- **Out of scope:** the research doc's measurement claims and the `.failed`-gap wording (fact-check claims 23/7b and escalation E1, owned by the orchestrator), the settled overrides (CLAUDE_FLAGS word-splitting, runner scope, the RETURN trap, `--tools` arity, `RUNNER_ALLOWED_TOOLS` naming), and the live output contents.
- **Escalate:** None. Finding 1 is a fix-in-place item for the loop.
