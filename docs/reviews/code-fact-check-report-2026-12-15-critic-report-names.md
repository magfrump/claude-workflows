Commit: 258c310c
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (claude-workflows, branch `fix/critic-report-names`)
**Commit:** 258c310c
**Replication:** k=3
**Scope:** full branch, `git diff main...258c310c -- . ':!docs/reviews'` (research doc, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, five files under `test/skills/`) plus the five branch commit messages; merge base e832cdb4. Merged most-severe-wins from `code-fact-check-report-r1-2026-12-15-critic-report-names.md` (46 claims), `-r2-` (66 claims) and `-r3-` (43 claims), all stamped `Commit: 258c310c`.
**Checked:** 2026-12-15
**Total claims checked:** 73
**Summary:** 55 verified, 13 mostly accurate, 2 stale, 1 incorrect, 2 unverifiable

Merge notes. This report is mechanical collation: every verdict, quote and piece of evidence below comes from a replicate report; nothing was re-run for the merge. Clusters are emitted at the finest granularity any replicate used; a replicate that verdicted only a compound claim is recorded on each sub-claim as `(compound)`. Each replicate's executed runs are described in its own report header. Scratch directories, cited below as `S1:`, `S2:` and `S3:`:

- `S1` = `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r1-2026-12-15-critic-report-names`
- `S2` = `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r2-2026-12-15-critic-report-names`
- `S3` = `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r3-2026-12-15-critic-report-names`

Mutation IDs (M*/m*) are per replicate and are not comparable across replicates.

---

## Claim 1: "Each with one example from `docs/reviews/` on main (e832cdb4)" (the seven example names in the shapes table)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:9-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each of the seven example paths in the table exists in `e832cdb4:docs/reviews/`; does not establish that the table lists every shape on main (the doc's own "many orders" row concedes that).
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish that each is the only or most typical example of its shape" · r3: "Does not establish the 'many orders' characterisation of the shapes that go unnamed"; five `*-iter2.md` and two `security-review-q092b-*.md` files present for the elided rows (r2+r3).
**Legibility-target:** for-orchestrator-synthesis

All seven examples are present in `e832cdb4:docs/reviews/` (r1, paraphrased — no quote available because the claim is about directory membership, checked with `grep -qxF` over `git ls-tree` output). r2 printed `yes` for every name against its e832cdb4 listing, and `security-reviewer-review-2026-10-04-build-loop-u0a.md`, `security-review-2026-09-25-q062-q063-iter2.md` and `security-review-q092b-2026-10-15.md` exist for the elided rows (paraphrased — no quote available because the evidence is a directory listing).

**Evidence:** `S1:probes.txt`, `S2:main-reviews.txt`, `S3:reviews-e832.txt`

---

## Claim 2: "`security-review-2026-12-15.md` (the file both `feat/no-workflow-baseline-arm` and main added on 2026-12-14)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both sides added that path, on 2026-12-14 in local time (-0800), and that a later merge resolved the add/add conflict; does not establish which UTC day each add fell on.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish the gate's refusal text itself, which only the brief records" · Attribution of the adds differs across replicates (recorded, not resolved by the merge): r1 says main added it by 009ad132 and the branch by f5011719, neither an ancestor of the other; r2 gives f5011719 (16:52 -0800) on the branch and 009ad132 (17:45 -0800) on main's history; r3 gives 009ad132 as the branch's add and `ba636a44` (23:26 -0800, a merge) as main's first-parent add, with `ddddc68f` resolving the conflict.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3, tie broken by most specific scope.) `git log --all --diff-filter=A` shows `009ad1323 2026-12-14 17:45:34 -0800`. Main's first-parent add is `ba636a44 2026-12-14 23:26:54 -0800 Merge branch 'research/permission-premises-retest'`. The resolving merge `ddddc68f` lists `docs/reviews/security-review-2026-12-15.md` among "Six conflicts, all review reports that this branch and reviews merged to main ... had both written under the same fixed names". The refused commit `f594e368` is dated `2026-12-14 17:24:04 -0800`.

**Evidence:** `git log --all --format='%h %ad %s' --diff-filter=A -- docs/reviews/security-review-2026-12-15.md`, `git show ddddc68f`, `git show -s f594e368`, commits f5011719, 009ad132

---

## Claim 3: "`security-reviewer-review-2026-…-build-loop-u0a.md` (12 for u0a-u0c, 4 to 24 for later units)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-unit counts over `e832cdb4:docs/reviews/` when the kind is a skill name (`security-reviewer`, `performance-reviewer`, `api-consistency-reviewer`, `architecture-review`, `ui-visual-review`); does not cover `test-strategy-review-…-build-loop-*` files, whose kind is the tree's own (counting those gives 4 to 29).
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: counting `test-strategy-review` files too gives up to 29 (u2a3b) · r2: "does not cover non-`build-loop-` suffixes (`-final.md`, `-i2.md`, `-confirm.md`), which the row does not count" · r3: u1c=11, u1d=10, u2a3=20, rest 4 to 12.
**Legibility-target:** for-orchestrator-synthesis

r1's probe gives `12 build-loop-u0a; 12 build-loop-u0b; 12 build-loop-u0c` and a range of `4 build-loop-u1a` to `24 build-loop-u2a3b` for later units (quoted from `S1:probes.txt`).

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:19`, `S1:probes.txt`, `S2:name-counts.txt`, `S3:probes.txt` (P4)

---

## Claim 4: "The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049`) … compared lower-cased, nothing below a subdirectory … passes `security-review-final-…-health-check-getcwd-warning.md`; refuses `…-lite-review-pin-sonnet-p1.md`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line number, the subdirectory and suffix rules and the two example verdicts with their brief stems; the lower-casing is the caller's (floor passes a lower-cased path, srules requires an all-lower-case path), not `ownfile`'s own.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "the lower-casing is the caller's … not `ownfile`'s own" · r3: both briefs' `Branch:`/`Policy:` lines read; lite-review brief is `Policy: review`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

r2's probe printed `pass security-review-final-2026-12-15-health-check-getcwd-warning.md` and `refuse security-review-2026-12-15-lite-review-pin-sonnet-p1.md`. `scripts/lib/dev-cycle-read.sh:1096-1097` call it with `$lp` (lower-cased); `scripts/build-loop.sh:1704` comment: "an own file counts only when the whole path is lower case".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `scripts/lib/dev-cycle-read.sh:1090-1097`, `scripts/build-loop.sh:1699-1712`, `S2:ownfile-probe.txt`, `S3:probes.txt` (P2)

---

## Claim 5: "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at e832cdb4 over the eight critic kinds, in both the tree spelling and the skill-name spelling; does not establish the count on today's main, which has moved since.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish the count on today's main, which has moved since."
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) `date-only critic reports: 36` (`S3:probes.txt` P4). Command: `grep -cE '^(security|performance|api-consistency|architecture|test-strategy|tech-debt-triage|dependency-upgrade|ui-visual)(-reviewer)?-review-[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$'`. The same 36 come out without the `(-reviewer)?` arm.

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:23`, `S1:probes.txt`, `S2:name-counts.txt`, `S3:probes.txt` (P4)

---

## Claim 6: "the rest carry a slug, a pass label or both, in many orders (the rows above), most of them a loop's own"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that many orders exist; does not establish the "most of them a loop's own" proportion, which a name does not record.
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1 (in its Claim 2 scope): "It does not establish 'most of them a loop's own' (prior rubric C21)." · r2+r3: needs per-file attribution, e.g. the adding commit's `Build-loop-gate:` trailer; already Acknowledged on the rubric as C21.
**Legibility-target:** for-orchestrator-synthesis

Whether a report was written by a build loop is not recorded in its name, and the doc gives no counting rule (r2, paraphrased — no quote available because the claim is about provenance absent from the file names).

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:23`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (row C21)

---

## Claim 7: "code-review's Step 1 finds the loop's rubric 'among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`' … so Step 1 finds nothing and every loop pass falls back to full-branch scope … The first-red short-circuit has the same blind spot."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's Step 1 text and the loop rubric names on main whose branch slug differs from the brief slug; does not cover a hypothetical brief whose branch slug equals its stem's slug.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** r2: "does not cover a hypothetical brief whose branch slug equals its stem's slug" · r1: "It does not establish that the stale-replicate guard has actually deleted another review's report; the doc says only that it 'can'."
**Legibility-target:** for-orchestrator-synthesis

On main, Step 1 reads `its name among those whose name is exactly \`code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md\`` (`e832cdb4:skills/code-review/SKILL.md:113`, r1). The loop rubric `code-review-rubric-2026-12-15-health-check-getcwd-warning.md` belongs to branch `test/health-check-getcwd-warning` (r2, paraphrased — no quote available because the evidence spans the removed diff lines and the brief's `Branch:` line).

**Evidence:** `e832cdb4:skills/code-review/SKILL.md:111-121`, `docs/working/briefs/closed/2026-12-15-health-check-getcwd-warning.md` (e832cdb4), `S1:searches-main.txt`

---

## Claim 8: "`{critic-name}` is read two ways … Older loops read the skill name into it (`security-reviewer-review-…`), and newer ones read the tree's kind (`security-review-…`)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both name families exist on e832cdb4 (208 skill-named, many tree-kind); does not establish which loop wrote each.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

E7 (r2) counts 208 names starting `<skill>-review-` and the tree-kind names of Claim 1 (paraphrased — no quote available because the evidence is a directory listing). r1: step 6 on main reads ``docs/reviews/{critic-name}-review-{date}.md`` (`e832cdb4:skills/code-review/SKILL.md:917`).

**Evidence:** `S2:main-reviews.txt`, `S1:main-reviews.txt`, `e832cdb4:skills/code-review/SKILL.md:917`

---

## Claim 9: "Collisions in the current shapes": date only; `/` as `-`; suffix after the slug ("The stale-replicate guard of one review can then delete the other's report")

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:31-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each collision under main's name rules; does not establish that any of these collisions has occurred other than the 2026-12-14 one.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=—
**Replicate annotations:** r1: "does not establish that the stale-replicate guard has actually deleted another review's report; the doc says only that it 'can'" · r2: "does not establish that any of these collisions has occurred other than the 2026-12-14 one".
**Legibility-target:** for-orchestrator-synthesis

E5 (r2): `ok   fix/foo-r1`. Main's guard deleted `code-fact-check-report-<date>-<branch-slug>-r1.md` "whose `Commit:` line does not match the current HEAD" (removed lines in the diff), which for `fix/foo` is `fix/foo-r1`'s merged name.

**Evidence:** `S2:refformat.txt`, `e832cdb4:skills/code-review/SKILL.md:502-508` (stale-replicate guard, approximate range per r2), `S1:probes.txt`

---

## Claim 10: "`--` as a separator (suggested in the fact-check research doc): git allows `--` in a branch name (`feat--x`)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's acceptance of `feat--x` and the reference to the earlier research doc; does not establish behaviour on git versions other than the sandbox's.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r3: "Does not establish behaviour on git versions other than the sandbox's."
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format --branch feat--x` exits `rc=0` (`S3:probes.txt` P1). `docs/working/research-2026-12-15-fact-check-report-names.md:167` at e832cdb4 reads "no slug can produce (for example `--`) would close both."

**Evidence:** `S3:probes.txt` (P1), `S1:probes.txt`, `S2:refformat.txt`, `e832cdb4:docs/working/research-2026-12-15-fact-check-report-names.md:167`

---

## Claim 11: "`rg -n 'review-<date>|review-\{date\}' …` finds … A wider search (…) adds:" followed by the list of files that name a critic report path

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:38-44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file and line the list names: each one is correct on `e832cdb4`; does not establish that the list is complete — the wider search also returns seven recorded eval outputs under `test/skills/architecture-review/output/`, which the list omits.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: the wider search "also hits `workflows/pr-prep.md`'s `pre-mortem-<branch-slug>.md`, a working doc, not a report" · r3: "Does not establish that the second, wider grep finds nothing beyond the listed files."
**Legibility-target:** for-author

(Carried from r1.) The first search returns exactly the stated lines: `skills/code-review/SKILL.md:917`, `:1014`, `:1276`-`:1283` and `skills/security-reviewer/SKILL.md:578`. Every listed location is confirmed. The same wider search also returns `test/skills/architecture-review/output/tc-arch2-circular-modules.ts.report.md:11: … There is no \`docs/reviews/security-review-*.md\` in the repository.`, five sibling reports with the same line, and `tc-arch7-internal-fix.patch.report.md:26` (`docs/reviews/architecture-review.md`). None of these is listed. To be precise, the list should add the recorded architecture-review eval outputs, as records that stay as they are, the way it treats `questions-doc.bats:447`.

**Evidence:** `S1:searches-main.txt`, `S2:greps.txt`, `git show e832cdb4:<each path>` (r3)

---

## Claim 12: "Failure-pattern grep: FP-064, FP-083, FP-088" with their glosses and "`docs/failure-patterns.md` is outside this brief's Paths"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep's hits, the entries' symptoms, FP-064's fix commit, and the brief's Paths line; does not judge whether a new FP entry was warranted.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "It does not judge whether FP-064 is the right home for the collision class." · r3: "Does not establish that no other FP entry is related under other keywords."
**Legibility-target:** for-orchestrator-synthesis

```
docs/failure-patterns.md:206 - **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings ... ref:5aed5d6
docs/failure-patterns.md:225 - **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob ...
docs/failure-patterns.md:230 - **FP-088** 2026-07-31 symptom:unanimity-overstated-across-families-and-replicates ...
```

`5aed5d613 fix(code-review): date-stamp the rubric instead of overwriting it`. The brief's `Paths:` line does not list `docs/failure-patterns.md` (r2).

**Evidence:** `e832cdb4:docs/failure-patterns.md:206,225,230`, `S2:greps.txt`

---

## Claim 13: "Each report under `test/skills/<skill>/output/` has a `.stamp` … Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing). One edit to any of those SKILL.md files fails that skill's eval and format suites."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:56`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report counts, the stamp mechanism (`report_stamp` hashes `skills/<skill>/`), the 106-test run at 258c310c, and a one-line edit to `skills/security-reviewer/SKILL.md` failing its format suite; does not establish the failure for the other three skills, which were read but not mutated. The 106 includes 3 skips.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "It does not establish the result at the doc's own baseline commit. The 106 includes 3 skips." · r2: "does not execute an edit to a SKILL.md" · r3: edit-failure executed only for security-reviewer (m19: 18/18 format tests fail at `resolve_skill_report`).
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3, most specific scope.) `security-reviewer=8 architecture-review=7 performance-reviewer=7 api-consistency-reviewer=8`. `test/skills/runner-contract.bash:223-226`:

```bash
report_stamp() {
  local sk="$1" skill="$2" fixture="$3"
  printf '%s\n' "$REPORT_STAMP_FORMAT"
  printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"
```

`resolve_skill_report` calls `check_report_stamp ... || return 1` (`test/skills/helpers.bash:51`). Critic suites: `1..106`, 106 `ok`, 0 `not ok`, 3 `# skip`. Mutation m19 appended one comment line to a copy's `skills/security-reviewer/SKILL.md`; `security-reviewer-format.bats` then failed all 18 tests.

**Evidence:** `test/skills/runner-contract.bash:203-230`, `test/skills/helpers.bash:30-56`, `test/skills/eval-helpers.bash:69`, `S3:critic-suites.txt`, `S3:mut-m19-critic-skill-edit.out`, `S1:critic-suites.txt`, `S2:critic-suites.txt`

---

## Claim 14: "For a self-merge brief, a path with a character outside `[A-Za-z0-9._/-]` (`NAMECHARS`, `pathform`) is refused. A loop's own file also has to be all lower case."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the character set, the strict-mode refusal, the lower-case own-file requirement, and that every loop name and non-loop name under the new rule passes `pathform`; does not cover characters git allows in a branch but outside `NAMECHARS` in a non-loop key (those keys never reach the self-merge rules).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "does not cover review-policy merges, where other bytes may pass".
**Legibility-target:** for-orchestrator-synthesis

The character set is `NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). Strict mode refuses `if [[ "$8" == strict ]] && ! pathform "$6"; then DENY="not an allowed path form for a self-merge …` (`scripts/build-loop.sh:1633`). `srules` holds `[[ "$2" != "$3" ]] || ! ownfile "$2" "$1" "$4" || return 0` (`scripts/build-loop.sh:1712`). r1's probe prints `form` for all eight sample names.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-218`, `scripts/build-loop.sh:1616-1640,1696-1716`, `S1:probes.txt`

---

## Claim 15: "Prior pruning grep: no matches found for `branch.slug|report name|per-review name|separator` in `docs/decisions/` (only decision 018's unrelated shell separators)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a case-insensitive `git grep` over `docs/decisions/` at e832cdb4 (and the worktree); does not establish decision-log rows outside `docs/decisions/`.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish decision-log rows outside `docs/decisions/`."
**Legibility-target:** for-orchestrator-synthesis

`git grep -il -E 'branch.slug|report name|per-review name|separator' e832cdb4 -- docs/decisions/` returns only `docs/decisions/018-argv-exec-over-shell-string-interpolation.md` (r3); r1 places the hits at `:20,80`.

**Evidence:** `e832cdb4:docs/decisions/018-argv-exec-over-shell-string-interpolation.md:20,80`, `S2:greps.txt`

---

