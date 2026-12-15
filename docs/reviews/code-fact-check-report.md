# Code Fact-Check Report

**Commit:** f9aeebed
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm`, branch `feat/no-workflow-baseline-arm`)
**Scope:** branch diff `9c29f339...HEAD` (f9aeebed): `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, `test/generate-reports-arm.bats`, `test/skills/generate-reports.bash`, commit messages 0f0912f1 and f9aeebed; run data under `test/skills/divergent-design/output/` used as evidence, not as claim sources.
**Checked:** 2026-12-15
**Total claims checked:** 35
**Summary:** 25 verified, 7 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read before checking. No claim matches a logged pattern; none of the three Incorrect verdicts is a fabricated symbol, API or option, so the log is not updated.

Execution provenance. All captured outputs are under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-1/fc/` (abbreviated `FC/` below):

| ID | Command | cwd | Exit | Timestamp (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/generate-reports-arm.bats` | worktree root | 0 (6/6 ok) | 2026-12-15T00:42:19Z | `FC/arm-bats.txt` |
| E2 | `timeout 300 bats test/skills/divergent-design-eval.bats` | worktree root | 0 (5/5 ok) | 2026-12-15T00:42:21Z | `FC/dd-eval.txt` |
| E3 | `python3 -I FC/tally.py` (sums every result event's `usage`, `num_turns`, `total_cost_usd`, counts assistant `tool_use` blocks, reads init events and line counts) | `test/skills/divergent-design/output` | 0 | 2026-12-15T00:43Z | `FC/tally.txt` |
| E4 | Mutation: copy of the bats file + generator into `FC/mut/`, refusal message changed to `got something` (value dropped), then `timeout 300 bats test/generate-reports-arm.bats -f 'unknown REPORT_ARM'` | `FC/mut` (deleted after) | 0 (1/1 ok) | 2026-12-15T00:44:01Z | `FC/mutation-name-value.txt` |
| E5 | `timeout 60 scripts/confine-tests.sh --probe` | worktree root | 3 | 2026-12-15T00:44:06Z | `FC/confine-probe.txt` |

No process started by this pass is still running (checked with `ps` after E5).

---

## Claim 1: "Transcript runs are judged by the stream's result event (`is_error`), not by exit code."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:10`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how `generate_one` decides a transcript run failed; does not establish anything about non-transcript runs beyond the exit-code check.

The result event is checked, but the exit code is checked too, first:

```bash
# test/skills/generate-reports.bash:327
  [ "$rc" -eq 0 ] || failure="claude exited $rc"
```
```bash
# test/skills/generate-reports.bash:338-348
    if [ -z "$failure" ]; then
      ...
        | if . == null then "none" elif .is_error == true then "error" else "ok" end' \
      ...
        error) failure="the result event is an error" ;;
        *) failure="no result event in the stream" ;;
```

Precise version: "judged by the exit code and the result event (`is_error`), never by the exit code alone" (the repo CLAUDE.md wording).

**Evidence:** `test/skills/generate-reports.bash:319-349`

---

## Claim 2: "There was no notion of an 'arm' in the runner ... ('Arm' exists only in `runs/review-arms/` ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:11`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pre-branch generator (9c29f339) and the existence of `runs/review-arms/`; does not establish that no other repo file used the word.

`git show 9c29f339:test/skills/generate-reports.bash | grep -niw arm` printed nothing (exit 1), and `ls -d runs/review-arms` lists the directory (paraphrased — no quote available because the claim covers absence of code, no matching grep results).

**Evidence:** `test/skills/generate-reports.bash:1` (at 9c29f339), `runs/review-arms`

---

## Claim 3: "There are no RPI fixtures. No `test/skills/research-plan-implement/` directory ... (`rg --files test/skills | rg -i 'rpi|research-plan'` is empty)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `test/skills/` at f9aeebed; does not establish whether RPI fixtures exist on other branches. Also covers the same claim in commit f9aeebed's Notes.

The quoted pipeline returned nothing (exit 1) in the worktree (paraphrased — no quote available because the claim covers absence of files).

**Evidence:** `test/skills/` listing

---

## Claim 4: "The skill arm's argv, files and stamps are unchanged (a stamp's `runner` line gates freshness, so `test/skills/divergent-design/runner.bash` is not edited)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:17`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the skill arm's argv order, file names and stamp format, and that runner.bash is untouched; does not establish byte-identical committed stamps, which did change.

The argv is unchanged in content and order (`-p --system-prompt-file F --strict-mcp-config --restricted --safe-mode`, `test/skills/generate-reports.bash:259-263`), the names are unchanged (`ARM_SUFFIX` is `""` for skill, `:127`, `:208`), and the runner is not in the diff. But every committed skill-arm stamp changed its `harness` line, because the generator is part of the harness hash:

```
# git diff 9c29f339 HEAD -- .../tc-dd1-job-queue-no-new-infra.stamp
-harness 2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
+harness 03fe0500a2b6381469c722af0735b4f878141dceeb98d582e6b89f2585f29086
```

Precise version: "the skill arm's argv, file names and stamp format are unchanged; its stamps' harness line moves, which only warns."

**Evidence:** `test/skills/generate-reports.bash:125-133`, `:207-228`, `:259-263`; `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp:5`; `test/skills/runner-contract.bash:270-272`

---

## Claim 5: "an unknown `REPORT_ARM` refuses before any run and names the value."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers non-empty unknown values; does not establish refusal of an empty value, which `${REPORT_ARM:-skill}` turns into the default skill arm.

```bash
# test/skills/generate-reports.bash:125-133
REPORT_ARM="${REPORT_ARM:-skill}"
case "$REPORT_ARM" in
  skill) ARM_SUFFIX="" ;;
  no-workflow) ARM_SUFFIX=".no-workflow" ;;
  *)
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
    exit 1
```

This runs before the skill-file check (`:140`), `mkdir -p "$OUTPUT_DIR"` (`:201`) and any `generate_one` call (`:422-424`).

**Evidence:** `test/skills/generate-reports.bash:125-133`, `:201`, `:422-424`

---

## Claim 6: "The skill tool is not in `--tools` in either arm, so no skill can load in the baseline."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which tools were offered in all ten runs; does not establish what the default system prompt says about the 21 bundled skills each init event lists (see Claim 26).

E3: every init event in all ten transcripts has `"tools": ["Glob", "Grep", "Read"]`. The runner sets `FIXTURE_TOOLS="Read,Grep,Glob"` (`test/skills/divergent-design/runner.bash:12`).

**Evidence:** `test/skills/divergent-design/runner.bash:12`; `test/skills/generate-reports.bash:271`; `FC/tally.txt`

---

## Claim 7: "`.gitignore` already admits `*.report.md`, `*.stamp`, `*.failed`, `*.transcript.jsonl`" / "(b) ... excludes `output/*` and only re-admits top-level files, so it needs a new ignore rule" / "(c) ... Outside `test/skills/*/output/`, so it counts toward the size cap"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:39-41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ignore rules and the pr-prep size-gate pathspec; does not establish other size checks.

```
# .gitignore:9-13
test/skills/*/output/*
!test/skills/*/output/*.report.md
!test/skills/*/output/*.stamp
!test/skills/*/output/*.failed
!test/skills/*/output/*.transcript.jsonl
```

`git check-ignore -v` reports `output/tc-x.no-workflow.report.md` matched by the `!` rule (`.gitignore:10`) and `output/no-workflow/tc-x.report.md` ignored by `.gitignore:9` (git does not descend into an excluded directory). The size gate excludes `':(top,exclude,glob)test/skills/*/output/**'` (`workflows/pr-prep.md:91`), which a sibling `output-no-workflow/` would not match. All 15 new files are tracked (`git ls-files` count).

**Evidence:** `.gitignore:9-13`, `workflows/pr-prep.md:91`

---

## Claim 8: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`); only `skill_has_reports` globs `output/*.report.md`, and it can only be made true by a baseline-only skill, which does not exist"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every reader of `test/skills/*/output/` in `test/`, `scripts/` and `hooks/` found by grep; does not establish readers outside the repo.

```bash
# test/skills/eval-helpers.bash:55
  REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"
# test/skills/helpers.bash:42
  local report="$sk/$skill/output/$fixture.report.md"
# test/skills/runner-contract.bash:252
  local stamp="$sk/$skill/output/$fixture.stamp" now old changed=""
# test/skills/runner-contract.bash:144
  for f in "$1/$2/output/"*.report.md; do
```

`scripts/run-tests.sh` and `scripts/health-check.sh` reach output/ only through `skill_has_reports` (paraphrased — no quote available because the claim covers absence of other globbing readers; `rg` over `test scripts hooks` for `output/\*`, `*.report`, `*.stamp`, `*.transcript` found only `runner-contract.bash:144`). The "baseline-only skill" reading is correct: `skill_has_reports` would turn true for a skill with only `.no-workflow` reports, switching on its suites, which would then fail on the missing skill-arm reports rather than grade the baseline.

**Evidence:** `test/skills/eval-helpers.bash:52-68`, `test/skills/helpers.bash:30-56`, `test/skills/runner-contract.bash:139-148`, `:250-276`, `scripts/run-tests.sh:393-430`

---

## Claim 9: "the baseline stamp is the skill arm's stamp plus an `arm no-workflow` line, so nothing grades it as a skill-arm report"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code and the five committed stamp pairs; does not establish that the arm line is what stops grading (no consumer reads `.no-workflow` stamps at all, Claim 8).

```bash
# test/skills/generate-reports.bash:227-228
  stamp="$(report_stamp "$SCRIPT_DIR" "$SKILL" "$fixture_name")"
  [ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"
```

For all five fixtures, `diff <skill>.stamp <(sed '$d' <skill>.no-workflow.stamp)` printed nothing.

**Evidence:** `test/skills/generate-reports.bash:227-228`, `:389`; `test/skills/divergent-design/output/*.stamp`

---

## Claim 10: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this sandbox at the E5 timestamp; does not establish the host's result.

E5 exited 3; first output line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `scripts/confine-tests.sh`; `FC/confine-probe.txt`

---

## Claim 11: "10 `claude -p` calls on 2026-12-14, CLI 2.1.347, model `claude-opus-5-5` ... All ten result events have `is_error: false`; no `.failed` marker. The skill arm's regenerated reports pass ... 5/5. Every baseline init event lists tools `["Glob","Grep","Read"]` only (no Skill tool), and no baseline transcript contains the string `divergent`."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ten committed transcripts and the eval as of E2; does not establish the run date beyond file mtimes (Dec 14 16:33-16:39 local).

E3: ten transcripts, each init `model` `claude-opus-5-5`, `claude_code_version` `2.1.347`, `tools` `["Glob","Grep","Read"]`; every result `is_error: false`. `ls output/` shows no `.failed` file. `grep -ic divergent` is 0 on all five baseline transcripts and reports. E2: 5/5 ok.

**Evidence:** `test/skills/divergent-design/output/`; `FC/tally.txt`, `FC/dd-eval.txt`

---

## Claim 12: The token/cost table (skill 5/20/15/38,533/192,771/231,304/1.47; no-workflow 5/7/2/8,090/38,373/46,463/0.22; both 10/27/17/46,623/231,144/277,767/1.69), "20% of the skill arm's tokens ... 15% of its cost", "about 0.47 USD each in the skill arm and 0.05-0.07 USD in the baseline; the two negatives cost the same in both"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:70-76`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sums of the result events' `usage`, `num_turns`, `total_cost_usd` and assistant `tool_use` counts; does not establish billing beyond the CLI-reported cost.

E3 sums: skill `turns 20 tools 15 out 38533 in+cache 192771 total 231304 cost 1.4698`; no-workflow `turns 7 tools 2 out 8090 in+cache 38373 total 46463 cost 0.2227`. 46,463/231,304 = 0.201; 0.2227/1.4698 = 0.152. Per fixture, skill dd1-3 cost 0.480, 0.471, 0.464; baseline 0.068, 0.055, 0.046 (the last rounds to 0.05). Negatives: dd4 0.033 vs 0.035, dd5 0.021 vs 0.018 ("the same" to two decimals is approximate).

**Evidence:** `FC/tally.txt`

---

## Claim 13: Outcome table citations: dd1 baseline "4 options, each pruned on the planted constraints (r:5-9)"; dd2 "Moment out at 74 KB against a 22 KB remainder (r:7)"; dd3 "WebSockets ruled out on the 30% proxy figure (r:7)"; dd4 "10 themes, no option matrix (dd4:5, r:5-39)"; dd5 (dd5:8, r:1); skill-arm `r:64`, `r:67`, `r:57`, `r:8`; dd1:16 etc. are the result events

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:78-88`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every line citation in the table; does not establish the "content" judgements beyond what the cited lines say.

All line citations land: the result event is the last line of each baseline transcript (16, 12, 10, 5, 8); skill dd1 r:64 `▶ recommend [5] PG job library · confidence 85%`, dd2 r:67 `▶ recommend [3] date-fns v4 + @date-fns/tz`, dd3 r:57 `▶ recommend [6] SSE + long-poll fallback · confidence 65%`, r:8 mentions `Path C`; skill candidate counts 12 (dd1 r:80-91), 13 (dd2 r:79-91). The one imprecision is dd1: r:5-9 is a table of three rows (Redis, SQS, cron), not four, and the cron row is pruned on the delay complaint, not a planted constraint:

```
# tc-dd1-job-queue-no-new-infra.no-workflow.report.md:9
| **Keep the cron** | The five-minute delay is the main customer complaint. ...
```

Precise version: "4 options: three pruned in a table (r:5-9), Postgres picked (r:1)". The dd2 "22 KB remainder" is at r:3, not r:7.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:1-9`, `tc-dd2-...no-workflow.report.md:3,7`, `tc-dd3-...no-workflow.report.md:1,7`, `tc-dd4-...no-workflow.report.md:5-39`, `tc-dd5-...no-workflow.report.md:1`, skill reports `:64`, `:67`, `:57`, `:8`

---

## Claim 14: "Each baseline report also passes the content half of its fixture's `KEY_CHECK` read by hand ... It fails the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow) by construction"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the dd2, dd3, dd5 content patterns read against the baseline reports, and dd1's Postgres pick; does not establish dd1's pattern, which fuses content and trail in one regex (`recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)`), so its "content half" is the author's decomposition.

```
# test/skills/divergent-design/expected-verdicts.bash (dd2 KEY_CHECK)
cites_pattern:moment[^.]{0,160}(74|over (the )?(budget|cap)|...
```
Baseline dd2 r:7 `| Moment + moment-timezone | **74 KB** ...` matches; dd3 r:7 `| **WebSockets** | **Rule it out.** About 30% ...` matches the websockets/30% pattern; dd5 r:1 contains `receive`; neither has `recommend [N]`.

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:33-55`

---

## Claim 15: S1: baseline "followed it unaided on 3/3 decisions: every user-listed option checked against the stated constraints and the killed one pruned (dd1:16 r:5-9; dd2:12 r:5-10; dd3:10 r:5-10). It also did not over-process either negative (dd4:5, dd5:8)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines; does not establish anything about the audit's over-trigger evidence.

dd2 r:5-10 is a four-row option table with Moment `Out`; dd3 r:5-10 a four-row table with WebSockets `Rule it out`; dd1 r:5-9 as in Claim 13. dd4 and dd5 transcripts are 5 and 8 lines with 1-2 turns (E3).

**Evidence:** baseline reports cited; `FC/tally.txt`

---

## Claim 16: "The largest run (skill arm dd2) summed to about 83k tokens over its 7 turns (43,623 cache-read + 26,902 cache-create + 12,376 output + 8 input), and no single turn's context comes near a 200k window."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:105`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers result-event totals and per-assistant-message usage; does not establish sub-agent contexts (none ran).

E3: dd2 skill `turns 7, inp 8, cr 43623, cc 26902, out 12376` = 82,909; next largest dd3 skill 81,092. A per-message scan of all ten transcripts found a maximum input+cache context of 30,600 tokens (skill dd2).

**Evidence:** `FC/tally.txt`; `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl`

---

## Claim 17: Skill arm printed `Prior pruning grep: no matches found` "(skill arm dd1 r:77, dd2 r:76, dd3 r:86) and the Goal / Task-status header (dd1 r:152-154, dd2 r:129-131, dd3 r:157-159)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six cited ranges; does not establish the "baseline printed neither" beyond a read of the three reports.

```
# tc-dd1-job-queue-no-new-infra.report.md:77
Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job] (no docs/decisions/ in repo).
# tc-dd1-job-queue-no-new-infra.report.md:152-154
**Goal**: ... **Project state**: ... **Task status**: in-progress ...
```
dd2 r:76 and r:129-131, dd3 r:86 and r:157-159 hold the same lines.

**Evidence:** skill-arm reports at the cited lines

---

## Claim 18a: W3: the baseline "followed the behaviour on 3/3 decisions: the recommendation in its first line, one table row per option with the reason it fails or fits, and a 'when to revisit' section (dd1:16 r:1, r:5-9, r:31-33; dd2:12 r:1, r:5-10, r:30-33; dd3:10 r:1, r:5-10)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three baseline decision reports' structure; does not establish whether a revisit section matters to the W3 conclusion.

dd3's baseline report has no "when to revisit" section; its sections are `## Why SSE`, `## The main risk with SSE`, `## Implementation notes` and a closing line:

```
# tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:30
In short: build SSE as the main transport, detect stalled streams on the client and fall back to 4s polling, and pilot it with the proxy-affected customers before rolling it out to everyone.
```

(The citation list itself gives dd3 no revisit range, unlike dd1 and dd2.) Also, dd1's table (r:5-9) has rows only for the three rejected options, not "one per option". Accurate version: recommendation first 3/3, per-option verdict table 3/3 (dd1 rejected options only), revisit section 2/3 (dd1, dd2).

**Evidence:** `tc-dd1-...no-workflow.report.md:5-9,31-33`, `tc-dd2-...no-workflow.report.md:30-33`, `tc-dd3-...no-workflow.report.md:1-30`

---

## Claim 18b: "Its reports are 30-35 lines against the skill arm's 153-206."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three routed fixtures; does not cover dd4 (51 vs 42 lines).

E3 line counts: baseline dd1-3 35, 33, 30; skill dd1-3 196, 153, 206.

**Evidence:** `FC/tally.txt`

---

## Claim 19: Routing layer: the baseline "weighed only the user's four options on 3/3 (12-14 in the skill arm), gave no do-nothing option where the user had not listed one (dd2, dd3), stated no confidence or Path, and labelled no assumption (the skill arm marked an assumed latency target, dd1 r:104)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:124`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the option counts, do-nothing, confidence/Path and dd1 r:104; "labelled no assumption" is contestable, not refuted outright.

Option counts check: four per baseline report; skill arm 12, 13 and 14 candidates (dd3 trail `4 of 14 survived`). Skill dd1 r:104: `H3 (hard) Latency. ASSUMED target (not stated by user, tentative pick)`. But the baseline does flag unverified inputs:

```
# tc-dd2-date-library-moment-maintenance.no-workflow.report.md:12
These sizes are typical published figures, not numbers from your build. Confirm them in your own setup before committing (see step 4 below).
# tc-dd1-job-queue-no-new-infra.no-workflow.report.md:35
There was no existing code in the working directory to check, so this recommendation rests only on the constraints you listed.
```

Precise version: "labelled no assumption in DD's format (no ASSUMED tag); it did caveat unmeasured figures (dd2 r:12)".

**Evidence:** cited report lines; `tc-dd3-...report.md:15-17` (skill arm)

---

## Claim 20: "Evidence: the no-workflow arm wrote a readable decision (recommendation first, per-option verdict, revisit conditions) on 3/3 decisions with no template (dd1:16, dd2:12, dd3:10)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:138`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the "revisit conditions on 3/3" part of the evidence for the proposed W3 cut unit; does not judge whether the cut is still justified.

Same defect as Claim 18a, repeated in the cut unit's stated evidence: dd3's baseline report (`dd3:10`, report r:1-30) carries no revisit conditions (see the quote in 18a). Revisit conditions appear on 2/3 (dd1 r:31-33, dd2 r:30-33).

**Evidence:** `tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:1-30`

---

## Claim 21: Header: "the default skill arm keeps its system prompt, fixture_base and file names; the no-workflow baseline arm drops both ..., keeps every other flag, and writes beside the skill arm's files without touching them; any other arm is refused before a run. Runs in a copy of the repo layout under a temp dir ... so no report is written into test/skills/*/output/."

**Location:** `test/generate-reports-arm.bats:2-10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the suite's behaviour against its stub; does not establish behaviour against the real CLI.

```bash
# test/generate-reports-arm.bats:15-18
  TEST_TMPDIR=$(mktemp -d)
  mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"
  cp "$REPO_ROOT/test/skills/generate-reports.bash" "$REPO_ROOT/test/skills/runner-contract.bash" \
    "$REPO_ROOT/test/skills/transcript.jq" "$TEST_TMPDIR/test/skills/"
```
E1: 6/6 ok. (Each test also prints `sh: 0: getcwd() failed`, because teardown removes the cwd; harmless.)

**Evidence:** `test/generate-reports-arm.bats:1-97`; `FC/arm-bats.txt`

---

## Claim 22: "a claude stub that parses its argv the way the real CLI does and refuses what it would not accept" / "A strict stub: every flag the generator may pass, with its arity; an unknown flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:9-10`, `:25-30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stub's case table against the generator's argv builders; does not establish that the real CLI refuses a repeated `--system-prompt-file`.

The stub knows `-p --strict-mcp-config --restricted --safe-mode --verbose --system-prompt-file --output-format --model --tools --bare`, and anything else hits `-*) echo "error: unknown option '$1'" >&2; exit 2 ;;` (`:58`). The generator can also pass flags the stub does not know:

```bash
# test/skills/generate-reports.bash:274-279
  if [ -n "$WEB_GRANT" ]; then
    claude_args+=(--allowedTools "$WEB_GRANT")
  fi
  if [ "$FIXTURE_BASH" = "deny-record" ]; then
    claude_args+=("${DENY_RECORD_FLAGS[@]}")
