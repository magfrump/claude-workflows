Commit: 258c310c
# Code Fact-Check Report

**Commit:** 258c310c
**Replication:** k=3 replicate
**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (branch `fix/critic-report-names`)
**Scope:** full branch, `git diff main...258c310c -- . ':!docs/reviews'` (research doc, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, five files under `test/skills/`) plus the five branch commit messages (`git log main..HEAD`); merge base e832cdb4
**Checked:** 2026-12-15
**Total claims checked:** 66
**Summary:** 52 verified, 9 mostly accurate, 2 stale, 1 incorrect, 2 unverifiable

Execution logs (scratch, outside the repo; each path is given in full in Evidence): `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/`. Executed runs:

- E1: `timeout 300 bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`, cwd the worktree, 2026-12-15T21:06:25Z, exit 0, `1..27`, all ok → `bats-run.txt`.
- E2: `timeout 580 bash mutate.sh` (14 mutations, each on a fresh copy of `git archive HEAD` of `skills/code-review scripts/lib test/skills/... workflows patterns`; never the worktree), cwd the scratch dir, 2026-12-15T21:07:53Z, exit 0 → `mutations.txt`, `m-*.log`. The unmutated copy fails only test 25 (it greps `docs/decisions/log.md`, absent from the copy) → `base.log`; test 25 is ignored in every mutation result below. M16 (test's own `branch_key` mutated to `/`→`-`) run separately, appended to `mutations.txt`.
- E3: `timeout 400 bats test/skills/{api-consistency-reviewer,architecture-review,performance-reviewer,security-reviewer}-{eval,format}.bats`, cwd the worktree, 2026-12-15T21:10:34Z, exit 0, `1..106`, 106 ok (3 of them `# skip`), 0 not ok → `critic-suites.txt`.
- E4: `timeout 200 scripts/hermeticity-lint --root .`, cwd the worktree, 2026-12-15T21:11:27Z, exit 0 → `hermeticity.txt`.
- E5: `git check-ref-format --branch <name>` over 12 names, cwd the worktree, exit 0 → `refformat.txt` (timestamped first line).
- E6: `ownfile` sourced from `scripts/lib/dev-cycle-read.sh` on four names, cwd the worktree, ~21:09Z, exit 0 → `ownfile-probe.txt`.
- E7: name counts over `git ls-tree --name-only e832cdb4 docs/reviews/` (2177 entries) → `main-reviews.txt`, `name-counts.txt` (timestamped).
- E8: `git grep` searches on e832cdb4 and the FP grep → `greps.txt` (timestamped).

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`); no claim below matches a logged pattern (the closest class, "a specific measured value quoted from an artifact set", was checked for every count: all counts recompute).

---

## Claim 1: "Each with one example from `docs/reviews/` on main (e832cdb4)" (the seven example names in the shapes table)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:9-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that all seven quoted example file names exist in e832cdb4's `docs/reviews/`; does not establish that each is the only or most typical example of its shape.
**Legibility-target:** for-orchestrator-synthesis

Every name (`security-review-2026-12-15.md`, `code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md`, `code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md`, `security-review-final-2026-12-15-health-check-getcwd-warning.md`, `code-fact-check-report-final-r1-2026-12-15-health-check-getcwd-warning.md`, `code-review-rubric-2026-12-15-health-check-getcwd-warning.md`, `security-review-2026-12-15-lite-review-pin-sonnet-p1.md`) printed `yes` against the e832cdb4 tree listing; `security-reviewer-review-2026-10-04-build-loop-u0a.md`, `security-review-2026-09-25-q062-q063-iter2.md` and `security-review-q092b-2026-10-15.md` exist for the elided rows (paraphrased — no quote available because the evidence is a directory listing, not a snippet).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/main-reviews.txt`

---

## Claim 2: "`security-review-2026-12-15.md` (the file both `feat/no-workflow-baseline-arm` and main added on 2026-12-14)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that commits on both lines of history added that path, dated 2026-12-14 (-0800); does not establish the gate's refusal text itself, which only the brief records.

`git log --diff-filter=A f594e368 -- docs/reviews/security-review-2026-12-15.md` gives `f5011719 2026-12-14 16:52:01 -0800 docs(reviews): code-review pass 1 for the no-workflow baseline arm`; on main's history the add is `009ad132 2026-12-14 17:45:34 -0800 docs(research): review pass 1 fixes, P7 probe, hardened harness`. The brief (`git show main:docs/working/briefs/2026-12-15-critic-report-names.md`) says "`feat/no-workflow-baseline-arm` at f594e368 and main both added `docs/reviews/security-review-2026-12-15.md`".

**Evidence:** git history (commits f5011719, 009ad132); `docs/working/briefs/2026-12-15-critic-report-names.md` (main)

---

## Claim 3: "`security-reviewer-review-2026-…-build-loop-u0a.md` (12 for u0a-u0c, 4 to 24 for later units)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-unit counts of skill-named critic reports (`<skill>-review-…-build-loop-<unit>.md`, skill kinds security-reviewer, performance-reviewer, api-consistency-reviewer, architecture-review, ui-visual-review) on e832cdb4; does not cover non-`build-loop-` suffixes (`-final.md`, `-i2.md`, `-confirm.md`), which the row does not count.

`name-counts.txt` gives 12 each for `u0a`, `u0b`, `u0c`, and for later units values from 4 (`u1a`, `u1b`, `u2a`, …) to 24 (`u2a3b`).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/name-counts.txt`

---

## Claim 4: "The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049`) … compared lower-cased, nothing below a subdirectory … passes `security-review-final-…-health-check-getcwd-warning.md`; refuses `…-lite-review-pin-sonnet-p1.md`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line number, the subdirectory and suffix rules and the two example verdicts with their brief stems; the lower-casing is the caller's (floor passes a lower-cased path, srules requires an all-lower-case path), not `ownfile`'s own.

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

E6 printed `pass security-review-final-2026-12-15-health-check-getcwd-warning.md` (stem `2026-12-15-health-check-getcwd-warning`) and `refuse security-review-2026-12-15-lite-review-pin-sonnet-p1.md` (stem `2026-12-15-lite-review-pin-sonnet`, both briefs under `briefs/closed/` on e832cdb4). `scripts/lib/dev-cycle-read.sh:1096-1097` call it with `$lp` (lower-cased); `scripts/build-loop.sh:1704` comment: "an own file counts only when the whole path is lower case".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `scripts/lib/dev-cycle-read.sh:1090-1097`, `scripts/build-loop.sh:1699-1712`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/ownfile-probe.txt`

---

## Claim 5: "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names matching `^<one of the 8 tree kinds>-review-YYYY-MM-DD\.md$` on e832cdb4; does not cover skill-named kinds (none of that shape exists either).

`name-counts.txt`: `date-only critic: 36`; the same regex with an optional `-reviewer` also gives 36.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/name-counts.txt`

---

## Claim 6: "the rest carry a slug, a pass label or both, in many orders (the rows above), most of them a loop's own"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that many orders exist (Claim 1's rows); does not establish the "most of them a loop's own" proportion, which a name does not record.
**Legibility-target:** for-orchestrator-synthesis

