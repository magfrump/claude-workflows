Commit: 36f4deee

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal (branch chore/retire-self-improvement)
**Scope:** full branch `d077d614...HEAD` (HEAD 36f4deee): every modified/added file outside `docs/reviews/`, plus the research doc and the commit messages `d077d614..HEAD`; pass-3 replicate r3 (final confirming pass, k=3)
**Checked:** 2026-12-06
**Total claims checked:** 33
**Summary:** 27 verified, 1 mostly accurate, 1 stale, 3 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern.

Execution provenance: every `executed` claim ran with cwd `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal`, between 2026-12-06T21:20Z and 21:29Z (each command's own timestamp is the first line of its log or given inline). Captured output is under `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review3/fc-r3/logs/` (abbreviated `LOGS/` below). The preamble forbids writing tracked files other than this report, so the logs sit in the scratchpad rather than `docs/reviews/execution-logs/`. No process started by this run is still running; `scripts/health-check.sh` was not run, as the brief requires.

---

## Claim 1: ".shellcheckrc: SC1091 suppressed because sourced paths are relative to the script's own dir while shellcheck resolves from where it runs (cc-push.sh, scripts/, hooks/, test/skills/, docs/reviews probes), and a few files (a probe, two bats suites) source a path built at run time"

**Location:** `.shellcheckrc:6-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers shellcheck 0.9.0's SC1091 output over every tracked `.sh`/`.bash`/`.bats` outside archive/ and external/, with `--norc -x`, with and without `-P SCRIPTDIR`. It does not establish that the list of examples is complete or how other shellcheck versions resolve paths.

Quoted text:
```
# .shellcheckrc:7-12
# Suppressed because many sourced paths are relative to the script's own
# dir, while shellcheck resolves them from where it runs (for example
# devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, scripts under
# scripts/, hooks/ and test/skills/, and committed probes under
# docs/reviews/), and a few files (a probe, two bats suites) source a path
# built at run time.
```
Commands:
- `shellcheck --norc -x -f gcc <all .sh/.bash>`: exit 0, with 42 SC1091 notes. They include `devcontainer-config/cc-push.sh`, 12 `docs/reviews/execution-logs/*` probes, `hooks/log-usage*.sh`, many `scripts/*.sh`, and `test/skills/{eval-helpers,generate-reports,helpers}.bash`.
- The same run with `-P SCRIPTDIR` leaves one note: `docs/reviews/execution-logs/q058-648124c/esc.sh:18:48: note: Not following: ./fns.sh`. That probe writes `"$W/fns.sh"` at run time (`esc.sh:14`) and sources it with `. "$W/fns.sh"` (`esc.sh:18`).
- On the `.bats` files with `-P SCRIPTDIR`, exactly two notes remain: `test/cc-isolated-functions.bats:19` (`source "$CONFIG_SRC/cc-isolated.sh"`) and `test/generate-reports.bats:452` (`source "$skill_dir/runner.bash"`).

**Evidence:** `.shellcheckrc:6-16`, `docs/reviews/execution-logs/q058-648124c/esc.sh:13-18`, `test/cc-isolated-functions.bats:19`, `test/generate-reports.bats:452`; LOGS/sc1091-x.txt, LOGS/sc1091-x-scriptdir.txt, LOGS/sc1091-bats-scriptdir.txt (run 2026-12-06T21:20:44Z)

---

## Claim 2: "A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`)"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked `.py`/`.sh`/`.bash`/`.bats` files outside `docs/`, `archive/` and `runs/`. It does not establish anything about the one-off experiment harnesses under `runs/review-arms/` (e.g. `runs/review-arms/e7-fable-3x/debug-auth-host.sh`), which the word "live" excludes, or about callers in other repos.

Tracked files that invoke `claude` headless (paraphrased — no quote available because the claim covers the absence of other matches: `git ls-files | grep -vE '^(docs|archive|runs)/' | xargs grep -lE 'claude -p|"claude", "-p"'` returned only docs, tests that stub `claude`, and the two named files). The two calls:
```
# scripts/lite-review.py:169-171
        proc = subprocess.run(
            [
                "claude", "-p",
```
```
# test/skills/generate-reports.bash:227, 285-286
  local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"
  (cd "$temp_dir" && printf '%s' "$stdin_text" \
    | claude "${claude_args[@]}" \
```
`test/lite-review-fix-drift-prompt.bats:73` runs `claude -p ... --bare` only against its PATH stub. `devcontainer-config/cc-isolated.sh:1007` runs an interactive `claude`, not `-p`.

**Evidence:** `scripts/lite-review.py:166-182`, `test/skills/generate-reports.bash:227-289`, `test/lite-review-fix-drift-prompt.bats:70-76`, `devcontainer-config/cc-isolated.sh:1007`

---

## Claim 3: "gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes ... `--allowedTools` grants count too, and a web tool is network egress"

**Location:** `CLAUDE.md:10`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the two live callers' argv agree with each rung. This is a rule, and the check does not establish that the CLI's permission semantics behave as described; no live `claude` can run in this container.

lite-review is the no-tools rung:
```
# scripts/lite-review.py:175-178
                "--tools", "",
                "--no-session-persistence",
            ],
            input=prompt,
            cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery
```
generate-reports is the read-only rung. It runs in a temp dir (`temp_dir=$(mktemp -d)`, `generate-reports.bash:250`). Its tools come from an allowlist with no write tool (`RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)`, `runner-contract.bash:16`). Bash is offered only together with a deny:
```
# test/skills/generate-reports.bash:137
DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)
```
It also grants web tools through `--allowedTools "$WEB_GRANT"` (`:239-241`). Neither caller passes `acceptEdits`.

**Evidence:** `scripts/lite-review.py:166-182`, `test/skills/generate-reports.bash:137,163-170,227-246,250`, `test/skills/runner-contract.bash:16-22`

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet); `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with the repo's own recorded probe (generate-reports.bash's comments and argv) and lite-review.py's argv. It does not establish the CLI behaviour itself, which needs a live `claude` (H3: none in this container).

```
# test/skills/generate-reports.bash:76-83
#   --restricted        file tools confined to that directory, whatever the
#                       user's permission settings allow; user and project
#                       settings files (and so the user's hooks) are ignored
#   --safe-mode         no memory files, user skills, plugins, hooks or custom
#                       agents
#   --strict-mcp-config no account MCP connectors (Claude Docs create/update/
#                       delete leaked into every run without it, even under
#                       --tools ""; not --bare, which breaks subscription auth,
```
The argv carries all three (`--strict-mcp-config --restricted --safe-mode`, `:228`). lite-review.py's argv at `:170-176` has no `--strict-mcp-config` (quoted in Claim 3), so "does not pass it yet" is true.

**Evidence:** `test/skills/generate-reports.bash:74-90,227-228`, `scripts/lite-review.py:166-182`

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers both callers' success tests. It does not establish that the non-transcript mode of generate-reports (plain-text output) is subject to the clause; it asks for no JSON, so the clause does not apply to it.

```
# scripts/lite-review.py:216-219
    env = run_claude(prompt, args.model, args.timeout)
    # judge by the envelope, not the exit code
    if env.get("is_error") or env.get("subtype") != "success":
```
In stream-json mode, generate-reports reads `.is_error` from the last result event and also keeps the exit code as a failure signal:
```
# test/skills/generate-reports.bash:291, 304-306
  [ "$rc" -eq 0 ] || failure="claude exited $rc"
      result_state=$(jq -rR -n -L "$SCRIPT_DIR" 'import "transcript" as t;
        t::events | [.[] | objects | select(.type == "result")] | last
        | if . == null then "none" elif .is_error == true then "error" else "ok" end' \
```
It never reads `subtype`, which matches "where it is read".

**Evidence:** `scripts/lite-review.py:216-219`, `test/skills/generate-reports.bash:283-314`

---

## Claim 6: Row 93's references: "supersedes decision 005 ..., decision 020 ..., log row 57 ... and row 24's clause that one `claude_headless_flags()` helper in `self-improvement.sh` builds the headless flags. Row 24's lesson (a missing flag fails silently) and row 37's (never pass `--bare`) ... Decisions 008, 010 and 012 ... The owner asked to retire the loop (Q-350, its "Plus:" item); research ... found three of its twenty jobs (rows O, Q and S), forming two use cases ... Q-423 [2] ... The loop had not run since June 2026"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the existence and content of every record, row, Q-ID and path the row names, except the deletion size (Claim 7). It does not establish that the superseded records carry a back-pointer to row 93.

- All five records exist: `docs/decisions/005-validation-step-self-improvement.md`, `008-...`, `010-si-rewrite-three-phase.md`, `012-...`, `020-self-improvement-loop-dogfoods-repo-process.md`.
- Row 24 (`log.md:48`): "Every `claude -p` in `scripts/self-improvement.sh` ... built by a single `claude_headless_flags()` helper | ... the two divergences fail *silently*".
- Row 37 (`log.md:61`): "NOT `--bare`, which disables OAuth".
- Row 57 (`log.md:80`): "will be resumed, not retired".
- `questions-archive.md:12762`: "Q-350: ... Plus: retire scripts/self-improvement.sh (roadmap Next 3)".
- `questions-archive.md:12894`: "### Q-423 · retire-self-improvement-loop", answered "Q-423: [2]".
- Research 12-03 rows O, Q and S are the gaps (`:95`, `:97`, `:99`). Q-423 says "17 of its 20 jobs already have a home".
- "Neither has run since the loop went dormant (newest archived round report, timestamped 2026-06-23)" (`research-2026-12-03...:317-318`).
- Both research docs exist.

**Evidence:** `docs/decisions/log.md:48,61,80,116`, `docs/working/questions-archive.md:12760-12762,12894-12920`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:65-69,95-99,317-318`

---

## Claim 7: "with a size-cap waiver for this ~10,600-line deletion"

**Location:** `docs/decisions/log.md:116`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the deleted-line count of the branch. It does not establish the size of the waiver the owner meant to grant, which the 12-03 estimate set.

`git diff --stat --diff-filter=D d077d614...HEAD` reports `33 files changed, 10764 deletions(-)`. "~10,600" is the 12-03 estimate (`2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219` = 10,627, `research-2026-12-03...:204-205`), which Q-423's waiver quoted. The branch deleted about 10,800 lines, because the q125 script and json-utils were added and the checklist was kept (Claim 11). A precise version would read "~10,760-line deletion", or "the waiver's ~10,600".

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204-205`; LOGS/arith.txt (2026-12-06T21:28:56Z, exit 0)

---

## Claim 8: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement loop, and left Relevant paths then: the METRIC rows below no longer have a reader." / "... METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`
**Type:** Architectural / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers live readers of the `duration_ms`/`total_tokens` fields outside `docs/`, `archive/` and `runs/`. It does not establish whether any manual process reads usage.jsonl.

The deleted library read METRIC rows (`d077d614:scripts/lib/si-morning-summary.sh:1240`: `METRIC)`). On HEAD, `git grep -nE 'duration_ms|total_tokens' -- ':!archive' ':!runs' ':!docs' ':!hooks'` finds only a token-map mention in `skills/code-review/SKILL.md:408` and `test/hooks/log-usage-post.bats`, which tests the writer (paraphrased — no quote available because the claim covers the absence of a reader). `scripts/skill-usage-report.sh` reads neither field. The Relevant paths line (`:22`) no longer lists the file.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-22,57`, `hooks/log-usage-post.sh:25-37`, `scripts/lib/si-morning-summary.sh:1219-1240` (at d077d614)

---

## Claim 9: "(`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06.)" (with the :31-32 and :183 removal notes)

**Location:** `docs/thoughts/code-review-evaluation-state.md:385` (also `:31-32`, `:183`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers commit a9fa0ba6's date and its change to the rubric selector. It does not establish that no other copy of the `ls | head -1` selector remains elsewhere.

`git show -s a9fa0ba6` gives `a9fa0ba61 2026-07-30 ... feat(code-review): evidence-gate Confirmed Good, label clean runs, fix rubric selection`. Its body says the advisory cross-check rubric was picked "with `ls -1 ...code-review-rubric*.md | head -1`", which it "Replaced with select_run_rubric()". The diff adds `+# --- Rubric selection for the advisory rubric/sentinel cross-check ---` to `scripts/self-improvement.sh`. The script is in the deleted list.

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:31-32,183,385`; `git show a9fa0ba6 -- scripts/self-improvement.sh`

---

## Claim 10: Research doc, "Added to the table: `scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the branch tree outside `archive/`, `runs/`, `docs/reviews/` and `docs/working/`. It does not establish callers in other repos.

On HEAD, `git grep -n json-utils` outside those dirs finds only `docs/decisions/log.md:116` (row 93 itself). The deleted file is 17 lines (`scripts/lib/json-utils.sh | 17 -` in the deleted stat).

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-17`; LOGS/sweep-all.txt (21:25:30Z)

---

## Claim 11: "33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26-29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the arithmetic and each term's source. It does not establish how the 12-03 doc's own eight-term sum was built.

The arithmetic gives `10627-146+266+17 = 10764`, and the eight 12-03 terms sum to 10627 (LOGS/arith.txt). The deleted stat shows `33 files changed, 10764 deletions(-)`. `git show d077d614:guides/subtraction-checklist.md | wc -l` gives 146, and the deleted stat lists `docs/working/q125-verify-check.sh | 266`.

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:125,204-205`; LOGS/arith.txt (2026-12-06T21:28:56Z, exit 0)

---

## Claim 12: Research doc's sweep table (per-file hit counts and outcomes)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a re-run of the stated `git grep` (the 12 patterns plus the basename of each of the 23 deleted test files) over HEAD, with the stated history dirs excluded. It does not establish the separate "wider concept sweep" claim (`:79-81`).

The re-run gives exactly the table's files and counts: `.gitignore:2`, `devcontainer-config/Dockerfile:1`, `docs/constraints.md:1`, decisions 005/008/010/012/015/017/020, `docs/decisions/log.md:6`, `docs/roadmap.md:15`, `docs/spikes/invocation-logger-hook-point.md:4`, `docs/thoughts/code-review-evaluation-state.md:3`, the seven dated working docs, `canon-issue-ledger.{md,csv}:1`, `idea-log.md:2`, `questions.md:1`, `questions-archive.md:123`, `live-check-q125.sh:1`, `guides/test-hermeticity.md:1`, `scripts/hermeticity/adapters/bash.json:2` (lines 24 and 38), `scripts/skill-usage-report.sh:1`, `test/hermeticity-lint.bats:1` (line 466), `test/scripts/board.bats:1`, and three divergent-design transcripts. `global-instructions/CLAUDE.md` and `guides/sandbox-tool-map.md` now have 0 hits, as the table's "0 after" says. The line pointers also hold: `docs/dev-cycle.md:89` lists `docs/working/feature-ideas*.md`, `idea-log.md:318` names "si-commit drops", and `roadmap.md:484` holds "The commit helper can commit a tree the tests did not see".

**Evidence:** LOGS/sweep-all.txt (2026-12-06T21:25:30Z, git grep exit 0); `docs/dev-cycle.md:89`, `docs/working/idea-log.md:318`, `docs/roadmap.md:484`

---

## Claim 13: Research doc's anchor section: before the adapter change only two spawn sites (`auto-approve-allowed-commands.bats spawns: curl`, `lite-review-fix-drift-prompt.bats spawns: claude`); after it, `generate-reports.bash spawns: claude` for both generate-reports suites; the indirect anchor "verified to fail with `test/skills` removed"; lint "139 test files (138 bash, 1 python)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:79-111,146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers today's tree, both with the adapter as committed and with a copy that drops `test/skills` from `search_dirs` (`--adapters`). It does not reproduce the pre-change state at an earlier commit.

- Without test/skills, the `--closure` union over all tracked suites is `test/auto-approve-allowed-commands.bats  spawns: curl` and `test/lite-review-fix-drift-prompt.bats  spawns: claude`, nothing else (LOGS/spawns-noskills.txt).
- With the committed adapter, four suites have spawns, adding `generate-reports.bats` and `generate-reports-web-grant.bats` (LOGS/spawn-suites-current.txt). Each reports `test/skills/generate-reports.bash  spawns: claude` (LOGS/closure-genrep.txt).
- Without test/skills, the closure of `test/generate-reports.bats` is just the suite itself (LOGS/closure-genrep-noskills.txt), so the anchor's grep fails.
- The full lint gives `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`, exit 0. The `--lang bash` run also exits 0 (LOGS/lint-all.txt, LOGS/lint-bash.txt).

**Evidence:** LOGS/spawns-noskills.txt, LOGS/spawn-suites-current.txt (21:25:44Z), LOGS/closure-genrep.txt (21:23:49Z, exit 0), LOGS/closure-genrep-noskills.txt (21:23:54Z, exit 0), LOGS/lint-all.txt (21:26:15Z, exit 0)

---

## Claim 14: Research doc "Gotchas": "FP-023 (a bare `! grep` in bats is ambiguous): the indirect anchor's negative check fails explicitly instead."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:139-140`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what FP-023 records in `docs/failure-patterns.md`. It does not establish whether the anchor's explicit check is right; Claim 31 covers the same citation in the test.

FP-023 is a different shape, a `run !` assertion with no bats version floor:
```
# docs/failure-patterns.md:165
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion fix:arm-the-assertion ref:7dfd8d7
```
The bare `! grep` pattern is FP-168, and the doc's own summary names it:
```
# docs/failure-patterns.md:310
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion fix:arm-the-assertion ref:da4811b
```
`docs/failure-patterns.md:108-109` reads "a bare `! grep` or an unanchored pattern in a bats test (`FP-060`, `FP-156`, `FP-168`)". The fix is to cite FP-168. Line 135's grep list would change the same way.

**Evidence:** `docs/failure-patterns.md:108-109,165,310`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 15: Research doc "For the dev cycle": `skill-usage-report.sh` "lost its only scripted caller with `flag-removal-candidates.sh`"; `classify_skill_path` "whose only caller was the deleted morning summary"; `lite-review.py` "lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:160-173`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers non-test callers in this tree at d077d614 and HEAD. It does not establish callers in other repos or in manual procedures (`guides/subtraction-checklist.md` names the report as a manual step).

- At d077d614, the only non-test caller of `classify_skill_path` was `scripts/lib/si-morning-summary.sh:1123: classified=$(classify_skill_path "$path")`. On HEAD there is none, only the definition `scripts/lib/skill-paths.sh:86` and its bats cases.
- `flag-removal-candidates.sh:165` (d077d614) set `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. On HEAD, no script, hook, workflow or skill runs it (paraphrased — no quote available because the claim covers the absence of a caller in `git grep -ln skill-usage-report`).
- lite-review.py's argv has no `--strict-mcp-config` (Claim 4).

**Evidence:** `scripts/lib/skill-paths.sh:86`, `scripts/flag-removal-candidates.sh:165` (at d077d614), `scripts/lite-review.py:170-176`

---

## Claim 16: "see `test/generate-reports.bats` for the pattern" (PATH-shim stub in `setup()`), with the same pointer in sandbox-tool-map.md ("`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`")

**Location:** `global-instructions/CLAUDE.md:329`, `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the suite's `setup()` and the sandbox-tool-map drift suite passing. It does not establish whether this is the simplest example of the pattern.

```
# test/generate-reports.bats:11, 25, 40-41 (inside setup(), which starts :9)
  mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"
  cat > "$TEST_TMPDIR/bin/claude" <<EOF
  chmod +x "$TEST_TMPDIR/bin/claude"
  PATH="$TEST_TMPDIR/bin:$PATH"
```
`bats test/sandbox-tool-map-drift.bats` exits 0, and `bats test/generate-reports.bats` exits 0 with 49 ok, 0 not ok.

**Evidence:** `test/generate-reports.bats:9-41`; LOGS/bats-sandbox-tool-map-drift.txt, LOGS/bats-generate-reports.txt (2026-12-06T21:27:28Z, both exit 0)

---

## Claim 17: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version." (and the checklist's own retirement note: "owner answer Q-423 [2] ... The dev cycle's deep audit will run a rewritten version of this pass")

**Location:** `guides/README.md:23`, `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commitment on record (the Q-423 [2] option text and a roadmap Idea). It does not establish that the port is scheduled; it is an Idea, not Next.

Q-423's option [2] reads "plus two roadmap Ideas: an outcome check in the cycle's claim spot-check, and a subtraction pass at the deep audit". `docs/roadmap.md:132` reads "- **Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04)". The checklist names "Step 5 of the self-improvement loop" (`:11`), which matches "its rounds, its Step 5".

**Evidence:** `docs/working/questions-archive.md:12912-12916`, `docs/roadmap.md:132`, `guides/subtraction-checklist.md:1-11`

---

## Claim 18: "`docs/working/hypothesis-backlog.md` — This repo's hypothesis backlog, kept as history since the loop that fed it was retired (its hypothesis log has been gitignored, local-only, since 2026-05)."

**Location:** `guides/cross-project-setup.md:44-46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracking status and the gitignore date. It does not establish which loop rounds wrote each backlog entry.

`git ls-files` lists `docs/working/hypothesis-backlog.md`, and the backlog's resolution log is keyed by loop rounds ("**Round 1 (2026-04-08):**"). `.gitignore:30` holds `docs/working/hypothesis-log.md`, added in `a6d7f6981 2026-05-18 chore(gitignore): untrack working artifacts and ignore .claude/`. The deleted `si-morning-summary.sh:310` read the backlog (`_project_state_broken_pipelines "$working_dir/hypothesis-backlog.md"`).

**Evidence:** `guides/cross-project-setup.md:44-46`, `.gitignore:30`, `docs/working/hypothesis-backlog.md:1-12`

---

## Claim 19: "Cron / overnight runs (H5, unverified): overnight runs (cron; the self-improvement loop this caveat first named is retired) need reworking to `devcontainer exec` non-interactively."

**Location:** `guides/devcontainer-setup.md:435-437`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the relabelled clause against decision 015. It does not establish the unchanged trailing sentence "decision 015 lists it as a Revisit trigger" (`:438`). That sentence predates the branch, and decision 015 records H5 under its consequences (`:97-98`), not under "## Revisit triggers" (`:102-108`). It is noted under Out of scope.

```
# docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98
non-host ~/.claude); SI-loop/cron launch paths must be reworked to `devcontainer exec`
or equivalent (H5 verification pending).
```

**Evidence:** `guides/devcontainer-setup.md:435-439`, `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:93-108`

---

## Claim 20: "Path-classification helpers shared with health-check and skill-usage-report." / "helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh."

**Location:** `hooks/log-usage.sh:17`, `test/scripts/skill-paths.bats:3-5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which live files source `scripts/lib/skill-paths.sh`. It does not establish that each consumer uses every helper (`classify_skill_path` has no live consumer, Claim 15).

The three files source the library: `scripts/health-check.sh:83` (`source "$REPO_ROOT/scripts/lib/skill-paths.sh"`), `scripts/skill-usage-report.sh:19` (`source "$SCRIPT_DIR/lib/skill-paths.sh"`) and `hooks/log-usage.sh:19`. Each uses `extract_*_name` (`skill-usage-report.sh:49`, `log-usage.sh:64-70`, `health-check.sh:113`). `bats test/scripts/skill-paths.bats` gives 23 ok, exit 0.

**Evidence:** `scripts/health-check.sh:82-83,111-113`, `scripts/skill-usage-report.sh:18-19,49`, `hooks/log-usage.sh:17-19,64-70`; LOGS/bats-test_scripts_skill-paths.bats.txt (2026-12-06T21:24:17Z, exit 0)

---

## Claim 21: "Path A (one approach dominates) and Path C (a build loop / overnight) render a static decision block and proceed without ever blocking."

**Location:** `patterns/requesting-user-input.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency with `workflows/divergent-design.md`'s path definitions. It does not establish runtime behaviour of any build loop.

`workflows/divergent-design.md:341` reads "**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).** Do **not** call `AskUserQuestion`".

**Evidence:** `patterns/requesting-user-input.md:93`, `workflows/divergent-design.md:319,341`

---

## Claim 22: "10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header and section numbering and `main()`'s call list. It does not establish the health check's full pass, which the orchestrator runs.

The header keeps `#  11. Document freshness` (`:61`), the section comment reads `# ── 11. Document freshness` (`:722`), and `main()` goes `check_skill_fixture_coverage` then `check_doc_freshness` (`:1110-1111`). `git grep 'check_feature_integration\|Feature integration' -- scripts test` returns nothing.

**Evidence:** `scripts/health-check.sh:57-64,719-722,1105-1115`

---

## Claim 23: "Skip .claude/ as well as .git/: Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the loop's history and the gitignore. It does not establish Claude Code's own worktree path from its source; the corroboration is the loop's comment and the gitignore.

```
# scripts/self-improvement.sh:502-505 (at d077d614)
# .worktrees/si-wt-<task>, beside the build loops' worktrees
# (build-loop.sh --worktree-base). It used to be .claude/wt-<task>, but Claude
# Code asks before a write under .claude/ other than its own .claude/worktrees/,
```
`.gitignore:39` holds `.claude/`. The prune is `-not -path "$REPO_ROOT/.claude/*"` (`:505`).

**Evidence:** `scripts/health-check.sh:482-506`, `scripts/self-improvement.sh:500-511` (at d077d614), `.gitignore:39`

---

## Claim 24: "The adapter's `search_dirs` list is searched as well, by basename, for every reference (literal ones included), and its matches are added to the closure; it is the only lookup that can resolve a path built from a variable. So each dir added there widens every suite's closure. `test/skills` joined it ... so `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` still reaches the runner it executes."

**Location:** `scripts/hermeticity/adapters/README.md:67-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `_resolve_basename_in_dirs` in the shell adapter path and the observed closures. It does not establish the python adapter's `module_path` behaviour.

```
# scripts/hermeticity-lint:584-600 (enclosing _resolve_basename_in_dirs, :561-601 — read)
    for tok in _shell_refs(text, cfg):
        # (1) literal, relative to the referring file — only for a plain path
        # (no $VAR / brace expansion, which we cannot evaluate statically).
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```
Step 2 runs for every token, whether or not step 1 matched, and step 1 only handles plain paths, so the lookup is additive. The executed closures (Claim 13) show the GEN resolution. The eval suites' closure gains `test/skills/runner-contract.bash` only with the dir: LOGS/closure-eval.txt has 3 entries, LOGS/closure-eval-noskills.txt has 2. `generate-reports.bats:14` is `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`.

**Evidence:** `scripts/hermeticity-lint:561-601`, `test/generate-reports.bats:12-14`; LOGS/closure-eval.txt, LOGS/closure-eval-noskills.txt, LOGS/closure-genrep*.txt

---

## Claim 25: "(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds two live `claude -p`.)"

**Location:** `scripts/hermeticity/adapters/README.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the present-tense "holds two live `claude -p`". It does not verify the "20 suites" count from 2026-07-14. The sentence predates the branch (a5ee57069); the branch only re-wrapped it inside its edited hunk.

The generator now has one invocation:
```
# test/skills/generate-reports.bash:285-286
  (cd "$temp_dir" && printf '%s' "$stdin_text" \
    | claude "${claude_args[@]}" \
```
At a5ee57069 (2026-07-14) it had two, `| claude -p \` at `:78` and `:94`. Tighten to "held two" or "holds one".

**Evidence:** `scripts/hermeticity/adapters/README.md:68`, `test/skills/generate-reports.bash:227-289`; `git show a5ee57069:test/skills/generate-reports.bash`

---

## Claim 26: Pre-existing: "resolves relative to the referring file first ..., then falls back to the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a variable" and bash.json `_comment`: "with search_dirs as the fallback for variable-built paths"

**Location:** `scripts/hermeticity/adapters/README.md:51-53`, `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the mechanism word "fallback" against `_resolve_basename_in_dirs`. It does not establish when these lines were written; both predate the branch and sit outside its diff lines. They are verdicted because the branch's new sentences in the same two files (`README.md:69-71`, `bash.json:29`) now state the opposite mechanism.

The code (quoted in Claim 24, `scripts/hermeticity-lint:584-600`) runs the search-dir lookup for every reference, not only when relative resolution fails. The function's docstring has the same word (`scripts/hermeticity-lint:569`: "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable"). A reader of `README.md:51-53` or `bash.json:24` would expect a new search dir to affect only variable-built references. Branch fix pass 2 corrected exactly that belief in the new lines (rubric A8). These older lines keep it, so each file now contradicts itself.

**Evidence:** `scripts/hermeticity/adapters/README.md:49-53,69-71`, `scripts/hermeticity/adapters/bash.json:24,29`, `scripts/hermeticity-lint:561-601`

---

## Claim 27: bash.json `_search_dirs_comment` (test/skills resolves GEN to the runner, the tree's indirect claude call site that test/hermeticity-lint.bats anchors; pulls runner-contract.bash into every eval suite's closure through eval-helpers.bash's variable-built source; "The lookup is additive, not a fallback ...") and the stub-rule `_comment` ("first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now")

**Location:** `scripts/hermeticity/adapters/bash.json:29,38`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the resolver, the closures and the whole-tree lint. It does not establish that a network call added to runner-contract.bash would flag every eval suite; that was inferred from the closure membership and not injected.

`eval-helpers.bash:11` is `source "$EVAL_HELPERS_DIR/runner-contract.bash"`, which is variable-built. The closure of an eval suite gains runner-contract.bash only with test/skills (Claim 24). `round-log-functions.bats` is in the deleted list. `generate-reports.bats` builds the shim (Claim 16), and the whole-tree `--lang bash` lint exits 0, so the stub rule recognizes it.

**Evidence:** `scripts/hermeticity/adapters/bash.json:29,36-42`, `test/skills/eval-helpers.bash:10-11`; LOGS/lint-bash.txt (exit 0), LOGS/closure-eval*.txt

---

## Claim 28: "Success is judged from the JSON envelope (is_error, subtype), not the exit code"

**Location:** `scripts/lite-review.py:38-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `main()`'s success test. It does not establish the CLI's envelope semantics.

`if env.get("is_error") or env.get("subtype") != "success":` (`:218`). `proc.returncode` appears only in the not-JSON error message (`:181`), and `num_turns` is recorded (`:236`) but never tested.

**Evidence:** `scripts/lite-review.py:166-182,203-252`

---

## Claim 29: "which a caller (then flag-removal-candidates.sh, since retired) read as "no removal candidates""

**Location:** `scripts/skill-usage-report.sh:102-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the deleted caller's existence and its use of the report. It does not re-check the historical truncation incident.

At d077d614, `scripts/flag-removal-candidates.sh:14` had `#   --with-usage     Also run skill-usage-report.sh and include never-invoked items` and `:165` had `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. The file is in the deleted list.

**Evidence:** `scripts/skill-usage-report.sh:100-108`; `scripts/flag-removal-candidates.sh:14,165` (at d077d614)

---

## Claim 30: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of "Merging replicate verdicts" below)" and "a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:509-510,619-622`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the cross-reference target and the replication-contract bats suite. It does not establish any scripted reader; on HEAD no script parses `**Replication:**` / `**Commit:**`, and the only automated check is the spec-mandate case.

The heading `#### Merging replicate verdicts (most-severe-wins)` is at `:547`, below `:510`. Its item `3. **Record per-replicate verdicts on every merged claim, inside the standard schema.**` (`:589`) holds "The header MUST carry ... a bolded `**Commit:** <reviewed HEAD short SHA>` line" (`:615-618`). `git grep 'Replication:\|\*\*Commit:\*\*' -- scripts hooks test skills workflows` finds only the spec and `test/skills/code-review-factcheck-replication.bats:115-117`. `bats test/skills/code-review-factcheck-replication.bats` gives 18 ok, exit 0.

**Evidence:** `skills/code-review/SKILL.md:500-511,547,589-622`, `test/skills/code-review-factcheck-replication.bats:109-120`; LOGS/bats-test_skills_code-review-factcheck-replication.bats.txt (21:24:17Z, exit 0)

---

## Claim 31: "# Not a bare `! grep` (FP-023): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited failure-pattern ID. It does not cover the check's behaviour, which is right: it uses an explicit `if ...; then ... return 1; fi` (`:898-901`).

As in Claim 14, `docs/failure-patterns.md:165` records FP-023 as "run-bang-assertion-ambiguous-without-version-floor". The bare-`! grep` pattern is `FP-168` (`:310`, "bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion"). Cite FP-168.

**Evidence:** `test/hermeticity-lint.bats:893-903`, `docs/failure-patterns.md:165,310`

---

## Claim 32: Anchor-section comment and cases: "These anchors pinned the self-improvement loop's scripts until that loop was retired (Q-423 [2]). Its scripts were the tree's only INDIRECT call sites ... The first anchor fails without that dir." / "Indirect: the suite holds no `claude` call of its own that the matcher reports on its own line" / "Those suites reach a real `claude` call site (asserted above) and are still clean, which is only true because their PATH-shim stubs are recognized" (with skill-paths/replication comments and divergent-design/dev-cycle rewordings)

**Location:** `test/hermeticity-lint.bats:878-919`; also `test/skills/code-review-factcheck-replication.bats:110-113`; `workflows/divergent-design.md:319,341,344,346,445,611`; `skills/dev-cycle/SKILL.md:547`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the anchor suite's pass, the closure facts it states, and the reworded workflow text against `scripts/build-loop.sh`'s brief. It does not establish that any live run emits DD's round-claim section, which no live producer now has.

- `bats test/hermeticity-lint.bats`: 52 ok, 0 not ok, exit 0. With test/skills removed, the generate-reports closure loses the runner (Claim 13), so the first anchor fails. The suite's own closure line carries no `spawns:` (LOGS/closure-genrep.txt line 1 is bare `test/generate-reports.bats`). `generate-reports-web-grant.bats:30,66-68` writes and prepends its own `bin/claude` shim.
- DD `:346`, "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run)", agrees with `:319` ("a non-interactive run — a build loop, or any `/away` batch"), with `:341`, and with `scripts/build-loop.sh:2374`: "No clear winner: proceed on divergent design's Path C tentative pick". `:445` and `:611` frame the loop as retired history. `.gitignore:28` ignores `docs/working/feature-ideas-round-*.md`, and `git log --all` has no commit of `feature-ideas-round-1.md` ("never committed").
- `:344` "no script reads the section": no live script greps the heading (paraphrased — no quote available because the claim covers the absence of a reader).
- `skills/dev-cycle/SKILL.md:547` drops the archive-working-docs sentence, and the sweep finds no remaining reference in skills/.

**Evidence:** `test/hermeticity-lint.bats:878-919`, `workflows/divergent-design.md:319,341-346,445,611`, `scripts/build-loop.sh:2374`, `.gitignore:28`; LOGS/bats-test_hermeticity-lint.bats.txt (21:24:17Z, exit 0)

---

## Claim 33a: Commit messages: "the 20 loop-only test files"; "Fix the seven amber rows of pass 1"; "No red; six amber" (pass 2); "Q-125 check pair"; "test/skills joins the bash adapter's search dirs ... the anchor fails without it"; "hermeticity-lint is clean"

**Location:** `git log d077d614..HEAD` (9c392ac1, a3740e8f, 30aa4603, dd782693, 36f4deee)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and mechanical statements against the deleted list, the rubric and the lint. It does not cover the health-check sentence (Claim 33b).

- The deleted list has 23 test files. Removing `q125-verify-check.bats`, `archive-working-docs.bats` and `flag-removal-candidates.bats` (counted with their scripts) leaves 20.
- The rubric's Must Address table has A1-A7 from pass 1 and A8-A13 from pass 2, so seven and six amber.
- The Q-125 pair is `docs/working/q125-verify-check.sh` plus `test/q125-verify-check.bats`.
- The lint exits 0 (LOGS/lint-all.txt), and the anchor claim is Claim 13.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:25-39`; LOGS/lint-all.txt (21:26:15Z, exit 0)

---

## Claim 33b: "Health check passes on the branch (fast and slow bats)"

**Location:** commit 9c392ac1 body
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond the individual suites run here (hermeticity-lint, guides-paste-check, code-review-factcheck-replication, skill-paths, utility-smoke, sandbox-tool-map-drift and generate-reports, all exit 0). It does not establish a health-check pass at 9c392ac1 or HEAD.

The brief bars running `scripts/health-check.sh` (it takes a repo-wide lock), and the orchestrator runs it, so this is an executable guarantee whose execution was blocked here (paraphrased — no quote available because the claim is a past run's outcome, not code).

**Evidence:** LOGS/bats-*.txt (2026-12-06T21:24:17Z-21:27:28Z, all exit 0)

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:139`): cites FP-023 for "a bare `! grep`"; FP-023 is the `run !` version-floor pattern. Cite FP-168.
- **Claim 26** (`scripts/hermeticity/adapters/README.md:51-53`, `bash.json:24`, pre-existing, outside the diff lines): calls the `search_dirs` lookup a "fallback"; the code always runs it, additively. The branch's new lines in the same files now say the opposite.
- **Claim 31** (`test/hermeticity-lint.bats:897`): same wrong FP-023 citation for a bare `! grep`; should be FP-168.

### Stale
- **Claim 25** (`scripts/hermeticity/adapters/README.md:68`, pre-existing sentence re-wrapped by the branch): "the generator ... holds two live `claude -p`"; it now holds one (`generate-reports.bash:286`).

### Mostly Accurate
- **Claim 7** (`docs/decisions/log.md:116`): "~10,600-line deletion" is the 12-03 estimate; the branch deletes 10,764.

### Unverifiable
- **Claim 33b** (commit 9c392ac1): "Health check passes on the branch" needs a `scripts/health-check.sh` run, which the brief reserves for the orchestrator.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3-r3.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope:
  - `guides/devcontainer-setup.md:438`: "decision 015 lists it as a Revisit trigger" predates the branch, and decision 015 records H5 under consequences, not revisit triggers.
  - `scripts/hermeticity-lint:569`'s docstring uses the same "fallback" word as Claim 26.
  - Execution logs are in the scratchpad, not `docs/reviews/execution-logs/`, per the preamble's write rule.
- Escalate: nothing