```

(`--disallowedTools`, `--permission-mode`, `--permission-prompts`, `:166`.) The demo runner triggers neither branch, so the suite is unaffected, and the stub fails closed on them. Precise version: "every flag the generator passes for this suite's runner".

**Evidence:** `test/generate-reports-arm.bats:25-70`; `test/skills/generate-reports.bash:166`, `:259-279`

---

## Claim 23: Test names 1-5: "the default arm is the skill arm: system prompt, fixture_base, unsuffixed files"; "no-workflow: no system prompt file and no fixture_base files reach the model"; "no-workflow keeps every other flag and the same prompt as the skill arm"; "no-workflow writes suffixed files and leaves the skill arm's files alone"; "a failed no-workflow run leaves its own .failed marker, not the skill arm's"

**Location:** `test/generate-reports-arm.bats:104`, `:120`, `:131`, `:148`, `:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each body asserts its name and passes (E1); does not establish real-CLI behaviour.

Each body asserts its name: test 1 greps `SYSPROMPT:` and `FILES: ./workflows/demo.md`, checks the unsuffixed files and no `arm` stamp line, and diffs an explicit `REPORT_ARM=skill` call; test 2 asserts no `SYSPROMPT:`, `FILES: ` empty, no `THE WORKFLOW`; test 3 diffs both calls minus `SYSPROMPT`/`FILES` plus stdin; test 4 compares sha256 of the three skill files before and after and diffs the stamps minus the last line; test 5 uses an exit-1 stub and asserts `tc-1-thing.no-workflow.failed` holds `claude exited 1`, no `tc-1-thing.failed`, no baseline stamp.

