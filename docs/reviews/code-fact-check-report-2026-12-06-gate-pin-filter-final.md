# Code Fact-Check Report

**Commit:** ce44ea99
**Replication:** k=3
**Repository:** claude-workflows (worktree wt-2026-12-03-gate-pin-filter-drivers)
**Scope:** `git diff refs/heads/main...HEAD` on fix/gate-pin-filter-drivers (scripts/build-loop.sh, four build-loop bats files, the research doc, the brief) and the branch's commit bodies
**Checked:** 2026-12-06
**Total claims checked:** 12 merged clusters (r1 36, r2 27, r3 27 replicate claims)
**Summary:** 0 Incorrect on code or comments; 1 Incorrect on an uneditable commit body (A7, known); 8 Mostly accurate; 1 Unverifiable; the rest Verified.

Merged most-severe-wins from `code-fact-check-report-2026-12-06-gate-pin-filter-final-r1.md`, `-r2.md`, `-r3.md` (each `Commit: ce44ea99`). Clusters 1-10 carry every non-Verified replicate claim; 11-12 group the Verified claims by subject, with per-claim evidence and executed probes in the replicate reports.

---

## Claim 1: commit 80cadb08's body: the unpinned writes give "the content their own git would (git-lfs)"

**Location:** commit 80cadb08 (body)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "holds only for a filter in the repository's own config; a global `git lfs install` is read by no gate call (git_harden, `scripts/lib/dev-cycle-read.sh:370`)" · r1+r3: "270999db's body corrects it"
**Scope:** Covers the claim against git_harden's config isolation; does not establish anything about the code, whose comment is already scoped.
**Legibility-target:** for-author

Known open item A7: the commit cannot be edited; 270999db's body, the comment at `scripts/build-loop.sh:984-999` and the research doc are scoped to repository-local config.

## Claim 2: --merge usage: the raw-read parenthetical sits on the questions.md clause

**Location:** `scripts/build-loop.sh:611-617`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "only the tracked-edits refusal (`:2031`, `...:$bad$FGIT_NOTE`) carries the note; the questions.md refusal (`:2032`) does not and uses `hash-object --no-filters`; move the parenthetical after '(WHY names each such PATH, a rename by its destination)'"
**Scope:** Covers which refusals append FGIT_NOTE; wording only.
**Legibility-target:** for-author

## Claim 3: fgit header "returns 125 without running git"; free_one "A failed fgit read ran no git"

**Location:** `scripts/build-loop.sh:1052-1053`, `:2343`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "fgit has already run its own `git config` and `git ls-files`; 'without running the call' / 'ran no remove' is exact" · r1+r3: "no further git call ran after the refusal (shim log)"
**Scope:** Covers which git processes run before a 125 return.
**Legibility-target:** for-author

## Claim 4: --worktree-base usage "git status or check-ignore failed"

**Location:** `scripts/build-loop.sh:746`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "unchanged line; wt_base can now print fgit's read-failure FGIT_WHY (`:2303`, `:3156`), which it names only loosely; the stray-variable case is unreachable there (caller_gate)"
**Scope:** Covers the refusal texts --worktree-base can print.
**Legibility-target:** for-author

## Claim 5: research doc racily-clean way forward

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "an owner git status in the same second as the write leaves it racily clean; one a second or more later clears it (probe 7)"
**Scope:** Covers the way-forward note's timing.
**Legibility-target:** for-author

## Claim 6: bats case name "passes every gated mode"

**Location:** `test/scripts/build-loop-check.bats:988`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified · r2 detection
**Replicate annotations:** r2: "asserts only --state and --check (`honest()`, `:982-986`); wording inherited from an older sibling"
**Scope:** Covers the case's name against its assertions.
**Legibility-target:** for-author

## Claim 7: research doc cost "about 0.03 s per 100k entries"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "measured 0.047-0.052 s here; pass 3 measured 0.024 s; host-dependent"
**Scope:** Covers the ls-files plus grep step only.
**Legibility-target:** for-author

## Claim 8: bb7bf9da's body "--merge ... did not refuse it"

**Location:** commit bb7bf9da (body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "self-merge --merge already refused through checkout_gate; dad5f52e's body says so"
**Scope:** Commit body; uneditable.
**Legibility-target:** for-author

## Claim 9: dad5f52e's body "hangs the raw-read note on the tracked-edits refusal"

**Location:** commit dad5f52e (body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified (intent)
**Replicate annotations:** r2+r3: "states the intent; the usage text places it on the questions.md clause (Claim 2)"
**Scope:** Commit body.
**Legibility-target:** for-author

## Claim 10: dad5f52e's "(280 ok)"

**Location:** commit dad5f52e (Notes)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=Unverifiable
**Replicate annotations:** r1+r3: "build-loop suites hold 251 cases, the four touched files 158; no record names the 280-case set"
**Scope:** Commit body.
**Legibility-target:** for-orchestrator-synthesis

## Claim 11: "A filter runs in three calls alone" and the comment's other claims (`:984-999`)

**Location:** `scripts/build-loop.sh:984-999`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "every git call enumerated; only checkout-index :2140, merge --ff-only :2150, worktree add :2264 can run a filter; restore paths are a subset of the merge's changed paths" · r1+r2+r3: "a caller's own GIT_CONFIG_PARAMETERS with a non-empty filter.X.process overrides the pins (caller pairs trusted by design); a caller's clean/smudge does not"
**Scope:** Covers every git call in build-loop.sh and its sourced libs.
**Legibility-target:** for-orchestrator-synthesis

## Claim 12: fgit, stray_vars, wt_base, free_one, checkout_gate comments and the 10 bats cases

**Location:** `scripts/build-loop.sh:1020-1088,1700-1722,2296-2310,2338-2348`; the four bats files
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "10/10 cases pass at ce44ea99; 9/10 fail at main (lfs ff case passes on both); 158/158 in the touched files" · r1+r2+r3: "empty clean/smudge/process = no filter; required=false avoids exit 128; -c splits at '='; GIT_CONFIG hides names from git config only; pins reach nested submodules"
**Scope:** Covers fgit extracted verbatim and run in probes.
**Legibility-target:** for-orchestrator-synthesis

## Escalations

None raised by any replicate.

## Verdict stability

12 clusters; all reporting replicates agreed on 7 (Claims 2, 8, 10, 11, 12 and the two single-replicate clusters 4, 6 counted as single samples); disagreed on 5: Claim 1 (r1=Mostly accurate, r2=Incorrect, r3=Mostly accurate), Claim 3 (Verified, Mostly accurate, Verified), Claim 5 (Verified, Mostly accurate, Verified), Claim 7 (Verified, —, Mostly accurate), Claim 9 (—, Mostly accurate, Verified). Agreement rate 7/12 (58%).
