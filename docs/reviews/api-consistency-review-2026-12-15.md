Commit: f9aeebed

# API Consistency Review — feat/no-workflow-baseline-arm

**Scope:** branch diff `9c29f339...f9aeebed`: the public surface of `test/skills/generate-reports.bash` (env var `REPORT_ARM` and its values, `<fixture>.no-workflow.*` output names, the stamp's `arm` line, console messages), plus its consumers in `test/skills/runner-contract.bash`, `test/skills/{helpers,eval-helpers}.bash`, `scripts/run-tests.sh`, `scripts/health-check.sh`, `.gitignore`
**Date:** 2026-12-15
**Based on:** the loop-pass code-fact-check summary and the matching `docs/reviews/override-log.md` rows (stage2-extra.md); those rows are treated as settled

## Baseline Conventions

- **Generator configuration surface.** `generate-reports.bash` takes two positionals (`<skill> [fixture-prefix]`) and no flags. Operator-level knobs are env vars with an empty-means-default rule: `CLAUDE_MODEL` (`${CLAUDE_MODEL:-}`, empty means inherit) and `CLAUDE_FLAGS` (`${CLAUDE_FLAGS:-}`). Per-skill knobs are `FIXTURE_*` runner settings (`FIXTURE_TOOLS`, `FIXTURE_MODE`, `FIXTURE_TRANSCRIPT`, `FIXTURE_BASH`). `runner-contract.bash` validates them, and they shape the gating stamp through `runner.bash`'s hash.
- **Enum values.** Lowercase, hyphenated where multi-word: `inline|repo|tree`, `deny-record`, `none` (runner-contract.bash:45-70).
- **Errors.** `Error: <subject>: X must be A, B or C, got '<value>'` goes to stderr, then `exit 1` / `return 1` (runner-contract.bash:48, 62, 67, 110). One sibling quotes with `printf '%q'` instead of `'...'` (generate-reports.bash:173, `(got: %q)`).
- **Output naming.** `output/<fixture>.<sidecar>`, where `<fixture>` is the full fixture file or directory name (it may contain dots, e.g. `tc-1-thing.txt`). Sidecars: `.report.md`, `.stamp`, `.failed`, `.transcript.jsonl`. Consumers address a fixture by its exact name and derive sidecars with `${REPORT_PATH%.report.md}.<ext>` (helpers.bash:42-48, eval-helpers.bash:55, 64, 712). Exactly one consumer globs: `skill_has_reports` (`output/*.report.md`, runner-contract.bash:142-148), which gates `@needs-reports` suites in `scripts/run-tests.sh:393-420`. `.gitignore:9-13` admits the four sidecar extensions at the top level of `output/`.
- **Stamp format.** `REPORT_STAMP_FORMAT` ("format 2") comes first, then one `<input> <sha256>` line per input: `skill`, `runner`, `fixture`, plus `harness` (informational). Owner: `report_stamp` in runner-contract.bash:198-230. Rule at :198-200: "Bump it whenever the set or meaning of the lines changes". `check_report_stamp` reads only `^(skill|runner|fixture) ` and `^harness `.
- **"Arm" vocabulary elsewhere.** The archived `archive/benchmark/scripts/review-arms.py:35,122` uses a CLI flag `--arms` with arms named for the configuration they run (`base`, `small`, `opus-k3`), each written to its own subdirectory `<out>/<arm>/`. In `runs/review-arms/baseline-2026-08-06/`, "baseline" means the full pipeline, i.e. the treatment.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `REPORT_ARM` | env var | `CLAUDE_MODEL`, `CLAUDE_FLAGS`; `REPORT_PATH` (format suites' input), `REPORT_STAMP_FORMAT` (constant) | `test/skills/generate-reports.bash:110-114`; `test/skills/*-format.bats` (e.g. `ui-visual-review-format.bats:6-13`); `test/skills/runner-contract.bash:201` | Consistent. SCREAMING_SNAKE env var with empty-means-default, like `CLAUDE_*`. The `REPORT_` prefix matches the harness's "about a generated report" family. Minor risk: `REPORT_PATH` is read by the suites, `REPORT_ARM` only by the generator. The Environment block documents this. |
| `skill` (value) | enum value | `inline`, `repo`, `tree`, `none` | `test/skills/runner-contract.bash:45-51` | Consistent shape |
| `no-workflow` (value) | enum value | `deny-record`; archived arm names `base`, `small`, `opus-k3` | `test/skills/runner-contract.bash:56-58`; `archive/benchmark/scripts/review-arms.py:35,122` | The shape is consistent (lowercase, hyphenated). The meaning is asymmetric against `skill`; see Finding 4 (Informational). |
| `<fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl}` | output file names | `<fixture>.report.md`, `<fixture>.stamp`, `<fixture>.failed`, `<fixture>.transcript.jsonl` | `test/skills/generate-reports.bash:11-18`; `.gitignore:9-13` | Consistent. The infix goes before the sidecar extension, so the `%.report.md` derivations and the gitignore admits work unchanged. One glob consumer is affected; see Finding 1. |
| `arm <value>` stamp line | stamp schema key | `skill <sha>`, `runner <sha>`, `fixture <sha>`, `harness <sha>` | `test/skills/runner-contract.bash:203-230` | Inconsistent in kind: the first line in the stamp that is not an `<input> <sha256>` line. See Finding 2. |
| `(arm: <value>)` console suffix; `Done. No eval suite grades the <arm> arm; ...` | console messages | `--- Generating: <fixture> ---`, `Done. Run eval tests with:` | `test/skills/generate-reports.bash` at 9c29f339 | Consistent. Same lines, a parenthetical added. No consumer parses generator stdout (see What Looks Good). |
| `ARM_SUFFIX`, `out_stem` | internal variables | `OUTPUT_DIR`, `report_path` | `test/skills/generate-reports.bash:135-138, 203-223` | Private. Matches the global-UPPER / local-lower split. |

## Findings

#### 1. Baseline-only reports would switch on a skill's report-gated suites, which then fail

**Severity:** Minor
**Location:** `test/skills/runner-contract.bash:137-148` (unchanged consumer); `test/skills/generate-reports.bash:104-107`
**Move:** 3 (consumer contract)
**Confidence:** High on the mechanism; impact is latent (no skill has baseline-only reports today)
**Legibility-target:** for-author

Evidence (verbatim):
```
# skill_has_reports <skills_test_dir> <skill>: true when the skill's output
# directory holds at least one generated <fixture>.report.md. This is the one
# definition of "the skill has reports": run-tests.sh runs a skill's
# report-dependent suites only then, and once it is true a missing report for
# one of that skill's fixtures is a failure, never a skip.
skill_has_reports() {
  local f
  for f in "$1/$2/output/"*.report.md; do
```
```
#                     transcript.jsonl} beside the skill arm's files, which it
#                     never touches; no eval suite grades them. Its stamp adds
```

`<fixture>.no-workflow.report.md` matches `*.report.md`. Suppose someone commits a baseline run for a skill with no committed skill-arm reports, which the header advertises as `REPORT_ARM=no-workflow ./generate-reports.bash <skill>` for any skill. `skill_has_reports` then turns true. `run-tests.sh` runs that skill's `@needs-reports` suites, and every fixture fails with "no report". The generator's own message ("No eval suite grades the no-workflow arm") becomes false in that case: the suite runs and fails on that skill's missing skill-arm reports. The research doc and the fact-check residue both note this, and say it does not arise for divergent-design. Neither the generator nor the predicate guards against it.

**Recommendation:** Make the definition match the doc. Either have `skill_has_reports` skip `*.no-workflow.report.md` (more generally, any arm infix), or have the generator refuse `REPORT_ARM=no-workflow` for a skill where `skill_has_reports` is false. Also add one line to the predicate's comment saying which file names count.

#### 2. The stamp gains a non-input line; its owning grammar and format rule are not updated

**Severity:** Minor
**Location:** `test/skills/generate-reports.bash:228`; `test/skills/runner-contract.bash:198-211`
**Move:** 3 (documentation drift) / 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `"<input> <sha256>"` lines after a format line used in `test/skills/runner-contract.bash:203-230`

Evidence (verbatim):
```
  [ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"
```
```
# The stamp's first line. Bump it whenever the set or meaning of the lines
# changes, so every older stamp reads as stale ("stamp format") rather than as
# a changed input.
REPORT_STAMP_FORMAT="format 2"

# report_stamp <skills_test_dir> <skill> <fixture>: the provenance stamp of a
# report generated now for <fixture>: the format line, then one
# "<input> <sha256>" line per input:
```

`report_stamp` is documented as the one definition of the stamp. The generator now appends a fifth kind of line outside it: `arm no-workflow`, which is a label, not a hash of an input. The format line is still "format 2". So a "format 2" stamp may now carry a line the format's owner does not define, and the arm is marked only by presence (skill-arm stamps carry no `arm` line). This breaks nothing today. `check_report_stamp` greps only the known keys, and no checker reads `.no-workflow.stamp` files: their fixture name would hash as `absent`. Not bumping the format was deliberate and is right, because a bump would make every skill-arm stamp stale. But neither the grammar comment nor the generator's Output block (generate-reports.bash:13-16, "a format line, hashes of the skill, its runner and the fixture, and an informational hash of the shared harness") mentions the extra line. The next person to edit `report_stamp` or `check_report_stamp` will not know it exists.

**Recommendation:** Document the optional trailing `arm <name>` line in `report_stamp`'s comment: absent means the skill arm, it is not an input and is never compared. Alternatively, have `report_stamp` emit it from an optional fourth argument, so the stamp keeps a single owner. Note there that the format is unchanged on purpose.

#### 3. The no-workflow stamp records the skill hash, an input that arm does not consume

**Severity:** Informational
**Location:** `test/skills/generate-reports.bash:227-228` (stamp built); `test/skills/generate-reports.bash:259-262` (skill file not passed)
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim):
```
  stamp="$(report_stamp "$SCRIPT_DIR" "$SKILL" "$fixture_name")"
  [ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"
```
```
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
```

A stamp ties a report to the inputs that produced it. In the no-workflow arm, `skills/<skill>/` is not an input: `--system-prompt-file` is dropped and so is `fixture_base`. The research doc chose to make the stamp "the skill arm's stamp plus an `arm` line", which is simple, and the bats test pins it (generate-reports-arm.bats:358-360). The consequence comes later: if a freshness check is ever pointed at baseline stamps, a SKILL.md edit will mark every baseline report stale even though none of them read it. No consumer does this today.

**Recommendation:** Leave as is, but say in the Arms comment that the baseline stamp's `skill` line is carried for pairing with the skill arm and is not a real input. Alternatively, write `skill n/a` in that arm. Decide before any checker reads baseline stamps.

#### 4. `skill` / `no-workflow` name different axes, and the prose calls the no-treatment arm "baseline"

**Severity:** Informational
**Location:** `test/skills/generate-reports.bash:93-108, 126-128`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: arms named for the configuration they run (`base`, `small`, `opus-k3`) used in `archive/benchmark/scripts/review-arms.py:35,122` and `runs/review-arms/{e2,e4-opus-k3}/run-live.sh`; "baseline" meaning the full pipeline (the treatment) used in `runs/review-arms/baseline-2026-08-06/results.md`

Evidence (verbatim):
```
  skill) ARM_SUFFIX="" ;;
  no-workflow) ARM_SUFFIX=".no-workflow" ;;
```
```
#   no-workflow     — the baseline: the same fixture prompt, tools, mode and
```

The arm takes away the skill's SKILL.md system prompt plus whatever `fixture_base` copies. For divergent-design that copy is a workflow. For most other skills with runners (fact-check, the critics) there is no workflow, so `no-workflow` names something those skills never had, and the opposite of `skill` reads more naturally as `no-skill`. The fact-check also found (Claim 27, stage2-extra.md) that some runners' `fixture_prompt` carries skill text, so for those skills the arm is not skill-free either. Separately, the comments call this arm "the baseline", but in `runs/review-arms/` "baseline" names the full-pipeline run. Refusing `baseline` as a value (the bats test does) avoids a code collision, but the prose still overloads the word. The value is new and has one user, so the cost to rename is low. It is also not wrong for the only skill measured.

**Recommendation:** Optional. Either rename the value to describe what the arm removes (e.g. `no-skill`) before a second skill uses it, or keep `no-workflow` and add one line to the Arms block: it means "no skill system prompt and no fixture_base", and for skills whose `fixture_prompt` embeds skill text it is not a clean baseline. In prose, prefer "no-workflow arm" over "baseline".

#### 5. The refusal message quotes its value differently from the `FIXTURE_*` errors

**Severity:** Informational
**Location:** `test/skills/generate-reports.bash:130`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim):
```
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
```
```
      echo "Error: $label: FIXTURE_MODE must be inline, repo or tree, got '$FIXTURE_MODE'" >&2
```

