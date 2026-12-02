# Code Fact-Check Report

**Commit:** 72bc6a96
**Replication:** k=3
**Repository:** claude-workflows
**Scope:** `git diff a54d6b0e..72bc6a96` excluding `docs/reviews/`, plus the branch's commit messages (final confirming pass)
**Checked:** 2026-12-02
**Total claims checked:** 33 (largest replicate; merged clusters below cover every non-Verified verdict)
**Summary:** 0 Incorrect, 0 Stale, 7 Mostly accurate clusters, 3 Unverifiable, the rest Verified in all replicates

Replicate reports (same commit): `code-fact-check-report-live-verify-hook-says-final-r1.md` (28 claims), `-r2.md` (32), `-r3.md` (33). Merged most-severe-wins; per-replicate claims that all replicates verified are not restated here.

---

## Claim 1: "the full list is section 5 of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:69-70`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether every right-worktree miss is in section 5. Does not establish anything about the other-checkout cases.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "`GIT_INDEX_FILE=… git commit`, `git rm F && git commit`, `git commit -i/-o PATH` go unchecked (exit 0) and appear only in the bypass-family table (C, D, E); G and P only there too" · r1: "section 6 names more misses (merge, cherry-pick, wrappers, scripts)" · r2: "section 5 contains all four forms the header names"
**Legibility-target:** for-author

Section 5 holds the probed forms; the bypass-family table in the same doc's "For the dev cycle" holds more. Precise version: "section 5 and the bypass-family table".

## Claim 2: "it reads only the index of the worktree it runs in" (both guides; header lines 53-54)

**Location:** `guides/cc-isolated-usage.md:976`, `guides/devcontainer-setup.md:266-267`, `hooks/live-verify-gate.sh:53-54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which checkout is read. With `-a` the hook also reads that worktree's unstaged tracked changes.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "with `-a` the hook also reads unstaged changes (`hooks/live-verify-gate.sh:99-104`); the point about which checkout holds"
**Legibility-target:** for-author

## Claim 3: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the first two)"

**Location:** `hooks/live-verify-gate.sh:63-64`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which layouts the KNOWN GAP cases use (no repository, a second repository; no linked worktree).
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the nearest list, (another repository, or another worktree of this one), has two items; read against it, 'the first two' wrongly includes the untested worktree case" · r3: "holds when read as three situations; the other reading is less natural"
**Legibility-target:** for-author

Precise version: "pin the no-repository and other-repository cases; the other-worktree case is probed, not tested".

## Claim 4: "single-dash options written as one word, such as `-p` or `-cKEY=VALUE`"

**Location:** `hooks/live-verify-gate.sh:88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The regex matches `-cKEY=VALUE` (all three replicates); git 2.39.5 rejects that spelling.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "`git -ccore.foo=bar config core.foo` prints `unknown option` and exits 129; use `-p` or `-P` as the example"
**Legibility-target:** for-author

## Claim 5: "any non-comment edit to the hook turns it red"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The digest drops blank lines and blanks the two pattern values.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: "edits to the two pattern values or blank lines do not move the digest; line 31 already says it precisely"
**Legibility-target:** for-author

## Claim 6: Final test gate numbers (3074 ok, health check passed, lock wait)

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md` "Final test gate"
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Replicates did not re-run the full suite (brief allowed); r2 matched the orchestrator's captured logs.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "logs match every number; the 'several minutes' wait is not in any log" · r3: "commit subjects of caa4a100 and 72bc6a96 are the same; the runs they record are unchecked"
**Legibility-target:** for-orchestrator-synthesis

## Escalations

None (all three Goal-Alignment notes: Escalate nothing).

## Verdict stability

Clusters with any non-Verified verdict: 6. All replicates agreed on 2 (claims 2, 6). Disagreed on 4: claim 1 (MA/V/MA), claim 3 (V/MA/V), claim 4 (V/MA/V), claim 5 (MA/MA/V). Every other claim was Verified by every replicate that raised it. Agreement on the attention clusters: 2/6.
