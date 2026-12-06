Commit: 36f4deee

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal`, branch `chore/retire-self-improvement`)
**Scope:** full branch `d077d614...HEAD` (HEAD 36f4deee): every edited/added file in the shared diff plus `docs/working/research-2026-12-06-retire-self-improvement-removal.md` and the six commit messages; final confirming pass, replicate r1 of k=3
**Checked:** 2026-12-06
**Total claims checked:** 34
**Summary:** 30 verified, 1 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`, 32 lines) read first; no logged pattern matches any claim below.

Executed-evidence directory (scratch, not in the repo): `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review3/fc-r1/` (abbreviated `$FC` below). All commands ran with cwd = the worktree root.

The three non-Verified items: Claim 8 (Stale, spike line 29), Claim 24 (Stale, adapter README line 68) and Claim 26 (Incorrect, `bash.json` line 24). All three sit on lines this branch did not change, in files it did edit, and each contradicts text the branch added beside it.

---

## Claim 1: "Suppressed because many sourced paths are relative to the script's own dir, while shellcheck resolves them from where it runs (for example devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, scripts under scripts/, hooks/ and test/skills/, and committed probes under docs/reviews/), and a few files (a probe, two bats suites) source a path built at run time."

**Location:** `.shellcheckrc:7-15`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both stated reasons for SC1091 over the 385 tracked `.sh/.bash/.bats` files outside `archive/`, `runs/` and `external/`. It does not establish that the example list is exhaustive: cwd-relative misses also occur in `test/cc-push.bats`, `test/scripts/run-tests.bats` and `test/skills/mode1-equiv.bats`, and the list's "for example" covers them.
**Legibility-target:** for-author

Command 1: `shellcheck --norc -x -i SC1091 -f gcc <385 files>`. Exit 1, 2026-12-06T21:21:23Z, output `$FC/sc-norc-x.txt` (55 lines). It reports `Not following` for files whose sources resolve only relative to the script's own dir, including:

```
devcontainer-config/cc-push.sh:214:8: note: Not following: cc-gitdir.sh: openBinaryFile: does not exist
hooks/log-usage.sh:16:8: note: Not following: lib/usage-common.sh: ...
scripts/health-check.sh:79:8: note: Not following: lib/log-format.sh: ...
test/skills/eval-helpers.bash:11:8: note: Not following: runner-contract.bash: ...
```

It also reports 12 lines under `docs/reviews/`.

Command 2: the same run with `-P SCRIPTDIR`. Exit 1, output `$FC/sc-norc-x-scriptdir.txt`, exactly 3 lines: one probe and two bats suites.

```
docs/reviews/execution-logs/q058-648124c/esc.sh:18:48: note: Not following: ./fns.sh
test/cc-isolated-functions.bats:19:10: note: Not following: ./cc-isolated.sh
test/generate-reports.bats:452:14: note: Not following: ./runner.bash
```

All three source a variable-built path: `. "$W/fns.sh"`, `source "$CONFIG_SRC/cc-isolated.sh"` and `source "$skill_dir/runner.bash"`.

**Evidence:** `.shellcheckrc:7-15`, `docs/reviews/execution-logs/q058-648124c/esc.sh:18`, `test/cc-isolated-functions.bats:19`, `test/generate-reports.bats:452`, `$FC/sc-norc-x.txt`, `$FC/sc-norc-x-scriptdir.txt`, `$FC/sc-ts.txt`

---

## Claim 2: "A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`)"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked live code: scripts, hooks, devcontainer-config, skills, workflows and tests. It does not cover the dated experiment harnesses under `runs/review-arms/` (`e5-cc-builtin/run-host.sh`, `e7-fable-3x/*.sh`) or `archive/`, which still hold `claude -p` and which the branch's research doc classes as history.
**Legibility-target:** for-orchestrator-synthesis

