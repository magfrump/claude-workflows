Commit: 36f4deee

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal`, branch `chore/retire-self-improvement`)
**Scope:** Full branch, `git diff d077d614...HEAD` (modified and added files; deletions checked by stat and sweep). Final confirming pass, replicate r2 of k=3.
**Checked:** 2026-12-06
**Total claims checked:** 34
**Summary:** 31 verified, 0 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern, and no Incorrect verdict is a fabrication (both are a mechanism described as "fallback" where the code runs the lookup on every reference), so the log is not updated.

Execution logs for every `executed` claim are in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review3/fc-r2/logs/` (called `$LOGS` below). Every command ran with cwd `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal` unless stated otherwise. The copied adapter dir without `test/skills` is `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review3/fc-r2/adapters-noskills/`, called `$NOSKILLS`.

---

## Claim 1: "Suppressed because many sourced paths are relative to the script's own dir, while shellcheck resolves them from where it runs (for example devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, scripts under scripts/, hooks/ and test/skills/, and committed probes under docs/reviews/), and a few files (a probe, two bats suites) source a path built at run time."

**Location:** `.shellcheckrc:14-19`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim that SC1091 still fires under `-x` for these causes, using shellcheck 0.9.0 over every tracked `.sh`/`.bash`/`.bats` outside `archive/` and `external/` (392 files). It does not establish that shellcheck versions other than 0.9.0 behave the same.
**Legibility-target:** for-author

`shellcheck --norc -x devcontainer-config/cc-push.sh` (2026-12-06T13:20:40-08:00, exit 1) reports `cc-push.sh line 214: source "$CC_PUSH_DIR/cc-gitdir.sh"` with `SC1091 (info): Not following: cc-gitdir.sh: openBinaryFile: does not exist`. The same run with `-P SCRIPTDIR` reports no SC1091, which supports the "relative to the script's own dir" mechanism. Over the whole tree, `--norc -x` gives 55 SC1091 notes, in `devcontainer-config/` (3), `docs/reviews/execution-logs/` (11), `hooks/` (2), `scripts/` (10), `test/` (4) and `test/skills/` (6) (paraphrased, no quote available because this is a count over 55 output lines; see `$LOGS/sc1091-all-x.txt`). With `-P SCRIPTDIR` three remain, which matches "a probe, two bats suites":

```
docs/reviews/execution-logs/q058-648124c/esc.sh:18:48: note: Not following: ./fns.sh ...
test/cc-isolated-functions.bats:19:10: note: Not following: ./cc-isolated.sh ...
test/generate-reports.bats:452:14: note: Not following: ./runner.bash ...
```

Each of the three sources a variable path: `. "$W/fns.sh"` (`esc.sh:18`), `source "$CONFIG_SRC/cc-isolated.sh"` (`test/cc-isolated-functions.bats:19`) and `source "$skill_dir/runner.bash"` (`test/generate-reports.bats:452`). The `test/` suites outside `test/skills/` (for example `test/cc-push.bats:481`) also hit SC1091, and the "for example" wording covers them.

**Evidence:** `.shellcheckrc:14-19`; `devcontainer-config/cc-push.sh:214`; `$LOGS/sc-ccpush-norc.txt`, `$LOGS/sc-ccpush-scriptdir.txt`, `$LOGS/sc1091-all-x.txt`, `$LOGS/sc1091-all-scriptdir.txt` (commands: `shellcheck --norc -x [-P SCRIPTDIR] -f gcc` via `xargs -a $LOGS/files.txt`, run 2026-12-06T13:20-13:22-08:00, the per-file runs exited 1 because they had findings, and the pipelines exited 0)

---

