# Code Fact-Check Report

**Commit:** f732ad6c
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm`, branch `feat/no-workflow-baseline-arm`)
**Scope:** partial range `f9aeebed..f732ad6c` (pass 2, the fixes for pass-1 findings): `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, `test/generate-reports-arm.bats`, `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, commit messages a4d677a8 and f732ad6c. Run data under `test/skills/divergent-design/output/` and the rest of the branch (`9c29f339..f9aeebed`) used as evidence only. The review artifacts committed in f5011719 are not claim sources.
**Checked:** 2026-12-15
**Total claims checked:** 26
**Summary:** 25 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read before checking. No claim matches a logged pattern; there are no Incorrect verdicts, so the log is not updated.

Execution provenance. All commands ran under `timeout`, in the foreground, and finished before this report; no process started for this review is still running. Captured output lives under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-2/fc/` (written `FC/` below):

- E1 `timeout 300 bats test/generate-reports-arm.bats`, cwd the worktree, 2026-12-15T00:57:32Z, exit 0, 8/8 ok → `FC/arm-bats.txt`.
- E2 mutation probe: six one-line mutants of the generator and `runner-contract.bash`, each run under `timeout 120 bats test/generate-reports-arm.bats` in a scratch copy `FC/mut.*/r`, 2026-12-15T00:57Z, every mutant exit 1 → `FC/mut.*/m1..m6-*.txt`. Killed by: m1 (infix guard disabled) test 7; m2 (`skill_has_reports` skip removed) test 8; m3 (refusal drops the value) test 6; m4 (`--system-prompt-file` in both arms) tests 2, 3; m5 (`arm` line on every stamp) tests 1, 4; m6 (`fixture_base` in both arms) test 2.
- E3 errexit probe: a two-test bats file in `FC/bang.*`, `timeout 60 bats t.bats`, 2026-12-15T00:58:06Z, exit 1 (the intended split) → `FC/bang.*/out.txt`. Bats 1.8.2, GNU bash 5.2.15.
- E4 `timeout 300 bats test/skills/divergent-design-eval.bats`, cwd the worktree, 2026-12-15T00:58:44Z, exit 0, 5/5 ok, 5 harness warnings → `FC/dd-eval-bats.txt`.
- E5 harness hash at f9aeebed: the three harness files from `git show f9aeebed:...` into `FC/old.*/sk`, then `_stamp_harness_hash` printed `03fe0500…f29086`; at f732ad6c it prints `3cb4b7bf…f57b1b`, 2026-12-15T00:59Z, exit 0 (stdout recorded in this report: the two hashes).
- E6 infix-guard probe in inline mode: a scratch `demo` skill in `FC/infix.*`, a stub claude, 2026-12-15T01:00Z → `FC/infix.*/out.txt`.

---

## Claim 1: "Transcript runs are judged by the exit code and the stream's result event (`is_error`), never by the exit code alone."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit-code and result-event failure paths in `generate_one`; does not establish the transcript-module checks (`transcript_failures`), which also void a run and which the sentence does not mention.

A non-zero exit fails the run, and only a zero exit goes on to the result-event check:

```bash
# test/skills/generate-reports.bash:337-358
  local failure=""
  [ "$rc" -eq 0 ] || failure="claude exited $rc"
  if [ "$FIXTURE_TRANSCRIPT" = 1 ]; then
    ...
    if [ -z "$failure" ]; then
      ...
        | if . == null then "none" elif .is_error == true then "error" else "ok" end' \
      ...
        error) failure="the result event is an error" ;;
        *) failure="no result event in the stream" ;;
```

(excerpt ends :358; enclosing `generate_one` continues to :407 — read; :361-390 add the transcript checks.)

**Evidence:** `test/skills/generate-reports.bash:330-397`

---

## Claim 2: "The skill arm's argv, file names and stamp format are unchanged; its stamps' informational `harness` line does change, as for any generator edit, which only warns (a stamp's `runner` line gates freshness, so `test/skills/divergent-design/runner.bash` is not edited)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:17`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the skill arm's argv, file names, stamp format, the harness-line change and its warning-only effect, and the untouched runner; does not establish that every generator edit changes the harness line (a comment-only edit does not).

