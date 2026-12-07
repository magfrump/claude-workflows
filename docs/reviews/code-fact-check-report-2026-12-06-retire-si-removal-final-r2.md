Commit: 30aa4603

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-06-retire-self-improvement-removal)
**Scope:** branch chore/retire-self-improvement, full range d077d614...30aa4603 (final confirming pass, replicate r2 of k=3)
**Checked:** 2026-12-06
**Total claims checked:** 39
**Summary:** 33 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern. The closest class is "a specific name or count asserted without running it": every count and command in this branch's prose was re-run (claims 10, 13, 14, 29).

Execution provenance: all executed commands ran with cwd `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal` unless noted, between 2026-12-06T12:56 and 13:09 -08:00. Captured output is under `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review2/fc-r2/` (abbreviated `$FC/` below). Nothing in the repo was modified except this report.

---

## Claim 1: "Suppressed because some sourced paths are relative to the script's own dir, while shellcheck resolves them from where it runs (devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, committed probes under docs/reviews/), and one probe sources a path built at run time."

**Location:** `.shellcheckrc:7-10`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named causes of SC1091 notes; does not establish that they are the only causes. Two test suites outside docs/reviews/ also source variable-built paths that shellcheck cannot follow even with `-P SCRIPTDIR`.
**Legibility-target:** for-author

Run 1, `xargs -0 shellcheck --norc -x -f gcc -i SC1091` over the tracked `.sh/.bash/.bats` files (archive excluded). Exit 123, 55 notes. Among them:
`devcontainer-config/cc-push.sh:214:8: note: Not following: cc-gitdir.sh: openBinaryFile: does not exist` and eleven `docs/reviews/execution-logs/*` probes, e.g. `acr-299727c-probes.sh:13:8: note: Not following: ../../../test/skills/eval-helpers.bash`.