## Claim 2: "A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`) ..."

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked, non-history code under `scripts/`, `hooks/`, `test/`, `devcontainer-config/`, `profiles/`, `skills/` and `workflows/`, with history (`archive/`, `docs/`, `runs/`) excluded. It does not establish that nothing outside the repo (the host image, a user's cron) runs `claude -p`.
**Legibility-target:** for-author

The only argv-level headless calls are `scripts/lite-review.py:170` (`"claude", "-p",`) and `test/skills/generate-reports.bash:233-286` (`local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"` … `| claude "${claude_args[@]}" \`). The other files that run `claude` are interactive (`devcontainer-config/cc-isolated.sh:1007` `devcontainer exec "${dc[@]}" claude`, `profiles/interview/install.sh:101` `exec claude "\$@"`) or a version probe (`profiles/interview/preflight.sh:108`). Test-suite hits (`test/lite-review-fix-drift-prompt.bats:73`, `test/hermeticity-lint.bats` fixtures) run against stubs. `workflows/review-fix-loop.md:151` describes lite-review's call.

**Evidence:** `scripts/lite-review.py:165-185`; `test/skills/generate-reports.bash:233-289`; `devcontainer-config/cc-isolated.sh:1007`; `profiles/interview/install.sh:101`; `profiles/interview/preflight.sh:108`

---

## Claim 3: "... gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads; ... `--allowedTools` grants count too, and a web tool is network egress."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with what the two callers do and with the in-repo probe records. It does not establish the CLI's own behaviour (no live `claude` in this container), and it does not establish the `--permission-mode acceptEdits` / `--add-dir` rung, which no live caller uses.
**Legibility-target:** for-author

No-tools rung: `scripts/lite-review.py:174-178` passes `"--tools", "",` and `cwd=empty_cwd,  # empty non-repo dir`. Read-only rung: generate-reports runs every mode "in a fresh temp directory" (`generate-reports.bash:74-75`) with "`--tools` the runner's list, never a write-capable tool (runner-contract.bash)" (`:85-86`). Bash rung: `runner-contract.bash:18-22` says "Bash is the one exception, and only as FIXTURE_BASH=deny-record", and that mode adds `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` (`generate-reports.bash:137`). `--allowedTools` as a grant: `generate-reports.bash:87-89` says "--tools offers a tool, it does not grant it", and the 2026-11-20 probe note at `:158-160` records that only `--allowedTools` cleared WebFetch's denial.

**Evidence:** `scripts/lite-review.py:165-180`; `test/skills/generate-reports.bash:74-89,137,153-161`; `test/skills/runner-contract.bash:16-22`

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet); `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with generate-reports.bash's argv and its recorded observations, and lite-review.py's argv. It does not establish the CLI behaviour by execution (blocked: no live `claude` in this container, constraint H3).
**Legibility-target:** for-author

`test/skills/generate-reports.bash:81-83`: "`--strict-mcp-config` no account MCP connectors (Claude Docs create/update/ delete leaked into every run without it, even under --tools "" ...)". `:76-80`: "`--restricted` ... user and project settings files (and so the user's hooks) are ignored" and "`--safe-mode` no memory files, user skills, plugins, hooks or custom agents". The argv carries all three: `:233-234` `--strict-mcp-config --restricted --safe-mode)`. lite-review.py's argv (`:169-176`) has no `--strict-mcp-config`, as the parenthesis says.

**Evidence:** `test/skills/generate-reports.bash:74-84,233-234`; `scripts/lite-review.py:169-176`

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone (log rows 24, 37)."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both live callers' JSON paths. It does not establish anything about generate-reports' non-transcript mode, which asks for text, not JSON, and so falls outside the clause (it is judged by exit code there).
**Legibility-target:** for-author

lite-review.py: `if env.get("is_error") or env.get("subtype") != "success":` (`scripts/lite-review.py:216`), and it never reads `proc.returncode` except in an error message (`:184`). generate-reports.bash, transcript mode (`--output-format stream-json`, `:236-238`): `elif .is_error == true then "error"` (`:306`), plus `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:291`). It reads no `subtype`, and "where it is read" covers that. Row 24 records the silent-failure lesson ("the two divergences fail *silently* — the run still exits 0"), and row 37 records "NOT `--bare`, which disables OAuth" (`docs/decisions/log.md:48,61`).

**Evidence:** `scripts/lite-review.py:165-218`; `test/skills/generate-reports.bash:233-310`; `docs/decisions/log.md:48,61`

---

## Claim 6: Row 93's references: "decision [005] ... [020] ... log row 57 ... row 24's clause ... `claude_headless_flags()` ... Decisions [008], [010] and [012] ... Q-350, its 'Plus:' item ... Q-423 [2] ... `docs/working/research-2026-12-03-...` ... `docs/working/research-2026-12-06-...`"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and content-match of every record, row, Q-ID and path the row names. It does not establish the owner's intent beyond what the archive entries say.
**Legibility-target:** for-orchestrator-synthesis

All five decision files exist (`005-validation-step-self-improvement.md`, `008-hypothesis-screening-workflow.md`, `010-si-rewrite-three-phase.md`, `012-hypothesis-grammar-for-user-surfaced-evaluation.md`, `020-self-improvement-loop-dogfoods-repo-process.md`). Row 57: "**The self-improvement loop (`scripts/self-improvement.sh`) will be resumed, not retired.**" (`log.md:80`). Row 24: "built by a single `claude_headless_flags()` helper" (`log.md:48`). Q-350's answer line: "Plus: retire scripts/self-improvement.sh (roadmap Next 3)" (`questions-archive.md:12762`). Q-423: `**Status:** ANSWERED` / `Q-423: [2]`, with option [2] "Retire, then port the two gaps" (`questions-archive.md:12894-12896`). Both research docs exist.

**Evidence:** `docs/decisions/log.md:48,61,80,116`; `docs/working/questions-archive.md:12760-12762,12894-12920`; `docs/decisions/005-*.md`…`020-*.md`

---

## Claim 7: "research ... found three of its twenty jobs (rows O, Q and S), forming two use cases, with no other home ... a size-cap waiver for this ~10,600-line deletion. The loop had not run since June 2026"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the 2026-12-03 research doc and Q-423. It does not re-derive the 20-row coverage table.
**Legibility-target:** for-orchestrator-synthesis

Research doc: "Of the twenty things it does (rows A to T), seventeen have a home ... Three rows (O, Q and S) describe two use cases that have none" and "(newest archived round report, timestamped 2026-06-23)" (`research-2026-12-03-retire-self-improvement-research.md:312-318`). "about 10,600 counted lines" (`:204`). The actual deleted-file total is 10,764 (Claim 10), and "~10,600" is the research's estimate that the waiver was granted against.

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:200-206,310-320`; `docs/working/questions-archive.md:12894-12915`

