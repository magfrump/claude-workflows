Commit: f732ad6c

# API Consistency Review — feat/no-workflow-baseline-arm, pass 2 (f9aeebed..f732ad6c)

**Scope:** partial, f9aeebed..f732ad6c only (fixes for pass 1). Surface: `skill_has_reports`' contract (`test/skills/runner-contract.bash`), the reserved `.no-workflow` fixture-name rule and its error message (`test/skills/generate-reports.bash`), the documented stamp grammar (`runner-contract.bash`), the `REPORT_ARM` "Arms" comment. Context only, not under review: 9c29f339..f9aeebed.
**Date:** 2026-12-15
**Based on:** pass-2 code-fact-check summary (k=1: no Incorrect or Stale claims; one Mostly Accurate, claim 2, research doc:17) and the settled-overrides table, both in the review-2 scratch `stage2-extra.md`.

## Baseline Conventions

- **Report-sidecar naming.** Every generated file is `<fixture><arm-suffix>.<kind>` in `test/skills/<skill>/output/`, kind ∈ {`report.md`, `stamp`, `failed`, `transcript.jsonl`}. The arm suffix lives in `ARM_SUFFIX` (`generate-reports.bash:137-139`, empty for `skill`, `.no-workflow` for the baseline) and is joined at `out_stem` (`:218-219`). Consumers build the paths the same way: `eval-helpers.bash:55` (`${fixture}.report.md`), `helpers.bash:42`, `${REPORT_PATH%.report.md}.failed` (`eval-helpers.bash:64`, `helpers.bash:47`).
- **One shared definition per notion.** `runner-contract.bash:127-135` says the writer, both checkers and `scripts/run-tests.sh` share these functions "so the three can never disagree about what 'has reports' or 'fresh' means". `skill_has_reports` has three consumers: `scripts/run-tests.sh:429` (per-skill `@needs-reports` gate), `eval-helpers.bash:58` (`load_eval_report`: skip vs fail) and `helpers.bash:39` (`resolve_skill_report`). `scripts/health-check.sh` does not call it. It reads the gate's NOT RUN count (`:452`).
- **Generator error messages.** `Error: <what>: <value>` on stderr, then `exit 1`, before any run. Paths and file names appear raw (`Error: skill file not found: $SKILL_FILE`, `:152`; `Error: no runner for $SKILL: $RUNNER_FILE`, `:156`). Operator env values are `%q`-quoted (`REPORT_ARM`, `:141`; `CLAUDE_FLAGS`, `:184`). Runner settings use `got '<v>'` (`runner-contract.bash:48-120`).
- **Stamp grammar.** A format line, then `<input> <sha256>` lines (`skill`, `runner`, `fixture`, `harness`) (`runner-contract.bash:206-213`). `check_report_stamp` compares only `skill|runner|fixture` and warns on `harness` (`:256-284`). "Bump [the format line] whenever the set or meaning of the lines changes" (`:201-203`).
- **Gating tests.** `skill_has_reports`' "what is not a report" cases are tested through `run-tests.sh` in `test/skills/eval-helpers-gating.bats` (e.g. `:90` "a stamp or .failed marker alone is not a report").

## Name-Pattern Audit

This range adds one new public name and one new error string. The rest is comments and tests.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "reserved arm infix .no-workflow" (error text and rule) | error message / term | `ARM_SUFFIX` (same string, called a suffix); "Writes `<fixture>.no-workflow.{…}`" (Arms comment); "A fixture whose name ends in .no-workflow" | `test/skills/generate-reports.bash:137-139, 110-117, 218-219` | Minor: the code calls the string a suffix and the fixture-side rule is about an ending, but the message calls it an "infix" (Finding 1) |
| `Error: fixture name ends in … : <name>` | error message shape | `Error: skill file not found: $SKILL_FILE`; `Error: no runner for $SKILL: $RUNNER_FILE` | `test/skills/generate-reports.bash:152, 156` | Consistent: `Error: <what>: <raw file name>`, stderr, `exit 1` before any run |
| `@test "skill_has_reports counts skill-arm reports, never no-workflow ones"` | test name | `"a stamp or .failed marker alone is not a report"` | `test/skills/eval-helpers-gating.bats:90` | Consistent in naming. Placement differs (Finding 3) |

## Findings

#### 1. The error message calls `.no-workflow` an "infix", while the code and the Arms comment treat it as a suffix or ending

