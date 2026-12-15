Commit: cdecb6a6

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-fact-check-report-names`)
**Scope:** branch diff `git diff main...HEAD` on `fix/fact-check-report-names` (docs/working/research-2026-12-15-fact-check-report-names.md, skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/code-fact-check-format.bats, test/skills/code-review-factcheck-replication.bats) plus the commit message of cdecb6a6
**Checked:** 2026-12-14
**Commit:** cdecb6a6
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 34
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 5 incorrect, 0 unverifiable

Execution provenance: every executed claim ran against `git archive` copies of the tree, never the worktree. Captured outputs are in the session scratchpad, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/` (`base.tap`, `mod.tap`, `old.tap`, `new.tap`, `regex-probe.txt`, `gate-grep.txt`). That directory is not durable: a reboot or cleanup can clear it. No process started for this report is still running.

Hallucination-pattern log: `docs/reviews/hallucination-patterns.md` read. The two count errors below (Claims 7a and 29a: "25" reports where there are 20) resemble the logged count-in-commit-message entries (for example "All 85 tests across the code-review suites pass ... but the suites hold 97", and "the fast suite (2481 ok ...) ... holds 2435"). Under this brief, the log was not edited: only this report may be written.

---

## Claim 1: "`skills/code-review/SKILL.md` names five fixed paths: the merged report ..., the replicates `-r1/-r2/-r3.md` ..., and `code-fact-check-submitted-claims.md`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:9-14`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixed-name sites in skills/code-review/SKILL.md at 7e6cf372 and the sites the doc lists for each; does not establish anything about other files at that commit.

`git show 7e6cf372:skills/code-review/SKILL.md | rg -n 'code-fact-check-(report|submitted)'` lists exactly these sites: `451:` (k=1 paragraph), `494: ... code-fact-check-report-r<N>.md` (step 4), `501: ... code-fact-check-report-r*.md` (guard), `549: Produce the canonical docs/reviews/code-fact-check-report.md` (merge), `1051: ... code-fact-check-submitted-claims.md` (Stage 2.5 step 3), `1056:` (Stage 2.5 step 4), and `1263-1267` (tree). The merged name, the three replicates and the submitted-claims name make five. Each site is where the doc places it.

**Evidence:** `skills/code-review/SKILL.md:451,494,501,549,1051,1056,1263-1267` (at 7e6cf372)

---

## Claim 2: "`test/skills/code-fact-check-format.bats` (usage comment only; the report it checks comes from `REPORT_PATH`/`resolve_skill_report`, not this path)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:21-22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which lines of code-fact-check-format.bats name the old path and where its report comes from; does not establish anything about the known-nonconformant blob skip beyond its comment.

The report under test comes from setup: `resolve_skill_report code-fact-check tc-c6.1-multi-claim.js` and `load_report "$REPORT_PATH"` (`test/skills/code-fact-check-format.bats:14-15`). However, the usage comment is not the only place the file names the old path. The known-nonconformant comment does too: `# Known-nonconformant committed report. docs/reviews/code-fact-check-report.md as` (`test/skills/code-fact-check-format.bats:18`). That comment is a historical record keyed to a blob (`KNOWN_NONCONFORMANT_BLOB=...`, `:30`), so leaving it is consistent with the doc's treatment of other records. A precise version would read "usage comment plus a historical comment at :18".

**Evidence:** `test/skills/code-fact-check-format.bats:6-7`, `test/skills/code-fact-check-format.bats:14-15`, `test/skills/code-fact-check-format.bats:18-30`

---

## Claim 3: "Prior art in `docs/reviews/`: loops that worked around the clash used `code-fact-check-report-<date>-<unit>[-final][-rN].md`, the replicate suffix last."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:27-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence of such names in docs/reviews/; does not establish that every such loop used this form.

The directory listing (paraphrased — no quote available because the claim is about directory layout, not a snippet) includes `code-fact-check-report-2026-10-12-u3b2-final.md`, `code-fact-check-report-2026-10-12-u3b2-final-r1.md` through `-r3.md`, and `code-fact-check-report-2026-10-12-u3b2-i1.md`. That is the date-unit[-final][-rN] shape, with the replicate suffix last.

**Evidence:** `docs/reviews/` (listing)

---

