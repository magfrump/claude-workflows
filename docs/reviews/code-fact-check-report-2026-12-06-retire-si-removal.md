Commit: 053c9a62

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal (branch chore/retire-self-improvement)
**Scope:** branch diff `git diff d077d614...HEAD` (modified and added files, the research doc, and the two commit messages; deletions checked mechanically)
**Checked:** 2026-12-06
**Commit:** 053c9a62
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 36
**Summary:** 27 verified, 4 mostly accurate, 0 stale, 5 incorrect, 0 unverifiable

Execution logs (outside the repo, per the preamble's scratch rule):
`/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review/fact-check/logs/`.
All executed commands ran with cwd `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal` unless named otherwise, on 2026-12-06 between 20:38Z and 20:50Z (per-log timestamps inside the files).

Hallucination log read (`docs/reviews/hallucination-patterns.md`); Claim 15b resembles the logged class "a specific measured value quoted from an artifact set that does not contain it" (first seen 2026-08-19). No other claim matches a logged pattern.

---

## Claim 1: "Suppressed because some sourced paths do not resolve from where shellcheck runs: a `source=` hint relative to the script's own dir (devcontainer-config/cc-push.sh sourcing cc-gitdir.sh)"

**Location:** `.shellcheckrc:7-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers shellcheck 0.9.0 emitting SC1091 for cc-push.sh's source when run from the repo root, and the cause (cwd-relative resolution of a script-dir-relative hint); does not establish that cc-push.sh is the only such script (about 30 live scripts have the same shape, e.g. `hooks/log-usage.sh:16,19`, `scripts/board.sh:77-83`, `scripts/health-check.sh:79-83`).

`devcontainer-config/cc-push.sh:213-214`:
```
# shellcheck source=cc-gitdir.sh
source "$CC_PUSH_DIR/cc-gitdir.sh"
```
`shellcheck --norc -x -i SC1091 devcontainer-config/cc-push.sh` from the repo root exits 1 with `SC1091 (info): Not following: cc-gitdir.sh: openBinaryFile: does not exist`. Run from `devcontainer-config/`, or with `-P SCRIPTDIR`, it exits 0, which confirms the stated cause (paraphrased — no quote available because this is the result of two command runs, captured in the logs named below).

**Evidence:** `devcontainer-config/cc-push.sh:213-214`; `.shellcheckrc:7-9`; command `timeout 60 shellcheck --norc -x -i SC1091 devcontainer-config/cc-push.sh`, exit 1, log `sc-ccpush.txt`; tree-wide `--norc` run log `sc-tree.txt`; `-P SCRIPTDIR` run log `sc-tree-scriptdir.txt` (2026-12-06T20:40:49Z).

---

## Claim 2: "or a helper a committed probe under docs/reviews/ names by a path that has moved"

**Location:** `.shellcheckrc:9-10`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the cause of SC1091 for the tracked `docs/reviews/**/*.sh` probes; does not establish anything about untracked probes.

The probes do emit SC1091, but not because a path moved. For example `docs/reviews/execution-logs/acr-299727c-probes.sh:13` sources `../../../test/skills/eval-helpers.bash`, and that file exists. From the probe's own directory, the path resolves to `test/skills/eval-helpers.bash`. With `shellcheck --norc -x -P SCRIPTDIR -i SC1091` over every tracked `.sh`/`.bash` outside `archive/`, only one note remains: `docs/reviews/execution-logs/q058-648124c/esc.sh line 18` (`. "$W/fns.sh"`, a runtime temp path). So the probes' notes have the same cause as Claim 1: the path is relative to the script's directory, but shellcheck resolves it from the current directory. A reader would conclude these probes are broken; they are not.

**Evidence:** `.shellcheckrc:9-10`; logs `sc-reviews.txt`, `sc-tree.txt` (exit 1 per file) and `sc-tree-scriptdir.txt` (1 remaining note); `docs/reviews/execution-logs/q058-648124c/esc.sh:18`.

---

## Claim 3: "A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`)"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked `scripts/`, `hooks/`, `devcontainer-config/`, `profiles/`, `test/` and `*.py` code that invokes `claude -p`; does not establish callers in untracked files or `archive/`.

`scripts/lite-review.py:169-176` builds `["claude", "-p", "--model", model, "--output-format", "json", "--system-prompt", SYSTEM_PROMPT, "--tools", "", "--no-session-persistence"]`, and `test/skills/generate-reports.bash:229-230` builds `claude_args=(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)`, which it runs at line 286 (`| claude "${claude_args[@]}"`). A `git grep` for `claude -p` / `"claude", "-p"` across those trees finds no other live caller; the other hits are bats stubs, `transcript.jq` and comments (paraphrased — no quote available because the claim covers the absence of other callers, from grep results).

