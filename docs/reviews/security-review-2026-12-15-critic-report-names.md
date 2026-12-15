Commit: 40b5fa1d

# Security Review — fix/critic-report-names, pass 2 (40b5fa1d)

**Scope:** partial, `git diff 4fc5f9ac..40b5fa1d -- . ':!docs/reviews'` (6 files: skills/code-review/SKILL.md, skills/code-review/references/rubric.md, the research doc, test/skills/code-review-report-names.bats, test/skills/code-review-format.bats, test/skills/helpers.bash). 4fc5f9ac and 435b9d65 are context only, not under review.
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary (k=1 loop pass), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md`; pass-1 security report at 435b9d65
**Threat model:** `git show main:docs/constraints.md`, H1 and S1. A deliberately hostile branch, loop or commit is out of scope. Honest slips, concurrency between sessions and outside parties' text stay in scope.

## Pass-1 F1 check (`--pr` key)

**Fixed for the path it named.** Pass 1 found that a `--pr` review keyed on the fork's head branch, so two PRs from `patch-1` would share every report name. 40b5fa1d keys a `--pr <N>` review on `.pr<N>` (`SKILL.md:1309-1310`). That form is unique per base repo, and it cannot equal a branch key or a detached key:
- A temp-repo probe ran `git check-ref-format --branch`. It refused `.pr42` and `.a1b2c3d` and accepted `pr42`, `_x` and `a_b`. An encoded branch therefore never starts with `.`, and `p` and `r` are not hex.
- It keeps the gate's dated-rubric pattern (bats test 8 ok).
- It passes `pathform` (probe: `pathform docs/reviews/code-review-rubric-2026-12-15-_.pr42.md` → pass; NAMECHARS includes `_`).
- Step 1's loop-pass lookup applies only "with none of the flags above" (`SKILL.md:111`), and `--pr` is one of those flags, so Step 1 never has to derive a `--pr` key.

There is one residual. The new brief route (`SKILL.md:1299-1300`) is checked first and matches on "the branch under review", so a `--pr` review can still be keyed by a head branch name. That is Finding 1. The pass-1 recommendation to add `--pr` to the non-collision bats case was done, but with hard-coded literals (Finding 2).

## Trust Boundary Map

```
B1: [local branch name / --pr <N> / detached HEAD SHA]          → [non-loop key rule, SKILL.md:1306-1311]          → [docs/reviews/<kind>[-r<N>]-<date>-_<…>.md: write, overwrite, stale-replicate delete]
B2 (new): [open brief's `Branch:` line, docs/working/briefs/*.md] → [brief route, SKILL.md:1299-1300: key = stem] → [loop-owned docs/reviews/<kind>-<stem>.md: write, overwrite, delete] → [gate ownfile, dev-cycle-read.sh:1049-1053]
B3: [rubric file names under docs/reviews/]                     → [gate reader rubric_lines, rubric-check.sh:291 grouping by DATE-SLUG] → [merge-gate advisory lines; digest 6b (landings.sh:91)]
B4: [git-tracked docs/reviews/ rubric `Commit:` stamp]           → [Step 1 ancestor check, SKILL.md:110-126]       → [loop-pass review scope]
```

Input-source classification:

```
S1: local branch name                   — request-time (owner or same-uid loop) — trusted for availability; for path
                                          sinks only git's ref rules filter it (shell metacharacters allowed: pass-1 F2,
                                          out of scope, unchanged here)
S2: PR head branch name (--pr)          — request-time, outside party (fork author) — UNTRUSTED for key selection and
                                          uniqueness; honest name reuse is in scope (constraints S1)
S3: PR number (--pr <N>)                — request-time, operator-typed, assigned by the forge — trusted for uniqueness
                                          within one base repo
S4: brief stem                          — runtime-mutable (dev-cycle writes it); grammar YYYY-MM-DD-[a-z0-9-]+
                                          (isbrief, dev-cycle-read.sh:225-226) — trusted for path sinks within the grammar
S5: brief `Branch:` line                — runtime-mutable, agent-written — trusted to name the loop's own branch;
                                          NOT a uniqueness guarantee (nothing checks two open briefs name different branches)
S6: docs/reviews/ files (rubric stamp, replicates) — runtime-mutable, agent-written, inherited by worktrees —
                                          untrusted for scope narrowing and for being "this run's"