The only invocation sites outside `archive/`, `runs/` and committed `docs/reviews/` probes are `scripts/lite-review.py:170` (`"claude", "-p",`) and `test/skills/generate-reports.bash:286` (`| claude "${claude_args[@]}" \`, where `claude_args=(-p ...)` is set at `:227`). (paraphrased — no quote available because the claim covers absence of code: `git grep` over `*.sh *.py *.bash` and over scripts/hooks/devcontainer-config found no other `claude ... -p` or `"claude", "-p"` site.)

**Evidence:** `scripts/lite-review.py:165-185`, `test/skills/generate-reports.bash:227-289`

---

## Claim 3: "gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named callers' argv against the no-tools and read-only rungs. It does not establish the `--permission-mode acceptEdits` / `--add-dir` rung, which no live caller exercises and which is prescriptive.
**Legibility-target:** for-author

lite-review is the no-tools rung: `"--tools", "",` and `cwd=empty_cwd,  # empty non-repo dir` (`scripts/lite-review.py:174,178`).

generate-reports is the read-only rung. It runs in `temp_dir=$(mktemp -d)` (`test/skills/generate-reports.bash:249`) with `claude_args+=(--tools "$TOOLS_ARG")` (`:236`). `runner-contract.bash` refuses any tool outside its allowlist and admits Bash only under deny-record (`test/skills/runner-contract.bash:18-22`). Deny-record adds `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` (`generate-reports.bash:137`).

**Evidence:** `scripts/lite-review.py:165-185`, `test/skills/generate-reports.bash:137,227-251`, `test/skills/runner-contract.bash:11-22,58-90`

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet); `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the repo's own recorded probe and with both callers' argv. It does not establish the live CLI behaviour, because no `claude` binary is available in this container (constraint H3).
**Legibility-target:** for-author

`test/skills/generate-reports.bash:76-84` records the probe:

```
#   --restricted        file tools confined to that directory, whatever the
#                       user's permission settings allow; user and project
#                       settings files (and so the user's hooks) are ignored
#   --safe-mode         no memory files, user skills, plugins, hooks or custom
#                       agents
#   --strict-mcp-config no account MCP connectors (Claude Docs create/update/
#                       delete leaked into every run without it, even under
#                       --tools ""; ...
```

The argv carries all three flags: `--strict-mcp-config --restricted --safe-mode)` (`:228`). lite-review's argv (`scripts/lite-review.py:169-176`) has no `--strict-mcp-config`.

**Evidence:** `test/skills/generate-reports.bash:74-90,227-228`, `scripts/lite-review.py:169-176`

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone"

**Location:** `CLAUDE.md:10`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both callers' success tests. It does not establish behaviour for generate-reports' non-transcript mode, which asks for no JSON and is judged by exit code alone; the claim's "asks for JSON output" conditional excludes that mode.
**Legibility-target:** for-author

lite-review: `if env.get("is_error") or env.get("subtype") != "success":` (`scripts/lite-review.py:216`). The exit code is never read on success; `proc.returncode` appears only in the not-JSON error message (`:184`).

generate-reports in stream-json mode: `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:291`), then `elif .is_error == true then "error"` on the last result event (`:306`). Both signals are read, and `subtype` is not.

**Evidence:** `scripts/lite-review.py:181-218`, `test/skills/generate-reports.bash:283-313`

---

## Claim 6: Decision-log row 93's references: "supersedes decision 005 … 020 … log row 57 … row 24's clause …; row 24's lesson (a missing flag fails silently) and row 37's (never pass `--bare`) …; Decisions 008, 010 and 012 …; three of its twenty jobs (rows O, Q and S), forming two use cases; … Q-423 [2] … ~10,600-line deletion; Q-350, its 'Plus:' item"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every record, row, Q-ID and path the row names. "~10,600" is the waiver's own figure from Q-423; the actual deletion is 10,764 lines.
**Legibility-target:** for-orchestrator-synthesis

The records `005-validation-step-self-improvement.md`, `008-…`, `010-si-rewrite-three-phase.md`, `012-…` and `020-self-improvement-loop-dogfoods-repo-process.md` all exist. Row 24 reads "built by a single `claude_headless_flags()` helper … the two divergences fail *silently*" (`log.md:48`). Row 37 reads "NOT `--bare`, which disables OAuth" (`:61`). Row 57 reads "will be resumed, not retired" (`:80`).

The 2026-12-03 research says "Of the twenty things it does (rows A to T), seventeen have a home … Three rows (O, Q and S) describe two use cases" (`research-2026-12-03…:312-314`).

The archive holds both Q-IDs. Q-350 reads "Plus: retire scripts/self-improvement.sh". Q-423 reads "Q-423: [2]" and "The removal deletes about 10,600 lines … Neither has run since June 2026".

**Evidence:** `docs/decisions/log.md:48,61,80,116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:65-69,312-314`, `docs/working/questions-archive.md` (Q-350, Q-423)

---

## Claim 7: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 … the METRIC rows below no longer have a reader." / "feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired"

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader side. It does not establish anything about the hooks, which still emit `duration_ms`/`total_tokens` (`hooks/log-usage-post.sh:25-38`).
**Legibility-target:** for-author

At base, the summary built and read METRIC rows itself: `# Emit METRIC rows for any non-null duration_ms / total_tokens` (`d077d614:scripts/lib/si-morning-summary.sh:1250`). It consumed them for precondition checks (`:992-1007`). On the branch, `git grep METRIC -- scripts hooks devcontainer-config ':!*.md'` returns nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`, `d077d614:scripts/lib/si-morning-summary.sh:992-1007,1219-1250`

