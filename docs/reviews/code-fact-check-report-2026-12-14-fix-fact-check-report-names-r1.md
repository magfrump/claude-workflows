Commit: 8f66744b

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-fact-check-report-names (claude-workflows)
**Scope:** branch diff `git diff main...HEAD` (fix/fact-check-report-names, HEAD 8f66744b) plus commit messages `git log main..HEAD` (cdecb6a6, 2e0e581a, 8f66744b); review records under docs/reviews/ checked only where other files rely on them
**Checked:** 2026-12-14
**Total claims checked:** 29
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Execution logs (outside the worktree, by instruction): `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/`. All executed checks ran on `git archive 8f66744b` copies under `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/{head,old,mid,edit}`; `old` and `mid` have `skills/code-review/SKILL.md` and `references/rubric.md` replaced by 7e6cf372's and cdecb6a6's; `edit` has one comment line appended to `skills/code-fact-check/SKILL.md`. No process is left running.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 real entries). Claim 14's miscount (25 vs 20) resembles the logged "count claimed in a commit tally but the file holds fewer" entries (`"mode1-equiv 33" claimed in commit 37c5ea9's test tally…`); it is a miscount, not a fabricated symbol, so it does not qualify for the log.

---

## Claim 1: "Commit cdecb6a6's message says any edit to skills/code-fact-check/SKILL.md stales all 25 recorded eval reports; there are 20"

**Location:** `docs/reviews/override-log.md:1132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's description of cdecb6a6's message and the count of 20; does not establish whether the override-log row grammar is gate-valid.
**Legibility-target:** for-orchestrator-synthesis

cdecb6a6's message: `any edit to it stales all 25 recorded code-fact-check eval reports (69 failing cases)` (`git show cdecb6a6`, body line 10). The output directory holds 20 reports and 20 stamps (paraphrased — no quote available because the claim covers a directory listing: `ls test/skills/code-fact-check/output | grep -c '\.report\.md$'` → 20, `\.stamp$` → 20).

**Evidence:** `docs/reviews/override-log.md:1132`, `test/skills/code-fact-check/output/`

---

## Claim 2: "Commit cdecb6a6's message says Output Locations states the names once; the stage steps restate them"

**Location:** `docs/reviews/override-log.md:1133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's two factual halves; does not establish that these are the only wrong claims in cdecb6a6's message (see Claim 24).
**Legibility-target:** for-orchestrator-synthesis

cdecb6a6 says `(Output Locations states the names once)`; the stage steps name the files in full at `skills/code-review/SKILL.md:451`, `:495`, `:502`, `:553`, `:1055`, `:1060` and `references/rubric.md:320` (see Claim 19 for the quotes).

**Evidence:** `docs/reviews/override-log.md:1133`, `skills/code-review/SKILL.md:451-1060`

---

## Claim 3: "`skills/code-review/SKILL.md` names five fixed paths: the merged report ... (Stage 1 loop-pass k=1 paragraph, 'Merging replicate verdicts', Stage 2.5 step 4, Output Locations tree), the replicates `-r1/-r2/-r3.md` (Stage 1 step 4, the stale-replicate guard, the tree), and `code-fact-check-submitted-claims.md` (Stage 2.5 step 3, the tree). Its own Output Locations prose says prior reviews' artifacts are never overwritten"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:9-15`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every fixed-name site in 7e6cf372's SKILL.md and the "never overwritten" sentence; does not establish the absence of fixed names outside skills/code-review, workflows/, patterns/.
**Legibility-target:** for-orchestrator-synthesis

The new bats test, run against 7e6cf372's skill files, lists exactly these sites: `SKILL.md:451 ... code-fact-check-report.md`, `:494 ... -r<N>.md`, `:501 ... -r*.md`, `:549 ... code-fact-check-report.md`, `:1051 ... submitted-claims.md`, `:1056 ... code-fact-check-report.md`, `:1263-1267` (tree) (`logs/old.out`, test 4). The sentence still stands at HEAD: `Prior artifacts from an *earlier review* are never overwritten — date-stamping (below) keeps them.` (`skills/code-review/SKILL.md:1262`).