S7: review date, HEAD short SHA         — environment / git — trusted (all sinks)
S8: the branch's scripts/lib/rubric-check.sh text — code under test — trusted for the test only (H1 interim exception Q-149 [2])
```

40b5fa1d changes skill prose, a design doc and tests. It changes no gate code. For security it changes two things. First, the non-loop key marker moves from `.` to `-_`, and `--pr` gets its own form (B1, B3). Second, it adds a second way to recognise a build loop: a brief's `Branch:` line (B2). That route lets a branch name select another review's key. When the name comes from an outside party (S2), it reopens the collision class from pass-1 F1 by a different route.

## Findings

#### 1. The new `Branch:` route comes before the `.pr<N>` form, so a `--pr` review whose head branch matches an open brief takes the loop's stem key

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:1299-1311`
**Boundary:** B2 (S2, S5)
**Move:** #1 (trust per consequence), #5 (invert what the rule prevents), #11
**Confidence:** Medium on the mechanism (it rests on how an agent reads the two bullets' precedence); Low on likelihood (`--pr` is rare here and a fork must reuse a loop's exact branch name)
**Legibility-target:** for-author

Evidence (SKILL.md:1299-1300, 1306, 1309-1310):
```
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review), the
…
- **Otherwise**: `<date>-_<branch>`, the review's date, then `-_`, then the branch under
…
  `security-review-2026-12-15-_feat-x.md`. A `--pr <N>` review uses `.pr<N>` in place of the
  branch (`2026-12-15-_.pr42`), since head branches repeat across forks, and a review with no
```
(excerpts of one list, lines 1299-1311, read in full)

The `.pr<N>` form sits inside the **Otherwise** bullet, and the brief route is checked first. For a `--pr` review, "the branch under review" is the PR's head branch, a name an outside party chose (S2). The pass-1 fix rests on the fact that head branch names repeat across forks. If a fork's head branch shares its name with an open brief's `Branch:` line, the brief route matches, and the review takes the loop's `<stem>` key:
- It overwrites the loop's rubric, the record rubric.md calls the only durable one, and rewrites its `Commit:` stamp.
- Its stale-replicate guard deletes the loop's `-r1/-r2/-r3-<stem>.md` replicates, whose `Commit:` lines differ (`SKILL.md:503-510`).

This is the pass-1 F1 collision reached by a different route: an honest name reuse by an outside party, in scope under constraints S1. It stays Low for the reason pass 1 gave. The overwrite reaches loop files only when the `--pr` review runs in the loop's worktree. The gate does not read files a `--pr` review writes elsewhere. If an overwritten rubric were committed on the loop's branch, the next loop pass's ancestor check (`SKILL.md:119-120`) would probably reject the PR's foreign stamp and fail wide to full scope. The loss is to the audit record, not to merge control.

**Recommendation:** make the brief route explicitly not apply under `--pr`: "a `--pr <N>` review always uses `.pr<N>`, even when a brief names its head branch". Or match on the checked-out local branch, not "the branch under review". One sentence at `SKILL.md:1300` fixes it. A bats grep for the precedence sentence would hold it.

#### 2. The new gate-parity test pins the `--pr` and detached forms as literals, not as the skill states them

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:371-381` (test 8), `:344-345` (test 6)
**Boundary:** B3
**Move:** #11 (bypasses of a guardrail the diff adds)
**Confidence:** High (fact-check Claim 36, mutations M2 and M3)
**Legibility-target:** for-orchestrator-synthesis

Evidence (code-review-report-names.bats:375-376, excerpt; the loop runs to :380):
```
  for k in 2026-12-15-critic-report-names "$(branch_key 2026-12-15 feat/x)" \
    "$(branch_key 2026-12-15 main)" 2026-12-15-_.pr42 2026-12-15-_.a1b2c3d; do
