Commit: 4fc5f9ac

# Security Review — fix/critic-report-names

**Scope:** branch diff `main...fix/critic-report-names` at 4fc5f9ac (7 files: skills/code-review/SKILL.md, skills/code-review/references/rubric.md, a research doc, three bats/helper files and one new bats file)
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary (k=1 loop pass), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md`
**Threat model:** `git show main:docs/constraints.md`, H1 and S1. A deliberately hostile branch, loop or commit is out of scope. Honest slips, concurrency between sessions and outside parties' text stay in scope.

## Trust Boundary Map

```
B1: [branch name: local ref, or the PR head ref under --pr]  → [key rule, Output Locations SKILL.md:1304-1308, applied by the orchestrating agent] → [docs/reviews/<kind>[-r<N>]-<key>.md: write, overwrite, delete]
B2: [brief stem, docs/working/briefs/<stem>.md]               → [key rule, SKILL.md:1299-1303]  → [added docs/reviews/ path] → [gate ownfile/floor, scripts/lib/dev-cycle-read.sh:1049-1053, 1097: self-merge allowed or refused]
B3: [git-tracked docs/reviews/ files from earlier runs and other reviews] → [stale-replicate guard SKILL.md:503-517; Step 1 rubric lookup + Commit: stamp SKILL.md:112-126] → [this review's inputs and diff scope]
B4: [the branch's own scripts/lib/dev-cycle-read.sh]           → [bats `bash -c 'source "$1" && ownfile …'`, code-review-report-names.bats:137-143] → [test verdict]
```

Input-source classification:

```
S1: local branch name                 — request-time (per review), written by the owner or a same-uid loop
                                        — trusted for availability; for path/shell sinks, git check-ref-format
                                          is the only filter (it allows ; $( ` ' " | & < >)
S2: PR head branch name (--pr)        — request-time, written by an outside party (fork author)
                                        — UNTRUSTED for path, shell and uniqueness decisions; hostile
                                          choice is out of scope (constraints S1), honest name reuse
                                          ("patch-1", "main") is in scope
S3: brief stem                        — runtime-mutable (dev-cycle writes it), grammar YYYY-MM-DD-[a-z0-9-]+
                                        — trusted for path sinks within the grammar; the gate re-checks
                                          the resulting path (ownfile, NAMECHARS)
S4: docs/reviews/ files (rubric Commit: stamp, replicates) — runtime-mutable, agent-written, inherited by worktrees
                                        — untrusted for scope narrowing and for being "this run's"
                                          (honest stale reads); guarded by the ancestor check and Commit: filter
S5: review date, HEAD short SHA       — environment / git — trusted (all sinks)
S6: scripts/lib/dev-cycle-read.sh on the branch — code under test — trusted for the test only (H1 interim exception Q-149 [2])
```

The diff is skill prose plus tests: no executable code on a gate or production path changes. What it changes is how the orchestrating agent turns S1, S2 and S3 into file paths it writes, overwrites and deletes under docs/reviews/ (B1, B2). It also changes which file Step 1 reads to narrow a loop pass's scope (B3). The diff assumes a branch name, once `/` becomes `..`, identifies one review. For S1 under git's ref rules that holds. For S2 it does not (Finding 1).

## Findings

#### 1. `--pr` keys come from the PR head branch name, which different PRs share, so "No two reviews share a name" fails there

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:1304-1316`
**Boundary:** B1 (S2), B3
**Move:** #1 (trust per consequence), #5 (invert what the rule prevents)
**Confidence:** High (mechanism); Medium (likelihood, because `--pr` is rarely used in this repo)
**Legibility-target:** for-author

Evidence (SKILL.md:1304-1305, 1310):
```
- **Otherwise**: `<date>.<branch>`, the review's date, a `.`, then the branch under review (for
  `--pr`, the PR's head branch) with each `/` written as `..` and every other character as it
…
No two reviews share a name. The kinds are fixed and none is another's prefix, and every key
```
(excerpt; the bullet continues to :1308 and the argument to :1316, read in full)

The injectivity argument assumes that the branch name identifies the review. Under `--pr` the head branch name belongs to the fork, and fork names repeat across PRs. GitHub's web editor names every such branch `patch-1`, and many fork PRs come from the fork's `main`. Two PRs reviewed on the same day with head `patch-1` share every report name. So does a fork PR from `main` and a same-day review of local `main`. The second review then overwrites the first review's rubric, which rubric.md and SKILL.md:1367-1369 call "the only durable record of what the pipeline surfaced". Its stale-replicate guard (SKILL.md:503-510) also deletes the first review's replicates, whose `Commit:` lines differ. This is an honest collision on outside parties' text (in scope under S1), not a hostile one. It is Low, not Medium: the gate never reads reports written in `--pr` mode (they stay in the reviewer's checkout and are not merged with the PR), so no access or merge control is bypassed. The loss is to the audit record. The old `<date>-<branch-slug>` rule had the same gap, but this diff now states that no two reviews collide, and that statement is new.

**Recommendation:** for `--pr`, key on the PR number instead of the head branch, in a form no branch key can take. `<date>..pr<N>` works: like the detached form, `..` right after the date marks a key that is not a branch, and `pr` is not hex, so it cannot equal a detached SHA key. Add `--pr` to the non-collision bats case.

#### 2. Branch characters are kept "as they are", including shell metacharacters git allows, in paths the guard deletes

**Severity:** Informational — out of scope (constraints S1)
**Location:** `skills/code-review/SKILL.md:1304-1306`, `:503-506`
**Boundary:** B1 (S2)
**Move:** #2 (implicit sanitization), #12
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence (SKILL.md:1305-1306):
```
  `--pr`, the PR's head branch) with each `/` written as `..` and every other character as it
  is: branch `feat/x` gives `security-review-2026-12-15.feat..x.md` and `feat-x` gives
```
Probe (temp repo, `git check-ref-format --branch`): `x;rm`, `x$(id)` and `` x`id` `` are accepted, and `fix/foo..bar`, `a/.b` and `-x` are refused. A PR head named for example `` a$(cmd) `` gives a key the orchestrating agent splices into the stale-replicate `rm` and into write paths. If the agent builds that command as an unquoted or double-quoted shell string, the name executes. Only a deliberately hostile branch name reaches this, so it is out of scope under S1. It also predates the diff: `<branch-slug>` kept the same characters. Loop keys (S3) cannot carry these characters, because the stem grammar and the gate's NAMECHARS exclude them. If multi-author repos arrive (2027Q1 per the owner's notes), the cheap hardening is to map characters outside `[A-Za-z0-9._-]` in non-loop keys, or to require the guard's paths to be passed as quoted argv (repo rule, record 018).

#### 3. The fix turns on loop-pass scope narrowing and the once-per-loop short-circuit for build loops, which until now always ran full-branch

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:112-120`; `docs/working/research-2026-12-15-critic-report-names.md:62`
**Boundary:** B3 (S4)
**Move:** #4 (check versus use), #3
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence (research doc :62, excerpt; the bullet continues with the short-circuit sentence):
```
… so Step 1 finds nothing and every loop pass falls back to full-branch scope. That costs time but loses no recall. …
```
Evidence (SKILL.md:112-114):
```
what changed since this loop's last review. The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`,
`<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file
named after its brief's stem; otherwise the file with the latest date among those whose name is
```
Today every build-loop pass reviews the whole branch, because Step 1 never finds the stem-named rubric. After this merge, Step 1 finds it, so loop passes 2 and later review only `<Commit: stamp>..HEAD`, and the first-red short-circuit becomes usable once per loop. That is the design decision log 63 intended and accepted (SKILL.md:130-131: full-branch k=3 final pass as mitigation). But the scope each security pass sees now depends on an agent-written stamp (S4), and the PR intent does not name this recall change. The guards (ancestor check; stamp equal to HEAD or missing falls back to full scope; `Loop closed at` resets) are fail-wide. An honest slip that writes a later SHA than the one reviewed would silently narrow the next pass. The final full pass bounds that. No change is needed. The orchestrator should know that build-loop passes after this merge are partial-scope and need the partial-scope label (SKILL.md:138).

#### 4. The gate's rubric reader and the skill now find a loop's rubric differently

**Severity:** Informational
**Location:** `scripts/lib/rubric-check.sh:291-295` (unchanged), against `skills/code-review/SKILL.md:112-113`
**Boundary:** B2, B3
**Move:** #1
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence (rubric-check.sh:291-294, excerpt; the loop body continues to :297):
```
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
```
The gate splits a loop rubric `code-review-rubric-<YYYY-MM-DD>-<slug>.md` into DATE and SLUG and reads only the newest DATE per SLUG. Its header comment calls that "the loop's rubric as skills/code-review/SKILL.md finds it". After this diff the skill finds a loop rubric by the full stem, so briefs `2026-12-14-foo` and `2026-12-15-foo` are two loops to the skill but one SLUG to the gate. If one merge added or changed both rubrics, the older one's open reds would print as "superseded … (not read)". Under self-merge this cannot happen, because ownfile admits only the loop's own stem and only added files. Under a review-policy merge it can, but the lines are advisory. The research doc's "For the dev cycle" section discusses `rubric_lines` only for non-loop names, so it should also record this divergence for the dev cycle. Gate code is outside this brief's Paths.

## Untested bypass candidates

Move #11, for the guardrails this diff adds or restates: the stale-replicate guard's exact three names, the "no two reviews share a name" rule, and the bats test's "other keys do not" pass `ownfile`.

Tested (not listed): a non-loop key for a branch ending `-<stem>` passes `ownfile`. Probe rc=0 for `docs/reviews/security-review-2026-12-15.x-2026-12-15-critic-report-names.md`, matching fact-check Claim 35. The bats test's "and other keys do not" holds only for the one key it tries. That is no collision, because loop keys continue from the date with `-` and others with `.`. The `--pr` name reuse is Finding 1. A merged report whose key equals another review's `r1-<key>` cannot exist, because every key starts with a four-digit year.

- **Branches that differ only in case** (`Feat/X` and `feat/x`) on a case-insensitive checkout give keys that map to one file. Not tested: it needs a case-insensitive file system. The research doc's claim that this "adds no new collision" holds only for loose refs. Packed refs can hold both names.
- **A brief re-dispatched after its first loop's review files reached main.** "The key stays the same … across days and dispatches" makes the second loop modify (M) `…-<stem>.md`, and ownfile admits only A, so the floor refuses the self-merge. That fails closed, but it is a liveness cost. Not traced end to end through `build-loop.sh srules`.
- **Two non-loop reviews of the same branch on one day with different scopes** (`--range` or `--files` against full) share a key and one rubric. This is by design within a review-fix loop. It was not traced whether a standalone `--files` review counts as the same review.

## Endorsement Claims

- **Claim:** For all 11 tree kinds × labels {none, r1, r2, r3}, a build-loop name `<kind>[-r<N>]-<stem>.md` passes the branch's `ownfile`, and the same name under the non-loop key for `fix/critic-report-names` is refused.
  **Location:** `test/skills/code-review-report-names.bats:131-146`
  **Evidence:** executed
  **Verified:** `bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats` gave 26/26 ok (test 7 is this claim). Output is in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p1/sec-bats.txt`.
  **Not verified:** non-loop keys for branches ending `-<stem>`, which pass `ownfile` (probe rc=0); the test's "other keys do not" covers one key only.
  **route: code-fact-check**

- **Claim:** The stale-replicate guard names exactly three files built from this review's key and forbids a glob over the replicate label. The bats lint finds no `report-r*`, `report-r[` or `report-r?` glob under skills/code-review/.
  **Location:** `skills/code-review/SKILL.md:503-517`; `test/skills/code-review-factcheck-replication.bats:76-79`
  **Evidence:** executed (bats test 11) plus read-static (guard text)
  **Verified:** guard text read in full, :503-517. Test 11 passed.
  **Not verified:** how an orchestrating agent turns the prose into a delete command (quoting, Finding 2), and the leftover phrase "downstream steps that glob `r*.md`" at :508 (fact-check Claim 21).
  **route: code-fact-check**

- **Claim:** Writing `/` as `..` keeps local branch keys distinct for the pairs the brief names, because git refuses `..` in a ref and a part starting with `.`.
  **Location:** `skills/code-review/SKILL.md:1310-1316`; `test/skills/code-review-report-names.bats:114-129`
  **Evidence:** executed
  **Verified:** bats test 6 (no duplicates over 11 kinds × 4 labels × 12 keys). A temp-repo probe showed `git check-ref-format --branch` refusing `fix/foo..bar` and `a/.b` and accepting `a./b`.
  **Not verified:** `--pr` head names (Finding 1) and case-insensitive checkouts.
  **route: code-fact-check**

- **Claim:** A `..` inside a docs/reviews/ file name does not break the gate's rubric reads. `fp_blob` resolves paths with `git ls-tree <sha> -- <path>`, and `git show`, `cat-file` and `rev-parse` with `HEAD:<path-with-..>` also resolved such a file in a probe.
  **Location:** `scripts/lib/landings.sh:28-36`
  **Evidence:** executed (temp-repo probe) plus read-static
  **Verified:** the probe committed `docs/reviews/code-review-rubric-2026-12-15.feat..x.md`, and all four git forms returned the blob (rc=0).
  **Not verified:** `showpath`/NAMECHARS output for non-loop keys carrying characters outside the set (they print as `?`), and any other reader of these names outside scripts/lib/.

- **Claim:** The new bats file's `bash -c` body is a static string, and every value (library path, report path, stem) reaches it as a positional argv element.
  **Location:** `test/skills/code-review-report-names.bats:137-143`
  **Evidence:** read-static
  **Verified:** both `run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" …` lines read.
  **Not verified:** `scripts/hermeticity-lint --root .` and `scripts/confine-tests.sh --probe` were not run by this review.

## Primitive sweep

Primitive: path construction from a branch name or stem into docs/reviews/ (write, overwrite, delete)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:1304-1308` (key rule) | S1, S2 | git ref rules only | Finding 1 (`--pr` collision); Finding 2 (metacharacters, out of scope) |
| `skills/code-review/SKILL.md:1299-1303` (loop key) | S3 | stem grammar; gate `ownfile` | cleared: stem chars within NAMECHARS; gate re-checks |
| `skills/code-review/SKILL.md:503-506` (stale-replicate delete) | S1/S2/S3 via key, S4 | exact three names, Commit: mismatch | Finding 1 (deletes another PR's replicates on `--pr` collision); otherwise cleared |
| `skills/code-review/SKILL.md:112-126` (Step 1 rubric read → scope) | S3/S1 via key, S4 stamp | ancestor check, fall back to full | Finding 3 (informational) |
| `skills/code-review/SKILL.md:453, 497, 555, 918-920, 1062, 1067, 1258` (writes) | key | none beyond key rule | same disposition as the key rule row |
| `skills/code-review/references/rubric.md:9, 247, 321` (rubric write, carried-forward read, replicate read) | key, S4 | Commit: filter at :321-323 | cleared: read side matches by name and Commit: |
| `test/skills/code-review-report-names.bats:39` (`branch_key`, test-only) | literals | n/a | cleared: test fixture |

Primitive: process exec

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/code-review-report-names.bats:137` | S6, literals | static body, argv | cleared (Endorsement 5) |
| `test/skills/code-review-report-names.bats:141` | S6, literals | static body, argv | cleared (Endorsement 5) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `--pr` key from fork head branch reuses names (`patch-1`, `main`), so one review overwrites another's records and deletes its replicates | Low | B1, B3 | `skills/code-review/SKILL.md:1304-1316` | High / Medium likelihood |
| 2 | Branch metacharacters kept as-is in paths the guard deletes (out of scope, constraints S1) | Informational | B1 | `skills/code-review/SKILL.md:1304-1306` | Medium |
| 3 | Build-loop passes become partial-scope (narrowing activated, stamp-dependent) | Informational | B3 | `skills/code-review/SKILL.md:112-120` | High |
| 4 | Gate `rubric_lines` groups loop rubrics by date-split slug; skill uses full stem | Informational | B2, B3 | `scripts/lib/rubric-check.sh:291-295` | Medium |

## Overall Assessment

The change is prose and tests. It adds no executable gate code and widens no access. The loop-key path (S3 → ownfile) is the one the gate enforces, and it is consistent: names built by the rule pass the real `ownfile` and fail closed when they don't. The one actionable gap is Finding 1. The claim that no two reviews share a name rests on branch names being unique, and under `--pr` they are not. It is fixable in place with a `<date>..pr<N>` key and one more bats case. The other findings are notes for the orchestrator, not blockers. There are no findings above Low within the code paths read. The executed endorsements cover the loop and local-branch paths only. Endorsement 5 and the guard's prose-to-command step are read-static, pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-15-critic-report-names.md, structured per the security-reviewer skill.
- Answered: yes
- Out of scope: Finding 2 (a hostile PR head branch name, constraints S1); gate code (`scripts/lib/rubric-check.sh`, Finding 4) is outside the brief's Paths.
- Escalate: nothing
