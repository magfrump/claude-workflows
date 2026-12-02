# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output`)
**Scope:** full branch `git diff main...HEAD` (merge base 11057df9), excluding the pass-1/pass-2 review artifacts under `docs/reviews/`, plus the four commit messages of `git log main..HEAD`
**Checked:** 2026-12-01
Commit: d8faba25
**Replication:** k=3
**Total claims checked:** 27
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo): `L=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-size-cap-excludes-generated-output/pass3/r1/`. Commands ran with cwd = the worktree root unless a claim says `$L`. Timestamps are UTC (`date -u`) written as the first line of each log. Bats 1.8.2.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim here matches a logged pattern.

---

## Claim 1: "The owner's answer to Q-376 line B1 (2026-11-25, the archived entry that asked about 28 roadmap Ideas at once): \"I'd lean toward reports not counting toward cap size\""

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, date and the 28-Idea count against the archived entry; does not establish how the entry's one-line summary "B1 no" should be read.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:10973`: `- **Recorded 2026-11-25** (owner, in session): "B1: I'd lean toward reports not counting toward cap size. ...`; `:10921`: `Twenty-eight roadmap Ideas need a word from you before a build loop may touch them.`; `:10918` `**Opened:** 2026-11-25`.

**Evidence:** `docs/working/questions-archive.md:10917-10921`, `docs/working/questions-archive.md:10973`

---

## Claim 2: "Every first-parent merge to main since 2026-11-10 counted with step 1a's old command, those past 800" and the table's old/new counts

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the six rows are exactly the first-parent merges of 11057df9 since 2026-11-10 whose old count exceeds 800, and every old/new figure; does not establish the per-row "Where the lines are" wording beyond Claim 3.
**Legibility-target:** for-orchestrator-synthesis

Command (cwd worktree, 2026-12-02T07:53:08Z, exit 0): for each `m` in `git log --first-parent --merges --since=2026-11-10 --format=%h 11057df9`, the old pathspec `':(top)' ':(top,exclude)docs/'` and the new four-pathspec list over `"$m^1...$m^2"`, printing rows with old > 800. Output, verbatim: `19650997 old=10865 new=0`, `7df8055c old=928 new=928`, `58efb632 old=5284 new=246`, `4f1e4150 old=16087 new=0`, `eddcaf16 old=11630 new=0`, `358c2332 old=4092 new=0` — the same six merges and twelve figures as the table. A per-top-directory breakdown confirms rows 1-4 are entirely `runs/review-arms/q377-2026-11-25/`, `test/skills/*/output/`, `runs/review-arms/a8-2026-11-20/`, `runs/review-arms/a8-2026-11-19/`.

**Evidence:** `$L/research-table.out`, `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:15-22`

---

## Claim 3: "| 58efb632 | fix/report-findings-f8-f12 | 5284 | mostly `test/skills/*/output/`, plus runner and bats changes | 246 |"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:21`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the composition of 58efb632's 246 remaining lines; does not affect the row's counts (Claim 2).
**Legibility-target:** for-author

5,038 of the 5,284 lines are under `test/skills/*/output/`. The other 246 (`git diff --numstat 58efb632^1...58efb632^2 -- ':(top)' ':(top,exclude)docs/' ':(exclude,glob)test/skills/*/output/**'`) are in bats files, `test/skills/eval-helpers.bash` (`34 1`), five `expected-verdicts.bash` files, three `eval-criteria.md` files and three fixtures (`19 1 test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`). No runner is touched: `test/skills/generate-reports.bash` and `*/runner.bash` do not appear (paraphrased — no quote available because the claim covers absence of files in a 16-line numstat list; the list is in the command output above). Precise version: "plus eval-helper, bats, expected-verdict, criteria and fixture changes".

**Evidence:** `$L/research-table.out`, `test/skills/eval-helpers.bash`

---

## Claim 4: "The board split, the one real code unit past 800, still counts in full, so the change does not hide the case decision-log row 62's revisit trigger watches."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 7df8055c's count under both commands and row 62's trigger subject; does not establish whether future code units under `runs/` would be hidden (the research doc names that residual on line 41).
**Legibility-target:** for-orchestrator-synthesis