**Evidence:** `scripts/lite-review.py:165-185`; `test/skills/generate-reports.bash:229-291`.

---

## Claim 4: CLAUDE.md line 10 is "section 4's wording, verbatim"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20,115`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte equality of `CLAUDE.md:10` with the quoted proposal at `docs/working/research-2026-12-03-retire-self-improvement-research.md:259`; does not establish that the wording is correct (Claims 5-6).

`diff <(sed -n 10p CLAUDE.md) <(sed -n 259p docs/working/research-2026-12-03-...md | sed 's/^> //')` prints nothing (paraphrased — no quote available because the evidence is an empty diff).

**Evidence:** `CLAUDE.md:10`; `docs/working/research-2026-12-03-retire-self-improvement-research.md:259`.

---

## Claim 5: "gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool, in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes …"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the two named callers match the access ladder as they run today; does not establish what an Agent subagent can do under `--tools Agent`, or the CLI's actual `--add-dir` semantics.

lite-review matches the first rung: `"--tools", ""` and `cwd=empty_cwd  # empty non-repo dir` (`scripts/lite-review.py:174,178`). In generate-reports, every `FIXTURE_TOOLS="none"` runner is `FIXTURE_MODE="inline"`, so it runs in an empty temp dir. The `Read,Grep,Glob` runners run in a temp git repo, which fits the read rung. No runner passes `acceptEdits`. Two runners fit no rung exactly. `test/skills/arithmetic-eval/runner.bash` offers `FIXTURE_TOOLS="Bash"`, a tool that can write; it is made safe by `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` (`test/skills/generate-reports.bash:137`), not by leaving the tool out. `test/skills/matrix-analysis/runner.bash` offers `FIXTURE_TOOLS="Agent"`. The precise version would add a rung such as "a tool offered but denied by `--disallowedTools`".

**Evidence:** `scripts/lite-review.py:167-180`; `test/skills/generate-reports.bash:137,148-151,229-245`; `test/skills/*/runner.bash` (FIXTURE_TOOLS/MODE lines).

---

## Claim 6: "A call that asks for JSON output is judged by its envelope (`is_error`, `subtype`), not its exit code (log rows 24, 37)."

**Location:** `CLAUDE.md:10`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how each named caller judges its run; does not establish CLI envelope semantics.

lite-review fits this exactly: `if env.get("is_error") or env.get("subtype") != "success": sys.exit(...)` (`scripts/lite-review.py:215-218`). generate-reports asks for `--output-format stream-json` only in transcript mode (line 233), and it then checks only `.is_error` of the last result event, not `subtype` (`if . == null then "none" elif .is_error == true then "error" else "ok" end`, lines 303-306). It also fails the run on the exit code: `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (line 291). Its non-transcript mode asks for text and is judged only by exit code, which falls outside the clause's condition. Log row 37, which the clause cites, names `is_error`/`num_turns`, not `subtype` (`docs/decisions/log.md:61`). The precise version: "`is_error` (and `subtype` where read)", and the exit code is an extra failure signal, not one ignored.

**Evidence:** `scripts/lite-review.py:214-218`; `test/skills/generate-reports.bash:231-235,286-311`; `docs/decisions/log.md:61`.

---

## Claim 7: Row 93's attribution "The owner asked to retire the loop (Q-350 R4 [1])"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the citation's pointer into `docs/working/questions-archive.md`; does not establish the owner's intent beyond the recorded answer.

Q-350's answer line is `Q-350: R1 [1], … R4 [1], … Plus: retire scripts/self-improvement.sh (roadmap Next 3); …` (`docs/working/questions-archive.md:12762`). Q-350 offers `[1] keep all` per risk row, and R4 is the risk "Self-merged code takes effect without your review" (`docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:35`). So "R4 [1]" means "keep risk R4". The retire request is the answer's separate "Plus:" item, as the 2026-12-03 research says (`the retire request is a separate "Plus:" item of that answer, which the roadmap files under risk R4`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:27-28`). The row copies the roadmap's label (`docs/roadmap.md:49`). The precise citation is "Q-350, its 'Plus:' item".

**Evidence:** `docs/working/questions-archive.md:12762`; `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:35`; `docs/working/research-2026-12-03-retire-self-improvement-research.md:26-29`.

---