---

## Claim 8: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement loop, and left Relevant paths then: the METRIC rows below no longer have a reader." / "...aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`
**Type:** Architectural / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim that no tracked script reads METRIC rows on the branch. It does not establish that no external tool reads them.
**Legibility-target:** for-author

`git grep -n METRIC -- scripts hooks skills workflows devcontainer-config` returns nothing on HEAD (paraphrased, no quote available because the claim covers absence of code). At d077d614 every hit was in `scripts/lib/si-morning-summary.sh` (for example `:1255` `| "METRIC\t\(.event)\t\(.name)\tduration_ms"),` and `:1319`), so the morning summary was both producer and reader.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`; `d077d614:scripts/lib/si-morning-summary.sh:1219-1319`

---

## Claim 9: "(`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06.)"

**Location:** `docs/thoughts/code-review-evaluation-state.md:385`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit identity, date and the rubric-selection fix. It does not re-test the fixed selector.
**Legibility-target:** for-author

`git show a9fa0ba6`: `a9fa0ba61 2026-07-30 feat(code-review): evidence-gate Confirmed Good, label clean runs, fix rubric selection`. It touches `scripts/self-improvement.sh` (+67) and adds the comment "The old selector was `ls -1 .../code-review-rubric*.md | head -1` ..." and `select_run_rubric() {`. The other two edits in this file (`:31-32`, `:183`) only add "removed 2026-12-06" notes.

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:8,31-32,183,385`; commit `a9fa0ba6` (`scripts/self-improvement.sh` hunk)

---

## Claim 10: "33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26-28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file count, line total and reconciliation. It does not establish that 10,627 appears literally in the 2026-12-03 doc, which gives the addends, not the total.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat --diff-filter=D d077d614...HEAD | awk ...` printed `33 files, 10764 deleted lines` (2026-12-06T13:24-08:00, exit 0). The 2026-12-03 doc lists "(2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219)" (`research-2026-12-03-...:204-205`), and python3 gives `10627`. `10627-146+266+17` gives `10764`. At d077d614, `wc -l` gives 146 (`guides/subtraction-checklist.md`), 266 (`docs/working/q125-verify-check.sh`) and 17 (`scripts/lib/json-utils.sh`).

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26-28`; `docs/working/research-2026-12-03-retire-self-improvement-research.md:204-205`; the command output is in this session's transcript only (not captured to `$LOGS`; re-run `git diff --numstat --diff-filter=D d077d614...HEAD`)

---

## Claim 11: The sweep table (per-file hit counts and outcomes)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:34-74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed file's hit count, using the doc's own patterns plus every deleted test file's basename, with the doc's history exclusions. It does not judge whether each "leave alone" call is right.
**Legibility-target:** for-orchestrator-synthesis

The re-run (2026-12-06T13:24:30-08:00, exit 0, `$LOGS/sweep.txt`) matches every count in the table, for example `.gitignore:2`, `docs/decisions/log.md:6`, `docs/roadmap.md:15`, `docs/working/questions-archive.md:123`, `scripts/hermeticity/adapters/bash.json:2`, `test/hermeticity-lint.bats:1` (at `:466`, the "self-improvement.sh, the incident file" comment), `test/scripts/board.bats:1` (`:231` `-e 'claude_headless_flags'`) and three DD transcripts. No file outside the table and the history paths has a hit. `global-instructions/CLAUDE.md` and `guides/sandbox-tool-map.md` have 0 hits, as the "0 after" says.

**Evidence:** `$LOGS/sweep.txt`; `test/hermeticity-lint.bats:466`; `test/scripts/board.bats:231`; `scripts/skill-usage-report.sh:104`

---

## Claim 12: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-16`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files at d077d614 and HEAD. It does not cover out-of-repo callers.
**Legibility-target:** for-author

