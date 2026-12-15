# Security Review — fix/fact-check-report-names (loop pass 1)

Commit: cdecb6a6
**Scope:** branch diff `git diff main...HEAD` (skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/code-fact-check-format.bats, test/skills/code-review-factcheck-replication.bats, research doc)
**Date:** 2026-12-14
**Based on:** docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md (k=1); threat model S1/H1 from docs/constraints.md on main, as pasted in the brief

## Trust Boundary Map

The diff changes instructions (prose an orchestrating agent executes), not code. The security-relevant surface is the file I/O those instructions direct: how a report path is built from the branch name, and which files the stale-replicate guard deletes in a git-tracked, shared `docs/reviews/` directory.

```
B1 (moved): [branch name, from git]          → [slug: "/" → "-", by the orchestrating agent] → [report path under docs/reviews/]
B2 (moved): [files in docs/reviews/ matching the guard's r* glob, written by other reviews/sessions] → [stale-replicate guard: Commit: match] → [delete / overwrite]
B3:         [replicate reports on disk]      → [consumer filter: this review's name + Commit: = HEAD] → [merge step, rubric ✅ cross-check]
```

```
S1: branch name                         — runtime-mutable (any session creates branches) — trusted for naming files of this review;
                                          UNTRUSTED as an identity key (not injective: slug can collide or prefix-match another review's slug)
S2: other reviews' files in docs/reviews — runtime-mutable (concurrent sessions, inherited via git) — UNTRUSTED for read-as-own-evidence
                                          and for delete decisions; must be filtered by name and Commit:
S3: current HEAD short SHA              — request-time (git) — trusted for the Commit: comparison
S4: date (YYYY-MM-DD)                   — code-constant format — trusted
```

What enters from outside the review: other reviews' report files (S2), and a branch name (S1) the review turns into a path. The diff's assumption is that `<date>-<branch-slug>` uniquely identifies one review, so a glob built from it touches only that review's files. That holds for equality but not for the `-r*` glob, which treats any slug that starts with this slug plus `-r` as its own.

## Findings

#### Stale-replicate guard glob reaches another branch's reports when one slug is a prefix of the other plus `-r`

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md:501-510`
**Boundary:** B2, S1
**Move:** #11 (enumerate bypasses for every guardrail), #4 (TOCTOU / concurrent sessions)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim):

```
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md`, whose
   `Commit:` line does not match the current HEAD
...
   rubric-selection failure class). Replicates with another date or branch slug belong to
   other reviews: never delete, overwrite or read them.
```

On the same date, the guard's glob for branch `feat/interview-profile`, which is `code-fact-check-report-2026-12-14-feat-interview-profile-r*.md`, also matches the merged report `...-feat-interview-profile-run2.md` and the replicates `...-feat-interview-profile-run2-r1.md` of branch `feat/interview-profile-run2`. That pair is real: both branches were merged to main (from `git log main --merges`). Those files carry the other branch's HEAD in `Commit:`, so the guard as written classifies them stale and deletes them. If that review is running at the same time, it then loses its merged report or replicates partway through. A missing replicate drops it to k=2 or triggers the "fewer than two" checkpoint. A missing merged report means the Stage 3 ✅ cross-check reads nothing for that review. The concurrency is between honest sessions, which S1 keeps in scope. The next sentence ("Replicates with another date or branch slug ... never delete") forbids exactly this deletion, but nothing in the glob or the procedure enforces it. An agent that runs the glob it was given and checks only `Commit:` breaks that sentence without noticing. The same over-match reaches the readers: rubric.md:320 tells the ✅ cross-check to read "this review's `code-fact-check-report-<date>-<branch-slug>-r*.md`" filtered by `Commit:`. The `Commit:` filter does exclude the other branch's files there, so the read side only depends on that filter, and nothing is lost. Fact-check claim "new bats regex misses forms like -r{1,2,3}.md" is unrelated, but the bats test likewise checks only that the names are present, not that the glob is anchored.