---

## Claim 8: "`scripts/lib/si-morning-summary.sh` consumes both as METRIC rows for script-evaluator precondition gating (decision 012)."

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present-tense status line inside the dated "Status update (2026-06-24)" block, which this branch did not edit. It does not establish that a reader would be misled, since the branch's note at `:19-20` says the file was removed.
**Legibility-target:** for-author

The branch changed `:57` to past tense ("aggregated … until the self-improvement loop was retired") and added the removal note at `:19-20`. Line 29 still says the deleted file "consumes" the rows, so two lines of the doc now contradict each other. Precise version: "consumed … until 2026-12-06".

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-20,29,57`

---

## Claim 9: "`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06."

**Location:** `docs/thoughts/code-review-evaluation-state.md:385`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit identity, its date and the fix to rubric selection. It does not cover other Gate 1h notes in the doc, which the branch marks as history.
**Legibility-target:** for-author

`git show a9fa0ba6` reads `a9fa0ba61 2026-07-30 16:47:05 -0700 feat(code-review): … fix rubric selection`. Its body says: "Gate 1h picked its advisory cross-check rubric with `ls -1 ...code-review-rubric*.md | head -1` … Replaced with select_run_rubric()". The diff adds `select_run_rubric() {` to `scripts/self-improvement.sh`.

The other dated edits (`:8`, `:131-132`, `:183`) are consistent with this.

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:8,131-132,183,385`; commit `a9fa0ba6`

---

## Claim 10: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files at the base commit and on the branch outside `archive/`, `runs/` and `docs/`.
**Legibility-target:** for-orchestrator-synthesis

At base, the only hits outside `archive/`, `runs/` and `docs/` are `d077d614:scripts/self-improvement.sh:285:# shellcheck source=lib/json-utils.sh` and `:286:source "$SCRIPT_DIR/lib/json-utils.sh"`. On the branch there are none in scripts/hooks/test/devcontainer-config.

**Evidence:** `d077d614:scripts/self-improvement.sh:285-286`

---

## Claim 11: "**Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1 added"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's account of where line 10's wording came from. It does not affect any behaviour.
**Legibility-target:** for-author

Section 4's proposed wording already named both callers (`(scripts/lite-review.py, test/skills/generate-reports.bash)`, `research-2026-12-03…` §4). Review pass 1 added three clauses. Pass 2 (36f4deee) added a fourth change: "live ones:" and "(`scripts/lite-review.py` does not pass it yet)". Neither line 20 nor the Design-choices paragraph at `:117-124` lists it. The doc's "For the dev cycle" bullet (`:171-173`) covers the missing flag itself. Precise version: "…plus three clauses from review pass 1 and the live-caller note from pass 2".

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124,171-173`, `CLAUDE.md:10`, `docs/working/research-2026-12-03-retire-self-improvement-research.md` §4 line 26

---

## Claim 12: "33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26-28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and each operand. It does not establish that the 2026-12-03 per-group counts are themselves right, beyond their sum.
**Legibility-target:** for-orchestrator-synthesis

Results, all exit 0 at 2026-12-06T21:25Z, cwd the worktree:

- `git diff --shortstat --diff-filter=D d077d614...HEAD` gives `33 files changed, 10764 deletions(-)`.
- `python3 -c 'print(10627-146+266+17)'` gives `10764`.
- `python3 -c 'print(2052+2725+4408+383+414+280+146+219)'` gives `10627`, matching "(2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219)" at `research-2026-12-03…:204-205`.
- `git show d077d614:guides/subtraction-checklist.md | wc -l` gives `146`.
- `git show d077d614:docs/working/q125-verify-check.sh | wc -l` gives `266`.

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:204-205`; the commands above, re-run inline (outputs quoted)

---

