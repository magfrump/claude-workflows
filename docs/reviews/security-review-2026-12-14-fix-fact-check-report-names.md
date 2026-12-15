Commit: 8f66744b

# Security Review — fix/fact-check-report-names (final pass, full branch)

**Scope:** `git diff main...HEAD` (cdecb6a6, 2e0e581a, 8f66744b); security-relevant files: `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/code-fact-check-format.bats` (comment only). `docs/reviews/*` and `docs/working/*` are review/plan artifacts and were not treated as executable surface.
**Date:** 2026-12-14
**Based on:** code-fact-check replicates `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r{1,2,3}.md` (k=3, final pass) as summarised in the orchestrator brief; pass-1 rubric `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md`.
**Threat model:** `docs/constraints.md` on main, S1 (gates defend against honest slips by a same-uid loop, not a hostile one) and H1, as pasted in the brief.

## Trust Boundary Map

```
B1: [git-tracked docs/reviews/ files inherited by a worktree (other branches' / earlier runs' reports)] → [stale-replicate guard: exact name + Commit: line match] → [delete/overwrite, or read as this run's replicate]
B2: [branch name (refname, same-uid author)] → [slug derivation: "/" → "-"]                         → [file path an agent writes, deletes or reads under docs/reviews/]
B3: [replicate / merged report contents]      → [Stage 3 rule-4 cross-check, Commit: filter]        → [rubric ✅ rows]
```

The diff changes no boundary's location; it changes the *names* B1 and B2 resolve to, and narrows the B1 deletion set from a `-r*` glob (pass 1) to three exact names (2e0e581a).

Input-source classification:

