# Security Review — feat/no-workflow-baseline-arm, pass 2 (f9aeebed..f732ad6c)

**Scope:** commit range f9aeebed..f732ad6c (fixes for review pass 1): `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, `test/generate-reports-arm.bats`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`. Partial scope: 9c29f339..f9aeebed (the arm itself, its first tests, run outputs) is context only.
**Date:** 2026-12-15
**Based on:** pass-2 code-fact-check summary (k=1, no Incorrect/Stale claims) and the settled override rows in the review brief; threat-model lines H1 and S1 from `main:docs/constraints.md`.

Commit: f732ad6c

## Trust Boundary Map

```
B1: [fixture entries under test/skills/<skill>/fixtures/ (S1)] → [fixture loop: type filter, prefix filter, reserved-infix refusal (new)] → [out_stem path construction + rm -f / writes in output/]
B2: [operator env REPORT_ARM (S2)]                                → [case allowlist skill|no-workflow, printf %q on refusal]              → [ARM_SUFFIX (S3), stamp "arm" line]
B3: [files present in test/skills/<skill>/output/ (S4)]           → [skill_has_reports glob, .no-workflow.report.md skip (moved)]        → [run-tests.sh @needs-reports gate, load_eval_report / resolve_skill_report skip-vs-fail]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | fixture file/directory names | repo content, agent-writable (honest-slip reachable) | untrusted toward path construction and file-collision (a wrong name is an honest slip S1 covers); trusted for content only as model input, which is the point of the harness |
| S2 | `REPORT_ARM` env | operator-set per invocation | untrusted toward argv/paths (allowlisted before use); same operator-controlled class as the settled CLAUDE_FLAGS row |
| S3 | `ARM_SUFFIX` | code constant (`""` or `.no-workflow`) | trusted (all sinks) |
| S4 | names of files in `output/` | written by generator runs and by hand/git (stale files, deletions) | untrusted toward the gate decision (honest slips: deleted or failed reports, leftover files) |

The range adds one guard on B1 (a fixture whose name ends `.no-workflow` is refused before any run, closing pass 1's Informational suffix-collision finding), narrows the B3 predicate so no-workflow reports never switch on a skill's graded suites, and changes only comments and test assertions otherwise. No network, credential, or argv-shape change is in range; the `claude` argv is untouched.

## Findings

#### skill_has_reports still ignores `.failed` markers, so an all-failed skill-arm regeneration becomes NOT RUN rather than a failure

**Severity:** Informational
**Location:** `test/skills/runner-contract.bash:144-151` (enclosing unit read whole); callers `scripts/run-tests.sh:429`, `test/skills/eval-helpers.bash:58`, `test/skills/helpers.bash:39`
**Boundary:** B3
**Move:** 3 (error path), 5 (invert the gate)
**Confidence:** High (mechanism); this is pre-existing, not introduced
**Legibility-target:** the comment above `skill_has_reports`

**Evidence (verbatim):**
```
  for f in "$1/$2/output/"*.report.md; do
    [[ "$f" == *.no-workflow.report.md ]] && continue
    [ -f "$f" ] && return 0
  done
  return 1
