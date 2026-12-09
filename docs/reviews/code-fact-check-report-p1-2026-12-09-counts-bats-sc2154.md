Commit: 59b67711

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-counts-bats-sc2154 (branch fix/counts-bats-sc2154)
**Scope:** branch diff `git diff main...HEAD`: test/scripts/questions-counts.bats, docs/working/research-2026-12-09-counts-bats-sc2154.md, plus the commit message from `git log main..HEAD`
**Checked:** 2026-12-09
**Commit:** 59b67711
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 12
**Summary:** 10 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Saved by the orchestrator from the fact-check agent's returned report (subagents' report files are refused); the per-claim headline evidence is kept, execution logs lived in the session scratchpad.

## Claim 1: "# shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr"

**Location:** `test/scripts/questions-counts.bats:121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how installed bats-core 1.8.2 `run` assigns `stderr` under `--separate-stderr`; not other bats versions, nor `run` without the flag.
**Legibility-target:** for-orchestrator-synthesis

`/usr/lib/bats-core/test_functions.bash:264-268`: `if [[ "$output_case" == separate ]]; then ... read -d '' -r stderr <"$bats_run_separate_stderr_file" || true`. The test passes the flag on line 120.

**Evidence:** `/usr/lib/bats-core/test_functions.bash:182-268`, `test/scripts/questions-counts.bats:120-127`

## Claim 2: "The test added by f32e3bff reads $stderr after run --separate-stderr. Bats assigns it inside run, out of shellcheck's sight."

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:16`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Which commit added the test and that shellcheck flags the read on main.
**Legibility-target:** for-orchestrator-synthesis

`git diff f32e3bff^1 f32e3bff` adds the test; shellcheck at gate 6's flags on main's file exits 1 with SC2154 at line 121.

**Evidence:** `test/scripts/questions-counts.bats:114-127` (main)

## Claim 3: "gate 6 of scripts/health-check.sh went red" (commit message)

**Location:** commit 59b67711 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Gate 6's verdict on main's file with gate 6's exact command; not a full health-check run on main.
**Legibility-target:** for-orchestrator-synthesis

`scripts/health-check.sh:528` runs `shellcheck -x -e SC1091 -s bash -S warning "$f"`; non-zero calls `fail` (`:86`, sets FAIL=1).

**Evidence:** `scripts/health-check.sh:86`, `:472-535`

## Claim 4: dev-cycle.bats lines 185, 422, 519, 834, 1252 carry the same line-scoped directive

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The five line numbers, the text, and that each precedes a `$stderr` read; not that each is on the first read in its test.
**Legibility-target:** for-orchestrator-synthesis

`rg -n SC2154 test/scripts/dev-cycle.bats` returns exactly those lines; text matches the new line byte for byte.

**Evidence:** `test/scripts/dev-cycle.bats:185-186`, `:422-423`, `:519-520`, `:834-835`, `:1252-1253`

## Claim 5: "Gate 6 ... runs shellcheck at -S warning on every .bats file; one warning fails the gate."

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:15`
**Type:** Configuration / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Flags, discovery, failure handling; not the shellcheck-missing skip path (`:477-480`).
**Legibility-target:** for-author

Discovery prunes .git/, .claude/, .worktrees/, external/ and archive/ (`scripts/health-check.sh:511-513`); "every .bats file" needs that qualifier. The file in question is scanned, so the conclusion holds.

**Evidence:** `scripts/health-check.sh:474-535`

## Claim 6: "shellcheck reports SC2154 once per variable, at its first reference ..., so one directive on that command clears the file."

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This file with shellcheck 0.9.0.
**Legibility-target:** for-orchestrator-synthesis

Main's file reads `$stderr` on lines 121, 124, 125, 126; shellcheck reports only 121. HEAD exits 0, empty output.

**Evidence:** `test/scripts/questions-counts.bats:121-126`

## Claim 7: build-loop-orchestrator.bats reads $stderr and passes gate 6 with no SC2154 directive

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Exit status and absence of a directive; not why shellcheck stays quiet there.
**Legibility-target:** for-orchestrator-synthesis

`show()` at `:13` echoes `$stderr`; no directive; shellcheck exit 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:12-15`

## Claim 8: "... under 3 viable options once constraint S3, one source of truth per pattern, is applied"

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:22`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The doc's paraphrase against S3's text; not the design choice.
**Legibility-target:** for-author

S3 (`docs/constraints.md:17`) says "Reuse the existing reviewed mechanism ... one source of truth per rule or grammar"; "per pattern" is not its wording, and the reuse clause fits better.

**Evidence:** `docs/constraints.md:17`

## Claim 9: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This regex over that one file.
**Legibility-target:** for-orchestrator-synthesis

`rg -c 'shellcheck|SC2154|lint warning|separate-stderr' docs/failure-patterns.md` printed nothing.

**Evidence:** docs/failure-patterns.md

## Claim 10: "No assertion changes; the test still fails on pre-f32e3bff questions.sh."

**Location:** commit 59b67711 message; `docs/working/research-2026-12-09-counts-bats-sc2154.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The one changed test against pre-fix and current questions.sh.
**Legibility-target:** for-orchestrator-synthesis

The diff adds one comment line only. In a scratch clone with `f32e3bff^1:scripts/questions.sh`, `bats -f 'answered before its Opened'` exits 1 (`not ok 1 ... line 122`, `Q-020: answered 2026-11-12, before its Opened 2026-11-13; nothing counted`).

**Evidence:** `test/scripts/questions-counts.bats:114-131`

## Claim 11: "shellcheck ... exit 0, no output." / "bats ...: 16/16 ok."

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:36-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This file at HEAD; not the full health check.
**Legibility-target:** for-orchestrator-synthesis

Plan line `1..16`, 16 ok, 0 not ok.

**Evidence:** `test/scripts/questions-counts.bats`

## Claim 12: confine-tests probe exit 3 with its first line; hermeticity lint exit 0

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This sandbox at the time of the check.
**Legibility-target:** for-orchestrator-synthesis

Probe exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; lint exit 0.

**Evidence:** `scripts/confine-tests.sh`, `scripts/hermeticity-lint`

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- Claim 5: "every .bats file" omits gate 6's pruned roots.
- Claim 8: S3 paraphrase ("per pattern") is not S3's wording.

### Unverifiable
(none)

Non-claim observation: research doc line 40 read `Health check: HEALTH_PLACEHOLDER`.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, in the skill's format, returned in your final message.
- Answered: yes — all six flagged claims checked, most by execution.
- Out of scope: why shellcheck stays quiet on build-loop-orchestrator.bats; a full health-check run.
- Escalate: fill `HEALTH_PLACEHOLDER` with the real health-check result before landing.
