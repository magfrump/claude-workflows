# Research: clear SC2154 in test/scripts/questions-counts.bats

Brief: docs/working/briefs/2026-12-09-counts-bats-sc2154.md · Branch: fix/counts-bats-sc2154 · Date: 2026-12-09

Reproduction: `shellcheck -x -e SC1091 -s bash -S warning test/scripts/questions-counts.bats` (the command gate 6 of `scripts/health-check.sh` runs per file) printed `SC2154 (warning): stderr is referenced but not assigned` at line 121 and exited 1.

## Findings

- Gate 6 (`check_shellcheck` in `scripts/health-check.sh`) runs shellcheck at `-S warning` on every `.bats` file outside the pruned roots (.git/, .claude/, .worktrees/, external/, archive/), which includes this one; one warning fails the gate.
- The test added by f32e3bff reads `$stderr` after `run --separate-stderr`. Bats assigns it inside `run`, out of shellcheck's sight.
- shellcheck reports SC2154 once per variable, at its first reference (line 121, the `echo "$output$stderr"` fallback), so one directive on that command clears the file.
- Prior art: `test/scripts/dev-cycle.bats` (lines 185, 422, 519, 834, 1252) already suppresses this exact case with a line-scoped `# shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr` on the command before the first `$stderr` read. `test/scripts/build-loop-orchestrator.bats` reads `$stderr` too and passes gate 6 with no SC2154 directive (checked: exit 0; why shellcheck stays quiet there was not investigated), so it offers no directive form to copy.

## Design choices

- Directive placement and form: prior art dominates (Path A): the line-scoped directive with the same comment text as `dev-cycle.bats`, placed on the first `$stderr` reference. A file-wide directive or a `.shellcheckrc` entry would hide real unassigned-variable bugs elsewhere; assigning `stderr=` up front would change the test. No divergent design needed (under 3 viable options once constraint S3 is applied: reuse the existing reviewed mechanism before adding a second, one source of truth per rule).

## Gotchas

Failure-pattern grep: no matches found (keywords: `shellcheck|SC2154|lint warning|separate-stderr` over docs/failure-patterns.md)

Failure-pattern skip: a one-line lint suppression matching an existing in-repo pattern; no reusable cause-and-fix shape beyond what dev-cycle.bats already shows.

## Plan and implementation

One line added at `test/scripts/questions-counts.bats:121`; no assertion changed.

## Verification

- shellcheck as gate 6 runs it: exit 0, no output.
- `bats test/scripts/questions-counts.bats`: 16/16 ok.
- Acceptance 2: with `scripts/questions.sh` temporarily replaced by `f32e3bff^1:scripts/questions.sh`, the test fails (`not ok 1 ... line 122`, stderr `Q-020: answered 2026-11-12, before its Opened 2026-11-13; nothing counted`); restored to main's, it passes.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the run relies on `scripts/run-tests.sh` (inside the health check) plus `scripts/hermeticity-lint --root .` (exit 0).
- Health check (`scripts/health-check.sh` at 0a068d93, under `timeout 2400`; a first run capped at 580 s timed out in the test gate, exit 124): exit 0. Gate 6 printed `✓ test/scripts/questions-counts.bats`, and the last lines were `✓ No semantic divergence detected across MD files`, `── Running questions ──`, `✓ questions: structure valid, indexes current`, `All checks passed.`

## Docs

No doc change beyond the comment in the test. The pattern for other bats files is the one `test/scripts/dev-cycle.bats` already follows: a line-scoped SC2154 directive on the first `$stderr` read after `run --separate-stderr`.