The argv, names and format hold. The branch diff of the generator (`git diff 9c29f339 HEAD`, non-comment lines; paraphrased — no quote available because the diff spans six hunks) only wraps `--system-prompt-file` in `if [ "$REPORT_ARM" = skill ]`, builds paths from `out_stem` with an empty `ARM_SUFFIX` for the skill arm (`test/skills/generate-reports.bash:138`, `skill) ARM_SUFFIX="" ;;`), and adds the `arm` line only off the skill arm (`:239`, `[ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"`). `REPORT_STAMP_FORMAT="format 2"` (`test/skills/runner-contract.bash:204`) is unchanged. `git diff --stat 9c29f339 HEAD -- test/skills/divergent-design/runner.bash` is empty.

The harness line did change (E5: all ten committed stamps carry `03fe0500…`, which is the hash at f9aeebed; HEAD's is `3cb4b7bf…`), and it only warns (E4: exit 0, five `# WARNING: ... the shared harness ... changed since generation; not a failure`).

The imprecise part is "as for any generator edit". The hash drops comment and blank lines:

```bash
# test/skills/runner-contract.bash:194
      if [ -f "$f" ]; then grep -vE '^[[:space:]]*(#|$)' "$f" || true; else echo absent; fi
```

So only an edit to a code line changes it. Precise version: "as for any edit to a generator code line".

**Evidence:** `test/skills/generate-reports.bash:136-144`, `:218-239`, `:270-274`, `test/skills/runner-contract.bash:189-204`, `:256-281`, `FC/dd-eval-bats.txt`, E5

---

## Claim 3: "a table of the three rejected options: Redis and SQS pruned on the planted constraints, the cron on its delay (r:5-9)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the dd1 baseline report's table rows and their stated reasons; does not establish whether the reasons are sound.

```
# test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:5-9
| Option | What rules it out |
| **Redis + Sidekiq-style** | You'd need a new vendor, and procurement takes about two quarters. It also can't share a transaction with Postgres, ...
| **SQS + Lambda** | Same two problems, and worse: you have no AWS account, ...
| **Keep the cron** | The five-minute delay is the main customer complaint. ...
```

(Rows truncated at the ellipses; the whole report, :1-35, was read.)

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md:1-35`

---

## Claim 4: "Moment out at 74 KB (r:7) against a 22 KB remainder (r:3)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two cited lines of the dd2 baseline report; does not establish the figures' real-world accuracy.

`tc-dd2-...no-workflow.report.md:3`: "so the date library gets **about 22 KB at most**"; `:7`: "| Moment + moment-timezone | **74 KB** (your own measurement) | Out."

**Evidence:** `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:1-33`

---

## Claim 5: "the recommendation in its first line and a table giving each option's verdict and reason, on 3/3 ... A "when to revisit" section appeared on 2/3 (dd1 r:31-33, dd2 r:30-33); dd3 has none and instead names its main risk and a fallback (dd3 r:12-19)."

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three decision fixtures' baseline reports (dd1-dd3) read in full; does not establish anything about the skill arm's reports beyond the unchanged sentence.

Line 1 of each states the recommendation ("**Use the Postgres-backed queue...**", "# Pick date-fns, ...", "# Recommendation: build Server-Sent Events, ..."). Tables: dd1 `:5-9` (three rejected options only, as the doc now says), dd2 `:5-10`, dd3 `:5-10`. "## When to revisit" is dd1 `:31`; "## When to reconsider" is dd2 `:30`. The dd3 report (`:1-30`) has no such heading; `:12` is "## The main risk with SSE" and `:18` is "3. **Fall back on the client.** ... switch to polling a `/counts` endpoint every 4s."

**Evidence:** the three `*.no-workflow.report.md` for dd1-dd3 under `test/skills/divergent-design/output/`, each read whole

---

## Claim 6: "used none of DD's assumption labels (the skill arm marked an assumed latency target, dd1 r:104), though it did flag its own unmeasured size figures (dd2 r:12)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the presence of DD's labels in the three decision baseline reports and the cited lines; does not establish that DD has no other assumption marker besides `[assumed]` and `ASSUMED`.

DD's label: `workflows/divergent-design.md:493` "- **[assumed]** — believed true but not yet verified". `rg -i 'assum'` over the no-workflow reports finds nothing (paraphrased — no quote available because the claim covers absence of matches). Skill arm: `tc-dd1-...report.md:104` "H3 (hard) Latency. ASSUMED target (not stated by user, tentative pick)". Baseline dd2 `:12`: "These sizes are typical published figures, not numbers from your build."

**Evidence:** `workflows/divergent-design.md:493`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:104`, `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md:12`

---

## Claim 7: "(recommendation first, a per-option verdict table) on 3/3 decisions with no template, with revisit conditions on 2/3 ... re-run the skill arm after it (the no-workflow arm's inputs do not change with a workflow edit; a second baseline run would only sample variance)"

**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:138`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts (as in Claim 5) and that `workflows/divergent-design.md` reaches only the skill arm; does not establish that model or CLI drift between runs would leave the baseline's output stable.

The workflow file reaches a run only through `fixture_base`, which the baseline skips:

```bash
# test/skills/generate-reports.bash:309-311
      if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then
        fixture_base "$temp_dir" "$fixture_path"
      fi
```

`test/skills/divergent-design/runner.bash:17-20` is the only place `workflows/divergent-design.md` is copied (`cp "$REPO_ROOT/workflows/divergent-design.md" "$1/workflows/"`). Mutant m6 (E2) confirms the test guards this.

**Evidence:** `test/skills/generate-reports.bash:299-326`, `test/skills/divergent-design/runner.bash:1-24`, E2

---

## Claim 8: "Runs in a copy of the repo layout under a temp dir, against a claude stub that parses the argv the generator passes for this suite's runner the way the real CLI does and refuses anything else, so no report is written into test/skills/*/output/."

**Location:** `test/generate-reports-arm.bats:8-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the temp-dir layout, the stub's refusal of unlisted flags and positionals, and the output location; does not establish that the real CLI parses each listed flag with the same arity (not checkable here).

`setup()` copies the generator into `$TEST_TMPDIR/test/skills/` (`:18-20`), so `OUTPUT_DIR` is `$TEST_TMPDIR/test/skills/demo/output` (`:93`). The stub's fallthrough: `:59-60` "`-*) echo \"error: unknown option '$1'\" >&2; exit 2 ;;`" and "`*) echo \"error: unexpected argument '$1'\" >&2; exit 2 ;;`".

**Evidence:** `test/generate-reports-arm.bats:13-98`

---

## Claim 9: "A strict stub: every flag the generator passes for this suite's runner (no web grant, no deny-record flags), with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare ... or a stray positional argument exits 2"

**Location:** `test/generate-reports-arm.bats:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stub's case arms against the argv `generate_one` builds for the demo runner (`FIXTURE_TOOLS=Read,Grep,Glob`, tree, transcript, no `FIXTURE_BASH`); does not establish behavior under `CLAUDE_FLAGS`, which `setup()` unsets.

Generator argv for this runner (`test/skills/generate-reports.bash:270-290`): `-p`, `--system-prompt-file` (skill arm), `--strict-mcp-config --restricted --safe-mode`, `--output-format stream-json --verbose`, `--tools`; `--allowedTools` is added only `if [ -n "$WEB_GRANT" ]` and `DENY_RECORD_FLAGS` only under deny-record, neither true here. The stub accepts exactly those (`:41-57`) plus `--model` (passed only when `CLAUDE_MODEL` is set; unset at `:21`), and refuses a repeat: `:46` "`[ \"$sysprompt\" -eq 1 ] || { echo \"error: $1 given twice\" >&2; exit 2; }`".

**Evidence:** `test/generate-reports-arm.bats:32-71`, `test/skills/generate-reports.bash:202-210`, `:270-290`

---

## Claim 10: "A bare "! cmd" is exempt from errexit, so negations use run."

**Location:** `test/generate-reports-arm.bats:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a non-final `! cmd` in a bats test under Bats 1.8.2 / bash 5.2; does not establish behavior on other bats versions (newer bats documents the same pitfall).

E3: a test whose body is `! true` then `true` reported `ok 1`, so the negation of a succeeding command did not fail it; the `run true` + `[ "$status" -eq 1 ]` test reported `not ok 2`. No bare `! cmd` remains in the file (`[ ! -d ... ]` at `:192` and `:180` are test expressions; `:214` uses `if ...; then ... return 1; fi`).

**Evidence:** `FC/bang.*/out.txt` (cwd `FC/bang.*`, `timeout 60 bats t.bats`, exit 1, 2026-12-15T00:58:06Z), `test/generate-reports-arm.bats:105-218`

---

## Claim 11: Test 6 "an unknown REPORT_ARM is refused before any run, naming the value" asserts the value

**Location:** `test/generate-reports-arm.bats:183-194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three listed values and the `%q` form the generator prints; does not establish refusal of values outside the loop.

```bash
# test/generate-reports-arm.bats:189-190
    [[ "$output" == *"REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$arm")"* ]] \
      || { echo "value not named for '$arm': $output"; return 1; }
```

The generator prints the same form (`test/skills/generate-reports.bash:141`, `got $(printf '%q' "$REPORT_ARM")`). E1 passes; mutant m3 (value dropped) fails test 6 (E2).

**Evidence:** `FC/arm-bats.txt`, `FC/mut.*/m3-arm-value-not-named.txt`

---

## Claim 12: Test 7 "a fixture named with the reserved .no-workflow infix is refused before any run"

**Location:** `test/generate-reports-arm.bats:196-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both arms in tree mode with no prefix: exit 1, the named fixture, and no stub call; does not establish that the output directory stays absent (the generator creates it at `:212`, before the loop, and the test does not check it).

The test asserts `[ "$status" -eq 1 ]`, the message `"reserved arm infix .no-workflow: tc-1-thing.no-workflow"`, and `[ -z "$(ls "$CALLS")" ]` for `skill` and `no-workflow`. Mutant m1 (guard disabled) fails it (E2).

**Evidence:** `FC/arm-bats.txt`, `FC/mut.*/m1-no-infix-guard.txt`

---

## Claim 13: Test 8 "skill_has_reports counts skill-arm reports, never no-workflow ones"

**Location:** `test/generate-reports-arm.bats:208-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an output dir holding only a no-workflow report (false) and then both (true); does not establish a dir holding a skill-arm report whose name itself contains `.no-workflow.` (refused upstream by the infix guard).

```bash
# test/generate-reports-arm.bats:214-217
  if skill_has_reports "$sk" demo; then echo "counted a no-workflow report"; return 1; fi
  run bash "$GEN" demo
  [ "$status" -eq 0 ]
  skill_has_reports "$sk" demo
```

Mutant m2 (skip removed) fails it (E2).

**Evidence:** `FC/arm-bats.txt`, `FC/mut.*/m2-no-skip.txt`

---

## Claim 14: "--safe-mode still drops the user's skills, plugins and memory, while the CLI's built-in plugins and bundled skills stay listed"

**Location:** `test/skills/generate-reports.bash:99-102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers skills and plugins as listed in the init events of the committed divergent-design transcripts; does not establish that memory files were dropped (the init event does not show memory, so that part rests on the CLI flag's documented behavior).

Every committed transcript (both arms, five fixtures) has the same init: `"plugins"` sources are all `@builtin` (`cc-plugin-agents-md@builtin`, `cc-plugin-telemetry@builtin`, `cc-plugin-privacy@builtin`, `cc-plugin-plugin-authoring@builtin`, `cc-plugin-verbs@builtin`), and `"skills"` lists bundled names (`deep-research`, `design`, `dataviz`, `code-review`, `simplify`, `loop`, ...). None of the skills in the reviewer's `~/.claude/skills/` whose names are not also bundled names (e.g. `divergent-design`, `code-fact-check`, `pr-prep`) appears (paraphrased — no quote available because the claim covers absence across ten JSONL init events).

**Evidence:** `test/skills/divergent-design/output/*.transcript.jsonl` (init events, line 1 of each)

---

## Claim 15: "none invocable because no runner may offer the Skill tool"

**Location:** `test/skills/generate-reports.bash:102`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the runner allowlist and the observed tool set; does not establish that a slash command typed into a fixture's text could not trigger a listed skill (no fixture does this).

```bash
# test/skills/runner-contract.bash:16
RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)
```

`check_runner_settings` refuses any other name (`:81-92`), and sub-agents inherit `--tools` (`:12-15`). Every divergent-design init event has `"tools":["Glob","Grep","Read"]`; the no-workflow transcripts' only tool calls are one `Glob` and one `Grep`.

**Evidence:** `test/skills/runner-contract.bash:10-16`, `:72-104`, `test/skills/divergent-design/output/*.transcript.jsonl`

---

## Claim 16: "So neither the skill's SKILL.md nor the files fixture_base copies reach the model."

**Location:** `test/skills/generate-reports.bash:103-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the system-prompt flag and the temp repo's contents; does not establish anything about skill text inside a runner's `fixture_prompt` (Claim 17).

`:271-273` adds `--system-prompt-file` only `if [ "$REPORT_ARM" = skill ]`; `:309` skips `fixture_base` likewise. Test 2 asserts no `SYSPROMPT:` record, `FILES: ` empty and no workflow text; mutants m4 and m6 fail it (E2).

**Evidence:** `test/skills/generate-reports.bash:270-326`, `FC/mut.*/m4-sysprompt-in-nw.txt`, `FC/mut.*/m6-base-in-nw.txt`

---

## Claim 17: "It is a clean baseline only for a runner whose fixture_prompt carries no skill text (divergent-design's is neutral; a critic runner that names its method is not)."

**Location:** `test/skills/generate-reports.bash:104-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every committed `runner.bash`'s `fixture_prompt`; does not establish how much a method name in the prompt changes the baseline.

The prompt goes to stdin in both arms (`:268`, `:299`). Divergent-design's names no skill or method (`test/skills/divergent-design/runner.bash:23`: "Handle the request below. This is a non-interactive run: ..."). Critic runners name theirs, e.g. `test/skills/cowen-critique/runner.bash` "Give me a Cowen-style critique of the following draft", and `ai-personas-critique` says "using your skill" and inlines the persona catalog.

**Evidence:** `test/skills/*/runner.bash` (`fixture_prompt` bodies)

---

## Claim 18: "no eval suite grades them, and skill_has_reports does not count them"

**Location:** `test/skills/generate-reports.bash:112-113`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `skill_has_reports` and every caller of the stamp/report checks; does not establish that a future suite will not name a `.no-workflow` fixture.

`skill_has_reports` skips them (`test/skills/runner-contract.bash:147`, `[[ "$f" == *.no-workflow.report.md ]] && continue`). The graders (`test/skills/eval-helpers.bash:58-69`, `test/skills/helpers.bash:39-51`) take fixture names from the suites; `rg -n 'no-workflow'` outside output and docs finds no suite naming one (paraphrased — no quote available because the claim covers absence of matches). Test 8 and mutant m2 exercise the skip.

**Evidence:** `test/skills/runner-contract.bash:137-151`, `test/skills/eval-helpers.bash:42-69`, `test/skills/helpers.bash:12-51`, `scripts/run-tests.sh:395-429`, `FC/arm-bats.txt`

---

## Claim 19: "Its stamp is the skill arm's (the skill line kept for pairing, though this arm does not read the skill) plus an "arm no-workflow" line."

**Location:** `test/skills/generate-reports.bash:113-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stamp's content; does not establish any reader that uses the skill line for pairing (none exists in the repo).

```bash
# test/skills/generate-reports.bash:238-239
  stamp="$(report_stamp "$SCRIPT_DIR" "$SKILL" "$fixture_name")"
  [ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"
```

Test 4 diffs the two stamps minus the last line (`test/generate-reports-arm.bats:164-166`); mutant m5 fails tests 1 and 4.

**Evidence:** `test/skills/generate-reports.bash:228-243`, `FC/mut.*/m5-arm-line-on-skill.txt`

---

## Claim 20: "A fixture whose name ends in .no-workflow is refused, so the two arms' files cannot share a name." (and the guard's comment, "such a fixture's skill-arm files would be another fixture's no-workflow files")

**Location:** `test/skills/generate-reports.bash:116-118`, `:421-426`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fixtures of the mode's type that pass the prefix filter, in tree and inline mode, with and without a prefix; does not establish refusal of a `.no-workflow` entry of the other type (a directory in inline/repo mode, a file in tree mode), which is skipped silently instead — harmless, since a skipped entry never writes files.

```bash
# test/skills/generate-reports.bash:418-426
  if [ -n "$FIXTURE_PREFIX" ]; then
    [[ "$(basename "$f")" == ${FIXTURE_PREFIX}* ]] || continue
  fi
  ...
  if [[ "$(basename "$f")" == *.no-workflow ]]; then
    echo "Error: fixture name ends in the reserved arm infix .no-workflow: $(basename "$f")" >&2
    exit 1
  fi
```

(excerpt elides the comment at :421-422; loop ends :428 — read.) A collision needs fixture B named `A.no-workflow`; any prefix that matches A also matches B, so B is always refused when A would run. E6: inline mode with `a.txt` and `a.txt.no-workflow` exits 1 naming `a.txt.no-workflow` both without a prefix and with prefix `a.txt`; with the file removed and a directory `z.no-workflow` present, the run proceeds (one call, `a.txt.no-workflow.report.md` written). The refusal comes before any `generate_one` call (`:439-441`), though after `mkdir -p "$OUTPUT_DIR"` (`:212`).

**Evidence:** `test/skills/generate-reports.bash:409-441`, `FC/infix.*/out.txt`, `FC/arm-bats.txt`

---

## Claim 21: "skill_has_reports <skills_test_dir> <skill>: true when the skill's output directory holds at least one generated <fixture>.report.md of the skill arm (a no-workflow arm's <fixture>.no-workflow.report.md does not count: no suite grades it ...)"

**Location:** `test/skills/runner-contract.bash:137-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function body and test 8; does not establish anything new about run-tests.sh beyond its single call site.

```bash
# test/skills/runner-contract.bash:144-151
skill_has_reports() {
  local f
  for f in "$1/$2/output/"*.report.md; do
    [[ "$f" == *.no-workflow.report.md ]] && continue
    [ -f "$f" ] && return 0
  done
  return 1
}
```

**Evidence:** `test/skills/runner-contract.bash:137-151`, `FC/arm-bats.txt`, `FC/mut.*/m2-no-skip.txt`

---

## Claim 22: "A no-workflow arm's stamp ... adds one last line, "arm no-workflow": not an input and never compared, so the format line stays the same and skill-arm stamps are unaffected."

**Location:** `test/skills/runner-contract.bash:213-215`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `check_report_stamp` and every stamp reader found by `rg -n 'stamp' test/ scripts/`; does not establish what a future reader would do with the line.

`check_report_stamp` compares only the first line, the three input lines and the harness line:

```bash
# test/skills/runner-contract.bash:270-271
  changed="$(diff <(grep -E '^(skill|runner|fixture) ' <<< "$now") \
    <(grep -E '^(skill|runner|fixture) ' <<< "$old") \
```

(excerpt ends :271; enclosing `check_report_stamp` continues to :281 — read; :278 compares `^harness `.) Its only callers are `eval-helpers.bash:69` and `helpers.bash:51`, with suite-named fixtures. The other `stamp` hits under `test/` and `scripts/` are unrelated (timestamps, build-loop stamps) (paraphrased — no quote available because the claim covers many unrelated grep hits). Skill-arm stamps carry no `arm` line (`generate-reports.bash:239`; test 1).

**Evidence:** `test/skills/runner-contract.bash:201-281`, `test/skills/eval-helpers.bash:58-69`, `test/skills/helpers.bash:39-51`

---

## Claim 23: a4d677a8 body bullets: Arms comment additions, the infix refusal, `skill_has_reports` ignoring no-workflow reports, the stamp comment, test 6 asserting the value, the stub header, "bare "! cmd" negations (exempt from errexit) become run + status checks; two new cases", and the research-doc corrections

**Location:** commit a4d677a8 (message body, bullets 1-4)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each bullet against the commit's diff (`git show a4d677a8`); does not re-judge the pass-1 findings' severity.

Each bullet maps to a hunk in the shared diff and is checked in Claims 1-22: the three `! grep` lines became `run grep` + `[ "$status" -eq 1 ]` (`test/generate-reports-arm.bats:115-116`, `:130-133`); the two new tests are `:196-218`.

**Evidence:** `git show a4d677a8`, Claims 1-22

---

## Claim 24: "the generator's argv and outputs for both arms are unchanged"

**Location:** commit a4d677a8 (message body, paragraph 2)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every committed fixture; does not establish the outcome for a fixture named `*.no-workflow`, which is now refused (none exists).

The commit's only non-comment change to the generator is the infix guard (`git diff f9aeebed f732ad6c -- test/skills/generate-reports.bash`, non-comment lines: the four lines at `:423-426`). `ls test/skills/*/fixtures/ | rg no-workflow` is empty (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `test/skills/generate-reports.bash:418-428`

---

## Claim 25: "The committed stamps now warn (harness line changed); the warning does not fail"

**Location:** commit a4d677a8 (message body, paragraph 2)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five skill-arm stamps the eval suite checks; does not establish a warning for the five no-workflow stamps, which carry the same stale harness hash but which no suite reads.

E5: the committed stamps' harness line (`03fe0500…`, all ten) equals the hash at f9aeebed and differs from HEAD's (`3cb4b7bf…`), so a4d677a8's guard lines changed it. E4: `divergent-design-eval.bats` exits 0 with 5 `ok` and 5 harness warnings.

**Evidence:** `FC/dd-eval-bats.txt` (cwd the worktree, `timeout 300 bats test/skills/divergent-design-eval.bats`, exit 0, 2026-12-15T00:58:44Z), E5, `test/skills/runner-contract.bash:278-280`

---

## Claim 26: a4d677a8 "C7 (%q quoting) left as is, matching the CLAUDE_FLAGS precedent", and f732ad6c "mark pass-1 rows fixed in a4d677a8"

**Location:** commits a4d677a8 (Notes line) and f732ad6c (subject)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the precedent and that the rows marked Fixed match changes in a4d677a8; does not re-review whether each pass-1 finding is fully closed beyond Claims 1-25.

Precedent: `test/skills/generate-reports.bash:184` "`(got: $(printf '%q' \"$CLAUDE_FLAGS\"))`". f732ad6c's diff sets A1-A5 and C1-C6 to "Fixed a4d677a8" and C7 to "Won't-Fix (matches the CLAUDE_FLAGS `%q` precedent; ...)"; each fix is present (A1/C5/C6: Claims 2-7; A2: Claim 11; A3/A4: Claims 14-17; A5: Claims 8-9; C1: Claims 18, 21; C2/C3: Claims 19, 22; C4: Claim 20).

**Evidence:** `git show f732ad6c`, `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md:17-37`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:17`): "as for any generator edit" — the harness hash drops comment and blank lines, so only an edit to a code line changes it; say "as for any edit to a generator code line".

### Unverifiable
(none)

Notes that are not findings (scope residue a reader might assume is covered):
- Claim 20: a `.no-workflow` entry of the wrong type for the mode (a directory in inline/repo mode) is skipped silently, not refused. It never writes files, so the no-shared-name guarantee holds.
- Claim 25: the five no-workflow stamps also carry the old harness hash, but nothing reads them, so only the skill-arm stamps warn.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-report.md, structured per the code-fact-check skill."

**Answered:** Yes. Every claim the brief listed (items 1-5) has a verdict: 25 Verified and 1 Mostly accurate (the research doc's "as for any generator edit"). Both bats suites pass, and all six mutants of the new code are killed by the suite.

**Out of scope:** commits and files outside `f9aeebed..f732ad6c`, apart from their use as evidence; the review artifacts committed in f5011719; whether the research doc's conclusions are sound, as opposed to whether its citations match the reports.

**Escalate:** none.
