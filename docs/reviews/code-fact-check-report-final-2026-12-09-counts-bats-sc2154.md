Commit: bfc4deeb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-counts-bats-sc2154 (branch fix/counts-bats-sc2154)
**Scope:** full branch `git diff main...HEAD` (test/scripts/questions-counts.bats, the research doc, the brief's Status line) plus the messages of 59b67711, 9e99c6db, 0a068d93, bfc4deeb; docs/reviews/ as context only
**Checked:** 2026-12-09
**Commit:** bfc4deeb
**Replication:** k=3
**Total claims checked:** 17
**Summary:** 12 verified, 2 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Merged by the orchestrator, most-severe-wins, from three replicates that returned their reports in-message (Claude Code refuses subagents' report files). The per-replicate reports were not persisted; each claim's per-replicate verdicts and the union of their annotations are below. Replicate outputs were captured in the session scratchpad (fc-final-r1..r3).

## Claim 1: "# shellcheck disable=SC2154  # bats sets $stderr under --separate-stderr"

**Location:** `test/scripts/questions-counts.bats:121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Installed bats 1.8.2 `run` assigns `stderr` under `--separate-stderr` (`/usr/lib/bats-core/test_functions.bash:211-212`, `:264-267`); the directive is load-bearing (main exits 1, HEAD exits 0). Not other bats versions.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "without the flag, the merged case fills only $output (`test_functions.bash:233`)"

**Evidence:** `/usr/lib/bats-core/test_functions.bash:182-268`, `test/scripts/questions-counts.bats:120-127`

## Claim 2: Reproduction line (gate 6's command on main's file printed SC2154 at line 121, exit 1)

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Main's file under gate 6's flags, ShellCheck 0.9.0.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/health-check.sh:529`

## Claim 3: Gate 6 lints every .bats file outside the pruned roots; one warning fails the gate

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:9`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Discovery prunes (`scripts/health-check.sh:511-513`), per-file fail (`:532`, `:86`), `exit "$FAIL"`; not the shellcheck-missing skip path (`:477-480`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "the shellcheck-missing path warns and returns without failing"

**Evidence:** `scripts/health-check.sh:474-536`, `:1099-1122`

## Claim 4: "The test added by f32e3bff reads $stderr after run --separate-stderr. Bats assigns it inside run, out of shellcheck's sight."

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:10`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Which commit added the test (merge vs first parent) and where bats assigns `stderr`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `git show --stat f32e3bff`, `/usr/lib/bats-core/test_functions.bash:264-267`

## Claim 5: SC2154 reported once per variable at first reference; one directive clears the file

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This file and synthetic probes under ShellCheck 0.9.0; not every version or control-flow shape.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "synthetic files: directive on the second read only still flags the first read (exit 1)" · r1: "line 121 is main's numbering; HEAD's read is 122"

**Evidence:** `test/scripts/questions-counts.bats:121-127`

## Claim 6: dev-cycle.bats prior art — line numbers and directive text (lines 185, 422, 519, 834, 1252)

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The five line numbers and exact text; placement and effect are Claim 7.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/scripts/dev-cycle.bats:185,422,519,834,1252`

## Claim 7: dev-cycle.bats "already suppresses this exact case ... on the command before the first $stderr read"; ":38" the pattern dev-cycle.bats "already follows: a line-scoped SC2154 directive on the first $stderr read"

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:12`, `:38`
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Where dev-cycle.bats places its directives and whether they suppress anything under ShellCheck 0.9.0; not why that file draws no SC2154; does not affect questions-counts.bats, where the directive is needed.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate (r3 also split out the :38 sentence as Mostly accurate)
**Replicate annotations:** r1+r2+r3: "with all five directives stripped, dev-cycle.bats still passes gate 6's command (exit 0)" · r2+r3: "first $stderr read in the file is :152, with no directive; at :519 the test already read $stderr at :513" · r3: "30 tests read $stderr, 5 carry the directive; a control unset variable is still flagged, so SC2154 is live there" · r1: "bisect: deleting lines 157-170 (`run --separate-stderr env $env bash \"$DC\"`) brings SC2154 back"

The directives are present but redundant in that file and not on first reads; the doc presents dev-cycle.bats as a placement pattern it does not follow. Precise wording: "dev-cycle.bats carries the same directive text (redundant there); in this file it must sit on the first reference".

**Evidence:** `test/scripts/dev-cycle.bats:152`, `:157-170`, `:505-520`

## Claim 8: build-loop-orchestrator.bats reads $stderr and passes gate 6 with no directive

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Exit status and absence of a directive; not the cause.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "the file has `load ../lib/build-loop-fixtures` at :8, which may matter"

**Evidence:** `test/scripts/build-loop-orchestrator.bats:8-15`

## Claim 9: S3 gloss

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** An accurate unquoted abridgement of `docs/constraints.md:17`; not the design call.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/constraints.md:17`

## Claim 10: Failure-pattern grep: no matches found

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This regex over that file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** docs/failure-patterns.md

## Claim 11: One line added; no assertion changed; shellcheck exit 0; bats 16/16

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:26`, `:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The test file's branch diff and this file at HEAD.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/scripts/questions-counts.bats:121`

## Claim 12: Acceptance 2 (`not ok 1 ... line 122` on pre-f32e3bff questions.sh; passes on main's)

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The fail and pass results and the quoted message; `not ok 1` is a filtered-run number.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "in a full run this test is not ok 6, and not ok 1 is another test (line 72) that also fails on the old script" · r1+r2+r3: "the quoted message omits the `✗ questions.sh: ` prefix"

**Evidence:** `test/scripts/questions-counts.bats:72,122`

## Claim 13: confine-tests probe exit 3 and first line; hermeticity lint exit 0; tests run via run-tests.sh in the health check

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This sandbox at the time of the check.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/health-check.sh:416`

## Claim 14: quoted health-check success lines are what a passing run prints, in order

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The strings and their order; not that the run happened.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/health-check.sh:85-88`, `:1034`, `:1049`, `:1117-1118`, `scripts/questions.sh:520`

## Claim 15: Health check at 0a068d93 exit 0 (first run timed out at 580 s, exit 124) — research doc and commit bfc4deeb

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:34`; commit bfc4deeb
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Consistent with the code; 0a068d93..bfc4deeb changes docs only. Replicates were told not to start a run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: "verify by running scripts/health-check.sh at 0a068d93 or bfc4deeb"

**Evidence:** `scripts/health-check.sh:1099-1122`

## Claim 16: Brief diff changes only Status open → done (and commit bfc4deeb says so)

**Location:** `docs/working/briefs/2026-12-09-counts-bats-sc2154.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The three-dot branch diff.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "main has its own later edit to the brief (a Dispatched line); a two-dot diff shows it"

**Evidence:** `docs/working/briefs/2026-12-09-counts-bats-sc2154.md:1`

## Claim 17: Commit messages 59b67711, 9e99c6db (A1, added files, own-file note), 0a068d93

**Location:** commits 59b67711, 9e99c6db, 0a068d93
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Each atom against the claims above; 9e99c6db's "quote S3" wording is the already-accepted A3 (all three replicates: Mostly accurate) and not re-tiered.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (9e99c6db "quote S3": r1=r2=r3=Mostly accurate, accepted-immutable A3)
**Replicate annotations:** r1: "59b67711's 'the directive dev-cycle.bats already uses' is true of the text; it does not cover Claim 7's redundancy"

**Evidence:** `git log main..HEAD`

## Escalations

- `docs/working/research-2026-12-09-counts-bats-sc2154.md:12`, `:38` — r2 (addressee: orchestrator): the prior-art description is wrong on placement and effect; wording fix to the research doc.
- `docs/working/research-2026-12-09-counts-bats-sc2154.md:34` — r1+r2+r3 (addressee: orchestrator): the health-check exit needs a run to verify.

## Verdict stability

17 clusters; 15 with all replicates agreeing; 2 disagreeing: Claim 7 (r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate) and Claim 12 (r1=Verified · r2=Mostly accurate · r3=Verified). Agreement rate 15/17 (88%).
