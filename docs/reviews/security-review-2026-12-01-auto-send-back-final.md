# Security Review — fix/auto-send-back-skips-cap-gate, final confirming pass

**Scope:** full branch `git diff main...HEAD` (HEAD 20624360). Security-relevant files: `workflows/review-fix-loop.md` (§ Hard cap, the counter-carry paragraph, the send-back paragraph and its bash block), `test/skills/review-fix-discipline.bats` (two new cases), `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md` (Residual risk). The other `docs/reviews/` files are review artifacts: only the rubric's statuses are in scope.
**Date:** 2026-12-01
**Commit:** 20624360
**Based on:** the merged Stage-1 fact-check summary in the shared block (`docs/reviews/code-fact-check-report.md`); passes 1 and 2 security reports (advisory); threat model H1/S1 from main's `docs/constraints.md` (`git show main:docs/constraints.md`, lines 3 and 15).

Probe provenance: probes ran under `timeout 120` in a fresh `mktemp -d` dir under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/sec3/` (`probe.*/run.sh` and `out.txt`), with the block extracted from the worktree's workflow file by the bats case's own awk, git 2.39.5, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` and `git rev-parse --local-env-vars` unset. The suite run's output is in `sec3/bats-out.txt`. This file is the only thing written in the worktree; HEAD read 20624360 after the probes.

## Trust Boundary Map

```
B1: [loop's committed tip HEAD + work tree, loop-written] → [send-back bash block, lines 35-44, run by the loop] → [pass skips the cap decision and every critic read]
B2: [rubric `Loop closed at` and `Commit:` lines, written by code-review's final pass] → [grep/cut + hex case + equal-commit + ancestor checks] → [REVIEWED, treated as "reviewed"]
B3: [refs/heads/main, moved by other sessions] → [`git merge-base HEAD refs/heads/main` + `git merge-tree --name-only`] → [expected tree and conflicted-path list]
B4: [commits the loop makes after the block exits 0 (the `Cap-exempt:` commit, pr-prep Phase 2)] → [nothing: the block is not re-run] → [tip handed to the dev cycle's merge gate]
B5: [caller env (GIT_DIR, global config) during the suite] → [`pin_hermetic_git` in the run case] → [fixture repo under BATS_TEST_TMPDIR]
```

Input sources:

```
S1: refs/heads/main                        — runtime-mutable (other sessions) — trusted content; untrusted for freshness
S2: RUBRIC's `Loop closed at` / `Commit:`   — runtime-mutable, loop-written    — UNTRUSTED as proof of review (written by the loop it bounds);
                                                                                tolerable as a git rev argument (hex-checked, honest slips only, S1)
S3: HEAD, index and work tree of the checkout — runtime-mutable, loop-written  — UNTRUSTED (the subject of the check)
S4: RUBRIC env var (path)                   — request-time (loop sets it)      — untrusted for correctness; fails closed when unset/missing
S5: block text in workflows/review-fix-loop.md — deploy-time (payload copy)   — trusted (logic) when read from the payload
S6: commits made after the check            — runtime-mutable, loop-written    — UNTRUSTED; unchecked (B4)
S7: caller env vars GIT_DIR / global config — runtime-mutable, inherited       — UNTRUSTED for the suite's git sinks; pinned (B5)
```

Iteration 2 closed pass 2's three Medium findings: the block now refuses a pending merge and a dirty non-`docs/` tree (A6), requires a hex sha equal to the `Commit:` stamp (A7), and the run case calls `pin_hermetic_git` (A8). One honest-slip path is still open: the block checks the tip before the commit that carries `Cap-exempt:`, and nothing checks that commit or the ones after it (B4). The residuals the design accepts are stated in the research doc, except that one.

## Findings