Whether a report was written by a build loop is not recorded in its name, and the doc gives no counting rule (paraphrased — no quote available because the claim is about provenance absent from the file names). Already acknowledged on the rubric as C21. Needed: a per-file attribution (e.g. the commit that added each file carries a `Build-loop-gate:` trailer on its merge).

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:23`; `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (row C21)

---

## Claim 7: "code-review's Step 1 finds the loop's rubric 'among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`'. A loop's rubric is named after the brief stem … so Step 1 finds nothing and every loop pass falls back to full-branch scope. … The first-red short-circuit has the same blind spot."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's Step 1 text and the loop rubric names on main whose branch slug differs from the brief slug (every open brief's `Branch:` on main has a `type/` prefix, so the slugs differ); does not cover a hypothetical brief whose branch slug equals its stem's slug.

Main's Step 1 (removed lines in the diff) read "among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`"; the loop rubric `code-review-rubric-2026-12-15-health-check-getcwd-warning.md` belongs to branch `test/health-check-getcwd-warning` (slug `test-health-check-getcwd-warning`) (paraphrased — no quote available because the evidence spans the removed diff lines and the brief's `Branch:` line).

**Evidence:** `git show e832cdb4:skills/code-review/SKILL.md` (Step 1, lines 111-121), `docs/working/briefs/closed/2026-12-15-health-check-getcwd-warning.md` (e832cdb4)

---

## Claim 8: "`{critic-name}` is read two ways. … Older loops read the skill name into it (`security-reviewer-review-…`), and newer ones read the tree's kind (`security-review-…`)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both name families exist on e832cdb4 (208 skill-named, many tree-kind); does not establish which loop wrote each.

E7 counts 208 names starting `<skill>-review-` and the tree-kind names of Claim 1 (paraphrased — no quote available because the evidence is a directory listing).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/main-reviews.txt`

---

## Claim 9: "Collisions in the current shapes" (date-only; `/` as `-`; suffix after the slug, "The stale-replicate guard of one review can then delete the other's report"; "git allows `--` in a branch name (`feat--x`)")

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each collision under main's name rules and git's acceptance of `feat--x`; does not establish that any of these collisions has occurred other than the 2026-12-14 one.

E5: `ok   feat--x`, `ok   fix/foo-r1`. Main's guard deleted `code-fact-check-report-<date>-<branch-slug>-r1.md` "whose `Commit:` line does not match the current HEAD" (removed lines in the diff), which for `fix/foo` is `fix/foo-r1`'s merged name.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/refformat.txt`; `git show e832cdb4:skills/code-review/SKILL.md` (stale-replicate guard, ~:502-508)

---

## Claim 10: "Every other file that names a critic report path" (the two searches, their hits and line numbers)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:38-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cited path:line on e832cdb4 (`SKILL.md:917,1014,1276-1283`, `security-reviewer/SKILL.md:578`, `architecture-review/SKILL.md:195,209,235,489`, `performance-reviewer/SKILL.md:316`, `api-consistency-reviewer/SKILL.md:387`, `ui-visual-review/SKILL.md:340`, `patterns/orchestrated-review.md:66`, `rubric.md:9-10,246,320`, `code-review-factcheck-replication.bats:52-81`, `*-format.bats:7`, `helpers.bash:94`, `questions-doc.bats:447`, `live-verify-gate.bats:501`, `dependency-upgrade/SKILL.md:60`); does not establish that the wider search finds nothing else relevant (it also hits `workflows/pr-prep.md`'s `pre-mortem-<branch-slug>.md`, a working doc, not a report).

`greps.txt` reproduces each hit at the cited line, e.g. `e832cdb4:skills/code-review/SKILL.md:917:6. Instruct the agent to save its critique as \`docs/reviews/{critic-name}-review-{date}.md\`` and `e832cdb4:skills/security-reviewer/SKILL.md:578:When run standalone, save your critique as \`docs/reviews/security-review-{date}.md\``.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/greps.txt`, `skills/dependency-upgrade/SKILL.md:60`

---

## Claim 11: "Failure-pattern grep: FP-064, FP-083, FP-088" with their glosses and "`docs/failure-patterns.md` is outside this brief's Paths"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep's hits, the entries' symptoms, FP-064's fix commit, and the brief's Paths line; does not judge whether a new FP entry was warranted.

```
docs/failure-patterns.md:206 - **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings ... ref:5aed5d6
docs/failure-patterns.md:225 - **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob ...
docs/failure-patterns.md:230 - **FP-088** 2026-07-31 symptom:unanimity-overstated-across-families-and-replicates ...
```

`5aed5d613 fix(code-review): date-stamp the rubric instead of overwriting it`. The brief's `Paths:` line does not list `docs/failure-patterns.md`.

**Evidence:** `docs/failure-patterns.md:206,225,230`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/greps.txt`

---

## Claim 12: "Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing). One edit to any of those SKILL.md files fails that skill's eval and format suites."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:56`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers report and stamp counts, the stamp's hash input (`skills/<skill>/`), the 106-ok run at 258c310c (the four skills are unchanged on the branch), and that both eval and format suites check the stamp; does not execute an edit to a SKILL.md.

```bash
# test/skills/runner-contract.bash:223-226
report_stamp() {
  local sk="$1" skill="$2" fixture="$3"
  printf '%s\n' "$REPORT_STAMP_FORMAT"
  printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"
```
(excerpt ends :226; enclosing `report_stamp()` continues to :230 — read)

Format suites call `resolve_skill_report` (`test/skills/security-reviewer-format.bats:12`), which runs `check_report_stamp` (`test/skills/helpers.bash`, `resolve_skill_report`); eval suites via `test/skills/eval-helpers.bash:69`. E3: `1..106`, 106 ok, 0 not ok. Report counts 8/7/7/8 (`ls test/skills/<skill>/output/*.report.md`), 30 in all.

**Evidence:** `test/skills/runner-contract.bash:203-230`, `test/skills/eval-helpers.bash:69`, `test/skills/security-reviewer-format.bats:9-15`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/critic-suites.txt`

---

## Claim 13: "For a self-merge brief, a path with a character outside `[A-Za-z0-9._/-]` (`NAMECHARS`, `pathform`) is refused. A loop's own file also has to be all lower case."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the NAMECHARS set, the strict self-merge refusal and the own-file lower-case rule; does not cover review-policy merges, where other bytes may pass.

```bash
# scripts/lib/dev-cycle-read.sh:208
NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'
```
```bash
# scripts/build-loop.sh:1633
  if [[ "$8" == strict ]] && ! pathform "$6"; then DENY="not an allowed path form for a self-merge (letters, digits and . _ - / only; ...
```
(excerpt ends inside the line; enclosing function continues — read) `scripts/build-loop.sh:1712`: `[[ "$2" != "$3" ]] || ! ownfile "$2" "$1" "$4" || return 0` (own file only when the path equals its lower-cased form).

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-218`, `scripts/build-loop.sh:1616-1640`, `scripts/build-loop.sh:1699-1715`

---