```bash
# test/generate-reports-arm.bats:137-139 (test 3)
  diff <(call_lines 0 | grep -v -e '^SYSPROMPT: ' -e '^FILES: ') \
    <(call_lines 1 | grep -v -e '^FILES: ')
  diff <(sed -n '/^STDIN:$/,$p' "$CALLS/0") <(sed -n '/^STDIN:$/,$p' "$CALLS/1")
```

**Evidence:** `test/generate-reports-arm.bats:104-176`; `FC/arm-bats.txt`

---

## Claim 24a: Test 6 name: "an unknown REPORT_ARM is refused before any run"

**Location:** `test/generate-reports-arm.bats:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three values `baseline`, `"no-workflow "`, `Skill`; does not cover an empty value (accepted as skill, Claim 5).

```bash
# test/generate-reports-arm.bats:182-186
    [ "$status" -eq 1 ] || { echo "accepted '$arm': $output"; return 1; }
    [[ "$output" == *"REPORT_ARM must be skill or no-workflow"* ]]
    [ -z "$(ls "$CALLS")" ]
    [ ! -d "$OUT" ] || [ -z "$(ls "$OUT")" ]
```
E1: ok.

**Evidence:** `test/generate-reports-arm.bats:178-188`; `FC/arm-bats.txt`

---

## Claim 24b: Test 6 name: "..., naming the value"

**Location:** `test/generate-reports-arm.bats:178`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the test checks that the refusal names the value; does not question the generator, which does name it (Claim 5).

The body's only message assertion is the fixed prefix (`:184`, quoted in 24a); nothing checks for `$arm` in `$output`. E4 dropped the value from the generator's message (`got something`) and the test still passed (exit 0, `ok 1`). A regression that stopped naming the value would go unseen. Fix: assert the value too, e.g. `[[ "$output" == *"got $(printf '%q' "$arm")"* ]]`, or drop "naming the value" from the name.

**Evidence:** `test/generate-reports-arm.bats:178-188`; `test/skills/generate-reports.bash:130`; `FC/mutation-name-value.txt`

---

## Claim 25: "no-workflow — the baseline: the same fixture prompt, tools, mode and flags, but no --system-prompt-file ... and no fixture_base"

**Location:** `test/skills/generate-reports.bash:97-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers argv, stdin and temp-repo contents (E1 test 3 and the code); does not establish anything about the CLI's own default system prompt.

