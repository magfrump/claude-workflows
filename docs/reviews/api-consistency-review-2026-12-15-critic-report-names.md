Commit: 4fc5f9ac

# API Consistency Review — fix/critic-report-names

**Scope:** `git diff main...HEAD` at 4fc5f9ac (full branch, loop pass 1): `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/{code-review-report-names.bats,code-review-factcheck-replication.bats,code-fact-check-format.bats,helpers.bash}`, `docs/working/research-2026-12-15-critic-report-names.md`
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary (k=1), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md`
**Public surface:** the file-naming contract for `docs/reviews/` reports, as read by build loops, the dev cycle, the build-loop gate (`scripts/lib/dev-cycle-read.sh` `ownfile`, `scripts/lib/rubric-check.sh` `rubric_lines`), pr-prep and review-fix-loop, and other skills (architecture-review's security-map lookup).

## Baseline Conventions

Surveyed before reading the diff (main at e832cdb4, plus the consumers in the worktree):

- **Report names on main (2178 files in `docs/reviews/`).** Every name is `<kind>…<tail>.md` with `-` as the only separator. No name holds a `.` before `.md` (`ls docs/reviews | rg -c '^[^.]*\..*\.md$'` prints nothing). The skill's canonical shapes were `<kind>-<date>.md` (critics), `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` (rubric) and `code-fact-check-report-<date>-<branch-slug>[-r<N>].md` (fact-check, 9e746c8f), with the encoded branch given its own placeholder name, `<branch-slug>`.
- **Build-loop practice.** Loops write `<kind>[-<pass label>]-<STEM>.md`, label before the stem: `code-fact-check-report-final-r1-2026-11-05-d6-block-into-image.md`, `api-consistency-review-final-2026-12-07-constraints-amend-pass.md`. The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049-1053`) accepts only an added `docs/reviews/STEM.md` or `docs/reviews/NAME-STEM.md`.
- **Gate rubric reader.** `rubric_lines` (`scripts/lib/rubric-check.sh:291`) treats `code-review-rubric-DATE-SLUG.md` as canonical and reads only the newest DATE per SLUG; any other rubric name is read unconditionally.
- **Other readers.** pr-prep reads `docs/reviews/code-review-rubric-*.md` (`workflows/pr-prep.md:237`) and keyword-greps file names (`:358-365`). review-fix-loop delegates the rubric lookup to code-review Step 1 (`workflows/review-fix-loop.md:32,35`). architecture-review reads "the most recent" `docs/reviews/security-review-*.md` (`skills/architecture-review/SKILL.md:209-212`). Critic skills defer to the orchestrator's path when orchestrated (`skills/security-reviewer/SKILL.md:578-581`, the same in performance, architecture and api-consistency).
- **Step 1 inputs are flags.** Every other input that changes code-review's behaviour is a flag: `--files`, `--pr`, `--range`, `--staged`, `--full`, `--loop-pass` (`skills/code-review/SKILL.md:103-109,245`).
- **Path guards.** `pathform` (`dev-cycle-read.sh:209-217`), `build-loop.sh:1190,1666` and `hooks/guard-trusted-writes.py:357,408` reject `..` only as a whole path component, never as a substring of a file name.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `<kind>[-r<N>]-<key>.md` | file-name shape | `<kind>-<date>.md`; `…-<date>-<branch-slug>-r<N>.md`; loops' `<kind>-final-r1-<STEM>.md` | `docs/reviews/code-fact-check-report-final-r1-*.md`; main's `skills/code-review/SKILL.md` tree | Consistent with build-loop practice (label before the stem). It reverses 9e746c8f's suffix label on purpose, and the research doc records why (D1). |
| `<key>` | placeholder | `<branch-slug>`, `<YYYY-MM-DD>`, `STEM` | main's `skills/code-review/references/rubric.md:9-11`; `scripts/lib/dev-cycle-read.sh:1042-1049` | Consistent. One defined term replaces two, and it is defined once (Output Locations) and cited. |
| `<kind>` | placeholder | `{critic-name}` (removed) | main's `skills/code-review/SKILL.md` Stage 2 step 6 | Consistent, and better: the tree is now the authority, so the old skill-name-vs-kind ambiguity is gone. |
| `<date>.<branch>` (non-loop key) | key shape | `<date>-<branch-slug>` | main's `skills/code-review/references/rubric.md:9-11` | New separator. See F1 (raw `<branch>` placeholder) and F7 (`.` is the first of its kind). |
| `/` written as `..` | encoding | `/` written as `-` | same | New encoding, first of its kind. Guards treat `..` only as a path component, so they do not misread it (F7). |
| `<date>..<short HEAD SHA>` (detached key) | key shape | _(none: the old rule had no detached form)_ | none, searched `docs/reviews/` names and `skills/code-review/` | New category. It agrees with Step 1's "detached HEAD: do not guess" and with the short-circuit's "HEAD is detached … do not short-circuit" (`SKILL.md:757-758`). |
| `code-review-report-names.bats` | test file | `code-review-factcheck-replication.bats`, `code-review-format.bats`, `code-review-format-contract.bats` | `test/skills/code-review-*.bats` | Consistent: `code-review-<topic>.bats`. |
| `research-2026-12-15-critic-report-names.md` | working doc | `research-<STEM>.md` | `scripts/lib/dev-cycle-read.sh:1052` (ownfile's working-doc rule) | Consistent. |
| `output_locations`, `tree_kinds`, `branch_key`, `review_name` | bats helpers (file-private) | `stage1`, `stage1_flat` | `test/skills/code-review-factcheck-replication.bats` | Private to the test file, so not public surface. Snake_case matches the sibling helpers. |

## Findings

#### F1. Step 1 spells the non-loop rubric with the raw `<branch>` placeholder, where a raw `/` makes a nested path

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:114-115` (also `:1304`)
**Move:** 2 (naming against the grain), 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: a named placeholder for the encoded branch (`<branch-slug>`, "the branch name with `/` replaced by `-`") used in `skills/code-review/references/rubric.md:9-11` on main

Evidence (`SKILL.md:114-115`):
> named after its brief's stem; otherwise the file with the latest date among those whose name is
> exactly `code-review-rubric-<date>.<branch>.md` for this branch. Several dated files for one branch

Evidence (`SKILL.md:1304-1305`):
> - **Otherwise**: `<date>.<branch>`, the review's date, a `.`, then the branch under review (for
>   `--pr`, the PR's head branch) with each `/` written as `..` and every other character as it

The old contract gave the encoded value its own name (`<branch-slug>`), so any step that spelled the path was correct when read alone. The new text uses `<branch>` for the value after encoding, but the word names the raw branch everywhere else, including in the same sentence of Output Locations. Step 1 is the loop-pass lookup that review-fix-loop's send-back block points `RUBRIC` at (`workflows/review-fix-loop.md:32,35`), and it is the only step outside Output Locations that spells the non-loop shape. A reader who builds the path from Step 1 for `feat/x` gets `code-review-rubric-<date>.feat/x.md`. That is a file in a subdirectory `…<date>.feat/`, which the lookup never finds, so the lookup falls back silently to full-branch scope. The rubric.md example (`code-review-rubric-2026-07-29.feat..auth-tokens.md`) is correct, so this is a wording gap, not a wrong rule.

**Recommendation:** In Step 1, write `code-review-rubric-<key>.md` with "`<key>` per Output Locations" only, or name the encoded form (for example `<branch..>`, "the branch with each `/` written as `..`") and use that name in both places.

#### F2. "No two reviews share a name" is stated more absolutely than the key supports

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:1310-1316`, `:1304-1305`
**Move:** 3 (consumer contract), 9 (idempotency and safety of the write/delete steps)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`SKILL.md:1310-1311`):
> No two reviews share a name. The kinds are fixed and none is another's prefix, and every key
> starts with a date, which no label does, so `fix/foo-r1`'s merged report

