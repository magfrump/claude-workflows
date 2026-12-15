Commit: 40b5fa1d

# API Consistency Review — fix/critic-report-names (pass 2, partial scope)

**Scope:** `git diff 4fc5f9ac..40b5fa1d -- . ':!docs/reviews'` (the pass-1 fixes only; 4fc5f9ac and 435b9d65 are context, not under review): `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/{code-review-report-names.bats,code-review-format.bats,helpers.bash}`, `docs/working/research-2026-12-15-critic-report-names.md`
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary (k=1), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md`; pass-1 report (`git show 435b9d65:docs/reviews/api-consistency-review-2026-12-15-critic-report-names.md`); pass-1 rubric rows A1-A9, C1-C8
**Public surface:** the `docs/reviews/` report-naming contract (`<kind>[-r<N>]-<key>.md`) as read by build loops, the dev cycle, the gate (`ownfile` in `scripts/lib/dev-cycle-read.sh`, `rubric_lines` in `scripts/lib/rubric-check.sh` and its caller `scripts/lib/landings.sh`), pr-prep, review-fix-loop and other skills, plus the skill's stated rules.

## Baseline Conventions

The pass-1 baseline still holds. These points were re-checked at 40b5fa1d:

- **Report names on main (2201 files in `docs/reviews/`).** No name holds `_` (`git ls-tree --name-only main docs/reviews/ | rg '_' | wc -l` prints 0), and no file anywhere under `docs/` has `-_` in its name. `-` is the only separator in report names.
- **Gate readers.**
  - `ownfile` (`scripts/lib/dev-cycle-read.sh:1049-1053`) accepts an added `docs/reviews/STEM.md` or `docs/reviews/*-STEM.md`, as a suffix match.
  - `rubric_lines` (`scripts/lib/rubric-check.sh:291`) groups names matching `^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$` and reads only the newest DATE per SLUG.
  - `pathform`'s `NAMECHARS` (`dev-cycle-read.sh:208`) includes `_` and `.`.
- **Brief `Branch:` lines.** Every open brief carries a column-0 `Branch: <name>` line (7 of 7 in `docs/working/briefs/`; 213 in `closed/`). No two briefs share one (a `uniq -c` over all 220 prints no duplicate). The dev cycle requires a new name for each brief (`skills/dev-cycle/SKILL.md:1086`).
- **The condition's name.** The skill and rubric.md use the term "build loop" for the case where the key is the brief's stem: `SKILL.md:113, 117, 760, 1327`, `references/rubric.md:12, 17-18, 28`.
- **PR-number naming.** The repo's only file-name precedent is `pr<N>` with no separator before it (`runs/review-arms/crb/dryrun-discourse-pr3/`).

## Pass-1 findings: fix check

| Pass-1 | Rubric row | Fixed? | Evidence at 40b5fa1d |
|---|---|---|---|
| F1 (Step 1 raw `<branch>`) | C3 | Yes | `SKILL.md:115-116`: "exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)". The placeholder is glossed where it is used. A `--pr` key needs no Step 1 form, because the loop-pass default applies only "with none of the flags above". |
| F2 (overstated no-collision) | C1, C2 | Yes | `SKILL.md:1313-1314`: "Two different reviews never share a name; a later run with the same key continues the same review's files". `--pr` keys on `.pr<N>` (`:1309-1310`). |
| F3 (date-stamp wording) | C4 | Partly | rubric.md:17-18 and :54-58 are fixed, and those were the parts the rubric carried. Two SKILL.md lines remain (new F2 below). |
| F4 (loop key never changes) | C5 | Yes | `rubric.md:28` adds "in a build loop, whose key never changes, it is how every later loop on the same brief starts". The review-fix-loop.md:49 note is filed in research :169. |
| F5 (implicit loop input) | A2 | Yes, with a side effect | `SKILL.md:1299-1300`: "(the run's instructions name it, or its `Branch:` line names the branch under review)". This is mechanical and backed by unique `Branch:` lines. The side effect is new F1 below. |
| F6 (architecture-review "most recent") | C15 | Not in this pass's fix set | Still only in research :39/:142, not in "For the dev cycle". Not re-filed; it is outside this partial scope. |
| F7 (`.` separators first of kind) | (A1) | Superseded | The separator is now `-_` (new F3 below). The gate-regex parity the old F7 pointed to is fixed, and a bats case pins it. |
| F8 (coverage) | C6 | Yes | `code-review-format.bats:7` now reads `code-review-rubric-<key>.md`. The gate comments are filed in research :165. |

## Name-Pattern Audit

| New or changed name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `<date>-_<branch>` (non-loop key) | key shape | `<date>-<branch-slug>` (main, pre-branch); `<STEM>` = `<date>-<slug>`; pass-1 `<date>.<branch>` | main's `skills/code-review/references/rubric.md:9-11`; `docs/reviews/*-2026-12-15-*.md` | Consistent with the gate's dated-rubric pattern. The `-` after the date is kept, so `rubric_lines` groups it, and `test/skills/code-review-report-names.bats:160-170` pins this. The `_` is new (F3). |
| `.pr<N>` (`--pr` key tail) | key shape | `pr3` in `dryrun-discourse-pr3` | `runs/review-arms/crb/dryrun-discourse-pr3/` | Consistent in substance (PR number, `pr` prefix). The leading `.` is what keeps it apart from any branch, and the research doc argues why. |
| `.<short HEAD SHA>` (detached key tail) | key shape | pass-1 `<date>..<sha>` | 4fc5f9ac `SKILL.md:1306-1307` | Consistent: same family as `.pr<N>`, one form for "no branch". |
| "For a build-loop brief" (condition label) | contract term | "In a build loop" (pass 1); "build loop" in Step 1, rubric.md, the short-circuit | `skills/code-review/SKILL.md:113,117,760,1327`; `references/rubric.md:12,17-18,28` | Inconsistent: the definition widened, but the citing sites kept the narrower term (F1). |
| `every key form keeps the gate's dated-rubric pattern` | bats test name | `every build-loop name passes the gate's real own-file rule, …`, `names built by the rule never collide, …` | `test/skills/code-review-report-names.bats` | Consistent: same declarative-property style. |
| `every build-loop name passes …, and the branch's non-loop key does not` (renamed) | bats test name | same file's siblings | same | Consistent. The rename narrows the claim to what the test checks (A8). |

## Findings

#### F1. Output Locations widens the stem-key condition to any review of a brief's branch, but every citing site still scopes by "build loop"

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:1299-1300` (definition); citing sites `SKILL.md:113-114, 117, 760, 1326-1327`, `skills/code-review/references/rubric.md:17-18, 28`
**Move:** 2 (naming against the grain), 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "build loop" as the name of the stem-key condition, used in `skills/code-review/SKILL.md:113,117,760,1327` and `skills/code-review/references/rubric.md:12,17-18,28`

Evidence (`SKILL.md:1299-1301`):
> - **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
>   (the run's instructions name it, or its `Branch:` line names the branch under review), the
>   key is `<stem>`, the brief's file name without `.md`, e.g.

Evidence (`rubric.md:17-18`):
> created only when the key changes (outside a build loop, a new date or branch; a build loop's key
> never changes). Outside a build loop, a new date mid-loop is a continuation, not

Evidence (`SKILL.md:1326-1327`):
> since the stage steps and Step 1 read only these names. A new key means new files (outside a
> build loop, a new date or branch). A review never renames, moves or deletes another review's

The A2 fix made the condition mechanical, which is right. But the `Branch:` route also applies to a review no build loop runs. One example is an owner's hand-run `/code-review` on `fix/critic-report-names` while its brief is open. That review now gets the stem key and continues the loop's rubric. The five sites that explain when a new file starts all say "outside a build loop" and "in a build loop". A hand-run reviewer reasonably counts as "outside a build loop" and expects a new dated file, plus the Carried-forward and copy-the-marker behaviour of rubric.md:17-19 and SKILL.md:760. The key rule gives them the stem file instead.

The file name itself still comes out right, because every site defers to Output Locations for the key. What a reader can get wrong is the explanation. This matters most for the short-circuit's "new day's file (outside a build loop)" copy rule at `SKILL.md:760`, which never applies to such a review.

The bats comment (`code-review-report-names.bats:73`, "A build loop is recognised mechanically, by its brief's Branch: line") shows the author means the two terms as synonyms. The skill text does not say so. The fact-check's Claim 30 notes the two-route nuance from the claims side.

**Recommendation:** Pick one of these:
- Add one sentence to the bullet: "'build loop' elsewhere in this skill means a review keyed this way, whoever runs it".
- Name the condition once (for example "a brief-keyed review") and use that phrase at the seven citing sites.

#### F2. Two date-stamp sentences left from pass-1 F3

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:126`, `:1371`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (`SKILL.md:1371`):
> - **The rubric is designed for re-runs, and is date-stamped per review.** Within one

Evidence (`SKILL.md:125-126`, truncated at both ends):
> scope, treat the file as having no short-circuit marker, and remove both marker lines (if this
> pass updates the same dated file) or leave them out (if it starts a new one). [...]

The rubric carried only the rubric.md parts of pass-1 F3 (row C4), and those are fixed: rubric.md:54-58 now reads "Why named per review". The commit message says "rubric.md wording no longer assumes date-stamped files", which is accurate for rubric.md. The Important-section bullet at `:1371` still states the old principle in bold. It sits beside rubric.md's new "named per review" rationale, so the two places now word one rule two ways. Neither line is false, because every key holds a date. But a build loop's date is the brief's, not the review's, and `:126`'s rubric rule was just changed for rubric.md:28 ("same file") and not here.

**Recommendation:** At `:1371`, write "is named per review". At `:126`, write "the same file", as at rubric.md:28. Both are wording changes inside this brief's Paths.

#### F3. `_` (as `-_`) is a new character in `docs/reviews/` names (first of its kind)

**Severity:** Informational (floor: downgraded from Minor for no precedent, already at the floor)
**Location:** `skills/code-review/SKILL.md:1306-1321`
**Move:** 2
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `docs/reviews/` file names on main (2201 names; `git ls-tree --name-only main docs/reviews/ | rg '_'` prints nothing) or in any file name under `docs/` on main (no `-_`)

Evidence (`SKILL.md:1306-1307`):
> - **Otherwise**: `<date>-_<branch>`, the review's date, then `-_`, then the branch under
>   review with each `/` written as `..` and every other character as it is: branch `feat/x`

Evidence (`SKILL.md:1317-1318`):
> (`code-fact-check-report-r1-<date>-_fix..foo.md`). A brief's stem holds only lowercase letters,
> digits and hyphens, so no stem key has the `_`. git refuses `..` in a branch name and a `.` at

The convention is deliberate and argued in the research doc (D1 update at :60 and :88-90). It replaces pass 1's `.` marker so that the key keeps the gate's `-` after the date. I traced these consumers, and none breaks:
- `rubric_lines`' regex matches every key form. The new bats case holds the regex to the gate's text and passes. Its coverage of `.pr42` and `.a1b2c3d` comes from literals only (fact-check Claim 36).
- `pathform`'s `NAMECHARS` includes `_`.
- pr-prep's keyword scan (`workflows/pr-prep.md:360-365`) splits branches on `/` and `-` and still finds `-_` names by their branch words.
- `ownfile` is unaffected for loop names. Its suffix-match gap for a non-loop key ending in `-<stem>` is filed in research :166.

Two non-loop branches cannot collide under this key. A stem key also never has `_` after its date's `-`, though a stem may start with `-` there (fact-check Claim 4). So the marker does what it claims.

**Recommendation:** None. The convention is recorded where the rule is stated.

## What Looks Good

- **A1 fixed at the contract level, with a guard.** `<date>-_<branch>` keeps the gate's dated-rubric grouping for both key kinds. The new test copies the gate's regex and `grep -qF`s it against `scripts/lib/rubric-check.sh`, so a change on either side fails. Both suites pass at 40b5fa1d (`bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`: 27/27 ok; output at `/tmp/claude-1000/s/019119643728/scratchpad/api-cons-p2-bats.txt`).
- **`--pr` keyed by PR number** (`.pr<N>`). This closes the cross-fork collision (pass-1 F2 / C1) without touching the branch rule. It also matches the repo's one `pr<N>` precedent.
- **Detached form unified with `.pr<N>`**: both no-branch tails are `.`-led, which git forbids as a branch's first character, so neither can be confused with a branch.
- **Stage steps now link Output Locations** (guard :506, merge :556, Stage 2.5 :1063, :1068; A5). The guard's stale `r*.md` phrase became "glob over the replicate label" (A4). The "stated once, cited elsewhere" claim now holds in the text.
- **Step 1 glosses the encoded placeholder in place** (pass-1 F1), and the build-loop/non-loop split in Step 1 defers to Output Locations, not restating the rule.
- **The no-collision sentence is now true as written.** "Two different reviews" plus "same key continues the same review's files" matches rubric.md's continuation rule.
- **Test names and assertions tightened to what they check:** A6 (`never \`security-reviewer-review\``), A7 (dot-rule comment), A8 (ownfile title and comment on the suffix match), A9 (helpers.bash "taken as newest").
- **Gate-side follow-ups are recorded, not silently dropped.** The research doc's "For the dev cycle" lists the `ownfile` suffix match, slug grouping, the gate lib header, the review-fix-loop.md:49 trigger and the key-from-prose risk, each with its source finding.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Stem-key condition widened to any review of a brief's branch; seven citing sites still scope by "build loop" | Minor | `skills/code-review/SKILL.md:1299-1300` (+ `:113,117,760,1327`, `rubric.md:17-18,28`) | Medium |
| F2 | Two date-stamp sentences left from pass-1 F3 (`:1371` "date-stamped per review", `:126` "same dated file") | Informational | `skills/code-review/SKILL.md:126, 1371` | High |
| F3 | `-_` is a new separator in report names; no consumer breaks | Informational | `skills/code-review/SKILL.md:1306-1321` | High |

## Overall Assessment

The pass-1 fixes are correct, and they bring the contract in line with its consumers:
- The non-loop key now satisfies the gate's dated-rubric reader, and a test pins this to the gate's own text.
- `--pr` reviews no longer collide across forks.
- The no-collision claim states what the key guarantees.
- The stage steps cite the one rule.
- Pass-1 F1, F2, F4, F5 and F8 are closed. F3 is closed for the rubric.md text the rubric carried.

This pass introduces no breaking change for any consumer I traced (`ownfile`, `rubric_lines`/`landings.sh`, `pathform`, pr-prep's rubric glob and keyword scan, review-fix-loop's Step 1 delegation). The one new inconsistency is F1, a terminology gap. The A2 fix defined the stem-key case by a brief's `Branch:` line, which also covers hand-run reviews. The explanatory clauses elsewhere still say "build loop", and a hand-run reviewer could misread them about when new files start. F1 and F2 are one-line wording fixes inside the brief's Paths.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-15-critic-report-names.md, structured per the api-consistency-reviewer skill.
- Answered: yes
- Out of scope: commit 4fc5f9ac's unchanged text, except where a fix depends on it (SKILL.md:126, :1371 under F2). Pass-1 F6 (architecture-review's "most recent" lookup, rubric C15) was not in this pass's fix set and is not re-filed. Gate code (`scripts/`) and `workflows/` are named only as consumers.
- Escalate: nothing
