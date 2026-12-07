Commit: 30aa4603

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal, branch chore/retire-self-improvement)
**Scope:** full branch `git diff d077d614...HEAD` (HEAD 30aa4603): edited and added files, the research doc `docs/working/research-2026-12-06-retire-self-improvement-removal.md`, and the four commit messages `d077d614..HEAD`. Final confirming pass, replicate r3.
**Checked:** 2026-12-06
**Total claims checked:** 38
**Summary:** 32 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo, because this pass may write only this report): `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review2/fc-r3/` (referred to below as `$FC/`). Every command ran with cwd = the worktree root unless stated otherwise. The hallucination pattern log (`docs/reviews/hallucination-patterns.md`) was read first. No claim below matches a logged pattern, although the two Incorrect claims (22a, 23c) are close to the "read off the lib function without reading its caller" entry (2026-11-25): there, a docstring's statement of the design was trusted over the code that runs it.

---

## Claim 1: "Suppressed because some sourced paths are relative to the script's own dir, while shellcheck resolves them from where it runs (devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, committed probes under docs/reviews/), and one probe sources a path built at run time."

**Location:** `.shellcheckrc:7-10`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cause of SC1091 for cc-push.sh, for all 139 tracked `docs/reviews/**/*.sh` probes and for every tracked live `.sh`/`.bash` outside archive/external, plus the "one probe, run-time path" count. It does not establish whether the health check needs the suppression, because that gate already passes `-e SC1091 -S warning` (`scripts/health-check.sh:529`).
**Legibility-target:** for-author

The mechanism is right. `timeout 60 shellcheck --norc -x -i SC1091 devcontainer-config/cc-push.sh` exits 1 from the repo root with `SC1091 (info): Not following: cc-gitdir.sh`, and exits 0 with `-P SCRIPTDIR`. Twelve docs/reviews probes behave the same way. With `-P SCRIPTDIR`, exactly one probe still fails:

```
docs/reviews/execution-logs/q058-648124c/esc.sh:18
  ( PATH="$W/stub:$PATH"; set -euo pipefail; . "$W/fns.sh"; agent_gate "WHAT" ) 2>&1; echo "[exit $?]"
```

That matches "one probe sources a path built at run time". The parenthetical understates how far the cause reaches, though. Without `-P SCRIPTDIR`, 18 live tracked scripts outside docs/reviews emit SC1091 for the same reason, for example `scripts/health-check.sh:79` (`source "$REPO_ROOT/scripts/lib/log-format.sh"`), `scripts/board.sh:77` (`source "$LIB"`) and `test/skills/eval-helpers.bash:11` (`source "$EVAL_HELPERS_DIR/runner-contract.bash"`). With `-P SCRIPTDIR`, all 18 resolve (0 failures). The list is therefore examples, not the full set. A precise version would say "e.g." or "most scripts under scripts/, hooks/ and test/skills/, as well as cc-push.sh and the docs/reviews probes".

**Evidence:** `.shellcheckrc:7-14`; `devcontainer-config/cc-push.sh:213-214`; `docs/reviews/execution-logs/q058-648124c/esc.sh:18`. Commands: (a) per-file `timeout 60 shellcheck --norc -x -i SC1091 <f>` and `... -P SCRIPTDIR ...` over cc-push.sh and every tracked docs/reviews `.sh`, 2026-12-06T20:56:35Z, log `$FC/shellcheck.log` (12 files rc=1 without SCRIPTDIR, 1 with). (b) the same over every tracked live `.sh`/`.bash` outside archive/external/docs/reviews, log `$FC/shellcheck-all.log` (18 files rc=1). (c) the same with `-P SCRIPTDIR`, 2026-12-06T20:57:24Z, log `$FC/shellcheck-all-scriptdir.log` (0 files).

---

## Claim 2: "A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) …"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that these two files are the only live (non-archive, non-test-fixture) code that runs `claude -p` headless. It does not cover `archive/benchmark/**` callers (retired code), the interactive `devcontainer exec "${dc[@]}" claude` in `devcontainer-config/cc-isolated.sh:1007` (not `-p`), or the literal `claude -p` strings inside test fixtures in `test/hermeticity-lint.bats` and `test/lite-review-fix-drift-prompt.bats:73` (which run against stubs).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:169-176` builds `"claude", "-p", "--model", model, "--output-format", "json", "--system-prompt", SYSTEM_PROMPT, "--tools", "", "--no-session-persistence"`. `test/skills/generate-reports.bash:227-228` builds `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)` and runs it at `:286` (`| claude "${claude_args[@]}" \`). I grepped for headless spawn shapes (`claude -p`, `"claude",`, `--output-format`, `--permission-mode`) over scripts/, hooks/, test/skills/*.bash, test/lib, devcontainer-config and the instruction docs. Outside archive/, the only other hits are comments, test fixtures and `build-loop.sh:718` (a comment) (paraphrased — no quote available because the claim covers the absence of other call sites across the grep).

**Evidence:** `scripts/lite-review.py:165-185`; `test/skills/generate-reports.bash:227-289`; `devcontainer-config/cc-isolated.sh:1007`

---

## Claim 3: "`--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both named callers follow the no-tools and read-only rungs, and that the one Bash grant (deny-record) pairs Bash with a `--disallowedTools` deny. It does not establish the `acceptEdits` / `--add-dir` rung, which neither caller uses and which no live call site exercises.
**Legibility-target:** for-author