Command: `timeout 300 bats test/skills/code-review-factcheck-replication.bats`; cwd `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/old`; exit 1; 2026-12-15T02:57:52Z.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/old.out`, `skills/code-review/SKILL.md:1262`

---

## Claim 4: "Tests naming the old paths: ... `code-fact-check-format.bats` (its usage comment, plus a historical comment at :18 ...), and the eval doc `test/skills/code-fact-check/eval-criteria.md` (C6.2). Comments in `test/cc-push.bats` and `test/cc-isolated-functions.bats` cite historical reports"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:20-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed files and lines; does not establish that no other test names the old paths (an `rg` over the repo excluding records found none).

`# Known-nonconformant committed report. docs/reviews/code-fact-check-report.md as` (`test/skills/code-fact-check-format.bats:18`); `| C6.2 | (any standalone run) | Report saved to \`docs/reviews/code-fact-check-report.md\` |` (`test/skills/code-fact-check/eval-criteria.md:64`); `# --- Iteration-3 fact-check regressions (docs/reviews/code-fact-check-report-r{1,2,3}.md` (`test/cc-push.bats:197`); `test/cc-isolated-functions.bats:2020`, `:2338`, `:2782` cite `code-fact-check-report-r{1,2,3}.md` at named commits.

**Evidence:** `test/skills/code-fact-check-format.bats:7,18`, `test/skills/code-fact-check/eval-criteria.md:64`, `test/cc-push.bats:197`, `test/cc-isolated-functions.bats:2020,2338,2782`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Prior art in `docs/reviews/`: loops that worked around the clash used `code-fact-check-report-<date>-<unit>[-final][-rN].md`, the replicate suffix last."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:29-30`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the suffix-last placement in prior-art names; does not establish that every workaround carried a date.
**Legibility-target:** for-author

Suffix-last holds (`code-fact-check-report-2026-10-15-rebuild-hint-final-r1.md`, `code-fact-check-report-2026-12-09-first-open-host-tool-p5-r3.md`), but several workarounds carry no date: `code-fact-check-report-review-fix-discipline-final-r2.md` and `code-fact-check-report-build-loop-u2b3b2a.md` with `-final-r1/-r2/-r3.md` (named in `docs/working/merge-msg-build-loop-u2b3b2a.md:60`). Precise version: "`code-fact-check-report-[<date>-]<unit>[-final][-rN].md`".

**Evidence:** `docs/reviews/` listing, `docs/working/merge-msg-build-loop-u2b3b2a.md:60`

---

## Claim 6: "`rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` prints nothing."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:34-35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers literal mentions in the gate files named; does not establish that no gate code reads these files by a computed name or a broad `docs/reviews/*.md` glob (Claim 7 covers the reads that exist).
**Legibility-target:** for-orchestrator-synthesis

Command run verbatim; cwd `/workspace/.worktrees/wt-2026-12-15-fact-check-report-names` (read-only grep); exit 1, no output; 2026-12-15T02:58Z. (paraphrased — no quote available because the claim covers absence of matches; captured output is empty.)

**Evidence:** `scripts/build-loop.sh`, `scripts/lib/`, `scripts/d6.sh`, `scripts/dev-cycle.sh`

---

## Claim 7: "`scripts/lib/rubric-check.sh` reads only rubric files (`([^/]*-)?code-review-rubric[^/]*\.md`); `scripts/build-loop.sh` reads `docs/reviews/override-log.md` (UNION_LOGS); `ownfile` ... treats an added `docs/reviews/STEM.md` or `NAME-STEM.md` as a brief's own file"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:36-42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named readers; does not establish that no other gate path enumerates `docs/reviews/` (an `rg 'docs/reviews'` over the gate files found only these lines).
**Legibility-target:** for-orchestrator-synthesis

`"$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue` (`scripts/lib/rubric-check.sh:289`); `UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")` (`scripts/build-loop.sh:1473`); `[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]` (`scripts/lib/dev-cycle-read.sh:1053`).

**Evidence:** `scripts/lib/rubric-check.sh:289`, `scripts/build-loop.sh:1473`, `scripts/lib/dev-cycle-read.sh:1049-1054`

---

## Claim 8: "on a self-merge brief, `ownfile` accepts a review file only if it ends in `-<brief stem>.md` ... its replicates never are. ... review-policy briefs (like this one) are not floored."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:44-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `ownfile`'s match and the brief's `Policy: review`; does not establish the floor's call path in build-loop.sh (read only via `floor()`'s header, "The self-merge floor").
**Legibility-target:** for-orchestrator-synthesis

