# Code Fact-Check Report

**Commit:** d59141d3
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers)
**Scope:** `git diff d76eb925..d59141d3` for scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, and the commit messages of 80cadb08 and 270999db (final confirming pass)
**Checked:** 2026-12-03
**Total claims checked:** 10 merged clusters (from r1 31, r2 40, r3 49 replicate claims)
**Summary:** 4 verified (grouped clusters), 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Merged most-severe-wins from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (each `Commit: d59141d3`). Clusters 1-6 carry every non-Verified replicate claim. Clusters 7-10 group the replicates' Verified claims by subject; the per-claim evidence stays in the replicate reports.

## Claim 1: Commit 270999db Notes: wt_base's whole-index scan (perf F3) and the enumeration window (security F2) "are deferred residuals, named in the research doc"

**Location:** commit 270999db body, `Notes:` line
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the research doc at d59141d3 (residuals section); does not establish anything about the code.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "the enumeration window is named; the wt_base scan is recorded only in the pass-1 rubric row C3" · r1: "fix: one residual line in the research doc, or accept the rubric row as the record"

The research doc's residuals list the enumeration window but not wt_base's whole-index scan; only rubric row C3 records it. The commit cannot be edited; adding the residual line makes the note true.

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:44-52`; `git show -s 270999db`

---

## Claim 2: Commit 80cadb08: the unpinned writes give "(git-lfs) content their own git would"

**Location:** commit 80cadb08 body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers lfs-shaped filters configured globally vs repository-locally; does not establish behaviour of real git-lfs binaries.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "270999db's body already corrects it; nothing more to do"

False when the filter is defined in global config (git_harden sets GIT_CONFIG_GLOBAL=/dev/null). Immutable history; corrected in 270999db.

**Evidence:** `git show -s 80cadb08`, `git show -s 270999db`, r3 probe4.out

---

## Claim 3: "For a filter in the repository's own config ... each writes the content the owner's own git would"; research doc "The writes produce what the owner's own git would"

**Location:** `scripts/build-loop.sh:976-985`; `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30,50`; 270999db correction paragraph
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers attribute source (repo vs core.attributesFile) and config source; does not establish other git versions than 2.39.5.
**Replicate verdicts:** r1=Verified · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r3: "also needs the selecting attribute to come from the repository: the gate pins core.attributesFile=/dev/null; probe with the attribute only in the user's attributes file gave content for the owner's git and a pointer for the gate" · r2: "research doc :30 and :50 still lack the repo-local qualifier that :29 and :46 state"

**Evidence:** r3 probe3.out; research doc lines quoted by r2

---

## Claim 4: Site table modes and "--start's worktree add"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11-19`; `scripts/build-loop.sh` state_gate comment
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the callers of wt_base, dispatch and land; does not establish anything about filters.
**Replicate verdicts:** r1=Mostly Accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "--prompt also reaches wt_base and worktree add; --land-cycle also reaches land"

**Evidence:** r1 claims 4, 13b

---

## Claim 5: Usage header refusal lists (--check and kept lines)

**Location:** `scripts/build-loop.sh:405-413,697-710`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header against fgit's FGIT_WHY texts and the call sites' printed lines.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r1: "omits 'the submodules ... could not be listed'; --free-worktrees header lists unreadable drivers as a separate cause but it prints inside 'git refused (...)'" · r2+r3: "'(its timestamps changed)' omits the racily-clean case the refusal note names"

**Evidence:** r1 claims 11, 12; r2 claim 17b; r3 claim 16

---

## Claim 6: Research doc: "the refusal now ends with the way forward"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four call sites' refusal wiring.
**Replicate verdicts:** r1=Verified · r2=Mostly Accurate · r3=—
**Replicate annotations:** r2: "false for wt_base: fgit runs in $(...), the note is lost, and a raw-read false positive yields 'git does not ignore everything in $b' — wrong cause, no way forward (overlaps pass-1 API 7, rubric C12)"

**Evidence:** r2 claim 14

---

## Claim 7: Git mechanics stated in fgit's comment

**Location:** `scripts/build-loop.sh` fgit doc comment
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5: empty clean/smudge/process = no filter; required=false needed (exit 128 otherwise); GIT_CONFIG read only by git config; -c splits at first "="; submodule status inherits env pairs; includes and config.worktree counted; racily-clean and stale-stat files hashed raw until an index-writing status.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "not checked on other git versions or with real git-lfs"

**Evidence:** r1 p1-p3, r2 fc2 probes, r3 probe1-4

---

## Claim 8: "A filter runs in three calls alone"

**Location:** `scripts/build-loop.sh` state_gate comment
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every git call in build-loop.sh and the libs it sources (r1, r2 enumerations).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** r1, r2 enumerations

---

## Claim 9: Reproduction and test claims

**Location:** research doc :5; bats case names and comments
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** 8/8 cases pass at HEAD; 6 of the original 7 fail at d76eb925 (lfs ff passes on both); GIT_CONFIG case fails at 80cadb08 and without `env -u GIT_CONFIG`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "2 unrelated failures in its own repo copy lacking docs/ and skills/"

**Evidence:** r1 bats-*.log, r2 bats-*.log, r3 bats-*.out

---

## Claim 10: fgit code paths and call-site wiring

**Location:** `scripts/build-loop.sh` fgit, checkout_gate, land, wt_base, free_one
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** grep -z exit 0/1/2 handling; GIT_CONFIG_COUNT continuation; 125 + FGIT_WHY without running git; wt_base read failure gives the generic refusal (r1 executed).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** r1 bats-wtbase.log; r2 grep probe

---

## Escalations

None routed to a critic; all six attention clusters are for the author.

## Verdict stability

10 clusters; all reporting replicates agreed on 6 (1, 5, 7, 8, 9, 10). Disagreements: Claim 2 (r1/r2 Mostly Accurate, r3 Incorrect), Claim 3 (r1 Verified, r2/r3 Mostly Accurate), Claim 4 (r1 Mostly Accurate, r2/r3 Verified), Claim 6 (r1 Verified, r2 Mostly Accurate). Agreement 6/10 = 60%.
