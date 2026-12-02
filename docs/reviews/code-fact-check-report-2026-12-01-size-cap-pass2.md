# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output`)
**Scope:** iteration 1's fix commit, `git diff a1d52f7a..HEAD` (dcbac065), excluding the pass-1 review artifacts under `docs/reviews/`, plus dcbac065's commit message
**Checked:** 2026-12-01
Commit: dcbac065
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 12
**Summary:** 11 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo): `L=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-size-cap-excludes-generated-output/pass2/fc/logs/`. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output` unless a claim names the scratch dir `$S=…/pass2/fc`. Timestamps are UTC from `date -u` at run start.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim here matches a logged pattern.

---

## Claim 1: "`runs/` holds … code: harness scripts and shims (sh, py; about 860 lines) and corpus and probe files (ts, mjs, js, tsx; about 730 lines), about 1,590 lines in all"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the tracked line counts of every `.sh/.py/.ts/.mjs/.js/.tsx` file under `runs/` at HEAD and the "about 780 files" data-file count; does not establish that the extension list is exhaustive (5 `.html`, 2 `.start` and 3 extensionless probe logs are tracked there and are not named).

Command: `for e in sh py ts mjs js tsx; do printf "%s " $e; git ls-files "runs/**.$e" | xargs -r cat | wc -l; done` (2026-12-02T07:43Z, exit 0) printed `sh 542`, `py 315`, `ts 403`, `mjs 274`, `js 22`, `tsx 34`: sh+py = 857 (about 860), ts+mjs+js+tsx = 733 (about 730), total 1,590 (`xargs wc -l` total line `1590 total`). Data files by extension: md 374, txt 121, json 118, log 102, jsonl 47, out 15 = 777 (about 780).

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`; command output above (re-run with `git ls-files 'runs/**.sh' … | xargs wc -l`, printed in session; counts reproducible from the tree at dcbac065)

---

## Claim 2: "run harness scripts and corpus code under `runs/` (about 1,590 lines today) do not count toward the cap. They are still reviewed"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:41`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figure (same as Claim 1) and that no review-scoping command in `skills/`, `workflows/`, `scripts/`, `hooks/`, `guides/` excludes `runs/` except the size count; does not establish that every reviewer reads every `runs/` file in practice.

A grep for `exclude)runs|:!runs|exclude.*runs/` over those trees finds only the count line `workflows/pr-prep.md:91` and `scripts/archive-working-docs.sh:110` (`':!docs/reviews/**' ':!runs/**' ':!archive/**'`, an archiving listing, not review scope) (paraphrased — no quote available because the claim covers absence of exclusions elsewhere: no other matching grep results).

**Evidence:** `workflows/pr-prep.md:91`, `scripts/archive-working-docs.sh:110`

---

## Claim 3: "Mutation-checked: removing either exclusion fails case 2, dropping the `glob` magic or widening `*` to `**` fails case 3, removing the sentence fails case 1."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four mutations run (runs/ exclusion dropped, `glob` magic dropped, `*`→`**`, sentence reworded) each failing exactly its named case, and the unmodified doc passing; the `docs/` exclusion mutation was checked statically only (case 2 writes 100 lines under `docs/working/`, so dropping it yields 112 ≠ 12).