Evidence (`SKILL.md:1304-1305`, quoted under F1): for `--pr`, the key uses "the PR's head branch".

Two reviews can share a key:
- **`--pr` across forks.** A PR's head branch name is not unique across head repositories. On one day, `--pr 41` from fork A and `--pr 42` from fork B, both with head `main` (or a local review of `main`), get the same `<date>.main` key. The second review's stale-replicate guard (`SKILL.md:503-506`: "delete or overwrite any existing replicate of this review … whose `Commit:` line does not match the current HEAD") then deletes the first review's replicates and overwrites its rubric and critic reports. Those are the writes and deletes the claim exists to make safe.
- **Same branch, same day, separate reviews.** This is intended: the "continuation" rule (rubric.md:17-18, :27) makes such reviews share files on purpose. But the sentence says otherwise, and consumers such as the dev cycle or a later DD will rely on it as written.

The brief's collision pairs (`feat/x`/`feat-x`, `fix/foo-r1`/`fix/foo`) are separated as claimed, and the new bats test (`names built by the rule never collide`) shows it for them. The overstatement is in the general sentence, not in the pairs. The owner runs solo with local merges, so the fork case is unlikely here. It matters if the skill is used in another repo (the repo's 2027Q1 multi-author note).

**Recommendation:** Narrow the sentence to "no two branches of this repository share a key on one day", and say that a same-day review of the same branch continues that branch's files. Or, for `--pr`, use `pr<N>` (or the head owner and branch) in place of the bare head branch. Revisit when multi-author repos arrive.