At d077d614 the only sourcing site is `scripts/self-improvement.sh:286` `source "$SCRIPT_DIR/lib/json-utils.sh"`. The only other hit is a prose mention in `docs/working/si-trust-evidence-2026-10-14.md:29`. On HEAD the hits are only row 93, the research doc and that working doc.

**Evidence:** `d077d614:scripts/self-improvement.sh:285-286`; `docs/working/si-trust-evidence-2026-10-14.md:29`

---

## Claim 13: Anchor section: "before any adapter change, reported only two spawn sites: `test/auto-approve-allowed-commands.bats spawns: curl` and `test/lite-review-fix-drift-prompt.bats spawns: claude`, both direct ... verified to fail with `test/skills` removed ... 139 test files (138 bash, 1 python)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:84-121,163-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closures of every tracked `.bats` under the adapter without `test/skills`, the anchor greps with and without it, and the whole-tree lint counts. It does not establish ground-truth hermeticity (`confine-tests.sh` cannot run here).
**Legibility-target:** for-orchestrator-synthesis

With `$NOSKILLS`, the union of `spawns:` lines over every tracked `.bats` closure is exactly `test/auto-approve-allowed-commands.bats  spawns: curl` and `test/lite-review-fix-drift-prompt.bats  spawns: claude` (`$LOGS/spawns-noskills.txt`). With the shipped adapter, both `generate-reports.bats` and `generate-reports-web-grant.bats` closures list `test/skills/generate-reports.bash  spawns: claude`. Without it, `generate-reports.bats`'s closure is the suite alone, and the anchor's grep exits 1 (`$LOGS/anchors-noskills.txt`). `scripts/hermeticity-lint --root .` printed `139 test file(s) checked, no unstubbed network spawns.` and `--lang bash` printed `138` (both exit 0).

**Evidence:** `$LOGS/spawns-noskills.txt`, `$LOGS/closure-genrep.txt`, `$LOGS/closure-genrep-noskills.txt`, `$LOGS/anchors-noskills.txt`, `$LOGS/lint-root.txt`, `$LOGS/lint-bash.txt` (2026-12-06T13:23-13:26-08:00, each exit 0 except the "without" grep, exit 1 as expected)

---

## Claim 14: "`scripts/skill-usage-report.sh` lost its only scripted caller with `flag-removal-candidates.sh`" / "`classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted morning summary" / "`scripts/lite-review.py` ... lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:150-173`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripted callers in tracked code. It does not cover manual or out-of-repo use, or tests (classify_skill_path keeps tests in `test/scripts/skill-paths.bats:88-124`).
**Legibility-target:** for-author

At d077d614 the only call outside its definition is `scripts/lib/si-morning-summary.sh:1123` `classified=$(classify_skill_path "$path")`. On HEAD there are none outside the definition and tests. `git grep skill-usage-report -- scripts hooks devcontainer-config skills workflows` on HEAD finds only comments (`hooks/log-usage.sh:17,31`). lite-review.py's argv has no `--strict-mcp-config` (Claim 4).

**Evidence:** `d077d614:scripts/lib/si-morning-summary.sh:1123`; `scripts/lib/skill-paths.sh:86`; `hooks/log-usage.sh:17,31`; `scripts/lite-review.py:169-176`

---

## Claim 15: "`docs/dev-cycle.md` line 89 lists the loop's `docs/working/feature-ideas*.md` files as a brainstorm idea source"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:147-149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line reference. It does not establish whether the row should stay.
**Legibility-target:** for-author

`docs/dev-cycle.md:89`: `| Feature ideas | docs/working/feature-ideas*.md | the self-improvement loop's idea files |`.

**Evidence:** `docs/dev-cycle.md:89`

---

## Claim 16: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern" / "Pattern: `test/generate-reports.bats` (`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`)."