Each mutation was a single-occurrence Python replace on a copy of `workflows/pr-prep.md` in `$S/mut/<name>/`, run with `WORKFLOW_DIR=$S/mut/<name> timeout 120 bats test/pr-prep-size-gate.bats` (2026-12-02T07:43:56–57Z):
- `unmodified`: exit 0, ok 1–3.
- `glob-dropped` (`':(top,exclude)test/skills/*/output/**'`): exit 1, `not ok 3` — `` `[ "$output" = "16" ]' failed ``.
- `star-widened` (`test/skills/**/output/**`): exit 1, `not ok 3`, same assertion.
- `runs-dropped`: exit 1, `not ok 2` — `` `[ "$output" = "12" ]' failed ``.
- `sentence-dropped`: exit 1, `not ok 1` at line 47.

**Evidence:** `test/pr-prep-size-gate.bats:45-78`; `$L/mut-unmodified.txt`, `$L/mut-glob-dropped.txt`, `$L/mut-star-widened.txt`, `$L/mut-runs-dropped.txt`, `$L/mut-sentence-dropped.txt`

---

## Claim 4: "Glob: … so `*` stays inside one directory level; case 3 checks that an `output/` elsewhere, or two levels below `test/skills/`, still counts."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git's `glob` pathspec `*` not crossing `/` for `test/skills/a/b/output/x.md` and case 3's three paths; does not establish behavior for paths with `**` patterns elsewhere in the tree.

Case 3 adds `lines 3 test/skills/a/b/output/x.md   # two levels down: the glob's * is one level` (`test/pr-prep-size-gate.bats:73`) and expects `16` (`:77`) = 9 + 4 + 3; it passes unmodified and fails under both glob mutations (Claim 3 runs).

**Evidence:** `test/pr-prep-size-gate.bats:69-78`; `$L/mut-unmodified.txt`, `$L/mut-glob-dropped.txt`, `$L/mut-star-widened.txt`

---

## Claim 5: "its 'outside `docs/`' lines are the release question's path list (around 286) and the review-record gate's path classes (899-902)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `outside \`docs/\`` occurrence in `skills/dev-cycle/SKILL.md` at this branch's HEAD (lines 286, 899, 900, 902); does not re-check the doc's separate claim that the skill quotes no size cap.

`rg -n 'outside \`docs/\`'` returns exactly lines 286, 899, 900, 902. Line 286 sits in the release-question list: `` for whoever wants the full list; every path changed from C to M outside `docs/` on one `` (`skills/dev-cycle/SKILL.md:286`, inside the C..M "THE LOG" paragraph from :280). Lines 899–902 are the review-record gate's `none`/`unread` wording: `` outside `docs/`: "no review record is committed that the gate could read, for a change to `` (`:899`).

**Evidence:** `skills/dev-cycle/SKILL.md:280-290`, `skills/dev-cycle/SKILL.md:895-905`

---

## Claim 6: "split PR — … the unit is over the size gate in `workflows/pr-prep.md` step 1a (>400 changed lines, counted with that step's command), the user has not waived the cap"

**Location:** `skills/code-review/references/chat-synthesis.md:141-143`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the rule now only points at step 1a and that step 1a's cap is ">~400" fired "above 400"; does not establish anything about the rest of the ladder.

Step 1a: `` **a. Size gate (hard cap: ~400 code lines per review unit).** `` (`workflows/pr-prep.md:86`) and `The gate fires above 400` (`workflows/pr-prep.md:96`). The restated partial list ("so review artifacts and generated output don't count") is gone.

**Evidence:** `skills/code-review/references/chat-synthesis.md:140-149`, `workflows/pr-prep.md:86`, `workflows/pr-prep.md:96`

---

## Claim 7: "a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships, which here is `test/skills/*/output/` … and `runs/`"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that nothing under `runs/` (or `test/`) is installed by `devcontainer-config/install.sh`, and that no hook, `scripts/` file or test executes a file under `runs/` (tests only read run data); does not establish that every `runs/` file belongs to a specific named run.

The installer's payload list: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) — no `runs`. A grep for `runs/…\.(sh|py|mjs|ts|js|tsx)` outside `runs/`, `docs/`, `archive/` hits only the size-gate test's fixture path (`test/pr-prep-size-gate.bats:60`). Tests that touch `runs/` read records: `RESULTS="$REPO_ROOT/runs/review-arms/baseline-2026-08-06/hunt-verify/results.md"` (`test/lever-measurement-drift.bats:18`), `git -C "$root" ls-files 'runs/**/transcript.jsonl' …` (`test/skills/mode1-equiv.bats:475`). `hooks/` has no `runs/` reference (paraphrased — no quote available because the claim covers absence of code: no matching grep results). The 24 code files are all under `runs/review-arms/<run>/` (run-host.sh, shims, `evidence/`, `stage25-logs/`, `skill-pass/tools/`) (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `devcontainer-config/install.sh:146`, `test/lever-measurement-drift.bats:18`, `test/skills/mode1-equiv.bats:475`, `test/pr-prep-size-gate.bats:60`

---

## Claim 8: "`runs/` (review-arm and cross-model run data, with the harness scripts and corpus fixtures of those runs, which review still reads but the count leaves out)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the naming of what code lives in `runs/`; does not establish any count behavior (Claim 3 covers that).

About 392 of the 1,590 code lines (274 of `.mjs` probes, 118 of `.py` merge tools) are review probes or tooling rather than harness scripts or corpus fixtures: `runs/review-arms/a8-2026-11-20/corpus/stage25-logs/probe-s1-s6-zustand.mjs` (74), `probe-s2-s5-s7.mjs` (57), `probe-s3-notfound.mjs` (21), `e8-evidence-pipeline/mfc-corpus/evidence/sc-writerace-probe.mjs` (70), `mfc-hygiene/evidence/sc-connection-reuse-probe.mjs` (52), plus `q377…/skill-pass/tools/fc_index.py`/`fc_merge.py` (118, merge tooling) (paraphrased — no quote available because the claim is about file layout; names and line counts from `git ls-files … | xargs wc -l`). The research doc itself calls the second group "corpus and probe files" (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`). The governing rule ("the record of an eval or review run", Claim 7) does cover probes, so the count behavior is right; the parenthetical just under-names the contents. Precise version: "the harness scripts, probes and corpus fixtures of those runs".

