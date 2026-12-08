Commit: 11645436

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..11645436` (pass 2, run as a final confirming pass); `docs/reviews/` context only
**Checked:** 2026-12-06
**Total claims checked:** 18 clusters (r1 17, r2 20, r3 18 claims)
**Summary:** 16 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Commit:** 11645436
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-06-removal-followup-final-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 11645436`).

## Claim 1: "The code runs lookup (2) for every token, after (1), with no `continue` between them"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-14`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-603`); does not establish `_shell_refs`' tokenizer beyond the shapes probed.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Verified
**Replicate annotations:** r1+r2+r3: "`if not base: continue` (`:596-597`) sits between (1) and (2), so (2) is skipped for a token with an empty basename; such a token names no file, conclusion unaffected"

`scripts/hermeticity-lint:596-597`: `if not base:` / `continue`.

## Claim 2: "gives 11,016 deletions, because the merge also carries the unit's four docs commits"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:25-28`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11,016 figure and its cause; does not attribute the six extra net deletions per commit.
**Replicate verdicts:** r1=Verified · r2=Mostly Accurate · r3=Verified
**Replicate annotations:** r2: "the merge carries eight commits after 9c392ac1 (four `docs:`, three `docs(reviews):`, one empty handoff), not four" · r1: "the extra 6 lines come from 30aa4603, 36f4deee and 82fb31b8; 053c9a62 deletes nothing" · r3: "two review-artifact commits and an empty handoff commit also ride along; none deletes lines from pre-branch files"

`git log --oneline dc54a442^1..dc54a442^2` lists 9 commits including 9c392ac1.

## Claim 3: All other clusters

**Location:** branch diff (`scripts/hermeticity-lint:569-572`, `hooks/log-usage-post.sh:13-17`, `docs/decisions/log.md` row 93, the removal research doc's correction notes, this unit's research doc, both commit messages)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Row 93 counts (11,010; 10,764 in 33 files; ~10,600 at the 2026-12-03 doc's line 204) re-run; lint lookup order probed (r2, r3); skill-usage-report run on a test log (r2); live-verify gate probed with only the hook staged, exit 0 at `:128`, and a `devcontainer-config/` control, exit 2 (r3); FP-023/FP-168 at `docs/failure-patterns.md:165`/`:310`; 36f4deee's diff to the repo rules file is exactly the two clauses.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (every remaining cluster)
**Replicate annotations:** r1+r2+r3: "(2) skips an empty-basename token (`:596-597`)" on the docstring claim · r3: "'Failure-pattern grep: none' is a judgment; the keywords match eight entries, none about a comment or record left stale after a removal"

## Escalations

None.

## Verdict stability

18 clusters; 16 unanimous; 2 disagreed (Claim 1: r1, r2 Mostly Accurate, r3 Verified; Claim 2: r2 Mostly Accurate, r1, r3 Verified). Agreement 16/18 (89%).