#### 1. The commit that carries `Cap-exempt:` comes after the check and is never checked: a code fix made after a failed test lands as exempt unless the loop obeys one parenthetical

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:47`
**Boundary:** B4 (S6)
**Move:** 4 (time-of-check to time-of-use), 11 (bypass enumeration)
**Confidence:** High on the mechanism (executed); Medium-Low on likelihood
**Legibility-target:** for-author
**Evidence:** "The loop runs it after committing the merge or the fix, then runs its tests (a code fix after a failed test means the cap decision), writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit, and proceeds to Phase 2 of pr-prep."

The order is check → tests → "its next commit" carrying `Cap-exempt:`. That next commit is made after the block exited 0, and no step re-runs the block on it, so whatever it contains is unchecked. The only guard against a code change in it is the parenthetical "a code fix after a failed test means the cap decision", which is the same kind of prose rule the block was introduced to replace (research doc, candidate 4: "an honest slip passes"). Honest slips that reach it: a loop that fixes a failing test in code and commits the fix together with the `Cap-exempt:` line (the natural "make the tests pass, then record" order), or a `git commit -a` that sweeps in a tracked file a test run rewrote. Executed (probe P2): a docs-only gap fix → block exit 0; then a code edit committed with `Cap-exempt: <sha>` in its body → the tip carries the line and an unreviewed code change; the same block re-run on that commit → exit 1. So the block already catches this; it is just not run at the point that matters. The research doc's Residual risk names the self-administered `Cap-exempt:` line (line 59) but not this ordering gap; pass 2's Finding 1 recommendation ("commit it and run the block again") was taken only for the pre-commit half.

**Recommendation:** One sentence in the paragraph: run the block again on the commit that carries `Cap-exempt:` (made after tests pass), and treat a non-zero exit as the cap decision; or write `Cap-exempt:` on an `--allow-empty` commit and re-run the block on it. Add the P2 outcome (a code change in the `Cap-exempt:` commit, block re-run exits 1) to the run case if the wording names the re-run.

#### 2. pr-prep Phase 2 rewrites history after the exemption, and nothing re-runs the block (pre-existing, not introduced here)

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:47` ("proceeds to Phase 2 of pr-prep"); `workflows/pr-prep.md:299-305` (step 4, `git rebase -i origin/main`)
**Boundary:** B4
**Move:** 4
**Confidence:** Medium (read-static; whether step 4 runs on the local-merge path was not traced)
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** pr-prep step 4: "git rebase -i origin/main … Squash WIP commits into logical chunks."

A rebase onto a newer `origin/main` after the exemption can meet a code conflict whose hand resolution no reviewer reads. The same exposure exists for every branch whose final confirming pass is followed by Phase 2, so this change does not create it; it only adds one more path into it. Not a fix round for this branch.

**Recommendation:** None here. If Finding 1's re-run wording is added, placing the re-run after Phase 2's history rewrite would close this path too at no extra cost.

## Untested bypass candidates