#### F3. Date-stamp wording left in the rubric contract no longer describes build-loop keys

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md:17-18, 24, 27, 41-42, 54-58`; `skills/code-review/SKILL.md:115, 125, 759-760, 1365`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (`rubric.md:17-18`):
> created only when the key changes (outside a build loop, a new date or branch). A new date mid-loop is a continuation, not
> a new review: the new file copies the `Commit:` stamp and any marker line from the previous one.

Evidence (`rubric.md:54-58`):
> Why date-stamped rather than overwritten: the rubric is the only durable record of what a
> review actually surfaced. [...]
> is already date-stamped; the rubric was the inconsistent one.

Evidence (`SKILL.md:1365`):
> - **The rubric is designed for re-runs, and is date-stamped per review.** Within one

Evidence (`SKILL.md:125`):
> pass updates the same dated file) or leave them out (if it starts a new one). If the branch has no name (detached HEAD), do not guess:

The contract is now "per-review key", and a build-loop key keeps one date (the brief's) across days and dispatches. Several sentences still frame the rule as date-stamping. rubric.md:17-18 is the clearest case: right after "outside a build loop" it says "A new date mid-loop is a continuation … the new file copies", which a build loop reading top-down applies to itself, though in a build loop no new file is ever made. rubric.md:54-58's rationale ("every other artifact … is already date-stamped") is no longer true of any artifact the skill names. SKILL.md:759-760 was qualified ("(outside a build loop)"), which shows the author meant to scope these. The rest were missed. The fact-check's Claim 22 residue (stage steps that use `<key>` without a link) is the same kind of drift and is not repeated here.

**Recommendation:** Change "dated file" to "file" or "new key's file", scope rubric.md:17-18's second sentence and :24/:41 with "(outside a build loop)" as was done at SKILL.md:759, and recast rubric.md:54-58 and SKILL.md:1365 as "named per review" rather than "date-stamped".

#### F4. In a build loop the key never changes, so the carried-forward rule keyed on "a new file" cannot fire there

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1300-1303`; `skills/code-review/references/rubric.md:18, 27`; consumer `workflows/review-fix-loop.md:49`
**Move:** 3 (consumer contract), 7 (asymmetry between the two key branches)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`SKILL.md:1302-1303`):
> `scripts/lib/dev-cycle-read.sh`), and the key stays the same for the loop's whole life,
>   across days and dispatches.

Evidence (`rubric.md:27`):
> starts a new loop with full-branch scope and removes both marker lines (same dated file) or leaves them out (new file); this is the one case where a prior loop's rubric is updated in place. Both rules

Evidence (`workflows/review-fix-loop.md:49`):
> **A superseding loop closes the old one.** When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, the new rubric opens with one [Carried forward table]

Outside a build loop, a new day or a new loop after `Loop closed at` can start a new file, which opens with the Carried forward table. Inside a build loop, every later loop on the brief (for example after a dev-cycle send-back of a closed branch) rewrites the one stem-keyed file. rubric.md calls that "the one case" of in-place update, but it is now every case for build loops. Because a loop closes only when clean, no open row is lost today, and git keeps the earlier passes. This matches what loops already did (research §1, row 5), so it is not a regression. The two key branches simply behave differently, and the "one case" text and review-fix-loop's "new dated rubric file" trigger do not say so.

**Recommendation:** Add one clause to Output Locations or rubric.md:27: "in a build loop a new loop reuses the stem's file (git keeps the prior loop's record)". `workflows/` is outside this brief's Paths, so leave review-fix-loop.md:49 for the dev cycle.

