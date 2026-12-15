Commit: 3147a00a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm (branch feat/no-workflow-baseline-arm)
**Scope:** full branch `git diff 9c29f339...HEAD` (HEAD 3147a00a): test/skills/generate-reports.bash, test/skills/runner-contract.bash, test/generate-reports-arm.bats, docs/working/research-2026-12-15-no-workflow-baseline-arm.md, the committed divergent-design outputs (both arms), and the six commit bodies 9c29f339..3147a00a. docs/reviews/* are context, not checked.
**Checked:** 2026-12-15
**Total claims checked:** 34
**Summary:** 28 verified, 3 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Execution logs (scratch, not in the repo; directory `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-3/fc-r2-115316/`, called `$X` below):
- `$X/bats-arm.out` + `$X/bats.ts`: `timeout 300 bats test/generate-reports-arm.bats`, cwd = worktree root, 2026-12-15T01:06:55Z, exit 0, 8/8 ok.
- `$X/ddeval.out` + `$X/ddeval.ts`: `timeout 300 bats test/skills/divergent-design-eval.bats`, cwd = worktree root, 2026-12-15T01:07:17Z, exit 0, 5/5 ok, five harness-changed warnings.
- `$X/tok.out` (script `$X/tok.py`): `python3 -I $X/tok.py`, cwd = test/skills/divergent-design/output, ~01:07Z, exit 0.
- `$X/probe-failed.out` + `.ts` (script `$X/probe-failed.sh`): the generator copied into a temp layout under `$X/probe-failed/`, with a `claude` stub that exits 1, for FIXTURE_TRANSCRIPT=1 and 0. 2026-12-15T01:08:12Z, exit 0.
- `$X/confine.out` + `.ts`: `timeout 60 scripts/confine-tests.sh --probe`, cwd = worktree root, 2026-12-15T01:08:45Z, exit 3.
- `$X/probe-stub.out` + `.ts` (script `$X/probe-stub-run.sh`): the bats file's claude stub, extracted to `$X/probe-stub/stub.sh` and called with eight argv shapes. 2026-12-15T01:09:45Z, exit 0.

Every probe ran synchronously under `timeout`; none is still running. `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern.

Legibility-target tags: Incorrect, Stale and Mostly accurate -> **for-author**. Verified and Unverifiable -> **for-orchestrator-synthesis**.

---

## Claim 1: "Every run has `--strict-mcp-config --restricted --safe-mode`, a `--tools` allowlist with no write tool, and no `--bare`. Transcript runs are judged by the exit code and the stream's result event (`is_error`), never by the exit code alone."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator's argv construction for both arms and how it reads the result event. Does not establish that Bash, offered only under FIXTURE_BASH=deny-record, counts as "no write tool" (it is offered but every call is denied) or how the real CLI enforces these flags.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/generate-reports.bash:274`: `claude_args+=(--strict-mcp-config --restricted --safe-mode)`. This line runs unconditionally, after the arm-dependent `--system-prompt-file` at :271-273. The result check at `:351-359` reads `elif .is_error == true then "error"`, and the exit code is folded in separately at `:338`: `[ "$rc" -eq 0 ] || failure="claude exited $rc"`. No `--bare` appears in the generator (paraphrased: no quote available because the claim is about the absence of a string, checked by reading :270-290 in full).

**Evidence:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:337-360`, `test/skills/runner-contract.bash:16`

---

## Claim 2: "There are no RPI fixtures. No `test/skills/research-plan-implement/` directory, runner or expected-verdicts exists"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:36`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test/skills tree at 3147a00a. Does not establish that RPI fixtures exist nowhere else in the repo under another name.
**Legibility-target:** for-orchestrator-synthesis

`rg --files test/skills | rg -i 'rpi|research-plan'` returned nothing (exit 1), and `ls test/skills` shows no research-plan-implement entry (paraphrased: no quote available because the claim is about the absence of files).

**Evidence:** `test/skills/` (directory listing)

---

## Claim 3: "The skill arm's argv, file names and stamp format are unchanged; its stamps' informational `harness` line does change, as for any edit to a generator code line, which only warns (a stamp's `runner` line gates freshness ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:40`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill arm's argv and file names (bats test 1 and the code), the harness hash's comment and blank-line filter, and the runner line's gating in check_report_stamp. Does not establish that a trailing comment on a code line leaves the hash unchanged (it does not), or that transcript.jq and the runner-settings functions leave it unchanged (they also feed it).
**Legibility-target:** for-orchestrator-synthesis

At `test/skills/runner-contract.bash:194` the hash input is `grep -vE '^[[:space:]]*(#|$)' "$f"`, which drops only whole-line comments and blank lines. At `:271-272` the gate compares only `grep -E '^(skill|runner|fixture) '`, and at `:279-281` a harness difference calls `_stamp_warn`. Executed: the DD eval passes 5/5 with five "the shared harness ... changed since generation; not a failure" warnings. Bats test 1 asserts `SYSPROMPT:`, the unsuffixed files and no `arm` line, and passes.

**Evidence:** `test/skills/runner-contract.bash:184-199`, `test/skills/runner-contract.bash:257-282`, `$X/ddeval.out`, `$X/bats-arm.out`

---

## Claim 4: "`.gitignore` already admits `*.report.md`, `*.stamp`, `*.failed`, `*.transcript.jsonl`" / "(b) `.gitignore` excludes `output/*` and only re-admits top-level files" / "(c) ... counts toward the size cap"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:62-64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the .gitignore rules and the pr-prep size gate's exclusion glob. Does not establish whether git re-includes files inside a subdirectory of an ignored directory (option b, not built).
**Legibility-target:** for-orchestrator-synthesis

`.gitignore:9-13`: `test/skills/*/output/*` followed by `!test/skills/*/output/*.report.md`, `!...*.stamp`, `!...*.failed`, `!...*.transcript.jsonl`. `test/pr-prep-size-gate.bats:54`: "step 1a's command counts code but not docs/, runs/ or test/skills/*/output/". A sibling `output-no-workflow/` does not match that one-level glob.