## Claim 8: Row 93's other facts: the deleted-path list; supersedes 005, 020, row 57 and row 24's helper clause; 008, 010, 012 lose their loop; Q-423 [2] (retire, port two gaps, size-cap waiver); "two of its twenty jobs with no other home"; "had not run since June 2026"; subtraction-checklist kept, marked

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named record/row/answer exists and says what the row says it says; does not establish the precision of "~10,600" (the actual deletion is 10,764 lines; ~1.5% off, the figure Q-423 quoted).

Records `005-validation-step-self-improvement.md`, `008-…`, `010-si-rewrite-three-phase.md`, `012-…`, `020-self-improvement-loop-dogfoods-repo-process.md` exist. Row 24: `Every claude -p in scripts/self-improvement.sh … built by a single claude_headless_flags() helper` (`docs/decisions/log.md:48`). Row 57: `will be resumed, not retired` (`:80`). Q-423 is answered `Q-423: [2]`, and option [2] reads `Same unit, plus two roadmap Ideas: an outcome check …, and a subtraction pass at the deep audit` with the waiver granted under [1]'s "This answer grants the size waiver" (`docs/working/questions-archive.md:12896,12912-12913`). The 2026-12-03 research's job table runs A-T (20 jobs) and ends "Two use cases have no full home" (`research-2026-12-03…md:100`), with the newest round report "timestamped 2026-06-23" (`:103`). Every path the row lists appears in `git diff --stat --diff-filter=D d077d614...HEAD`, and that stat lists nothing else except the loop-only tests the row also names (paraphrased — no quote available because this compares a 33-row stat with the row's list).

**Evidence:** `docs/decisions/log.md:48,80,116`; `docs/working/questions-archive.md:12894-12920`; `docs/working/research-2026-12-03-retire-self-improvement-research.md:46-71,100-106`; log `del-numstat.txt`.

---

## Claim 9: "(`scripts/self-improvement.sh:1404` had this bug until the script was removed on 2026-12-06.)"

**Location:** `docs/thoughts/code-review-evaluation-state.md:385`
**Type:** Staleness
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the filename-ordered rubric-selection bug survived to removal; does not establish anything about other repos' copies.

The bug was fixed on 2026-07-30 by a9fa0ba6 ("fix rubric selection"), more than four months before the removal. At d077d614 the script reads: `The old selector was ls -1 .../code-review-rubric*.md | head -1 … Select by CONTENT: a rubric belongs to this run only if it names the reviewed commit or the run date` and defines `select_run_rubric()` (`d077d614:scripts/self-improvement.sh:359-384`). Line 1404 at d077d614 is test-gate bookkeeping (`record_gate "$TASK_ID" "tests" "pass"`). The precise version: "had this bug until a9fa0ba6 (2026-07-30)". The edit replaced an already-stale "still has" with a different false date.

**Evidence:** `d077d614:scripts/self-improvement.sh:359-395,1400-1406`; `git log -S'select_run_rubric()'` → `a9fa0ba61 2026-07-30 feat(code-review): … fix rubric selection`.

---

## Claim 10: "`git diff --stat --diff-filter=D d077d614...HEAD`: 33 files, 10,764 deleted lines"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two counts; the explanation that follows is Claim 11.

`git diff --stat --diff-filter=D d077d614...HEAD` ends `33 files changed, 10764 deletions(-)`. The numstat sum is 33 rows and 10764 lines.

**Evidence:** log `del-numstat.txt`; shared material line 37.

---

## Claim 11: "(the research doc's 10,600 plus `json-utils.sh`, and the bats files' growth since 2026-12-03)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the arithmetic behind 10,764; does not establish line counts at 2026-12-03 beyond what that doc records.

The bats files did not grow. The 20 loop-only test files total 4408 deleted lines, the same figure the 2026-12-03 table gives (`| 4408 | 20 files |`, `research-2026-12-03…md:121`). The real reconciliation: the 2026-12-03 sum is 10,627 (`2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219`, `:226`). Subtract the kept `subtraction-checklist.md` (146), add `docs/working/q125-verify-check.sh` (266, which that doc counted separately as "+266 under `docs/`") and `json-utils.sh` (17): 10,627 − 146 + 266 + 17 = 10,764 exactly. This resembles the logged hallucination class "a specific measured value quoted from an artifact set that does not contain it".

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:121,128,226-227`; log `del-numstat.txt` (`loop tests 20 4408`); python3 arithmetic run in-session.

---

## Claim 12: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-16`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers sourcing of the file and calls to its one function at d077d614; does not establish callers outside this repo.

At d077d614 the only non-history hit is `scripts/self-improvement.sh:286:source "$SCRIPT_DIR/lib/json-utils.sh"`, and its sole function `jq_update_inplace` has no reference in `scripts hooks test devcontainer-config` on the branch (paraphrased — no quote available because the claim covers the absence of callers, from grep results).

**Evidence:** `git grep -n json-utils d077d614`; `d077d614:scripts/self-improvement.sh:285-286`.

---

## Claim 13: The sweep table: every non-history hit of the sweep and its outcome

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:33-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the re-run grep's non-history files and counts match the table; does not establish that each leave-alone judgment is the right call.

Rerunning the stated `git grep -c` (with `-e` per deleted test basename) and excluding the stated history prefixes gives exactly the table's files, with matching counts: `.gitignore:2`, `devcontainer-config/Dockerfile:1`, `docs/constraints.md:1`, decisions 005/008/010/012/015/017/020, `docs/decisions/log.md:6`, `docs/roadmap.md:15`, spike 4, thoughts 3, the seven dated working docs, the ledger pair, idea-log 2, questions 1, questions-archive 123, `live-check-q125.sh:1`, `guides/test-hermeticity.md:1`, `bash.json:2`, `skill-usage-report.sh:1`, `hermeticity-lint.bats:1` (line 466), `board.bats:1` (line 231), and three DD transcripts. The two "missed" files (global CLAUDE.md, sandbox-tool-map) now have no hits, as edited. The leave-alone reasons hold where checked. `docs/constraints.md:13`'s rg covers `claude_headless_flags` in build-loop/dev-cycle code. `test/scripts/board.bats:231` asserts that the board does not call it. `devcontainer-config/Dockerfile` matches `enforcement='^devcontainer-config/(Dockerfile|…` (`hooks/live-verify-gate.sh:116`).

**Evidence:** log `sweep-counts.txt`; `docs/constraints.md:13`; `test/scripts/board.bats:230-232`; `hooks/live-verify-gate.sh:116`.

---

## Claim 14: "before any adapter change, reported only two spawn sites: … `auto-approve-allowed-commands.bats spawns: curl` and `lite-review-fix-drift-prompt.bats spawns: claude`, both direct … After it, the closures report `test/skills/generate-reports.bash spawns: claude` for both … and the whole-tree lint stays green (138 files…)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:78-98,139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the lint's output on the branch tree with and without `test/skills` in `search_dirs`; does not establish the lint's behavior at d077d614 (where the loop's scripts still existed).

`--closure` over every tracked `.bats` file with a copied adapter dir that lacks `test/skills` reports only `test/auto-approve-allowed-commands.bats  spawns: curl` and `test/lite-review-fix-drift-prompt.bats  spawns: claude`. With the branch adapter, it also reports `test/generate-reports-web-grant.bats => test/skills/generate-reports.bash  spawns: claude` and `test/generate-reports.bats => test/skills/generate-reports.bash  spawns: claude`. `scripts/hermeticity-lint --root . --lang bash` prints `138 test file(s) checked, no unstubbed network spawns.`, exit 0.

**Evidence:** logs `all-closures-noskills.txt`, `all-closures-branch.txt`, `lint-bash.txt` (exit 0); commands `timeout 60 scripts/hermeticity-lint --root . [--adapters <copy>] --closure <f>` per tracked bats file.

---

## Claim 15: "a `shellcheck --norc -x -i SC1091` run over the tree still reports `Not following` notes (for example `devcontainer-config/cc-push.sh` … and probes under `docs/reviews/`)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:109-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that such notes appear; does not establish their cause (see Claim 2).

The tree-wide run lists `In devcontainer-config/cc-push.sh line 214:` and twelve `docs/reviews/execution-logs/...` sites among about 40.

**Evidence:** log `sc-tree.txt`.

---

## Claim 16: "it now deletes `guides/pr-prep-quick-ref.md`, a guide with exactly one listed block"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:122-124`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the helper's lists; does not establish the guide's fence count.

`test/guides-paste-check.py` names the guide once: `('pr-prep-quick-ref.md', '## What this does'): 'a template',` (line 79), and `grep -c pr-prep-quick-ref` returns 1.

**Evidence:** `test/guides-paste-check.py:79`.

---

## Claim 17: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern" / "Pattern: `test/generate-reports.bats` (`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`)"

**Location:** `global-instructions/CLAUDE.md:329`; `guides/sandbox-tool-map.md:4,45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the suite's `setup()`; does not establish that every case in the suite uses only that stub.

`test/generate-reports.bats:9-42`, `setup()`: `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"` … `cat > "$TEST_TMPDIR/bin/claude" <<EOF` … `chmod +x "$TEST_TMPDIR/bin/claude"` / `PATH="$TEST_TMPDIR/bin:$PATH"` (excerpt ends :41; enclosing setup() closes at :42 — read). The guide's `mkdir "$TEST_TMPDIR/bin"` is `mkdir -p` with two dirs in the suite; the difference is immaterial.

**Evidence:** `test/generate-reports.bats:9-42`.

---

## Claim 18: "It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version." / "The dev cycle's deep audit will run a rewritten version of this pass"

**Location:** `guides/README.md:23`; `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the port is the owner's chosen plan and is on the roadmap; does not establish that it is built or scheduled (it is an Idea).

`docs/roadmap.md:132`: `**Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04)`. Q-423 [2] chose "a subtraction pass at the deep audit" (`questions-archive.md:12913`).

**Evidence:** `docs/roadmap.md:132`; `docs/working/questions-archive.md:12913`.

---

## Claim 19: "`scripts/` — Health checks (`health-check.sh`), which check this repo's own layout. (The self-improvement loop's scripts and its hypothesis tracking, listed here before, were retired on 2026-12-06.)"

**Location:** `guides/cross-project-setup.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the loop's scripts and hypothesis-tracking code are gone and that health-check.sh is repo-specific; does not establish that health-check.sh is the only repo-specific item in `scripts/` (build-loop.sh, dev-cycle.sh, board.sh and others are too; the line does not claim to be exhaustive).