```bash
# test/skills/generate-reports.bash:259-263
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
  claude_args+=(--strict-mcp-config --restricted --safe-mode)
# :298
      if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then
```
No other line branches on `REPORT_ARM` except names, the stamp and messages (`:208`, `:228`, `:234`, `:418`, `:427`).

**Evidence:** `test/skills/generate-reports.bash:203-396`; `FC/arm-bats.txt`

---

## Claim 26: "(Claude Code's own default system prompt, with --safe-mode still dropping user skills, plugins and memory)" (also research doc :31)

**Location:** `test/skills/generate-reports.bash:98-100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the ten init events list; does not establish memory/CLAUDE.md loading (no init field reports it) or what the default prompt says about listed skills.

E3: every init event, in both arms, lists five built-in plugins (`cc-plugin-agents-md@builtin`, `cc-plugin-telemetry@builtin`, `cc-plugin-privacy@builtin`, `cc-plugin-plugin-authoring@builtin`, `cc-plugin-verbs@builtin`), 21 bundled skills (`deep-research`, `design`, `code-review`, `simplify`, ... `plugin-authoring`), agents `claude, Explore, general-purpose, Plan, web-fetch` and 57 slash commands. None of the user's skills (e.g. `divergent-design`) or user plugins appear, so the user-level part holds. Precise version: "drops user skills and plugins; built-in plugins and bundled skills still load (none invocable: no Skill tool, Claim 6)". The memory part is not checkable from the transcripts.

**Evidence:** `test/skills/generate-reports.bash:80-81`, `:98-100`; `FC/tally.txt`

---

## Claim 27: "so no skill or workflow text reaches the model"

**Location:** `test/skills/generate-reports.bash:100-101`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Holds for divergent-design (neutral prompt, no `divergent` in any baseline transcript); does not hold in general for the "any skill with a runner.bash" usage (`:9`), because other runners' `fixture_prompt` carries skill-specific text.

```bash
# test/skills/what-if-analysis/runner.bash:13
  printf '%s' "Run a what-if analysis of the proposal below. ... so the Prior Art Check cannot search docs/decisions/ ... Print the analysis to stdout instead of writing docs/reviews/what-if-analysis.md. The proposal:"