```
S1: other reviews' report files in docs/reviews/ — runtime-mutable (any merge to main) — UNTRUSTED as "this run's" data for read sinks; their existence is trusted (must not be deleted)
S2: branch name → <branch-slug>                  — runtime-mutable (any same-uid session) — trusted for naming under S1; UNTRUSTED toward shell-string interpolation (valid refnames may contain `$(`, `{`, `,`)
S3: <date>                                       — request-time (wall clock)             — trusted (all sinks); collision-relevant only
S4: current HEAD short SHA                       — request-time                          — trusted (all sinks)
```

What crosses: files written by other reviews (S1) enter a worktree through git; the guard decides by name (S2+S3) and `Commit:` (S4) whether they are this run's to delete or read. The diff assumes `<date>-<branch-slug>` is unique per review; it is not (Finding 1). No code in `scripts/` or `hooks/` reads any of these names (fact-check: "gate code reads none of these names"), so no gate consumes these files.

## Findings

#### 1. Exact per-review names still collide across branches, so the guard can delete another review's report

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:501-510` (guard), `skills/code-review/SKILL.md:1285-1293` (naming rule, "a review never renames, moves or deletes another review's reports"); slug rule `skills/code-review/references/rubric.md:9-11`
**Boundary:** B1, B2
**Move:** 11 (bypass enumeration on the guard), 4 (check/use across sessions)
**Confidence:** High (mechanism); Low (likelihood)
**Legibility-target:** for-author

Evidence:
```
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r1.md`, `-r2.md`
   or `-r3.md` (those three names exactly, never a `-r*` glob: ...
```
```
name with `/` replaced by `-`.
```
```
it updates the rubric; a new date or branch means new files, and a review never renames,
moves or deletes another review's reports.
```

The guard's exactness fix closes the `-r*` over-match, but the name space itself is not injective: (a) branch `fix/foo-r1`'s merged report `code-fact-check-report-<date>-fix-foo-r1.md` is byte-identical to `fix/foo`'s r1 replicate name (confirmed 3/3 by the final fact-check); (b) `feat/x` and `feat-x` produce the same slug for every file (pass-1 C3). If either pair is reviewed on the same date and one has merged to main before the other's worktree is created or updated, the second review's guard finds a file under its own exact name with a foreign `Commit:` and deletes it, and that deletion lands on main at merge. This is an honest-slip/concurrency path (in scope under S1), but the impact is loss of a review artifact from the working tree (recoverable from git history) and no gate, hook or script reads these files; the Commit filter at rule 4 (`rubric.md:320-323`) prevents a foreign report from being *read* as this run's unless both branches sit at the same HEAD. No security property (gate integrity, H1, a trust decision) is violated, so the Medium floor rule does not apply; it is a data-retention defect that contradicts the skill's own "never deletes another review's reports" sentence.

**Recommendation:** Either make the slug injective for these files (e.g. a separator the slug cannot produce, such as `code-fact-check-report-<date>--<branch-slug>--r1.md`, or encode `-` in the slug) or soften the guard to "overwrite only; rename a foreign-Commit file aside rather than delete" and drop the absolute "never deletes" sentence. Deferring with C3 is reasonable given the impact.

#### 2. Branch slug reaches agent-composed shell commands unquoted; valid refnames can carry `$(…)` and braces

**Severity:** Informational — out of scope (constraints S1) for crafted names
**Location:** `skills/code-review/SKILL.md:495-510`, `:553`, `:1055`, `:1060`; `skills/code-review/references/rubric.md:9-11`
**Boundary:** B2
**Move:** 2 (implicit sanitization assumption), 12 (path-construction sweep)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence (executed: `git check-ref-format --branch`):
```
OK fix/a{b,c}
OK fix/$(x)
BAD fix/a*b
BAD fix/a[b]
BAD fix/a..b
```

Refname rules exclude `*`, `?`, `[`, `..` and spaces, so the slug cannot path-traverse or glob-expand, and pass-1 C6 (unquoted slug in a glob) is now moot because the guard names exact files. But `$(…)` and `{a,b}` survive into the slug, and the skill gives agents no quoting instruction when they compose `rm`/`cat` commands from the path. Exploiting this needs a deliberately crafted branch name, which S1 places out of scope; an honest branch name with these characters is implausible. The same exposure predates this diff for the rubric name.

**Recommendation:** No action required under S1. If foreign-author hardening lands (2027Q1), add one line telling agents to pass report paths as quoted argv.

## Untested bypass candidates

Guard (move 11) candidates enumerated: (1) `-r*` prefix over-match `fix-foo-retry` — tested, closed by exact names (bats `no fact-check report is saved under a fixed, per-repo name` passes at HEAD, 19/19). (2) Merged-vs-replicate name collision `fix/foo-r1` — tested by reading, Finding 1. (3) Slug aliasing `feat/x` vs `feat-x` — tested by reading, Finding 1. (4) Same-HEAD foreign file passing the Commit filter — traced by reading only; reachable only in combination with (2)/(3) at a shared commit (e.g. two branches cut from the same main commit with no commits yet). Not executed: no fixture exercises the guard as an agent would run it, since the guard is prose instructions, not code.

## Endorsement Claims

- **Claim:** The stale-replicate guard's deletion set is the three names `…-<branch-slug>-r1.md`, `-r2.md`, `-r3.md` and contains no `<branch-slug>-r*` pattern anywhere under `skills/code-review`.
  **Location:** `skills/code-review/SKILL.md:501-510`; `test/skills/code-review-factcheck-replication.bats:66-80`
  **Evidence:** executed
  **Verified:** `bats test/skills/code-review-factcheck-replication.bats` → 19/19 ok at 8f66744b; the test greps `-F '<branch-slug>-r*'` over `skills/code-review` and fails on a hit. Fact-check (3/3) reports the test fails on the cdecb6a6 skill files.
  **Not verified:** how an executing agent renders those names into a shell command (the guard is prose; no harness runs it).
  **route: code-fact-check**
- **Claim:** Every Stage 1/2.5/3 write and read site in the diff names the per-review form (`<date>-<branch-slug>`), and no fixed `code-fact-check-report.md`/`-r<N>.md`/`submitted-claims.md` name remains in `skills/code-review`, `workflows` or `patterns`.
  **Location:** `skills/code-review/SKILL.md:451,495,502,553,1055,1060,1267-1271`; `skills/code-review/references/rubric.md:320`
  **Evidence:** executed
  **Verified:** grep over skills/workflows/patterns (above) and the bats fixed-name test.
  **Not verified:** `skills/code-fact-check/SKILL.md:477` still names fixed `code-fact-check-report.md` for standalone runs (deliberate per brief); a standalone run inside a code-review worktree is not read by code-review under the new names.
  **route: code-fact-check**
- **Claim:** No script or hook in `scripts/` or `hooks/` reads a fact-check report by name, so the rename changes no gate's input (H1 unaffected).
  **Location:** `scripts/`, `hooks/`
  **Evidence:** read-static
  **Verified:** grep for `code-fact-check-report|code-fact-check-submitted` returned no hits in `scripts/` or `hooks/`; agrees with the fact-check.
  **Not verified:** gates invoked from outside this repo (e.g. `~/.claude` installed copies) that might read the old fixed names.

## Primitive sweep

Primitive: file path construction + delete/overwrite/read (agent-executed, from slug S2)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:501-510` (delete stale replicates) | S1, S2, S3, S4 | exact names + Commit match | Finding 1 (collision deletes foreign report); Finding 2 (unquoted slug, out of scope) |
| `skills/code-review/SKILL.md:495` (replicate write) | S2, S3 | none needed (own file) | Finding 1 (can overwrite a colliding foreign file) |
| `skills/code-review/SKILL.md:451` (k=1 loop-pass merged write) | S2, S3 | none | Finding 1 (same collision class, no guard runs) |
| `skills/code-review/SKILL.md:553` (merged write) | S2, S3 | none | Finding 1 |
| `skills/code-review/SKILL.md:1055` (submitted-claims write) | S2, S3 | none | cleared — no `-rN` suffix collision; slug aliasing only (Finding 1b) |
| `skills/code-review/SKILL.md:1060` (append to merged) | S2, S3 | none | Finding 1 (could append to a colliding foreign report) |
| `skills/code-review/references/rubric.md:320-323` (read replicates) | S1, S2 | Commit filter | cleared — foreign Commit filtered out; same-HEAD residual noted under Untested |
| `test/skills/code-review-factcheck-replication.bats:66-80` | S3-free, repo files | n/a | cleared — grep over repo paths only; no network tools, no exec of untrusted text |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | Legibility-target |
|---|---------|----------|----------|----------|------------|-------------------|
| 1 | Per-review names collide (`fix/foo-r1` merged = `fix/foo` r1; `feat/x` = `feat-x`); guard can delete another review's report | Low | B1, B2 | `skills/code-review/SKILL.md:501-510,1285-1293` | High (mechanism) / Low (likelihood) | for-author |
| 2 | Slug reaches agent shell commands unquoted; refnames permit `$(…)`, `{a,b}` | Informational — out of scope (constraints S1) | B2 | `skills/code-review/SKILL.md:495-510` | Medium | for-orchestrator-synthesis |

## Overall Assessment

The change is a naming change to agent instructions with no code on a gate path; the pass-1 over-match (A1) is fixed and test-pinned. The residual issue is that `<date>-<branch-slug>` is not unique per review, so the guard can still delete a different review's report in narrow same-date cases — a data-retention defect that contradicts the skill's own "never deletes another review's reports" wording, not a security breach (no gate or hook reads these files, and the Commit filter keeps foreign files from being read). Fixable in place; the single most important follow-up is either an injective file-name separator or softening the absolute "never deletes" sentence. Two endorsement claims are execution-backed; the third is read-static with its hop named, so: no blocking findings within the code paths read; the read-static endorsement is pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/security-review-2026-12-14-fix-fact-check-report-names.md (in the worktree; overwrite the pass-1 file there, which is this loop's own), structured per the security-reviewer skill, with first line `Commit: 8f66744b`."
- **Answered:** Saved at that path with first line `Commit: 8f66744b`; structured per the skill (boundary map, source table, findings with Legibility-target, untested bypasses, endorsements, primitive sweep, summary, assessment).
- **Out of scope:** Crafted branch names (S1); `skills/code-fact-check/SKILL.md` standalone name (deliberately unchanged); commit-message accuracy findings from the fact-check (not security).
- **Escalate:** None. No HALT pattern matched.