`append_approved_hypotheses` lived in `si-functions.sh` (deleted), and `ls scripts` on the branch shows no `self-improvement.sh` or `flag-removal-candidates.sh` (paraphrased — no quote available because this is a directory listing).

**Evidence:** `guides/cross-project-setup.md:44`; branch `ls scripts`.

---

## Claim 20: "Cron / overnight runs (H5, unverified): overnight runs (cron; the self-improvement loop this caveat first named is retired) need reworking to `devcontainer exec`"

**Location:** `guides/devcontainer-setup.md:435-437`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the new parenthetical; does not establish the unchanged context clause "decision 015 lists it as a Revisit trigger" (see Goal-Alignment Out of scope).

The caveat's source is decision 015: `SI-loop/cron launch paths must be reworked to devcontainer exec or equivalent (H5 verification pending)` (`docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98`).

**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:97-98`.

---

## Claim 21: "Path-classification helpers shared with health-check." / "helpers used by hooks/log-usage.sh and scripts/health-check.sh."

**Location:** `hooks/log-usage.sh:17`; `test/scripts/skill-paths.bats:3-4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the files that source `scripts/lib/skill-paths.sh` on the branch; does not establish which functions each uses.

A third caller exists: `scripts/skill-usage-report.sh:18-19` (`# shellcheck source=lib/skill-paths.sh` / `source "$SCRIPT_DIR/lib/skill-paths.sh"`), and it calls `extract_skill_name` (line 49). The precise version adds `scripts/skill-usage-report.sh`. The omission predates the branch, but both rewritten lines restate the caller list.