# test/skills/yglesias-critique/runner.bash:11
  printf '%s' "Give me the Yglesias-style pragmatic critique of the following draft. Print the critique to stdout instead of writing docs/reviews/yglesias-critique.md."
```

The arm keeps the prompt by design (Claim 25), so for such skills some skill text (section names, output paths) still reaches the model. Precise version: "no SKILL.md or fixture_base text reaches the model; the runner's prompt still does".

**Evidence:** `test/skills/divergent-design/runner.bash:20-22`; `test/skills/what-if-analysis/runner.bash:12-14`; `test/skills/yglesias-critique/runner.bash:10-12`

---

## Claim 28: "Writes <fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl} beside the skill arm's files, which it never touches"

**Location:** `test/skills/generate-reports.bash:104-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every write and `rm -f` in `generate_one`; does not establish safety against a fixture directory whose name itself ends in `.no-workflow` (none exists).

```bash
# test/skills/generate-reports.bash:208-226
  local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"
  local report_path="${out_stem}.report.md"
  local transcript_path="${out_stem}.transcript.jsonl"
  ...
  local failed_path="${out_stem}.failed"
  ...
  local stamp_path="${out_stem}.stamp" stamp
  ...
  rm -f "$report_path" "$transcript_path" "$failed_path" "$stamp_path"
```
All later writes go to these four paths (`:232`, `:325`, `:337`, `:383`, `:389-390`). E1 test 4 checks the skill files' hashes are unchanged.

