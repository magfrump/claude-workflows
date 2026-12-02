# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output`)
**Scope:** full branch `git diff main...HEAD` on `docs/size-cap-excludes-generated-output` (merge-base 11057df9), excluding the pass-1/pass-2 review artifacts under `docs/reviews/`, plus every commit message in `git log main..HEAD`
**Checked:** 2026-12-01
Commit: d8faba25
**Replication:** k=3 (this report is replicate r2 of the final confirming pass)
**Total claims checked:** 32
**Summary:** 28 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo): `L=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-size-cap-excludes-generated-output/pass3/r2/`. Every command ran with cwd `/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output` unless a claim says otherwise; every probe ran under `timeout` in the foreground and had exited before this report was written (no probe process left).

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim here matches a logged pattern (the closest family, miscounted test tallies at lines 28-30, does not recur: the suite's expected counts check out, Claim 27).

---

## Claim 1: "Size: 0 code lines against main before this commit's own lines (data-only check of past units in the research doc)"

**Location:** commit `a1d52f7a` message body
**Type:** Configuration / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what step 1a's command prints for the branch at a1d52f7a; does not establish anything about the commit's other body lines (checked under Claims 29 and 30 as the files stand at HEAD).

The literal statement is true (a1d52f7a is the branch's first commit, so nothing precedes it), but it does not report the number the convention asks for. `workflows/review-fix-loop.md:61` asks for "`Size: <count> code lines against <BASE>`". Step 1a's command run against this commit (the command text at that commit is byte-identical to HEAD's) prints **86**: guides 1+1, 1+1; chat-synthesis 3+3; `test/pr-prep-size-gate.bats` 68; `workflows/pr-prep.md` 4+4. The precise line would be `Size: 86 code lines against main (step 1a's command)`. The commit is history and cannot be reworded without a rewrite; the pass-1 rubric row A5 already records this (paraphrased — no quote available because the rubric row is truncated in the table and its point is only that A5 exists).

Command: `git diff --numstat main...a1d52f7a -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'`, 2026-12-02T07:52Z, exit 0, output `86` (shown in this session's tool output; per-file numstat reproduced above).

**Evidence:** `workflows/review-fix-loop.md:61`, commit `a1d52f7a`, `docs/reviews/code-review-rubric-2026-12-01-docs-size-cap-excludes-generated-output.md:27`

---

## Claim 2: "Size: 96 code lines against main (step 1a's command)"

**Location:** commit `dcbac065` message body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the step 1a count at dcbac065 with `BASE=main`; does not establish the count against a moved main (three-dot diff uses the merge-base 11057df9 either way).

The command line at dcbac065 (`git show dcbac065:workflows/pr-prep.md | grep -F 'git diff --numstat "$BASE"...HEAD'`) is identical to HEAD's, and run with `main...dcbac065` prints **96** (test file 78 added, the other four files 1+1, 1+1, 3+3, 4+4). Same command and run as Claim 1.

**Evidence:** commit `dcbac065`, `workflows/pr-prep.md:91`

---

## Claim 3: "Size: 93 code lines against main (step 1a's command)"

**Location:** commit `a0d39980` message body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count at a0d39980 and at HEAD (d8faba25 changes only `docs/`, so both print 93); does not establish anything beyond `BASE=main`.

`main...a0d39980` prints **93** (test file 75 added, the other four 1+1, 1+1, 3+3, 4+4); `main...d8faba25` prints 93 too. Same command and run as Claim 1.

**Evidence:** commit `a0d39980`, `workflows/pr-prep.md:91`

---

## Claim 4: "The test uses the repo's pin_hermetic_git helper (test/hooks/hermetic-git.bash) instead of an inline subset, so the caller's XDG ignore and attributes files and template hooks no longer reach the scratch repo."

**Location:** commit `a0d39980` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers XDG ignore/attributes, a template-dir hook, a global `core.hooksPath`, and inherited `GIT_DIR`/`GIT_INDEX_FILE`; does not establish isolation from pathspec-mode variables (see Claim 24).

`test/pr-prep-size-gate.bats:9` is `load hooks/hermetic-git` and `:13` calls `pin_hermetic_git`. The helper body, `test/hooks/hermetic-git.bash` (whole function read):

```bash
pin_hermetic_git() {
  local empty="$BATS_TEST_TMPDIR/hermetic-git-empty"
  mkdir -p "$empty" || return 1
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
}
```

Executed: a caller environment with `XDG_CONFIG_HOME` holding `git/ignore` = `*.sh` and `git/attributes` = `*.sh -diff`, `GIT_TEMPLATE_DIR` with a failing `pre-commit`, `GIT_CONFIG_GLOBAL` setting `core.hooksPath` to that hook, `GIT_DIR`/`GIT_INDEX_FILE` pointing at a decoy repo and a bogus `LC_ALL`. `timeout 120 bats test/pr-prep-size-gate.bats` at 2026-12-02T07:54:29Z: `ok 1`, `ok 2`, `ok 3`, exit 0; the decoy repo has no commits afterwards. Control: the same XDG env makes a plain `git add a.sh` in a scratch repo refuse ("The following paths are ignored", exit 1), so the hostile env is live and the helper is what neutralises it.

**Evidence:** `test/pr-prep-size-gate.bats:9`, `test/pr-prep-size-gate.bats:13`, `test/hooks/hermetic-git.bash` (`pin_hermetic_git`), `$L/bats-hostile-env.out`

---

## Claim 5: "The test shields git from the caller, pins the locale, takes an overridable WORKFLOW_DIR and pins the glob's one-level `*`. ... chat-synthesis rule 2 points at step 1a without restating a partial list."

**Location:** commit `dcbac065` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed property as the files stand at HEAD (the git shielding was replaced by the helper in a0d39980, Claim 4); does not establish the "Research doc figures corrected" and "all six amber rows fixed" lines beyond the figures re-derived in Claims 10-11.

`test/pr-prep-size-gate.bats:12` `pin_hermetic_locale` (its body in `test/lib/hermetic-env.bash` exports an installed `LC_ALL`/`LANG`, falling back to `C`); the bogus-locale run in Claim 4 still passes. `:14` `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"`; every mutation run in Claim 23 used `WORKFLOW_DIR=<scratch dir>` and the suite read the mutated copy. The one-level pin is case 3 (Claim 27): dropping `glob` or widening `*` to `**` fails it. `skills/code-review/references/chat-synthesis.md:140-141` reads "over the size gate in `workflows/pr-prep.md` step 1a (>400 changed lines, counted with that step's command)", with no path list.

**Evidence:** `test/pr-prep-size-gate.bats:12-14`, `test/lib/hermetic-env.bash` (`pin_hermetic_locale`), `skills/code-review/references/chat-synthesis.md:140-141`, `$L/mutations.out`, `$L/bats-hostile-env.out`

---

## Claim 6: "Status: done"

**Location:** `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:3` (commit d8faba25)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the brief's deliverable (step 1a sentence and pathspec, pointers in the other cap quotes, the pin) is on the branch; does not establish the roadmap Idea's second half, which the research doc says stays open (Claim 19).

`docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:3`: `Status: done`. The pieces the brief asks for are present (Claims 28-31, 20-22, 23).

**Evidence:** `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:1-5`

---

## Claim 7: "The owner's answer to Q-376 line B1 (2026-11-25, the archived entry that asked about 28 roadmap Ideas at once): \"I'd lean toward reports not counting toward cap size\"."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quote, date, archive location and the 28-Ideas framing; does not establish the second sentence's characterisation of the old command beyond Claim 8.

`docs/working/questions-archive.md:10917-10922`: `### Q-376 · roadmap-ideas-owner-calls` / `**Opened:** 2026-11-25 · **Status:** ANSWERED` / "Twenty-eight roadmap Ideas need a word from you". `:10973`: `- **Recorded 2026-11-25** (owner, in session): "B1: I'd lean toward reports not counting toward cap size. ...`. `:10940` is line B1, about the size limits.

**Evidence:** `docs/working/questions-archive.md:10917-10922`, `docs/working/questions-archive.md:10940`, `docs/working/questions-archive.md:10973`

---

## Claim 8: "Every first-parent merge to main since 2026-11-10 counted with step 1a's old command, those past 800:" (table of six merges with old and new counts)

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-22`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every count, the completeness of the set (all 426 first-parent merges since 2026-11-10 up to 11057df9 checked), and the "where the lines are" column; does not establish merges landed on main after 11057df9.

Ran over all first-parent merges since 2026-11-10 reachable from 11057df9: old = `git diff --numstat M^1...M^2 -- ':(top)' ':(top,exclude)docs/'` summed; new = the same with the HEAD pathspec. Exactly six exceed 800, matching the table row for row: `19650997 10865 0`, `7df8055c 928 928`, `58efb632 5284 246`, `4f1e4150 16087 0`, `eddcaf16 11630 0`, `358c2332 4092 0` (2026-12-02T07:53:38Z, exit 0). A per-directory breakdown puts all of 19650997's lines in `runs/review-arms/q377-2026-11-25`, 4f1e4150's in `test/skills/*/output`, eddcaf16's in `runs/review-arms/a8-2026-11-20`, 358c2332's in `runs/review-arms/a8-2026-11-19`, and 58efb632's 5038 in `test/skills/*/output` with the remaining 246 in `test/skills/` bats, `*.bash` helpers, eval criteria and fixtures (the table's "runner and bats changes" is loose but the count is exact).

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-22`, `$L/research-table.out`

---

## Claim 9: "The board split, the one real code unit past 800, still counts in full, so the change does not hide the case decision-log row 62's revisit trigger watches."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 7df8055c counting 928 under both commands and the trigger's subject (code units past 800, as the cycle records apply it); does not establish how the trigger will be judged in future.

Claim 8's run gives `7df8055c 928 928`. `docs/working/cycles/cycle-2026-11-25.md:45`: "one code unit past the in-loop ~800 re-check in 14 days, of the two the trigger needs: the board split 7df8055c, 928 lines outside `docs/` by pr-prep step 1a's count".

**Evidence:** `docs/working/cycles/cycle-2026-11-25.md:45`, `$L/research-table.out`

---

## Claim 10: "`test/skills/*/output/` holds only `.report.md`, `.stamp` and `.transcript.jsonl` files (179 + 179 + 14 tracked), all written by the skill-eval runners."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:28`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers tracked files at HEAD and the writer named in `generate-reports.bash`; does not establish that no untracked `.failed` files exist in a checkout (the runner can write them; none is tracked).

`git ls-files 'test/skills/*/output/*.report.md' | wc -l` → 179; `*.stamp` → 179; `*.transcript.jsonl` → 14; files under those dirs matching none of the three suffixes → none; no tracked `output/` sits deeper than `test/skills/<one>/output/` (2026-12-02T07:52Z, exit 0). Writer: `test/skills/generate-reports.bash:10-17`: "`test/skills/<skill>/output/<fixture>.report.md` — the generated report ... `.stamp` — its provenance ... (and <fixture>.transcript.jsonl under FIXTURE_TRANSCRIPT=1, below)".

**Evidence:** `test/skills/generate-reports.bash:10-17`, `test/skills/generate-reports.bash:108`

---

## Claim 11: "`runs/` holds review-arm and cross-model run data (md, txt, json, log, jsonl, out; about 780 files). It also holds code: harness scripts and shims (sh, py; about 860 lines) and corpus and probe files (ts, mjs, js, tsx; about 730 lines), about 1,590 lines in all."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file and line figures at HEAD; does not establish that the extension list is exhaustive (10 more files are `.html` 5, `.start` 2 and extensionless 3, all run logs, which the "about" absorbs).

`git ls-files runs` by extension: md 374, txt 121, json 118, log 102, jsonl 47, out 15 (= 777, "about 780"); sh 7, py 5, mjs 5, ts 4, js 2, tsx 1; 811 files in all. `xargs wc -l` over sh+py → 857 total; over ts+mjs+js+tsx → 733; sum 1,590.

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`, `runs/` (paraphrased — no quote available because the claim is about directory contents, established by the `git ls-files`/`wc -l` runs above)

---

## Claim 12: "A. Directory list in the pathspec ... Two exclude pathspecs plus one sentence ... The residual it accepts: run harness scripts and corpus code under `runs/` (about 1,590 lines today) do not count toward the cap."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:37-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that Option A as built adds exactly two exclude pathspecs and that the residual figure matches Claim 11; does not verdict the option comparison itself (design rationale, not checkable).

Step 1a's command adds `':(top,exclude)runs/'` and `':(top,exclude,glob)test/skills/*/output/**'` to the existing pair (`workflows/pr-prep.md:91`), and the 1,590 matches Claim 11.

**Evidence:** `workflows/pr-prep.md:91`, `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:37-41`

---

## Claim 13: "pr-prep's own checklist, `guides/completion-signals.md`, `guides/pr-prep-quick-ref.md` and `skills/code-review/references/chat-synthesis.md` said \"outside `docs/`\"; each now points at step 1a's count instead of restating the path list (S3). `workflows/review-fix-loop.md` already links to step 1a."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:45`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every quote of this cap in `workflows/`, `guides/`, `skills/`, `scripts/`, `hooks/` and `test/` found by grep; does not cover history records under `docs/` (cycle logs, questions archive) or decision-log row 62 (Claim 18).

A repo grep for `outside \`?docs/\`?`, `step 1a`, `size gate`, `size re-check`, `~400`, `400 ... lines`, `800 ... lines` outside `docs/`, `runs/`, `archive/` finds no remaining "outside `docs/`" wording for this cap; the other "outside docs/" hits are different mechanisms (`scripts/canon-instance.py:88-90` own 500-line limit, `scripts/lib/rubric-check.sh:301`, `skills/dev-cycle/SKILL.md:286,899-902`). Each changed site is in Claims 20-22, 31. `workflows/review-fix-loop.md:61`: "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines ... Re-run step 1a's command", unchanged on the branch (`git diff main...HEAD -- workflows/review-fix-loop.md` is empty). `workflows/pr-prep.md:247` and `:290` and `guides/pr-prep-quick-ref.md:53` likewise defer to "step 1a's count/command" without a path list.

**Evidence:** `workflows/review-fix-loop.md:61`, `workflows/pr-prep.md:247`, `workflows/pr-prep.md:290`, `guides/pr-prep-quick-ref.md:53`, `scripts/canon-instance.py:88-90`

---

## Claim 14a: "Mutation-checked: removing either exclusion fails case 2, dropping the `glob` magic or widening `*` to `**` fails case 3, removing the sentence fails case 1."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five named mutations (plus removing `docs/`, which also fails case 2); does not cover mutations of the `':(top)'` anchoring (Claim 14b).

Each mutation patched a copy of `workflows/pr-prep.md` in a scratch dir (`$L/mutate.py`) and ran `WORKFLOW_DIR=<dir> timeout 120 bats test/pr-prep-size-gate.bats` (2026-12-02T07:52:58Z-07:53:01Z): no-runs → `not ok 2`, exit 1; no-output → `not ok 2`, exit 1; no-docs → `not ok 2`, exit 1; no-glob → `not ok 3`, exit 1; `*`→`**` → `not ok 3`, exit 1; sentence reworded → `not ok 1`, exit 1. Unmutated baseline: `ok 1-3`, exit 0 (07:52:50Z).

**Evidence:** `$L/mutations.out`, `$L/bats-baseline.out`, `$L/mutate.py`

---

## Claim 14b: "runs the doc's own count line against a scratch repo, rather than a text grep of the pathspec, so a reworded but broken pathspec also fails."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers breakage of which paths are counted when run from the repo root; does not hold for the cwd property the command's own comment promises.

True for any rewording that changes which paths count from the repository root. Not true for one rewording that breaks the doc's stated property: replacing the pathspecs with `':(exclude)docs/' ':(exclude)runs/' ':(exclude,glob)test/skills/*/output/**'` (dropping `':(top)'`) leaves the suite green (`ok 1-3`, exit 0, 2026-12-02T07:53:01Z), although `workflows/pr-prep.md:90` says "`':(top)'` anchors every pathspec at the repository root, so the count is the same from any directory" and an unanchored pathspec run from `scripts/` counts only `scripts/`. `run_count` always runs from the repo root: `test/pr-prep-size-gate.bats:39` `(cd "$REPO" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")`. Precise version: "...so a reworded pathspec that counts the wrong paths from the repo root also fails".

**Evidence:** `test/pr-prep-size-gate.bats:35-40`, `workflows/pr-prep.md:90`, `$L/mutations.out` (block `no-top`)

---

## Claim 15: "Glob: `':(top,exclude,glob)test/skills/*/output/**'` so `*` stays inside one directory level; case 3 checks that an `output/` elsewhere, or two levels below `test/skills/`, still counts."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one-level `*` and case 3's fixture; does not restrict `**` after `output/`, which excludes files at any depth under that `output/` (by design of the claim).

Probe (Claim 29) counts `test/skills/a/b/output/x.md`, `test/output/y.bats`, `scripts/output/g.sh`, `test2/skills/foo/output/p.md` and excludes `test/skills/foo/output/r.md` and `test/skills/foo/output/deep/z.md`. Case 3 fixture, `test/pr-prep-size-gate.bats:66-75`: `lines 9 scripts/output/gen.sh`, `lines 4 test/output/case.bats`, `lines 3 test/skills/a/b/output/x.md   # two levels down`, asserting `16`.

**Evidence:** `test/pr-prep-size-gate.bats:66-75`, `$L/probe-pathspec.out`

---

## Claim 16: "Failure-pattern grep: no matches found" / "its one hit, FP-068 (gate artifacts deleted with a worktree), matches only the word \"generated\" and is unrelated"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51-53`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's output on `docs/failure-patterns.md` at 11057df9 and at HEAD; does not establish whether a differently worded grep would find a relevant pattern.

The second sentence is right: the grep at both 11057df9 and HEAD returns exactly `210:- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree ...`. The first line ("no matches found") is literally contradicted by that one hit; read with the next sentence it means "no relevant matches". Precise version: "Failure-pattern grep: one match (FP-068), unrelated".

**Evidence:** `docs/failure-patterns.md:210`, `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51-53`

---

## Claim 17: "`skills/dev-cycle/SKILL.md` was not edited (an In flight branch changes it). It does not quote the size cap ...; its \"outside `docs/`\" lines are the release question's path list (around 286) and the review-record gate's path classes (899-902)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:74`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the skill's grep hits and line positions at HEAD and that the roadmap's In flight section names a branch touching it; does not establish which In flight entry the author meant.

`rg -n -i 'size cap|step 1a|\b400\b|\b800 ' skills/dev-cycle/SKILL.md` → no hits. "outside `docs/`" hits are at `:286` ("every path changed from C to M outside `docs/`") and `:899-902` ("no review record is committed that the gate could read, for a change to N paths outside `docs/`"). The roadmap's In flight section mentions `skills/dev-cycle/SKILL.md` (paraphrased — no quote available because the entry spans a wrapped multi-line bullet; the hit is the line containing "`skills/dev-cycle/SKILL.md`, the options table moved above quoted material").

**Evidence:** `skills/dev-cycle/SKILL.md:286`, `skills/dev-cycle/SKILL.md:899-902`, `docs/roadmap.md` (In flight section)

---

## Claim 18: "Decision-log row 62 still says the cap is \"counted outside `docs/`\""

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:75`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the row's wording at HEAD; does not establish whether it should be amended (left to the cycle).

`docs/decisions/log.md:85`: "| 62 | 2026-09-28 | **Every review unit has a hard size cap of ~400 changed code lines, counted outside `docs/`, ...".

**Evidence:** `docs/decisions/log.md:85`

---

## Claim 19: "The roadmap Idea's second half (\"record the in-loop size re-check\") is not part of this brief and stays open."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Idea's title and that the branch does not touch the roadmap; does not establish the roadmap's state on main after this merges.

`docs/roadmap.md:298`: "**Say whether generated output counts toward the unit size cap, and record the in-loop size re-check.**". `git diff --name-only main...HEAD` lists no `docs/roadmap.md`.

**Evidence:** `docs/roadmap.md:298`

---

## Claim 20: "Is the unit within pr-prep step 1a's size gate (≤ 400 changed code lines, counted as step 1a counts them) ... (≤ 800 changed code lines by step 1a's count after each iteration and before merge ...)"

**Location:** `guides/completion-signals.md:82`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with step 1a (400 entry, 800 re-check) and that no path list is restated; does not establish the waiver rules quoted alongside.

Defers to step 1a's count with no path list; numbers match `workflows/pr-prep.md:86` ("hard cap: ~400") and `workflows/review-fix-loop.md:61` ("~800 lines (twice the entry cap)").

**Evidence:** `guides/completion-signals.md:82`, `workflows/pr-prep.md:86`, `workflows/review-fix-loop.md:61`

---

## Claim 21: "unit ≤ 400 changed code lines (count with pr-prep step 1a's command, which names what it leaves out)?"

**Location:** `guides/pr-prep-quick-ref.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that step 1a's command and prose name the left-out paths and that no list is restated here; does not establish the rest of the checklist line.

`workflows/pr-prep.md:86` names `docs/`, `test/skills/*/output/` and `runs/`, and `:91` excludes them in the pathspec.

**Evidence:** `guides/pr-prep-quick-ref.md:11`, `workflows/pr-prep.md:86-91`

---

## Claim 22: "the unit's size as counted by `workflows/pr-prep.md` step 1a's command (changed lines outside the paths that step leaves out)" and rule 2 "(>400 changed lines, counted with that step's command)"

**Location:** `skills/code-review/references/chat-synthesis.md:128`, `skills/code-review/references/chat-synthesis.md:140-141`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both edited sentences; does not establish rules 1, 3+ of the ladder.

Neither sentence restates a path list; both point at step 1a's command, which matches `workflows/pr-prep.md:91`. Rule 2's ">400" matches step 1a's "The gate fires above 400" (`workflows/pr-prep.md:96`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:128-147` (rule 2 read through `:147`), `workflows/pr-prep.md:96`

---

## Claim 23: "Pins pr-prep step 1a's size gate: the sentence ... and the command's pathspec that leaves them out. The command is read from workflows/pr-prep.md and run against a scratch repo, so removing an exclusion from the doc fails here (Q-376 line B1)."

**Location:** `test/pr-prep-size-gate.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the command is read from the doc, run in a scratch repo, and that removing any one exclusion or the sentence fails; does not establish cwd-independence (Claim 14b).

`:18` `COUNT_CMD=$(grep -F 'git diff --numstat "$BASE"...HEAD' "$PR_PREP")`; `:22-27` build `$BATS_TEST_TMPDIR/repo`; `:35-40` `run_count` writes the line to `count.sh` and runs it there. Mutation results as in Claim 14a.

**Evidence:** `test/pr-prep-size-gate.bats:11-40`, `$L/mutations.out`

---

## Claim 24: "pin_hermetic_git   # keeps the caller's git env, config, ignores and hooks out of the scratch repo"

**Location:** `test/pr-prep-size-gate.bats:13`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers config, ignores, attributes, hooks and repo-local env vars (all hold, Claim 4); does not hold for git's global pathspec-mode variables.

`unset $(git rev-parse --local-env-vars)` (`test/hooks/hermetic-git.bash`, `pin_hermetic_git`) removes only repository-local variables; `git rev-parse --local-env-vars | grep -c` is 0 for each of `GIT_LITERAL_PATHSPECS`, `GIT_ICASE_PATHSPECS`, `GIT_NOGLOB_PATHSPECS`. With the caller's `GIT_LITERAL_PATHSPECS=1`, the suite fails: `not ok 2` (`[ "$output" = "12" ]' failed`), `not ok 3` (`= "16"` failed), exit 1 (2026-12-02T07:53:11Z); `GIT_ICASE_PATHSPECS=1` and `GIT_NOGLOB_PATHSPECS=1` leave it green. So "the caller's git env" is broader than what is kept out; a precise comment would say "the caller's repo-local git env". Low practical impact: the variable is rarely set, and the failure is loud (a false red, not a false green).

**Evidence:** `test/pr-prep-size-gate.bats:13`, `test/hooks/hermetic-git.bash` (`pin_hermetic_git`), `$L/bats-pathspec-env.out`

---

## Claim 25: "The step 1a count line: the only `git diff --numstat \"$BASE\"...HEAD` in the doc."

**Location:** `test/pr-prep-size-gate.bats:17-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers HEAD's `workflows/pr-prep.md`; the guard at `:19-20` enforces it for future edits.

`grep -F 'git diff --numstat "$BASE"...HEAD' workflows/pr-prep.md` returns exactly line 91 (the step 1a line); setup's count check passes in the baseline run.

**Evidence:** `workflows/pr-prep.md:91`, `test/pr-prep-size-gate.bats:17-20`, `$L/bats-baseline.out`

---

## Claim 26: "bats gives each test its own empty BATS_TEST_TMPDIR, removed afterwards."

**Location:** `test/pr-prep-size-gate.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers installed Bats 1.8.2; does not cover runs with `--no-tempdir-cleanup`, which keep it.

`/usr/libexec/bats-core/bats-exec-test:69-77`: `BATS_TEST_TMPDIR="$tests_tmpdir/$BATS_SUITE_TEST_NUMBER"` / `if ! mkdir "$BATS_TEST_TMPDIR"; then` (a plain `mkdir`, so it is new and empty) / `export BATS_TEST_TMPDIR`. Removal happens with the run's temp dir at the end of the run (paraphrased — no quote available because cleanup lives in the bats run driver, not the per-test file read here).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:69-77`

---

## Claim 27: Expected counts `12` (case 2) and `16` (case 3)

**Location:** `test/pr-prep-size-gate.bats:51-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the arithmetic of each fixture and its run; does not establish anything beyond the fixture paths.

Case 2 counts `scripts/tool.sh` 7 + `test/skills/foo/runner.bash` 5 = 12, excluding `docs/working/notes.md` 100, `runs/review-arms/r1/results.md` 200, `runs/review-arms/r1/run-host.sh` 50, `test/skills/foo/output/tc-1.md.report.md` 300, `test/skills/bar/output/tc-2.stamp` 40. Case 3: 9 + 4 + 3 = 16. Baseline run `ok 2`, `ok 3`.

**Evidence:** `test/pr-prep-size-gate.bats:51-75`, `$L/bats-baseline.out`

---

## Claim 28: "a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships, which here is `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, with the run scripts, probes and corpus fixtures of those runs, which review still reads but the count leaves out)."

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what is tracked in both directories, that the installer ships neither, and that no hook, script or test executes code from `runs/`; does not establish that these are the only directories in the repo that fit the rule.

