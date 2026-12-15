Commit: 4fc5f9ac

# Architecture Review — fix/critic-report-names

**Scope:** `git diff main...fix/critic-report-names` at 4fc5f9ac (loop pass, full-branch scope)
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary of `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (k=1 loop pass)

**Scope check:** in scope under *Data models*. The diff redefines a persisted contract: the file names of every report code-review writes under `docs/reviews/`. Other modules read those names: the build-loop gate (`ownfile` in `scripts/lib/dev-cycle-read.sh`, `rubric_lines` in `scripts/lib/rubric-check.sh`), the digest's out-of-loop landings section (`scripts/lib/landings.sh`), workflows (`pr-prep.md`) and other skills (`architecture-review`). A new test also sources gate code.

**Trust-boundary cross-reference:** no-op. No security review for this key (`security-review-2026-12-15-critic-report-names.md`) existed when this was written. The newest file by mtime, `docs/reviews/security-review-2026-12-15-mod-gap.md`, reviews another diff. No finding below recommends moving the self-merge floor or any other gate boundary.

## Dependency Map

- **Rule owner:** `skills/code-review/SKILL.md` § Output Locations. It now holds the only statement of the name grammar `<kind>[-r<N>]-<key>.md`. The key is the brief stem in a build loop, and `<date>.<branch with / as ..>` otherwise.
- **Citers inside the skill:** Step 1's loop-pass range, the Stage 1 replicate, merge and guard paths, Stage 2 step 6, Stage 2.5, and Deliverable 2. `references/rubric.md` cites Output Locations by link. These dependencies point inward, toward the one rule.
- **Gate code that reads the names (not changed, read-only from the skill's side):**
  - `ownfile` (`scripts/lib/dev-cycle-read.sh:1049-1054`) decides which added review is a loop's own.
  - `rubric_lines` (`scripts/lib/rubric-check.sh:281`) groups and reads rubrics. It has two callers: the build-loop gate's `--check` and the digest's section 6b in `scripts/lib/landings.sh:91`, which covers code that landed outside the build loop.
- **New edge:** `test/skills/code-review-report-names.bats` sources `scripts/lib/dev-cycle-read.sh` and calls the real `ownfile`. This is a contract test, written from the consumer's side, against gate code.
- **Readers that pick a report by kind glob and recency:** `skills/architecture-review/SKILL.md:209-220`, `workflows/pr-prep.md:237` and `test/skills/helpers.bash` `latest_rubric`, which has no caller.
- **How dependencies flow:** the skill text, a portable artifact installed globally, now names a repo-specific gate function by path, as a fact it relies on. The gate does not depend on the skill. It does carry comments claiming to mirror how "skills/code-review/SKILL.md finds" the rubric, and those comments are now stale (A1).

## Findings

#### A1. The rubric-name grammar now has two disagreeing sources, and the consumer that reads non-loop rubrics is the one that breaks

**Severity:** Coupling
**Location:** `scripts/lib/rubric-check.sh:241-243,291` (unchanged gate code) vs `skills/code-review/SKILL.md:1304-1308`; consumer `scripts/lib/landings.sh:1-5,91`; research note `docs/working/research-2026-12-15-critic-report-names.md:164`
**Move:** 7 (coupling surface), 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `scripts/lib/rubric-check.sh:291`: `if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then`
- `scripts/lib/rubric-check.sh:241-243`: `# "-code-review-rubric", ending .md. Of the canonical names` / `# (code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read, the` / `# loop's rubric as skills/code-review/SKILL.md finds it.`
- `skills/code-review/SKILL.md:1304-1305`: `- **Otherwise**: \`<date>.<branch>\`, the review's date, a \`.\`, then the branch under review`
- `scripts/lib/landings.sh:2-5`: `# The digest's section 6b ...: code` / `# that reached the default branch outside the build loop, each landing with` / `# the code-review rubric it carried, read by lib/rubric-check.sh's rubric_lines.`
- Research doc :164: `A non-loop rubric (\`code-review-rubric-<date>.<branch>.md\`) does not match, so the reader would read every one rather than supersede older dates. That is harmless for loops, which never write that shape.`

The rubric name now follows two grammars. The skill emits `code-review-rubric-<date>.<branch>.md` outside a build loop, but the gate's reader still groups only `DATE-SLUG`. A probe of the regex confirms that `code-review-rubric-2026-12-15.feat..x.md` and `…-2026-12-16.feat..x.md` both fall through to "read every one".

The research doc treats this as harmless because loops never write the `.` shape. But `rubric_lines` has a second caller, `landings.sh`, which runs for exactly the out-of-loop landings that write it. When a hand-run review crosses midnight, the skill's rule starts a new dated file and carries the open rows forward into it. The digest then reads both files. The older file's open rows print as `open` next to the newer file's `Carried` rows, so the owner sees false-open advisory lines.

The comment at :241-243 also says the reader mirrors how the skill finds the rubric, and that is no longer true. Two modules now hold the rubric grammar (S3), and the change was made to only one of them.