**Location:** `global-instructions/CLAUDE.md:329`; `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the three-step pattern in the suite's `setup()`. It does not establish the stub's strictness.
**Legibility-target:** for-author

`test/generate-reports.bats` `setup()` (`:9`): `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"` (`:11`), `cat > "$TEST_TMPDIR/bin/claude" <<EOF` (`:25`), `chmod +x "$TEST_TMPDIR/bin/claude"` (`:40`), `PATH="$TEST_TMPDIR/bin:$PATH"` (`:41`). The guide's `mkdir "$TEST_TMPDIR/bin"` is a simplified version of the `mkdir -p` line.

**Evidence:** `test/generate-reports.bats:9-41`

---

## Claim 17: "**`docs/working/hypothesis-backlog.md`** — This repo's hypothesis backlog, kept as history ... (its hypothesis log has been gitignored, local-only, since 2026-05)."

**Location:** `guides/cross-project-setup.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the backlog's existence and the date the gitignore entry was added. It does not establish the local file's state on any machine.
**Legibility-target:** for-author

`.gitignore:30` is `docs/working/hypothesis-log.md`. The commit that added it is `a6d7f6981 2026-05-18 chore(gitignore): untrack working artifacts and ignore .claude/`. `docs/working/hypothesis-backlog.md` is tracked.

**Evidence:** `.gitignore:30`; commit `a6d7f6981`; `docs/working/hypothesis-backlog.md`

---

## Claim 18: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version." / "The dev cycle's deep audit will run a rewritten version of this pass"

**Location:** `guides/README.md:23`; `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the claim that the owner chose this port and that it is on the roadmap. It does not establish that it is scheduled or built: it is an Idea.
**Legibility-target:** for-author

Q-423's option [2] (answered) reads "two roadmap Ideas: an outcome check in the cycle's claim spot-check, and a subtraction pass at the deep audit". `docs/roadmap.md:132`: "**Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04)."

**Evidence:** `docs/working/questions-archive.md:12894-12915`; `docs/roadmap.md:132`

---

## Claim 19: "Path-classification helpers shared with health-check and skill-usage-report." / "helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh."

**Location:** `hooks/log-usage.sh:17`; `test/scripts/skill-paths.bats:3-5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tracked files source `scripts/lib/skill-paths.sh`. It does not establish which helper each uses.
**Legibility-target:** for-author

Sourcing sites: `hooks/log-usage.sh:19`, `scripts/health-check.sh:83` `source "$REPO_ROOT/scripts/lib/skill-paths.sh"`, and `scripts/skill-usage-report.sh:19` `source "$SCRIPT_DIR/lib/skill-paths.sh"`. No other file sources it. `bats test/scripts/skill-paths.bats` passed 23/23 (2026-12-06T13:23:48-08:00 run, exit 0).

**Evidence:** `hooks/log-usage.sh:17-19`; `scripts/health-check.sh:82-83`; `scripts/skill-usage-report.sh:18-19`; `$LOGS/bats-run.txt`

---

## Claim 20: "Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history of the loop's worktree base and the repo's own record of Claude Code's `.claude/worktrees/`. It does not establish Claude Code's behaviour independently.
**Legibility-target:** for-author

Commit `0a4e42d92` (2026-07-22) set `WORKTREE_BASE="${WORKTREE_BASE:-$REPO_DIR/.claude/wt}"` with the comment "live in .claude/worktrees/". The script at d077d614 records the later move: "It used to be .claude/wt-<task>, but Claude Code asks before a write under .claude/ other than its own .claude/worktrees/" (`self-improvement.sh:503-504`). `.gitignore:39` is `.claude/`.

**Evidence:** commit `0a4e42d92` (`scripts/self-improvement.sh` hunk); `d077d614:scripts/self-improvement.sh:500-511`; `.gitignore:39`

---

## Claim 21: "The adapter's `search_dirs` list is searched as well, by basename, for every reference (literal ones included), and its matches are added to the closure; it is the only lookup that can resolve a path built from a variable. So each dir added there widens every suite's closure. `test/skills` joined it when the self-improvement loop was retired, so `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` still reaches the runner it executes."

**Location:** `scripts/hermeticity/adapters/README.md:69-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resolver's behaviour and the GEN reach. It does not cover the Python adapter's `module_path` resolver.
**Legibility-target:** for-author

`_resolve_basename_in_dirs` runs step (2) for every token, with no condition on step (1):

```python
# scripts/hermeticity-lint:593-600
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
            for ext in exts:
                cand = root / d / (base + ext)
                if cand.is_file():
                    out.append(cand.resolve())
    return out
```