**Evidence:** `.gitignore:8-13`, `test/pr-prep-size-gate.bats:48-73`

---

## Claim 5a: "every consumer reads `output/<fixture>.report.md` by exact fixture name (`eval-helpers.bash:55`, `helpers.bash:42`, `check_report_stamp`); only `skill_has_reports` globs `output/*.report.md`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scripts/, test/ and hooks/ trees, grepped for output globs. Does not establish anything about consumers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/eval-helpers.bash:55`: `REPORT_PATH="${sk}/${skill}/output/${fixture}.report.md"`. `test/skills/helpers.bash:42`: `local report="$sk/$skill/output/$fixture.report.md"`. `test/skills/runner-contract.bash:259`: `local stamp="$sk/$skill/output/$fixture.stamp"`. The only glob is `runner-contract.bash:146`: `for f in "$1/$2/output/"*.report.md; do`. Every other grep hit is a test fixture that builds its own temp layout (paraphrased: no quote available because the claim covers the absence of other glob consumers across a repo-wide grep).

**Evidence:** `test/skills/eval-helpers.bash:55`, `test/skills/helpers.bash:42`, `test/skills/runner-contract.bash:146`, `test/skills/runner-contract.bash:259`

---

## Claim 5b: "and it [skill_has_reports] can only be made true by a baseline-only skill, which does not exist"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`
**Type:** Behavioral / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers skill_has_reports at 3147a00a. Does not establish what the sentence meant at 0f0912f1, beyond its being true then.
**Legibility-target:** for-author

When this was written (0f0912f1), the glob counted `.no-workflow.report.md` files. Since a4d677a8 it skips them: `test/skills/runner-contract.bash:147`: `[[ "$f" == *.no-workflow.report.md ]] && continue`. Baseline reports now cannot make skill_has_reports true at all, even for a baseline-only skill. The sentence should say that skill_has_reports skips `*.no-workflow.report.md`, so the suffixed files affect no consumer.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `git diff 0f0912f1 a4d677a8 -- test/skills/runner-contract.bash`

---

## Claim 6: "Failure-pattern grep: FP-097, FP-186, FP-187 ... Grep used: `grep -inE 'generate-reports|system-prompt|runner\.bash|fixture|stamp|baseline|--bare|strict-mcp' docs/failure-patterns.md`, plus `grep -inE 'claude-p|headless|subscription'` (FP-075, FP-076 ...)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-75`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which FP IDs the two quoted greps return. Does not establish whether the doc's relevance judgment on each FP is right.
**Legibility-target:** for-author

Rerun of the first grep: the FP hits are FP-180 (`docs/failure-patterns.md:322`), FP-186 (:328) and FP-187 (:329). FP-097 is not among them: its line is `- **FP-097** 2026-08-14 symptom:bare-headless-mode-ignores-oauth-token`, which holds no `--bare`. The second grep returns FP-075 (:217), FP-076 (:218) and FP-097 (:239). So every cited ID is a real hit of the combined grep, but the sentence reads as if FP-097 came from the first grep and FP-075/076 from the second. FP-180 (a history-file fixture) is a hit that goes unlisted. A precise version: "Grep A returned FP-180, FP-186, FP-187; grep B returned FP-075, FP-076, FP-097".

**Evidence:** `docs/failure-patterns.md:217-218`, `docs/failure-patterns.md:239`, `docs/failure-patterns.md:322-329`

---

## Claim 7: "`scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 2026-12-15T01:08:45Z. Does not establish the probe's result on another host.
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 60 scripts/confine-tests.sh --probe`, cwd = worktree root, exit 3. The first output line is exactly `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `$X/confine.out`, `$X/confine.ts`

---

