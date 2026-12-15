Commit: 8f66744b

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-fact-check-report-names`)
**Scope:** branch diff `git diff main...HEAD` on `fix/fact-check-report-names` (skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/code-review-factcheck-replication.bats, test/skills/code-fact-check-format.bats, docs/working/research-2026-12-15-fact-check-report-names.md, docs/reviews/override-log.md, docs/working/briefs/2026-12-15-fact-check-report-names.md) plus the messages of cdecb6a6, 2e0e581a, 8f66744b. Pass-1 review artifacts checked only where the diff's other files rely on them.
**Checked:** 2026-12-14
**Total claims checked:** 36
**Summary:** 32 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

(36 sections: claims 1-21, 22a, 22b, 23-33, 34a, 34b. Mostly accurate: 6, 17, 22b. Incorrect: 34a. All others Verified.)

Execution provenance for this replicate. All executed checks ran on `git archive` copies under `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/` (never in the worktree), each under `timeout`; no process remains running.
- `head/` = archive of 8f66744b; `old/` = 8f66744b with `skills/code-review/` from 7e6cf372; `mid/` = 8f66744b with `skills/code-review/` from cdecb6a6; `ed/` = `head/` with one blank line appended to `skills/code-fact-check/SKILL.md`.
- Logs: `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/head.log`, `old.log`, `mid.log`, `head-cfc.log`, `ed-cfc.log`, `globdemo.log`, `gate-rg.log` (same directory).

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read; the closest logged class is wrong counts in commit messages ("All 85 tests…", "mode1-equiv 33", "fast suite 2481"). Claim 1 (the "25" in cdecb6a6) is that class and is already recorded in the override log; no new fabrication pattern found.

---

## Claim 1: "Commit cdecb6a6's message says any edit to skills/code-fact-check/SKILL.md stales all 25 recorded eval reports; there are 20 (fact-check pass 1 claim 29a; rubric A3)"

**Location:** `docs/reviews/override-log.md:1132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that cdecb6a6's message says 25, that there are 20 report files, and that pass-1 claim 29a / rubric A3 exist as cited; does not establish anything about the Accepted-immutable rationale beyond its being consistent with the research doc's corrected count.
**Legibility-target:** for-orchestrator-synthesis

cdecb6a6's message reads "any edit to it stales all 25 recorded code-fact-check eval reports (69 failing cases)" (quoted from `git log main..HEAD`). `ls test/skills/code-fact-check/output/*.report.md | wc -l` on the archive copy printed `20` (paraphrased — no quote available because the claim covers a file count from a directory listing). The pass-1 report has `## Claim 29a: "any edit to it stales all 25 recorded code-fact-check eval reports"` with `**Verdict:** Incorrect` (`docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:520-524`), and the rubric row reads "| A3 | Research doc and commit cdecb6a6 say 25 recorded code-fact-check eval reports; there are 20." (`docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:23`).

**Evidence:** `docs/reviews/override-log.md:1132`, `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:520-524`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:23`, `test/skills/code-fact-check/output/`

---

## Claim 2: "Commit cdecb6a6's message says Output Locations states the names once; the stage steps restate them (fact-check pass 1 claim 26; rubric A2) … the pass-1 fix rewords the SKILL.md sentence"

**Location:** `docs/reviews/override-log.md:1133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit-message wording, the existence of claim 26 / A2, and that the "one statement" sentence is gone from SKILL.md at HEAD; does not establish whether every other cdecb6a6 message claim was recorded (see claim 34a).
**Legibility-target:** for-orchestrator-synthesis

cdecb6a6's message: "(Output Locations states the names once)". The pass-1 report has `## Claim 26: "(Output Locations states the names once)"` / `**Verdict:** Incorrect` (`…-fix-fact-check-report-names.md:472-476`); rubric A2 reads "\"This section is the one statement of those names\" is false: the stage steps restate the full names" (`code-review-rubric-…:22`). At HEAD `rg -n 'one statement|belong to other reviews' skills/code-review/` returned exit 1 with no hits (paraphrased — no quote available because the claim covers absence of text), and SKILL.md:1289 now reads "the stage steps that write and read these files use the same names".

**Evidence:** `docs/reviews/override-log.md:1133`, `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md:472-476`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:22`, `skills/code-review/SKILL.md:1285-1292`

---

## Claim 3: "`skills/code-review/SKILL.md` names five fixed paths … (Stage 1 loop-pass k=1 paragraph, "Merging replicate verdicts", Stage 2.5 step 4, Output Locations tree), the replicates … (Stage 1 step 4, the stale-replicate guard, the tree), and `code-fact-check-submitted-claims.md` (Stage 2.5 step 3, the tree). Its own Output Locations prose says prior reviews' artifacts are never overwritten"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:9-14`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every fixed-name occurrence in skills/code-review/ at 7e6cf372 as found by the new test's regex; does not establish occurrences in other spellings the regex does not match.
**Legibility-target:** for-orchestrator-synthesis

Running the HEAD test file against 7e6cf372's `skills/code-review/` (cmd `timeout 120 bats old/test/skills/code-review-factcheck-replication.bats`, cwd `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3`, exit 1, 2026-12-15T02:57:51Z) listed the hits:

```
old/skills/code-review/SKILL.md:451:`docs/reviews/code-fact-check-report.md` with `**Replication:** k=1 (loop pass, decision 031)`
old/skills/code-review/SKILL.md:494:4. Instruct the agent to save its report as `docs/reviews/code-fact-check-report-r<N>.md`
old/skills/code-review/SKILL.md:501:   `docs/reviews/code-fact-check-report-r*.md` whose `Commit:` line does not match the
old/skills/code-review/SKILL.md:549:Produce the canonical `docs/reviews/code-fact-check-report.md` yourself by merging the
old/skills/code-review/SKILL.md:1051:   `docs/reviews/code-fact-check-submitted-claims.md` with a `Commit: <current HEAD short
old/skills/code-review/SKILL.md:1056:   report (`docs/reviews/code-fact-check-report.md`), preserving each verdict's fields
old/skills/code-review/SKILL.md:1263-1267: (tree: report.md, -r1, -r2, -r3, submitted-claims.md)
```

These map one-to-one onto the locations named. The never-overwritten sentence is unchanged at HEAD: "Prior artifacts from an *earlier review* are never overwritten — date-stamping (below) keeps them." (`skills/code-review/SKILL.md:1262`).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/old.log`, `skills/code-review/SKILL.md:1262`

---

## Claim 4: "`skills/code-review/references/rubric.md` already names the rubric per review (`code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, slug = branch with `/` → `-`), and its Confirmed-Good cross-check (provenance rule 4) globs `code-fact-check-report-r*.md`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:15-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubric.md's name rule and rule 4's glob at 7e6cf372; does not establish anything about other rubric.md rules.
**Legibility-target:** for-orchestrator-synthesis

`rubric.md:9-11`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` … where `<branch-slug>` is the branch name with `/` replaced by `-`." The 7e6cf372 hit from old.log: "rubric.md:320:per-replicate report** (`code-fact-check-report-r*.md` filtered to files whose `Commit:`", under heading "**4. Cross-check every ✅ row against the fact-check reports**" (`rubric.md:318`).

**Evidence:** `skills/code-review/references/rubric.md:9-11`, `skills/code-review/references/rubric.md:318-322`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/old.log`

---

## Claim 5: "Tests naming the old paths: … `code-fact-check-format.bats` (its usage comment, plus a historical comment at :18 …; the report it checks comes from `REPORT_PATH`/`resolve_skill_report`, not this path), and the eval doc … (C6.2). Comments in `test/cc-push.bats` and `test/cc-isolated-functions.bats` cite historical reports … Recorded eval outputs under `test/skills/code-fact-check/output/` quote the old path"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:20-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named file and line; does not establish that no other test names the old paths.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/code-fact-check-format.bats:18`: "# Known-nonconformant committed report. docs/reviews/code-fact-check-report.md as"; its setup is `resolve_skill_report code-fact-check tc-c6.1-multi-claim.js` (`:13-16`), and `resolve_skill_report` honours `REPORT_PATH` first (`test/skills/helpers.bash:32-38`, "if [ -n \"${REPORT_PATH:-}\" ]; then"). `eval-criteria.md:64`: "| C6.2 | (any standalone run) | Report saved to `docs/reviews/code-fact-check-report.md` |". `test/cc-push.bats:197` and `test/cc-isolated-functions.bats:2020,2338,2782` cite `code-fact-check-report-r{1,2,3}.md` at named commits. `rg -l 'code-fact-check-report' test/skills/code-fact-check/output/ | wc -l` printed 20 (paraphrased — no quote available because the claim covers a grep count).

**Evidence:** `test/skills/code-fact-check-format.bats:13-18`, `test/skills/helpers.bash:30-55`, `test/skills/code-fact-check/eval-criteria.md:64`, `test/cc-push.bats:197`, `test/cc-isolated-functions.bats:2020`

---

## Claim 6: "Prior art in `docs/reviews/`: loops that worked around the clash used `code-fact-check-report-<date>-<unit>[-final][-rN].md`, the replicate suffix last."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:28-29`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the majority naming form in docs/reviews/ at HEAD; does not establish it as the only form.
**Legibility-target:** for-author

`ls docs/reviews | rg -c '^code-fact-check-report-.*-r[0-9]\.md$'` printed 271, and `rg -c '^code-fact-check-report-.*-r[0-9]-'` printed 24, e.g. `code-fact-check-report-final-r1-2026-11-05-d6-block-into-image.md` (paraphrased — no quote available because the claim is about directory listings). So suffix-last is the majority form, not the only one; a precise version says "mostly (271 files; 24 put `final-rN` before the date)". The research doc's later suffix-placement note (`:93-95`) says "matches the prior art", which holds for the majority. The pass-1 api-consistency review already records the 271/24 split.

**Evidence:** `docs/reviews/`, `docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md:12`

---

## Claim 7: "`rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` prints nothing … Confirmed: the gate does not depend on the old names."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:31-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four named gate paths for those three literal strings; does not establish that no gate code reaches the names indirectly (e.g. a generic `docs/reviews/*.md` glob), which the ownfile/rubric-check/UNION_LOGS description (claim 8) addresses.
**Legibility-target:** for-orchestrator-synthesis

