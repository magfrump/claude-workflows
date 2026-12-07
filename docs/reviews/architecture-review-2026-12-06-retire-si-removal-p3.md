Commit: 36f4deee

# Architecture Review — chore/retire-self-improvement (removal unit, pass 3, final confirming pass)

**Scope:** `git diff d077d614...HEAD` (33 files deleted, 10,764 lines). Since pass 2 (30aa4603), the only code-adjacent edits are in commit 36f4deee: `.shellcheckrc` (comment), `CLAUDE.md:10` (rule wording), `docs/decisions/log.md` row 93, `guides/cross-project-setup.md:45`, `scripts/hermeticity/adapters/README.md:69-73` and `bash.json:29` (the `_search_dirs_comment`).
**Date:** 2026-12-06
**Based on:** Stage-1 code fact-check, pass 3, k=3 merged (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3.md`); previous passes `architecture-review-2026-12-06-retire-si-removal.md` (Commit: 053c9a62) and `-final.md` (Commit: 30aa4603); rubric `code-review-rubric-2026-12-06-chore-retire-self-improvement.md`
**Scope check:** in scope. A subsystem and five `scripts/lib` modules are removed (module structure). Health check 10 leaves the composition root, a shared headless-flags builder is replaced by a prose rule, and the hermeticity lint's resolver configuration (`search_dirs`) changes (all cross-cutting).

Trust-boundary cross-reference: `docs/reviews/security-review-2026-12-06-retire-si-removal-final.md` (Commit: `30aa4603`). That is the pass-2 HEAD, not HEAD `36f4deee`, so the security review predates this diff's last commit and a boundary may be stale. That commit changed only comments and docs, so the map still fits. Finding 1 sits on its `B1` (`[test suite text (agent-written .bats/.bash)] → [hermeticity-lint closure + stub scan, bash.json search_dirs] → [gate verdict: "no unstubbed network spawns"]`). No recommendation here moves that boundary.
**Legibility-target:** for-orchestrator-synthesis

## Dependency Map

Nothing changed in the dependency graph since pass 2. Commit 36f4deee edits only comments, docs and rule text. I re-ran the mechanical checks at HEAD (scratch script under the review3 scratch dir; nothing in the repo was modified):

- **Deletions:** `git diff --stat --diff-filter=D d077d614...HEAD` reports `33 files changed, 10764 deletions(-)`, the same set as in passes 1 and 2.
- **No dangling edges.** I ran `git grep` over the live trees (`scripts hooks test skills workflows guides devcontainer-config profiles install.sh *.json global-instructions patterns commands .gitignore CLAUDE.md AGENTS.md`, excluding recorded transcripts) for each deleted script, library, `claude_headless_flags`, `q125-verify`, `validation-gates.md`, `flag-removal-candidates` and `archive-working-docs`. It finds only history comments (`bash.json:24`, `guides/test-hermeticity.md:30`, `scripts/skill-usage-report.sh:104`, `test/hermeticity-lint.bats:466`), the negative assertion at `test/scripts/board.bats:231`, and the `.gitignore:19` comment (finding 3). No `source`, call, health-check `main()` entry or install wiring points at a deleted path.
- **Hermeticity lint.** The engine (`scripts/hermeticity-lint`) is unchanged and reads `adapters/bash.json` as configuration, so dependencies still flow from config to engine. `scripts/hermeticity-lint --root .` exits 0. `bats test/hermeticity-lint.bats test/scripts/skill-paths.bats` exits 0 with 75 ok.
- **Surviving shared libs** (`log-format.sh`, `preflight.sh`, `skill-paths.sh`, `migrations.sh`, `test/lib/hermetic-env.bash`) keep their live callers, as in pass 2.

The removal deletes a consumer at the top of the graph and reverses no dependency.

## Status of earlier findings

| Earlier finding | Status at 36f4deee |
|---|---|
| Pass 1 #1 / pass 2 #2: `classify_skill_path` orphaned (rubric C4) | Still open. Deferred by choice to the subtraction-pass port. |
| Pass 1 #2: README "enumerating dirs does not work" vs new search dir (C3) | Fixed in pass 1 |
| Pass 1 #3 / pass 2 #4: headless rule is prose only and its caller list reads as exhaustive (C7) | Wording **fixed**: "(live ones: …)" and "(`scripts/lite-review.py` does not pass it yet)". The structural point (no code guard for a third caller) is deferred under C7. |
| Pass 2 #1: README/JSON describe `search_dirs` as a variable-path fallback | **Fixed in the branch's own sentences** (README:69-73, bash.json:29). Adjacent sentences that predate the branch still say "fallback". See finding 1. |
| Pass 2 #3: `.gitignore:19` tense (C11) | Won't-Fix. The brief keeps `.gitignore` lines out of scope. Restated below as informational only. |

## Findings

#### 1. The adapter's `search_dirs` contract is now described two ways in the same files (residual of pass 2 #1)

**Severity:** Minor
**Location:** `scripts/hermeticity/adapters/README.md:50-53` vs `:69-73`; `scripts/hermeticity/adapters/bash.json:24` vs `:29`; engine docstring `scripts/hermeticity-lint:568-570`
**Move:** 3 (module boundary), 7 (coupling)
**Confidence:** High
**Legibility-target:** for-author

The fix commit rewrote the sentences the branch added, and they now match the resolver. In `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-602`, read in full), step (2) runs for every token and appends matches to what step (1) found. But the `closure` section's older description and the engine docstring still call `search_dirs` "the fallback". So a maintainer reading either file meets two opposite contracts a few lines apart. The README's `resolve` bullet comes first and is the one a reader meets first. Stage 1 already reports this as Claim 1 (Incorrect, all three replicates). I do not raise it as a new defect. It stays here because the architectural consequence is the one pass 2 named: the config's documented reach should match its effective reach, which is wider. That matters to whoever next adds a dir under `B1`. The cost is a doc edit with no structural change. The engine docstring is an enforcement file, so editing it carries the `Live-verified:` trailer cost, and it can wait.

**Evidence:**
```
50:- `resolve: "basename_in_dirs"` — resolves **relative to the referring file first** (what bats and the shell
51:  actually do: `load helpers` in `test/skills/foo.bats` means `test/skills/helpers.bash`), then falls back to
52:  the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a
53:  variable (`source "$BATS_TEST_DIRNAME/../scripts/x.sh"`) and cannot be resolved literally. `extensions` lets
```
```
71:is the only lookup that can resolve a path built from a variable. So each dir added there widens every
72:suite's closure. `test/skills` joined it when the self-improvement loop was retired, so `generate-reports.bats`'s
```
(README excerpt truncated: the paragraph begins at line 69, "the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as", and ends at line 73 with the `GEN=` reason.)
`bash.json:24` (excerpt; the line is one long `_comment` string): `Resolution is relative to the referring file first (what bats does — `load helpers` means helpers.bash NEXT TO THE SUITE), with search_dirs as the fallback for variable-built paths.`
`bash.json:29` (excerpt): `The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included) on top of the resolution relative to the referring file, so each dir added widens every suite's closure.`