#### F5. Build-loop mode is an implicit input, unlike Step 1's other inputs

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1298-1299`
**Move:** 1 (baseline: inputs are flags), 3
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`SKILL.md:1298-1299`):
> - **In a build loop** (the review serves a brief, `docs/working/briefs/<stem>.md`, as the
>   loop's instructions say): `<stem>`, the brief's file name without `.md`, e.g.

Precedent for explicit inputs: `skills/code-review/SKILL.md:103-109` (`--files`, `--pr`, `--range`, `--staged`, `--full`) and `:245` (`--loop-pass`). The key, which picks the rubric Step 1 reads and the names the gate accepts, now depends on prose context ("as the loop's instructions say") rather than a flag. If a loop's run misses it, the failure is loud at merge: `ownfile` refuses the `.`-keyed names (the new bats test's "Armed" case pins this). Before merge, though, the loop-pass lookup misses the stem rubric and falls back to full-branch scope, which costs time but loses no recall. Adding a flag would mean changing the dev cycle's dispatch text, which is gate code (`skills/dev-cycle/` is in `GATE_CODE`), so it is out of this brief.

**Recommendation:** None needed now. If loops are seen writing `.`-keyed names, add `--brief <stem>` beside `--loop-pass` and pass it from the dispatch.

#### F6. architecture-review's "most recent `security-review-*.md`" has no ordering under keyed names; the key makes an exact lookup possible

**Severity:** Informational
**Location:** `skills/architecture-review/SKILL.md:209-212` (consumer, unchanged); `skills/code-review/SKILL.md` Stage 2 step 6
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`skills/architecture-review/SKILL.md:209-212`):
> ls docs/reviews/security-review-*.md 2>/dev/null
> ```
>
> If one or more matching files exist, read the most recent and locate its **Trust

The research doc says the glob "still matches the new names" (research :177), which is true. But "most recent" was only meaningful when names were `<kind>-<date>`. Under the new rule, a loop key's date is the brief's, not the review's, and on one date every `-<stem>` name sorts (C locale) before every `.<branch>` name. So a lexical "most recent" picks by key text, not by time. This was already broken on main (280 mixed-shape `security-review-*` files), so nothing regresses. The new key is what would fix it: code-review could pass architecture-review the exact `security-review-<key>.md` path, which on a loop's second and later passes holds this branch's own boundary map. Editing architecture-review stales its 7 eval reports (research §2, H3), so this belongs with the next regeneration.

**Recommendation:** Add it to the research doc's "For the dev cycle" list, with the critic standalone defaults already there.

#### F7. `.` and `..` are new separators in `docs/reviews/` names (first of their kind)

**Severity:** Informational (floor: downgraded from Minor for no precedent, and already at the floor)
**Location:** `skills/code-review/SKILL.md:1304-1316`
**Move:** 2
**Confidence:** High
**Legibility-target:** for-author

No existing precedent in `docs/reviews/` file names on main (2178 names; `ls docs/reviews | rg -c '^[^.]*\..*\.md$'` prints nothing)

Evidence (`SKILL.md:1314-1316`):
> and any other key with `.`. git refuses `..` in a branch name and a `.` at the start of any of
> its parts, so writing `/` as `..` keeps `feat/x` apart from `feat-x`, and the detached form is
> no branch's.

The convention is set on purpose and argued in the DD record (research D1). It does not break any consumer I traced. `pathform` and the two path checks in `build-loop.sh` and `guard-trusted-writes.py` compare `..` only to whole path parts, and pr-prep's keyword scan (`workflows/pr-prep.md:362-365`) still matches the branch words inside a `.`-keyed name. One reader does not pick the new shape up as canonical: `rubric_lines`' regex `^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$` (`scripts/lib/rubric-check.sh:291`). Non-loop rubrics there are read without supersession. The research doc's "For the dev cycle" section already records this, with the one-character fix (`[-.]`).

**Recommendation:** None beyond what the research doc already files.

#### F8. Coverage: consumers left on the old shapes by scope (no action in this unit)

**Severity:** Informational
**Location:** `test/skills/code-review-format.bats:7`; `patterns/orchestrated-review.md:66`; `scripts/lib/rubric-check.sh:240-243`; `scripts/build-loop.sh:530`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> `test/skills/code-review-format.bats:7`: `#   REPORT_PATH=docs/reviews/code-review-rubric-2026-07-29-my-branch.md \`
> `patterns/orchestrated-review.md:66`: `Success criterion: A markdown report saved to docs/reviews/security-review.md, structured per the security-reviewer skill.`
> `scripts/lib/rubric-check.sh:242-243`: `# (code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read, the` / `# loop's rubric as skills/code-review/SKILL.md finds it. Lines: first one`