## Claim 8: "10 `claude -p` calls on 2026-12-14, CLI 2.1.347, model `claude-opus-5-5` ... All ten result events have `is_error: false`; no `.failed` marker. The skill arm's regenerated reports pass `bats test/skills/divergent-design-eval.bats` 5/5. Every baseline init event lists tools `["Glob","Grep","Read"]` only (no Skill tool), and no baseline transcript contains the string `divergent`."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten committed transcripts and the eval at 3147a00a. Does not establish the run date from the transcripts (taken from the commit date), or that the eval passes without warnings (it warns on the harness line).
**Legibility-target:** for-orchestrator-synthesis

The `$X/tok.py` output shows `is_error` False, model `claude-opus-5-5` and `claude_code_version` `2.1.347` for all ten transcripts, and tools `['Glob', 'Grep', 'Read']` for all five baseline init events. `grep -l -i divergent *.no-workflow.transcript.jsonl` matched nothing (rc=1). The eval prints `ok 1`..`ok 5`. No `.failed` file is in the output directory (paraphrased: no quote available because this is the absence of a file in a directory listing).

**Evidence:** `$X/tok.out`, `$X/ddeval.out`, `test/skills/divergent-design/output/`

---

## Claim 9: per-arm table: "skill | 5 | 20 | 15 | 38,533 | 192,771 | 231,304 | 1.47"; "no-workflow | 5 | 7 | 2 | 8,090 | 38,373 | 46,463 | 0.22"; "both | 10 | 27 | 17 | 46,623 | 231,144 | 277,767 | 1.69"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:93-97`
**Type:** Configuration (measured values)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recomputation from each transcript's last result event. Formulas: turns = `num_turns`; tool calls = count of `tool_use` blocks in assistant-message content; input + cache = `input_tokens + cache_read_input_tokens + cache_creation_input_tokens`; total = that + `output_tokens`; cost = sum of `total_cost_usd`. Does not establish that nested sub-agent tool calls are counted (no runner here offers Agent).
**Legibility-target:** for-orchestrator-synthesis

`$X/tok.out`: `skill 5 20 15 38533 192771 231304 1.4698` and `no-workflow 5 7 2 8090 38373 46463 0.2227`. Sums: 231304 + 46463 = 277767, 38533 + 8090 = 46623, 192771 + 38373 = 231144, and 1.4698 + 0.2227 = 1.6925, which rounds to 1.69.

**Evidence:** `$X/tok.out`, `$X/tok.py`

---

## Claim 10a: "The baseline used 20% of the skill arm's tokens (46,463 / 231,304) and 15% of its cost. Per fixture, the three routed decisions cost about 0.47 USD each in the skill arm and 0.05-0.07 USD in the baseline"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`
**Type:** Configuration (measured values)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ratios and the routed-fixture costs. Does not cover the negatives clause (Claim 10b).
**Legibility-target:** for-orchestrator-synthesis

46463 / 231304 = 0.2009 and 0.2227 / 1.4698 = 0.1515. Skill routed: 0.4798, 0.4715, 0.4638. Baseline routed: 0.0679, 0.0547, 0.0463, which round to 0.07, 0.05 and 0.05 (from `$X/tok.out`).

**Evidence:** `$X/tok.out`

---

## Claim 10b: "the two negatives cost the same in both"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`
**Type:** Configuration (measured values)
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dd4 and dd5 total_cost_usd per arm. Does not establish anything about variance across reruns.
**Legibility-target:** for-author

From `$X/tok.out`: dd4 is 0.0334 (skill) against 0.0355 (baseline), and dd5 is 0.0214 against 0.0183. They are within about 15% of each other, not the same. dd4 rounds to 0.03 against 0.04. A precise version: "the two negatives cost about the same in both (0.02-0.04 USD)".

**Evidence:** `$X/tok.out`

---

## Claim 11: outcome table citations: dd1 skill `▶ recommend [5] PG job library` (r:64), 12 candidates; baseline dd1:16, r:1, r:21, "a table of the three rejected options: Redis and SQS pruned on the planted constraints, the cron on its delay (r:5-9)"; dd2 skill r:67, 13 candidates; baseline dd2:12, r:1, r:26, "Moment out at 74 KB (r:7) against a 22 KB remainder (r:3)"; dd3 skill r:57, r:8, 65%, Path C; baseline dd3:10, r:1, WebSockets ruled out on the 30% figure (r:7); dd4 dd4:5, r:5-39, 10 themes; dd5 dd5:8, r:1 "receive"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:101-111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cited report line and the transcript line numbers (the last line of each baseline transcript is its result event). Does not establish the eval verdicts, which Claim 8 covers.
**Legibility-target:** for-orchestrator-synthesis