lite-review: `"--tools", "",` and `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery` (`scripts/lite-review.py:174,178`). generate-reports: `claude_args+=(--tools "$TOOLS_ARG")` (`:236`), run as `(cd "$temp_dir" && …` where `temp_dir=$(mktemp -d)` (`:249,285`). The runner contract refuses write tools, and Bash is allowed only as deny-record: `# Bash is the one exception, and only as FIXTURE_BASH=deny-record` (`test/skills/runner-contract.bash:18`). That case adds `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` (`test/skills/generate-reports.bash:137,242-244`). The CLI's own help (`claude --help`, 2.1.337) lists `--tools <tools...> Built-in tools to make available: "" for none`.

**Evidence:** `scripts/lite-review.py:165-180`; `test/skills/generate-reports.bash:137,227-251,285-289`; `test/skills/runner-contract.bash:18-22,59-62`. Command `timeout 30 claude --help` in `$FC/`, 2026-12-06T20:56:10Z, exit 0, output `$FC/claude-help.txt`.

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does; `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the installed CLI's help text (2.1.337) and with generate-reports.bash's own recorded observation. It does not establish live behavior: no live `claude -p` was run, so whether claude.ai connectors actually appear under `--tools ""` was taken from the script's recorded probe.
**Legibility-target:** for-author

The help text gives `--strict-mcp-config  Only use MCP servers from --mcp-config, ignoring all other MCP configurations`. For `--restricted` it gives `ignores user, project and local settings files (managed settings and --settings still apply; add --strict-mcp-config to skip MCP servers too)`. For `--safe-mode` it gives `Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, …) disabled` (`$FC/claude-help.txt`). The script records the same thing: `--strict-mcp-config no account MCP connectors (Claude Docs create/update/ delete leaked into every run without it, even under --tools "")` and `--restricted … user and project settings files (and so the user's hooks) are ignored` (`test/skills/generate-reports.bash:76-84`). Its argv carries all three flags (`:227-228`).

**Evidence:** `test/skills/generate-reports.bash:74-90,227-228`; `$FC/claude-help.txt` (command as in Claim 3).

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone"

**Location:** `CLAUDE.md:10`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both callers' JSON paths: lite-review's `json` envelope and generate-reports' `stream-json` result event. It does not cover generate-reports' plain-text mode (`FIXTURE_TRANSCRIPT` unset), which asks for no JSON and is judged by the exit code only. The clause scopes that mode out.
**Legibility-target:** for-author

lite-review reads both fields: `if env.get("is_error") or env.get("subtype") != "success":` (`scripts/lite-review.py:216`), and it never tests `proc.returncode` except in an error message (`:184`). generate-reports in transcript mode records `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:291`) and then reads only `is_error`: `if . == null then "none" elif .is_error == true then "error" else "ok" end` (`:306`). That is "is_error, plus subtype where it is read", with the exit code as an extra signal and never the only one.

**Evidence:** `scripts/lite-review.py:165-219`; `test/skills/generate-reports.bash:283-313`

---

## Claim 6a: Decision-log row 93's records, rows, Q-IDs and paths ("supersedes decision 005 … 020 … log row 57 … row 24's clause …; Decisions 008, 010 and 012 …; Q-350, its "Plus:" item; Q-423 [2]; research-2026-12-03…; research-2026-12-06…")

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and content-match of every cited record, row, Q-ID and path. It does not establish the "twenty jobs" count, which is Claim 6b.
**Legibility-target:** for-orchestrator-synthesis

All five records exist (`005-validation-step-self-improvement.md`, `008-…`, `010-si-rewrite-three-phase.md`, `012-…`, `020-self-improvement-loop-dogfoods-repo-process.md`). Row 24 reads `… built by a single \`claude_headless_flags()\` helper` (`log.md:48`), and row 57 reads `**The self-improvement loop (\`scripts/self-improvement.sh\`) will be resumed, not retired.**` (`log.md:80`). Q-350's answer line holds `Plus: retire scripts/self-improvement.sh (roadmap Next 3)` (`docs/working/questions-archive.md:12761`). Q-423 is `ANSWERED`, `Q-423: [2]`, and its option [2] carries the size waiver (`questions-archive.md:12894-12896`). Both research docs are tracked (`git ls-files` lists them). "~10,600-line deletion" quotes the research's `about 10,600 counted lines` (`research-2026-12-03…:204`). "had not run since June 2026" matches `newest archived round report, timestamped 2026-06-23` (`research-2026-12-03…:318`).

**Evidence:** `docs/decisions/log.md:48,80,116`; `docs/working/questions-archive.md:12760-12900`; `docs/working/research-2026-12-03-retire-self-improvement-research.md:204,312-318`

---

## Claim 6b: "research … found two of its twenty jobs with no other home (an outcome check for merged changes, a subtraction pass)"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the research doc's rows. It does not dispute the two use cases named.
**Legibility-target:** for-author