Run 2 adds `-P SCRIPTDIR`. Exit 123, and only three notes remain:
```
docs/reviews/execution-logs/q058-648124c/esc.sh:18:48: note: Not following: ./fns.sh
test/cc-isolated-functions.bats:19:10: note: Not following: ./cc-isolated.sh
test/generate-reports.bats:452:14: note: Not following: ./runner.bash
```
So the mechanism (resolution from cwd rather than from the script's dir) holds for cc-push and the probes. The "one probe" is `esc.sh`: `docs/reviews/execution-logs/q058-648124c/esc.sh:18` `( PATH="$W/stub:$PATH"; set -euo pipefail; . "$W/fns.sh"; agent_gate "WHAT" )`. Two suites also source run-time paths that the comment does not mention: `test/cc-isolated-functions.bats:19` `source "$CONFIG_SRC/cc-isolated.sh"` and `test/generate-reports.bats:452` `source "$skill_dir/runner.bash"`. Precise version: "...and a probe and two suites source paths built at run time." The health check passes `-e SC1091` explicitly anyway (`scripts/health-check.sh:529` `if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then`).

Commands: as above, run at 12:56:49 and 12:57:30; outputs `$FC/sc1091-default.txt`, `$FC/sc1091-scriptdir.txt`.

**Evidence:** `.shellcheckrc:7-10`, `devcontainer-config/cc-push.sh:213-214`, `docs/reviews/execution-logs/q058-648124c/esc.sh:18`, `test/cc-isolated-functions.bats:19`, `test/generate-reports.bats:452`, `scripts/health-check.sh:529`, `$FC/sc1091-default.txt`, `$FC/sc1091-scriptdir.txt`

---

## Claim 2: "A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`)"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers headless `claude -p` callers under scripts/, hooks/, test/, devcontainer-config/ and profiles/, where these two are the only ones. Does not cover the `runs/review-arms/` host experiment harnesses, which also call `claude -p`.
**Legibility-target:** for-author

A `git grep` for `claude` invocations across `.sh/.py/.bash/.js/.ts` files, excluding archive/ and docs/reviews/, finds `scripts/lite-review.py:170` `"claude", "-p",` and `test/skills/generate-reports.bash:286` `| claude "${claude_args[@]}"` (the `-p` comes from `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"` at :227). The other hits are interactive or `--version` calls: `devcontainer-config/cc-isolated.sh:1007`, `profiles/interview/*`.

Three kept host harnesses also run headless `claude`. `runs/review-arms/e5-cc-builtin/run-host.sh:50` `--bare -p "/code-review main" \`, `runs/review-arms/e7-fable-3x/run-host.sh:144` `"${BARE_FLAG[@]}" -p "/code-review main" \` and `runs/review-arms/e7-fable-3x/debug-auth-host.sh:40`. e5 passes `--bare` on purpose under API-key billing (`run-host.sh:12` `# Prereqs: docker; ANTHROPIC_API_KEY exported`). These are dated experiment records, last touched 2026-11-26, so the parenthesis is right for the live tree. A reader who takes it as a complete list would miss them.

**Evidence:** `CLAUDE.md:10`, `scripts/lite-review.py:165-178`, `test/skills/generate-reports.bash:226-283`, `runs/review-arms/e5-cc-builtin/run-host.sh:9-12,50`, `runs/review-arms/e7-fable-3x/run-host.sh:95,144`

---

## Claim 3: "`--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both named callers sit on the rungs as described, and that the Bash/`--disallowedTools` rung matches generate-reports' deny-record mode. Does not establish the CLI's live behaviour for `--add-dir` writability (no live `claude` call was made).
**Legibility-target:** for-author

The no-tools rung matches lite-review. `scripts/lite-review.py:174` `"--tools", "",`, and `:178` `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery` inside `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` (:167).

The read-only rung matches generate-reports. The runner allowlist is `test/skills/runner-contract.bash:16` `RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)`. Bash is allowed only under deny-record, and only with `test/skills/generate-reports.bash:131` `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)`. The run happens in `temp_dir=$(mktemp -d)` (:249).

Neither caller writes, so the acceptEdits rung is prescriptive and has no current instance. `--add-dir` in `claude --help` (`$FC/claude-help.txt`) reads `More directories Claude can access`, which agrees with "treated as writable".

**Evidence:** `scripts/lite-review.py:165-178`, `test/skills/runner-contract.bash:16-22`, `test/skills/generate-reports.bash:125-131,227-249`

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does; `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with generate-reports' recorded observation and with the installed CLI's own help text (v2.1.337). Does not establish connector behaviour under a live subscription call, which needs a live run.
**Legibility-target:** for-author

The generator's comments match the clause. `test/skills/generate-reports.bash:79-82` `--strict-mcp-config no account MCP connectors (Claude Docs create/update/ delete leaked into every run without it, even under --tools "";`, and :75-78 `--restricted ... user and project settings files (and so the user's hooks) are ignored` / `--safe-mode no memory files, user skills, plugins, hooks or custom agents`. The argv carries all three: `:227-228` `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)`.

The CLI's help agrees. `--restricted` "...ignores user, project and local settings files ... add --strict-mcp-config to skip MCP servers too", and `--safe-mode` "Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, ...) disabled".

Command: `timeout 20 claude --help` (local, no network), cwd `$FC`, exit 0, 2026-12-06T12:56:12-08:00; output `$FC/claude-help.txt`. `claude --version` printed `2.1.337 (Claude Code)`.

**Evidence:** `test/skills/generate-reports.bash:72-88,226-227`, `$FC/claude-help.txt`

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both callers' success checks. Does not cover the runs/ harnesses (see Claim 2).
**Legibility-target:** for-author

lite-review reads both fields: `scripts/lite-review.py:216` `if env.get("is_error") or env.get("subtype") != "success":`. It never tests `proc.returncode` for success, and uses it only in the not-JSON message at :184.

generate-reports asks for JSON only with `FIXTURE_TRANSCRIPT=1` (:231 `claude_args+=(--output-format stream-json --verbose)`). It then reads `is_error` and no `subtype` (:306 `| if . == null then "none" elif .is_error == true then "error" else "ok" end'`), and also fails on the exit code (:291 `[ "$rc" -eq 0 ] || failure="claude exited $rc"`). Both behaviours fit "plus subtype where it is read" and "never by its exit code alone".

**Evidence:** `scripts/lite-review.py:181-218`, `test/skills/generate-reports.bash:231,286-312`

---

## Claim 6a: Row 93's references: decisions 005, 008, 010, 012, 020; rows 24 and 57; Q-350's "Plus:" item; Q-423 [2] (retire, port two gaps later, size-cap waiver); the two research docs; "had not run since June 2026"; subtraction-checklist kept and marked

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every named record, row, Q-ID and path exists and says what the row attributes to it. "~10,600-line" is checked only as Q-423's own figure: the actual deletion is 10,764 lines (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

All five decision files exist (`005-validation-step-self-improvement.md`, `008-...`, `010-si-rewrite-three-phase.md`, `012-...`, `020-self-improvement-loop-dogfoods-repo-process.md`).

Row 24 has the helper clause: `docs/decisions/log.md` row 24 "built by a single `claude_headless_flags()` helper". Row 57 has `**The self-improvement loop (`scripts/self-improvement.sh`) will be resumed, not retired.**`.

Q-350's answer line at `docs/working/questions-archive.md:12762` reads `Plus: retire scripts/self-improvement.sh (roadmap Next 3)`. Q-423 at :12894 is `**Status:** ANSWERED` / `Q-423: [2]`. Its option [2] row reads `| **[2] Retire, then port the two gaps** | Same unit, plus two roadmap Ideas ... | As [1], plus two later briefs to review |`, and [1]'s cost cell says `This answer grants the size waiver`.

The dormancy date comes from `docs/working/research-2026-12-03-retire-self-improvement-research.md:317-318` `Neither has run since the loop went dormant (newest archived round report, timestamped 2026-06-23)`.

**Evidence:** `docs/decisions/log.md:116`, `docs/working/questions-archive.md:12762,12894-12920`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:310-320`

---

## Claim 6b: "research ... found two of its twenty jobs with no other home (an outcome check for merged changes, a subtraction pass)"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of uncovered jobs as the 2026-12-03 research states it. Does not re-derive the research's coverage table.
**Legibility-target:** for-author

The research counts rows, not use cases. `docs/working/research-2026-12-03-retire-self-improvement-research.md:311-314` `Of the twenty things it does (rows A to T), seventeen have a home ... Three rows (O, Q and S) describe two use cases that have none`. So three of the twenty jobs have no home, and together they form two use cases. Precise version: "found three of its twenty jobs, two use cases, with no other home". The Q-423 entry uses the same shorthand.

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:311-316`

---

## Claim 7: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement loop, and left Relevant paths then: the METRIC rows below no longer have a reader." / "...aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removal date and that no live script reads `duration_ms`/`total_tokens` or METRIC rows. Does not establish anything about readers outside this repo.
**Legibility-target:** for-author

Commit 9c392ac1 is dated `2026-12-06 12:36:49 -0800` and deletes the file. At HEAD, `git grep METRIC -- scripts hooks skills test` returns nothing. `duration_ms` appears only on the writer side, `hooks/log-usage-post.sh:34` `--arg duration_ms "$duration_ms" \`. At base, the METRIC rows were built inside the deleted library: `d077d614:scripts/lib/si-morning-summary.sh:1250` `# Emit METRIC rows for any non-null duration_ms / total_tokens`.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`, `hooks/log-usage-post.sh:25-38`

---

## Claim 8: "(`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06.)" plus the two "(removed 2026-12-06 with the loop)" notes

**Location:** `docs/thoughts/code-review-evaluation-state.md:31-32,183,385`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fix commit, its date, and that it touched the cited line. Does not re-verify the doc's other Gate 1h history.
**Legibility-target:** for-author

`git show -s a9fa0ba6` gives `a9fa0ba61 2026-07-30 16:47:05 -0700 feat(code-review): evidence-gate Confirmed Good, label clean runs, fix rubric selection`. Its diff removes `CR_RUBRIC_RED=$(count_rubric_red "$(ls -1 "$CR_ARCHIVE"/code-review-rubric*.md 2>/dev/null | head -1)")`, which `a9fa0ba6^:scripts/self-improvement.sh` held at line 1404, and adds `select_run_rubric()`.

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:385`, `a9fa0ba6:scripts/self-improvement.sh`

---

## Claim 9: "`git diff --stat --diff-filter=D d077d614...HEAD`: 33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:25-27`
**Type:** Configuration (arithmetic)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the total and each term. Does not re-verify the 2026-12-03 per-row line counts beyond their sum.
**Legibility-target:** for-orchestrator-synthesis

`git diff --shortstat --diff-filter=D d077d614...HEAD` gives `33 files changed, 10764 deletions(-)`. `python3 -c 'print(10627-146+266+17)'` gives `10764`. The 2026-12-03 sum `2052+2725+4408+383+414+280+146+219` evaluates to `10627`, which matches `research-2026-12-03...:205` `(2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219)`. `git show d077d614:guides/subtraction-checklist.md | wc -l` gives `146`. The 20 deleted loop-only tests sum to 4408 lines (numstat).

Commands were run at about 13:00 -08:00, exit 0. The output is reproduced inline because each result is one line.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:25-27`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:203-206`

---

## Claim 10: The sweep table, "Command, run on the branch after the edits ... The rest, per file, with what happened"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set of non-history files the sweep hits at HEAD and their counts. Does not judge each leave-alone reason.
**Legibility-target:** for-author

The command was re-run at HEAD with the twelve patterns plus every deleted `.bats` basename (2026-12-06T13:00:56-08:00, exit 0, output `$FC/sweep.txt`). After the doc's history exclusions, every file and count matches the table: `.gitignore:2`, `docs/decisions/log.md:6`, `docs/roadmap.md:15`, `docs/working/questions-archive.md:123`, `scripts/hermeticity/adapters/bash.json:2`, `test/hermeticity-lint.bats:1`, the three DD transcripts, and the rest.

Two exceptions. The rows `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)` do not hit at HEAD, at 9c392ac1 or at 053c9a62. Their counts are the base's: `git grep -c round-log-functions.bats d077d614` gives `global-instructions/CLAUDE.md:1` and `guides/sandbox-tool-map.md:2`. The table is accurate as a list of what happened, but those two rows cannot come from a run "after the edits" as the doc says.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:33-66`, `$FC/sweep.txt`

---

## Claim 11: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:13-15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers in scripts/, test/ and hooks/ at base and HEAD. Does not cover out-of-repo users.
**Legibility-target:** for-orchestrator-synthesis

At base, `git grep json-utils d077d614 -- scripts test hooks` finds only `scripts/self-improvement.sh:286:source "$SCRIPT_DIR/lib/json-utils.sh"` (plus its shellcheck hint at :285). At HEAD, the only non-history hits are `docs/decisions/log.md` and `docs/working/si-trust-evidence-2026-10-14.md`.

**Evidence:** `d077d614:scripts/self-improvement.sh:285-286`

---

## Claim 12: "before any adapter change, reported only two spawn sites: `auto-approve-allowed-commands.bats spawns: curl` and `lite-review-fix-drift-prompt.bats spawns: claude`, both direct ... After it, the closures report `test/skills/generate-reports.bash spawns: claude` for both `generate-reports.bats` and `generate-reports-web-grant.bats`, and the whole-tree lint stays green (138 files...)" and "verified to fail with `test/skills` removed from `search_dirs`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:84-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closure of all 138 tracked `.bats` files with and without `test/skills`, and the whole-tree lint at HEAD. Does not establish confinement-level hermeticity (`confine-tests.sh` refuses here, Claim 39).
**Legibility-target:** for-orchestrator-synthesis

Without `test/skills`: `bash.json` was copied to `$FC/adapters-noskills` with only `test/skills` removed from `search_dirs`, and `--closure` was run over every tracked `.bats` with `--adapters` pointing at the copy (13:01:15). Result, `$FC/head-spawns-noskills.txt`:
```
test/auto-approve-allowed-commands.bats -> test/auto-approve-allowed-commands.bats  spawns: curl
test/lite-review-fix-drift-prompt.bats -> test/lite-review-fix-drift-prompt.bats  spawns: claude
```
With the shipped adapter (12:59:42), `$FC/head-spawns.txt` adds `test/generate-reports.bats -> test/skills/generate-reports.bash  spawns: claude` and the same line for `generate-reports-web-grant.bats`. `scripts/hermeticity-lint --root . --lang bash` exits 0: `hermeticity-lint: 138 test file(s) checked, no unstubbed network spawns.` (`$FC/lint-tree.txt`).

**Evidence:** `$FC/head-spawns.txt`, `$FC/head-spawns-noskills.txt`, `$FC/lint-tree.txt`, `$FC/closure-noskills-generate-reports.bats.txt`

---

## Claim 13: "a `shellcheck --norc -x -i SC1091` run over the tree still reports `Not following` notes (for example `devcontainer-config/cc-push.sh` sourcing `cc-gitdir.sh` by a hint the run cannot open, and probes under `docs/reviews/`)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:121-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default (no `-P`) run. The `-P SCRIPTDIR` nuance is in Claim 1.
**Legibility-target:** for-author

The run is Claim 1's run 1 (`$FC/sc1091-default.txt`). It contains `devcontainer-config/cc-push.sh:214:8: note: Not following: cc-gitdir.sh` and twelve docs/reviews probe notes.

**Evidence:** `$FC/sc1091-default.txt`

---

## Claim 14: "For the dev cycle": `docs/dev-cycle.md` line 89 lists `feature-ideas*.md`; `skill-usage-report.sh` lost its only scripted caller; `classify_skill_path`'s only caller was the deleted morning summary; `lite-review.py` lacks `--strict-mcp-config`

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:150-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers in scripts/, hooks/, skills/ and workflows/ at base and HEAD. Does not cover documentation that tells a human to run the scripts.
**Legibility-target:** for-orchestrator-synthesis

- dev-cycle.md: `docs/dev-cycle.md:89` `| Feature ideas | docs/working/feature-ideas*.md | the self-improvement loop's idea files |`. The file `docs/working/feature-ideas.md` is tracked.
- `skill-usage-report.sh`: at base it was run by `scripts/flag-removal-candidates.sh:165` `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. At HEAD the only reference outside the script is a comment in `hooks/log-usage.sh`.
- `classify_skill_path`: at base, `git grep classify_skill_path d077d614 -- scripts hooks` finds only `scripts/lib/si-morning-summary.sh:1123` besides its definition. At HEAD only `test/scripts/skill-paths.bats` calls it.
- `lite-review.py`: the argv at :170-176 has no `--strict-mcp-config`.

**Evidence:** `docs/dev-cycle.md:89`, `scripts/lib/skill-paths.sh:86`, `scripts/lite-review.py:169-176`

---

## Claim 15: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern"

**Location:** `global-instructions/CLAUDE.md:329`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the suite has a working, lint-recognized PATH-shim stub in `setup()`. Does not claim it is the simplest example.
**Legibility-target:** for-author

The shim is in `setup()`: `test/generate-reports.bats:11` `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"`, then `:25` `cat > "$TEST_TMPDIR/bin/claude" <<EOF`, then `:41` `PATH="$TEST_TMPDIR/bin:$PATH"`.

A mutation run on a scratch copy (`$FC/mut`, 13:00:21) showed the lint depends on the PATH line. With the original suite, lint exit 0. With the PATH line removed, exit 1: `test/generate-reports.bats: can spawn `claude` (via test/skills/generate-reports.bash)`. Outputs: `$FC/mut/lint-orig.txt`, `$FC/mut/lint-mut.txt`.

**Evidence:** `test/generate-reports.bats:9-41`, `$FC/mut/lint-mut.txt`

---

## Claim 16: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version."

**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence of the owner-filed roadmap Idea. Does not establish that it will be built: "will run" rests on a roadmap Idea, not on built code.
**Legibility-target:** for-author

`docs/roadmap.md:132` (under `## Ideas`) reads `**Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04). ... Would change: the dev cycle's deep audit (step 4b) runs `guides/subtraction-checklist.md`, rewritten so it no longer starts "after each self-improvement round"`.

**Evidence:** `guides/README.md:23`, `docs/roadmap.md:129-132`

---

## Claim 17: "`docs/working/hypothesis-log.md` and `docs/working/hypothesis-backlog.md` — This repo's hypothesis records, kept as history since the loop that fed them was retired."

**Location:** `guides/cross-project-setup.md:45`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tracked state of both files. Does not cover local copies in old checkouts.
**Legibility-target:** for-author

`git ls-files` lists only `docs/working/hypothesis-backlog.md`. The log has been gitignored, `.gitignore:30` `docs/working/hypothesis-log.md`, and untracked since `a6d7f6981 2026-05-18 ... chore(gitignore): untrack working artifacts and ignore .claude/`. So the backlog is kept in the repo; the log is not, and exists only in local checkouts. Precise version: "...the backlog kept as history; the log is gitignored and local only".

**Evidence:** `guides/cross-project-setup.md:45`, `.gitignore:30`

---

## Claim 18: "Cron / overnight runs (H5, unverified): overnight runs (cron; the self-improvement loop this caveat first named is retired) need reworking to `devcontainer exec`"

**Location:** `guides/devcontainer-setup.md:435-437`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history of the caveat and decision 015's matching text. Does not establish the H5 status.
**Legibility-target:** for-author

The base line was `- **SI loop / cron (H5, unverified):**`. `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98` reads `SI-loop/cron launch paths must be reworked to `devcontainer exec` or equivalent (H5 verification pending).`

**Evidence:** `guides/devcontainer-setup.md:435-437`, `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98`

---

## Claim 19: "Pattern: `test/generate-reports.bats` (`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`)" and the Relevant-paths repoint

**Location:** `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three-step pattern, which the suite has. The suite's `mkdir` is `mkdir -p` with two dirs, not the literal shown.
**Legibility-target:** for-author

The three steps are in Claim 15's quotes (`test/generate-reports.bats:11,25,41`). `test/sandbox-tool-map-drift.bats` passes in the touched-suite run (`$FC/bats-touched.txt`, 375 ok, 0 not ok, exit 0, 13:02:28).

**Evidence:** `test/generate-reports.bats:11,25,41`, `$FC/bats-touched.txt`

---

## Claim 20: "The self-improvement loop this checklist names (its rounds, its Step 5, its hypothesis log) was retired on 2026-12-06 (owner answer Q-423 [2] in `docs/working/questions-archive.md`)."

**Location:** `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-ID, its location and the named loop artifacts in the checklist body.
**Legibility-target:** for-author

The body still names them: `guides/subtraction-checklist.md:10` `**When to run:** After merging an implementation branch (Step 5 of the self-improvement loop)`. Q-423 is at `docs/working/questions-archive.md:12894`.

**Evidence:** `guides/subtraction-checklist.md:3-10`, `docs/working/questions-archive.md:12894`

---

## Claim 21: "# Path-classification helpers shared with health-check and skill-usage-report."

**Location:** `hooks/log-usage.sh:17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sourcing scripts. Does not claim they share every helper.
**Legibility-target:** for-author

`scripts/health-check.sh:83` `source "$REPO_ROOT/scripts/lib/skill-paths.sh"` and `scripts/skill-usage-report.sh:19` `source "$SCRIPT_DIR/lib/skill-paths.sh"`.

**Evidence:** `scripts/health-check.sh:82-83`, `scripts/skill-usage-report.sh:18-19`

---

## Claim 22: "Path A (one approach dominates) and Path C (a build loop / overnight) render a static decision block and proceed without ever blocking."

**Location:** `patterns/requesting-user-input.md:93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with divergent-design and build-loop's brief.
**Legibility-target:** for-author

`workflows/divergent-design.md:341` `**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).** Do **not** call `AskUserQuestion`` and `scripts/build-loop.sh:2374` `No clear winner: proceed on divergent design's Path C tentative pick`.

**Evidence:** `workflows/divergent-design.md:319,341`, `scripts/build-loop.sh:2374`

---

## Claim 23: "#  10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header list and the removed check function and call.
**Legibility-target:** for-author

The header continues `#  11. Document freshness`, `#  12. Persona freshness`, `#  13. MD file semantic divergence` (:61-63). `main()` no longer calls `check_feature_integration` (diff hunk @@ -1186). The function was removed with its banner.

**Evidence:** `scripts/health-check.sh:57-64,1100-1112`

---

## Claim 24: "Skip .claude/ as well as .git/: Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gitignore state and the loop's worktree-path history. Does not establish where every Claude Code version puts agent worktrees.
**Legibility-target:** for-author

`.gitignore:39` `.claude/`. The loop used `.claude/wt` from `0a4e42d9` (2026-07-22): `+WORKTREE_BASE="${WORKTREE_BASE:-$REPO_DIR/.claude/wt}"` and `+# live in .claude/worktrees/)`. Base had moved it: `d077d614:scripts/self-improvement.sh:502-504` `.worktrees/si-wt-<task> ... It used to be .claude/wt-<task>, but Claude Code asks before a write under .claude/ other than its own .claude/worktrees/`. `/workspace/.claude/worktrees` exists on this machine.

**Evidence:** `scripts/health-check.sh:482-490`, `.gitignore:39`, `d077d614:scripts/self-improvement.sh:500-510`

---

## Claim 25: "The adapter's `search_dirs` list is only the fallback for a path built from a variable, which cannot be resolved literally; `test/skills` joined it when the self-improvement loop was retired, so `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` still reaches the runner it executes."

**Location:** `scripts/hermeticity/adapters/README.md:67-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resolver order and the GEN reach. "Only the fallback" is literally an *also*: step (2) runs for every token, not only when (1) fails, but it is the only path that can resolve a `$VAR` token.
**Legibility-target:** for-author

The resolver tries both steps. `scripts/hermeticity-lint:585` `if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):` limits step (1) to literal paths, and `:593` `# (2) basename, in the search dirs` runs afterwards with no else. A `$VAR` path can therefore resolve only by (2). `test/generate-reports.bats:14` `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`.

Closure with the shipped adapter: `test/skills/generate-reports.bash  spawns: claude` (`$FC/closure-generate-reports.bats.txt`). Without `test/skills`: only `test/generate-reports.bats` (`$FC/closure-noskills-generate-reports.bats.txt`). Both runs exit 0, 12:58:37 and 12:58:50.

**Evidence:** `scripts/hermeticity-lint:561-601`, `test/generate-reports.bats:14`, `$FC/closure-generate-reports.bats.txt`, `$FC/closure-noskills-generate-reports.bats.txt`

---

## Claim 26: `_search_dirs_comment`: "...that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors. The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source)..."

**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 23 `test/skills/*-eval.bats`, and that generate-reports.bash is the only indirect spawn site at HEAD. Does not test "turns all of them red" by adding a network call.
**Legibility-target:** for-author

`test/skills/eval-helpers.bash:11` `source "$EVAL_HELPERS_DIR/runner-contract.bash"`. The closure loop (12:59:05) found runner-contract.bash in 23 of 23 eval suites with the shipped adapter and in 0 of 23 without `test/skills` (`$FC/eval-closures.txt`: `eval suites=23 with=23 without=0`). `$FC/head-spawns.txt` lists `test/skills/generate-reports.bash` as the only non-self spawn line.

**Evidence:** `test/skills/eval-helpers.bash:8-11`, `$FC/eval-closures.txt`, `$FC/head-spawns.txt`

---

## Claim 27: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now)"

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deletion of round-log-functions.bats and generate-reports.bats matching the rule. "First" is accepted from the prior comment, not re-derived.
**Legibility-target:** for-author

`test/round-log-functions.bats` is in the deleted-files stat. Claim 15's mutation run shows generate-reports.bats is clean only because of this rule.

**Evidence:** `scripts/hermeticity/adapters/bash.json:38-43`, `$FC/mut/lint-mut.txt`

---

## Claim 28: "Success is judged from the JSON envelope (is_error, subtype), not the exit code"

**Location:** `scripts/lite-review.py:38-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main()`'s check. `num_turns` is still recorded at :237, but it is not a success test.
**Legibility-target:** for-author

`scripts/lite-review.py:216` `if env.get("is_error") or env.get("subtype") != "success":`.

**Evidence:** `scripts/lite-review.py:214-218`

---

## Claim 29: "which a caller (then flag-removal-candidates.sh, since retired) read as \"no removal candidates\""

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base caller and its message.
**Legibility-target:** for-author

`d077d614:scripts/flag-removal-candidates.sh:165` `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`, and :207 `echo "No removal candidates identified."`.

**Evidence:** `d077d614:scripts/flag-removal-candidates.sh:165-207`

---

## Claim 30: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of \"Merging replicate verdicts\" below)."

**Location:** `skills/code-review/SKILL.md:509-510`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cross-reference target.
**Legibility-target:** for-author

The section is at `skills/code-review/SKILL.md:547` `#### Merging replicate verdicts (most-severe-wins)`. Its step 3 at :589 `3. **Record per-replicate verdicts on every merged claim, inside the standard schema.**` holds :616-617 `The header MUST carry ... a bolded `**Commit:** <reviewed HEAD short SHA>` line`.

**Evidence:** `skills/code-review/SKILL.md:547,589,615-622`

---

## Claim 31: "These two are a contract, not decoration: a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:619-622`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no script parses the fields at HEAD and that Gate 1h did at base. "A reader" means an agent or human reader, not code.
**Legibility-target:** for-author

`git grep -nE 'Replication:|\*\*Commit:' -- scripts hooks` at HEAD returns nothing. The deleted bats case pinned Gate 1h's `CR_REPLICATION=$(sed` and `CR_FC_COMMIT=$(sed` parses.

**Evidence:** `skills/code-review/SKILL.md:615-622`, `test/skills/code-review-factcheck-replication.bats:109-120`

---

## Claim 32: "Its scripts were the tree's only INDIRECT call sites ... so the retirement taught the bash adapter one more search dir ... The first anchor fails without that dir." and the anchor comments

**Location:** `test/hermeticity-lint.bats:884-889,892-919`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers base and HEAD closures over every tracked `.bats` file and the three anchors passing. Does not run the anchors themselves under a modified adapter: the anchor greps were shown to fail on the no-`test/skills` closure output.
**Legibility-target:** for-orchestrator-synthesis

Base: `git archive d077d614` was extracted to `$FC/base` and every `.bats` closure was run (12:59:21). Every indirect line names `scripts/self-improvement.sh` or `scripts/lib/si-morning-summary.sh`. The only direct lines are auto-approve (curl) and lite-review-fix-drift (claude) (`$FC/base-spawns.txt`).

HEAD: `bats -f anchor test/hermeticity-lint.bats` exits 0 with three ok (`$FC/bats-anchors.txt`, 12:59:56). Without `test/skills`, the generate-reports closure has no `spawns:` line, so anchor 1's `grep -qE '^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'` would fail. Anchor 3's "only true because their PATH-shim stubs are recognized" is confirmed by Claim 15's mutation.

**Evidence:** `test/hermeticity-lint.bats:878-919`, `$FC/base-spawns.txt`, `$FC/bats-anchors.txt`, `$FC/head-spawns-noskills.txt`

---

## Claim 33: "# helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh."

**Location:** `test/scripts/skill-paths.bats:4-5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sourcing scripts at HEAD.
**Legibility-target:** for-author

`hooks/log-usage.sh:19` `source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../scripts/lib/skill-paths.sh"`, plus the two sources quoted in Claim 21.

**Evidence:** `hooks/log-usage.sh:18-19`, `scripts/health-check.sh:83`, `scripts/skill-usage-report.sh:19`

---

## Claim 34: "The gate half of this case (the self-improvement loop's Gate 1h, which sed-parsed them) went with the loop's retirement (Q-423 [2]); the fields stay a reviewer-facing contract."

**Location:** `test/skills/code-review-factcheck-replication.bats:110-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the removed half and that the remaining case passes.
**Legibility-target:** for-author

The diff removes `echo "$code" | grep -F "$rep_parse" | grep -q 'CR_REPLICATION=$(sed'`. The suite passes in `$FC/bats-touched.txt`.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:109-120`, `$FC/bats-touched.txt`

---

## Claim 35: "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run); the multi-round context only adds the step-5 `## Hypothesis: this round's claim` section on top."

**Location:** `workflows/divergent-design.md:346`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with :319, :341, :445 and build-loop's brief. Does not resolve a pre-existing difference noted below.
**Legibility-target:** for-author

Consistent with `:319` `so a non-interactive run — a build loop, or any `/away` batch — cannot hang`, with `:341` `**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).**`, with `:445` `**Round claim** *(optional — only when DD is invoked within a multi-round generation/picker context`, and with `scripts/build-loop.sh:2374` `No clear winner: proceed on divergent design's Path C tentative pick`.

One pre-existing difference, outside this branch's edits: :343 and :419 say the Path C run files the questions.md entry, while build-loop's brief has the loop write the question `in your research doc and in your ready marker's body, for the cycle to file`.

**Evidence:** `workflows/divergent-design.md:319,341-346,419,445`, `scripts/build-loop.sh:2374`

---

## Claim 36: "no script reads the section (the self-improvement loop's morning summary, retired with that loop, did not either)" / "(the heading decision 012 pillar 1b requires; the retired self-improvement loop's script required it too)"

**Location:** `workflows/divergent-design.md:344,445`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts/ at base and HEAD.
**Legibility-target:** for-author

`git grep "this round's claim" d077d614 -- scripts` finds only `scripts/self-improvement.sh:783` `## Hypothesis: this round's claim`, inside a prompt that says `append a section titled exactly:`. The morning summary has no hit, and HEAD has none.

**Evidence:** `d077d614:scripts/self-improvement.sh:778-783`

---

## Claim 37: Commit 9c392ac1's structural claims: "the 20 loop-only test files"; "Drop health check 10 and its bats case, the Gate 1h greps, the gate half of the replication contract case, and the deleted guide from the paste check (its stale-entry fixture now removes pr-prep-quick-ref.md)"; anchor repoint "the anchor fails without it"; "Decision-log row 93 supersedes decisions 005 and 020, row 57 and row 24's helper clause"

**Location:** `git log 9c392ac1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit's file-level claims and the touched suites passing. The "Health check passes" sentence is Claim 38.
**Legibility-target:** for-orchestrator-synthesis

Numstat gives 20 deleted `test/` files outside the flag/archive/q125 pairs, totalling 4408 lines. The diff drops `check_feature_integration`, the five `Gate 1h` cases in `test/cc-isolated-functions.bats`, and the replication gate half. `test/guides-paste-check.bats:24` `rm "$BATS_FILE_TMPDIR/guides/pr-prep-quick-ref.md"`.

Touched suites (hermeticity-lint, guides-paste-check, skill-paths, utility-smoke, code-review-factcheck-replication, cc-isolated-functions, generate-reports, sandbox-tool-map-drift, agents-gemini-sync): `timeout 580 bats --jobs 4 ...`, exit 0, 375 ok, 0 not ok, 13:02:28 (`$FC/bats-touched.txt`). `shellcheck -x -e SC1091 -s bash -S warning` passes on the edited shell files (`$FC/sc-edited.txt` is empty). `bash.json` parses as JSON.

**Evidence:** `$FC/bats-touched.txt`, `$FC/sc-edited.txt`, `docs/decisions/log.md:116`

---

## Claim 38: "Health check passes on the branch (fast and slow bats), and hermeticity-lint is clean."

**Location:** `git log 9c392ac1`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the hermeticity-lint half, which is clean at HEAD (Claim 12). Does not establish the full health check result: execution was blocked.
**Legibility-target:** for-automated-gate

Blocker: another replicate's `scripts/health-check.sh` held `/workspace/.git/health-check.lock` throughout this run (`ps` showed `flock -E 75 -o /workspace/.git/health-check.lock bash .../scripts/health-check.sh`). My `timeout 500 bats test/scripts/health-check.bats` waited on the same lock with 0 tests done after ~4 minutes. I stopped it by PID (1165297) at about 13:09, exit 143; output in `$FC/bats-healthcheck.txt` (`1..40` only).

The touched suites pass (Claim 37). The whole-tree hermeticity lint exits 0 (`$FC/lint-tree.txt`). A full `scripts/health-check.sh` run at 30aa4603 is needed to verify the rest; the concurrent replicate's run (scratch `fc-r3/health-check.txt`) may supply it.

**Evidence:** `$FC/bats-healthcheck.txt`, `$FC/lint-tree.txt`, `scripts/health-check.sh:1065-1078`

---

## Claim 39: "confine-tests.sh cannot run in this container (decision 017 finding 1); a host run stays to do." and commit 30aa4603's "Fix the seven amber rows of pass 1: ..."

**Location:** `git log 9c392ac1`, `git log 30aa4603`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe's refusal and the amber-row count of the pass-1 rubric. Does not re-judge each fix beyond the claims above.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe`, 13:08:39, exit 3: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (`$FC/confine-probe.txt`). The pass-1 rubric `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`'s `## 🟡 Must Address` table has rows A1 to A7, matching the commit's list (DD Path C, the `.claude/` skip, the headless rule, the envelope, `.shellcheckrc`, the thoughts doc date, the research arithmetic and row 93 citation).

**Evidence:** `$FC/confine-probe.txt`, `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`.shellcheckrc:9-10`): besides the one probe, `test/cc-isolated-functions.bats:19` and `test/generate-reports.bats:452` also source run-time paths that shellcheck cannot follow even with `-P SCRIPTDIR`. Say "a probe and two suites".
- **Claim 2** (`CLAUDE.md:10`): the parenthesis omits the `runs/review-arms/` host harnesses that still call `claude -p` (e5 with `--bare` on purpose). Fine if the rule is scoped to live code; say so if a complete list is meant.
- **Claim 6b** (`docs/decisions/log.md:116`): the research found three of twenty jobs (rows O, Q, S), forming two use cases, with no home, not "two of its twenty jobs".
- **Claim 10** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`): the `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)` rows carry pre-edit counts, though the table says the sweep ran after the edits.
- **Claim 17** (`guides/cross-project-setup.md:45`): `docs/working/hypothesis-log.md` is gitignored and untracked since 2026-05-18. Only the backlog is kept in the repo.

### Unverifiable
- **Claim 38** (commit 9c392ac1): a full `scripts/health-check.sh` pass needs the health-check lock, which a concurrent replicate held. The touched suites and the lint pass.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r2.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes. All 11 brief items were checked: 33 verified, 5 mostly accurate, 1 unverifiable, 0 incorrect.
- Out of scope: the pre-existing divergent-design :343/:419 versus build-loop brief difference on who files the Path C question (Claim 35); `lite-review.py`'s missing `--strict-mcp-config` (already filed in the research doc).
- Escalate: nothing
