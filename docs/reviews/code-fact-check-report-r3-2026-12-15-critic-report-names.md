Commit: 258c310c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (claude-workflows)
**Scope:** branch diff main...258c310c on fix/critic-report-names, excluding docs/reviews/ (research doc, skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/code-review-report-names.bats, test/skills/code-review-factcheck-replication.bats, test/skills/helpers.bash, two usage comments), plus the five branch commit messages
**Checked:** 2026-12-15
**Commit:** 258c310c
**Replication:** k=3 replicate
**Total claims checked:** 43
**Summary:** 35 verified, 6 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest logged classes are "a specific measured value quoted from a checked-in artifact set that does not contain it" (test tallies, corpus counts) and "a specific name asserted without running it". Every count and line number in the research doc was recomputed against `e832cdb4` (the merge base) and every name was run. No claim matches a logged pattern.

Execution artifacts (scratch, outside the repo, per the brief): directory `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r3-2026-12-15-critic-report-names/` (below `$S`). Files: `$S/bats-run.txt` (the two changed suites), `$S/critic-suites.txt` (the four critics' eval and format suites), `$S/probes.txt` (git ref-format, `ownfile`, the rubric regex, counts), `$S/reviews-e832.txt` (`git ls-tree --name-only e832cdb4 docs/reviews/`), `$S/mutations-summary.txt` plus `$S/mut-*.out` (mutation runs on copies of the tree, never the worktree), and `$S/mutate.sh` (the mutation runner).

---

## Claim 1: "`security-review-2026-12-15.md` (the file both `feat/no-workflow-baseline-arm` and main added on 2026-12-14)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both sides added that path, on 2026-12-14 in local time (-0800), and that a later merge resolved the add/add conflict. Does not establish which UTC day each add fell on.
**Legibility-target:** for-orchestrator-synthesis

`git log --all --diff-filter=A` shows the branch's add as `009ad1323 2026-12-14 17:45:34 -0800`. Main's first-parent add is `ba636a44 2026-12-14 23:26:54 -0800 Merge branch 'research/permission-premises-retest'`. The resolving merge `ddddc68f` lists `docs/reviews/security-review-2026-12-15.md` among "Six conflicts, all review reports that this branch and reviews merged to main ... had both written under the same fixed names". The refused commit `f594e368` is dated `2026-12-14 17:24:04 -0800`.

**Evidence:** `git log --all --format='%h %ad %s' --diff-filter=A -- docs/reviews/security-review-2026-12-15.md`, `git show ddddc68f`, `git show -s f594e368`

---

## Claim 2: The name-shape table's examples exist on main (e832cdb4), and `ownfile` "passes `security-review-final-2026-12-15-health-check-getcwd-warning.md`; refuses `…-lite-review-pin-sonnet-p1.md`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:13-21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each of the seven named example files is in `git ls-tree e832cdb4 docs/reviews/`, the `iter2`/`q092b` ad-hoc examples, both briefs' `Branch:` and `Policy:` lines, and `ownfile`'s verdict on the two cited names. Does not establish the "many orders" characterisation of the shapes that go unnamed.
**Legibility-target:** for-orchestrator-synthesis

All seven examples print `yes` against `$S/reviews-e832.txt`. Five `*-iter2.md` files and two `security-review-q092b-*.md` files are present. The health-check brief's `Branch: test/health-check-getcwd-warning` and lite-review's `Branch: feat/lite-review-pin-sonnet` / `Policy: review` were read with `git grep -h '^Branch:\|^Policy:' e832cdb4 -- docs/working/briefs/...`. `ownfile` was run on the two cited names:

```
rc=0 security-review-final-2026-12-15-health-check-getcwd-warning.md stem=2026-12-15-health-check-getcwd-warning
rc=1 security-review-2026-12-15-lite-review-pin-sonnet-p1.md stem=2026-12-15-lite-review-pin-sonnet
```

Command: `bash -c 'source "$1" && ownfile "$2" "$3" A' _ scripts/lib/dev-cycle-read.sh docs/reviews/<name> <stem>`. cwd: the worktree. Exit codes as shown. Run at 2026-12-15T21:11:34Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `$S/reviews-e832.txt`, `$S/probes.txt` (section P2)

---

## Claim 3: "`security-reviewer-review-2026-…-build-loop-u0a.md` (12 for u0a-u0c, 4 to 24 for later units)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files whose kind is a skill name (`security-reviewer`, `performance-reviewer`, `api-consistency-reviewer`, `architecture-review`, each followed by `-review-`) with a `build-loop-uX` suffix, on e832cdb4. Does not establish counts that also include `test-strategy-review` files, which run up to 29 for u2a3b.
**Legibility-target:** for-orchestrator-synthesis

`$S/probes.txt` P4 gives `u0a.md=12 u0b.md=12 u0c.md=12`. Later units range from `u1a.md=4` to `u2a3b.md=24`, with u1c=11, u1d=10, u2a3=20 and the rest at 4 to 12. Command: `grep -E -- '^((security|performance|api-consistency)-reviewer|architecture-review)-review-.*build-loop-u[0-9a-z]+\.md$' $S/reviews-e832.txt | grep -oE 'u[0-9a-z]+\.md' | sort | uniq -c`. cwd `$S`. Exit 0. Run at 2026-12-15T21:11:34Z.

**Evidence:** `$S/probes.txt` (P4), `$S/reviews-e832.txt`

---

## Claim 4: "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at e832cdb4 over the eight critic kinds, in both the tree spelling and the skill-name spelling. Does not establish the count on today's main, which has moved since.
**Legibility-target:** for-orchestrator-synthesis

`date-only critic reports: 36` (`$S/probes.txt` P4). Command: `grep -cE '^(security|performance|api-consistency|architecture|test-strategy|tech-debt-triage|dependency-upgrade|ui-visual)(-reviewer)?-review-[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$' $S/reviews-e832.txt`. cwd `$S`. Exit 0. Run at 2026-12-15T21:11:34Z. The same 36 come out without the `(-reviewer)?` arm.

**Evidence:** `$S/probes.txt` (P4)

---

## Claim 5: "the rest carry a slug, a pass label or both, in many orders (the rows above), most of them a loop's own"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the shapes in claims 2-4. Does not establish the "most of them a loop's own" proportion.
**Legibility-target:** for-orchestrator-synthesis

Whether a report was written by a build loop or by a person cannot be read from its name (paraphrased — no quote available because the claim is about provenance that no file records per report). It would need each file's adding commit checked for a `Build-loop-gate:` trailer. Pass 2 recorded this as C21, Acknowledged.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (row C21)

---

## Claim 6: "`--` as a separator (suggested in the fact-check research doc): git allows `--` in a branch name (`feat--x`)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's acceptance of `feat--x` and the reference to the earlier research doc. Does not establish behaviour on git versions other than the sandbox's.
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format --branch feat--x` exits `rc=0` (`$S/probes.txt` P1, cwd `$S/gitprobe` (a scratch `git init`, since removed), 2026-12-15T21:11:34Z). `docs/working/research-2026-12-15-fact-check-report-names.md:167` at e832cdb4 reads "no slug can produce (for example `--`) would close both."

**Evidence:** `$S/probes.txt` (P1), `docs/working/research-2026-12-15-fact-check-report-names.md:167`

---

## Claim 7: The inventory of files that name report paths, with its line numbers (SKILL.md :917, :1014, :1276-1283; security-reviewer :578; architecture-review :195,209,235,489; performance-reviewer :316; api-consistency-reviewer :387; ui-visual-review :340; orchestrated-review.md :66; rubric.md :9-10,246,320; replication.bats :52-81; *-format.bats :7; helpers.bash :94; questions-doc.bats :447; live-verify-gate.bats :501; dependency-upgrade :60)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:38-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cited line on e832cdb4 (the stated base) and the first grep's output. Does not establish that the second, wider grep finds nothing beyond the listed files.
**Legibility-target:** for-orchestrator-synthesis

The first grep, re-run with `git grep -nE 'review-<date>|review-\{date\}' e832cdb4 -- skills workflows scripts test`, returns exactly `skills/code-review/SKILL.md:917`, `:1014`, `:1276`-`:1283` and `skills/security-reviewer/SKILL.md:578` ("save your critique as `docs/reviews/security-review-{date}.md`"). Each other cited line holds what the doc says. Examples: `skills/architecture-review/SKILL.md:209` "ls docs/reviews/security-review-*.md", `:489` "`docs/reviews/architecture-review.md`", `skills/performance-reviewer/SKILL.md:316` "`docs/reviews/performance-review.md`", `patterns/orchestrated-review.md:66` "docs/reviews/security-review.md", `skills/dependency-upgrade/SKILL.md:60` "`docs/reviews/{branch}/evidence/{n}-{cmd-slug}.txt`", `test/questions-doc.bats:447` "docs/reviews/security-review-2026-09-21-answers.md", `test/hooks/live-verify-gate.bats:501` "docs/reviews/security-review-2026-10-14-q089b.md". Line 7 of `code-fact-check-format.bats` and `code-review-format.bats` holds a `REPORT_PATH=docs/reviews/...` usage line.

**Evidence:** `git show e832cdb4:<each path>` at the cited lines

---

## Claim 8: "Failure-pattern grep: FP-064, FP-083, FP-088 … FP-064 …: the fix was dated per-review names"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:48-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated grep's hits on e832cdb4 and the FP entries' refs. Does not establish that no other FP entry is related under other keywords.
**Legibility-target:** for-orchestrator-synthesis

Re-running the grep gives three lines: `FP-064 ... symptom:rubric-overwritten-each-run-destroys-prior-findings ... ref:5aed5d6`, `FP-083 ... symptom:stale-replicate-matched-by-bare-glob ... ref:7fdf28a` and `FP-088 ... symptom:unanimity-overstated-across-families-and-replicates`. The commit `5aed5d613` is "fix(code-review): date-stamp the rubric instead of overwriting it". The doc says `docs/failure-patterns.md` is outside the brief's Paths, which is true of the brief's `Paths:` line (main's brief, line 40).

**Evidence:** `docs/failure-patterns.md:206,225,230` (e832cdb4), `git show -s 5aed5d6`

---

## Claim 9: "Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing). One edit to any of those SKILL.md files fails that skill's eval and format suites."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:56`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report counts, the stamp mechanism (`report_stamp` hashes `skills/<skill>/`), the 106-test run at 258c310c, and a one-line edit to `skills/security-reviewer/SKILL.md` failing its format suite. Does not establish the failure for the other three skills, which were read but not mutated. The 106 includes 3 skips, which bats prints as `ok`.
**Legibility-target:** for-orchestrator-synthesis

`$S/probes.txt` P4: `security-reviewer=8 architecture-review=7 performance-reviewer=7 api-consistency-reviewer=8` `.report.md` files. `test/skills/runner-contract.bash:223-226`:

```bash
report_stamp() {
  local sk="$1" skill="$2" fixture="$3"
  printf '%s\n' "$REPORT_STAMP_FORMAT"
  printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"
```
(excerpt ends :226; enclosing report_stamp() continues to :230 — read)

`resolve_skill_report` calls `check_report_stamp ... || return 1` (`test/skills/helpers.bash:51`). Two runs back this:

- Command `timeout 500 bats test/skills/{security-reviewer,architecture-review,performance-reviewer,api-consistency-reviewer}-{eval,format}.bats`, cwd the worktree, 2026-12-15T21:08:49Z, exit 0. Output: `1..106`, 106 `ok`, 0 `not ok`, 3 `# skip`.
- Mutation m19 appended one comment line to a copy's `skills/security-reviewer/SKILL.md`. In that copy, `security-reviewer-format.bats` failed all 18 tests at `resolve_skill_report` (`helpers.bash`, line 51).

**Evidence:** `test/skills/runner-contract.bash:223-230`, `test/skills/helpers.bash:30-56`, `$S/critic-suites.txt`, `$S/mut-m19-critic-skill-edit.out`, `$S/mutations-summary.txt`

---

## Claim 10: "Prior pruning grep: no matches found for `branch.slug|report name|per-review name|separator` in `docs/decisions/` (only decision 018's unrelated shell separators)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a case-insensitive `git grep` over `docs/decisions/` at e832cdb4. Does not establish decision-log rows outside `docs/decisions/`.
**Legibility-target:** for-orchestrator-synthesis

`git grep -il -E 'branch.slug|report name|per-review name|separator' e832cdb4 -- docs/decisions/` returns only `docs/decisions/018-argv-exec-over-shell-string-interpolation.md`.

**Evidence:** `docs/decisions/018-argv-exec-over-shell-string-interpolation.md` (e832cdb4)

---

## Claim 11: "[4] fails B1 for suffixes (`fix/foo-r1` merged against `fix/foo` replicate 1 only moves to `fix..foo-r1`, which still collides) … [7] fails B2 (`ownfile` refuses any path below `docs/reviews/<dir>/`)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the collision under labels-after-slug and `ownfile`'s subdirectory refusal. Does not establish the other pruning verdicts ([1]-[3], [5]), which follow from the same encodings and were not traced separately.
**Legibility-target:** for-orchestrator-synthesis

With `-r<N>` after the key, `fix/foo-r1`'s merged report and `fix/foo`'s replicate 1 both spell `...-<date>-fix..foo-r1.md` (paraphrased — no quote available because the colliding names are derived by hand from the candidate's description, not found in a file). `ownfile`'s review arm requires `"$b" != */*` (`scripts/lib/dev-cycle-read.sh:1053`), with `b="${1#docs/reviews/}"` (`:1050`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`

---

## Claim 12: "Why [6] cannot collide": prefix-free kinds; "every key starts with a four-digit year, which no label does"; a stem continues "with a lowercase letter, digit or hyphen … and any other key with `_`, which no stem holds"; "git refuses `..` anywhere … and a `.` at the start of any part … a run of two dots is a `/` and a run of three is `./`. An encoded branch never starts with `.` … `pr<N>` is not hex"; "Upper case and characters outside the gate's set are kept as they are"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:85-91`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's ref rules for the dot sequences used (run in the sandbox's git), the brief-stem grammar (dev-cycle skill and the gate's `isbrief`), and the eleven tree kinds being prefix-free. Does not establish the case-insensitive-filesystem remark, which is a host property.
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format --branch` (`$S/probes.txt` P1, 2026-12-15T21:11:34Z, cwd `$S/gitprobe`) accepts `a./b`, `a.-b`, `a/b.c` and `fix/foo-r1` (rc=0). It refuses `a/.b`, `a..b`, `.a`, `a.` and `a/b.` (rc=128). So a part other than the last may end in `.` and none may start with one, which gives `...` = `./` and no run of four. The stem grammar is at `skills/dev-cycle/SKILL.md:1079-1080`, "write `docs/working/briefs/YYYY-MM-DD-<slug>.md`, where the slug is lowercase letters, digits and hyphens only (a file name no brief has used before, in `briefs/` or `briefs/closed/`", and the gate enforces it with `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` (`scripts/lib/dev-cycle-read.sh:225`). The kinds are the tree's eleven (`skills/code-review/SKILL.md:1274-1287`), and no kind is a prefix of another (paraphrased — no quote available because this is a pairwise comparison of the eleven tree entries). Test 6's 572 generated names have no duplicates (claim 34).

**Evidence:** `$S/probes.txt` (P1), `skills/dev-cycle/SKILL.md:1079-1083`, `scripts/lib/dev-cycle-read.sh:225-226`, `skills/code-review/SKILL.md:1274-1287`

---

## Claim 13: DD scoring table row "6 ★ stem or date.branch"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:102`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the label in the two-row scoring table. Does not reach the recommendation box (`:107`, "<date>-_<branch with / as ..>"), the candidate text (`:73`) or the decision, which all name the final form.
**Legibility-target:** for-author

The table labels [6] "stem or date.branch", which is the pass-1 shape `<date>.<branch>`. Line 73 of the same doc says that form was replaced: "As first written the non-loop key was `<date>.<branch>`; review pass 1 (architecture A1) showed the gate's rubric reader groups dated rubrics by a `-` after the date, so the marker moved to `-_`." The pass-1 shape does not match the gate's pattern (`$S/probes.txt` P3: `nomatch code-review-rubric-2026-12-15.feat..x.md`). The precise label is "stem or date-_branch".

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:73,102,107`, `$S/probes.txt` (P3)

---

## Claim 14: "`--loop-pass` carries no count" and "pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:133-135`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag's definition, pr-prep's rule and this loop's commits. Does not establish that every build loop commits each pass.
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:246` reads "`--loop-pass` — mark this run as a **non-final pass of a review-fix loop**", with no argument. `workflows/pr-prep.md:25` reads "**Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging". This loop's pass-1 reports are in `435b9d65` (6 files), its pass-2 reports in `7a86f525` and its pass-2 rubric in `258c310c` (`git show --stat`).

**Evidence:** `skills/code-review/SKILL.md:246-251`, `workflows/pr-prep.md:25`, `git show --stat 435b9d65 7a86f525 258c310c`

---

## Claim 15: "An edit would also stale 30 recorded eval reports … architecture-review's `security-review-*.md` glob still matches the new names."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 8+7+7+8 = 30 and the glob matching both key forms. Does not establish which file that skill picks as "most recent" among several (pass-1 C15, already so on main).
**Legibility-target:** for-orchestrator-synthesis

The counts are in claim 9. `skills/architecture-review/SKILL.md:209` runs `ls docs/reviews/security-review-*.md`. That glob matches `security-review-2026-12-15-critic-report-names.md` and `security-review-2026-12-15-_feat..x.md` (paraphrased — no quote available because glob matching of names the rule generates is not in a file).

**Evidence:** `skills/architecture-review/SKILL.md:195-235`, `$S/probes.txt` (P4)

---

## Claim 16: Plan (as implemented), tests: "Add `test/skills/code-review-report-names.bats`. It checks that every tree entry has the shape, that no date-only or branch-slug name remains, that the rule is stated once and cited, that step 6 names the kind, and that names built by the rule stay distinct … and pass the real `ownfile`." / "Fix the usage comments in `code-fact-check-format.bats` and `helpers.bash`."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:158-159`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against the diff. Does not establish anything about plan step 4's runs.
**Legibility-target:** for-author

Every listed item is in the diff, but the "as implemented" list leaves out two shipped changes. The first is test 8, "every key form keeps the gate's dated-rubric pattern" (`test/skills/code-review-report-names.bats:162`), which the doc's own "For the dev cycle" section cites (`:165`). The second is the usage-comment fix in `test/skills/code-review-format.bats:7` (`git diff --stat main...HEAD` lists `test/skills/code-review-format.bats | 2 +-`). The precise version adds both.

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:154-160`, `test/skills/code-review-report-names.bats:162`, `test/skills/code-review-format.bats:7`

---

## Claim 17: "Gate's `ownfile` rule: no change needed. Every loop name under the new rule ends `-<stem>.md`" and "`ownfile` is a suffix match …: a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:164,166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` with status `A` on loop names and on both non-loop examples. Does not establish behaviour for a modified (`M`) review, which `ownfile` never counts as own. A later loop editing a review file already on main would be refused, as the doc's `:169` note says for the cross-checkout case.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1053`:

```bash
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
```

`$S/probes.txt` P2 (2026-12-15T21:11:34Z, cwd the worktree): `rc=0 security-review-2026-12-15-_x-2026-12-15-critic-report-names.md` (branch `x-<stem>`, accepted, as the note says) and `rc=1 security-review-2026-12-15-_fix..critic-report-names.md`. Test 7 runs every loop name through the real function (claim 35).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `$S/probes.txt` (P2)

---

## Claim 18: "Gate's rubric reader (`rubric_lines` …): no change needed. It groups canonical names `code-review-rubric-DATE-SLUG.md` and reads only the newest per slug, for the merge gate and for `scripts/lib/landings.sh` … Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG" and "The gate groups stems by slug: `2026-12-14-foo` and `2026-12-15-foo` … one slug to `rubric_lines`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:165,167`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and grouping logic, its two callers and the two cited comment lines. Does not establish the full output of `rubric_lines` on a real merge.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/rubric-check.sh:291-296`:

```bash
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
    else files+=("$p"); fi
```

Callers: `scripts/build-loop.sh:1946,1963` and `scripts/lib/landings.sh:91` (`l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")"`). `rubric-check.sh:242` reads "(code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read". `build-loop.sh:530` reads "ends .md (of code-review-rubric-DATE-SLUG.md names, only". `$S/probes.txt` P3: `2026-12-14-foo` and `2026-12-15-foo` both give `group=foo`, and the two new key forms match with `date=2026-12-15`.

**Evidence:** `scripts/lib/rubric-check.sh:233-296`, `scripts/lib/landings.sh:91`, `scripts/build-loop.sh:530`, `$S/probes.txt` (P3)

---

## Claim 19: "The gate libs' headers (`scripts/lib/dev-cycle-read.sh:13-14`, and `scripts/lib/rubric-check.sh`) do not list `test/skills/code-review-report-names.bats`" and "`workflows/review-fix-loop.md:49`: its Carried-forward trigger ('a new dated rubric file')"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:168,170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines and the absence of the test's name under `scripts/`. Does not establish the "nothing is lost" judgment.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:13-14` reads "A change here must pass test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats)". `grep -rn code-review-report-names scripts/` returns nothing. `workflows/review-fix-loop.md:49` reads "When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, the new rubric opens with one [Carried forward table]".

**Evidence:** `scripts/lib/dev-cycle-read.sh:13-14`, `workflows/review-fix-loop.md:49`

---

## Claim 20: Step 1: "The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per Output Locations: in a build loop, the one file named after its brief's stem; otherwise … exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)"

**Location:** `skills/code-review/SKILL.md:111-117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations' two key forms, and the detached-HEAD and `--pr` cases. Does not establish that an agent derives the key correctly from prose (research doc's performance F1 note).
**Legibility-target:** for-orchestrator-synthesis

Both forms match Output Locations (`:1299-1312`). A `--pr` run carries a flag, so the loop-pass range does not apply ("On a `--loop-pass` run with none of the flags above", `:111`). For detached HEAD, Step 1 keeps "require an explicit `--range` or `--full`" (`:126-127`), which does not conflict with Output Locations' `.<short HEAD SHA>` key (that key is used to name files, not to look up a range). Mutation m11 swaps `<key>` out of this paragraph, and test 3 then fails (`$S/mutations-summary.txt`).

**Evidence:** `skills/code-review/SKILL.md:111-130`, `skills/code-review/SKILL.md:1299-1312`

---

## Claim 21: Each stage step "named per [Output Locations](#output-locations)": Stage 1 k=1 report, replicate path, stale-replicate guard, merge, Stage 2.5 steps 3 and 4, Deliverable 2

**Location:** `skills/code-review/SKILL.md:454,498-499,505-507,556,1063,1068,1259`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each of these steps names its file as `<kind>[-r<N>]-<key>.md` in the tree's spelling and links `#output-locations`, and that the anchor exists (`## Output Locations`, `:1268`). Does not cover the end-of-skill reminder (`:1374`) or the goal-preamble example (`:1018`), which use `<key>` without a link and agree with the rule.
**Legibility-target:** for-orchestrator-synthesis

For example, `:505-507` reads "`docs/reviews/code-fact-check-report-r1-<key>.md`, `-r2-<key>.md` or `-r3-<key>.md` (named per [Output Locations](#output-locations); those three names exactly, never a glob", and `:1063` reads "`docs/reviews/code-fact-check-submitted-claims-<key>.md` (named per [Output Locations](#output-locations))". All seven sites appear in `grep -n '<key>' skills/code-review/SKILL.md` with the link.

**Evidence:** `skills/code-review/SKILL.md:454,498-507,556,1063,1068,1259,1268`

---

## Claim 22: Short-circuit step 6: "When the loop's rubric is a new day's file (outside a build loop), the pass that creates it copies any marker line … from the previous dated file"

**Location:** `skills/code-review/SKILL.md:760-762`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations (a build loop's key never changes, so it never has a new day's file) and with rubric.md `:17-19`. Does not establish the marker mechanics themselves, which this branch did not change.
**Legibility-target:** for-orchestrator-synthesis

The step identifies the rubric "as in [Step 1](#step-1-determine-scope)'s loop-pass default range" (`:753-754`), so it inherits claim 20's lookup. Output Locations says "the key stays the same for the loop's whole life, across days and dispatches" (`:1303-1305`), which matches the "(outside a build loop)" qualifier.

**Evidence:** `skills/code-review/SKILL.md:753-762`, `skills/code-review/SKILL.md:1303-1305`

---

## Claim 23: Stage 2 step 6: "save its critique as `docs/reviews/<kind>-<key>.md`, its kind as the Output Locations tree lists it (`security-review`, never `security-reviewer-review`)"

**Location:** `skills/code-review/SKILL.md:919-921`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the tree lists `security-review-<key>.md` (`:1280`) and that the instruction agrees with it. Does not establish what kind names the contextual critics' dispatches use beyond the tree.
**Legibility-target:** for-orchestrator-synthesis

The tree's critic entries (`:1280-1287`) all have the `<kind>-<key>.md` shape. Test 4 pins the phrase (mutation m5 fails it, `$S/mutations-summary.txt`).

**Evidence:** `skills/code-review/SKILL.md:919-921,1280-1287`

---

## Claim 24: "This is the one statement of the rule; Step 1, the stage steps and references/rubric.md use it by its `<key>`."

**Location:** `skills/code-review/SKILL.md:1293-1295`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every place in `skills/code-review/` that spells out a key form. Does not establish any disagreement: every restatement found agrees with Output Locations.
**Legibility-target:** for-author

The stage steps use `<key>` only (claim 21). Two places still spell out part of the rule instead of using `<key>`:
- Step 1 restates the non-loop rubric shape and its encoding: "exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)" (`skills/code-review/SKILL.md:115-116`).
- `references/rubric.md:11` gives an encoded worked example: "`code-review-rubric-2026-07-29-_feat..auth-tokens.md` for branch `feat/auth-tokens`".

A change to the encoding has to edit both. Test 3 counts only the exact phrase "with each `/` written as `..`", so it would not flag either (mutation m4 shows it catches that phrase only). Precise version: "the one full statement of the rule; Step 1 repeats the non-loop rubric's form, and rubric.md gives an encoded example." This is the same class as override-log row `fix/fact-check-report-names` (2026-12-14), but milder: these are consistent partial restatements, not stage steps that restate the names.

**Evidence:** `skills/code-review/SKILL.md:115-116,1293-1295`, `skills/code-review/references/rubric.md:9-12`, `test/skills/code-review-report-names.bats:66-70`

---

## Claim 25: "For a build-loop brief: when the review serves a brief … (the run's instructions name it, or its `Branch:` line names the branch under review and the run has no `--pr`), the key is `<stem>` … Every name then ends in `-<stem>.md`, which is what the build-loop gate counts as the loop's own review file (`ownfile` in `scripts/lib/dev-cycle-read.sh`)"

**Location:** `skills/code-review/SKILL.md:1299-1304`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` accepting every kind × label name built from a stem when the file is added (`A`), and that the `Branch:` route excludes `--pr`. Does not establish acceptance of a modified review (never own, `dev-cycle-read.sh:1053`), or how an agent recognises a brief from its instructions.
**Legibility-target:** for-orchestrator-synthesis

Test 7 runs `ownfile` on every tree kind with labels '', r1, r2 and r3 for stem `2026-12-15-critic-report-names`. It passes in `$S/bats-run.txt` (`ok 7`; command `timeout 300 bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`, cwd the worktree, 2026-12-15T21:04:32Z, exit 0). It fails when `ownfile`'s suffix arm is narrowed (m9) or made to accept everything (m10).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `test/skills/code-review-report-names.bats:138-153`, `$S/bats-run.txt`, `$S/mut-m9-ownfile-exact.out`, `$S/mut-m10-ownfile-any.out`

---

## Claim 26: "'In a build loop', here, in Step 1 and in `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it."

**Location:** `skills/code-review/SKILL.md:1305-1306`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the uses of "build loop" in this keyed sense in `skills/code-review/`. Does not establish that a reader would misapply the generic sense at `:185` and `:691`, which is unchanged text about headless runs.
**Legibility-target:** for-author

The scope list leaves out one use in the keyed sense. The first-red short-circuit, which is neither Step 1 nor rubric.md, says "When the loop's rubric is a new day's file (outside a build loop)" (`skills/code-review/SKILL.md:760`). That use only works under this definition. Precise version: "here, in Step 1, in the short-circuit's once-per-loop step and in `references/rubric.md`".

**Evidence:** `skills/code-review/SKILL.md:185,691,760,1305-1306`

---

## Claim 27: Non-loop key `<date>-_<branch>` with worked examples, and "Two different reviews never share a name … The kinds are fixed and none is another's prefix, and every key starts with a date, which no label does … no stem key has the `_`. git refuses `..` in a branch name and a `.` at the start of any of its parts, so writing `/` as `..` keeps `feat/x` apart from `feat-x`, and the `.pr<N>` and detached forms are no branch's."

**Location:** `skills/code-review/SKILL.md:1307-1321`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers distinctness across kinds × labels × the tested branches, the brief pairs, `--pr`, detached and a stem key. Covers the git ref rules (claim 12) and the worked examples matching the test's copy of the rule. Does not establish behaviour for branch names with characters outside the gate's set. Those are not loop keys, so the gate never takes them as own.
**Legibility-target:** for-orchestrator-synthesis

Test 6 builds 11 kinds × 4 labels × 13 keys = 572 names with no duplicate. Test 5 holds the test's `branch_key` to the skill's examples: changing an example fails it (m6), and changing the test's copy of the rule to `/` as `-` fails tests 5 and 6 (m20). Both pass at 258c310c (`$S/bats-run.txt`, exit 0, 2026-12-15T21:04:32Z, cwd the worktree). The git half is in `$S/probes.txt` P1.

**Evidence:** `test/skills/code-review-report-names.bats:36-38,97-133`, `$S/bats-run.txt`, `$S/probes.txt` (P1), `$S/mut-m6-example.out`, `$S/mut-m20-branchkey-slug.out`

---

## Claim 28: "Both key kinds keep the `-` after the date that the gate's rubric reader (`rubric_lines` in `scripts/lib/rubric-check.sh`) groups dated rubrics by."

**Location:** `skills/code-review/SKILL.md:1321-1323`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `rubric-check.sh:291` against a stem key, `<date>-_feat..x`, `<date>-_main`, `.pr42` and `.a1b2c3d`. Does not establish grouping between a loop and a non-loop rubric. They land in different groups (`critic-report-names` vs `_<branch>`), as intended.
**Legibility-target:** for-orchestrator-synthesis

Test 8 (`ok 8` in `$S/bats-run.txt`) asserts the match and `BASH_REMATCH[1] = 2026-12-15` for each form. `$S/probes.txt` P3 shows `match code-review-rubric-2026-12-15-_feat..x.md date=2026-12-15 group=_feat..x`.

**Evidence:** `scripts/lib/rubric-check.sh:291`, `test/skills/code-review-report-names.bats:162-176`, `$S/probes.txt` (P3)

---

## Claim 29: rubric.md: "Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per SKILL.md's Output Locations (e.g. `code-review-rubric-2026-07-29-_feat..auth-tokens.md` … or `code-review-rubric-2026-12-15-critic-report-names.md` in the build loop for that brief)"; "A new file is created only when the key changes (outside a build loop, a new date or branch; a build loop's key never changes)"; "Every other report this skill produces is named per review the same way"; the replicate cross-check path `code-fact-check-report-r<N>-<key>.md`

**Location:** `skills/code-review/references/rubric.md:9-19,55-59,320-322`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of each sentence with SKILL.md's Output Locations and its tree. Does not establish the `--pr`/detached key changes, which "a new date or branch" summarises loosely (`.pr<N>` stands in for the branch). `override-log.md` is not a report, so it does not count against "every other report".
**Legibility-target:** for-orchestrator-synthesis

The examples encode `feat/auth-tokens` as `_feat..auth-tokens` and use this brief's stem, both per `SKILL.md:1299-1312`. The replicate path at `:320` matches the tree (`SKILL.md:1276-1278`) and links `../SKILL.md#output-locations`. Removing that link fails test 3 (m13).

**Evidence:** `skills/code-review/references/rubric.md:9-19,55-59,320-322`, `skills/code-review/SKILL.md:1274-1287`

---

## Claim 30: "The Output Locations tree must list the replicate files so they persist for audit." with `echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-report-r1-<key>.md' || fail "Output Locations does not list the replicate reports"`

**Location:** `test/skills/code-review-factcheck-replication.bats:57-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one assertion's failing power. Does not reach the new suite's test 1, which does pin the tree.
**Legibility-target:** for-author

The assertion greps the whole skill, not the tree. The stale-replicate guard also holds the string "`docs/reviews/code-fact-check-report-r1-<key>.md`" (`skills/code-review/SKILL.md:505`), so when the tree's r1 line was renamed in a copy (m17), the suite stayed green: 19 ok, 0 failing (`$S/mut-m17-tree-r1.out`; runner `$S/mutate.sh`, started 2026-12-15T21:06:43Z, exit 0). The same mutation fails `code-review-report-names.bats` test 1 (m17b), which reads only `output_locations`. The gap predates the branch: on main the guard also held `<date>-<branch-slug>-r1.md`. The branch only re-pinned the string. Precise version: either scope the grep to the Output Locations section, or note that test 1 of `code-review-report-names.bats` carries this property.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-60`, `skills/code-review/SKILL.md:505,1276`, `$S/mut-m17-tree-r1.out`, `$S/mut-m17b-tree-r1.out`

---

## Claim 31: "every fact-check report name carries the review's key, as the rubric's does … the key rule itself is pinned in code-review-report-names.bats" and "The stale-replicate guard deletes what it names; a glob over the replicate label (report-r*) would also match every other review's replicates." with `grep -rnE -- 'report-r(\*|\[|\?)'`

**Location:** `test/skills/code-review-factcheck-replication.bats:62-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the open-glob check and the submitted-claims name check (mutations m14 and m16 each fail test 4), and the pointer to the other suite. Does not establish detection of brace or other glob forms.
**Legibility-target:** for-orchestrator-synthesis

m14 rewrote the guard to `code-fact-check-report-r*-<key>.md` and m16 renamed the submitted-claims report to the fixed name. Each fails only `not ok 4 no fact-check report is saved under a fixed, per-repo name` (`$S/mut-m14-glob.out`, `$S/mut-m16-submitted.out`). The baseline copy, with workflows/ and patterns/ present, was 19/19 ok.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:62-79`, `$S/mutations-summary.txt`

---

## Claim 32: Suite header: "every report but the override log is <kind>[-r<N>]-<key>.md, the key is a build loop's brief stem or <date>-_<branch with / as ..>, and the rule is stated once, in SKILL.md's Output Locations. Date-only critic names let two branches add the same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged report with fix/foo's first replicate."

**Location:** `test/skills/code-review-report-names.bats:3-9`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule summary against SKILL.md, and the historical collisions against claims 1 and 11 and main's old rubric/fact-check rule (`/` as `-`, `-r<N>` after the slug). Does not establish the "stated once" property beyond the phrase test 3 counts (see claim 24).
**Legibility-target:** for-orchestrator-synthesis

Main's text was "the branch name with `/` replaced by `-`" (`references/rubric.md:9-10` at e832cdb4) and "`code-fact-check-report-<date>-<branch-slug>-r1.md`" (SKILL.md tree at e832cdb4). Under those rules both stated collisions follow (paraphrased — no quote available because the collision comes from applying the old rule to the two branch pairs).

**Evidence:** `test/skills/code-review-report-names.bats:3-9`, `skills/code-review/references/rubric.md:9-10` (e832cdb4)

---

## Claim 33: Tests 1-4 check what their titles say: the tree names every report `<kind>[-r<N>]-<key>.md`; no date-only, branch-slug or suffix-labelled name remains; the key rule is stated once and cited (incl. the `Branch:` route, rubric.md's citation, Step 1's `<key>` lookup); step 6 names the tree kind and rules out the skill name

**Location:** `test/skills/code-review-report-names.bats:45-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each test passing at 258c310c and failing under a targeted mutation. Does not establish detection of restatements worded differently from the counted phrase (claim 24), or of the `--pr` exclusion on the `Branch:` route, which no test pins.
**Legibility-target:** for-orchestrator-synthesis

Each mutation and the test that caught it (`$S/mutations-summary.txt`; runner `$S/mutate.sh`, cwd a fresh copy per mutation, started 2026-12-15T21:06:43Z):

| Mutation | What it changed | Tests that failed |
|---|---|---|
| m1 | tree back to a date-only name | 1, 2, 7 |
| m2 | a kind dropped from the tree | 1, 7 |
| m3 | label after the key | 1, 2 |
| m17b | tree replicate renamed | 1 |
| m4 | phrase restated | 3 |
| m11 | Step 1 drops `<key>` | 3 |
| m12 | `Branch:` route removed | 3 |
| m13 | rubric.md citation removed | 3 |
| m5 | "never" → "always" | 4 |

Baseline: `ok 1`-`ok 4` in `$S/bats-run.txt` (exit 0, 2026-12-15T21:04:32Z).

**Evidence:** `test/skills/code-review-report-names.bats:45-96`, `$S/bats-run.txt`, `$S/mutations-summary.txt`, `$S/mut-m*.out`

---

## Claim 34: "This test's copy of the key rule, held to the skill's own worked examples" (test 5) and test 6 "names built by the rule never collide", with the comment "git's dot rules (a part other than the last may end with ., and none may start with one)"

**Location:** `test/skills/code-review-report-names.bats:36-38,97-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tie between the test's copy and the skill's examples, and distinctness over the generated set. Covers git's dot rules as run (claim 12). Does not establish distinctness for branches outside the 13 sampled keys beyond the argument in claim 27.
**Legibility-target:** for-orchestrator-synthesis

m6 (skill example changed) fails test 5. m20 (test's copy made `/`→`-`) fails tests 5 and 6. Test 6's floor `-ge 100` catches an empty kind list (an empty here-string counts 1 line). Git accepts `a./b` and refuses `a/.b` and `a/b.` (`$S/probes.txt` P1).

**Evidence:** `test/skills/code-review-report-names.bats:36-38,97-133`, `$S/mut-m6-example.out`, `$S/mut-m20-branchkey-slug.out`, `$S/probes.txt` (P1)

---

## Claim 35: Test 7 "every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not", with "ownfile is a suffix match, so a non-loop key for a branch whose name ends in -<stem> would pass it too …; this checks the same report under this brief's own branch's non-loop key."

**Location:** `test/skills/code-review-report-names.bats:135-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real `ownfile` sourced from `scripts/lib/dev-cycle-read.sh`, its accept and refuse arms, and the kind-count guard. Does not establish `floor`'s lower-casing step, which the test bypasses by calling `ownfile` directly. Stems are lower case anyway.
**Legibility-target:** for-orchestrator-synthesis

The comment's suffix-match premise holds (`rc=0` for branch `x-2026-12-15-critic-report-names`, `$S/probes.txt` P2), and the armed check's key is refused (`rc=1`). m9 and m10 fail test 7. m2 (a kind dropped) fails it at the `-ge 11` guard.

**Evidence:** `test/skills/code-review-report-names.bats:135-153`, `scripts/lib/dev-cycle-read.sh:1049-1054`, `$S/probes.txt` (P2), `$S/mutations-summary.txt`

---

## Claim 36: Test 8 comment: "a key it does not match makes it read every dated file, and landings.sh then prints an older file's Carried reds as open … The pattern is copied here and held to the gate's own text, so a change on either side fails this test. The --pr and detached keys are the skill's own worked examples, so a change to either form in Output Locations fails here too"

**Location:** `test/skills/code-review-report-names.bats:155-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unmatched-name branch (`files+=("$p")`, every such rubric read), the fixed-string tie to `rubric-check.sh`, and both pinned examples. Does not establish the landings output itself, which was not run.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/rubric-check.sh:296` reads `else files+=("$p"); fi`, so an unmatched rubric is read with no newest-per-slug pruning. m8 (gate regex changed), m7 (`--pr` example changed) and m21 (detached example changed) each fail test 8 alone (`$S/mutations-summary.txt`).

**Evidence:** `scripts/lib/rubric-check.sh:286-298`, `test/skills/code-review-report-names.bats:155-176`, `$S/mut-m7-pr.out`, `$S/mut-m8-gate-regex.out`, `$S/mut-m21-detached.out`

---

## Claim 37: "Rubrics are named per review (code-review-rubric-<key>.md …); every key starts with an ISO date, so glob order follows the dates in the names (a build loop's key keeps its brief's date for the loop's whole life), and the last match is taken as newest."

**Location:** `test/skills/helpers.bash:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `latest_rubric` taking the glob's last match, every key starting with a date, and every existing `code-review-rubric-*.md` on e832cdb4 starting with a date. Does not establish an order among same-date rubrics, which depends on the locale's collation, or that the chosen file is the most recently written.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/helpers.bash:99-105`:

```bash
latest_rubric() {
  local f newest=""
  for f in docs/reviews/code-review-rubric-*.md; do
    [ -e "$f" ] || continue
    newest="$f"
  done
  [ -n "$newest" ] || newest="docs/reviews/code-review-rubric.md"
```
(excerpt ends :105; enclosing latest_rubric() continues to :107 — read)

`grep -E '^code-review-rubric-' $S/reviews-e832.txt | grep -vE '^code-review-rubric-[0-9]{4}-'` returns nothing.

**Evidence:** `test/skills/helpers.bash:93-107`, `$S/reviews-e832.txt`

---

## Claim 38: Commit 4fc5f9ac: "Output Locations now states one rule: <kind>[-r<N>]-<key>.md, the key a build loop's brief stem … or <date>.<branch with / as ..>. Stage steps, Step 1, Stage 2 step 6 and references/rubric.md cite it."

**Location:** `git:4fc5f9ac` (commit message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against its own tree (`git show 4fc5f9ac:skills/code-review/SKILL.md`). Does not judge the shape `<date>.<branch>`, which was true at that commit and replaced in 40b5fa1d.
**Legibility-target:** for-author

At 4fc5f9ac, Step 1 (`:112-113`), the k=1 report (`:453`), the replicate path (`:497`), step 6 and Deliverable 2 (`:1258`) link Output Locations. Three steps use `<key>` with no link: the stale-replicate guard (`:504-505`), the merge (`:555`, "Produce the canonical `docs/reviews/code-fact-check-report-<key>.md` yourself") and Stage 2.5 steps 3-4 (`:1062`, `:1067`). This is pass-1 C9 (Acknowledged, commit history immutable). The skill text was fixed in 40b5fa1d (claim 21).

**Evidence:** `git show 4fc5f9ac:skills/code-review/SKILL.md` lines 112, 453, 497, 504-505, 555, 1062, 1067, 1258

---

## Claim 39: Commit 4fc5f9ac's other claims: date-only critic names collided on 2026-12-14 (`security-review-2026-12-15.md`); `/` as `-` merged `feat/x` with `feat-x`; `-r<N>` after the slug made `fix/foo-r1`'s merged report `fix/foo`'s first replicate; loops' stem-named rubrics were invisible to the loop-pass lookup; the new bats file pins the rule "including against the gate's real ownfile"

**Location:** `git:4fc5f9ac` (commit message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each historical statement against main's old text and claim 1, and the new file at 4fc5f9ac sourcing `ownfile`. Does not establish anything beyond that commit's tree.
**Legibility-target:** for-orchestrator-synthesis

`git show 4fc5f9ac:test/skills/code-review-report-names.bats` line 137 runs `bash -c 'source "$1" && ownfile "$2" "$3" A'`. Main's Step 1 required "exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`" (diff's removed lines). A loop rubric named after its brief's stem (`code-review-rubric-2026-12-15-health-check-getcwd-warning.md` for branch `test/health-check-getcwd-warning`) does not have that name.

**Evidence:** `git show 4fc5f9ac`, `skills/code-review/SKILL.md` (e832cdb4) `:111-116`

---

## Claim 40: Commit 435b9d65: "Loop pass (k=1): fact-check plus security, performance, api-consistency and architecture critics. No red; 9 amber."

**Location:** `git:435b9d65` (commit message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six files the commit adds and the pass-1 tier counts as the current rubric records them. Does not re-derive the findings.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 435b9d65` adds the fact-check report, the rubric and four critic reports (api-consistency, architecture, performance, security). The rubric's 🔴 table is empty, and its pass-1 ambers are A1-A9 (nine rows, each "Fixed (40b5fa1d)").

**Evidence:** `git show --stat 435b9d65`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (🟡 table)

---

## Claim 41: Commit 40b5fa1d's row mapping: "A1 …; A2 …; C1, C2 …; A4, A5, C3, C4, C5: stage steps cite Output Locations; Step 1 names the encoded branch; rubric.md wording no longer assumes date-stamped files; A3, A6-A9, C6-C8: research doc and test wording and assertions."

**Location:** `git:40b5fa1d` (commit message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed row against the rubric's row text and the commit's tree. Does not judge the immutability of the message (accepted class).
**Legibility-target:** for-author

Every row is mapped to a real change except C7. C7 ("(6 per unit)" wrong) is listed as fixed, but at 40b5fa1d the research doc reads "(12 for u0a-u0c, 8 or 4 for later units)" (`git show 40b5fa1d:docs/working/research-2026-12-15-critic-report-names.md`, line 19). That is still wrong: the real range is 4 to 24 (claim 3). The rubric records this itself, with C7 "Fixed (7a86f525; 40b5fa1d still miscounted, see A12)". A minor imprecision: A4 (the guard's "glob `r*.md`" phrase) is grouped under "stage steps cite Output Locations", but its fix was a rewording.

**Evidence:** `git show 40b5fa1d:docs/working/research-2026-12-15-critic-report-names.md` line 19, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (rows A4, A12, C7)

---

## Claim 42: Commit 7a86f525's row mapping: Security F1 (--pr never keys through Branch:), API-consistency F1 + architecture A2 ("in a build loop" defined once), API-consistency F2 (two date-stamp phrases), fact-check claims 36 and 30 + security F2 + architecture A1 (test pins the skill's --pr and detached examples), fact-check claims 1, 4 and 5b (research doc count and reasons)

**Location:** `git:7a86f525` (commit message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed item against the rubric rows A10-A14, C17 and C19 and the current text. Does not cover the definition's scope list (claim 26).
**Legibility-target:** for-orchestrator-synthesis

The mapping checks out against the current text:
- `SKILL.md:1300-1301` has "and the run has no `--pr`" (A10).
- `:1305-1306` defines "In a build loop" (A11).
- `:126` now reads "same file" and `:1372` "named per review" (C17).
- Test 8 pins `2026-12-15-_.pr42` and `2026-12-15-_.a1b2c3d` from Output Locations (A14; claim 36).
- The research doc now has "4 to 24" and "`pr<N>` is not hex (`p` and `r` are not hex digits)" (A12, A13).

The Notes line's deferral of calling the real `rubric_lines` is recorded at research doc `:168`.

**Evidence:** `skills/code-review/SKILL.md:126,1300-1306,1372`, `test/skills/code-review-report-names.bats:162-169`, `docs/working/research-2026-12-15-critic-report-names.md:19,89,168`

---

## Claim 43: Commit 258c310c: "Stamp 40b5fa1d; pass-1 ambers fixed in 40b5fa1d, pass-2 ambers (A10-A14) fixed in 7a86f525. The pass-2 reports went in with 7a86f525."

**Location:** `git:258c310c` (commit message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's first line, its row statuses and 7a86f525's file list. Does not re-verify each fix (claims 41-42 do).
**Legibility-target:** for-orchestrator-synthesis

The rubric's first line is `Commit: 40b5fa1d`. Rows A1-A9 read "✅ Fixed (40b5fa1d)" and A10-A14 read "✅ Fixed (7a86f525)". `git show --stat 7a86f525` updates the api-consistency, architecture, fact-check, performance and security reports for this key. 258c310c changes only the rubric (1 file).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1`, `git show --stat 7a86f525 258c310c`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 13** (`docs/working/research-2026-12-15-critic-report-names.md:102`): the DD scoring table still labels [6] "stem or date.branch" (pass-1 shape); should read "stem or date-_branch".

### Mostly Accurate
- **Claim 16** (`docs/working/research-2026-12-15-critic-report-names.md:158-159`): "Plan (as implemented)" omits test 8 and the `code-review-format.bats:7` usage-comment fix.
- **Claim 24** (`skills/code-review/SKILL.md:1293-1295`): "the one statement of the rule": Step 1 (`:115-116`) repeats the non-loop rubric form and encoding, and `rubric.md:11` gives an encoded example. Both agree with the rule, but an encoding change must edit them too, and test 3 counts only one phrase.
- **Claim 26** (`skills/code-review/SKILL.md:1305-1306`): the "In a build loop" definition's scope list omits the short-circuit's use at `:760`.
- **Claim 30** (`test/skills/code-review-factcheck-replication.bats:57-59`): the "tree must list the replicate files" assertion greps the whole skill and passes on the guard's text (m17 stays green). Test 1 of the new suite carries the property. This gap predates the branch.
- **Claim 38** (`git:4fc5f9ac`): "Stage steps … cite it" while the guard, merge and Stage 2.5 steps did not link at that commit (pass-1 C9, acknowledged; fixed in the text).
- **Claim 41** (`git:40b5fa1d`): lists C7 as addressed while the per-unit count was still wrong at that commit (rubric records it; fixed in 7a86f525).

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-15-critic-report-names.md:23`): "most of them a loop's own" needs each report's adding commit checked for a build-loop trailer (pass-2 C21, acknowledged).

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-report-r3-2026-12-15-critic-report-names.md, structured per the code-fact-check skill.
- Answered: yes
- Out of scope: the brief's acceptance criterion to flip its `Status:` line to done in the merging change is not in this diff (`docs/working/briefs/2026-12-15-critic-report-names.md` is unchanged on the branch); that is a merge step, not a claim. No hallucination-pattern entry is added (no Incorrect verdict). Executed provenance is in scratch (`$S`), not `docs/reviews/execution-logs/`, per the brief's one-file rule.
- Escalate: nothing