## Claim 14: "Prior pruning grep: no matches found for `branch.slug|report name|per-review name|separator` in `docs/decisions/` (only decision 018's unrelated shell separators)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep on e832cdb4 and on the worktree; does not judge relevance beyond the file hit.

`git grep -lE ... e832cdb4 -- docs/decisions/` lists only `docs/decisions/018-argv-exec-over-shell-string-interpolation.md`.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/greps.txt`

---

## Claim 15: "[4] fails B1 for suffixes (`fix/foo-r1` merged against `fix/foo` replicate 1 only moves to `fix..foo-r1`, which still collides), and fails B2 unless loops use something else." / "[7] fails B2 (`ownfile` refuses any path below `docs/reviews/<dir>/`) and B4."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two prune reasons against the name algebra and `ownfile`; does not re-score the soft axes.

With labels after the key, `code-fact-check-report-<date>-fix..foo-r1.md` is both names. `ownfile` requires `"$b" != */*` (`scripts/lib/dev-cycle-read.sh:1053`), so a subdirectory path is never own.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`

---

## Claim 16: "[5] passes the hard lines, but collisions are only improbable … It survives, weakly." (and the matrix's "◐ 4/4 hard" for [5])

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:82`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers candidate [5] as the doc defines it at :72 (`<date>-<8 hex of sha256(branch)>`, no loop carve-out) against B1 and B2; does not affect the chosen design [6].
**Legibility-target:** for-author

B1 is "no two reviews can collide" (:61); the same sentence concedes [5]'s collisions are "only improbable", so it does not meet B1 as written. B2 (loop names pass `ownfile`): a loop name `security-review-<date>-<hash>.md` does not end in `-<stem>.md`, and `ownfile` accepts only `"$b" == "$2.md" || "$b" == *"-$2.md"` (`scripts/lib/dev-cycle-read.sh:1053`); [4] at :80 is pruned on exactly this ground ("fails B2 unless loops use something else"), so the record treats the two candidates inconsistently. A reader grepping the pruned-candidate list for a hash scheme would take it as gate-compatible. Precise version: "[5] fails B2 as specified (and meets B1 only probabilistically); with a loop carve-out like [6]'s it would pass B2".

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:61,72,80,82,103`, `scripts/lib/dev-cycle-read.sh:1053`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/ownfile-probe.txt` (the suffix rule exercised)

---

## Claim 17: "Why [6] cannot collide" (kinds prefix-free; label before key, key starts with a year; stems lowercase/digits/hyphens, other keys `_`; git refuses `..` and a leading `.` in a part, so `/`→`..` is one-to-one, two dots = `/`, three = `./`; `.pr<N>`/`.<sha>` name no branch; `pr<N>` not hex)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:86-89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each premise and the injectivity of the encoding over names git accepts; does not cover collisions with report names written before the rule (Claim 31) or case-folding file systems (Claim 19).

E5: `BAD a..b`, `BAD a/.b`, `BAD .a`, `BAD a.`, `BAD x/.pr42`, `ok a./b`, `ok a.-b`, `ok a/b.c`, `ok a_b`. So after a `/` the next character is never `.`, and a part may end in `.` only when not last, giving runs of exactly one, two (`/`) or three (`./`) dots. Brief stems: `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` (`scripts/lib/dev-cycle-read.sh:225`) and dev-cycle's "the slug is lowercase letters, digits and hyphens only" (`skills/dev-cycle/SKILL.md:1079-1080`); all 225 brief files on main match `^YYYY-MM-DD-[a-z0-9-]+\.md$`. The 11 tree kinds are prefix-free (paraphrased — no quote available because the check is over the tree listing at `skills/code-review/SKILL.md:1274-1287`). Test 6 (E1) builds 572 names over 13 keys and finds no duplicate.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/refformat.txt`, `scripts/lib/dev-cycle-read.sh:225-226`, `skills/dev-cycle/SKILL.md:1079-1083`, `test/skills/code-review-report-names.bats:112-133`

---

## Claim 18: "Every key form keeps a `-` right after the date, so the gate's rubric reader still groups a review's dated rubrics and reads only the newest (a bats case holds the pattern to the gate's text)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex match of all key forms and the test's text pin; grouping happens only among rubrics in one merge's changed paths (`rl_ps`), which the sentence does not say.

```bash
# scripts/lib/rubric-check.sh:291-296
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
    else files+=("$p"); fi
```
(excerpt ends :296; enclosing `rubric_lines()` continues past :330 — read to the end of its loop over `files`). Test 8 passes (E1); M11 (regex changed in a copy of `rubric-check.sh`) fails test 8 (E2).

**Evidence:** `scripts/lib/rubric-check.sh:281-330`, `test/skills/code-review-report-names.bats:162-176`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt`

---

## Claim 19: "Two branches that differ only in case already collide as loose refs on a case-insensitive file system, so the rule adds no new collision there."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:91`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing executed; the loose-ref half matches git's documented behaviour, but whether packed refs or reftable let such branches coexist (making the report-name collision new) was not tested.
**Legibility-target:** for-orchestrator-synthesis

The sandbox file system is case-sensitive, so neither the loose-ref collision nor a `docs/reviews/` case collision can be reproduced here (paraphrased — no quote available because the claim concerns file-system behaviour outside the repo). Needed: a run on a case-insensitive volume (macOS default APFS) creating `Feat/x` and `feat/x` with and without `git pack-refs`.

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:91`

---

## Claim 20: Decision matrix row "6 ★ stem or date.branch"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:102`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's label only; the card below it (:107) and candidate text (:73) carry the current `<date>-_<branch>` form.
**Legibility-target:** for-author

```
# docs/working/research-2026-12-15-critic-report-names.md:102
   6 ★ stem or date.branch    ● ~1 day   ● low   ● 4/4 hard  ◐ `..` reads oddly in a name
```
:73 says "As first written the non-loop key was `<date>.<branch>`; … so the marker moved to `-_`", and the card at :107 reads "`<date>-_<branch with / as ..>` otherwise". The matrix row still names the pre-pass-1 form; it should read "stem or date-_branch".

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:73,102,107`

---

## Claim 21: "A script under `skills/code-review/` would be the first skill script there"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:124`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the directory's contents; does not weigh the S4/S6 argument.

`skills/code-review/` holds `SKILL.md` and `references/{chat-synthesis,override-log,rubric}.md` only (paraphrased — no quote available because the claim is about directory layout, not a snippet).

**Evidence:** `skills/code-review/`

---

## Claim 22: "(iii) needs the pass number, which code-review does not know: `--loop-pass` carries no count."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:133`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag's definition; does not establish that no other input (rubric's `Fact-check runs:` line) could supply a count.

`skills/code-review/SKILL.md:246`: "`--loop-pass` — mark this run as a **non-final pass of a review-fix loop**"; the flag takes no argument (paraphrased — no quote available because the absence of an argument is shown by the whole flag list at :240-260, not one line).

**Evidence:** `skills/code-review/SKILL.md:240-260`

---

## Claim 23: "Earlier passes stay reachable in `git log` when they were committed: pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep's rule and this loop's two commits of pass reports; does not establish that every build loop commits per pass.

`workflows/pr-prep.md:25`: "**Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging". Pass-1 reports in 435b9d65 (six files under `docs/reviews/`), pass-2 reports in 7a86f525 (`git show --stat`).

**Evidence:** `workflows/pr-prep.md:25`, commits 435b9d65, 7a86f525

---

## Claim 24: "code-review passes every dispatched critic its path (Stage 2 step 6) … architecture-review's `security-review-*.md` glob still matches the new names."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:142`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step-6 instruction and glob matching of both key forms; does not establish which file architecture-review's "most recent" picks (rubric C15).

`skills/code-review/SKILL.md:919`: "Instruct the agent to save its critique as `docs/reviews/<kind>-<key>.md`"; `skills/architecture-review/SKILL.md:209`: `ls docs/reviews/security-review-*.md 2>/dev/null`, which matches `security-review-2026-12-15-_feat..x.md` and `security-review-2026-12-15-critic-report-names.md`.

**Evidence:** `skills/code-review/SKILL.md:919-921`, `skills/architecture-review/SKILL.md:195-220`

---

## Claim 25: "Gate's rubric reader … groups canonical names … for the merge gate and for `scripts/lib/landings.sh` … Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:165`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both callers and both cited comment lines; does not cover behaviour beyond Claim 18.

`scripts/lib/rubric-check.sh:242`: "(code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read"; `scripts/build-loop.sh:530`: "ends .md (of code-review-rubric-DATE-SLUG.md names, only"; callers `scripts/build-loop.sh:1946,1963` and `scripts/lib/landings.sh:91` (`l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")" || l=""`).

**Evidence:** `scripts/lib/rubric-check.sh:233-243`, `scripts/build-loop.sh:528-531,1946,1963`, `scripts/lib/landings.sh:91`

---

## Claim 26: "`ownfile` is a suffix match …: a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suffix acceptance; does not establish that any real branch is so named.

E6: `ownfile docs/reviews/security-review-2026-12-15-_fix..x-2026-12-15-critic-report-names.md 2026-12-15-critic-report-names A` printed `suffix-pass nonloop`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1053`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/ownfile-probe.txt`

---

## Claim 27: "`2026-12-14-foo` and `2026-12-15-foo` are two briefs to the skill but one slug to `rubric_lines`, which then reads only the newer rubric. Advisory output only."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grouping key (`BASH_REMATCH[2]` = `foo` for both) when both rubrics are among one merge's changed paths; does not occur otherwise, since `rubric_lines` reads only the merge's paths.

See the quote in Claim 18 (`scripts/lib/rubric-check.sh:291-296`); rubric_lines "never change a verdict or an exit code" (`scripts/lib/rubric-check.sh:5`).

**Evidence:** `scripts/lib/rubric-check.sh:1-10,281-296`

---

## Claim 28: "The gate libs' headers (`scripts/lib/dev-cycle-read.sh:13-14`, and `scripts/lib/rubric-check.sh`) do not list `test/skills/code-review-report-names.bats`, which sources the first and copies the second's dated-rubric pattern"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two headers and the test's use of both libs; does not judge whether the headers must list it.

`scripts/lib/dev-cycle-read.sh:13-14`: "A change here must pass test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats)." `rg code-review-report-names scripts/` finds nothing. The test sets `LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"` (`test/skills/code-review-report-names.bats:17`) and greps the pattern in `rubric-check.sh` (:164).

**Evidence:** `scripts/lib/dev-cycle-read.sh:13-14`, `scripts/lib/rubric-check.sh:1-10`, `test/skills/code-review-report-names.bats:17,163-165`

---

## Claim 29: "Run in another checkout, its files could reach main before the loop's and the loop's self-merge would be refused (fails closed). `--pr` never takes this route."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `ownfile`'s added-only rule and the skill's `--pr` exclusion from the `Branch:` route; does not cover the instructions route ("the run's instructions name it"), which is independent of `--pr`.

`ownfile` requires `"$3" == A` (`scripts/lib/dev-cycle-read.sh:1053`), so a review file already on main is modified (M), not own, and the floor refuses it (`FLOOR_WHY=review`, :1097). `skills/code-review/SKILL.md:1300-1301`: "or its `Branch:` line names the branch under review and the run has no `--pr`".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054,1090-1097`, `skills/code-review/SKILL.md:1299-1301`

---

## Claim 30: "`workflows/review-fix-loop.md:49`: its Carried-forward trigger ('a new dated rubric file') never fires in a build loop, whose key never changes"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:170`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted "new dated rubric file" half of the trigger; the other half ("a new loop") can still fire on the same file.

`workflows/review-fix-loop.md:49`: "When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, the new rubric opens with one [Carried forward table]".

**Evidence:** `workflows/review-fix-loop.md:49`

---

## Claim 31: "Transition, today only: an old-shape non-loop rubric `code-review-rubric-<date>-<slug>.md` could share a name with a new loop rubric whose brief stem is exactly `<date>-<slug>`, the same day. From tomorrow, new non-loop names use `-_`, and old files are dated in the past."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the collision condition and the current tree (no open brief's stem is the key of any existing review file); does not cover briefs still open from before the merge day.
**Legibility-target:** for-author

A loop's key carries its brief's date, not the review's date (`skills/code-review/SKILL.md:1301-1305`: "the key stays the same for the loop's whole life, across days and dispatches"). So the window is not "today": any brief dated on or before the merge day that is still open can later add `code-review-rubric-<its stem>.md`, and that name equals an old-shape non-loop rubric of the same date and slug. Main has one such brief, `2026-12-14-override-log-prefilter` (Status: open, Branch `feat/override-log-prefilter`); no file under `docs/reviews/` on main ends in `-<stem>.md` for any of the six other open briefs (checked, empty result). Precise version: "until every brief dated on or before the merge day has closed".

**Evidence:** `skills/code-review/SKILL.md:1299-1306`, `docs/working/briefs/2026-12-14-override-log-prefilter.md` (main)

---

## Claim 32: "Agents derive the key from prose: a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers Step 1's fallback and the short-circuit's once-per-loop bound; does not cover the extra rubric file a misspelled key would also write.
**Legibility-target:** for-author

Step 1's fallback is as stated: "If there is no such file … use full-branch scope" (`skills/code-review/SKILL.md:121-123`). But the same lookup gates the first-red short-circuit's once-per-loop bound: "If no canonical rubric exists yet … there is no marker, so the short-circuit is allowed" (`skills/code-review/SKILL.md:757-758`). A misspelled key therefore also lifts the bound and lets a second pass defer the critics. The skill's own motive for the bound is recall: "security then found 2 High ('don't merge') issues that round 1 could have fixed" (`:741-742`). The final full-panel pass limits the loss, but "loses no recall" overstates it. :26 notes the short-circuit's blind spot for main; :176 leaves it out.

**Evidence:** `skills/code-review/SKILL.md:111-126`, `skills/code-review/SKILL.md:738-762`

---

## Claim 33: Step 1's loop-pass lookup — "in a build loop, the one file named after its brief's stem; otherwise the file with the latest date among those whose name is exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)"

**Location:** `skills/code-review/SKILL.md:111-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of Step 1's restated forms with Output Locations (stem key; `<date>-_<branch>` with `/` as `..`; `--pr` and detached excluded from the loop-pass default by "none of the flags above" and :126); does not establish that the agreement is pinned: M3 (Step 1's form changed to `<date>.<branch>`) failed no test (E2).

Output Locations: "`<date>-_<branch>`, the review's date, then `-_`, then the branch under review with each `/` written as `..`" (`:1307-1308`). Step 1's text matches it. `:126`: "If the branch has no name (detached HEAD), do not guess: require an explicit `--range` or `--full`."

**Evidence:** `skills/code-review/SKILL.md:111-131`, `skills/code-review/SKILL.md:1299-1312`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M3)

---

## Claim 34: Stage steps "named per [Output Locations]" — k=1 report (:454), replicate path (:498-499), stale-replicate guard (:505-506), merge (:556), short-circuit lookup (:753-754, via Step 1), Stage 2 step 6 (:919-921), Stage 2.5 steps 3-4 (:1063, :1068), Deliverable 2 (:1259)

**Location:** `skills/code-review/SKILL.md:454`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each step names its file by `<key>` and links `#output-locations` (step 6 links it inline; the short-circuit cites Step 1); does not cover the goal-preamble example (:1018), which is an example, not a step.

E.g. `:556`: "Produce the canonical `docs/reviews/code-fact-check-report-<key>.md` (named per [Output Locations](#output-locations))"; `:1068`: "report (`docs/reviews/code-fact-check-report-<key>.md`, named per [Output Locations](#output-locations))"; `:753-754`: "read the loop's rubric (identified as in [Step 1](#step-1-determine-scope)'s loop-pass default range)". Each named path agrees with the tree at `:1274-1279`.

**Evidence:** `skills/code-review/SKILL.md:454,497-507,556,753-754,919-921,1018,1062-1068,1259,1274-1287`

---

## Claim 35: "those three names exactly, never a glob: one over the replicate label matches every review's replicates"

**Location:** `skills/code-review/SKILL.md:504-511`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a glob over the label with no key (`code-fact-check-report-r*`), which matches every review's replicates under the new tree; does not cover a key-anchored glob (`r*-<key>.md`), which matches far less (it can still match a key that ends in `-<key>`).

Under the tree (`:1276-1278`) every review's replicates start `code-fact-check-report-r<N>-`, so `code-fact-check-report-r*` matches them all (paraphrased — no quote available because the claim is about glob matching over the name set, not one snippet).

**Evidence:** `skills/code-review/SKILL.md:504-517,1276-1278`

---

## Claim 36: First-red short-circuit's rubric text agrees with the rule ("If no canonical rubric exists yet … When the loop's rubric is a new day's file (outside a build loop), the pass that creates it copies any marker line … from the previous dated file")

**Location:** `skills/code-review/SKILL.md:757-762`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Output Locations (new files only outside a build loop on a new date) and with rubric.md:18-19; does not judge the bound itself.

`:760`: "When the loop's rubric is a new day's file (outside a build loop), the pass that creates it copies any marker line"; rubric.md:18-19: "Outside a build loop, a new date mid-loop is a continuation, not a new review: the new file copies the `Commit:` stamp and any marker line from the previous one."

**Evidence:** `skills/code-review/SKILL.md:753-762`, `skills/code-review/references/rubric.md:15-20`

---

## Claim 37: "**Per-review names.** This is the one statement of the rule; Step 1, the stage steps and references/rubric.md use it by its `<key>`."

**Location:** `skills/code-review/SKILL.md:1293-1295`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the rule's parts appear; the full rule (kinds, label placement, stem route, `--pr`, detached, encoding, collision argument) is stated only here; does not establish that the partial restatements are pinned to it.
**Legibility-target:** for-author

Step 1 does more than use `<key>`: it restates the stem selection and the non-loop form with its encoding, "exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)" (`:115-116`). rubric.md:11-12 restates both forms by example. These restatements were added on purpose (rubric C3), and they agree today (Claim 33). Still, "the one statement … use it by its `<key>`" is imprecise, and M3 shows that a drift in Step 1's restatement fails no test (E2). This is the same class as override-log row 1133 (`fix/fact-check-report-names`). Precise version: "the one full statement; Step 1 repeats the non-loop form for its lookup".

**Evidence:** `skills/code-review/SKILL.md:111-118,1293-1323`, `skills/code-review/references/rubric.md:9-12`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M3)

---

## Claim 38: "the key is `<stem>` … Every name then ends in `-<stem>.md`, which is what the build-loop gate counts as the loop's own review file (`ownfile` in `scripts/lib/dev-cycle-read.sh`)"

**Location:** `skills/code-review/SKILL.md:1299-1304`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 44 kind × label names for stem `2026-12-15-critic-report-names` passing the real `ownfile` with status A, and the names being all lower case (srules' extra condition); does not cover a modified (M) review, which is never own.

Test 7 sources the lib and runs `ownfile` on every tree kind with labels '' and r1..r3 (E1 ok). M7 (`ownfile` made to return 0) fails test 7's armed half (E2).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `test/skills/code-review-report-names.bats:138-153`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/bats-run.txt`

---

## Claim 39: "'In a build loop', here, in Step 1 and in `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it."

**Location:** `skills/code-review/SKILL.md:1305-1306`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of "build loop" in `skills/code-review/`; does not judge the definition itself.
**Legibility-target:** for-author

The sentence lists three places, but the first-red short-circuit, which is not Step 1, also uses the defined sense: "When the loop's rubric is a new day's file (outside a build loop)" (`:760`). `:691` uses "a build loop" in a different sense, "any run with no user to answer (a build loop, a headless or scheduled run)", so its unscoped reading is not the defined one. Precise version: add "and in the short-circuit's step 6", or scope the definition to name keys.

**Evidence:** `skills/code-review/SKILL.md:113-117,691,760,1305-1306,1327-1328`, `skills/code-review/references/rubric.md:12,17-18,28`

---

## Claim 40: Non-loop key and worked examples ("branch `feat/x` gives `security-review-2026-12-15-_feat..x.md` and `feat-x` gives `security-review-2026-12-15-_feat-x.md`"; `.pr<N>` as `2026-12-15-_.pr42`; detached as `2026-12-15-_.a1b2c3d`)

**Location:** `skills/code-review/SKILL.md:1307-1312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the examples' agreement with the stated rule and their pinning by tests 5 and 8; does not cover non-NAMECHARS characters, kept as-is (fine for non-loop names; never loop-own).

Test 5 rebuilds the `feat/x`, `feat-x`, `fix/foo-r1` and `fix/foo` r1 examples with the test's `branch_key` and finds each in Output Locations (E1). M5 (examples changed to `2026-12-15.feat..x`) fails test 5; M12 (`.pr42` example changed) fails test 8 (E2).

**Evidence:** `skills/code-review/SKILL.md:1307-1312`, `test/skills/code-review-report-names.bats:97-110,162-176`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt`

---

## Claim 41: No-collision paragraph ("Two different reviews never share a name … The kinds are fixed and none is another's prefix, and every key starts with a date, which no label does … no stem key has the `_`. git refuses `..` … the `.pr<N>` and detached forms are no branch's. Both key kinds keep the `-` after the date that the gate's rubric reader … groups dated rubrics by.")

**Location:** `skills/code-review/SKILL.md:1314-1323`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names written under this rule (premises as in Claims 17-18); does not cover collisions with pre-rule names (Claim 31) or case-insensitive file systems (Claim 19).

The `fix/foo-r1` / `fix/foo` example pair is distinct (`code-fact-check-report-<date>-_fix..foo-r1.md` vs `code-fact-check-report-r1-<date>-_fix..foo.md`), and test 5 pins both. Premises executed in Claims 17-18 (E5, E1, E2).

**Evidence:** `skills/code-review/SKILL.md:1314-1323`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/refformat.txt`, `scripts/lib/rubric-check.sh:291`

---

## Claim 42: "each pass rewrites these files in place, as it updates the rubric (git keeps each pass that was committed); a pass adds no label of its own (`-p1`, `-final`), since the stage steps and Step 1 read only these names. A new key means new files (outside a build loop, a new date or branch)."

**Location:** `skills/code-review/SKILL.md:1325-1329`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 1 (:117-118, "Ad-hoc labels (`-iter2`, `-final`) never count") and rubric.md:16-18; does not establish that loops follow it.

`:117-118`: "Ad-hoc labels (`-iter2`, `-final`) never count: rubrics must use the canonical name for this range".

**Evidence:** `skills/code-review/SKILL.md:117-119,1325-1329`, `skills/code-review/references/rubric.md:15-28`

---

## Claim 43: rubric.md's rubric name cites Output Locations with examples `code-review-rubric-2026-07-29-_feat..auth-tokens.md` (branch `feat/auth-tokens`) and `code-review-rubric-2026-12-15-critic-report-names.md` (build loop)

**Location:** `skills/code-review/references/rubric.md:9-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link target and both examples' agreement with the rule; M6 (link removed) fails test 3 (E2).

`:9-10`: "Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per [SKILL.md's Output Locations](../SKILL.md#output-locations)". `feat/auth-tokens` → `2026-07-29-_feat..auth-tokens` under `:1307-1308`.

**Evidence:** `skills/code-review/references/rubric.md:9-13`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M6)

---

## Claim 44: "A *new* file is created only when the key changes (outside a build loop, a new date or branch; a build loop's key never changes) … in a build loop, whose key never changes, it is how every later loop on the same brief starts."

**Location:** `skills/code-review/references/rubric.md:15-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations' stem key ("stays the same for the loop's whole life") and Step 1's `Loop closed at` handling; does not cover a brief moved to `briefs/closed/`, after which the `Branch:` route names no open brief.

`skills/code-review/SKILL.md:1304-1305`: "the key stays the same for the loop's whole life, across days and dispatches"; Step 1 `:123-126` removes the marker lines "(if this pass updates the same file)".

**Evidence:** `skills/code-review/references/rubric.md:15-30`, `skills/code-review/SKILL.md:123-126,1299-1306`

---

## Claim 45: "Every other report this skill produces is named per review the same way."

**Location:** `skills/code-review/references/rubric.md:58-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every report in the tree; `override-log.md` is a log, not a report, and is excluded by `SKILL.md:1295` ("Every file in the tree but `override-log.md`").

**Evidence:** `skills/code-review/SKILL.md:1272-1297`

---

## Claim 46: Usage comment `REPORT_PATH=docs/reviews/code-fact-check-report-<key>.md`

**Location:** `test/skills/code-fact-check-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the tree's merged-report name; does not run the format suite against a report.

Matches `├── code-fact-check-report-<key>.md` (`skills/code-review/SKILL.md:1275`).

**Evidence:** `test/skills/code-fact-check-format.bats:7`, `skills/code-review/SKILL.md:1275`

---

## Claim 47: Edited assertion `echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-report-r1-<key>.md' || fail "Output Locations does not list the replicate reports"` (under the comment "The Output Locations tree must list the replicate files so they persist for audit.")

**Location:** `test/skills/code-review-factcheck-replication.bats:57-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertion's failing power; the property itself is pinned elsewhere (`code-review-report-names.bats` test 1).
**Legibility-target:** for-author

The grep runs over the whole skill, not over Output Locations. The stale-replicate guard also contains `code-fact-check-report-r1-<key>.md` (`skills/code-review/SKILL.md:505`). M1 deleted the tree's r1 line: test 11 still passed and only `code-review-report-names.bats` test 1 failed (E2: `M1-drop-r1-tree: … failing: 1 25`, test 25 being the copy artifact). The failure message claims more than the assertion checks. The weakness predates the branch (main's assertion grepped the whole skill for the old name, which the guard also held). The branch only renamed the string.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-60`, `skills/code-review/SKILL.md:505`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/m-M1-drop-r1-tree.log`

---

## Claim 48: "The stale-replicate guard deletes what it names; a glob over the replicate label (report-r*) would also match every other review's replicates." and the comment "every fact-check report name carries the review's key, as the rubric's does"

**Location:** `test/skills/code-review-factcheck-replication.bats:62-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `report-r(\*|\[|\?)` grep's failing power and the submitted-claims `<key>` assertion; does not catch brace forms (`r{1,2,3}`), which the comment does not claim.

M9 (guard's `-r2-<key>.md` replaced with `code-fact-check-report-r*-<key>.md`) fails test 12 (E2). `:78`: `hits=$(grep -rnE -- 'report-r(\*|\[|\?)' "$REPO_ROOT/skills/code-review" || true)`.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:62-82`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M9)

---

## Claim 49: Usage comment `REPORT_PATH=docs/reviews/code-review-rubric-<key>.md`

**Location:** `test/skills/code-review-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the tree's rubric name only.

Matches `├── code-review-rubric-<key>.md` (`skills/code-review/SKILL.md:1274`).

**Evidence:** `test/skills/code-review-format.bats:7`, `skills/code-review/SKILL.md:1274`

---

## Claim 50: Header comment "Date-only critic names let two branches add the same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged report with fix/foo's first replicate."

**Location:** `test/skills/code-review-report-names.bats:3-9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claims 2 and 9.

**Evidence:** commits f5011719, 009ad132; `git show e832cdb4:skills/code-review/SKILL.md` (Output Locations)

---

## Claim 51: Test 1 "the Output Locations tree names every report <kind>[-r<N>]-<key>.md"

**Location:** `test/skills/code-review-report-names.bats:45-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each of the 11 named kinds appears as `<kind>-<key>.md` and r1..r3 replicates appear in Output Locations; does not catch an extra, wrongly shaped tree line (M2, Claim 52).

M1 fails test 1 (E2).

**Evidence:** `test/skills/code-review-report-names.bats:26-34,45-57`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt`

---

## Claim 52: Test 2 "no date-only, branch-slug or suffix-labelled report name remains in the skill"

**Location:** `test/skills/code-review-report-names.bats:59-64`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers date-only, `<branch-slug>`, `{critic-name}` and an `-r` label after `<key>`; does not cover other suffix labels after the key.
**Legibility-target:** for-author

```bash
# test/skills/code-review-report-names.bats:61
  hits=$(grep -rnE -- 'review-(<date>|\{date\})|<branch-slug>|\{critic-name\}|<key>-r[0-9N<]' \
```
(excerpt ends :61; enclosing test continues to :64 — read) M2 added `├── security-review-<key>-final.md` to the tree, and no test failed (E2: `M2-final-suffix-in-tree: … failing: 25`). The `-final` and `-p1` pass suffixes are what the research doc (:18, :33) names as the loops' suffix shapes. Precise title: "no date-only, branch-slug or `-r`-suffixed name".

**Evidence:** `test/skills/code-review-report-names.bats:59-64`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/m-M2-final-suffix-in-tree.log`

---

## Claim 53: Test 3 "the key rule is stated once, in Output Locations, and cited elsewhere"

**Location:** `test/skills/code-review-report-names.bats:66-84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a one-time count of the exact phrase ``with each `/` written as `..` ``, its presence in Output Locations, the `Branch:` route phrase, rubric.md's link and Step 1's `code-review-rubric-<key>.md`; does not detect a restatement in other words.
**Legibility-target:** for-author

```bash
# test/skills/code-review-report-names.bats:68-69
  n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)
  [ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"
```
(excerpt ends :69; enclosing test continues to :84 — read) M8 (Step 1's wording changed to the exact phrase) fails test 3, but Step 1 at HEAD already restates the rule in other words, "(each `/` as `..`)" (`skills/code-review/SKILL.md:116`), and passes (Claim 37). M3 (Step 1's restated form made wrong) also passes. The title's "stated once" holds only for that one phrase. M6, M13 and M14 each fail test 3 (E2), so its citing checks have failing power.

**Evidence:** `test/skills/code-review-report-names.bats:66-84`, `skills/code-review/SKILL.md:111-118`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M3, M6, M8, M13, M14)

---

## Claim 54: Test 4 "Stage 2 names each critic report by its tree kind and this review's key"

**Location:** `test/skills/code-review-report-names.bats:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 6's `<kind>-<key>.md`, the ruling-out of `security-reviewer-review` and the goal-preamble example; M10 fails it (E2).

**Evidence:** `test/skills/code-review-report-names.bats:86-95`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M10)

---

## Claim 55: Test 5 "this test's key rule reproduces the skill's worked examples" and the comment "This test's copy of the key rule, held to the skill's own worked examples in the 'worked examples' test below"

**Location:** `test/skills/code-review-report-names.bats:36-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both directions: M5 (skill examples changed) and M16 (test's `branch_key` changed to `/`→`-`) each fail test 5 (E2); does not tie the `.pr`/detached forms (test 8 does).

**Evidence:** `test/skills/code-review-report-names.bats:36-43,97-110`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M5, M16)

---

## Claim 56: Test 6 "names built by the rule never collide, across the brief's branch pairs" and comment "a part other than the last may end with ., and none may start with one"

**Location:** `test/skills/code-review-report-names.bats:112-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 572 names (11 kinds × 4 labels × 13 keys) built by the test's rule, M16 fails it; does not exercise the skill text directly (test 5 links the two).

E5 confirms the comment's git rule (`ok a./b`, `BAD a.`, `BAD a/.b`). M16 fails test 6 (E2: `failing: 5 6`).

**Evidence:** `test/skills/code-review-report-names.bats:112-133`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/refformat.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M16)

---

## Claim 57: Test 7 "every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not" with its comment "ownfile is a suffix match … this checks the same report under this brief's own branch's non-loop key"

**Location:** `test/skills/code-review-report-names.bats:135-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 44 loop names passing and the same names under `fix/critic-report-names`'s non-loop key being refused, plus the ≥11-kinds guard; M7 fails it (E2); does not test other branches' non-loop keys (the comment says why).

**Evidence:** `test/skills/code-review-report-names.bats:135-153`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M7)

---

## Claim 58: Test 8 comment "The pattern is copied here and held to the gate's own text, so a change on either side fails this test. The --pr and detached keys are the skill's own worked examples, so a change to either form in Output Locations fails here too" and "landings.sh then prints an older file's Carried reds as open"

**Location:** `test/skills/code-review-report-names.bats:155-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text pin (M11 fails), the `.pr42` example pin (M12 fails) and the five key forms matching with date 2026-12-15; "a change on either side" holds for the gate's text and for the test's `re` literal; Carried reds read as open per `scripts/lib/rubric-check.sh:85` ("a Split or Carried red reads as open").

**Evidence:** `test/skills/code-review-report-names.bats:155-176`, `scripts/lib/rubric-check.sh:81-86,291`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M11, M12)

---

## Claim 59: "every key starts with an ISO date, so glob order follows the dates in the names (a build loop's key keeps its brief's date for the loop's whole life), and the last match is taken as newest"

**Location:** `test/skills/helpers.bash:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `latest_rubric`'s glob-last selection and that all 194 rubric names on e832cdb4 start with a date; "taken as newest" is accurately hedged, as a loop key's date is the brief's.

```bash
# test/skills/helpers.bash:99-106
latest_rubric() {
  local f newest=""
  for f in docs/reviews/code-review-rubric-*.md; do
    [ -e "$f" ] || continue
    newest="$f"
  done
  [ -n "$newest" ] || newest="docs/reviews/code-review-rubric.md"
  printf '%s' "$newest"
}
```

**Evidence:** `test/skills/helpers.bash:93-106`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/main-reviews.txt`

---

## Claim 60: Commit 4fc5f9ac's motivation and test claims ("two branches reviewed on one day added the same docs/reviews/ path (2026-12-14, security-review-2026-12-15.md)… merging feat/x with feat-x … fix/foo-r1's merged report was fix/foo's first replicate. Build loops named reports after their brief stem instead, which the loop-pass rubric lookup could not find." "New test … pins it, including against the gate's real ownfile." "editing them stales 30 eval reports")

**Location:** commit `4fc5f9ac`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed claim (Claims 2, 7, 9, 12, 38); does not cover the rule's form (Claim 61) or the "cite it" sentence (Claim 62).

**Evidence:** `git log -1 4fc5f9ac`; Claims 2, 7, 9, 12, 38

---

## Claim 61: Commit 4fc5f9ac: "the key a build loop's brief stem … or <date>.<branch with / as ..>"

**Location:** commit `4fc5f9ac`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the non-loop key form as of HEAD; accurate for 4fc5f9ac's own tree.
**Legibility-target:** for-author

40b5fa1d changed it: "A1: the non-loop key becomes <date>-_<branch> (was <date>.<branch>)". HEAD's Output Locations says `<date>-_<branch>` (`skills/code-review/SKILL.md:1307`). Commit messages are immutable; the later commit records the change, so this needs only a note at merge.

**Evidence:** `git log -1 40b5fa1d`, `skills/code-review/SKILL.md:1307-1312`

---

## Claim 62: Commit 4fc5f9ac: "Stage steps, Step 1, Stage 2 step 6 and references/rubric.md cite it."

**Location:** commit `4fc5f9ac`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 4fc5f9ac's tree, where the guard, the merge and Stage 2.5 used `<key>` without linking Output Locations (pass-1 fact-check claim 22, rubric A5), and HEAD, where they link it (Claim 34).
**Legibility-target:** for-author

Already acknowledged on the rubric as C9 (same class as override-log row 1133). Fixed in the text by 40b5fa1d.

**Evidence:** `git show 4fc5f9ac:skills/code-review/SKILL.md` (guard ~:504, merge ~:555), `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (rows A5, C9)

---

## Claim 63: Commit 435b9d65: "Loop pass (k=1): fact-check plus security, performance, api-consistency and architecture critics. No red; 9 amber."

**Location:** commit `435b9d65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's six files and its rubric's row counts (9 `A` rows, 0 red rows, `Fact-check runs: 1`).

**Evidence:** `git show --stat 435b9d65`, `git show 435b9d65:docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`

---

## Claim 64: Commit 40b5fa1d's finding-to-fix mapping ("A1 …; A2 …; C1, C2 …; A4, A5, C3, C4, C5: stage steps cite Output Locations; Step 1 names the encoded branch; rubric.md wording …; A3, A6-A9, C6-C8: research doc and test wording and assertions")

**Location:** commit `40b5fa1d`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed ID against the rubric's finding text and the commit's files; C7's fix in this commit was itself wrong.
**Legibility-target:** for-author

Each row maps to a change in the six files of the commit, but C7 (the per-unit count) stayed wrong. The rubric records it: "C7 … ✅ Fixed (7a86f525; 40b5fa1d still miscounted, see A12)" and A12 "Research doc's C7 fix '8 or 4 for later units' still wrong (4 to 24)". So "C6-C8 … fixed" overstates C7 for this commit. HEAD is correct (Claim 3).

**Evidence:** `git log -1 40b5fa1d`, `git show --stat 40b5fa1d`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (rows A12, C7)

---

## Claim 65: Commit 7a86f525's mapping ("Security F1: a --pr review never keys on a brief through its Branch: line …; API-consistency F1, architecture A2: 'in a build loop' is defined once …; API-consistency F2: two leftover date-stamp phrases; Fact-check claims 36 and 30, security F2, architecture A1: the dated-rubric test now pins the skill's own --pr and detached examples (the detached one is new), and a comment no longer overstates how a loop is recognised; Fact-check claims 1, 4 and 5b: research doc count and reasons." Notes: "calling the real rubric_lines … left as a dev-cycle note")

**Location:** commit `7a86f525`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change at HEAD (`SKILL.md:1300-1301`, `:1305-1306`, `:126`, `:1371`; test 8's pins with M12 failing it; the detached example absent at 40b5fa1d (`grep -c a1b2c3d` = 0) and added in 7a86f525; test 3's comment at :73; research doc :19, :88-89; dev-cycle note at :168); does not claim a test pins the `--pr` exclusion, and none does (M15 fails no test).

**Evidence:** `git show 7a86f525`, `skills/code-review/SKILL.md:126,1299-1312,1371-1374`, `test/skills/code-review-report-names.bats:73,162-176`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names/mutations.txt` (M12, M15)

---

## Claim 66: Commit 258c310c: "Stamp 40b5fa1d; pass-1 ambers fixed in 40b5fa1d, pass-2 ambers (A10-A14) fixed in 7a86f525. The pass-2 reports went in with 7a86f525."

**Location:** commit `258c310c`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's first line `Commit: 40b5fa1d`, rows A1-A9 "Fixed (40b5fa1d)", A10-A14 "Fixed (7a86f525)", and 7a86f525's stat listing the five pass-2 critic and fact-check reports.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1`, `git show --stat 7a86f525`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16** (`docs/working/research-2026-12-15-critic-report-names.md:82`): DD record says hash candidate [5] "passes the hard lines"; as defined it fails B2 (`ownfile` suffix rule, the ground [4] is pruned on) and meets B1 only probabilistically. Reword the prune line and the matrix's "4/4 hard".

### Stale
- **Claim 20** (`docs/working/research-2026-12-15-critic-report-names.md:102`): matrix row still labels [6] "stem or date.branch"; the key is `<date>-_<branch>`.
- **Claim 61** (commit `4fc5f9ac`): states the non-loop key as `<date>.<branch …>`; superseded by 40b5fa1d (immutable; note only).

### Mostly Accurate
- **Claim 31** (`docs/working/research-2026-12-15-critic-report-names.md:175`): "today only" transition window is really "until every brief dated on or before the merge day closes" (loop keys carry the brief's date); one such open brief exists (2026-12-14-override-log-prefilter), with no collision on main today.
- **Claim 32** (`docs/working/research-2026-12-15-critic-report-names.md:176`): a misspelled key also lifts the short-circuit's once-per-loop bound (`SKILL.md:757-758`), so "loses no recall" overstates.
- **Claim 37** (`skills/code-review/SKILL.md:1293-1295`): "the one statement … use it by its `<key>`": Step 1 (:115-116) restates the non-loop form and encoding; agreement is unpinned (M3 fails no test). Same class as override-log row 1133.
- **Claim 39** (`skills/code-review/SKILL.md:1305-1306`): the "In a build loop" scope list omits the short-circuit's use at :760.
- **Claim 47** (`test/skills/code-review-factcheck-replication.bats:57-59`): the "Output Locations does not list the replicate reports" assertion greps the whole skill; the guard's copy keeps it green when the tree drops r1 (M1). Pre-existing; covered by report-names test 1.
- **Claim 52** (`test/skills/code-review-report-names.bats:59-64`): "suffix-labelled" covers only `-r` after `<key>`; a `<key>-final.md` tree entry passes every test (M2).
- **Claim 53** (`test/skills/code-review-report-names.bats:66-84`): "stated once" counts one exact phrase; Step 1's reworded restatement passes, and so does a wrong one (M3).
- **Claim 62** (commit `4fc5f9ac`): "Stage steps … cite it" was not yet true at that commit (rubric C9, acknowledged).
- **Claim 64** (commit `40b5fa1d`): lists C7 as fixed, but the count stayed wrong until 7a86f525 (rubric A12).

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-15-critic-report-names.md:23`): "most of them a loop's own" needs per-file provenance not in the names (rubric C21).
- **Claim 19** (`docs/working/research-2026-12-15-critic-report-names.md:91`): case-only branch collisions need a case-insensitive volume and a packed-refs check.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-report-r2-2026-12-15-critic-report-names.md, structured per the code-fact-check skill.
- Answered: yes — 66 claims over the full branch diff and five commit messages, with gate-code cross-checks, 14+1 mutations on a scratch copy and 4 executed suites.
- Out of scope: the brief's acceptance line "in the change that merges this work, change this brief's status line from open to done" is not on the branch (`docs/working/briefs/2026-12-15-critic-report-names.md` unchanged); a merge-time step, not a claim in the diff.
- Escalate: no test pins Step 1's restated non-loop form to Output Locations (M3) or the `--pr` exclusion from the `Branch:` route (M15); both are unclaimed by any test, so they are noted, not verdicted.