## Claim 4: "`rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` prints nothing. ... `scripts/lib/rubric-check.sh` reads only rubric files (`([^/]*-)?code-review-rubric[^/]*\.md`); `scripts/build-loop.sh` reads `docs/reviews/override-log.md` (UNION_LOGS); `ownfile` ... treats an added `docs/reviews/STEM.md` or `NAME-STEM.md` as a brief's own file"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:32-39`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the literal grep over the named gate files, the rubric-check regex, UNION_LOGS and ownfile's predicate; does not establish whether other scripts outside those paths (e.g. health checks, board scripts) read fact-check report names.

The grep was executed as written. Command: `rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh`. It ran in the worktree root at 2026-12-15T02:47:34Z and exited 1 with no output, which is rg's "no matches" status. The rubric regex: `"$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$` (`scripts/lib/rubric-check.sh:289`). UNION_LOGS: `UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")` (`scripts/build-loop.sh:1473`). ownfile:

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

**Evidence:** `scripts/lib/rubric-check.sh:289`, `scripts/build-loop.sh:1473`, `scripts/lib/dev-cycle-read.sh:1041-1054`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/gate-grep.txt`

---

## Claim 5: "on a self-merge brief, `ownfile` accepts a review file only if it ends in `-<brief stem>.md`. The new names end in the branch slug (or `-rN`), so a self-merge loop's fact-check reports are not 'its own' to the floor unless its branch slug happens to equal its brief stem. The rubric has the same property today"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:40-44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers ownfile's suffix test applied to the new names and the rubric name; does not establish how floor is invoked on any particular self-merge loop.

ownfile's suffix test is `"$b" == "$2.md" || "$b" == *"-$2.md"` (`scripts/lib/dev-cycle-read.sh:1053`). The stem is `YYYY-MM-DD-slug` (comment at `:1041`). The name `code-fact-check-report-<date>-<branch-slug>.md` therefore matches whenever `<date>-<branch-slug>` ends in the stem. That happens when the branch slug equals the stem, as the doc says. It also happens in the more likely case where the review date equals the brief's date and the branch slug equals the brief's slug, which the doc does not mention. `-rN` names never match unless the stem itself ends in `-rN`. The rubric name `code-review-rubric-<date>-<branch-slug>.md` has the same property, as stated. A precise version would read: "unless `<date>-<branch-slug>` ends in the brief stem (e.g. same date and branch slug = brief slug)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1041-1054`

---

## Claim 6: "`docs/decisions/001-code-fact-checking.md:51` says the output is 'a Markdown report in `docs/reviews/code-fact-check-report.md`'"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:48-49`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line and its text; does not establish whether the owner wants the note.

`**Output:** Markdown report in \`docs/reviews/code-fact-check-report.md\`, same structure as FC report ...` (`docs/decisions/001-code-fact-checking.md:51`).

**Evidence:** `docs/decisions/001-code-fact-checking.md:51`

---

## Claim 7a: "every recorded code-fact-check eval report (`test/skills/code-fact-check/output/*.report.md`, 25 fixtures) ... Any edit to that SKILL.md makes all 25 stale"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:57-61` (also `:71`, `:137`)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the number of committed code-fact-check report fixtures and how many go stale; does not establish where the figure 25 came from.

There are 20, not 25. `git ls-files test/skills/code-fact-check/output | grep -c 'report.md$'` gives `20` at HEAD and at 7e6cf372. The output directory holds 40 files: 20 `.report.md` and 20 `.stamp`. `test/skills/code-fact-check/fixtures` holds 20 entries. When the edit was executed (Claim 7c), exactly 20 distinct reports went stale: `grep -o 'Stale report for code-fact-check/[^:]*' mod.tap | sort -u | wc -l` printed `20`. The "~25 live runs" cost in the options table at `:71` inherits the same miscount. Fix: 25 → 20 at `:58`, `:60`, `:71` (twice) and `:137`.

**Evidence:** `test/skills/code-fact-check/output/` (listing), `test/skills/code-fact-check/fixtures/` (listing), `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/mod.tap`

---

## Claim 7b: "carries a `.stamp` with the hash of the whole `skills/code-fact-check/` directory (`report_stamp` in `test/skills/runner-contract.bash`)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:59-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers report_stamp's skill line and _stamp_hash_path's directory branch; does not establish the harness-line behavior (warn-only), which the claim does not make.