**Severity:** Minor
**Location:** `test/skills/generate-reports.bash:421-425`
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** an operator who hits the refusal and greps the generator for the term

Precedent: the arm string is named `ARM_SUFFIX` in `test/skills/generate-reports.bash:137-139` and `:218-219`, and the Arms comment's rule says "A fixture whose name ends in .no-workflow" (`:116-117`)

Evidence (verbatim, `:421-425`):
```
  # The arm infix is reserved: such a fixture's skill-arm files would be
  # another fixture's no-workflow files.
  if [[ "$(basename "$f")" == *.no-workflow ]]; then
    echo "Error: fixture name ends in the reserved arm infix .no-workflow: $(basename "$f")" >&2
```

Each word is defensible alone. In an output file name, `.no-workflow` sits between the fixture and `.report.md`, so it is an infix there. In the fixture name, where the rule applies, it is a suffix. The variable that holds it is `ARM_SUFFIX`. As a result, one sentence says "ends in … infix", and a grep for "infix" finds no variable or doc term that defines it. Consumer impact is small: the message names the offending fixture, and the remedy (rename it) is clear. The bats test pins the current wording (`test/generate-reports-arm.bats:203`: `*"reserved arm infix .no-workflow: tc-1-thing.no-workflow"*`), so changing the wording means changing the test too.

**Recommendation:** Optional. Say "reserved arm suffix" in the message and the code comment, matching `ARM_SUFFIX` and "ends in", and update the test's substring. Or leave it.

#### 2. The stamp-format bump rule still reads as universal. The no-workflow exception is documented beside it but does not qualify it

**Severity:** Informational
**Location:** `test/skills/runner-contract.bash:201-216`
**Move:** 3 (consumer contract / documentation drift)
**Confidence:** Medium
**Legibility-target:** the next editor who adds a stamp line and asks whether to bump `REPORT_STAMP_FORMAT`

Evidence (verbatim):
```
# The stamp's first line. Bump it whenever the set or meaning of the lines
# changes, so every older stamp reads as stale ("stamp format") rather than as
# a changed input.
REPORT_STAMP_FORMAT="format 2"
...
# A no-workflow arm's stamp (generate-reports.bash, "Arms") adds one last line,
# "arm no-workflow": not an input and never compared, so the format line stays
# the same and skill-arm stamps are unaffected.
```

This closes pass-1 finding 2 (C2): the grammar now names the `arm` line, and the reason it gets no format bump is correct. `check_report_stamp` greps only `^(skill|runner|fixture) ` and `^harness `, so a trailing `arm` line is invisible to it. Verified: the committed `tc-dd5-…no-workflow.stamp` is the five skill-arm lines plus `arm no-workflow`. The remaining tension is that the bump rule 13 lines earlier still says "whenever the set … of the lines changes", and the no-workflow stamp does change the set. The exception holds only because nothing reads no-workflow stamps. If a later edit makes something check them, the grammar has two line sets under one format string. Nothing breaks now.

**Recommendation:** Optional. Add the condition to the bump rule ("…of the lines a checker reads changes") so the rule and its exception agree.

#### 3. The new `skill_has_reports` negative case is tested on the function directly, not through `run-tests.sh` like its sibling case

**Severity:** Informational
**Location:** `test/generate-reports-arm.bats:208-218`
**Move:** 3 (trace the consumer contract)
**Confidence:** Medium
**Legibility-target:** a maintainer looking for where `skill_has_reports`' "not a report" cases are pinned

Evidence (verbatim, `:208-218`):
```
@test "skill_has_reports counts skill-arm reports, never no-workflow ones" {
  source "$TEST_TMPDIR/test/skills/runner-contract.bash"
  ...
  if skill_has_reports "$sk" demo; then echo "counted a no-workflow report"; return 1; fi
```

Pass-1 finding 1 (C1) was about a consumer: `run-tests.sh:429` would run a skill's gated suites when only no-workflow reports exist. The fix at `runner-contract.bash:147` (`[[ "$f" == *.no-workflow.report.md ]] && continue`) is correct, and all three consumers call the function, so the function-level test covers them by construction. The sibling cases ("a stamp or .failed marker alone is not a report") are tested through `run-tests.sh` in `test/skills/eval-helpers-gating.bats:90`, so a reader looking there for the "not a report" list will not find this case. This is a placement inconsistency, not a coverage hole.