```
and in `generate_one`: `rm -f "$report_path" "$transcript_path" "$failed_path" "$stamp_path"`, then a failed run writes `$failed_path` and `return 0`, so the loop goes on to the next fixture.

If a skill-arm regeneration of divergent-design fails on every fixture (an auth outage, for example), each skill-arm report is deleted and only `.failed` markers remain. Before this range, on the branch, the five `*.no-workflow.report.md` files kept `skill_has_reports` true, so `divergent-design-eval.bats` (tagged `@needs-reports divergent-design`) ran and failed loudly on the markers. After this range it returns false and run-tests.sh lists the suite as NOT RUN, which the health check only warns about. This is not a regression against main: main has no no-workflow files, and any skill without them already behaves this way. The range removes an accidental masking; it does not create the gap. Recorded so the gap is visible: the gate treats "every run failed" the same as "never generated".

**Recommendation:** None required for this merge. If H2's fail-loud intent should also cover the all-failed state, count a `<fixture>.failed` (not `.no-workflow.failed`) as "has reports" in a separate unit, so the suites run and fail on the markers.

No other findings at any severity in the code paths read.

## Untested bypass candidates

For the reserved-infix guard (move #11). Each candidate is either traced (below the list) or listed here as untested.

- **Case variant `X.No-Workflow` on a case-insensitive filesystem:** the skill arm would write `X.No-Workflow.report.md`, which on such a filesystem is the same file as fixture `X`'s `X.no-workflow.report.md`. Not tested: the checkout is on a case-sensitive Linux filesystem, where the names do not collide. It matters only if the generator ever runs on a case-insensitive host checkout (default macOS APFS).
- **Subagent-reached skill text in the no-workflow arm (the property the new header comment states, not the guard itself):** the comment says bundled skills are listed but "none invocable because no runner may offer the Skill tool". `RUNNER_ALLOWED_TOOLS` (`runner-contract.bash:16`) does not hold `Skill`, but it does hold `Agent`, and `matrix-analysis/runner.bash` offers it. Whether a subagent spawned under `--tools ...,Agent --safe-mode` can call Skill was not tested. This affects whether the measurement is clean, not security, and divergent-design (`FIXTURE_TOOLS="Read,Grep,Glob"`) is unaffected.

Traced and cleared:
- **A `.no-workflow` fixture excluded by `FIXTURE_PREFIX`:** the guard runs after the prefix filter, so it does not fire. That fixture also never reaches `generate_one`, so nothing is written under its name. Cleared.
- **A `.no-workflow` entry of the wrong type for the mode (a file in tree mode, a directory in file mode):** it is skipped by the type filter before the guard and never written (fact-check note, claim 20). Cleared.
- **A `.no-workflow` fixture run under either arm:** refused with exit 1 before any `claude` call. Executed in bats test 7, which loops over both arms and asserts an empty calls dir.
- **Infix not at the end (`X.no-workflow.md`):** its reports are `X.no-workflow.md.report.md` and `X.no-workflow.md.no-workflow.report.md`. Neither equals another fixture's name, and neither matches the `*.no-workflow.report.md` skip in `skill_has_reports`. Cleared by reading the code.

Because of the two untested candidates, the guard does not appear in Endorsement Claims as a categorical property. The claims below are scoped to Linux, case-sensitive execution.

## Endorsement Claims

- **Claim:** On a case-sensitive filesystem, a fixture whose basename ends in `.no-workflow` is refused under both arms before any `claude` invocation, and its name appears in the error.
  **Location:** `test/skills/generate-reports.bash:421-426`
  **Evidence:** executed
  **Verified:** `timeout 300 bats test/generate-reports-arm.bats` at f732ad6c: 8/8 ok, including test 7, which asserts exit 1, the message `reserved arm infix .no-workflow: tc-1-thing.no-workflow`, and an empty stub-calls dir for `skill` and `no-workflow`.
  **Not verified:** behaviour on a case-insensitive filesystem (listed above).
  **route: code-fact-check**

- **Claim:** `skill_has_reports` returns false when the output dir holds only a no-workflow report, and true once a skill-arm report exists.
  **Location:** `test/skills/runner-contract.bash:144-151`
  **Evidence:** executed
  **Verified:** bats test 8 in the same run (sources the copied `runner-contract.bash`, generates no-workflow, asserts false, generates skill, asserts true).
  **Not verified:** run-tests.sh's NOT RUN listing for `divergent-design-eval.bats` against the real `output/` dir was not run.
  **route: code-fact-check**

- **Claim:** An unknown `REPORT_ARM` is refused before any run, and the value is echoed through `printf '%q'`, so a value with control characters or spaces reaches stderr quoted, never through a shell re-parse.
  **Location:** `test/skills/generate-reports.bash:136-144`
  **Evidence:** executed
  **Verified:** bats test 6 now asserts the `%q`-quoted value in the message for each tested arm value; read: the value reaches no argv or path.
  **Not verified:** the exact list of hostile values the test loops over was not re-derived.

- **Claim:** The range does not change the `claude` argv or the flags the generator passes. The only generator code change is the fixture-loop refusal.
  **Location:** `test/skills/generate-reports.bash` (diff f9aeebed..f732ad6c)
  **Evidence:** read-static
  **Verified:** the range's generator diff has two hunks: the "Arms" comment block and the refusal at lines 421-426.
  **Not verified:** argv equality between the arms (covered by bats test 3, which was outside this range's changes but passed in the run above).

## Primitive sweep

Primitive: path construction plus delete/write in `output/` (B1)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/generate-reports.bash:219` `out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` | S1 basename, S3 | basename (no `/`), type filter, reserved-infix refusal (new) | cleared: basename cannot traverse; cross-arm collision closed on case-sensitive filesystems (see untested candidate) |
| `test/skills/generate-reports.bash:236` `rm -f "$report_path" ... "$stamp_path"` | S1, S3 | same as above | cleared: it can delete only its own arm's four files; pass 1's cross-arm delete path is closed by the refusal |
| `test/skills/runner-contract.bash:146` glob `"$1/$2/output/"*.report.md` | S4 | the `.no-workflow.report.md` skip (new) | Finding 1 (Informational, pre-existing) |