- The plan fixed the usage comments in `code-fact-check-format.bats` and `helpers.bash` but not `code-review-format.bats:7`. That one is in Paths (`test/skills/`), and the fact-check also flagged it. Its example still parses as a valid build-loop key, so nothing breaks.
- The pattern doc's goal-preamble example now differs from code-review's own (`security-review-<key>.md`, `SKILL.md:1017`). It is outside Paths, and the research doc notes it.
- The gate comment's "as SKILL.md finds it" is now true for loop rubrics only. `scripts/` is forbidden by the brief, and the research doc notes it.

## What Looks Good

- **One rule, cited.** The kind, label and key grammar is defined once in Output Locations, and rubric.md and the stage steps reference `<key>` instead of restating it. The new bats test pins that the defining phrase occurs once.
- **Kind ambiguity removed.** Stage 2 step 6 now says the kind is the tree's (`security-review`, never `security-reviewer-review`). That ends the two readings of `{critic-name}` that produced the `security-reviewer-review-*` family.
- **Label before key** matches what build loops already write (`…-final-r1-<STEM>.md`), so loop names pass `ownfile` unchanged. The test calls the real `ownfile` for every kind and label, rather than a copy.
- **Backward compatible for existing readers.** pr-prep's `code-review-rubric-*.md` glob, the gate's canonical regex (for loop rubrics), architecture-review's `security-review-*` glob and the critics' "orchestrator specifies the path" clauses all keep working. Existing reports are not renamed (brief's out-of-scope rule honoured).
- **Stale-replicate guard tightened.** The guard names three exact files and explains why a `report-r*` glob is wrong under the new label position. The replication test greps for that glob shape.
- **Detached-HEAD key** agrees with Step 1's refusal to guess a range and with the short-circuit's "HEAD is detached … do not short-circuit".
- Both changed name suites pass at 4fc5f9ac (`bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`: all ok; output at `/tmp/claude-1000/s/019119643728/scratchpad/api-cons-bats.txt`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Step 1 spells the non-loop rubric with raw `<branch>`, so a `/` reads as a subdirectory | Minor | `skills/code-review/SKILL.md:114-115` | Medium |
| F2 | "No two reviews share a name" overstated (`--pr` across forks; same-branch same-day continuation) | Minor | `skills/code-review/SKILL.md:1310-1316` | Medium |
| F3 | Date-stamp wording left in the rubric contract (rubric.md:17-18, 24, 27, 41, 54-58; SKILL.md:125, 1365) | Minor | `skills/code-review/references/rubric.md:17-58` | High |
| F4 | Build-loop key never changes, so "the one case" of in-place update and the carried-forward trigger do not describe loops | Informational | `skills/code-review/SKILL.md:1302-1303` | Medium |
| F5 | Build-loop mode is an implicit input, not a flag (fails loud at the gate) | Informational | `skills/code-review/SKILL.md:1298-1299` | Medium |
| F6 | architecture-review's "most recent" security report has no ordering under keys; the exact key lookup is the fix | Informational | `skills/architecture-review/SKILL.md:209-212` | Medium |
| F7 | `.`/`..` separators are first of their kind; no consumer breaks; gate regex parity already filed | Informational | `skills/code-review/SKILL.md:1304-1316` | High |
| F8 | Coverage: `code-review-format.bats:7`, pattern doc example, gate comments left on old shapes | Informational | (several) | High |

## Overall Assessment

The change is consistent with the conventions that matter most to consumers. Loop names keep the label-before-stem shape that loops already write and that the gate's `ownfile` accepts. Every existing reader's glob still matches. The rule is defined once and cited, and old reports keep their names. Nothing breaks an existing consumer. The three Minor findings are wording, and all can be fixed inside this brief's Paths:
- F1: one placeholder in Step 1 can be read as the raw branch.
- F2: the absolute no-collision sentence should be narrowed to what the key guarantees.
- F3: the date-stamp framing left in rubric.md and two SKILL.md lines should become "named per review".

The Informational items record conventions this change sets (the `.`/`..` separators, a fixed loop key) and consumer follow-ups that are already, or should be, in the research doc's "For the dev cycle" list (architecture-review's exact lookup, the gate regex).

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-15-critic-report-names.md, structured per the api-consistency-reviewer skill.
- Answered: yes
- Out of scope: changes in `scripts/`, `workflows/` and `patterns/` (the gate regex, the gate comments, review-fix-loop.md:49, the pattern doc example) are named as consumer drift only. The brief forbids them or they are outside its Paths. Architecture-review's lookup change waits on eval-report regeneration (H3).
- Escalate: nothing