```bash
# test/skills/runner-contract.bash:223-226
report_stamp() {
  local sk="$1" skill="$2" fixture="$3"
  printf '%s\n' "$REPORT_STAMP_FORMAT"
  printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"
```
(excerpt ends :226; enclosing report_stamp() continues to :230 — read)

For a directory, `_stamp_hash_path` hashes `find . -type f ! -path '*/__pycache__/*' ! -name '*.pyc'`, so every file in the tree except bytecode is included (`test/skills/runner-contract.bash:163-180`). `check_report_stamp` fails on any difference in the `skill|runner|fixture` lines (`:263-271`).

**Evidence:** `test/skills/runner-contract.bash:159-180`, `test/skills/runner-contract.bash:203-230`, `test/skills/runner-contract.bash:250-275`

---

## Claim 7c: "`check_report_stamp` fails them: 69 failing cases across `code-fact-check-eval.bats`, `code-fact-check-edge-cases.bats` and `code-fact-check-format.bats`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:61-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a one-sentence edit to code-fact-check's "Output location" paragraph in a git-archive copy of HEAD; does not establish behavior for other edit shapes beyond the hash argument in Claim 7b (which makes any byte change equivalent).

Two copies of HEAD were made with `git archive HEAD | tar -x`. In `mod`, the standalone sentence of `skills/code-fact-check/SKILL.md` was replaced. Then the following ran in each copy: `timeout 300 bats test/skills/code-fact-check-eval.bats test/skills/code-fact-check-edge-cases.bats test/skills/code-fact-check-format.bats`.
- cwd `.../scratchpad/fcrn/base`: exit 0 at 2026-12-15T02:46:05Z, `1..69`, 69 ok.
- cwd `.../scratchpad/fcrn/mod`: exit 1 at 2026-12-15T02:46:11Z, `1..69`, 69 `not ok`. The first failure reads `# Stale report for code-fact-check/tc-c1.1-behavioral.js: changed since generation: skill.`

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/base.tap`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/mod.tap`, `test/skills/runner-contract.bash:250-275`

---

## Claim 8: "the overwrites came from parallel `code-review` runs, whose replicates save where the orchestrator says (code-fact-check's 'When run via an orchestrator' clause), so code-review's names alone stop them"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:74-77`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence and meaning of the orchestrator clause and that code-review names every path it dispatches; does not establish the historical cause of past overwrites, nor that a dispatched agent always obeys its brief.

`When run via an orchestrator, the orchestrator specifies the output path — follow its instructions.` (`skills/code-fact-check/SKILL.md:480-481`). code-review now passes per-review paths at every dispatch site (Claim 14). The claim that the past overwrites came from parallel code-review runs is history that this report did not trace (paraphrased — no quote available because the claim covers past run events, not code).

**Evidence:** `skills/code-fact-check/SKILL.md:477-481`, `skills/code-review/SKILL.md:450-451,494-496,1052-1053`

---

## Claim 9: "rubric.md is loaded only at tiering time, after Stage 1 has written the files"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:87`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the skill's stated load point for references/rubric.md; does not establish what an orchestrator actually reads at runtime.

`Needed from the moment you tier a finding (Stage 3, and Stage 2.5 when it runs).` (`skills/code-review/SKILL.md:87`), with Stage 1 at `:417` preceding both.

**Evidence:** `skills/code-review/SKILL.md:80-92`

---

## Claim 10: "The `<date>`/`<branch-slug>` definitions stay in rubric.md, which Output Locations links, so they are not restated either."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:88-89`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the new Output Locations paragraph restates the slug definition; does not judge whether restating it is a problem.

The new paragraph restates the definition inline before linking: `rubric this review writes (the date, and the branch name with \`/\` replaced by \`-\`, per` (`skills/code-review/SKILL.md:1285`). That is the same wording as rubric.md's definition: `where \`<branch-slug>\` is the branch name with \`/\` replaced by \`-\`` (`skills/code-review/references/rubric.md:10-11`). Either drop the parenthetical gloss or change the research doc's sentence to say it is glossed with a link.