`7df8055c old=928 new=928` (Claim 2's run). Row 62 (`docs/decisions/log.md:85`): `revisit if two or more units need a waiver past the in-loop ~800 re-check within any 14 days`.

**Evidence:** `$L/research-table.out`, `docs/decisions/log.md:85`

---

## Claim 5: "`test/skills/*/output/` holds only `.report.md`, `.stamp` and `.transcript.jsonl` files (179 + 179 + 14 tracked), all written by the skill-eval runners."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files at HEAD and the writer; does not cover untracked `.failed` markers the runner may leave.
**Legibility-target:** for-orchestrator-synthesis

`git ls-files 'test/skills/*/output/**'` by suffix: `179 report.md`, `179 stamp`, `14 transcript.jsonl`, no other; no tracked `output/` path exists anywhere else in the tree outside `test/skills/<one>/output/<file>`. Writer: `test/skills/generate-reports.bash:108` `OUTPUT_DIR="$SCRIPT_DIR/${SKILL}/output"`, `:178` `.report.md`, `:179` `.transcript.jsonl`, `:192` `.stamp`.

**Evidence:** `test/skills/generate-reports.bash:10-17`, `test/skills/generate-reports.bash:108`, `test/skills/generate-reports.bash:178-192`

---

## Claim 6: "`runs/` holds review-arm and cross-model run data (md, txt, json, log, jsonl, out; about 780 files). It also holds code: harness scripts and shims (sh, py; about 860 lines) and corpus and probe files (ts, mjs, js, tsx; about 730 lines), about 1,590 lines in all."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file and line counts at HEAD; does not count the 10 `.html`, `.start` and extensionless files (811 tracked in all), which the list does not name but which are also run data.
**Legibility-target:** for-orchestrator-synthesis

Counts: md 374 + txt 121 + json 118 + log 102 + jsonl 47 + out 15 = 777. Lines: `*.sh 542`, `*.py 315` (857); `*.ts 403`, `*.mjs 274`, `*.js 22`, `*.tsx 34` (733); total 1,590. Top dirs: `runs/review-arms` (779), `runs/cross-model` (23), `runs/dd-cross-model-2026-07-30` (9).

**Evidence:** command output in this session (`git ls-files runs | sed … | uniq -c`; `git ls-files -z "runs/**/$g" | xargs -0 cat | wc -l`), `runs/`

---

## Claim 7: Design table — Option A "H1-safe, since a list in the doc is read, not set by the unit"; Option C "H1: attributes in a checkout the unit can write become the gate's logic, and a unit can mark itself out of the cap"; "S1 keeps a hostile author out of scope"; "one source of truth in step 1a (S3)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:37-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that each cited constraint says what the table attributes to it; does not establish Option A's H1 claim for a unit that edits `workflows/pr-prep.md` itself (as this one does) — the installed copy (`devcontainer-config/install.sh:146`, `CLAUDE_HOME_SRC=(… workflows …)`) only changes at the next install, which is the reading under which "read, not set by the unit" holds.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:3`: H1 `what an agent session writes, including git config, hooks and attributes in a checkout it can write, is input to those checks, not a source of their logic`. `:15`: S1 `Gates defend against honest slips by a same-uid loop, not a deliberately hostile one`. `:17`: S3 `one source of truth per rule or grammar, never restated`.

**Evidence:** `docs/constraints.md:3`, `docs/constraints.md:15`, `docs/constraints.md:17`, `devcontainer-config/install.sh:146`

---

## Claim 8: "Mutation-checked: removing either exclusion fails case 2, dropping the `glob` magic or widening `*` to `**` fails case 3, removing the sentence fails case 1." / "Glob: … so `*` stays inside one directory level; case 3 checks that an `output/` elsewhere, or two levels below `test/skills/`, still counts."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named mutation against HEAD's suite; does not establish that dropping `:(top)` is caught (it is not — the suite runs only from the repo root; Claim 20 checks cwd-independence separately).
**Legibility-target:** for-orchestrator-synthesis

Command (cwd `$L`, 2026-12-02T07:52:08Z): copy `workflows/pr-prep.md` with one edit to `$L/m-<name>/`, then `WORKFLOW_DIR=$L/m-<name> timeout 120 bats test/pr-prep-size-gate.bats` from the worktree. Results: `no-runs exit=1` (not ok 2), `no-output exit=1` (not ok 2), `no-docs exit=1` (not ok 2), `no-glob exit=1` (not ok 3), `starstar exit=1` (not ok 3), `no-sentence exit=1` (not ok 1), `no-runs-name exit=1` (not ok 1), `no-top exit=0` (all ok). Unmutated control: `$L/bats-run.out` 3/3 ok, exit 0.

**Evidence:** `$L/mutations.out`, `$L/m-*.out`, `$L/bats-run.out`, `test/pr-prep-size-gate.bats:42-75`

---

## Claim 9a: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded value against the grep the doc itself names and against RPI's recording rule; does not establish that any failure pattern bears on the change (Claim 9b: none does). Low practical stakes: `scripts/build-loop.sh:1624` checks only that the line has a value.
**Legibility-target:** for-author

The grep the doc names returns one line: `210:- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree …`. RPI's rule (`workflows/research-plan-implement.md:139`): the value is `either a comma-separated list of FP-NNN IDs that the grep returned … or the exact phrase no matches found … when the grep was empty`. The grep was not empty, so the recording line should read e.g. `Failure-pattern grep: FP-068 (unrelated; see below)`. The next sentence of the doc discloses the hit, so a full reader is not misled; an audit grep over the recording line is.

**Evidence:** `docs/failure-patterns.md:210`, `workflows/research-plan-implement.md:136-141`

---

## Claim 9b: "its one hit, FP-068 (gate artifacts deleted with a worktree), matches only the word \"generated\" and is unrelated"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named grep at HEAD and at 11057df9 (1 match each); does not establish that no failure pattern concerns size counts under other wording.
**Legibility-target:** for-orchestrator-synthesis

`210:- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree cause:artifact-lifecycle fix:reorder ref:6b7b2eb`.

**Evidence:** `docs/failure-patterns.md:210`

---

## Claim 10: "`skills/dev-cycle/SKILL.md` was not edited (an In flight branch changes it). It does not quote the size cap …; its \"outside `docs/`\" lines are the release question's path list (around 286) and the review-record gate's path classes (899-902)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's grep and the cited lines at HEAD and the In flight entry at 11057df9; does not establish what the in-flight branch itself changes.
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'size cap|400|800 |step 1a' skills/dev-cycle/SKILL.md` hits only `:1242` `1800 s fallback wakeup` and `:1248` `1200-1800 s` (timer values). `:286` `every path changed from C to M outside \`docs/\``; `:899-902` the `none` gate wording. Roadmap at 11057df9, In flight: `- **No bundled owner entries: one decision per entry …` naming `skills/dev-cycle/SKILL.md`.

**Evidence:** `skills/dev-cycle/SKILL.md:286`, `skills/dev-cycle/SKILL.md:899-902`, `docs/roadmap.md` (at 11057df9, In flight section)

---

## Claim 11: "Decision-log row 62 still says the cap is \"counted outside `docs/`\"" / "The roadmap Idea's second half … stays open."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:75-76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 62's text and that the branch leaves `docs/roadmap.md` and `docs/decisions/` unchanged; does not decide whether row 62 should be amended.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:85`: `hard size cap of ~400 changed code lines, counted outside \`docs/\``. `git diff --stat main...HEAD` lists neither `docs/roadmap.md` nor `docs/decisions/log.md`; `docs/roadmap.md:298` still reads `…and record the in-loop size re-check.`

**Evidence:** `docs/decisions/log.md:85`, `docs/roadmap.md:298`

---

## Claim 12: The other cap quotes point at step 1a's count and do not restate the path list

**Location:** `guides/completion-signals.md:82`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every non-record quote of the ~400/~800 unit cap found by `rg` over the tree outside `docs/`, `runs/`, `archive/` and report output (`guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11,53`, `skills/code-review/references/chat-synthesis.md:128,141`, `workflows/review-fix-loop.md:57,61-63`, `workflows/pr-prep.md:155,247,290,470`); does not cover `docs/decisions/log.md:85` (Claim 11) or `scripts/canon-instance.py:88-90`, whose "outside docs/" is a different, 500-line canon limit.
**Legibility-target:** for-orchestrator-synthesis

`guides/completion-signals.md:82` `(≤ 400 changed code lines, counted as step 1a counts them)` / `(≤ 800 changed code lines by step 1a's count …)`; `guides/pr-prep-quick-ref.md:11` `(count with pr-prep step 1a's command, which names what it leaves out)`; `skills/code-review/references/chat-synthesis.md:128` `(changed lines outside the paths that step leaves out)`, `:141-142` `(>400 changed lines, counted with that step's command)`; `workflows/review-fix-loop.md:61` `Re-run step 1a's command`. None names `runs/` or `test/skills/*/output/`. No script, hook or test computes the cap count: `rg numstat` outside records hits only `workflows/pr-prep.md:91,138`, the new test, `scripts/canon-instance.py:73` and two board.bats asserts.

**Evidence:** `guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11`, `guides/pr-prep-quick-ref.md:53`, `skills/code-review/references/chat-synthesis.md:128`, `skills/code-review/references/chat-synthesis.md:141-142`, `workflows/review-fix-loop.md:61`

---

## Claim 13: "Pins pr-prep step 1a's size gate: the sentence … and the command's pathspec …. The command is read from workflows/pr-prep.md and run against a scratch repo, so removing an exclusion from the doc fails here"

**Location:** `test/pr-prep-size-gate.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three mutations of exclusions and the sentence (Claim 8); does not establish that the `:(top)` cwd-independence is pinned (it is not).
**Legibility-target:** for-orchestrator-synthesis

`test/pr-prep-size-gate.bats:18` `COUNT_CMD=$(grep -F 'git diff --numstat "$BASE"...HEAD' "$PR_PREP")`, run at `:38-39`. Mutation results in Claim 8.

**Evidence:** `$L/mutations.out`, `test/pr-prep-size-gate.bats:11-40`

---

## Claim 14: "pin_hermetic_git   # keeps the caller's git env, config, ignores and hooks out of the scratch repo" (and the two loaded helpers do what that says)

**Location:** `test/pr-prep-size-gate.bats:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git env vars, global/system config, XDG ignore and attributes, template hooks and a config-set hooksPath, plus the locale pin; does not cover `GIT_EXTERNAL_DIFF`, which the helper deliberately leaves set (`test/hooks/hermetic-git.bash:26`), or `.gitattributes` inside the scratch repo.
**Legibility-target:** for-orchestrator-synthesis

`test/hooks/hermetic-git.bash:39-41`: `unset $(git rev-parse --local-env-vars)`; `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1`; `export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"`. `test/lib/hermetic-env.bash:27-41` pins `LC_ALL`/`LANG` to an installed locale or `C`. Executed (cwd worktree, 2026-12-02T07:54:11Z): control — the hostile XDG ignore (`*.sh`, `*.md`) makes plain `git add a.sh` fail (`add exit=1`); then the suite under `XDG_CONFIG_HOME` (ignore + `-diff` attributes), `GIT_TEMPLATE_DIR` (pre-commit `exit 1`), `GIT_CONFIG_GLOBAL` (hooksPath to that hook) and `GIT_DIR` set to another repo: `ok 1`, `ok 2`, `ok 3`, `exit=0`.

**Evidence:** `$L/hostile.out`, `test/hooks/hermetic-git.bash:35-42`, `test/lib/hermetic-env.bash:27-41`

---

## Claim 15: Test comments — "the only `git diff --numstat \"$BASE\"...HEAD` in the doc"; "bats gives each test its own empty BATS_TEST_TMPDIR, removed afterwards"; "Run the doc's line as a script file (not spliced into a `bash -c` string), from inside the scratch repo, with $BASE set as step 1a sets it"

**Location:** `test/pr-prep-size-gate.bats:17`, `test/pr-prep-size-gate.bats:21`, `test/pr-prep-size-gate.bats:36-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's one match (line 138 uses `main...HEAD`), `run_count`'s body and bats 1.8.2's per-test tmpdir; does not cover a run with `--no-tempdir-cleanup`.
**Legibility-target:** for-orchestrator-synthesis

`rg numstat workflows/pr-prep.md` → `:91` (the step 1a line) and `:138` `git diff --numstat main...HEAD`. `:38-39` `printf '%s\n' "$COUNT_CMD" > "$BATS_TEST_TMPDIR/count.sh"` / `(cd "$REPO" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")`; step 1a sets `BASE=main` (`workflows/pr-prep.md:89`).

**Evidence:** `workflows/pr-prep.md:89-91`, `workflows/pr-prep.md:138`, `test/pr-prep-size-gate.bats:35-40`

---

## Claim 16: Expected counts `12` (case 2) and `16` (case 3)

**Location:** `test/pr-prep-size-gate.bats:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both asserted totals; the same values hold under any cwd (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

Case 2 counted files: `lines 7 scripts/tool.sh`, `lines 5 test/skills/foo/runner.bash` = 12 (`:53-54`); excluded: docs 100, runs 200 + 50, output 300 + 40. Case 3 (`:68-70`): 9 + 4 + 3 = 16. Suite passes, exit 0 (2026-12-02T07:52:01Z).

**Evidence:** `$L/bats-run.out`, `test/pr-prep-size-gate.bats:51-75`

---

## Claim 17: "a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that neither directory is installed, and that no script, hook or test runs code from either (they are only read as data); does not establish that the eval suites' grading of `output/` reports is not "shipping" in a broader sense.
**Legibility-target:** for-orchestrator-synthesis

Installer: `devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`, `:121` `PAYLOAD=(devcontainer.json … egress claude-home)` — neither `runs/` nor `test/`. `rg 'runs/[^ "]*\.(sh|py|mjs|js|ts|tsx)\b'` over scripts, hooks, test, skills, workflows, guides, patterns, global-instructions, devcontainer-config hits only the new test's fixture name; references to `runs/` elsewhere read `.md`/transcripts (`test/lever-measurement-drift.bats:18`, `test/skills/mode1-equiv.bats:475`). Output reports are read by eval suites (`test/skills/generate-reports.bash:18-19` `the suites read every one`), which is the record of an eval run.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `test/lever-measurement-drift.bats:18`, `test/skills/mode1-equiv.bats:475`

---

## Claim 18: "`test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 5; does not cover untracked `.failed` markers.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/generate-reports.bash:11-17` lists `<fixture>.report.md`, `<fixture>.stamp`, `<fixture>.transcript.jsonl` under `test/skills/<skill>/output/`.

**Evidence:** `test/skills/generate-reports.bash:10-17`

---

## Claim 19: "`runs/` (review-arm and cross-model run data, with the run scripts, probes and corpus fixtures of those runs, which review still reads but the count leaves out)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the top-level layout and the code files listed by `git ls-files`; does not establish that every `.ts` file is a "fixture" rather than an evidence copy of scratch test source (`r1-scratch-…-test-source.ts`), a distinction the sentence does not need.
**Legibility-target:** for-orchestrator-synthesis

Top dirs: `runs/review-arms` 779, `runs/cross-model` 23, `runs/dd-cross-model-2026-07-30` 9. Code: `run-host.sh`/`run-live.sh`/`run-cubic.sh` (run scripts), `shims/*/__init__.py`, `tools/fc_index.py`/`fc_merge.py`, `probe-*.mjs`, `*-probe.mjs`, evidence `.ts`/`.js`/`.tsx` (paraphrased — no quote available because the claim is about directory layout; the list is the `git ls-files` output above).

**Evidence:** `runs/review-arms/e5-cc-builtin/run-host.sh`, `runs/review-arms/a8-2026-11-20/corpus/stage25-logs/probe-s3-notfound.mjs`, `runs/review-arms/q377-2026-11-25/skill-pass/tools/fc_merge.py`

---

## Claim 20: "':(top)' anchors every pathspec at the repository root, so the count is the same from any directory." / pathspec leaves out exactly root `docs/`, root `runs/` and `test/skills/<one dir>/output/**`

**Location:** `workflows/pr-prep.md:90-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six cwds and near-miss paths (nested `docs/`, nested `runs/`, `docsx/`, `runsx/`, `test/skills/output/`, two-level `test/skills/a/b/output/`, `outputs/`, a `test/skills/s/output` under another prefix) and deep files under an excluded output dir; does not cover a scratch repo with its own `.gitattributes` (`-diff` zeroes a count — the Won't-Fix in the rubric).
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:91`: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk …`. Command `timeout 60 bash cwd-probe.sh` (cwd `$L`, 2026-12-02T07:52:26Z, exit 0), running the doc's own line: expected 255; `.: 255`, `docs: 255`, `runs/x: 255`, `test/skills/s/output: 255`, `skills/foo/docs: 255`, `scripts/runs: 255`. Excluded 4×1000 lines (`docs/a.md`, `runs/x/y.sh`, `test/skills/s/output/r.report.md`, `test/skills/s/output/deep/z.jsonl`); all eight near-miss paths counted.

**Evidence:** `$L/cwd-probe.sh`, `$L/cwd-probe.out`, `workflows/pr-prep.md:88-92`

---

## Claim 21: "The unit is at most 400 changed code lines (counted with step 1a's command against its base, which leaves out the paths step 1a names)"

**Location:** `workflows/pr-prep.md:155`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 1a; does not re-verify the waiver clauses (unchanged).
**Legibility-target:** for-orchestrator-synthesis

Step 1a names the three paths (`workflows/pr-prep.md:86` `The command's pathspec leaves out all three:`) and the command at `:91` excludes them; `:155` restates no list.

**Evidence:** `workflows/pr-prep.md:86`, `workflows/pr-prep.md:91`, `workflows/pr-prep.md:155`

---

## Claim 22: Commit a1d52f7a: "names the directories that hold only such output (test/skills/*/output/ and runs/)"

**Location:** commit `a1d52f7a` message body
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's description of `runs/`; superseded by dcbac065, which changed step 1a's wording; the commit message itself cannot change.
**Legibility-target:** for-orchestrator-synthesis

`runs/` also holds about 1,590 lines of run scripts, shims, probes and corpus code (Claim 6), so "only such output" holds only if those count as run data. dcbac065's body says so: `says runs/ also holds harness scripts and corpus fixtures that review reads but the count leaves out`. Precise version: "names the directories that hold such output and the run code that produced it".

**Evidence:** `git log -1 a1d52f7a`, `git log -1 dcbac065`

---

## Claim 23: Commit a1d52f7a: "Size: 0 code lines against main before this commit's own lines (data-only check of past units in the research doc)"

**Location:** commit `a1d52f7a` message body
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the step 1a count at a1d52f7a and its parent; does not change the gate result (both far under 400).
**Legibility-target:** for-orchestrator-synthesis

Running a1d52f7a's own step 1a line with `BASE=main` (merge base 11057df9): `a1d52f7a … count=86 parent_count=0` (2026-12-02T07:53:44Z). The literal "0 … before this commit's own lines" is true of the parent, but the unit's step 1a count at this commit — what `workflows/review-fix-loop.md:61` asks a `Size:` line to record (`Size: <count> code lines against <BASE>`) — is 86. The parenthetical points to past units, not this one. Same finding as pass 1 Claim 25; a commit message cannot be amended without a history rewrite.

**Evidence:** `$L/size-lines.out`, `workflows/review-fix-loop.md:61`

---

## Claim 24: Commit a1d52f7a: "its command's pathspec excludes them. The other places that restated \"outside docs/\" point at step 1a. New test/pr-prep-size-gate.bats runs the doc's own count line against a scratch repo."

**Location:** commit `a1d52f7a` message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff 11057df9..a1d52f7a for the four quoting files and the test; does not cover that commit's chat-synthesis rule-2 parenthetical ("so review artifacts and generated output don't count"), a partial list removed by dcbac065.
**Legibility-target:** for-orchestrator-synthesis

`git diff 11057df9 a1d52f7a` replaces "outside `docs/`" in `guides/completion-signals.md`, `guides/pr-prep-quick-ref.md`, `skills/code-review/references/chat-synthesis.md` and `workflows/pr-prep.md:155` with pointers at step 1a, and adds the four-pathspec command and the test (68 lines).

**Evidence:** `git diff 11057df9 a1d52f7a`, `$L/size-lines.out`

---

## Claim 25: Commit dcbac065 body (rule stated; runs/ code named; chat-synthesis without a partial list; test shields git, pins locale, overridable WORKFLOW_DIR, one-level `*` pin) and "Size: 96 code lines against main (step 1a's command)"

**Location:** commit `dcbac065` message body
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each body statement against `git diff a1d52f7a dcbac065` and the Size count with dcbac065's own step 1a line; does not re-check "Research doc figures corrected" beyond Claims 2 and 6 at HEAD.
**Legibility-target:** for-orchestrator-synthesis

`dcbac065 … count=96`. The diff adds `pin_hermetic_locale`, `unset $(git rev-parse --local-env-vars)`, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, `WORKFLOW_DIR="${WORKFLOW_DIR:-…}"`, the `test/skills/a/b/output/x.md` line, and removes `, so review artifacts and generated output don't count` from chat-synthesis.

**Evidence:** `$L/size-lines.out`, `git diff a1d52f7a dcbac065`

---

## Claim 26: Commit a0d39980 body ("the caller's XDG ignore and attributes files and template hooks no longer reach the scratch repo") and "Size: 93 code lines against main (step 1a's command)"

**Location:** commit `a0d39980` message body
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the isolation claim (Claim 14's hostile-env run) and the Size count; d8faba25 has no `Size:` line and its count is unchanged (93), so nothing there to check.
**Legibility-target:** for-orchestrator-synthesis

`a0d39980 … count=93`, `d8faba25 … count=93`. Hostile XDG ignore/attributes, template hook and hooksPath config: suite 3/3 ok (`$L/hostile.out`).

**Evidence:** `$L/size-lines.out`, `$L/hostile.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9a** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51`): the recording line says `no matches found`, but the named grep returns FP-068; RPI's rule reserves that phrase for an empty grep. Fix: `Failure-pattern grep: FP-068 (unrelated; see below)`. Low stakes (the gate checks only for a value; the next sentence discloses the hit).

### Stale
- none

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:21`): 58efb632's 246 remaining lines touch no runner; they are eval-helper, bats, expected-verdict, criteria and fixture changes.
- **Claim 22** (commit a1d52f7a): "directories that hold only such output" — `runs/` also holds ~1,590 lines of run code; corrected in step 1a by dcbac065.
- **Claim 23** (commit a1d52f7a `Size:` line): records the parent's 0, not the unit's step 1a count at that commit, 86 (already found in pass 1; commit messages are immutable).

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r1.md, structured per the code-fact-check skill.
- Answered: yes — all six claim groups checked; pathspec, cwd independence, mutations, hostile git env, research figures and every `Size:` line executed in scratch repos with controls.
- Out of scope: review artifacts under docs/reviews/ (records of passes 1-2); decision-log row 62 wording (deferred to the dev cycle); hallucination-pattern log not appended (Claim 9a is a misrecorded value, not a fabricated symbol).
- Escalate: nothing blocking; Claim 9a is a one-line research-doc fix; Claims 22-23 sit in immutable commit messages.
- Decisions I made: judged the `Failure-pattern grep:` value against RPI's literal recording rule (Incorrect) rather than the doc's evident intent (no relevant pattern), since the line exists as an audit handle.