The research counts jobs as rows. Three of the twenty have no home, and they describe two use cases: `Of the twenty things it does (rows A to T), seventeen have a home … Three rows (O, Q and S) describe two use cases that have none` (`research-2026-12-03…:312-314`). A precise version would read "three of its twenty jobs (two use cases)". Q-423 itself says "Two do not", so the row follows Q-423's wording.

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:312-317`

---

## Claim 7: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement loop, and left Relevant paths then: the METRIC rows below no longer have a reader." / "… METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that nothing live reads METRIC rows and that the morning summary did. It does not establish whether anything still emits them.
**Legibility-target:** for-author

At the base commit the reader existed: `METRIC)` case at `d077d614:scripts/lib/si-morning-summary.sh:1240`. On HEAD, `git grep -n METRIC -- scripts hooks test workflows skills` finds no hit (paraphrased — no quote available because the claim covers absence of code (no matching grep results)). The file is in the branch's deleted-file stat, and its commit 9c392ac1 is dated 2026-12-06.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-21,57`; `d077d614:scripts/lib/si-morning-summary.sh:1219-1240`

---

## Claim 8: "(`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06.)" and the "(Formerly: …)" / "(removed 2026-12-06 with the loop)" notes

**Location:** `docs/thoughts/code-review-evaluation-state.md:31-32,183,385`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, its date, and the bug's presence before it. It does not establish that no other rubric-by-glob selection survived elsewhere.
**Legibility-target:** for-author

`git show -s a9fa0ba6` gives `a9fa0ba61 2026-07-30 16:47:05 -0700 feat(code-review): evidence-gate Confirmed Good, label clean runs, fix rubric selection`. Its diff adds `select_run_rubric()` with the comment `The old selector was \`ls -1 .../code-review-rubric*.md | head -1\``. The parent still carries the bug at line 1404: `CR_RUBRIC_RED=$(count_rubric_red "$(ls -1 "$CR_ARCHIVE"/code-review-rubric*.md 2>/dev/null | head -1)")` (`a9fa0ba6^:scripts/self-improvement.sh:1404`).

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:385`; `a9fa0ba6^:scripts/self-improvement.sh:1404`

---

## Claim 9: "`git diff --stat --diff-filter=D d077d614...HEAD`: 33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:25-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stat, the sum and each addend. It does not establish line counts of the deleted test files one by one.
**Legibility-target:** for-orchestrator-synthesis

The stat line is `33 files changed, 10764 deletions(-)`. The 12-03 doc's sum: `(2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219)` (`research-2026-12-03…:204-205`). `python3 -c "print(2052+2725+4408+383+414+280+146+219, 10627-146+266+17)"` prints `10627 10764`. `git show d077d614:<f> | wc -l` gives 146 (checklist), 17 (json-utils.sh) and 266 (q125-verify-check.sh).

**Evidence:** research doc lines 25-27; command run 2026-12-06 ~21:01Z, cwd the worktree, exit 0, output `10627 10764` (inline python; no file because the whole output is the two numbers quoted above).

---

## Claim 10: Sweep table ("Command, run on the branch after the edits … The rest, per file, with what happened")

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's file and count against a fresh `git grep` with the stated patterns plus the 23 deleted test names. It does not establish the "second, wider sweep" (line 73), which was not re-run.
**Legibility-target:** for-author

Re-running the grep on HEAD reproduces every leave-alone row's count: `.gitignore:2`, `devcontainer-config/Dockerfile:1`, `docs/constraints.md:1`, `docs/decisions/log.md:6`, `docs/roadmap.md:15`, `docs/working/questions-archive.md:123`, `docs/working/live-check-q125.sh:1`, `scripts/hermeticity/adapters/bash.json:2`, `scripts/skill-usage-report.sh:1`, `test/hermeticity-lint.bats:1`, `test/scripts/board.bats:1`, and three DD transcripts (`$FC/sweep.txt`). The edited-history rows also hold (`docs/spikes/…:4`, `docs/thoughts/…:3`). Two rows cannot be counts "after the edits": `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)` have 0 hits on HEAD. Their counts are base-commit hits (`d077d614:global-instructions/CLAUDE.md:329`, `d077d614:guides/sandbox-tool-map.md:4,45`). A precise header would say those two counts are from before the edit.

**Evidence:** research doc lines 31-66; `git grep -c <patterns>` run 2026-12-06T21:01:42Z, cwd the worktree, exit 0, log `$FC/sweep.txt`.

---

## Claim 11: "`scripts/hermeticity-lint --root . --closure` over every tracked `.bats` file on the branch, before any adapter change, reported only two spawn sites: `test/auto-approve-allowed-commands.bats spawns: curl` and `test/lite-review-fix-drift-prompt.bats spawns: claude`, both direct." / "verified to fail with `test/skills` removed from `search_dirs`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:79-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two-site result with the pre-change search_dirs, the after-change closures and the anchor failure without the dir. It does not cover Python suites.
**Legibility-target:** for-orchestrator-synthesis

I copied the adapters to `$FC/adapters-no-skills/` with `test/skills` removed from `closure.search_dirs`. A closure over every tracked non-archive `.bats` file then gives exactly `test/auto-approve-allowed-commands.bats  spawns: curl` and `test/lite-review-fix-drift-prompt.bats  spawns: claude` (`$FC/noskills-all-spawns.txt`). With the shipped adapters, `--closure test/generate-reports.bats` prints `test/skills/generate-reports.bash  spawns: claude`, and the same command without the dir prints only `test/generate-reports.bats`. The whole-tree lint prints `138 test file(s) checked, no unstubbed network spawns.`

**Evidence:** research doc lines 79-108. Commands: `timeout 120 scripts/hermeticity-lint --root . [--adapters $FC/adapters-no-skills] --closure <suite>`, 2026-12-06T20:58:02Z / 20:58:19Z, exit 0, logs `$FC/closure-genrep.txt`, `$FC/closure-genrep-noskills.txt`, `$FC/noskills-all-spawns.txt`; `timeout 300 scripts/hermeticity-lint --root . --lang bash`, exit 0, log `$FC/lint-bash.txt`.

---

## Claim 12: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-16`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers under scripts/, hooks/ and test/ at the base commit and on HEAD. It does not cover archive/.
**Legibility-target:** for-orchestrator-synthesis