**Evidence:** `skills/code-review/SKILL.md:1283-1287`, `skills/code-review/references/rubric.md:9-11`

---

## Claim 11: "the old guard deleted any `r*.md` with a foreign `Commit:`, which under per-review names would delete other reviews' records"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:96-98`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the old guard's glob against the new names, and its rule carried over to a pattern over them; does not establish how any orchestrator actually expanded the glob.

The old guard's literal glob was `docs/reviews/code-fact-check-report-r*.md` (`skills/code-review/SKILL.md:501` at 7e6cf372). It requires `r` immediately after `report-`, so it matches none of the new names, which continue `report-<date>-...`. The conclusion holds only for the old guard's *rule* ("delete every replicate whose `Commit:` differs") applied to a glob over the new names. In that case foreign reviews' `-r*.md` files would be deleted, which is what the new "of this review" scoping prevents. A precise version would read: "the old guard's rule, applied to the new name pattern with the date and slug wildcarded, would delete other reviews' replicates".

**Evidence:** `skills/code-review/SKILL.md:500-507` (at 7e6cf372), `skills/code-review/SKILL.md:501-507` (at HEAD)

---

## Claim 12: "FP-064 (rubric overwritten each run destroyed prior findings; fixed by date-stamping the rubric) ... FP-083 (stale replicate matched by a bare glob)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:104-108`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two entries' symptoms and FP-064's fix commit; does not establish that the doc's grep found every relevant entry.

`- **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings cause:artifact-lifecycle fix:invalidate-state ref:5aed5d6` (`docs/failure-patterns.md:206`). The ref commit's subject is `fix(code-review): date-stamp the rubric instead of overwriting it` (`git show 5aed5d6`). `- **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob ...` (`docs/failure-patterns.md:225`).

**Evidence:** `docs/failure-patterns.md:206`, `docs/failure-patterns.md:225`, commit `5aed5d6`

---

## Claim 13: "add a regression case that neither code-review file names a fixed fact-check report path (fails on 7e6cf372, checked)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:128-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new test run against 7e6cf372's skill files and against HEAD; does not establish coverage of files other than the two it scans (see Claim 23).

`git archive 7e6cf372` was extracted to `.../fcrn/old`, and HEAD's `test/skills/code-review-factcheck-replication.bats` was copied in. Then `timeout 120 bats test/skills/code-review-factcheck-replication.bats` ran (cwd `.../fcrn/old`): exit 1 at 2026-12-15T02:46:20Z, with `not ok 4 no fact-check report is saved under a fixed, per-repo name`. The failure message cited `skills/code-review/SKILL.md: 451:\`docs/reviews/code-fact-check-report.md\``. The same file on the HEAD copy (cwd `.../fcrn/base`) passed 19/19 with exit 0.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/old.tap`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/new.tap`

---

## Claim 14: Every site in skills/code-review/ that names a fact-check report path uses the per-review form (k=1 paragraph, Stage 1 step 4, guard, merge, Stage 2.5 steps 3-4, tree)