- **Rebase or cherry-pick stopped mid-sequence** (`rebase-merge/`, `CHERRY_PICK_HEAD`) with no pending change: HEAD is a committed partial state, and the remaining commits are not checked. Only the `cherry-pick -n` shape was run (probe P3: pending code change → exit 1). A stopped sequence leaves later commits outside the check, the same class as Finding 1.
- **Rename/rename, rename/delete, directory-rename conflicts** in `--name-only` output: expected to list code paths and exit 1. Not run (carried from pass 2).
- **A rubric selected by an honest slip from another branch or an older loop** (`RUBRIC` pointing at a merged branch's rubric): traced statically. Its `Loop closed at` sha is an ancestor of main, so the expected tree equals the merge base and any branch code makes `git diff` non-zero (exit 1). Not executed.
- **Paths quoted by `core.quotePath`**: a quoted `"docs/…"` falls outside `^docs/` and exits 1 (strict direction). Not run.

Because Finding 1 and these candidates remain, the block does not appear in Endorsement Claims as a guardrail.

## Endorsement Claims

- **Claim:** On the committed states it checks, the block at 20624360 exits non-zero for a code edit after review, a pending code edit, a staged code resolution before the merge commit, a committed code-conflict resolution, a kept modify/delete conflict, a ref-named, stamp-mismatched, non-ancestor or missing `Loop closed at` sha, and an unset `RUBRIC`; it exits 0 for a docs-only gap fix without a merge and for a docs-only conflict.
  **Location:** `workflows/review-fix-loop.md:35-44`; `test/skills/review-fix-discipline.bats` (the run case)
  **Evidence:** executed
  **Verified:** `bats test/skills/review-fix-discipline.bats` at 20624360: 7/7 ok, the run case included (`sec3/bats-out.txt`).
  **Not verified:** the commit carrying `Cap-exempt:` (Finding 1) and git versions other than 2.39.5.
  **route: code-fact-check**
- **Claim:** A code conflict that a committed `.gitattributes` `merge=union` line lets `git merge` resolve with no conflict still makes the block exit 1 (it errs strict, not open).
  **Location:** `workflows/review-fix-loop.md:42-44`
  **Evidence:** executed
  **Verified:** probe P1: `git merge` exited 0 with both sides' lines in `list.txt`; the block exited 1. This closes pass 2's untested "reviewed merge driver" candidate for the built-in union driver.
  **Not verified:** a custom merge driver defined in repo config (needs planted config; out of scope under S1).
  **route: code-fact-check**
- **Claim:** A `git cherry-pick -n` that leaves a staged code change makes the block exit 1 via the status guard on line 37, not the `MERGE_HEAD` guard.
  **Location:** `workflows/review-fix-loop.md:37`
  **Evidence:** executed
  **Verified:** probe P3 (`M  code.sh` in status, exit 1).
  **Not verified:** a stopped multi-commit rebase with a clean tree (Untested candidates).

## Primitive sweep

Primitive: exec of git with loop-supplied revisions, and exec of extracted shell text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/review-fix-loop.md:36` `git rev-parse -q --verify MERGE_HEAD` | S3 | none needed | cleared — refuses a pending merge |
| `workflows/review-fix-loop.md:37` `git status --porcelain -- …` | S3 | pathspec copied from pr-prep 1a | cleared — probe P3, run case |
| `workflows/review-fix-loop.md:40` `git rev-parse -q --verify "$REVIEWED^{commit}"` / `"$STAMP^{commit}"` | S2 | hex `case` on REVIEWED; quoted argv | cleared — an unresolvable pair still stops at line 41's error |
| `workflows/review-fix-loop.md:41` `git merge-base --is-ancestor "$REVIEWED" HEAD` | S2, S3 | hex check, equal-commit check | cleared — residual "later sha in both lines" stated (research doc :60) |
| `workflows/review-fix-loop.md:42` `git merge-tree … "$(git merge-base HEAD refs/heads/main)" "$REVIEWED"` | S1, S2, S3 | runs after the ancestor check | cleared — probe P1 (union) errs strict |
| `workflows/review-fix-loop.md:43` conflicted-path filter | merge-tree output | `grep -qv -e '^docs/' -e '^$'` | cleared — non-docs path exits 1 |
| `workflows/review-fix-loop.md:44` `git diff --quiet "<tree>" HEAD -- …` | merge-tree output, S3 | empty OID → git error → non-zero | cleared for the tip it reads; Finding 1 for the commit after it |
| `test/skills/review-fix-discipline.bats:114,156` `bash "$blk"` | S5 (awk-extracted) | `[ -s "$blk" ]` | cleared — payload text, scratch cwd |
| `test/skills/review-fix-discipline.bats:101-185` fixture `git` writes | S7 | `pin_hermetic_git` (line 101) | cleared — rubric Confirmed Good row 2 (orchestrator probe); not re-executed here |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The `Cap-exempt:` commit comes after the check and is never re-checked; a code fix after a failed test lands as exempt unless the loop obeys a parenthetical | Medium | B4 | `workflows/review-fix-loop.md:47` | High (mechanism) / Medium-Low (likelihood) |
| 2 | pr-prep Phase 2 rewrites history after the exemption (pre-existing) | Informational | B4 | `workflows/pr-prep.md:299-305` | Medium |

## Overall Assessment

The block itself is sound on the states it reads: every slip shape from passes 1 and 2 now fails closed (suite 7/7; probes P1 and P3 add a union-merge conflict and a staged cherry-pick, both exit 1). One honest-slip path remains, and it lies in the paragraph's ordering, not the block: the `Cap-exempt:` commit is made after the check, so a code fix bundled into it skips both the cap decision and any review, guarded only by a prose parenthetical (Finding 1, Medium under the floor rule, executed). It is fixable in place with one sentence that re-runs the existing block on that commit. The accepted residuals (semantic merge breakage, unread post-cap `docs/` content, checkout config under S1, the self-reported `Cap-exempt:` line, a later sha in both rubric lines) are all stated in the research doc's Residual risk section; Finding 1's ordering gap is the one that is not. No findings rise above Medium; endorsement claims are executed but routed for verdict.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a markdown report saved to docs/reviews/security-review-2026-12-01-auto-send-back-final.md in the worktree, structured per the security-reviewer skill.
- **Answered:** yes. (a) Does any honest slip still let unreviewed code skip the cap decision? Yes, one: code in the commit that carries `Cap-exempt:`, made after the check (Finding 1, executed). Every other probed slip fails closed. (b) Are the accepted residuals stated? Yes for the five the design names (research doc lines 56-60); Finding 1's ordering gap is not among them and should be either fixed or added.
- **Out of scope:** hostile-author shapes (a forged rubric, planted merge drivers or config; constraint S1); the other agents' reports; fact-check record findings (rubric table split, commit-message counts) with no security consequence.
- **Escalate:** Finding 1 to the orchestrator as one 🟡 row (one sentence plus an optional run-case outcome). Finding 2 is a 🟢/Informational record only.
- **Decisions I made:** I rated Finding 1 Medium despite the prose parenthetical, per the floor rule: the parenthetical is exactly the kind of prose guard the research doc rejects for honest slips (candidate 4), and the block would catch the case if re-run. I did not treat the checkout-config residual as an H1 breach: the block is the loop's own self-check under a cap the loop already administers, and no gate (`scripts/build-loop.sh --check`) reads it, so it is not gate logic sourced from the checkout; the research doc states it under S1. I did not re-execute the `GIT_DIR` isolation probe (rubric Confirmed Good row 2 records the orchestrator's run).
