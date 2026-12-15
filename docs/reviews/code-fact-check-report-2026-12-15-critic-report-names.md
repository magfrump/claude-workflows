Commit: 4fc5f9ac

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-critic-report-names`)
**Scope:** loop pass, full branch `git diff main...HEAD` on `fix/critic-report-names` (7 files: the research doc, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/code-fact-check-format.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/code-review-report-names.bats`, `test/skills/helpers.bash`), plus the message of 4fc5f9ac
**Checked:** 2026-12-15
**Total claims checked:** 43
**Summary:** 32 verified, 8 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable
**Commit:** 4fc5f9ac
**Replication:** k=1 (loop pass, decision 031)

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged class is the count claims (e.g. "All 85 tests ... but the suites hold 97", `docs/reviews/hallucination-patterns.md:28`). Every count in this diff was recounted: Claim 3 is a miscount, and the 36, 30 and 106 counts hold.

Execution provenance. All `executed` claims ran from cwd `/workspace/.worktrees/wt-2026-12-15-critic-report-names`, except where a claim names another cwd. The captured output is under `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/`, which is session scratch and may be cleared. It is not under `docs/reviews/execution-logs/`, because this run was told to write only this report. Each log starts with its UTC timestamp and ends with `exit=N`.

---

## Claim 1: "`security-review-2026-12-15.md` (the file both `feat/no-workflow-baseline-arm` and main added on 2026-12-14)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the branch tip f594e368 named in the brief and main each added the file on separate histories. Does not establish the exact merge-refusal output, which is recorded only in the cycle record.
**Legibility-target:** for-orchestrator-synthesis

`git ls-tree f594e368 docs/reviews/security-review-2026-12-15.md` lists a blob. On f594e368 the file comes from `f5011719 docs(reviews): code-review pass 1 for the no-workflow baseline arm`, and on main from `009ad1323 2026-12-14 ... docs(research): review pass 1 fixes`. `git merge-base --is-ancestor 009ad132 f594e368` reports "009 not in f594", so the two adds are independent. The cycle record says the same thing: "a date-only critic report name, `docs/reviews/security-review-2026-12-15.md`, is one of the conflicts that refused the approved merge of the no-workflow baseline arm" (`docs/working/cycles/cycle-2026-12-14.md:861`).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:861`, `docs/working/briefs/2026-12-15-critic-report-names.md:12`

---

## Claim 2: Example paths in the name-shape table exist on main (rows for rubric.md, fact-check names, build loops, pass suffix, ad-hoc)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:14-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every concrete example path named in rows 14-20 exists in `git ls-tree main docs/reviews/`. Does not establish the "6 per unit" count in row 19 (Claim 3).
**Legibility-target:** for-orchestrator-synthesis

Command: `git ls-tree --name-only main docs/reviews/`, then `grep -qxF` for each example. Run at about 2026-12-15T20:30Z, exit 0, listing captured to `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt` (2177 entries). The following exist: `code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md`, `code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md`, `security-review-final-2026-12-15-health-check-getcwd-warning.md`, `code-fact-check-report-final-r1-2026-12-15-health-check-getcwd-warning.md`, `code-review-rubric-2026-12-15-health-check-getcwd-warning.md`, `security-review-2026-12-15-lite-review-pin-sonnet-p1.md`, `security-reviewer-review-2026-10-04-build-loop-u0a.md`, `security-review-2026-09-25-q062-q063-iter2.md` and `security-review-q092b-2026-10-15.md`. That the branch was `test/health-check-getcwd-warning` is confirmed by main's `dcb6239b Merge branch 'test/health-check-getcwd-warning'`.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt`

---

## Claim 3: "`security-reviewer-review-2026-…-build-loop-u0a.md` (6 per unit)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-unit count of `<skill>-review-<date>-<unit>.md` files on main. The shape itself is correct and is not disputed.
**Legibility-target:** for-author

No unit has 6 files. Grouping the skill-named files on main (`^[a-z-]+er-review-|^architecture-review-review-`, 208 files) by unit suffix gives 12 for `build-loop-u0a`, `-u0b` and `-u0c`, 8 for `u1c`, `u1d`, `u2a1`, `u2a2`, `u2a3`, `u2a3b` and `u2a3c`, and 4 for the later units. For u0a, the unit the row names, there are 12 (`security-reviewer-`, `performance-reviewer-`, `api-consistency-reviewer-` and `architecture-review-review-`, each on 2026-10-04, 2026-10-05 and `2026-10-05-final`). The count is only illustrative and nothing depends on it, but as written it is wrong.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt` (grep and `uniq -c` over it, run about 2026-12-15T20:31Z, exit 0; the count output was shown inline in the session and was not captured to a file)

---

## Claim 4: "The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049`) | an added `docs/reviews/STEM.md` or `docs/reviews/NAME-STEM.md`, compared lower-cased, nothing below a subdirectory | passes `security-review-final-…`; refuses `…-lite-review-pin-sonnet-p1.md`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile`'s review arm and both examples. "Compared lower-cased" holds through its callers, since `ownfile` itself folds no case. Does not establish the floor's other arms.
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

Lower-casing happens in the callers. `floor` passes `ownfile "$lp" ...` (`scripts/lib/dev-cycle-read.sh:1097`), and `srules` accepts an own file only when the path is already lower case: `[[ "$2" != "$3" ]] || ! ownfile "$2" "$1" "$4" || return 0` (`scripts/build-loop.sh:1712`). Probe: `bash -c 'source scripts/lib/dev-cycle-read.sh; ownfile PATH STEM A'` at 2026-12-15T20:34:52Z, exit 0. The `-final-` example returned rc=0, the `-p1` example rc=1, and `docs/reviews/sub/...` rc=1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `scripts/lib/dev-cycle-read.sh:1097`, `scripts/build-loop.sh:1701-1712`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/ownfile-probe.txt`