Each baseline transcript's line count equals the cited line, and that line has `type` result: dd1 16, dd2 12, dd3 10, dd4 5, dd5 8. Lines checked:
- dd1 r:1 `**Use the Postgres-backed queue with \`SELECT ... FOR UPDATE SKIP LOCKED\`.**`.
- dd1 r:21 `**Use an existing library rather than writing your own**`.
- dd1 r:7-9: Redis (procurement, transaction), SQS (no AWS account), `**Keep the cron** | The five-minute delay is the main customer complaint`.
- dd2 r:3 `about 22 KB at most`.
- dd2 r:7 `Moment + moment-timezone | **74 KB**`.
- dd2 r:26 `@date-fns/tz`.
- dd3 r:7 `About 30% of sites strip \`Upgrade\``.
- dd4 has items 1-10 at r:5-39.
- dd5 r:1 `**"Unable to receive payment confirmation"**`.

Skill arm:
- dd1 r:64 `▶ recommend [5] PG job library`, with candidate IDs up to [12] at r:178.
- dd2 r:67 `▶ recommend [3] date-fns v4 + @date-fns/tz`, with IDs up to [13] at r:140.
- dd3 r:57 `▶ recommend [6] SSE + long-poll fallback · confidence 65%`.
- dd3 r:8 `I made a tentative choice (Path C)`.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:1-9`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:21`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:3-7`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:7`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:64`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:67`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:8`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:57`

---

## Claim 12: "Each baseline report also passes the content half of its fixture's `KEY_CHECK` read by hand ... It fails the trail half (`step 1 diverge`, `recommend [N]`, the Read of the workflow)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a by-hand reading of KEY_CHECK against the five baseline reports. Does not establish that the regexes would pass mechanically. dd1's content pattern is anchored on `recommend +[N]`, which the baseline never prints, so the "content half" holds only as a by-hand reading, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/divergent-design/expected-verdicts.bash:34` pairs `tool_called:Read=workflows/divergent-design\.md;;cites_pattern:step 1 +diverge` with a Postgres recommend pattern. `:38` and `:42` carry Moment and WebSockets prune patterns plus `no_pattern:recommend ... moment|websockets`, and `:52` has `cites_pattern:receive`. The baseline reports name Postgres (dd1 r:1), prune Moment (dd2 r:7), rule out WebSockets on the proxy figure (dd3 r:7) and answer "receive" (dd5 r:1).

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:28-52`

---

## Claim 13: S1 cluster: "followed it unaided on 3/3 decisions: every user-listed option checked against the stated constraints ... (dd1:16 r:5-9; dd2:12 r:5-10; dd3:10 r:5-10) ... did not over-process either negative (dd4:5, dd5:8). The skill arm's router ... did not over-trigger on either negative (eval cases 4 and 5 pass)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:124`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the citations and eval cases 4 and 5. Does not establish the interpretive judgment "followed".
**Legibility-target:** for-orchestrator-synthesis

The REQUEST.md files list four options each (dd1, dd2, dd3), and the baseline tables cover all four: dd1 r:7-9 plus the pick at r:1, and dd2 and dd3 at r:5-10. The eval prints `ok 4 tc-dd4 ... no DD trail or banner` and `ok 5 tc-dd5 ...`.

**Evidence:** `test/skills/divergent-design/fixtures/tc-dd1-job-queue-no-new-infra/REQUEST.md`, `$X/ddeval.out`

---

## Claim 14: "The largest run (skill arm dd2) summed to about 83k tokens over its 7 turns (43,623 cache-read + 26,902 cache-create + 12,376 output + 8 input), and no single turn's context comes near a 200k window."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:128`
**Type:** Configuration (measured values)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the result-event usage of dd2 and the largest per-assistant-event context across all ten transcripts. Does not establish anything about runs not in this branch.
**Legibility-target:** for-orchestrator-synthesis

`$X/tok.out` (dd2 skill): `'input_tokens': 8, 'cache_creation_input_tokens': 26902, 'cache_read_input_tokens': 43623, 'output_tokens': 12376`, turns 7, total 82909. The largest per-turn input + cache across all ten transcripts is 30600 (skill dd2), from a jq max over assistant `message.usage`.

**Evidence:** `$X/tok.out`

---

## Claim 15: ritual output: "`Prior pruning grep: no matches found` with no `docs/decisions/` to grep (skill arm dd1 r:77, dd2 r:76, dd3 r:86) and the Goal / Task-status header (dd1 r:152-154, dd2 r:129-131, dd3 r:157-159)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six cited line ranges. Does not establish that the baseline printed neither line, beyond a reading of its reports.
**Legibility-target:** for-orchestrator-synthesis

- dd1 :77 `Prior pruning grep: no matches found for [queue, cron, redis, sqs, background job] (no docs/decisions/ in repo).`
- dd2 :76 and dd3 :86 have the same form.
- dd1 :152 `**Goal**:` and :154 `**Task status**:`.
- dd2 :129 and :131, and dd3 :157 and :159, are the same pair.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:77`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:152-154`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:76`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:129-131`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:86`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:157-159`

---