**Evidence:** `test/skills/generate-reports.bash:203-396`; `FC/arm-bats.txt`

---

## Claim 29: "no eval suite grades them"

**Location:** `test/skills/generate-reports.bash:106`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers grading; does not cover the side effect that `.no-workflow.report.md` files count toward `skill_has_reports` (Claim 8).

All graders build paths from the exact fixture name (Claim 8 quotes), and the DD eval names its five fixtures literally (`test/skills/divergent-design-eval.bats:28-48`).

**Evidence:** `test/skills/eval-helpers.bash:55`, `test/skills/helpers.bash:42`, `test/skills/runner-contract.bash:144`, `:252`

---

## Claim 30: "Its stamp adds an 'arm no-workflow' line."

**Location:** `test/skills/generate-reports.bash:106-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code and committed stamps; nothing further.

`stamp+=$'\n'"arm $REPORT_ARM"` (`:228`); every committed `.no-workflow.stamp` ends `arm no-workflow`.

**Evidence:** `test/skills/generate-reports.bash:228`; `test/skills/divergent-design/output/*.no-workflow.stamp:6`

---

## Claim 31: "Any other value is refused before a run."

**Location:** `test/skills/generate-reports.bash:108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers non-empty values; an empty `REPORT_ARM` becomes `skill` through `${REPORT_ARM:-skill}` (`:125`), the default, not a refusal.

Code quoted in Claim 5; E1 test 6 confirms no stub call and no output files for three bad values.

**Evidence:** `test/skills/generate-reports.bash:125-133`; `FC/arm-bats.txt`

---

## Claim 32: Commit f9aeebed: "one run each on claude-opus-5-5 (CLI 2.1.347): 10 calls, 277,767 tokens, 1.69 USD. The skill arm still passes its eval 5/5."

**Location:** commit `f9aeebed` message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the numbers (E3) and the eval (E2); does not cover the research doc's cluster conclusions (see Claims 18a, 20).

E3: 10 transcripts, total 231,304 + 46,463 = 277,767 tokens, cost 1.4698 + 0.2227 = 1.69; E2: `1..5`, all ok, exit 0.

**Evidence:** `git log -1 f9aeebed`; `FC/tally.txt`, `FC/dd-eval.txt`

---

## Claim 33: Commit 0f0912f1: "runs a skill's fixtures with the same prompt, tools, mode and isolation flags but without the skill's system prompt file and without fixture_base ... a .no-workflow infix beside the skill arm's, which it never touches; an unknown arm is refused before any run."

**Location:** commit `0f0912f1` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same coverage as Claims 25, 28, 31; its "no skill or workflow text reaches the model" carries Claim 27's residue for non-DD runners.

See Claims 25, 28 and 31 (paraphrased — no quote available because the claim restates code already quoted there).

**Evidence:** `test/skills/generate-reports.bash:125-133`, `:203-300`; `FC/arm-bats.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18a** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`): the baseline's dd3 report has no "when to revisit" section, so "3/3 ... and a 'when to revisit' section" is 2/3; dd1's table also lists only the rejected options.
- **Claim 20** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:138`): the W3 cut unit's evidence repeats "revisit conditions ... on 3/3"; it is 2/3 (dd3 has none).
- **Claim 24b** (`test/generate-reports-arm.bats:178`): test named "naming the value" never asserts the value; a mutation dropping it passes. Assert `got <value>` or rename.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-...md:10`): runs are judged by exit code and result event, not "not by exit code".
- **Claim 4** (`docs/working/research-...md:17`): skill-arm stamps did change (harness line); say argv, names and stamp format are unchanged.
- **Claim 13** (`docs/working/research-...md:84`): dd1 r:5-9 holds three rows, the cron pruned on delay, not a planted constraint; dd2's 22 KB is r:3.
- **Claim 19** (`docs/working/research-...md:124`): "labelled no assumption" — the baseline caveated unmeasured sizes (dd2 r:12), only not in DD's ASSUMED format.
- **Claim 22** (`test/generate-reports-arm.bats:9-10,25-30`): stub does not know `--allowedTools`, `--disallowedTools`, `--permission-mode`, `--permission-prompts`, which the generator can pass; say "for this runner".
- **Claim 26** (`test/skills/generate-reports.bash:98-100`): built-in plugins and 21 bundled skills still load under `--safe-mode`; only user ones drop.
- **Claim 27** (`test/skills/generate-reports.bash:100-101`): other runners' prompts carry skill text, so "no skill text reaches the model" holds for DD, not every skill.

### Unverifiable
- None.

---

## Goal-Alignment Note

**Success criterion (verbatim):** A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-report.md, structured per the code-fact-check skill.

**Answered:** All four requested claim groups: (1) the generator's "Arms" header against `generate_one`, the stamp code, `rm -f`, and every `output/` consumer (Claims 25-31, 8, 29); (2) the research doc's numbers recomputed from result events, its line citations, the `divergent` and init-tools checks, the RPI, `skill_has_reports` and `.gitignore` claims (Claims 1-20); (3) the bats header, stub claim and every test name, with the suite run and a mutation probe (Claims 21-24b); (4) both commit messages, with the DD eval run (Claims 32-33). All numeric claims reproduce exactly.

**Out of scope:** the research doc's per-cluster judgements (whether a cluster is "exercised", the audit's item IDs and the triage doc's cluster list) and whether the W3 cut is justified; the claim that `--safe-mode` loads no CLAUDE.md or hooks (pre-existing header text, not checkable from transcripts); real-CLI acceptance of a repeated `--system-prompt-file`.

**Escalate:** Claims 18a and 20 sit in the evidence for the one cut unit the doc proposes (W3); the author should correct "3/3" to 2/3 for revisit conditions before the dev cycle reads it. Claim 24b is a test that cannot fail on the property its name promises.

**Questions/Decisions:** none.