## Claim 13: The sweep table (per-file hit counts and outcomes)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:35-67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's listed patterns plus the basenames of the 23 deleted test files, with the doc's exclusions. It does not re-judge each "leave alone" outcome on its merits.
**Legibility-target:** for-orchestrator-synthesis

The command was the doc's `git grep -c` with every listed `-e` pattern, each deleted test basename, and pathspec exclusions for `archive runs docs/reviews docs/working/cycles docs/working/briefs docs/working/research-* docs/working/weekly`. Exit 0, 2026-12-06T21:25:43Z, output `$FC/sweep.txt`.

Every row matches, for example:

- `.gitignore:2`
- `docs/decisions/log.md:6`
- `docs/roadmap.md:15`
- `docs/working/questions-archive.md:123`
- `scripts/hermeticity/adapters/bash.json:2` (lines 24 and 38)
- `test/hermeticity-lint.bats:1`
- three `test/skills/divergent-design/output/*.transcript.jsonl:1`

`global-instructions/CLAUDE.md` and `guides/sandbox-tool-map.md` are absent (0 after the edit), as stated.

**Evidence:** `$FC/sweep.txt`

---

## Claim 14: Anchor section: "before any adapter change, reported only two spawn sites … both direct"; "After it, the closures report `test/skills/generate-reports.bash spawns: claude` for both `generate-reports.bats` and `generate-reports-web-grant.bats`"; "verified to fail with `test/skills` removed from `search_dirs`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:80-109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closures on the current tree and on a copied adapter dir without `test/skills`. It does not re-run the pre-change whole-tree closure census; the no-skills run below stands in for it on the two suites that matter.
**Legibility-target:** for-orchestrator-synthesis

Real-tree closures, 2026-12-06T21:23:38Z, all exit 0:

- `scripts/hermeticity-lint --root . --closure test/generate-reports.bats` gives `test/skills/generate-reports.bash  spawns: claude`. Output: `$FC/closure-generate-reports.bats.txt`.
- The same for `generate-reports-web-grant.bats`. Output: `$FC/closure-generate-reports-web-grant.bats.txt`.
- `lite-review-fix-drift-prompt.bats` gives `test/lite-review-fix-drift-prompt.bats  spawns: claude`.

Adapter copy with `test/skills` removed (`$FC/adapters-noskills/`): the `generate-reports.bats` closure has one line and no `spawns:` (`$FC/closure-noskills-generate-reports.bats.txt`), so the first anchor's grep would fail. `--closure` exits 0 in both cases; the anchor asserts the line, not the exit code.

**Evidence:** `$FC/closure-*.txt`, `$FC/adapters-noskills/bash.json`

---

## Claim 15: "a `shellcheck --norc -x -i SC1091` run over the tree still reports `Not following` notes (for example `devcontainer-config/cc-push.sh` sourcing `cc-gitdir.sh` …, and probes under `docs/reviews/`)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:111-115`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same run as Claim 1.
**Legibility-target:** for-author

`devcontainer-config/cc-push.sh:214:8: note: Not following: cc-gitdir.sh` appears, along with 12 `docs/reviews/` lines (`$FC/sc-norc-x.txt`).

**Evidence:** `$FC/sc-norc-x.txt`

---

## Claim 16: "`scripts/hermeticity-lint --root .`: 139 test files (138 bash, 1 python), no unstubbed network spawns."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:146-147` (also `:99-100`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole-tree lint at HEAD. The lint is triage; `confine-tests.sh` is the ground truth and was not run (decision 017 finding 1).
**Legibility-target:** for-automated-gate

Results at 2026-12-06T21:24:29Z:

- `scripts/hermeticity-lint --root .` exits 0 with `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` Output: `$FC/lint-tree.txt`.
- `--lang bash` exits 0 with `138 test file(s) checked`. Output: `$FC/lint-bash.txt`.

**Evidence:** `$FC/lint-tree.txt`, `$FC/lint-bash.txt`

---

## Claim 17: "`scripts/skill-usage-report.sh` lost its only scripted caller with `flag-removal-candidates.sh`"; "`classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted morning summary"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:160-170`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-test callers at base and on the branch. Tests (`test/scripts/skill-paths.bats`, `test/scripts/utility-smoke.bats`) still call both.
**Legibility-target:** for-orchestrator-synthesis

