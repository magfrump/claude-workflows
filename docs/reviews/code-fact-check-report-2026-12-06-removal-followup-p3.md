Commit: 3d202192

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..3d202192` (pass 3, final confirming pass); `docs/reviews/` context only
**Checked:** 2026-12-06
**Total claims checked:** 19 clusters (r1 16, r2 19, r3 15 claims)
**Summary:** 17 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable
**Commit:** 3d202192
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-06-removal-followup-p3-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 3d202192`).

## Claim 1: "the eight commits after 9c392ac1 (...), three of which delete lines"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:27-28`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-commit deletion counts of the eight commits; does not change the 11,016 figure or its cause.
**Replicate verdicts:** r1=Mostly Accurate · r2=Incorrect · r3=Mostly Accurate
**Replicate annotations:** r1+r2+r3: "four commits delete lines (30aa4603 41, 36f4deee 21, 22134b18 4, 82fb31b8 1); 22134b18's four are in a rubric the branch itself added in a3740e8f, so only three delete lines that were on main" · r2: "no figure in row 93 depends on it"

Doc-only (tier policy T: 🟡).

## Claim 2: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1)"

**Location:** `scripts/hermeticity-lint:569`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` (`:561-603`); a token with an empty basename skips (2) via `:596-597`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly Accurate
**Replicate annotations:** r3: "a token with an empty basename (probe: `'scripts/'`) is skipped and resolves to nothing; harmless, it names no file" · r1+r2: "the only `continue` (`:596-597`) skips only an empty basename" · r2: "a `$VAR` inside the basename resolves through neither lookup"

## Claim 3: All other clusters

**Location:** branch diff (`hooks/log-usage-post.sh:13-17`, `docs/decisions/log.md` row 93, the removal research doc's correction notes, this unit's research doc, three commit messages)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Row 93 counts re-run by all three; lint lookup order probed (r1, r3); live-verify gate probed with only the hook staged, exit 0, and a `devcontainer-config/` control, exit 2 (r1, r2, r3); skill-usage-report run on a test log (r3); FP-023/FP-168 at `docs/failure-patterns.md:165`/`:310`; 36f4deee's diff is exactly the two clauses; the named bats suites and lint exit 0 (r2).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (every remaining cluster)
**Replicate annotations:** r1: "consumers of the usage log outside the repo not checked"

## Escalations

None.

## Verdict stability

19 clusters; 17 unanimous; 2 disagreed (Claim 1: r1, r3 Mostly Accurate, r2 Incorrect; Claim 2: r3 Mostly Accurate, r1, r2 Verified). Agreement 17/19 (89%).