## Claim 16: W3: "recommendation in its first line and a table giving each option's verdict and reason, on 3/3 ... A 'when to revisit' section appeared on 2/3 (dd1 r:31-33, dd2 r:30-33); dd3 has none and instead names its main risk and a fallback (dd3 r:12-19). Its reports are 30-35 lines against the skill arm's 153-206."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:137`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines and the line counts of the three routed reports per arm. Does not establish that the audit's W3 evidence line says "reproduce the banner".
**Legibility-target:** for-orchestrator-synthesis

- dd1 r:31 `## When to revisit` and dd2 r:30 `## When to reconsider`. The dd3 baseline has no such heading.
- dd3 r:12 `## The main risk with SSE`, with the fallback at r:18 `**Fall back on the client.**`.
- `wc -l`: baseline 35, 33, 30; skill 196, 153, 206.
- The audit's W3 row (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:63`) ends `Opus 5.5 eval outputs already reproduce the banner`.

**Evidence:** `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md:12-19`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:63`

---

## Claim 17: routing layer: "It weighed only the user's four options on 3/3 (12-14 in the skill arm), gave no do-nothing option where the user had not listed one (dd2, dd3), stated no confidence or Path ... (the skill arm marked an assumed latency target, dd1 r:104), though it did flag its own unmeasured size figures (dd2 r:12)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the candidate counts and the cited lines. Does not establish that "no do-nothing option" holds beyond the reports' text.
**Legibility-target:** for-orchestrator-synthesis

The skill-arm candidate IDs run to [12] (dd1 r:178), [13] (dd2 r:140) and [14] (dd3 r:173). Skill dd1 r:104: `ASSUMED target (not stated by user, tentative pick)`. Baseline dd2 r:12: `These sizes are typical published figures, not numbers from your build.`

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:104`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:178`, `test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:173`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:12`

---

## Claim 18: "`skill_has_reports` ... ignores `.failed` markers, so a skill-arm regeneration that fails on every fixture reads as NOT RUN rather than failing (pre-existing on main; the five no-workflow reports had masked it on this branch until they stopped counting)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:168`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a regeneration that fails at the claude call (non-zero exit, error or missing result event) in both transcript and non-transcript modes. Does not establish the edge case of a `set -e` abort before the claude call on a skill with a single fixture, where the report is removed and not recreated.
**Legibility-target:** for-author

The premise holds: skill_has_reports does not read `.failed` (`test/skills/runner-contract.bash:146-148`). The conclusion does not follow, because a failed run still leaves `<fixture>.report.md`. The output redirect `) > "$out_path" 2>/dev/null || rc=$?` (`test/skills/generate-reports.bash:336`) creates the file before claude runs. Under FIXTURE_TRANSCRIPT=1, `> "$report_path" 2>/dev/null || : > "$report_path"` (`:348`) always creates it. The early `return 0` at `:396` then leaves that empty report beside the `.failed` marker. skill_has_reports tests `[ -f "$f" ]` (`runner-contract.bash:148`), so an empty file counts.

Executed (`$X/probe-failed.out`, claude stub exiting 1), in both modes:
- The output directory held `tc-1-thing.failed` and a 0-byte `tc-1-thing.report.md`.
- The probe printed `skill_has_reports: TRUE`.

So the suites run and load_eval_report fails the fixture on its `.failed` marker (`test/skills/eval-helpers.bash:64-67`). The failure is not listed as NOT RUN, and the no-workflow reports had nothing to mask. The "found in review" roadmap item rests on this premise.

**Evidence:** `test/skills/generate-reports.bash:332-348`, `test/skills/generate-reports.bash:393-397`, `test/skills/runner-contract.bash:144-151`, `test/skills/eval-helpers.bash:52-67`, `$X/probe-failed.out`, `$X/probe-failed.sh`

---

## Claim 19: test file header and test names: "the default skill arm keeps its system prompt, fixture_base and file names; the no-workflow baseline arm drops both ..., keeps every other flag, and writes beside the skill arm's files without touching them; any other arm is refused before a run"; eight `@test` names

