**Commit:** 1ef53503

# Code Fact-Check Report

**Repository:** claude-workflows worktree, branch fix/orchestrator-bats-sc2120
**Scope:** `git diff refs/heads/main...HEAD` at 1ef53503 (final confirming pass); docs/reviews/ pass-1 records read as context only
**Checked:** 2026-12-09
**Total claims checked:** 19
**Summary:** 17 verified, 0 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-final-r1/r2/r3-2026-12-09-orchestrator-bats-sc2120.md` (all `Commit: 1ef53503`). Each merged claim cites the replicate claim numbers it clusters (rN=Verified (CN) form below). Evidence and full reasoning are in the replicate reports.

## Claim 1: "Brief Status: done (flipped from open in the merging change)"

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Status line at HEAD and that the branch changes only that line of the brief.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C1) · r2=Verified (C3) · r3=Verified (C1)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 2: "Reproduction: gate 6's shellcheck command printed SC2120 at line 1210 and exited 1 (before the change)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the f67a6b00 copy of the file (byte-identical to main's) under gate 6's exact flags.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C2) · r2=Verified (C4) · r3=Verified (C2)
**Replicate annotations:** r1+r3: gate 6 runs the command per .sh/.bash/.bats file (`scripts/health-check.sh:529`)

**Evidence:** see the replicate claims named above

---

## Claim 3: "fa was added by 6dbe468b with `${1:-12-09-26.txt}`; its three callers (1223, 1240, 1273) call bare `fa`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `fa` call in the repo; no other file defines, sources or calls it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C3) · r2=Verified (C5) · r3=Verified (C3+C4)
**Replicate annotations:** r1+r3: the `fa` hits in scripts/build-loop.sh are an unrelated awk variable

**Evidence:** see the replicate claims named above

---

## Claim 4: "The `a) from b.txt` test writes a new one-line file, `git rm`s fa's file and sets A itself"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test at the cited lines.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C4) · r2=Verified (C6) · r3=Verified (C5)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 5: "No test needs the argument"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of fa and $A in the file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C5) · r2=Verified (C7) · r3=Verified (C4)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 6: "The brief orders three options; the first fits (Path A)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's criterion 1 wording.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C6) · r2=— · r3=Verified (C6)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 7: "Failure-pattern grep: two matches (FP-024, FP-127), neither relevant"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's hits and the two entries' text.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C7) · r2=Verified (C8) · r3=Verified (C7)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 8: "Failure-pattern skip: the same call as the SC2154 sibling"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the sibling doc also skipped an FP entry.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C8) · r2=Verified (C9) · r3=Verified (C8)
**Replicate annotations:** r3: the sibling's grep found no matches and its reason is worded differently; the call (skip) is the same

**Evidence:** see the replicate claims named above

---

## Claim 9: "fa now sets the same value the default gave; the comment drops [NAME]; three lines changed; no assertion changed"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff of the test file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C9) · r2=Verified (C2+C10) · r3=Verified (C9)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 10: "shellcheck as gate 6 runs it: exit 0 after, exit 1 with SC2120 before"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD and f67a6b00 copies of the file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C10) · r2=Verified (C11) · r3=Verified (C10)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 11: "68/68 ok; tests 51-55 are the five cases 6dbe468b added; the sixth case in dev-cycle.bats passes; scripts/ unchanged by the branch"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers full runs of the file and the filtered dev-cycle.bats case at HEAD; `git diff main...HEAD -- scripts/` empty.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C11) · r2=Verified (C12a+C12b+C12c) · r3=Verified (C11+C12+C13)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 12: "confine-tests.sh --probe exits 3 with the quoted first line"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one probe run at HEAD.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C12) · r2=Verified (C13) · r3=Verified (C14)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 13: "hermeticity-lint --root . exits 0"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run at HEAD.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C13) · r2=Verified (C14) · r3=Verified (C15)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 14: "Health check: exit 0; gate 6 ✓ for the file; quoted last lines"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the quoted strings are what the code prints on success, in that order, and that gate 6 passes for the file; does not establish the run itself (not re-run by instruction).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable (C14) · r2=Unverifiable (C15) · r3=Unverifiable (C16)
**Replicate annotations:** r1+r2+r3: the recorded run predates the c323e960 merge of main, which changed docs/working/questions.md (the questions gate's input); r1: test/ and scripts/ are identical between 849705e3 and HEAD

**Evidence:** see the replicate claims named above

---

## Claim 15: "No doc change beyond the comment above fa"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff's non-review files.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C15) · r2=Verified (C16) · r3=Verified (C17)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 16: "Comment above fa matches what fa's printf lines and FL create"

**Location:** `test/scripts/build-loop-orchestrator.bats:1207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fa's body and FL; `bl_setup` runs `git init -b main`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C16) · r2=Verified (C1) · r3=Verified (C18)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 17: "Commit messages 849705e3 and e8369b96 describe their changes"

**Location:** `git log 849705e3 e8369b96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each commit's diff.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C17+C18) · r2=Verified (C17+C18) · r3=Verified (C19+C20)
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 18: "1ef53503: acceptance criteria 1, 2, 4 and the test/probe/lint parts of 3 met"

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers criteria other than the health-check run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (C19a) · r2=Verified (C19a) · r3=—
**Replicate annotations:** none

**Evidence:** see the replicate claims named above

---

## Claim 19: "1ef53503: criterion 3's health-check run and quoted last lines"

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on the run in the health-check claim above; does not establish the run.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable (C19b) · r2=Unverifiable (C19b) · r3=Unverifiable (C20)
**Replicate annotations:** r3 (as Claim 20, compound): same residue as the health-check claim

**Evidence:** see the replicate claims named above

---

## Escalations

- `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33` (health-check line), r1+r2+r3, addressee orchestrator: re-run the health check at HEAD, since the recorded run predates the c323e960 merge of main. Actioned: re-run at 1ef53503 (see rubric C3).

## Verdict stability

- Clusters: 19
- All reporting replicates agreed: 19
- Disagreed: 0
- Agreement rate: 100% (two clusters were surfaced by two of three replicates; no verdict differed)
