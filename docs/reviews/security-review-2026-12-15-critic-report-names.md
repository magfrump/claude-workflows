Commit: 258c310c

# Security Review — fix/critic-report-names (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` (merge base e832cdb4, HEAD 258c310c), full branch
**Date:** 2026-12-15
**Based on:** Stage-1 merged fact-check `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (k=3, 73 claims); passes 1 and 2 security reports (git history of this file, 435b9d65 and 258c310c)

## Trust Boundary Map

```
B1: [branch name under review (git ref)]      → [key rule: / as .., rest kept]    → [docs/reviews/ file paths an agent writes and deletes]
B2: [open brief's Branch: line / run prompt]   → [brief route (no --pr)]          → [stem key shared with a build loop's own files]
B3: [report names in docs/reviews/]            → [gate: ownfile, rubric_lines]    → [self-merge decision, digest Carried reds]
B4: [skill prose (SKILL.md, rubric.md)]        → [bats pins in report-names.bats] → [future edits held to the rule]
```

Input sources:

```
S1: local branch name (non-loop)      — request-time    — UNTRUSTED for path-construction and shell sinks
                                                           (git allows ; $( ` " in names; probe below);
                                                           trusted for uniqueness (git refuses .., /.)
S2: --pr <N> number                   — request-time    — trusted for path construction (digits only)
S3: brief stem (docs/working/briefs/) — runtime-mutable — trusted for path sinks: dev-cycle writes
                                                           YYYY-MM-DD-[a-z0-9-]+, gate NAMECHARS refuses others
S4: brief Branch: line                — runtime-mutable — trusted for routing only; outside text never
                                                           reaches it under --pr (7a86f525)
S5: Commit: stamp in rubric/replicates— runtime-mutable — trusted for scope selection only after
                                                           merge-base --is-ancestor (unchanged logic)
S6: SKILL.md / rubric.md text read by bats — code-constant — trusted
```

The diff changes no executable gate code: it rewrites the naming rule in skill prose, adds one bats file, and edits comments. What crosses a boundary is the branch name (S1) becoming part of file paths an agent writes and, through the stale-replicate guard, deletes (B1), and the names then being read by the gate's `ownfile` and `rubric_lines` (B3). The diff assumes that git's ref rules make the encoding one-to-one, and that the bats file holds the prose to the gate's text.

## Findings

#### 1. The `--pr` exclusion from the brief route (the pass-2 security fix) is pinned by no test

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1300-1301`; `test/skills/code-review-report-names.bats:73-75`
**Boundary:** B2, B4
**Move:** #11 (bypasses of a guardrail the diff adds)
**Confidence:** High (executed mutation)
**Legibility-target:** for-author

Evidence (SKILL.md:1299-1301, excerpt; the bullet runs to :1306):
```
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review and
  the run has no `--pr`), the key is `<stem>`, the brief's file name without `.md`, e.g.
```
Evidence (report-names.bats:73-75):
```
  # A review is keyed to a brief by its instructions or by the brief's Branch: line.
  output_locations | grep -qF -- 'its `Branch:` line names the branch under' \
    || fail "Output Locations does not key a review to a brief by its Branch: line"
```
On a copy of HEAD, I deleted ` and\n  the run has no `--pr`` from SKILL.md and ran `code-review-report-names.bats` and `code-review-factcheck-replication.bats`. All 27 tests stayed green. That clause is what closed pass-2 security F1 (rubric A10): without it, a fork's head branch that shares a name with an open brief's `Branch:` line routes a `--pr` review onto the loop's stem key. The review then overwrites the loop's rubric, and its stale-replicate guard deletes the loop's replicates. The fix holds today. This finding is only that a later prose edit could drop the clause and fail no test. The fact-check's escalation E2 reports the same gap. I file it because it guards a security fix. The loss would be to the audit record, not to merge control (pass 2's reasoning still applies).

**Recommendation:** extend the grep at `report-names.bats:74` to the full phrase `names the branch under review and the run has no \`--pr\`` (match it after `tr '\n' ' '`, as test 4 does), so dropping the exclusion fails a test.

## Untested bypass candidates

Move #11 covers the "Two different reviews never share a name" rule (`SKILL.md:1314-1323`), the stale-replicate guard's exact names (`SKILL.md:504-511`), the brief route, and the bats guard tests.

Tested (not listed):
- `/` encoding injectivity: `git check-ref-format --branch` (temp dir, this pass) refused `a..b`, `a/.b` and `a/b.`, and accepted `a./b` (encoded `a...b`, which is three dots, read as `./`). A `..` run is therefore always an encoded `/`, and the encoded key holds no `/`, so it cannot traverse out of `docs/reviews/`.
- `--pr` precedence over the brief route: the clause is present at `SKILL.md:1300-1301`. Its missing test pin is Finding 1.
- Stale-replicate guard glob: the test-2 regex `report-r(\*|\[|\?)` (`factcheck-replication.bats`) passes on HEAD. The guard names its three files exactly.
- `ownfile` acceptance: the real function was called by test 7 (green on HEAD copy). A non-loop key for this branch is refused.
- Shell metacharacters in S1 (`feat/$(id)`, `` a`b` ``, `x;y` and `q"z` are all accepted by git): this is rubric C10, out of scope (constraints S1: only a deliberately hostile branch name reaches it). The diff narrowed this exposure: `--pr`, the one route by which an outside party's name used to enter a key, now uses `.pr<N>`. Not re-filed.

Not tested:
- **Two open briefs whose `Branch:` lines name the same branch** (carried from pass 2). The brief route then gives two candidate keys, and the skill does not say which wins. A grep of `scripts/build-loop.sh`, `scripts/dev-cycle.sh` and `scripts/lib/dev-cycle-read.sh` for duplicate-`Branch:` refusal found none. The dev-cycle skill's brief writer was not read.
- **A non-loop review in another checkout of a brief's branch** (carried from pass 2; recorded in the research doc :175). It fails closed (`ownfile` refuses an M file). `build-loop.sh srules` was not traced.
- **Case-only branch differences on a case-insensitive checkout** (fact-check E4): needs a case-insensitive file system.

## Endorsement Claims

- **Claim:** A key built by the rule from any git-accepted branch name contains no `/`. A stale-replicate delete path built from it is therefore a single file name directly under `docs/reviews/`.
  **Location:** `skills/code-review/SKILL.md:1307-1312, 504-507`
  **Evidence:** executed
  **Verified:** `git check-ref-format --branch` probes (`a..b`, `a/.b` and `a/b.` refused; `a./b` accepted); `branch_key` in the bats file replaces every `/` with `..`, and test 6 (green) builds 100+ names from it.
  **Not verified:** how the orchestrating agent turns the prose into an actual delete call (Bash vs. a file tool), which is model behaviour, not code.
  **route: code-fact-check**
- **Claim:** Every build-loop name for this brief's 11 kinds × 4 labels passes the real `ownfile`, and the same report under this branch's non-loop key is refused.
  **Location:** `test/skills/code-review-report-names.bats:138-153`; `scripts/lib/dev-cycle-read.sh:1049-1054`
  **Evidence:** executed
  **Verified:** ran the suite on a `git archive 258c310c` copy: test 7 ok. Read `ownfile` in full (:1049-1054).
  **Not verified:** non-loop keys of other branches that end in `-<stem>` (the suffix match is recorded in the research doc :172; rubric A8).
  **route: code-fact-check**
- **Claim:** Test 7's subprocess passes the library path and names as argv to a static `bash -c` body and does not re-parse them in a shell string (repo rule, record 018).
  **Location:** `test/skills/code-review-report-names.bats:144, 148`
  **Evidence:** read-static
  **Verified:** read both call sites: body `'source "$1" && ownfile "$2" "$3" A'`, values as `_ "$LIB" ...`.
  **Not verified:** that the bats `run` wrapper adds no quoting of its own (bats internals not read).

## Primitive sweep

Primitive: process exec / shell (`bash -c`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/code-review-report-names.bats:144` | S3 stem, S6 constants | static body, argv | cleared — record-018 pattern |
| `test/skills/code-review-report-names.bats:148` | S6 constants (`fix/critic-report-names`) | static body, argv | cleared — record-018 pattern |

Primitive: path construction + delete (prose-instructed, executed by the orchestrating agent)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:504-511` stale-replicate guard (delete) | S1/S2/S3 via key | exact three names, `Commit:` mismatch only | cleared for traversal (Endorsement 1); metacharacters = C10, out of scope (S1) |
| `SKILL.md:453` k=1 report write | S1/S2/S3 via key | none beyond the key rule | cleared — same key, no `/` |
| `SKILL.md:498` replicate write, `:556` merged write, `:1063` / `:1068` Stage 2.5 write/append | S1/S2/S3 via key | none beyond the key rule | cleared — same key |
| `SKILL.md:919` critic write (`<kind>-<key>.md`) | S1/S2/S3 via key | kind from fixed tree | cleared — same key |
| `SKILL.md:1259`, `rubric.md:9`, `:248`, `:322` rubric / carried-forward / replicate reads | S1/S2/S3 via key | `Commit:` filter (rubric.md:322) | cleared — reads only |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `--pr` exclusion from the brief route (pass-2 security fix) pinned by no test | Informational | B2, B4 | `SKILL.md:1300-1301`; `report-names.bats:73-75` | High |

## Overall Assessment

The branch changes naming prose and tests, not gate code. On HEAD 258c310c, pass 1's and pass 2's security fixes hold: `--pr` is keyed `.pr<N>`, the brief route excludes `--pr`, the replicate guard names exact files, and the non-loop `-_` marker keeps the gate's rubric pattern. The key encoding is one-to-one under git's ref rules and yields no path separator, so a name built by it cannot leave `docs/reviews/`. The one new finding is Informational: the pass-2 fix's `--pr` clause has no test pin (shown by a mutation that left all 27 tests green). The cheapest thing to address is extending the bats grep at `report-names.bats:74`. C10, which covers shell metacharacters in non-loop keys, stays open as out of scope under constraints S1. The diff narrowed it. Endorsements 1 and 2 were executed, and Endorsement 3 is a scoped read-static claim. Within the code paths read there are no findings at Low or above. Two carried bypass candidates (duplicate `Branch:` lines, case-insensitive file systems) remain untested.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/security-review-2026-12-15-critic-report-names.md (overwrite the pass-2 file there), structured per the security-reviewer skill, with Commit: 258c310c as its first line.
- Answered: a full-branch security inventory for the merge decision. One Informational finding (no test pins the pass-2 `--pr` fix). Both earlier passes' security fixes were confirmed holding on HEAD, by execution where possible.
- Out of scope: shell-metacharacter branch names (C10, constraints S1, hostile author); the critic skills' standalone defaults (H3 eval staleness); gate code (`ownfile`, `rubric_lines`), which is unchanged.
- Escalate: none at Low or above. The untested candidate "two open briefs naming the same branch" needs the dev-cycle brief writer read. It is a dev-cycle question, not a blocker for this branch.