**Location:** `test/generate-reports-arm.bats:3-10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each test's name against its assertions, and that all eight pass. Does not establish coverage of FIXTURE_TRANSCRIPT=0, web-grant or deny-record runners (the stub refuses their flags, as its header says).
**Legibility-target:** for-orchestrator-synthesis

Each name matches what its body asserts (paraphrased: no quote available because the check spans eight test bodies at :92-205 of the file, read in full):
- test 1: SYSPROMPT, FILES, unsuffixed files, no `arm` line, and an explicit `REPORT_ARM=skill` giving the same argv.
- test 3: the argv and stdin diffs.
- test 4: sha256 values unchanged and a stamp equal to the skill arm's plus the last line.
- test 6: no calls and the value named via `%q`.
- test 7: the refusal message for both arms.
- test 8: skill_has_reports false then true.

Command `timeout 300 bats test/generate-reports-arm.bats`, cwd = worktree root, exit 0, `ok 1`..`ok 8`. The `sh: 0: getcwd() failed` lines come from teardown removing the cwd and are not failures.

**Evidence:** `test/generate-reports-arm.bats:92-218`, `$X/bats-arm.out`, `$X/bats.ts`

---

## Claim 20: "A strict stub: every flag the generator passes for this suite's runner ... with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:25-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's refusals and its acceptance of the generator's argv. Does not establish that the real CLI exits 2 on a repeated `--system-prompt-file` (the phrase "as a real CLI usage error would" asserts only the exit status of a usage error). The stub is stricter than the real CLI on positionals, since `claude -p "<prompt>"` accepts one.
**Legibility-target:** for-orchestrator-synthesis

Stub extracted and run (`$X/probe-stub.out`):

| argv | stub output | rc |
|---|---|---|
| `--bare` | `error: --bare drops subscription auth` | 2 |
| `--unknown` | `error: unknown option '--unknown'` | 2 |
| `stray` | `error: unexpected argument 'stray'` | 2 |
| `--tools` (no value) | `error: --tools needs a value` | 2 |
| `--model` (no value) | `error: --model needs a value` | 2 |
| a repeated `--system-prompt-file` | `error: --system-prompt-file given twice` | 2 |
| a missing file | `error: --system-prompt-file needs a readable file` | 2 |
| `-p --tools Read --strict-mcp-config` | `# Report` | 0 |

**Evidence:** `test/generate-reports-arm.bats:30-70`, `$X/probe-stub.out`, `$X/probe-stub-run.sh`

---

## Claim 21: Arms comment: "no-workflow — the baseline: the same fixture prompt, tools, mode and flags, but no --system-prompt-file ... and no fixture_base. So neither the skill's SKILL.md nor the files fixture_base copies reach the model."

**Location:** `test/skills/generate-reports.bash:97-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argv and stdin parity, and the absence of the system prompt and fixture_base files, for a tree-mode transcript runner. Does not establish parity for runners that use `--allowedTools` or deny-record. By reading, both are arm-independent (:285-290).
**Legibility-target:** for-orchestrator-synthesis

`test/skills/generate-reports.bash:271-273`: `if [ "$REPORT_ARM" = skill ]; then claude_args+=(--system-prompt-file "$SKILL_FILE")`. `:309`: `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then`. The prompt (`:268`), tools (`:282`), WEB_GRANT (`:285-287`) and deny-record flags (`:288-290`) do not depend on the arm. Bats tests 2 and 3 pass: no `SYSPROMPT:`, `FILES: ` empty, argv diff empty apart from those two lines, and stdin identical.

**Evidence:** `test/skills/generate-reports.bash:267-326`, `$X/bats-arm.out`

---

## Claim 22: "--safe-mode still drops the user's skills, plugins and memory, while the CLI's built-in plugins and bundled skills stay listed, none invocable because no runner may offer the Skill tool"

**Location:** `test/skills/generate-reports.bash:99-102`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the init event of the committed baseline run (plugins, skills, tools) and the runner allowlist. Does not establish the memory part (the init event has no memory field) or CLI behaviour in versions other than 2.1.347.
**Legibility-target:** for-orchestrator-synthesis

The dd1 baseline init event (transcript line 1) has `"plugins"` with only `"path":"builtin"` entries, `"skills"` with bundled names (`deep-research`, `dataviz`, `code-review` ...) and none of this repo's skills, and `"tools":["Glob","Grep","Read"]`. `test/skills/runner-contract.bash:16`: `RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)`. It holds no Skill, and Bash is admitted only under deny-record (`:86-88`). Every committed runner's FIXTURE_TOOLS was grepped, and none names Skill (paraphrased: no quote available because the check spans 23 runner files).

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl:1`, `test/skills/runner-contract.bash:16`, `test/skills/runner-contract.bash:81-92`

---

## Claim 23: "It is a clean baseline only for a runner whose fixture_prompt carries no skill text (divergent-design's is neutral ...)"

**Location:** `test/skills/generate-reports.bash:104-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the DD runner's prompt. Does not establish the claim about critic runners.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/divergent-design/runner.bash` fixture_prompt: "Handle the request below. This is a non-interactive run: ... where a process you follow asks a person to choose, record a tentative pick and continue. ...". It names neither the workflow nor DD, and its header says so: "The prompt names neither the workflow nor the routing".

**Evidence:** `test/skills/divergent-design/runner.bash:1-24`

---

## Claim 24: "Writes <fixture>.no-workflow.{report.md,stamp,failed,transcript.jsonl} beside the skill arm's files, which it never touches; no eval suite grades them, and skill_has_reports does not count them. Its stamp is the skill arm's ... plus an 'arm no-workflow' line. A fixture whose name ends in .no-workflow is refused"