Step (1) runs only on `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`:586`), so a `$VAR` token can only resolve through step (2). GEN is `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"` (`test/generate-reports.bats:14`), run as `run bash "$GEN" demo` (`:64`). The closure reaches the runner with `test/skills` in the list and does not reach it without (Claim 13).

**Evidence:** `scripts/hermeticity-lint:561-601`; `test/generate-reports.bats:12-14,64`; `$LOGS/closure-genrep.txt`, `$LOGS/closure-genrep-noskills.txt`

---

## Claim 22: "(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds two live `claude -p`.)"

**Location:** `scripts/hermeticity/adapters/README.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "two live `claude -p`" count in `test/skills/generate-reports.bash`. It does not re-count the "20 suites". This branch only re-wrapped the line, but the line is in the branch's diff.
**Legibility-target:** for-author

When the sentence was written (`a5ee57069`, 2026-07-14), the generator had two call sites, `:78` `| claude -p \` and `:94` `| claude -p \`. On HEAD it has one, `test/skills/generate-reports.bash:286` `| claude "${claude_args[@]}" \`, with `-p` inside the array (`:233`). The text should read "holds a live `claude -p`".

**Evidence:** `scripts/hermeticity/adapters/README.md:68`; `test/skills/generate-reports.bash:233,286`; `a5ee57069:test/skills/generate-reports.bash:78,94`

---

## Claim 23: "resolves **relative to the referring file first** ..., then falls back to the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a variable"

**Location:** `scripts/hermeticity/adapters/README.md:50-53`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fallback mechanism against `_resolve_basename_in_dirs`. This is pre-existing text that the branch did not edit, but it now contradicts the branch's new sentence 17 lines below (Claim 21) and the new `_search_dirs_comment` (Claim 24). The same "fallback" wording is in the resolver's docstring (`scripts/hermeticity-lint:569`), also not on this branch.
**Legibility-target:** for-author

The code never falls back: step (2) runs for every token whether step (1) matched or not (`scripts/hermeticity-lint:593-600`, quoted in Claim 21). The pass-2 fix (rubric row A8) corrected `README.md:69-70` and `bash.json:29` but left this bullet, so the README now describes the same lookup as a fallback in `:50-53` and as additive in `:69-71`. In practice the effect is only over-approximation, which errs on the safe side (Claim 13's closure diff shows only the two generate-reports suites change).

**Evidence:** `scripts/hermeticity/adapters/README.md:50-53,69-71`; `scripts/hermeticity-lint:561-601`

---

## Claim 24: `_search_dirs_comment`: "test/skills is here so generate-reports.bats's GEN=... resolves to the runner: ... that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors. The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source) ... The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included) ..."

**Location:** `scripts/hermeticity/adapters/bash.json:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GEN reach, the claim that it is the only indirect site, the runner-contract reach for all 23 `test/skills/*-eval.bats`, and the additive lookup. It does not cover eval suites that do not load eval-helpers.
**Legibility-target:** for-author

`eval-helpers.bash:11` `source "$EVAL_HELPERS_DIR/runner-contract.bash"` is variable-built. For each of the 23 `test/skills/*-eval.bats`, the closure lists `test/skills/runner-contract.bash` with the shipped adapter and does not list it with `$NOSKILLS` (`$LOGS/eval-closures.txt`: `23 with=1 without=0`). The indirect-site and additive parts match Claims 13 and 21.

**Evidence:** `scripts/hermeticity/adapters/bash.json:29-30`; `test/skills/eval-helpers.bash:5-11`; `$LOGS/eval-closures.txt` (2026-12-06T13:24-08:00, loop of `scripts/hermeticity-lint --root . [--adapters $NOSKILLS] --closure <suite>`, each exit 0)

---

## Claim 25: "Resolution is relative to the referring file first (...), with search_dirs as the fallback for variable-built paths."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "fallback" mechanism. This is pre-existing text (the research doc says "Line 24 left as history"), but it sits five lines above the new `_search_dirs_comment`, which says the opposite ("additive, not a fallback").
**Legibility-target:** for-author

This is the same mechanism error as Claim 23. The code searches `search_dirs` for every reference (`scripts/hermeticity-lint:593-600`). The adapter file now gives two conflicting descriptions of one lookup (`:24` "fallback" against `:29` "additive, not a fallback"). The research doc treats `:24` as history for its 4d39475 mention, and the "fallback" clause is a live description of current behaviour.

**Evidence:** `scripts/hermeticity/adapters/bash.json:24,29`; `scripts/hermeticity-lint:593-600`