At base, the only hits are `d077d614:scripts/self-improvement.sh:285:# shellcheck source=lib/json-utils.sh` and `:286:source "$SCRIPT_DIR/lib/json-utils.sh"`. On HEAD, the only non-history hit is decision-log row 93's prose.

**Evidence:** `d077d614:scripts/self-improvement.sh:285-286`

---

## Claim 13: ".shellcheckrc's SC1091 reason … a `shellcheck --norc -x -i SC1091` run over the tree still reports `Not following` notes (for example `devcontainer-config/cc-push.sh` … and probes under `docs/reviews/`)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:110-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the notes' existence. "for example" correctly marks the list as partial (see Claim 1 for the full extent).
**Legibility-target:** for-author

These are the same runs as Claim 1: cc-push.sh and 12 probes report `SC1091 (info): Not following: …`.

**Evidence:** `$FC/shellcheck.log`, `$FC/shellcheck-all.log` (see Claim 1 for the commands).

---

## Claim 14: "the subtraction-pass brief should decide `scripts/skill-usage-report.sh` and `classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted morning summary" / "`scripts/skill-usage-report.sh` lost its only scripted caller with `flag-removal-candidates.sh`" / "`scripts/lite-review.py` … lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:158-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live callers in scripts/, hooks/, workflows/, skills/ and devcontainer-config at base and on HEAD. It does not cover manual or by-hand invocations named in guides.
**Legibility-target:** for-orchestrator-synthesis

At base, the only non-test caller of `classify_skill_path` was `d077d614:scripts/lib/si-morning-summary.sh:1123: classified=$(classify_skill_path "$path")`. On HEAD, only its definition (`scripts/lib/skill-paths.sh:86`) and its unit tests remain. At base, the only scripted caller of skill-usage-report was `d077d614:scripts/flag-removal-candidates.sh:165: usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. lite-review's argv (`scripts/lite-review.py:169-176`, quoted in Claim 2) has no `--strict-mcp-config`.

**Evidence:** `scripts/lib/skill-paths.sh:86`; `d077d614:scripts/lib/si-morning-summary.sh:1123`; `d077d614:scripts/flag-removal-candidates.sh:165`; `scripts/lite-review.py:169-176`

---

## Claim 15: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern" (and the same pointer in sandbox-tool-map: "`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`")

**Location:** `global-instructions/CLAUDE.md:329`; `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named suite's `setup()` holds the three steps. It does not require a byte-identical `mkdir` (the suite uses `mkdir -p` with two dirs, and so did the deleted suite).
**Legibility-target:** for-author

`test/generate-reports.bats:9-41`: `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"`, then `cat > "$TEST_TMPDIR/bin/claude" <<EOF`, `chmod +x "$TEST_TMPDIR/bin/claude"`, `PATH="$TEST_TMPDIR/bin:$PATH"`, all inside `setup() {`.

**Evidence:** `test/generate-reports.bats:9-42`

---

## Claim 16: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version."

**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the port is filed. It does not establish that the port will be built: it is a roadmap Idea, not a scheduled item.
**Legibility-target:** for-author

`docs/roadmap.md:132`: `- **Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04).`

**Evidence:** `docs/roadmap.md:132`; `guides/README.md:23`

---

## Claim 17: "**`docs/working/hypothesis-log.md`** and **`docs/working/hypothesis-backlog.md`** — This repo's hypothesis records, kept as history since the loop that fed them was retired." / "Health checks (`health-check.sh`), which check this repo's own layout."

**Location:** `guides/cross-project-setup.md:44-46`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two files' tracked status. It does not cover the `scripts/` bullet beyond the health check.
**Legibility-target:** for-author

`docs/working/hypothesis-backlog.md` is tracked. `docs/working/hypothesis-log.md` is not: `.gitignore:30` reads `docs/working/hypothesis-log.md`, and the file is absent from this worktree (it exists only as a local file in the /workspace checkout). "Kept as history" therefore holds for the backlog, and for the log only as a local, untracked file. A precise version would say the log is gitignored and local.

**Evidence:** `.gitignore:30`; `guides/cross-project-setup.md:45`

---

## Claim 18: "overnight runs (cron; the self-improvement loop this caveat first named is retired) need reworking to `devcontainer exec`"

**Location:** `guides/devcontainer-setup.md:435-436`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the caveat first named the SI loop. It does not establish the unchanged "decision 015 lists it as a Revisit trigger" clause.
**Legibility-target:** for-author

Decision 015 reads `SI-loop/cron launch paths must be reworked to \`devcontainer exec\` or equivalent (H5 verification pending)` (`docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98`), and the base guide line read `**SI loop / cron (H5, unverified):**`.