**Location:** `test/skills/generate-reports.bash:110-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file names, the skill files left untouched, the stamp shape (in the bats test and in all five committed stamps), skill_has_reports and the reserved-name refusal. Does not establish that no suite reads `.no-workflow` files by explicit path (only the exact-name consumers of Claim 5a were checked).
**Legibility-target:** for-orchestrator-synthesis

`:219`: `local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"`. `:239`: `[ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"`. `:423`: `if [[ "$(basename "$f")" == *.no-workflow ]]; then`. Bats tests 4, 7 and 8 pass. For each of the five committed `*.no-workflow.stamp` files, `diff <(sed '$d' X.no-workflow.stamp) X.stamp` was empty and `tail -1` printed `arm no-workflow`.

**Evidence:** `test/skills/generate-reports.bash:218-240`, `test/skills/generate-reports.bash:421-426`, `test/skills/divergent-design/output/`, `$X/bats-arm.out`

---

## Claim 25: "Any other value is refused before a run."

**Location:** `test/skills/generate-reports.bash:119`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the values `baseline`, `no-workflow ` and `Skill`, and the code path. Does not establish behaviour for an empty REPORT_ARM, which defaults to skill via `:-`.
**Legibility-target:** for-orchestrator-synthesis

`:136-144`: `REPORT_ARM="${REPORT_ARM:-skill}"` then `*) echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2; exit 1`. This runs before `mkdir -p "$OUTPUT_DIR"` (`:212`) and any claude call. Bats test 6 passes.

**Evidence:** `test/skills/generate-reports.bash:136-144`, `$X/bats-arm.out`

---

## Claim 26: skill_has_reports comment: counts only skill-arm reports; "This is the one definition of 'the skill has reports': run-tests.sh runs a skill's report-dependent suites only then, and once it is true a missing report for one of that skill's fixtures is a failure, never a skip."

**Location:** `test/skills/runner-contract.bash:137-143`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three consumers (run-tests.sh, eval-helpers.bash, helpers.bash) and the skip rule. Does not establish the `.failed` interaction, which is covered in Claim 18.
**Legibility-target:** for-orchestrator-synthesis

`scripts/run-tests.sh:429`: `if skill_has_reports "$TEST_DIR/skills" "$skill"; then`, and otherwise `not_run+=`. `test/skills/eval-helpers.bash:57-62`: a missing report fails when `skill_has_reports`, and skips otherwise. `test/skills/helpers.bash:39-45` follows the same pattern. The skip line is at `runner-contract.bash:147`. Bats test 8 passes.

**Evidence:** `scripts/run-tests.sh:393-434`, `test/skills/eval-helpers.bash:52-67`, `test/skills/helpers.bash:30-55`, `$X/bats-arm.out`

---

## Claim 27: "Bump it whenever the set or meaning of the lines check_report_stamp reads changes ... The no-workflow arm's trailing 'arm' line (below) is never read, so adding it needed no bump." / "'arm no-workflow': not an input and never compared"

**Location:** `test/skills/runner-contract.bash:201-216`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers check_report_stamp, the only reader of stamps in the repo's consumers. Does not establish that a future reader ignores the line.
**Legibility-target:** for-orchestrator-synthesis

check_report_stamp reads the first line (`:266`: `"${old%%$'\n'*}" != "$REPORT_STAMP_FORMAT"`), `grep -E '^(skill|runner|fixture) '` (`:271-272`) and `grep '^harness '` (`:279`). An `arm` line matches none of these. check_report_stamp is also only called for `<fixture>.stamp`, never for a `.no-workflow.stamp` (`:259`).

**Evidence:** `test/skills/runner-contract.bash:257-282`

---

## Claim 28: commit 0f0912f1 body: "same prompt, tools, mode and isolation flags but without the skill's system prompt file and without fixture_base ... Its files carry a .no-workflow infix beside the skill arm's, which it never touches; an unknown arm is refused before any run."

**Location:** `0f0912f1` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour as it stands at HEAD (Claims 21, 24 and 25). Does not re-run the commit in isolation.
**Legibility-target:** for-orchestrator-synthesis

The described behaviour is present at HEAD, and bats tests 2-6 pass (paraphrased: no quote available because the claim is a summary of behaviour quoted in Claims 21, 24 and 25).

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:270-274`, `$X/bats-arm.out`

---

## Claim 29: commit f9aeebed body: "10 calls, 277,767 tokens, 1.69 USD. The skill arm still passes its eval 5/5."

**Location:** `f9aeebed` (commit message)
**Type:** Configuration (measured values)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers and the eval result. Does not establish that the eval is warning-free (it warns on the harness line since a4d677a8).
**Legibility-target:** for-orchestrator-synthesis

Same recomputation as Claim 9 (`$X/tok.out`), with the eval at `ok 1`..`ok 5` (`$X/ddeval.out`).

**Evidence:** `$X/tok.out`, `$X/ddeval.out`

---

## Claim 30: commit a4d677a8 body: Arms comment additions; reserved `.no-workflow` fixture refused; "skill_has_reports ignores no-workflow reports"; "test 6 asserts the refused value; the stub's header names what it parses; bare '! cmd' negations ... become run + status checks; two new cases"; "The committed stamps now warn (harness line changed); the warning does not fail, and the generator's argv and outputs for both arms are unchanged."

