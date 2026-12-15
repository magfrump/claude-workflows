Commit: 8f66744b

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-fact-check-report-names`)
**Scope:** branch diff `git diff main...HEAD` (fix/fact-check-report-names, HEAD 8f66744b) and commit messages `git log main..HEAD` (cdecb6a6, 2e0e581a, 8f66744b); final confirming pass, replicate r2 of k=3
**Checked:** 2026-12-14
**Total claims checked:** 23
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Execution provenance: every executed check ran on `git archive 8f66744b` copies under
`/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/` (`head/`; `old/` = HEAD with
`skills/`, `workflows/`, `patterns/` replaced by 7e6cf372's; `mut*/` = mutated HEAD copies).
Captured output lives in `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/`.
Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`): the "25 eval
reports" miscount resembles the logged count-miscount family ("All 85 tests ... but the
suites hold 97", "2481 ok ... holds 2435"); no fabricated symbol found this pass.

---

## Claim 1: Two Accepted-immutable rows: cdecb6a6 says "all 25 recorded eval reports; there are 20 (fact-check pass 1 claim 29a; rubric A3)" and "Output Locations states the names once; the stage steps restate them (fact-check pass 1 claim 26; rubric A2)"

**Location:** `docs/reviews/override-log.md:1132-1133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two rows' factual content and cross-references (commit text, claim numbers, rubric IDs) and that the diff only appends; does not establish that these are the only cdecb6a6 message claims that were false (see Claim 20c).
**Legibility-target:** for-orchestrator-synthesis

The commit body of cdecb6a6 reads `any edit to it stales all 25 recorded code-fact-check eval reports (69 failing cases)` and `(Output Locations states the names once)` (`git log main..HEAD`, commit cdecb6a6). The pass-1 report has the cited headings: `## Claim 26: "(Output Locations states the names once)"` (`docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:472`) and `## Claim 29a: "any edit to it stales all 25 recorded code-fact-check eval reports"` (`:520`). The pass-1 rubric rows match: `| A2 | "This section is the one statement of those names" is false ... Same claim in commit cdecb6a6's message.` (`docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:22`) and `| A3 | Research doc and commit cdecb6a6 say 25 ... there are 20.` (`:23`). The diff adds two `+` lines and removes none (paraphrased — no quote available because the claim is about absence of `-` lines in `git diff main...HEAD -- docs/reviews/override-log.md`; count of removed lines = 0). The count 20 is confirmed in Claim 4.