**Recommendation:** Change "then falls back to" at README:51-52 and "with search_dirs as the fallback" at bash.json:24 to "and also searches", so each file states one contract. Leave the engine docstring for a later engine edit. Not a merge blocker.

#### 2. `classify_skill_path` stays orphaned (carried, deferred as C4)

**Severity:** Minor
**Location:** `scripts/lib/skill-paths.sh:86-101`
**Move:** orphan sweep
**Confidence:** High
**Legibility-target:** for-author

Unchanged since pass 1. `git grep classify_skill_path` over live code finds only the definition and `test/scripts/skill-paths.bats:88-124`. I list it again only so the final pass shows it is still open by choice and was not missed. The research doc names the subtraction-pass brief as its owner.

**Evidence:**
```
86:classify_skill_path() {
```

**Recommendation:** Keep the deferral. The subtraction-pass brief should either delete it or reuse it.

#### 3. `.gitignore` comment says the deleted loop "writes" an ignored dir (carried, Won't-Fix C11)

**Severity:** Informational
**Location:** `.gitignore:18-19`
**Move:** orphan sweep
**Confidence:** High
**Legibility-target:** for-author

The rubric disposes of this as Won't-Fix (the brief puts `.gitignore` lines out of scope). The ignore patterns cost nothing and should stay for old checkouts. Only the tense of the comment is wrong. No action is requested in this unit.

**Evidence:**
```
18:# Self-improvement code-review rubric archive: a local-only calibration corpus
19:# (Q-036). scripts/self-improvement.sh writes it; it is never committed.
```

**Recommendation:** None for this unit.

## What Looks Good

- **The excision is still clean at HEAD.** Each deleted module was a consumer. The mechanical grep finds only history, and the whole-tree lint and the adapter's anchor suite pass.
- **The `search_dirs` rewrite says what the resolver does.** It states the side effect a maintainer needs ("each dir added there widens every suite's closure") and keeps the variable-path rationale. The engine/config boundary is untouched: only `bash.json` data and docs changed.
- **The headless rule no longer reads as a complete registry.** "live ones:" marks the list as current callers. The admitted gap ("does not pass it yet") turns a silent non-compliance into a recorded one. That fits the decision to replace the deleted builder with a prose rule while there are only two callers.
- **The `.shellcheckrc` rationale was rewritten to name the current reasons** for keeping SC1091 off. It no longer leans on the retired loop's worktrees, so the suppression stays justified now that its first reason is gone.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Pre-existing "fallback" sentences next to the branch's new "additive" ones give two contracts for `search_dirs` (on `B1`; Stage-1 Claim 1) | Minor | `scripts/hermeticity/adapters/README.md:50-53`, `bash.json:24` | High |
| 2 | `classify_skill_path` has no production caller (deferred, C4) | Minor | `scripts/lib/skill-paths.sh:86` | High |
| 3 | `.gitignore` comment tense (Won't-Fix, C11) | Informational | `.gitignore:18-19` | High |

## Overall Assessment

The branch keeps the system's structure intact. The self-improvement subsystem is removed as a leaf, and no `source`, call, health-check or install edge still points at a deleted path. Pass 3 found nothing new at Structural or Coupling severity. Pass 2's main finding (the `search_dirs` docs were narrower than the engine) is fixed in the sentences this branch wrote. What remains is pre-existing wording in the same two files that now contradicts the fix. Stage 1 already flags it, and it is a two-phrase doc edit. The other two items were deliberately deferred or declined in the rubric. From an architecture standpoint nothing blocks the merge. The most important structural point to carry forward is unchanged: with the shared builder gone, the headless-flags rule is enforced only by prose (C7). It should regain a code guard when a third in-repo `claude -p` caller appears.
**Legibility-target:** for-orchestrator-synthesis

## Goal-Alignment Note
- Success criterion (restated verbatim): An architecture review saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/architecture-review-2026-12-06-retire-si-removal-p3.md, structured per the architecture-review skill, first line `Commit: 36f4deee`.
- Answered: yes
- Out of scope: the accuracy of comments and records outside their structural effect (Stage-1 Claims 2-7); whether `lite-review.py` should add `--strict-mcp-config` (security, C7)
- Escalate: nothing