**Recommendation:** Optional. Add a one-line case in `eval-helpers-gating.bats` ("a no-workflow report alone is not a report": touch `alpha/output/tc-1.md.no-workflow.report.md`, assert `alpha-eval.bats` did not run), or add a pointer comment there.

## What Looks Good

- **`skill_has_reports` narrowing is backward-compatible for every current consumer.** It only drops `*.no-workflow.report.md`, which no consumer reads. The other three gates still build skill-arm paths (`eval-helpers.bash:55`, `helpers.bash:42`). A skill with both arms still reads as having reports: checked live, `skill_has_reports test/skills divergent-design` is true. The docstring now says which arm counts and points to "Arms", so the shared-definition promise (`:127-131`) holds for the new arm. No other glob over `output/*.report.md` exists outside `runner-contract.bash:146` (searched `scripts/`, `hooks/`, `test/` excluding `test/skills/*/output/`).
- **The reserved-name rule is exactly as wide as the collision.** Fixture F's skill-arm files collide with fixture G's no-workflow files only when F = G + `.no-workflow`, and `*.no-workflow` refuses exactly that case. Inline fixtures with extensions (`x.txt` → `x.txt.no-workflow.report.md`) cannot collide. The refusal runs in the collection loop, before any `generate_one`, in both arms, and is pinned for both (`generate-reports-arm.bats:196-206`). It fails closed per H2. The fact-check's note on a wrong-type `.no-workflow` entry being silently skipped does not weaken the guarantee: no run, so no files.
- **The error shape matches its neighbours:** `Error:` prefix, raw file name like the other path errors, stderr, `exit 1`. The A2 fix makes the `REPORT_ARM` test assert the `%q`-quoted value it promises (`:189-190`).
- **The Arms comment now states its own limits:** which skills stay listed and why none is invocable (`RUNNER_ALLOWED_TOOLS` at `runner-contract.bash:16` has no Skill tool), that the baseline is clean only for a neutral `fixture_prompt`, that the `skill` stamp line is kept for pairing (closing C3), and that `skill_has_reports` ignores the arm's files. The comment, the code and the tests agree.
- **Test hygiene:** bare `! grep` negations, which errexit exempts, are replaced with `run … ; [ "$status" -eq 1 ]`. `bats test/generate-reports-arm.bats`: 8/8 ok (output in review-2/api/arm-bats.txt; process exited, nothing left running).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Error message says "infix" for a string the code names `ARM_SUFFIX` and the rule calls an ending | Minor | `test/skills/generate-reports.bash:421-425` | Medium |
| 2 | Format-bump rule still says "set of lines", though no-workflow stamps add a line without a bump (correct today, because unread) | Informational | `test/skills/runner-contract.bash:201-216` | Medium |
| 3 | New `skill_has_reports` negative case lives apart from its sibling gating cases | Informational | `test/generate-reports-arm.bats:208-218` | Medium |

## Overall Assessment

The range closes pass-1 API findings 1-3 (C1, C2, C3) and the reserved-name gap (C4) in ways consistent with the codebase. `skill_has_reports` keeps one definition for all three consumers and changes no current consumer's behaviour. The stamp grammar now documents the `arm` line. The new refusal follows the generator's error conventions. What remains is wording ("infix" vs suffix), one rule sentence that could carry its exception, and one test placement. All are optional, fixable in place, and none affects a consumer. Clean to merge on API-consistency grounds.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/api-consistency-review-2026-12-15.md, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. This report overwrites pass 1's. I checked all four in-scope surfaces against their consumers: `scripts/run-tests.sh:429`, `test/skills/eval-helpers.bash:58`, `test/skills/helpers.bash:39`, and `scripts/health-check.sh`, which does not call `skill_has_reports` and only reads the gate's count at `:452`. I ran the arm suite (8/8).
- **Out of scope:** 9c29f339..f9aeebed (the arm itself, live outputs, the research doc's body beyond this range's edits). The research-doc wording edits in this range are covered by the fact-check: claim 2's "as for any generator edit" should be "as for any edit to a generator code line". That is a doc-accuracy point, not API surface, and I did not re-raise it. Settled overrides (CLAUDE_FLAGS, runner scope, RETURN trap, `--tools` arity, `RUNNER_ALLOWED_TOOLS` naming) were not re-raised.
- **Escalate:** None.