**Recommendation:** The gate is out of this brief's Paths, so no code change belongs here. Correct the research doc's "For the dev cycle" bullet to name `landings.sh` (digest 6b) as the affected consumer and drop "harmless". The follow-up gate change would add a `.` arm grouped on `<branch>`, for example `^code-review-rubric-(DATE)\.(.+)\.md$`, alongside the existing `-` arm, and update the comments at `rubric-check.sh:241-243` and `build-loop.sh:530-531`. That follow-up then becomes a concrete gate-review item, not an optional parity tweak.

#### A2. Choosing the key, the one input that decides whether a loop's reports pass `ownfile`, rests on inference from context, not on a mechanical signal

**Severity:** Coupling
**Location:** `skills/code-review/SKILL.md:1298-1303`; `scripts/build-loop.sh:2473,2475` (loop prompt, unchanged)
**Move:** 7 (control coupling through implicit context), 3 (module boundary)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `skills/code-review/SKILL.md:1298-1299`: `- **In a build loop** (the review serves a brief, \`docs/working/briefs/<stem>.md\`, as the` / `loop's instructions say): \`<stem>\`, the brief's file name without \`.md\`, e.g.`
- `scripts/build-loop.sh:2473`: `You are the build loop for $a (dispatch $4 of at most $DISPATCH_CAP). Your worktree is $DIR, on branch $br, whose tip is $5. ...`
- Brief on main: `Branch: fix/critic-report-names`

A single binary choice selects the whole naming branch: "am I in a build loop, and which stem?" The skill leaves that choice to whatever "the loop's instructions say". The loop prompt never mentions review names or a key. It names the brief path, and the orchestrator has to make the connection.

The same inference also has to survive into any sub-agent or replicate that code-review briefs. If it slips, every report is written as `<date>.<branch>`, `ownfile` refuses them, and the floor turns a self-merge into an owner merge entry. That failure is loud, which satisfies H2, but it spends the owner's attention (S10). This is the coupling the old shape suffered from in a different form: loops already wrote stem names "to pass that rule" because no shared signal existed.

A re-checkable signal is already in the repo. Every brief carries a column-0 `Branch: NAME` line (dev-cycle SKILL.md:1086), and dev-cycle tooling already reads those lines.

**Recommendation:** Make the in-a-loop test in Output Locations mechanical, in one sentence inside this brief's Paths. For example: "the key is `<stem>` when a brief under `docs/working/briefs/` (or `closed/`) on the default branch has a `Branch:` line naming the branch under review". If a future gate review adds one line to `loop_prompt` naming the key, the two would agree, but the brief-lookup rule alone removes the dependence on prompt wording.

#### A3. The gate's own-file rule is a suffix test, so the `-`/`.` discriminator in the key grammar does not reach it, and the test name says more than it checks

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1053`; `test/skills/code-review-report-names.bats:131-145`
**Move:** 3 (module boundary), 7
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/dev-cycle-read.sh:1053`: `[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]`
- `test/skills/code-review-report-names.bats:131`: `@test "every build-loop name passes the gate's real own-file rule, and other keys do not" {`
- `test/skills/code-review-report-names.bats:141-143`: `run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \` / `"docs/reviews/$(review_name "$k" "$l" "$(branch_key 2026-12-15 fix/critic-report-names)")" "$stem"` (the test continues to :145 with the status assertion and loop end)

The new grammar can separate a stem key (`-` after the date) from a branch key (`.` after the date). `ownfile` only asks whether the name ends `-<stem>.md`. A non-loop key for a branch whose name ends `-<stem>` (for example `x-2026-12-15-critic-report-names`) still passes. Fact-check Claim 35 reports probe rc=0.

The armed case tests a single branch key, so the test title "other keys do not" claims more than it shows. The practical impact is low: it needs a contrived branch name on a loop's own branch. Still, the gate's ownership boundary and the skill's grammar are not aligned, and nothing records that.

**Recommendation:** Rename the test, or word its armed comment as "a branch key for this brief's own branch is not the brief's own". Record the suffix-match gap in the research doc's "For the dev cycle" section next to A1's note, so a later gate change can tighten `ownfile` to `<kind>[-r<N>]-<stem>.md` if wanted.

#### A4. New edge from skill tests to gate code that the gate library's maintenance header does not list

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:18,137,141`; `scripts/lib/dev-cycle-read.sh:13-14`
**Move:** 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `test/skills/code-review-report-names.bats:18`: `LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"`
- `scripts/lib/dev-cycle-read.sh:13-14`: `# of scripts/ with its lib/ is self-contained. A change here must pass` / `# test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats).`

The direction is right. The skill's test calls the real `ownfile` and does not copy it, which keeps the rule's truth in the gate (S3), and a later change to `ownfile` that breaks loop names fails a test. The gate library's header, though, tells a maintainer which suites a change must pass, and this suite is not on the list. The contract therefore surfaces only when the health check runs the full set. The skill text itself (`SKILL.md:1301-1302`) now also names a repo-specific gate function by path. Outside this repo that only means the build-loop bullet never applies, and naming falls back to the branch key without harm.