Contents: Claims 10-11. Not shipped: `devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`; neither `runs` nor `test` is in the list. Not run: a grep of `hooks`, `scripts`, `test`, `skills/*/SKILL.md` for the names of every `runs/` script and probe (`run-host.sh`, `run-live.sh`, `run-cubic.sh`, `fc_index`, `fc_merge`, `shims-live`, `debug-auth-host`, `probe-s1`, `sc-writerace`) finds only the new suite's own fixture name; the remaining `runs/` references read run records as data (e.g. `test/lever-measurement-drift.bats:18` `RESULTS="$REPO_ROOT/runs/review-arms/baseline-2026-08-06/hunt-verify/results.md"`, `test/skills/mode1-equiv.bats:475` lists `runs/**/transcript.jsonl`). `test/skills/*/output/` is written by `test/skills/generate-reports.bash:108` `OUTPUT_DIR="$SCRIPT_DIR/${SKILL}/output"` and read by the suites as graded data.

**Evidence:** `devcontainer-config/install.sh:146`, `test/skills/generate-reports.bash:10-17`, `test/skills/generate-reports.bash:108`, `test/lever-measurement-drift.bats:18`, `test/skills/mode1-equiv.bats:475`

---

## Claim 29: "The command's pathspec leaves out all three" / "`':(top)'` anchors every pathspec at the repository root, so the count is the same from any directory." / the pathspec itself