**Evidence:** `scripts/skill-usage-report.sh:18-19,49`; `scripts/health-check.sh:82-83`; `hooks/log-usage.sh:18-19`.

---

## Claim 22: "Path A … and Path C (a build loop / overnight) render a static decision block and proceed without ever blocking"

**Location:** `patterns/requesting-user-input.md:93`; also `workflows/divergent-design.md:319,341,419`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that a build loop is told to take DD's Path C on an unclear tradeoff without prompting; does not establish that a build loop files the questions.md entry itself (it hands the question to the cycle).

`scripts/build-loop.sh:2374` (the build-loop brief text): `No clear winner: proceed on divergent design's Path C tentative pick, and write the question … in your research doc and in your ready marker's body, for the cycle to file.`

**Evidence:** `scripts/build-loop.sh:2374`; `skills/dev-cycle/SKILL.md:931-932`.

---

## Claim 23: "#  10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header and the `main()` call list; does not establish every external citation of check numbers.

`check_feature_integration` is gone from `main()`, and `# ── 11. Document freshness` keeps its number (shared material lines 380, 383-387).

**Evidence:** `scripts/health-check.sh:60,719-722,1106-1112`.

---

## Claim 24: "Skip .claude/ as well as .git/: the retired self-improvement loop parked nested git worktrees under .claude/worktrees/ (gitignored), and old checkouts can still hold them."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the loop put its worktrees over its history; does not establish what else lives under `.claude/` on any given checkout.