## Claim 16: "[4] fails B1 for suffixes (`fix/foo-r1` merged against `fix/foo` replicate 1 only moves to `fix..foo-r1`, which still collides), and fails B2 unless loops use something else." / "[7] fails B2 (`ownfile` refuses any path below `docs/reviews/<dir>/`) and B4."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the collision under labels-after-slug and `ownfile`'s subdirectory refusal; does not establish the other pruning verdicts ([1]-[3], [5]), which were not traced separately.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish the other pruning verdicts ([1]-[3], [5]), which follow from the same encodings and were not traced separately." · r2: "does not re-score the soft axes".
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) With `-r<N>` after the key, `fix/foo-r1`'s merged report and `fix/foo`'s replicate 1 both spell `...-<date>-fix..foo-r1.md` (paraphrased — no quote available because the colliding names are derived by hand from the candidate's description). `ownfile`'s review arm requires `"$b" != */*` (`scripts/lib/dev-cycle-read.sh:1053`), with `b="${1#docs/reviews/}"` (`:1050`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`

---

## Claim 17: "[5] passes the hard lines, but collisions are only improbable … It survives, weakly." (and the matrix's "◐ 4/4 hard" for [5])

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:82`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers candidate [5] as the doc defines it at :72 (`<date>-<8 hex of sha256(branch)>`, no loop carve-out) against B1 and B2; does not affect the chosen design [6].
**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** r3 (Claim 11 scope, adjacent :80-81): the pruning verdict for [5] was "not traced separately".
**Legibility-target:** for-author

(Carried from r2.) B1 is "no two reviews can collide" (:61); the same sentence concedes [5]'s collisions are "only improbable", so it does not meet B1 as written. B2 (loop names pass `ownfile`): a loop name `security-review-<date>-<hash>.md` does not end in `-<stem>.md`, and `ownfile` accepts only `"$b" == "$2.md" || "$b" == *"-$2.md"` (`scripts/lib/dev-cycle-read.sh:1053`); [4] at :80 is pruned on exactly this ground ("fails B2 unless loops use something else"), so the record treats the two candidates inconsistently. Precise version: "[5] fails B2 as specified (and meets B1 only probabilistically); with a loop carve-out like [6]'s it would pass B2".

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:61,72,80,82,103`, `scripts/lib/dev-cycle-read.sh:1053`, `S2:ownfile-probe.txt`

---

## Claim 18: "Why [6] cannot collide": prefix-free kinds; "every key starts with a four-digit year, which no label does"; stems continue with "a lowercase letter, digit or hyphen … and any other key with `_`"; "git refuses `..` anywhere … and a `.` at the start of any part … a run of two dots is a `/` and a run of three is `./`"; "`pr<N>` is not hex"; "Upper case and characters outside the gate's set are kept as they are"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:85-89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each premise and the injectivity of the encoding over names git accepts, the brief-stem grammar and the eleven tree kinds being prefix-free; does not cover collisions with report names written before the rule (Claim 35), case-insensitive file systems (Claim 20), or that agents compute the key as written.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "It does not establish that agents compute the key as written (the doc's own :176 note)." · r2: "does not cover collisions with report names written before the rule … or case-folding file systems" · r3: "Does not establish the case-insensitive-filesystem remark, which is a host property." · r2: all 225 brief files on main match `^YYYY-MM-DD-[a-z0-9-]+\.md$`.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r2.) E5: `BAD a..b`, `BAD a/.b`, `BAD .a`, `BAD a.`, `BAD x/.pr42`, `ok a./b`, `ok a.-b`, `ok a/b.c`, `ok a_b`. So after a `/` the next character is never `.`, and a part may end in `.` only when not last, giving runs of exactly one, two (`/`) or three (`./`) dots. Brief stems: `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` (`scripts/lib/dev-cycle-read.sh:225`) and dev-cycle's "the slug is lowercase letters, digits and hyphens only" (`skills/dev-cycle/SKILL.md:1079-1080`). The 11 tree kinds are prefix-free (paraphrased — no quote available because the check is over the tree listing at `skills/code-review/SKILL.md:1274-1287`). Test 6 builds 572 names over 13 keys and finds no duplicate.

**Evidence:** `S2:refformat.txt`, `S1:probes.txt`, `S3:probes.txt` (P1), `scripts/lib/dev-cycle-read.sh:225-226`, `skills/dev-cycle/SKILL.md:1079-1083`, `test/skills/code-review-report-names.bats:112-133`

---

## Claim 19: "Every key form keeps a `-` right after the date, so the gate's rubric reader still groups a review's dated rubrics and reads only the newest (a bats case holds the pattern to the gate's text)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex match of all key forms and the test's text pin; grouping happens only among rubrics in one merge's changed paths (`rl_ps`), which the sentence does not say.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** r2: "grouping happens only among rubrics in one merge's changed paths (`rl_ps`), which the sentence does not say".
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/rubric-check.sh:291-296
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
    else files+=("$p"); fi
```

Test 8 passes; r2's M11 (regex changed in a copy of `rubric-check.sh`) fails test 8.

**Evidence:** `scripts/lib/rubric-check.sh:281-330`, `test/skills/code-review-report-names.bats:162-176`, `S2:mutations.txt`, `S1:probes.txt`

---

## Claim 20: "Two branches that differ only in case already collide as loose refs on a case-insensitive file system, so the rule adds no new collision there."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:91`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing executable here; does not establish the case-folding behaviour, nor that packed refs (or the reftable backend) let two case-variant branches coexist, which would make the report-file collision new.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=—
**Replicate annotations:** r2: "the loose-ref half matches git's documented behaviour, but whether packed refs or reftable let such branches coexist … was not tested"; r2 confidence Low · r3 (Claim 12 scope): "Does not establish the case-insensitive-filesystem remark, which is a host property." · r1+r2: needs a case-insensitive volume (macOS/Windows) creating `Feat/x` and `feat/x` as loose refs, with and without `git pack-refs`.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r1, tie broken by lowest replicate.) The sandbox file system is case-sensitive (Linux), so the loose-ref collision cannot be reproduced (paraphrased — no quote available because the claim concerns host file-system behaviour, not code in this repo).

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:91`

---

## Claim 21: Decision matrix row "6 ★ stem or date.branch"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:102`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the label in the two-row scoring table; does not reach the recommendation box (`:107`), the candidate text (`:73`) or the decision, which all name the final form.
**Replicate verdicts:** r1=— · r2=Stale · r3=Stale
**Replicate annotations:** r2: "the card below it (:107) and candidate text (:73) carry the current `<date>-_<branch>` form".
**Legibility-target:** for-author

(Carried from r3.) The table labels [6] "stem or date.branch", the pass-1 shape `<date>.<branch>`:

```
# docs/working/research-2026-12-15-critic-report-names.md:102
   6 ★ stem or date.branch    ● ~1 day   ● low   ● 4/4 hard  ◐ `..` reads oddly in a name
```

Line 73 says: "As first written the non-loop key was `<date>.<branch>`; review pass 1 (architecture A1) showed the gate's rubric reader groups dated rubrics by a `-` after the date, so the marker moved to `-_`." The pass-1 shape does not match the gate's pattern (`S3:probes.txt` P3: `nomatch code-review-rubric-2026-12-15.feat..x.md`). Precise label: "stem or date-_branch".

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:73,102,107`, `S3:probes.txt` (P3)

---

## Claim 22: "A script under `skills/code-review/` would be the first skill script there"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:124`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the current contents of `skills/code-review/` at HEAD; does not weigh the S4/S6 argument.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

`git ls-tree -r --name-only HEAD skills/code-review/` lists only `SKILL.md` and `references/{chat-synthesis,override-log,rubric}.md` (r1, paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `skills/code-review/` (tree listing)

---

## Claim 23: "(iii) needs the pass number, which code-review does not know: `--loop-pass` carries no count."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:133`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag's definition; does not establish that no other input (the rubric's `Fact-check runs:` line) could supply a count.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish that no other input (rubric's `Fact-check runs:` line) could supply a count".
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:246`: "`--loop-pass` — mark this run as a **non-final pass of a review-fix loop**"; the flag takes no argument (paraphrased — no quote available because the absence of an argument is shown by the whole flag list at :240-260).

**Evidence:** `skills/code-review/SKILL.md:240-260`

---

## Claim 24: "(i) is what the skill already says ('each pass rewrites these files in place') … Earlier passes stay reachable in `git log` when they were committed: pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:134-135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-existing in-place wording on main, pr-prep's rule and this loop's per-pass commits; does not establish that every build loop commits each pass.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2+r3: "does not establish that every build loop commits each pass".
**Legibility-target:** for-orchestrator-synthesis

Main's text said `Within one review-fix loop, each pass rewrites these files in place` (r1, the removed line in the diff of Output Locations). `workflows/pr-prep.md:25`: "**Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging". Pass-1 reports in 435b9d65 (six files under `docs/reviews/`), pass-2 reports in 7a86f525 (`git show --stat`), pass-2 rubric in 258c310c (r3).

**Evidence:** `workflows/pr-prep.md:25`, commits 435b9d65, 7a86f525, 258c310c

---

## Claim 25: "code-review passes every dispatched critic its path (Stage 2 step 6) … An edit would also stale 30 recorded eval reports … architecture-review's `security-review-*.md` glob still matches the new names."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:142`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 6's instruction, the 30 count (8+7+7+8) and the glob matching both key forms; does not establish which file architecture-review picks as "most recent" among several (prior rubric C15, already so on main).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: does not establish which file architecture-review's "most recent" picks (rubric C15; r3: "already so on main").
**Legibility-target:** for-orchestrator-synthesis

Step 6 says `Instruct the agent to save its critique as \`docs/reviews/<kind>-<key>.md\`` (`skills/code-review/SKILL.md:919`). architecture-review lists `ls docs/reviews/security-review-*.md` (`skills/architecture-review/SKILL.md:209`), which matches `security-review-2026-12-15-_feat..x.md` and `security-review-2026-12-15-critic-report-names.md` (r2).

**Evidence:** `skills/code-review/SKILL.md:919-921`, `skills/architecture-review/SKILL.md:195-235`

---

## Claim 26: Plan (as implemented), tests: "Add `test/skills/code-review-report-names.bats`. It checks that every tree entry has the shape, that no date-only or branch-slug name remains, that the rule is stated once and cited, that step 6 names the kind, and that names built by the rule stay distinct … and pass the real `ownfile`." / "Fix the usage comments in `code-fact-check-format.bats` and `helpers.bash`."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:158-159`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first two items of the description and the list against the diff; the other items (stated once and cited, step 6, distinct names, `ownfile`) are covered in Claims 61-64; does not establish the suite's power beyond the mutations run.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: the "as implemented" list omits test 8, "every key form keeps the gate's dated-rubric pattern" (`test/skills/code-review-report-names.bats:162`), which the doc's own `:165` cites, and the usage-comment fix in `test/skills/code-review-format.bats:7` · r1: also notes the omitted `code-review-format.bats` usage-comment fix (in the branch since 40b5fa1d).
**Legibility-target:** for-author

(Carried from r1.) The test checks that each of eleven named kinds, and r1-r3, appear in the shape. It does not check that every tree entry does: mutation M1b adds `├── code-review-summary.md` to the tree, and the whole suite passes (`M1b-fixed-tree-entry: exit 0 ; failing:`). "No date-only name remains" covers the placeholder forms only: M3 adds a concrete `security-review-2025-01-15.md` example to Output Locations, and the suite passes (`M3-dated-example: exit 0`). To be precise: "checks that every report kind the tree must list has the shape, and that no placeholder-form date-only, branch-slug or suffix-label name remains".

**Evidence:** `test/skills/code-review-report-names.bats:45-63,162`, `test/skills/code-review-format.bats:7`, `S1:mutations.txt`

---

## Claim 27: "Gate's `ownfile` rule: no change needed. Every loop name under the new rule ends `-<stem>.md`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` with status `A` on loop names; does not establish behaviour for a modified (`M`) review, which `ownfile` never counts as own.
**Replicate verdicts:** r1=— · r2=— · r3=Verified (compound) · single-replicate detection
**Replicate annotations:** r3: "A later loop editing a review file already on main would be refused, as the doc's `:169` note says for the cross-checkout case."
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1053`:

```bash
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
```

Test 7 runs every loop name through the real function (r3).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `S3:probes.txt` (P2)

---

## Claim 28: "Gate's rubric reader (`rubric_lines` …): no change needed. It groups canonical names `code-review-rubric-DATE-SLUG.md` and reads only the newest per slug, for the merge gate and for `scripts/lib/landings.sh` … Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:165`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, the newest-per-slug logic, the callers and the cited comment lines; does not establish what the digest prints for any specific landing.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r3: "Does not establish the full output of `rubric_lines` on a real merge."
**Legibility-target:** for-orchestrator-synthesis

The regex at `scripts/lib/rubric-check.sh:291` keeps one entry per slug and adds an unmatched name with `else files+=("$p"); fi` (`:296`). Callers: `scripts/build-loop.sh:1946,1963` and `scripts/lib/landings.sh:91` (`l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")"`). `:242` reads `(code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read`, and `build-loop.sh:530` reads `ends .md (of code-review-rubric-DATE-SLUG.md names, only`.

**Evidence:** `scripts/lib/rubric-check.sh:233-300`, `scripts/lib/landings.sh:91`, `scripts/build-loop.sh:528-531,1946,1963`, `S1:probes.txt`, `S3:probes.txt` (P3)

---

## Claim 29: "`ownfile` is a suffix match …: a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suffix behaviour for an added file; does not establish whether any real branch is named that way.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2: "does not establish whether any real branch is named that way".
**Legibility-target:** for-orchestrator-synthesis

The rule is `( "$b" == "$2.md" || "$b" == *"-$2.md" )` (`scripts/lib/dev-cycle-read.sh:1053`). r1's probe prints `own form security-review-2026-12-15-_x-2026-12-15-critic-report-names.md`, and `x-2026-12-15-critic-report-names` is a valid branch name. r2: `suffix-pass nonloop` for `_fix..x-2026-12-15-critic-report-names`; r3: `rc=0` for the `_x-` name and `rc=1` for `_fix..critic-report-names`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `S1:probes.txt`, `S2:ownfile-probe.txt`, `S3:probes.txt` (P2)

---

## Claim 30: "The gate groups stems by slug: `2026-12-14-foo` and `2026-12-15-foo` are two briefs to the skill but one slug to `rubric_lines`, which then reads only the newer rubric. Advisory output only."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grouping key (`BASH_REMATCH[2]` = `foo` for both) when both rubrics are among one merge's changed paths; does not occur otherwise, since `rubric_lines` reads only the merge's paths.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not occur otherwise, since `rubric_lines` reads only the merge's paths".
**Legibility-target:** for-orchestrator-synthesis

r1's probe gives `slug=foo` for both `2026-12-14-foo` and `2026-12-15-foo`; r3's P3 gives `group=foo` for both. rubric_lines "never change a verdict or an exit code" (`scripts/lib/rubric-check.sh:5`, r2).

**Evidence:** `scripts/lib/rubric-check.sh:1-10,281-296`, `S1:probes.txt`, `S3:probes.txt` (P3)

---

## Claim 31: "The gate libs' headers (`scripts/lib/dev-cycle-read.sh:13-14`, and `scripts/lib/rubric-check.sh`) do not list `test/skills/code-review-report-names.bats`, which sources the first and copies the second's dated-rubric pattern"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two headers and the test's use of both libs; does not judge whether the headers must list it.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r3: "Does not establish the 'nothing is lost' judgment."
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:13-14`: "A change here must pass test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats)." `rg code-review-report-names scripts/` finds nothing. The test sets `LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"` (`test/skills/code-review-report-names.bats:17`) and greps the pattern in `rubric-check.sh` (:164).

**Evidence:** `scripts/lib/dev-cycle-read.sh:13-14`, `scripts/lib/rubric-check.sh:1-10`, `test/skills/code-review-report-names.bats:17,163-165`

---

## Claim 32: "Run in another checkout, its files could reach main before the loop's and the loop's self-merge would be refused (fails closed). `--pr` never takes this route."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `ownfile`'s added-only rule and the skill's `--pr` exclusion from the `Branch:` route; does not cover the instructions route ("the run's instructions name it"), which is independent of `--pr`.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** r2: "does not cover the instructions route ('the run's instructions name it'), which is independent of `--pr`".
**Legibility-target:** for-orchestrator-synthesis

`ownfile` requires `"$3" == A` (`scripts/lib/dev-cycle-read.sh:1053`), so a review file already on main is modified (M), not own, and the floor refuses it (`FLOOR_WHY=review`, :1097). `skills/code-review/SKILL.md:1300-1301`: "or its `Branch:` line names the branch under review and the run has no `--pr`".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054,1090-1097`, `skills/code-review/SKILL.md:1299-1301`

---

## Claim 33: "`workflows/review-fix-loop.md:49`: its Carried-forward trigger ('a new dated rubric file') never fires in a build loop, whose key never changes"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:170`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quoted disjunct at the cited line, and that a build-loop key is constant per Output Locations; does not cover the line's other disjunct ("a new loop … starts"), which can still fire in a build loop on the same file.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2: the other disjunct ("a new loop") can still fire on the same file; r2 confidence High.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r1.) The line reads `When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, the new rubric opens with one [Carried forward table]` (`workflows/review-fix-loop.md:49`). Output Locations says the key `stays the same for the loop's whole life, across days and dispatches` (`skills/code-review/SKILL.md:1304-1305`).

**Evidence:** `workflows/review-fix-loop.md:49`, `skills/code-review/SKILL.md:1299-1306`

---

## Claim 34: "Not changed (outside Paths)": `patterns/orchestrated-review.md:66`, `skills/ui-visual-review/SKILL.md:340`, the four critic standalone defaults, `skills/dependency-upgrade/SKILL.md:60` ("A loop's evidence there fails `ownfile` (no subdirectories)")

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:171-174`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines' contents, that the branch leaves those files untouched, and `ownfile`'s subdirectory refusal; does not establish the regeneration chore's cost.
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat main...HEAD` touches none of `skills/{security-reviewer,architecture-review,performance-reviewer,api-consistency-reviewer,code-fact-check}`, `scripts`, `workflows` or `hooks` (paraphrased — no quote available because the claim covers absence of changes, an empty diff stat). `ownfile` refuses subdirectories with `"$b" != */*` (`scripts/lib/dev-cycle-read.sh:1053`).

**Evidence:** `S1:searches-main.txt`, `scripts/lib/dev-cycle-read.sh:1053`

---

## Claim 35: "Transition, today only: an old-shape non-loop rubric `code-review-rubric-<date>-<slug>.md` could share a name with a new loop rubric whose brief stem is exactly `<date>-<slug>`, the same day. From tomorrow, new non-loop names use `-_`, and old files are dated in the past."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the collision condition and the current tree (no open brief's stem is the key of any existing review file); does not cover briefs still open from before the merge day.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=—
**Replicate annotations:** r1: "Old-shape names also stay in use until this rule lands, not only 'today'." · r2: no file under `docs/reviews/` on main ends in `-<stem>.md` for any of the six other open briefs.
**Legibility-target:** for-author

(Carried from r2, most specific scope.) A loop's key carries its brief's date, not the review's date (`skills/code-review/SKILL.md:1301-1305`: "the key stays the same for the loop's whole life, across days and dispatches"). So the window is not "today": any brief dated on or before the merge day that is still open can later add `code-review-rubric-<its stem>.md`, and that name equals an old-shape non-loop rubric of the same date and slug. Main has one such brief, `2026-12-14-override-log-prefilter` (Status: open, Branch `feat/override-log-prefilter`). Precise version: "until every brief dated on or before the merge day has closed".

**Evidence:** `skills/code-review/SKILL.md:1299-1306`, `docs/working/briefs/2026-12-14-override-log-prefilter.md` (main), `S1:probes.txt`

---

## Claim 36: "Agents derive the key from prose: a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers Step 1's fallback and the short-circuit's once-per-loop bound; does not cover the extra rubric file a misspelled key would also write.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=—
**Replicate annotations:** r1 (Verified, same caveat): "It does not cover the short-circuit's once-per-loop bound: a pass that finds no canonical rubric reads no marker, so a misspelt key could allow a second short-circuit (`SKILL.md:757-760`)." · r2: "does not cover the extra rubric file a misspelled key would also write".
**Legibility-target:** for-author

(Carried from r2.) Step 1's fallback is as stated: "If there is no such file … use full-branch scope" (`skills/code-review/SKILL.md:121-123`). But the same lookup gates the first-red short-circuit's once-per-loop bound: "If no canonical rubric exists yet … there is no marker, so the short-circuit is allowed" (`skills/code-review/SKILL.md:757-758`). A misspelled key therefore also lifts the bound and lets a second pass defer the critics. The skill's own motive for the bound is recall: "security then found 2 High ('don't merge') issues that round 1 could have fixed" (`:741-742`). The final full-panel pass limits the loss, but "loses no recall" overstates it.

**Evidence:** `skills/code-review/SKILL.md:111-126`, `skills/code-review/SKILL.md:738-762`

---

## Claim 37: Step 1: "The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per Output Locations: in a build loop, the one file named after its brief's stem; otherwise the file with the latest date among those whose name is exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)"

**Location:** `skills/code-review/SKILL.md:111-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of Step 1's restated forms with Output Locations (stem key; `<date>-_<branch>` with `/` as `..`; `--pr` and detached excluded from the loop-pass default); does not establish that the agreement is pinned: a mutation of Step 1's form fails no test.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that the agreement is pinned: M3 (Step 1's form changed to `<date>.<branch>`) failed no test" · r1: "does not cover `--pr` or detached runs, which take no loop-pass default range" · r3: "Does not establish that an agent derives the key correctly from prose (research doc's performance F1 note)"; r3 m11 (Step 1 drops `<key>`) fails test 3.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r2.) Output Locations: "`<date>-_<branch>`, the review's date, then `-_`, then the branch under review with each `/` written as `..`" (`:1307-1308`). Step 1's text matches it. `:126`: "If the branch has no name (detached HEAD), do not guess: require an explicit `--range` or `--full`."

**Evidence:** `skills/code-review/SKILL.md:111-131`, `skills/code-review/SKILL.md:1299-1312`, `S2:mutations.txt` (M3), `S3:mutations-summary.txt` (m11)

---

## Claim 38: Stage steps "named per [Output Locations](#output-locations)": k=1 report, replicate path, stale-replicate guard, merge, short-circuit lookup (via Step 1), Stage 2 step 6, Stage 2.5 steps 3-4, Deliverable 2

**Location:** `skills/code-review/SKILL.md:454`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each step names its file by `<key>` in the tree's spelling and links `#output-locations`, and that the anchor exists (`## Output Locations`, `:1268`); does not cover the goal-preamble example (`:1018`) or the end-of-skill reminder (`:1374`), which use `<key>` without a link and agree with the rule.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: the goal-preamble example (`:1018`) and the reminder (`:1374`, r1+r3) use `<key>` with no link.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) `:505-507` reads "`docs/reviews/code-fact-check-report-r1-<key>.md`, `-r2-<key>.md` or `-r3-<key>.md` (named per [Output Locations](#output-locations); those three names exactly, never a glob", and `:1063` reads "`docs/reviews/code-fact-check-submitted-claims-<key>.md` (named per [Output Locations](#output-locations))". r1: `grep -n output-locations` returns `:113`, `:454`, `:499`, `:506`, `:556`, `:920`, `:1063`, `:1068` and `:1259`, plus `rubric.md:10,323`.

**Evidence:** `skills/code-review/SKILL.md:454,497-507,556,753-754,919-921,1018,1062-1068,1259,1268`, `skills/code-review/references/rubric.md:10,323`

---

## Claim 39: stale-replicate guard: "those three names exactly, never a glob: one over the replicate label matches every review's replicates"

**Location:** `skills/code-review/SKILL.md:504-511`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a glob over the label with no key (`code-fact-check-report-r*`), which matches every review's replicates under the new tree; does not cover a key-anchored glob (`r*-<key>.md`), which matches far less (it can still match a key that ends in `-<key>`).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: a key-anchored glob "can still match a key that ends in `-<key>`" · r1: "It does not establish agent compliance."
**Legibility-target:** for-orchestrator-synthesis

(Carried from r2.) Under the tree (`:1276-1278`) every review's replicates start `code-fact-check-report-r<N>-`, so `code-fact-check-report-r*` matches them all (paraphrased — no quote available because the claim is about glob matching over the name set, not one snippet).

**Evidence:** `skills/code-review/SKILL.md:503-517,1276-1278`

---

## Claim 40: First-red short-circuit: "If no canonical rubric exists yet … When the loop's rubric is a new day's file (outside a build loop), the pass that creates it copies any marker line … from the previous dated file"

**Location:** `skills/code-review/SKILL.md:757-762`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Output Locations (new files only outside a build loop on a new date) and with rubric.md:17-19; does not judge the bound itself or the marker mechanics, which this branch did not change.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish the marker mechanics themselves, which this branch did not change." · r2: "does not judge the bound itself".
**Legibility-target:** for-orchestrator-synthesis

`:760`: "When the loop's rubric is a new day's file (outside a build loop), the pass that creates it copies any marker line"; rubric.md:18-19: "Outside a build loop, a new date mid-loop is a continuation, not a new review: the new file copies the `Commit:` stamp and any marker line from the previous one." The step identifies the rubric "as in [Step 1](#step-1-determine-scope)'s loop-pass default range" (`:753-754`, r3).

**Evidence:** `skills/code-review/SKILL.md:753-762,1303-1305`, `skills/code-review/references/rubric.md:15-20`

---

## Claim 41: Stage 2 step 6: "save its critique as `docs/reviews/<kind>-<key>.md`, its kind as the Output Locations tree lists it (`security-review`, never `security-reviewer-review`)"

**Location:** `skills/code-review/SKILL.md:919-921`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the tree lists `security-review-<key>.md` (`:1280`) and that the instruction agrees with it; does not establish what kind names the contextual critics' dispatches use beyond the tree.
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** r3: "Does not establish what kind names the contextual critics' dispatches use beyond the tree."
**Legibility-target:** for-orchestrator-synthesis

The tree's critic entries (`:1280-1287`) all have the `<kind>-<key>.md` shape. Test 4 pins the phrase (r3 mutation m5 fails it).

**Evidence:** `skills/code-review/SKILL.md:919-921,1280-1287`, `S3:mutations-summary.txt`

---

## Claim 42: "**Per-review names.** This is the one statement of the rule; Step 1, the stage steps and references/rubric.md use it by its `<key>`."

**Location:** `skills/code-review/SKILL.md:1293-1295`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stage steps and rubric.md, which do use `<key>` and cite the rule, and Step 1's restatement, which currently agrees; does not establish that the restatement is pinned to the rule.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: `references/rubric.md:11-12` also restates both forms by example (`code-review-rubric-2026-07-29-_feat..auth-tokens.md`) · r2: the restatements were added on purpose (rubric C3) · r3: "Does not establish any disagreement: every restatement found agrees"; "milder" than override-log row `fix/fact-check-report-names` · r1+r2: a drift in Step 1 fails no test (r1 M2, r2 M3).
**Legibility-target:** for-author

(Carried from r1.) Step 1 restates the non-loop key's shape and its encoding: `exactly \`code-review-rubric-<date>-_<branch>.md\`, \`<branch>\` this branch written as the key / writes it (each \`/\` as \`..\`)` (`:115-116`). So the rule is stated in full once and in part a second time — the same class as the considered override row for `fix/fact-check-report-names`. Mutation M2 changes Step 1 to `(each \`/\` as \`-\`)`, and `code-review-report-names.bats` passes (`M2-step1-encoding: exit 0 ; failing:`). To be precise: "the one full statement; Step 1 repeats the non-loop form for its lookup", or drop Step 1's parenthetical.

**Evidence:** `skills/code-review/SKILL.md:112-117,1293-1312`, `skills/code-review/references/rubric.md:9-12`, `S1:mutations.txt`, `S2:mutations.txt` (M3)

---

## Claim 43: "For a build-loop brief: when the review serves a brief … (the run's instructions name it, or its `Branch:` line names the branch under review and the run has no `--pr`), the key is `<stem>` … Every name then ends in `-<stem>.md`, which is what the build-loop gate counts as the loop's own review file (`ownfile` …)"

**Location:** `skills/code-review/SKILL.md:1299-1306`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` accepting every kind × label name built from a stem when the file is added (`A`), `pathform` accepting them, briefs carrying a `Branch:` line, and that the `Branch:` route excludes `--pr`; does not establish acceptance of a modified review (never own), how an agent recognises a brief from its instructions, or that the gate's other S rules pass a given loop.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that the gate's other S rules (Paths:, never globs) pass a given loop" · r2: "does not cover a modified (M) review, which is never own" · r3: does not establish "how an agent recognises a brief from its instructions".
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) Test 7 runs `ownfile` on every tree kind with labels '', r1, r2 and r3 for stem `2026-12-15-critic-report-names` (`ok 7`). It fails when `ownfile`'s suffix arm is narrowed (m9) or made to accept everything (m10). The dev cycle requires `a line \`Branch: NAME\`` in each brief (`skills/dev-cycle/SKILL.md:1086`, r1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `skills/dev-cycle/SKILL.md:1086`, `test/skills/code-review-report-names.bats:138-153`, `S3:bats-run.txt`, `S3:mut-m9-ownfile-exact.out`, `S3:mut-m10-ownfile-any.out`, `S1:probes.txt`

---

## Claim 44: "'In a build loop', here, in Step 1 and in `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it."

**Location:** `skills/code-review/SKILL.md:1305-1306`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the uses of the phrase in the places it lists, which all fit the definition; does not cover a use outside the list that this branch added.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: generic-sense uses also at `:185` and `:691` (unchanged text about headless runs); r3 confidence Medium · r2: alternative fix "scope the definition to name keys".
**Legibility-target:** for-author

(Carried from r1.) The branch also added `When the loop's rubric is a new day's file (outside a build loop), the pass that` in the first-red short-circuit, mechanic 6 (`:760`), which is not "here", Step 1 or rubric.md. Meanwhile `:691` (`any run with no user to answer (a build loop, a headless or scheduled run)`, unchanged) uses the phrase in its ordinary sense. To be precise, the list should name the short-circuit (mechanic 6) too.

**Evidence:** `skills/code-review/SKILL.md:185,691,760,1305-1306`

---

## Claim 45: "Otherwise: `<date>-_<branch>` … branch `feat/x` gives `security-review-2026-12-15-_feat..x.md` and `feat-x` gives `security-review-2026-12-15-_feat-x.md`. A `--pr <N>` review uses `.pr<N>` … (`2026-12-15-_.pr42`) … detached HEAD uses `.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`)."

**Location:** `skills/code-review/SKILL.md:1307-1312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each worked example follows the stated rule, and that the examples are pinned by tests 5 and 8; does not establish the rule's behaviour for branch names outside `NAMECHARS`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2+r3: non-NAMECHARS characters are kept as-is; such keys are never loop-own.
**Legibility-target:** for-orchestrator-synthesis

Test 5 (`ok 5 this test's key rule reproduces the skill's worked examples`) builds the `feat/x`, `feat-x` and `fix/foo` names with `branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }` (`test/skills/code-review-report-names.bats:38`) and finds them in Output Locations. r1 M7 (changes the `feat/x` example) fails test 5; r2 M12 (`.pr42` example changed) fails test 8.

**Evidence:** `test/skills/code-review-report-names.bats:36-38,97-110,162-176`, `S1:bats-run.txt`, `S1:mutations.txt`, `S2:mutations.txt`

---

## Claim 46: "Two different reviews never share a name … The kinds are fixed and none is another's prefix, and every key starts with a date, which no label does … no stem key has the `_`. git refuses `..` in a branch name and a `.` at the start of any of its parts, so writing `/` as `..` keeps `feat/x` apart from `feat-x`, and the `.pr<N>` and detached forms are no branch's."

**Location:** `skills/code-review/SKILL.md:1314-1321`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same facts as Claim 18 (git ref rules, `SLUG`, the regex), the `fix/foo-r1` example, and the collision test over 572 generated names; does not establish distinctness between two non-loop reviews of one branch on one day, which share files by design, collisions with pre-rule names (Claim 35), or case-insensitive file systems (Claim 20).
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r1: "does not establish distinctness between two non-loop reviews of one branch on one day, which share files by design" · r2: "does not cover collisions with pre-rule names … or case-insensitive file systems" · r3: does not establish behaviour for branch names outside the gate's set.
**Legibility-target:** for-orchestrator-synthesis

Test 6 (`ok 6 names built by the rule never collide, across the brief's branch pairs`) generates 11 kinds × 4 labels × 13 keys and finds no duplicates with `sort | uniq -d` (r1). The `fix/foo-r1` / `fix/foo` pair is distinct (`code-fact-check-report-<date>-_fix..foo-r1.md` vs `code-fact-check-report-r1-<date>-_fix..foo.md`, r2).

**Evidence:** `scripts/lib/dev-cycle-read.sh:225-226`, `test/skills/code-review-report-names.bats:112-133`, `S1:probes.txt`, `S1:bats-run.txt`, `S2:refformat.txt`

---

## Claim 47: "Both key kinds keep the `-` after the date that the gate's rubric reader (`rubric_lines` in `scripts/lib/rubric-check.sh`) groups dated rubrics by."

**Location:** `skills/code-review/SKILL.md:1321-1323`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `rubric-check.sh:291` against a stem key, `<date>-_feat..x`, `<date>-_main`, `.pr42` and `.a1b2c3d`; does not establish grouping between a loop and a non-loop rubric (they land in different groups, as intended).
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r3: loop and non-loop rubrics "land in different groups (`critic-report-names` vs `_<branch>`), as intended".
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) Test 8 (`ok 8`) asserts the match and `BASH_REMATCH[1] = 2026-12-15` for each form. `S3:probes.txt` P3 shows `match code-review-rubric-2026-12-15-_feat..x.md date=2026-12-15 group=_feat..x`.

**Evidence:** `scripts/lib/rubric-check.sh:291`, `test/skills/code-review-report-names.bats:162-176`, `S3:probes.txt` (P3)

---

## Claim 48: "Within one review-fix loop, each pass rewrites these files in place … (git keeps each pass that was committed); a pass adds no label of its own (`-p1`, `-final`), since the stage steps and Step 1 read only these names. A new key means new files (outside a build loop, a new date or branch)."

**Location:** `skills/code-review/SKILL.md:1325-1329`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the readers (Step 1, guard, merge, Stage 2.5, the Confirmed-Good cross-check) name only label-free or `-r<N>` paths; does not establish that build loops stop adding pass labels.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r1+r2: does not establish that loops follow it.
**Legibility-target:** for-orchestrator-synthesis

Step 1 says `Ad-hoc labels (\`-iter2\`, \`-final\`) never count` (`:117-118`), and every stage-step path is `<kind>[-r<N>]-<key>.md`. 7a86f525 shows the pass-2 reports rewritten in place (r1, paraphrased — no quote available because the claim is about commit history).

**Evidence:** `skills/code-review/SKILL.md:117-119,1325-1329`, `skills/code-review/references/rubric.md:15-28`, commit 7a86f525

---

## Claim 49: rubric.md: "Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per SKILL.md's Output Locations (e.g. `code-review-rubric-2026-07-29-_feat..auth-tokens.md` … or `code-review-rubric-2026-12-15-critic-report-names.md` in the build loop for that brief)"

**Location:** `skills/code-review/references/rubric.md:9-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link target and both examples' agreement with the rule; does not cover the unchanged `a branch slug of \`main\`` (`:261`), which describes a review's scope, not a file name.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "does not cover the unchanged `a branch slug of \`main\`` (`:261`)" · r2+r3: removing the link fails test 3 (r2 M6, r3 m13).
**Legibility-target:** for-orchestrator-synthesis

`:9-10`: "Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per [SKILL.md's Output Locations](../SKILL.md#output-locations)". `feat/auth-tokens` → `2026-07-29-_feat..auth-tokens` under `SKILL.md:1307-1308` (r2).

**Evidence:** `skills/code-review/references/rubric.md:9-13`, `S2:mutations.txt` (M6), `S3:mutations-summary.txt` (m13)

---

## Claim 50: "A *new* file is created only when the key changes (outside a build loop, a new date or branch; a build loop's key never changes) … in a build loop, whose key never changes, it is how every later loop on the same brief starts."

**Location:** `skills/code-review/references/rubric.md:15-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations' stem key ("stays the same for the loop's whole life") and Step 1's `Loop closed at` handling; does not cover a brief moved to `briefs/closed/`, after which the `Branch:` route names no open brief.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not cover a brief moved to `briefs/closed/`, after which the `Branch:` route names no open brief" · r3: "does not establish the `--pr`/detached key changes, which 'a new date or branch' summarises loosely (`.pr<N>` stands in for the branch)".
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:1304-1305`: "the key stays the same for the loop's whole life, across days and dispatches"; Step 1 `:123-126` removes the marker lines "(if this pass updates the same file)".

**Evidence:** `skills/code-review/references/rubric.md:15-30`, `skills/code-review/SKILL.md:123-126,1299-1306`

---

## Claim 51: "Every other report this skill produces is named per review the same way."

**Location:** `skills/code-review/references/rubric.md:58-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every report in the tree; `override-log.md` is a log, not a report, and is excluded by `SKILL.md:1295`.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

Every tree entry but `override-log.md` is `<kind>[-r<N>]-<key>.md` (`SKILL.md:1274-1287`, r1); `SKILL.md:1295`: "Every file in the tree but `override-log.md`" (r2).

**Evidence:** `skills/code-review/SKILL.md:1272-1297`

---

## Claim 52: rubric.md replicate cross-check path `code-fact-check-report-r<N>-<key>.md`

**Location:** `skills/code-review/references/rubric.md:320-322`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the path with the tree and its link to Output Locations; does not establish anything beyond the name.
**Replicate verdicts:** r1=— · r2=— · r3=Verified (compound) · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

The replicate path at `:320` matches the tree (`SKILL.md:1276-1278`) and links `../SKILL.md#output-locations` (r3, paraphrased — no quote available because r3 recorded the agreement, not the line text).

**Evidence:** `skills/code-review/references/rubric.md:320-322`, `skills/code-review/SKILL.md:1276-1278`

---

## Claim 53: Usage comment `REPORT_PATH=docs/reviews/code-fact-check-report-<key>.md`

**Location:** `test/skills/code-fact-check-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the tree's merged-report name; does not run the format suite against a report.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

Matches `├── code-fact-check-report-<key>.md` (`skills/code-review/SKILL.md:1275`).

**Evidence:** `test/skills/code-fact-check-format.bats:7`, `skills/code-review/SKILL.md:1275`

---

## Claim 54: "# The Output Locations tree must list the replicate files so they persist for audit." with `echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-report-r1-<key>.md' || fail "Output Locations does not list the replicate reports"`

**Location:** `test/skills/code-review-factcheck-replication.bats:57-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the edited assertion's power over the tree; does not establish a gap in the suite as a whole, because `code-review-report-names.bats` test 1 does check the tree.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: the weakness predates the branch (main's string also appeared in the guard); test 1 of `code-review-report-names.bats` carries the property.
**Legibility-target:** for-author

(Carried from r1.) The assertion greps the whole skill, and the same string appears in the stale-replicate guard (`of this review, \`docs/reviews/code-fact-check-report-r1-<key>.md\``, `SKILL.md:505`). Mutation M11 deletes the r1 line from the tree: this suite passes (`M11-tree-drop-r1-replication: exit 0 ; failing:`), while `code-review-report-names.bats` fails test 1 (`not ok 1`). To be precise, scope the grep to the Output Locations section, or point the comment at report-names test 1.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-60`, `skills/code-review/SKILL.md:505,1276`, `S1:mutations.txt`, `S2:m-M1-drop-r1-tree.log`, `S3:mut-m17-tree-r1.out`, `S3:mut-m17b-tree-r1.out`

---

## Claim 55: "# The stale-replicate guard deletes what it names; a glob over the replicate label (report-r*) would also match every other review's replicates." with `grep -rnE -- 'report-r(\*|\[|\?)'`; header comment "every fact-check report name carries the review's key, as the rubric's does"

**Location:** `test/skills/code-review-factcheck-replication.bats:62-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the assertion is armed against an `r*`/`r[`/`r?` glob in `skills/code-review` and the submitted-claims `<key>` check; does not catch a glob written another way (`report-*-<key>`) or brace forms (`r{1,2,3}`).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not catch a glob written another way (`report-*-<key>`)" · r2: "does not catch brace forms (`r{1,2,3}`), which the comment does not claim" · r3: "Does not establish detection of brace or other glob forms."
**Legibility-target:** for-orchestrator-synthesis

Mutation M8 (r1) rewrites the guard to `code-fact-check-report-r*-<key>.md`, and the suite fails `not ok 4 no fact-check report is saved under a fixed, per-repo name`. r3 m16 (submitted-claims report renamed to a fixed name) also fails test 4.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:62-82`, `S1:mutations.txt`, `S2:mutations.txt` (M9), `S3:mut-m14-glob.out`, `S3:mut-m16-submitted.out`

---

## Claim 56: Usage comment `REPORT_PATH=docs/reviews/code-review-rubric-<key>.md`

**Location:** `test/skills/code-review-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the tree's rubric name only.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

Matches `├── code-review-rubric-<key>.md` (`skills/code-review/SKILL.md:1274`).

**Evidence:** `test/skills/code-review-format.bats:7`, `skills/code-review/SKILL.md:1274`

---

## Claim 57: test header: "Date-only critic names let two branches add the same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged report with fix/foo's first replicate."

**Location:** `test/skills/code-review-report-names.bats:3-9`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule summary against SKILL.md and the historical collisions under main's old rule (`/` as `-`, `-r<N>` after the slug); does not establish the "stated once" property beyond the phrase test 3 counts.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish the 'stated once' property beyond the phrase test 3 counts (see claim 24)" [r3's claim 24 = merged Claim 42].
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) Main's text was "the branch name with `/` replaced by `-`" (`references/rubric.md:9-10` at e832cdb4) and "`code-fact-check-report-<date>-<branch-slug>-r1.md`" (SKILL.md tree at e832cdb4). Under those rules both stated collisions follow (paraphrased — no quote available because the collision comes from applying the old rule to the two branch pairs).

**Evidence:** `test/skills/code-review-report-names.bats:3-9`, `e832cdb4:skills/code-review/references/rubric.md:9-10`, `e832cdb4:skills/code-review/SKILL.md:1270-1275`

---

## Claim 58: "This test's copy of the key rule, held to the skill's own worked examples in the 'worked examples' test below" and test 5 "this test's key rule reproduces the skill's worked examples"

**Location:** `test/skills/code-review-report-names.bats:36-38,97-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both directions — skill examples changed and the test's `branch_key` changed to `/`→`-` each fail test 5; does not tie the `.pr`/detached forms (test 8 does).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

(Carried from r2.) M5 (skill examples changed) and M16 (test's `branch_key` changed to `/`→`-`) each fail test 5. r3: m6 fails test 5, m20 fails tests 5 and 6.

**Evidence:** `test/skills/code-review-report-names.bats:36-43,97-110`, `S2:mutations.txt` (M5, M16), `S1:mutations.txt` (M7), `S3:mut-m6-example.out`, `S3:mut-m20-branchkey-slug.out`

---

## Claim 59: test 1 title "the Output Locations tree names every report <kind>[-r<N>]-<key>.md"

**Location:** `test/skills/code-review-report-names.bats:45-57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test checks: the eleven required kinds and r1-r3 appear in the shape; does not check entries outside that list.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 (Verified): "does not catch an extra, wrongly shaped tree line (M2, Claim 52)" [r2's Claim 52 = merged Claim 60] · r3: m1, m2, m3, m17b each fail test 1.
**Legibility-target:** for-author

(Carried from r1.) `tree_kinds` keeps only lines that already match `s/^├── ([a-z-]+)-<key>\.md.*/\1/p` (`:33`), and the loop checks that each expected kind is present (`:47-51`). Mutation M1b adds a fixed-name tree entry (`code-review-summary.md`), and the suite passes. To be precise: "the Output Locations tree lists every required report as <kind>[-r<N>]-<key>.md".

**Evidence:** `test/skills/code-review-report-names.bats:26-34,45-57`, `S1:mutations.txt`, `S2:mutations.txt`, `S3:mutations-summary.txt`

---

## Claim 60: test 2 title "no date-only, branch-slug or suffix-labelled report name remains in the skill"

**Location:** `test/skills/code-review-report-names.bats:59-64`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placeholder forms: `review-<date>`, `review-{date}`, `<branch-slug>`, `{critic-name}` and `<key>-r…`; does not cover concrete examples.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "does not cover other suffix labels after the key" — M2 added `├── security-review-<key>-final.md` to the tree and no test failed; the `-final`/`-p1` suffixes are what the research doc (:18, :33) names as the loops' suffix shapes; precise title "no date-only, branch-slug or `-r`-suffixed name".
**Legibility-target:** for-author

(Carried from r1.) The regex is `'review-(<date>|\{date\})|<branch-slug>|\{critic-name\}|<key>-r[0-9N<]'` (`:61`). Mutation M3 restores main's kind of example, `security-review-2025-01-15.md`, and the suite passes. To be precise: "no placeholder-form …".

**Evidence:** `test/skills/code-review-report-names.bats:59-64`, `S1:mutations.txt`, `S2:m-M2-final-suffix-in-tree.log`

---

## Claim 61: test 3 "the key rule is stated once, in Output Locations, and cited elsewhere", with comments "A review is keyed to a brief by its instructions or by the brief's Branch: line", "rubric.md names the rubric by citing the rule, not by restating it", "Step 1's loop-pass lookup finds the rubric by this review's key"

**Location:** `test/skills/code-review-report-names.bats:66-84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a one-time count of the exact phrase ``with each `/` written as `..` ``, its presence in Output Locations, the `Branch:` route phrase, rubric.md's link and Step 1's `code-review-rubric-<key>.md`; does not detect a restatement in other words.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1 (Verified): "It does not establish that the rule is restated nowhere else in other words (see Claim 24: M2 passes)" [r1's Claim 24 = merged Claim 42] · r3: test 3 "counts only the exact phrase" (m4 catches that phrase only); m11, m12, m13 fail it.
**Legibility-target:** for-author

(Carried from r2.)

```bash
# test/skills/code-review-report-names.bats:68-69
  n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)
  [ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"
```

M8 (Step 1's wording changed to the exact phrase) fails test 3, but Step 1 at HEAD already restates the rule in other words, "(each `/` as `..`)" (`skills/code-review/SKILL.md:116`), and passes. M3 (Step 1's restated form made wrong) also passes. The title's "stated once" holds only for that one phrase. M6, M13 and M14 each fail test 3, so its citing checks have failing power.

**Evidence:** `test/skills/code-review-report-names.bats:66-84`, `skills/code-review/SKILL.md:111-118`, `S2:mutations.txt` (M3, M6, M8, M13, M14), `S1:mutations.txt` (M10)

---

## Claim 62: test 4 "Stage 2 names each critic report by its tree kind and this review's key"

**Location:** `test/skills/code-review-report-names.bats:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 6's `<kind>-<key>.md`, the `never \`security-reviewer-review\`` exclusion and the goal-preamble example; does not establish that agents dispatch with the right kind.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "It does not establish that agents dispatch with the right kind."
**Legibility-target:** for-orchestrator-synthesis

Mutation M9 (r1) deletes `never \`security-reviewer-review\``, and the test fails (`not ok 4 Stage 2 names each critic report by its tree kind and this review's key`). r2 M10 and r3 m5 also fail it.

**Evidence:** `test/skills/code-review-report-names.bats:86-95`, `S1:mutations.txt`, `S2:mutations.txt` (M10), `S3:mutations-summary.txt`

---

## Claim 63: test 6 "names built by the rule never collide, across the brief's branch pairs", with comment "git's dot rules (a part other than the last may end with ., and none may start with one)"

**Location:** `test/skills/code-review-report-names.bats:112-133`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers distinctness over the generated set (the brief's pairs, dot cases, a brief-slug-named branch, `.pr42`, a detached key and a stem key) and the dot-rule comment; does not prove injectivity over all branch names (Claim 18 gives that argument) or exercise the skill text directly.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not exercise the skill text directly (test 5 links the two)" · r3: test 6's `-ge 100` floor catches an empty kind list.
**Legibility-target:** for-orchestrator-synthesis

E1 `ok 6` (r1). Probe: `valid   a./b`, `INVALID a.`, `INVALID a/.b`. The `-ge 100` guard is met: 11 × 4 × 13 = 572 lines (paraphrased — no quote available because the count is computed from the loop bounds at `:115-125`). r2 M16 fails test 6.

**Evidence:** `test/skills/code-review-report-names.bats:112-133`, `S1:bats-run.txt`, `S1:probes.txt`, `S2:mutations.txt` (M16), `S3:mut-m20-branchkey-slug.out`

---

## Claim 64: test 7 comment "ownfile is a suffix match, so a non-loop key for a branch whose name ends in -<stem> would pass it too …; this checks the same report under this brief's own branch's non-loop key." and title "every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not"

**Location:** `test/skills/code-review-report-names.bats:135-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real `ownfile`, sourced from the lib, for 44 stem names and the 44 matching `fix/critic-report-names` non-loop names, and the armed side; does not check `pathform`, `floor`'s lower-casing step (the test calls `ownfile` directly), or other branches' non-loop keys.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "It does not check `pathform`" · r3: "Does not establish `floor`'s lower-casing step, which the test bypasses by calling `ownfile` directly. Stems are lower case anyway." · r2: "does not test other branches' non-loop keys (the comment says why)".
**Legibility-target:** for-orchestrator-synthesis

Mutation M5 (r1) makes `ownfile` return 0 for everything, and the test fails (`not ok 7`). r3: m9 and m10 fail test 7; m2 (a kind dropped) fails it at the `-ge 11` guard.

**Evidence:** `test/skills/code-review-report-names.bats:135-153`, `scripts/lib/dev-cycle-read.sh:1049-1054`, `S1:mutations.txt`, `S2:mutations.txt` (M7), `S3:probes.txt` (P2), `S3:mutations-summary.txt`

---

## Claim 65: test 8 comment "The pattern is copied here and held to the gate's own text, so a change on either side fails this test. The --pr and detached keys are the skill's own worked examples, so a change to either form in Output Locations fails here too (pass-2 review)."

**Location:** `test/skills/code-review-report-names.bats:155-176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex pin and the example pins, both armed; does not cover a change to the forms' prose definition.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Does not establish the landings output itself, which was not run." · r2: Carried reds read as open per `scripts/lib/rubric-check.sh:85`; M11 (gate text) and M12 (`.pr42` example) fail test 8 · r3: m7, m8, m21 each fail test 8 alone.
**Legibility-target:** for-author

(Carried from r1.) Mutation M4 changes `uses \`.pr<N>\` in place of the` to `uses \`+pr<N>\``, and the suite passes (`M4-pr-form-prose: exit 0 ; failing:`). Only a change to the examples `(\`2026-12-15-_.pr42\`)` and `(\`2026-12-15-_.a1b2c3d\`)` fails the test (`:166-169`). The rest of the comment holds: an unmatched name is read in full (`else files+=("$p")`, `rubric-check.sh:296`), and a Carried red reads as open (`a Split or Carried red reads as open`, `rubric-check.sh:85`). To be precise: "so a change to either example in Output Locations fails here too".

**Evidence:** `test/skills/code-review-report-names.bats:155-176`, `scripts/lib/rubric-check.sh:85,291-296`, `S1:mutations.txt`, `S2:mutations.txt` (M11, M12), `S3:mut-m7-pr.out`, `S3:mut-m8-gate-regex.out`, `S3:mut-m21-detached.out`

---

## Claim 66: "every key starts with an ISO date, so glob order follows the dates in the names (a build loop's key keeps its brief's date for the loop's whole life), and the last match is taken as newest"

**Location:** `test/skills/helpers.bash:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `latest_rubric` taking the glob's last match, every key starting with a date, and every existing `code-review-rubric-*.md` on e832cdb4 (194 files) starting with a date; does not establish an order among same-date rubrics, which depends on the locale's collation, or that the chosen file is the most recently written.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "It does not establish an order within one date; the comment says only 'taken as newest'." · r2: "'taken as newest' is accurately hedged, as a loop key's date is the brief's" · r1+r2 confidence High.
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3, most specific scope.)

```bash
# test/skills/helpers.bash:99-105
latest_rubric() {
  local f newest=""
  for f in docs/reviews/code-review-rubric-*.md; do
    [ -e "$f" ] || continue
    newest="$f"
  done
  [ -n "$newest" ] || newest="docs/reviews/code-review-rubric.md"
```

`grep -E '^code-review-rubric-' S3:reviews-e832.txt | grep -vE '^code-review-rubric-[0-9]{4}-'` returns nothing.

**Evidence:** `test/skills/helpers.bash:93-107`, `S3:reviews-e832.txt`, `S1:probes.txt`

---

## Claim 67: Commit 4fc5f9ac's motivation and test claims (date-only critic names collided on 2026-12-14; `/` as `-` merged `feat/x` with `feat-x`; `fix/foo-r1`'s merged report was `fix/foo`'s first replicate; stem-named loop rubrics were invisible to the loop-pass lookup; "New test … pins it, including against the gate's real ownfile"; "editing them stales 30 eval reports")

**Location:** commit 4fc5f9ac (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each historical statement against main's old text and the new file at 4fc5f9ac sourcing `ownfile`; does not cover the rule's form (Claim 68) or the "cite it" sentence (Claim 69).
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

(Carried from r3.) `git show 4fc5f9ac:test/skills/code-review-report-names.bats` line 137 runs `bash -c 'source "$1" && ownfile "$2" "$3" A'`. Main's Step 1 required "exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`" (diff's removed lines). A loop rubric named after its brief's stem (`code-review-rubric-2026-12-15-health-check-getcwd-warning.md` for branch `test/health-check-getcwd-warning`) does not have that name.

**Evidence:** `git show 4fc5f9ac`, `e832cdb4:skills/code-review/SKILL.md:111-116`

---

## Claim 68: Commit 4fc5f9ac: "Output Locations now states one rule: <kind>[-r<N>]-<key>.md, the key a build loop's brief stem … or <date>.<branch with / as ..>"

**Location:** commit 4fc5f9ac (message body)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the non-loop key form as of HEAD; accurate for 4fc5f9ac's own tree.
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Stale · r3=Mostly accurate (compound)
**Replicate annotations:** r1: "the `<date>.<branch>` rule [is] accurate for that tree; 40b5fa1d later changed the rule to `-_`" · r3: "Does not judge the shape `<date>.<branch>`, which was true at that commit and replaced in 40b5fa1d" · r2: "Commit messages are immutable; the later commit records the change, so this needs only a note at merge."
**Legibility-target:** for-author

(Carried from r2.) 40b5fa1d changed it: "A1: the non-loop key becomes <date>-_<branch> (was <date>.<branch>)". HEAD's Output Locations says `<date>-_<branch>` (`skills/code-review/SKILL.md:1307`).

**Evidence:** `git log -1 40b5fa1d`, `skills/code-review/SKILL.md:1307-1312`

---

## Claim 69: Commit 4fc5f9ac: "Stage steps, Step 1, Stage 2 step 6 and references/rubric.md cite it."

**Location:** commit 4fc5f9ac (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 4fc5f9ac's tree, where the guard, the merge and Stage 2.5 used `<key>` without linking Output Locations (pass-1 fact-check claim 22, rubric A5), and HEAD, where they link it.
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
**Replicate annotations:** r1+r2+r3: already acknowledged on the rubric as C9 (commit history immutable); fixed in the text by 40b5fa1d · r2: same class as override-log row 1133.
**Legibility-target:** for-author

(Carried from r2, the atomic verdict; quotes from r1 and r3.) At 4fc5f9ac the merge and Stage 2.5 steps named `<key>` without a link: `Produce the canonical \`docs/reviews/code-fact-check-report-<key>.md\` yourself by merging the` (`4fc5f9ac:skills/code-review/SKILL.md:555`) and ``docs/reviews/code-fact-check-submitted-claims-<key>.md` with a `Commit:`` (`:1062`). r3 adds the stale-replicate guard (`:504-505`) and `:1067`, while Step 1 (`:112-113`), the k=1 report (`:453`), the replicate path (`:497`), step 6 and Deliverable 2 (`:1258`) did link.

**Evidence:** `4fc5f9ac:skills/code-review/SKILL.md:112,453,497,504-505,555,1062,1067,1258`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (rows A5, C9)

---

## Claim 70: Commit 435b9d65: "Loop pass (k=1): fact-check plus security, performance, api-consistency and architecture critics. No red; 9 amber."

**Location:** commit 435b9d65 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six files the commit adds and the rubric's row counts at that commit (9 `A` rows, 0 red rows, `Fact-check runs: 1`); does not re-derive the findings.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 435b9d65` adds the api-consistency, architecture, fact-check, rubric, performance and security reports. The rubric at that commit has 9 `| A<n> |` rows and 0 `| R<n> |` rows (r1, paraphrased — no quote available because the claim is a count, from `grep -c`).

**Evidence:** `git show --stat 435b9d65`, `435b9d65:docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`

---

## Claim 71: Commit 40b5fa1d's fix-to-row map: "A1 …; A2 …; C1, C2 …; A4, A5, C3, C4, C5: stage steps cite Output Locations; Step 1 names the encoded branch; rubric.md wording no longer assumes date-stamped files; A3, A6-A9, C6-C8: research doc and test wording and assertions."

**Location:** commit 40b5fa1d (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed row against the rubric's row text and the commit's tree; does not judge the immutability of the message (accepted class).
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1 (Verified): "It does not certify that each fix was correct: C7's new count was itself wrong and was fixed again in 7a86f525 (rubric A12)." · r2: "C7's fix in this commit was itself wrong".
**Legibility-target:** for-author

(Carried from r3.) Every row is mapped to a real change except C7. C7 ("(6 per unit)" wrong) is listed as fixed, but at 40b5fa1d the research doc reads "(12 for u0a-u0c, 8 or 4 for later units)" (`git show 40b5fa1d:docs/working/research-2026-12-15-critic-report-names.md`, line 19). That is still wrong: the real range is 4 to 24 (Claim 3). The rubric records this itself, with C7 "Fixed (7a86f525; 40b5fa1d still miscounted, see A12)". A minor imprecision: A4 (the guard's "glob `r*.md`" phrase) is grouped under "stage steps cite Output Locations", but its fix was a rewording.

**Evidence:** `40b5fa1d:docs/working/research-2026-12-15-critic-report-names.md:19`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (rows A4, A12, C7), `git show --stat 40b5fa1d`

---

## Claim 72: Commit 7a86f525: "Security F1: a --pr review never keys on a brief through its Branch: line … API-consistency F1, architecture A2: 'in a build loop' is defined once … API-consistency F2: two leftover date-stamp phrases … the dated-rubric test now pins the skill's own --pr and detached examples (the detached one is new) … Fact-check claims 1, 4 and 5b: research doc count and reasons."

**Location:** commit 7a86f525 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change at HEAD (rubric rows A10-A14, C17, C19) and the "detached one is new" claim; does not claim a test pins the `--pr` exclusion, and none does.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: no test pins the `--pr` exclusion ("M15 fails no test") · r3: "Does not cover the definition's scope list (claim 26)" [r3's claim 26 = merged Claim 44] · r1: "does not re-verdict the fixed counts".
**Legibility-target:** for-orchestrator-synthesis

(Carried from r2.) At 40b5fa1d the detached form had no example (`grep -c a1b2c3d` = 0; r1 quotes ``branch (detached HEAD) uses `.<short HEAD SHA>`.`` at `40b5fa1d:skills/code-review/SKILL.md:1311`). The tip adds `(\`2026-12-15-_.a1b2c3d\`)` (`SKILL.md:1312`) and `the run has no \`--pr\`` (`:1301`). Test 8's pins hold, with M12 failing it.

**Evidence:** `git show 7a86f525`, `skills/code-review/SKILL.md:126,1299-1312,1371-1374`, `test/skills/code-review-report-names.bats:73,162-176`, `S2:mutations.txt` (M12, M15)

---

## Claim 73: Commit 258c310c: "Stamp 40b5fa1d; pass-1 ambers fixed in 40b5fa1d, pass-2 ambers (A10-A14) fixed in 7a86f525. The pass-2 reports went in with 7a86f525."

**Location:** commit 258c310c (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's first line `Commit: 40b5fa1d`, rows A1-A9 "Fixed (40b5fa1d)", A10-A14 "Fixed (7a86f525)", and 7a86f525's stat listing the five pass-2 reports; does not judge the rubric's tiering or re-verify each fix.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

The rubric's first line is `Commit: 40b5fa1d`. Rows A10-A14 read `✅ Fixed (7a86f525…)`. `git show --stat 7a86f525` changes the five pass-2 reports, and 258c310c changes only the rubric (paraphrased — no quote available because the claim is about commit contents).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1`, `git show --stat 7a86f525 258c310c`

---

## Submitted Claims

## Claim 74: "A key built from any branch name git accepts contains no `/`, so a stale-replicate delete path is a single file directly under `docs/reviews/`."

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:1307-1312`, `skills/code-review/SKILL.md:504-507`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three key forms the rule defines (brief stem, `<date>-_<branch>` with every `/` written as `..`, and the `.pr<N>` / `.<short SHA>` forms) and the three exact replicate names the guard deletes; does not establish that an agent following the prose computes the key correctly, nor that a very long many-part branch yields a file name under the 255-byte limit (a creation error, not a path outside `docs/reviews/`).
**Legibility-target:** for-orchestrator-synthesis

The non-loop key replaces every `/`, and other key forms hold none:

```
skills/code-review/SKILL.md:1307-1312
- **Otherwise**: `<date>-_<branch>`, the review's date, then `-_`, then the branch under
  review with each `/` written as `..` and every other character as it is: ...
  A `--pr <N>` review uses `.pr<N>` in place of the
  branch (`2026-12-15-_.pr42`), ... and a review with no
  branch (detached HEAD) uses `.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`).
```

The build-loop key is "`<stem>`, the brief's file name without `.md`" (`skills/code-review/SKILL.md:1301`), and a file name holds no `/`. The guard names exactly three files:

```
skills/code-review/SKILL.md:504-507
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-r1-<key>.md`, `-r2-<key>.md`
   or `-r3-<key>.md` (named per [Output Locations](#output-locations); those three names
   exactly, never a glob: ...
(excerpt ends :507; the guard paragraph continues to :517 — read)
```

Executed: `probe.sh` ran `git check-ref-format --branch` on 12 names and applied the key's substitution (`${b//\//..}`) to each accepted one. Accepted names (`feat/x`, `a/b/c`, `a./b`, `x/y-r1`, a 61-part name) all gave keys with no `/`; `a\b`, `a//b`, `/a`, `a/`, `a..b`, `a/.b` were refused. Since the substitution replaces every `/` (bash `${var//pattern/repl}` is global), no accepted branch can leave one. The 61-part name gave a 181-character key part, which is where the filename-length residue in Scope comes from.
Command: `timeout 120 bash .../final/submitted/probe.sh .../final/submitted/src`; cwd `.../final/submitted`; exit 0; 2026-12-15T23:29:28Z.

**Evidence:** `skills/code-review/SKILL.md:1299-1312`, `skills/code-review/SKILL.md:504-517`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claim 75: "Every loop name for the 11 kinds × 4 labels passes the real `ownfile`, and this branch's non-loop key is refused."

**Submitted by:** security-reviewer
**Location:** `test/skills/code-review-report-names.bats:138-153`, `scripts/lib/dev-cycle-read.sh:1049-1054`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 44 names (11 tree kinds × no label, r1, r2, r3) built with stem `2026-12-15-critic-report-names` and status `A`, against the real `ownfile`, and the same 44 under key `2026-12-15-_fix..critic-report-names`; does not establish acceptance under status `M`/`D` (refused by design, one case checked), for upper-case names, or that `ownfile` refuses a non-loop key of a branch whose name itself ends in `-<stem>` (it is a suffix match, as research doc :166 records).
**Legibility-target:** for-orchestrator-synthesis

The rule is a suffix match on an added file directly under `docs/reviews/`:

```
scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

Executed twice. (1) `timeout 300 bats test/skills/code-review-report-names.bats` in the copy: 8/8 ok, including test 7 ("every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not"); exit 0, 2026-12-15T23:29:11Z, cwd `.../final/submitted/src`. (2) An independent loop in `probe.sh` over the kinds read from the tree (11 found): "loop names passed=44 refused=0; non-loop refused=44 accepted=0". The non-loop name ends `-_fix..critic-report-names.md`, which is not `-2026-12-15-critic-report-names.md`, so the suffix test fails. Note the `r1`-`r3` labels apply only to fact-check replicates per the rule (`SKILL.md:1296`); the test's 44 is a superset of the names the rule produces, which only strengthens the claim.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `test/skills/code-review-report-names.bats:138-153`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/c75-bats.txt, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claim 76: "A build loop's rubric is now `code-review-rubric-<stem>.md`, so Step 1 and short-circuit step 6 can find it, and loop passes after the first run at `<sha>..HEAD` rather than the whole branch."

**Submitted by:** performance-reviewer
**Location:** `skills/code-review/SKILL.md:111-128`, `skills/code-review/SKILL.md:752-762`, `docs/working/research-2026-12-15-critic-report-names.md:26`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the skill text: the rubric name a stem-keyed review writes and the name Step 1 and step 6 look up now agree, and Step 1's partial-range condition; does not establish that agents derive the key the same way on every pass (prose, not code: research doc :176), nor partial scope when the stamp is not an ancestor (rebase), equals HEAD, or the rubric is closed (`Loop closed at`), which every later loop on the same brief starts from.
**Legibility-target:** for-orchestrator-synthesis

Step 1 now names the file by key:

```
skills/code-review/SKILL.md:111-114
**Loop-pass default range.** On a `--loop-pass` run with none of the flags above, review only
what changed since this loop's last review. The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`,
`<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file
named after its brief's stem; ...
```

and the writer uses the same name (`SKILL.md:1260`: "Save as `docs/reviews/code-review-rubric-<key>.md`"). Step 6 reads "the loop's rubric (identified as in [Step 1]...)" (`SKILL.md:753-754`). The mechanism and conclusion hold. The missing qualifiers are in the partial-range rule itself:

```
skills/code-review/SKILL.md:119-126
... If that
file exists, its stamp is an ancestor of HEAD (`git merge-base --is-ancestor <sha> HEAD`) and
differs from HEAD, the scope is `<sha>..HEAD`, ... If there
is no such file, or its stamp is missing, is not an ancestor (including a git error on the stamp),
or equals HEAD, use full-branch scope. If that file carries a `Loop closed at <sha>` line under
its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch
scope, ...
(excerpt ends :126; the paragraph continues to :135 — read)
```

So "passes after the first" run partial only within one loop and only while each pass's stamp stays an ancestor; because a stem key never changes (`SKILL.md:1304-1305`), a second loop on the same brief also opens with a full-branch pass. Precise version: "...and, within one loop, passes after the first run at `<sha>..HEAD` while the stamp is an ancestor of HEAD and the rubric is not closed."

**Evidence:** `skills/code-review/SKILL.md:111-135`, `skills/code-review/SKILL.md:753-762`, `skills/code-review/SKILL.md:1260`, `skills/code-review/SKILL.md:1299-1306`, `docs/working/research-2026-12-15-critic-report-names.md:26`, `docs/working/research-2026-12-15-critic-report-names.md:176`

---

## Claim 77: "The 'and the run has no `--pr`' condition keeps a `--pr` review of a brief's branch on its own `.pr<N>` key, so it never reads or rewrites the loop's rubric stamp."

**Submitted by:** performance-reviewer
**Location:** `skills/code-review/SKILL.md:1300-1301`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a `--pr` review keyed to a brief only through the brief's `Branch:` line, which the condition sends to `.pr<N>`; does not establish the other route, where the run's instructions name the brief, to which the `--pr` condition does not attach, so such a `--pr` run takes the stem key and writes the loop's rubric.
**Legibility-target:** for-orchestrator-synthesis

The condition is attached to the second alternative only:

```
skills/code-review/SKILL.md:1299-1301
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review and
  the run has no `--pr`), the key is `<stem>`, ...
(excerpt ends :1301; the bullet continues to :1306 — read)
```

On the `Branch:`-line route the claim holds: the run falls to the "Otherwise" bullet, which gives `.pr<N>` (`SKILL.md:1310-1311`). It also cannot read the stamp for its range, since `--pr` is one of "the flags above" that turn off the loop-pass default (`SKILL.md:105`, `:111`). But "never" overreaches: if the run's instructions name the brief, the parenthesis's first alternative applies whatever the flags, the key is the stem, and the pass rewrites that rubric's `Commit:` line ("Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed", `SKILL.md:130-131`). The commit that added the condition scopes it the same way ("a --pr review never keys on a brief through its Branch: line", 7a86f525 body), as does research doc :175 ("`--pr` never takes this route"). Precise version: "...keeps a `--pr` review that is not told to serve the brief on its own `.pr<N>` key."

**Evidence:** `skills/code-review/SKILL.md:103-111`, `skills/code-review/SKILL.md:128-131`, `skills/code-review/SKILL.md:1299-1312`, `docs/working/research-2026-12-15-critic-report-names.md:175`, commit 7a86f525

---

## Claim 78: "Build loops in flight at merge pay no transition cost, because loops already named their rubric after the brief stem; only non-loop review-fix loops already running on an old-shape rubric get one full-branch pass."

**Submitted by:** performance-reviewer
**Location:** `docs/working/research-2026-12-15-critic-report-names.md:17`
**Type:** Behavioral / Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the premise (how loops named their rubrics) for the open loop branches and the closed 2026-12-10..15 briefs in this repository as of 258c310c's refs; does not establish which skill copy a running loop loads (installed copy vs. branch), so whether a given in-flight loop meets the new rule before it ends is not shown.
**Legibility-target:** for-orchestrator-synthesis

The premise is refuted by the repository's own files. The research doc's row is one shape among several, not the loops' rule:

```
docs/working/research-2026-12-15-critic-report-names.md:17
| Build loops, rubric named after the brief stem, not the branch slug | `code-review-rubric-<STEM>.md` | `code-review-rubric-2026-12-15-health-check-getcwd-warning.md` (branch `test/health-check-getcwd-warning`) |
```

Executed (git commands run in the worktree, read-only, 2026-12-15 ~23:30Z): for each brief, its `Branch:` line and the rubrics on its branch. Open, unmerged loop branches with briefs still in `docs/working/briefs/`:

- `feat/override-log-prefilter` (stem `2026-12-14-override-log-prefilter`): `code-review-rubric-2026-12-14-feat-override-log-prefilter.md` and `code-review-rubric-2026-12-15-feat-override-log-prefilter.md` — branch slug; the newer one carries `Loop-pass short-circuit: used at 7f10210e` and `Fact-check runs: 1, 1, 3, 3, 3`.
- `feat/git-exec-state-answer-filter`: `code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md` (plus five older slug rubrics) — branch slug.
- `research/probe-rerun-2-1-348`: `code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md` — branch slug.
- `feat/no-workflow-baseline-arm`: `code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` — the stem; the only one of the four.

On main, of the 2026-12-10..15 briefs, only 4 have a `code-review-rubric-<stem>.md` (q429, edit-deny-untested-cases, fix-drift-unverified-claim-score, health-check-getcwd-warning); about 11 others (e.g. `...-2026-12-15-feat-answers-file-range-line.md`, `...-2026-12-15-feat-lite-review-pin-sonnet.md`, `...-2026-12-14-fix-bound-review-by-choice.md`) carry the branch slug.

Consequence for the slug-named loops: the old Step 1 found them (it looked for `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, diff of `SKILL.md` at old :111-113), so they ran partial passes; after merge Step 1 looks for `code-review-rubric-<stem>.md` (`SKILL.md:112-114`), finds none, and runs full-branch. The marker and `Fact-check runs:` carry-over is stated only "outside a build loop" (`SKILL.md:760-761`), so the override-log-prefilter loop's used short-circuit would not be seen, allowing a second one in that loop. The cost the claim assigns only to non-loop reviews therefore also falls on most in-flight build loops; the stem-named loops are the ones that *gain* (old Step 1 never found their rubric, per research doc :26). (paraphrased — no quote available because the counts come from `git ls-tree`/`git diff --name-only` listings over several branches, not a source snippet.)

Commands (cwd `/workspace/.worktrees/wt-2026-12-15-critic-report-names`, all exit 0): a loop over `git ls-tree --name-only -r main docs/working/briefs/` reading each brief's `Branch:` line and counting `code-review-rubric-<stem>.md` in `git ls-tree main docs/reviews/`; `git diff --name-only main...<branch> -- docs/reviews | grep rubric` per open branch; `git merge-base --is-ancestor <branch> main` (all four: not merged); `git show feat/override-log-prefilter:docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md | head -3`. Re-run under `timeout 30` per git call with output captured to `.../final/submitted/logs/c78-rubric-names.txt` (cwd the worktree, exit 0, 2026-12-15 ~23:31Z); refs are time-varying, so this is true as of the worktree's refs at that time.

**Evidence:** /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/c78-rubric-names.txt, `docs/working/research-2026-12-15-critic-report-names.md:17`, `docs/working/research-2026-12-15-critic-report-names.md:26`, `skills/code-review/SKILL.md:111-118`, `skills/code-review/SKILL.md:760-762`, branches `feat/override-log-prefilter`, `feat/git-exec-state-answer-filter`, `research/probe-rerun-2-1-348`, `feat/no-workflow-baseline-arm`

---

## Claim 79: "`rubric_lines` builds its candidates only from a merge's changed paths, so its cost does not grow with the files in `docs/reviews/`; `ownfile` runs no subprocess."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/rubric-check.sh:281-330`, `scripts/lib/dev-cycle-read.sh:1042-1054`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_lines` from signature to end (:281-361) and `fp_blob`, and `ownfile` on both of its branches; does not establish the cost of the callers' own path listing (build-loop.sh :1946/:1963, landings.sh :91), of `answers_index`/`check_answer` (which scale with question entries, not `docs/reviews/`), or that cost is flat in the number of rubrics a merge itself changes (it is linear in those).
**Legibility-target:** for-orchestrator-synthesis

Candidates come only from the PATHS array the caller passes:

```
scripts/lib/rubric-check.sh:287-298
  for i in "${!rl_ps[@]}"; do
    p="${rl_ps[$i]}"
    [[ "$p" == docs/* ]] || code=$((code + 1))
    [[ "${rl_ss[$i]}" == [AM] && "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue
    b="${p##*/}"
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      ...
    else files+=("$p"); fi
  done
(excerpt ends :298; the function continues to :361 — read)
```

The rest of the function reads each chosen file by path (`fp_blob "$sha" "$f"`, which runs `ls-tree "$1" -- "$2"` for that one path, `scripts/lib/landings.sh:30`) and runs `git rev-list ... -- "$f"` per file (`rubric-check.sh:353-354`); nothing lists `docs/reviews/`. `ownfile` (quoted under claim 75) is `[[ ]]` tests and parameter expansion only.

Executed: `probe.sh` sourced `dev-cycle-read.sh`, set `PATH=/nonexistent`, `hash -r`, and called `ownfile` on an own review name (exit 0) and on a working-doc path that misses (exit 1); both returned normally, so neither branch needs an external command. Command: `timeout 120 bash .../final/submitted/probe.sh .../final/submitted/src`; cwd `.../final/submitted`; exit 0; 2026-12-15T23:29:28Z.

**Evidence:** `scripts/lib/rubric-check.sh:233-361`, `scripts/lib/landings.sh:28-36`, `scripts/lib/dev-cycle-read.sh:1042-1054`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 78** (`docs/working/research-2026-12-15-critic-report-names.md:17`): most loops named their rubric after the branch slug (3 of 4 open loop branches, about 11 of 15 recent closed briefs), so those loops lose partial scope and the short-circuit marker after merge; the transition cost is not confined to non-loop reviews.

### Mostly Accurate
- **Claim 76** (`skills/code-review/SKILL.md:111-128`): add the qualifiers — partial scope only within one loop, while the stamp is an ancestor of HEAD and the rubric is not closed.
- **Claim 77** (`skills/code-review/SKILL.md:1300-1301`): the `--pr` condition guards only the `Branch:`-line route; a `--pr` run whose instructions name the brief still takes the stem key.

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`docs/working/research-2026-12-15-critic-report-names.md:82`): the DD record says hash candidate [5] "passes the hard lines"; as defined it fails B2 (`ownfile` suffix rule, the ground [4] is pruned on) and meets B1 only probabilistically. Reword the prune line and the matrix's "4/4 hard". (r2 only, Medium.)

### Stale
- **Claim 21** (`docs/working/research-2026-12-15-critic-report-names.md:102`): matrix row still labels [6] "stem or date.branch"; the key is `<date>-_<branch>`.
- **Claim 68** (commit 4fc5f9ac): states the non-loop key as `<date>.<branch …>`; superseded by 40b5fa1d (immutable; note only).

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-15-critic-report-names.md:38-44`): the file list omits seven recorded architecture-review eval outputs that name `docs/reviews/security-review-*.md` and `architecture-review.md`.
- **Claim 26** (`docs/working/research-2026-12-15-critic-report-names.md:158-159`): "checks that every tree entry has the shape" and "no date-only name remains" overstate the test; the "as implemented" list omits test 8 and the `code-review-format.bats:7` fix.
- **Claim 35** (`docs/working/research-2026-12-15-critic-report-names.md:175`): "today only" should be "until every brief dated on or before the merge day has closed"; open brief `2026-12-14-override-log-prefilter` exists.
- **Claim 36** (`docs/working/research-2026-12-15-critic-report-names.md:176`): a misspelled key also lifts the short-circuit's once-per-loop bound (`SKILL.md:757-758`), so "loses no recall" overstates.
- **Claim 42** (`skills/code-review/SKILL.md:1293-1295`): "the one statement of the rule": Step 1 (`:115-116`) restates the non-loop form and encoding, `rubric.md:11` gives an encoded example; drift fails no test.
- **Claim 44** (`skills/code-review/SKILL.md:1305-1306`): the "In a build loop" scope list omits the short-circuit's use at `:760`.
- **Claim 54** (`test/skills/code-review-factcheck-replication.bats:57-59`): the assertion greps the whole skill and passes on the guard's text when the tree drops r1. Pre-existing; report-names test 1 covers the tree.
- **Claim 59** (`test/skills/code-review-report-names.bats:45-57`): test 1's title says "every report", but it checks the required kinds only.
- **Claim 60** (`test/skills/code-review-report-names.bats:59-64`): test 2 catches placeholder forms and `-r` after `<key>` only; a concrete date-only example or a `<key>-final.md` tree entry passes.
- **Claim 61** (`test/skills/code-review-report-names.bats:66-84`): "stated once" counts one exact phrase; Step 1's reworded restatement passes, and so does a wrong one.
- **Claim 65** (`test/skills/code-review-report-names.bats:155-176`): "a change to either form" fails the test only when the example changes, not the form's prose.
- **Claim 69** (commit 4fc5f9ac): "Stage steps … cite it" was not yet true at that commit (rubric C9, acknowledged).
- **Claim 71** (commit 40b5fa1d): lists C7 as fixed, but the count stayed wrong until 7a86f525 (rubric A12).

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-15-critic-report-names.md:23`): "most of them a loop's own" needs per-file provenance not in the names (rubric C21).
- **Claim 20** (`docs/working/research-2026-12-15-critic-report-names.md:91`): case-only branch collisions need a case-insensitive volume and a packed-refs check.

## Escalations

- **E1 — no test pins Step 1's restated non-loop rubric form to Output Locations.** `skills/code-review/SKILL.md:115-116` (vs `:1307-1308`). Raised: r2 (Goal-Alignment Escalate; mutation M3 fails no test). Same observation recorded in claim prose by r1 (its Claim 24, mutation M2) and r3 (its Claim 24). Merged Claims 37, 42, 61. Addressee: orchestrator.
- **E2 — no test pins the `--pr` exclusion from the `Branch:` route.** `skills/code-review/SKILL.md:1300-1301`. Raised: r2 (Goal-Alignment Escalate; its Claim 65, mutation M15 fails no test). Same observation recorded by r3 (its Claim 33 scope: "the `--pr` exclusion on the `Branch:` route, which no test pins"). Merged Claim 72. Addressee: orchestrator.
- **E3 — brief status line not flipped on the branch.** `docs/working/briefs/2026-12-15-critic-report-names.md` (Status line; unchanged on the branch). The brief's acceptance line "in the change that merges this work, change this brief's status line from open to done" is a merge-time step not in the diff. Raised: r2 + r3 (Goal-Alignment Out of scope). Addressee: orchestrator.
- **E4 — case-insensitive host check needed.** `docs/working/research-2026-12-15-critic-report-names.md:91`. Verifying the case-only branch-collision claim needs a case-insensitive volume (macOS/Windows) creating `Feat/x` and `feat/x` as loose refs, with and without `git pack-refs`. Raised: r1 + r2 (claim prose, Claims 9/19). Merged Claim 20. Addressee: orchestrator.
- **E5 — "most of them a loop's own" needs provenance.** `docs/working/research-2026-12-15-critic-report-names.md:23`. Needs per-file attribution (each report's adding commit checked for a `Build-loop-gate:` trailer). Already Acknowledged on the rubric as C21. Raised: r2 + r3 (claim prose, Claims 6/5). Merged Claim 6. Addressee: orchestrator.
- **E6 — immutable commit message carries the superseded key form.** commit 4fc5f9ac (message body) vs `skills/code-review/SKILL.md:1307`. "Commit messages are immutable; the later commit records the change, so this needs only a note at merge." Raised: r2 (claim prose, its Claim 61). Merged Claim 68. Addressee: orchestrator.

Not routed (no critic named, no risk handed off): r1's Out of scope notes that `scripts/confine-tests.sh --probe` exits 3 in the sandbox (no confinement primitive), so r1's test runs were unconfined bats runs; r3's Out of scope notes that executed provenance lives in scratch, not `docs/reviews/execution-logs/`. No replicate named a critic as addressee.

## Verdict stability

- **Total clusters:** 73 (sub-claim rows, per decision 033).
- **Single-replicate clusters:** 8 (Claims 17, 27, 32, 34, 41, 52, 53, 56), agreement trivially true.
- **Multi-replicate clusters:** 65, of which **agreed: 57**, **disagreed: 8**.
- **Disagreed clusters:**
  - Claim 11 (research doc :38-44): r1=Mostly accurate · r2=Verified · r3=Verified
  - Claim 36 (research doc :176): r1=Verified · r2=Mostly accurate · r3=—
  - Claim 59 (report-names.bats :45-57, test 1): r1=Mostly accurate · r2=Verified · r3=Verified (compound)
  - Claim 60 (report-names.bats :59-64, test 2): r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
  - Claim 61 (report-names.bats :66-84, test 3): r1=Verified · r2=Mostly accurate · r3=Verified (compound)
  - Claim 65 (report-names.bats :155-176, test 8): r1=Mostly accurate · r2=Verified · r3=Verified
  - Claim 68 (commit 4fc5f9ac, key form): r1=Mostly accurate (compound) · r2=Stale · r3=Mostly accurate (compound)
  - Claim 71 (commit 40b5fa1d): r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- **Agreement rate:** 57/65 = 87.7% over multi-replicate clusters (65/73 = 89.0% counting single-replicate clusters as agreed). Below the ≥90% falsifier threshold for dropping to k=2. Every disagreement is one replicate calling Verified where another called a non-Verified verdict (or Stale vs Mostly accurate), i.e. the under-calling direction.
- Confidence-only differences (same verdict) not counted as disagreement: Claim 20 (Medium/Low), Claim 33 (Medium/High), Claim 44 (High/High/Medium), Claim 66 (High/High/Medium).