---

## Claim 5: "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files named exactly `<tree kind>-review-YYYY-MM-DD.md` on main. Does not establish the companion "about 40 other critic shapes" (Claim 6).
**Legibility-target:** for-orchestrator-synthesis

`grep -cE '^(security|performance|api-consistency|architecture|test-strategy|tech-debt-triage|dependency-upgrade|ui-visual)-review-[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$'` over the main listing returned 36: 9 security, 8 api-consistency, 6 performance, 5 architecture, 5 tech-debt-triage and 3 test-strategy. Run at about 2026-12-15T20:31Z, exit 0.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt`

---

## Claim 6: "and about 40 other critic shapes appear, most of them a loop's own suffixes"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the fact that there are many non-date-only critic names. Does not establish the figure 40, because the doc does not define what counts as one "shape".
**Legibility-target:** for-orchestrator-synthesis

paraphrased — no quote available because the claim depends on an unstated grouping rule for "shape". The main listing holds hundreds of non-date-only critic files (208 skill-named files alone, Claim 3), and how many shapes that comes to depends on how suffixes are normalised. To verify it, the author would need to give the normalisation used.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt`

---

## Claim 7: "A loop's rubric is named after the brief stem ..., so Step 1 finds nothing and every loop pass falls back to full-branch scope. That costs time but loses no recall. The first-red short-circuit has the same blind spot."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's Step 1 lookup and short-circuit item 6, for loop branches that carry a `type/` prefix (every one of the 213 `Branch:` lines in `docs/working/briefs/` has a `/`). Does not establish the behaviour for an unprefixed loop branch, which could match by coincidence.
**Legibility-target:** for-orchestrator-synthesis

On main the lookup was "its name among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`" (`git show main:skills/code-review/SKILL.md`, line 113). For branch `test/health-check-getcwd-warning` that expects `...-test-health-check-getcwd-warning.md`, but the loop wrote `code-review-rubric-2026-12-15-health-check-getcwd-warning.md`. Step 1 then says "If there is no such file ... use full-branch scope" (`skills/code-review/SKILL.md:120-122`), and full scope is a superset of the partial range, so no recall is lost. Short-circuit item 6 reads "the loop's rubric (identified as in [Step 1](#step-1-determine-scope)'s loop-pass default range)" (`skills/code-review/SKILL.md:752-753`), so it inherits the same miss.

**Evidence:** `skills/code-review/SKILL.md:111-125`, `skills/code-review/SKILL.md:752-761`

---

## Claim 8: "`{critic-name}` is read two ways ... Older loops read the skill name into it (`security-reviewer-review-…`), and newer ones read the tree's kind (`security-review-…`)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both readings exist as files on main. Does not establish which loops produced which.
**Legibility-target:** for-orchestrator-synthesis

On main, step 6 reads "`docs/reviews/{critic-name}-review-{date}.md`" (`git show main:skills/code-review/SKILL.md`, line 917). Both readings are on main: `security-reviewer-review-2026-10-04-build-loop-u0a.md` and `security-review-final-2026-12-15-health-check-getcwd-warning.md`.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-reviews.txt`

---

## Claim 9: Collisions in the current shapes: date-only; `feat/x`/`feat-x`; `fix/foo-r1` merged = `fix/foo` replicate 1; "git allows `--` in a branch name (`feat--x`)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old name rule as reimplemented in a probe and git's acceptance of `feat--x`. Does not establish that a stale-replicate guard has actually deleted another review's file in practice.
**Legibility-target:** for-orchestrator-synthesis

The probe applied the old rule (`/` written as `-`, label after the slug) to `feat/x`, `feat-x`, `fix/foo` and `fix/foo-r1`. It printed the duplicates `code-fact-check-report-2026-12-15-feat-x.md`, `...-feat-x-r1.md` and `...-fix-foo-r1.md`, and the same three for `security-review` (2026-12-15T20:35:03Z, exit 0). `git check-ref-format --branch feat--x` returned rc=0 (2026-12-15T20:34:58Z, git 2.39.5).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/old-rule-collisions.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/check-ref-format.txt`

---