The loop never used `.claude/worktrees/`. Its worktree base was `WORKTREE_BASE=~/wt` (`0a4e42d9^:scripts/self-improvement.sh:216`), then `WORKTREE_BASE="${WORKTREE_BASE:-$REPO_DIR/.claude/wt}"` (from 0a4e42d9, 2026-07-22), then `SI_DEFAULT_WORKTREE_BASE="$REPO_DIR/.worktrees/si-wt"` (from 1e277e0c, 2026-11-20; `d077d614:scripts/self-improvement.sh:510`). The d077d614 comment itself names `.claude/worktrees/` as Claude Code's own directory: `Claude Code asks before a write under .claude/ other than its own .claude/worktrees/` (`:503-504`). The skip of `.claude/` is still right, but for a live reason the edit hides: Claude Code's agent worktrees in `.claude/worktrees/`. A reader told that the loop was the reason, and that the loop is retired, could drop a skip that is still needed. The precise version: "Claude Code parks agent worktrees under .claude/worktrees/ (and the retired loop once used .claude/wt-*)".

**Evidence:** `d077d614:scripts/self-improvement.sh:22-35,499-510`; `0a4e42d9^:scripts/self-improvement.sh:216`; `git log -G'WORKTREE_BASE=' -- scripts/self-improvement.sh`.

---

## Claim 25: "test/skills is here so generate-reports.bats's GEN=\"$TEST_TMPDIR/test/skills/generate-reports.bash\" (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors."

**Location:** `scripts/hermeticity/adapters/bash.json:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers resolution via the basename fallback and the anchor's dependence on it; does not establish that the copy run in the suite is byte-identical to the runner at test time (it is copied in `setup()`).

`test/generate-reports.bats:14` is `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`, and the suite runs it (`run bash "$GEN" demo`, `:64`). With the branch adapter, the closure lists `test/skills/generate-reports.bash  spawns: claude`. With a copy that lacks `test/skills`, it lists only `test/generate-reports.bats`, and the anchor's grep would fail. Without the loop, this is the only indirect site in the tree (Claim 14).

**Evidence:** logs `closure-gen.txt` (exit 0), `closure-gen-noskills.txt` (exit 0, anchor grep: ANCHOR_WOULD_FAIL); `scripts/hermeticity-lint:569,597`.

---

## Claim 26: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now)"

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers generate-reports.bats matching the rule; does not establish which suite first used it.

The suite has `chmod +x "$TEST_TMPDIR/bin/claude"` and `PATH="$TEST_TMPDIR/bin:$PATH"` (`test/generate-reports.bats:40-41`). With the PATH rule removed from a copied adapter, the whole-tree lint reports `test/generate-reports.bats: can spawn claude (via test/skills/generate-reports.bash)` (exit 1).

**Evidence:** log `lint-nostub.txt` (2026-12-06T20:43:25Z, exit 1).

---

## Claim 27: "which a caller (then flag-removal-candidates.sh, since retired) read as \"no removal candidates\""

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the deleted script called this report; does not re-verify the historical failure.

`d077d614:scripts/flag-removal-candidates.sh:165`: `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`. No other scripted caller remains on the branch.

**Evidence:** `d077d614:scripts/flag-removal-candidates.sh:14,165`.

---

## Claim 28: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of \"Merging replicate verdicts\" below)."

**Location:** `skills/code-review/SKILL.md:509-510`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cross-reference's target; does not establish that any program enforces it.

`#### Merging replicate verdicts (most-severe-wins)` is at line 547. Its step `3. **Record per-replicate verdicts on every merged claim, inside the standard schema.**` (line 589) holds `The header MUST carry … a bolded **Commit:** <reviewed HEAD short SHA> line` (lines 616-618).

**Evidence:** `skills/code-review/SKILL.md:547,589,616-622`.

---

## Claim 29: "These two are a contract, not decoration: a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:619-622`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that Gate 1h parsed the fields at d077d614 and that no remaining program does; does not establish any machine reader of `**Replication:**` (none exists; the "reader" is human or agent, and the only enforcement is the spec grep in `test/skills/code-review-factcheck-replication.bats:114-119`).

The deleted test case grepped `CR_REPLICATION=$(sed` / `CR_FC_COMMIT=$(sed` in the gate (shared material lines 727-733). A branch `git grep` for `Replication:` / `**Commit:**` in `scripts hooks test` finds only that bats file.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:109-120`; `git grep -nE 'Replication:\*\*|\*\*Commit:\*\*' -- scripts hooks test`.

---

## Claim 30: `test/guides-paste-check.bats` removing `guides/pr-prep-quick-ref.md` produces "FAIL test/guides-paste-check.py lists a block no guide has: guides/pr-prep-quick-ref.md (## What this does"

**Location:** `test/guides-paste-check.bats:24,194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the message on the branch's guides; does not establish the message on future guide edits.