The shape matches siblings: `Error:` prefix, "must be A or B, got V", stderr, `exit 1`. With `%q`, a plain word prints bare (`got baseline`) and only an odd value gets quoted (`got 'no-workflow '`). The `FIXTURE_*` messages always wrap the value in `'...'`. Both styles already exist in this file (`CLAUDE_FLAGS` uses `%q` at :173), so this is not a new divergence, and `%q` handles whitespace and control characters better. The fact-check already filed (Claim 24b) that the test called "naming the value" never asserts the value. That is not repeated here.

**Recommendation:** No change needed. If Claim 24b is fixed by asserting the value, assert the `%q` form (`got baseline`, `got 'no-workflow '`) so the quoting style is pinned.

## What Looks Good

- **The skill arm's surface is byte-identical.** File names are unchanged (`ARM_SUFFIX=""`), argv keeps the same flags (`--system-prompt-file` still comes right after `-p`), and the stamp has the same lines. `generate-reports-arm.bats` test 1 asserts that `REPORT_ARM=skill` and unset produce the same call. Existing consumers keyed on `<fixture>.report.md` are unaffected.
- **Env var rather than a runner setting, matching `CLAUDE_MODEL`.** The generator has no flags. Operator knobs are env vars, and runner settings feed the gating `runner` hash. The empty-means-default rule (`${REPORT_ARM:-skill}`) matches `CLAUDE_MODEL` and `CLAUDE_FLAGS`. This settles the fact-check residue: an empty `REPORT_ARM` selecting the skill arm is consistent with its siblings, not a gap in fail-closed.
- **Fail-closed validation before side effects.** An unknown value is refused before the skill and runner are checked and before `mkdir -p "$OUTPUT_DIR"`, as `FIXTURE_*` validation is. The test asserts no call and no output.
- **The suffix sits where sidecar derivation still works.** `<fixture>.no-workflow.failed` is found through `${report%.report.md}.failed`, and all four names pass the existing `.gitignore` admits with no new rule.
- **Console changes are additive and have no parsers.** Searching every `*.sh/*.bash/*.bats/*.py/*.md` outside `test/skills/*/output/`, `docs/reviews/` and `archive/` found no consumer of `Generating:` or `Done. Run eval tests` outside the generator. Appending `(arm: <value>)` to the skill arm's lines breaks nothing. The no-workflow closing line correctly stops pointing at an eval suite.
- **Documentation sits with the code.** The usage line, the Arms block and the Environment entry were all updated in the generator header.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Baseline-only reports make `skill_has_reports` true, so gated suites run and fail | Minor | `test/skills/runner-contract.bash:137-148` | High (latent) |
| 2 | `arm` stamp line added outside `report_stamp`'s documented grammar | Minor | `test/skills/generate-reports.bash:228`; `runner-contract.bash:198-211` | High |
| 3 | No-workflow stamp records a `skill` input that arm does not read | Informational | `test/skills/generate-reports.bash:227-228` | Medium |
| 4 | `skill`/`no-workflow` are on different axes; "baseline" in prose overloads `runs/review-arms/` usage | Informational | `test/skills/generate-reports.bash:93-108, 126-128` | Medium |
| 5 | Refusal quotes with `%q`, unlike the `'...'` in `FIXTURE_*` errors (but like `CLAUDE_FLAGS`) | Informational | `test/skills/generate-reports.bash:130` | High |