**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98`

---

## Claim 19: "The self-improvement loop this checklist names … was retired on 2026-12-06 (owner answer Q-423 [2] …). The dev cycle's deep audit will run a rewritten version of this pass"

**Location:** `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The same residue as Claim 16 (the port is an Idea).
**Legibility-target:** for-author

Q-423 reads `Q-423: [2]` (`questions-archive.md:12896`), and the roadmap Idea is at `docs/roadmap.md:132`.

**Evidence:** `docs/working/questions-archive.md:12894-12896`; `docs/roadmap.md:132`

---

## Claim 20: "# Path-classification helpers shared with health-check and skill-usage-report."

**Location:** `hooks/log-usage.sh:17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the live sourcers of skill-paths.sh. It does not cover test-only sourcers.
**Legibility-target:** for-author

The sourcers are `scripts/health-check.sh:83: source "$REPO_ROOT/scripts/lib/skill-paths.sh"`, `scripts/skill-usage-report.sh:19: source "$SCRIPT_DIR/lib/skill-paths.sh"` and the hook itself at `:19`. `extract_skill_name` is called in all three (`hooks/log-usage.sh:64`, `scripts/health-check.sh:114`, `scripts/skill-usage-report.sh:49`).

**Evidence:** `hooks/log-usage.sh:17-19,64`; `scripts/health-check.sh:83,114`; `scripts/skill-usage-report.sh:19,49`

---

## Claim 21: "Path A (one approach dominates) and Path C (a build loop / overnight) render a static decision block"

**Location:** `patterns/requesting-user-input.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the workflow's Path definitions.
**Legibility-target:** for-author

`workflows/divergent-design.md:341` reads `**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).** Do **not** call \`AskUserQuestion\``.

**Evidence:** `workflows/divergent-design.md:341`

---

## Claim 22a: "The adapter's `search_dirs` list is only the fallback for a path built from a variable, which cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:69-70`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resolver's handling of every reference token. It does not establish any change to the real tree's closures today: every real-tree closure difference caused by adding `test/skills` comes from a variable-built path.
**Legibility-target:** for-author

The resolver looks up a token's basename in `search_dirs` for every token, including literal ones. Step (1) appends the literal match and does not `continue`, and step (2) then runs on the same token:

```python
# scripts/hermeticity-lint:584-600 (inside _resolve_basename_in_dirs, :561-601 — read)
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            for ext in exts:
                cand = base_dir / (tok.lstrip("/") + ext)
                if cand.is_file() and _inside(cand, root):
                    out.append(cand.resolve())

        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```

Probe: in a scratch git root, `test/x.bats` holds `load helpers`, and both `test/helpers.bash` and `test/skills/helpers.bash` (the latter containing `claude -p hi`) exist. With the shipped adapters, `--closure test/x.bats` prints `test/helpers.bash` and also `test/skills/helpers.bash  spawns: claude`. With `test/skills` removed, the second line is gone. So, with `test/skills` added, a literal `load helpers` in any test/ suite also pulls in the real `test/skills/helpers.bash`. That is a safe-direction over-approximation, but the README's mechanism ("only the fallback for a path built from a variable") is wrong. The resolver's own docstring (`scripts/hermeticity-lint:569-571`, pre-existing, not on this branch) states the same intent. A precise version: "search_dirs is searched by basename for every reference, after the referring-file lookup; for a variable-built path it is the only lookup that can succeed." A diff of every non-test/skills suite's closure with and without the dir shows only the two generate-reports suites change, via variable-built paths (`$FC/closure-diff-nonskills.txt`).

**Evidence:** `scripts/hermeticity-lint:561-601`; `scripts/hermeticity/adapters/README.md:66-72`. Probe run 2026-12-06T20:59:10Z, cwd a scratch fake root under `$FC/` (removed after), command `timeout 60 scripts/hermeticity-lint --root <fake> [--adapters $FC/adapters-no-skills] --closure test/x.bats`, exit 0, log `$FC/literal-probe.txt`; real-tree diff log `$FC/closure-diff-nonskills.txt`.

---

## Claim 22b: "`test/skills` joined it when the self-improvement loop was retired, so `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` still reaches the runner it executes."

**Location:** `scripts/hermeticity/adapters/README.md:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closure reaching the runner through the GEN assignment. It does not cover runtime: the suite runs a copy under `$TEST_TMPDIR`, not the repo file.
**Legibility-target:** for-author

`test/generate-reports.bats:14` holds `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`. The closure with the dir includes `test/skills/generate-reports.bash  spawns: claude`, and without it the closure does not (Claim 11).

**Evidence:** `test/generate-reports.bats:12-14`; `$FC/closure-genrep.txt`, `$FC/closure-genrep-noskills.txt`

---

## Claim 23a: "test/skills is here so generate-reports.bats's GEN=… (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors."

**Location:** `scripts/hermeticity/adapters/bash.json:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that generate-reports.bash is the only file any bash suite reaches indirectly with a spawn. It does not cover the python adapter.
**Legibility-target:** for-orchestrator-synthesis

Across every tracked non-archive `.bats` file, the closure members other than the suite itself that carry `spawns:` are only `test/generate-reports-web-grant.bats -> test/skills/generate-reports.bash  spawns: claude` and `test/generate-reports.bats -> test/skills/generate-reports.bash  spawns: claude` (`$FC/indirect-spawns.txt`). The suite copies, then runs, the runner: `cp "$REPO_ROOT/test/skills/generate-reports.bash" …` (`test/generate-reports.bats:12`).