A direct run over a copy of `guides/` with that file removed prints `FAIL test/guides-paste-check.py lists a block no guide has: guides/pr-prep-quick-ref.md (## What this does)`. The bats `grep -qF` is a prefix of it. `bats -f 'stale|lists a block' test/guides-paste-check.bats`: `ok 1 … and a stale list entry`, exit 0.

**Evidence:** logs `paste-check-direct.txt` (`TMPDIR=… timeout 300 python3 test/guides-paste-check.py <copy> --timeout 3`, cwd scratch dir, exit 1 as expected), `bats-paste.txt` (exit 0); `test/guides-paste-check.py:302`.

---

## Claim 31: "Its scripts were the tree's only INDIRECT call sites … so the retirement taught the bash adapter one more search dir, test/skills … The first anchor fails without that dir."

**Location:** `test/hermeticity-lint.bats:884-889`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the branch tree with and without `test/skills`; "only indirect sites" at d077d614 rests on Claim 14's after-removal result plus the 2026-12-03 security review, not on a run at d077d614.

See Claims 14 and 25. `bats -f anchor test/hermeticity-lint.bats` gives `ok 1 … ok 2 … ok 3`, exit 0.

**Evidence:** logs `bats-anchors.txt` (2026-12-06T20:39:37Z, exit 0), `closure-gen-noskills.txt`, `all-closures-noskills.txt`.

---

## Claim 32: "Those suites reach a real `claude` call site (asserted above) and are still clean, which is only true because their PATH-shim stubs are recognized."

**Location:** `test/hermeticity-lint.bats:913-916`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the generate-reports suites; does not establish the same for the other two spawn sites (which the same run also flags).