## Claim 10: "`rg -n 'review-<date>|review-\{date\}' skills workflows scripts test` finds `skills/code-review/SKILL.md` (Stage 2 step 6 at :917, goal-preamble example at :1014, tree at :1276-1283) and `skills/security-reviewer/SKILL.md:578`", plus the wider-search list

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:38-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both searches re-run on a `git archive main` copy, and each cited line's content. Does not establish that the wider search's remaining hits (pr-prep's `pre-mortem-<branch-slug>`, eval-criteria usage lines) are report paths. They are not, and the doc rightly leaves them out.
**Legibility-target:** for-orchestrator-synthesis

The narrow search on main returned exactly :917, :1014, :1276-1283 and `skills/security-reviewer/SKILL.md:578` ("save your critique as `docs/reviews/security-review-{date}.md`"). The cited lines read as follows on main. `skills/architecture-review/SKILL.md:195` is "`docs/reviews/security-review-*.md`" and `:489` is "`docs/reviews/architecture-review.md`". `skills/performance-reviewer/SKILL.md:316` is "`docs/reviews/performance-review.md`". `skills/api-consistency-reviewer/SKILL.md:387` is "`docs/reviews/api-consistency-review.md`". `skills/ui-visual-review/SKILL.md:340` is "`docs/reviews/ui-visual-review.md`". `patterns/orchestrated-review.md:66` is "docs/reviews/security-review.md". `skills/dependency-upgrade/SKILL.md:60` is "`docs/reviews/{branch}/evidence/...`". Both test citations (`test/questions-doc.bats:447`, `test/hooks/live-verify-gate.bats:501`) cite historical reports. Run at about 2026-12-15T20:36Z in a scratch copy (removed afterwards), exit 0. The output was shown inline in the session and not captured to a file.

**Evidence:** `skills/security-reviewer/SKILL.md:578`, `skills/architecture-review/SKILL.md:195,209,235,489`, `skills/performance-reviewer/SKILL.md:316`, `skills/api-consistency-reviewer/SKILL.md:387`, `skills/ui-visual-review/SKILL.md:340`, `patterns/orchestrated-review.md:66`, `skills/dependency-upgrade/SKILL.md:60`

---

## Claim 11: "Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing). One edit to any of those SKILL.md files fails that skill's eval and format suites."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the baseline run, and the stale-on-edit effect for security-reviewer, tested by a one-byte edit in a scratch copy. Does not establish the effect for the other three skills by execution: they share the same `report_stamp` mechanism, read statically.
**Legibility-target:** for-orchestrator-synthesis

The `.md`/`.stamp` counts under `test/skills/<skill>/output/` are 8/8, 7/7, 7/7 and 8/8, a total of 30. `report_stamp` hashes the whole skill directory: "`printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"`" (`test/skills/runner-contract.bash:226`). Two runs:
- Baseline: `timeout 500 bats test/skills/{security-reviewer,architecture-review,performance-reviewer,api-consistency-reviewer}-{eval,format}.bats` at 2026-12-15T20:33:04Z, exit 0: 106 ok (3 of them skipped) and 0 not ok.
- Stale probe: `git archive HEAD skills test scripts` was unpacked into `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-stale` (cwd for this run, removed afterwards), one newline was appended to `skills/security-reviewer/SKILL.md`, and the same skill's eval and format suites were run at 2026-12-15T20:33:26Z. Exit 1, with 26 not ok in both suites and the message "Stale report for security-reviewer/tc-sec1-sql-injection.py: changed since generation: skill".

**Evidence:** `test/skills/runner-contract.bash:203-230`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/critic-suites.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/stale-probe.txt`

---

## Claim 12: "For a self-merge brief, a path with a character outside `[A-Za-z0-9._/-]` (`NAMECHARS`, `pathform`) is refused. A loop's own file also has to be all lower case."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers NAMECHARS, pathform's character test and srules' lower-case condition. Does not establish every call site of pathform in the self-merge path.
**Legibility-target:** for-orchestrator-synthesis

`NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). pathform requires `[[ "$p" =~ $set ...` with `set="^[$NAMECHARS]+\$"` and refuses a part equal to `.` or `..` but not a part that merely contains `..` (`scripts/lib/dev-cycle-read.sh:209-217`). The `srules` comment says "an own file counts only when the whole path is lower case" (`scripts/build-loop.sh:1702-1704`), and line 1712 enforces it.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-217`, `scripts/build-loop.sh:1698-1720`

---

## Claim 13: "The kinds are a fixed, prefix-free set." / "A label (`r1`..`r3`) sits before the key, and every key starts with a four-digit year, which no label does."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:86-87`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 11 kinds the tree lists and the two key forms the rule defines. Does not establish that agents follow the rule.
**Legibility-target:** for-orchestrator-synthesis

The tree lists `code-review-rubric`, `code-fact-check-report`, `code-fact-check-submitted-claims`, `security-review`, `performance-review`, `api-consistency-review`, `architecture-review`, `test-strategy-review`, `tech-debt-triage-review`, `dependency-upgrade-review` and `ui-visual-review` (`skills/code-review/SKILL.md:1273-1286`). None of these is a prefix of another. Both key forms open with a date: "`<stem>`, the brief's file name" with briefs written as `docs/working/briefs/YYYY-MM-DD-<slug>.md` (`skills/dev-cycle/SKILL.md:1079`), and "`<date>.<branch>`" (`skills/code-review/SKILL.md:1304`).

**Evidence:** `skills/code-review/SKILL.md:1273-1316`, `skills/dev-cycle/SKILL.md:1079-1083`

---

## Claim 14: "a stem continues with `-` (dev-cycle writes briefs as `YYYY-MM-DD-<lowercase, digits, hyphens>`, unique in `briefs/` and `closed/`), and any other key continues with `.`."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:88`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dev-cycle's naming rule, the gate's `isbrief` regex and every existing brief file. Does not establish briefs written by hand outside the dev cycle.
**Legibility-target:** for-orchestrator-synthesis

The naming rule reads "write `docs/working/briefs/YYYY-MM-DD-<slug>.md`, where the slug is lowercase letters, digits and hyphens only (a file name no brief has used before, in `briefs/` or `briefs/closed/`" (`skills/dev-cycle/SKILL.md:1079-1081`). The gate's regex is `isbrief() { [[ "$1" =~ ^docs/working/briefs/$DIGIT{4}-$DIGIT{2}-$DIGIT{2}-$SLUG\.md$ ]]; }` with `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` (`scripts/lib/dev-cycle-read.sh:225-226`). All 216 files in `briefs/closed/` and the open briefs match that shape.

**Evidence:** `skills/dev-cycle/SKILL.md:1079-1083`, `scripts/lib/dev-cycle-read.sh:224-226`

---

## Claim 15: "git refuses `..` anywhere in a branch name and a `.` at the start of any part of one. Writing `/` as `..` is therefore one-to-one: ... a run of two dots is a `/` and a run of three is `./`. The detached form `<date>..<sha>` names no branch either."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `check-ref-format --branch` on the cited forms and the decoding argument. Does not establish the behaviour of other git versions.
**Legibility-target:** for-orchestrator-synthesis

Command: `git check-ref-format --branch <name>` at 2026-12-15T20:34:58Z, exit 0 for the loop. `a./b` gave rc=0. `a/.b`, `feat..x`, `.a` and `2026-12-15..abc` gave rc=128. A branch cannot hold `..`, and no part can start with `.`, so `/.` never occurs. Writing each `/` as `..` therefore produces only runs of 1, 2 or 3 dots, which decode uniquely to `.`, `/` and `./`. The separator `.` after the date is never followed by another `.`, because a branch cannot start with `.`. So `<date>..<sha>` is not the image of any branch.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/check-ref-format.txt`

---

## Claim 16: "Two branches that differ only in case already collide as loose refs on a case-insensitive file system, so the rule adds no new collision there."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:90`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing executed. Does not establish git's ref behaviour on a case-insensitive file system.
**Legibility-target:** for-orchestrator-synthesis

paraphrased — no quote available because the claim is about git's ref storage on a file system this sandbox lacks. `git check-ref-format --branch A/b` returned rc=0, so upper case is allowed, but a case-insensitive file system is needed to observe the loose-ref collision. Packed refs, which do not collide, are a possible caveat.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/check-ref-format.txt`

---

## Claim 17: "Earlier passes stay reachable in `git log`, because pr-prep commits the review artifacts on the branch."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:134`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers pr-prep's commit rule. Does not establish that every pass is committed before the next pass overwrites the files.
**Legibility-target:** for-author

pr-prep says "**Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging, so they land with the change" (`workflows/pr-prep.md:25`). That guarantees one commit before the merge. It does not guarantee a commit per pass, so a pass that is overwritten before any commit is lost. The precise version: earlier passes stay reachable only when they were committed. SKILL.md's own wording, "(git keeps each committed pass)" (`skills/code-review/SKILL.md:1319`), already says this.

**Evidence:** `workflows/pr-prep.md:25`, `skills/code-review/SKILL.md:1318-1320`

---

## Claim 18: "An edit would also stale 30 recorded eval reports ... architecture-review's `security-review-*.md` glob still matches the new names."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of 30 and the effect of a stale stamp (Claim 11), and that the glob matches both key forms. Does not establish which file architecture-review picks when several match, which now includes other reviews' files.
**Legibility-target:** for-orchestrator-synthesis

8+7+7+8 = 30 (Claim 11). The glob is "`ls docs/reviews/security-review-*.md 2>/dev/null`" (`skills/architecture-review/SKILL.md:209`). `security-review-*.md` matches `security-review-2026-12-15.feat..x.md` and `security-review-2026-12-15-critic-report-names.md`, since both start `security-review-` and end `.md`.

**Evidence:** `skills/architecture-review/SKILL.md:195-209`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/stale-probe.txt`

---

## Claim 19: "Every loop name under the new rule ends `-<stem>.md`. The new bats file calls the real function to keep it that way, so a future change to `ownfile` that breaks loop names fails a test."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:163`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` with status `A` for every kind × {no label, r1-r3}. Does not establish acceptance for a modified (`M`) review, which `ownfile` refuses by design, or the floor's other arms.
**Legibility-target:** for-orchestrator-synthesis

The test sources the real library: "`run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB"`" (`test/skills/code-review-report-names.bats:137-138`), with `LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"` (`:17`). `timeout 300 bats test/skills/code-review-report-names.bats` at 2026-12-15T20:31:44Z exited 0, 7/7 ok. A direct probe returned rc=0 for `code-fact-check-report-r2-2026-12-15-critic-report-names.md`, and rc=1 for the same rubric name with status `M`.

**Evidence:** `test/skills/code-review-report-names.bats:131-146`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/ownfile-probe.txt`

---

## Claim 20: "`rubric_lines` ... groups canonical names `code-review-rubric-DATE-SLUG.md` and reads only the newest per slug. A loop's rubric (`code-review-rubric-<stem>.md`) still matches. A non-loop rubric (`code-review-rubric-<date>.<branch>.md`) does not match, so the reader would read every one rather than supersede older dates."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the canonical regex and the else-branch for non-canonical names. "Every one" means every rubric the branch adds or modifies (status A/M), not every rubric in the repo.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/rubric-check.sh:289-297 (excerpt ends :297; enclosing rubric_lines continues past :400 — read through the file loop)
    [[ "${rl_ss[$i]}" == [AM] && "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue
    b="${p##*/}"
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      ...
    else files+=("$p"); fi
```

The regex copied from `:291` was run at 2026-12-15T20:35:49Z. `code-review-rubric-2026-12-15-critic-report-names.md` is canonical (date=2026-12-15, slug=critic-report-names). `...2026-12-15.fix..critic-report-names.md` and `...2026-12-15.feat-x.md` are not.

**Evidence:** `scripts/lib/rubric-check.sh:240-243`, `scripts/lib/rubric-check.sh:284-300`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/rubric-regex.txt`

---

## Claim 21: "downstream steps that glob `r*.md` would silently read another run's observations as this run's"

**Location:** `skills/code-review/SKILL.md:508`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the unchanged sentence inside the edited stale-replicate guard (the guard's enclosing step 4 was read, :496-516). Does not establish whether any downstream step actually uses such a glob.
**Legibility-target:** for-author

The guard now names `docs/reviews/code-fact-check-report-r1-<key>.md`, `-r2-<key>.md` and `-r3-<key>.md` (`skills/code-review/SKILL.md:504-505`). Replicate names therefore no longer end in `r<N>.md`, and the old shorthand `r*.md` describes the pre-change tail (`-r1.md`). The point still holds: a glob reads other runs' replicates. The precise pattern under the new rule is `code-fact-check-report-r*-...`, which is the glob line 505 already warns about ("never a glob: one over the replicate label matches every review's replicates").

**Evidence:** `skills/code-review/SKILL.md:496-516`

---

## Claim 22: "This is the one statement of the rule; the stage steps, Step 1 and [references/rubric.md] cite it."

**Location:** `skills/code-review/SKILL.md:1292-1293`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "stated once" within `skills/code-review/` and which steps link to Output Locations. Does not establish anything about files outside `skills/code-review/`.
**Legibility-target:** for-author

The "stated once" half holds. The defining phrase "with each `/` written as `..`" occurs once in `skills/code-review/`, and test 3 checks this (`test/skills/code-review-report-names.bats:66-71`, ok in the 20:31:44Z run). Links to `#output-locations` appear at Step 1 (`:113`), the Stage 1 k=1 report (`:453`), the replicate path (`:498`), Stage 2 step 6 (`:919`), Deliverable 2 (`:1258`) and rubric.md (`:10`, `:322`). Four stage steps use `<key>` with no citation: the stale-replicate guard (`:504`), the merge, "Produce the canonical `docs/reviews/code-fact-check-report-<key>.md` yourself" (`:555`), Stage 2.5 step 3 (`:1062`) and step 4 (`:1067`). The precise version: most stage steps link the rule, and the rest use its `<key>` term without a link.

**Evidence:** `skills/code-review/SKILL.md:113,453,498,504,555,919,1062,1067,1258,1292-1293`, `skills/code-review/references/rubric.md:10,322`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`

---

## Claim 23: "Every name then ends in `-<stem>.md`, which is what the build-loop gate counts as the loop's own review file (`ownfile` in `scripts/lib/dev-cycle-read.sh`), and the key stays the same for the loop's whole life, across days and dispatches."

**Location:** `skills/code-review/SKILL.md:1300-1303`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` acceptance of added (`A`) review files named `<kind>[-r<N>]-<stem>.md` (Claims 4, 19), and that the stem is fixed per brief. Does not establish acceptance of a review file that already exists on main (status `M`, refused: "a modified or deleted review is never its own", `scripts/lib/dev-cycle-read.sh:1047-1048`), or the srules lower-case condition for a stem with upper case. A stem cannot have upper case under dev-cycle's naming rule.
**Legibility-target:** for-orchestrator-synthesis

See the probe and the test run in Claims 4 and 19. The `ownfile` header reads "a review it adds, docs/reviews/STEM.md or docs/reviews/NAME-STEM.md (a modified or deleted review is never its own: reviews are records)" (`scripts/lib/dev-cycle-read.sh:1046-1048`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/ownfile-probe.txt`

---

## Claim 24: "No two reviews share a name. The kinds are fixed and none is another's prefix, and every key starts with a date, which no label does, so `fix/foo-r1`'s merged report ... is not `fix/foo`'s first replicate ... git refuses `..` in a branch name and a `.` at the start of any of its parts, so writing `/` as `..` keeps `feat/x` apart from `feat-x`, and the detached form is no branch's."

**Location:** `skills/code-review/SKILL.md:1310-1316`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers distinct names across kinds, labels, both key forms and the detached form on a case-sensitive file system (Claims 13-15), plus the bats generator. Does not establish distinctness on a case-insensitive file system for branches differing only in case (Claim 16), or for reviews whose agents deviate from the rule.
**Legibility-target:** for-orchestrator-synthesis

Test 6 generated 528 names (11 kinds × 4 labels × 12 keys) and found no duplicate (ok, 20:31:44Z run). The old rule fed the same pairs produced duplicates (Claim 9), so the generator would have caught the old shape. The git rules were checked with `check-ref-format` (Claim 15).

**Evidence:** `test/skills/code-review-report-names.bats:109-129`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/check-ref-format.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/old-rule-collisions.txt`

---

## Claim 25: "a pass adds no label of its own (`-p1`, `-final`), since the stage steps and Step 1 read only these names"

**Location:** `skills/code-review/SKILL.md:1319-1320`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every report path named in `skills/code-review/` (SKILL.md and references). Does not establish what `workflows/` or loop prompts instruct, which are outside this diff.
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'docs/reviews/[a-z-]*(review|rubric|report)' skills/code-review | rg -v '<key>'` returned nothing (run about 2026-12-15T20:37Z, exit 1 = no match, output shown inline). Every report path the skill names is a `<key>` name. Step 1 also says "Ad-hoc labels (`-iter2`, `-final`) never count" (`skills/code-review/SKILL.md:116-117`).

**Evidence:** `skills/code-review/SKILL.md:111-117`, `skills/code-review/SKILL.md:1273-1286`

---

## Claim 26: "`code-review-rubric-2026-07-29.feat..auth-tokens.md` for branch `feat/auth-tokens`, or `code-review-rubric-2026-12-15-critic-report-names.md` in the build loop for that brief"

**Location:** `skills/code-review/references/rubric.md:9-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both examples against the rule as stated at `SKILL.md:1298-1308`. Does not establish anything else in rubric.md.
**Legibility-target:** for-orchestrator-synthesis

The rule gives `<date>.` + branch with `/` → `..`, so `feat/auth-tokens` becomes `2026-07-29.feat..auth-tokens`. The brief stem for this branch is `2026-12-15-critic-report-names` (`docs/working/briefs/2026-12-15-critic-report-names.md`).

**Evidence:** `skills/code-review/references/rubric.md:9-12`, `skills/code-review/SKILL.md:1298-1308`

---

## Claim 27: "every fact-check report name carries the review's key, as the rubric's does (brief 2026-12-15-critic-report-names; the key rule itself is pinned in code-review-report-names.bats)."

**Location:** `test/skills/code-review-factcheck-replication.bats:63-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill text and the cited bats file. Does not establish `skills/code-fact-check/SKILL.md`'s standalone name, which the test's own comment excludes (`:68-69`).
**Legibility-target:** for-orchestrator-synthesis

All fact-check paths in the tree and stage steps are `<key>` names (Claim 25). `test/skills/code-review-report-names.bats` exists and pins the key rule (tests 3, 5 and 6). `timeout 300 bats test/skills/code-review-factcheck-replication.bats` at 2026-12-15T20:31:44Z exited 0, 19/19 ok.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:63-82`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/replication.txt`

---

## Claim 28: "The stale-replicate guard deletes what it names; a glob over the replicate label (report-r*) would also match every other review's replicates."

**Location:** `test/skills/code-review-factcheck-replication.bats:76-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that under the new names a `code-fact-check-report-r*` glob spans all reviews' replicates, and that the assertion catches `report-r*`, `report-r[` and `report-r?`. Does not establish detection of the looser shorthand `r*.md` (Claim 21), which the regex does not match.
**Legibility-target:** for-orchestrator-synthesis

Replicates are now `code-fact-check-report-r<N>-<key>.md` (`skills/code-review/SKILL.md:1275-1277`), so `code-fact-check-report-r*` matches every key's replicates. The assertion is `grep -rnE -- 'report-r(\*|\[|\?)' "$REPO_ROOT/skills/code-review"` (`test/skills/code-review-factcheck-replication.bats:78`).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:76-79`

---

## Claim 29: "Date-only critic names let two branches add the same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged report with fix/foo's first replicate."

**Location:** `test/skills/code-review-report-names.bats:6-9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claims 1 and 9.
**Legibility-target:** for-orchestrator-synthesis

See Claim 1 (independent adds on f594e368 and main) and Claim 9 (probe duplicates under the old rule).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/old-rule-collisions.txt`

---

## Claim 30: "This test's copy of the key rule, held to the skill's own worked examples in the 'worked examples' test below"

**Location:** `test/skills/code-review-report-names.bats:36-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `feat/x`, `feat-x`, `fix/foo-r1` merged, `fix/foo` r1 and build-loop examples. Does not establish the detached-HEAD form `<date>..<short HEAD SHA>`, which test 5 does not check against the skill.
**Legibility-target:** for-orchestrator-synthesis

Test 5 builds each name with `branch_key` and `review_name` and requires it, backticked, in Output Locations: "`grep -qF -- "\`$(review_name security-review '' "$(branch_key 2026-12-15 "$pair")")\`" <<< "$flat"`" (`:98`). It was ok in the 20:31:44Z run.

**Evidence:** `test/skills/code-review-report-names.bats:94-107`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`

---

## Claim 31: "the key rule is stated once, in Output Locations, and cited elsewhere"

**Location:** `test/skills/code-review-report-names.bats:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one occurrence of the defining phrase under `skills/code-review/`, its presence in Output Locations, rubric.md's link, and Step 1's `code-review-rubric-<key>.md`. Does not establish that every stage step links (see Claim 22).
**Legibility-target:** for-orchestrator-synthesis

The test counts `grep -rnF -- 'with each \`/\` written as \`..\`'` (must be 1), checks rubric.md's Deliverable 2 for `(../SKILL.md#output-locations)`, and checks Step 1 for `code-review-rubric-<key>.md` (`:67-80`). It was ok in the 20:31:44Z run.

**Evidence:** `test/skills/code-review-report-names.bats:66-81`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`

---

## Claim 32: `fail "step 6 does not rule out the skill name as the kind"`

**Location:** `test/skills/code-review-report-names.bats:88-89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the assertion checks. Does not establish anything about the rest of test 4, which is accurate.
**Legibility-target:** for-author

The assertion is `grep -qF -- 'security-reviewer-review' <<< "$step"` (`:88`). It passes whenever the string appears anywhere in step 6, whether or not the text rules it out. The skill text does rule it out ("`security-review`, never `security-reviewer-review`", `skills/code-review/SKILL.md:919-920`), so the test passes for the right reason today. But the assertion checks only that the string is present. The precise message would be something like "step 6 does not mention `security-reviewer-review`", or the grep could require `never \`security-reviewer-review\``.

**Evidence:** `test/skills/code-review-report-names.bats:83-92`, `skills/code-review/SKILL.md:918-920`

---

## Claim 33: "names built by the rule never collide, across the brief's branch pairs"

**Location:** `test/skills/code-review-report-names.bats:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 528 generated names (11 kinds × {'', r1, r2, r3} × 12 keys) and that the generator detects the old rule's collisions. Does not establish the property for keys outside the sample. The general argument is Claim 24.
**Legibility-target:** for-orchestrator-synthesis

The test was ok in the 20:31:44Z run. The `-ge 100` guard (`:128`) protects against an empty kind list. Under the old rule, the same pair set gives duplicates (Claim 9), so the test is armed against a regression to that rule. The link to the skill's text is through test 5 (Claim 30).

**Evidence:** `test/skills/code-review-report-names.bats:109-129`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/old-rule-collisions.txt`

---

## Claim 34: "git's dot rules (a part may end with . but never start with one)"

**Location:** `test/skills/code-review-report-names.bats:115-116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `check-ref-format --branch`. Does not establish anything about the test's assertions, which do not depend on this comment.
**Legibility-target:** for-author

`a./b` → rc=0, but `a.` → rc=128 and `a/b.` → rc=128 (2026-12-15T20:34:58Z). A part may end with `.` only if it is not the last part, because the whole name cannot end with `.`. The precise version: "a part other than the last may end with ., and none may start with one".

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/check-ref-format.txt`

---

## Claim 35: "every build-loop name passes the gate's real own-file rule, and other keys do not"

**Location:** `test/skills/code-review-report-names.bats:131`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first half fully (Claim 19). The second half covers one non-loop key, `2026-12-15.fix..critic-report-names`. Does not establish "other keys" in general.
**Legibility-target:** for-author

The negative check uses only `branch_key 2026-12-15 fix/critic-report-names` (`:142-143`). A non-loop key whose branch ends in `-<stem>` passes `ownfile`. The probe on `docs/reviews/security-review-2026-12-16.x-2026-12-15-critic-report-names.md` with stem `2026-12-15-critic-report-names` returned rc=0 (2026-12-15T20:34:52Z). The precise title would be "... and this branch's non-loop key does not". This is not a collision between reviews; it is a scope note on the title.

**Evidence:** `test/skills/code-review-report-names.bats:131-146`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/ownfile-probe.txt`

---

## Claim 36: "Armed: the same report under a non-loop key is not this brief's own."

**Location:** `test/skills/code-review-report-names.bats:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the specific non-loop key the test uses. Does not establish the general case (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

The probe returned rc=1 for `docs/reviews/security-review-2026-12-15.fix..critic-report-names.md` with stem `2026-12-15-critic-report-names`. The test asserts `[ "$status" -ne 0 ]` (`:144`) and passed.

**Evidence:** `test/skills/code-review-report-names.bats:140-144`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/ownfile-probe.txt`

---

## Claim 37: "every key starts with an ISO date, so lexical glob order is date order and the last match is the newest."

**Location:** `test/skills/helpers.bash:95-96`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `latest_rubric` (`:98-105`, read whole). Does not establish any caller: `rg -n latest_rubric` finds only its definition and a string mention in `test/skills/eval-helpers-freshness.bats:511`.
**Legibility-target:** for-author

```bash
# test/skills/helpers.bash:98-105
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

Every new key does start with a date, but in a build loop that date is the brief's date and stays fixed while the loop runs ("the key stays the same for the loop's whole life, across days", `skills/code-review/SKILL.md:1302-1303`). A loop rubric reviewed days after its brief therefore sorts by the brief's date, not the review's. On one date, a loop key (`DATE-…`) and a non-loop key (`DATE.…`) are ordered by the separator character, not by time. The precise version: glob order is the order of the dates in the keys.

**Evidence:** `test/skills/helpers.bash:91-105`, `skills/code-review/SKILL.md:1298-1303`

---

## Claim 38: "Critic reports were named by date alone, so two branches reviewed on one day added the same docs/reviews/ path (2026-12-14, security-review-2026-12-15.md)."

**Location:** `4fc5f9ac (commit message):1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 1.
**Legibility-target:** for-orchestrator-synthesis

See Claim 1. On main the tree read "`├── security-review-<date>.md`" (`git show main:skills/code-review/SKILL.md`, line 1276).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:861`

---

## Claim 39: "The rubric and fact-check names wrote / as -, merging feat/x with feat-x, and put -r<N> after the slug, so fix/foo-r1's merged report was fix/foo's first replicate."

**Location:** `4fc5f9ac (commit message):1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claim 9. On main, rubric.md:9-11 said "where `<branch-slug>` is the branch name with `/` replaced by `-`".
**Legibility-target:** for-orchestrator-synthesis

See Claim 9. The main-side text is in `git show main:skills/code-review/references/rubric.md` at lines 9-11, and replicates were `...-<branch-slug>-r<N>.md` (main SKILL.md line 496).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/old-rule-collisions.txt`

---

## Claim 40: "Build loops named reports after their brief stem instead, which the loop-pass rubric lookup could not find."

**Location:** `4fc5f9ac (commit message):1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 7, including the caveat about unprefixed branches.
**Legibility-target:** for-orchestrator-synthesis

See Claim 7.

**Evidence:** `skills/code-review/SKILL.md:111-125`

---

## Claim 41: "Stage steps, Step 1, Stage 2 step 6 and references/rubric.md cite it."

**Location:** `4fc5f9ac (commit message):2`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 22.
**Legibility-target:** for-author

Step 1, Stage 2 step 6, rubric.md and the Stage 1 k=1 and replicate steps link Output Locations. The stale-replicate guard, the Stage 1 merge and Stage 2.5 steps 3-4 use `<key>` without a link (`skills/code-review/SKILL.md:504,555,1062,1067`).

**Evidence:** `skills/code-review/SKILL.md:113,453,498,504,555,919,1062,1067,1258`

---

## Claim 42: "New test/skills/code-review-report-names.bats pins it, including against the gate's real ownfile."

**Location:** `4fc5f9ac (commit message):2`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 19. Covers the 7 tests passing. Does not establish the residues named in Claims 32 and 35.
**Legibility-target:** for-orchestrator-synthesis

See Claim 19. The suite was 7/7 ok, exit 0, at 2026-12-15T20:31:44Z. Every `test/skills/code-review-*.bats` suite passed as well: 120 ok, exit 0, run between 20:33:26Z and 20:34:46Z.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/report-names.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/code-review-all.txt`

---

## Claim 43: "critic skills' standalone defaults left as they are (code-review passes the name; editing them stales 30 eval reports)"

**Location:** `4fc5f9ac (commit message):3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the diff leaves the four critic SKILL.md files alone, that step 6 passes the path, and the stale effect (Claim 11). Does not establish a standalone critic run's own collision behaviour, which the research doc records as still open.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD --stat` lists no `skills/*-review*/` or `skills/*-reviewer/` file. Step 6 says "Instruct the agent to save its critique as `docs/reviews/<kind>-<key>.md`" (`skills/code-review/SKILL.md:918`). For the count and the effect of an edit, see Claim 11.

**Evidence:** `skills/code-review/SKILL.md:918-920`, `/tmp/claude-1000/s/019119643728/scratchpad/crn-fc-logs/stale-probe.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/working/research-2026-12-15-critic-report-names.md:19`): "(6 per unit)" is wrong. The skill-named shape has 12 files per unit for u0a, u0b and u0c, 8 for the u1/u2a units and 4 for the later ones. Fix the count or drop it.

### Stale
- None.

### Mostly Accurate
- **Claim 17** (`docs/working/research-2026-12-15-critic-report-names.md:134`): pr-prep commits review artifacts before merging, not per pass. Earlier passes are reachable only if they were committed.
- **Claim 21** (`skills/code-review/SKILL.md:508`): "glob `r*.md`" describes the old `-r<N>.md` tail. Under the new names the glob in question is `code-fact-check-report-r*`.
- **Claim 22** (`skills/code-review/SKILL.md:1292-1293`): "the stage steps ... cite it". The stale-replicate guard (:504), Stage 1 merge (:555) and Stage 2.5 (:1062, :1067) use `<key>` without a link. "Stated once" holds.
- **Claim 32** (`test/skills/code-review-report-names.bats:88-89`): the assertion only checks that `security-reviewer-review` is present in step 6, not that it is ruled out.
- **Claim 34** (`test/skills/code-review-report-names.bats:115-116`): only a non-final part may end with `.` (`a.` and `a/b.` are refused).
- **Claim 35** (`test/skills/code-review-report-names.bats:131`): "other keys do not" is tested on one key. A non-loop key for a branch ending `-<stem>` passes `ownfile` (probe rc=0).
- **Claim 37** (`test/skills/helpers.bash:95-96`): a loop key's date is the brief's date, fixed for the loop's life, so glob order is key-date order, not review order. `latest_rubric` has no caller.
- **Claim 41** (`4fc5f9ac` message): same residue as Claim 22.

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-15-critic-report-names.md:23`): "about 40 other critic shapes". The grouping rule for a "shape" is not given.
- **Claim 16** (`docs/working/research-2026-12-15-critic-report-names.md:90`): case-only branch collisions on a case-insensitive file system. Checking it needs such a file system.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md, structured per the code-fact-check skill.
- Answered: yes
- Out of scope: (a) The brief's status line is still `Status: open`, and the branch does not touch the brief. Its acceptance criteria ask for the flip "in the change that merges this work". (b) The usage comment at `test/skills/code-review-format.bats:7` still shows the old rubric shape `code-review-rubric-2026-07-29-my-branch.md`, and the plan fixed only the code-fact-check-format and helpers comments. (c) `docs/reviews/hallucination-patterns.md` was not updated, because this run was told to write only this file. Claim 3 is a miscount of the kind the log has recorded before; the orchestrator can decide whether to log it.
- Escalate: nothing