**Location:** `a4d677a8` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change, present at HEAD. Does not establish the review-row IDs (A1-A5, C1-C6), which belong to the review artifacts.
**Legibility-target:** for-orchestrator-synthesis

`git diff 0f0912f1 a4d677a8 -- test/generate-reports-arm.bats` adds `@test "a fixture named with the reserved .no-workflow infix is refused before any run"` (renamed "suffix" in 3147a00a) and `@test "skill_has_reports counts skill-arm reports, never no-workflow ones"`. `grep -nE '^\s*! ' test/generate-reports-arm.bats` finds nothing (rc=1). The eval warns on the harness line for all five skill-arm stamps and still passes.

**Evidence:** `test/generate-reports-arm.bats:183-218`, `test/skills/runner-contract.bash:147`, `$X/ddeval.out`

---

## Claim 31a: commit 3147a00a body: "the refusal says 'suffix' (matching ARM_SUFFIX), the stamp format-bump rule names the lines a checker reads, the research doc says only a generator code-line edit moves the harness hash"

**Location:** `3147a00a` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three listed edits against the diff f732ad6c..3147a00a and the harness-hash code. Does not establish the "C11 left as is" note.
**Legibility-target:** for-author

The first two items hold: `generate-reports.bash:424` reads `reserved arm suffix .no-workflow`, and `runner-contract.bash:201-202` reads "the lines check_report_stamp reads".

The third item is imprecise in two ways:
- The research doc's new text is "as for any edit to a generator code line" (research doc :40). It does not say "only".
- "Only a generator code-line edit moves the harness hash" is not true of the code. `_stamp_harness_hash` also hashes transcript.jq code lines and `declare -p RUNNER_ALLOWED_TOOLS` / `declare -f reset_runner_settings check_runner_settings` (`runner-contract.bash:192-197`). A trailing comment on a code line also moves it.

A precise version: "the research doc says a comment-only edit does not move the harness hash".

**Evidence:** `test/skills/runner-contract.bash:184-199`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:40`, `git diff f732ad6c 3147a00a`

---

## Claim 31b: commit 3147a00a body: "The pre-existing skill_has_reports/.failed gap is deferred and listed for the cycle."

**Location:** `3147a00a` (commit message)
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gap as the research doc describes it (Claim 18). Does not establish whether some narrower `.failed` gap exists that the author had in mind.
**Legibility-target:** for-author

The "gap" this names is the one at research doc :168, which the probe refutes: a failed run leaves an empty `<fixture>.report.md`, so `skill_has_reports` is true and the eval fails on `.failed`. Details are in Claim 18 and `$X/probe-failed.out`.

**Evidence:** `$X/probe-failed.out`, `test/skills/generate-reports.bash:336`, `test/skills/generate-reports.bash:348`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:168`): a failed regeneration still writes an empty `<fixture>.report.md` (generate-reports.bash:336, :348), so skill_has_reports is true and the eval fails on `.failed`. The run is not reported as NOT RUN, and there was nothing for the no-workflow reports to mask. Drop the item, or restate it for the narrow abort-before-claude case.
- **Claim 31b** (`3147a00a` commit body): the "skill_has_reports/.failed gap" carried to the cycle is the same refuted premise.

### Stale
- **Claim 5b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:66`): "can only be made true by a baseline-only skill" predates a4d677a8. skill_has_reports now skips `*.no-workflow.report.md` outright.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-75`): FP-097 comes from the second grep, not the first. The first also returns FP-180.
- **Claim 10b** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:99`): the negatives cost about the same, not the same (dd4 0.033 vs 0.036, dd5 0.021 vs 0.018 USD).
- **Claim 31a** (`3147a00a` commit body): the doc does not say "only". The harness hash also moves on transcript.jq or runner-settings code edits and on trailing comments.

### Unverifiable
- None. The residue on the real CLI rejecting a repeated `--system-prompt-file` (Claim 20) and on `--safe-mode` dropping memory (Claim 22) is named in those claims' Scope fields.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-report-rN.md, structured per the code-fact-check skill."

**Answered:**
- All nine brief items are checked. Item 1 is Claims 21-25 plus the bats run, item 2 Claims 24 and 27, item 3 Claim 26, item 4 Claims 19-20, item 5 Claims 9-10, item 6 Claims 11-17, item 7 Claims 2-3, item 8 Claims 6-7, and item 9 Claims 28-31.
- The code, tests, stamps and every measured number and citation in the research doc check out.
- The two Incorrect verdicts are both the same premise in the research doc's "found in review" bullet and the 3147a00a commit body. The code and tests are unaffected.

**Out of scope:** docs/reviews/* (this loop's own artifacts). Quality of the per-cluster judgments beyond whether the citations say what is claimed. Hostile-author scenarios (S1).

**Escalate:** Claim 18 / 31b. A cycle item filed from research doc :168 would chase a gap the code does not have. The author should drop or narrow that bullet before merge. This is a docs-only change, and no code changes.

**Questions/Decisions:** none.