**Evidence:** `test/generate-reports.bats:12-14`; log `$FC/indirect-spawns.txt` (per-suite `timeout 60 scripts/hermeticity-lint --root . --closure <suite>`, 2026-12-06 ~20:58Z, exit 0).

---

## Claim 23b: "The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source), so a network call added there turns all of them red at once."

**Location:** `scripts/hermeticity/adapters/bash.json:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers runner-contract.bash's closure membership for every suite that loads eval-helpers, with and without the dir. The "turns all of them red" consequence follows from membership plus the lint's rule and was not run with a planted spawn.
**Legibility-target:** for-author

`test/skills/eval-helpers.bash:11` reads `source "$EVAL_HELPERS_DIR/runner-contract.bash"`. For every `test/skills/**/*.bats` that loads eval-helpers, runner-contract.bash is in the closure with the dir and absent without it. The per-suite counts are in `$FC/runner-contract-closures.txt`, for example `test/skills/fact-check-eval.bats with=1 without=0 loads_eval_helpers=1`.

**Evidence:** `test/skills/eval-helpers.bash:8-11`; log `$FC/runner-contract-closures.txt` (2026-12-06 ~20:58Z, exit 0 per run).

---

## Claim 23c: "It is a fallback, not the rule below: resolution relative to the referring file still comes first."

**Location:** `scripts/hermeticity/adapters/bash.json:29`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "fallback" against the resolver. "Comes first" is true as evaluation order only, and the order does not gate step (2).
**Legibility-target:** for-author

This is the same mechanism as Claim 22a: the referring-file lookup runs first, but the search_dirs lookup runs on every token whether or not the first lookup matched (`scripts/hermeticity-lint:584-600`, quoted in 22a). It is additive, not a fallback, as the literal-path probe shows (`$FC/literal-probe.txt`). The practical effect in today's tree is nil (`$FC/closure-diff-nonskills.txt`).

**Evidence:** `scripts/hermeticity-lint:584-600`; `$FC/literal-probe.txt`

---

## Claim 24: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now): a file named after the binary is created AND a dir is prepended to PATH."

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that generate-reports.bats's stub is what this rule recognizes. It does not establish where the pattern was first used beyond the deleted suite's base content.
**Legibility-target:** for-author

The base suite had `mkdir -p "$TEST_TMPDIR/bin"` and `printf … > "$TEST_TMPDIR/bin/claude"` (`d077d614:test/round-log-functions.bats:24-26`). With `stub_rules` emptied in a copied adapter dir, the whole-tree lint fails with `test/generate-reports.bats: can spawn \`claude\` (via test/skills/generate-reports.bash)` and `4 violation(s)`. With the shipped rules it is green (`$FC/lint-bash.txt`).

**Evidence:** `test/generate-reports.bats:25,41`; `timeout 300 scripts/hermeticity-lint --root . --adapters $FC/adapters-nostub --lang bash`, 2026-12-06T20:59:57Z, exit 1, log `$FC/lint-nostub.txt`.

---

## Claim 25: "#  10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header and the main() call list. It does not cover external docs that cite check numbers.
**Legibility-target:** for-author

The header keeps `#  11. Document freshness…` through 14. `main()` no longer calls `check_feature_integration`, and `check_doc_freshness` follows `check_skill_fixture_coverage` (shared diff hunk `@@ -1186,7 +1108,6 @@`).

**Evidence:** `scripts/health-check.sh:57-64`; `scripts/health-check.sh` main()

---

## Claim 26: "Skip .claude/ as well as .git/: Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop's history with .claude/wt-*. It does not establish Claude Code's own worktree location from Claude Code's docs; that part rests on the repo's comments.
**Legibility-target:** for-author

0a4e42d9 (2026-07-22) set `WORKTREE_BASE="${WORKTREE_BASE:-$REPO_DIR/.claude/wt}"`, with the comment `Claude Code's own worktrees live in .claude/worktrees/`. Worktree dirs were `WT_DIR="$WORKTREE_BASE-$TASK_ID"`, so `.claude/wt-<task>`. At the base commit the loop had moved away: `It used to be .claude/wt-<task>` … `SI_DEFAULT_WORKTREE_BASE="$REPO_DIR/.worktrees/si-wt"` (`d077d614:scripts/self-improvement.sh:503,509`). `hooks/guard-trusted-writes.py:261` also reads `\`.claude/worktrees/<name>/\` (Claude Code's own)`.

**Evidence:** `git show 0a4e42d9 -- scripts/self-improvement.sh`; `d077d614:scripts/self-improvement.sh:500-510,1155`; `hooks/guard-trusted-writes.py:260-263`

---

## Claim 27: "Success is judged from the JSON envelope (is_error, subtype), not the exit code"

**Location:** `scripts/lite-review.py:38-39`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main()'s judgment. It does not cover a non-JSON stdout, which exits through `run_claude`'s JSONDecodeError path instead.
**Legibility-target:** for-author

`if env.get("is_error") or env.get("subtype") != "success":` (`scripts/lite-review.py:216`). `num_turns` is only recorded (`:237`), never judged.

**Evidence:** `scripts/lite-review.py:181-185,214-218,237`

---