**Evidence:** `workflows/pr-prep.md:86`, `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`

---

## Claim 9: "Shield the scratch repo from the caller's git: an inherited GIT_DIR (a run from a git hook) or a global config would otherwise reach it."

**Location:** `test/pr-prep-size-gate.bats:12-16`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers inherited `GIT_DIR`/`GIT_WORK_TREE`/`GIT_INDEX_FILE` (all in `git rev-parse --local-env-vars`) and the global/system config env; does not establish isolation from `GIT_CONFIG_COUNT`-style per-key overrides beyond what `--local-env-vars` lists (it does list `GIT_CONFIG_PARAMETERS`, `GIT_CONFIG_COUNT`).

Code: `unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`:15-16`). `git rev-parse --local-env-vars` printed `GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_CONFIG GIT_CONFIG_PARAMETERS GIT_CONFIG_COUNT GIT_OBJECT_DIRECTORY GIT_DIR GIT_WORK_TREE … GIT_INDEX_FILE … GIT_COMMON_DIR`.

Run (cwd `$S`, 2026-12-02T07:43:46Z): decoy repo `$S/decoy` with one commit; `GIT_DIR=$S/decoy/.git GIT_INDEX_FILE=$S/decoy/.git/index GIT_WORK_TREE=$S/decoy LC_ALL=xx_YY.UTF-8 timeout 120 bats …/test/pr-prep-size-gate.bats` → exit 0, ok 1–3; hashes of `git log --all`, `git branch -a`, `ls -la .git`, `git ls-files` identical before/after (`DECOY-UNTOUCHED`; log still only `decoy-base`, branch only `main`).
Control (2026-12-02T07:44:07Z): same run of a copy with the `unset` line removed (`$S/ctl/no-unset.bats`) against `$S/decoy2` → exit 1, and the decoy gained three `base` commits and a `unit` branch — so the line is what protects it.

**Evidence:** `test/pr-prep-size-gate.bats:10-31`; `$L/bats-isolation.txt`, `$L/ctl-no-unset.txt`

---

## Claim 10: locale pin — `load lib/hermetic-env` + `pin_hermetic_locale` makes the exact-output assertions independent of an uninstalled ambient locale

**Location:** `test/pr-prep-size-gate.bats:8-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an uninstalled `LC_ALL` in the caller; does not establish behavior when `locale -a` is unavailable (the helper then falls back to `C`, per `test/lib/hermetic-env.bash`).