Command `rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh`, cwd `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/head`, exit 1 (no matches), 2026-12-15T02:59:47Z; both named scripts exist in the archive.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/gate-rg.log`

---

## Claim 8: "`scripts/lib/rubric-check.sh` reads only rubric files (`([^/]*-)?code-review-rubric[^/]*\.md`); `scripts/build-loop.sh` reads `docs/reviews/override-log.md` (UNION_LOGS); `ownfile` … treats an added `docs/reviews/STEM.md` or `NAME-STEM.md` as a brief's own file, keyed on the brief's stem"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:35-38`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted regex, the UNION_LOGS array and ownfile's body; does not establish that rubric-check.sh reads nothing else under docs/reviews/ beyond the loop read at :289.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/rubric-check.sh:289`: `"$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue`. `scripts/build-loop.sh:1473`: `UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")`. `scripts/lib/dev-cycle-read.sh:1049-1054`:

```bash
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

**Evidence:** `scripts/lib/rubric-check.sh:289`, `scripts/build-loop.sh:1473`, `scripts/lib/dev-cycle-read.sh:1042-1054`

---

## Claim 9: "on a self-merge brief, `ownfile` accepts a review file only if it ends in `-<brief stem>.md`. … merged and submitted-claims reports are "its own" … only when `<date>-<branch-slug>` ends in the brief stem …, and its replicates never are. The rubric has the same property today … review-policy briefs (like this one) are not floored."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:41-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers ownfile's suffix test applied to the new names and the brief's `Policy: review`; does not establish the "only if it ends in -STEM.md" wording's omission of the exact `STEM.md` case (irrelevant to prefixed report names), nor the theoretical stem ending in `-r1`, which would make a replicate match; does not establish that floor() is skipped for review-policy briefs beyond the brief's policy line.
**Legibility-target:** for-orchestrator-synthesis

From ownfile above, `"$b" == *"-$2.md"` requires the basename to end in `-STEM.md`; `code-fact-check-report-<date>-<slug>.md` satisfies that only when `<date>-<slug>` is or ends with the stem, and `…-rN.md` only if the stem itself ended in `-rN` (stems are `YYYY-MM-DD-slug` per the comment at `:1042`, "keyed on its full stem $2 (YYYY-MM-DD-slug…)"). The rubric name `code-review-rubric-<date>-<slug>.md` has the same structure. The brief carries `Policy: review` (`docs/working/briefs/2026-12-15-fact-check-report-names.md`, line after "Branch: fix/fact-check-report-names"). Medium because I did not trace where floor() is skipped for review-policy briefs.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `docs/working/briefs/2026-12-15-fact-check-report-names.md`

---

## Claim 10: "every recorded code-fact-check eval report (`test/skills/code-fact-check/output/*.report.md`, 20 fixtures) carries a `.stamp` with the hash of the whole `skills/code-fact-check/` directory (`report_stamp` …). Any edit to that SKILL.md makes all 20 stale, and `check_report_stamp` fails them: 69 failing cases across `code-fact-check-eval.bats`, `code-fact-check-edge-cases.bats` and `code-fact-check-format.bats`"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:58-65`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of reports and stamps, report_stamp's skill-directory hash, and the 69-case outcome for a one-line SKILL.md edit; does not establish behaviour for edits to other files in the skill directory (same hash input, so expected identical) or under a different bats version.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/runner-contract.bash:226`: `printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"`, and the comment at `:206`: "skill    skills/<skill>/ (every file: SKILL.md, references/, scripts)". The output dir holds 20 `.report.md` each with a `.stamp` (paraphrased — no quote available because the claim is about a directory listing). Executed: cmd `timeout 300 bats test/skills/code-fact-check-eval.bats test/skills/code-fact-check-edge-cases.bats test/skills/code-fact-check-format.bats`, run in cwd `…/fc-r3/head` (exit 0, `1..69`, 69 `ok`) and in `…/fc-r3/ed` with one blank line appended to `skills/code-fact-check/SKILL.md` (exit 1, `1..69`, 69 `not ok`), 2026-12-15 ~02:58Z.

**Evidence:** `test/skills/runner-contract.bash:203-230`, `test/skills/runner-contract.bash:250-271`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/head-cfc.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/ed-cfc.log`

---

## Claim 11: "Regenerating needs about 20 live `claude -p` runs, which constraint H3 (verification is hermetic, no live `claude`) keeps out of a build loop"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:65-67`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers H3's text and the one-report-per-fixture count; does not establish how many `claude -p` calls generate-reports.bash makes per fixture.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:9`: "H3: Every behavioural change is verifiable inside the sandbox with hermetic tests (no network, no live `claude`, …)". `check_report_stamp`'s regeneration hint is per fixture: `local regen="bash test/skills/generate-reports.bash $skill $fixture, …"` (`runner-contract.bash:253`); 20 fixtures → about 20 runs.

**Evidence:** `docs/constraints.md:9`, `test/skills/runner-contract.bash:253`

---

## Claim 12: Options table ([1] edit, land red: 69 red cases; [2] leave it (pick): criterion 2 unmet; [3] edit and regenerate: ~20 live runs)

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:69-73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the table's numbers with claims 10-11 and with the brief's criterion 2; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

Row text: "| **[1] Edit it, land red** | … | 69 red cases until a regeneration run |", "| **[2] Leave it (pick)** | … | criterion 2 unmet for now | standalone runs still overwrite one another |", "| **[3] Edit it and regenerate** | … | ~20 live runs, outside a build loop |". The 69 and ~20 match claims 10-11; the brief's criterion 2 asks to "Do the same in `skills/code-fact-check/SKILL.md`" (brief, Acceptance criteria 2), which [2] leaves unmet as stated.

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md:69-73`, `docs/working/briefs/2026-12-15-fact-check-report-names.md`

---

## Claim 13: "the owner's Q-328 [3] answer ("fix first, merge later": do not land a red health check) … code-review's names alone stop them [via] code-fact-check's "When run via an orchestrator" clause"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:75-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-328's answer and option text and the code-fact-check clause; does not establish that every orchestrator caller passes an explicit path.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:8512-8514`: "### Q-328 · regenerated-reports-turn-health-red … Q-328: [3]", option "| **[3] Fix first, merge later** | The branch waits; the F2–F7 fixes are briefed and merged first, then this lands green |"; the question's premise is a red health check. `skills/code-fact-check/SKILL.md:480-481`: "When run via an orchestrator, the orchestrator specifies the output path — follow its instructions."

**Evidence:** `docs/working/questions-archive.md:8512-8530`, `skills/code-fact-check/SKILL.md:477-481`

---

## Claim 14: "code-review is the only producer of the replicate and submitted-claims names (code-fact-check never writes them), Output Locations already holds the tree, and rubric.md is loaded only at tiering time, after Stage 1 has written the files … Output Locations repeats the slug rule in a short gloss, and the stage steps repeat the full names"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:83-92`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers skills/code-fact-check/SKILL.md's only output name and rubric.md's load instruction; does not establish that no other skill or workflow writes these names (the bats test scans only skills/code-review, workflows, patterns).
**Legibility-target:** for-orchestrator-synthesis

code-fact-check's only output name is "save your report as `docs/reviews/code-fact-check-report.md`" (`skills/code-fact-check/SKILL.md:477-478`). `rubric.md:3-4`: "Load this file when you begin tiering findings — Stage 1.5 and Stage 2.5 consult the severity mapping". Output Locations gloss: "(the date, and the branch name with `/` replaced by `-`, per [references/rubric.md]…)" (`SKILL.md:1287-1288`).

**Evidence:** `skills/code-fact-check/SKILL.md:477-481`, `skills/code-review/references/rubric.md:3-4`, `skills/code-review/SKILL.md:1285-1292`

---

## Claim 15: "`...-<date>-<branch-slug>-rN.md` (suffix last) … keeps the merged report a prefix of its replicates"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:93-95`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the string relationship between the names (merged name minus `.md` is a prefix of each replicate name); does not establish the prior-art half, see claim 6.
**Legibility-target:** for-orchestrator-synthesis

Tree lines `code-fact-check-report-<date>-<branch-slug>.md` and `code-fact-check-report-<date>-<branch-slug>-r1.md` (`SKILL.md:1267-1268`) share the stem up to `.md`/`-r1.md`.

**Evidence:** `skills/code-review/SKILL.md:1267-1270`

---

## Claim 16: "the old guard's rule … carried over to an open-ended `-<date>-<branch-slug>-r*` glob, would delete other reviews' records, since a branch slug can extend another's with `-r...` (review pass 1, A1). The guard names `-r1.md`, `-r2.md` and `-r3.md` exactly. Commit-matching stays (FP-083)."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:99-103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the glob reach and the guard's current wording; does not establish that the exact names exclude every other review's file (see claim 22b: a slug ending in `-r1`/`-r2`/`-r3` still collides).
**Legibility-target:** for-orchestrator-synthesis

Glob demo (cmd: `touch` four names then `ls code-fact-check-report-2026-12-14-fix-foo-r*.md`, cwd `…/fc-r3/globdemo`, exit 0, 2026-12-15T02:59:12Z) matched `…-fix-foo-retry.md` and `…-fix-foo-retry-r1.md` alongside fix-foo's own replicates. Guard at HEAD: "(those three names exactly, never a `-r*` glob …)" (`SKILL.md:503`) and "Every later consumer of the replicate reports must match them by `Commit:`, never by glob alone." (`SKILL.md:509-510`).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/globdemo.log`, `skills/code-review/SKILL.md:501-514`

---

## Claim 17: "The branches behind Q-464, Q-466 and Q-468 still write the old fixed paths"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:150-152`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three local branches' added/changed fact-check files vs main; does not establish later pushes to those branches.
**Legibility-target:** for-author

`git diff --name-only main...<branch> -- docs/reviews | rg fact-check` (paraphrased — no quote available because the claim covers file listings): `feat/no-workflow-baseline-arm` (Q-464) and `research/permission-premises-retest` (Q-466) touch all five fixed names; `research/remembered-go-ahead-probe` (Q-468) touches the fixed `code-fact-check-report.md` and `code-fact-check-submitted-claims.md` but names its replicates `code-fact-check-report-r1-remembered-go-ahead.md` etc. Precise version: "all write the fixed merged and submitted-claims paths; two also the fixed replicate paths".

**Evidence:** branches `feat/no-workflow-baseline-arm`, `research/permission-premises-retest`, `research/remembered-go-ahead-probe`

---

## Claim 18: "FP-064 (rubric overwritten each run destroyed prior findings; fixed by date-stamping the rubric) … FP-083 (stale replicate matched by a bare glob)"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:109-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entries' symptom fields; does not establish that FP-064's fix (ref 5aed5d6) was date-stamping specifically, beyond rubric.md's current naming.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:206`: "**FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings cause:artifact-lifecycle"; `:225`: "**FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob cause:vacuous-assertion fix:arm-the-assertion".

**Evidence:** `docs/failure-patterns.md:206`, `docs/failure-patterns.md:225`

---

## Claim 19: "Commit cdecb6a6's message says "25" eval reports (there are 20) and that Output Locations states the names once; both are recorded as Accepted-immutable rows in `docs/reviews/override-log.md` and corrected here and in SKILL.md."

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:158-160`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two rows and their corrections; does not establish that these are the only false claims in cdecb6a6's message (see claim 34a).
**Legibility-target:** for-orchestrator-synthesis

See claims 1-2; the research doc now says "20 fixtures" (`:60`) and SKILL.md:1289 reads "the stage steps that write and read these files use the same names".

**Evidence:** `docs/reviews/override-log.md:1132-1133`, `docs/working/research-2026-12-15-fact-check-report-names.md:60`, `skills/code-review/SKILL.md:1289`

---

## Claim 20: Loop-pass k=1 report saved "as this review's canonical merged report `docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` (named per Output Locations)"

**Location:** `skills/code-review/SKILL.md:450-451`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers name identity with the tree entry; does not establish the `<date>` value used on a loop that crosses midnight (governed by rubric.md:16).
**Legibility-target:** for-orchestrator-synthesis

`SKILL.md:451`: "`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` (named per [Output Locations](#output-locations))" equals the tree line at `:1267`.

**Evidence:** `skills/code-review/SKILL.md:449-452`, `skills/code-review/SKILL.md:1267`

---

## Claim 21: Stage 1 step 4: "save its report as `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r<N>.md` (N = 1, 2, 3; named per Output Locations) … This per-replicate path is the **only** permitted difference between the three prompts"

**Location:** `skills/code-review/SKILL.md:494-498`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers name identity with the tree's r1-r3 lines; does not establish anything about prompt uniformity in practice.
**Legibility-target:** for-orchestrator-synthesis

`SKILL.md:495`: "`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r<N>.md` (N = 1, 2, 3; named per" matches tree lines `:1268-1270`.

**Evidence:** `skills/code-review/SKILL.md:494-498`, `skills/code-review/SKILL.md:1268-1270`

---

## Claim 22a: Stale-replicate guard: "delete or overwrite any existing replicate of this review, `…-<date>-<branch-slug>-r1.md`, `-r2.md` or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`)"

**Location:** `skills/code-review/SKILL.md:501-504`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the guard names exactly three files and that the example is a true glob over-match; does not establish that the three exact names belong only to this review (claim 22b).
**Legibility-target:** for-orchestrator-synthesis

```
skills/code-review/SKILL.md:501-504
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r1.md`, `-r2.md`
   or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin
   with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`), whose
```
(excerpt ends :504; enclosing step 4 continues to :514 — read)

Executed glob demo (see claim 16): `fix-foo-r*` matched `…-fix-foo-retry.md` and `…-fix-foo-retry-r1.md`.

**Evidence:** `skills/code-review/SKILL.md:494-514`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/globdemo.log`

---

## Claim 22b: "Replicate files under any other name are not this pass's: never delete, overwrite or read them." with Output Locations' "a review never renames, moves or deletes another review's reports"

**Location:** `skills/code-review/SKILL.md:508-509`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the exact-name guard can still reach another review's file; does not establish how likely a branch named `…-r1`/`-r2`/`-r3` is in this repo, nor the separate `feat/x` vs `feat-x` slug collision (pass-1 C3).
**Legibility-target:** for-author

The guard's exact names close the `-r*` over-match, but a branch whose slug is this one's plus `-r1`, `-r2` or `-r3` has a merged report whose name equals one of this review's replicate names. The demo log shows the identity: "merged report of branch fix/foo-r1 would be: code-fact-check-report-2026-12-14-fix-foo-r1.md", the same string listed under "exact names:" for fix/foo's r1. On a same-date review of `fix/foo`, the guard ("delete or overwrite any existing replicate … whose `Commit:` line does not match the current HEAD", `SKILL.md:501-505`) would delete `fix/foo-r1`'s merged report, contradicting `SKILL.md:1291-1292` ("a review never renames, moves or deletes another review's reports"). This is a narrower residue of A1, not recorded in the pass-1 rubric (A1 and C3 name only `fix-foo-retry` and `feat/x`/`feat-x`). Precise version: the guard keeps to this review's names except when another branch's slug is this one's plus `-r1`/`-r2`/`-r3`.

**Evidence:** `skills/code-review/SKILL.md:501-514`, `skills/code-review/SKILL.md:1285-1292`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:21,35`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/globdemo.log`

---

## Claim 23: Guard rationale "a fresh worktree inherits earlier runs' replicates … Every later consumer … must match them by `Commit:`" is consistent with rubric.md:16 ("A new date mid-loop is a continuation, not a new review") and rubric.md rule 4

**Location:** `skills/code-review/SKILL.md:505-510`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers textual consistency among the guard, Output Locations' new-date sentence, rubric.md:14-18 and rubric.md rule 4; does not establish what a continuation pass should do with the previous date's fact-check reports (no text says to copy them, and none requires it).
**Legibility-target:** for-orchestrator-synthesis

rubric.md:15-17: "A *new* file is created only when the date or the branch changes. A new date mid-loop is a continuation, not a new review". Output Locations: "a new date or branch means new files" (`SKILL.md:1291`) — same trigger. The guard says other-named files are "not this pass's" (`:508`), not "another review's", so a prior date's files from the same loop are left alone without being called another review's; the pass-1 A5 wording ("belong to other reviews") is gone (claim 2's grep). rule 4 reads "this review's `code-fact-check-report-<date>-<branch-slug>-r<N>.md`, N = 1, 2, 3 … filtered to files whose `Commit:` line matches the current HEAD" (`rubric.md:320-321`) — the same three names and the same Commit filter.

**Evidence:** `skills/code-review/references/rubric.md:14-18`, `skills/code-review/references/rubric.md:318-323`, `skills/code-review/SKILL.md:501-514`, `skills/code-review/SKILL.md:1285-1292`

---

## Claim 24: "Produce the canonical `docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` yourself by merging the replicate reports."

**Location:** `skills/code-review/SKILL.md:553`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers name identity with the tree; does not establish the merge procedure.
**Legibility-target:** for-orchestrator-synthesis

`SKILL.md:553` names `code-fact-check-report-<date>-<branch-slug>.md`, identical to `:1267`.

**Evidence:** `skills/code-review/SKILL.md:553`, `skills/code-review/SKILL.md:1267`

---

## Claim 25: Stage 2.5 steps 3-4 save "`docs/reviews/code-fact-check-submitted-claims-<date>-<branch-slug>.md`" and append to "the canonical merged report (`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md`)"

**Location:** `skills/code-review/SKILL.md:1055-1060`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers name identity with the tree; does not establish claim-number continuation.
**Legibility-target:** for-orchestrator-synthesis

`:1055`: "`docs/reviews/code-fact-check-submitted-claims-<date>-<branch-slug>.md` with a `Commit: <current HEAD short"; `:1060`: "report (`docs/reviews/code-fact-check-report-<date>-<branch-slug>.md`)"; tree `:1271`: "code-fact-check-submitted-claims-<date>-<branch-slug>.md  (Stage 2.5 …)".

**Evidence:** `skills/code-review/SKILL.md:1050-1062`, `skills/code-review/SKILL.md:1271`

---

## Claim 26: "The merged report, its replicates and the submitted-claims report carry the same `<date>` and `<branch-slug>` as the rubric this review writes (the date, and the branch name with `/` replaced by `-`, per references/rubric.md), as in the tree above; the stage steps that write and read these files use the same names."

**Location:** `skills/code-review/SKILL.md:1285-1289`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every literal fact-check report name in skills/code-review/ (enumerated); does not establish name use in consumers that refer to the reports by description only (e.g. `SKILL.md:1108` "any current-run per-replicate report (matched by `Commit:` line…)"), which name no file and so cannot disagree.
**Legibility-target:** for-orchestrator-synthesis

`grep -rnE 'fact-check-report|submitted-claims|r\*\.md|replicate report' skills/code-review/ workflows/ patterns/` at HEAD (paraphrased — no quote available because the claim covers an enumeration across lines): every named form is `code-fact-check-report-<date>-<branch-slug>.md` (451, 553, 1060, 1267), `…-r<N>.md` (495; rubric.md:320), `…-r1.md`/`-r2.md`/`-r3.md` (502, 1268-1270), or `code-fact-check-submitted-claims-<date>-<branch-slug>.md` (1055, 1271). The only other hit, "downstream steps that glob `r*.md`" (`:506`), describes the hazard, not a name. The rubric date/slug rule is at `rubric.md:9-11` (claim 4). Executed corroboration: test 4 of the replication suite passes at HEAD (claim 30).

**Evidence:** `skills/code-review/SKILL.md:451`, `skills/code-review/SKILL.md:495-506`, `skills/code-review/SKILL.md:553`, `skills/code-review/SKILL.md:1055-1060`, `skills/code-review/SKILL.md:1265-1292`, `skills/code-review/references/rubric.md:320`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/head.log`

---

## Claim 27: "Within one review-fix loop, each pass rewrites these files in place, as it updates the rubric; a new date or branch means new files"

**Location:** `skills/code-review/SKILL.md:1290-1291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with rubric.md:14-16; does not establish what happens to submitted-claims or replicate files from an earlier pass that the current pass does not regenerate (e.g. a k=1 loop pass leaves a prior confirming pass's replicates, which rule 4's Commit filter then excludes).
**Legibility-target:** for-orchestrator-synthesis

rubric.md:14: "**Within one review-fix loop, keep updating the same file** — iterations 2 and 3 update statuses in place"; `:15-16`: "A *new* file is created only when the date or the branch changes." The SKILL.md sentence mirrors both.

**Evidence:** `skills/code-review/references/rubric.md:14-18`, `skills/code-review/SKILL.md:1290-1292`

---

## Claim 28: rubric.md rule 4: "each current-run per-replicate report** (this review's `code-fact-check-report-<date>-<branch-slug>-r<N>.md`, N = 1, 2, 3, named per SKILL.md's Output Locations, filtered to files whose `Commit:` line matches the current HEAD — the directory is git-tracked, so unfiltered globs read earlier runs' replicates"

**Location:** `skills/code-review/references/rubric.md:319-322`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the name and filter; does not establish the `#output-locations` anchor resolves (heading is `## Output Locations` at SKILL.md:1260, which GitHub slugs to `output-locations`).
**Legibility-target:** for-orchestrator-synthesis

Quoted above from `rubric.md:320-321`; the names match SKILL.md:1268-1270; the heading "## Output Locations" exists at SKILL.md:1260.

**Evidence:** `skills/code-review/references/rubric.md:318-326`, `skills/code-review/SKILL.md:1260`

---

## Claim 29: Usage comment "REPORT_PATH=docs/reviews/code-fact-check-report-<date>-<branch-slug>.md bats test/skills/code-fact-check-format.bats"

**Location:** `test/skills/code-fact-check-format.bats:6-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that REPORT_PATH overrides the fixture report; does not establish that a code-review merged report passes the format suite (the :18 comment says committed merged reports historically did not).
**Legibility-target:** for-orchestrator-synthesis

`helpers.bash:32-37`: "if [ -n \"${REPORT_PATH:-}\" ]; then if [ ! -f \"$REPORT_PATH\" ]; then … return 1 fi return 0".

**Evidence:** `test/skills/code-fact-check-format.bats:1-16`, `test/skills/helpers.bash:30-38`

---

## Claim 30: New test "no fact-check report is saved under a fixed, per-repo name" catches the old forms and the open `<branch-slug>-r*` glob, passes at HEAD, and fails on 7e6cf372's skill files (with the in-file comment "a -r* glob would also match another branch whose slug extends this one's with "-r..." (fix-foo-retry)")

**Location:** `test/skills/code-review-factcheck-replication.bats:63-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three runs below; does not establish that the regex catches every possible regression form — e.g. an open glob spelled `-r[0-9].md` or `-r?.md` (the first regex's `-r[0-9N*]` takes one character, so `-r[` does not match; the second grep is the literal `<branch-slug>-r*` only), or fixed names in skills other than code-review.
**Legibility-target:** for-orchestrator-synthesis

```
test/skills/code-review-factcheck-replication.bats:72-78
  hits=$(grep -rnE 'code-fact-check-(report(-r[0-9N*]|-r<N>|-r\{[0-9,]*\})?|submitted-claims)\.md' \
    "$REPO_ROOT/skills/code-review" "$REPO_ROOT/workflows" "$REPO_ROOT/patterns" || true)
  [ -z "$hits" ] || fail "fixed fact-check report name: $hits"
  # The stale-replicate guard deletes what it names; a -r* glob would also match
  # another branch whose slug extends this one's with "-r..." (fix-foo-retry).
  hits=$(grep -rnF -- '<branch-slug>-r*' "$REPO_ROOT/skills/code-review" || true)
  [ -z "$hits" ] || fail "open-ended replicate glob: $hits"
```
(excerpt ends :78; enclosing test continues to :81 — read)

Runs, cwd `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3`, 2026-12-15T02:57:51Z onward:
- `timeout 120 bats head/test/skills/code-review-factcheck-replication.bats` → exit 0, 19/19 ok (head.log).
- `timeout 120 bats old/…` (7e6cf372 skill files) → exit 1; test 3 and test 4 fail, test 4 listing all old fixed names (old.log).
- `timeout 120 bats -f 'fixed, per-repo' mid/…` (cdecb6a6 skill files) → exit 1, "open-ended replicate glob" at `SKILL.md:502` and `rubric.md:320` (mid.log).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-81`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/head.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/old.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/mid.log`

---

## Claim 31: Commit 2e0e581a: "The bats test now fails on any <branch-slug>-r* left in skills/code-review/ and scans workflows/ and patterns/ for fixed names (C1). A2, A5: reworded … A3, A4, C5: research doc corrected (20 eval reports, not 25; slug gloss; ownfile and old-guard nuances). … Adds this unit's pass-1 rubric and reports under per-review names."

**Location:** commit `2e0e581a` message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change against the HEAD tree and mid.log; does not establish that C2-C4 were deferred anywhere other than the research doc's "For the dev cycle" section, which does list C2 and C4's subject.
**Legibility-target:** for-orchestrator-synthesis

Test behaviour per claim 30. Research doc: "20 fixtures" (`:60`), ownfile nuance (`:41-46`), old-guard note (`:99-103`), slug gloss (`:90-91`, "Output Locations repeats the slug rule in a short gloss"). Per-review names: `docs/reviews/{code-review-rubric,code-fact-check-report,security-review,api-consistency-review}-2026-12-14-fix-fact-check-report-names.md` all exist (paraphrased — no quote available because the claim is about file names).

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md:41-46`, `docs/working/research-2026-12-15-fact-check-report-names.md:60`, `docs/working/research-2026-12-15-fact-check-report-names.md:99-103`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/mid.log`

---

## Claim 32: Commit 8f66744b: "criterion 2 (code-fact-check standalone name) deferred as a tentative pick; question in the research doc." (and the brief's status line open → done)

**Location:** commit `8f66744b` message; `docs/working/briefs/2026-12-15-fact-check-report-names.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief diff and the research doc's question; does not establish that the question has been filed in docs/working/questions.md (the research doc leaves that to the cycle).
**Legibility-target:** for-orchestrator-synthesis

Diff: "-Status: open / +Status: done". Research doc `:141-145`: "Question to file (tentative pick taken): criterion 2 is not done."; `skills/code-fact-check/SKILL.md` is absent from `git diff --stat main...HEAD`.

**Evidence:** `docs/working/briefs/2026-12-15-fact-check-report-names.md:1`, `docs/working/research-2026-12-15-fact-check-report-names.md:141-145`

---

## Claim 33: Commit cdecb6a6: "Tests: code-review-factcheck-replication.bats asserts the new names and that no code-review file names a fixed report path (fails on 7e6cf372)" and "gate code does not read these names" and "(69 failing cases)"

**Location:** commit `cdecb6a6` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD test file against 7e6cf372 and the gate grep; the cdecb6a6 version of the test was not run separately (its later strengthening only adds assertions).
**Legibility-target:** for-orchestrator-synthesis

old.log: test 4 "not ok … fixed fact-check report name" on 7e6cf372's files; gate-rg.log: rg exit 1; ed-cfc.log: 69 `not ok`.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/old.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/gate-rg.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/ed-cfc.log`

---

## Claim 34a: Commit cdecb6a6: "The stale-replicate guard and rubric.md's Confirmed-Good cross-check are narrowed to this review's own replicates, so no review deletes or reads another's."

**Location:** commit `cdecb6a6` message, paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard and rule 4 as they stood at cdecb6a6; does not establish anything about HEAD, where 2e0e581a narrowed them (claims 22a/22b).
**Legibility-target:** for-author

At cdecb6a6 both used an open glob: mid.log reports "`SKILL.md:502:   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md`, whose`" and "`rubric.md:320:per-replicate report** (this review's `code-fact-check-report-<date>-<branch-slug>-r*.md`,`". That glob matches another branch's files (`fix-foo-retry` for `fix-foo`, globdemo.log), so the guard could delete another review's reports — the defect pass 1 recorded as A1 and 2e0e581a fixed. Unlike the "25" and "states the names once" claims of the same message, this one has no Accepted-immutable row in `docs/reviews/override-log.md` (only rows 1132-1133 were added). Fix: none possible in the commit; record it like the other two if the log is meant to list every false claim in that message.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/mid.log`, `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/globdemo.log`, `docs/reviews/override-log.md:1132-1133`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md:21`

## Claim 34b: Commit cdecb6a6: "skills/code-fact-check/SKILL.md is left unchanged for now: any edit to it stales all … recorded code-fact-check eval reports (69 failing cases) until they are regenerated with live runs."

**Location:** commit `cdecb6a6` message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "left unchanged", "stales", and "69" parts; the "25" part is Incorrect and is already recorded (claim 1), so it is excluded here.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat main...HEAD` lists no `skills/code-fact-check/` file; ed-cfc.log shows 69 `not ok` after a one-line edit.

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/fc-r3/ed-cfc.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 34a** (commit `cdecb6a6` message): "narrowed to this review's own replicates, so no review deletes or reads another's" was false at that commit (open `-r*` glob; A1). Fixed at HEAD by 2e0e581a, but unlike the commit's other two false claims it has no Accepted-immutable row in `docs/reviews/override-log.md`.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-15-fact-check-report-names.md:28-29`): suffix-last is the majority prior-art form (271 files), not the only one (24 put `final-rN` before the date).
- **Claim 17** (`docs/working/research-2026-12-15-fact-check-report-names.md:150-152`): Q-468's branch writes the fixed merged and submitted-claims names but its own replicate names.
- **Claim 22b** (`skills/code-review/SKILL.md:508-509`, `:1291-1292`): exact names still collide when another branch's slug is this one's plus `-r1`/`-r2`/`-r3` (`fix/foo-r1`'s merged report = `fix/foo`'s r1 replicate); the guard would delete it, against "a review never … deletes another review's reports". Not in the pass-1 rubric.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r3.md (in the worktree), structured per the code-fact-check skill.
- Answered: all five brief focus areas. (1) The guard names -r1/-r2/-r3 exactly, the fix-foo-retry example is true (executed), and it agrees with rubric.md:16 and rule 4; residue: slug-plus-`-rN` collision (22b). (2) Every stage step uses the identical name forms (enumerated, 26). (3) No fixed name or open `<branch-slug>-r*` glob remains in skills/code-review, workflows, patterns; the suite passes 19/19 at HEAD and fails on 7e6cf372 and on cdecb6a6 (executed, 30). The regex does not catch `-r[0-9]`/`-r?` glob spellings. (4) The research doc's counts (20 reports, 69 cases), report_stamp, ownfile, rubric-check.sh, gate grep, FP-064/083, Q-328 [3] and the options table are verified; prior-art and Q-468 wording are Mostly accurate. (5) Commit messages: 2e0e581a and 8f66744b are verified; cdecb6a6's "no review deletes or reads another's" was Incorrect at that commit and has no override-log row; the two appended rows are accurate.
- Out of scope: code-quality judgments; whether option [2] is the right choice; pass-1 review artifacts except where cited; skills/code-fact-check/SKILL.md (unchanged by design).
- Escalate: Claim 34a (a missing Accepted-immutable row, or a deliberate omission) and Claim 22b (whether the `-rN` slug collision deserves a note or a Consider row) are author/orchestrator calls. No blocking-grade finding against the HEAD tree.