Removing the PATH stub rule makes the whole-tree lint flag both generate-reports suites (Claim 26's log), and the real adapter passes (Claim 14).

**Evidence:** logs `lint-nostub.txt`, `lint-bash.txt`.

---

## Claim 33: "Health check passes on the branch (fast and slow bats), and hermeticity-lint is clean."

**Location:** commit `9c392ac1` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one run of `scripts/health-check.sh` at 053c9a62 in this container; does not establish a confined (`confine-tests.sh`) run, and its fast tier excluded 2 report-dependent suites, as the health check reports.

`timeout 590 scripts/health-check.sh` (cwd the worktree, 2026-12-06T20:43:48Z to 20:49:28Z) exited 0 and printed `✓ Fast BATS suites passed (excluding 2 report-dependent suite(s) not run)`, `✓ Slow BATS suites passed` and `All checks passed.`. The fast tier ran `1..2426`. The hermeticity-lint run in Claim 14 exited 0.

**Evidence:** log `health-check.txt`; log `lint-bash.txt` (hermeticity-lint exit 0).

---

## Claim 34: "confine-tests.sh cannot run in this container (decision 017 finding 1); a host run stays to do."

**Location:** commit `9c392ac1` message body; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:142-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container; does not establish a host run's result.

`timeout 60 scripts/confine-tests.sh --probe` exits 3 and prints `This is expected inside the cc-isolated devcontainer (decision 017, finding 1)`.

**Evidence:** log `confine-probe.txt` (exit 3).

---

## Claim 35: Commit 9c392ac1's other claims: "the 20 loop-only test files", "Drop health check 10 and its bats case, the Gate 1h greps, the gate half of the replication contract case, and the deleted guide from the paste check", "Repoint the PATH-shim pointer in global-instructions/CLAUDE.md and guides/sandbox-tool-map.md, which named a deleted suite", "Decision-log row 93 supersedes decisions 005 and 020, row 57 and row 24's helper clause", "json-utils.sh deletion and the three missed pointers are beyond the 2026-12-03 tables"

**Location:** commit `9c392ac1` message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed change against the diff and the 2026-12-03 tables; does not re-verify the tables' own completeness.

The diff deletes 20 loop-only bats files (numstat `loop tests 20 4408`). It removes `check_feature_integration` and the "gate 10" bats case, the five "Gate 1h" cases in `test/cc-isolated-functions.bats`, and the gate half of the replication case. It drops the `validation-gates.md` entry from `test/guides-paste-check.py`. It changes `test/round-log-functions.bats` to `test/generate-reports.bats` in both files. The 2026-12-03 Edit table has no row for global CLAUDE.md or sandbox-tool-map (the three hits: 1 + 2) and no json-utils row (paraphrased — no quote available because this compares the shared diff with the 2026-12-03 tables across many hunks).

**Evidence:** shared material lines 4-37, 148-160, 209-228, 301-388, 475-525, 551-560, 638-657, 697-734; `docs/working/research-2026-12-03-retire-self-improvement-research.md:115-165`.

---

## Claim 36: "The trigger that selects Path C over Path B is the same multi-round context that gates the step-5 `## Hypothesis: this round's claim` section."

**Location:** `workflows/divergent-design.md:346`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency of this sentence with the same section's definition of Path C and its rewritten examples; does not establish runtime behavior of any loop.

The branch now defines Path C as `tradeoff unclear, no human present (a build loop / any non-interactive overnight run)` (`:341`), and the build-loop brief sends build loops to Path C (`scripts/build-loop.sh:2374`). The multi-round context is defined as `a multi-round generation/picker context, such as the retired self-improvement loop` (`:445`), and a build loop is not one. Before the edit the sentence read `the same multi-round / SI-loop context`, and the SI loop was both multi-round and non-interactive. Removing "SI-loop" leaves the sentence naming a context that no live run has as Path C's trigger. That contradicts lines 319 and 341: a reader would take Path C as unavailable to a build loop and might prompt. The precise version: "The trigger that selects Path C over Path B is that no human is present; the multi-round context only adds the step-5 round claim."

**Evidence:** `workflows/divergent-design.md:319,341,344,346,445`; `d077d614:workflows/divergent-design.md:346`; `scripts/build-loop.sh:2374`.

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`.shellcheckrc:9-10`): the docs/reviews probes' paths have not moved. They resolve from the probe's own dir and fail only because shellcheck resolves from the cwd, the same cause as cc-push. Only `q058-648124c/esc.sh` (a runtime `$W/fns.sh`) stays unresolvable.
- **Claim 9** (`docs/thoughts/code-review-evaluation-state.md:385`): the rubric-selection bug was fixed on 2026-07-30 (a9fa0ba6, `select_run_rubric`). It did not survive until the removal.
- **Claim 11** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:26`): the bats files did not grow (still 4408 lines). 10,764 = 10,627 − 146 (kept checklist) + 266 (q125 docs script) + 17 (json-utils).
- **Claim 24** (`scripts/health-check.sh:482-484`): the loop never used `.claude/worktrees/`; it used ~/wt, then `.claude/wt-*`, then `.worktrees/si-wt`. `.claude/worktrees/` is Claude Code's own agent worktree dir, which is the live reason for the skip.
- **Claim 36** (`workflows/divergent-design.md:346`): with "SI-loop" removed, this line names the multi-round context as Path C's trigger, which contradicts Path C's "no human present (a build loop …)". Say instead that no human is present.

### Stale
- none

### Mostly Accurate
- **Claim 5** (`CLAUDE.md:10`): the access ladder has no rung for generate-reports' Bash deny-record runner (Bash offered, denied by `--disallowedTools`) or its Agent runner.
- **Claim 6** (`CLAUDE.md:10`): generate-reports' stream-json mode checks `is_error` only, not `subtype`, and also fails on the exit code. Log row 37 names `num_turns`, not `subtype`.
- **Claim 7** (`docs/decisions/log.md:116`): "Q-350 R4 [1]" means "keep risk R4". The retire request is Q-350's separate "Plus:" item.
- **Claim 21** (`hooks/log-usage.sh:17`, `test/scripts/skill-paths.bats:3-4`): `scripts/skill-usage-report.sh` also sources skill-paths.sh and is not listed.

### Unverifiable
- none

Hallucination-log candidate (not appended: the preamble forbids edits to tracked files other than this report): Claim 11's "the bats files' growth since 2026-12-03" is the class "a specific measured value [here, an explanation of one] asserted against an artifact set that does not contain it".

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md, structured per the code-fact-check skill, header carrying `**Commit:** <HEAD short sha>` and `**Replication:** k=1 (loop pass, decision 031)`, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: `guides/devcontainer-setup.md:438`'s unchanged clause "decision 015 lists it as a Revisit trigger": the H5 rework is in 015's Consequences (`:97-98`), not its Revisit triggers section. It predates the branch. `test/hermeticity-lint.bats:466`'s present-tense "self-improvement.sh, the incident file, uses it" is left alone by the research doc as history.
- Escalate: nothing