With `LC_ALL=xx_YY.UTF-8`, the real file passes (Claim 9 run, `$L/bats-isolation.txt`: bats' own startup prints `setlocale` warnings, the assertions still match). Control copy without `pin_hermetic_locale` (`$S/ctl/no-pin.bats`, same `LC_ALL`, 2026-12-02T07:44Z) → exit 1, `not ok 2` (`[ "$output" = "12" ]' failed`) and `not ok 3`.

**Evidence:** `test/pr-prep-size-gate.bats:8-11`, `test/lib/hermetic-env.bash:27-41`; `$L/bats-isolation.txt`, `$L/ctl-no-pin.txt`

---

## Claim 11: `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` — an overridable doc location; and case 3 expects 16

**Location:** `test/pr-prep-size-gate.bats:17-18`, `test/pr-prep-size-gate.bats:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the override being honoured (mutated docs in `$S/mut/*` were the ones tested) and the default path passing; does not establish that any runner sets `WORKFLOW_DIR`.

All five Claim 3 runs set `WORKFLOW_DIR=$S/mut/<name>` and their outcomes tracked the mutated copy, so the override reaches `PR_PREP="$WORKFLOW_DIR/pr-prep.md"` (`:18`). The default ran in Claim 9 (no `WORKFLOW_DIR`), exit 0. Count 16 = `lines 9` + `lines 4` + `lines 3` (`:71-73`), confirmed by `ok 3`.

**Evidence:** `test/pr-prep-size-gate.bats:17-19`, `test/pr-prep-size-gate.bats:69-78`; `$L/mut-unmodified.txt`, `$L/bats-isolation.txt`

---

## Claim 12: dcbac065 commit message — "Size: 96 code lines against main (step 1a's command)"; "Research doc figures corrected. Pass-1 review reports and rubric added."; "all six amber rows fixed; decision-log row 62 left to the cycle"

**Location:** commit `dcbac065` message
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count at dcbac065 against its merge base with main (11057df9; main has since advanced to 259d4d91 with no change to the counted paths), the file list, and the rubric's six amber rows marked Fixed; does not re-verify each amber fix beyond Claims 1–11.

`BASE=main; git diff --numstat "$BASE"...dcbac065 -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk …` (2026-12-02T07:43:14Z, exit 0) printed `96` from guides/completion-signals.md 1+1, guides/pr-prep-quick-ref.md 1+1, chat-synthesis.md 3+3, test/pr-prep-size-gate.bats 78+0, workflows/pr-prep.md 4+4. (a1d52f7a alone: 86, matching rubric row A5.) `git show --stat dcbac065` lists the five pass-1 review files, the research doc, chat-synthesis, the bats file and pr-prep. Rubric: `6 amber item(s), all fixed in iteration 1's fix commit`, rows A1–A6 each `Fixed`; C4 (decision-log row 62) `Deferred` (`docs/reviews/code-review-rubric-2026-12-01-docs-size-cap-excludes-generated-output.md:5`, `:19-28`, `:37`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-docs-size-cap-excludes-generated-output.md:5-37`; `$L/size.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 8** (`workflows/pr-prep.md:86`): `runs/`'s parenthetical names "harness scripts and corpus fixtures" but about 392 lines are review probes (274) and merge tools (118); say "harness scripts, probes and corpus fixtures" (count behavior unaffected).

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass2.md, structured per the code-fact-check skill.
- Answered: yes — all six requested claim groups checked; the count, figures, mutations, git isolation, locale pin and override were executed in scratch repos with controls.
- Out of scope: the hallucination-pattern log was not appended (no Incorrect verdicts); the rest of the branch (a1d52f7a) was read as context only.
- Escalate: none blocking; Claim 8 is a one-word wording tightening.
- Decisions I made: Treated `.mjs` probes and `fc_*.py` merge tools as outside "harness scripts and corpus fixtures" for Claim 8; a broader reading of "harness scripts" would make it Verified.