**Recommendation:** Anchor the replicate pattern to digits: `code-fact-check-report-<date>-<branch-slug>-r[1-3].md`, or "`-r<N>.md` with N = 1, 2 or 3", in the guard and in rubric.md:320. Then state the "match the whole name; a longer slug is another review" rule next to the pattern instead of only as a separate prose prohibition. Optionally add a bats assertion that the guard's pattern has no bare `-r*`.

#### Branch-slug mapping is not injective (`feat/x` and `feat-x` share every report name)

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1283-1291`; `skills/code-review/references/rubric.md:9-11`
**Boundary:** B1, S1
**Move:** #1 (trust boundaries: per-consequence trust of S1)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim):

```
rubric this review writes (the date, and the branch name with `/` replaced by `-`, per
```

Branches `feat/x` and `feat-x` reviewed on the same date write the same fact-check file names and the same rubric name. The rubric already has this property (inherited, not introduced), and this diff extends it to five more files. The probability is low because branch names in this repo use one `/` convention. The text also gives no rule for what happens on a collision. No historical pair was checked for this exact collision. Recorded for awareness, since fixing it would mean changing the rubric's shared naming scheme too.

**Recommendation:** None required now. If ever needed, do it in rubric.md's slug definition so every report keeps one name scheme.

#### Slug interpolated into a shell glob for deletion (out of scope (constraints S1))

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:501-503`
**Boundary:** B1, B2
**Move:** #2 (implicit sanitization assumption)
**Confidence:** Low
**Legibility-target:** for-orchestrator-synthesis

Evidence (verbatim):

```
   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md`, whose
```

Git ref names forbid space, `*`, `?`, `[`, `\`, `~`, `^`, `:` and `..`, but allow `{ } $ ; & | ( ) ' "` and backtick. If an agent pastes the slug unquoted into an `rm`/`ls` command, a branch named with brace or `$` characters would widen the glob or run a substitution. Only a deliberately crafted branch name reaches this, which is out of scope (constraints S1). It is noted once and not counted toward any HALT.

**Recommendation:** None required. CLAUDE.md's argv/quoting rule already covers it.

## Untested bypass candidates

Every candidate for the stale-replicate guard (move #11) was traced statically:

1. Prefix slug plus `-r…` (e.g. `-run2`, `-rework`, `-refactor`): traced and matched by the glob. This is Finding 1.
2. Same slug from `/` vs `-` branch names: traced, and the names collide. This is Finding 2.
3. Old fixed-name files (`code-fact-check-report-r1.md` etc., still on main in `docs/reviews/`): traced. The new glob requires `<date>-` after `report-`, so it does not match them, and the new consumers do not read them. Cleared.
4. Replicate with no `Commit:` line from another review: the "no Commit: ⇒ stale, delete" rule applies only to files the glob matched, so it is in scope only through candidate 1. Covered by Finding 1.

No candidate went untested. Candidate 1 was only traced statically: no live loop pass was run.

## Endorsement Claims

- **Claim:** No path in `skills/code-review/SKILL.md` or `references/rubric.md` on this branch still names a fixed (per-repo) fact-check report file.
  **Location:** `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`
  **Evidence:** read-static
  **Verified:** the diff hunks at SKILL.md:451, 495, 502, 551, 1053, 1058, 1265-1269 and rubric.md:320, plus the fact-check report's Verified row for the same claim and the new bats test's regex.
  **Not verified:** `workflows/review-fix-loop.md` and `patterns/orchestrated-review.md` mentions of fact-check report paths. Also `skills/code-fact-check/SKILL.md`'s standalone output name, which is unchanged on purpose.
  **route: code-fact-check**

- **Claim:** The narrowed guard no longer deletes other branches' replicates whose slug does not begin with this review's `<date>-<branch-slug>-r`. Fixed-name legacy replicates are included in that.
  **Location:** `skills/code-review/SKILL.md:501-510`
  **Evidence:** read-static
  **Verified:** the glob text `code-fact-check-report-<date>-<branch-slug>-r*.md` against the file names listed in `docs/reviews/`.
  **Not verified:** how an orchestrating agent actually expands the glob at run time (no loop pass was executed). Prefix-colliding slugs are a stated exception (Finding 1).

- **Claim:** No gate script reads these report names, so the rename does not change any H1-bound gate's inputs.
  **Location:** `scripts/build-loop.sh`, `scripts/lib/`
  **Evidence:** read-static (taken from the fact-check report's Verified row, not re-run)
  **Verified:** fact-check report statement "gate code (scripts/build-loop.sh, scripts/lib/) reads none of these names".
  **Not verified:** `hooks/` and `scripts/health-check.sh` were not grepped for `code-fact-check-report`.
  **route: code-fact-check**

## Primitive sweep

Primitive: file delete/overwrite in docs/reviews/ (path construction from a branch slug)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:501-510` (stale-replicate guard: delete/overwrite) | S1 slug, S2 files on disk, S3 HEAD | `Commit:` ≠ HEAD, glob `-r*` | Finding 1 (prefix over-match) |
| `skills/code-review/SKILL.md:495` (replicate write path) | S1, S4 | exact name `-r<N>` | cleared: exact name, overwrite of this review's own file is intended |
| `skills/code-review/SKILL.md:451` (k=1 loop-pass write of merged report) | S1, S4 | exact name | cleared: rewrite in place is the stated design (SKILL.md:1289-1290); Finding 2 covers collisions |
| `skills/code-review/SKILL.md:551` (merged report write) | S1, S4 | exact name | cleared: same as above |
| `skills/code-review/SKILL.md:1053` (submitted-claims write) | S1, S4 | exact name | cleared: same as above |
| `skills/code-review/SKILL.md:1058` (append to merged report) | S1, S4 | exact name | cleared: same as above |
| `skills/code-review/references/rubric.md:320` (read for ✅ cross-check) | S1, S2, S3 | glob `-r*` + `Commit:` = HEAD | cleared for reads: the `Commit:` filter excludes the prefix-colliding branch's files; share the fix from Finding 1 |
| `test/skills/code-review-factcheck-replication.bats:66-75` | code-constant paths | n/a | cleared: grep only, no I/O beyond read |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Stale-replicate guard `-r*` glob deletes a prefix-slug branch's reports | Medium | B2, S1 | `skills/code-review/SKILL.md:501-510` | Medium |
| 2 | Branch-slug mapping not injective (`feat/x` vs `feat-x`) | Informational | B1, S1 | `SKILL.md:1283-1291`, `rubric.md:9-11` | High |
| 3 | Slug unquoted into a deletion glob (out of scope (constraints S1)) | Informational | B1, B2 | `SKILL.md:501-503` | Low |

## Overall Assessment

The change does what it sets out to do. Per-review names stop parallel reviews of different branches from overwriting one another's fact-check reports, and the guard no longer deletes other branches' replicates in general. There is one gap that can be fixed in place. The guard's `-r*` glob is wider than "this review's replicates" and matches any branch whose slug extends this one with `-r…`. A pair like that (`feat/interview-profile` / `feat/interview-profile-run2`) exists in this repo's merge history, so on a shared date one review can delete another's merged report and replicates. Anchoring the pattern to `-r[1-3].md` in the guard and in rubric.md:320 closes it. Nothing here is architectural, and no HALT pattern applies. No findings remain within the code paths read beyond the above. Endorsement claims are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-14-fix-fact-check-report-names.md (in the worktree), structured per the security-reviewer skill.
- Answered: yes. The report is saved with trust boundary map, findings, bypass candidates, endorsements, primitive sweep, summary and assessment.
- Out of scope: hostile branch names (S1); prose-accuracy items already in the fact-check report (20 vs 25 eval reports, "one statement of those names"); skills/code-fact-check/SKILL.md (deliberately unchanged).
- Escalate: Finding 1 (Medium). Anchor the replicate glob to `-r[1-3].md` in SKILL.md:502 and rubric.md:320 before merge.
- Decisions I made: rated Finding 1 Medium under the floor rule (a named mechanism, reachable through honest concurrent sessions) and put the low likelihood in Confidence. I treated the agent-executed prose as the "code" under review.