Primitive: process exec / source
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/generate-reports-arm.bats:208-217` `source "$TEST_TMPDIR/test/skills/runner-contract.bash"`, `bash "$GEN"` | S3 (copied repo file in a mktemp dir) | `claude` PATH stub that rejects unknown flags, `--bare` and stray arguments | cleared: hermetic. The stub is at least as strict as the CLI for this runner's argv. No network binary is reached. |
| `test/skills/generate-reports.bash:141` `printf '%q' "$REPORT_ARM"` | S2 | case allowlist | cleared: stderr only, quoted |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | skill_has_reports ignores `.failed` markers; an all-failed skill-arm run becomes NOT RUN (pre-existing, not a regression vs main) | Informational | B3 | `test/skills/runner-contract.bash:144-151` | High |

## Overall Assessment

This range is a narrow, test-harness-only fix pass. It closes pass 1's suffix-collision finding with a fail-closed refusal placed before any run, and both arms are exercised in an executed test. It also stops no-workflow outputs from switching on graded suites. No change to argv, credentials, network or trust posture is in range, and nothing meets the HALT bar. The one Informational item describes a gap that already exists on main: the report gate does not count failed-run markers. The range unmasks it and does not create it. A separate unit can address it if fail-loud should cover the all-failed state. No findings within the code paths read. Two endorsement claims (the infix refusal and the report-gate narrowing) are `Evidence: executed`. The remaining claims are scoped, with their `Not verified` hops named. The two untested bypass candidates (a case-insensitive host filesystem, and Skill reached through an Agent subagent) need follow-up only if the generator runs on such a host or a no-workflow run targets an Agent-offering runner.

## Goal-Alignment Note

**Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/security-review-2026-12-15.md, structured per the security-reviewer skill.

- **Answered:** a security design review of f9aeebed..f732ad6c is saved at the path above, overwriting pass 1's report. Pass 1's Informational suffix-collision finding is confirmed closed on case-sensitive filesystems (executed). No new finding at Low or above.
- **Out of scope:** 9c29f339..f9aeebed (context only); hostile-author or hostile-loop scenarios (S1), such as deliberately planting a `.No-Workflow` fixture; the settled override rows (CLAUDE_FLAGS word-splitting, runner scope, RETURN trap, variadic `--tools`, naming), which were not re-raised. The fact-check's "as for any generator edit" wording note is a doc-accuracy item, not a security one.
- **Escalate:** none.
- **Questions/Decisions:** whether `skill_has_reports` should count skill-arm `.failed` markers (Finding 1) is a possible roadmap item, not a merge blocker.