```
Test 8 is a guard. If a key form the skill writes does not match `rubric_lines`' pattern, the gate reads every dated rubric for that review, and the digest's landings section (`landings.sh:91`) prints an older rubric's Carried reds as open. That was pass-1 architecture A1, and the commit message says this test holds it. For branch keys the test derives the form from `branch_key`, and test 5 holds `branch_key` to the skill's worked examples. The `.pr42` and `.a1b2c3d` forms are typed literals. Neither test 5 nor test 8 reads them from the skill. The fact-check's mutations M2 and M3 changed the skill's `--pr` or detached form to one the gate's pattern misses, and no test failed. No security property breaks today: both current forms match (test 8 ok, run here). The guard just covers less than its name ("every key form") says. That matters for the next edit to `SKILL.md:1309-1311`.

**Recommendation:** extract the `--pr` and detached examples from Output Locations (they sit in backticks at `SKILL.md:1310`) and feed them to test 8, as test 5 does for branch keys. Or rename the test to say it covers the forms it lists.

## Untested bypass candidates

Move #11, for the guardrails this commit adds or restates: the "Two different reviews never share a name" rule (`SKILL.md:1313-1322`), the brief route's `Branch:` match, and bats test 8.

Tested (not listed):
- `--pr` head named like a brief's `Branch:`: traced; this is Finding 1.
- A branch beginning `_` (`_x`): git accepts it and the key is `<date>-__x`. It stays distinct from stem keys, because SLUG (`dev-cycle-read.sh:225`) has no `_`.
- A stem with a leading hyphen after the date (`2026-12-15--foo`, allowed by SLUG; fact-check Claim 4): its gate slug is `-foo`. A non-loop slug starts with `_`, so the gate keeps them apart.
- `.pr<N>` against `.<sha>`: `p` and `r` are not hex. The research doc's wording "a PR number is not hex" (:89) is wrong, but the property holds (fact-check Claim 5b).
- The skill's `--pr` or detached form changed to one the gate misses: tested by the fact-check's mutations; this is Finding 2.

Not tested:
- **Two open briefs whose `Branch:` lines name the same branch.** The brief route then gives two candidate keys, and the skill does not say which wins. I did not check whether dev-cycle refuses a duplicate `Branch:` across open briefs. That needs `scripts/dev-cycle.sh`'s brief writer and `build-loop.sh`'s brief reader, which were not read for this pass.
- **A non-loop review run in another checkout (for example main's) of a branch an open brief names.** It now takes the stem key, so its files there carry loop-owned names. If such a file reached main before the loop merged, the loop's file would be M rather than A, and `ownfile` would refuse the self-merge. That fails closed but costs liveness. Not traced through `build-loop.sh srules`.
- **Case-only branch differences on a case-insensitive checkout** (carried from pass 1): needs a case-insensitive file system.

## Endorsement Claims

- **Claim:** The `.pr<N>` and detached `.<sha>` key bodies are names git refuses as a branch, so neither can equal a `<date>-_<encoded branch>` key.
  **Location:** `skills/code-review/SKILL.md:1309-1311, 1318-1320`
  **Evidence:** executed
  **Verified:** a temp-repo probe ran `git check-ref-format --branch`: it refused `.pr42` and `.a1b2c3d` and accepted `pr42`, `_x` and `a_b`.
  **Not verified:** the brief route's precedence under `--pr` (Finding 1), and git versions other than the one installed.
  **route: code-fact-check**

- **Claim:** Every key form bats test 8 lists matches the gate's dated-rubric regex. The regex is byte-held to `scripts/lib/rubric-check.sh:291`, and the date group reads the review's date.
  **Location:** `test/skills/code-review-report-names.bats:371-381`; `scripts/lib/rubric-check.sh:291`
  **Evidence:** executed
  **Verified:** `bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats` → 27/27 ok (test 8 is this claim). Output: `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/sec-bats.txt`. I also confirmed the regex text at rubric-check.sh:291 with `grep -F`.
  **Not verified:** the skill's own `--pr` and detached forms, which the test types as literals (Finding 2).
  **route: code-fact-check**

- **Claim:** Non-loop keys under the new marker pass the gate's `pathform`, so the `_` does not trip the strict self-merge path rule (`build-loop.sh:1633`) or print as `?` through `showpath`.
  **Location:** `scripts/lib/dev-cycle-read.sh:208-217`
  **Evidence:** executed
  **Verified:** I sourced the lib and ran `pathform` on `docs/reviews/code-review-rubric-2026-12-15-_feat..x.md` and `…-_.pr42.md`: both pass. NAMECHARS (:208) holds `_`.
  **Not verified:** `build-loop.sh:1950`'s inline copy of the same check (read-static: the same NAMECHARS regex), and readers outside `scripts/`.

- **Claim:** No stem key holds `_`, so a brief key and a non-loop key cannot share a name.
  **Location:** `skills/code-review/SKILL.md:1317-1318`; `scripts/lib/dev-cycle-read.sh:225-226`
  **Evidence:** read-static plus executed (bats test 6, no duplicates across kinds × labels × keys)
  **Verified:** `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` and `isbrief` read, and test 6 passed.
  **Not verified:** whether every brief writer goes through `isbrief`. dev-cycle's step that creates briefs was not read.
  **route: code-fact-check**

- **Claim:** Test 8's new body passes the copied regex and the repo path to `grep -qF --` and `[[ =~ ]]` as arguments. It starts no shell that re-parses a value.
  **Location:** `test/skills/code-review-report-names.bats:371-381`
  **Evidence:** read-static
  **Verified:** the whole test read.
  **Not verified:** `scripts/hermeticity-lint --root .` and `scripts/confine-tests.sh --probe` were not run by this review.

## Primitive sweep

Primitive: path construction from a branch name, PR number or stem into docs/reviews/ (write, overwrite, delete). Call sites changed by 40b5fa1d:

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:1299-1305` (brief route) | S4, S5, S2 under `--pr` | stem grammar; gate `ownfile` | Finding 1 (`--pr` head can select a loop's key) |
| `skills/code-review/SKILL.md:1306-1311` (non-loop key, `.pr<N>`, detached) | S1, S3, S7 | git ref rules | cleared: pass-1 F1 fixed (Endorsement 1); pass-1 F2 metacharacters unchanged, out of scope (constraints S1) |
| `skills/code-review/SKILL.md:110-121` (Step 1 rubric lookup → scope) | S1 via key, S6 stamp | ancestor check, fall back to full; not used with `--pr` | cleared: the marker changed only |
| `skills/code-review/SKILL.md:503-510` (stale-replicate delete) | key, S6 | exact three names, `Commit:` mismatch | cleared for this commit (wording only); its target set follows the key, so it shares Finding 1 |
| `skills/code-review/SKILL.md:556, 1063, 1068` (merged report, submitted claims) | key | key rule | cleared: added a citation only |
| `skills/code-review/references/rubric.md:9-12` (rubric save) | key | key rule | cleared: example updated |
| `test/skills/code-review-report-names.bats:310` (`branch_key`), `:344-345` | literals | n/a | cleared: test fixtures |
| `test/skills/helpers.bash:93-99` (`latest_rubric`, comment only) | glob in test | n/a | cleared: comment change, test-only |

Primitive: process exec

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/code-review-report-names.bats:373` (`grep -qF -- "$re" …`) | literal, S8 | argv, `--` | cleared (Endorsement 5) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Brief route (`Branch:` line) comes before `.pr<N>`, so a fork PR head named like a loop branch takes the loop's stem key and overwrites or deletes its reports | Low | B2 | `skills/code-review/SKILL.md:1299-1311` | Medium (mechanism) / Low (likelihood) |
| 2 | Gate-parity test pins `--pr` and detached forms as literals; a skill-side change to them fails no test | Informational | B3 | `test/skills/code-review-report-names.bats:371-381` | High |

## Overall Assessment

40b5fa1d fixes pass-1 F1 for the path it named. `.pr<N>` is unique per base repo, cannot be a branch or detached key, matches the gate's rubric pattern and passes `pathform`. The `-_` marker adds no gate incompatibility: NAMECHARS includes `_`, and every key form keeps the `-` after the date. The commit opens one new seam. The brief route it adds, keyed on a brief's `Branch:` line, is checked before the `.pr<N>` form, so an outside party's head branch name can still choose a key. A one-sentence precedence fix at `SKILL.md:1300` closes it. Finding 2 is a coverage gap in the new guard test, not a live problem. Neither finding is above Low. Within the code paths read there are no further findings. Endorsements 1-3 were executed. Endorsements 4 and 5 are scoped read-static claims, pending execution verification. Pass-1 F2 (out of scope) and F3 (design-accepted scope narrowing) are unchanged by this commit. F4 is now recorded in the research doc's "For the dev cycle" section.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-15-critic-report-names.md, structured per the security-reviewer skill.
- Answered: yes
- Out of scope: 4fc5f9ac's original change and 435b9d65 (context only); pass-1 F2 (a hostile PR head branch name, constraints S1); gate code under scripts/ (read for context, outside the brief's Paths).
- Escalate: nothing