At base, `flag-removal-candidates.sh:165` read `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. On the branch, the only remaining mentions outside the script are comments (`hooks/log-usage.sh:17,31`).

For `classify_skill_path`, the only non-test caller at base was `d077d614:scripts/lib/si-morning-summary.sh:1123: classified=$(classify_skill_path "$path")`. On the branch, only the definition remains (`scripts/lib/skill-paths.sh:86`).

**Evidence:** `d077d614:scripts/flag-removal-candidates.sh:165`, `d077d614:scripts/lib/si-morning-summary.sh:1123`, `scripts/lib/skill-paths.sh:86`

---

## Claim 18: "`scripts/lite-review.py`, which `CLAUDE.md` names as a headless caller, lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:171-173`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run_claude`'s full argv.
**Legibility-target:** for-author

The argv is `"claude", "-p", "--model", model, "--output-format", "json", "--system-prompt", SYSTEM_PROMPT, "--tools", "", "--no-session-persistence",` (`scripts/lite-review.py:170-175`).

**Evidence:** `scripts/lite-review.py:165-185`

---

## Claim 19: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern" (and the same pointer in the sandbox tool map: "(`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`)")

**Location:** `global-instructions/CLAUDE.md:329`; `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern's presence in that suite's `setup()` and the drift test. It does not establish that the `mkdir` is literally `mkdir "$TEST_TMPDIR/bin"`; it is `mkdir -p … "$TEST_TMPDIR/bin"`.
**Legibility-target:** for-author

`test/generate-reports.bats:9` reads `setup() {`. It contains `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"` (`:11`), `cat > "$TEST_TMPDIR/bin/claude" <<EOF` (`:25`), `chmod +x "$TEST_TMPDIR/bin/claude"` (`:40`) and `PATH="$TEST_TMPDIR/bin:$PATH"` (`:41`).

`bats test/sandbox-tool-map-drift.bats test/scripts/utility-smoke.bats` exited 0. Timestamp in `$FC/bats-ts.txt`, output in `$FC/bats-misc2.txt`.

**Evidence:** `test/generate-reports.bats:9-41`, `$FC/bats-misc2.txt`

---

## Claim 20: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version." (and the checklist's note "The dev cycle's deep audit will run a rewritten version of this pass")

**Location:** `guides/README.md:23`; `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence of the owner-chosen port in the roadmap. It does not establish that it is scheduled: it is an Idea, not a Now/Next item.
**Legibility-target:** for-author

`docs/roadmap.md:132` reads `- **Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04).` Q-423 [2] reads "Retire, then port the two gaps … a subtraction pass at the deep audit".

**Evidence:** `docs/roadmap.md:132`, `docs/working/questions-archive.md` (Q-423)

---

## Claim 21: "Health checks (`health-check.sh`), which check this repo's own layout"; "This repo's hypothesis backlog, kept as history … (its hypothesis log has been gitignored, local-only, since 2026-05)."

**Location:** `guides/cross-project-setup.md:44-46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gitignore date and the backlog's tracked status.
**Legibility-target:** for-author

`.gitignore:30` reads `docs/working/hypothesis-log.md`. It was added in `a6d7f6981 2026-05-18 chore(gitignore): untrack working artifacts and ignore .claude/`. `git ls-files` lists `docs/working/hypothesis-backlog.md` (tracked).

**Evidence:** `.gitignore:30`, commit `a6d7f6981`

---

## Claim 22: "Path-classification helpers shared with health-check and skill-usage-report." / "helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh."

**Location:** `hooks/log-usage.sh:17`; `test/scripts/skill-paths.bats:4-5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-test users of `scripts/lib/skill-paths.sh`.
**Legibility-target:** for-author

- `hooks/log-usage.sh:64` calls `SKILL_NAME=$(extract_skill_name "$FILE_PATH")`.
- `scripts/health-check.sh:83` sources the lib and `:114` calls `extract_skill_name "$1"`.
- `scripts/skill-usage-report.sh:19` sources it and `:49` calls `name=$(extract_skill_name "skills/${f#"$SKILLS_DIR"/}")`.

No other script sources it (paraphrased — no quote available because the claim covers absence of code; grep over scripts/hooks).

**Evidence:** `hooks/log-usage.sh:16-19,64-70`, `scripts/health-check.sh:83,111-114`, `scripts/skill-usage-report.sh:17-19,49`

---

## Claim 23: "Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)" and "10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60,482-484`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gitignore and the loop's former worktree path, and the numbering. It does not establish Claude Code's own worktree location, beyond the loop script's comment describing it.
**Legibility-target:** for-author