## Overall Assessment

The change fits the generator's conventions. `REPORT_ARM` follows the `CLAUDE_*` env var pattern, including empty-means-default. Its values follow the lowercase-hyphenated enum style. Its refusal matches sibling errors. The output infix keeps every exact-name and suffix-derivation consumer working, and the skill arm is unchanged. No finding breaks a consumer today. Both Minor findings are about contracts owned by `runner-contract.bash`, which this branch extends without editing: the one glob consumer (`skill_has_reports`) and the stamp grammar. Both can be fixed in place with a few lines in that file. The Informational items are naming and documentation choices to settle before a second skill uses the arm.

## Goal-Alignment Note

**Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/api-consistency-review-2026-12-15.md, structured per the api-consistency-reviewer skill.

**Answered:** The report is saved at that path. It covers baseline conventions, the name-pattern audit for every new public name (`REPORT_ARM`, both values, the four suffixed file names, the `arm` stamp line, the console messages), five findings with Severity, Location, Evidence, Confidence and Legibility-target, What Looks Good, a summary table and an overall assessment. Consumers checked: `runner-contract.bash` (`skill_has_reports`, `report_stamp`, `check_report_stamp`), `helpers.bash`, `eval-helpers.bash`, `scripts/run-tests.sh` report gating, `scripts/health-check.sh` (it only reports the NOT RUN count), and `.gitignore`.

**Out of scope:** The research doc's measurement claims (fact-check's lane; Claims 18a and 20 are already filed). Stub strictness (Claim 22). Security of `CLAUDE_FLAGS` combined with the new arm (settled Won't-Fix in override-log 2026-09-24, C4). Whether a no-workflow arm is the right experimental design.

**Escalate:** None. No Breaking findings.

**Questions/Decisions:** Finding 1 asks for one choice for the author, not the owner: filter arm-infixed reports in `skill_has_reports`, or refuse the arm for skills with no skill-arm reports. No process was started; the review was read-only greps.