---

## Claim 26: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now): a file named after the binary is created AND a dir is prepended to PATH."

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim that generate-reports.bats's stub matches the rule. It does not test the regex against other shapes.
**Legibility-target:** for-author

`test/generate-reports.bats:25` `cat > "$TEST_TMPDIR/bin/claude" <<EOF` and `:41` `PATH="$TEST_TMPDIR/bin:$PATH"` satisfy both `all_of` patterns. The whole-tree lint is green while the suite reaches a claude call site (Claim 13). `test/round-log-functions.bats` is in the deleted list.

**Evidence:** `scripts/hermeticity/adapters/bash.json:38-42`; `test/generate-reports.bats:25,41`; `$LOGS/lint-bash.txt`

---

## Claim 27: "Success is judged from the JSON envelope (is_error, subtype), not the exit code - headless exit codes are unreliable for this."

**Location:** `scripts/lite-review.py:38-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main()`'s success test. It does not cover the non-JSON path, which exits with the code in the message.
**Legibility-target:** for-author

`scripts/lite-review.py:215-218`: `# judge by the envelope, not the exit code` / `if env.get("is_error") or env.get("subtype") != "success":`. `num_turns` is recorded (`:237`) but not judged.

**Evidence:** `scripts/lite-review.py:165-218,237`

---

## Claim 28: "which a caller (then flag-removal-candidates.sh, since retired) read as "no removal candidates"."

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deletion of the named caller. It does not re-verify the historical failure.
**Legibility-target:** for-author

`scripts/flag-removal-candidates.sh` is in `git diff --stat --diff-filter=D d077d614...HEAD` (271 lines removed).

**Evidence:** `scripts/skill-usage-report.sh:101-108`; deleted `scripts/flag-removal-candidates.sh`

---

## Claim 29: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of "Merging replicate verdicts" below)" and "These two are a contract ... (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:509-510,619-622`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cross-reference target and the absence of a script parser. It does not establish how any human reader uses the fields.
**Legibility-target:** for-author

"Merging replicate verdicts" starts at `:547`. Its step 3 (`:589`) holds "The header MUST carry ... a bolded `**Commit:** <reviewed HEAD short SHA>` line ... and a bolded `**Replication:** k=3` field" (`:615-618`). `git grep 'Replication:' -- scripts hooks skills workflows` finds no parser outside this skill. `bats test/skills/code-review-factcheck-replication.bats` passed 18/18 (exit 0).

**Evidence:** `skills/code-review/SKILL.md:505-510,547,589-622`; `$LOGS/bats-run.txt`

---

## Claim 30: "Its scripts were the tree's only INDIRECT call sites (a suite reaching `claude` through a script it runs, the 4d39475 shape), so the retirement taught the bash adapter one more search dir, test/skills ... The first anchor fails without that dir." (plus the three anchor cases)

**Location:** `test/hermeticity-lint.bats:887-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the indirect-site census on the branch tree without `test/skills`, the anchor assertions with and without it, and the suite's pass. It does not establish the census before the deletion.
**Legibility-target:** for-orchestrator-synthesis

With `$NOSKILLS`, no tracked suite's closure reports a non-suite spawn (Claim 13). The first anchor's grep `'^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'` exits 0 with the shipped adapter and 1 without. The second anchor (lite-review-fix-drift-prompt) and the third (whole-tree `--lang bash` exits 0) hold either way, so only the first depends on the dir, as the comment says. `bats test/hermeticity-lint.bats`: `1..52`, exit 0.

**Evidence:** `test/hermeticity-lint.bats:877-935`; `$LOGS/anchors-noskills.txt`; `$LOGS/bats-run.txt` (run 2026-12-06T13:23:48-08:00)

---

## Claim 31: "The gate half of this case (the self-improvement loop's Gate 1h, which sed-parsed them) went with the loop's retirement (Q-423 [2]); the fields stay a reviewer-facing contract."

**Location:** `test/skills/code-review-factcheck-replication.bats:110-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removed gate half and the remaining assertions. It does not judge whether a script should replace the gate.
**Legibility-target:** for-author

The deleted lines grepped `self-improvement.sh` for `CR_REPLICATION=$(sed` and `CR_FC_COMMIT=$(sed`. The remaining assertions check `\*\*Commit:\*\* <reviewed HEAD short SHA>`, `\*\*Replication:\*\* k=3` and `k=2 \(one replicate failed\)` in the skill.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:108-120`; branch diff of that file

---

## Claim 32: "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run); the multi-round context only adds the step-5 `## Hypothesis: this round's claim` section on top."