## Claim 28: "which a caller (then flag-removal-candidates.sh, since retired) read as "no removal candidates""

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the deleted script called this one. It does not re-verify the historical "read as" behavior.
**Legibility-target:** for-author

`d077d614:scripts/flag-removal-candidates.sh:165: usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`; the file is in the deleted stat.

**Evidence:** `d077d614:scripts/flag-removal-candidates.sh:14,165`

---

## Claim 29: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of "Merging replicate verdicts" below)."

**Location:** `skills/code-review/SKILL.md:509-510`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cross-reference target. It does not establish any mechanical enforcement.
**Legibility-target:** for-author

`#### Merging replicate verdicts (most-severe-wins)` (`:547`); its step 3, `3. **Record per-replicate verdicts on every merged claim, inside the standard schema.**`, holds `The header MUST carry, … a bolded \`**Commit:** <reviewed HEAD short SHA>\` line` (`:616-617`).

**Evidence:** `skills/code-review/SKILL.md:547,589,616-622`

---

## Claim 30: "These two are a contract, not decoration: a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:619-622`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that Gate 1h parsed them and that no script does now ("a reader" is a person or agent). It does not establish any live parser.
**Legibility-target:** for-orchestrator-synthesis

Base: the deleted replication test grepped the gate for `CR_REPLICATION=$(sed` and `CR_FC_COMMIT=$(sed` (shared diff, `test/skills/code-review-factcheck-replication.bats`). On HEAD, `git grep -nE 'Replication:|\*\*Commit:\*\*' -- scripts hooks` finds nothing (paraphrased — no quote available because the claim covers absence of code (no matching grep results)).

**Evidence:** `skills/code-review/SKILL.md:616-622`; `d077d614:test/skills/code-review-factcheck-replication.bats:109-132`

---

## Claim 31: "List working docs in `docs/working/` whose task has merged, in the cycle record." (removed clause naming `archive-working-docs.sh`)

**Location:** `skills/dev-cycle/SKILL.md:547`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill no longer names a deleted script. No other claim is made.
**Legibility-target:** for-author

`skills/dev-cycle/SKILL.md:547` now reads only `- List working docs in \`docs/working/\` whose task has merged, in the cycle record.`, and `scripts/archive-working-docs.sh` is in the deleted stat.

**Evidence:** `skills/dev-cycle/SKILL.md:547`

---

## Claim 32: "Its scripts were the tree's only INDIRECT call sites (a suite reaching `claude` through a script it runs, the 4d39475 shape), so the retirement taught the bash adapter one more search dir, test/skills … The first anchor fails without that dir." and the three anchors

**Location:** `test/hermeticity-lint.bats:877-917`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the base-commit indirect census, the three anchors passing, the first anchor's dependence on the dir, and the stub anchor's dependence on stub_rules. It does not cover the python adapter.
**Legibility-target:** for-orchestrator-synthesis

At base (`git archive d077d614 scripts test hooks` into `$FC/base/`, closure over every suite), the indirect spawn members are only `scripts/lib/si-morning-summary.sh  spawns: claude` and `scripts/self-improvement.sh  spawns: claude` (`$FC/base-indirect.txt`). On HEAD, `timeout 600 bats -f anchor test/hermeticity-lint.bats` prints `ok 1 … ok 2 … ok 3` (`$FC/anchors.txt`). Without test/skills, the closure lacks `test/skills/generate-reports.bash`, so anchor 1's `grep -qE '^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'` cannot match (`$FC/closure-genrep-noskills.txt`). Without stub rules, the tree lint is red (Claim 24), which is what anchor 3 pins.

**Evidence:** `test/hermeticity-lint.bats:886-917`; logs `$FC/base-indirect.txt`, `$FC/anchors.txt` (2026-12-06T20:59:42Z, exit 0), `$FC/closure-genrep-noskills.txt`, `$FC/lint-nostub.txt`

---

## Claim 33: "helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh."

**Location:** `test/scripts/skill-paths.bats:3-5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 20.
**Legibility-target:** for-author

See Claim 20's quotes: the three sourcers.

**Evidence:** `hooks/log-usage.sh:19`; `scripts/health-check.sh:83`; `scripts/skill-usage-report.sh:19`

---

## Claim 34: "The failure cases read one run, over a copy of the guides with one guide the helper's lists name removed" (now pr-prep-quick-ref.md)

**Location:** `test/guides-paste-check.bats:21-24,194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the removed guide has exactly one entry in the helper's lists. Whether the suite passes is covered by Claim 38's health check run.
**Legibility-target:** for-author

`test/guides-paste-check.py:79` reads `('pr-prep-quick-ref.md', '## What this does'): 'a template',`, the only `pr-prep-quick-ref` hit in that file. It matches the assertion `… guides/pr-prep-quick-ref.md (## What this does` (`.bats:194`).

**Evidence:** `test/guides-paste-check.py:79`; `test/guides-paste-check.bats:24,194`

---

## Claim 35: "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run); the multi-round context only adds the step-5 `## Hypothesis: this round's claim` section on top."

**Location:** `workflows/divergent-design.md:346`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with :319, :325, :341, :344, :445 and build-loop.sh's brief text. It does not establish runtime behavior of any loop.
**Legibility-target:** for-orchestrator-synthesis