`ownfile` (`scripts/lib/dev-cycle-read.sh:1053`, quoted in Claim 7) also accepts the bare `STEM.md`, which no fact-check name can equal, so "ends in `-<brief stem>.md`" is exact for these files. A replicate ends `-rN.md`; a brief stem `YYYY-MM-DD-slug` would have to end in `-rN` for it to match (paraphrased — no quote available because this is inferred from the stem format stated at `dev-cycle-read.sh:1042-1043`). The brief reads `Policy: review` (`docs/working/briefs/2026-12-15-fact-check-report-names.md:28`) and `floor()` is documented as `# The self-merge floor (plan D5 items 1-4)` (`scripts/lib/dev-cycle-read.sh:1063`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054,1063-1098`, `docs/working/briefs/2026-12-15-fact-check-report-names.md:28`

---

## Claim 9: "`docs/decisions/001-code-fact-checking.md:51` says the output is 'a Markdown report in `docs/reviews/code-fact-check-report.md`'"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:54-55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line number and text; does not establish whether a dated note is warranted (owner's call).
**Legibility-target:** for-orchestrator-synthesis

`**Output:** Markdown report in \`docs/reviews/code-fact-check-report.md\`, same structure as FC report` (`docs/decisions/001-code-fact-checking.md:51`).

**Evidence:** `docs/decisions/001-code-fact-checking.md:51`

---

## Claim 10: "every recorded code-fact-check eval report (`test/skills/code-fact-check/output/*.report.md`, 20 fixtures) carries a `.stamp` with the hash of the whole `skills/code-fact-check/` directory (`report_stamp` ...). Any edit to that SKILL.md makes all 20 stale, and `check_report_stamp` fails them: 69 failing cases across `code-fact-check-eval.bats`, `code-fact-check-edge-cases.bats` and `code-fact-check-format.bats`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:62-67`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stamp mechanism, the fixture count and the failing-case count for a one-line SKILL.md edit; does not establish that every one of the 69 fails for the stamp reason alone (all 69 fail; the 69 pass at HEAD).
**Legibility-target:** for-orchestrator-synthesis

`printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"` (`test/skills/runner-contract.bash:225`), with `_stamp_hash_path` hashing every regular file of a directory (`runner-contract.bash:163-179`); `check_report_stamp` returns 1 when the `skill` line differs (`:262-270`). Executed:

- `timeout 500 bats test/skills/code-fact-check-eval.bats test/skills/code-fact-check-edge-cases.bats test/skills/code-fact-check-format.bats`; cwd `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/head`; exit 0; 2026-12-15T02:58:11Z; 69 ok, 0 not ok.
- Same command; cwd `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/edit` (one line appended to `skills/code-fact-check/SKILL.md`); exit 1; 2026-12-15T02:58:22Z; 69 not ok.

**Evidence:** `test/skills/runner-contract.bash:163-179,223-270`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/stamp-head.out`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/stamp-edit.out`

---

## Claim 11: "Regenerating needs about 20 live `claude -p` runs, which constraint H3 (verification is hermetic, no live `claude`) keeps out of a build loop"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:68-69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H3's wording and the one-run-per-fixture count; does not establish the cost of a run.
**Legibility-target:** for-orchestrator-synthesis

`H3: Every behavioural change is verifiable inside the sandbox with hermetic tests (no network, no live \`claude\`, ...)` (`docs/constraints.md:9`); 20 fixtures (Claim 1).

**Evidence:** `docs/constraints.md:9`

---

## Claim 12: "the owner's Q-328 [3] answer ('fix first, merge later': do not land a red health check) ... replicates save where the orchestrator says (code-fact-check's 'When run via an orchestrator' clause)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:78-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the archived answer and option text and the code-fact-check clause; does not establish that Q-328 binds this case (that is the doc's argument, not a fact).
**Legibility-target:** for-orchestrator-synthesis

`Q-328: [3]` and `| **[3] Fix first, merge later** | The branch waits; the F2–F7 fixes are briefed and merged first, then this lands green |` (`docs/working/questions-archive.md:8512-8529`); the entry's question is whether to merge reports that turn "every health check" red. `When run via an orchestrator, the orchestrator specifies the output path` (`skills/code-fact-check/SKILL.md:480`).

**Evidence:** `docs/working/questions-archive.md:8510-8530`, `skills/code-fact-check/SKILL.md:477-481`

---

## Claim 13: Options table [1] edit and land red / [2] leave it (pick) / [3] edit and regenerate

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:71-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual cells (69 red cases, ~20 runs, standalone still writes a fixed name at `skills/code-fact-check/SKILL.md:477`); does not judge the pick.
**Legibility-target:** for-orchestrator-synthesis

`When run standalone, save your report as \`docs/reviews/code-fact-check-report.md\`` (`skills/code-fact-check/SKILL.md:477`); counts per Claims 10-11.

**Evidence:** `skills/code-fact-check/SKILL.md:477`

---

## Claim 14: "FP-064 (rubric overwritten each run destroyed prior findings; fixed by date-stamping the rubric) ... FP-083 (stale replicate matched by a bare glob)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:110-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two library entries' symptoms; does not establish what fix commit 5aed5d6 made beyond the entry's `fix:invalidate-state` tag.
**Legibility-target:** for-orchestrator-synthesis

`- **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings cause:artifact-lifecycle fix:invalidate-state ref:5aed5d6` (`docs/failure-patterns.md:206`); `- **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob` (`docs/failure-patterns.md:225`).

**Evidence:** `docs/failure-patterns.md:206,225`

---

## Claim 15: "each current-run per-replicate report** (this review's `code-fact-check-report-<date>-<branch-slug>-r<N>.md`, N = 1, 2, 3, ... filtered to files whose `Commit:` line matches the current HEAD — the directory is git-tracked, so unfiltered globs read earlier runs' replicates"

**Location:** `skills/code-review/references/rubric.md:319-323`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers rule 4's file selection (three exact names, Commit-filtered) and its agreement with the guard and rubric.md:16; does not establish that any reader still globs.
**Legibility-target:** for-author

The selection names three exact files and keeps the Commit filter, which still matters (an earlier pass of the same date and branch leaves same-named replicates with another `Commit:`). The justification clause still argues from "unfiltered globs", a selection the rule no longer uses; the guard keeps a twin, `downstream steps that glob \`r*.md\` would silently read another run's observations` (`skills/code-review/SKILL.md:506-507`). Precise version: "same-named replicates from an earlier pass of this review stay in the git-tracked directory". Consistency with rubric.md:16 holds: `A new date mid-loop is a continuation, not a new review: the new file copies the \`Commit:\` stamp` — a new dated rubric means new-dated replicate names, and rule 4 reads only the current names.

**Evidence:** `skills/code-review/references/rubric.md:16,319-323`, `skills/code-review/SKILL.md:506-507`

---

## Claim 16: "saving its report directly as this review's canonical merged report `docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` (named per Output Locations)"

**Location:** `skills/code-review/SKILL.md:450-451`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the k=1 loop-pass name; does not establish how a loop pass picks `<date>` when the loop spans days (governed by rubric.md:16).
**Legibility-target:** for-orchestrator-synthesis

Quoted as the claim; identical form to the tree at `:1267`.

**Evidence:** `skills/code-review/SKILL.md:450-451,1267`

---

## Claim 17: "Instruct the agent to save its report as `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r<N>.md` (N = 1, 2, 3; named per Output Locations)"

**Location:** `skills/code-review/SKILL.md:494-497`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replicate path form; does not establish that the per-replicate path remains the only prompt difference in practice.
**Legibility-target:** for-orchestrator-synthesis

Matches tree lines `:1268-1270` (`code-fact-check-report-<date>-<branch-slug>-r1.md` …).

**Evidence:** `skills/code-review/SKILL.md:494-497,1268-1270`

---

## Claim 18a: "delete or overwrite any existing replicate of this review, `...-<date>-<branch-slug>-r1.md`, `-r2.md` or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`)"

**Location:** `skills/code-review/SKILL.md:501-504`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three exact names and the `fix-foo-retry` example (`code-fact-check-report-<d>-fix-foo-retry.md` matches `code-fact-check-report-<d>-fix-foo-r*.md`); does not establish that exact names avoid every cross-branch collision (see Claim 21).
**Legibility-target:** for-orchestrator-synthesis

Quoted as the claim. The test asserts no `<branch-slug>-r*` remains: `hits=$(grep -rnF -- '<branch-slug>-r*' "$REPO_ROOT/skills/code-review" || true)` (`test/skills/code-review-factcheck-replication.bats:77`).

**Evidence:** `skills/code-review/SKILL.md:501-504`, `test/skills/code-review-factcheck-replication.bats:76-78`

---

## Claim 18b: "Replicate files under any other name are not this pass's: never delete, overwrite or read them."

**Location:** `skills/code-review/SKILL.md:508-509`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with rubric.md:16 (a new date mid-loop is a continuation with new files) and rule 4 (reads only the three current names); does not establish behaviour on a detached HEAD (no slug defined; research doc's open gap).
**Legibility-target:** for-orchestrator-synthesis

Pass 1's A5 wording ("another date belongs to other reviews") is gone; the new sentence claims only that other names are not *this pass's*, which a mid-loop continuation (`rubric.md:16`, quoted in Claim 15) does not contradict: the prior date's replicates belong to an earlier pass.

**Evidence:** `skills/code-review/SKILL.md:501-512`, `skills/code-review/references/rubric.md:16`

---

## Claim 19: "the stage steps that write and read these files use the same names"

**Location:** `skills/code-review/SKILL.md:1285-1288`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every site in skills/code-review/ that names a fact-check report path (enumerated by `rg`); does not establish that steps referring to "the merged report" without a path resolve it the same way (they name no path).
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'code-fact-check-report|code-fact-check-submitted'` over the repo, excluding records, hits only these forms: `:451` `code-fact-check-report-<date>-<branch-slug>.md`; `:495` `...-<date>-<branch-slug>-r<N>.md`; `:502` `...-<date>-<branch-slug>-r1.md`; `:553` `...-<date>-<branch-slug>.md`; `:1055` `code-fact-check-submitted-claims-<date>-<branch-slug>.md`; `:1060` `...-<date>-<branch-slug>.md`; `rubric.md:320` `...-<date>-<branch-slug>-r<N>.md`; tree `:1267-1271` the same forms. The sentence's link text resolves: `references/rubric.md#deliverable-2-code-review-rubric` matches the heading `## Deliverable 2: Code Review Rubric` (`rubric.md:7`).

**Evidence:** `skills/code-review/SKILL.md:451,495,502,553,1055,1060,1267-1271`, `skills/code-review/references/rubric.md:7,320`

---

## Claim 20: "Within one review-fix loop, each pass rewrites these files in place, as it updates the rubric; a new date or branch means new files"

**Location:** `skills/code-review/SKILL.md:1289-1291`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rubric.md:14-16; does not establish what a pass does with the previous date's fact-check files (the rubric copies the `Commit:` stamp; nothing is said for fact-check files, which need none).
**Legibility-target:** for-orchestrator-synthesis

`**Within one review-fix loop, keep updating the same file** ... A *new* file is created only when the date or the branch changes.` (`skills/code-review/references/rubric.md:14-16`).

**Evidence:** `skills/code-review/references/rubric.md:14-16`, `skills/code-review/SKILL.md:1285-1293`

---

## Claim 21: "a review never renames, moves or deletes another review's reports" (with the guard's "those three names exactly")

**Location:** `skills/code-review/SKILL.md:1291-1292`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's exact-name match against the `-r*`-prefix class; does not establish freedom from exact-name collisions between branch slugs.
**Legibility-target:** for-author

The exact names still collide when another branch's slug is this one's plus `-r1`, `-r2` or `-r3` on the same date: branch `fix/foo-r1` writes its merged report as `code-fact-check-report-<d>-fix-foo-r1.md` (form at `:1267`), which is byte-identical to `fix/foo`'s replicate `code-fact-check-report-<d>-fix-foo-r1.md` (form at `:1268`), so `fix/foo`'s guard deletes it when its `Commit:` differs (paraphrased — no quote available because this is a string comparison of two name templates). Same family as pass 1's deferred C3 (slug non-uniqueness). Precise version: "never ..., unless two branches' slugs map to the same name (see C3)".

**Evidence:** `skills/code-review/SKILL.md:501-512,1267-1268,1291-1292`

---

## Claim 22: Stage 2.5 steps 3 and 4 name `code-fact-check-submitted-claims-<date>-<branch-slug>.md` and append to `code-fact-check-report-<date>-<branch-slug>.md`

**Location:** `skills/code-review/SKILL.md:1055,1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two names; does not establish Stage 2.5's numbering behaviour.
**Legibility-target:** for-orchestrator-synthesis

`` `docs/reviews/code-fact-check-submitted-claims-<date>-<branch-slug>.md` with a `Commit: <current HEAD short`` (`:1055`); ``report (`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md`), preserving`` (`:1060`).

**Evidence:** `skills/code-review/SKILL.md:1052-1062`

---

## Claim 23: The new test "no fact-check report is saved under a fixed, per-repo name" catches the old forms, passes at HEAD and fails on 7e6cf372's skill files (also: "skills/code-fact-check/SKILL.md keeps its standalone name for now: editing it stales every recorded code-fact-check eval report")

**Location:** `test/skills/code-review-factcheck-replication.bats:63-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fixed names of the forms `report.md`, `report-r[0-9N*].md`, `report-r<N>.md`, `report-r{..}.md`, `submitted-claims.md` and the literal `<branch-slug>-r*` in skills/code-review, workflows, patterns; does not catch other fixed forms (e.g. `code-fact-check-report-final.md`) or files outside those three trees.
**Legibility-target:** for-orchestrator-synthesis

`hits=$(grep -rnE 'code-fact-check-(report(-r[0-9N*]|-r<N>|-r\{[0-9,]*\})?|submitted-claims)\.md'` (`:71`). Executed (`timeout 300 bats test/skills/code-review-factcheck-replication.bats`):

- cwd `.../fcr-r1/head`; exit 0; 2026-12-15T02:57:51Z; 19/19 ok.
- cwd `.../fcr-r1/old` (7e6cf372 skill files); exit 1; 2026-12-15T02:57:52Z; tests 3 and 4 fail, test 4 listing all 12 old-name lines.
- cwd `.../fcr-r1/mid` (cdecb6a6 skill files), `-f 'fixed, per-repo'`; exit 1; 2026-12-15T02:58:00Z; fails on `open-ended replicate glob` at `rubric.md:320` and `SKILL.md:502`.

The comment's stale-reports claim is Claim 10's execution.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/head.out`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/old.out`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/mid.out`, `test/skills/code-review-factcheck-replication.bats:63-81`

---

## Claim 24: "The stale-replicate guard and rubric.md's Confirmed-Good cross-check are narrowed to this review's own replicates, so no review deletes or reads another's." (commit cdecb6a6)

**Location:** commit `cdecb6a6` message, paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim against cdecb6a6's own tree; does not concern HEAD, where 2e0e581a fixed the guard.
**Legibility-target:** for-author

At cdecb6a6 the guard read `` delete or overwrite any existing replicate of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md`, whose `Commit:` line does not match`` (`git show cdecb6a6:skills/code-review/SKILL.md:501-503`), and that glob also matches another branch's files (`fix-foo-retry` for `fix-foo`) — pass 1's rubric A1 found exactly this. So the "no review deletes ... another's" conclusion was false at that commit. Pass 1's fact-check verdicted this sentence Verified (pass-1 report, Claim 27), and 2e0e581a records only "Commit cdecb6a6's two wrong claims" as Accepted-immutable rows (`docs/reviews/override-log.md:1132-1133`); this third wrong claim has no row, unlike its siblings.

**Evidence:** `git show cdecb6a6:skills/code-review/SKILL.md` :501-507, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md` row A1, `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:488`, `docs/reviews/override-log.md:1132-1133`

---

## Claim 25: cdecb6a6 "Tests: code-review-factcheck-replication.bats asserts the new names and that no code-review file names a fixed report path (fails on 7e6cf372)" and "gate code does not read these names"; 2e0e581a A1/A2/A5/A3/A4/C1/C5 descriptions and "Adds this unit's pass-1 rubric and reports under per-review names"

**Location:** commits `cdecb6a6`, `2e0e581a` messages
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test claims (Claim 23's runs), the gate claim (Claim 6), and 2e0e581a's per-finding descriptions against its diff; does not cover 2e0e581a's Notes line (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

2e0e581a's stat adds `code-review-rubric-2026-12-14-fix-fact-check-report-names.md`, `code-fact-check-report-2026-12-14-fix-fact-check-report-names.md`, security and api-consistency reports of the same suffix, and the two override rows; the guard and rule 4 now name `-r1/-r2/-r3` exactly (Claims 15, 18a); the bats test scans `workflows/` and `patterns/` (`for d in "$REPO_ROOT/workflows" "$REPO_ROOT/patterns"`, `test/skills/code-review-factcheck-replication.bats:69`); the research doc says 20 and covers the slug gloss, `ownfile` and `:18` nuances (Claims 4, 8, 10).

**Evidence:** `git show --stat 2e0e581a`, `test/skills/code-review-factcheck-replication.bats:63-81`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r1/logs/old.out`

---

## Claim 26a: "C2-C4 deferred to the dev cycle (research doc, For the dev cycle)" — C2 and C4

**Location:** commit `2e0e581a` message, Notes line
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers C2 (date-only critic report names) and C4 (standalone code-fact-check name, decision 001); does not cover C3.
**Legibility-target:** for-orchestrator-synthesis

`Possible roadmap item (review pass 1, rubric C2): critic reports in code-review's Output Locations tree keep date-only names` and `Question to file (tentative pick taken): criterion 2 is not done` plus `Decision 001 line 51 names the old path` (research doc, "For the dev cycle").

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md:138-160`

---

## Claim 26b: "C2-C4 deferred to the dev cycle (research doc, For the dev cycle)" — C3

**Location:** commit `2e0e581a` message, Notes line
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether C3 is recorded in the research doc; does not judge whether C3 needs action.
**Legibility-target:** for-author

Rubric C3 is `Branch slugs are not unique (\`feat/x\` and \`feat-x\` map to the same names); inherited from the rubric's naming.` (pass-1 rubric, row C3, Status Deferred). `grep -niE 'unique|feat-x|feat/x|C3'` over the research doc finds nothing; "For the dev cycle" names only a detached-HEAD slug gap, a different gap (paraphrased — no quote available because the claim covers absence of matches). A reader following the commit to the research doc finds no C3 item for the cycle, so the deferral has no carrier. Claim 21's collision is the same family.

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md:138-160`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md` row C3

---

## Claim 27: "criterion 2 (code-fact-check standalone name) deferred as a tentative pick; question in the research doc." (commit 8f66744b) and its brief status change

**Location:** commit `8f66744b` message; `docs/working/briefs/2026-12-15-fact-check-report-names.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Notes line and the `Status: open` → `Status: done` diff; does not judge whether "done" fits a brief with criterion 2 unmet.
**Legibility-target:** for-orchestrator-synthesis

`Tentative pick [2]` and `Question to file (tentative pick taken): criterion 2 is not done.` (research doc, first design choice and "For the dev cycle"); diff `-Status: open` / `+Status: done`.

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md:78,140`, `docs/working/briefs/2026-12-15-fact-check-report-names.md:1`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24** (commit `cdecb6a6`): "so no review deletes or reads another's" was false at that commit (open `-r*` glob, rubric A1); pass-1 fact-check verdicted it Verified, and it has no Accepted-immutable override-log row like its two siblings. Add a third row.
- **Claim 26b** (commit `2e0e581a` Notes): says C2-C4 are deferred via the research doc's "For the dev cycle", but C3 (non-unique branch slugs) is not there. Add a C3 line to that section.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-15-fact-check-report-names.md:29-30`): prior-art workarounds do not all carry a date; `[<date>-]`.
- **Claim 15** (`skills/code-review/references/rubric.md:319-323`, with `SKILL.md:506-507`): justification still argues from globs that the exact-name rule no longer uses; the filter's real reason is same-named replicates from an earlier pass.
- **Claim 21** (`skills/code-review/SKILL.md:1291-1292`): exact names still collide when another branch's slug is this one's plus `-r1`/`-r2`/`-r3` (`fix/foo-r1`'s merged report equals `fix/foo`'s r1 replicate); same family as C3.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md (in the worktree), structured per the code-fact-check skill.
- Answered: yes — all five brief areas checked; the bats test, the 69-case stamp claim and the gate grep executed on archive copies.
- Out of scope: review records under docs/reviews/ beyond what the diff relies on; code-quality judgments; the merits of pick [2].
- Escalate: Claim 24 (a third wrong cdecb6a6 claim with no Accepted-immutable row; pass 1 marked it Verified) and Claim 26b (C3's deferral has no carrier in the research doc); Claim 21 is a low-stakes exact-name collision in C3's family.