**Recommendation:** In the A1 gate follow-up, add `test/skills/code-review-report-names.bats` to the header list at `dev-cycle-read.sh:13-14`. Nothing to change on this branch.

#### A5. Readers that pick "the latest" report by kind glob assume name order is time order, which the new keys no longer guarantee

**Severity:** Informational
**Location:** `skills/architecture-review/SKILL.md:209-220`; `workflows/pr-prep.md:237`; `test/skills/helpers.bash:92-96`
**Move:** 7
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence:
- `skills/architecture-review/SKILL.md:212`: `If one or more matching files exist, read the most recent and locate its **Trust`
- `workflows/pr-prep.md:237`: `` where `<sha>` is the `Commit:` stamp at the top of this unit's previous rubric (`docs/reviews/code-review-rubric-*.md`) ``
- `test/skills/helpers.bash` (diff): `# Locations) so each review's findings survive the next review; every key starts with` / `# an ISO date, so lexical glob order is date order and the last match is the newest.`

A loop key carries the brief's date, which stays fixed for the loop's whole life. On the same date, `-` (stem) sorts before `.` (branch). Lexical order within a kind is therefore no longer review order. The `helpers.bash` comment says it is (fact-check Claim 37 notes that `latest_rubric` has no caller). The new grammar also gives every consumer a deterministic per-review handle, `<kind>-<key>.md`, which these readers do not use yet. All three files are outside Paths or were deliberately left alone (critic eval stamps), so this is a coverage note.

**Recommendation:** For synthesis: list these readers as follow-up candidates to key on `<kind>-<key>.md`. The one to correct on this branch is the `helpers.bash` comment, which can drop "so lexical glob order is date order".

## What Looks Good

- **One rule, cited.** The grammar is stated once, in Output Locations. `references/rubric.md` links to it and does not restate it, and a bats case counts the defining phrase so it cannot be restated silently. This fits S3.
- **Prefix-free, label-before-key grammar.** The kinds form a fixed, prefix-free set, and the replicate label now sits before a key that always starts with a date. Together these remove the suffix-collision class (`fix/foo-r1` vs `fix/foo`) by construction rather than by convention. The stale-replicate guard is correspondingly simpler: three exact names, and no glob can over-match.
- **Contract test against the real consumer.** Calling `ownfile` itself is better than a copied predicate, because the test fails if either side drifts.
- **Scope discipline.** Gate code, workflows and the critic skills' standalone paths were left untouched. That preserves the critic eval stamps (H3), keeps the change a single `git revert` (S8), and lists the cross-module follow-ups in one research section.
- **Fewer reader variants.** Dropping per-pass labels (`-p1`, `-final`) means Step 1, the guard and Stage 2.5 each read one name per review.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| A1 | Rubric grammar has two sources; digest 6b (`landings.sh`) misgroups non-loop rubrics; research note calls it harmless | Coupling | `scripts/lib/rubric-check.sh:241-243,291`; `docs/working/research-2026-12-15-critic-report-names.md:164` | High |
| A2 | Loop-vs-branch key choice is inferred from prompt context; a mechanical `Branch:` lookup exists | Coupling | `skills/code-review/SKILL.md:1298-1303` | Medium |
| A3 | `ownfile` suffix match ignores the `-`/`.` discriminator; test title claims "other keys do not" from one key | Minor | `test/skills/code-review-report-names.bats:131-145` | Medium |
| A4 | New skill-test → gate-lib edge missing from the lib's must-pass list | Informational | `scripts/lib/dev-cycle-read.sh:13-14` | High |
| A5 | "Latest by glob" readers assume name order is time order | Informational | `skills/architecture-review/SKILL.md:212`; `workflows/pr-prep.md:237`; `test/skills/helpers.bash` | Medium |

## Overall Assessment

The change improves structure. It replaces several drifting name conventions with one prefix-free grammar that has a single owner, and it ties loop names to the gate through a test that calls the gate's real code. No structural (red) problem was found.

The main concern is A1. The rubric-name grammar is a contract shared with gate code this brief may not touch. The research doc's hand-off note judges the resulting mismatch harmless, but it overlooks `landings.sh`, the one consumer that reads exactly the new non-loop shape. That note needs correcting so the follow-up is filed as a real gate item.

A2 is the other fix that belongs on this branch. Turning "in a build loop" into a lookup of the brief's `Branch:` line is one sentence of skill text. It removes the dependence on prompt wording for the input that decides whether a loop's reports pass `ownfile`.

Both can be fixed in place, and neither calls for restructuring.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/architecture-review-2026-12-15-critic-report-names.md, structured per the architecture-review skill.
- Answered: yes
- Out of scope: the fixes A1 and A4 recommend are in gate code (`scripts/lib/`), which the brief forbids changing; they are follow-up items, not fix rounds on this branch. Security, performance and naming-consistency aspects were left to the other critics.
- Escalate: nothing