**Location:** `workflows/pr-prep.md:86`, `workflows/pr-prep.md:90-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which paths are excluded (exactly root `docs/`, root `runs/`, and anything under `test/skills/<one dir>/output/`) and cwd-independence from five directories, in a repo with default pathspec env; does not cover a caller with `GIT_LITERAL_PATHSPECS=1` (Claim 24's mechanism applies to the doc's command too).

Probe `$L/probe-pathspec.sh` (scratch repo under `$L`, `GIT_CONFIG_GLOBAL=/dev/null`, 2026-12-02T07:52:34Z, exit 0) ran the line extracted from the doc against 20 files. Excluded: `docs/a.md`, `docs/sub/b.sh`, `runs/x.sh`, `runs/a/b/c.json`, `test/skills/foo/output/r.md`, `test/skills/foo/output/deep/z.md`. Counted (14): `Docs/up.md`, `RUNS/up.md`, `docsx/f.md`, `runsx/f.md`, `scripts/docs/k.sh`, `scripts/runs/k.sh`, `sub/docs/q.md`, `sub/runs/q.md`, `scripts/output/g.sh`, `test/output/y.bats`, `test/skills/a/b/output/x.md`, `test/skills/foo/outputs/n.md`, `test/skills/foo/runner.bash`, `test2/skills/foo/output/p.md`. The count was 14 from cwd `.`, `docs`, `scripts`, `test/skills/foo/output` and `runs/a`.

**Evidence:** `workflows/pr-prep.md:86-91`, `$L/probe-pathspec.sh`, `$L/probe-pathspec.out`

---

## Claim 30: "Generated report output and review-run data do not count either (Q-376 line B1)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the citation; does not establish that the owner's "reports" included code under `runs/` (the research doc names that residual, Claim 12).

As Claim 7: `docs/working/questions-archive.md:10973` "B1: I'd lean toward reports not counting toward cap size."; `docs/roadmap.md:300` records it as "Generated report output and review-run data do not count".

**Evidence:** `docs/working/questions-archive.md:10973`, `docs/roadmap.md:300`

---

## Claim 31: "The unit is at most 400 changed code lines (counted with step 1a's command against its base, which leaves out the paths step 1a names)"

**Location:** `workflows/pr-prep.md:155`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with step 1a and absence of a restated list; does not establish the waiver clause.

No path list restated; defers to `workflows/pr-prep.md:86-91`.

**Evidence:** `workflows/pr-prep.md:155`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (commit `a1d52f7a`): `Size:` line reports "0 ... before this commit's own lines" instead of the unit's count; step 1a's command at that commit prints 86. History only (already pass-1 rubric A5).
- **Claim 14b** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46`): "a reworded but broken pathspec also fails" — dropping `':(top)'` (breaking the "same from any directory" promise at `workflows/pr-prep.md:90`) leaves the suite green, because `run_count` only runs from the repo root.
- **Claim 16** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51`): "no matches found" while the grep has one (unrelated) hit, FP-068; say "one unrelated match".
- **Claim 24** (`test/pr-prep-size-gate.bats:13`): "keeps the caller's git env ... out" — `GIT_LITERAL_PATHSPECS=1` from the caller survives `pin_hermetic_git` and turns cases 2 and 3 red; say "repo-local git env".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r2.md, structured per the code-fact-check skill.
- Answered: yes — all six requested claim groups checked; counts, pathspec, mutations, git isolation and the research table were executed in scratch repos.
- Out of scope: the pass-1/pass-2 review artifacts (context only); the hallucination-pattern log was not appended (no Incorrect verdicts).
- Escalate: nothing blocking; the four Mostly-accurate items are wording tightenings (Claim 14b and 24 are the two a reader could act on).
- Decisions I made: Verdicted the a1d52f7a `Size:` line Mostly accurate (literally true, missing the count) rather than Incorrect; counted the `':(top)'` mutation against Claim 14b because the doc's own comment line makes cwd-independence part of the pathspec's contract.