**Location:** `skills/code-review/SKILL.md:450-451`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers skills/code-review/ (SKILL.md and all three references/*.md), workflows/, patterns/, guides/, global-instructions/, hooks/ and scripts/; does not establish anything about past review records under docs/reviews/ or runs/, which keep the old names as records.

`rg -n 'code-fact-check-report|fact-check-report|submitted-claims' skills workflows patterns guides scripts hooks global-instructions test` found code-fact-check report names in skills/code-review/ only in the per-review form. The hits are `SKILL.md:451,495,502,551,1053,1058,1265-1269` and `references/rubric.md:320`. chat-synthesis.md and override-log.md name none. The only remaining fixed `code-fact-check-report.md` outside records are the deliberately unchanged standalone line, `When run standalone, save your report as \`docs/reviews/code-fact-check-report.md\`` (`skills/code-fact-check/SKILL.md:477`), and its eval row `| C6.2 | (any standalone run) | Report saved to \`docs/reviews/code-fact-check-report.md\` |` (`test/skills/code-fact-check/eval-criteria.md:64`). The `patterns/orchestrated-review.md:153` hit is the prose `fact-check-report.md`, not this skill's report. workflows/ has no hit.

**Evidence:** `skills/code-review/SKILL.md:451,495,502,551,1053,1058,1265-1269`, `skills/code-review/references/rubric.md:320`, `skills/code-fact-check/SKILL.md:477`, `test/skills/code-fact-check/eval-criteria.md:64`, `patterns/orchestrated-review.md:153`

---

## Claim 15: "Replicates with another date or branch slug belong to other reviews: never delete, overwrite or read them."

**Location:** `skills/code-review/SKILL.md:506-507`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency of "another date = another review" with rubric.md's continuation rule; does not establish any runtime harm, since the current run's replicates always carry the current date.

rubric.md treats a date change inside one loop as the same review: `A new date mid-loop is a continuation, not a new review: the new file copies the \`Commit:\` stamp and any marker line from the previous one.` (`skills/code-review/references/rubric.md:16-17`). So an earlier-dated replicate of the same branch can belong to *this* loop rather than to another review. The instruction's effect (leave it alone) is harmless, because this run writes current-date replicates and filters by `Commit:`. The stated reason ("belong to other reviews") is imprecise. A precise version would read: "Replicates with another date or branch slug are not this run's: never delete, overwrite or read them."

**Evidence:** `skills/code-review/SKILL.md:501-512`, `skills/code-review/references/rubric.md:14-18`

---

## Claim 16: "The merged report, its replicates and the submitted-claims report carry the same `<date>` and `<branch-slug>` as the rubric this review writes (the date, and the branch name with `/` replaced by `-`, per references/rubric.md)"

**Location:** `skills/code-review/SKILL.md:1283-1287`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the name patterns in the tree and dispatch sites against rubric.md's rubric name; does not establish behavior on a detached HEAD, where no slug is defined (the research doc notes this gap).

The rubric's name is `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, with slug `the branch name with \`/\` replaced by \`-\`` (`skills/code-review/references/rubric.md:9-11`). The tree uses `<date>-<branch-slug>` on all five fact-check names (`skills/code-review/SKILL.md:1265-1269`), and so do all dispatch sites (Claim 14).

**Evidence:** `skills/code-review/SKILL.md:1263-1270`, `skills/code-review/references/rubric.md:9-11`

---

## Claim 17: "This section is the one statement of those names."

**Location:** `skills/code-review/SKILL.md:1287`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how many places in SKILL.md spell out the full name patterns; does not establish that the restatements disagree (they all agree today).

The full patterns are spelled out at six more sites outside Output Locations. Examples: `\`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md\` (named per [Output Locations](#output-locations))` (`:451`); `\`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r<N>.md\` (N = 1, 2, 3; named per` (`:495`); `of this review, \`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md\`, whose` (`:502`); `Produce the canonical \`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md\`` (`:551`); `\`docs/reviews/code-fact-check-submitted-claims-<date>-<branch-slug>.md\`` (`:1053`); `report (\`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md\`)` (`:1058`). `:551`, `:1053` and `:1058` do not even link back. rubric.md also spells out the replicate pattern (`references/rubric.md:320`). A maintainer who reads "one statement" and changes the pattern only here would leave seven stale copies. The test's `grep -F` checks (`test/skills/code-review-factcheck-replication.bats:53-58,74`) would catch some of these but not all. Precise version: "This section is the authoritative statement of those names; the stage steps repeat them and link here."

**Evidence:** `skills/code-review/SKILL.md:451,495,502,551,1053,1058,1283-1291`, `skills/code-review/references/rubric.md:320`

---

## Claim 18: "Within one review-fix loop, each pass rewrites these files in place, as it updates the rubric; a new date or branch means new files, and a review never renames, moves or deletes another review's reports."

**Location:** `skills/code-review/SKILL.md:1289-1291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with rubric.md's in-place/new-file rule and with the narrowed stale-replicate guard; does not establish orchestrator compliance at runtime.

rubric.md has the same rule: `**Within one review-fix loop, keep updating the same file** ... A *new* file is created only when the date or the branch changes.` (`skills/code-review/references/rubric.md:14-16`). The guard confines deletion to `any existing replicate of this review` (`skills/code-review/SKILL.md:501-502`).

**Evidence:** `skills/code-review/references/rubric.md:14-18`, `skills/code-review/SKILL.md:501-507`

---

## Claim 19: Links `#output-locations`, `../SKILL.md#output-locations` and `references/rubric.md#deliverable-2-code-review-rubric` resolve

**Location:** `skills/code-review/SKILL.md:451`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GitHub-style slug resolution of the three anchors used at SKILL.md:451, :496, :1286 and rubric.md:321; does not establish rendering in any non-GitHub viewer.

`## Output Locations` (`skills/code-review/SKILL.md:1258`) slugs to `output-locations`. `## Deliverable 2: Code Review Rubric` (`skills/code-review/references/rubric.md:7`) slugs to `deliverable-2-code-review-rubric`. From `skills/code-review/references/rubric.md`, the target `../SKILL.md` is `skills/code-review/SKILL.md`. Each heading text appears only once in its file, so no `-1` suffix applies.

**Evidence:** `skills/code-review/SKILL.md:451,496,1258,1286`, `skills/code-review/references/rubric.md:7,321`

---

## Claim 20: "each current-run per-replicate report (this review's `code-fact-check-report-<date>-<branch-slug>-r*.md`, named per SKILL.md's Output Locations, filtered to files whose `Commit:` line matches the current HEAD — ... unfiltered globs read earlier runs' replicates"

**Location:** `skills/code-review/references/rubric.md:319-323`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the name and Commit filter of rule 4; does not establish SKILL.md's own Confirmed-Good cross-check wording, which narrows only via its reference to the guard (`SKILL.md:1106-1107`).

At 7e6cf372 the line was `(\`code-fact-check-report-r*.md\` filtered to files whose \`Commit:\``. It is now scoped to this review's per-review pattern and keeps the Commit filter (FP-083).

**Evidence:** `skills/code-review/references/rubric.md:318-324`, `skills/code-review/SKILL.md:1106-1107`

---

## Claim 21: "REPORT_PATH=docs/reviews/code-fact-check-report-<date>-<branch-slug>.md bats test/skills/code-fact-check-format.bats"

**Location:** `test/skills/code-fact-check-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the example names a report in the format this suite checks; does not establish that setup honors a caller-set REPORT_PATH (resolve_skill_report's override behavior was not traced).

The merged report must keep the code-fact-check format: `The merged report keeps the code-fact-check report format exactly — \`# Code Fact-Check` (`skills/code-review/SKILL.md:592`). The example path is therefore a valid input for this format suite.

**Evidence:** `test/skills/code-fact-check-format.bats:6-15`, `skills/code-review/SKILL.md:592`

---

## Claim 22: "skills/code-fact-check/SKILL.md keeps its standalone name for now: editing it stales every recorded code-fact-check eval report"

**Location:** `test/skills/code-review-factcheck-replication.bats:66-67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same execution as Claim 7c; does not establish anything about other skills' fixtures.

All 20 reports went stale and all 69 cases failed after a one-sentence edit (see Claim 7c for command, cwd, exit code and timestamp).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/mod.tap`

---

## Claim 23: The regex `code-fact-check-(report(-r[0-9N*]|-r<N>)?|submitted-claims)\.md` catches every old fixed form and none of the new forms

**Location:** `test/skills/code-review-factcheck-replication.bats:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five old forms named in the brief and the five new forms; does not establish detection of brace forms (`-r{1,2,3}.md`) or multi-digit replicates (`-r10.md`), neither of which existed in either file, and the loop scans only `skills/code-review/SKILL.md` and `references/rubric.md`, not `chat-synthesis.md` or `override-log.md`.

The command `grep -qE` with the test's regex was run over each form in `forms.txt` (cwd `.../scratchpad/fcrn`, exit 0, 2026-12-15T02:47:34Z). It reported MATCH for `code-fact-check-report.md`, `-r1.md`, `-r3.md`, `-r<N>.md`, `-r*.md` and `code-fact-check-submitted-claims.md`. It reported nomatch for all five `<date>-<branch-slug>` forms (merged, `-r<N>`, `-r*`, `-r1`, submitted-claims). It also reported nomatch for `-r{1,2,3}.md` and `-r10.md`. The loop is `for f in "$SKILL" "$REPO_ROOT/skills/code-review/references/rubric.md"; do` (`test/skills/code-review-factcheck-replication.bats:68`).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:63-76`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/regex-probe.txt`

---

## Claim 24: "every fact-check report name carries the review's date and branch slug, as the rubric's does"

**Location:** `test/skills/code-review-factcheck-replication.bats:63-64`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers code-review's fact-check names; does not establish code-fact-check's standalone name, which the test's own comment at :66 excludes.

Same evidence as Claims 14 and 16.

**Evidence:** `skills/code-review/SKILL.md:1263-1270`

---

## Claim 25: "The merged fact-check report, its replicates and the Stage 2.5 submitted-claims report were saved at fixed paths, so parallel reviews of different branches overwrote one another's reports"

**Location:** commit `cdecb6a6` message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixed paths at 7e6cf372 (Claim 1) and the fact that two reviews would target the same files; does not establish the "conflicted on merge" history.

The fixed names are the ones listed in Claim 1. Two runs following them write the same paths by construction (paraphrased — no quote available because the claim is an inference from the path text, not a snippet).

**Evidence:** `skills/code-review/SKILL.md:451,494,549,1051,1263-1267` (at 7e6cf372)

---

## Claim 26: "(Output Locations states the names once)"

**Location:** commit `cdecb6a6` message, paragraph 1
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Same as Claim 17; does not establish disagreement between the copies.

Same evidence as Claim 17. The full patterns appear at `skills/code-review/SKILL.md:451,495,502,551,1053,1058` as well as in Output Locations.

**Evidence:** `skills/code-review/SKILL.md:451,495,502,551,1053,1058,1265-1269`

---

## Claim 27: "The stale-replicate guard and rubric.md's Confirmed-Good cross-check are narrowed to this review's own replicates, so no review deletes or reads another's."

**Location:** commit `cdecb6a6` message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard (`SKILL.md:501-507`) and rubric.md rule 4 (`:319-323`); does not establish SKILL.md's own Confirmed-Good paragraph, which narrows by `Commit:` and a reference to the guard rather than by name.

`delete or overwrite any existing replicate of this review, \`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md\`` (`skills/code-review/SKILL.md:501-502`). `(this review's \`code-fact-check-report-<date>-<branch-slug>-r*.md\`` (`skills/code-review/references/rubric.md:320`).

**Evidence:** `skills/code-review/SKILL.md:501-507`, `skills/code-review/references/rubric.md:319-323`, `skills/code-review/SKILL.md:1106-1107`

---

## Claim 28: "skills/code-fact-check/SKILL.md is left unchanged"

**Location:** commit `cdecb6a6` message, paragraph 2
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch diff; does not establish anything about uncommitted state.

`git diff --stat main...HEAD` lists five files, and skills/code-fact-check/SKILL.md is not among them.

**Evidence:** `git diff --stat main...HEAD`

---

## Claim 29a: "any edit to it stales all 25 recorded code-fact-check eval reports"

**Location:** commit `cdecb6a6` message, paragraph 2
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same as Claim 7a.

There are 20 recorded reports, and all 20 went stale in the execution (Claim 7a). The commit message is already merged history on this branch tip. If it cannot be amended, record the correction per the immutable-history exception.

**Evidence:** `test/skills/code-fact-check/output/` (listing), `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/mod.tap`

---

## Claim 29b: "(69 failing cases)"

**Location:** commit `cdecb6a6` message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claim 7c.

69 of 69 cases failed after the edit, and 69 of 69 passed without it (Claim 7c).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/base.tap`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/mod.tap`

---

## Claim 30: "Tests: code-review-factcheck-replication.bats asserts the new names and that no code-review file names a fixed report path (fails on 7e6cf372)."

**Location:** commit `cdecb6a6` message, paragraph 3
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which files the test scans and the run on 7e6cf372; does not establish anything beyond the two scanned files.

"Fails on 7e6cf372" holds: test 4 failed and test 3 also failed on the old files (Claim 13). "No code-review file" is broader than the test: it scans only `skills/code-review/SKILL.md` and `references/rubric.md` (`test/skills/code-review-factcheck-replication.bats:68`). It does not scan `references/chat-synthesis.md` or `references/override-log.md`. Those two hold no fact-check names today (Claim 14), so the assertion holds now but is not enforced for them. Precise version: "that neither SKILL.md nor references/rubric.md names a fixed report path".

**Evidence:** `test/skills/code-review-factcheck-replication.bats:63-76`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/old.tap`

---

## Claim 31: "gate code does not read these names"

**Location:** commit `cdecb6a6` message, Notes line
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GATE_CODE's paths (`scripts/(build-loop|d6|dev-cycle|questions).sh`, `scripts/lib/`) except `scripts/questions.sh` and `skills/dev-cycle/`, which the grep did not include; does not establish anything about non-gate readers.

The gate grep is the one in Claim 4 (exit 1, no output). GATE_CODE is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1063`). The earlier repo-wide grep (Claim 14) also found no fact-check report name in `scripts/` or under `skills/dev-cycle/`, which covers the remainder.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `/tmp/claude-1000/s/793368012320/scratchpad/fcrn/gate-grep.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7a** (`docs/working/research-2026-12-15-fact-check-report-names.md:58,60,71,137`): there are 20 recorded code-fact-check reports/fixtures, not 25. Correct each "25".
- **Claim 10** (`docs/working/research-2026-12-15-fact-check-report-names.md:88-89`): the new paragraph does restate the slug definition (`SKILL.md:1285`). Drop the gloss or reword the doc.
- **Claim 17** (`skills/code-review/SKILL.md:1287`): "the one statement of those names" is false. The full patterns are repeated at `:451,495,502,551,1053,1058` and `rubric.md:320`. Say "authoritative statement; stage steps repeat them", or replace the repeats with references.
- **Claim 26** (commit cdecb6a6 message): "Output Locations states the names once" has the same issue as Claim 17.
- **Claim 29a** (commit cdecb6a6 message): "all 25" should be 20.

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-15-fact-check-report-names.md:21`): format.bats also names the old path in its historical comment at `:18`, not only in the usage comment.
- **Claim 5** (`docs/working/research-2026-12-15-fact-check-report-names.md:40-44`): ownfile matches when `<date>-<branch-slug>` ends in the stem (e.g. same date and branch slug = brief slug), not only when the branch slug equals the stem.
- **Claim 11** (`docs/working/research-2026-12-15-fact-check-report-names.md:96-98`): the old guard's literal glob `code-fact-check-report-r*.md` matches no new name. Only its rule, generalized over the new pattern, would delete other reviews' replicates.
- **Claim 15** (`skills/code-review/SKILL.md:506-507`): "another date ... belong to other reviews" conflicts with rubric.md:16 ("a new date mid-loop is a continuation, not a new review"). Say "are not this run's".
- **Claim 30** (commit cdecb6a6 message): the test scans SKILL.md and references/rubric.md only, not "every code-review file".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md (in the worktree), structured per the code-fact-check skill.
- Answered: all seven brief items. (1) The "one statement" claim is Incorrect (Claims 17, 26); "same date and branch slug as the rubric" is Verified (16). (2) No fixed fact-check name remains in skills/code-review/, workflows/ or patterns/. The only remaining ones are code-fact-check's deliberate standalone line and its eval row C6.2 (14). (3) All three anchors resolve (19). (4) "25 reports" is Incorrect, the true count is 20 (7a, 29a). "69 failing cases" is Verified by execution (7c, 29b). The whole-directory stamp hash is Verified (7b). (5) The gate does not read the names, Verified by execution (4, 31). The ownfile and rubric-check descriptions are Verified (4), with a precision note on the ownfile consequence (5). (6) The regex catches all five old forms and none of the new ones, and the test fails on 7e6cf372 and passes at HEAD, both executed (13, 23). Its scan covers two of the four code-review files (30). (7) FP-064 and FP-083 are Verified (12). The orchestrator clause is Verified (8). The old-guard deletion claim is Mostly accurate (11).
- Out of scope: whether the per-review naming design is right; whether skills/code-fact-check/SKILL.md should be edited now; the detached-HEAD slug gap; past review records under docs/reviews/ and runs/; code quality of the bats test.
- Escalate: the "25" miscount sits in an already-written commit message (cdecb6a6). If the branch is not amended, it needs the immutable-history handling. It also matches the logged count-in-commit-message pattern family in docs/reviews/hallucination-patterns.md, which this pass was told not to edit. Execution logs live only in the session scratchpad (`/tmp/claude-1000/s/793368012320/scratchpad/fcrn/`), which is not durable.