The loop's former path is documented in its script: `# (build-loop.sh --worktree-base). It used to be .claude/wt-<task>, but Claude # Code asks before a write under .claude/ other than its own .claude/worktrees/` (`d077d614:scripts/self-improvement.sh:503-504`).

`git check-ignore -v .claude/worktrees/x .claude/wt-foo/x` gives `.gitignore:39:.claude/` for both.

On numbering, the section headers run `# ── 11. Document freshness` (`:722`) through `# ── 14.` (`:1043`). `git grep check_feature_integration` finds only review/working docs.

**Evidence:** `scripts/health-check.sh:57-64,482-490,722,1043`, `d077d614:scripts/self-improvement.sh:500-512`, `.gitignore:39`

---

## Claim 24: "(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds two live `claude -p`.)"

**Location:** `scripts/hermeticity/adapters/README.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthetical's two counts. The text dates from a5ee57069 (2026-07-14); this branch only re-wrapped it. It does not affect the lint's behaviour.
**Legibility-target:** for-author

At a5ee57069, `test/skills/generate-reports.bash` had two invocations (`:78 | claude -p \`, `:94 | claude -p \`). Today it has one, `test/skills/generate-reports.bash:286 | claude "${claude_args[@]}" \`, so "holds two" is now false in the present tense. `git grep -l '^\s*load ' -- 'test/skills/*.bats'` gives 69 suites, not 20. The "was:" frames the first count as history, but "holds" does not.

**Evidence:** `scripts/hermeticity/adapters/README.md:67-68`, `test/skills/generate-reports.bash:286`, `a5ee57069:test/skills/generate-reports.bash:78,94`

---

## Claim 25: "The adapter's `search_dirs` list is searched as well, by basename, for every reference (literal ones included), and its matches are added to the closure; it is the only lookup that can resolve a path built from a variable. So each dir added there widens every suite's closure."

**Location:** `scripts/hermeticity/adapters/README.md:69-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bash resolver `_resolve_basename_in_dirs`. It does not cover the python resolver, which also uses `search_dirs` (`scripts/hermeticity-lint:622`).
**Legibility-target:** for-author

The resolver tries a literal path first, then always runs the basename lookup:

```python
# scripts/hermeticity-lint:586-602
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            ...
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

(excerpt ends :602; enclosing `_resolve_basename_in_dirs` spans :561-602 — read.) Step (2) runs for every token, with no condition on (1) failing, so it is additive. The literal branch skips `$VAR` tokens.

Executed check: the 23 `test/skills/*-eval.bats` closures include `test/skills/runner-contract.bash` (23/23). Without `test/skills` in `search_dirs`, `ai-personas-critique-eval.bats`'s closure drops it (`$FC/closure-eval.txt` vs `$FC/closure-eval-noskills.txt`).

**Evidence:** `scripts/hermeticity-lint:561-602`, `$FC/closure-eval.txt`, `$FC/closure-eval-noskills.txt`

---

## Claim 26: "Resolution is relative to the referring file first (what bats does — `load helpers` means helpers.bash NEXT TO THE SUITE), with search_dirs as the fallback for variable-built paths."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "fallback" mechanism in this pre-existing comment, which the branch did not edit but which sits in an edited file. The same wording is in the lint's docstring at `scripts/hermeticity-lint:569-571`, outside the diff. It does not establish any behaviour change: the code is additive, as Claim 25 shows.
**Legibility-target:** for-author

The basename lookup runs for every reference (Claim 25, `scripts/hermeticity-lint:595-602`), not as a fallback. Five lines below in the same file, the branch's new comment says the opposite: "The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included)" (`bash.json:29`). This is the mechanism the previous pass marked Incorrect in the README and in `:29`, and the fix did not reach line 24. A reader of `:24` would believe adding a dir only affects variable-built paths. Precise version: "…with the search_dirs basename lookup added on top for every reference (the only way a variable-built path resolves)."

Not a fabrication (the logged-pattern criteria do not apply: the symbol and the mechanism exist, only the "fallback" characterization is wrong).

**Evidence:** `scripts/hermeticity/adapters/bash.json:24,29`, `scripts/hermeticity-lint:561-602`

---

## Claim 27: "test/skills is here so generate-reports.bats's GEN=\"$TEST_TMPDIR/test/skills/generate-reports.bash\" (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site … The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source)…"

**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GEN resolution, the eval-suite closures (23/23) and the additive wording. It does not establish "turns all of them red at once" by mutation: the result follows from the closure membership shown, but no test added a call to `runner-contract.bash`.
**Legibility-target:** for-author

The suite copies the runner and points `GEN` at the copy: `cp "$REPO_ROOT/test/skills/generate-reports.bash" "$REPO_ROOT/test/skills/runner-contract.bash" \` (`test/generate-reports.bats:12`), then `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"` (`:14`). `test/skills/eval-helpers.bash:11` reads `source "$EVAL_HELPERS_DIR/runner-contract.bash"`.

The closures are the ones in Claims 14 and 25. It is the only indirect site: the only `spawns:` lines in the real-tree closures are on `test/skills/generate-reports.bash` or on suites' own lines (`$FC/closure-*.txt`).

**Evidence:** `test/generate-reports.bats:12-14`, `test/skills/eval-helpers.bash:5-11`, `$FC/closure-*.txt`

---

## Claim 28: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now)"

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both suites' shims and the stub rule recognizing the current one. It does not establish "first" beyond this adapter's history.
**Legibility-target:** for-author

The deleted suite had the shim: `d077d614:test/round-log-functions.bats:25-27` reads `printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/claude"`, `chmod +x …` and `PATH="$TEST_TMPDIR/bin:$PATH"`. `test/generate-reports.bats` has the same shape (`:25,40-41`). The whole-tree lint is clean with that suite reaching a claude site (Claim 16).

**Evidence:** `d077d614:test/round-log-functions.bats:24-27`, `test/generate-reports.bats:25-41`, `$FC/lint-bash.txt`

---

## Claim 29: "Success is judged from the JSON envelope (is_error, subtype), not the exit code - headless exit codes are unreliable for this."

**Location:** `scripts/lite-review.py:38-39`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main()`'s success test. It does not test a live envelope (no `claude` here).
**Legibility-target:** for-author

The success test is `if env.get("is_error") or env.get("subtype") != "success":` (`:216`). `proc.returncode` is used only in the not-JSON exit message (`:184`). `num_turns` is recorded (`:237`) but never judged.

**Evidence:** `scripts/lite-review.py:165-219`

---

## Claim 30: "which a caller (then flag-removal-candidates.sh, since retired) read as 'no removal candidates'"

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the former caller's existence and its deletion on the branch.
**Legibility-target:** for-author

`d077d614:scripts/flag-removal-candidates.sh:14` reads `#   --with-usage     Also run skill-usage-report.sh and include never-invoked items`, and `:165` sets `usage_script`. The file is in the branch's deleted list.

**Evidence:** `d077d614:scripts/flag-removal-candidates.sh:14,165`

---

## Claim 31: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of 'Merging replicate verdicts' below)"; "a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:509-510,616-622`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cross-reference target and the test that pins the fields. It does not establish that any script parses them now; none does, and "a reader" is a person or agent.
**Legibility-target:** for-orchestrator-synthesis

`#### Merging replicate verdicts (most-severe-wins)` is at `:547`. Its item 3 (`:589`) holds the bullet "The header MUST carry … a bolded `**Commit:** <reviewed HEAD short SHA>` line" (`:616-617`).

`git grep -nE 'Replication:|\*\*Commit:' -- scripts hooks devcontainer-config ':!*.md'` returns nothing (paraphrased — absence).

`bats test/skills/code-review-factcheck-replication.bats` passed, part of `$FC/bats-misc.txt` (exit 0).

**Evidence:** `skills/code-review/SKILL.md:547,589,616-622`, `$FC/bats-misc.txt`

---

## Claim 32: Real-tree anchors and their comment: "Its scripts were the tree's only INDIRECT call sites … the retirement taught the bash adapter one more search dir, test/skills … The first anchor fails without that dir."

**Location:** `test/hermeticity-lint.bats:884-917`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three anchors passing on the real tree, and the first anchor's grep target being absent without `test/skills`. It does not run the bats file itself against the modified adapter dir: the suite hard-codes the default adapters, so the negative was shown on the closure the anchor greps (Claim 14).
**Legibility-target:** for-automated-gate

`bats --filter anchor test/hermeticity-lint.bats` exited 0, 2026-12-06 (timestamp in `$FC/bats-ts.txt`), with `ok 1 anchor: the closure of generate-reports.bats reaches generate-reports.bash, a claude call site`, `ok 2 …lite-review-fix-drift-prompt.bats…` and `ok 3 …stubs are recognized…`. Output: `$FC/bats-anchors.txt`.

The first anchor greps for `'^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'` (`:896`). That line is absent from `$FC/closure-noskills-generate-reports.bats.txt`.

**Evidence:** `test/hermeticity-lint.bats:884-917`, `$FC/bats-anchors.txt`, `$FC/closure-noskills-generate-reports.bats.txt`

---

## Claim 33: "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run); the multi-round context only adds the step-5 `## Hypothesis: this round's claim` section on top." (with the edited lines 215, 319, 336, 341, 344, 419-420, 445, 611)

**Location:** `workflows/divergent-design.md:346`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency among the Decision section, the checklist and step 5, and with the build loop's brief. It does not establish that build loops follow it in practice.
**Legibility-target:** for-author

- `:341` heads Path C "tradeoff unclear, no human present (a build loop / any non-interactive overnight run)".
- `:319` gives "a non-interactive run — a build loop, or any `/away` batch".
- `:344` reads "When the multi-round trigger applies, also emit the `## Hypothesis…` section".
- `:445` scopes the round claim to "a multi-round generation/picker context, such as the retired self-improvement loop".
- `scripts/build-loop.sh:2374` reads "No clear winner: proceed on divergent design's Path C tentative pick".

The `:344` and `:445` historical clauses also hold. At base, the morning summary had no "round's claim" reader (no hit in `d077d614:scripts/lib/si-morning-summary.sh`), and `d077d614:scripts/self-improvement.sh:783` required `## Hypothesis: this round's claim` in its prompt.

**Evidence:** `workflows/divergent-design.md:319,341,344,346,445`, `scripts/build-loop.sh:2374`, `d077d614:scripts/self-improvement.sh:778-787`

---

## Claim 34: Commit messages `d077d614..HEAD` (6 commits): "the 20 loop-only test files"; "the three missed pointers"; "seven amber" / "six amber"; "Health check passes on the branch"

**Location:** commits `9c392ac1`, `053c9a62`, `a3740e8f`, `30aa4603`, `dd782693`, `36f4deee`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers counts and file lists against the diff and the rubric. It does not re-run the health check (excluded by the brief); 9c392ac1's "Health check passes" is taken as that commit's report.
**Legibility-target:** for-orchestrator-synthesis

- **Deleted tests:** 23 `test/` files are deleted. Excluding `test/scripts/flag-removal-candidates.bats`, `test/scripts/archive-working-docs.bats` and `test/q125-verify-check.bats` leaves 20.
- **Missed pointers:** the three are one in `global-instructions/CLAUDE.md` and two in `guides/sandbox-tool-map.md` (research `:60-61`).
- **Amber counts:** the rubric header reads "pass 1's 7 amber items fixed and confirmed by pass 2; pass 2's 6 amber items fixed after it", and its Must Address table has 13 `A` rows.
- **Pass-2 fixes:** 36f4deee says it fixed "the search_dirs wording". It did reach the README and `bash.json:29`, but not `bash.json:24` (Claim 26).

**Evidence:** `git diff --stat --diff-filter=D d077d614...HEAD`, `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:1-6`

---

## Claims Requiring Attention

### Incorrect
- **Claim 26** (`scripts/hermeticity/adapters/bash.json:24`): it still calls search_dirs "the fallback for variable-built paths". The basename lookup runs for every reference, as the new `_search_dirs_comment` on `:29` of the same file says. The same wording is in `scripts/hermeticity-lint:569-571`'s docstring. Reword both.

### Stale
- **Claim 8** (`docs/spikes/invocation-logger-hook-point.md:29`): it says the deleted `si-morning-summary.sh` "consumes" the METRIC rows, while `:19-20` and `:57` now say it is gone. Change to "consumed … until 2026-12-06".
- **Claim 24** (`scripts/hermeticity/adapters/README.md:68`): it says the generator "holds two live `claude -p`", but it holds one today (`generate-reports.bash:286`), and 69 suites, not 20, load from `test/skills/`. Pre-existing; past-tense it or drop the counts.

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`): it lists three pass-1 additions to the CLAUDE.md rule but not the pass-2 "live ones:" and "does not pass it yet" clauses.

### Unverifiable
- none. Claim 4's CLI flag semantics were checked only against the repo's recorded probe; no live `claude` is available here.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3-r1.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: `scripts/health-check.sh` not run (brief: the orchestrator runs it); `confine-tests.sh` ground truth not runnable in this container.
- Escalate: nothing