- `:319`: `so a non-interactive run — a build loop, or any \`/away\` batch — cannot hang`.
- Path B header: `tradeoff genuinely unclear, human present (interactive session)`.
- `:341`: `**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).**`.
- `:344`: `When the multi-round trigger applies, also emit the \`## Hypothesis: this round's claim\` section`.
- `:445`: `**Round claim** *(optional — only when DD is invoked within a multi-round generation/picker context…)*`.
- `scripts/build-loop.sh:2374`: `No clear winner: proceed on divergent design's Path C tentative pick`.

All agree: presence or absence of a human picks B or C, and multi-round is additive.

**Evidence:** `workflows/divergent-design.md:319,323,341,344,346,445`; `scripts/build-loop.sh:2374`

---

## Claim 36: "the heading decision 012 pillar 1b requires; the retired self-improvement loop's script required it too" / "(`docs/working/feature-ideas-round-1.md`) was a gitignored per-round output of the retired self-improvement loop"

**Location:** `workflows/divergent-design.md:445,611`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both historical attributions.
**Legibility-target:** for-author

The base script holds the heading at `d077d614:scripts/self-improvement.sh:783: ## Hypothesis: this round's claim`, and decision 012 has it at `:83`. `.gitignore:28` reads `docs/working/feature-ideas-round-*.md`, and the base script's header lists `#   docs/working/feature-ideas-round-N.md   DD output per round` (`:42`).

**Evidence:** `d077d614:scripts/self-improvement.sh:42,783`; `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:80-83`; `.gitignore:28`

---

## Claim 37: Commit messages (`git log d077d614..HEAD`): "the 20 loop-only test files"; "Fix the seven amber rows of pass 1"; "Decision-log row 93 supersedes decisions 005 and 020, row 57 and row 24's helper clause"; "json-utils.sh … (its only caller was the loop)"

**Location:** commits 9c392ac1, a3740e8f, 30aa4603
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and cross-references. The health-check claim is Claim 38.
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only --diff-filter=D d077d614...HEAD -- test | wc -l` gives 23 test files. Removing `test/q125-verify-check.bats` (the Q-125 pair) and the two `test/scripts/{archive-working-docs,flag-removal-candidates}.bats` (stated as "with their tests") leaves 20 (paraphrased — no quote available because this is a count over a file list). The pass-1 rubric has rows `| A1 |` through `| A7 |` and `No red items.` (`docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:16,27-33`). Row 93 matches (Claim 6a), and json-utils matches (Claim 12).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:27-33`; `docs/decisions/log.md:116`

---

## Claim 38: "Health check passes on the branch (fast and slow bats), and hermeticity-lint is clean."

**Location:** commit 9c392ac1 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a run of `scripts/health-check.sh` and of the lint on HEAD (30aa4603, which includes the later doc-only commits). It does not cover the commit-9c392ac1 tree exactly or confined runs (`confine-tests.sh` cannot run in this container, as the commit says).
**Legibility-target:** for-orchestrator-synthesis

The run on HEAD ends `All checks passed.` and `rc=0`. It ran both `=== Running fast tests ===` and `=== Running slow tests ===` with zero `not ok` lines (paraphrased — no quote available because the evidence is a ~3,000-line run log, summarized by its final lines and a `grep -c '^not ok'` count of 0).

**Evidence:** `timeout 590 scripts/health-check.sh`, cwd the worktree, started 2026-12-06T21:03:12Z, ended 21:11:31Z, exit 0, log `$FC/health-check.txt`; lint log `$FC/lint-bash.txt` (exit 0, `138 test file(s) checked, no unstubbed network spawns.`).

---

## Claims Requiring Attention

### Incorrect
- **Claim 22a** (`scripts/hermeticity/adapters/README.md:69-70`): `search_dirs` is not "only the fallback for a path built from a variable". `_resolve_basename_in_dirs` looks up every reference's basename there, literal ones included (`scripts/hermeticity-lint:584-600`). Since `test/skills` was added, a literal `load helpers` in any test/ suite also pulls in `test/skills/helpers.bash`. Reword as "searched by basename for every reference; the only lookup a variable-built path can satisfy". There is no real-tree impact today.
- **Claim 23c** (`scripts/hermeticity/adapters/bash.json:29`): "It is a fallback, not the rule below" has the same mechanism error: the search_dirs lookup is additive, not a fallback. "Comes first" is true only as evaluation order.

### Stale
- none

### Mostly Accurate
- **Claim 1** (`.shellcheckrc:7-10`): the cause is right, but the parenthetical lists cc-push.sh and docs/reviews probes as if exhaustive. 18 live scripts (scripts/, hooks/, test/skills/, devcontainer-config/) emit SC1091 the same way; add "e.g.".
- **Claim 6b** (`docs/decisions/log.md:116`): "two of its twenty jobs" should read three of the twenty rows (O, Q, S), which describe two use cases.
- **Claim 10** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`): the table says it was run after the edits, but its `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)` counts are pre-edit (0 on HEAD).
- **Claim 17** (`guides/cross-project-setup.md:45`): `hypothesis-log.md` is gitignored and local-only, not kept in the repo; only `hypothesis-backlog.md` is tracked.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r3.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: the resolver docstring at `scripts/hermeticity-lint:569-571` (pre-existing, not on this branch) states the same "fallback" intent as Claims 22a/23c; lite-review.py's missing `--strict-mcp-config` (already recorded as a follow-up).
- Escalate: nothing