**Evidence:** `docs/reviews/override-log.md:1132-1133`, `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:472`, `:520`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:22-23`

---

## Claim 2: "`rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` prints nothing ... Confirmed: the gate does not depend on the old names."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:31-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers literal name references in the four named gate paths and the three named readers (rubric-check regex, UNION_LOGS, ownfile); does not establish that no gate code reads `docs/reviews/` by a generic glob that would pick fact-check files up (none was found in the lines read, but not every `docs/reviews` reference in build-loop.sh was traced).
**Legibility-target:** for-orchestrator-synthesis

Executed: `rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh`, cwd `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/head`, exit 1 (no match), 2026-12-15T02:59Z (output was empty; command not separately logged — the exit code is the result). The other readers match the doc: `[[ ... "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue` (`scripts/lib/rubric-check.sh:289`); `UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")` (`scripts/build-loop.sh:1473`); and ownfile is keyed on the stem:

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

build-loop.sh's advisory rubric reader reads only names that `starts code-review-rubric or holds -code-review-rubric` (`scripts/build-loop.sh:528-529`).

**Evidence:** `scripts/lib/rubric-check.sh:289`, `scripts/build-loop.sh:528-529`, `scripts/build-loop.sh:1473`, `scripts/lib/dev-cycle-read.sh:1042-1054`

---

## Claim 3: "on a self-merge brief, `ownfile` accepts a review file only if it ends in `-<brief stem>.md` ... its replicates never are. The rubric has the same property today"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:41-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ownfile's name test for added `docs/reviews/` files (quoted in Claim 2) and the rubric parallel; does not establish "never" for a brief stem that itself ends in `-r1`/`-r2`/`-r3` (ownfile would then accept the replicate), which the brief-stem convention makes unlikely but does not forbid.
**Legibility-target:** for-orchestrator-synthesis

ownfile accepts `"$b" == "$2.md" || "$b" == *"-$2.md"` with status `A` (`scripts/lib/dev-cycle-read.sh:1053`). A merged name `code-fact-check-report-<date>-<branch-slug>.md` ends in `-<date>-<branch-slug>.md`, so it is own only when that tail ends in `-STEM.md`, as the doc's conditional says; a replicate ends `-rN.md`, which matches only if the stem ends in `-rN` (paraphrased — no quote available because this is string reasoning over the quoted pattern, not a code excerpt). The rubric `code-review-rubric-<date>-<branch-slug>.md` has the identical tail, so "same property" holds. `Policy: review` on this unit's brief (`docs/working/briefs/2026-12-15-fact-check-report-names.md`, Policy line) matches "review-policy briefs (like this one) are not floored".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `skills/code-review/references/rubric.md:9-11`

---

## Claim 4: "every recorded code-fact-check eval report (`test/skills/code-fact-check/output/*.report.md`, 20 fixtures) ... Any edit to that SKILL.md makes all 20 stale, and `check_report_stamp` fails them: 69 failing cases across `code-fact-check-eval.bats`, `code-fact-check-edge-cases.bats` and `code-fact-check-format.bats`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:59-64`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report count, the stamp mechanism and the failing-case count for a one-byte edit to skills/code-fact-check/SKILL.md; does not establish whether other suites (e.g. code-review's) also gate on that skill's stamp.
**Legibility-target:** for-orchestrator-synthesis

`ls test/skills/code-fact-check/output/*.report.md | wc -l` → `20`, with 20 `.stamp` files (cwd `.../fcr-r2/head`, 2026-12-15T02:58Z). Baseline: `timeout 300 bats test/skills/code-fact-check-eval.bats test/skills/code-fact-check-edge-cases.bats test/skills/code-fact-check-format.bats`, cwd `.../fcr-r2/head`, exit 0, `1..69`, 69 ok, at 2026-12-15T02:58:19Z. Mutation (`printf '\n' >> skills/code-fact-check/SKILL.md` in `.../fcr-r2/mut3`), same command, exit 1, 69 `not ok`, at 2026-12-15T02:58:33Z, first failure: `# Stale report for code-fact-check/tc-c1.1-behavioral.js: changed since generation: skill.` The stamp hashes the skill directory: `printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"` (`test/skills/runner-contract.bash:226`), and `check_report_stamp` fails on a changed `skill|runner|fixture` line (`:264-271`).

**Evidence:** `test/skills/runner-contract.bash:223-275`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/eval-head.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/eval-mut.txt`

---

## Claim 5: "carries a `.stamp` with the hash of the whole `skills/code-fact-check/` directory (`report_stamp` in `test/skills/runner-contract.bash`)" and "Regenerating needs about 20 live `claude -p` runs, which constraint H3 ... keeps out of a build loop"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:61-67`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers report_stamp's skill line and H3's text; the description is partial (the stamp also hashes runner.bash, the fixture and an informational harness line), which does not change the conclusion; does not establish the exact number of live runs generate-reports would make.
**Legibility-target:** for-orchestrator-synthesis

`#   skill    skills/<skill>/ (every file: SKILL.md, references/, scripts)` (`test/skills/runner-contract.bash:206`), with runner and fixture lines at `:207-208`. `H3: Every behavioural change is verifiable inside the sandbox with hermetic tests (no network, no live `claude`, ...)` (`docs/constraints.md:9`).

**Evidence:** `test/skills/runner-contract.bash:203-230`, `docs/constraints.md:9`

---

## Claim 6: Options table and "Tentative pick [2]; tiebreaker: the owner's Q-328 [3] answer ("fix first, merge later": do not land a red health check)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:69-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-328 citation, the "[1] land red → health check red" consequence (the three suites are `@category fast`, which Q-328 says the health check runs), and the claim that code-fact-check's orchestrator clause makes code-review's names sufficient; does not establish that the health check runs exactly these three files.
**Legibility-target:** for-orchestrator-synthesis

`Q-328: [3]` and option `| **[3] Fix first, merge later** | The branch waits; the F2–F7 fixes are briefed and merged first, then this lands green |` (`docs/working/questions-archive.md:8514`, option row in the same entry); the entry's premise: `those are fast suites the health check runs`. code-fact-check: `When run via an orchestrator, the orchestrator specifies the output path — follow its instructions.` (`skills/code-fact-check/SKILL.md:480-481`). `# @category fast` heads `test/skills/code-fact-check-format.bats:2`.

**Evidence:** `docs/working/questions-archive.md:8512-8530`, `skills/code-fact-check/SKILL.md:475-481`, `test/skills/code-fact-check-format.bats:2`

---

## Claim 7: "FP-064 (rubric overwritten each run destroyed prior findings; fixed by date-stamping the rubric)" and "FP-083 (stale replicate matched by a bare glob)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:109-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' symptom fields; does not establish the FP-064 fix detail ("date-stamping") beyond its `fix:invalidate-state ref:5aed5d6` tag, which was not opened.
**Legibility-target:** for-orchestrator-synthesis

`- **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings cause:artifact-lifecycle` (`docs/failure-patterns.md:206`); `- **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob` (`docs/failure-patterns.md:225`).

**Evidence:** `docs/failure-patterns.md:206`, `docs/failure-patterns.md:225`

---

## Claim 8: "`skills/code-review/SKILL.md` names five fixed paths ... (Stage 1 loop-pass k=1 paragraph, "Merging replicate verdicts", Stage 2.5 step 4, Output Locations tree), the replicates ... (Stage 1 step 4, the stale-replicate guard, the tree), and `code-fact-check-submitted-claims.md` (Stage 2.5 step 3, the tree)" and rubric.md rule 4 "globs `code-fact-check-report-r*.md`" (at 7e6cf372)

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:9-17`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every literal occurrence at 7e6cf372 in skills/code-review/, workflows/, patterns/ as the new test's regex finds them; does not establish occurrences elsewhere in the repo (test/ comments, eval-criteria C6.2 — which the doc lists separately).
**Legibility-target:** for-orchestrator-synthesis

The `old/` run (Claim 17) printed the hits: `old/skills/code-review/SKILL.md:451:`docs/reviews/code-fact-check-report.md``, `:494: ... code-fact-check-report-r<N>.md`, `:501: code-fact-check-report-r*.md`, `:549:` merge, `:1051:` submitted-claims, `:1056:` Stage 2.5 merge, `:1263-1267:` tree, and `references/rubric.md:320:per-replicate report** (`code-fact-check-report-r*.md``. That is exactly the doc's map.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/old.txt`

---

## Claim 9: "The branches behind Q-464, Q-466 and Q-468 still write the old fixed paths"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:150-152`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files each branch tip adds under docs/reviews/; does not establish how those merges will resolve against main.
**Legibility-target:** for-author

`git diff --name-only main...f594e368` and `main...375a8177` (Q-464, Q-466 tips per `docs/working/questions.md:34-36`) both list `code-fact-check-report.md`, `-r1.md`, `-r2.md`, `-r3.md` and `code-fact-check-submitted-claims.md`. The Q-468 tip `0525e2f6` writes the fixed `code-fact-check-report.md` and `code-fact-check-submitted-claims.md` but names its replicates `code-fact-check-report-r1-remembered-go-ahead.md` etc. (paraphrased — no quote available because these are `git diff --name-only` listings, not file content). Precise version: all three write the fixed merged and submitted-claims paths; Q-468's replicates already use custom names.

**Evidence:** `docs/working/questions.md:34-38`, git refs f594e368, 375a8177, 0525e2f6

---

## Claim 10: "**Stale-replicate guard scope** ... the old guard's rule ... carried over to an open-ended `-<date>-<branch-slug>-r*` glob, would delete other reviews' records, since a branch slug can extend another's with `-r...` (review pass 1, A1). The guard names `-r1.md`, `-r2.md` and `-r3.md` exactly. Commit-matching stays (FP-083)."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:99-103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard text at HEAD and at cdecb6a6; does not establish that exact names avoid every cross-branch collision (see Claim 11's residue).
**Legibility-target:** for-orchestrator-synthesis

At cdecb6a6: `of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md`, whose` (`git show cdecb6a6:skills/code-review/SKILL.md`, :502). At HEAD the guard names the three files exactly and keeps `Every later consumer of the replicate reports must match them by `Commit:`, never by glob alone.` (`skills/code-review/SKILL.md:509-510`).

**Evidence:** `skills/code-review/SKILL.md:501-514`

---

## Claim 11: Stale-replicate guard: "`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r1.md`, `-r2.md` or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`) ... Replicate files under any other name are not this pass's: never delete, overwrite or read them."

**Location:** `skills/code-review/SKILL.md:501-509`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the example (a `-<date>-fix-foo-r*` glob matches `-<date>-fix-foo-retry.md` and its `-rN` replicates), the exact-name rule, and consistency with rubric.md:16 and rule 4; does not establish that the three exact names are unique to this review: a branch whose slug is this one's plus `-r1`/`-r2`/`-r3` (e.g. `fix-foo-r1`) has a merged report `code-fact-check-report-<date>-fix-foo-r1.md` identical to fix-foo's replicate r1 name, so the guard would delete it on a Commit mismatch (same family as pass-1 C3, slug non-uniqueness).
**Legibility-target:** for-orchestrator-synthesis

```
# skills/code-review/SKILL.md:501-509
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r1.md`, `-r2.md`
   or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin
   with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`), whose
   `Commit:` line does not match the current HEAD — ...
   rubric-selection failure class). Replicate files under any other name are not this pass's:
   never delete, overwrite or read them. Every later consumer of the replicate reports must match them by `Commit:`,
```
(excerpt ends :509; enclosing step 4 continues to :514 — read)

Consistency with rubric.md: `A new date mid-loop is a continuation, not a new review: the new file copies the `Commit:` stamp` (`skills/code-review/references/rubric.md:16-17`) — the new wording says other names are "not this pass's", not "other reviews'", so a prior-date replicate of the same loop is left alone without being called another review's; this removes the pass-1 A5 contradiction. Rule 4 reads `this review's `code-fact-check-report-<date>-<branch-slug>-r<N>.md`, N = 1, 2, 3` filtered by `Commit:` (`rubric.md:320-322`), the same three names. The collision residue is string reasoning over the quoted name forms (paraphrased — no quote available because it is a derived property of the naming scheme, not a line of text).

**Evidence:** `skills/code-review/SKILL.md:494-514`, `skills/code-review/references/rubric.md:14-18`, `skills/code-review/references/rubric.md:318-326`

---

## Claim 12: Output Locations: "the stage steps that write and read these files use the same names"

**Location:** `skills/code-review/SKILL.md:1289`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every literal fact-check report name in skills/code-review/ (SKILL.md and references/), workflows/ and patterns/; does not establish that steps referring to "the merged report" by role (no path) resolve it the same way, though they carry no competing name.
**Legibility-target:** for-orchestrator-synthesis

`grep -rn 'code-fact-check-\(report\|submitted\)' skills/code-review workflows patterns` (cwd worktree, read-only) returns only: `:451` and `:553` and `:1060` `code-fact-check-report-<date>-<branch-slug>.md`; `:495` `code-fact-check-report-<date>-<branch-slug>-r<N>.md`; `:502` `code-fact-check-report-<date>-<branch-slug>-r1.md` (then `-r2.md`, `-r3.md`); `:1055` `code-fact-check-submitted-claims-<date>-<branch-slug>.md`; tree `:1267-1271`; `rubric.md:320` `code-fact-check-report-<date>-<branch-slug>-r<N>.md`. Every form matches the tree at `:1267-1271`. (Command output was read inline; not captured to a file — the list above is its complete content.)

**Evidence:** `skills/code-review/SKILL.md:451`, `:495`, `:502-503`, `:553`, `:1055`, `:1060`, `:1267-1271`, `skills/code-review/references/rubric.md:320`

---

## Claim 13: Output Locations: names "carry the same `<date>` and `<branch-slug>` as the rubric this review writes (the date, and the branch name with `/` replaced by `-`, per references/rubric.md)"

**Location:** `skills/code-review/SKILL.md:1285-1289`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the slug gloss and both anchors (`references/rubric.md#deliverable-2-code-review-rubric`, `../SKILL.md#output-locations`); does not establish the slug for a detached HEAD (undefined, as the research doc notes).
**Legibility-target:** for-orchestrator-synthesis

`where `<branch-slug>` is the branch name with `/` replaced by `-`` (`skills/code-review/references/rubric.md:10-11`), under heading `## Deliverable 2: Code Review Rubric` (`:7`); `## Output Locations` exists at `skills/code-review/SKILL.md:1260`.

**Evidence:** `skills/code-review/references/rubric.md:7-11`, `skills/code-review/SKILL.md:1260`, `:1285-1293`

---

## Claim 14: Output Locations: "Fixed names let parallel reviews of different branches overwrite one another's reports; per-review names keep each review's record ... a review never renames, moves or deletes another review's reports."

**Location:** `skills/code-review/SKILL.md:1289-1293`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the naming scheme and the guard as the only deletion step in the skill; does not establish the invariant for slugs that collide — `feat/x` vs `feat-x` (pass-1 C3, deferred) or a slug equal to another's plus `-r1|-r2|-r3` (Claim 11 residue), where one review's names equal another's and the guard (`:501-504`) can delete the other's merged report.
**Legibility-target:** for-author

The guard is the only delete instruction for these files: `delete or overwrite any existing replicate of this review, `...-<branch-slug>-r1.md`, `-r2.md` or `-r3.md`` (`skills/code-review/SKILL.md:501-503`). With branch `fix/foo` the r1 name is `code-fact-check-report-<date>-fix-foo-r1.md`; with branch `fix/foo-r1` the merged name is `code-fact-check-report-<date>-fix-foo-r1.md` (paraphrased — no quote available because these are names derived from the quoted templates at `:1267-1268`). Precise version: per-review names keep each review's record **when branch slugs are distinct and no slug is another's plus `-rN`**. Low likelihood; mechanism otherwise right.

**Evidence:** `skills/code-review/SKILL.md:501-504`, `:1267-1271`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:35`

---

## Claim 15: rubric.md rule 4: "this review's `code-fact-check-report-<date>-<branch-slug>-r<N>.md`, N = 1, 2, 3, named per SKILL.md's Output Locations, filtered to files whose `Commit:` line matches the current HEAD — the directory is git-tracked, so unfiltered globs read earlier runs' replicates"

**Location:** `skills/code-review/references/rubric.md:318-323`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of rule 4's read set with the guard's write/delete set and the Commit filter; does not establish whether a confirming pass on a new date should also scan the prior date's same-loop replicates (both rule 4 and the guard exclude them, consistently).
**Legibility-target:** for-orchestrator-synthesis

Quoted at `skills/code-review/references/rubric.md:320-322` (above). Same three names as the guard (`skills/code-review/SKILL.md:502-503`) and Stage 1 step 4 (`:495`).

**Evidence:** `skills/code-review/references/rubric.md:318-326`, `skills/code-review/SKILL.md:494-509`

---

## Claim 16: Usage comment "`REPORT_PATH=docs/reviews/code-fact-check-report-<date>-<branch-slug>.md bats test/skills/code-fact-check-format.bats`"

**Location:** `test/skills/code-fact-check-format.bats:6-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that REPORT_PATH overrides the fixture report and that a merged report under the new name passes the suite; does not establish that every future merged report conforms.
**Legibility-target:** for-orchestrator-synthesis

`if [ -n "${REPORT_PATH:-}" ]; then ... return 0` (`test/skills/helpers.bash:32-38`). Executed: `REPORT_PATH=docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md timeout 120 bats test/skills/code-fact-check-format.bats`, cwd `.../fcr-r2/head`, exit 0, 25 ok, 2026-12-15T02:59:59Z.

**Evidence:** `test/skills/helpers.bash:30-38`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/fmt.txt`

---

## Claim 17: New test "no fact-check report is saved under a fixed, per-repo name" catches the old forms, passes at HEAD, fails on 7e6cf372's skill files

**Location:** `test/skills/code-review-factcheck-replication.bats:63-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD pass, 7e6cf372 failure (tests 3 and 4), and two mutations (an open `<branch-slug>-r*` in SKILL.md; a fixed name in workflows/); does not establish detection of fixed names outside skills/code-review/, workflows/, patterns/ (skills/code-fact-check/ is excluded by design) or of a glob written as `-r?`/`-r[123]`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/skills/code-review-factcheck-replication.bats:72-78
  hits=$(grep -rnE 'code-fact-check-(report(-r[0-9N*]|-r<N>|-r\{[0-9,]*\})?|submitted-claims)\.md' \
    "$REPO_ROOT/skills/code-review" "$REPO_ROOT/workflows" "$REPO_ROOT/patterns" || true)
  [ -z "$hits" ] || fail "fixed fact-check report name: $hits"
  # The stale-replicate guard deletes what it names; a -r* glob would also match
  # another branch whose slug extends this one's with "-r..." (fix-foo-retry).
  hits=$(grep -rnF -- '<branch-slug>-r*' "$REPO_ROOT/skills/code-review" || true)
  [ -z "$hits" ] || fail "open-ended replicate glob: $hits"
```
(excerpt ends :78; enclosing test continues to :81 — read)

Runs: (1) `timeout 120 bats test/skills/code-review-factcheck-replication.bats`, cwd `.../fcr-r2/head`, exit 0, 19 ok, 2026-12-15T02:57:53Z. (2) same, cwd `.../fcr-r2/old` (7e6cf372's skills/workflows/patterns), exit 1, `not ok 3` and `not ok 4` listing all 12 old-name lines, 2026-12-15T02:57:57Z. (3) `bats -f 'fixed, per-repo'` on `mut/` with ``code-fact-check-report-<date>-<branch-slug>-r*.md`` appended to SKILL.md → exit 1, `open-ended replicate glob`. (4) same on `mut2/` with `docs/reviews/code-fact-check-report.md` appended to workflows/pr-prep.md → exit 1, `fixed fact-check report name`. Runs 3-4 at about 2026-12-15T02:58Z (no separate timestamp file).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-81`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/head.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/old.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/mut1.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/mut2.txt`

---

## Claim 18: Commit 2e0e581a: "The bats test now fails on any <branch-slug>-r* left in skills/code-review/ and scans workflows/ and patterns/ for fixed names (C1)"; "A2, A5: reworded ..."; "Adds this unit's pass-1 rubric and reports under per-review names"

**Location:** commit 2e0e581a (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test behavior (Claim 17 runs), the absence of the two reworded sentences at HEAD, and the added review files' names; does not establish the research-doc corrections beyond Claims 3-4.
**Legibility-target:** for-orchestrator-synthesis

`grep -n 'another date\|one statement' skills/code-review/SKILL.md` returns nothing at HEAD, while cdecb6a6 had `Replicates with another date or branch slug belong to` (:506) and `This section is the one statement of those names.` (:1287). `git show --stat 2e0e581a` adds `api-consistency-review-`, `code-fact-check-report-`, `code-review-rubric-`, `security-review-` files all ending `2026-12-14-fix-fact-check-report-names.md` (paraphrased — no quote available because these are stat listings).

**Evidence:** `skills/code-review/SKILL.md:501-514`, `:1285-1293`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/mut1.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/mut2.txt`

---

## Claim 19: Commit 8f66744b: "docs(brief): mark fact-check-report-names done ... criterion 2 (code-fact-check standalone name) deferred as a tentative pick; question in the research doc."

**Location:** commit 8f66744b (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line status change and the research doc's question; does not establish that the question has been filed to docs/working/questions.md (the doc leaves that to the cycle).
**Legibility-target:** for-orchestrator-synthesis

Diff: `-Status: open` / `+Status: done` (`docs/working/briefs/2026-12-15-fact-check-report-names.md:1`). `- Question to file (tentative pick taken): criterion 2 is not done.` (`docs/working/research-2026-12-15-fact-check-report-names.md:141`). skills/code-fact-check/SKILL.md is unchanged on the branch (paraphrased — no quote available because the claim is absence from `git diff --stat main...HEAD`).

**Evidence:** `docs/working/briefs/2026-12-15-fact-check-report-names.md:1`, `docs/working/research-2026-12-15-fact-check-report-names.md:141-145`

---

## Claim 20a: Commit cdecb6a6: "any edit to it stales all 25 recorded code-fact-check eval reports"

**Location:** commit cdecb6a6 (message body)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count; does not re-verdict the mechanism (Verified in Claim 4).
**Legibility-target:** for-author

There are 20 reports (Claim 4, `ls ... | wc -l` → `20`). Already recorded as Accepted-immutable (`docs/reviews/override-log.md:1132`); no further action unless the cycle wants it. Resembles the logged count-miscount family in `docs/reviews/hallucination-patterns.md` (a miscount, not a fabrication — not logged).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/eval-mut.txt`, `docs/reviews/override-log.md:1132`

---

## Claim 20b: Commit cdecb6a6: "(Output Locations states the names once)"

**Location:** commit cdecb6a6 (message body)
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cdecb6a6's tree; does not apply to HEAD's reworded sentence (Claim 12).
**Legibility-target:** for-author

The stage steps restate full names (Claim 12's list, unchanged in substance since cdecb6a6). Already recorded as Accepted-immutable (`docs/reviews/override-log.md:1133`).

**Evidence:** `skills/code-review/SKILL.md:451`, `:495`, `:553`, `:1055`, `docs/reviews/override-log.md:1133`

---

## Claim 20c: Commit cdecb6a6: "The stale-replicate guard and rubric.md's Confirmed-Good cross-check are narrowed to this review's own replicates, so no review deletes or reads another's."

**Location:** commit cdecb6a6 (message body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard and rule 4 as of cdecb6a6; does not apply to HEAD, where 2e0e581a fixed the guard (Claims 10-11) — this is a statement about an immutable commit message only.
**Legibility-target:** for-author

At cdecb6a6 the guard deleted `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md` with a foreign Commit (`git show cdecb6a6:skills/code-review/SKILL.md`, :502-503), which matches another branch's files when its slug extends this one's with `-r` — pass-1 rubric A1 (`docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:21`). So "no review deletes ... another's" was false at that commit. Unlike 20a/20b, this message claim has **no** Accepted-immutable row in `docs/reviews/override-log.md` (only the two rows at `:1132-1133` are added) and 2e0e581a's message does not name it as a correction of cdecb6a6's text. Fix: add a third Accepted-immutable row, or note it in the research doc's last bullet (`:158-160`), which lists only the "25" and "once" claims.

**Evidence:** `docs/reviews/override-log.md:1132-1133`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:21`, `docs/working/research-2026-12-15-fact-check-report-names.md:158-160`

---

## Claim 20d: Commit cdecb6a6: "(69 failing cases)", "Tests: code-review-factcheck-replication.bats ... (fails on 7e6cf372)", "gate code does not read these names"

**Location:** commit cdecb6a6 (message body)
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 69 count (Claim 4), the 7e6cf372 failure (Claim 17, at HEAD's test version) and the gate grep (Claim 2); does not establish that cdecb6a6's own (pre-2e0e581a) test version failed on 7e6cf372 — it was not run separately.
**Legibility-target:** for-orchestrator-synthesis

See Claims 2, 4, 17 for the commands and outputs (paraphrased — no quote available because this claim's evidence is the runs recorded there).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/eval-mut.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/fcr-r2/logs/old.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20a** (commit cdecb6a6): "25" eval reports; there are 20. Already Accepted-immutable (override-log :1132).
- **Claim 20b** (commit cdecb6a6): "Output Locations states the names once"; stage steps restate them. Already Accepted-immutable (override-log :1133).
- **Claim 20c** (commit cdecb6a6): "so no review deletes or reads another's" was false at that commit (open `-r*` glob, pass-1 A1); not recorded in the override log or the research doc's correction list — add a row/note.

### Stale
- none

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-15-fact-check-report-names.md:150`): Q-468's branch writes fixed merged/submitted-claims names but custom replicate names; say "the fixed merged and submitted-claims paths (and, for Q-464/Q-466, the fixed replicates)".
- **Claim 14** (`skills/code-review/SKILL.md:1289-1293`): "a review never ... deletes another review's reports" holds only for distinct slugs; a slug equal to another's plus `-r1|-r2|-r3` makes that branch's merged report share a name with the other's replicate, which the guard may delete.
- (Claim 11 is Verified for its stated example; the same collision is its Scope residue.)

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r2.md (in the worktree), structured per the code-fact-check skill.
- Answered: yes. All five brief areas were checked. The guard, Output Locations, rubric rule 4 and the test are verified; the test was run at HEAD, against 7e6cf372 and on two mutations. The research doc's counts (20 reports, 69 cases) were confirmed by running the suites. Three commit-message claims are Incorrect (two already recorded) and two claims are Mostly accurate.
- Out of scope: skills/code-fact-check/SKILL.md (deliberately unchanged); the pass-1 review artifacts beyond the rows the override log cites; research-doc notes on test/cc-*.bats comments.
- Escalate: Claim 20c — cdecb6a6's "no review deletes or reads another's" has no Accepted-immutable row; Claim 14/11 residue — exact replicate names collide with a branch slug ending `-r1|-r2|-r3` (cousin of deferred C3), worth a line in the research doc's dev-cycle list.
