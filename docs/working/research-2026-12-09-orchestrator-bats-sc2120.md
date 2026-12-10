# Research: clear SC2120 in test/scripts/build-loop-orchestrator.bats

Brief: docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md · Branch: fix/orchestrator-bats-sc2120 · Date: 2026-12-09

Reproduction: `shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` (the command gate 6 of `scripts/health-check.sh` runs per file) printed `SC2120 (warning): fa references arguments, but none are ever passed.` at line 1210 and exited 1.

## Findings

- The fixture helper `fa`, added by the Q-450 merge 6dbe468b, set `A="docs/human-author/answers-${1:-12-09-26.txt}"`. Its three callers (lines 1223, 1240, 1273) all call bare `fa`.
- The one test that needs another answers-file name (the `a) from b.txt` case at line 1273) calls `fa`, then on main writes a new one-line file `answers-a) from b.txt` and `git rm`s `fa`'s file, then assigns `A` itself, so it does not need the argument either.
- No test needs the argument, so the brief's first-preference fix applies: drop it.

## Design choices

- Fix form: the brief orders three options (drop the argument, pass it where a test needs it, a disable directive). The first fits, since no caller passes or needs a name, so it dominates (Path A). No divergent design needed.

## Gotchas

Failure-pattern grep: two matches, neither relevant (keywords: `shellcheck|SC2[0-9]{3}|lint|unused arg` over docs/failure-patterns.md; FP-024 and FP-127 match "lint" but are about vacuous and overbroad lint gates, not an unused helper argument)

Failure-pattern skip: an optional argument on a test fixture that no caller used; a one-line lint cleanup with no reusable cause-and-fix shape (the same call as the SC2154 sibling, research-2026-12-09-counts-bats-sc2154.md).

## Plan and implementation

`fa` now sets `A=docs/human-author/answers-12-09-26.txt`, the same value the default gave, and the comment above it drops `[NAME]` and names the file. Three lines changed; no assertion changed.

## Verification

- shellcheck as gate 6 runs it: exit 0, no output (before the change: exit 1 with the SC2120 warning).
- `bats test/scripts/build-loop-orchestrator.bats`: 68/68 ok, including the five cases the Q-450 merge added to this file (tests 51 to 55, named "brief 2026-12-09-answers-file-close-line"). The merge's sixth case is in `test/scripts/dev-cycle.bats` ("--check-answer holds a closing line from an answers file ..."): `bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` gave ok 1, exit 0 (run by the pass-1 fact-check). All six ran against main's `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` (this branch changes neither).
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the run relies on `scripts/run-tests.sh` (inside the health check) plus the hermeticity lint.
- `scripts/hermeticity-lint --root .`: exit 0.
- Health check (`scripts/health-check.sh` on the working tree later committed unchanged as 849705e3, under `timeout 580`): exit 0. Gate 6 printed `✓ test/scripts/build-loop-orchestrator.bats`; no `not ok` line in the test gate; the last lines were `── Running questions ──`, `✓ questions: structure valid, indexes current`, `All checks passed.`

## Docs

No doc change beyond the comment above `fa`.