**Location:** `workflows/divergent-design.md:346`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with `:319`, `:341`, `:344`, `:419`, `:445` and build-loop.sh's brief. It does not cover whether build loops file the questions.md entry themselves: the brief routes it through the ready marker, which `:342` predates.
**Legibility-target:** for-author

`:341` "**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).**". `:319` "a non-interactive run — a build loop, or any `/away` batch — cannot hang". `:344` and `:445` make the round claim conditional on "When the multi-round trigger applies". `scripts/build-loop.sh:2374`: "No clear winner: proceed on divergent design's Path C tentative pick, and write the question ... in your research doc and in your ready marker's body, for the cycle to file."

**Evidence:** `workflows/divergent-design.md:319,336,341-346,419-420,445`; `scripts/build-loop.sh:2374`

---

## Claim 33: "no script reads the section (the self-improvement loop's morning summary, retired with that loop, did not either)" / "(the heading decision 012 pillar 1b requires; the retired self-improvement loop's script required it too)"

**Location:** `workflows/divergent-design.md:344,445`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts at d077d614 and HEAD. It does not cover decision 012's text.
**Legibility-target:** for-author

At d077d614 the only script hit for "this round's claim" is the generation prompt, `scripts/self-improvement.sh:780-783` "append a section titled exactly: ## Hypothesis: this round's claim". No reader in `scripts/lib/si-morning-summary.sh` or elsewhere. On HEAD there are no script hits.

**Evidence:** `d077d614:scripts/self-improvement.sh:778-792`; `workflows/divergent-design.md:344,445`

---

## Claim 34: Commit messages: "the 20 loop-only test files, flag-removal-candidates.sh and archive-working-docs.sh with their tests ... the Q-125 check pair" (9c392ac1); "Fix the seven amber rows of pass 1" (30aa4603); "No red; six amber" (dd782693); pass-2 fix list (36f4deee)

**Location:** `git log d077d614..HEAD` (9c392ac1, a3740e8f, 30aa4603, dd782693, 36f4deee)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file counts and rubric row counts. It does not re-run the health check that 9c392ac1's body reports passing (the orchestrator runs it).
**Legibility-target:** for-orchestrator-synthesis

23 test files are deleted. Three of them are `test/q125-verify-check.bats`, `test/scripts/archive-working-docs.bats` and `test/scripts/flag-removal-candidates.bats` (the "with their tests" and Q-125 items), which leaves 20 (paraphrased, no quote available because this is a count over `git diff --name-only --diff-filter=D d077d614...HEAD -- test`). The rubric lists A1-A7 for pass 1 and A8-A13 for pass 2, all `Fixed`. 36f4deee's items (additive search_dirs, `.shellcheckrc` examples, the hypothesis-log line, the named live callers and "does not pass --strict-mcp-config yet") all appear in the tree (Claims 1, 2, 4, 17, 21, 24). "Health check passes" is not re-run here, by the brief's instruction.

**Evidence:** `git log --format='%h %s%n%b' d077d614..HEAD`; `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md` (rows A1-A13)

---

## Claims Requiring Attention

### Incorrect
- **Claim 23** (`scripts/hermeticity/adapters/README.md:50-53`): says the resolver "then falls back" to `search_dirs`. The lookup runs for every token (`scripts/hermeticity-lint:593-600`), and the README's own new text at `:69-71` says so. Pre-existing, but now contradicts the branch's edit. Reword the bullet to "and also searches the token's basename in `search_dirs`".
- **Claim 25** (`scripts/hermeticity/adapters/bash.json:24`): "with search_dirs as the fallback for variable-built paths" contradicts the new `_search_dirs_comment` at `:29` ("additive, not a fallback"). Pre-existing, same fix. (The resolver docstring at `scripts/hermeticity-lint:569` has the same wording and is off-branch.)

### Stale
- **Claim 22** (`scripts/hermeticity/adapters/README.md:68`): "the generator inside it holds two live `claude -p`". `generate-reports.bash` now has one call site (`:286`). The branch re-wrapped this line.

### Mostly Accurate
- (none)

### Unverifiable
- (none; the CLI-behaviour parts of Claims 3-4 are verified against the repo's own records and argv only, as their Scope fields state)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3-r2.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: running `scripts/health-check.sh` (the orchestrator's job); executing the CLI-flag claims against a live `claude` (none in this container); the off-branch resolver docstring at `scripts/hermeticity-lint:569`.
- Escalate: nothing
